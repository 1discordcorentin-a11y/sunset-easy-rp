-- oink.industries
-- lua source: addons/opti_wks_workshoplua/lua/sitanywhere/ground_sit.lua
SitAnywhere = SitAnywhere or {}
SitAnywhere.GroundSit = true
local TAG = "SitAnyG_"

-- SUNSET PERF 29/10/2026 : capture du 28/10 20h42 (85 joueurs) : SetupMove ci-dessous
-- 0,053 ms/tick cote serveur (chaque commande de chaque joueur), pour un GetNWBool
-- presque toujours faux. Cote serveur, le NWBool TAG ("assis par terre") est
-- recopie dans SitAnywhere.tAssisSol a chaque ecriture (seul ce fichier l'ecrit) :
-- les joueurs debout sortent sur une lecture de table. Cote client, inchange (il
-- recoit le NWBool du serveur). Meme mouvement des deux cotes.
local tAssis
if SERVER then
	SitAnywhere.tAssisSol = SitAnywhere.tAssisSol or setmetatable({}, { __mode = "k" })
	tAssis = SitAnywhere.tAssisSol
	for _, p in ipairs(player.GetAll()) do tAssis[p] = p:GetNWBool(TAG) or nil end -- lua refresh
end

local function setAssis(ply, b)
	ply:SetNWBool(TAG, b)
	if tAssis then tAssis[ply] = b or nil end
end

hook.Add("SetupMove", TAG .. "SetupMove", function(ply, mv)
	if tAssis then
		if not tAssis[ply] then return end
	elseif not ply:GetNWBool(TAG) then
		return
	end

	local butts = mv:GetButtons()

	local getUp = bit.band(butts, IN_JUMP) == IN_JUMP or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or not ply:Alive()

	if getUp then
		setAssis(ply, false)
	end

	local move = bit.band(butts, IN_DUCK) == IN_DUCK

	butts = bit.bxor(bit.bor(butts, bit.bor(IN_JUMP, IN_DUCK)), IN_JUMP)

	if move then
		butts =  bit.bxor(bit.bor(bit.bor(butts, IN_WALK), IN_SPEED), IN_SPEED)

		mv:SetButtons(butts)
		return
	end

	mv:SetButtons(butts)
	mv:SetSideSpeed(0)
	mv:SetForwardSpeed(0)
	mv:SetUpSpeed(0)
end)

hook.Add("CalcMainActivity", TAG .. "CalcMainActivity", function(ply, vel)
	local seq = ply:LookupSequence("pose_ducking_02")
	if ply:GetNWBool(TAG) and seq and vel:Length2DSqr() < 1 then
		return ACT_MP_SWIM, seq
	else
		return
	end
end)


if SERVER then
	local AllowGroundSit = CreateConVar("sitting_allow_ground_sit", "1", {FCVAR_ARCHIVE}, "Allows people to sit on the ground on your server", 0, 1)
	hook.Add("HandleSit", "GroundSit", function(ply, dists, EyeTrace)
		if #dists == 0 and ply:GetInfoNum("sitting_ground_sit", 1) == 1 and AllowGroundSit:GetBool() and ply:EyeAngles().p > 80 then
			local t = hook.Run("OnGroundSit", ply, EyeTrace)
			if t == false then
				return
			end

			if not ply:GetNWBool(TAG) then
				setAssis(ply, true)
				ply.LastSit = CurTime() + 1
				return true
			end
		end
	end)

	concommand.Add("ground_sit", function(ply)
		if AllowGroundSit:GetBool() and (not ply.LastSit or ply.LastSit < CurTime()) then
			setAssis(ply, not ply:GetNWBool(TAG))
			ply.LastSit = CurTime() + 1
		end
	end)
else
	CreateClientConVar("sitting_ground_sit", "1.00", true, true, "Toggles the ability for you to sit on the ground", 0, 1)
end

