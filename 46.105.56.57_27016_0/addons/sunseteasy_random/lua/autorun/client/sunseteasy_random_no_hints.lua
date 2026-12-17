-- oink.industries
-- lua source: addons/sunseteasy_random/lua/autorun/client/sunseteasy_random_no_hints.lua
-- =====================================================================
--  Sunset EasyRP — Divers (sunseteasy_random)
--  DÉSACTIVE LES "ASTUCES" GMod (hints Sandbox/DarkRP) chez les joueurs.
--
--  Ce sont les boîtes « ASTUCE / HINT » (ampoule + barre de progression)
--  qui spamment l'écran. Approche combinée pour être fiable quel que
--  soit l'ordre de chargement / la version de GMod :
--    1) on coupe le convar officiel (le toggle du menu contexte),
--    2) on neutralise GAMEMODE:AddHint (mise en file) + ShowHint (affichage),
--    3) on vide via SuppressHint les astuces déjà en file,
--    4) on réapplique au chargement + quelques fois après (ajouts tardifs).
--
--  CÔTÉ CLIENT : affichage 100 % client. Le fichier dans
--  lua/autorun/client/ est envoyé à tous les joueurs par le serveur.
-- =====================================================================

-- Noms possibles du convar "Hints" coché/décoché dans le menu contexte.
-- On ne touche que ceux qui existent réellement (pas de spam console).
local HINT_CONVARS = { "cl_showhints", "cl_drawhints", "cl_hints", "gmod_showhints" }

-- Noms des astuces intégrées GMod (pour purger celles déjà en file).
local HINT_NAMES = {
    "Welcome", "Sandbox", "OpenSpawnMenu", "SpawnMenu", "Tools", "Toolgun",
    "Camera", "Physgun", "PhysgunFreeze", "PhysgunUnFreeze", "Use", "Reload",
    "OpenContext", "ContextMenu", "Context", "Drawing", "Hints", "DrawingHints",
}

local function disableHints()
    -- 1) Le toggle officiel (convar du menu contexte) → 0.
    for i = 1, #HINT_CONVARS do
        local cv = GetConVar(HINT_CONVARS[i])
        if cv then cv:SetInt(0) end
    end

    local gm = GAMEMODE or GM
    if not gm then return end

    -- 2) Purge les astuces déjà mises en file (AVANT de couper AddHint).
    if isfunction(gm.SuppressHint) then
        for i = 1, #HINT_NAMES do
            pcall(gm.SuppressHint, gm, HINT_NAMES[i])
        end
    end

    -- 3) Neutralise la mise en file ET l'affichage de toute future astuce.
    gm.AddHint  = function() end
    gm.ShowHint = function() end
end

-- Immédiat + aux moments sûrs où le gamemode / les convars existent.
disableHints()
hook.Add("Initialize",     "sunseteasy_random_kill_hints", disableHints)
hook.Add("InitPostEntity", "sunseteasy_random_kill_hints", disableHints)
hook.Add("OnReloaded",     "sunseteasy_random_kill_hints", disableHints) -- après lua_reload

-- Réapplique quelques fois après le chargement (astuces ajoutées tardivement).
for _, t in ipairs({ 0.5, 1, 2, 4, 8 }) do
    timer.Simple(t, disableHints)
end

