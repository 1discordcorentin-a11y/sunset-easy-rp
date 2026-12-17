-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_tera_arcticpets.lua
// Pleae, don't make errors
DPets = DPets or {}
DPets.List = DPets.List or {}

ashop.RegisterPremade("Tera Arctic Pets", {
    requireWorkshop = "2658304756",

    objectTypes = {
        {
            "Pets",
        }
    },

    items = {
        {
            name = "Arctic Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/arcticfox.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Walrus",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/walrus.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Lynx",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/lynx.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Moose",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/moose.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Penguin",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/penguin.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        
        {
            name = "Polar Bear",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/polarbear.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Puffin",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/puffin.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Snow Leopard",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/snowleopard.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Snow Owl",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/snowowl.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },
    }
})
