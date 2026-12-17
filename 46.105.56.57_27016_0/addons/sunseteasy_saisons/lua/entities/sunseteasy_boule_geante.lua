-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/entities/sunseteasy_boule_geante.lua
--[[
    SunsetEasyRP - Saisons
    Entite : grosse boule de neige qu'on pousse pour faire un bonhomme

    Touche R avec la boule de neige : une petite boule apparait. Elle se pousse en marchant dedans
    et grossit tant qu'elle roule sur la neige. Touche E sur une boule moyenne pres d'une grande :
    elle s'empile dessus. Deux boules empilees sur une grande = un bonhomme de neige.

    Traverse les joueurs et les vehicules (collision avec le monde seulement) : elle ne bloque
    personne et ne peut pas servir d'arme. Elle fond toute seule si on l'abandonne.
]]--

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Grosse boule de neige"
ENT.Author = "SunsetEasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.m_tblToolsAllowed = {}

local RAYON = 16

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Taille")
    self:NetworkVar("Int", 0, "Etages")
end

function ENT:Initialize()
    self:SetModel("models/sunseteasy_saisons/boule_neige_geante.mdl")
    if SERVER then
        self:AppliquerTaille(SunsetSaisons.Config.Hiver.Bonhomme.Depart)
        self:SetUseType(SIMPLE_USE)
        local B = SunsetSaisons.Config.Hiver.Bonhomme
        self.fFin = CurTime() + B.DureeBoule
        self.fFinMax = CurTime() + B.DureeMaxBoule   -- fond quoi qu'il arrive au bout de ce temps
        self.vDernier = self:GetPos()
        self.vBouge = self:GetPos()
    end
end

if SERVER then
    local tTrace = { mask = MASK_SOLID_BRUSHONLY }

    function ENT:AppliquerTaille(f)
        self:SetTaille(f)
        self:SetModelScale(f, 0.2)
        local vVit = IsValid(self:GetPhysicsObject()) and self:GetPhysicsObject():GetVelocity() or Vector()
        self:PhysicsInitSphere(RAYON * f, "ice")
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetMass(30)
            phys:SetDamping(0.8, 0.8)
            phys:Wake()
            phys:SetVelocity(vVit)
        end
    end

    function ENT:Pousser()
        local B = SunsetSaisons.Config.Hiver.Bonhomme
        local vPos = self:GetPos()
        local fR = RAYON * self:GetTaille()
        local phys = self:GetPhysicsObject()
        if not IsValid(phys) then return end
        for _, pPlayer in player.Iterator() do
            local vVit = pPlayer:GetVelocity()
            if vVit:Length2DSqr() > 2500 and pPlayer:GetPos():DistToSqr(vPos) < (B.Pousse + fR) ^ 2 then
                local vVers = vPos - pPlayer:GetPos()
                vVers.z = 0
                vVers:Normalize()
                if vVers:Dot(vVit:GetNormalized()) > 0.4 then
                    phys:ApplyForceCenter(vVers * 9000)
                end
            end
        end
    end

    function ENT:Grossir()
        local B = SunsetSaisons.Config.Hiver.Bonhomme
        local v = self:GetPos()
        local d = v:Distance(self.vDernier)
        self.vDernier = v
        if d < 1 or self:GetTaille() >= B.Max then return end
        tTrace.start = v
        tTrace.endpos = v - Vector(0, 0, RAYON * self:GetTaille() + 12)
        local tr = util.TraceLine(tTrace)
        if not tr.Hit or not SunsetSaisons:SurNeige(tr) then return end
        self.fReserve = (self.fReserve or 0) + d * B.Croissance
        if self.fReserve >= 0.05 then
            self:AppliquerTaille(math.min(self:GetTaille() + self.fReserve, B.Max))
            self.fReserve = 0
        end
    end

    function ENT:Think()
        local fMaintenant = CurTime()
        if fMaintenant > self.fFin or fMaintenant > self.fFinMax then
            self:Remove()
            return
        end
        -- seul un vrai deplacement la garde en vie : un joueur qui la pousse contre un mur
        -- ou tourne autour sans la faire avancer ne repousse plus la fonte
        local vPos = self:GetPos()
        if vPos:DistToSqr(self.vBouge) > 32 * 32 then
            self.vBouge = vPos
            self.fFin = fMaintenant + SunsetSaisons.Config.Hiver.Bonhomme.DureeBoule
        end
        if not self:GetParent():IsValid() then
            self:Pousser()
            self:Grossir()
        end
        self:NextThink(CurTime() + 0.2)
        return true
    end

    function ENT:Use(pActivator)
        if IsValid(pActivator) and pActivator:IsPlayer() then
            SunsetSaisons:EmpilerBoule(pActivator, self)
        end
    end

    function ENT:OnTakeDamage() end
    function ENT:GravGunPickupAllowed() return false end
    function ENT:GravGunPunt() return false end

    hook.Add("canPocket", "SunsetSaisons:BouleGeante", function(pPlayer, eItem)
        if IsValid(eItem) and eItem:GetClass() == "sunseteasy_boule_geante" then return false, "Boule de neige" end
    end)
