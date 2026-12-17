-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_conso.lua
--[[
    Villa sur l'île : menu du bar et du frigo, bras qui se lève pour boire, joueurs qui titubent, rappel des soins.
]]
local V = SunsetVilla
local UI = V.UI

function V.Menus.conso(lieu)
    local L = {}
    for _, c in ipairs(V.Consos) do if c[lieu] then L[#L + 1] = c end end
    local lignes = math.ceil(#L / 3)
    local f = UI.Fenetre(lieu == "bar" and "Le bar" or "Le frigo", 470, 70 + lignes * 46)
    for i, c in ipairs(L) do
        local b = UI.Bouton(f, c.nom, function()
            net.Start("SunsetVilla.Conso")
            net.WriteString(c.id)
            net.SendToServer()
            f:Remove()
        end)
        UI.Poser(b, 20 + (i - 1) % 3 * 146, 58 + math.floor((i - 1) / 3) * 46, 138, 38)
    end
end

-- ------------------------------------------------------------ le bras des joueurs qui boivent
-- Bras droit levé, le produit à la bouche (angles cherchés en jeu par le calcul : écart de 1 unité). Un jeu pour boire, un pour manger.
local OS = { "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand" }
local BOIRE = { Angle(12, -65, 9), Angle(-5, -16, 6), Angle(-11, -6, -11) }
local MANGER = { Angle(36, -73, 1), Angle(1, -16, 52), Angle(-38, -25, -6) }
local REPOS = { angle_zero, angle_zero, Angle(0, 0, 22) } -- poignet redressé : le verre tient droit
local DOS = "ValveBiped.Bip01_Spine1" -- un joueur qui a bu tangue, vu par les autres
local leves, saouls = {}, {} -- joueurs dont le bras ou le dos est déplacé
local function bras(ply, f, boire)
    for i, os in ipairs(OS) do
        local b = ply:LookupBone(os)
        if b then ply:ManipulateBoneAngles(b, f and LerpAngle(f, REPOS[i], (boire and BOIRE or MANGER)[i]) or angle_zero) end
    end
end
local function dos(ply, f, t)
    local b = ply:LookupBone(DOS)
    if b then ply:ManipulateBoneAngles(b, Angle(math.sin(t * 1.3) * 13 * f, math.sin(t * .9 + 1) * 9 * f, math.sin(t * 1.7 + 2) * 5 * f)) end
end
hook.Add("Think", "SunsetVilla.Bras", function()
    local d = V.Decor()
    local ici = d and V.Dedans(d)
    if not ici and not next(leves) and not next(saouls) then return end
    local moi, t = V.Groupe(LocalPlayer()), CurTime()
    for _, ply in ipairs(player.GetAll()) do
        local mien = ici and V.Groupe(ply) == moi
        local w = mien and ply:GetActiveWeapon()
        local f = w and IsValid(w) and w:GetClass() == V.ClasseConso and w.Leve and w:Leve()
        if f then
            local c = w:Infos()
            local boire = c ~= nil and c.boire == true
            local pose = boire and f or f + 2
            if leves[ply] ~= pose then
                leves[ply] = pose
                bras(ply, f, boire)
            end
        elseif leves[ply] then
            leves[ply] = nil
            bras(ply)
        end
        f = mien and ply ~= LocalPlayer() and not ply:InVehicle() and V.Ivresse(ply) or 0
        if f > .1 then
            saouls[ply] = true
            dos(ply, f, t + ply:EntIndex())
        elseif saouls[ply] then
            saouls[ply] = nil
            dos(ply, 0, 0)
        end
    end
    for _, L in ipairs({ leves, saouls }) do for ply in pairs(L) do if not IsValid(ply) then L[ply] = nil end end end
end)

-- ------------------------------------------------------------ allongé sur un lit : le corps reste droit
hook.Add("CalcMainActivity", "SunsetVilla.Lit", function(ply)
    local v = ply:InVehicle() and ply:GetVehicle()
    if not IsValid(v) or not v:GetNW2Bool("villa_lit", false) then return end
    local s = ply:LookupSequence("pose_standing_02")
    if s and s > 0 then return ACT_HL2MP_IDLE, s end
end)

-- ------------------------------------------------------------ rappel des soins, petit, en bas de l'écran
local fondu, texte = 0, ""
hook.Add("HUDPaint", "SunsetVilla.Soins", function()
    local ply = LocalPlayer()
    if not V.Decor() or not IsValid(ply) then return end
    local s = V.SoinDe(ply)
    local soigne = s and ply:Health() < ply:GetMaxHealth()
    if soigne then texte = s.texte .. " : " .. ply:Health() .. " / " .. ply:GetMaxHealth() .. " PV" end
    fondu = math.Approach(fondu, soigne and 1 or 0, FrameTime() * 2)
    if fondu <= 0 then return end
    UI.Polices()
    draw.SimpleTextOutlined(texte, "SunsetVilla.MPetit", ScrW() / 2, ScrH() - UI.U(72), Color(150, 226, 170, 255 * fondu), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 150 * fondu))
end)

