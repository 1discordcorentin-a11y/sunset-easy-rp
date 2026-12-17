-- oink.industries
-- lua source: addons/opti_wks_workshoplua/lua/autorun/thirdperson.lua
/*                                                                                                             
 ,---. ,--.              ,--.          ,--------,--.    ,--.        ,--,------.                                 
'   .-'`--,--,--,--.,---.|  |,---.     '--.  .--|  ,---.`--,--.--.,-|  |  .--. ',---.,--.--.,---. ,---.,--,--,  
`.  `-.,--|        | .-. |  | .-. :       |  |  |  .-.  ,--|  .--' .-. |  '--' | .-. |  .--(  .-'| .-. |      \ 
.-'    |  |  |  |  | '-' |  \   --.       |  |  |  | |  |  |  |  \ `-' |  | --'\   --|  |  .-'  `' '-' |  ||  | 
`-----'`--`--`--`--|  |-'`--'`----'       `--'  `--' `--`--`--'   `---'`--'     `----`--'  `----' `---'`--''--'
Par FailCake :D (edunad)
Version securisee - Sans Smooth/Shoulder, Collision forcee, Menu moderne
Blocage anti-triche : coupee avec une arme TFA en main + 60s de cooldown
Optimise pour 100 joueurs
*/

// PARTAGE - Limites serveur
CreateConVar("simple_thirdperson_maxdistance", "120", { FCVAR_REPLICATED, FCVAR_ARCHIVE } , "Definit la distance maximum du joueur (0 = desactive)")
CreateConVar("simple_thirdperson_maxright", "10", { FCVAR_REPLICATED, FCVAR_ARCHIVE } , "Definit le decalage droite maximum du joueur (0 = desactive)")
CreateConVar("simple_thirdperson_maxup", "10", { FCVAR_REPLICATED, FCVAR_ARCHIVE } , "Definit la hauteur maximum du joueur (0 = desactive)")

CreateConVar("simple_thirdperson_mindistance", "15", { FCVAR_REPLICATED, FCVAR_ARCHIVE } , "Definit la distance minimum du joueur (0 = desactive)")
CreateConVar("simple_thirdperson_minright", "-10", { FCVAR_REPLICATED, FCVAR_ARCHIVE } , "Definit le decalage gauche minimum du joueur")
CreateConVar("simple_thirdperson_minup", "-10", { FCVAR_REPLICATED, FCVAR_ARCHIVE } , "Definit la hauteur minimum du joueur")

