-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_externalweaponskin.lua
if !Flux then return end

ashop.RegisterPremade("External Weapon Skins", {
    requireWorkshop = "",

    objectTypes = {
        {
            "WeaponSkins",
            // {} metadatas,
        }
    },

    items = {
        {
            metadata = {"z_easyskins/camo/bloodshot"},
            name = "Red Camo",
            rendering = 1
        },

        {
            metadata = {"z_easyskins/camo/devgru"},
            name = "Camo",
            rendering = 1
        },

        {
            name = "Digital Camo",
            metadata = {"z_easyskins/camo/digital"},
            rendering = 1
        },

        {
            name = "Mango Camo",
            metadata = {"z_easyskins/camo/mango"},
            rendering = 1
        },
        {
            name = "Sahara Camo",
            metadata = { "z_easyskins/camo/sahara"},
            rendering = 1,
        },
        {
            name = "ATACS",
            metadata = { "z_easyskins/camo/atacs"},
            rendering = 1,
        },
        {
            name = "ACU",
            metadata = { "skins/acu"},
            rendering = 1,
        },
    
        {
            name = "CityWhite",
            metadata = { "skins/citywhite"},
            rendering = 1,
        },
    
        {
            name = "clearsky",
            metadata = { "skins/clearsky"},
            rendering = 1,
        },
    
        {
            name = "desert",
            metadata = { "skins/desert"},
            rendering = 1,
        },
    
        {
            name = "erdl",
            metadata = { "skins/erdl"},
            rendering = 1,
        },
    
        {
            name = "flek",
            metadata = { "skins/flek"},
            rendering = 1,
        },
    
        {
            name = "german",
            metadata = { "skins/german"},
            rendering = 1,
        },
    
        {
            name = "gorka",
            metadata = { "skins/gorka"},
            rendering = 1,
        },
    
        {
            name = "jungle",
            metadata = { "skins/jungle"},
            rendering = 1,
        },
    
        {
            name = "multicam",
            metadata = { "skins/multicam"},
            rendering = 1,
        },
    
        {
            name = "pinkddpat",
            metadata = { "skins/pinkddpat"},
            rendering = 1,
        },
    
        {
            name = "russia",
            metadata = { "skins/russia"},
            rendering = 1,
        },
    
        {
            name = "ruswood",
            metadata = { "skins/ruswood"},
            rendering = 1,
        },
    
        {
            name = "snake",
            metadata = { "skins/snake"},
            rendering = 1,
        },
    
        {
            name = "urban",
            metadata = { "skins/urban"},
            rendering = 1,
        },
    
        {
            name = "vega",
            metadata = { "skins/vega"},
            rendering = 1,
        },
    
        {
            name = "woodland",
            metadata = { "skins/woodland"},
            rendering = 1,
        },
    
    
        -- Patterns
        {
            name = "Bananes",
            metadata = { "skins/banana"},
            rendering = 1,
        },
        {
            name = "Zebra",
            metadata = { "z_easyskins/camo/craze"},
            rendering = 1,
        },

        {
            name = "Dollars",
            metadata = { "z_easyskins/camo/dollars"},
            rendering = 1,
        },
        {
            name = "Gold",
            metadata = { "z_easyskins/camo/gold"},
            rendering = 1,
        },
        {
            name = "Aqua",
            metadata = { "z_easyskins/camo/aqua"},
            rendering = 1,
        },
        {
            name = "Wired",
            metadata = { "z_easyskins/camo/wired"},
            rendering = 1,
        },
        {
            name = "Flora",
            metadata = { "z_easyskins/camo/flora"},
            rendering = 1,
        },
        {
            name = "Day Of The Dead",
            metadata = { "z_easyskins/camo/dayofdead"},
            rendering = 1,
        },
        {
            name = "Coyote",
            metadata = { "z_easyskins/camo/coyote"},
            rendering = 1,
        },
        {
            name = "Breach",
            metadata = { "z_easyskins/camo/breach"},
            rendering = 1,
        },
        {
            name = "Color Blitz",
            metadata = { "z_easyskins/camo/blitz"},
            rendering = 1,
        },
        {
            name = "Blackops",
            metadata = { "z_easyskins/camo/blackops"},
            rendering = 1,
        },

        
        -- Better patterns
        {
            name = "shit",
            metadata = { "skins/shit"},
            rendering = 1,
        },
        {
            name = "Kawai",
            metadata = { "z_easyskins/camo/kawai"},
            rendering = 1,
        },
        {
            name = "Rainbow Zebra",
            metadata = { "z_easyskins/camo/zebra"},
            rendering = 1,
        },
        {
            name = "Graffiti",
            metadata = { "z_easyskins/camo/graffiti"},
            rendering = 1,
        },
        {
            name = "Ronin",
            metadata = { "z_easyskins/camo/ronin"},
            rendering = 1,
        },
        {
            name = "Comic",
            metadata = { "z_easyskins/camo/comic"},
            rendering = 1,
        },
        {
            name = "Der Riese",
            metadata = { "z_easyskins/camo/der_riese"},
            rendering = 1,
        },

        {
            name = "gold",
            metadata = { "skins/gold"},
            rendering = 1,
        },
        
        
        -- Animated
        {
            name = "Blackhole",
            metadata = { "z_easyskins/camo/blackhole"},
            rendering = 1,
        },

        {
            name = "Blue Wave",
            metadata = { "z_easyskins/camo/blue_wave"},
            rendering = 1,
        },
        {
            name = "Burn",
            metadata = { "z_easyskins/camo/burn"},
            rendering = 1,
        },
        {
            name = "Void",
            metadata = { "z_easyskins/camo/dark_matter"},
            rendering = 1,
        },
        {
            name = "Void Wave",
            metadata = { "z_easyskins/camo/dark_pulse"},
            rendering = 1,
        },
        {
            name = "Dragon Scales",
            metadata = { "z_easyskins/camo/dragon"},
            rendering = 1,
        },
        {
            name = "Gold Matter",
            metadata = { "z_easyskins/camo/gold_matter"},
            rendering = 1,
        },
        {
            name = "Stars",
            metadata = { "z_easyskins/camo/stars"},
            rendering = 1,
        },
        {
            name = "Ripple",
            metadata = { "z_easyskins/camo/ripple"},
            rendering = 1,
        },
    }
})
