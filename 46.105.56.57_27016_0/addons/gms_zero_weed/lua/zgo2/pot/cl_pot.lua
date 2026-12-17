-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/pot/cl_pot.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Pot = zgo2.Pot or {}
zgo2.Pot.List = zgo2.Pot.List or {}

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	The player can grow plants in pots if the bot has soil in it

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function zgo2.Pot.Initialize(Pot)
	timer.Simple(0.5,function()
		if not IsValid(Pot) then return end
		Pot.m_Initialized = true
		Pot.UpdateMaterials = nil
	end)
end

local ang = Angle(180, 90, -90)
local function DrawWarning(icon,color,txt)
	draw.RoundedBox(15, -150,65, 300, 300, zclib.colors["black_a200"])

	surface.SetDrawColor(color)
	surface.SetMaterial(zclib.Materials.Get(icon))
	surface.DrawTexturedRectRotated(0, 190, 250, 250, 0)

	draw.RoundedBox(15, -150,305, 300, 60, zclib.colors["black_a200"])
	draw.SimpleText(txt, zclib.GetFont("zclib_world_font_mediumsmall"), 0,  335,  zclib.colors["red01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function zgo2.Pot.DrawStatus(Pot,plant)
	local plant_id = plant:GetPlantID()
	local PlantData = zgo2.Plant.GetData(plant_id)
	if PlantData then
		draw.RoundedBox(10, -150,0, 300, 60, zclib.colors["ui00"])
		draw.SimpleText(PlantData.name, zclib.GetFont("zclib_world_font_mediumsmall"), 0,  30,  zclib.colors["text01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		if zgo2.Plant.HarvestReady(plant) then

			draw.RoundedBox(15, -150,140, 300, 60, zclib.colors["green01"])
			draw.RoundedBox(15, -150,140, 300, 60, zclib.colors["black_a100"])
			draw.SimpleText(zgo2.language[ "Harvest Ready" ], zclib.GetFont("zclib_world_font_mediumsmall"), 0,  170,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)


			// This is the time our plant stayed in the HarvestReady State
			local ExtraTime = CurTime() - plant:GetGrowCompletedTime()

			// Calculate how much more thc the weed will get because of longer grow time
			local thc_boost = zgo2.config.Plant.thc_bonus_boost or 10
			local thc_time = zgo2.config.Plant.thc_bonus_time or 300
			local ExtraTHC = math.Clamp((thc_boost / thc_time) * ExtraTime, 0, thc_boost)

			draw.RoundedBox(15, -150,70, 300, 60, zclib.colors["yellow01"])
			draw.RoundedBox(15, -150,70, 300, 60, zclib.colors["black_a100"])
			draw.SimpleText("THC: " .. PlantData.weed.thc + math.Round(ExtraTHC) .. "%", zclib.GetFont("zclib_world_font_medium"), 0, 100, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			local water_limit = zgo2.Pot.GetWaterLimit(Pot)
			local water_stored = Pot:GetWater()
			zgo2.util.DrawBar(300, 60, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "blue02" ], 0, 210, (1 / water_limit) * water_stored)
			draw.SimpleText(water_limit .. "/" .. water_stored, zclib.GetFont("zclib_world_font_medium"), 0, 240, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else

			// Does the plant have enough light?
			if plant:GetLightLevel() == 0 then
				DrawWarning("zgo2_icon_light",zclib.colors["red01"],zgo2.language[ "Missing Light!" ])
				return
			end

			// Does the plant have the correct light color?
			if plant:GetLightLevel() == 3 then
				DrawWarning("zgo2_icon_light",PlantData.grow.pref_lightcolor_color,zgo2.language[ "Wrong Color!" ])
				return
			end

			// Is the plant overheated?
			if plant:GetLightLevel() == 2 then
				DrawWarning("icon_hot",zclib.colors["red01"],zgo2.language[ "Overheat!" ])
				return
			end

			// Is the plant to close to other plants?
			if Pot:GetIsCramped() then
				DrawWarning("zgo2_pot_proximity",zclib.colors["red01"],zgo2.language[ "Is cramped!" ])
				return
			end

			// Does the plant have enough water?
			local needWater = zgo2.Plant.GetWaterNeed(plant_id)
			needWater = needWater / zgo2.Plant.GetGrowTime(plant_id,plant)
			if Pot:GetWater() < needWater then
				DrawWarning("zgo2_icon_water",zclib.colors["red01"],zgo2.language[ "Missing Water!" ])
				return
			end

			zgo2.util.DrawBar(300,60,zclib.Materials.Get("zgo2_icon_weed"), zclib.colors[ "green01" ],0, 70, (1 / zgo2.Plant.GetGrowTime(plant_id,plant)) * plant:GetGrowProgress())
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

			local water_limit = zgo2.Pot.GetWaterLimit(Pot)
			local water_stored = Pot:GetWater()
			zgo2.util.DrawBar(300, 60, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "blue02" ], 0, 140, (1 / water_limit) * water_stored)
			draw.SimpleText(water_limit .. "/" .. water_stored, zclib.GetFont("zclib_world_font_medium"), 0, 170, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

function zgo2.Pot.OnDraw(Pot)

	//if not Pot.m_Initialized then return end
	Pot:DrawModel()

	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Pot:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
	if not Pot.m_Initialized then return end
	if not LocalPlayer().zgo2_Initialized then return end

	local scale = Pot:GetModelScale()
	local min,max = Pot:GetRenderBounds()

	cam.Start3D2D(Pot:LocalToWorld(Vector(-max.y, 0, 15.5 * scale)), Pot:LocalToWorldAngles(ang), 0.03)
		local plant = Pot:GetPlant()
		if IsValid(plant) then
			zgo2.Pot.DrawStatus(Pot,plant)
		else
			local water_limit = zgo2.Pot.GetWaterLimit(Pot)
			local water_stored = Pot:GetWater()
			zgo2.util.DrawBar(300, 60, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "blue02" ], 0, 140, (1 / water_limit) * water_stored)
			draw.SimpleText(water_limit .. "/" .. water_stored, zclib.GetFont("zclib_world_font_medium"), 0, 170, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end

function zgo2.Pot.Think(Pot)
	if not Pot.m_Initialized then return end
	if not LocalPlayer().zgo2_Initialized then return end

	if not zgo2.Pot.List[Pot] then
		zgo2.Pot.List[Pot] = true
	end

	// If the weed inside the bong changes then we need to update the weed material again
	if Pot:GetPotID() ~= Pot.LastPotID then
		Pot.LastPotID = Pot:GetPotID()
		Pot.UpdateMaterials = nil
	end
end

-- SUNSET PERF 24/09/2026 : la texture d'un type de pot est commune a tous les pots de ce type,
-- on ne la regenere qu'une fois par type et par seconde (avant : une fois par pot entrant dans le champ de vision)
local PotRebuildNext = setmetatable({}, { __mode = "k" })

-- SUNSET PERF 29/10/2026 : capture du 28/10 (~90 joueurs) : zgo2_pot_draw 218 Ko/s.
-- zclib.util.IsInsideViewCone cree 5 Vector par appel, plus EyePos/EyeAngles a chaque pot.
-- Meme calcul ici avec les memes operations du moteur (Set/Sub/Dot/Mul/Length, en float) sur des
-- Vector reutilises, et l'oeil lu une fois par image (il ne bouge pas pendant la boucle).
local vConeA, vConeB = Vector(), Vector()
local function InsideViewCone(pos, eyepos, dir, view_distance, cone_rad)
	vConeA:Set(pos)
	vConeA:Sub(eyepos)
	local cone_dist = vConeA:Dot(dir)
	local cone_radius = (cone_dist / view_distance) * cone_rad
	vConeB:Set(dir)
	vConeB:Mul(cone_dist)
	vConeA:Sub(vConeB)
	return vConeA:Length() < cone_radius
end

function zgo2.Pot.PreDraw()
	if not LocalPlayer().zgo2_Initialized then return end
	local vEye, vDir
    for ent,_ in pairs(zgo2.Pot.List) do
        if not IsValid(ent) then
			-- SUNSET PERF 24/09/2026 : retire les pots supprimes (la liste n'etait jamais videe)
			zgo2.Pot.List[ent] = nil
			continue
		end

		-- SUNSET PERF 24/09/2026 : pot hors PVS retire de la liste, zgo2.Pot.Think le remet a son retour
		if ent:IsDormant() then
			ent.UpdateMaterials = nil
			zgo2.Pot.List[ent] = nil
			-- SUNSET PERF 29/10/2026 : le Think du pot est espace tant qu'il est dans la liste (entities/zgo2_pot/cl_init.lua) :
			-- on le relance pour qu'il remette le pot dans la liste des son retour, comme avant
			ent:SetNextClientThink(CurTime())
			continue
		end

		if not ent.m_Initialized then continue end

		-- SUNSET PERF 29/10/2026 : suivi du PotID fait ici a chaque image (avant : zgo2.Pot.Think, juste avant dans la meme image)
		if ent:GetPotID() ~= ent.LastPotID then
			ent.LastPotID = ent:GetPotID()
			ent.UpdateMaterials = nil
		end

        // If we cant see the Plant then skip
		if not vEye then vEye, vDir = EyePos(), EyeAngles():Forward() end
        if InsideViewCone(ent:GetPos(),vEye,vDir,1000,2000) == false then
			ent.UpdateMaterials = nil
            continue
        end

		if ent.UpdateMaterials then continue end
		ent.UpdateMaterials = true

		local PotData = zgo2.Pot.GetData(ent:GetPotID())
		if not PotData then continue end

		// Rebuild material to be save
		-- SUNSET PERF 24/09/2026 : une regeneration par type de pot et par seconde au plus
		local now = RealTime()
		local nextRebuild = PotRebuildNext[PotData]
		if nextRebuild == nil or now >= nextRebuild then
			PotRebuildNext[PotData] = now + 1
			zgo2.Pot.RebuildMaterial(PotData)
		end

		// Update world model texture
		zgo2.Pot.ApplyMaterial(ent,PotData)
    end
end
zclib.Hook.Remove("PreDrawHUD", "zgo2_pot_draw")
zclib.Hook.Add("PreDrawHUD", "zgo2_pot_draw", function() zgo2.Pot.PreDraw() end)

