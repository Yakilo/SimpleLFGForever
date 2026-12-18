local addonName, SLFG = ...

-- Continent IDs: 0 = Eastern Kingdoms, 1 = Kalimdor
SLFG.CONTINENT_EK = 0
SLFG.CONTINENT_KALIMDOR = 1

-- Outdoor & Capital Zones on WoW Forever 1.60.1 with world center (wx, wy) in yards
-- Used for approximate distance estimation when a non-addon player's areaName is known.
SLFG.ZONES = {
    -- Kalimdor (continent = 1)
    [1411] = { continent = 1, wx = 150,   wy = -4600 }, -- Durotar
    [1412] = { continent = 1, wx = -1780, wy = -600  }, -- Mulgore
    [1413] = { continent = 1, wx = -1760, wy = -2440 }, -- The Barrens
    [1438] = { continent = 1, wx = 10130, wy = 1270  }, -- Teldrassil
    [1439] = { continent = 1, wx = 6150,  wy = -330  }, -- Darkshore
    [1440] = { continent = 1, wx = 2750,  wy = -1180 }, -- Ashenvale
    [1441] = { continent = 1, wx = -5430, wy = -2630 }, -- Thousand Needles
    [1442] = { continent = 1, wx = 1290,  wy = 800   }, -- Stonetalon Mountains
    [1443] = { continent = 1, wx = -1050, wy = 1980  }, -- Desolace
    [1444] = { continent = 1, wx = -4680, wy = 1960  }, -- Feralas
    [1445] = { continent = 1, wx = -3780, wy = -3600 }, -- Dustwallow Marsh
    [1446] = { continent = 1, wx = -8170, wy = -3670 }, -- Tanaris
    [1447] = { continent = 1, wx = 3650,  wy = -5810 }, -- Azshara
    [1448] = { continent = 1, wx = 5210,  wy = -1230 }, -- Felwood
    [1449] = { continent = 1, wx = -7200, wy = -1320 }, -- Un'Goro Crater
    [1450] = { continent = 1, wx = 7720,  wy = -2530 }, -- Moonglade
    [1451] = { continent = 1, wx = -7120, wy = 795   }, -- Silithus
    [1452] = { continent = 1, wx = 6160,  wy = -3870 }, -- Winterspring
    [1454] = { continent = 1, wx = 1806,  wy = -4382 }, -- Orgrimmar
    [1456] = { continent = 1, wx = -1198, wy = -5    }, -- Thunder Bluff
    [1457] = { continent = 1, wx = 9885,  wy = 2409  }, -- Darnassus
    [2482] = { continent = 1, wx = 5000,  wy = -2200 }, -- Mount Hyjal
    [2652] = { continent = 1, wx = -1050, wy = 1980  }, -- Shen'dralas

    -- Eastern Kingdoms (continent = 0)
    [1416] = { continent = 0, wx = 566,   wy = -617  }, -- Alterac Mountains
    [1417] = { continent = 0, wx = -1333, wy = -2667 }, -- Arathi Highlands
    [1418] = { continent = 0, wx = -6719, wy = -3323 }, -- Badlands
    [1419] = { continent = 0, wx = -11683,wy = -2917 }, -- Blasted Lands
    [1420] = { continent = 0, wx = 2331,  wy = 774   }, -- Tirisfal Glades
    [1421] = { continent = 0, wx = 267,   wy = 1350  }, -- Silverpine Forest
    [1422] = { continent = 0, wx = 1933,  wy = -1733 }, -- Western Plaguelands
    [1423] = { continent = 0, wx = 2258,  wy = -4407 }, -- Eastern Plaguelands
    [1424] = { continent = 0, wx = -666,  wy = -533  }, -- Hillsbrad Foothills
    [1425] = { continent = 0, wx = 183,   wy = -3500 }, -- The Hinterlands
    [1426] = { continent = 0, wx = -5518, wy = -660  }, -- Dun Morogh
    [1427] = { continent = 0, wx = -6843, wy = -1438 }, -- Searing Gorge
    [1428] = { continent = 0, wx = -8007, wy = -1731 }, -- Burning Steppes
    [1429] = { continent = 0, wx = -9097, wy = -200  }, -- Elwynn Forest
    [1430] = { continent = 0, wx = -10700,wy = -2083 }, -- Deadwind Pass
    [1431] = { continent = 0, wx = -10617,wy = -517  }, -- Duskwood
    [1432] = { continent = 0, wx = -5407, wy = -3373 }, -- Loch Modan
    [1433] = { continent = 0, wx = -9299, wy = -2766 }, -- Redridge Mountains
    [1434] = { continent = 0, wx = -13296,wy = -969  }, -- Stranglethorn Vale
    [1435] = { continent = 0, wx = -10385,wy = -3370 }, -- Swamp of Sorrows
    [1436] = { continent = 0, wx = -10566,wy = 1267  }, -- Westfall
    [1437] = { continent = 0, wx = -3526, wy = -2457 }, -- Wetlands
    [1453] = { continent = 0, wx = -8575, wy = 854   }, -- Stormwind City
    [1455] = { continent = 0, wx = -4833, wy = -1109 }, -- Ironforge
    [1458] = { continent = 0, wx = 1558,  wy = 393   }, -- Undercity
    [2548] = { continent = 0, wx = -8083, wy = -4317 }, -- Riverglades

    -- Special
    [2521] = { continent = -1 }, -- Zephras Isle
    [2665] = { continent = -1 }, -- Zephras Isle
}

