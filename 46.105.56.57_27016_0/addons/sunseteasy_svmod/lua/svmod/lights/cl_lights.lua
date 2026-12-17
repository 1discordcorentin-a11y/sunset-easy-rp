-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/lights/cl_lights.lua
-- @class SVMOD
-- @clientside

local spriteMaterial = Material("sprites/light_ignorez")

local function rotateAroundAxis(ang1, ang2)
	ang1:RotateAroundAxis(ang1:Forward(), ang2.p)
	ang1:RotateAroundAxis(ang1:Right(), ang2.r)
	ang1:RotateAroundAxis(ang1:Up(), ang2.y)

	return ang1
end

local vehicleList = {}
local renderList = {}

-- SUNSET PERF 24/09/2026 : une ProjectedTexture de phare = une passe de rendu de plus pour
-- tout ce qu'elle eclaire. Seuls le vehicule du joueur et les MAX_PT_HEADLIGHTS vehicules
-- les plus proches (phares allumes) en ont ; les autres gardent leurs sprites de phares.
local MAX_PT_HEADLIGHTS = 2
local tPTAllowed = {}      -- [vehicule] = true : droit aux ProjectedTexture de phares
local fNextPTSelect = 0

local function clearGroupPT(lights)
	if not lights then return end
	for _, l in ipairs(lights) do
		if l.ProjectedTexture and l.ProjectedTexture.Entity then
			if IsValid(l.ProjectedTexture.Entity) then l.ProjectedTexture.Entity:Remove() end
			l.ProjectedTexture.Entity = nil
		end
	end
end

