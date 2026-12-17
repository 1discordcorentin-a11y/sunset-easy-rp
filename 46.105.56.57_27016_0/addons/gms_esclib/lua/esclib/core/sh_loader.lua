-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/core/sh_loader.lua
local esclib = esclib

local server_clr = Color(136, 221, 255)
local client_clr = Color(255, 221, 102)
local title_clr = Color(88, 209, 187)
local success_clr = Color(13, 255, 51)

---@class Loader
local LOADER = {}
LOADER.__index = LOADER

function LOADER:Print(...)
    MsgC(success_clr, "[•] ", color_white, ...)
    MsgC("\n")
end

---Include client-side file
---@param path string
function LOADER:Client(path)
    if CLIENT then
        include(self.basePath .. path)
    end
    if SERVER then
        self:Print(client_clr, "[CL] ", color_white, self.basePath .. path)
        AddCSLuaFile(self.basePath .. path)
    end
end

---Include server-side file
---@param path string
function LOADER:Server(path)
    if SERVER then
        self:Print(server_clr, "[SV] ", color_white, self.basePath .. path)
        include(self.basePath .. path)
    end
end

---Include shared file (both client and server)
---@param path string
function LOADER:Shared(path)
    self:Server(path)
    self:Client(path)
end

---Include folder of client files
---@param name string
---@param recurse boolean|nil
function LOADER:ClientFolder(name, recurse)
    local files, folders = file.Find(self.basePath .. name .. "/*", "LUA")
    for _, fname in ipairs(files) do
        self:Client(name .. "/" .. fname)
    end
    if recurse then
        for _, fname in ipairs(folders) do
            self:ClientFolder(name .. "/" .. fname, recurse)
        end
    end
end

---Include folder of server files
---@param name string
---@param recurse boolean|nil
function LOADER:ServerFolder(name, recurse)
    local files, folders = file.Find(self.basePath .. name .. "/*", "LUA")
    for _, fname in ipairs(files) do
        self:Server(name .. "/" .. fname)
    end
    if recurse then
        for _, fname in ipairs(folders) do
            self:ServerFolder(name .. "/" .. fname, recurse)
        end
    end
end

---Include folder of shared files
---@param name string
---@param recurse boolean|nil
function LOADER:SharedFolder(name, recurse)
    local files, folders = file.Find(self.basePath .. name .. "/*", "LUA")
    for _, fname in ipairs(files) do
        self:Shared(name .. "/" .. fname)
    end
    if recurse then
        for _, fname in ipairs(folders) do
            self:SharedFolder(name .. "/" .. fname, recurse)
        end
    end
end

---Auto-load files based on prefix convention (sh_, cl_, sv_)
---@param path string Relative path from basePath
---@param recurse boolean|nil Whether to recurse into subfolders
function LOADER:AutoLoad(path, recurse)
    local fullPath = self.basePath .. path
    local files, folders = file.Find(fullPath .. "/*", "LUA")
    
    -- Sort files for consistent load order
    table.sort(files)
    
    for _, fname in ipairs(files) do
        local filePath = path .. "/" .. fname
        if string.StartsWith(fname, "cl_") then
            self:Client(filePath)
        elseif string.StartsWith(fname, "sv_") then
            self:Server(filePath)
        else -- sh_ or no prefix = shared
            self:Shared(filePath)
        end
    end
    
    if recurse then
        table.sort(folders)
        for _, folder in ipairs(folders) do
            self:AutoLoad(path .. "/" .. folder, recurse)
        end
    end
end

---Add resource file for download
---@param fullpath string
function LOADER:Resource(fullpath)
    if SERVER then
        self:Print(server_clr, "[Resource] ", color_white, fullpath)
        resource.AddFile(fullpath)
    end
end

---Add folder of resources
---@param fullpath string
---@param recurse boolean|nil
function LOADER:ResourceFolder(fullpath, recurse)
    local files, folders = file.Find(fullpath .. "/*", "GAME")
    for _, fname in ipairs(files) do
        self:Resource(fullpath .. "/" .. fname)
    end
    if recurse then
        for _, fname in ipairs(folders) do
            self:ResourceFolder(fullpath .. "/" .. fname, recurse)
        end
    end
end

---Load and cache material
---@param fullpath string
---@param name string|nil Optional name for cache
---@param download boolean|nil Whether to add for download
---@return IMaterial
function LOADER:Material(fullpath, name, download)
    if SERVER and download then
        self:Print(server_clr, "[Material] ", color_white, fullpath)
        resource.AddFile(fullpath)
    end
    
    local mat = Material(fullpath, "smooth")
    if name then
        self.Materials[name] = mat
    else
        table.insert(self.Materials, mat)
    end
    return mat
end

---Load folder of materials
---@param fullpath string
---@param recurse boolean|nil
---@param download boolean|nil
function LOADER:MaterialFolder(fullpath, recurse, download)
    local files, folders = file.Find(fullpath .. "/*", "GAME")
    for _, fname in ipairs(files) do
        self:Material(fullpath .. "/" .. fname, fname, download)
    end
    if recurse then
        for _, fname in ipairs(folders) do
            self:MaterialFolder(fullpath .. "/" .. fname, recurse, download)
        end
    end
