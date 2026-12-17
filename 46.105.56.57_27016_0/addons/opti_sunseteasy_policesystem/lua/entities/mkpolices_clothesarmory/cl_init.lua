-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/entities/mkpolices_clothesarmory/cl_init.lua
include("shared.lua")

-- Cache des polices 3D2D (évite un appel/format de police à chaque frame)
local tFonts = {}
local function F3D2D(iSize)
	if not tFonts[iSize] then tFonts[iSize] = MKPoliceS:Font3D2D("Bold", iSize) end
	return tFonts[iSize]
end

hook.Add("OnScreenSizeChanged", "MKPoliceS:ClothesArmory:FontReset", function()
	tFonts = {}
end)

----------------------------------------------------------------------
-- Portes des 3 casiers : s'ouvrent quand un policier utilise le vestiaire
-- (fermeture du menu suivie par le hook « MKPoliceS:Armoire:Fermeture » de mkpolices_armory)
----------------------------------------------------------------------
local fAngleOuvert = 55          -- degrés
local fDureeOuvre, fDureeFerme = 0.55, 0.45
local tOs = { "porte_1", "porte_2", "porte_3" }
local aTmp = Angle()

local function Lisse(t)
	return t * t * (3 - 2 * t)
end

function ENT:AnimerPortes()

	local bOuverte = self:GetNW2Bool("MKArm_Ouverte", false)
	local fNow = RealTime()
	local fDt = math.min(fNow - (self.fDernier or fNow), 0.1)
	self.fDernier = fNow

	local f = self.fOuv or 0
	if bOuverte then f = math.min(1, f + fDt / fDureeOuvre) else f = math.max(0, f - fDt / fDureeFerme) end
	self.fOuv = f

	if self.tIdOs == nil then
		self.tIdOs = {}
		for _, sOs in ipairs(tOs) do
			local iOs = self:LookupBone(sOs)
			if iOs then self.tIdOs[#self.tIdOs + 1] = iOs end
		end
	end
	if #self.tIdOs == 0 then return end

	local fAngle = math.Round(fAngleOuvert * Lisse(f), 2)
	if fAngle == self.fAnglePose then return end
	self.fAnglePose = fAngle

	aTmp.p, aTmp.y, aTmp.r = 0, fAngle, 0
	for _, iOs in ipairs(self.tIdOs) do
		self:ManipulateBoneAngles(iOs, aTmp)
	end

end

function ENT:Initialize()
	-- portes ouvertes : elles dépassent du modèle fermé
	self:SetRenderBounds(Vector(-10, -26, -37), Vector(28, 26, 63))
end

function ENT:Draw()

	self:AnimerPortes()
    self:DrawModel()

	-- Invite « E » au-dessus du vestiaire, cachée pendant l'ouverture
	local fAlpha = 1 - math.Clamp((self.fOuv or 0) * 4, 0, 1)
	if fAlpha <= 0 then return end

    local vecPos, vecPlayerPos = self:GetPos() + self:GetUp() * 70 + self:GetForward() * 4, LocalPlayer():GetPos()
	if vecPlayerPos:DistToSqr(vecPos) > 200 ^ 2 then return end

	local angPos = self:GetAngles()
	angPos:RotateAroundAxis(angPos:Up(), 90)
	angPos:RotateAroundAxis(angPos:Forward(), 90)

	surface.SetAlphaMultiplier(fAlpha)
	cam.Start3D2D(vecPos, angPos, 0.05)

		draw.RoundedBox(0, -50, -50, 100, 100, color_white)
        draw.SimpleText("E", F3D2D(100), 0, 0, color_black, 1, 1)

        draw.SimpleText("PRENDRE L'EQUIPEMENT", F3D2D(50), 0, 100, color_white, 1, 1)

	cam.End3D2D()
	surface.SetAlphaMultiplier(1)

end

