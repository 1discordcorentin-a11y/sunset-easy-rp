-- oink.industries
-- lua source: addons/gms_ashop/lua/entities/ashop_pet/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pet"
ENT.Category = "AShop"
ENT.Author = "Akulla"
ENT.Spawnable = true

function ENT:Initialize()
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
end
