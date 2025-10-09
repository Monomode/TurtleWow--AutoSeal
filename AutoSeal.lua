-- AutoSeal.lua
-- Keeps Seal of the Crusader active during combat and auto-attacks

local AutoSealFrame = CreateFrame("Frame")

-- === CONFIG ===
local SEAL_NAME = "Seal of the Crusader"
local AutoSealSettings = {
    enabled = true,
    combat_only = true,
    announce = true,
}

-- === UTILITIES ===
local function SealPrint(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[AutoSeal]|r "..msg)
end

local function PlayerHasBuff(name)
    local i = 1
    while true do
        local buff = UnitBuff("player", i)
        if not buff then break end
        if buff == name then
            return true
        end
        i = i + 1
    end
    return false
end

-- === CORE ===
local lastSealCast = 0
local function EnsureSealActive()
    if not AutoSealSettings.enabled then return end
    if UnitIsDeadOrGhost("player") then return end
    if AutoSealSettings.combat_only and not UnitAffectingCombat("player") then return end

    local now = GetTime()
    if (now - lastSealCast) < 1.5 then return end  -- avoid spam

    if not PlayerHasBuff(SEAL_NAME) then
        CastSpellByName(SEAL_NAME)
        lastSealCast = now
        if AutoSealSettings.announce then
            SealPrint("Casting "..SEAL_NAME.."!")
        end
    end
end

-- === EVENTS ===
AutoSealFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
AutoSealFrame:RegisterEvent("PLAYER_REGEN_DISABLED")  -- Enter combat
AutoSealFrame:RegisterEvent("UNIT_AURA")              -- Buff change
AutoSealFrame:RegisterEvent("UNIT_COMBAT")            -- Attacks / damage swings

AutoSealFrame:SetScript("OnEvent", function(self, event, arg1)
    if not AutoSealSettings.enabled then return end

    if event == "PLAYER_ENTERING_WORLD" then
        SealPrint("Loaded. Watching for "..SEAL_NAME..". Use /autoseal to toggle.")

    elseif event == "PLAYER_REGEN_DISABLED" then
        EnsureSealActive()

    elseif event == "UNIT_AURA" and arg1 == "player" then
        EnsureSealActive()

    elseif event == "UNIT_COMBAT" and arg1 == "player" then
        -- Any swing, Crusader Strike, or auto-attack triggers this
        EnsureSealActive()
    end
end)


-- === POLL BACKUP (safety check) ===
-- Runs every second to catch edge cases like seal expiration without aura update
local lastCheck = 0
AutoSealFrame:SetScript("OnUpdate", function(self)
    local now = GetTime()
    if (now - lastCheck) >= 1.0 then
        lastCheck = now
        EnsureSealActive()
    end
end)


-- === SLASH COMMAND ===
SLASH_AUTOSEAL1 = "/autoseal"
SlashCmdList["AUTOSEAL"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "off" then
        AutoSealSettings.enabled = false
        SealPrint("Disabled.")
    elseif msg == "on" then
        AutoSealSettings.enabled = true
        SealPrint("Enabled.")
    elseif msg == "announce" then
        AutoSealSettings.announce = not AutoSealSettings.announce
        SealPrint("Announce is now "..(AutoSealSettings.announce and "ON" or "OFF"))
    elseif msg == "combat" then
        AutoSealSettings.combat_only = not AutoSealSettings.combat_only
        SealPrint("Combat-only mode is now "..(AutoSealSettings.combat_only and "ON" or "OFF"))
    else
        SealPrint("Commands: /autoseal on | off | announce | combat")
    end
end
