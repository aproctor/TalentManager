
if not TalentManagerDB then
    TalentManagerDB = {}
end

if not TalentManagerGlobalDB then
    TalentManagerGlobalDB = {
        options = {
            showEnumerator = "rested", -- "always" or "rested"
            offsetX = 10,
            offsetY = -10,
        }
    }
end

-- Options panel

-- Options panel (Dragonflight+ API with fallback)
local function TalentManager_CreateOptionsPanel()
    local panel = CreateFrame("Frame", "TalentManagerOptionsPanel", UIParent)
    panel.name = "Talent Manager"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Talent Manager Options")

    -- Show Enumerator Dropdown
    local showEnumLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    showEnumLabel:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -16)
    showEnumLabel:SetText("Show Enumerator:")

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
    local name = UnitName("player") or "Player"
    return color_string .. name .. " - " .. spec_name
end


local function TalentManager_UpdateLabel()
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
        UpdateLabelFramePosition()
        TalentManager_LabelFrame:Show()
    else
        TalentManager_LabelFrame:Hide()
    end
end

TalentManager_LabelFrame:RegisterEvent("PLAYER_UPDATE_RESTING")
TalentManager_LabelFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
TalentManager_LabelFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
TalentManager_LabelFrame:RegisterEvent("SPELLS_CHANGED")
TalentManager_LabelFrame:SetScript("OnEvent", function(self, event, ...)
    TalentManager_UpdateLabel()
end)

-- Optionally update on config change (if available)
-- if C_ClassTalents and C_ClassTalents.GetLastSelectedSavedConfigID then
--     hooksecurefunc(C_ClassTalents, "SetLastSelectedSavedConfigID", TalentManager_UpdateLabel)
-- end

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
