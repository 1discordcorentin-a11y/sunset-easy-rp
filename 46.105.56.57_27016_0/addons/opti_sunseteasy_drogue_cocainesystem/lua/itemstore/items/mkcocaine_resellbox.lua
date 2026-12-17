-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/itemstore/items/mkcocaine_resellbox.lua
ITEM.Name = "Boîte de Cocaine"
ITEM.Description = "Quelques kilos par ici."
ITEM.Model = "models/props_junk/cardboard_box003a.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("CocaineAmount", ent:GetCocaineAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_amount = self:GetData("CocaineAmount")
	if m_amount then
		ent:SetCocaineAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
    ent:CPPISetOwner(ply)
end
