-- oink.industries
-- lua source: addons/sunseteasy_cartepolice/lua/sunseteasy_cartepolice/sh_config.lua
--[[
    SunsetEasyRP - Carte de police
    Configuration
]]--

SunsetCartePolice = SunsetCartePolice or {}
SunsetCartePolice.Config = SunsetCartePolice.Config or {}
local C = SunsetCartePolice.Config

-- Metiers qui recoivent la carte (noms des variables TEAM_ de jobs.lua)
C.Metiers = { "TEAM_POLICE", "TEAM_CHIEF" }

-- Unite affichee sur la carte, d'apres le skin porte : sRankName du skin dans la
-- penderie police (opti_sunseteasy_policesystem, MKPoliceS.Config.ClothesConfig)
C.Unites = {
    Policier = "Police secours",
    CRS = "CRS",
    BAC = "BAC",
    RAID = "RAID",
    BRI = "BRI",
}
-- Skin hors penderie (modele du metier...) : unite par metier, sinon C.UniteDefaut
C.UniteParMetier = {
    TEAM_CHIEF = "Commandement",
}
C.UniteDefaut = "Police secours"

-- Metiers resolus en numeros d'equipe (les TEAM_ n'existent qu'apres DarkRP)
function SunsetCartePolice:Metier(iTeam)
    for _, s in ipairs(C.Metiers) do
        if _G[s] == iTeam then return s end
    end
    return nil
end

