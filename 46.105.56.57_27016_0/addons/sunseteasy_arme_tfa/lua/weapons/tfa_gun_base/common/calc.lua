-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/calc.lua
TFA.GUESS_NPC_WALKSPEED = 160

local function l_Lerp(t, a, b) return a + (b - a) * t end
local function l_mathMin(a, b) return (a < b) and a or b end
local function l_mathMax(a, b) return (a > b) and a or b end
local function l_ABS(a) return (a < 0) and -a or a end
local function l_mathClamp(t, a, b)
	if a > b then return b end

	if t > b then
		return b
	end

	if t < a then
		return a
	end

	return t
end

-- SUNSET PERF 24/09/2026 : ces approches exponentielles (variables reseau DT de
-- l'arme) ne se stabilisaient jamais en float32 (~850 ticks de variation apres
-- chaque sprint/marche/saut) -> arme renvoyee a tous les clients presque chaque
-- tick. On fixe la valeur sur la cible quand l'ecart est < 1e-3 (invisible).
local SUNSET_SNAP = 1e-3

local function l_mathApproach(a, b, delta)
	local r

	if a < b then
		r = l_mathMin(a + l_ABS(delta), b)
	else
		r = l_mathMax(a - l_ABS(delta), b)
	end

	if l_ABS(r - b) < SUNSET_SNAP then
		return b
	end

	return r
end

-- SUNSET PERF 24/09/2026 : meme principe pour les decroissances vers 0 (ViewPunch).
local function sunset_snap0(v)
	if l_ABS(v) < SUNSET_SNAP then
		return 0
	end

	return v
end

local sprint_cv = GetConVar("sv_tfa_sprint_enabled")
local sv_tfa_weapon_weight = GetConVar("sv_tfa_weapon_weight")

-- SUNSET PERF 29/10/2026 : TFA_IsWalking est maintenant un champ Lua pose par tfa_hooks.lua
-- (SetupMove, juste avant ce FinishMove). Le NW2 n'est relu que si le champ manque (NPC, ou
-- ancien tfa_hooks.lua pendant l'envoi a chaud) : meme valeur qu'avant dans tous les cas.
local function sunset_marche(ply)
	local marche = ply.TFA_IsWalking

	if marche == nil then
		return ply:GetNW2Bool("TFA_IsWalking")
	end

	return marche
end

-- dit a tfa_hooks.lua qu'il peut arreter d'ecrire le NW2
TFA.SunsetMarcheChamp = true

