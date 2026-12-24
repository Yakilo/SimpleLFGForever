local addonName, SLFG = ...

SLFG.TITLE = SLFG.L.ADDON_TITLE
SLFG.ICON_ATLAS = "friends-icon-tab-quickJoin"
SLFG.ICON_TEXTURE = "Interface\\AddOns\\SimpleLFGForever\\Textures\\icon.png"
SLFG.ICON_ROUND_TEXTURE = "Interface\\AddOns\\SimpleLFGForever\\Textures\\icon_round.png"
SLFG.VERSION = "1.2.0"

-------------------------------------------------------------------------------
-- Secret-Value & Lockdown Safety (WoW Forever 1.60.1)
-------------------------------------------------------------------------------
function SLFG.IsAccessible(v)
    if type(canaccessvalue) == "function" then
        local ok, res = pcall(canaccessvalue, v)
        return ok and res == true
    end
    if type(issecretvalue) == "function" then
        local ok, sec = pcall(issecretvalue, v)
        return ok and not sec
    end
    return true
end

function SLFG.Readable(v, fallback)
    if not SLFG.IsAccessible(v) then
        return fallback
    end
    if v == nil then
        return fallback
    end
    return v
end

function SLFG.ReadableStr(v, fallback)
    if not SLFG.IsAccessible(v) then
        return fallback
    end
    if type(v) ~= "string" or v == "" then
        return fallback
    end
    return v
end

function SLFG.ReadableNum(v, fallback)
    if not SLFG.IsAccessible(v) then
        return fallback
    end
    if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
        return fallback
    end
    return v
end

function SLFG.ReadableTable(t)
    if type(t) ~= "table" or not SLFG.IsAccessible(t) then
        return nil
    end
    if type(canaccesstable) == "function" then
        local ok, res = pcall(canaccesstable, t)
        if not ok or not res then
            return nil
        end
    end
    return t
end

-------------------------------------------------------------------------------
-- WoW Forever Surname-Safe Player Name Helpers
-------------------------------------------------------------------------------
local realmSuffixes

local function BuildRealmSuffixes()
    local suffixes = { forever = true }
    local gotRealm = false
    local function add(r)
        r = SLFG.ReadableStr(r)
        if r then
            r = r:gsub("[%s%-]", ""):lower()
            if #r > 2 then
                suffixes[r] = true
                gotRealm = true
            end
        end
    end
    if type(GetRealmName) == "function" then
        add(GetRealmName())
    end
    if type(GetNormalizedRealmName) == "function" then
        add(GetNormalizedRealmName())
    end
    if gotRealm then
        realmSuffixes = suffixes
    end
    return suffixes
end

function SLFG.SplitRealm(name)
    name = SLFG.ReadableStr(name)
    if not name then return nil end
    local base, rest = name:match("^([^%-]+)%-(.+)$")
    if base and rest then
        if base:find("%s") or rest:find("Realm%d") then
            return base
        end
        local suffixes = realmSuffixes or BuildRealmSuffixes()
        local restKey = rest:gsub("[%s%-]", ""):lower()
        if suffixes[restKey] then
            return base
        end
        -- On WoW Forever, "First-Last" is a character's first and last name
        return base .. " " .. rest
    end
    return name
end

