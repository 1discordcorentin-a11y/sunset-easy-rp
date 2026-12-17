-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/weapons/weapon_bricks_garage.lua
-- SWEP admin : configure les garages de voitures (PNJ + point d'apparition).
--   Clic gauche  : place un nouveau PNJ Garage à l'endroit visé.
--   Clic droit   : définit le point d'apparition de la voiture (garage le plus proche) à l'endroit visé,
--                  orienté selon ton regard.
--   Recharger (R): supprime le garage le plus proche.
-- Les garages sont persistés en base (voir sv_gang_garages.lua).

if( SERVER ) then AddCSLuaFile() end

SWEP.PrintName   = "Garage - Configurateur"
SWEP.Author      = "Sunset"
SWEP.Instructions = "Clic gauche : placer un PNJ Garage · Clic droit : définir le point d'apparition · R : supprimer le garage le plus proche"
SWEP.Category    = "Easy RP - Familles"

SWEP.Spawnable      = true
SWEP.AdminOnly      = true
SWEP.Base           = "weapon_base"

SWEP.Slot           = 5
SWEP.SlotPos        = 0
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = true

SWEP.ViewModel      = "models/weapons/v_toolgun.mdl"
SWEP.WorldModel     = "models/weapons/w_toolgun.mdl"
SWEP.UseHands       = true

SWEP.Primary.ClipSize      = -1
SWEP.Primary.DefaultClip   = -1
SWEP.Primary.Automatic     = false
SWEP.Primary.Ammo          = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Initialize()
    self:SetHoldType( "pistol" )
end

function SWEP:Deploy() return true end

local function canUse( ply )
    return IsValid( ply ) and BRICKS_SERVER and BRICKS_SERVER.Func and BRICKS_SERVER.Func.HasAdminAccess( ply )
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire( CurTime() + 0.5 )
    if( not SERVER ) then return end

    local ply = self:GetOwner()
    if( not canUse( ply ) ) then
        DarkRP.notify( ply, 1, 3, BRICKS_SERVER.Func.L( "noToolPermission" ) )
        return
    end

    local tr = ply:GetEyeTrace()
    if( not tr.Hit ) then return end

    local ang = Angle( 0, ply:EyeAngles().y + 180, 0 ) -- le PNJ fait face au joueur
    local gid = BRICKS_SERVER.Func.GangCreateGarage( tr.HitPos + Vector( 0, 0, 2 ), ang )

    DarkRP.notify( ply, 0, 4, BRICKS_SERVER.Func.L( "gangGaragePlaced", gid or 0 ) )
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire( CurTime() + 0.5 )
    if( not SERVER ) then return end

    local ply = self:GetOwner()
    if( not canUse( ply ) ) then
        DarkRP.notify( ply, 1, 3, BRICKS_SERVER.Func.L( "noToolPermission" ) )
        return
    end

    local tr = ply:GetEyeTrace()
    if( not tr.Hit ) then return end

    local gid = BRICKS_SERVER.Func.GangNearestGarage( tr.HitPos )
    if( not gid ) then
        DarkRP.notify( ply, 1, 3, BRICKS_SERVER.Func.L( "gangGarageNone" ) )
        return
    end

    -- Angle d'apparition = orientation du joueur (la voiture "sort" dans ce sens).
    BRICKS_SERVER.Func.GangSetGarageSpawn( gid, tr.HitPos + Vector( 0, 0, 5 ), Angle( 0, ply:EyeAngles().y, 0 ) )
    DarkRP.notify( ply, 0, 4, BRICKS_SERVER.Func.L( "gangGarageSpawnSet", gid ) )
end

function SWEP:Reload()
    if( (self.BRS_NextReload or 0) > CurTime() ) then return end
    self.BRS_NextReload = CurTime() + 0.5
    if( not SERVER ) then return end

    local ply = self:GetOwner()
    if( not canUse( ply ) ) then return end

    local tr = ply:GetEyeTrace()
    local gid = BRICKS_SERVER.Func.GangNearestGarage( tr.HitPos, 600 )
    if( not gid ) then
        DarkRP.notify( ply, 1, 3, BRICKS_SERVER.Func.L( "gangGarageNoneClose" ) )
        return
    end

    BRICKS_SERVER.Func.GangRemoveGarage( gid )
    DarkRP.notify( ply, 1, 4, BRICKS_SERVER.Func.L( "gangGarageRemoved", gid ) )
end

