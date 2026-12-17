-- oink.industries
-- lua source: addons/opti_gms_radio/lua/autorun/rdo_loader.lua
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

include("realistic_radio/sh_config_rdo.lua")
include("realistic_radio/sh_materials_rdo.lua")
include("realistic_radio/languages/sh_language_en.lua")
include("realistic_radio/languages/sh_language_ru.lua")
include("realistic_radio/languages/sh_language_fr.lua")
include("realistic_radio/languages/sh_language_de.lua")
include("realistic_radio/languages/sh_language_pl.lua")
include("realistic_radio/languages/sh_language_tr.lua")
include("realistic_radio/languages/sh_language_cn.lua")
include("realistic_radio/shared/sh_functions.lua")
include("realistic_radio/sh_advanced_config.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

if SERVER then 
    AddCSLuaFile("realistic_radio/sh_config_rdo.lua")
    AddCSLuaFile("realistic_radio/languages/sh_language_en.lua")
    AddCSLuaFile("realistic_radio/languages/sh_language_ru.lua")
    AddCSLuaFile("realistic_radio/languages/sh_language_fr.lua")
    AddCSLuaFile("realistic_radio/languages/sh_language_de.lua")
    AddCSLuaFile("realistic_radio/languages/sh_language_pl.lua")
    AddCSLuaFile("realistic_radio/languages/sh_language_tr.lua")
    AddCSLuaFile("realistic_radio/languages/sh_language_cn.lua")
    AddCSLuaFile("realistic_radio/shared/sh_functions.lua")
    AddCSLuaFile("realistic_radio/sh_materials_rdo.lua")
    AddCSLuaFile("realistic_radio/sh_advanced_config.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58 */
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* a59a3970488bac3bd43388fec9e24ff10127285ef5869fe412c4af20a8cbe6e9 */

    AddCSLuaFile("realistic_radio/client/cl_fonts.lua")
    AddCSLuaFile("realistic_radio/client/cl_main.lua")
    AddCSLuaFile("realistic_radio/client/cl_notify.lua")

    include("realistic_radio/server/sv_functions.lua")
    include("realistic_radio/server/sv_hook.lua")
    include("realistic_radio/server/sv_net.lua")
else 
    include("realistic_radio/client/cl_fonts.lua")
    include("realistic_radio/client/cl_main.lua")
    include("realistic_radio/client/cl_notify.lua")
end 

