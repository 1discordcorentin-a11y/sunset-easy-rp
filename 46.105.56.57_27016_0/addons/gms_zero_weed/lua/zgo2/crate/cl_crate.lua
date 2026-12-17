-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/crate/cl_crate.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Crate = zgo2.Crate or {}
zgo2.Crate.List = zgo2.Crate.List or {}

/*

	Players can use crates to easly move multiple weedbranches

*/

/*
	Called from server to inform the client that the weedbranch count changed
*/
net.Receive("zgo2.Crate.Update", function(len)
	zclib.Debug_Net("zgo2.Crate.Update", len)
	local Crate = net.ReadEntity()

	if Crate and IsValid(Crate) and Crate:IsValid() then
		zgo2.Crate.RemoveBranchModels(Crate)

		Crate.WeedBranches = {}
		for i = 1, net.ReadUInt(20) do
			Crate.WeedBranches[ net.ReadUInt(20) ] = {
				id = net.ReadUInt(20),
				amount = net.ReadUInt(20),
				dried = net.ReadBool()
			}
		end
	end
end)

function zgo2.Crate.Initialize(Crate)
	Crate:DrawShadow(false)
	Crate:DestroyShadow()
	timer.Simple(1, function()
		if IsValid(Crate) then
			Crate.m_Initialized = true
		end
	end)
end

function zgo2.Crate.OnRemove(Crate)
	zgo2.Crate.RemoveBranchModels(Crate)
end

/*
	Adds the Crate to the list
*/
function zgo2.Crate.OnThink(Crate)
	if zgo2.Crate.List[Crate] == nil then
		zgo2.Crate.List[Crate] = true
	end
end

function zgo2.Crate.PreDraw()
	// SUNSET PERF 29/10/2026 : position du joueur local lue une fois par passage au lieu d'une fois par caisse
	local lpPos
	for Crate,_ in pairs(zgo2.Crate.List) do
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

        if not IsValid(Crate) then
			continue
		end

		if not Crate.m_Initialized then continue end

		local cPos = Crate:GetPos()
		if lpPos == nil then lpPos = LocalPlayer():GetPos() end
		if zclib.util.InDistance(cPos, lpPos, 500) == false then
			zgo2.Crate.RemoveBranchModels(Crate)
			continue
		end

		zgo2.Crate.Draw(Crate, cPos)
    end
end
zclib.Hook.Remove("PreDrawOpaqueRenderables", "zgo2_Crate_draw")
zclib.Hook.Add("PreDrawOpaqueRenderables", "zgo2_Crate_draw", function() zgo2.Crate.PreDraw() end)

function zgo2.Crate.RemoveBranchModels(Crate)
	if Crate.WeedBranches then
		for k,v in pairs(Crate.WeedBranches) do
			if v and v.ent then
				v.ent:Remove()
			end
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Quick function to cut of the leafs from the sides of the crate
*/
// SUNSET PERF 29/10/2026 : capture client du 28/10 23h47 : 145 Ko/s pour ce hook (PreDrawOpaqueRenderables, 2 fois par
// image). Chaque caisse dessinee creait 3 fonctions anonymes, 6 Vector pour les plans de coupe et, par branche,
// 1 Vector + 2 Angle. Les plans et les positions des branches ne dependent que de la position et des angles de la
// caisse : ils sont gardes tant que GetPos et GetAngles sont identiques au bit pres (calcules par les memes appels
// qu'avant, donc memes valeurs), et les 3 fonctions sont fixes (memes pcall, memes plans, meme ordre). Rendu identique.
local function ClipPlane(normal,position01,func,Crate,c)
	local oldEC = render.EnableClipping( true )
	render.PushCustomClipPlane( normal, position01 )
	pcall(func,Crate,c)
	render.PopCustomClipPlane()
	render.EnableClipping( oldEC )
end

/*
	Draw the weedbranches
*/
local vec01 = Vector(-14,0,0)
local vec02 = Vector(14,0,0)

// Les Vector/Angle gardes ne sont jamais modifies : PushCustomClipPlane, SetPos et SetAngles les copient
local function DrawCache(Crate, pos)
	local ang = Crate:GetAngles()
	local c = Crate.zgo2_DrawCache
	if c == nil or c.pos ~= pos or c.ang ~= ang then
		local up = Crate:GetUp()
		local f = Crate:GetForward()
		local nf = -Crate:GetForward()
		c = {
			pos = pos, ang = ang, br = {},
			up = up, d1 = up:Dot( Crate:LocalToWorld(vector_origin) ),
			f = f, d2 = f:Dot( Crate:LocalToWorld(vec01) ),
			nf = nf, d3 = nf:Dot( Crate:LocalToWorld(vec02) ),
		}
		Crate.zgo2_DrawCache = c
	end
	return c
end

local function DrawBranches(Crate, c)
	for spot, data in pairs(Crate.WeedBranches) do
		if not IsValid(data.ent) then
			local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")
			if not IsValid(ent) then continue end
			ent:Spawn()
			ent:SetNoDraw(true)
			// Creates / Updates the plants lua materials
			zgo2.Plant.UpdateMaterial(ent,zgo2.Plant.GetData(data.id))

			data.ent = ent

			if data.dried then
				// Disable normal leafs
				data.ent:SetBodygroup(4,1)

				// Enable shrunk leafs
				data.ent:SetBodygroup(6,1)
				data.ent:SetBodygroup(7,1)
				data.ent:SetBodygroup(8,1)

				// Disable hair
				data.ent:SetBodygroup(3,1)
			end
		else
			if data.ent.RndRotation == nil then data.ent.RndRotation = math.random(360) end
			if data.ent.SwenkRnd == nil then data.ent.SwenkRnd = math.random(-10,10) end

			//local wAng = Angle(math.sin(CurTime() + data.ent.RndRotation) * 2,data.ent.RndRotation + CurTime(),180 + (2 * math.sin(CurTime() + data.ent.RndRotation)))

			local sv = zgo2.Crate.Spots[spot]
			if sv == nil then
				// Emplacement inconnu : meme appel qu'avant (meme erreur, attrapee par le pcall)
				data.ent:SetPos(Crate:LocalToWorld(sv))
			end

			// Position et angle de la branche gardes tant que la caisse, l'emplacement et les tirages au hasard sont les memes
			local b = c.br[spot]
			if b == nil or b.sv ~= sv or b.r ~= data.ent.RndRotation or b.s ~= data.ent.SwenkRnd then
				b = { sv = sv, r = data.ent.RndRotation, s = data.ent.SwenkRnd }
				b.pos = Crate:LocalToWorld(sv)
				b.ang = Crate:LocalToWorldAngles(Angle(data.ent.RndRotation,data.ent.SwenkRnd,90))
				c.br[spot] = b
			end

			data.ent:SetPos(b.pos)
			data.ent:SetAngles(b.ang)

			data.ent:DrawModel()
		end
	end
end

local function ClipForward2(Crate, c)
	ClipPlane(c.nf, c.d3, DrawBranches, Crate, c)
end

local function ClipForward1(Crate, c)
	ClipPlane(c.f, c.d2, ClipForward2, Crate, c)
end

// CratePos : position de la caisse deja lue par PreDraw (facultatif)
function zgo2.Crate.Draw(Crate, CratePos)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	// Position the weedbranches on the rope
	if not Crate.WeedBranches then return end

	local c = DrawCache(Crate, CratePos or Crate:GetPos())

	ClipPlane(c.up, c.d1, ClipForward1, Crate, c)
end

