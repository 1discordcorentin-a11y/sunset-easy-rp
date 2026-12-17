-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/autorun/sunseteasy_journal_load.lua
--[[
    SunsetEasyRP - Journaliste
    Loader

    Le metier de journaliste :
      - un appareil photo (modele fait maison, modele de vue avec les mains du
        joueur) : clic gauche = photo, clic droit = viseur (molette = zoom,
        R = filtre couleur / noir et blanc / sepia), R hors viseur = redaction ;
      - les photos partent sur le serveur (pellicule de Config.PhotosMax photos) ;
      - la redaction : la une du journal, on clique sur un texte pour l'ecrire et
        on glisse les photos de la pellicule dans les cadres. Le nom du journal
        (Sunset Easy RP) est fixe, il ne se modifie pas ;
      - une fois publiee, l'edition se vend aux joueurs avec la pile de journaux
        (clic gauche sur un joueur) : l'acheteur recoit un journal qu'il lit en
        cliquant dessus.

    Les SWEPs sont charges automatiquement depuis lua/weapons/.
]]--

SunsetJournal = SunsetJournal or {}

local DIR = "sunseteasy_journal/"
local tShared = { "sh_config.lua", "sh_journal.lua" }
local tClient = { "cl_photos.lua", "cl_rendu.lua", "cl_lecteur.lua", "cl_redaction.lua", "cl_vente.lua", "cl_hud.lua" }
local tServer = { "sv_stockage.lua", "sv_reseau.lua", "sv_vente.lua", "sv_resources.lua" }

if SERVER then
    for _, sFile in ipairs(tShared) do AddCSLuaFile(DIR .. sFile) end
    for _, sFile in ipairs(tClient) do AddCSLuaFile(DIR .. sFile) end
    for _, sFile in ipairs(tShared) do include(DIR .. sFile) end
    for _, sFile in ipairs(tServer) do include(DIR .. sFile) end
else
    for _, sFile in ipairs(tShared) do include(DIR .. sFile) end
    for _, sFile in ipairs(tClient) do include(DIR .. sFile) end
end

