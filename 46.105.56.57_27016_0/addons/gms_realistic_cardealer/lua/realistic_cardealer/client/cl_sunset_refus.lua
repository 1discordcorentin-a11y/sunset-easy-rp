-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/client/cl_sunset_refus.lua
--[[
    SUNSET 02/10/2026 - Pop-up "rangement impossible"

    Quand le serveur refuse de ranger un vehicule parce qu'il est trop loin du
    garage, en panne ou non (server/sv_sunset_remorquage.lua), le joueur recoit
    une fenetre au milieu de l'ecran au lieu d'une notification, qui passait
    inapercue : distance, mecaniciens en service, compte a rebours du remorquage
    et quoi faire.

    Lua pur (kit SunsetUI de opti_lib_sunsetlibrary) : pas de DHTML, donc sans
    risque pour les clients 32 bits. SunsetUI est lu a l'ouverture (il se charge
    apres le concessionnaire). Repli sur Derma_Message si le kit manque.
    Entree / Espace / Echap / clic a cote : ferme.
]]--

local UNITE_EN_M = 0.01905   -- 1 unite Source ~ 1,9 cm

local function Distance(iUnites)
    local m = (iUnites or 0) * UNITE_EN_M
    if m >= 1000 then return (string.gsub(("%.1f km"):format(m / 1000), "%.", ",")) end
    return math.Round(m) .. " m"
end

local function Duree(fSec)
    local i = math.max(0, math.floor(fSec))
    if i >= 60 then return ("%d min %02d s"):format(math.floor(i / 60), i % 60) end
    return i .. " s"
end

-- Textes du pop-up (separes du dessin : verifies par le banc de test)
--   t = { nom, panne, dist, max, mecanos, reste }  (distances en unites, reste en secondes)
-- Renvoie le titre, le paragraphe et les cases d'info { icone, etiquette, valeur, precision }
function RCD.SunsetTexteRefus(t)
    local tInfos = { { "map", "Distance", Distance(t.dist), "max " .. Distance(t.max) } }
    local sTitre, sTexte
    if not t.panne then
        sTitre = "Rangement impossible"
        sTexte = ("Ton véhicule est trop loin du garage. Ramène-le à moins de %s du concessionnaire pour pouvoir le ranger."):format(Distance(t.max))
    else
        sTitre = "Véhicule en panne"
        if t.mecanos > 0 then
            sTexte = "Il est en panne loin du garage : impossible de le ranger d'ici. Appelle un mécanicien depuis l'application Services de ton téléphone (en restant près du véhicule), ou répare-le toi-même avec un kit de réparation."
        else
            sTexte = "Il est en panne loin du garage et aucun mécanicien n'est en service. Répare-le toi-même avec un kit de réparation (en vente au garage), ou attends qu'il soit remorqué."
        end
        tInfos[2] = { "tool", "Mécaniciens", t.mecanos > 0 and (t.mecanos .. " en service") or "aucun", "" }
        tInfos[3] = { "clock", "Remorqué dans", "", "" } -- compte a rebours, mis a jour au dessin
    end
    return sTitre, sTexte, tInfos
end
RCD.SunsetDureeRefus = Duree

-- Triangle d'avertissement (ordre horaire : surface.DrawPoly ne dessine rien sinon)
local tTriangle = { {}, {}, {} }
local function Triangle(cx, cy, s, c)
    tTriangle[1].x, tTriangle[1].y = cx, cy - s * 0.46
    tTriangle[2].x, tTriangle[2].y = cx + s * 0.5, cy + s * 0.4
    tTriangle[3].x, tTriangle[3].y = cx - s * 0.5, cy + s * 0.4
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tTriangle)
end

