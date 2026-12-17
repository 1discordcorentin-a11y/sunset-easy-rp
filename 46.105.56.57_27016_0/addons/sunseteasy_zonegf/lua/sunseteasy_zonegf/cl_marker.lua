-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/sunseteasy_zonegf/cl_marker.lua
--[[
    SunsetEasyRP - Zone GF
    Ouverture du menu (client)

    L'entree de la zone se fait via le PNJ "sunseteasy_zonegf_npc" : appuyer sur E
    dessus -> net ZoneGF:OpenMenu (cf. son init.lua). On recoit ici l'ordre
    d'ouverture du menu. (L'ancien totem 3D au sol a ete remplace par le PNJ.)
]]--

ZoneGF = ZoneGF or {}

net.Receive("ZoneGF:OpenMenu", function()
    ZoneGF:OpenMenu()
end)

