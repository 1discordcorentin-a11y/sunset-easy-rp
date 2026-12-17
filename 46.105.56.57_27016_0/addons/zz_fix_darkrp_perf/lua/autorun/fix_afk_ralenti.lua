-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_afk_ralenti.lua
-- =====================================================================
--  Sunset EasyRP — Joueurs AFK, bannis, en prison ou au menu : moins d'envois
--
--  SUNSET PERF 27/10/2026 : VPROF a ~80 joueurs : chaque joueur coute au
--  serveur ~0,2 ms par tick pour lui preparer ce qu'il voit
--  (CServerGameEnts::CheckTransmit passe TOUTES les entites en revue, puis
--  l'ecriture des deltas), meme AFK. 22 joueurs sur 75 etaient en zone AFK,
--  bannis, en prison ou au menu de chargement, derriere un ecran plein qui
--  cache le jeu : ~4,4 ms par tick, ~14 % du CPU, pour des images que personne
--  ne voit.
--
--  Le moteur envoie a chaque joueur cl_updaterate images par seconde, borne
--  par sv_minupdaterate / sv_maxupdaterate. Les bornes ne sont lues QUE quand
--  le serveur recoit les reglages du joueur (CGameClient::SetUpdateRate,
--  verifie dans engine.dll) ; cl_updaterate se change en cours de partie
--  (ni FCVAR_NOT_CONNECTED, ni dans les commandes bloquees de GMod), mais
--  seulement par le jeu du joueur lui-meme (voir envoyer). Ici :
--    - zone AFK et ecran de ban (sunseteasy_ban : banni retenu sur le serveur,
--      fige, messages reseau bloques) : RATE_AFK images/s ; prison et menu de
--      chargement (apres MENU_APRES s de connexion, le temps que les donnees
--      d'arrivee passent) : RATE_ECRAN images/s. Retour a la normale des la
--      sortie (reapparition) ;
--    - 28/10 : jeu en arriere-plan (Alt+Tab, fenetre reduite) depuis FOND_APRES s,
--      signale par le client (system.HasFocus) : RATE_FOND images/s, assez pour
--      que la voix reste fluide. Au retour du joueur, le client se remet lui-meme
--      a sa valeur tout de suite, sans attendre le serveur ;
--    - le plancher sv_minupdaterate descend a RATE_AFK. Pour que ca ne change
--      rien aux autres, un joueur qui demande moins de 22 (le defaut du jeu est
--      20, que le plancher actuel remonte deja a 22) est regle a 22 AVANT.
--  La valeur d'origine du joueur voyage dans la valeur envoyee ("2.030" :
--  2 images/s, origine 30). S'il quitte le jeu pendant l'AFK, elle est remise
--  a sa deconnexion (cote client) ou a son retour ici (cote serveur).
--  28/10 : 0 confirmation sur 97 en prod : cl_updaterate est une ConVar bornee
--  par le serveur (ConVar_ServerBounded, engine.dll) et la valeur qui revient au
--  serveur peut etre reecrite ("2.030000"). Tout se lit donc en nombre.
--
--  Coupure : sunset_afk_ralenti 0 (tous remis a leur valeur, plancher remis).
--  Etat : lua_run SunsetAFKRalentiInfo()
--
--  Fichier partage. lua_openscript autorun/fix_afk_ralenti.lua lance la partie
--  serveur tout de suite ; la partie client (remise a la deconnexion, jeu en
--  arriere-plan) arrive chez les joueurs au prochain redemarrage.
-- =====================================================================

AddCSLuaFile()

local RATE_AFK    = 2  -- images/s en zone AFK et sur l'ecran de ban
local RATE_ECRAN  = 5  -- images/s en prison et au menu de chargement
local RATE_FOND   = 10 -- images/s quand le jeu est en arriere-plan
local RATE_NORMAL = 22 -- tickrate : ce que recoivent tous les autres
local MENU_APRES  = 60 -- s de connexion avant de ralentir le menu de chargement
local FOND_APRES  = 60 -- s en arriere-plan avant de ralentir
local GAIN_JOUEUR_MS = 0.15 -- ms par tick d'un joueur servi a 22 img/s (VPROF 6, 28/10)

-- "2.030" = RATE_AFK images/s, valeur d'origine 30 (entre RATE_NORMAL et 999).
-- Relu en nombre : "2.03", "2.030000" ou 2.0299999 donnent la meme chose.
local function marque(iRate, iOrig) return ("%d.%03d"):format(iRate, math.min(iOrig, 999)) end
local function lireMarque(s)
    local v = tonumber(s)
    if not v then return end
    local iRate = math.floor(v + 1e-4)
    if iRate ~= RATE_AFK and iRate ~= RATE_ECRAN and iRate ~= RATE_FOND then return end
    local iOrig = math.floor((v - iRate) * 1000 + 0.5)
    if iOrig >= RATE_NORMAL then return iRate, iOrig end
end
local function origineDe(s)
    local _, iOrig = lireMarque(s)
    return iOrig
end

if CLIENT then
    local function remettre()
        local cv = GetConVar("cl_updaterate")
        local iOrig = cv and origineDe(cv:GetString())
        if iOrig then RunConsoleCommand("cl_updaterate", tostring(iOrig)) end
    end
    -- Deconnexion ou fermeture du jeu en etant ralenti : valeur d'origine remise
    -- tout de suite, sinon le jeu l'enregistre et le joueur l'aurait ailleurs.
    hook.Add("ShutDown", "SunsetAFKRalenti", remettre)

    -- Jeu en arriere-plan depuis FOND_APRES s : signale au serveur. Au retour :
    -- remis ici tout de suite si c'est le ralenti "arriere-plan" (zone AFK, prison...
    -- restent geres par le serveur), puis signale.
    local fDepuis, bSignale = nil, false
    hook.Add("Think", "SunsetAFKRalenti_Fond", function()
        if system.HasFocus() then
            fDepuis = nil
            if not bSignale then return end
            bSignale = false
            local cv = GetConVar("cl_updaterate")
            if cv and lireMarque(cv:GetString()) == RATE_FOND then remettre() end
            net.Start("SunsetAFKRalenti_Fond") net.WriteBool(false) net.SendToServer()
        elseif not bSignale then
            local now = RealTime()
            fDepuis = fDepuis or now
            if now - fDepuis < FOND_APRES then return end
            bSignale = true
            net.Start("SunsetAFKRalenti_Fond") net.WriteBool(true) net.SendToServer()
        end
    end)
    return
