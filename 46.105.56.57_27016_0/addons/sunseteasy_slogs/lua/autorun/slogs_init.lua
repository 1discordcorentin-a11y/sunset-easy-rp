-- oink.industries
-- lua source: addons/sunseteasy_slogs/lua/autorun/slogs_init.lua
--[[
    Sunset Logs (sunseteasy_slogs) - remplaçant de bLogs, 14/12/2026

    Journal des actions en jeu, stocké en MySQL (table sunset_logs, partagée prod + DEV,
    colonne srv), effacé au bout de 24 h. Lecture en jeu (!logs, réservé au staff) et sur
    le panel web (lmgm.fr/panel, onglet « Logs du jeu »).

    Fichiers :
      slogs/sh_config.lua   modules (numéros fixes en base), réglages, rangs
      slogs/sv_base.lua     base MySQL (connexion de DarkRP réutilisée), file d'écriture, purge
      slogs/sv_combat.lua   combats entre joueurs + enregistrement de la scène (positions, tirs)
      slogs/sv_modules.lua  les hooks de chaque module
      slogs/sv_net.lua      recherche et envoi au panel en jeu, direct
      slogs/cl_texte.lua    polices, couleurs, texte enrichi des logs
      slogs/cl_menu.lua     le panel en jeu : réseau + version Lua (clients 32 bits), menu C
      slogs/cl_html.lua     la page HTML du panel (clients 64 bits)
      slogs/cl_menu_html.lua  le panel DHTML (pont entre la page et le Lua)
      slogs/cl_combat.lua   la scène 3D rejouable d'un combat (pour les deux versions)
]]

SLogs = SLogs or {}

if SERVER then
    AddCSLuaFile("slogs/sh_config.lua")
    AddCSLuaFile("slogs/cl_texte.lua")
    AddCSLuaFile("slogs/cl_menu.lua")
    AddCSLuaFile("slogs/cl_html.lua")
    AddCSLuaFile("slogs/cl_menu_html.lua")
    AddCSLuaFile("slogs/cl_combat.lua")

    include("slogs/sh_config.lua")
    include("slogs/sv_base.lua")
    include("slogs/sv_combat.lua")
    include("slogs/sv_modules.lua")
    include("slogs/sv_net.lua")
else
    include("slogs/sh_config.lua")
    include("slogs/cl_texte.lua")
    include("slogs/cl_menu.lua")
    include("slogs/cl_html.lua")
    include("slogs/cl_menu_html.lua")
    include("slogs/cl_combat.lua")
end

