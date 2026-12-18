local addonName, SLFG = ...
local L = SLFG.L
local UI = SLFG.UI

local toastFrame
local hideTimer

local function EnsureToast()
    if toastFrame then return toastFrame end
    local f = CreateFrame("Frame", "SimpleLFGForeverToast", UIParent, "BackdropTemplate")
    f:SetSize(330, 54)
    f:SetPoint("TOP", UIParent, "TOP", 0, -90)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            edgeSize = 16,
            insets   = { left = 4, right = 4, top = 4, bottom = 4 },
        })
    end

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetSize(32, 32)
    icon:SetPoint("LEFT", 12, 0)
    icon:SetTexture(SLFG.ICON_TEXTURE)

    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.title:SetPoint("TOPLEFT", 50, -10)

    f.sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.sub:SetPoint("BOTTOMLEFT", 50, 10)

    local openBtn = UI.CreateWoWButton(f, L.BTN_OPEN, 66, 22)
    openBtn:SetPoint("RIGHT", -30, 0)
    openBtn:SetScript("OnClick", function()
        f:Hide()
        SLFG.OpenWindow(3)
    end)

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButtonNoScripts")
    closeBtn:SetSize(22, 22)
    closeBtn:SetPoint("RIGHT", -6, 0)
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    f:Hide()
    toastFrame = f
    return f
end

local function ShowToast(titleText, subText)
    local db = SLFG.GetDB()
    if db and db.playSound ~= false and type(PlaySound) == "function" and SOUNDKIT then
        pcall(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end
    if SLFG.IsWindowShown() then return end
    if not db or db.showToast == false then return end

    local f = EnsureToast()
    f.title:SetText(titleText)
    f.sub:SetText(subText)
    f:Show()

    if hideTimer then hideTimer:Cancel() end
    hideTimer = C_Timer.NewTimer(8, function()
        if toastFrame then toastFrame:Hide() end
    end)
end

SLFG:On("NEW_APPLICANT_NOTIFY", function(app)
    if not app then return end
    local cdb = SLFG.GetCharDB()
    local acts = (cdb.ownListing and cdb.ownListing.activityIDs) or { app.activityID }
    local distM, distS = SLFG.GetDistanceToActivities(app.pos, acts)
    local distStr = SLFG.FormatDistance(distM, distS)
    ShowToast(
        "|cff00ff88" .. string.format(L.TOAST_NEW_APP, app.name or "?") .. "|r",
        string.format("%d %s - [%s] - %s", app.level or 60, app.spec or "", app.lang or "EN", distStr)
    )
end)

SLFG:On("NEW_OFFER_NOTIFY", function(offer)
    if not offer then return end
    ShowToast(
        "|cff00ff88" .. string.format(L.TOAST_NEW_OFFER, offer.leaderName or "?") .. "|r",
        string.format("%s%s - [%s]", SLFG.GetActivityIconMarkup(offer.activityID),
            SLFG.GetActivityDisplayName(offer.activityID), offer.lang or "EN")
    )
end)
