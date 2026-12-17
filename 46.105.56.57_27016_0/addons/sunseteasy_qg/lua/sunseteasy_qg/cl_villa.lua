-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/sunseteasy_qg/cl_villa.lua
--[[
    Villas : la fenêtre du joueur, en DHTML (page dans cl_villa_page.lua).
      - à l'entrée : sa villa (accès, entrer) et les villas ouvertes ;
      - à l'intérieur : les présents, et pour le propriétaire l'accès et les invitations.
    En 32 bits le DHTML fait planter le jeu : mêmes fenêtres en Lua dans cl_menu.lua.
]]--

local Q = SunsetQG
local CV = Q.Config.Villa

local PHOTO = "asset://garrysmod/materials/sunseteasy_villa/menu_v1.jpg"
local SONS = { click = "garrysmod/ui_click.wav" }
local RAFRAICHIR = 3            -- s entre deux demandes de la liste, fenêtre ouverte

-- true : fenêtres en Lua (joueur en 32 bits, ou réglage sunset_ui_lua)
function Q.EnLua()
    return SunsetUI == nil or SunsetUI.UseLua == nil or SunsetUI.UseLua()
end

------------------------------------------------------------------------ réception
-- Q.VillaInfos : { lieu, entree, mienne = { mode, mdp, fin, n } ou nil, villas = { ... }, minutes, essai }
net.Receive("SunsetQG:Villas", function()
    local bOuvrir = net.ReadBool()
    local t = { lieu = net.ReadUInt(8), entree = net.ReadUInt(6), villas = {} }
    if net.ReadBool() then
        t.mienne = { mode = net.ReadUInt(2), mdp = net.ReadString(), fin = net.ReadUInt(32), n = net.ReadUInt(7) }
    end
    for i = 1, net.ReadUInt(7) do
        t.villas[i] = { id = net.ReadUInt(32), sid = net.ReadString(), nom = net.ReadString(), n = net.ReadUInt(7),
            publique = net.ReadBool(), invite = net.ReadBool(), mdp = net.ReadBool(), essai = net.ReadBool() }
    end
    t.minutes = net.ReadUInt(8)                 -- essai proposé (0 : non)
    local n = net.ReadUInt(16)
    t.essai = n > 0 and CurTime() + n or nil    -- fin de l'essai en cours
    -- invité d'abord, puis ouvertes à tous, puis les plus remplies
    local function Rang(v) return v.invite and 1 or v.publique and 2 or 3 end
    table.sort(t.villas, function(a, b)
        local ra, rb = Rang(a), Rang(b)
        if ra ~= rb then return ra < rb end
        if a.n ~= b.n then return a.n > b.n end
        return a.id < b.id
    end)
    Q.VillaInfos = t
    if bOuvrir then
        Q.OuvrirVilla("entree")
    elseif IsValid(Q.vMenu) and Q.vMenu.sVue == "entree" then
        Q.vMenu:Rafraichir()
    end
end)

net.Receive("SunsetQG:Refus", function()
    local s = net.ReadString()
    if IsValid(Q.vMenu) and Q.vMenu.Refus then
        Q.vMenu:Refus(s)
    else
        notification.AddLegacy(s, NOTIFY_ERROR, 5)
    end
end)

------------------------------------------------------------------------ actions, communes aux deux versions
function Q.VillaDemander()
    local t = Q.VillaInfos
    if not t then return end
    Q.Envoyer(Q.ACT_LISTE, function()
        net.WriteUInt(t.lieu, 8)
        net.WriteUInt(t.entree, 6)
    end)
end

function Q.VillaLouer()
    local t = Q.VillaInfos
    Q.Envoyer(Q.ACT_LOUER, function()
        net.WriteUInt(t and t.lieu or 0, 8)
        net.WriteUInt(t and t.entree or 0, 6)
    end)
end

function Q.VillaEssayer()
    local t = Q.VillaInfos
    if not t then return end
    Q.Envoyer(Q.ACT_ESSAYER, function()
        net.WriteUInt(t.lieu, 8)
        net.WriteUInt(t.entree, 6)
    end)
end

-- « 12 min », puis « 40 s » à la dernière minute
function Q.VillaReste(fFin)
    local n = math.max(0, math.ceil(fFin - CurTime()))
    return n > 60 and math.ceil(n / 60) .. " min" or n .. " s"
end

