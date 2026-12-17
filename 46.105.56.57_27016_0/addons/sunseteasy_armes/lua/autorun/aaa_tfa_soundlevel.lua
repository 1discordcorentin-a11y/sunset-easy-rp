-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/autorun/aaa_tfa_soundlevel.lua
--[[
    TFA - Niveau sonore des armes (portee + volume) A LA SOURCE

    POURQUOI ICI ET COMME CA : les tirs TFA sont des SOUNDSCRIPTS enregistres
    via sound.Add avec "level" = 120 (TFA.AddFireSound) voire 1000 sur certains
    packs => quasi AUCUNE attenuation => "aussi fort de pres que de loin".
    Et modifier data.Volume / data.SoundLevel dans EntityEmitSound est IGNORE
    pour un soundscript (les proprietes du script gagnent). La SEULE methode
    fiable est d'abaisser le "level" (et le volume) A L'ENREGISTREMENT.

    Ce fichier est prefixe "aaa_" pour charger TOT (avant que TFA enregistre ses
    sons) et wrappe sound.Add : tout son d'arme voit son level plafonne et son
    volume reduit. Le moteur fait alors un vrai fondu progressif avec la distance.

    --> Pour ajuster : change LEVEL_CAP (plus bas = porte moins loin / fond plus
        vite) puis RESTART le serveur (les sons sont fixes au chargement).
        La coupe NETTE finale reste le convar sv_tfa_sound_maxdist (a chaud).
]]--

local LEVEL_CAP = 80    -- niveau (dB) max des sons d'armes. 75=piece, 90=moyen, 120=defaut TFA.
local VOL_MUL   = 0.7   -- -30% de volume sur toutes les armes

local orig_sound_Add = sound.Add

local function isWeaponSound(data)
    local w = data.sound
    if istable(w) then w = w[1] end
    if isstring(w) and string.find(string.lower(w), "weapons/", 1, true) then
        return true
    end

    local n = string.lower(tostring(data.name or ""))
    if string.find(n, "tfa", 1, true) or string.find(n, "ins2", 1, true)
        or string.find(n, "m9k", 1, true) or string.find(n, "arccw", 1, true)
        or string.find(n, "cw_", 1, true) or string.find(n, "fas", 1, true) then
        return true
    end

    return false
end

function sound.Add(data)
    if istable(data) and isWeaponSound(data) then
        -- On ne touche QUE les sons bruyants/longue-portee = les TIRS
        -- (TFA.AddFireSound -> level 120, certains 1000). Les sons de RECHARGE
        -- et foley (TFA.AddWeaponSound -> level 80) restent INTACTS, sinon le
        -- -30% les rendait quasi inaudibles.
        if (tonumber(data.level) or 75) > LEVEL_CAP then
            data.level = LEVEL_CAP
            data.volume = (tonumber(data.volume) or 1) * VOL_MUL
        end
    end

    return orig_sound_Add(data)
end

print(("[TFA Sound] sound.Add wrappe : armes -> level max %d, volume x%.2f"):format(LEVEL_CAP, VOL_MUL))

