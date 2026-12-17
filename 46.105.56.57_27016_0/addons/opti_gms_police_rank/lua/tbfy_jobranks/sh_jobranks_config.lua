-- oink.industries
-- lua source: addons/opti_gms_police_rank/lua/tbfy_jobranks/sh_jobranks_config.lua

--[[
Added support for restricting skills purchase for WiltOS ACLS (Advanced lightsaber combat system)

Config changes:
Added JBR_RestrictALCSSkill
Added .EnabledALCSRestriction

Keeping this if anyone upgrades from old versions:

TO "TRANSFER" THE OLD DATA USE:
jobranks_jobs in your ingame console,
It will print all jobnames and IDs, simply use the ID as the jobranks ID Identifier and it will use the old data

For example:
Jobname: Citizen, ID: 1
Jobname: Civil Protection, ID: 2
Jobname: Gangster, ID: 3
Jobname: Mob boss, ID: 4
Jobname: Gun Dealer, ID: 5
Jobname: Medic, ID: 6
Jobname: Civil Protection Chief, ID: 7
Jobname: Mayor, ID: 8
Jobname: Hobo, ID: 9

If you want to use old CP data for the new structure simply put:
Old:
JBR_SetupRankTable(TEAM_POLICE, 8, 15, ".", 5, 5, false)

New:
JBR_SetupRankTable(2, 8, 15, ".", 5, 5, false)

And then you also have to add:
JBR_AddJobToRankTable(TEAM_POLICE, 2)

This way you can make multiply jobs use same jobrank table and progression
]]
JobRanksConfig = JobRanksConfig or {}

//Use MySQL or not, edit database in sv_mysql.lua
JobRanksConfig.MYSQLOO = false

//Enable ACLS restriction
JobRanksConfig.EnabledALCSRestriction = false

//Who can access admin commands etc
JobRanksConfig.AdminAccessCustomCheck = function(Player)
	if Player:IsAdmin() then
		return true
	else
		return false
	end
end
//How often should it update and save?
JobRanksConfig.UpdateTimer = 1
//Players Required to be able to earns playtime through timer
JobRanksConfig.PlayersRequired = 0
//Should it give SALARY*Bonus instead of SALARY+Bonus?
//NOTE: This calculates BaseSalary + (BaseSalary/100*Bonus)
//So if you set BonusSalary to 15 it will be 15% of the original salary
JobRanksConfig.BonusSalaryPercent = false
//Disables progression if player is AFK
JobRanksConfig.DisableAFKProgress = true
//NOTE: These uses DarkRPs chatcommand system, which means it will always use / before the command so by default it would be -> /rpromote NICK REASON
//Chatcommand to promote
JobRanksConfig.PromotionChatCommands = {"rpromote"}
//Chatcommand to demote
JobRanksConfig.DemotionChatCommands = {"rdemote"}
//Should ranks reset when you die?
JobRanksConfig.ResetRanksOnDeath = false
//Used to disable progression for ALL jobrank tables
JobRanksConfig.DisableProgression = false

//HUD Jobranks
JobRanksConfig.HUD = true
//Defined 0-100, 0 is as much left as it can and 100 is as much right as it can
JobRanksConfig.UIW = 50
//Defined 0-100, 0 is as much up as it can and 100 is as much down as it can
JobRanksConfig.UIH = 100
--[[
bar = a bar for progress
time = text for time left
number = numbers only
]]
JobRanksConfig.HUDType = "bar"

--[[
1 = Displays: Job
2 = Displays: Jobrank
3 = Displays: Job (JobRank)
]]
JobRanksConfig.ShowJobType = 2

JobRanksConfig.UIBoxColor = Color(100,100,100,200)
JobRanksConfig.UIOutlineColor = Color(200, 200, 200, 200)
JobRanksConfig.UITextColor = Color(255,255,255,200)
JobRanksConfig.BarBackground = Color(0,0,0,255)
JobRanksConfig.Bar = Color(20,112,249255)

JobRanks = JobRanks or {}
JobRanksConfig.JobJoinRestrictments = JobRanksConfig.JobJoinRestrictments or {}
JobRanksConfig.JobPermissionList = JobRanksConfig.JobPermissionList or {}
JobRanksConfig.JobsRankTables = JobRanksConfig.JobsRankTables or {}
JobRanksConfig.JobNoPrefix = JobRanksConfig.JobNoPrefix or {}

