-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/bobcode.lua
local vector_origin = Vector()

SWEP.ti = 0
SWEP.LastCalcBob = 0
SWEP.tiView = 0
SWEP.LastCalcViewBob = 0
local TAU = math.pi * 2
local rateScaleFac = 2
local rate_up = 6 * rateScaleFac
local scale_up = 0.5
local rate_right = 3 * rateScaleFac
local scale_right = -0.5
local rate_forward_view = 3 * rateScaleFac
local scale_forward_view = 0.35
local rate_right_view = 3 * rateScaleFac
local scale_right_view = -1
local rate_p = 6 * rateScaleFac
local scale_p = 3
local rate_y = 3 * rateScaleFac
local scale_y = 6
local rate_r = 3 * rateScaleFac
local scale_r = -6
local pist_rate = 3 * rateScaleFac
local pist_scale = 9
local rate_clamp = 2 * rateScaleFac
local walkIntensitySmooth, breathIntensitySmooth = 0, 0
local walkRate = 160 / 60 * TAU / 1.085 / 2 * rateScaleFac --steps are at 160bpm at default velocity, then divide that by 60 for per-second, multiply by TAU for trig, divided by default walk rate
local walkVec = Vector()
local ownerVelocity, ownerVelocityMod = Vector(), Vector()
local zVelocity, zVelocitySmooth = 0, 0
local xVelocity, xVelocitySmooth, rightVec = 0, 0, Vector()
local flatVec = Vector(1, 1, 0)
local WalkPos = Vector()
local WalkPosLagged = Vector()
local gunbob_intensity_cvar = GetConVar("cl_tfa_gunbob_intensity")
local gunbob_intensity = 0
SWEP.VMOffsetWalk = Vector(0.5, -0.5, -0.5)
SWEP.footstepTotal = 0
SWEP.footstepTotalTarget = 0
local upVec, riVec, fwVec = Vector(0, 0, 1), Vector(1, 0, 0), Vector(0, 1, 0)

-- SUNSET PERF 30/10/2026 : capture client du 30/10 14h18 : hook PreDrawViewModel TFACalculateViewmodel
-- 212 Ko/s (2,1 Ko par image), surtout WalkBob : chaque terme "axe * a * b * c ..." creait un Vector
-- par multiplication (~45 Vector par image). Les memes multiplications sont faites dans un Vector de
-- travail (bob_tmp:Set(axe) puis :Mul(a), :Mul(b)... : meme arrondi float a chaque etape que
-- Vector * nombre, dans le meme ordre), puis ajoutees a pos comme avant. Les axes ne sont pas modifies.
local bob_tmp = Vector()

local function BobAxe(axe)
	bob_tmp:Set(axe)
	return bob_tmp
end

local function l_Lerp(t, a, b)
	if t <= 0 then return a end
	if t >= 1 then return b end
	return a + (b - a) * t
end

