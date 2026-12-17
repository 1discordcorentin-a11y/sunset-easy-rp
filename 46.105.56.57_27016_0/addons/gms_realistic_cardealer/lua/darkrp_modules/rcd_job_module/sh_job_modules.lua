-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/darkrp_modules/rcd_job_module/sh_job_modules.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

TEAM_CARDEALER = DarkRP.createJob("Cardealer Job", {
    color = Color(158, 38, 228),
    model = {"models/player/odessa.mdl"},
    description = [[ Sell vehicle to other people ! ]],
    weapons = {},
    command = "cardealer",
    max = 1,
    salary = 20,
    admin = 0,
    vote = false,
    category = "Citizens",
    hasLicense = false
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

DarkRP.createCategory{
	name = "Cardealer Job", 
	categorises = "entities",
	startExpanded = true,
	color = Color(158, 38, 228),
	canSee = function(ply) return true end,
	sortOrder = 100,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

DarkRP.createEntity("Showcase", {
	ent = "rcd_showcase",
	model = "models/dimitri/kobralost/stand.mdl",
	price = 500,
	max = 2,
	cmd = "rcd_showcase",
	allowed = {TEAM_CARDEALER},
    category = "Cardealer Job",
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

DarkRP.createEntity("Printer", {
	ent = "rcd_printer",
	model = "models/dimitri/kobralost/printer.mdl",
	price = 500,
	max = 2,
	cmd = "rcd_printer",
	allowed = {TEAM_CARDEALER},
    category = "Cardealer Job",
})

