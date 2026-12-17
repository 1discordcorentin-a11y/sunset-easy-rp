-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_gtav_glasses.lua
ashop.RegisterPremade("GTAV Glasses", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Head1"},
            "Glasses"
        }
    },

    items = {
        {
            name = "Glasses 7",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses01.mdl',
                [3] = Vector(2.5, 0.75, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 2,
            }
        },

        {
            name = "Glasses 6",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 4,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 5",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 3,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 4",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 2,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 3",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 1,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },
    },
})
