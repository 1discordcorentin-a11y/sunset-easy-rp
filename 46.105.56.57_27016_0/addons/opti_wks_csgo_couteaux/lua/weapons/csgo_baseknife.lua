-- oink.industries
-- lua source: addons/opti_wks_csgo_couteaux/lua/weapons/csgo_baseknife.lua
-- Base des couteaux CS:GO (version allegee pour Sunset EasyRP)
-- Les 36 couteaux sont crees dans lua/autorun/csgo_couteaux.lua
AddCSLuaFile()

SWEP.Base           = "weapon_base"
SWEP.PrintName      = "CS:GO baseknife"
SWEP.Category       = "CS:GO Knives"
SWEP.Spawnable      = false
SWEP.AdminSpawnable = false

SWEP.Slot           = 2
SWEP.SlotPos        = 0
SWEP.Weight         = 5
SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = true
SWEP.DrawWeaponInfoBox = false
SWEP.ViewModelFOV   = 65
SWEP.ViewModelFlip  = false
SWEP.UseHands       = true

SWEP.Primary.ClipSize     = -1
SWEP.Primary.DefaultClip  = -1
SWEP.Primary.Automatic    = true
SWEP.Primary.Ammo         = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = true
SWEP.Secondary.Ammo        = "none"

-- Degats (valeurs de CS:GO)
local DMG_CLIC_DROIT_DOS  = 180
local DMG_CLIC_DROIT_FACE = 65
local DMG_CLIC_GAUCHE_DOS = 90
local DMG_CLIC_GAUCHE_1ER = 40 -- premier coup
local DMG_CLIC_GAUCHE     = 25 -- coups suivants

local HULL_MINS, HULL_MAXS = Vector( -16, -16, -18 ), Vector( 16, 16, 18 )

function SWEP:SetupDataTables()
  self:NetworkVar( "Float", 0, "InspectTime" )
  self:NetworkVar( "Float", 1, "IdleTime" )
end

function SWEP:Initialize()
  self:SetHoldType( self.AreDaggers and "fist" or "knife" )
end

-- Skin du couteau (modele au sol / dans la main des autres)
function SWEP:DrawWorldModel()
  self:SetSkin( self.SkinIndex or 0 )
  self:DrawModel()
end

-- Skin du couteau (vue a la premiere personne)
function SWEP:PreDrawViewModel( vm, weapon )
  if not ( IsValid( vm ) and IsValid( weapon ) ) then return end
  vm:SetMaterial( "" )
  vm:SetSkin( weapon.SkinIndex or 0 )
end

-- Remet le skin 0 sur la vue en main, pour que l'arme suivante n'herite pas du skin du couteau
function SWEP:Holster()
  local owner = self:GetOwner()
  local vm = IsValid( owner ) and owner.GetViewModel and owner:GetViewModel()
  if IsValid( vm ) then vm:SetSkin( 0 ) end
  return true
end

function SWEP:Think()
  local owner = self:GetOwner()
  if not IsValid( owner ) or CurTime() < self:GetIdleTime() then return end
  self:SendWeaponAnim( ACT_VM_IDLE )
  self:SetIdleTime( CurTime() + owner:GetViewModel():SequenceDuration() )
end

function SWEP:Deploy()
  self:SetInspectTime( 0 )
  self:SetIdleTime( CurTime() + self:GetOwner():GetViewModel():SequenceDuration() )
  self:SendWeaponAnim( ACT_VM_DRAW )
  self:SetNextPrimaryFire( CurTime() + 1 )
  self:SetNextSecondaryFire( CurTime() + 1 )
  return true
end

function SWEP:EntityFaceBack( ent )
  local angle = self:GetOwner():GetAngles().y - ent:GetAngles().y
  if angle < -180 then angle = 360 + angle end
  return angle <= 90 and angle >= -90
end

-- Point d'impact le plus proche quand le coup touche avec la "boite" et pas la ligne
function SWEP:FindHullIntersection( src, tr, mins, maxs, filter )
  local hullEnd = src + ( tr.HitPos - src ) * 2
  local td = { start = src, endpos = hullEnd, filter = filter, mask = MASK_SOLID }

  local tmp = util.TraceLine( td )
  if tmp.Hit then return tmp end

  local best = 999999
  for i = 0, 1 do
    for j = 0, 1 do
      for k = 0, 1 do
        td.endpos = Vector(
          hullEnd.x + ( i > 0 and maxs.x or mins.x ),
          hullEnd.y + ( j > 0 and maxs.y or mins.y ),
          hullEnd.z + ( k > 0 and maxs.z or mins.z ) )
        tmp = util.TraceLine( td )
        if tmp.Hit then
          local d = ( tmp.HitPos - src ):Length()
          if d < best then tr, best = tmp, d end
        end
      end
    end
  end
  return tr
end

function SWEP:PrimaryAttack()
  if CurTime() < self:GetNextPrimaryFire() then return end
  self:DoAttack( false )
end

