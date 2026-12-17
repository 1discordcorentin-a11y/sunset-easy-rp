-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/autorun/sv_tfa_performance.lua
-- TFA WEAPONS PERFORMANCE OPTIMIZATION
-- For 100 players DarkRP server
-- This file overrides expensive features on ALL TFA weapons
-- Place in: lua/autorun/

AddCSLuaFile()

if SERVER then
    print("[TFA Perf] Loading server-side optimizations...")
    
    -- Hook to modify weapons when they're created
    hook.Add("WeaponEquip", "TFA_Performance_Override", function(weapon, owner)
        if not IsValid(weapon) then return end
        if not weapon.IsTFAWeapon and not string.find(weapon:GetClass() or "", "tfa_") then return end
        
        -- =====================================================
        -- DISABLE PENETRATION (saves 4000+ traces/sec with 100 players)
        -- =====================================================
        weapon.MaxPenetrationCounter = 0
        weapon.Penetration = false
        weapon.PenetrationPower = 0
        
        -- =====================================================
        -- DISABLE RICOCHETS
        -- =====================================================
        weapon.Ricochet = false
        weapon.RicochetChance = 0
        weapon.RicochetCoin = false
        
        -- =====================================================
        -- DISABLE LUA SHELL EJECTION (saves entity creation)
        -- =====================================================
        weapon.LuaShellEject = false
        weapon.Blowback_Shell_Enabled = false
        weapon.EjectionSmokeEnabled = false
        
        -- =====================================================
        -- DISABLE WEAPON JAMMING
        -- =====================================================
        weapon.CanJam = false
        weapon.JamChance = 0
        
        -- =====================================================
        -- DISABLE SPREAD RECOVERY (saves continuous calculations)
        -- =====================================================
        if weapon.Primary then
            weapon.Primary.SpreadRecovery = 0
            weapon.Primary.SpreadIncrement = 0
            weapon.Primary.SpreadMultiplierMax = 1
        end
        
        -- =====================================================
        -- NORMALIZE MOVE SPEED (removes hooks)
        -- =====================================================
        weapon.MoveSpeed = 1
        weapon.IronSightsMoveSpeed = 1
        
        -- =====================================================
        -- DAMAGE TYPE: DMG_BULLET only (no door opening)
        -- DMG_BULLET works on: Players, NPCs, Vehicles, Props
        -- Does NOT open doors (that's DMG_AIRBOAT)
        -- =====================================================
        weapon.DamageType = DMG_BULLET
        if weapon.Primary then
            weapon.Primary.DamageType = DMG_BULLET
            weapon.Primary.DamageTypeHandled = nil  -- Let TFA handle normally with DMG_BULLET
        end
        
        -- =====================================================
        -- DISABLE GRENADE LAUNCHER SECONDARY
        -- =====================================================
        if weapon.Secondary then
            weapon.Secondary.Grenade = false
            weapon.Secondary.GrenadeLauncher = false
        end
        
        -- =====================================================
        -- REDUCE TRACER FREQUENCY (1 in 5 shots)
        -- =====================================================
        if weapon.TracerCount and weapon.TracerCount < 5 then
            weapon.TracerCount = 5
        end
        
        -- =====================================================
        -- DISABLE MUZZLE SMOKE
        -- =====================================================
        weapon.SmokeParticle = ""
        weapon.EjectionSmokeEnabled = false
        
        -- =====================================================
        -- DISABLE DYNAMIC LIGHTS
        -- =====================================================
        weapon.MuzzleDynamicLight = false
        weapon.DynamicLightEnabled = false
    end)
    
    -- Also apply to weapons already in the world
    hook.Add("InitPostEntity", "TFA_Performance_Init", function()
        timer.Simple(5, function()
            for _, wep in ipairs(ents.GetAll()) do
                if IsValid(wep) and wep:IsWeapon() then
                    if wep.IsTFAWeapon or string.find(wep:GetClass() or "", "tfa_") then
                        hook.Run("WeaponEquip", wep, wep:GetOwner())
                    end
                end
            end
            print("[TFA Perf] Applied optimizations to all existing weapons")
        end)
    end)
    
    print("[TFA Perf] Server optimizations loaded!")
end

-- =====================================================
-- SUNSET PERF 24/09/2026 : ancien hook "TFABaseLoaded" (TFA.Penetration.Enabled)
-- retire : ce hook n'existe pas dans TFA 4.7.9.7 et TFA.Penetration non plus,
-- il ne coupait donc RIEN. De meme, les champs d'instance ci-dessus
-- (MaxPenetrationCounter, Penetration, PenetrationPower, Ricochet...) sont
-- ignores par la base (elle lit Primary_TFA via GetStatL). La VRAIE coupure est
-- le convar sv_tfa_bullet_penetration, force a 0 plus bas (bloc InitPostEntity).
-- =====================================================

-- =====================================================
-- ConVars for server operators
-- =====================================================
if SERVER then
    -- SUNSET PERF 24/09/2026 : faux convars sv_tfa_penetration / sv_tfa_ricochet /
    -- sv_tfa_movespeed retires : aucun code ne les lisait (noms inexistants dans
    -- la base). Vrais noms : sv_tfa_bullet_penetration (force a 0 plus bas),
    -- sv_tfa_bullet_ricochet (deja 0 par defaut dans la base), sv_tfa_weapon_weight.
    -- sv_tfa_jamming est un vrai nom de la base : conserve (cree ici avant elle).
    CreateConVar("sv_tfa_jamming", "0", FCVAR_ARCHIVE + FCVAR_REPLICATED, "Enable weapon jamming")

    -- Distance max a laquelle on entend les armes TFA (coupe reseau cote base +
    -- coupe nette cote client). 0 = illimite.
    CreateConVar("sv_tfa_sound_maxdist", "3000", FCVAR_ARCHIVE + FCVAR_REPLICATED, "Distance max audible des armes TFA")

    -- NB : le FONDU (niveau sonore) est desormais fait A LA SOURCE dans
    -- aaa_tfa_soundlevel.lua (constante LEVEL_CAP, car modifier un soundscript a
    -- l'emission ne marche pas). Pour changer la portee du fondu -> editer
    -- LEVEL_CAP la-bas + restart. Ici on ne garde que la coupe nette (maxdist).
end

-- =====================================================
-- PORTES : desactive le systeme TFA "tirer pour defoncer les portes".
-- C'EST le vrai responsable (SWEP.MainBullet:HandleDoor dans la base, santé
-- porte 250). Le convar sv_tfa_bullet_doordestruction est a 1 par defaut =>
-- toutes les armes cassent les portes en tirant. On le force a 0 -> AUCUNE arme
-- ne peut plus. (A mettre AUSSI dans server.cfg : sv_tfa_bullet_doordestruction 0)
-- NB: pas l'ammo ni la force ; HandleDoor bypassait le hook Lua EntityTakeDamage.
-- =====================================================
if SERVER then
    hook.Add("InitPostEntity", "TFA_Perf_NoDoorDestruction", function()
        timer.Simple(2, function()
            if GetConVar("sv_tfa_bullet_doordestruction") then
                RunConsoleCommand("sv_tfa_bullet_doordestruction", "0")
                print("[TFA Perf] sv_tfa_bullet_doordestruction force a 0 (portes incassables au tir)")
            end
            -- SUNSET PERF 24/09/2026 : coupe REELLEMENT la penetration des balles
            -- (1 par defaut dans la base) : supprime 3-20 traces + 2 FireBullets +
            -- un effet reseau tfa_penetrate par balle qui touche une surface.
            if GetConVar("sv_tfa_bullet_penetration") then
                RunConsoleCommand("sv_tfa_bullet_penetration", "0")
                print("[TFA Perf] sv_tfa_bullet_penetration force a 0 (pas de balles a travers les murs)")
            end
            -- SUNSET PERF 24/09/2026 : decal de sortie de penetration inutile sans penetration.
            if GetConVar("sv_tfa_fx_penetration_decal") then
                RunConsoleCommand("sv_tfa_fx_penetration_decal", "0")
            end
            -- Decommente pour empecher aussi le bash de portes en melee :
            -- if GetConVar("sv_tfa_melee_doordestruction") then RunConsoleCommand("sv_tfa_melee_doordestruction", "0") end
        end)
    end)
end

-- =====================================================
-- DEGATS FIXES (10/12/2026) : TFA multiplie chaque balle (et chaque coup de
-- melee) par un nombre au hasard entre sv_tfa_damage_mult_min et
-- sv_tfa_damage_mult_max (0,95 et 1,05 par defaut). On force les deux a 1 :
-- une arme fait toujours ses degats exacts, donc toujours le meme nombre de
-- balles pour tuer.
-- =====================================================
if SERVER then
    local function SunsetDegatsFixes()
        for _, nom in ipairs({ "sv_tfa_damage_mult_min", "sv_tfa_damage_mult_max" }) do
            local cv = GetConVar(nom)
            if cv and cv:GetFloat() ~= 1 then
                RunConsoleCommand(nom, "1")
                print("[TFA Perf] " .. nom .. " force a 1 (degats sans hasard)")
            end
        end
    end
    hook.Add("InitPostEntity", "TFA_Perf_DegatsFixes", function()
        timer.Simple(2, SunsetDegatsFixes)
    end)
    -- lua refresh : applique tout de suite. Au demarrage, les convars TFA
    -- n'existent pas encore ici : c'est le hook InitPostEntity qui s'en charge.
    SunsetDegatsFixes()
end

print("[TFA Perf] Performance configuration loaded")
print("[TFA Perf] DISABLED: Penetration, Ricochets, Jamming, Door Opening, Shell Ejection, Smoke")
print("[TFA Perf] KEPT: DMG_BULLET for Players/NPCs/Vehicles/Props")