end

local cvOn = CreateConVar("sunset_afk_ralenti", "1", FCVAR_ARCHIVE,
    "1 = joueurs en zone AFK, bannis, en prison ou au menu : moins d'images par seconde, 0 = comme les autres")
local cvMin = GetConVar("sv_minupdaterate")

-- Etat garde au lua refresh.
--   etat[ply] = { rate, orig, envoye, envoyeA, confirme, relance } : joueur ralenti
--   remonte[ply] = CurTime du dernier "cl_updaterate 22" envoye
--   pret : tous les joueurs demandent au moins 22, le plancher peut descendre
SunsetAFKRalenti = SunsetAFKRalenti or { etat = {}, remonte = {}, pret = false, debut = CurTime(),
    prochaineRemontee = 0, plancherOrig = nil, nRalentis = 0, nRemontes = 0, nEchecs = 0 }
local S = SunsetAFKRalenti
-- Passage a SendLua : les joueurs "sans reponse" de la version ConCommand sont
-- relances (rien n'avait change chez eux), compteurs remis a zero.
if S.version ~= 2 then
    S.version, S.nRalentis, S.nRemontes, S.nEchecs = 2, 0, 0, 0
    for ply, st in pairs(S.etat) do
        if st.echec or not st.confirme then S.etat[ply] = nil end
    end
end

local function actif()
    return cvOn:GetBool() and S.pret and cvMin:GetInt() <= RATE_AFK
end

local function modeVoulu(ply)
    if ply.isAFK then return RATE_AFK end -- opti_sunset_afk_v2
    if ply.sban_held then return RATE_AFK end -- sunseteasy_ban (ecran de ban)
    if ply.IsJailed and ply:IsJailed() then return RATE_ECRAN end -- opti_sunset_jailsys
    if ply.SPL_InMenu and ply:TimeConnected() > MENU_APRES then return RATE_ECRAN end -- opti_sunset_playerload
    if ply.SunsetFond then return RATE_FOND end -- jeu en arriere-plan (signale par le client)
end

-- 28/10 : ply:ConCommand("cl_updaterate ...") etait refuse EN SILENCE par le jeu
-- des joueurs ("FCVAR_SERVER_CAN_EXECUTE prevented server running command",
-- engine.dll : une commande venue du serveur doit avoir ce drapeau, cl_updaterate
-- ne l'a pas). En prod : 0 confirmation sur 97, le serveur voyait toujours 66.
-- Le jeu du joueur execute donc lui-meme la commande (SendLua : pas de nouveau
-- fichier client, marche sans redemarrage).
local function envoyer(ply, s)
    ply:SendLua(("RunConsoleCommand(\"cl_updaterate\",%q)"):format(s))
end

-- Ralentit, remet ou confirme un joueur selon son etat de jeu
local function evaluer(ply, now, bActif)
    if ply:IsBot() then return end
    local st = S.etat[ply]
    local iVoulu = bActif and modeVoulu(ply) or nil

    if iVoulu == (st and st.rate) then
        if st and not st.confirme then
            local sVu = ply:GetInfo("cl_updaterate")
            st.vu = sVu
            local n = tonumber(sVu)
            if n and math.floor(n + 1e-4) == st.rate then
                st.confirme = true
            elseif now - st.envoyeA > 10 then
                -- pas recu : une relance, puis on le compte en echec
                if st.relance then
                    st.confirme, st.echec = true, true
                    S.nEchecs = S.nEchecs + 1
                else
                    st.relance, st.envoyeA = true, now
                    envoyer(ply, st.envoye)
                end
            end
        end
        return
    end

    if iVoulu then
        local iOrig = st and st.orig
        if not iOrig then
            local sCur = ply:GetInfo("cl_updaterate")
            iOrig = origineDe(sCur) or math.max(math.floor(tonumber(sCur) or RATE_NORMAL), RATE_NORMAL)
        end
        local s = marque(iVoulu, iOrig)
        S.etat[ply] = { rate = iVoulu, orig = iOrig, envoye = s, envoyeA = now, confirme = false }
        S.nRalentis = S.nRalentis + 1
        envoyer(ply, s)
    else
        S.etat[ply] = nil
        S.remonte[ply] = now
        envoyer(ply, tostring(st.orig))
    end
end

-- Joueur non ralenti qui demande moins de 22 (defaut du jeu : 20) : regle a 22,
-- ce qu'il recoit deja aujourd'hui. Valeur "2.0030" restee d'un AFK : remise.
local function remonter(ply, now)
    if ply:IsBot() or S.etat[ply] then return end
    local sCur = ply:GetInfo("cl_updaterate")
    local n = tonumber(sCur)
    if n and math.floor(n) >= RATE_NORMAL then return end
    if now - (S.remonte[ply] or -1e9) < 30 then return end
    S.remonte[ply] = now
    S.nRemontes = S.nRemontes + 1
    envoyer(ply, tostring(origineDe(sCur) or RATE_NORMAL))
end

local function tousAuMoins22()
    for _, ply in player.Iterator() do
        if not ply:IsBot() and not S.etat[ply] then
            local n = tonumber(ply:GetInfo("cl_updaterate"))
            if not n or math.floor(n) < RATE_NORMAL then return false end
        end
    end
    return true
end

timer.Create("SunsetAFKRalenti", 0.5, 0, function()
    local now = CurTime()

    if cvOn:GetBool() then
        if now >= S.prochaineRemontee then
            S.prochaineRemontee = now + 5
            for _, ply in player.Iterator() do remonter(ply, now) end
        end
        -- Plancher baisse seulement quand tout le monde demande au moins 22
        -- (ou apres 20 s : un joueur qui ne repond pas ne bloque pas les autres)
        if not S.pret and (tousAuMoins22() or now - S.debut > 20) then S.pret = true end
        if S.pret and cvMin:GetInt() > RATE_AFK then
            S.plancherOrig = S.plancherOrig or cvMin:GetString()
            RunConsoleCommand("sv_minupdaterate", tostring(RATE_AFK))
        end
    elseif S.plancherOrig then
        -- Coupure : evaluer() remet tout le monde (ci-dessous), puis le plancher
        RunConsoleCommand("sv_minupdaterate", S.plancherOrig)
        S.plancherOrig, S.pret = nil, false
    end

    local bActif = actif()
    for _, ply in player.Iterator() do evaluer(ply, now, bActif) end
end)

cvars.AddChangeCallback("sunset_afk_ralenti", function(_, _, sNew)
    if tobool(sNew) then S.pret, S.debut = false, CurTime() end
    print("[Sunset] AFK ralentis : " .. (tobool(sNew) and "ACTIF" or "COUPE (joueurs remis a leur valeur)"))
end, "SunsetAFKRalenti")

-- Sortie d'AFK, de ban, de prison, du menu : toutes passent par une reapparition.
-- Remise tout de suite plutot qu'au passage suivant. Sans valeur de retour.
hook.Add("PlayerSpawn", "SunsetAFKRalenti", function(ply)
    timer.Simple(0, function()
        if IsValid(ply) then evaluer(ply, CurTime(), actif()) end
    end)
end)

hook.Add("PlayerDisconnected", "SunsetAFKRalenti", function(ply)
    S.etat[ply], S.remonte[ply] = nil, nil
end)

-- Jeu en arriere-plan / revenu (client). Retour toujours pris en compte ; depart
-- au plus une fois toutes les 5 s (un client qui spammerait ne ralentit que lui).
util.AddNetworkString("SunsetAFKRalenti_Fond")
net.Receive("SunsetAFKRalenti_Fond", function(_, ply)
    local bFond, now = net.ReadBool(), CurTime()
    if bFond == (ply.SunsetFond == true) then return end
    if bFond then
        if now - (ply.SunsetFondA or -1e9) < 5 then return end
        ply.SunsetFondA = now
    end
    ply.SunsetFond = bFond or nil
    evaluer(ply, now, actif())
end)

-- Etat (lu aussi par le profiler : rapport !perf, meta.ralentis)
function SunsetAFKRalentiEtat()
    local t = { etat = actif() and "actif" or (cvOn:GetBool() and "attente" or "coupe"),
        plancher = cvMin:GetInt(), afk = 0, ecran = 0, fond = 0, confirmes = 0, gainMs = 0, sous22 = 0,
        ralentis = S.nRalentis, remontes = S.nRemontes, echecs = S.nEchecs }
    for ply, st in pairs(S.etat) do
        if IsValid(ply) then
            if st.rate == RATE_AFK then t.afk = t.afk + 1
            elseif st.rate == RATE_ECRAN then t.ecran = t.ecran + 1
            else t.fond = t.fond + 1 end
            if st.confirme and not st.echec then
                t.confirmes = t.confirmes + 1
                local fTick = 1 / engine.TickInterval()
                t.gainMs = t.gainMs + GAIN_JOUEUR_MS * (1 - math.min(st.rate, fTick) / fTick)
            end
        end
    end
    for _, ply in player.Iterator() do
        if not ply:IsBot() and not S.etat[ply] then
            local n = tonumber(ply:GetInfo("cl_updaterate"))
            if not n or math.floor(n) < RATE_NORMAL then t.sous22 = t.sous22 + 1 end
        end
    end
    t.gainMs = math.Round(t.gainMs, 2)
    return t
end

-- Console : lua_run SunsetAFKRalentiInfo()
function SunsetAFKRalentiInfo()
    local t = SunsetAFKRalentiEtat()
    print(("[Sunset] AFK ralentis : %s | sv_minupdaterate %d (avant : %s)")
        :format(t.etat == "actif" and "ACTIF" or (t.etat == "attente" and "en attente (joueurs pas encore a 22)" or "COUPE"),
            t.plancher, S.plancherOrig or "-"))
    print(("    maintenant : %d en zone AFK ou bannis (%d img/s), %d en prison ou au menu (%d img/s), %d en arriere-plan (%d img/s), %d confirmes, gain ~%.1f ms/tick")
        :format(t.afk, RATE_AFK, t.ecran, RATE_ECRAN, t.fond, RATE_FOND, t.confirmes, t.gainMs))
    print(("    depuis le chargement : %d ralentis, %d joueurs remontes a 22, %d sans reponse | %d joueurs encore sous 22")
        :format(t.ralentis, t.remontes, t.echecs, t.sous22))
    -- Ce que le serveur voit vraiment chez les joueurs ralentis
    local n = 0
    for ply, st in pairs(S.etat) do
        if IsValid(ply) and n < 6 then
            n = n + 1
            print(("    %-24s envoye %-8s vu par le serveur [%s]%s")
                :format(string.sub(ply:Nick(), 1, 24), st.envoye, ply:GetInfo("cl_updaterate"),
                    st.confirme and (st.echec and " sans reponse" or " confirme") or " en attente"))
        end
    end
end

print("[Sunset] AFK ralentis charges : " .. (cvOn:GetBool()
    and ("ACTIF (zone AFK et bannis " .. RATE_AFK .. " img/s, prison et menu " .. RATE_ECRAN .. " img/s, arriere-plan " .. RATE_FOND .. " img/s, plancher baisse quand tous les joueurs demandent 22)")
    or "COUPE (sunset_afk_ralenti 1 pour activer)"))

