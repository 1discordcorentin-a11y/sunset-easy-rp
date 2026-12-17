-- oink.industries
-- lua source: addons/sunseteasy_random/lua/autorun/sunseteasy_random_anti_spam_ctrl.lua
-- =====================================================================
--  Sunset EasyRP — Divers (sunseteasy_random)
--  ANTI SPAM ACCROUPI (CTRL).
--
--  Même principe que l'anti bhop : un joueur qui s'accroupit 3 fois
--  d'affilée ne peut plus s'accroupir pendant 3 secondes. Deux appuis
--  sont « d'affilée » s'ils sont séparés de moins de CONFIG.ecart_max
--  secondes ; au-delà, le compteur repart à 1.
--
--  Le 3e accroupi se fait normalement : le blocage démarre quand le joueur
--  RELÂCHE CTRL après ce 3e appui (sinon il serait relevé de force en plein
--  milieu). Vitesse d'accroupi et déplacements : ceux du jeu, intacts.
--
--  Méthode : hook SetupMove, qui retire IN_DUCK des touches pendant le
--  blocage. Fichier PARTAGÉ (lua/autorun/) : le client applique le même
--  blocage dans sa prédiction, sinon sa vue descendrait puis remonterait
--  (saccade). Le compteur n'avance qu'une fois par commande
--  (IsFirstTimePredicted), et le blocage commence strictement APRÈS le
--  relâchement : quand le client rejoue cette commande, il ne se
--  l'interdit pas lui-même.
-- =====================================================================

AddCSLuaFile()

local CONFIG = {
    appuis_max = 3,   -- nombre d'accroupis d'affilée qui déclenche le blocage
    ecart_max  = 1.0, -- secondes max entre deux appuis pour qu'ils s'enchaînent
    blocage    = 3,   -- secondes sans pouvoir s'accroupir
}

local SANS_ACCROUPI = bit.bnot(IN_DUCK)

-- SUNSET PERF 29/10/2026 : capture du 28/10 20h42 (85 joueurs) : 0,059 ms/tick
-- cote serveur (chaque commande de chaque joueur). Les champs du joueur sont lus
-- dans la table de l'entite (sans Player.__index), CurTime seulement si un
-- blocage a deja eu lieu, et on sort tout de suite quand rien n'est en attente
-- et que CTRL n'est pas appuye a cette commande (les tests sautes ne changeaient
-- rien dans ce cas). Meme resultat, des deux cotes.
local EntGetTable = FindMetaTable("Entity").GetTable
local VIDE = {}

hook.Add("SetupMove", "sunseteasy_random_anti_spam_ctrl", function(ply, mv)
    local t = EntGetTable(ply) or VIDE
    local debut = t.SunsetCtrlDebut
    local now

    -- Blocage en cours : on retire la touche accroupi.
    if debut then
        now = CurTime()
        if now > debut and now < t.SunsetCtrlFin then
            if mv:KeyDown(IN_DUCK) then
                mv:SetButtons(bit.band(mv:GetButtons(), SANS_ACCROUPI))
            end
            return
        end
    end

    local bEnAttente = t.SunsetCtrlEnAttente
    if not bEnAttente and not mv:KeyPressed(IN_DUCK) then return end

    if not IsFirstTimePredicted() then return end
    now = now or CurTime()

    -- 3e appui déjà fait : le blocage part au relâchement de CTRL.
    if bEnAttente then
        if not mv:KeyDown(IN_DUCK) then
            ply.SunsetCtrlEnAttente = nil
            ply.SunsetCtrlDebut = now
            ply.SunsetCtrlFin = now + CONFIG.blocage
        end
        return
    end

    -- (ici CTRL vient d'etre appuye : teste plus haut)
    local dernier = ply.SunsetCtrlDernier
    if dernier and now - dernier <= CONFIG.ecart_max then
        ply.SunsetCtrlSerie = (ply.SunsetCtrlSerie or 1) + 1
    else
        ply.SunsetCtrlSerie = 1
    end
    ply.SunsetCtrlDernier = now

    if ply.SunsetCtrlSerie >= CONFIG.appuis_max then
        ply.SunsetCtrlSerie = 0
        ply.SunsetCtrlDernier = nil
        ply.SunsetCtrlEnAttente = true
    end
end)

