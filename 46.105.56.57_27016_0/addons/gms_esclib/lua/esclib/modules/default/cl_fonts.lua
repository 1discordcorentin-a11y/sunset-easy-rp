-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/modules/default/cl_fonts.lua
-- esclib Font Manager Module

local esclib = esclib
local floor = math.floor
local ceil = math.ceil
local max = math.max
local round = math.Round

--------------------
-- FONT MANAGER --
--------------------
esclib.fonts = esclib.fonts or {}
esclib.fonts.heights = esclib.fonts.heights or {}
esclib.fonts.list = esclib.fonts.list or {}
esclib.fonts.prefix = "es_"
esclib.fonts.default = "Tahoma"
esclib.fonts.curname = "newfont"
esclib.fonts.adaptives = esclib.fonts.adaptives or {}

local defaultfont = esclib.fonts.default

---Create new font
---@param file_fontname string
---@param fontname string
---@param size number|nil
---@param weight number|nil
---@param fontdata table|nil
---@return string
function esclib.fonts:CreateNew(file_fontname, fontname, size, weight, fontdata)
    size = size or 15
    weight = weight or 500
    if fontdata then
        size = fontdata.size or size
        weight = fontdata.weight or weight
    end
    
    local target_fontname = self.prefix .. fontname .. "_" .. size .. "_" .. weight
    
    local target_fontdata = {
        font = file_fontname,
        size = size,
        weight = weight,
        extended = true
    }
    
    if fontdata then
        esclib:SafeMerge(target_fontdata, fontdata, true)
    end
    
    if not self.list[target_fontname] then
        surface.CreateFont(target_fontname, target_fontdata)
        esclib.fonts.heights[target_fontname] = draw.GetFontHeight(target_fontname)
        self.list[target_fontname] = true
    end
    
    return target_fontname
end

---Get or create font
---@param size number
---@param weight number
---@param fontdata table|nil
---@return string
function esclib:Font(size, weight, fontdata)
    local target_fontname = self.fonts.prefix .. self.fonts.curname .. "_" .. size .. "_" .. weight
    
    if self.fonts.list[target_fontname] ~= nil then
        return target_fontname
    end
    
    return self.fonts:CreateNew(self.fonts.default, self.fonts.curname, size, weight, fontdata)
end

---Calculate adaptive size based on screen height
---@param base_size number
---@param screen_size number|nil
---@return number
function esclib:AdaptiveSize(base_size, screen_size)
    base_size = base_size or 18
    local base_scrh = screen_size or 1080
    local dif = (esclib.scrh or base_scrh) / base_scrh
    return base_size * dif
end

---Calculate rounded adaptive size
---@param base_size number
---@param screen_size number|nil
---@return number
function esclib:AdaptiveSizeRound(base_size, screen_size)
    return round(self:AdaptiveSize(base_size, screen_size))
end

---Register adaptive font
---@param name string
---@return string|nil
function esclib:RegisterAdaptiveFont(name)
    esclib.fonts.adaptives[name] = {
        ["prefix"] = self.fonts.prefix,
        ["cur_name"] = self.fonts.curname,
        ["file_font"] = self.fonts.default,
    }
    return name
end

local function localRound(x)
    return x >= 0 and floor(x + 0.5) or ceil(x - 0.5)
end

---Get or create adaptive font
---@param name string
---@param base_size number
---@param weight number
---@param fontdata table|nil
---@return string|nil
function esclib:AdaptiveFont(name, base_size, weight, fontdata)
    local adaptive = esclib.fonts.adaptives[name]
    if not adaptive then return end
    
    local size = max(localRound(self:AdaptiveSize(base_size)), 1)
    
    local target_fontname = adaptive["prefix"] .. adaptive["cur_name"] .. "_" .. size .. "_" .. weight
    if self.fonts.list[target_fontname] ~= nil then
        return target_fontname
    end
    self.fonts:CreateNew(adaptive["file_font"], adaptive["cur_name"], size, weight, fontdata)
    
    return target_fontname
end

---Get all fonts
---@return table
function esclib.fonts:GetAll()
    return self.list
end

---Set current font name
---@param name string
function esclib:SetFontName(name)
    self.fonts.curname = isstring(name) and name or "newfont"
end

---Set default font
---@param name string
function esclib:SetFont(name)
    self.fonts.default = isstring(name) and name or defaultfont
end

---Reset font to default
function esclib:ResetFont()
    self.fonts.default = defaultfont
end

---Set font prefix
---@param name string
function esclib:SetFontPrefix(name)
    self.fonts.prefix = isstring(name) and name or defaultfont
end

-- Console command to list fonts
concommand.Add("esclib_getfonts", function()
    local fonts = table.GetKeys(esclib.fonts:GetAll())
    if #fonts ~= 0 then
        PrintTable(fonts)
    else
        print("No fonts.")
    end
end)

-------------
-- FONTS --
-------------
esclib:SetFontName("esclib")
esclib:SetFont("Geist")
esclib:RegisterAdaptiveFont("esclib")


