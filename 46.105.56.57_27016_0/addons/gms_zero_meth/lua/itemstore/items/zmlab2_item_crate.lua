-- oink.industries
-- lua source: addons/gms_zero_meth/lua/itemstore/items/zmlab2_item_crate.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

ITEM.Name = "Crate"
ITEM.Description = "Some meth info."
ITEM.Model = "models/zerochain/props_methlab/zmlab2_crate.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

function ITEM:GetName()
	local name = "Unkown"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

	local m_type = self:GetData("MethType")
	local m_qual = self:GetData("MethQuality")
	local m_amount = self:GetData("MethAmount")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local MethData = zmlab2.config.MethTypes[m_type]
	if MethData then
		name = MethData.name .. " " .. (m_amount or 0) .. zmlab2.config.UoM .. " " .. (m_qual or 0) .. "%"
	end
	return self:GetData("Name", name)
end

function ITEM:GetDescription()

	local desc = "Unkown"
	local MethType = self:GetData("MethType")
	if zmlab2.config.MethTypes[MethType] then desc = zmlab2.config.MethTypes[MethType].desc end
	return self:GetData("Description", desc)
end

function ITEM:GetColor()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	local col = Color(255,255,255,255)
	local MethType = self:GetData("MethType")
	local MethData = zmlab2.config.MethTypes[MethType]
	if MethData then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

		local m_qual = self:GetData("MethQuality")
		local qual_fract = (1 / 100) * m_qual
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		col = MethData.color

		local h,s,v = ColorToHSV(col)
		s = s * qual_fract

		col = HSVToColor(h,s,v)
	end
	return self:GetData("Color", col)
end


// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("MethType", ent:GetMethType())
	self:SetData("MethQuality", ent:GetMethQuality())
	self:SetData("MethAmount", ent:GetMethAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_type = self:GetData("MethType")
	local m_qual = self:GetData("MethQuality")
	local m_amount = self:GetData("MethAmount")
	if m_type and m_qual and m_amount then
		ent:SetMethType(m_type)
		ent:SetMethQuality(m_qual)
		ent:SetMethAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
	zclib.Player.SetOwner(ent, ply)
end

