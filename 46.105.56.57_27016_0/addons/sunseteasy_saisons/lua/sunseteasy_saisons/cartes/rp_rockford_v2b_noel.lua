-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cartes/rp_rockford_v2b_noel.lua
--[[
    SunsetEasyRP - Saisons
    Decorations d'hiver et de Noel par defaut de rp_rockford_v2b

    Ajoutees a la liste de la carte (meme format que M.deco), recalees au sol en jeu, modifiables
    a l'outil. Marche de Noel sur la pelouse ouest de la mairie : deux rangees de quatre chalets (stands
    de nourriture et stands rigolos, voir sv_repas.lua), le grand sapin de la carte decore au bout de
    l'allee (cl_sapin.lua) ; petits sapins et cadeaux sur le parvis.
]]--

SunsetSaisons = SunsetSaisons or {}
SunsetSaisons.Cartes = SunsetSaisons.Cartes or {}
local M = SunsetSaisons.Cartes["rp_rockford_v2b"]
if not M or not M.deco then return end

for _, d in ipairs({
    -- marche de Noel
    { "chalet", -6230, -5460, 8, 0, 1, 0 },
    { "chalet", -6230, -5660, 8, 0, 1, 1 },
    { "chalet", -6230, -5860, 8, 0, 1, 2 },
    { "chalet", -5770, -5460, 8, 180, 1, 2 },
    { "chalet", -5770, -5660, 8, 180, 1, 0 },
    { "chalet", -5770, -5860, 8, 180, 1, 1 },
    { "chalet", -6230, -6060, 8, 0, 1, 1 },
    { "chalet", -5770, -6060, 8, 180, 1, 2 },
    { "sucre_orge", -6060, -6000, 8, 0, 1.4, 0 },
    { "sucre_orge", -5940, -6000, 8, 0, 1.4, 0 },
    -- cadeaux en cercle au pied du grand sapin de la carte (decore par cl_sapin.lua)
    { "cadeau_deco", -5958, -5354, 8, 35, 1.5, 0 },
    { "cadeau_deco", -5948, -5285, 8, 301, 1.2, 2 },
    { "cadeau_deco", -6025, -5289, 8, 235, 1.0, 3 },
    { "cadeau_deco", -6102, -5249, 8, 169, 1.6, 1 },
    { "cadeau_deco", -6119, -5337, 8, 131, 1.3, 0 },
    { "cadeau_deco", -6141, -5409, 8, 51, 1.1, 3 },
    { "cadeau_deco", -6058, -5421, 8, 359, 1.4, 2 },
    { "cadeau_deco", -5989, -5473, 8, 279, 1.2, 1 },
    { "cadeau_deco", -5983, -5385, 8, 185, 1.0, 0 },
    { "cadeau_deco", -5897, -5366, 8, 0, 1.3, 2 },

    -- parvis de la mairie
    { "sapin", -4900, -6340, 8, 0, 1, 1 },
    { "sapin", -4400, -6340, 8, 0, 1, 1 },
    { "cadeau_deco", -4860, -6320, 8, 30, 1, 0 },
    { "cadeau_deco", -4935, -6310, 8, 110, 0.9, 2 },
    { "cadeau_deco", -4365, -6320, 8, 200, 1, 3 },
    { "cadeau_deco", -4440, -6310, 8, 280, 0.9, 1 },

    -- saison entiere (hiver) : le long de la rue, cote parking
    { "bonhomme_deco", -6340, -6120, 8, 300, 1, 0 },
    { "sapin", -6380, -6280, 8, 0, 1, 0 },
    { "sapin", -6360, -5300, 8, 40, 1, 0 },
}) do
    M.deco[#M.deco + 1] = d
end

-- Grand sapin de la carte (props_foliage/ah_medium_pine en -6036, -5352, 380), mesure dans la BSP :
-- profil du feuillage (hauteur, rayon) pour poser guirlandes et boules dessus, etoile a la cime.
M.sapin = {
    centre = Vector(-6036.5, -5354, 0),
    profil = { 150, 172, 230, 170, 310, 150, 390, 130, 470, 120, 550, 116, 630, 95, 710, 82, 790, 52, 830, 37, 870, 21, 895, 6 },
    etoile = 922,
}

-- l'ancien sapin geant pose a cote et les cadeaux d'avant : retires des fichiers data
M.deco_anciennes = M.deco_anciennes or {}
for _, s in ipairs({ "sapin_geant@-6000,-5330", "cadeau_deco@-6040,-5390", "cadeau_deco@-5950,-5400",
    "cadeau_deco@-6000,-5425", "cadeau_deco@-5920,-5360", "cadeau_deco@-6085,-5350" }) do
    M.deco_anciennes[#M.deco_anciennes + 1] = s
end

-- Poteaux en bois de la carte (x, y, z, orientation) : decors lumineux. Genere depuis la BSP.
M.poteaux = {
    -7058, 8226, 0, 90, -6428, 8111, 0, 45, -6307, 5445, 0, 0, -6272, 3540, 0, 0, -13896, 12800, 512, 90,
    -12837, 12807, 504, 90, -11685, 12807, 512, 90, -9749, 12759, 616, 90, -7925, 12839, 688, 90, -6277, 12887, 704, 90,
    -4544, 12792, 624, 90, -2949, 12775, 512, 90, -1813, 12807, 512, 90, -341, 12791, 512, 90, 1147, 12871, 640, 90,
    2203, 13000, 767, 90, 3376, 13031, 991, 90, 4635, 13001, 1199, 75, 6128, 12807, 1423, 90, 7611, 12775, 1535, 90,
    9547, 12519, 1535, 75, 11457, 12071, 1535, 75, 13187, 11006, 1535, 45, 13766, 10145, 1535, 0, 13768, 8837, 1535, 0,
    13768, 7045, 1535, 0, 13720, 5637, 1535, 0, 13720, 4069, 1535, 0, 13799, 2709, 1519, 0, 13751, 1349, 1503, 0,
    13751, 197, 1519, 0, 13736, -731, 1519, 0, 13772, -2364, 1519, 330, 12872, -5035, 303, 0, 13035, -7221, 303, 345,
    12793, -8530, 303, 330, 12023, -9880, 303, 315, 10720, -10799, 303, 300, 9034, -11400, 303, 285, 7567, -11703, 303, 270,
    5877, -11736, 303, 270, 4101, -11813, 303, 285, 2255, -12090, 271, 270, 693, -12057, 175, 255, -1824, -11592, -1, 270,
    -3803, -11511, -1, 270, -5611, -11226, -1, 255, -7536, -10872, -1, 270, -9697, -11080, -1, 285, -11505, -11336, -1, 285,
    -13393, -11562, -1, 270, -15179, -11560, -1, 270, -6400, -2688, 8, 138, -6400, -2048, 8, 225, -7040, -2048, 8, 312,
    -7072, -2720, 8, 45, -9536, -2048, 8, 312, -8960, -2048, 8, 231, -8928, -2720, 8, 132, -9536, -2688, 8, 45,
}

