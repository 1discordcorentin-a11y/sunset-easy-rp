-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/dryline/cl_dryline.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Dryline = zgo2.Dryline or {}
zgo2.Dryline.List = zgo2.Dryline.List or {}

/*

	Drylines are used to dry weed, they are 2 anker points connected by a rope / line

*/

function zgo2.Dryline.Initialize(Dryline)
	Dryline:DrawShadow(false)
	Dryline:DestroyShadow()
	timer.Simple(1, function()
		if IsValid(Dryline) then
			Dryline.m_Initialized = true
		end
	end)
end

function zgo2.Dryline.OnRemove(Dryline)
	zgo2.Dryline.RemoveBranchModels(Dryline)

	if IsValid(Dryline.EndPointModel) then
		Dryline.EndPointModel:Remove()
	end
end

/*
	Adds the Dryline to the list
*/
function zgo2.Dryline.OnThink(Dryline)
	if zgo2.Dryline.List[Dryline] == nil then
		zgo2.Dryline.List[Dryline] = true
	end
end

net.Receive("zgo2.Dryline.StartPointer", function(len)
	zclib.Debug_Net("zgo2.Dryline.StartPointer", len)
	local Dryline = net.ReadEntity()
	local IsStartPoint = net.ReadBool()
	if not IsValid(Dryline) then return end

	zgo2.Dryline.StartPointer(Dryline,IsStartPoint)
end)

function zgo2.Dryline.StartPointer(Dryline,IsStartPoint)
	zclib.Debug("zgo2.Dryline.StartPointer")

	zclib.PointerSystem.Stop()

	zclib.PointerSystem.Data.Ignore = Dryline

	local title = IsStartPoint and zgo2.language["StartPoint"] or zgo2.language["EndPoint"]

	local function HitCheck()
		if not zclib.PointerSystem.Data.Pos then return end
		if zgo2.config.Dryline.WorldOnly and (zclib.PointerSystem.Data.HitEntity and not zclib.PointerSystem.Data.HitEntity:IsWorld()) then return end
		if not zclib.util.InDistance(IsStartPoint and Dryline:GetEndPoint() or Dryline:GetPos(), zclib.PointerSystem.Data.Pos, zgo2.config.Dryline.Distance) then return end
		return true
	end

	zclib.PointerSystem.Start(IsStartPoint and Dryline:GetEndPoint() or Dryline, function()
		-- OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		zclib.PointerSystem.Data.ActionName = title
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()

		if not HitCheck() then
			zclib.vgui.PlaySound("common/warning.wav")
			return
		end

		-- OnLeftClick
		net.Start("zgo2.Dryline.SetPoint")
		net.WriteEntity(Dryline)
		net.WriteBool(IsStartPoint)
		net.SendToServer()
		zclib.PointerSystem.Stop()

	end, function()

		if HitCheck() then
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
			zclib.PointerSystem.Data.ActionName = title .. "[ ".. zclib.Money.Display(zgo2.Dryline.GetCost(IsStartPoint and Dryline:GetEndPoint() or Dryline:GetPos(),zclib.PointerSystem.Data.Pos)) .." ]"
		else
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "red01" ]
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		if IsValid(zclib.PointerSystem.Data.PreviewModel) then
			local ang = zclib.PointerSystem.Data.Ang
			//ang:RotateAroundAxis(ang:Right(),90)
			zclib.PointerSystem.Data.PreviewModel:SetAngles(ang)
			zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
			zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
			zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
			zclib.PointerSystem.Data.PreviewModel:SetModel("models/zerochain/props_growop2/zgo2_dryline.mdl")
		end
	end, nil, function()

	end)
end

/*
	Draw the rope
*/
// SUNSET PERF 29/10/2026 : capture client du 28/10 (~90 joueurs) : ce hook allouait 1 170 Ko/s (0,104 ms par image),
// la plus grosse source de dechets restante cote joueur. Il tourne 2 fois par image (PostDrawOpaqueRenderables du
// skybox puis du monde) et zclib.Rope.Update creait ~11 Vector neufs par point de corde a chaque passage, plus ~7 objets
// par branche de cannabis. Ici la corde est calculee en place dans les Vector de ses points (memes operations, meme
// ordre, memes valeurs) et les Vector/Angle temporaires sont reutilises. Rendu identique.
local gravity = Vector(0, 0, -0.05)
local damping = 0.9
function zgo2.Dryline.PreDraw()
	// Position du joueur local : lue une fois par passage au lieu d'une fois par corde
	local lpPos
	for Dryline,_ in pairs(zgo2.Dryline.List) do

        if not IsValid(Dryline) then
			continue
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		if not Dryline.m_Initialized then continue end

		local dPos = Dryline:GetPos()
		if lpPos == nil then lpPos = LocalPlayer():GetPos() end
		if zclib.util.InDistance(dPos, lpPos, zgo2.config.Dryline.Distance * 2) == false then
			zgo2.Dryline.RemoveBranchModels(Dryline)

			if IsValid(Dryline.EndPointModel) then
				Dryline.EndPointModel:Remove()
			end
			continue
		end

		zgo2.Dryline.Draw(Dryline, dPos)
    end