end

---Get all loaded materials
---@return table
function LOADER:GetMaterials()
    return self.Materials or {}
end

-- Main loader singleton (inherits LOADER methods)
esclib.loader = esclib.loader or {}
esclib.loader.addons = esclib.loader.addons or {}
esclib.loader.basePath = esclib.loader.basePath or ""
esclib.loader.Materials = esclib.Materials
setmetatable(esclib.loader, {__index = LOADER})

---Create a new addon loader instance
---@param uid string Unique identifier for the addon
---@param path string|function Base path for the addon files, or callback function
---@param callback function|nil Callback function after loading
function esclib.loader:New(uid, path, callback)
    if not uid then return end
    
    -- Handle optional path param
    if isfunction(path) then
        callback = path
        path = ""
    end
    
    local addon_loader = {
        basePath = path,
        Materials = {},
        finished = false,
        Load = function(self)
            self.finished = false
            if callback then callback(self) end
            self.finished = true
        end
    }
    
    setmetatable(addon_loader, LOADER)
    self.addons[uid] = addon_loader
    return addon_loader
end

---Load all registered addons
function esclib.loader:LoadAllAddons()
    for uid, addon in pairs(self.addons) do
        if SERVER then MsgC(title_clr, "\n[" .. uid .. "] Loading started...\n") end
        if hook.Run("esclib.should_load_addon", uid, addon) ~= nil then continue end
        addon:Load()
        if SERVER then MsgC(title_clr, "[" .. uid .. "] Loading finished!\n") end
    end
end

---Check if addon is loaded
---@param addon_name string
---@return boolean
function esclib.loader:IsLoaded(addon_name)
    if self.addons[addon_name] then
        return self.addons[addon_name].finished
    end
    return false
end

-- Backwards compatibility alias
esclib.ownloader = esclib.loader

-- Legacy function aliases for ownloader compatibility
function esclib.loader:IncludeClient(path)
    self:Client(path)
end

function esclib.loader:IncludeServer(path)
    self:Server(path)
end

function esclib.loader:IncludeShared(path)
    self:Shared(path)
end

function esclib.loader:ClAddFolder(name, recurse)
    self:ClientFolder(name, recurse)
end

function esclib.loader:SvAddFolder(name, recurse)
    self:ServerFolder(name, recurse)
end

function esclib.loader:ShAddFolder(name, recurse)
    self:SharedFolder(name, recurse)
end

function esclib.loader:ResourceAddFile(path)
    self:Resource(path)
end

function esclib.loader:ResourceAddFolder(name, recurse)
    self:ResourceFolder(name, recurse)
end

function esclib.loader:MaterialAddFolder(name, recurse, download)
    self:MaterialFolder(name, recurse, download)
end

-- Set base path for legacy ownloader calls
esclib.loader.basePath = "esclib/"
esclib.loader.Materials = esclib.Materials

------------------------------
-- MATERIAL DOWNLOADER (CL) --
------------------------------
if CLIENT then
    local DOWNLOAD_PATH = "esclib_download"
    esclib.WebImageCache = esclib.WebImageCache or {}
    
    function esclib:DownloadMaterial(url, file_path, file_name, on_succ, on_err, retry_count)
        if not url then return end
        
        if esclib.WebImageCache[url] then
            if esclib.WebImageCache[url]:IsError() then
                if on_err then on_err("Material isn't loaded properly. Maybe broken?") end
                return false
            end
            if on_succ then on_succ(esclib.WebImageCache[url]) end
            return true
        end
        
        local folder = DOWNLOAD_PATH .. "/" .. file_path
        local path = folder .. "/" .. file_name
        esclib.file:MakeDirectoriesIfNotExists(folder)
        local data_path = "data/" .. path
        
        if file.Exists(path, "DATA") then
            esclib.WebImageCache[url] = Material(data_path, "smooth")
            if on_succ then on_succ(esclib.WebImageCache[url]) end
        else
            http.Fetch(url, function(img)
                if img == nil or string.find(string.lower(img), "<!doctype html>", 1, true) then
                    if on_err then on_err("Bad url or not found image on it.") end
                    return
                end
                
                file.Write(path, img)
                esclib.WebImageCache[url] = Material(data_path, "smooth")
                if esclib.WebImageCache[url]:IsError() then
                    if on_err then on_err("Downloaded material is broken.") end
                    file.Delete(path)
                    return false
                end
                if on_succ then on_succ(esclib.WebImageCache[url]) end
            end, function(errMsg)
                if retry_count and retry_count > 0 then
                    esclib:DownloadMaterial(url, file_path, file_name, on_succ, on_err, retry_count - 1)
                else
                    if on_err then on_err("Failed to download - " .. (errMsg or "")) end
                end
            end)
        end
    end
    
    function esclib:ClearDownloadCache(path)
        path = path or ""
        if path ~= "" then path = "/" .. path end
        esclib.file:RemoveFolder(DOWNLOAD_PATH .. path)
        table.Empty(esclib.WebImageCache)
    end
    
    concommand.Add("esclib_clear_cache", function()
        esclib:ClearDownloadCache()
    end)
end


