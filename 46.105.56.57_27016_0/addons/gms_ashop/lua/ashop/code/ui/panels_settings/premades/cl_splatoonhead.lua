-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_splatoonhead.lua
ashop.RegisterPremade("Splatoon Hats", {
        requireWorkshop = "889681148",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            }
        },
        items = {
            {
                rendering = 1,
                name = "Power mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/power_mask/power_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Samurai helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/samurai_helmet/samurai_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Octopus hairclip female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/octopus_hairclip_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip female alt",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_female_alt.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip male alt",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_male_alt.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bandanas female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/bandanas/bandanas_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bandanas male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/bandanas/bandanas_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Beanies",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/beanies/beanies.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bobble hats",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/bobble_hats/bobble_hats.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid nordic",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/squid_nordic/squid_nordic.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid nordic no goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/squid_nordic/squid_nordic_no_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Baseball caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/caps/baseball_caps/baseball_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "Basketball caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/caps/basketball_caps/basketball_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "Mesh caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/caps/mesh_caps/mesh_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "18k aviators",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/18k_aviators/18k_aviators.mdl',
                }
            },
            {
                rendering = 1,
                name = "Arrowbands",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/arrowbands/arrowbands.mdl',
                }
            },
            {
                rendering = 1,
                name = "Full moon glasses",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/full_moon_glasses/full_moon_glasses.mdl',
                }
            },
            {
                rendering = 1,
                name = "Octoglasses",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/octoglasses/octoglasses.mdl',
                }
            },
            {
                rendering = 1,
                name = "Retro specs",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/retro_specs/retro_specs.mdl',
                }
            },
            {
                rendering = 1,
                name = "Shades",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/shades/shades.mdl',
                }
            },
            {
                rendering = 1,
                name = "Pilot goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/pilot_goggles/pilot_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Snorkel mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/snorkel_mask/snorkel_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Splash goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/splash_goggles/splash_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Stealth goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/stealth_goggles/stealth_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Stealth goggles beta",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/stealth_goggles/stealth_goggles_beta.mdl',
                }
            },
            {
                rendering = 1,
                name = "Soccer headband female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/soccer_headband/soccer_headband_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Soccer headband male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/soccer_headband/soccer_headband_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Sweatbands",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/sweatbands/sweatbands.mdl',
                }
            },
            {
                rendering = 1,
                name = "Traditional headband female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/traditional_headband/traditional_headband_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Traditional headband male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/traditional_headband/traditional_headband_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Designer headphones",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headphones/designer_headphones/designer_headphones.mdl',
                }
            },
            {
                rendering = 1,
                name = "Noise cancelers",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headphones/noise_cancelers/noise_cancelers.mdl',
                }
            },
            {
                rendering = 1,
                name = "Studio headphones",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headphones/studio_headphones/studio_headphones.mdl',
                }
            },
            {
                rendering = 1,
                name = "Armor helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/armor_helmet/armor_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Hero headset",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/hero_headset/hero_headset.mdl',
                }
            },
            {
                rendering = 1,
                name = "Legendary cap female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/legendary_cap/legendary_cap_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Legendary cap male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/legendary_cap/legendary_cap_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Octoling goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/octoling_goggles/octoling_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Seaweed",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/octoling_goggles/seaweed.mdl',
                }
            },
            {
                rendering = 1,
                name = "Seaweed jiggle",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/octoling_goggles/seaweed_jiggle.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bamboo hat",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/bamboo_hat/bamboo_hat.mdl',
                }
            },
            {
                rendering = 1,
                name = "Blowfish bell hat",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/blowfish_bell_hat/blowfish_bell_hat.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bucket hats",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/bucket_hats/bucket_hats.mdl',
                }
            },
            {
                rendering = 1,
                name = "Straw boaters female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/straw_boater/straw_boaters_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Straw boaters male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/straw_boater/straw_boaters_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Treasure hunter",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/treasure_hunter/treasure_hunter.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bike helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/bike_helmet/bike_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Cycling caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/cycling_caps/cycling_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "Paintball mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/paintball_mask/paintball_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Skate helmets",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/skate_helmets/skate_helmets.mdl',
                }
            },
            {
                rendering = 1,
                name = "Tentacles helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/tentacles_helmet/tentacles_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Gas mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/gas_mask/gas_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Special forces beret",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/special_forces_beret/special_forces_beret.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid girl hat female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/squid_girl_hat/squid_girl_hat_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid girl hat male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/squid_girl_hat/squid_girl_hat_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Warrior headdress",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/warrior_headdress/warrior_headdress.mdl',
                }
            },
            {
                rendering = 1,
                name = "Sun visor",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/visors/sun_visor/sun_visor.mdl',
                }
            },
            {
                rendering = 1,
                name = "Visors",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/visors/visors/visors.mdl',
                }
            },
            
        }
    })
