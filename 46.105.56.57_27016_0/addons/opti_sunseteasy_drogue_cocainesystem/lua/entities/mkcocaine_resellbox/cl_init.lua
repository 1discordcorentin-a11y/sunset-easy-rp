-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/entities/mkcocaine_resellbox/cl_init.lua
include("shared.lua")

function ENT:Draw()

    self:DrawModel()

    local vecPos, angPos = self:GetPos(), self:GetAngles()
    if LocalPlayer():GetPos():DistToSqr(vecPos) > MKCocaine.Config.DistanceCocaineTablet then return end

    angPos:RotateAroundAxis(angPos:Up(), 90)
    angPos:RotateAroundAxis(angPos:Forward(), 0)

    local iCocaineAmount = math.Round(self:GetCocaineAmount(), 2)
    w3d.Start3D2D(vecPos + angPos:Up() * 4.8 + angPos:Forward() * -8 + angPos:Right() * 0, angPos, 0.05, 500 ^ 2)

        draw.RoundedBox(0, 0, 0, 400, 200, MKCocaine:GetColor("blue_bg1"))
        draw.SimpleText(("%s kg"):format(iCocaineAmount), MKCocaine:Font3D2D("Bold", 90), 200, 100, MKCocaine:GetColor("white"), 1, 1)

    w3d.End3D2D()

end
