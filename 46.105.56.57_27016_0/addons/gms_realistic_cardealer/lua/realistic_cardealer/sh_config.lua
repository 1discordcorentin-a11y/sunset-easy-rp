-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/sh_config.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

RCD = RCD or {}

--[[ If you use mysql you have to activate this and configure the mysql information and restart your server !! ]]
RCD.Mysql = false

--[[ Which rank can have access to the admin configuration ]]
RCD.AdminRank = {
    ["superadmin"] = true,
    ["founder"] = false,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

RCD.StealJobs = {
    ["Voleur"] = true
}

--[[ SUNSET 02/10/2026 : rangement au garage et remorquage des vehicules en panne
     (server/sv_sunset_remorquage.lua) ]]
RCD.SunsetGarage = {
    -- Distance max (unites) entre le vehicule et le PNJ du garage pour le ranger, meme s'il est
    -- en panne : plus loin, il faut le ramener, le faire reparer (mecanicien, kit de reparation)
    -- ou attendre le remorquage. "distToReturn" du menu admin s'applique aussi s'il est plus petit.
    DistanceRangement = 1500,
    -- Vehicule en panne (0 %, il ne demarre plus) et pas repare : il disparait (remorque) au bout
    -- de ce delai, en secondes, et peut alors ressortir au concessionnaire.
    DelaiAvecMecano = 30 * 60,      -- au moins un mecanicien en service
    DelaiSansMecano = 10 * 60,      -- aucun mecanicien en service
    -- Metiers comptes comme mecaniciens (nom exact du metier DarkRP)
    MetiersMecano = {
        ["Mecanicien"] = true,
    },
}

--[[ Sound for each models ]]
RCD.AccidentModule = {
    ["modelSound"] = { 
        ["models/player/zelpa/male_01_extended.mdl"] = "male",
        ["models/player/zelpa/male_02_extended.mdl"] = "male",
        ["models/player/zelpa/female_01_extended.mdl"] = "female",
        ["models/player/zelpa/female_07_extended.mdl"] = "female",
    },
}

--[[ All colors used on the addon ]]
RCD.Colors = {
    ["black"] = Color(0, 0, 0),
    ["blackpurple"] = Color(23, 20, 35, 245),
    ["black18200"] = Color(18, 30, 42, 200),
    ["black18220"] = Color(18, 30, 42, 220),
    ["grey"] = Color(150, 150, 150),
    ["grey30"] = Color(150, 150, 150, 30),
    ["grey69"] = Color(69, 67, 79, 255),
    ["grey84"] = Color(84, 84, 88, 140),
    ["green97"] = Color(97, 181, 111),
    ["grey10010"] = Color(100, 100, 100, 10),
    ["grey10020"] = Color(100, 100, 100, 20),
    ["grey10050"] = Color(100, 100, 100, 50),
    ["grey134"] = Color(134, 119, 221, 20),
    ["grey187"] = Color(187, 178, -8, 108),
    ["notifycolor"] = Color(54, 140, 220),
    ["purple"] = Color(81, 56, 237),
    ["purple51"] = Color(84, 85, 165, 51),
    ["purple55"] = Color(55, 39, 134),
    ["purple84"] = Color(84, 86, 165),
    ["purple99"] = Color(99, 79, 210),
    ["purple120"] = Color(81, 56, 237, 100),
    ["red"] = Color(255, 0, 0, 255),
    ["red202"] = Color(202, 77, 68),
    ["speedoRed"] = Color(237, 56, 56),
    ["white"] = Color(248, 247, 252),
    ["white0"] = Color(255, 255, 255, 0),
    ["white2"] = Color(248, 247, 252, 2),
    ["white5"] = Color(248, 247, 252, 5),
    ["white20"] = Color(248, 247, 252, 10),
    ["white30"] = Color(248, 247, 252, 5),
    ["white80"] = Color(248, 247, 252, 80),
    ["white80248"] = Color(248, 247, 252, 80),
    ["white100"] = Color(248, 247, 252, 100),
    ["white120"] = Color(248, 247, 252, 120),
    ["white200"] = Color(248, 247, 252, 200),
    ["white200255"] = Color(200, 200, 200),
    ["white220"] = Color(255, 255, 255, 220),
    ["white250250"] = Color(250, 250, 250),
    ["white255200"] = Color(255, 255, 255, 200),
    ["white255"] = Color(255, 255, 255, 255),
    ["yellow"] = Color(183, 158, 55, 255),
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

RCD.UnitConvertion = {
    ["mph"] = 0.0568182, -- [[ Unit convertion to the mph ]]
    ["kmh"] = 0.09144, -- [[ Unit convertion to the kmh ]]
}

--[[ You can add more currency here ]]
RCD.Currencies = {
    ["$"] = function(money)
        return "$"..money
    end,
    ["€"] = function(money)
        return money.."€"
    end
}

--[[
    [vehicleId] = function(ply, vehcTable, vehicleId) -- If you put a star for the vehicleId all vehicle will be impacted 
        return false
    end
]]

RCD.CustomCheck = {
    -- ["*"] = function(ply, vehcTable, vehicleId) 
    --     vehicleId = tonumber(vehicleId)

    --     if MRS && isfunction(MRS.GetNWdata) then
    --         local group = MRS.GetNWdata(ply, "Group")
    --         local rank = MRS.GetNWdata(ply, "Rank")
    
    --         if not MRS.Ranks or not MRS.Ranks[group] or not MRS.Ranks[group].ranks then return end
    
    --         local rank_tbl = MRS.Ranks[group].ranks[rank]
    --         local name = rank_tbl["name"]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

    --         local rankAccepted = {
    --             ["Officier"] = true,
    --             ["Recruit"] = false,
    --         }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
    
    --         return rankAccepted[name]
    --     end
    -- end,
    -- [1] = function(ply, vehcTable, vehicleId)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

    -- end,
}

