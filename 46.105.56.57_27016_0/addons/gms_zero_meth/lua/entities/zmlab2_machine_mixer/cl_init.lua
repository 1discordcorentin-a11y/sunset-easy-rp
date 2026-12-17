-- oink.industries
-- lua source: addons/gms_zero_meth/lua/entities/zmlab2_machine_mixer/cl_init.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:Initialize()
	zmlab2.Mixer.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	zmlab2.Mixer.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function ENT:Think()
	zmlab2.Mixer.Think(self)
end

function ENT:OnRemove()
	zmlab2.Mixer.OnRemove(self)
end

