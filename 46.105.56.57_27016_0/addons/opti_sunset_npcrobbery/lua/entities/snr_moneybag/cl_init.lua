-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/entities/snr_moneybag/cl_init.lua
include('shared.lua')

-- Font cached once instead of being rebuilt every frame
local fBagMoney

function ENT:Draw()

	self:DrawModel()

    local vecPos, vecPlayerPos = self:GetPos() + self:GetUp() * 10, LocalPlayer():GetPos()
	if vecPlayerPos:DistToSqr(vecPos) > 300 ^ 2 then return end

	fBagMoney = fBagMoney or Sunset:Font3D2D("Bold", 80)

	local angPos = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	cam.Start3D2D(vecPos, angPos, 0.05)
        draw.SimpleText(DarkRP.formatMoney(self:GetNWInt("SNR:BagMoney", 0)), fBagMoney, 0, 0, color_white, 1, 1)
	cam.End3D2D()

end
