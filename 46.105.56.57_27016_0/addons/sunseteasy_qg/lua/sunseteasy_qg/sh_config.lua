-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/sunseteasy_qg/sh_config.lua
--[[
    QG : réglages et petites fonctions communes au serveur et au client.
]]--

local Q = SunsetQG

Q.Config = {
    -- Valeurs d'un nouveau QG (changeables pour chacun dans /qgadmin)
    Places  = 8,        -- joueurs en même temps dans une session
    Rayon   = 600,      -- taille de l'intérieur autour du point d'arrivée, en unités
    Hauteur = 260,      -- hauteur de l'intérieur au-dessus du point d'arrivée

    Distance = 90,      -- distance pour appuyer sur E (entrée et sortie)

    -- Villas (la villa elle-même est dans l'addon sunseteasy_villa)
    Villa = {
        Places        = 20,     -- joueurs en même temps dans une villa (changeable dans /qgadmin)
        Distance      = 130,    -- distance pour appuyer sur E, depuis le centre de l'objet du spawn
        MdpMin        = 4,      -- longueur du mot de passe, en caractères
        MdpMax        = 16,
        Essais        = 5,      -- mots de passe faux avant de devoir attendre...
        EssaisAttente = 60,     -- ... ce nombre de secondes
        Modele = "models/sunseteasy/villa_entree_v1/entree_villas.mdl",     -- objet animé du spawn
        -- Location avec l'argent du jeu, pour ceux qui n'ont pas de villa avec le job perso (Prix = 0 : pas de location)
        LocationPrix  = 25000000,
        LocationJours = 7,
        -- Essai gratuit, une seule fois par joueur, seul dans la villa (0 : pas d'essai)
        EssaiMinutes  = 15,
        -- Le propriétaire sort : tout le monde sort. Parti sans passer par la porte (amené par le staff, AFK, mort),
        -- il a ce nombre de secondes pour revenir.
        SansProprio   = 10,
    },

    -- Invitations
    InvitationDuree = 600,   -- s : temps pour venir une fois invité
    InvitationDelai = 10,    -- s : avant de pouvoir réinviter la même personne

    -- Refus d'entrer (pour ne pas fuir une scène)
    DelaiCombat = 20,        -- s sans donner ni prendre de dégâts
    BloquerRecherches = true, -- un joueur recherché n'entre pas, et il sort s'il le devient

    -- Armes qu'on peut tenir dans un QG (tout le reste reste rangé)
    Armes = { ["keys"] = true },

    -- Commandes DarkRP permises dans un QG. Les autres (achats, dépôts d'argent, métiers...)
    -- sont bloquées : ce qui serait posé au sol serait vu par tous les groupes.
    Commandes = {
        ["/"] = true, ["a"] = true, ["ooc"] = true, ["g"] = true, ["pm"] = true,
        ["me"] = true, ["w"] = true, ["y"] = true, ["advert"] = true, ["broadcast"] = true,
        ["channel"] = true, ["radio"] = true, ["cr"] = true, ["911"] = true,
        ["credits"] = true, ["vote"] = true,
    },
}

-- Variable réseau du joueur : numéro de sa session (0 = dehors)
Q.NW = "SunsetQG:Session"

-- Liste des QG placés sur la map. Remplie par sv_lieux.lua, reçue par le client.
-- { id, nom, places, rayon, hauteur, arrivee = Vector, yaw, entrees = { { pos = Vector, yaw } }, villa = true ou nil }
Q.Lieux = Q.Lieux or {}

-- Actions du client (net "SunsetQG:Action")
Q.ACT_PRET, Q.ACT_ENTRER, Q.ACT_SORTIR, Q.ACT_INVITER = 1, 2, 3, 4
Q.ACT_EXPULSER, Q.ACT_FERMER, Q.ACT_ADMIN, Q.ACT_MENU = 5, 6, 7, 8
Q.ACT_ACCES, Q.ACT_LISTE = 9, 10
Q.ACT_BANNIR, Q.ACT_DEBANNIR = 11, 12
Q.ACT_LOUER, Q.ACT_ESSAYER = 13, 14

-- Accès à une villa, choisi par son propriétaire
Q.PUBLIC, Q.MOTDEPASSE = 1, 2

-- 25000000 -> « 25 000 000 € »
function Q.Argent(n)
    local s = ("%d"):format(math.floor(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return string.Trim(s) .. " €"
end

function Q.Date(iFin)
    return os.date("%d/%m/%Y", iFin) .. " à " .. os.date("%H:%M", iFin)
end

function Q.Lieu(iId)
    for _, l in ipairs(Q.Lieux) do
        if l.id == iId then return l end
    end
end

-- Numéro de la session où se trouve ce joueur (0 = aucune)
function Q.SessionDe(ply)
    return ply:GetNWInt(Q.NW, 0)
end

-- Staff en mode spectateur (!spectate) : session du joueur qu'il regarde, -1 quand il ne regarde personne
Q.NWVue = "SunsetQG:Vue"

-- « Ce QG est plein » ou « Cette villa est pleine », selon le lieu
function Q.Dire(l, sQG, sVilla)
    return l and l.villa and sVilla or sQG
end

-- Le QG est utilisable : un intérieur et au moins une entrée
function Q.Pret(l)
    return l.arrivee ~= nil and #l.entrees > 0
end

-- Position à l'intérieur de ce QG ? (cylindre autour du point d'arrivée)
function Q.DansLieu(l, v)
    local a = l.arrivee
    if not a then return false end
    local dz = v.z - a.z
    if dz < -64 or dz > l.hauteur then return false end
    local dx, dy = v.x - a.x, v.y - a.y
    return dx * dx + dy * dy < l.rayon * l.rayon
end

-- Point à viser pour appuyer sur E, et la distance. Pour une villa : l'objet posé devant l'entrée.
function Q.PointEntree(l, e)
    if not l.villa then return e.pos, Q.Config.Distance end
    return e.pos + Angle(0, e.yaw, 0):Forward() * 100, Q.Config.Villa.Distance
end

-- Le joueur est-il à portée de ce point (au sol), en le regardant ? Tout contre, on ne regarde pas l'angle.
function Q.APortee(ply, vPoint, iDistance)
    local d = iDistance or Q.Config.Distance
    local v = ply:GetPos()
    local dx, dy, dz = vPoint.x - v.x, vPoint.y - v.y, vPoint.z - v.z
    local d2 = dx * dx + dy * dy
    if d2 > d * d or math.abs(dz) > 72 then return false end
    if d2 < 40 * 40 then return true end
    local a = ply:EyeAngles():Forward()
    local n = math.sqrt(d2) * math.sqrt(a.x * a.x + a.y * a.y)
    return n < 0.01 or (dx * a.x + dy * a.y) / n > 0.4
end

-- Entrée à portée : le QG et le numéro de l'entrée
function Q.EntreeProche(ply)
    for _, l in ipairs(Q.Lieux) do
        if Q.Pret(l) then
            for i, e in ipairs(l.entrees) do
                if Q.APortee(ply, Q.PointEntree(l, e)) then return l, i end
            end
        end
    end
end

-- Staff en service : pas concerné par les blocages (armes, props...)
function Q.Staff(ply)
    return ply.IsInAdminMod ~= nil and ply:IsInAdminMod() == true
end

