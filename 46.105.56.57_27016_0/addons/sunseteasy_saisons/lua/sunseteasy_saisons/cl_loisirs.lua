-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_loisirs.lua
--[[
    SunsetEasyRP - Saisons
    Client : grande roue, patins, luge et sa camera, son de la glace

    La roue n'est pas une entite : le rotor et les nacelles sont dessines a partir de la formule
    de sh_loisirs.lua, et seulement si elle est dans le champ et a portee. Une nacelle = le meme
    modele dessine 16 fois. Les patins : un seul modele, deplace sur chaque patineur.
]]--

local C = SunsetSaisons.Config
local P, R, L = C.Patinoire, C.Roue, C.Luge
local PATINE, LUGE = SunsetSaisons.LoisirPatine, SunsetSaisons.LoisirLuge

-- ---------------------------------------------------------------------------
-- Grande roue
-- ---------------------------------------------------------------------------
local eRotor, eNacelle
local vAxe, aNacelle
local fRayonVue = R.Rayon + 120
local fSinYaw, fCosYaw = 0, 1
-- objets reutilises a chaque image (16 nacelles : pas de Vector/Angle neufs pour le ramasse-miettes)
local aRotor, vPivot = Angle(), Vector()
local STEP_NACELLE = 360 / R.Nacelles
local function Recalculer()
    vAxe = R.Pos + Vector(0, 0, R.Axe)
    aNacelle = Angle(0, R.Yaw, 0)
    fSinYaw, fCosYaw = math.sin(math.rad(R.Yaw)), math.cos(math.rad(R.Yaw))
end
Recalculer()
hook.Add("SunsetSaisons.Placements", "SunsetSaisons:LoisirsCl", Recalculer)   -- roue deplacee a l'outil

local function ModeleRoue(sModele)
    local ent = ClientsideModel(sModele, RENDERGROUP_OPAQUE)
    if IsValid(ent) then ent:SetNoDraw(true) end
    return ent
end

local function DessinerRoue(_, bSky)
    if bSky then return end
    local vEye = EyePos()
    if vEye:DistToSqr(vAxe) > R.Distance * R.Distance then return end
    -- derriere la camera, a plus d'un rayon de roue : rien a dessiner
    local vD = vAxe - vEye
    if vD:Dot(EyeVector()) < -fRayonVue and vD:LengthSqr() > fRayonVue * fRayonVue then return end
    if not IsValid(eRotor) then eRotor = ModeleRoue(R.ModeleRotor) end
    if not IsValid(eNacelle) then eNacelle = ModeleRoue(R.ModeleNacelle) end
    if not IsValid(eRotor) or not IsValid(eNacelle) then return end
    local fRoue = SunsetSaisons:AngleRoue(CurTime())
    eRotor:SetPos(vAxe)
    aRotor:SetUnpacked(0, R.Yaw, fRoue)
    eRotor:SetAngles(aRotor)
    eRotor:SetupBones()
    eRotor:DrawModel()
    eNacelle:SetAngles(aNacelle)
    for i = 0, R.Nacelles - 1 do
        -- meme resultat que SunsetSaisons:PivotNacelle : vAxe + Angle(0, Yaw, roulis):Up() * Rayon,
        -- avec Up() d'un angle sans tangage = (sin r * sin y, -sin r * cos y, cos r)
        local fR = math.rad((fRoue + i * STEP_NACELLE) % 360)
        local fSinR = math.sin(fR) * R.Rayon
        vPivot:SetUnpacked(vAxe.x + fSinR * fSinYaw, vAxe.y - fSinR * fCosYaw, vAxe.z + math.cos(fR) * R.Rayon)
        eNacelle:SetPos(vPivot)
        eNacelle:SetSkin(i % R.Skins)
        eNacelle:SetupBones()
        eNacelle:DrawModel()
    end
end

-- ---------------------------------------------------------------------------
-- Patins : dessines apres le joueur, sur l'os de chaque pied
-- ---------------------------------------------------------------------------
local ePatin
local tOs = { { "ValveBiped.Bip01_L_Foot", P.Patin.AngG }, { "ValveBiped.Bip01_R_Foot", P.Patin.AngD } }

