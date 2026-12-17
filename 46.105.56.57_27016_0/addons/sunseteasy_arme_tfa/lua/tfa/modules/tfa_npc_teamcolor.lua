-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/tfa_npc_teamcolor.lua
local ENTMETA = FindMetaTable("Entity")
local PLYMETA = FindMetaTable("Player")
local NPCMETA = FindMetaTable("NPC")

local IsValid = ENTMETA.IsValid

local Alive = PLYMETA.Alive
local GetActiveWeapon = PLYMETA.GetActiveWeapon
local GetAimVector = PLYMETA.GetAimVector
local GetShootPos = PLYMETA.GetShootPos

local Disposition = NPCMETA.Disposition

local util_TraceLine = util.TraceLine
local MASK_SHOT = MASK_SHOT

if SERVER then
	util.AddNetworkString("TFA_NPC_DISP")

	-- [OPTIM] L'original tracait une ligne PLEINE MAP par joueur A CHAQUE TICK
	-- (juste pour la couleur du viseur sur les NPC) : ~0.23 ms/tick a 62 joueurs.
	-- Throttle a 4x/s par joueur : imperceptible (couleur du viseur mise a jour
	-- en 0.25s max), cout divise par ~5. Caches en clefs faibles (pas de fuite).
	local NPCDispCacheSV = setmetatable({}, { __mode = "k" })
	local trNPCOut = {}
	local trNPC = { mask = MASK_SHOT, output = trNPCOut }

	-- SUNSET PERF 29/10/2026 : capture du 28/10 (85 joueurs) : ce hook PlayerPostThink coutait
	-- encore 0,177 ms/tick, appele a chaque commande de chaque joueur juste pour tester son
	-- minuteur. Remplace par un hook Tick qui prend un joueur sur 4 a chaque tick (16 ticks/s) :
	-- chaque joueur est toujours trace toutes les 0,25 s, et les traces restent etalees.
	local TRANCHES = math.max(1, math.Round(0.25 / engine.TickInterval()))
	local tranche = 0

	-- SUNSET PERF 29/10/2026 (2) : capture du 29/10 02h38 (46 joueurs) : encore 0,12 ms/tick,
	-- presque tout dans le trace pleine map (MASK_SHOT) ci-dessous. Il ne sert que s'il touche
	-- un PNJ (35 sur rp_rockford, presque tous des PNJ de boutique). Avant de tracer : le trait
	-- passe-t-il dans la sphere englobante, tres agrandie, d'au moins un PNJ ? Sinon il ne peut
	-- en toucher aucun, et l'original ne faisait alors rien (ni message ni cache). Positions des
	-- PNJ relues a chaque tick ou un trace est demande, et apres chaque creation / suppression
	-- de PNJ : meme resultat que l'original.
	-- (pas ENTMETA.IsNPC : celui d'Entity rend toujours faux, c'est la metatable NPC qui
	-- rend vrai -> appel par methode)
	local WorldSpaceCenter, BoundingRadius = ENTMETA.WorldSpaceCenter, ENTMETA.BoundingRadius
	local function IsNPC(e) return e:IsNPC() end
	local engine_TickCount = engine.TickCount
	local LONGUEUR = 0xffff

	TFA.SunsetPNJ = TFA.SunsetPNJ or setmetatable({}, { __mode = "k" }) -- [pnj] = true
	local tPNJ = TFA.SunsetPNJ
	for _, e in ipairs(ents.GetAll()) do
		if IsNPC(e) then tPNJ[e] = true end -- lua refresh
	end
	local tX, tY, tZ, tR2, nPNJ = {}, {}, {}, {}, 0
	local iTickPNJ = -1

	hook.Add("OnEntityCreated", "TFA_NPCDispositionSync", function(ent)
		if IsNPC(ent) then
			tPNJ[ent] = true
			iTickPNJ = -1
		end
	end)
	hook.Add("EntityRemoved", "TFA_NPCDispositionSync", function(ent)
		if tPNJ[ent] then
			tPNJ[ent] = nil
			iTickPNJ = -1
		end
	end)

	-- SUNSET PERF 29/10/2026 : controle continu du 29/10 au soir : 25 Ko/s de dechets, un Vector
	-- (WorldSpaceCenter) par PNJ a chaque tick. Positions relues tous les RELECTURE ticks
	-- seulement (et toujours apres une creation / suppression de PNJ) ; la sphere est agrandie de
	-- MARGE unites, plus que le chemin d'un PNJ qui court pendant ce temps (~300 u/s) : un trait
	-- qui pourrait toucher un PNJ passe toujours le test, le trace reste celui de l'original.
	local RELECTURE, MARGE = 4, 256
	local function majPNJ()
		local iTick = engine_TickCount()
		if iTickPNJ ~= -1 and iTick >= iTickPNJ and iTick - iTickPNJ < RELECTURE then return end
		iTickPNJ = iTick
		nPNJ = 0
		for e in pairs(tPNJ) do
			if IsValid(e) then
				local c = WorldSpaceCenter(e)
				local r = BoundingRadius(e) * 2 + 32 + MARGE
				nPNJ = nPNJ + 1
				tX[nPNJ], tY[nPNJ], tZ[nPNJ], tR2[nPNJ] = c.x, c.y, c.z, r * r
			end
		end
	end

	-- Le segment s -> s + d * LONGUEUR passe-t-il dans la sphere d'un PNJ ?
	local function versUnPNJ(sx, sy, sz, dx, dy, dz)
		majPNJ()
		local dd = dx * dx + dy * dy + dz * dz
		if dd <= 0 then return true end
		for i = 1, nPNJ do
			local vx, vy, vz = tX[i] - sx, tY[i] - sy, tZ[i] - sz
			local t = (vx * dx + vy * dy + vz * dz) / dd
			if t < 0 then t = 0 elseif t > LONGUEUR then t = LONGUEUR end
			local ex, ey, ez = vx - dx * t, vy - dy * t, vz - dz * t
			if ex * ex + ey * ey + ez * ez <= tR2[i] then return true end
		end
		return false
	end

	local function PlayerPostThink(ply)
		if not Alive(ply) then return end

		local wep = GetActiveWeapon(ply)
		if not IsValid(wep) or not wep.IsTFAWeapon then return end

		if not NPCDispCacheSV[ply] then
			NPCDispCacheSV[ply] = setmetatable({}, { __mode = "k" })
		end

		-- SUNSET PERF 28/10/2026 : table de trace et de resultat reutilisees, fin du
		-- trait calculee sur place (avant : 2 tables et 2 Vector de plus par trace)
		local vStart = GetShootPos(ply)
		local vEnd = GetAimVector(ply)
		if not versUnPNJ(vStart.x, vStart.y, vStart.z, vEnd.x, vEnd.y, vEnd.z) then return end
		vEnd:Mul(0xffff)
		vEnd:Add(vStart)
		trNPC.start, trNPC.endpos, trNPC.filter = vStart, vEnd, ply
		util_TraceLine(trNPC)
		local targent = trNPCOut.Entity
		trNPC.filter = nil

		if IsValid(targent) and type(targent) == "NPC" then
			local disp = Disposition(targent, ply)

			if not NPCDispCacheSV[ply][targent] or NPCDispCacheSV[ply][targent] ~= disp then
				NPCDispCacheSV[ply][targent] = disp

				net.Start("TFA_NPC_DISP")
				net.WriteEntity(targent)
				net.WriteUInt(disp, 3)
				net.Send(ply)
			end
		end
	end

	local function NPCDispositionTick()
		tranche = tranche % TRANCHES + 1

		local _, plys = player.Iterator()

		for i = tranche, #plys, TRANCHES do
			local ply = plys[i]

			-- la liste en cache peut garder un joueur qui vient de partir
			if IsValid(ply) then
				PlayerPostThink(ply)
			end
		end
	end

	hook.Remove("PlayerPostThink", "TFA_NPCDispositionSync")
	hook.Add("Tick", "TFA_NPCDispositionSync", NPCDispositionTick)
else
	local NPCDispCacheSV = {}
	net.Receive("TFA_NPC_DISP", function()
		local ent = net.ReadEntity()
		local disp = net.ReadUInt(3)

		NPCDispCacheSV[ent] = disp
	end)

	function TFA.GetNPCDisposition(ent)
		return NPCDispCacheSV[ent]
	end
end
