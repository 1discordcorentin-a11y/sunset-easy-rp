-- oink.industries
-- lua source: addons/opti_sunset_optimize/lua/sunset_optimize/client/cl_perf_tfa.lua
-- SUNSET PERF 24/09/2026 : reglages client TFA appliques UNE SEULE FOIS (cookie),
-- le joueur peut ensuite les remettre comme il veut dans le menu TFA.
--  - cl_tfa_3dscope_quality 1       : lunettes a rendu (SUSAT, VUDU, L115) en demi-resolution
--                                     au lieu de plein ecran (reste net en visee).
--  - cl_tfa_fx_rtscopeblur_passes 1 : flou autour de ces lunettes en 1 passe au lieu de 3.
--  - cl_tfa_fx_muzzleflashsmoke 0   : pas de fumee eclairee a chaque tir (le flash reste).
--  - cl_tfa_fx_ejectionsmoke 0      : pas de fumee d'ejection (douilles deja coupees).

hook.Add("InitPostEntity", "SunsetPerf_TFA_ClientDefaults", function()
	if cookie.GetNumber("sunset_perf_tfa", 0) < 1 then
		RunConsoleCommand("cl_tfa_3dscope_quality", "1")
		RunConsoleCommand("cl_tfa_fx_rtscopeblur_passes", "1")
		RunConsoleCommand("cl_tfa_fx_muzzleflashsmoke", "0")
		RunConsoleCommand("cl_tfa_fx_ejectionsmoke", "0")

		cookie.Set("sunset_perf_tfa", "1")
	end
end)