if CLIENT then	

	CreateClientConVar( "simple_thirdperson_enabled", "0", true, false )
	CreateClientConVar( "simple_thirdperson_cam_distance", "100", true, false )
	CreateClientConVar( "simple_thirdperson_cam_right", "0", true, false )
	CreateClientConVar( "simple_thirdperson_cam_up", "0", true, false )
	
	CreateClientConVar( "simple_thirdperson_hide_crosshair", "0", true, false )
	CreateClientConVar( "simple_thirdperson_enable_custom_crosshair", "0", true, false )
	CreateClientConVar( "simple_thirdperson_custom_crosshair_r", "255", true, false )
	CreateClientConVar( "simple_thirdperson_custom_crosshair_g", "230", true, false )
	CreateClientConVar( "simple_thirdperson_custom_crosshair_b", "0", true, false )
	CreateClientConVar( "simple_thirdperson_custom_crosshair_a", "240", true, false )
	
	// ============================================
	// COULEURS DU THEME
	// ============================================
	
	local Couleurs = {
		fond = Color(25, 25, 35, 250),
		entete = Color(35, 35, 50, 255),
		accent = Color(100, 150, 255),
		accentSurvol = Color(130, 175, 255),
		accentDesactive = Color(80, 80, 100),
		texte = Color(255, 255, 255),
		texteSombre = Color(180, 180, 190),
		succes = Color(100, 200, 100),
		danger = Color(200, 100, 100),
		curseur = Color(60, 60, 80),
		curseurRempli = Color(100, 150, 255),
	}
	
	// ============================================
	// BLOCAGE ANTI-TRICHE : ARMES TFA
	// La troisieme personne est coupee tant que le joueur
	// tient une arme TFA, puis pendant un cooldown apres
	// l'avoir rangee (empeche de repasser en vue exterieure
	// pour voir les ennemis derriere un mur avant de tirer)
	// ============================================

	local DUREE_COOLDOWN = 60 -- secondes apres avoir range l'arme

	local function EstArmeTFA(arme)
		if !IsValid(arme) then return false end
		if arme.IsTFAWeapon then return true end -- marqueur de tfa_gun_base (et toutes ses derivees)
		return string.sub(arme:GetClass(), 1, 4) == "tfa_"
	end

	// ============================================
	// CACHE POUR OPTIMISATION (100 joueurs)
	// Toutes les valeurs sont mises en cache pour eviter
	// les appels GetConVar() a chaque frame
	// ============================================

	local Cache = {
		-- Etat
		active = false,
		viseurPerso = false,
		cacherViseur = false,

		-- Blocage arme TFA
		armeTFA = false,
		finCooldown = 0,

		-- Camera (utilise dans CalcView a chaque frame)
		distance = 100,
		droite = 0,
		haut = 0,
		
		-- Limites serveur
		distanceMax = 120,
		distanceMin = 15,
		droiteMax = 10,
		droiteMin = -10,
		hautMax = 10,
		hautMin = -10,
		
		-- Viseur
		viseurR = 255,
		viseurV = 230,
		viseurB = 0,
		viseurA = 240,
	}

	local dernierAvertissement = 0

	local function TempsRestant()
		return math.max(0, math.ceil(Cache.finCooldown - CurTime()))
	end

	-- La vue exterieure est interdite avec une arme TFA en main,
	-- et pendant DUREE_COOLDOWN secondes apres l'avoir rangee
	local function EstBloque()
		return Cache.armeTFA or CurTime() < Cache.finCooldown
	end

	local function AvertirBlocage()
		if CurTime() - dernierAvertissement < 3 then return end
		dernierAvertissement = CurTime()

		if Cache.armeTFA then
			chat.AddText(Color(255,255,255), "[", Color(100, 150, 255), "TroisiemePersonne", Color(255,255,255), "] ", Color(200, 100, 100), "Indisponible avec une arme en main.")
		else
			chat.AddText(Color(255,255,255), "[", Color(100, 150, 255), "TroisiemePersonne", Color(255,255,255), "] ", Color(200, 100, 100), "Arme rangee recemment - disponible dans " .. TempsRestant() .. "s.")
		end
	end

	local function MettreAJourCache()
		Cache.active = GetConVar("simple_thirdperson_enabled"):GetBool()
		Cache.viseurPerso = GetConVar("simple_thirdperson_enable_custom_crosshair"):GetBool()
		Cache.cacherViseur = GetConVar("simple_thirdperson_hide_crosshair"):GetBool()
		
		Cache.distance = GetConVar("simple_thirdperson_cam_distance"):GetFloat()
		Cache.droite = GetConVar("simple_thirdperson_cam_right"):GetFloat()
		Cache.haut = GetConVar("simple_thirdperson_cam_up"):GetFloat()
		
		Cache.distanceMax = GetConVar("simple_thirdperson_maxdistance"):GetFloat()
		Cache.distanceMin = GetConVar("simple_thirdperson_mindistance"):GetFloat()
		Cache.droiteMax = GetConVar("simple_thirdperson_maxright"):GetFloat()
		Cache.droiteMin = GetConVar("simple_thirdperson_minright"):GetFloat()
		Cache.hautMax = GetConVar("simple_thirdperson_maxup"):GetFloat()
		Cache.hautMin = GetConVar("simple_thirdperson_minup"):GetFloat()
		
		Cache.viseurR = GetConVar("simple_thirdperson_custom_crosshair_r"):GetInt()
		Cache.viseurV = GetConVar("simple_thirdperson_custom_crosshair_g"):GetInt()
		Cache.viseurB = GetConVar("simple_thirdperson_custom_crosshair_b"):GetInt()
		Cache.viseurA = GetConVar("simple_thirdperson_custom_crosshair_a"):GetInt()
	end
	
	timer.Create("SimpleTP_MiseAJourCache", 0.3, 0, MettreAJourCache)
	MettreAJourCache()

	// ============================================
	// SURVEILLANCE DE L'ARME (leger, 10x/sec)
	// Un seul GetActiveWeapon par tick de timer :
	// aucun cout en frame, blocage quasi instantane
	// ============================================

	local function VerifierArme()
		local joueur = LocalPlayer()
		if !IsValid(joueur) then return end

		Cache.armeTFA = EstArmeTFA(joueur:GetActiveWeapon())

		-- Tant que l'arme est en main, le cooldown est repousse
		if Cache.armeTFA then
			Cache.finCooldown = CurTime() + DUREE_COOLDOWN
		end

		-- Coupe la vue si elle etait active (convar force a 0 pour
		-- que l'etat affiche dans le menu reste coherent)
		if Cache.active and EstBloque() then
			RunConsoleCommand("simple_thirdperson_enabled", "0")
			Cache.active = false
			AvertirBlocage()
		end
	end

	timer.Create("SimpleTP_VerifArme", 0.1, 0, VerifierArme)
	VerifierArme()

	-- Bascule centralisee : refuse l'activation pendant le blocage
	local function BasculerActivation()
		local actuel = GetConVar("simple_thirdperson_enabled"):GetBool()

		if !actuel then
			VerifierArme() -- etat de l'arme a jour avant d'autoriser
			if EstBloque() then
				AvertirBlocage()
				return
			end
		end

		local nouveau = !actuel
		RunConsoleCommand("simple_thirdperson_enabled", nouveau and "1" or "0")
		Cache.active = nouveau
	end

	local Editeur = {}
	Editeur.PANNEAU = nil
	
	// ============================================
	// FONCTIONS UTILITAIRES
	// ============================================
	
	local function EchelleEcran(taille)
		return math.Round(taille * (ScrH() / 1080))
	end
	
	-- Calcul optimise des valeurs camera (utilise le cache)
	local function ObtenirValeurCamera(valeur, valMin, valMax)
		if valMax != 0 and valMin != 0 then
			if valMin > valMax then return valeur end
			return math.Clamp(valeur, valMin, valMax)
		end
		return valeur
	end
	
	// ============================================
	// COMPOSANTS INTERFACE MODERNE
	// ============================================
	
	local function CreerCurseurModerne(parent, libelle, x, y, l, convar, valMin, valMax)
		local h = EchelleEcran(50)
		
		local conteneur = vgui.Create("DPanel", parent)
		conteneur:SetPos(x, y)
		conteneur:SetSize(l, h)
		conteneur.Paint = function() end
		
		local etiquette = vgui.Create("DLabel", conteneur)
		etiquette:SetPos(0, 0)
		etiquette:SetSize(l, EchelleEcran(18))
		etiquette:SetText(libelle)
		etiquette:SetFont("SimpleTP_Texte")
		etiquette:SetTextColor(Couleurs.texteSombre)
		
		local curseur = vgui.Create("DNumSlider", conteneur)
		curseur:SetPos(-EchelleEcran(10), EchelleEcran(12))
		curseur:SetSize(l + EchelleEcran(20), EchelleEcran(35))
		curseur:SetText("")
		curseur:SetMin(valMin)
		curseur:SetMax(valMax)
		curseur:SetDecimals(0)
		curseur:SetConVar(convar)
		
		curseur.Slider.Paint = function(self, pl, ph)
			local barreH = EchelleEcran(6)
			local barreY = ph/2 - barreH/2
			draw.RoundedBox(EchelleEcran(3), 0, barreY, pl, barreH, Couleurs.curseur)
			
			local fraction = (curseur:GetValue() - valMin) / (valMax - valMin)
			if fraction > 0 then
				draw.RoundedBox(EchelleEcran(3), 0, barreY, math.max(pl * fraction, EchelleEcran(6)), barreH, Couleurs.curseurRempli)
			end
		end
		
		curseur.Slider.Knob.Paint = function(self, pl, ph)
			draw.RoundedBox(pl/2, 0, 0, pl, ph, Couleurs.accent)
		end
		
		curseur.TextArea:SetFont("SimpleTP_Texte")
		curseur.TextArea:SetTextColor(Couleurs.texte)
		
		return conteneur, curseur
	end
	
	local function CreerSelecteurCouleur(parent, libelle, x, y, l, convarR, convarV, convarB, convarA)
		local h = EchelleEcran(35)
		
		local conteneur = vgui.Create("DPanel", parent)
		conteneur:SetPos(x, y)
		conteneur:SetSize(l, h)
		conteneur.Paint = function() end
		
		local etiquette = vgui.Create("DLabel", conteneur)
		etiquette:SetPos(0, EchelleEcran(8))
		etiquette:SetText(libelle)
		etiquette:SetFont("SimpleTP_Texte")
		etiquette:SetTextColor(Couleurs.texteSombre)
		etiquette:SizeToContents()
		
		local apercu = vgui.Create("DPanel", conteneur)
		apercu:SetPos(l - EchelleEcran(100), 0)
		apercu:SetSize(EchelleEcran(30), h)
		apercu.Paint = function(self, pl, ph)
			draw.RoundedBox(EchelleEcran(4), 0, EchelleEcran(4), pl, ph - EchelleEcran(8), Color(Cache.viseurR, Cache.viseurV, Cache.viseurB, Cache.viseurA))
			surface.SetDrawColor(60, 60, 80)
			surface.DrawOutlinedRect(0, EchelleEcran(4), pl, ph - EchelleEcran(8), 1)
		end
		
		local boutonModifier = vgui.Create("DButton", conteneur)
		boutonModifier:SetPos(l - EchelleEcran(60), EchelleEcran(4))
		boutonModifier:SetSize(EchelleEcran(60), h - EchelleEcran(8))
		boutonModifier:SetText("")
		boutonModifier.Paint = function(self, pl, ph)
			local col = self:IsHovered() and Couleurs.accentSurvol or Couleurs.accent
			draw.RoundedBox(EchelleEcran(4), 0, 0, pl, ph, col)
			draw.SimpleText("Modifier", "SimpleTP_Petit", pl/2, ph/2, Couleurs.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		boutonModifier.DoClick = function()
			local fenetreCouleur = vgui.Create("DFrame")
			fenetreCouleur:SetSize(EchelleEcran(250), EchelleEcran(280))
			fenetreCouleur:SetTitle("")
			fenetreCouleur:Center()
			fenetreCouleur:MakePopup()
			fenetreCouleur:ShowCloseButton(false)
			fenetreCouleur.Paint = function(self, pl, ph)
				draw.RoundedBox(EchelleEcran(8), 0, 0, pl, ph, Couleurs.fond)
				draw.RoundedBox(EchelleEcran(8), 0, 0, pl, EchelleEcran(30), Couleurs.entete)
				draw.SimpleText("Couleur du Viseur", "SimpleTP_Texte", EchelleEcran(10), EchelleEcran(15), Couleurs.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			
			local boutonFermer = vgui.Create("DButton", fenetreCouleur)
			boutonFermer:SetPos(EchelleEcran(220), EchelleEcran(5))
			boutonFermer:SetSize(EchelleEcran(20), EchelleEcran(20))
			boutonFermer:SetText("")
			boutonFermer.Paint = function(self, pl, ph)
				local col = self:IsHovered() and Couleurs.danger or Couleurs.texteSombre
				draw.SimpleText("X", "SimpleTP_Texte", pl/2, ph/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			boutonFermer.DoClick = function() fenetreCouleur:Close() end
			
			local melangeur = vgui.Create("DColorMixer", fenetreCouleur)
			melangeur:SetPos(EchelleEcran(10), EchelleEcran(40))
			melangeur:SetSize(EchelleEcran(230), EchelleEcran(180))
			melangeur:SetPalette(false)
			melangeur:SetAlphaBar(true)
			melangeur:SetColor(Color(Cache.viseurR, Cache.viseurV, Cache.viseurB, Cache.viseurA))
			melangeur.ValueChanged = function(self, col)
				RunConsoleCommand(convarR, col.r)
				RunConsoleCommand(convarV, col.g)
				RunConsoleCommand(convarB, col.b)
				RunConsoleCommand(convarA, col.a)
			end
			
			local boutonValider = vgui.Create("DButton", fenetreCouleur)
			boutonValider:SetPos(EchelleEcran(10), EchelleEcran(230))
			boutonValider:SetSize(EchelleEcran(230), EchelleEcran(35))
			boutonValider:SetText("")
			boutonValider.Paint = function(self, pl, ph)
				local col = self:IsHovered() and Couleurs.succes or Color(80, 180, 80)
				draw.RoundedBox(EchelleEcran(6), 0, 0, pl, ph, col)
				draw.SimpleText("Valider", "SimpleTP_Bouton", pl/2, ph/2, Couleurs.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			boutonValider.DoClick = function() fenetreCouleur:Close() end
		end
		
		return conteneur
	end
	
	// ============================================
	// MENU PRINCIPAL
	// ============================================
	
	-- Menu contextuel (C) - ouvre directement le menu moderne
	list.Set("DesktopWindows", "ThirdPerson", {
		title = "Troisieme Personne",
		icon = "icon32/zoom_extend.png",
		width = 0,
		height = 0,
		onewindow = true,
		init = function(icn, pnl)
			-- Ferme le panneau par defaut immediatement
			if pnl and IsValid(pnl) then
				pnl:SetVisible(false)
				pnl:Close()
			end
			-- Ouvre notre menu moderne
			timer.Simple(0, function()
				ConstruireMenu()
			end)
		end
	})
	
	function ConstruireMenu()
		if Editeur.PANNEAU and IsValid(Editeur.PANNEAU) then
			Editeur.PANNEAU:Remove()
		end
		
		-- Creer les polices
		surface.CreateFont("SimpleTP_Titre", {
			font = "Roboto",
			size = EchelleEcran(22),
			weight = 700,
		})
		surface.CreateFont("SimpleTP_Bouton", {
			font = "Roboto",
			size = EchelleEcran(14),
			weight = 600,
		})
		surface.CreateFont("SimpleTP_Texte", {
			font = "Roboto",
			size = EchelleEcran(13),
			weight = 500,
		})
		surface.CreateFont("SimpleTP_Petit", {
			font = "Roboto",
			size = EchelleEcran(11),
			weight = 500,
		})
		
		local menuL = EchelleEcran(350)
		local menuH = EchelleEcran(400)
		
		local fenetre = vgui.Create("DFrame")
		fenetre:SetSize(menuL, menuH)
		fenetre:SetPos(ScrW()/2 - menuL/2, ScrH()/2 - menuH/2)
		fenetre:SetTitle("")
		fenetre:SetDraggable(true)
		fenetre:ShowCloseButton(false)
		fenetre:MakePopup()
		
		fenetre.Paint = function(self, l, h)
			-- Ombre
			draw.RoundedBox(EchelleEcran(12), EchelleEcran(4), EchelleEcran(4), l, h, Color(0, 0, 0, 100))
			-- Fond principal
			draw.RoundedBox(EchelleEcran(10), 0, 0, l, h, Couleurs.fond)
			-- En-tete
			draw.RoundedBox(EchelleEcran(10), 0, 0, l, EchelleEcran(50), Couleurs.entete)
			draw.RoundedBox(0, 0, EchelleEcran(40), l, EchelleEcran(10), Couleurs.entete)
			-- Titre
			draw.SimpleText("Troisieme Personne", "SimpleTP_Titre", EchelleEcran(15), EchelleEcran(25), Couleurs.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			-- Ligne accent
			surface.SetDrawColor(Couleurs.accent)
			surface.DrawRect(0, EchelleEcran(50), l, EchelleEcran(2))
		end
		
		Editeur.PANNEAU = fenetre
		
		-- Bouton fermer
		local boutonFermer = vgui.Create("DButton", fenetre)
		boutonFermer:SetPos(menuL - EchelleEcran(40), EchelleEcran(10))
		boutonFermer:SetSize(EchelleEcran(30), EchelleEcran(30))
		boutonFermer:SetText("")
		boutonFermer.Paint = function(self, pl, ph)
			local col = self:IsHovered() and Couleurs.danger or Couleurs.texteSombre
			if self:IsHovered() then
				draw.RoundedBox(EchelleEcran(6), 0, 0, pl, ph, Color(200, 60, 60, 50))
			end
			draw.SimpleText("X", "SimpleTP_Titre", pl/2, ph/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		boutonFermer.DoClick = function() fenetre:Close() end
		
		-- Contenu deroulant
		local defilement = vgui.Create("DScrollPanel", fenetre)
		defilement:SetPos(EchelleEcran(15), EchelleEcran(60))
		defilement:SetSize(menuL - EchelleEcran(30), menuH - EchelleEcran(75))
		
		local barreDefil = defilement:GetVBar()
		barreDefil:SetWide(EchelleEcran(6))
		barreDefil.Paint = function(self, l, h)
			draw.RoundedBox(EchelleEcran(3), 0, 0, l, h, Couleurs.curseur)
		end
		barreDefil.btnUp.Paint = function() end
		barreDefil.btnDown.Paint = function() end
		barreDefil.btnGrip.Paint = function(self, l, h)
			draw.RoundedBox(EchelleEcran(3), 0, 0, l, h, Couleurs.accent)
		end
		
		local contenuL = menuL - EchelleEcran(45)
		local posY = 0
		
		// ============================================
		// SECTION: ACTIVER/DESACTIVER
		// ============================================
		
		local boutonActiver = vgui.Create("DButton", defilement)
		boutonActiver:SetPos(0, posY)
		boutonActiver:SetSize(contenuL, EchelleEcran(45))
		boutonActiver:SetText("")
		
		boutonActiver.Paint = function(self, pl, ph)
			local bloque = EstBloque()
			local actif = Cache.active and !bloque

			local col = Couleurs.danger
			if bloque then
				col = Couleurs.accentDesactive
			elseif actif then
				col = Couleurs.succes
			end

			if self:IsHovered() then
				col = Color(col.r + 20, col.g + 20, col.b + 20)
			end
			draw.RoundedBox(EchelleEcran(8), 0, 0, pl, ph, col)

			local texte = actif and "ACTIVE" or "DESACTIVE"
			if bloque then
				texte = Cache.armeTFA and "BLOQUE - ARME EN MAIN" or ("BLOQUE - " .. TempsRestant() .. "s")
			end
			draw.SimpleText(texte, "SimpleTP_Bouton", pl/2, ph/2, Couleurs.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		boutonActiver.DoClick = BasculerActivation

		posY = posY + EchelleEcran(48)

		-- Rappel de la regle anti-triche
		local infoBlocage = vgui.Create("DLabel", defilement)
		infoBlocage:SetPos(0, posY)
		infoBlocage:SetSize(contenuL, EchelleEcran(14))
		infoBlocage:SetFont("SimpleTP_Petit")
		infoBlocage:SetTextColor(Couleurs.texteSombre)
		infoBlocage:SetText("")
		infoBlocage.Think = function(self)
			local texte
			if Cache.armeTFA then
				texte = "Coupee tant qu'une arme est en main"
			elseif CurTime() < Cache.finCooldown then
				texte = "Arme rangee - de nouveau disponible dans " .. TempsRestant() .. "s"
			else
				texte = "Se coupe automatiquement avec une arme en main"
			end

			-- Evite un SetText (et donc un relayout) a chaque frame
			if self.DernierTexte != texte then
				self.DernierTexte = texte
				self:SetText(texte)
			end
		end

		posY = posY + EchelleEcran(22)
		
		// ============================================
		// SECTION: CAMERA
		// ============================================
		
		local titreCamera = vgui.Create("DLabel", defilement)
		titreCamera:SetPos(0, posY)
		titreCamera:SetText("PARAMETRES CAMERA")
		titreCamera:SetFont("SimpleTP_Petit")
		titreCamera:SetTextColor(Couleurs.accent)
		titreCamera:SizeToContents()
		
		posY = posY + EchelleEcran(20)
		
		-- Distance
		CreerCurseurModerne(defilement, "Distance", 0, posY, contenuL, "simple_thirdperson_cam_distance", 15, 120)
		posY = posY + EchelleEcran(55)
		
		-- Hauteur
		CreerCurseurModerne(defilement, "Hauteur (Haut/Bas)", 0, posY, contenuL, "simple_thirdperson_cam_up", -10, 10)
		posY = posY + EchelleEcran(55)
		
		-- Droite/Gauche
		CreerCurseurModerne(defilement, "Decalage (Gauche/Droite)", 0, posY, contenuL, "simple_thirdperson_cam_right", -10, 10)
		posY = posY + EchelleEcran(60)
		
		// ============================================
		// SECTION: VISEUR
		// ============================================
		
		local titreViseur = vgui.Create("DLabel", defilement)
		titreViseur:SetPos(0, posY)
		titreViseur:SetText("VISEUR")
		titreViseur:SetFont("SimpleTP_Petit")
		titreViseur:SetTextColor(Couleurs.accent)
		titreViseur:SizeToContents()
		
		posY = posY + EchelleEcran(20)
		
		-- Activer viseur personnalise
		local boutonViseur = vgui.Create("DButton", defilement)
		boutonViseur:SetPos(0, posY)
		boutonViseur:SetSize(contenuL, EchelleEcran(32))
		boutonViseur:SetText("")
		
		boutonViseur.Paint = function(self, pl, ph)
			local actif = Cache.viseurPerso
			local col = actif and Couleurs.succes or Couleurs.accentDesactive
			if self:IsHovered() then
				col = Color(col.r + 15, col.g + 15, col.b + 15)
			end
			draw.RoundedBox(EchelleEcran(6), 0, 0, pl, ph, col)
			
			local texte = actif and "Viseur Personnalise: ACTIF" or "Viseur Personnalise: INACTIF"
			draw.SimpleText(texte, "SimpleTP_Texte", pl/2, ph/2, Couleurs.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		
		boutonViseur.DoClick = function()
			local actuel = GetConVar("simple_thirdperson_enable_custom_crosshair"):GetBool()
			RunConsoleCommand("simple_thirdperson_enable_custom_crosshair", actuel and "0" or "1")
			MettreAJourCache()
		end
		
		posY = posY + EchelleEcran(38)
		
		-- Selecteur de couleur
		CreerSelecteurCouleur(defilement, "Couleur:", 0, posY, contenuL,
			"simple_thirdperson_custom_crosshair_r",
			"simple_thirdperson_custom_crosshair_g",
			"simple_thirdperson_custom_crosshair_b",
			"simple_thirdperson_custom_crosshair_a"
		)
		
		posY = posY + EchelleEcran(45)
		
		// ============================================
		// BOUTON REINITIALISER
		// ============================================
		
		local boutonReset = vgui.Create("DButton", defilement)
		boutonReset:SetPos(0, posY)
		boutonReset:SetSize(contenuL, EchelleEcran(35))
		boutonReset:SetText("")
		
		boutonReset.Paint = function(self, pl, ph)
			local col = self:IsHovered() and Color(180, 80, 80) or Color(150, 60, 60)
			draw.RoundedBox(EchelleEcran(6), 0, 0, pl, ph, col)
			draw.SimpleText("Reinitialiser", "SimpleTP_Bouton", pl/2, ph/2, Couleurs.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		
		boutonReset.DoClick = function()
			RunConsoleCommand("simple_thirdperson_cam_distance", 100)
			RunConsoleCommand("simple_thirdperson_cam_right", 0)
			RunConsoleCommand("simple_thirdperson_cam_up", 0)
			chat.AddText(Color(255,255,255), "[", Color(100, 150, 255), "TroisiemePersonne", Color(255,255,255), "] Camera reinitialisee!")
			MettreAJourCache()
		end
	end
	
	// ============================================
	// COMMANDES
	// ============================================
	
	concommand.Add("simple_thirdperson_enable_toggle", BasculerActivation)

	concommand.Add("stp", BasculerActivation)
	
	concommand.Add("simple_thirdperson_menu", function() ConstruireMenu() end)
	
	// ============================================
	// HOOKS OPTIMISES
	// Utilise le Cache au lieu de GetConVar()
	// ============================================
	
	hook.Add("ShouldDrawLocalPlayer", "SimpleTP.AfficherJoueur", function(ply)
		if Cache.active and !EstBloque() then
			return true
		end
	end)

	hook.Add("HUDShouldDraw", "SimpleTP.AfficherHUD", function(nom)
		if Cache.active and (Cache.viseurPerso or Cache.cacherViseur) then
			if nom == "CHudCrosshair" then
				return false
			end
		end
	end)
	
	hook.Add("HUDPaint", "SimpleTP.DessinerHUD", function()
		if !Cache.viseurPerso then return end
	
		local joueur = LocalPlayer()
		if !IsValid(joueur) then return end
		
		local posDepart = joueur:GetShootPos()
		local trace = util.TraceLine({
			start = posDepart,
			endpos = posDepart + joueur:GetAimVector() * 9000,
			filter = joueur
		})
		
		local pos = trace.HitPos:ToScreen()
		local dist = (trace.HitPos - posDepart):LengthSqr() -- LengthSqr plus rapide que Length
		
		if dist < 12250000 then -- 3500^2
			surface.SetDrawColor(Cache.viseurR, Cache.viseurV, Cache.viseurB, Cache.viseurA)
			surface.DrawLine(pos.x - 5, pos.y, pos.x - 8, pos.y)
			surface.DrawLine(pos.x + 5, pos.y, pos.x + 8, pos.y)
			surface.DrawLine(pos.x, pos.y - 5, pos.x, pos.y - 8)
			surface.DrawLine(pos.x, pos.y + 5, pos.x, pos.y + 8)
		end
	end)
	
	// ============================================
	// CALCVIEW - OPTIMISE + COLLISION FORCEE
	// Utilise le Cache - aucun GetConVar() par frame
	// ============================================
	
	hook.Add("CalcView", "SimpleTP.VueCamera", function(joueur, pos, angles, fov)
		if !Cache.active then return end
		if EstBloque() then return end -- arme TFA en main ou cooldown en cours
		if !IsValid(joueur) then return end

		-- Utilise les valeurs du cache (mis a jour toutes les 0.3s)
		local Distance = ObtenirValeurCamera(Cache.distance, Cache.distanceMin, Cache.distanceMax)
		Distance = math.Clamp(Distance, 15, 120)
		
		local Haut = ObtenirValeurCamera(Cache.haut, Cache.hautMin, Cache.hautMax)
		local Droite = ObtenirValeurCamera(Cache.droite, Cache.droiteMin, Cache.droiteMax)
		
		-- COLLISION TOUJOURS FORCEE - Anti-triche
		local posFin = pos + angles:Forward() * -Distance + angles:Right() * Droite + angles:Up() * Haut
		
		local trace = util.TraceLine({
			start = pos,
			endpos = posFin,
			filter = joueur
		})
		
		local posFinale = trace.HitPos
		
		if trace.Fraction < 1.0 then
			posFinale = posFinale + trace.HitNormal * 5
		end
		
		return {
			origin = posFinale,
			angles = angles,
			fov = fov
		}
	end)
	
	print("[TroisiemePersonne] Charge - Optimise pour 100 joueurs - Blocage arme TFA + cooldown " .. DUREE_COOLDOWN .. "s")
end

