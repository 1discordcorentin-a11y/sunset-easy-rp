-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_tf2anims.lua
ashop.RegisterPremade("wOs TF2 Taunts", {
    requireWorkshop = "3060662332",

    objectTypes = {
        {
            "Taunts",
        }
    },

    items = {
        {
            metadata={ true, 'wos_tf2_demo_taunt_conga', true, 'https://akulla.dev/ashop/conga.mp3', 0.65},
            name='Conga',
            rendering=1,
        },
        {
            metadata={ true, 'wos_tf2_demo_taunt_mannrobics_start2',true, 'https://akulla.dev/ashop/mannrobics.mp3', 0.65},
            name='Mannrobics',
            rendering=1,
        },
        {
            metadata={ true, 'wos_tf2_demo_taunt_russian',true, 'https://akulla.dev/ashop/rasputin.mp3', 0.65},
            name='Russian',
            rendering=1,
        },
    }
})
