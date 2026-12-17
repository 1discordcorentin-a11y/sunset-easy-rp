-- oink.industries
-- lua source: addons/opti_gms_vote_maire/lua/entities/npc_mayorvoting/cl_init.lua
include("shared.lua");

function ENT:Initialize ( )	
	self.AutomaticFrameAdvance = true;
end

local DRAW_TEXT_DIST_SQR = 1024 * 1024 --Distance max (au carre) de rendu du texte 3D2D

function ENT:Draw()
	self:DrawModel()

	local pos = self:GetPos()

	--Optimisation: le modele est cull par le moteur, mais le texte 3D2D ne l'est
	--pas et tournait a chaque frame pour chaque joueur, en permanence (le PNJ est
	--permanent sur la map). On ne dessine le texte que de pres, ou il est lisible.
	if EyePos():DistToSqr(pos) > DRAW_TEXT_DIST_SQR then return end

	pos.z = pos.z + (SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 15) or 15)
	local ang = self:GetAngles()

	local title = VOTING.Settings.NPCTitleText
	--Optimisation: le titre est statique, on ne mesure sa largeur qu'une seule
	--fois au lieu d'appeler surface.GetTextSize a chaque frame.
	if self.CachedTitle ~= title then
		surface.SetFont("Bebas40Font")
		self.CachedTitleWidth = surface.GetTextSize(title)
		self.CachedTitle = title
	end
	local tw = self.CachedTitleWidth

	ang:RotateAroundAxis(ang:Forward(), 90)
	local textang = ang

	textang:RotateAroundAxis(textang:Right(), CurTime() * -180)

	cam.Start3D2D(pos + ang:Right() * -30, textang, 0.2)
		draw.WordBox(2, -tw *0.5 + 5, -180, title, "Bebas40Font", VOTING.Theme.ControlColor, color_white)
	cam.End3D2D()
end

