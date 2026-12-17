-- oink.industries
-- lua source: addons/sunseteasy_tirbut/lua/sunseteasy_tirbut/cl_tirbut.lua
--[[
    SunsetEasyRP - Tir au but / Combos (retourne, marteau, Shoryuken, suplex, home run)
    Client : pantins (tireur, et victime des combos), accessoire en main,
    camera exterieure, polices

    Les pantins sont des modeles client que chaque joueur anime a partir de la
    meme horloge (CurTime). Leur posture est construite os par os en
    coordonnees du monde (sh_tirbut.lua), a partir du repere du pantin, donc
    sans dependre des axes locaux des os du modele.
]]--

SunsetTirBut = SunsetTirBut or {}
SunsetTirBut.ScenesClient = SunsetTirBut.ScenesClient or {}
local C = SunsetTirBut.Config
local K = SunsetTirBut.Combo
local Scenes = SunsetTirBut.ScenesClient

local vHaut = Vector(0, 0, 1)
local vCouleurDefaut = Vector(62 / 255, 88 / 255, 106 / 255)

surface.CreateFont("SunsetTirBut_Titre", { font = "Roboto", size = 17, weight = 800, extended = true })
surface.CreateFont("SunsetTirBut_Texte", { font = "Roboto", size = 16, weight = 500, extended = true })

--------------------------------------------------------------------------------
-- Squelette des pantins (appele a chaque construction de leurs os)
--------------------------------------------------------------------------------
local function Descendants(ent)
    if ent.SunsetTirBut_Descendants then return ent.SunsetTirBut_Descendants end
    local n = ent:GetBoneCount()
    local tEnfants = {}
    for i = 0, n - 1 do
        local p = ent:GetBoneParent(i)
        if p and p >= 0 then
            tEnfants[p] = tEnfants[p] or {}
            table.insert(tEnfants[p], i)
        end
    end
    local tRes = {}
    local function Collecter(i, t)
        t[#t + 1] = i
        for _, e in ipairs(tEnfants[i] or {}) do Collecter(e, t) end
    end
    for i = 0, n - 1 do
        tRes[i] = {}
        Collecter(i, tRes[i])
    end
    ent.SunsetTirBut_Descendants = tRes
    return tRes
end

local function TournerOs(ent, sOs, axe, de, vers, deg)
    if math.abs(deg) < 0.01 then return end
    local i = ent:LookupBone(sOs)
    if not i then return end
    local m0 = ent:GetBoneMatrix(i)
    if not m0 then return end
    local Rot = SunsetTirBut.Tourner(axe, de, vers, deg, m0:GetTranslation())
    for _, b in ipairs(Descendants(ent)[i]) do
        local m = ent:GetBoneMatrix(b)
        if m then ent:SetBoneMatrix(b, Rot * m) end
    end
end

-- { champ de posture, os, axe, sens positif de -> vers } ; dans le repere du
-- pantin (av = devant lui, dr = sa droite, haut). Buste d'abord (il emporte
-- bras et tete), puis bras, puis jambes.
local tSquelette = {
    { "buste",   "ValveBiped.Bip01_Spine",      "dr", "haut", "-av" }, -- + = en arriere
    { "torsion", "ValveBiped.Bip01_Spine1",     "haut", "av", "-dr" }, -- + = tourne a gauche
    { "tete",    "ValveBiped.Bip01_Head1",      "dr", "haut", "av" },  -- + = baisse la tete
    { "brasAvG", "ValveBiped.Bip01_L_UpperArm", "dr", "bas",  "av" },  -- bras leve devant
    { "brasG",   "ValveBiped.Bip01_L_UpperArm", "av", "bas",  "-dr" }, -- bras ecarte
    { "coudeG",  "ValveBiped.Bip01_L_Forearm",  "dr", "bas",  "av" },
    { "brasAvD", "ValveBiped.Bip01_R_UpperArm", "dr", "bas",  "av" },
    { "brasD",   "ValveBiped.Bip01_R_UpperArm", "av", "bas",  "dr" },
    { "coudeD",  "ValveBiped.Bip01_R_Forearm",  "dr", "bas",  "av" },
    { "hanche",  "ValveBiped.Bip01_R_Thigh",    "dr", "bas",  "av" },  -- jambe vers l'avant
    { "genou",   "ValveBiped.Bip01_R_Calf",     "dr", "bas",  "-av" }, -- flexion du genou
    { "hancheG", "ValveBiped.Bip01_L_Thigh",    "dr", "bas",  "av" },
    { "genouG",  "ValveBiped.Bip01_L_Calf",     "dr", "bas",  "-av" },
}

