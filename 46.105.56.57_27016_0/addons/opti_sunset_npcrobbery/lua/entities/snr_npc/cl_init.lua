-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/entities/snr_npc/cl_init.lua
include('shared.lua')

-- Font cached once instead of being rebuilt every frame
local fNPCName

function ENT:Draw()

	self:DrawModel()

	local vecPos = self:GetPos()
    if vecPos:DistToSqr(LocalPlayer():GetPos()) > SNR.Config.Distance3D2D then return end

	fNPCName = fNPCName or Sunset:Font3D2D(30, nil)

	local angPos = self:GetAngles()
	angPos:RotateAroundAxis(angPos:Forward(), 90)
	angPos:RotateAroundAxis(angPos:Right(), -90)

	local vecPlayerPos = LocalPlayer():GetPos()
	local vecPlayerPosX = vecPlayerPos.x
	local vecPlayerPosY = vecPlayerPos.y

	local vecNPCPos = self:GetPos()
	local vecNPCPosX = vecNPCPos.x
	local vecNPCPosY = vecNPCPos.y

	local angCursor = math.fmod(math.atan2(vecPlayerPosY - vecNPCPosY, vecPlayerPosX - vecNPCPosX), math.pi * 2) --whoever set the angle of the ply -180 to set the text angle is a fucking idiot
	local angCursorD = Angle(0, math.deg(angCursor), 0)
	angCursorD:RotateAroundAxis(angCursorD:Forward(), 90)
	angCursorD:RotateAroundAxis(angCursorD:Right(), -90)

	local angRight = angPos:Right()
	angRight:Mul(-80)
	vecPos:Add(angRight)

	local sName = self:GetNWString("SNR:NPCName")

	surface.SetFont(fNPCName)
	local iWeigth = surface.GetTextSize(sName)

	cam.Start3D2D(vecPos, angCursorD, .1)

		draw.RoundedBox(8, -iWeigth/2 - 15, -10, iWeigth + 30, 50, Sunset:GetColor("black_bg1"))
		draw.DrawText(sName, fNPCName, 0, 0, color_white, 1)

	cam.End3D2D()

end
