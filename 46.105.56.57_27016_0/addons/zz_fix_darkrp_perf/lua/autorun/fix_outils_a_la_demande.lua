-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_outils_a_la_demande.lua
-- =====================================================================
--  Sunset EasyRP — Pistolet a outils : chaque outil cree a sa 1re utilisation
--
--  SUNSET PERF 27/10/2026 : a sa creation (chaque apparition, chaque
--  changement de metier), le pistolet a outils (gmod_tool) recopie TOUS les
--  outils du serveur (SWEP:InitializeTools : un table.Copy + Init par outil),
--  cote serveur ET chez chaque joueur qui le voit. Mesure (!perf > Memoire,
--  68 joueurs) : 8 Mo et 48 000 tables, ~700 tables par joueur, alors qu'un
--  joueur se sert de deux ou trois outils.
--
--  Ici, le meme outil (meme copie, memes champs SWEP / Owner / Weapon, meme
--  Init) n'est cree que la premiere fois qu'on le demande (self.Tool[mode],
--  GetToolObject). Les addons qui parcourent la liste des outils (SAM, menu
--  FPP) lisent la liste de la classe (weapons.Get / GetStored), inchangee.
--  Coupure : sunset_outils_a_la_demande 0 (pistolets crees ensuite : comme
--  avant ; ceux deja crees gardent leurs outils).
--
--  Fichier partage (serveur + client). Nouveau fichier : pris en compte au
--  prochain redemarrage (les joueurs le recoivent a leur connexion).
-- =====================================================================

AddCSLuaFile()

local cvOn = CreateConVar("sunset_outils_a_la_demande", "1", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "1 = les outils du pistolet a outils sont crees a leur premiere utilisation, 0 = tous a la creation")

local function patch()
    local SWEP = weapons.GetStored("gmod_tool")
    if not istable(SWEP) or not isfunction(SWEP.InitializeTools) then return false end
    if SWEP.SunsetInitializeToolsOrig then return true end

    local fOrig = SWEP.InitializeTools
    SWEP.SunsetInitializeToolsOrig = fOrig

    function SWEP:InitializeTools()
        if not cvOn:GetBool() then return fOrig(self) end

        -- Modeles : la liste de la classe (ou celle deja retenue si on repasse
        -- ici, ex. OnRestore apres une sauvegarde)
        local cur = self.Tool
        local mtCur = getmetatable(cur)
        local tModeles = (mtCur and mtCur.SunsetModeles) or cur
        local owner = self:GetOwner()
        local wep = self

        self.Tool = setmetatable({}, {
            SunsetModeles = tModeles,
            __index = function(t, mode)
                local v = tModeles[mode]
                -- Comme l'original : un modele sans Init n'est pas un outil
                if not istable(v) or not v.Init then return nil end
                local o = table.Copy(v)
                o.SWEP = wep
                o.Owner = owner
                o.Weapon = wep
                rawset(t, mode, o)
                o:Init()
                return o
            end,
        })
    end
    return true
end

-- SUNSET PERF 29/10/2026 : avant meme Initialize, la creation de l'arme (weapons.Get
-- appele par le moteur avec la table de l'entite) recopiait en entier la liste des
-- outils de la classe dans self.Tool. Mesure (29/10, 63 joueurs) : 0,7 ms et 122 Ko
-- de dechets a chaque pistolet a outils cree, donc a chaque apparition de chaque
-- joueur, sur le serveur et chez chaque joueur qui le voit. Or InitializeTools
-- ci-dessus ne s'en sert que comme modeles (copie a la premiere utilisation) : la
-- creation recoit donc la liste de la classe elle-meme, sans la copier. L'outil
-- cree ensuite est le meme (table.Copy du meme modele).
-- Seulement quand le moteur cree l'arme (table fournie) et outils a la demande actif :
-- les addons qui appellent weapons.Get("gmod_tool") recoivent toujours une copie.
SunsetOutilsDemande = SunsetOutilsDemande or {}
local O = SunsetOutilsDemande
local fGetCur = weapons.Get
local fGet = (fGetCur == O.fGetEnv and O.fGetOrig) or fGetCur -- lua refresh : on repart de l'original
O.fGetOrig = fGet
O.fGetEnv = function(sName, tRet, ...)
    if sName ~= "gmod_tool" or not istable(tRet) or not cvOn:GetBool() then return fGet(sName, tRet, ...) end
    local SWEP = weapons.GetStored("gmod_tool")
    local tTool = istable(SWEP) and rawget(SWEP, "Tool")
    if not istable(tTool) or not SWEP.SunsetInitializeToolsOrig then return fGet(sName, tRet, ...) end
    SWEP.Tool = nil
    local bOk, r = pcall(fGet, sName, tRet, ...)
    SWEP.Tool = tTool
    if not bOk then error(r, 0) end
    if istable(r) then r.Tool = tTool end
    return r
end
weapons.Get = O.fGetEnv

local function annonce()
    print("[Sunset] Outils a la demande : " .. (cvOn:GetBool()
        and "ACTIF (pistolets a outils crees a partir de maintenant)"
        or "COUPE (sunset_outils_a_la_demande 1 pour activer)"))
end

if patch() then
    annonce()
else
    -- Les armes sont chargees apres les autorun : on retente plus tard
    hook.Add("Initialize", "SunsetOutilsALaDemande", function()
        if patch() then annonce() end
    end)
    hook.Add("InitPostEntity", "SunsetOutilsALaDemande", function() patch() end)
end

