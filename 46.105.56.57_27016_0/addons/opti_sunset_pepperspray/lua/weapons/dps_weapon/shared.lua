-- oink.industries
-- lua source: addons/opti_sunset_pepperspray/lua/weapons/dps_weapon/shared.lua
SWEP.PrintName = DPS.Config.WeaponName
SWEP.Category = "Drxgon - PepperSpray"
SWEP.Author = "JoeyyFrench"
SWEP.Instructions = "Clique gauche pour asperger un joueur"
SWEP.UseHands = true
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.WorldModel = Model("models/weapons/custom/pepperspray.mdl")
SWEP.ViewModel = Model("models/weapons/custom/v_pepperspray.mdl")
SWEP.Slot = 2
SWEP.SlotPos = 1
SWEP.ViewModelFOV = 60

SWEP.Primary.Damage = 0
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.bCanUse = true
SWEP.iCooldown = 0

function SWEP:PrimaryAttack()

    if not IsFirstTimePredicted() then return end
    if CLIENT then return end

    if not self.bCanUse then return end

    if self.iCooldown > CurTime() then return end
    self.iCooldown = CurTime() + 0.5

    self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )

    timer.Simple(0.1,function()
        if IsValid(self) then self.Weapon:SendWeaponAnim( ACT_VM_SECONDARYATTACK ) end
    end)

    if DPS.Config.EnableGasSong and not self.eSound then

		self.eSound = CreateSound(self.Owner, "ambient/gas/cannister_loop.wav")
		self.eSound:Play()
		self.eSound:FadeOut(0.5)
		self.eSound = nil

	end

    local tTrace = self.Owner:GetEyeTrace()
    local eEntity = tTrace.Entity

    if IsValid(eEntity) and eEntity:IsPlayer() then

        if eEntity:GetPos():DistToSqr(self.Owner:GetPos()) > DPS.Config.MaxDistanceSpray then return end
        eEntity:EmitSound(self:GetHurtSound())

        -- Filtrage PVS : seuls les joueurs qui peuvent voir la scène jouent
        -- l'animation/effet. On force l'ajout de la cible : elle doit toujours
        -- recevoir son aveuglement même hors PVS des autres.
        local pvsFilter = RecipientFilter()
        pvsFilter:AddPVS( eEntity:GetPos() )
        pvsFilter:AddPlayer( eEntity )

        net.Start("DPS:ActionsSWEP")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
        net.Send( pvsFilter )

    end

    -- Fumée purement cosmétique : inutile de l'envoyer aux 100 joueurs,
    -- on se limite au PVS du tireur.
    local smokeFilter = RecipientFilter()
    smokeFilter:AddPVS( self.Owner:GetPos() )

    net.Start("DPS:ActionsSWEP")
        net.WriteUInt(1, 8)
        net.WriteEntity(self)
    net.Send( smokeFilter )

end

function SWEP:GetHurtSound()
    return ("vo/npc/male01/pain0%i.wav"):format(math.random(1,9))
end

function SWEP:EffectThinkSmoke()

	self.iSmokeTimer = self.iSmokeTimer or 0
	if ( self.iSmokeTimer > CurTime() ) then return end

	-- GetEmitter()/vecOffset/vecNormal supprimés : ils n'étaient jamais
	-- utilisés et le ParticleEmitter créé n'était jamais :Finish() (fuite).
	local eHand = self.Owner:LookupBone("ValveBiped.Bip01_r_hand") or 0

	local vecPos = self.Owner:GetBonePosition(eHand) + self.Owner:GetForward() * 1 + Vector(0,0,7) + self.Owner:GetRight()*25
		
	for i = 1, 15 do

		local oEffect = EffectData()
		oEffect:SetOrigin( vecPos )
		oEffect:SetColor(3)
		oEffect:SetNormal(self.Owner:GetAimVector() * 7)
		oEffect:SetScale( 0.3 )
		util.Effect( "StriderBlood", oEffect, true, true )	

	end

end 

function SWEP:SecondaryAttack()

    if self.iCooldown > CurTime() then return end
    self.iCooldown = CurTime() + 0.5

    self.bCanUse = not self.bCanUse

    if self.bCanUse then
        self.Weapon:SendWeaponAnim(ACT_VM_DRYFIRE) 
    else
        self.Weapon:SendWeaponAnim(ACT_VM_RELOAD)
    end

end

function SWEP:Initialize()
	self:SetHoldType("pistol")
end
function SWEP:Deploy()
	return true
end
function SWEP:Holster()
	return true
end
