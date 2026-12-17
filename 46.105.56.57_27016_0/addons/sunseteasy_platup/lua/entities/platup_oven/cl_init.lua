-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_oven/cl_init.lua
include("shared.lua")


local function cookState(self)
    local sType = self:GetPType()
    local bFire = self:GetFire()
    local bHot = sType == "burn" or bFire
    local bOn = sType == "cook" or sType == "done" or bHot
    return bOn, bHot
end

-- Intérieur "allumé" pendant la cuisson : les parois de la cavité sont recouvertes de
-- panneaux jaune chaud rendus sans éclairage (la lumière dynamique seule n'accroche
-- pas les parois du modèle). Rouge-orangé quand ça brûle. Four éteint : parois sombres.
local cWallOn = Color(255, 196, 96)
local cWallHot = Color(255, 120, 45)

function ENT:DrawExtra()
    local bOn, bHot = cookState(self)
    if not bOn then return end

    local fPulse = 0.85 + 0.15 * math.sin(CurTime() * 2.5)
    local base = bHot and cWallHot or cWallOn
    local col = Color(base.r * fPulse, base.g * fPulse, base.b * fPulse)
    local fwd, right, up = self:GetForward(), self:GetRight(), self:GetUp()
    render.SetColorMaterial()
    -- cavité : x -6..19, y -12..12, z 11..25 (repère modèle, origine au sol)
    render.DrawQuadEasy(self:FloorToWorld(Vector(-6.3, 0, 18)), fwd, 24, 14, col, 0)        -- fond
    render.DrawQuadEasy(self:FloorToWorld(Vector(6, 0, 11.15)), up, 24, 24, col, 0)        -- sol (la grille reste visible dessus)
    render.DrawQuadEasy(self:FloorToWorld(Vector(6, 0, 24.85)), -up, 24, 24, col, 0)       -- plafond
    render.DrawQuadEasy(self:FloorToWorld(Vector(6, 12.3, 18)), right, 24, 14, col, 0)     -- paroi gauche (y +12)
    render.DrawQuadEasy(self:FloorToWorld(Vector(6, -12.3, 18)), -right, 24, 14, col, 0)   -- paroi droite (y -12)

    local dl = DynamicLight(self:EntIndex())
    if dl then
        dl.pos = self:FloorToWorld(Vector(8, 0, 19))
        dl.r = 255
        dl.g = bHot and 90 or 170
        dl.b = 50
        dl.brightness = 2.2
        dl.decay = 1000
        dl.size = 60
        dl.dietime = CurTime() + 0.2
    end
end

-- Pas de vitre : la porte est une simple ouverture sur la cavité (choix du user).
-- L'étiquette est gérée par platup_base (DrawTranslucent par défaut).

