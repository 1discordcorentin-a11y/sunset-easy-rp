-- oink.industries
-- lua source: addons/opti_sunset_characterscreator/lua/sunset_characterscreator/sh_config.lua
SCC = SCC or {}
SCC.Config = SCC.Config or {}

-- Name of this server
SCC.Config.ServerName = "Sunset EasyRP"

-- Logo affiché en haut à gauche du menu (même logo que le playerload).
-- Si l'image ne charge pas, le nom du serveur est affiché à la place.
SCC.Config.LogoURL = "https://i.imgur.com/iSbIve0.png"

-- Max char for the firstname
SCC.Config.MaxCharFirstName = 10

-- Max char for the lastname
SCC.Config.MaxCharLastName = 10

-- Mots interdits communs au PRÉNOM et au NOM DE FAMILLE.
-- Détection insensible à la casse et même en plein milieu d'un mot
-- (ex : "bitexx" est bloqué par "bite").
-- Beaucoup d'entrées sont des RACINES : "encul" bloque encule/enculé/enculer,
-- "salop" bloque salope/salopard/saloperie, "merd" bloque merde/merdeux/merdique,
-- "fuck" bloque fuck/fucker/motherfucker, etc. (couvre aussi les accents).
-- /!\ C'est une recherche par fragment : évitez les fragments trop courts
-- qui se retrouvent dans de vrais prénoms. Exemples volontairement EXCLUS :
--   "nique" -> bloquerait Monique / Dominique / Véronique
--   "con"   -> bloquerait Connor / Conan
--   "nig"   -> bloquerait Nigel
-- Quelques entrées peuvent toucher de rares noms de famille (ex : "cretin",
-- "pedo" -> Pedone) : à retirer si un de vos joueurs est concerné.
SCC.Config.DisableWords = {
    -- Vulgarités / insultes (FR)
    "bite", "pute", "putain", "putasse", "pouffiasse", "salop", "salaud",
    "connard", "conard", "connasse", "conasse", "couillon", "couille", "ducon",
    "encul", "enfoire", "foutre", "branl", "trouduc", "merd", "batard",
    "chiotte", "raclure", "ordure", "grognasse", "morpion", "boloss", "cassos",
    "abruti", "cretin", "debile", "attarde", "mongol", "triso", "fdp", "ntm",
    "tagueule",
    -- Anatomie / sexe explicite
    "chatte", "zboub", "zgeg", "zgueg", "teub", "teuch", "penis", "vagin",
    "nichon", "nibard", "burnes", "fellat", "masturb", "sodom", "ejacul",
    "orgasme", "suceur", "suceuse", "sexe", "violeur", "violer", "pedo",
    "pedophil", "pedocriminel", "porn",
    -- Slurs LGBT
    "pedale", "tafiole", "tarlou", "fiotte", "gouine",
    -- Vulgarités / insultes (EN)
    "fuck", "shit", "bitch", "bastard", "cunt", "asshole", "jackass", "dumbass",
    "douchebag", "whore", "slut", "skank", "faggot", "wanker", "dickhead",
    "pussy", "prick", "twat", "bollocks", "retard", "rapist",
    -- Racisme / haine / nazisme
    "adolf", "hitler", "fuhrer", "nazi", "gestapo", "swastika", "kkk",
    "mussolini", "goebbels", "himmler", "stalin", "petain", "daesh",
    "terroriste", "negro", "negre", "nigger", "nigga", "macaque", "raton",
    "bamboula", "chinetoque", "bougnoul", "youpin", "bicot", "feuj", "facho",
    "fascist",
}

-- Mots interdits SPÉCIFIQUES au prénom (s'ajoutent à DisableWords ci-dessus)
SCC.Config.DisableWordsFirstName = {
    "jeancule",
}

-- Mots interdits SPÉCIFIQUES au nom de famille (s'ajoutent à DisableWords)
SCC.Config.DisableWordsLastName = {
}

-- Jobs who the model is set
SCC.Config.JobsSetModel = {
    ["Citoyen"] = true
}

-- Ranks who have access to the character 3
SCC.Config.RanksAccessCharThree = {
    
    ["superadmin"] = true,
    ["viplegendary"] = true,
    ["vipdiamond"] = true,
    ["vipor"] = true,

}

-- Enable/Disable the logs on the server
SCC.Config.EnableServerLogs = true

-- Distance to see the 3D2D of the NPC
SCC.Config.DistanceNPC3D2D = 500 ^ 2

-- List of the models available for the characters
SCC.Config.ModelsAvailable = {

    "models/player/Group01/Female_01.mdl",
    "models/player/Group01/Female_02.mdl",
    "models/player/Group01/Female_03.mdl",
    "models/player/Group01/Female_04.mdl",
    "models/player/Group01/Female_06.mdl",
    "models/player/group01/male_01.mdl",
    "models/player/Group01/Male_02.mdl",
    "models/player/Group01/male_03.mdl",
    "models/player/Group01/Male_04.mdl",
    "models/player/Group01/Male_05.mdl",
    "models/player/Group01/Male_06.mdl",
    "models/player/Group01/Male_07.mdl",
    "models/player/Group01/Male_08.mdl",
    "models/player/Group01/Male_09.mdl"

}

-- ============================================================
-- VALIDATION DES NOMS (partagé client + serveur, source unique)
-- ============================================================

-- Caractères autorisés dans un nom : lettres (accents compris), tiret et
-- apostrophe pour les noms composés (Jean-Pierre, D'Artagnan). Tout le reste
-- (espaces, chiffres, ponctuation, symboles, emojis) est refusé.
function SCC:IsNameCharsValid(sName)

    if not isstring(sName) then return false end

    -- Espace / tabulation / retour à la ligne interdits
    if string.find(sName, "%s") then return false end
    -- Chiffres interdits
    if string.find(sName, "%d") then return false end
    -- Caractères de contrôle interdits
    if string.find(sName, "%c") then return false end
    -- Ponctuation / symboles interdits, SAUF le tiret et l'apostrophe.
    -- (les octets accentués UTF-8 ne sont pas de la ponctuation en locale C,
    --  donc é/à/ç... passent sans souci)
    if string.find(string.gsub(sName, "[%-']", ""), "%p") then return false end
    -- Doit contenir au moins une vraie lettre (ASCII a-z ou octet accentué),
    -- sinon un nom comme "--" ou "''" passerait
    if not string.find(sName, "%a") and not string.find(sName, "[\128-\255]") then
        return false
    end

    return true

end

-- Renvoie true si le nom contient un mot interdit (DisableWords + liste
-- spécifique optionnelle). Recherche insensible à la casse et "plain"
-- (4e arg = true) pour empêcher toute injection de pattern Lua via le nom.
function SCC:ContainsBlockedWord(sName, tExtra)

    if not isstring(sName) then return true end

    local sLower = string.lower(sName)

    local function scan(tList)
        if not istable(tList) then return false end
        for _, sWord in ipairs(tList) do
            if isstring(sWord) and sWord ~= ""
                and string.find(sLower, string.lower(sWord), 1, true) then
                return true
            end
        end
        return false
    end

    if scan(SCC.Config.DisableWords) then return true end
    if scan(tExtra) then return true end

    return false

end

