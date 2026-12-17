-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/ammo.lua
--[[---------------------------------------------------------------------------
Types de munitions
---------------------------------------------------------------------------
Boîtes de munitions achetables dans le menu F4.

Ajoutez vos munitions personnalisées dans ce fichier. Voici la syntaxe :
DarkRP.createAmmoType("typeDeMunition", {
    name = "Nom des munitions",
    model = "Modèle",
    price = 1234,
    amountGiven = 5678,
    customCheck = function(ply) return ply:IsAdmin()
})

typeDeMunition : le nom de la munition reconnu par Garry's Mod.
   Dans le shared.lua de votre SWEP, il se trouve à côté de
   SWEP.Primary.Ammo = "NOM DE LA MUNITION"
   ou
   SWEP.Secondary.Ammo = "NOM DE LA MUNITION"
   Les munitions par défaut de GMod sont listées ici : https://wiki.facepunch.com/gmod/Default_Ammo_Types

name : le nom que vous voulez donner aux munitions. Libre.

model : le modèle des munitions dans le menu F4.

price : le prix des munitions.

amountGiven : le nombre de balles données à chaque achat.

customCheck : (Facultatif ! Avancé !) une fonction Lua qui décide qui peut acheter ces munitions.
    Même principe que le customCheck des métiers et des cargaisons.
    Paramètres :
        ply : le joueur qui essaie d'acheter les munitions

Exemples ci-dessous !

Munitions de pistolet. Utilisées par le P228, le Desert Eagle et tous les autres pistolets.
Cet exemple se distingue des trois suivants par l'utilisation du « custom check ».
Exemple 1 :

DarkRP.createAmmoType("pistol", {
    name = "Munitions de pistolet",
    model = "models/Items/BoxSRounds.mdl",
    price = 30,
    amountGiven = 24,
    customCheck = function(ply) return
        table.HasValue({TEAM_EX_CONNORKENWAY}, ply:Team())
    end,
    CustomCheckFailMsg = "Ces munitions sont réservées à Connor !",
})

Cartouches, pour les fusils à pompe
Exemple 2 :

DarkRP.createAmmoType("buckshot", {
    name = "Munitions de fusil à pompe",
    model = "models/Items/BoxBuckshot.mdl",
    price = 50,
    amountGiven = 8
})

Munitions de fusil, en général pour les fusils d'assaut
Exemple 3 :

DarkRP.createAmmoType("ar2", {
    name = "Munitions de fusil",
    model = "models/Items/BoxMRounds.mdl",
    price = 80,
    amountGiven = 30
})

Munitions de SMG, en général pour les petites armes automatiques légères.
Exemple 4 :
DarkRP.createAmmoType("smg1", {
    name = "Munitions de SMG",
    model = "models/Items/BoxMRounds.mdl",
    price = 20,
    amountGiven = 30
})

Ajoutez les nouveaux types de munitions sous la ligne suivante !
---------------------------------------------------------------------------]]

