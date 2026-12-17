-- oink.industries
-- lua source: addons/sunseteasy_tags/lua/sunseteasy_tags/cl_tags.lua
--[[
    SunsetEasyRP - Tags : client (rendu, touche, grille de choix)

    Rendu : un quad texture pose sur la surface (pas un decal du moteur) :
    aucune limite de decals, aucun souci d'orientation, visible par les
    joueurs qui arrivent apres. Eclairage approche par render.GetLightColor.

    Reglages joueur (console) :
      cl_sunset_tag_distance    distance d'affichage des tags
      cl_sunset_tag_luminosite  0 = tags en pleine lumiere, 1 = eclaires comme la map
]]--

local T = SunsetTags
local C = T.Config
local NET = T.NET

local cv_distance = CreateClientConVar("cl_sunset_tag_distance", tostring(C.DistanceAffichage), true, false, "Tags : distance d'affichage", 0, 20000)
local cv_lumiere = CreateClientConVar("cl_sunset_tag_luminosite", "1", true, false, "Tags : eclairage (0 = pleine lumiere)", 0, 3)

T.Tags = T.Tags or {}   -- [id] = tag
T.Ordre = T.Ordre or {} -- du plus ancien au plus recent (ordre de dessin)
T.Selection = T.Selection or cookie.GetString("sunset_tag_sel", "")

--[[----------------------------------------------------------------------
    Materiaux : un par sticker. Les VTF des stickers sont stockes retournes
    verticalement (pour les decals des armes) : on les remet a l'endroit par
    les coordonnees de texture (haut de l'image = v 1), dans le monde comme
    dans la grille.
------------------------------------------------------------------------]]
local mats = {}

local function Mat(id)
    local m = mats[id]
    if m then return m end

    -- catalogue TFA pas encore charge : on reessaiera
    local def = T.Sticker(id)
    if not def then return end

    m = CreateMaterial("sunsettag_" .. id, "UnlitGeneric", {
        ["$basetexture"] = def.decal,
        ["$translucent"] = 1,
        ["$vertexcolor"] = 1,
        ["$vertexalpha"] = 1,
        ["$nocull"] = 1
    })

    mats[id] = m
    return m
end

--[[----------------------------------------------------------------------
    Messages
------------------------------------------------------------------------]]
local dernierMsg, dernierMsgT = nil, 0

local function Info(ok, text)
    -- le meme refus en boucle ne remplit pas le chat
    if text == dernierMsg and RealTime() - dernierMsgT < 1.5 then return end
    dernierMsg, dernierMsgT = text, RealTime()

    chat.AddText(Color(255, 157, 43), "[Tags] ", ok and Color(235, 238, 245) or Color(255, 93, 108), text)

    if not ok then
        surface.PlaySound("buttons/button10.wav")
    end
end

net.Receive(NET.Msg, function()
    T.AchatAttente = nil
    Info(net.ReadBool(), net.ReadString())
end)

--[[----------------------------------------------------------------------
    Etat du joueur (envoye par le serveur) : tags debloques, delai restant
------------------------------------------------------------------------]]
T.Debloques = T.Debloques or {} -- [id] = true
T.EtatRecu = T.EtatRecu or false
T.FinDelai = T.FinDelai or 0

net.Receive(NET.Etat, function()
    local recu = net.ReadBool()
    local deb = {}

    for _ = 1, net.ReadUInt(12) do
        deb[net.ReadString()] = true
    end

    local reste = net.ReadFloat()

    -- tag tout juste debloque : son de reussite
    if T.EtatRecu then
        for id in pairs(deb) do
            if not T.Debloques[id] then
                surface.PlaySound("garrysmod/content_downloaded.wav")
                break
            end
        end
    end

    T.Debloques, T.EtatRecu = deb, recu
    T.FinDelai = CurTime() + reste
    T.AchatAttente = nil
end)

local function Debloque(id)
    return id ~= nil and T.Debloques[id] == true
end

local function DelaiRestant()
    return math.max(0, (T.FinDelai or 0) - CurTime())
end

local function Suncoins()
    local me = LocalPlayer()
    local v = IsValid(me) and me.GetLocalNWVar and me:GetLocalNWVar("SBuy:SunsetCoins", 0)
    return tonumber(v) or 0
end

local function Nombre(v)
    return string.Replace(string.Comma(math.floor(v)), ",", " ")
end

--[[----------------------------------------------------------------------
    Liste locale
------------------------------------------------------------------------]]
local APPARITION = 0.45

-- tags qui se chevauchent : le plus recent est dessine un peu au-dessus
-- (sinon les deux scintillent)
local function Couche(tag)
    local c = 0

    for _, o in ipairs(T.Ordre) do
        if o.n:Dot(tag.n) > 0.9 and o.pos:DistToSqr(tag.pos) < ((o.t + tag.t) * 0.71) ^ 2 then
            c = math.max(c, o.couche + 1)
        end
    end

    return math.min(c, 12)
end

-- petit nuage de peinture a la pose
local function EffetPose(tag)
    local em = ParticleEmitter(tag.pos)
    if not em then return end

    for _ = 1, 14 do
        local p = em:Add("particle/particle_smokegrenade", tag.pos + tag.n * 2 + VectorRand() * tag.t * 0.2)

        if p then
            p:SetVelocity(tag.n * math.Rand(10, 30) + VectorRand() * 12)
            p:SetDieTime(math.Rand(0.5, 0.9))
            p:SetStartAlpha(70)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(3, 6))
            p:SetEndSize(math.Rand(10, 16))
            p:SetRoll(math.Rand(0, 360))
            p:SetAirResistance(60)
            p:SetColor(220, 220, 225)
        end
    end

    em:Finish()
