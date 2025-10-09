-- AutoSeal.lua
-- Keeps Seal of the Crusader queued and ready for legal cast when needed

local AutoSealFrame = CreateFrame("Frame")
local AutoSealButton = CreateFrame("Button", "AutoSealButton", UIParent, "SecureActionButtonTemplate")

-- === CONFIG ===
local SEAL_NAME = "Seal of the Crusader"
local AutoSealSettings = {
    enabled = true,
    combat_only = true,
    announce = true,
}

-- === UTILITIES ===
local function SealPrint(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[AutoSeal]|r " .. msg)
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

-- === SECURE BUTTON SETUP ===
AutoSealButton:SetAttribute("type", "spell")
AutoSealButton:SetAttribute("spell", SEAL_NAME)
AutoSealButton:Hide() -- stays hidden, safe for automation queueing

local lastQueued = 0
local function QueueSeal()
    local now = GetTime()
    if (now - lastQueued) < 1.0 then return end  -- avoid rapid requeue
    lastQueued = now

    if not AutoSealSettings.enabled then return end
    if UnitIsDeadOrGhost("player") then return end
    if AutoSealSettings.combat_only and not UnitAffectingCombat("player") then return end
    if PlayerHasBuff(SEAL_NAME) then return end

    -- Queue the seal safely via secure button
    AutoSealButton:SetAttribute("spell", SEAL_NAME)
    if AutoSealSettings.announce then
        SealPrint("Queued " .. SEAL_NAME .. " — will cast on next valid action.")
    end
end

-- === EVENTS ===
AutoSealFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
AutoSealFrame:RegisterEvent("PLAYER_REGEN_DISABLED")  -- Enter combat
AutoSealFrame:RegisterEvent("UNIT_COMBAT")            -- Attacks / Crusader Strike / Auto-attacks
AutoSealFrame:RegisterEvent("UNIT_AURA")              -- Seal expired or dispelled

AutoSealFrame:SetScript("OnEvent", function(self, event, arg1)
    if not AutoSealSettings.enabled then return end

    if event == "PLAYER_ENTERING_WORLD" then
        SealPrint("Loaded. Watching for " .. SEAL_NAME .. ". Use /autoseal to toggle.")

    elseif event == "PLAYER_REGEN_DISABLED" then
        QueueSeal()

    elseif event == "UNIT_AURA" and arg1 == "player" then
        QueueSeal()

    elseif event == "UNIT_COMBAT" and arg1 == "player" then
        QueueSeal()
    end
end)

-- === SAFETY POLL (optional) ===
local lastCheck = 0
AutoSealFrame:SetScript("OnUpdate", function()
    local now = GetTime()
    if (now - lastCheck) >= 1.0 then
        lastCheck = now
        QueueSeal()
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
        SealPrint("Announce is now " .. (AutoSealSettings.announce and "ON" or "OFF"))
    elseif msg == "combat" then
        AutoSealSettings.combat_only = not AutoSealSettings.combat_only
        SealPrint("Combat-only mode is now " .. (AutoSealSettings.combat_only and "ON" or "OFF"))
    else
        SealPrint("Commands: /autoseal on | off | announce | combat")
    end
end
