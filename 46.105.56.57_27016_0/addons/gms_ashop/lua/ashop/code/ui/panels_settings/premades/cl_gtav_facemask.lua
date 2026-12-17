-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_gtav_facemask.lua
ashop.RegisterPremade("GTAV Facemask", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Head1"},
            "Facemask"
        }
    },

    items = {
        {
            name = "Bandana",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/bandana.mdl',
                [3] = Vector(-1.125, -0.625, -0.0625),
                [4] = Angle(0, -90.3125, -90.3125),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [12] = 150,
                [13] = Vector(200, 200, 200)
            }
        },

        {
            name = "Mask",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask5.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-3.375, -67, -90.3125),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [12] = 150,
                [13] = Vector(200, 131, 105)
            }
        },

        {
            name = "Mask 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Mask 3",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [11] = 2,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Mask 4",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Mask 5",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Bear",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/bear.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 0.96875, 0.96875),
                [10] = false,
                [11] = 3,
                [12] = 190,
                [13] = Vector(200, 132, 44)
            }
        },

        {
            name = "Cat",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/cat.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 0.96875, 0.96875),
                [10] = false,
                [11] = 3,
                [12] = 160,
                [13] = Vector(200, 125, 51)
            }
        },

        {
            name = "Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/fox.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 3,
                [12] = 180,
                [13] = Vector(200, 119, 24)
            }
        },

        {
            name = "Gingerbread",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/gingerbread.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 130, 115)
            }
        },

        {
            name = "Hawk",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/hawk_1.mdl',
                [3] = Vector(-1.59375, -0.71875, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 180,
                [13] = Vector(200, 130, 92)
            }
        },

        {
            name = "Hawk 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/hawk_2.mdl',
                [3] = Vector(-1.59375, -0.71875, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 200,
                [13] = Vector(200, 130, 94)
            }
        },

        {
            name = "Owl",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/owl.mdl',
                [3] = Vector(0.3125, -0.65625, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 160,
                [13] = Vector(200, 139, 52)
            }
        },

        {
            name = "Penguin",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/penguin.mdl',
                [3] = Vector(1.1875, 0.0625, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 1.03125, 1),
                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 126, 104)
            }
        },

        {
            name = "Pig",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/pig.mdl',
                [3] = Vector(-0.0625, -0.78125, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 1.03125, 1),
                [10] = false,
                [11] = 0,
            }
        },

        {
            name = "Pig 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/pig.mdl',
                [3] = Vector(-0.0625, -0.78125, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 1.03125, 1),
                [10] = false,
                [11] = 1,
                [12] = 150,
                [13] = Vector(200, 81, 100)
            }
        },

        {
            name = "Wolf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/wolf.mdl',
                [3] = Vector(-0.0625, -0.78125, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 0.96875, 1),
                [10] = false,
                [11] = 0,
                [12] = 180,
                [13] = Vector(200, 135, 57)
            }
        },

        {
            name = "Mask 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(-0.125, -0.96875, -0.125),
                [4] = Angle(-3.375, -67, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 7",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.125, -0.9375, -0.125),
                [4] = Angle(-3.375, -67, -90.3125),
                [10] = false,
                [11] = 1,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 8",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 2,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 9",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 10",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 4,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 11",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 5,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 12",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 6,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 13",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 7,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 14",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 8,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 15",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 9,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 16",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 10,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 17",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 11,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 18",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 12,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 19",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 13,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 20",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 14,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 21",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 22",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 1,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 23",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 2,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 24",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 25",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 4,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 26",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 5,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 27",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 6,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 28",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 7,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 29",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 8,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 29",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 8,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Head Wrap 1",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap1.mdl',
                [4] = Angle(180, 89.875, 90.3125),
                [10] = false,
            },
        },

        {
            name = "Head Wrap 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap1.mdl',
                [4] = Angle(180, 89.875, 90.3125),
                [10] = false,
                [11] = 4,
            },
        },

        {
            name = "Head Wrap 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
            },
        },

        {
            name = "Head Wrap 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Head Wrap 5",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Head Wrap 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Monkey",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
            },
        },

        {
            name = "Monkey 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Monkey 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Monkey 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Ninja",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 0,
            },
        },

        {
            name = "Ninja 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Ninja 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Ninja 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Ninja 5",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 4,
            },
        },

        {
            name = "Ninja 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 5,
            },
        },

        {
            name = "Ninja 7",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 6,
            },
        },

        {
            name = "Ninja 8",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 7,
            },
        },

        {
            name = "Ninja 9",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 8,
            },
        },

        {
            name = "Ninja 10",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 9,
            },
        },

        {
            name = "Ninja 11",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 10,
            },
        },

        {
            name = "Skull",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
            },
        },

        {
            name = "Skull 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Skull 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Skull 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Frankenstein",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/zombie.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 0,
            },
        },

        {
            name = "Frankenstein 1",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/zombie.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Bag",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
            },
        },

        {
            name = "Bag 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Bag 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Bag 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Bag 5",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 11,
            },
        },

        {
            name = "Bag 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 16,
            },
        },

        {
            name = "Bag 7",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 22,
            },
        },
    },
})
