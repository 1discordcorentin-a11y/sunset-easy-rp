-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/entities/mkguns_cashregister/cl_init.lua
include("shared.lua")

function ENT:Draw()

    self:DrawModel()

    local pLocal = LocalPlayer()
    if pLocal:GetPos():DistToSqr(self:GetPos()) > MKGunS.Config.Distance3D2D then return end

    local tConfig = MKGunS.Config.CashRegisterConfig
    local bIsSeller = tConfig.bAccessTeams[team.GetName(pLocal:Team())]

    -- Panneau flottant face au joueur
    local angDraw = Angle(0, pLocal:EyeAngles().y - 90, 90)
    local vecPos = self:GetPos() + self:OBBCenter() + Vector(0, 0, 22)

    local fTitle = MKGunS:Font3D2D("Bold", 40)
    local fSub = MKGunS:Font3D2D("Medium", 26)

    cam.Start3D2D(vecPos, angDraw, 0.08)

        draw.SimpleTextOutlined("Caisse enregistreuse", fTitle, 0, -20, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

        local sSub = bIsSeller and "[E] Passer une commande" or "Réservée au vendeur d'armes"
        local cSub = bIsSeller and MKGunS:GetColor("yellow_bg1") or MKGunS:GetColor("gray_bg1")
        draw.SimpleTextOutlined(sSub, fSub, 0, 18, cSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

    cam.End3D2D()

end