-- Choix des vehicules qui gardent les ProjectedTexture de phares (2 fois par seconde)
local function selectHeadlightPT()
	local tNew = {}
	local ply = LocalPlayer()
	local own
	if IsValid(ply) then
		local seat = ply:GetVehicle()
		if SVMOD:IsVehicle(seat) then own = seat:SV_GetDriverSeat() end
	end
	local vEye = EyePos()
	local tCand = {}
	for _, veh in ipairs(renderList) do
		if IsValid(veh) and veh.SV_States and veh.SV_States.Headlights then
			if veh == own then
				tNew[veh] = true
			else
				tCand[#tCand + 1] = { veh = veh, d = veh:GetPos():DistToSqr(vEye) }
			end
		end
	end
	table.sort(tCand, function(a, b) return a.d < b.d end)
	for i = 1, math.min(MAX_PT_HEADLIGHTS, #tCand) do tNew[tCand[i].veh] = true end
	-- ceux qui perdent le droit : leurs ProjectedTexture de phares sont retirees
	for veh in pairs(tPTAllowed) do
		if not tNew[veh] and IsValid(veh) and veh.SV_Data then clearGroupPT(veh.SV_Data.Headlights) end
	end
	tPTAllowed = tNew
end

local function updateRenderList()
	local Position = LocalPlayer():GetPos()

	renderList = {}

	for _, v in ipairs(vehicleList) do
		if IsValid(v) then
			-- [OPTIM] 2000 units de portee (des sprites de phares sont invisibles
		-- au-dela ; etait ~5477)
		if v:WaterLevel() < 3 and v:GetPos():DistToSqr(Position) < 4000000 then
				table.insert(renderList, v)
				if not v.SV_IsRendered then
					-- SUNSET PERF 29/10/2026 : fonction du fichier et non la copie posee sur le vehicule a son
					-- chargement (apres un lua refresh, cette copie relancerait les anciens minuteurs)
					SVMOD.Metatable.SV_StartAlphaTimer(v)
					v.SV_IsRendered = true
				end
			elseif v.SV_IsRendered then
				v:SV_ClearProjectedTexture()
				SVMOD.Metatable.SV_StopAlphaTimer(v)
				v.SV_IsRendered = false
			end
		end
	end
end

local function startRender(bGarderPhase)
	-- [OPTIM] Ne rendre que la vraie passe monde : l'original redessinait
	-- toutes les lumieres pendant les passes profondeur ET skybox (2-3x/frame)
	hook.Add("PostDrawTranslucentRenderables", "SV_PostDrawVehicle", function(bDepth, bSky)
		if bDepth or bSky then return end
		SVMOD:Render()
	end)

	-- SUNSET PERF 29/10/2026 : au lua refresh, la prochaine mise a jour de la liste garde son heure.
	-- Relancer le minuteur decalait de 0 a 2 s les feux des vehicules qui entrent ou sortent de portee
	-- (et le depart de leurs gyrophares).
	local fReste = bGarderPhase and timer.TimeLeft("SV_Render")
	if fReste and fReste > 0 then
		timer.Create("SV_Render", fReste, 1, function()
			updateRenderList()
			timer.Create("SV_Render", 2, 0, updateRenderList)
		end)
	else
		timer.Create("SV_Render", 2, 0, updateRenderList)
	end
end

hook.Add("SV_Enabled", "SV_InitRenderVehicle", function()
	vehicleList = {}
	renderList = {}

	startRender()
end)

hook.Add("SV_Disabled", "SV_DestroyRenderVehicle", function()
	hook.Remove("PostDrawTranslucentRenderables", "SV_PostDrawVehicle")

	timer.Remove("SV_Render")
end)

hook.Add("SV_LoadVehicle", "SV_AddDrawHook", function(veh)
	table.insert(vehicleList, veh)
end)

hook.Add("SV_UnloadVehicle", "SV_RemoveDrawHook", function(veh)
	table.RemoveByValue(vehicleList, veh)

	if veh.SV_IsRendered then
		veh:SV_ClearProjectedTexture()
		SVMOD.Metatable.SV_StopAlphaTimer(veh)
		veh.SV_IsRendered = nil
	end
end)

-- SUNSET PERF 28/10/2026 : lua refresh de ce fichier en pleine partie. Les listes ci-dessus
-- repartaient vides et le timer SV_Render restait sur les anciennes : plus aucun feu de vehicule
-- jusqu'au prochain SV_Enabled. Si SVMod tourne deja, on reprend les vehicules charges (ceux qui
-- ont recu SV_LoadVehicle : SV_Data et SV_States poses) et on relance le rendu (memes noms de
-- hook et de timer : rien en double). La liste a portee de l'ancien timer = les vehicules marques
-- SV_IsRendered, dans le meme ordre. Les vehicules qui ont deja des ProjectedTexture de phares sont
-- remis dans tPTAllowed pour que la prochaine selection retire celles qui n'ont plus lieu.
do
	local tRendu = hook.GetTable().PostDrawTranslucentRenderables
	if tRendu and tRendu.SV_PostDrawVehicle then
		for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
			if IsValid(veh) and veh.SV_Data and veh.SV_States then
				vehicleList[#vehicleList + 1] = veh
				if veh.SV_IsRendered then renderList[#renderList + 1] = veh end
				for _, l in ipairs(veh.SV_Data.Headlights or {}) do
					if l.ProjectedTexture and l.ProjectedTexture.Entity then tPTAllowed[veh] = true break end
				end
			end
		end
		startRender(true)
	end
end

-- SUNSET PERF 30/10/2026 : 447 Ko/s de dechets a la capture joueur du 30/10 (SV_PostDrawVehicle).
-- Il restait un veh:LocalToWorld (un Vector neuf) par sprite et par image, et pour chaque
-- ProjectedTexture de phare un GetAngles, 3 Vector (Forward/Right/Up) et un LocalToWorld. Ces
-- resultats ne dependent que de la position et des angles du vehicule et de la position locale :
-- ils sont gardes tant que ces nombres sont exactement les memes (vehicules gares, gyrophares d'une
-- voiture de police a l'arret). Pose lue au plus une fois par vehicule et par passe, seulement s'il
-- dessine quelque chose : GetPos d'abord ; si elle a change, le vehicule a bouge et GetAngles n'est
-- pas lu (rien a reprendre). Chaque pose recoit un numero unique (iVersionPose) qui n'est garde que
-- si position ET angles sont confirmes identiques. DrawSprite, PixelVisible, SetAngles et SetPos
-- copient le Vector / l'Angle recu : le resultat garde n'est jamais modifie. Memes appels de
-- dessin, memes arguments, meme ordre. Tables a cles faibles : rien n'est ajoute dans SV_Data
-- (copie par l'editeur a l'envoi).
local tPoseVeh = setmetatable({}, { __mode = "k" })  -- [vehicule] = { x, y, z, p, y, r, angles lus, version }
local tPosMonde = setmetatable({}, { __mode = "k" }) -- [sprite / ligne / PT] = { [n] = { version, lx, ly, lz, resultat } }
local iVersionPose = 0
local vehPose, iPoseVer -- vehicule en cours dans SVMOD:Render, version de sa pose (nil = pas encore lue)

local function lireVersionPose(veh)
	local x, y, z = veh:GetPos():Unpack()
	local e = tPoseVeh[veh]
	if not e then
		e = {}
		tPoseVeh[veh] = e
	end
	if e[1] == x and e[2] == y and e[3] == z then
		local p, yw, r = veh:GetAngles():Unpack()
		if e[7] and e[4] == p and e[5] == yw and e[6] == r then return e[8] end
		e[4], e[5], e[6], e[7] = p, yw, r, true
	else
		e[1], e[2], e[3], e[7] = x, y, z, false
	end
	iVersionPose = iVersionPose + 1
	e[8] = iVersionPose
	return iVersionPose
end

-- veh:LocalToWorld(position or Vector(0, 0, 0)), garde par (pose, position locale)
local function posMonde(veh, tCle, n, position)
	if not iPoseVer then iPoseVer = lireVersionPose(veh) end
	local lx, ly, lz = 0, 0, 0
	if position then lx, ly, lz = position:Unpack() end
	local tN = tPosMonde[tCle]
	if not tN then
		tN = {}
		tPosMonde[tCle] = tN
	end
	local c = tN[n]
	if c and c[1] == iPoseVer and c[2] == lx and c[3] == ly and c[4] == lz then return c[5] end
	local vMonde = veh:LocalToWorld(position or Vector(0, 0, 0))
	if not c then
		c = {}
		tN[n] = c
	end
	c[1], c[2], c[3], c[4], c[5] = iPoseVer, lx, ly, lz, vMonde
	return vMonde
end

function SVMOD:Render()
	-- SUNSET PERF 24/09/2026 : selection des phares a ProjectedTexture
	if CurTime() >= fNextPTSelect then
		fNextPTSelect = CurTime() + 0.5
		selectHeadlightPT()
	end

	for _, veh in ipairs(renderList) do
		vehPose = nil -- SUNSET PERF 30/10/2026 : pose lue a la demande (voir posMonde)
		if not IsValid(veh) then return end
		vehPose, iPoseVer = veh, nil

		if veh.SV_States.Headlights then
			self:RenderLights(veh, veh.SV_Data.Headlights, not tPTAllowed[veh])
		end

		local HazardLightsState = veh:SV_GetHazardLightsState()
		local LeftBlinkerLightsState = veh:SV_GetLeftBlinkerState()
		local RightBlinkerLightsState = veh:SV_GetRightBlinkerState()
		if HazardLightsState or LeftBlinkerLightsState or RightBlinkerLightsState then
			if not veh.SV_BlinkersTimer or CurTime() >= veh.SV_BlinkersTimer then
				if not veh.SV_BlinkersDrawn then
					veh.SV_BlinkersDrawn = true
					veh:EmitSound("svmod/blinker/" .. (veh.SV_Data.Sounds.Blinkers or "normal") .. "_turn_on.wav")
				else
					veh.SV_BlinkersDrawn = false
					veh:EmitSound("svmod/blinker/" .. (veh.SV_Data.Sounds.Blinkers or "normal") .. "_turn_off.wav")
				end
				veh.SV_BlinkersTimer = CurTime() + 0.5
			end

			if veh.SV_BlinkersDrawn then
				if HazardLightsState or LeftBlinkerLightsState then
					self:RenderLights(veh, veh.SV_Data.Blinkers.LeftLights)
				end

				if HazardLightsState or RightBlinkerLightsState then
					self:RenderLights(veh, veh.SV_Data.Blinkers.RightLights)
				end
			end
		end

		-- SUNSET PERF 24/09/2026 : ProjectedTexture des clignotants retirees a l'extinction
		-- (elles restaient allumees jusqu'a ce que le vehicule sorte de portee)
		if not (HazardLightsState or LeftBlinkerLightsState) then clearGroupPT(veh.SV_Data.Blinkers.LeftLights) end
		if not (HazardLightsState or RightBlinkerLightsState) then clearGroupPT(veh.SV_Data.Blinkers.RightLights) end

		if veh.SV_States.BackLights then
			if not veh.SV_IsReversing then
				self:RenderLights(veh, veh.SV_Data.Back.BrakeLights)
			else
				-- TODO: Reversing sound
				self:RenderLights(veh, veh.SV_Data.Back.ReversingLights)
			end
		end

		-- SUNSET PERF 24/09/2026 : ProjectedTexture des feux stop / de recul retirees a l'extinction
		if not veh.SV_States.BackLights or veh.SV_IsReversing then clearGroupPT(veh.SV_Data.Back.BrakeLights) end
		if not (veh.SV_States.BackLights and veh.SV_IsReversing) then clearGroupPT(veh.SV_Data.Back.ReversingLights) end

		if veh.SV_States.FlashingLights then
			self:RenderLights(veh, veh.SV_Data.FlashingLights)
		end
	end
	vehPose = nil
end

local mathCos = math.cos
local mathSin = math.sin

-- SUNSET PERF 28/10/2026 : 161 Ko/s de dechets a la capture joueur du 28/10 : une Color neuve par
-- sprite de feu et par image, plus un Vector par point des lignes et des cercles de sprites.
-- Une couleur et un Vector reutilises (DrawSprite et LocalToWorld les lisent tout de suite) ;
-- memes valeurs que Color() (plafonnees a 255). Les vehicules gardent une copie de
-- SV_DrawSprite faite a leur chargement : RenderLights appelle directement drawSprite, pour que
-- le correctif s'applique aussi aux vehicules deja charges apres un lua refresh. Rendu identique.
local colSprite = Color(255, 255, 255, 255)
local vSprite = Vector(0, 0, 0)

-- SUNSET PERF 30/10/2026 : tCle / n = ou garder la position du monde (voir posMonde) ; sans tCle, ou
-- hors de SVMOD:Render (SV_DrawSprite), LocalToWorld comme avant.
local function drawSprite(veh, material, position, width, height, color, handler, tCle, n)
	if not handler then
		handler = util.GetPixelVisibleHandle()
	end

	local Position
	if tCle and veh == vehPose then
		Position = posMonde(veh, tCle, n, position)
	else
		Position = veh:LocalToWorld(position or Vector(0, 0, 0))
	end

	colSprite.r = math.min(tonumber(color.r or 255), 255)
	colSprite.g = math.min(tonumber(color.g or 255), 255)
	colSprite.b = math.min(tonumber(color.b or 255), 255)
	colSprite.a = math.min(tonumber(util.PixelVisible(Position, 1, handler) * color.a), 255)

	render.SetMaterial(material)
	render.DrawSprite(
		Position,
		width or 20,
		height or 20,
		colSprite
	)

	return handler
end

-- SUNSET PERF 29/10/2026 : clignotement des gyrophares sans minuteurs. L'ancien code relancait un
-- timer.Create (avec une fonction neuve) a chaque bascule de chaque sprite : 18 315 + 18 285
-- timer.Create en 5 min au recensement du 28/10 (~120/s a 74 joueurs, ~0,6 Ko/s de dechets par
-- sprite a la capture). Et SV_StopAlphaTimer ne retirait rien (boucle sur les champs d'une lumiere) :
-- les minuteurs des vehicules sortis de portee ou supprimes tournaient jusqu'a la deconnexion.
-- Meme machine a etats, avancee au dessin, sur le sprite : SV_AlphaProchain = CurTime de la prochaine
-- bascule (nil = arretee), SV_AlphaAllume = cette bascule allume (255, puis ActiveTime) ou eteint
-- (0, puis HiddenTime), SV_AlphaImage = derniere image ou elle a ete avancee. Sprite dessine a chaque
-- image : la bascule tombe a la meme image que le minuteur et la suivante part de cette image, comme
-- lui (meme motif, meme petite derive). Sprite pas dessine pendant un moment (gyrophares eteints,
-- hors de portee) : rattrapage aux durees exactes au retour. Color.a reste ecrit comme avant.

-- Une bascule (activeTime / hiddenTime de l'ancien code). Renvoie la duree jusqu'a la suivante, nil
-- si ce n'est pas un nombre (timer.Create plantait : le sprite restait dans cet etat).
local function basculerAlpha(sprite)
	local fDuree
	if sprite.SV_AlphaAllume then
		sprite.Color.a = 255
		fDuree = sprite.ActiveTime
	else
		sprite.Color.a = 0
		fDuree = sprite.HiddenTime
	end
	sprite.SV_AlphaAllume = not sprite.SV_AlphaAllume

	fDuree = tonumber(fDuree)
	if not fDuree then sprite.SV_AlphaProchain = nil end
	return fDuree
end

-- Bascules manquees pendant que le sprite n'etait pas dessine, aux durees exactes
local function rattraperAlpha(sprite, fNow)
	local fProchain = sprite.SV_AlphaProchain
	local fA, fH = tonumber(sprite.ActiveTime), tonumber(sprite.HiddenTime)
	local fCycle = (fA and fH) and (fA + fH) or 0
	-- cycles entiers sautes : meme etat a la fin
	if fCycle > 0 and fNow - fProchain >= fCycle then
		fProchain = fProchain + math.floor((fNow - fProchain) / fCycle) * fCycle
	end

	-- au plus 2 bascules restent ; borne pour les durees nulles ou negatives
	for _ = 1, 4 do
		if fNow < fProchain then break end
		local fDuree = basculerAlpha(sprite)
		if not fDuree then return end
		fProchain = fProchain + fDuree
	end
	sprite.SV_AlphaProchain = fProchain
end

local function avancerAlpha(sprite)
	local iImage = FrameNumber()
	local iVue = sprite.SV_AlphaImage
	if iVue == iImage then return end -- deja fait a cette image
	sprite.SV_AlphaImage = iImage

	local fNow = CurTime()
	if fNow < sprite.SV_AlphaProchain then return end

	if iVue == iImage - 1 then
		-- vu a l'image d'avant : une bascule, la suivante part de maintenant (comme le minuteur)
		local fDuree = basculerAlpha(sprite)
		if fDuree then sprite.SV_AlphaProchain = fNow + fDuree end
	else
		rattraperAlpha(sprite, fNow)
	end
end

local function demarrerAlpha(sprite, fNow, iImage)
	if not (sprite and sprite.ActiveTime and sprite.ActiveTime ~= 0) then return end

	-- l'ancien minuteur tournait encore jusqu'a ce redemarrage : on finit ses bascules d'abord
	if sprite.SV_AlphaProchain and fNow >= sprite.SV_AlphaProchain then rattraperAlpha(sprite, fNow) end

	sprite.SV_AlphaProchain = fNow + sprite.ActiveTime + (sprite.OffsetTime or 0)
	sprite.SV_AlphaAllume = true
	sprite.SV_AlphaImage = iImage
end

-- SUNSET PERF 30/10/2026 : rotateAroundAxis(veh:GetAngles(), PT.Angles or Angle(0, 0, 0)), garde par
-- (pose, angles du PT) ; cle 1 de tPosMonde[PT] (la 0 est sa position)
local function anglesPT(veh, tPT)
	if not iPoseVer then iPoseVer = lireVersionPose(veh) end
	local ang = tPT.Angles
	local ap, ay, ar = 0, 0, 0
	if ang then ap, ay, ar = ang:Unpack() end
	local tN = tPosMonde[tPT]
	if not tN then
		tN = {}
		tPosMonde[tPT] = tN
	end
	local c = tN[1]
	if c and c[1] == iPoseVer and c[2] == ap and c[3] == ay and c[4] == ar then return c[5] end
	local aMonde = rotateAroundAxis(veh:GetAngles(), ang or Angle(0, 0, 0))
	if not c then
		c = {}
		tN[1] = c
	end
	c[1], c[2], c[3], c[4], c[5] = iPoseVer, ap, ay, ar, aMonde
	return aMonde
end

-- SUNSET 09/12/2026 : un feu de la config peut porter "Bodygroup": "<nom>" (champ ignore par le SVMod
-- d'origine) : il n'est pas dessine quand ce bodygroup du vehicule n'est pas sur son premier modele
-- (gyrophare magnetique retire, par ex. la Passat banalisee). Index du bodygroup cherche une fois par
-- vehicule et par nom (-1 si le modele ne l'a pas : le feu reste affiche).
local function feuRetire(veh, sNom)
	local tIdx = veh.SV_BodygroupIdx
	if not tIdx then
		tIdx = {}
		veh.SV_BodygroupIdx = tIdx
	end
	local iIdx = tIdx[sNom]
	if not iIdx then
		iIdx = veh:FindBodygroupByName(sNom)
		tIdx[sNom] = iIdx
	end
	return iIdx >= 0 and veh:GetBodygroup(iIdx) ~= 0
end

-- SUNSET PERF 24/09/2026 : bNoPT = pas de ProjectedTexture pour ce groupe (sprites seuls)
function SVMOD:RenderLights(veh, lights, bNoPT)
	for _, v in ipairs(lights) do
		if v.Bodygroup and feuRetire(veh, v.Bodygroup) then goto suivant end

		if v.Sprite then
			local sprite = v.Sprite
			if sprite.SV_AlphaProchain then avancerAlpha(sprite) end
			sprite.Handler = drawSprite(veh,
				spriteMaterial,
				sprite.Position,
				sprite.Width,
				sprite.Height,
				sprite.Color,
				sprite.Handler,
				sprite, 0
			)
		end

		if v.SpriteLine then
			local spriteLine = v.SpriteLine

			local A = spriteLine.Position1
			local B = spriteLine.Position2
			local C = spriteLine.Position3 or spriteLine.Position2

			for i = 0, spriteLine.Count do
				if not spriteLine.Handler then
					spriteLine.Handler = {}
				end

				local t = i * 1 / spriteLine.Count

				vSprite:SetUnpacked(
					(1 - t)^2 * A.x + 2 * (1 - t) * t * B.x + t^2 * C.x,
					(1 - t)^2 * A.y + 2 * (1 - t) * t * B.y + t^2 * C.y,
					(1 - t)^2 * A.z + 2 * (1 - t) * t * B.z + t^2 * C.z
					-- A.x + (Vect.x / spriteLine.Count) * i,
					-- A.y + (Vect.y / spriteLine.Count) * i,
					-- A.z + (Vect.z / spriteLine.Count) * i
				)
				spriteLine.Handler[i] = drawSprite(veh,
					spriteMaterial,
					vSprite,
					spriteLine.Width,
					spriteLine.Height,
					spriteLine.Color,
					spriteLine.Handler[i],
					spriteLine, i
				)
			end
		end

		if v.SpriteCircle then
			local spriteCircle = v.SpriteCircle
			if spriteCircle.SV_AlphaProchain then avancerAlpha(spriteCircle) end

			spriteCircle.CurrentAngle = ((spriteCircle.CurrentAngle or 0) % 360) + (spriteCircle.Speed / (1 / FrameTime()) * 60)

			vSprite:SetUnpacked(
				spriteCircle.Position.x + mathCos(spriteCircle.CurrentAngle) * (spriteCircle.Radius / 5),
				spriteCircle.Position.y + mathSin(spriteCircle.CurrentAngle) * (spriteCircle.Radius / 5),
				spriteCircle.Position.z
			)

			spriteCircle.Handler = drawSprite(veh,
				spriteMaterial,
				vSprite,
				spriteCircle.Width,
				spriteCircle.Height,
				spriteCircle.Color,
				spriteCircle.Handler,
				spriteCircle, 0
			)
		end

		if v.ProjectedTexture and not bNoPT then
			if SVMOD.CFG.Lights.DrawProjectedLights and not v.ProjectedTexture.Entity then
				v.ProjectedTexture.Entity = veh:SV_CreateProjectedTexture(
					v.ProjectedTexture.Position,
					v.ProjectedTexture.Angles,
					v.ProjectedTexture.Color,
					v.ProjectedTexture.Size,
					v.ProjectedTexture.FOV
				)
			end

			if v.ProjectedTexture.Entity then
				if veh == vehPose then
					-- SUNSET PERF 30/10/2026 : angles et position gardes par (pose, Angles, Position)
					v.ProjectedTexture.Entity:SetAngles(anglesPT(veh, v.ProjectedTexture))
					v.ProjectedTexture.Entity:SetPos(posMonde(veh, v.ProjectedTexture, 0, v.ProjectedTexture.Position))
				else
					v.ProjectedTexture.Entity:SetAngles(rotateAroundAxis(veh:GetAngles(), v.ProjectedTexture.Angles or Angle(0, 0, 0)))
					v.ProjectedTexture.Entity:SetPos(veh:LocalToWorld(v.ProjectedTexture.Position or Vector(0, 0, 0)))
				end
				v.ProjectedTexture.Entity:Update()
			end
		end

		::suivant::
	end
end

-- @class SV_Vehicle

-- Draw a sprite on a vehicle.
-- @tparam Material material Material
-- @tparam Vector position World coordinates
-- @tparam number width Width
-- @tparam number height Height
-- @tparam Color color Color
-- @tparam "pixelvis handle t" handler PixVis handle
-- @internal
function SVMOD.Metatable:SV_DrawSprite(material, position, width, height, color, handler)
	return drawSprite(self, material, position, width, height, color, handler)
end

-- Creates a projected texture.
-- @tparam Vector position World coordinates
-- @tparam Angle angle Angle
-- @tparam Color color Color
-- @tparam number size Size
-- @tparam number fov Field of view
-- @internal
function SVMOD.Metatable:SV_CreateProjectedTexture(position, angle, color, size, fov)
	local PTexture = ProjectedTexture()

	PTexture:SetAngles(rotateAroundAxis(self:GetAngles(), angle or Angle(0, 0, 0)))
	PTexture:SetPos(self:LocalToWorld(position or Vector(0, 0, 0)))

	PTexture:Update()

	PTexture:SetEnableShadows(SVMOD.CFG.Lights.DrawShadows)
	PTexture:SetColor(color)
	PTexture:SetFarZ(size or 600)
	PTexture:SetFOV(fov or 110)
	PTexture:SetNearZ(32) -- lower than this value decreases framerate!
	PTexture:SetTexture("effects/flashlight001")

	PTexture:Update()

	return PTexture
end

-- Cleans the projected textures related to the vehicle.
-- @internal
function SVMOD.Metatable:SV_ClearProjectedTexture()
	local function ClearProjectedTexture(tab)
		for _, l in ipairs(tab) do
			if l.ProjectedTexture and l.ProjectedTexture.Entity then
				l.ProjectedTexture.Entity:Remove()
				l.ProjectedTexture.Entity = nil
			end
		end
	end

	ClearProjectedTexture(self.SV_Data.Headlights)
	ClearProjectedTexture(self.SV_Data.Back.BrakeLights)
	ClearProjectedTexture(self.SV_Data.Back.ReversingLights)
	ClearProjectedTexture(self.SV_Data.Blinkers.LeftLights)
	ClearProjectedTexture(self.SV_Data.Blinkers.RightLights)
end

-- Starts all alpha timer for transitions.
-- @internal
-- SUNSET PERF 29/10/2026 : plus de minuteurs, voir avancerAlpha. Premiere bascule (allume) apres
-- ActiveTime + OffsetTime, comme le premier minuteur ; Color.a garde sa valeur jusque-la.
function SVMOD.Metatable:SV_StartAlphaTimer()
	local fNow, iImage = CurTime(), FrameNumber()

	for _, v in ipairs(self.SV_Data.FlashingLights) do
		demarrerAlpha(v.Sprite, fNow, iImage)
		demarrerAlpha(v.SpriteCircle, fNow, iImage)
	end
end

-- Stops all alpha timer for transitions.
-- @internal
-- SUNSET PERF 29/10/2026 : l'ancienne version ne retirait aucun minuteur (ipairs sur une lumiere) :
-- le clignotement continuait hors de portee. Rien a arreter ici : il est rattrape au redemarrage.
function SVMOD.Metatable:SV_StopAlphaTimer()
end

-- SUNSET PERF 29/10/2026 : lua refresh depuis l'ancien code a minuteurs.
-- - Les vehicules charges gardent une copie des anciennes SV_StartAlphaTimer / SV_StopAlphaTimer
--   (posee a leur chargement, appelee par l'editeur) : remplacees par celles-ci.
-- - Leurs minuteurs SV_LightAlpha_<id>_<type>_<n> sont retires et repris tels quels : prochaine
--   bascule a la meme heure (timer.TimeLeft), allumage si Color.a ~= 255, extinction sinon (sauf si
--   le reste depasse ActiveTime : c'est le premier minuteur, qui allume).
-- - Ceux des vehicules deja supprimes ne sont plus joignables (pas de liste des minuteurs) : pendant
--   30 s, timer.Create ignore les noms SV_LightAlpha_*, que plus rien ne cree ; chacun s'arrete a sa
--   prochaine bascule (5 s au plus avec les reglages de l'editeur).
do
	local bAncienCode = not SVMOD.SV_AlphaSansMinuteur
	SVMOD.SV_AlphaSansMinuteur = true

	local tRendu = hook.GetTable().PostDrawTranslucentRenderables
	if bAncienCode and tRendu and tRendu.SV_PostDrawVehicle then
		local fNow, iImage = CurTime(), FrameNumber()

		local function reprendre(sprite, sNom)
			if not timer.Exists(sNom) then return end
			local fReste = timer.TimeLeft(sNom)
			timer.Remove(sNom)
			if not (sprite and sprite.Color and fReste) then return end

			sprite.SV_AlphaProchain = fNow + math.max(fReste, 0)
			sprite.SV_AlphaAllume = sprite.Color.a ~= 255 or fReste > (tonumber(sprite.ActiveTime) or 0)
			sprite.SV_AlphaImage = iImage
		end

		for _, veh in ipairs(vehicleList) do
			if IsValid(veh) and veh.SV_Data then
				veh.SV_StartAlphaTimer = SVMOD.Metatable.SV_StartAlphaTimer
				veh.SV_StopAlphaTimer = SVMOD.Metatable.SV_StopAlphaTimer

				local sId = "SV_LightAlpha_" .. veh:EntIndex()
				for i, v in ipairs(veh.SV_Data.FlashingLights) do
					reprendre(v.Sprite, sId .. "_Sprite_" .. i)
					reprendre(v.SpriteCircle, sId .. "_SpriteCircle_" .. i)
				end
			end
		end

		local fCreate = timer.Create
		local function fFiltre(sNom, ...)
			if isstring(sNom) and string.find(sNom, "SV_LightAlpha_", 1, true) == 1 then return end
			return fCreate(sNom, ...)
		end
		timer.Create = fFiltre
		timer.Simple(30, function()
			if timer.Create == fFiltre then timer.Create = fCreate end
		end)
	end
end
