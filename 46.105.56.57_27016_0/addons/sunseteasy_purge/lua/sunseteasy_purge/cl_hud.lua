-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/sunseteasy_purge/cl_hud.lua
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : HUD (haut a gauche), annonces, fil des kills, ecran de mort, barre du boss,
    ravitaillement, ecran des gagnants, reception des messages du serveur

    Cout par image : une dizaine de rectangles et de textes ; toutes les chaines sont preparees a
    la reception des donnees ou 4 fois par seconde (temps restant), jamais construites par image.
]]--

local P = SunsetPurge
local C = P.Config

-- ---------------------------------------------------------------------------
-- Donnees recues
-- ---------------------------------------------------------------------------
P.Moi = P.Moi or { k = 0, m = 0, z = 0, pts = 0, serie = 0, record = 0, rang = 0, total = 0 }
P.Top = P.Top or {}
P.ClassementComplet = P.ClassementComplet or {}
local tFil = {}          -- fil des kills : { tueur, victime, pts, t }
local tBandeau           -- annonce : { texte, couleur, fin }
local tMort              -- { tueur, quand, ent, pos }
local tResultats         -- { lignes, fin }
local tRecap             -- { titre, sous, cases, lignes, fin } : la soiree du joueur
local tPointsAdmin       -- { points, garages, fin }

-- textes prepares
local T = { k = "0", m = "0", z = "0", pts = "0", rang = "", serie = "", temps = "", phase = "", top = {},
    boss = C.Boss.Nom .. " est en ville", bossNom = string.upper(C.Boss.Nom),
    bossEnrage = string.upper(C.Boss.Nom) .. "  -  ENRAGE",
    -- touche du menu prise dans la config (C.ToucheMenu)
    aide = string.upper(input.GetKeyName(C.ToucheMenu) or "F6") .. " ou !purge  -  menu, classement, armes" }

local function PreparerMoi()
    local M = P.Moi
    T.k, T.m, T.z, T.pts = tostring(M.k), tostring(M.m), tostring(M.z), P:FormatNombre(M.pts)
    T.rang = M.rang > 0 and ("Rang #%d / %d"):format(M.rang, M.total) or "Pas encore classe"
    T.serie = ("Serie %d  -  record %d"):format(M.serie, M.record)
end

local function PreparerTop()
    T.top = {}
    for i, t in ipairs(P.Top) do
        T.top[i] = { nom = t.nom, pts = P:FormatNombre(t.pts) .. " pts" }
    end
end

local tCouleursGenre = {
    [0] = Color(235, 230, 235), [1] = Color(255, 70, 60), [2] = Color(255, 170, 60),
    [3] = Color(190, 90, 255), [4] = Color(90, 220, 140),
}

