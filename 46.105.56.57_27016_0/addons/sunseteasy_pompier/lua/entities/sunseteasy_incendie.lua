-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/entities/sunseteasy_incendie.lua
--[[
    SunsetEasyRP - Pompiers
    Entite : source des brulures

    Entite ponctuelle invisible (aucun reseau, aucun Think) qui signe les degats
    du feu. Ils ne peuvent pas venir du monde : gProtect ("Desactiver les degats
    du monde", actif par defaut) annule tout degat dont l'attaquant est le monde.
    Elle donne aussi un nom propre dans les logs et le fil des morts : "Incendie".
]]--

AddCSLuaFile()

ENT.Type      = "point"
ENT.PrintName = "Incendie"
ENT.Author    = "SunsetEasyRP"
ENT.Spawnable = false

