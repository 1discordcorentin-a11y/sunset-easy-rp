-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/weapons/tfa_wine/shared.lua
SWEP.Base = "tfa_nmrimelee_base"
SWEP.Category = "TFA Valentine"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.PrintName = "Wine"

SWEP.ViewModel			= "models/weapons/dorian_/me_wine/v_me_wine.mdl" --Viewmodel path
SWEP.ViewModelFOV = 50

SWEP.WorldModel			= "models/weapons/dorian_/me_wine/w_me_wine.mdl" --Viewmodel path
SWEP.HoldType = "melee2"
SWEP.DefaultHoldType = "melee2"
SWEP.Offset = { --Procedural world model animation, defaulted for CS:S purposes.
        Pos = {
        Up = -1,
        Right = 1,
        Forward = 3.5,
        },
        Ang = {
        Up = -1,
        Right = 5,
        Forward = 178
        },
		Scale = 1.0
}

SWEP.Primary.Sound = Sound("Weapon_KitKnife.SwingLight")
SWEP.Secondary.Sound = Sound("Weapon_KitKnife.SwingHeavy")

SWEP.MoveSpeed = 1.0
SWEP.IronSightsMoveSpeed  = SWEP.MoveSpeed

SWEP.InspectPos = Vector(9.649, -18.091, 0.6)
SWEP.InspectAng = Vector(26.03, 61.206, 28.141)

SWEP.Primary.Delay                    = 0.5
SWEP.Primary.MaxDistance            = 80
SWEP.Primary.Damage                    = 25
SWEP.Primary.BackDamage                = 50

SWEP.Secondary.Delay                = 1
SWEP.Secondary.MaxDistance            = 120
SWEP.Secondary.Damage                = 50
SWEP.Secondary.BackDamage            = 150
