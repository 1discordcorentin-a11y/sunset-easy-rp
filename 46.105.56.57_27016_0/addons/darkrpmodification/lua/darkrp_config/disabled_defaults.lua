-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_config/disabled_defaults.lua
--[[---------------------------------------------------------------------------
Éléments par défaut de DarkRP désactivés
---------------------------------------------------------------------------

DarkRP est livré avec plein d'éléments par défaut :
    - des tas de modules
    - des métiers par défaut
    - des cargaisons et des armes
    - des entités (comme l'imprimante à billets)
    et bien d'autres

Pour désactiver ou remplacer un élément par défaut, c'est ici qu'il faut le désactiver.

Remarque : pour modifier par exemple le métier officiel de médecin, vous DEVEZ désactiver celui par défaut dans ce fichier !
Copiez ensuite le médecin de DarkRP et collez-le dans darkrp_customthings/jobs.lua

Les noms entre crochets sont les noms internes de DarkRP : ne pas les traduire.
---------------------------------------------------------------------------]]


--[[---------------------------------------------------------------------------
Liste des modules désactivés. true pour désactiver, false pour activer.
Les modules absents de cette liste sont activés par défaut.
Certains addons remplacent un des modules ci-dessous et ont besoin qu'il reste activé pour fonctionner.
Dans ces rares cas, on s'en rend vite compte : on attend que quelque chose se passe, et rien ne se passe.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["modules"] = {
    ["afk"]              = true,
    ["chatsounds"]       = true,
    ["events"]           = true, -- feu/props inflammables non utilises (timer FlammableProps 10x/s economise)
    ["fpp"]              = false,
    ["f1menu"]           = true,
    ["f4menu"]           = true,
    ["hitmenu"]          = false,
    ["hud"]              = false,
    ["hungermod"]        = false,
    ["playerscale"]      = false,
    ["sleep"]            = true,
    ["fadmin"]           = false,
    ["animations"]       = false,
    ["chatindicator"]    = false,
}

--[[---------------------------------------------------------------------------
Métiers par défaut désactivés. true pour désactiver, false pour activer.

REMARQUE : si vous désactivez un métier puis le recréez, ce qui dépend de ce métier risque de ne plus marcher.
Par exemple, si vous désactivez le vendeur d'armes et créez un nouveau métier TEAM_GUN, il faut recréer
les cargaisons, groupes de portes, etc. en y incluant votre métier pour qu'ils fonctionnent avec lui.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["jobs"] = {
    ["chief"]     = true,
    ["citizen"]   = true,
    ["cook"]      = true, -- Hungermod uniquement
    ["cp"]        = true,
    ["gangster"]  = true,
    ["gundealer"] = true,
    ["hobo"]      = true,
    ["mayor"]     = true,
    ["medic"]     = true,
    ["mobboss"]   = true,
}

--[[---------------------------------------------------------------------------
Cargaisons et pistolets
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["shipments"] = {
    ["AK47"]         = true,
    ["Desert eagle"] = true,
    ["Fiveseven"]    = true,
    ["Glock"]        = true,
    ["M4"]           = true,
    ["Mac 10"]       = true,
    ["MP5"]          = true,
    ["P228"]         = true,
    ["Pump shotgun"] = true,
    ["Sniper rifle"] = true,
}

--[[---------------------------------------------------------------------------
Entités
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["entities"] = {
    ["Drug lab"]      = true,
    ["Gun lab"]       = true,
    ["Money printer"] = true,
    ["Microwave"]     = true, -- Hungermod uniquement
    ["Tip Jar"]       = true,
}

--[[---------------------------------------------------------------------------
Véhicules
(il n'y a pour l'instant aucun véhicule par défaut)
Peut servir à désactiver les véhicules ajoutés dans le vehicles.lua du dossier darkrp_customthings.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["vehicles"] = {

}

--[[---------------------------------------------------------------------------
Nourriture
La nourriture n'est active que si le module hungermod est activé (voir les modules plus haut).
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["food"] = {
    ["Banana"]           = true,
    ["Bunch of bananas"] = true,
    ["Melon"]            = true,
    ["Glass bottle"]     = true,
    ["Pop can"]          = true,
    ["Plastic bottle"]   = true,
    ["Milk"]             = true,
    ["Bottle 1"]         = true,
    ["Bottle 2"]         = true,
    ["Bottle 3"]         = true,
    ["Orange"]           = true,
}

--[[---------------------------------------------------------------------------
Groupes de portes
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["doorgroups"] = {
    ["Cops and Mayor only"] = false,
    ["Gundealer only"]      = false,
}


--[[---------------------------------------------------------------------------
Boîtes de munitions
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["ammo"] = {
    ["Pistol ammo"]  = true,
    ["Rifle ammo"]   = true,
    ["Shotgun ammo"] = true,
}

--[[---------------------------------------------------------------------------
Agendas
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["agendas"] = {
    ["Gangster's agenda"] = true,
    ["Police agenda"] = true,
}

--[[---------------------------------------------------------------------------
Chats de groupe (chat avec /g)
Les chats de groupe n'ont pas de nom : on utilise leur numéro.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["groupchat"] = {
    [1] = false, -- Chat de groupe de la police (maire, policiers, chef et/ou vos métiers de police personnalisés)
    [2] = false, -- Chat de groupe entre les gangsters et le parrain
    [3] = false, -- Chat de groupe entre joueurs du même métier
}

--[[---------------------------------------------------------------------------
Métiers de tueur à gages
true pour désactiver
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["hitmen"] = {
    ["mobboss"] = false,
}

--[[---------------------------------------------------------------------------
Groupes de rétrogradation
Un joueur rétrogradé de n'importe quel métier du groupe est temporairement banni
de tous les métiers du groupe
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["demotegroups"] = {
    ["Cops"]      = false,
    ["Gangsters"] = false,
}

--[[---------------------------------------------------------------------------
Contournements

DarkRP contourne certains bugs de GMod et d'autres addons mal (ou pas) maintenus.
Désactiver un contournement fait réapparaître le bug correspondant.
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults["workarounds"] = {
    ["os.date() Windows crash"]                      = false,
    ["SkidCheck"]                                    = false,
    ["Error on edict limit"]                         = false,
    ["Durgz witty sayings"]                          = false,
    ["ULX /me command"]                              = false,
    ["gm_save"]                                      = false,
    ["rp_downtown_v4c_v2 rooftop spawn"]             = false,
    ["White flashbang flashes"]                      = false,
    ["APAnti"]                                       = false,
    ["Wire field generator exploit fix"]             = false,
    ["Door tool class fix"]                          = false,
    ["Constraint crash exploit fix"]                 = false,
    ["Deprecated console commands"]                  = false,
    ["disable CAC"]                                  = false,
}

