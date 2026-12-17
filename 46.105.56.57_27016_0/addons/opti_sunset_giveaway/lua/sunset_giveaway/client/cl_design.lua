-- oink.industries
-- lua source: addons/opti_sunset_giveaway/lua/sunset_giveaway/client/cl_design.lua
-- Thème + primitives de dessin du giveaway.
-- Centralise les couleurs (style global "f4menu" : navy profond + dégradé orange→corail)
-- et quelques helpers réutilisés par le HUD (cl_hooks) et le popup (cl_interfaces).
-- Chargé en premier dans client/ (ordre alphabétique). Tout est utilisé au runtime,
-- donc l'ordre de chargement n'a pas d'incidence sur la disponibilité de SGW.Theme.

SGW = SGW or {}
SGW.Theme = SGW.Theme or {}

local T = SGW.Theme

-- ---------------------------------------------------------------------------
-- Palette (tokens repris du f4menu)
-- ---------------------------------------------------------------------------
T.Bg         = Color(20, 24, 48)            -- fond carte (navy)
T.Stroke     = Color(255, 255, 255, 22)     -- liseré subtil
T.Track      = Color(255, 255, 255, 20)     -- piste de la barre de temps

T.AccLeft    = Color(255, 177, 85)          -- orange  (bord gauche du dégradé)
T.AccMid     = Color(255, 122, 72)          -- corail  (couleur de base)
T.AccRight   = Color(255, 77, 109)          -- rose    (bord droit du dégradé)

T.GoldLeft   = Color(255, 217, 100)
T.GoldMid    = Color(255, 177, 59)
T.GoldRight  = Color(255, 138, 43)
T.GoldDark   = Color(58, 35, 0)             -- texte sur dégradé doré (titre)
T.GoldDark2  = Color(107, 61, 0)            -- texte sur dégradé doré (sous-titre)

T.Green      = Color(46, 230, 168)
T.GreenSoft  = Color(46, 230, 168, 36)      -- fond pastille "Inscrit"
T.GreenTxt   = Color(122, 240, 200)

T.Txt        = Color(238, 240, 255)
T.Muted      = Color(154, 160, 195)
T.Gold       = Color(255, 213, 138)
T.GoldChip   = Color(255, 194, 75, 30)      -- fond du chip de récompense

-- Matériaux de dégradé natifs GMod (tintés par surface.SetDrawColor)
T.GradR = Material("vgui/gradient-r")       -- opaque à gauche → transparent à droite
T.GradL = Material("vgui/gradient-l")       -- opaque à droite → transparent à gauche

-- ---------------------------------------------------------------------------
-- Dégradé horizontal arrondi.
-- Base = cMid, puis tinte cLeft (vers la gauche) et cRight (vers la droite).
-- Le résultat est clippé sur un RoundedBoxEx via le stencil de la lib (chemin
-- éprouvé en prod, cf. Sunset:DrawDisc). corners = {tl, tr, bl, br}.
-- ---------------------------------------------------------------------------
function T.Gradient(iRad, x, y, w, h, cMid, cLeft, cRight, corners)

    if w <= 0 or h <= 0 then return end
    corners = corners or { true, true, true, true }
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)

    Sunset:DrawStencilMask(function()
        draw.RoundedBoxEx(iRad, x, y, w, h, color_white, corners[1], corners[2], corners[3], corners[4])
    end, function()

        surface.SetDrawColor(cMid)
        surface.DrawRect(x, y, w, h)

        if cLeft then
            surface.SetMaterial(T.GradR)
            surface.SetDrawColor(cLeft)
            surface.DrawTexturedRect(x, y, w, h)
        end

        if cRight then
            surface.SetMaterial(T.GradL)
            surface.SetDrawColor(cRight)
            surface.DrawTexturedRect(x, y, w, h)
        end

    end)

end

-- Raccourcis dégradé accent (orange→corail→rose) et doré
function T.Accent(iRad, x, y, w, h, corners)
    T.Gradient(iRad, x, y, w, h, T.AccMid, T.AccLeft, T.AccRight, corners)
end

function T.GoldGradient(iRad, x, y, w, h, corners)
    T.Gradient(iRad, x, y, w, h, T.GoldMid, T.GoldLeft, T.GoldRight, corners)
end

-- ---------------------------------------------------------------------------
-- Ombre douce bon marché (pas de render target) : quelques boîtes noires
-- décalées et de plus en plus larges. À utiliser en espace écran (HUDPaint),
-- pas dans un Paint de panel (les coords négatives y seraient clippées).
-- ---------------------------------------------------------------------------
function T.Shadow(iRad, x, y, w, h)
    for i = 1, 4 do
        local e = i * Sunset:RX(3)
        draw.RoundedBox(iRad + i, x - e, y - e + Sunset:RY(2), w + e * 2, h + e * 2, Color(0, 0, 0, 16))
    end
end

-- ---------------------------------------------------------------------------
-- Carte de base : ombre + liseré + fond navy arrondi.
-- ---------------------------------------------------------------------------
function T.Card(iRad, x, y, w, h, bShadow)
    if bShadow then T.Shadow(iRad, x, y, w, h) end
    draw.RoundedBox(iRad, x - 1, y - 1, w + 2, h + 2, T.Stroke)
    draw.RoundedBox(iRad, x, y, w, h, T.Bg)
end