net.Receive(P.NET, function()
    local iCode = net.ReadUInt(4)
    if iCode == P.SV_STATS then
        local M = P.Moi
        M.k, M.m, M.z = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16)
        M.pts = net.ReadUInt(32)
        M.serie, M.record = net.ReadUInt(12), net.ReadUInt(12)
        M.rang, M.total = net.ReadUInt(12), net.ReadUInt(12)
        PreparerMoi()
    elseif iCode == P.SV_TOP then
        local n = net.ReadUInt(3)
        if n == 7 then
            -- classement complet (menu)
            local tOut = {}
            for i = 1, net.ReadUInt(8) do
                tOut[i] = { nom = net.ReadString(), sid = net.ReadString(), pts = net.ReadUInt(32),
                    k = net.ReadUInt(16), m = net.ReadUInt(16), z = net.ReadUInt(16), record = net.ReadUInt(12) }
            end
            P.ClassementComplet = tOut
            P.MonRang, P.NbClasses = net.ReadUInt(12), net.ReadUInt(12)
            if P.OnClassement then P:OnClassement() end
            return
        end
        P.Top = {}
        for i = 1, n do P.Top[i] = { nom = net.ReadString(), pts = net.ReadUInt(32) } end
        PreparerTop()
    elseif iCode == P.SV_ANNONCE then
        local iGenre = net.ReadUInt(3)
        local s = net.ReadString()
        if iGenre == 7 then return P:JouerSon(s) end
        if iGenre == 5 then
            local tP = string.Explode("\t", s)
            table.insert(tFil, 1, { tueur = tP[1] or "?", victime = tP[2] or "?", pts = "+" .. (tP[3] or "0"), t = CurTime() })
            if #tFil > 5 then tFil[6] = nil end
            return
        end
        local c = tCouleursGenre[iGenre] or tCouleursGenre[0]
        tBandeau = { texte = s, couleur = c, fin = CurTime() + 7 }
        chat.AddText(Color(255, 60, 50), "[PURGE] ", c, s)
    elseif iCode == P.SV_RESULTATS then
        local tL = {}
        for i = 1, net.ReadUInt(4) do
            tL[i] = { nom = net.ReadString(), pts = P:FormatNombre(net.ReadUInt(32)) .. " pts",
                k = net.ReadUInt(16) .. " kills", argent = "+" .. P:FormatNombre(net.ReadUInt(32)) .. " $" }
        end
        tResultats = { lignes = tL, fin = CurTime() + C.ResultatsSecondes }
    elseif iCode == P.SV_MORT then
        local sTueur = net.ReadString()
        tMort = { tueur = sTueur ~= "" and ("Tue par " .. sTueur) or "Tu es mort", quand = net.ReadFloat(),
            ent = net.ReadEntity(), pos = LocalPlayer():EyePos() }
    elseif iCode == P.SV_RECAP then
        P:RecevoirRecap()
    elseif iCode == P.SV_MENU then
        local sOnglet = net.ReadString()
        if P.OuvrirMenu then P:OuvrirMenu(sOnglet ~= "" and sOnglet or nil) end
    elseif iCode == P.SV_CHOIX then
        P.MonChoix = { p = net.ReadUInt(6), s = net.ReadUInt(6) }
        if P.OnChoix then P:OnChoix() end
    elseif iCode == P.SV_GARAGE then
        if P.RecevoirGarage then P:RecevoirGarage() end
    elseif iCode == P.SV_POINTS then
        local tPts, tGar = {}, {}
        for i = 1, net.ReadUInt(10) do tPts[i] = net.ReadVector() end
        for i = 1, net.ReadUInt(6) do tGar[i] = { pos = net.ReadVector(), sortie = net.ReadVector() } end
        tPointsAdmin = { points = tPts, garages = tGar, fin = CurTime() + 30 }
    end
end)

-- Nouvelle purge : remise a zero de l'affichage
hook.Add("Think", "SunsetPurge:HUDPhase", function()
    local iPhase = P:Phase()
    if iPhase == P.SPhaseVue then return end
    if iPhase == P.PHASE_ANNONCE and (P.SPhaseVue or 0) == P.PHASE_RIEN then
        P.Moi = { k = 0, m = 0, z = 0, pts = 0, serie = 0, record = 0, rang = 0, total = 0 }
        P.Top, tFil, tMort, tRecap = {}, {}, nil, nil
        PreparerMoi()
        PreparerTop()
    end
    P.SPhaseVue = iPhase
end)

-- ---------------------------------------------------------------------------
-- Polices (a l'echelle de l'ecran)
-- ---------------------------------------------------------------------------
local fS = 1
local function Polices()
    fS = math.max(0.7, ScrH() / 1080)
    local function F(sNom, iTaille, iPoids)
        -- memes polices que les HUD Sunset (Montserrat Bold / SemiBold, cf. Sunset:CreateFont)
        surface.CreateFont(sNom, { font = iPoids >= 800 and "Montserrat Bold" or "Montserrat SemiBold", size = math.Round(iTaille * fS), weight = iPoids, extended = true, antialias = true })
    end
    F("SPurge_Titre", 30, 900)
    F("SPurge_Temps", 24, 800)
    F("SPurge_Valeur", 22, 800)
    F("SPurge_Texte", 15, 700)
    F("SPurge_Petit", 12, 700)
    F("SPurge_Annonce", 30, 800)
    F("SPurge_Mort", 44, 900)
end
Polices()
hook.Add("OnScreenSizeChanged", "SunsetPurge:Polices", Polices)

-- ---------------------------------------------------------------------------
-- Couleurs
-- ---------------------------------------------------------------------------
local cFond = Color(12, 6, 10, 225)
local cFond2 = Color(30, 12, 18, 235)
local cRouge = Color(225, 35, 35)
local cRougeSombre = Color(120, 10, 15)
local cOrange = Color(255, 150, 50)
local cTexte = Color(240, 232, 236)
local cGris = Color(160, 140, 150)
local cTrait = Color(255, 255, 255, 14)
local cTrait2 = Color(255, 255, 255, 90)
local tMedailles = { Color(255, 194, 75), Color(201, 212, 239), Color(226, 154, 99) }
local cNoir = Color(0, 0, 0, 200)
local cVert = Color(90, 220, 140)
local cViolet = Color(190, 90, 255)
local cBarreFond = Color(40, 10, 15, 230)

