local addonName, SLFG = ...
local L = SLFG.L
local UI = SLFG.UI

local mainFrame
local tabButtons = {}
local tabPanels = {}
local activeTabIndex = 1
local settingsOpen = false
local welcomePanel
local SIDE_TAB_OVERHANG = 52

local function CountTable(t)
    local n = 0
    for _ in pairs(t or {}) do n = n + 1 end
    return n
end

local function UpdateStatusAndBadges()
    if not mainFrame then return end

    local appCount = CountTable(SLFG.applicants)
    local offerCount = CountTable(SLFG.groupOffers)
    local totalBadge = appCount + offerCount

    if tabButtons[3] then
        tabButtons[3].Badge:SetText(totalBadge > 0 and totalBadge or "")
        tabButtons[3].Badge:SetShown(totalBadge > 0)
    end

    local cdb = SLFG.GetCharDB()
    local listing = cdb and cdb.ownListing
    if listing and listing.active then
        mainFrame.statusText:SetText("|cff00ff88" .. (listing.mode == "GROUP" and L.STATUS_LISTED_GROUP or L.STATUS_LISTED_SOLO) .. "|r")
        mainFrame.footerDelistBtn:Show()
    else
        mainFrame.statusText:SetText("|cff999999" .. L.STATUS_NOT_LISTED .. "|r")
        mainFrame.footerDelistBtn:Hide()
    end
end

function SLFG.SelectTab(index)
    activeTabIndex = index
    settingsOpen = false
    if welcomePanel then welcomePanel:Hide() end
    for _, button in ipairs(tabButtons) do
        if button then button:Show() end
    end
    if mainFrame and mainFrame.settingsPanel then
        mainFrame.settingsPanel:Hide()
    end
    if mainFrame then
        local panel = tabPanels[index]
        local wasShown = panel and panel:IsShown()
        for i, p in ipairs(tabPanels) do
            if p then p:SetShown(i == index) end
        end
        for i, button in ipairs(tabButtons) do
            if button then button:SetChecked(i == index) end
        end
        if wasShown and panel and panel.OnShowTab then panel:OnShowTab() end
    end
end

local function ToggleSettingsView()
    if not mainFrame or not mainFrame.settingsPanel then return end
    settingsOpen = not settingsOpen
    if settingsOpen then
        if welcomePanel then welcomePanel:Hide() end
        for _, button in ipairs(tabButtons) do
            if button then button:Show() end
        end
        for i = 1, #tabPanels do
            if tabPanels[i] then tabPanels[i]:Hide() end
        end
        for _, button in ipairs(tabButtons) do
            if button then button:SetChecked(false) end
        end
        mainFrame.settingsPanel:Show()
    else
        SLFG.SelectTab(activeTabIndex)
    end
end

local function ShowWelcome()
    if not welcomePanel then return end
    settingsOpen = false
    for i = 1, #tabPanels do
        if tabPanels[i] then tabPanels[i]:Hide() end
    end
    for _, button in ipairs(tabButtons) do
        if button then
            button:SetChecked(false)
            button:Hide()
        end
    end
    if mainFrame and mainFrame.settingsPanel then
        mainFrame.settingsPanel:Hide()
    end
    welcomePanel:Show()
    SLFG.GetDB().welcomeSeen = true
end

