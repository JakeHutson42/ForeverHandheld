local _, addon = ...

local settings = {}
addon.settings = settings

local WHITE = "Interface\\Buttons\\WHITE8X8"
local CHARCOAL = { 0.125, 0.149, 0.165 }
local SILVER = { 0.64, 0.64, 0.61 }
local PARCHMENT = { 0.84, 0.74, 0.56 }
local IVORY = { 0.94, 0.90, 0.81 }
local INK = { 0.16, 0.13, 0.10 }
local AMBER = { 0.88, 0.73, 0.41 }

local panel, welcome, title, status
local intro, rail, display, actionBars, footer
local modeButton, scaleValue, mapButton, gryphonButton
local tabs, introButtons, pageButtons, focusedButton
local currentPage = 1
local showingIntro = false
local controlsHint = "Esc to close"

local function Skin(frame, background)
    frame:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    frame:SetBackdropColor(unpack(background))
    frame:SetBackdropBorderColor(unpack(SILVER))
end

local function Label(parent, value, template, color)
    local label = parent:CreateFontString(nil, "OVERLAY", template)
    label:SetTextColor(unpack(color))
    label:SetText(value)
    label:SetJustifyH("LEFT")
    return label
end

local function Button(parent, value, width, action)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width, 32)
    Skin(button, CHARCOAL)

    local label = Label(button, value, "GameFontNormal", IVORY)
    label:SetPoint("CENTER")
    button:SetFontString(label)
    button:SetScript("OnClick", action)
    return button
end

local function Focus(button)
    if focusedButton then
        focusedButton:SetBackdropBorderColor(unpack(SILVER))
    end
    focusedButton = button
    if button then
        button:SetBackdropBorderColor(unpack(AMBER))
        if button.page then
            local top = (button.page - 1) * 37
            local scroll = rail:GetVerticalScroll()
            if top < scroll then
                rail:SetVerticalScroll(top)
            elseif top + 32 > scroll + rail:GetHeight() then
                rail:SetVerticalScroll(top + 32 - rail:GetHeight())
            end
        end
    end
end

local function OpenPage(index)
    currentPage = index
    display:SetShown(index == 1)
    actionBars:SetShown(index == 2)
    for tabIndex, tab in ipairs(tabs) do
        tab:GetFontString():SetTextColor(unpack(tabIndex == index and AMBER or IVORY))
    end
    Focus(pageButtons[index][1])
end

local function Run(action, ...)
    local ok, message = action(...)
    status:SetText(message or controlsHint)
    settings.Refresh()
    return ok
end

local function Close()
    if showingIntro then
        addon.DismissWelcome()
    end
    panel:Hide()
end

local function ChangeScale(amount)
    local percent = math.floor(addon.GetOptions().hudScale * 100 + 0.5) + amount
    Run(addon.SetOption, "hudScale", math.max(85, math.min(120, percent)) / 100)
end

