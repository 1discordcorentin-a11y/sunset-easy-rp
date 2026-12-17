-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_gtav_neck.lua
ashop.RegisterPremade("GTAV Neck", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Neck1"},
            "Neck"
        }
    },

    items = {
        {
            name = "White Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Black Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [9] = Color(40, 40, 40),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Blue Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [9] = Color(40, 162, 232),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Red Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [9] = Color(163, 83, 115),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Green Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [10] = false,
                [9] = Color(86, 162, 84),
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },
    },
})