function SWEP:WalkBob(pos, ang, breathIntensity, walkIntensity, rate, ftv)
	local self2 = self:GetTable()
	if not self2.OwnerIsValid(self) then return end
	rate = math.min(rate or 0.5, rate_clamp)
	gunbob_intensity = gunbob_intensity_cvar:GetFloat()

	local ea = self:GetOwner():EyeAngles()
	local up = ang:Up()
	local ri = ang:Right()
	local fw = ang:Forward()
	local upLocal = upVec
	local riLocal = riVec
	local fwLocal = fwVec
	local delta = ftv
	local flip_v = self2.ViewModelFlip and -1 or 1
	--delta = delta * game.GetTimeScale()
	--self2.LastCalcBob = SysTime()
	self2.bobRateCached = rate
	self2.ti = self2.ti + delta * rate

	if self2.SprintStyle == nil then
		if self:GetStatL("SprintViewModelAngle") and self:GetStatL("SprintViewModelAngle").x > 5 then
			self2.SprintStyle = 1
		else
			self2.SprintStyle = 0
		end
	end

	--preceding calcs
	walkIntensitySmooth = l_Lerp(delta * 10 * rateScaleFac, walkIntensitySmooth, walkIntensity)
	breathIntensitySmooth = l_Lerp(delta * 10 * rateScaleFac, breathIntensitySmooth, breathIntensity)
	walkVec = LerpVector(walkIntensitySmooth, vector_origin, self2.VMOffsetWalk)
	ownerVelocity = self:GetOwner():GetVelocity()
	zVelocity = ownerVelocity.z
	zVelocitySmooth = l_Lerp(delta * 7 * rateScaleFac, zVelocitySmooth, zVelocity)
	-- SUNSET PERF 30/10/2026 : v * flatVec (1, 1, 0) composante par composante, dans des Vector gardes
	-- (ownerVelocityMod) ou deja neufs (ea:Right()) : x * 1, y * 1, z * 0 comme le produit de Vector
	-- (memes valeurs, signe de 0 compris). Ces deux Vector ne servent qu'ici.
	ownerVelocityMod:SetUnpacked(ownerVelocity.x * flatVec.x, ownerVelocity.y * flatVec.y, ownerVelocity.z * flatVec.z)
	ownerVelocityMod:Normalize()
	rightVec = ea:Right()
	rightVec:SetUnpacked(rightVec.x * flatVec.x, rightVec.y * flatVec.y, rightVec.z * flatVec.z)
	rightVec:Normalize()
	xVelocity = ownerVelocity:Length2D() * ownerVelocityMod:Dot(rightVec)
	xVelocitySmooth = l_Lerp(delta * 5 * rateScaleFac, xVelocitySmooth, xVelocity)

	--multipliers
	breathIntensity = breathIntensitySmooth * gunbob_intensity * 1.5
	walkIntensity = walkIntensitySmooth * gunbob_intensity * 1.5

	--breathing / walking while ADS
	local breatheMult2 = math.Clamp((self2.IronSightsProgressUnpredicted2 or self:GetIronSightsProgress()), 0, 1)
	--local breatheMult2 = 0
	local breatheMult1 = 1 - breatheMult2
	--local breatheMult1 = 1

	-- SUNSET PERF 30/10/2026 : pos:Add(axe * a * b * ...) -> BobAxe(axe), :Mul(a), :Mul(b)... (voir en haut)
	local t = BobAxe(riLocal)
	t:Mul(math.sin(self2.ti * walkRate) - math.cos(self2.ti * walkRate))
	t:Mul(flip_v)
	t:Mul(breathIntensity)
	t:Mul(0.2)
	t:Mul(breatheMult1)
	pos:Add(t)

	t = BobAxe(upLocal)
	t:Mul(math.sin(self2.ti * walkRate))
	t:Mul(breathIntensity)
	t:Mul(0.5)
	t:Mul(breatheMult1)
	pos:Add(t)

	t = BobAxe(riLocal)
	t:Mul(math.cos(self2.ti * walkRate / 2))
	t:Mul(flip_v)
	t:Mul(breathIntensity)
	t:Mul(0.6)
	t:Mul(breatheMult2)
	pos:Add(t)

	t = BobAxe(upLocal)
	t:Mul(math.sin(self2.ti * walkRate))
	t:Mul(breathIntensity)
	t:Mul(0.3)
	t:Mul(breatheMult2)
	pos:Add(t)

	--walk anims, danny method because i just can't
	-- SUNSET PERF 30/10/2026 : ownerVelocity est la vitesse lue plus haut dans cette fonction (meme
	-- appel GetVelocity, rien ne la change entre les deux) : un Vector et deux appels C de moins
	self2.walkTI = (self2.walkTI or 0) + delta * 160 / 60 * ownerVelocity:Length2D() / self:GetOwner():GetWalkSpeed()
	WalkPos.x = l_Lerp(delta * 5 * rateScaleFac, WalkPos.x, -math.sin(self2.ti * walkRate * 0.5) * gunbob_intensity * walkIntensity)
	WalkPos.y = l_Lerp(delta * 5 * rateScaleFac, WalkPos.y, math.sin(self2.ti * walkRate) / 1.5 * gunbob_intensity * walkIntensity)
	WalkPosLagged.x = l_Lerp(delta * 5 * rateScaleFac, WalkPosLagged.x, -math.sin((self2.ti * walkRate * 0.5) + math.pi / 3) * gunbob_intensity * walkIntensity)
	WalkPosLagged.y = l_Lerp(delta * 5 * rateScaleFac, WalkPosLagged.y, math.sin(self2.ti * walkRate + math.pi / 3) / 1.5 * gunbob_intensity * walkIntensity)
	t = BobAxe(riLocal)
	t:Mul(WalkPos.x * 0.33)
	pos:Add(t)

	t = BobAxe(upLocal)
	t:Mul(WalkPos.y * 0.25)
	pos:Add(t)

	ang:RotateAroundAxis(ri, -WalkPosLagged.y)
	ang:RotateAroundAxis(up, WalkPosLagged.x)
	ang:RotateAroundAxis(fw, WalkPos.x)

	--constant offset
	t = BobAxe(riLocal)
	t:Mul(walkVec.x)
	t:Mul(flip_v)
	pos:Add(t)

	t = BobAxe(fwLocal)
	t:Mul(walkVec.y)
	pos:Add(t)

	t = BobAxe(upLocal)
	t:Mul(walkVec.z)
	pos:Add(t)

	--jumping
	local trigX = -math.Clamp(zVelocitySmooth / 200, -1, 1) * math.pi / 2
	local jumpIntensity = (3 + math.Clamp(math.abs(zVelocitySmooth) - 100, 0, 200) / 200 * 4) * (1 - (self2.IronSightsProgressUnpredicted or self:GetIronSightsProgress()) * 0.8)

	t = BobAxe(ri)
	t:Mul(math.sin(trigX))
	t:Mul(scale_r)
	t:Mul(0.1)
	t:Mul(jumpIntensity)
	t:Mul(flip_v)
	t:Mul(0.4)
	pos:Add(t)

	-- -up : chaque composante changee de signe (exact), puis les memes produits
	t = BobAxe(up)
	t:Mul(-1)
	t:Mul(math.sin(trigX))
	t:Mul(scale_r)
	t:Mul(0.1)
	t:Mul(jumpIntensity)
	t:Mul(0.4)
	pos:Add(t)
	ang:RotateAroundAxis(ang:Forward(), math.sin(trigX) * scale_r * jumpIntensity * flip_v * 0.4)

	--rolling with horizontal motion
	local xVelocityClamped = xVelocitySmooth

	if math.abs(xVelocityClamped) > 200 then
		local sign = (xVelocityClamped < 0) and -1 or 1
		xVelocityClamped = (math.sqrt((math.abs(xVelocityClamped) - 200) / 50) * 50 + 200) * sign
	end

	ang:RotateAroundAxis(ang:Forward(), xVelocityClamped * 0.04 * flip_v)

	return pos, ang
