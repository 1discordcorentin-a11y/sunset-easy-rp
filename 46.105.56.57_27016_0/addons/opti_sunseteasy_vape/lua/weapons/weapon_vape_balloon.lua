-- oink.industries
-- lua source: addons/opti_sunseteasy_vape/lua/weapons/weapon_vape_balloon.lua
-- weapon_vape_balloon.lua
-- Ballon + bonbonne de gaz. Aucun effet de gameplay, juste la fumée.

-- Basé sur le Vape SWEP de Swamp Onions - http://steamcommunity.com/id/swamponions/

if CLIENT then
	include('weapon_vape/cl_init.lua')
else
	include('weapon_vape/shared.lua')
end

SWEP.Instructions = "LMB: Gonfler / relâcher\nRMB & Reload: Sons"

SWEP.PrintName = "Balloon"

SWEP.ViewModel = "models/dorian_/balloon.mdl"
SWEP.WorldModel = "models/dorian_/balloon.mdl"

-- ID libre (1..7 et 20+ sont pris par les vapes d'origine).
-- Le serveur n'applique d'effet que pour 3 (soin), 4 (hélium) et 5 (hallucinogène),
-- donc celui-ci ne fait strictement rien : il sert juste à identifier notre fumée.
SWEP.VapeID = 10

-- 0 = voix/sons normaux (60 = aigu façon hélium)
SWEP.SoundPitchMod = 0

SWEP.VapeAccentColor = Vector(0.9,1,0)
SWEP.VapeTankColor = Vector(0.2,0.3,0.5)

if CLIENT then
	-- La bonbonne de gaz, dessinée à part dans la main gauche.
	-- Une SWEP n'a qu'un seul WorldModel, donc on dessine un ClientsideModel
	-- par dessus, calé sur l'os de la main gauche.
	local GAS_MODEL = "models/dorian_/gas_b.mdl"

	-- Placement dans la main gauche, calé en jeu.
	-- GAS_POS est exprimé dans le repère de la main (avant, droite, haut) et
	-- appliqué AVANT GAS_ANG, pour que les deux restent indépendants.
	local GAS_POS   = Vector(3, 3, -4.5)
	local GAS_ANG   = Angle(90, 0, -90) -- pitch, yaw, roll
	local GAS_SCALE = 1

	local BaseDrawWorldModel = SWEP.DrawWorldModel

	function SWEP:GetGasEnt()
		if not IsValid(self.GasEnt) then
			self.GasEnt = ClientsideModel(GAS_MODEL, RENDERGROUP_OPAQUE)
			if not IsValid(self.GasEnt) then return end
			self.GasEnt:SetNoDraw(true)
			self.GasEnt:SetModelScale(GAS_SCALE, 0)
		end
		return self.GasEnt
	end

	function SWEP:DrawWorldModel(flags)
		-- le ballon dans la main droite (code d'origine)
		BaseDrawWorldModel(self, flags)

		local ply = self:GetOwner()
		if not IsValid(ply) then return end

		local gas = self:GetGasEnt()
		if not IsValid(gas) then return end

		local bon = ply:LookupBone("ValveBiped.Bip01_L_Hand")
		if not bon then return end

		ply:SetupBones()

		local opos, oang = ply:GetBonePosition(bon)
		-- GetBonePosition renvoie parfois la position du joueur : on retombe sur la matrice
		if not opos or opos == ply:GetPos() then
			local mtx = ply:GetBoneMatrix(bon)
			if not mtx then return end
			opos, oang = mtx:GetTranslation(), mtx:GetAngles()
		end

		-- alignement de base sur la main (même logique que le ballon)
		oang:RotateAroundAxis(oang:Forward(), 90)
		oang:RotateAroundAxis(oang:Right(), 90)

		opos = opos + (oang:Forward() * GAS_POS.x) + (oang:Right() * GAS_POS.y) + (oang:Up() * GAS_POS.z)

		oang:RotateAroundAxis(oang:Right(),   GAS_ANG.p)
		oang:RotateAroundAxis(oang:Up(),      GAS_ANG.y)
		oang:RotateAroundAxis(oang:Forward(), GAS_ANG.r)

		gas:SetPos(opos)
		gas:SetAngles(oang)
		gas:SetupBones()
		gas:DrawModel()
	end

	local BaseOnRemove = SWEP.OnRemove
	function SWEP:OnRemove()
		if IsValid(self.GasEnt) then
			self.GasEnt:Remove()
			self.GasEnt = nil
		end
		if BaseOnRemove then return BaseOnRemove(self) end
	end
end

if CLIENT then
	-- Fumée du ballon : noire, courte, discrète.
	--
	-- Le nuage est émis par les fonctions globales vape_do_pulse / vape_do_particle
	-- de l'addon vape, avec le VapeID transmis en "fx". On les enveloppe pour ne
	-- traiter que notre fx et laisser toutes les autres vapes intactes.
	local BALLOON_FX = 10 -- doit rester égal à SWEP.VapeID

	local SMOKE_COLOR   = Color(20, 20, 20)
	local SMOKE_DENSITY = 2    -- multiplicateur de particules
	local SMOKE_SIZE    = 0.75 -- multiplicateur de taille
	local SMOKE_ALPHA   = 100  -- opacité de départ (0-255)
	local SMOKE_LIFE    = 1    -- durée de vie d'une particule, en secondes

	local function InstallSmokeHooks()
		if VapeBalloonSmokeHooked then return end
		if not (vape_do_pulse and vape_do_particle) then return false end
		VapeBalloonSmokeHooked = true

		local basePulse = vape_do_pulse
		function vape_do_pulse(ply, amt, spreadadd, fx, color, custompos, reverse)
			if fx == BALLOON_FX then
				-- min 1 : les pulses de fin de nuage tombent à 0 sur la vape de base
				amt = math.max(1, math.ceil((amt or 0) * SMOKE_DENSITY))
				color = color or SMOKE_COLOR
			end
			return basePulse(ply, amt, spreadadd, fx, color, custompos, reverse)
		end

		local baseParticle = vape_do_particle
		function vape_do_particle(particle, vel, fx, color)
			baseParticle(particle, vel, fx, color)
			if fx ~= BALLOON_FX then return end

			particle:SetStartSize(particle:GetStartSize() * SMOKE_SIZE)
			particle:SetEndSize(particle:GetEndSize() * SMOKE_SIZE)
			particle:SetStartAlpha(SMOKE_ALPHA)
			-- Durée absolue : on écrase la valeur de l'addon vape (~9-11s) au lieu de
			-- la multiplier. Le petit aléa évite que le nuage disparaisse d'un bloc.
			particle:SetDieTime(SMOKE_LIFE * math.Rand(0.8, 1.2))
		end
	end

	-- lua/weapons se charge après lua/autorun, donc les globales existent déjà ;
	-- InitPostEntity sert de filet si l'ordre de chargement change.
	if InstallSmokeHooks() == false then
		hook.Add("InitPostEntity", "VapeBalloonSmokeHooks", InstallSmokeHooks)
	end
end

