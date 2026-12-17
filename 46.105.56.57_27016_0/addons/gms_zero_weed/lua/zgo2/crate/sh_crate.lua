-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/crate/sh_crate.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Crate = zgo2.Crate or {}
zgo2.Crate.List = zgo2.Crate.List or {}

/*

	Players can use crates to easly move multiple weedbranches

*/
zgo2.Crate.Spots = {
	[1] = Vector(10,0,5),
	[2] = Vector(0,0,5),
	[3] = Vector(-10,0,5),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	[4] = Vector(5,0,7),
	[5] = Vector(-5,0,7),

	[6] = Vector(10,0,10),
	[7] = Vector(0,0,10),
	[8] = Vector(-10,0,10),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	[9] = Vector(5,0,12),
	[10] = Vector(-5,0,12),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	[11] = Vector(10,0,15),
	[12] = Vector(0,0,15),
	[13] = Vector(-10,0,15),

	[14] = Vector(5,0,17),
	[15] = Vector(-5,0,17),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	[16] = Vector(10,0,20),
	[17] = Vector(0,0,20),
	[18] = Vector(-10,0,20),

	[19] = Vector(5,0,22),
	[20] = Vector(-5,0,22),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	[21] = Vector(10,0,25),
	[22] = Vector(0,0,25),
	[23] = Vector(-10,0,25),

	[24] = Vector(5,0,27),
	[25] = Vector(-5,0,27),
}

