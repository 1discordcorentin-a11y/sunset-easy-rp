-- oink.industries
-- lua source: addons/opti_sunseteasy_calltoaction/lua/sunseteasy_cta/client/cl_render.lua
--[[
    SunsetEasy Call To Action - Rendu Client
    10 styles d'effets + piedestal
    OPTIMISE POUR 100 JOUEURS
]]

local cfg = SCTA.Config.Settings
local colors = SCTA.Config.Colors

SCTA.Models = SCTA.Models or {}

-- ============================================
-- POLICES (utilise les valeurs de config)
-- ============================================

local function CreateFonts()
    surface.CreateFont("SCTA_Title3D", {
        font = "Arial",
        size = cfg.TitleSize or 60,
        weight = 700,
        antialias = true,
    })

    surface.CreateFont("SCTA_Desc3D", {
        font = "Arial",
        size = cfg.DescriptionSize or 40,
        weight = 500,
        antialias = true,
    })

    surface.CreateFont("SCTA_Hint3D", {
        font = "Arial",
        size = cfg.HintSize or 36,
        weight = 600,
        antialias = true,
    })
end

CreateFonts()

-- ============================================
-- MATERIAUX (cache)
-- ============================================

local matCircle = Material("effects/select_ring")
local matGlow = Material("sprites/glow04_noz")
local matBeam = Material("effects/lamp_beam")
local matFlare = Material("sprites/light_glow02_add")
local matSoft = Material("particle/particle_glow_05_addnofog")
local matLaser = Material("trails/laser")
local matPhysBeam = Material("sprites/physbeam")
local matWhite = Material("vgui/white")

-- ============================================
-- CACHE OPTIMISATION
-- ============================================

local cachedTime = 0
local cachedPulse = {}

-- Couleurs constantes hoistees (evite une realloc par frame)
local style9BeamColors = { Color(255, 0, 0), Color(255, 255, 0), Color(0, 255, 0), Color(0, 0, 255) }
local STYLE6_RING = Color(255, 100, 0)
local STYLE6_BEAM = Color(255, 150, 50)
local STYLE8_RING = Color(100, 150, 255)
local STYLE8_BOLT = Color(150, 200, 255)
local STYLE8_BEAM = Color(100, 150, 255)

local function UpdateCache()
    cachedTime = CurTime()
    cachedPulse[2] = (math.sin(cachedTime * 2) + 1) / 2
    cachedPulse[3] = (math.sin(cachedTime * 3) + 1) / 2
    cachedPulse[4] = (math.sin(cachedTime * 4) + 1) / 2
end

-- ============================================
-- INITIALISATION DES MODÈLES
-- ============================================

local function InitializeModels()
    for _, mdl in pairs(SCTA.Models) do
        if IsValid(mdl) then mdl:Remove() end
    end
    SCTA.Models = {}
    
    for _, product in ipairs(SCTA.Config.Products) do
        if product.model and product.model ~= "" then
            local mdl = ClientsideModel(product.model)
            if IsValid(mdl) then
                mdl:SetNoDraw(true)
                mdl:SetModelScale(product.modelScale or 1)
                SCTA.Models[product.id] = mdl
            end
        end
    end
    
    CreateFonts()
end

hook.Add("InitPostEntity", "SCTA_InitModels", InitializeModels)
if LocalPlayer() and IsValid(LocalPlayer()) then
    timer.Simple(0.5, InitializeModels)
end

-- ============================================
-- FONCTIONS UTILITAIRES
-- ============================================

local function Pulse(speed)
    return cachedPulse[speed] or 0.5
end

local function HSVToColor(h, s, v, a)
    local c = v * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    local r, g, b = 0, 0, 0
    
    if h < 60 then r, g, b = c, x, 0
    elseif h < 120 then r, g, b = x, c, 0
    elseif h < 180 then r, g, b = 0, c, x
    elseif h < 240 then r, g, b = 0, x, c
    elseif h < 300 then r, g, b = x, 0, c
    else r, g, b = c, 0, x end
    
    return Color((r + m) * 255, (g + m) * 255, (b + m) * 255, a or 255)
