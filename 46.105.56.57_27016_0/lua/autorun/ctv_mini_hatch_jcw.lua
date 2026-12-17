-- oink.industries
-- lua source: lua/autorun/ctv_mini_hatch_jcw.lua
local V = {
	-- Required information
	Name = "MINI JCW Convertible",
	Model = "models/ctvehicles/mini/hatch_jcw_convertible.mdl",
	Class = "prop_vehicle_jeep",
	Category = "CTVehicles",

	-- Optional information
	Author = "CTV",
	Information = "SMTK",

	KeyValues = {
		vehiclescript = "scripts/vehicles/ctvehicles/ctv_mini_hatch_jcw_convertible.txt"
	}
}
list.Set( "Vehicles", "ctv_mini_hatch_jcw_convertible", V )

if SERVER then
	-- Optimisation : l'original scannait TOUS les vehicules a chaque tick et
	-- reappliquait SetSubMaterial en boucle meme sans changement. Passage a
	-- 2x/s + application uniquement quand l'etat (conducteur) change.
	-- Effet visuel identique : le HUD s'allume/s'eteint en 0.5s max.
	local MODEL = "models/ctvehicles/mini/hatch_jcw_convertible.mdl"

	timer.Create("jcw_mini_convertible_stuff", 0.5, 0, function()
		for _, ent in ipairs(ents.FindByClass("prop_vehicle_jeep*")) do
			if ent:GetModel() == MODEL then
				local lit = IsValid(ent:GetDriver())
				if ent.jcw_hud_lit ~= lit then
					ent.jcw_hud_lit = lit
					ent:SetSubMaterial(19, lit
						and "models/ctvehicles/mini/hatch_jcw_convertible/hud"
						or "models/ctvehicles/shared/vmt/black")
				end
			end
		end
	end)
end