end

function SWEP:SprintBob(pos, ang, intensity, origPos, origAng)
	local self2 = self:GetTable()
	if not IsValid(self:GetOwner()) or not gunbob_intensity then return pos, ang end
	local flip_v = self2.ViewModelFlip and -1 or 1

	-- SUNSET PERF 30/10/2026 : appelee 2 fois par image (GetViewModelPosition) : EyeAngles, les 3 axes
	-- de ang et les 3 axes de la vue (jamais lus) faisaient 7 objets par appel, meme sans sprint.
	-- Les axes de ang et la vue ne sont lus que dans la branche "else" ci-dessous, avant toute
	-- modification de ang : lus au debut de cette branche (memes valeurs). Les 3 axes de la vue
	-- (playerUp/Right/Forward) n'etaient lus nulle part : retires.
	local eyeAngles, localUp, localRight, localForward

	intensity = intensity * gunbob_intensity * 1.5
	gunbob_intensity = gunbob_intensity_cvar:GetFloat()

	if intensity > 0.005 then
		if self2.SprintStyle == 1 then
			local intensity3 = math.max(intensity - 0.3, 0) / (1 - 0.3)
			ang:RotateAroundAxis(ang:Up(), math.sin(self2.ti * pist_rate) * pist_scale * intensity3 * 0.33 * 0.75)
			ang:RotateAroundAxis(ang:Forward(), math.sin(self2.ti * pist_rate) * pist_scale * intensity3 * 0.33 * -0.25)
			pos:Add(ang:Forward() * math.sin(self2.ti * pist_rate * 2 + math.pi) * pist_scale * -0.1 * intensity3 * 0.4)
			pos:Add(ang:Right() * math.sin(self2.ti * pist_rate) * pist_scale * 0.15 * intensity3 * 0.33 * 0.2)
		else
			eyeAngles = self:GetOwner():EyeAngles()
			localUp = ang:Up()
			localRight = ang:Right()
			localForward = ang:Forward()

			pos:Add(localUp * math.sin(self2.ti * rate_up + math.pi) * scale_up * intensity * 0.33)
			pos:Add(localRight * math.sin(self2.ti * rate_right) * scale_right * intensity * flip_v * 0.33)
			pos:Add(eyeAngles:Forward() * math.max(math.sin(self2.ti * rate_forward_view), 0) * scale_forward_view * intensity * 0.33)
			pos:Add(eyeAngles:Right() * math.sin(self2.ti * rate_right_view) * scale_right_view * intensity * flip_v * 0.33)

			ang:RotateAroundAxis(localRight, math.sin(self2.ti * rate_p + math.pi) * scale_p * intensity * 0.33)
			pos:Add(-localUp * math.sin(self2.ti * rate_p + math.pi) * scale_p * 0.1 * intensity * 0.33)

			ang:RotateAroundAxis(localUp, math.sin(self2.ti * rate_y) * scale_y * intensity * flip_v * 0.33)
			pos:Add(localRight * math.sin(self2.ti * rate_y) * scale_y * 0.1 * intensity * flip_v * 0.33)

			ang:RotateAroundAxis(localForward, math.sin(self2.ti * rate_r) * scale_r * intensity * flip_v * 0.33)
			pos:Add(localRight * math.sin(self2.ti * rate_r) * scale_r * 0.05 * intensity * flip_v * 0.33)
			pos:Add(localUp * math.sin(self2.ti * rate_r) * scale_r * 0.1 * intensity * 0.33)
		end
	end

	return pos, ang
end

local cv_customgunbob = GetConVar("cl_tfa_gunbob_custom")
local fac, bscale

function SWEP:UpdateEngineBob()
	local self2 = self:GetTable()

	if cv_customgunbob:GetBool() then
		self2.BobScale = 0
		self2.SwayScale = 0

		return
	end

	local isp = self2.IronSightsProgressUnpredicted or self:GetIronSightsProgress()
	local wpr = self2.WalkProgressUnpredicted or self:GetWalkProgress()
	local spr = self:GetSprintProgress()

	fac = gunbob_intensity_cvar:GetFloat() * ((1 - isp) * 0.85 + 0.15)
	bscale = fac

	if spr > 0.005 then
		bscale = bscale * l_Lerp(spr, 1, self2.SprintBobMult)
	elseif wpr > 0.005 then
		bscale = bscale * l_Lerp(wpr, 1, l_Lerp(isp, self2.WalkBobMult, self2.WalkBobMult_Iron or self2.WalkBobMult))
	end

	self2.BobScale = bscale
	self2.SwayScale = fac
end

