-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_ui.lua
-- Villa sur l'île : fenêtres et boutons communs aux menus (télé, ambiance, bar, jeux)
local V = SunsetVilla
local UI = {}
V.UI = UI
UI.FOND, UI.LIGNE, UI.CLAIR, UI.GRIS, UI.OR = Color(20, 23, 42, 246), Color(255, 255, 255, 14), Color(238, 240, 255), Color(158, 164, 196), Color(226, 182, 104)
local SOMBRE, OR2 = Color(26, 22, 14), Color(240, 200, 124)

function UI.U(n) return math.Round(n * math.max(.8, ScrH() / 1080)) end

local taille
function UI.Polices()
    if taille == ScrH() then return end
    taille = ScrH()
    for n, p in pairs({ Geant = { 46, 800 }, Titre = { 22, 800 }, Moyen = { 17, 600 }, Petit = { 15, 500 } }) do
        surface.CreateFont("SunsetVilla.M" .. n, { font = "Roboto", size = UI.U(p[1]), weight = p[2], extended = true, antialias = true })
    end
end

function UI.Couper(txt, police, l)
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= l then return txt end
    while #txt > 1 and surface.GetTextSize(txt .. "...") > l do txt = V.Tronquer(txt, #txt - 1) end
    return txt .. "..."
end

-- txt : un texte, ou une fonction qui le donne. plein : vrai (ou une fonction) = bouton doré
function UI.Bouton(parent, txt, clic, plein)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte = txt
    b.DoClick = clic
    b.Paint = function(s, l, h)
        local v, p = s:IsHovered() and s:IsEnabled(), plein
        if isfunction(p) then p = p() end
        draw.RoundedBox(7, 0, 0, l, h, p and (v and OR2 or UI.OR) or Color(255, 255, 255, v and 30 or 15))
        draw.SimpleText(isfunction(s.Texte) and s.Texte() or s.Texte, "SunsetVilla.MMoyen", l / 2, h / 2, p and SOMBRE or s:IsEnabled() and UI.CLAIR or UI.GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

-- Une seule fenêtre de la villa à la fois. f.Dessin(panneau, largeur, hauteur) dessine le contenu.
local ouverte
function UI.Fermer() if IsValid(ouverte) then ouverte:Remove() end end
function UI.Fenetre(titre, l, h)
    UI.Fermer()
    UI.Polices()
    local u = UI.U
    local f = vgui.Create("DFrame")
    ouverte = f
    f:SetSize(u(l), u(h))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:MakePopup()
    f.OnKeyCodePressed = function(s, touche) if touche == KEY_ESCAPE then s:Remove() end end
    f.Paint = function(s, fl, fh)
        if not V.Decor() or not V.Dedans(V.Decor()) then s:Remove() return end
        draw.RoundedBox(12, 0, 0, fl, fh, UI.FOND)
        draw.SimpleText(titre, "SunsetVilla.MTitre", u(20), u(26), UI.CLAIR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if s.Dessin then s:Dessin(fl, fh) end
    end
    local x = UI.Bouton(f, "×", function() f:Remove() end)
    x:SetPos(u(l - 40), u(14))
    x:SetSize(u(26), u(26))
    return f
end

function UI.Poser(p, x, y, l, h) p:SetPos(UI.U(x), UI.U(y)) p:SetSize(UI.U(l), UI.U(h)) return p end

-- Nombre avec des espaces : 12 500
function UI.Nombre(n)
    local s = string.reverse(tostring(math.floor(n)))
    s = string.gsub(s, "(%d%d%d)", "%1 ")
    return string.Trim(string.reverse(s))
end