end

-- ============================================
-- PIEDESTAL (OPTIMISE)
-- ============================================

-- Couleurs constantes du piedestal (hoistees : plus d'allocation par frame)
local PED_DEFAULT = Color(40, 40, 40, 250)
local PED_S9      = Color(30, 25, 15, 250)
local PED_S7      = Color(25, 15, 35, 250)
local PED_S5      = Color(15, 20, 35, 250)
local PED_S3      = Color(15, 30, 20, 250)

local function DrawPedestal(pos, color, style)
    local radius = cfg.GroundCircleRadius * 0.2
    local segments = 16

    local pedestalColor = PED_DEFAULT
    if style >= 9 then
        pedestalColor = PED_S9
    elseif style >= 7 then
        pedestalColor = PED_S7
    elseif style >= 5 then
        pedestalColor = PED_S5
    elseif style >= 3 then
        pedestalColor = PED_S3
    end
    
    local topHeight = 2
    
    render.SetMaterial(matWhite)
    for i = 1, segments do
        local angle1 = ((i - 1) / segments) * math.pi * 2
        local angle2 = (i / segments) * math.pi * 2
        
        render.DrawQuad(
            pos + Vector(0, 0, topHeight),
            pos + Vector(math.cos(angle1) * radius, math.sin(angle1) * radius, topHeight),
            pos + Vector(math.cos(angle2) * radius, math.sin(angle2) * radius, topHeight),
            pos + Vector(0, 0, topHeight),
            pedestalColor
        )
    end
    
    render.SetMaterial(matLaser)
    for i = 1, segments do
        local angle1 = ((i - 1) / segments) * math.pi * 2
        local angle2 = (i / segments) * math.pi * 2
        local p1 = pos + Vector(math.cos(angle1) * radius, math.sin(angle1) * radius, topHeight)
        local p2 = pos + Vector(math.cos(angle2) * radius, math.sin(angle2) * radius, topHeight)
        render.DrawBeam(p1, p2, 2, 0, 1, color)
    end
end

-- ============================================
-- STYLES (OPTIMISES)
-- ============================================

local function DrawStyle1(pos, color)
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), cfg.GroundCircleRadius * 1.5, cfg.GroundCircleRadius * 1.5, ColorAlpha(color, 100), 0)
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 25, 0, 1, ColorAlpha(color, 60))
end

local function DrawStyle2(pos, color)
    local radius = cfg.GroundCircleRadius
    local pulse = 0.8 + Pulse(3) * 0.4
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.5 * pulse, radius * 1.5 * pulse, ColorAlpha(color, 130), cachedTime * 10)
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 20 + pulse * 15, 0, 1, ColorAlpha(color, 90))
end

local function DrawStyle3(pos, color, colorSecondary)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.8, radius * 1.8, ColorAlpha(color, 100), cachedTime * 30)
    render.DrawQuadEasy(pos + Vector(0,0,10), Vector(0,0,1), radius * 1.3, radius * 1.3, ColorAlpha(colorSecondary, 120), -cachedTime * 45)
    
    render.SetMaterial(matBeam)
    local twist = math.sin(cachedTime * 2) * 15
    render.DrawBeam(pos + Vector(twist, 0, 10), pos + Vector(-twist, 0, cfg.FlairHeight), 20, 0, 1, ColorAlpha(color, 70))
    render.DrawBeam(pos + Vector(-twist, 0, 10), pos + Vector(twist, 0, cfg.FlairHeight), 20, 0, 1, ColorAlpha(colorSecondary, 70))
end

