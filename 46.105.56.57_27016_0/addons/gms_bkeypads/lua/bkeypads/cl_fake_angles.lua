-- oink.industries
-- lua source: addons/gms_bkeypads/lua/bkeypads/cl_fake_angles.lua
-- Prevents cheats from figuring out keypad codes from player view angles

local CMD_BTN_MASK = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_WEAPON1, IN_WEAPON2)

local function IsGun(wep)
	return wep:GetPrimaryAmmoType() ~= -1 or wep:GetSecondaryAmmoType() ~= -1
end

-- SUNSET PERF 30/10/2026 : un keypad (bKeypads.KeypadsRegistry, rempli a l'Initialize du keypad, comme
-- ent.bKeypad) a moins de PROCHE_KEYPAD + son rayon de l'oeil ? Teste 4 fois par seconde, et tout de suite
-- si l'oeil a bouge de plus de PROCHE_KEYPAD / 2 depuis (vehicule, teleport) : entre deux tests, aucun
-- keypad ne peut arriver a portee de la touche Utiliser sans etre deja dans la marge.
local PROCHE_KEYPAD = 1000
local DEPLACEMENT_MAX2 = (PROCHE_KEYPAD / 2) ^ 2
local bKeypadProche, fProchainTestKeypad, vDernierOeilKeypad = true, 0, Vector(0, 0, 0)
local function KeypadProche()
	local vOeil = LocalPlayer():EyePos()
	local t = RealTime()
	if t < fProchainTestKeypad and vOeil:DistToSqr(vDernierOeilKeypad) < DEPLACEMENT_MAX2 then return bKeypadProche end
	fProchainTestKeypad = t + 0.25
	vDernierOeilKeypad:Set(vOeil)
	bKeypadProche = false
	for ent in pairs(bKeypads.KeypadsRegistry or {}) do
		if IsValid(ent) then
			local r = PROCHE_KEYPAD + ent:BoundingRadius()
			if ent:GetPos():DistToSqr(vOeil) < r * r then bKeypadProche = true break end
		end
	end
	return bKeypadProche
end
-- un keypad qui apparait : test refait a la commande suivante
hook.Add("OnEntityCreated", "bKeypads.SunsetKeypadProche", function(ent)
	if ent:GetClass() == "bkeypad" then fProchainTestKeypad = 0 end
end)

