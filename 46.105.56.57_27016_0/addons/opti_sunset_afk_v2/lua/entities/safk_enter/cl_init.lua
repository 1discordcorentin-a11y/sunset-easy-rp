-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/entities/safk_enter/cl_init.lua
include('shared.lua')

-- Même style que le PNJ Marketplace / Boutique (boîte navy + titre orange)
surface.CreateFont("AFK_NPC_Title", { font = "Tahoma", size = 42, weight = 900, extended = true, antialias = true })
surface.CreateFont("AFK_NPC_Sub",   { font = "Tahoma", size = 24, weight = 600, extended = true, antialias = true })

local cNavy = Color(21, 26, 51, 235)
local cOr   = Color(255, 177, 85)
local cTxt  = Color(238, 240, 255, 235)

function ENT:Draw()

	self:DrawModel()

	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:GetPos():DistToSqr(self:GetPos()) > (700 * 700) then return end

	local vecPos = self:GetPos() + self:GetUp() * 82
	local angPos = Angle(0, ply:EyeAngles().y - 90, 90)

	cam.Start3D2D(vecPos, angPos, 0.1)
		local w, h = 540, 124
		draw.RoundedBox(18, -w / 2, -h / 2, w, h, cNavy)
		draw.SimpleText("ZONE AFK", "AFK_NPC_Title", 0, -h / 2 + 40, cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Gagne des Suncoins pour la Boutique !", "AFK_NPC_Sub", 0, -h / 2 + 86, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()

end