local tTmp = Color(0, 0, 0)
local function Alpha(c, a)
    tTmp.r, tTmp.g, tTmp.b, tTmp.a = c.r, c.g, c.b, a
    return tTmp
end

local function S(n) return math.Round(n * fS) end

-- ---------------------------------------------------------------------------
-- Temps restant (4 fois par seconde)
-- ---------------------------------------------------------------------------
local fProchainTexte = 0
local sVague, sCaisse, sLune, sCible, sCibleDist = "", "", "", "", ""
local bMoiCible = false
local function MajTextes()
    local fNow = CurTime()
    if fNow < fProchainTexte then return end
    fProchainTexte = fNow + 0.25
    local iPhase = P:Phase()
    local bLune = P:Lune()
    if iPhase == P.PHASE_ANNONCE then
        T.phase = "La purge commence dans"
        T.temps = P:FormatTemps(GetGlobalFloat("SPurge:Debut") - fNow)
    elseif iPhase == P.PHASE_PURGE then
        T.phase = bLune and ("LUNE DE SANG  -  points x" .. C.LuneDeSang.Multiplicateur)
            or (P:MortSubite() and "MORT SUBITE  -  points x2" or "Fin de la purge dans")
        T.temps = P:FormatTemps(GetGlobalFloat("SPurge:Fin") - fNow)
    else
        T.phase, T.temps = "La purge est terminee", ""
    end
    local fVague = GetGlobalFloat("SPurge:Vague", 0)
    sVague = fVague > fNow and ("VAGUE DE ZOMBIES  -  " .. P:FormatTemps(fVague - fNow)) or ""
    sLune = bLune and ("LUNE DE SANG  -  " .. P:FormatTemps(GetGlobalFloat("SPurge:Lune", 0) - fNow)) or ""
    local sNomCible = GetGlobalString("SPurge:CibleNom", "")
    bMoiCible = sNomCible ~= "" and P:Cible() == LocalPlayer()
    if sNomCible ~= "" then
        local sReste = P:FormatTemps(GetGlobalFloat("SPurge:CibleFin", 0) - fNow)
        sCible = bMoiCible and ("TU ES LA CIBLE  -  tiens " .. sReste) or ("CIBLE : " .. sNomCible .. "  -  " .. sReste)
        local vPos = GetGlobalVector("SPurge:CiblePos", vector_origin)
        sCibleDist = ("CIBLE  %s  -  %d m"):format(sNomCible, math.Round(LocalPlayer():GetPos():Distance(vPos) * 0.01905))
    else
        sCible = ""
    end
    local vC = GetGlobalVector("SPurge:CaissePos", vector_origin)
    if vC ~= vector_origin and IsValid(LocalPlayer()) then
        sCaisse = ("Ravitaillement a %d m"):format(math.Round(LocalPlayer():GetPos():Distance(vC) * 0.01905))
    else
        sCaisse = ""
    end
end

-- ---------------------------------------------------------------------------
-- Panneau haut gauche (tables reutilisees : rien de neuf par image)
-- ---------------------------------------------------------------------------
local tCases = { { "", "KILLS" }, { "", "MORTS" }, { "", "ZOMBIES" }, { "", "POINTS" } }
local tLignes = { {}, {}, {}, {}, {}, {} }
local nLignes = 0
local function Ligne(sTxt, c)
    nLignes = nLignes + 1
    tLignes[nLignes][1], tLignes[nLignes][2] = sTxt, c
