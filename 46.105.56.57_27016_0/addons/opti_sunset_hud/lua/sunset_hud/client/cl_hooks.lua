-- oink.industries
-- lua source: addons/opti_sunset_hud/lua/sunset_hud/client/cl_hooks.lua
SHUD.bGPS = SHUD.bGPS or false
SHUD.sGPSName = SHUD.sGPSName or ""
SHUD.vecPosGPS = SHUD.vecPosGPS or nil

local angLerp = Angle()

-- SUNSET PERF 29/10/2026 : vie / armure / faim animees etaient 3 locales du fichier : un lua refresh
-- les remettait a 0 (barres qui se re-remplissent pendant ~1 s chez tous les joueurs). Gardees dans
-- SHUD ; au 1er refresh depuis l'ancien fichier, reprises dans les upvalues de son HUDPaint.
local tBarsLerp = SHUD._tBarsLerp
if not tBarsLerp then

	tBarsLerp = { 0, 0, 0 }

	local tPaint = hook.GetTable().HUDPaint
	local fOld = tPaint and tPaint["SHUD:HUDPaint"]
	if isfunction(fOld) and debug and isfunction(debug.getupvalue) then
		local tIndex = { iHealthLerp = 1, iArmorLerp = 2, iHungerLerp = 3 }
		for i = 1, 255 do
			local sName, v = debug.getupvalue(fOld, i)
			if sName == nil then break end
			if tIndex[sName] and isnumber(v) then tBarsLerp[tIndex[sName]] = v end
		end
	end

	SHUD._tBarsLerp = tBarsLerp

end
-- 4e valeur : surplus d'armure au-dessus de 100 (Kevlar 150). Ajoutee apres coup,
-- donc absente d'une table deja creee par l'ancien fichier.
tBarsLerp[4] = tBarsLerp[4] or 0

if IsValid(SHUD.vPanel) then
	SHUD.vPanel:Remove()
end

local sTimerName = "Sunset:HUD:RevalidMap"
timer.Create(sTimerName, 30, 0, function()
	if IsValid(SHUD.vPanel) then SHUD.vPanel:Remove() end 
end)

hook.Add("DrawChatIndicator", "SHUD:DrawChatIndicator", function()
	return true
end)

-- Called when the client is fully connected
local VoiceChatTexture = surface.GetTextureID("voice/icntlk_pl")

-- [OPTIM] Tout ce qui est constant par resolution est precalcule UNE fois
-- (polices, texte statique, geometrie complete du HUD, couleur du fond) au
-- lieu d'etre reconstruit ~30x par frame (RX/RY, CreateFont, format(),
-- ColorAlpha...). Recalcule seulement au changement de resolution.
local FONT_MED22, FONT_BOLD22, FONT_BOLD25, FONT_BOLD14
-- Surplus d'armure (101 a 200) dessine par-dessus la barre bleue, et texte du chiffre
-- reconstruit seulement quand la valeur change.
local colArmorBonus = Color(110, 200, 255, 235)
local iArmorTxt, sArmorTxt = -1, ""
-- SUNSET PERF 29/10/2026 : polices 3D2D (taille fixe) des noms et des portes, demandees ici au lieu
-- de 2 a 4 Sunset:Font3D2D (controles + format) par nom ou par porte a chaque image.
local FONT3D_BOLD100, FONT3D_MED80, FONT3D_BOLD85, FONT3D_MED55
local sMapHint = ""
local colHUDBg
local L = {}

local function SHUD_RebuildLayout()
	FONT_MED22  = Sunset:CreateFont("Medium", 22)
	FONT_BOLD22 = Sunset:CreateFont("Bold", 22)
	FONT_BOLD25 = Sunset:CreateFont("Bold", 25)
	FONT_BOLD14 = Sunset:CreateFont("Bold", 14)
	FONT3D_BOLD100 = Sunset:Font3D2D("Bold", 100)
	FONT3D_MED80   = Sunset:Font3D2D("Medium", 80)
	FONT3D_BOLD85  = Sunset:Font3D2D("Bold", 85)
	FONT3D_MED55   = Sunset:Font3D2D("Medium", 55)
	sMapHint = ("Appuyez sur '%s' pour ouvrir la carte"):format(input.GetKeyName(SHUD.Config.MapOpenKey):upper())
	colHUDBg = ColorAlpha(Sunset:GetColor("black_bg1"), 240)

	L.sizeW = Sunset:RX(SHUD.Config.SizeX)
	L.sizeH = Sunset:RY(SHUD.Config.SizeY)
	L.posX  = Sunset:RX(SHUD.Config.PosX)
	L.posY  = Sunset:RY(SHUD.Config.PosY)
	L.hudY  = L.posY + L.sizeH + Sunset:RY(5.5)
	L.hudH  = Sunset:RY(12)

	L.rx2_5, L.rx5 = Sunset:RX(2.5), Sunset:RX(5)
	L.halfW, L.quartW = L.sizeW / 2, L.sizeW / 4
	L.armorX  = L.posX + L.halfW
	L.armorTxtX = L.armorX + (L.quartW - L.rx2_5) / 2
	L.hudMidY   = L.hudY + L.hudH / 2
	L.hungerX = L.posX + L.halfW + L.quartW + L.rx2_5

	L.bgX, L.bgY = L.posX - L.rx5, L.hudY - Sunset:RY(5)
	L.bgW, L.bgH = L.sizeW + Sunset:RX(10), L.hudH + Sunset:RY(10)

	L.ticketsX, L.ticketsY = L.posX + Sunset:RX(3), L.posY + Sunset:RY(130)
	L.hungerTxtX = L.posX + L.sizeW + Sunset:RX(10)
	L.hungerTxtY = L.hudY + L.hudH - Sunset:RY(10)
	L.mapX = Sunset:RX(18)
	L.mapYMini, L.mapY = L.hudY - Sunset:RY(205), L.hudY - Sunset:RY(25)
	L.voiceX, L.voiceY = Sunset:RX(1800), Sunset:RY(650)
	L.voiceW, L.voiceH = Sunset:RX(80), Sunset:RY(80)
	L.gpsY1, L.gpsY2 = Sunset:RY(10), Sunset:RY(5)
	L.vehY1, L.vehY2 = Sunset:RY(35), Sunset:RY(55)
