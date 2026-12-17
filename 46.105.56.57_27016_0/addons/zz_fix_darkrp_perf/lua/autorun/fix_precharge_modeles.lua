-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_precharge_modeles.lua
-- =====================================================================
--  Sunset EasyRP — Prechargement progressif des modeles chez les joueurs
--
--  SUNSET PERF 30/10/2026 : capture client du 30/10 15h44 (PC de l'admin) : le pire
--  gel fait 107 ms d'image pour 5 ms de Lua. Il tombe pile quand 27 entites entrent
--  en vue, dont 10 modeles jamais vus depuis la connexion (palettes, canape,
--  radiateur...). Capture de 15h17, en roulant : gels de 170 a 190 ms pour 6 a 9 ms
--  de Lua. Le moteur lit le modele sur le disque a sa premiere apparition, au milieu
--  d'une image : le joueur voit le gel.
--  Estimation (voir le rapport de la session) : 107 ms - ~11 ms d'image normale - 5 ms
--  de Lua = ~90 ms pour 10 modeles de props HL2/CSS, soit ~8-9 ms par modele moyen ;
--  un vehicule ou un gros modele workshop peut couter plusieurs dizaines de ms.
--
--  Ici, sans rien changer au rendu (memes modeles, juste lus plus tot) :
--    - le serveur dresse la liste des modeles distincts des entites de la carte
--      (props, permaprops, vehicules, PNJ, armes posees...) et des modeles de joueur
--      des metiers, les plus nombreux d'abord ;
--    - le joueur la demande ~20 s apres son arrivee (un seul message, compresse) ;
--    - il charge UN modele a la fois (util.PrecacheModel), un toutes les
--      INTERVALLE s au plus vite, et attend plus longtemps apres un modele lourd
--      (FACTEUR fois son temps de chargement) : le chargement prend au plus ~1/FACTEUR
--      du temps. Un modele a ~9 ms rajoute ~9 ms a UNE image sur 9 (image de ~20 ms,
--      sous le p99 de la capture : 21 ms), loin d'un gel visible.
--    - pause si l'image est deja lente (> 40 ms, ou moyenne glissante au-dessus) ou
--      si le menu Echap est ouvert (pendant l'ecran de chargement, le Lua ne tourne
--      pas) ; modeles absents chez le joueur ou deja charges : sautes, sans erreur.
--  Les modeles des vehicules du concessionnaire qui ne sont PAS sur la carte ne sont
--  pas pris : un vehicule pese plusieurs Mo en memoire et beaucoup de joueurs ont le
--  jeu 32 bits (memoire limitee) ; ceux qui roulent sur la carte sont dans la liste.
--
--  Coupure (console serveur) : sunset_precharge_modeles 0 (le joueur s'arrete au
--  prochain modele). Etat chez le joueur : sunset_precharge_etat (nombre charges,
--  sautes, temps moyen et pire temps par modele : c'est la vraie mesure).
--
--  Fichier partage, NOUVEAU : la partie joueur n'arrive chez les joueurs qu'au
--  prochain redemarrage. La partie serveur ne repond qu'aux joueurs qui demandent la
--  liste : la charger avant (lua_openscript) ne fait rien de visible.
-- =====================================================================

AddCSLuaFile()

local cvActif = CreateConVar("sunset_precharge_modeles", "1", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "1 = les joueurs prechargent petit a petit les modeles de la carte apres leur arrivee")

local MSG = "SunsetPrechargeModeles"

if SERVER then
    util.AddNetworkString(MSG)

    local MAX_MODELES = 1500  -- marge : la table des modeles du jeu est limitee a 4 096
    local VALIDITE = 120      -- s : la liste est refaite au plus toutes les 2 min

    local sBlob, fBlob, nBlob -- liste compressee en cache, date, nombre de modeles

    local function construire()
        local tCompte, tEcrit = {}, {}
        local function ajouter(m, n)
            if not isstring(m) or m == "" or string.sub(m, 1, 1) == "*" then return end
            local s = string.lower(string.gsub(m, "\\", "/"))
            if not string.EndsWith(s, ".mdl") then return end
            tCompte[s] = (tCompte[s] or 0) + (n or 1)
            tEcrit[s] = tEcrit[s] or m -- garde l'ecriture d'origine (celle que le jeu charge)
        end
        for _, e in ipairs(ents.GetAll()) do ajouter(e:GetModel()) end
        for _, tJob in pairs(RPExtraTeams or {}) do
            if istable(tJob.model) then
                for _, m in pairs(tJob.model) do ajouter(m) end
            else
                ajouter(tJob.model)
            end
        end
        local tListe = table.GetKeys(tCompte)
        table.sort(tListe, function(a, b)
            if tCompte[a] ~= tCompte[b] then return tCompte[a] > tCompte[b] end
            return a < b
        end)
        local tLignes = {}
        for i = 1, math.min(#tListe, MAX_MODELES) do tLignes[i] = tEcrit[tListe[i]] end
        sBlob = util.Compress(table.concat(tLignes, "\n"))
        fBlob, nBlob = CurTime(), #tLignes
    end

    net.Receive(MSG, function(_, ply)
        if not IsValid(ply) or ply.SunsetPrechargeEnvoye or not cvActif:GetBool() then return end
        ply.SunsetPrechargeEnvoye = true -- une fois par connexion, pas plus
        if not sBlob or CurTime() - fBlob > VALIDITE then construire() end
        if not sBlob or #sBlob > 60000 then return end
        net.Start(MSG)
        net.WriteUInt(#sBlob, 16)
        net.WriteData(sBlob, #sBlob)
        net.Send(ply)
    end)

    SunsetPrechargeModeles = {
        Etat = function()
            return { actif = cvActif:GetBool(), modeles = nBlob, octets = sBlob and #sBlob,
                age = fBlob and math.Round(CurTime() - fBlob) }
        end,
    }
    return
end

-- ---------------------------------------------------------------------
--  Joueur
-- ---------------------------------------------------------------------
local INTERVALLE = 0.15   -- s entre deux modeles, au plus vite
local FACTEUR = 10        -- attente apres un modele = au moins 10 fois son temps de chargement
local IMAGE_LENTE = 1 / 25 -- s : au-dessus, on attend (image deja lente)
local DELAI_DEMANDE = 20  -- s apres l'arrivee : laisse finir les chargements du debut
local MAX_32BITS = 300    -- modeles au plus sur un jeu 32 bits (voir net.Receive)

local E = { recus = 0, charges = 0, deja = 0, absents = 0, temps = 0, pire = 0, pireNom = nil }
local tFile, iFile = {}, 0
local fProchain = 0
local fImageLisse = 0

local function etape()
    if iFile >= #tFile then
        timer.Remove(MSG)
        print(("[Sunset] Prechargement des modeles termine : %d charges (%.0f ms, pire %.0f ms), %d deja charges, %d absents")
            :format(E.charges, E.temps * 1000, E.pire * 1000, E.deja, E.absents))
        return
    end
    if not cvActif:GetBool() then return end
    local f = RealFrameTime()
    fImageLisse = fImageLisse * 0.8 + f * 0.2
    local now = RealTime()
    if now < fProchain then return end
    if f > IMAGE_LENTE or fImageLisse > IMAGE_LENTE then return end
    if gui.IsGameUIVisible() then return end

    -- un modele par passage ; ceux deja charges ou absents ne coutent rien, on les enchaine (10 au plus)
    for _ = 1, 10 do
        iFile = iFile + 1
        local m = tFile[iFile]
        if not m then return end
        if util.IsModelLoaded and util.IsModelLoaded(m) then
            E.deja = E.deja + 1
        elseif not file.Exists(m, "GAME") then
            E.absents = E.absents + 1
        else
            local t0 = SysTime()
            util.PrecacheModel(m)
            local dt = SysTime() - t0
            E.charges = E.charges + 1
            E.temps = E.temps + dt
            if dt > E.pire then E.pire, E.pireNom = dt, m end
            fProchain = now + math.max(INTERVALLE, dt * FACTEUR)
            return
        end
    end
end

net.Receive(MSG, function()
    local n = net.ReadUInt(16)
    local s = util.Decompress(net.ReadData(n) or "")
    if not s or s == "" then return end
    tFile, iFile = string.Explode("\n", s), 0
    -- jeu 32 bits (branche par defaut de GMod) : memoire du jeu limitee (~4 Go), un plantage
    -- « out of memory » est deja possible sur une grosse carte RP. On n'y precharge que les
    -- MAX_32BITS modeles les plus frequents (la liste arrive triee) ; le 64 bits prend tout.
    if jit.arch ~= "x64" then
        for i = #tFile, MAX_32BITS + 1, -1 do tFile[i] = nil end
    end
    E.recus = #tFile
    fProchain = RealTime() + 1
    timer.Create(MSG, 0.05, 0, etape)
end)

local function demander()
    timer.Simple(DELAI_DEMANDE, function()
        if not cvActif:GetBool() then return end
        net.Start(MSG)
        net.SendToServer()
    end)
end
hook.Add("InitPostEntity", MSG, function() demander() end)

concommand.Add("sunset_precharge_etat", function()
    print(("[Sunset] Prechargement des modeles : %d/%d traites, %d charges, %d deja charges, %d absents"):format(
        iFile, E.recus, E.charges, E.deja, E.absents))
    if E.charges > 0 then
        print(("  temps total %.0f ms, moyen %.1f ms, pire %.1f ms (%s)"):format(
            E.temps * 1000, E.temps * 1000 / E.charges, E.pire * 1000, tostring(E.pireNom)))
    end
end)

