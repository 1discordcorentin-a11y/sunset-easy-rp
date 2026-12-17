-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/sh_feu.lua
--[[
    SunsetEasyRP - Pompiers
    Partage : trajectoire du jet d'eau, taille des foyers, utilitaires

    La trajectoire est calculee de la meme facon des deux cotes : le serveur
    s'en sert pour eteindre, le client pour dessiner le jet. Les vecteurs du
    tableau de sortie sont reutilises d'un appel a l'autre (aucune allocation
    une fois le tableau rempli).
]]--

local C = SunsetPompier.Config

SunsetPompier.Lances = SunsetPompier.Lances or {}   -- client : lances existantes (registre du SWEP)
SunsetPompier.LANCE_CLASS = "weapon_sunseteasy_lance"
SunsetPompier.LANCE_MODEL = "models/sunseteasy_pompier/lance_incendie.mdl"

function SunsetPompier:Log(sFormat, ...)
    MsgC(Color(255, 110, 40), "[Pompiers] ", color_white, string.format(sFormat, ...) .. "\n")
end

-- Munition du cocktail Molotov (a declarer des deux cotes pendant l'initialisation)
hook.Add("Initialize", "SunsetPompier:Munitions", function()
    game.AddAmmoType({ name = "sunseteasy_molotov", dmgtype = DMG_BURN, maxcarry = 5 })
    if CLIENT then language.Add("sunseteasy_molotov_ammo", "Cocktails Molotov") end
end)

-- ---------------------------------------------------------------------------
-- Taille d'un foyer selon son intensite (0-100)
-- ---------------------------------------------------------------------------
local fRMin, fRSpan = C.RadiusMin, C.RadiusMax - C.RadiusMin
local fHMin, fHSpan = C.HeightMin, C.HeightMax - C.HeightMin

function SunsetPompier.FireRadius(fIntensity)
    return fRMin + fRSpan * fIntensity * 0.01
end

function SunsetPompier.FireHeight(fIntensity)
    return fHMin + fHSpan * fIntensity * 0.01
end

-- ---------------------------------------------------------------------------
-- Staff (allume-feu de test, commandes)
-- ---------------------------------------------------------------------------
function SunsetPompier:IsStaff(pPlayer)
    if not IsValid(pPlayer) then return true end   -- console serveur
    if pPlayer:IsSuperAdmin() then return true end
    return C.FireStarterRanks[pPlayer:GetUserGroup()] == true
end

-- Pose des points de la carte (outil) : rangs plus restreints que l'allume-feu
function SunsetPompier:CanEdit(pPlayer)
    if not IsValid(pPlayer) then return true end
    if pPlayer:IsSuperAdmin() then return true end
    return C.EditRanks[pPlayer:GetUserGroup()] == true
end

-- Hauteur visee pour une zone de mega-feu (3e clic de l'outil) : altitude du point de
-- la verticale passant par le centre de la zone le plus proche du rayon de visee.
-- Ne depend donc pas de ce que le viseur touche derriere (immeuble du fond, ciel...).
-- Renvoie nil si l'on vise a la verticale exacte ou vers l'arriere.
function SunsetPompier.ZoneAimZ(vEye, vDir, vA, vB)
    local cx, cy = (vA.x + vB.x) * 0.5, (vA.y + vB.y) * 0.5
    local wx, wy, wz = vEye.x - cx, vEye.y - cy, vEye.z
    local b = vDir.z
    local fDen = 1 - b * b
    if fDen < 0.0004 then return nil end
    local d = vDir.x * wx + vDir.y * wy + vDir.z * wz
    local s = (b * wz - d) / fDen          -- position sur le rayon
    if s <= 0 then return nil end
    return (wz - b * d) / fDen              -- altitude sur la verticale
end

-- Bornes verticales d'une zone : entre les coins et l'altitude visee (vers le haut OU le bas)
function SunsetPompier.ZoneBornes(vA, vB, fZ)
    local fBas, fHaut = math.min(vA.z, vB.z), math.max(vA.z, vB.z)
    if fZ then fBas, fHaut = math.min(fBas, fZ), math.max(fHaut, fZ) end
    return fBas - 16, fHaut
end

local function FindType(tList, sId)
    for _, t in ipairs(tList) do if t.id == sId then return t end end
    return nil
end
function SunsetPompier:DepartType(sId) return FindType(C.DepartTypes, sId) or C.DepartTypes[1] end
function SunsetPompier:RondeType(sId) return FindType(C.RondeTypes, sId) or C.RondeTypes[1] end

-- Metier de pompier (globales DarkRP resolues a l'appel : les metiers sont crees apres cet addon)
function SunsetPompier:IsFirefighter(pPlayer, iTeam)
    iTeam = iTeam or pPlayer:Team()
    for _, sTeam in ipairs(C.FirefighterTeams) do
        if _G[sTeam] == iTeam then return true end
    end
    return false
end

-- Un foyer a moins de fDist de vPos ? (serveur : foyers reels ; client : foyers recus)
function SunsetPompier:HasFireNear(vPos, fDist)
    local tFires
    if SERVER then tFires = self.GetFires and self:GetFires() else tFires = self.ClientFires end
    if not tFires then return false end
    local x, y, z = vPos.x, vPos.y, vPos.z
    local fDist2 = fDist * fDist
    for _, f in pairs(tFires) do
        local p = f.pos
        local dx, dy, dz = p.x - x, p.y - y, p.z - z
        if dx * dx + dy * dy + dz * dz < fDist2 then return true end
    end
    return false
end

-- ---------------------------------------------------------------------------
-- Depart du jet : devant les yeux, un peu a droite et en dessous (la lance est
-- tenue a la hanche). Le client relie ensuite visuellement ce point au bout
-- de la lance.
-- ---------------------------------------------------------------------------
function SunsetPompier:StreamStart(pPlayer)
    local aEye = pPlayer:EyeAngles()
    local vDir = aEye:Forward()
    return pPlayer:GetShootPos() + vDir * 18 + aEye:Right() * 4.5 - aEye:Up() * 6, vDir
end

-- ---------------------------------------------------------------------------
-- Trajectoire du jet (diffuse : Config.Jet)
--   tOut : tableau de Vector reutilises (rempli de 1 a n)
--   Retour : n, bTouche, vNormale, eTouchee
-- ---------------------------------------------------------------------------
local tResult = {}
local tTrace = { mask = bit.bor(MASK_SHOT, CONTENTS_WATER), output = tResult }

function SunsetPompier:WaterPath(vOrigin, vDir, pFilter, tOut)
    local P = C.Jet
    local fDt, fKeep, fGravity = P.dt, 1 - P.drag * P.dt, P.gravity
    local fSpeed = P.speed
    local vx, vy, vz = vDir.x * fSpeed, vDir.y * fSpeed, vDir.z * fSpeed
    local x, y, z = vOrigin.x, vOrigin.y, vOrigin.z

    local vFirst = tOut[1]
    if not vFirst then vFirst = Vector() tOut[1] = vFirst end
    vFirst:SetUnpacked(x, y, z)

    tTrace.filter = pFilter
    local n = 1
    for _ = 1, P.steps do
        vx, vy = vx * fKeep, vy * fKeep
        vz = vz * fKeep - fGravity * fDt
        local nx, ny, nz = x + vx * fDt, y + vy * fDt, z + vz * fDt

        local vNext = tOut[n + 1]
        if not vNext then vNext = Vector() tOut[n + 1] = vNext end
        vNext:SetUnpacked(nx, ny, nz)

        tTrace.start = tOut[n]
        tTrace.endpos = vNext
        util.TraceLine(tTrace)
        n = n + 1

        if tResult.Hit then
            vNext:Set(tResult.HitPos)
            return n, true, Vector(tResult.HitNormal), tResult.Entity
        end
        x, y, z = nx, ny, nz
    end

    return n, false
end

