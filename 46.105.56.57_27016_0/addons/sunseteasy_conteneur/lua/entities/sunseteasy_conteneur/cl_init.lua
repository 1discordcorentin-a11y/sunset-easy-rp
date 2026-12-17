-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/entities/sunseteasy_conteneur/cl_init.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Entite du conteneur (client) : dessin et animations

      - cadenas accroche au coffre (il tremble sous la disqueuse), qui tombe
        par terre (objet physique client) quand l'anse est coupee ;
      - ouverture : poignees qui pivotent puis vantaux qui s'ouvrent (os du
        modele, ManipulateBoneAngles), sons de metal ;
      - baladeuse allumee dedans, mallette sur la table : son couvercle se
        souleve quand on la force, s'ouvre sur le lot (groupe de corps selon la
        rarete) avec un halo et un cartouche a la couleur de la rarete ;
      - fondu avant la disparition.
    Un joueur qui arrive apres coup voit directement l'etat final (pas de sons).
]]--

include("shared.lua")

local C = SunsetConteneur.Config
local S = SunsetConteneur
local P, T = S.P, S.T
local FERME, OUVERTURE, OUVERT, PILLE = S.FERME, S.OUVERTURE, S.OUVERT, S.PILLE

util.PrecacheModel(C.ModeleCadenas)
util.PrecacheModel(C.ModeleMallette)

surface.CreateFont("SunsetConteneur.Lot", { font = "Tahoma", size = 42, weight = 900, extended = true, antialias = true })
surface.CreateFont("SunsetConteneur.LotSous", { font = "Tahoma", size = 24, weight = 600, extended = true, antialias = true })

local cNavy = Color(21, 26, 51, 235)
local cTxt = Color(238, 240, 255, 235)
local matHalo = Material("sprites/light_glow02_add")

local function Ease(f) return 1 - (1 - f) ^ 3 end
local function EaseBack(f)
    local c1, c3 = 1.35, 2.35
    return 1 + c3 * (f - 1) ^ 3 + c1 * (f - 1) ^ 2
end
local function Phase(t, ph) return math.Clamp((t - ph[1]) / (ph[2] - ph[1]), 0, 1) end

-- Sons de l'ouverture : { instant, son, point local, hauteur }
local SONS = {
    { 0.0, "physics/metal/metal_box_break1.wav", Vector(51, 16, 38), 150 },
    { 0.35, "doors/latchunlocked1.wav", Vector(50, 12, 46), 92 },
    { 0.45, "physics/metal/weapon_impact_hard1.wav", Vector(54, 17, 2), 105 },
    { 0.9, "doors/door_metal_large_open1.wav", Vector(50, 22, 48), 96 },
    { 1.2, "doors/latchunlocked1.wav", Vector(50, -12, 46), 86 },
    { 1.8, "doors/door_metal_rusty_move1.wav", Vector(50, -22, 48), 100 },
    { 3.4, "doors/heavy_metal_stop1.wav", Vector(50, 0, 48), 112 },
}

