-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/entities/mkpolices_ammobox/cl_init.lua
include("shared.lua")

-- Cache des polices 3D2D (évite un appel/format de police à chaque frame)
local tFonts = {}
local function F3D2D(iSize)
	if not tFonts[iSize] then tFonts[iSize] = MKPoliceS:Font3D2D("Bold", iSize) end
	return tFonts[iSize]
end

hook.Add("OnScreenSizeChanged", "MKPoliceS:Ammobox:FontReset", function()
	tFonts = {}
end)

-- Couvercle : s'ouvre (tangage negatif) tant que le serveur l'indique ouvert
local aCouv = Angle()
function ENT:AnimerCouvercle()
	local fNow = RealTime()
	local fDt = math.min(fNow - (self.fDernier or fNow), 0.1)
	self.fDernier = fNow
	local bOuvert = self:GetNW2Float("MKMun_Ouvert", 0) > CurTime()
	local f = self.fOuv or 0
	if bOuvert then f = math.min(1, f + fDt / 0.35) else f = math.max(0, f - fDt / 0.4) end
	self.fOuv = f
	if self.iOsCouv == nil then self.iOsCouv = self:LookupBone("couvercle") or false end
	if not self.iOsCouv then return end
	local fAngle = math.Round(-70 * f * f * (3 - 2 * f), 2)
	if fAngle == self.fAnglePose then return end
	self.fAnglePose = fAngle
	aCouv.p = fAngle
	self:ManipulateBoneAngles(self.iOsCouv, aCouv)
end

function ENT:Initialize()
	self:SetRenderBounds(Vector(-18, -30, -17), Vector(17, 30, 40))
end

function ENT:Draw()

    self:AnimerCouvercle()
    self:DrawModel()

    local vecPos, vecPlayerPos = self:GetPos() + self:GetUp() * 30, LocalPlayer():GetPos()
	if vecPlayerPos:DistToSqr(vecPos) > 200 ^ 2 then return end

	local angPos = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	cam.Start3D2D(vecPos, angPos, 0.05)
	
		draw.RoundedBox(0, -50, -50, 100, 100, color_white)
        draw.SimpleText("E", F3D2D(100), 0, 0, color_black, 1, 1)

        draw.SimpleText("REMPLIR MUNITIONS", F3D2D(50), 0, 100, color_white, 1, 1)

	cam.End3D2D()

end
