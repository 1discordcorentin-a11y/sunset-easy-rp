-- oink.industries
-- lua source: addons/opti_sunseteasy_salaryranks/lua/jfsr/sh_config.lua
-- Enable/Disable the addon
JFSR.Config.EnableAddon = true

-- Ranks who can have a multiplicate salary
JFSR.Config.SalaryRanks = {
    ["superadmin"] = 2, -- ex: 4 x salary = x
    ["viplegendary"] = 4,
    ["vipdiamond"] = 2,
    ["vipor"] = 1.5
}

-- Notifications salary per rank
JFSR.Config.SalaryNotifyRanks = {
    ["superadmin"] = "Au vu de votre grade, votre salaire a été multiplié par 2",
    ["viplegendary"] = "Au vu de votre grade, votre salaire a été multiplié par 4",
	["vipdiamond"] = "Étant donné que vous êtes VIP, votre salaire a été multiplié par 2",
    ["vipor"] = "Étant donné que vous êtes VIP, votre salaire a été multiplié par 1.5"
}
