-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/modules/default/cl_draw.lua
-- esclib Draw Module

local esclib = esclib

local Color = Color
local draw_SimpleText = draw.SimpleText
local surface_SetDrawColor = surface.SetDrawColor
local draw_NoTexture = draw.NoTexture
local surface_DrawPoly = surface.DrawPoly
local surface_SetMaterial = surface.SetMaterial
local surface_DrawTexturedRect = surface.DrawTexturedRect
local render_ClearStencil = render.ClearStencil
local render_SetStencilEnable = render.SetStencilEnable
local render_SetStencilWriteMask = render.SetStencilWriteMask
local render_SetStencilTestMask = render.SetStencilTestMask
local render_SetStencilFailOperation = render.SetStencilFailOperation
local render_SetStencilPassOperation = render.SetStencilPassOperation
local render_SetStencilZFailOperation = render.SetStencilZFailOperation
local render_SetStencilCompareFunction = render.SetStencilCompareFunction
local render_SetStencilReferenceValue = render.SetStencilReferenceValue
local surface_DrawTexturedRectRotated = surface.DrawTexturedRectRotated
local render_UpdateScreenEffectTexture = render.UpdateScreenEffectTexture
local render_SetScissorRect = render.SetScissorRect
local surface_DrawRect = surface.DrawRect
local surface_DrawTexturedRectUV = surface.DrawTexturedRectUV
local surface_DrawLine = surface.DrawLine
local draw_RoundedBox = draw.RoundedBox

esclib.draw = esclib.draw or {}

local clr_white = esclib.white
local clr_shadow = esclib.shadow

local sin = math.sin
local cos = math.cos
local rad = math.rad
local min = math.min
local floor = math.floor
local round = math.Round

local corner_mat = esclib:GetMaterial("corner8.png")
local circle_mat = esclib:GetMaterial("circle.png")
local half_circle_mat_l = esclib:GetMaterial("half_circle_l.png")
local half_circle_mat_r = esclib:GetMaterial("half_circle_r.png")
local new_half_circle_mat_l = esclib:GetMaterial("new_half_circle_l.png")
local new_half_circle_mat_r = esclib:GetMaterial("new_half_circle_r.png")
local radial_gradient_mat = esclib:GetMaterial("radial_gradient.png")

------------
-- TEXT --
------------
function esclib.draw:ShadowText(text, font, px, py, col, textax, textay, offset, clr)
    textax = textax or TEXT_ALIGN_LEFT
    textay = textay or TEXT_ALIGN_TOP
    offset = offset or 1
    
    draw_SimpleText(text, font, px + offset, py + offset, clr or clr_shadow, textax, textay)
    draw_SimpleText(text, font, px, py, col, textax, textay)
end

