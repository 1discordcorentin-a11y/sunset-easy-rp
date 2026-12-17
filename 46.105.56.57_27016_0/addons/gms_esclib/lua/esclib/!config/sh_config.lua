-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/!config/sh_config.lua
--------------------------
--# Addon registration #--
--------------------------
esclib.addon = esclib:Addon("esclib")
esclib.addon:SetName("esclib")
esclib.addon:SetBranch("release")
esclib.addon:SetVersion("3.0.0")
esclib.addon:SetDescription("Brain for addons.")
esclib.addon:SetSortOrder(999) --go to the end)
esclib.addon:SetColor(Color(255,53,73))
if CLIENT then
	esclib.addon:SetThumbnail(esclib:GetMaterial("esclib_logo.png"))
end

--------------------------
esclib.config = esclib.config or {}
esclib.config.AdminAccess = esclib.config.AdminAccess or {}
function esclib:ChangeAdminAccess(user_group,access)
	self.config.AdminAccess[user_group] = access
end
function esclib:HasAdminAccess(ply)
	local ug = esclib:GetUserGroup(ply)
	return (ug == "superadmin") or self.config.AdminAccess[ug]
end

-----------------------
--# CLIENT SETTINGS #--
-----------------------
local settings = esclib:InitSettings("esclib", "client")

local tab = settings:AddTab("general")
tab:SetNameTranslateKey("tab_general")

tab:AddVar("drawblur", "bool")
:SetNameTranslateKey("s_drawblur_name")
:SetValue(true)

tab:AddVar("animtime", "float")
:SetNameTranslateKey("s_animationspeed_name")
:SetValue(0.15)
:SetMin(0.01)
:SetMax(3)

settings:End()



-----------------------
--# SERVER SETTINGS #--
-----------------------
local settings = esclib:InitSettings("esclib", "server")

local tab = settings:AddTab("general")
tab:SetNameTranslateKey("tab_general")

tab:AddVar("debug", "bool")
:SetNameTranslateKey("s_debug_name")
:SetValue(false)
:SetShared(true)

settings:End()