local function ConstruireOs(ent)
    local p = ent.SunsetTirBut_Pose
    if not p then return end
    local ang = ent:GetAngles()
    local av, dr, haut = ang:Forward(), ang:Right(), ang:Up()
    local tDir = { av = av, ["-av"] = -av, dr = dr, ["-dr"] = -dr, haut = haut, bas = -haut }
    for _, def in ipairs(tSquelette) do
        local deg = p[def[1]]
        if deg then TournerOs(ent, def[2], tDir[def[3]], tDir[def[4]], tDir[def[5]], deg) end
    end
end

--------------------------------------------------------------------------------
-- Pantins
--------------------------------------------------------------------------------
local function Sequence(ent, sNom, ...)
    local seq = ent:LookupSequence(sNom)
    if seq and seq >= 0 then return seq end
    for _, iAct in ipairs({ ... }) do
        seq = ent:SelectWeightedSequence(iAct)
        if seq and seq >= 0 then return seq end
    end
    return 0
end

local function CreerPantin(sModele, ent, yaw)
    if not sModele or sModele == "" then
        sModele = IsValid(ent) and ent:GetModel() or "models/player/kleiner.mdl"
    end
    local pantin = ClientsideModel(sModele, RENDERGROUP_OPAQUE)
    if not IsValid(pantin) then return end
    pantin:SetAngles(Angle(0, yaw, 0))
    if IsValid(ent) then
        pantin:SetSkin(ent:GetSkin())
        for _, bg in ipairs(ent:GetBodyGroups() or {}) do
            pantin:SetBodygroup(bg.id, ent:GetBodygroup(bg.id))
        end
        if ent.GetPlayerColor then
            local col = ent:GetPlayerColor()
            pantin.GetPlayerColor = function() return col end
        end
    end
    pantin:AddCallback("BuildBonePositions", ConstruireOs)
    pantin.seqRepos = Sequence(pantin, "idle_all_01", ACT_HL2MP_IDLE, ACT_IDLE)
    pantin.seqCourse = Sequence(pantin, "run_all_01", ACT_HL2MP_RUN, ACT_RUN)
    return pantin
end

-- Place et anime un pantin ; bCourse : animation de course, sinon debout
local function Animer(pantin, pos, ang, bCourse, t, pose)
    local seq = bCourse and pantin.seqCourse or pantin.seqRepos
    pantin:SetPos(pos)
    pantin:SetAngles(ang)
    if pantin:GetSequence() ~= seq then pantin:ResetSequence(seq) end
    local cycle = 0
    if bCourse or not pose then
        cycle = (t / math.max(pantin:SequenceDuration(seq), 0.1)) % 1
    end
    pantin:SetCycle(cycle)
    pantin:SetPoseParameter("move_x", bCourse and 1 or 0)
    pantin:SetPoseParameter("move_y", 0)
    pantin.SunsetTirBut_Pose = pose
    pantin:InvalidateBoneCache()
end

local function PoserAuSol(pos)
    local tr = util.TraceLine({
        start = pos + vHaut * 30,
        endpos = pos - vHaut * 60,
        mask = MASK_PLAYERSOLID_BRUSHONLY,
    })
    return tr.Hit and tr.HitPos or pos
end

