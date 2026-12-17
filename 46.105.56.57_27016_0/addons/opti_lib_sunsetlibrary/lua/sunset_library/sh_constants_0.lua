-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/sh_constants.lua
Sunset.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true,
	["SemiBold"] = true,
	["Regular"] = true
}

Sunset.Constants["mMaterials"] = {

	["blurscreen"] = Material("pp/blurscreen"),
	["lockpick"] = Material("slp/lock.png", "alphatest smooth"),
    ["refresh"] = Material("icon16/arrow_refresh.png")

}

Sunset.Constants["tDoorsClasses"] = {

	["func_door_rotating"] = true,
    ["func_door"] = true,
    ["prop_door_rotating"] = true

}

Sunset.Constants["cColors"] = {

	["white"] = color_white,
	["white_bg1"] = color_white,
	
    ["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),
	["blue_bg5"] = Color(10, 167, 214),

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

    ["gray_bg1"] = Color(151, 151, 151),
    
    ["orange_bg1"] = Color(248, 86, 3),
	["orange_bg2"] = Color(211, 84, 0),

    ["yellow_bg1"] = Color(255, 215, 0),
    ["gray_bg1"] = Color(155, 148, 148),

	["black_bg1"] = Color(25, 25, 25),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(60, 60, 60),
	["black_bg4"] = Color(75, 75, 75),
    ["black_bg5"] = Color(50, 50, 50),
    ["black_bg6"] = Color(23, 24, 32),

	["health_bg"] = Color(66, 150, 55, 10),
	["health"] = Color(66, 150, 55, 220),
	["armor_bg"] = Color(22, 113, 173, 10),
	["armor"] = Color(22, 113, 173, 220),
	["hunger_bg"] = Color(219, 207, 30, 20),
	["hunger"] = Color(219, 207, 30, 220),

	["top1"] = Color(255, 215, 0),
    ["top2"] = Color(192, 192, 192),
    ["top3"] = Color(97, 78, 26)

}

-- Query allowed types
Sunset.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}

-- HUD Disable Elements
Sunset.Constants["sHUDElements"] = {
	
	["DarkRP_EntityDisplay"] = true,
    ["DarkRP_HUD"] = true,
	["DarkRP_LocalPlayerHUD"] = true,
	["DarkRP_Hungermod"] = true,
	["DarkRP_Agenda"] = true,
	["DarkRP_LockdownHUD"] = true,
	["DarkRP_ArrestedHUD"] = true,
	["CHudAmmo"] = true,
	["CHudHealth"] = true,
	["CHudBattery"] = true,
	["CHudSuitPower"] = true,
	["CHudSecondaryAmmo"] = true,
	--["CHudWeapon"] = true,
	["CHudDamageIndicator"] = true,
	--["CHudWeaponSelection"] = true,
	["DarkRP_ChatReceivers"] = true

}
