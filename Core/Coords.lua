local addonName, SLFG = ...

local YARD_TO_METER = 0.9144

-- Cached 3-corner linear transforms per uiMapID to avoid allocating CreateVector2D every frame
local transforms = {}

local function AskWorldPos(mapID, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function" or type(CreateVector2D) ~= "function" then
        return nil
    end
    local ok, continent, pos = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x, y))
    if not ok or type(continent) ~= "number" or type(pos) ~= "table" or type(pos.GetXY) ~= "function" then
        return nil
    end
    local ok2, wx, wy = pcall(pos.GetXY, pos)
    if not ok2 or type(wx) ~= "number" or type(wy) ~= "number" then
        return nil
    end
    return continent, wx, wy
end

local function GetTransform(mapID)
    local t = transforms[mapID]
    if t ~= nil then return t or nil end

    local c0, n0, w0 = AskWorldPos(mapID, 0, 0)
    local c1, n1, w1 = AskWorldPos(mapID, 1, 0)
    local c2, n2, w2 = AskWorldPos(mapID, 0, 1)
    if not (c0 and c1 and c2) or c0 ~= c1 or c0 ~= c2 then
        transforms[mapID] = false
        return nil
    end
    t = { c = c0, n0 = n0, w0 = w0, nx = n1 - n0, wx = w1 - w0, ny = n2 - n0, wy = w2 - w0 }
    transforms[mapID] = t
    return t
end

function SLFG.MapToWorld(mapID, x, y)
    if type(mapID) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    local t = GetTransform(mapID)
    if t then
        return t.c, t.n0 + x * t.nx + y * t.ny, t.w0 + x * t.wx + y * t.wy
    end
    return AskWorldPos(mapID, x, y)
end

function SLFG.GetPlayerWorldPos()
    local pos = {
        continent = -1,
        wx = 0,
        wy = 0,
        uiMapID = 0,
        instanceMapID = 0,
        zoneName = "",
        valid = false,
    }

    if type(GetInstanceInfo) == "function" then
        local ok, _, instType, _, _, _, _, _, instID = pcall(GetInstanceInfo)
        if ok and type(instID) == "number" and (instType == "party" or instType == "raid") then
            pos.instanceMapID = instID
        end
    end

    if type(C_Map) == "table" and type(C_Map.GetBestMapForUnit) == "function" then
        local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
        mapID = ok and SLFG.ReadableNum(mapID)
        if mapID and mapID > 0 then
            pos.uiMapID = mapID
            if type(C_Map.GetMapInfo) == "function" then
                local okInfo, info = pcall(C_Map.GetMapInfo, mapID)
                if okInfo and type(info) == "table" then
                    pos.zoneName = SLFG.ReadableStr(info.name, "")
                end
            end
            if type(C_Map.GetPlayerMapPosition) == "function" then
                local okPos, vec = pcall(C_Map.GetPlayerMapPosition, mapID, "player")
                if okPos and type(vec) == "table" and type(vec.GetXY) == "function" then
                    local okXY, mx, my = pcall(vec.GetXY, vec)
                    if okXY and type(mx) == "number" and type(my) == "number" and (mx > 0 or my > 0) then
                        local c, wx, wy = SLFG.MapToWorld(mapID, mx, my)
                        if c and wx and wy then
                            pos.continent = c
                            pos.wx = wx
                            pos.wy = wy
                            pos.valid = true
                        end
                    end
                end
            end
        end
    end

    if not pos.valid and type(UnitPosition) == "function" then
        local ok, wy, wx, _, inst = pcall(UnitPosition, "player")
        wx = ok and SLFG.ReadableNum(wx)
        wy = ok and SLFG.ReadableNum(wy)
        inst = ok and SLFG.ReadableNum(inst)
        if wx and wy and inst and (inst == 0 or inst == 1) then
            pos.continent = inst
            pos.wx = wy
            pos.wy = wx
            pos.valid = true
        end
    end

    if not pos.valid and pos.uiMapID > 0 and SLFG.ZONES[pos.uiMapID] then
        local z = SLFG.ZONES[pos.uiMapID]
        if z.continent >= 0 and z.wx and z.wy then
            pos.continent = z.continent
            pos.wx = z.wx
            pos.wy = z.wy
            pos.valid = true
        end
    end

    return pos
end

local function YardsToDisplay(yards)
    local db = SLFG.GetDB()
    if db and db.useTrueMeters == false then
        return math.floor(yards + 0.5)
    end
    return math.floor(yards * YARD_TO_METER + 0.5)
end