local function BuildMainWindow()
    local db = SLFG.GetDB()
    local wCfg = db.window or { width = 880, height = 580 }
    local initW = math.max(780, wCfg.width or 880)
    local initH = math.max(480, wCfg.height or 580)

    local f = CreateFrame("Frame", "SimpleLFGForeverFrame", UIParent)
    f:SetSize(initW, initH)
    f:SetToplevel(true)
    f:SetFrameStrata("HIGH")
    f:SetMovable(true)
    f:SetResizable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(780, 480, 1250, 900)
    end
    f:Hide()

    if wCfg.point and wCfg.x and wCfg.y then
        f:SetPoint(wCfg.point, UIParent, wCfg.relPoint or wCfg.point, wCfg.x, wCfg.y)
    else
        f:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    end

    local content = CreateFrame("Frame", nil, f, "PortraitFrameTemplateNoCloseButton")
    content:SetAllPoints(f)
    content:SetTitle(L.ADDON_TITLE)
    if content.SetPortraitToAsset then
        pcall(content.SetPortraitToAsset, content, SLFG.ICON_ROUND_TEXTURE)
    elseif content.GetPortrait then
        local p = content:GetPortrait()
        if p then p:SetTexture(SLFG.ICON_ROUND_TEXTURE) end
    end
    f.Content = content

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButtonNoScripts")
    closeBtn:SetPoint("TOPRIGHT", content, "TOPRIGHT")
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    -- Drag Bar on TitleContainer
    local dragBar = CreateFrame("Button", nil, content, "PanelDragBarTemplate")
    dragBar:SetAllPoints(content.TitleContainer)
    dragBar:Init(f)
    dragBar:HookScript("OnDragStop", function()
        local p, _, rp, x, y = f:GetPoint()
        db.window.point, db.window.relPoint, db.window.x, db.window.y = p, rp, x, y
    end)

    -- Resize Grip (top-left stays pinned while resizing, like LFG Forever)
    local grip = CreateFrame("Button", nil, content, "PanelResizeButtonTemplate")
    grip:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -4, 4)
    if grip.Init then
        grip:Init(f, 780, 480)
    end
    f.onResizeStartCallback = function()
        local l, t = f:GetLeft(), f:GetTop()
        if not (SLFG.IsAccessible(l) and SLFG.IsAccessible(t)) or not l or not t then return false end
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t)
        return true
    end
    if grip.SetOnResizeStoppedCallback then
        grip:SetOnResizeStoppedCallback(function()
            db.window.width = math.floor(f:GetWidth() + 0.5)
            db.window.height = math.floor(f:GetHeight() + 0.5)
            local p, _, rp, x, y = f:GetPoint()
            db.window.point, db.window.relPoint, db.window.x, db.window.y = p, rp, x, y
        end)
    end

    -- Header Right Controls (Flag + Status + Blizzard LFG + Settings Gear)
    local gearBtn = CreateFrame("Button", nil, content)
    gearBtn:SetSize(18, 18)
    gearBtn:SetPoint("TOPRIGHT", content, "TOPRIGHT", -14, -31)
    local gearIcon = gearBtn:CreateTexture(nil, "ARTWORK")
    gearIcon:SetAtlas(UI.ATLAS.GEAR, false)
    gearIcon:SetAllPoints()
    gearIcon:SetAlpha(0.85)
    gearBtn:SetScript("OnEnter", function(self)
        gearIcon:SetAlpha(1)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(L.SETTINGS_TITLE, 1, 1, 1)
        GameTooltip:Show()
    end)
    gearBtn:SetScript("OnLeave", function()
        gearIcon:SetAlpha(0.85)
        GameTooltip:Hide()
    end)
    gearBtn:SetScript("OnClick", ToggleSettingsView)

    local blizzBtn = CreateFrame("Button", nil, content, "UIMenuButtonStretchTemplate")
    blizzBtn:SetSize(86, 20)
    blizzBtn:SetPoint("RIGHT", gearBtn, "LEFT", -8, 0)
    blizzBtn:SetText(L.BTN_BLIZZARD_LFG)
    blizzBtn:SetScript("OnClick", function()
        if InCombatLockdown() then
            SLFG.Print(L.LOCKDOWN_NOTICE)
            return
        end
        if not LFGVanilla_ToggleFrame and GroupFinderVanillaStyle_LoadUI then
            GroupFinderVanillaStyle_LoadUI()
        end
        if LFGVanilla_ToggleFrame then
            LFGVanilla_ToggleFrame(1)
        end
    end)

    local statusText = content:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    statusText:SetPoint("RIGHT", blizzBtn, "LEFT", -10, 0)
    f.statusText = statusText

    local myFlag = content:CreateTexture(nil, "ARTWORK")
    myFlag:SetSize(18, 12)
    myFlag:SetPoint("RIGHT", statusText, "LEFT", -6, 0)
    myFlag:SetTexture(UI.FlagTexture(SLFG.GetPrimaryLangTag()))

    -- Main Body Area
    local body = CreateFrame("Frame", nil, content)
    body:SetPoint("TOPLEFT", content, "TOPLEFT", 10, -60)
    body:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -10, 26)
    f.body = body

    local tabNames = {
        L.TAB_FIND_GROUPS,
        L.TAB_FIND_PLAYERS,
        L.TAB_APPLICANTS,
        L.TAB_LISTING,
        L.TAB_DEVS,
    }
    -- Build tab panels + dedicated settings panel
    tabPanels[1] = SLFG.BuildBrowseTab(body, "GROUP")
    tabPanels[2] = SLFG.BuildBrowseTab(body, "PLAYER")
    tabPanels[3] = SLFG.BuildApplicantsTab(body)
    tabPanels[4] = SLFG.BuildListingTab(body)
    tabPanels[5] = SLFG.BuildDevsTab(body)
    f.settingsPanel = SLFG.BuildSettingsPanel(body)
    f.settingsPanel:SetAllPoints(body)
    f.settingsPanel:Hide()

    welcomePanel = CreateFrame("Frame", nil, body, "InsetFrameTemplate")
    welcomePanel:SetAllPoints(body)
    local welcomeHeader = UI.CreateSectionHeader(welcomePanel, L.WELCOME_TITLE)
    welcomeHeader:SetPoint("TOPLEFT", 14, -12)
    welcomeHeader:SetPoint("TOPRIGHT", -14, -12)

    local welcomeScroll = UI.CreateScrollFrame(welcomePanel)
    welcomeScroll:SetPoint("TOPLEFT", welcomeHeader, "BOTTOMLEFT", 0, -10)
    welcomeScroll:SetPoint("BOTTOMRIGHT", welcomePanel, "BOTTOMRIGHT", -10, 58)

    local welcomeContent = CreateFrame("Frame", nil, welcomeScroll)
    welcomeScroll:SetScrollChild(welcomeContent)
    local welcomeText = welcomeContent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    welcomeText:SetPoint("TOPLEFT", welcomeContent, "TOPLEFT", 10, -8)
    welcomeText:SetJustifyH("LEFT")
    welcomeText:SetWordWrap(true)
    welcomeText:SetText(L.WELCOME_TEXT)

    local function UpdateWelcomeContentSize()
        local width = math.max(1, welcomeScroll:GetWidth() - 28)
        welcomeContent:SetWidth(width)
        welcomeText:SetWidth(math.max(1, width - 18))
        welcomeContent:SetHeight(math.max(welcomeScroll:GetHeight(), welcomeText:GetStringHeight() + 20))
    end
    welcomeScroll:HookScript("OnSizeChanged", UpdateWelcomeContentSize)
    welcomePanel:HookScript("OnShow", UpdateWelcomeContentSize)
    UpdateWelcomeContentSize()

    local welcomeStartBtn = UI.CreateWoWButton(welcomePanel, L.WELCOME_START, 130, 26)
    welcomeStartBtn:SetPoint("BOTTOMRIGHT", welcomePanel, "BOTTOMRIGHT", -14, 14)
    welcomeStartBtn:SetScript("OnClick", function() SLFG.SelectTab(1) end)

    local welcomeDevsBtn = UI.CreateWoWButton(welcomePanel, L.WELCOME_DEVS, 130, 26)
    welcomeDevsBtn:SetPoint("RIGHT", welcomeStartBtn, "LEFT", -8, 0)
    welcomeDevsBtn:SetScript("OnClick", function() SLFG.SelectTab(5) end)
    welcomePanel:Hide()

    for i = 1, #tabPanels do
        if tabPanels[i] then
            tabPanels[i]:SetAllPoints(body)
            tabPanels[i]:Hide()
            local idx = i
            tabPanels[i]:HookScript("OnShow", function(self)
                activeTabIndex = idx
                if settingsOpen then
                    settingsOpen = false
                    f.settingsPanel:Hide()
                end
                if self.OnShowTab then self:OnShowTab() end
            end)
        end
    end

    local tabIcons = {
        "Interface\\ICONS\\INV_SideTab_GroupBrowsing_c60",
        "Interface\\ICONS\\INV_SideTab_WhoList_c60",
        "Interface\\ICONS\\INV_Misc_GroupLooking",
        "Interface\\ICONS\\INV_SideTab_GroupFinder_c60",
        "Interface\\ICONS\\INV_Misc_Gear_01",
    }
    for i, name in ipairs(tabNames) do
        local tabIndex = i
        local btn = CreateFrame("Frame", nil, f, "LargeSideTabButtonTemplate")
        if i == 1 then
            btn:SetPoint("TOPLEFT", f, "TOPRIGHT", 0, -60)
        else
            btn:SetPoint("TOPLEFT", tabButtons[i - 1], "BOTTOMLEFT", 0, -2)
        end
        btn.Icon:SetTexture(tabIcons[i])
        btn.Icon:SetTexCoord(0.03125, 0.96875, 0.03125, 0.96875)
        btn.Icon:SetSize(30, 30)
        btn:SetFillToInterior(true)
        btn:SetChecked(false)
        btn.tooltipText = name
        btn:SetCustomOnMouseUpHandler(function(_, mouseButton, upInside)
            if mouseButton == "LeftButton" and upInside then
                SLFG.SelectTab(tabIndex)
            end
        end)

        btn.Badge = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        btn.Badge:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -1, -1)
        btn.Badge:SetTextColor(1, 0.82, 0)
        btn.Badge:Hide()
        tabButtons[i] = btn
    end

    -- Footer Delist Shortcut
    local delistBtn = UI.CreateWoWButton(content, L.BTN_DELIST, 90, 20)
    delistBtn:SetPoint("BOTTOMLEFT", content, "BOTTOMLEFT", 12, 4)
    delistBtn:SetScript("OnClick", function() SLFG.StopOwnListing() end)
    f.footerDelistBtn = delistBtn

    local statsIcon = content:CreateTexture(nil, "ARTWORK")
    statsIcon:SetAtlas("socialqueuing-icon-group", false)
    statsIcon:SetSize(14, 14)
    statsIcon:SetPoint("BOTTOM", content, "BOTTOM", -140, 8)
    local statsText = content:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    statsText:SetPoint("LEFT", statsIcon, "RIGHT", 4, 0)
    f.statsText = statsText

    local statsHit = CreateFrame("Frame", nil, content)
    statsHit:SetPoint("TOPLEFT", statsIcon, "TOPLEFT", -4, 4)
    statsHit:SetPoint("BOTTOMRIGHT", statsText, "BOTTOMRIGHT", 6, -4)
    statsHit:EnableMouse(true)
    statsHit:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L.NET_TOOLTIP_TITLE, 0, 0.82, 0.7)
        if SLFG.GetMeshStatus then
            local chName, chID, sent, recv, lastErr = SLFG.GetMeshStatus()
            local chLabel = chID and (tostring(chName) .. " (#" .. tostring(chID) .. ")") or (tostring(chName or "?") .. " (offline)")
            local txRx = ((sent or 0) == 0 and lastErr)
                and string.format("TX: 0 (Code %s) / RX: %d", tostring(lastErr), recv or 0)
                or string.format("TX: %d / RX: %d", sent or 0, recv or 0)
            local rCol, gCol, bCol = ((sent or 0) == 0 and lastErr) and 1 or 0.65, ((sent or 0) == 0 and lastErr) and 0.55 or 0.85, ((sent or 0) == 0 and lastErr) and 0.2 or 0.65
            GameTooltip:AddDoubleLine(string.format(L.NET_TOOLTIP_CHANNEL, chLabel),
                txRx, 0.9, 0.9, 0.9, rCol, gCol, bCol)
        end
        local names = {}
        local nowT = (type(time) == "function" and time()) or 0
        for _, u in pairs(SLFG.addonUsers or {}) do
            if (nowT - (u.seenAt or 0)) <= 600 and u.name then
                names[#names + 1] = u.name
            end
        end
        if #names > 0 then
            table.sort(names)
            local shown = {}
            for i = 1, math.min(#names, 10) do shown[i] = names[i] end
            if #names > 10 then shown[#shown + 1] = "+" .. (#names - 10) end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(table.concat(shown, ", "), 0.85, 0.85, 0.85, true)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.NET_TOOLTIP_HINT, 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    statsHit:SetScript("OnLeave", GameTooltip_Hide)

    f:SetScript("OnShow", function()
        if PlaySound and SOUNDKIT then pcall(PlaySound, SOUNDKIT.IG_CHARACTER_INFO_OPEN) end
        UpdateStatusAndBadges()
        if SLFG.GetUserStats and f.statsText then
            local acc, chars, online = SLFG.GetUserStats()
            f.statsText:SetText(string.format(L.FOOTER_STATS, online, acc, chars))
        end
        if SLFG.BroadcastPresenceThrottled then
            SLFG.BroadcastPresenceThrottled(25)
        end
    end)
    f:SetScript("OnHide", function()
        if PlaySound and SOUNDKIT then pcall(PlaySound, SOUNDKIT.IG_CHARACTER_INFO_CLOSE) end
    end)
    if FrameUtil and FrameUtil.UpdateScaleForFit then
        f:HookScript("OnShow", function() pcall(FrameUtil.UpdateScaleForFit, f, 40, 40) end)
    end
    f:HookScript("OnShow", function()
        local screenWidth = UIParent:GetWidth()
        local maxWindowWidth = screenWidth - SIDE_TAB_OVERHANG - 24
        if maxWindowWidth >= 780 and f:GetWidth() > maxWindowWidth then
            f:SetWidth(maxWindowWidth)
        end

        local right = f:GetRight()
        local screenRight = UIParent:GetRight()
        if right and screenRight and right + SIDE_TAB_OVERHANG > screenRight then
            local left = f:GetLeft()
            local top = f:GetTop()
            if left and top then
                f:ClearAllPoints()
                f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left + screenRight - right - SIDE_TAB_OVERHANG - 12, top)
            end
        end
    end)
    f:SetScript("OnSizeChanged", function()
        if not settingsOpen and tabPanels[activeTabIndex] and tabPanels[activeTabIndex].OnResize then
            tabPanels[activeTabIndex]:OnResize()
        end
    end)

    tinsert(UISpecialFrames, "SimpleLFGForeverFrame")
    mainFrame = f
    if db.welcomeSeen then
        SLFG.SelectTab(1)
    else
        ShowWelcome()
    end
    UpdateStatusAndBadges()
    return f
end

function SLFG.ToggleWindow(tabIndex)
    if not mainFrame then BuildMainWindow() end
    if tabIndex and not (welcomePanel and welcomePanel:IsShown()) then
        mainFrame:Show()
        SLFG.SelectTab(tabIndex)
    else
        if not mainFrame:IsShown() then
            mainFrame:Show()
        elseif not tabIndex then
            mainFrame:Hide()
        end
    end
    UpdateStatusAndBadges()
end

function SLFG.OpenWindow(tabIndex)
    if not mainFrame then BuildMainWindow() end
    mainFrame:Show()
    if welcomePanel and welcomePanel:IsShown() then
        UpdateStatusAndBadges()
        return
    elseif tabIndex == "SETTINGS" then
        if not settingsOpen then ToggleSettingsView() end
    elseif tabIndex then
        SLFG.SelectTab(tabIndex)
    end
    UpdateStatusAndBadges()
end

function SLFG.IsWindowShown()
    return mainFrame ~= nil and mainFrame:IsShown()
end

local function UpdateStats()
    if not mainFrame or not mainFrame.statsText then return end
    local acc, chars, online = SLFG.GetUserStats()
    mainFrame.statsText:SetText(string.format(L.FOOTER_STATS, online, acc, chars))
end

SLFG:On("STATS_CHANGED", UpdateStats)
SLFG:On("DB_READY", UpdateStats)
SLFG:On("APPLICANTS_CHANGED", UpdateStatusAndBadges)
SLFG:On("OWN_LISTING_CHANGED", UpdateStatusAndBadges)
SLFG:On("DB_READY", UpdateStatusAndBadges)
