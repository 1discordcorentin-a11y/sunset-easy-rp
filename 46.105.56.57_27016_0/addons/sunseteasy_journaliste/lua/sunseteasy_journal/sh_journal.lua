-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/sh_journal.lua
--[[
    SunsetEasyRP - Journaliste
    Partage : metier, nettoyage des textes, mise en page de la une, format d'une edition
]]--

local C = SunsetJournal.Config

SunsetJournal.NOM = "Sunset Easy RP"     -- nom du journal : fixe, dessine depuis materials/sunseteasy_journal/titre.png
SunsetJournal.CHUNK = 16000               -- octets par message reseau pour les photos
SunsetJournal.FENETRE = 2                 -- morceaux envoyes a un joueur sans accuse de reception

SunsetJournal.MODEL_APPAREIL_V = "models/sunseteasy_journal/c_appareil_photo.mdl"
SunsetJournal.MODEL_APPAREIL_W = "models/sunseteasy_journal/w_appareil_photo.mdl"
SunsetJournal.MODEL_JOURNAL_V  = "models/sunseteasy_journal/c_journal.mdl"
SunsetJournal.MODEL_JOURNAL_W  = "models/sunseteasy_journal/w_journal.mdl"

SunsetJournal.NET = {
    "SunsetJournal:Photo:Envoi", "SunsetJournal:Photo:Resultat",
    "SunsetJournal:Photo:Demande", "SunsetJournal:Photo:Morceau", "SunsetJournal:Photo:Supprimer",
    "SunsetJournal:Photo:Ack", "SunsetJournal:Photo:Suite",
    "SunsetJournal:Pellicule", "SunsetJournal:Pellicule:Demande",
    "SunsetJournal:Edition:Demande", "SunsetJournal:Edition",
    "SunsetJournal:Publier", "SunsetJournal:Publier:Resultat",
    "SunsetJournal:MesEditions:Demande", "SunsetJournal:MesEditions",
    "SunsetJournal:Vente:Offre", "SunsetJournal:Vente:Reponse",
    "SunsetJournal:Vendre", "SunsetJournal:Jeter", "SunsetJournal:Retirer",
}

---------------------------------------------------------------------------
-- Metier
---------------------------------------------------------------------------
function SunsetJournal.IsJournalist(pPlayer)
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return false end
    local iTeam = pPlayer:Team()
    for _, sGlobal in ipairs(C.JournalistTeams) do
        if _G[sGlobal] ~= nil and _G[sGlobal] == iTeam then return true end
    end
    return false
end

function SunsetJournal.IsStaff(pPlayer)
    return IsValid(pPlayer) and C.StaffRanks[pPlayer:GetUserGroup()] == true
end

function SunsetJournal.Prix(iMontant)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(iMontant) end
    return string.Comma(iMontant) .. "€"
end

-- "12_a3f9c2" : numero de la photo + jeton aleatoire (sert aussi de nom de fichier)
function SunsetJournal.IsPhotoKey(s)
    return isstring(s) and #s <= 24 and string.match(s, "^%d+_%x+$") ~= nil
end

---------------------------------------------------------------------------
-- Textes : caracteres de controle retires, UTF-8 valide, longueur bornee
---------------------------------------------------------------------------
function SunsetJournal.Nettoyer(s, iMax, bMultiligne)
    if not isstring(s) then return "" end
    s = string.gsub(s, "\r\n", "\n")
    s = string.gsub(s, "\r", "\n")
    if not bMultiligne then s = string.gsub(s, "\n", " ") end
    s = string.gsub(s, "[%z\1-\9\11-\31\127]", "")
    if not utf8.len(s) then s = string.gsub(s, "[\128-\255]", "") end
    s = string.gsub(s, "\n\n\n+", "\n\n")
    s = string.gsub(s, "  +", " ")
    s = string.Trim(s)
    local iLen = utf8.len(s) or #s
    if iLen > iMax then
        s = string.Trim(string.sub(s, 1, utf8.offset(s, iMax + 1) - 1))
    end
    return s
end

function SunsetJournal.Longueur(s)
    return utf8.len(s or "") or #(s or "")
end

---------------------------------------------------------------------------
-- Edition : { titre, photo, cote = { titre, texte }, articles = { { titre, sous, photo, texte } x3 } }
-- (le serveur ajoute id, numero, date, auteur (nom RP), auteurId (SteamID), auteurSteam (nom Steam), prix)
-- id : numero interne unique ; numero : numero affiche, propre a chaque journaliste (son n°1, n°2...)
---------------------------------------------------------------------------
function SunsetJournal.Normaliser(t)
    t = istable(t) and t or {}
    local L = C.Limites
    local function Photo(s) return SunsetJournal.IsPhotoKey(s) and s or "" end
    local tCote = istable(t.cote) and t.cote or {}
    local tOut = {
        titre = SunsetJournal.Nettoyer(t.titre, L.titre, false),
        photo = Photo(t.photo),
        cote = {
            titre = SunsetJournal.Nettoyer(tCote.titre, L.cote_titre, false),
            texte = SunsetJournal.Nettoyer(tCote.texte, L.cote_texte, true),
        },
        articles = {},
    }
    local tArt = istable(t.articles) and t.articles or {}
    for i = 1, 3 do
        local a = istable(tArt[i]) and tArt[i] or {}
        tOut.articles[i] = {
            titre = SunsetJournal.Nettoyer(a.titre, L.art_titre, false),
            sous = SunsetJournal.Nettoyer(a.sous, L.art_sous, false),
            photo = Photo(a.photo),
            texte = SunsetJournal.Nettoyer(a.texte, L.art_texte, true),
        }
    end
    return tOut