end

local function RetirerLocal(id)
    local tag = T.Tags[id]
    if not tag then return end

    T.Tags[id] = nil

    for i = #T.Ordre, 1, -1 do
        if T.Ordre[i] == tag then
            table.remove(T.Ordre, i)
            break
        end
    end
end

local function AjouterLocal(tag, anim)
    RetirerLocal(tag.id)

    tag.n:Normalize()
    tag.u = tag.u - tag.n * tag.n:Dot(tag.u)
    tag.u:Normalize()
    tag.r = tag.u:Cross(tag.n)
    tag.couche = Couche(tag)

    -- coins (haut-gauche, haut-droite, bas-droite, bas-gauche), vus de face
    local hu, hr = tag.u * (tag.t * 0.5), tag.r * (tag.t * 0.5)
    tag.q = { tag.pos + hu - hr, tag.pos + hu + hr, tag.pos - hu + hr, tag.pos - hu - hr }

    if anim then
        tag.debut = RealTime()
        EffetPose(tag)
    end

    T.Tags[tag.id] = tag
    T.Ordre[#T.Ordre + 1] = tag
end

net.Receive(NET.Ajout, function()
    local anim = net.ReadBool()

    for _ = 1, net.ReadUInt(8) do
        AjouterLocal(T.LireTag(), anim)
    end
end)

net.Receive(NET.Retrait, function()
    for _ = 1, net.ReadUInt(16) do
        RetirerLocal(net.ReadUInt(16))
    end
end)

net.Receive(NET.Vider, function()
    T.Tags = {}
    T.Ordre = {}
end)

local function DemanderListe()
    net.Start(NET.Sync)
    net.SendToServer()
end

hook.Add("InitPostEntity", "SunsetTags_Sync", DemanderListe)

-- rechargement du fichier en cours de partie
if IsValid(LocalPlayer()) then
    DemanderListe()
end

--[[----------------------------------------------------------------------
    Rendu dans le monde : apres le decor et les modeles opaques (les pieds
    d'un joueur debout sur un tag le cachent), avant les vitres et l'eau.
------------------------------------------------------------------------]]
local function Lumiere(tag)
    local k = cv_lumiere:GetFloat()
    if k <= 0 then return 255, 255, 255 end

    -- lumiere lineaire -> ecran : x2 comme les lightmaps du moteur, puis gamma
    local l = render.GetLightColor(tag.pos + tag.n * 4)

    local function canal(v)
        return math.Clamp(((math.max(v, 0) * 2) ^ (1 / 2.2)) * k, 0.06, 1) * 255
    end

    return canal(l.x), canal(l.y), canal(l.z)
end

local vOff = Vector()
local vTmp = Vector()
local UV = { { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } }

local function Dessiner(tag, d, maxD, now)
    if not tag.lumT or now > tag.lumT then
        tag.lr, tag.lg, tag.lb = Lumiere(tag)
        tag.lumT = now + 2 + math.random()
    end

    local alpha, echelle = 1, 1

    if tag.debut then
        local p = (now - tag.debut) / APPARITION

        if p >= 1 then
            tag.debut = nil
        else
            alpha = p
            echelle = 0.8 + 0.2 * math.sin(p * math.pi * 0.5)
        end
    end

    -- s'efface en fondu sur ses 3 dernieres secondes (le serveur le retire ensuite)
    if tag.fin then
        local reste = tag.fin - CurTime()
        if reste <= 0 then return end
        alpha = alpha * math.Clamp(reste / 3, 0, 1)
    end

    -- fondu sur les derniers 15 % de la distance d'affichage
    alpha = alpha * math.Clamp((maxD - d) / (maxD * 0.15), 0, 1)
    if alpha <= 0 then return end

    -- decolle de la surface (plus loin, plus decolle : precision du z-buffer)
    vOff:Set(tag.n)
    vOff:Mul(0.25 + tag.couche * 0.08 + d * 0.0006)

    local r, g, b, a = tag.lr, tag.lg, tag.lb, alpha * 245

    render.SetMaterial(tag.mat)
    mesh.Begin(MATERIAL_QUADS, 1)

    for i = 1, 4 do
        local q = tag.q[i]

        if echelle < 1 then
            vTmp:Set(q)
            vTmp:Sub(tag.pos)
            vTmp:Mul(echelle)
            vTmp:Add(tag.pos)
        else
            vTmp:Set(q)
        end

        vTmp:Add(vOff)

        mesh.Position(vTmp)
        mesh.TexCoord(0, UV[i][1], UV[i][2])
        mesh.Color(r, g, b, a)
        mesh.AdvanceVertex()
    end

    mesh.End()
end

hook.Add("PostDrawOpaqueRenderables", "SunsetTags", function(depth, skybox, sky3d)
    if depth or skybox or sky3d then return end

    local list = T.Ordre
    if #list == 0 then return end

    local maxD = cv_distance:GetFloat()
    if maxD <= 0 then return end

    local eye, fwd = EyePos(), EyeVector()
    local maxD2 = maxD * maxD
    local now = RealTime()

    for i = 1, #list do
        local tag = list[i]

        if not tag.mat then
            tag.mat = Mat(tag.s)
        end

        if tag.mat then
            vTmp:Set(eye)
            vTmp:Sub(tag.pos)

            local d2 = vTmp:LengthSqr()

            -- trop loin, vu de dos (derriere le mur / sous le sol) ou derriere la camera
            if d2 < maxD2 and vTmp:Dot(tag.n) > 0 and -vTmp:Dot(fwd) > -tag.t then
                Dessiner(tag, math.sqrt(d2), maxD, now)
            end
        end
    end
end)

--[[----------------------------------------------------------------------
    Grille de choix des stickers
------------------------------------------------------------------------]]
local matBlur = Material("pp/blurscreen")

local COL = {
    voile = Color(8, 10, 22, 140),
    panel = Color(14, 17, 36, 235),
    carte = Color(24, 29, 58, 235),
    carteSurvol = Color(36, 43, 82, 245),
    accent = Color(255, 157, 43),
    texte = Color(240, 241, 247),
    gris = Color(165, 170, 196),
    mauvais = Color(255, 93, 108),
    bon = Color(110, 220, 140)
}

local polices = {}

local function Police(graisse, taille)
    local key = graisse .. taille .. "_" .. ScrH()
    local name = polices[key]
    if name then return name end

    name = "SunsetTags_" .. key
    surface.CreateFont(name, {
        font = "Montserrat " .. graisse,
        size = math.max(10, math.Round(taille * ScrH() / 1080)),
        weight = graisse == "Bold" and 800 or 600,
        extended = true,
        antialias = true
    })

    polices[key] = name
    return name
end

local function NomTouche()
    local k = input.GetKeyName(C.Touche)
    return k and string.upper(k) or "la touche"
end

-- etat de la touche : appui = heure de l'appui (nil = relachee)
local etat = { appui = nil, source = nil, menu = nil }

local Taguer

local function Temps(s)
    s = math.ceil(s)
    if s < 60 then return s .. " s" end
    return ("%d min %02d s"):format(math.floor(s / 60), s % 60)
end

-- cadenas dessine a la main (x, y : coin haut-gauche, s : cote)
local function Cadenas(x, y, s, col)
    local t = math.max(1, math.Round(s * 0.14))
    local corps = math.Round(s * 0.6)
    local cy = y + s - corps
    local aw = math.Round(s * 0.64)
    local ax = x + math.Round((s - aw) / 2)
    local ay = y + math.Round(s * 0.06)

    surface.SetDrawColor(col)
    surface.DrawRect(ax, ay, aw, t)
    surface.DrawRect(ax, ay, t, cy - ay + 1)
    surface.DrawRect(ax + aw - t, ay, t, cy - ay + 1)
    draw.RoundedBox(math.max(1, math.Round(s * 0.12)), x, cy, s, corps, col)
end

-- debloquer un tag : le serveur verifie le solde et debite
local function Acheter(id)
    T.AchatAttente = RealTime() + 6
    T.AchatId = id

    net.Start(NET.Acheter)
    net.WriteString(id)
    net.SendToServer()
end

local function AchatEnCours(id)
    return T.AchatAttente and RealTime() < T.AchatAttente and (id == nil or T.AchatId == id)
end

local function OuvrirMenu(maintien)
    if IsValid(etat.menu) then etat.menu:Remove() end

    local list = T.Stickers()

    if #list == 0 then
        Info(false, "Catalogue des stickers introuvable (addon des armes TFA).")
        return
    end

    local sc = ScrH() / 1080
    local cols = 10
    local rows = math.ceil(#list / cols)
    local gap = math.Round(8 * sc)
    local pad = math.Round(26 * sc)
    local head = math.Round(78 * sc)
    local foot = math.Round(62 * sc)
    local rad = math.Round(8 * sc)

    -- petits ecrans : les cases retrecissent pour que tout tienne
    local cell = math.floor(84 * sc)
    cell = math.min(cell, math.floor((ScrH() * 0.94 - head - foot - pad * 2 - gap * (rows - 1)) / rows))

    local gw = cols * cell + (cols - 1) * gap
    local gh = rows * cell + (rows - 1) * gap
    local bw, bh = gw + pad * 2, head + gh + foot + pad * 2
    local bx, by = math.floor((ScrW() - bw) / 2), math.floor((ScrH() - bh) / 2)
    local gx, gy = bx + pad, by + pad + head

    local cases = {}

    for i, def in ipairs(list) do
        local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
        cases[i] = { def = def, x = gx + c * (cell + gap), y = gy + r * (cell + gap) }
    end

    local pnl = vgui.Create("EditablePanel")
    pnl:SetPos(0, 0)
    pnl:SetSize(ScrW(), ScrH())
    pnl:MakePopup()
    -- le clavier reste au jeu : on peut bouger en choisissant, et la touche est lue
    pnl:SetKeyboardInputEnabled(false)
    pnl.Maintien = maintien
    pnl.Ouvert = RealTime()
    etat.menu = pnl

    -- touche des tags = touche de reddition de Realistic Police : on annule la reddition (sv_tags.lua)
    if Realistic_Police and Realistic_Police.SurrenderKey == C.Touche then
        net.Start(NET.Menu)
        net.SendToServer()
    end

    function pnl:OnRemove()
        if etat.menu == self then etat.menu = nil end
    end

    function pnl:Think()
        local me = LocalPlayer()

        if not IsValid(me) or not me:Alive() or not T.PeutTagger(me) or gui.IsGameUIVisible() then
            self:Remove()
            return
        end

        -- curseur pose sur le sticker deja choisi : relacher sans bouger le retague
        if not self.CurseurPlace then
            self.CurseurPlace = true
            local cx, cy = ScrW() / 2, ScrH() / 2

            for _, cs in ipairs(cases) do
                if cs.def.id == T.Selection then
                    cx, cy = cs.x + cell / 2, cs.y + cell / 2
                    break
                end
            end

            input.SetCursorPos(cx, cy)
        end

        local mx, my = self:CursorPos()
        self.Survol = nil

        for _, cs in ipairs(cases) do
            if mx >= cs.x and mx < cs.x + cell and my >= cs.y and my < cs.y + cell then
                self.Survol = cs.def.id
                break
            end
        end

        if self.Survol ~= self.DernierSurvol then
            if self.Survol and self.DernierSurvol ~= nil then
                surface.PlaySound("garrysmod/ui_hover.wav")
            end

            self.DernierSurvol = self.Survol or false
        end

        -- surface visee, testee 10 fois par seconde
        if not self.ProchainTest or RealTime() > self.ProchainTest then
            self.ProchainTest = RealTime() + 0.1
            local pos, raison = T.Placement(me)
            self.SurfaceOk, self.SurfaceRaison = pos ~= nil, raison
        end
    end

    function pnl:OnMousePressed(code)
        local mx, my = self:CursorPos()

        if code == MOUSE_LEFT and self.Survol then
            local id = self.Survol

            if Debloque(id) then
                -- la touche encore maintenue ne retaguera pas en la relachant
                etat.appui = nil
                self:Remove()
                Taguer(id)
                return
            end

            -- tag a acheter : 1er clic arme, 2e clic (dans les 4 s) achete
            if AchatEnCours() then return end

            if self.Arme == id and RealTime() < self.ArmeFin then
                self.Arme = nil
                Acheter(id)
            else
                self.Arme, self.ArmeFin = id, RealTime() + 4
            end

            surface.PlaySound("garrysmod/ui_click.wav")
        elseif code == MOUSE_RIGHT or mx < bx or mx > bx + bw or my < by or my > by + bh then
            etat.appui = nil
            self:Remove()
        end
    end

    function pnl:Paint(w, h)
        local p = math.Clamp((RealTime() - self.Ouvert) / 0.12, 0, 1)

        -- decor flou et assombri
        surface.SetMaterial(matBlur)
        surface.SetDrawColor(255, 255, 255, 255)

        for i = 1, 2 do
            matBlur:SetFloat("$blur", i * 2 * p)
            matBlur:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, w, h)
        end

        surface.SetDrawColor(COL.voile.r, COL.voile.g, COL.voile.b, COL.voile.a * p)
        surface.DrawRect(0, 0, w, h)

        surface.SetAlphaMultiplier(p)

        draw.RoundedBox(math.Round(12 * sc), bx, by, bw, bh, COL.panel)

        -- en-tete
        draw.SimpleText("TAGS", Police("Bold", 30), bx + pad, by + pad - math.Round(4 * sc), COL.texte)
        surface.SetDrawColor(COL.accent)
        surface.DrawRect(bx + pad, by + pad + math.Round(34 * sc), math.Round(46 * sc), math.max(2, math.Round(3 * sc)))
        local regle = ("Appui bref sur %s : retague le dernier · 1 tag à la fois"):format(NomTouche())

        if C.Duree > 0 then
            regle = regle .. (", effacé après %s"):format(C.Duree % 60 == 0 and (C.Duree / 60 .. " min") or Temps(C.Duree))
        end

        draw.SimpleText(regle, Police("Medium", 15), bx + pad, by + pad + math.Round(44 * sc), COL.gris)

        -- a droite : delai avant le prochain tag, sinon etat de la surface visee
        local reste = DelaiRestant()
        local txt, col

        if reste > 0 then
            txt, col = "Prochain tag dans " .. Temps(reste), COL.accent
        elseif self.SurfaceOk then
            txt, col = "Surface OK", COL.bon
        else
            txt, col = self.SurfaceRaison or "...", COL.mauvais
        end

        local f = Police("Medium", 16)
        surface.SetFont(f)
        local tw = surface.GetTextSize(txt)
        local ty = by + pad + math.Round(14 * sc)
        local dot = math.Round(10 * sc)

        draw.SimpleText(txt, f, bx + bw - pad, ty, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.RoundedBox(dot / 2, bx + bw - pad - tw - dot - math.Round(8 * sc), ty - dot / 2, dot, dot, col)

        local solde = T.EtatRecu and ("Solde : %s Suncoins"):format(Nombre(Suncoins())) or "Chargement de tes tags..."
        draw.SimpleText(solde, Police("Medium", 15), bx + bw - pad, by + pad + math.Round(44 * sc), COL.gris, TEXT_ALIGN_RIGHT)

        -- stickers
        local nbDeb = 0
        local fp = Police("Bold", 13)
        local lock = math.Round(cell * 0.17)

        for _, cs in ipairs(cases) do
            local id = cs.def.id
            local survol = id == self.Survol
            local deb = Debloque(id)
            local arme = self.Arme == id and RealTime() < self.ArmeFin

            if deb then nbDeb = nbDeb + 1 end

            if survol or arme then
                draw.RoundedBox(rad + 2, cs.x - 2, cs.y - 2, cell + 4, cell + 4, COL.accent)
            end

            draw.RoundedBox(rad, cs.x, cs.y, cell, cell, survol and COL.carteSurvol or COL.carte)

            local m = Mat(id)

            if m then
                local ins = math.Round(cell * (survol and 0.05 or 0.12))
                surface.SetMaterial(m)
                surface.SetDrawColor(255, 255, 255, deb and 255 or (survol and 150 or 70))
                surface.DrawTexturedRectUV(cs.x + ins, cs.y + ins, cell - ins * 2, cell - ins * 2, 0, 1, 1, 0)
            end

            if deb then
                -- dernier tag choisi
                if id == T.Selection then
                    local s = math.Round(8 * sc)
                    draw.RoundedBox(s / 2, cs.x + cell - s - math.Round(5 * sc), cs.y + math.Round(5 * sc), s, s, COL.accent)
                end
            else
                Cadenas(cs.x + cell - lock - math.Round(6 * sc), cs.y + math.Round(6 * sc), lock, COL.texte)

                -- prix en bas de la case
                local prix = AchatEnCours(id) and "..." or (arme and "ACHETER ?" or Nombre(C.Prix))
                surface.SetFont(fp)
                local pw, ph = surface.GetTextSize(prix)
                pw, ph = pw + math.Round(12 * sc), ph + math.Round(2 * sc)
                local px, py = cs.x + math.Round((cell - pw) / 2), cs.y + cell - ph - math.Round(5 * sc)

                draw.RoundedBox(math.Round(ph / 2), px, py, pw, ph, arme and COL.accent or COL.panel)
                draw.SimpleText(prix, fp, cs.x + cell / 2, py + ph / 2, arme and COL.panel or COL.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- pied : tag survole (nom + etat) et aide
        local fy = gy + gh + math.Round(foot / 2) + math.Round(4 * sc)
        local def = T.Sticker(self.Survol)
        local ligne, colLigne

        if not def then
            ligne, colLigne = ("%d / %d tags débloqués"):format(nbDeb, #cases), COL.gris
        elseif Debloque(def.id) then
            ligne, colLigne = "Débloqué · utilisable à volonté", COL.bon
        elseif AchatEnCours(def.id) then
            ligne, colLigne = "Achat en cours...", COL.gris
        elseif self.Arme == def.id and RealTime() < self.ArmeFin then
            ligne, colLigne = ("Clique encore pour l'acheter (%s Suncoins)"):format(Nombre(C.Prix)), COL.accent
        else
            ligne, colLigne = ("%s Suncoins · débloqué pour toujours"):format(Nombre(C.Prix)), COL.accent
        end

        draw.SimpleText(def and def.nom or "Aucun tag survolé", Police("Bold", 21), bx + pad, fy - math.Round(9 * sc),
            def and COL.texte or COL.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(ligne, Police("Medium", 14), bx + pad, fy + math.Round(13 * sc), colLigne, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local aide = self.Maintien
            and ("Relâche %s sur un tag débloqué pour taguer · ailleurs pour annuler"):format(NomTouche())
            or "Clic : taguer ou acheter · clic droit : fermer"

        draw.SimpleText(aide, Police("Medium", 15), bx + bw - pad, fy, COL.gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        surface.SetAlphaMultiplier(1)
    end
end

--[[----------------------------------------------------------------------
    Touche : appui bref = dernier sticker, maintenue = grille
------------------------------------------------------------------------]]
local MAINTIEN = 0.2

function Taguer(id)
    if not T.Sticker(id) then return end

    if not Debloque(id) then
        Info(false, ("Débloque d'abord ce tag (%s Suncoins) : maintiens %s."):format(Nombre(C.Prix), NomTouche()))
        return
    end

    T.Selection = id
    cookie.Set("sunset_tag_sel", id)

    -- verifications locales pour un retour immediat (le serveur refait tout)
    local reste = DelaiRestant()

    if reste > 0 then
        Info(false, "Prochain tag dans " .. Temps(reste) .. ".")
        return
    end

    local pos, raison = T.Placement(LocalPlayer())

    if not pos then
        Info(false, raison)
        return
    end

    -- en attendant la reponse : le serveur renvoie le vrai delai si le tag est pose
    T.FinDelai = CurTime() + 1

    net.Start(NET.Poser)
    net.WriteString(id)
    net.SendToServer()
end

local function Appuyer(source)
    if etat.appui then return end

    local me = LocalPlayer()
    if not T.PeutTagger(me) then return end

    -- grille ouverte au clic : la touche la referme
    if IsValid(etat.menu) then
        if not etat.menu.Maintien then etat.menu:Remove() end
        return
    end

    -- touche tapee dans le chat, une zone de texte ou un autre menu ouvert : ignoree
    if vgui.CursorVisible() or vgui.GetKeyboardFocus() or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
    if me:IsTyping() or not me:Alive() or me:InVehicle() then return end

    etat.appui, etat.source = RealTime(), source
end

local function Relacher()
    if not etat.appui then return end
    etat.appui = nil

    local menu = etat.menu

    if IsValid(menu) and menu.Maintien then
        local id = menu.Survol

        -- tag pas encore achete : la grille reste ouverte (au clic) pour l'acheter
        if id and not Debloque(id) then
            menu.Maintien = false
            return
        end

        menu:Remove()
        if id then Taguer(id) end
        return
    end

    -- appui bref : dernier tag choisi, sinon la grille
    if Debloque(T.Selection) then
        Taguer(T.Selection)
    else
        OuvrirMenu(false)
    end
end

local function ToucheEnfoncee(code)
    if not code or code <= 0 then return false end

    if code >= MOUSE_FIRST and code <= MOUSE_LAST then
        return input.IsMouseDown(code)
    end

    return input.IsKeyDown(code)
end

-- touche de la config (J), lue directement au clavier
local toucheAvant = false

hook.Add("Think", "SunsetTags_Touche", function()
    local bas = ToucheEnfoncee(C.Touche)
    local vientDAppuyer = bas and not toucheAvant
    toucheAvant = bas

    if vientDAppuyer then
        Appuyer("touche")
    end

    if not etat.appui then return end

    if etat.source == "touche" and not bas then
        Relacher()
        return
    end

    if not IsValid(etat.menu) and RealTime() - etat.appui >= MAINTIEN then
        OuvrirMenu(true)
    end
end)

-- ancienne version (touche spray T) : hook retire au rechargement du fichier
hook.Remove("PlayerBindPress", "SunsetTags")

-- autre touche : bind <touche> +sunset_tag
concommand.Add("+sunset_tag", function()
    Appuyer("cmd")
end)

concommand.Add("-sunset_tag", function()
    if etat.source == "cmd" then Relacher() end
end)

-- grille sans touche (clic pour taguer)
concommand.Add("sunset_tag_menu", function()
    if T.PeutTagger(LocalPlayer()) then
        OuvrirMenu(false)
    end
end)

