local function BuildWCLUrl(name, realm)
    local region = "us"
    realm = (realm or GetRealmName()):lower():gsub("'", ""):gsub(" ", "-")
    name = name:lower()
    return "https://www.warcraftlogs.com/character/" .. region .. "/" .. realm .. "/" .. name .. "?zone=47"
end

local pendingUrl = ""

StaticPopupDialogs["PARSEPEEK_COPY_URL"] = {
    text = "Copy WarcraftLogs Link",
    button2 = CLOSE,
    hasEditBox = true,
    hasWideEditBox = true,
    maxLetters = 0,
    editBoxWidth = 350,
    preferredIndex = 3,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnShow = function(self)
        self:SetWidth(420)
        local editBox = self.EditBox
        if editBox then
            editBox:SetText(pendingUrl)
            editBox:SetFocus()
            editBox:HighlightText()
        end
        if self.button2 then
            self.button2:ClearAllPoints()
            self.button2:SetWidth(200)
            self.button2:SetPoint("CENTER", editBox, "CENTER", 0, -30)
        end
    end,
    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,
}

local function ShowCopyDialog(url)
    pendingUrl = url
    StaticPopup_Show("PARSEPEEK_COPY_URL")
end

local isInit = false
local function InitMenuHooks()
    if isInit then return end
    isInit = true

    local function AddWCLButton(owner, rootDescription, name, realm)
        if not name then return end
        realm = realm or GetRealmName()
        local url = BuildWCLUrl(name, realm)
        rootDescription:CreateDivider()
        rootDescription:CreateButton("M+ Parses", function()
            ShowCopyDialog(url)
        end)
    end

    -- LFG applicants
    Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", function(owner, rootDescription, contextData)
        local p = owner:GetParent()
        if not p or not p.applicantID then return end
        local fullName = C_LFGList.GetApplicantMemberInfo(p.applicantID, owner.memberIdx)
        if not fullName then return end
        local name, realm = strsplit("-", fullName)
        AddWCLButton(owner, rootDescription, name, realm)
    end)

    -- LFG player browsing groups (right-clicking the group leader)
    Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", function(owner, rootDescription, contextData)
        local resultID = owner.resultID
        if not resultID then return end
        local searchResultInfo = C_LFGList.GetSearchResultInfo(resultID)
        if not searchResultInfo or not searchResultInfo.leaderName then return end
        local name, realm = strsplit("-", searchResultInfo.leaderName)
        AddWCLButton(rootDescription, name, realm)
    end)

    -- Party, raid, target, focus, friend, self
    local unitTags = {
        "MENU_UNIT_PARTY",
        "MENU_UNIT_RAID_PLAYER",
        "MENU_UNIT_TARGET",
        "MENU_UNIT_FOCUS",
        "MENU_UNIT_FRIEND",
        "MENU_UNIT_PLAYER",
        "MENU_UNIT_SELF",
    }

    for _, tag in ipairs(unitTags) do
        Menu.ModifyMenu(tag, function(owner, rootDescription, contextData)
            local unit = contextData and contextData.unit
            if not unit or not UnitIsPlayer(unit) then return end
            local name, realm = UnitFullName(unit)
            AddWCLButton(owner, rootDescription, name, realm)
        end)
    end

end

local MenuGetManager = Menu and Menu.GetManager and Menu.GetManager()
if MenuGetManager then
    hooksecurefunc(MenuGetManager, "OpenMenu", InitMenuHooks)
    hooksecurefunc(MenuGetManager, "OpenContextMenu", InitMenuHooks)
end
