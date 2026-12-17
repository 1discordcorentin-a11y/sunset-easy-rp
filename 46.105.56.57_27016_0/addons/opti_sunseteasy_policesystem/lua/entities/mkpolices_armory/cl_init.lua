-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/entities/mkpolices_armory/cl_init.lua
include("shared.lua")

-- Cache des polices 3D2D (évite un appel/format de police à chaque frame)
local tFonts = {}
local function F3D2D(iSize)
	if not tFonts[iSize] then tFonts[iSize] = MKPoliceS:Font3D2D("Bold", iSize) end
	return tFonts[iSize]
end

hook.Add("OnScreenSizeChanged", "MKPoliceS:Armory:FontReset", function()
	tFonts = {}
end)

----------------------------------------------------------------------
-- Portes : s'ouvrent un peu quand un policier utilise l'armoire
----------------------------------------------------------------------
local fAngleOuvert = 40          -- degrés
local fDureeOuvre, fDureeFerme = 0.55, 0.45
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

	if self.iOsG == nil then
		self.iOsG = self:LookupBone("porte_g") or false
		self.iOsD = self:LookupBone("porte_d") or false
	end
	if not self.iOsG or not self.iOsD then return end

	local fAngle = math.Round(fAngleOuvert * Lisse(f), 2)
	if fAngle == self.fAnglePose then return end
	self.fAnglePose = fAngle

	aTmp.p, aTmp.y, aTmp.r = 0, -fAngle, 0
	self:ManipulateBoneAngles(self.iOsG, aTmp)
	aTmp.y = fAngle
	self:ManipulateBoneAngles(self.iOsD, aTmp)

end

function ENT:Initialize()
	-- portes ouvertes : elles depassent du modele ferme
	self:SetRenderBounds(Vector(-10, -26, -36), Vector(17, 26, 56))
end

function ENT:Draw()

	self:AnimerPortes()
	self:DrawModel()

end

function ENT:DrawTranslucent()

	self:DrawModel()

	-- Invite « E » au-dessus de l'armoire, cachée pendant l'ouverture
	local fAlpha = 1 - math.Clamp((self.fOuv or 0) * 4, 0, 1)
	if fAlpha <= 0 then return end

	local vecPos, vecPlayerPos = self:GetPos() + self:GetUp() * 66 + self:GetForward() * 4, LocalPlayer():GetPos()
	if vecPlayerPos:DistToSqr(vecPos) > 200 ^ 2 then return end

	local angPos = self:GetAngles()
	angPos:RotateAroundAxis(angPos:Up(), 90)
	angPos:RotateAroundAxis(angPos:Forward(), 90)

	surface.SetAlphaMultiplier(fAlpha)
	cam.Start3D2D(vecPos, angPos, 0.05)

		draw.RoundedBox(0, -50, -50, 100, 100, color_white)
		draw.SimpleText("E", F3D2D(100), 0, 0, color_black, 1, 1)

		draw.SimpleText("ACCES A L'ARMURIE", F3D2D(50), 0, 100, color_white, 1, 1)

	cam.End3D2D()
	surface.SetAlphaMultiplier(1)

end

----------------------------------------------------------------------
-- Prévenir le serveur dès que le menu de l'armurerie est fermé
-- (le serveur indique au joueur l'armoire qu'il utilise : NW2 "MKArmoire")
----------------------------------------------------------------------
local tSuivi = { e = NULL, bVu = false, fDebut = 0, bEnvoye = false, fProchain = 0 }

hook.Add("Think", "MKPoliceS:Armoire:Fermeture", function()

	local fNow = CurTime()
	if fNow < tSuivi.fProchain then return end
	tSuivi.fProchain = fNow + 0.2

	local pPlayer = LocalPlayer()
	if not IsValid(pPlayer) then return end

	local e = pPlayer:GetNW2Entity("MKArmoire")
	if e ~= tSuivi.e then
		tSuivi.e, tSuivi.bVu, tSuivi.fDebut, tSuivi.bEnvoye = e, false, fNow, false
	end
	if not IsValid(e) or tSuivi.bEnvoye then return end

	local vMenu = MKPoliceS.vWeaponMenu
	if IsValid(vMenu) and not vMenu.bClosing then
		tSuivi.bVu = true
		return
	end

	-- Menu fermé (ou jamais arrivé au bout de 3 s)
	if tSuivi.bVu or fNow - tSuivi.fDebut > 3 then
		tSuivi.bEnvoye = true
		net.Start("MKPoliceS:ArmoireFermee")
		net.SendToServer()
	end

end)

