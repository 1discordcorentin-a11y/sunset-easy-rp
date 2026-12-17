-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/sh_loisirs.lua
--[[
    SunsetEasyRP - Saisons
    Loisirs d'hiver (partage) : patinoire, grande roue, genoux du Pere Noel

    Un joueur "en loisir" a un mode (NW2Int Saisons.Loisir, recu avec sa position : sinon le client
    continue un instant l'ancien deplacement et sa vue saute a la sortie) : son deplacement est
    calcule ici, a l'identique sur le serveur et sur son client, sans physique ni entite qui bouge.
      - patinoire : glisse sur la glace, enferme par les bandes (rectangle a coins arrondis) ;
      - grande roue : colle au siege de sa nacelle, dont la place est une formule du temps ;
      - genoux : assis sur le Pere Noel, le temps de la photo ;
      - luge : glisse sur le relief de la carte (une trace par tick), portes comptees par le serveur.
    Mur invisible de la patinoire : un joueur a pied est repousse hors de la glace. Pas d'entite,
    donc rien n'arrete les balles ni les voitures (les bandes du modele s'en chargent).
]]--

local C = SunsetSaisons.Config
local P, R, PN, L = C.Patinoire, C.Roue, C.Photo.PereNoel, C.Luge

SunsetSaisons.LoisirPatine, SunsetSaisons.LoisirRoue, SunsetSaisons.LoisirGenoux, SunsetSaisons.LoisirLuge = 1, 2, 3, 4
local PATINE, ROUE, GENOUX, LUGE = 1, 2, 3, 4
local VUE_ASSIS = Vector(0, 0, 32)
SunsetSaisons.ArmeLoisir = "sunseteasy_mains_loisir"

function SunsetSaisons:ModeLoisir(pPlayer)
    return pPlayer:GetNW2Int("Saisons.Loisir", 0)
end

-- Distance signee au bord de la glace (negative dessus) et normale vers l'exterieur
function SunsetSaisons:BordPatinoire(x, y)
    local px, py = x - P.Pos.x, y - P.Pos.y
    local qx, qy = math.abs(px) - (P.DemiX - P.Rayon), math.abs(py) - (P.DemiY - P.Rayon)
    local sx, sy = px < 0 and -1 or 1, py < 0 and -1 or 1
    if qx > 0 and qy > 0 then
        local f = math.sqrt(qx * qx + qy * qy)
        return f - P.Rayon, sx * qx / f, sy * qy / f
    end
    if qx > qy then return qx - P.Rayon, sx, 0 end
    return qy - P.Rayon, 0, sy
end

-- ---------------------------------------------------------------------------
-- Grande roue : tout se deduit de CurTime
-- ---------------------------------------------------------------------------
local STEP = 360 / R.Nacelles
local vAxe, aYaw
local function Recalculer()
    vAxe = R.Pos + Vector(0, 0, R.Axe)
    aYaw = Angle(0, R.Yaw, 0)
end
Recalculer()
hook.Add("SunsetSaisons.Placements", "SunsetSaisons:LoisirsSh", Recalculer)   -- roue deplacee a l'outil

function SunsetSaisons:AngleRoue(t)
    return (t % R.Tour) / R.Tour * 360
end

-- Angle de la nacelle i (0 a Nacelles - 1) : 0 = en haut, 180 = en bas
function SunsetSaisons:AngleNacelle(i, t)
    return (self:AngleRoue(t) + i * STEP) % 360
end

function SunsetSaisons:PivotNacelle(i, t)
    return vAxe + Angle(0, R.Yaw, self:AngleNacelle(i, t)):Up() * R.Rayon
end

-- Nacelle visee par le joueur (a portee de bras), nil sinon
function SunsetSaisons:NacelleVisee(pPlayer)
    local vEye = pPlayer:EyePos()
    if vEye:DistToSqr(vAxe) > (R.Rayon + 500) ^ 2 then return end
    local vDir, t, iBest, fBest = pPlayer:GetAimVector(), CurTime(), nil, R.Portee
    for i = 0, R.Nacelles - 1 do
        local vD = self:PivotNacelle(i, t) - vEye
        vD.z = vD.z - R.CentreNacelle
        local fDevant = vD:Dot(vDir)
        if fDevant > 0 and fDevant < fBest and vD:LengthSqr() - fDevant * fDevant < R.RayonNacelle * R.RayonNacelle then
            iBest, fBest = i, fDevant
        end
    end
    return iBest
