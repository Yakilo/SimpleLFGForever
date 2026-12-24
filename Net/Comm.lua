local addonName, SLFG = ...

local PREFIX = "SLFGF1"
SLFG.COMM_PREFIX = PREFIX

local MAX_BYTES = 250
local BURST_MAX = 4
local REFILL_RATE = 1 / 0.35 -- ~2.85 msgs/sec
local tokens = BURST_MAX
local lastRefill = 0
local outQueue = {}
local flushTimer = nil
local holdUntil = 0

local factionChannelName = nil
local channelWalkIndex = 1
local channelJoined = false
local channelPausedUntil = 0
local lastReadyChannel = nil
local packetsSent = 0
local packetsRecv = 0
local lastChannelSendAt = -999
local lastSendErr = nil
local CHANNEL_MIN_GAP = 1.6
local watchdogStarted = false
local silentWhisperUntil = {} -- [canonicalKey] = GetTime() + 5

local function Now()
    return (type(GetTime) == "function" and GetTime()) or 0
end

local function IsLocked()
    if Now() < holdUntil then return true end
    if type(C_ChatInfo) == "table" and type(C_ChatInfo.InChatMessagingLockdown) == "function" then
        local ok, locked = pcall(C_ChatInfo.InChatMessagingLockdown)
        if ok and SLFG.Readable(locked, false) == true then
            return true
        end
    end
    return false
end

local function GetMeshChannelBase()
    local faction = (type(UnitFactionGroup) == "function" and UnitFactionGroup("player")) or "Neutral"
    local suffix = (faction == "Alliance" and "A") or (faction == "Horde" and "H") or "N"
    return "SLFGFNet" .. suffix
end

local function CurrentMeshChannelName()
    local base = GetMeshChannelBase()
    if channelWalkIndex <= 1 then return base end
    return base .. tostring(channelWalkIndex)
end

local function HideChannelFromChatFrames(chanName)
    if not chanName then return end
    for i = 1, 10 do
        local cf = _G["ChatFrame" .. i]
        if cf and type(ChatFrame_RemoveChannel) == "function" then
            pcall(ChatFrame_RemoveChannel, cf, chanName)
        end
        if type(RemoveChatWindowChannel) == "function" then
            pcall(RemoveChatWindowChannel, i, chanName)
        end
    end
end

local function CheckMeshReady()
    local id = SLFG.GetMeshChannelID()
    if id and factionChannelName then
        channelJoined = true
        HideChannelFromChatFrames(factionChannelName)
        if lastReadyChannel ~= (factionChannelName .. ":" .. tostring(id)) then
            lastReadyChannel = factionChannelName .. ":" .. tostring(id)
            SLFG:Fire("MESH_READY", factionChannelName, id)
        end
        return true
    end
    return false
end

function SLFG.GetMeshStatus()
    return factionChannelName, SLFG.GetMeshChannelID(), packetsSent, packetsRecv, lastSendErr
end

local function JoinMeshChannel()
    if Now() < channelPausedUntil then return end
    if type(JoinTemporaryChannel) ~= "function" and type(JoinChannelByName) ~= "function" then return end
    local name = CurrentMeshChannelName()
    factionChannelName = name
    if type(JoinTemporaryChannel) == "function" then
        pcall(JoinTemporaryChannel, name)
    else
        pcall(JoinChannelByName, name)
    end
    HideChannelFromChatFrames(name)
    if not CheckMeshReady() and type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(2.0, CheckMeshReady)
    end
end

function SLFG.GetMeshChannelID()
    if not factionChannelName or type(GetChannelName) ~= "function" then return nil end
    local ok, id = pcall(GetChannelName, factionChannelName)
    if ok and type(id) == "number" and id > 0 then
        return id
    end
    return nil
end

local function RefillTokens()
    local t = Now()
    if lastRefill == 0 then lastRefill = t end
    local dt = math.max(0, t - lastRefill)
    tokens = math.min(BURST_MAX, tokens + dt * REFILL_RATE)
    lastRefill = t
