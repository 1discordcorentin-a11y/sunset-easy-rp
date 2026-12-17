-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/cl_rondes.lua
--[[
    SunsetEasyRP - Pompiers
    Client : ronde de prevention en cours

    Repere GPS sur chaque point restant (meme dessin que les alertes, en ambre),
    consigne "E" quand on est sur place, barre fine sous le viseur pendant le
    controle (style "Epure", outils Sunset.Epure de la lib).
    La liste des points et le temps restant sont dans le recapitulatif en haut a
    gauche (cl_hud.lua).
]]--

local C = SunsetPompier.Config

local tRonde                -- { fin, pts = { { pos, nom, fait } } }
local tControle             -- { i, debut, fin }

local K = C.Couleurs
local matRonde = Material("sunseteasy_pompier/ronde_v2.png", "smooth mips")
local colRonde = K.Ambre         -- couleur de la ronde (ambre de la charte Sunset)

net.Receive("SunsetPompier:Ronde", function()
    local iType = net.ReadUInt(2)
    if iType == 0 then
        local t = { fin = net.ReadFloat(), pts = {} }
        for i = 1, net.ReadUInt(4) do
            t.pts[i] = { pos = net.ReadVector(), nom = net.ReadString(), fait = net.ReadBool() }
        end
        if not tRonde then surface.PlaySound("buttons/button9.wav") end
        tRonde, tControle = t, nil
    elseif iType == 1 then
        tRonde, tControle = nil, nil
    else
        local i, fFin = net.ReadUInt(4), net.ReadFloat()
        tControle = i > 0 and { i = i, debut = CurTime(), fin = fFin } or nil
    end
end)

hook.Add("HUDPaint", "SunsetPompier:Ronde", function()
    if not tRonde then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    local fNow = CurTime()
    local w, h = ScrW(), ScrH()
    local vMe = lp:GetPos()
    local fPulse = math.abs(math.sin(fNow * 3))

    -- reperes et consigne
    local fNear = C.Ronde.Distance
    for _, pt in ipairs(tRonde.pts) do
        if not pt.fait then
            local fDist = vMe:Distance(pt.pos)
            if fDist > 250 then
                SunsetPompier.DrawMarker(pt.pos, pt.nom, fDist, matRonde, colRonde, fPulse, 40)
            elseif not tControle then
                local sc = (pt.pos + Vector(0, 0, 38)):ToScreen()
                local E = Sunset and Sunset.Epure
                if sc.visible and E then
                    local sPolice = Sunset:CreateFont("Bold", 16)
                    if fDist <= fNear then
                        -- sur place : la touche E puis la consigne, centrees sur le point
                        local s = "Contrôler : " .. pt.nom
                        local kw = E.LargeurTouche("E", 13)
                        local tx = sc.x - (kw + E.U(8) + (E.Largeur(s, sPolice))) / 2
                        E.Touche(tx, sc.y, "E", 13)
                        E.Texte(s, sPolice, tx + kw + E.U(8), sc.y, colRonde)
                    else
                        E.Texte(pt.nom, sPolice, sc.x, sc.y, E.cTexte, TEXT_ALIGN_CENTER)
                    end
                end
            end
        end
    end

    -- controle en cours, style "Epure" : le nom du point et une barre fine sous le viseur
    if tControle and tRonde.pts[tControle.i] then
        local E = Sunset and Sunset.Epure
        if not E then return end
        local k = math.Clamp((fNow - tControle.debut) / math.max(tControle.fin - tControle.debut, 0.01), 0, 1)
        E.Action("CONTRÔLE", tRonde.pts[tControle.i].nom, k, colRonde)
    end
end)

-- Contour ambre sur les objets (extincteur, borne...) des points restants de sa ronde
local tHalo, fNextHalo = {}, 0
hook.Add("PreDrawHalos", "SunsetPompier:Ronde", function()
    if not tRonde then return end
    local fNow = CurTime()
    if fNow >= fNextHalo then
        fNextHalo = fNow + 0.5
        tHalo = {}
        for _, pt in ipairs(tRonde.pts) do
            if not pt.fait then
                for _, e in ipairs(ents.FindInSphere(pt.pos, 12)) do
                    if e:GetClass() == "sunseteasy_pompier_controle" then tHalo[#tHalo + 1] = e end
                end
            end
        end
    end
    for i = #tHalo, 1, -1 do
        if not IsValid(tHalo[i]) then table.remove(tHalo, i) end
    end
    if #tHalo > 0 then halo.Add(tHalo, colRonde, 2, 2, 1, true, false) end
end)

function SunsetPompier:GetRonde() return tRonde end

