-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/core/sh_utils.lua
local esclib = esclib

esclib.util = esclib.util or {}

local floor = math.floor
local ceil = math.ceil
local max = math.max
local min = math.min
local abs = math.abs
local clamp = math.Clamp
local table_Copy = table.Copy

-----------------------
-- BASE INITIALIZATION
-----------------------

-- Screen dimensions (cached)
if CLIENT then
    esclib.scrw = ScrW()
    esclib.scrh = ScrH()
    
    hook.Add("OnScreenSizeChanged", "esclib.onscreenchange", function()
        esclib.scrw = ScrW()
        esclib.scrh = ScrH()
    end)
end

-- Common colors
esclib.white = Color(255, 255, 255)
esclib.red = Color(255, 0, 0)
esclib.green = Color(0, 255, 0)
esclib.blue = Color(0, 0, 255)
esclib.black = Color(0, 0, 0)
esclib.shadow = Color(30, 30, 33, 200)
esclib.transparent = Color(0, 0, 0, 0)

---Get cached material by name
---@param name string
---@return IMaterial
function esclib:GetMaterial(name)
    return esclib.Materials[name] or Material("error")
end

---Server hash for unique file paths per server
function esclib:GetServerHash()
    if SERVER then return "" end
    return GetGlobalString("esclib.serveruid", "")
end

-----------------------
-- TABLE UTILITIES --
-----------------------

---Safe table merge with cycle detection
---@param table1 table
---@param table2 table
function esclib:SafeMerge(table1, table2)
    local visited = {}
    local function mergeRecursive(t1, t2)
        if visited[t1] or visited[t2] then return end
        visited[t1], visited[t2] = true, true
        for key, value in pairs(t2) do
            if type(value) == "table" then
                -- Only merge if t1[key] is also a table, otherwise overwrite
                if type(t1[key]) ~= "table" then
                    t1[key] = {}
                end
                mergeRecursive(t1[key], value)
            else
                t1[key] = value
            end
        end
    end
    return mergeRecursive(table1, table2)
end

---Deep compare two tables for equality
---@param table1 table
---@param table2 table
---@return boolean
function esclib.util.tablesAreEqual(table1, table2)
    if table1 == table2 then return true end
    if type(table1) ~= type(table2) then return false end
    
    for k, v in pairs(table1) do
        if type(v) ~= type(table2[k]) then return false end
        if type(v) == "table" and type(table2[k]) == "table" then
            if not esclib.util.tablesAreEqual(v, table2[k]) then
                return false
            end
        elseif table2[k] ~= v then
            return false
        end
    end
    
    for k in pairs(table2) do
        if table1[k] == nil then
            return false
        end
    end
    
    return true
end

---Compare two values (supports tables)
---@param var1 any
---@param var2 any
---@return boolean
function esclib.util:IsValuesEqual(var1, var2)
    if type(var1) ~= type(var2) then return false end
    if type(var1) == "table" and type(var2) == "table" then 
        return esclib.util.tablesAreEqual(var1, var2) 
    end
    return var1 == var2
end

-----------------------
-- STRING UTILITIES --
-----------------------

---Capitalize first letter of string
---@param str string
---@return string
function esclib.util.Capitalize(str)
    return (str:gsub("^%l", string.upper))
end

---Truncate string to max length with ellipsis
---@param str string
---@param maxLength number
---@return string
function esclib.util:TruncateStr(str, maxLength)
    if #str > maxLength then 
        str = str:sub(1, maxLength - 3) .. "..." 
    end
    return str
end

-- Restricted filesystem characters
esclib.restricted_chars = {
    ["\\"] = true, ["/"] = true, [":"] = true, ["*"] = true,
    ["?"] = true, ['"'] = true, ["'"] = true, ["<"] = true,
    [">"] = true, ["|"] = true, ["CON"] = true, ["PRN"] = true,
    ["AUX"] = true, ["NUL"] = true, ["COM"] = true, ["LPT"] = true,
}