-- ---------------------------------------------------------------------------
-- Modeles annexes (cadenas, mallette) et os du conteneur
-- ---------------------------------------------------------------------------
function ENT:Annexe(sCle, sModele)
    local m = self[sCle]
    if IsValid(m) then return m end
    m = ClientsideModel(sModele, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    m:SetRenderBounds(Vector(-16, -16, -8), Vector(16, 16, 20))
    self[sCle] = m
    return m
end

function ENT:Os()
    if self.tOs then return self.tOs end
    self.tOs = {
        pd = self:LookupBone("porte_d"), pg = self:LookupBone("porte_g"),
        bd1 = self:LookupBone("barre_d1"), bd2 = self:LookupBone("barre_d2"),
        bg1 = self:LookupBone("barre_g1"), bg2 = self:LookupBone("barre_g2"),
    }
    return self.tOs
end

local aTmp = Angle()
local function Tourner(ent, iOs, fLacet)
    if not iOs then return end
    aTmp.p, aTmp.y, aTmp.r = 0, fLacet, 0
    ent:ManipulateBoneAngles(iOs, aTmp)
end

function ENT:AnimerPortes(t)
    local o = self:Os()
    local fBD, fPD, fBG, fPG = 0, 0, 0, 0
    if t then
        fBD, fPD = Ease(Phase(t, T.BarresD)), EaseBack(Phase(t, T.PorteD))
        fBG, fPG = Ease(Phase(t, T.BarresG)), EaseBack(Phase(t, T.PorteG))
    end
    local sCle = fBD .. ":" .. fPD .. ":" .. fBG .. ":" .. fPG
    if sCle == self.sPosePortes then return end
    self.sPosePortes = sCle
    Tourner(self, o.bd1, -90 * fBD)
    Tourner(self, o.bd2, -90 * fBD)
    Tourner(self, o.bg1, 90 * fBG)
    Tourner(self, o.bg2, 90 * fBG)
    Tourner(self, o.pd, 115 * fPD)
    Tourner(self, o.pg, -110 * fPG)
end

-- Le cadenas coupe tombe au sol (objet physique client, retire au bout de 20 s)
-- Groupe debris : il tombe sur le sol mais traverse les joueurs (sinon la prediction de
-- mouvement client se cogne dedans et le decoupeur, colle au cadenas, reste bloque).
function ENT:FaireTomberCadenas()
    local g = ents.CreateClientProp(C.ModeleCadenas)
    if not IsValid(g) then return end
    g:SetPos(self:LocalToWorld(P.Cadenas))
    g:SetAngles(self:GetAngles())
    local iGroupe = g:FindBodygroupByName("anse")
    if iGroupe and iGroupe >= 0 then g:SetBodygroup(iGroupe, 1) end
    g:Spawn()
    g:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    local phys = g:GetPhysicsObject()
    if IsValid(phys) then
        phys:Wake()
        phys:SetVelocity(self:GetForward() * 40 + VectorRand() * 12)
        phys:AddAngleVelocity(VectorRand() * 220)
    end
    self.gCadenas = g
    timer.Simple(20, function() if IsValid(g) then g:Remove() end end)
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
function ENT:Alpha()
    local fFin = self:GetFin()
    if fFin <= 0 then return 1 end
    return math.Clamp((fFin - CurTime()) / 3, 0, 1)
end

-- Passe opaque : le conteneur tant qu'il ne s'efface pas
function ENT:Draw()
    if self:Alpha() >= 1 then self:Dessiner(1) end
end

function ENT:Dessiner(fAlpha)
    local fNow = CurTime()
    local iEtat = self:GetEtat()
    if fAlpha <= 0 then return end

    -- ouverture
    local t
    if iEtat >= OUVERTURE then
        t = fNow - self:GetOuvertA()
        if self.fVuA == nil then self.fVuA = t end            -- ouverture vue en direct ?
        if self.fVuA < 1 then
            if not self.bChute then
                self.bChute = true
                self:FaireTomberCadenas()
            end
            self.iSon = self.iSon or 1
            while SONS[self.iSon] and t >= SONS[self.iSon][1] do
                local s = SONS[self.iSon]
                sound.Play(s[2], self:LocalToWorld(s[3]), 72, s[4], 0.9)
                self.iSon = self.iSon + 1
            end
        end
    end
    self:AnimerPortes(t)

    if fAlpha < 1 then render.SetBlend(fAlpha) end
    self:DrawModel()

    -- cadenas en place (tremble sous la disqueuse)
    if iEtat == FERME then
        local m = self:Annexe("mCadenas", C.ModeleCadenas)
        if IsValid(m) then
            local v = self:LocalToWorld(P.Cadenas)
            if IsValid(self:GetDecoupeur()) then v = v + VectorRand() * 0.12 end
            m:SetPos(v)
            m:SetAngles(self:GetAngles())
            m:DrawModel()
        end
    end

    -- mallette (visible une fois les portes ouvertes)
    if iEtat >= OUVERTURE then
        local m = self:Annexe("mMallette", C.ModeleMallette)
        if IsValid(m) then
            m:SetPos(self:LocalToWorld(P.Mallette))
            m:SetAngles(self:GetAngles())
            local fCouvercle = 0
            local iRarete = self:GetRarete()
            if iRarete > 0 then
                -- les fermoirs sautent, puis le couvercle se leve (grand ouvert a 1,25 s ; le pop-up du
                -- gagnant s'affiche juste apres, Config.DelaiPopup)
                local tM = fNow - self:GetPilleA()
                fCouvercle = -100 * EaseBack(math.Clamp((tM - 0.25) / 1.0, 0, 1))
                if not self.bSonsMallette and tM < 2 then
                    self.bSonsMallette = true
                    local v = self:LocalToWorld(P.Mallette + Vector(0, 0, 4))
                    sound.Play("doors/latchunlocked1.wav", v, 70, 155, 0.9)
                    timer.Simple(0.12, function() sound.Play("doors/latchunlocked1.wav", v, 70, 165, 0.9) end)
                    timer.Simple(0.3, function() sound.Play("items/ammocrate_open.wav", v, 70, 95, 0.8) end)
                end
            elseif IsValid(self:GetOuvreur()) then
                fCouvercle = -4 * math.abs(math.sin(fNow * 26)) * S:ProgressionMallette(self)
            end
            local iCouv = self.iOsCouvercle or m:LookupBone("couvercle")
            self.iOsCouvercle = iCouv
            if iCouv and fCouvercle ~= self.fCouvercle then
                self.fCouvercle = fCouvercle
                m:ManipulateBoneAngles(iCouv, Angle(fCouvercle, 0, 0))
            end
            local iGroupe = self.iGroupeContenu or m:FindBodygroupByName("contenu")
            self.iGroupeContenu = iGroupe
            if iGroupe and iGroupe >= 0 and m:GetBodygroup(iGroupe) ~= iRarete then m:SetBodygroup(iGroupe, iRarete) end
            m:SetupBones()
            m:DrawModel()
        end
    end
    if fAlpha < 1 then render.SetBlend(1) end
end

-- Passe translucide : le conteneur pendant son fondu, puis halo + cartouche du lot
function ENT:DrawTranslucent()
    local fAlpha = self:Alpha()
    if fAlpha < 1 then self:Dessiner(fAlpha) end
    local iRarete = self:GetRarete()
    if iRarete <= 0 then return end
    local R = S:Rarete(iRarete)
    if not R then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or lp:EyePos():DistToSqr(self:GetPos()) > 1100 * 1100 then return end
    local fNow = CurTime()
    local fT = math.Clamp((fNow - self:GetPilleA() - 1.1) / 0.5, 0, 1) * self:Alpha()   -- une fois la mallette ouverte
    if fT <= 0 then return end
    local c = R.couleur
    local v = self:LocalToWorld(P.Mallette + Vector(0, 0, 6))
    local fPouls = 1 + 0.12 * math.sin(fNow * 4)
    render.SetMaterial(matHalo)
    render.DrawSprite(v, 46 * fPouls * fT, 46 * fPouls * fT, Color(c.r, c.g, c.b, 200 * fT))
    render.DrawSprite(v, 18 * fT, 18 * fT, Color(255, 255, 255, 160 * fT))

    local vTexte = self:LocalToWorld(P.Mallette + Vector(0, 0, 26 + 2 * math.sin(fNow * 2)))
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)
    cam.Start3D2D(vTexte, ang, 0.06)
        surface.SetAlphaMultiplier(fT)
        local w, h = 430, 116
        draw.RoundedBox(18, -w / 2, -h / 2, w, h, cNavy)
        draw.SimpleText(S.Maj(R.nom), "SunsetConteneur.Lot", 0, -h / 2 + 40, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Lot du conteneur", "SunsetConteneur.LotSous", 0, -h / 2 + 84, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
    cam.End3D2D()
end

-- ---------------------------------------------------------------------------
-- Boucle client : collision selon l'etat, baladeuse
-- ---------------------------------------------------------------------------
function ENT:Think()
    local iEtat = self:GetEtat()
    local bPortes = iEtat == FERME
    if self.bCollisionPortes ~= bPortes then self:Collisions(bPortes) end
    -- l'objet physique client reste colle a l'entite (sinon les collisions predites derivent)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) and (phys:GetPos():DistToSqr(self:GetPos()) > 0.25 or phys:IsMotionEnabled()) then self:Figer() end

    if iEtat >= OUVERTURE and self:Alpha() > 0 then
        local lp = LocalPlayer()
        if IsValid(lp) and lp:GetPos():DistToSqr(self:GetPos()) < 2500 * 2500 then
            local t = CurTime() - self:GetOuvertA()
            local fB = 1.4
            if t < 1.6 and math.random() < 0.35 then fB = 0.2 end      -- la baladeuse gresille en s'allumant
            local d = DynamicLight(self:EntIndex())
            if d then
                d.pos = self:LocalToWorld(P.Lampe)
                d.r, d.g, d.b = 255, 212, 160
                d.brightness = fB * self:Alpha()
                d.decay = 800
                d.size = 200
                d.dietime = CurTime() + 0.2
            end
        end
    end
    self:SetNextClientThink(CurTime() + 0.05)
    return true
end

function ENT:OnRemoveClient()
    for _, k in ipairs({ "mCadenas", "mMallette" }) do
        if IsValid(self[k]) then self[k]:Remove() end
    end
    if S.OnConteneurRetire then S.OnConteneurRetire(self) end
end

