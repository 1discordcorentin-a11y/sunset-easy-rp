-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/modules/cl_ins2_holosights_bv.lua
-- TFA INS2 Holosights BV - OPTIMIZED for 100 players
-- Added distance check, cached materials

TFA.INS2 = TFA.INS2 or {}

local useStencils = true
local RENDER_DISTANCE_SQR = 2500 * 2500

local STENCIL_REF = 54

local function defineCanvas(ref)
	render.UpdateScreenEffectTexture()
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_REPLACE)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(ref or STENCIL_REF)
end

local function drawOn()
	render.SetStencilCompareFunction(STENCIL_EQUAL)
end

local function stopCanvas()
	render.SetStencilEnable(false)
end

local CachedMaterials = {}

function TFA.INS2.DrawHoloSight(wep, texture, parent, p, a, s)
	-- Distance check for other players' weapons
	if IsValid(wep) and IsValid(wep.Owner) then
		local ply = LocalPlayer()
		if IsValid(ply) and wep.Owner ~= ply then
			local distSqr = ply:GetPos():DistToSqr(wep.Owner:GetPos())
			if distSqr > RENDER_DISTANCE_SQR then
				return
			end
		end
	end

	if not CachedMaterials[texture] then
		CachedMaterials[texture] = Material(texture, "noclamp nocull smooth")
	end

	if wep.VMRedraw then return end
	wep.VMRedraw = true

	local model
	if isstring(parent) and wep.VElements and wep.VElements[parent] and wep.VElements[parent].curmodel then
		model = wep.VElements[parent].curmodel
	end

	if useStencils and IsValid(model) then
		defineCanvas()
		render.SetBlend(0)
		model:DrawModel()
		render.SetBlend(1)
		drawOn()
	end

	render.OverrideDepthEnable(true, true)
	render.SetMaterial(CachedMaterials[texture])
	
	a = Angle(a)
	a:RotateAroundAxis(a:Right(), 90)
	render.DrawQuadEasy(p, a:Forward(), s * 2, s * 2, color_white, a.r + 90)

	render.OverrideDepthEnable(false, false)

	if useStencils and IsValid(model) then
		stopCanvas()
	end

	wep.VMRedraw = false
end

local sights = {}

function TFA.INS2.GetHoloSightReticle(sighttype, rel)
	if isstring(sighttype) and sights[sighttype] then
		local data = table.Copy(sights[sighttype])
		data.rel = rel or sighttype
		data.yuri = true
		return data
	end
	return nil
end

function TFA.INS2.AddHoloSightType(name, material, dist, size, bone)
	assert(name and material and dist and size)

	local tbl = sights[name] or {}
	tbl.type = "Quad"
	tbl.bone = bone or tbl.bone or "A_RenderReticle"
	tbl.pos = Vector(dist, 0, 0)
	tbl.angle = Angle(90, 0, 0)
	tbl.size = size
	tbl.draw_func_outer = function(wep, p, a, s) TFA.INS2.DrawHoloSight(wep, material, name, p, a, s) end
	tbl.active = false

	sights[name] = tbl
end

hook.Add("TFAAttachmentsLoaded", "!TFA_INS2_HoloSights", function()
	sights["debug"] = { 
		type = "Quad", 
		bone = "A_RenderReticle", 
		pos = Vector(0, 0, 0), 
		angle = Angle(90, 0, 0), 
		size = 0.5, 
		draw_func_outer = function(wep, p, a, s) 
			TFA.INS2.DrawHoloSight(wep, "models/weapons/tfa_ins2/optics/mk4_crosshair", nil, p, a, s) 
		end, 
		active = true
	}

	if not render.SupportsPixelShaders_1_4() or not render.SupportsPixelShaders_2_0() or not render.SupportsVertexShaders_2_0() then
		print("[TFA INS2] Your GPU does not support stencils - falling back to flat sights.")
		useStencils = false

		TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 0, 0.075, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 0, 0.15, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, .025, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_rmr", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, 0.035, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_microaimpoint", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, 0.035, "A_RenderReticle")
		return
	end

	TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 4, 0.15, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 7, 0.28, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, .05, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_rmr", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, 0.1, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_microaimpoint", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, 0.2, "A_RenderReticle")
end)

