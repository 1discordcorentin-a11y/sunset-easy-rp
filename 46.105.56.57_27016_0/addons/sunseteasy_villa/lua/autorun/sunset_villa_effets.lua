-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/autorun/sunset_villa_effets.lua
--[[
    Villa sur l'île : tout ce qui se fait avec E (feux, jets d'eau, bulles, douches, sièges, télé, sono, ambiance, bar, jeux).
    Ici : la liste, la visée et l'état. L'état est rangé par groupe de QG dans sh_groupe.lua. Le dessin est dans cl_effets.lua,
    les sièges dans sv_sieges.lua, la nage et les brûlures dans sh_nage.lua, la vidéo et la musique dans sh_media.lua et cl_media.lua,
    l'ambiance et la soirée dans sh_ambiance.lua et cl_ambiance.lua, le bar dans sh_conso.lua, l'alcool dans sh_ivresse.lua, les soins dans sh_soins.lua,
    les jeux dans sh_jeux.lua, sh_billard.lua, sh_flechettes.lua et sh_arcade.lua (et leur cl_).
    Le dossier s'appelle sunseteasy_villa et pas sunset_villa : opti_lib_sunsetlibrary charge toute seule, et trop tôt, tous les dossiers lua/sunset_*.
    Ajouter un effet = une ligne dans V.Effets + son dessin. Positions dans le repère du modèle (0, 0, 0 = milieu du salon).
]]
AddCSLuaFile()

SunsetVilla = SunsetVilla or {}
local V = SunsetVilla
V.Ouvrir, V.Menus = {}, {} -- ce que fait chaque poste (serveur), et son menu (client)
for _, f in ipairs({ "sh_places", "sh_groupe", "sh_nage", "sh_media", "sh_ambiance", "sh_conso", "sh_ivresse", "sh_soins", "sh_jeux", "sh_billard", "sh_flechettes", "sh_arcade" }) do
    AddCSLuaFile("sunseteasy_villa/" .. f .. ".lua")
    include("sunseteasy_villa/" .. f .. ".lua")
end
local TOUJOURS = 1e9

--[[
    c, rayon  : on vise le point c à moins de rayon près          rect : ou bien on vise un rectangle {axe, hauteur, a1, a2, b1, b2}
    trou      : partie du rectangle qui ne compte pas             loin : distance maximum de l'oeil
    zone      : là où doit se trouver l'oeil {x1, x2, y1, y2}
    duree     : secondes ; sans durée = reste jusqu'au prochain E  allume : déjà en marche au départ
    eau       : surface d'eau, un siège vu à travers passe avant
    monte, baisse : secondes pour démarrer et pour s'arrêter       stop : texte pour arrêter (absent = on ne peut pas arrêter)
]]
V.Effets = {
    { id = "feu", texte = "Attiser le feu", c = Vector(-645, -500, 0), rayon = 34, loin = 185, duree = 7, monte = .35, baisse = 3 },
    { id = "brasero", texte = "Attiser le feu", c = Vector(-50, -575, 6), rayon = 28, loin = 170, duree = 7, monte = .35, baisse = 3 },
    { id = "cheminee", texte = "Allumer la cheminée", stop = "Éteindre la cheminée", rect = { "x", 216, -50, 50, 26, 70 }, loin = 190, zone = { -228, 216, -170, 330 }, allume = true, monte = 1.2, baisse = .8 },
    { id = "jacuzzi", eau = true, texte = "Lancer les bulles", stop = "Arrêter les bulles", c = Vector(452, -600, 38), rayon = 46, loin = 190, duree = 90, monte = 2, baisse = 2.5 },
    { id = "fontaine", texte = "Lancer la fontaine", stop = "Arrêter la fontaine", c = Vector(0, 552, 28), rayon = 56, loin = 260, duree = 45, monte = 2, baisse = 2 },
    { id = "douche", texte = "Ouvrir la douche", stop = "Fermer la douche", c = Vector(-706, -655, 62), rayon = 34, loin = 120, duree = 20, monte = .2, baisse = .2 },
    { id = "douche_bain", texte = "Ouvrir la douche", stop = "Fermer la douche", c = Vector(714, 198, 240), rayon = 34, loin = 120, duree = 20, monte = .2, baisse = .2 },
    { id = "toilettes", texte = "Tirer la chasse", c = Vector(604, 166, 221), rayon = 9, loin = 90, duree = 7, monte = .1, baisse = .1 },
    { id = "piscine", eau = true, texte = "Lancer les jets d'eau", stop = "Arrêter les jets d'eau", rect = { "z", 2, -480, 340, -728, -330 }, trou = { -190, 90, -660, -450 }, loin = 330, zone = { -950, 560, -950, -150 }, duree = 45, monte = 1, baisse = 2 },
}
V.EffetParNom = {}
for _, e in ipairs(V.Effets) do V.EffetParNom[e.id], e.cd, e.cf = e, e.id .. "_d", e.id .. "_f" end

