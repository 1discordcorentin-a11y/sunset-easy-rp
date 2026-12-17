-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/entities/sunseteasy_purge_garage/cl_init.lua
include("shared.lua")

-- Panneau « GARAGE » au-dessus de la borne, dessine seulement de pres (moins de 900 unites)
local DIST2 = 900 * 900
local cFond, cTitre, cSous = Color(10, 6, 10, 220), Color(255, 90, 60), Color(230, 220, 230)
local vHaut = Vector(0, 0, 70)

surface.CreateFont("SunsetPurge_Garage3D", { font = "Montserrat Bold", size = 64, weight = 800, extended = true })
surface.CreateFont("SunsetPurge_Garage3DSous", { font = "Montserrat SemiBold", size = 30, weight = 600, extended = true })

function ENT:Draw()
    self:DrawModel()
    local vPos = self:GetPos() + vHaut
    local vOeil = EyePos()
    if vOeil:DistToSqr(vPos) > DIST2 then return end
    -- toujours tourne vers celui qui regarde
    cam.Start3D2D(vPos, Angle(0, (vOeil - vPos):Angle().y + 90, 90), 0.1)
        draw.RoundedBox(12, -200, -60, 400, 120, cFond)
        draw.SimpleText("GARAGE", "SunsetPurge_Garage3D", 0, -18, cTitre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("E : sortir un vehicule", "SunsetPurge_Garage3DSous", 0, 32, cSous, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

