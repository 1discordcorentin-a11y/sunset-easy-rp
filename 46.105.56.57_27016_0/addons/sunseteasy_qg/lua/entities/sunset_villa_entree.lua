-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/entities/sunset_villa_entree.lua
--[[
    Entrée des villas, au spawn : la villa en miniature sur son île, qui tourne au-dessus d'un bassin.
    Créée par le serveur devant chaque entrée d'un lieu « villa » (sv_villas.lua) : rien à enregistrer
    à la main, elle revient à chaque démarrage et après un nettoyage de la map.
    La touche E est gérée avec celle des QG (sv_sessions.lua) : ici il n'y a que l'objet et son écran.
    Modèle : _outils/villa_entree (compiler_villa.py).
]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Entrée des villas"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

if SERVER then
    function ENT:Initialize()
        self:SetModel(SunsetQG.Config.Villa.Modele)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:Sleep()
        end
        self:ResetSequence(self:LookupSequence("idle"))
        self:SetPlaybackRate(1)
        self:UseClientSideAnimation()
    end

    function ENT:CanProperty() return false end
    function ENT:CanTool() return false end
    return
end

------------------------------------------------------------------------ client
local LIRE = 450 * 450          -- au-delà, l'écran n'est plus dessiné
local TOUR = 24                 -- s : durée de l'animation du modèle (un tour de l'île)

-- L'animation n'est que pour les yeux : calée sur l'heure, seulement quand l'objet est à l'écran. Rien
-- ne passe par le réseau, et tout le monde voit l'île tournée du même côté.
function ENT:Draw(iFlags)
    self:SetCycle(CurTime() / TOUR % 1)
    self:DrawModel(iFlags)
end

-- Écran du pupitre : centre et inclinaison repris du modèle (PUPITRE dans objets_catalogue.py)
local vEcran, aEcran = Vector(46.5 + 0.28 * 0.788, 0, 30 + 0.28 * 0.616), Angle(0, 90, 52)
local cBlanc, cAmbre, cGris, cVert = Color(238, 240, 255), Color(255, 177, 85), Color(154, 160, 195), Color(46, 230, 168)
local CENTRE = TEXT_ALIGN_CENTER

local function Pluriel(n, s) return n .. " " .. s .. (n > 1 and "s" or "") end

function ENT:DrawTranslucent(iFlags)
    self:DrawModel(iFlags)
    if EyePos():DistToSqr(self:GetPos()) > LIRE or not Sunset or not Sunset.Font3D2D then return end
    local v = self:LocalToWorld(vEcran)
    local a = self:LocalToWorldAngles(aEcran)
    -- de dos, rien à lire
    if (EyePos() - v):Dot(a:Up()) <= 0 then return end

    local n, nPublic = self:GetNWInt("Villas", 0), self:GetNWInt("Publiques", 0)
    local nJoueurs = self:GetNWInt("Joueurs", 0)
    -- 34 x 19 unités à 0,05 : 680 x 380 points
    cam.Start3D2D(v, a, 0.05)
        draw.SimpleText("VILLAS", Sunset:Font3D2D("Bold", 40), 0, -140, cAmbre, CENTRE, CENTRE)
        if n == 0 then
            draw.SimpleText("Aucune villa ouverte", Sunset:Font3D2D("Bold", 54), 0, -50, cBlanc, CENTRE, CENTRE)
            draw.SimpleText("Les propriétaires peuvent ouvrir la leur", Sunset:Font3D2D("Bold", 28), 0, 14, cGris, CENTRE, CENTRE)
        else
            draw.SimpleText(Pluriel(n, "villa") .. (n > 1 and " ouvertes" or " ouverte"), Sunset:Font3D2D("Bold", 64), 0, -54, cBlanc, CENTRE, CENTRE)
            -- deux textes de couleurs différentes, centrés ensemble
            local sFont = Sunset:Font3D2D("Bold", 30)
            local sA, sB = nPublic > 0 and Pluriel(nPublic, "publique") or "Mot de passe demandé", Pluriel(nJoueurs, "joueur") .. " dedans"
            surface.SetFont(sFont)
            local wA, wB = surface.GetTextSize(sA), surface.GetTextSize(sB)
            local x = -(wA + 36 + wB) / 2
            draw.SimpleText(sA, sFont, x, 16, nPublic > 0 and cVert or cAmbre, TEXT_ALIGN_LEFT, CENTRE)
            draw.SimpleText(sB, sFont, x + wA + 36, 16, cGris, TEXT_ALIGN_LEFT, CENTRE)
        end
        surface.SetDrawColor(255, 177, 85, 60)
        surface.DrawRect(-280, 66, 560, 2)
        draw.SimpleText("E pour choisir une villa", Sunset:Font3D2D("Bold", 38), 0, 118, cBlanc, CENTRE, CENTRE)
    cam.End3D2D()
end