--------------
-- CIRCLE --
--------------
function esclib.draw:GenCircle(x, y, r, v)
    local circle = {}
    v = v or 360
    local angle = -rad(0)
    local esin, ecos = sin(angle), cos(angle)
    for i = 0, 360, 360 / v do
        local newang = rad(i)
        local newsin, newcos = sin(newang), cos(newang)
        
        local oldcos = newcos * r * ecos - newsin * r * esin + x
        newsin = newcos * r * esin + newsin * r * ecos + y
        newcos = oldcos
        
        circle[#circle + 1] = {x = newcos, y = newsin}
    end
    return circle
end

function esclib.draw:PolyCircle(x, y, r, col, v)
    local circle = self:GenCircle(x, y, r, v or 360)
    
    if circle and #circle > 0 then
        surface_SetDrawColor(col:Unpack())
        draw_NoTexture()
        surface_DrawPoly(circle)
    end
end

function esclib.draw:Circle(x, y, r, col)
    x = x - r
    y = y - r
    col = col or clr_white
    
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(circle_mat)
    surface_DrawTexturedRect(x, y, r * 2, r * 2)
end

-------------
-- OTHER --
-------------
function esclib.draw:Mask(func, drawfunc, inverse, reference, ...)
    if not reference then reference = 1 end
    
    render_ClearStencil()
    render_SetStencilEnable(true)
    
    render_SetStencilWriteMask(1)
    render_SetStencilTestMask(1)
    
    render_SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render_SetStencilPassOperation(inverse and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render_SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render_SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render_SetStencilReferenceValue(reference)
    
    func(...)
    
    if inverse then reference = reference - 1 end
    render_SetStencilFailOperation(inverse and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render_SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render_SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render_SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render_SetStencilReferenceValue(reference)
    
    drawfunc(...)
    
    render_SetStencilEnable(false)
    render_ClearStencil()
end

-----------------
-- MATERIALS --
-----------------
function esclib.draw:Material(x, y, w, h, col, mat)
    if not mat then return end
    col = col or color_white
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(mat)
    surface_DrawTexturedRect(x, y, w, h)
end

function esclib.draw:MaterialRotated(x, y, w, h, r, col, mat)
    if not mat then return end
    col = col or color_white
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(mat)
    surface_DrawTexturedRectRotated(x, y, w, h, r)
end

function esclib.draw:MaterialCentered(x, y, r, col, mat)
    self:Material(x - r, y - r, r * 2, r * 2, col, mat)
end

function esclib.draw:MaterialCenteredF(x, y, w, h, col, mat)
    self:Material(x - w * 0.5, y - h * 0.5, w, h, col, mat)
end

function esclib.draw:MaterialCenteredRotated(x, y, r, rot, col, mat)
    self:MaterialRotated(x, y, r * 2, r * 2, rot, col, mat)
end

function esclib.draw:MaterialCenteredShadowed(x, y, r, col, mat, offset, shadowcolor)
    offset = offset or 1
    shadowcolor = shadowcolor or clr_shadow
    self:Material(x - r + offset, y - r + offset, r * 2 + offset, r * 2 + offset, shadowcolor, mat)
    self:Material(x - r, y - r, r * 2, r * 2, col, mat)
end

function esclib.draw:MaterialEllipseCentered(x, y, width, height, col, mat)
    self:Material(x - width * 0.5, y - height * 0.5, width, height, col, mat)
end

function esclib.draw:SurfaceArc(arc, todraw)
    todraw = min(#arc, (todraw or math.huge))
    draw_NoTexture()
    for i = 1, todraw do
        surface_DrawPoly(arc[i])
    end
end

function esclib.draw:Arc(cx, cy, radius, thickness, startang, endang, roughness, color, bClockwise)
    surface_SetDrawColor(color.r, color.g, color.b, color.a)
    local arc = esclib.util.PrecacheArc(cx, cy, radius, thickness, startang, endang, roughness, bClockwise) or {}
    esclib.draw:SurfaceArc(arc)
end

local blur = Material("pp/blurscreen")
function esclib.draw:Blur(pnl, cycles, amount)
    local x, y = pnl:LocalToScreen(0, 0)
    amount = amount or 3
    cycles = cycles or 1
    
    surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
    surface_SetMaterial(blur)
    for i = 1, cycles do
        blur:SetFloat("$blur", amount)
        blur:Recompute()
        render_UpdateScreenEffectTexture()
        surface_DrawTexturedRect(-x, -y, esclib.scrw, esclib.scrh)
    end
end

function esclib.draw:BlurRect(x, y, w, h, count)
    count = count or 2
    surface_SetDrawColor(255, 255, 255)
    surface_SetMaterial(blur)
    for i = 1, count do
        blur:SetFloat("$blur", (i / count) * (count))
        blur:Recompute()
        
        render_UpdateScreenEffectTexture()
        
        render_SetScissorRect(x, y, x + w, y + h, true)
        surface_DrawTexturedRect(0, 0, esclib.scrw, esclib.scrh)
        render_SetScissorRect(0, 0, 0, 0, false)
    end
end

function esclib.draw:Border(x, y, w, h, thickness, color, draw_left, draw_top, draw_right, draw_bottom)
    surface_SetDrawColor(color.r, color.g, color.b, color.a)
    if draw_left ~= false then surface_DrawRect(x, y, thickness, h) end
    if draw_top ~= false then surface_DrawRect(x, y, w, thickness) end
    if draw_right ~= false then surface_DrawRect(w - thickness, y, thickness, h) end
    if draw_bottom ~= false then surface_DrawRect(x, h - thickness, w, thickness) end
end

function esclib.draw:GradientText(text, font, col1, col2)
    local result = {}
    result["info"] = {
        ["full_text"] = text,
        ["font"] = font,
    }
    result["grad"] = {}
    local text_len = #text
    for i = 1, text_len do
        local lp = i / text_len
        local clr = Color(col1.r, col1.g, col1.b, col1.a)
        clr.r = Lerp(lp, clr.r, col2.r)
        clr.g = Lerp(lp, clr.g, col2.g)
        clr.b = Lerp(lp, clr.b, col2.b)
        clr.a = Lerp(lp, clr.a, col2.a)
        table.insert(result["grad"], {utf8.sub(text, i, i), clr})
    end
    
    surface.SetFont(font)
    local text_w, text_h = surface.GetTextSize(text)
    result["info"]["text_w"] = text_w
    result["info"]["text_h"] = text_h
    
    function result:Draw(x, y, align_x, align_y, draw_shadow)
        local font = result["info"]["font"]
        surface.SetFont(font)
        
        if draw_shadow then
            draw_SimpleText(text, font, x + 1, y + 1, color_black, align_x, align_y)
        end
        
        if align_x == TEXT_ALIGN_CENTER then
            x = x - text_w * 0.5
        elseif align_x == TEXT_ALIGN_RIGHT then
            x = x - text_w
        end
        
        if align_y == TEXT_ALIGN_CENTER then
            y = y - text_h * 0.5
        elseif align_y == TEXT_ALIGN_BOTTOM then
            y = y - text_h
        end
        surface.SetTextPos(x, y)
        for _, v in ipairs(result["grad"]) do
            surface.SetTextColor(v[2]:Unpack())
            surface.DrawText(v[1])
        end
    end
    
    return result
end

function esclib.draw:SeamlessPattern(x, y, w, h, tex_w, tex_h, col, mat, offset_x, offset_y)
    offset_x = offset_x or 0
    offset_y = offset_y or 0
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(mat)
    surface_DrawTexturedRectUV(x, y, w, h, offset_x / tex_w, offset_y / tex_h, (w + offset_x) / tex_w, (h + offset_y) / tex_h)
end

local cornerSize = 8
local half_cs = cornerSize * 0.5
function esclib.draw:RoundedOutline8(x, y, w, h, clr, lt_corner, rt_corner, rb_corner, lb_corner)
    lt_corner = lt_corner ~= false
    rt_corner = rt_corner ~= false
    rb_corner = rb_corner ~= false
    lb_corner = lb_corner ~= false
    
    surface_SetDrawColor(clr.r, clr.g, clr.b, clr.a)
    
    if lt_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + half_cs, y + half_cs, cornerSize, cornerSize, 0)
    end
    
    if rt_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + w - half_cs, y + half_cs, cornerSize, cornerSize, 270)
    end
    
    if rb_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + w - half_cs, y + h - half_cs, cornerSize, cornerSize, 180)
    end
    
    if lb_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + half_cs, y + h - half_cs, cornerSize, cornerSize, 90)
    end
    
    local topStartX = lt_corner and (x + cornerSize) or x
    local topEndX = rt_corner and (x + w - cornerSize) or (x + w)
    surface_DrawLine(topStartX, y, topEndX, y)
    
    local rightStartY = rt_corner and (y + cornerSize) or y
    local rightEndY = rb_corner and (y + h - cornerSize) or (y + h)
    surface_DrawLine(x + w - 1, rightStartY, x + w - 1, rightEndY)
    
    local bottomStartX = lb_corner and (x + cornerSize) or x
    local bottomEndX = rb_corner and (x + w - cornerSize) or (x + w)
    surface_DrawLine(bottomStartX, y + h - 1, bottomEndX, y + h - 1)
    
    local leftStartY = lt_corner and (y + cornerSize) or y
    local leftEndY = lb_corner and (y + h - cornerSize) or (y + h)
    surface_DrawLine(x, leftStartY, x, leftEndY)
