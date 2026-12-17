-- oink.industries
-- lua source: addons/gms_police/lua/realistic_police/sh_rpt_config.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.PlateConfig = Realistic_Police.PlateConfig or {}
Realistic_Police.Application = Realistic_Police.Application or {}
Realistic_Police.PlateVehicle = Realistic_Police.PlateVehicle or {}
Realistic_Police.FiningPolice = Realistic_Police.FiningPolice or {}
Realistic_Police.Trunk = Realistic_Police.Trunk or {}
Realistic_Police.TrunkPosition = Realistic_Police.TrunkPosition or {}
 
-----------------------------------------------------------------------------
---------------------------- Main Configuration------------------------------
-----------------------------------------------------------------------------

Realistic_Police.Lang = "fr" -- You can choose fr , en , tr , cn 

Realistic_Police.DefaultJob = true -- Default Job Activate/Desactivate (Camera Repairer )

Realistic_Police.TrunkSystem = true -- Do you want to use the trunk system ? 

Realistic_Police.KeyOpenTablet = KEY_I -- Key for open the tablet into a vehicle  

Realistic_Police.WantedMessage = "Rechercher par l'ordinateur de police" -- Message when you wanted someone with the computer 

Realistic_Police.StungunAmmo = 40 -- Stungun ammo

Realistic_Police.DisableWantedButton = false -- Do you want to disable wanted button

Realistic_Police.CanConfiscateWeapon = true -- If the functionality for confiscate is activate or desactivate

Realistic_Police.UseDefaultArrest = false -- use the default DarkRP arrest system 

Realistic_Police.UseDarkRPNotify = false -- if you want to use the darkrp notification

-- SUNSET PERF 24/09/2026 : 0.5 -> 2 ; chaque rafraichissement d'ecran de camera re-rend toute la scene (render.RenderView), 4x moins de saccades
Realistic_Police.CameraUpdateRate = 2 -- Update rate to optimise camera

Realistic_Police.SetModelWhenJail = false -- Set the model when the player is in jail

-- Set the model when the player is in jail
Realistic_Police.ModelWhenJail = { 
    "models/smalls_civilians/pack2/male/hoodie_jeans/male_01_hoodiejeans_pm.mdl",
}

Realistic_Police.AdminRank = { -- Rank Admin 
    ["superadmin"] = true,
    ["owner"] = true, 
}

Realistic_Police.OpenComputer = { -- Which job can open the computer 
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true, 
}

-- Enable/Disable the tazer whitelist
Realistic_Police.TazerWhitelist = true -- Enable/Disable the tazer whitelist

