-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/sunseteasy_zonegf/cl_zonegf.lua
--[[
    SunsetEasyRP - Zone GF
    Logique client

    NOTE : l'ancienne isolation "instance" (cacher les joueurs de l'autre cote
    via SetNoDraw, couper leurs sons/pas, prediction de collision) a ete RETIREE
    -> c'etait du calcul par frame inutile (boucle sur tous les joueurs + filtre
    sur chaque son). Il reste ici : interception du F4 pour quitter la zone,
    blocage du menu echap RP en zone, et le clignotement anti spawn-kill.
]]--

-- F4 EN ZONE GF = QUITTER : on intercepte le bind AVANT qu'il parte au
-- serveur -> le menu F4 ne s'ouvre jamais en zone, la touche fait Leave.
hook.Add("PlayerBindPress", "ZoneGF:F4Leave", function(ply, sBind, bPressed)
    if not bPressed then return end
    if not sBind:find("gm_showspare2", 1, true) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("ZoneGF:InZone", false) then return end

    net.Start("ZoneGF:Net")
        net.WriteUInt(3, 8) -- action Leave
    net.SendToServer()

    -- Si le menu zone GF est ouvert, on le ferme aussi
    if ZoneGF.CloseMenu and IsValid(ZoneGF.vFrame) then ZoneGF:CloseMenu() end

    return true -- bloque l'ouverture du menu F4
end)

-- MENU ECHAP EN ZONE GF : on retire le menu echap RP (opti_sunset_echapmenu)
-- tant qu'on est en zone. ESC rouvre alors le menu GMod par defaut
-- (Deconnexion / Options restent accessibles). On retire/restaure proprement
-- son hook OnPauseMenuShow selon l'etat de la zone (fiable quel que soit
-- l'ordre des hooks GMod).
local sEchapHookName = "SEchap:OnPauseMenuShow"
local fcSavedEchapHook
local bLastEchapZone

local function ZoneGF_SetEchapBlocked(bBlock)
    if bBlock then
        local tHooks = hook.GetTable()["OnPauseMenuShow"]
        local fc = tHooks and tHooks[sEchapHookName]
        if fc then
            fcSavedEchapHook = fc
            hook.Remove("OnPauseMenuShow", sEchapHookName)
        end
    elseif fcSavedEchapHook then
        hook.Add("OnPauseMenuShow", sEchapHookName, fcSavedEchapHook)
        fcSavedEchapHook = nil
    end
end

hook.Add("Think", "ZoneGF:EchapMenu", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local bInZone = lp:GetNWBool("ZoneGF:InZone", false)
    if bInZone == bLastEchapZone then return end
    bLastEchapZone = bInZone

    ZoneGF_SetEchapBlocked(bInZone)
end)

-- ANTI SPAWN-KILL : les joueurs proteges (NWFloat pose par le serveur au
-- respawn) sont rendus transparents clignotants
--
-- JOUEURS GF VUS DE LOIN : la salle de l'arene est aussi le decor lointain de la
-- ville (skybox 3D). Sans ce test, on les verrait flotter au-dessus de la mer.
hook.Add("PrePlayerDraw", "ZoneGF:ProtBlink", function(p)
    if not IsValid(p) then return end
    if p:GetNWBool("ZoneGF:InZone", false) then
        local lp = LocalPlayer()
        if IsValid(lp) and not lp:GetNWBool("ZoneGF:InZone", false)
            and EyePos():DistToSqr(GetGlobalVector("ZoneGF:Center", vector_origin)) > 16000000 then return true end
    end
    if p:GetNWFloat("ZoneGF:ProtUntil", 0) <= CurTime() then return end

    -- Clignotement entre ~25% et ~60% d'opacite
    local iAlpha = 0.25 + 0.35 * math.abs(math.sin(CurTime() * 8))
    render.SetBlend(iAlpha)
    p.bZoneGFBlend = true
end)

hook.Add("PostPlayerDraw", "ZoneGF:ProtBlinkEnd", function(p)
    if p.bZoneGFBlend then
        render.SetBlend(1)
        p.bZoneGFBlend = nil
    end
end)