local function DrawStyle4(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.5, radius * 1.5, ColorAlpha(color, 80), cachedTime * 20)
    
    render.SetMaterial(matGlow)
    for i = 1, 10 do
        local t = (cachedTime * 0.5 + i * 0.1) % 1
        local height = t * cfg.FlairHeight * 0.8
        local spiralRadius = radius * 0.5 * (1 - t * 0.5)
        local angle = t * math.pi * 6 + cachedTime * 2
        
        render.DrawSprite(Vector(pos.x + math.cos(angle) * spiralRadius, pos.y + math.sin(angle) * spiralRadius, pos.z + 15 + height), 20 * (1 - t * 0.7), 20 * (1 - t * 0.7), ColorAlpha(color, 255 * (1 - t)))
    end
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 15, 0, 1, ColorAlpha(color, 50))
end

local function DrawStyle5(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matLaser)
    for i = 1, 6 do
        local angle1 = math.rad(i * 60 + cachedTime * 20)
        local angle2 = math.rad((i + 1) * 60 + cachedTime * 20)
        local p1 = pos + Vector(math.cos(angle1) * radius, math.sin(angle1) * radius, 10)
        local p2 = pos + Vector(math.cos(angle2) * radius, math.sin(angle2) * radius, 10)
        render.DrawBeam(p1, p2, 8, 0, 1, ColorAlpha(color, 200))
    end
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0, 0, 10), pos + Vector(0, 0, cfg.FlairHeight), 18, 0, 1, ColorAlpha(color, 80))
end

local function DrawStyle6(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.8, radius * 1.8, ColorAlpha(STYLE6_RING, 120), cachedTime * 40)

    render.SetMaterial(matSoft)
    for i = 1, 8 do
        local t = (cachedTime * 1.5 + i * 0.125) % 1
        local height = t * 150
        local wobble = math.sin(cachedTime * 8 + i * 2) * (15 - t * 10)
        local randX = math.sin(i * 1.3) * radius * 0.4
        local randY = math.cos(i * 1.7) * radius * 0.4
        
        render.DrawSprite(Vector(pos.x + randX + wobble, pos.y + randY, pos.z + 10 + height), 40 * (1 - t * 0.6), 40 * (1 - t * 0.6), Color(255, 100 + t * 155, 0, 200 * (1 - t)))
    end
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 35, 0, 1, ColorAlpha(STYLE6_BEAM, 40))
end

local function DrawStyle7(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    for i = 1, 3 do
        local ringRadius = radius * (0.5 + i * 0.3)
        local dir = (i % 2 == 0) and 1 or -1
        render.DrawQuadEasy(pos + Vector(0,0, 8 + i), Vector(0,0,1), ringRadius * 2, ringRadius * 2, ColorAlpha(color, 75), cachedTime * 40 * dir)
    end
    
    render.SetMaterial(matGlow)
    for i = 1, 12 do
        local t = (cachedTime * 0.8 + i * 0.083) % 1
        local height = t * cfg.FlairHeight * 0.6
        local spiralRadius = radius * (1 - t * 0.8)
        local angle = t * math.pi * 8 + i
        
        render.DrawSprite(Vector(pos.x + math.cos(angle) * spiralRadius, pos.y + math.sin(angle) * spiralRadius, pos.z + 15 + height), 18 * (1 - t * 0.5), 18 * (1 - t * 0.5), ColorAlpha(color, 220 * (1 - t * 0.5)))
    end
    
    render.SetMaterial(matFlare)
    render.DrawSprite(pos + Vector(0, 0, 12), 60, 60, Color(0, 0, 0, 180))
    render.DrawSprite(pos + Vector(0, 0, 14), 90, 90, ColorAlpha(color, 120))
end

local function DrawStyle8(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.6, radius * 1.6, ColorAlpha(STYLE8_RING, 120), cachedTime * 50)

    render.SetMaterial(matPhysBeam)
    for i = 1, 3 do
        local startAngle = cachedTime * 2 + i * 2.094
        local startPos = pos + Vector(math.cos(startAngle) * radius * 0.8, math.sin(startAngle) * radius * 0.8, 10)
        local endPos = pos + Vector(math.sin(startAngle) * 10, math.cos(startAngle) * 10, 10 + 100 + i * 30)
        render.DrawBeam(startPos, endPos, 6, 0, 1, ColorAlpha(STYLE8_BOLT, 200))
    end

    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 25, 0, 1, ColorAlpha(STYLE8_BEAM, 60))