local function DessinerPatins(pPlayer)
    if pPlayer:GetNW2Int("Saisons.Loisir", 0) ~= PATINE then return end
    if not IsValid(ePatin) then
        ePatin = ClientsideModel(P.Patin.Modele, RENDERGROUP_OPAQUE)
        if not IsValid(ePatin) then return end
        ePatin:SetNoDraw(true)
    end
    for _, t in ipairs(tOs) do
        local iOs = pPlayer:LookupBone(t[1])
        if iOs then
            local v, a = pPlayer:GetBonePosition(iOs)
            if v then
                local vP, aP = LocalToWorld(P.Patin.Pos, t[2], v, a)
                ePatin:SetPos(vP)
                ePatin:SetAngles(aP)
                ePatin:SetupBones()
                ePatin:DrawModel()
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Luge : un seul modele, deplace sous chaque coureur et couche sur la pente
-- ---------------------------------------------------------------------------
local eLuge

local function DessinerUneLuge(pPlayer)
    if not IsValid(eLuge) then
        eLuge = ClientsideModel(L.Modele, RENDERGROUP_OPAQUE)
        if not IsValid(eLuge) then return end
        eLuge:SetNoDraw(true)
    end
    local v = pPlayer:GetPos()
    local vF = pPlayer:GetVelocity()
    vF.z = 0
    if vF:LengthSqr() < 400 then vF = Angle(0, pPlayer:EyeAngles().y, 0):Forward() else vF:Normalize() end
    local tr = util.TraceLine({ start = v + Vector(0, 0, 40), endpos = v - Vector(0, 0, 120), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then vF = vF - tr.HitNormal * vF:Dot(tr.HitNormal) end
    eLuge:SetPos(v - Vector(0, 0, L.Siege) + vF * 7.5)    -- assise du modele centree a x = -7,5
    eLuge:SetAngles(vF:Angle())
    eLuge:SetupBones()
    eLuge:DrawModel()
end

local function DessinerLuge(pPlayer)
    if pPlayer:GetNW2Int("Saisons.Loisir", 0) == LUGE then DessinerUneLuge(pPlayer) end
end

-- ---------------------------------------------------------------------------
-- Vue de 3e personne : toujours active sur la luge, et calee sur sa direction
-- ---------------------------------------------------------------------------
local fDernierSuivi = 0

local function EnLuge(pPlayer)
    return IsValid(pPlayer) and pPlayer:GetNW2Int("Saisons.Loisir", 0) == LUGE
end

-- La vue revient d'elle-meme derriere la luge des qu'elle avance : le coureur regarde ainsi devant lui,
-- sur tous les ecrans. A l'arret, la souris reste libre pour choisir ou pousser.
local function SuivreLuge(cmd)
    local fT = RealTime()
    local dt = math.min(fT - fDernierSuivi, 0.1)
    fDernierSuivi = fT
    local pLocal = LocalPlayer()
    if not EnLuge(pLocal) then return end
    local vV = pLocal:GetVelocity()
    vV.z = 0
    if vV:LengthSqr() < 400 then return end
    local a = cmd:GetViewAngles()
    local f = 1 - math.exp(-L.Camera.Suivi * dt)
    a.y = a.y + math.AngleDifference(vV:Angle().y, a.y) * f
    a.p = a.p + (L.Camera.Inclinaison - a.p) * f
    a.r = 0
    cmd:SetViewAngles(a)
end

local function VueLuge(pPlayer, vPos, aAngles, fFov)
    if not EnLuge(pPlayer) then return end
    local vFin = vPos - aAngles:Forward() * L.Camera.Distance + Vector(0, 0, L.Camera.Hauteur)
    local tr = util.TraceLine({ start = vPos, endpos = vFin, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then vFin = tr.HitPos + tr.HitNormal * 8 end    -- jamais dans la pente, derriere soi
    return { origin = vFin, angles = aAngles, fov = fFov }
end

local function VoirCoureur(pPlayer)
    if EnLuge(pPlayer) then return true end
end

-- ---------------------------------------------------------------------------
-- Son de la glace et petit rappel a l'ecran pour le joueur local
-- ---------------------------------------------------------------------------
local sonGlisse

local function ArreterGlisse()
    if sonGlisse then
        sonGlisse:Stop()
        sonGlisse = nil
    end
end

timer.Create("SunsetSaisons:Glisse", 0.25, 0, function()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or pLocal:GetNW2Int("Saisons.Loisir", 0) ~= PATINE then
        ArreterGlisse()
        return
    end
    if not sonGlisse then
        sonGlisse = CreateSound(pLocal, P.Son)
        if sonGlisse then sonGlisse:PlayEx(0, 100) end
    end
    if sonGlisse then
        local f = math.Clamp(pLocal:GetVelocity():Length2D() / P.VitesseMax, 0, 1)
        sonGlisse:ChangeVolume(f * 0.5 * math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1), 0.25)
        sonGlisse:ChangePitch(85 + f * 30, 0.25)
    end
end)

-- ---------------------------------------------------------------------------
-- Message quand on vise une nacelle : cherche 6 fois par seconde, seulement pres de la roue
-- ---------------------------------------------------------------------------
local bVise = false

-- Chrono de la luge
local colFond, colTexte = Color(0, 0, 0, 170), Color(255, 240, 200)
local colChrono = Color(255, 255, 255)

local function AfficherLuge()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or pLocal:GetNW2Int("Saisons.Loisir", 0) ~= LUGE then return end
    local w = ScrW() / 2
    local fReste = pLocal:GetNW2Float("Saisons.LoisirT", 0) - CurTime()
    if fReste > 0 then
        draw.SimpleTextOutlined(tostring(math.ceil(fReste)), "DermaLarge", w, ScrH() * 0.35, colChrono, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
        return
    end
    local iRatees = pLocal:GetNW2Int("Saisons.LugeRatees", 0)
    local iPorte = math.min(pLocal:GetNW2Int("Saisons.LugePorte", 1), #L.Portes + 1)
    local s = string.format("%.2f s   Porte %d / %d", -fReste + iRatees * L.Penalite, iPorte - 1, #L.Portes)
    if iRatees > 0 then s = s .. string.format("   (%d ratée%s)", iRatees, iRatees > 1 and "s" or "") end
    draw.WordBox(8, w, ScrH() - 150, s, "DermaLarge", colFond, colTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Viser()
    local pLocal = LocalPlayer()
    bVise = IsValid(pLocal) and pLocal:GetNW2Int("Saisons.Loisir", 0) == 0 and SunsetSaisons:NacelleVisee(pLocal) ~= nil
end

local function AfficherVise()
    if not bVise then return end
    local w, h = ScrW() / 2, ScrH() * 0.58
    draw.WordBox(8, w, h, "E : monter dans la nacelle", "DermaLarge", colFond, colTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ---------------------------------------------------------------------------
-- Allumage / extinction
-- ---------------------------------------------------------------------------
local function Etat()
    if SunsetSaisons.bHiver then
        timer.Create("SunsetSaisons:Viser", 0.15, 0, Viser)
        hook.Add("HUDPaint", "SunsetSaisons:Viser", AfficherVise)
        hook.Add("HUDPaint", "SunsetSaisons:Luge", AfficherLuge)
        hook.Add("PostPlayerDraw", "SunsetSaisons:Luge", DessinerLuge)
        hook.Add("CreateMove", "SunsetSaisons:Luge", SuivreLuge)
        hook.Add("CalcView", "SunsetSaisons:Luge", VueLuge)
        hook.Add("ShouldDrawLocalPlayer", "SunsetSaisons:Luge", VoirCoureur)
        hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Roue", DessinerRoue)
        hook.Add("PostPlayerDraw", "SunsetSaisons:Patins", DessinerPatins)
    else
        timer.Remove("SunsetSaisons:Viser")
        hook.Remove("HUDPaint", "SunsetSaisons:Viser")
        hook.Remove("HUDPaint", "SunsetSaisons:Luge")
        hook.Remove("PostPlayerDraw", "SunsetSaisons:Luge")
        hook.Remove("CreateMove", "SunsetSaisons:Luge")
        hook.Remove("CalcView", "SunsetSaisons:Luge")
        hook.Remove("ShouldDrawLocalPlayer", "SunsetSaisons:Luge")
        if IsValid(eLuge) then eLuge:Remove() end
        bVise = false
        hook.Remove("PostDrawOpaqueRenderables", "SunsetSaisons:Roue")
        hook.Remove("PostPlayerDraw", "SunsetSaisons:Patins")
        if IsValid(eRotor) then eRotor:Remove() end
        if IsValid(eNacelle) then eNacelle:Remove() end
        if IsValid(ePatin) then ePatin:Remove() end
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Loisirs", Etat)

