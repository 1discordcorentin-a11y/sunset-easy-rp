-- oink.industries
-- lua source: addons/opti_gms_police_rank/lua/tbfy_jobranks/sh_jobranks.lua

local PLAYER = FindMetaTable("Player")

function PLAYER:JBR_AdminAccess()
	return JobRanksConfig.AdminAccessCustomCheck(self)
end

function JBR_EnoughPlayers()
	return #player.GetAll() >= JobRanksConfig.PlayersRequired
end

function PLAYER:GetJobRank()
    return self:GetNWInt("jobrank", 1)
end

function PLAYER:GetJobRankPT()
	if SERVER then
		return JBR_Data[self:SteamID()][self:GetJobRankTableID()]
	else
		return JBR_OwnData[self:GetJobRankTableID()] or 0
	end
end

function PLAYER:GetJobRankTableID()
	return JobRanksConfig.JobsRankTables[self:Team()]
end

function PLAYER:GetJobRankName()
	local Job = self:GetJobRankTableID()
	if !JobRanks[Job] then return "No Rank" end
    return JobRanks[Job].NameRanks[self:GetNWInt("jobrank")] or "No Rank"
end

function PLAYER:GetJobRankPrefix()
    return JobRanks[self:GetJobRankTableID()].Prefix[self:GetNWInt("jobrank")] or ""
end

function PLAYER:GetJobRankIcon()
	local Job = self:GetJobRankTableID()
	local Rank = self:GetNWInt("jobrank")
	if !JobRanks[Job] or !JobRanks[Job].Icons or !JobRanks[Job].Icons[Rank] then return false end
    return JobRanks[Job].Icons[Rank]
end

function PLAYER:TimeUntilPromo()
  local Job = self:GetJobRankTableID()
	local Rank = self:GetNWInt("jobrank", 1)

	if Rank >= JobRanks[Job].MaxJobRank then return "Max Rank" end
	if JobRanks[Job].DisableTimeProgression or JobRanks[Job].RankDisableProgression[Rank] then return "Promotion Required" end

	local TimePlayed = self:GetJobRankPT() or 0
  local TimeLeft = JobRanks[Job].ReqRanks[Rank+1] - TimePlayed

	local formattedTime = "0 Seconds";
  local numMonths = math.floor(TimeLeft / (60 * 60 * 24 * 31));
	local numWeeks = math.floor(TimeLeft / (60 * 60 * 24 * 7));
	local numDays = math.floor(TimeLeft / (60 * 60 * 24));
	local numHours = math.floor(TimeLeft / (60 * 60));
	local numMinutes = math.floor(TimeLeft / 60);
	local numSeconds = math.floor(TimeLeft);

	if (numMonths != 0) then formattedTime = numMonths .. " Month"; if (numMonths > 1) then formattedTime = formattedTime .. "s" end
	elseif (numWeeks != 0) then formattedTime = numWeeks .. " Week"; if (numWeeks > 1) then formattedTime = formattedTime .. "s" end
	elseif (numDays != 0) then formattedTime = numDays .. " Day";  if (numDays > 1) then formattedTime = formattedTime .. "s" end
	elseif (numHours != 0) then formattedTime = numHours .. " Hour";  if (numHours > 1) then formattedTime = formattedTime .. "s" end
	elseif (numMinutes != 0) then formattedTime = numMinutes .. " Minute";  if (numMinutes > 1) then formattedTime = formattedTime .. "s" end
	else formattedTime = numSeconds .. " Second"; if (numSeconds > 1) then formattedTime = formattedTime .. "s" end end

    return formattedTime
end

