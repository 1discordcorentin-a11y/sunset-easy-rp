-- oink.industries
-- lua source: addons/opti_sunseteasy_vape/lua/autorun/client/cl_vapeswep.lua
-- autorun/client/cl_vapeswep.lua
-- Defines clientside globals for Vape SWEP

-- Vape SWEP by Swamp Onions - http://steamcommunity.com/id/swamponions/

if not VapeParticleEmitter then VapeParticleEmitter = ParticleEmitter(Vector(0,0,0)) end

sound.Add({
	name = "vape_inhale",
	channel = CHAN_WEAPON,
	volume = 0.24,
	level = 60,
	pitch = { 95 },
	sound = "vapeinhale.wav"
})

net.Receive("Vape",function()
	local ply = net.ReadEntity()
	local amt = net.ReadInt(8)
	local fx = net.ReadInt(8)
	if !IsValid(ply) then return end

	-- SUNSET PERF 24/09/2026 : aucune particule pour un vapoteur a plus de ~1500 u (les sons restent).
	local lp = LocalPlayer()
	local bFar = IsValid(lp) and ply ~= lp and ply:GetPos():DistToSqr(lp:GetPos()) > 2250000

	if amt>=50 then
		ply:EmitSound("vapecough1.wav",90)
		if bFar then return end

		-- SUNSET PERF 24/09/2026 : pas de 2 -> environ moitie moins de particules, meme duree.
		for i=1,200,2 do
			local d=i+10
			if i>140 then d=d+150 end
			timer.Simple((d-1)*0.003,function() vape_do_pulse(ply, 1, 100, fx) end)
		end

		return
	elseif amt>=35 then
		ply:EmitSound("vapebreath2.wav",75,100,0.7)
	elseif amt>=10 then
		ply:EmitSound("vapebreath1.wav",70,130-math.min(100,amt*2),0.4+(amt*0.005))
	end

	if bFar then return end

	-- SUNSET PERF 24/09/2026 : pas de 2 -> environ moitie moins de particules, meme duree.
	for i=1,amt*2,2 do
		timer.Simple((i-1)*0.02,function() vape_do_pulse(ply,math.floor(((amt*2)-i)/10), fx==2 and 100 or 0, fx) end)
	end
end)

net.Receive("VapeArm",function()
	local ply = net.ReadEntity()
	local z = net.ReadBool()
	if !IsValid(ply) then return end
	if ply.vapeArm != z then
		if z then
			timer.Simple(0.3, function() 
				if !IsValid(ply) then return end 
				if ply.vapeArm then ply:EmitSound("vape_inhale") end
			end)
		else
			ply:StopSound("vape_inhale")
		end
		ply.vapeArm = z
		ply.vapeArmTime = os.clock()
		local m = 0
		if z then m = 1 end

		for i=0,19 do
			timer.Simple(i/60,function() 
				vape_interpolate_arm(ply, math.abs(m-((19-i)/20)),z and 0 or 0.2) 
			end)
		end
	end
end)

net.Receive("VapeTalking",function()
	local ply = net.ReadEntity()
	if IsValid(ply) then ply.vapeTalkingEndtime = net.ReadFloat() end
end)

--replaces the old ply:SendLua spam (one compiled string per tick) with a cheap net message
net.Receive("VapeHallucinogen",function()
	vapeHallucinogen = (vapeHallucinogen or 0) + 3
end)

net.Receive("VapeHelium",function()
	vapeHelium = net.ReadFloat()

	-- This net message can arrive before LocalPlayer() is a valid entity (early
	-- connection / not spawned yet), in which case it's a NULL entity with no
	-- GetActiveWeapon method. Bail out instead of erroring.
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep:GetClass() == "weapon_vape_helium" then
		wep.SoundPitchMod = vapeHelium
	end
end)

function vape_interpolate_arm(ply, mult, mouth_delay)
	if !IsValid(ply) then return end

	ply.vapeArmUpAmt = mult
	
	if mouth_delay>0 then 
		timer.Simple(mouth_delay,function() if IsValid(ply) then ply.vapeMouthOpenAmt = mult end end)
	else 
		ply.vapeMouthOpenAmt = mult
	end

	local b1 = ply:LookupBone("ValveBiped.Bip01_R_Upperarm")
	local b2 = ply:LookupBone("ValveBiped.Bip01_R_Forearm")
	if (not b1) or (not b2) then return end
	ply:ManipulateBoneAngles(b1,Angle(20*mult,-62*mult,10*mult))
	ply:ManipulateBoneAngles(b2,Angle(-5*mult,-10*mult,0))
	if mult==1 then ply.vapeArmFullyUp=true else ply.vapeArmFullyUp=false end
