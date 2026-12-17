-- oink.industries
-- lua source: addons/aaa_sunset_fontopti/lua/autorun/client/aaa_sunset_fontopti.lua
--[[---------------------------------------------------------------------------
    Sunset - Optimisation des polices (client)

    POURQUOI CET ADDON
    Les clients 32-bit crashent sur le serveur. Le console.log donne la cause
    exacte :

        CFontTextureRegen: Failed to allocate 33554432 bytes for 4096x2048 texture!
        CTexture::ReconstructPartialTexture null image data? Out of memory?

    GMod veut 32 Mo d'un seul bloc pour agrandir son atlas de polices. A ce
    moment-la il ne reste que ~15 Mo contigus : echec, puis textures roses,
    puis crash.

    Les addons du serveur declarent 344 polices, dont 63 en "extended = true".
    Une police extended charge tout l'Unicode au lieu du jeu latin, soit ~10x
    plus de glyphes. C'est le principal responsable de la taille de l'atlas.

    CE QUE FAIT CET ADDON
    Il intercepte surface.CreateFont et force extended = false, SAUF pour les
    polices qui affichent du texte ecrit par les joueurs (pseudos, rapports,
    noms de gangs) : celles-la gardent l'Unicode complet.

    Aucun addon n'est modifie : tout passe par ce seul fichier, qui survit
    aux mises a jour des scripts payants et se desactive en une ligne.

    EFFET DE BORD POSSIBLE
    Une police passee en latin affichera des carres a la place des caracteres
    exotiques (cyrillique, japonais, emoji). C'est cosmetique, jamais un crash.
    Si tu en reperes une, ajoute son nom dans KEEP_EXTENDED ci-dessous.

    VERIFICATION EN JEU
        sunset_fontopti_stats     -> ce qui a ete modifie
---------------------------------------------------------------------------]]

if not CLIENT then return end

SunsetFontOpti = SunsetFontOpti or {}

local CFG = {
    -- Interrupteur principal. false = l'addon ne fait plus rien.
    enabled = true,

    -- Passe les polices en jeu latin. C'est LE gain (-56% de glyphes estimes).
    -- Sans risque de mise en page : la taille du texte ne change pas.
    forceLatin = true,

    -- Unifie les familles generiques (Tahoma/Arial/Roboto/... -> une seule).
    -- DESACTIVE : changer de famille change la largeur du texte, donc
    -- certains menus peuvent deborder ou couper. A n'activer qu'avec une
    -- passe visuelle derriere.
    unifyFamilies = false,
    unifiedFamily = "Roboto",

    -- Aligne les tailles sur une echelle commune.
    -- DESACTIVE pour la meme raison : ca decale les mises en page.
    snapSizes = false,

    -- Affiche un resume dans la console au chargement.
    verbose = true,
}

SunsetFontOpti.Config = CFG

--[[ Polices qui DOIVENT garder l'Unicode complet.
     Elles affichent du texte saisi par des joueurs : un pseudo russe ou un
     nom de gang avec des symboles doit rester lisible. ]]
local KEEP_EXTENDED = {
    -- gms_police : seules ces polices servent a saisir ou relire du texte
    -- libre (redaction de rapport, casier, permis, liste des rapports).
    -- Verifie fichier par fichier : les 15 autres rpt_font_* n'affichent
    -- que des libelles traduits fixes, elles passent donc en latin.
    ["rpt_font_7"] = true,   -- cl_rpt_report / criminal / license / listreport
    ["rpt_font_8"] = true,   -- cl_rpt_report
    ["rpt_font_9"] = true,   -- cl_rpt_listreport
    ["rpt_font_10"] = true,  -- cl_rpt_listreport
    ["rpt_font_11"] = true,  -- cl_rpt_license
    ["rpt_font_13"] = true,  -- cl_rpt_listreport
    ["rpt_font_20"] = true,  -- cl_rpt_report
    ["rpt_font_21"] = true,  -- cl_rpt_report

}

-- Prefixes : toute police dont le nom commence par l'un d'eux garde l'Unicode.
local KEEP_PREFIX = {
    "BRS_Announce_",   -- annonces de gangs (noms choisis par les joueurs)
    "BRS_ZoneHUD_",    -- HUD de territoire (idem)
}

--[[ Motifs generiques : toute police dont le nom evoque du texte joueur.
     Complete la liste ci-dessus sans avoir a nommer chaque police. ]]
local KEEP_PATTERNS = {
    "chat", "nick", "pseudo", "player", "joueur", "scoreboard",
    "name", "nom", "report", "rapport", "message",
}

-- Familles considerees comme interchangeables (utilisees si unifyFamilies).
local GENERIC_FAMILIES = {
    ["tahoma"] = true, ["arial"] = true, ["arial black"] = true,
    ["verdana"] = true, ["roboto"] = true, ["roboto bold"] = true,
    ["montserrat"] = true, ["montserrat medium"] = true,
    ["montserrat bold"] = true, ["dermadefault"] = true,
    ["georama"] = true, ["georama light"] = true, ["georama medium"] = true,
    ["georama bold"] = true, ["georama black"] = true,
    ["circular std medium"] = true, ["calibri"] = true,
    ["calibri light"] = true, ["callibri"] = true,
    ["open sans condensed"] = true, ["rubik"] = true,
    ["clear sans medium"] = true, ["comic sans ms"] = true,
}

