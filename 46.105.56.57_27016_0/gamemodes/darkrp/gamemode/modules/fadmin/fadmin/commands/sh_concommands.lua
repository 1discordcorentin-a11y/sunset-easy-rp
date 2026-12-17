-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/fadmin/fadmin/commands/sh_concommands.lua
FAdmin.Commands = {}
FAdmin.Commands.List = {}

function FAdmin.Commands.AddCommand(name, callback, ...)
    FAdmin.Commands.List[string.lower(name)] = {callback = callback, ExtraArgs = {...}}
end

