local addonName, SLFG = ...
local L = SLFG.L
local UI = SLFG.UI

local CATEGORIES = {
    { id = 2,   label = L.CATEGORY_DUNGEONS },
    { id = 114, label = L.CATEGORY_RAIDS },
}

local DIST_OPTIONS = {
    { value = 0,    label = L.DISTANCE_ALL },
    { value = 500,  label = L.DISTANCE_500 },
    { value = 1500, label = L.DISTANCE_1500 },
    { value = 3000, label = L.DISTANCE_3000 },
    { value = 5000, label = L.DISTANCE_5000 },
    { value = -1,   label = L.DISTANCE_CONTINENT },
}

local SORT_OPTIONS = {
    { value = "distance", label = L.SORT_DISTANCE },
    { value = "members",  label = L.SORT_MEMBERS },
    { value = "name",     label = L.SORT_NAME },
}

local function GetOptionLabel(options, key, value, fallback)
    for _, option in ipairs(options) do
        if option[key] == value then return option.label end
    end
    return fallback
end

local function GetAvailableCategories()
    if type(C_LFGList) == "table"
        and type(C_LFGList.GetAvailableCategories) == "function"
        and type(C_LFGList.GetLfgCategoryInfo) == "function" then
        local ok, categoryIDs = pcall(C_LFGList.GetAvailableCategories)
        if ok and type(categoryIDs) == "table" then
            local categories = {}
            for _, id in ipairs(categoryIDs) do
                local okInfo, info = pcall(C_LFGList.GetLfgCategoryInfo, id)
                if okInfo and type(info) == "table" and type(info.name) == "string"
                    and #SLFG.GetActivityChoices(id) > 0 then
                    categories[#categories + 1] = { id = id, label = info.name }
                end
            end
            if #categories > 0 then return categories end
        end
    end
    return CATEGORIES
end

local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local AUTO_REFRESH_INTERVAL = 30

function SLFG.BuildBrowseTab(parent, mode)
    local panel = CreateFrame("Frame", nil, parent)
    local cdb = SLFG.GetCharDB()
    local db = SLFG.GetDB()
    local filters = (mode == "PLAYER") and cdb.playerSearchFilters or cdb.groupSearchFilters
    filters.playstyles = filters.playstyles or {}
    local autoRefreshTicker

    local function HasActivitySelection()
        return filters.allActivities == true or (type(filters.activityIDs) == "table" and #filters.activityIDs > 0)
    end

    local function StopAutoRefresh()
        if autoRefreshTicker then
            autoRefreshTicker:Cancel()
            autoRefreshTicker = nil
        end
    end

    local function StartAutoRefresh()
        StopAutoRefresh()
        if not filters.autoRefresh or not panel:IsVisible() then return end
        autoRefreshTicker = C_Timer.NewTicker(AUTO_REFRESH_INTERVAL, function()
            if not panel:IsVisible() then
                StopAutoRefresh()
                return
            end
            if not SLFG.searchState.searching and HasActivitySelection() then
                SLFG.ExecuteSearch(mode, filters)
            end
        end)
    end

    local function IsActivityVisible(id, activity)
        if activity.cat ~= 2 or db.showAllDungeonLevels then return true end
        local playerLevel = type(UnitLevel) == "function" and UnitLevel("player") or nil
        if type(playerLevel) ~= "number" or playerLevel <= 0 then return true end
        return playerLevel >= activity.min and playerLevel <= activity.max
    end

    local function IsChoiceSelected(choice)
        for _, activityID in ipairs(filters.activityIDs or {}) do
            for _, choiceID in ipairs(choice.activityIDs) do
                if activityID == choiceID then return true end
            end
        end
        return false
    end

    local function ToggleChoice(choice)
        filters.activityIDs = filters.activityIDs or {}
        if IsChoiceSelected(choice) then
            local choiceIDs = {}
            for _, id in ipairs(choice.activityIDs) do choiceIDs[id] = true end
            local remaining = {}
            for _, id in ipairs(filters.activityIDs) do
                if not choiceIDs[id] then remaining[#remaining + 1] = id end
            end
            filters.activityIDs = remaining
        else
            for _, id in ipairs(choice.activityIDs) do
                filters.activityIDs[#filters.activityIDs + 1] = id
            end
        end
    end

    local function GetSelectedChoices()
        local selected = {}
        local choices = SLFG.GetActivityChoices(filters.categoryID or 2)
        local available = {}
        for _, choice in ipairs(choices) do
            for _, id in ipairs(choice.activityIDs) do available[id] = true end
        end
        local retained = {}
        for _, id in ipairs(filters.activityIDs or {}) do
            if available[id] then retained[#retained + 1] = id end
        end
        filters.activityIDs = retained
        for _, choice in ipairs(choices) do
            if IsChoiceSelected(choice) then selected[#selected + 1] = choice end
        end
        return selected
    end

    local function EnsurePlayerActivitySelected()
        local selected = GetSelectedChoices()
        if selected[1] and IsActivityVisible(selected[1].id, selected[1].act) then
            filters.activityIDs = CopyTable(selected[1].activityIDs)
            return
        end
        filters.activityIDs = {}
    end
    EnsurePlayerActivitySelected()

    -- 1. Two-Row Top Toolbar (prevents neighboring dropdowns from clipping)
    local toolbar = CreateFrame("Frame", nil, panel)
    toolbar:SetHeight(68)
    toolbar:SetPoint("TOPLEFT", 0, -2)
    toolbar:SetPoint("TOPRIGHT", 0, -2)

    local function GetCategoryLabel(categoryID)
        return GetOptionLabel(GetAvailableCategories(), "id", categoryID, L.CATEGORY_DUNGEONS)
    end
    local catBtn, UpdateActText
    catBtn = UI.CreateWoWDropdown(toolbar, 140, GetCategoryLabel(filters.categoryID or 2), function(_, root)
        for _, category in ipairs(GetAvailableCategories()) do
            local choices = SLFG.GetActivityChoices(category.id)
            local iconPrefix = choices[1] and SLFG.GetActivityIconMarkup(choices[1].id) or ""
            root:CreateRadio(iconPrefix .. category.label, function()
                return (filters.categoryID or 2) == category.id
            end, function()
                filters.categoryID = category.id
                filters.activityIDs = {}
                filters.allActivities = false
                EnsurePlayerActivitySelected()
                catBtn:OverrideText(category.label)
                UpdateActText()
                SLFG.RebuildFilteredResults()
            end)
        end
    end)
    catBtn:SetPoint("TOPLEFT", toolbar, "TOPLEFT", 0, -4)
    catBtn:OverrideText(GetCategoryLabel(filters.categoryID or 2))
    panel.catBtn = catBtn

    UpdateActText = function()
        local selected = GetSelectedChoices()
        local n = #selected
        if n == 0 then
            panel.actBtn:OverrideText(filters.allActivities and L.ALL_ACTIVITIES or L.SELECT_ACTIVITY)
        elseif n == 1 then
            local choice = selected[1]
            panel.actBtn:OverrideText(SLFG.GetActivityIconMarkup(choice.id) .. choice.name)
        else
            panel.actBtn:OverrideText(SLFG.GetActivityIconMarkup(selected[1].id)
                .. string.format(L.ACTIVITIES_SELECTED, n))
        end
    end

    local actBtn = UI.CreateWoWDropdown(toolbar, 210, L.SELECT_ACTIVITY, function(_, root)
        if mode ~= "PLAYER" then
            root:CreateRadio(L.ALL_ACTIVITIES, function()
                return filters.allActivities == true and not (filters.activityIDs and #filters.activityIDs > 0)
            end, function()
                filters.activityIDs = {}
                filters.allActivities = true
                UpdateActText()
                SLFG.RebuildFilteredResults()
            end)
        end

        local list = {}
        for _, choice in ipairs(SLFG.GetActivityChoices(filters.categoryID or 2)) do
            if IsActivityVisible(choice.id, choice.act) then
                list[#list + 1] = {
                    id = choice.id,
                    activityIDs = choice.activityIDs,
                    name = choice.name,
                    label = SLFG.GetActivityIconMarkup(choice.id)
                        .. string.format("%s (%d-%d)", choice.name, choice.act.min, choice.act.max),
                    min = choice.act.min,
                }
            end
        end
        table.sort(list, function(a, b)
            if a.min ~= b.min then return a.min < b.min end
            return a.label < b.label
        end)
        for _, item in ipairs(list) do
            if mode == "PLAYER" then
                root:CreateRadio(item.label, function()
                    return IsChoiceSelected(item)
                end, function()
                    filters.allActivities = false
                    filters.activityIDs = {}
                    for _, id in ipairs(item.activityIDs) do
                        filters.activityIDs[#filters.activityIDs + 1] = id
                    end
                    UpdateActText()
                    SLFG.ExecuteSearch(mode, filters)
                end)
            else
                root:CreateCheckbox(item.label, function()
                    return IsChoiceSelected(item)
                end, function()
                    filters.allActivities = false
                    ToggleChoice(item)
                    UpdateActText()
                    SLFG.ExecuteSearch(mode, filters)
                end)
            end
        end
    end)
    actBtn:SetPoint("TOPLEFT", catBtn, "TOPRIGHT", 6, 0)
    panel.actBtn = actBtn
    UpdateActText()

    -- 3 Role Icon Toggles
    local tBtn = UI.CreateRoleIconToggle(toolbar, "TANK", 24, function(v)
        filters.roles.TANK = v or false; SLFG.RebuildFilteredResults()
    end, L.ROLE_TANK, true)
    tBtn:SetPoint("TOPLEFT", actBtn, "TOPRIGHT", 8, -2)
    tBtn:SetFilterState(filters.roles.TANK)

    local hBtn = UI.CreateRoleIconToggle(toolbar, "HEALER", 24, function(v)
        filters.roles.HEALER = v or false; SLFG.RebuildFilteredResults()
    end, L.ROLE_HEALER, true)
    hBtn:SetPoint("TOPLEFT", tBtn, "TOPRIGHT", 3, 0)
    hBtn:SetFilterState(filters.roles.HEALER)

    local dBtn = UI.CreateRoleIconToggle(toolbar, "DAMAGER", 24, function(v)
        filters.roles.DAMAGER = v or false; SLFG.RebuildFilteredResults()
    end, L.ROLE_DAMAGER, true)
    dBtn:SetPoint("TOPLEFT", hBtn, "TOPRIGHT", 3, 0)
    dBtn:SetFilterState(filters.roles.DAMAGER)

    -- Language Dropdown (client languages, with flags)
    local LANG_TAGS = { "DE", "EN", "FR", "ES", "IT", "PT", "RU" }
    local function FlagStr(tag)
        return "|T" .. UI.FlagTexture(tag) .. ":11:16|t "
    end
    filters.languages = filters.languages or {}
    local function LangSummary()
        if filters.sameLanguageOnly then
            return FlagStr(SLFG.GetPrimaryLangTag()) .. L.LANG_ONLY_MINE
        end
        local sel = {}
        for _, t in ipairs(LANG_TAGS) do
            if filters.languages[t] then sel[#sel + 1] = t end
        end
        if #sel == 0 then return L.LANG_ALL end
        if #sel == 1 then return FlagStr(sel[1]) .. (L["LANG_" .. sel[1]] or sel[1]) end
        local s = ""
        for _, t in ipairs(sel) do s = s .. FlagStr(t) end
        return s
    end
    local langBtn
    local function LangChanged()
        langBtn:OverrideText(LangSummary())
        if HasActivitySelection() then
            SLFG.ExecuteSearch(mode, filters)
        end
    end
    langBtn = UI.CreateWoWDropdown(toolbar, 140, L.LANG_ALL, function(_, root)
        root:CreateRadio(L.LANG_ALL, function()
            return not filters.sameLanguageOnly and not next(filters.languages)
        end, function()
            filters.sameLanguageOnly = false
            wipe(filters.languages)
            LangChanged()
        end)
        root:CreateRadio(FlagStr(SLFG.GetPrimaryLangTag()) .. L.LANG_ONLY_MINE, function()
            return filters.sameLanguageOnly == true
        end, function()
            filters.sameLanguageOnly = true
            wipe(filters.languages)
            LangChanged()
        end)
        root:CreateDivider()
        for _, t in ipairs(LANG_TAGS) do
            root:CreateCheckbox(FlagStr(t) .. (L["LANG_" .. t] or t), function()
                return filters.languages[t] == true
            end, function()
                filters.sameLanguageOnly = false
                filters.languages[t] = (not filters.languages[t]) or nil
                LangChanged()
            end)
        end
    end)
    langBtn:SetPoint("TOPLEFT", toolbar, "TOPLEFT", 0, -40)
    langBtn:OverrideText(LangSummary())

    -- Distance Dropdown
    local distBtn = UI.CreateWoWDropdown(toolbar, 122,
        GetOptionLabel(DIST_OPTIONS, "value", filters.maxMeters or 0, L.DISTANCE_ALL), function(_, root)
        for _, opt in ipairs(DIST_OPTIONS) do
            root:CreateRadio(opt.label, function() return (filters.maxMeters or 0) == opt.value end, function()
                filters.maxMeters = opt.value
                panel.distBtn:OverrideText(opt.label)
                SLFG.RebuildFilteredResults()
            end)
        end
    end)
    distBtn:SetPoint("TOPLEFT", langBtn, "TOPRIGHT", 6, 0)
    panel.distBtn = distBtn

    local recommendedCB
    if mode == "PLAYER" then
        recommendedCB = UI.CreateCheckbox(toolbar, L.FILTER_RECOMMENDED, function(v)
            filters.recommendedOnly = v
            SLFG.RebuildFilteredResults()
        end)
        recommendedCB:SetPoint("LEFT", distBtn, "RIGHT", 10, 0)
        recommendedCB:SetChecked(filters.recommendedOnly == true)
        local recLabelW = (recommendedCB.label and recommendedCB.label:GetStringWidth()) or 70
        recommendedCB:SetHitRectInsets(0, -math.max(70, math.ceil(recLabelW) + 6), 0, 0)
        recommendedCB:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L.FILTER_RECOMMENDED, 1, 0.82, 0)
            GameTooltip:AddLine(L.FILTER_RECOMMENDED_TIP, 1, 1, 1, true)
            GameTooltip:AddLine(L.FILTER_RECOMMENDED_TIP_ROLES, 0.85, 0.92, 0.95, true)
            GameTooltip:AddLine(L.FILTER_RECOMMENDED_TIP_CLASSES, 0.85, 0.92, 0.95, true)
            GameTooltip:AddLine(L.FILTER_RECOMMENDED_TIP_DIST, 0.85, 0.92, 0.95, true)
            GameTooltip:Show()
        end)
        recommendedCB:SetScript("OnLeave", GameTooltip_Hide)
    end

    -- Right-anchored Search & Filter Buttons (never clip!)
    local searchBtn = UI.CreateWoWButton(toolbar, L.BTN_SEARCH, 90, 24)
    searchBtn:SetPoint("TOPRIGHT", toolbar, "TOPRIGHT", 0, -40)
    searchBtn:SetScript("OnClick", function()
        if not HasActivitySelection() then
            if UIErrorsFrame and UIErrorsFrame.AddMessage then
                UIErrorsFrame:AddMessage(L.SELECT_ACTIVITY_REQUIRED, 1, 0.82, 0)
            end
            return
        end
        SLFG.ExecuteSearch(mode, filters)
    end)

    local filterOpen = false
    local moreBtn = CreateFrame("Button", nil, toolbar, "UIMenuButtonStretchTemplate")
    moreBtn:SetSize(72, 24)
    moreBtn:SetPoint("TOPRIGHT", toolbar, "TOPRIGHT", -96, -40)
    moreBtn:SetText(L.BTN_MORE_FILTERS)
    local warnIcon = moreBtn:CreateTexture(nil, "OVERLAY")
    warnIcon:SetTexture(UI.TEX.WARNING)
    warnIcon:SetSize(12, 12)
    warnIcon:SetPoint("TOPRIGHT", -2, -2)
    warnIcon:Hide()

    -- 2. Collapsible Filter Drawer
    local drawer = CreateFrame("Frame", nil, panel, "InsetFrameTemplate")
    drawer:SetHeight(90)
    drawer:SetPoint("TOPLEFT", toolbar, "BOTTOMLEFT", 0, -4)
    drawer:SetPoint("TOPRIGHT", toolbar, "BOTTOMRIGHT", 0, -4)
    drawer:Hide()
    panel.drawer = drawer

    moreBtn:SetScript("OnClick", function()
        filterOpen = not filterOpen
        drawer:SetShown(filterOpen)
        panel:UpdateListAnchor()
    end)

    local searchBox = UI.CreateEditBox(drawer, 180, 22, L.SEARCH_BOX_PLACEHOLDER)
    searchBox:SetPoint("TOPLEFT", 10, -7)
    searchBox:SetScript("OnTextChanged", function(self)
        filters.searchText = self:GetText() or ""
        if self._placeholder then self._placeholder:SetShown(filters.searchText == "") end
        SLFG.RebuildFilteredResults()
    end)

    local minLvl = UI.CreateEditBox(drawer, 48, 22, L.LEVEL_MIN, true)
    minLvl:SetPoint("LEFT", searchBox, "RIGHT", 10, 0)
    minLvl:SetScript("OnTextChanged", function(self)
        filters.minLevel = tonumber(self:GetText()) or 0
        if self._placeholder then self._placeholder:SetShown(self:GetText() == "") end
        SLFG.RebuildFilteredResults()
    end)

    local maxLvl = UI.CreateEditBox(drawer, 48, 22, L.LEVEL_MAX, true)
    maxLvl:SetPoint("LEFT", minLvl, "RIGHT", 6, 0)
    maxLvl:SetScript("OnTextChanged", function(self)
        filters.maxLevel = tonumber(self:GetText()) or 0
        if self._placeholder then self._placeholder:SetShown(self:GetText() == "") end
        SLFG.RebuildFilteredResults()
    end)

    local addonOnlyCB = UI.CreateCheckbox(drawer, L.FILTER_ADDON_ONLY, function(v)
        filters.addonOnly = v; SLFG.RebuildFilteredResults()
    end)
    addonOnlyCB:SetPoint("LEFT", maxLvl, "RIGHT", 10, 0)
    addonOnlyCB:SetChecked(filters.addonOnly)

    local playstyleBtn
    local function UpdatePlaystyleText()
        local count, only = 0, nil
        for _, playstyle in ipairs(SLFG.PLAYSTYLES) do
            if filters.playstyles[playstyle.key] then
                count, only = count + 1, playstyle
            end
        end
        local text
        if count == 0 or count == #SLFG.PLAYSTYLES then
            text = L.PLAYSTYLE_ALL
        elseif count == 1 then
            text = SLFG.GetPlaystyleName(only.value)
        else
            text = string.format(L.PLAYSTYLES_SELECTED, count)
        end
        playstyleBtn:OverrideText(text)
    end

    playstyleBtn = UI.CreateWoWDropdown(drawer, 150, L.PLAYSTYLE_ALL, function(_, root)
        for _, playstyle in ipairs(SLFG.PLAYSTYLES) do
            root:CreateCheckbox(SLFG.GetPlaystyleName(playstyle.value), function()
                return filters.playstyles[playstyle.key] == true
            end, function()
                filters.playstyles[playstyle.key] = not filters.playstyles[playstyle.key]
                UpdatePlaystyleText()
                SLFG.RebuildFilteredResults()
            end)
        end
    end)
    playstyleBtn:SetPoint("TOPRIGHT", drawer, "TOPRIGHT", -10, -7)
    panel.playstyleBtn = playstyleBtn
    UpdatePlaystyleText()

    local noBossesCB
    if mode == "GROUP" then
        noBossesCB = UI.CreateCheckbox(drawer, L.FILTER_NO_BOSSES, function(v)
            filters.noBossesDefeated = v; SLFG.RebuildFilteredResults()
        end)
        noBossesCB:SetChecked(filters.noBossesDefeated)
    end

    local resetBtn = UI.CreateWoWButton(drawer, L.BTN_RESET, 64, 20)
    resetBtn:SetPoint("BOTTOMRIGHT", drawer, "BOTTOMRIGHT", -8, 6)

    local sortBtn = UI.CreateWoWDropdown(drawer, 118,
        GetOptionLabel(SORT_OPTIONS, "value", filters.sortBy or "distance", L.SORT_DISTANCE), function(_, root)
        for _, opt in ipairs(SORT_OPTIONS) do
            root:CreateRadio(opt.label, function() return (filters.sortBy or "distance") == opt.value end, function()
                filters.sortBy = opt.value
                panel.sortBtn:OverrideText(opt.label)
                SLFG.RebuildFilteredResults()
            end)
        end
    end)
    sortBtn:SetPoint("RIGHT", resetBtn, "LEFT", -6, 0)
    panel.sortBtn = sortBtn

    local classBtns = {}
    local prevCls
    for _, cls in ipairs(CLASSES) do
        local cb = UI.CreateClassIconToggle(drawer, cls, 24, function(v)
            filters.classes[cls] = v; SLFG.RebuildFilteredResults()
        end, true)
        cb:SetFilterState(filters.classes[cls])
        if prevCls then
            cb:SetPoint("LEFT", prevCls, "RIGHT", 4, 0)
        else
            cb:SetPoint("BOTTOMLEFT", 10, 6)
        end
        classBtns[#classBtns + 1] = cb
        prevCls = cb
    end
    if noBossesCB then
        noBossesCB:SetPoint("LEFT", prevCls, "RIGHT", 12, 0)
    end

    resetBtn:SetScript("OnClick", function()
        filters.activityIDs = {}
        filters.allActivities = false
        filters.roles = { TANK = false, HEALER = false, DAMAGER = false }
        filters.sameLanguageOnly = false
        filters.languages = {}
        langBtn:OverrideText(L.LANG_ALL)
        filters.sortBy = "distance"
        sortBtn:OverrideText(L.SORT_DISTANCE)
        filters.maxMeters = 0
        filters.minLevel = 0
        filters.maxLevel = 0
        filters.classes = {}
        filters.playstyles = {}
        filters.addonOnly = false
        filters.noBossesDefeated = false
        filters.recommendedOnly = false
        filters.autoFillMinLevel = 0
        filters.autoFillMaxLevel = 0
        filters.searchText = ""
        tBtn:SetFilterState(false); hBtn:SetFilterState(false); dBtn:SetFilterState(false)
        addonOnlyCB:SetChecked(false)
        if noBossesCB then noBossesCB:SetChecked(false) end
        if recommendedCB then recommendedCB:SetChecked(false) end
        for _, cb in ipairs(classBtns) do cb:SetFilterState(false) end
        searchBox:SetText(""); minLvl:SetText(""); maxLvl:SetText("")
        if panel.autoFillMinLvl then panel.autoFillMinLvl:SetText("") end
        if panel.autoFillMaxLvl then panel.autoFillMaxLvl:SetText("") end
        UpdateActText()
        UpdatePlaystyleText()
        distBtn:OverrideText(L.DISTANCE_ALL)
        SLFG.RebuildFilteredResults()
    end)

    -- 3. Dark Marble Results Well & Animated Searching Overlay
    local well, sf, scrollChild, emptyText = UI.CreateMarbleScrollList(panel)

    local loadingFrame = CreateFrame("Frame", nil, well)
    loadingFrame:SetSize(260, 130)
    loadingFrame:SetPoint("CENTER", well, "CENTER", 0, 8)
    loadingFrame:Hide()

    local function MakeRadarRing(delay)
        local ring = loadingFrame:CreateTexture(nil, "BACKGROUND")
        ring:SetSize(66, 66)
        ring:SetPoint("CENTER", loadingFrame, "CENTER", 0, 16)
        ring:SetTexture("Interface\\COMMON\\StreamCircle")
        ring:SetBlendMode("ADD")
        ring:SetVertexColor(0.0, 0.85, 0.65, 0.65)

        local ag = ring:CreateAnimationGroup()
        ag:SetLooping("REPEAT")
        local scale = ag:CreateAnimation("Scale")
        scale:SetScaleFrom(0.55, 0.55)
        scale:SetScaleTo(1.75, 1.75)
        scale:SetDuration(1.4)
        scale:SetSmoothing("OUT")
        if delay > 0 then scale:SetStartDelay(delay) end
        local alpha = ag:CreateAnimation("Alpha")
        alpha:SetFromAlpha(0.65)
        alpha:SetToAlpha(0)
        alpha:SetDuration(1.4)
        alpha:SetSmoothing("OUT")
        if delay > 0 then alpha:SetStartDelay(delay) end
        return ag
    end

    local ring1Anim = MakeRadarRing(0)
    local ring2Anim = MakeRadarRing(0.7)

    local spinner = CreateFrame("Frame", nil, loadingFrame, "LoadingSpinnerTemplate")
    spinner:SetSize(62, 62)
    spinner:SetPoint("CENTER", loadingFrame, "CENTER", 0, 16)

    local emblem = loadingFrame:CreateTexture(nil, "ARTWORK")
    emblem:SetSize(32, 32)
    emblem:SetPoint("CENTER", spinner, "CENTER", 0, 0)
    emblem:SetTexture(SLFG.ICON_ROUND_TEXTURE)

    local emblemPulse = emblem:CreateAnimationGroup()
    emblemPulse:SetLooping("BOUNCE")
    local eAlpha = emblemPulse:CreateAnimation("Alpha")
    eAlpha:SetFromAlpha(0.8)
    eAlpha:SetToAlpha(1.0)
    eAlpha:SetDuration(0.7)
    eAlpha:SetSmoothing("IN_OUT")

    local loadingText = loadingFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    loadingText:SetPoint("TOP", spinner, "BOTTOM", 0, -6)
    loadingText:SetTextColor(0.0, 0.88, 0.68)

    local loadingSub = loadingFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    loadingSub:SetPoint("TOP", loadingText, "BOTTOM", 0, -4)
    loadingSub:SetTextColor(0.75, 0.78, 0.82)

    local fadeIn = loadingFrame:CreateAnimationGroup()
    local fAlpha = fadeIn:CreateAnimation("Alpha")
    fAlpha:SetFromAlpha(0)
    fAlpha:SetToAlpha(1)
    fAlpha:SetDuration(0.16)

    local loadingTicker
    local dotStep = 0
    local dotFrames = { "", ".", "..", "..." }

    local function StopLoadingAnimation()
        if loadingTicker then
            loadingTicker:Cancel()
            loadingTicker = nil
        end
        ring1Anim:Stop()
        ring2Anim:Stop()
        emblemPulse:Stop()
        fadeIn:Stop()
        loadingFrame:Hide()
    end

    local function StartLoadingAnimation()
        if loadingTicker then return end
        dotStep = 0
        local sel = GetSelectedChoices()
        if #sel == 1 then
            loadingSub:SetText(sel[1].name or "")
        elseif #sel > 1 then
            loadingSub:SetText(string.format(L.ACTIVITIES_SELECTED, #sel))
        elseif filters.allActivities then
            loadingSub:SetText(L.ALL_ACTIVITIES)
        else
            loadingSub:SetText("")
        end
        loadingText:SetText(L.SEARCHING)
        loadingFrame:Show()
        fadeIn:Play()
        ring1Anim:Play()
        ring2Anim:Play()
        emblemPulse:Play()
        loadingTicker = C_Timer.NewTicker(0.35, function()
            dotStep = (dotStep % #dotFrames) + 1
            loadingText:SetText(L.SEARCHING .. dotFrames[dotStep])
        end)
    end

    -- 4. Slim Bottom Bar (Quick Apply Role + Note + Result Count)
    local bottomBar = CreateFrame("Frame", nil, panel)
    bottomBar:SetHeight(26)
    bottomBar:SetPoint("BOTTOMLEFT", 0, 0)
    bottomBar:SetPoint("BOTTOMRIGHT", 0, 0)

    local applyNoteBox
    if mode == "GROUP" then
        local lbl = bottomBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetPoint("LEFT", 4, 0)
        lbl:SetText(L.MY_APPLY_ROLES)

        local myT = UI.CreateRoleIconToggle(bottomBar, "TANK", 22, function(v) cdb.myRoles.TANK = v end, L.ROLE_TANK)
        myT:SetPoint("LEFT", lbl, "RIGHT", 6, 0)
        myT:SetChecked(cdb.myRoles.TANK)

        local myH = UI.CreateRoleIconToggle(bottomBar, "HEALER", 22, function(v) cdb.myRoles.HEALER = v end, L.ROLE_HEALER)
        myH:SetPoint("LEFT", myT, "RIGHT", 3, 0)
        myH:SetChecked(cdb.myRoles.HEALER)

        local myD = UI.CreateRoleIconToggle(bottomBar, "DAMAGER", 22, function(v) cdb.myRoles.DAMAGER = v end, L.ROLE_DAMAGER)
        myD:SetPoint("LEFT", myH, "RIGHT", 3, 0)
        myD:SetChecked(cdb.myRoles.DAMAGER)

        applyNoteBox = UI.CreateEditBox(bottomBar, 260, 20, L.APPLY_NOTE_PLACEHOLDER)
        applyNoteBox:SetPoint("LEFT", myD, "RIGHT", 10, 0)
    else
        local autoFillWin
        local autoFillState = {
            myRole = nil,
            rejected = {}, -- [key] = true
            invited = {},  -- [key] = { entry, role, tier, fallback }
        }

        local function RoleName(role)
            if role == "TANK" then return L.ROLE_TANK end
            if role == "HEALER" then return L.ROLE_HEALER end
            if role == "DAMAGER" then return L.ROLE_DAMAGER end
            return tostring(role or "?")
        end

        local function TierName(tier)
            local labels = {
                [1] = L.REC_TIER_ZONE,
                [2] = L.REC_TIER_NEARBY,
                [3] = L.REC_TIER_REGION,
                [4] = L.REC_TIER_CONTINENT,
                [5] = L.REC_TIER_ANY,
            }
            return labels[tier] or L.REC_TIER_ANY
        end

        local function OfferedRolesStr(entry)
            if not entry or entry.rolesKnown == false or type(entry.roles) ~= "table" then return "?" end
            local t = {}
            if entry.roles.TANK then t[#t + 1] = "T" end
            if entry.roles.HEALER then t[#t + 1] = "H" end
            if entry.roles.DAMAGER then t[#t + 1] = "D" end
            return #t > 0 and table.concat(t, "/") or "?"
        end

        local function RefreshAutoFillWindow()
            if not autoFillWin or not autoFillWin:IsShown() then return end

            local compNow = SLFG.GetCurrentGroupComposition(autoFillState.myRole)
            for k in pairs(autoFillState.invited) do
                if compNow.memberKeys[k] then
                    autoFillState.invited[k] = nil
                end
            end

            local data = SLFG.BuildAutoFillSuggestions(autoFillState.myRole, autoFillState.rejected, autoFillState.invited)
            local comp = data.comp
            local nc = data.needCounts

            autoFillWin.statusText:SetText(string.format(
                L.AUTOFILL_WIN_STATUS,
                comp.totalMembers,
                RoleName(autoFillState.myRole),
                nc.TANK, L.ROLE_TANK,
                nc.HEALER, L.ROLE_HEALER,
                nc.DAMAGER, L.ROLE_DAMAGER
            ))

            local displayItems = {}
            for k, item in pairs(autoFillState.invited) do
                if not comp.memberKeys[k] then
                    displayItems[#displayItems + 1] = {
                        entry = item.entry,
                        role = item.role,
                        tier = item.tier,
                        fallback = item.fallback,
                        isInvited = true,
                    }
                end
            end
            for _, item in ipairs(data.suggestions) do
                displayItems[#displayItems + 1] = {
                    entry = item.entry,
                    role = item.role,
                    tier = item.tier,
                    fallback = item.fallback,
                    isInvited = false,
                }
            end
            autoFillWin.currentItems = displayItems

            for i = 1, 4 do
                local row = autoFillWin.rows[i]
                local item = displayItems[i]
                if item and item.entry then
                    local e = item.entry
                    local rAtlas = UI.ROLE_LARGE_ATLAS[item.role]
                    if rAtlas then
                        row.roleIcon:SetAtlas(rAtlas, false)
                        row.roleIcon:Show()
                    else
                        row.roleIcon:Hide()
                    end
                    local cAtlas = UI.ClassAtlas(e.classFile)
                    if cAtlas then
                        row.classIcon:SetAtlas(cAtlas, false)
                        row.classIcon:Show()
                    else
                        row.classIcon:Hide()
                    end
                    local cr, cg, cb = SLFG.ClassColor(e.classFile)
                    row.nameText:SetTextColor(cr, cg, cb)
                    local lvlStr = type(e.level) == "number" and (" (" .. e.level .. ")") or ""
                    local fbStr = item.fallback and (" |cffff9900[" .. L.AUTOFILL_DEMO_FALLBACK .. "]|r") or ""
                    row.nameText:SetText((e.leaderName or "?") .. "|cffcccccc" .. lvlStr .. "|r" .. fbStr)

                    local dr, dg, dbCol = SLFG.DistanceColor(e.distMeters, e.distStatus)
                    local distHex = string.format("%02x%02x%02x", math.floor(dr * 255), math.floor(dg * 255), math.floor(dbCol * 255))
                    row.infoText:SetText(string.format(
                        "|cffffd100%s|r [%s]  •  |cff%s%s (%s)|r",
                        RoleName(item.role),
                        OfferedRolesStr(e),
                        distHex,
                        TierName(item.tier),
                        SLFG.FormatDistance(e.distMeters, e.distStatus)
                    ))

                    if item.isInvited then
                        row.inviteBtn:SetText(L.AUTOFILL_WIN_INVITED)
                        row.inviteBtn:SetEnabled(false)
                    else
                        row.inviteBtn:SetText(L.BTN_INVITE)
                        row.inviteBtn:SetEnabled(true)
                        row.inviteBtn:SetScript("OnClick", function()
                            if SLFG.InviteAutoFillSuggestion(e, item.role, autoFillState.myRole) then
                                autoFillState.invited[e.leaderKey] = {
                                    entry = e,
                                    role = item.role,
                                    tier = item.tier,
                                    fallback = item.fallback,
                                }
                                RefreshAutoFillWindow()
                            end
                        end)
                    end

                    row.rejectBtn:SetScript("OnClick", function()
                        autoFillState.invited[e.leaderKey] = nil
                        autoFillState.rejected[e.leaderKey] = true
                        RefreshAutoFillWindow()
                    end)
                    row:Show()
                else
                    row:Hide()
                end
            end

            if comp.totalMembers >= 5 then
                autoFillWin.emptyText:SetText("|cff00ff88" .. L.AUTOFILL_COMPLETE .. "|r")
                autoFillWin.emptyText:Show()
            elseif #displayItems == 0 then
                autoFillWin.emptyText:SetText(L.AUTOFILL_NO_MATCH)
                autoFillWin.emptyText:Show()
            else
                autoFillWin.emptyText:Hide()
            end

            local hasPendingInvitable = false
            for _, item in ipairs(displayItems) do
                if not item.isInvited then
                    hasPendingInvitable = true
                    break
                end
            end
            autoFillWin.inviteAllBtn:SetEnabled(hasPendingInvitable)
            autoFillWin.statsText:SetText(string.format(
                L.AUTOFILL_DEMO_STATS,
                data.poolCount, data.eligibleCount, data.skippedNote, data.skippedLevel, data.skippedInGroup
            ))
        end

        local function EnsureAutoFillWindow()
            if autoFillWin then return autoFillWin end
            local w = CreateFrame("Frame", "SimpleLFGForeverAutoFillFrame", UIParent, "BasicFrameTemplateWithInset")
            w:SetSize(520, 310)
            w:SetPoint("CENTER")
            w:SetFrameStrata("DIALOG")
            w:SetToplevel(true)
            w:SetMovable(true)
            w:EnableMouse(true)
            w:SetClampedToScreen(true)
            w:RegisterForDrag("LeftButton")
            w:SetScript("OnDragStart", w.StartMoving)
            w:SetScript("OnDragStop", w.StopMovingOrSizing)
            if w.TitleText then
                w.TitleText:SetText(L.AUTOFILL_WIN_TITLE)
            end

            local statusText = w:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            statusText:SetPoint("TOPLEFT", 16, -32)
            statusText:SetPoint("TOPRIGHT", -16, -32)
            statusText:SetJustifyH("LEFT")
            w.statusText = statusText

            w.rows = {}
            for i = 1, 4 do
                local row = CreateFrame("Frame", nil, w, "InsetFrameTemplate")
                row:SetHeight(48)
                row:SetPoint("TOPLEFT", 14, -52 - (i - 1) * 52)
                row:SetPoint("TOPRIGHT", -14, -52 - (i - 1) * 52)

                local roleIcon = row:CreateTexture(nil, "ARTWORK")
                roleIcon:SetSize(24, 24)
                roleIcon:SetPoint("LEFT", 8, 0)
                row.roleIcon = roleIcon

                local classIcon = row:CreateTexture(nil, "ARTWORK")
                classIcon:SetSize(22, 22)
                classIcon:SetPoint("LEFT", roleIcon, "RIGHT", 6, 0)
                row.classIcon = classIcon

                local rejectBtn = UI.CreateWoWButton(row, L.BTN_DECLINE, 78, 22)
                rejectBtn:SetPoint("RIGHT", -8, 0)
                row.rejectBtn = rejectBtn

                local inviteBtn = UI.CreateWoWButton(row, L.BTN_INVITE, 82, 22)
                inviteBtn:SetPoint("RIGHT", rejectBtn, "LEFT", -6, 0)
                row.inviteBtn = inviteBtn

                local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                nameText:SetPoint("TOPLEFT", classIcon, "TOPRIGHT", 8, 2)
                nameText:SetPoint("RIGHT", inviteBtn, "LEFT", -8, 0)
                nameText:SetJustifyH("LEFT")
                nameText:SetWordWrap(false)
                row.nameText = nameText

                local infoText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                infoText:SetPoint("BOTTOMLEFT", classIcon, "BOTTOMRIGHT", 8, -2)
                infoText:SetPoint("RIGHT", inviteBtn, "LEFT", -8, 0)
                infoText:SetJustifyH("LEFT")
                infoText:SetWordWrap(false)
                row.infoText = infoText

                w.rows[i] = row
            end

            local emptyText = w:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            emptyText:SetPoint("CENTER", 0, -4)
            emptyText:Hide()
            w.emptyText = emptyText

            local statsText = w:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            statsText:SetPoint("BOTTOMLEFT", 16, 36)
            statsText:SetPoint("BOTTOMRIGHT", -16, 36)
            statsText:SetJustifyH("LEFT")
            w.statsText = statsText

            local inviteAllBtn = UI.CreateWoWButton(w, L.AUTOFILL_WIN_BTN_INVITE_ALL, 120, 22)
            inviteAllBtn:SetPoint("BOTTOMLEFT", 14, 10)
            inviteAllBtn:SetScript("OnClick", function()
                for _, item in ipairs(w.currentItems or {}) do
                    if not item.isInvited and item.entry then
                        if SLFG.InviteAutoFillSuggestion(item.entry, item.role, autoFillState.myRole) then
                            autoFillState.invited[item.entry.leaderKey] = {
                                entry = item.entry,
                                role = item.role,
                                tier = item.tier,
                                fallback = item.fallback,
                            }
                        end
                    end
                end
                RefreshAutoFillWindow()
            end)
            w.inviteAllBtn = inviteAllBtn

            local refreshBtn = UI.CreateWoWButton(w, L.AUTOFILL_WIN_BTN_REFRESH, 110, 22)
            refreshBtn:SetPoint("LEFT", inviteAllBtn, "RIGHT", 8, 0)
            refreshBtn:SetScript("OnClick", function()
                RefreshAutoFillWindow()
            end)

            local closeBtn = UI.CreateWoWButton(w, L.AUTOFILL_WIN_BTN_CLOSE, 96, 22)
            closeBtn:SetPoint("BOTTOMRIGHT", -14, 10)
            closeBtn:SetScript("OnClick", function() w:Hide() end)

            SLFG:On("AUTOFILL_ROSTER_CHANGED", RefreshAutoFillWindow)
            SLFG:On("SEARCH_RESULTS_UPDATED", RefreshAutoFillWindow)
            SLFG:On("AUTOFILL_SUGGESTION_FAILED", function(failedKey)
                if autoFillState.invited[failedKey] then
                    autoFillState.invited[failedKey] = nil
                    autoFillState.rejected[failedKey] = true
                    RefreshAutoFillWindow()
                end
            end)

            autoFillWin = w
            return w
        end

        local function OpenAutoFillWindow(myRole)
            autoFillState.myRole = myRole
            wipe(autoFillState.rejected)
            wipe(autoFillState.invited)
            local w = EnsureAutoFillWindow()
            w:Show()
            RefreshAutoFillWindow()
        end

        local autoFillBtn = UI.CreateWoWButton(bottomBar, L.BTN_AUTOFILL_GROUP, 155, 22)
        autoFillBtn:SetPoint("LEFT", 4, 0)
        autoFillBtn:SetScript("OnClick", function(self)
            if not HasActivitySelection() then
                if UIErrorsFrame and UIErrorsFrame.AddMessage then
                    UIErrorsFrame:AddMessage(L.SELECT_ACTIVITY_REQUIRED, 1, 0.82, 0)
                end
                return
            end
            if MenuUtil and MenuUtil.CreateContextMenu then
                MenuUtil.CreateContextMenu(self, function(_, root)
                    root:CreateTitle(L.AUTOFILL_CHOOSE_ROLE)
                    local roleChoices = {
                        { role = "TANK",    label = L.ROLE_TANK },
                        { role = "HEALER",  label = L.ROLE_HEALER },
                        { role = "DAMAGER", label = L.ROLE_DAMAGER },
                    }
                    for _, rc in ipairs(roleChoices) do
                        local atlas = UI.ROLE_MICRO_ATLAS[rc.role]
                        local prefix = (atlas and "|A:" .. atlas .. ":14:14|a ") or ""
                        root:CreateButton(prefix .. rc.label, function()
                            OpenAutoFillWindow(rc.role)
                        end)
                    end
                end)
            else
                OpenAutoFillWindow("DAMAGER")
            end
        end)
        autoFillBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L.BTN_AUTOFILL_GROUP, 1, 0.82, 0)
            GameTooltip:AddLine(L.BTN_AUTOFILL_GROUP_TIP, 1, 1, 1, true)
            GameTooltip:AddLine(L.BTN_AUTOFILL_GROUP_TIP_ROLES, 0.85, 0.92, 0.95, true)
            GameTooltip:AddLine(L.BTN_AUTOFILL_GROUP_TIP_CLASSES, 0.85, 0.92, 0.95, true)
            GameTooltip:AddLine(L.BTN_AUTOFILL_GROUP_TIP_DIST, 0.85, 0.92, 0.95, true)
            GameTooltip:AddLine(L.BTN_AUTOFILL_GROUP_TIP_NONOTE, 0.85, 0.92, 0.95, true)
            GameTooltip:AddLine(L.BTN_AUTOFILL_GROUP_TIP_RETRY, 0.85, 0.92, 0.95, true)
            GameTooltip:Show()
        end)
        autoFillBtn:SetScript("OnLeave", GameTooltip_Hide)
        panel.autoFillBtn = autoFillBtn

        local afLvlLbl = bottomBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        afLvlLbl:SetPoint("LEFT", autoFillBtn, "RIGHT", 8, 0)
        afLvlLbl:SetText(L.AUTOFILL_LEVEL_LABEL)

        local afMinLvl = UI.CreateEditBox(bottomBar, 38, 20, L.LEVEL_MIN_SHORT, true)
        afMinLvl:SetPoint("LEFT", afLvlLbl, "RIGHT", 6, 0)
        afMinLvl:SetMaxLetters(2)
        if (filters.autoFillMinLevel or 0) > 0 then
            afMinLvl:SetText(tostring(filters.autoFillMinLevel))
        end
        afMinLvl:SetScript("OnTextChanged", function(self)
            filters.autoFillMinLevel = tonumber(self:GetText()) or 0
            if self._placeholder then self._placeholder:SetShown(self:GetText() == "") end
        end)
        afMinLvl:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L.AUTOFILL_LEVEL_TIP_TITLE, 1, 0.82, 0)
            GameTooltip:AddLine(L.AUTOFILL_LEVEL_TIP, 0.9, 0.9, 0.9, true)
            GameTooltip:Show()
        end)
        afMinLvl:SetScript("OnLeave", GameTooltip_Hide)
        panel.autoFillMinLvl = afMinLvl

        local afDash = bottomBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        afDash:SetPoint("LEFT", afMinLvl, "RIGHT", 4, 0)
        afDash:SetText("-")

        local afMaxLvl = UI.CreateEditBox(bottomBar, 38, 20, L.LEVEL_MAX_SHORT, true)
        afMaxLvl:SetPoint("LEFT", afDash, "RIGHT", 6, 0)
        afMaxLvl:SetMaxLetters(2)
        if (filters.autoFillMaxLevel or 0) > 0 then
            afMaxLvl:SetText(tostring(filters.autoFillMaxLevel))
        end
        afMaxLvl:SetScript("OnTextChanged", function(self)
            filters.autoFillMaxLevel = tonumber(self:GetText()) or 0
            if self._placeholder then self._placeholder:SetShown(self:GetText() == "") end
        end)
        afMaxLvl:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L.AUTOFILL_LEVEL_TIP_TITLE, 1, 0.82, 0)
            GameTooltip:AddLine(L.AUTOFILL_LEVEL_TIP, 0.9, 0.9, 0.9, true)
            GameTooltip:Show()
        end)
        afMaxLvl:SetScript("OnLeave", GameTooltip_Hide)
        panel.autoFillMaxLvl = afMaxLvl
    end

    local countText = bottomBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    countText:SetPoint("RIGHT", -4, 0)

    local autoRefreshCB = UI.CreateCheckbox(bottomBar, L.AUTO_REFRESH, function(enabled)
        filters.autoRefresh = enabled
        if enabled then
            StartAutoRefresh()
            if HasActivitySelection() then
                SLFG.ExecuteSearch(mode, filters)
            end
        else
            StopAutoRefresh()
        end
    end)
    autoRefreshCB:SetPoint("RIGHT", countText, "LEFT", -220, 0)
    autoRefreshCB:SetChecked(filters.autoRefresh == true)

    function panel:UpdateListAnchor()
        local topAnchor = drawer:IsShown() and drawer or toolbar
        well:ClearAllPoints()
        well:SetPoint("TOPLEFT", topAnchor, "BOTTOMLEFT", 0, -4)
        well:SetPoint("BOTTOMRIGHT", bottomBar, "TOPRIGHT", 0, 4)
    end
    panel:UpdateListAnchor()

    -- 5. Pooled Visual Rows (54px)
    local rowPool = {}
    local ROW_H = 54
    local MEMBER_ICON_SIZE = mode == "GROUP" and 32 or 20
    local MEMBER_SLOT_SPACING = mode == "GROUP" and 42 or 23
    local MEMBER_TEXT_RIGHT_OFFSET = mode == "GROUP" and 450 or 334

    local function IsLargeGroup(entry)
        return (entry.maxMembers or 5) > 5 or (entry.numMembers or 1) > 5
    end

    local function FormatMemberDistance(meters, status)
        if status == "inside" then return "0m" end
        if type(meters) ~= "number" then return "" end

        local prefix = status == "approx" and "~" or ""
        if meters >= 1000 then
            return string.format("%s%.1fk", prefix, meters / 1000)
        end
        return string.format("%s%dm", prefix, math.floor(meters + 0.5))
    end

    local memberDistanceLabels = {}

    local function AddMemberDistancesToTooltip(tooltip, entry)
        for _, label in pairs(memberDistanceLabels) do
            label:Hide()
        end
        if mode ~= "GROUP" or not IsLargeGroup(entry) or not entry.members or #entry.members == 0 then
            return
        end

        local membersByName = {}
        for _, member in ipairs(entry.members) do
            local key = SLFG.CanonicalKey(member.name)
            if key then membersByName[key] = member end
        end
        if not next(membersByName) then return end

        local rowsToDecorate = {}

        local function Visit(frame, depth)
            if not frame or depth > 5 or not frame.GetRegions then return end
            local regions = { frame:GetRegions() }
            for _, region in ipairs(regions) do
                if region.GetObjectType and region:GetObjectType() == "FontString" then
                    local text = region:GetText()
                    if type(text) == "string" and SLFG.IsAccessible(text) then
                        text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
                        local member = membersByName[SLFG.CanonicalKey(text)]
                        local distanceText = member and FormatMemberDistance(member.distMeters, member.distStatus)
                        if distanceText and distanceText ~= "" then
                            local nameLeft = region:GetLeft()
                            local icon, iconLeft
                            local rightAnchor, rightAnchorLeft

                            local function CheckRegion(candidate)
                                if not candidate.GetObjectType or not candidate.IsShown or not candidate:IsShown() then
                                    return
                                end
                                local objType = candidate:GetObjectType()
                                local left = candidate:GetLeft()
                                if type(left) ~= "number" or not SLFG.IsAccessible(left)
                                    or type(nameLeft) ~= "number" or not SLFG.IsAccessible(nameLeft)
                                    or left <= nameLeft then
                                    return
                                end
                                if objType == "Texture" then
                                    local width = candidate:GetWidth()
                                    if type(width) == "number" and SLFG.IsAccessible(width)
                                        and width >= 8 and width <= 32 and (not iconLeft or left > iconLeft) then
                                        icon, iconLeft = candidate, left
                                    end
                                elseif objType == "FontString" and candidate ~= region
                                    and candidate ~= memberDistanceLabels[frame] then
                                    if not rightAnchorLeft or left < rightAnchorLeft then
                                        rightAnchor, rightAnchorLeft = candidate, left
                                    end
                                end
                            end

                            for _, candidate in ipairs(regions) do CheckRegion(candidate) end
                            if frame.GetChildren then
                                for _, child in ipairs({ frame:GetChildren() }) do
                                    if child.GetRegions then
                                        for _, candidate in ipairs({ child:GetRegions() }) do CheckRegion(candidate) end
                                    end
                                end
                            end

                            if icon then
                                rowsToDecorate[#rowsToDecorate + 1] = {
                                    frame = frame,
                                    nameRegion = region,
                                    icon = icon,
                                    rightAnchor = rightAnchor or icon,
                                    distanceText = distanceText,
                                    member = member,
                                }
                            end
                        end
                    end
                end
            end

            if frame.GetChildren then
                for _, child in ipairs({ frame:GetChildren() }) do Visit(child, depth + 1) end
            end
        end

        Visit(tooltip, 0)
        if #rowsToDecorate == 0 then return end

        local maxDistWidth = 0
        for _, item in ipairs(rowsToDecorate) do
            local label = memberDistanceLabels[item.frame]
            if not label then
                label = item.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                memberDistanceLabels[item.frame] = label
            end
            local red, green, blue = SLFG.DistanceColor(item.member.distMeters, item.member.distStatus)
            label:SetTextColor(red, green, blue)
            label:SetText(item.distanceText)
            label:SetWordWrap(false)
            local w = label:GetStringWidth() + 4
            if w > maxDistWidth then maxDistWidth = w end
            item.label = label
            item.textWidth = w
        end

        local tooltipRight = tooltip:GetRight()
        local hasRightRoom = false
        if type(tooltipRight) == "number" and SLFG.IsAccessible(tooltipRight) then
            local sampleIconRight = rowsToDecorate[1].icon:GetRight()
            if type(sampleIconRight) == "number" and SLFG.IsAccessible(sampleIconRight)
                and (tooltipRight - sampleIconRight - 8) >= maxDistWidth then
                hasRightRoom = true
            end
        end

        if not hasRightRoom then
            local minGap = 9999
            for _, item in ipairs(rowsToDecorate) do
                local nLeft = item.nameRegion:GetLeft()
                local aLeft = item.rightAnchor:GetLeft()
                if type(nLeft) == "number" and SLFG.IsAccessible(nLeft)
                    and type(aLeft) == "number" and SLFG.IsAccessible(aLeft) then
                    local gap = aLeft - (nLeft + item.nameRegion:GetStringWidth()) - 10
                    if gap < minGap then minGap = gap end
                end
            end
            local tipW = tooltip:GetWidth()
            if minGap < maxDistWidth and type(tipW) == "number" and SLFG.IsAccessible(tipW) then
                tooltip:SetWidth(tipW + (maxDistWidth - minGap + 10))
            end
        end

        tooltipRight = tooltip:GetRight()
        for _, item in ipairs(rowsToDecorate) do
            local label = item.label
            label:ClearAllPoints()
            local iconRight = item.icon:GetRight()
            local anchorLeft = item.rightAnchor:GetLeft()
            local nLeft = item.nameRegion:GetLeft()
            local nameRight = (type(nLeft) == "number" and SLFG.IsAccessible(nLeft))
                and (nLeft + item.nameRegion:GetStringWidth()) or nil

            if type(tooltipRight) == "number" and SLFG.IsAccessible(tooltipRight)
                and type(iconRight) == "number" and SLFG.IsAccessible(iconRight)
                and (tooltipRight - iconRight - 8) >= item.textWidth then
                label:SetPoint("LEFT", item.icon, "RIGHT", 6, 0)
                label:SetWidth(item.textWidth)
                label:SetJustifyH("LEFT")
                label:Show()
            elseif type(anchorLeft) == "number" and SLFG.IsAccessible(anchorLeft)
                and type(nameRight) == "number"
                and (anchorLeft - nameRight - 8) >= item.textWidth then
                label:SetPoint("RIGHT", item.rightAnchor, "LEFT", -6, 0)
                label:SetWidth(item.textWidth)
                label:SetJustifyH("RIGHT")
                label:Show()
            else
                label:Hide()
            end
        end
    end

    local function GetRow(i)
        if rowPool[i] then return rowPool[i] end
        local r = CreateFrame("Button", nil, scrollChild)
        r:SetHeight(ROW_H)
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (ROW_H + 2))
        r:SetPoint("TOPRIGHT", 0, -(i - 1) * (ROW_H + 2))

        local bg = r:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.04 or 0.02)
        r._bg = bg

        local hl = r:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 0.85, 0.3, 0.08)

        -- Left Emblem (34x34 Class Crest + Crown + Direct Badge)
        r.crest = r:CreateTexture(nil, "ARTWORK")
        r.crest:SetSize(32, 32)
        r.crest:SetPoint("LEFT", 8, 0)

        r.crown = r:CreateTexture(nil, "OVERLAY")
        r.crown:SetAtlas(UI.ATLAS.CROWN, false)
        r.crown:SetSize(14, 10)
        if mode == "GROUP" then
            r.crown:SetPoint("TOPLEFT", r, "TOPLEFT", 4, -3)
        else
            r.crown:SetPoint("TOPLEFT", r.crest, "TOPLEFT", -3, 3)
        end

        r.direct = r:CreateTexture(nil, "OVERLAY")
        r.direct:SetTexture(UI.TEX.DIRECT)
        r.direct:SetSize(15, 15)
        r.direct:SetPoint("BOTTOMRIGHT", r.crest, "BOTTOMRIGHT", 3, -3)

        -- Right Action Buttons
        r.btnMain = UI.CreateWoWButton(r, L.BTN_APPLY, 82, 24)
        r.btnMain:SetPoint("RIGHT", -34, 0)

        r.btnSub = UI.CreateIconActionButton(r, 26, 24, UI.ATLAS.CHAT, false, L.BTN_WHISPER)
        r.btnSub:SetPoint("RIGHT", -6, 0)
        UI.RegisterActionButton(r.btnMain)
        UI.RegisterActionButton(r.btnSub)

        -- Flag + GPS Distance Column
        r.flag = r:CreateTexture(nil, "ARTWORK")
        r.flag:SetSize(22, 15)

        r.langUnknown = CreateFrame("Button", nil, r)
        r.langUnknown:SetSize(14, 14)
        r.langUnknown:SetPoint("LEFT", r.flag, "RIGHT", 3, 0)
        r.langUnknown:Hide()

        local langUnknownCircle = r.langUnknown:CreateTexture(nil, "ARTWORK")
        langUnknownCircle:SetAllPoints()
        langUnknownCircle:SetTexture("Interface\\Buttons\\WHITE8X8")
        langUnknownCircle:SetVertexColor(1, 0.82, 0)
        local langUnknownMask = r.langUnknown:CreateMaskTexture()
        langUnknownMask:SetAllPoints(langUnknownCircle)
        langUnknownMask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        langUnknownCircle:AddMaskTexture(langUnknownMask)

        r.langUnknown.text = r.langUnknown:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        r.langUnknown.text:SetPoint("CENTER", 0, 0)
        r.langUnknown.text:SetText("!")
        r.langUnknown.text:SetTextColor(0, 0, 0)
        r.langUnknown.text:SetShadowOffset(0, 0)
        r.langUnknown:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L.LANG_UNCERTAIN_TITLE, 1, 0.82, 0)
            GameTooltip:AddLine(r.langTooltipSource or L.LANG_UNCERTAIN_UNKNOWN, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        r.langUnknown:SetScript("OnLeave", GameTooltip_Hide)

        r.pin = r:CreateTexture(nil, "ARTWORK")
        r.pin:SetTexture(UI.TEX.PIN)
        r.pin:SetSize(13, 13)
        r.pin:SetPoint("BOTTOMRIGHT", -186, 10)

        r.dist = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.dist:SetPoint("LEFT", r.pin, "RIGHT", 3, 0)
        r.flag:SetPoint("BOTTOMLEFT", r.pin, "TOPLEFT", 6, 3)

        -- Visual Slots (5 member icons OR 3 raid role counts)
        r.slots = {}
        for k = 1, 5 do
            local s = r:CreateTexture(nil, "ARTWORK")
            s:SetSize(MEMBER_ICON_SIZE, MEMBER_ICON_SIZE)
            s:SetPoint("RIGHT", r, "RIGHT", -212 - (5 - k) * MEMBER_SLOT_SPACING, mode == "GROUP" and 4 or 0)
            local roleMicro = r:CreateTexture(nil, "OVERLAY")
            roleMicro:SetSize(mode == "GROUP" and 16 or 10, mode == "GROUP" and 16 or 10)
            roleMicro:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", 2, -2)
            local distance = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            distance:SetPoint("TOP", s, "BOTTOM", 0, -1)
            distance:SetWidth(MEMBER_SLOT_SPACING)
            distance:SetJustifyH("CENTER")
            distance:SetWordWrap(false)
            distance:Hide()
            r.slots[k] = { icon = s, role = roleMicro, distance = distance }
        end

        r.memberDistanceLabel = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        r.memberDistanceLabel:SetPoint("RIGHT", r.slots[1].distance, "LEFT", -3, 0)
        r.memberDistanceLabel:SetWidth(58)
        r.memberDistanceLabel:SetJustifyH("RIGHT")
        r.memberDistanceLabel:SetText("Distance:")
        r.memberDistanceLabel:Hide()

        r.raidCounts = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.raidCounts:SetPoint("RIGHT", r, "RIGHT", -396, 0)
        r.raidRoleCounts = {}
        local roleOrder = { "TANK", "HEALER", "DAMAGER" }
        for i, role in ipairs(roleOrder) do
            local slot = CreateFrame("Frame", nil, r)
            slot:SetSize(46, 32)
            slot:SetPoint("RIGHT", r, "RIGHT", -214 - (3 - i) * 48, 0)
            slot.icon = slot:CreateTexture(nil, "ARTWORK")
            slot.icon:SetAtlas(UI.ROLE_LARGE_ATLAS[role], false)
            slot.icon:SetSize(MEMBER_ICON_SIZE, MEMBER_ICON_SIZE)
            slot.icon:SetPoint("LEFT", 0, 0)
            slot.count = slot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            slot.count:SetPoint("LEFT", slot.icon, "RIGHT", 1, 0)
            r.raidRoleCounts[role] = slot
        end

        -- Text Block (clamped left of slots)
        r.skull = r:CreateTexture(nil, "ARTWORK")
        r.skull:SetAtlas(UI.ATLAS.SKULL, false)
        r.skull:SetSize(14, 14)
        if mode == "GROUP" then
            r.skull:SetPoint("TOPLEFT", r, "TOPLEFT", 24, -6)
        else
            r.skull:SetPoint("TOPLEFT", r.crest, "TOPRIGHT", 10, -6)
        end

        r.title = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        r.title:SetJustifyH("LEFT")
        r.title:SetWordWrap(false)
        if mode == "GROUP" then
            r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 24, -6)
        else
            r.title:SetPoint("TOPLEFT", r.crest, "TOPRIGHT", 10, -6)
        end
        r.title:SetPoint("RIGHT", r, "RIGHT", -MEMBER_TEXT_RIGHT_OFFSET, 0)

        r.noteIcon = r:CreateTexture(nil, "ARTWORK")
        r.noteIcon:SetTexture(UI.TEX.NOTE)
        r.noteIcon:SetSize(12, 11)
        if mode == "GROUP" then
            r.noteIcon:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -25)
        else
            r.noteIcon:SetPoint("TOPLEFT", r.crest, "TOPRIGHT", 10, -24)
        end

        r.note = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        r.note:SetJustifyH("LEFT")
        if mode == "GROUP" then
            r.note:SetJustifyV("TOP")
            r.note:SetWordWrap(true)
            r.note:SetMaxLines(2)
            r.note:SetHeight(24)
            r.note:SetPoint("TOPLEFT", r.noteIcon, "TOPRIGHT", 4, -1)
            r.note:SetPoint("RIGHT", r, "RIGHT", -(MEMBER_TEXT_RIGHT_OFFSET + 50), 0)
        else
            r.note:SetWordWrap(false)
            r.note:SetPoint("TOPLEFT", r.noteIcon, "TOPRIGHT", 4, -1)
            r.note:SetPoint("RIGHT", r, "RIGHT", -MEMBER_TEXT_RIGHT_OFFSET, 0)
        end

        -- Hover Tooltip (native Blizzard listing tooltip when available)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        r:SetScript("OnClick", function(self, button)
            if button == "RightButton" and self._entry then
                UI.ShowEntryContextMenu(self, self._entry, mode)
            end
        end)
        r:SetScript("OnEnter", function(self)
            local e = self._entry
            if not e then return end
            local showMemberDistances = mode == "GROUP" and IsLargeGroup(e)
            if e.resultID and LFGBrowseSearchEntryTooltip and LFGBrowseSearchEntryTooltip_UpdateAndShow then
                local info = C_LFGList.GetSearchResultInfo(e.resultID)
                if info and SLFG.IsAccessible(info.comment) then
                    local ok = pcall(LFGBrowseSearchEntryTooltip_UpdateAndShow, LFGBrowseSearchEntryTooltip, e.resultID)
                    if ok then
                        LFGBrowseSearchEntryTooltip:ClearAllPoints()
                        LFGBrowseSearchEntryTooltip:SetPoint("TOPLEFT", self, "TOPRIGHT", 8, 38)
                        AddMemberDistancesToTooltip(LFGBrowseSearchEntryTooltip, e)
                        if showMemberDistances then
                            LFGBrowseSearchEntryTooltip:Show()
                        end
                        return
                    end
                end
            end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local cr, cg, cb = SLFG.ClassColor(e.classFile)
            GameTooltip:AddLine(e.leaderName or "?", cr, cg, cb)
            if e.activityName and e.activityName ~= "" then
                local activityID = e.activityIDs and e.activityIDs[1]
                GameTooltip:AddLine(SLFG.GetActivityIconMarkup(activityID) .. e.activityName, 1, 0.82, 0, true)
            end
            if e.note and e.note ~= "" then
                GameTooltip:AddLine(e.note, 0.9, 0.9, 0.9, true)
            end
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine(L.BADGE_ADDON .. ":", e.isAddonUser and L.BADGE_ADDON_TIP or L.BADGE_BLIZZ, 0.6, 0.6, 0.6, e.isAddonUser and 0 or 0.7, e.isAddonUser and 0.85 or 0.7, e.isAddonUser and 0.65 or 0.7)
            local distStr = SLFG.FormatDistance(e.distMeters, e.distStatus)
            local distTip = (e.distStatus == "exact") and string.format(L.DIST_EXACT_TIP, e.activityName or "")
                or (e.distStatus == "approx" and string.format(L.DIST_APPROX_TIP, e.activityName or "") or distStr)
            GameTooltip:AddDoubleLine(distStr, distTip, 0.9, 0.9, 0.9, 0.6, 0.6, 0.6)
            if e.bossesDefeated and #e.bossesDefeated > 0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(L.BOSSES_DEFEATED .. " " .. table.concat(e.bossesDefeated, ", "), 1, 0.35, 0.35, true)
            end
            AddMemberDistancesToTooltip(GameTooltip, e)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function()
            if LFGBrowseSearchEntryTooltip then LFGBrowseSearchEntryTooltip:Hide() end
            GameTooltip:Hide()
        end)

        rowPool[i] = r
        return r
    end

    local POOL_SIZE = 18
    local ROW_STEP = ROW_H + 2
    local currentResults = {}

    local function PopulateRow(r, e, idx)
        r._entry = e
        if r._bg then
            r._bg:SetColorTexture(1, 1, 1, (idx % 2 == 0) and 0.04 or 0.02)
        end

        local atlas = UI.ClassAtlas(e.classFile)
        if atlas then r.crest:SetAtlas(atlas, false) end
        r.crown:SetShown(mode == "GROUP")
        r.crest:SetShown(mode ~= "GROUP")
        r.direct:SetShown(mode ~= "GROUP" and e.isAddonUser == true)

        local hasBosses = (e.bossesDefeated and #e.bossesDefeated > 0)
        r.skull:SetShown(hasBosses)
        r.title:ClearAllPoints()
        if hasBosses then
            r.title:SetPoint("TOPLEFT", r.skull, "TOPRIGHT", 4, 0)
        elseif mode == "GROUP" then
            r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 24, -6)
        else
            r.title:SetPoint("TOPLEFT", r.crest, "TOPRIGHT", 10, -6)
        end
        r.title:SetPoint("RIGHT", r, "RIGHT", -MEMBER_TEXT_RIGHT_OFFSET, 0)

        local cr, cg, cb = SLFG.ClassColor(e.classFile)
        local hex = string.format("%02x%02x%02x", cr * 255, cg * 255, cb * 255)
        local specStr = (e.spec and e.spec ~= "") and (" - " .. e.spec) or ""
        local activityID = e.activityIDs and e.activityIDs[1]
        local lvlStr = e.level and tostring(e.level) or "?"
        r.title:SetText(SLFG.GetActivityIconMarkup(activityID)
            .. string.format("|cffffd100%s|r  |cff%s%s|r |cffaaaaaa(%s%s)|r",
                e.activityName or "", hex, e.leaderName or "?", lvlStr, specStr))

        local subText = (e.note and e.note ~= "") and e.note or (e.areaName or "")
        r.noteIcon:SetShown(subText ~= "")
        if mode == "GROUP" then
            r.noteIcon:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -25)
        else
            r.noteIcon:SetPoint("TOPLEFT", r.crest, "TOPRIGHT", 10, -24)
        end
        r.note:SetText(subText)

        if e.lang then
            r.flag:SetTexture(UI.FlagTexture(e.lang))
            r.flag:Show()
        else
            r.flag:Hide()
        end

        if not e.lang or e.langUncertain then
            r.langUnknown:Show()
            r.langTooltipSource = e.langSource
                and string.format(L.LANG_UNCERTAIN_EXTERNAL, e.langSource)
                or L.LANG_UNCERTAIN_UNKNOWN
        else
            r.langUnknown:Hide()
        end

        local dr, dg, db = SLFG.DistanceColor(e.distMeters, e.distStatus)
        r.dist:SetTextColor(dr, dg, db)
        r.dist:SetText(SLFG.FormatDistance(e.distMeters, e.distStatus))
        r.pin:SetShown(mode ~= "GROUP")
        r.dist:SetShown(mode ~= "GROUP")

        -- Visual Composition Slots
        for k = 1, 5 do
            r.slots[k].icon:Hide()
            r.slots[k].role:Hide()
            r.slots[k].distance:Hide()
        end
        r.memberDistanceLabel:Hide()
        r.raidCounts:Hide()
        for _, slot in pairs(r.raidRoleCounts) do slot:Hide() end

        if mode == "GROUP" then
            if not IsLargeGroup(e) then
                local mems = e.members or {}
                local hasMemberDistance = false
                for k = 1, 5 do
                    local sl = r.slots[k]
                    local m = mems[k]
                    if m then
                        local ca = UI.ClassAtlas(m.classFile)
                        if ca then sl.icon:SetAtlas(ca, false) end
                        sl.icon:Show()
                        local ra = UI.ROLE_MICRO_ATLAS[m.role]
                        if ra then
                            sl.role:SetAtlas(ra, false)
                            sl.role:Show()
                        end
                        local mdr, mdg, mdb = SLFG.DistanceColor(m.distMeters, m.distStatus)
                        sl.distance:SetTextColor(mdr, mdg, mdb)
                        local memberDistance = FormatMemberDistance(m.distMeters, m.distStatus)
                        sl.distance:SetText(memberDistance)
                        sl.distance:SetShown(memberDistance ~= "")
                        if memberDistance ~= "" then hasMemberDistance = true end
                    else
                        sl.icon:SetAtlas(UI.ATLAS.EMPTY_SLOT, false)
                        sl.icon:Show()
                    end
                end
                r.memberDistanceLabel:SetShown(hasMemberDistance)
            else
                local mc = e.memberCounts or {}
                r.raidCounts:SetText(string.format("%d/%d", e.numMembers or 1, math.max(e.maxMembers or 10, e.numMembers or 1)))
                r.raidCounts:Show()
                for role, slot in pairs(r.raidRoleCounts) do
                    slot.count:SetText(tostring(tonumber(mc[role]) or 0))
                    slot:Show()
                end
            end

            local myApp = SLFG.myApplications[e.leaderKey]
            if e.isAddonUser then
                r.btnMain:SetText(myApp and L.BTN_APPLIED or L.BTN_APPLY)
                r.btnMain:ClearAllPoints()
                r.btnMain:SetPoint("RIGHT", -34, 0)
                r.btnMain:SetScript("OnClick", function()
                    if myApp then
                        SLFG.WithdrawApplication(e.leaderKey)
                    else
                        local note = applyNoteBox and applyNoteBox:GetText() or ""
                        SLFG.ApplyToGroup(e, cdb.myRoles, e.activityIDs and e.activityIDs[1], note)
                    end
                end)
                r.btnMain:Show()
                r.btnSub:Show()
                r.btnSub.Icon:SetAtlas(UI.ATLAS.CHAT, false)
                r.btnSub.Check:SetShown(SLFG.whisperedLeaders[e.leaderKey] == true)
                r.btnSub:SetScript("OnClick", function()
                    SLFG.WhisperLeader(e, cdb.myRoles, e.activityIDs and e.activityIDs[1])
                end)
            else
                r.btnMain:SetText(L.BTN_WHISPER)
                r.btnMain:ClearAllPoints()
                r.btnMain:SetPoint("RIGHT", -10, 0)
                r.btnMain:SetScript("OnClick", function()
                    SLFG.WhisperLeader(e, cdb.myRoles, e.activityIDs and e.activityIDs[1])
                end)
                r.btnMain:Show()
                r.btnSub:Hide()
            end
        else
            local roleList = {}
            if e.roles and e.roles.TANK then roleList[#roleList + 1] = "TANK" end
            if e.roles and e.roles.HEALER then roleList[#roleList + 1] = "HEALER" end
            if e.roles and e.roles.DAMAGER then roleList[#roleList + 1] = "DAMAGER" end
            for idxR, rName in ipairs(roleList) do
                if r.slots[idxR] then
                    r.slots[idxR].icon:SetAtlas(UI.ROLE_LARGE_ATLAS[rName], false)
                    r.slots[idxR].icon:Show()
                end
            end

            r.btnMain:SetText(L.BTN_INVITE)
            r.btnMain:SetScript("OnClick", function()
                SLFG.InvitePlayer(e.whisperTarget or e.leaderName, e.leaderKey)
            end)
            r.btnMain:Show()
            r.btnSub:Show()
            if e.isAddonUser then
                r.btnSub.Icon:SetTexture(UI.TEX.DIRECT)
            else
                r.btnSub.Icon:SetAtlas(UI.ATLAS.CHAT, false)
            end
            r.btnSub.Check:SetShown(e.offered == true)
            r.btnSub:SetScript("OnClick", function()
                if e.isAddonUser then
                    SLFG.PingSoloPlayer(e, e.activityIDs and e.activityIDs[1], "")
                else
                    SLFG.WhisperLeader(e, cdb.myRoles, e.activityIDs and e.activityIDs[1])
                end
            end)
        end
    end

    local function RenderVisibleRows()
        if not panel:IsVisible() or #currentResults == 0 then
            for _, row in ipairs(rowPool) do row:Hide() end
            return
        end
        local scroll = sf:GetVerticalScroll() or 0
        local viewH = sf:GetHeight() or 400
        local firstIdx = math.max(1, math.floor(scroll / ROW_STEP) + 1)
        local lastIdx = math.min(#currentResults, math.ceil((scroll + viewH) / ROW_STEP) + 1)
        if (lastIdx - firstIdx + 1) > POOL_SIZE then
            lastIdx = firstIdx + POOL_SIZE - 1
        end

        local used = {}
        for idx = firstIdx, lastIdx do
            local slot = ((idx - 1) % POOL_SIZE) + 1
            used[slot] = true
            local r = GetRow(slot)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -(idx - 1) * ROW_STEP)
            r:SetPoint("TOPRIGHT", 0, -(idx - 1) * ROW_STEP)
            PopulateRow(r, currentResults[idx], idx)
            r:Show()
        end
        for slot = 1, #rowPool do
            if not used[slot] then rowPool[slot]:Hide() end
        end
    end

    sf:HookScript("OnVerticalScroll", RenderVisibleRows)
    sf:HookScript("OnSizeChanged", RenderVisibleRows)

    local function RefreshRows()
        if not panel:IsVisible() then return end
        if SLFG.searchState.lastSearchMode ~= mode then
            SLFG.searchState.lastSearchMode = mode
            SLFG.RebuildFilteredResults()
            return
        end

        local function HideRows()
            currentResults = {}
            for _, row in ipairs(rowPool) do row:Hide() end
        end

        if SLFG.searchState.searching then
            countText:SetText(string.format(L.RESULTS_COUNT, 0))
            emptyText:Hide()
            HideRows()
            StartLoadingAnimation()
            return
        end

        StopLoadingAnimation()
        if not HasActivitySelection() then
            countText:SetText(string.format(L.RESULTS_COUNT, 0))
            HideRows()
            emptyText:SetText(L.SELECT_ACTIVITY_HINT)
            emptyText:Show()
            return
        end

        local results = SLFG.searchState.results or {}
        local countStr = string.format(L.RESULTS_COUNT, #results)
        if mode == "PLAYER" and filters.recommendedOnly and SLFG.searchState.recommendedTier then
            local tierLabels = {
                [1] = L.REC_TIER_ZONE,
                [2] = L.REC_TIER_NEARBY,
                [3] = L.REC_TIER_REGION,
                [4] = L.REC_TIER_CONTINENT,
                [5] = L.REC_TIER_ANY,
            }
            local tierLabel = tierLabels[SLFG.searchState.recommendedTier]
            if tierLabel then
                countStr = countStr .. "  |cff00d1b2(" .. tierLabel .. ")|r"
            end
        end
        countText:SetText(countStr)
        if #results == 0 then
            HideRows()
            if SLFG.searchState.lockdown then
                emptyText:SetText(L.LOCKDOWN_NOTICE)
            else
                emptyText:SetText(L.NO_RESULTS)
            end
            emptyText:Show()
            return
        end

        emptyText:Hide()
        currentResults = results
        scrollChild:SetHeight(math.max(1, #results * ROW_STEP))
        scrollChild:SetWidth(math.max(450, well:GetWidth() - 34))
        RenderVisibleRows()
    end

    function panel:OnResize()
        scrollChild:SetWidth(math.max(450, well:GetWidth() - 34))
    end

    function panel:OnShowTab()
        SLFG.searchState.lastSearchMode = mode
        if HasActivitySelection() then
            SLFG.RebuildFilteredResults()
        end
        RefreshRows()
        if filters.autoRefresh then
            StartAutoRefresh()
            if HasActivitySelection() then
                SLFG.ExecuteSearch(mode, filters)
            end
        end
    end

    panel:HookScript("OnHide", StopAutoRefresh)
    panel:HookScript("OnHide", StopLoadingAnimation)

    SLFG:On("DUNGEON_LEVELS_SETTING_CHANGED", function()
        local selectedActivity = filters.activityIDs and filters.activityIDs[1]
        local selectedInfo = selectedActivity and SLFG.ACTIVITIES[selectedActivity]
        if selectedInfo and not IsActivityVisible(selectedActivity, selectedInfo) then
            filters.activityIDs = {}
        end
        UpdateActText()
        SLFG.RebuildFilteredResults()
    end)

    SLFG:On("SEARCH_RESULTS_UPDATED", RefreshRows)
    SLFG:On("SEARCH_RESULTS_LOADING", RefreshRows)
    return panel
end
