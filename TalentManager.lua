local lastEvent = "none"

if not TalentManagerDB then
    TalentManagerDB = {}
end

if not TalentManagerGlobalDB then
    TalentManagerGlobalDB = {
        options = {
            showEnumerator = "rested", -- "always" or "rested"
            offsetX = 10,
            offsetY = -10,
            requiredStringRaid = "Raid",
            requiredStringDungeon = "M+",
        }
    }
else
    -- Add new options if missing (for upgrades)
    if not TalentManagerGlobalDB.options.requiredStringRaid then
        TalentManagerGlobalDB.options.requiredStringRaid = "Raid"
    end
    if not TalentManagerGlobalDB.options.requiredStringDungeon then
        TalentManagerGlobalDB.options.requiredStringDungeon = "M+"
    end
end

-- Options panel
local function TalentManager_CreateOptionsPanel()
    local panel = CreateFrame("Frame", "TalentManagerOptionsPanel", UIParent)
    panel.name = "Talent Manager"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Talent Manager Options")

    -- Show Talent Label Dropdown
    local showEnumLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    showEnumLabel:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -16)
    showEnumLabel:SetText("Show Talent Label:")

    local showEnumDropdown = CreateFrame("Frame", "TalentManagerShowEnumDropdown", panel, "UIDropDownMenuTemplate")
    showEnumDropdown:SetPoint("LEFT", showEnumLabel, "RIGHT", 10, 0)

    local function ShowEnumDropdown_Initialize(self, level)
        local info = UIDropDownMenu_CreateInfo()
        info.text = "Always"
        info.value = "always"
        info.func = function()
            TalentManagerGlobalDB.options.showEnumerator = "always"
            UIDropDownMenu_SetSelectedValue(showEnumDropdown, "always")
        end
        UIDropDownMenu_AddButton(info)
        info = UIDropDownMenu_CreateInfo()
        info.text = "In Rested Areas"
        info.value = "rested"
        info.func = function()
            TalentManagerGlobalDB.options.showEnumerator = "rested"
            UIDropDownMenu_SetSelectedValue(showEnumDropdown, "rested")
        end
        UIDropDownMenu_AddButton(info)
    end

    UIDropDownMenu_Initialize(showEnumDropdown, ShowEnumDropdown_Initialize)
    UIDropDownMenu_SetWidth(showEnumDropdown, 120)
    UIDropDownMenu_SetSelectedValue(showEnumDropdown, TalentManagerGlobalDB.options.showEnumerator or "rested")

    -- Position Offset X
    local offsetXLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    offsetXLabel:SetPoint("TOPLEFT", showEnumLabel, "BOTTOMLEFT", 0, -32)
    offsetXLabel:SetText("Position Offset X:")

    local offsetXBox = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    offsetXBox:SetSize(60, 20)
    offsetXBox:SetPoint("LEFT", offsetXLabel, "RIGHT", 10, 0)
    offsetXBox:SetAutoFocus(false)
    offsetXBox:SetText(TalentManagerGlobalDB.options.offsetX or 10)
    offsetXBox:SetCursorPosition(0)
    offsetXBox:SetNumeric(true)
    offsetXBox:SetMaxLetters(4)
    offsetXBox:SetScript("OnEnterPressed", function(self)
        local val = tonumber(self:GetText()) or 0
        TalentManagerGlobalDB.options.offsetX = val
        self:ClearFocus()
    end)

    -- Position Offset Y
    local offsetYLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    offsetYLabel:SetPoint("TOPLEFT", offsetXLabel, "BOTTOMLEFT", 0, -16)
    offsetYLabel:SetText("Position Offset Y:")

    local offsetYBox = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    offsetYBox:SetSize(60, 20)
    offsetYBox:SetPoint("LEFT", offsetYLabel, "RIGHT", 10, 0)
    offsetYBox:SetAutoFocus(false)
    offsetYBox:SetText(TalentManagerGlobalDB.options.offsetY or -10)
    offsetYBox:SetCursorPosition(0)
    offsetYBox:SetNumeric(true)
    offsetYBox:SetMaxLetters(4)
    offsetYBox:SetScript("OnEnterPressed", function(self)
        local val = tonumber(self:GetText()) or 0
        TalentManagerGlobalDB.options.offsetY = val
        self:ClearFocus()
    end)


    -- Required String for Raid
    local raidStringLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    raidStringLabel:SetPoint("TOPLEFT", offsetYLabel, "BOTTOMLEFT", 0, -32)
    raidStringLabel:SetText("Required match for Raids:")
    local raidStringBox = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    raidStringBox:SetSize(120, 20)
    raidStringBox:SetPoint("LEFT", raidStringLabel, "RIGHT", 10, 0)
    raidStringBox:SetAutoFocus(false)
    raidStringBox:SetText(TalentManagerGlobalDB.options.requiredStringRaid or "Raid")
    raidStringBox:SetMaxLetters(32)
    local function updateRaidStringBox()
        TalentManagerGlobalDB.options.requiredStringRaid = raidStringBox:GetText()
    end
    raidStringBox:SetScript("OnTextChanged", updateRaidStringBox)
    raidStringBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)

    -- Required String for Dungeon
    local dungeonStringLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    dungeonStringLabel:SetPoint("TOPLEFT", raidStringLabel, "BOTTOMLEFT", 0, -16)
    dungeonStringLabel:SetText("Required match for Dungeons:")
    local dungeonStringBox = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    dungeonStringBox:SetSize(120, 20)
    dungeonStringBox:SetPoint("LEFT", dungeonStringLabel, "RIGHT", 10, 0)
    dungeonStringBox:SetAutoFocus(false)
    dungeonStringBox:SetText(TalentManagerGlobalDB.options.requiredStringDungeon or "M+")
    dungeonStringBox:SetMaxLetters(32)
    local function updateDungeonStringBox()
        TalentManagerGlobalDB.options.requiredStringDungeon = dungeonStringBox:GetText()
    end
    dungeonStringBox:SetScript("OnTextChanged", updateDungeonStringBox)
    dungeonStringBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)

    -- Register with new or old API
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

