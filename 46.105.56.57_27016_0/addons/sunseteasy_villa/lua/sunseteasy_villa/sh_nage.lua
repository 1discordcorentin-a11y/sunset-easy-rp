-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_nage.lua
--[[
    Villa sur l'île : nager dans la piscine, patauger dans les bassins, se brûler sur les braseros.
    L'eau de la villa est un décor, pas de la vraie eau de map : ici on remplace la vitesse du joueur quand il a de l'eau
    jusqu'à la poitrine, et le moteur du jeu garde ses collisions. Tourne des deux côtés (serveur et prédiction du joueur).
    Avancer = nager où on regarde, Saut = remonter, S'accroupir = plonger. Face au bord, on sort tout seul.
]]
local V = SunsetVilla
local FLOTTE = 50   -- de l'eau au-dessus des pieds quand on flotte, la tête dehors
local NAGE = 40     -- à partir de là on nage, en dessous on marche
local min, max, abs, sqrt, exp, sin = math.min, math.max, math.abs, math.sqrt, math.exp, math.sin

-- z = surface. nage : assez profond pour nager. trou : le salon au milieu de la piscine
V.Eaux = {
    { x1 = -480, x2 = 340, y1 = -720, y2 = -330, z = 2, trou = { -190, 90, -660, -450 }, nage = true },
    { cx = 452, cy = -600, r = 55, z = 39.6 },
    { x1 = 690, x2 = 792, y1 = -570, y2 = -430, z = 2.5 },
    { cx = 0, cy = 552, r = 69, z = 14.5 },
    { x1 = -950, x2 = 1010, y1 = -950, y2 = -790, z = -50 },
}

-- Hauteur d'eau au-dessus du point x, y, z (repère de la villa), et le bassin
function V.Eau(x, y, z)
    for _, e in ipairs(V.Eaux) do
        if z < e.z and z > e.z - 120 then
            if e.r then
                if (x - e.cx) ^ 2 + (y - e.cy) ^ 2 < e.r * e.r then return e.z - z, e end
            elseif x > e.x1 and x < e.x2 and y > e.y1 and y < e.y2 then
                local t = e.trou
                if not (t and x > t[1] and x < t[2] and y > t[3] and y < t[4]) then return e.z - z, e end
            end
        end
    end
end

-- Pareil pour un joueur, à ses pieds
function V.EauDe(ply)
    local d = V.Decor()
    if not d then return end
    local o, p = d:GetPos(), ply:GetPos()
    return V.Eau(p.x - o.x, p.y - o.y, p.z - o.z)
end

function V.Nageur(ply)
    if ply:InVehicle() or ply:IsOnGround() or ply:GetMoveType() ~= MOVETYPE_WALK then return false end
    local prof, e = V.EauDe(ply)
    return prof and e.nage and prof > NAGE - 4 or false
end

-- Un bord ou une marche devant : vitesse verticale pour passer dessus, ou rien
local function bord(ply, p, dx, dy, prof, g)
    local a, b = ply:GetHull()
    local t = { start = p, endpos = Vector(p.x + dx * 14, p.y + dy * 14, p.z), mins = a, maxs = b, mask = MASK_PLAYERSOLID, filter = V.SansJoueurs }
    local tr = util.TraceHull(t)
    if not tr.Hit or tr.StartSolid or abs(tr.HitNormal.z) > .4 or tr.HitNormal.x * dx + tr.HitNormal.y * dy > -.5 then return end
    t.endpos = Vector(p.x, p.y, p.z + prof + 16)
    local h = util.TraceHull(t).HitPos
    t.start, t.endpos = h, Vector(h.x + dx * 24, h.y + dy * 24, h.z)
    tr = util.TraceHull(t)
    if tr.Hit then return end
    t.start, t.endpos = tr.HitPos, Vector(tr.HitPos.x, tr.HitPos.y, p.z + 1)
    tr = util.TraceHull(t)
    if not tr.Hit or tr.HitNormal.z < .7 then return end
    local saut = tr.HitPos.z - p.z
    if saut < 2 then return end
    local vz = sqrt(2 * g * (saut + 6))
    return vz, vz / g + .12
end

-- Serveur : joueurs dans la villa ou tout près, remis à jour 4 fois par seconde par SunsetVilla.Bruler (en bas).
-- Tous les autres (la ville entière) sortent d'ici sans aucun calcul. Côté joueur, rien ne change.
local proches = SERVER and setmetatable({}, { __mode = "k" }) or nil

