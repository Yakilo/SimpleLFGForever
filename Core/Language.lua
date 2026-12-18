local addonName, SLFG = ...

local LOCALE_TO_TAG = {
    deDE = "DE",
    enUS = "EN",
    enGB = "EN",
    frFR = "FR",
    esES = "ES",
    esMX = "ES",
    itIT = "IT",
    ptBR = "PT",
    ptPT = "PT",
    ruRU = "RU",
    koKR = "KO",
    zhCN = "ZH",
    zhTW = "ZH",
}

SLFG.SUPPORTED_LANG_TAGS = { "DE", "EN", "FR", "ES", "IT", "PT", "RU", "KO", "ZH" }

function SLFG.GetClientLocale()
    if type(GetLocale) == "function" then
        return GetLocale() or "enUS"
    end
    return "enUS"
end

function SLFG.LocaleToTag(locale)
    if type(locale) ~= "string" then return "EN" end
    return LOCALE_TO_TAG[locale] or string.upper(locale:sub(1, 2))
end

function SLFG.GetPrimaryLangTag()
    return SLFG.LocaleToTag(SLFG.GetClientLocale())
end

function SLFG.GetMyLanguages()
    local primary = SLFG.GetPrimaryLangTag()
    local langs = { primary }
    local seen = { [primary] = true }
    local db = SLFG.GetDB()
    if db and type(db.extraLanguages) == "table" then
        for tag, enabled in pairs(db.extraLanguages) do
            if enabled == true and type(tag) == "string" and not seen[tag] then
                seen[tag] = true
                langs[#langs + 1] = tag
            end
        end
    end
    return langs, seen
end

function SLFG.GetLangDisplayName(tag)
    local L = SLFG.L
    return L["LANG_" .. tostring(tag)] or tostring(tag)
end

-- Returns one language and its source. Third-party data is intentionally marked
-- uncertain; Simple LFG's own mesh packet is self-reported by the player.
local LOCALE_TAG_ALIASES = {
    DEDE = "DE", ENUS = "EN", ENGB = "EN", FRFR = "FR",
    ESES = "ES", ESMX = "ES", ITIT = "IT", PTBR = "PT",
    PTPT = "PT", RURU = "RU", KOKR = "KO", ZHCN = "ZH", ZHTW = "ZH",
}

local function NormalizeLanguageTag(value)
    if type(value) ~= "string" then return nil end
    local tag = value:gsub("^%s+", ""):gsub("%s+$", ""):upper()
    tag = LOCALE_TAG_ALIASES[tag] or tag
    for _, supported in ipairs(SLFG.SUPPORTED_LANG_TAGS) do
        if supported == tag then return tag end
    end
end

function SLFG.ParseLanguageTags(value)
    local tags, seen = {}, {}
    if type(value) == "string" then
        for raw in value:gmatch("[^,%s]+") do
            local tag = NormalizeLanguageTag(raw)
            if tag and not seen[tag] then
                seen[tag] = true
                tags[#tags + 1] = tag
            end
        end
    elseif type(value) == "table" then
        for _, raw in ipairs(value) do
            local tag = NormalizeLanguageTag(raw)
            if tag and not seen[tag] then
                seen[tag] = true
                tags[#tags + 1] = tag
            end
        end
    end
    return tags
end

local function NormalizePlayerKey(name)
    if type(name) ~= "string" then return nil end
    local key = SLFG.CanonicalKey(name)
    if key then return key end
    key = name:gsub("[%s%-']", ""):lower()
    return key ~= "" and key or nil
end

local recordIndexCache = setmetatable({}, { __mode = "k" })
local externalLangMemo = {}

local function FindPlayerRecord(records, wantedKey, rawName, cleanName)
    if type(records) ~= "table" or not SLFG.IsAccessible(records) then return nil end
    local direct = (rawName and records[rawName]) or (cleanName and records[cleanName]) or records[wantedKey]
    if direct ~= nil and SLFG.IsAccessible(direct) then return direct end

    local now = (type(GetTime) == "function" and GetTime()) or 0
    local entry = recordIndexCache[records]
    if not entry or (now - entry.builtAt) > 60 then
        local map = {}
        for storedName, record in pairs(records) do
            if type(storedName) == "string" and SLFG.IsAccessible(record) then
                local nk = NormalizePlayerKey(storedName)
                if nk and map[nk] == nil then
                    map[nk] = record
                end
            end
        end
        entry = { map = map, builtAt = now }
        recordIndexCache[records] = entry
    end
    return entry.map[wantedKey]
end

local function GetFirstLanguage(value)
    local tags = SLFG.ParseLanguageTags(value)
    return tags[1], tags
end

function SLFG.DetectExternalLanguageWithSource(playerName, canonicalKey)
    local key = canonicalKey or NormalizePlayerKey(playerName)
    if not key then return nil, nil end

    local now = (type(GetTime) == "function" and GetTime()) or 0
    local memo = externalLangMemo[key]
    if memo and (now - memo.at) <= 30 then
        return memo.lang, memo.source, memo.tags, memo.uncertain
    end

    local cleanName = SLFG.SplitRealm(playerName) or playerName
    local function Remember(lang, source, tags, uncertain)
        externalLangMemo[key] = { lang = lang, source = source, tags = tags, uncertain = uncertain, at = now }
        return lang, source, tags, uncertain
    end

    -- Prefer explicit language declarations before popularity-based fallbacks.
    if type(_G.LangFlagDB) == "table" and SLFG.IsAccessible(_G.LangFlagDB)
       and type(_G.LangFlagDB.cache) == "table" then
        local entry = FindPlayerRecord(_G.LangFlagDB.cache, key, playerName, cleanName)
        if type(entry) == "table" and SLFG.IsAccessible(entry.l) then
            local first, tags = GetFirstLanguage(entry.l)
            if first then return Remember(first, "LangFlag", tags, false) end
        end
    end

    -- LanguageMarker stores one player language, which may be an inferred marker.
    if type(_G.LanguageMarkerDB) == "table" and SLFG.IsAccessible(_G.LanguageMarkerDB)
       and type(_G.LanguageMarkerDB.players) == "table" then
        local record = FindPlayerRecord(_G.LanguageMarkerDB.players, key, playerName, cleanName)
        if type(record) == "table" and SLFG.IsAccessible(record.lang) then
            local first, tags = GetFirstLanguage(record.lang)
            if first then
                local uncertain = record.source ~= "manual"
                return Remember(first, "LanguageMarker", tags, uncertain)
            end
        end
    end

    -- ChatFlags Forever is the broadest fallback, but its flag is a country
    -- estimate rather than a player's declared spoken language.
    local cff = _G.ChatFlagsForeverDB
    if type(cff) == "table" and SLFG.IsAccessible(cff) then
        local countryTag = {
            DE="DE", AT="DE", CH="DE", FR="FR", BE="FR", ES="ES", MX="ES", AR="ES",
            IT="IT", PT="PT", BR="PT", RU="RU", GB="EN", US="EN", EN="EN", CA="EN", AU="EN",
        }
        local sources = { "cache", "stated", "manualOther", "sync" }
        for _, source in ipairs(sources) do
            local record = FindPlayerRecord(cff[source], key, playerName, cleanName)
            local code = type(record) == "table" and SLFG.ReadableStr(record.c)
            local tag = code and countryTag[code:upper()]
            if tag then return Remember(tag, "ChatFlags Forever", { tag }, true) end
        end

        local guess = FindPlayerRecord(cff.guess, key, playerName, cleanName)
        local code = type(guess) == "table" and SLFG.ReadableStr(guess.c)
        local tag = code and countryTag[code:upper()]
        if tag then return Remember(tag, "ChatFlags Forever (estimate)", { tag }, true) end
    end

    return Remember(nil, nil, nil, nil)
end

function SLFG.DetectExternalLanguage(playerName, canonicalKey)
    local lang = SLFG.DetectExternalLanguageWithSource(playerName, canonicalKey)
    return lang
end

local TAG_TO_LOCALES = {
    DE = { "deDE" },
    EN = { "enUS", "enGB" },
    FR = { "frFR" },
    ES = { "esES", "esMX" },
    IT = { "itIT" },
    PT = { "ptBR", "ptPT" },
    RU = { "ruRU" },
}

-- Builds the server-side language filter table for C_LFGList.Search.
-- Returns: (langFilterOrNil, serverGuaranteedTagsOrNil, singleServerTagOrNil)
function SLFG.BuildLFGListLanguageFilter(filterState)
    if type(C_LFGList) ~= "table" then
        return nil, nil, nil
    end

    local offered = {}
    if type(C_LFGList.GetAvailableLanguageSearchFilter) == "function" then
        local ok, avail = pcall(C_LFGList.GetAvailableLanguageSearchFilter)
        if ok and type(avail) == "table" then
            for _, code in ipairs(avail) do
                if type(code) == "string" then offered[#offered + 1] = code end
            end
        end
    end

    local defaults = {}
    if type(C_LFGList.GetDefaultLanguageSearchFilter) == "function" then
        local ok, def = pcall(C_LFGList.GetDefaultLanguageSearchFilter)
        if ok and type(def) == "table" then
            for k, v in pairs(def) do
                if type(k) == "string" and v then defaults[k] = true end
            end
        end
    end

    local wantedTags = nil
    if not filterState or filterState.sameLanguageOnly then
        local _, mine = SLFG.GetMyLanguages()
        wantedTags = mine
    elseif type(filterState.languages) == "table" then
        for tag, enabled in pairs(filterState.languages) do
            if enabled then
                wantedTags = wantedTags or {}
                wantedTags[tag] = true
            end
        end
    end

    -- "All languages": send every offered locale (or nil if none offered)
    if not wantedTags then
        if #offered == 0 then return nil, nil, nil end
        local allOut = {}
        for _, code in ipairs(offered) do allOut[code] = true end
        for code in pairs(defaults) do allOut[code] = true end
        return allOut, nil, nil
    end

    local out = {}
    local serverTags = {}
    local beyondLocked = false

    local candidates = offered
    if #candidates == 0 then
        candidates = {}
        for code in pairs(defaults) do candidates[#candidates + 1] = code end
    end

    for _, code in ipairs(candidates) do
        local tag = SLFG.LocaleToTag(code)
        if defaults[code] then
            out[code] = true
            serverTags[tag] = true
        elseif wantedTags[tag] then
            out[code] = true
            serverTags[tag] = true
            beyondLocked = true
        end
    end

    local singleTag, tagCount = nil, 0
    for tag in pairs(serverTags) do
        tagCount = tagCount + 1
        singleTag = tag
    end
    if tagCount ~= 1 then singleTag = nil end

    return (beyondLocked and out or nil), (tagCount > 0 and serverTags or nil), singleTag
end
