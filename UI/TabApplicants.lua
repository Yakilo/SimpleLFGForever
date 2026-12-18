local addonName, SLFG = ...
local L = SLFG.L
local UI = SLFG.UI

function SLFG.BuildApplicantsTab(parent)
    local panel = CreateFrame("Frame", nil, parent)

    -- Top Header: Incoming Applications
    local inHdr = UI.CreateSectionHeader(panel, L.INCOMING_APPLICANTS)
    inHdr:SetPoint("TOPLEFT", 4, -4)
    inHdr:SetPoint("TOPRIGHT", -4, -4)

    local clearBtn = UI.CreateWoWButton(panel, L.BTN_CLEAR_ALL, 92, 20)
    clearBtn:SetPoint("TOPRIGHT", -4, -2)
    clearBtn:SetScript("OnClick", function()
        for k in pairs(SLFG.applicants) do
            SLFG.DeclineApplicant(k)
        end
    end)

    local inWell, _, inChild, noInText = UI.CreateMarbleScrollList(panel)
    inWell:SetPoint("TOPLEFT", inHdr, "BOTTOMLEFT", -4, -4)
    inWell:SetPoint("TOPRIGHT", inHdr, "BOTTOMRIGHT", 4, -4)
    inWell:SetHeight(210)
    noInText:SetText(L.NO_APPLICANTS)

    -- Bottom Header: My Applications & Group Offers
    local outHdr = UI.CreateSectionHeader(panel, L.OUTGOING_APPLICATIONS)
    outHdr:SetPoint("TOPLEFT", inWell, "BOTTOMLEFT", 4, -10)
    outHdr:SetPoint("TOPRIGHT", inWell, "BOTTOMRIGHT", -4, -10)

    local outWell, _, outChild, noOutText = UI.CreateMarbleScrollList(panel)
    outWell:SetPoint("TOPLEFT", outHdr, "BOTTOMLEFT", -4, -4)
    outWell:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    noOutText:SetText(L.NO_OUTGOING)

    local inPool, outPool = {}, {}
    local ROW_H = 46

    local function GetInRow(i)
        if inPool[i] then return inPool[i] end
        local r = CreateFrame("Button", nil, inChild)
        r:SetHeight(ROW_H)
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (ROW_H + 2))
        r:SetPoint("TOPRIGHT", 0, -(i - 1) * (ROW_H + 2))

        local bg = r:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.04 or 0.02)

        r.crest = r:CreateTexture(nil, "ARTWORK")
        r.crest:SetSize(28, 28)
        r.crest:SetPoint("LEFT", 8, 0)

        r.srcIcon = r:CreateTexture(nil, "OVERLAY")
        r.srcIcon:SetSize(14, 14)
        r.srcIcon:SetPoint("BOTTOMRIGHT", r.crest, "BOTTOMRIGHT", 3, -3)

        r.name = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        r.name:SetPoint("TOPLEFT", r.crest, "TOPRIGHT", 10, -2)

        r.info = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        r.info:SetPoint("BOTTOMLEFT", r.crest, "BOTTOMRIGHT", 10, 2)

        r.flag = r:CreateTexture(nil, "ARTWORK")
        r.flag:SetSize(18, 12)
        r.flag:SetPoint("RIGHT", -280, 6)

        r.langUnknown = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.langUnknown:SetPoint("LEFT", r.flag, "RIGHT", 3, 0)
        r.langUnknown:SetText("?")
        r.langUnknown:EnableMouse(true)
        r.langUnknown:Hide()

        r.pin = r:CreateTexture(nil, "ARTWORK")
        r.pin:SetTexture(UI.TEX.PIN)
        r.pin:SetSize(13, 13)
        r.pin:SetPoint("RIGHT", -280, -8)

        r.dist = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.dist:SetPoint("LEFT", r.pin, "RIGHT", 3, 0)

        r.btnInv = UI.CreateWoWButton(r, L.BTN_INVITE, 78, 22)
        r.btnInv:SetPoint("RIGHT", -102, 0)

        r.btnDec = UI.CreateIconActionButton(r, 24, 22, UI.ATLAS.REDX, false, L.BTN_DECLINE)
        r.btnDec:SetPoint("RIGHT", -36, 0)

        r.btnWhi = UI.CreateIconActionButton(r, 24, 22, UI.ATLAS.CHAT, false, L.BTN_WHISPER)
        r.btnWhi:SetPoint("RIGHT", -8, 0)
        UI.RegisterActionButton(r.btnInv)

        inPool[i] = r
        return r
    end

    local function GetOutRow(i)
        if outPool[i] then return outPool[i] end
        local r = CreateFrame("Button", nil, outChild)
        r:SetHeight(36)
        r:SetPoint("TOPLEFT", 0, -(i - 1) * 38)
        r:SetPoint("TOPRIGHT", 0, -(i - 1) * 38)

        local bg = r:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.04 or 0.02)

        r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.name:SetPoint("LEFT", 10, 0)

        r.status = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.status:SetPoint("RIGHT", -100, 0)

        r.btn = UI.CreateWoWButton(r, L.BTN_WITHDRAW, 84, 22)
        r.btn:SetPoint("RIGHT", -8, 0)

        outPool[i] = r
        return r
    end

    local function Refresh()
        if not panel:IsVisible() then return end

        local list = {}
        for _, app in pairs(SLFG.applicants) do
            list[#list + 1] = app
        end
        local cdb = SLFG.GetCharDB()
        local myActs = (cdb.ownListing and cdb.ownListing.activityIDs) or {}

        for _, app in ipairs(list) do
            local targetActs = (#myActs > 0) and myActs or { app.activityID }
            app._distMeters, app._distStatus = SLFG.GetDistanceToActivities(app.pos, targetActs)
        end
        table.sort(list, function(a, b)
            local da = (type(a._distMeters) == "number") and a._distMeters or 999999
            local db = (type(b._distMeters) == "number") and b._distMeters or 999999
            if da ~= db then return da < db end
            return (a.appliedAt or 0) > (b.appliedAt or 0)
        end)

        noInText:SetShown(#list == 0)
        inChild:SetHeight(math.max(1, #list * (ROW_H + 2)))
        inChild:SetWidth(math.max(450, inWell:GetWidth() - 34))

        for i, app in ipairs(list) do
            local r = GetInRow(i)
            r:Show()

            local ca = UI.ClassAtlas(app.classFile)
            if ca then r.crest:SetAtlas(ca, false) end
            if app.source == "addon" then
                r.srcIcon:SetTexture(UI.TEX.DIRECT)
            else
                r.srcIcon:SetAtlas(UI.ATLAS.CHAT, false)
            end

            local cr, cg, cb = SLFG.ClassColor(app.classFile)
            r.name:SetText(string.format("|cff%02x%02x%02x%s|r |cffaaaaaa(%d %s)|r",
                cr * 255, cg * 255, cb * 255, app.name or "?", app.level or 60, app.spec or ""))
            r.info:SetText((app.note and app.note ~= "") and app.note
                or (SLFG.GetActivityIconMarkup(app.activityID) .. SLFG.GetActivityDisplayName(app.activityID)))

            if app.lang then
                r.flag:SetTexture(UI.FlagTexture(app.lang))
                r.flag:Show()
            else
                r.flag:Hide()
            end
            if not app.lang or app.langUncertain then
                r.langUnknown:Show()
                r.langUnknown:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(L.LANG_UNCERTAIN_TITLE, 1, 0.82, 0)
                    local text = app.langSource
                        and string.format(L.LANG_UNCERTAIN_EXTERNAL, app.langSource)
                        or L.LANG_UNCERTAIN_UNKNOWN
                    GameTooltip:AddLine(text, 1, 1, 1, true)
                    GameTooltip:Show()
                end)
                r.langUnknown:SetScript("OnLeave", GameTooltip_Hide)
            else
                r.langUnknown:Hide()
            end
            local dr, dg, db = SLFG.DistanceColor(app._distMeters, app._distStatus)
            r.dist:SetTextColor(dr, dg, db)
            r.dist:SetText(SLFG.FormatDistance(app._distMeters, app._distStatus))

            r.btnInv:SetScript("OnClick", function()
                SLFG.InvitePlayer(app.whisperTarget or app.name, app.key)
            end)
            r.btnDec:SetScript("OnClick", function()
                SLFG.DeclineApplicant(app.key)
            end)
            r.btnWhi:SetScript("OnClick", function()
                if type(ChatFrameUtil) == "table" and type(ChatFrameUtil.SendTell) == "function" then
                    ChatFrameUtil.SendTell(app.whisperTarget or app.name)
                end
            end)
        end
        for i = #list + 1, #inPool do inPool[i]:Hide() end

        local outList = {}
        for _, app in pairs(SLFG.myApplications) do
            outList[#outList + 1] = { kind = "APP", data = app }
        end
        for _, ofr in pairs(SLFG.groupOffers) do
            outList[#outList + 1] = { kind = "OFFER", data = ofr }
        end

        noOutText:SetShown(#outList == 0)
        outChild:SetHeight(math.max(1, #outList * 38))
        outChild:SetWidth(math.max(450, outWell:GetWidth() - 34))

        for i, item in ipairs(outList) do
            local r = GetOutRow(i)
            r:Show()
            if item.kind == "APP" then
                local a = item.data
                r.name:SetText(string.format("%s - %s%s", a.leaderName or "?",
                    SLFG.GetActivityIconMarkup(a.activityID), SLFG.GetActivityDisplayName(a.activityID)))
                r.status:SetText(a.status or L.STS_PENDING)
                r.btn:SetText(L.BTN_WITHDRAW)
                r.btn:SetScript("OnClick", function() SLFG.WithdrawApplication(a.leaderKey) end)
            else
                local o = item.data
                r.name:SetText(string.format("|cff00ff88%s|r %s (%s%s)", L.OFFER_PREFIX, o.leaderName or "?",
                    SLFG.GetActivityIconMarkup(o.activityID), SLFG.GetActivityDisplayName(o.activityID)))
                r.status:SetText("[" .. (o.lang or "EN") .. "]")
                r.btn:SetText(L.BTN_ACCEPT_OFFER)
                r.btn:SetScript("OnClick", function()
                    SLFG.ApplyToGroup({
                        leaderKey = o.key,
                        leaderName = o.leaderName,
                        whisperTarget = o.whisperTarget,
                        isAddonUser = true,
                        activityIDs = { o.activityID },
                    }, SLFG.GetCharDB().myRoles, o.activityID, "")
                    SLFG.groupOffers[o.key] = nil
                    Refresh()
                end)
            end
        end
        for i = #outList + 1, #outPool do outPool[i]:Hide() end
    end

    function panel:OnResize()
        inChild:SetWidth(math.max(450, inWell:GetWidth() - 34))
        outChild:SetWidth(math.max(450, outWell:GetWidth() - 34))
    end

    panel.OnShowTab = Refresh
    SLFG:On("APPLICANTS_CHANGED", Refresh)
    return panel
end