end

function SunsetJournal.PhotosDe(ed)
    local t = {}
    if ed.photo ~= "" then t[#t + 1] = ed.photo end
    for i = 1, 3 do
        local a = ed.articles and ed.articles[i]
        if a and a.photo ~= "" then t[#t + 1] = a.photo end
    end
    return t
end

---------------------------------------------------------------------------
-- Mise en page de la une (page virtuelle 1536 x 1024, comme le modele)
---------------------------------------------------------------------------
SunsetJournal.PAGE_W, SunsetJournal.PAGE_H = 1536, 1024

local tLayout = {
    nom      = { x = 430, y = 8, w = 676, h = 82 },        -- "Sunset Easy RP" (image fixe)
    info     = { x = 30, y = 102, w = 1476, h = 18 },
    titre    = { x = 30, y = 128, w = 1476, h = 112 },
    photo    = { x = 30, y = 250, w = 1040, h = 430 },
    cote_titre = { x = 1102, y = 258, w = 404, h = 56 },
    cote_texte = { x = 1102, y = 322, w = 404, h = 358 },
    articles = {},
    pied     = { x = 30, y = 990, w = 1476, h = 22 },
}
for i = 1, 3 do
    local x = 30 + (i - 1) * 492
    tLayout.articles[i] = {
        col   = { x = x, y = 700, w = 492, h = 278 },
        titre = { x = x + 14, y = 704, w = 464, h = 40 },
        photo = { x = x + 28, y = 752, w = 206, h = 204 },
        sous  = { x = x + 256, y = 760, w = 222, h = 30 },
        texte = { x = x + 256, y = 796, w = 222, h = 160 },
    }
end
SunsetJournal.Layout = tLayout

-- Zones cliquables de la redaction : { id, rect, type, champ, libelle, limite, multiligne }
function SunsetJournal.Zones()
    local L, Lim = tLayout, C.Limites
    local t = {
        { id = "titre", rect = L.titre, type = "texte", libelle = "Grand titre", limite = Lim.titre },
        { id = "photo", rect = L.photo, type = "photo", libelle = "Photo principale" },
        { id = "cote_titre", rect = L.cote_titre, type = "texte", libelle = "Titre de la colonne", limite = Lim.cote_titre },
        { id = "cote_texte", rect = L.cote_texte, type = "texte", libelle = "Texte de la colonne", limite = Lim.cote_texte, multiligne = true },
    }
    for i = 1, 3 do
        local A = L.articles[i]
        t[#t + 1] = { id = "art" .. i .. "_titre", art = i, champ = "titre", rect = A.titre, type = "texte", libelle = "Titre " .. i, limite = Lim.art_titre }
        t[#t + 1] = { id = "art" .. i .. "_photo", art = i, champ = "photo", rect = A.photo, type = "photo", libelle = "Photo " .. i }
        t[#t + 1] = { id = "art" .. i .. "_sous", art = i, champ = "sous", rect = A.sous, type = "texte", libelle = "Accroche " .. i, limite = Lim.art_sous }
        t[#t + 1] = { id = "art" .. i .. "_texte", art = i, champ = "texte", rect = A.texte, type = "texte", libelle = "Texte " .. i, limite = Lim.art_texte, multiligne = true }
    end
    return t
end

-- Lecture / ecriture d'un champ d'edition par identifiant de zone
function SunsetJournal.GetChamp(ed, z)
    if z.art then return ed.articles[z.art][z.champ] end
    if z.id == "cote_titre" then return ed.cote.titre end
    if z.id == "cote_texte" then return ed.cote.texte end
    return ed[z.id]
end

function SunsetJournal.SetChamp(ed, z, v)
    if z.art then ed.articles[z.art][z.champ] = v
    elseif z.id == "cote_titre" then ed.cote.titre = v
    elseif z.id == "cote_texte" then ed.cote.texte = v
    else ed[z.id] = v end
end

---------------------------------------------------------------------------
-- Date en francais
---------------------------------------------------------------------------
local tJours = { "Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi" }
local tMois = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }

function SunsetJournal.Duree(fSecondes)
    local i = math.max(math.ceil(fSecondes), 0)
    if i < 60 then return i .. " s" end
    return ("%d min %02d s"):format(math.floor(i / 60), i % 60)
end

function SunsetJournal.Date(iTime)
    local d = os.date("*t", iTime or os.time())
    return ("%s %d %s %d"):format(tJours[d.wday], d.day, tMois[d.month], d.year)
end

