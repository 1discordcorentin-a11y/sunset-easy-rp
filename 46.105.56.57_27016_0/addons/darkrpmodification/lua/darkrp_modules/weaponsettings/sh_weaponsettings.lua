-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/weaponsettings/sh_weaponsettings.lua
-- Ne pas toucher à ces deux lignes :
local weapon = weapons.GetStored
local function edit()
--[[
---------------------------------------------------------------------------
Module de modification des réglages des armes
---------------------------------------------------------------------------

Ce module permet de modifier les réglages des armes. Voici comment ça marche.
On ajoute une ligne par arme et par réglage, sous cette forme :
weapon "NOM DE CLASSE DE L'ARME".REGLAGE = VALEUR



IMPORTANT :
    - Attention aux guillemets autour du nom de classe de l'arme !
    - Attention au '.' entre le nom de classe et le réglage !
    - La casse COMPTE. PrintName N'EST PAS la même chose que printname !
    - MODIFIER LES RÉGLAGES, CE N'EST PAS RECODER L'ARME. MERCI DE LAISSER LE CHAMP DES AUTEURS INTACT.
    - Techniquement, on peut modifier n'importe quel champ de l'arme. Les plus avancés peuvent même remplacer PrimaryAttack par exemple.
    - Ce système ne se limite pas aux armes fournies avec DarkRP.

Exemples :

-- Le principe : on remplace le "SWEP" au début de chaque réglage, comme dans SWEP.Primary.Ammo = "pistol",
par votre personnalisation dans ce fichier, par exemple "weapon_deagle2".Primary.Ammo = "ar2"

-- Renommer la matraque électrique en « Matraque ». Remarque : les guillemets sont importants !
weapon "stunstick".PrintName = "Matraque"

-- Changer les instructions de la matraque d'arrestation. Attention aux guillemets ! Le '\n' est un retour à la ligne.
weapon "arrest_stick".Instructions = "Clic gauche pour arrêter\nClic droit pour changer de matraque"

-- Régler les dégâts du P228 à 20 par balle. Remarque : PAS de guillemets autour de 20, c'est un simple nombre.
weapon "weapon_p2282".Primary.Damage = 20


LISTE DES ARMES PAR DÉFAUT DE DARKRP :
Les noms de classe des armes par défaut de DarkRP sont listés sur cette page :
https://github.com/FPtje/DarkRP/tree/master/entities/weapons

Documentation supplémentaire sur les fonctions des armes sur cette page :
https://github.com/FPtje/darkrpmodification/blob/master/lua/weapons/weapon_ak47custom/shared.lua

Ce sont les noms des dossiers qui comptent (les dossiers qui contiennent le shared.lua des armes), par ex. keys, med_kit, door_ram, weapon_m42, etc.

QUELQUES RÉGLAGES MODIFIABLES AVEC CETTE MÉTHODE :
    - PrintName
    - Instructions
    - Contact
    - Purpose
    - Category
    - Recoil
    - Damage
    - NumShots
    - Cone
    - ClipSize
    - Delay
    - DefaultClip

Cette liste n'est pas complète.

-- AJOUTEZ LES RÉGLAGES DES ARMES SOUS CETTE LIGNE
]] -----------------------------------------


--------------------------------------------
-- AJOUTEZ LES RÉGLAGES DES ARMES AU-DESSUS DE CETTE LIGNE
-- Ne pas toucher non plus aux lignes ci-dessous. Elles sont nécessaires au fonctionnement.
end
hook.Add("OnGamemodeLoaded", "weaponsettings", edit)
hook.Add("OnReloaded", "weaponsettings", edit)

