-- oink.industries
-- lua source: addons/opti_gms_zone/lua/customzones/config.lua
// Multiple Customizable Zone Areas
// The Commander

// Custom Zones Config file, most of this should be self explanatory. If you are not sure on something don't change it!

print ("Loaded Custom Zones Config")
CS = CS or {}

CS.version = 2.0 -- Script Version "Do not change this value or bad things will happen"

CS.teleport = true -- If this is set to true players will be teleported back to spawn instead of being pushed back if they try to enter VIP/ADMIN zones.

CS.vip = { "superadmin", "vipor", "vipdiamond", "viplegendary" } -- Add or edit these groups to match your own donator/vip groups.
CS.viptext = ( "Ceci est une zones VIP, Pour devenir VIP aller dans F4 et l'onglet a gauche Boutique." ) -- Text displayed to players in chat that are not VIP.

CS.admin = { "superadmin", "gerant", "admin", "modo"  } -- Add or edit these groups to match your own admin/moderator groups.
CS.admintext = ( "ZONE ADMIN QU'EST CE QUE TU FAIS LA ?????" ) -- Text displayed to players in chat that are not Admin/Moderators.

CS.zonedisplaytime = 5 -- The amount of time the zone name is displayed on screen.
CS.middletextshadow = color_black -- The shadow colour of the middle text, really should be no reason to change it from black.																																																																																																																													86621894

-- ===============================
-- Badge "SAFEZONE" (zones avec l'option "Disable Weapons")
-- ===============================
-- Petit badge affiche en bas de l'ecran quand le joueur est dans une zone ou
-- les armes sont desactivees.
CS.safezone = {
	Enabled = true,                -- false = ne pas afficher le badge
	Text    = "SAFEZONE",          -- titre du badge
	SubText = "Armes interdites",   -- petit sous-titre (mettre "" pour le cacher)
	-- Position : automatique, en bas a droite juste au-dessus du compteur de munitions
	-- (voir client/cl_zones.lua). Sans arme a munitions en main : dans le coin bas-droit.
}

-- Armes TOUJOURS autorisees dans les zones "Disable Weapons" (par classe).
-- Permet de continuer a build / au staff d'attraper un cheater. Ajoute/retire
-- des classes selon tes besoins (mets la classe en cle, = true).
CS.noweapons_whitelist = {
	["weapon_physgun"]    = true, -- Physgun
	["gmod_tool"]         = true, -- Toolgun
	["weapon_physcannon"] = true, -- Gravity gun
	["keys"]              = true, -- Cles DarkRP
	["itemstore_pickup"]  = true, -- Ramassage d'items
	["gmod_camera"]       = true, -- Camera
	["weapon_sunset_iphone"] = true, -- Telephone (ouverture + photos)
	["weapon_sunseteasy_lance"] = true, -- Lance a incendie des pompiers (eteindre un feu)
	["weapon_rpt_handcuff"] = true, -- Menottes de police (menotter / escorter)
	["cityworker_pliers"]  = true, -- Agent d'entretien : pince electrique (probleme electrique)
	["cityworker_shovel"]  = true, -- Agent d'entretien : pelle (gravats)
	["cityworker_wrench"]  = true, -- Agent d'entretien : cle (fuite / bouche d'incendie)
}
