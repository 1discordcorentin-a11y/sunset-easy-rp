-- oink.industries
-- lua source: addons/sunseteasy_random/lua/autorun/sunseteasy_random_mute_tools.lua
-- =====================================================================
--  Sunset EasyRP — Divers (sunseteasy_random)
--  SILENCE TOOLGUN / GRAVITY GUN / PHYSGUN.
--
--  Coupe les bruits émis par :
--    - le Tool Gun        (gmod_tool)
--    - la Gravity Gun     (weapon_physcannon)
--    - le Physics Gun     (weapon_physgun)  -- l'outil de build "blue beam"
--
--  Méthode : hook EntityEmitSound qui renvoie false pour annuler le son.
--  Tourne CÔTÉ CLIENT (coupe ce que le joueur entend, y compris ses
--  propres sons prédits localement) ET CÔTÉ SERVEUR (évite même de les
--  réseauter aux autres). Fichier partagé dans lua/autorun/ = les deux.
--
--  Seuls les sons de ces armes sont visés : pas touche aux pas, voix,
--  cris de douleur, etc. d'un joueur qui tient l'une de ces armes.
-- =====================================================================

local CONFIG = {
    mute_toolgun   = true,  -- gmod_tool
    mute_gravgun   = true,  -- weapon_physcannon (la vraie "gravity gun" HL2)
    mute_physgun   = true,  -- weapon_physgun    (le gun de build sandbox)
}

-- Armes dont on coupe les sons (rempli selon la config).
local MUTED_WEAPONS = {}
if CONFIG.mute_toolgun then MUTED_WEAPONS["gmod_tool"]        = true end
if CONFIG.mute_gravgun then MUTED_WEAPONS["weapon_physcannon"] = true end
if CONFIG.mute_physgun then MUTED_WEAPONS["weapon_physgun"]    = true end

-- Motifs de NOM de son (en minuscule) propres à ces armes. Repli au cas où
-- un son serait émis sans passer par l'entité de l'arme. Le physgun ET la
-- gravity gun puisent tous deux dans "weapons/physcannon/..." + soundscripts
-- "Weapon_PhysCannon.*" / "Weapon_Physgun.*".
local MUTED_SOUND_PATTERNS = {}
if CONFIG.mute_gravgun or CONFIG.mute_physgun then
    MUTED_SOUND_PATTERNS[#MUTED_SOUND_PATTERNS + 1] = "physcannon"
    MUTED_SOUND_PATTERNS[#MUTED_SOUND_PATTERNS + 1] = "physgun"
end

-- Canal des sons d'arme (sécurise le cas "son émis par le joueur" pour ne
-- couper QUE le bruit de l'arme, pas les pas/douleur/voix du joueur).
local CHAN_WEAPON = CHAN_WEAPON or 1

local function matchesPattern(name)
    if name == "" then return false end
    for i = 1, #MUTED_SOUND_PATTERNS do
        if string.find(name, MUTED_SOUND_PATTERNS[i], 1, true) then
            return true
        end
    end
    return false
end

local function shouldMute(data)
    local ent = data.Entity

    if IsValid(ent) then
        -- 1) Le son est émis par l'arme elle-même.
        if MUTED_WEAPONS[ent:GetClass()] then
            return true
        end

        -- 2) Le son est émis par le joueur qui tient l'arme : on ne coupe
        --    que le canal "arme" (sinon on muterait ses pas, sa douleur…).
        if ent:IsPlayer() and data.Channel == CHAN_WEAPON then
            local wep = ent:GetActiveWeapon()
            if IsValid(wep) and MUTED_WEAPONS[wep:GetClass()] then
                return true
            end
        end
    end

    -- 3) Repli par nom de son (gravity gun / physgun).
    if #MUTED_SOUND_PATTERNS > 0 then
        if matchesPattern(string.lower(data.SoundName or "")) then return true end
        if matchesPattern(string.lower(data.OriginalSoundName or "")) then return true end
    end

    return false
end

hook.Add("EntityEmitSound", "sunseteasy_random_mute_tools", function(data)
    if shouldMute(data) then
        return false -- annule la lecture du son
    end
end)

