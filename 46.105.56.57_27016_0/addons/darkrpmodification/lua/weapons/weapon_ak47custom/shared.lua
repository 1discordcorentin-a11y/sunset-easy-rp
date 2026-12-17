-- oink.industries
-- lua source: addons/darkrpmodification/lua/weapons/weapon_ak47custom/shared.lua
--[[---------------------------------------------------------------------------
Exemple d'arme à modifier
---------------------------------------------------------------------------]]
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "AK47" -- Nom affiché dans la sélection d'armes et au survol de l'arme dans le menu Q.
    SWEP.Author = "Développeurs de DarkRP et <votre nom>" -- Auteur.
    SWEP.Slot = 3 -- Colonne de la sélection d'armes où l'arme apparaît. 1 tout à gauche, 9 tout à droite.
    SWEP.SlotPos = 0 -- Avec 300 armes dans la même colonne, on pourrait les ranger avec un numéro unique jusqu'à 300. Ça resterait organisé... j'imagine.
    SWEP.IconLetter = "b"

    killicon.AddFont("weapon_ak47custom", "CSKillIcons", SWEP.IconLetter, Color(255, 80, 0, 255))
    -- Si vous changez le nom du dossier ci-dessus, changez aussi l'icône de mort.
end

SWEP.Base = "weapon_cs_base2" -- Peu important si vous ne comptez pas utiliser d'armes du Workshop.

SWEP.Spawnable = true -- L'arme peut-elle être invoquée ?
SWEP.AdminSpawnable = true -- Les admins peuvent-ils l'invoquer ?
SWEP.Category = "DarkRP (Armes)" -- Catégorie de l'arme dans l'onglet Armes du menu Q. Libre. (Sensible à la casse !)
SWEP.SpawnMenuIcon = "vgui/entities/weapon_ak472"
-- Pour une arme personnalisée, on peut créer une icône : dans le dossier materials de l'addon, créez un dossier entities
-- et mettez-y un png de 128x128 portant le même nom que le dossier de l'arme.
-- L'icône ci-dessus utilise une ancienne méthode qui donne le même résultat.

SWEP.UseHands = true -- Utilise les mains du modèle du joueur, si le modèle le permet.
SWEP.ViewModel = "models/weapons/cstrike/c_rif_ak47.mdl" -- Modèle vu par le joueur (première personne).
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl" -- Modèle vu par les autres quand le joueur tient l'arme.

SWEP.Weight = 5
SWEP.AutoSwitchTo = false -- Passer automatiquement sur cette arme quand on la ramasse ?
SWEP.AutoSwitchFrom = false -- Quitter automatiquement cette arme quand on ramasse autre chose ?

SWEP.HoldType = "ar2" -- Façon dont les autres vous voient tenir l'arme. Options possibles :
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- En général ar2, smg, shotgun ou pistol. rpg et crossbow vont bien pour les fusils de précision

SWEP.Primary.Sound = Sound("Weapon_AK47.Single") -- Son du tir. On peut définir un son à part ou mettre le chemin de n'importe quel fichier son du serveur.
SWEP.Primary.Recoil = 1.5 -- Recul de l'arme au tir.
SWEP.Primary.Damage = 40 -- Dégâts de chaque balle qui touche sa cible.
SWEP.Primary.NumShots = 1 -- Nombre de balles par tir. Au-delà de 1, c'est plutôt un fusil à pompe.
SWEP.Primary.Cone = 0.002 -- Précision de l'arme. C'est la dispersion des tirs, comme dans CS:GO.
SWEP.Primary.ClipSize = 30 -- Nombre de munitions dans un chargeur.
SWEP.Primary.Delay = 0.08 -- Délai entre deux tirs. Détermine la cadence de tir.
SWEP.Primary.DefaultClip = 30 -- Munitions données à l'apparition.
SWEP.Primary.Automatic = true -- Arme automatique ou semi-automatique ? true pour automatique, false pour semi-automatique.
SWEP.Primary.Ammo = "smg1" -- Type de munitions. Hors munitions personnalisées : pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound et AirboatGun.
-- pistol, buckshot et slam ricochent volontiers. AirboatGun convient pour des plombs de fusil à pompe légers et perforants

SWEP.Secondary.ClipSize = -1 -- Munitions du tir secondaire. Cette arme n'a pas de tir secondaire, donc -1
SWEP.Secondary.DefaultClip = -1 -- Munitions du tir secondaire données à l'apparition.
SWEP.Secondary.Automatic = false -- Tir secondaire automatique ou semi-automatique.
SWEP.Secondary.Ammo = "none" -- Type de munitions du tir secondaire. Sans tir secondaire, laissez "none".

SWEP.IronSightsPos = Vector(-6.6, -15, 2.6) -- Position de l'arme pendant la visée.
SWEP.IronSightsAng = Vector(2.6, 0.02, 0) -- Angle de l'arme pendant la visée.

SWEP.MultiMode = true

