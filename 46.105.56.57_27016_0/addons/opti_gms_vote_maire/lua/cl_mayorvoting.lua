-- oink.industries
-- lua source: addons/opti_gms_vote_maire/lua/cl_mayorvoting.lua
--Mayor Voting Main Client Dist
-- SUNSET 13/12/2026 : vote refait avec les outils communs Sunset.Epure de la lib Sunset. Plus de
-- bandeau sombre sur toute la largeur : les candidats avec leur photo de profil Steam, en haut au
-- centre (Sunset.Epure.Pile range le vote avec les annonces du haut de l'écran).
-- Présentation « sondage » (choisie le 13/12) : un candidat par ligne, sa photo, son nom, ses votes
-- et une longue barre. Aperçu sans lancer d'élection (superadmin) : sunset_vote_test.
-- On vote toujours en cliquant sur un candidat (F3 sort la souris) : la commande
-- "mayor_vote <index>" et les messages du serveur n'ont pas changé.
-- panels/cl_votingpanel.lua et panels/cl_playericon.lua (les anciennes cartes) ne servent plus.
if VOTING then VOTING = VOTING
else VOTING = {} end

include('cl_votingfonts.lua') -- le PNJ d'inscription se sert encore de ces polices
include('sh_votingconfig.lua')

-- rechargement à chaud : on retire l'ancienne fenêtre s'il y en a une
if IsValid(VotingMainWindow) then VotingMainWindow:Remove() end
VotingMainWindow = nil
VOTING.MainWindowOpen = false

local E -- Sunset.Epure, pris au premier affichage (la lib peut se charger après ce fichier)
local V -- le vote affiché

local function U(n) return E.U(n) end
local function Police(n) return Sunset:CreateFont("Bold", n) end
local function Votes(n) return n .. (n > 1 and " votes" or " vote") end
local function Present(c) return c.faux or IsValid(c.ply) end

local tCouleurs
local function Couleur(i)
	tCouleurs = tCouleurs or { E.cBleu, E.cRouge, E.cAmbre, E.cVert }
	return tCouleurs[(i - 1) % #tCouleurs + 1]
end

local bUtf8 = utf8 and utf8.len and utf8.sub and true or false

local function Nom(ply)
	local s = ply:Nick()
	if bUtf8 then
		if (utf8.len(s) or 0) > 24 then s = utf8.sub(s, 1, 22) .. "..." end
	elseif #s > 24 then
		s = string.sub(s, 1, 22) .. "..."
	end
	return s
end

-- Raccourcit un nom pour qu'il tienne dans wMax
local function Coupe(s, sPolice, wMax)
	if (E.Largeur(s, sPolice)) <= wMax then return s end
	local n = bUtf8 and utf8.len(s) or #s
	while n and n > 1 do
		n = n - 1
		local t = (bUtf8 and utf8.sub(s, 1, n) or string.sub(s, 1, n)) .. "..."
		if (E.Largeur(t, sPolice)) <= wMax then return t end
	end
	return s
end

local function NomCourt(c, iPolice, wMax)
	local sCle = iPolice .. ":" .. wMax
	if c.sCleCourt ~= sCle then
		c.sCleCourt, c.sCourt = sCle, Coupe(c.nom, Police(iPolice), wMax)
	end
	return c.sCourt
end

local sTitre = "ÉLECTION DU MAIRE"
local cSansPhoto, cVoile = Color(32, 37, 66), Color(13, 16, 36, 175)
local cOmbre = Color(0, 0, 0, 150)

-- Disque (polygone de 40 côtés, dans le sens des aiguilles). Sans couleur : il prépare seulement
-- les sommets, pour le masque de la photo.
local tDisque = {}
local function Disque(cx, cy, r, c)
	for i = 1, 40 do
		local a = i / 40 * math.pi * 2
		local v = tDisque[i]
		if not v then v = {} tDisque[i] = v end
		v.x, v.y = cx + math.cos(a) * r, cy + math.sin(a) * r
	end
	if c then
		draw.NoTexture()
		surface.SetDrawColor(c.r, c.g, c.b, c.a or 255)
		surface.DrawPoly(tDisque)
	end
end

-- Photo de profil Steam du candidat, découpée en rond (même méthode que le HUD), entourée d'un
-- anneau de sa couleur. iTaille : le diamètre voulu pour un écran de 1920 de large.
local function Photo(c, cx, cy, iTaille, cAnneau, iAnneau)
	local d = U(iTaille)
	local r = d / 2
	local x, y = math.Round(cx - r), math.Round(cy - r)
	cx, cy = x + r, y + r

	local e = U(iAnneau or 3)
	Disque(cx, cy, r + e + math.max(1, U(1.5)), cOmbre)
	Disque(cx, cy, r + e, cAnneau)

	local av = c.av
	if IsValid(av) then
		if av.iVoteX ~= x or av.iVoteY ~= y or av.iVoteD ~= d then
			av:SetPos(x, y)
			av:SetSize(d, d)
			av.iVoteX, av.iVoteY, av.iVoteD = x, y, d
		end
		Disque(cx, cy, r)
		render.ClearStencil()
		render.SetStencilEnable(true)
		render.SetStencilWriteMask(1)
		render.SetStencilTestMask(1)
		render.SetStencilReferenceValue(1)
		render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
		render.SetStencilPassOperation(STENCILOPERATION_ZERO)
		render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
		render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
		draw.NoTexture()
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawPoly(tDisque)
		render.SetStencilFailOperation(STENCILOPERATION_ZERO)
		render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
		render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
		av:PaintManual()
		render.SetStencilEnable(false)
		render.ClearStencil()
	else
		-- pas de photo (candidat parti avant le vote, aperçu) : son initiale
		Disque(cx, cy, r, cSansPhoto)
		draw.SimpleText(c.initiale, Police(math.floor(iTaille * 0.44)), cx, cy, cAnneau, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	if not Present(c) then Disque(cx, cy, r, cVoile) end
end

-- Présentation « sondage » : un candidat par ligne. Placer() donne à chacun sa zone (c.rx, c.ry,
-- c.rw, c.rh, qui sert aussi au clic) et renvoie la taille de l'ensemble ; Ligne() en dessine un.
local function Placer(n)
	local rw, rh, g = U(400), U(44), U(8)
	for k, c in ipairs(V.cands) do c.rx, c.ry, c.rw, c.rh = 0, (k - 1) * (rh + g), rw, rh end
	return rw, n * rh + math.max(0, n - 1) * g
end

local function Ligne(c, x, y, bMarque, fPart)
	local bLa = Present(c)
	local cC = bLa and c.c or E.cGris
	Photo(c, x + U(22), y + c.rh / 2, 38, cC, bMarque and 4 or 2)

	local bFlash = c.flash and CurTime() - c.flash < 0.35
	local wVotes = E.Texte(bLa and Votes(c.votes) or "déconnecté", Police(14), x + c.rw, y + U(13), bFlash and E.cTexte or cC, TEXT_ALIGN_RIGHT)
	local xT = x + U(54)
	E.Texte(NomCourt(c, 15, c.rw - U(54) - wVotes - U(10)), Police(15), xT, y + U(13), (bMarque and c.c) or (bLa and E.cTexte) or E.cGris)
	E.Barre(xT, y + U(29), c.rw - U(54), math.max(4, U(6)), bLa and fPart or 0, cC)
end

-- Mesure l'affichage (largeur, hauteur) et place les candidats
local function Disposer()
	local w, h
	local r = V.resultat
	if r then
		local w1, h1 = E.Largeur(r.titre, Police(r.gagne and 22 or 18))
		local w2, h2 = E.Largeur(r.sous, Police(15))
		r.h1 = h1
		r.yTexte = r.gagne and U(110) or 0
		w = math.max(w1 + (r.gagne and (U(14) + U(26)) * 2 or 0), w2)
		h = r.yTexte + h1 + h2
	else
		V.iTotal = 0
		for _, c in ipairs(V.cands) do V.iTotal = V.iTotal + c.votes end
		V.wZone, V.hZone = Placer(#V.cands)

		-- la consigne : comment voter, ou pour qui on a voté
		V.sTouche, V.sConsigne, V.cConsigne = nil, nil, E.cGris
		local cMoi = V.monVote and V.cands[V.monVote]
		if cMoi then
			V.sConsigne, V.cConsigne = "Tu as voté pour " .. cMoi.nom, E.cVert
		elseif V.fin > CurTime() then
			if vgui.CursorVisible() then
				V.sConsigne, V.cConsigne = "Clique sur un candidat pour voter", E.cTexte
			else
				local sBind = input.LookupBinding("gm_showspare1")
				V.sTouche = sBind and string.upper(sBind) or "F3"
				V.sConsigne = "pour sortir la souris, puis clique sur un candidat"
			end
		end
		local wConsigne = 0
		if V.sConsigne then
			wConsigne = (E.Largeur(V.sConsigne, Police(13)))
			if V.sTouche then wConsigne = wConsigne + E.LargeurTouche(V.sTouche, 12) + U(7) end
		end

		local wDernier = 0
		local t = V.dernier
		if t and CurTime() - t.t < 4 then
			wDernier = (E.Largeur(t.s1, Police(13))) + (E.Largeur(t.s2, Police(13)))
		end

		local wTitre = (E.Largeur(sTitre, Police(20))) + U(10) + (E.Largeur("0:00", Police(20)))
		w = math.max(wTitre, U(260), V.wZone, wConsigne, wDernier)
		h = U(46) + V.hZone + U(52)
	end
	V.w, V.h = w, h
	return w, h
end

-- Dessine le vote à partir du coin (ox, oy). mx, my : la souris dans le même repère (nil si elle
-- n'est pas sortie).
function VOTING.Dessiner(ox, oy, mx, my)
	if not (E and V and V.w) then return end
	local cx = ox + V.w / 2

	-- résultat : la photo du gagnant, puis l'annonce comme celle du giveaway
	local r = V.resultat
	if r then
		local yT = oy + r.yTexte
		if r.gagne then
			Photo(r.c, cx, oy + U(52), 84, E.cOr, 4)
			local w1 = E.Largeur(r.titre, Police(22))
			local iT, iL = math.max(3, U(3)), U(26)
			local fPouls = 0.5 + 0.5 * math.abs(math.sin(CurTime() * 2))
			for _, x in ipairs({ cx - w1 / 2 - U(14) - iL, cx + w1 / 2 + U(14) }) do
				surface.SetDrawColor(0, 0, 0, 150)
				surface.DrawRect(math.Round(x), math.Round(yT + r.h1 / 2 - iT / 2), iL, iT)
				surface.SetDrawColor(255, 213, 138, 255 * fPouls)
				surface.DrawRect(math.Round(x), math.Round(yT + r.h1 / 2 - iT / 2), iL, iT)
			end
			E.Texte(r.titre, Police(22), cx, yT, E.cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		else
			E.Texte(r.titre, Police(18), cx, yT, E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
		E.Texte(r.sous, Police(15), cx, yT + r.h1, r.gagne and E.cTexte or E.cGris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		return
	end

	-- titre, temps restant et barre fine
	local fReste = math.max(0, V.fin - CurTime())
	local iReste = math.ceil(fReste)
	local sTemps = string.format("%d:%02d", math.floor(iReste / 60), iReste % 60)
	local cTemps = fReste <= 10 and E.cRouge or E.cAmbre
	local w1 = E.Largeur(sTitre, Police(20))
	local w2 = E.Largeur(sTemps, Police(20))
	local x = math.Round(cx - (w1 + U(10) + w2) / 2)
	E.Texte(sTitre, Police(20), x, oy + U(12), E.cTexte)
	E.Texte(sTemps, Police(20), x + w1 + U(10), oy + U(12), cTemps)
	E.Barre(cx - U(130), oy + U(29), U(260), math.max(3, U(4)), fReste / math.max(1, V.duree), cTemps)

	-- les candidats
	local x0, y0 = math.Round(cx - V.wZone / 2), oy + U(46)
	V.survol = nil
	for k, c in ipairs(V.cands) do
		local xc, yc = x0 + c.rx, y0 + c.ry
		if mx and not V.monVote and fReste > 0 and Present(c)
			and mx >= xc and mx < xc + c.rw and my >= yc and my < yc + c.rh then
			V.survol = k
		end
		Ligne(c, xc, yc, V.survol == k or V.monVote == k, c.votes / math.max(1, V.iTotal))
	end

	-- consigne
	local yC = y0 + V.hZone + U(18)
	if V.sConsigne then
		local wt = V.sTouche and (E.LargeurTouche(V.sTouche, 12) + U(7)) or 0
		local wc = E.Largeur(V.sConsigne, Police(13))
		local xT = math.Round(cx - (wt + wc) / 2)
		if V.sTouche then E.Touche(xT, yC, V.sTouche, 12) end
		E.Texte(V.sConsigne, Police(13), xT + wt, yC, V.cConsigne)
	end

	-- dernier vote : « X a voté pour Y », qui s'efface au bout de 4 secondes
	local t = V.dernier
	if t then
		local fAge = CurTime() - t.t
		if fAge < 4 then
			local fAlpha = math.Clamp(4 - fAge, 0, 1) * math.Clamp(fAge / 0.2, 0, 1)
			local wa = E.Largeur(t.s1, Police(13))
			local wb = E.Largeur(t.s2, Police(13))
			local xT = math.Round(cx - (wa + wb) / 2)
			E.Texte(t.s1, Police(13), xT, yC + U(21), E.cGris, nil, nil, fAlpha)
			E.Texte(t.s2, Police(13), xT + wa, yC + U(21), t.c, nil, nil, fAlpha)
		end
	end
end

-- Un vote de plus pour le candidat k (sVotant : le nom de celui qui vote, pour la petite ligne)
local function Voter(k, sVotant)
	local c = V and V.cands[k]
	if not c then return end
	c.votes = c.votes + 1
	c.flash = CurTime()
	if VOTING.Settings.ShowVoteTickerUpdates and sVotant then
		V.dernier = { s1 = sVotant .. " a voté pour ", s2 = c.nom, c = c.c, t = CurTime() }
	end
end

-- Fin du vote : k = le candidat élu, nil s'il n'y en a pas
local function Finir(k)
	if not V then return end
	local c = k and V.cands[k]
	if c then
		local iTotal = 0
		for _, v in ipairs(V.cands) do iTotal = iTotal + v.votes end
		V.resultat = {
			gagne = true, c = c,
			titre = c.nom .. " remporte l'élection !",
			sous = "Nouveau maire de la ville  ·  " .. Votes(c.votes) .. " sur " .. iTotal,
		}
	else
		V.resultat = { gagne = false, titre = sTitre, sous = "Pas de maire élu cette fois" }
	end
	if VOTING.Settings.MenuSounds then surface.PlaySound(VOTING.Settings.VoteResultsSound) end
	timer.Create("VOTING_Fermeture", VOTING.Settings.CloseTimeAfterVoteEnds, 1, VOTING.CloseVoteScreen)
end

function VOTING.OpenVoteScreen( settings )
	if not IsValid(LocalPlayer()) then return end
	E = E or (Sunset and Sunset.Epure)
	if not E then return end
	VOTING.CloseVoteScreen()

	V = { cands = {}, duree = settings.time, fin = CurTime() + settings.time, essai = settings.essai }
	VOTING.Vote = V
	VOTING.MainWindowOpen = true
	VOTING.CanCloseTime = V.fin
	LocalPlayer().HasVoted = nil

	-- une fenêtre sans fond, juste de la taille de l'affichage, pour recevoir le clic
	local pnl = vgui.Create("Panel")
	VotingMainWindow = pnl
	pnl:SetMouseInputEnabled(true)
	pnl:SetKeyboardInputEnabled(false)
	pnl:SetZPos(100)
	pnl:SetSize(1, 1)

	for k = 1, #settings.Candidates do
		local t = settings.Candidates[k]
		local ply = t.player
		local bLa = IsValid(ply)
		local c = { ply = ply, faux = t.faux and true or nil, nom = t.faux or (bLa and Nom(ply)) or "Candidat parti", c = Couleur(k), votes = 0 }
		c.initiale = string.upper(bUtf8 and utf8.sub(c.nom, 1, 1) or string.sub(c.nom, 1, 1))
		local pPhoto = bLa and ply or t.photo
		if IsValid(pPhoto) then
			-- sa photo de profil Steam, peinte à la main dans la fenêtre (découpée en rond)
			local av = vgui.Create("AvatarImage", pnl)
			av:SetPaintedManually(true)
			av:SetMouseInputEnabled(false)
			av:SetKeyboardInputEnabled(false)
			av:SetPlayer(pPhoto, 184)
			c.av = av
		end
		V.cands[k] = c
	end

	pnl.Think = function(s)
		if not V then return end
		local w, h = Disposer()
		local m = U(8)
		s.iMarge = m
		s:SetSize(w + m * 2, h + m * 2)
		s:SetPos(math.Round((ScrW() - w) / 2) - m, E.Pile("hc", "vote_maire", 8, h) - m)
	end
	pnl.Paint = function(s)
		if not (V and s.iMarge) then return end
		local mx, my
		if vgui.CursorVisible() then
			mx, my = s:CursorPos()
		end
		VOTING.Dessiner(s.iMarge, s.iMarge, mx, my)
		s:SetCursor(V.survol and "hand" or "arrow")
	end
	pnl.OnMousePressed = function(s, code)
		if code ~= MOUSE_LEFT or not V or V.resultat or V.monVote then return end
		local k = V.survol
		local c = k and V.cands[k]
		if not c or not Present(c) then return end
		V.monVote = k
		surface.PlaySound("ui/buttonclickrelease.wav")
		if V.essai then
			Voter(k, Nom(LocalPlayer()))
			return
		end
		RunConsoleCommand("mayor_vote", tostring(k))
		LocalPlayer().HasVoted = true
		if VOTING.Settings.ForceMouseCursor then gui.EnableScreenClicker(false) end
	end

	if VOTING.Settings.ForceMouseCursor and not V.essai then gui.EnableScreenClicker(true) end
end

function VOTING.CloseVoteScreen()
	timer.Remove("VOTING_Fermeture")
	timer.Remove("VOTING_Essai")
	timer.Remove("VOTING_EssaiFin")
	if IsValid(VotingMainWindow) then VotingMainWindow:Remove() end
	VotingMainWindow = nil
	V = nil
	VOTING.Vote = nil
	VOTING.CanCloseTime = nil
	VOTING.MainWindowOpen = false
	if IsValid(LocalPlayer()) then LocalPlayer().HasVoted = nil end
end

--NewVote Network Message
net.Receive("Voting_NewVote", function(l,c)
	 --Doit correspondre a l'envoi serveur: un compteur puis les entites candidates.
	 --On reconstruit la meme structure { [i] = { player = ent } } avec les memes
	 --index 1..n pour que "mayor_vote <index>" reste coherent.
	 local count = net.ReadUInt(8)
	 local votedata = {}
	 for i = 1, count do
		votedata[i] = { player = net.ReadEntity() }
	 end
	 local votetime = VOTING.VoteTime
	 local settings = {}
	 settings.Candidates = votedata
	 settings.time = votetime
	 VOTING.OpenVoteScreen( settings )
	 if VOTING.Settings.MenuSounds then surface.PlaySound(VOTING.Settings.NewVoteSound) end
end)

--EndVote Network Message
net.Receive("Voting_EndVote", function(l,c)
	if not VOTING.MainWindowOpen or not V or V.essai then return end
	-- sans gagnant, le serveur n'écrit rien : la lecture rend alors le monde, pas un joueur
	local winningplayer = net.ReadEntity()

	local iGagnant
	if IsValid(winningplayer) and winningplayer:IsPlayer() then
		for k, v in ipairs(V.cands) do
			if v.ply == winningplayer then iGagnant = k end
		end
	end
	Finir(iGagnant)
end)

--Vote Cast Network Message
net.Receive("Voting_VoteCast", function(l,c)
	if not VOTING.MainWindowOpen or not V or V.essai then return end
	local candidate = net.ReadEntity()
	local player = net.ReadEntity()
	if not IsValid(candidate) then return end

	for k, v in ipairs(V.cands) do
		if v.ply == candidate then
			Voter(k, IsValid(player) and Nom(player) or nil)
		end
	end
end)

-- Aperçu du vote sans lancer d'élection (superadmin ; rien n'est envoyé au serveur) :
-- sunset_vote_test. Toi, les joueurs connectés, puis de faux candidats jusqu'à 4 (ils prennent ta
-- photo de profil, pour voir le rendu avec de vraies photos).
concommand.Add("sunset_vote_test", function()
	local moi = LocalPlayer()
	if not IsValid(moi) or not moi:IsSuperAdmin() then return end

	local t = { { player = moi } }
	for _, p in ipairs(player.GetAll()) do
		if p ~= moi and #t < 4 then t[#t + 1] = { player = p } end
	end
	local tFaux = { "Marie Lambert", "Jean Dupont", "Abdel Pomme" }
	for i = 1, 4 - #t do t[#t + 1] = { faux = tFaux[i], photo = moi } end

	VOTING.OpenVoteScreen({ Candidates = t, time = 25, essai = true })
	if not V then return end
	if VOTING.Settings.MenuSounds then surface.PlaySound(VOTING.Settings.NewVoteSound) end

	local tVotants = { "Paul Martin", "Léa Petit", "Tom Roux", "Nina Blanc", "Hugo Noël", "Sarah Morel" }
	timer.Create("VOTING_Essai", 1.8, 10, function()
		if not (V and V.essai) or V.resultat then return end
		Voter(math.random(#V.cands), tVotants[math.random(#tVotants)])
	end)
	timer.Create("VOTING_EssaiFin", 25, 1, function()
		if not (V and V.essai) then return end
		local iGagnant, iMax = nil, 0
		for k, c in ipairs(V.cands) do
			if c.votes > iMax then iGagnant, iMax = k, c.votes end
		end
		Finir(iGagnant)
	end)
end)

-- SUNSET 14/12/2026 : la fenêtre d'inscription (PNJ de la mairie) n'est plus le Derma_Query gris.
-- Même style que la fenêtre de mise à jour V2.05 : carte sombre, accent orange, photo de profil
-- Steam du joueur, puis les règles du vote tirées de sh_votingconfig.lua. Tout en Lua (pas de
-- DHTML) : même rendu en 32 et en 64 bits. Échap ou un clic à côté = Annuler.
-- Aperçu sans s'inscrire (superadmin) : sunset_vote_test_inscription.
if IsValid(VOTING.InscriptionPanel) then VOTING.InscriptionPanel:Remove() end
VOTING.InscriptionPanel = nil

local cI_Fond, cI_Fond2 = Color(14, 16, 20), Color(20, 23, 28)
local cI_Ligne, cI_Ligne2 = Color(30, 32, 36), Color(46, 48, 52)
local cI_Texte, cI_Doux, cI_Gris = Color(236, 238, 241), Color(185, 190, 198), Color(141, 147, 157)
local cI_Acc, cI_AccH = Color(255, 106, 43), Color(255, 125, 69)
local cI_Sombre = Color(20, 8, 10)

local function FermerInscription()
	local v = VOTING.InscriptionPanel
	VOTING.InscriptionPanel = nil
	if not IsValid(v) or v.bFermeture then return end
	v.bFermeture = true
	if SunsetUI and SunsetUI.PopMenu then SunsetUI.PopMenu(v) end
	v:SetMouseInputEnabled(false)
	v:SetKeyboardInputEnabled(false)
	v:AlphaTo(0, 0.12, 0, function() if IsValid(v) then v:Remove() end end)
end

local function Secondes(n)
	if n >= 60 and n % 60 == 0 then return (n / 60) .. " min" end
	return n .. " s"
end

-- Les trois cases sous la question : { titre, texte }
local function CasesInscription()
	local iCout = VOTING.CandidateCost or 0
	local tCout
	if iCout > 0 then
		local sCout = (DarkRP and DarkRP.formatMoney) and DarkRP.formatMoney(iCout) or (tostring(iCout) .. " $")
		tCout = { sCout, "à payer au moment de l'inscription" }
	else
		tCout = { "Gratuit", "aucun frais d'inscription" }
	end
	local iMin, iMax = VOTING.MinimumCandidates or 2, VOTING.MaximumCandidates or 4
	return {
		tCout,
		{ iMin .. " à " .. iMax .. " candidats", "le vote se lance dès le " .. iMin .. "e inscrit" },
		{ Secondes(VOTING.VoteTime or 30) .. " de vote", "il démarre " .. Secondes(VOTING.AboutToBeginTime or 60) .. " après l'annonce" },
	}
end

function VOTING.ConfirmCandidacy(bApercu)
	if IsValid(VOTING.InscriptionPanel) then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	bApercu = bApercu == true

	local SUI = SunsetUI
	if not (SUI and SUI.Font and SUI.Wrap and SUI.DrawLines) then
		-- la lib Sunset n'est pas là : l'ancienne fenêtre, pour ne jamais bloquer l'inscription
		Derma_Query("Souhaitez-vous participer aux prochaines élections " .. moi:Nick() .. " ?", "Élection du maire",
			"Oui", function() if not bApercu then moi:ConCommand("mayor_vote_enter") end end, "Annuler", function() end)
		return
	end

	-- maquette pensée pour du 1080p, comme la fenêtre de mise à jour
	local f = math.min(ScrH() / 1080, ScrW() / 1100)
	local function S(n) return math.Round(n * f) end
	local fRem = math.min(ScrH() / 52, ScrW() / 82)
	local function F(sPoids, iPx) return SUI.Font(sPoids, iPx * f / fRem) end

	local fKick, fNom, fSous = F("SemiBold", 12), F("Bold", 22), F("Medium", 13)
	local fQuestion, fIntro = F("Bold", 20), F("Medium", 14)
	local fCase, fCaseTxt, fBtn, fAide = F("SemiBold", 14), F("Medium", 12), F("SemiBold", 15), F("Medium", 12)

	local P = S(28)                       -- marge intérieure
	local W = S(540)
	local D = S(64)                       -- diamètre de la photo
	local yPhoto = S(62)
	local yQuestion = yPhoto + D + S(24)
	local hQuestion = draw.GetFontHeight(fQuestion)
	local yIntro = yQuestion + hQuestion + S(4)
	local tIntro = SUI.Wrap("Les joueurs votent pour leur candidat préféré : celui qui a le plus de voix devient maire de la ville.", fIntro, W - P * 2, 2)
	surface.SetFont(fIntro)
	local _, hIntro = surface.GetTextSize("Ag")
	local yCases = yIntro + #tIntro * math.Round(hIntro * 1.3) + S(16)
	-- les cases : titre, puis le texte sur deux lignes au plus
	local gCase = S(10)
	local wCase = math.floor((W - P * 2 - gCase * 2) / 3)
	local tCases = CasesInscription()
	for _, t in ipairs(tCases) do t.lignes = SUI.Wrap(t[2], fCaseTxt, wCase - S(30), 2) end
	local hCase = S(12) + draw.GetFontHeight(fCase) + S(3) + math.Round(draw.GetFontHeight(fCaseTxt) * 1.15) * 2 + S(10)
	local hBtn = S(44)
	local yBtn = yCases + hCase + S(24)
	local H = yBtn + hBtn + S(26)
	local R = math.max(S(18), 17)         -- arrondi > 16 px : lisse en jeu

	local sNom = SUI.Ellipsis and SUI.Ellipsis(moi:Nick(), fNom, W - P * 2 - D - S(18)) or moi:Nick()
	local sKick = SUI.Upper and SUI.Upper("Élection du maire") or "ÉLECTION DU MAIRE"

	-- fond : le monde flouté, un clic à côté de la carte = Annuler
	local v = vgui.Create("EditablePanel")
	VOTING.InscriptionPanel = v
	v:SetSize(ScrW(), ScrH())
	v:SetPos(0, 0)
	v:SetAlpha(0)
	v:AlphaTo(255, 0.15)
	v:MakePopup()
	v.fDebut = SysTime()
	v.Close = FermerInscription      -- Échap (SunsetUI.CloseTop)
	v.Paint = function(s, w, h) Derma_DrawBackgroundBlur(s, s.fDebut) end
	v.OnMousePressed = function(s, code) if code == MOUSE_LEFT then FermerInscription() end end
	if SUI.PushMenu then SUI.PushMenu(v) end

	local carte = vgui.Create("DPanel", v)
	carte:SetSize(W, H)
	carte:SetPos(math.Round((ScrW() - W) / 2), math.Round((ScrH() - H) / 2))
	carte.OnMousePressed = function() end -- un clic sur la carte ne ferme rien

	local function Peindre(s, w, h)
		draw.RoundedBox(R, 0, 0, w, h, cI_Ligne2)
		draw.RoundedBox(R, 1, 1, w - 2, h - 2, cI_Fond)

		-- petit titre orange
		draw.RoundedBox(S(4), P, S(30), S(8), S(8), cI_Acc)
		draw.SimpleText(sKick, fKick, P + S(18), S(34), cI_Acc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		-- la photo (anneau orange, l'image est le panneau enfant) et le nom
		local cx, cy = P + D / 2, yPhoto + D / 2
		SUI.Disc(cx, cy, D / 2 + S(4), cI_Acc)
		SUI.Disc(cx, cy, D / 2 + S(2), cI_Fond)
		local xN = P + D + S(18)
		local hN = draw.GetFontHeight(fNom)
		local yN = math.Round(cy - (hN + draw.GetFontHeight(fSous)) / 2)
		draw.SimpleText(sNom, fNom, xN, yN, cI_Texte)
		draw.SimpleText("Ton nom sur le bulletin de vote", fSous, xN, yN + hN, cI_Gris)

		-- la question
		draw.SimpleText("Te présenter aux prochaines élections ?", fQuestion, P, yQuestion, cI_Texte)
		SUI.DrawLines(tIntro, fIntro, P, yIntro, cI_Doux, nil, 1.3)

		-- les règles, en trois cases
		local hT = draw.GetFontHeight(fCase)
		for i, t in ipairs(tCases) do
			local x = P + (i - 1) * (wCase + gCase)
			draw.RoundedBox(S(6), x, yCases, wCase, hCase, cI_Ligne)
			draw.RoundedBox(S(6), x + 1, yCases + 1, wCase - 2, hCase - 2, cI_Fond2)
			draw.RoundedBox(S(2), x + S(10), yCases + S(12), S(3), hCase - S(24), cI_Acc)
			draw.SimpleText(t[1], fCase, x + S(21), yCases + S(10), cI_Texte)
			SUI.DrawLines(t.lignes, fCaseTxt, x + S(21), yCases + S(10) + hT + S(3), cI_Gris, nil, 1.15)
		end

		-- aide en bas à droite
		draw.SimpleText("Échap : annuler", fAide, w - P, yBtn + hBtn / 2, cI_Gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	-- une erreur de dessin ferme la fenêtre au lieu de bloquer l'écran du joueur
	carte.Paint = function(s, w, h)
		local bOk, sErr = pcall(Peindre, s, w, h)
		if not bOk then
			ErrorNoHalt("[Vote du maire] " .. tostring(sErr) .. "\n")
			FermerInscription()
		end
	end

	local av = vgui.Create("Sunset:CercleAvatar", carte)
	av:SetPos(P, yPhoto)
	av:SetSize(D, D)
	av:SetMouseInputEnabled(false)
	av:SetPlayer(moi, 184)

	local function Bouton(sTexte, bPlein, x, w, fnClic)
		local b = vgui.Create("DButton", carte)
		b:SetText("")
		b:SetPos(x, yBtn)
		b:SetSize(w, hBtn)
		b.Paint = function(s, bw, bh)
			local bSurvol = s:IsHovered()
			if bPlein then
				draw.RoundedBox(S(8), 0, 0, bw, bh, bSurvol and cI_AccH or cI_Acc)
				draw.SimpleText(sTexte, fBtn, bw / 2, bh / 2, cI_Sombre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.RoundedBox(S(8), 0, 0, bw, bh, bSurvol and cI_Ligne2 or cI_Ligne)
				draw.RoundedBox(S(8), 1, 1, bw - 2, bh - 2, bSurvol and cI_Fond2 or cI_Fond)
				draw.SimpleText(sTexte, fBtn, bw / 2, bh / 2, cI_Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			return true
		end
		b.DoClick = function()
			surface.PlaySound("ui/buttonclickrelease.wav")
			fnClic()
		end
		return b
	end
	local wOui = S(170)
	Bouton("Me présenter", true, P, wOui, function()
		FermerInscription()
		if bApercu then
			chat.AddText(cI_Acc, "[Aperçu] ", cI_Texte, "Rien n'est envoyé : c'est juste un aperçu.")
			return
		end
		moi:ConCommand("mayor_vote_enter")
	end)
	Bouton("Annuler", false, P + wOui + S(10), S(110), FermerInscription)
end
usermessage.Hook("VOTING_Confirm", function() VOTING.ConfirmCandidacy() end)

-- Aperçu de la fenêtre d'inscription sans s'inscrire (superadmin) : sunset_vote_test_inscription
concommand.Add("sunset_vote_test_inscription", function()
	local moi = LocalPlayer()
	if not IsValid(moi) or not moi:IsSuperAdmin() then return end
	VOTING.ConfirmCandidacy(true)
end)

function VOTING.SetupClientTeam()
	timer.Simple(2, function()
	//Find mayor team
	local TEAM
	for k,v in pairs(RPExtraTeams) do
		if string.lower(v.name) == string.lower(VOTING.MayorTeamName) then
			TEAM = v
		end
	end
	if not TEAM then return end
	TEAM.vote = false
	end)
end
hook.Add("InitPostEntity","VOTING_SetupClientTeam",VOTING.SetupClientTeam)

local function MayorVotingChatNotice(msg)
	local text = msg:ReadString() or "No message."
	chat.AddText(VOTING.Theme.NoticePrefixColor, VOTING.Settings.NoticePrefix .. " ", VOTING.Theme.NoticeTextColor, text )
end
usermessage.Hook("Voting_ChatNotice", MayorVotingChatNotice)

