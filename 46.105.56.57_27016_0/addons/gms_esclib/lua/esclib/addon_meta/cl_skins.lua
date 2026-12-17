-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/addon_meta/cl_skins.lua
-- esclib Addon Skins (Client)
-- Skin management for addons

local esclib = esclib
local ADDON_META = esclib.ADDON_META
local skin_base = esclib.skin_base

---Set addon thumbnail
---@param newmat IMaterial
function ADDON_META:SetThumbnail(newmat)
    if type(newmat) ~= "IMaterial" then return end
    self.info.thumbnail = newmat
end

---Get addon thumbnail
---@return IMaterial|nil
function ADDON_META:GetThumbnail()
    return self.info.thumbnail
end

---Register skin for addon
---@param skin_name string
---@param skin_data table
function ADDON_META:RegisterSkin(skin_name, skin_data)
    if not isstring(skin_name) then 
        error("Invalid Skin Name (Name must be a string) - " .. tostring(skin_name)) 
    end
    if not istable(skin_data) then 
        error("Invalid Skin Data (Must be a table) - " .. tostring(skin_name)) 
    end
    
    skin_name = string.lower(skin_name)
    skin_data = table.Copy(skin_data or {})
    local base_skin = table.Copy(skin_base["default"])
    
    skin_data["roundsize"] = base_skin.roundsize or 8
    for clr_name, clr in pairs(base_skin["colors"] or {}) do
        skin_data["colors"][clr_name] = clr
    end
    
    -- If exists, update and run hook
    if self.data.skins[skin_name] then
        self.data.skins[skin_name] = skin_data
        hook.Run(self.info.uid .. "_skin_changed", skin_name)
        return
    end
    
    self.data.skins[skin_name] = skin_data
end

---Set current skin
---@param skin_name string
---@return boolean
function ADDON_META:SetSkin(skin_name)
    if not skin_name then return false end
    if not isstring(skin_name) then skin_name = tostring(skin_name) end
    skin_name = string.lower(skin_name)
    
    if self.data.skins[skin_name] then
        self.info.active_skin = skin_name
        hook.Run(self.info.uid .. "_skin_changed", skin_name)
        return true
    end
    return false
end

---Set default skin
---@param skin_name string
function ADDON_META:SetDefaultSkin(skin_name)
    if not skin_name then return false end
    if not isstring(skin_name) then skin_name = tostring(skin_name) end
    
    if self.data.skins[skin_name] then
        self.info.default_skin = skin_name
        -- Set initial skin if not already set by server
        if not self.info.active_skin then
            self.info.active_skin = self.info.default_skin
            -- Initialize custom skin from default
            if not self.data.skins["skin_custom"] then
                self.data.skins["skin_custom"] = table.Copy(self.data.skins[self.info.default_skin])
            end
        end
    end
end

---Get skin by name
---@param skin_name string
---@return table|nil
function ADDON_META:GetSkinByName(skin_name)
    if not skin_name then return false end
    if not isstring(skin_name) then skin_name = tostring(skin_name) end
    return self.data.skins[skin_name]
end

---Get current active skin
---@return table
function ADDON_META:GetCurrentSkin()
    return self.data.skins[self.info.active_skin]
end

---Get current skin colors
---@return table
function ADDON_META:GetColors()
    return self:GetCurrentSkin()["colors"]
end

---Save current skin (handled by server, kept for compatibility)
function ADDON_META:SaveCurrentSkin()
    -- Skin is now saved on server globally
end

---Load current skin (server will override)
function ADDON_META:LoadCurrentSkin()
    -- Skin is loaded from server, no local override
end

---Save custom skin (handled by server, kept for compatibility)
function ADDON_META:SaveCustomSkin()
    -- Custom skin is now saved on server globally
end

---Reset custom skin to default
function ADDON_META:ReturnCustomSkinToDefault()
    local custom_skin = table.Copy(self.data.skins[self.info.default_skin])
    self.data.skins["skin_custom"] = custom_skin
    self:SetSkin("skin_custom")