end
SHUD_RebuildLayout()

hook.Add("OnScreenSizeChanged", "SHUD:RebuildLayout", function()
	Sunset.ScrW, Sunset.ScrH = ScrW(), ScrH()
	SHUD_RebuildLayout()
end)

hook.Add("HUDPaint", "SHUD:HUDPaint", function()

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if ply:IsSpeaking() then

		surface.SetDrawColor(color_white)
		surface.SetTexture(VoiceChatTexture)
		surface.DrawTexturedRectRotated(L.voiceX, L.voiceY, L.voiceW, L.voiceH, math.sin(CurTime() * 2) * 10)

	end

	local iFoodDarkRP = ply:getDarkRPVar("Energy") or 100

	local iHealth = math.Remap(math.Clamp(ply:Health(), 0, 100), 0, 100, 0, L.halfW)
	local iArmorRaw = ply:Armor()
	local iArmor = math.Remap(math.Clamp(iArmorRaw, 0, 100), 0, 100, 0, L.quartW)
	local iArmorBonus = math.Remap(math.Clamp(iArmorRaw - 100, 0, 100), 0, 100, 0, L.quartW)
	local iHunger = math.Remap(math.Clamp(iFoodDarkRP, 0, 100), 0, 100, 0, L.quartW)

	-- SUNSET PERF 29/10/2026 : FrameTime() lu une fois (meme valeur pendant toute l'image)
	local fLerp = FrameTime() * 5
	local iHealthLerp = Lerp(fLerp, tBarsLerp[1], iHealth)
	local iArmorLerp = Lerp(fLerp, tBarsLerp[2], iArmor)
	local iHungerLerp = Lerp(fLerp, tBarsLerp[3], iHunger)
	local iArmorBonusLerp = Lerp(fLerp, tBarsLerp[4], iArmorBonus)
	tBarsLerp[1], tBarsLerp[2], tBarsLerp[3], tBarsLerp[4] = iHealthLerp, iArmorLerp, iHungerLerp, iArmorBonusLerp

	-- SUNSET 12/12/2026 : le joueur choisit son HUD dans le F6 (convar sunset_hud_style,
	-- voir la fin de cl_design.lua). Les nouveaux styles dessinent tout le bas gauche et le
	-- haut de l'ecran ; « Ancien » (5) garde le dessin d'origine ci-dessous, inchange.
	local St = SHUD.Style
	local iStyle = St and St.Get() or 5
	local bAncien = iStyle == 5

	if not bAncien then
		St.Dessiner(ply, iStyle, SHUD.Config.EnableInfosHUD and SF5Menu and SF5Menu.GlobalVars.bShowLocalHUD and true or false)
	end

	if bAncien then

	if not bShowMinimap then
		draw.RoundedBox(0, L.bgX, L.bgY, L.bgW, L.bgH, colHUDBg)
	end

	if SAdmin.Config.AdminRanks[ply:GetUserGroup()] then
		-- [OPTIM] L'ombre BSHADOWS (2 render targets + passes de flou CHAQUE
		-- frame) est remplacee par un texte decale : visuel quasi identique,
		-- cout ~nul.
		local sTickets = SAdmin:GetTicketsCount()
		draw.SimpleText(sTickets, FONT_BOLD22, L.ticketsX + 1, L.ticketsY + 2, color_black, 1, 1)
		draw.SimpleText(sTickets, FONT_BOLD22, L.ticketsX, L.ticketsY, Sunset:GetColor("red_bg1"), 1, 1)
	end

	surface.SetDrawColor(Sunset:GetColor("health_bg"))
	surface.DrawRect(L.posX, L.hudY, L.halfW - L.rx5, L.hudH)
	surface.SetDrawColor(Sunset:GetColor("health"))
	surface.DrawRect(L.posX, L.hudY, iHealthLerp - L.rx5, L.hudH)

	surface.SetDrawColor(Sunset:GetColor("armor_bg"))
	surface.DrawRect(L.armorX, L.hudY, L.quartW - L.rx2_5, L.hudH)
	surface.SetDrawColor(Sunset:GetColor("armor"))
	surface.DrawRect(L.armorX, L.hudY, iArmorLerp - L.rx2_5, L.hudH)
	if iArmorBonusLerp >= 1 then
		surface.SetDrawColor(colArmorBonus)
		surface.DrawRect(L.armorX, L.hudY, math.min(iArmorBonusLerp, L.quartW - L.rx2_5), L.hudH)
	end
	if iArmorRaw > 0 then
		if iArmorRaw ~= iArmorTxt then iArmorTxt, sArmorTxt = iArmorRaw, tostring(iArmorRaw) end
		draw.SimpleText(sArmorTxt, FONT_BOLD14, L.armorTxtX + 1, L.hudMidY + 1, color_black, 1, 1)
		draw.SimpleText(sArmorTxt, FONT_BOLD14, L.armorTxtX, L.hudMidY, color_white, 1, 1)
	end

	surface.SetDrawColor(Sunset:GetColor("hunger_bg"))
	surface.DrawRect(L.hungerX, L.hudY, L.quartW - L.rx2_5, L.hudH)
	surface.SetDrawColor(Sunset:GetColor("hunger"))
	surface.DrawRect(L.hungerX, L.hudY, iHungerLerp - L.rx2_5, L.hudH)

	if iFoodDarkRP < 25 then
		draw.SimpleText((iFoodDarkRP == 0 and "Vous mourrez de faim" or "Vous avez faim"), FONT_MED22, L.hungerTxtX, L.hungerTxtY, Sunset:GetColor("red_bg1"), 0, 1)
	end
	draw.SimpleText(sMapHint, FONT_MED22, L.mapX, (bShowMinimap and L.mapYMini or L.mapY), color_white, 0, 1)
	
	if SHUD.Config.EnableInfosHUD and (SF5Menu and SF5Menu.GlobalVars.bShowLocalHUD) then
		-- Panneau d'infos refait en Lua (logo serveur + Nom RP + Métier + Argent
		-- + grade), style f4menu. Dessin centralisé dans cl_design.lua.
		SHUD:DrawInfosHUD(ply)
	end

	end -- bAncien

	if SHUD.Config.EnableWantedHUD then
		-- Avis de recherche : etoiles + motif + temps restant (cl_design.lua)
		SHUD:DrawWantedHUD(ply)
	end

	-- SUNSET PERF 29/10/2026 : en vehicule ce texte n'est jamais affiche : la trace de l'image
	-- (GetEyeTrace, ~1,5 Ko de tables et de Vector) n'est plus demandee pour rien.
	if not ply:InVehicle() then

		local eEnt = ply:GetEyeTrace().Entity
		local sOwner = ""

		if IsValid(eEnt) and eEnt:IsVehicle() and ply:GetPos():DistToSqr(eEnt:GetPos()) <= 350 ^ 2 then

			local pOwner = eEnt:getDoorOwner()
			if IsValid(pOwner) then
				-- Tenue BAC : proprietaire sans le grade police (opti_gms_police_rank)
				sOwner = pOwner.JBR_NomAffiche and pOwner:JBR_NomAffiche() or pOwner:Nick()
			else
				sOwner = "Personne"
			end

			draw.SimpleText(("Achetable: %s"):format((sOwner ~= "Personne" and "NON" or "OUI")), FONT_MED22, Sunset.ScrW/2, Sunset.ScrH/2 + L.vehY1, color_white, 1, 1)
			draw.SimpleText(("Propriétaire: %s"):format(sOwner), FONT_MED22, Sunset.ScrW/2, Sunset.ScrH/2 + L.vehY2, color_white, 1, 1)

		end

	end

	if SHUD.bGPS and isvector(SHUD.vecPosGPS) then
		
		local tScr = SHUD.vecPosGPS:ToScreen()
		local x, y = tScr.x, tScr.y
		local iDistance = ply:GetPos():DistToSqr(SHUD.vecPosGPS)

		if iDistance < 500 ^ 2 then
			SHUD.bGPS = false
			return notification.AddLegacy("Vous êtes arrivé à destination !", NOTIFY_GENERIC, 5)
		end

		draw.SimpleText(Sunset:ConvertMeters(iDistance), FONT_MED22, x, y - L.gpsY1, color_white, 0, 0)
		draw.SimpleText(SHUD.sGPSName, FONT_BOLD25, x, y + L.gpsY2, color_white, 0, 0)

	end

