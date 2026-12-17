-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/weapons/platup_hands/shared.lua
--[[
    Sunset EasyRP - PlateUp
    Mains de cuisinier (SWEP donné au métier).
      Clic gauche         : prendre, poser, combiner, dresser, servir, prendre la
                            commande, ramasser ; sur un JOUEUR avec un plat dressé en
                            main : le lui donner (vente RP, il le mange avec E)
      Clic droit maintenu : découper, pétrir, plier, servir une portion, laver
      E maintenu          : manger le plat dressé qu'on tient (tout joueur, cf. sv_core)
      R                   : livre de recettes

    Vue à la première personne : le modèle de vue par défaut est masqué et
    remplacé par UN gant blanc modélisé (main droite, bas de l'écran) avec
    trois postures : main vide, main portant un objet (paume vers le haut,
    l'objet posé dessus), main en action (à plat, geste de pétrissage /
    découpe / frottement). Balancement, geste de saisie au clic.
]]--

SWEP.PrintName = "Mains de cuisinier"
SWEP.Author = "Sunset"
SWEP.Category = "Sunset PlateUp"
SWEP.Instructions = "Clic gauche : prendre, poser, servir, donner un plat à un joueur. Clic droit maintenu : découper, pétrir, laver. E maintenu : manger. R : livre de recettes."
SWEP.Purpose = "Cuisiner et servir les clients du restaurant."
SWEP.Spawnable = true
SWEP.AdminOnly = true   -- données par le métier, pas par le menu Q

-- Modèle de vue jamais dessiné (PreDrawViewModel le remplace par le gant)
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false   -- réticule dessiné par cl_hud (anneau accentué sur une cible utilisable)
SWEP.DrawWeaponInfoBox = false
SWEP.Slot = 0
SWEP.SlotPos = 5

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local C = PlateUp.Config

function SWEP:Initialize()
    self:SetHoldType("fist")
    self.CurHold = "fist"
end

function SWEP:Deploy()
    self.CurHold = nil
    return true
end

function SWEP:Holster()
    return true
end

function SWEP:ShouldDropOnDie() return false end
function SWEP:CanBePickedUpByNPCs() return false end
function SWEP:DrawWorldModel() end

-- Entité PlateUp visée (trace fine puis trace large pour tolérer les petits objets)
function SWEP:GetTargetEntity()
    local o = self:GetOwner()
    if not IsValid(o) then return nil end
    local vStart = o:EyePos()
    local vEnd = vStart + o:GetAimVector() * C.UseDistance
    local tr = util.TraceLine({ start = vStart, endpos = vEnd, filter = o, mask = MASK_SOLID })
    if IsValid(tr.Entity) and tr.Entity.PlatupKind then return tr.Entity end
    tr = util.TraceHull({ start = vStart, endpos = vEnd, filter = o, mask = MASK_SOLID, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6) })
    if IsValid(tr.Entity) and tr.Entity.PlatupKind then return tr.Entity end
    return nil
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.3)
    if CLIENT then
        if IsFirstTimePredicted() then self.GrabAt = RealTime() end
        return
    end
    local o = self:GetOwner()
    local ent = self:GetTargetEntity()
    if IsValid(ent) then PlateUp.Interact(o, ent) return end
    -- clic sur un joueur avec un plat dressé en main : on le lui donne
    local target = self:GetTargetPlayer()
    if IsValid(target) then PlateUp.GiveDish(o, target) end
end

-- Joueur visé (pour lui donner un plat dressé)
function SWEP:GetTargetPlayer()
    local o = self:GetOwner()
    if not IsValid(o) then return nil end
    local vStart = o:EyePos()
    local tr = util.TraceLine({ start = vStart, endpos = vStart + o:GetAimVector() * C.UseDistance, filter = o, mask = MASK_SOLID })
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() and tr.Entity:Alive() then return tr.Entity end
    return nil
end

function SWEP:SecondaryAttack()
    -- l'action maintenue est gérée dans Think
end