function SWEP:TFAFinishMove(ply, velocity, movedata)
	local ft = FrameTime()
	local self2 = self:GetTable()
	local isply = ply:IsPlayer()

	if CLIENT then
		self2.LastUnpredictedVelocity = velocity
	end

	local speedmult = Lerp(self:GetIronSightsProgress(), sv_tfa_weapon_weight:GetBool() and self:GetStatL("RegularMoveSpeedMultiplier") or 1, self:GetStatL("AimingDownSightsSpeedMultiplier"))

	-- SUNSET PERF 29/10/2026 : comme CalculateRatios : chaque variable reseau lue une fois,
	-- ecrite seulement si elle change (relue apres ecriture pour l'arrondi float).
	local jr_targ = math.min(math.abs(velocity.z) / 500, 1)
	local ratio = self2.GetJumpRatio(self)
	local v = l_mathApproach(ratio, jr_targ, (jr_targ - ratio) * ft * 20)

	if v ~= ratio then
		self:SetJumpRatio(v)
		ratio = self2.GetJumpRatio(self)
	end

	self2.JumpRatio = ratio
	ratio = self2.GetCrouchingRatio(self)
	v = l_mathApproach(ratio, (self:IsOwnerCrouching()) and 1 or 0, ft / self2.ToCrouchTime)

	if v ~= ratio then
		self:SetCrouchingRatio(v)
		ratio = self2.GetCrouchingRatio(self)
	end

	self2.CrouchingRatio = ratio

	local status = self2.GetStatus(self)
	local oldsprinting, oldwalking = self2.GetSprinting(self), self2.GetWalking(self)
	local vellen = velocity:Length2D()
	local spr

	--if TFA.Enum.ReloadStatus[status] then
	--  self:SetSprinting(false)
	--elseif sprint_cv:GetBool() and not self:GetStatL("AllowSprintAttack", false) and movedata then
	if sprint_cv:GetBool() and not self:GetStatL("AllowSprintAttack", false) and movedata then
		spr = (vellen > ply:GetRunSpeed() * 0.6 * speedmult and movedata:KeyDown(IN_SPEED) and ply:OnGround()) and true or false
	else
		spr = false
	end

	if spr ~= oldsprinting then
		self:SetSprinting(spr)
	end

	local customizing = self2.GetCustomizing(self)
	local walk = (vellen > ((isply and ply:GetWalkSpeed() or TFA.GUESS_NPC_WALKSPEED) * (sv_tfa_weapon_weight:GetBool() and self:GetStatL("RegularMoveSpeedMultiplier", 1) or 1) * .75) and sunset_marche(ply) and ply:OnGround() and not spr and not customizing) and true or false

	if walk ~= oldwalking then
		self:SetWalking(walk)
	end

	self2.walking_updated = oldwalking ~= walk
	self2.sprinting_updated = oldsprinting ~= spr

	if customizing and (self2.GetIronSights(self) or spr or not TFA.Enum.ReadyStatus[status]) then
		self:ToggleCustomize()
		-- ToggleCustomize (et son NetworkVarNotify) peut toucher aux autres variables : relues
		spr = self2.GetSprinting(self)
		walk = self2.GetWalking(self)
	end

	local sprt = spr and 1 or 0
	local walkt = walk and 1 or 0
	local adstransitionspeed = (spr or walk) and 7.5 or 12.5

	local progress = self2.GetSprintProgress(self)
	v = l_mathApproach(progress, sprt, (sprt - progress) * ft * adstransitionspeed)

	if v ~= progress then
		self:SetSprintProgress(v)
	end

	progress = self2.GetWalkProgress(self)
	v = l_mathApproach(progress, walkt, (walkt - progress) * ft * adstransitionspeed)

	if v ~= progress then
		self:SetWalkProgress(v)
	end

	-- SUNSET PERF 24/09/2026 : vitesse arrondie a l'unite (ecart < 0,5 u/s sur ~100-250,
	-- sans effet sur la precision) -> la variable reseau ne change plus a chaque tick.
	-- SUNSET PERF 29/10/2026 : capture du 28/10 : LastVelocity faisait encore ~56 mises a jour/s
	-- recues par chaque joueur (armes des autres). Elle n'est lue que par CalculateConeRecoil,
	-- pour le tireur lui-meme (serveur et prediction) : champ Lua, la variable reseau n'est plus
	-- ecrite. Voir sunset_vitesse plus bas.
	self2.SunsetVitesse = math.floor(vellen + 0.5)
	self2.SunsetVitesseT = CurTime()
	self2.SunsetVitesseN = ply.TFA_NumCommande
end

local sp = game.SinglePlayer()
local sv_tfa_recoil_legacy = GetConVar("sv_tfa_recoil_legacy")

