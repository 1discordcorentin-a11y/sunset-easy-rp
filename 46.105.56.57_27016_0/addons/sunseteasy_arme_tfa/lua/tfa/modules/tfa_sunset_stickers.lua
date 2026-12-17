-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/tfa_sunset_stickers.lua
-- SUNSET CUSTOM 24/09/2026 : stickers poses sur les armes, facon CS2.
-- Achat dans l'onglet STICKERS du menu de personnalisation (200 000 $ ou
-- 200 Suncoins l'exemplaire). Un exemplaire se consomme a la pose ; gratter
-- un sticker le detruit. Tout est lie au compte Steam (pas a l'arme : une
-- arme ramassee n'a pas les stickers de son ancien proprietaire).
-- Ce fichier (partage) : catalogue, validation, reseau cote client.
-- Serveur (achats, base MySQL, webhook) : sv_tfa_sunset_stickers.lua
-- Rendu : cl_tfa_sunset_custom.lua et weapons/tfa_gun_base/client/sunset_custom.lua

TFA.Sunset = TFA.Sunset or {}
local S = TFA.Sunset

S.StickerMax = 4
S.StickerPrix = { argent = 200000, suncoins = 200 }
-- delai pendant lequel un sticker pose peut etre retire gratuitement (exemplaire rendu)
S.StickerGrace = 60

-- textures VTF DXT5 livrees avec l'addon (materials/sunset_stickers2/<id>.vtf),
-- deja retournees verticalement (le moteur projette les decals a l'envers)
S.StickerDossier = "sunset_stickers2/"

S.StickerList = {
	{ id = "boss_couronne", nom = "Boss couronné" },
	{ id = "bombe_amie", nom = "Bombe amie" },
	{ id = "bombe_a_bord", nom = "Bomb on board" },
	{ id = "scotch_croix", nom = "Scotch en croix" },
	{ id = "pilote_arcenciel", nom = "Pilote arc-en-ciel" },
	{ id = "grenouille_couteau", nom = "Grenouille au couteau" },
	{ id = "pansement_toxique", nom = "Pansement toxique" },
	{ id = "brique_jus", nom = "Brique de jus" },
	{ id = "roi_coeur", nom = "Roi de cœur" },
	{ id = "geyser", nom = "Geyser" },
	{ id = "dont_worry_pro", nom = "Don't Worry I'm Pro" },
	{ id = "balle_perforante", nom = "Balle perforante" },
	{ id = "casque_fou", nom = "Casque fou" },
	{ id = "ailes_ange", nom = "Ailes d'ange" },
	{ id = "tireuse_rose", nom = "Tireuse rose" },
	{ id = "yeux_chat", nom = "Yeux de chat" },
	{ id = "bash", nom = "BASH" },
	{ id = "fou_rire", nom = "Fou rire" },
	{ id = "cutie", nom = "Hello I'm Cutie" },
	{ id = "explosion", nom = "Explosion" },
	{ id = "leopard_couteau", nom = "Léopard au couteau" },
	{ id = "oeil_globuleux", nom = "Œil globuleux" },
	{ id = "tentacule", nom = "Tentacule" },
	{ id = "flamme", nom = "Flamme" },
	{ id = "crane_bequilles", nom = "Crâne et béquilles" },
	{ id = "bonne_humeur", nom = "Bonne humeur" },
	{ id = "pansement_sanglant", nom = "Pansement sanglant" },
	{ id = "recyclage", nom = "Recyclage" },
	{ id = "langue_tiree", nom = "Langue tirée" },
	{ id = "im_lit", nom = "I'm Lit" },
	{ id = "dents_requin", nom = "Dents de requin" },
	{ id = "welcome_clutch", nom = "Welcome to the Clutch" },
	{ id = "compteur", nom = "Compteur de vitesse" },
	{ id = "pinup_ak", nom = "Pin-up à l'AK" },
	{ id = "triangle_impossible", nom = "Triangle impossible" },
	{ id = "vague", nom = "Vague" },
	{ id = "regard_determine", nom = "Regard déterminé" },
	{ id = "lanceur_poulet", nom = "Lanceur de poulet" },
	{ id = "fusee", nom = "Fusée" },
	{ id = "detonateur", nom = "Détonateur" },
	{ id = "os_brise", nom = "Os brisé" },
	{ id = "sniper_head", nom = "Sniper Head" },
	{ id = "jackass", nom = "Jackass" },
	{ id = "sourire_or", nom = "Sourire en or" },
	{ id = "cone_chantier", nom = "Cône de chantier" },
	{ id = "rush_b", nom = "Rush B" },
	{ id = "if_found", nom = "If Found Please Return To" },
	{ id = "corne_brume", nom = "Corne de brume" },
	{ id = "bouton_rouge", nom = "Bouton rouge" },
	{ id = "diamant", nom = "Diamant" },
	{ id = "salty", nom = "Salty" },
	{ id = "pros_dont_fake", nom = "Pros Don't Fake" },
	{ id = "pinup_ange", nom = "Pin-up ange" },
	{ id = "arc_en_ciel", nom = "Arc-en-ciel" },
	{ id = "flammes", nom = "Flammes" },
	{ id = "moustache", nom = "Moustache" },
	{ id = "sourire_monstre", nom = "Sourire monstre" },
	{ id = "citron_ez", nom = "Citron EZ" },
	{ id = "noeud_rose", nom = "Nœud rose" },
	{ id = "this_is_fine", nom = "This Is Fine" },
	{ id = "visage_timide", nom = "Visage timide" },
	{ id = "griffures", nom = "Griffures" },
	{ id = "such_bomb", nom = "Such Bomb" },
	{ id = "serpent", nom = "Serpent" },
	{ id = "balle_rapide", nom = "Balle rapide" },
	{ id = "roue_turbo", nom = "Roue turbo" },
	{ id = "cornichon", nom = "Cornichon" },
	{ id = "terro_pixel", nom = "Terro pixel" },
	{ id = "langue_holo", nom = "Langue holo" },
	{ id = "neon_mvp", nom = "Néon MVP" },
	{ id = "please_be_patient", nom = "Please Be Patient" },
	{ id = "crane_holo", nom = "Crâne holo" },
	{ id = "drug_war_veteran", nom = "Drug War Veteran" },
	{ id = "ho_ho_ho", nom = "Ho Ho Ho" },
	{ id = "poulet", nom = "Poulet" },
	{ id = "banane_armee", nom = "Banane armée" },
	{ id = "gant_rose", nom = "Gant rose" },
	{ id = "empreinte_holo", nom = "Empreinte holo" },
	{ id = "kawaii_killer", nom = "Kawaii Killer" },
	{ id = "eclair", nom = "Éclair" },
}

S.StickerById = {}
for _, st in ipairs(S.StickerList) do
	st.decal = S.StickerDossier .. st.id
	S.StickerById[st.id] = st
end

S.NET = {
	Inv = "TFASunset_StickersInv",        -- serveur -> joueur : son inventaire
	Poses = "TFASunset_Stickers",         -- serveur -> clients : stickers poses (joueur, arme)
	Demande = "TFASunset_StickersDemande", -- client -> serveur : stickers d'un joueur pour une arme
	Action = "TFASunset_StickersAction",  -- client -> serveur : achat / pose / grattage
	Msg = "TFASunset_StickersMsg"         -- serveur -> joueur : resultat d'une action
}

-- toujours vrai pour un joueur valide : l'onglet est ouvert a tous
function S.StickersAllowed(ply)
	return IsValid(ply)
end

local function Num(v, a, b, d)
	v = tonumber(v)
	if not v or v ~= v then return d end

	return math.Clamp(v, a, b)
end

--[[ Un sticker pose : { s = id, d = unites derriere la bouche du canon,
h = unites au-dessus de la bouche, c = 1 cote gauche / -1 cote droit,
t = taille en unites, r = rotation en degres (pas de 15),
p = heure de pose (os.time du SERVEUR, jamais celle du client) }.
Repere depuis la bouche du canon : commun a l'arme en main et a l'arme vue
par les autres (modeles differents mais a la meme echelle). ]]
function S.NettoyerSpec(st)
	if not istable(st) or not isstring(st.s) or not S.StickerById[st.s] then return end

	return {
		s = st.s,
		d = Num(st.d, -20, 120, 10),
		h = Num(st.h, -40, 40, 0),
		c = (tonumber(st.c) or 1) < 0 and -1 or 1,
		t = Num(st.t, 0.5, 30, 4),
		r = (math.Round(Num(st.r, -360, 720, 0) / 15) * 15) % 360,
		p = tonumber(st.p) and math.floor(tonumber(st.p)) or nil
	}
end

function S.NettoyerStickers(list)
	if not istable(list) then return {} end

	local out = {}

	for _, st in ipairs(list) do
		if #out >= S.StickerMax then break end

		local ok = S.NettoyerSpec(st)
		if ok then out[#out + 1] = ok end
	end

	return out
end

-- tables compressees sur le reseau (taille bornee a la lecture)
function S.EcrireTable(tbl)
	local data = util.Compress(util.TableToJSON(tbl or {}))
	net.WriteUInt(#data, 16)
	net.WriteData(data, #data)
end

function S.LireTable()
	local len = net.ReadUInt(16)
	if len <= 0 or len > 16000 then return {} end

	local json = util.Decompress(net.ReadData(len))
	local t = json and util.JSONToTable(json)

	return istable(t) and t or {}
end

if SERVER then return end

-- [joueur][classe] = { list = {...}, version = n } ; false = demande en cours
S.StickerCache = S.StickerCache or setmetatable({}, { __mode = "k" })
S.StickerVersion = S.StickerVersion or 0
-- inventaire du joueur local : [id] = exemplaires
S.StickerInv = S.StickerInv or {}
S.StickerInvRecu = S.StickerInvRecu or false

net.Receive(S.NET.Poses, function()
	local owner = net.ReadEntity()
	local class = net.ReadString()
	local list = S.NettoyerStickers(S.LireTable())
	-- heure du serveur : sert au compte a rebours du retrait gratuit
	S.ServerTimeDelta = net.ReadUInt(32) - os.time()
	if not IsValid(owner) then return end

	-- liste identique a celle deja appliquee : rien a refaire
	local old = S.StickerCache[owner] and S.StickerCache[owner][class]
	if old and util.TableToJSON(old.list) == util.TableToJSON(list) then return end

	S.StickerVersion = S.StickerVersion + 1
	S.StickerCache[owner] = S.StickerCache[owner] or {}
	S.StickerCache[owner][class] = { list = list, version = S.StickerVersion }
end)

net.Receive(S.NET.Inv, function()
	local inv = {}

	for id, qty in pairs(S.LireTable()) do
		qty = math.floor(tonumber(qty) or 0)
		if S.StickerById[id] and qty > 0 then inv[id] = qty end
	end

	S.StickerInv = inv
	S.StickerInvRecu = true
	S.StickerAttente = nil
end)

net.Receive(S.NET.Msg, function()
	local ok = net.ReadBool()
	local text = net.ReadString()

	S.StickerAttente = nil
	S.StickerMsg = { ok = ok, text = text, t = RealTime() }

	chat.AddText(Color(255, 157, 43), "[Stickers] ", ok and Color(235, 238, 245) or Color(255, 93, 108), text)
end)

-- stickers poses d'un joueur pour une arme ; demandes au serveur la premiere fois
function S.GetStickers(owner, class)
	local byClass = S.StickerCache[owner]
	local e = byClass and byClass[class]

	if e == nil then
		S.StickerCache[owner] = byClass or {}
		S.StickerCache[owner][class] = false

		net.Start(S.NET.Demande)
		net.WriteEntity(owner)
		net.WriteString(class)
		net.SendToServer()

		return
	end

	return e or nil
end

-- actions : le serveur verifie tout (prix, solde, exemplaires, arme en main)
local function Action(name, data)
	S.StickerAttente = RealTime() + 6

	net.Start(S.NET.Action)
	net.WriteString(name)
	S.EcrireTable(data)
	net.SendToServer()
end

function S.AcheterSticker(id, devise)
	Action("achat", { s = id, devise = devise })
end

function S.PoserSticker(class, spec)
	Action("pose", { w = class, st = spec })
end

-- secondes restantes pour retirer gratuitement un sticker pose (0 = delai passe)
function S.StickerGraceRestant(st)
	if not st or not st.p then return 0 end

	local now = os.time() + (S.ServerTimeDelta or 0)
	return math.max(0, S.StickerGrace - (now - st.p))
end

function S.GratterSticker(class, index)
	Action("gratte", { w = class, i = index })
end