-- All 58 Dungeons (categoryID = 2) and Raids (categoryID = 114) in WoW Forever 1.60.1
SLFG.ACTIVITIES = {
    -- Dungeons (Category 2)
    [796]  = { name = "Wailing Caverns",             cat = 2,   inst = 43,   min = 15, max = 24, entrances = { { uiMapID = 1413, x = 0.460, y = 0.365, continent = 1, wx = -751,   wy = -2209 } } },
    [797]  = { name = "Scholomance",                 cat = 2,   inst = 289,  min = 58, max = 60, entrances = { { uiMapID = 1422, x = 0.691, y = 0.730, continent = 0, wx = 1275,   wy = -2553 } } },
    [798]  = { name = "Ragefire Chasm",              cat = 2,   inst = 389,  min = 13, max = 20, entrances = { { uiMapID = 1454, x = 0.526, y = 0.490, continent = 1, wx = 1817,   wy = -4423 } } },
    [799]  = { name = "Deadmines",                   cat = 2,   inst = 36,   min = 17, max = 26, entrances = { { uiMapID = 1436, x = 0.425, y = 0.717, continent = 0, wx = -11208, wy = 1681  } } },
    [800]  = { name = "Shadowfang Keep",             cat = 2,   inst = 33,   min = 20, max = 30, entrances = { { uiMapID = 1421, x = 0.448, y = 0.678, continent = 0, wx = -231,   wy = 1572  } } },
    [801]  = { name = "Blackfathom Deeps",           cat = 2,   inst = 48,   min = 24, max = 32, entrances = { { uiMapID = 1440, x = 0.145, y = 0.142, continent = 1, wx = 4249,   wy = 748   } } },
    [802]  = { name = "Stormwind Stockades",         cat = 2,   inst = 34,   min = 24, max = 32, entrances = { { uiMapID = 1453, x = 0.524, y = 0.700, continent = 0, wx = -8762,  wy = 848   } } },
    [803]  = { name = "Gnomeregan",                  cat = 2,   inst = 90,   min = 29, max = 38, entrances = { { uiMapID = 1426, x = 0.243, y = 0.398, continent = 0, wx = -5163,  wy = 932   } } },
    [804]  = { name = "Razorfen Kraul",              cat = 2,   inst = 47,   min = 29, max = 38, entrances = { { uiMapID = 1413, x = 0.429, y = 0.902, continent = 1, wx = -4459,  wy = -1660 } } },
    [805]  = { name = "Scarlet Graveyard",           cat = 2,   inst = 189,  min = 30, max = 38, entrances = { { uiMapID = 1420, x = 0.848, y = 0.304, continent = 0, wx = 2892,   wy = -811  } } },
    [806]  = { name = "Razorfen Downs",              cat = 2,   inst = 129,  min = 37, max = 46, entrances = { { uiMapID = 1413, x = 0.490, y = 0.939, continent = 1, wx = -4663,  wy = -2536 } } },
    [807]  = { name = "Uldaman",                     cat = 2,   inst = 70,   min = 41, max = 51, entrances = { { uiMapID = 1418, x = 0.446, y = 0.121, continent = 0, wx = -6060,  wy = -2955 }, { uiMapID = 1418, x = 0.652, y = 0.435, continent = 0, wx = -6480, wy = -3620 } } },
    [808]  = { name = "Zul'Farrak",                  cat = 2,   inst = 209,  min = 44, max = 54, entrances = { { uiMapID = 1446, x = 0.387, y = 0.201, continent = 1, wx = -6791,  wy = -2891 } } },
    [809]  = { name = "Maraudon",                    cat = 2,   inst = 349,  min = 46, max = 55, entrances = { { uiMapID = 1443, x = 0.291, y = 0.625, continent = 1, wx = -1433,  wy = 2925  } } },
    [810]  = { name = "Sunken Temple",               cat = 2,   inst = 109,  min = 50, max = 60, entrances = { { uiMapID = 1435, x = 0.699, y = 0.535, continent = 0, wx = -10170, wy = -3996 } } },
    [811]  = { name = "Blackrock Depths",            cat = 2,   inst = 230,  min = 52, max = 60, entrances = { { uiMapID = 1427, x = 0.348, y = 0.853, continent = 0, wx = -7178,  wy = -929  }, { uiMapID = 1428, x = 0.294, y = 0.383, continent = 0, wx = -7523, wy = -1233 } } },
    [812]  = { name = "Lower Blackrock Spire",       cat = 2,   inst = 229,  min = 55, max = 60, entrances = { { uiMapID = 1427, x = 0.348, y = 0.853, continent = 0, wx = -7523,  wy = -1233 }, { uiMapID = 1428, x = 0.294, y = 0.383, continent = 0, wx = -7523, wy = -1233 } } },
    [813]  = { name = "Dire Maul (East)",            cat = 2,   inst = 429,  min = 54, max = 60, entrances = { { uiMapID = 1444, x = 0.592, y = 0.451, continent = 1, wx = -3908,  wy = 1130  } } },
    [814]  = { name = "Dire Maul (West)",            cat = 2,   inst = 429,  min = 54, max = 60, entrances = { { uiMapID = 1444, x = 0.592, y = 0.451, continent = 1, wx = -3908,  wy = 1130  } } },
    [815]  = { name = "Dire Maul (North)",           cat = 2,   inst = 429,  min = 54, max = 60, entrances = { { uiMapID = 1444, x = 0.592, y = 0.451, continent = 1, wx = -3908,  wy = 1130  } } },
    [816]  = { name = "Stratholme (Main Gate)",      cat = 2,   inst = 329,  min = 58, max = 60, entrances = { { uiMapID = 1423, x = 0.265, y = 0.104, continent = 0, wx = 3392,   wy = -3378 } } },
    [827]  = { name = "Scarlet Armory",              cat = 2,   inst = 189,  min = 36, max = 44, entrances = { { uiMapID = 1420, x = 0.826, y = 0.338, continent = 0, wx = 2892,   wy = -811  } } },
    [828]  = { name = "Scarlet Cathedral",           cat = 2,   inst = 189,  min = 38, max = 46, entrances = { { uiMapID = 1420, x = 0.826, y = 0.338, continent = 0, wx = 2892,   wy = -811  } } },
    [829]  = { name = "Scarlet Library",             cat = 2,   inst = 189,  min = 33, max = 41, entrances = { { uiMapID = 1420, x = 0.854, y = 0.324, continent = 0, wx = 2892,   wy = -811  } } },
    [837]  = { name = "Upper Blackrock Spire",       cat = 2,   inst = 229,  min = 55, max = 60, entrances = { { uiMapID = 1427, x = 0.348, y = 0.853, continent = 0, wx = -7523,  wy = -1233 }, { uiMapID = 1428, x = 0.294, y = 0.383, continent = 0, wx = -7523, wy = -1233 } } },
    [1603] = { name = "Stratholme (Service Gate)",   cat = 2,   inst = 329,  min = 58, max = 60, entrances = { { uiMapID = 1423, x = 0.415, y = 0.177, continent = 0, wx = 3233,   wy = -4042 } } },
    [1607] = { name = "Demon Fall Canyon",           cat = 2,   inst = 2784, min = 55, max = 60, entrances = { { uiMapID = 1440, x = 0.840, y = 0.720, continent = 1, wx = 1950,   wy = -2900 } } },
    [1693] = { name = "Karazhan Crypts",             cat = 2,   inst = 2875, min = 58, max = 60, entrances = { { uiMapID = 1430, x = 0.460, y = 0.750, continent = 0, wx = -11100, wy = -2000 } } },
    [1978] = { name = "The Shaper's Terrace",        cat = 2,   inst = 3001, min = 58, max = 60, entrances = { { uiMapID = 1449, x = 0.481, y = 0.061, continent = 1, wx = -5750,  wy = -1217 } } },
    [1979] = { name = "Blackmaw Hold",               cat = 2,   inst = 2974, min = 55, max = 60, entrances = { { uiMapID = 1447, x = 0.386, y = 0.332, continent = 1, wx = 4250,   wy = -5283 } } },
    [1980] = { name = "Alcaz Prison",                cat = 2,   inst = 2994, min = 48, max = 53, entrances = { { uiMapID = 1445, x = 0.753, y = 0.141, continent = 1, wx = -2650,  wy = -5050 } } },
    [1981] = { name = "Excavation Site: Wetlands",   cat = 2,   inst = 2998, min = 26, max = 33, entrances = { { uiMapID = 1437, x = 0.478, y = 0.562, continent = 0, wx = -3817,  wy = -1983 } } },
    [1982] = { name = "Ruins of Lordaeron",          cat = 2,   inst = 2999, min = 15, max = 22, entrances = { { uiMapID = 1420, x = 0.632, y = 0.675, continent = 0, wx = 1650,   wy = 250   }, { uiMapID = 1458, x = 0.725, y = 0.113, continent = 0, wx = 1650, wy = 250 } } },
    [1983] = { name = "City of Dalaran",             cat = 2,   inst = 2959, min = 28, max = 35, entrances = { { uiMapID = 1416, x = 0.085, y = 0.592, continent = 0, wx = 217,    wy = 317   } } },
    [1984] = { name = "Hall of Thanes",              cat = 2,   inst = 3065, min = 13, max = 20, entrances = { { uiMapID = 1455, x = 0.276, y = 0.478, continent = 0, wx = -5021,  wy = -834  } } },
    [1985] = { name = "The Drowned City",            cat = 2,   inst = 2970, min = 35, max = 40, entrances = { { uiMapID = 1434, x = 0.214, y = 0.279, continent = 0, wx = -12363, wy = 888   } } },
    [1986] = { name = "Krol'dok Stronghold",         cat = 2,   inst = 3039, min = 40, max = 45, entrances = { { uiMapID = 2548, x = 0.375, y = 0.373, continent = 0, wx = -7317,  wy = -4250 } } },

    -- Raids (Category 114)
    [836]  = { name = "Zul'Gurub",                   cat = 114, inst = 309,  min = 60, max = 60, entrances = { { uiMapID = 1434, x = 0.530, y = 0.175, continent = 0, wx = -11916, wy = -1225 } } },
    [838]  = { name = "Onyxia's Lair",               cat = 114, inst = 249,  min = 60, max = 60, entrances = { { uiMapID = 1445, x = 0.526, y = 0.768, continent = 1, wx = -4753,  wy = -3752 } } },
    [839]  = { name = "Molten Core",                 cat = 114, inst = 409,  min = 60, max = 60, entrances = { { uiMapID = 1427, x = 0.348, y = 0.853, continent = 0, wx = -7511,  wy = -1037 }, { uiMapID = 1428, x = 0.294, y = 0.383, continent = 0, wx = -7511, wy = -1037 } } },
    [840]  = { name = "Blackwing Lair",              cat = 114, inst = 469,  min = 60, max = 60, entrances = { { uiMapID = 1427, x = 0.348, y = 0.853, continent = 0, wx = -7663,  wy = -1219 }, { uiMapID = 1428, x = 0.294, y = 0.383, continent = 0, wx = -7663, wy = -1219 } } },
    [841]  = { name = "Naxxramas",                   cat = 114, inst = 533,  min = 60, max = 60, entrances = { { uiMapID = 1423, x = 0.343, y = 0.195, continent = 0, wx = 3133,   wy = -3730 } } },
    [842]  = { name = "Ahn'Qiraj Ruins",             cat = 114, inst = 509,  min = 60, max = 60, entrances = { { uiMapID = 1451, x = 0.286, y = 0.923, continent = 1, wx = -8114,  wy = 1526  } } },
    [843]  = { name = "Ahn'Qiraj Temple",            cat = 114, inst = 531,  min = 60, max = 60, entrances = { { uiMapID = 1451, x = 0.286, y = 0.923, continent = 1, wx = -8112,  wy = 1527  } } },
    [1604] = { name = "Blackfathom Deeps",           cat = 114, inst = 48,   min = 25, max = 60, entrances = { { uiMapID = 1440, x = 0.145, y = 0.142, continent = 1, wx = 4249,   wy = 748   } } },
    [1605] = { name = "Gnomeregan",                  cat = 114, inst = 90,   min = 40, max = 60, entrances = { { uiMapID = 1426, x = 0.243, y = 0.398, continent = 0, wx = -5163,  wy = 932   } } },
    [1606] = { name = "Sunken Temple",               cat = 114, inst = 109,  min = 50, max = 60, entrances = { { uiMapID = 1435, x = 0.699, y = 0.535, continent = 0, wx = -10170, wy = -3996 } } },
    [1608] = { name = "Storm Cliffs",                cat = 114, inst = 2981, min = 60, max = 60, entrances = { { uiMapID = 1447, x = 0.500, y = 0.500, continent = 1, wx = 5545,   wy = -4035 } } },
    [1609] = { name = "The Tainted Scar",            cat = 114, inst = 0,    min = 60, max = 60, entrances = { { uiMapID = 1419, x = 0.350, y = 0.550, continent = 0, wx = -11683, wy = -2917 } } },
    [1610] = { name = "Nightmare Grove",             cat = 114, inst = 0,    min = 60, max = 60, entrances = {} },
    [1611] = { name = "The Crystal Vale",            cat = 114, inst = 0,    min = 60, max = 60, entrances = { { uiMapID = 1451, x = 0.250, y = 0.250, continent = 1, wx = -6800,  wy = 1600  } } },
    [1612] = { name = "Onyxia's Lair",               cat = 114, inst = 249,  min = 60, max = 60, entrances = { { uiMapID = 1445, x = 0.526, y = 0.768, continent = 1, wx = -4753,  wy = -3752 } } },
    [1613] = { name = "Molten Core",                 cat = 114, inst = 409,  min = 60, max = 60, entrances = { { uiMapID = 1427, x = 0.348, y = 0.853, continent = 0, wx = -7511,  wy = -1037 }, { uiMapID = 1428, x = 0.294, y = 0.383, continent = 0, wx = -7511, wy = -1037 } } },
    [1614] = { name = "Ahn'Qiraj Temple",            cat = 114, inst = 531,  min = 60, max = 60, entrances = { { uiMapID = 1451, x = 0.286, y = 0.923, continent = 1, wx = -8112,  wy = 1527  } } },
    [1615] = { name = "Ahn'Qiraj Ruins",             cat = 114, inst = 509,  min = 60, max = 60, entrances = { { uiMapID = 1451, x = 0.286, y = 0.923, continent = 1, wx = -8114,  wy = 1526  } } },
    [1710] = { name = "Scarlet Enclave",             cat = 114, inst = 0,    min = 60, max = 60, entrances = {} },
    [1987] = { name = "Hyjal Summit",                cat = 114, inst = 534,  min = 60, max = 60, entrances = { { uiMapID = 2482, x = 0.500, y = 0.500, continent = 1, wx = 5000,   wy = -2200 } } },
    [1988] = { name = "The Barrow Deeps",            cat = 114, inst = 3052, min = 60, max = 60, entrances = { { uiMapID = 2482, x = 0.500, y = 0.500, continent = 1, wx = 4850,   wy = -3392 }, { uiMapID = 1452, x = 0.550, y = 0.450, continent = 1, wx = 4850, wy = -3392 } } },
}