-- Whitelist weapons for the tazer
Realistic_Police.TazerWhitelistWeapons = {
    ["tfa_acr"] = true,
    ["tfa_ak47"] = true,
    ["tfa_auga3"] = true,
    ["tfa_famas"] = true,
    ["tfa_g36"] = true,
    ["tfa_g3a3"] = true,
    ["tfa_l85"] = true,
    ["tfa_m416"] = true,
    ["tfa_m16a4_acog"] = true,
    ["tfa_m4a1"] = true,
    ["tfa_scar"] = true,
    ["tfa_tar21"] = true,
    ["tfa_minigun"] = true,
    ["tfa_m249lmg"] = true,
    ["tfa_pkm"] = true,
    ["tfa_colt1911"] = true,
    ["tfa_deagle"] = true,
    ["tfa_glock"] = true,
    ["tfa_hk45"] = true,
    ["tfa_m29satan"] = true,
    ["tfa_m92beretta"] = true,
    ["tfa_luger"] = true,
    ["tfa_usp"] = true,
    ["tfa_ithacam37"] = true,
    ["tfa_mossberg590"] = true,
    ["tfa_spas12"] = true,
    ["tfa_1887winchester"] = true,
    ["tfa_honeybadger"] = true,
    ["tfa_vector"] = true,
    ["tfa_mp40"] = true,
    ["tfa_mp5sd"] = true,
    ["tfa_mp9"] = true,
    ["tfa_smgp90"] = true,
    ["tfa_thompson"] = true,
    ["tfa_ump45"] = true,
    ["tfa_uzi"] = true,
    ["tfa_tigg_glock_17v"] = true,
    ["tfa_ins2_kabar"] = true,
    ["rust_bow"] = true,
    ["tfa_ins2_warface_amp_dsr1_nikke_d"] = true,
    ["weapon_squid_knife"] = true,
    ["tfa_ins2_arx160"] = true,
    ["tfa_ins2_wpn_ak74izh"] = true,
    ["tfa_ins2_warface_cheytac_m200"] = true,
    ["tfa_ins2_deagle"] = true,
    ["tfa_ins2_famas"] = true,
    ["tfa_ins2_eftm4a1"] = true,
    ["tfa_ins2_mk18"] = true,
    ["tfa_ins2_wpn_steyrmp40"] = true,
    ["tfa_ins2_wpn_steyrmp40"] = true,
    ["tfa_ins2_wpn_hkmp5kpdw"] = true,
    ["tfa_ins2_remington_m24_sws"] = true,
    ["tfa_ins2_remington_m870"] = true,
    ["tfa_ins2_l85a2"] = true,
    ["tfa_ins2_scar_h_ssr"] = true,
    ["tfa_ins2_spas12"] = true,
    ["tfa_cod_accuracy_international_l115a3"] = true,
    ["tfa_custom_ranger"] = true,
    -- Armes ajoutées le 14/12/2026 (boutique, évènements, purge)
    ["tfa_usp_noel"] = true,                -- USP Noël
    ["tfa_eft_glock17_christmas"] = true,   -- Glock 17 Noël
    ["tfa_ins2_akm_noel"] = true,           -- AKM Noël
    ["tfa_ins2_asval_noel"] = true,         -- AS VAL Noël
    ["tfa_ins2_cz805_chrismas"] = true,     -- CZ 805 BREN Noël
    ["tfa_ins2_akvalentin"] = true,         -- AK Saint-Valentin
    ["tfa_mw_aac_deepspace"] = true,        -- AAC Deep Space
    ["ins2_ddm4v5"] = true,                 -- AR15sp
    ["weapon_neon_rifle"] = true,           -- Plasma-Rifle
    ["tfa_watergun"] = true,                -- WaterGun (fait des dégâts)
}

Realistic_Police.PoliceVehicle = { -- Police Vehicle
    ["citroen_berlingo_2017_police_nationale"] = true,
    ["crsk_skoda_rapid_2014_police_nationale"] = true, 
}

Realistic_Police.TrunkPosition["citroen_berlingo_2017_police_nationale"] = {
    ["Pos"] = Vector(0,15,0),
    ["Ang"] = Angle(0,0,0),
}

Realistic_Police.TrunkPosition["crsk_skoda_rapid_2014_police_nationale"] = {
    ["Pos"] = Vector(0,-10,0),
    ["Ang"] = Angle(0,0,0),
}

-----------------------------------------------------------------------------
------------------------- Computer Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.MaxReport = 5 -- Max report per persson

Realistic_Police.MaxCriminalRecord = 30 -- Max Criminal Record per persson 

Realistic_Police.Application[1] = { -- Unique Id 
    ["Name"] = "Internet", -- Name of the Application 
    ["Materials"] = Material("rpt_internet.png"), -- Material of the Application 
    ["Function"] = Realistic_Police.FireFox, -- Function Application 
    ["Type"] = "police",  
}