function SWEP:Reload()
    if (self.NextBook or 0) > CurTime() then return end
    self.NextBook = CurTime() + 0.6
    if CLIENT and IsFirstTimePredicted() and PlateUp.OpenBookLocal then
        PlateUp.OpenBookLocal()
    end
end

function SWEP:Think()
    local o = self:GetOwner()
    if not IsValid(o) then return end

    -- posture à la troisième personne selon l'objet tenu
    local sHold = PlateUp.GetHand(o) and "slam" or "fist"
    if self.CurHold ~= sHold then
        self.CurHold = sHold
        self:SetHoldType(sHold)
    end

    if not SERVER then return end

    -- plus cuisinier (ni admin) : les mains disparaissent, l'assiette éventuelle est rendue
    if (self.NextJobCheck or 0) < CurTime() then
        self.NextJobCheck = CurTime() + 1
        if not table.IsEmpty(C.Jobs) and not PlateUp.CanCook(o) and not PlateUp.IsAdmin(o) then
            PlateUp.EatReset(o)
            PlateUp.RecoverHandPlates(o)
            o:StripWeapon("platup_hands")
            return
        end
    end

    -- (manger = touche E maintenue : géré pour tous les joueurs dans sv_core, hook Think)
    if o:KeyDown(IN_ATTACK2) then
        local now = CurTime()
        local fDt = math.min(now - (self.LastActTime or now), 0.2)
        self.LastActTime = now
        local ent = self:GetTargetEntity()
        if IsValid(ent) then PlateUp.ActTick(o, ent, fDt) end
    else
        self.LastActTime = nil
    end
end

