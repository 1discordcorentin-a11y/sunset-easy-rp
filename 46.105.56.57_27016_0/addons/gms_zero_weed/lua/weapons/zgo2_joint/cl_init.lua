-- oink.industries
-- lua source: addons/gms_zero_weed/lua/weapons/zgo2_joint/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

include("shared.lua")
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function SWEP:Initialize()
	zgo2.Joint.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function SWEP:DrawHUD()
	zgo2.Joint.DrawHUD(self)
end

function SWEP:Think()
	zgo2.Joint.Think(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
end

function SWEP:Holster()
	zgo2.Joint.Holster(self)
end

function SWEP:OnRemove()
	zgo2.Joint.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

