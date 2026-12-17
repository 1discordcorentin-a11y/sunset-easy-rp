-- oink.industries
-- lua source: lua/wos/dynabase/registers/ctaunt_register.lua

wOS.DynaBase:RegisterSource({
    Name = "Custom Taunt Extension",
    Type =  WOS_DYNABASE.EXTENSION,
    Shared = "models/player/wiltos/anim_extension_ctaunt.mdl",
})

hook.Add( "PreLoadAnimations", "wOS.DynaBase.MountCustomTaunt", function( gender )
    if gender != WOS_DYNABASE.SHARED then return end
    IncludeModel( "models/player/wiltos/anim_extension_ctaunt.mdl" )
end )
