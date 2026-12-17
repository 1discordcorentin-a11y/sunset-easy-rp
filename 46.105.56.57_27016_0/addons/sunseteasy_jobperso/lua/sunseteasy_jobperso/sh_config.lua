-- oink.industries
-- lua source: addons/sunseteasy_jobperso/lua/sunseteasy_jobperso/sh_config.lua
--[[
    Job perso : réglages (serveur + client)
]]--

SunsetJobPerso = SunsetJobPerso or {}
local J = SunsetJobPerso
J.Config = J.Config or {}
local C = J.Config

-- Nombre de jobs perso possibles en même temps. Le seul réglage qui demande un redémarrage.
C.Places = 40

-- Couleur du métier (HUD, tableau des scores) et rubrique du menu F4, visible du seul propriétaire
C.Couleur = Color(255, 177, 85)
C.CategorieF4 = "Job perso"

-- Catégorie DarkRP de chaque côté : d'autres addons s'en servent (le conteneur, par exemple)
C.CategorieCivil = "Légal"
C.CategorieIllegal = "Illégal"

-- Porté tant que le skin du Workshop n'est pas encore sur le serveur
C.SkinAttente = "models/player/group01/male_07.mdl"
C.SkinMaxMo = 20                        -- au-dessus, le menu le signale en rouge

C.Salaires = { 45, 100, 250, 500 }      -- choix du menu, par paie (toutes les 2 minutes)
C.SalaireMax = 500
C.Gilet = 100
C.GiletDelai = 120                      -- secondes avant de pouvoir recevoir un gilet neuf
C.JoursDefaut = 30                      -- durée proposée pour un nouveau job

-- Les armes vendues sur la boutique (mêmes classes que essais/job-perso-options.js) : proposées en premier dans le menu,
-- sous leur nom de vente. Le menu permet toujours d'en mettre une autre.
C.Armes = {
    { "tfa_ins2_arx160", "ARX 160" },
    { "weapon_neon_rifle", "Fusil Plasma" },
    { "tfa_ins2_warface_amp_dsr1_nikke_d", "DSR1" },
    { "tfa_glock", "Glock 18" },
    { "weapon_squid_knife", "Couteau Squid" },
    { "weapon_vape_balloon", "Ballon" },
    { "weapon_vape_american", "Vape américaine" },
    { "weapon_vape_juicy", "Vape juicy" },
    { "weapon_vape_hallucinogenic", "Vape hallucinogène" },
}

-- Les options vendues. Les clés sont aussi celles de la page de la boutique (essais/job-perso-options.js).
--   illegal : une seule suffit pour ranger le métier dans la catégorie DarkRP « Illégal »
--   entite  : objet du F4 (onglet Entités) ouvert au métier
--   armes   : données en plus des armes choisies
C.Options = {
    { cle = "munitions", nom = "Munitions illimitées" },
    { cle = "weed",      nom = "Cannabis",           illegal = true, entite = "mkweed_tent" },
    { cle = "cocaine",   nom = "Cocaïne",            illegal = true, entite = "mkcocaine_tent" },
    { cle = "meth",      nom = "Meth",               illegal = true, entite = "mkmeth_tent" },
    { cle = "braqueur",  nom = "Braqueur",           illegal = true },
    { cle = "cambriole", nom = "Kit de cambrioleur", illegal = true, armes = { "lockpick", "bkeypads_cracker" } },
    { cle = "gilet",     nom = "Gilet pare-balles" },
    { cle = "qg",        nom = "QG" },
    { cle = "spawn",     nom = "Point d'apparition" },
    { cle = "carte",     nom = "Carte pro",          armes = { "weapon_sunseteasy_carte_pro" } },
}

-- Les listes de métiers des autres addons où inscrire le nom du job (lues au moment de s'en servir)
--   vraie : table [nom] = true ; suite : liste de noms
C.Listes = {
    weed     = { { vraie = function() return MKWeed and MKWeed.Config and MKWeed.Config.JobsTablet end } },
    cocaine  = { { vraie = function() return MKCocaine and MKCocaine.Config and MKCocaine.Config.JobsTablet end } },
    meth     = { { vraie = function() return MKMeth and MKMeth.Config and MKMeth.Config.JobsTablet end } },
    braqueur = {
        { suite = function() return BR_RobberJobs end },                                        -- banque
        { vraie = function() return SNR and SNR.Config and SNR.Config.JobsRobbery end },        -- supérettes
    },
}