hook.Add("loadCustomDarkRPItems", "jbr_initshared_postdarkrp", function()
	for k,v in pairs(JobRanksConfig.PromotionChatCommands) do
		if SERVER then
			DarkRP.defineChatCommand(v, JBR_Promote)
		end
		DarkRP.declareChatCommand{
			command = v,
			description = "Promote Player",
			delay = 1,
		}
	end
	for k,v in pairs(JobRanksConfig.DemotionChatCommands) do
		if SERVER then
			DarkRP.defineChatCommand(v, JBR_Demote)
		end
		DarkRP.declareChatCommand{
			command = v,
			description = "Demote Player",
			delay = 1,
		}
	end

	if SAM_LOADED then
		local sam, command = sam, sam.command

		command.set_category("Job Ranks")
		command.new("setjobrank")
		:SetPermission("setjobrank", "admin")

		:AddArg("player", {single_target = true})
		:AddArg("number", {hint = "rank", min = 0, round = true})
		:AddArg("text", {hint = "reason", optional = true})

		:OnExecute(function(ply, targets, rank, reason)
			local target = targets[1]

			local Job = target:GetJobRankTableID()
			local JobRankTBL = JobRanks[Job]
			if !JobRankTBL or !JobRankTBL.ReqRanks[rank] then return end

			target:JBR_SetRank(Job, rank, reason, ply)

			sam.player.send_message(nil, "setjobrank", {
				A = ply, T = targets, V = rank, V_2 = reason
			})
		end)
		:End()

		command.new("promotejobrank")
		:SetPermission("promotejobrank", "admin")

		:AddArg("player", {single_target = true})
		:AddArg("text", {hint = "reason", optional = true})

		:OnExecute(function(ply, targets, reason)
			local target = targets[1]

			local Job = target:GetJobRankTableID()
			local JobRankTBL = JobRanks[Job]
			local newRank = target:GetJobRank() + 1
			if !JobRankTBL or !JobRankTBL.ReqRanks[newRank] then return end
			target:JBR_SetRank(Job, newRank, reason, ply)

			sam.player.send_message(nil, "promotejobrank", {
				A = ply, T = targets, V = rank
			})
		end)
		:End()

		command.new("demotejobrank")
		:SetPermission("demotejobrank", "admin")

		:AddArg("player", {single_target = true})
		:AddArg("text", {hint = "reason", optional = true})

		:OnExecute(function(ply, targets, reason)
			local target = targets[1]

			local Job = target:GetJobRankTableID()
			local JobRankTBL = JobRanks[Job]
			local newRank = target:GetJobRank() - 1
			if !JobRankTBL or !JobRankTBL.ReqRanks[newRank] then return end
			target:JBR_SetRank(Job, newRank, reason, ply)

			sam.player.send_message(nil, "demotejobrank", {
				A = ply, T = targets, V = reason
			})
		end)
		:End()
	end

	PLAYER.SteamName = PLAYER.SteamName or PLAYER.Name
	function PLAYER:Name()
		if not self:IsValid() then DarkRP.error("Attempt to call Name/Nick/GetName on a non-existing player!", SERVER and 1 or 2) end

		local team = self:Team()
		local JobRankTbl = JobRanks[JobRanksConfig.JobsRankTables[team]]
		local Rank = self:GetJobRank()
		local Nick = GAMEMODE.Config.allowrpnames and self:getDarkRPVar("rpname") or self:SteamName()
		if !JobRanksConfig.JobNoPrefix[team] and JobRankTbl and JobRankTbl.Prefix and JobRankTbl.Prefix[Rank] then
			Nick = JobRankTbl.Prefix[Rank] .. (JobRankTbl.PrefixSeparator or ".") .. Nick
		end

		return Nick
	end
	PLAYER.GetName = PLAYER.Name
	PLAYER.Nick = PLAYER.Name
end)

--[[
	Tenue de la BAC (25/09/2026, revu 02/10/2026) : le grade de police est cache tant que le
	policier a pris une tenue BAC a la penderie police (MKPoliceS.Config.ClothesConfig,
	sRankName "BAC"). En civil, il ne doit pas etre reconnu.
	On suit la tenue CHOISIE, pas le modele visible : un skin boutique (F1 / AShop) porte
	par-dessus, ou reapplique a la reanimation, ne fait plus revenir le grade.
	Le grade revient quand il prend une autre tenue a la penderie, change de metier ou
	respawn (la reanimation du medicmod, elle, garde la tenue BAC).
	Cache : au-dessus de la tete, dans le chat (eChat), en vocal, proprietaire des vehicules
	et des portes. Nick() garde le grade pour le TAB et les logs.
]]
function PLAYER:JBR_GradeMasque()
	return self:GetNWBool("JBR_TenueBAC", false)
end

-- Nom RP sans le prefixe de grade (meme source que PLAYER:Name ci-dessus)
function PLAYER:JBR_NomSansGrade()
	return GAMEMODE.Config.allowrpnames and self:getDarkRPVar("rpname") or self:SteamName()
end

-- Nom montre aux autres joueurs : sans le grade en tenue BAC
function PLAYER:JBR_NomAffiche()
	return self:JBR_GradeMasque() and self:JBR_NomSansGrade() or self:Nick()
end

if SERVER then
	function PLAYER:JBR_SetTenueBAC(bBAC)
		self:SetNWBool("JBR_TenueBAC", bBAC == true)
	end

	-- Respawn ou changement de metier : la tenue BAC est perdue, le grade revient
	hook.Add("PlayerSpawn", "JBR_TenueBAC_Reset", function(pPlayer)
		pPlayer:JBR_SetTenueBAC(false)
	end)

	hook.Add("PlayerChangedTeam", "JBR_TenueBAC_Reset", function(pPlayer)
		pPlayer:JBR_SetTenueBAC(false)
	end)
end

function JBR_SetupRestrictedJob(Job, RequiredJobs)
	JobRanksConfig.JobJoinRestrictments[Job] = RequiredJobs
end

function JBR_SetupJobPermissionList(Job, AllowedJobs)
	JobRanksConfig.JobPermissionList[Job] = AllowedJobs
end

function JBR_AddJobToRankTable(Job, ID)
	if Job then
		JobRanksConfig.JobsRankTables[Job] = ID
	else
		print("[JOBRANKS] INVALID JOB: Invalid job in config for rank table id: " .. ID)
	end