TalentManager_CreateOptionsPanel()

function TalentManager_GetLastLoadout()
    if not C_ClassTalents or not C_ClassTalents.GetLastSelectedSavedConfigID then
        return "Unknown"
    end
    local configID = C_ClassTalents.GetLastSelectedSavedConfigID(PlayerUtil.GetCurrentSpecID())
    if not configID then
        return "Unknown"
    end
    return TalentManagerDB[configID] or ""
end

-- Create a label frame in the top left to show the last loadout name in rest areas

local TalentManager_LabelFrame = CreateFrame("Frame", "TalentManagerLabelFrame", UIParent)
TalentManager_LabelFrame:SetSize(300, 30)
local function UpdateLabelFramePosition()
    local opts = TalentManagerGlobalDB.options
    TalentManager_LabelFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", opts.offsetX, opts.offsetY)
end
UpdateLabelFramePosition()
TalentManager_LabelFrame:Hide()

TalentManager_LabelFrame.text = TalentManager_LabelFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
TalentManager_LabelFrame.text:SetPoint("LEFT", TalentManager_LabelFrame, "LEFT", 0, 0)
TalentManager_LabelFrame.text:SetText("")

-- shows the player name colored by class
local function TalentManager_PlayerInfoText()
    local class_color = RAID_CLASS_COLORS[select(2, UnitClass("player"))] or {r=1,g=1,b=1}
    local color_string = string.format("|cff%02x%02x%02x", class_color.r*255, class_color.g*255, class_color.b*255)
    local _, spec_name = GetSpecializationInfo(GetSpecialization())
    if not spec_name then
        -- print("TalentManager - Unknown Spec [".. lastEvent.. "]")
        spec_name = "Unknown"
    end
    local name = UnitName("player") or "Player"
    return color_string .. name .. " - " .. spec_name
end


local lastUpdateTime = 0
local function TalentManager_UpdateLabel()
    local now = GetTime and GetTime() or 0
    if now - lastUpdateTime < 0.5 then
        -- print("Talent Manager: Skipping update to prevent spam [".. lastEvent .. "]")
        return
    end
    -- print("Talent Manager: Updating label [".. lastEvent .. "]")
    lastUpdateTime = now
    local opts = TalentManagerGlobalDB.options
    local show = false
    if opts.showEnumerator == "always" then
        show = true
    elseif opts.showEnumerator == "rested" and IsResting() then
        show = true
    end
    if show then
        local name = TalentManager_GetLastLoadout()
        local playerName = TalentManager_PlayerInfoText()
        TalentManager_LabelFrame.text:SetText(playerName .. " - " .. name .. "|r")
        -- print("Talent Manager: Show label with loadout '" .. name .. "' [".. lastEvent .. "]")
        UpdateLabelFramePosition()
        TalentManager_LabelFrame:Show()
    else
        TalentManager_LabelFrame:Hide()
    end
end

TalentManager_LabelFrame:RegisterEvent("PLAYER_UPDATE_RESTING")
-- TalentManager_LabelFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
TalentManager_LabelFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
TalentManager_LabelFrame:RegisterEvent("SPELLS_CHANGED")
TalentManager_LabelFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
-- TalentManager_LabelFrame:RegisterEvent("PLAYER_TALENT_UPDATE")
TalentManager_LabelFrame:SetScript("OnEvent", function(self, event, ...)
    lastEvent = event
    -- print("Talent Manager: Event triggered - " .. event)
    TalentManager_UpdateLabel()
    TalentManager_CheckInstanceSpecAlert()
end)

