-- oink.industries
-- lua source: addons/sunseteasy_cartepolice/lua/sunseteasy_cartepolice/cl_carte.lua
--[[
    SunsetEasyRP - Carte de police
    Client : la carte (arme "weapon_sunseteasy_carte_police")

    Meme construction que la carte du permis de port d'arme (sunseteasy_ppa/cl_carte.lua) :
      - SunsetCartePolice:DessinerCarte(p, bDos) : carte en 2D (600 x 378), dans un
        cam.Start3D2D. Theme Sunset : fond bleu nuit, guilloche autour de la cocarde,
        photo de profil Steam ronde, nom RP, grade + echelon (points), unite, matricule ;
      - en main pour les AUTRES joueurs : carte tendue devant la main droite, toujours
        verticale, recto vers ceux qui sont devant, verso derriere ;
      - en vue subjective : a la place de la trousse du viewmodel du medkit, cf. l'arme.
    Un cam.Start3D2D se voit des DEUX cotes et n'ecrit pas la profondeur : on ne
    dessine qu'une face, celle qui est tournee vers la camera.
]]--

SunsetCartePolice = SunsetCartePolice or {}
local C = SunsetCartePolice.Config

local W, H = 600, 378

-- ---------------------------------------------------------------------------
-- Donnees du titulaire
-- ---------------------------------------------------------------------------
local function NomRP(p)
    -- sans le prefixe de grade que opti_gms_police_rank ajoute a Nick()
    local s = p.getDarkRPVar and p:getDarkRPVar("rpname")
    if not s or s == "" then s = p.SteamName and p:SteamName() or p:Nick() end
    return s
end

-- Grade (opti_gms_police_rank) : nom, rang, rang maximum de la table du metier
local function Grade(p)
    local iRang = p:GetNWInt("jobrank", 1)
    local tTable = JobRanks and JobRanksConfig and JobRanksConfig.JobsRankTables
        and JobRanks[JobRanksConfig.JobsRankTables[p:Team()]]
    if not tTable then return nil, iRang, 0 end
    return tTable.NameRanks[iRang], iRang, tTable.MaxJobRank or 0
end

-- Unite d'apres le skin porte (penderie police), sinon d'apres le metier
local tUniteModele
local function Unite(p)
    if not tUniteModele then
        local tHabits = MKPoliceS and MKPoliceS.Config and MKPoliceS.Config.ClothesConfig
        if istable(tHabits) then
            tUniteModele = {}
            for _, v in ipairs(tHabits) do
                if isstring(v.sModelPlayer) and isstring(v.sRankName) then
                    tUniteModele[string.lower(v.sModelPlayer)] = v.sRankName
                end
            end
        end
    end
    local s = tUniteModele and tUniteModele[string.lower(p:GetModel() or "")]
    if s then return C.Unites[s] or s end
    local sMetier = SunsetCartePolice:Metier(p:Team())
    return (sMetier and C.UniteParMetier[sMetier]) or C.UniteDefaut
end

local function Matricule(p)
    local iId = p.AccountID and p:AccountID() or 0
    return ("PN-%06d"):format((iId * 37 + 1789) % 1000000)
end

-- ---------------------------------------------------------------------------
-- Photo de profil Steam (AvatarImage peint a la main, detoure en rond au stencil)
-- ---------------------------------------------------------------------------
local tAvatars = {}
local function Avatar(p)
    local v = tAvatars[p]
    if not IsValid(v) then
        v = vgui.Create("AvatarImage")
        if not IsValid(v) then return nil end
        v:SetSize(116, 116)
        v:SetPlayer(p, 184)
        v:SetPaintedManually(true)
        tAvatars[p] = v
    end
    return v
end

timer.Create("SunsetCartePolice:Avatars", 30, 0, function()
    for p, v in pairs(tAvatars) do
        if not IsValid(p) then
            if IsValid(v) then v:Remove() end
            tAvatars[p] = nil
        end
    end
end)

