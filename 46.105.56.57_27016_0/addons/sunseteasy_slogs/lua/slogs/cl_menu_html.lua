-- oink.industries
-- lua source: addons/sunseteasy_slogs/lua/slogs/cl_menu_html.lua
--[[
    Sunset Logs - le panneau DHTML (clients 64 bits), dans le style des menus Sunset

    La page (cl_html.lua) dessine tout ; le Lua garde l'état des filtres, parle au serveur
    (cl_menu.lua) et pose la vue 3D du replay (cl_combat.lua) par-dessus la page, à l'endroit
    que le JS lui indique. Les clients 32 bits ont la version Lua (M.OuvrirLua).

    JS -> Lua (objet « slogs ») : Fermer, Filtres(json), Suite, Combat(ref), FermerCombat,
      Vue(x, y, w, h), Lire(b), Vitesse(v), Aller(t), Option(nom, v), Suivre(i), Recadrer,
      Copier(s), Profil(sid), Avatar(sid), Joueurs, Son, Etat(n), Pret
    Lua -> JS : SL.recu(nom) après window.__sl (JSON en morceaux), SL.t(...), SL.echap(),
      SL.fermer(), SL.avatar(sid, url), SL.fermerCombat()
]]

SLogs = SLogs or {}
local S = SLogs
local U = S.UI
S.Menu = S.Menu or {}
local M = S.Menu

-- ==========================================================================
-- Envoi au JS
-- ==========================================================================
local function JS(s)
    if IsValid(M.vHTML) then M.vHTML:QueueJavascript(s) end
end

-- codes du texte enrichi (\1 à \6) -> caractères U+E001 à U+E006 (le JSON garde les octets de contrôle mal)
local function Marques(s)
    return (string.gsub(s or "", "[\1-\6]", function(c) return "\238\128" .. string.char(128 + string.byte(c)) end))
end

local function Echapper(s)
    s = string.gsub(s, "\\", "\\\\")
    s = string.gsub(s, "'", "\\'")
    s = string.gsub(s, "\n", "\\n")
    s = string.gsub(s, "\r", "\\r")
    s = string.gsub(s, "\226\128\168", "\\u2028")
    s = string.gsub(s, "\226\128\169", "\\u2029")
    return s
end

-- Données vers SL[sNom], en morceaux de 4 Ko coupés entre deux caractères UTF-8
local function Envoyer(sNom, t)
    if not IsValid(M.vHTML) then return end
    local sJson = util.TableToJSON(t) or "{}"
    JS("window.__sl='';")
    local i, n = 1, #sJson
    while i <= n do
        local j = math.min(i + 4095, n)
        while j < n and j > i do
            local b = string.byte(sJson, j + 1)
            if b >= 128 and b < 192 then j = j - 1 else break end
        end
        JS("window.__sl+='" .. Echapper(string.sub(sJson, i, j)) .. "';")
        i = j + 1
    end
    JS("window.SL&&SL.recu('" .. sNom .. "');")
end
M.EnvoyerJS = Envoyer

local function Ligne(l)
    return { l.id or 0, l.t or 0, l.m or 0, l.ref or 0, Marques(l.txt) }
end

local function Hex(c)
    if not c then return "#9aa0c3" end
    return string.format("#%02x%02x%02x", c.r or 255, c.g or 255, c.b or 255)
end

