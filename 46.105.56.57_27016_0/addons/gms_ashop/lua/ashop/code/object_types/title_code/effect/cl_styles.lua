-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/object_types/title_code/effect/cl_styles.lua
ashop.titles.styles = ashop.titles.styles or {}

// SUNSET PERF 29/10/2026 : lua refresh : chaque joueur garde dans ply.ashop_titlestyle la fonction draw de son
// style (cf. effect/cl_text.lua). On note les anciennes fonctions pour les remplacer par les nouvelles en fin de fichier.
local oldStyleDraws = {}
for k, v in pairs(ashop.titles.styles) do
    if istable(v) and v.draw then oldStyleDraws[v.draw] = k end
end

ashop.titles.styles[1] = {
    name = "Glitch",
    draw = function(text, colorIndex, txtw, txth, textOriginal, topAlign, font)
        local randNumber = math.floor(((CurTime() * 50) % #text)) + 1
        local old = text[randNumber]
        if !old then return end

        text[randNumber] = string.char(math.Round(math.Rand(33,125)))
        ashop.titles.styles[0](text, colorIndex, txtw, txth, textOriginal, topAlign, font)
        text[randNumber] = old
    end,
}

ashop.titles.styles[2] = {
    name = "Shiny",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)
        local xOffset = xOffset or 0
        local yOffset = yOffset or 0

        xOffset = xOffset - w/2
        yOffset = yOffset - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            local c = text[i]

            local outlinewidth = 3
            local steps = 1

            if isFunc then
                r, g, b = ashop.titles.colors[color].draw(i, textSize)
            end

            surface.SetTextColor(r - 40, g - 40, b - 40, 10)

            for _x = -outlinewidth, outlinewidth, steps do
                for _y = -outlinewidth, outlinewidth, steps do
                    surface.SetTextPos(xOffset + _x, yOffset + _y)
                    surface.DrawText(c)
                end
            end

            surface.SetTextPos(xOffset, yOffset)
            surface.SetTextColor(r, g, b)
            surface.DrawText(c)

            xOffset = xOffset + select(1, surface.GetTextSize(c))
        end
    end,
}

ashop.titles.styles[3] = {
    name = "Waves",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)
        xOffset = xOffset or 0
        yOffset = yOffset or 0
        local cT = CurTime()

        xOffset = xOffset - w/2
        yOffset = yOffset - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            if isFunc then
                r, g, b  = ashop.titles.colors[color].draw(i, textSize)
            end

            local c = text[i]

            surface.SetTextColor( r, g, b )
            surface.SetTextPos(xOffset, yOffset + math.sin(cT*2 + i/10)*10)
            surface.DrawText( c )

            xOffset = xOffset + surface.GetTextSize(c)
        end
    end,
}

ashop.titles.styles[4] = {
    name = "Reverse",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)

        surface.SetTextPos((xOffset or 0) - w/2, 
            (yOffset or 0) - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0))

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            if isFunc then
                r, g, b  = ashop.titles.colors[color].draw(i, textSize)
            end

            surface.SetTextColor( r, g, b )
            surface.DrawText( text[textSize - (i - 1)] )
        end
    end,
}

ashop.titles.styles[5] = {
    name = "Pixel Wave",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)
        local xOffset = xOffset or 0
        local yOffset = yOffset or 0
        local cT = CurTime()

        xOffset = xOffset - w/2
        yOffset = yOffset - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            if isFunc then
                r, g, b = ashop.titles.colors[color].draw(i, textSize)
            end

            local c = text[i]
            local htxt = math.floor(math.sin(cT*2 + i/10)*5)*2

            surface.SetTextColor( r, g, b )
            surface.SetTextPos(xOffset, yOffset + htxt)
            surface.DrawText( c )

            xOffset = xOffset + surface.GetTextSize(c)
        end
    end,
}

local clrHypnotique = {
    Color(253, 121, 168),
    Color(225, 112, 85),
    Color(253, 203, 110),
    Color(85, 239, 196),
    Color(116, 185, 255),
}
local clrAmt = #clrHypnotique
local rat = 1 / clrAmt