--------------------------------------------------------------------------------
-- Scenes
--------------------------------------------------------------------------------
local function Supprimer(id)
    local s = Scenes[id]
    if not s then return end
    if IsValid(s.pantin) then s.pantin:Remove() end
    if IsValid(s.pantinV) then s.pantinV:Remove() end
    if IsValid(s.accessoire) then s.accessoire:Remove() end
    Scenes[id] = nil
end


net.Receive("SunsetTirBut_Debut", function()
    local s = { evenements = {} }
    s.id = net.ReadUInt(16)
    s.type = net.ReadString()
    s.tireur = net.ReadEntity()
    s.victime = net.ReadEntity()
    local sModeleT = net.ReadString()
    local sModeleV = net.ReadString()
    s.iRag = net.ReadUInt(16)
    s.yaw = net.ReadFloat()
    s.t0 = net.ReadFloat()
    s.depart = net.ReadVector()
    local def = K.Types[s.type]
    if def then
        s.prise = net.ReadVector()
        s.dureeApproche = net.ReadFloat()
        K.Preparer(s)
        local cfg = def.cfg
        s.camCote, s.camDistance, s.camPlongee = cfg.CameraCote, cfg.DistanceCamera, cfg.CameraPlongee
        s.evenements = def.Evenements and def.Evenements(s.T) or {}
    else
        s.appui = net.ReadVector()
        s.posTete = net.ReadVector()
        s.dureeCourse = net.ReadFloat()
        s.T = SunsetTirBut.Temps(s.dureeCourse)
        s.camCote, s.camDistance, s.camPlongee = C.CameraCote, C.DistanceCamera, C.CameraPlongee
        s.evenements = { { t = s.T.frappe + C.Armer, son = C.SonFrappe, pos = s.appui + vHaut * 30, ton = 95 } }
    end

    local ang = Angle(0, s.yaw, 0)
    s.angles = ang
    s.avant = ang:Forward()
    s.droite = ang:Right()

    -- Une scene precedente des memes joueurs ne doit pas rester affichee
    for id, autre in pairs(Scenes) do
        if autre.tireur == s.tireur or autre.victime == s.victime then Supprimer(id) end
    end

    s.pantin = CreerPantin(sModeleT, s.tireur, s.yaw)
    if not IsValid(s.pantin) then return end
    s.pantin:SetPos(s.depart)
    if def then
        s.pantinV = CreerPantin(sModeleV, s.victime, s.yaw + def.yawVictime)
        -- Objet tenu en main droite : simple modele, rien n'est donne au joueur
        if def.Accessoire then
            s.accessoire = ClientsideModel(def.Accessoire.modele, RENDERGROUP_OPAQUE)
            if IsValid(s.accessoire) then s.accessoire:SetNoDraw(true) end
        end
    end

    Scenes[s.id] = s
end)

net.Receive("SunsetTirBut_Fin", function()
    Supprimer(net.ReadUInt(16))
end)

-- Tir au but : placement, course, frappe (la victime est deja un ragdoll)
local function MajTirBut(s, t)
    local T = s.T
    local pos, bCourse, pose
    if t < T.course then
        pos = s.depart
    elseif t < T.frappe then
        local f = (t - T.course) / math.max(s.dureeCourse, 0.01)
        pos, bCourse = LerpVector(f, s.depart, s.appui), true
        t = t - T.course
    else
        pos = s.appui
        pose = SunsetTirBut.Pose(t - T.frappe, s.pose)
        pose.hancheG = pose.genouG * 0.5
        s.pose = pose
    end
    Animer(s.pantin, PoserAuSol(pos), s.angles, bCourse, t, pose)
    s.cibleT = s.pantin:GetPos() + vHaut * 40

    local rag = Entity(s.iRag)
    s.cibleV = IsValid(rag) and rag:WorldSpaceCenter() or s.posTete
end

