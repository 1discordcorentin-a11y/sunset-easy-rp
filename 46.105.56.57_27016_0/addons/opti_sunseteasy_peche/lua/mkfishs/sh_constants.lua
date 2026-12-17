-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/mkfishs/sh_constants.lua
MKFishs.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKFishs.Constants["mMaterials"] = {
	["polygons_draw"] = Material("debug/debugdrawflatpolygons")
}

MKFishs.Constants["cColors"] = {

	["white"] = color_white,

	["black_bg1"] = Color(20, 20, 20),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(50, 50, 50),

	["gray_bg1"] = Color(187, 185, 185),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["blue_bg1"] = Color(21, 152, 240),
	["blue_bg2"] = Color(13, 102, 180),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),

	["yellow_bg1"] = Color(202, 163, 8),
	["yellow_bg2"] = Color(158, 128, 8),

    ["armory_blue"] = Color(0, 63, 255),
    ["armory_green"] = Color(19, 246, 0)

}

-- Query allowed types
MKFishs.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}
