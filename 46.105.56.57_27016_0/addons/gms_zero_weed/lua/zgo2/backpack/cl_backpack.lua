-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/backpack/cl_backpack.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Backpack = zgo2.Backpack or {}

/*

	The backpack swep can be used to transport weed

*/

if not zgo2.config.Backpack.DrawModel then return end

zclib.CacheModel("models/zerochain/props_growop2/zgo2_backpack.mdl")

zclib.Hook.Remove("PostPlayerDraw", "zgo2_Backpack_draw")
zclib.Hook.Add("PostPlayerDraw", "zgo2_Backpack_draw", function(ply,flags) zgo2.Backpack.Draw(ply) end)

// SUNSET PERF 29/10/2026 : capture client du 28/10 23h47 : 166 Ko/s restants. Les sommes et produits de Vector
// sont faits en place (Mul/Add sur des Vector neufs qui n'appartiennent qu'a ce calcul : memes operations float,
// a + b = b + a), la position du joueur deja lue pour la distance est reprise et l'Angle de base est reutilise.
// ~10 objets de moins par sac dessine. Rendu identique.
// entPos : position de ent deja lue pendant ce dessin (evite un GetPos de plus)
local function GetBonePos(ent, id, entPos)
	local pos, ang = ent:GetBonePosition(id)
	if pos == (entPos or ent:GetPos()) then
		local mat = ent:GetBoneMatrix(id)
		if mat then
			pos = mat:GetTranslation()
			ang = mat:GetAngles()
		end
	end

	// pos = pos + ang:Up() * 2 (pos vient de GetBonePosition ou GetTranslation : Vector neuf)
	local up = ang:Up()
	up:Mul(2)
	pos:Add(up)

	return pos, ang
end

// Reutilise pour baseAng (lu seulement pendant ce calcul, SetAngles copie)
local baseAngTmp = Angle()

// pos = pos + dir * n, en place (dir : Vector neuf rendu par Up/Right/Forward)
local function AddScaled(pos, dir, n)
	dir:Mul(n)
	pos:Add(dir)
end

function zgo2.Backpack.Draw(ply)

	// SUNSET PERF 28/10/2026 : capture client du 28/10 (65-70 joueurs) : 187 Ko/s pour ce PostPlayerDraw.
	// Les 2 Vector de la distance (ply:GetPos, LocalPlayer():GetPos) etaient crees pour chaque joueur
	// dessine, sac ou pas. Le test du sac (sans allocation) passe en premier : les deux tests font la
	// meme chose quand ils echouent (sac retire, fin), l'ordre ne change donc rien au resultat.
	if not ply:HasWeapon("zgo2_backpack") then
		if IsValid(ply.zgo2_backpack) then ply.zgo2_backpack:Remove() end
		return
	end

	local plyPos = ply:GetPos()
	if not zclib.util.InDistance(plyPos, LocalPlayer():GetPos(), 1000) then
		if IsValid(ply.zgo2_backpack) then ply.zgo2_backpack:Remove() end
		return
	end

	if IsValid(ply.zgo2_backpack) then

		local pos,ang , scale

		local boneid = ply:LookupBone("ValveBiped.Bip01_Spine4")
		if boneid then
			local p, a = GetBonePos(ply, boneid, plyPos)
			if p and a then
				pos = p
				ang = a
				ang:RotateAroundAxis(ang:Right(),-90)
				ang:RotateAroundAxis(ang:Up(),-90)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

				local dat = zgo2.Backpack.Offsets[ply:GetModel()]
				if not dat then dat = zgo2.Backpack.Offsets["default"] end

				if isvector(dat) then
					AddScaled(pos, ang:Up(), dat.y)
					AddScaled(pos, ang:Right(), dat.x)
					AddScaled(pos, ang:Forward(), dat.z)
				else
					scale = dat[3]

					AddScaled(pos, ang:Up(), dat[1].y)
					AddScaled(pos, ang:Right(), dat[1].x)
					AddScaled(pos, ang:Forward(), dat[1].z)

					local baseAng = baseAngTmp
					baseAng:SetUnpacked(ang.p,ang.y,ang.r)

					ang:RotateAroundAxis(baseAng:Right(),dat[2].p)
					ang:RotateAroundAxis(baseAng:Up(),dat[2].y)
					ang:RotateAroundAxis(baseAng:Forward(),dat[2].r)
				end
			else
				pos = ply:GetPos()
				ang = ply:GetAngles()
			end
		else
			pos = ply:GetPos()
			ang = ply:GetAngles()
		end

		ply.zgo2_backpack:SetModelScale(0.8 * (scale or 1))
		ply.zgo2_backpack:SetPos(pos)
		ply.zgo2_backpack:SetAngles(ang)
		ply.zgo2_backpack:DrawModel()
	else
		local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_backpack.mdl")
		if not IsValid(ent) then return end
		ent:Spawn()
		ent:SetNoDraw(true)
		ent:SetPredictable(false)
		ent:DrawShadow(false)
		ent:DestroyShadow()
		ent:SetMoveType(MOVETYPE_NONE)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		ply.zgo2_backpack = ent
	end
end


gameevent.Listen("player_disconnect")
zclib.Hook.Add("player_disconnect", "zgo2_Backpack_draw", function(data)

	local ply = player.GetBySteamID(data.networkid)
	if IsValid(ply) and IsValid(ply.zgo2_backpack) then
		ply.zgo2_backpack:Remove()
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

