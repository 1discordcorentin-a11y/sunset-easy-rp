-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/tfa_sunset_accessoires.lua
-- SUNSET CUSTOM 25/09/2026 : accessoires payants (viseurs, silencieux, poignees...).
-- Regles (demande du user) : 500 $ par accessoire pose, rien n'est sauvegarde :
-- a la mort, l'arme du respawn est neuve et il faut repayer.
--
--  * Le paiement se fait UNIQUEMENT ici, cote serveur, appele par la reception
--    du message TFA_Attachment_Set (tfa_attachments.lua, marque SUNSET CUSTOM) :
--    c'est le seul chemin par lequel un joueur pose un accessoire.
--  * Un accessoire paye reste acquis sur CETTE arme : le retirer puis le
--    remettre ne recoute rien, jusqu'a ce que l'arme disparaisse (mort,
--    changement de metier, rangement dans l'inventaire...).
--  * Les accessoires deja montes quand le joueur recoit l'arme sont offerts.
--  * La remise automatique des accessoires sauvegardes par TFA (sqlite du
--    client) est coupee (common/attachments.lua) : chaque arme recue les aurait
--    redemandes, donc fait payer, sans que le joueur ait rien clique.
--  * /drop DarkRP : l'arme au sol garde ses accessoires, celui qui la ramasse
--    les recupere ; pas si elle tombe a la mort du joueur.
--
-- Rachat automatique (case a cocher du menu, par arme) : le joueur choisit de
-- racheter a chaque respawn la configuration de cette arme. Le client ne fait
-- que transmettre son choix (garde dans data/tfa_sunset/rachat.json) ; le
-- serveur retient la config a chaque pose, puis au respawn pose et debite
-- lui-meme, tout ou rien (pas assez d'argent = rien n'est rachete).

TFA.Sunset = TFA.Sunset or {}
local S = TFA.Sunset

S.AccPrix = 500
-- accessoires offerts (id TFA => true), ex. ["ins2_si_rmr"] = true
S.AccGratuits = {}
S.AccNet = "TFASunset_Accessoires"
S.RachatNet = "TFASunset_Rachat"

-- limites des messages du rachat (un message net ne depasse pas 64 Ko)
local MAX_CLASSES, MAX_PLACES, MAX_LONG = 48, 24, 64

-- accessoire par defaut d'un emplacement (remis par TFA quand on vide la place)
local function EstDefaut(wep, attn)
	for cat, slot in pairs(wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and slot.default == attn then return true end
	end

	return false
end

-- prix a payer pour poser attn sur wep (0 = gratuit)
function S.AccCout(wep, attn)
	if not IsValid(wep) or not isstring(attn) or attn == "" then return 0 end
	if S.AccGratuits[attn] then return 0 end
	if wep.SunsetAccPayes and wep.SunsetAccPayes[attn] then return 0 end
	if wep.IsAttached and wep:IsAttached(attn) then return 0 end
	if EstDefaut(wep, attn) then return 0 end

	return S.AccPrix
end

-- configuration complete de l'arme : { ["1"] = "acog", ["2"] = "" (vide) }
function S.AccLoadout(wep)
	local atts = {}

	for cat, slot in pairs(IsValid(wep) and wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) and #slot.atts > 0 then
			atts[tostring(cat)] = slot.sel and slot.atts[slot.sel] or ""
		end
	end

	return atts
end

-- prix du rachat de cette configuration sur une arme neuve de la meme classe
-- (les accessoires montes d'origine sont offerts)
function S.AccPrixLoadout(wep, atts)
	if not IsValid(wep) then return 0 end

	local origine = wep.SunsetAccOrigine
	local total = 0

	for _, attn in pairs(atts or {}) do
		if isstring(attn) and attn ~= "" and not S.AccGratuits[attn] and not EstDefaut(wep, attn) then
			local offert

			if origine then
				offert = origine[attn]
			else
				-- rien de change sur l'arme : tout ce qui est monte est d'origine
				offert = wep.IsAttached and wep:IsAttached(attn)
			end

			if not offert then
				total = total + S.AccPrix
			end
		end
	end

	return total
end

function S.Dollars(v)
	return string.Replace(string.Comma(math.floor(v)), ",", " ") .. " $"
end

local function Nom(attn)
	local att = TFA.Attachments and TFA.Attachments.Atts[attn]

	return att and (att.Name or att.ShortName) or attn
end

S.AccNom = Nom

local function NomArme(wep)
	return wep.PrintName or wep:GetClass()
end

-- liste « cle -> valeur » d'une configuration
local function EcrireAtts(atts)
	local cats = table.GetKeys(atts or {})
	local n = math.min(#cats, MAX_PLACES)
	net.WriteUInt(n, 8)

	for i = 1, n do
		net.WriteString(tostring(cats[i]))
		net.WriteString(tostring(atts[cats[i]]))
	end
end

-- nil si le message est hors limites
local function LireAtts()
	local n = net.ReadUInt(8)
	if n > MAX_PLACES then return end

	local atts = {}

	for i = 1, n do
		local cat, attn = net.ReadString(), net.ReadString()
		if #cat > 4 or #attn > MAX_LONG then return end

		atts[cat] = attn
	end

	return atts
end

if SERVER then
	util.AddNetworkString(S.AccNet)
	util.AddNetworkString(S.RachatNet)

	local function log(msg)
		MsgC(Color(255, 157, 43), "[Accessoires] ", color_white, tostring(msg) .. "\n")
	end

	-- accessoires acquis sur cette arme ; au premier appel, ce qui est deja
	-- monte (d'origine ou recupere avec l'arme) est compte comme acquis
	local function Payes(wep)
		local p = wep.SunsetAccPayes
		if p then return p end

		p = {}

		for attn, cat in pairs(wep.AttachmentCache or {}) do
			if cat then p[attn] = true end
		end

		wep.SunsetAccPayes = p
		wep.SunsetAccOrigine = table.Copy(p)
		return p
	end

	S.AccPayes = Payes

	local function EcrireSet(set)
		local list = table.GetKeys(set or {})
		local n = math.min(#list, 255)
		net.WriteUInt(n, 8)

		for i = 1, n do
			net.WriteString(list[i])
		end
	end

	-- acquis + montes d'origine + message a afficher (vide = aucun)
	local function Envoyer(ply, wep, texte, ok)
		net.Start(S.AccNet)
		net.WriteEntity(wep)
		EcrireSet(wep.SunsetAccPayes)
		EcrireSet(wep.SunsetAccOrigine)
		net.WriteString(texte or "")
		net.WriteBool(ok == true)
		net.Send(ply)
	end

	-- limite de debit : un prereglage envoie plusieurs demandes d'un coup,
	-- au-dela de 40 par seconde c'est du spam
	local function Spam(ply)
		local now = SysTime()

		if not ply.SunsetAccFen or now - ply.SunsetAccFen > 1 then
			ply.SunsetAccFen, ply.SunsetAccNb = now, 0
		end

		ply.SunsetAccNb = ply.SunsetAccNb + 1
		return ply.SunsetAccNb > 40
	end

	--[[------------------------------------------------------------------
		Rachat automatique : ply.SunsetRachat[classe] = configuration
	--------------------------------------------------------------------]]
	local function Conf(ply)
		ply.SunsetRachat = ply.SunsetRachat or {}
		return ply.SunsetRachat
	end

	local function EnvoyerConf(ply, classe)
		local atts = Conf(ply)[classe]

		net.Start(S.RachatNet)
		net.WriteString(classe)
		net.WriteBool(atts ~= nil)
		EcrireAtts(atts)
		net.Send(ply)
	end

	-- config retenue = celle de l'arme apres chaque changement du joueur
	local function MajConf(ply, wep)
		local classe = wep:GetClass()
		local conf = ply.SunsetRachat

		if conf and conf[classe] then
			conf[classe] = S.AccLoadout(wep)
			EnvoyerConf(ply, classe)
		end
	end

	local function Racheter(ply, wep, essai)
		if not IsValid(ply) or not IsValid(wep) or not wep.IsTFAWeapon or wep:GetOwner() ~= ply then return end

		local atts = ply.SunsetRachat and ply.SunsetRachat[wep:GetClass()]
		if not atts then return end

		-- arme deja touchee : deja rachetee, accessoires changes a la main,
		-- ou recuperee avec ses accessoires par /drop
		if wep.SunsetRachatFait or wep.SunsetAccPayes then return end

		-- accessoires de TFA pas encore prets : on reessaie un peu plus tard
		if not wep.HasInitAttachments then
			if essai < 10 then
				timer.Simple(0.5, function() Racheter(ply, wep, essai + 1) end)
			end

			return
		end

		wep.SunsetRachatFait = true

		local payes = Payes(wep)
		local retirer, poser, total = {}, {}, 0

		for cat, slot in pairs(wep.Attachments or {}) do
			if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) then
				local voulu = atts[tostring(cat)]
				local actuel = slot.sel and slot.atts[slot.sel] or ""

				if isstring(voulu) and voulu ~= actuel then
					if voulu == "" then
						retirer[#retirer + 1] = cat
					elseif table.KeyFromValue(slot.atts, voulu) then
						poser[#poser + 1] = { cat, voulu }
						total = total + S.AccCout(wep, voulu)
					end
				end
			end
		end

		if #retirer == 0 and #poser == 0 then
			Envoyer(ply, wep)
			return
		end

		-- tout ou rien
		if total > 0 and (not ply.canAfford or not ply.addMoney or not ply:canAfford(total)) then
			Envoyer(ply, wep, "Rachat automatique annulé : il te faut " .. S.Dollars(total) .. " (" .. NomArme(wep) .. ")", false)
			return
		end

		-- d'abord retirer, puis poser (dependances / exclusions)
		for _, cat in ipairs(retirer) do
			wep:SetTFAAttachment(cat, "", true)
		end

		local paye = 0

		for _, p in ipairs(poser) do
			local cout = S.AccCout(wep, p[2])

			if wep:SetTFAAttachment(p[1], p[2], true) == true and wep:IsAttached(p[2]) then
				payes[p[2]] = true
				paye = paye + cout
			end
		end

		if paye > 0 then
			ply:addMoney(-paye)
			log(ply:Nick() .. " (" .. ply:SteamID64() .. ") : rachat automatique sur " .. wep:GetClass() .. " -" .. paye .. " $")
			Envoyer(ply, wep, "Accessoires rachetés (" .. NomArme(wep) .. ") : -" .. S.Dollars(paye), true)
		else
			Envoyer(ply, wep)
		end
	end

	S.AccRacheter = Racheter

	-- armes recues dans les 10 s suivant l'apparition = equipement du respawn
	hook.Add("PlayerSpawn", "TFASunset_Rachat", function(ply)
		ply.SunsetRachatJusqua = CurTime() + 10
	end)

	hook.Add("WeaponEquip", "TFASunset_Rachat", function(wep, ply)
		if not IsValid(ply) or not ply:IsPlayer() or not IsValid(wep) or not wep.IsTFAWeapon then return end
		if (ply.SunsetRachatJusqua or 0) < CurTime() then return end
		if not (ply.SunsetRachat and ply.SunsetRachat[wep:GetClass()]) then return end

		-- le proprietaire n'est connu qu'a l'image suivante, et TFA pose les
		-- accessoires d'origine juste apres (timer 0)
		timer.Simple(1, function() Racheter(ply, wep, 0) end)
	end)

	net.Receive(S.RachatNet, function(len, ply)
		if not IsValid(ply) or Spam(ply) then return end

		local typ = net.ReadUInt(2)
		local conf = Conf(ply)

		if typ == 0 then
			-- configs gardees par le client, envoyees une fois a son arrivee
			if ply.SunsetRachatInit then return end
			ply.SunsetRachatInit = true

			local nb = net.ReadUInt(8)
			if nb > MAX_CLASSES then return end

			local recu = {}

			for i = 1, nb do
				local classe = net.ReadString()
				local atts = LireAtts()
				if not atts or #classe > MAX_LONG then return end

				recu[classe] = atts
			end

			for classe, atts in pairs(recu) do
				conf[classe] = atts
			end

			-- premiere apparition : les armes ont ete donnees avant l'arrivee
			-- de la config, on les rachete maintenant
			if ply:Alive() then
				for _, wep in ipairs(ply:GetWeapons()) do
					Racheter(ply, wep, 0)
				end
			end

			return
		end

		local classe = net.ReadString()
		if #classe > MAX_LONG then return end

		if typ == 1 then
			-- activer : on retient la config actuelle de l'arme en main
			local wep = ply:GetWeapon(classe)
			if not IsValid(wep) or not wep.IsTFAWeapon then return end
			if not conf[classe] and table.Count(conf) >= MAX_CLASSES then return end

			conf[classe] = S.AccLoadout(wep)
		else
			conf[classe] = nil
		end

		EnvoyerConf(ply, classe)
	end)

	-- appele par la reception de TFA_Attachment_Set ; renvoie true si la
	-- demande est acceptee (sinon TFA remet l'ancien accessoire chez le client)
	function S.AccDemande(ply, wep, cat, ind)
		if not IsValid(ply) or not IsValid(wep) or wep:GetOwner() ~= ply then return false end
		if not isstring(ind) or Spam(ply) then return false end

		local slot = wep.Attachments and wep.Attachments[cat]
		if not istable(slot) or not istable(slot.atts) then return false end

		local payes = Payes(wep)

		-- retrait : gratuit
		if ind == "" then
			local ok = wep:SetTFAAttachment(cat, ind, ply) == true
			if ok then MajConf(ply, wep) end
			Envoyer(ply, wep)
			return ok
		end

		if not table.KeyFromValue(slot.atts, ind) then return false end

		local cout = S.AccCout(wep, ind)

		if cout > 0 then
			-- pas de DarkRP (argent introuvable) : on refuse plutot que d'offrir
			if not ply.canAfford or not ply.addMoney then return false end

			if not ply:canAfford(cout) then
				Envoyer(ply, wep, "Il te faut " .. S.Dollars(cout) .. " pour installer : " .. Nom(ind), false)
				return false
			end
		end

		local ok = wep:SetTFAAttachment(cat, ind, ply) == true

		-- SetTFAAttachment peut repondre true sans avoir pose (erreur dans
		-- l'accessoire) : on ne debite que si la piece est vraiment montee
		if ok and wep:IsAttached(ind) then
			payes[ind] = true
			MajConf(ply, wep)

			if cout > 0 then
				ply:addMoney(-cout)
				log(ply:Nick() .. " (" .. ply:SteamID64() .. ") : " .. ind .. " sur " .. wep:GetClass() .. " -" .. cout .. " $")
				Envoyer(ply, wep, Nom(ind) .. " installé · -" .. S.Dollars(cout), true)
				return true
			end
		end

		Envoyer(ply, wep)
		return ok
	end

	-- /drop : l'arme au sol (spawned_weapon) garde les accessoires de l'arme
	local function Mort(ply)
		return IsValid(ply) and (not ply:Alive() or ply:Health() <= 0)
	end

	hook.Add("onDarkRPWeaponDropped", "TFASunset_Accessoires", function(ply, ent, wep)
		if not IsValid(ent) or not IsValid(wep) or not wep.IsTFAWeapon then return end
		if Mort(ply) then return end

		local sel = {}

		for cat, slot in pairs(wep.Attachments or {}) do
			if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) and slot.sel and slot.atts[slot.sel] then
				sel[cat] = slot.atts[slot.sel]
			end
		end

		ent.SunsetAcc = { classe = wep:GetClass(), sel = sel, payes = table.Copy(wep.SunsetAccPayes or {}) }
	end)

	-- avant le Give : le joueur avait-il deja cette arme ? (alors il ne recoit
	-- que les munitions, on ne touche pas a ses accessoires)
	hook.Add("PlayerPickupDarkRPWeapon", "TFASunset_Accessoires", function(ply, ent, wep)
		if IsValid(ent) and ent.SunsetAcc then
			ent.SunsetAccDejaEue = IsValid(ply) and ply:HasWeapon(ent.SunsetAcc.classe)
		end
	end)

	local function Remonter(ply, wep, data, essai)
		if not IsValid(wep) or wep:GetOwner() ~= ply then return end

		-- accessoires de TFA pas encore prets : on reessaie un peu plus tard
		if not wep.HasInitAttachments then
			if essai < 10 then
				timer.Simple(0.3, function() Remonter(ply, wep, data, essai + 1) end)
			end

			return
		end

		local payes = Payes(wep)

		for attn in pairs(data.payes) do
			payes[attn] = true
		end

		for cat, attn in pairs(data.sel) do
			local slot = wep.Attachments and wep.Attachments[cat]

			if istable(slot) and istable(slot.atts) and table.KeyFromValue(slot.atts, attn) then
				wep:SetTFAAttachment(cat, attn, true, true)
				payes[attn] = true
			end
		end

		Envoyer(ply, wep)
	end

	hook.Add("playerPickedUpWeapon", "TFASunset_Accessoires", function(ply, ent, wep)
		local data = IsValid(ent) and ent.SunsetAcc
		if not data then return end

		local deja = ent.SunsetAccDejaEue
		-- une seule fois (un lot de plusieurs armes ne duplique rien)
		ent.SunsetAcc, ent.SunsetAccDejaEue = nil, nil

		if deja or not IsValid(wep) or not wep.IsTFAWeapon or wep:GetClass() ~= data.classe then return end

		-- apres la pose des accessoires d'origine par TFA (timer 0)
		timer.Simple(0.3, function() Remonter(ply, wep, data, 0) end)
	end)
else
	-- dernier message recu, affiche par le menu (cl_tfa_sunset_custom.lua)
	S.AccMsg = nil

	local function LireSet()
		local set = {}

		for i = 1, net.ReadUInt(8) do
			set[net.ReadString()] = true
		end

		return set
	end

	net.Receive(S.AccNet, function()
		local wep = net.ReadEntity()
		local payes = LireSet()
		local origine = LireSet()
		local texte = net.ReadString()
		local ok = net.ReadBool()

		if IsValid(wep) then
			wep.SunsetAccPayes = payes
			wep.SunsetAccOrigine = origine
		end

		if texte == "" then return end

		-- menu ouvert : message dans le menu (il passe au-dessus du HUD)
		if IsValid(S.Panel) then
			S.AccMsg = { texte = texte, ok = ok, t = RealTime() }
		else
			notification.AddLegacy(texte, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 5)
			surface.PlaySound(ok and "buttons/lightswitch2.wav" or "buttons/button10.wav")
		end
	end)

	--[[------------------------------------------------------------------
		Rachat automatique : S.RachatConf[classe] = configuration a racheter,
		gardee d'une session a l'autre dans data/tfa_sunset/rachat.json
	--------------------------------------------------------------------]]
	local FICHIER = "tfa_sunset/rachat.json"
	S.RachatConf = {}

	do
		local raw = file.Read(FICHIER, "DATA")
		local t = raw and util.JSONToTable(raw)

		if istable(t) then
			for classe, atts in pairs(t) do
				if isstring(classe) and istable(atts) then
					local propre = {}

					-- JSONToTable change les cles "1" en nombres
					for cat, attn in pairs(atts) do
						propre[tostring(cat)] = tostring(attn)
					end

					S.RachatConf[classe] = propre
				end
			end
		end
	end

	local function Sauver()
		file.CreateDir("tfa_sunset")
		file.Write(FICHIER, util.TableToJSON(S.RachatConf))
	end

	function S.RachatActif(wep)
		return IsValid(wep) and S.RachatConf[wep:GetClass()] ~= nil
	end

	-- prix affiche a cote de la case : config retenue si active, sinon config actuelle
	function S.RachatPrix(wep)
		local atts = S.RachatActif(wep) and S.RachatConf[wep:GetClass()] or S.AccLoadout(wep)

		return S.AccPrixLoadout(wep, atts)
	end

	function S.RachatBasculer(wep)
		if not IsValid(wep) then return end

		local classe = wep:GetClass()
		local actif = S.RachatConf[classe] == nil

		-- en attendant la reponse du serveur, qui fait foi
		S.RachatConf[classe] = actif and S.AccLoadout(wep) or nil
		Sauver()

		net.Start(S.RachatNet)
		net.WriteUInt(actif and 1 or 2, 2)
		net.WriteString(classe)
		net.SendToServer()

		return actif
	end

	net.Receive(S.RachatNet, function()
		local classe = net.ReadString()
		local actif = net.ReadBool()
		local atts = LireAtts()

		S.RachatConf[classe] = (actif and atts) or nil
		Sauver()
	end)

	-- a l'arrivee : le serveur ne connait pas encore nos choix
	local function EnvoyerInit()
		local classes = table.GetKeys(S.RachatConf)
		table.sort(classes)

		-- on s'arrete avant la taille maximale d'un message
		local garder, taille = {}, 0

		for _, classe in ipairs(classes) do
			local sz = #classe + 3

			for cat, attn in pairs(S.RachatConf[classe]) do
				sz = sz + #cat + #attn + 2
			end

			if #garder >= MAX_CLASSES or taille + sz > 50000 then break end

			garder[#garder + 1] = classe
			taille = taille + sz
		end

		if #garder == 0 then return end

		net.Start(S.RachatNet)
		net.WriteUInt(0, 2)
		net.WriteUInt(#garder, 8)

		for _, classe in ipairs(garder) do
			net.WriteString(classe)
			EcrireAtts(S.RachatConf[classe])
		end

		net.SendToServer()
	end

	hook.Add("InitPostEntity", "TFASunset_Rachat", function()
		timer.Simple(3, EnvoyerInit)
	end)
end

