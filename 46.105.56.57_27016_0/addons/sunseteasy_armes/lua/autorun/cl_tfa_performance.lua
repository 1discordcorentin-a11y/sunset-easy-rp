-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/autorun/cl_tfa_performance.lua
-- TFA WEAPONS CLIENT PERFORMANCE OPTIMIZATION
-- For 100 players DarkRP server
-- Reduces visual effects that cause lag on weak PCs

if SERVER then
    AddCSLuaFile()
    return
end

print("[TFA Client Perf] Loading client-side optimizations...")

-- =====================================================
-- CONFIGURATION
-- =====================================================
local CONFIG = {
    WMODEL_RENDER_DISTANCE = 1500,
    WMODEL_RENDER_DISTANCE_SQR = 1500 * 1500,
}

-- =====================================================
-- DOUILLES : zero douille (serveur easy RP). Annule toute creation de
-- douille Lua TFA (en plus du blocage de l'event moteur 5004 dans la base
-- et de LuaShellEject=false cote serveur).
-- =====================================================
hook.Add("TFA_MakeShell", "TFA_Perf_NoShells", function() return false end)

-- =====================================================
-- DYNAMIC LIGHTS (muzzle) : desactivees A LA SOURCE dans la base TFA
-- (tfa/muzzleflash_base.lua -> EFFECT.UseDynamicLight = false).
-- On a RETIRE l'ancien override global de DynamicLight() qui appelait
-- debug.getinfo() a CHAQUE lumiere dynamique du jeu (anti-pattern couteux).
-- =====================================================

-- =====================================================
-- DISABLE SHELL EJECTION ON WEAPON DEPLOY (not every frame!)
-- =====================================================
hook.Add("PlayerSwitchWeapon", "TFA_Client_DisableShells", function(ply, oldWep, newWep)
    if ply ~= LocalPlayer() then return end
    if not IsValid(newWep) then return end
    
    if newWep.IsTFAWeapon or string.find(newWep:GetClass() or "", "tfa_") then
        newWep.LuaShellEject = false
        newWep.Blowback_Shell_Enabled = false
        newWep.EjectionSmokeEnabled = false
        newWep.SmokeParticle = ""
    end
end)

-- Also apply on spawn
hook.Add("InitPostEntity", "TFA_Client_InitDisableShells", function()
    timer.Simple(2, function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and (wep.IsTFAWeapon or string.find(wep:GetClass() or "", "tfa_")) then
            wep.LuaShellEject = false
            wep.Blowback_Shell_Enabled = false
            wep.EjectionSmokeEnabled = false
            wep.SmokeParticle = ""
        end
    end)
end)

-- =====================================================
-- SUNSET PERF 24/09/2026 : les anciens hooks PreDrawOpaqueRenderables /
-- PostPlayerDraw (flag wep.WElements_TempDisabled) sont retires : la base TFA
-- ne lisait jamais ce flag, ils ne cullaient donc rien. Le LOD distance est
-- desormais fait directement dans SWEP:DrawWorldModel de la base
-- (sunseteasy_arme_tfa/.../tfa_gun_base/client/mods.lua), qui lit le convar
-- cl_tfa_perf_wmodel_distance ci-dessous (0 = LOD desactive).
-- =====================================================

-- =====================================================
-- CLIENT CONVARS - Read only on change, not every frame
-- =====================================================
CreateClientConVar("cl_tfa_perf_wmodel_distance", "1500", true, false, "Distance to render other players' weapon attachments")

cvars.AddChangeCallback("cl_tfa_perf_wmodel_distance", function(name, old, new)
    local dist = tonumber(new) or 1500
    CONFIG.WMODEL_RENDER_DISTANCE = dist
    CONFIG.WMODEL_RENDER_DISTANCE_SQR = dist * dist
    print("[TFA Client Perf] WElements render distance updated to: " .. dist)
end)

-- =====================================================
-- SONS D'ARMES TFA : coupe NETTE au-dela de sv_tfa_sound_maxdist.
-- Le FONDU progressif + le -30% de volume sont faits A LA SOURCE
-- (aaa_tfa_soundlevel.lua : on abaisse level/volume des soundscripts a
-- l'enregistrement). Modifier le volume d'un soundscript ici NE MARCHE PAS,
-- donc on ne fait QUE couper net les tirs trop lointains (filet de securite ;
-- le serveur ne les envoie deja plus, cf. EmitSoundNet).
-- =====================================================
local sndmaxcv

hook.Add("EntityEmitSound", "TFA_Perf_WeaponSoundCutoff", function(data)
    local ent = data.Entity
    if not IsValid(ent) then return end
    if not (ent.IsTFAWeapon or string.find(ent:GetClass() or "", "tfa_")) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    sndmaxcv = sndmaxcv or GetConVar("sv_tfa_sound_maxdist")
    local maxd = sndmaxcv and sndmaxcv:GetFloat() or 0
    if maxd <= 0 then return end

    local pos = data.Pos
    if not pos or pos == vector_origin then pos = ent:GetPos() end
    if lp:EyePos():DistToSqr(pos) > maxd * maxd then
        return false -- trop loin : silence
    end
end)

print("[TFA Client Perf] Client optimizations loaded!")
print("[TFA Client Perf] DISABLED: Dynamic Lights, Smoke, Shell Ejection")
print("[TFA Client Perf] Sons armes: fondu/-30% a la source (aaa_tfa_soundlevel.lua), coupe nette=sv_tfa_sound_maxdist")
print("[TFA Client Perf] WElements render distance: " .. CONFIG.WMODEL_RENDER_DISTANCE .. " units")

