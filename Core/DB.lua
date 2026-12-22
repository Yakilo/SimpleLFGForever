local addonName, SLFG = ...

local whisperTemplates = {
    deDE = "Hi! Ich würde gerne als %role% (%level% %class% %spec%) bei %dungeon% mitkommen.",
    esES = "¡Hola! Me gustaría unirme a %dungeon% como %role% (%level% %class% %spec%).",
    esMX = "¡Hola! Me gustaría unirme a %dungeon% como %role% (%level% %class% %spec%).",
    frFR = "Salut ! J'aimerais rejoindre %dungeon% en tant que %role% (%level% %class% %spec%).",
    itIT = "Ciao! Vorrei unirmi a %dungeon% come %role% (%level% %class% %spec%).",
    ptBR = "Oi! Gostaria de entrar em %dungeon% como %role% (%level% %class% %spec%).",
    ruRU = "Привет! Я хотел(а) бы присоединиться к %dungeon% в роли %role% (%level% %class% %spec%).",
    koKR = "안녕하세요! %dungeon%에 %role% 역할로 참여하고 싶습니다 (%level% %class% %spec%).",
    zhCN = "你好！我想以 %role% 身份加入 %dungeon%（%level% 级 %class% %spec%）。",
    zhTW = "你好！我想以 %role% 身分加入 %dungeon%（%level% 級 %class% %spec%）。",
}

local ACCOUNT_DEFAULTS = {
    welcomeSeen = false,
    window = {
        width = 800,
        height = 540,
        point = nil,
        relPoint = nil,
        x = nil,
        y = nil,
    },
    minimap = {
        hide = false,
        angle = 215,
    },
    extraLanguages = {},
    useTrueMeters = true,
    showAllDungeonLevels = false,
    whisperMode = "template", -- "template" or "chatbox"
    askWhisperTemplate = whisperTemplates[GetLocale()]
        or "Hi! I'd like to join %dungeon% as %role% (%level% %class% %spec%).",
    inviteWhisperTemplate = "",
    whisperCatcher = "collect", -- "off", "collect", "suppress"
    showToast = true,
    playSound = true,
    showChatNotifications = true,
    accountID = nil,      -- random anonymous per-account id (for unique user stats)
    seenAccounts = {},    -- [accountID] = lastSeen
    seenChars = {},       -- [charKey] = lastSeen
}

local CHAR_DEFAULTS = {
    myRoles = nil, -- seeded on first login by class
    groupSearchFilters = {
        categoryID = 2,
        activityIDs = {},
        allActivities = false,
        playstyles = {},
        autoRefresh = false,
        roles = { TANK = false, HEALER = false, DAMAGER = false },
        sameLanguageOnly = false,
        languages = {},
        maxMeters = 0,
        minLevel = 0,
        maxLevel = 0,
        classes = {},
        addonOnly = false,
        noBossesDefeated = false,
        sortBy = "distance",
        searchText = "",
    },
    playerSearchFilters = {
        categoryID = 2,
        activityIDs = {},
        allActivities = false,
        playstyles = {},
        autoRefresh = false,
        roles = { TANK = false, HEALER = false, DAMAGER = false },
        sameLanguageOnly = false,
        languages = {},
        maxMeters = 0,
        minLevel = 0,
        maxLevel = 0,
        classes = {},
        addonOnly = false,
        recommendedOnly = false,
        autoFillMinLevel = 0,
        autoFillMaxLevel = 0,
        sortBy = "distance",
        searchText = "",
    },
    ownListing = {
        active = false,
        mode = "GROUP", -- "GROUP" or "SOLO"
        categoryID = 2,
        activityIDs = {},
        allActivities = false,
        generalPlaystyle = nil,
        roles = { TANK = true, HEALER = true, DAMAGER = true },
        note = "",
    },
    orderSeq = 0,
}

local function CopyDefaults(src, dst)
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

local CLASS_DEFAULT_ROLES = {
    WARRIOR = { TANK = true,  HEALER = false, DAMAGER = true },
    PALADIN = { TANK = true,  HEALER = true,  DAMAGER = true },
    DRUID   = { TANK = true,  HEALER = true,  DAMAGER = true },
    PRIEST  = { TANK = false, HEALER = true,  DAMAGER = true },
    SHAMAN  = { TANK = false, HEALER = true,  DAMAGER = true },
    HUNTER  = { TANK = false, HEALER = false, DAMAGER = true },
    ROGUE   = { TANK = false, HEALER = false, DAMAGER = true },
    MAGE    = { TANK = false, HEALER = false, DAMAGER = true },
    WARLOCK = { TANK = false, HEALER = false, DAMAGER = true },
}

function SLFG.GetDB()
    if not SimpleLFGForeverDB then
        SimpleLFGForeverDB = CopyDefaults(ACCOUNT_DEFAULTS, {})
    end
    return SimpleLFGForeverDB
end

function SLFG.GetCharDB()
    if not SimpleLFGForeverCharDB then
        SimpleLFGForeverCharDB = CopyDefaults(CHAR_DEFAULTS, {})
    end
    return SimpleLFGForeverCharDB
end

SLFG:RegisterWoWEvent("ADDON_LOADED", function(_, loadedName)
    if loadedName ~= addonName then return end
    SimpleLFGForeverDB = CopyDefaults(ACCOUNT_DEFAULTS, SimpleLFGForeverDB)
    SimpleLFGForeverCharDB = CopyDefaults(CHAR_DEFAULTS, SimpleLFGForeverCharDB)

    if type(SimpleLFGForeverDB.accountID) ~= "string" then
        local chars = "0123456789abcdefghijklmnopqrstuvwxyz"
        local t = {}
        for i = 1, 10 do
            local n = math.random(1, #chars)
            t[i] = chars:sub(n, n)
        end
        SimpleLFGForeverDB.accountID = table.concat(t)
    end

    if type(SimpleLFGForeverCharDB.myRoles) ~= "table" then
        local cf = SLFG.GetMyClassFile()
        local def = CLASS_DEFAULT_ROLES[cf] or { TANK = false, HEALER = false, DAMAGER = true }
        SimpleLFGForeverCharDB.myRoles = { TANK = def.TANK, HEALER = def.HEALER, DAMAGER = def.DAMAGER }
    end

    SLFG:Fire("DB_READY")
end)
