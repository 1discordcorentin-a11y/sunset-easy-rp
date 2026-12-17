-- oink.industries
-- lua source: addons/opti_gms_zone/lua/autorun/sh_customzones.lua
// Multiple Customizable Zone Areas
// The Commander

local tblSharedFolders = {}

tblSharedFolders[1] = "customzones/"

//Table for client folders
local tblClientFolders = {}

tblClientFolders[1] = "customzones/client/"

//Table for server folders
local tblServerFolders = {}
//tblServerFolders[1] = "customzones/server"																																																																																																																						86621894

if SERVER then
	local tblTotalFolder = {}
	table.Add(tblTotalFolder, tblSharedFolders)
	table.Add(tblTotalFolder, tblClientFolders)
	table.Add(tblTotalFolder, tblServerFolders)
	for _, path in pairs(tblTotalFolder) do
		for _, file in pairs(file.Find(path .. "*.lua", "LUA")) do
			if table.HasValue(tblClientFolders, path) or table.HasValue(tblSharedFolders, path) then
				AddCSLuaFile(path .. file)
			end
			if table.HasValue(tblSharedFolders, path) or table.HasValue(tblServerFolders, path)  then
				include(path .. file)
			end
		end
	end
end

if !SERVER then
	local tblTotalFolder = {}
	table.Add(tblTotalFolder, tblSharedFolders)
	table.Add(tblTotalFolder, tblClientFolders)
	for _, path in pairs(tblTotalFolder) do
		for _, file in pairs(file.Find(path .. "*.lua", "LUA")) do
			include(path .. file)
		end
	end
end
