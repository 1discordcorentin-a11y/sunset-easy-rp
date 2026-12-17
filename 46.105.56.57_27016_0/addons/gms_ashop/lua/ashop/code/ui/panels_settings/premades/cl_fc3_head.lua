-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_fc3_head.lua
ashop.RegisterPremade("Far Cry 3 Head", {
        requireWorkshop = "734200566",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },
        },

        items = {
        {
            name = "Diver",
            rendering = 2,
            metadata = {
                [1] = 'models/fo3_diver.mdl',
                [3] = Vector(-23.625, -0.5625, 2.21875),
                [4] = Angle(180, -90, -82),
            },
        },
        {
            name = "General Cap",
            rendering = 1,
            metadata = {
                [1] = 'models/fo3_general_cap.mdl',
                [3] = Vector(0.40625, 0.5625, -4.375),
                [4] = Angle(-0.25, -74.09375, -90.40625),
                [7] = Vector(1, 1.03125, 1),
            },
        },
        {
            name = "Aviator Helmet",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/aviator_helmet.mdl',
                [3] = Vector(3.21875, -0.90625, 0.0625),
                [4] = Angle(-0.25, -65.40625, -90.40625),
            },
        },
        {
            name = "Confederate Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/confederate_hat.mdl',
                [3] = Vector(4.0625, -1.21875, 1.71875),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "Enclave Officer Cap",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/enclave_officer_cap.mdl',
                [3] = Vector(8.1875, -8.03125, 5.21875),
                [4] = Angle(-0.25, -79, -90.40625),
                [7] = Vector(1, 1.09375, 1),
            },
        },

        {
            name = "Motorcycle Goggles",
            rendering = 2,
            metadata = {
                [1] = 'models/fallout 3/motorcycle_goggles.mdl',
                [3] = Vector(3.375, -4.5625, 0.90625),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "MotorCycle Helmet",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/motorcycle_helmet.mdl',
                [3] = Vector(2.875, -2.71875, 2.0625),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "Red Polish Beret",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/polish_beret.mdl',
                [3] = Vector(5.53125, -0.90625, 1.21875),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "Black Polish Beret",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/polish_beret.mdl',
                [3] = Vector(5.53125, -0.90625, 1.21875),
                [4] = Angle(-0.25, -79, -90.40625),
                [11] = 1,
            },
        },

        {
            name = "Green Polish Beret",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/polish_beret.mdl',
                [3] = Vector(5.53125, -0.90625, 1.21875),
                [4] = Angle(-0.25, -79, -90.40625),
                [11] = 2,
            },
        },
    }
})