-- Popup alert for incorrect spec
local TalentManager_AlertFrame = CreateFrame("Frame", "TalentManagerAlertFrame", UIParent, "BackdropTemplate")
TalentManager_AlertFrame:SetSize(800, 120)
TalentManager_AlertFrame:SetBackdrop({bgFile = "Interface/Tooltips/UI-Tooltip-Background", edgeFile = "Interface/Tooltips/UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 }})
TalentManager_AlertFrame:SetBackdropColor(0, 0, 0, 0.85)
TalentManager_AlertFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
TalentManager_AlertFrame:Hide()

TalentManager_AlertFrame.text = TalentManager_AlertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
TalentManager_AlertFrame.text:SetPoint("TOP", TalentManager_AlertFrame, "TOP", 0, -24)
TalentManager_AlertFrame.text:SetText("Warning!\n You are not currently using the correct spec for this instance")

local okButton = CreateFrame("Button", nil, TalentManager_AlertFrame, "UIPanelButtonTemplate")
okButton:SetSize(80, 24)
okButton:SetPoint("BOTTOM", TalentManager_AlertFrame, "BOTTOM", 0, 16)
okButton:SetText("OK")
okButton:SetScript("OnClick", function()
    TalentManager_AlertFrame:Hide()
end)
local function TalentManager_ShowAlert()
    TalentManager_AlertFrame:Show()
end

local function TalentManager_HideAlert()
    TalentManager_AlertFrame:Hide()
end

-- Check instance and spec for alert
local lastTalentCheck = 0
local lastInstance = ""
function TalentManager_CheckInstanceSpecAlert()
    local inInstance, instanceType = IsInInstance()
    if not inInstance then
        -- print("Talent Manager: Not in instance, hiding alert if shown [".. lastInstance .. "]")
        lastInstance = ""
        TalentManager_HideAlert()
        return
    end
    local instanceName, _, difficulty, _, _, _, _, _ = GetInstanceInfo()
    -- print("Talent Manager: current instance: " .. instanceName .. " (type: " .. instanceType .. ", difficulty: " .. difficulty .. ") [".. lastInstance .. "]")
    if instanceName == lastInstance or GetTime() - lastTalentCheck < 5 then
        -- print("Talent Manager: Skipping instance check to prevent spam [".. lastInstance .. "]")
        return
    end
    lastInstance = instanceName
    lastTalentCheck = GetTime()

    local loadoutName = TalentManager_GetLastLoadout() or ""
    local requiredString = ""
    if instanceType == "raid" then
        requiredString = TalentManagerGlobalDB.options.requiredStringRaid or "Raid"
    elseif instanceType == "party" and (difficulty == 8 or difficulty == 23 or difficulty == 2 or difficulty == 1) then
        requiredString = TalentManagerGlobalDB.options.requiredStringDungeon or "M+"
    end

    -- strip requiredString of spaces for more leniency
    requiredString = requiredString:gsub("%s+", "")

    if requiredString ~= "" and not string.find(loadoutName, requiredString) then
        TalentManager_ShowAlert()
    else
        TalentManager_HideAlert()
    end
end

-- Initial update after login
C_Timer.After(2, TalentManager_UpdateLabel)

-- Slash command handler
SLASH_TALENTMAN1 = "/talentmanager"
SlashCmdList["TALENTMAN"] = function(msg)
    msg = msg:trim()
    local args = {}
    for word in msg:gmatch("%S+") do table.insert(args, word) end
    local cmd = args[1] and args[1]:lower() or ""

    -- List mappings
    if cmd == "list" then
        if next(TalentManagerDB) == nil then
            print("|cff00ff00TalentManager:|r No mappings saved yet.")
        else
            print("|cff00ff00TalentManager:|r Saved mappings:")
            for id, name in pairs(TalentManagerDB) do
                print("  "..id.." → "..name)
            end
        end
        return
    end

    -- Delete mapping
    if cmd == "delete" then
        if not args[2] then
            print("|cffffcc00Usage:|r /talentmanager delete [id|name]")
            return
        end
        local target = table.concat(args, " ", 2) -- everything after "delete"

        -- Try by ID first
        local id = tonumber(target)
        if id and TalentManagerDB[id] then
            TalentManagerDB[id] = nil
            print("|cff00ff00TalentManager:|r Deleted mapping for ID "..id)
            return
        end

        -- Try by name
        for k, v in pairs(TalentManagerDB) do
            if v:lower() == target:lower() then
                TalentManagerDB[k] = nil
                print("|cff00ff00TalentManager:|r Deleted mapping '"..v.."' (ID "..k..")")
                return
            end
        end

        print("|cffff0000TalentManager:|r No mapping found for '"..target.."'")
        return
    end

    -- Add mapping (default)
    if msg == "" then
        print("|cffffcc00Usage:|r /talentmanager [name], /talentmanager list, /talentmanager delete [id|name]")
        return
    end

    if not C_ClassTalents or not C_ClassTalents.GetLastSelectedSavedConfigID then
        print("|cffff0000TalentManager:|r Cannot get active config ID.")
        return
    end

    local configID = C_ClassTalents.GetLastSelectedSavedConfigID(PlayerUtil.GetCurrentSpecID())
    if not configID then
        print("|cffff0000TalentManager:|r No active config found.")
        return
    end

    TalentManagerDB[configID] = msg
    print("|cff00ff00TalentManager:|r Mapped configID", configID, "to name:", msg)
    TalentManager_UpdateLabel()
end
