-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/cl_render.lua
--[[
    Sunset EasyRP - PlateUp
    Rendu client : polices, objets 3D (modèles clientside partagés, couleurs
    cuites ou modulées), garnitures posées sur les plats, étiquettes 3D2D,
    barres de progression, objet tenu en main (3e personne).
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config
local Items = PlateUp.Items

PlateUp.LabelDistSqr = 450 * 450

-- ---------------------------------------------------------------------------
--  Palette (style global Sunset)
-- ---------------------------------------------------------------------------
PlateUp.Colors = {
    bg      = Color(21, 26, 51, 242),
    bg2     = Color(15, 19, 38, 230),
    stroke  = Color(255, 255, 255, 20),
    txt     = Color(238, 240, 255),
    muted   = Color(154, 160, 195),
    muted2  = Color(110, 116, 148),
    acc1    = Color(255, 177, 85),
    acc2    = Color(255, 122, 72),
    acc3    = Color(255, 77, 109),
    green   = Color(46, 230, 168),
    red     = Color(255, 93, 108),
    blue    = Color(55, 138, 221),
    gold    = Color(255, 194, 75),
    white   = Color(255, 255, 255),
}
local T = PlateUp.Colors

-- ---------------------------------------------------------------------------
--  Polices (Montserrat si installée, sinon police par défaut de GMod)
-- ---------------------------------------------------------------------------
local function mkfont(sName, iSize, iWeight, sFamily)
    surface.CreateFont(sName, {
        font = sFamily or "Montserrat Medium",
        size = iSize,
        weight = iWeight or 500,
        extended = true,
        antialias = true,
    })
end
mkfont("PU_3D_S", 30, 500)
mkfont("PU_3D_M", 40, 700, "Montserrat Bold")
mkfont("PU_3D_L", 60, 800, "Montserrat Bold")
mkfont("PU_HUD_S", math.max(14, math.floor(ScreenScale(6))), 500)
mkfont("PU_HUD_M", math.max(17, math.floor(ScreenScale(7.5))), 700, "Montserrat Bold")
mkfont("PU_HUD_L", math.max(22, math.floor(ScreenScale(10))), 800, "Montserrat Bold")

-- ---------------------------------------------------------------------------
--  Modèles clientside partagés (un par chemin, repositionnés à chaque dessin)
-- ---------------------------------------------------------------------------
-- SUNSET PERF 29/10/2026 : le cache est garde dans PlateUp (survit au lua refresh) au lieu
-- d'etre vide par un hook OnReloaded : ce hook etait remplace par celui du fichier recharge,
-- qui ne voyait que sa nouvelle table vide -> les modeles de l'ancienne table restaient
-- orphelins a chaque refresh. Au premier refresh vers ce code, l'ancien hook
-- "PlateUp_ClearCS" (plus jamais remplace) supprime une derniere fois ses propres modeles.
PlateUp.tCS = PlateUp.tCS or {}
local tCS = PlateUp.tCS

local function getCS(sPath)
    local e = tCS[sPath]
    if IsValid(e) then return e end
    e = ClientsideModel(sPath, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    e.CurScale = 1
    tCS[sPath] = e
    return e
end

-- SUNSET PERF 29/10/2026 : capture du 28/10 (~90 joueurs) : pics de 27,5 ms (Draw de
-- platup_table2), 14,1 ms (Draw de platup_counter) et 13,4 ms (PlateUp_HeldItem) dans
-- la meme image de 93,7 ms, sans ramasse-miettes. C'est le chargement de chaque modele
-- (fichiers + materiaux) au premier dessin d'un objet, plus le file.Exists de PlateUp.Model.
-- On charge tous les modeles connus pendant l'ecran de chargement (LocalPlayer pas encore
-- valide) : en jeu, il n'y a plus rien a charger. Rien lors d'un lua refresh (joueurs en
-- jeu : ce serait un gel) : les modeles se chargent alors au premier dessin, comme avant.
if not IsValid(LocalPlayer()) then
    local fT0 = SysTime()
    local tFait, iN = {}, 0
    local function precharger(sKey)
        local sMdl = PlateUp.Model(sKey).mdl
        if tFait[sMdl] then return end
        tFait[sMdl] = true
        iN = iN + 1
        util.PrecacheModel(sMdl)
    end
    for sKey in pairs(PlateUp.ModelInfo or {}) do precharger(sKey) end
    for sKey in pairs(C.Models or {}) do precharger(sKey) end
    print(("[PlateUp] %d modeles precharges en %d ms"):format(iN, math.floor((SysTime() - fT0) * 1000)))
end

-- Hauteur d'un modèle (unités), depuis sh_modelinfo.lua généré
function PlateUp.ModelH(sKey)
    local info = PlateUp.ModelInfo and PlateUp.ModelInfo[sKey]
    if info then return info.h end
    local m = PlateUp.Model(sKey)
    return m.top or 5
end

-- Un modèle existe-t-il vraiment (pas de repli) ?
function PlateUp.HasModel(sKey)
    return not PlateUp.Model(sKey).fallback
end

function PlateUp.DrawPart(sKey, col, vPos, aAng, fScale)
    local m = PlateUp.Model(sKey)
    local e = getCS(m.mdl)
    if not e then return end
    fScale = fScale or 1
    local s = fScale * (m.scale or 1)
    if math.abs((e.CurScale or 1) - s) > 0.001 then
        e:SetModelScale(s, 0)
        e.CurScale = s
    end
    -- SUNSET PERF 29/10/2026 : modeles compiles = zoff 0 -> vPos + Up * 0 == vPos :
    -- 3 Vector de moins par piece dessinee (des dizaines de pieces par image en cuisine)
    local fZ = (m.zoff or 0) * fScale
    e:SetPos(fZ ~= 0 and (vPos + aAng:Up() * fZ) or vPos)
    e:SetAngles(aAng)
    e:SetupBones()
    if col then
        render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
    else
        render.SetColorModulation(1, 1, 1)
    end
    e:DrawModel()
    render.SetColorModulation(1, 1, 1)
end

-- Même chose sans éclairage du moteur : la pièce "émet" (plaque rouge, lampe du four)
function PlateUp.DrawPartUnlit(sKey, col, vPos, aAng, fScale)
    render.SuppressEngineLighting(true)
    PlateUp.DrawPart(sKey, col, vPos, aAng, fScale)
    render.SuppressEngineLighting(false)
end

-- Apparence à utiliser (variante "toast" du sandwich, etc.)
local function pickVis(def, tItem)
    if def.visAlt and tItem.extras then
        for e, v in pairs(def.visAlt) do
            if PlateUp.HasExtra(tItem, e) then return v end
        end
    end
    return def.vis or {}
end

local function baseTop(vis)
    local fTop = 0
    for _, p in ipairs(vis) do
        if not p.after then fTop = math.max(fTop, (p.z or 0) + PlateUp.ModelH(p.mdl) * (p.scale or 1)) end
    end
    return fTop
end

-- Modèle de variante cuit ("pizza_raw__onion", "burger__cheese_tomato"...) s'il existe
local tVariantCache = {}
function PlateUp.VariantModel(def, tItem)
    if not tItem.extras or #tItem.extras == 0 then return nil end
    local sBase = def.variantBase or (def.vis and def.vis[1] and def.vis[1].mdl)
    if not sBase then return nil end
    local t = table.Copy(tItem.extras)
    table.sort(t)
    local sKey = sBase .. "__" .. table.concat(t, "_")
    local cached = tVariantCache[sKey]
    if cached == nil then
        cached = PlateUp.HasModel(sKey) and sKey or false
        tVariantCache[sKey] = cached
    end
    return cached or nil
end

-- Modèle "portions restantes" ("pizza_cooked_p3", "bread_p6"...) s'il existe.
-- sBase = modèle de variante ou modèle unique de l'objet.
local tPortionCache = {}
function PlateUp.PortionModel(sBase, tItem, def)
    if not sBase or not def.portion then return nil end
    local n = tItem.portions or def.portion.count
    local sKey = sBase .. "_p" .. n
    local cached = tPortionCache[sKey]
    if cached == nil then
        cached = PlateUp.HasModel(sKey) and sKey or false
        tPortionCache[sKey] = cached
    end
    return cached or nil
end

-- Modèle unique à dessiner pour cet objet (variante et/ou portions), sinon nil
local function singleModel(def, tItem, vis)
    local sVar = PlateUp.VariantModel(def, tItem)
    local sBase = sVar or ((#vis == 1 and not vis[1].after) and vis[1].mdl or nil)
    local sPort = PlateUp.PortionModel(sBase, tItem, def)
    return sPort or sVar
end

-- Hauteur totale d'un objet (assiette + parties + garnitures), avant échelle
function PlateUp.ItemHeight(tItem)
    local def = Items[tItem.id]
    if not def then return 5 end
    local vis = pickVis(def, tItem)
    local fBase = tItem.plated and PlateUp.ModelH("plate") or 0
    local sVar = singleModel(def, tItem, vis)
    if sVar then return fBase + PlateUp.ModelH(sVar) end
    local fTop = baseTop(vis)
    local n = tItem.extras and #tItem.extras or 0
    local fStack = 0
    if n > 0 then
        if def.extraMode == "stack" then
            for _, e in ipairs(tItem.extras) do
                local sMdl = PlateUp.ExtraModels[e]
                fStack = fStack + ((sMdl and PlateUp.HasModel(sMdl)) and PlateUp.ModelH(sMdl) or 1.8) + 0.05
            end
        else
            fTop = math.max(fTop, (def.extraZ or fTop) + 1.2)
        end
    end
    local fAfter = 0
    for _, p in ipairs(vis) do
        if p.after then fAfter = math.max(fAfter, (p.z or 0) + fStack + PlateUp.ModelH(p.mdl) * (p.scale or 1)) end
    end
    return fBase + math.max(fTop, fAfter)
end

-- Dessine un objet : assiette éventuelle, parties, garnitures, parties du dessus
function PlateUp.DrawItem(tItem, vPos, aAng, fScale)
    if not tItem then return end
    local def = Items[tItem.id]
    if not def then return end
    fScale = fScale or 1
    -- SUNSET PERF 29/10/2026 : Right/Forward seulement pour les garnitures, et vPos tel quel
    -- quand le decalage vaut 0 (vPos + up * 0 == vPos) : 2 a 5 Vector de moins par objet
    local up = aAng:Up()
    local vis = pickVis(def, tItem)

    local fBase = 0
    if tItem.plated then
        PlateUp.DrawPart("plate", nil, vPos, aAng, fScale)
        fBase = PlateUp.ModelH("plate") * fScale
    end

    -- variante cuite (garnitures modélisées) et/ou portions restantes : un seul modèle
    local sVar = singleModel(def, tItem, vis)
    if sVar then
        PlateUp.DrawPart(sVar, nil, fBase ~= 0 and (vPos + up * fBase) or vPos, aAng, fScale)
        return
    end

    for _, p in ipairs(vis) do
        if not p.after then
            local fZ = fBase + (p.z or 0) * fScale
            PlateUp.DrawPart(p.mdl, p.col, fZ ~= 0 and (vPos + up * fZ) or vPos, aAng, fScale * (p.scale or 1))
        end
    end

    local tExtras = tItem.extras or {}
    local fExtraZ = fBase + (def.extraZ or baseTop(vis)) * fScale
    local fStack = 0
    if #tExtras > 0 then
        local right, fwd = aAng:Right(), aAng:Forward()
        local bStack = def.extraMode == "stack"
        local fSpread = (def.extraSpread or 1.6) * fScale
        local iSide = 0
        for i, e in ipairs(tExtras) do
            local sMdl = PlateUp.ExtraModels[e]
            if tItem.plated and PlateUp.SideExtras and PlateUp.SideExtras[e] then
                -- accompagnement : à côté du plat (gauche puis droite), pas dessus
                iSide = iSide + 1
                local vSide = vPos + up * fBase + right * ((iSide == 1 and -1 or 1) * 4.8 * fScale)
                if sMdl and PlateUp.HasModel(sMdl) then
                    PlateUp.DrawPart(sMdl, nil, vSide, Angle(aAng.p, aAng.y + iSide * 25, aAng.r), fScale * 0.85)
                else
                    PlateUp.DrawPart("cube", PlateUp.ExtraColors[e] or T.white, vSide, aAng, fScale * 0.4)
                end
            elseif sMdl and PlateUp.HasModel(sMdl) then
                if bStack then
                    PlateUp.DrawPart(sMdl, nil, vPos + up * (fExtraZ + fStack), Angle(aAng.p, aAng.y + i * 37, aAng.r), fScale)
                    fStack = fStack + (PlateUp.ModelH(sMdl) + 0.05) * fScale
                else
                    local a = math.rad(i * 137.5)
                    local aRot = Angle(aAng.p, aAng.y + i * 53, aAng.r)
                    PlateUp.DrawPart(sMdl, nil, vPos + up * fExtraZ + right * (math.cos(a) * fSpread * 0.6) + fwd * (math.sin(a) * fSpread * 0.6), aRot, fScale)
                end
            else
                local off = (i - (#tExtras + 1) / 2) * 3.2 * fScale
                PlateUp.DrawPart("cube", PlateUp.ExtraColors[e] or T.white, vPos + up * (fExtraZ + fStack) + right * off, aAng, fScale * 0.36)
                if bStack then fStack = fStack + 1.85 * fScale end
            end
        end
    end

    for _, p in ipairs(vis) do
        if p.after then
            PlateUp.DrawPart(p.mdl, p.col, vPos + up * (fBase + (p.z or 0) * fScale + fStack), aAng, fScale * (p.scale or 1))
        end
    end
end

-- ---------------------------------------------------------------------------
--  3D2D
-- ---------------------------------------------------------------------------
function PlateUp.Billboard(vPos, fScale, fn)
    local ang = Angle(0, EyeAngles().y - 90, 90)
    cam.Start3D2D(vPos, ang, fScale)
        local bOk, sErr = pcall(fn)
    cam.End3D2D()
    if not bOk then ErrorNoHalt("[PlateUp] " .. tostring(sErr) .. "\n") end
end

local tBarColors = {
    cook = T.acc2, burn = T.red, act = T.green, wash = T.blue, done = T.green, eat = T.green,
}

-- Barre de progression arrondie. sType = cook|burn|act|wash|done|eat|patience
function PlateUp.DrawProgressBar(x, y, w, h, fFrac, sType)
    fFrac = math.Clamp(fFrac or 0, 0, 1)
    draw.RoundedBox(h / 2, x, y, w, h, Color(255, 255, 255, 22))
    if fFrac <= 0 then return end
    local col
    if sType == "patience" then
        col = fFrac > 0.5 and T.green or (fFrac > 0.25 and T.gold or T.red)
    else
        col = tBarColors[sType] or T.green
    end
    draw.RoundedBox(h / 2, x, y, math.max(h, w * fFrac), h, col)
end

-- Découpe un texte en lignes qui tiennent dans iMaxW (unités de la police)
function PlateUp.WrapText(sText, sFont, iMaxW)
    surface.SetFont(sFont)
    local tLines, sCur = {}, ""
    for word in string.gmatch(sText, "%S+") do
        local sTry = sCur == "" and word or (sCur .. " " .. word)
        if surface.GetTextSize(sTry) > iMaxW and sCur ~= "" then
            tLines[#tLines + 1] = sCur
            sCur = word
        else
            sCur = sTry
        end
    end
    if sCur ~= "" then tLines[#tLines + 1] = sCur end
    return tLines
end

local tStateText = {
    cook = "Cuisson en cours",
    burn = "Attention : ça brûle !",
    act  = "En cours...",
    wash = "Lavage...",
    done = "Prêt",
}

-- Étiquette standard au-dessus de l'objet posé sur un appareil
function PlateUp.DrawSlotLabel(ent)
    local item = ent:GetItem()
    if not item then return end
    local sType = ent:GetPType()
    local fProg = ent:GetProg()

    local vPos = ent:GetTopPos() + Vector(0, 0, PlateUp.ItemHeight(item) + (ent.LabelHeight or 14))
    local sName = PlateUp.ItemName(item)
    local bBurnt = item.id == "burnt"
    local bFire = ent:GetFire()
    local sState = bFire and ("EN FEU ! Éteignez-le : " .. ent:GetFireHits() .. " coup(s)") or (bBurnt and "À jeter" or tStateText[sType])
    local bBar = sType ~= "" and sType ~= "done" and not bBurnt and not bFire
    -- plat dressé posé : n'importe quel joueur peut le manger avec E
    local sHint = (item.plated and not bFire) and "Touche E : manger" or nil

    PlateUp.Billboard(vPos, 0.06, function()
        surface.SetFont("PU_3D_M")
        local tw, th = surface.GetTextSize(sName)
        local w = math.max(tw + 48, 180)
        local h = th + 20 + (sState and 28 or 0) + (bBar and 22 or 0) + (sHint and 28 or 0)
        draw.RoundedBox(14, -w / 2, -h, w, h, T.bg2)
        local y = -h + 10
        draw.SimpleText(sName, "PU_3D_M", 0, y, bBurnt and T.red or T.txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + th + 2
        if sState then
            local cState = (sType == "burn" or bBurnt or bFire) and T.red or (sType == "done" and T.green or T.muted)
            draw.SimpleText(sState, "PU_3D_S", 0, y, cState, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + 28
        end
        if sHint then
            draw.SimpleText(sHint, "PU_3D_S", 0, y, T.acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + 28
        end
        if bBar then
            PlateUp.DrawProgressBar(-w / 2 + 20, y + 4, w - 40, 10, fProg, sType)
        end
    end)
end

-- ---------------------------------------------------------------------------
--  Objet tenu en main (3e personne ; la 1re personne est gérée par le SWEP)
-- ---------------------------------------------------------------------------
-- Position de la main droite : os ValveBiped (tous les modèles joueurs), sinon point d'attache
local function rightHandPos(ply)
    local iBone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    if iBone then
        local m = ply:GetBoneMatrix(iBone)
        if m then return m:GetTranslation() end
    end
    local iAtt = ply:LookupAttachment("anim_attachment_RH")
    if iAtt and iAtt > 0 then
        local t = ply:GetAttachment(iAtt)
        if t then return t.Pos end
    end
    return nil
end

hook.Add("PostPlayerDraw", "PlateUp_HeldItem", function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    local item = PlateUp.GetHand(ply)
    if not item then return end
    local vHand = rightHandPos(ply)
    if not vHand then return end

    -- l'objet est tenu à plat, un peu devant la main (posture "slam" : bras tendus devant)
    local aFlat = Angle(0, ply:GetAngles().y, 0)
    local vPos = vHand + aFlat:Forward() * 3 - aFlat:Right() * 1.5 - Vector(0, 0, 1)
    PlateUp.DrawItem(item, vPos, aFlat, 0.85)
end)

-- Style de mains "none" : pas de modèle de mains, l'objet est dessiné devant la caméra
hook.Add("PostDrawTranslucentRenderables", "PlateUp_HeldItemFP", function(bDepth, bSkybox)
    if bDepth or bSkybox then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or ply:ShouldDrawLocalPlayer() then return end
    -- mains de cuisinier équipées : c'est le gant du SWEP qui porte l'objet. Sinon (style
    -- "none", ou joueur sans les mains qui tient un plat offert) on le dessine ici.
    if C.HandsStyle ~= "none" then
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == "platup_hands" then return end
    end
    local item = PlateUp.GetHand(ply)
    if not item then return end
    local ang = ply:EyeAngles()
    local pos = ply:EyePos() + ang:Forward() * 24 + ang:Right() * 10 - ang:Up() * 10
    PlateUp.DrawItem(item, pos, Angle(0, ang.y, 0), 0.7)
end)

