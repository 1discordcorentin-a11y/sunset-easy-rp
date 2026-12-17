-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_weedsystem/lua/entities/mkweed_resellbox/cl_init.lua
include("shared.lua")

function ENT:Draw()

    self:DrawModel()

    local vecPos, angPos = self:GetPos(), self:GetAngles()
    if LocalPlayer():GetPos():DistToSqr(vecPos) > MKWeed.Config.DistanceWeedTablet then return end

    -- Skip the 3D2D pass when the box is behind the camera
    if (vecPos - EyePos()):Dot(EyeAngles():Forward()) < 0 then return end

    angPos:RotateAroundAxis(angPos:Up(), 90)
    angPos:RotateAroundAxis(angPos:Forward(), 0)

    local iWeedAmount = math.Round(self:GetWeedAmount(), 2)
    w3d.Start3D2D(vecPos + angPos:Up() * 6.5 + angPos:Forward() * -10 + angPos:Right() * -5.5, angPos, 0.05, 500 ^ 2)

        draw.RoundedBox(0, 0, 0, 400, 200, MKWeed:GetColor("blue_bg1"))
        draw.SimpleText(("%s kg"):format(iWeedAmount), MKWeed:Font3D2D("Bold", 90), 200, 100, MKWeed:GetColor("white"), 1, 1)

    w3d.End3D2D()

end
