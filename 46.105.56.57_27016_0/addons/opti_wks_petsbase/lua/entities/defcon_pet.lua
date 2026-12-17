-- oink.industries
-- lua source: addons/opti_wks_petsbase/lua/entities/defcon_pet.lua
local CurTime = CurTime
local RealTime = RealTime
local FrameTime = FrameTime
local LocalToWorld = LocalToWorld
local math = math
local Angle = Angle
local Vector = Vector
local util = util
local LerpAngle = LerpAngle
local LerpVector = LerpVector
local Lerp = Lerp
local IsValid = IsValid

local followRotation = CreateClientConVar( "pet_follow_rotation", 0)

AddCSLuaFile()

ENT.Type	= "anim"
ENT.PrintName	= "A pet"
ENT.Category	= "Defcon Entities"

ENT.Spawnable = false
ENT.AdminOnly = true

if SERVER then return end

function ENT:Initialize()
	self:SetSequence( "idle" )

	self.localPlayer = LocalPlayer() -- yeee cache
end

local traceMin, traceMax = Vector(-10, -10, 0), Vector(10, 10, 10)

function ENT:IsFlying()
	return self.RandomState and self.RandomState == "Fly" and self.DPetTable.Sequences.Fly
end

function ENT:DoFunny()
	local ft = FrameTime()

	local tbl = self.DPetTable
	local realTime = RealTime()

	local curPos = self:GetPos()
	if not self.Funny then
		self.Funny = {
			What = tbl.Funny[math.random(1, #tbl.Funny)],
			Start = realTime,
			End = realTime + math.random(5, 10),
			RememberPosition = curPos,
			RememberOwnerPosition = self.Owner:GetPos()
		}

		self:SetCycle(0)

		return
	end

	if realTime >= self.Funny.End or self.Funny.RememberOwnerPosition != self.Owner:GetPos() then
		self.Funny = nil
		self.AddAngle = nil
		
		return
	end

	if tbl.GroundCheck then
		if self.Funny.What == DPets.Funny.Jumping then
			self.Funny.Jump = self.Funny.Jump and self.Funny.Jump + ft * 5 or 0

			local oldZ = curPos.z
			local sin = math.abs(math.sin(self.Funny.Jump))
			curPos.z = self.Funny.RememberPosition.z + sin * 20

			local seqData = tbl.Sequences.Jump
			self:SetSequence(seqData.Name)

			if curPos.z > oldZ then
				self:SetCycle(sin/2)
			else
				self:SetCycle(.5 + (.5 - sin/2))
			end

			self:SetPos(curPos)
		elseif self.Funny.What == DPets.Funny.Spinning then
			self:SetPos(self.Funny.RememberPosition + Vector(math.sin(realTime*10), math.cos(realTime*10)))

			local seqData = tbl.Sequences.Idle[1]
			self:SetSequence(seqData.Name)
			self:SetCycle(0)
		elseif self.Funny.What == DPets.Funny.RunningAround then
			self.Funny.Walkaround = math.Remap(realTime, self.Funny.Start or 0, self.Funny.End, 0, .76)
			self:SetPos(LerpVector(ft*2, curPos, self:GetOwnerOrigin() + Vector(math.sin(self.Funny.Walkaround*10)*50, math.cos(self.Funny.Walkaround*10)*50)))

			local seqData = tbl.Sequences.Walk
			self:SetSequence(seqData.Name)

			self:SetCycle((self:GetCycle() + ft * seqData.Speed) % 1)
		end
	else
		if self.Funny.What == DPets.Funny.Jumping then
			self.Funny.Jump = self.Funny.Jump and self.Funny.Jump + ft * 5 or 0

			local oldZ = curPos.z
			local sin = math.sin(self.Funny.Jump)
			curPos.z = self.Funny.RememberPosition.z + sin * 10

			self:SetPos(curPos)
		elseif self.Funny.What == DPets.Funny.Spinning then
			self.AddAngle = (self.AddAngle or Angle()) + Angle(math.sin(realTime), math.cos(realTime), -math.cos(realTime)) * ft * 100
		elseif self.Funny.What == DPets.Funny.RunningAround then
			self.Funny.Walkaround = math.Remap(realTime, self.Funny.Start or 0, self.Funny.End, 0, 1)
			self:SetPos(LerpVector(ft*2, curPos, self:GetOwnerOrigin() + Vector(math.sin(self.Funny.Walkaround*10)*50, math.cos(self.Funny.Walkaround*10)*50, math.cos(self.Funny.Walkaround*20)*10)))

			local seqData = self:IsFlying() or tbl.Sequences.Walk
			self:SetSequence(seqData.Name)

			self:SetCycle((self:GetCycle() + ft * seqData.Speed) % 1)
		end
	end
end

function ENT:DoIdle()
	local ft = FrameTime()
	local realTime = RealTime()
	local tbl = self.DPetTable

	if not self.PlayingIdle then
		local seqData = self:IsFlying() or tbl.Sequences.Idle[math.random(1, #tbl.Sequences.Idle)]

		seqData = table.Copy(seqData)
		seqData.End = realTime + (seqData.Length or 5)
		self.PlayingIdle = seqData
	end

	if not self.PlayingIdle.End or realTime >= self.PlayingIdle.End then self.PlayingIdle = nil return end

	self:SetSequence(self.PlayingIdle.Name)
	self:SetCycle((self:GetCycle() + ft * self.PlayingIdle.Speed) % 1)
end

function ENT:GetOwnerOrigin()
	local tbl = self.DPetTable -- meme reference que DPets.List[self.DPetClass], sans le lookup
	if tbl.GroundCheck then
		return self.Owner:GetPos()
	else
		local v = tbl.Offset
		return self.Owner:GetPos() + vector_up * v.z
	end
end

local pi = math.pi
local SIM_DIST_SQR = 2000 * 2000 -- au-dela, le pet est fige sur l'owner: aucune trace ni simulation
function ENT:Think()
	local ft = FrameTime()
	local owner = self.Owner

	if not IsValid(owner) then
		self:Remove()

		return
	end

	if not owner:Alive() then
		self:SetNoDraw(true)

		return
	else
		self:SetNoDraw(false)
	end

	-- Optimisation 100 joueurs: un pet existe cote client pour CHAQUE joueur,
	-- et chaque Think fait 3 traces. Pour les pets dont l'owner est loin du
	-- joueur local (souvent invisibles), on coupe la simulation et on ralentit
	-- le Think a ~3x/sec. Sinon: 3 traces/frame x ~100 pets, gaspillees.
	local ownerRoot = owner:GetPos()
	if self.localPlayer:GetPos():DistToSqr(ownerRoot) > SIM_DIST_SQR then
		self:SetPos(ownerRoot) -- reste colle a l'owner pour eviter un "pop" au retour en vue
		self:SetNextClientThink(CurTime() + 0.3)

		return true
	end

	local tbl = self.DPetTable
	if not tbl then self:Remove() return end
		
	local oldPos = self:GetPos()
	local ownerPos = ownerRoot + vector_up*3

	local offset = tbl.Offset
	local wPos, wAng = LocalToWorld(offset, angle_zero, ownerPos, Angle(0, (self.Owner == self.localPlayer and followRotation:GetBool()) and owner:GetAngles().y or 0))--owner:LocalToWorld(offset)

	local tr = util.TraceHull({
		mins = traceMin,
		maxs = traceMax,
		start = self:GetOwnerOrigin(),
		endpos = wPos,
		filter = owner,

		mask = MASK_NPCSOLID,
		collisiongroup = COLLISION_GROUP_PLAYER
	})

	local tr2
	if tbl.GroundCheck then
		tr2 = util.TraceHull({
			mins = traceMin,
			maxs = traceMax,
			start = tr.HitPos + vector_up*30,
			endpos = LerpVector(ft * tbl.FollowSpeed, oldPos, tr.HitPos - vector_up*500),
			filter = owner,

			mask = MASK_NPCSOLID,
			collisiongroup = COLLISION_GROUP_PLAYER
		})
	else
		tr2 = util.TraceHull({
			mins = traceMin,
			maxs = traceMax,
			start = tr.HitPos + vector_up*10,
			endpos = LerpVector(ft * tbl.FollowSpeed, oldPos, tr.HitPos - vector_up*10),
			filter = owner,

			mask = MASK_NPCSOLID,
			collisiongroup = COLLISION_GROUP_PLAYER
		})
	end

	local waterCheckOrigin = Vector(tr2.HitPos.x, tr2.HitPos.y, ownerPos.z)
	local waterTr = util.TraceLine({
		start = waterCheckOrigin + vector_up*500,
		endpos = waterCheckOrigin - vector_up*500,
		filter = owner,

		mask = MASK_WATER,
		collisiongroup = COLLISION_GROUP_PLAYER
	})


	local onWater = false
	if not self.Funny then
		if waterTr.Hit and tr2.HitPos.z < waterTr.HitPos.z then
			tr2.HitPos.z = waterTr.HitPos.z - (tbl.Sequences.Water and 25 or 5)

			onWater = true
		end
		self:SetPos(tr2.HitPos)

		if owner:KeyPressed(IN_JUMP) and not self.Jumping and tbl.GroundCheck and not onWater then
			self.Jumping = {}
			self.Jumping.Value = 0
			self.Jumping.RememberPosition = tr2.HitPos
		end

		if self.Jumping then
			self.Jumping.Value = self.Jumping.Value + ft * 5 
			
			if self.Jumping.Value > pi then
				self.Jumping = nil
			else
				local curPos = tr2.HitPos

				local oldZ = curPos.z
				local sin = math.abs(math.sin(self.Jumping.Value))
				curPos.z = self.Jumping.RememberPosition.z + sin * 20

				local seqData = tbl.Sequences.Jump
				self:SetSequence(seqData.Name)

				if curPos.z > oldZ then
					self:SetCycle(sin/2)
				else
					self:SetCycle(.5 + (.5 - sin/2))
				end

				self:SetPos(curPos)
			end
		end
	end

	local realTime = RealTime()

	local newPos = self:GetPos()
	local diff = newPos - owner:GetShootPos()
	local isLookingAt = owner:GetAimVector():Dot(diff) / diff:Length() >= .95

	local posDiff = newPos - oldPos

	local walkDirection = posDiff:Angle()
	
	if posDiff:Length() > .1 then
		walkDirection.x, walkDirection.z = 0, 0
		self.WalkAngle = walkDirection

		isLookingAt = false -- so it won't look at owner while running

		self.LastMove = realTime
	else
		if isLookingAt then
			local ang = (ownerPos - newPos):Angle()
			ang.x, ang.z = 0, 0

			self.LookAngle = ang
		end

		self.LastStand = realTime
	end

	if not self.LastMove or realTime - self.LastMove >= DPets.AFKtime then
		if not self.Jumping then
			if DPets.ConVars.DisableRandomIdle:GetBool() then
				local seqData = self:IsFlying() or tbl.Sequences.Idle[1]
				self:SetSequence(seqData.Name)

				self:SetCycle((self:GetCycle() + ft * seqData.Speed) % 1)
			else
				if self.RandomStateSet and realTime - self.RandomStateSet >= 5 then
					self.RandomState = nil
					self.RandomStateSet = nil

					local data = tbl.RandomGround.Grounded
					tbl.Offset = data.Offset
					tbl.FollowSpeed = data.FollowSpeed
				end
				if tbl.Funny and not self.PlayingIdle then
					if self.Funny or math.random(100) <= 2 then
						self:DoFunny()
					else
						self:DoIdle()
						isLookingAt = false
					end
				else
					self:DoIdle()
					isLookingAt = false
				end
			end
		end
		self.RunSeq = nil
	elseif self.LastMove and realTime - self.LastMove == 0 then
		if not self.Jumping then
			if (realTime - (self.LastStand or realTime)) >= 2 and not self.RunSeq then
				if tbl.Sequences.Run[1] then
					self.RunSeq = DPets.ConVars.DisableRandomIdle:GetBool() and tbl.Sequences.Run[1] or tbl.Sequences.Run[math.random(1,#tbl.Sequences.Run)]
				else
					self.RunSeq = tbl.Sequences.Run
				end

				if tbl.RandomGround then
					local data, key = table.Random(tbl.RandomGround)

					self.RandomState = key
					self.RandomStateSet = realTime
					tbl.GroundCheck = key == "Grounded"
					tbl.Offset = data.Offset
					tbl.FollowSpeed = data.FollowSpeed
				end
			end

			local seqData = self:IsFlying() or (onWater and not tr2.Hit and tbl.Sequences.Water) or ((not tr2.Hit and not onWater) and tbl.GroundCheck) and (tbl.Sequences.Jump) or (self.RunSeq or tbl.Sequences.Walk)
			self:SetSequence(seqData.Name)

			if (tr2.Hit or onWater) or not tbl.GroundCheck then
				self:SetCycle((self:GetCycle() + ft * seqData.Speed) % 1)
			else
				self:SetCycle(Lerp(ft * 2, self:GetCycle(), tbl.Sequences.Jump.Grounded))
			end
		end
	else
		if not self.Jumping then
			self.PlayingIdle = nil
			self.Funny = nil
			self.AddAngle = nil

			local seqData = self:IsFlying() or tbl.Sequences.Idle[1]
			self:SetSequence(seqData.Name)

			self:SetCycle((self:GetCycle() + ft * seqData.Speed) % 1)
		end
		self.RunSeq = nil
	end

	if self.Funny then
		newPos = self:GetPos()
		posDiff = newPos - oldPos

		walkDirection = posDiff:Angle()

		walkDirection.x, walkDirection.z = 0, 0
		self.WalkAngle = walkDirection

		isLookingAt = false
	end

	self:SetAngles(LerpAngle(ft * 20, self:GetAngles(), self.AddAngle or isLookingAt and self.LookAngle or self.WalkAngle or angle_zero))
end
