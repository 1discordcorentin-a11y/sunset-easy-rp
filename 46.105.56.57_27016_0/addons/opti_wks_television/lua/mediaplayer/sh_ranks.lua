-- oink.industries
-- lua source: addons/opti_wks_television/lua/mediaplayer/sh_ranks.lua
--[[----------------------------------------------------------------------------
	MediaPlayer - Rangs & permissions

	⬇️  C'EST ICI QUE TU CONFIGURES TES RANGS  ⬇️
	Mets les noms EXACTS des usergroups de ton serveur (ULX / ServerGuard / ...).
	Ce fichier est partagé (serveur + client).
------------------------------------------------------------------------------]]

MediaPlayer.Ranks = MediaPlayer.Ranks or {}

-- Rangs STAFF/ADMIN : peuvent passer/supprimer les vidéos. Pour en AJOUTER, il leur faut le VIP (15/12/2026).
MediaPlayer.Ranks.Staff = {
	["superadmin"]       = true,
	["responsablestaff"] = true,
	["adminsnr"]         = true,
	["admin"]            = true,
	["adminjnr"]         = true,
	["chefmodo"]         = true,
	["supermodo"]        = true,
	["modosnr"]          = true,
	["modo"]             = true,
	["modojnr"]          = true,
	["modostg"]          = true,
}

-- Rangs VIP : peuvent AJOUTER des vidéos YouTube (et retirer LEURS propres
-- vidéos en file d'attente). Ils ne peuvent pas passer/supprimer celles des autres.
MediaPlayer.Ranks.VIP = {
	["viplegendary"] = true,
	["vipdiamond"]   = true,
	["vipor"]        = true,
}

-- Rangs "intouchables" : une vidéo mise par un de ces rangs ne peut être
-- passée/supprimée QUE par un autre rang de cette liste (ou par son auteur).
-- => Le staff "normal" ne peut pas passer la vidéo d'un superadmin.
MediaPlayer.Ranks.Protected = {
	["superadmin"] = true,
}

local function getGroup( ply )
	return IsValid(ply) and ply:GetUserGroup() or ""
end

---
-- Le joueur fait-il partie du staff (peut modérer la file) ?
--
function MediaPlayer.IsStaff( ply )
	if not IsValid(ply) then return false end
	if MediaPlayer.Ranks.Staff[ getGroup(ply) ] then return true end
	return ply:IsAdmin() -- filet de sécurité si le groupe n'est pas listé
end

---
-- Le joueur est-il VIP ?
--
function MediaPlayer.IsVIP( ply )
	if not IsValid(ply) then return false end
	-- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
	if SunsetVIP then return SunsetVIP.Dans(ply, MediaPlayer.Ranks.VIP) end
	return MediaPlayer.Ranks.VIP[ getGroup(ply) ] == true
end

---
-- Le joueur fait-il partie des rangs "intouchables" (superadmin) ?
--
function MediaPlayer.IsProtected( ply )
	if not IsValid(ply) then return false end
	if MediaPlayer.Ranks.Protected[ getGroup(ply) ] then return true end
	return ply:IsSuperAdmin()
end

---
-- Qui a le droit d'ajouter (demander) une vidéo ? -> VIP ou superadmin.
--
function MediaPlayer.PlayerCanRequest( ply )
	return MediaPlayer.IsProtected(ply) or MediaPlayer.IsVIP(ply)
end

---
-- Un joueur peut-il passer/supprimer CE média ?
-- Refusé si le média appartient à un rang "Protected" (superadmin) et que
-- l'acteur n'est ni son auteur, ni lui-même "Protected".
--
-- @param ply		Joueur qui tente l'action.
-- @param media	Objet média.
-- @return boolean
--
function MediaPlayer.CanModerateMedia( ply, media )
	if not (media and media.GetOwner) then return true end

	local owner = media:GetOwner()

	if IsValid(owner) and owner ~= ply and MediaPlayer.IsProtected(owner) then
		return MediaPlayer.IsProtected(ply)
	end

	return true
end

