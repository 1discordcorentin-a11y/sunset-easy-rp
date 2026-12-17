-- oink.industries
-- lua source: addons/opti_wks_petsbase/lua/autorun/client/dpets_cl.lua
local IsValid = IsValid
local ents = ents
local Entity = Entity

DPets = DPets or {}
local disabledCvar = CreateConVar("dpets_disabled", "0", FCVAR_ARCHIVE, "Disable all pets.")

local curPl = 1
local maxPl = game.MaxPlayers()
hook.Add("Tick", "DPets_UpdatePets", function()
	local ply = Entity(curPl)
	curPl = curPl + 1
	if curPl > maxPl then curPl = 1 end

	if not IsValid(ply) then return end

	local key = ply:GetNWString("DPets_Pet")
	local petsDisabled = disabledCvar:GetBool() or DPets.ConVars.HidePets:GetBool()

	if IsValid(ply.DPets_Spawned) then
		if petsDisabled then
			ply.DPets_Spawned:Remove()

			return
		end
		if ply.DPets_Spawned.DPetClass == key then return end

		ply.DPets_Spawned:Remove()
	end
	if petsDisabled or key == "" or not DPets.List[key] then return end

	local ent = ents.CreateClientside("defcon_pet")
	ply.DPets_Spawned = ent
	ent:SetModel(DPets.List[key].Model)

	ent.DPetClass = key
	ent.DPetTable = DPets.List[key]
	ent.Owner = ply
	ent:SetPos(ply:GetPos())
	ent:Spawn()
end)

local background = Color(0, 0, 0, 175)
local text = Color(255, 255, 255)

local border = 5
local DrawDist = 200^2
local Font = "DermaLarge"

local cacheBounds = {}
-- SUNSET PERF 29/10/2026 : capture joueur du 28/10 23h47 : 75 Ko/s, presque tout dans player.GetAll() (une
-- table neuve de ~100 joueurs a chaque image). player.Iterator() parcourt la meme liste, dans le meme
-- ordre, gardee par GMod jusqu'a l'arrivee ou au depart d'un joueur. Le haut du pet est calcule dans un
-- Vector reutilise (petPos + bornes = memes additions).
local vPetTop = Vector(0, 0, 0)
hook.Add("HUDPaint", "DrawPetsNames", function()
	local lPly = LocalPlayer()
	local lPly_Pos = lPly:GetPos()
	local now = RealTime()

	surface.SetFont(Font)

	for i, ply in player.Iterator() do
		local pet = ply.DPets_Spawned
		if not IsValid(pet) then continue end

		local n = ply:GetNWString("DPets_Name")
		if n == "" then continue end

		local petPos = pet:GetPos()
		if lPly_Pos:DistToSqr(petPos) > DrawDist then continue end

		-- Occlusion mise en cache: la TraceLine ne tourne plus a chaque frame
		-- mais ~5x/sec par pet. En zone dense (spawn) ca divise fortement le cout.
		if not pet.NextVisCheck or now >= pet.NextVisCheck then
			pet.NextVisCheck = now + 0.2
			local tr = util.TraceLine{
				start = lPly_Pos,
				endpos = petPos,
				filter = lPly
			}
			pet.Visible = not tr.Hit
		end
		if not pet.Visible then continue end

		local class = pet.DPetClass
		if not cacheBounds[class] then
			local _, max = pet:GetRenderBounds()
			cacheBounds[class] = Vector(0, 0, max.z)
		end

		vPetTop:Set(petPos)
		vPetTop:Add(cacheBounds[class])
		local pos = vPetTop:ToScreen()
		local yPos = pos.y - 25

		-- surface.GetTextSize = simple mesure (0 rendu), au lieu de dessiner
		-- le texte une fois en transparent juste pour connaitre sa taille.
		local x, y = surface.GetTextSize(n)
		draw.RoundedBox(0, (pos.x - x/2) - border, (yPos - y/2) - border, x + border*2, y + border*2, background)
		draw.SimpleText(n, Font, pos.x, yPos, text, 1, 1)
	end
end)