local function JBR_InitRanks()
timer.Simple(3, function()

	--[[
	JBR_DisablePrefix(Job) - Allows you to disable prefix for some specific job(s)
	Job - The job to disable prefix for
	]]
	JBR_DisablePrefix(TEAM_CITIZEN)
	--[[
	JBR_SetupRestrictedJob(Job, RequiredJobs) - Allows you to restrict a specific job, so certain ranks in other jobs/rank tables must be reached before
	Job - The job to be restricted
	RequiredJobs - Table of the ranks you must reach in that specific job {[Job] = RequiredRank, [Job2] = RequiredRank} etc
	]]
	JBR_SetupRestrictedJob(TEAM_CHIEF, {[TEAM_POLICE] = 8})
	-- Chef des pompiers : PAS de condition d'heures (reserve aux VIP et au staff modosnr+, customCheck dans jobs.lua)

	--[[
	JBR_SetupJobPermissionList(Job, AllowedJobs) - Allows you to say which jobs a specific job is allowed to promote/demote
	Job - Job that is allowed to promote/demote
	AllowedJobs - The jobs the job is allowed to promote/demote {[Job] = true, [Job2] = true} etc
	]]
	JBR_SetupJobPermissionList(TEAM_POLICE, {[TEAM_POLICE] = false})

	--[[
	JBR_SetupRankTable(RankTableID, MaxRank, BonusSalary, PrefixSeparator, Warrant, Wanted, DisableProgression)
	JobRankTable ID - Unique identifier, this is what you setup in: JBR_AddJobToRankTable(JOB, JOBRANKTABLE_ID), for example JBR_AddJobToRankTable(TEAM_POLICE, 1) would make TEAM_POLICE use jobranktable 1
	MaxRank - Maximum rank achieveable
	BonusSalary - Bonus salary for each rank, so Amount*Rank, if bonus is set to 15 and you are rank 3 you would recieve 45$ extra
	PrefixSeparator - What should be between Prefix and Name, for example . would be Pvt.ToBadForYou or _ would be Pvt_ToBadForYou
	Warrant - Rank required to warrant, set to nil to disable
	Wanted - Rank required to Wanted, set to nil to disable
	DisableProgression - true or false, true will not allow the player to progress through playtime only through manual promotions
	]]
	JBR_SetupRankTable(1, 10, 15, ".", 2, 2, false)-- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS

	--[[
	JBR_SetupRank(RankID, TimeRequired, Name, Prefix, Permissions, ExtraStats, Loadout, Icon, DisableProgression)
	RankID - RankID should start from 1
	TimeRequired - First rank MUST always have 0, other ranks must be a higher value than the previous one. It counts the difference between OLD and NEW rank
	Name - Rank name
	Prefix - Prefix before players name

	Permissions
	----------------------------------------------------
	Promote = true/false -> Can this rank promote?
	MaxPromotion = Number -> Max rank this rank can promote to
	Demote = true/false -> Can this rank demote?
	MaxDemotion = Number -> Max rank this rank can demote to

	Leaving MaxPromotion empty will allow to set to highest rank
	Leaving MaxDemotion empty will allow to set to lowest rank

	NOTE: Only add ranks that you want to grant permissions to, if the rank isn't in this config it can't promote or demote
	----------------------------------------------------

	ExtraStats - Extra stats (speaks for itself), set to nil for no bonusstats
	Loadout - Extraloadout for this SPECIFIC rank - set to {} for no extra loadout
	Icon - Icon path for this ranks icon
	DisableTimeProgression - Disables timeprogression ONLY for this specific rank
	]]
	//THE ICONS ARE JUST TEMPLATES, download icons online and insert their path here (Also upload it on workshop or to your FastDL and add it to force download)
	JBR_SetupRank(1, 0, "Gardien de la Paix Stagiaire", "GDP-STG", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 3600, "Gardien de la Paix", "GDP", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 14400, "Sous-Brigadier de Police", "S-Brigadier", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 32400, "Brigadier", "Brigadier", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 64800, "Brigadier Chef", "Brigadier Chef", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 115200, "Brigadier Major", "Brigadier Major", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(7, 216000, "Lieutenant Stagiaire", "LTN-STG", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(8, 360000, "Lieutenant", "LTN", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(9, 504000, "Capitaine", "CPT", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(10, 648000, "Commandant", "CMD", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	--[[
	Skill tree - Which skill tree
	RankID - Rank to setup for
	SkillID - The skills to restrict (NOTE THIS IS THE ID, so it should be a number)
	Tier - Tier restriction
	OnlyThisRank - Should it be restricted to this rank only or can any rank which is higher than this rank also get it?
	]]
	--JBR_RestrictALCSSkill("Ravager", 3, 1, 2, true) -- Rank 3 can ONLY buy the skill 1 from tier 2 for skilltree Ravager
	--JBR_RestrictALCSSkill("Ravager", 2, 3, 1, false) -- Rank 2 and above can buy the skill 3 from tier 1 for the skilletree ravager

	--[[
	RankID - Rank to setup for, set to false if for all ranks
	Function - Custom lua function

	NOTE: ONLY SETUP CUSTOM LUA FUNCTION IF YOU KNOW WHAT YOU ARE DOING
	]]
	--JBR_SetupRankSpawnFunc(false, function(Player) print(Player, "all ranks") end) -- This custom lua function will run for ALL ranks upon SPAWN
	--JBR_SetupRankSpawnFunc(1, function(Player) print(Player, "rank 1") end) -- This custom lua function will run for ONLY RANK 1 upon SPAWN

	--[[
	JBR_SetupRankModel(RankID, ModelTbl)
	RankID - Rank to setup for
	ModelTbl - Model information, {{Model = "MODELPATH", Bodygroups = {{BodygroupID, Amount}}, Skin = SKINID}}
	]]
	--JBR_SetupRankModel(1, {{Model = "models/player/police.mdl", Bodygroups = {{0,0},{2,1}}, Skin = 1}})--Sets model, two custom bodygroups and skin to 1
	--Skipped rank 2, it will now set default model on rank 2
	--JBR_SetupRankModel(3, {{Model = "models/player/police.mdl", Bodygroups = {{0,0},{2,1}}, Skin = 1},{Model = "models/player/police_fem.mdl", Bodygroups = nil, Skin = 3}}) -- EXAMPLE OF MULTIPLY MODELS FOR ONE RANK
	--JBR_SetupRankModel(4, {{Model = "models/player/police_fem.mdl", Bodygroups = nil, Skin = 3}})--Sets model, no bodygroups, sets skin to 3
	--JBR_SetupRankModel(5, {{Model = nil, Bodygroups = nil, Skin = 2}})--Sets default model, no bodygroups, sets skin to 2

	JBR_SetupRankTable(2, 6, 15, ".", 1, 1, false) -- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS
	JBR_SetupRank(1, 0, "Commissaire de Police", "Commissaire", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 10800, "Commissaire Principal", "Commissaire Prin", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 32400, "Commissaire Divisionnaire", "Commissaire Divi", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 64800, "Controleur Général", "Controleur Gén", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 115200, "Inspecteur Général", "Inspecteur Gén", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 216000, "Directeur des Services Actifs", "Directeur", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)

	-- Sapeurs-pompiers (addon sunseteasy_pompier) : grades reels des sapeurs-pompiers francais.
	-- Montee au temps de jeu dans le metier (AFK exclu) ; +15$ de salaire par grade, comme la police.
	-- Pas de mandat ni d'avis de recherche (nil).
	JBR_SetupRankTable(3, 10, 15, ".", nil, nil, false) -- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS
	JBR_SetupRank(1, 0, "Sapeur de 2e classe", "SAP2", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 3600, "Sapeur de 1re classe", "SAP1", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 10800, "Caporal", "CPL", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 25200, "Caporal-chef", "CCH", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 50400, "Sergent", "SGT", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 90000, "Sergent-chef", "SCH", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(7, 162000, "Adjudant", "ADJ", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(8, 270000, "Adjudant-chef", "ADC", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(9, 414000, "Lieutenant des pompiers", "LTN", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(10, 576000, "Capitaine des pompiers", "CNE", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)

	-- Chef des pompiers : officiers superieurs, meme rythme que le Chef de Police (0 / 3 / 9 / 18 / 32 / 60 h).
	-- « Commandant des pompiers » : la police a deja un « Commandant » (ShowJobType = 2 affiche le grade seul).
	JBR_SetupRankTable(4, 6, 15, ".", nil, nil, false) -- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS
	JBR_SetupRank(1, 0, "Commandant des pompiers", "CDT", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 10800, "Lieutenant-colonel", "LCL", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 32400, "Colonel", "COL", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 64800, "Colonel hors classe", "COL-HC", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 115200, "Contrôleur général", "CG", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 216000, "Directeur départemental", "DDSIS", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)

	--[[
	NOTE: THIS FUNCTION HAS TO BE CALLED AT THE END OF THE CONFIG

	JBR_CopyRankTable(JobToCopy, Job)
	JobToCopy - This is the jobs ranktable it will copy and use
	Job - The job that should use the ranktable

	Example: JBR_CopyRankTable(2, 1)
	This would give 1 the same ranks as 2
	However this only COPY the table, the progression is still unique for each table
	]]
	//PRETTY MUCH USELESS NOW
	//Just an example, copies 1 ranktable and sets 2 ranktable to this.
	//JBR_CopyRankTable(1, 2)

	--JBR_AddJobToRankTable(JOB, RankTableID), for example JBR_AddJobToRankTable(TEAM_POLICE, 1) would make TEAM_POLICE use jobranktable 1
	JBR_AddJobToRankTable(TEAM_POLICE, 1)
	JBR_AddJobToRankTable(TEAM_CHIEF, 2)
	JBR_AddJobToRankTable(TEAM_POMPIER, 3)
	if TEAM_CHEFPOMPIER then JBR_AddJobToRankTable(TEAM_CHEFPOMPIER, 4) end
end)
end

hook.Add("DarkRPFinishedLoading", "JBR_InitRanks", function()
    if DCONFIG then
		hook.Add("DConfigDataLoaded", "JBR_InitRanks", JBR_InitRanks)
	elseif ezJobs then
        hook.Add("ezJobsLoaded", "JBR_InitRanks", JBR_InitRanks)
    else
        hook.Add("loadCustomDarkRPItems", "JBR_InitRanks", JBR_InitRanks)
    end
end)

