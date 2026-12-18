local addonName, SLFG = ...

local PRUNE_TTL = 720 -- 12 minutes
local QUERY_TTL = 600 -- 10 minutes
local SEARCH_TIMEOUT = 15

local playstyleEnum = Enum.LFGEntryGeneralPlaystyle
SLFG.PLAYSTYLES = {
    { key = "Learning", value = playstyleEnum.Learning, fallback = "PLAYSTYLE_LEARNING" },
    { key = "FunRelaxed", value = playstyleEnum.FunRelaxed, fallback = "PLAYSTYLE_RELAXED" },
    { key = "FunSerious", value = playstyleEnum.FunSerious, fallback = "PLAYSTYLE_COMPETITIVE" },
    { key = "Expert", value = playstyleEnum.Expert, fallback = "PLAYSTYLE_CARRY" },
}

SLFG.addonUsers = {}       -- [key] = { name, classFile, level, spec, lang, extraLangs, pos, listing, seenAt }
SLFG.applicants = {}       -- [key] = { key, name, whisperTarget, classFile, level, spec, roles, lang, extraLangs, pos, activityID, note, source, status, appliedAt }
SLFG.myApplications = {}   -- [key] = { leaderKey, leaderName, activityID, roles, note, status, appliedAt }
SLFG.groupOffers = {}      -- [key] = { key, leaderName, classFile, groupCounts, activityID, lang, note, receivedAt }
SLFG.whisperedLeaders = {} -- [key] = true

SLFG.searchState = {
    searching = false,
    lastSearchMode = "GROUP",
    results = {},
    lockdown = false,
}

local searchTimer = nil
local lastPosSent = { wx = 0, wy = 0, at = 0 }
local lastPresenceSentAt = -999
local lastRReplyAt = -999

local function Now()
    return (type(time) == "function" and time()) or 0
end

local function EncodeRoles(roles)
    if type(roles) ~= "table" then return "D" end
    local s = ""
    if roles.TANK then s = s .. "T" end
    if roles.HEALER then s = s .. "H" end
    if roles.DAMAGER then s = s .. "D" end
    return s ~= "" and s or "D"
end

local function DecodeRoles(str)
    str = tostring(str or "D")
    return {
        TANK = str:find("T", 1, true) ~= nil,
        HEALER = str:find("H", 1, true) ~= nil,
        DAMAGER = str:find("D", 1, true) ~= nil,
    }
end

