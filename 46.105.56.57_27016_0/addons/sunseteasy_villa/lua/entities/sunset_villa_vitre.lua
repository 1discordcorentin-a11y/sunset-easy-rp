-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/entities/sunset_villa_vitre.lua
-- Villa sur l'île : tout ce qui est transparent, dans l'ordre (mer, bassins, vitres)
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "sunset_villa"
ENT.PrintName = "Villa (vitres et eau)"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

if CLIENT then
    function ENT:DrawTranslucent(flags)
        if not SunsetVilla or not SunsetVilla.Visible(self) then return end
        local mer = SunsetVilla.Dedans(self) and self:Morceau("qg_villa_mer") -- elle dépasse des parois : jamais vue de l'extérieur
        local eau = self:Morceau("qg_villa_eau")
        if mer then mer:DrawModel() end
        if eau then eau:DrawModel() end
        -- feux, jets d'eau, bulles : au-dessus de l'eau, derrière les vitres (lua/sunseteasy_villa/cl_effets.lua)
        if SunsetVilla.Dedans(self) then
            if SunsetVilla.DessinerMedias then SunsetVilla.DessinerMedias() end
            if SunsetVilla.DessinerEffets then SunsetVilla.DessinerEffets() end
        end
        self:DrawModel(flags)
    end
    ENT.Draw = ENT.DrawTranslucent
end

