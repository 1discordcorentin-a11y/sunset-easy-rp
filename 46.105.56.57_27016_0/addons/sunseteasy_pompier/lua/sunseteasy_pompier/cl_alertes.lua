-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/cl_alertes.lua
--[[
    SunsetEasyRP - Pompiers
    Client : alertes des pompiers (repere GPS a l'ecran)

    Le serveur n'envoie les alertes qu'aux pompiers. Pour chaque incendie en
    cours : un repere (flamme, cause, distance) au-dessus du lieu, colle au bord
    de l'ecran avec une fleche quand le lieu est hors champ ou derriere soi. Il
    disparait une fois sur place (Config.AlertHideDistance). A l'arrivee d'une
    alerte : sonnerie, bandeau en haut de l'ecran et ligne dans le chat. Un
    mega-feu a son propre bandeau (rouge, "INCENDIE MAJEUR") et une sirene.

    SunsetPompier.DrawMarker sert aussi aux points des rondes de prevention.
]]--

local C = SunsetPompier.Config

local tAlerts = {}          -- [id] = { pos, cause }
local tBanner, fBannerUntil = nil, 0

local matIcon = Material("sunseteasy_pompier/alerte_feu_v2.png", "smooth mips")

-- Polices Montserrat du HUD du serveur (lib Sunset si presente, sinon equivalent local),
-- tailles donnees pour un ecran de 1920 de large
local tPolices = {}
function SunsetPompier.Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetPompier_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetPompier:Polices", function() tPolices = {} end)
function SunsetPompier.X(v) return math.Round(v / 1920 * ScrW()) end

surface.CreateFont("SunsetPompier.Alerte", { font = "Roboto", size = 24, weight = 800, extended = true })
surface.CreateFont("SunsetPompier.AlerteInfo", { font = "Roboto", size = 17, weight = 600, extended = true })

local K = C.Couleurs
local colOrange = K.Orange
local colRouge = K.Rouge
local SND_MEGA = "ambient/alarms/klaxon1.wav"
local colText, colShadow = Color(K.Texte.r, K.Texte.g, K.Texte.b), Color(0, 0, 0)

local math_sqrt, math_abs, math_min, math_max, math_sin, math_cos, math_atan2 =
    math.sqrt, math.abs, math.min, math.max, math.sin, math.cos, math.atan2

local function Meters(fUnits)
    return math.floor(fUnits * 0.01905 + 0.5)
end

local function ReadAlert()
    local id, vPos, sCause, bMega = net.ReadUInt(32), net.ReadVector(), net.ReadString(), net.ReadBool()
    local fAge = net.ReadFloat()
    return id, { pos = vPos, cause = sCause ~= "" and sCause or "Incendie", mega = bMega, debut = CurTime() - fAge }
end

net.Receive("SunsetPompier:Alerte", function()
    local iType = net.ReadUInt(2)
    if iType == 0 then
        local id, t = ReadAlert()
        tAlerts[id] = t
        t.recu = CurTime()
        tBanner, fBannerUntil = t, CurTime() + (t.mega and 12 or 7)
        surface.PlaySound(t.mega and SND_MEGA or C.AlertSound)
        local lp = LocalPlayer()
        local sDist = IsValid(lp) and (" à " .. Meters(lp:GetPos():Distance(t.pos)) .. " m") or ""
        chat.AddText(t.mega and colRouge or colOrange, "[Pompiers] ", color_white,
            (t.mega and "Alerte générale, toutes les équipes : " or "Alerte : ") .. t.cause .. sDist .. ". Suivez le repère à l'écran.")
    elseif iType == 1 then
        local id = net.ReadUInt(32)
        if tBanner and tBanner == tAlerts[id] then fBannerUntil = 0 end
        tAlerts[id] = nil
    else
        tAlerts = {}
        fBannerUntil = 0
        for _ = 1, net.ReadUInt(8) do
            local id, t = ReadAlert()
            tAlerts[id] = t
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
local vLift = Vector(0, 0, 70)
local tArrow = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function DrawArrow(x, y, fAng, fSize)
    local c, s = math_cos(fAng), math_sin(fAng)
    local function P(t, fx, fy)
        t.x, t.y = x + fx * c - fy * s, y + fx * s + fy * c
    end
    P(tArrow[1], fSize, 0)
    P(tArrow[2], -fSize * 0.6, fSize * 0.75)
    P(tArrow[3], -fSize * 0.6, -fSize * 0.75)
    draw.NoTexture()
    surface.DrawPoly(tArrow)
end

-- Repere GPS : icone au-dessus de vPos (ou au bord de l'ecran avec une fleche
-- si le lieu est hors champ), titre et distance en dessous
function SunsetPompier.DrawMarker(vPos, sTitre, fDist, mIcon, colAccent, fPulse, fLift)
    local w, h = ScrW(), ScrH()
    local vEye, aEye = EyePos(), EyeAngles()
    local vF, vR, vU = aEye:Forward(), aEye:Right(), aEye:Up()
    local vTarget = vPos + (fLift and Vector(0, 0, fLift) or vLift)
    local vRel = vTarget - vEye
    local fFwd = vRel:Dot(vF)
    local sc = vTarget:ToScreen()
    local x, y = sc.x, sc.y
    local iMargin = 70
    local fArrow

    if fFwd <= 0 or x < iMargin or x > w - iMargin or y < iMargin or y > h - iMargin then
        -- hors champ : le repere glisse sur le bord de l'ecran, dans la direction du lieu
        local dx, dy = vRel:Dot(vR), -vRel:Dot(vU)
        local fLen = math_sqrt(dx * dx + dy * dy)
        if fLen < 0.001 then dx, dy, fLen = 0, 1, 1 end
        dx, dy = dx / fLen, dy / fLen
        local cx, cy = w * 0.5, h * 0.5
        local k = math_min((cx - iMargin) / math_max(math_abs(dx), 0.0001), (cy - iMargin) / math_max(math_abs(dy), 0.0001))
        x, y = cx + dx * k, cy + dy * k
        fArrow = math_atan2(dy, dx)
    end

    -- style "Epure" : icone avec son ombre, textes contoures (outils de la lib Sunset)
    local E = Sunset and Sunset.Epure
    if not E then return end
    local U = E.U

    local iSize = U(40)
    E.Image(mIcon, x - iSize / 2, y - iSize / 2, iSize, iSize, nil, (150 + 105 * fPulse) / 255)

    if fArrow then
        local ax, ay = x + math_cos(fArrow) * U(30), y + math_sin(fArrow) * U(30)
        surface.SetDrawColor(0, 0, 0, 150)
        DrawArrow(ax + 1, ay + 2, fArrow, U(11))
        surface.SetDrawColor(colAccent.r, colAccent.g, colAccent.b, 240)
        DrawArrow(ax, ay, fArrow, U(11))
    end

    -- texte du cote interieur de l'ecran
    local iTextY = y > h - U(120) and (y - iSize / 2 - U(40)) or (y + iSize / 2 + U(2))
    local sPolice = Sunset:CreateFont("Bold", 15)
    E.Texte(sTitre, sPolice, x, iTextY, E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    E.Texte(Meters(fDist) .. " m", sPolice, x, iTextY + U(18), colAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end
SunsetPompier.Meters = Meters

-- Bandeau d'arrivee d'une alerte, style "Epure" : pas de capsule, l'icone qui bat,
-- le titre dans la couleur de l'alerte. Range en haut au centre avec les autres
-- annonces (E.Pile, zone "hc", 6 = alerte de metier).
local function DrawBanner(fNow, w, lp)
    local E = Sunset and Sunset.Epure
    if not E then return end
    local U = E.U
    local t = tBanner
    local a = math_min(1, fBannerUntil - fNow) * math_min(1, (fNow - (t.recu or 0)) / 0.25 + 0.001)
    local sTitle = t.mega and "INCENDIE MAJEUR" or "INCENDIE SIGNALÉ"
    local colAccent = t.mega and colRouge or colOrange
    local sInfo = t.cause .. "  ·  " .. Meters(lp:GetPos():Distance(t.pos)) .. " m"
    local pTitre, pInfo = Sunset:CreateFont("Bold", 22), Sunset:CreateFont("Bold", 16)
    local tw, iw = E.Largeur(sTitle, pTitre), E.Largeur(sInfo, pInfo)
    local hT, hI = U(28), U(22)
    local bh = hT + hI
    local by = E.Pile("hc", "alerte_metier", 6, bh)
    local iIcone = U(40)
    local bx = math.Round((w - (iIcone + U(10) + math_max(tw, iw))) / 2)

    local fPouls = math_abs(math_sin(fNow * (t.mega and 7 or 5)))
    E.Image(matIcon, bx, by + (bh - iIcone) / 2, iIcone, iIcone, nil, a * (0.55 + 0.45 * fPouls))
    local tx = bx + iIcone + U(10)
    E.Texte(sTitle, pTitre, tx, by + hT / 2, colAccent, nil, nil, a)
    E.Texte(sInfo, pInfo, tx, by + hT + hI / 2, E.cTexte, nil, nil, a)
end

hook.Add("HUDPaint", "SunsetPompier:Alertes", function()
    if next(tAlerts) == nil then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not SunsetPompier:IsFirefighter(lp) then return end

    local fNow = CurTime()
    local w = ScrW()
    local vMe = lp:GetPos()
    local fHide = C.AlertHideDistance
    local fPulse = math_abs(math_sin(fNow * 3))

    for _, t in pairs(tAlerts) do
        local fDist = vMe:Distance(t.pos)
        if fDist > fHide then
            SunsetPompier.DrawMarker(t.pos, t.cause, fDist, matIcon, t.mega and colRouge or colOrange, fPulse)
        end
    end

    if tBanner and fNow < fBannerUntil then DrawBanner(fNow, w, lp) end
end)

function SunsetPompier:GetAlerts() return tAlerts end

