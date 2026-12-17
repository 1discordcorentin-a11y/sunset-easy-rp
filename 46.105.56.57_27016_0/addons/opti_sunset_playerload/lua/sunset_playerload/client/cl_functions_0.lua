-- oink.industries
-- lua source: addons/opti_sunset_playerload/lua/sunset_playerload/client/cl_functions.lua
--[[
    Sunset PlayerLoad - Fonctions Client
    Version optimisée et standalone
]]

SPL = SPL or {}
SPL.IsInMenu = false
SPL.DisabledHooks = {}

-- ============================================
-- DÉTECTION 32 / 64 BITS
-- ============================================

-- Forçage pour tester le pop-up depuis un client 64 bits (spl_debug_32bits)
SPL.Force32Bit = SPL.Force32Bit or false

-- La branche x86-64 de GMod embarque LuaJIT compilé en x64. Sur la branche
-- 32 bits, jit.arch vaut "x86". Si jit est indisponible (cas théorique), on
-- ne montre rien plutôt que d'afficher un faux positif.
function SPL:Is32Bit()
    if self.Force32Bit then return true end
    if not jit or not isstring(jit.arch) then return false end

    return string.lower(jit.arch) ~= "x64"
end

-- ============================================
-- GESTION DU PRÉCACHE DES MODÈLES
-- ============================================

-- Précacher les modèles un par un
function SPL:PrecacheModels(tModels, fcProgress, fcComplete)
    if not tModels or #tModels == 0 then
        if fcComplete then fcComplete() end
        return
    end
    
    local iCurrent = 0
    local iTotal = #tModels
    local sTimerName = "SPL:PrecacheModels"
    
    if timer.Exists(sTimerName) then
        timer.Remove(sTimerName)
    end
    
    timer.Create(sTimerName, self.Config.TimePerModel, iTotal, function()
        iCurrent = iCurrent + 1
        
        local sModel = tModels[iCurrent]
        if sModel then
            util.PrecacheModel(sModel)
        end
        
        if fcProgress then
            fcProgress(iCurrent, iTotal, sModel)
        end
        
        if iCurrent >= iTotal then
            timer.Remove(sTimerName)
            if fcComplete then fcComplete() end
        end
    end)
end

-- ============================================
-- OPTIMISATIONS
-- ============================================

-- Désactiver les hooks pour optimiser
function SPL:DisableHooks()
    if not self.Config.HooksToDisable then return end
    
    for _, sHookName in ipairs(self.Config.HooksToDisable) do
        local tHooks = hook.GetTable()[sHookName]
        if tHooks then
            self.DisabledHooks[sHookName] = self.DisabledHooks[sHookName] or {}
            for sName, fcCallback in pairs(tHooks) do
                if isstring(sName) and not string.StartWith(sName, "SPL:") then
                    self.DisabledHooks[sHookName][sName] = fcCallback
                    hook.Remove(sHookName, sName)
                end
            end
        end
    end
end

-- Réactiver les hooks
function SPL:EnableHooks()
    for sHookName, tCallbacks in pairs(self.DisabledHooks) do
        for sName, fcCallback in pairs(tCallbacks) do
            hook.Add(sHookName, sName, fcCallback)
        end
    end
    self.DisabledHooks = {}
end

-- ============================================
-- SONS
-- ============================================

function SPL:PlaySound(sType)
    local sSound = self.Config.Sounds[sType]
    if sSound then
        surface.PlaySound(sSound)
    end
end