function RCD.SunsetOuvrirRefus(t)
    local SUI = SunsetUI
    local sTitre, sTexte, tInfos = RCD.SunsetTexteRefus(t)
    surface.PlaySound("buttons/button10.wav")

    if IsValid(RCD.SunsetPopup) then RCD.SunsetPopup:Remove() end
    if not (SUI and SUI.CreateMenu and SUI.Font and SUI.Wrap) then
        Derma_Message(sTexte, sTitre, "J'ai compris")
        return
    end

    local C = SUI.Col
    local fFin = RealTime() + (t.reste or 0)
    local cAccent = t.panne and C.Red or C.Acc1
    local cBadge = SUI.Alpha(cAccent, 38)
    local cMilieu, cGauche, cDroite = C.Acc2, C.Acc1, C.Acc3   -- degrade des menus Sunset
    if t.panne then cMilieu, cGauche, cDroite = C.Red, C.Acc3, C.Red end
    local sSous = (t.nom and t.nom ~= "") and t.nom or "Concessionnaire"

    -- mise en page (pixels ecran)
    local W, pad = SUI.R(37), SUI.R(1.8)
    local fTitre, fSous, fTexte = SUI.Font("Bold", 1.3), SUI.Font("SemiBold", 0.78), SUI.Font("Medium", 0.9)
    local fEtiq, fValeur, fPrec = SUI.Font("SemiBold", 0.62), SUI.Font("Bold", 1.0), SUI.Font("SemiBold", 0.7)
    local tLignes = SUI.Wrap(sTexte, fTexte, W - pad * 2)
    surface.SetFont(fTexte)
    local _, iHT = surface.GetTextSize("Ag")
    local iPas = math.Round(iHT * 1.4)
    local hBadge, hInfo, hBouton = SUI.R(3.4), SUI.R(3.6), SUI.R(2.7)
    local yTexte = pad + hBadge + SUI.R(1.3)
    local yInfo = yTexte + #tLignes * iPas + SUI.R(1.0)
    local yBouton = yInfo + hInfo + SUI.R(1.5)
    local H = yBouton + hBouton + pad

    local vMenu, vWin = SUI.CreateMenu({ w = 37, h = H / SUI.R(1), bNotice = false })
    vWin:SetSize(W, H)
    vWin:Center()
    RCD.SunsetPopup = vMenu
    function vMenu:OnKeyCodePressed(iCode)
        if iCode == KEY_ENTER or iCode == KEY_PAD_ENTER or iCode == KEY_SPACE then self:Close() end
    end

    local vCorps = vWin:Add("DPanel")
    vCorps:SetPos(0, 0)
    vCorps:SetSize(W, H)
    vCorps:SetMouseInputEnabled(false)
    function vCorps:Paint(w, h)
        local r = vWin.iRadius or SUI.R(1.2)

        -- liseré de couleur en haut, decoupe dans l'arrondi de la fenetre (degrade fait
        -- a la main : SUI.Gradient a son propre stencil et effacerait la decoupe)
        local hs = SUI.R(0.32)
        SUI.ClipBegin(r, 0, 0, w, h)
        surface.SetDrawColor(cMilieu)
        surface.DrawRect(0, 0, w, hs)
        surface.SetMaterial(SUI.Mat.GradL)
        surface.SetDrawColor(cGauche)
        surface.DrawTexturedRect(0, 0, w, hs)
        surface.SetMaterial(SUI.Mat.GradR)
        surface.SetDrawColor(cDroite)
        surface.DrawTexturedRect(0, 0, w, hs)
        SUI.ClipEnd()

        -- pastille d'avertissement + titre
        draw.RoundedBox(hBadge / 2, pad, pad, hBadge, hBadge, cBadge)
        local cx, cy = pad + hBadge / 2, pad + hBadge / 2
        Triangle(cx, cy, hBadge * 0.5, cAccent)
        draw.SimpleText("!", fValeur, cx, cy + hBadge * 0.05, C.WinTop, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local xT = pad + hBadge + SUI.R(1)
        draw.SimpleText(SUI.Upper(sTitre), fTitre, xT, pad + hBadge * 0.36, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sSous, fSous, xT, pad + hBadge * 0.76, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- explication
        SUI.DrawLines(tLignes, fTexte, pad, yTexte, C.Silver, TEXT_ALIGN_LEFT, 1.4)

        -- cases d'info
        local n = #tInfos
        local iGap = SUI.R(0.7)
        local cw = math.floor((w - pad * 2 - iGap * (n - 1)) / n)
        local iIco = SUI.R(1.25)
        for i, info in ipairs(tInfos) do
            local x = pad + (i - 1) * (cw + iGap)
            SUI.BoxStroke(SUI.R(0.8), x, yInfo, cw, hInfo, C.CardO, C.StrokeO)
            SUI.DrawIcon(info[1], x + SUI.R(0.9), yInfo + (hInfo - iIco) / 2, iIco, cAccent)
            local xt = x + SUI.R(0.9) + iIco + SUI.R(0.7)
            draw.SimpleText(SUI.Ellipsis(SUI.Upper(info[2]), fEtiq, x + cw - xt - SUI.R(0.5)), fEtiq, xt, yInfo + hInfo * 0.32, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local sValeur = info[3]
            if info[1] == "clock" then
                local fReste = fFin - RealTime()
                sValeur = fReste > 0 and Duree(fReste) or "imminent"
            end
            local tw = SUI.TextSize(sValeur, fValeur)
            draw.SimpleText(sValeur, fValeur, xt, yInfo + hInfo * 0.66, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if info[4] ~= "" then
                draw.SimpleText(info[4], fPrec, xt + tw + SUI.R(0.4), yInfo + hInfo * 0.68, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    local vOk = vWin:Add("SUI.Button")
    vOk:SetLabel("J'ai compris")
    vOk:SetSize(SUI.R(11), hBouton)
    vOk:SetPos(W - pad - SUI.R(11), yBouton)
    function vOk:DoClick() vMenu:Close() end
end

net.Receive("RCD:Sunset:Refus", function()
    local t = {
        nom = net.ReadString(),
        panne = net.ReadBool(),
        dist = net.ReadUInt(16),
        max = net.ReadUInt(16),
        mecanos = net.ReadUInt(8),
        reste = net.ReadUInt(16),
    }
    RCD.SunsetOuvrirRefus(t)
end)

