-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_cadeau_chasse.lua
--[[
    SunsetEasyRP - Saisons
    Entite : cadeau cache de la chasse aux cadeaux (Noel)

    Meme comportement que la citrouille cachee (entite de base), seul le modele change.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "sunseteasy_citrouille_chasse"
ENT.PrintName = "Cadeau caché"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.Modele = "models/sunseteasy_saisons/cadeau.mdl"

if SERVER then
    hook.Add("canPocket", "SunsetSaisons:ChasseCadeau", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_cadeau_chasse" then return false, "Cadeau" end
    end)
end

