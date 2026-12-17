-- oink.industries
-- lua source: addons/opti_sunset_medicmod/lua/sunset_medicmod/sh_config.lua
SMedicMod = SMedicMod or {}
SMedicMod.Config = SMedicMod.Config or {}

DMG_MEDICMOD = 8589934592

-- Price to fully heal a player
SMedicMod.Config.PriceFullHeal = 5000

-- Max distance from the NPC to be heal
SMedicMod.Config.NPCDistanceHeal = 150 ^ 2

-- Position to TP the player when he is healed
SMedicMod.Config.VecHealPos = Vector(-436.733124, -2068.889893, -447.968750)

-- Time to heal a player
SMedicMod.Config.TimeToHeal = 8

-- Admin ranks who can revive his self
SMedicMod.Config.AdminRanks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
	["modo"] = true,
}

-- Config for the medic job
SMedicMod.Config.MedicTeams = {
    ["Medecin"] = true,
}

-- Amount of money for a EMS to win
SMedicMod.Config.MoneyToWin = 7500

-- Time before the system choose for you
SMedicMod.Config.WaitTime = 15

-- Time to wait before reanimate a player from a bed
SMedicMod.Config.TimeToReanimate = 10

-- Time to wait before the player can respawn / Without EMS
SMedicMod.Config.DeathTime = 20

-- Time to wait before can respawn at the hospital
SMedicMod.Config.TimeToRespawnAtHospital = 150

-- Time to wait before the player can respawn / With EMS
SMedicMod.Config.DeathTimeWithEMS = 70

-- Command to revive his self (for admin)
SMedicMod.Config.CommandRevive = "!reviveme"

-- Damage per seconds during the poisoned
SMedicMod.Config.DamagePerSecsDuringPoisoned = 0.25

-- Vehicles who can have a ragdoll in it
SMedicMod.Config.VehiclesConfig = {

    ["perryn_2015_mercedes_nhs_ambulance"] = {
        vecPos = Vector(19, -94, 50),
        angPos = Angle(0, 180, 0),
        vecButtonPos = Vector(-41.5,-159, 65.5),
        angButtonPos = Angle(0,0,90),
        vecExitPos = Vector(0,-250,50)
    }

}

-- Enable/Disable the devmod
SMedicMod.Config.DevMode = true

-- Bones of a body // Don't touch that !!
SMedicMod.Config.Bones = {

    [1] = {
		sBone = "ValveBiped.Bip01_R_Foot",
		angPos = Angle(0, 0, 0)
	},
	[2] = {
		sBone = "ValveBiped.Bip01_L_Foot",
		angPos = Angle(-0, 0, 0)
	},
	[3] = {
		sBone = "ValveBiped.Bip01_R_ForeArm",
		angPos = Angle(-20, 0, 0)
	},
	[4] = {
		sBone = "ValveBiped.Bip01_L_ForeArm",
		angPos = Angle(20, 0, 0)
	},
	[5] = {
		sBone = "ValveBiped.Bip01_L_UpperArm",
		angPos = Angle(20,-0, 0)
	},
	[6] = {
		sBone = "ValveBiped.Bip01_R_UpperArm",
		angPos = Angle(-20, -0, 0)
	},
	[7] = {
		sBone = "ValveBiped.Bip01_Head1",
		angPos = Angle(20, 0, 45)
	}

}
