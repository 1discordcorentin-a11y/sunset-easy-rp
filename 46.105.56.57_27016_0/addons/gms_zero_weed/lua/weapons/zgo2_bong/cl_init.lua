-- oink.industries
-- lua source: addons/gms_zero_weed/lua/weapons/zgo2_bong/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true -- Do you want the SWEP to have a crosshair?

function SWEP:Initialize()
	zgo2.Bong.Initialize(self)
end

function SWEP:DrawHUD()
	zgo2.Bong.DrawHUD(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function SWEP:Think()
	zgo2.Bong.Think(self)
	self:SetNextClientThink(CurTime() + 0.5)
	return true
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
end

function SWEP:Holster()
	zgo2.Bong.Holster(self)
end

function SWEP:Deploy()
	zgo2.Bong.Deploy(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function SWEP:OnRemove()
	zgo2.Bong.OnRemove(self)
end

function SWEP:PreDrawViewModel(vm, weapon, ply)
	zgo2.Bong.PreDrawViewModel(self,vm, weapon, ply)
end

function SWEP:DrawWorldModel(flags)
	local BongTypeData = zgo2.Bong.GetTypeData(self:GetBongID())
	self:SetModel(BongTypeData.wm)
	self:DrawModel( flags )
	zgo2.Bong.UpdateTexture(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

function SWEP:DrawWorldModelTranslucent(flags)
	local BongTypeData = zgo2.Bong.GetTypeData(self:GetBongID())
	self:SetModel(BongTypeData.wm)
	self:DrawModel( flags )
	zgo2.Bong.UpdateTexture(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

