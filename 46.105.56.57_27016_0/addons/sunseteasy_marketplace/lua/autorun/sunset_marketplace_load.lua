-- oink.industries
-- lua source: addons/sunseteasy_marketplace/lua/autorun/sunset_marketplace_load.lua
--[[
    SunsetEasyRP - Marketplace (Place du marche)
    Loader

    Principe :
      - Un DEMANDEUR depose une "demande" : il veut un produit boutique et
        propose un montant en argent DarkRP. L'argent est debite et mis sous
        SEQUESTRE immediatement.
      - Les autres joueurs voient la demande dans le menu (classee par produit).
      - Un VENDEUR accepte la demande -> elle lui est RESERVEE 15 minutes, le
        temps qu'il livre le produit au demandeur.
      - Quand la livraison est confirmee (bouton du menu ou pont concommande de
        la boutique), le produit est donne au demandeur et le sequestre est
        verse au vendeur.

    L'argent etant debite reellement, les demandes sont persistees en base
    (mysqloo + fallback SQLite) pour ne rien perdre au redemarrage.

    /!\ sv_sql.lua n'est JAMAIS AddCSLuaFile -> les identifiants MySQL ne
        partent jamais au client.
]]--

if SERVER then
    AddCSLuaFile("sunseteasy_marketplace/sh_config.lua")
    AddCSLuaFile("sunseteasy_marketplace/sh_util.lua")
    AddCSLuaFile("sunseteasy_marketplace/cl_menu.lua")
    AddCSLuaFile("sunseteasy_marketplace/cl_menu_lua.lua")   -- menu Lua (clients 32 bits)

    include("sunseteasy_marketplace/sh_config.lua")
    include("sunseteasy_marketplace/sh_util.lua")
    include("sunseteasy_marketplace/sv_sql.lua")
    include("sunseteasy_marketplace/sv_discord.lua")
    include("sunseteasy_marketplace/sv_delivery.lua")
    include("sunseteasy_marketplace/sv_offers.lua")
    include("sunseteasy_marketplace/sv_network.lua")
else
    include("sunseteasy_marketplace/sh_config.lua")
    include("sunseteasy_marketplace/sh_util.lua")
    include("sunseteasy_marketplace/cl_menu.lua")
    include("sunseteasy_marketplace/cl_menu_lua.lua")
end

