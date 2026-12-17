-- oink.industries
-- lua source: addons/sunseteasy_random/lua/autorun/sunseteasy_random_anti_bhop.lua
-- =====================================================================
--  Sunset EasyRP — Divers (sunseteasy_random)
--  ANTI BHOP.
--
--  Un joueur qui enchaîne 3 sauts d'affilée ne peut plus sauter pendant
--  2 secondes. Deux sauts sont « d'affilée » s'ils sont séparés de moins
--  de CONFIG.ecart_max secondes (un saut dure ~0,7 s en l'air : 1 s laisse
--  0,3 s au sol, ce qu'un bhopper ne dépasse jamais).
--
--  Méthode : hook SetupMove, qui retire IN_JUMP des touches pendant le
--  cooldown. Fichier PARTAGÉ (lua/autorun/) : le client applique le même
--  blocage dans sa prédiction, sinon il verrait son perso sauter puis être
--  ramené au sol par le serveur (saccade).
--
--  Le compteur n'avance qu'une fois par commande (IsFirstTimePredicted),
--  et le blocage commence strictement APRÈS le 3e saut : quand le client
--  rejoue la commande de ce 3e saut, il ne se l'interdit pas lui-même.
--
--  Ignorés : noclip, échelle, eau, véhicule (movetype ≠ WALK ou nage).
-- =====================================================================

AddCSLuaFile()

local CONFIG = {
    sauts_max = 3,   -- nombre de sauts d'affilée qui déclenche le cooldown
    ecart_max = 1.0, -- secondes max entre deux sauts pour qu'ils s'enchaînent
    cooldown  = 2,   -- secondes sans pouvoir sauter
}

local SANS_SAUT = bit.bnot(IN_JUMP)

hook.Add("SetupMove", "sunseteasy_random_anti_bhop", function(ply, mv)
    if not mv:KeyDown(IN_JUMP) then return end

    local now = CurTime()
    local debut, fin = ply.SunsetBhopDebut, ply.SunsetBhopFin

    -- Cooldown en cours : on retire la touche saut.
    if debut and now > debut and now < fin then
        mv:SetButtons(bit.band(mv:GetButtons(), SANS_SAUT))
        return
    end

    -- Un vrai saut : touche tout juste appuyée, au sol, en marche normale.
    if not mv:KeyPressed(IN_JUMP) or not ply:OnGround() then return end
    if ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() >= 2 or ply:InVehicle() then return end
    if not IsFirstTimePredicted() then return end

    local dernier = ply.SunsetBhopDernier
    if dernier and now - dernier <= CONFIG.ecart_max then
        ply.SunsetBhopSerie = (ply.SunsetBhopSerie or 1) + 1
    else
        ply.SunsetBhopSerie = 1
    end
    ply.SunsetBhopDernier = now

    if ply.SunsetBhopSerie >= CONFIG.sauts_max then
        ply.SunsetBhopSerie = 0
        ply.SunsetBhopDernier = nil
        ply.SunsetBhopDebut = now
        ply.SunsetBhopFin = now + CONFIG.cooldown
    end
end)

