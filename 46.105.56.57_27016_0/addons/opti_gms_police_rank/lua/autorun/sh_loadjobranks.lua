-- oink.industries
-- lua source: addons/opti_gms_police_rank/lua/autorun/sh_loadjobranks.lua
print("////////////////////////////////////////////")
print("//      Loading Job Ranks System Files    //")
print("//   www.gmodstore.com/scripts/view/2631  //")
print("//         Created by ToBadForYou         //")
print("////////////////////////////////////////////")
if SERVER then
	include("tbfy_jobranks/sh_jobranks_config.lua")
	include("tbfy_jobranks/sv_mysql.lua")
	include("tbfy_jobranks/sv_jobranks.lua")
	include("tbfy_jobranks/sh_jobranks.lua")
	
	AddCSLuaFile("tbfy_jobranks/sh_jobranks_config.lua")
	AddCSLuaFile("tbfy_jobranks/sh_jobranks.lua")
	AddCSLuaFile("tbfy_jobranks/cl_jobranks.lua")
elseif CLIENT then
	include("tbfy_jobranks/sh_jobranks_config.lua")
	include("tbfy_jobranks/sh_jobranks.lua")
    include("tbfy_jobranks/cl_jobranks.lua")	
end
