-- oink.industries
-- lua source: lua/autorun/testshelbylmao.lua
AddCSLuaFile()

local VehicleName = "shelby lmao"

local EMV = {}

EMV.Siren = "rh_patlite_sap500e"
EMV.Skin = 0
EMV.Color = Color(255,255,255)

EMV.BodyGroups = {
	{ 0, 0 }, -- car
	{ 1, 0 }, -- clamped1
	{ 2, 0 }, -- clamped2
	{ 3, 0 }, -- clamped3
	{ 4, 0 }, -- clamped4
	{ 5, 0 }, -- clamped5
	{ 6, 0 }, -- clamped6
	{ 7, 0 }, -- clamped7
	{ 8, 0 }, -- clamped8
}

EMV.Auto = {
	{
		ID = "Federal Signal Vision HD",
		Scale = 1.055,
		Pos = Vector( 0, -14.3, 64.1 ),
		Ang = Angle( 0, 180, 0 ),
		Color1 = "RED",
		Color2 = "BLUE",
	},

}

EMV.Sequences = {
	Sequences = {
		{ Name = "CODE 1", Stage = "M1", Components = {}, Disconnect = {} },
		{ Name = "CODE 2", Stage = "M2", Components = {}, Disconnect = {} },
		{ Name = "CODE 3", Stage = "M3", Components = {}, Disconnect = {} }
	},
	Traffic = {
		{ Name = "LEFT", Stage = "L", Components = {}, Disconnect = {} },
		{ Name = "DIVERGE", Stage = "D", Components = {}, Disconnect = {} },
		{ Name = "RIGHT", Stage = "R", Components = {}, Disconnect = {} }
	}
}

local V = {
	Name = VehicleName,
	Class = "prop_vehicle_jeep",
	Category = "SGM Cars (Photon Support)",
	Author = "SGM ツ",
	Model = "models/sentry/gt350r.mdl",
	KeyValues = { vehiclescript = "scripts/vehicles/sentry/gt350r.txt" },
	IsEMV = true,
	EMV = EMV,
	HasPhoton = true,
	Photon = "PHOTON_INHERIT"
}
list.Set( "Vehicles", "gt350r_19785510", V )

if EMVU then EMVU:OverwriteIndex( VehicleName, EMV ) end

