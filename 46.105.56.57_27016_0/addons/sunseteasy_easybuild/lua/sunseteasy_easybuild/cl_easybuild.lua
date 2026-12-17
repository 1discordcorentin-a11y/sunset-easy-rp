-- oink.industries
-- lua source: addons/sunseteasy_easybuild/lua/sunseteasy_easybuild/cl_easybuild.lua
--[[
    Sunset EasyRP - EASY BUILD : cote client

    - materiaux "etires" des plaques (texture repetee a chaque case)
    - le dessin en cours : 1er coin, apercu en direct, envoi au serveur au 2e coin
    - apercu (fantome, contour, points d'aimant) et texte sous le viseur (style Epure)
]]--

SunsetEB = SunsetEB or {}
local EB = SunsetEB

local NET_POSER, NET_RESULTAT, NET_CLIC = 1, 2, 3
local MAT_PLAQUE = "hunter/myplastic"

-- ---------------------------------------------------------------------------
-- Materiaux : copie du materiau avec la texture repetee a chaque case
-- ---------------------------------------------------------------------------
local tMateriaux = {}
local tCopier = {
    "$basetexture", "$bumpmap", "$normalmap", "$envmap", "$envmapmask", "$envmaptint",
    "$envmapcontrast", "$envmapsaturation", "$basealphaenvmapmask", "$normalmapalphaenvmapmask",
    "$phong", "$phongexponent", "$phongboost", "$phongfresnelranges", "$phongexponenttexture",
    "$halflambert", "$selfillum", "$translucent", "$alphatest", "$alphatestreference", "$alpha",
    "$color", "$color2", "$nocull", "$vertexcolor", "$vertexalpha", "$additive",
    "$rimlight", "$rimlightexponent", "$rimlightboost", "$surfaceprop",
}

function EB.MateriauEtire(sMat, sx, sy)
    if not sMat or sMat == "" then sMat = MAT_PLAQUE end
    -- plate2x2 : u suit la longueur (Y), v la largeur (X) ; 2 repetitions sur le modele
    local su, sv = math.Round(sy / EB.BASE, 2), math.Round(sx / EB.BASE, 2)
    local sCle = sMat .. "|" .. su .. "|" .. sv
    local mat = tMateriaux[sCle]
    if mat then return mat end

    local src = Material(sMat)
    if not src or src:IsError() then src = Material(MAT_PLAQUE) end
    local sShader = string.lower(src:GetShader() or "")
    sShader = string.find(sShader, "unlit", 1, true) and "UnlitGeneric" or "VertexLitGeneric"

    local t = { ["$model"] = "1" }
    for _, k in ipairs(tCopier) do
        local v = src:GetString(k)
        if v and v ~= "" then t[k] = v end
    end
    if not t["$basetexture"] then t["$basetexture"] = "hunter/myplastic" end
    local sTransfo = string.format("center 0 0 scale %s %s rotate 0 translate 0 0", su, sv)
    t["$basetexturetransform"] = sTransfo
    if t["$bumpmap"] or t["$normalmap"] then t["$bumptransform"] = sTransfo end

    mat = CreateMaterial("sunset_eb_" .. util.CRC(sCle), sShader, t)
    tMateriaux[sCle] = mat
    return mat
end

-- ---------------------------------------------------------------------------
-- Le dessin en cours
-- ---------------------------------------------------------------------------
EB.Etat = nil      -- { A, psi, theta } apres le 1er coin
EB.Res = nil       -- derniere plaque calculee (ce que montre l'apercu)
EB.Vise = nil      -- dernier point vise
EB.Attente = nil   -- envoi au serveur en cours (jusqu'a cette heure)

local cvForme, cvDiag, cvGrille, cvAimant
-- forme, 45 degres, arrondi des tailles, aimant actif (case cochee et Alt pas tenu)
local function Reglages()
    cvForme = cvForme or GetConVar("sunset_easybuild_forme")
    cvDiag = cvDiag or GetConVar("sunset_easybuild_diag")
    cvGrille = cvGrille or GetConVar("sunset_easybuild_grille")
    cvAimant = cvAimant or GetConVar("sunset_easybuild_aimant")
    local iForme = cvForme and math.Clamp(cvForme:GetInt(), 1, 3) or EB.MUR
    local ply = LocalPlayer()
    local bAimant = (not cvAimant or cvAimant:GetBool()) and not (IsValid(ply) and ply:KeyDown(IN_WALK))
    return iForme, cvDiag and cvDiag:GetBool() or false, cvGrille and math.max(cvGrille:GetFloat(), 0) or 0, bAimant
end
EB.Reglages = Reglages

function EB.OutilActif(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    local wep = ply:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == "gmod_tool" and wep.GetMode and wep:GetMode() == "sunset_easybuild"
end

local function Erreur(s)
    notification.AddLegacy(s, NOTIFY_ERROR, 3)
    surface.PlaySound("buttons/button10.wav")
end

-- La plaque de l'apercu, avec les memes refus que le serveur (map traversee, joueur coince) :
-- vert = elle sera creee.
function EB.CalculerApercu(ply, vise, iForme, bDiag, nGrille)
    local res = EB.Calculer(EB.Etat, vise, iForme, bDiag, ply:KeyDown(IN_SPEED), nGrille)
    if res.ok then
        local sObstacle = EB.Obstacle(ply, res.pos, res.ang, res.sx, res.sy, vise.S, res.A)
        if sObstacle then res.ok, res.raison = false, sObstacle end
    end
    return res
end

-- 1 = clic gauche, 2 = clic droit, 3 = R
function EB.Action(iBouton)
    local ply = LocalPlayer()
    local iForme, bDiag, nGrille, bAimant = Reglages()

    if iBouton == 2 then
        RunConsoleCommand("sunset_easybuild_forme", tostring(iForme % 3 + 1))
        surface.PlaySound("buttons/lightswitch2.wav")
        return
    end

    if iBouton == 3 then
        if EB.Etat then
            EB.Etat, EB.Res = nil, nil
            surface.PlaySound("buttons/button16.wav")
        else
            RunConsoleCommand("sunset_easybuild_diag", bDiag and "0" or "1")
            surface.PlaySound("buttons/lightswitch2.wav")
        end
        return
    end

    if EB.Attente and EB.Attente > CurTime() then return end
    local bOk, sRaison = EB.PeutUtiliser(ply)
    if not bOk then return Erreur(sRaison or EB.MSG_RESERVE) end

    if not EB.Etat then
        local vise = EB.Vise or EB.Viser(ply, nGrille, not bAimant)
        if not vise.H then return Erreur("Vise une surface pour poser le 1er coin.") end
        EB.Etat = EB.NouvelEtat(vise, ply, bDiag)
        surface.PlaySound("buttons/lightswitch2.wav")
        return
    end

    -- Validation : on envoie exactement ce que montre l'apercu, quel que soit l'endroit vise
    -- (dans le vide, sur un joueur, sur le prop d'un autre...) tant qu'il est vert ou orange
    local res = EB.Res or EB.CalculerApercu(ply, EB.Viser(ply, nGrille, not bAimant), iForme, bDiag, nGrille)
    if not res.ok then return Erreur(res.raison or "Impossible ici.") end

    net.Start("sunset_easybuild")
    net.WriteUInt(NET_POSER, 3)
    net.WriteFloat(res.pos.x) net.WriteFloat(res.pos.y) net.WriteFloat(res.pos.z)
    net.WriteFloat(res.ang.p) net.WriteFloat(res.ang.y) net.WriteFloat(res.ang.r)
    net.WriteFloat(res.sx) net.WriteFloat(res.sy)
    net.WriteFloat(res.A.x) net.WriteFloat(res.A.y) net.WriteFloat(res.A.z)
    net.SendToServer()
    EB.Attente = CurTime() + 2
end

net.Receive("sunset_easybuild", function()
    local iType = net.ReadUInt(3)
    if iType == NET_RESULTAT then
        local bOk = net.ReadBool()
        EB.Attente = nil
        if bOk then
            EB.Etat, EB.Res = nil, nil
            surface.PlaySound("buttons/button14.wav")
        else
            surface.PlaySound("buttons/button10.wav")
        end
    elseif iType == NET_CLIC then
        -- solo : KeyPress n'existe que cote serveur, il nous renvoie les clics
        EB.Action(net.ReadUInt(2))
    end
end)

-- Les clics sont pris ici, et plus par le toolgun : celui-ci n'appelle le tool que si son rayon
-- touche quelque chose (et que CanTool accepte ce qui est vise), alors qu'on doit pouvoir
-- valider en visant le vide. On ecoute les vraies touches de tir (KeyPress) et pas les binds :
-- le clic qui choisit une arme dans la roue des armes est mange par celle-ci et n'arrive
-- jamais ici (avec PlayerBindPress on le volait, et on ne pouvait plus changer d'arme).
-- Le toolgun recoit aussi le clic, mais nos TOOL:LeftClick etc. ne font rien.
local tBoutons = { [IN_ATTACK] = 1, [IN_ATTACK2] = 2, [IN_RELOAD] = 3 }
hook.Add("KeyPress", "SunsetEB.Clics", function(ply, iTouche)
    local iBouton = tBoutons[iTouche]
    if not iBouton or not IsFirstTimePredicted() or ply ~= LocalPlayer() or not EB.OutilActif(ply) then return end
    EB.Action(iBouton)
end)

-- ---------------------------------------------------------------------------
-- Apercu
-- ---------------------------------------------------------------------------
local matFantome = Material("models/debug/debugwhite")
local matPoint = Material("sprites/sent_ball")
local cVert, cAmbre, cRouge = Color(46, 230, 168), Color(255, 177, 85), Color(255, 93, 108)
local cPoint, cAimant, cBlanc = Color(255, 255, 255, 140), Color(255, 213, 138), Color(255, 255, 255)

local csFantome
local function Fantome()
    if not IsValid(csFantome) then
        csFantome = ClientsideModel(EB.MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(csFantome) then return end
        csFantome:SetNoDraw(true)
        csFantome:DrawShadow(false)
    end
    return csFantome
end

local function CouleurRes(res)
    if not res.ok then return cRouge end
    return res.max and cAmbre or cVert
end

local function DessinerPlaque(res)
    local cs = Fantome()
    local c = CouleurRes(res)
    if cs then
        local m = Matrix()
        m:Scale(Vector(res.dx / EB.BASE, res.dy / EB.BASE, 1))
        cs:EnableMatrix("RenderMultiply", m)
        cs:SetPos(res.pos)
        cs:SetAngles(res.ang)
        render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
        render.SetBlend(0.45)
        render.MaterialOverride(matFantome)
        cs:DrawModel()
        render.MaterialOverride()
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
    end
    local co = res.coins
    for i = 1, 4 do render.DrawLine(co[i], co[i % 4 + 1], c, false) end
    render.SetMaterial(matPoint)
    render.DrawSprite(res.A, 6, 6, cBlanc)
end

local function DessinerAimants(vise, bAimant)
    if not bAimant then return end
    local pCentre = vise.H or (vise.S + vise.v * 200)
    render.SetMaterial(matPoint)
    for _, ent in ipairs(ents.FindInSphere(pCentre, 220)) do
        if ent:GetClass() == EB.CLASSE then
            for _, p in ipairs((EB.Points(ent))) do
                render.DrawSprite(p, 3, 3, cPoint)
            end
        end
    end
    if vise.aimant then
        cam.IgnoreZ(true)
        render.DrawSprite(vise.H, 9, 9, cAimant)
        cam.IgnoreZ(false)
    end
end

hook.Add("PostDrawTranslucentRenderables", "SunsetEB.Apercu", function(bProfondeur, bCiel)
    if bProfondeur or bCiel then return end
    local ply = LocalPlayer()
    if not EB.OutilActif(ply) or not EB.PeutUtiliser(ply) then
        EB.Etat, EB.Res, EB.Vise = nil, nil, nil
        return
    end

    local iForme, bDiag, nGrille, bAimant = Reglages()
    local vise = EB.Viser(ply, nGrille, not bAimant)
    EB.Vise = vise

    if EB.Etat then
        EB.Res = EB.CalculerApercu(ply, vise, iForme, bDiag, nGrille)
        if EB.Res.pos then DessinerPlaque(EB.Res) end
    else
        EB.Res = nil  -- rien avant le 1er clic, a part les points d'aimant
    end
    DessinerAimants(vise, bAimant)
end)

-- ---------------------------------------------------------------------------
-- Texte sous le viseur (style Epure, repli simple si la lib n'est pas la)
-- ---------------------------------------------------------------------------
local function Cases(n)
    local s = string.format("%.1f", n / EB.CASE)
    s = string.gsub(s, "%.0$", "")
    return (string.gsub(s, "%.", ","))
end

local function Metres(n)
    return (string.gsub(string.format("%.1f", n * 0.01905), "%.", ","))
end

local function Ecrire(s, iTaille, x, y, c)
    local E = Sunset and Sunset.Epure
    if E and E.Texte and Sunset.CreateFont then
        local _, h = E.Texte(s, Sunset:CreateFont("Bold", iTaille), x, y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        return h
    end
    draw.SimpleTextOutlined(s, iTaille >= 18 and "DermaLarge" or "DermaDefaultBold", x, y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 200))
    return iTaille >= 18 and 30 or 16
end

function EB.DessinerHUD()
    local ply = LocalPlayer()
    if not EB.OutilActif(ply) then return end
    local E = Sunset and Sunset.Epure
    local cTexte = E and E.cTexte or cBlanc
    local cGris = E and E.cGris or Color(204, 209, 232)
    local U = (E and E.U) or function(v) return math.Round(v / 1920 * ScrW()) end

    local iForme, bDiag, _, bAimant = Reglages()
    local sForme = EB.NomsFormes[iForme]
    if bDiag then sForme = sForme .. " à 45°" end
    if not bAimant then sForme = sForme .. "  ·  sans aimant" end

    local x, y = ScrW() / 2, ScrH() / 2 + U(34)
    local res, vise = EB.Res, EB.Vise

    local bOk, sRaison = EB.PeutUtiliser(ply)
    if not bOk then
        Ecrire(sRaison or EB.MSG_RESERVE, 15, x, y, cGris)
        return
    end

    if not EB.Etat or not res then
        y = y + Ecrire(sForme .. "  ·  vise le 1er coin", 15, x, y, cTexte) + U(3)
        if vise and vise.aimant then Ecrire("Aimanté", 13, x, y, cVert) end
        return
    end

    if res.pos then
        y = y + Ecrire(Cases(res.sx) .. " × " .. Cases(res.sy) .. " cases", 20, x, y, CouleurRes(res)) + U(2)
        local s = Metres(res.sx) .. " × " .. Metres(res.sy) .. " m  ·  " .. sForme
        if iForme == EB.MUR and ply:KeyDown(IN_SPEED) then s = s .. "  ·  direction bloquée" end
        y = y + Ecrire(s, 13, x, y, cGris) + U(3)
    end
    if not res.ok then
        Ecrire(res.raison or "Impossible ici", 13, x, y, cRouge)
    elseif res.max then
        Ecrire("Taille max : " .. Cases(EB.Config.TailleMax) .. " cases", 13, x, y, cAmbre)
    elseif res.aimant then
        Ecrire("Aimanté", 13, x, y, cVert)
    end
end

