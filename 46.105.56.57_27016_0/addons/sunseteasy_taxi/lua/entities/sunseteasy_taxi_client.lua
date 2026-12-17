-- oink.industries
-- lua source: addons/sunseteasy_taxi/lua/entities/sunseteasy_taxi_client.lua
--[[
    SunsetEasyRP - Taxi
    Entite : client d'une course de taxi

    Pas un vrai PNJ (aucune IA moteur) : un modele de joueur anime. Il attend sur le
    trottoir, "marche" en glissant au sol (position recalee sur le monde a chaque pas,
    il traverse les voitures et les joueurs), s'assoit sur une place passager SVMod
    (parente a la voiture) et disparait en fondu.
    Animation cote client (UseClientSideAnimation) : le serveur ne pense qu'une fois
    par demi-seconde, sauf quand le client marche.

    Etat : 0 attend, 1 marche, 2 assis dans la voiture, 3 cache dans la voiture
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Client de taxi"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

local DUREE_APPARITION, DUREE_FONDU = 0.8, 1.2

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Etat")
    self:NetworkVar("Float", 0, "Apparition")
    self:NetworkVar("Float", 1, "Disparition")
    self:NetworkVar("Entity", 0, "Chauffeur")
end

-- Opacite du fondu (apparition / disparition)
function ENT:Opacite()
    local fNow, a = CurTime(), 1
    local f = self:GetApparition()
    if f > 0 then a = math.Clamp((fNow - f) / DUREE_APPARITION, 0, 1) end
    f = self:GetDisparition()
    if f > 0 then a = math.min(a, 1 - math.Clamp((fNow - f) / DUREE_FONDU, 0, 1)) end
    return a
end

if SERVER then
    local vHaut, vBas = Vector(0, 0, 32), Vector(0, 0, 64)
    local vMins, vMaxs = Vector(-13, -13, 0), Vector(13, 13, 72)

    function ENT:Initialize()
        local sModele = self.sModele
        if not sModele or not util.IsValidModel(sModele) then sModele = "models/player/group01/male_02.mdl" end
        self:SetModel(sModele)
        self:SetSkin(math.random(0, math.max(0, self:SkinCount() - 1)))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(vMins, vMaxs)
        -- les voitures et les joueurs passent au travers, les tirs le touchent sans effet
        self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        if self.UseClientSideAnimation then self:UseClientSideAnimation() end
        self:SetApparition(CurTime())
        self:Attendre()
    end

    function ENT:Animer(sSeq, sSecours)
        local iSeq = self:LookupSequence(sSeq)
        if iSeq < 0 and sSecours then iSeq = self:LookupSequence(sSecours) end
        if iSeq < 0 then return end
        if self:GetSequence() ~= iSeq then self:ResetSequence(iSeq) end
    end

    function ENT:Attendre()
        self.xCible, self.fnArrivee, self.fFinMarche = nil, nil, nil
        self:SetEtat(0)
        self:SetPoseParameter("move_x", 0)
        self:SetPoseParameter("move_y", 0)
        self:Animer("idle_all_01", "idle_all_02")
        self:SetPlaybackRate(1)
        self:NextThink(CurTime() + 0.5)
    end

    -- Marche vers xCible (Vector, ou fonction qui renvoie la cible a chaque pas / nil = abandon),
    -- puis fnArrivee(self). fDureeMax : s'arrete au bout de ce temps meme s'il n'est pas arrive.
    function ENT:AllerVers(xCible, fnArrivee, fDureeMax)
        self.xCible, self.fnArrivee = xCible, fnArrivee
        self.fFinMarche = fDureeMax and (CurTime() + fDureeMax) or nil
        self:SetEtat(1)
        self:SetPoseParameter("move_x", 1)
        self:SetPoseParameter("move_y", 0)
        self:Animer("walk_all", "walk_all_moderate")
        local fSol = self:GetSequenceGroundSpeed(self:GetSequence())
        if not fSol or fSol < 30 or fSol > 200 then fSol = 75 end
        self:SetPlaybackRate(math.Clamp(SunsetTaxi.Config.VitesseMarche / fSol, 0.6, 1.8))
        self.fDernier = CurTime()
        self:NextThink(CurTime())
    end

    function ENT:Think()
        local fNow = CurTime()
        if self:GetEtat() ~= 1 or self.xCible == nil then
            self:NextThink(fNow + 0.5)
            return true
        end

        local dt = math.Clamp(fNow - (self.fDernier or fNow), 0, 0.25)
        self.fDernier = fNow

        local vCible = self.xCible
        if isfunction(vCible) then vCible = vCible() end
        if not vCible then
            self:Attendre()
            return true
        end

        local vPos = self:GetPos()
        local vDir = vCible - vPos
        vDir.z = 0
        local fDist = vDir:Length()
        if fDist <= 10 or (self.fFinMarche and fNow >= self.fFinMarche) then
            local fn = self.fnArrivee
            self:Attendre()
            if fn then fn(self) end
            return true
        end

        vDir:Mul(1 / fDist)
        local vNew = vPos + vDir * math.min(SunsetTaxi.Config.VitesseMarche * dt, fDist)
        local tr = util.TraceLine({ start = vNew + vHaut, endpos = vNew - vBas, mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit and not tr.StartSolid then vNew.z = tr.HitPos.z end
        self:SetPos(vNew)
        self:SetAngles(Angle(0, math.ApproachAngle(self:GetAngles().y, vDir:Angle().y, 400 * dt), 0))

        self:NextThink(fNow)
        return true
    end

    -- S'assoit sur la place iSiege de la voiture (SVMod), ou se cache dedans
    function ENT:Monter(eVeh, iSiege)
        self.xCible, self.fnArrivee, self.fFinMarche = nil, nil, nil
        self:EmitSound(SunsetTaxi.Config.SonPortiere, 65)
        self:SetSolid(SOLID_NONE)
        self:DrawShadow(false)
        self:SetParent(eVeh)

        local tSieges = SunsetTaxi.Sieges(eVeh)
        local s = iSiege and tSieges and tSieges[iSiege]
        if s then
            local vOff, aOff = SunsetTaxi.DecalageSiege()
            local vPos, aAng = LocalToWorld(vOff, aOff, s.Position, s.Angles)
            self:SetLocalPos(vPos + SunsetTaxi.Config.DecalageAssis)
            self:SetLocalAngles(aAng)
            self:SetPoseParameter("move_x", 0)
            self:Animer(SunsetTaxi.Config.SequenceAssis, "sit")
            self:SetPlaybackRate(1)
            self:SetNoDraw(false)
            self:SetEtat(2)
        else
            self:SetLocalPos(Vector(0, 0, 0))
            self:SetLocalAngles(Angle(0, 0, 0))
            self:SetNoDraw(true)
            self:SetEtat(3)
        end
        self:NextThink(CurTime() + 0.5)
    end

    -- Descend du cote de vBut et marche jusqu'a vBut (au moins quelques pas), puis disparait
    function ENT:Descendre(eVeh, iSiege, vBut)
        local vSortie = IsValid(eVeh) and SunsetTaxi.Portiere(eVeh, iSiege, vBut) or self:GetPos()
        self:SetParent(NULL)
        self:SetPos(vSortie)
        self:SetNoDraw(false)
        self:DrawShadow(true)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(vMins, vMaxs)
        self:EmitSound(SunsetTaxi.Config.SonPortiere, 65)

        local vDir = vBut - vSortie
        vDir.z = 0
        if vDir:Length() < 150 then
            -- trottoir colle a la portiere : il s'eloigne de la voiture
            local vLoin = IsValid(eVeh) and (vSortie - eVeh:GetPos()) or self:GetForward()
            vLoin.z = 0
            vLoin:Normalize()
            vBut = vSortie + vLoin * 150
            vDir = vBut - vSortie
        end
        self:SetAngles(Angle(0, vDir:Angle().y, 0))
        self:AllerVers(vBut, function() self:Disparaitre() end, 7)
    end

    -- Course ratee : descend de la voiture s'il y est, sinon s'eloigne le long du trottoir
    function ENT:Partir()
        if self.bDisparait then return end
        local eVeh = self:GetParent()
        if IsValid(eVeh) then
            local vMax = eVeh:OBBMaxs()
            self:Descendre(eVeh, nil, SunsetTaxi.Sol(eVeh:LocalToWorld(Vector(vMax.x + 220, 0, 0))))
        else
            local vCote = self:GetRight() * (math.random(2) == 1 and 1 or -1)
            self:AllerVers(self:GetPos() + vCote * 200, function() self:Disparaitre() end, 4)
        end
    end

    -- Fondu de disparition (en continuant a marcher), puis suppression
    function ENT:Disparaitre()
        if self.bDisparait then return end
        self.bDisparait = true
        self:SetDisparition(CurTime())
        if not IsValid(self:GetParent()) then
            local vAvant = self:GetForward()
            vAvant.z = 0
            self:AllerVers(self:GetPos() + vAvant * 110, nil, DUREE_FONDU)
        end
        SafeRemoveEntityDelayed(self, DUREE_FONDU + 0.1)
    end

    function ENT:OnRemove()
        local eVeh = self:GetParent()
        if IsValid(eVeh) and eVeh.SunsetTaxiClient == self then
            eVeh.SunsetTaxiClient, eVeh.SunsetTaxiSiege = nil, nil
        end
    end

    function ENT:OnTakeDamage() end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    -- Opaque : passe opaque. En fondu : passe translucide seulement (sinon dessine deux fois)
    function ENT:Draw()
        if self:Opacite() >= 1 then self:DrawModel() end
    end

    function ENT:DrawTranslucent()
        local a = self:Opacite()
        if a >= 1 or a <= 0 then return end
        render.SetBlend(a)
        self:DrawModel()
        render.SetBlend(1)
    end
end

