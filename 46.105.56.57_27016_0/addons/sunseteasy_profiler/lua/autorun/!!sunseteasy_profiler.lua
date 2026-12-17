-- oink.industries
-- lua source: addons/sunseteasy_profiler/lua/autorun/!!sunseteasy_profiler.lua
--[[
    SunsetEasyRP - Profiler serveur
    Loader

    Outil d'audit de performance : mesure ce que chaque addon coute en temps
    Lua par tick serveur (hooks, timers, net.Receive, Think des entites/armes,
    residuel gamemode), et l'affiche dans un panel DHTML admin avec drill-down
    (clic sur un addon -> detail hook par hook).

    Le fichier autorun est prefixe "!!" pour se charger AVANT les autres addons :
    on wrappe timer.Create/timer.Simple des le demarrage, sinon les timers crees
    au chargement des addons (gms_*, opti_*...) seraient invisibles au profiler.

    L'instrumentation lourde (hooks, net, entites) n'est posee QUE pendant une
    session de capture, puis integralement retiree : cout nul hors capture.

    Usage :
      - en jeu (superadmin) : !profiler  (ou commande console "sunset_profiler")
      - console serveur     : sunset_profiler_capture <secondes>
      - dans le panel !perf : boutons "Memoire" (memoire Lua du serveur) et
        "Entites" (entites reseau recues) ; raccourcis !perfmem / !perfent
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_profiler/sh_config.lua")
    AddCSLuaFile("sunseteasy_profiler/cl_menu.lua")
    AddCSLuaFile("sunseteasy_profiler/cl_menu_lua.lua")
    AddCSLuaFile("sunseteasy_profiler/sh_io.lua")

    include("sunseteasy_profiler/sh_config.lua")
    include("sunseteasy_profiler/sv_core.lua")
    include("sunseteasy_profiler/sh_io.lua")     -- SQL, fichiers, NW vars (pendant une capture)
    include("sunseteasy_profiler/sv_network.lua")
    include("sunseteasy_profiler/sv_memoire.lua") -- recensement memoire + !perfent
else
    include("sunseteasy_profiler/sh_config.lua")
    include("sunseteasy_profiler/cl_menu.lua")
    -- SQL (SQLite client), fichiers. Garde : un lua refresh de ce chargeur avant le
    -- reboot qui envoie sh_io.lua aux joueurs ne doit pas faire d'erreur chez eux.
    if file.Exists("sunseteasy_profiler/sh_io.lua", "LUA") then
        include("sunseteasy_profiler/sh_io.lua")
    end
    include("sunseteasy_profiler/cl_menu_lua.lua") -- version Lua du panel (32 bits)
end

