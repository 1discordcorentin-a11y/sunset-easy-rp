-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_base/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self:SetupModelData()
    if self.ModelData.scale and self.ModelData.scale ~= 1 then self:SetModelScale(self.ModelData.scale, 0) end
end

local function drawItems(self)
    if self.DrawItems then
        self:DrawItems()
    else
        local item = self:GetItem()
        if item then PlateUp.DrawItem(item, self:GetTopPos(), self:GetAngles()) end
    end
end

function ENT:Draw()
    if not self.ModelData then self:Initialize() end
    -- ItemsBeforeModel : l'objet est dessiné AVANT le modèle pour rester visible
    -- derrière une partie translucide (vitre du four)
    if self.ItemsBeforeModel then drawItems(self) end
    self:DrawModel()
    if not self.ItemsBeforeModel then drawItems(self) end
    if self.DrawExtra then self:DrawExtra() end
end

function ENT:DrawTranslucent()
    if not self.ModelData then self:Initialize() end
    if EyePos():DistToSqr(self:GetPos()) > PlateUp.LabelDistSqr then return end
    if self.DrawLabel then
        self:DrawLabel()
    else
        PlateUp.DrawSlotLabel(self)
    end
end

