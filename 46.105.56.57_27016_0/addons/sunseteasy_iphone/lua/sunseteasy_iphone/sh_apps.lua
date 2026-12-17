-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/sh_apps.lua
--[[
    SunsetEasyRP - iPhone
    Registre des applications + helpers partages

    Une app = { id, name, icon, kind, dock, order }
      kind = "screen"  : ecran integre dans l'interface (phone, sms, contacts, settings,
                         calculator, notes, services)
      kind = "command" : ferme le telephone et lance une commande console (command = "...")
      kind = "soon"    : icone presente, ecran "Bientot disponible"

    Un autre addon peut ajouter une app depuis un fichier partage :
        SunsetPhone:RegisterApp({ id = "banque", name = "Banque", icon = "wallet.png",
                                  kind = "command", command = "bank_open", order = 50 })
    L'icone est un PNG dans materials/sunseteasy_iphone/apps/ (pack content).
]]--

SunsetPhone = SunsetPhone or {}
SunsetPhone.Apps = SunsetPhone.Apps or {}

local C = SunsetPhone.Config

-- Actions client -> serveur (net "SunsetPhone:Action")
SunsetPhone.ACT_SYNC        = 1
SunsetPhone.ACT_SMS         = 2
SunsetPhone.ACT_CONTACT_ADD = 3
SunsetPhone.ACT_CONTACT_DEL = 4
SunsetPhone.ACT_CALL        = 5
SunsetPhone.ACT_ANSWER      = 6
SunsetPhone.ACT_HANGUP      = 7
SunsetPhone.ACT_PHOTOS      = 8  -- liste de mes photos
SunsetPhone.ACT_PHOTO_DEL   = 9  -- supprimer une photo (id)
SunsetPhone.ACT_PHOTO_URL   = 10 -- URL a jour d'une photo recue par SMS (id)
SunsetPhone.ACT_CARD        = 11 -- modifier ma carte de visite (nom, id de photo)
SunsetPhone.ACT_AIRDROP_NEAR= 12 -- qui est a portee d'AirDrop ?
SunsetPhone.ACT_AIRDROP_SEND= 13 -- envoyer (steamid64 cible, type, valeur)
SunsetPhone.ACT_AIRDROP_ANS = 14 -- repondre a une demande (id, 1/0)
SunsetPhone.ACT_BLOCK       = 15 -- bloquer / debloquer un numero
SunsetPhone.ACT_X_PROFILE   = 16 -- creer ou modifier son profil X
SunsetPhone.ACT_X_FEED      = 17 -- charger un fil (home, following, search, profile, notifs)
SunsetPhone.ACT_X_POST      = 18 -- publier (texte, photo, reponse a)
SunsetPhone.ACT_X_ACTION    = 19 -- aimer / reposter / suivre / supprimer
SunsetPhone.ACT_X_THREAD    = 20 -- une publication et ses reponses
SunsetPhone.ACT_X_MOD       = 21 -- moderation staff (voir l'auteur, supprimer)
SunsetPhone.ACT_SNAP_PROFILE= 22 -- creer / modifier son compte Snap
SunsetPhone.ACT_SNAP_LIST   = 23 -- amis, demandes et conversations
SunsetPhone.ACT_SNAP_FRIEND = 24 -- ajouter / accepter / retirer un ami
SunsetPhone.ACT_SNAP_SEND   = 25 -- envoyer le snap en attente (ou un texte)
SunsetPhone.ACT_SNAP_OPEN   = 26 -- ouvrir un snap recu (il disparait ensuite)
SunsetPhone.ACT_SNAP_CHAT   = 27 -- une conversation
SunsetPhone.ACT_PRINTERS    = 28 -- etat de mes imprimantes
SunsetPhone.ACT_WANTED      = 29 -- joueurs recherches (app Services)
SunsetPhone.ACT_SECURITY    = 30 -- mes keypads et les tentatives d'effraction
SunsetPhone.ACT_ADS         = 31 -- petites annonces (categorie, recherche)
SunsetPhone.ACT_AD_POST     = 32 -- publier une annonce
SunsetPhone.ACT_AD_DEL      = 33 -- retirer une annonce
SunsetPhone.ACT_FAMILY      = 34 -- ma famille
SunsetPhone.ACT_FAM_CHAT    = 35 -- ecrire dans le chat de la famille
SunsetPhone.ACT_STORE       = 36 -- catalogue de la boutique
SunsetPhone.ACT_STORE_BUY   = 37 -- acheter un article
SunsetPhone.ACT_STORE_ADMIN = 38 -- ajouter / modifier / retirer un article
SunsetPhone.ACT_GOV         = 39 -- mairie, lois, couvre-feu
SunsetPhone.ACT_POLICE      = 40 -- grade, effectif, fichier
SunsetPhone.ACT_POLICE_FILE = 41 -- la fiche d'une personne
SunsetPhone.ACT_MARLEY      = 42 -- etat du chien
SunsetPhone.ACT_MARLEY_ADOPT= 43 -- adopter un chiot
SunsetPhone.ACT_MARLEY_ACT  = 44 -- nourrir, caresser, jouer, renommer
SunsetPhone.ACT_GOV_RUN     = 45 -- se presenter a l'election
SunsetPhone.ACT_GOV_VOTE    = 46 -- voter pour un candidat
SunsetPhone.ACT_DARK        = 47 -- darknet : liste
SunsetPhone.ACT_DARK_HANDLE = 48 -- darknet : choisir son pseudo
SunsetPhone.ACT_DARK_POST   = 49 -- darknet : publier
SunsetPhone.ACT_DARK_DEL    = 50 -- darknet : retirer
SunsetPhone.ACT_DARK_MSG    = 51 -- darknet : premier SMS a un vendeur
SunsetPhone.ACT_CALL_OPT    = 52 -- appel : muet / haut-parleur
SunsetPhone.ACT_AIRPLANE    = 53 -- mode avion (le serveur doit le savoir)
SunsetPhone.ACT_SMS_REACT   = 54 -- reaction sur un message
SunsetPhone.ACT_PREFS       = 55 -- reglages partages avec le telephone web

-- Donnees serveur -> client (net "SunsetPhone:Data")
SunsetPhone.DATA_SYNC      = 1
SunsetPhone.DATA_SMS       = 2
SunsetPhone.DATA_CALL      = 3
SunsetPhone.DATA_NOTIFY    = 4
SunsetPhone.DATA_CONTACTS  = 5
SunsetPhone.DATA_PHOTO     = 6 -- nouvelle photo enregistree
SunsetPhone.DATA_PHOTOS    = 7 -- liste des photos
SunsetPhone.DATA_PHOTO_DEL = 8 -- photo supprimee
SunsetPhone.DATA_PHOTO_URL = 9 -- URL d'une photo demandee
SunsetPhone.DATA_CARD      = 10 -- ma carte de visite
SunsetPhone.DATA_NEARBY    = 11 -- joueurs a portee d'AirDrop
SunsetPhone.DATA_AIRDROP   = 12 -- demande AirDrop entrante / resultat d'un envoi
SunsetPhone.DATA_BLOCKED   = 13 -- liste des numeros bloques
SunsetPhone.DATA_X         = 14 -- application X (profil, fil, notifications...)
SunsetPhone.DATA_SNAP      = 15 -- application Snap
SunsetPhone.DATA_PRINTERS  = 16 -- mes imprimantes
SunsetPhone.DATA_WANTED    = 17 -- joueurs recherches
SunsetPhone.DATA_SECURITY  = 18 -- keypads et effractions
SunsetPhone.DATA_ADS       = 19 -- petites annonces
SunsetPhone.DATA_FAMILY    = 20 -- ma famille
SunsetPhone.DATA_FAM_MSG   = 21 -- un message de famille en direct
SunsetPhone.DATA_STORE     = 22 -- catalogue, achats et solde de Suncoins
SunsetPhone.DATA_GOV       = 23 -- mairie, lois, couvre-feu
SunsetPhone.DATA_POLICE    = 24 -- grade et tableau de bord
SunsetPhone.DATA_POLICE_FILE = 25 -- une fiche
SunsetPhone.DATA_MARLEY    = 26 -- le chien, les gamelles, le cimetiere
SunsetPhone.DATA_DARK      = 27 -- darknet
SunsetPhone.DATA_SMS_REACT = 28 -- reactions d'un message
SunsetPhone.DATA_PREFS     = 29 -- reglages venus de la base

function SunsetPhone:RegisterApp(tApp)
    if not istable(tApp) or not isstring(tApp.id) then return end
    tApp.kind = tApp.kind or "soon"
    tApp.order = tApp.order or 100
    tApp.icon = tApp.icon or (tApp.id .. ".png")
    tApp.name = tApp.name or tApp.id

    for i, tOld in ipairs(self.Apps) do
        if tOld.id == tApp.id then
            self.Apps[i] = tApp
            return
        end
    end
    self.Apps[#self.Apps + 1] = tApp
end

-- Liste triee (ordre puis nom), pour l'ecran d'accueil
-- Une app peut etre reservee a des metiers : `jobs = { "TEAM_POLICE", ... }`.
-- Les metiers sont declares en globales par DarkRP APRES nous, on les resout
-- donc au moment de la lecture et jamais au chargement.
function SunsetPhone:JobAllowed(tApp, iTeam)
    if not istable(tApp.jobs) then return true end
    for _, vTeam in ipairs(tApp.jobs) do
        local iAllowed = isnumber(vTeam) and vTeam or _G[vTeam]
        if isnumber(iAllowed) and iAllowed == iTeam then return true end
    end
    return false
end

-- iTeam : le metier du joueur concerne. Cote client on passe le sien.
function SunsetPhone:GetApps(iTeam)
    local tList = {}
    for _, tApp in ipairs(self.Apps) do
        if iTeam == nil or self:JobAllowed(tApp, iTeam) then
            tList[#tList + 1] = table.Copy(tApp)
        end
    end
    table.sort(tList, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.name < b.name
    end)
    return tList
end

-- Apps par defaut (memes que la maquette : Reglages, Apps, Calculatrice, Notes, Camera,
-- Photos, Messenger, Plans, Services, Marketplace, Telephone, SMS, Radio, Activite)
SunsetPhone:RegisterApp({ id = "settings",    name = "Réglages",     kind = "screen",  order = 10 })
SunsetPhone:RegisterApp({ id = "store",       name = "Store",        kind = "screen",  order = 11 })
SunsetPhone:RegisterApp({ id = "calculator",  name = "Calculatrice", kind = "screen",  order = 12 })
SunsetPhone:RegisterApp({ id = "notes",       name = "Notes",        kind = "screen",  order = 13 })
-- kind = "camera" : ferme le telephone et passe en mode viseur plein ecran
SunsetPhone:RegisterApp({ id = "camera",      name = "Caméra",       kind = "camera",  order = 20, dock = 3 })
SunsetPhone:RegisterApp({ id = "photos",      name = "Photos",       kind = "screen",  order = 21, dock = 4 })
SunsetPhone:RegisterApp({ id = "x",           name = "X",            kind = "screen",  order = 22 })
SunsetPhone:RegisterApp({ id = "snap",        name = "Snap",         kind = "screen",  order = 23 })
SunsetPhone:RegisterApp({ id = "printers",    name = "Printers",     kind = "screen",  order = 24 })
SunsetPhone:RegisterApp({ id = "ads",         name = "Annonces",     kind = "screen",  order = 25 })
SunsetPhone:RegisterApp({ id = "security",    name = "Sécurité",     kind = "screen",  order = 26 })
SunsetPhone:RegisterApp({ id = "family",      name = "Famille",      kind = "screen",  order = 27 })
SunsetPhone:RegisterApp({ id = "games",       name = "Jeux",         kind = "screen",  order = 28 })
SunsetPhone:RegisterApp({ id = "gov",         name = "Gouvernement", kind = "screen",  order = 29 })
-- Reservee aux forces de l'ordre : l'icone n'apparait meme pas pour les autres
SunsetPhone:RegisterApp({ id = "police",      name = "Police",       kind = "screen",  order = 30,
                          jobs = { "TEAM_POLICE", "TEAM_CHIEF" } })
SunsetPhone:RegisterApp({ id = "marley",      name = "Marley",       kind = "screen",  order = 31 })
-- Cachee : n'apparait pas sur l'accueil, s'ouvre en tapant 7 fois sur l'heure
SunsetPhone:RegisterApp({ id = "darknet",     name = "Darknet",      kind = "screen",  order = 99, hidden = true })
SunsetPhone:RegisterApp({ id = "services",    name = "Services",     kind = "screen",  order = 30 })
SunsetPhone:RegisterApp({ id = "phone",       name = "Téléphone",    kind = "screen",  order = 32, dock = 1 })
SunsetPhone:RegisterApp({ id = "sms",         name = "Messages",     kind = "screen",  order = 33, dock = 2 })

-- =====================================================================
-- Helpers partages

-- "0612345678" -> "06 12 34 56 78"
function SunsetPhone:FormatNumber(sNumber)
    sNumber = tostring(sNumber or ""):gsub("%D", "")
    if #sNumber == 0 then return "" end
    return (sNumber:gsub("(%d%d)", "%1 "):gsub("%s+$", ""))
end

-- Garde uniquement les chiffres et verifie la longueur attendue
function SunsetPhone:CleanNumber(sNumber)
    sNumber = tostring(sNumber or ""):gsub("%D", "")
    local iLen = #C.NumberPrefix + C.NumberDigits
    if #sNumber ~= iLen then return nil end
    return sNumber
end

-- Longueurs maximales acceptees (caracteres). Le client les applique aussi dans ses
-- champs de saisie, mais c'est bien le serveur qui tranche.
SunsetPhone.MaxLen = {
    famchat   = 300,
    darkhandle = 16,
    sms     = 300,
    contact = 32,
    card    = 24,
    service = 80,
}

-- Nettoie un texte venant du client (SMS, nom de contact, nom de carte).
-- Coupe d'abord en octets : un client modifie peut envoyer des dizaines de milliers
-- de caracteres, inutile de les faire traverser utf8.len.
function SunsetPhone:CleanText(sText, iMax)
    sText = tostring(sText or "")
    iMax = math.max(1, math.floor(tonumber(iMax) or 32))

    -- 4 octets par caractere au maximum en UTF-8
    if #sText > iMax * 4 then sText = sText:sub(1, iMax * 4) end

    -- caracteres de controle et espaces repetes
    sText = sText:gsub("%c", " "):gsub("%s%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")

    local iLen = utf8.len(sText)
    if not iLen then
        -- UTF-8 casse (coupe au milieu d'un caractere) : on ne garde que l'ASCII
        sText = sText:gsub("[\128-\255]", "")
        iLen = #sText
    end
    if iLen > iMax then
        sText = utf8.sub and utf8.sub(sText, 1, iMax) or sText:sub(1, iMax)
    end
    return sText
end

-- Le joueur fait-il partie du staff (moderation de l'app X) ?
function SunsetPhone:IsStaff(pPlayer)
    if not IsValid(pPlayer) then return false end
    if pPlayer:IsSuperAdmin() then return true end
    return (self.Config.StaffRanks or {})[pPlayer:GetUserGroup()] == true
end

-- Nom RP d'un joueur, tronque : il part vers les autres clients (annuaire, AirDrop)
function SunsetPhone:SafeNick(pPlayer)
    if not IsValid(pPlayer) then return "?" end
    return self:CleanText(pPlayer:Nick(), 40)
end

-- Table compressee dans un net message (evite la limite des strings)
function SunsetPhone:WriteTable(tTable)
    local sData = util.Compress(util.TableToJSON(tTable or {}))
    net.WriteUInt(#sData, 24)
    net.WriteData(sData, #sData)
end

-- util.JSONToTable transforme toute CLE qui ressemble a un nombre en nombre :
-- "0664359670" devenait 664359670 (zero de tete perdu, numero invalide), un
-- SteamID64 en cle serait arrondi. On marque ces cles avant de decoder, puis
-- on retire la marque : les cles redeviennent les chaines d'origine.
local KEY_MARK = "k#"

local function UnmarkKeys(tTable, tSeen)
    tSeen = tSeen or {}
    if tSeen[tTable] then return end
    tSeen[tTable] = true
    local tRename = {}
    for k, v in pairs(tTable) do
        if istable(v) then UnmarkKeys(v, tSeen) end
        if isstring(k) and k:sub(1, 2) == KEY_MARK then tRename[k] = v end
    end
    for k, v in pairs(tRename) do
        tTable[k] = nil
        tTable[k:sub(3)] = v
    end
end

function SunsetPhone:ReadTable()
    local iSize = net.ReadUInt(24)
    local sData = net.ReadData(iSize)
    local sJSON = util.Decompress(sData, 8 * 1024 * 1024)
    if not isstring(sJSON) then return {} end
    -- une cle JSON est une chaine entre guillemets suivie de « : » ; dans une
    -- valeur, les guillemets sont echappes, donc pas de confusion possible
    sJSON = sJSON:gsub('"(%-?%d[%d%.eE%+%-]*)"(%s*:)', '"' .. KEY_MARK .. '%1"%2')
    local tTable = util.JSONToTable(sJSON) or {}
    UnmarkKeys(tTable)
    return tTable
end

function SunsetPhone:Log(sFormat, ...)
    if not C.Debug then return end
    print(("[SunsetPhone] " .. sFormat):format(...))
end

