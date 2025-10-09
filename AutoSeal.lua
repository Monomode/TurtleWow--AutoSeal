-- AutoSeal.lua
-- Ensures Seal of the Crusader stays active in combat

local AutoSealFrame = CreateFrame("Frame")

-- Seal we want
local SEAL_NAME = "Seal of the Crusader"

-- Config
local AutoSealSettings = {
    enabled = true,
    combat_only = true,
    announce = true,
}

-- Utility: Print to chat
local function SealPrint(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[AutoSeal]|r "..msg)
end

-- Utility: check if a buff is active
local function PlayerHasBuff(name)
    local i = 1
    while true do
        local buff = UnitBuff("player", i)
        if not buff then break end
        if string.find(buff, name) then
            return true
        end
        i = i + 1
    end
    return false
end

-- Cast the seal if needed
local lastSealCast = 0

local function EnsureSealActive()
    if not AutoSealSettings.enabled then return end
    if UnitIsDeadOrGhost("player") then return end
    if AutoSealSettings.combat_only and not UnitAffectingCombat("player") then return end

    local now = GetTime()
    if (now - lastSealCast) < 1.5 then return end  -- prevent rapid spam

    if not PlayerHasBuff(SEAL_NAME) then
        CastSpellByName(SEAL_NAME)
        lastSealCast = now
        if AutoSealSettings.announce then
            SealPrint("Casting "..SEAL_NAME.."!")
        end
    end
end


-- Event handler
AutoSealFrame:RegisterEvent("PLAYER_REGEN_DISABLED")  -- Entering combat
AutoSealFrame:RegisterEvent("PLAYER_REGEN_ENABLED")   -- Leaving combat
AutoSealFrame:RegisterEvent("UNIT_AURA")              -- Buff changes

AutoSealFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "PLAYER_REGEN_DISABLED" then
        EnsureSealActive()
    elseif event == "UNIT_AURA" and arg1 == "player" then
        EnsureSealActive()
    elseif event == "PLAYER_REGEN_ENABLED" then
        -- Out of combat, do nothing
    elseif event == "PLAYER_ENTERING_WORLD" then
        SealPrint("Loaded. Watching for "..SEAL_NAME..". Use /autoseal to toggle.")
    end
end)

-- Slash command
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
    else
        SealPrint("Commands: /autoseal on | off | announce")
    end
end
