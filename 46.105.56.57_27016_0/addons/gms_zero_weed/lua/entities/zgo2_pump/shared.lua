-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_pump/shared.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ENT.Type                    = "anim"
ENT.Base                    = "base_anim"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "Pump"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = true
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_pump.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 1, "TurnedOn")
	self:NetworkVar("Int", 1, "Power")
	self:NetworkVar("Int", 2, "WaterTransferRate")
	if SERVER then
		self:SetTurnedOn(false)
		self:SetPower(0)
		self:SetWaterTransferRate(0)
	end
end

function ENT:CanProperty(ply)
    return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ENT:CanTool(ply, tab, str)
    return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function ENT:CanDrive(ply)
    return false
end

ENT.SwitchPos = Vector(15.8, 5.3, 8.8)
function ENT:OnSwitch(ply)
    local trace = ply:GetEyeTrace()
	//debugoverlay.Sphere(self:LocalToWorld(lsw_vec),1,0.1,Color( 0, 255, 0 ),true)
    if zclib.util.InDistance(self:LocalToWorld(self.SwitchPos), trace.HitPos, 6) then
        return true
    else
        return false
    end
end

ENT.InputPos = Vector(7.6, -16, 5)
function ENT:OnConnect_Input(ply)
    local trace = ply:GetEyeTrace()
	//debugoverlay.Sphere(self:LocalToWorld(lsw_vec01),1,0.1,Color( 0, 255, 0 ),true)
    if zclib.util.InDistance(self:LocalToWorld(self.InputPos), trace.HitPos, 6) then
        return true
    else
        return false
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

ENT.OutputPos = Vector(-9, 13.8, 20.3)
function ENT:OnConnect_Output(ply)
    local trace = ply:GetEyeTrace()
	//debugoverlay.Sphere(self:LocalToWorld(lsw_vec01),1,0.1,Color( 0, 255, 0 ),true)
    if zclib.util.InDistance(self:LocalToWorld(self.OutputPos), trace.HitPos, 6) then
        return true
    else
        return false
    end
end

/*
	How much power does this machine need
*/
function ENT:GetPowerNeed()
	return zgo2.config.Pump.PowerUsage
end