-- SUNSET PERF 28/10/2026 : sommets reutilises (48 tables neuves par carte et par image avant ;
-- surface.DrawPoly les lit tout de suite)
local tDisque = {}
local function DisqueMasque(x, y, r)
    for i = 1, 48 do
        local a = math.rad(i / 48 * 360)
        local pt = tDisque[i]
        if not pt then pt = {} tDisque[i] = pt end
        pt.x, pt.y = x + math.cos(a) * r, y + math.sin(a) * r
    end
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(tDisque)
end

local function PhotoRonde(p, x, y, r)
    local v = Avatar(p)
    if not v then return false end
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
    DisqueMasque(x, y, r)
    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)
    v:SetPos(x - r, y - r)
    v:SetSize(r * 2, r * 2)
    v:PaintManual()
    render.SetStencilEnable(false)
    render.ClearStencil()
    return true
end

-- ---------------------------------------------------------------------------
-- Dessin de la carte
-- ---------------------------------------------------------------------------
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local s
    if Sunset and Sunset.Font3D2D then s = Sunset:Font3D2D(sGraisse, iTaille) end
    if not s then
        s = "SunsetCartePolice_" .. sCle
        surface.CreateFont(s, { font = "Montserrat " .. sGraisse, size = iTaille, weight = 600, extended = true })
    end
    tPolices[sCle] = s
    return s
end

-- Plus grande taille de police (dans tTailles) ou le texte tient dans iMax,
-- puis coupe avec "…" si meme la plus petite ne suffit pas
local function TexteAjuste(s, sGraisse, tTailles, iMax)
    local sPolice
    for _, n in ipairs(tTailles) do
        sPolice = Police(sGraisse, n)
        surface.SetFont(sPolice)
        if surface.GetTextSize(s) <= iMax then return s, sPolice end
    end
    while #s > 1 and surface.GetTextSize(s .. "…") > iMax do s = s:sub(1, -2) end
    return s .. "…", sPolice
end

local cFond = Color(17, 21, 44)
local cFond2 = Color(24, 29, 58)
local cTexte = Color(238, 240, 255)
local cGris = Color(154, 160, 195)
local cGris2 = Color(98, 104, 138)
local cOrange = Color(255, 122, 72)
local cRose = Color(255, 77, 109)
local cJaune = Color(255, 177, 85)
local cVide = Color(255, 255, 255, 10)
local cPoint = Color(255, 255, 255, 28)
local cBleuFR = Color(0, 85, 164)
local cRougeFR = Color(239, 65, 53)
local tHolo = { Color(255, 177, 85), Color(255, 77, 109), Color(122, 92, 255), Color(46, 230, 168), Color(255, 194, 75) }

