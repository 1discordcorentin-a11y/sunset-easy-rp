-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_soins.lua
--[[
    Villa sur l'île : se reposer rend de la vie, petit à petit. Sauna, jacuzzi, bain du spa et lits.
    Le serveur soigne une fois par seconde ; le client affiche un petit rappel (cl_conso.lua).
]]
local V = SunsetVilla

-- vie : points rendus par seconde
V.Soins = {
    sauna = { vie = .5, texte = "Sauna" },
    jacuzzi = { vie = .7, texte = "Jacuzzi" },
    bain = { vie = .5, texte = "Bain" },
    lit = { vie = 1, texte = "Repos" },
}

-- Les quatre places allongées : c = là où on vise, siege = où se pose le corps, ang = corps à plat, la tête vers le nord
V.Lits = {}
for _, l in ipairs({ { 616, 156, 204.6 }, { 652, 156, 204.6 }, { -640, 316, 204.6 }, { -608, 316, 204.6 } }) do
    V.Lits[#V.Lits + 1] = { c = { l[1], l[2] - 30, l[3] }, siege = { l[1], l[2] - 84, l[3] }, ang = Angle(0, 0, -90) }
end

-- Le soin qui s'applique à ce joueur, ou rien
function V.SoinDe(ply)
    local d = V.Decor()
    if not d or not ply:Alive() then return end
    local v = ply:GetVehicle()
    if IsValid(v) and v:GetNW2Bool("villa_lit", false) then return V.Soins.lit end
    local p, o = ply:GetPos(), d:GetPos()
    local x, y, z = p.x - o.x, p.y - o.y, p.z - o.z
    if x > 704 and x < 806 and y > -394 and y < -290 and z > 0 and z < 110 then return V.Soins.sauna end
    if (x - 452) ^ 2 + (y + 600) ^ 2 < 3136 and z > -20 and z < 37 then return V.Soins.jacuzzi end
    if x > 690 and x < 792 and y > -570 and y < -430 and z > -60 and z < 0 then return V.Soins.bain end
end

if CLIENT then return end

timer.Create("SunsetVilla.Soins", 1, 0, function()
    for ply in pairs(V.Presents) do
        local s = IsValid(ply) and V.SoinDe(ply)
        if s and ply:Health() < ply:GetMaxHealth() then
            ply.VillaSoin = (ply.VillaSoin or 0) + s.vie
            local n = math.floor(ply.VillaSoin)
            if n > 0 then
                ply.VillaSoin = ply.VillaSoin - n
                ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + n))
            end
        elseif ply.VillaSoin then
            ply.VillaSoin = nil
        end
    end
end)

