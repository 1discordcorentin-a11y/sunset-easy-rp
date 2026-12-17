-- oink.industries
-- lua source: addons/opti_sunset_optimize/lua/sunset_optimize/client/cl_perf_zeros.lua
-- SUNSET PERF 24/09/2026 : reglages client par defaut pour les scripts Zeros (weed zgo2 / meth zmlab2)
-- Applique UNE seule fois par joueur (cookie) : ce sont des preferences, le joueur peut les remettre ensuite.
--   zgo2_cl_smoothgrow 0          : plus de SetModel/SetupBones par plante a chaque frame (croissance par pas de 1 s)
--   zgo2_cl_drawskank 0           : plus de fumee translucide au-dessus des plantes mures
--   zmlab2_cl_vfx_dynamiclight 0  : plus de lumieres dynamiques sur les machines de meth

hook.Add("InitPostEntity", "sunset_perf_zeros", function()
	if cookie.GetNumber("sunset_perf_zeros", 0) < 1 then
		RunConsoleCommand("zgo2_cl_smoothgrow", "0")
		RunConsoleCommand("zgo2_cl_drawskank", "0")
		RunConsoleCommand("zmlab2_cl_vfx_dynamiclight", "0")
		cookie.Set("sunset_perf_zeros", "1")
	end
end)