---Check if string contains restricted filesystem character
---@param strs string
---@return boolean
function esclib.util:IsRestrictedChar(strs)
    return esclib.restricted_chars[strs or ""]
end

-----------------------
-- NUMBER UTILITIES --
-----------------------

---Round number to nearest integer
---@param x number
---@return number
function esclib.util:Round(x)
    return x >= 0 and floor(x + 0.5) or ceil(x - 0.5)
end

---Format number with limit display
---@param number number
---@param min_val number
---@param max_val number
---@param str_format string|nil
---@return string|number
function esclib.util:NumberLimit(number, min_val, max_val, str_format)
    local res = number
    if number >= max_val then
        res = string.format(str_format or "%d+", max_val - 1)
    elseif number < min_val then
        res = string.format(str_format or "<%d", min_val)
    end
    return res
end

-----------------------
-- COLOR UTILITIES --
-----------------------

---Convert hex color to Color object
---@param hex string
---@param alpha number|nil
---@return Color
function esclib.util:HexToColor(hex, alpha)
    hex = hex:gsub("#", "")
    return Color(
        tonumber("0x" .. hex:sub(1, 2)), 
        tonumber("0x" .. hex:sub(3, 4)), 
        tonumber("0x" .. hex:sub(5, 6)), 
        alpha or 255
    )
end

---Calculate mean of multiple colors
---@vararg Color
---@return Color
function esclib.util:ColorMean(...)
    local values = {...}
    local count = #values
    if count < 1 then return end
    
    local r, g, b, a = 0, 0, 0, 0
    for _, v in ipairs(values) do
        r = r + v.r
        g = g + v.g
        b = b + v.b
        a = a + v.a
    end
    
    return Color(r / count, g / count, b / count, a / count)
end

---Lerp between two colors (mutates 'from')
---@param frac number
---@param from Color
---@param to Color
---@param fast_alpha boolean|nil
---@return Color
function esclib.util:ColorLerp(frac, from, to, fast_alpha)
    from.r = Lerp(frac, from.r, to.r)
    from.g = Lerp(frac, from.g, to.g)
    from.b = Lerp(frac, from.b, to.b)
    from.a = Lerp(fast_alpha and 1 or frac, from.a, to.a)
    return from
end

---Lerp between two colors (creates copy)
---@param frac number
---@param from Color
---@param to Color
---@param fast_alpha boolean|nil
---@return Color
function esclib.util:ColorLerpCP(frac, from, to, fast_alpha)
    local new_clr = table_Copy(from)
    self:ColorLerp(frac, new_clr, to, fast_alpha)
    return new_clr
end

---Adjust color brightness
---@param clr Color
---@param amount number|table
---@return Color
function esclib.util:ColorAdjust(clr, amount)
    amount = amount or 50
    local new_clr = table_Copy(clr)
    if not istable(amount) then
        new_clr.r = clamp(clr.r + amount, 0, 255)
        new_clr.g = clamp(clr.g + amount, 0, 255)
        new_clr.b = clamp(clr.b + amount, 0, 255)
        new_clr.a = clr.a
    else
        for k, v in pairs(amount) do
            new_clr[k] = clamp(clr[k] + v, 0, 255)
        end
    end
    return new_clr
end

---Set specific color components
---@param clr Color
---@param replacers table
---@return Color
function esclib.util:ColorSet(clr, replacers)
    local new_clr = table_Copy(clr)
    for k, v in pairs(replacers) do
        new_clr[k] = v
    end
    return new_clr
end

---Calculate color difference
---@param clr1 Color
---@param clr2 Color
---@return number
function esclib.util:ColorDiff(clr1, clr2)
    assert(IsColor(clr1), "'clr1' must be color")
    assert(IsColor(clr2), "'clr2' must be color")
    
    local dif = abs(clr1.r - clr2.r)
    dif = dif + abs(clr1.g - clr2.g)
    dif = dif + abs(clr1.b - clr2.b)
    dif = dif + abs(clr1.a - clr2.a)
    
    return dif
