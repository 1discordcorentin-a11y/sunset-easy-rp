-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/sunseteasy_purge/sh_etat.lua
--[[
    SunsetEasyRP - Purge d'Halloween
    Etat partage (variables globales reseau) et petits outils communs

    Variables globales (posees par le serveur, lues partout, y compris par d'autres addons) :
      SPurge:Phase        0 = rien, 1 = annonce, 2 = purge, 3 = resultats
      SPurge:Active       true pendant la purge (phase 2) : medecin, NLR, safezones s'effacent
      SPurge:Ambiance     true de l'annonce a la fin des resultats : nuit, brouillard
      SPurge:SansSafezone true pendant la purge si les safezones sont coupees (opti_gms_zone)
      SPurge:Debut / SPurge:Fin   CurTime du debut et de la fin de la purge
      SPurge:MortSubite   points doubles
      SPurge:Vague        CurTime de fin de la vague en cours (0 = pas de vague)
      SPurge:Boss         entite du boss (NULL sinon), vie dans son NWInt SPurge:BossVie
      SPurge:Caisse       entite du ravitaillement en cours (NULL sinon)
      SPurge:Lune         CurTime de fin de la lune de sang (0 = pas de lune)
      SPurge:Cible        joueur marque (NULL sinon), SPurge:CibleFin, SPurge:CiblePos (mise a jour toutes les 2 s)
      SPurge:BossPhase    0 normal, 1 a invoque, 2 enrage
]]--

SunsetPurge = SunsetPurge or {}
local P = SunsetPurge

P.PHASE_RIEN, P.PHASE_ANNONCE, P.PHASE_PURGE, P.PHASE_RESULTATS = 0, 1, 2, 3
P.NET = "SunsetPurge"

-- messages serveur -> joueur
P.SV_STATS, P.SV_TOP, P.SV_ANNONCE, P.SV_RESULTATS, P.SV_GARAGE, P.SV_MENU, P.SV_POINTS, P.SV_CHOIX, P.SV_MORT, P.SV_RECAP =
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10
-- messages joueur -> serveur
P.CL_CLASSEMENT, P.CL_ARMES, P.CL_GARAGE_SORTIR, P.CL_GARAGE_RANGER, P.CL_ADMIN = 1, 2, 3, 4, 5
-- actions admin
P.ADM_LANCER, P.ADM_ARRETER, P.ADM_PROLONGER, P.ADM_ZOMBIES, P.ADM_VAGUE, P.ADM_RAVITO, P.ADM_POINTS, P.ADM_LUNE, P.ADM_CIBLE =
    1, 2, 3, 4, 5, 6, 7, 8, 9

function P:Phase() return GetGlobalInt("SPurge:Phase", 0) end
function P:Active() return GetGlobalBool("SPurge:Active", false) end
function P:Ambiance() return GetGlobalBool("SPurge:Ambiance", false) end
function P:MortSubite() return GetGlobalBool("SPurge:MortSubite", false) end
-- lune de sang en cours (SPurge:Lune = CurTime de sa fin)
function P:Lune() return GetGlobalFloat("SPurge:Lune", 0) > CurTime() end
-- joueur marque comme la Cible (NULL sinon)
function P:Cible() return GetGlobalEntity("SPurge:Cible") end

function P:EstAdmin(ply)
    if not IsValid(ply) then return true end -- console serveur
    return ply:IsSuperAdmin() or P.Config.AdminRanks[ply:GetUserGroup()] == true
end

function P:EstStaff(ply)
    return IsValid(ply) and (ply:IsSuperAdmin() or P.Config.StaffRanks[ply:GetUserGroup()] == true)
end

-- 3725 -> "1:02:05", 125 -> "02:05"
function P:FormatTemps(s)
    s = math.max(0, math.floor(s))
    local h, m, sec = math.floor(s / 3600), math.floor(s / 60) % 60, s % 60
    if h > 0 then return string.format("%d:%02d:%02d", h, m, sec) end
    return string.format("%02d:%02d", m, sec)
end

-- 12500 -> "12 500"
function P:FormatNombre(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local sSigne = ""
    if string.sub(s, 1, 1) == "-" then sSigne, s = "-", string.sub(s, 2) end
    local sOut = string.reverse(string.gsub(string.reverse(s), "(%d%d%d)", "%1 "))
    return sSigne .. string.Trim(sOut)
end

-- Armes du menu : uniquement celles qui existent sur le serveur (index d'origine conserve)
function P:ArmesDisponibles(sListe)
    local tOut = {}
    for i, t in ipairs(P.Config.Armes[sListe] or {}) do
        if weapons.GetStored(t.classe) or (SERVER and list.Get("Weapon")[t.classe]) then
            tOut[#tOut + 1] = { index = i, classe = t.classe, nom = t.nom }
        end
    end
    return tOut
end