end

function esclib.draw:FullRoundedCircle(x, y, w, h, col)
    if w > h then
        esclib.draw:Material(x, y, h, h, col, half_circle_mat_l)
        esclib.draw:Material(x + w - h, y, h, h, col, half_circle_mat_r)
    end
    draw_RoundedBox(0, x + h * 0.5, y, w - h, h, col)
end

function esclib.draw:FullRoundedBox(x, y, w, h, col)
    x = round(x)
    w = round(w)
    
    local mat_wide = round(h * 0.5)
    if w > h then
        esclib.draw:Material(x, y, mat_wide, h, col, new_half_circle_mat_l)
        esclib.draw:Material(x + w - mat_wide, y, mat_wide, h, col, new_half_circle_mat_r)
    end
    draw_RoundedBox(0, x + mat_wide, y, w - mat_wide * 2, h, col)
end

function esclib.draw:RadialGradient(x, y, r, col)
    esclib.draw:MaterialCentered(x, y, r, col, radial_gradient_mat)
end

local gradient_r = Material("vgui/gradient-r")
function esclib.draw:GradientBox(x, y, w, h, clr1, clr2)
    surface.SetDrawColor(clr1.r, clr1.g, clr1.b, clr1.a)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(clr2.r, clr2.g, clr2.b, clr2.a)
    surface.SetMaterial(gradient_r)
    surface.DrawTexturedRectRotated(x + w * 0.5, y + h * 0.5, w, h, 180)
end