-- Computes exact distance in meters from `pos` ({continent, wx, wy, instanceMapID})
-- to the closest entrance among `activityIDs`.
-- Returns: meters (number or nil), status ("inside" | "exact" | "continent" | "unknown"), bestActivityID
function SLFG.GetDistanceToActivities(pos, activityIDs)
    if type(pos) ~= "table" or type(activityIDs) ~= "table" or #activityIDs == 0 then
        return nil, "unknown", nil
    end

    local instID = tonumber(pos.instanceMapID) or 0
    if instID > 0 then
        for _, actID in ipairs(activityIDs) do
            local act = SLFG.ACTIVITIES[actID]
            if act and act.inst == instID then
                return 0, "inside", actID
            end
        end
    end

    if not pos.valid or type(pos.continent) ~= "number" or pos.continent < 0 then
        return nil, "unknown", nil
    end

    local bestYards = nil
    local bestActID = nil
    local anyEntrance = false

    for _, actID in ipairs(activityIDs) do
        local act = SLFG.ACTIVITIES[actID]
        if act and act.entrances and #act.entrances > 0 then
            anyEntrance = true
            for _, ent in ipairs(act.entrances) do
                if ent.continent == pos.continent and ent.wx and ent.wy then
                    local dx = ent.wx - pos.wx
                    local dy = ent.wy - pos.wy
                    local yards = math.sqrt(dx * dx + dy * dy)
                    if not bestYards or yards < bestYards then
                        bestYards = yards
                        bestActID = actID
                    end
                end
            end
        end
    end

    if bestYards then
        return YardsToDisplay(bestYards), "exact", bestActID
    end
    if anyEntrance then
        return nil, "continent", activityIDs[1]
    end
    return nil, "unknown", nil
end

-- Localized zone-name -> zoneID cache for non-addon players
local zoneByNameCache = nil
local function GetZoneByNameMap()
    if zoneByNameCache then return zoneByNameCache end
    zoneByNameCache = {}
    if type(C_Map) == "table" and type(C_Map.GetMapInfo) == "function" then
        for zoneID, zdata in pairs(SLFG.ZONES) do
            local ok, info = pcall(C_Map.GetMapInfo, zoneID)
            if ok and type(info) == "table" then
                local name = SLFG.ReadableStr(info.name)
                if name then
                    zoneByNameCache[name] = { zoneID = zoneID, data = zdata }
                end
            end
        end
    end
    return zoneByNameCache
end

local instanceNameCache = {}
local mapNameCache = {}

local function GetCachedMapName(uiMapID)
    if type(uiMapID) ~= "number" or uiMapID <= 0 then return nil end
    local cached = mapNameCache[uiMapID]
    if cached ~= nil then return cached or nil end
    local name = false
    if type(C_Map) == "table" and type(C_Map.GetMapInfo) == "function" then
        local ok, info = pcall(C_Map.GetMapInfo, uiMapID)
        if ok and type(info) == "table" then
            name = SLFG.ReadableStr(info.name) or false
        end
    end
    mapNameCache[uiMapID] = name
    return name or nil
end

function SLFG.IsInActivityZone(areaName, activityIDs)
    areaName = SLFG.ReadableStr(areaName)
    if not areaName or areaName == "" or type(activityIDs) ~= "table" or #activityIDs == 0 then
        return false
    end
    for _, actID in ipairs(activityIDs) do
        local act = SLFG.ACTIVITIES[actID]
        if act and act.entrances then
            for _, ent in ipairs(act.entrances) do
                local zoneName = GetCachedMapName(ent.uiMapID)
                if zoneName and zoneName == areaName then
                    return true
                end
            end
        end
    end
    return false
end

function SLFG.EstimateZoneDistanceToActivities(areaName, activityIDs)
    areaName = SLFG.ReadableStr(areaName)
    if not areaName or type(activityIDs) ~= "table" or #activityIDs == 0 then
        return nil, "unknown", nil
    end
    -- Check if areaName is an instance name
    for _, actID in ipairs(activityIDs) do
        local act = SLFG.ACTIVITIES[actID]
        if act and act.inst and act.inst > 0 and type(GetRealZoneText) == "function" then
            local instName = instanceNameCache[act.inst]
            if instName == nil then
                local ok, txt = pcall(GetRealZoneText, act.inst)
                instName = (ok and SLFG.ReadableStr(txt)) or false
                instanceNameCache[act.inst] = instName
            end
            if instName and instName == areaName then
                return 0, "inside", actID
            end
        end
    end

    local map = GetZoneByNameMap()
    local z = map[areaName]
    if not z or not z.data or z.data.continent < 0 or not z.data.wx then
        return nil, "unknown", nil
    end

    local fakePos = {
        continent = z.data.continent,
        wx = z.data.wx,
        wy = z.data.wy,
        instanceMapID = 0,
        valid = true,
    }
    local meters, status, bestActID = SLFG.GetDistanceToActivities(fakePos, activityIDs)
    if status == "exact" then
        return meters, "approx", bestActID
    end
    return meters, status, bestActID
end

function SLFG.FormatDistance(meters, status)
    local L = SLFG.L
    if status == "inside" then
        return L.DIST_INSIDE
    elseif status == "continent" then
        return L.DIST_CONTINENT
    elseif type(meters) ~= "number" then
        return L.DIST_UNKNOWN
    end

    local prefix = (status == "approx") and "~" or ""
    if meters >= 1000 then
        return string.format("%s%.1f km", prefix, meters / 1000)
    end
    return string.format("%s%d m", prefix, meters)
end

function SLFG.DistanceColor(meters, status)
    if status == "inside" then
        return 0.25, 0.88, 0.95
    elseif status == "continent" or type(meters) ~= "number" then
        return 0.55, 0.58, 0.65
    elseif meters <= 1000 then
        return 0.22, 0.90, 0.45
    elseif meters <= 3000 then
        return 0.95, 0.82, 0.25
    else
        return 0.95, 0.52, 0.25
    end
end
