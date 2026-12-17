-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/sunseteasy_ppa/cl_carte.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Client : la carte du permis (arme "weapon_sunseteasy_ppa_carte")

      - SunsetPPA:DessinerCarte(p, bDos) : dessine la carte en 2D (600 x 378),
        a utiliser dans un cam.Start3D2D. Theme Sunset : fond bleu nuit, guilloche,
        sceau holographique, photo de profil Steam ronde, nom RP, puces LEGER / LOURD ;
      - en main pour les AUTRES joueurs : carte tendue devant la main droite,
        toujours verticale, recto vers ceux qui sont devant, verso derriere ;
        dessinee apres toute la scene (sinon les accessoires passent devant) ;
      - en vue subjective : dessinee a la place de la trousse du viewmodel du
        medkit de GMod (la main du joueur la tient), cf. l'arme.
    Un cam.Start3D2D se voit des DEUX cotes et n'ecrit pas la profondeur : on ne
    dessine qu'une face, celle qui est tournee vers la camera.
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config

SunsetPPA.CarteW, SunsetPPA.CarteH = 600, 378
local W, H = SunsetPPA.CarteW, SunsetPPA.CarteH

-- ---------------------------------------------------------------------------
-- Icones (fichiers livres par l'addon : materials/sunseteasy_ppa/)
-- ---------------------------------------------------------------------------
local tIcones = {}
local function Icone(sPermis)
    if tIcones[sPermis] == nil then
        local m = Material("sunseteasy_ppa/nom_" .. sPermis .. ".png", "smooth mips")
        tIcones[sPermis] = (m and not m:IsError()) and m or false
    end
    return tIcones[sPermis] or nil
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

timer.Create("SunsetPPA:Avatars", 30, 0, function()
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

-- Photo ronde : le disque n'ecrit que le stencil (comparaison NEVER), puis
-- l'avatar n'est peint que dedans (meme technique que Sunset:CercleAvatar)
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
        s = "SunsetPPA_Carte_" .. sCle
        surface.CreateFont(s, { font = "Montserrat " .. sGraisse, size = iTaille, weight = 600, extended = true })
    end
    tPolices[sCle] = s
    return s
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
local tHolo = { Color(255, 177, 85), Color(255, 77, 109), Color(122, 92, 255), Color(46, 230, 168), Color(255, 194, 75) }

local function Maj(s)
    s = string.upper(s or "")
    for a, b in pairs({ ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î" }) do
        s = string.gsub(s, a, b)
    end
    return s
end

local function NomRP(p)
    local s = p.getDarkRPVar and p:getDarkRPVar("rpname")
    if not s or s == "" then s = p:Nick() end
    return s
end

local function Initiales(s)
    local t = {}
    for mot in string.gmatch(s, "[^%s%-_]+") do
        t[#t + 1] = mot:sub(1, 1)
        if #t == 2 then break end
    end
    return string.upper(table.concat(t))
end

local function Tronquer(s, sPolice, iMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= iMax then return s end
    while #s > 1 and surface.GetTextSize(s .. "…") > iMax do s = s:sub(1, -2) end
    return s .. "…"
end

-- Sceau holographique : anneaux de couleurs qui tournent lentement
-- SUNSET PERF 28/10/2026 : un seul polygone reutilise (220 tables neuves par carte et par image avant)
local tSegment = { {}, {}, {}, {} }
local function Sceau(x, y, r)
    local t = CurTime() * 0.6
    draw.NoTexture()
    local p1, p2, p3, p4 = tSegment[1], tSegment[2], tSegment[3], tSegment[4]
    for i = 1, 20 do
        local a0 = t + (i - 1) / 20 * math.pi * 2
        local a1 = t + i / 20 * math.pi * 2
        local c = tHolo[(i % #tHolo) + 1]
        surface.SetDrawColor(c.r, c.g, c.b, 150)
        for k = 1, 2 do
            local rr = (k == 1) and r or r - 9
            p1.x, p1.y = x + math.cos(a0) * rr, y + math.sin(a0) * rr
            p2.x, p2.y = x + math.cos(a1) * rr, y + math.sin(a1) * rr
            p3.x, p3.y = x + math.cos(a1) * (rr - 4), y + math.sin(a1) * (rr - 4)
            p4.x, p4.y = x + math.cos(a0) * (rr - 4), y + math.sin(a0) * (rr - 4)
            surface.DrawPoly(tSegment)
        end
    end
end

-- Guilloche : cercles concentriques tres fins, coupes aux bords de la carte
-- (pas de decoupe possible en 3D2D : on ne trace que les segments dedans)
local function Guilloche(x, y, rMin, rMax, n)
    surface.SetDrawColor(255, 255, 255, 10)
    local m = 10
    for i = 0, n do
        local r = Lerp(i / n, rMin, rMax)
        local px, py
        for k = 0, 40 do
            local a = k / 40 * math.pi * 2
            local qx, qy = x + math.cos(a) * r, y + math.sin(a) * r
            local bDedans = qx > m and qx < W - m and qy > m and qy < H - m
            if px and bDedans then surface.DrawLine(px, py, qx, qy) end
            if bDedans then px, py = qx, qy else px = nil end
        end
    end
end

-- Puce de categorie (LEGER / LOURD)
local function Puce(x, y, w, h, sPermis, bObtenu)
    if bObtenu then
        draw.RoundedBox(h / 2, x, y, w, h, cOrange)
    else
        draw.RoundedBox(h / 2, x, y, w, h, cVide)
    end
    local m = Icone(sPermis)
    local iIco = h - 14
    if m then
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, bObtenu and 255 or 60)
        surface.DrawTexturedRect(x + 16, y + 7, iIco, iIco)
    end
    local tP = C.Permis[sPermis] or {}
    local sNom = Maj(string.Trim((string.gsub(tP.Nom or sPermis, "^PPA", ""))))
    draw.SimpleText(sNom, Police("Bold", 30), x + 24 + iIco, y + h / 2, bObtenu and cTexte or cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if not bObtenu then
        draw.SimpleText("—", Police("Bold", 30), x + w - 22, y + h / 2, cGris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

-- SUNSET PERF 24/09/2026 : fond FIXE de la carte (cadre + guilloche, ~400 a 550
-- DrawLine) extrait pour etre dessine une seule fois dans une render target.
-- Le sceau, anime (il tourne), reste dessine a chaque image par-dessus.
local function FondFixe(bDos)
    draw.RoundedBox(28, 0, 0, W, H, cFond)
    draw.RoundedBox(22, 6, 6, W - 12, H - 12, cFond2)     -- liseré interieur (tout le tour)
    draw.RoundedBox(20, 8, 8, W - 16, H - 16, cFond)
    if bDos then
        Guilloche(W / 2, H / 2, 40, 300, 16)
    else
        Guilloche(W - 40, H + 10, 60, 360, 16)
    end
end

-- SUNSET PERF 24/09/2026 : une render target par face (recto / verso), remplie
-- au 1er affichage puis rafraichie toutes les 10 s seulement tant que la carte
-- est affichee (filet si le pilote perd le contenu de la RT, ex. alt-tab).
-- Fond vide = couleur du cadre en alpha 0 et alpha cumule en "over" : les coins
-- arrondis gardent le meme anticrenelage que le dessin direct.
local tFondRT = {}
local function FondRT(bDos)
    local sCle = bDos and "verso" or "recto"
    local t = tFondRT[sCle]
    local fNow = RealTime()
    if t and fNow < t.fProchain then return t.mat end

    if not t then
        local rt = GetRenderTargetEx("sunsetppa_carte_" .. sCle .. "_v1", W, H,
            RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
        if not rt then return nil end
        local mat = CreateMaterial("sunsetppa_carte_" .. sCle .. "_v1", "UnlitGeneric", {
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

-- SUNSET PERF 24/09/2026 : mFond (optionnel) = materiau de la render target du
-- fond ; sans lui (appel externe), le fond est dessine en direct comme avant.
function SunsetPPA:DessinerCarte(p, bDos, mFond)
    if mFond then
        surface.SetMaterial(mFond)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, W, H)
    else
        FondFixe(bDos)
    end

    if bDos then
        Sceau(W / 2, H / 2 - 30, 44)
        draw.SimpleText("SUNSET EASYRP", Police("Bold", 46), W / 2, H / 2 + 50, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Permis de port d'arme  ·  document personnel", Police("Medium", 20), W / 2, H / 2 + 92, cGris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    -- (guilloche du recto : dans FondFixe / la render target -- SUNSET PERF 24/09/2026)

    -- en-tete
    draw.SimpleText("PRÉFECTURE DE SUNSET EASYRP", Police("SemiBold", 22), 36, 40, cGris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Permis de port d'arme", Police("Bold", 36), 34, 78, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    Sceau(W - 64, 64, 32)

    -- monogramme du titulaire
    local sNom = NomRP(p)
    local mx, my, mr = 96, 190, 58
    -- photo de profil Steam dans un anneau orange (initiales si l'avatar n'est pas disponible)
    draw.RoundedBox(mr, mx - mr, my - mr, mr * 2, mr * 2, cOrange)
    draw.RoundedBox(mr - 5, mx - mr + 5, my - mr + 5, mr * 2 - 10, mr * 2 - 10, cFond)
    draw.RoundedBox(mr - 10, mx - mr + 10, my - mr + 10, mr * 2 - 20, mr * 2 - 20, cRose)
    if not PhotoRonde(p, mx, my, mr - 10) then
        draw.SimpleText(Initiales(sNom), Police("Bold", 50), mx, my, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- identite
    local tx = 182
    draw.SimpleText("TITULAIRE", Police("SemiBold", 20), tx, 146, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local sPoliceNom = Police("Bold", 38)
    draw.SimpleText(Tronquer(sNom, sPoliceNom, W - tx - 36), sPoliceNom, tx, 178, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("N° DU PERMIS", Police("SemiBold", 20), tx, 218, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local iNum = (p.AccountID and p:AccountID() or 0) % 1000000
    draw.SimpleText(("PPA-%06d"):format(iNum), Police("Bold", 28), tx, 246, cJaune, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    -- validite : le permis n'est jamais sauvegarde
    draw.SimpleText("VALIDITÉ", Police("SemiBold", 20), W - 36, 218, cGris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Cette session", Police("Bold", 24), W - 36, 246, cTexte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- categories
    local py, ph = 292, 58
    local pw = (W - 36 * 2 - 16) / 2
    Puce(36, py, pw, ph, "leger", p:GetNWBool("SunsetPPA:leger", false))
    Puce(36 + pw + 16, py, pw, ph, "lourd", p:GetNWBool("SunsetPPA:lourd", false))
end

-- Pose la carte dans l'espace : centre, normale du RECTO, axe "droite" du recto,
-- largeur en unites. Une seule face est dessinee : le recto si la camera est du
-- cote de la normale, sinon le verso (vu de derriere, donc droite et normale inversees).
function SunsetPPA:CarteDansLEspace(p, vCentre, vNormale, vDroite, fLargeur)
    local bDos = (EyePos() - vCentre):Dot(vNormale) < 0
    if bDos then vDroite, vNormale = -vDroite, -vNormale end
    local fEch = fLargeur / W
    local vBas = vDroite:Cross(vNormale)                 -- axe y du dessin (vers le bas)
    local vOrigine = vCentre - vDroite * (W / 2 * fEch) - vBas * (H / 2 * fEch)
    local mFond = FondRT(bDos) -- SUNSET PERF 24/09/2026 : prepare AVANT le cam.Start3D2D
    cam.Start3D2D(vOrigine, vDroite:AngleEx(vNormale), fEch)
        self:DessinerCarte(p, bDos, mFond)
    cam.End3D2D()
end

-- ---------------------------------------------------------------------------
-- La carte dans la main des autres joueurs (et de soi en vue a la 3e personne)
-- ---------------------------------------------------------------------------
local CLASSE = "weapon_sunseteasy_ppa_carte"
local cvDecalage = CreateClientConVar("ppa_carte_main", "4.5 -4 3.4", true, false,
    "Position de la carte dans la main des joueurs : avant droite haut (unites)")
local sDecalage, fDecA, fDecD, fDecH

local function CarteEnMain(p)
    local iOs = p:LookupBone("ValveBiped.Bip01_R_Hand")
    if not iOs then return end
    local vMain = p:GetBonePosition(iOs)
    if not vMain then return end

    -- carte tournee dans le sens du regard du joueur, TOUJOURS verticale (viser
    -- en haut ou en bas ne l'incline pas), lisible par celui qui est en face :
    -- la "droite" du dessin est la gauche du porteur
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
    SunsetPPA:CarteDansLEspace(p, vCentre, vAvant, -vDroiteJ, 7.2)
end

-- Dessinee APRES toute la scene (et pas dans PostPlayerDraw) : un 3D2D n'ecrit
-- pas la profondeur, donc tout ce qui etait dessine apres le joueur (accessoires
-- de l'Ashop : echarpe, chapeau...) passait devant la carte. Ici la carte teste
-- la profondeur contre tout ce qui est deja la : les doigts restent devant.
-- SUNSET PERF 28/10/2026 : 202 Ko/s de dechets a la capture joueur du 28/10 alors que personne
-- ne sortait sa carte : player.GetAll() (une table) et GetPos() (un Vector) pour chaque joueur
-- proche, a chaque image. Meme test, dans un autre ordre (tous sans effet de bord) : l'arme en
-- main d'abord, la distance en dernier, et player.Iterator() (liste gardee par GMod, meme ordre).
hook.Add("PostDrawTranslucentRenderables", "SunsetPPA:Carte", function(bProfondeur, bCiel)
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
-- de la trousse du medkit, masquee.
local cvVM = CreateClientConVar("ppa_carte_vm", "0 0 0 8", true, false,
    "Carte en vue subjective : decalage x y z (repere de l'os) et largeur")
local sVM, tVM

function SunsetPPA:CarteVueSubjective(p, mOs)
    local vPos = mOs:GetTranslation()
    local aOs = mOs:GetAngles()
    local s = cvVM:GetString()
    if s ~= sVM then
        local t = string.Explode(" ", s)
        sVM, tVM = s, { tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0, tonumber(t[4]) or 8 }
    end
    local dx, dy, dz, fL = tVM[1], tVM[2], tVM[3], tVM[4]
    -- centre de la trousse dans le repere de son os (mesure dans c_medkit.mdl) + reglage
    local vCentre = LocalToWorld(Vector(-0.71 + dx, 0.25 + dy, dz), angle_zero, vPos, aOs)
    -- la trousse est a plat dans le plan XY de son os : on garde ce plan, face a la camera
    local vN = aOs:Up()
    local vOeil = EyePos()
    if vN:Dot(vOeil - vCentre) < 0 then vN = -vN end
    -- la "droite" du dessin : l'axe du plan le plus proche de la droite de l'ecran
    local vDroiteEcran = EyeAngles():Right()
    local vD = vDroiteEcran - vN * vDroiteEcran:Dot(vN)
    if vD:LengthSqr() < 0.01 then vD = aOs:Forward() end
    vD:Normalize()
    -- devant la face de la trousse (epaisseur 1,84 de chaque cote) : elle ecrit peut-etre
    -- encore la profondeur meme invisible
    self:CarteDansLEspace(p, vCentre + vN * 2.2, vN, vD, fL)
end

