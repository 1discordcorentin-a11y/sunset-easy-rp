-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/entities/mkentrep_panel/cl_init.lua
include("shared.lua")

ENT.iMenuId = ENT.iMenuId or 0
function ENT:Draw()
    
    self:DrawModel()

    local vecPos, angPos = self:GetPos(), self:GetAngles()
    if LocalPlayer():GetPos():DistToSqr(vecPos) > MKEntreP.Config.DistanceCocaineTablet then return end

    angPos:RotateAroundAxis(angPos:Up(), -90)
    angPos:RotateAroundAxis(angPos:Forward(), 180)

    w3d.Start3D2D(vecPos + angPos:Up() * 1.55 + angPos:Forward() * -11.8 + angPos:Right() * -11.85, angPos, 0.01, 300 ^ 2)
        MKEntreP:Show3D2DMenu(self.iMenuId, self)
    w3d.End3D2D()

end
