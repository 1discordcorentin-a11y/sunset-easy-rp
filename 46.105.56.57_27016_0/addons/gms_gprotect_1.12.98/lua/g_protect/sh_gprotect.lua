-- oink.industries
-- lua source: addons/gms_gprotect_1.12.98/lua/g_protect/sh_gprotect.lua
gProtect = gProtect or {}
gProtect.language = gProtect.language or {}

gProtect.PropClasses = {
	["prop_physics"] = true,
	["prop_physics_multiplayer"] = true,
	["prop_static"] = true
}

-- SUNSET PERF 26/10/2026 : CPPIGetOwner passe par ici pour chaque entite. Sans
-- proprietaire (gPOwner vide : portes, props de la map...) ou avec un proprietaire
-- deconnecte, l'original reparcourait tous les joueurs a CHAQUE appel. Les boucles
-- ents.GetAll() + CPPIGetOwner (FPP a la deconnexion, jail, police, AFK, ban)
-- faisaient ~5000 x 94 appels SteamID() : 85-103 ms de gel mesures en prod a
-- 94 joueurs. Une absence ne refait la table SteamID -> joueur qu'une fois par
-- tick (ou si un joueur est arrive entre-temps) ; meme resultat.
local cachedSID = {}
local iBuiltTick, iBuiltCount = -1, -1

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : gP:EntInfo (HUDPaint) 61 Ko/s. En visant une entite
-- sans proprietaire connecte (map, monde), la reconstruction tournait a chaque tick et creait 2 tables
-- (~6 Ko a 90 joueurs : la table SteamID -> joueur et la liste player.GetAll). La table est maintenant
-- videe sur place et les joueurs parcourus avec player.Iterator (meme liste, meme ordre) : meme contenu.
local function rebuildSIDs()
	for k in pairs(cachedSID) do cachedSID[k] = nil end
	for k,v in player.Iterator() do
		if !IsValid(v) then continue end
		local sid = v:SteamID()
		if !cachedSID[sid] then cachedSID[sid] = v end -- le premier trouve, comme l'original
	end
	iBuiltTick, iBuiltCount = engine.TickCount(), player.GetCount()
end

local function getBySteamID(sid)
	if cachedSID[sid] and IsValid(cachedSID[sid]) then return cachedSID[sid] end
	if iBuiltTick == engine.TickCount() and iBuiltCount == player.GetCount() then return end

	rebuildSIDs()
	if cachedSID[sid] and IsValid(cachedSID[sid]) then return cachedSID[sid] end
end

gProtect.GetOwner = function(ent)
	if !IsValid(ent) then return end
	
	local result = ent.gPOwner or ""
	local foundply = getBySteamID(result)
	
	foundply = !isstring(foundply) and (IsValid(foundply) and foundply:IsPlayer() and foundply) or foundply

	return (foundply and foundply) or nil
end

gProtect.GetOwnerString = function(ent)
	return IsValid(ent) and ent.gPOwner or ""
end

gProtect.HasPermission = function(ply, perm)
	local usergroup, result = ply:GetUserGroup(), false

	if gProtect.config.Permissions[perm][usergroup] then return true end

	if CAMI and isfunction(CAMI.PlayerHasAccess) then
		if CAMI.PlayerHasAccess(ply, perm, function(cbResult)
			result = cbResult
		end) then
			return true
		end
	end

	return result
end

gProtect.HandlePermissions = function(ply, ent, permission)
	if (!IsValid(ent) and !ent:IsWorld()) or !IsValid(ply) or !ply:IsPlayer() then return false end

	local owner = gProtect.GetOwner(ent)
	local weapon = permission and permission or IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() or "weapon_physgun"
	local ownsid = isstring(owner) and owner or IsValid(owner) and owner:SteamID() or ""

	if gProtect.IsBuddyWithOwner(ent, ply, weapon) then
		return true
	end
	
	if ent:IsWorld() then return nil end

	if gProtect.TouchPermission then
		local touchtbl = (owner and IsValid(owner) and owner:IsPlayer()) and (gProtect.PropClasses[ent:GetClass()] and gProtect.TouchPermission["targetPlayerOwnedProps"] or gProtect.TouchPermission["targetPlayerOwned"]) or gProtect.TouchPermission["targetWorld"]

		if touchtbl and touchtbl[weapon] then
			touchtbl = touchtbl[weapon]
		end

		if !touchtbl then return false end

		if touchtbl and touchtbl["*"] or touchtbl[ply:GetUserGroup()] then return true end
	end
	
	return false, true
end

gProtect.IsBuddyWithOwner = function(ent, ply, permission)
    local owner = gProtect.GetOwner(ent)

    if !owner then return false end

    if ply == owner then return true end

    local ownsid = isstring(owner) and owner or IsValid(owner) and owner:SteamID()

    if !ownsid then return false end
    
    if gProtect.TouchPermission[ownsid] and gProtect.TouchPermission[ownsid][permission] and istable(gProtect.TouchPermission[ownsid][permission]) and gProtect.TouchPermission[ownsid][permission][ply:SteamID()] then
        return true
    end
end

local cfg = SERVER and gProtect.getConfig(nil, "physgunsettings") or {}

hook.Add("PhysgunPickup", "gP:PhysgunPickupLogic", function(ply, ent, norun)
	if SERVER and !cfg.enabled then return nil end
	if TCF and TCF.Config and ent:GetClass() == "cocaine_cooking_pot" and IsValid( ent:GetParent() ) then return nil end --- Compatibilty with the cocaine factory.

	if ent:IsPlayer() then return nil end

	if SERVER then
		local servercheck = gProtect.HandlePhysgunPermission(ply, ent)
		if isbool(servercheck) then
			local result = false
		
			if servercheck then result = nil end

			return result
		end
	end
	
	return gProtect.HandlePermissions(ply, ent, "weapon_physgun")
end )

hook.Add("gP:ConfigUpdated", "gP:UpdatePhysgunSH", function(updated)
	if updated ~= "physgunsettings" or CLIENT then return end
	cfg = gProtect.getConfig(nil, "physgunsettings")
end)

local function registerPerm(name)
	if CAMI and isfunction(CAMI.RegisterPrivilege) then CAMI.RegisterPrivilege({Name = name, hasAccess = false, callback = function() end}) end
end

registerPerm("gProtect_Settings")
registerPerm("gProtect_StaffNotifications")
registerPerm("gProtect_DashboardAccess")
