-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/entities/mkguns_vendingmachine/cl_init.lua
include("shared.lua")

local iCooldown = 0
function ENT:Draw()

    self:DrawModel()
    local tConfig = MKGunS.Config.VendingMachineConfig

    local vecPos, angPos = self:GetPos(), self:GetAngles()
    if LocalPlayer():GetPos():DistToSqr(vecPos) > MKGunS.Config.Distance3D2D then return end

    local tAngButtons = tConfig.tAngButtons

    angPos:RotateAroundAxis(angPos:Forward(), tAngButtons.iForward)
    angPos:RotateAroundAxis(angPos:Right(), tAngButtons.iRight)
    angPos:RotateAroundAxis(angPos:Up(), tAngButtons.iUp)

    -- Invariants calculés une seule fois par frame (au lieu d'une fois par bouton)
    local pLocal = LocalPlayer()
    local bIsGunJob = tConfig.bAccessTeams[team.GetName(pLocal:Team())]
    local fBoldFont = MKGunS:Font3D2D("Bold", 30)
    local cYellow1, cYellow2 = MKGunS:GetColor("yellow_bg1"), MKGunS:GetColor("yellow_bg2")

    -- Cache des prix remisés formatés (reconstruit uniquement si le usergroup change)
    -- Clé du cache : le grade SAM et le VIP (à part depuis le 14/12/2026, addon sunseteasy_vip)
    local sCle = pLocal:GetUserGroup() .. "|" .. (SunsetVIP and SunsetVIP.Grade(pLocal) or "")
    if self.sCachedGroup ~= sCle then
        self.tCachedPrices = {}
        for i, t in ipairs(tConfig.tButtons) do
            if t.iPrice then
                self.tCachedPrices[i] = DarkRP.formatMoney(MKGunS:GetDiscountPrice(pLocal, t.iPrice))
            end
        end
        self.sCachedGroup = sCle
    end
    local tCachedPrices = self.tCachedPrices

    -- Initiliaze the 3D2D
    local tPosButtons = tConfig.tPosButtons
	w3d.Start3D2D(vecPos + angPos:Up() * tPosButtons.iUp + angPos:Forward() * tPosButtons.iForward + angPos:Right() * tPosButtons.iRight, angPos, .1, 500 ^ 2)

        for i, t in ipairs(tConfig.tButtons) do

            local x, y = t.iButtonPosX, t.iButtonPosY
            local w, h = t.iButtonSizeX, t.iButtonSizeY

            local bNoButton = t.bNoButton

            w3d.Create("DButton", ("MKGunS:VendingMachine:Button:%i"):format(i), x, y, w, h, function()

                if bNoButton then return end

                if iCooldown > CurTime() then return end
                iCooldown = CurTime() + 1

                local tAccessTeams = tConfig.bAccessTeams
                if not tAccessTeams[team.GetName(LocalPlayer():Team())] then notification.AddLegacy("Vous n'avez pas les permissions requises pour faire cette action", 1, 5) return end

                net.Start("MKGunS:ActionsEntities")
                    net.WriteUInt(1, 8)
                    net.WriteEntity(self)
                    net.WriteUInt(i, 8)
                net.SendToServer()

            end, function(x, y, w, h, bHovered)

                if not bNoButton then draw.RoundedBox(0, x, y, w, h, (bHovered and cYellow1 or cYellow2)) end

                local sText = t.sText
                if not bNoButton and bIsGunJob then
                    sText = ("%s (%s)"):format(t.sText, tCachedPrices[i])
                end

                draw.SimpleText(sText, fBoldFont, x + w / 2, y + h / 2, (bNoButton and color_white or color_black), 1, 1)

            end, bNoButton)

        end

    w3d.End3D2D()

end
