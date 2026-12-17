-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/tabs/cl_jobs.lua
local TAB = {}

-- Le bouton rouge « Job perso », sous les catégories : comment acheter son job perso, avec le lien de la boutique.
-- Ici et pas dans sh_config.lua : relire ce fichier en jeu viderait les jobs perso de SF4.Config.JobsList
-- (sunseteasy_jobperso les y ajoute). Le prix est celui de js/job-perso-options.js, sur la boutique.
local tJobPerso = {
    nom = "Job perso",
    titre = "Votre job perso",
    texte = "Un métier rien qu'à vous : son nom, votre skin du Workshop, vos armes et votre salaire. À partir de 14,99 € par mois.",
    etapes = {
        "Composez votre métier sur la boutique, avec le lien de votre skin.",
        "Envoyez votre demande : elle ouvre un ticket au support. Rien n'est débité.",
        "L'équipe accepte votre demande, puis vous payez avec PayPal.",
        "Votre métier arrive ici, dans le F4. Vous seul pouvez le prendre.",
    },
    bouton = "Ouvrir la boutique",
    lien = "https://sunsetgames.fr/boutique-easyrp/#/job-perso",
}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- Le changement de métier et l'aperçu 3D du model sont gérés par le bridge
-- gmod.SelectJob / gmod.ShowModel dans cl_interfaces.lua
function TAB:BuildData()

    -- Correspondance nom -> {job, id} en une seule passe (évite du O(n²))
    local tJobsByName = {}
    for iJobId, tJob in pairs(RPExtraTeams or {}) do
        tJobsByName[tJob.name] = { job = tJob, id = iJobId }
    end

    local tJobs = {}
    for sJob, sCat in pairs(SF4.Config.JobsList) do

        local tFound = tJobsByName[sJob]
        if tFound then

            local tJob = tFound.job
            tJobs[#tJobs + 1] = {
                name = tJob.name,
                cat = sCat,
                salary = Sunset:FormatMoney(tJob.salary or 0),
                count = team.NumPlayers(tFound.id) or 0,
                max = tonumber(tJob.max) or 0,
                icon = SF4.Config.JobsIconList[sJob],
                vip = SF4.Config.JobsVIPs[sJob] and true or false,
                new = SF4.Config.JobsNew[sJob] and true or false,
                models = (istable(tJob.model) and #tJob.model or 1),
                desc = tJob.description or ""
            }

        end

    end

    table.sort(tJobs, function(a, b) return a.name < b.name end)

    return {
        categories = SF4.Config.CategoriesAvailable,
        jobs = tJobs,
        perso = tJobPerso
    }

end

SF4Tabs(3, "jobs", SF4.Config.TabsConfig[2].sName, SF4.Config.TabsConfig[2].sImgurOff, SF4.Config.TabsConfig[2].sImgurOn, function() return TAB:BuildData() end)

