-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/demotegroups.lua
--[[---------------------------------------------------------------------------
Groupes de rétrogradation
---------------------------------------------------------------------------
Quand un chef de la police est rétrogradé, on veut aussi l'empêcher de redevenir simple policier.
C'est à ça que servent les groupes de rétrogradation.

Un joueur rétrogradé d'un métier du groupe est banni de TOUS les métiers du groupe.
Les exemples ci-dessous sont les groupes de rétrogradation par défaut.

CRÉER UN GROUPE DE RÉTROGRADATION :
DarkRP.createDemoteGroup("Nom du groupe", {TEAM1, TEAM2})
---------------------------------------------------------------------------]]


-- Exemple : DarkRP.createDemoteGroup("Policiers", {TEAM_POLICE, TEAM_CHIEF})
-- Exemple : DarkRP.createDemoteGroup("Gangsters", {TEAM_GANG, TEAM_MOB})

