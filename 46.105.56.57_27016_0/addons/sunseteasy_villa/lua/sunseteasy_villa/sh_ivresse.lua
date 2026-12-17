-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_ivresse.lua
--[[
    Villa sur l'île : l'alcool. Chaque gorgée fait monter l'ivresse (sh_conso.lua), elle redescend toute seule ; l'eau et le café aident.
    Plus on a bu, plus la vue tangue, se dédouble et plus on marche de travers. À 1, trou noir de quelques secondes.
    Les effets s'arrêtent en sortant de la villa. Le serveur ne garde que deux nombres par joueur : le niveau et l'heure où il a été posé.
]]
local V = SunsetVilla
V.IvreDuree = 240 -- secondes pour passer de 1 à 0

-- 0 = sobre, 1 = trou noir
function V.Ivresse(ply)
    local n = ply:GetNW2Float("villa_ivre", 0)
    if n <= 0 then return 0 end
    return math.Clamp(n - (CurTime() - ply:GetNW2Float("villa_ivre_t", 0)) / V.IvreDuree, 0, 1)
end

if SERVER then
    local function poser(ply, n)
        ply:SetNW2Float("villa_ivre_t", CurTime())
        ply:SetNW2Float("villa_ivre", n)
    end

    -- n : ce que la gorgée ajoute (négatif pour l'eau et le café)
    function V.Boire(ply, n)
        local f = math.Clamp(V.Ivresse(ply) + n, 0, 1)
        poser(ply, f)
        if f < 1 or (ply.VillaNoir or 0) > CurTime() then return end
        ply.VillaNoir = CurTime() + 8
        V.Avis(ply, "Tu as trop bu...")
        ply:ScreenFade(SCREENFADE.OUT, color_black, 1.5, 2)
        timer.Simple(3.4, function()
            if not IsValid(ply) then return end
            ply:ScreenFade(SCREENFADE.IN, color_black, 2.5, .2)
            if V.Ivresse(ply) > 0 then poser(ply, .6) end
        end)
    end

    hook.Add("SunsetVilla.Sort", "SunsetVilla.Ivresse", function(ply) if IsValid(ply) and ply:GetNW2Float("villa_ivre", 0) > 0 then poser(ply, 0) end end)
    hook.Add("PlayerDeath", "SunsetVilla.Ivresse", function(ply) if ply:GetNW2Float("villa_ivre", 0) > 0 then poser(ply, 0) end end)
    return
end

local sin, max, min, rand = math.sin, math.max, math.min, math.Rand
local f, penche, avant = 0, false, { 0, 0 }
local hoquet, prochain = 0, 0

hook.Add("Think", "SunsetVilla.Ivresse", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local but = V.Decor() and ply:Alive() and V.Ivresse(ply) or 0
    if but == f then return end
    f = math.Approach(f, but, FrameTime() * .35)
end)
function V.MonIvresse() return f end

-- La vue tangue et les jambes suivent mal. On ajoute seulement l'écart depuis la dernière image : la visée ne dérive jamais.
hook.Add("CreateMove", "SunsetVilla.Ivresse", function(cmd)
    if f <= 0 then
        if penche then
            penche, avant = false, { 0, 0 }
            local a = cmd:GetViewAngles()
            a.r = 0
            cmd:SetViewAngles(a)
        end
        return
    end
    local ply, t, a = LocalPlayer(), RealTime(), cmd:GetViewAngles()
    if ply:InVehicle() or V.EnJeu() then return end
    local p = (sin(t * .83) + .5 * sin(t * 1.31 + 1)) * 2.6 * f
    local y = (sin(t * .57 + 2) + .5 * sin(t * 1.13)) * 5.5 * f
    if hoquet > t then p = p - sin((hoquet - t) / .28 * math.pi) * 3 * f end
    if not vgui.CursorVisible() then
        a.p = math.Clamp(a.p + p - avant[1], -89, 89)
        a.y = math.NormalizeAngle(a.y + y - avant[2])
    end
    avant[1], avant[2] = p, y
    a.r = (sin(t * .71 + .6) + .35 * sin(t * 1.7)) * 7 * f
    penche = true
    cmd:SetViewAngles(a)
    if ply:GetMoveType() ~= MOVETYPE_WALK then return end
    local av, co = cmd:GetForwardMove(), cmd:GetSideMove()
    local v = max(math.abs(av), math.abs(co))
    if v > 0 then cmd:SetSideMove(co + sin(t * 1.05 + 1) * v * .75 * f) end
    if t > prochain then
        if prochain > 0 and f > .2 then
            hoquet = t + .28
            surface.PlaySound("npc/barnacle/barnacle_gulp2.wav")
        end
        prochain = t + rand(7, 18)
    end
end)

-- Image double qui tourne doucement, couleurs chaudes, bords flous
local double, COULEURS = nil, { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "SunsetVilla.Ivresse", function()
    if f <= .02 then return end
    local t, l, h = RealTime(), ScrW(), ScrH()
    DrawMotionBlur(1 - .74 * min(1, f * 1.15), .9, 0)
    COULEURS["$pp_colour_colour"], COULEURS["$pp_colour_contrast"], COULEURS["$pp_colour_addr"] = 1 + .35 * f, 1 + .06 * f, .02 * f
    DrawColorModify(COULEURS)
    if f > .22 then
        double = double or CreateMaterial("sunset_villa_double", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
        render.UpdateScreenEffectTexture()
        local e = l * .03 * (f - .15)
        cam.Start2D()
        surface.SetMaterial(double)
        surface.SetDrawColor(255, 255, 255, 115)
        surface.DrawTexturedRect(sin(t * .9) * e, sin(t * .61 + 1) * e * .45, l, h)
        cam.End2D()
    end
    if f > .45 then DrawToyTown(2, h * .5 * f) end
end)

