-- Headless load check (Lua 5.1, no game) for SimpleLFGForever.
-- Run from repository root:
--   lua5.1 tools/check/load.lua

local ALL_LOCALES = {
    "enUS", "deDE", "esES", "esMX", "frFR", "frCA",
    "itIT", "ptBR", "ruRU", "koKR", "zhCN", "zhTW",
}

local DATA_FILES = {
    "Locales/Locales.lua",
    "Core/Utils.lua",
    "Core/DB.lua",
    "Data/Dungeons.lua",
    "Core/Coords.lua",
    "Core/Language.lua",
}

local function makeDummyFrame()
    local f = {}
    function f:RegisterEvent() end
    function f:SetScript() end
    return f
end

local failures = 0
local function fail(locale, msg)
    failures = failures + 1
    print(string.format("FAIL [%s] %s", locale, msg))
end

local function check(locale)
    _G.GetLocale = function() return locale end
    _G.CreateFrame = function() return makeDummyFrame() end
    _G.GetRealmName = function() return "Forever" end
    _G.GetNormalizedRealmName = function() return "Forever" end

    local SLFG = {}
    for _, path in ipairs(DATA_FILES) do
        local chunk, err = loadfile(path)
        if not chunk then
            fail(locale, "loadfile " .. path .. ": " .. tostring(err))
            return
        end
        local ok, runErr = pcall(chunk, "SimpleLFGForever", SLFG)
        if not ok then
            fail(locale, "run " .. path .. ": " .. tostring(runErr))
            return
        end
    end

    if type(SLFG.L) ~= "table" or type(SLFG.ENUS_KEYS) ~= "table" then
        fail(locale, "Locales did not populate SLFG.L")
        return
    end
    for k in pairs(SLFG.ENUS_KEYS) do
        if type(SLFG.L[k]) ~= "string" then
            fail(locale, "missing locale key: " .. tostring(k))
            break
        end
    end

    local actCount = 0
    for _ in pairs(SLFG.ACTIVITIES or {}) do actCount = actCount + 1 end
    if actCount < 50 then
        fail(locale, "expected >= 50 activities, got " .. actCount)
    end

    local zoneCount = 0
    for _ in pairs(SLFG.ZONES or {}) do zoneCount = zoneCount + 1 end
    if zoneCount < 40 then
        fail(locale, "expected >= 40 zones, got " .. zoneCount)
    end

    if SLFG.CanonicalKey("Pal-Hadim") ~= "palhadim" then
        fail(locale, "CanonicalKey surname check failed")
    end
    if type(SLFG.FormatDistance(850, "exact")) ~= "string" then
        fail(locale, "FormatDistance failed")
    end
    _G.C_LFGList = {
        GetAvailableLanguageSearchFilter = function() return { "deDE", "enUS", "frFR", locale } end,
        GetDefaultLanguageSearchFilter = function() return { [locale] = true } end,
    }
    local lf, srvTags, singleTag = SLFG.BuildLFGListLanguageFilter({ sameLanguageOnly = true, languages = {} })
    if (locale ~= "frCA" and lf ~= nil) or not srvTags or not srvTags[SLFG.GetPrimaryLangTag()] or singleTag ~= SLFG.GetPrimaryLangTag() then
        fail(locale, "BuildLFGListLanguageFilter sameLanguageOnly check failed")
    end
end

for _, loc in ipairs(ALL_LOCALES) do
    check(loc)
end

if failures > 0 then
    print(failures .. " failure(s)")
    os.exit(1)
end
print(string.format("load check passed (%d locales)", #ALL_LOCALES))