-- Télé du salon et chaîne hi-fi de la terrasse : E ouvre leur menu
V.Medias = {
    { id = "tele", media = true, texte = "Télévision", rect = { "x", 225, -53, 53, 74, 142 }, loin = 260, zone = { -228, 216, -60, 330 } },
    { id = "sono", media = true, radios = true, texte = "Musique", c = Vector(-520, -134, 34), rayon = 30, loin = 140 },
}
V.MediaParNom = {}
for _, m in ipairs(V.Medias) do V.MediaParNom[m.id] = m end

-- Ce qui ouvre un menu ou un jeu (V.Ouvrir[poste], côté serveur)
V.Postes = {
    { poste = "maison", texte = "Ambiance de la villa", c = Vector(223, 206, 62), rayon = 9, loin = 120 },
    { poste = "maison", texte = "Ambiance de la villa", c = Vector(245, 20, 234), rayon = 9, loin = 120 },
    { poste = "maison", texte = "Ambiance de la villa", c = Vector(590, -352, 54), rayon = 8, loin = 120 },
    { poste = "bar", texte = "Se servir au bar", rect = { "z", 48, 566, 600, -404, -294 }, loin = 120 },
    { poste = "cuisine", texte = "Ouvrir le frigo", rect = { "y", 300.5, 246, 291, 20, 114 }, loin = 120 },
    { poste = "billard", texte = "Billard", rect = { "z", 215, -403, -301, 183, 241 }, loin = 125 },
    { poste = "flechettes", texte = "Fléchettes", c = Vector(-464, 152, 246), rayon = 18, loin = 230 },
    { poste = "arcade", texte = "Borne d'arcade", c = Vector(-448, 303, 230), rayon = 20, loin = 110 },
}

-- L'entité qui porte l'état (une seule villa posée à la fois). C'est toujours elle qu'il faut lire, jamais les vitres ni les murs.
local decor
local prochain = 0
function V.Decor()
    if IsValid(decor) then return decor end
    local t = RealTime()
    if t < prochain then return end
    prochain = t + .5
    decor = ents.FindByClass("sunset_villa_decor")[1]
    return IsValid(decor) and decor or nil
end

-- Début et fin de l'effet dans ce groupe (côté client, c'est toujours le groupe du joueur)
function V.Etat(e, g)
    return V.Lire(g, e.cd, -1), V.Lire(g, e.cf, e.allume and TOUJOURS or 0)
end

-- Force de l'effet à l'instant t, de 0 à 1
function V.Force(e, t, debut, fin)
    local f = math.min((t - debut) / e.monte, (fin - t) / e.baisse, 1)
    return f > 0 and f or 0
end

-- Distance à laquelle le regard (dir) parti de x, y, z touche la cible, ou rien
local function touche(e, x, y, z, dir)
    local n, q = e.zone, e.rect
    if n and not (x > n[1] and x < n[2] and y > n[3] and y < n[4]) then return end
    if q then
        local s, t = q[1], -1 -- le plan du rectangle : x, y ou z fixe
        local pente = dir[s]
        if math.abs(pente) > .001 then t = (q[2] - (s == "x" and x or s == "y" and y or z)) / pente end
        if t <= 0 or t > e.loin then return end
        local a, b = s == "x" and y + dir.y * t or x + dir.x * t, s == "z" and y + dir.y * t or z + dir.z * t
        local r = e.trou
        if a > q[3] and a < q[4] and b > q[5] and b < q[6] and not (r and a > r[1] and a < r[2] and b > r[3] and b < r[4]) then return t end
        return
    end
    local cx, cy, cz = e.c.x - x, e.c.y - y, e.c.z - z
    local t = cx * dir.x + cy * dir.y + cz * dir.z
    if t <= 0 or cx * cx + cy * cy + cz * cz > e.loin * e.loin then return end
    local ex, ey, ez = cx - dir.x * t, cy - dir.y * t, cz - dir.z * t
    if ex * ex + ey * ey + ez * ez < e.rayon * e.rayon then return t end
end

