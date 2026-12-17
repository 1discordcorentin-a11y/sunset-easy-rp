-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_simsbob.lua
ashop.RegisterPremade("Sims Bob", {
        requireWorkshop = "320256431",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },
        },

        items = {
            {
                name = "Sims Green",
                rendering = 1,
                metadata = {
                    [1] = 'models/griim/sims/plumbob.mdl',
                    [3] = Vector(18.15625, 4.375, -1.0625),
                    [4] = Angle(0.25, -74.65625, -89.84375),
                    [7] = Vector(0.46875, 0.46875, 0.46875),
                    [9] = Color(0, 255, 0),
                },
            },

            {
                name = "Sims Red",
                rendering = 1,
                metadata = {
                    [1] = 'models/griim/sims/plumbob.mdl',
                    [3] = Vector(18.15625, 4.375, -1.0625),
                    [4] = Angle(0.25, -74.65625, -89.84375),
                    [7] = Vector(0.46875, 0.46875, 0.46875),
                    [9] = Color(255, 35, 39),
                },
            },

            {
                name = "Sims Blue",
                rendering = 1,
                metadata = {
                    [1] = 'models/griim/sims/plumbob.mdl',
                    [3] = Vector(18.15625, 4.375, -1.0625),
                    [4] = Angle(0.25, -74.65625, -89.84375),
                    [7] = Vector(0.46875, 0.46875, 0.46875),
                    [9] = Color(41, 57, 198),
                },
            },
    }
})
