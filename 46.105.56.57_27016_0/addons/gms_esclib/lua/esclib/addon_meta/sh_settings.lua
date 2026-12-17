-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/addon_meta/sh_settings.lua
-- esclib Addon Settings
-- Settings management for addons

local esclib = esclib
local ADDON_META = esclib.ADDON_META

---Get variable value
---@param varid string
---@return any
function ADDON_META:GetVar(varid)
    return self.data.shared_vars[varid] or self.data.vars[varid]
end

---Set variable value
---@param varid string
---@param value any
---@return boolean
function ADDON_META:SetVar(varid, value)
    self.data.vars[varid] = value
    self:SyncVars(-1) -- vars -> settings
    self:SaveSettings()
    return true
end

---Get wrapped variable from settings
---@param tab string Tab name
---@param var string Variable name
---@return any
function ADDON_META:GetWrappedVar(tab, var)
    if not self.data.settings[tab] then return end
    return self.data.settings[tab][var]
end

---Sync variables between vars and settings
-- Direction >= 0: settings -> vars
-- Direction < 0: vars -> settings
---@param direction number
function ADDON_META:SyncVars(direction)
    direction = direction or 0
    
    for tabname, tab_content in pairs(self.data.settings) do
        local vars = tab_content["vars"]
        for varid, var in pairs(vars) do
            if direction >= 0 then
                self.data.vars[varid] = var.value
            else
                tab_content["vars"][varid]["value"] = self.data.vars[varid]
            end
        end
    end
end

---Save settings to disk
function ADDON_META:SaveSettings()
    local dir_path = self.prefix .. self.info.uid .. self["sv_hash"]
    local file_name = dir_path .. "/" .. self.settings_filename
    local json_str = util.TableToJSON(self.data.vars or {})
    
    if not file.Exists(dir_path, "DATA") then
        file.CreateDir(dir_path)
    end
    
    if json_str then
        file.Write(file_name, json_str)
    end
end

---Load settings from disk
function ADDON_META:LoadSettings()
    local dir_path = self.prefix .. self.info.uid .. self["sv_hash"]
    local file_name = dir_path .. "/" .. self.settings_filename
    
    local content = file.Read(file_name, "DATA")
    if content then
        local vars = util.JSONToTable(content)
        
        if istable(vars) and not table.IsEmpty(vars) then
            -- Check customCheck for each var
            for name, val in pairs(vars) do
                for tab_name, content in pairs(self.data.settings) do
                    local var = self:GetWrappedVar(tab_name, name)
                    if not var then continue end
                    
                    local result = true
                    if var.customCheck then
                        result = var.customCheck(var, self)
                    end
                    
                    if not result then
                        vars[name] = nil
                    end
                end
            end
            
            table.Merge(self.data.vars, vars)
            self:SyncVars(-1) -- vars -> settings
            hook.Run(self.info.uid .. "_settings_changed", true, {})
        end
    end
end

---Register settings for addon
---@param settings table
function ADDON_META:RegisterSettings(settings)
    if not table.IsEmpty(self.data["settings"]) then return end
    
    self.data["settings"] = table.Copy(settings)
    self:SyncVars(1) -- Settings -> vars
    self.data["default_settings"] = table.Copy(self.data.vars)
    
    self:LoadSettings()
end

---Register server settings (used on client to display server settings)
---@param settings table
function ADDON_META:RegisterServerSettings(settings)
    if SERVER then
        self:RegisterSettings(settings)
    end
    
    if CLIENT then
        if not table.IsEmpty(self.data["server_settings"]) then return end
        
        self.data["server_settings"] = table.Copy(settings)
        
        for tab_name, tab_value in pairs(self.data["server_settings"]) do
            for var_name, var in pairs(tab_value["vars"] or {}) do
                self.data["server_default_settings"][var_name] = var.value
            end
        end
    end
end

---Replace current settings
---@param settings table
---@param dont_save boolean|nil
function ADDON_META:ReplaceSettings(settings, dont_save)
    table.Merge(self.data["settings"], settings)
    self:SyncVars(1)
    if not dont_save then
        self:SaveSettings()
    end
end

---Return settings to default values
function ADDON_META:ReturnSettingsToDefault()
    local dir_path = self.prefix .. self.info.uid .. self["sv_hash"]
    local file_name = dir_path .. "/" .. self.settings_filename
    
    if file.Exists(file_name, "DATA") then
        file.Delete(file_name)
    end
    
    self.data.vars = table.Copy(self.data["default_settings"])
    self:SyncVars(-1) -- vars -> settings
    
    if CLIENT then
        file_name = dir_path .. "/" .. self.other_settings_filename
        if file.Exists(file_name, "DATA") then
            file.Delete(file_name)
        end
        
        self:LoadLanguage()
        self:SetSkin(self.info.default_skin)
    end
    
    hook.Run(self.info.uid .. "_settings_changed", true, {})
end

---Load all addon data
function ADDON_META:LoadAll()
    self:LoadSettings()
    self:LoadLanguage()
    if CLIENT then
        self:LoadCustomSkin()
        self:LoadCurrentSkin()
    end
end


