-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/doorgroups.lua
--[[---------------------------------------------------------------------------
Groupes de portes
---------------------------------------------------------------------------
Le propriétaire du serveur peut attribuer certaines portes à un groupe de personnes, défini par leurs métiers.


CRÉER UN GROUPE DE PORTES :
AddDoorGroup("NOM DU GROUPE, affiché quand on regarde la porte", Team1, Team2, team3, team4, etc.)

Attention : les portes enregistrent le NOM du groupe. Renommer un groupe détache les portes
qui lui étaient attribuées : il faut alors les réattribuer en jeu.
---------------------------------------------------------------------------]]


-- Exemple : AddDoorGroup("Policiers et maire uniquement", TEAM_CHIEF, TEAM_POLICE, TEAM_MAYOR)
-- Exemple : AddDoorGroup("Vendeur d'armes uniquement", TEAM_GUN)

AddDoorGroup("Vendeur d'armes", TEAM_GUN)
AddDoorGroup("Medecin", TEAM_MEDIC)
AddDoorGroup("Caserne des pompiers", TEAM_CHEFPOMPIER, TEAM_POMPIER)
AddDoorGroup("Police", TEAM_CHIEF, TEAM_POLICE)
AddDoorGroup("Banque", TEAM_BANQUIER)
AddDoorGroup("Mairie", TEAM_MAYOR, TEAM_SECMAIRE, TEAM_GARDEMAIRE)
