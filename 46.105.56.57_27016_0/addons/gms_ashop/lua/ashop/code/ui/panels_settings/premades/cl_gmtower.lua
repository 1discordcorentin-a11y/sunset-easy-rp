-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels_settings/premades/cl_gmtower.lua
ashop.RegisterPremade("GM Tower Accessories", {
        requireWorkshop = "148215278",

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

            {
                "Wearables",
                {"ValveBiped.Bip01_Neck1"},
                "Neck"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Glasses"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Spine2"},
                "Back"
            }
        },

        items = {
        {
            name = "Billy Hatcher",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/billyhatcherhat/billyhatcherhat.mdl',
                [3] = Vector(2.0625, -0.90625, 0.71875),
                [4] = Angle(-0.25, -75.1875, -90.40625),
                [12] = 250,
                [13] = Vector(200, 131, 200)
            },
        },

        {
            name = "Black Mage Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/blackmage/blackmage_hat.mdl',
                [3] = Vector(-2.375, -3.0625, -0.0625),
                [4] = Angle(0.25, -62.6875, -90.40625),
                [7] = Vector(0.1875, 0.1875, 0.1875),
            },
        },

        {
            name = "Black Mage Cap",
            rendering = 3,
            metadata = {
                [1] = 'models/lordvipes/blackmage/blackmage_cape.mdl',
                [3] = Vector(-17.5, -20.96875, -0.0625),
                [4] = Angle(0.25, -42.0625, -89.84375),
                [7] = Vector(0.78125, 0.78125, 0.78125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Cubone Skull",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/cuboneskull/cuboneskull.mdl',
                [3] = Vector(-1.0625, -2.21875, -0.0625),
                [4] = Angle(-0.25, -75.1875, -90.40625),
            },
        },

        {
            name = "Daft Punk",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/daftpunk/thomas.mdl',
                [3] = Vector(3.375, -0.5625, -0.0625),
                [4] = Angle(-0.25, -75.1875, -90.40625),
            },
        },

        {
            name = "General Pepper Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/generalpepperhat/generalpepperhat.mdl',
                [3] = Vector(3.0625, 0.40625, 0.40625),
                [4] = Angle(-0.25, -75.1875, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Keaton Mask",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/keatonmask/keatonmask.mdl',
                [3] = Vector(2.71875, -0.21875, 0.40625),
                [4] = Angle(-0.25, -70.3125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Klonoa Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/klonoahat/klonoahat.mdl',
                [3] = Vector(2.0625, -0.90625, 0.0625),
                [4] = Angle(-0.25, -70.3125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Luigi Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/luigihat/luigihat.mdl',
                [3] = Vector(0.5625, 1.21875, 0.0625),
                [4] = Angle(-0.25, -109.9375, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
                [12] = 250,
                [13] = Vector(200, 90, 176)
            },
        },

        {
            name = "Majora Mask",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/majoramask/majoramask.mdl',
                [3] = Vector(-2.71875, -6.21875, 0.0625),
                [4] = Angle(-0.25, -74.65625, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
                [12] = 200,
                [13] = Vector(200, 105, 200)
            },
        },

        {
            name = "Makar Mask",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/makarmask/makarmask.mdl',
                [3] = Vector(-7.6875, -1.90625, 0.40625),
                [4] = Angle(-0.25, -89.84375, -90.40625),
                [7] = Vector(1.96875, 1.96875, 2.4375),
            },
        },

        {
            name = "Mario Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/mariohat/mariohat.mdl',
                [3] = Vector(1.90625, 0.71875, 0.0625),
                [4] = Angle(-0.25, -90.40625, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Peach Crown",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/peachcrown/peachcrown.mdl',
                [3] = Vector(5.03125, -1.21875, -0.0625),
                [4] = Angle(-0.25, -73.03125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Reds Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/redshat/redshat.mdl',
                [3] = Vector(2.875, 0.71875, -0.21875),
                [4] = Angle(-0.25, -73.03125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Serv Bot Head",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/servbothead/servbothead.mdl',
                [3] = Vector(2.875, 0.71875, -0.21875),
                [4] = Angle(-0.25, -73.03125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Toad Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/toadhat/toadhat.mdl',
                [3] = Vector(-0.0625, -0.21875, -0.21875),
                [4] = Angle(-0.25, -92.03125, -90.40625),
                [7] = Vector(0.4375, 0.4375, 0.4375),
                [12] = 500,
                [13] = Vector(200, 158, 200)
            },
        },

        {
            name = "Viewtiful Joe Helmet",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/viewtifuljoehelmet/viewtifuljoehelmet.mdl',
                [3] = Vector(2.21875, -0.21875, -0.21875),
                [4] = Angle(-0.25, -83.34375, -90.40625),
                [7] = Vector(0.65625, 0.65625, 0.65625),
                [12] = 300,
                [13] = Vector(200, 107, 41)
            },
        },

        {
            name = "Viewtiful Joe Helmet",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/viewtifuljoehelmet/viewtifuljoehelmet.mdl',
                [3] = Vector(2.21875, -0.21875, -0.21875),
                [4] = Angle(-0.25, -83.34375, -90.40625),
                [7] = Vector(0.65625, 0.65625, 0.65625),
                [12] = 300,
                [13] = Vector(200, 107, 41)
            },
        },

        {
            name = "3D Glasses",
            rendering = 4,
            metadata = {
                [1] = 'models/gmod_tower/3dglasses.mdl',
                [3] = Vector(3.0625, -1.71875, -0.21875),
                [4] = Angle(4.0625, -80.0625, -89.84375),
            },
        },

        {
            name = "Afro",
            rendering = 1,
            metadata = {
                [1] = 'models/gmod_tower/afro.mdl',
                [3] = Vector(5.375, 1.21875, -0.21875),
                [4] = Angle(0.25, -80.0625, -89.84375),
                [12] = 250,
                [13] = Vector(0, 31, 59)
            },
        },

        {
            name = "Aviators",
            rendering = 4,
            metadata = {
                [1] = 'models/gmod_tower/aviators.mdl',
                [3] = Vector(2.5625, -1.40625, 0.0625),
                [4] = Angle(0.25, -80.0625, -89.84375),
                [12] = 110,
                [13] = Vector(200, 119, 96)
            },
        },
    },

    {
        name = "Balloon Icorn",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/balloonicorn_nojiggle.mdl',
            [3] = Vector(17.15625, 2.375, 0.40625),
            [4] = Angle(89.84375, -79.53125, -0.25),
            [7] = Vector(0.78125, 0.78125, 0.78125),
        },
    },

    {
        name = "Baseball Cap",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/baseballcap.mdl',
            [3] = Vector(5.21875, 1.0625, -0.0625),
            [4] = Angle(0, -66.5, -89.84375),
            [7] = Vector(1.09375, 1.09375, 1),
        },
    },

    {
        name = "Batman Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/batmanmask.mdl',
            [3] = Vector(2.5625, -1.21875, -0.0625),
        },
    },

    {
        name = "Bomberman",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/bombermanhelmet.mdl',
            [3] = Vector(2.5625, -1.21875, -0.0625),
            [4] = Angle(0, -75.1875, -89.84375),
        },
    },

    {
        name = "Cat ears",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/catears.mdl',
            [3] = Vector(3.71875, -0.5625, -0.0625),
            [4] = Angle(0, -83.875, -89.84375),
        },
    },

    {
        name = "Drink Cap",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/drinkcap.mdl',
            [3] = Vector(3.71875, 0.0625, -0.0625),
            [4] = Angle(0, -77.375, -89.84375),
            [7] = Vector(1, 1.03125, 1),
        },
    },

    {
        name = "Fairy Wings",
        rendering = 5,
        metadata = {
            [1] = 'models/gmod_tower/fairywings.mdl',
            [3] = Vector(4.875, 3.875, -0.3125),
            [4] = Angle(90, 5.15625, -0.25),
        },
    },

    {
        name = "Fedora Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/fedorahat.mdl',
            [3] = Vector(6.03125, 1.0625, -0.0625),
            [4] = Angle(0.25, -69.75, -89.84375),
        },
    },

    {
        name = "Fedora Hat 2",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/fedorahat.mdl',
            [3] = Vector(6.03125, 1.0625, -0.0625),
            [4] = Angle(0.25, -69.75, -89.84375),
            [11] = 1,
        },
    },

    {
        name = "Fedora",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
        },
    },

    {
        name = "Fedora 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
            [11] = 1,
        },
    },

    {
        name = "Fedora 3",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
            [11] = 2,
        },
    },

    {
        name = "Fedora 4",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
            [11] = 3,
        },
    },

    {
        name = "Jason Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/halloween_jasonmask.mdl',
            [3] = Vector(-4.375, -1.21875, -0.40625),
            [4] = Angle(0.25, -69.75, -89.84375),
        },
    },

    {
        name = "Jason Mask",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/halloween_jasonmask.mdl',
            [3] = Vector(-4.375, -1.21875, -0.40625),
            [4] = Angle(0.25, -69.75, -89.84375),
        },
    },

    {
        name = "Pumpkin Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/halloween_pumpkinhat.mdl',
            [3] = Vector(-4.375, -1.40625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Head Crab",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/headcrabhat.mdl',
            [3] = Vector(7.875, 0.0625, -0.21875),
            [4] = Angle(-0.25, -67.03125, -89.84375),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Headphones",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/headphones.mdl',
            [3] = Vector(3.375, 0.0625, -0.21875),
            [4] = Angle(-0.25, -74.65625, -89.84375),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Jetpack",
        rendering = 5,
        metadata = {
            [1] = 'models/gmod_tower/jetpack.mdl',
            [3] = Vector(2.21875, 3.21875, -0.3125),
            [4] = Angle(0.25, 89.84375, 89.84375),
        },
    },

    {
        name = "KFC Bucket",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/kfcbucket.mdl',
            [3] = Vector(3.71875, 0.0625, -0.21875),
            [4] = Angle(-0.25, -58.90625, -89.84375),
            [7] = Vector(0.75, 0.75, 0.75),
        },
    },

    {
        name = "King Boos Crown",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/king_boos_crown.mdl',
            [3] = Vector(6.375, 0.40625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Kleiner Glasses",
        rendering = 4,
        metadata = {
            [1] = 'models/gmod_tower/klienerglasses.mdl',
            [3] = Vector(2.5625, -1.40625, 0.0625),
            [4] = Angle(0.25, -80.0625, -89.84375),
        },
    },

    {
        name = "Lego Head",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/legohead.mdl',
            [3] = Vector(2.875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -82.25, -89.84375),
        },
    },

    {
        name = "Link Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/linkhat.mdl',
            [3] = Vector(2.875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -90.40625, -89.84375),
        },
    },

    {
        name = "Metaknight Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/metaknight_mask.mdl',
            [3] = Vector(-0.90625, -5.375, 0.0625),
            [4] = Angle(-0.25, -81.15625, -89.84375),
            [7] = Vector(1.09375, 1.09375, 1.09375),
        },
    },

    {
        name = "Midna Hat",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/midnahat.mdl',
            [3] = Vector(4.0625, 0.71875, 0.0625),
            [4] = Angle(-0.25, -89.84375, -89.84375),
        },
    },

    {
        name = "No Face",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/noface.mdl',
            [3] = Vector(2.375, -5.03125, 0.0625),
            [4] = Angle(-0.25, -75.71875, -89.84375),
        },
    },

    {
        name = "Party Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/partyhat.mdl',
            [3] = Vector(6.21875, -0.21875, 0.40625),
            [4] = Angle(-0.25, -74.65625, -98),
        },
    },

    {
        name = "Pilgrim Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/pilgrimhat.mdl',
            [3] = Vector(4.5625, 0.21875, 0.0625),
            [4] = Angle(-0.25, -74.65625, -90.40625),
        },
    },

    {
        name = "Rubiks Cube",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/rubikscube.mdl',
            [3] = Vector(4.5625, 0.21875, 0.0625),
            [4] = Angle(-0.25, -74.65625, -90.40625),
            [7] = Vector(0.71875, 0.71875, 0.71875),
        },
    },

    {
        name = "Samus Helmet",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/samushelmet.mdl',
            [3] = Vector(2.875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -75, -89.84375),
        },
    },

    {
        name = "Santa Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/santahat.mdl',
            [3] = Vector(5.21875, 0.21875, 0.0625),
            [4] = Angle(-0.25, -75.1875, -74.65625),
        },
    },

    {
        name = "Seuss Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/seusshat.mdl',
            [3] = Vector(4.0625, -0.21875, 0.0625),
            [4] = Angle(-0.25, -74.65625, -79.53125),
            [7] = Vector(0.9375, 0.9375, 0.9375),
        },
    },

    {
        name = "Snowboard Goggles",
        rendering = 4,
        metadata = {
            [1] = 'models/gmod_tower/snowboardgoggles.mdl',
            [3] = Vector(2.71875, 1.21875, -0.21875),
            [4] = Angle(0.25, -80.0625, -89.84375),
            [7] = Vector(1.09375, 1.09375, 1.15625),
        },
    },

    {
        name = "Sombrero",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/sombrero.mdl',
            [3] = Vector(5.71875, 0.21875, -0.125),
            [4] = Angle(0, -75.1875, -90),
            [7] = Vector(0.75, 0.75, 0.8125),
        },
    },

    {
        name = "Star Glasses",
        rendering = 4,
        metadata = {
            [1] = 'models/gmod_tower/starglasses.mdl',
            [3] = Vector(2.875, -1.5625, -0.0625),
            [4] = Angle(0.25, -80.0625, -89.84375),
        },
    },

    {
        name = "Team Rocket",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/teamrockethat.mdl',
            [3] = Vector(3.875, 1.40625, -0.21875),
            [4] = Angle(-0.25, -74.09375, -89.84375),
            [7] = Vector(1, 1.0625, 1.02),
        },
    },

    {
        name = "Toeto Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/toetohat.mdl',
            [3] = Vector(4.875, 0.5625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Top Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/tophat.mdl',
            [3] = Vector(3.375, 0.0625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Toro Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/toromask.mdl',
            [3] = Vector(2.375, 1.21875, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Turkey",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/turkey.mdl',
            [3] = Vector(4.21875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Witch Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/witchhat.mdl',
            [3] = Vector(5.03125, -0.0625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Tail Bunny",
        rendering = 5,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/tail_bunny.mdl',
            [3] = Vector(-10.03125, -2.0625, -3.21875),
            [4] = Angle(0.25, 89.84375, 89.84375),
            [11] = 1,
        },
    },

    {
        name = "Mustache",
        rendering = 2,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/mustache.mdl',
            [3] = Vector(1.40625, -4.875, -0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
        },
    },

    {
        name = "Glasses 01",
        rendering = 4,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/glasses01.mdl',
            [3] = Vector(2.875, -1.5625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
        },
    },

    {
        name = "Glasses 02",
        rendering = 4,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/glasses03.mdl',
            [3] = Vector(2.375, -2.0625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
        },
    },

    {
        name = "Duck Tube",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/duck_tube.mdl',
            [3] = Vector(6.375, 0.40625, -0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Bunny ears",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/bunny_ears.mdl',
            [3] = Vector(3.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -90.40625, -89.84375),
        },
    },

    {
        name = "Cowboy Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/cowboyhat.mdl',
            [3] = Vector(7.1875, 1.71875, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(0.75, 0.75, 0.75),
        },
    },

    {
        name = "Deadmau 5",
        rendering = 2,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/deadmau5.mdl',
            [3] = Vector(3.21875, -1.40625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(0.75, 0.75, 0.75),
        },
    },

    {
        name = "Dev Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/devhat.mdl',
            [3] = Vector(5.375, -0.0625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Frog Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/frog_hat.mdl',
            [3] = Vector(6.375, 1.90625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Cat Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/cat_hat.mdl',
            [3] = Vector(6.375, 1.90625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Heartband",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/heartband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Heartband 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/heartband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [11] = 1
        },
    },

    {
        name = "Maid Headband",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/maid_headband.mdl',
            [3] = Vector(2.21875, -2.875, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(0.96875, 0.625, 1),
        },
    },

    {
        name = "Pumpkin",
        rendering = 2,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/pumpkin.mdl',
            [3] = Vector(0.0625, 0.0625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Starband",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/starband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(1, 1, 1),
        },
    },

    {
        name = "Starband 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/starband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(1, 1, 1),
            [11] = 1
        },
    },

    {
        name = "Straw Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/strawhat.mdl',
            [3] = Vector(4.6, -0.0625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Sun Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/sunhat.mdl',
            [3] = Vector(1.21875, 1.90625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Top Hat 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/tophat02.mdl',
            [3] = Vector(8.1875, 0.0625, -0.71875),
            [4] = Angle(0.25, -74.65625, -89.84375),
        },
    },

    {
        name = "ZHat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/zhat.mdl',
            [3] = Vector(3.0625, -0.0625, 0.0625),
            [4] = Angle(0.25, -74.65625, -89.84375),
            [11] = 0,
            [7] = Vector(0.84375, 0.84375, 0.84375),
        },
    },

    {
        name = "ZHat 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/zhat.mdl',
            [3] = Vector(3.0625, -0.0625, 0.0625),
            [4] = Angle(0.25, -74.65625, -89.84375),
            [11] = 1,
            [7] = Vector(0.84375, 0.84375, 0.84375),
        },
    },
})
