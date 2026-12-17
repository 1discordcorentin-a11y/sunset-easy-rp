-- oink.industries
-- lua source: addons/sunseteasy_slogs/lua/slogs/cl_combat.lua
--[[
    Sunset Logs - scène 3D rejouable d'un combat (client)

    La scène est rejouée dans la vraie map : une vue (render.RenderView) dans un panel, des modèles
    de joueurs posés côté client (personne d'autre ne les voit), animés d'après les positions
    enregistrées 4 fois par seconde, depuis CFG.Avant secondes avant le premier dégât.
    Pendant le rendu, les VRAIS joueurs (et leurs armes, leurs corps) sont cachés : on ne voit que
    le combat enregistré. On y voit :
      - chaque joueur à sa place, son arme, accroupi / en véhicule / mort, avec son nom au-dessus ;
      - chaque tir (trait de la couleur du tireur, l'impact est retrouvé ici contre la map) ;
      - chaque dégât (trait rouge, impact, « -34 tête » au-dessus de la victime) ;
      - chaque mort : le corps reste couché en rouge, le tir mortel reste tracé en rouge ;
      - la trace des déplacements, les témoins (joueurs proches, en gris).

    Deux interfaces s'en servent :
      - le panneau DHTML (cl_menu_html.lua) : le HTML dessine les commandes, ce fichier la vue 3D ;
      - le panneau Lua des clients 32 bits (Z.Ouvrir, plus bas).
]]

SLogs = SLogs or {}
local S = SLogs
local U = S.UI
local C = U.C
S.Scene = S.Scene or {}
local Z = S.Scene

local E_PAS, T_PAS, P_PAS = 16, 7, 8
local floor, max, min, band = math.floor, math.max, math.min, bit.band
local PALETTE = {
    Color(255, 93, 108), Color(90, 165, 255), Color(255, 196, 70), Color(110, 225, 140), Color(196, 130, 255),
    Color(255, 140, 200), Color(90, 220, 220), Color(255, 150, 80), Color(200, 220, 120), Color(230, 230, 240),
}
Z.PALETTE = PALETTE

-- ==========================================================================
-- Réception (morceaux compressés)
-- ==========================================================================
local tMorceaux = {}
net.Receive("SLogs.CombatData", function()
    local id = net.ReadUInt(32)
    local i, n = net.ReadUInt(8), net.ReadUInt(8)
    local s = net.ReadData(net.ReadUInt(32))
    local t = tMorceaux[id]
    if not t then t = { n = n, parts = {}, recu = 0 } tMorceaux[id] = t end
    if not t.parts[i] then t.parts[i] = s t.recu = t.recu + 1 end
    if t.recu < t.n then return end
    tMorceaux[id] = nil
    local sJson = util.Decompress(table.concat(t.parts))
    local d = sJson and util.JSONToTable(sJson)
    if Z.Recu then Z.Recu(id, d) end
end)

-- ==========================================================================
-- Préparation des données
-- ==========================================================================
local function Preparer(d)
    local sc = { j = d.j or {}, a = d.a or {}, w = d.w or {}, map = d.map, t0 = d.t0 or os.time(), duree = d.duree or 0,
        avant = d.avant or 0 }
    sc.p, sc.e, sc.s = {}, {}, {}
    local tMin, tMax = 0, 0
    for i = 1, #sc.j do
        local flat = (d.p or {})[i] or {}
        local L = {}
        for k = 1, #flat - P_PAS + 1, P_PAS do
            L[#L + 1] = { t = flat[k] / 10, x = flat[k + 1], y = flat[k + 2], z = flat[k + 3], yaw = flat[k + 4],
                pit = flat[k + 5], f = flat[k + 6], a = flat[k + 7] }
        end
        table.sort(L, function(a, b) return a.t < b.t end)
        sc.p[i] = L
        if L[1] then tMin = min(tMin, L[1].t) end
        if L[#L] then tMax = max(tMax, L[#L].t) end
        local j = sc.j[i]
        j.couleur = PALETTE[(i - 1) % #PALETTE + 1]
        j.iMort = (tonumber(j.mort) or -1) >= 0 and j.mort / 10 or nil
        j.iDeco = (tonumber(j.deco) or -1) >= 0 and j.deco / 10 or nil
        j.donne, j.recu, j.coups, j.tete, j.tues, j.armes, j.tirs, j.touche = 0, 0, 0, 0, 0, {}, 0, 0
    end
    local E = d.e or {}
    for k = 1, #E - E_PAS + 1, E_PAS do
        sc.e[#sc.e + 1] = {
            t = E[k] / 10, a = E[k + 1], v = E[k + 2], dmg = E[k + 3], zone = E[k + 4], arme = E[k + 5], hp = E[k + 6],
            ar = E[k + 7], src = Vector(E[k + 8], E[k + 9], E[k + 10]), hit = Vector(E[k + 11], E[k + 12], E[k + 13]),
            tue = E[k + 14] == 1, dist = E[k + 15],
        }
    end
    table.sort(sc.e, function(a, b) return a.t < b.t end)
    for _, e in ipairs(sc.e) do
        tMax = max(tMax, e.t)
        local ja, jv = sc.j[e.a], sc.j[e.v]
        if jv then
            jv.recu = jv.recu + e.dmg
            jv.touche = jv.touche + 1
            -- mort notée par le dégât même si la fiche du joueur ne l'a pas
            if e.tue and not jv.iMort then jv.iMort = e.t end
        end
        if ja and e.a ~= e.v then
            ja.donne = ja.donne + e.dmg
            ja.coups = ja.coups + 1
            if e.zone == 1 then ja.tete = ja.tete + 1 end
            if e.tue then ja.tues = ja.tues + 1 end
            ja.armes[e.arme] = (ja.armes[e.arme] or 0) + e.dmg
        end
    end
    local T = d.s or {}
    for k = 1, #T - T_PAS + 1, T_PAS do
        local s = { t = T[k] / 10, a = T[k + 1], src = Vector(T[k + 2], T[k + 3], T[k + 4]), ang = Angle(T[k + 5], T[k + 6], 0) }
        sc.s[#sc.s + 1] = s
        tMin = min(tMin, s.t)
        tMax = max(tMax, s.t)
        if sc.j[s.a] then sc.j[s.a].tirs = sc.j[s.a].tirs + 1 end
    end
    table.sort(sc.s, function(a, b) return a.t < b.t end)
    for _, j in ipairs(sc.j) do
        local iBest, fBest = nil, -1
        for ai, dd in pairs(j.armes) do if dd > fBest then iBest, fBest = ai, dd end end
        j.sArme = iBest and sc.a[iBest] and sc.a[iBest].n or nil
    end
    sc.tMin, sc.tMax = tMin, max(tMax + 0.5, tMin + 1)
    -- le combat est enregistré jusqu'à CombatFin secondes après le dernier coup : la frise s'arrête
    -- 4 s après le dernier tir, dégât, mort ou départ
    local tFin
    for _, e in ipairs(sc.e) do tFin = max(tFin or e.t, e.t) end
    for _, s in ipairs(sc.s) do tFin = max(tFin or s.t, s.t) end
    for _, j in ipairs(sc.j) do
        if j.iMort then tFin = max(tFin or j.iMort, j.iMort) end
        if j.iDeco then tFin = max(tFin or j.iDeco, j.iDeco) end
    end
    if tFin then sc.tMax = math.Clamp(tFin + 4, sc.tMin + 1, sc.tMax) end
    return sc
end

-- état interpolé d'un joueur à l'instant t
local function Etat(L, t)
    local n = #L
    if n == 0 then return nil end
    local a, b, f
    if t <= L[1].t then a, b, f = L[1], L[1], 0
    elseif t >= L[n].t then a, b, f = L[n], L[n], 0
    else
        local lo, hi = 1, n
        while hi - lo > 1 do
            local mid = floor((lo + hi) / 2)
            if L[mid].t <= t then lo = mid else hi = mid end
        end
        a, b = L[lo], L[hi]
        local dt = b.t - a.t
        if dt > 0.3 then
            -- rien n'est noté quand le joueur ne bouge pas : il a démarré juste avant b
            local tDep = b.t - 0.25
            f = t <= tDep and 0 or (t - tDep) / 0.25
        else
            f = dt > 0 and (t - a.t) / dt or 0
        end
    end
    local o = {
        pos = Vector(Lerp(f, a.x, b.x), Lerp(f, a.y, b.y), Lerp(f, a.z, b.z)),
        yaw = a.yaw + math.AngleDifference(b.yaw, a.yaw) * f,
        pit = Lerp(f, a.pit, b.pit),
    }
    local cur = f < 0.5 and a or b
    o.f, o.arme = cur.f, cur.a
    local dt = b.t - a.t
    local dist = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
    o.vitesse = (a ~= b and f > 0 and f < 1) and dist / min(dt, 0.25) or 0
    if o.vitesse > 0 then
        local v = Vector(b.x - a.x, b.y - a.y, 0)
        v:Normalize()
        local fa = Angle(0, o.yaw, 0)
        o.mx, o.my = v:Dot(fa:Forward()), v:Dot(fa:Right())
    end
    return o
end

-- ==========================================================================
-- Modèles côté client
-- ==========================================================================
Z.ents = Z.ents or {}
local function Modele(sMdl)
    if not isstring(sMdl) or sMdl == "" then sMdl = "models/player/kleiner.mdl" end
    local e = ClientsideModel(sMdl, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    Z.ents[#Z.ents + 1] = e
    return e
end

local function Nettoyer()
    for _, e in ipairs(Z.ents) do if IsValid(e) then e:Remove() end end
    Z.ents = {}
    hook.Remove("PostDrawOpaqueRenderables", "SLogs.Scene")
    hook.Remove("PostDrawTranslucentRenderables", "SLogs.Scene")
    timer.Remove("SLogs.SceneDelai")
    if IsValid(Z.vue) then Z.vue:Remove() end
    Z.vue = nil
    Z.sc = nil
    Z.iAttendu = nil
end

-- Ferme tout (scène, vue 3D, page Lua)
function Z.Fermer()
    Nettoyer()
    if IsValid(Z.page) then Z.page:Remove() end
    Z.page = nil
end

local tSuffixe = {
    pistol = "PISTOL", smg = "SMG1", ar2 = "AR2", shotgun = "SHOTGUN", rpg = "RPG", physgun = "PHYSGUN",
    crossbow = "CROSSBOW", melee = "MELEE", slam = "SLAM", normal = false, fist = "FIST", melee2 = "MELEE2",
    passive = "PASSIVE", knife = "KNIFE", duel = "DUEL", camera = "CAMERA", magic = "MAGIC", revolver = "REVOLVER",
    grenade = "GRENADE",
}
local function Sequence(ent, sHt, sMode)
    ent.tSeq = ent.tSeq or {}
    local k = (sHt or "normal") .. sMode
    if ent.tSeq[k] then return ent.tSeq[k] end
    local suf = tSuffixe[sHt or "normal"]
    if suf == nil then suf = "AR2" end
    local act = _G["ACT_HL2MP_" .. sMode .. (suf and ("_" .. suf) or "")]
    local seq = act and ent:SelectWeightedSequence(act) or -1
    if not seq or seq < 0 then
        local act2 = _G["ACT_HL2MP_" .. sMode]
        seq = act2 and ent:SelectWeightedSequence(act2) or -1
    end
    if not seq or seq < 0 then seq = ent:LookupSequence("idle_all_01") end
    if not seq or seq < 0 then seq = 0 end
    ent.tSeq[k] = seq
    return seq
end

local function Poser(J, st, t, sc)
    local ent = J.ent
    if not IsValid(ent) then return end
    -- mort d'après la piste (un joueur qui réapparaît pendant le combat redevient vivant à son spawn)
    local iMort = J.info.iMort
    local bMort = band(st.f, 2) ~= 0 or (iMort ~= nil and t >= iMort and t < iMort + 0.3)
    local bAcc, bVeh = band(st.f, 1) ~= 0, band(st.f, 4) ~= 0
    J.bMort = bMort
    if bMort then
        ent:SetPos(st.pos + Vector(0, 0, 6))
        ent:SetAngles(Angle(0, st.yaw, 90))
    else
        ent:SetPos(st.pos)
        ent:SetAngles(Angle(0, st.yaw, 0))
    end
    local tA = sc.a[st.arme]
    local sHt = tA and tA.h or "normal"
    local sMode
    if bVeh then sMode = "SIT"
    elseif bAcc then sMode = st.vitesse > 10 and "WALK_CROUCH" or "IDLE_CROUCH"
    elseif st.vitesse > 160 then sMode = "RUN"
    elseif st.vitesse > 10 then sMode = "WALK"
    else sMode = "IDLE" end
    local seq = Sequence(ent, sHt, sMode)
    if ent.iSeq ~= seq then ent:ResetSequence(seq) ent.iSeq = seq end
    ent:SetCycle((t * (st.vitesse > 10 and 1.1 or 0.25)) % 1)
    ent:SetPoseParameter("move_x", st.mx or 0)
    ent:SetPoseParameter("move_y", st.my or 0)
    ent:SetPoseParameter("aim_pitch", st.pit)
    ent:SetPoseParameter("head_pitch", st.pit)
    ent:SetPoseParameter("aim_yaw", 0)
    ent:InvalidateBoneCache()
    -- arme en main
    if J.iArme ~= st.arme then
        J.iArme = st.arme
        if IsValid(J.wep) then J.wep:SetNoDraw(true) end
        J.wep = nil
        if tA and tA.m and not bMort then
            J.tWep = J.tWep or {}
            local w = J.tWep[st.arme]
            if not IsValid(w) then
                w = Modele(tA.m)
                if IsValid(w) then
                    w:SetParent(ent)
                    w:AddEffects(EF_BONEMERGE)
                    J.tWep[st.arme] = w
                end
            end
            J.wep = w
        end
    end
end

-- ==========================================================================
-- Les vrais joueurs sont cachés pendant le rendu de la scène
-- ==========================================================================
local tCaches = {}
local tCorps, fCorps = {}, 0
local function Cacher(e)
    if IsValid(e) and not e:GetNoDraw() then
        e:SetNoDraw(true)
        tCaches[#tCaches + 1] = e
    end
end
local function CacherVrais()
    for _, p in ipairs(player.GetAll()) do
        Cacher(p)
        Cacher(p:GetActiveWeapon())
        Cacher(p:GetRagdollEntity())
    end
    -- corps du MedicMod (prop_ragdoll serveur), relus toutes les 2 s
    if RealTime() > fCorps then
        fCorps = RealTime() + 2
        tCorps = {}
        for _, e in ipairs(ents.FindByClass("prop_ragdoll")) do
            if e:GetNWBool("SMedicMod:Ragdoll", false) then tCorps[#tCorps + 1] = e end
        end
    end
    for _, e in ipairs(tCorps) do Cacher(e) end
end
local function MontrerVrais()
    for i = 1, #tCaches do
        local e = tCaches[i]
        if IsValid(e) then e:SetNoDraw(false) end
        tCaches[i] = nil
    end
end

-- ==========================================================================
-- Dessin dans la vue 3D
-- ==========================================================================
local mLueur = Material("sprites/light_glow02_add")
local mTrait = Material("trails/laser")

local function Billboard()
    local a = Angle(Z.cam.ang.p, Z.cam.ang.y, 0)
    a:RotateAroundAxis(a:Up(), -90)
    a:RotateAroundAxis(a:Forward(), 90)
    return a
end

-- unités du monde par pixel à cette distance (vue de hauteur Z.hVue)
local function Echelle(pos)
    local d = Z.cam.pos:Distance(pos)
    local fTan = math.tan(math.rad(Z.cam.fov / 2)) * 0.75
    return max(0.01, d * 2 * fTan / max(Z.hVue or 600, 100))
end

local function Texte3D(pos, tLignes)
    local sc = Echelle(pos)
    cam.Start3D2D(pos, Billboard(), sc)
    local y = 0
    for i = #tLignes, 1, -1 do
        local l = tLignes[i]
        local f = l[2]
        local _, h = U.Taille(l[1], f)
        y = y - h
        draw.SimpleTextOutlined(l[1], f, 0, y, l[3], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 200))
        y = y - 2
    end
    cam.End3D2D()
end

local function DessinerModeles()
    local sc = Z.sc
    if not sc then return end
    for _, W in ipairs(Z.temoins or {}) do
        if IsValid(W.ent) and Z.bTemoins then
            render.SetBlend(0.35)
            render.SetColorModulation(0.7, 0.7, 0.75)
            W.ent:DrawModel()
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
        end
    end
    for _, J in ipairs(Z.joueurs or {}) do
        if J.bVisible and IsValid(J.ent) then
            if Z.bRayons then cam.IgnoreZ(true) end
            if J.bMort then render.SetColorModulation(1, 0.3, 0.3) end
            J.ent:SetupBones()
            J.ent:DrawModel()
            if IsValid(J.wep) and not J.bMort then J.wep:DrawModel() end
            render.SetColorModulation(1, 1, 1)
            if Z.bRayons then cam.IgnoreZ(false) end
        end
    end
end

local function Cercle(pos, r, c)
    local prev
    for i = 0, 24 do
        local a = i / 24 * math.pi * 2
        local p = pos + Vector(math.cos(a) * r, math.sin(a) * r, 2)
        if prev then render.DrawLine(prev, p, c, false) end
        prev = p
    end
end

local function Impact(s)
    if s.hit then return s.hit end
    local dir = s.ang:Forward()
    local tr = util.TraceLine({ start = s.src, endpos = s.src + dir * 6000, mask = MASK_SOLID_BRUSHONLY })
    s.hit = tr.HitPos
    return s.hit
end

local function DessinerEffets()
    local sc = Z.sc
    if not sc then return end
    local t = Z.t
    -- traces de déplacement (5 dernières secondes)
    if Z.bTraces then
        for i, J in ipairs(Z.joueurs) do
            local L = sc.p[i]
            local c = U.A(J.info.couleur, 150)
            local prev
            for _, e in ipairs(L) do
                if e.t > t then break end
                if e.t >= t - 5 then
                    local p = Vector(e.x, e.y, e.z + 3)
                    if prev then render.DrawLine(prev, p, c, false) end
                    prev = p
                end
            end
            if prev and J.st then render.DrawLine(prev, J.st.pos + Vector(0, 0, 3), c, false) end
        end
    end
    -- cercle sous chaque joueur + direction du regard
    for i, J in ipairs(Z.joueurs) do
        if J.bVisible and J.st then
            local c = J.bMort and C.Rouge or J.info.couleur
            Cercle(J.st.pos, (Z.iSuivi == i) and 26 or 18, (Z.iSuivi == i) and C.Blanc or c)
            if not J.bMort then
                local oeil = J.st.pos + Vector(0, 0, band(J.st.f, 1) ~= 0 and 28 or 64)
                render.DrawLine(oeil, oeil + Angle(J.st.pit, J.st.yaw, 0):Forward() * 60, c, false)
            end
        end
    end
    -- tirs (0,5 s)
    render.SetMaterial(mTrait)
    for _, s in ipairs(sc.s) do
        if s.t > t then break end
        local age = t - s.t
        if age <= 0.5 then
            local J = Z.joueurs[s.a]
            local c = J and J.info.couleur or C.Blanc
            render.DrawBeam(s.src, Impact(s), 2.5, 0, 1, U.A(c, 255 * (1 - age / 0.5)))
        end
    end
    -- dégâts (1,2 s) ; le tir mortel reste tracé en rouge jusqu'à la fin
    for _, e in ipairs(sc.e) do
        if e.t > t then break end
        local age = t - e.t
        local bTrait = e.a > 0 and e.src.x ~= 0
        if age <= 1.2 then
            local a = 1 - age / 1.2
            if bTrait then
                render.SetMaterial(mTrait)
                render.DrawBeam(e.src, e.hit, 4, 0, 1, Color(255, 60, 60, 255 * a))
            end
            render.SetMaterial(mLueur)
            render.DrawSprite(e.hit, 24 * a + 6, 24 * a + 6, Color(255, 40, 40, 255 * a))
        end
        if e.tue and bTrait then
            render.SetMaterial(mTrait)
            render.DrawBeam(e.src, e.hit, 3, 0, 1, Color(255, 40, 40, 210))
        end
    end
    -- étiquettes
    cam.IgnoreZ(true)
    for _, J in ipairs(Z.joueurs) do
        if J.bVisible and J.st then
            local hp = J.hp
            local tL = {
                { J.info.n, U.F("Bold", 0.62), J.bMort and C.Rouge or J.info.couleur },
                { (J.bMort and "MORT · " or "") .. (J.info.job or "") .. ((hp and not J.bMort) and (" · " .. hp .. " PV") or ""),
                    U.F("Medium", 0.52), J.bMort and C.Rouge or C.Txt2 },
            }
            Texte3D(J.st.pos + Vector(0, 0, J.bMort and 30 or 80), tL)
        end
    end
    for _, e in ipairs(sc.e) do
        if e.t > t then break end
        local age = t - e.t
        if age <= 1.4 then
            local J = Z.joueurs[e.v]
            if J and J.st then
                local z = S.Zones[e.zone]
                local s = "-" .. e.dmg .. (z and (" " .. z) or "") .. (e.tue and "  MORTEL" or "")
                local a = 255 * (1 - age / 1.4)
                Texte3D(J.st.pos + Vector(0, 0, 96 + age * 30), { { s, U.F("Bold", 0.72), Color(255, 80, 80, a) } })
            end
        end
    end
    if Z.bTemoins then
        for _, W in ipairs(Z.temoins or {}) do
            Texte3D(W.pos + Vector(0, 0, 80), { { W.info.n .. " (témoin)", U.F("SemiBold", 0.52), C.Gris } })
        end
    end
    cam.IgnoreZ(false)
end

-- ==========================================================================
-- Mise à jour de la scène à l'instant Z.t
-- ==========================================================================
local function MajScene()
    local sc = Z.sc
    if not sc then return end
    local t = Z.t
    local vSomme, nVis = Vector(0, 0, 0), 0
    for i, J in ipairs(Z.joueurs) do
        local st = Etat(sc.p[i], t)
        J.st = st
        J.bVisible = st ~= nil and not (J.info.iDeco and t >= J.info.iDeco)
        if J.bVisible then
            Poser(J, st, t, sc)
            vSomme = vSomme + st.pos
            nVis = nVis + 1
        end
        J.hp = nil
    end
    -- vie : la dernière valeur connue après un dégât
    for _, e in ipairs(sc.e) do
        if e.t > t then break end
        local J = Z.joueurs[e.v]
        if J then J.hp = e.hp end
    end
    if nVis > 0 then
        local vCentre = vSomme / nVis
        Z.centre = Z.centre and LerpVector(math.Clamp(FrameTime() * 4, 0, 1), Z.centre, vCentre) or vCentre
    end
end

local function Camera()
    local cam = Z.cam
    if cam.mode == "vue" and Z.iSuivi and Z.joueurs[Z.iSuivi] and Z.joueurs[Z.iSuivi].st then
        local st = Z.joueurs[Z.iSuivi].st
        cam.pos = st.pos + Vector(0, 0, band(st.f, 1) ~= 0 and 28 or 64)
        cam.ang = Angle(st.pit, st.yaw, 0)
        return
    end
    local vCible
    if cam.mode == "suivre" and Z.iSuivi and Z.joueurs[Z.iSuivi] and Z.joueurs[Z.iSuivi].st then
        vCible = Z.joueurs[Z.iSuivi].st.pos + Vector(0, 0, 40)
    else
        vCible = (Z.centre or Vector(0, 0, 0)) + Vector(0, 0, 40)
    end
    vCible = vCible + cam.decal
    cam.ang = Angle(cam.pitch, cam.yaw, 0)
    local pos = vCible - cam.ang:Forward() * cam.dist
    if cam.bMurs then
        local tr = util.TraceLine({ start = vCible, endpos = pos, mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit then pos = tr.HitPos + tr.HitNormal * 10 end
    end
    cam.pos = pos
    cam.vCible = vCible
end

-- Caméra de départ : de côté par rapport aux deux premiers adversaires, au moment du premier dégât
function Z.Recadrer()
    if not Z.sc then return end
    local tPos = {}
    for i, J in ipairs(Z.joueurs) do
        local st = Etat(Z.sc.p[i], math.max(Z.t, 0))
        if st then tPos[#tPos + 1] = st.pos end
    end
    local fEcart = 0
    for a = 1, #tPos do for b = a + 1, #tPos do fEcart = max(fEcart, tPos[a]:Distance(tPos[b])) end end
    Z.cam.mode, Z.iSuivi = "orbite", nil
    Z.cam.decal = Vector(0, 0, 0)
    Z.cam.pitch = 32
    Z.cam.dist = math.Clamp(fEcart * 1.1 + 260, 260, 2600)
    if tPos[1] and tPos[2] then Z.cam.yaw = (tPos[2] - tPos[1]):Angle().y + 90 end
    Z.centre = nil
end

-- ==========================================================================
-- Commandes (partagées par les deux interfaces)
-- ==========================================================================
function Z.Avancer(dt)
    if not Z.sc or not Z.bLecture then return end
    Z.t = Z.t + dt * Z.vitesse
    if Z.t >= Z.sc.tMax then Z.t = Z.sc.tMax Z.bLecture = false end
end

function Z.Lire(b)
    if not Z.sc then return end
    if b == nil then b = not Z.bLecture end
    if b and Z.t >= Z.sc.tMax then Z.t = Z.sc.tMin end
    Z.bLecture = b
end

function Z.Aller(t)
    if not Z.sc then return end
    Z.t = math.Clamp(tonumber(t) or 0, Z.sc.tMin, Z.sc.tMax)
end

-- Clic sur un joueur : le suivre ; second clic : se mettre à sa place ; i = 0 : caméra libre
function Z.Suivre(i)
    if not Z.sc then return end
    i = tonumber(i) or 0
    if i <= 0 or not Z.joueurs[i] then
        Z.cam.mode, Z.iSuivi = "orbite", nil
        Z.cam.decal = Vector(0, 0, 0)
        return
    end
    if Z.iSuivi == i and Z.cam.mode == "suivre" then
        Z.cam.mode = "vue"
    else
        Z.iSuivi = i
        Z.cam.mode = "suivre"
        Z.cam.decal = Vector(0, 0, 0)
    end
end

function Z.ModeTexte()
    if Z.cam.mode == "vue" and Z.iSuivi and Z.joueurs[Z.iSuivi] then return "Vue de " .. Z.joueurs[Z.iSuivi].info.n end
    if Z.cam.mode == "suivre" and Z.iSuivi and Z.joueurs[Z.iSuivi] then return "Suit " .. Z.joueurs[Z.iSuivi].info.n end
    return "Caméra libre"
end

-- ==========================================================================
-- Chargement d'une scène
-- ==========================================================================
function Z.EnAttente() return Z.iAttendu ~= nil and Z.sc == nil end

-- Demande la scène iRef ; fnPret(sc) quand elle est prête, fnErreur(message) sinon
function Z.Demander(iRef, fnPret, fnErreur)
    Nettoyer()
    Z.iAttendu = iRef
    Z.fnPret, Z.fnErreur = fnPret, fnErreur
    timer.Create("SLogs.SceneDelai", 10, 1, function()
        if Z.EnAttente() then Z.Erreur("La scène n'est pas arrivée (base occupée ou scène effacée).") end
    end)
    net.Start("SLogs.Combat")
    net.WriteUInt(iRef, 32)
    net.SendToServer()
end

function Z.Erreur(s)
    Z.iAttendu = nil
    timer.Remove("SLogs.SceneDelai")
    if Z.fnErreur then Z.fnErreur(s) end
end

function Z.Recu(id, d)
    if id ~= Z.iAttendu then return end
    timer.Remove("SLogs.SceneDelai")
    if not istable(d) then Z.Erreur("Scène illisible.") return end
    local ok, sc = pcall(Preparer, d)
    if not ok then Z.Erreur("Scène illisible : " .. tostring(sc)) return end
    Z.Charger(sc)
    if Z.fnPret then Z.fnPret(sc, id) end
end

function Z.Charger(sc)
    Z.sc = sc
    Z.t = sc.tMin
    Z.bLecture = true
    Z.vitesse = 1
    Z.bRayons, Z.bTemoins, Z.bTraces = true, true, true
    Z.iSuivi = nil
    Z.centre = nil
    Z.cam = { mode = "orbite", yaw = 45, pitch = 32, dist = 500, decal = Vector(0, 0, 0), fov = 75, bMurs = true,
        pos = Vector(0, 0, 0), ang = Angle(0, 0, 0) }

    Z.joueurs = {}
    for i, j in ipairs(sc.j) do
        local ent = Modele(j.mdl)
        if IsValid(ent) then
            ent:SetSkin(tonumber(j.sk) or 0)
            local pc = j.pc or { 255, 255, 255 }
            local v = Vector((pc[1] or 255) / 255, (pc[2] or 255) / 255, (pc[3] or 255) / 255)
            ent.GetPlayerColor = function() return v end
        end
        Z.joueurs[i] = { ent = ent, info = j }
    end
    Z.temoins = {}
    for _, w in ipairs(sc.w) do
        local ent = Modele(w.mdl)
        local pos = Vector(w.x or 0, w.y or 0, w.z or 0)
        if IsValid(ent) then
            ent:SetPos(pos)
            ent:SetAngles(Angle(0, w.yaw or 0, 0))
            ent:ResetSequence(Sequence(ent, "normal", "IDLE"))
        end
        Z.temoins[#Z.temoins + 1] = { ent = ent, pos = pos, info = w }
    end
    hook.Add("PostDrawOpaqueRenderables", "SLogs.Scene", function(bDepth, bSky)
        if Z.bRendu and not bDepth and not bSky then DessinerModeles() end
    end)
    hook.Add("PostDrawTranslucentRenderables", "SLogs.Scene", function(bDepth, bSky)
        if Z.bRendu and not bDepth and not bSky then DessinerEffets() end
    end)
    MajScene()
    Z.Recadrer()
end

-- Résumé de la scène pour le panneau HTML (le JS dessine cartes, frise et déroulé)
function Z.Resume(sc)
    local r = { t0 = sc.t0, duree = sc.duree, map = sc.map, mapIci = game.GetMap(), tMin = sc.tMin, tMax = sc.tMax,
        avant = sc.avant, j = {}, e = {}, s = {}, w = {} }
    for i, j in ipairs(sc.j) do
        local c = j.couleur
        r.j[i] = { n = j.n or "?", job = j.job or "", s = j.s or "0", jc = j.jc or { 200, 200, 200 }, c = { c.r, c.g, c.b },
            mort = j.iMort or -1, deco = j.iDeco or -1, donne = j.donne, recu = j.recu, coups = j.coups, tete = j.tete,
            tues = j.tues, tirs = j.tirs, touche = j.touche, arme = j.sArme or "" }
    end
    for i, e in ipairs(sc.e) do
        local tA = sc.a[e.arme]
        r.e[i] = { e.t, e.a, e.v, e.dmg, S.Zones[e.zone] or "", tA and tA.n or "?", e.hp, e.ar,
            math.Round(e.dist * 0.01905), e.tue and 1 or 0 }
    end
    for i, s in ipairs(sc.s) do r.s[i] = { s.t, s.a } end
    for i, w in ipairs(sc.w) do r.w[i] = { n = w.n or "?", job = w.job or "", s = w.s or "0" } end
    return r
end

-- ==========================================================================
-- La vue 3D (un panel ; l'appelant le place)
-- ==========================================================================
function Z.CreerVue(parent, fnClic)
    if IsValid(Z.vue) then Z.vue:Remove() end
    local vue = vgui.Create("DPanel", parent)
    Z.vue = vue
    vue.Paint = function(s, w, h)
        if not Z.sc then return end
        Z.hVue = h
        MajScene()
        Camera()
        local x, y = s:LocalToScreen(0, 0)
        Z.bRendu = true
        CacherVrais()
        local ok, err = pcall(render.RenderView, {
            origin = Z.cam.pos, angles = Z.cam.ang, x = x, y = y, w = w, h = h, fov = Z.cam.fov,
            drawviewmodel = false, drawhud = false, dopostprocess = false, drawmonitors = false, bloomtone = false, znear = 3,
        })
        MontrerVrais()
        Z.bRendu = false
        if not ok then U.Texte("Vue 3D impossible : " .. tostring(err), U.F("SemiBold", 0.6), w / 2, h / 2, C.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        -- en haut : mode de la caméra et moment du replay
        local sMode = Z.ModeTexte()
        local f = U.F("Bold", 0.56)
        local xb = U.R(0.4)
        U.Boite(U.R(0.3), xb, U.R(0.4), U.Taille(sMode, f) + U.R(1), U.R(1.15), Color(0, 0, 0, 160))
        U.Texte(sMode, f, xb + U.R(0.5), U.R(0.975), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local sMoment, cMoment
        if Z.t < 0 then
            sMoment, cMoment = string.format("Avant le combat  ·  %.1f s avant le 1er dégât", -Z.t), C.Or
        else
            sMoment, cMoment = string.format("Combat  ·  %.1f s", Z.t), C.Rouge
        end
        local xm = xb + U.Taille(sMode, f) + U.R(1.4)
        U.Boite(U.R(0.3), xm, U.R(0.4), U.Taille(sMoment, f) + U.R(1), U.R(1.15), Color(0, 0, 0, 160))
        U.Texte(sMoment, f, xm + U.R(0.5), U.R(0.975), cMoment, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        -- en bas : comment c'est filmé + souris
        local fa = U.F("Medium", 0.5)
        U.Texte("Rejoué d'après les positions enregistrées (4 par seconde). Les joueurs présents maintenant sont cachés.",
            fa, U.R(0.6), h - U.R(1.5), U.A(C.Txt, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        U.Texte("Clic gauche : tourner · clic droit : décaler · molette : zoom", fa, U.R(0.6), h - U.R(0.5), U.A(C.Txt, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        surface.SetDrawColor(C.Trait2)
        surface.DrawOutlinedRect(0, 0, w, h)
    end
    vue.OnMousePressed = function(s, k)
        if not Z.sc then return end
        if Z.cam.mode == "vue" then Z.cam.mode = Z.iSuivi and "suivre" or "orbite" end
        s.iBouton = k
        s.mx, s.my = gui.MousePos()
        s:MouseCapture(true)
    end
    vue.OnMouseReleased = function(s)
        s.iBouton = nil
        s:MouseCapture(false)
        if fnClic then fnClic() end
    end
    vue.OnMouseWheeled = function(s, d)
        if not Z.sc then return end
        Z.cam.dist = math.Clamp(Z.cam.dist * (d > 0 and 0.88 or 1.14), 60, 5000)
    end
    vue.Think = function(s)
        if not s.iBouton then return end
        if not input.IsMouseDown(s.iBouton) then
            s.iBouton = nil
            s:MouseCapture(false)
            if fnClic then fnClic() end
            return
        end
        local mx, my = gui.MousePos()
        local dx, dy = mx - s.mx, my - s.my
        s.mx, s.my = mx, my
        if s.iBouton == MOUSE_LEFT then
            Z.cam.yaw = Z.cam.yaw - dx * 0.35
            Z.cam.pitch = math.Clamp(Z.cam.pitch + dy * 0.35, -80, 89)
        elseif s.iBouton == MOUSE_RIGHT then
            local a = Angle(0, Z.cam.yaw, 0)
            local k = Z.cam.dist / 600
            Z.cam.decal = Z.cam.decal - a:Right() * dx * k + Vector(0, 0, dy * k)
        end
    end
    return vue
end

-- ==========================================================================
-- La page du panneau Lua (clients 32 bits)
-- ==========================================================================
local function Libelle(parent, fnPaint, h)
    local p = parent:Add("Panel")
    p:Dock(TOP)
    p:SetTall(h)
    p.Paint = fnPaint
    return p
end

function Z.Ouvrir(zone, iRef, l, fnRetour)
    Z.Fermer()
    local W, H = zone:GetWide(), zone:GetTall()
    local page = zone:Add("Panel")
    page:SetSize(W, H)
    Z.page = page
    Z.fnRetour = fnRetour
    page.OnRemove = function() Nettoyer() end
    page.Paint = function(s, w, h)
        if not Z.sc then
            U.Texte(Z.sErreur or "Chargement de la scène…", U.F("SemiBold", 0.72), w / 2, h / 2, Z.sErreur and C.Rouge or C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    page.Think = function() Z.Avancer(FrameTime()) end
    Z.sErreur = nil
    local bRetour = U.Bouton(page, "‹ Retour aux logs", function() Z.Retour() end, "contour")
    bRetour:SetPos(U.R(0.8), U.R(0.7))
    bRetour:SetSize(U.R(6.4), U.R(1.6))
    Z.Demander(iRef, function(sc)
        if IsValid(page) then Z.PageLua(page, sc) end
    end, function(s)
        Z.sErreur = s
    end)
end

function Z.Retour()
    Z.Fermer()
    if Z.fnRetour then Z.fnRetour() end
end

function Z.PageLua(page, sc)
    local W, H = page:GetWide(), page:GetTall()
    local pad = U.R(0.8)
    local wDroite = U.R(17)
    local yHaut = U.R(3)
    local hBas = U.R(3.6)

    -- titre
    local nTouches, nTirs = #sc.e, #sc.s
    local sTitre = "Combat du " .. os.date("%d/%m à %H:%M:%S", sc.t0) .. "  ·  " .. sc.duree .. " s  ·  " .. #sc.j .. " joueurs  ·  "
        .. nTirs .. " tirs  ·  " .. nTouches .. " dégâts"
    local titre = page:Add("Panel")
    titre:SetPos(U.R(7.6), U.R(0.7))
    titre:SetSize(W - U.R(7.6) - pad, U.R(1.6))
    titre.Paint = function(s, w, h)
        U.Texte(sTitre, U.F("Bold", 0.68), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if sc.map and sc.map ~= game.GetMap() then
            U.Texte("enregistré sur " .. sc.map, U.F("SemiBold", 0.56), w, h / 2, C.Rouge, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- vue 3D
    local wVue, hVue = W - wDroite - pad * 3, H - yHaut - hBas - pad
    local vue = Z.CreerVue(page)
    vue:SetPos(pad, yHaut)
    vue:SetSize(wVue, hVue)

    -- barre du bas : commandes + frise
    local bas = page:Add("Panel")
    bas:SetPos(pad, yHaut + hVue + U.R(0.4))
    bas:SetSize(wVue, hBas - U.R(0.4))
    local bLire = U.Bouton(bas, "", function() Z.Lire() end, "plein")
    bLire:SetPos(0, 0)
    bLire:SetSize(U.R(3.4), U.R(1.45))
    bLire.Paint = function(s, w, h)
        U.Boite(U.R(0.35), 0, 0, w, h, s:IsHovered() and C.Acc2 or C.Acc1)
        U.Texte(Z.bLecture and "❚❚ Pause" or "▶ Lire", U.F("Bold", 0.58), w / 2, h / 2, C.Fond0, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local x = U.R(3.7)
    for _, v in ipairs({ 0.25, 0.5, 1, 2, 4 }) do
        local b = U.Bouton(bas, tostring(v) .. "×", function() Z.vitesse = v end, "contour")
        b:SetPos(x, 0)
        b:SetSize(U.R(2.1), U.R(1.45))
        b.Think = function(s) s.bActif = Z.vitesse == v end
        x = x + U.R(2.25)
    end
    local function Bascule(sNom, fnGet, fnSet)
        local b = U.Bouton(bas, sNom, function() fnSet(not fnGet()) end, "contour")
        b:SetSize(b:Largeur(), U.R(1.45))
        b.Think = function(s) s.bActif = fnGet() end
        return b
    end
    local tBasc = {
        Bascule("À travers les murs", function() return Z.bRayons end, function(v) Z.bRayons = v end),
        Bascule("Témoins", function() return Z.bTemoins end, function(v) Z.bTemoins = v end),
        Bascule("Traces", function() return Z.bTraces end, function(v) Z.bTraces = v end),
        U.Bouton(bas, "Recadrer", function() Z.Recadrer() end, "contour"),
    }
    tBasc[4]:SetSize(tBasc[4]:Largeur(), U.R(1.45))
    local xd = wVue
    for i = #tBasc, 1, -1 do
        xd = xd - tBasc[i]:GetWide()
        tBasc[i]:SetPos(xd, 0)
        xd = xd - U.R(0.3)
    end

    local frise = bas:Add("DPanel")
    frise:SetPos(0, U.R(1.75))
    frise:SetSize(wVue, bas:GetTall() - U.R(1.75))
    local function TempsDe(px, w) return sc.tMin + math.Clamp(px / w, 0, 1) * (sc.tMax - sc.tMin) end
    local function XDe(t, w) return (t - sc.tMin) / (sc.tMax - sc.tMin) * w end
    frise.Paint = function(s, w, h)
        local yb, hb = h * 0.42, U.R(0.32)
        U.Boite(hb / 2, 0, yb, w, hb, C.Carte2)
        -- avant le premier dégât : en doré
        local x0 = XDe(0, w)
        if x0 > 0 then U.Boite(hb / 2, 0, yb, x0, hb, U.A(C.Or, 45)) end
        U.Boite(hb / 2, 0, yb, XDe(Z.t, w), hb, U.A(C.Acc1, 200))
        surface.SetDrawColor(C.Gris)
        surface.DrawRect(x0, yb - U.R(0.3), 1, hb + U.R(0.6))
        for _, sh in ipairs(sc.s) do
            local J = Z.joueurs[sh.a]
            surface.SetDrawColor(J and U.A(J.info.couleur, 120) or C.Gris2)
            surface.DrawRect(XDe(sh.t, w), yb - U.R(0.2), 1, U.R(0.2))
        end
        for _, e in ipairs(sc.e) do
            local xe = XDe(e.t, w)
            local J = Z.joueurs[e.a]
            surface.SetDrawColor(J and J.info.couleur or C.Rouge)
            surface.DrawRect(xe, yb + hb, 2, U.R(0.35))
            if e.tue then
                U.Texte("☠", U.F("Bold", 0.6), xe, yb + hb + U.R(0.35), C.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        end
        for _, J in ipairs(Z.joueurs) do
            if J.info.iDeco then
                U.Texte("déco", U.F("Bold", 0.48), XDe(J.info.iDeco, w), yb - U.R(0.3), C.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
            end
        end
        local xc = XDe(Z.t, w)
        U.Rond(xc, yb + hb / 2, U.R(0.32), C.Txt)
        local sT = string.format("%.1f s", Z.t) .. " / " .. string.format("%.1f s", sc.tMax)
        U.Texte(sT, U.F("SemiBold", 0.54), w, 0, C.Txt2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        if sc.tMin < 0 then U.Texte("avant le 1er dégât", U.F("Medium", 0.48), 0, 0, C.Or, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
    end
    frise.OnMousePressed = function(s)
        s.bTire = true
        s:MouseCapture(true)
    end
    frise.OnMouseReleased = function(s)
        s.bTire = false
        s:MouseCapture(false)
    end
    frise.Think = function(s)
        if s.bTire then
            if not input.IsMouseDown(MOUSE_LEFT) then s.bTire = false s:MouseCapture(false) return end
            local mx = s:CursorPos()
            Z.Aller(TempsDe(mx, s:GetWide()))
        end
    end

    -- colonne de droite : joueurs, témoins, déroulé
    local droite = page:Add("DScrollPanel")
    droite:SetPos(W - wDroite - pad, yHaut)
    droite:SetSize(wDroite, H - yHaut - pad)
    U.Defilement(droite)

    Libelle(droite, function(s, w, h) U.Texte("JOUEURS", U.F("Bold", 0.52), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end, U.R(1.1))
    for i, J in ipairs(Z.joueurs) do
        local j = J.info
        local carte = droite:Add("DButton")
        carte:SetText("")
        carte:Dock(TOP)
        carte:DockMargin(0, 0, U.R(0.3), U.R(0.35))
        carte:SetTall(U.R(4.6))
        local av = carte:Add("AvatarImage")
        av:SetPos(U.R(0.55), U.R(0.5))
        av:SetSize(U.R(1.7), U.R(1.7))
        av:SetSteamID(j.s, 64)
        av:SetMouseInputEnabled(false)
        local jc = j.jc and Color(j.jc[1] or 255, j.jc[2] or 255, j.jc[3] or 255) or C.Txt2
        carte.DoClick = function() U.Son() Z.Suivre(i) end
        carte.DoRightClick = function() U.MenuJoueur(j.s, j.n, S.Menu and S.Menu.TousLogs) end
        carte.Paint = function(s, w, h)
            local bSel = Z.iSuivi == i
            U.Cadre(U.R(0.4), 0, 0, w, h, s:IsHovered() and C.Survol or C.Carte, bSel and j.couleur or C.Trait)
            U.Boite(0, 0, U.R(0.4), U.R(0.16), h - U.R(0.8), j.couleur)
            local xt = U.R(2.6)
            U.Texte(U.Coupe(j.n or "?", U.F("Bold", 0.64), w - xt - U.R(4.5)), U.F("Bold", 0.64), xt, U.R(0.45), C.Txt)
            U.Texte(U.Coupe(j.job or "", U.F("SemiBold", 0.54), w - xt - U.R(0.5)), U.F("SemiBold", 0.54), xt, U.R(1.4), jc)
            local sEtat, cEtat = "en vie à la fin", C.Vert
            if j.iMort then
                if Z.t >= j.iMort then sEtat, cEtat = string.format("mort à %.1f s", j.iMort), C.Rouge
                else sEtat, cEtat = string.format("meurt à %.1f s", j.iMort), C.Or end
            end
            if j.iDeco then sEtat, cEtat = string.format("déconnecté à %.1f s", j.iDeco), C.Rouge end
            U.Texte(sEtat, U.F("SemiBold", 0.52), w - U.R(0.5), U.R(0.5), cEtat, TEXT_ALIGN_RIGHT)
            local l1 = j.donne .. " dégâts infligés · " .. j.recu .. " reçus (" .. j.touche .. " touche" .. (j.touche > 1 and "s" or "") .. ")"
            local l2 = j.coups .. " touches" .. (j.tete > 0 and (" (" .. j.tete .. " tête)") or "") .. " · " .. j.tirs .. " tirs"
                .. (j.sArme and (" · " .. j.sArme) or "")
            U.Texte(U.Coupe(l1, U.F("Medium", 0.52), w - U.R(1.2)), U.F("Medium", 0.52), U.R(0.6), U.R(2.55), C.Txt2)
            U.Texte(U.Coupe(l2, U.F("Medium", 0.52), w - U.R(1.2)), U.F("Medium", 0.52), U.R(0.6), U.R(3.35), C.Gris)
        end
    end
    if #Z.temoins > 0 then
        Libelle(droite, function(s, w, h) U.Texte("TÉMOINS (JOUEURS PROCHES)", U.F("Bold", 0.52), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end, U.R(1.3))
        for _, Wt in ipairs(Z.temoins) do
            local w0 = Wt.info
            local b = droite:Add("DButton")
            b:SetText("")
            b:Dock(TOP)
            b:DockMargin(0, 0, U.R(0.3), U.R(0.1))
            b:SetTall(U.R(1.25))
            b.DoRightClick = function() U.MenuJoueur(w0.s, w0.n, S.Menu and S.Menu.TousLogs) end
            b.DoClick = b.DoRightClick
            b.Paint = function(s, w, h)
                if s:IsHovered() then U.Boite(U.R(0.3), 0, 0, w, h, C.Survol) end
                U.Texte(U.Coupe((w0.n or "?") .. "  ·  " .. (w0.job or ""), U.F("Medium", 0.54), w - U.R(0.8)), U.F("Medium", 0.54), U.R(0.4), h / 2, C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end
    Libelle(droite, function(s, w, h) U.Texte("DÉROULÉ (CLIQUE POUR Y ALLER)", U.F("Bold", 0.52), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end, U.R(1.3))
    for _, e in ipairs(sc.e) do
        local ja, jv = sc.j[e.a], sc.j[e.v]
        local tA = sc.a[e.arme]
        local sArme = tA and tA.n or "?"
        local z = S.Zones[e.zone]
        local b = droite:Add("DButton")
        b:SetText("")
        b:Dock(TOP)
        b:DockMargin(0, 0, U.R(0.3), 1)
        b:SetTall(U.R(1.95))
        b.DoClick = function() U.Son() Z.Aller(e.t - 1.5) Z.Lire(true) end
        b.Paint = function(s, w, h)
            local bProche = math.abs(Z.t - e.t) < 0.6
            if e.tue then U.Boite(U.R(0.3), 0, 0, w, h, U.A(C.Rouge, bProche and 70 or 30))
            elseif bProche then U.Boite(U.R(0.3), 0, 0, w, h, C.Survol)
            elseif s:IsHovered() then U.Boite(U.R(0.3), 0, 0, w, h, C.Ligne) end
            U.Texte(string.format("%.1f s", e.t), U.F("Medium", 0.5), U.R(0.4), U.R(0.25), C.Gris)
            local x = U.R(2.6)
            local f = U.F("Bold", 0.54)
            if ja and e.a ~= e.v then
                U.Texte(U.Coupe(ja.n, f, U.R(5.5)), f, x, U.R(0.22), ja.couleur)
                x = x + min(U.Taille(ja.n, f), U.R(5.5)) + U.R(0.25)
                U.Texte("→", f, x, U.R(0.22), C.Gris)
                x = x + U.R(0.8)
            end
            if jv then U.Texte(U.Coupe(jv.n, f, w - x - U.R(2.6)), f, x, U.R(0.22), jv.couleur) end
            U.Texte("-" .. e.dmg, U.F("Bold", 0.56), w - U.R(0.4), U.R(0.2), C.Rouge, TEXT_ALIGN_RIGHT)
            local sBas = sArme .. (z and (" · " .. z) or "") .. (e.dist > 0 and (" · " .. math.Round(e.dist * 0.01905) .. " m") or "")
                .. (e.tue and "  ☠ TUÉ" or (" · reste " .. e.hp .. " PV" .. ((e.ar or 0) > 0 and (", " .. e.ar .. " armure") or "")))
            U.Texte(U.Coupe(sBas, U.F("Medium", 0.5), w - U.R(3)), U.F("Medium", 0.5), U.R(2.6), U.R(1.05), e.tue and C.Rouge or C.Gris)
        end
    end
end

-- pour les tests hors jeu
Z._Preparer, Z._Etat = Preparer, Etat

-- Lua refresh : on retire une scène restée ouverte
if not IsValid(Z.page) then Nettoyer() end