local function Joueurs()
    local t = {}
    for _, p in ipairs(player.GetHumans()) do
        local iT = p:Team()
        t[#t + 1] = { p:SteamID64() or "0", p:Nick(), team.GetName(iT) or "", Hex(team.GetColor(iT)) }
    end
    return t
end

local function Compte()
    local t = {}
    for m, n in pairs(M.compte or {}) do t[#t + 1] = { m, n } end
    return t
end

-- Filtres Lua -> forme du JS
local function FiltresJS()
    local f = M.f
    local tMods = {}
    for m in pairs(f.mods or {}) do tMods[#tMods + 1] = m end
    table.sort(tMods)
    return { mods = tMods, s1 = f.s1 or "", n1 = f.n1 or "", s2 = f.s2 or "", n2 = f.n2 or "", txt = f.txt or "",
        depuis = f.depuis or 0, jusqua = f.jusqua or 0, per = f.sPeriode or "" }
end

local function NomConnecte(sid)
    local p = U.JoueurDe and U.JoueurDe(sid)
    return IsValid(p) and p:Nick() or nil
end

-- ==========================================================================
-- Avatars Steam (cache, une requête par joueur)
-- ==========================================================================
local tAv, tAvAttente = {}, {}
local function Avatar(sid, fn)
    if not isstring(sid) or not string.match(sid, "^7656119%d+$") then return end
    if tAv[sid] then fn(tAv[sid]) return end
    if SF4 and isfunction(SF4.GetAvatarURL) then
        SF4:GetAvatarURL(sid, function(_, sUrl) tAv[sid] = sUrl fn(sUrl) end)
        return
    end
    if tAvAttente[sid] then return end
    tAvAttente[sid] = true
    http.Fetch("https://steamcommunity.com/profiles/" .. sid .. "/?xml=1", function(sBody)
        local sUrl = isstring(sBody) and (string.match(sBody, "<avatarMedium><!%[CDATA%[(.-)%]%]></avatarMedium>")
            or string.match(sBody, "<avatarIcon><!%[CDATA%[(.-)%]%]></avatarIcon>"))
        if sUrl and string.find(sUrl, "^https?://") then tAv[sid] = sUrl fn(sUrl) end
    end, function() end)
end

-- ==========================================================================
-- Le replay dans la page
-- ==========================================================================
local function FermerCombatHTML()
    if S.Scene and S.Scene.Fermer then S.Scene.Fermer() end
    JS("window.SL&&SL.fermerCombat&&SL.fermerCombat();")
end

local function EnvoyerTemps()
    local Z = S.Scene
    if not Z or not Z.sc or not Z.cam then return end
    local sMode = Z.cam.mode == "vue" and "vue" or (Z.cam.mode == "suivre" and "suivre" or "libre")
    JS(string.format("window.SL&&SL.t(%.2f,%d,%s,%d,'%s',%d,%d,%d);", Z.t or 0, Z.bLecture and 1 or 0,
        tostring(Z.vitesse or 1), Z.iSuivi or 0, sMode, Z.bRayons and 1 or 0, Z.bTemoins and 1 or 0, Z.bTraces and 1 or 0))
end

-- ==========================================================================
-- Ouverture
-- ==========================================================================
function M.OuvrirHTML()
    if IsValid(M.pnl) then M.pnl:Remove() end
    local Z = S.Scene

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    vFrame.Paint = function() end
    M.pnl = vFrame
    M.nEnvoye = 0

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    M.vHTML = vHTML

    -- Échap : la page ferme d'abord ce qui est ouvert dessus (menu, recherche avancée, replay)
    local fEchap = 0
    local function Echap()
        if RealTime() - fEchap < 0.2 then return end
        fEchap = RealTime()
        JS("window.SL&&SL.echap();")
    end
    -- Fermeture complète (animation de la page puis suppression)
    vFrame.Fermer = function(s)
        if s.bFerme then return end
        s.bFerme = true
        s.bClosing = true
        if M.pnl == s then M.pnl = nil end
        M.Direct()
        FermerCombatHTML()
        JS("window.SL&&SL.fermer();")
        timer.Simple(0.2, function() if IsValid(s) then s:Remove() end end)
    end
    -- Échap qui ouvre le menu pause : SunsetUI.CloseTop appelle Close
    vFrame.Close = function() Echap() end
    vFrame.OnRemove = function(s)
        if SunsetUI and SunsetUI.PopMenu then SunsetUI.PopMenu(s) end
        if M.pnl == s then M.pnl = nil M.Direct() end
        if M.vHTML == vHTML then M.vHTML = nil end
        if S.Scene and S.Scene.Fermer then S.Scene.Fermer() end
    end
    if SunsetUI and SunsetUI.PushMenu then SunsetUI.PushMenu(vFrame) end

    -- Échap quel que soit le panel qui a le focus (on attend le relâchement de la touche d'ouverture)
    vFrame.bEchapArme = false
    local fT = 0
    vFrame.Think = function(s)
        if input.IsKeyDown(KEY_ESCAPE) then
            if s.bEchapArme then
                s.bEchapArme = false
                Echap()
                if gui.IsGameUIVisible() then gui.HideGameUI() end
            end
        else
            s.bEchapArme = true
        end
        -- replay : avance du temps et état envoyé à la page 15 fois par seconde
        if Z and Z.sc then
            Z.Avancer(FrameTime())
            if RealTime() > fT then
                fT = RealTime() + 1 / 15
                EnvoyerTemps()
            end
        end
    end

    -- ---------------- fonctions appelées par la page ----------------
    local function F(sNom, fn) vHTML:AddFunction("slogs", sNom, fn) end

    F("Fermer", function() M.Fermer() end)
    F("Son", function() U.Son() end)
    F("Etat", function(n) vFrame.iNiveau = tonumber(n) or 0 end)
    F("Pret", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)

    F("Filtres", function(sJson)
        local t = isstring(sJson) and util.JSONToTable(sJson)
        if not istable(t) then return end
        local f = { mods = {}, txt = "", depuis = 0, jusqua = 0 }
        for _, m in ipairs(istable(t.mods) and t.mods or {}) do
            m = tonumber(m)
            if m and S.ParId[m] then f.mods[m] = true end
        end
        local function Joueur(s, sNom)
            if not isstring(s) or s == "" then return nil, nil end
            local sid = S.VersSID64(s)
            if not sid then return false end
            return sid, NomConnecte(sid) or (isstring(sNom) and sNom ~= "" and sNom or nil)
        end
        local s1, n1 = Joueur(t.s1, t.n1)
        local s2, n2 = Joueur(t.s2, t.n2)
        if s1 == false or s2 == false then
            Envoyer("erreur", { "Ce SteamID n'est pas valide." })
            return
        end
        f.s1, f.n1, f.s2, f.n2 = s1, n1, s2, n2
        if not f.s1 then f.s1, f.n1, f.s2, f.n2 = f.s2, f.n2, nil, nil end
        local sTxt = string.Trim(isstring(t.txt) and t.txt or "")
        -- un SteamID tapé dans la recherche filtre sur ce joueur
        local sid = sTxt ~= "" and S.VersSID64(sTxt)
        if sid then
            if not f.s1 then f.s1, f.n1 = sid, NomConnecte(sid)
            elseif f.s1 ~= sid then f.s2, f.n2 = sid, NomConnecte(sid) end
            sTxt = ""
        end
        f.txt = string.sub(sTxt, 1, 100)
        f.depuis = math.Clamp(math.floor(tonumber(t.depuis) or 0), 0, 86400)
        f.jusqua = math.Clamp(math.floor(tonumber(t.jusqua) or 0), 0, 86400)
        f.sPeriode = (isstring(t.per) and t.per ~= "") and string.sub(t.per, 1, 40) or nil
        M.f = f
        M.Demander()
        Envoyer("filtres", FiltresJS())
    end)

    F("Suite", function() M.Demander(true) end)

    F("Joueurs", function() Envoyer("joueurs", Joueurs()) end)

    F("Avatar", function(sid)
        Avatar(sid, function(sUrl)
            JS("window.SL&&SL.avatar('" .. Echapper(sid) .. "','" .. Echapper(sUrl) .. "');")
        end)
    end)

    F("Copier", function(s)
        if not isstring(s) then return end
        s = string.gsub(s, "[\238][\128][\129-\134]", "")
        U.Copier(s)
    end)

    F("Profil", function(sid)
        if isstring(sid) and string.match(sid, "^7656119%d+$") then
            gui.OpenURL("https://steamcommunity.com/profiles/" .. sid)
        end
    end)

    -- replay
    F("Combat", function(iRef)
        iRef = math.floor(tonumber(iRef) or 0)
        if iRef <= 0 or not Z then return end
        Z.Demander(iRef, function(sc)
            if not IsValid(vHTML) then return end
            local vue = Z.CreerVue(vHTML, function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
            vue:SetVisible(false)
            Envoyer("combat", Z.Resume(sc))
        end, function(s)
            Envoyer("combatErreur", { s })
        end)
    end)
    F("FermerCombat", function() if Z then Z.Fermer() end end)
    F("Vue", function(x, y, w, h)
        local vue = Z and Z.vue
        if not IsValid(vue) then return end
        x, y, w, h = math.floor(tonumber(x) or 0), math.floor(tonumber(y) or 0), math.floor(tonumber(w) or 0), math.floor(tonumber(h) or 0)
        if w < 10 or h < 10 then vue:SetVisible(false) return end
        vue:SetPos(x, y)
        vue:SetSize(w, h)
        vue:SetVisible(true)
    end)
    F("Lire", function(b)
        if not Z then return end
        b = tonumber(b) or -1
        if b < 0 then Z.Lire() else Z.Lire(b == 1) end
        EnvoyerTemps()
    end)
    F("Vitesse", function(v)
        v = tonumber(v)
        if Z and v and v >= 0.1 and v <= 8 then Z.vitesse = v end
        EnvoyerTemps()
    end)
    F("Aller", function(t) if Z then Z.Aller(t) end EnvoyerTemps() end)
    F("Option", function(sNom, v)
        if not Z then return end
        local b = tonumber(v) == 1
        if sNom == "rayons" then Z.bRayons = b
        elseif sNom == "temoins" then Z.bTemoins = b
        elseif sNom == "traces" then Z.bTraces = b end
        EnvoyerTemps()
    end)
    F("Suivre", function(i) if Z then Z.Suivre(i) end EnvoyerTemps() end)
    F("Recadrer", function() if Z then Z.Recadrer() end EnvoyerTemps() end)

    -- ---------------- liens avec le réseau (cl_menu.lua) ----------------
    M.FermerCombat = FermerCombatHTML
    M.Remplir = function(bNouvelle)
        local t = {}
        for i = bNouvelle and 1 or (M.nEnvoye or 0) + 1, #M.lignes do t[#t + 1] = Ligne(M.lignes[i]) end
        M.nEnvoye = #M.lignes
        Envoyer("liste", { neuf = bNouvelle and true or false, l = t, suite = M.bSuite and true or false, ms = M.iMs or 0 })
    end
    M.AjouterEnHaut = function(tNew, tCompte)
        local c = {}
        for m, n in pairs(tCompte or {}) do c[#c + 1] = { m, n } end
        local l = {}
        for i, x in ipairs(tNew) do l[i] = Ligne(x) end
        M.nEnvoye = (M.nEnvoye or 0) + #tNew
        Envoyer("nouveaux", { c = c, l = l })
    end
    M.ErreurUI = function(s) Envoyer("erreur", { s }) end
    M.FiltresUI = function() Envoyer("filtres", FiltresJS()) end

    -- ---------------- la page ----------------
    local tMods = {}
    for _, m in ipairs(S.ModulesDe(LocalPlayer())) do
        tMods[#tMods + 1] = { id = m.id, nom = m.nom, groupe = m.groupe, c = Hex(m.couleur) }
    end
    local tPayload = { mods = tMods, groupes = S.GroupesDe(LocalPlayer()), compte = Compte(), srv = M.iSrv or 0, pret = M.bPret and true or false,
        f = FiltresJS(), joueurs = Joueurs() }
    local sJson = util.TableToJSON(tPayload) or "{}"
    sJson = string.gsub(sJson, "</", "<\\/")
    local sHtml = string.gsub(S.HTML or "", "__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()

    M.Demander()
end

