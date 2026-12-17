-- oink.industries
-- lua source: addons/gms_ashop/lua/entities/ashop_npc/cl_init.lua
local include = include
local LocalPlayer = LocalPlayer
local Angle = Angle
local cam = cam
local draw = draw

include("shared.lua")

-- Même style que le PNJ Marketplace / Zone GF (boîte navy + titre orange)
surface.CreateFont("Ashop_NPC_Title", { font = "Tahoma", size = 42, weight = 900, extended = true, antialias = true })
surface.CreateFont("Ashop_NPC_Sub",   { font = "Tahoma", size = 24, weight = 600, extended = true, antialias = true })

local cNavy = Color(21, 26, 51, 235)
local cOr   = Color(255, 177, 85)
local cTxt  = Color(238, 240, 255, 235)

function ENT:RenderOverride()
    self:DrawModel()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if ply:EyePos():DistToSqr(self:GetPos()) > (700 * 700) then return end

    local vecPos = self:GetPos() + self:GetUp() * (SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 82) or 82)
    local angPos = Angle(0, ply:EyeAngles().y - 90, 90)

    cam.Start3D2D(vecPos, angPos, 0.1)
        local w, h = 450, 124
        draw.RoundedBox(18, -w / 2, -h / 2, w, h, cNavy)
        draw.SimpleText("BOUTIQUE", "Ashop_NPC_Title", 0, -h / 2 + 40, cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Deviens unique !", "Ashop_NPC_Sub", 0, -h / 2 + 86, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

