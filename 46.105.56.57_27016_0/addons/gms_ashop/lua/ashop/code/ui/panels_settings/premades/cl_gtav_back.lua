-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_gtav_back.lua
ashop.RegisterPremade("GTAV Backpack", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Spine2"},
            "Back"
        }
    },

    items = {
        {
            name = "Red Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_1.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [12] = 200,
                [13] = Vector(-200, -76, 97)
            },
        },

        {
            name = "Hiking Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_2.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),
                [12] = 250,
                [13] = Vector(-200, -96, 16)
            },
        },

        {
            name = "Black Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_1.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 1,
                [12] = 200,
                [13] = Vector(-200, -76, 97)
            },
        },

        {
            name = "Orange Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_1.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 2,
                [12] = 200,
                [13] = Vector(-200, -76, 97)
            },
        },

        {
            name = "Black Backpack 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_3.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 3,
                [12] = 200,
                [13] = Vector(-200, -96, 73)
            },
        },

        {
            name = "Grey Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_3.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 1,
                [12] = 200,
                [13] = Vector(-200, -96, 73)
            },
        },

        {
            name = "Green Hiking Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_2.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [11] = 1,
                [12] = 250,
                [13] = Vector(-200, -96, 16)
            },
        },

        {
            name = "Hiking Backpack 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_2.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [11] = 2,
                [12] = 250,
                [13] = Vector(-200, -96, 16)
            },
        },
    },
})