end

local function FlushQueue()
    flushTimer = nil
    if #outQueue == 0 then return end
    if IsLocked() then
        flushTimer = C_Timer.NewTimer(1.5, FlushQueue)
        return
    end

    RefillTokens()
    while #outQueue > 0 and tokens >= 1 do
        local item = outQueue[1]
        local target = item.target
        if item.dist == "CHANNEL" then
            target = SLFG.GetMeshChannelID()
            if not target then
                table.remove(outQueue, 1)
                break
            end
            local elapsed = Now() - lastChannelSendAt
            if elapsed < CHANNEL_MIN_GAP then
                if not flushTimer then
                    flushTimer = C_Timer.NewTimer(CHANNEL_MIN_GAP - elapsed + 0.05, FlushQueue)
                end
                break
            end
        elseif item.dist == "GUILD" and (type(IsInGuild) ~= "function" or not IsInGuild()) then
            table.remove(outQueue, 1)
            target = false
        elseif (item.dist == "PARTY" or item.dist == "RAID") and (type(IsInGroup) ~= "function" or not IsInGroup()) then
            table.remove(outQueue, 1)
            target = false
        end

        if target ~= false then
            if item.dist == "WHISPER" and item.kind == "I" and type(target) == "string" then
                local tKey = SLFG.CanonicalKey(target)
                if tKey then
                    silentWhisperUntil[tKey] = Now() + 5
                end
            end
            local ok, res = pcall(C_ChatInfo.SendAddonMessage, PREFIX, item.msg, item.dist, target)
            local r = ok and SLFG.Readable(res, 0) or -1
            if item.dist == "CHANNEL" then
                lastChannelSendAt = Now()
            end
            if r == 11 then -- Chat lockdown
                holdUntil = Now() + 2
                break
            elseif r == 3 or r == 8 then -- Throttled
                item.tries = (item.tries or 0) + 1
                holdUntil = Now() + 1.8
                if item.tries >= 5 then table.remove(outQueue, 1) end
                break
            else
                table.remove(outQueue, 1)
                tokens = tokens - 1
                if r == 0 then
                    packetsSent = packetsSent + 1
                    lastSendErr = nil
                else
                    lastSendErr = r
                end
            end
        end
    end

    if #outQueue > 0 and not flushTimer then
        flushTimer = C_Timer.NewTimer(0.4, FlushQueue)
    end
end

