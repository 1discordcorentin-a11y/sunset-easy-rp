-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_ura_titleeffects.lua

ashop.RegisterPremade("Title Effects", {
        requireWorkshop = "",

        objectTypes = {
            {"TitleEffect"},
        },

        items = {
            // Effects
            {
                rendering = 1,
                name = "Shiny",
                metadata = {2},
            },

            {
                rendering = 1,
                name = "Waves",
                metadata = {3},
            },

            {
                rendering = 1,
                name = "Reverse",
                metadata = {4},
            },

            {
                rendering = 1,
                name = "Pixel Wave",
                metadata = {5},
            },

            {
                rendering = 1,
                name = "Hypnotic",
                metadata = {6},
            },

            {
                rendering = 1,
                name = "Hypnotic 2",
                metadata = {7},
            },
        }
    })