function SLFG.CanonicalKey(name)
    local clean = SLFG.SplitRealm(name)
    if not clean then return nil end
    local suffixes = realmSuffixes or BuildRealmSuffixes()
    local key = clean:gsub("[%s%-]", ""):lower()
    local changed = true
    while changed do
        changed = false
        for suf in pairs(suffixes) do
            if #key > #suf and key:sub(-#suf) == suf then
                key = key:sub(1, #key - #suf)
                changed = true
            end
        end
    end
    if key == "" then return nil end
    return key
end

function SLFG.WhisperTarget(name)
    name = SLFG.ReadableStr(name)
    if not name then return nil end
    local clean = SLFG.SplitRealm(name) or name
    return (clean:gsub("^%s+", ""):gsub("%s+$", ""))
end

function SLFG.GetMyFullName()
    local n, r
    if type(UnitName) == "function" then
        local ok, un, ur = pcall(UnitName, "player")
        if ok then
            n = SLFG.ReadableStr(un)
            r = SLFG.ReadableStr(ur)
        end
    end
    if not n then return "Player" end
    if type(C_PlayerInfo) == "table" and type(C_PlayerInfo.ShouldDisplaySurname) == "function" then
        local ok, hasSur = pcall(C_PlayerInfo.ShouldDisplaySurname)
        if ok and hasSur == true then
            if not r and type(UnitFullName) == "function" then
                local ok2, _, fr = pcall(UnitFullName, "player")
                if ok2 then r = SLFG.ReadableStr(fr) end
            end
            if r then
                return n .. " " .. r
            end
        end
    end
    return n
end

function SLFG.GetMyKey()
    return SLFG.CanonicalKey(SLFG.GetMyFullName())
end

-------------------------------------------------------------------------------
-- Forever Talent Spec Detection (C_Traits)
-------------------------------------------------------------------------------
local TALENT_TREE_ROLES = {
    WARRIOR = { "Arms", "Fury", "Prot" },
    PALADIN = { "Holy", "Prot", "Ret" },
    HUNTER  = { "BM", "MM", "Surv" },
    ROGUE   = { "Assassination", "Combat", "Sub" },
    PRIEST  = { "Disc", "Holy", "Shadow" },
    SHAMAN  = { "Ele", "Enh", "Resto" },
    MAGE    = { "Arcane", "Fire", "Frost" },
    WARLOCK = { "Affli", "Demo", "Destro" },
    DRUID   = { "Balance", "Feral", "Resto" },
}

function SLFG.GetMyClassFile()
    if type(UnitClass) == "function" then
        local _, classFile = UnitClass("player")
        return SLFG.ReadableStr(classFile, "WARRIOR")
    end
    return "WARRIOR"
end

function SLFG.GetMySpecInfo()
    local classFile = SLFG.GetMyClassFile()
    if type(C_SpecializationInfo) ~= "table" or type(C_Traits) ~= "table" then
        return ""
    end
    local okSpec, specGroup = pcall(C_SpecializationInfo.GetActiveSpecGroup)
    if not okSpec or type(specGroup) ~= "number" then return "" end

    local okCfg, configID = pcall(C_SpecializationInfo.GetCombatConfigIDForSpecGroup, specGroup)
    if not okCfg or type(configID) ~= "number" then return "" end

    local okInfo, configInfo = pcall(C_Traits.GetConfigInfo, configID)
    local treeID = okInfo and type(configInfo) == "table" and configInfo.treeIDs and configInfo.treeIDs[1]
    if type(treeID) ~= "number" then return "" end

    local okDisp, displayInfos = pcall(C_Traits.GetGroupDisplayInfoByTreeID, treeID)
    if not okDisp or type(displayInfos) ~= "table" or #displayInfos == 0 then return "" end

    local groupIDs = {}
    for _, d in ipairs(displayInfos) do
        if d.groupID then groupIDs[#groupIDs + 1] = d.groupID end
    end

    local spentByGroup = {}
    local okCurr, currList = pcall(C_Traits.GetGroupCurrencyInfo, configID, groupIDs)
    if okCurr and type(currList) == "table" then
        for _, g in ipairs(currList) do
            local ci = g.currencyInfos and g.currencyInfos[1]
            if ci and type(ci.spent) == "number" then
                spentByGroup[g.traitNodeGroupID] = ci.spent
            end
        end
    end

    local trees = {}
    for _, d in ipairs(displayInfos) do
        trees[#trees + 1] = {
            orderIndex = d.orderIndex or 0,
            spent = spentByGroup[d.groupID] or 0,
        }
    end
    table.sort(trees, function(a, b) return a.orderIndex < b.orderIndex end)

    local bestPos, bestSpent = nil, 0
    local counts = {}
    for pos, t in ipairs(trees) do
        counts[#counts + 1] = tostring(t.spent)
        if t.spent > bestSpent then
            bestPos, bestSpent = pos, t.spent
        end
    end

    local words = TALENT_TREE_ROLES[classFile]
    local specName = (bestPos and words and words[bestPos]) or ""
    if specName ~= "" then
        return specName .. " (" .. table.concat(counts, "/") .. ")"
    end
    return ""
end

-------------------------------------------------------------------------------
-- Protocol Escaping & UTF-8 Safe Truncation
-------------------------------------------------------------------------------
function SLFG.EscapeField(s)
    if s == nil then return "" end
    s = tostring(s)
    s = s:gsub("%%", "%%25")
    s = s:gsub("~", "%%7E")
    s = s:gsub("|", "%%7C")
    s = s:gsub("\n", " ")
    s = s:gsub("\r", "")
    return s
end

function SLFG.UnescapeField(s)
    if s == nil then return "" end
    s = tostring(s)
    s = s:gsub("%%7C", "|")
    s = s:gsub("%%7E", "~")
    s = s:gsub("%%25", "%%")
    return s
end

function SLFG.TruncateUTF8(s, maxBytes)
    if type(s) ~= "string" then return "" end
    if #s <= maxBytes then return s end
    local cut = maxBytes
    while cut > 0 do
        local b = s:byte(cut)
        if b < 0x80 then
            break
        elseif b >= 0xC0 then
            local seqLen = (b >= 0xF0 and 4) or (b >= 0xE0 and 3) or 2
            if cut + seqLen - 1 <= maxBytes then
                cut = cut + seqLen - 1
                break
            else
                cut = cut - 1
                break
            end
        end
        cut = cut - 1
    end
    return s:sub(1, math.max(0, cut))
end

-------------------------------------------------------------------------------
-- Internal Event Bus & WoW Event Dispatcher
-------------------------------------------------------------------------------
local listeners = {}
function SLFG:On(event, fn)
    if not listeners[event] then listeners[event] = {} end
    listeners[event][#listeners[event] + 1] = fn
end

function SLFG:Fire(event, ...)
    local list = listeners[event]
    if not list then return end
    for i = 1, #list do
        local ok, err = pcall(list[i], ...)
        if not ok and SLFG.DebugPrint then
            SLFG.DebugPrint("Event " .. tostring(event) .. " error: " .. tostring(err))
        end
    end
end

local wowFrame = CreateFrame("Frame")
local wowHandlers = {}

function SLFG:RegisterWoWEvent(event, fn)
    if not wowHandlers[event] then
        wowHandlers[event] = {}
        wowFrame:RegisterEvent(event)
    end
    wowHandlers[event][#wowHandlers[event] + 1] = fn
end

wowFrame:SetScript("OnEvent", function(_, event, ...)
    local list = wowHandlers[event]
    if not list then return end
    for i = 1, #list do
        local ok, err = pcall(list[i], event, ...)
        if not ok and SLFG.DebugPrint then
            SLFG.DebugPrint("WoWEvent " .. tostring(event) .. " error: " .. tostring(err))
        end
    end
end)

function SLFG.Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00d1b2Simple LFG:|r " .. tostring(msg))
    end
end

function SLFG.ClassColor(classFile)
    local c = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
    if c then return c.r, c.g, c.b end
    return 0.9, 0.9, 0.9
end
