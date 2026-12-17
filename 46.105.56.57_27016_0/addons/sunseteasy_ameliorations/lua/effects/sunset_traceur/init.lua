-- oink.industries
-- lua source: addons/sunseteasy_ameliorations/lua/effects/sunset_traceur/init.lua
--[[
    Caisses mystère : balle traçante colorée.
    Mise à la place de la traçante TFA (crochet TFA_GetStat « TracerName », une balle sur une)
    quand le tireur porte une couleur de traçante. La couleur est lue sur le tireur (NW2 « SA_Tr »).
      arcenciel : chaque balle d'une couleur au hasard
      disco     : la couleur change sans arrêt pendant le vol
]]--

local matTrait = Material("effects/laser_tracer")
if matTrait:IsError() then matTrait = Material("trails/laser") end

local blanc = Color(255, 255, 255, 200)

EFFECT.Speed = 9000
EFFECT.TracerLength = 180
EFFECT.Largeur = 5

function EFFECT:Init(data)
    local ent = data:GetEntity()
    local wep, ow = ent, nil

    if IsValid(ent) and ent:IsPlayer() then
        ow, wep = ent, ent:GetActiveWeapon()
    elseif IsValid(ent) then
        ow = ent:GetOwner()
    end

    self.WeaponEnt = wep
    local att = data:GetAttachment()
    if IsValid(wep) and wep.GetMuzzleAttachment then att = wep:GetMuzzleAttachment() end

    self.StartPos = self:GetTracerShootPos(data:GetStart(), wep, att)
    self.EndPos = data:GetOrigin()
    self.Length = (self.EndPos - self.StartPos):Length()
    self.Life = 0
    self.MaxLife = math.max(self.Length / self.Speed, 0.03)
    self:SetRenderBoundsWS(self.StartPos, self.EndPos)

    local A = SunsetAmelio
    local id = (IsValid(ow) and ow.GetNW2String) and ow:GetNW2String(A and A.NW_TRACEUR or "SA_Tr", "") or ""
    self.Def = A and A.CouleurParId and A.CouleurParId[id]
    self.Graine = math.random(0, 359)
    self.Couleur = self.Def and A.CouleurEffet(self.Def, self.Graine) or Color(255, 200, 120)
end

function EFFECT:Think()
    self.Life = self.Life + FrameTime() / self.MaxLife
    return self.Life < 1
end

function EFFECT:Render()
    if self.Length <= 1 then return end

    local col = self.Couleur
    if self.Def and self.Def.effet == "disco" then
        col = SunsetAmelio.CouleurEffet(self.Def, self.Graine)
    end

    local debut = self.Life
    local fin = math.min(self.Life + self.TracerLength / self.Length, 1)
    local p1 = LerpVector(debut, self.StartPos, self.EndPos)
    local p2 = LerpVector(fin, self.StartPos, self.EndPos)

    render.SetMaterial(matTrait)
    render.DrawBeam(p1, p2, self.Largeur, 0, 1, col)
    render.DrawBeam(p1, p2, self.Largeur * 0.35, 0, 1, blanc) -- cœur blanc : la balle brille
end