end

-----------------------
-- TIME UTILITIES --
-----------------------

---Format time to nice string
---@param time number
---@param bHours boolean|nil
---@param bMinutes boolean|nil
---@param bSeconds boolean|nil
---@param bMilliseconds boolean|nil
---@param try_language string|nil
---@return string
function esclib.util:NiceTime(time, bHours, bMinutes, bSeconds, bMilliseconds, try_language)
    local formatted = string.FormattedTime(time)
    local result = ""
    
    local hours, bHours = formatted.h, ((bHours == nil) or bHours)
    local minutes, bMinutes = formatted.m, ((bMinutes == nil) or bMinutes)
    local seconds, bSeconds = formatted.s, ((bSeconds == nil) or bSeconds)
    local milliseconds, bMilliseconds = formatted.ms, (bMilliseconds)
    
    if not bHours then minutes = minutes + (hours * 60) end
    if not bHours and not bMinutes then seconds = seconds + (minutes * 60) end
    if not bHours and not bMinutes and not bSeconds then milliseconds = milliseconds + (seconds * 1000) end
    
    if bHours then
        result = result .. string.format("%d%s ", hours, esclib.addon:Translate("char_hours", try_language))
    end
    if bMinutes then
        result = result .. string.format("%d%s ", minutes, esclib.addon:Translate("char_minutes", try_language))
    end
    if bSeconds then
        result = result .. string.format("%d%s ", seconds, esclib.addon:Translate("char_seconds", try_language))
    end
    if bMilliseconds then
        result = result .. string.format("%d%s ", milliseconds, esclib.addon:Translate("char_milliseconds", try_language))
    end
    
    return result
end

-----------------------
-- ACCESSOR HELPER --
-----------------------

---Create accessor functions for a table field
---@param tbl table
---@param key string
---@param name string
---@param default_val any
---@param lua_type string|function|nil
---@param on_change function|nil
function esclib.accessor(tbl, key, name, default_val, lua_type, on_change)
    local function checktype(val, lua_type)
        if isfunction(lua_type) then
            if not lua_type(val) then
                error("Customcheck failed. Maybe wrong lua type provided?")
            end
        elseif type(val) ~= lua_type then
            error("Wrong lua type or value is empty [type(val) = " .. type(val) .. " lua_type = " .. lua_type)
        end
    end
    
    if lua_type and default_val ~= nil then
        checktype(default_val, lua_type)
    end
    tbl[key] = default_val
    
    local set_name = string.format("Set%s", name)
    local get_name = string.format("Get%s", name)
    
    tbl[set_name] = function(self, val)
        if lua_type and val ~= nil then
            checktype(val, lua_type)
        end
        if on_change and isfunction(on_change) then
            on_change(self, val)
        end
        self[key] = val
        return self
    end
    
    tbl[get_name] = function(self)
        return self[key]
    end
end