Realistic_Police.Application[2] = { -- Unique Id 
    ["Name"] = "Camera", -- Name of the Application 
    ["Materials"] = Material("rpt_cctv.png"), -- Material of the Application    
    ["Function"] = Realistic_Police.Camera, -- Function Application 
    ["Type"] = "police",  
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

Realistic_Police.Application[3] = { -- Unique Id 
    ["Name"] = "Criminal Record", -- Name of the Application 
    ["Materials"] = Material("rpt_law.png"), -- Material of the Application 
    ["Function"] = Realistic_Police.CriminalRecord, -- Function Application 
    ["Type"] = "police",  
}

Realistic_Police.Application[4] = { -- Unique Id
    ["Name"] = "Report Menu", -- Name of the Application 
    ["Materials"] = Material("rpt_cloud.png"), -- Material of the Application   
    ["Function"] = Realistic_Police.ReportMenu, -- Function application 
    ["Type"] = "police",  
}

Realistic_Police.Application[5] = { -- Unique Id 
    ["Name"] = "List Report", -- Name of the Application 
    ["Materials"] = Material("rpt_documents.png"), -- Material of the Application  
    ["Function"] = Realistic_Police.ListReport, -- Function Application 
    ["Type"] = "police",   
}

Realistic_Police.Application[6] = { -- Unique Id 
    ["Name"] = "License Plate", -- Name of the Application  
    ["Materials"] = Material("rpt_listreport.png"), -- Material of the Application  
    ["Function"] = Realistic_Police.License, -- Function Application 
    ["Type"] = "police",  
}

Realistic_Police.Application[7] = { -- Unique Id 
    ["Name"] = "Computer CMD", -- Name of the Application  
    ["Materials"] = Material("rpt_cmd.png"), -- Material of the Application  
    ["Function"] = Realistic_Police.Cmd, -- Function Application  
    ["Type"] = "hacker", 
}

-----------------------------------------------------------------------------
--------------------------- Plate Configuration------------------------------
-----------------------------------------------------------------------------

Realistic_Police.PlateActivate = true -- If Module plate is activate

Realistic_Police.LangagePlate = "eu" -- You can choose eu or us
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

Realistic_Police.PlateConfig["us"] = { 
    ["Image"] = Material("rpt_plate_us.png"), -- Background of the plate 
    ["ImageServer"] = nil, -- Image server or Image of the department 
    ["TextColor"] = Color(24, 55, 66), -- Color Text of the plate 
    ["Country"] = "ARIZONA", -- Country Name 
    ["CountryPos"] = {2, 5}, -- The pos of the text 
    ["CountryColor"] = Color(26, 134, 185), -- Color of the country text 
    ["Department"] = "",  
    ["PlatePos"] = {2, 1.5}, -- Plate Pos 
    ["PlateText"] = false, -- AABCDAA
}

Realistic_Police.PlateConfig["eu"] = { 
    ["Image"] = Material("rpt_plate_eu.png"), -- Background of the plate  
    ["ImageServer"] = Material("rpt_department_eu.png"), -- Image server or Image of the department 
    ["TextColor"] = Color(0, 0, 0, 255), -- Color Text of the plate 
    ["Country"] = "F", -- Country Name 
    ["CountryPos"] = {1.065, 1.4}, -- The pos of the text 
    ["CountryColor"] = Color(255, 255, 255), -- Color of the country text 
    ["Department"] = "75", -- Department 
    ["PlatePos"] = {2, 2}, -- Plate Pos 
    ["PlateText"] = true, -- AA-BCD-AA
}

Realistic_Police.PlateVehicle["crsk_alfaromeo_8cspider"] = "us" 

--Realistic_Police.PlateVehicle["class"] = "nameplate"

-----------------------------------------------------------------------------
---------------------------- Trunk Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.KeyForOpenTrunk = KEY_E -- https://wiki.facepunch.com/gmod/Enums/KEY

Realistic_Police.KeyTrunkHUD = true -- Activate/desactivate the hud of the vehicle 

Realistic_Police.CanOpenTrunk = {
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true, 
}

Realistic_Police.VehiclePoliceTrunk = {
    ["citroen_berlingo_2017_police_nationale"] = true,
    ["crsk_skoda_rapid_2014_police_nationale"] = true, 
}

Realistic_Police.MaxPropsTrunk = 10 -- Max props trunk 

Realistic_Police.Trunk["models/props_wasteland/barricade002a.mdl"] = {
    ["GhostPos"] = Vector(0,0,35),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_wasteland/barricade001a.mdl"] = {
    ["GhostPos"] = Vector(0,0,30),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_junk/TrafficCone001a.mdl"] = {
    ["GhostPos"] = Vector(0,0,16),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_c17/streetsign004f.mdl"] = {
    ["GhostPos"] = Vector(0,0,12),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_c17/streetsign001c.mdl"] = {
    ["GhostPos"] = Vector(0,0,12),
    ["GhostAngle"] = Vector(0,0,0),
}

-----------------------------------------------------------------------------
-------------------------- HandCuff Configuration----------------------------
-----------------------------------------------------------------------------

Realistic_Police.MaxDay = 10 -- Max Jail Day 

Realistic_Police.DayEqual = 60 -- 1 day = 60 Seconds 

Realistic_Police.PriceDay = 5000 -- Price to pay with the bailer per day 

Realistic_Police.JailerName = "Prison" -- Jailer Name 

Realistic_Police.BailerName = "Caution des prisonniers" -- Bailer Name 

Realistic_Police.SurrenderKey = KEY_T -- The key for surrender 

Realistic_Police.SurrenderInfoKey = "T" -- The Key 

Realistic_Police.SurrenderActivate = true 

Realistic_Police.CanCuff = { -- Job which can arrest someone
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,
}
 
Realistic_Police.CantBeCuff = { -- Job which can't be cuff
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,  
}

Realistic_Police.CantConfiscate = { -- Job which can't be cuff
["gmod_tool"] = true,
["weapon_physgun"] = true, 
["gmod_camera"] = true, 
["weapon_physcannon"] = true, 
["weapon_rpt_cuffed"] = true, 
["bkeycard"] = true,
["med_kit"] = true,
["dps_weapon"] = true,
["mkmecanic_wrench"] = true,
["mkfishs_rod"] = true,
["weapon_fists"] = true,
["itemstore_pickup"] = true,
["bandage"] = true,
["smedicmod_defrib"] = true,
["smedicmod_medkit"] = true,
["shobojob_poop"] = true,
["shobojob_actionwep"] = true,
["weapon_vape_american"] = true,
["weapon_vape_juicy"] = true,
["weapon_catswep"] = true,
["weapon_dogswep"] = true,
["keys"] = true,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

-----------------------------------------------------------------------------
-------------------------- Stungun Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.CantBeStun = { -- Job which can't be cuff
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true, 
}

-----------------------------------------------------------------------------
--------------------------- Camera Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.CameraHealth = 50 -- Health of the Camera 

Realistic_Police.CameraRestart = 60 -- Camera restart when they don't have humans for repair 

Realistic_Police.CameraRepairTimer = 10 -- Time to repair the camera 10s 

Realistic_Police.CameraBrokeHud = true -- If when a camera was broken the Camera Worker have a Popup on his screen 

Realistic_Police.CameraBroke = true -- if camera broke sometime when a camera repairer is present on the server 

Realistic_Police.CameraWorker = { -- Job which can repair the camera 
    ["Réparateur de caméra"] = true,
    ["Citizen"] = false, 
}

Realistic_Police.CameraGiveMoney = 200 -- Money give when a player repair a camera 

-----------------------------------------------------------------------------
--------------------------- Report Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.JobDeleteReport = { -- Which job can delete Report 
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,  
}

Realistic_Police.JobEditReport = { -- Which job can create / edit report 
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,
}

-----------------------------------------------------------------------------
------------------------ Criminal Record Configuration ----------------------
-----------------------------------------------------------------------------

Realistic_Police.JobDeleteRecord = { -- Which job can delete Criminal Record
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

Realistic_Police.JobEditRecord = { -- Which job can create / edit Criminal Record  
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,
}

-----------------------------------------------------------------------------
---------------------------- Fining System ----------------------------------
-----------------------------------------------------------------------------

Realistic_Police.PlayerWanted = true -- if the player is wanted when he doesn't pay the fine 

Realistic_Police.PourcentPay = 10 -- The amount pourcent which are give when the player pay the fine 

Realistic_Police.MaxPenalty = 2 -- Maxe Penalty on the same player 

Realistic_Police.JobCanAddFine = { -- Which job can add fine
    -- true = tout le metier ; un nombre = grade minimum (opti_gms_police_rank)
    ["Policier"] = 3, -- Sous-Brigadier de Police
    ["*VIP* Chef de Police"] = true,
}

-- Droit de mettre une amende (metier + grade minimum). Renvoie aussi le grade manquant.
function Realistic_Police.CanAddFine(ply)
    local vAllowed = Realistic_Police.JobCanAddFine[team.GetName(ply:Team())]
    if isnumber(vAllowed) then
        local iRank = isfunction(ply.GetJobRank) and ply:GetJobRank() or 0
        return iRank >= vAllowed, vAllowed
    end
    return vAllowed == true
end

Realistic_Police.JobCantHaveFine = { -- Which job can't receive fine 
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,
}

Realistic_Police.VehicleCantHaveFine = { -- Which vehicle can't receive fine 
    ["lam_reventon_lw"] = false,
    ["sierratdm"] = true, 
}

Realistic_Police.FiningPolice[1] = {
    ["Name"] = "Voyeurisme",
    ["Price"] = 2000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[2] = {
    ["Name"] = "Appels abusifs aux services d'urgence",
    ["Price"] = 3000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[3] = {
    ["Name"] = "Refus d'obtempérer",
    ["Price"] = 5000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[4] = {
    ["Name"] = "Refus d'écouter les forces de l'ordre",
    ["Price"] = 2000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[5] = {
    ["Name"] = "Complicité avec un suspect",
    ["Price"] = 10000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[6] = {
    ["Name"] = "Propos injurieux ou déplacés",
    ["Price"] = 1000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[7] = {
    ["Name"] = "Prostitution sur la voie publique",
    ["Price"] = 2000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[8] = {
    ["Name"] = "Actes de vandalisme",
    ["Price"] = 4000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[9] = {
    ["Name"] = "Possession de cannabis",
    ["Price"] = 4000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[10] = {
    ["Name"] = "Trouble à l'ordre public avec violence",
    ["Price"] = 4000,
    ["Vehicle"] = false,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[11] = {
    ["Name"] = "Conduite avec freins défectueux",
    ["Price"] = 1000,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[12] = {
    ["Name"] = "Conduite avec direction défectueuse",
    ["Price"] = 1500,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[13] = {
    ["Name"] = "Jeux dangereux sur la voie publique",
    ["Price"] = 2000,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[14] = {
    ["Name"] = "Excès de vitesse",
    ["Price"] = 500,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[15] = {
    ["Name"] = "Délit de fuite après accident",
    ["Price"] = 1200,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[16] = {
    ["Name"] = "Freins défectueux",
    ["Price"] = 2400,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[17] = {
    ["Name"] = "Infraction non définie liée à la vitesse",
    ["Price"] = 3000,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[18] = {
    ["Name"] = "Vol aggravé de véhicule",
    ["Price"] = 1400,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}

Realistic_Police.FiningPolice[19] = {
    ["Name"] = "Infraction mineure de vitesse",
    ["Price"] = 320,
    ["Vehicle"] = true,
    ["Category"] = "Général",
}


-----------------------------------------------------------------------------
--------------------------- Hacking System ----------------------------------
-----------------------------------------------------------------------------

Realistic_Police.NameOs = "Sunset Police System" -- The name of the os 

Realistic_Police.ResolveHack = 120 -- Time which the computer will be repair 

Realistic_Police.WordCount = 10 -- How many word the people have to write for hack the computer

Realistic_Police.HackerJob = { -- Which are not able to use the computer without hack the computer 
    ["Citizen"] = true, 
    ["Hobo"] = true, 
}

Realistic_Police.WordHack = { -- Random Word for hack the computer 
    "run.hack.exe",
    "police.access.hack",
    "rootip64",
    "delete.password", 
    "password.breaker", 
    "run.database.sql", 
    "delete.access", 
    "recompil", 
    "connect.police.system", 
    "datacompil", 
    "username", 
    "mysqlbreaker", 
    "camera.exe",
    "criminal.record.exe",
    "deleteusergroup",
    "license.plate.exe",
    "cameracitizen.exe", 
    "loaddatapublic",
    "internet.exe",
    "reportmenu.exe",
    "listreport.exe",
}

-----------------------------------------------------------------------------
-----------------------------------------------------------------------------
-----------------------------------------------------------------------------
 