-- VIP Légendaire payé (pas l'essai gratuit de la boutique) : sa villa est comprise. Même règle que sv_villas.lua
function Q.VillaVIP()
    local moi = LocalPlayer()
    return SunsetVIP ~= nil and SunsetVIP.Est(moi, "viplegendary") and not SunsetVIP.Essai(moi)
end

-- Ce joueur peut-il louer (ou prolonger) ? Pas si sa villa n'a pas de date de fin, ou est comprise dans son VIP.
-- Renvoie { prix, manque } ou nil
-- bEssai : il essaie la villa, donc il n'en a pas.
function Q.VillaLocation(bEssai)
    local t = Q.VillaInfos
    if CV.LocationPrix <= 0 or Q.VillaVIP() or not bEssai and (not t or t.mienne and t.mienne.fin == 0) then return end
    local n = LocalPlayer():getDarkRPVar("money") or 0
    return { prix = Q.Argent(CV.LocationPrix), jours = CV.LocationJours, manque = n < CV.LocationPrix and Q.Argent(CV.LocationPrix - n) or "" }
end

function Q.VillaEntrer(iSession, sMdp)
    local t = Q.VillaInfos
    if not t then return end
    Q.Envoyer(Q.ACT_ENTRER, function()
        net.WriteUInt(t.lieu, 8)
        net.WriteUInt(t.entree, 6)
        net.WriteUInt(iSession, 32)
        net.WriteString(string.sub(sMdp or "", 1, 64))
    end)
end

function Q.VillaAcces(iMode, sMdp)
    Q.Envoyer(Q.ACT_ACCES, function()
        net.WriteUInt(iMode, 2)
        net.WriteString(string.sub(sMdp or "", 1, 64))
    end)
end

function Q.VillaFin(iFin)
    if Q.VillaVIP() and iFin == LocalPlayer():GetNW2Int("SunsetVIPFin", 0) then return "Comprise dans ton VIP Légendaire" end
    return iFin == 0 and "Sans date de fin" or "Jusqu'au " .. Q.Date(iFin)
end

------------------------------------------------------------------------ données pour la page
local function Donnees(sVue)
    local moi = LocalPlayer()
    local t = { vue = sVue, sid = moi:SteamID64(), nom = moi:Nick(), mdpMin = CV.MdpMin, mdpMax = CV.MdpMax }
    if sVue == "entree" then
        local i = Q.VillaInfos
        local l = Q.Lieu(i.lieu)
        if not l then return end
        t.places, t.titre = l.places, l.nom
        t.location = Q.VillaLocation()
        t.sous = i.mienne and "Entre chez toi, ou rejoins une villa ouverte." or t.location and "Loue la tienne, ou rejoins une villa ouverte." or "Rejoins une villa ouverte. Chaque groupe est seul dans la sienne."
        if i.mienne then
            t.mienne = { mode = i.mienne.mode, mdp = i.mienne.mdp, n = i.mienne.n, fin = Q.VillaFin(i.mienne.fin) }
        end
        if i.essai then t.essai = Q.VillaReste(i.essai) elseif i.minutes > 0 then t.minutes = i.minutes end
        t.superadmin = LocalPlayer():IsSuperAdmin()         -- entre partout : mot de passe, ban, villa pleine
        t.villas = {}
        for k, v in ipairs(i.villas) do
            t.villas[k] = { cle = "v" .. v.id, id = v.id, sid = v.sid, nom = v.nom, n = v.n, publique = v.publique, invite = v.invite, mdp = v.mdp, essai = v.essai }
        end
        return t
    end

    local e = Q.Etat
    local l = e and Q.Lieu(e.lieu)
    if not l then return end
    t.places, t.n, t.moi = l.places, e.n, e.bMoi
    t.titre = e.bMoi and "Ta villa" or "Villa de " .. e.nom
    t.sous = e.mode == Q.PUBLIC and "Ouverte à tous" or "Fermée par un mot de passe"
    t.presents = {}
    for _, m in ipairs(e.membres) do
        local p = m.ply
        if IsValid(p) then
            local sSid = p:SteamID64() or ""
            local bProprio = sSid == e.proprio
            t.presents[#t.presents + 1] = {
                cle = "p" .. p:EntIndex(), i = p:EntIndex(), sid = sSid, nom = p:Nick(),
                role = m.staff and "Staff" or bProprio and "Propriétaire" or "Visiteur",
                sortir = e.bMoi and not bProprio and not m.staff,
            }
        end
    end
    if e.essai then                              -- tout seul pendant l'essai : ni accès ni invitations, de quoi la garder
        t.essai = Q.VillaReste(e.essai)
        t.sous = "À l'essai : tu es tout seul ici"
        t.location = Q.VillaLocation(true)
    elseif e.bMoi then
        t.mienne = { mode = e.mode, mdp = e.mdp }
        t.joueurs = {}
        for k, r in ipairs(Q.Invitables("")) do
            local sSid = r.ply:SteamID64() or ""
            t.joueurs[k] = { cle = "j" .. r.ply:EntIndex(), i = r.ply:EntIndex(), sid = sSid, nom = r.nom, sous = r.sous,
                ami = r.ami == true, deja = e.invites[sSid] == true, banni = e.bannis[sSid] == true }
        end
    end
    return t
end
Q.VillaDonnees = Donnees

------------------------------------------------------------------------ fenêtre
-- Par morceaux : RunJavascript coupe les textes trop longs. Coupé entre deux caractères (jamais au
-- milieu d'un « é »), et échappé seulement après la découpe.
local function EnvoyerJSON(vHTML, sJson)
    vHTML:QueueJavascript("window.__b='';")
    local i, n = 1, #sJson
    while i <= n do
        local j = math.min(i + 4095, n)
        while j < n and bit.band(sJson:byte(j + 1), 0xC0) == 0x80 do j = j - 1 end
        vHTML:QueueJavascript("window.__b+='" .. sJson:sub(i, j):gsub("\\", "\\\\"):gsub("'", "\\'") .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("VillaMaj(JSON.parse(window.__b));")
end

local function Joueur(i)
    local p = Entity(math.floor(tonumber(i) or 0))
    return IsValid(p) and p:IsPlayer() and p or nil
end

local function Touche()
    local s = input.LookupBinding("+use")
    return s and input.GetKeyCode(s) or KEY_E
end

function Q.OuvrirVilla(sVue)
    if Q.EnLua() then
        if sVue == "entree" then Q.MenuVillas() else Q.MenuInterieur() end
        return
    end
    local t = Donnees(sVue)
    if not t then return end
    if IsValid(Q.vMenu) then Q.vMenu:Remove() end

    -- le cadre du kit : Échap, touche E et fondu déjà gérés ; tout le reste est dans la page
    local vMenu = SunsetUI.CreateMenu({ bNoWindow = true, bNotice = false, cDim = Color(0, 0, 0, 0), iToggleKey = Touche() })
    Q.vMenu = vMenu
    vMenu.sVue = sVue
    local vHTML = vgui.Create("DHTML", vMenu)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)

    local function Action(sNom, f)
        vHTML:AddFunction("gmod", sNom, function(...)
            if IsValid(vMenu) and not vMenu.bClosing then f(...) end
        end)
    end
    Action("Fermer", function() vMenu:Close() end)
    Action("Entrer", function(iSession, sMdp) Q.VillaEntrer(math.max(0, math.floor(tonumber(iSession) or 0)), tostring(sMdp or "")) end)
    Action("Acces", function(iMode, sMdp) Q.VillaAcces(iMode == 1 and Q.PUBLIC or Q.MOTDEPASSE, tostring(sMdp or "")) end)
    Action("Louer", Q.VillaLouer)
    Action("Essayer", Q.VillaEssayer)
    Action("Expulser", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_EXPULSER, function() net.WriteEntity(p) end) end
    end)
    Action("Bannir", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_BANNIR, function() net.WriteEntity(p) end) end
    end)
    Action("Debannir", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_DEBANNIR, function() net.WriteEntity(p) end) end
    end)
    Action("Inviter", function(i)
        local p = Joueur(i)
        if p then Q.Envoyer(Q.ACT_INVITER, function() net.WriteEntity(p) end) end
    end)
    Action("Sortir", function() Q.Envoyer(Q.ACT_SORTIR) vMenu:Close() end)
    Action("FermerVilla", function() Q.Envoyer(Q.ACT_FERMER) vMenu:Close() end)
    Action("Son", function(s) if SONS[s] then surface.PlaySound(SONS[s]) end end)
    -- pendant la frappe, la touche E écrit un « e » ; ensuite elle referme de nouveau
    Action("Saisie", function(b)
        if b then vMenu.iToggleKey = nil else vMenu:SetToggleKey(Touche()) end
    end)
    Action("Pret", function() vHTML:RequestFocus() end)
    Action("Avatar", function(sSid)
        if not SF4 or not SF4.GetAvatarURL then return end
        SF4:GetAvatarURL(tostring(sSid), function(sId, sUrl)
            if not IsValid(vHTML) then return end
            vHTML:QueueJavascript(("VillaAvatar('%s','%s');"):format(string.JavascriptSafe(sId), string.JavascriptSafe(sUrl)))
        end)
    end)

    function vMenu:Rafraichir()
        local tNeuf = Donnees(self.sVue)
        if not tNeuf then self:Close() return end
        local s = util.TableToJSON(tNeuf)
        if s == self.sEnvoye then return end        -- rien de changé
        self.sEnvoye = s
        EnvoyerJSON(vHTML, s)
    end
    function vMenu:Refus(s)
        vHTML:QueueJavascript("VillaRefus('" .. string.JavascriptSafe(s) .. "');")
    end
    function vMenu:OnClose()
        vHTML:QueueJavascript("VillaFerme();")
    end
    -- à l'entrée : la liste vit. À l'intérieur : les joueurs qui arrivent ou partent du serveur.
    local fSuite = RealTime() + RAFRAICHIR
    function vMenu:OnThink()
        if RealTime() < fSuite or self.bClosing then return end
        fSuite = RealTime() + RAFRAICHIR
        if self.sVue == "entree" then Q.VillaDemander() else self:Rafraichir() end
    end

    local sJson = util.TableToJSON(t)
    vMenu.sEnvoye = sJson
    sJson = sJson:gsub("</", "<\\/")                -- un pseudo ne peut pas fermer le script de la page
    local sPage = Q.PageVilla:gsub("__PHOTO__", function() return PHOTO end, 1):gsub("__DONNEES__", function() return sJson end, 1)
    vHTML:SetHTML(sPage)
    vHTML:MakePopup()                               -- sans ça, la frappe n'arrive pas toujours à la page
end