local function Initiales(s)
    local t = {}
    for mot in string.gmatch(s, "[^%s%-_]+") do
        t[#t + 1] = mot:sub(1, 1)
        if #t == 2 then break end
    end
    return string.upper(table.concat(t))
end

local function Rond(x, y, r, c)
    draw.RoundedBox(r, x - r, y - r, r * 2, r * 2, c)
end

-- Anneau holographique : segments de couleurs qui tournent lentement
-- SUNSET PERF 28/10/2026 : un seul polygone reutilise (120 tables neuves par carte et par image avant)
local tSegment = { {}, {}, {}, {} }
local function AnneauHolo(x, y, r)
    local t = CurTime() * 0.6
    draw.NoTexture()
    local p1, p2, p3, p4 = tSegment[1], tSegment[2], tSegment[3], tSegment[4]
    for i = 1, 24 do
        local a0 = t + (i - 1) / 24 * math.pi * 2
        local a1 = t + i / 24 * math.pi * 2
        local c = tHolo[(i % #tHolo) + 1]
        surface.SetDrawColor(c.r, c.g, c.b, 150)
        p1.x, p1.y = x + math.cos(a0) * r, y + math.sin(a0) * r
        p2.x, p2.y = x + math.cos(a1) * r, y + math.sin(a1) * r
        p3.x, p3.y = x + math.cos(a1) * (r - 4), y + math.sin(a1) * (r - 4)
        p4.x, p4.y = x + math.cos(a0) * (r - 4), y + math.sin(a0) * (r - 4)
        surface.DrawPoly(tSegment)
    end
end

-- Cocarde tricolore dans son anneau holographique
local function Cocarde(x, y, r)
    AnneauHolo(x, y, r + 10)
    Rond(x, y, r, cBleuFR)
    Rond(x, y, math.Round(r * 0.66), color_white)
    Rond(x, y, math.Round(r * 0.33), cRougeFR)
end

-- Ecusson (polygone convexe, sens horaire a l'ecran)
local function Ecusson(x, y, s, c)
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly({
        { x = x - s * 0.5, y = y - s * 0.55 },
        { x = x + s * 0.5, y = y - s * 0.55 },
        { x = x + s * 0.5, y = y + s * 0.05 },
        { x = x, y = y + s * 0.6 },
        { x = x - s * 0.5, y = y + s * 0.05 },
    })
end

-- Guilloche : cercles concentriques tres fins, coupes aux bords de la carte
local function Guilloche(x, y, rMin, rMax, n)
    surface.SetDrawColor(255, 255, 255, 10)
    local m = 10
    for i = 0, n do
        local r = Lerp(i / n, rMin, rMax)
        local px, py
        for k = 0, 48 do
            local a = k / 48 * math.pi * 2
            local qx, qy = x + math.cos(a) * r, y + math.sin(a) * r
            local bDedans = qx > m and qx < W - m and qy > m and qy < H - m
            if px and bDedans then surface.DrawLine(px, py, qx, qy) end
            if bDedans then px, py = qx, qy else px = nil end
        end
    end
end

-- Fond FIXE (cadre + guilloche) : dessine une fois dans une render target
local function FondFixe(bDos)
    draw.RoundedBox(28, 0, 0, W, H, cFond)
    draw.RoundedBox(22, 6, 6, W - 12, H - 12, cFond2)
    draw.RoundedBox(20, 8, 8, W - 16, H - 16, cFond)
    if bDos then
        Guilloche(W / 2, H / 2 - 40, 70, 330, 16)
    else
        Guilloche(W - 64, 64, 50, 420, 18) -- ondes autour de la cocarde
    end
end

-- Une render target par face, remplie au 1er affichage puis rafraichie toutes
-- les 10 s tant que la carte est affichee (filet si le pilote perd son contenu)
local tFondRT = {}
local function FondRT(bDos)
    local sCle = bDos and "verso" or "recto"
    local t = tFondRT[sCle]
    local fNow = RealTime()
    if t and fNow < t.fProchain then return t.mat end

    if not t then
        local rt = GetRenderTargetEx("sunsetcartepolice_" .. sCle .. "_v1", W, H,
            RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
        if not rt then return nil end
        local mat = CreateMaterial("sunsetcartepolice_" .. sCle .. "_v1", "UnlitGeneric", {
            ["$basetexture"] = rt:GetName(),
            ["$translucent"] = "1",
            ["$vertexalpha"] = "1",
            ["$vertexcolor"] = "1",
        })
        t = { rt = rt, mat = mat }
        tFondRT[sCle] = t
    end
    t.fProchain = fNow + 10

    render.PushRenderTarget(t.rt)
    render.Clear(cFond.r, cFond.g, cFond.b, 0, true, true)
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
        BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    cam.Start2D()
        FondFixe(bDos)
    cam.End2D()
    render.OverrideBlend(false)
    render.PopRenderTarget()
    return t.mat
end

function SunsetCartePolice:DessinerCarte(p, bDos, mFond)
    if mFond then
        surface.SetMaterial(mFond)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, W, H)
    else
        FondFixe(bDos)
    end

    if bDos then
        Cocarde(W / 2, H / 2 - 40, 50)
        draw.SimpleText("POLICE", Police("Bold", 56), W / 2, H / 2 + 52, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Sunset EasyRP  ·  carte professionnelle", Police("Medium", 20), W / 2, H / 2 + 96, cGris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    -- en-tete
    draw.SimpleText("POLICE NATIONALE  ·  SUNSET EASYRP", Police("SemiBold", 22), 36, 40, cGris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Carte de police", Police("Bold", 36), 34, 78, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    Cocarde(W - 64, 64, 28)

    -- photo de profil Steam dans un anneau orange (initiales si l'avatar n'est pas disponible)
    local sNom = NomRP(p)
    local mx, my, mr = 96, 190, 58
    Rond(mx, my, mr, cOrange)
    Rond(mx, my, mr - 5, cFond)
    Rond(mx, my, mr - 10, cRose)
    if not PhotoRonde(p, mx, my, mr - 10) then
        draw.SimpleText(Initiales(sNom), Police("Bold", 50), mx, my, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- identite
    local tx = 182
    local iLarg = W - tx - 36
    draw.SimpleText("TITULAIRE", Police("SemiBold", 20), tx, 146, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local sN, fN = TexteAjuste(sNom, "Bold", { 38, 32, 28 }, iLarg)
    draw.SimpleText(sN, fN, tx, 178, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- grade + echelon (un point par grade de la table, allumes jusqu'au grade actuel)
    local sGrade, iRang, iMax = Grade(p)
    local fLabel = Police("SemiBold", 20)
    draw.SimpleText("GRADE", fLabel, tx, 218, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if iMax > 0 then
        surface.SetFont(fLabel)
        local px = tx + surface.GetTextSize("GRADE") + 18
        for i = 1, iMax do
            Rond(px + (i - 1) * 17, 218, 5, i <= iRang and cJaune or cPoint)
        end
    end
    local sG, fG = TexteAjuste(sGrade or "Sans grade", "Bold", { 30, 26, 22 }, iLarg)
    draw.SimpleText(sG, fG, tx, 248, cJaune, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- bas : unite (pastille orange) et matricule
    local py, ph = 292, 58
    local pw = 290
    draw.RoundedBox(ph / 2, 36, py, pw, ph, cOrange)
    Ecusson(36 + 34, py + ph / 2, 30, cTexte)
    Ecusson(36 + 34, py + ph / 2 - 1, 18, cOrange)
    local sU, fU = TexteAjuste(string.upper(Unite(p)), "Bold", { 28, 24, 20 }, pw - 80)
    draw.SimpleText(sU, fU, 36 + 58, py + ph / 2, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local mx2 = 36 + pw + 16
    local pw2 = W - 36 - mx2
    draw.RoundedBox(ph / 2, mx2, py, pw2, ph, cVide)
    draw.SimpleText("N°", Police("SemiBold", 18), mx2 + 22, py + ph / 2, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(Matricule(p), Police("Bold", 24), mx2 + pw2 - 22, py + ph / 2, cTexte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

-- Pose la carte dans l'espace : centre, normale du RECTO, axe "droite" du recto,
-- largeur en unites. Recto si la camera est du cote de la normale, sinon verso.
function SunsetCartePolice:CarteDansLEspace(p, vCentre, vNormale, vDroite, fLargeur)
    local bDos = (EyePos() - vCentre):Dot(vNormale) < 0
    if bDos then vDroite, vNormale = -vDroite, -vNormale end
    local fEch = fLargeur / W
    local vBas = vDroite:Cross(vNormale)
    local vOrigine = vCentre - vDroite * (W / 2 * fEch) - vBas * (H / 2 * fEch)
    local mFond = FondRT(bDos) -- prepare AVANT le cam.Start3D2D
    cam.Start3D2D(vOrigine, vDroite:AngleEx(vNormale), fEch)
        self:DessinerCarte(p, bDos, mFond)
    cam.End3D2D()
end

-- ---------------------------------------------------------------------------
-- La carte dans la main des autres joueurs (et de soi en vue a la 3e personne)
-- ---------------------------------------------------------------------------
local CLASSE = "weapon_sunseteasy_carte_police"
local cvDecalage = CreateClientConVar("cartepolice_main", "4.5 -4 3.4", true, false,
    "Position de la carte de police dans la main des joueurs : avant droite haut (unites)")
local sDecalage, fDecA, fDecD, fDecH

local function CarteEnMain(p)
    local iOs = p:LookupBone("ValveBiped.Bip01_R_Hand")
    if not iOs then return end
    local vMain = p:GetBonePosition(iOs)
    if not vMain then return end

    -- tournee dans le sens du regard du joueur, toujours verticale, lisible par
    -- celui qui est en face : la "droite" du dessin est la gauche du porteur
    local aVue = Angle(0, p:EyeAngles().y, 0)
    local vAvant, vDroiteJ, vHaut = aVue:Forward(), aVue:Right(), aVue:Up()
    -- SUNSET PERF 28/10/2026 : reglage relu seulement s'il change (string.Explode = une table par image)
    local s = cvDecalage:GetString()
    if s ~= sDecalage then
        local t = string.Explode(" ", s)
        sDecalage, fDecA, fDecD, fDecH = s, tonumber(t[1]) or 4.5, tonumber(t[2]) or -4, tonumber(t[3]) or 3.4
    end
    local fA, fD, fH = fDecA, fDecD, fDecH
    local vCentre = vMain + vAvant * fA + vDroiteJ * fD + vHaut * fH
    SunsetCartePolice:CarteDansLEspace(p, vCentre, vAvant, -vDroiteJ, 7.2)
end

-- Apres toute la scene : un 3D2D n'ecrit pas la profondeur, les accessoires
-- dessines apres le joueur passeraient devant la carte
-- SUNSET PERF 28/10/2026 : 202 Ko/s de dechets a la capture joueur du 28/10 alors que personne
-- ne sortait sa carte : player.GetAll() (une table) et GetPos() (un Vector) pour chaque joueur
-- proche, a chaque image. Meme test, dans un autre ordre (tous sans effet de bord) : l'arme en
-- main d'abord, la distance en dernier, et player.Iterator() (liste gardee par GMod, meme ordre).
hook.Add("PostDrawTranslucentRenderables", "SunsetCartePolice:Carte", function(bProfondeur, bCiel)
    if bProfondeur or bCiel then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local vMoi
    for _, p in player.Iterator() do
        local w = p:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == CLASSE
            and p:Alive() and not p:GetNoDraw() and not p:IsDormant()
            and (p ~= ply or ply:ShouldDrawLocalPlayer()) then
            vMoi = vMoi or ply:GetPos()
            if p:GetPos():DistToSqr(vMoi) < 600 * 600 then CarteEnMain(p) end
        end
    end
end)

-- Vue subjective : appele par l'arme (PostDrawViewModel) avec la matrice de l'os
-- de la trousse du medkit, masquee
local cvVM = CreateClientConVar("cartepolice_vm", "0 0 0 8", true, false,
    "Carte de police en vue subjective : decalage x y z (repere de l'os) et largeur")
local sVM, tVM

function SunsetCartePolice:CarteVueSubjective(p, mOs)
    local vPos = mOs:GetTranslation()
    local aOs = mOs:GetAngles()
    local s = cvVM:GetString()
    if s ~= sVM then
        local t = string.Explode(" ", s)
        sVM, tVM = s, { tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0, tonumber(t[4]) or 8 }
    end
    local dx, dy, dz, fL = tVM[1], tVM[2], tVM[3], tVM[4]
    local vCentre = LocalToWorld(Vector(-0.71 + dx, 0.25 + dy, dz), angle_zero, vPos, aOs)
    local vN = aOs:Up()
    local vOeil = EyePos()
    if vN:Dot(vOeil - vCentre) < 0 then vN = -vN end
    local vDroiteEcran = EyeAngles():Right()
    local vD = vDroiteEcran - vN * vDroiteEcran:Dot(vN)
    if vD:LengthSqr() < 0.01 then vD = aOs:Forward() end
    vD:Normalize()
    self:CarteDansLEspace(p, vCentre + vN * 2.2, vN, vD, fL)
end

