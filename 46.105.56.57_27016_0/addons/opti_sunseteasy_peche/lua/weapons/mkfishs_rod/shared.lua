-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/weapons/mkfishs_rod/shared.lua
if CLIENT then
	SWEP.PrintName = "Canne à pèche"
    SWEP.Category = "MKProd - Pèche"
	SWEP.Slot = 2
	SWEP.SlotPos = 3
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Author = "JoeyyFrench"
SWEP.Instructions = "Left click to cast a line.\nRight click to try and catch a fish."
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.WorldModel = "models/props_junk/harpoon002a.mdl"
SWEP.ViewModel = "models/weapons/v_hands.mdl"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

SWEP.HoldType       = "revolver"
function SWEP:Initialize()
	--self:SetWeaponHoldType("revolver")
end

function SWEP:Deploy()

	if CLIENT then

		-- SUNSET PERF 24/09/2026 : on supprime l'ancien modele avant d'en creer un (fuite sinon)
		if IsValid(self.eWeaponModel) then self.eWeaponModel:Remove() end
		self.eWeaponModel = ClientsideModel("models/fishing/pole.mdl", RENDERGROUP_OPAQUE)
		self.eWeaponModel:DrawShadow(false)
		self.eWeaponModel:SetNoDraw(true)

	end

	return true

end

function SWEP:DrawWorldModel()

	if not self.eWeaponModel then self:Deploy(true) end
	if not self.Owner or not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
	if not self.Owner:LookupBone("ValveBiped.Bip01_R_Hand") then return end

	local vecPos, angPos = self.Owner:GetBonePosition(self.Owner:LookupBone("ValveBiped.Bip01_R_Hand"))

	angPos:RotateAroundAxis(angPos:Right(), -55)
	vecPos = vecPos - angPos:Forward() * 6.5 + angPos:Up() * 1.8 + angPos:Right() * 1

	self.eWeaponModel:SetPos(vecPos)
	self.eWeaponModel:SetAngles(angPos)
	self.eWeaponModel:DrawModel()

end

function SWEP:Holster()

	if CLIENT then

		-- SUNSET PERF 24/09/2026 : suppression pour tous les joueurs (avant : joueur local seulement,
		-- les modeles des cannes des autres restaient en memoire).
		if IsValid(self.eWeaponModel) then
			self.eWeaponModel:Remove()
		end
		self.eWeaponModel = nil

	end

	return true

end

-- SUNSET PERF 24/09/2026 : l'arme disparait (mort, changement de metier...) : on libere son modele client.
function SWEP:OnRemove()

	if CLIENT and IsValid(self.eWeaponModel) then
		self.eWeaponModel:Remove()
	end
	self.eWeaponModel = nil

end

if CLIENT then
	SWEP.PreDrawViewModel = SWEP.DrawWorldModel
end

SWEP.iCooldown = 0
function SWEP:PrimaryAttack()

	if self.iCooldown > CurTime() then return end
	self.iCooldown = CurTime() + 0.5

	if CLIENT then return end

	local pPlayer = self.Owner
	local bReturn, iErrorCode = MKFishs:StartFishing(pPlayer)

	if bReturn then
		DarkRP.notify(pPlayer, 0, 4, "Vous avez commencé à pêcher")
	else

		if iErrorCode == 0 then
			return DarkRP.notify(pPlayer, 1, 5, "Vous devez avoir une canne à pèche pour pêcher")
		elseif iErrorCode == 1 then
			return DarkRP.notify(pPlayer, 1, 5, "Vous devez être pêcheur pour pouvoir pêcher")
		elseif iErrorCode == 2 then
			return DarkRP.notify(pPlayer, 1, 5, "Vous devez être dans une zone de pèche pour pêcher")
		elseif iErrorCode == 3 then
			return DarkRP.notify(pPlayer, 1, 5, "Votre sac à dos est plein")
		end

	end


end

function SWEP:SecondaryAttack()
end
