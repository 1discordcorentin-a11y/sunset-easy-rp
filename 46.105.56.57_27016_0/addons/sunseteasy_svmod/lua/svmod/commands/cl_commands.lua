-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/commands/cl_commands.lua
local commands = {
	["!Vcmod"] = true,
	["!vcmod"] = true,
	["/Vcmod"] = true,
	["/vcmod"] = true
}

hook.Add("OnPlayerChat", "SV_OpenMenu", function(ply, text)
	if commands[text] then
		if ply == LocalPlayer() then
			RunConsoleCommand("vcmod")
		end

		return true
	end
end)
