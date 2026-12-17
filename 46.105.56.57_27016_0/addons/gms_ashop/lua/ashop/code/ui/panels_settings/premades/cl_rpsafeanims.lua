-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_rpsafeanims.lua
ashop.RegisterPremade("wOs RP-Safe Anims", {
    requireWorkshop = "3060662332",

    objectTypes = {
        {
            "Taunts",
        }
    },

    items = {
        {
            metadata={ true, 'timeout', true, nil,nil, 0.65},
            name='Timeout',
            rendering=1,
        },
        {
            metadata={ true, 'laugh', true, nil,nil, 0.65},
            name='Laugh',
            rendering=1,
        },
        {
            metadata={ true, 'regal_wave', true, nil,nil, 0.65},
            name='Shy Hello',
            rendering=1,
        },
        {
            metadata={ true, 'yayexcited', true,nil, 0.65},
            name='Excited',
            rendering=1,
        },
        {
            metadata={ true, 'disagree', true,nil, 0.65},
            name='No',
            rendering=1,
        },
        {
            metadata={ true, 'facepalm', true,nil, 0.65},
            name='Facepalm',
            rendering=1,
        },
        {
            metadata={ true, 'happy_wave', true,nil, 0.65},
            name='Happy Wave',
            rendering=1,
        },
        {
            metadata={ true, 'golfclap', true,nil, 0.65},
            name='Clap',
            rendering=1,
        },
        {
            metadata={ true, 'holdonaminute', true,nil, 0.65},
            name='Hold on a minute',
            rendering=1,
        },
        {
            metadata={ true, 'burpee', true,nil, 0.65},
            name='Burpies',
            rendering=1,
        },
        {
            metadata={ true, 'salute', true,nil, 0.65},
            name='Salute',
            rendering=1,
        },
        {
            metadata={ true, 'jumpingjack', true,nil, 0.65},
            name='Jumping Jack',
            rendering=1,
        },
        {
            metadata={ true, 'wos_jedi_grossbow', true,nil, 0.65},
            name='Respect Salute',
            rendering=1,
        },
        {
            metadata={ true, 'shadowboxer', true,nil, 0.65},
            name='Shadow Boxer',
            rendering=1,
        },
        {
            metadata={ true, 'wos_l4d_incap_onehand', true,nil, 0.65},
            name='Damaged',
            rendering=1,
        },
    }
})
