-- oink.industries
-- lua source: addons/opti_wks_workshoplua/lua/autorun/client/cl_textscreen_logger.lua
net.Receive( "TextScreenLoggerLog", function()
    local logString = net.ReadString()
    print( logString )
end )

