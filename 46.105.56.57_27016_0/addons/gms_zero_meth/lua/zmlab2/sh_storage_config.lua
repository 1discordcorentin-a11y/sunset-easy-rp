-- oink.industries
-- lua source: addons/gms_zero_meth/lua/zmlab2/sh_storage_config.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.config = zmlab2.config or {}
zmlab2.config.Storage = zmlab2.config.Storage or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

// Here are all the entities which can be bought from the storage
zmlab2.config.Storage.Shop = {
	[1] = {
		name = zmlab2.language["acid_title"],
		desc = zmlab2.language["acid_desc"],
		class = "zmlab2_item_acid",
		model = "models/zerochain/props_methlab/zmlab2_acid.mdl",
		price = 10,
		// Defines how many items of that class the player can spawn
		limit = 5,

		// Which rank is allowed to buy this?
		/*
		rank = {
			["vip"] = true,
		},
		*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

		// Which job is allowed to buy this?
		/*
		job = {
			[TEAM_ZMLAB2_COOK] = true
		},
		*/

		// You can use this to restrict this for any other reason
		/*
		customcheck = function(ply)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		end,
		*/
	},
	[2] = {
		name = zmlab2.language["methylamine_title"],
		desc = zmlab2.language["methylamine_desc"],
		class = "zmlab2_item_methylamine",
		model = "models/zerochain/props_methlab/zmlab2_methylamine.mdl",
		price = 10,
		limit = 3
	},
	[3] = {
		name = zmlab2.language["aluminum_title"],
		desc = zmlab2.language["aluminum_desc"],
		class = "zmlab2_item_aluminium",
		model = "models/zerochain/props_methlab/zmlab2_aluminium.mdl",
		price = 10,
		limit = 10
	},
	[4] = {
		name = zmlab2.language["lox_title"],
		desc = zmlab2.language["lox_desc"],
		class = "zmlab2_item_lox",
		model = "models/zerochain/props_methlab/zmlab2_lox.mdl",
		price = 10,
		limit = 3
	},
	[5] = {
		name = zmlab2.language["crate_title"],
		desc = zmlab2.language["crate_desc"],
		class = "zmlab2_item_crate",
		model = "models/zerochain/props_methlab/zmlab2_crate.mdl",
		price = 10,
		limit = 5
	},
	[6] = {
		name = zmlab2.language["palette_title"],
		desc = zmlab2.language["palette_desc"],
		class = "zmlab2_item_palette",
		model = "models/zerochain/props_methlab/zmlab2_palette.mdl",
		price = 10,
		limit = 1
	},
	[7] = {
		name = zmlab2.language["crusher_title"],
		desc = zmlab2.language["crusher_desc"],
		class = "zmlab2_item_autobreaker",
		model = "models/zerochain/props_methlab/zmlab2_autobreaker.mdl",
		price = 10000,
		limit = 1,
		/*
		rank = {
			["vip"] = true,
		},
		*/
	}
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

