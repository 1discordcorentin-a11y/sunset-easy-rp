-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/sh_services.lua
--[[
    SunsetEasyRP - iPhone
    Partage : lien avec l'addon d'appels d'urgence (opti_gms_911)

    CE FICHIER DOIT TOURNER DES DEUX COTES. `CONFIG_SERVICES` est declare dans le
    fichier partage de l'addon 911, donc chaque camp a SA copie : n'ajouter le
    taxi que cote serveur le rendait invisible dans l'app du telephone, qui lit
    la copie CLIENT.

    Deux choses :
      - on ajoute nos propres services (le taxi) a ceux de CONFIG_SERVICES, pour
        qu'ils apparaissent dans l'app Services du telephone ET que le serveur
        d'origine accepte l'appel ;
      - on retire la commande de chat !911 : les appels passent par le telephone.

    Rien n'est modifie dans l'addon 911 lui-meme : si ce fichier disparait, la
    commande et les services d'origine reviennent tels quels.
]]--

local C = SunsetPhone.Config

-- Les metiers sont declares en variables globales (TEAM_TAXI...) par DarkRP :
-- on les resout au dernier moment, une fois les metiers crees.
local function ResolveTeams(tNames)
    local tTeams = {}
    for _, vTeam in ipairs(tNames or {}) do
        local iTeam = isnumber(vTeam) and vTeam or _G[vTeam]
        if isnumber(iTeam) then tTeams[#tTeams + 1] = iTeam end
    end
    return tTeams
end

local function InstallExtraServices()
    if not istable(CONFIG_SERVICES) or not istable(CONFIG_SERVICES.Settings) then return false end

    -- Renommages : la nouvelle clef reprend exactement l'ancienne definition
    for sOld, sNew in pairs(C.ServiceRenames or {}) do
        local tOld = CONFIG_SERVICES.Settings[sOld]
        if tOld and not CONFIG_SERVICES.Settings[sNew] then
            CONFIG_SERVICES.Settings[sNew] = tOld
            CONFIG_SERVICES.Settings[sOld] = nil
            SunsetPhone:Log("Service %s renomme en %s", sOld, sNew)
        end
    end

    for sName, tService in pairs(C.ExtraServices or {}) do
        if not CONFIG_SERVICES.Settings[sName] then
            local tTeams = ResolveTeams(tService.teams)
            if #tTeams == 0 then
                SunsetPhone:Log("Service %s ignore : aucun metier valide", sName)
            else
                CONFIG_SERVICES.Settings[sName] = {
                    Teams       = tTeams,
                    Description = tService.desc or ("Appelle " .. sName),
                    icon        = tService.icon or "services/siren.png",
                    price       = tService.price or 0,
                    CustomCheck = function() return true end,
                    FailMessage = "Indisponible.",
                    plyOnline   = tService.plyOnline or 0,
                }
                SunsetPhone:Log("Service %s ajoute (%d metier(s))", sName, #tTeams)
            end
        end
    end
    return true
end

-- La config 911 est construite sur Initialize : on passe apres.
local function Install(iTry)
    if InstallExtraServices() then return end
    if (iTry or 0) > 10 then return end
    timer.Simple(3, function() Install((iTry or 0) + 1) end)
end

hook.Add("Initialize", "SunsetPhone:Services", function()
    timer.Simple(5, function() Install(0) end)
end)
timer.Simple(8, function() Install(0) end)

-- La commande de chat n'a plus lieu d'etre : tout passe par l'app Services.
if SERVER and C.Disable911Command then
    timer.Simple(10, function()
        if hook.GetTable()["PlayerSay"] and hook.GetTable()["PlayerSay"]["servicesCommand"] then
            hook.Remove("PlayerSay", "servicesCommand")
            SunsetPhone:Log("Commande !911 desactivee (les appels passent par le telephone)")
        end
    end)
end

