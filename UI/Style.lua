local addonName, SLFG = ...

local UI = {}
SLFG.UI = UI

UI.ROLE_LARGE_ATLAS = {
    TANK    = "groupfinder-icon-role-large-tank",
    HEALER  = "groupfinder-icon-role-large-heal",
    DAMAGER = "groupfinder-icon-role-large-dps",
}

UI.ROLE_MICRO_ATLAS = {
    TANK    = "groupfinder-icon-role-micro-tank",
    HEALER  = "groupfinder-icon-role-micro-heal",
    DAMAGER = "groupfinder-icon-role-micro-dps",
}

UI.ATLAS = {
    CROWN      = "groupfinder-icon-leader",
    EMPTY_SLOT = "groupfinder-icon-emptyslot",
    CHECK      = "groupfinder-icon-greencheckmark",
    REDX       = "groupfinder-icon-redx",
    SKULL      = "icons_16x16_heroic",
    CHAT       = "transmog-icon-chat",
    PLUS       = "common-button-list-plus",
    GEAR       = "OptionsIcon-Brown",
    DIVIDER    = "UI-LFG-DividerLine",
}

UI.TEX = {
    NOTE    = "Interface\\FriendsFrame\\UI-FriendsFrame-Note",
    WARNING = "Interface\\EncounterJournal\\UI-EJ-WarningTextIcon",
    PIN     = "Interface\\AddOns\\SimpleLFGForever\\Textures\\pin.png",
    DIRECT  = "Interface\\AddOns\\SimpleLFGForever\\Textures\\direct_badge.png",
}

function UI.ClassAtlas(classFile)
    if type(classFile) ~= "string" or classFile == "" then return nil end
    return "groupfinder-icon-class-" .. string.lower(classFile)
end

function UI.FlagTexture(langTag)
    local t = type(langTag) == "string" and string.lower(langTag) or "other"
    local valid = { de = true, en = true, fr = true, es = true, it = true, pt = true, ru = true }
    if not valid[t] then t = "other" end
    return "Interface\\AddOns\\SimpleLFGForever\\Textures\\Flags\\" .. t .. ".png"
end

function UI.CreateWoWButton(parent, text, width, height)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetSize(width or 96, height or 24)
    btn:SetText(text or "")
    return btn
end

function UI.CreateIconActionButton(parent, width, height, iconAtlasOrPath, isFile, tooltipTitle)
    local btn = CreateFrame("Button", nil, parent, "UIMenuButtonStretchTemplate")
    btn:SetSize(width or 26, height or 24)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(14, 14)
    icon:SetPoint("CENTER", 0, 0)
    if isFile then
        icon:SetTexture(iconAtlasOrPath)
    else
        icon:SetAtlas(iconAtlasOrPath, false)
    end
    btn.Icon = icon

    local check = btn:CreateTexture(nil, "OVERLAY")
    check:SetAtlas(UI.ATLAS.CHECK, false)
    check:SetSize(10, 11)
    check:SetPoint("BOTTOMRIGHT", -2, 2)
    check:Hide()
    btn.Check = check

    if tooltipTitle then
        btn.tooltipText = tooltipTitle
    end
    return btn
end

function UI.CreateWoWDropdown(parent, width, defaultText, menuGenerator)
    local dd = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dd:SetWidth(width or 140)
    if defaultText then
        dd:SetDefaultText(defaultText)
    end
    if menuGenerator then
        dd:SetupMenu(menuGenerator)
    end
    return dd
end

function UI.CreateRoleIconToggle(parent, role, size, onChange, tooltipTitle, triState)
    size = size or 26
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(size, size)
    btn.checked = false
    btn.filterState = nil

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetAtlas(UI.ROLE_LARGE_ATLAS[role], false)
    btn.Icon = icon

    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight")
    hl:SetBlendMode("ADD")

    local check = btn:CreateTexture(nil, "OVERLAY")
    check:SetAtlas(UI.ATLAS.CHECK, false)
    check:SetSize(math.floor(size * 0.45), math.floor(size * 0.5))
    check:SetPoint("BOTTOMRIGHT", 2, -2)
    btn.Check = check

    local exclude = btn:CreateTexture(nil, "OVERLAY")
    exclude:SetAtlas(UI.ATLAS.REDX, false)
    exclude:SetSize(math.floor(size * 0.55), math.floor(size * 0.55))
    exclude:SetPoint("BOTTOMRIGHT", 2, -2)
    exclude:Hide()
    btn.Exclude = exclude

    function btn:SetChecked(val)
        self.checked = val == true
        self.filterState = self.checked and "include" or nil
        self.Icon:SetDesaturated(not self.checked)
        self.Icon:SetAlpha(self.checked and 1.0 or 0.42)
        self.Check:SetShown(self.checked)
        self.Exclude:Hide()
    end

    function btn:SetFilterState(state)
        self.filterState = (state == true or state == "include") and "include"
            or (state == "exclude" and "exclude" or nil)
        self.checked = self.filterState == "include"
        self.Icon:SetDesaturated(self.filterState == nil)
        self.Icon:SetAlpha(self.filterState and 1.0 or 0.42)
        self.Check:SetShown(self.filterState == "include")
        self.Exclude:SetShown(self.filterState == "exclude")
    end

    btn:SetChecked(false)
    btn:SetScript("OnClick", function(self)
        if triState then
            local nextState = self.filterState == nil and "include"
                or (self.filterState == "include" and "exclude" or nil)
            self:SetFilterState(nextState)
            if onChange then onChange(nextState) end
        else
            self:SetChecked(not self.checked)
            if onChange then onChange(self.checked) end
        end
    end)

    if tooltipTitle then
        btn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(tooltipTitle, 1, 1, 1)
            if triState then
                local stateText = self.filterState == "include" and SLFG.L.FILTER_STATE_INCLUDE
                    or (self.filterState == "exclude" and SLFG.L.FILTER_STATE_EXCLUDE or SLFG.L.FILTER_STATE_NEUTRAL)
                GameTooltip:AddLine(string.format(SLFG.L.FILTER_STATE_HINT, stateText), 0.8, 0.8, 0.8, true)
            end
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", GameTooltip_Hide)
    end
    return btn
