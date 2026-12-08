local addonName, addon = ...

local options
local character
local inWorld = false
local events = CreateFrame("Frame")

local function GamepadEnabled()
    return InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() == true
end

local function Print(message)
    print("|cffe1bb68Forever Handheld:|r " .. message)
end

local function RefreshHUD()
    if not inWorld then
        return
    end

    local active = GamepadEnabled() and addon.layout.IsActive(character)
    local mode = InCombatLockdown() and "questing" or options.mode
    addon.hud.Refresh(active, mode, options)
end

local function ShowWelcome()
    if not inWorld or options.welcomeSeen or InCombatLockdown() then
        return
    end
    if EditModeManagerFrame and EditModeManagerFrame:IsShown() then
        return
    end

    for index = 1, STATICPOPUP_NUMDIALOGS or 0 do
        local popup = _G["StaticPopup" .. index]
        if popup and popup:IsShown() then
            return
        end
    end

    -- Screen size suggests setup. The player still decides whether to apply it.
    local width, height = GetPhysicalScreenSize()
    if GamepadEnabled() or (width == 1280 and height == 800) then
        addon.settings.Show(true)
    end
end

function addon.GetOptions()
    return options
end

function addon.DismissWelcome()
    options.welcomeSeen = true
end

function addon.SetOption(key, value)
    if key == "hudScale" then
        if type(value) ~= "number" or value ~= value then
            return false, "Choose a HUD scale between 85% and 120%."
        end
        options.hudScale = math.max(0.85, math.min(1.2, value))
        return true, "HUD scale saved. Apply the Deck layout to use it."
    elseif key == "mapShape" and (value == "round" or value == "square") then
        options.mapShape = value
    elseif key == "showGryphons" and type(value) == "boolean" then
        options.showGryphons = value
    elseif key == "mode" and (value == "questing" or value == "gathering") then
        options.mode = value
    else
        return false, "That setting is unavailable."
    end

    RefreshHUD()
    if not GamepadEnabled() or not addon.layout.IsActive(character) then
        return true, "Setting saved. Apply the Deck layout to use it."
    end
    if key == "mode" and InCombatLockdown() and value == "gathering" then
        return true, "Gathering will resume after combat."
    end
    return true
end

function addon.ApplyLayout()
    if not inWorld then
        return false, "Wait until you are in the world, then try again."
    end
    if not GamepadEnabled() then
        return false, "In WoW Options, enable Gameplay > Gamepad, then try again."
    end

    local success, message = addon.layout.Apply(character, options.hudScale)
    if success then
        addon.DismissWelcome()
        RefreshHUD()
    end
    return success, message
end

function addon.RestoreLayout()
    if not inWorld then
        return false, "Wait until you are in the world, then try again."
    end
    if not GamepadEnabled() then
        return false, "Enable Gamepad to restore its previous layout."
    end

    local success, message = addon.layout.Restore(character)
    if success then
        RefreshHUD()
    end
    return success, message
end

function ForeverHandheld_OpenSettings()
    if not inWorld then
        return
    end
    if InCombatLockdown() then
        Print("Settings are available after combat.")
        return
    end
    addon.DismissWelcome()
    addon.settings.Show(false)
end

function ForeverHandheld_ToggleMode()
    if not inWorld then
        return
    end

    local mode = options.mode == "gathering" and "questing" or "gathering"
    local _, message = addon.SetOption("mode", mode)
    addon.settings.Refresh()
    local label = mode == "gathering" and "Gathering." or "Questing."
    Print(message or label)
end

BINDING_HEADER_FOREVERHANDHELD = "Forever Handheld"
BINDING_NAME_FOREVERHANDHELD_OPEN = "Open Handheld Settings"
BINDING_NAME_FOREVERHANDHELD_TOGGLE_MODE = "Switch Questing / Gathering"

SLASH_FOREVERHANDHELD1 = "/foreverhandheld"
SLASH_FOREVERHANDHELD2 = "/fh"

SlashCmdList.FOREVERHANDHELD = function(message)
    local command = message:match("^%s*(%S*)"):lower()
    if command == "mode" then
        ForeverHandheld_ToggleMode()
    elseif command == "apply" or command == "restore" then
        local action = command == "apply" and addon.ApplyLayout or addon.RestoreLayout
        local _, result = action()
        if result then
            Print(result)
        end
    else
        ForeverHandheld_OpenSettings()
    end
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_LEAVING_WORLD")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
events:RegisterEvent("CVAR_UPDATE")
if C_EventUtils and C_EventUtils.IsEventValid("INPUT_DEVICE_INTERFACE_TRANSITION") then
    events:RegisterEvent("INPUT_DEVICE_INTERFACE_TRANSITION")
end

events:SetScript("OnEvent", function(self, event, argument)
    if event == "ADDON_LOADED" then
        if argument ~= addonName then
            return
        end
        self:UnregisterEvent(event)
        ForeverHandheldDB = type(ForeverHandheldDB) == "table" and ForeverHandheldDB or {}
        ForeverHandheldCharacterDB = type(ForeverHandheldCharacterDB) == "table" and ForeverHandheldCharacterDB or {}
        options = ForeverHandheldDB
        character = ForeverHandheldCharacterDB
        options.hudScale = type(options.hudScale) == "number" and math.max(0.85, math.min(1.2, options.hudScale)) or 1
        options.mapShape = options.mapShape == "square" and "square" or "round"
        options.showGryphons = options.showGryphons ~= false
        options.mode = options.mode == "gathering" and "gathering" or "questing"
    elseif event == "PLAYER_ENTERING_WORLD" then
        inWorld = true
        C_Timer.After(0, RefreshHUD)
        C_Timer.After(1, ShowWelcome)
    elseif event == "PLAYER_LEAVING_WORLD" then
        inWorld = false
        addon.settings.Hide()
    elseif not inWorld then
        return
    elseif event == "PLAYER_REGEN_DISABLED" then
        addon.settings.Hide()
        RefreshHUD()
    elseif event == "PLAYER_REGEN_ENABLED" then
        RefreshHUD()
        ShowWelcome()
    elseif event ~= "CVAR_UPDATE" or (type(argument) == "string" and argument:lower() == "rotateminimap") then
        -- Let Blizzard apply its layout, input transition, or map mask first.
        C_Timer.After(0, RefreshHUD)
    end
end)
