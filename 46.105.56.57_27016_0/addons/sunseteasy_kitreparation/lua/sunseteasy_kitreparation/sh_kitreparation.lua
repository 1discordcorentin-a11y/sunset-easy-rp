-- oink.industries
-- lua source: addons/sunseteasy_kitreparation/lua/sunseteasy_kitreparation/sh_kitreparation.lua
--[[
    SunsetEasyRP - Kit de reparation
    Fonctions partagees : vehicule vise, etat, proprietaire, conditions de reparation
]]--

SunsetKitRepa = SunsetKitRepa or {}
local C = SunsetKitRepa.Config

function SunsetKitRepa:Argent(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return string.Comma(n) .. " $"
end

-- Vehicule SVMod (siege conducteur) correspondant a une entite : un siege
-- passager renvoie sa voiture.
function SunsetKitRepa:Vehicule(ent)
    if not IsValid(ent) or not SVMOD or not SVMOD.IsVehicle or not SVMOD:IsVehicle(ent) then return end
    if ent.SV_IsPassengerSeat and ent:SV_IsPassengerSeat() then
        local eConducteur = ent:SV_GetDriverSeat()
        if IsValid(eConducteur) then return eConducteur end
    end
    return ent
end

-- Etat du vehicule en % (0 = detruit, 100 = neuf)
function SunsetKitRepa:Etat(veh)
    local iMax = veh:SV_GetMaxHealth()
    if not iMax or iMax <= 0 then return 100 end
    return math.Clamp(veh:SV_GetHealth() / iMax * 100, 0, 100)
end

-- Le joueur peut-il reparer ce vehicule avec SON kit ?
-- Serveur : proprietaire du concessionnaire (RCDOwner). Partout : cles DarkRP
-- (proprietaire ou co-proprietaire) ou proprietaire CPPI.
function SunsetKitRepa:EstAMoi(ply, veh)
    if not C.SeulementSesVehicules then return true end
    if veh.RCDOwner == ply then return true end
    if veh.isKeysOwnedBy and veh:isKeysOwnedBy(ply) then return true end
    if veh.CPPIGetOwner and veh:CPPIGetOwner() == ply then return true end
    return false
end

-- Vehicule vise a portee de main (nil + message sinon)
function SunsetKitRepa:Cible(ply)
    local vOeil = ply:GetShootPos()
    local tr = util.TraceLine({ start = vOeil, endpos = vOeil + ply:GetAimVector() * C.Portee, filter = ply })
    local veh = self:Vehicule(tr.Entity)
    if not veh then return nil, "Visez votre véhicule, de près, pour le réparer." end
    return veh
end

function SunsetKitRepa:PeutReparer(ply, veh)
    if not self:EstAMoi(ply, veh) then return false, "Ce n'est pas votre véhicule." end
    if veh.SV_GetAllPlayers and #veh:SV_GetAllPlayers() > 0 then return false, "Le véhicule doit être vide." end
    if self:Etat(veh) >= 100 then return false, "Ce véhicule est déjà en parfait état." end
    return true
end

-- Mecaniciens en service (meme liste de metiers que le remorquage du concessionnaire)
function SunsetKitRepa:NombreMecanos()
    local tMetiers = (RCD and RCD.SunsetGarage and RCD.SunsetGarage.MetiersMecano)
        or (MKMecanic and MKMecanic.Config and MKMecanic.Config.MechanicsJobs) or {}
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        if tMetiers[team.GetName(p:Team())] then n = n + 1 end
    end
    return n
end