end

function UI.CreateClassIconToggle(parent, classFile, size, onChange, triState)
    size = size or 26
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(size, size)
    btn.checked = false
    btn.filterState = nil

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetAtlas(UI.ClassAtlas(classFile), false)
    btn.Icon = icon

    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight")
    hl:SetBlendMode("ADD")

    local check = btn:CreateTexture(nil, "OVERLAY")
    check:SetAtlas(UI.ATLAS.CHECK, false)
    check:SetSize(11, 12)
    check:SetPoint("BOTTOMRIGHT", 2, -2)
    btn.Check = check

    local exclude = btn:CreateTexture(nil, "OVERLAY")
    exclude:SetAtlas(UI.ATLAS.REDX, false)
    exclude:SetSize(14, 14)
    exclude:SetPoint("BOTTOMRIGHT", 2, -2)
    exclude:Hide()
    btn.Exclude = exclude

    function btn:SetChecked(val)
        self.checked = val == true
        self.filterState = self.checked and "include" or nil
        self.Icon:SetDesaturated(not self.checked)
        self.Icon:SetAlpha(self.checked and 1.0 or 0.35)
        self.Check:SetShown(self.checked)
        self.Exclude:Hide()
    end

    function btn:SetFilterState(state)
        self.filterState = (state == true or state == "include") and "include"
            or (state == "exclude" and "exclude" or nil)
        self.checked = self.filterState == "include"
        self.Icon:SetDesaturated(self.filterState == nil)
        self.Icon:SetAlpha(self.filterState and 1.0 or 0.35)
        self.Check:SetShown(self.filterState == "include")
        self.Exclude:SetShown(self.filterState == "exclude")
    end

    btn:SetChecked(false)
    btn:SetScript("OnClick", function(self)
        if triState then
            local nextState = self.filterState == nil and "include"
                or (self.filterState == "include" and "exclude" or nil)
            self:SetFilterState(nextState)
            if onChange then onChange(nextState) end
        else
            self:SetChecked(not self.checked)
            if onChange then onChange(self.checked) end
        end
    end)

    local locName = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classFile] or classFile
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(locName, SLFG.ClassColor(classFile))
        if triState then
            local stateText = self.filterState == "include" and SLFG.L.FILTER_STATE_INCLUDE
                or (self.filterState == "exclude" and SLFG.L.FILTER_STATE_EXCLUDE or SLFG.L.FILTER_STATE_NEUTRAL)
            GameTooltip:AddLine(string.format(SLFG.L.FILTER_STATE_HINT, stateText), 0.8, 0.8, 0.8, true)
        end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", GameTooltip_Hide)
    return btn
end

function UI.CreateFlagToggle(parent, langTag, onChange, tooltipTitle)
    local btn = CreateFrame("Button", nil, parent, "UIMenuButtonStretchTemplate")
    btn:SetSize(34, 24)
    btn.checked = false

    local flag = btn:CreateTexture(nil, "ARTWORK")
    flag:SetSize(22, 15)
    flag:SetPoint("CENTER", 0, 0)
    flag:SetTexture(UI.FlagTexture(langTag))
    btn.Flag = flag

    local check = btn:CreateTexture(nil, "OVERLAY")
    check:SetAtlas(UI.ATLAS.CHECK, false)
    check:SetSize(10, 11)
    check:SetPoint("BOTTOMRIGHT", -1, 1)
    btn.Check = check

    function btn:SetChecked(val)
        self.checked = val == true
        self.Flag:SetDesaturated(not self.checked)
        self.Flag:SetAlpha(self.checked and 1.0 or 0.55)
        self.Check:SetShown(self.checked)
    end

    btn:SetChecked(false)
    btn:SetScript("OnClick", function(self)
        self:SetChecked(not self.checked)
        if onChange then onChange(self.checked) end
    end)

    if tooltipTitle then
        btn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(tooltipTitle, 1, 1, 1)
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", GameTooltip_Hide)
    end
    return btn