end

local LastJob = nil
function JBR_SetupRankTable(Job, MaxRank, BonusSalary, PrefixSeparator, Warrant, Wanted, DisableProgression)
	JobRanks[Job] = {}
	JobRanks[Job].MaxJobRank = MaxRank
	JobRanks[Job].BonusSalary = BonusSalary
	JobRanks[Job].PrefixSeparator = PrefixSeparator
	JobRanks[Job].Warrant = Warrant
	JobRanks[Job].Wanted = Wanted
	JobRanks[Job].DisableProgression = DisableProgression
	JobRanks[Job].RankDisableProgression = {}

	JobRanks[Job].ReqRanks = {}
	JobRanks[Job].NameRanks = {}
	JobRanks[Job].Prefix = {}
	JobRanks[Job].BonusStats = {}
	JobRanks[Job].Permissions = {}
	JobRanks[Job].ExtraLoadoutSingleRank = {}
	JobRanks[Job].Icons = {}
	JobRanks[Job].ExtraLoadout = {}
	JobRanks[Job].Entities = {}
	JobRanks[Job].Shipments = {}
	JobRanks[Job].Model = {}
	JobRanks[Job].CustomSpawnFunc = {}
	JobRanks[Job].ALCS = {}

	LastJob = Job
end

function JBR_SetupRank(RankID, TimeRequired, Name, Prefix, Permissions, ExtraStats, Loadout, Icon, DisableProgression)
	if #JobRanks[LastJob].ReqRanks+1 < RankID then
		print("[JOBRANKS] INVALID RANK: Trying to add rank: " .. RankID .. ", however there is no rank: " .. RankID-1)
		return
	end

	//Since no one reads the actual instructions we will force each rank to be at least 1 higher than the last and the first one to be 0
	if RankID == 1 then
		TimeRequired = 0
	else
		local TempTimeReq = JobRanks[LastJob].ReqRanks[RankID-1]
		if TempTimeReq >= TimeRequired then
			TimeRequired = TempTimeReq + 1
		end
	end

	JobRanks[LastJob].ReqRanks[RankID] = TimeRequired
	JobRanks[LastJob].NameRanks[RankID] = Name
	if Prefix then
		JobRanks[LastJob].Prefix[RankID] = Prefix
	end
	if Permissions then
		JobRanks[LastJob].Permissions[RankID] = Permissions
	end
	if ExtraStats then
		JobRanks[LastJob].BonusStats[RankID] = ExtraStats
	end
	if Loadout then
		JobRanks[LastJob].ExtraLoadoutSingleRank[RankID] = Loadout
	end
	if Icon then
		JobRanks[LastJob].Icons[RankID] = Icon
	end
	if DisableProgression then
		JobRanks[LastJob].RankDisableProgression[RankID] = DisableProgression
	end
end

function JBR_SetupRankModel(RankID, ModelTbl)
	JobRanks[LastJob].Model[RankID] = ModelTbl
end

function JBR_RestrictALCSSkill(Tree, RankID, SkillID, tier, OnlyThisRank)
	JobRanks[LastJob].ALCS[Tree] = JobRanks[LastJob].ALCS[Tree] or {}
	local alcsKey = tier .. "-" .. SkillID
	JobRanks[LastJob].ALCS[Tree][alcsKey] = JobRanks[LastJob].ALCS[Tree][alcsKey] or {}

	if OnlyThisRank then
		JobRanks[LastJob].ALCS[Tree][alcsKey].allowedRanks = JobRanks[LastJob].ALCS[Tree][alcsKey].allowedRanks or {}
		JobRanks[LastJob].ALCS[Tree][alcsKey].allowedRanks[RankID] = true
	else
		JobRanks[LastJob].ALCS[Tree][alcsKey].requiredRank = RankID
	end
end

function JBR_SetupRankSpawnFunc(RankID, Func)
	if RankID == false then
		JobRanks[LastJob].CustomSpawnFunc.AllRanks = true
		JobRanks[LastJob].CustomSpawnFunc.AllFunc = Func
	else
		JobRanks[LastJob].CustomSpawnFunc[RankID] = Func
	end
end

function JBR_AddLoadout(RankID, Weapons)
	for k,v in pairs(Weapons) do
		JobRanks[LastJob].ExtraLoadout[v] = RankID
	end
end

function JBR_AddEntity(RankID, Entities)
	for k,v in pairs(Entities) do
		JobRanks[LastJob].Entities[v] = RankID
	end
end

function JBR_AddShipment(RankID, Shipments)
	for k,v in pairs(Shipments) do
		JobRanks[LastJob].Shipments[v] = RankID
	end
end

function JBR_CopyRankTable(JobToCopy, Job)
	JobRanks[Job] = JobRanks[JobToCopy]
end

function JBR_DisablePrefix(Job)
	JobRanksConfig.JobNoPrefix[Job] = true
end

