local addonName, SLFG = ...
local L = SLFG.L
local UI = SLFG.UI

function SLFG.BuildListingTab(parent)
    local panel = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    local cdb = SLFG.GetCharDB()
    local db = SLFG.GetDB()
    local listing = cdb.ownListing
    if not SLFG.IsPlaystyle(listing.generalPlaystyle) then
        listing.generalPlaystyle = nil
    end

    local modeGroupBtn = UI.CreateWoWButton(panel, L.MODE_GROUP, 330, 28)
    modeGroupBtn:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -14)

    local modeSoloBtn = UI.CreateWoWButton(panel, L.MODE_SOLO, 330, 28)
    modeSoloBtn:SetPoint("LEFT", modeGroupBtn, "RIGHT", 8, 0)

    local function SyncMode()
        modeGroupBtn:SetEnabled(true)
        modeSoloBtn:SetEnabled(true)
        local groupSelected = listing.mode == "GROUP"
        local soloSelected = listing.mode == "SOLO"
        local groupText = modeGroupBtn:GetFontString()
        local soloText = modeSoloBtn:GetFontString()
        if groupText then
            if groupSelected then
                groupText:SetTextColor(1, 0.82, 0)
            else
                groupText:SetTextColor(0.75, 0.75, 0.75)
            end
        end
        if soloText then
            if soloSelected then
                soloText:SetTextColor(1, 0.82, 0)
            else
                soloText:SetTextColor(0.75, 0.75, 0.75)
            end
        end
        if panel.rolesLabel then
            panel.rolesLabel:SetText(groupSelected and L.ROLES_NEEDED or L.ROLES_OFFERED)
        end
    end
    modeGroupBtn:SetScript("OnClick", function() listing.mode = "GROUP"; SyncMode() end)
    modeSoloBtn:SetScript("OnClick", function() listing.mode = "SOLO"; SyncMode() end)
    SyncMode()

    local allActivities = {}
    for id, act in pairs(SLFG.ACTIVITIES) do
        if act.cat == 2 then
            allActivities[#allActivities + 1] = { id = id, act = act, name = SLFG.GetActivityDisplayName(id) }
        end
    end
    table.sort(allActivities, function(a, b)
        if a.act.min ~= b.act.min then return a.act.min < b.act.min end
        return a.name < b.name
    end)

    local sortedActivities = {}
    local eligibleActivities = {}
    local function IsActivityAllowed(activity)
        if db.showAllDungeonLevels then return true end
        local playerLevel = type(UnitLevel) == "function" and UnitLevel("player") or nil
        if type(playerLevel) ~= "number" or playerLevel <= 0 then return true end
        return playerLevel >= activity.min and playerLevel <= activity.max
    end
    local function RefreshAvailableActivities()
        wipe(sortedActivities)
        wipe(eligibleActivities)
        for _, item in ipairs(allActivities) do
            if IsActivityAllowed(item.act) then
                item.label = SLFG.GetActivityIconMarkup(item.id)
                    .. string.format("%s (%d-%d)", item.name, item.act.min, item.act.max)
                sortedActivities[#sortedActivities + 1] = item
                eligibleActivities[item.id] = true
            end
        end
        local selected = {}
        for _, id in ipairs(listing.activityIDs or {}) do
            if eligibleActivities[id] then selected[#selected + 1] = id end
        end
        listing.activityIDs = selected
    end
    RefreshAvailableActivities()

    local playstyleBtn
    playstyleBtn = UI.CreateWoWDropdown(panel, 668, L.PLAYSTYLE_SELECT, function(_, root)
        for _, playstyle in ipairs(SLFG.PLAYSTYLES) do
            root:CreateRadio(SLFG.GetPlaystyleName(playstyle.value), function()
                return listing.generalPlaystyle == playstyle.value
            end, function()
                listing.generalPlaystyle = playstyle.value
                playstyleBtn:OverrideText(SLFG.GetPlaystyleName(playstyle.value))
                if panel.publishButton then
                    panel.publishButton:SetEnabled(true)
                end
            end)
        end
    end)
    playstyleBtn:SetPoint("TOPLEFT", modeGroupBtn, "BOTTOMLEFT", 0, -10)
    if listing.generalPlaystyle then
        playstyleBtn:OverrideText(SLFG.GetPlaystyleName(listing.generalPlaystyle))
    end

    local actBtn
    actBtn = UI.CreateWoWDropdown(panel, 668, L.ALL_ACTIVITIES, function(_, root)
        root:CreateButton(L.ALL_ACTIVITIES, function()
            listing.activityIDs = {}
            panel:RefreshActivityRows()
            actBtn:OverrideText(L.ALL_ACTIVITIES)
        end)

        for _, item in ipairs(sortedActivities) do
            root:CreateCheckbox(item.label, function()
                for _, sel in ipairs(listing.activityIDs or {}) do
                    if sel == item.id then return true end
                end
                return false
            end, function()
                listing.activityIDs = listing.activityIDs or {}
                local idx
                for i, v in ipairs(listing.activityIDs) do
                    if v == item.id then idx = i; break end
                end
                if idx then table.remove(listing.activityIDs, idx) else listing.activityIDs[#listing.activityIDs + 1] = item.id end
                panel:RefreshActivityRows()
                local n = #(listing.activityIDs or {})
                local label = n == 0 and L.ALL_ACTIVITIES or string.format(L.ACTIVITIES_SELECTED, n)
                if n > 0 then label = SLFG.GetActivityIconMarkup(listing.activityIDs[1]) .. label end
                actBtn:OverrideText(label)
            end)
        end
    end)
    actBtn:SetPoint("TOPLEFT", playstyleBtn, "BOTTOMLEFT", 0, -8)

    local function UpdateActText()
        local n = #(listing.activityIDs or {})
        local label = n == 0 and L.ALL_ACTIVITIES or string.format(L.ACTIVITIES_SELECTED, n)
        if n > 0 then label = SLFG.GetActivityIconMarkup(listing.activityIDs[1]) .. label end
        actBtn:OverrideText(label)
    end

    local rolesLbl = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    rolesLbl:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 14, 88)
    rolesLbl:SetText(listing.mode == "GROUP" and L.ROLES_NEEDED or L.ROLES_OFFERED)
    panel.rolesLabel = rolesLbl

    local listWell = CreateFrame("Frame", nil, panel, "InsetFrameTemplate")
    listWell:SetPoint("TOPLEFT", actBtn, "BOTTOMLEFT", 0, -8)
    listWell:SetPoint("RIGHT", panel, "RIGHT", -14, 0)
    listWell:SetPoint("BOTTOMLEFT", rolesLbl, "TOPLEFT", 0, 8)

    local sf = UI.CreateScrollFrame(listWell)
    sf:SetPoint("TOPLEFT", 6, -6)
    sf:SetPoint("BOTTOMRIGHT", -26, 6)

    local child = CreateFrame("Frame", nil, sf)
    child:SetSize(math.max(1, sf:GetWidth()), 1)
    sf:SetScrollChild(child)
    sf:HookScript("OnSizeChanged", function()
        child:SetWidth(math.max(1, sf:GetWidth()))
    end)

    local activityRows = {}
    local allCB = CreateFrame("CheckButton", nil, child, "UICheckButtonTemplate")
    allCB:SetPoint("TOPLEFT", 8, -6)
    allCB:SetSize(24, 24)
    allCB.Text:SetText(L.ALL_ACTIVITIES)
    allCB:SetScript("OnClick", function(self)
        listing.activityIDs = {}
        if self:GetChecked() then
            for _, item in ipairs(sortedActivities) do
                listing.activityIDs[#listing.activityIDs + 1] = item.id
            end
        end
        panel:RefreshActivityRows()
        UpdateActText()
    end)

    for i, item in ipairs(allActivities) do
        local row = CreateFrame("CheckButton", nil, child, "UICheckButtonTemplate")
        row:SetPoint("TOPLEFT", 8, -30 - (i - 1) * 25)
        row:SetSize(24, 24)
        row.Text:SetText(SLFG.GetActivityIconMarkup(item.id)
            .. string.format("%s  |cff00d1b2(%d-%d)|r", item.name, item.act.min, item.act.max))
        row:SetScript("OnClick", function(self)
            listing.activityIDs = listing.activityIDs or {}
            local found
            for j, id in ipairs(listing.activityIDs) do
                if id == item.id then found = j; break end
            end
            if found then table.remove(listing.activityIDs, found) else listing.activityIDs[#listing.activityIDs + 1] = item.id end
            panel:RefreshActivityRows()
            UpdateActText()
        end)
        activityRows[item.id] = row
    end

    function panel:RefreshActivityRows()
        local n = #(listing.activityIDs or {})
        allCB:SetChecked(n > 0 and n >= #sortedActivities)
        local visibleIndex = 0
        for _, item in ipairs(allActivities) do
            local id = item.id
            local row = activityRows[id]
            row:SetShown(eligibleActivities[id] == true)
            if eligibleActivities[id] then
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", 8, -30 - visibleIndex * 25)
                visibleIndex = visibleIndex + 1
            end
            local checked = false
            for _, sel in ipairs(listing.activityIDs or {}) do
                if sel == id then checked = true; break end
            end
            row:SetChecked(checked)
        end
        child:SetHeight(30 + visibleIndex * 25)
    end

    panel:RefreshActivityRows()
    UpdateActText()

    SLFG:On("DUNGEON_LEVELS_SETTING_CHANGED", function()
        RefreshAvailableActivities()
        panel:RefreshActivityRows()
        UpdateActText()
    end)
    panel:HookScript("OnShow", function()
        RefreshAvailableActivities()
        panel:RefreshActivityRows()
        UpdateActText()
    end)

    local rT = UI.CreateRoleIconToggle(panel, "TANK", 34, function(v) listing.roles.TANK = v end, L.ROLE_TANK)
    rT:SetPoint("TOPLEFT", rolesLbl, "BOTTOMLEFT", 0, -6)
    rT:SetChecked(listing.roles.TANK)

    local rH = UI.CreateRoleIconToggle(panel, "HEALER", 34, function(v) listing.roles.HEALER = v end, L.ROLE_HEALER)
    rH:SetPoint("LEFT", rT, "RIGHT", 10, 0)
    rH:SetChecked(listing.roles.HEALER)

    local rD = UI.CreateRoleIconToggle(panel, "DAMAGER", 34, function(v) listing.roles.DAMAGER = v end, L.ROLE_DAMAGER)
    rD:SetPoint("LEFT", rH, "RIGHT", 10, 0)
    rD:SetChecked(listing.roles.DAMAGER)

    local noteLbl = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    noteLbl:SetPoint("LEFT", rD, "RIGHT", 24, 0)
    noteLbl:SetText(L.NOTE_LABEL)

    local noteBox = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    noteBox:SetPoint("LEFT", noteLbl, "RIGHT", 8, 0)
    noteBox:SetPoint("RIGHT", panel, "RIGHT", -14, 0)
    noteBox:SetHeight(34)
    noteBox:SetAutoFocus(false)
    noteBox:SetMaxLetters(120)
    noteBox:SetText(listing.note or "")
    noteBox:SetScript("OnTextChanged", function(self)
        listing.note = self:GetText() or ""
    end)
    noteBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local backBtn = UI.CreateWoWButton(panel, (L.BTN_BACK or "Zurück"), 120, 26)
    backBtn:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 14, 10)
    backBtn:SetScript("OnClick", function() SLFG.SelectTab(1) end)

    local blizzListBtn = UI.CreateWoWButton(panel, L.BTN_OPEN_BLIZZ_LISTING, 180, 26)
    blizzListBtn:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -14, 10)
    blizzListBtn:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        if not LFGVanilla_ToggleFrame and GroupFinderVanillaStyle_LoadUI then
            GroupFinderVanillaStyle_LoadUI()
        end
        if LFGVanilla_ToggleFrame then LFGVanilla_ToggleFrame(1) end
    end)

    local pubBtn = UI.CreateWoWButton(panel, L.BTN_PUBLISH_ADDON, 220, 26)
    pubBtn:SetPoint("RIGHT", blizzListBtn, "LEFT", -8, 0)
    pubBtn:SetEnabled(SLFG.IsPlaystyle(listing.generalPlaystyle))
    panel.publishButton = pubBtn
    pubBtn:SetScript("OnClick", function()
        if not listing.generalPlaystyle then
            UIErrorsFrame:AddMessage(L.PLAYSTYLE_REQUIRED, 1, 0.1, 0.1)
            return
        end
        SLFG.PublishOwnListing(listing.mode, listing.categoryID or 2, listing.activityIDs,
            listing.roles, noteBox:GetText(), listing.generalPlaystyle)
    end)

    local stopBtn = UI.CreateWoWButton(panel, L.BTN_STOP_LISTING, 120, 26)
    stopBtn:SetPoint("RIGHT", pubBtn, "LEFT", -8, 0)
    stopBtn:SetScript("OnClick", function() SLFG.StopOwnListing() end)

    return panel
end

function SLFG.BuildSettingsPanel(parent)
    local panel = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    local db = SLFG.GetDB()

    local hdr = UI.CreateSectionHeader(panel, L.SETTINGS_TITLE)
    hdr:SetPoint("TOPLEFT", 14, -12)
    hdr:SetPoint("TOPRIGHT", -14, -12)

    local langFlag = panel:CreateTexture(nil, "ARTWORK")
    langFlag:SetSize(22, 15)
    langFlag:SetPoint("TOPLEFT", hdr, "BOTTOMLEFT", 0, -14)
    langFlag:SetTexture(UI.FlagTexture(SLFG.GetPrimaryLangTag()))

    local langLbl = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    langLbl:SetPoint("LEFT", langFlag, "RIGHT", 8, 0)
    langLbl:SetText(L.SET_PRIMARY_LANG .. " [" .. SLFG.GetPrimaryLangTag() .. "] (" .. SLFG.GetClientLocale() .. ")")

    local metersCB = UI.CreateCheckbox(panel, L.SET_TRUE_METERS, function(v) db.useTrueMeters = v end)
    metersCB:SetPoint("TOPLEFT", langFlag, "BOTTOMLEFT", -2, -16)
    metersCB:SetChecked(db.useTrueMeters ~= false)

    local allDungeonLevelsCB = UI.CreateCheckbox(panel, L.SET_ALL_DUNGEON_LEVELS, function(v)
        db.showAllDungeonLevels = v
        SLFG:Fire("DUNGEON_LEVELS_SETTING_CHANGED")
    end)
    allDungeonLevelsCB:SetPoint("TOPLEFT", metersCB, "BOTTOMLEFT", 0, -8)
    allDungeonLevelsCB:SetChecked(db.showAllDungeonLevels == true)

    local toastCB = UI.CreateCheckbox(panel, L.SET_SHOW_TOAST, function(v) db.showToast = v end)
    toastCB:SetPoint("TOPLEFT", allDungeonLevelsCB, "BOTTOMLEFT", 0, -8)
    toastCB:SetChecked(db.showToast ~= false)

    local soundCB = UI.CreateCheckbox(panel, L.SET_PLAY_SOUND, function(v) db.playSound = v end)
    soundCB:SetPoint("TOPLEFT", toastCB, "BOTTOMLEFT", 0, -8)
    soundCB:SetChecked(db.playSound ~= false)

    local minimapCB = UI.CreateCheckbox(panel, L.SET_SHOW_MINIMAP, function(v)
        db.minimap.hide = not v
        SLFG:Fire("MINIMAP_SETTING_CHANGED")
    end)
    minimapCB:SetPoint("TOPLEFT", soundCB, "BOTTOMLEFT", 0, -8)
    minimapCB:SetChecked(not db.minimap.hide)

    local catcherLbl = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    catcherLbl:SetPoint("TOPLEFT", minimapCB, "BOTTOMLEFT", 2, -16)
    catcherLbl:SetText(L.SET_WHISPER_CATCHER)

    local catcherOpts = {
        { value = "off",      label = L.CATCHER_OFF },
        { value = "collect",  label = L.CATCHER_COLLECT },
        { value = "suppress", label = L.CATCHER_SUPPRESS },
    }
    local catcherBtn = UI.CreateWoWDropdown(panel, 280, L.CATCHER_COLLECT, function(_, root)
        for _, opt in ipairs(catcherOpts) do
            root:CreateRadio(opt.label, function() return db.whisperCatcher == opt.value end, function()
                db.whisperCatcher = opt.value
                panel.catcherBtn:OverrideText(opt.label)
            end)
        end
    end)
    catcherBtn:SetPoint("TOPLEFT", catcherLbl, "BOTTOMLEFT", 0, -6)
    for _, opt in ipairs(catcherOpts) do
        if opt.value == db.whisperCatcher then
            catcherBtn:OverrideText(opt.label)
            break
        end
    end
    panel.catcherBtn = catcherBtn

    local tplLbl = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tplLbl:SetPoint("TOPLEFT", catcherBtn, "BOTTOMLEFT", 0, -18)
    tplLbl:SetText(L.SET_ASK_TEMPLATE)

    local tplBox = UI.CreateEditBox(panel, 460, 24)
    tplBox:SetPoint("TOPLEFT", tplLbl, "BOTTOMLEFT", 4, -6)
    tplBox:SetText(db.askWhisperTemplate or "")
    tplBox:SetScript("OnTextChanged", function(self)
        db.askWhisperTemplate = self:GetText() or ""
    end)

    return panel
end