-- ===========================================================================
--  Client : gant modélisé à la place du modèle de vue
-- ===========================================================================
if CLIENT then

    -- Réglages en direct (console) :
    --   platup_hand_offset  "avant droite haut"    position du gant par rapport à l'oeil (toutes postures)
    --   platup_hand_ang     "tangage lacet roulis" orientation main vide / main qui porte (roulis 120 = paume vers le haut)
    --   platup_hand_ang_act "tangage lacet roulis" orientation pendant une action (paume vers le bas)
    --   platup_hand_scale   échelle du gant ET de l'objet tenu (la position ne bouge pas)
    local cvOffset = CreateClientConVar("platup_hand_offset", "24 10 -9", true, false, "Position du gant : avant droite haut")
    local cvAng = CreateClientConVar("platup_hand_ang", "8 25 120", true, false, "Orientation du gant (vide / porte) : tangage lacet roulis")
    local cvAngAct = CreateClientConVar("platup_hand_ang_act", "30 -10 0", true, false, "Orientation du gant en action : tangage lacet roulis")
    local cvScale = CreateClientConVar("platup_hand_scale", "0.8", true, false, "Échelle du gant et de l'objet tenu")

    local vHandOff = Vector(24, 10, -9)
    local aHandRot = Angle(8, 25, 120)
    local aActRot = Angle(30, -10, 0)
    local function parse3(s)
        local x, y, z = string.match(s or "", "([%-%d%.]+)%s+([%-%d%.]+)%s+([%-%d%.]+)")
        if not x then return nil end
        return tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0
    end
    local function refresh()
        local x, y, z = parse3(cvOffset:GetString())
        if x then vHandOff = Vector(x, y, z) end
        local p, yw, r = parse3(cvAng:GetString())
        if p then aHandRot = Angle(p, yw, r) end
        local p2, yw2, r2 = parse3(cvAngAct:GetString())
        if p2 then aActRot = Angle(p2, yw2, r2) end
    end
    refresh()
    cvars.AddChangeCallback("platup_hand_offset", refresh, "PlateUp_Hand")
    cvars.AddChangeCallback("platup_hand_ang", refresh, "PlateUp_Hand")
    cvars.AddChangeCallback("platup_hand_ang_act", refresh, "PlateUp_Hand")

    -- Postures : modèle + décalage de position (avant, droite, haut) ajouté à platup_hand_offset.
    -- L'orientation vient des cvars ci-dessus (même orientation main vide et main qui porte,
    -- pour que l'objet se pose sur la paume sans que la main se retourne).
    local tPoses = {
        idle  = { mdl = "glove_idle",  pos = Vector(0, 0, 0) },
        carry = { mdl = "glove_carry", pos = Vector(-2, -4, 1) },
        act   = { mdl = "glove_act",   pos = Vector(4, -3, -1) },
    }

    local function isHands(wep)
        return IsValid(wep) and wep:GetClass() == "platup_hands"
    end

    -- Posture courante : "act" si le clic droit est maintenu sur une action valide,
    -- "carry" si un objet est en main, sinon "idle". Renvoie aussi le type d'action.
    function SWEP:GetHandPose(ply, hand)
        if ply:KeyDown(IN_ATTACK2) then
            local ent = self:GetTargetEntity()
            if IsValid(ent) then
                local a = PlateUp.ResolveAct(ply, ent, hand)
                if a and a.ok ~= false then return "act", a.type end
            end
        end
        -- touche E maintenue avec un plat dressé : geste « manger »
        if ply:KeyDown(IN_USE) and hand and hand.plated then return "carry", "eat" end
        if hand then return "carry" end
        return "idle"
    end

    -- Le modèle de vue par défaut n'est jamais dessiné : on dessine le gant à la place
    function SWEP:PreDrawViewModel(vm, wep, ply)
        if C.HandsStyle ~= "none" then
            local bOk, sErr = pcall(self.DrawGlove, self, ply)
            if not bOk then ErrorNoHalt("[PlateUp] gant : " .. tostring(sErr) .. "\n") end
        end
        return true
    end

    hook.Add("PreDrawPlayerHands", "PlateUp_HideHands", function(hands, vm, ply, wep)
        if isHands(wep) then return true end
    end)

    function SWEP:DrawGlove(ply)
        if not IsValid(ply) or not ply:Alive() then return end
        local hand = PlateUp.GetHand(ply)
        local sPose, sKind = self:GetHandPose(ply, hand)
        local tPose = tPoses[sPose] or tPoses.idle
        local fScale = math.max(cvScale:GetFloat(), 0.1)
        local ang = EyeAngles()
        local vEye = EyePos()
        local t = RealTime()
        local fDt = math.min(RealFrameTime(), 0.1)

        -- transition douce entre postures (position et orientation)
        local aTarget = (sPose == "act") and aActRot or aHandRot
        self.PoseOff = self.PoseOff and LerpVector(math.min(fDt * 10, 1), self.PoseOff, tPose.pos) or tPose.pos
        self.PoseAng = self.PoseAng and LerpAngle(math.min(fDt * 10, 1), self.PoseAng, aTarget) or aTarget

        -- inertie du regard (pas de balancement de marche : saccadé, retiré à la demande)
        local fDYaw = math.AngleDifference(ang.y, self.LastYaw or ang.y)
        local fDPitch = math.AngleDifference(ang.p, self.LastPitch or ang.p)
        self.LastYaw, self.LastPitch = ang.y, ang.p
        self.SwayR = Lerp(math.min(fDt * 8, 1), self.SwayR or 0, math.Clamp(-fDYaw * 0.35, -3, 3))
        self.SwayU = Lerp(math.min(fDt * 8, 1), self.SwayU or 0, math.Clamp(fDPitch * 0.25, -2, 2))

        -- geste de saisie au clic (0,35 s)
        local fReach = 0
        local fGrab = (t - (self.GrabAt or -10)) / 0.35
        if fGrab >= 0 and fGrab < 1 then fReach = math.sin(fGrab * math.pi) end

        -- geste d'action : pétrir / découper = va-et-vient vertical, laver = frottement latéral,
        -- manger = la main monte vers le visage
        local fActF, fActR, fActU, fActPitch = 0, 0, 0, 0
        if sKind == "eat" then
            local c = (1 - math.cos(t * 2 * math.pi * 1.6)) / 2
            fActF = -6 - c * 2
            fActR = -4
            fActU = 5 + c * 1.5
        elseif sPose == "act" then
            local fPh = t * 2 * math.pi * 2.2
            if sKind == "wash" then
                fActR = math.sin(fPh) * 2.5
                fActU = -0.6
            else
                local c = (1 - math.cos(fPh)) / 2
                fActF = c * 2.5
                fActU = -c * 3
                fActPitch = c * 18
            end
        end

        -- position de repos : les décalages ne sont PAS multipliés par l'échelle, sinon
        -- rapprocher une main plus petite annule visuellement le changement de taille
        local vOff = vHandOff + self.PoseOff
        local vPos = vEye
            + ang:Forward() * vOff.x
            + ang:Right() * (vOff.y + self.SwayR)
            + ang:Up() * (vOff.z + self.SwayU)

        -- point d'approche : pendant une action (ou une saisie), la main s'avance vers
        -- l'objet visé en restant EN DESSOUS de lui pour ne pas le cacher. Le modèle de
        -- vue a son propre FOV, donc on passe par l'écran : position écran de l'objet
        -- (projection monde) -> rayon dans la projection du modèle de vue.
        local bWantReach = (sPose == "act") or (fReach > 0)
        local fTargetBlend = 0
        if bWantReach then
            local ent = self:GetTargetEntity()
            if IsValid(ent) then
                local vWorld = ent.GetTopPos and ent:GetTopPos() or ent:WorldSpaceCenter()
                local tScr = vWorld:ToScreen()
                if tScr.visible then
                    local w, h = ScrW(), ScrH()
                    local sx = math.Clamp(tScr.x + w * 0.05, 0, w)
                    local sy = math.Clamp(tScr.y + h * 0.20, 0, h)
                    local fFov = self.ViewModelFOV or 54
                    local vDir = util.AimVector(ang, fFov, sx, sy, w, h)
                    local fDist = math.Clamp(vEye:Distance(vWorld) * 0.45, 12, 22)
                    self.ReachPos = vEye + vDir * fDist
                    local aObj = util.AimVector(ang, fFov, math.Clamp(tScr.x, 0, w), math.Clamp(tScr.y, 0, h), w, h):Angle()
                    self.ReachYaw = math.AngleDifference(aObj.y, ang.y)
                    fTargetBlend = (sPose == "act") and 0.85 or (fReach * 0.7)
                end
            end
        end
        self.ReachBlend = Lerp(math.min(fDt * 10, 1), self.ReachBlend or 0, fTargetBlend)
        if self.ReachPos and self.ReachBlend > 0.001 then
            vPos = LerpVector(self.ReachBlend, vPos, self.ReachPos)
        end
        -- saisie sans cible identifiée : simple poussée vers l'avant
        if fReach > 0 and fTargetBlend <= 0 then
            vPos = vPos + ang:Forward() * (fReach * 5) - ang:Up() * (fReach * 1.5)
        end
        -- mouvement de l'action (va-et-vient) par-dessus
        vPos = vPos + ang:Forward() * fActF + ang:Right() * fActR + ang:Up() * fActU

        local hang = Angle(ang.p, ang.y, ang.r)
        local aRot = self.PoseAng
        hang:RotateAroundAxis(hang:Up(), aRot.y + (self.ReachYaw or 0) * self.ReachBlend)
        hang:RotateAroundAxis(hang:Right(), aRot.p + fActPitch)
        hang:RotateAroundAxis(hang:Forward(), aRot.r)

        PlateUp.DrawPart(tPose.mdl, nil, vPos, hang, fScale)

        -- objet porté : posé sur la paume (face -Z du modèle), à plat par rapport au monde
        if hand and sPose ~= "act" then
            local vPalm = vPos + hang:Forward() * (4.2 * fScale) - hang:Up() * (1.6 * fScale)
            PlateUp.DrawItem(hand, vPalm, Angle(0, ang.y, 0), fScale * 0.9)
        end
    end
end

