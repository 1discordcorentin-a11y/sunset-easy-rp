-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/sh_props.lua
--[[
    SunsetEasyRP - Saisons
    Catalogue du pack de props (modeles faits maison, signes Sunset EasyRP) et kits de l'outil

    solide = true : entite serveur (on ne passe pas au travers) ;
    solide = false : modele client (aucun cout reseau, affiche selon la distance).
]]--

local PATH = "models/sunseteasy_automn/"

SunsetSaisons.Props = {
    citrouille     = { nom = "Citrouille",         modele = PATH .. "citrouille_v2.mdl",  skins = 4, solide = false, echelle = { 0.6, 1.8 } },
    botte_paille   = { nom = "Botte de paille",    modele = PATH .. "botte_paille.mdl",   skins = 1, solide = true,  echelle = { 1, 1 } },
    tas_feuilles   = { nom = "Tas de feuilles",    modele = PATH .. "tas_feuilles.mdl",   skins = 1, solide = false, echelle = { 0.5, 1.4 }, bruisse = 32 },
    bottes_mais    = { nom = "Gerbe de maïs",      modele = PATH .. "bottes_mais.mdl",    skins = 1, solide = false, echelle = { 0.8, 1.2 } },
    cagette_pommes = { nom = "Cagette de pommes",  modele = PATH .. "cagette_pommes.mdl", skins = 1, solide = true,  echelle = { 1, 1 } },
    chrysantheme   = { nom = "Chrysanthèmes",      modele = PATH .. "chrysantheme.mdl",   skins = 3, solide = false, echelle = { 0.8, 1.4 } },
    epouvantail    = { nom = "Épouvantail",        modele = PATH .. "epouvantail.mdl",    skins = 1, solide = true,  echelle = { 1, 1 } },
    rateau         = { nom = "Râteau",             modele = PATH .. "rateau_v2.mdl",      skins = 1, solide = false, echelle = { 1, 1 } },
}

-- Pack Halloween (halloween = true : visible seulement pendant la periode halloween)
-- lueur : halo dessine cote client ; flotte : hauteur de vol (fantome) ; mur : se pose sur une paroi
local tHalloween = {
    citrouille_sculptee = { nom = "Citrouille sculptée",  modele = PATH .. "citrouille_halloween_v2.mdl", skins = 3, solide = false, echelle = { 0.6, 1.8 }, lueur = "citrouille" },
    pierre_tombale      = { nom = "Pierre tombale",       modele = PATH .. "pierre_tombale.mdl",       skins = 3, solide = true,  echelle = { 1, 1 } },
    tombe_nom           = { nom = "Tombe avec un nom",    modele = PATH .. "pierre_tombale.mdl",       skins = 1, solide = true,  echelle = { 1, 1 }, nomme = true, skinfixe = 3 },
    croix_tombale       = { nom = "Croix de tombe",       modele = PATH .. "croix_tombale_v2.mdl",     skins = 1, solide = true,  echelle = { 1, 1 } },
    squelette_terre     = { nom = "Squelette qui sort de terre", modele = PATH .. "squelette_terre_v2.mdl", skins = 1, solide = false, echelle = { 0.8, 1.3 } },
    chaudron            = { nom = "Chaudron de sorcière", modele = PATH .. "chaudron_v2.mdl",          skins = 1, solide = true,  echelle = { 1, 1 }, lueur = "chaudron" },
    lanterne            = { nom = "Lanterne",             modele = PATH .. "lanterne_v2.mdl",          skins = 1, solide = false, echelle = { 0.8, 1.6 }, lueur = "lanterne" },
    fantome             = { nom = "Fantôme",              modele = PATH .. "fantome.mdl",              skins = 1, solide = false, echelle = { 0.8, 1.4 }, lueur = "fantome", flotte = 20 },
    toile_araignee      = { nom = "Toile d'araignée",     modele = PATH .. "toile_araignee.mdl",       skins = 1, solide = false, echelle = { 0.6, 1.6 }, mur = true },
}
for sId, t in pairs(tHalloween) do
    t.halloween = true
    SunsetSaisons.Props[sId] = t
end

SunsetSaisons.OrdreProps = { "citrouille", "botte_paille", "tas_feuilles", "bottes_mais", "cagette_pommes",
                            "chrysantheme", "epouvantail", "rateau" }
SunsetSaisons.OrdrePropsHalloween = { "citrouille_sculptee", "tombe_nom", "pierre_tombale", "croix_tombale", "squelette_terre",
                                     "chaudron", "lanterne", "fantome", "toile_araignee" }