function SWEP:SecondaryAttack()
  if CurTime() < self:GetNextSecondaryFire() then return end
  self:DoAttack( true )
end

function SWEP:DoAttack( altfire )
  local attacker = self:GetOwner()
  local range    = altfire and 48 or 64

  attacker:LagCompensation( true )

  local forward   = attacker:GetAimVector()
  local attackSrc = attacker:GetShootPos()
  local attackEnd = attackSrc + forward * range

  local td = { start = attackSrc, endpos = attackEnd, filter = attacker, mask = MASK_SOLID, mins = HULL_MINS, maxs = HULL_MAXS }

  local tr = util.TraceLine( td )
  if not tr.Hit then tr = util.TraceHull( td ) end
  if tr.Hit and ( not IsValid( tr.Entity ) or tr.HitWorld ) then
    local duckMins, duckMaxs = attacker:GetHullDuck()
    tr = self:FindHullIntersection( attackSrc, tr, duckMins, duckMaxs, attacker )
    attackEnd = tr.HitPos
  end

  local didHit    = tr.Hit and not tr.HitSky
  local hitEnt    = IsValid( tr.Entity ) and tr.Entity or Entity( 0 ) -- 0 = la map (casse les vitres)
  local hitLiving = IsValid( hitEnt ) and ( hitEnt:IsPlayer() or hitEnt:IsNPC() )
  local firstHit  = not altfire and ( self:GetNextPrimaryFire() + 0.4 ) < CurTime()

  tr.HitGroup = HITGROUP_GENERIC -- memes degats partout (pas de bonus tete)

  local backstab = hitLiving and self:EntityFaceBack( hitEnt )
  local damage
  if altfire then
    damage = backstab and DMG_CLIC_DROIT_DOS or DMG_CLIC_DROIT_FACE
  else
    damage = backstab and DMG_CLIC_GAUCHE_DOS or ( firstHit and DMG_CLIC_GAUCHE_1ER or DMG_CLIC_GAUCHE )
  end

  local dmg = DamageInfo()
  dmg:SetAttacker( attacker )
  dmg:SetInflictor( self )
  dmg:SetDamage( damage )
  dmg:SetDamageType( bit.bor( DMG_BULLET, DMG_NEVERGIB ) )
  dmg:SetDamageForce( forward:GetNormalized() * 300 * cvars.Number( "phys_pushscale", 1 ) )
  dmg:SetDamagePosition( attackEnd )
  hitEnt:DispatchTraceAttack( dmg, tr, forward )

  if tr.HitWorld and not tr.HitSky then
    util.Decal( "ManhackCut", attackSrc - forward, attackEnd + forward, true )
    local ed = EffectData()
    ed:SetOrigin( tr.HitPos + tr.HitNormal )
    ed:SetStart( tr.StartPos )
    ed:SetSurfaceProp( tr.SurfaceProps )
    ed:SetDamageType( DMG_SLASH )
    ed:SetHitBox( tr.HitBox )
    ed:SetNormal( tr.HitNormal )
    ed:SetEntity( tr.Entity )
    ed:SetAngles( forward:Angle() )
    util.Effect( "csgo_knifeimpact", ed )
  end

  local nextAttack = CurTime() + ( altfire and 1.0 or didHit and 0.5 or 0.4 )
  self:SetNextPrimaryFire( nextAttack )
  self:SetNextSecondaryFire( nextAttack )

  attacker:SetAnimation( PLAYER_ATTACK1 )

  local act
  if didHit then
    if altfire then act = backstab and ACT_VM_SWINGHARD or ACT_VM_HITCENTER2
    else act = backstab and ACT_VM_SWINGHIT or ACT_VM_HITCENTER end
  else
    act = altfire and ACT_VM_MISSCENTER2 or ACT_VM_MISSCENTER
  end
  self:SendWeaponAnim( act )
  self:SetIdleTime( CurTime() + attacker:GetViewModel():SequenceDuration() )

  local snd
  if hitLiving then snd = altfire and "csgo_knife.Stab" or "csgo_knife.Hit"
  elseif didHit then snd = "csgo_knife.HitWall"
  else snd = "csgo_knife.Slash" end
  self:EmitSound( snd )

  attacker:LagCompensation( false )
end

-- R = inspecter le couteau (appuyer plusieurs fois pour prolonger)
function SWEP:Reload()
  local owner = self:GetOwner()
  if owner:IsNPC() then return end
  if owner:KeyDown( IN_ATTACK ) or owner:KeyDown( IN_ATTACK2 ) or owner:KeyDown( IN_ZOOM ) then return end

  local act = self:GetSequenceActivity( self:GetSequence() )
  if act == ACT_VM_IDLE_LOWERED and CurTime() < self:GetInspectTime() then
    self:SetInspectTime( CurTime() + 0.1 )
    return
  end

  self:SendWeaponAnim( ACT_VM_IDLE_LOWERED )
  self:SetIdleTime( CurTime() + owner:GetViewModel():SequenceDuration() )
  self:SetInspectTime( CurTime() + 0.1 )
end