function SWEP:CalculateRatios()
	local owent = self:GetOwner()
	--if not IsValid(owent) or not owent:IsPlayer() then return end
	if not IsValid(owent) then return end

	local self2 = self:GetTable()

	if self2.ratios_calc == nil then
		self2.ratios_calc = true
	end

	local ft = FrameTime()
	local time = CurTime()

	if ft <= 0 then return end

	local is = self2.GetIronSights(self)
	local spr = self2.GetSprinting(self)
	local walk = self2.GetWalking(self)

	local ist = is and 1 or 0
	local sprt = spr and 1 or 0

	local adstransitionspeed
	if is then
		adstransitionspeed = 12.5 / (self:GetStatL("IronSightTime") / 0.3)
	elseif spr or walk then
		adstransitionspeed = 7.5
	else
		adstransitionspeed = 12.5
	end
	adstransitionspeed = math.min(adstransitionspeed, 1000)

	if not owent:IsPlayer() then
		self:TFAFinishMove(owent, owent:GetVelocity())
	end

	-- SUNSET PERF 29/10/2026 : capture du 29/10 midi : ~50 us par arme et par tick, surtout les
	-- variables reseau relues 2-3 fois et reecrites a chaque tick avec la meme valeur (arme au
	-- repos : toutes deja a leur cible). Chaque variable est lue une fois, et n'est ecrite que si
	-- la nouvelle valeur differe : une ecriture identique ne change rien (ni reseau ni valeur, et
	-- aucun NetworkVarNotify sur ces variables). Apres une ecriture, relue (arrondi float) comme
	-- l'original. Meme calcul serveur et joueur (prediction).
	local lastshoottime = self2.GetLastGunFire(self, -1)
	local spreadratio

	if lastshoottime < 0 or time >= (lastshoottime + self2.GetStatL(self, "Primary.SpreadRecoveryDelay")) then
		spreadratio = self2.GetSpreadRatio(self)
		local v = l_mathClamp(spreadratio - self2.GetStatL(self, "Primary.SpreadRecovery") * ft, 1, self2.GetStatL(self, "Primary.SpreadMultiplierMax"))

		if v ~= spreadratio then
			self:SetSpreadRatio(v)
			spreadratio = self2.GetSpreadRatio(self)
		end
	end

	local isprogress = self2.GetIronSightsProgress(self)
	local v = l_mathApproach(isprogress, ist, (ist - isprogress) * ft * adstransitionspeed)

	if v ~= isprogress then
		self:SetIronSightsProgress(v)
		isprogress = self2.GetIronSightsProgress(self)
	end

	local sprintprogress = self2.GetSprintProgress(self)
	local holsterprogress = self2.GetProceduralHolsterProgress(self)
	v = l_mathApproach(holsterprogress, sprt, (sprt - sprintprogress) * ft * self2.ProceduralHolsterTime * 15)

	if v ~= holsterprogress then
		self:SetProceduralHolsterProgress(v)
		holsterprogress = self2.GetProceduralHolsterProgress(self)
	end

	local inspectprogress = self2.GetInspectingProgress(self)
	local inspectt = self2.GetCustomizing(self) and 1 or 0
	v = l_mathApproach(inspectprogress, inspectt, (inspectt - inspectprogress) * ft * 10)

	if v ~= inspectprogress then
		self:SetInspectingProgress(v)
		inspectprogress = self2.GetInspectingProgress(self)
	end

	if self:GetRecoilThink() then
		if self:GetRecoilLoop() then
			-- loop or after loop

			if self:GetRecoilLoopWait() < time then
				self:SetRecoilOutProgress(l_mathMin(1, self:GetRecoilOutProgress() + ft / self2.Primary_TFA.RecoilLUT["out"].cooldown_speed))

				if self:GetRecoilOutProgress() == 1 then
					self:SetRecoilThink(false)
					self:SetRecoilLoop(false)
					self:SetRecoilLoopProgress(0)
					self:SetRecoilInProgress(0)
					self:SetRecoilOutProgress(0)
				end
			end
		else
			-- IN only

			if self:GetRecoilInWait() < time then
				self:SetRecoilInProgress(l_mathMax(0, self:GetRecoilInProgress() - ft / self2.Primary_TFA.RecoilLUT["in"].cooldown_speed))

				if self:GetRecoilInProgress() == 0 then
					self:SetRecoilThink(false)
				end
			end
		end
	end

	if not sv_tfa_recoil_legacy:GetBool() then
		ft = l_mathClamp(ft, 0, 1)
		-- SUNSET PERF 24/09/2026 : sunset_snap0 = fixe a 0 sous 1e-3 (voir en haut du fichier).
		local build = self2.GetViewPunchBuild(self)
		v = sunset_snap0(l_mathMax(0, build - build * ft))

		if v ~= build then
			self:SetViewPunchBuild(v)
			build = self2.GetViewPunchBuild(self)
		end

		build = l_mathMax(0, 4.5 - build)
		ft = ft * build * build

		local punch = self2.GetViewPunchP(self)
		v = sunset_snap0(punch - punch * ft)

		if v ~= punch then
			self:SetViewPunchP(v)
		end

		punch = self2.GetViewPunchY(self)
		v = sunset_snap0(punch - punch * ft)

		if v ~= punch then
			self:SetViewPunchY(v)
		end
	end

	self2.SpreadRatio = spreadratio or self2.GetSpreadRatio(self)
	self2.IronSightsProgress = isprogress
	self2.SprintProgress = sprintprogress
	self2.WalkProgress = self2.GetWalkProgress(self)
	self2.ProceduralHolsterProgress = holsterprogress
	self2.InspectingProgress = inspectprogress

	if sp and CLIENT then
		self2.Inspecting = self:GetCustomizing() --compatibility
	end

	self2.CLIronSightsProgress = isprogress --compatibility
