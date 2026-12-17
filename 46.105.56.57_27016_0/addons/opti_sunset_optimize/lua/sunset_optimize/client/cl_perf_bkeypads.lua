-- oink.industries
-- lua source: addons/opti_sunset_optimize/lua/sunset_optimize/client/cl_perf_bkeypads.lua
-- SUNSET PERF 24/09/2026 : ecrans 3D2D des keypads (Billy's Keypads)
-- En mode "auto" (defaut), bKeypads ne coupe les ecrans lointains que si le joueur tombe
-- sous ~45 FPS : au-dessus, chaque keypad a l'ecran dessine son interface complete, a
-- toute distance (1 a 4 ms par image dans les rues de bases).
-- Ici on applique TOUJOURS le fondu de distance deja prevu par l'addon (reglage
-- "optimizations_3d2d_distance", 1000 par defaut), sans activer ses autres degradations
-- "potato" (pluie Matrix, arc-en-ciel, etincelles...) : bKeypads.Performance:Optimizing()
-- n'est pas touche. Un joueur qui a choisi "Aucune" optimisation garde un rendu complet.
-- Aucun fichier de gms_bkeypads n'est modifie (un upload a chaud y efface les liens keypad-porte).

-- Copie de ENT:CanDraw3D2D (gms_bkeypads/lua/entities/bkeypad/cl_init.lua), seule la
-- condition du fondu change : reglage different de "none" au lieu de Optimizing().
local function CanDraw3D2D(self)
	if halo.RenderedEntity() == self then return end

	local entPos = self:GetPos()
	if not entPos:ToScreen().visible then return false end

	local alpha = surface.GetAlphaMultiplier()
	if self:EntIndex() ~= -1 and bKeypads.Settings:Get("optimizations") ~= "none" then
		alpha = alpha * bKeypads.ease.InOutSine(bKeypads.Performance:Alpha3D2D(entPos:DistToSqr(LocalPlayer():GetPos())))
	end

	return alpha > 0, alpha
end

local function apply()
	if not bKeypads or not bKeypads.Performance or not bKeypads.Settings or not bKeypads.ease then return end

	local stored = scripted_ents.GetStored("bkeypad")
	if not stored or not stored.t then return end

	-- Keypads crees plus tard : copies depuis la classe
	stored.t.CanDraw3D2D = CanDraw3D2D

	-- Keypads deja presents : la fonction a ete copiee dans leur table a la creation
	for _, ent in ipairs(ents.FindByClass("bkeypad")) do
		ent.CanDraw3D2D = CanDraw3D2D
	end
end

hook.Add("InitPostEntity", "SunsetPerf.bKeypads.Distance3D2D", apply)

-- Rechargement du fichier en cours de partie
if IsValid(LocalPlayer()) then apply() end

