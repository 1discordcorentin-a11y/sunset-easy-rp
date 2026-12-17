-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/entities/rcd_reseller/cl_init.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)

    Étiquette 3D2D au-dessus du PNJ assurance : style Sunset (cadre navy, titre doré, sous-titre).
*/

include("shared.lua")

surface.CreateFont("RCD_NPC_Title", { font = "Tahoma", size = 42, weight = 900, extended = true, antialias = true })
surface.CreateFont("RCD_NPC_Sub",   { font = "Tahoma", size = 24, weight = 600, extended = true, antialias = true })

local cNavy = Color(21, 26, 51, 235)
local cOr   = Color(255, 177, 85)
local cTxt  = Color(238, 240, 255, 235)

function ENT:Draw()
    self:DrawModel()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if ply:EyePos():DistToSqr(self:GetPos()) > (700 * 700) then return end

    local name = RCD.GetNWVariables("rcd_npc_name", self)
    name = string.upper(isstring(name) and name ~= "" and name or "ASSURANCE")
    local sub = RCD.GTResellerSubtitle or ""

    surface.SetFont("RCD_NPC_Title")
    local tw = surface.GetTextSize(name)
    surface.SetFont("RCD_NPC_Sub")
    local sw = surface.GetTextSize(sub)

    local w, h = math.max(450, tw + 90, sw + 70), (sub ~= "" and 124 or 84)

    cam.Start3D2D(self:GetPos() + Vector(0, 0, SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 80) or 80), Angle(0, ply:EyeAngles().y - 90, 90), 0.1)
        draw.RoundedBox(18, -w / 2, -h / 2, w, h, cNavy)
        draw.SimpleText(name, "RCD_NPC_Title", 0, -h / 2 + 40, cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if sub ~= "" then
            draw.SimpleText(sub, "RCD_NPC_Sub", 0, -h / 2 + 86, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end