end

---Load custom skin (server will override)
function ADDON_META:LoadCustomSkin()
    -- Custom skin is loaded from server
    if not self.data.skins["skin_custom"] then
        local custom_skin = table.Copy(self.data.skins[self.info.default_skin])
        self.data.skins["skin_custom"] = custom_skin
    end
end

---Download material from URL
---@param url string
---@param on_succ function
---@param on_err function
---@param retry_count number|nil
---@param additional_path string|nil
function ADDON_META:DownloadMaterial(url, on_succ, on_err, retry_count, additional_path)
    if not url then error("URL is empty") end
    local path = self.info.uid
    if additional_path then
        path = path .. "/" .. additional_path
    end
    local filename = util.SHA1(url) .. ".png"
    esclib:DownloadMaterial(url, path, filename, on_succ, on_err, retry_count)
end

---Clear download cache
---@param additional_path string|nil
function ADDON_META:ClearDownloadCache(additional_path)
    local path = self.info.uid
    if additional_path then
        path = path .. "/" .. additional_path
    end
    esclib:ClearDownloadCache(path)
end

---Print skin to console (for copying)
---@param skin_name string
function ADDON_META:PrintSkin(skin_name)
    skin_name = skin_name or ""
    
    local skin = self.data.skins[skin_name]
    if not skin then return end
    
    local function recurse_print_skin(add, tbl)
        if not tbl then
            tbl = add
            add = ""
        end
        add = add or ""
        
        for k, v in pairs(tbl) do
            if istable(v) then
                if ((v["r"]) and (v["g"]) and (v["b"]) and (v["a"])) then
                    MsgC((string.len(add) < 1) and "skin." or "")
                    MsgC(add .. '' .. k .. ' = ')
                    MsgC(Color(v.r, v.g, v.b, v.a), string.format('Color(%d, %d, %d', v.r, v.g, v.b) .. (v.a ~= 255 and ("," .. v.a) or '') .. ")")
                    MsgC((string.len(add) < 1) and "" or ",")
                else
                    MsgC(add .. '["' .. k .. '"] = {\n')
                    recurse_print_skin("\t" .. add, v)
                    MsgC(add .. "}" .. ((string.len(add) < 1) and "" or ","))
                end
            else
                MsgC("skin.")
                if type(v) == "string" then
                    MsgC(add .. '' .. k .. ' = "' .. v .. '"')
                else
                    MsgC(add .. '' .. k .. ' = ' .. tostring(v) .. "")
                end
                MsgC((string.len(add) < 1) and "" or ",")
            end
            MsgC("\n")
        end
    end
    
    MsgC("local skin = {}\n")
    MsgC("skin")
    recurse_print_skin(skin)
    MsgC('\nesclib.addon:RegisterSkin("' .. string.lower(skin.name) .. '_new", skin) --Or any other addon\n')
end

---Get all custom tabs
---@return table
function ADDON_META:GetAllCustomTabs()
    return self.data["settings_tabs"]
end

---Add settings tab
---@param uid string
---@param realm string "realm_Client" or "realm_Server"
---@param sort_order number|function
---@param func function|nil
function ADDON_META:AddSettingsTab(uid, realm, sort_order, func)
    func = func or sort_order
    if not realm or not sort_order or not func then return end
    
    local allowed_realms = {
        ["realm_Client"] = true,
        ["realm_Server"] = true,
    }
    
    if not allowed_realms[realm] then
        error("Invalid realm [" .. realm .. "] (Must be realm_Client or realm_Server)")
    end
    
    self.data["settings_tabs"][uid] = {
        name = uid,
        realm = realm,
        func = func,
        sortOrder = sort_order or 0,
    }
end

---Remove settings tab
---@param uid string
function ADDON_META:RemoveSettingsTab(uid)
    self.data["settings_tabs"][uid] = nil
end