end

local function DrawStyle9(pos, color)
    local radius = cfg.GroundCircleRadius
    local hue = (cachedTime * 50) % 360
    local rainbowColor = HSVToColor(hue, 1, 1)
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 2, radius * 2, ColorAlpha(rainbowColor, 120), cachedTime * 30)
    
    render.SetMaterial(matBeam)
    for i, beamColor in ipairs(style9BeamColors) do
        local angle = cachedTime * 1.5 + (i - 1) * 1.57
        local offX = math.cos(angle) * 20
        local offY = math.sin(angle) * 20
        render.DrawBeam(pos + Vector(offX, offY, 10), pos + Vector(offX * 2, offY * 2, cfg.FlairHeight), 18, 0, 1, ColorAlpha(beamColor, 90))
    end
    
    render.SetMaterial(matFlare)
    render.DrawSprite(pos + Vector(0, 0, 15), 120, 120, ColorAlpha(rainbowColor, 80))
end

local function DrawStyle10(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    for i = 1, 2 do
        local ringRadius = radius * (0.6 + i * 0.4)
        render.DrawQuadEasy(pos + Vector(0,0, 7 + i), Vector(0,0,1), ringRadius * 2, ringRadius * 2, ColorAlpha(Color(100, 50, 200), 70), cachedTime * (20 + i * 15))
    end
    
    render.SetMaterial(matGlow)
    for i = 1, 15 do
        local orbitSpeed = 0.3 + (i % 5) * 0.1
        local orbitRadius = radius * (0.3 + (i % 7) * 0.15)
        local orbitHeight = 15 + (i % 10) * 20
        local angle = cachedTime * orbitSpeed + i * 0.5
        
        local twinkle = 0.7 + math.sin(cachedTime * 5 + i * 2) * 0.3
        render.DrawSprite(Vector(pos.x + math.cos(angle) * orbitRadius, pos.y + math.sin(angle) * orbitRadius, pos.z + orbitHeight), (8 + (i % 4) * 4) * twinkle, (8 + (i % 4) * 4) * twinkle, Color(255, 255, 255, 255 * twinkle))
    end
    
    render.SetMaterial(matBeam)
    local cosmicHue = (cachedTime * 30) % 360
    local cosmicColor = HSVToColor(cosmicHue, 0.7, 1)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 40, 0, 1, ColorAlpha(cosmicColor, 50))
    
    render.SetMaterial(matFlare)
    render.DrawSprite(pos + Vector(0, 0, 18), 80 * (0.8 + Pulse(2) * 0.4), 80 * (0.8 + Pulse(2) * 0.4), ColorAlpha(Color(200, 100, 255), 120))
end

SCTA.StyleFunctions = {
    [1] = DrawStyle1, [2] = DrawStyle2, [3] = DrawStyle3, [4] = DrawStyle4, [5] = DrawStyle5,
    [6] = DrawStyle6, [7] = DrawStyle7, [8] = DrawStyle8, [9] = DrawStyle9, [10] = DrawStyle10,
}

-- ============================================
-- RENDU DU MODÈLE FLOTTANT
-- ============================================

local function DrawFloatingModel(product, pos)
    local mdl = SCTA.Models[product.id]
    if not IsValid(mdl) then return end
    
    local floatOffset = math.sin(cachedTime * cfg.FloatSpeed) * cfg.FloatAmplitude
    local modelPos = pos + Vector(0, 0, cfg.ModelHeight + floatOffset)
    
    mdl:SetPos(modelPos)
    mdl:SetAngles(Angle(0, cachedTime * cfg.RotationSpeed, 0))
    mdl:SetupBones()
    mdl:DrawModel()
