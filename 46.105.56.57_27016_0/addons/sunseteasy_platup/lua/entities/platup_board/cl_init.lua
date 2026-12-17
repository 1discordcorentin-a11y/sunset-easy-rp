-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_board/cl_init.lua
include("shared.lua")

local cTxt = Color(238, 240, 255)
local cMuted = Color(154, 160, 195)
local cAcc = Color(255, 122, 72)
local cAcc2 = Color(255, 177, 85)

function ENT:DrawItems() end

-- Contenu écrit sur la face avant du panneau (face +X du modèle)
local function drawContent(w, h)
    local d = PlateUp.GetDishOfDay()
    if not d then return end
    draw.SimpleText("MENU DU JOUR", "PU_3D_S", 0, -h / 2 + 14, cAcc2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(d.name, "PU_3D_L", 0, -h / 2 + 44, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    local y = -h / 2 + 122
    surface.SetDrawColor(255, 255, 255, 40)
    surface.DrawRect(-w / 2 + 24, y, w - 48, 2)
    y = y + 12

    local tNames = {}
    for _, id in ipairs(d.ingredients) do tNames[#tNames + 1] = PlateUp.ProviderName(id) end
    local sIng = table.concat(tNames, "  •  ")
    -- découpe en 2 lignes maximum
    local tLines = PlateUp.WrapText(sIng, "PU_3D_S", w - 60)
    for i = 1, math.min(#tLines, 3) do
        draw.SimpleText(tLines[i], "PU_3D_S", 0, y, cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + 34
    end

    draw.SimpleText("Clic gauche : livre de recettes", "PU_3D_S", 0, h / 2 - 16, cAcc, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

-- Réglage en direct du texte (console) : platup_board_offset "x y z", platup_board_scale, platup_board_yaw
local cvOffset = CreateClientConVar("platup_board_offset", "1.25 0 55", true, false, "Position du texte du panneau (x y z, repère du modèle, origine au sol)")
local cvScale = CreateClientConVar("platup_board_scale", "0.1", true, false, "Échelle du texte du panneau")
local cvYaw = CreateClientConVar("platup_board_yaw", "0", true, false, "Rotation supplémentaire du texte (degrés autour de la verticale)")

local vTextOffset = Vector(1.25, 0, 55)
local function parseOffset(s)
    local x, y, z = string.match(s or "", "([%-%d%.]+)%s+([%-%d%.]+)%s+([%-%d%.]+)")
    if x then vTextOffset = Vector(tonumber(x) or 1.25, tonumber(y) or 0, tonumber(z) or 55) end
end
parseOffset(cvOffset:GetString())
cvars.AddChangeCallback("platup_board_offset", function(_, _, sNew) parseOffset(sNew) end, "PlateUp_Board")

function ENT:DrawLabel()
    if self.ModelData and self.ModelData.fallback then
        -- bloc de repli : simple étiquette au-dessus
        local pos = self:FloorToWorld(Vector(0, 0, (self.TopZ or 24) + 30))
        PlateUp.Billboard(pos, 0.1, function()
            draw.RoundedBox(16, -220, -170, 440, 170, Color(15, 19, 38, 235))
            drawContent(440, 170)
        end)
        return
    end

    -- texte sur la face avant (+X) : même recette que les keypads (Up +90 puis Right -90)
    local ang = self:GetAngles()
    local fYaw = cvYaw:GetFloat()
    if fYaw ~= 0 then ang:RotateAroundAxis(ang:Up(), fYaw) end
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    local pos = self:FloorToWorld(vTextOffset)
    cam.Start3D2D(pos, ang, math.max(cvScale:GetFloat(), 0.01))
        drawContent(380, 280)
    cam.End3D2D()
end

