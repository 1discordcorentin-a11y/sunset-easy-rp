-- oink.industries
-- lua source: addons/gms_zero_meth/lua/entities/zmlab2_item_frezzertray/shared.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Model = "models/zerochain/props_methlab/zmlab2_frezzer_tray.mdl"
ENT.AutomaticFrameAdvance = true
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Freezer Tray"
ENT.Category = "Zeros Methlab 2"
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("Int", 1, "MethType")
    self:NetworkVar("Int", 2, "MethAmount")
    self:NetworkVar("Int", 3, "MethQuality")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

    self:NetworkVar("Int", 4, "ProcessState")
    /*
        0 = Empty
        1 = Liquid
        2 = Frozen
    */

    if (SERVER) then
        self:SetMethType(1)
        self:SetMethAmount(0)
        self:SetMethQuality(1)
        self:SetProcessState(0)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function ENT:CanProperty(ply)
    return zclib.Player.IsAdmin(ply)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ENT:CanTool(ply, tab, str)
    return zclib.Player.IsAdmin(ply)
end

function ENT:CanDrive(ply)
    return zclib.Player.IsAdmin(ply)
end