else
    -- -----------------------------------------------------------------------
    -- Etiquette au-dessus de la boule : taille et prochaine etape
    -- -----------------------------------------------------------------------
    surface.CreateFont("SunsetSaisons.BouleGeanteTitre", { font = "Roboto", size = 46, weight = 900, extended = true })
    surface.CreateFont("SunsetSaisons.BouleGeanteAide", { font = "Roboto", size = 34, weight = 700, extended = true })

    local COUL_FOND = Color(14, 26, 40, 200)
    local COUL_BORD = Color(170, 220, 255)
    local COUL_BARRE = Color(235, 248, 255)
    local COUL_PRETE = Color(130, 230, 140)
    local COUL_VIDE = Color(255, 255, 255, 40)
    local COUL_AIDE = Color(190, 240, 255)
    local DIST = 500
    local ETIQUETTE = false   -- panneau d'aide au-dessus de la boule (coupe : jugé moche en jeu)

    local function Touche(sBind, sDefaut)
        local s = input.LookupBinding(sBind)
        return s and string.upper(s) or sDefaut
    end

    function ENT:Draw()
        self:DrawModel()
    end

    function ENT:DrawTranslucent()
        if not ETIQUETTE then return end
        if IsValid(self:GetParent()) then return end        -- boule deja empilee : l'etiquette est sur la base
        local pLocal = LocalPlayer()
        if not IsValid(pLocal) then return end
        local vPos = self:GetPos()
        local fDist = pLocal:EyePos():Distance(vPos)
        if fDist > DIST then return end
        local fAlpha = math.Clamp((DIST - fDist) / 100, 0, 1)

        local B = SunsetSaisons.Config.Hiver.Bonhomme
        local fTaille = self:GetTaille()
        local iEtages = self:GetEtages()

        -- au-dessus de la boule la plus haute
        local fHaut = vPos.z + RAYON * fTaille * 0.8
        for _, e in ipairs(self:GetChildren()) do
            if IsValid(e) and e.GetTaille then
                fHaut = math.max(fHaut, e:GetPos().z + RAYON * e:GetTaille() * 0.8)
            end
        end

        local sE = Touche("+use", "E")
        local sTitre, sAide, sAide2
        local bBase = fTaille >= B.Grande
        if iEtages >= 1 then
            sTitre, sAide = "Encore une boule !", "Empile une boule moyenne pour la tete (" .. sE .. " dessus)"
        elseif bBase then
            sTitre, sAide = "Base prete !", "Empile 2 boules moyennes dessus"
            sAide2 = "Fais une boule moyenne a cote, puis " .. sE .. " dessus"
        elseif fTaille >= B.Moyenne then
            sTitre, sAide = "Boule moyenne", "[" .. sE .. "] l'empiler sur une grande boule a cote"
            sAide2 = "ou continue de la pousser pour en faire une base"
        else
            sTitre, sAide = "Boule de neige", "Pousse-la en marchant dedans, sur la neige"
            sAide2 = "Elle grossit en roulant"
        end

        local W = 760
        local H = sAide2 and 210 or 168
        local ang = Angle(0, pLocal:EyeAngles().y - 90, 90)
        surface.SetAlphaMultiplier(fAlpha)
        cam.Start3D2D(Vector(vPos.x, vPos.y, fHaut + 14 + H * 0.1), ang, 0.1)
            draw.RoundedBox(16, -W / 2 - 4, -4, W + 8, H + 8, COUL_BORD)
            draw.RoundedBox(14, -W / 2, 0, W, H, COUL_FOND)
            draw.SimpleText(sTitre, "SunsetSaisons.BouleGeanteTitre", 0, 34, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- barre de taille jusqu'a une base, avec le repere "moyenne"
            local bx, by, bw, bh = -W / 2 + 30, 66, W - 60, 18
            local f = math.Clamp(fTaille / B.Grande, 0, 1)
            draw.RoundedBox(8, bx, by, bw, bh, COUL_VIDE)
            draw.RoundedBox(8, bx, by, math.max(bw * f, bh), bh, bBase and COUL_PRETE or COUL_BARRE)
            local xM = bx + bw * B.Moyenne / B.Grande
            surface.SetDrawColor(255, 200, 90)
            surface.DrawRect(xM - 2, by - 6, 4, bh + 12)

            draw.SimpleText(sAide, "SunsetSaisons.BouleGeanteAide", 0, 122, COUL_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if sAide2 then
                draw.SimpleText(sAide2, "SunsetSaisons.BouleGeanteAide", 0, 166, COUL_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        cam.End3D2D()
        surface.SetAlphaMultiplier(1)
    end
end

