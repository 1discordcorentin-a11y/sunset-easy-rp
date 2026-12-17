-- oink.industries
-- lua source: addons/sunseteasy_arene_gf/lua/entities/sunset_arene_decor.lua
--[[
    Arène GF : les montagnes et le ciel jusqu'à l'horizon, sans prendre de place dans la map.
    Le modèle de l'entité est une boîte autour de l'arène. Là où on verrait ses parois, on dessine le ciel à la place
    (comme une fenêtre). Le reste de la map n'est jamais visible d'ici.
]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "sunset_arene"
ENT.PrintName = "Arène GF (horizon)"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

if CLIENT then
    local OMBRES = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

    function ENT:Initialize() SunsetArene.EntDecor = self end

    function ENT:OnRemove()
        if IsValid(self.Ciel) then self.Ciel:Remove() end
    end

    function ENT:Draw(flags)
        if not SunsetArene then return end
        SunsetArene.EntDecor = self
        if SunsetArene.Reflet() or not SunsetArene.Dedans(self) then return end
        if flags and bit.band(flags, OMBRES) ~= 0 then return end
        local ciel = self.Ciel
        if not IsValid(ciel) then
            ciel = ClientsideModel(SunsetArene.Dossier .. "arene_ciel.mdl")
            if not IsValid(ciel) then return end
            ciel:SetNoDraw(true)
            self.Ciel = ciel
        end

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
        cam.IgnoreZ(true)                       -- passe devant les parois...
        render.OverrideDepthEnable(true, false) -- ...sans toucher à la profondeur
        ciel:SetPos(EyePos())
        ciel:SetupBones()
        ciel:DrawModel()
        render.OverrideDepthEnable(false, false)
        cam.IgnoreZ(false)
        render.SetStencilEnable(false)
    end
end

