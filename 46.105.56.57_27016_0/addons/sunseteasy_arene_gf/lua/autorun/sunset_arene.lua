-- oink.industries
-- lua source: addons/sunseteasy_arene_gf/lua/autorun/sunset_arene.lua
--[[
    Arène GF « marché de Noël » : pose le modèle au démarrage du serveur et donne à la zone GF son centre, ses points de
    réapparition et ses limites (addon sunseteasy_zonegf : ZoneGF:Arene()).
    Modèles absents : rien n'est posé, la zone GF garde son ancien endroit. Aucune commande.
]]
AddCSLuaFile()
AddCSLuaFile("sunset_arene/sh_lieux.lua")
AddCSLuaFile("sunset_arene/cl_effets.lua")

SunsetArene = SunsetArene or {}
local V = SunsetArene

V.Dossier = "models/sunseteasy/arene_gf/"
-- Tout ce que l'arène occupe : en dehors de cette boîte, on ne voit plus la map mais les montagnes
V.Min, V.Max = Vector(-1540, -1156, -120), Vector(1540, 1156, 900)
-- Salle vide en hauteur (celle du spawn), côté est, au-dessus de la mer du décor (dessus de l'eau : z 4956).
-- À 8 600 u du spawn et du stand de tir, 11 000 u de la villa : les tirs TFA sont coupés à 3 000 u (sv_tfa_sound_maxdist).
-- Ne pas rapprocher du mur est (x 7168) ni de la zone INTERDIT (x 3842). Autre map : pas d'arène.
V.Places = { rp_rockford_v2b = Vector(5600, 0, 5100) }
-- Morceaux posés par le serveur (liste écrite par installer_test.py)
V.Pieces = {
    { "arene_sol", solide = true },
    { "arene_pierre", solide = true },
    { "arene_bois", solide = true },
    { "arene_deco_ne", solide = true },
    { "arene_deco_no", solide = true },
    { "arene_deco_so", solide = true },
    { "arene_deco_se", solide = true },
    { "arene_dehors" },
    { "arene_mur", classe = "sunset_arene_decor" },
}
include("sunset_arene/sh_lieux.lua") -- V.Spawns, V.Lampes, V.Feux, V.Abris

local function dans(p, o)
    local a, b = V.Min, V.Max
    local x, y, z = p.x - o.x, p.y - o.y, p.z - o.z
    return x > a.x and x < b.x and y > a.y and y < b.y and z > a.z and z < b.z
end

-- Cette position est-elle dans l'arène ? (faux si elle n'est pas posée)
function V.Contient(p) return V.Pos ~= nil and dans(p, V.Pos) end

if CLIENT then
    -- La mer du décor est juste dessous : inutile de redessiner l'arène dans ses reflets
    function V.Reflet()
        local rt = render.GetRenderTarget()
        return rt ~= nil and string.find(string.lower(rt:GetName()), "water", 1, true) ~= nil
    end

    function V.Dedans(ent) return dans(EyePos(), ent:GetPos()) end

    -- Vue aussi de l'extérieur quand un membre du staff vole autour en noclip
    function V.Visible(ent)
        if V.Reflet() then return false end
        if V.Dedans(ent) then return true end
        local ply = LocalPlayer()
        return IsValid(ply) and ply:GetMoveType() == MOVETYPE_NOCLIP and EyePos():DistToSqr(ent:GetPos()) < 16000000 -- 4000 u : la caméra du décor lointain doit rester plus loin que ça
    end

    -- L'entité du décor si le joueur est dans l'arène
    function V.Decor()
        local ent, ply = V.EntDecor, LocalPlayer()
        if not IsValid(ent) or not IsValid(ply) then return end
        if dans(ply:EyePos(), ent:GetPos()) then return ent end
    end

    hook.Add("PreDrawSkyBox", "SunsetArene.Ciel", function()
        if V.Decor() then return true end
    end)
    hook.Add("SetupWorldFog", "SunsetArene.Brouillard", function()
        if not V.Decor() then return end
        render.FogMode(MATERIAL_FOG_NONE)
        return true
    end)
    -- Une autre brume (saisons, purge) a pu passer avant : on l'enlève avant de dessiner l'arène et les joueurs
    local function sansBrume()
        if V.Decor() then render.FogMode(MATERIAL_FOG_NONE) end
    end
    hook.Add("PreDrawOpaqueRenderables", "SunsetArene.Brouillard", sansBrume)
    hook.Add("PreDrawTranslucentRenderables", "SunsetArene.Brouillard", sansBrume)
    -- L'arène a déjà sa neige, qui ne passe pas à travers les toits : pas celle des saisons en plus
    hook.Add("SunsetSaisons.Abrite", "SunsetArene", function()
        if V.Decor() then return true end
    end)
    include("sunset_arene/cl_effets.lua")
    return
end

local CLASSES = { "sunset_arene", "sunset_arene_decor" }

function V.Retirer()
    for _, classe in ipairs(CLASSES) do
        for _, e in ipairs(ents.FindByClass(classe)) do e:Remove() end
    end
    V.Pos = nil
end

function V.Poser()
    V.Retirer()
    local pos = V.Places[game.GetMap()]
    if not pos then return false, "pas de place prévue sur cette map" end
    for _, p in ipairs(V.Pieces) do
        local chemin = V.Dossier .. p[1] .. ".mdl"
        if not file.Exists(chemin, "GAME") then return false, "modèle absent : " .. chemin end
        local e = ents.Create(p.classe or "sunset_arene")
        if not IsValid(e) then return false, "impossible de créer le décor (redémarrer le serveur)" end
        e.Modele, e.Solide = chemin, p.solide
        e:SetPos(pos)
        e:SetAngles(angle_zero)
        e:Spawn()
        e:Activate()
    end
    V.Pos = pos
    hook.Run("SunsetArene.Posee", pos)
    return true
end

-- Console : ce qui occupe déjà la place (props permanents...)
local function signaler()
    if not V.Pos then return end
    local t = {}
    for _, e in ipairs(ents.FindInBox(V.Pos + V.Min, V.Pos + V.Max)) do
        if not e:IsPlayer() and not IsValid(e:GetParent()) and not (e:IsWeapon() and IsValid(e:GetOwner())) and not table.HasValue(CLASSES, e:GetClass()) then t[#t + 1] = e end
    end
    print("[Arène] " .. #t .. " objet(s) déjà à cet endroit")
    for i = 1, math.min(#t, 10) do print("[Arène]   " .. t[i]:GetClass() .. " " .. tostring(t[i]:GetModel()) .. " " .. tostring(t[i]:GetPos())) end
end

-- Posée au démarrage, et reposée après un nettoyage de la map. En solo : rien.
local function auto()
    if game.SinglePlayer() or not V.Places[game.GetMap()] then return end
    local ok, err = V.Poser()
    if not ok then
        V.Retirer()
        print("[Arène] PAS POSÉE, la zone GF reste à son ancien endroit : " .. err)
        return
    end
    print("[Arène] posée en " .. tostring(V.Pos) .. ", " .. #V.Spawns .. " points de réapparition")
    timer.Create("SunsetArene.Genants", 60, 1, signaler) -- une fois les props permanents chargés
end
hook.Add("InitPostEntity", "SunsetArene.Auto", auto)
hook.Add("PostCleanupMap", "SunsetArene.Auto", auto)

