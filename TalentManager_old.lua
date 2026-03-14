if not TalentManagerDB then
    TalentManagerDB = {}
end

-- Expose function for WeakAuras
function TalentManager_GetLastLoadout()
    if not C_ClassTalents or not C_ClassTalents.GetLastSelectedSavedConfigID then
        -- print("|cffff0000TalentManager:|r Cannot get active config ID.")
        return "Unknown"
    end
    local configID = C_ClassTalents.GetLastSelectedSavedConfigID(PlayerUtil.GetCurrentSpecID())
    if not configID then
        -- print("|cffff0000TalentManager:|r Cannot get active config ID. Run /talentmanager [name] to map your current spec.")
        return "Unknown"
    end
    return TalentManagerDB[configID] or ''
end

-- Slash command: map current configID to a name
SLASH_TALENTMAN1 = "/talentmanager"
SlashCmdList["TALENTMAN"] = function(msg)
    local name = msg:trim()
    if name == "" then
        print("|cffffcc00Usage:|r /talentmanager [name]")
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

    TalentManagerDB[configID] = name
    print("|cff00ff00TalentManager:|r Mapped configID", configID, "to name:", name)
end
