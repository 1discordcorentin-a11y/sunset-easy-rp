-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/cl_points.lua
--[[
    SunsetEasyRP - Pompiers
    Client : affichage des points de la carte pendant qu'on tient l'outil
    "Pompiers : points de la carte" (staff). Rien n'est dessine ni demande
    tant que l'outil n'est pas en main.
]]--

local C = SunsetPompier.Config

local tPoints               -- { d = { {pos, type} }, z = { {nom, min, max} }, r = { {pos, type} } }
local fNextAsk = 0

local matGlow = Material("sprites/light_glow02_add")
local tCouleurs = {
    poubelle = Color(150, 200, 90), court_circuit = Color(255, 220, 60), broussailles = Color(255, 130, 40),
}
local colRonde = Color(60, 150, 255)
local colZone = Color(230, 40, 40)
local colText, colShadow = Color(255, 255, 255), Color(0, 0, 0, 200)

local function V(t) return Vector(t[1], t[2], t[3]) end

-- Zone en cours de trace (etat tenu par le serveur) : { etape = 1|2, a, b }
local tZone
net.Receive("SunsetPompier:ZoneEdit", function()
    local iEtape = net.ReadUInt(2)
    if iEtape == 0 then tZone = nil return end
    tZone = { etape = iEtape, a = net.ReadVector() }
    if iEtape >= 2 then tZone.b = net.ReadVector() end
end)
local colApercu = Color(255, 200, 0)

net.Receive("SunsetPompier:Points", function()
    local n = net.ReadUInt(32)
    local sData = util.Decompress(net.ReadData(n) or "")
    local t = sData and util.JSONToTable(sData)
    if not istable(t) then return end
    tPoints = { d = {}, z = {}, r = {} }
    for _, d in ipairs(t.d or {}) do tPoints.d[#tPoints.d + 1] = { V(d[1]), d[2] } end
    for _, z in ipairs(t.z or {}) do tPoints.z[#tPoints.z + 1] = { z[1], V(z[2]), V(z[3]) } end
    for _, r in ipairs(t.r or {}) do tPoints.r[#tPoints.r + 1] = { V(r[1]), r[2] } end
end)

local function OutilEnMain()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local w = lp:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == "gmod_tool" and w.GetMode and w:GetMode() == "sunseteasy_pompier"
end

local function Etiquette(vPos, sTexte, col, aFace)
    cam.Start3D2D(vPos, aFace, 0.15)
        draw.SimpleTextOutlined(sTexte, "SunsetPompier.AlerteInfo", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, colShadow)
    cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "SunsetPompier:Points", function(bDepth, bSky)
    if bDepth or bSky or not OutilEnMain() then return end
    if not tPoints and CurTime() >= fNextAsk then
        fNextAsk = CurTime() + 5
        net.Start("SunsetPompier:PointsDemande")
        net.SendToServer()
    end

    local vEye = EyePos()
    local aFace = Angle(0, EyeAngles().y - 90, 90)
    local fMax2 = 3000 * 3000

    if tPoints then
        render.SetMaterial(matGlow)
        for _, d in ipairs(tPoints.d) do
            if d[1]:DistToSqr(vEye) < fMax2 then
                render.DrawSprite(d[1] + Vector(0, 0, 6), 28, 28, tCouleurs[d[2]] or colText)
            end
        end
        for _, r in ipairs(tPoints.r) do
            if r[1]:DistToSqr(vEye) < fMax2 then render.DrawSprite(r[1], 24, 24, colRonde) end
        end
        for _, d in ipairs(tPoints.d) do
            if d[1]:DistToSqr(vEye) < 1500 * 1500 then
                Etiquette(d[1] + Vector(0, 0, 22), SunsetPompier:DepartType(d[2]).nom, tCouleurs[d[2]] or colText, aFace)
            end
        end
        for _, r in ipairs(tPoints.r) do
            if r[1]:DistToSqr(vEye) < 1500 * 1500 then
                Etiquette(r[1] + Vector(0, 0, 18), "Ronde : " .. SunsetPompier:RondeType(r[2]).nom, colRonde, aFace)
            end
        end
        for _, z in ipairs(tPoints.z) do
            render.DrawWireframeBox(vector_origin, angle_zero, z[2], z[3], colZone, true)
            local vHaut = Vector((z[2].x + z[3].x) * 0.5, (z[2].y + z[3].y) * 0.5, z[3].z + 10)
            if vHaut:DistToSqr(vEye) < 6000 * 6000 then
                cam.Start3D2D(vHaut, aFace, 0.5)
                    draw.SimpleTextOutlined("Méga-feu : " .. z[1], "SunsetPompier.Alerte", 0, 0, colZone, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, colShadow)
                cam.End3D2D()
            end
        end
    end

    -- zone en cours de trace : 1er coin -> point vise, puis hauteur = visee projetee sur la
    -- verticale de la zone (meme calcul que le serveur au 3e clic)
    if tZone then
        local lp = LocalPlayer()
        local a, b = tZone.a, tZone.b or lp:GetEyeTrace().HitPos
        local fZ = tZone.b and SunsetPompier.ZoneAimZ(EyePos(), lp:GetAimVector(), a, b) or nil
        local fBas, fHaut = SunsetPompier.ZoneBornes(a, b, fZ)
        if not tZone.b then fHaut = fHaut + 4 end
        local vMin = Vector(math.min(a.x, b.x), math.min(a.y, b.y), fBas)
        local vMax = Vector(math.max(a.x, b.x), math.max(a.y, b.y), fHaut)
        render.DrawWireframeBox(vector_origin, angle_zero, vMin, vMax, colApercu, true)
    end
end)

hook.Add("HUDPaint", "SunsetPompier:Points", function()
    if not tPoints or not OutilEnMain() then return end
    draw.SimpleTextOutlined(string.format("Départs de feu : %d   |   Zones de méga-feu : %d   |   Points de ronde : %d",
        #tPoints.d, #tPoints.z, #tPoints.r), "SunsetPompier.AlerteInfo", ScrW() / 2, ScrH() - 140, colText,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, colShadow)
    if tZone then
        local s = tZone.etape == 1 and "Zone : cliquez sur le coin opposé  (Recharger pour annuler)"
            or "Zone : montez ou baissez la visée pour régler la hauteur, puis cliquez  (Recharger pour annuler)"
        draw.SimpleTextOutlined(s, "SunsetPompier.AlerteInfo", ScrW() / 2, ScrH() - 118, colApercu,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, colShadow)
    end
end)