bKeypads.FakeAngles = {
	UnmutatedTraceStruct = {},
	KeypadProche = KeypadProche, -- SUNSET PERF 30/10/2026 (voir plus haut)

	GetEyeData = function()
		if bKeypads.FakeAngles.Keypad and bKeypads.FakeAngles.Unmutated and bKeypads.FakeAngles.CalcViewStruct then
			return bKeypads.FakeAngles.CalcViewStruct.origin, bKeypads.FakeAngles.Unmutated:Forward()
		else
			local ply = LocalPlayer()
			return ply:EyePos(), ply:GetAimVector()
		end
	end,

	CalcView = function(ply, origin, angles, fov, znear, zfar)
		if ply ~= LocalPlayer() then return end
		if bKeypads.FakeAngles.Keypad and bKeypads.FakeAngles.Unmutated then
			bKeypads.FakeAngles.CalcViewStruct = bKeypads.FakeAngles.CalcViewStruct or {}

			bKeypads.FakeAngles.CalcViewStruct.origin = origin
			bKeypads.FakeAngles.CalcViewStruct.fov = fov
			bKeypads.FakeAngles.CalcViewStruct.znear = znear
			bKeypads.FakeAngles.CalcViewStruct.zfar = zfar

			bKeypads.FakeAngles.CalcViewStruct.angles = bKeypads.FakeAngles.Unmutated or angles

			if bKeypads.FakeAngles.Unmutated then
				bKeypads.FakeAngles.UnmutatedTraceStruct.start = origin
				bKeypads.FakeAngles.UnmutatedTraceStruct.endpos = origin + (bKeypads.FakeAngles.Unmutated:Forward() * 1024)
				bKeypads.FakeAngles.UnmutatedTraceStruct.filter = ply

				local UnmutatedTrace = util.TraceLine(bKeypads.FakeAngles.UnmutatedTraceStruct)
				if UnmutatedTrace.Entity ~= bKeypads.FakeAngles.Keypad then
					bKeypads.FakeAngles.Unlock = bKeypads.FakeAngles.Unmutated
				end
			end

			return bKeypads.FakeAngles.CalcViewStruct
		end
	end,

	CalcViewModelView = function(Weapon, ViewModel, OldEyePos, OldEyeAng)
		if not IsValid(Weapon) then return end
		if bKeypads.FakeAngles.Keypad and bKeypads.FakeAngles.Unmutated and bKeypads.FakeAngles.CalcViewStruct then
			local EyePos, EyeAng = bKeypads.FakeAngles.CalcViewStruct.origin, bKeypads.FakeAngles.CalcViewStruct.angles

			local vm_origin, vm_angles = EyePos, EyeAng

			local func = Weapon.GetViewModelPosition
			if func then
				local pos, ang = func(Weapon, EyePos*1, EyeAng*1)
				vm_origin = pos or vm_origin
				vm_angles = ang or vm_angles
			end

			func = Weapon.CalcViewModelView
			if func then
				local pos, ang = func(Weapon, ViewModel, OldEyePos*1, OldEyeAng*1, EyePos*1, EyeAng*1)
				vm_origin = pos or vm_origin
				vm_angles = ang or vm_angles
			end

			return vm_origin, vm_angles
		end
	end,

	CreateMove = function(cmd)
		if bKeypads.FakeAngles.Unlock then
			cmd:SetViewAngles(bKeypads.FakeAngles.Unlock)

			bKeypads.FakeAngles.Unlock = nil
			bKeypads.FakeAngles.Unmutated = nil
			bKeypads.FakeAngles.Keypad = nil

			return
		end

		-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : 120 a 200 Ko/s de dechets, la trace de visee
		-- (GetEyeTrace) faite a chaque commande, partout sur la carte. La condition ci-dessous exige que
		-- le keypad vise soit aussi l'entite a utiliser (GetUseEntity) : il est donc a portee de la touche
		-- Utiliser. S'il n'y a aucun keypad a moins de PROCHE_KEYPAD de l'oeil (bien au-dela de cette
		-- portee), la condition est forcement fausse : on passe directement a la suite, sans trace.
		-- Meme resultat. (1re version du 30/10 : GetUseEntity() en pre-filtre ; cote client il relance
		-- toute la recherche d'objet (GAMEMODE:FindUseEntity) a chaque appel : plus cher que la trace.)
		if bKeypads.Settings:Get("pin_input_mode") == "look" and bKeypads.FakeAngles.KeypadProche() then
			local ply = LocalPlayer()
			local wep = ply:GetActiveWeapon()
			local tr = ply:GetEyeTrace()
			if
				tr.Hit and IsValid(tr.Entity) and tr.Entity.bKeypad and ply:GetUseEntity() == tr.Entity and tr.Entity:GetAuthMode() == bKeypads.AUTH_MODE.PIN and
				bit.band(cmd:GetButtons(), CMD_BTN_MASK) == 0 and
				ply:GetViewEntity() == ply and
				(not IsValid(wep) or (wep:GetClass() ~= "gmod_tool" and not IsGun(wep))) and
				cmd:GetForwardMove() == 0 and cmd:GetSideMove() == 0 and cmd:GetUpMove() == 0 and
				ply:GetVelocity():IsZero() and
				tr.Entity:GetVelocity():IsZero()
			then
				bKeypads.FakeAngles.Keypad = tr.Entity

				local MutatedAngles = (tr.Entity:LocalToWorld(tr.Entity:OBBCenter()) - ply:EyePos()):Angle()

				if not bKeypads.FakeAngles.Unmutated then
					bKeypads.FakeAngles.Unmutated = cmd:GetViewAngles()
				else
					bKeypads.FakeAngles.Unmutated = bKeypads.FakeAngles.Unmutated + (cmd:GetViewAngles() - MutatedAngles)
				end

				bKeypads.FakeAngles.Unmutated:Normalize()

				cmd:SetViewAngles(MutatedAngles)

				return
			end
		end

		if bKeypads.FakeAngles.Unmutated then
			cmd:SetViewAngles(bKeypads.FakeAngles.Unmutated)
		end
		bKeypads.FakeAngles.Unmutated = nil
		bKeypads.FakeAngles.Keypad = nil
	end
}

local function loadFakeAngles()
	hook.Add("CalcView", "bKeypads.Anticheat.CalcView", bKeypads.FakeAngles.CalcView)
	hook.Add("CalcViewModelView", "bKeypads.Anticheat.CalcViewModelView", bKeypads.FakeAngles.CalcViewModelView)
	hook.Add("CreateMove", "bKeypads.Anticheat.CreateMove", bKeypads.FakeAngles.CreateMove)
end

local function unloadFakeAngles()
	hook.Remove("CalcView", "bKeypads.Anticheat.CalcView")
	hook.Remove("CalcViewModelView", "bKeypads.Anticheat.CalcViewModelView")
	hook.Remove("CreateMove", "bKeypads.Anticheat.CreateMove")
end

local function initFakeAngles()
	if bKeypads.Config.DisablePINKeypadFakeAngles then
		unloadFakeAngles()
	else
		loadFakeAngles()
	end
end

hook.Add("bKeypads.ConfigUpdated", "bKeypads.Anticheat", initFakeAngles)
initFakeAngles()
