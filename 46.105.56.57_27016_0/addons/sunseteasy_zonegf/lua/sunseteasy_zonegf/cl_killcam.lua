-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/sunseteasy_zonegf/cl_killcam.lua
--[[
    SunsetEasyRP - Zone GF
    Killcam (client)

    A la mort en zone GF : vue 3e personne sur le tueur (sinon sur le lieu de
    mort) pendant ZoneGF.Config.KillcamTime, puis le serveur respawn. Pas
    d'ecran de coma medicmod (court-circuite via le NWBool ZoneGF:InZone).
]]--

ZoneGF = ZoneGF or {}

surface.CreateFont("ZoneGF:KCBig", {
    font = "Montserrat", size = 46, weight = 800, antialias = true, extended = true,
})
surface.CreateFont("ZoneGF:KCSmall", {
    font = "Montserrat", size = 24, weight = 700, antialias = true, extended = true,
})

local function killcamActive(lp)
    return IsValid(lp) and not lp:Alive() and lp:GetNWFloat("ZoneGF:KillcamUntil", 0) > CurTime()
end

-- Camera : on cadre le tueur (ou le lieu de mort)
hook.Add("CalcView", "ZoneGF:Killcam", function(ply, pos, angles, fov)
    if not killcamActive(ply) then return end

    local view = { fov = fov, drawviewer = false }
    local killer = ply:GetNWEntity("ZoneGF:Killer")

    if IsValid(killer) and killer:IsPlayer() and killer ~= ply then
        local vTarget = killer:EyePos()
        local aKiller = killer:EyeAngles()
        local vCam = vTarget + aKiller:Forward() * 120 + aKiller:Up() * 16 + aKiller:Right() * 12
        view.origin = vCam
        view.angles = (vTarget - vCam):Angle()
    else
        local vDeath = ply:GetNWVector("ZoneGF:DeathPos", ply:GetPos())
        local vCam = vDeath + Vector(70, 70, 95)
        view.origin = vCam
        view.angles = (vDeath - vCam):Angle()
    end

    return view
end)

-- HUD : "Elimine par X" + compte a rebours du respawn
hook.Add("HUDPaint", "ZoneGF:KillcamHUD", function()
    local lp = LocalPlayer()
    if not killcamActive(lp) then return end

    local killer = lp:GetNWEntity("ZoneGF:Killer")
    local sName = (IsValid(killer) and killer:IsPlayer() and killer ~= lp) and killer:Nick() or nil
    local iLeft = math.max(0, math.ceil(lp:GetNWFloat("ZoneGF:KillcamUntil", 0) - CurTime()))

    local cx = ScrW() * 0.5
    local y  = ScrH() * 0.78

    if sName then
        draw.SimpleTextOutlined("ÉLIMINÉ PAR", "ZoneGF:KCSmall", cx, y,
            Color(255, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined(sName, "ZoneGF:KCBig", cx, y + 36,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
    else
        draw.SimpleTextOutlined("ÉLIMINÉ", "ZoneGF:KCBig", cx, y + 20,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
    end

    draw.SimpleTextOutlined(("Réapparition dans %d…"):format(iLeft), "ZoneGF:KCSmall", cx, y + 82,
        Color(255, 209, 179), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end)

