-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/sunseteasy_ppa/sh_ppa.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Fonctions partagees
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config

-- Le joueur a-t-il ce permis ? (NWBool : lisible par tous, pour le controle police)
function SunsetPPA:APermis(pPlayer, sPermis)
    if not IsValid(pPlayer) then return false end
    if pPlayer:GetNWBool("SunsetPPA:" .. sPermis, false) then return true end
    if sPermis == "leger" and C.LourdInclutLeger and pPlayer:GetNWBool("SunsetPPA:lourd", false) then
        return true
    end
    return false
end

-- Categorie d'une arme : "leger", "lourd" ou nil (aucun permis)
function SunsetPPA:CategorieArme(sClass)
    if not sClass then return nil end
    local v = C.Armes[sClass]
    if v ~= nil then return v or nil end

    local tWep = weapons.GetStored(sClass)
    if not tWep then return nil end
    local sHold = string.lower(tWep.HoldType or "")
    if C.TenuesLeger[sHold] then return "leger" end
    if C.TenuesLourd[sHold] then return "lourd" end
    return nil
end

-- Le joueur est-il en train de passer l'epreuve ?
function SunsetPPA:EnEpreuve(pPlayer)
    return IsValid(pPlayer) and pPlayer:GetNWBool("SunsetPPA:Epreuve", false)
end

function SunsetPPA:EstStaff(pPlayer)
    if not IsValid(pPlayer) then return true end -- console serveur
    if pPlayer:IsSuperAdmin() then return true end
    return C.RangsStaff[pPlayer:GetUserGroup()] == true
end

function SunsetPPA:Argent(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return string.Comma(n) .. " $"
end

-- Pendant l'epreuve le tireur reste a son poste : on coupe les deplacements
-- et le saut (partage : pas de saccade de prediction cote client).
-- SUNSET PERF 29/10/2026 : capture du 28/10 23h47 (74 joueurs) : ce SetupMove
-- coute 0,060 ms/tick cote serveur (chaque commande de chaque joueur), pour un
-- GetNWBool presque toujours faux (une epreuve a la fois). Cote serveur,
-- sv_ppa.lua, seul a ecrire ce NWBool, en tient une copie dans
-- SunsetPPA.tEpreuve : les autres joueurs sortent sur une lecture de table.
-- Tant que sv_ppa.lua n'annonce pas sa copie (bMiroirEpreuve), et cote client,
-- c'est le NWBool comme avant. Meme blocage dans tous les cas.
local PPA = SunsetPPA
hook.Add("SetupMove", "SunsetPPA:Immobile", function(pPlayer, mv)
    if PPA.bMiroirEpreuve then
        if not PPA.tEpreuve[pPlayer] then return end
    elseif not pPlayer:GetNWBool("SunsetPPA:Epreuve", false) then
        return
    end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
    local v = mv:GetVelocity()
    mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
end)

