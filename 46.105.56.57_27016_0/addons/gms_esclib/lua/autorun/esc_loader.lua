-- oink.industries
-- lua source: addons/gms_esclib/lua/autorun/esc_loader.lua
-- esclib - Bootstrap Loader

esclib = esclib or {}
esclib.Materials = esclib.Materials or {}

local epath = "esclib/"

if SERVER then
    MsgC(Color(5, 255, 197), "@ esclib [Loading started]\n\n")
    resource.AddWorkshop("2907780011")
end

-- Load loader module
if SERVER then
    include(epath .. "core/sh_loader.lua")
    AddCSLuaFile(epath .. "core/sh_loader.lua")
else
    include(epath .. "core/sh_loader.lua")
end

local function LoadEsclib()
    timer.Simple(0, function()
        local L = esclib.loader
        L.basePath = epath
        
        -- Resources
        L:Resource("resource/fonts/geist.ttf")
        L:MaterialFolder("materials/esclib", true, false)
        
        -- Core utils (must be first - contains colors, SafeMerge, etc.)
        L:Shared("core/sh_utils.lua")
        
        -- Modules
        L:Shared("modules/default/sh_files.lua")
        L:Shared("modules/default/sh_print.lua")
        L:Shared("modules/default/sh_text.lua")
        L:Shared("modules/default/sh_utf8.lua")
        L:Server("modules/default/sv_netcooldown.lua")
        L:Client("modules/default/cl_fonts.lua")
        L:Client("modules/default/cl_draw.lua")
        
        -- Third-party
        L:Shared("modules/thirdparty/sh_isql.lua")
        L:Shared("modules/thirdparty/sh_message_pack.lua")
        L:Shared("modules/thirdparty/sh_netstream.lua")
        L:Client("modules/thirdparty/cl_rndx.lua")
        L:Client("modules/thirdparty/cl_masks.lua")
        
        -- Addon system
        L:Shared("addon_meta/sh_addon_meta.lua")
        L:Shared("addon_meta/sh_settings.lua")
        L:Shared("addon_meta/sh_languages.lua")
        L:Client("addon_meta/cl_skins.lua")
        L:Client("addon_meta/cl_network.lua")
        
        -- UI
        L:Client("ui/cl_panel_extensions.lua")
        L:Client("ui/cl_windows.lua")
        L:Client("ui/cl_choice_menu.lua")
        L:ClientFolder("ui/vgui", false)
        
        -- Settings
        L:Server("ui/settings_menu/sv_settings_server.lua")
        L:Shared("ui/settings_menu/sh_settings_typemeta.lua")
        L:SharedFolder("ui/settings_menu/types", false)
        L:Client("ui/settings_menu/cl_settings_default_tabs.lua")
        L:Client("ui/settings_menu/cl_settings_menu.lua")
        L:Shared("ui/settings_menu/sh_settings_wrapper.lua")
        
        -- Config
        L:Shared("!config/sh_config.lua")
        L:Client("!config/cl_theme.lua")
        L:Shared("!config/sh_languages.lua")
        
        if SERVER then
            MsgC(Color(30, 235, 157), "\n@ esclib [Loading finished]\n")
            MsgC(Color(30, 235, 157), "\nLoading dependent addons...\n")
        end
        
        hook.Run("esclib_loaded", esclib)
        L:LoadAllAddons()
    end)
    
    -- Context menu button
    hook.Add("ContextMenuCreated", "esclib.context_button", function()
        list.Set("DesktopWindows", "esclib", {
            title = "ESettings",
            icon = "materials/esclib/esclib_logo.png",
            init = function()
                RunConsoleCommand("esettings")
            end
        })
    end)
end

LoadEsclib()

concommand.Add("esclib_restart", function()
    LoadEsclib()
end)

