-- oink.industries
-- lua source: addons/opti_gms_maire/lua/slawer_mayor/configuration.lua
local cfg = {}

-- Your mayor job can't access to the computer?
-- That means that you didn't put "mayor = true," in your DarkRP job creation code

-- Language of the addon (you can look at slawer_mayor/languages/ to know which are available)
cfg.Language = "fr"

-- Disabled modules (true = disabled)
cfg.DisabledModules = {
	["funds"] = false, -- will disable safe spawning
	["laws"] = false,
	["licenses"] = false,
	["news"] = false, -- needs wanted part to be working properly
	["policemen"] = false,
	["taxs"] = false,
	["wanted"] = false, -- will disable wanted screen spawning (even if news is enabled)
	["warrants"] = false,
}

-- Does everything reset when there is no mayor? (funds, upgrades, taxes)
cfg.AllResetWhenNoMayor = true

-- City funds when the server starts
cfg.DefaultFunds = 5000

-- Max city funds when the server starts
cfg.DefaultMaxFunds = 25000

-- Is the mayor able to withdraw from the safe?
cfg.CanMayorWithdrawFromSafe = true

-- MIN/MAX Values that a mayor can give as a bonus
cfg.MinMaxBonus = {100, 100000}

-- Max tax that a mayor can set (never set it greater than 100!)
cfg.MaxTax = 50

-- delay between each bonus (seconds)
cfg.BonusDelay = 10

-- Delay between each firing (seconds)
cfg.KickDelay = 10

-- Laws scrolling delay (seconds)
cfg.LawsScrollingDelay = 2

-- Time to lockpick a safe (seconds)
cfg.LockpickTime = 30

-- Lockpicked safe alarm duration (seconds)
cfg.AlarmDuration = 20

-- Size of the safe (1 = default)
cfg.SafeSize = 1

-- Jobs that cannot have salary taxes
cfg.TaxesBlacklist = {
	["Gangster"] = true
}

-- Can mayor fire a policeman?
cfg.MayorCanKickCP = false

-- How many policemen are necessary to lockpick the safe? (civil protection teams)
cfg.MinCopsToLockpick = 0

-- What's the icon in the computer homescreen? (400x400 is the used size, you can leave it as it is)
cfg.IconDir = "materials/slawer/mayor/fbi.png"

-- Can the a job lockpick a safe? (leave empty if everyone can)
-- if you want to put a job its like this:
-- cfg.LockpickWhitelist = {
-- 		["JOB NAME"] = true
-- }
cfg.LockpickWhitelist = {}

-- Upgrades that can be bought with the funds of the city
cfg.Upgrades = {}

cfg.Upgrades[1] = {
	Name = "Police : Salaire",
	Description = "Augmente les salaires des policiers afin qu'ils puissent mieux faire leur travail",
	DefaultLevel = 0,
	Condition = function(p) return p:isCP() end,
	Levels = {
		[0] = {},
		[1] = {
			Price = 500,
			SalaryBonus = 100
		},
		[2] = {
			Price = 1000,
			SalaryBonus = 200
		},
	}
}

cfg.Upgrades[2] = {
	Name = "Stockage des fonds de la ville",
	Description = "Augmente la capacité de stockage des fonds de la ville",
	DefaultLevel = 0,
	Levels = {
		[0] = {},
		[1] = {
			Price = 25000,
			MaxFunds = 50000
		},
		[2] = {
			Price = 50000,
			MaxFunds = 100000
		},
		[3] = {
			Price = 100000,
			MaxFunds = 150000
		},
		[4] = {
			Price = 150000,
			MaxFunds = 200000
		},
		[5] = {
			Price = 200000,
			MaxFunds = 300000
		},
	},
	OnUpgrade = function(intID, intLevel)
		Slawer.Mayor:SetMaxFunds(Slawer.Mayor.CFG.Upgrades[intID].Levels[intLevel].MaxFunds)
	end,
}

-- don't touch at it
cfg.Pass = "76561197987428987"

Slawer.Mayor.CFG = cfg
