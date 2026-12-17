-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/entities/mkguns_deliverycrate/cl_init.lua
include("shared.lua")

-- Le placement du papier se règle dans sh_config.lua :
-- MKGunS.Config.DeliveryConfig -> tPosPaper / tAngPaper / fScale

-- Feuille type "bordereau de livraison" jaune-orange : le blanc pur est à
-- proscrire en 3D2D (rendu fullbright, il éblouit et fait réagir
-- l'auto-exposition HDR de la map) — garder des valeurs modérées
local cPaper = Color(206, 165, 96)
local cShadow = Color(0, 0, 0, 70)
local cInk = Color(52, 36, 18)
local cInkLight = Color(115, 88, 52)
local cAccent = Color(150, 52, 22)

local iMaxLines = 12

function ENT:Draw()

    self:DrawModel()

    local pLocal = LocalPlayer()
    if pLocal:GetPos():DistToSqr(self:GetPos()) > MKGunS.Config.Distance3D2D then return end

    -- Contenu pas encore reçu : on le demande au serveur (avec throttle)
    local tContents = self.tContents
    if not tContents then

        if (self.iNextRequest or 0) < CurTime() then
            self.iNextRequest = CurTime() + 2
            net.Start("MKGunS:Register:CrateInfo")
                net.WriteEntity(self)
            net.SendToServer()
        end
        return

    end

    -- Placement envoyé par le serveur (réglable à chaud via "mkguns_reload"),
    -- avec la config locale en secours
    local tConfig = MKGunS.Config.DeliveryConfig
    local tPaper = self.tPaper
    local tPos = tPaper and tPaper.pos or tConfig.tPosPaper
    local tAng = tPaper and tPaper.ang or tConfig.tAngPaper
    local fScale = tPaper and tPaper.scale or tConfig.fScale

    local vecPaper = self:GetPos()
        + self:GetUp() * tPos.iUp
        + self:GetForward() * tPos.iForward
        + self:GetRight() * tPos.iRight

    local angPaper = self:GetAngles()
    angPaper:RotateAroundAxis(angPaper:Forward(), tAng.iForward)
    angPaper:RotateAroundAxis(angPaper:Right(), tAng.iRight)
    angPaper:RotateAroundAxis(angPaper:Up(), tAng.iUp)

    -- Lignes affichées (tronquées si la commande est très longue)
    local iShown = math.min(#tContents, iMaxLines)
    local iExtra = #tContents - iShown
    if iExtra > 0 then iShown = iShown - 1 end -- garde une ligne pour le "+ X autres"

    local fTitle = MKGunS:Font3D2D("Bold", 26)
    local fLine = MKGunS:Font3D2D("Medium", 24)
    local fFooter = MKGunS:Font3D2D("Medium", 18)

    local iW = 300
    local iH = 84 + (iShown + (iExtra > 0 and 1 or 0)) * 30 + 30
    local iX, iY = -iW / 2, -iH / 2

    cam.Start3D2D(vecPaper, angPaper, fScale)

        -- Papier avec ombre portée
        draw.RoundedBox(0, iX + 5, iY + 5, iW, iH, cShadow)
        draw.RoundedBox(2, iX, iY, iW, iH, cPaper)

        -- En-tête
        draw.SimpleText("BON DE LIVRAISON", fTitle, 0, iY + 24, cAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(cInkLight)
        surface.DrawRect(iX + 18, iY + 44, iW - 36, 1)

        -- Contenu
        local iLineY = iY + 62
        for i = 1, iShown do
            local t = tContents[i]
            draw.SimpleText(("%i x  %s"):format(t.q, t.n), fLine, iX + 20, iLineY, cInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            iLineY = iLineY + 30
        end
        if iExtra > 0 then
            draw.SimpleText(("+ %i autre(s) article(s)..."):format(iExtra + 1), fLine, iX + 20, iLineY, cInkLight, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            iLineY = iLineY + 30
        end

        -- Pied de page
        surface.SetDrawColor(cInkLight)
        surface.DrawRect(iX + 18, iH / 2 - 34, iW - 36, 1)
        draw.SimpleText("Appuyez sur [E] pour tout récupérer", fFooter, 0, iH / 2 - 18, cInkLight, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    cam.End3D2D()

end

