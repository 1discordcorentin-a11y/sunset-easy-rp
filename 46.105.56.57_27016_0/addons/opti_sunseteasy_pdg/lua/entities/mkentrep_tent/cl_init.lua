-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/entities/mkentrep_tent/cl_init.lua
include("shared.lua")

function ENT:Draw()
    
    self:DrawModel()

    local vecPos, angPos = self:GetPos(), self:GetAngles()
    local eBodyEntity, ePanelEntity = self:GetBodyEntity(), self:GetPanelEntity()

    if LocalPlayer():GetPos():DistToSqr(vecPos) > MKEntreP.Config.DistanceCocaineTablet then return end

    angPos:RotateAroundAxis(angPos:Up(), -90)
    angPos:RotateAroundAxis(angPos:Forward(), 90)
    
    local iTabletChoice = ePanelEntity:GetTabletChoice()

    if iTabletChoice ~= 0 then
        cam.Start3D2D(vecPos + angPos:Up() * 19 + angPos:Forward() * -60 + angPos:Right() * -10.50, angPos, 0.01)
            draw.RoundedBox(0, 0, 0, 1000, 500, MKEntreP:GetColor((iTabletChoice == 1 and "green_bg2" or "red_bg2")))
            draw.SimpleText((iTabletChoice == 1 and "Légal" or "Illégal"), MKEntreP:Font3D2D("Bold", 200), 500, 250, color_white, 1, 1)
        cam.End3D2D()
    end

    local vecBodyPos = eBodyEntity:GetPos() + eBodyEntity:GetUp() * 30
	local angBodyPos = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)

	cam.Start3D2D(vecBodyPos, angBodyPos, 0.05)
        draw.SimpleText((ePanelEntity:GetPanelName() or "Maxime"), MKEntreP:Font3D2D("Bold", 80), 0, 0, color_white, 1, 1)
	cam.End3D2D()

end
