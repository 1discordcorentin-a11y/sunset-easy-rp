-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_fortnitebag.lua
ashop.RegisterPremade("Fortnite Bag", {
        requireWorkshop = "2808525184",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Spine2"},
                ashop.L('ClothesDefaultBack')
            },
        },

        items = {
            {
                name = "Adventure Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/adventure bag/adventure bag.mdl',
                    [3] = Vector(5.375, -0.75, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Adventure Bag 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/adventure bag/adventure bag.mdl',
                    [3] = Vector(5.375, -0.75, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                    [11] = 0
                },
            },

            {
                name = "Adventure Bag 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/adventure bag/adventure bag.mdl',
                    [3] = Vector(5.375, -0.75, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                    [11] = 2
                },
            },

            {
                name = "Alien Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/alien backpack/alien backpack.mdl',
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Antidote Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/antidote/antidote.mdl',
                    [3] = Vector(4.8125, 0, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Antidote Purple Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/antidote purple/antidote purple.mdl',
                    [3] = Vector(-5.375, 0, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Antidote Toxin Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/antidote toxin/antidote toxin.mdl',
                    [3] = Vector(-5.375, -0.75, 0),
                    [4] = Angle(0, 94.90625, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Basecamp Bag Hazard",
                rendering = 1,
                metadata = {
                    [1] = 'models/basecamp bag hazard/basecamp bag hazard.mdl',
                    [3] = Vector(5.5, 0, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Blade Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/blade bag/blade bag.mdl',
                    [3] = Vector(5.09375, 0.0625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Blade Bag Chic",
                rendering = 1,
                metadata = {
                    [1] = 'models/blade bag chic/blade bag chic.mdl',
                    [3] = Vector(5.09375, -0.90625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Blade Bag Yellow",
                rendering = 1,
                metadata = {
                    [1] = 'models/blade bag yellow/blade bag yellow.mdl',
                    [3] = Vector(5.09375, -0.90625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Cryo Chamber",
                rendering = 1,
                metadata = {
                    [1] = 'models/cryo chamber/cryo chamber.mdl',
                    [3] = Vector(1.3125, -0.90625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Double Play",
                rendering = 1,
                metadata = {
                    [1] = 'models/double play/double play.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Foundations Cape",
                rendering = 1,
                metadata = {
                    [1] = 'models/foundations cape/foundations cape.mdl',
                    [3] = Vector(-55, 4.9375, 3.96875),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Foxbow Quivers",
                rendering = 1,
                metadata = {
                    [1] = 'models/foxbow quivers/foxbow quivers.mdl',
                    [3] = Vector(5.65625, -0.46875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Foxbow Quivers 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/foxbow quivers/foxbow quivers.mdl',
                    [3] = Vector(5.65625, -0.46875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Hot Wings",
                rendering = 1,
                metadata = {
                    [1] = 'models/hot wings/hot wings.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Hot Wings 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/hot wings/hot wings.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Mechafusion Interface",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion interface/mechafusion interface.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Mechafusion Interface 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion interface/mechafusion interface.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Mechafusion Interface 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion interface/mechafusion interface.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Jumpkit",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion jumpkit/mechafusion jumpkit.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Offworld Rig",
                rendering = 1,
                metadata = {
                    [1] = 'models/offworld rig/offworld rig.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Ooze Chamber",
                rendering = 1,
                metadata = {
                    [1] = 'models/ooze chamber/ooze chamber.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Ooze Chamber 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/ooze chamber/ooze chamber.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Ooze Chamber 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/ooze chamber/ooze chamber.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Prospecte",
                rendering = 1,
                metadata = {
                    [1] = 'models/prospect/prospecte.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Psytronic Bow",
                rendering = 1,
                metadata = {
                    [1] = 'models/psytronic bow/psytronic bow.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Psytronic Bow 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/psytronic bow/psytronic bow.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Psytronic Bow 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/psytronic bow/psytronic bow.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Ready Ruck",
                rendering = 1,
                metadata = {
                    [1] = 'models/ready ruck/ready ruck.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Ready Ruck Green",
                rendering = 1,
                metadata = {
                    [1] = 'models/ready ruck/ready ruck green.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Ready Ruck White",
                rendering = 1,
                metadata = {
                    [1] = 'models/ready ruck/ready ruck white.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Shattered Wings",
                rendering = 1,
                metadata = {
                    [1] = 'models/shattered wings/shattered wings.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Shots and shells",
                rendering = 1,
                metadata = {
                    [1] = 'models/shots and shells/shots and shells.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 101.3125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Slashed",
                rendering = 1,
                metadata = {
                    [1] = 'models/slashed/slashed.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 101.3125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Star Surge",
                rendering = 1,
                metadata = {
                    [1] = 'models/star surge/star surge.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Star Surge 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/star surge/star surge.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Tackle Box",
                rendering = 1,
                metadata = {
                    [1] = 'models/tackle box/tackle box.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Tahna",
                rendering = 1,
                metadata = {
                    [1] = 'models/tahna/tahna.mdl',
                    [3] = Vector(3.125, -1.875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Tackle Box Riptide",
                rendering = 1,
                metadata = {
                    [1] = 'models/tackle box riptide/tackle box riptide.mdl',
                    [3] = Vector(3.125, -1.875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Trendsetter",
                rendering = 1,
                metadata = {
                    [1] = 'models/trendsetter/trendsetter.mdl',
                    [3] = Vector(6.34375, -1.59375, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Vintage",
                rendering = 1,
                metadata = {
                    [1] = 'models/vintage/vintage.mdl',
                    [3] = Vector(6.34375, -1.59375, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },
        }
    }
)