end

function SunsetSaisons:SiegeRoue(i, iSiege, t)
    local v = R.Sieges[iSiege]
    if not v then return vAxe end
    local vL = Vector(v.x, v.y, v.z)
    vL:Rotate(aYaw)
    return self:PivotNacelle(i, t) + vL
end

-- ---------------------------------------------------------------------------
-- Deplacements
-- ---------------------------------------------------------------------------
local function Patiner(pPlayer, mv)
    local o, v = mv:GetOrigin(), mv:GetVelocity()
    local fBord = SunsetSaisons:BordPatinoire(o.x, o.y)
    if fBord > 200 then return end     -- teleporte par le staff : le serveur le sort du mode
    local dt = FrameTime()
    v.z = 0
    local f, s = mv:GetForwardSpeed(), mv:GetSideSpeed()
    if f ~= 0 or s ~= 0 then
        local a = Angle(0, mv:GetMoveAngles().y, 0)
        local vD = a:Forward() * f + a:Right() * s
        vD:Normalize()
        v:Add(vD * P.Accel * dt)
    end
    v:Mul(math.max(0, 1 - (mv:KeyDown(IN_DUCK) and P.Frein or P.Glisse) * dt))
    local fMax = mv:KeyDown(IN_SPEED) and P.VitesseSprint or P.VitesseMax
    local fV = v:Length()
    if fV > fMax then v:Mul(fMax / fV) end
    o:Add(v * dt)
    o.z = P.Pos.z + P.Glace
    -- bandes : 16 u de marge pour le corps, on rebondit un peu
    local d, nx, ny = SunsetSaisons:BordPatinoire(o.x, o.y)
    if d > -16 then
        o.x = o.x - nx * (d + 16)
        o.y = o.y - ny * (d + 16)
        local fN = v.x * nx + v.y * ny
        if fN > 0 then
            local k = fN * (1 + P.Rebond)
            v.x = v.x - nx * k
            v.y = v.y - ny * k
        end
    end
    mv:SetVelocity(v)
    mv:SetOrigin(o)
    return true
end

local function Attendu(pPlayer, iMode)
    if iMode == ROUE then
        return SunsetSaisons:SiegeRoue(pPlayer:GetNW2Int("Saisons.LoisirA", 0), pPlayer:GetNW2Int("Saisons.LoisirB", 1), CurTime())
    end
    local eNoel = pPlayer:GetNW2Entity("Saisons.LoisirE")
    if IsValid(eNoel) then return eNoel:LocalToWorld(PN.Genoux) end
end

-- Axe de la piste : ligne brisee depart -> portes -> arrivee quand le trace a ete dessine a l'outil
-- (Config.Luge.Axe), sinon la droite depart -> arrivee. Abscisse le long de la descente, ecart lateral.
local tSeg, fLugeLong = {}, 0