-- Pack d'hiver (saison = "hiver") ; noel = true : seulement pendant la periode noel
local PATH_H = "models/sunseteasy_saisons/"
local tHiver = {
    sapin          = { nom = "Sapin",            modele = PATH_H .. "sapin_v2.mdl",       skins = 2, solide = true,  echelle = { 1, 1 } },
    bonhomme_deco  = { nom = "Bonhomme de neige", modele = PATH_H .. "bonhomme_neige.mdl", skins = 1, solide = true, echelle = { 1, 1 } },
    sapin_geant    = { nom = "Sapin géant",      modele = PATH_H .. "sapin_geant.mdl",   skins = 1, solide = true,  echelle = { 1, 1 }, noel = true },
    cadeau_deco    = { nom = "Cadeau",           modele = PATH_H .. "cadeau.mdl",        skins = 4, solide = false, echelle = { 0.7, 1.6 }, noel = true },
    couronne       = { nom = "Couronne",         modele = PATH_H .. "couronne.mdl",      skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    sucre_orge     = { nom = "Sucre d'orge",     modele = PATH_H .. "sucre_orge_v2.mdl",  skins = 1, solide = false, echelle = { 0.7, 2 }, noel = true },
    lumiere_etoile = { nom = "Décor lumineux : étoile", modele = PATH_H .. "lumiere_etoile.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_flocon = { nom = "Décor lumineux : flocon", modele = PATH_H .. "lumiere_flocon.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_boule  = { nom = "Décor lumineux : boule",  modele = PATH_H .. "lumiere_boule.mdl",  skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_sucre  = { nom = "Décor lumineux : sucre d'orge", modele = PATH_H .. "lumiere_sucre.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    lumiere_comete = { nom = "Décor lumineux : comète", modele = PATH_H .. "lumiere_comete.mdl", skins = 1, solide = false, echelle = { 0.7, 1.4 }, mur = true, noel = true },
    chalet         = { nom = "Chalet de marché", modele = PATH_H .. "chalet_marche.mdl", skins = 3, solide = true,  echelle = { 1, 1 }, noel = true },
}
for sId, t in pairs(tHiver) do
    t.saison = "hiver"
    SunsetSaisons.Props[sId] = t
end
SunsetSaisons.OrdrePropsHiver = { "sapin", "bonhomme_deco", "sapin_geant", "chalet", "cadeau_deco", "couronne", "sucre_orge",
    "lumiere_etoile", "lumiere_flocon", "lumiere_boule", "lumiere_sucre", "lumiere_comete" }

-- modele -> identifiant (pour reconnaitre les entites serveur cote client)
SunsetSaisons.PropParModele = {}
for sId, t in pairs(SunsetSaisons.Props) do
    if not t.nomme then SunsetSaisons.PropParModele[t.modele] = sId end
end

-- Tombes nominatives : nom et epitaphe de chaque tombe d'une liste de decorations (dans l'ordre
-- de la liste, identique cote serveur et cote client). Renvoie [id] = { nom, epitaphe }.
function SunsetSaisons:NomsTombes(tListe, sCleId)
    local T = self.Config.Tombes
    local tOut, iRang = {}, 0
    for _, e in ipairs(tListe) do
        if e.p == "tombe_nom" then
            iRang = iRang + 1
            local id = e[sCleId or "i"]
            local sNom = (isstring(e.t) and e.t ~= "") and e.t or (#T.Noms > 0 and T.Noms[(iRang - 1) % #T.Noms + 1] or "")
            local sEpi = ""
            if #T.Epitaphes > 0 then
                local x = math.sin((id or iRang) * 3.7137 + 11.3) * 43758.5453
                sEpi = T.Epitaphes[math.floor((x - math.floor(x)) * #T.Epitaphes) + 1]
            end
            tOut[id] = { sNom, sEpi }
        end
    end
    return tOut
end

-- Un objet n'est visible que pendant sa saison (automne par defaut) ; un objet Halloween ou Noel,
-- seulement pendant cette periode
function SunsetSaisons:PropVisible(sProp)
    local t = self.Props[sProp]
    if t == nil or (t.saison or "automne") ~= self:Saison() then return false end
    if t.halloween then return self:Periode() == "halloween" end
    if t.noel then return self:Periode() == "noel" end
    return true
end

-- Pendant Halloween, une partie des citrouilles d'automne devient des citrouilles sculptees
-- (tirage fixe par decoration : tout le monde voit les memes)
function SunsetSaisons:Sculptee(iGraine)
    local x = math.sin(iGraine * 12.9898 + 78.233) * 43758.5453
    return (x - math.floor(x)) < self.Config.Halloween.Sculptees
end

-- Modele, skin et objet effectifs d'une decoration (tient compte de la periode)
function SunsetSaisons:ModeleDeco(sProp, iGraine, iSkin)
    local t = self.Props[sProp]
    if sProp == "citrouille" and self:Periode() == "halloween" and self:Sculptee(iGraine or 0) then
        return self.Props.citrouille_sculptee.modele, (iSkin or 0) % 3, "citrouille_sculptee"
    end
    return t.modele, t.skinfixe or iSkin or 0, sProp
end

-- Kits : { objet, dx, dy, lacet, echelle, skin, empile }
-- dx / dy relatifs au point vise (dx = vers le joueur), empile = hauteur au-dessus du sol
SunsetSaisons.Kits = {
    { id = "recolte", nom = "Coin récolte", items = {
        { "botte_paille", 0, -12, 0 }, { "botte_paille", 0, 12, 0 }, { "botte_paille", 0, 0, 90, 1, 0, 18 },
        { "citrouille", 0, 4, 20, 1, 0, 36 }, { "citrouille", 45, -30, 10, 1.3, 0 }, { "citrouille", 55, 12, 70, 0.9, 1 },
        { "citrouille", 38, 44, 130, 0.8, 2 }, { "bottes_mais", -38, -48, 0 }, { "bottes_mais", -32, 52, 60 },
        { "cagette_pommes", 34, -66, -20 },
    } },
    { id = "epouvantail", nom = "Épouvantail et citrouilles", items = {
        { "epouvantail", 0, 0, 0 }, { "citrouille", 40, -26, 30, 1.2, 0 }, { "citrouille", 36, 30, 100, 0.9, 1 },
        { "citrouille", 62, 4, 200, 0.7, 2 }, { "botte_paille", -12, -52, 80 },
    } },
    { id = "citrouilles", nom = "Tas de citrouilles", items = {
        { "citrouille", 0, 0, 0, 1.5, 0 }, { "citrouille", 26, 15, 60, 1.0, 1 }, { "citrouille", 22, -19, 120, 0.8, 2 },
        { "citrouille", -17, 24, 200, 0.9, 0 }, { "citrouille", -22, -15, 280, 0.7, 3 },
    } },
    { id = "perron", nom = "Perron fleuri", items = {
        { "chrysantheme", 0, -30, 0, 1.1, 0 }, { "chrysantheme", 0, 30, 60, 1.1, 1 },
        { "citrouille", 24, -50, 20, 1.1, 0 }, { "citrouille", 24, 50, 160, 1.0, 2 },
    } },
    { id = "feuilles", nom = "Tas de feuilles et râteau", items = {
        { "tas_feuilles", 0, 0, 0, 1, 0 }, { "rateau", 22, 46, 200 },
    } },
    -- Halloween
    { id = "cimetiere", nom = "Petit cimetière", halloween = true, items = {
        { "tombe_nom", 0, -70, 0 }, { "tombe_nom", -6, 0, 6 }, { "tombe_nom", 0, 70, -5 },
        { "croix_tombale", -90, -35, 8 }, { "squelette_terre", -80, 55, -25 }, { "lanterne", 30, -110, 20 },
        { "lanterne", 30, 110, -20 }, { "fantome", -40, 0, 0 },
    } },
    { id = "sorciere", nom = "Coin de la sorcière", halloween = true, items = {
        { "chaudron", 0, 0, 0 }, { "citrouille_sculptee", 34, -30, -40, 1.1, 0 }, { "citrouille_sculptee", 36, 28, 40, 1.0, 1 },
        { "citrouille_sculptee", -30, 36, 130, 0.8, 2 }, { "lanterne", 10, -52, 0 }, { "lanterne", 10, 52, 0 },
    } },
    { id = "sculptees", nom = "Tas de citrouilles sculptées", halloween = true, items = {
        { "citrouille_sculptee", 0, 0, 0, 1.4, 0 }, { "citrouille_sculptee", 24, 16, 30, 1.0, 1 },
        { "citrouille_sculptee", 20, -20, -30, 0.85, 2 }, { "citrouille", -18, 22, 200, 0.9, 0 }, { "citrouille", -22, -16, 280, 0.7, 3 },
    } },
}

for _, t in ipairs({
    { id = "noel_cadeaux", nom = "Pied de sapin", saison = "hiver", items = {
        { "sapin", 0, 0, 0, 1, 1 }, { "cadeau_deco", 42, -24, 20, 1.2, 0 }, { "cadeau_deco", 48, 18, 70, 1, 1 },
        { "cadeau_deco", 30, 42, 130, 0.8, 2 }, { "cadeau_deco", -34, -40, 200, 1.1, 3 },
    } },
    { id = "noel_entree", nom = "Entrée de Noël", saison = "hiver", items = {
        { "sucre_orge", 0, -60, 0 }, { "sucre_orge", 0, 60, 0 }, { "sapin", -10, -110, 0, 1, 1 }, { "sapin", -10, 110, 0, 1, 1 },
    } },
}) do
    SunsetSaisons.Kits[#SunsetSaisons.Kits + 1] = t
end

function SunsetSaisons:Kit(sId)
    for _, tKit in ipairs(self.Kits) do
        if tKit.id == sId then return tKit end
    end
end

