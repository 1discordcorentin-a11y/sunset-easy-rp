-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/bricks_server_luacfg_gangs.lua
--[[ LUA CONFIG ]]--
BRICKS_SERVER.GANGS.LUACFG = {}
BRICKS_SERVER.GANGS.LUACFG.UseMySQL = true -- Sauvegarde des familles en MySQL (base dédiée ; identifiants dans sv_mysql.lua → BRICKS_GANG_DB_CONFIG)

BRICKS_SERVER.GANGS.LUACFG.MenuCommands = {

    ["!famille"] = true,
    ["!familles"] = true,
    ["!gang"] = true,
    ["!gangs"] = true,
    
    ["/famille"] = true,
    ["/familles"] = true,
    ["/gang"] = true,
    ["/gangs"] = true,

}
