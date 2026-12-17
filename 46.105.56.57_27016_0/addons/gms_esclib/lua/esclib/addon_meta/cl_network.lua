-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/addon_meta/cl_network.lua
-- esclib Addon Network (Client)
-- Client-side network handlers for settings sync

local esclib = esclib
local ADDON_META = esclib.ADDON_META

---Request settings from server
function ADDON_META:RequestSettings()
    print("[" .. self.info.uid .. "] - Requesting settings from server")
    net.Start("esclib.RequestConfig")
    net.WriteString(self.info.uid)
    net.SendToServer()
end

-- Receive config from server
net.Receive("esclib.SendConfig", function(len)
    local addon_name = net.ReadString()
    local all_addons = esclib:GetAddons()
    if not all_addons[addon_name] then return end
    local addon = all_addons[addon_name]
    
    local bytes = net.ReadUInt(16)
    local c_json = net.ReadData(bytes)
    
    c_json = util.Decompress(c_json)
    if isstring(c_json) then
        print(string.format("[ESCLIB] [%s] Recieved config from server", addon_name or ""))
        c_json = util.JSONToTable(c_json)
        
        local vars = c_json["vars"]
        local lang = c_json["lang"]
        local skin = c_json["skin"]
        local custom_skin = c_json["cst_skin"]
        local shared_vars = c_json["shared_vars"]
        
        local changed_vars = {}
        
        -- Settings (client vars still load from local)
        if vars then
            for var_name, var_value in pairs(vars) do
                if addon.data.vars[var_name] ~= var_value then
                    addon.data.vars[var_name] = var_value
                    changed_vars[var_name] = var_value
                end
            end
            addon:SyncVars(-1) -- vars -> settings
            esclib:SafeMerge(addon.data["default_settings"], addon.data.vars, true)
            addon:LoadSettings()
        end
        
        -- Language (global, no local override)
        if lang then
            addon:SetLanguage(lang)
            addon.info.default_language = lang
        end
        
        -- Skin (global, no local override)
        if skin then
            addon:SetSkin(skin)
            addon.info.default_skin = skin
        end
        
        -- Custom skin (global, no local override)
        if custom_skin then
            addon.data.skins["skin_custom"] = addon.data.skins["skin_custom"] or {}
            esclib:SafeMerge(addon.data.skins["skin_custom"], custom_skin, true)
        end
        
        -- Shared settings from server
        if shared_vars then
            for var_name, var_value in pairs(shared_vars) do
                local orig_val = addon.data.shared_vars[var_name]
                if orig_val ~= var_value then
                    if orig_val ~= nil then 
                        changed_vars[var_name] = var_value 
                    end
                    addon.data.shared_vars[var_name] = var_value
                end
            end
        end
        
        hook.Run(addon.info.uid .. "_settings_changed", true, changed_vars)
    end
end)

---Send current settings to server as global defaults
function ADDON_META:CurrentSettingsToGlobal()
    local to_write = {}
    
    to_write["vars"] = self.data.vars
    to_write["lang"] = self:GetLanguage()
    to_write["skin"] = self.info.active_skin
    to_write["cst_skin"] = self.data.skins["skin_custom"]
    
    local c_json = util.TableToJSON(to_write)
    c_json = util.Compress(c_json)
    local bytes = #c_json
    
    local MAX_BYTES = 65535 -- 64k
    if bytes > MAX_BYTES then
        print("Error: Data size exceeds the maximum allowed limit.")
        return
    end
    
    net.Start("esclib.SendConfig")
    net.WriteString(self.info.uid)
    net.WriteUInt(bytes, 16)
    net.WriteData(c_json, bytes)
    net.SendToServer()
end

---Clear global config on server
function ADDON_META:ClearGlobalConfig()
    net.Start("esclib.ClearConfig")
    net.WriteString(self.info.uid)
    net.SendToServer()
end

---Request server settings (admin only)
---@param callback function|nil
function ADDON_META:RequestServerSettings(callback)
    if not esclib:HasAdminAccess(LocalPlayer()) then return end
    
    net.Start("esclib.RequestServerConfig")
    net.WriteString(self.info.uid)
    net.SendToServer()
    
    if callback and isfunction(callback) then
        local hook_name = self.info.name .. "_request_callback"
        hook.Remove("esclib.ServerConfigRecieved", hook_name)
        hook.Add("esclib.ServerConfigRecieved", hook_name, function()
            hook.Remove("esclib.ServerConfigRecieved", hook_name)
            callback(self)
        end)
    end
end

-- Receive server config
net.Receive("esclib.SendServerConfig", function(len)
    local addon_name = net.ReadString()
    local addon = esclib:GetAddon(addon_name or "")
    if addon == nil then return end
    
    local bytes = net.ReadUInt(16)
    local c_json = net.ReadData(bytes)
    c_json = util.Decompress(c_json)
    
    if not isstring(c_json) then return end
    
    c_json = util.JSONToTable(c_json)
    if istable(c_json) and not table.IsEmpty(c_json) then
        table.Empty(addon.data["server_vars"])
        addon.data["server_vars"] = c_json
    end
    hook.Run("esclib.ServerConfigRecieved")
end)


