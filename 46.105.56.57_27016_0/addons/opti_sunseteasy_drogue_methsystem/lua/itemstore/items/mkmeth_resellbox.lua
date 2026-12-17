-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_methsystem/lua/itemstore/items/mkmeth_resellbox.lua
ITEM.Name = "Boîte de Meth"
ITEM.Description = "Quelques kilos par ici."
ITEM.Model = "models/zerochain/zmlab/zmlab_transportcrate_full.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("MethAmount", ent:GetMethAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_amount = self:GetData("MethAmount")
	if m_amount then
		ent:SetMethAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
    ent:CPPISetOwner(ply)
end
