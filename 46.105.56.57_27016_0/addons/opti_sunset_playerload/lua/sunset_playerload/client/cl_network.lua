-- oink.industries
-- lua source: addons/opti_sunset_playerload/lua/sunset_playerload/client/cl_network.lua
--[[
    Sunset PlayerLoad - Réseau Client
    Version optimisée et standalone
]]

SPL = SPL or {}

-- ============================================
-- RÉCEPTION DES MESSAGES SERVEUR
-- ============================================

net.Receive("SPL:OpenMenu", function()
    local iAction = net.ReadUInt(8)
    
    if iAction == 1 then
        -- Ouvrir le menu principal
        SPL:OpenMainMenu()
    elseif iAction == 2 then
        -- Ouvrir le menu de chargement
        SPL:OpenLoadingMenu()
    elseif iAction == 3 then
        -- Fermer le menu
        SPL:CloseMenu()
    end
end)

-- ============================================
-- BLOCAGE DES INPUTS PENDANT LE MENU SPL UNIQUEMENT
-- ============================================

hook.Add("PlayerBindPress", "SPL:BlockInputs", function(ply, bind, pressed)
    -- Bloquer uniquement si le menu SPL est ouvert ET visible
    if SPL.IsInMenu and IsValid(SPL.MainMenu) then
        return true
    end
end)

hook.Add("HUDShouldDraw", "SPL:HideHUD", function(sName)
    -- Cacher le HUD uniquement si le menu SPL est ouvert ET visible
    if SPL.IsInMenu and IsValid(SPL.MainMenu) then
        return false
    end
end)

-- ============================================
-- OPTIMISATIONS PENDANT LE MENU
-- ============================================

hook.Add("PreDrawHalos", "SPL:DisableHalos", function()
    if SPL.IsInMenu and IsValid(SPL.MainMenu) then
        return true
    end
end)

hook.Add("PostDrawEffects", "SPL:DisableEffects", function()
    if SPL.IsInMenu and IsValid(SPL.MainMenu) and SPL.Config.DisableRenderingOptimizations then
        return true
    end
end)

-- Couper TOTALEMENT le rendu du monde 3D tant que le menu plein écran (opaque) est affiché.
-- Le menu cache l'écran à 100%, donc aucune différence visuelle, mais on économise tout le
-- rendu de la map/joueurs/props/particules ET le client ne charge plus les assets du monde
-- tant qu'il n'a pas réellement rejoint => gros gain perf et bien moins de risque de crash.
--
-- On se base sur l'alpha du menu : pendant le fondu de fermeture (alpha < 255) on laisse le
-- monde se redessiner pour éviter un flash noir derrière le menu qui disparaît. Quand le menu
-- est retiré, le hook ne renvoie plus rien => rendu normal restauré automatiquement.
hook.Add("RenderScene", "SPL:SkipWorldRender", function()
    if IsValid(SPL.MainMenu) and SPL.MainMenu:GetAlpha() >= 255 then
        return true
    end
end)

-- ============================================
-- DEBUG
-- ============================================

concommand.Add("spl_debug_menu", function()
    SPL:OpenMainMenu()
end)

concommand.Add("spl_debug_loading", function()
    SPL:OpenLoadingMenu()
end)

concommand.Add("spl_debug_close", function()
    SPL:CloseMenu()
end)

-- Force l'avertissement 32 bits pour le tester depuis un client 64 bits
concommand.Add("spl_debug_32bits", function()
    SPL.Force32Bit = not SPL.Force32Bit
    MsgN("[SPL] Simulation 32 bits: " .. (SPL.Force32Bit and "ON" or "OFF"))
    SPL:OpenMainMenu()
end)

