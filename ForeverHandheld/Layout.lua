local _, addon = ...

local layout = {}
addon.layout = layout

local layoutName = "Forever Handheld"
local editModeHelp = "Open the Game Menu and use Edit Mode to choose a layout."

local function getLayouts()
    if not C_EditMode or not EditModePresetLayoutManager then
        return
    end

    local ok, info = pcall(C_EditMode.GetLayouts)
    if not ok or not info or not info.layouts then
        return
    end

    -- WoW counts the built-in presets before the saved layouts.
    local layouts = EditModePresetLayoutManager:GetCopyOfPresetLayouts()
    if not layouts then
        return
    end
    for _, saved in ipairs(info.layouts) do
        layouts[#layouts + 1] = saved
    end
    return layouts, info.activeLayout
end

local function findLayout(layouts, name, kind, style)
    if not name then
        return
    end
    for index, saved in ipairs(layouts) do
        if saved.layoutName == name and (kind == nil or saved.layoutType == kind)
            and (style == nil or saved.interfaceStyle == style) then
            return index
        end
    end
end

local function layoutString(info)
    local ok, encoded = pcall(C_EditMode.ConvertLayoutInfoToString, info)
    if ok and type(encoded) == "string" and encoded ~= "" then
        return encoded
    end
end

local function canChangeLayout()
    if InCombatLockdown() then
        return false, "Finish combat before changing layouts."
    end
    if not InputUtil or not InputUtil.IsGamepadUIEnabled() then
        return false, "Turn on Gamepad in WoW Options first."
    end
    local manager = EditModeManagerFrame
    if not manager or not manager:IsInitialized() or not manager:CanEnterEditMode() then
        return false, "WoW’s Edit Mode is not available right now."
    end
    if manager:IsEditModeActive() then
        return false, "Close Edit Mode before changing layouts here."
    end
    return true
end

local function setAnchor(system, point, relativeTo, relativePoint, x, y)
    system.anchorInfo = {
        point = point,
        relativeTo = relativeTo,
        relativePoint = relativePoint,
        offsetX = x,
        offsetY = y,
    }
    system.anchorInfo2 = nil
    system.isInDefaultPosition = false
end

local function setSetting(system, setting, value)
    for _, current in ipairs(system.settings) do
        if current.setting == setting then
            current.value = value
            return
        end
    end
end

local function scaleSetting(system, setting, scale)
    local map = EditModeSettingDisplayInfoManager:GetSystemSettingDisplayInfoMap(system.system)
    local display = map and map[setting]
    if display then
        local percent = display:ClampValue(100 * scale)
        setSetting(system, setting, math.floor(display:ConvertValue(percent, false) + 0.5))
    end
end

local function arrangeDeck(layoutInfo, scale)
    local systems = Enum.EditModeSystem
    local units = Enum.EditModeUnitFrameSystemIndices
    local unitSettings = Enum.EditModeUnitFrameSetting
    local castSettings = Enum.EditModeCastBarSetting
    local barSettings = Enum.EditModeGamepadMainActionBarSetting

    for _, system in ipairs(layoutInfo.systems) do
        if system.system == systems.UnitFrame then
            if system.systemIndex == units.Player then
                setAnchor(system, "TOPLEFT", "UIParent", "TOPLEFT", 22, -58)
                setSetting(system, unitSettings.CastBarUnderneath, 0)
                scaleSetting(system, unitSettings.FrameSize, scale)
            elseif system.systemIndex == units.Target then
                setAnchor(system, "TOPLEFT", "PlayerFrame", "TOPRIGHT", 12, 0)
                scaleSetting(system, unitSettings.FrameSize, scale)
            elseif system.systemIndex == units.Party then
                setAnchor(system, "TOPLEFT", "PlayerFrame", "BOTTOMLEFT", 0, -20)
            end
        elseif system.system == systems.GamepadMainActionBar then
            setAnchor(system, "BOTTOM", "UIParent", "BOTTOM", 0, 65)
            setSetting(system, barSettings.ShowButtonPrompts, 1)
            setSetting(system, barSettings.ShowHighlight, 1)
        elseif system.system == systems.CastBar then
            setAnchor(system, "BOTTOM", "GamepadMainActionBarFrame", "TOP", 0, 14)
            setSetting(system, castSettings.LockToPlayerFrame, 0)
            setSetting(system, castSettings.ShowCastTime, 1)
            scaleSetting(system, castSettings.BarSize, scale)
        elseif system.system == systems.Minimap then
            setAnchor(system, "TOPRIGHT", "UIParent", "TOPRIGHT", -20, -18)
            scaleSetting(system, Enum.EditModeMinimapSetting.Size, scale)
        elseif system.system == systems.ObjectiveTracker then
            -- Follow the map edge when the Gathering view grows.
            setAnchor(system, "TOPRIGHT", "Minimap", "BOTTOMRIGHT", 0, -28)
        elseif system.system == systems.ChatFrame then
            setAnchor(system, "BOTTOMLEFT", "UIParent", "BOTTOMLEFT", 22, 40)
            local chat = Enum.EditModeChatFrameSetting
            setSetting(system, chat.WidthHundreds, 2)
            setSetting(system, chat.WidthTensAndOnes, 70)
            setSetting(system, chat.HeightHundreds, 1)
            setSetting(system, chat.HeightTensAndOnes, 20)
        end
    end
end

function layout.IsActive(character)
    if not character or not character.deckLayoutName or not InputUtil or not InputUtil.IsGamepadUIEnabled() then
        return false
    end
    local layouts, active = getLayouts()
    local current = layouts and layouts[active]
    return current ~= nil and current.layoutName == character.deckLayoutName
        and current.layoutType == Enum.EditModeLayoutType.Character
        and current.interfaceStyle == Enum.InputDeviceInterfaceType.Gamepad
end

function layout.Apply(character, hudScale)
    local allowed, reason = canChangeLayout()
    if not allowed then
        return false, reason
    end

    local layouts, active = getLayouts()
    local current = layouts and layouts[active]
    local style = Enum.InputDeviceInterfaceType.Gamepad
    local kind = Enum.EditModeLayoutType.Character
    if not current or current.interfaceStyle ~= style then
        return false, "WoW’s Gamepad layout is not ready. " .. editModeHelp
    end

    local deckIndex = findLayout(layouts, character.deckLayoutName, kind, style)
    -- A player can delete our layout and give another one the same name.
    if deckIndex and (not character.deckLayoutString or layoutString(layouts[deckIndex]) ~= character.deckLayoutString) then
        deckIndex = nil
    end
    local newLayout = not deckIndex
    local name = character.deckLayoutName
    if newLayout then
        if EditModeManagerFrame:AreLayoutsOfTypeMaxed(kind) then
            return false, "This character has no free Edit Mode layout slots. " .. editModeHelp
        end
        name = layoutName
        local suffix = 1
        while findLayout(layouts, name) do
            suffix = suffix + 1
            name = layoutName .. " " .. suffix
        end
        if not C_EditMode.IsValidLayoutName(name) then
            return false, "WoW did not accept the Deck layout name. " .. editModeHelp
        end
        deckIndex = #layouts + 1
    end

    local deck = CopyTable(layouts[deckIndex] or current)
    deck.layoutName = name
    deck.layoutType = kind
    deck.interfaceStyle = style
    deck.layoutIndex = nil
    arrangeDeck(deck, math.max(0.85, math.min(1.2, tonumber(hudScale) or 1)))
    local expected = layoutString(deck)
    if not expected then
        return false, "WoW could not prepare the Deck layout. " .. editModeHelp
    end
    layouts[deckIndex] = deck

    local ok = pcall(C_EditMode.SaveLayouts, { layouts = layouts, activeLayout = active })
    if not ok then
        return false, "WoW could not save the Deck layout. " .. editModeHelp
    end

    if active ~= deckIndex then
        character.previousLayout = {
            name = current.layoutName,
            kind = current.layoutType,
            style = current.interfaceStyle,
        }
    end
    character.deckLayoutName = name
    character.deckLayoutString = expected
    if newLayout then
        -- Let WoW register the new layout before we check it and select it.
        pcall(C_EditMode.OnLayoutAdded, deckIndex, false, false)
    end

    local savedLayouts, savedActive = getLayouts()
    local savedDeck = savedLayouts and findLayout(savedLayouts, name, kind, style)
    if not savedDeck or layoutString(savedLayouts[savedDeck]) ~= expected then
        return false, "WoW did not confirm the saved Deck layout. " .. editModeHelp
    end
    if savedDeck ~= savedActive or not newLayout then
        pcall(C_EditMode.SetActiveLayout, savedDeck)
    end
    if not layout.IsActive(character) then
        return false, "WoW did not select the Deck layout. " .. editModeHelp
    end
    return true, "Deck layout applied."
end

function layout.Restore(character)
    local allowed, reason = canChangeLayout()
    if not allowed then
        return false, reason
    end
    if not layout.IsActive(character) then
        return true, "The Deck layout is not active."
    end

    local layouts = getLayouts()
    local previous = character.previousLayout
    local index = layouts and previous and findLayout(layouts, previous.name, previous.kind, previous.style)
    if not index then
        return false, "The previous layout could not be found. " .. editModeHelp
    end
    pcall(C_EditMode.SetActiveLayout, index)
    local updated, active = getLayouts()
    local selected = updated and active and findLayout(updated, previous.name, previous.kind, previous.style)
    if not selected or selected ~= active then
        return false, "WoW did not restore the previous layout. " .. editModeHelp
    end
    character.previousLayout = nil
    return true, "Previous layout restored."
end
