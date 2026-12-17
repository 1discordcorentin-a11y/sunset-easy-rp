-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/mkbseller/sh_constants.lua
MKBSeller.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKBSeller.Constants["cColors"] = {

	["white"] = color_white,

	["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),

	["green_bg1"] = Color(46, 204, 113),
    ["green_bg2"] = Color(39, 174, 96),
    ["green_bg3"] = Color(76, 209, 55),
    ["green_bg4"] = Color(42, 189, 105),

    ["red_bg1"] = Color(234, 32, 39, 255),
    ["red_bg2"] = Color(232, 65, 24, 255),
    ["red_bg3"] = Color(231, 76, 60, 255),
    ["red_bg4"] = Color(235, 47, 6, 255),
    ["red_bg5"] = Color(232, 65, 24, 130),
    ["red_bg6"] = Color(155, 31, 31),
    ["red_bg7"] = Color(216, 39, 39),

}

-- Query allowed types
MKBSeller.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}