end

SWEP.Primary.IronRecoilMultiplier = 0.5 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchRecoilMultiplier = 0.65 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.JumpRecoilMultiplier = 1.3 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.WallRecoilMultiplier = 1.1 --Multiply recoil by this factor when we're changing state e.g. not completely ironsighted.  This is proportional, not inversely.
SWEP.ChangeStateRecoilMultiplier = 1.3 --Multiply recoil by this factor when we're crouching.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.5 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
SWEP.ChangeStateAccuracyMultiplier = 1.5 --Less is more.  A change of state is when we're in the progress of doing something, like crouching or ironsighting.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.JumpAccuracyMultiplier = 2 --Less is more.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.WalkAccuracyMultiplier = 1.35 --Less is more.  Accuracy * 2 = Half as accurate.  Accuracy * 5 = 1/5 as accurate
SWEP.ToCrouchTime = 0.25

-- SUNSET PERF 29/10/2026 : valeur qu'aurait la variable reseau LastVelocity.
-- - champ pose par TFAFinishMove dans cette commande (meme TFA_NumCommande, voir tfa_hooks.lua)
--   ou dans une commande precedente (heure plus ancienne) : c'est elle ;
-- - sinon le client rejoue sa prediction et TFAFinishMove n'a pas encore tourne pour cette
--   commande : la variable reseau aurait ete remise a la valeur du serveur (vitesse de la
--   commande precedente), qui est aussi la vitesse du joueur remise par le serveur a ce moment ;
-- - jamais pose (arme pas encore tenue depuis l'envoi) : la variable reseau, comme avant.
local function sunset_vitesse(self, self2, owner)
	local t = self2.SunsetVitesseT

	if t == nil then
		return self:GetLastVelocity()
	elseif t < CurTime() or self2.SunsetVitesseN == owner.TFA_NumCommande then
		return self2.SunsetVitesse
	end

	return math.floor(owner:GetVelocity():Length2D() + 0.5)
end

local mult_cvar = GetConVar("sv_tfa_spread_multiplier")
local rec_cvar = GetConVar("sv_tfa_recoil_multiplier")
local dynacc_cvar = GetConVar("sv_tfa_dynamicaccuracy")
local ccon, crec

SWEP.JumpRatio = 0

function SWEP:GetBaseSpread()
	return self:GetStatL("Primary.Spread") or self:GetStatL("Primary.Accuracy")
end

function SWEP:GetBaseRecoil()
	return self:GetStatL("Primary.Recoil")
end

function SWEP:CalculateConeRecoil()
	local dynacc = false
	local self2 = self:GetTable()
	local isr = self:GetIronSightsProgress()

	if dynacc_cvar:GetBool() and (self2.GetStatL(self, "Primary.NumShots") <= 1) then
		dynacc = true
	end

	local isr_1 = l_mathClamp(isr * 2, 0, 1)
	local isr_2 = l_mathClamp((isr - 0.5) * 2, 0, 1)
	local acv = self2.GetBaseSpread(self)
	local recv = self2.GetBaseRecoil(self) * 5

	if dynacc then
		ccon = l_Lerp(isr_2, l_Lerp(isr_1, acv, acv * self2.GetStatL(self, "ChangeStateAccuracyMultiplier")), self2.GetStatL(self, "Primary.IronAccuracy"))
		crec = l_Lerp(isr_2, l_Lerp(isr_1, recv, recv * self2.GetStatL(self, "ChangeStateRecoilMultiplier")), recv * self2.GetStatL(self, "Primary.IronRecoilMultiplier"))
	else
		ccon = l_Lerp(isr, acv, self2.GetStatL(self, "Primary.IronAccuracy"))
		crec = l_Lerp(isr, recv, recv * self2.GetStatL(self, "Primary.IronRecoilMultiplier"))
	end

	local crc_1 = l_mathClamp(self:GetCrouchingRatio() * 2, 0, 1)
	local crc_2 = l_mathClamp((self:GetCrouchingRatio() - 0.5) * 2, 0, 1)

	if dynacc then
		ccon = l_Lerp(crc_2, l_Lerp(crc_1, ccon, ccon * self2.GetStatL(self, "ChangeStateAccuracyMultiplier")), ccon * self2.GetStatL(self, "CrouchAccuracyMultiplier"))
		crec = l_Lerp(crc_2, l_Lerp(crc_1, crec, self2.GetStatL(self, "Primary.Recoil") * self2.GetStatL(self, "ChangeStateRecoilMultiplier")), crec * self2.GetStatL(self, "CrouchRecoilMultiplier"))
	end

	local owner = self:GetOwner()
	local isply = owner:IsPlayer()
	local ovel

	if IsValid(owner) then
		if owner:IsPlayer() then
			ovel = sunset_vitesse(self, self2, owner)
		else
			ovel = owner:GetVelocity():Length2D()
		end
	else
		ovel = 0
	end

	local vfc_1 = l_mathClamp(ovel / (isply and owner:GetWalkSpeed() or TFA.GUESS_NPC_WALKSPEED), 0, 2)

	if dynacc then
		ccon = l_Lerp(vfc_1, ccon, ccon * self2.GetStatL(self, "WalkAccuracyMultiplier"))
		crec = l_Lerp(vfc_1, crec, crec * self2.GetStatL(self, "WallRecoilMultiplier"))
	end

	local jr = self:GetJumpRatio()

	if dynacc then
		ccon = l_Lerp(jr, ccon, ccon * self2.GetStatL(self, "JumpAccuracyMultiplier"))
		crec = l_Lerp(jr, crec, crec * self2.GetStatL(self, "JumpRecoilMultiplier"))
	end

	ccon = ccon * self:GetSpreadRatio()

	ccon = ccon * mult_cvar:GetFloat()
	crec = crec * rec_cvar:GetFloat()

	if not isply and IsValid(owner) then
		local prof = owner:GetCurrentWeaponProficiency()

		if prof == WEAPON_PROFICIENCY_POOR then
			ccon = ccon * 8
		elseif prof == WEAPON_PROFICIENCY_AVERAGE then
			ccon = ccon * 5
		elseif prof == WEAPON_PROFICIENCY_GOOD then
			ccon = ccon * 3
		elseif prof == WEAPON_PROFICIENCY_VERY_GOOD then
			ccon = ccon * 2
		elseif prof == WEAPON_PROFICIENCY_PERFECT then
			ccon = ccon * 1.5
		end
	end

	return ccon, crec
end

