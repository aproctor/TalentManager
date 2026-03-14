if not TalentManagerDB then
    TalentManagerDB = {}
end

-- Expose function for WeakAuras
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
end
