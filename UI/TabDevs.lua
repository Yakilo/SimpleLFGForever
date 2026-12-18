local addonName, SLFG = ...
local L = SLFG.L
local UI = SLFG.UI

function SLFG.BuildDevsTab(parent)
    local panel = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")

    local header = UI.CreateSectionHeader(panel, L.DEVS_TITLE)
    header:SetPoint("TOPLEFT", 14, -12)
    header:SetPoint("TOPRIGHT", -14, -12)

    local scroll = UI.CreateScrollFrame(panel)
    scroll:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -8)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -10, 12)

    local content = CreateFrame("Frame", nil, scroll)
    scroll:SetScrollChild(content)

    local text = content:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("TOPLEFT", content, "TOPLEFT", 10, -8)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(true)
    text:SetText(L.DEVS_INFO)

    local function UpdateContentSize()
        local width = math.max(1, scroll:GetWidth() - 28)
        content:SetWidth(width)
        text:SetWidth(math.max(1, width - 18))
        content:SetHeight(math.max(scroll:GetHeight(), text:GetStringHeight() + 20))
    end

    scroll:HookScript("OnSizeChanged", UpdateContentSize)
    panel:HookScript("OnShow", UpdateContentSize)
    UpdateContentSize()

    return panel
end
