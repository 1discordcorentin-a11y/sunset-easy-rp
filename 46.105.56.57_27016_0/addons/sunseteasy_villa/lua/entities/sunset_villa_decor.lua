-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/entities/sunset_villa_decor.lua
--[[
    Villa sur l'île : la mer et le ciel jusqu'à l'horizon, sans prendre de place dans la map.
    Le modèle de l'entité est une boîte à la taille exacte du QG. Là où on verrait ses parois, on dessine à la place
    le ciel et le large (comme une fenêtre). Le reste de la map n'est jamais visible d'ici.
]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "sunset_villa"
ENT.PrintName = "Villa (horizon)"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

if CLIENT then
    local LARGE = 8 -- la mer au loin est dessinée 8 fois plus petite et 8 fois plus près de l'oeil : même image, horizon 8 fois plus loin
    local OMBRES = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

    function ENT:Draw(flags)
        if not SunsetVilla or not SunsetVilla.Dedans(self) then return end
        if flags and bit.band(flags, OMBRES) ~= 0 then return end
        local ciel, large, mer = self:Morceau("qg_villa_ciel"), self:Morceau("qg_villa_large"), self:Morceau("qg_villa_mer")
        if not (ciel and large and mer) then return end
        local oeil, base = EyePos(), self:GetPos()

        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        self:DrawModel()

        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        cam.IgnoreZ(true)                          -- passe devant les parois...
        render.OverrideDepthEnable(true, false)    -- ...sans toucher à la profondeur : les vitres et l'eau se dessinent ensuite normalement
        ciel:SetPos(oeil)
        ciel:SetupBones()
        ciel:DrawModel()
        local eau = Vector(base.x, base.y, base.z + SunsetVilla.Mer)
        large:SetPos(oeil + (eau - oeil) / LARGE)
        large:SetupBones()
        large:DrawModel()
        mer:DrawModel()
        render.OverrideDepthEnable(false, false)
        cam.IgnoreZ(false)
        render.SetStencilEnable(false)
    end
end

