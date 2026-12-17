-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/addon_meta/sh_addon_meta.lua
-- esclib Addon Meta
-- Base ADDON_META class with core functionality

local esclib = esclib

-- Addons registry
esclib.addons = esclib.addons or {}

---Get all registered addons
---@return table
function esclib:GetAddons()
    return self.addons
end

---Get addon by UID
---@param uid string
---@return table|nil
function esclib:GetAddon(uid)
    return self.addons[uid]
end

---Check if addon exists
---@param uid string
---@return boolean
function esclib:HasAddon(uid)
    return self.addons[uid] ~= nil
end

---Check if running TTT gamemode
---@return boolean
function esclib:IsTTT()
    return engine.ActiveGamemode() == 'terrortown'
end

---Get user group (wrapper for customization)
---@param ply Player
---@return string
function esclib:GetUserGroup(ply)
    return ply:GetUserGroup()
end

---Write compressed table to net message
---@param to_send table
---@param bits number|nil
function esclib:NetWriteCompressedTable(to_send, bits)
    bits = bits or 16
    local c_json = util.Compress(util.TableToJSON(to_send))
    local jsbytes = #c_json
    net.WriteUInt(jsbytes, bits)
    net.WriteData(c_json, jsbytes)
end

---Read compressed table from net message
---@param bits number|nil
---@param pretty boolean|nil
---@return table
function esclib:NetReadCompressedTable(bits, pretty)
    bits = bits or 16
    local bytes = net.ReadUInt(bits)
    local c_json = net.ReadData(bytes)
    c_json = util.Decompress(c_json) or "{}"
    c_json = util.JSONToTable(c_json, pretty)
    return c_json
end

-----------------
-- SKIN BASE --
-----------------
local skin_base = {}
skin_base["default"] = {}
skin_base["default"].roundsize = 8
skin_base["default"].colors = {}
skin_base["default"].colors.default = {
    red = Color(252, 29, 59),
    green = Color(30, 215, 96),
    blue = Color(30, 33, 250),
    white = Color(255, 255, 255),
    black = Color(13, 13, 13),
    orange = Color(255, 117, 23),
    shadow = Color(0, 0, 0, 255),
}

esclib.skin_base = skin_base

------------------
-- ADDON META --
------------------
local ADDON_META = {}
ADDON_META.__index = ADDON_META

-- File paths
ADDON_META["settings_filename"] = "settings.json"
ADDON_META["custom_skin_filename"] = "custom_skin.json"
ADDON_META["other_settings_filename"] = "other_settings.json"
ADDON_META["prefix"] = CLIENT and "cl_" or "sv_"
ADDON_META["sv_hash"] = ""

function ADDON_META:GetName()
    return self.info.name
end

function ADDON_META:GetDescription()
    return self.info.description
end

function ADDON_META:GetSortOrder()
    return self.info.sort_order
end

function ADDON_META:GetColor()
    return self.info.color
end

function ADDON_META:GetBranch()
    return self.info.branch
end

function ADDON_META:GetVersion()
    return self.info.version
end

function ADDON_META:SetName(newname)
    self.info.name = newname
end

function ADDON_META:SetBranch(branch)
    self.info.branch = branch
end

function ADDON_META:SetVersion(newversion)
    self.info.version = newversion
end

function ADDON_META:SetDescription(newdesc)
    self.info.description = newdesc
end

function ADDON_META:SetSortOrder(order)
    self.info.sort_order = order
end

function ADDON_META:SetColor(newclr)
    if not IsColor(newclr) then return end
    self.info.color = newclr
end

function ADDON_META:GetFilePath()
    return self.prefix .. self.info.uid .. self["sv_hash"]
end

-- Format message with addon colors
local function formatMessage(self, ...)
    local t_clr = color_white
    return {t_clr, "[", self:GetColor(), self:GetName(), t_clr, "]: ", ...}
end

---Print message to console with addon prefix
function ADDON_META:Print(...)
    local msg = formatMessage(self, ...)
    MsgC(unpack(msg))
    MsgC("\n")
end

---Print message to chat
---@param recievers Player|table|nil Players to send to (nil = local on client)
function ADDON_META:ChatPrint(recievers, ...)
    local args = {...}
    
    if CLIENT and recievers then
        table.insert(args, 1, recievers)
    end
    
    local msg = formatMessage(self, unpack(args))
    
    if CLIENT then
        chat.AddText(unpack(msg))
    else
        if not istable(recievers) then
            recievers = {recievers}
        end
        
        for _, receiver in ipairs(recievers) do
            if IsValid(receiver) and receiver:IsPlayer() then
                receiver:EsclibChatPrint(unpack(msg))
            end
        end
    end
end

-- Export ADDON_META
esclib.ADDON_META = ADDON_META

---Create or get addon instance
---@param str_addon string Addon UID
---@return table Addon instance
function esclib:Addon(str_addon)
    if not isstring(str_addon) then return end
    str_addon = string.lower(str_addon)
    
    -- Return existing addon
    if self.addons[str_addon] then
        if not table.IsEmpty(self.addons[str_addon]) then
            setmetatable(self.addons[str_addon], ADDON_META)
            return self.addons[str_addon]
        end
    end
    
    -- Create new addon
    local addon = {}
    addon.info = {
        ["uid"] = str_addon,
        ["name"] = str_addon,
        ["version"] = "1.0",
        ["color"] = Color(255, 255, 255),
        ["description"] = "No description.",
        ["sort_order"] = 0,
    }
    addon.data = {
        settings = {},
        settings_tabs = {},
        vars = {},
        languages = {},
        shared_vars = {},
        default_settings = {},
    }
    
    if CLIENT then
        addon.data.skins = {}
        addon.data.server_settings = {}
        addon.data.server_default_settings = {}
        addon.data.server_vars = {}
    end
    
    setmetatable(addon, ADDON_META)
    addon["sv_hash"] = esclib:GetServerHash()
    
    self.addons[str_addon] = addon
    return addon
end

