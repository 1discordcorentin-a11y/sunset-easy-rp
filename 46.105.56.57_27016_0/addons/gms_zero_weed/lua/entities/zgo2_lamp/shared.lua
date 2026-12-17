-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_lamp/shared.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ENT.Type                    = "anim"
ENT.Base                    = "base_anim"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "Lamp"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = true
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_sodium_lamp01.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH

function ENT:OnLightSwitch(ply)
    local trace = ply:GetEyeTrace()

	local switch_vec , switch_ang = zgo2.Lamp.GetUI_Switch(self)

    if zclib.util.InDistance(self:LocalToWorld(switch_vec), trace.HitPos, 4) then
        return true
    else
        return false
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function ENT:OnColorChange(ply)
    local trace = ply:GetEyeTrace()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	local color_vec , color_ang = zgo2.Lamp.GetUI_Color(self)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if zclib.util.InDistance(self:LocalToWorld(color_vec), trace.HitPos, 4) then
        return true
    else
        return false
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Power")
	self:NetworkVar("Bool", 0, "LightSwitch")

	self:NetworkVar("Int", 1, "LampID")
	self:NetworkVar("Vector", 0, "LampColor")

	self:NetworkVarNotify("LampColor", self.UpdateLightColorVar)

	if SERVER then
		self:SetPower(0)
		self:SetLightSwitch(false)
		self:SetLampID(1)
		local col = Color(255,220,150)
		self:SetLampColor(Vector(col.r, col.g, col.b))
	end
end

function ENT:UpdateLightColorVar( name, old, new )
	if name == "LampColor" then
		zgo2.Lamp.UpdateLightColorVar(self,new)
	end
end

function ENT:CanProperty(ply)
    return ply:IsSuperAdmin()
end

function ENT:CanTool(ply, tab, str)
    return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:CanDrive(ply)
    return false
end

/*
	How much power does this machine need
*/
function ENT:GetPowerNeed()
	return zgo2.Lamp.GetPowerUsage(self)
end

