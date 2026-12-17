-- oink.industries
-- lua source: addons/sunseteasy_jobperso/lua/sunseteasy_jobperso/sh_places.lua
--[[
    Job perso : les places de métier (serveur + client, à l'identique des deux côtés).

    Les places sont créées une seule fois, après tous les métiers de jobs.lua : les numéros des métiers
    existants ne bougent pas. Ensuite on ne fait que changer ce qu'il y a dedans.
]]--

local J = SunsetJobPerso
local C = J.Config

J.Jobs = J.Jobs or {}               -- [place] = job actif
J.ParNom = J.ParNom or {}           -- [nom du métier] = place
J.Equipes = J.Equipes or {}         -- [place] = numéro de métier DarkRP
J.ParEquipe = J.ParEquipe or {}     -- l'inverse
local tAnnuler = J.tAnnuler or {}   -- [place] = ce qu'il faut retirer des listes des autres addons
J.tAnnuler = tAnnuler

function J.NomLibre(p) return "Job perso " .. p .. " (libre)" end

-- Le job du métier que ce joueur exerce, ou nil
function J.JobDe(ply)
    local p = IsValid(ply) and J.ParEquipe[ply:Team()]
    return p and J.Actif(J.Jobs[p]) and J.Jobs[p] or nil
end

-- Décidé par le serveur : l'horloge des joueurs peut être fausse
function J.Actif(j) return j ~= nil and j.actif == true end

-- « sans fin », « jusqu'au 15/01/2027 » ou « terminé »
function J.Duree(j)
    if not j.actif then return "terminé" end
    return j.fin == 0 and "sans fin" or "jusqu'au " .. os.date("%d/%m/%Y", j.fin)
end

------------------------------------------------------------------------ création des places
function J.CreerPlaces()
    if not DarkRP or not DarkRP.createJob then return end
    -- Déjà là ? DarkRP rechargé en entier oublie tous les métiers : il faut alors les refaire
    local tPremier = RPExtraTeams[J.Equipes[1] or 0]
    if tPremier and tPremier.command == "jobperso1" then return end
    J.Equipes, J.ParEquipe = {}, {}
    for p, t in pairs(tAnnuler) do
        for _, f in ipairs(t) do f() end
        tAnnuler[p] = nil
    end
    for p = 1, C.Places do
        local iEquipe = DarkRP.createJob(J.NomLibre(p), {
            color = C.Couleur,
            model = { C.SkinAttente },
            description = "",
            weapons = {},
            command = "jobperso" .. p,
            max = 1,
            salary = 45,
            admin = 0,
            vote = false,
            hasLicense = false,
            candemote = false,
            category = C.CategorieCivil,
            customCheck = function(ply)
                local j = J.Jobs[p]
                return J.Actif(j) and IsValid(ply) and ply:SteamID64() == j.sid
            end,
            CustomCheckFailMsg = "Ce job perso appartient à un autre joueur.",
            PlayerSpawn = function(ply) if J.Equiper then J.Equiper(ply, J.Jobs[p]) end end,
        })
        if not iEquipe then return end
        J.Equipes[p] = iEquipe
        J.ParEquipe[iEquipe] = p
    end
    J.Appliquer(J.Jobs)
end
-- ProtectedCall : une erreur ici s'écrit dans la console, mais DarkRP finit de démarrer
hook.Add("loadCustomDarkRPItems", "SunsetJobPerso", function() ProtectedCall(J.CreerPlaces) end)

------------------------------------------------------------------------ remplir une place
-- Le skin demandé s'il est installé, sinon celui d'attente (jamais de « ERROR » en jeu)
function J.SkinInstalle(s) return isstring(s) and s ~= "" and file.Exists(s, "GAME") end

local function Armes(j)
    local t = {}
    for _, c in ipairs(j.armes) do t[#t + 1] = c end
    for _, o in ipairs(C.Options) do
        if o.armes and j.options[o.cle] then
            for _, c in ipairs(o.armes) do if not table.HasValue(t, c) then t[#t + 1] = c end end
        end
    end
    return t
end

-- Inscrit le métier dans les listes des autres addons. Peut être rappelé : ne fait que ce qui manque.
local function Inscrire(p, j)
    local t, iEquipe = tAnnuler[p], J.Equipes[p]
    local function Vraie(tListe, sNom)
        if not istable(tListe) or tListe[sNom] ~= nil then return end
        tListe[sNom] = true
        t[#t + 1] = function() tListe[sNom] = nil end
    end
    local function Suite(tListe, v)
        if not istable(tListe) or table.HasValue(tListe, v) then return end
        tListe[#tListe + 1] = v
        t[#t + 1] = function() table.RemoveByValue(tListe, v) end
    end
    if not j then
        -- une place vide ne doit pas apparaître dans les impôts du maire
        Vraie(Slawer and Slawer.Mayor and Slawer.Mayor.CFG and Slawer.Mayor.CFG.TaxesBlacklist, J.NomLibre(p))
        return
    end
    for _, o in ipairs(C.Options) do
        if j.options[o.cle] then
            for _, l in ipairs(C.Listes[o.cle] or {}) do
                if l.vraie then Vraie(l.vraie(), j.nom) else Suite(l.suite(), j.nom) end
            end
            if o.entite then
                for _, e in pairs(DarkRPEntities or {}) do
                    if e.ent == o.entite and istable(e.allowed) then Suite(e.allowed, iEquipe) end
                end
            end
        end
    end
end

local function Remplir(p)
    local iEquipe = J.Equipes[p]
    local tJob = iEquipe and RPExtraTeams[iEquipe]
    if not tJob then return end
    for _, f in ipairs(tAnnuler[p] or {}) do f() end
    tAnnuler[p] = {}

    local j = J.Actif(J.Jobs[p]) and J.Jobs[p] or nil
    local sNom = j and j.nom or J.NomLibre(p)
    local sCategorie = C.CategorieCivil
    for _, o in ipairs(C.Options) do
        if o.illegal and j and j.options[o.cle] then sCategorie = C.CategorieIllegal end
    end
    if tJob.category ~= sCategorie then
        DarkRP.removeFromCategory(tJob, "jobs")
        tJob.name = sNom
        DarkRP.addToCategory(tJob, "jobs", sCategorie)
    end
    tJob.name = sNom
    tJob.description = j and j.desc or ""
    tJob.model = { j and J.SkinInstalle(j.skin) and j.skin or C.SkinAttente }
    tJob.weapons = j and Armes(j) or {}
    tJob.salary = j and j.salaire or 45
    tJob.hasLicense = j ~= nil and j.licence == true
    team.SetUp(iEquipe, sNom, C.Couleur)
    if j then
        J.ParNom[sNom] = p
        util.PrecacheModel(tJob.model[1])
    end
    Inscrire(p, j)
end

-- tJobs : [place] = job. Remplace tout ce qui était en place.
function J.Appliquer(tJobs)
    J.Jobs, J.ParNom = tJobs, {}
    for p = 1, #J.Equipes do Remplir(p) end
    hook.Run("SunsetJobPerso.Change")
end

-- Un lua refresh d'un autre addon refait ses listes de métiers sans les nôtres : on les remet
timer.Create("SunsetJobPerso:Listes", 20, 0, function()
    for p in ipairs(J.Equipes) do
        if tAnnuler[p] then Inscrire(p, J.Actif(J.Jobs[p]) and J.Jobs[p] or nil) end
    end
    if CLIENT then J.MajF4() end
end)

------------------------------------------------------------------------ recherche d'un métier par son nom
-- Sunset:FindJobByName (menu F4) garde les noms en mémoire et ne voit pas les nôtres changer
function J.Envelopper()
    if not Sunset or not Sunset.FindJobByName or Sunset.FindJobByName == J.fnTrouver then return end
    local fnAvant = Sunset.FindJobByName
    J.fnTrouver = function(self, sNom)
        local p = isstring(sNom) and J.ParNom[sNom]
        if p then return J.Equipes[p], RPExtraTeams[J.Equipes[p]] end
        return fnAvant(self, sNom)
    end
    Sunset.FindJobByName = J.fnTrouver
end
hook.Add("InitPostEntity", "SunsetJobPerso:Envelopper", function() J.Envelopper() end)
J.Envelopper()