end
zclib.Hook.Remove("PostDrawOpaqueRenderables", "zgo2_Dryline_draw")
zclib.Hook.Add("PostDrawOpaqueRenderables", "zgo2_Dryline_draw", function() zgo2.Dryline.PreDraw() end)

function zgo2.Dryline.RemoveBranchModels(Dryline)
	if Dryline.WeedBranches then
		for k,v in pairs(Dryline.WeedBranches) do
			if v and v.ent then
				v.ent:Remove()
			end
		end
	end
end

// entPos : position de ent deja lue pendant ce passage (evite un GetPos de plus)
local function GetBonePos(ent, boneid, entPos)
	if not boneid then return ent:GetPos() end
	local pos = ent:GetBonePosition(boneid)

	if pos == (entPos or ent:GetPos()) then
		local mat = ent:GetBoneMatrix(boneid)

		if mat then
			pos = mat:GetTranslation()
		end
	end

	return pos
end

/*
	Draw the cable and the weedbranches
*/
local rope_beam = Material("cable/new_cable_lit")
local rope_color = Color(135,105,83)

// SUNSET PERF 29/10/2026 : copie de zclib.Rope.Update (zclib/util/cl_rope.lua) calculee en place.
// Chaque point garde ses propres Vector position/velocity, modifies par Set/Sub/Div/Add/Mul dans le meme ordre
// que les operateurs d'origine (a - b, a / n, a + b, a * n) : memes flottants. Le point 1 et le dernier recoivent
// une copie de from/to au lieu de la reference (memes valeurs).
local ropeOffset = Vector(0, 0, 10)
local ropeTmp1, ropeTmp2 = Vector(), Vector()
local ropeGrav = Vector()
local lookVec = Vector()
local hookAng = Angle()
local branchAng = Angle()
local lerpTmp = Vector()

// pos:Add(Lerp(0.3, a, b)) en place : Lerp(t, a, b) = a + (b - a) * t (lua/includes/util.lua), memes operations
local function AddLerp(pos, t, a, b)
	if t > 1 then pos:Add(b) return end
	if t < 0 then pos:Add(a) return end
	lerpTmp:Set(b)
	lerpTmp:Sub(a)
	lerpTmp:Mul(t)
	lerpTmp:Add(a)
	pos:Add(lerpTmp)
end

// Les points crees par zclib.Rope.Setup (ou par l'ancien code avant un lua refresh) partagent des Vector
// (from, vector_origin) : chaque point recoit sa propre copie avant le premier calcul en place
local function RopeOwnPoints(Dryline, RopePoints)
	if Dryline.zgo2_RopeOwned == RopePoints then return end

	for _, pt in pairs(RopePoints) do
		if pt.position then pt.position = Vector(pt.position) end
		if pt.velocity then pt.velocity = Vector(pt.velocity) end
	end

	Dryline.zgo2_RopeOwned = RopePoints
end

local function RopeUpdate(Dryline, RopePoints, v_start, v_end, length, grav, damp)
	if not v_end then return end
	if not v_start then return end

	// This fixes the rope breaking when both start and end are the same
	if v_end == v_start then
		v_end = v_start + ropeOffset
	end

	RopeOwnPoints(Dryline, RopePoints)

	local dist = v_end:DistToSqr(v_start)
	dist = (dist / length) * 0.1

	// gravity * 0.001, identique pour tous les points
	ropeGrav:Set(grav)
	ropeGrav:Mul(0.001)

	local velMul = dist * 0.01

	for point = 1, length do
		local pt = RopePoints[point]
		if not pt.position then pt.position = Vector(0, 0, 0) end
		local ptPos = pt.position

		// math.Clamp(point - 1, 1, length) / math.Clamp(point + 1, 1, length)
		local prev = RopePoints[point > 1 and point - 1 or 1]
		local nxt = RopePoints[point < length and point + 1 or length]

		local position1 = ropeTmp1
		position1:Set(prev.position or vector_origin)
		position1:Sub(ptPos)
		local length1 = math.max(position1:Length(), dist)

		local position2 = ropeTmp2
		position2:Set(nxt.position or vector_origin)
		position2:Sub(ptPos)
		local length2 = math.max(position2:Length(), dist)

		// velocity = (position1 / length1) + (position2 / length2) + (gravity * 0.001)
		position1:Div(length1)
		position2:Div(length2)
		position1:Add(position2)
		position1:Add(ropeGrav)

		// velocity = (velocity * damping) + velocity * (dist * 0.01)
		local vel = pt.velocity
		vel:Mul(damp)
		position1:Mul(velMul)
		vel:Add(position1)

		ptPos:Add(vel)
	end

	RopePoints[1].position:Set(v_start)
	RopePoints[length].position:Set(v_end)