-----------------------
-- CLIENT UTILITIES --
-----------------------
if CLIENT then
    ---Get text color based on background brightness
    ---@param bgCol Color
    ---@param col_white Color
    ---@param col_black Color
    ---@param switch_value number|nil
    ---@return Color
    function esclib.util:TextOnBG(bgCol, col_white, col_black, switch_value)
        switch_value = switch_value or 150
        return (((bgCol.r + bgCol.g + bgCol.b) / 3 >= switch_value) and col_white or col_black)
    end
    
    ---Get text size
    ---@param txt string
    ---@param font string
    ---@return table
    function esclib.util.GetTextSize(txt, font)
        surface.SetFont(font)
        local x, y = surface.GetTextSize(txt)
        return {w = x, h = y}
    end
    
    ---Get text size (returns w, h)
    ---@param txt string
    ---@param font string
    ---@return number, number
    function esclib.util:TextSize(txt, font)
        surface.SetFont(font)
        return surface.GetTextSize(txt)
    end
    
    ---Cut text to fit width (fast)
    ---@param text string
    ---@param font string
    ---@param maxw number
    ---@param add_symbol string|nil
    ---@return string
    function esclib.util:TextCut(text, font, maxw, add_symbol)
        if not text then return end
        add_symbol = add_symbol or ""
        
        local textw, texth = self:TextSize(text, font)
        if textw <= maxw then return text end
        
        local len = string.len(text)
        local to_cut = math.Clamp(ceil((textw - maxw) / (textw / len)), 0, len)
        
        return string.sub(text, 1, len - to_cut) .. add_symbol
    end
    
    ---Cut text to fit width (accurate)
    ---@param text string
    ---@param font string
    ---@param maxw number
    ---@param add_symbol string|nil
    ---@return string
    function esclib.util:TextCutAccurate(text, font, maxw, add_symbol)
        if not text then return end
        add_symbol = add_symbol or ""
        
        local textw_max = self:TextSize(text, font)
        if textw_max <= maxw then return text end
        
        local text_cutted = text
        for i = string.len(text), 1, -1 do
            text_cutted = string.sub(text, 1, i)
            local textw = self:TextSize(text_cutted, font)
            if textw <= maxw then
                break
            end
        end
        
        return text_cutted .. add_symbol
    end
    
    ---Precache arc for drawing
    function esclib.util.PrecacheArc(cx, cy, radius, thickness, startang, endang, roughness, rote)
        local triarc = {}
        local deg2rad = math.pi / 180
        rote = rote or 0
        
        startang = startang or 0
        endang = endang or 0
        local bClockwise = (startang < endang)
        startang = startang + rote
        endang = endang + rote
        
        if bClockwise then
            local temp = startang
            startang = endang
            endang = temp
        elseif startang > endang then
            local temp = startang
            startang = endang
            endang = temp
        end
        
        local roughness = max(roughness or 1, 1)
        local step = roughness
        if bClockwise then
            step = abs(roughness) * -1
        end
        
        local inner = {}
        local r = radius - thickness
        for deg = startang, endang, step do
            local rad = deg2rad * deg
            table.insert(inner, {
                x = cx + (math.cos(rad) * r),
                y = cy + (math.sin(rad) * r)
            })
        end
        
        local outer = {}
        for deg = startang, endang, step do
            local rad = deg2rad * deg
            table.insert(outer, {
                x = cx + (math.cos(rad) * radius),
                y = cy + (math.sin(rad) * radius)
            })
        end
        
        for tri = 1, #inner * 2 do
            local p1, p2, p3
            p1 = outer[floor(tri / 2) + 1]
            p3 = inner[floor((tri + 1) / 2) + 1]
            if tri % 2 == 0 then
                p2 = outer[floor((tri + 1) / 2)]
            else
                p2 = inner[floor((tri + 1) / 2)]
            end
            table.insert(triarc, {p1, p2, p3})
        end
        
        return triarc
    end
    
    ---Precache rounded polygon
    function esclib.util:PrecacheRoundedPoly(x, y, w, h, radius, cornerPoints)
        local poly = {}
        local function addCorner(centerX, centerY, startAngle)
            for i = 0, cornerPoints do
                local angle = math.rad(startAngle + (90 / cornerPoints) * i)
                table.insert(poly, {
                    x = centerX + math.cos(angle) * radius,
                    y = centerY + math.sin(angle) * radius
                })
            end
        end
        
        addCorner(x + radius, y + radius, 180)
        addCorner(x + w - radius, y + radius, 270)
        addCorner(x + w - radius, y + h - radius, 0)
        addCorner(x + radius, y + h - radius, 90)
        
        return poly
    end
    
    ---Precache ambilight effect
    function esclib.util:PrecacheAmbilight(rounding, colors, speed, radius_multiplier, initial_angle)
        local Ambilight = {}
        Ambilight.__index = Ambilight
        esclib.accessor(Ambilight, "poly", "Poly", nil, "table")
        esclib.accessor(Ambilight, "rounding", "Rounding", rounding or 8, "number")
        esclib.accessor(Ambilight, "speed", "Speed", speed or 2, "number")
        esclib.accessor(Ambilight, "radius_multiplier", "RadiusMultiplier", radius_multiplier or 1, "number")
        esclib.accessor(Ambilight, "initial_angle", "InitialAngle", initial_angle or 0, "number")
        esclib.accessor(Ambilight, "colors", "Colors", colors or {
            Color(255, 215, 130),
            Color(0, 255, 136),
            Color(82, 82, 255),
            Color(255, 102, 82)
        }, "table", function(self, val)
            self.colors_count = #val
        end)
        
        local allowed_modes = {["trigonometric"] = true, ["border"] = true}
        esclib.accessor(Ambilight, "mode", "Mode", "trigonometric", function(val) return allowed_modes[val] end)
        
        function Ambilight.DrawMask(self, x, y, w, h)
            draw.RoundedBox(self.rounding, x, y, w, h, color_white)
        end
        
        local grad_mat = esclib:GetMaterial("radial_gradient.png")
        function Ambilight.DrawContent(self, x, y, w, h)
            local time = CurTime() * self.speed
            local radius = max(w, h) * self.radius_multiplier
            
            if self.mode == "border" then
                for i = 1, self.colors_count do
                    local pos = ((i - 1) / self.colors_count + time * 0.15) % 1
                    local mx, my = x + w * 0.5, y + h * 0.5
                    
                    if pos < 0.25 then
                        mx = x + w * (pos * 4)
                        my = y
                    elseif pos < 0.5 then
                        mx = x + w
                        my = y + h * ((pos - 0.25) * 4)
                    elseif pos < 0.75 then
                        mx = x + w * (1 - (pos - 0.5) * 4)
                        my = y + h
                    else
                        mx = x
                        my = y + h * (1 - (pos - 0.75) * 4)
                    end
                    
                    esclib.draw:MaterialCentered(mx, my, radius, self.colors[i], grad_mat)
                end
            else
                for i = 1, self.colors_count do
                    local angle = self.initial_angle + time + math.pi * 2 * (i - 1) / self.colors_count
                    local mx = x + w * 0.5 + math.cos(angle) * w * 0.5
                    local my = y + h * 0.5 + math.sin(angle) * h * 0.5
                    
                    esclib.draw:MaterialCentered(mx, my, radius, self.colors[i], grad_mat)
                end
            end
            
            if isfunction(self.OnDraw) then
                self:OnDraw(x, y, w, h)
            end
        end
        
        function Ambilight:GeneratePoly(x, y, w, h)
            return esclib.util:PrecacheRoundedPoly(x, y, w, h, self.rounding, esclib:AdaptiveSize(8))
        end
        
        function Ambilight:UpdatePoly()
            self.poly = nil
        end
        
        function Ambilight:SetDrawBlur(do_draw, pnl)
            if not IsValid(pnl) then return end
            self.draw_blur = do_draw
            self.blur_pnl = pnl
        end
        
        function Ambilight:Draw(x, y, w, h)
            esclib.masks.Start()
            if self.draw_blur and IsValid(self.blur_pnl) then
                esclib.masks.DrawBlur(self.blur_pnl)
            end
            self.DrawContent(self, x, y, w, h)
            esclib.masks.Source()
            self.DrawMask(self, x, y, w, h)
            esclib.masks.End()
        end
        
        local instance = {}
        setmetatable(instance, Ambilight)
        instance.poly = nil
        instance.colors_count = #instance.colors
        
        return instance
    end
end


