-- oink.industries
-- lua source: addons/opti_wks_workshoplua/lua/autorun/nuc_frpkrmc_sv.lua
--------------------------------------------
--*/ NUC JOIN THE BATTLE
--------------------------------------------
MsgC (Color(255, 255, 255), [[                                                                                                              
= NUC - Fuck rp_resetallmoney command loaded!
]])

--------------------------------------------
--*/ BASE
--------------------------------------------
hook.Add( "Initialize", "NUC_FUCK_RP_RESETALLMONEY_COMMAND", function() 
	concommand.Remove( "rp_resetallmoney" )   
end)

