-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_urafinisher.lua
ashop.RegisterPremade("Uranium Finishers", {
    requireWorkshop = "",

    objectTypes = {
        {
            "Finishers",
        }
    },

    items = {
        {
            metadata = {"menacing", "particles/menacing.pcf"},
            name = "Menacing",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_blue", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Blue",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_red", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Red",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_green", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Green",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_yellow", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Yellow",
            rendering = 1
        },

        {
            metadata = {"sleep", "particles/sleeping.pcf"},
            name = "Sleeping",
            rendering = 1
        },

        {
            metadata = {"kh_key_impact_stars", "particles/kingdomhearts.pcf", true, nil, nil, 15, 0.2, true},
            name = "Stars",
            rendering = 1
        },

        {
            metadata = {"umbra_succumb", "particles/umbra_fx.pcf", true, nil, nil, nil, nil, true},
            name = "Tentacules",
            rendering = 1
        },

        {
            metadata = {"_leech_kuva", "particles/underscore_fx.pcf", true, Vector(0, 0, 10), nil, nil, nil, true},
            name = "Pixel Blow",
            rendering = 1
        },

        {
            metadata = {"_ghost_fireblast", "particles/underscore_fx.pcf", true, Vector(0, 0, 10), nil, nil, nil, true},
            name = "Blue Smoke",
            rendering = 1
        },

        {
            metadata = {3},
            name = "Ignite",
            rendering = 1
        },

        {
            metadata = {4},
            name = "Electric Dissolve - Small",
            rendering = 1
        },

        {
            metadata = {5},
            name = "Electric Dissolve - Big",
            rendering = 1
        },

        {
            metadata = {6},
            name = "Electric Dissolve - Love",
            rendering = 1
        },

        {
            metadata = {7},
            name = "Hot dog",
            rendering = 1
        },

        {
            metadata = {8},
            name = "Big Head",
            rendering = 1
        },

        {
            metadata = {9},
            name = "Rock",
            rendering = 1
        },

        {
            metadata = {10},
            name = "Puppet",
            rendering = 1
        },

        {
            metadata = {11},
            name = "White Halo",
            rendering = 1
        },

        {
            metadata = {12},
            name = "Red Halo",
            rendering = 1
        },

        {
            metadata = {13},
            name = "Blue Halo",
            rendering = 1
        },

        {
            metadata = {14},
            name = "Yellow Halo",
            rendering = 1
        },

        {
            metadata = {15},
            name = "Green Halo",
            rendering = 1
        },

        {
            metadata = {16},
            name = "Purple Halo",
            rendering = 1
        },

        {
            metadata = {17},
            name = "Ghost",
            rendering = 1
        },

        {
            metadata = {18},
            name = "Glitch",
            rendering = 1
        },

        {
            metadata = {19},
            name = "Cubemap",
            rendering = 1
        },

        {
            metadata = {20},
            name = "Rip Bozo",
            rendering = 1
        },
    }
})