end

function zgo2.Dryline.Draw(Dryline, DrylinePos)

	/*
	local min, max = Dryline:GetCollisionBounds()
	render.SetColorMaterial()
	render.DrawBox(Dryline:GetPos(), Dryline:GetWallAngle(), min, max, zclib.colors[ "zone_green01" ])
	*/

	if not IsValid(Dryline) then
		Dryline.LinePoints = nil
		return
	end

	local rope_boneid = Dryline:LookupBone("rope_point")
	local hook_boneid = Dryline:LookupBone("hook")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	if not rope_boneid then return end
	if not hook_boneid then return end

	// DrylinePos (lu par PreDraw), EndPoint : lus une seule fois par passage puis partages en lecture seule.
	// Rien ne les modifie (SetPos copie, la corde ne fait que copier from/to).
	local DPos = DrylinePos or Dryline:GetPos()
	local from = GetBonePos(Dryline, rope_boneid, DPos)
	local EndPoint = Dryline:GetEndPoint()
	local to = EndPoint
	if not to then
		Dryline.LinePoints = nil
		return
	end

	// If we have the clientmodel of the hook endpoint then use its rope_point instead
	// SUNSET PERF 29/10/2026 : zgo2_EPMPos = le Vector donne au dernier SetPos du modele (GetPos le rend a l'identique,
	// le modele n'a pas de parent) ; nil tant qu'il n'a pas ete place (modele neuf ou cree avant un lua refresh)
	if IsValid(Dryline.EndPointModel) then to = GetBonePos(Dryline.EndPointModel, rope_boneid, Dryline.zgo2_EPMPos) end

	if not to then return end

	// Be aligned with the wall
	Dryline:SetRenderAngles(Dryline:GetWallAngle())

	// Let the hook look at the end point on the Roll angle
	lookVec:Set(from)
	lookVec:Sub(to)
	local LookAt = lookVec:Angle()
	hookAng:SetUnpacked(0, 0, -LookAt.p)
	Dryline:ManipulateBoneAngles(hook_boneid,hookAng)

	// If the start or end point changed then we need to rebuild the linepoints
	if Dryline.LastEndPoint ~= EndPoint or Dryline.LastPos ~= DPos then
		Dryline.LastEndPoint = EndPoint
		Dryline.LastPos = DPos

		Dryline.BranchLimit = nil
		Dryline.LinePoints = nil
		zgo2.Dryline.RemoveBranchModels(Dryline)
	end

	local Length = zgo2.Dryline.GetBranchLimit(Dryline)

	// Create rope points
	if Dryline.LinePoints == nil then Dryline.LinePoints = zclib.Rope.Setup(Length, from) end

	local grav_redcuion = (1 / zgo2.config.Dryline.Distance) * math.Clamp(zgo2.config.Dryline.Distance - from:Distance(to),0,zgo2.config.Dryline.Distance)
	gravity:SetUnpacked(0, 0, -0.3 * grav_redcuion)

	// Updates the Rope points to move physicly
	if Dryline.LinePoints and next(Dryline.LinePoints) ~= nil then RopeUpdate(Dryline, Dryline.LinePoints, from, to, Length, gravity, damping) end

	// Draw the rope
	zclib.Rope.Draw(Dryline.LinePoints, from, to, Length, rope_beam, nil, rope_color,2)

	// Create EntPoint Hook model
	if not IsValid(Dryline.EndPointModel) then
		local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_dryline.mdl")

		if IsValid(ent) then
			ent:Spawn()
			Dryline.EndPointModel = ent
			Dryline.zgo2_EPMPos = nil
		end
	else
		Dryline.EndPointModel:SetPos(EndPoint)
		// EndPoint n'est jamais modifie ensuite (lu en lecture seule, SetPos copie)
		Dryline.zgo2_EPMPos = EndPoint
		Dryline.EndPointModel:SetAngles(Dryline:GetWallEndAngle())

		if from.z < to.z then
			lookVec:Set(to)
			lookVec:Sub(from)
			LookAt = lookVec:Angle()
			hookAng:SetUnpacked(0, 0, -LookAt.p)
			Dryline.EndPointModel:ManipulateBoneAngles(hook_boneid,hookAng)
		else
			Dryline.EndPointModel:ManipulateBoneAngles(hook_boneid,angle_zero)
		end
	end

	// Debug points
	//for k,v in pairs(Dryline.LinePoints) do debugoverlay.Sphere(v.position,1,0.01,Color( 0,255, 0 ),true) end

	// Position the weedbranches on the rope
	if not Dryline.WeedBranches then return end

	local index = 1
	// CurTime ne change pas pendant l'image
	local CT = CurTime()
	for spot, data in pairs(Dryline.WeedBranches) do
		if not IsValid(data.ent) then
			local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")
			if not IsValid(ent) then continue end
			ent:Spawn()

			data.ent = ent

			// Creates / Updates the plants lua materials
			zgo2.Plant.UpdateMaterial(ent,zgo2.Plant.GetData(data.id),nil,data.ent.Dried)
		else
			if data.ent.RndRotation == nil then data.ent.RndRotation = math.random(360) end

			// SUNSET PERF 29/10/2026 : un seul Angle reutilise (SetAngles copie) et 1 Vector par branche (Up) au lieu de ~7.
			// up * 18 + position = position + up * 18 (addition commutative) : memes valeurs.
			local wAng = branchAng
			wAng:SetUnpacked(math.sin(CT + data.ent.RndRotation) * 2,data.ent.RndRotation + CT,180 + (2 * math.sin(CT + data.ent.RndRotation)))

			local pos
			if Dryline.LinePoints[ spot ] and Dryline.LinePoints[ spot ].position then
				pos = wAng:Up()
				pos:Mul(18)
				if spot == 1 then
					AddLerp(pos,0.3,Dryline.LinePoints[ spot ].position,Dryline.LinePoints[ spot + 1 ].position)
				elseif spot == Length then
					AddLerp(pos,0.3,Dryline.LinePoints[ spot ].position,Dryline.LinePoints[ spot - 1 ].position)
				else
					pos:Add(Dryline.LinePoints[ spot ].position)
				end
			else
				pos = DPos
			end
			data.ent:SetPos(pos)

			data.ent:SetAngles(wAng)

			if zgo2.Dryline.IsDried(Dryline,spot) and not data.ent.Dried then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

				// Disable normal leafs
				data.ent:SetBodygroup(4,1)

				// Enable shrunk leafs
				data.ent:SetBodygroup(6,1)
				data.ent:SetBodygroup(7,1)
				data.ent:SetBodygroup(8,1)

				// Disable hair
				data.ent:SetBodygroup(3,1)

				zclib.Sound.EmitFromPosition(data.ent:GetPos(),"zgo2_plant_hang")

				data.ent.Dried = true

				zgo2.Plant.UpdateMaterial(ent,zgo2.Plant.GetData(data.id),nil,data.ent.Dried)
			end

			index = index + 1
		end
	end
