-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/groupchats.lua
--[[---------------------------------------------------------------------------
Chats de groupe
---------------------------------------------------------------------------
Chat d'équipe réservé à certains métiers.
Par exemple, avec le chat de groupe de la police par défaut, les policiers, les chefs et le maire
peuvent se parler avec /g ou le chat d'équipe.

CRÉER UN CHAT DE GROUPE :
Méthode simple :
GAMEMODE:AddGroupChat(Liste des variables de métier séparées par des virgules)

Méthode avancée :
GAMEMODE:AddGroupChat(une fonction qui prend ply en argument et renvoie si ce joueur fait partie du groupe)
Réservé à ceux qui savent coder en Lua.

---------------------------------------------------------------------------]]
-- Exemple : GAMEMODE:AddGroupChat(TEAM_MOB, TEAM_GANG)
-- Exemple : GAMEMODE:AddGroupChat(function(ply) return ply:isCP() end)