end

-- SUNSET PERF 28/10/2026 : capture client du 28/10 19h44 (65-70 joueurs) : la bouche
-- (GAMEMODE:MouthMoveAnimation ci-dessous) tourne pour chaque joueur visible a chaque
-- image (~39 par image) : 0,095 ms par image et 221 Ko/s de dechets. Presque toujours
-- elle appelle celle du base (animations.lua:285), qui cree une table neuve a chaque
-- appel et cherche 5 flex par leur nom. Le numero d'un flex ne depend que du modele :
-- ici ils sont memorises par modele, sans table neuve, meme resultat (memes
-- SetFlexWeight, meme ordre, meme arret au premier flex absent). Seulement si la
-- bouche d'origine est bien celle du base (empreinte de son code relu dans son
-- fichier), sinon elle est appelee telle quelle. Lua refresh : la nouvelle version
-- remplace tout de suite la precedente (jamais celle d'un autre addon).
local EMPREINTE_BOUCHE = "350:2758756192"
local FLEX_BOUCHE = { "jaw_drop", "left_part", "right_part", "left_mouth_drop", "right_mouth_drop" }
local tFlexBouche = {} -- [modele] = { n = nombre de flex du modele, numeros des flex de la bouche }

-- Empreinte du code d'une fonction (ses lignes relues dans son fichier, sans les espaces)
local function vape_empreinte(fn)
	if not isfunction(fn) then return end
	local info = debug.getinfo(fn, "S")
	if info.what ~= "Lua" or info.source:sub(1, 1) ~= "@" then return end
	local sChemin = info.source:sub(2)
	local sLua = sChemin:match("^lua/(.+)$") or sChemin:match("/lua/(.+)$")
	local sTexte = (sLua and file.Read(sLua, "LUA")) or file.Read(sChemin, "LUA") or file.Read(sChemin, "GAME")
	if not sTexte then return end
	local t, i = {}, 0
	for sLigne in (sTexte .. "\n"):gmatch("(.-)\n") do
		i = i + 1
		if i > info.lastlinedefined then break end
		if i >= info.linedefined then t[#t + 1] = sLigne end
	end
	local s, h = table.concat(t):gsub("%s", ""), 0
	for k = 1, #s do h = (h * 31 + s:byte(k)) % 4294967296 end
	return #s .. ":" .. h
end

-- GM:MouthMoveAnimation du base, numeros des flex memorises par modele
local function vape_bouche_base(ply)
	local sModele = ply:GetModel()
	local iNum = ply:GetFlexNum()
	local t = sModele and tFlexBouche[sModele]
	if not t or t.n ~= iNum then
		-- comme le base ({ ... } puis ipairs) : on s'arrete au premier flex absent
		t = { n = iNum }
		for _, sNom in ipairs(FLEX_BOUCHE) do
			local id = ply:GetFlexIDByName(sNom)
			if id == nil then break end
			t[#t + 1] = id
		end
		if sModele then tFlexBouche[sModele] = t end
	end

	local weight = ply:IsSpeaking() and math.Clamp(ply:VoiceVolume() * 2, 0, 2) or 0

	for i = 1, #t do
		ply:SetFlexWeight(t[i], weight)
	end
end

local function vape_mouth_setup()
	local fBase = vape_empreinte(Vape_OriginalMouthMove) == EMPREINTE_BOUCHE and vape_bouche_base or nil

	function GAMEMODE:MouthMoveAnimation(ply)
		--run the base MouthMoveAnimation if player isn't vaping/vapetalking
		if ((ply.vapeMouthOpenAmt or 0) == 0) and ((ply.vapeTalkingEndtime or 0) < CurTime()) then
			if fBase then return fBase(ply) end
			return Vape_OriginalMouthMove(GAMEMODE, ply)
		end

		local FlexNum = ply:GetFlexNum() - 1
		if ( FlexNum <= 0 ) then return end
		for i = 0, FlexNum - 1 do
			local Name = ply:GetFlexName(i)
			if ( Name == "jaw_drop" || Name == "right_part" || Name == "left_part" || Name == "right_mouth_drop" || Name == "left_mouth_drop" ) then
				ply:SetFlexWeight(i, math.max(((ply.vapeMouthOpenAmt or 0)*0.5), math.Clamp(((ply.vapeTalkingEndtime or 0)-CurTime())*3.0, 0, 1)*math.Rand(0.1,0.8) ))
			end
		end
	end
end

--this makes the mouth opening work without clobbering other addons
hook.Add("InitPostEntity", "VapeMouthMoveSetup", function()
	timer.Simple(1, function()
		if Vape_OriginalMouthMove ~= nil then return end

		Vape_OriginalMouthMove = GAMEMODE.MouthMoveAnimation
		vape_mouth_setup()
	end)
end)

-- lua refresh : InitPostEntity est deja passe, on remplace notre version precedente
if GAMEMODE and Vape_OriginalMouthMove ~= nil and isfunction(GAMEMODE.MouthMoveAnimation)
	and debug.getinfo(GAMEMODE.MouthMoveAnimation, "S").source == debug.getinfo(1, "S").source then
	vape_mouth_setup()
end

function vape_do_pulse(ply, amt, spreadadd, fx, color, custompos, reverse)
	if not IsValid(ply) then return end

	if ply:WaterLevel() == 3 then return end
	color = color or color_white

	if not spreadadd then spreadadd = 0 end

	local attachid = ply:LookupAttachment("eyes")
	VapeParticleEmitter:SetPos(LocalPlayer():GetPos())
	
	local angpos = ply:GetAttachment(attachid) or {Ang = Angle(0, 0, 0), Pos = Vector(0, 0, 0)}
	local fwd
	local pos
	
	if custompos then
		pos = custompos
		fwd = ply:GetAimVector():GetNormalized()
	else
		if ply ~= LocalPlayer() then
			fwd = (angpos.Ang:Forward() - angpos.Ang:Up()):GetNormalized()
			pos = angpos.Pos + (fwd * 3.5)
		else
			fwd = ply:GetAimVector():GetNormalized()
			pos = ply:GetShootPos() + fwd * 1.5 + gui.ScreenToVector(ScrW() / 2, ScrH()) * 5
		end
	end

	if reverse then
		fwd = -fwd
	end

	for i = 1, amt do
		if not IsValid(ply) then return end
		local particle
		if fx == 6 then
			particle = VapeParticleEmitter:Add("effects/fire_cloud1", pos)
			if ply == LocalPlayer() then table.insert(MyDragonVapeParticles, particle) end
		else
			particle = VapeParticleEmitter:Add(string.format("particle/smokesprites_00%02d", math.random(7, 16)), pos)
		end
		if particle then
			local dir = VectorRand():GetNormalized() * ((amt + 5) / 10)
			vape_do_particle(particle, (ply:GetVelocity() * 0.25) + (((fwd * 9) + dir):GetNormalized() * math.Rand(50, 80) * (amt + 1) * 0.2), fx, color)
		end
	end
end

function vape_do_particle(particle, vel, fx, color)

	particle:SetColor(255,255,255,255)

	if color then
		particle:SetColor(color.r, color.g, color.b, 255)
	end

	if fx == 3 then particle:SetColor(220,255,230,255) end
	if fx == 4 then particle:SetColor(220,230,255,255) end
	if fx == 7 then particle:SetColor(vape_red_white_blue_chooser(math.random(0,2)/3)) end
	if fx >= 20 then 
		local c = JuicyVapeJuices[fx-19].color
		if c == nil then c = HSVToColor(math.random(0,359),1,1) end
		particle:SetColor(c.r, c.g, c.b, 255)
	end

	local mega = 1
	if fx == 2 then mega = 4 end
	
	particle:SetVelocity( vel * mega * (fx==6 and 2 or 1))
	particle:SetGravity( Vector(0,0,fx == 4 and 15 or 1.5) )
	particle:SetLifeTime(0)
	particle:SetDieTime(math.Rand(80,100)*0.11*mega)
	if fx==6 then particle:SetDieTime(math.Rand(80,100)*0.03) end
	particle:SetStartSize(2*mega)
	if fx==6 then particle:SetStartSize(3) end
	particle:SetEndSize(40*mega*mega)
	if fx==6 then particle:SetEndSize(20) end
	particle:SetStartAlpha(fx == 4 and 20 or 150)
	particle:SetEndAlpha(0)
	-- SUNSET PERF 24/09/2026 : plus de collision (une trace par particule et par frame).
	particle:SetCollide(false)
	particle:SetBounce(0.25)
	particle:SetRoll(math.Rand(0,360))
	particle:SetRollDelta(0.01*math.Rand(-40,40))
	particle:SetAirResistance(50)
	if fx==6 then particle:SetAirResistance(20) end
end

MyDragonVapeParticles = {}

-- SUNSET PERF 24/09/2026 : l'ancienne boucle testait TOUTES les entites de la map x TOUTES les
-- particules toutes les 0.2 s (freeze). Le serveur refuse deja toute cible dont l'origine est a plus
-- de 500 u du joueur : on ne teste donc que ces entites-la (meme resultat), et le nettoyage des
-- particules mortes se fait a l'envers (table.remove pendant un next sautait des elements).
timer.Create("DragonVapeCollisionDetection",0.2,0,function()
	for k2 = #MyDragonVapeParticles, 1, -1 do
		local p = MyDragonVapeParticles[k2]
		if p:GetDieTime()-p:GetLifeTime() < 0.1 then table.remove(MyDragonVapeParticles, k2) end
	end
	if #MyDragonVapeParticles > 0 then
		local lp = LocalPlayer()
		if not IsValid(lp) then return end
		local lpPos = lp:GetPos()
		for k,v in ipairs(ents.FindInSphere(lpPos, 500)) do
			if (v.nextDragonVapeTime or 0) < CurTime() and v:IsSolid() and v~=lp and v:GetPos():DistToSqr(lpPos) <= 250000 then
				local pos = v:LocalToWorld(v:OBBCenter())
				local rad = v:BoundingRadius() + 20
				rad=rad*rad
				for k2,p in next,MyDragonVapeParticles do
					if (v.nextDragonVapeTime or 0) < CurTime() then
						if pos:DistToSqr(p:GetPos()) < rad then
							net.Start("DragonVapeIgnite")
							net.WriteEntity(v)
							net.SendToServer()
							v.nextDragonVapeTime = CurTime() + 5
						end
					end
				end
			end
		end
	end
end)

function vape_red_white_blue_chooser(lerp)
	lerp = 3*lerp

	local v = nil

	local r = Vector(255,0,0)
	local w = Vector(255,255,255)
	local b = Vector(0,0,255)

	if lerp >= 2 then
		v = LerpVector(lerp-2,b,r)
	elseif lerp >= 1 then
		v = LerpVector(lerp-1,w,b)
	else
		v = LerpVector(lerp,r,w)
	end

	--particle:SetColor takes seperate parameters per channel
	return v.x,v.y,v.z,255
end

matproxy.Add({
	name = "VapeTankColor",
	init = function( self, mat, values )
		self.ResultTo = values.resultvar
	end,
	bind = function( self, mat, ent )
		if ( !IsValid( ent ) ) then return end
		if ent:GetClass()=="viewmodel" then 
			ent=ent:GetOwner()
			if ( !IsValid( ent ) or !ent:IsPlayer() ) then return end
			ent=ent:GetActiveWeapon()
			if ( !IsValid( ent ) ) then return end
		end
		local v = ent.VapeTankColor or Vector(0.3,0.3,0.3)
		if v==Vector(-1,-1,-1) then
			local c = HSVToColor((CurTime()*60)%360,0.9,0.9)
			v = Vector(c.r,c.g,c.b)/255.0
		end
		if v==Vector(-2,-2,-2) then
			local c = Color(vape_red_white_blue_chooser((CurTime()*0.2)%1))
			v = Vector(c.r,c.g,c.b)/255.0
		end
		mat:SetVector(self.ResultTo, v)
	end
})

matproxy.Add({
	name = "VapeAccentColor",
	init = function( self, mat, values )
		self.ResultTo = values.resultvar
	end,
	bind = function( self, mat, ent )
		if ( !IsValid( ent ) ) then return end
		local o = ent:GetOwner()
		if ent:GetClass()=="viewmodel" then 
			if (!IsValid(o)) or (!o:IsPlayer()) then return end
			ent=o:GetActiveWeapon()
			if ( !IsValid( ent ) ) then return end
		end
		local col = ent.VapeAccentColor or Vector(1,1,1)
		if col==Vector(-1,-1,-1) then
			col=Vector(1,1,1)
			if IsValid(o) then col=o.CustomVapeColor or col end
		end
		mat:SetVector(self.ResultTo, col)
	end
})
