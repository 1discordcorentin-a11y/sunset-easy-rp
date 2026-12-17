-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_methsystem/lua/entities/mkmeth_resellbox/cl_init.lua
include("shared.lua")

function ENT:Draw()

    self:DrawModel()

    local vecPos, angPos = self:GetPos(), self:GetAngles()
    if LocalPlayer():GetPos():DistToSqr(vecPos) > MKMeth.Config.DistanceMethTablet then return end

    angPos:RotateAroundAxis(angPos:Up(), 0)
    angPos:RotateAroundAxis(angPos:Forward(), 0)

    local iMethAmount = math.Round(self:GetMethAmount(), 2)
    w3d.Start3D2D(vecPos + angPos:Up() * 14.3 + angPos:Forward() * -10 + angPos:Right() * -5.5, angPos, 0.05, 500 ^ 2)

        draw.RoundedBox(0, 0, 0, 400, 200, MKMeth:GetColor("blue_bg1"))
        draw.SimpleText(("%s kg"):format(iMethAmount), MKMeth:Font3D2D("Bold", 90), 200, 100, MKMeth:GetColor("white"), 1, 1)

    w3d.End3D2D()

end