function SLFG.GetActivityChoices(categoryID)
    local activityIDs
    if type(C_LFGList) == "table" and type(C_LFGList.GetAvailableActivities) == "function" then
        local ok, available = pcall(C_LFGList.GetAvailableActivities, categoryID)
        if ok and type(available) == "table" then
            activityIDs = available
        end
    end
    if not activityIDs then
        activityIDs = {}
        for id, activity in pairs(SLFG.ACTIVITIES) do
            if activity.cat == categoryID then activityIDs[#activityIDs + 1] = id end
        end
    end

    local choicesByName, choices = {}, {}
    for _, id in ipairs(activityIDs) do
        local activity = SLFG.ACTIVITIES[id]
        local info
        if type(C_LFGList) == "table" and type(C_LFGList.GetActivityInfoTable) == "function" then
            local ok, result = pcall(C_LFGList.GetActivityInfoTable, id)
            if ok and type(result) == "table" then info = result end
        end

        if not activity then
            activity = {
                cat = categoryID,
                min = info and SLFG.ReadableNum(info.minLevelSuggestion, 1) or 1,
                max = info and SLFG.ReadableNum(info.maxLevelSuggestion, 60) or 60,
            }
        end

        local name = SLFG.GetActivityDisplayName(id)
        local key = string.lower(name)
        local choice = choicesByName[key]
        if not choice then
            choice = { id = id, activityIDs = {}, act = activity, name = name }
            choicesByName[key] = choice
            choices[#choices + 1] = choice
        end
        choice.activityIDs[#choice.activityIDs + 1] = id
        if activity.min < choice.act.min then choice.act.min = activity.min end
        if activity.max > choice.act.max then choice.act.max = activity.max end
    end

    table.sort(choices, function(a, b)
        if a.act.min ~= b.act.min then return a.act.min < b.act.min end
        return a.name < b.name
    end)
    return choices
end

local activityNameCache = {}
local activityMaxPlayersCache = {}

function SLFG.GetActivityDisplayName(activityID)
    if not activityID then return "" end
    local cached = activityNameCache[activityID]
    if cached then return cached end
    if type(C_LFGList) == "table" and type(C_LFGList.GetActivityInfoTable) == "function" then
        local ok, info = pcall(C_LFGList.GetActivityInfoTable, activityID)
        if ok and type(info) == "table" then
            if type(LFGUtil_GetActivityInfoName) == "function" then
                local ok2, n = pcall(LFGUtil_GetActivityInfoName, info)
                if ok2 and type(n) == "string" and n ~= "" then
                    activityNameCache[activityID] = n
                    return n
                end
            end
            local sn = SLFG.ReadableStr(info.shortName)
            if sn then activityNameCache[activityID] = sn; return sn end
            local fn = SLFG.ReadableStr(info.fullName)
            if fn then activityNameCache[activityID] = fn; return fn end
        end
    end
    local act = SLFG.ACTIVITIES[activityID]
    return (act and act.name) or ("Activity " .. tostring(activityID))
end

function SLFG.GetActivityMaxPlayers(activityID)
    if not activityID or activityID <= 0 then return 5 end
    local cached = activityMaxPlayersCache[activityID]
    if cached then return cached end
    local actInfo = SLFG.ACTIVITIES[activityID]
    local maxMembers = (actInfo and actInfo.cat == 114 and 40) or (activityID == 837 and 10) or 5
    if type(C_LFGList) == "table" and type(C_LFGList.GetActivityInfoTable) == "function" then
        local okAI, ai = pcall(C_LFGList.GetActivityInfoTable, activityID)
        local m = okAI and type(ai) == "table" and SLFG.ReadableNum(ai.maxNumPlayers)
        if m and m > 0 then
            maxMembers = m
            activityMaxPlayersCache[activityID] = maxMembers
        end
    end
    return maxMembers
end

local activityIconCache = {}
local dungeonFinderIcons

local LEGACY_ACTIVITY_ICONS = {
    [33] = "Interface\\LFGFrame\\LFGIcon-ShadowFangKeep",
    [34] = "Interface\\LFGFrame\\LFGIcon-StormwindStockades",
    [36] = "Interface\\LFGFrame\\LFGIcon-Deadmines",
    [43] = "Interface\\LFGFrame\\LFGIcon-WailingCaverns",
    [47] = "Interface\\LFGFrame\\LFGIcon-RazorfenKraul",
    [48] = "Interface\\LFGFrame\\LFGIcon-BlackfathomDeeps",
    [70] = "Interface\\LFGFrame\\LFGIcon-Uldaman",
    [90] = "Interface\\LFGFrame\\LFGIcon-Gnomeregan",
    [109] = "Interface\\LFGFrame\\LFGIcon-SunkenTemple",
    [129] = "Interface\\LFGFrame\\LFGIcon-RazorfenDowns",
    [189] = "Interface\\LFGFrame\\LFGIcon-ScarletMonastery",
    [209] = "Interface\\LFGFrame\\LFGIcon-ZulFarak",
    [229] = "Interface\\LFGFrame\\LFGIcon-BlackrockSpire",
    [230] = "Interface\\LFGFrame\\LFGIcon-BlackrockDepths",
    [289] = "Interface\\LFGFrame\\LFGIcon-Scholomance",
    [309] = "Interface\\LFGFrame\\LFGIcon-ZulGurub",
    [329] = "Interface\\LFGFrame\\LFGIcon-Stratholme",
    [349] = "Interface\\LFGFrame\\LFGIcon-Maraudon",
    [389] = "Interface\\LFGFrame\\LFGIcon-RagefireChasm",
    [409] = "Interface\\LFGFrame\\LFGIcon-MoltenCore",
    [429] = "Interface\\LFGFrame\\LFGIcon-DireMaul",
    [469] = "Interface\\LFGFrame\\LFGIcon-BlackwingLair",
    [509] = "Interface\\LFGFrame\\LFGIcon-AQRuins",
    [531] = "Interface\\LFGFrame\\LFGIcon-AQTemple",
    [533] = "Interface\\LFGFrame\\LFGIcon-Naxxramas",
    [534] = "Interface\\LFGFrame\\LFGIcon-HyjalSummit",
}

local FOREVER_ACTIVITY_ICONS = {
    [2784] = "Interface\\Icons\\Spell_Shadow_SummonFelHunter",
    [2875] = "Interface\\Icons\\Spell_Shadow_MindSteal",
    [2959] = "Interface\\Icons\\Spell_Arcane_Blink",
    [2970] = "Interface\\Icons\\Spell_Frost_SummonWaterElemental",
    [2974] = "Interface\\Icons\\Spell_Nature_StrangleVines",
    [2981] = "Interface\\Icons\\Spell_Nature_Lightning",
    [2994] = "Interface\\Icons\\INV_Misc_Key_03",
    [2998] = "Interface\\Icons\\Trade_Mining",
    [2999] = "Interface\\Icons\\Spell_Shadow_RaiseDead",
    [3001] = "Interface\\Icons\\Ability_Hunter_Pet_Raptor",
    [3039] = "Interface\\Icons\\Ability_Hunter_Pet_Crocolisk",
    [3052] = "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01",
    [3065] = "Interface\\Icons\\INV_Misc_Head_Dwarf_01",
}

local function BuildDungeonFinderIcons()
    if dungeonFinderIcons then return dungeonFinderIcons end
    dungeonFinderIcons = {}
    if type(GetLFGDungeonInfo) ~= "function" then return dungeonFinderIcons end

    local missing = 0
    for dungeonID = 1, 3000 do
        local info = { pcall(GetLFGDungeonInfo, dungeonID) }
        local name = info[1] and SLFG.ReadableStr(info[2])
        if not name then
            missing = missing + 1
            if missing >= 400 then break end
        else
            missing = 0
            local texture = info[12]
            local instanceID = SLFG.ReadableNum(info[23])
            if instanceID and instanceID > 0 and texture then
                if type(texture) == "number" then
                    if texture > 0 then dungeonFinderIcons[instanceID] = texture end
                elseif type(texture) == "string" and texture ~= "" then
                    if not texture:find("[/\\]") then
                        texture = "Interface\\LFGFrame\\LFGIcon-" .. texture
                    end
                    dungeonFinderIcons[instanceID] = texture
                end
            end
        end
    end
    return dungeonFinderIcons
end

function SLFG.GetActivityIconMarkup(activityID, size)
    if not activityID then return "" end

    local icon = activityIconCache[activityID]
    if icon == nil then
        local activity = SLFG.ACTIVITIES[activityID]
        local instanceID = activity and activity.inst
        if instanceID and instanceID > 0 then
            icon = LEGACY_ACTIVITY_ICONS[instanceID]
                or FOREVER_ACTIVITY_ICONS[instanceID]
                or BuildDungeonFinderIcons()[instanceID]
        end
        activityIconCache[activityID] = icon or false
    end
    if not icon then return "" end

    size = size or 16
    local crop = type(icon) == "string" and icon:find("Interface\\Icons\\", 1, true)
    if crop then
        return string.format("|T%s:%d:%d:0:0:64:64:5:59:5:59|t ", tostring(icon), size, size)
    end
    return string.format("|T%s:%d:%d|t ", tostring(icon), size, size)
end