function SunsetSaisons:ConstruireAxeLuge()
    local tP = L.Axe or { L.Depart, L.Arrivee }
    tSeg, fLugeLong = {}, 0
    for i = 1, #tP - 1 do
        local a, b = tP[i], tP[i + 1]
        local u = Vector(b.x - a.x, b.y - a.y, 0)
        local f = u:Length()
        if f > 1 then
            u:Mul(1 / f)
            tSeg[#tSeg + 1] = { x = a.x, y = a.y, u = u, v = Vector(-u.y, u.x, 0), long = f, s0 = fLugeLong }
            fLugeLong = fLugeLong + f
        end
    end
    if #tSeg == 0 then        -- trace sans longueur : on garde quelque chose d'utilisable
        tSeg[1] = { x = L.Depart.x, y = L.Depart.y, u = Vector(1, 0, 0), v = Vector(0, 1, 0), long = 1, s0 = 0 }
        fLugeLong = 1
    end
end
SunsetSaisons:ConstruireAxeLuge()

-- abscisse, ecart lateral, puis sens de la descente et cote, sur le troncon le plus proche
function SunsetSaisons:AxeLuge(x, y)
    local gB, sB, lB, dB
    local n = #tSeg
    for i = 1, n do
        local g = tSeg[i]
        local dx, dy = x - g.x, y - g.y
        local s, l = dx * g.u.x + dy * g.u.y, dx * g.v.x + dy * g.v.y
        local c = s
        if i > 1 and c < 0 then c = 0 end           -- avant le depart / apres l'arrivee : on prolonge
        if i < n and c > g.long then c = g.long end
        local d = (s - c) * (s - c) + l * l
        if not dB or d < dB then gB, sB, lB, dB = g, g.s0 + c, l, d end
    end
    return sB, lB, gB.u, gB.v
end

function SunsetSaisons:LongueurLuge()
    return fLugeLong
end

local function Glisser(pPlayer, mv)
    pPlayer.bLoisirAssis = true
    pPlayer:SetCurrentViewOffset(VUE_ASSIS)
    local o, v = mv:GetOrigin(), mv:GetVelocity()
    local dt = FrameTime()
    v.z = 0
    local tr = util.TraceLine({ start = o + Vector(0, 0, 80), endpos = o - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
    local vN = tr.Hit and tr.HitNormal or vector_up
    if CurTime() >= pPlayer:GetNW2Float("Saisons.LoisirT", 0) then
        v.x = v.x + vN.x * L.Gravite * dt
        v.y = v.y + vN.y * L.Gravite * dt
        -- gauche / droite : la luge tourne, sans rien ajouter a sa vitesse
        local s = mv:GetSideSpeed()
        if s ~= 0 then
            local a = math.rad((s > 0 and -1 or 1) * L.Virage * dt)
            local c, n = math.cos(a), math.sin(a)
            v.x, v.y = v.x * c - v.y * n, v.x * n + v.y * c
        end
        local f = mv:GetForwardSpeed()
        local fV = v:Length()
        if f < 0 then
            v:Mul(math.max(0, 1 - L.Frein * dt))
        elseif f > 0 and fV < L.VitessePoussee then
            local a = Angle(0, mv:GetMoveAngles().y, 0):Forward()
            v:Add(a * L.Poussee * dt)
        end
        v:Mul(math.max(0, 1 - L.Glisse * dt))
        fV = v:Length()
        if fV > L.VitesseMax then v:Mul(L.VitesseMax / fV) end
    else
        v:Mul(0)
    end
    o.x, o.y = o.x + v.x * dt, o.y + v.y * dt
    -- bords du couloir : on est renvoye vers l'axe
    local fS, fL, vLugeU, vLugeV = SunsetSaisons:AxeLuge(o.x, o.y)
    if math.abs(fL) > L.Couloir then
        local fSens = fL > 0 and 1 or -1
        o.x = o.x - vLugeV.x * (fL - fSens * L.Couloir)
        o.y = o.y - vLugeV.y * (fL - fSens * L.Couloir)
        local fN = (v.x * vLugeV.x + v.y * vLugeV.y) * fSens
        if fN > 0 then
            v.x = v.x - vLugeV.x * fSens * fN * 1.4
            v.y = v.y - vLugeV.y * fSens * fN * 1.4
        end
    end
    if fS < -150 then
        o.x = o.x + vLugeU.x * (-150 - fS)
        o.y = o.y + vLugeU.y * (-150 - fS)
    end
    if tr.Hit then
        local dx, dy = o.x - tr.HitPos.x, o.y - tr.HitPos.y
        o.z = tr.HitPos.z - (vN.x * dx + vN.y * dy) / math.max(vN.z, 0.3) + L.Siege
    end
    mv:SetVelocity(v)
    mv:SetOrigin(o)
    if SERVER then SunsetSaisons:ControleLuge(pPlayer, fS, fL) end
    return true
end

-- Grande roue : les 4 sieges d'une nacelle sont a une largeur de joueur l'un de l'autre. Les joueurs
-- voisins se touchent, le serveur les ecarte, Move les remet au siege : la vue tremble. On les rend
-- traversables le temps du tour, et on remet leur collision une fois descendus et sans personne collee.
-- Meme chose pour l'ombre physique du joueur : en bas, elle frotte la barriere du socle, la physique la
-- repousse et ramene le joueur avec elle, Move le remet au siege : le personnage gigote.
local function OmbrePhysique(pPlayer, bCollision)
    local oPhys = pPlayer:GetPhysicsObject()
    if IsValid(oPhys) and oPhys:IsCollisionEnabled() ~= bCollision then oPhys:EnableCollisions(bCollision) end
end

local function TraverserRoue(pPlayer)
    OmbrePhysique(pPlayer, false)     -- a chaque tick : le moteur peut recreer l'ombre (modele change...)
    if pPlayer.iLoisirCollision then return end
    pPlayer.iLoisirCollision = pPlayer:GetCollisionGroup()
    pPlayer:SetCollisionGroup(COLLISION_GROUP_WEAPON)
end

local function RemettreCollision(pPlayer)
    local t = CurTime()
    if (pPlayer.fLoisirCollision or 0) > t then return end
    pPlayer.fLoisirCollision = t + 0.25
    if pPlayer:Alive() then
        local v = pPlayer:GetPos()
        for _, p in player.Iterator() do
            if p ~= pPlayer and p:Alive() and p:GetPos():DistToSqr(v) < 1600 then return end
        end
    end
    if pPlayer:GetCollisionGroup() == COLLISION_GROUP_WEAPON then pPlayer:SetCollisionGroup(pPlayer.iLoisirCollision) end
    OmbrePhysique(pPlayer, true)
    pPlayer.iLoisirCollision = nil
end

hook.Add("Move", "SunsetSaisons:Loisir", function(pPlayer, mv)
    local iMode = pPlayer:GetNW2Int("Saisons.Loisir", 0)
    if iMode == 0 then
        if pPlayer.bLoisirAssis then    -- la vue reprend sa hauteur
            pPlayer.bLoisirAssis = nil
            pPlayer:SetCurrentViewOffset(pPlayer:GetViewOffset())
        end
        if SERVER and pPlayer.iLoisirCollision then RemettreCollision(pPlayer) end
        return
    end
    if iMode == PATINE then return Patiner(pPlayer, mv) end
    if iMode == LUGE then return Glisser(pPlayer, mv) end
    if SERVER and iMode == ROUE then TraverserRoue(pPlayer) end
    local v = Attendu(pPlayer, iMode)
    if not v then return end
    -- le mouvement du moteur ne tourne plus : c'est a nous de baisser la vue
    pPlayer.bLoisirAssis = true
    pPlayer:SetCurrentViewOffset(VUE_ASSIS)
    if SERVER and mv:GetOrigin():DistToSqr(v) > 160000 and (pPlayer.LoisirDepuis or 0) < CurTime() then
        pPlayer.LoisirFin = 0     -- deplace par le staff : le serveur le sort du mode
        return
    end
    mv:SetOrigin(v)
    mv:SetVelocity(vector_origin)
    return true
end)

-- Mur invisible : a pied, on ne franchit pas les bandes, meme en sautant depuis un toit de voiture
local fProchain, bPatinoire = 0, false

hook.Add("FinishMove", "SunsetSaisons:Mur", function(pPlayer, mv)
    local t = CurTime()
    if t > fProchain then
        fProchain = t + 1
        bPatinoire = P.Actif and SunsetSaisons:Saison() == "hiver"
    end
    if not bPatinoire or pPlayer:GetMoveType() ~= MOVETYPE_WALK then return end
    local o = mv:GetOrigin()
    if o.z > P.MurHauteur or pPlayer:GetNW2Int("Saisons.Loisir", 0) ~= 0 then return end
    local d, nx, ny = SunsetSaisons:BordPatinoire(o.x, o.y)
    if d >= P.Bande then return end
    o.x = o.x + nx * (P.Bande - d)
    o.y = o.y + ny * (P.Bande - d)
    mv:SetOrigin(o)
    local v = mv:GetVelocity()
    local fN = v.x * nx + v.y * ny
    if fN < 0 then
        v.x = v.x - nx * fN
        v.y = v.y - ny * fN
        mv:SetVelocity(v)
    end
end)

-- ---------------------------------------------------------------------------
-- Animation et armes
-- ---------------------------------------------------------------------------
hook.Add("CalcMainActivity", "SunsetSaisons:Loisir", function(pPlayer, vVel)
    local iMode = pPlayer:GetNW2Int("Saisons.Loisir", 0)
    if iMode == 0 then return end
    if iMode == PATINE then
        return vVel:Length2DSqr() > 900 and ACT_MP_WALK or ACT_MP_STAND_IDLE, -1
    end
    return ACT_MP_STAND_IDLE, pPlayer:LookupSequence("sit")
end)

hook.Add("PlayerSwitchWeapon", "SunsetSaisons:Loisir", function(pPlayer, _, wNew)
    if pPlayer:GetNW2Int("Saisons.Loisir", 0) == 0 then return end
    if IsValid(wNew) and wNew:GetClass() == SunsetSaisons.ArmeLoisir then return end
    return true
end)

hook.Add("PlayerFootstep", "SunsetSaisons:Loisir", function(pPlayer)
    if pPlayer:GetNW2Int("Saisons.Loisir", 0) ~= 0 then return true end
end)