-- Objet en main droite : dans le prolongement de l'avant-bras, tenu au point
-- acc.prise du modele (le pied-de-biche est dans l'axe Y de son modele)
local function PlacerAccessoire(s, t)
    local acc, prop = s.def.Accessoire, s.accessoire
    if not IsValid(prop) then return end
    local bVisible = t >= s.T[acc.de] and t <= s.T[acc.a]
    prop:SetNoDraw(not bVisible)
    if not bVisible then return end

    local pantin = s.pantin
    local iMain = pantin:LookupBone("ValveBiped.Bip01_R_Hand")
    local iAvantBras = pantin:LookupBone("ValveBiped.Bip01_R_Forearm")
    if not iMain or not iAvantBras then return end
    pantin:SetupBones()
    local mMain, mAvantBras = pantin:GetBoneMatrix(iMain), pantin:GetBoneMatrix(iAvantBras)
    if not mMain or not mAvantBras then return end

    local pMain = mMain:GetTranslation()
    local vAxe = (pMain - mAvantBras:GetTranslation()):GetNormalized()
    local vHautObjet = pantin:GetUp() - vAxe * pantin:GetUp():Dot(vAxe)
    if vHautObjet:LengthSqr() < 0.01 then vHautObjet = pantin:GetForward() - vAxe * pantin:GetForward():Dot(vAxe) end
    vHautObjet:Normalize()
    -- Repere du modele : Y (gauche) = axe de l'avant-bras, Z = vers le haut
    local ang = vAxe:Cross(vHautObjet):AngleEx(vHautObjet)
    local g = acc.prise
    local pPrise = pMain + vAxe * 3
    prop:SetPos(pPrise - ang:Forward() * g.x + ang:Right() * g.y - ang:Up() * g.z)
    prop:SetAngles(ang)
end

-- Combos : approche, puis images cles des deux pantins ; la victime reste un
-- pantin jusqu'a ce que son ragdoll apparaisse au moment du coup
local function MajCombo(s, t)
    local T = s.T

    -- Tireur
    if t < T.saisie then
        local f = T.saisie > 0 and t / T.saisie or 1
        local pos = LerpVector(f, s.depart, s.prise)
        Animer(s.pantin, PoserAuSol(pos), s.angles, T.saisie > 0.15, t, nil)
        s.cibleT = s.pantin:GetPos() + vHaut * 40
    else
        local bassin, ang, pose = K.Tireur(s, t, s.poseT)
        s.poseT = pose
        Animer(s.pantin, K.Origine(bassin, ang), ang, false, t, pose)
        s.cibleT = bassin
    end
    if s.def.Accessoire then PlacerAccessoire(s, t) end

    -- Victime
    local rag = Entity(s.iRag)
    local bRagVisible = IsValid(rag) and not rag:GetNoDraw()
    if IsValid(s.pantinV) and not s.bVictimeCachee then
        if t >= T.impact and (bRagVisible or t > T.impact + 1) then
            s.bVictimeCachee = true
            s.pantinV:SetNoDraw(true)
        else
            local bassin, ang, pose = K.Victime(s, t, s.poseV)
            s.poseV = pose
            Animer(s.pantinV, K.Origine(bassin, ang), ang, false, t, t >= T.saisie and pose or nil)
            s.cibleV = bassin
        end
    end
    if bRagVisible then s.cibleV = rag:WorldSpaceCenter() end
end

hook.Add("Think", "SunsetTirBut_Pantins", function()
    if next(Scenes) == nil then return end
    local tNow = CurTime()
    for id, s in pairs(Scenes) do
        local t = tNow - s.t0

        if t > s.T.finTireur + 0.2 or not IsValid(s.pantin) then
            Supprimer(id)
        else
            -- Couleur du joueur sur son ragdoll
            local rag = Entity(s.iRag)
            if IsValid(rag) and not rag.GetPlayerColor then
                rag.GetPlayerColor = function(self)
                    return self:GetNW2Vector("SunsetTirBut_Couleur", vCouleurDefaut)
                end
            end

            if s.def then MajCombo(s, t) else MajTirBut(s, t) end

            -- Sons (et secousses) aux instants prevus
            for _, ev in ipairs(s.evenements) do
                if not ev.bFait and t >= ev.t then
                    ev.bFait = true
                    if t < ev.t + 0.5 then
                        -- qui : "T" = sur le tireur, "V" = sur la victime ; sinon ev.pos
                        local pos = ev.pos
                        if ev.qui == "T" then pos = s.cibleT elseif ev.qui == "V" then pos = s.cibleV end
                        if pos then
                            sound.Play(ev.son, pos, ev.volume or 75, ev.ton or 100)
                            if ev.secousse then util.ScreenShake(pos, ev.secousse, 10, 0.25, 250) end
                        end
                    end
                end
            end
        end
    end
end)

--------------------------------------------------------------------------------
-- Camera exterieure des deux joueurs
--------------------------------------------------------------------------------
local function SceneDe(ply)
    for _, s in pairs(Scenes) do
        if s.tireur == ply or s.victime == ply then return s end
    end
end

-- Le joueur est gele (Freeze) : le moteur recopie son ancien regard a chaque
-- commande, la souris ne tourne donc plus la vue. La camera a ses propres
-- angles, pilotes directement par la souris, et la molette regle la distance.
local angCamera
local fDistance

local cvSensi = GetConVar("sensitivity")
local cvYaw = GetConVar("m_yaw")
local cvPitch = GetConVar("m_pitch")

hook.Add("InputMouseApply", "SunsetTirBut_Camera", function(cmd, x, y)
    if not angCamera or not SunsetTirBut.Occupe(LocalPlayer()) then return end
    local fSensi = cvSensi and cvSensi:GetFloat() or 3
    angCamera.p = math.Clamp(angCamera.p + y * fSensi * (cvPitch and cvPitch:GetFloat() or 0.022), -89, 89)
    angCamera.y = angCamera.y - x * fSensi * (cvYaw and cvYaw:GetFloat() or 0.022)
    return true
end)

hook.Add("PlayerBindPress", "SunsetTirBut_Camera", function(ply, sBind, bAppui)
    if not bAppui or not angCamera or not SunsetTirBut.Occupe(ply) then return end
    if sBind:find("invprev", 1, true) then
        fDistance = math.max((fDistance or C.DistanceCamera) - 20, 60)
        return true
    elseif sBind:find("invnext", 1, true) then
        fDistance = math.min((fDistance or C.DistanceCamera) + 20, 400)
        return true
    end
end)

hook.Add("CalcView", "SunsetTirBut_Camera", function(ply, origin, angles, fov)
    if not SunsetTirBut.Occupe(ply) then
        angCamera, fDistance = nil, nil
        return
    end
    local s = SceneDe(ply)
    if not s then return end

    -- Depart : regard du joueur, decale sur le cote et un peu plus haut
    if not angCamera then
        angCamera = Angle(math.Clamp(angles.p + s.camPlongee, -89, 89), angles.y + s.camCote, 0)
        fDistance = s.camDistance
    end

    local cible
    if s.tireur == ply then
        cible = s.cibleT or s.depart + vHaut * 40
    else
        cible = s.cibleV or s.depart + vHaut * 40
    end

    local angCam = Angle(angCamera.p, angCamera.y, 0)

    local tr = util.TraceHull({
        start = cible,
        endpos = cible - angCam:Forward() * (fDistance or s.camDistance),
        mins = Vector(-5, -5, -5),
        maxs = Vector(5, 5, 5),
        mask = MASK_SOLID_BRUSHONLY,
    })
    return { origin = tr.HitPos, angles = angCam, fov = fov, drawviewer = false }
end)

hook.Add("PreDrawViewModel", "SunsetTirBut_Camera", function()
    if SunsetTirBut.Occupe(LocalPlayer()) then return true end
end)

