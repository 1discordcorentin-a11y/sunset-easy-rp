-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/effects/tfa_ds_muzzleflash/init.lua
--[[
	Flash de bouche "resonant" de la Deep Space.
	TFA passe l'arme dans EffectData:GetEntity() et l'index d'attachement dans GetAttachment().
	On rattache la particule PCF d'origine (matin_mw_muzzleflash_ar_resonant) au bon modele :
	le viewmodel en 1ere personne, le worldmodel sinon.
]]--

local PARTICLE = "matin_mw_muzzleflash_ar_resonant"

function EFFECT:Init(data)
	local wep = data:GetEntity()
	if not IsValid(wep) then return end

	local ent, att = wep, data:GetAttachment()
	local ply = wep:GetOwner()

	if IsValid(ply) and ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
		local vm = ply:GetViewModel()

		if IsValid(vm) then
			ent = vm
			att = vm:LookupAttachment("muzzle")
		end
	else
		att = wep:LookupAttachment("muzzle")
	end

	if not att or att <= 0 then att = 1 end

	ParticleEffectAttach(PARTICLE, PATTACH_POINT_FOLLOW, ent, att)

	-- petite lumiere dynamique, coherente avec l'arme a energie
	local dlight = DynamicLight(wep:EntIndex())

	if dlight then
		local pos = ent:GetAttachment(att)
		dlight.pos = pos and pos.Pos or wep:GetPos()
		dlight.r = 120
		dlight.g = 200
		dlight.b = 255
		dlight.brightness = 2
		dlight.Decay = 1500
		dlight.Size = 180
		dlight.DieTime = CurTime() + 0.08
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