function SLFG.SendPacket(msgType, fields, dist, target)
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        return false
    end
    local parts = { msgType }
    if type(fields) == "table" then
        for i = 1, #fields do
            parts[#parts + 1] = SLFG.EscapeField(fields[i])
        end
    end
    local payload = table.concat(parts, "~")
    if #payload > MAX_BYTES then
        payload = SLFG.TruncateUTF8(payload, MAX_BYTES)
    end

    dist = dist or "CHANNEL"
    for _, existing in ipairs(outQueue) do
        if existing.kind == msgType and existing.dist == dist and existing.target == target then
            existing.msg = payload
            return true
        end
    end
    outQueue[#outQueue + 1] = { kind = msgType, msg = payload, dist = dist, target = target, tries = 0 }
    if not flushTimer then
        FlushQueue()
    end
    return true
end

function SLFG.BroadcastMesh(msgType, fields)
    if SLFG.GetMeshChannelID() then
        SLFG.SendPacket(msgType, fields, "CHANNEL")
    end
    if type(IsInGuild) == "function" and IsInGuild() then
        SLFG.SendPacket(msgType, fields, "GUILD")
    end
    if type(IsInGroup) == "function" and IsInGroup() then
        local ch = (type(IsInRaid) == "function" and IsInRaid()) and "RAID" or "PARTY"
        SLFG.SendPacket(msgType, fields, ch)
    end
end

-- Handle password-protected channel walk silently
SLFG:RegisterWoWEvent("CHANNEL_PASSWORD_REQUEST", function(_, chanName)
    if factionChannelName and chanName == factionChannelName then
        if type(StaticPopup_Hide) == "function" then
            pcall(StaticPopup_Hide, "CHAT_CHANNEL_PASSWORD")
        end
        if channelWalkIndex < 5 then
            channelWalkIndex = channelWalkIndex + 1
            C_Timer.After(1, JoinMeshChannel)
        else
            channelPausedUntil = Now() + 1800
        end
    end
end)

SLFG:RegisterWoWEvent("CHAT_MSG_CHANNEL_NOTICE", function(_, noticeType, _, _, _, _, _, _, _, chanBaseName)
    if factionChannelName and type(chanBaseName) == "string" and chanBaseName:lower() == factionChannelName:lower() then
        if noticeType == "YOU_JOINED" or noticeType == "YOU_CHANGED" then
            CheckMeshReady()
        elseif noticeType == "WRONG_PASSWORD" or noticeType == "BANNED" then
            if channelWalkIndex < 5 then
                channelWalkIndex = channelWalkIndex + 1
                C_Timer.After(1, JoinMeshChannel)
            end
        end
    end
end)

local addNoticeFilter = (type(ChatFrameUtil) == "table" and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
if type(addNoticeFilter) == "function" then
    addNoticeFilter("CHAT_MSG_CHANNEL_NOTICE", function(_, _, _, _, _, chanString, _, _, _, _, chanBase)
        local s = SLFG.ReadableStr(chanBase) or SLFG.ReadableStr(chanString)
        if s and s:lower():find("slfgfnet", 1, true) then
            return true
        end
        return false
    end)

    local notFoundPattern = nil
    addNoticeFilter("CHAT_MSG_SYSTEM", function(_, _, msg)
        if not next(silentWhisperUntil) then return false end
        msg = SLFG.ReadableStr(msg)
        if not msg then return false end
        if notFoundPattern == nil then
            local fmt = _G.ERR_CHAT_PLAYER_NOT_FOUND_S
            if type(fmt) == "string" and fmt ~= "" then
                local escaped = fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
                notFoundPattern = "^" .. escaped:gsub("%%%%s", "(.+)") .. "$"
            else
                notFoundPattern = false
            end
        end
        if not notFoundPattern then return false end
        local missingName = msg:match(notFoundPattern)
        if not missingName then return false end
        local key = SLFG.CanonicalKey(missingName)
        local exp = key and silentWhisperUntil[key]
        if exp then
            if Now() <= exp then
                return true
            end
            silentWhisperUntil[key] = nil
        end
        return false
    end)
end

SLFG:RegisterWoWEvent("CHAT_MSG_ADDON", function(_, prefix, message, channel, sender)
    if prefix ~= PREFIX then return end
    message = SLFG.ReadableStr(message)
    sender = SLFG.ReadableStr(sender)
    if not message or not sender then return end

    local parts = {}
    local start = 1
    while true do
        local pos = message:find("~", start, true)
        if not pos then
            parts[#parts + 1] = SLFG.UnescapeField(message:sub(start))
            break
        end
        parts[#parts + 1] = SLFG.UnescapeField(message:sub(start, pos - 1))
        start = pos + 1
    end

    local msgType = parts[1]
    if not msgType or msgType == "" then return end
    packetsRecv = packetsRecv + 1
    SLFG:Fire("COMM_PACKET", msgType, parts, channel, sender)
end)

SLFG:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function()
    if type(C_ChatInfo) == "table" and type(C_ChatInfo.RegisterAddonMessagePrefix) == "function" then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)
    end
    if not CheckMeshReady() then
        C_Timer.After(2.5, JoinMeshChannel)
    end
    if not watchdogStarted and type(C_Timer) == "table" and type(C_Timer.NewTicker) == "function" then
        watchdogStarted = true
        C_Timer.NewTicker(60, function()
            if not SLFG.GetMeshChannelID() then
                JoinMeshChannel()
            else
                CheckMeshReady()
            end
        end)
    end
end)
