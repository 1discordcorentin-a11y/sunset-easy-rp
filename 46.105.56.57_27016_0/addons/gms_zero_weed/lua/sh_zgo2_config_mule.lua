-- oink.industries
-- lua source: addons/gms_zero_weed/lua/sh_zgo2_config_mule.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Mules = {}

local function AddMule(data) return table.insert(zgo2.config.Mules,data) end

AddMule({
	// Name of the transfer service
	name = "Fernando",
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	// How much does the transfer of weed cost per g
	cost = 3,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	// How much weed will be lost on the way (This value scales by distance, the further the destination is away the more weed will be lost but never more then this defined value)
	spillage = 10, // 10%
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	// How fast is this transfer server
	speed = 1,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	// Thumbnail image of the mule
	img = Material("materials/zerochain/zgo2/mules/Fernando.png", "noclamp smooth"),

	/*
	What job can use this mule
	jobs = {
		[TEAM_OTHER] = true,
	},

	// What rank can use this mule
	ranks = {
		["superadmin"] = true,
	},
	*/
})

AddMule({
	name = "Emilia",
	cost = 5,
	spillage = 5,
	speed = 1.25,
	img = Material("materials/zerochain/zgo2/mules/Emilia.png", "noclamp smooth")
})

// The transporter movie reference
AddMule({
	name = "Frank",
	cost = 15,
	spillage = 1,
	speed = 5,
	img = Material("materials/zerochain/zgo2/mules/Frank.png", "noclamp smooth"),
	jobs = zgo2.config.Jobs.Pro,
})

AddMule({
	name = "High Tony",
	cost = 1,
	spillage = 25,
	speed = 1.25,
	img = Material("materials/zerochain/zgo2/mules/Tony.png", "noclamp smooth")
})




// NOTE This Mule will be used if mules are disabled, since we need some travel informations
if zgo2.config.Marketplace.DisableMules then
	zgo2.config.Mules[ 6666 ] = {
		name = "Generic",
		cost = 0,
		spillage = 0,
		speed = 15,
	}
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

