-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/sunseteasy_conteneur/cl_points.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Client : points d'apparition dessines tant qu'on tient l'outil
    "Conteneur : points d'apparition" (contour du conteneur, fleche vers les
    portes, numero et nom du lieu). La liste vient du serveur (staff seulement).
]]--

local S = SunsetConteneur
local tPoints = {}
local fDemande = 0

net.Receive("SunsetConteneur:Points", function()
    tPoints = {}
    for i = 1, net.ReadUInt(8) do
        tPoints[i] = { pos = net.ReadVector(), yaw = net.ReadFloat(), nom = net.ReadString() }
    end
end)

local function OutilEnMain()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local w = lp:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == "gmod_tool" and GetConVarString("gmod_toolmode") == "sunseteasy_conteneur"
end

local cBoite, cAvant = Color(255, 177, 85), Color(255, 77, 109)
hook.Add("PostDrawTranslucentRenderables", "SunsetConteneur:Points", function(bProfondeur, bCiel)
    if bCiel or not OutilEnMain() then return end
    if CurTime() > fDemande then
        fDemande = CurTime() + 20
        net.Start("SunsetConteneur:PointsDemande")
        net.SendToServer()
    end
    for _, q in ipairs(tPoints) do
        local a = Angle(0, q.yaw, 0)
        render.DrawWireframeBox(q.pos, a, S.MINS, S.MAXS, cBoite, true)
        local vAv = q.pos + a:Forward() * 50 + Vector(0, 0, 4)
        render.DrawLine(q.pos + Vector(0, 0, 4), vAv + a:Forward() * 34, cAvant, true)
        render.DrawLine(vAv + a:Forward() * 34, vAv + a:Forward() * 24 + a:Right() * 8, cAvant, true)
        render.DrawLine(vAv + a:Forward() * 34, vAv + a:Forward() * 24 - a:Right() * 8, cAvant, true)
    end
end)

hook.Add("HUDPaint", "SunsetConteneur:PointsTexte", function()
    if #tPoints == 0 or not OutilEnMain() then return end
    local vOeil = EyePos()
    for i, q in ipairs(tPoints) do
        local v = q.pos + Vector(0, 0, 104)
        if v:DistToSqr(vOeil) < 4000 * 4000 then
            local sc = v:ToScreen()
            if sc.visible then
                draw.SimpleTextOutlined("Conteneur n°" .. i, "DermaDefaultBold", sc.x, sc.y, cBoite, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
                if q.nom ~= "" then
                    draw.SimpleTextOutlined(q.nom, "DermaDefault", sc.x, sc.y + 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
                end
            end
        end
    end
end)