-- Les places assises deviennent des cibles comme les autres (liste écrite par installer_test.py : x, y, dessus de l'assise, direction)
V.Assises = {}
for i, s in ipairs(V.Sieges or {}) do V.Assises[i] = { siege = i, cle = "s_" .. i, texte = "S'asseoir", c = Vector(s[1], s[2], s[3] + 6), rayon = 15, loin = 105 } end

-- S'allonger sur les lits
for i, l in ipairs(V.Lits) do V.Assises[#V.Assises + 1] = { siege = -i, cle = "s_-" .. i, texte = "S'allonger", c = Vector(l.c[1], l.c[2], l.c[3]), rayon = 17, loin = 120 } end
local LISTES = { V.Effets, V.Medias, V.Postes, V.Assises }

-- Un mur entre le joueur et la place (on vise au-dessus des tables et des dossiers)
local function mur(ply, oeil, c, o)
    return util.TraceLine({ start = oeil, endpos = Vector(o.x + c.x, o.y + c.y, o.z + c.z + 28), mask = MASK_SOLID, filter = V.SansJoueurs }).Hit
end

-- Ce que le joueur regarde et peut utiliser avec E : le plus proche l'emporte
function V.Viser(ply)
    local d = V.Decor()
    if not d then return end
    local o, oeil, dir = d:GetPos(), ply:EyePos(), ply:GetAimVector()
    local x, y, z = oeil.x - o.x, oeil.y - o.y, oeil.z - o.z
    if x < -1000 or x > 1060 or y < -1000 or y > 840 or z < -140 or z > 480 then return end
    local choix, pres
    local g = V.Groupe(ply)
    for _, liste in ipairs(LISTES) do
        for _, e in ipairs(liste) do
            local dist = touche(e, x, y, z, dir)
            if dist and e.eau then dist = dist + 1000 end -- l'eau est transparente : ce qu'on voit à travers passe avant
            if dist and (not pres or dist < pres) and not (e.siege and (V.Lire(g, e.cle, false) or mur(ply, oeil, e.c, o))) then choix, pres = e, dist end
        end
    end
    return choix, g
end

-- Texte à afficher, rien si l'effet est en cours et ne s'arrête pas
function V.TexteEffet(e, g, t)
    if e.poste == "maison" and not V.EstProprio(LocalPlayer()) then return "Ambiance : seulement le propriétaire" end
    if not e.id or e.media then return e.texte end
    local debut, fin = V.Etat(e, g)
    if t < debut or t >= fin then return e.texte end
    if e.stop and fin - t > e.baisse + .01 then return e.stop end
end

if SERVER then
    for _, f in ipairs({ "cl_ui", "cl_effets", "cl_media", "cl_ambiance", "cl_fete", "cl_conso", "cl_jeux", "cl_billard", "cl_flechettes", "cl_arcade", "cl_icones", "cl_page_html", "cl_page" }) do AddCSLuaFile("sunseteasy_villa/" .. f .. ".lua") end
    include("sunseteasy_villa/sv_sieges.lua")

    function V.Basculer(e, g)
        local t = CurTime()
        local debut, fin = V.Etat(e, g)
        if t >= debut and t < fin then
            if not e.stop or fin - t <= e.baisse + .01 then return false end -- déjà en train de s'arrêter
            V.Ecrire(g, e.cf, t + e.baisse)
        else
            V.Ecrire(g, e.cd, t)
            V.Ecrire(g, e.cf, e.duree and t + e.duree or TOUJOURS)
        end
        return true
    end

    hook.Add("KeyPress", "SunsetVilla.Utiliser", function(ply, touche)
        if touche ~= IN_USE or not V.Decor() or not ply:Alive() or ply:InVehicle() then return end
        local t = CurTime()
        if (ply.VillaProchainE or 0) > t then return end
        local e, g = V.Viser(ply)
        if not e then return end
        ply.VillaProchainE = t + .6
        if e.siege then V.Asseoir(ply, e.siege) elseif e.media then V.OuvrirMedia(ply, e.id) elseif e.poste then V.Ouvrir[e.poste](ply, g, e) else V.Basculer(e, g) end
    end)
    return
end

for _, f in ipairs({ "cl_ui", "cl_effets", "cl_media", "cl_ambiance", "cl_fete", "cl_conso", "cl_jeux", "cl_billard", "cl_flechettes", "cl_arcade", "cl_icones", "cl_page_html", "cl_page" }) do include("sunseteasy_villa/" .. f .. ".lua") end

