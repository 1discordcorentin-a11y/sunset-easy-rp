-- oink.industries
-- lua source: addons/sunseteasy_slogs/lua/slogs/sh_config.lua
--[[
    Sunset Logs - configuration (partagée serveur + client, aucun secret ici)
]]

SLogs = SLogs or {}
local S = SLogs

S.Config = {
    -- Durée de vie d'un log en base (secondes). Purge toutes les 5 minutes.
    Retention = 24 * 3600,

    -- Écriture en base : une seule requête groupée toutes les N secondes
    Ecriture = 3,

    -- Combat : fin après N secondes sans dégât entre les joueurs du combat
    -- (30 s : un joueur touché puis achevé 20 s plus tard, c'est le même combat)
    CombatFin = 30,
    -- Durée maximale enregistrée pour un combat (au-delà, il est clos et un nouveau commence)
    CombatMax = 600,
    -- Intervalle entre deux positions enregistrées (secondes)
    Echantillon = 0.25,
    -- Secondes gardées AVANT qu'un joueur entre dans un combat (positions et tirs) : le replay
    -- montre ce qui s'est passé juste avant le premier dégât
    Avant = 10,
    -- Rayon (unités) dans lequel les joueurs proches sont notés comme témoins
    TemoinsRayon = 1500,

    -- Économie : une variation du portefeuille au moins égale à ce montant est notée
    -- (les salaires et petits achats ne sont pas notés ici)
    EconomieSeuil = 50000,

    -- Lignes par page dans les panels
    ParPage = 60,

    -- Rangs SAM qui ont accès aux logs. nil = les rangs staff de SAdmin.Config.AdminRanks.
    Rangs = nil,

    -- Commandes du chat qui ouvrent le panel (en plus de la console : sunset_logs)
    Commandes = { ["!logs"] = true, ["/logs"] = true, ["!log"] = true },

    -- Modules coupés (clé = true) : rien n'est écrit pour eux
    Coupes = {},

    -- Props et toolgun : une ligne par joueur et par rafale, pas une par prop ou par clic.
    -- La rafale se ferme après « pause » secondes sans rien, ou au bout de « max » secondes.
    Rafale = { pause = 15, max = 60 },

    -- Commandes SAM jamais notées (messages privés, chat du staff, menus)
    SAMIgnorees = { menu = true, motd = true, pm = true, asay = true, time = true },
}

--[[
    Modules. Le numéro « id » est écrit en base : ne JAMAIS en changer un, seulement en ajouter.
    L'ordre de la liste est celui de l'affichage.
    Le panel web a la même liste (api/logsjeu.php, LJ_MODULES) : la tenir à jour aussi.
    sa = true : module réservé aux superadmins (en jeu : vérifié par le serveur à chaque envoi ;
    sur le site : réservé aux comptes « admin » du panel).
]]
S.Modules = {
    { id = 1,  cle = "combat",      nom = "Combats",            groupe = "Combat",  couleur = Color(255, 93, 108) },
    { id = 13, cle = "degats",      nom = "Dégâts",             groupe = "Combat",  couleur = Color(255, 150, 110) },
    { id = 2,  cle = "mort",        nom = "Morts",              groupe = "Combat",  couleur = Color(214, 69, 80) },
    { id = 3,  cle = "connexion",   nom = "Connexions",         groupe = "Joueurs", couleur = Color(46, 230, 168) },
    { id = 4,  cle = "deconnexion", nom = "Déconnexions",       groupe = "Joueurs", couleur = Color(255, 160, 90) },
    { id = 5,  cle = "chat",        nom = "Chat",               groupe = "Joueurs", couleur = Color(120, 170, 255) },
    { id = 6,  cle = "metier",      nom = "Métiers",            groupe = "Joueurs", couleur = Color(180, 140, 255) },
    { id = 7,  cle = "nom",         nom = "Noms RP",            groupe = "Joueurs", couleur = Color(255, 210, 120) },
    { id = 19, cle = "perso",       nom = "Personnages",        groupe = "Joueurs", couleur = Color(110, 215, 235) },
    { id = 8,  cle = "economie",    nom = "Économie",           groupe = "Économie", couleur = Color(90, 220, 120) },
    { id = 9,  cle = "menottes",    nom = "Menottes",           groupe = "Police",  couleur = Color(255, 130, 0) },
    { id = 10, cle = "police",      nom = "Menotter / libérer", groupe = "Police",  couleur = Color(80, 140, 255) },
    { id = 11, cle = "taser",       nom = "Taser",              groupe = "Police",  couleur = Color(255, 230, 80) },
    { id = 16, cle = "prison",      nom = "Prison et amendes",  groupe = "Police",  couleur = Color(150, 165, 255) },
    { id = 17, cle = "belier",      nom = "Bélier",             groupe = "Police",  couleur = Color(205, 135, 85) },
    { id = 12, cle = "keypad",      nom = "Crack de keypad",    groupe = "Illégal", couleur = Color(255, 100, 200) },
    { id = 18, cle = "crochetage",  nom = "Crochetage",         groupe = "Illégal", couleur = Color(215, 125, 255) },
    { id = 20, cle = "props",       nom = "Props",              groupe = "Construction", couleur = Color(175, 205, 120) },
    { id = 21, cle = "toolgun",     nom = "Toolgun",            groupe = "Construction", couleur = Color(115, 205, 175) },
    { id = 22, cle = "dupe",        nom = "AdvDupe2",           groupe = "Construction", couleur = Color(95, 175, 235) },
    { id = 14, cle = "staff",       nom = "Actions du staff",   groupe = "Staff",   couleur = Color(255, 85, 85),   sa = true },
    { id = 15, cle = "spawn",       nom = "Armes et spawns",    groupe = "Staff",   couleur = Color(255, 150, 60),  sa = true },
}
S.Groupes = { "Combat", "Joueurs", "Police", "Économie", "Illégal", "Construction", "Staff" }

S.ParCle, S.ParId = {}, {}
S.Reserves = {}  -- ids des modules réservés aux superadmins
for _, m in ipairs(S.Modules) do
    S.ParCle[m.cle] = m
    S.ParId[m.id] = m
    if m.sa then S.Reserves[#S.Reserves + 1] = m.id end
end

-- Superadmin : rang superadmin de SAM ou un rang qui en hérite (IsSuperAdmin suit l'héritage de SAM)
function S.EstSA(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:IsSuperAdmin() and true or false
end

-- Ce joueur peut-il voir ce module ?
function S.Voit(ply, id)
    local m = S.ParId[id]
    if not m then return false end
    if m.sa then return S.EstSA(ply) end
    return true
end

-- Modules et groupes visibles par ce joueur, dans l'ordre d'affichage
function S.ModulesDe(ply)
    local t = {}
    for _, m in ipairs(S.Modules) do
        if S.Voit(ply, m.id) then t[#t + 1] = m end
    end
    return t
end
function S.GroupesDe(ply)
    local tVus, t = {}, {}
    for _, m in ipairs(S.ModulesDe(ply)) do tVus[m.groupe] = true end
    for _, g in ipairs(S.Groupes) do
        if tVus[g] then t[#t + 1] = g end
    end
    return t
end

-- Accès au panel (vérifié côté serveur à chaque demande)
function S.Acces(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    local tRangs = S.Config.Rangs or (SAdmin and SAdmin.Config and SAdmin.Config.AdminRanks)
    if istable(tRangs) then return tRangs[ply:GetUserGroup()] == true end
    return ply:IsAdmin()
end

-- Zones du corps (LastHitGroup)
S.Zones = {
    [HITGROUP_HEAD or 1] = "tête", [HITGROUP_CHEST or 2] = "torse", [HITGROUP_STOMACH or 3] = "ventre",
    [HITGROUP_LEFTARM or 4] = "bras gauche", [HITGROUP_RIGHTARM or 5] = "bras droit",
    [HITGROUP_LEFTLEG or 6] = "jambe gauche", [HITGROUP_RIGHTLEG or 7] = "jambe droite",
    [HITGROUP_GEAR or 10] = "équipement",
}

-- SteamID (STEAM_0:x:y, 7656..., [U:1:n] ou lien de profil) -> SteamID64 en texte, ou nil.
-- Jamais de calcul sur le nombre : un SteamID64 dépasse la précision des nombres Lua.
function S.VersSID64(s)
    s = string.Trim(tostring(s or ""))
    local p = string.match(s, "steamcommunity%.com/profiles/(%d+)")
    if p then s = p end
    if string.match(s, "^7656119%d%d%d%d%d%d%d%d%d%d$") then return s end
    local x, y = string.match(string.upper(s), "^STEAM_[0-5]:([01]):(%d+)$")
    if x then
        local r = util.SteamIDTo64("STEAM_0:" .. x .. ":" .. y)
        return (r and r ~= "0") and r or nil
    end
    local u = string.match(string.upper(s), "^%[?U:1:(%d+)%]?$")
    if u then
        local n = tonumber(u)
        if not n then return nil end
        local r = util.SteamIDTo64("STEAM_0:" .. (n % 2) .. ":" .. math.floor(n / 2))
        return (r and r ~= "0") and r or nil
    end
    return nil
end

-- Nom lisible d'une arme ou d'une cause (« @chute », « @vehicule »...)
local tNomsHL2 = {
    weapon_crowbar = "Pied-de-biche", weapon_stunstick = "Matraque électrique", weapon_pistol = "Pistolet 9 mm",
    weapon_357 = ".357 Magnum", weapon_smg1 = "SMG", weapon_ar2 = "Fusil à impulsion", weapon_shotgun = "Fusil à pompe",
    weapon_crossbow = "Arbalète", weapon_rpg = "Lance-roquettes", weapon_frag = "Grenade", weapon_physcannon = "Gravity gun",
    weapon_physgun = "Physgun", gmod_tool = "Toolgun", weapon_fists = "Poings", weapon_slam = "S.L.A.M.",
}
local tCauses = {
    ["@chute"] = "chute", ["@monde"] = "le décor", ["@vehicule"] = "véhicule", ["@prop"] = "prop",
    ["@feu"] = "feu", ["@explosion"] = "explosion", ["@noyade"] = "noyade", ["@soi"] = "lui-même", ["@pnj"] = "PNJ",
    ["@ecrase"] = "écrasé",
}
function S.NomArme(sClasse)
    if not sClasse or sClasse == "" then return "?" end
    if tCauses[sClasse] then return tCauses[sClasse] end
    if tNomsHL2[sClasse] then return tNomsHL2[sClasse] end
    local t = weapons.GetStored(sClasse)
    local n = t and t.PrintName
    if isstring(n) and n ~= "" and string.sub(n, 1, 1) ~= "#" then return n end
    return sClasse
end

