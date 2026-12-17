-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/tfa_meta.lua
local WEAPON = FindMetaTable("Weapon")

if WEAPON then
	function WEAPON:IsTFA() -- please do not use, just check for IsTFAWeapon directly
		return self.IsTFAWeapon
	end
else
	print("[TFA Base] Can't find weapon metatable!")
end

local PLAYER = FindMetaTable("Player")

if PLAYER then
	function PLAYER:TFA_ZoomKeyDown()
		if not IsValid(self) then return false end

		return self:GetNW2Bool("TFA_ZoomKeyDown", false)
	end

	function PLAYER:TFA_SetZoomKeyDown(isdown)
		if not IsValid(self) then return end

		-- SUNSET PERF 29/10/2026 : ecrit a chaque commande de chaque joueur arme (~87/s, 100 %
		-- meme valeur au profileur du 29/10) : ecrit seulement si la valeur actuelle differe
		-- (GetNW2Var rend nil tant qu'elle n'existe pas : elle est creee comme avant). Exact des
		-- deux cotes (comparaison a la valeur actuelle).
		if self:GetNW2Var("TFA_ZoomKeyDown") == isdown then return end

		self:SetNW2Bool("TFA_ZoomKeyDown", isdown)
	end
else
	print("[TFA Base] Can't find player metatable!")
end

