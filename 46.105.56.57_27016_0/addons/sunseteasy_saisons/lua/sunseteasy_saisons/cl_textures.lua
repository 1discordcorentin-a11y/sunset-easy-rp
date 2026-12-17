-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_textures.lua
--[[
    SunsetEasyRP - Saisons
    Client : textures de saison de la carte (vegetation d'automne, neige)

    On ne touche pas a la carte : pour chaque materiau liste dans cartes/<carte>*.lua, la texture
    ($basetexture / $basetexture2) est remplacee en memoire par sa version de saison fournie par
    l'addon, puis remise a l'identique hors periode ou si le joueur coupe l'option.
    Une texture pas encore telechargee n'est jamais appliquee (pas de damier violet).
]]--

local tOriginaux = {}     -- [nom du materiau] = { [cle] = ITexture d'origine }
local bApplique = false
local CLES = { "$basetexture", "$basetexture2" }

local function Normaliser(s)
    return string.lower(string.gsub(s or "", "\\", "/"))
end

-- Tables de la saison en cours : la carte elle-meme pour l'automne, .hiver pour l'hiver
local function Source()
    local tCarte = SunsetSaisons:Carte()
    if not tCarte then return nil end
    if SunsetSaisons.bHiver then return tCarte.hiver end
    return tCarte
end

local function Appliquer()
    local tCarte = Source()
    if not tCarte or not tCarte.textures or not tCarte.materiaux then return end
    local iCount = 0
    for _, sNom in ipairs(tCarte.materiaux) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            for _, sCle in ipairs(CLES) do
                local tex = mat:GetTexture(sCle)
                if tex and not tex:IsError() then
                    local sCible = tCarte.textures[Normaliser(tex:GetName())]
                    if sCible and file.Exists("materials/" .. sCible .. ".vtf", "GAME") then
                        tOriginaux[sNom] = tOriginaux[sNom] or {}
                        if not tOriginaux[sNom][sCle] then tOriginaux[sNom][sCle] = tex end
                        mat:SetTexture(sCle, sCible)
                        iCount = iCount + 1
                    end
                end
            end
        end
    end
    bApplique = true
    if SunsetSaisons.Config.Debug then SunsetSaisons:Log("%d texture(s) de saison appliquee(s)", iCount) end
end

local function Restaurer()
    for sNom, tCles in pairs(tOriginaux) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            for sCle, tex in pairs(tCles) do
                mat:SetTexture(sCle, tex)
            end
        end
    end
    tOriginaux = {}
    bApplique = false
end

local sAppliquee

local function MettreAJour()
    local bVoulu = SunsetSaisons.bActif and SunsetSaisons.CV.textures:GetBool()
    local sSaison = SunsetSaisons:Saison()
    if bApplique and sAppliquee ~= sSaison then Restaurer() end
    if bVoulu then
        Appliquer()   -- sans risque si deja applique : les textures de saison ne sont pas dans la table
        sAppliquee = sSaison
    elseif bApplique then
        Restaurer()
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Textures", MettreAJour)
cvars.AddChangeCallback("saisons_textures", function() MettreAJour() end, "SunsetSaisons:Textures")

-- les fichiers telecharges en cours de partie : on retente une fois un peu plus tard
hook.Add("InitPostEntity", "SunsetSaisons:Textures", function()
    timer.Simple(15, MettreAJour)
end)

