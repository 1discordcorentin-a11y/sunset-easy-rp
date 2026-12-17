-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_provider/shared.lua
--[[
    Caisse d'ingredients. Une caisse fournit soit un ingredient fixe
    (platup_crate_<id>), soit l'ingredient n° N du plat du jour
    (platup_crate_autoN) : avec 8 caisses auto, la cuisine est prete
    pour n'importe quel plat de la rotation.
]]--

ENT.Base = "platup_base"
ENT.Type = "anim"
ENT.PrintName = "Caisse d'ingredients"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.PlatupKind = "provider"
ENT.ModelKey = "crate"
ENT.Ingredient = "tomato"
ENT.SlotOffset = Vector(0, 0, -8)
ENT.LabelHeight = 10

-- Ingredient reellement fourni (resout les caisses auto)
function ENT:GetIngredient()
    local s = ((self:GetIng() ~= "" and self:GetIng()) or self.Ingredient or "")
    local n = string.match(s, "^auto:(%d+)$")
    if n then return PlateUp.GetAutoIngredient(tonumber(n)) end
    if PlateUp.Items[s] then return s end
    return nil
end

function ENT:GetAutoIndex()
    local s = ((self:GetIng() ~= "" and self:GetIng()) or self.Ingredient or "")
    return tonumber(string.match(s, "^auto:(%d+)$"))
end

function ENT:GetPersistData()
    return ((self:GetIng() ~= "" and self:GetIng()) or self.Ingredient or "")
end

function ENT:SetPersistData(s)
    if isstring(s) and s ~= "" then self.Ingredient = s end
end

-- Classes derivees (une par ingredient + caisses auto), enregistrees des deux cotes
local function register(sClass, sName, sIng, sCat)
    scripted_ents.Register({
        Base = "platup_provider",
        Type = "anim",
        PrintName = sName,
        Author = "Sunset",
        Category = sCat,
        Spawnable = true,
        AdminOnly = true,
        Ingredient = sIng,
        PlatupKind = "provider",
        ModelKey = "crate",
    }, sClass)
end

for n = 1, 8 do
    register("platup_crate_auto" .. n, "Caisse auto n\194\176" .. n .. " (plat du jour)", "auto:" .. n, "Sunset PlateUp")
end

for id, def in SortedPairs(PlateUp.Items) do
    if def.provider then
        register("platup_crate_" .. id, "Caisse : " .. PlateUp.ProviderName(id), id, "Sunset PlateUp - Ingredients")
    end
end

