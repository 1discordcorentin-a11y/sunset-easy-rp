-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/entities/sunseteasy_molotov.lua
--[[
    SunsetEasyRP - Pompiers
    Entite : cocktail Molotov lance

    Bouteille physique au chiffon enflamme. Elle se brise quand elle heurte
    quelque chose assez fort (Config.Molotov.BreakSpeed), quand on lui tire
    dessus, ou au bout de FuseTime secondes : l'essence s'enflamme au sol sous
    le point d'impact (incendie "Cocktail Molotov", alerte aux pompiers). Sous
    l'eau, elle se brise sans rien allumer.
]]--

AddCSLuaFile()

ENT.Type        = "anim"
ENT.Base        = "base_anim"
ENT.PrintName   = "Cocktail Molotov"
ENT.Author      = "SunsetEasyRP"
ENT.Spawnable   = false
ENT.RenderGroup = RENDERGROUP_BOTH

local MODEL = "models/props_junk/garbage_glassbottle003a.mdl"
local TIP = Vector(0, 0, 8.4)

if SERVER then

    local M = SunsetPompier.Config.Molotov
    local vUp = Vector(0, 0, 1)

    function ENT:Initialize()
        self:SetModel(MODEL)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
        self.fFuse = CurTime() + M.FuseTime
    end

    -- Le feu prend au sol sous l'impact (l'essence coule), ou sur la surface
    -- touchee si aucun sol n'est a portee (mur haut, toit)
    local tGround = { mask = MASK_SOLID_BRUSHONLY }

    function ENT:Break(vHit)
        if self.bDone then return end
        self.bDone = true
        local vPos = vHit or self:WorldSpaceCenter()

        self:EmitSound("physics/glass/glass_bottle_break" .. math.random(1, 2) .. ".wav", 80, math.random(95, 105))
        local ed = EffectData()
        ed:SetOrigin(vPos)
        ed:SetNormal(vUp)
        util.Effect("GlassImpact", ed, true, true)

        if self:WaterLevel() == 0 and bit.band(util.PointContents(vPos), CONTENTS_WATER) == 0 then
            tGround.start = vPos + vUp * 12
            tGround.endpos = vPos - vUp * 220
            local tr = util.TraceLine(tGround)
            local vFire, vNormal = vPos, vUp
            if tr.Hit and not tr.StartSolid and not tr.HitSky then vFire, vNormal = tr.HitPos, tr.HitNormal end

            sound.Play("ambient/fire/gascan_ignite1.wav", vFire, 80, math.random(95, 110))
            SunsetPompier:StartIncident(vFire, vNormal, M.Intensity, "Cocktail Molotov",
                IsValid(self.pThrower) and self.pThrower or nil, math.random(M.ExtraFires[1], M.ExtraFires[2]), M.Spill)
        end
        self:Remove()
    end

    -- Pas de suppression ni de creation d'entite pendant un calcul physique : on differe
    function ENT:PhysicsCollide(data)
        if self.bBreaking or data.Speed < M.BreakSpeed then return end
        self.bBreaking = true
        local vHit = data.HitPos
        timer.Simple(0, function()
            if IsValid(self) then self:Break(vHit) end
        end)
    end

    function ENT:OnTakeDamage()
        if self.bBreaking then return end
        self.bBreaking = true
        timer.Simple(0, function()
            if IsValid(self) then self:Break() end
        end)
    end

    function ENT:Think()
        if self.bBreaking then return end
        if self:WaterLevel() >= 2 then
            -- tombee a l'eau : le chiffon s'eteint, la bouteille coule sans rien allumer
            self.bBreaking = true
            self:EmitSound("ambient/water/water_splash" .. math.random(1, 3) .. ".wav", 70)
            SafeRemoveEntityDelayed(self, 0)
            return
        end
        if CurTime() >= self.fFuse then
            self.bBreaking = true
            self:Break()
            return
        end
        self:NextThink(CurTime() + 0.1)
        return true
    end

end

if CLIENT then

    local MAT_FLAME = {}
    for i = 1, 5 do MAT_FLAME[i] = Material("particles/flamelet" .. i) end
    local MAT_SMOKE = Material("particle/smokesprites_0001")
    local vFlameGravity = Vector(0, 0, 90)

    function ENT:Initialize()
        self.snd = CreateSound(self, "ambient/fire/fire_small_loop1.wav")
        self.snd:SetSoundLevel(65)
        self.snd:PlayEx(0.55, 110)
    end

    function ENT:OnRemove()
        if self.snd then self.snd:Stop() self.snd = nil end
        if self.emitter then self.emitter:Finish() self.emitter = nil end
    end

    function ENT:Draw()
        self:DrawModel()
    end

    function ENT:DrawTranslucent()
        if SunsetPompier.DrawRagFlame then SunsetPompier.DrawRagFlame(self:LocalToWorld(TIP), 1.8) end
    end

    -- Trainee de flammes et petite lumiere (seulement si le joueur est assez pres)
    function ENT:Think()
        local vTip = self:LocalToWorld(TIP)
        if EyePos():DistToSqr(vTip) < 2500 * 2500 then
            local em = self.emitter
            if not em then
                em = ParticleEmitter(vTip, false)
                self.emitter = em
            end
            if em then
                em:SetPos(vTip)
                for _ = 1, 2 do
                    local p = em:Add(MAT_FLAME[math.random(5)], vTip + VectorRand() * 1.5)
                    if p then
                        p:SetVelocity(VectorRand() * 12)
                        p:SetDieTime(math.Rand(0.15, 0.3))
                        p:SetStartAlpha(230)
                        p:SetEndAlpha(0)
                        p:SetStartSize(math.Rand(3, 5))
                        p:SetEndSize(1)
                        p:SetRoll(math.Rand(0, 360))
                        p:SetGravity(vFlameGravity)
                    end
                end
                if math.random() < 0.3 then
                    local s = em:Add(MAT_SMOKE, vTip)
                    if s then
                        s:SetVelocity(VectorRand() * 8 + Vector(0, 0, 25))
                        s:SetDieTime(math.Rand(0.6, 1))
                        s:SetStartAlpha(60)
                        s:SetEndAlpha(0)
                        s:SetStartSize(3)
                        s:SetEndSize(14)
                        s:SetColor(40, 40, 40)
                        s:SetRoll(math.Rand(0, 360))
                    end
                end
            end

            local dl = DynamicLight(self:EntIndex())
            if dl then
                dl.pos = vTip
                dl.r, dl.g, dl.b = 255, 140, 50
                dl.brightness = 2
                dl.decay = 800
                dl.size = 140
                dl.dietime = CurTime() + 0.1
            end
        end
        self:SetNextClientThink(CurTime() + 0.03)
        return true
    end

end

