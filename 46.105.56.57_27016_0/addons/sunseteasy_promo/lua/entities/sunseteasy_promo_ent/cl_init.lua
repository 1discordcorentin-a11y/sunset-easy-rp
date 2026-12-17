-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/entities/sunseteasy_promo_ent/cl_init.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    Entite de promo (client) : modele + etiquette 3D2D (titre, prix).

    /!\ HDR : jamais de blanc pur en 3D2D (auto-exposition qui eblouit /
    assombrit la scene) -> blanc casse et orange modere.
]]--

include("shared.lua")

-- Modele dans la passe opaque, etiquette dans la passe translucide (sa
-- plaque est semi-transparente : dessinee apres tout l'opaque, elle laisse
-- voir ce qu'il y a derriere au lieu de le masquer).
ENT.RenderGroup = RENDERGROUP_BOTH

surface.CreateFont("SunsetPromo_Title", {
    font = "Montserrat",
    size = 64,
    weight = 800,
    antialias = true,
})
surface.CreateFont("SunsetPromo_Price", {
    font = "Montserrat",
    size = 46,
    weight = 700,
    antialias = true,
})

local COL_TITLE  = Color(232, 230, 226)
local COL_PRICE  = Color(244, 176, 84)
local COL_PLATE  = Color(14, 16, 22)
local COL_ACCENT = Color(236, 134, 48)

-- Plaque, en pixels 3D2D (1 px = 0,14 unite a la taille 100 %) : marges,
-- coins, et le trait orange en bas (hauteur, marge autour).
local PAD_X, PAD_Y, RADIUS, ACCENT_H, ACCENT_M = 26, 8, 14, 5, 8

local function cfg(sKey, def)
    local C = SunsetPromo and SunsetPromo.Config
    if C and C[sKey] ~= nil then return C[sKey] end
    return def
end

-- Modeles colles sur certains modeles (SunsetPromo.Config.Extras : decors
-- des armes de Noel, qui sont des modeles a part en bonemerge). Crees a la
-- premiere image dessinee a portee, jamais dessines seuls (SetNoDraw) :
-- ils ne coutent rien hors de la distance d'affichage.
function ENT:RemoveExtras()
    for _, cs in ipairs(self.PromoExtras or {}) do
        if IsValid(cs) then cs:Remove() end
    end
    self.PromoExtras, self.PromoExtrasFor = nil, nil
end

function ENT:DrawExtras()
    local sModel = self:GetModel()
    local tList = SunsetPromo.Config.Extras and SunsetPromo.Config.Extras[sModel]
    if not tList then
        if self.PromoExtras then self:RemoveExtras() end
        return
    end
    if self.PromoExtrasFor ~= sModel then
        self:RemoveExtras()
        self.PromoExtras, self.PromoExtrasFor = {}, sModel
        for _, sPath in ipairs(tList) do
            local cs = ClientsideModel(sPath, RENDERGROUP_BOTH)
            if IsValid(cs) then
                cs:SetParent(self)
                cs:AddEffects(EF_BONEMERGE)
                cs:SetNoDraw(true)
                self.PromoExtras[#self.PromoExtras + 1] = cs
            end
        end
    end
    for _, cs in ipairs(self.PromoExtras) do
        if IsValid(cs) then cs:DrawModel() end
    end
end

function ENT:OnRemove()
    self:RemoveExtras()
end

-- Distance au joueur, ou nil si l'entite est hors de la distance d'affichage.
function ENT:PromoDist()
    local lp = LocalPlayer()
    if not IsValid(lp) then return 0 end
    local dist = self:GetPos():Distance(lp:GetPos())
    if dist > cfg("DrawDistance", 1250) then return nil end
    return dist
end

-- Bas-centre de l'etiquette : au-dessus du haut du modele (l'OBB ne suit
-- pas SetModelScale -> on multiplie nous-memes, sauf pour une miniature :
-- sa boite SOLID_OBB est deja a l'echelle, cf. ApplyScale), + 14, + le
-- reglage "Hauteur du titre", + le decalage horizontal du menu.
function ENT:LabelPos(tv)
    local topObb = self:OBBMaxs().z
    if self:GetSolid() ~= SOLID_OBB then topObb = topObb * self:GetModelScale() end
    return self:GetPos() + Vector(0, 0, topObb + 14 + tv.titleh) + tv.titleoff
end

-- Lignes du titre : un titre long ("MUNITIONS ILLIMITEES") passe sur deux
-- lignes, coupe la ou elles sont le plus egales.
local function titleLines(sTitle)
    if utf8.len(sTitle) <= cfg("WrapChars", 18) or not string.find(sTitle, " ", 1, true) then
        return { sTitle }
    end
    local tWords = string.Explode(" ", sTitle)
    local tBest, nBest
    for i = 1, #tWords - 1 do
        local a, b = table.concat(tWords, " ", 1, i), table.concat(tWords, " ", i + 1)
        local n = math.max(surface.GetTextSize(a), (surface.GetTextSize(b)))
        if not nBest or n < nBest then tBest, nBest = { a, b }, n end
    end
    return tBest
end

-- Panneau de famille ("PISTOLETS", "SUNCOINS"...) : une promo sans prix
-- dont le modele est SunsetPromo.Config.EnseigneModele. Seul son texte est
-- dessine, en orange, sur une plaque sans prix ni trait.
local function isSign(ent, tv)
    local sModel = cfg("EnseigneModele", nil)
    return sModel ~= nil and ent:GetModel() == sModel and string.Trim(tv.price or "") == ""
end

-- Taille de la plaque en pixels 3D2D (mise en cache par texte).
function ENT:LabelSize(sTitle, sPrice, bSign)
    local c = self.PromoLabel
    if c and c.title == sTitle and c.price == sPrice and c.sign == bSign then return c end
    surface.SetFont("SunsetPromo_Title")
    if bSign then
        local tw, th = surface.GetTextSize(sTitle)
        c = { title = sTitle, price = sPrice, sign = true, lines = { sTitle }, th = th,
              w = tw + PAD_X * 2, h = PAD_Y + th + PAD_Y }
        self.PromoLabel = c
        return c
    end
    local tLines = titleLines(sTitle)
    local tw, th = 0, 0
    for _, sLine in ipairs(tLines) do
        local w, h = surface.GetTextSize(sLine)
        tw, th = math.max(tw, w), h
    end
    local pw, ph = 0, 0
    if sPrice ~= "" then
        surface.SetFont("SunsetPromo_Price")
        pw, ph = surface.GetTextSize(sPrice)
    end
    c = { title = sTitle, price = sPrice, sign = bSign, lines = tLines, th = th,
          w = math.max(tw, pw) + PAD_X * 2,
          h = PAD_Y + th * #tLines + ph + ACCENT_M + ACCENT_H + ACCENT_M }
    self.PromoLabel = c
    return c
end

function ENT:Draw(flags)
    if not self:PromoDist() then return end
    if self.PromoSign then return end -- panneau : pas de modele
    self:DrawModel(flags)
    self:DrawExtras()
end

function ENT:DrawTranslucent(flags)
    local dist = self:PromoDist()
    if not dist then return end
    local tv = SunsetPromo.GetTitleVars(self)
    local bSign = isSign(self, tv)
    self.PromoSign = bSign
    if not bSign then
        self:DrawModel(flags) -- parties translucides du modele (vitres...)
        self:DrawExtras()
    end

    if tv.title == "" or tv.titlesize <= 0 then return end -- pas d'etiquette
    local nFadeStart, nFadeEnd = cfg("FadeStart", 450), cfg("FadeEnd", 650)
    if dist > nFadeEnd then return end
    local k = 1
    if dist > nFadeStart then k = 1 - (dist - nFadeStart) / (nFadeEnd - nFadeStart) end

    local sPrice = cfg("ShowPrice", true) and string.Trim(tv.price or "") or ""
    local L = self:LabelSize(tv.title, sPrice, bSign)
    local pos = self:LabelPos(tv)
    local nScale = 0.14 * (tv.titlesize / 100)
    local x0, y0 = -L.w / 2, -L.h

    local cPlate  = ColorAlpha(COL_PLATE, (bSign and 225 or 205) * k)
    local cAccent = ColorAlpha(COL_ACCENT, 255 * k)
    local cTitle  = ColorAlpha(COL_TITLE, 255 * k)
    local cPrice  = ColorAlpha(COL_PRICE, 255 * k)

    -- panneau FIXE (pas de billboard), avec sa PROPRE rotation (reglable
    -- dans le menu). Dessine des deux cotes : une face 3D2D est invisible
    -- depuis l'arriere.
    if bSign then
        for _, nSide in ipairs({ 90, -90 }) do
            cam.Start3D2D(pos, Angle(0, tv.titleyaw + nSide, 90), nScale)
                draw.RoundedBox(RADIUS, x0, y0, L.w, L.h, cPlate)
                draw.SimpleText(tv.title, "SunsetPromo_Title", 0, y0 + PAD_Y, cPrice,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            cam.End3D2D()
        end
        return
    end
    for _, nSide in ipairs({ 90, -90 }) do
        cam.Start3D2D(pos, Angle(0, tv.titleyaw + nSide, 90), nScale)
            draw.RoundedBox(RADIUS, x0, y0, L.w, L.h, cPlate)
            draw.RoundedBox(2, x0 + RADIUS, -ACCENT_M - ACCENT_H, L.w - RADIUS * 2, ACCENT_H, cAccent)
            for i, sLine in ipairs(L.lines) do
                draw.SimpleText(sLine, "SunsetPromo_Title", 0, y0 + PAD_Y + L.th * (i - 1), cTitle,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
            if sPrice ~= "" then
                draw.SimpleText(sPrice, "SunsetPromo_Price", 0, y0 + PAD_Y + L.th * #L.lines, cPrice,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        cam.End3D2D()
    end
end

-- Zone de rendu elargie jusqu'a l'etiquette : sans ca, une etiquette haute
-- disparait des que le modele sort de l'ecran. Recalculee seulement quand
-- l'entite ou son etiquette change.
function ENT:Think()
    local tv = SunsetPromo.GetTitleVars(self)
    local sKey = tostring(self:GetPos()) .. tostring(self:GetAngles()) .. self:GetModel()
        .. self:GetModelScale() .. tv.title .. tv.titleh .. tostring(tv.titleoff) .. tv.titlesize
    if sKey ~= self.PromoBoundsKey then
        self.PromoBoundsKey = sKey
        local mi, ma = self:GetModelRenderBounds()
        local s = self:GetModelScale()
        local lo, hi = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
        local function add(v)
            lo.x, lo.y, lo.z = math.min(lo.x, v.x), math.min(lo.y, v.y), math.min(lo.z, v.z)
            hi.x, hi.y, hi.z = math.max(hi.x, v.x), math.max(hi.y, v.y), math.max(hi.z, v.z)
        end
        for i = 0, 7 do
            add(self:LocalToWorld(Vector(
                bit.band(i, 1) ~= 0 and ma.x or mi.x,
                bit.band(i, 2) ~= 0 and ma.y or mi.y,
                bit.band(i, 4) ~= 0 and ma.z or mi.z) * s))
        end
        if tv.title ~= "" and tv.titlesize > 0 then
            local p = self:LabelPos(tv)
            local r = 0.14 * (tv.titlesize / 100) * 600 -- demi-largeur max d'une etiquette
            add(p - Vector(r, r, 2))
            add(p + Vector(r, r, r * 0.5))
        end
        self:SetRenderBoundsWS(lo, hi)
    end
    self:SetNextClientThink(CurTime() + 0.5)
    return true
end

