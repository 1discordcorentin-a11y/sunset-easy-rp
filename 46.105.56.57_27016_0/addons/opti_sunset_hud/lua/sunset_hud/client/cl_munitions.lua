-- oink.industries
-- lua source: addons/opti_sunset_hud/lua/sunset_hud/client/cl_munitions.lua
-- Compteur de munitions de l'arme en main, en bas a droite (facon CS2).
-- SUNSET 29/10/2026 : le compteur du jeu (CHudAmmo / CHudSecondaryAmmo) est masque par
-- Sunset.Constants["sHUDElements"] : les joueurs n'avaient plus aucun affichage des balles.
-- Chargeur en gros, reserve a cote ; rien pour les armes sans munitions (cles, mains,
-- physgun, outils...). 3 chiffres au plus : le pack munitions permanentes donne 99999.
-- Cout : les textes et leur taille ne sont recalcules que quand l'arme, le chargeur ou la
-- reserve change ; la mise en page seulement au changement de resolution.

local MAX_AFFICHE = 999

local FONT_CHARGEUR, FONT_RESERVE
local colFond, colTexte, colBas, colVide, colReserve
local L = {}
local C = {}

local function SHUD_MunitionsLayout()
	L.sw, L.sh = Sunset.ScrW, Sunset.ScrH
	FONT_CHARGEUR = Sunset:CreateFont("Bold", 46)
	FONT_RESERVE = Sunset:CreateFont("Medium", 24)
	colFond = ColorAlpha(Sunset:GetColor("black_bg1"), 240)
	colTexte = Sunset:GetColor("white")
	colBas = Sunset:GetColor("orange_bg1")
	colVide = Sunset:GetColor("red_bg3")
	colReserve = Color(190, 190, 190)

	L.margeX, L.margeY = Sunset:RX(20), Sunset:RY(20)
	L.padX, L.padY = Sunset:RX(16), Sunset:RY(6)
	L.ecart = Sunset:RX(8)

	surface.SetFont(FONT_CHARGEUR)
	local _, hGros = surface.GetTextSize("0")
	surface.SetFont(FONT_RESERVE)
	local _, hPetit = surface.GetTextSize("0")
	L.hGros, L.hPetit = hGros, hPetit
	L.h = hGros + L.padY * 2
	L.y = L.sh - L.margeY - L.h
	-- reserve posee sur la ligne de base du chargeur
	L.yPetit = L.y + L.padY + hGros - hPetit - Sunset:RY(5)

	C.wep = nil -- textes a refaire avec les nouvelles polices
end

local function chiffres(n)
	return tostring(math.min(n, MAX_AFFICHE))
end

hook.Add("HUDPaint", "SHUD:Munitions", function()

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return end

	local iClip = wep:Clip1()
	local iType = wep:GetPrimaryAmmoType()
	if iClip < 0 and iType < 0 then return end

	local iReserve = iType >= 0 and ply:GetAmmoCount(iType) or -1

	-- SUNSET 12/12/2026 : styles du HUD choisis dans le F6 (fin de cl_design.lua).
	-- « Ancien » (5) garde la boite d'origine ci-dessous.
	local St = SHUD.Style
	local iStyle = St and St.Get() or 5
	if iStyle ~= 5 then
		St.Munitions(ply, wep, iClip, iReserve, iStyle)
		return
	end

	if L.sw ~= Sunset.ScrW or L.sh ~= Sunset.ScrH then SHUD_MunitionsLayout() end

	if C.wep ~= wep or C.clip ~= iClip or C.reserve ~= iReserve then

		C.wep, C.clip, C.reserve = wep, iClip, iReserve

		-- Avec chargeur : "30" + "/ 90". Sans chargeur (grenades...) : la reserve en gros.
		if iClip >= 0 then
			C.sGros = chiffres(iClip)
			C.sPetit = iReserve >= 0 and ("/ " .. chiffres(iReserve)) or nil
			local iMax = wep:GetMaxClip1()
			C.col = (iClip == 0 and colVide) or ((iMax > 0 and iClip <= iMax * 0.25) and colBas) or colTexte
		else
			C.sGros = chiffres(iReserve)
			C.sPetit = nil
			C.col = iReserve == 0 and colVide or colTexte
		end

		surface.SetFont(FONT_CHARGEUR)
		local wGros = surface.GetTextSize(C.sGros)
		local wPetit = 0
		if C.sPetit then
			surface.SetFont(FONT_RESERVE)
			wPetit = surface.GetTextSize(C.sPetit) + L.ecart
		end

		C.w = L.padX * 2 + wGros + wPetit
		C.x = L.sw - L.margeX - C.w
		C.xGros = C.x + L.padX
		C.xPetit = C.xGros + wGros + L.ecart

	end

	-- SUNSET 10/12/2026 : la barre des rerolls (sunseteasy_ameliorations) prend le bas, la boite monte au-dessus
	local dy = SunsetAmelio and SunsetAmelio.HUDDecalage and SunsetAmelio.HUDDecalage(wep) or 0

	-- SUNSET 11/12/2026 : position de la boite, lue par le badge SAFEZONE (opti_gms_zone) pour se poser au-dessus
	local P = SunsetHUDMunitions
	if not P then P = {} SunsetHUDMunitions = P end
	P.frame, P.haut, P.droite = FrameNumber(), L.y - dy, C.x + C.w

	draw.RoundedBox(6, C.x, L.y - dy, C.w, L.h, colFond)
	draw.SimpleText(C.sGros, FONT_CHARGEUR, C.xGros, L.y + L.padY - dy, C.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	if C.sPetit then
		draw.SimpleText(C.sPetit, FONT_RESERVE, C.xPetit, L.yPetit - dy, colReserve, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- SUNSET 10/12/2026 : compteur d'eliminations de l'arme (s'il est achete), a gauche de la boite
	if SunsetAmelio and SunsetAmelio.HUDCompteur then SunsetAmelio.HUDCompteur(wep, C.x, L.y - dy, L.h) end

end)

