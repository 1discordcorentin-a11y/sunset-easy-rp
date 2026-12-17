-- oink.industries
-- lua source: addons/gms_zero_weed/lua/entities/zgo2_baggy.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

AddCSLuaFile()
DEFINE_BASECLASS("zgo2_item_base")
ENT.Type                    = "anim"
ENT.Base                    = "zgo2_item_base"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "Baggy"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = false
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_baggy.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function ENT:CanProperty(ply)
    return ply:IsSuperAdmin()
end

function ENT:CanTool(ply, tab, str)
    return ply:IsSuperAdmin()
end

function ENT:CanDrive(ply)
    return false
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "WeedID")
	self:NetworkVar("Int", 1, "WeedAmount")
	self:NetworkVar("Int", 2, "WeedTHC")

	if SERVER then
		self:SetWeedID(0)
		self:SetWeedAmount(0)
		self:SetWeedTHC(0)
	end
end

if SERVER then
	function ENT:PostInitialize()
		zgo2.Baggy.Initialize(self)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

if CLIENT then
	function ENT:Initialize()
		self:DestroyShadow()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

		timer.Simple(0.5, function()
			if IsValid(self) then
				self.m_Initialized = true
			end
		end)
	end

	function ENT:Think()
		zgo2.Baggy.Think(self)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	function ENT:Draw()
		self:DrawModel()
		zgo2.Baggy.Draw(self)
	end
end