end

-- ============================================
-- RENDU TEXTE 3D2D
-- ============================================

local function DrawText3D(product, pos, dist)
    local floatOffset = math.sin(cachedTime * cfg.FloatSpeed) * cfg.FloatAmplitude
    local textPos = pos + Vector(0, 0, cfg.ModelHeight + floatOffset + 35)
    
    -- Calcul angle
    local ang = (textPos - EyePos()):GetNormalized():Angle()
    ang = Angle(0, ang.y, 0)
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    
    -- Scale configurable
    local scale = cfg.TextScale or 0.08
    
    local color = product.color or colors.TitleColor
    local buyRadius = cfg.BuyRadius or 100
    
    cam.Start3D2D(textPos, ang, scale)
        -- Titre
        surface.SetFont("SCTA_Title3D")
        local tw, th = surface.GetTextSize(product.title)
        
        surface.SetTextColor(0, 0, 0, 220)
        surface.SetTextPos(-tw / 2 + 2, -50 + 2)
        surface.DrawText(product.title)
        
        surface.SetTextColor(color.r, color.g, color.b, 255)
        surface.SetTextPos(-tw / 2, -50)
        surface.DrawText(product.title)
        
        -- Description
        surface.SetFont("SCTA_Desc3D")
        local dw, dh = surface.GetTextSize(product.description)
        
        surface.SetTextColor(0, 0, 0, 200)
        surface.SetTextPos(-dw / 2 + 2, 20 + 2)
        surface.DrawText(product.description)
        
        surface.SetTextColor(220, 220, 220, 255)
        surface.SetTextPos(-dw / 2, 20)
        surface.DrawText(product.description)
        
        -- "[E] Acheter" seulement si PROCHE (BuyRadius)
        if dist < buyRadius then
            local hint = "[E] Acheter"
            surface.SetFont("SCTA_Hint3D")
            local hw, hh = surface.GetTextSize(hint)
            
            surface.SetTextColor(0, 0, 0, 200)
            surface.SetTextPos(-hw / 2 + 2, 80 + 2)
            surface.DrawText(hint)
            
            local pulse = 180 + Pulse(4) * 75
            surface.SetTextColor(50, 255, 50, pulse)
            surface.SetTextPos(-hw / 2, 80)
            surface.DrawText(hint)
        end
    cam.End3D2D()
end

-- ============================================
-- HOOK DE RENDU PRINCIPAL
-- ============================================

hook.Add("PostDrawTranslucentRenderables", "SCTA_RenderProducts", function(depth, skybox)
    if skybox then return end
    if depth then return end
    
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    UpdateCache()
    
    local plyPos = ply:GetPos()
    local renderDistSqr = cfg.RenderDistance * cfg.RenderDistance

    for _, product in ipairs(SCTA.Config.Products) do
        local pos = product.pos
        local distSqr = plyPos:DistToSqr(pos)

        -- Cull sans racine carree (la majorite des produits sont hors champ)
        if distSqr > renderDistSqr then continue end

        local dist = math.sqrt(distSqr)
        
        local color = product.color or colors.Primary
        local colorSecondary = product.colorSecondary or colors.Secondary
        local style = product.style or 1
        
        if dist < 800 then
            DrawPedestal(pos, color, style)
            local styleFunc = SCTA.StyleFunctions[style]
            if styleFunc then
                if style == 3 then
                    styleFunc(pos, color, colorSecondary)
                else
                    styleFunc(pos, color)
                end
            end
        else
            render.SetMaterial(matBeam)
            render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 25, 0, 1, ColorAlpha(color, 60))
        end
        
        DrawFloatingModel(product, pos)
        DrawText3D(product, pos, dist)
    end
end)

