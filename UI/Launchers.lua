local addonName, SLFG = ...
local L = SLFG.L

-------------------------------------------------------------------------------
-- Slash Commands (/slfg, /simplelfg)
-------------------------------------------------------------------------------
_G["SLASH_SIMPLELFGFOREVER1"] = "/slfg"
_G["SLASH_SIMPLELFGFOREVER2"] = "/simplelfg"
_G.SlashCmdList["SIMPLELFGFOREVER"] = function()
    SLFG.ToggleWindow()
end

-------------------------------------------------------------------------------
-- Keybindings
-------------------------------------------------------------------------------
BINDING_HEADER_SIMPLELFGFOREVER = SLFG.TITLE
BINDING_NAME_SIMPLELFGFOREVER_TOGGLE = L.BINDING_TOGGLE
BINDING_NAME_SIMPLELFGFOREVER_APPLICANTS = L.BINDING_APPLICANTS

function SimpleLFGForever_ToggleWindow()
    SLFG.ToggleWindow()
end

function SimpleLFGForever_OpenApplicants()
    SLFG.OpenWindow(3)
end

-------------------------------------------------------------------------------
-- Addon Compartment
-------------------------------------------------------------------------------
function SimpleLFGForever_OnAddonCompartmentClick(_, buttonName)
    if buttonName == "RightButton" then
        SLFG.OpenWindow(4)
    else
        SLFG.ToggleWindow()
    end
end

function SimpleLFGForever_OnAddonCompartmentEnter(_, menuButton)
    GameTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
    GameTooltip:SetText(SLFG.TITLE, 1, 1, 1)
    GameTooltip:AddLine(L.MINIMAP_LEFT)
    GameTooltip:AddLine(L.MINIMAP_RIGHT)
    GameTooltip:Show()
end

function SimpleLFGForever_OnAddonCompartmentLeave()
    GameTooltip:Hide()
end

-------------------------------------------------------------------------------
-- Minimap Button
-------------------------------------------------------------------------------
local minimapBtn

local function UpdateMinimapPosition()
    if not minimapBtn or not Minimap then return end
    local db = SLFG.GetDB()
    local angle = math.rad((db.minimap and db.minimap.angle) or 215)
    local w = (Minimap:GetWidth() or 140) / 2 + 5
    local h = (Minimap:GetHeight() or 140) / 2 + 5
    local x, y = math.cos(angle) * w, math.sin(angle) * h

    if type(GetMinimapShape) == "function" and GetMinimapShape() == "SQUARE" then
        x = math.max(-w + 4, math.min(w - 4, x * 1.35))
        y = math.max(-h + 4, math.min(h - 4, y * 1.35))
    end
    minimapBtn:ClearAllPoints()
    minimapBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function CreateMinimapButton()
    if minimapBtn or not Minimap then return end
    local b = CreateFrame("Button", "SimpleLFGForeverMinimapButton", Minimap)
    b:SetSize(32, 32)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetPoint("CENTER")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(21, 21)
    icon:SetPoint("CENTER")
    icon:SetTexture(SLFG.ICON_ROUND_TEXTURE)

    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetSize(52, 52)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    b:SetScript("OnClick", function(_, mouseBtn)
        if mouseBtn == "RightButton" then
            SLFG.OpenWindow(4)
        else
            SLFG.ToggleWindow()
        end
    end)

    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            local angle = math.deg(math.atan2(cy - my, cx - mx))
            SLFG.GetDB().minimap.angle = angle
            UpdateMinimapPosition()
        end)
    end)
    b:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(SLFG.TITLE, 1, 1, 1)
        GameTooltip:AddLine(L.MINIMAP_LEFT)
        GameTooltip:AddLine(L.MINIMAP_RIGHT)
        GameTooltip:AddLine(L.MINIMAP_DRAG)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    minimapBtn = b
    UpdateMinimapPosition()
    b:SetShown(not (SLFG.GetDB().minimap and SLFG.GetDB().minimap.hide))
end

SLFG:On("DB_READY", CreateMinimapButton)
SLFG:On("MINIMAP_SETTING_CHANGED", function()
    if minimapBtn then
        minimapBtn:SetShown(not (SLFG.GetDB().minimap and SLFG.GetDB().minimap.hide))
    end
end)

-------------------------------------------------------------------------------
-- Zero-Taint Side Tab on Blizzard's Group Finder
-------------------------------------------------------------------------------
if type(EventUtil) == "table" and type(EventUtil.ContinueOnAddOnLoaded) == "function" then
    EventUtil.ContinueOnAddOnLoaded("Blizzard_GroupFinder_VanillaStyle", function()
        local parent = _G.LFGParentFrame
        if not parent or _G.SimpleLFGForeverBlizzardTab then return end
        local t = CreateFrame("Frame", "SimpleLFGForeverBlizzardTab", parent, "LargeSideTabButtonTemplate")
        t.Icon:SetTexture(SLFG.ICON_TEXTURE)
        t.Icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
        t.Icon:SetSize(30, 30)
        t:SetFillToInterior(true)

        local anchor = _G.LFGForeverBlizzardTab or parent.WhoListingTab
            or parent.BrowseTab or parent.BrowsingTab or parent.ListingTab
        if anchor then
            t:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
        else
            t:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 34, -84)
        end
        t:SetChecked(false)
        t.tooltipText = SLFG.TITLE
        t:SetCustomOnMouseUpHandler(function(_, button, upInside)
            if button == "LeftButton" and upInside then
                SLFG.OpenWindow()
                if not InCombatLockdown() and type(HideUIPanel) == "function" then
                    HideUIPanel(parent)
                end
            end
        end)
    end)
end