local SIZE_SCALE = { 10, 12, 14, 16, 18, 20, 24, 28, 32, 40, 48, 64, 80, 96 }

-- Statistiques, lisibles en jeu avec sunset_fontopti_stats
local stats = { total = 0, latin = 0, keptExtended = 0, family = 0, size = 0 }
local keptList, changedList = {}, {}

local function needsExtended(sName)
    -- 1. nom exact
    if KEEP_EXTENDED[sName] then return true end

    -- 2. prefixe explicite
    for _, sPrefix in ipairs(KEEP_PREFIX) do
        if string.sub(sName, 1, #sPrefix) == sPrefix then return true end
    end

    -- 3. le nom evoque du texte saisi par un joueur
    local sLower = string.lower(sName)
    for _, sPat in ipairs(KEEP_PATTERNS) do
        if string.find(sLower, sPat, 1, true) then return true end
    end

    return false
end

local function snapSize(iSize)
    if not isnumber(iSize) then return iSize end
    local iBest, iDiff = iSize, math.huge
    for _, v in ipairs(SIZE_SCALE) do
        local d = math.abs(v - iSize)
        if d < iDiff then iBest, iDiff = v, d end
    end
    return iBest
end

local realCreateFont = surface.CreateFont

--[[ Le remplacant. Il ne doit JAMAIS empecher la creation d'une police :
     en cas de pepin on retombe sur l'appel d'origine, intact. ]]
function surface.CreateFont(sName, tData)

    if not CFG.enabled or not istable(tData) or not isstring(sName) then
        return realCreateFont(sName, tData)
    end

    local bOk, tOut = pcall(function()
        -- Copie : on ne modifie pas la table de l'addon appelant, qui
        -- pourrait la reutiliser pour une autre police.
        local t = table.Copy(tData)

        stats.total = stats.total + 1

        if CFG.forceLatin and t.extended == true then
            if needsExtended(sName) then
                stats.keptExtended = stats.keptExtended + 1
                keptList[#keptList + 1] = sName
            else
                t.extended = false
                stats.latin = stats.latin + 1
                changedList[#changedList + 1] = sName
            end
        end

        if CFG.unifyFamilies and isstring(t.font) then
            if GENERIC_FAMILIES[string.lower(t.font)] then
                t.font = CFG.unifiedFamily
                stats.family = stats.family + 1
            end
        end

        if CFG.snapSizes and isnumber(t.size) then
            local iNew = snapSize(t.size)
            if iNew ~= t.size then
                t.size = iNew
                stats.size = stats.size + 1
            end
        end

        return t
    end)

    if not bOk or not istable(tOut) then
        -- Quelque chose a mal tourne : on laisse passer l'appel d'origine.
        return realCreateFont(sName, tData)
    end

    return realCreateFont(sName, tOut)
end

concommand.Add("sunset_fontopti_stats", function()
    MsgC(Color(255, 180, 60), "\n=== Sunset FontOpti ===\n")
    MsgC(Color(200, 200, 200),
        string.format("  actif              : %s\n", CFG.enabled and "oui" or "non"))
    MsgC(Color(200, 200, 200),
        string.format("  polices vues       : %d\n", stats.total))
    MsgC(Color(120, 255, 120),
        string.format("  passees en latin   : %d\n", stats.latin))
    MsgC(Color(255, 220, 120),
        string.format("  gardees en Unicode : %d\n", stats.keptExtended))
    if CFG.unifyFamilies then
        MsgC(Color(200, 200, 200),
            string.format("  familles unifiees  : %d\n", stats.family))
    end
    if CFG.snapSizes then
        MsgC(Color(200, 200, 200),
            string.format("  tailles alignees   : %d\n", stats.size))
    end

    if #keptList > 0 then
        MsgC(Color(255, 220, 120), "\n  Gardees en Unicode :\n")
        for _, v in ipairs(keptList) do
            MsgC(Color(160, 160, 160), "    " .. v .. "\n")
        end
    end
    MsgC(Color(160, 160, 160),
        "\n  Une police affiche des carres ? Ajoute son nom dans KEEP_EXTENDED.\n\n")
end)

hook.Add("InitPostEntity", "SunsetFontOpti:Report", function()
    if not CFG.verbose or not CFG.enabled then return end
    MsgC(Color(255, 180, 60), "[Sunset FontOpti] ")
    MsgC(Color(220, 220, 220), string.format(
        "%d polices traitees - %d passees en latin, %d gardees en Unicode.\n",
        stats.total, stats.latin, stats.keptExtended))
    MsgC(Color(140, 140, 140),
        "[Sunset FontOpti] Detail : sunset_fontopti_stats\n")
end)

