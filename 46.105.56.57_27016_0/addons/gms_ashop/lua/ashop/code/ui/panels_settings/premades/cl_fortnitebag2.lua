-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_fortnitebag2.lua
ashop.RegisterPremade("Fortnite Bag 2", {
        requireWorkshop = "2664401004",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Spine2"},
                ashop.L('ClothesDefaultBack')
            },
        },

        items = {
            {
                name = "Unicorn",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/summerunicorn.mdl',
                    [3] = Vector(-8.03125, -4.8125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Animal Jacket",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/animaljackets.mdl',
                    [3] = Vector(-8.03125, -4.8125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Animal Jacket",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/animalmale.mdl',
                    [3] = Vector(-8.03125, -4.8125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Arctic Sniper",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/arcticsniper.mdl',
                    [3] = Vector(0.90625, -2.28125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Battle Shroud",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/battleshroud.mdl',
                    [3] = Vector(-29.125, -3.125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Bear Halloween",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bearhalloween.mdl',
                    [3] = Vector(-0.0625, -3.125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Bear Independance",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bearindependence.mdl',
                    [3] = Vector(-0.0625, -3.125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Bear Panda",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bearpanda.mdl',
                    [3] = Vector(-7.3125, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Viking Wings",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/darkviking.mdl',
                    [3] = Vector(-15.5625, -6.46875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Wukong",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wukong.mdl',
                    [3] = Vector(-2.28125, -4.8125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Biker",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/biker.mdl',
                    [3] = Vector(-2.28125, -4.8125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Biker Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bikermale.mdl',
                    [3] = Vector(-5.375, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Birthday",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/birthday.mdl',
                    [3] = Vector(-5.375, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Black Shield",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/blackshield.mdl',
                    [3] = Vector(-5.375, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Black Widow",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/blackwidow.mdl',
                    [3] = Vector(-17.25, -5.5, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Black Widow Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/blackwidowmale.mdl',
                    [3] = Vector(-5.21875, -3, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Blue Badass",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bluebadass.mdl',
                    [3] = Vector(-1.1875, -3.28125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Blue Samurai",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bluesamurai.mdl',
                    [3] = Vector(-4.25, -6.46875, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Brite Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/britebag.mdl',
                    [3] = Vector(-7.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Buckles",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/buckles.mdl',
                    [3] = Vector(-7.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Burger",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/burger.mdl',
                    [3] = Vector(-7.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },
            
            {
                name = "Candy Girl",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/candygirl.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Car Bide",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/carbide.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Clown",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/clown.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Clown Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/clownmale.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Crested Cape",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/crestedcape.mdl',
                    [3] = Vector(-10.125, -0.1875, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Dark Bomber",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/darkbomber.mdl',
                    [3] = Vector(-3.5625, -2, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Dark Paint Baller",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/darkpaintballer.mdl',
                    [3] = Vector(-3.5625, -2, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Delos Muertos",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/delosmuertos.mdl',
                    [3] = Vector(-3.5625, -2, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Detective Dark Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/detectivedarkmale.mdl',
                    [3] = Vector(-3.5625, -3.28125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Detective Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/detectivemale.mdl',
                    [3] = Vector(-3.8125, -5.375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Diesel Punk",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/dieselpunk.mdl',
                    [3] = Vector(-3.8125, -5.375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Diesel Punk Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/dieselpunkmale.mdl',
                    [3] = Vector(-3.8125, -5.375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Egg Shell",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/eggshell.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Evil Cowboy",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/evilcowboy.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Exercise",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/exercise.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Exercise Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/exercisemale.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Fighter Pilot",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/fighterpilot.mdl',
                    [3] = Vector(-5.09375, -3.5625, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Garage Band",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/garageband.mdl',
                    [3] = Vector(-5.09375, -3.5625, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Garage Band Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/garagebandmale.mdl',
                    [3] = Vector(-3.96875, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ghost Portal",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ghostportal.mdl',
                    [3] = Vector(-6.46875, -3.40625, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ginger Bread",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/gingerbread.mdl',
                    [3] = Vector(-9.40625, -5.09375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ginger Man",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/gingerman.mdl',
                    [3] = Vector(-6.34375, -3, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Guanyu",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/guanyu.mdl',
                    [3] = Vector(-2, -2.84375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hacivat",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hacivat.mdl',
                    [3] = Vector(-13.34375, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hamster",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hamster.mdl',
                    [3] = Vector(-6.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hard Boiled",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hardboiled.mdl',
                    [3] = Vector(-6.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hatchback",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hatchback.mdl',
                    [3] = Vector(-6.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hazmat",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hazmat.mdl',
                    [3] = Vector(-10.8125, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Heist",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/heist.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Heist Briefcase",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/heistbriefcase.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hippie",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hippie.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hippie Guitar",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hippieguitar.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Horned Mask Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hornedmaskmale.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ice King",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/iceking.mdl',
                    [3] = Vector(-30.9375, -2.84375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Jailbirds",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/jailbirds.mdl',
                    [3] = Vector(-3.125, -2.84375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Jetpack",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/jetpack.mdl',
                    [3] = Vector(-10.96875, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Mad Commander",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/madcommander.mdl',
                    [3] = Vector(-5.09375, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Mad Commander Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/madcommandermale.mdl',
                    [3] = Vector(-8.3125, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Medic",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/medic.mdl',
                    [3] = Vector(-8.3125, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Medic Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/medicmale.mdl',
                    [3] = Vector(-5.375, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Merman",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/merman.mdl',
                    [3] = Vector(-10.53125, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Military Fashion",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/militaryfashion.mdl',
                    [3] = Vector(-5.375, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Military Modern",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/modernmilitary.mdl',
                    [3] = Vector(-5.375, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Moth",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/moth.mdl',
                    [3] = Vector(-27.4375, 0.34375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Nerd",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/nerd.mdl',
                    [3] = Vector(-2.28125, -2.28125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Nerd Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/nerdmale.mdl',
                    [3] = Vector(-2.28125, -2.28125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Nut Cracker",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/nutcracker.mdl',
                    [3] = Vector(-3.125, -3.8125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Octoberfest",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/octoberfest.mdl',
                    [3] = Vector(-3.125, -3.8125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Penguin",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/penguin.mdl',
                    [3] = Vector(-3.125, -3.8125, 0),
                    [4] = Angle(-180, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Pet",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/pet.mdl',
                    [3] = Vector(-7.46875, -6.46875, 0),
                    [4] = Angle(-180, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Pizza Pit",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/pizzapit.mdl',
                    [3] = Vector(-4.9375, -5.21875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Plague",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/plague.mdl',
                    [3] = Vector(-4.9375, -5.21875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Raven",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/raven.mdl',
                    [3] = Vector(-11.65625, 0.1875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Raven Quill",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ravenquill.mdl',
                    [3] = Vector(-11.09375, -2.28125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Red Shield",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/redshield.mdl',
                    [3] = Vector(-7.1875, -3, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Samurai Blue",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/samuraiblue.mdl',
                    [3] = Vector(-0.46875, -10.53125, 4.375),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Samurai Blue",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/samuraiblue.mdl',
                    [3] = Vector(-0.46875, -10.53125, 4.375),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Samurai Ultra",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/samuraiultra.mdl',
                    [3] = Vector(-13.1875, -6.34375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Scare Crow",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/scarecrow.mdl',
                    [3] = Vector(0.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Scuba",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/scuba.mdl',
                    [3] = Vector(-6.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Scuba Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/scubamale.mdl',
                    [3] = Vector(-6.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Shark",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/shark.mdl',
                    [3] = Vector(-6.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Sniper Hood",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/sniperhood.mdl',
                    [3] = Vector(-10.96875, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Snowboard",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/snowboard.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Snowman",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/snowman.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Speedy",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/speedy.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Standard Issue",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/standardissue.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Street Tracer",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/streetracer.mdl',
                    [3] = Vector(-8.03125, -2.71875, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Street Tracer Cobra",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/streetracercobra.mdl',
                    [3] = Vector(-9.96875, -1.4375, 2.15625),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Summer Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/summermale.mdl',
                    [3] = Vector(-4.53125, -2.28125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Sushi Chef",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/sushichef.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Sushi Chef Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/sushichefmale.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Tactical Badass",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/tacticalbadass.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Tactical Santa",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/tacticalsanta.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ultra Rare",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ultrarare.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ultra Rare Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ultrararemale.mdl',
                    [3] = Vector(-10.96875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Vampire",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/vampire.mdl',
                    [3] = Vector(-20.875, -9.28125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Venturion Cape",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/venturioncape.mdl',
                    [3] = Vector(-37.9375, -6.625, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Waveform",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/waveform.mdl',
                    [3] = Vector(-12.5, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Viking",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/viking.mdl',
                    [3] = Vector(-5.65625, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Wegame",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wegame.mdl',
                    [3] = Vector(-5.65625, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Winter Ghoul",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/winterghoul.mdl',
                    [3] = Vector(-0.46875, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Winter Holiday",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/winterholiday.mdl',
                    [3] = Vector(-6.46875, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Witch",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/witch.mdl',
                    [3] = Vector(-3.96875, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Wizard",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wizard.mdl',
                    [3] = Vector(-13.0625, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Wolf",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wolf.mdl',
                    [3] = Vector(-13.0625, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "WW2 Pilot",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ww2pilot.mdl',
                    [3] = Vector(-3.8125, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Yellow Zip",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/yellowzip.mdl',
                    [3] = Vector(-3.8125, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Yeti",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/yeti.mdl',
                    [3] = Vector(-3.8125, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },
        }
        
    }
)