local function EncodeActivities(ids)
    if type(ids) ~= "table" or #ids == 0 then return "" end
    local t = {}
    for i = 1, math.min(#ids, 6) do
        t[#t + 1] = tostring(ids[i])
    end
    return table.concat(t, ",")
end

local function DecodeActivities(str)
    local out = {}
    if type(str) ~= "string" or str == "" then return out end
    for token in str:gmatch("[^,]+") do
        local id = tonumber(token)
        if id then out[#out + 1] = id end
    end
    return out
end

function SLFG.IsPlaystyle(value)
    for _, option in ipairs(SLFG.PLAYSTYLES) do
        if option.value == value then return true end
    end
    return false
end

function SLFG.GetPlaystyleName(playstyle)
    if not SLFG.IsPlaystyle(playstyle) then return "" end
    if type(GetGeneralPlaystyleString) == "function" then
        local name = GetGeneralPlaystyleString(playstyle)
        if type(name) == "string" and name ~= "" then return name end
    end
    for _, option in ipairs(SLFG.PLAYSTYLES) do
        if option.value == playstyle then return SLFG.L[option.fallback] end
    end
    return ""
end

local function EncodeExtraLangs()
    local _, seen = SLFG.GetMyLanguages()
    local primary = SLFG.GetPrimaryLangTag()
    local t = {}
    for tag in pairs(seen) do
        if tag ~= primary then t[#t + 1] = tag end
    end
    return table.concat(t, ",")
end

-------------------------------------------------------------------------------
-- Presence & Own Listing Broadcast
-------------------------------------------------------------------------------
local function BuildPresenceFields()
    local cdb = SLFG.GetCharDB()
    local listing = cdb and cdb.ownListing
    local pos = SLFG.GetPlayerWorldPos()
    local myLevel = (type(UnitLevel) == "function" and SLFG.ReadableNum(UnitLevel("player"), 60)) or 60
    local activeFlag = (listing and listing.active) and "1" or "0"
    local mode = (listing and listing.mode) or "GROUP"
    local catID = (listing and listing.categoryID) or 2
    local acts = (listing and EncodeActivities(listing.activityIDs)) or ""
    local playstyle = listing and listing.generalPlaystyle or ""
    local roles = (listing and EncodeRoles(listing.roles)) or EncodeRoles(cdb and cdb.myRoles)
    local note = (listing and SLFG.TruncateUTF8(listing.note or "", 60)) or ""

    local members = (type(GetNumGroupMembers) == "function" and GetNumGroupMembers()) or 1
    if members < 1 then members = 1 end

    return {
        SLFG.GetMyFullName(),
        SLFG.GetMyClassFile(),
        myLevel,
        SLFG.TruncateUTF8(SLFG.GetMySpecInfo(), 24),
        SLFG.GetPrimaryLangTag(),
        EncodeExtraLangs(),
        pos.continent,
        math.floor(pos.wx + 0.5),
        math.floor(pos.wy + 0.5),
        pos.instanceMapID,
        activeFlag,
        mode,
        catID,
        acts,
        roles,
        members,
        note,
        SLFG.GetDB().accountID or "",
        playstyle,
    }
end

function SLFG.BroadcastPresence()
    lastPresenceSentAt = (type(GetTime) == "function" and GetTime()) or 0
    -- P ~ name ~ class ~ level ~ spec ~ lang ~ extraLangs ~ cont ~ wx ~ wy ~ inst ~ active ~ mode ~ cat ~ acts ~ roles ~ members ~ note ~ accountID ~ playstyle
    SLFG.BroadcastMesh("P", BuildPresenceFields())
end

local function SendDirectPresence(whisperTarget)
    if not whisperTarget then return end
    SLFG.SendPacket("I", BuildPresenceFields(), "WHISPER", whisperTarget)
end

function SLFG.BroadcastPresenceThrottled(minGap)
    local nowT = (type(GetTime) == "function" and GetTime()) or 0
    if (nowT - lastPresenceSentAt) >= (minGap or 20) then
        SLFG.BroadcastPresence()
    end
end

function SLFG.PublishOwnListing(mode, categoryID, activityIDs, roles, note, generalPlaystyle)
    local cdb = SLFG.GetCharDB()
    cdb.ownListing = {
        active = true,
        mode = mode or "GROUP",
        categoryID = categoryID or 2,
        activityIDs = CopyTable(activityIDs or {}),
        generalPlaystyle = generalPlaystyle,
        roles = CopyTable(roles or { TANK = true, HEALER = true, DAMAGER = true }),
        note = note or "",
    }

    -- Publish the native Blizzard LFG listing too.  This keeps the entry visible
    -- to players using the normal Group Finder, while Simple LFG's own mesh
    -- remains the fallback for players who do not have the addon.
    if not InCombatLockdown()
       and type(C_LFGList) == "table"
       and type(C_LFGList.CreateListing) == "function"
       and type(C_LFGList.UpdateListing) == "function"
       and type(C_LFGList.HasActiveEntryInfo) == "function" then
        local acts = CopyTable(activityIDs or {})
        if #acts == 0 then acts = nil end
        local listingInfo = {
            activityIDs = acts,
            comment = (note or ""),
            newPlayerFriendly = false,
            generalPlaystyle = generalPlaystyle,
        }
        local okHas, hasActive = pcall(C_LFGList.HasActiveEntryInfo)
        if okHas and hasActive then
            pcall(C_LFGList.UpdateListing, listingInfo)
        elseif acts and #acts > 0 then
            pcall(C_LFGList.CreateListing, listingInfo)
        end
    end

    SLFG.BroadcastPresence()
    SLFG:Fire("OWN_LISTING_CHANGED")
end

function SLFG.StopOwnListing()
    local cdb = SLFG.GetCharDB()
    if cdb.ownListing then
        cdb.ownListing.active = false
    end
    SLFG.BroadcastMesh("DEL", { SLFG.GetMyFullName() })
    if type(C_LFGList) == "table" and type(C_LFGList.HasActiveEntryInfo) == "function" then
        local ok, has = pcall(C_LFGList.HasActiveEntryInfo)
        if ok and has == true and type(C_LFGList.RemoveListing) == "function" then
            pcall(C_LFGList.RemoveListing)
        end
    end
    SLFG:Fire("OWN_LISTING_CHANGED")
end

-------------------------------------------------------------------------------
local meshRebuildTimer = nil
local function ScheduleMeshRebuild(delay)
    if SLFG.searchState.searching or meshRebuildTimer then return end
    meshRebuildTimer = C_Timer.NewTimer(delay or 0.5, function()
        meshRebuildTimer = nil
        if not SLFG.searchState.searching then
            SLFG.RebuildFilteredResults()
        end
    end)
end

-- Incoming Addon Packets Handler
-------------------------------------------------------------------------------
SLFG:On("COMM_PACKET", function(msgType, p, channel, sender)
    local key = SLFG.CanonicalKey(sender)
    if not key or key == SLFG.GetMyKey() then return end

    if msgType == "P" or msgType == "I" then
        local name = (p[2] and p[2] ~= "") and p[2] or SLFG.SplitRealm(sender) or sender
        local u = SLFG.addonUsers[key] or {}
        u.key = key
        u.name = name
        u.whisperTarget = SLFG.WhisperTarget(sender)
        u.classFile = p[3] ~= "" and p[3] or u.classFile
        u.level = tonumber(p[4]) or u.level or 60
        u.spec = p[5] or u.spec or ""
        u.lang = (p[6] and p[6] ~= "") and p[6] or u.lang or "EN"
        u.extraLangs = p[7] or ""
        u.pos = {
            continent = tonumber(p[8]) or -1,
            wx = tonumber(p[9]) or 0,
            wy = tonumber(p[10]) or 0,
            instanceMapID = tonumber(p[11]) or 0,
            valid = (tonumber(p[8]) or -1) >= 0,
        }
        local prevActive = u.listing and u.listing.active
        local active = (p[12] == "1")
        if active then
            u.listing = {
                active = true,
                mode = p[13] or "GROUP",
                categoryID = tonumber(p[14]) or 2,
                activityIDs = DecodeActivities(p[15]),
                generalPlaystyle = tonumber(p[20]),
                roles = DecodeRoles(p[16]),
                numMembers = tonumber(p[17]) or 1,
                note = p[18] or "",
            }
        else
            u.listing = nil
        end
        u.seenAt = Now()
        u.accountID = (p[19] and p[19] ~= "") and p[19] or u.accountID
        SLFG.addonUsers[key] = u
        local db = SLFG.GetDB()
        db.seenChars[key] = u.seenAt
        if u.accountID then db.seenAccounts[u.accountID] = u.seenAt end
        SLFG:Fire("STATS_CHANGED")

        -- Update live position if this player is an active applicant
        if SLFG.applicants[key] then
            SLFG.applicants[key].pos = u.pos
            SLFG:Fire("APPLICANTS_CHANGED")
        end
        if msgType == "P" and u.whisperTarget and (not u.welcomedAt or (u.seenAt - u.welcomedAt) >= 45) then
            u.welcomedAt = u.seenAt
            SendDirectPresence(u.whisperTarget)
        end
        if active or prevActive then
            ScheduleMeshRebuild(1.0)
        end

    elseif msgType == "DEL" then
        if SLFG.addonUsers[key] and SLFG.addonUsers[key].listing then
            SLFG.addonUsers[key].listing = nil
            ScheduleMeshRebuild(0.5)
        end

    elseif msgType == "R" then
        local nowT = (type(GetTime) == "function" and GetTime()) or 0
        if (nowT - lastRReplyAt) >= 12 then
            lastRReplyAt = nowT
            C_Timer.After(math.random(4, 22) / 10, SLFG.BroadcastPresence)
        end

    elseif msgType == "Q" then
        SLFG.BroadcastPresence()

    elseif msgType == "APP" then
        -- APP ~ name ~ class ~ level ~ spec ~ roles ~ lang ~ extraLangs ~ cont ~ wx ~ wy ~ inst ~ actID ~ note
        local app = {
            key = key,
            name = (p[2] and p[2] ~= "") and p[2] or SLFG.SplitRealm(sender) or sender,
            whisperTarget = SLFG.WhisperTarget(sender),
            classFile = p[3] or "WARRIOR",
            level = tonumber(p[4]) or 60,
            spec = p[5] or "",
            roles = DecodeRoles(p[6]),
            lang = p[7] or "EN",
            extraLangs = p[8] or "",
            pos = {
                continent = tonumber(p[9]) or -1,
                wx = tonumber(p[10]) or 0,
                wy = tonumber(p[11]) or 0,
                instanceMapID = tonumber(p[12]) or 0,
                valid = (tonumber(p[9]) or -1) >= 0,
            },
            activityID = tonumber(p[13]) or 0,
            note = p[14] or "",
            source = "addon",
            status = "PENDING",
            appliedAt = Now(),
        }
        SLFG.applicants[key] = app
        SLFG.SendPacket("ACK", { SLFG.GetMyFullName() }, "WHISPER", SLFG.WhisperTarget(sender))
        SLFG:Fire("APPLICANTS_CHANGED")
        SLFG:Fire("NEW_APPLICANT_NOTIFY", app)

    elseif msgType == "ACK" then
        if SLFG.myApplications[key] then
            SLFG.myApplications[key].status = "PENDING"
            SLFG:Fire("APPLICANTS_CHANGED")
        end

    elseif msgType == "POS" then
        if SLFG.applicants[key] then
            SLFG.applicants[key].pos = {
                continent = tonumber(p[2]) or -1,
                wx = tonumber(p[3]) or 0,
                wy = tonumber(p[4]) or 0,
                instanceMapID = tonumber(p[5]) or 0,
                valid = (tonumber(p[2]) or -1) >= 0,
            }
            SLFG:Fire("APPLICANTS_CHANGED")
        end

    elseif msgType == "CAN" then
        if SLFG.applicants[key] then
            SLFG.applicants[key] = nil
            SLFG:Fire("APPLICANTS_CHANGED")
        end

    elseif msgType == "STS" then
        local status = p[2] or "DECLINED"
        if SLFG.myApplications[key] then
            SLFG.myApplications[key].status = status
            SLFG:Fire("APPLICANTS_CHANGED")
        end

    elseif msgType == "OFR" then
        -- OFR ~ leaderName ~ class ~ numMembers ~ actID ~ lang ~ note
        local offer = {
            key = key,
            leaderName = (p[2] and p[2] ~= "") and p[2] or SLFG.SplitRealm(sender) or sender,
            whisperTarget = SLFG.WhisperTarget(sender),
            classFile = p[3] or "WARRIOR",
            numMembers = tonumber(p[4]) or 1,
            activityID = tonumber(p[5]) or 0,
            lang = p[6] or "EN",
            note = p[7] or "",
            receivedAt = Now(),
        }
        SLFG.groupOffers[key] = offer
        SLFG:Fire("APPLICANTS_CHANGED")
        SLFG:Fire("NEW_OFFER_NOTIFY", offer)
    end
end)

-------------------------------------------------------------------------------
-- Actions: Apply, Whisper, Invite, Decline, Offer
-------------------------------------------------------------------------------
function SLFG.ApplyToGroup(entry, roles, activityID, note)
    if not entry or not entry.leaderKey then return end
    local pos = SLFG.GetPlayerWorldPos()
    local myLevel = (type(UnitLevel) == "function" and SLFG.ReadableNum(UnitLevel("player"), 60)) or 60
    local target = entry.whisperTarget or SLFG.WhisperTarget(entry.leaderName)

    if entry.isAddonUser and target then
        SLFG.SendPacket("APP", {
            SLFG.GetMyFullName(),
            SLFG.GetMyClassFile(),
            myLevel,
            SLFG.TruncateUTF8(SLFG.GetMySpecInfo(), 24),
            EncodeRoles(roles),
            SLFG.GetPrimaryLangTag(),
            EncodeExtraLangs(),
            pos.continent,
            math.floor(pos.wx + 0.5),
            math.floor(pos.wy + 0.5),
            pos.instanceMapID,
            activityID or (entry.activityIDs and entry.activityIDs[1]) or 0,
            SLFG.TruncateUTF8(note or "", 70),
        }, "WHISPER", target)

        SLFG.myApplications[entry.leaderKey] = {
            leaderKey = entry.leaderKey,
            leaderName = entry.leaderName,
            whisperTarget = target,
            activityID = activityID or (entry.activityIDs and entry.activityIDs[1]) or 0,
            roles = CopyTable(roles or { DAMAGER = true }),
            note = note or "",
            status = "PENDING",
            appliedAt = Now(),
        }
        SLFG:Fire("APPLICANTS_CHANGED")
        SLFG:Fire("SEARCH_RESULTS_UPDATED")
    else
        SLFG.WhisperLeader(entry, roles, activityID)
    end
end

function SLFG.WithdrawApplication(leaderKey)
    local app = SLFG.myApplications[leaderKey]
    if not app then return end
    if app.whisperTarget then
        SLFG.SendPacket("CAN", { SLFG.GetMyFullName() }, "WHISPER", app.whisperTarget)
    end
    SLFG.myApplications[leaderKey] = nil
    SLFG:Fire("APPLICANTS_CHANGED")
    SLFG:Fire("SEARCH_RESULTS_UPDATED")
end

function SLFG.WhisperLeader(entry, roles, activityID)
    if not entry then return end
    local target = entry.whisperTarget or SLFG.WhisperTarget(entry.leaderName)
    if not target then return end

    local db = SLFG.GetDB()
    if db and db.whisperMode == "chatbox" then
        if type(ChatFrameUtil) == "table" and type(ChatFrameUtil.SendTell) == "function" then
            ChatFrameUtil.SendTell(target)
        end
        return
    end

    local actID = activityID or (entry.activityIDs and entry.activityIDs[1]) or 0
    local dungeon = SLFG.GetActivityDisplayName(actID)
    local roleNames = {}
    if roles and roles.TANK then roleNames[#roleNames + 1] = SLFG.L.ROLE_TANK end
    if roles and roles.HEALER then roleNames[#roleNames + 1] = SLFG.L.ROLE_HEALER end
    if roles and roles.DAMAGER then roleNames[#roleNames + 1] = SLFG.L.ROLE_DAMAGER end
    local roleStr = #roleNames > 0 and table.concat(roleNames, "/") or SLFG.L.ROLE_DAMAGER

    local myLevel = (type(UnitLevel) == "function" and SLFG.ReadableNum(UnitLevel("player"), 60)) or 60
    local classLoc = (type(UnitClass) == "function" and select(1, UnitClass("player"))) or ""
    local spec = SLFG.GetMySpecInfo()

    local msg = (db and db.askWhisperTemplate) or "Hi! %role% (%level% %class%) for %dungeon%."
    msg = msg:gsub("%%dungeon%%", dungeon)
    msg = msg:gsub("%%role%%", roleStr)
    msg = msg:gsub("%%level%%", tostring(myLevel))
    msg = msg:gsub("%%class%%", tostring(classLoc))
    msg = msg:gsub("%%spec%%", tostring(spec))
    msg = SLFG.TruncateUTF8(msg, 250)

    if type(C_ChatInfo) == "table" and type(C_ChatInfo.SendChatMessage) == "function" then
        pcall(C_ChatInfo.SendChatMessage, msg, "WHISPER", nil, target)
        if entry.leaderKey then
            SLFG.whisperedLeaders[entry.leaderKey] = true
            SLFG:Fire("SEARCH_RESULTS_UPDATED")
        end
    end
end

function SLFG.InvitePlayer(targetName, key)
    local target = SLFG.WhisperTarget(targetName)
    if not target then return end
    if type(C_PartyInfo) == "table" and type(C_PartyInfo.InviteUnit) == "function" then
        pcall(C_PartyInfo.InviteUnit, target)
    end
    if key and SLFG.applicants[key] then
        if SLFG.applicants[key].source == "addon" then
            SLFG.SendPacket("STS", { "INVITED" }, "WHISPER", target)
        end
        SLFG.applicants[key].status = "INVITED"
        SLFG:Fire("APPLICANTS_CHANGED")
    end
end

function SLFG.DeclineApplicant(key)
    local app = SLFG.applicants[key]
    if not app then return end
    if app.source == "addon" and app.whisperTarget then
        SLFG.SendPacket("STS", { "DECLINED" }, "WHISPER", app.whisperTarget)
    end
    SLFG.applicants[key] = nil
    SLFG:Fire("APPLICANTS_CHANGED")
end

function SLFG.PingSoloPlayer(entry, activityID, note)
    if not entry or not entry.isAddonUser then return end
    local target = entry.whisperTarget or SLFG.WhisperTarget(entry.leaderName)
    if not target then return end
    local members = (type(GetNumGroupMembers) == "function" and GetNumGroupMembers()) or 1
    if members < 1 then members = 1 end

    SLFG.SendPacket("OFR", {
        SLFG.GetMyFullName(),
        SLFG.GetMyClassFile(),
        members,
        activityID or (entry.activityIDs and entry.activityIDs[1]) or 0,
        SLFG.GetPrimaryLangTag(),
        SLFG.TruncateUTF8(note or "", 70),
    }, "WHISPER", target)

    entry.offered = true
    SLFG:Fire("SEARCH_RESULTS_UPDATED")
end

-------------------------------------------------------------------------------
-- Stats for the footer
-------------------------------------------------------------------------------
local ONLINE_TTL = 600
function SLFG.GetUserStats()
    local db = SLFG.GetDB()
    local accounts, chars = 0, 0
    for _ in pairs(db.seenAccounts or {}) do accounts = accounts + 1 end
    for _ in pairs(db.seenChars or {}) do chars = chars + 1 end
    local now = Now()
    local online, onlineAcc = 0, {}
    for _, u in pairs(SLFG.addonUsers) do
        if (now - (u.seenAt or 0)) <= ONLINE_TTL then
            if u.accountID then
                if not onlineAcc[u.accountID] then onlineAcc[u.accountID] = true; online = online + 1 end
            else
                online = online + 1
            end
        end
    end
    -- include myself
    return accounts + 1, chars + 1, online + 1
end

-------------------------------------------------------------------------------
-- Search & Unified Result Merging (Blizzard C_LFGList + Simple LFG Mesh)
-------------------------------------------------------------------------------
function SLFG.ExecuteSearch(mode, filters)
    SLFG.searchState.lastSearchMode = mode or "GROUP"
    SLFG.searchState.searching = true
    SLFG.searchState.lockdown = false
    SLFG.searchState.results = {}
    SLFG.searchState.rebuildGeneration = (SLFG.searchState.rebuildGeneration or 0) + 1
    SLFG:Fire("SEARCH_RESULTS_LOADING")

    -- Broadcast lightweight mesh refresh
    SLFG.BroadcastMesh("R", {})

    -- Blizzard search returns both group and solo-player listings. The result
    -- merger separates them by member count and the active search mode.
    if type(C_LFGList) == "table" and type(C_LFGList.Search) == "function" then
        local catID = (filters and filters.categoryID) or 2
        local actIDs = (filters and filters.activityIDs and #filters.activityIDs > 0) and filters.activityIDs or nil
        if not actIDs and type(C_LFGList.GetAvailableActivities) == "function" then
            local ok, avail = pcall(C_LFGList.GetAvailableActivities, catID)
            if ok and type(avail) == "table" then actIDs = avail end
        end
        local langFilter, serverTags, singleServerTag = SLFG.BuildLFGListLanguageFilter(filters)
        SLFG.searchState.serverLangTags = serverTags
        SLFG.searchState.singleServerLang = singleServerTag
        pcall(C_LFGList.Search, catID, 0, 0, langFilter, false, nil, actIDs)
    end

    if searchTimer then searchTimer:Cancel() end
    searchTimer = C_Timer.NewTimer(SEARCH_TIMEOUT, function()
        searchTimer = nil
        if SLFG.searchState.searching then
            SLFG.searchState.searching = false
            SLFG.RebuildFilteredResults()
        end
    end)
end

local function MatchesFilters(entry, mode, f)
    if not f then return true end

    local function ServerGuaranteesWanted(wanted)
        local srv = SLFG.searchState.serverLangTags
        if not entry.resultID or type(srv) ~= "table" or not next(srv) then return false end
        for tag in pairs(srv) do
            if not wanted[tag] then return false end
        end
        return true
    end

    local function MatchesLanguageSet(wanted)
        if entry.isAddonUser or (entry.lang and not entry.langUncertain) then
            if entry.lang and wanted[entry.lang] then return true end
            for _, tag in ipairs(entry.languages or {}) do
                if wanted[tag] then return true end
            end
            return false
        end
        if ServerGuaranteesWanted(wanted) then
            return true
        end
        if entry.lang then
            if wanted[entry.lang] then return true end
            for _, tag in ipairs(entry.languages or {}) do
                if wanted[tag] then return true end
            end
            return false
        end
        return true
    end

    -- Keep group and solo listings in their respective search tabs.
    if mode == "PLAYER" and entry.listingMode == "GROUP" then
        return false
    elseif mode == "GROUP" and entry.listingMode == "SOLO" then
        return false
    end

    if SLFG.UI and SLFG.UI.hidden and entry.leaderKey and SLFG.UI.hidden[entry.leaderKey] then
        return false
    end

    if f.addonOnly and not entry.isAddonUser then
        return false
    end

    if f.categoryID and f.categoryID > 0 and entry.categoryID and entry.categoryID > 0 and entry.categoryID ~= f.categoryID then
        return false
    end

    if type(f.activityIDs) == "table" and #f.activityIDs > 0 then
        local match = false
        for _, a in ipairs(entry.activityIDs or {}) do
            for _, wanted in ipairs(f.activityIDs) do
                if a == wanted then match = true; break end
            end
            if match then break end
        end
        if not match then return false end
    end

    local selectedPlaystyleCount = 0
    for _, playstyle in ipairs(SLFG.PLAYSTYLES) do
        if f.playstyles and f.playstyles[playstyle.key] then
            selectedPlaystyleCount = selectedPlaystyleCount + 1
        end
    end
    if selectedPlaystyleCount > 0 and selectedPlaystyleCount < #SLFG.PLAYSTYLES then
        local hasMatchingPlaystyle = false
        for _, playstyle in ipairs(SLFG.PLAYSTYLES) do
            if playstyle.value == entry.generalPlaystyle and f.playstyles[playstyle.key] then
                hasMatchingPlaystyle = true
                break
            end
        end
        if not hasMatchingPlaystyle then
            return false
        end
    end

    if f.searchText and f.searchText ~= "" then
        local q = f.searchText:lower()
        local hay = ((entry.leaderName or "") .. " " .. (entry.note or "") .. " " .. (entry.activityName or "")):lower()
        if not hay:find(q, 1, true) then
            return false
        end
    end

    if f.sameLanguageOnly then
        local _, myLangs = SLFG.GetMyLanguages()
        if not MatchesLanguageSet(myLangs) then
            return false
        end
    elseif type(f.languages) == "table" and next(f.languages) ~= nil then
        local selected = {}
        for tag, enabled in pairs(f.languages) do
            if enabled then selected[tag] = true end
        end
        if next(selected) and not MatchesLanguageSet(selected) then
            return false
        end
    end

    if type(f.roles) == "table" then
        local hasIncludedRole, includedRoleMatches = false, false
        local function GroupHasRole(role)
            if entry.memberCounts and tonumber(entry.memberCounts[role]) and tonumber(entry.memberCounts[role]) > 0 then
                return true
            end
            for _, member in ipairs(entry.members or {}) do
                if member.role == role then return true end
            end
            return false
        end
        for role, state in pairs(f.roles) do
            if state == true or state == "include" then
                hasIncludedRole = true
                if mode == "GROUP" then
                    if GroupHasRole(role) then includedRoleMatches = true end
                elseif entry.rolesKnown ~= false and entry.roles and entry.roles[role] then
                    includedRoleMatches = true
                end
            elseif state == "exclude" then
                if mode == "GROUP" then
                    if GroupHasRole(role) then return false end
                elseif entry.roles and entry.roles[role] then
                    return false
                end
            end
        end
        if hasIncludedRole and not includedRoleMatches then return false end
    end

    if (f.minLevel and f.minLevel > 0) or (f.maxLevel and f.maxLevel > 0) then
        if type(entry.level) ~= "number" then return false end
        if f.minLevel and f.minLevel > 0 and entry.level < f.minLevel then return false end
        if f.maxLevel and f.maxLevel > 0 and entry.level > f.maxLevel then return false end
    end

    if type(f.classes) == "table" then
        local hasIncludedClass, includedClassMatches = false, false
        local presentClasses = {}
        if entry.classFile then presentClasses[entry.classFile] = true end
        for _, member in ipairs(entry.members or {}) do
            if member.classFile then presentClasses[member.classFile] = true end
        end
        for classFile, state in pairs(f.classes) do
            if state == true or state == "include" then
                hasIncludedClass = true
                if presentClasses[classFile] then includedClassMatches = true end
            elseif state == "exclude" and presentClasses[classFile] then
                return false
            end
        end
        if hasIncludedClass and not includedClassMatches then return false end
    end

    if f.noBossesDefeated and entry.bossesDefeated and #entry.bossesDefeated > 0 then
        return false
    end

    if f.maxMeters and f.maxMeters ~= 0 then
        if f.maxMeters == -1 then
            if entry.distStatus == "continent" or entry.distStatus == "unknown" then
                return false
            end
        elseif type(entry.distMeters) ~= "number" or entry.distMeters > f.maxMeters then
            return false
        end
    end

    return true
end

local function GetSliceMs()
    return (type(debugprofilestop) == "function" and debugprofilestop()) or 0
end

local function RebuildFilteredResultsNow(generation)
    local mode = SLFG.searchState.lastSearchMode or "GROUP"
    local cdb = SLFG.GetCharDB()
    local filters = (mode == "PLAYER") and cdb.playerSearchFilters or cdb.groupSearchFilters
    local myKey = SLFG.GetMyKey()
    local now = Now()
    local sliceStart = GetSliceMs()

    local function MaybeYield()
        if (GetSliceMs() - sliceStart) >= 3.5 then
            coroutine.yield()
            sliceStart = GetSliceMs()
        end
    end

    local wantedActsSet = nil
    if filters and type(filters.activityIDs) == "table" and #filters.activityIDs > 0 then
        wantedActsSet = {}
        for _, wid in ipairs(filters.activityIDs) do wantedActsSet[wid] = true end
    end

    local merged = {}
    local byKey = {}

    -- 1. Read Blizzard C_LFGList results safely (zero background WHISPER probes!)
    SLFG.searchState.lockdown = false
    if type(C_LFGList) == "table" and type(C_LFGList.GetSearchResults) == "function" then
        local ok, a, b = pcall(C_LFGList.GetSearchResults)
        local ids = ok and (type(a) == "table" and a or b)
        if type(ids) == "table" then
            local accessibleCount = 0
            local wantGroup = (mode == "GROUP")
            for _, id in ipairs(ids) do
                MaybeYield()
                if SLFG.IsAccessible(id) then
                    local raw = SLFG.ReadableTable(C_LFGList.GetSearchResultInfo(id))
                    if raw then
                        accessibleCount = accessibleCount + 1
                        local leaderName = SLFG.ReadableStr(raw.leaderName)
                        local isDelisted = SLFG.Readable(raw.isDelisted, false)
                        local numMembers = SLFG.ReadableNum(raw.numMembers, 1)
                        local acts = SLFG.ReadableTable(raw.activityIDs) or {}
                        if leaderName and not isDelisted then
                            local key = SLFG.CanonicalKey(leaderName)
                            if key and key ~= myKey
                               and not (SLFG.UI and SLFG.UI.hidden and SLFG.UI.hidden[key]) then
                                local isGroup = (numMembers > 1)
                                local addonUser = SLFG.addonUsers[key]
                                if addonUser and addonUser.listing and addonUser.listing.active then
                                    isGroup = (addonUser.listing.mode == "GROUP")
                                end

                                local matchedActs = acts
                                if wantedActsSet then
                                    matchedActs = {}
                                    for _, aID in ipairs(acts) do
                                        if wantedActsSet[aID] then
                                            matchedActs[#matchedActs + 1] = aID
                                        end
                                    end
                                end

                                local actID = matchedActs[1] or acts[1] or 0
                                local actInfo = SLFG.ACTIVITIES[actID]
                                local catID = actInfo and actInfo.cat or 2
                                local passEarly = (isGroup == wantGroup)
                                    and (not wantedActsSet or #matchedActs > 0)
                                    and (not (filters and filters.addonOnly) or addonUser ~= nil)
                                    and (not (filters and filters.categoryID and filters.categoryID > 0) or catID == filters.categoryID)

                                if passEarly then
                                    local pInfo = SLFG.ReadableTable(C_LFGList.GetSearchResultPlayerInfo(id, 1))
                                    local areaName = pInfo and SLFG.ReadableStr(pInfo.areaName)
                                    local classFile = pInfo and SLFG.ReadableStr(pInfo.classFilename)
                                    local level = pInfo and SLFG.ReadableNum(pInfo.level)
                                    local assignedRole = pInfo and SLFG.ReadableStr(pInfo.assignedRole)
                                    local lfgRoles = pInfo and SLFG.ReadableTable(pInfo.lfgRoles)

                                    local roles = { TANK = false, HEALER = false, DAMAGER = false }
                                    local rolesKnown = false
                                    if isGroup then
                                        roles = { TANK = true, HEALER = true, DAMAGER = true }
                                        rolesKnown = true
                                    elseif lfgRoles then
                                        roles = {
                                            TANK = SLFG.Readable(lfgRoles.tank, false) == true,
                                            HEALER = SLFG.Readable(lfgRoles.healer, false) == true,
                                            DAMAGER = SLFG.Readable(lfgRoles.dps, false) == true,
                                        }
                                        rolesKnown = roles.TANK or roles.HEALER or roles.DAMAGER
                                    elseif assignedRole and assignedRole ~= "" then
                                        roles = {
                                            TANK = (assignedRole == "TANK"),
                                            HEALER = (assignedRole == "HEALER"),
                                            DAMAGER = (assignedRole == "DAMAGER"),
                                        }
                                        rolesKnown = true
                                    end

                                    local maxMembers = SLFG.GetActivityMaxPlayers(actID)
                                    local memberCounts
                                    if isGroup and type(C_LFGList.GetSearchResultMemberCounts) == "function" then
                                        local okMC, mc = pcall(C_LFGList.GetSearchResultMemberCounts, id)
                                        if okMC then memberCounts = SLFG.ReadableTable(mc) end
                                    end

                                    local members = {}
                                    if isGroup then
                                        for mi = 1, math.min(numMembers, 40) do
                                            MaybeYield()
                                            local mInfo = SLFG.ReadableTable(C_LFGList.GetSearchResultPlayerInfo(id, mi))
                                            if mInfo then
                                                local memberName = SLFG.ReadableStr(mInfo.name, "?")
                                                local memberAreaName = SLFG.ReadableStr(mInfo.areaName, "")
                                                local memberKey = SLFG.CanonicalKey(memberName)
                                                local memberAddonUser = memberKey and SLFG.addonUsers[memberKey]
                                                local memberDistMeters, memberDistStatus
                                                if memberAddonUser and memberAddonUser.pos and memberAddonUser.pos.valid then
                                                    memberDistMeters, memberDistStatus = SLFG.GetDistanceToActivities(memberAddonUser.pos, matchedActs)
                                                else
                                                    memberDistMeters, memberDistStatus = SLFG.EstimateZoneDistanceToActivities(memberAreaName, matchedActs)
                                                end
                                                members[#members + 1] = {
                                                    name = memberName,
                                                    classFile = SLFG.ReadableStr(mInfo.classFilename, "WARRIOR"),
                                                    role = SLFG.ReadableStr(mInfo.assignedRole),
                                                    level = SLFG.ReadableNum(mInfo.level, 60),
                                                    isLeader = SLFG.Readable(mInfo.isLeader, false),
                                                    areaName = memberAreaName,
                                                    distMeters = memberDistMeters,
                                                    distStatus = memberDistStatus,
                                                }
                                            end
                                        end
                                    end

                                    local distMeters, distStatus
                                    if addonUser and addonUser.pos and addonUser.pos.valid then
                                        distMeters, distStatus = SLFG.GetDistanceToActivities(addonUser.pos, matchedActs)
                                    else
                                        distMeters, distStatus = SLFG.EstimateZoneDistanceToActivities(areaName, matchedActs)
                                    end

                                    local bosses
                                    if isGroup and type(C_LFGList.GetSearchResultEncounterInfo) == "function" then
                                        local okEnc, enc = pcall(C_LFGList.GetSearchResultEncounterInfo, id)
                                        if okEnc then bosses = SLFG.ReadableTable(enc) end
                                    end

                                    local languages = addonUser
                                        and SLFG.ParseLanguageTags(addonUser.lang)
                                        or nil
                                    if addonUser and addonUser.extraLangs then
                                        for _, tag in ipairs(SLFG.ParseLanguageTags(addonUser.extraLangs)) do
                                            languages[#languages + 1] = tag
                                        end
                                    end
                                    local lang = languages and languages[1] or nil
                                    local langSource = lang and "Simple LFG Forever" or nil
                                    local langUncertain = false
                                    if not lang then
                                        lang, langSource, languages, langUncertain =
                                            SLFG.DetectExternalLanguageWithSource(leaderName, key)
                                    end
                                    if not lang and SLFG.searchState.singleServerLang then
                                        lang = SLFG.searchState.singleServerLang
                                        languages = { lang }
                                        langSource = "Blizzard LFG"
                                        langUncertain = false
                                    end
                                    local e = {
                                        resultID = id,
                                        leaderKey = key,
                                        leaderName = SLFG.SplitRealm(leaderName) or leaderName,
                                        whisperTarget = SLFG.WhisperTarget(leaderName),
                                        classFile = (addonUser and addonUser.classFile) or classFile,
                                        level = (addonUser and addonUser.level) or level,
                                        spec = (addonUser and addonUser.spec) or "",
                                        numMembers = numMembers,
                                        maxMembers = maxMembers,
                                        memberCounts = memberCounts,
                                        members = members,
                                        activityIDs = matchedActs,
                                        generalPlaystyle = (addonUser and addonUser.listing
                                            and SLFG.IsPlaystyle(addonUser.listing.generalPlaystyle)
                                            and addonUser.listing.generalPlaystyle)
                                            or SLFG.ReadableNum(raw.generalPlaystyle),
                                        categoryID = catID,
                                        activityName = SLFG.GetActivityDisplayName(actID),
                                        note = SLFG.ReadableStr(raw.comment, ""),
                                        roles = (addonUser and addonUser.listing and addonUser.listing.roles) or roles,
                                        rolesKnown = (addonUser and addonUser.listing and addonUser.listing.roles ~= nil) or rolesKnown,
                                        lang = lang,
                                        languages = languages or (lang and { lang }) or {},
                                        langSource = langSource,
                                        langUncertain = langUncertain or not lang,
                                        listingMode = isGroup and "GROUP" or "SOLO",
                                        isAddonUser = (addonUser ~= nil),
                                        distMeters = distMeters,
                                        distStatus = distStatus,
                                        areaName = areaName or "",
                                        bossesDefeated = bosses,
                                    }
                                    byKey[key] = e
                                    merged[#merged + 1] = e
                                end
                            end
                        end
                    end
                end
            end
            if #ids > 0 and accessibleCount == 0 then
                SLFG.searchState.lockdown = true
            end
        end
    end

    -- 2. Merge Simple LFG Forever Mesh Listings (for players not in Blizzard LFG)
    for key, u in pairs(SLFG.addonUsers) do
        MaybeYield()
        if (now - (u.seenAt or 0)) > PRUNE_TTL then
            SLFG.addonUsers[key] = nil
        elseif u.listing and u.listing.active and not byKey[key] and key ~= myKey then
            local isGroup = (u.listing.mode == "GROUP")
            if isGroup == (mode == "GROUP") then
                local acts = u.listing.activityIDs or {}
                local matchedActs = acts
                if wantedActsSet then
                    matchedActs = {}
                    for _, aID in ipairs(acts) do
                        if wantedActsSet[aID] then matchedActs[#matchedActs + 1] = aID end
                    end
                end
                local actID = matchedActs[1] or acts[1] or 0
                local distMeters, distStatus = SLFG.GetDistanceToActivities(u.pos, matchedActs)
                local e = {
                    leaderKey = key,
                    leaderName = u.name,
                    whisperTarget = u.whisperTarget,
                    classFile = u.classFile,
                    level = u.level,
                    spec = u.spec or "",
                    numMembers = u.listing.numMembers or 1,
                    maxMembers = 5,
                    activityIDs = matchedActs,
                    generalPlaystyle = u.listing.generalPlaystyle,
                    categoryID = u.listing.categoryID or 2,
                    activityName = SLFG.GetActivityDisplayName(actID),
                    note = u.listing.note or "",
                    roles = u.listing.roles or { TANK = true, HEALER = true, DAMAGER = true },
                    rolesKnown = true,
                    lang = u.lang,
                    languages = SLFG.ParseLanguageTags(tostring(u.lang or "") .. "," .. (u.extraLangs or "")),
                    langSource = u.lang and "Simple LFG Forever" or nil,
                    listingMode = isGroup and "GROUP" or "SOLO",
                    isAddonUser = true,
                    distMeters = distMeters,
                    distStatus = distStatus,
                    areaName = "",
                }
                merged[#merged + 1] = e
            end
        end
    end

    -- 3. Filter & Sort
    local filtered = {}
    for _, e in ipairs(merged) do
        MaybeYield()
        if MatchesFilters(e, mode, filters) then
            filtered[#filtered + 1] = e
        end
    end

    local sortBy = (filters and filters.sortBy) or "distance"
    table.sort(filtered, function(a, b)
        if sortBy == "members" then
            if a.numMembers ~= b.numMembers then return a.numMembers > b.numMembers end
        elseif sortBy == "name" then
            return (a.leaderName or "") < (b.leaderName or "")
        end
        local da = (type(a.distMeters) == "number") and a.distMeters or 999999
        local db = (type(b.distMeters) == "number") and b.distMeters or 999999
        if da ~= db then return da < db end
        if a.isAddonUser ~= b.isAddonUser then return a.isAddonUser end
        return (a.leaderName or "") < (b.leaderName or "")
    end)

    if generation ~= SLFG.searchState.rebuildGeneration then return end
    SLFG.searchState.results = filtered
    SLFG.searchState.loading = false
    SLFG:Fire("SEARCH_RESULTS_UPDATED")
end

function SLFG.RebuildFilteredResults()
    local state = SLFG.searchState
    state.rebuildGeneration = (state.rebuildGeneration or 0) + 1
    local generation = state.rebuildGeneration
    state.loading = state.searching == true
    if state.loading then
        SLFG:Fire("SEARCH_RESULTS_LOADING")
    end

    local rebuild = coroutine.create(function()
        RebuildFilteredResultsNow(generation)
    end)

    local function ContinueRebuild()
        if generation ~= state.rebuildGeneration then return end
        local ok, err = coroutine.resume(rebuild)
        if not ok then
            state.loading = false
            SLFG:Fire("SEARCH_RESULTS_UPDATED")
            if type(geterrorhandler) == "function" then
                geterrorhandler()(err)
            else
                error(err)
            end
            return
        end
        if coroutine.status(rebuild) ~= "dead" then
            C_Timer.After(0, ContinueRebuild)
        end
    end

    ContinueRebuild()
end

-------------------------------------------------------------------------------
-- Blizzard LFG Events & Zero-Taint Listing Sync
-------------------------------------------------------------------------------
SLFG:RegisterWoWEvent("LFG_LIST_SEARCH_RESULTS_RECEIVED", function()
    SLFG.searchState.searching = false
    if searchTimer then searchTimer:Cancel(); searchTimer = nil end
    SLFG.RebuildFilteredResults()
end)

SLFG:RegisterWoWEvent("LFG_LIST_SEARCH_FAILED", function()
    SLFG.searchState.searching = false
    if searchTimer then searchTimer:Cancel(); searchTimer = nil end
    SLFG.RebuildFilteredResults()
end)

SLFG:RegisterWoWEvent("LFG_LIST_SEARCH_RESULT_UPDATED", function()
    ScheduleMeshRebuild(0.25)
end)

local function SyncBlizzardActiveEntry(silent)
    if type(C_LFGList) ~= "table" or type(C_LFGList.HasActiveEntryInfo) ~= "function" then return end
    local ok, has = pcall(C_LFGList.HasActiveEntryInfo)
    if ok and has == true then
        local ok2, entry = pcall(C_LFGList.GetActiveEntryInfo)
        local acts = ok2 and type(entry) == "table" and SLFG.ReadableTable(entry.activityIDs)
        if acts and #acts > 0 then
            local cdb = SLFG.GetCharDB()
            cdb.ownListing.active = true
            cdb.ownListing.activityIDs = CopyTable(acts)
            local generalPlaystyle = SLFG.ReadableNum(entry.generalPlaystyle)
            cdb.ownListing.generalPlaystyle = SLFG.IsPlaystyle(generalPlaystyle) and generalPlaystyle or nil
            if not silent then
                SLFG.BroadcastPresence()
            end
            SLFG:Fire("OWN_LISTING_CHANGED")
        end
    end
end

SLFG:RegisterWoWEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE", function()
    SyncBlizzardActiveEntry(false)
end)

SLFG:On("MESH_READY", function()
    SyncBlizzardActiveEntry(true)
    SLFG.BroadcastPresence()
    C_Timer.After(2.2, function()
        SLFG.BroadcastMesh("R", {})
    end)
end)

SLFG:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function()
    C_Timer.After(4, function()
        if not SLFG.GetMeshChannelID() then
            SLFG.BroadcastPresence()
            SLFG.BroadcastMesh("R", {})
        end
    end)
end)

-- Periodic presence heartbeat (every 75s) so online addon users stay visible
C_Timer.NewTicker(75, SLFG.BroadcastPresence)

-- Live position heartbeat for pending applications (every 15s if moved > 25m)
C_Timer.NewTicker(15, function()
    local hasPending = false
    for _, app in pairs(SLFG.myApplications) do
        if app.status == "PENDING" and app.whisperTarget then
            hasPending = true
            break
        end
    end
    if not hasPending then return end

    local pos = SLFG.GetPlayerWorldPos()
    if not pos.valid then return end
    local dx = pos.wx - lastPosSent.wx
    local dy = pos.wy - lastPosSent.wy
    if (dx * dx + dy * dy) > (25 * 25) then
        lastPosSent.wx, lastPosSent.wy = pos.wx, pos.wy
        for _, app in pairs(SLFG.myApplications) do
            if app.status == "PENDING" and app.whisperTarget then
                SLFG.SendPacket("POS", {
                    pos.continent,
                    math.floor(pos.wx + 0.5),
                    math.floor(pos.wy + 0.5),
                    pos.instanceMapID,
                }, "WHISPER", app.whisperTarget)
            end
        end
    end
end)

-------------------------------------------------------------------------------
-- Optional Anti-Spam Whisper Catcher (while listed)
-------------------------------------------------------------------------------
local LFG_KEYWORDS = { "inv", "lfg", "tank", "heal", "heiler", "dps", "dd", "lvl", "level", "bin dabei", "mit" }

local function LooksLikeLFGWhisper(msg)
    local lower = msg:lower()
    if lower:find("^%+") then return true end
    for _, kw in ipairs(LFG_KEYWORDS) do
        if lower:find(kw, 1, true) then return true end
    end
    return false
end

local addChatFilter = (type(ChatFrameUtil) == "table" and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
if type(addChatFilter) == "function" then
    addChatFilter("CHAT_MSG_WHISPER", function(_, _, msg, sender, ...)
        local db = SLFG.GetDB()
        if not db or db.whisperCatcher == "off" then return false end
        local cdb = SLFG.GetCharDB()
        local isListed = (cdb and cdb.ownListing and cdb.ownListing.active)
        if not isListed then return false end

        if not SLFG.IsAccessible(msg) or not SLFG.IsAccessible(sender) then
            return false
        end
        if type(msg) ~= "string" or type(sender) ~= "string" then return false end

        local key = SLFG.CanonicalKey(sender)
        if not key or key == SLFG.GetMyKey() then return false end
        if not LooksLikeLFGWhisper(msg) then return false end

        local cleanName = SLFG.SplitRealm(sender) or sender
        local langSource
        local lang = SLFG.addonUsers[key] and SLFG.addonUsers[key].lang
        if lang then
            langSource = "Simple LFG Forever"
        else
            lang, langSource = SLFG.DetectExternalLanguageWithSource(cleanName, key)
        end

        SLFG.applicants[key] = {
            key = key,
            name = cleanName,
            whisperTarget = SLFG.WhisperTarget(sender),
            classFile = (SLFG.addonUsers[key] and SLFG.addonUsers[key].classFile) or "WARRIOR",
            level = (SLFG.addonUsers[key] and SLFG.addonUsers[key].level) or 60,
            spec = (SLFG.addonUsers[key] and SLFG.addonUsers[key].spec) or "",
            roles = { TANK = false, HEALER = false, DAMAGER = true },
            lang = lang,
            langSource = langSource,
            pos = (SLFG.addonUsers[key] and SLFG.addonUsers[key].pos) or { valid = false },
            activityID = (cdb.ownListing.activityIDs and cdb.ownListing.activityIDs[1]) or 0,
            note = msg,
            source = "whisper",
            status = "PENDING",
            appliedAt = Now(),
        }
        SLFG:Fire("APPLICANTS_CHANGED")
        SLFG:Fire("NEW_APPLICANT_NOTIFY", SLFG.applicants[key])

        return (db.whisperCatcher == "suppress")
    end)
end