local function HandleGamepad(_, button)
    if button == "PAD2" then
        Close()
        return false
    end
    if button == "PAD1" and focusedButton then
        focusedButton:Click()
        return false
    end

    local onTab = not showingIntro and focusedButton and focusedButton.page ~= nil
    if not showingIntro and button == "PADDLEFT" then
        Focus(tabs[currentPage])
        return false
    end
    if onTab and button == "PADDRIGHT" then
        focusedButton:Click()
        return false
    end

    local direction
    if button == "PADDUP" or (showingIntro and button == "PADDLEFT") then
        direction = -1
    elseif button == "PADDDOWN" or (showingIntro and button == "PADDRIGHT") then
        direction = 1
    else
        return true
    end

    local controls = showingIntro and introButtons or (onTab and tabs or pageButtons[currentPage])
    for index, control in ipairs(controls) do
        if control == focusedButton then
            Focus(controls[math.max(1, math.min(#controls, index + direction))])
            return false
        end
    end
    return true
end

local function BuildPanel()
    panel = CreateFrame("Frame", "ForeverHandheldSettingsFrame", UIParent, "BackdropTemplate")
    panel:SetSize(520, 372)
    panel:SetPoint("LEFT", UIParent, "LEFT", 18, 30)
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:Hide()
    Skin(panel, CHARCOAL)

    -- This frame receives menu input only while it is shown.
    if panel.EnableGamePadButton and pcall(panel.EnableGamePadButton, panel, true) then
        panel:SetScript("OnGamePadButtonDown", HandleGamepad)
        controlsHint = "D-pad to move    A to select    B to close"
    end
    panel:EnableKeyboard(true)
    panel:SetScript("OnKeyDown", function(self, key)
        if InCombatLockdown() then
            return
        end
        self:SetPropagateKeyboardInput(key ~= "ESCAPE")
        if key == "ESCAPE" then
            Close()
        end
    end)

    title = Label(panel, "Forever Handheld", "GameFontHighlightLarge", IVORY)
    title:SetPoint("TOPLEFT", 16, -14)
    local closeButton = Button(panel, "Close", 60, Close)
    closeButton:SetPoint("TOPRIGHT", -12, -7)
    status = Label(panel, "", "GameFontHighlight", IVORY)
    status:SetPoint("BOTTOMLEFT", 16, 13)
    status:SetWidth(488)
    status:SetJustifyV("BOTTOM")

    intro = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    intro:SetPoint("TOPLEFT", 12, -48)
    intro:SetPoint("BOTTOMRIGHT", -12, 62)
    Skin(intro, PARCHMENT)

    local introduction = Label(intro, "Set up your Deck", "GameFontHighlightLarge", INK)
    introduction:SetPoint("TOPLEFT", 18, -19)
    local copy = Label(intro, "Apply a handheld layout for Questing and Gathering. Turn on WoW's Gamepad mode first. You can restore your previous layout from these settings.", "GameFontHighlight", INK)
    copy:SetPoint("TOPLEFT", introduction, "BOTTOMLEFT", 0, -14)
    copy:SetWidth(460)
    copy:SetSpacing(4)

    local preview = CreateFrame("Frame", nil, intro, "BackdropTemplate")
    preview:SetPoint("TOPLEFT", 18, -108)
    preview:SetPoint("BOTTOMRIGHT", -18, 62)
    Skin(preview, CHARCOAL)
    Label(preview, "Player and party", "GameFontNormalSmall", IVORY):SetPoint("TOPLEFT", 10, -9)
    Label(preview, "Map and quests", "GameFontNormalSmall", IVORY):SetPoint("TOPRIGHT", -10, -9)
    Label(preview, "Native action bars", "GameFontNormalSmall", IVORY):SetPoint("BOTTOM", 0, 9)

    local start = Button(intro, "Apply Deck Layout", 154, function()
        if Run(addon.ApplyLayout) then
            Close()
        end
    end)
    start:SetPoint("BOTTOMLEFT", 18, 20)
    local later = Button(intro, "Later", 76, Close)
    later:SetPoint("LEFT", start, "RIGHT", 8, 0)
    introButtons = { start, later }

    rail = CreateFrame("ScrollFrame", nil, panel)
    rail:SetPoint("TOPLEFT", 12, -48)
    rail:SetSize(112, 232)
    rail:EnableMouseWheel(true)
    rail:SetScript("OnMouseWheel", function(self, delta)
        local offset = self:GetVerticalScroll() - delta * 37
        self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScrollRange(), offset)))
    end)

    local categories = { "Display", "Action Bars" }
    local tabList = CreateFrame("Frame", nil, rail)
    tabList:SetSize(112, math.max(232, #categories * 37 - 5))
    rail:SetScrollChild(tabList)
    tabs = {}
    for index, category in ipairs(categories) do
        local tab = Button(tabList, category, 112, function(self) OpenPage(self.page) end)
        tab.page = index
        tab:SetPoint("TOPLEFT", 0, -(index - 1) * 37)
        tabs[index] = tab
    end

    display = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    display:SetPoint("TOPLEFT", rail, "TOPRIGHT", 8, 0)
    display:SetPoint("BOTTOMRIGHT", -12, 90)
    Skin(display, PARCHMENT)

    local modeLabel = Label(display, "Mode", "GameFontHighlight", INK)
    modeLabel:SetPoint("TOPLEFT", 16, -24)
    modeButton = Button(display, "Questing", 113, function()
        local mode = addon.GetOptions().mode == "questing" and "gathering" or "questing"
        Run(addon.SetOption, "mode", mode)
    end)
    modeButton:SetPoint("TOPRIGHT", -16, -14)

    local scaleLabel = Label(display, "HUD Scale", "GameFontHighlight", INK)
    scaleLabel:SetPoint("TOPLEFT", modeLabel, "BOTTOMLEFT", 0, -38)
    local smaller = Button(display, "-", 30, function()
        ChangeScale(-5)
    end)
    smaller:SetPoint("TOPLEFT", display, "TOPRIGHT", -129, -64)
    local larger = Button(display, "+", 30, function()
        ChangeScale(5)
    end)
    larger:SetPoint("TOPRIGHT", -16, -64)
    scaleValue = Label(display, "100%", "GameFontHighlight", INK)
    scaleValue:SetPoint("CENTER", smaller, "RIGHT", 25, 0)

    local mapLabel = Label(display, "Minimap Shape", "GameFontHighlight", INK)
    mapLabel:SetPoint("TOPLEFT", modeLabel, "TOPLEFT", 0, -100)
    mapButton = Button(display, "Round", 113, function()
        local shape = addon.GetOptions().mapShape == "round" and "square" or "round"
        Run(addon.SetOption, "mapShape", shape)
    end)
    mapButton:SetPoint("TOPRIGHT", -16, -114)

    actionBars = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    actionBars:SetAllPoints(display)
    Skin(actionBars, PARCHMENT)
    local artLabel = Label(actionBars, "Show Gryphons", "GameFontHighlight", INK)
    artLabel:SetPoint("TOPLEFT", 16, -24)
    gryphonButton = Button(actionBars, "Off", 113, function()
        Run(addon.SetOption, "showGryphons", not addon.GetOptions().showGryphons)
    end)
    gryphonButton:SetPoint("TOPRIGHT", -16, -14)
    local barHint = Label(actionBars, "Action groups and bindings follow WoW's Gamepad settings.", "GameFontHighlight", INK)
    barHint:SetPoint("TOPLEFT", 16, -69)
    barHint:SetWidth(344)

    footer = CreateFrame("Frame", nil, panel)
    footer:SetPoint("BOTTOMLEFT", 132, 48)
    footer:SetSize(376, 32)
    local apply = Button(footer, "Apply Deck Layout", 154, function() Run(addon.ApplyLayout) end)
    apply:SetPoint("LEFT")
    local restore = Button(footer, "Restore Previous Layout", 175, function() Run(addon.RestoreLayout) end)
    restore:SetPoint("LEFT", apply, "RIGHT", 8, 0)
    pageButtons = {
        { modeButton, smaller, larger, mapButton, apply, restore },
        { gryphonButton, apply, restore },
    }
end

function settings.Refresh()
    if not panel or not panel:IsShown() then
        return
    end
    local options = addon.GetOptions()
    modeButton:SetText(options.mode == "gathering" and "Gathering" or "Questing")
    scaleValue:SetText(("%d%%"):format(math.floor(options.hudScale * 100 + 0.5)))
    mapButton:SetText(options.mapShape == "square" and "Square" or "Round")
    gryphonButton:SetText(options.showGryphons and "On" or "Off")
end

function settings.Show(isWelcome)
    if InCombatLockdown() then
        return false, "Open Forever Handheld out of combat."
    end
    if not panel then
        BuildPanel()
    end
    showingIntro = not not isWelcome
    title:SetText(showingIntro and "Forever Handheld" or "Forever Handheld Settings")
    intro:SetShown(showingIntro)
    rail:SetShown(not showingIntro)
    footer:SetShown(not showingIntro)
    status:SetText(controlsHint)
    if showingIntro then
        display:Hide()
        actionBars:Hide()
        Focus(introButtons[1])
    else
        OpenPage(currentPage)
    end
    panel:Show()
    settings.Refresh()
    return true
end

function settings.Hide()
    if panel then
        panel:Hide()
    end
end