end
local function Panneau()
    local x, y, w = S(20), S(20), S(340)
    local iPad = S(14)

    -- en-tete
    local hTete = S(70)
    draw.RoundedBoxEx(S(10), x, y, w, hTete, cFond2, true, true, false, false)
    surface.SetDrawColor(cRouge)
    surface.DrawRect(x, y + hTete - S(3), w, S(3))
    draw.SimpleText("LA PURGE", "SPurge_Titre", x + iPad, y + S(10), cRouge)
    local bLune = P:Lune()
    local bSubite = (P:MortSubite() or bLune) and P:Phase() == P.PHASE_PURGE
    local cPhase = bSubite and Alpha(bLune and cRouge or cOrange, 155 + 100 * math.abs(math.sin(CurTime() * 3))) or cGris
    draw.SimpleText(T.phase, "SPurge_Petit", x + iPad, y + hTete - S(12), cPhase, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(T.temps, "SPurge_Temps", x + w - iPad, y + S(12), cTexte, TEXT_ALIGN_RIGHT)
    y = y + hTete

    -- corps
    local hCorps = S(62) + S(26) + S(8) + #T.top * S(22) + S(6)
    nLignes = 0
    if sLune ~= "" then Ligne(sLune, cRouge) end
    if sCible ~= "" then Ligne(sCible, cOrange) end
    if sVague ~= "" then Ligne(sVague, cRouge) end
    if GetGlobalInt("SPurge:BossVie", 0) > 0 then Ligne(T.boss, cViolet) end
    if sCaisse ~= "" then Ligne(sCaisse, cVert) end
    hCorps = hCorps + nLignes * S(20) + S(24)
    draw.RoundedBoxEx(S(10), x, y, w, hCorps, cFond, false, false, true, true)

    -- 4 compteurs
    tCases[1][1], tCases[2][1], tCases[3][1], tCases[4][1] = T.k, T.m, T.z, T.pts
    local wCase = (w - iPad * 2) / 4
    local yC = y + S(10)
    for i, c in ipairs(tCases) do
        local cx = x + iPad + wCase * (i - 0.5)
        draw.SimpleText(c[1], "SPurge_Valeur", cx, yC, i == 4 and cOrange or cTexte, TEXT_ALIGN_CENTER)
        draw.SimpleText(c[2], "SPurge_Petit", cx, yC + S(28), cGris, TEXT_ALIGN_CENTER)
        if i > 1 then
            surface.SetDrawColor(cTrait)
            surface.DrawRect(x + iPad + wCase * (i - 1), yC + S(4), 1, S(40))
        end
    end
    local yL = y + S(62)
    draw.SimpleText(T.rang, "SPurge_Texte", x + iPad, yL, cTexte)
    draw.SimpleText(T.serie, "SPurge_Petit", x + w - iPad, yL + S(2), cGris, TEXT_ALIGN_RIGHT)
    yL = yL + S(26)
    surface.SetDrawColor(cTrait)
    surface.DrawRect(x + iPad, yL, w - iPad * 2, 1)
    yL = yL + S(8)

    -- top 3
    for i, t in ipairs(T.top) do
        draw.RoundedBox(S(4), x + iPad, yL + S(5), S(8), S(8), tMedailles[i])
        draw.SimpleText(t.nom, "SPurge_Texte", x + iPad + S(16), yL, cTexte)
        draw.SimpleText(t.pts, "SPurge_Texte", x + w - iPad, yL, tMedailles[i], TEXT_ALIGN_RIGHT)
        yL = yL + S(22)
    end
    yL = yL + S(6)

    -- vague / boss / ravitaillement
    for i = 1, nLignes do
        local l = tLignes[i]
        draw.SimpleText(l[1], "SPurge_Texte", x + iPad, yL, l[2])
        yL = yL + S(20)
    end
    draw.SimpleText(T.aide, "SPurge_Petit", x + iPad, yL + S(4), cGris)
    return y + hCorps
end

-- fil des kills sous le panneau
local function Fil(y)
    local x = S(20)
    local fNow = CurTime()
    y = y + S(10)
    for _, f in ipairs(tFil) do
        local fAge = fNow - f.t
        if fAge < 8 then
            local a = fAge > 6 and (8 - fAge) / 2 * 255 or 255
            surface.SetFont("SPurge_Texte")
            local w1 = surface.GetTextSize(f.tueur)
            local w2 = surface.GetTextSize(f.victime)
            local wTot = w1 + w2 + S(70)
            draw.RoundedBox(S(6), x, y, wTot, S(24), Alpha(cNoir, a * 0.8))
            draw.SimpleText(f.tueur, "SPurge_Texte", x + S(8), y + S(4), Alpha(cRouge, a))
            draw.SimpleText(">", "SPurge_Texte", x + S(14) + w1, y + S(4), Alpha(cGris, a))
            draw.SimpleText(f.victime, "SPurge_Texte", x + S(28) + w1, y + S(4), Alpha(cTexte, a))
            draw.SimpleText(f.pts, "SPurge_Petit", x + wTot - S(8), y + S(6), Alpha(cOrange, a), TEXT_ALIGN_RIGHT)
            y = y + S(28)
        end
    end
end

local function Bandeau()
    if not tBandeau then return end
    local fReste = tBandeau.fin - CurTime()
    if fReste <= 0 then tBandeau = nil return end
    local a = math.min(1, fReste) * 255
    local cx, y = ScrW() / 2, S(150)
    surface.SetFont("SPurge_Annonce")
    local tw, th = surface.GetTextSize(tBandeau.texte)
    draw.RoundedBox(S(8), cx - tw / 2 - S(24), y, tw + S(48), th + S(18), Alpha(cNoir, a * 0.85))
    surface.SetDrawColor(Alpha(tBandeau.couleur, a))
    surface.DrawRect(cx - tw / 2 - S(24), y + th + S(15), tw + S(48), S(3))
    draw.SimpleText(tBandeau.texte, "SPurge_Annonce", cx, y + S(8), Alpha(tBandeau.couleur, a), TEXT_ALIGN_CENTER)
end

local function BarreBoss()
    local iVie = GetGlobalInt("SPurge:BossVie", 0)
    if iVie <= 0 then return end
    local iMax = math.max(1, GetGlobalInt("SPurge:BossVieMax", 1))
    local bEnrage = GetGlobalInt("SPurge:BossPhase", 0) >= 2
    local w, h = S(520), S(18)
    local x, y = ScrW() / 2 - w / 2, S(96)
    local cBarre = bEnrage and Alpha(cRouge, 170 + 85 * math.abs(math.sin(CurTime() * 6))) or cRouge
    draw.SimpleText(bEnrage and T.bossEnrage or T.bossNom, "SPurge_Texte", ScrW() / 2, y - S(4), bEnrage and cRouge or cViolet, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    draw.RoundedBox(S(4), x, y, w, h, cBarreFond)
    draw.RoundedBox(S(4), x + 2, y + 2, math.max(0, (w - 4) * iVie / iMax), h - 4, cBarre)
    -- reperes des phases (invocation, enrage)
    surface.SetDrawColor(cTrait2)
    surface.DrawRect(x + w * C.Boss.Invocation.SeuilVie, y, 2, h)
    surface.DrawRect(x + w * C.Boss.Enrage.SeuilVie, y, 2, h)
    draw.SimpleText(P:FormatNombre(iVie) .. " PV", "SPurge_Petit", ScrW() / 2, y + h / 2, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ---------------------------------------------------------------------------
-- Camera sur le tueur (joueur, zombie ou boss) pendant l'attente avant la reapparition
-- ---------------------------------------------------------------------------
local function CameraActive()
    if not C.CameraTueur or not tMort then return false end
    local e = tMort.ent
    if not IsValid(e) or e:IsDormant() then return false end
    if e:IsPlayer() then return e:Alive() and e ~= LocalPlayer() end
    return true
end

local tVue = {}
local tTrace = { mask = MASK_SOLID_BRUSHONLY }
local vCam
local vHaut = Vector(0, 0, 26)
hook.Add("CalcView", "SunsetPurge:CameraTueur", function(ply, vOrigine, aAngles, fFov)
    if ply:Alive() or not P:Active() or not CameraActive() then vCam = nil return end
    local e = tMort.ent
    local vCible = e:IsPlayer() and e:EyePos() or (e:WorldSpaceCenter() + vHaut)
    -- on se place du cote de la victime : on voit le tueur de face
    local vDir = tMort.pos - vCible
    vDir.z = 0
    if vDir:LengthSqr() < 1 then vDir = e:GetForward() end
    vDir:Normalize()
    local fRecul = 95 * math.max(1, e:GetModelScale())
    tTrace.start = vCible
    tTrace.endpos = vCible + vDir * fRecul + vHaut + vDir:Angle():Right() * 26
    local tr = util.TraceLine(tTrace)
    local vFin = tr.Hit and (tr.HitPos + tr.HitNormal * 8) or tTrace.endpos
    vCam = vCam and LerpVector(math.min(1, FrameTime() * 4), vCam, vFin) or Vector(vOrigine)
    tVue.origin = vCam
    tVue.angles = (vCible - vCam):Angle()
    tVue.fov = fFov
    tVue.drawviewer = false
    return tVue
end)

local function EcranMort()
    local ply = LocalPlayer()
    if not tMort or ply:Alive() then return end
    local fReste = tMort.quand - CurTime()
    local bCam = CameraActive()
    local cx, cy = ScrW() / 2, bCam and ScrH() * 0.74 or ScrH() * 0.4
    draw.SimpleTextOutlined(tMort.tueur, "SPurge_Mort", cx, cy, cRouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, cNoir)
    local yTxt = cy + S(50)
    local e = tMort.ent
    if bCam and e:IsPlayer() then
        draw.SimpleTextOutlined(("Il lui reste %d PV"):format(math.max(0, e:Health())), "SPurge_Texte", cx, cy + S(38), cOrange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
        yTxt = cy + S(72)
    end
    draw.SimpleTextOutlined(fReste > 0 and ("Reapparition dans %d s"):format(math.ceil(fReste)) or "Reapparition...",
        "SPurge_Annonce", cx, yTxt, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
end

local function Protection()
    local ply = LocalPlayer()
    local fReste = ply:GetNWFloat("SPurge:Protege", 0) - CurTime()
    if fReste <= 0 or not ply:Alive() then return end
    draw.SimpleText(("PROTEGE  -  %.1f s  (tirer annule la protection)"):format(fReste), "SPurge_Texte",
        ScrW() / 2, ScrH() * 0.72, cVert, TEXT_ALIGN_CENTER)
end

local vCaisseHaut = Vector()
local function Caisse()
    local vC = GetGlobalVector("SPurge:CaissePos", vector_origin)
    if vC == vector_origin then return end
    vCaisseHaut:Set(vC)
    vCaisseHaut.z = vCaisseHaut.z + 50
    local t = vCaisseHaut:ToScreen()
    if not t.visible then return end
    draw.SimpleText("RAVITAILLEMENT", "SPurge_Texte", t.x, t.y, cVert, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(sCaisse, "SPurge_Petit", t.x, t.y + S(2), cTexte, TEXT_ALIGN_CENTER)
end

-- ---------------------------------------------------------------------------
-- La Cible : marqueur au-dessus de sa derniere position connue, alerte pour la Cible elle-meme
-- ---------------------------------------------------------------------------
local vCibleHaut = Vector()
local tLosange = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Cible()
    if sCible == "" then return end
    local fPulse = math.abs(math.sin(CurTime() * 4))
    if bMoiCible then
        draw.SimpleTextOutlined(sCible, "SPurge_Annonce", ScrW() / 2, ScrH() * 0.8, Alpha(cOrange, 160 + 95 * fPulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
        draw.SimpleTextOutlined("Tout le monde voit ta position", "SPurge_Texte", ScrW() / 2, ScrH() * 0.8 + S(28), cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
        return
    end
    local vC = GetGlobalVector("SPurge:CiblePos", vector_origin)
    if vC == vector_origin then return end
    vCibleHaut:Set(vC)
    vCibleHaut.z = vCibleHaut.z + 90
    local t = vCibleHaut:ToScreen()
    if not t.visible then return end
    local r = S(9)
    tLosange[1].x, tLosange[1].y = t.x, t.y - r
    tLosange[2].x, tLosange[2].y = t.x + r, t.y
    tLosange[3].x, tLosange[3].y = t.x, t.y + r
    tLosange[4].x, tLosange[4].y = t.x - r, t.y
    draw.NoTexture()
    surface.SetDrawColor(Alpha(cOrange, 150 + 105 * fPulse))
    surface.DrawPoly(tLosange)
    draw.SimpleTextOutlined(sCibleDist, "SPurge_Texte", t.x, t.y - r - S(4), cOrange, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, cNoir)
end

-- Boss enrage : lueur rouge autour de lui
hook.Add("Think", "SunsetPurge:BossLueur", function()
    if GetGlobalInt("SPurge:BossPhase", 0) < 2 then return end
    local e = GetGlobalEntity("SPurge:Boss")
    if not IsValid(e) or e:IsDormant() then return end
    local d = DynamicLight(e:EntIndex())
    if not d then return end
    d.pos = e:WorldSpaceCenter()
    d.r, d.g, d.b = 255, 25, 10
    d.brightness = 3
    d.decay = 1000
    d.size = 260 + 80 * math.abs(math.sin(CurTime() * 5))
    d.dietime = CurTime() + 0.2
end)

-- ---------------------------------------------------------------------------
-- Ecran de fin : gagnants (si recompenses) puis « ta soiree »
-- ---------------------------------------------------------------------------
local function NomArme(s)
    if s == "" then return end
    if s == "vehicule" then return "Vehicule" end
    local t = weapons.GetStored(s)
    local n = (t and t.PrintName) or s
    if string.sub(n, 1, 1) == "#" then n = language.GetPhrase(string.sub(n, 2)) end
    return n
end

function P:RecevoirRecap()
    local iRang, iTotal, iPts = net.ReadUInt(12), net.ReadUInt(12), net.ReadUInt(32)
    local k, m, z, iRecord = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(12)
    local iBoss, iParZombies = net.ReadUInt(8), net.ReadUInt(16)
    local sArme, nArme = net.ReadString(), net.ReadUInt(16)
    local sNem, nNem = net.ReadString(), net.ReadUInt(16)
    local sVic, nVic = net.ReadString(), net.ReadUInt(16)
    local tL = {}
    local sNomArme = NomArme(sArme)
    if sNomArme then tL[#tL + 1] = { "Arme favorite", ("%s  (%d kill%s)"):format(sNomArme, nArme, nArme > 1 and "s" or "") } end
    if sNem ~= "" then tL[#tL + 1] = { "Ta nemesis", ("%s  (t'a tue %d fois)"):format(sNem, nNem) } end
    if sVic ~= "" then tL[#tL + 1] = { "Ta victime preferee", ("%s  (%d fois)"):format(sVic, nVic) } end
    if iParZombies > 0 then tL[#tL + 1] = { "Devore par les zombies", iParZombies .. " fois" } end
    if iBoss > 0 then tL[#tL + 1] = { "Boss combattus", tostring(iBoss) } end
    tRecap = {
        rang = iRang > 0 and ("#%d sur %d"):format(iRang, iTotal) or "Non classe",
        pts = P:FormatNombre(iPts) .. " pts",
        cases = { { tostring(k), "KILLS" }, { tostring(m), "MORTS" }, { tostring(z), "ZOMBIES" }, { tostring(iRecord), "MEILLEURE SERIE" } },
        lignes = tL,
        fin = CurTime() + C.ResultatsSecondes,
    }
end

local function HauteurResultats()
    return S(90) + math.max(1, #tResultats.lignes) * S(46) + S(20)
end

local function DessinerResultats(x, y, w, h)
    local tL = tResultats.lignes
    local hLigne = S(46)
    draw.RoundedBox(S(12), x, y, w, h, cFond)
    surface.SetDrawColor(cRouge)
    surface.DrawRect(x, y + S(70), w, S(3))
    draw.SimpleText("FIN DE LA PURGE", "SPurge_Titre", x + w / 2, y + S(20), cRouge, TEXT_ALIGN_CENTER)
    for i, l in ipairs(tL) do
        local yL = y + S(90) + (i - 1) * hLigne
        local c = tMedailles[i] or cTexte
        draw.SimpleText("#" .. i, "SPurge_Valeur", x + S(24), yL, c)
        draw.SimpleText(l.nom, "SPurge_Valeur", x + S(80), yL, cTexte)
        draw.SimpleText(l.pts .. "  -  " .. l.k, "SPurge_Petit", x + S(80), yL + S(26), cGris)
        draw.SimpleText(l.argent, "SPurge_Valeur", x + w - S(24), yL, cVert, TEXT_ALIGN_RIGHT)
    end
    if #tL == 0 then
        draw.SimpleText("Aucun gagnant cette fois.", "SPurge_Texte", x + w / 2, y + S(100), cGris, TEXT_ALIGN_CENTER)
    end
end

local function HauteurRecap()
    return S(140) + #tRecap.lignes * S(28) + S(14)
end

local function DessinerRecap(x, y, w, h)
    local iPad = S(24)
    draw.RoundedBox(S(12), x, y, w, h, cFond)
    draw.SimpleText("TA SOIREE", "SPurge_Titre", x + iPad, y + S(14), cTexte)
    draw.SimpleText(tRecap.rang, "SPurge_Valeur", x + w - iPad, y + S(12), cOrange, TEXT_ALIGN_RIGHT)
    draw.SimpleText(tRecap.pts, "SPurge_Petit", x + w - iPad, y + S(38), cGris, TEXT_ALIGN_RIGHT)
    surface.SetDrawColor(cRouge)
    surface.DrawRect(x, y + S(62), w, S(3))
    local wCase = (w - iPad * 2) / 4
    for i, c in ipairs(tRecap.cases) do
        local cx = x + iPad + wCase * (i - 0.5)
        draw.SimpleText(c[1], "SPurge_Valeur", cx, y + S(76), cTexte, TEXT_ALIGN_CENTER)
        draw.SimpleText(c[2], "SPurge_Petit", cx, y + S(104), cGris, TEXT_ALIGN_CENTER)
    end
    local yL = y + S(136)
    for _, l in ipairs(tRecap.lignes) do
        draw.SimpleText(l[1], "SPurge_Texte", x + iPad, yL, cGris)
        draw.SimpleText(l[2], "SPurge_Texte", x + w - iPad, yL, cTexte, TEXT_ALIGN_RIGHT)
        yL = yL + S(28)
    end
end

local function EcranFin()
    local fNow = CurTime()
    if tResultats and fNow > tResultats.fin then tResultats = nil end
    if tRecap and fNow > tRecap.fin then tRecap = nil end
    if not tResultats and not tRecap then return end
    local w = S(560)
    local hR = tResultats and HauteurResultats() or 0
    local hP = tRecap and HauteurRecap() or 0
    local iEcart = (hR > 0 and hP > 0) and S(14) or 0
    local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - (hR + iEcart + hP) / 2
    if tResultats then DessinerResultats(x, y, w, hR) end
    if tRecap then DessinerRecap(x, y + hR + iEcart, w, hP) end
end

hook.Add("HUDPaint", "SunsetPurge:HUD", function()
    if P:Phase() == P.PHASE_RIEN then
        if tResultats or tRecap then EcranFin() end
        return
    end
    MajTextes()
    local yBas = Panneau()
    if P:Phase() == P.PHASE_PURGE then
        Fil(yBas)
        BarreBoss()
        Cible()
        EcranMort()
        Protection()
        Caisse()
    end
    Bandeau()
    EcranFin()
end)

-- Cadavres des zombies : s'effacent apres C.Zombies.Cadavres s (fondu du moteur, puis retrait au cas ou)
-- (et les headcrabs morts que le moteur detache de la tete des zombies, qui ont leur propre ragdoll)
hook.Add("CreateClientsideRagdoll", "SunsetPurge:Cadavres", function(eProprio, eRagdoll)
    local bZombie = IsValid(eProprio) and eProprio:GetNWBool("SPurge:Zombie", false)
    local bCrabe = P:Ambiance() and IsValid(eRagdoll) and string.find(eRagdoll:GetModel() or "", "headcrab", 1, true)
    if not bZombie and not bCrabe then return end
    timer.Simple(C.Zombies.Cadavres, function()
        if IsValid(eRagdoll) then eRagdoll:SetSaveValue("m_bFadingOut", true) end
    end)
    timer.Simple(C.Zombies.Cadavres + 2, function()
        if IsValid(eRagdoll) then eRagdoll:Remove() end
    end)
end)

-- Joueur protege : dessine a moitie transparent
hook.Add("PrePlayerDraw", "SunsetPurge:Protection", function(ply)
    if ply:GetNWFloat("SPurge:Protege", 0) > CurTime() then render.SetBlend(0.45) end
end)
hook.Add("PostPlayerDraw", "SunsetPurge:Protection", function(ply)
    if ply:GetNWFloat("SPurge:Protege", 0) > CurTime() then render.SetBlend(1) end
end)

-- Points d'apparition et garages (admin, purge_points_voir) pendant 30 s
local cPoint, cGarage = Color(255, 60, 60), Color(90, 220, 140)
local vMin, vMax = Vector(-8, -8, 0), Vector(8, 8, 72)
hook.Add("PostDrawTranslucentRenderables", "SunsetPurge:PointsAdmin", function(bDepth, bSky)
    if bSky or not tPointsAdmin then return end
    if CurTime() > tPointsAdmin.fin then tPointsAdmin = nil return end
    for _, v in ipairs(tPointsAdmin.points) do
        render.DrawWireframeBox(v, angle_zero, vMin, vMax, cPoint, true)
    end
    for _, g in ipairs(tPointsAdmin.garages) do
        render.DrawWireframeBox(g.pos, angle_zero, vMin * 2, vMax, cGarage, true)
        render.DrawLine(g.pos + Vector(0, 0, 40), g.sortie, cGarage, true)
    end
end)

