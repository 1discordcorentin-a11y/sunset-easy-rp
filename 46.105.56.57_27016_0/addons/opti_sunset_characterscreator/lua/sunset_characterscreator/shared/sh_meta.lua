-- oink.industries
-- lua source: addons/opti_sunset_characterscreator/lua/sunset_characterscreator/shared/sh_meta.lua
local PLAYER = FindMetaTable("Player")

-- Get the current player character
function PLAYER:GetCurrentChar()
    return self:GetNWInt("SCC:CharId", 0)
end