hook.Add("Move", "SunsetVilla.Nage", function(ply, mv)
    if proches and not proches[ply] then return end
    local d = V.Decor()
    if not d or ply:GetMoveType() ~= MOVETYPE_WALK or not ply:Alive() or ply:InVehicle() then return end
    local o, p = d:GetPos(), mv:GetOrigin()
    local prof, e = V.Eau(p.x - o.x, p.y - o.y, p.z - o.z)
    local t, v = CurTime(), mv:GetVelocity()
    local s = ply.VillaSortie
    if s then -- en train de passer le bord : on garde l'élan vers l'avant
        if t < s[1] and t > s[1] - 2 then
            v.x, v.y = s[2], s[3]
            mv:SetVelocity(v)
            return
        end
        ply.VillaSortie = nil
    end
    if not prof or not e.nage or prof < NAGE then return end

    local dt = FrameTime()
    local pesanteur = ply:GetGravity()
    local g = GetConVar("sv_gravity"):GetFloat() * (pesanteur ~= 0 and pesanteur or 1)
    local ang = mv:GetMoveAngles()
    local av, dr = ang:Forward(), ang:Right()
    local f, c = mv:GetForwardSpeed(), mv:GetSideSpeed()
    local l = sqrt(f * f + c * c)
    if l > 1 then f, c = f / l, c / l else f, c = 0, 0 end
    local x, y, z = av.x * f + dr.x * c, av.y * f + dr.y * c, av.z * f
    if z > 0 and prof < FLOTTE + 8 or z < 0 and z > -.35 and prof < FLOTTE + 12 then z = 0 end -- à la surface on y reste, sauf si on regarde vraiment vers le bas
    if mv:KeyDown(IN_JUMP) then z = 1 elseif mv:KeyDown(IN_DUCK) then z = -1 end

    local plat = sqrt(x * x + y * y)
    if plat > .3 and z > -.5 and prof < FLOTTE + 14 then
        local vz, duree = bord(ply, p, x / plat, y / plat, prof, g)
        if vz then
            ply.VillaSortie = { t + duree, x / plat * 110, y / plat * 110 }
            ply:SetGroundEntity(NULL)
            mv:SetVelocity(Vector(x / plat * 110, y / plat * 110, max(vz, 150)))
            return
        end
    end

    local vite = mv:KeyDown(IN_SPEED) and 215 or 150
    local vz = z * vite * .8
    if z == 0 then vz = max(-50, min(55, (prof - FLOTTE) * 3)) + 2.5 * sin(t * 2.2) elseif z > 0 then vz = min(vz, (prof - NAGE - 4) * 6) end
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK)))) -- ni saut ni accroupi du jeu de base
    if ply:IsOnGround() then
        if vz <= 5 then mv:SetMaxClientSpeed(90) return end -- au fond, on marche doucement
        ply:SetGroundEntity(NULL)
        v.z = 150 -- petite poussée pour décoller du fond
    else
        v.z = v.z + g * dt * .5
        v.z = v.z + (vz - v.z) * (1 - exp(-6 * dt))
    end
    local k = 1 - exp(-5 * dt)
    v.x, v.y = v.x + (x * vite - v.x) * k, v.y + (y * vite - v.y) * k
    v.z = v.z + g * dt * .5 -- le moteur enlèvera la pesanteur juste après
    mv:SetVelocity(v)
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
end)

hook.Add("CalcMainActivity", "SunsetVilla.Nage", function(ply)
    if proches and not proches[ply] then return end
    if V.Decor() and V.Nageur(ply) then return ACT_MP_SWIM, -1 end
end)

-- Pas dans l'eau
hook.Add("PlayerFootstep", "SunsetVilla.Nage", function(ply)
    if proches and not proches[ply] then return end
    local prof = V.EauDe(ply)
    if not prof or prof < 2 then return end
    ply:EmitSound(prof > 14 and "player/footsteps/wade" .. math.random(8) .. ".wav" or "player/footsteps/slosh" .. math.random(4) .. ".wav", 70, math.random(95, 106), .45)
    return true
end)

if CLIENT then return end

-- Plonger ne fait pas mal
hook.Add("GetFallDamage", "SunsetVilla.Nage", function(ply)
    local prof = V.EauDe(ply)
    if prof and prof > 20 then return 0 end
end)

-- ------------------------------------------------------------ les deux braseros brûlent
local FEUX = { { -645, -500, 43, -9 }, { -50, -575, 37, -3.5 } } -- x, y, rayon (élargi de la moitié du joueur), dessus
local LARGE, HAUT = 400, 1000 -- marge autour de la villa : plus que ce qu'on parcourt (ou tombe) entre deux passages
timer.Create("SunsetVilla.Bruler", .25, 0, function()
    local d, a, b = V.Decor(), V.Min, V.Max
    if not d or not a then return end
    local o = d:GetPos()
    local ox, oy, oz = o.x, o.y, o.z
    for _, ply in ipairs(player.GetAll()) do
        local p = ply:GetPos()
        local x, y, z = p.x - ox, p.y - oy, p.z - oz
        local pres = x > a.x - LARGE and x < b.x + LARGE and y > a.y - LARGE and y < b.y + LARGE and z > a.z - HAUT and z < b.z + HAUT
        proches[ply] = pres or nil
        if pres and ply:Alive() and ply:GetMoveType() == MOVETYPE_WALK and not ply:InVehicle() then
            if z > -100 and z < 60 and y < -300 then
                if ply:IsOnFire() then
                    if (V.Eau(x, y, z) or 0) > 12 then ply:Extinguish() end -- l'eau éteint
                else
                    for _, f in ipairs(FEUX) do
                        if (x - f[1]) ^ 2 + (y - f[2]) ^ 2 < f[3] * f[3] and z > f[4] - 4 and z < f[4] + 34 then
                            ply:Ignite(2.5)
                            break
                        end
                    end
                end
            end
        end
    end
end)

