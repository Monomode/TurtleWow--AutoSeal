-- AutoSeal.lua
-- Automatically recasts your chosen Paladin Seal if it expires or isn’t active.

local AutoSeal = CreateFrame("Frame")
local DEBUG_MODE = false

-- ================================
-- CONFIGURATION
-- ================================
local defaults = {
    enabled = true,
    combat_only = true,
    seal_name = "Seal of the Crusader",
    check_interval = 1.5,
}

if not AutoSealSettings then
    AutoSealSettings = defaults
else
    for k, v in pairs(defaults) do
        if AutoSealSettings[k] == nil then
            AutoSealSettings[k] = v
        end
    end
end

local function debug(msg)
    if DEBUG_MODE then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ffff[AutoSeal Debug]|r " .. msg)
    end
end

-- ================================
-- HELPER FUNCTIONS
-- ================================

-- Corrected Vanilla-compatible buff check
local function IsSealActive(sealName)
    for i = 0, 31 do
        local buffIndex = GetPlayerBuff(i, "HELPFUL|PASSIVE")
        if buffIndex < 0 then
            break
        end

        local buffName = GetPlayerBuffName(buffIndex)
        if buffName and string.find(buffName, sealName) then
            debug("Found active seal: " .. buffName)
            return true
        end
    end
    return false
end

local function CastSealIfNeeded()
    if not AutoSealSettings.enabled then return end
    if UnitIsDeadOrGhost("player") then return end
    if AutoSealSettings.combat_only and not UnitAffectingCombat("player") then return end

    local seal = AutoSealSettings.seal_name
    if not IsSealActive(seal) then
        if not CastingInfo() and not ChannelInfo() then
            CastSpellByName(seal)
            DEFAULT_CHAT_FRAME:AddMessage("|cffffd000[AutoSeal]|r Casting " .. seal)
        end
    else
        debug("Seal already active; skipping cast.")
    end
end

-- ================================
-- TIMER LOOP (safe for nil elapsed)
-- ================================
local lastCheck = 0
AutoSeal:SetScript("OnUpdate", function(_, elapsed)
    if not elapsed or type(elapsed) ~= "number" then
        elapsed = 0.1 -- fallback safety tick
    end

    lastCheck = lastCheck + elapsed
    if lastCheck >= AutoSealSettings.check_interval then
        CastSealIfNeeded()
        lastCheck = 0
    end
end)


-- ================================
-- SLASH COMMANDS
-- ================================
SLASH_AUTOSEAL1 = "/autoseal"
SlashCmdList["AUTOSEAL"] = function(msg)
    local cmd, rest = string.match(msg, "(%S+)%s*(.*)")
    cmd = string.lower(cmd or "")

    if cmd == "on" then
        AutoSealSettings.enabled = true
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoSeal enabled.|r")
    elseif cmd == "off" then
        AutoSealSettings.enabled = false
        DEFAULT_CHAT_FRAME:AddMessage("|cffff0000AutoSeal disabled.|r")
    elseif cmd == "seal" and rest ~= "" then
        AutoSealSettings.seal_name = rest
        DEFAULT_CHAT_FRAME:AddMessage("|cffffff00AutoSeal set to:|r " .. rest)
    elseif cmd == "debug" then
        DEBUG_MODE = not DEBUG_MODE
        DEFAULT_CHAT_FRAME:AddMessage("Debug mode: " .. tostring(DEBUG_MODE))
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ffffAutoSeal Commands:")
        DEFAULT_CHAT_FRAME:AddMessage("/autoseal on - enable")
        DEFAULT_CHAT_FRAME:AddMessage("/autoseal off - disable")
        DEFAULT_CHAT_FRAME:AddMessage("/autoseal seal <name> - change active seal")
        DEFAULT_CHAT_FRAME:AddMessage("/autoseal debug - toggle debug output")
    end
end
