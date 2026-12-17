-- oink.industries
-- lua source: addons/sunseteasy_pnj_objets/lua/autorun/sh_pnj_objets.lua
--[[
    SunsetEasyRP - PNJ objets (14/12/2026)
    Les PNJ "service" (boutique, concessionnaire, soins, peche, police, gangs...) prennent
    un objet 3D anime fait maison a la place du personnage : models/sunseteasy/pnj_v1/<nom>.mdl
    (pack workshop Content V2). Le PNJ reste le meme : touche E et menu inchanges.

    Partage : la table des classes et la hauteur des objets (pour placer les etiquettes 3D2D
    au-dessus d'un objet plus grand ou plus petit qu'un personnage). Le changement de modele
    se fait cote serveur (sv_pnj_objets.lua) et seulement si le modele est present.
]]--

SunsetPNJObjets = SunsetPNJObjets or {}
local S = SunsetPNJObjets

S.Actif   = true                              -- false : les PNJ gardent leur personnage
S.Dossier = "models/sunseteasy/pnj_v1/"

-- classe du PNJ -> objet (ou fonction(ent) -> objet)
S.Classes = {
    ashop_npc                    = "boutique_suncoins",
    rcd_cardealer                = function(e)
        local nom = RCD and RCD.GetNWVariables and RCD.GetNWVariables("rcd_npc_name", e)
        if isstring(nom) and string.find(string.upper(nom), "BOUTIQUE", 1, true) then return "totem_or" end
        return "totem"
    end,
    rcd_reseller                 = "revendeur",
    mkmecanic_repair_npc         = "reparateur",
    sv_repair                    = "reparateur",
    sunseteasy_kitreparation_npc = "kit_reparation",
    smedicmod_healnpc            = "soins",
    scc_npc                      = "creation_perso",
    mkfishs_npc                  = "peche",
    sdeliverys_npc               = "livreur",
    sunseteasy_marketplace_npc   = "marketplace",
    sunseteasy_ppa_npc           = "ppa",
    sunseteasy_zonegf_npc        = "gunfight",
    npc_mayorvoting              = "vote_maire",
    realistic_police_bailer      = "caution",
    realistic_police_jailer      = "geolier",
    bricks_server_garagenpc      = "garage_gang",
    bricks_server_familynpc      = "famille_gang",
    itemstore_bank               = "banque_itemstore",
    br_vault                     = "coffre_banque",
}

-- haut : sommet de l'objet anime (unites) ; demi / z : boite de collision (carree, le PNJ tourne)
S.Modeles = {
    boutique_suncoins  = { haut =  65.4, demi = 14.9, z = 65.4 },
    totem              = { haut =  90.5, demi = 16.0, z = 80.0 },
    totem_or           = { haut = 113.3, demi = 16.0, z = 80.0 },
    revendeur          = { haut =  88.9, demi = 18.0, z = 80.0 },
    reparateur         = { haut =  40.0, demi = 13.8, z = 40.0 },
    kit_reparation     = { haut =  57.8, demi = 15.5, z = 57.8 },
    soins              = { haut =  67.4, demi = 12.2, z = 67.4 },
    creation_perso     = { haut =  74.2, demi = 15.0, z = 74.2 },
    peche              = { haut =  70.0, demi = 18.0, z = 70.0 },
    livreur            = { haut =  40.2, demi = 18.0, z = 40.2 },
    marketplace        = { haut =  58.0, demi = 18.0, z = 58.0 },
    ppa                = { haut =  71.9, demi = 18.0, z = 71.9 },
    gunfight           = { haut =  56.2, demi = 16.6, z = 56.2 },
    vote_maire         = { haut =  75.1, demi = 17.0, z = 75.1 },
    caution            = { haut =  58.0, demi = 13.0, z = 58.0 },
    geolier            = { haut =  60.0, demi = 15.8, z = 60.0 },
    garage_gang        = { haut =  90.5, demi = 18.0, z = 80.0 },
    famille_gang       = { haut =  38.9, demi = 13.2, z = 38.9 },
    -- physique : entite VPHYSICS figee (la collision vient du modele, pas de boite carree)
    banque_itemstore   = { haut =  38.5, physique = true },
    coffre_banque      = { haut = 124.2, physique = true, texte_z = 60 },   -- texte du braquage sur l'ecran du haut
}

-- Nouvelles places (map rp_rockford_v2b) : un PNJ a moins de 6 u de son ancienne place y est deplace,
-- seulement s'il a pris son objet. Concessionnaires et reparateur : devant leur comptoir, cote joueurs.
S.Deplacements = {
    rp_rockford_v2b = {
        { classe = "rcd_cardealer",        de = Vector(-4378.03, -681.37, 0.03), vers = Vector(-4378.03, -769, 0.03) },
        { classe = "rcd_cardealer",        de = Vector(-4298.98, -683.53, 0.03), vers = Vector(-4298.98, -769, 0.03) },
        { classe = "mkmecanic_repair_npc", de = Vector(-7290.19,  199.47, 8.44), vers = Vector(-7219.8,   170, 8.03) },
    },
}

S.ParModele = {}
for nom, i in pairs(S.Modeles) do
    S.ParModele[S.Dossier .. nom .. ".mdl"] = i
end

-- Infos de l'objet porte par ce PNJ (nil s'il a encore son personnage)
function S.Infos(e)
    if not IsValid(e) then return end
    return S.ParModele[e:GetModel() or ""]
end

-- Hauteur d'une etiquette : "defaut" etait pensee pour un personnage de 72 u ; on garde le meme
-- ecart au-dessus du sommet de l'objet (+4 u de marge pour les pieces qui flottent).
function S.Hauteur(e, defaut)
    local i = S.Infos(e)
    if not i then return defaut end
    return defaut + i.haut - 72 + 4
end

if SERVER then
    AddCSLuaFile()
else
    -- entites "anim" (coffre, banque ItemStore) : le client doit avancer l'animation lui-meme
    timer.Create("SunsetPNJObjetsAnim", 2, 0, function()
        for _, classe in ipairs({ "br_vault", "itemstore_bank" }) do
            for _, e in ipairs(ents.FindByClass(classe)) do
                -- juste apres l'arrivee de l'entite, ses fonctions peuvent manquer : on reessaie au passage suivant
                if not e.SunsetPNJAnim and S.Infos(e) and isfunction(e.SetAutomaticFrameAdvance) then
                    e.SunsetPNJAnim = true
                    e.AutomaticFrameAdvance = true
                    e:SetAutomaticFrameAdvance(true)
                end
            end
        end
    end)
end