end

/*
	Called from server to inform the client that the weedbranch count changed
*/
net.Receive("zgo2.Dryline.Update", function(len)
	zclib.Debug_Net("zgo2.Dryline.Update", len)
	local Dryline = net.ReadEntity()
	if not IsValid(Dryline) then return end

	zgo2.Dryline.RemoveBranchModels(Dryline)

	Dryline.WeedBranches = {}
	for i = 1, net.ReadUInt(20) do
		Dryline.WeedBranches[ net.ReadUInt(20) ] = {
			id = net.ReadUInt(20),
			amount = net.ReadUInt(20),
			time = net.ReadUInt(32)
		}
	end
end)

/*
	Draw the progress bar
*/
// SUNSET PERF 29/10/2026 : capture du 28/10 23h47 : 89 Ko/s. Par branche, GetPos + offset est fait en place
// (Vector neuf) et la position du joueur local n'est lue qu'une fois par image au lieu d'une fois par branche.
local offset = Vector(0,0,24)
zclib.Hook.Remove("HUDPaint", "zgo2_Dryline_draw")
zclib.Hook.Add("HUDPaint", "zgo2_Dryline_draw", function()
	local lpPos
	for Dryline,_ in pairs(zgo2.Dryline.List) do

		if not Dryline.WeedBranches then continue end
		if not zclib.Convar.GetBool("zclib_cl_drawui") then continue end

		for spot, data in pairs(Dryline.WeedBranches) do
			if not IsValid(data.ent) then continue end
			local pos = data.ent:GetPos()
			pos:Add(offset)

			if lpPos == nil then lpPos = LocalPlayer():GetPos() end
			if zclib.util.InDistance(pos, lpPos, 200) then

				local data2D = pos:ToScreen()
				local dur = zgo2.Dryline.GetTime(Dryline, spot)
				local prog = math.Clamp((1 / dur) * (CurTime() - data.time),0,1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				if prog < 1 then
					cam.Start2D()
						zgo2.util.DrawBar(100 * zclib.wM, 20 * zclib.hM, zclib.Materials.Get("time"), zclib.colors[ "green01" ], data2D.x, data2D.y, prog)
					cam.End2D()
				end
			end
		end
	end
end)

