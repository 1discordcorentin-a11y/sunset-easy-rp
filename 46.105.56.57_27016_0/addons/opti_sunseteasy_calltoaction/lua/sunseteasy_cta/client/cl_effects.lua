-- oink.industries
-- lua source: addons/opti_sunseteasy_calltoaction/lua/sunseteasy_cta/client/cl_effects.lua
--[[
    SunsetEasy Call To Action - Effets Client
    Sons, notifications, interactions
]]

local cfg = SCTA.Config.Settings
local colors = SCTA.Config.Colors

SCTA.InZone = SCTA.InZone or {}

-- ============================================
-- SUPPRIMER LES ANCIENS HOOKS
-- ============================================

hook.Remove("HUDPaint", "SCTA_ProximityHUD")

-- ============================================
-- DÉTECTION DE ZONE
-- ============================================

-- Throttle : la detection de zone (son de proximite) n'a pas besoin de
-- tourner a chaque frame. On verifie ~5 fois/seconde et on compare en
-- distance au carre (pas de racine carree). Comportement identique.
local nextZoneCheck = 0
local activationRadiusSqr = (cfg.ActivationRadius or 80) ^ 2

hook.Add("Think", "SCTA_ZoneDetection", function()
    local now = CurTime()
    if now < nextZoneCheck then return end
    nextZoneCheck = now + 0.2

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local plyPos = ply:GetPos()

    for _, product in ipairs(SCTA.Config.Products) do
        local isInZone = plyPos:DistToSqr(product.pos) <= activationRadiusSqr
        local wasInZone = SCTA.InZone[product.id] or false

        SCTA.InZone[product.id] = isInZone

        if isInZone and not wasInZone then
            SCTA.OnEnterZone(product)
        end
    end
end)

function SCTA.OnEnterZone(product)
    surface.PlaySound("ui/buttonrollover.wav")
    
    local styleInfo = SCTA.Config.Styles[product.style or 1]
    local rarity = styleInfo and styleInfo.rarity or "Commun"
    
    notification.AddLegacy(product.title .. " [" .. rarity .. "]", NOTIFY_GENERIC, 4)
end

-- ============================================
-- INTERACTION AVEC E (RAYON REDUIT)
-- ============================================

hook.Add("PlayerBindPress", "SCTA_UseInteraction", function(ply, bind, pressed)
    if not pressed then return end
    if bind ~= "+use" then return end
    
    local plyPos = ply:GetPos()
    local buyRadius = cfg.BuyRadius or 100
    
    -- Trouver le produit le plus proche dans le petit rayon
    local closestProduct = nil
    local closestDist = buyRadius
    
    for _, product in ipairs(SCTA.Config.Products) do
        local dist = plyPos:Distance(product.pos)
        
        if dist <= buyRadius and dist < closestDist then
            closestDist = dist
            closestProduct = product
        end
    end
    
    if closestProduct then
        SCTA.OpenShopPage(closestProduct)
        return true
    end
end)

function SCTA.OpenShopPage(product)
    surface.PlaySound(cfg.InteractionSound)
    gui.OpenURL(product.url)
    notification.AddLegacy("Ouverture de la boutique...", NOTIFY_GENERIC, 3)
end

-- ============================================
-- COMMANDES
-- ============================================

concommand.Add("scta_reload", function()
    hook.Remove("HUDPaint", "SCTA_ProximityHUD")
    
    for _, mdl in pairs(SCTA.Models) do
        if IsValid(mdl) then mdl:Remove() end
    end
    SCTA.Models = {}
    
    hook.Run("InitPostEntity")
    
    print("[SCTA] Recharge! " .. #SCTA.Config.Products .. " produit(s)")
    notification.AddLegacy("SCTA recharge! " .. #SCTA.Config.Products .. " produit(s)", NOTIFY_GENERIC, 2)
end)

concommand.Add("scta_teststyle", function(ply, cmd, args)
    local productIndex = tonumber(args[1]) or 1
    local styleNum = tonumber(args[2])
    
    if not styleNum or styleNum < 1 or styleNum > 10 then
        print("[SCTA] Usage: scta_teststyle <produit> <style 1-10>")
        return
    end
    
    if SCTA.Config.Products[productIndex] then
        SCTA.Config.Products[productIndex].style = styleNum
        local styleInfo = SCTA.Config.Styles[styleNum]
        print("[SCTA] Produit " .. productIndex .. " -> Style " .. styleNum .. " (" .. styleInfo.name .. ")")
        notification.AddLegacy("Style: " .. styleInfo.name .. " [" .. styleInfo.rarity .. "]", NOTIFY_GENERIC, 3)
    end
end)

concommand.Add("scta_debug", function()
    print("[SCTA] === DEBUG ===")
    print("[SCTA] Produits: " .. #SCTA.Config.Products)
    print("[SCTA] BuyRadius: " .. (cfg.BuyRadius or 100))
    print("[SCTA] InteractionRadius: " .. cfg.InteractionRadius)
    for i, product in ipairs(SCTA.Config.Products) do
        local mdl = SCTA.Models[product.id]
        local status = IsValid(mdl) and "OK" or "MANQUANT"
        print("[SCTA] " .. i .. ". " .. product.id .. " - Modele: " .. status)
    end
end)