end

function UI.CreateEditBox(parent, width, height, placeholder, numeric)
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(width or 160, height or 22)
    box:SetAutoFocus(false)
    if numeric then box:SetNumeric(true) end

    if placeholder and placeholder ~= "" then
        local ph = box:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        ph:SetPoint("LEFT", 4, 0)
        ph:SetText(placeholder)
        box._placeholder = ph
        box:SetScript("OnTextChanged", function(self)
            ph:SetShown(self:GetText() == "")
        end)
    end

    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    return box
end

function UI.CreateCheckbox(parent, labelText, onChange)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    local lbl = cb.Text or cb.text
    if not lbl then
        lbl = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    else
        lbl:SetFontObject("GameFontHighlightSmall")
    end
    lbl:SetText(labelText or "")
    cb.label = lbl
    cb:SetScript("OnClick", function(self)
        if onChange then onChange(self:GetChecked() == true) end
    end)
    return cb
end

-------------------------------------------------------------------------------
-- Shared 2s action lock (idea from LFG Forever): one click on Apply / Invite /
-- Whisper pauses every row action, so nobody gets spammed by accident.
-------------------------------------------------------------------------------
local lockedButtons, actionsLocked = {}, false

local function ApplyLock(btn)
    btn:SetEnabled(not actionsLocked)
    if btn.Icon then
        btn.Icon:SetDesaturated(actionsLocked)
        btn.Icon:SetAlpha(actionsLocked and 0.5 or 1)
    end
end

function UI.LockActions()
    if actionsLocked then return end
    actionsLocked = true
    for _, b in ipairs(lockedButtons) do ApplyLock(b) end
    C_Timer.After(2, function()
        actionsLocked = false
        for _, b in ipairs(lockedButtons) do ApplyLock(b) end
    end)
end

function UI.RegisterActionButton(btn)
    lockedButtons[#lockedButtons + 1] = btn
    btn:HookScript("OnClick", UI.LockActions)
    btn:HookScript("OnShow", ApplyLock)
    return btn
end

-------------------------------------------------------------------------------
-- Hidden entries (session only) + right-click context menu
-------------------------------------------------------------------------------
UI.hidden = {}

function UI.ShowEntryContextMenu(owner, e, mode)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    local L = SLFG.L
    MenuUtil.CreateContextMenu(owner, function(_, root)
        root:CreateTitle(e.leaderName or "?")
        root:CreateButton(L.BTN_WHISPER, function()
            local t = e.whisperTarget or e.leaderName
            if t and ChatFrameUtil and ChatFrameUtil.SendTell then ChatFrameUtil.SendTell(t) end
        end)
        if mode == "PLAYER" then
            root:CreateButton(L.BTN_INVITE, function()
                SLFG.InvitePlayer(e.whisperTarget or e.leaderName, e.leaderKey)
            end)
        end
        root:CreateButton(L.CTX_HIDE or "Ausblenden", function()
            if e.leaderKey then
                UI.hidden[e.leaderKey] = true
                SLFG.RebuildFilteredResults()
            end
        end)
    end)
end

local scrollSeq = 0
function UI.CreateScrollFrame(parent)
    scrollSeq = scrollSeq + 1
    local sf = CreateFrame("ScrollFrame", "SimpleLFGForeverScroll" .. scrollSeq, parent, "UIPanelScrollFrameTemplate")
    sf:HookScript("OnSizeChanged", function(self)
        local child = self:GetScrollChild()
        if child then child:SetWidth(math.max(1, self:GetWidth())) end
    end)
    return sf
end

function UI.CreateMarbleScrollList(parent)
    local well = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    local sf = UI.CreateScrollFrame(well)
    sf:SetPoint("TOPLEFT", 6, -6)
    sf:SetPoint("BOTTOMRIGHT", -26, 6)

    local child = CreateFrame("Frame", nil, sf)
    child:SetSize(math.max(1, sf:GetWidth()), 1)
    sf:SetScrollChild(child)

    local emptyText = well:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    emptyText:SetPoint("CENTER", 0, 0)
    return well, sf, child, emptyText
end

function UI.CreateSectionHeader(parent, text)
    local hdr = CreateFrame("Frame", nil, parent)
    hdr:SetHeight(24)

    local title = hdr:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 0, 0)
    title:SetText(text or "")

    local div = hdr:CreateTexture(nil, "ARTWORK")
    div:SetAtlas(UI.ATLAS.DIVIDER, false)
    div:SetHeight(4)
    div:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    div:SetPoint("RIGHT", hdr, "RIGHT", 0, 0)

    hdr.Title = title
    hdr.Divider = div
    return hdr
end
