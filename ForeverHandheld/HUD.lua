local _, addon = ...

local hud = {}
addon.hud = hud

local SQUARE_MASK = "Interface\\ChatFrame\\ChatFrameBackground"
local GATHERING_MAP_SCALE = 1.18
local gryphons
local squareBorder
local squareMapActive = false
local mapScaleBeforeGathering
local gatheringMapScale

local function RefreshGryphons(show)
    local bar = GamepadMainActionBarFrame
    if show and bar and not gryphons and not InCombatLockdown() then
        local leftAtlas = "ui-hud-actionbar-gryphon-left"
        local rightAtlas = "ui-hud-actionbar-gryphon-right"
        if not C_Texture or not C_Texture.GetAtlasInfo(leftAtlas) or not C_Texture.GetAtlasInfo(rightAtlas) then
            return
        end

        -- Keep the bookends on their own frame so hiding them can't move a button.
        gryphons = CreateFrame("Frame", nil, bar)
        gryphons:SetAllPoints(bar)
        local left = gryphons:CreateTexture(nil, "ARTWORK")
        left:SetAtlas(leftAtlas)
        left:SetSize(74, 46)
        left:SetPoint("RIGHT", gryphons, "LEFT", 40, 0)
        local right = gryphons:CreateTexture(nil, "ARTWORK")
        right:SetAtlas(rightAtlas)
        right:SetSize(74, 46)
        right:SetPoint("LEFT", gryphons, "RIGHT", -40, 0)
    end

    if gryphons then
        gryphons:SetShown(show and bar ~= nil)
    end
end

local function RefreshMapShape(cluster, square)
    if InCombatLockdown() then
        return
    end
    if not square then
        if squareMapActive then
            MinimapCompassTexture:Show()
            cluster:UpdateMinimapConfig()
            squareBorder:Hide()
            squareMapActive = false
        end
        return
    end

    if not cluster.UpdateMinimapConfig or not MinimapCompassTexture then
        return
    end

    if not squareBorder then
        squareBorder = CreateFrame("Frame", nil, Minimap, "BackdropTemplate")
        squareBorder:SetAllPoints(Minimap)
        squareBorder:SetBackdrop({
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 2,
        })
        squareBorder:SetBackdropBorderColor(0.64, 0.62, 0.56, 1)
    end

    Minimap:SetMaskTexture(SQUARE_MASK)
    -- In rotating mode the compass is also the direction pointer.
    MinimapCompassTexture:SetShown(C_CVar.GetCVarBool("rotateMinimap"))
    if MinimapCompassTextureUnderlay then
        MinimapCompassTextureUnderlay:Hide()
    end
    squareBorder:Show()
    squareMapActive = true
end

local function RefreshMapScale(cluster, gathering)
    local container = cluster.MinimapContainer
    if not container or not cluster.SetEditModeScale then
        return
    end
    if InCombatLockdown() and (cluster:IsProtected() or container:IsProtected() or Minimap:IsProtected()) then
        return
    end

    local currentScale = container:GetScale()
    local stillOurScale = gatheringMapScale and math.abs(currentScale - gatheringMapScale) < 0.001
    if gathering then
        if not stillOurScale then
            mapScaleBeforeGathering = currentScale
            gatheringMapScale = currentScale * GATHERING_MAP_SCALE
            cluster:SetEditModeScale(gatheringMapScale)
        end
    elseif mapScaleBeforeGathering then
        -- Edit Mode may already have set the scale after a layout change.
        if stillOurScale then
            cluster:SetEditModeScale(mapScaleBeforeGathering)
        end
        mapScaleBeforeGathering = nil
        gatheringMapScale = nil
    end
end

function hud.Refresh(active, mode, options)
    RefreshGryphons(active and options.showGryphons)

    local cluster = MinimapCluster
    if not cluster or not Minimap then
        return
    end

    -- Another minimap addon can advertise its own map shape.
    local useNativeMap = active and not GetMinimapShape
    RefreshMapShape(cluster, useNativeMap and options.mapShape == "square")
    RefreshMapScale(cluster, useNativeMap and mode == "gathering")
end
