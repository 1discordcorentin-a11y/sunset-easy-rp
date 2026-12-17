-- oink.industries
-- lua source: addons/sunseteasy_arene_gf/lua/sunset_arene/cl_effets.lua
--[[
    Arène GF : flocons, halo des lampadaires et lueur des cheminées. Tout est calculé, rien n'est créé (pas d'émetteur, pas d'entité).
    sunset_arene_effets 0 coupe tout.
]]
local V = SunsetArene
local CV = CreateClientConVar("sunset_arene_effets", "1", true, false, "Neige et halos de l'arène GF (0 = rien)")
local FLOCON, HALO = Material("models/sunseteasy/arene_gf/flocon"), Material("models/sunseteasy/arene_gf/halo")
local floor, sin, min, max = math.floor, math.sin, math.min, math.max

-- flocons : toujours autour de l'oeil, chacun tombe dans sa colonne et revient en haut
local NB, LX, LZ, CASE = 260, 900, 420, 32
local F = {}
for i = 1, NB do
    F[i] = { util.SharedRandom("arene_x", 0, LX, i), util.SharedRandom("arene_y", 0, LX, i), util.SharedRandom("arene_z", 0, LZ, i), util.SharedRandom("arene_v", 34, 62, i), util.SharedRandom("arene_t", .9, 1.9, i), util.SharedRandom("arene_p", 0, 6.28, i) }
end
-- cases couvertes par un toit : pas de neige dessous
local COUVERT = {}
for _, a in ipairs(V.Abris) do
    for x = floor(a[1] / CASE), floor(a[2] / CASE) do
        for y = floor(a[3] / CASE), floor(a[4] / CASE) do COUVERT[x * 1000 + y] = a[5] end
    end
end

local P = Vector()
local function neige(o, oeil)
    local t, ex, ey, ez = CurTime(), oeil.x - o.x, oeil.y - o.y, oeil.z - o.z
    local r = EyeAngles():Right()
    local rx, ry = r.x, r.y
    render.SetMaterial(FLOCON)
    mesh.Begin(MATERIAL_QUADS, NB)
    for i = 1, NB do
        local f = F[i]
        local x = ex - LX / 2 + (f[1] + t * 14 + sin(t * .7 + f[6]) * 16 - ex) % LX
        local y = ey - LX / 2 + (f[2] + t * 9 - ey) % LX
        local z = ez - 170 + (f[3] - t * f[4] - ez) % LZ
        local toit = COUVERT[floor(x / CASE) * 1000 + floor(y / CASE)]
        if not (toit and z < toit) and z > 2 and x > -1276 and x < 1276 and y > -892 and y < 892 then
            local dx, dy, dz = x - ex, y - ey, z - ez
            local d = (dx * dx + dy * dy + dz * dz) ^ .5
            local a = 235 * min(1, max(0, (d - 20) / 50)) * min(1, max(0, (440 - d) / 120))
            if a > 4 then
                local s = f[5]
                local ax, ay = rx * s, ry * s
                x, y, z = x + o.x, y + o.y, z + o.z
                P:SetUnpacked(x - ax, y - ay, z + s) mesh.Position(P) mesh.TexCoord(0, 0, 0) mesh.Color(255, 255, 255, a) mesh.AdvanceVertex()
                P:SetUnpacked(x + ax, y + ay, z + s) mesh.Position(P) mesh.TexCoord(0, 1, 0) mesh.Color(255, 255, 255, a) mesh.AdvanceVertex()
                P:SetUnpacked(x + ax, y + ay, z - s) mesh.Position(P) mesh.TexCoord(0, 1, 1) mesh.Color(255, 255, 255, a) mesh.AdvanceVertex()
                P:SetUnpacked(x - ax, y - ay, z - s) mesh.Position(P) mesh.TexCoord(0, 0, 1) mesh.Color(255, 255, 255, a) mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

local CHAUD, BRAISE = Color(255, 190, 105), Color(255, 120, 40)
local function halos(o, oeil)
    render.SetMaterial(HALO)
    local e = oeil - o
    for _, l in ipairs(V.Lampes) do
        local d = l:Distance(e)
        if d < 1300 and d > 24 then
            CHAUD.a = 150 * min(1, (1300 - d) / 400)
            render.DrawSprite(o + l + (e - l) * (10 / d), 62, 62, CHAUD) -- juste devant le verre
        end
    end
    local t = CurTime()
    for i, l in ipairs(V.Feux) do
        local d = l:Distance(e)
        if d < 700 and d > 30 then
            BRAISE.a = 120 + 45 * sin(t * 9 + i) * sin(t * 5.3 + i * 2)
            render.DrawSprite(o + l + (e - l) * (8 / d), 120, 92, BRAISE)
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "SunsetArene.Effets", function(profondeur, ciel)
    if profondeur or ciel or not CV:GetBool() or V.Reflet() then return end
    local ent = V.Decor()
    if not ent then return end
    local o, oeil = ent:GetPos(), EyePos()
    halos(o, oeil)
    neige(o, oeil)
end)