// SUNSET PERF 29/10/2026 : capture client du 28/10 (~90 joueurs) : AShop:DrawTitle allouait 492 Ko/s (~8 Ko par image).
// Les styles Psychodelic appelaient ashop.ui.DrawCircle pour chaque anneau (4 a 5 par titre), a chaque image :
// ashop.ui.CachedCircle refait 1 table + 7 sommets (~1,3 Ko) a chaque appel, et Psychodelic 2 cree une Color par anneau.
// Ici : meme polygone (memes formules que CachedCircle, sin/cos calcules une fois par nombre de segments) rempli dans
// des tables reutilisees, et une Color reutilisee. Memes sommets, memes couleurs.
local circleCache = {}
local function drawCircle(x, y, radius, seg)
    local cache = circleCache[seg]
    if !cache then
        local minAng, maxAng = 0, 360
        cache = { poly = { { x = 0, y = 0, u = 0.5, v = 0.5 } }, sin = {}, cos = {} }

        for i = 0, seg do
            local a = math.rad( ( i / seg ) * -(maxAng - minAng) - minAng )
            cache.sin[i + 2] = math.sin( a )
            cache.cos[i + 2] = math.cos( a )
            cache.poly[i + 2] = { x = 0, y = 0, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 }
        end

        circleCache[seg] = cache
    end

    local poly, sin, cos = cache.poly, cache.sin, cache.cos
    poly[1].x = x
    poly[1].y = y

    for i = 2, seg + 2 do
        local vtx = poly[i]
        vtx.x = x + sin[i] * radius
        vtx.y = y + cos[i] * radius
    end

    surface.DrawPoly(poly)
end

// Color(r, g, b) de GMod plafonne chaque composante a 255 : meme calcul dans une Color reutilisee.
// Verifie au chargement contre Color() ; si une version de GMod differe, on garde Color() (comportement d'origine).
local psyColor = Color(255, 255, 255)
local function psyColorSet(r, g, b)
    psyColor.r = math.min(tonumber(r), 255)
    psyColor.g = math.min(tonumber(g), 255)
    psyColor.b = math.min(tonumber(b), 255)
    psyColor.a = 255
    return psyColor
end

do
    local bOk = true
    for _, t in ipairs({ {0, 0, 0}, {255, 255, 255}, {263, 12.5, -4}, {300.7, 255.2, 254.9}, {"12", 40, 1e9} }) do
        local c = Color(t[1], t[2], t[3])
        local d = psyColorSet(t[1], t[2], t[3])
        if c.r != d.r or c.g != d.g or c.b != d.b or c.a != d.a then
            bOk = false
            break
        end
    end

    if !bOk then
        psyColorSet = Color
    end
end

ashop.titles.styles[6] = {
    name = "Psychodelic",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)

        local c = CurTime()
        local cT = c % 1 // Get the current anim, on 1sec
        local cL = c % rat
        local index = math.floor(clrAmt * cT) + 1 // Get current color

        local radius = (w + h*4) / 2

        local xOffset = (xOffset or 0) - w/2
        local yOffset = (yOffset or 0) - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        draw.NoTexture()
        for i=clrAmt, 0, -1 do
            local id = (index + i) % #clrHypnotique + 1
            local clr = clrHypnotique[id]

            local irad = (i*rat) - cL

            if irad < 0 then continue end

            ashop.StartStencil()
                surface.SetDrawColor(1, 1, 1, 1)
                drawCircle(xOffset + w/2, yOffset + h/2, radius * irad, 5)

            ashop.ReplaceStencil(1)
                draw.SimpleText(textOriginal, font or "ashop_18", xOffset, yOffset, clr, 0, 0)
            ashop.EndStencil()
        end
    end,
}

ashop.titles.styles[7] = {
    name = "Psychodelic 2",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local clrAmt = 4
        local rat = 1 / clrAmt
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)

        local c = CurTime()
        local cT = c % 1 // Get the current anim, on 1sec
        local cL = c % rat
        local index = math.floor(clrAmt * cT) + 1 // Get current color

        local radius = (w + h*4) / 2

        local xOffset = (xOffset or 0) - w/2
        local yOffset = (yOffset or 0) - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        draw.NoTexture()
        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i=clrAmt, 0, -1 do
            local id = (index + i) % clrAmt + 1
            local clr = clrHypnotique[id]

            local irad = (i*rat) - cL

            if isFunc then
                r, g, b = ashop.titles.colors[color].draw(id, clrAmt)
            end

            r = r + id * 4 - id * 2
            g = g + id * 4 - id * 2
            b = b + id * 4 - id * 2

            if irad < 0 then continue end

            ashop.StartStencil()
                surface.SetDrawColor(1, 1, 1, 1)
                drawCircle(xOffset + w/2, yOffset + h/2, radius * irad, 5)

            ashop.ReplaceStencil(1)
                draw.SimpleText(textOriginal, font or "ashop_18", xOffset, yOffset, psyColorSet(r, g, b), 0, 0)
            ashop.EndStencil()
        end
    end,
}

// SUNSET PERF 29/10/2026 : lua refresh : les joueurs deja equipes passent sur les nouvelles fonctions draw
for _, ply in ipairs(player.GetAll()) do
    local k = oldStyleDraws[ply.ashop_titlestyle]
    if k and ashop.titles.styles[k] and ashop.titles.styles[k].draw then
        ply.ashop_titlestyle = ashop.titles.styles[k].draw
    end
end