end)

-- Nom RP au-dessus de la tete. Avant c'etait dans PostPlayerDraw (passe opaque) :
-- le texte 3D2D n'ecrit pas la profondeur, donc tout prop dessine APRES le joueur
-- repeignait par-dessus, meme s'il etait DERRIERE lui (ex : le gros prop du spawn).
-- On dessine maintenant dans la passe translucide, apres tous les objets : un mur
-- ou un prop DEVANT le joueur cache toujours le nom (pas de wallhack).
-- SUNSET PERF 28/10/2026 : 171 Ko/s de dechets a la capture joueur du 28/10. Pour chaque nom
-- dessine : 4 Vector (position), EyeAngles + Angle (le meme pour tous les joueurs de l'image) et
-- 1 a 2 Color (ColorAlpha). Position calculee dans un Vector reutilise (haut * 20 + tir = tir +
-- haut * 20 au flottant pres), angle calcule une fois par image, couleur reutilisee avec les
-- memes valeurs que ColorAlpha (Color() plafonne a 255). Rendu identique.
local vecOverhead = Vector(0, 0, 0)
local angOverhead = Angle(0, 0, 0)
local bAngOverhead = false        -- angOverhead calcule pour l'image en cours
local colOverhead = Color(255, 255, 255, 255)

-- = ColorAlpha(c, a), sans table neuve : le resultat est lu tout de suite par le dessin
local function SHUD_Alpha(col, c, a)
	col.r, col.g, col.b, col.a = math.min(tonumber(c.r), 255), math.min(tonumber(c.g), 255), math.min(tonumber(c.b), 255), math.min(tonumber(a), 255)
	return col
end

-- SUNSET PERF 29/10/2026 : ~90 joueurs a la capture du 28/10 : 258 Ko/s, 0,126 ms par image. Le fondu
-- de chaque joueur etait lu et ecrit sur le joueur (p.iLerp) : chaque acces passe par le __index Lua
-- des joueurs (2 recherches + GetTable en C) ou par __newindex, 2 a 8 fois par joueur et par image.
-- Il est garde dans une table a cles faibles, rangee dans SHUD pour survivre au lua refresh (au 1er
-- refresh depuis l'ancien fichier, repris de p.iLerp). Le reste des dechets est le GetPos() de chaque
-- joueur visible, indispensable au fondu : un Vector par joueur et par image.
local tNameLerp = SHUD._tNameLerp
if not tNameLerp then
	tNameLerp = setmetatable({}, { __mode = "k" })
	SHUD._tNameLerp = tNameLerp
end

-- Largeur du nom (icones VIP / licence) par joueur : mesuree seulement quand le nom change (police fixe)
local tNameW = setmetatable({}, { __mode = "k" })

local function SHUD_DrawPlayerOverhead(p, ply, iLerp)

	local vecPos = vecOverhead
	vecPos:Set(p:GetUp())
	vecPos:Mul(20)
	vecPos:Add(p:GetShootPos())
	if not bAngOverhead then
		angOverhead:SetUnpacked(0, ply:EyeAngles().y - 90, 90)
		bAngOverhead = true
	end
	local angPos = angOverhead

	-- Skin BAC porte : nom sans le grade police (opti_gms_police_rank, JBR_GradeMasque)
	local sNom = (p.JBR_GradeMasque and p:JBR_GradeMasque()) and p:JBR_NomSansGrade() or p:Nick()

	cam.Start3D2D(vecPos, angPos, 0.05)

		if SHUD.Config.Enable3DName then
			draw.SimpleText(sNom, FONT3D_BOLD100, 0, 0, SHUD_Alpha(colOverhead, color_white, iLerp), 1, 1)
		end

		if SHUD.Config.Enable3DSpeaking and p:IsSpeaking() then
			draw.SimpleText("est entrain de parler...", FONT3D_MED80, 0, 80, SHUD_Alpha(colOverhead, color_white, iLerp), 1, 1)
		elseif SHUD.Config.Enable3DWritting and p:IsTyping() then
			draw.SimpleText("est entrain de d'écrire...", FONT3D_MED80, 0, 80, SHUD_Alpha(colOverhead, color_white, iLerp), 1, 1)
		end
	
		-- Icones de part et d'autre du nom RP : VIP a gauche, licence d'arme a droite.
		-- (L'icone de staff au-dessus de la tete a ete retiree volontairement.)
		-- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
		local bIsVIP = SHUD.Config.EnableVIPStar and (SunsetVIP and SunsetVIP.Dans(p, SHUD.Config.RanksVIPs) or SHUD.Config.RanksVIPs[p:GetUserGroup()])
		local bHasLicense = (SHUD.Config.EnableLicenseWeapon and p:getDarkRPVar("HasGunlicense"))

		if bIsVIP or bHasLicense then

			-- Largeur du nom pour poser les icones juste a cote, quelle que soit sa longueur
			surface.SetFont(FONT3D_BOLD100)
			local tW = tNameW[p]
			if not tW then
				tW = {}
				tNameW[p] = tW
			end
			if tW.sNom ~= sNom then
				tW.sNom, tW.iW = sNom, surface.GetTextSize(sNom)
			end
			local iNameW = tW.iW

			local iIcon = 80
			local iSideX = iNameW / 2 + 20 + iIcon / 2

			if bIsVIP then
				local mIcon = SHUD:GetMaterial(SHUD.Config.ImgurLinks["hud_vip"])
				if mIcon then
					surface.SetDrawColor(SHUD_Alpha(colOverhead, Sunset:GetColor("yellow_bg1"), iLerp))
					surface.SetMaterial(mIcon)
					surface.DrawTexturedRectRotated(-iSideX, 0, iIcon, iIcon, 0)
				end
			end

			if bHasLicense then
				local mIcon = SHUD:GetMaterial(SHUD.Config.ImgurLinks["hud_license"])
				if mIcon then
					surface.SetDrawColor(SHUD_Alpha(colOverhead, color_white, iLerp))
					surface.SetMaterial(mIcon)
					surface.DrawTexturedRectRotated(iSideX, 0, iIcon, iIcon, 0)
				end
			end

		end

		-- Niveau de recherche, juste au-dessus du nom. Memes etoiles que le bandeau :
		-- dessin centralise dans cl_design.
		if SHUD.Config.EnableWantedStars3D then
			local fStars = SHUD:GetWantedStars(p)

			if fStars > 0 then
				SHUD:DrawWantedStars(0, -110, 26, 12, fStars, iLerp)
			end
		end

	cam.End3D2D()

end

hook.Add("PostDrawTranslucentRenderables", "SHUD:DrawPlayerNames", function(bDrawingDepth, bDrawingSkybox)

	if bDrawingDepth or bDrawingSkybox then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if SF5Menu and not SF5Menu.GlobalVars.bShowPlayerHUD then return end
	if SAdmin and ply:IsInAdminMod() then return end

	local vecLocal = ply:GetPos()
	-- Son propre nom seulement en 3e personne (comme PostPlayerDraw avant)
	local bDrawLocal = ply:ShouldDrawLocalPlayer()
	bAngOverhead = false

	-- SUNSET PERF 29/10/2026 : valeurs de l'image lues une fois, et non pour chaque joueur
	local fLerp = FrameTime() * 5
	local iDist3D = SHUD.Config.Distance3D
	local iDistDraw = iDist3D + 100

	for _, p in player.Iterator() do

		if not IsValid(p) or not p:Alive() or p:IsDormant() then continue end
		if p == ply and not bDrawLocal then continue end

		-- Distance calculée une seule fois (au lieu de 2x dans l'original)
		local iDist = vecLocal:DistToSqr(p:GetPos())

		-- iLerp conservé pour tous (calcul trivial) -> fondu identique à l'original
		local iLerp = tNameLerp[p]
		if iLerp == nil then iLerp = p.iLerp or 0 end
		iLerp = Lerp(fLerp, iLerp, iDist <= iDist3D and 255 or 0)
		tNameLerp[p] = iLerp

		-- Early-out AVANT la partie coûteuse (cam.Start3D2D, draws...)
		if not (iDist > iDistDraw) and not p:GetNoDraw() then
			SHUD_DrawPlayerOverhead(p, ply, iLerp)
		end

	end

end)

-- Paint the door HUD on the player's screen
local iMaxDist = 350 ^ 2
local iDoorsCalcCooldown = 0
local tDoorsCalcCache = {}

-- SUNSET PERF 29/10/2026 : 218 Ko/s a la capture joueur du 28/10 (~90 joueurs). SHUD:GetDoorPos
-- recreait ~20 Vector/Angle par porte et par image, et draw.DrawText un iterateur gmatch par texte.
-- Meme calcul que GetDoorPos (cl_functions.lua), dans le meme ordre -> memes flottants :
--  - ce qui ne depend que de la porte (OBB, classe) : calcule une fois, refait si le modele ou
--    l'echelle changent ;
--  - le passage au monde (angle, centre, position du texte) : garde tant que la porte n'a ni bouge
--    ni tourne (GetPos / GetAngles identiques), refait des qu'elle s'ouvre ou se ferme ;
--  - le cote ou le texte s'affiche depend du joueur : teste a chaque image comme avant.
-- Reste par porte et par image : GetPos + GetAngles (1 Vector + 1 Angle).
local tDoorGeo = setmetatable({}, { __mode = "k" })
local iDoorsRefresh = 0
local vecDoorUp20 = Vector(0, 0, 20) -- = vecCache de cl_functions.lua
local vecDoorDiff = Vector(0, 0, 0)

local function SHUD_DoorPos(e, vecShoot)

	local g = tDoorGeo[e]
	local sMdl, fScale = e:GetModel(), e:GetModelScale()

	if not g or g.sMdl ~= sMdl or g.fScale ~= fScale then

		g = g or { iSeen = iDoorsRefresh }
		tDoorGeo[e] = g
		g.sMdl, g.fScale = sMdl, fScale

		local vecDim = e:OBBMaxs() - e:OBBMins()
		local vecCenter = e:OBBCenter()
		local iMin, iKey

		for i = 1, 3 do
			if not iMin or vecDim[i] <= iMin then
				iKey = i
				iMin = vecDim[i]
			end
		end

		local vecNorm = Vector()
		vecNorm[iKey] = 1
		local angRot = Angle(0, vecNorm:Angle().y + 90, 90)
		local vecPos

		if e:GetClass() == "prop_door_rotating" then
			vecPos = Vector(vecCenter.x, vecCenter.y, 15) + angRot:Up() * (iMin / 6)
		else
			vecPos = vecCenter + vecDoorUp20 + angRot:Up() * ((iMin * .5) - 0.1)
		end

		g.vecLocal, g.angLocal = vecPos, angRot

		-- Texte vu de l'autre cote (iDot < 0 dans GetDoorPos)
		local angRotF = Angle(angRot)
		angRotF:RotateAroundAxis(angRotF:Right(), 180)
		g.vecLocalF = vecPos - (2 * vecPos * -angRotF:Up())
		g.angLocalF = angRotF

		g.px = nil -- passage au monde a refaire

	end

	local vecEnt, angEnt = e:GetPos(), e:GetAngles()

	if g.px ~= vecEnt.x or g.py ~= vecEnt.y or g.pz ~= vecEnt.z or g.ap ~= angEnt.p or g.ay ~= angEnt.y or g.ar ~= angEnt.r then
		g.px, g.py, g.pz, g.ap, g.ay, g.ar = vecEnt.x, vecEnt.y, vecEnt.z, angEnt.p, angEnt.y, angEnt.r
		g.angWorld = e:LocalToWorldAngles(g.angLocal)
		g.vecUp = g.angWorld:Up()
		g.vecCenter = e:WorldSpaceCenter()
		g.vecStart, g.vecStartF, g.angWorldF = nil, nil, nil
	end

	-- = angRotNew:Up():Dot(LocalPlayer():GetShootPos() - eDoor:WorldSpaceCenter())
	vecDoorDiff:Set(vecShoot)
	vecDoorDiff:Sub(g.vecCenter)

	if g.vecUp:Dot(vecDoorDiff) < 0 then
		if not g.vecStartF then
			g.angWorldF = e:LocalToWorldAngles(g.angLocalF)
			g.vecStartF = e:LocalToWorld(g.vecLocalF) + g.angWorldF:Up()
		end
		return g.vecStartF, g.angWorldF
	end

	if not g.vecStart then
		g.vecStart = e:LocalToWorld(g.vecLocal) + g.vecUp
	end
	return g.vecStart, g.angWorld

end

-- = draw.DrawText(s, sFont, 0, y, color_white, 1) : un texte sans \n ni \t y est dessine par un seul
-- draw.SimpleText avec ces memes arguments (et un texte vide ne fait que choisir la police).
local function SHUD_DoorText(s, bSimple, sFont, y)
	if not bSimple then
		draw.DrawText(s, sFont, 0, y, color_white, 1)
	elseif s ~= "" then
		draw.SimpleText(s, sFont, 0, y, color_white, 1)
	else
		surface.SetFont(sFont)
	end
end

hook.Add("PostDrawTranslucentRenderables", "SHUD:PostDrawTranslucentRenderables", function(bDrawingDepth, bDrawingSkybox)

	-- SUNSET PERF 24/09/2026 : ce hook est aussi appele pour la passe de la skybox 3D ; les
	-- textes des portes y etaient dessines une 2e fois pour rien.
	if bDrawingSkybox then return end

	if iDoorsCalcCooldown < CurTime() then

		-- SUNSET PERF 29/10/2026 : liste et entrees reutilisees (avant : 1 table neuve + 1 par porte)
		local n = 0
		iDoorsRefresh = iDoorsRefresh + 1

		local vecLocal = LocalPlayer():GetPos()
		-- SUNSET PERF 24/09/2026 : FindByClass("*door*") parcourait TOUTES les entites avec un
		-- joker ; recherche spatiale a la place. Les memes filtres (classe de porte + distance
		-- de l'origine <= 350) sont gardes juste en dessous.
		local tDoors = ents.FindInSphere(vecLocal, 350)

		for i, e in ipairs(tDoors) do

			if not IsValid(e) or not Sunset:IsEntDoor(e) then continue end
			if vecLocal:DistToSqr(e:GetPos()) > iMaxDist then continue end

			-- On met aussi en cache le titre/desc (accès DarkRP coûteux) : ils ne
			-- changent quasi jamais, inutile de les recalculer à chaque frame.
			n = n + 1
			local t = tDoorsCalcCache[n]
			if not t then
				t = {}
				tDoorsCalcCache[n] = t
			end

			t.ent = e
			t.title = SHUD:GetTitleDoor(e)
			t.desc = SHUD:GetDescDoor(e)
			t.bTitle = isstring(t.title) and not t.title:find("[\n\t]")
			t.bDesc = isstring(t.desc) and not t.desc:find("[\n\t]")

			local g = tDoorGeo[e]
			if g then g.iSeen = iDoorsRefresh end

		end

		for i = #tDoorsCalcCache, n + 1, -1 do
			tDoorsCalcCache[i] = nil
		end

		-- Geometrie gardee seulement pour les portes encore listees
		for e, g in pairs(tDoorGeo) do
			if g.iSeen ~= iDoorsRefresh then tDoorGeo[e] = nil end
		end

		iDoorsCalcCooldown = CurTime() + .5

	end

	if #tDoorsCalcCache == 0 then return end

	local iSin = math.sin(CurTime()) * 50
	local vecShoot

    -- Find all the doors and draw the HUD
    for i, t in ipairs(tDoorsCalcCache) do

        local e = t.ent
        if not IsValid(e) then continue end

        vecShoot = vecShoot or LocalPlayer():GetShootPos()
        local vecStart, angPos = SHUD_DoorPos(e, vecShoot)

        cam.Start3D2D(vecStart, angPos, 0.05)

            SHUD_DoorText(t.title, t.bTitle, FONT3D_BOLD85, iSin)
            SHUD_DoorText(t.desc, t.bDesc, FONT3D_MED55, 80 + iSin)

        cam.End3D2D()

    end

end)

-- Remove the health and name of a player
hook.Add("HUDDrawTargetID", "SHUD:HUDDrawTargetID", function()
	return false
end)

-- Open a map menu when pressing a key
hook.Add("PlayerButtonDown", "SHUD:PlayerButtonDown", function(pPlayer, iButton)

	if not IsValid(pPlayer) then return end
	if not IsFirstTimePredicted() then return end

	if iButton == SHUD.Config.MapOpenKey then

		if IsValid(SHUD.vMenu) then

			SHUD.vMenu:Remove()
			SHUD.vMenu = nil

		else
			SHUD:OpenMinimapMenu()
		end

	end

end)

-- Hide default HUD
hook.Add("HUDShouldDraw", "SHUD:HUDShouldDraw", function(sName)

	if Sunset.Constants["sHUDElements"][sName] then
		return false
	end

end)

-- ===========================================================================
-- Rappel des touches (12/12/2026) : « F1 Boutique   F4 Métiers   F6 Menu perso »
-- en haut à gauche, sans fond, centré sur la hauteur de la barre d'infos.
--   Réglage du F6 (Options › Affichage), convar sunset_rappel_touches :
--   0 auto, 1 complet, 2 touches seules, 3 caché.
--   Auto : complet pendant 2 minutes après la connexion, puis touches seules.
--   Reste complet pour un joueur qui a moins de 5 h de jeu (temps de jeu SAM).
--   Caché tant qu'un menu ou le chat est ouvert, quand on vise, quand on est
--   mort et quand le HUD est coupé dans le F6.
--   Les touches sont lues dans la config des menus : si l'une change, le texte suit.
-- ===========================================================================
local cvRappel = CreateClientConVar("sunset_rappel_touches", "0", true, false,
	"Rappel des touches F1, F4, F6 en haut à gauche (0 auto, 1 complet, 2 touches seules, 3 caché)", 0, 3)

local RAPPEL_COMPLET_S = 120        -- durée du mode complet après la connexion (auto)
local RAPPEL_NOUVEAU_S = 5 * 3600   -- en dessous, toujours complet (auto)

local function RappelNomTouche(iKey, sDefaut)
	local s = isnumber(iKey) and input.GetKeyName(iKey)
	return (isstring(s) and s ~= "") and s:upper() or sDefaut
end

local tRappel = {
	{ sLabel = "Boutique", bAccent = true, fcKey = function()
		return RappelNomTouche(SBuy and SBuy.Config and SBuy.Config.KeyOpenMenu, "F1")
	end },
	{ sLabel = "Métiers", fcKey = function()
		local s = input.LookupBinding("gm_showspare2")
		return (isstring(s) and s ~= "") and s:upper() or "F4"
	end },
	{ sLabel = "Menu perso", fcKey = function()
		return RappelNomTouche(SF5Menu and SF5Menu.Config and SF5Menu.Config.ButtonMenu, "F6")
	end },
}

-- Gardés dans SHUD : un lua refresh ne relance pas les 2 minutes
SHUD._fRappelDebut = SHUD._fRappelDebut or RealTime()

local R = { fAlpha = 0, fLbl = 1, fNext = 0 }
local colKeyBg     = Color(20, 22, 28, 180)
local colKeyBord   = Color(255, 255, 255, 60)
local colKeyTxt    = Color(255, 255, 255, 255)
local colAccBg     = Color(255, 154, 46, 255)
local colAccBord   = Color(255, 192, 122, 255)
local colAccTxt    = Color(26, 16, 0, 255)
local colOmbre     = Color(0, 0, 0, 110)
local colLbl       = Color(255, 255, 255, 230)
local colLblOmbre  = Color(0, 0, 0, 200)
local bRappelChat  = false

hook.Add("StartChat", "SHUD:RappelTouches", function() bRappelChat = true end)
hook.Add("FinishChat", "SHUD:RappelTouches", function() bRappelChat = false end)

-- Mesures (résolution) et noms des touches, refaits toutes les 5 s au plus
local function RappelLayout()
	local sw, sh = Sunset.ScrW, Sunset.ScrH
	if R.sw == sw and R.sh == sh and RealTime() < R.fNext then return end
	R.sw, R.sh, R.fNext = sw, sh, RealTime() + 5

	local fScale = SHUD.Config.InfosHUDScale or 1
	R.cy      = Sunset:RY(SHUD.Config.InfosHUDPosY or 14) + Sunset:RY(34 * fScale) / 2
	R.x       = Sunset:RX(25)
	R.keyH    = math.Round(Sunset:RY(28))
	R.keyPad  = Sunset:RX(8)
	R.rad     = math.max(3, math.Round(Sunset:RY(5)))
	R.bord    = math.max(1, math.Round(Sunset:RY(1)))
	R.bordBas = math.max(2, math.Round(Sunset:RY(3)))
	R.gapLbl  = Sunset:RX(10)
	R.gapMax  = Sunset:RX(24)
	R.gapMin  = Sunset:RX(8)
	R.fontKey = Sunset:CreateFont("Bold", 13)
	R.fontLbl = Sunset:CreateFont("Bold", 16)

	for _, t in ipairs(tRappel) do
		t.sKey = t.fcKey()
		surface.SetFont(R.fontKey)
		t.wKey = math.max(R.keyH, surface.GetTextSize(t.sKey) + R.keyPad * 2)
		surface.SetFont(R.fontLbl)
		t.wLbl = surface.GetTextSize(t.sLabel)
	end
end

-- Auto : complet au début et pour les nouveaux, sinon touches seules
local function RappelComplet(ply)
	local i = cvRappel:GetInt()
	if i == 1 then return true end
	if i == 2 then return false end
	if RealTime() - SHUD._fRappelDebut < RAPPEL_COMPLET_S then return true end

	if not R.fNouveauNext or RealTime() > R.fNouveauNext then
		R.fNouveauNext = RealTime() + 30
		if ply.sam_get_nwvar and ply.sam_get_play_time then
			-- Temps SAM pas encore reçu : on garde le mode complet
			if (ply:sam_get_nwvar("join_time", 0) or 0) == 0 then
				R.bNouveau = true
			else
				R.bNouveau = ply:sam_get_play_time() < RAPPEL_NOUVEAU_S
			end
		else
			R.bNouveau = false
		end
	end
	return R.bNouveau
end

local function RappelVise(ply)
	local wep = ply:GetActiveWeapon()
	return IsValid(wep) and isfunction(wep.GetIronSights) and wep:GetIronSights() and true or false
end

hook.Add("HUDPaint", "SHUD:RappelTouches", function()

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local iMode = cvRappel:GetInt()
	local bCache = iMode == 3 or bRappelChat or not ply:Alive()
		or not (SF5Menu and SF5Menu.GlobalVars and SF5Menu.GlobalVars.bShowLocalHUD ~= false)
		or vgui.CursorVisible() or IsValid(Sunset.vGTAMenu) or RappelVise(ply)

	-- Garde sa place en haut à gauche même caché un instant (chat, visée) : la radio, les cartes
	-- de famille et les notifications se rangent dessous sans sauter (Sunset.Epure.Pile).
	if iMode ~= 3 and Sunset.Epure and (SF5Menu and SF5Menu.GlobalVars and SF5Menu.GlobalVars.bShowLocalHUD ~= false) then
		-- hauteur = du haut de la pile (U(17)) au bas des touches : juste aussi en 4:3, où RY et U diffèrent
		local iBas = R.cy and math.Round(R.cy + R.keyH / 2)
		Sunset.Epure.Pile("hg", "touches", 1, iBas and math.max(0, iBas - Sunset.Epure.U(17)) or math.Round(Sunset:RY(28)))
	end

	local ft = FrameTime()
	R.fAlpha = Lerp(math.min(ft * 8, 1), R.fAlpha, bCache and 0 or 1)
	R.fLbl = Lerp(math.min(ft * 4, 1), R.fLbl, RappelComplet(ply) and 1 or 0)
	if R.fAlpha < 0.01 then return end

	RappelLayout()

	local fLbl = R.fLbl
	local cy, keyH = R.cy, R.keyH
	local y = math.Round(cy - keyH / 2)
	local x = R.x
	local gap = R.gapMin + (R.gapMax - R.gapMin) * fLbl
	colLbl.a = 230 * fLbl
	colLblOmbre.a = 200 * fLbl

	surface.SetAlphaMultiplier(R.fAlpha)

	for _, t in ipairs(tRappel) do
		local w = t.wKey
		local bAcc = t.bAccent

		draw.RoundedBox(R.rad, x, y + R.bord, w, keyH, colOmbre)
		draw.RoundedBox(R.rad, x, y, w, keyH, bAcc and colAccBord or colKeyBord)
		draw.RoundedBox(R.rad, x + R.bord, y + R.bord, w - R.bord * 2, keyH - R.bord - R.bordBas, bAcc and colAccBg or colKeyBg)
		draw.SimpleText(t.sKey, R.fontKey, x + w / 2, y + (keyH - R.bordBas + R.bord) / 2, bAcc and colAccTxt or colKeyTxt, 1, 1)
		x = x + w

		if fLbl > 0.02 then
			local lx = x + R.gapLbl
			draw.SimpleText(t.sLabel, R.fontLbl, lx + 1, cy + 1, colLblOmbre, 0, 1)
			draw.SimpleText(t.sLabel, R.fontLbl, lx, cy, colLbl, 0, 1)
		end
		x = x + (R.gapLbl + t.wLbl) * fLbl + gap
	end

	surface.SetAlphaMultiplier(1)

end)

