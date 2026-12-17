-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_media.lua
--[[
    Villa sur l'île : lecture des vidéos YouTube (télé du salon, chaîne hi-fi de la terrasse) et petit menu de réglage.
    Un navigateur par appareil, ouvert seulement quand on est dans la villa et que quelque chose passe.
    La page de lecture est la même que celle des télés du serveur (opti_wks_television).
    Les radios de la chaîne hi-fi passent par le moteur audio du jeu (sound.PlayURL), sans navigateur.
]]
local V = SunsetVilla
local PAGE = "http://samuelmaddock.github.io/gm-mediaplayer/youtube.html"
local LARGE, HAUT = 1280, 720
local POSSIBLE = jit.arch == "x64" -- le navigateur du GMod 32 bits est trop vieux pour YouTube

--[[
    ecran : coin haut gauche vu de face, orientation, largeur ; d'où vient le son, à pleine puissance jusqu'à pres, plus rien à loin ;
    chez : là où on l'entend sans mur entre les deux (sinon le son est étouffé)
]]
local APPAREILS = {
    tele = { ecran = { Vector(225.1, 52, 141.4), Angle(0, 270, 90), 104 }, son = Vector(215, 0, 100), pres = 190, loin = 900, chez = function(x, y) return x > -236 and x < 236 and y > -60 and y < 336 end },
    sono = { son = Vector(-520, -150, 50), pres = 260, loin = 1500, chez = function(x, y) return y < -60 or y > 336 or x < -772 or x > 664 end },
}
local ouverts = {} -- id -> { video, vol, panneau, pret, bloque, dans } ; pour une radio : { video, vol, canal, attend, essai, rate, morceau }
V.MediaPossible = POSSIBLE

local function envoyer(id, ordre, txt)
    net.Start("SunsetVilla.Media")
    net.WriteString(id)
    net.WriteString(ordre)
    net.WriteString(txt or "")
    net.SendToServer()
end
V.EnvoyerMedia = envoyer

local function fermer(id)
    local l = ouverts[id]
    ouverts[id] = nil
    if l and IsValid(l.panneau) then l.panneau:Remove() end
    if l and IsValid(l.canal) then l.canal:Stop() end
end

-- Rien n'avance depuis 4 s alors que ça devrait : le plus souvent une pub, à passer en cliquant dessus (menu ouvert avec E).
-- Après la pub, la vidéo rattrape l'heure du groupe. On ne recale donc que quand elle avance vraiment.
local SURVEILLE = [[(function(){
    if(!window.MediaPlayer||!MediaPlayer.isPlayerReady()||!window.villa)return;
    var p=MediaPlayer.player,n=Date.now(),c=p.getCurrentTime()||0,e=p.getPlayerState();
    if(window.villaC===undefined||Math.abs(c-villaC)>.05||e===0||window.villaPause){if(window.villaC!==undefined&&c>.2)window.villaAvance=n;villaC=c;window.villaT=n;}
    var b=n-villaT>4000;
    if(b!==!!window.villaB){window.villaB=b;villa.bloque(b);}
    if(e===2&&!window.villaPause)p.playVideo();
    if(!window.villaErr){window.villaErr=1;p.addEventListener('onError',function(e){villa.erreur(String(e.data));});}
    var d=p.getVideoData?p.getVideoData():{},l=p.getDuration()||0;
    if(l>0&&p.getCurrentTime()>.2||d.isLive&&p.getPlayerState()===1)villa.info(Math.round(l),String(d.title||''));
})();]]

local function ouvrir(id, video, position)
    fermer(id)
    local p = vgui.Create("DHTML")
    if not IsValid(p) then return end
    local l = { panneau = p, video = video, ne = RealTime() }
    ouverts[id] = l
    p:SetSize(LARGE, HAUT)
    p:SetPos(0, 0)
    p:SetPaintedManually(true)
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    p.ConsoleMessage = function() end
    p.OnChildViewCreated = function() end -- une pub cliquée n'ouvre pas de page par-dessus le jeu
    p.OnDocumentReady = function(s)
        s:AddFunction("villa", "info", function(duree, titre)
            l.joue = true
            if l.dit or not duree then return end
            l.dit = true
            envoyer(id, "info", video .. "|" .. math.floor(tonumber(duree) or 0) .. "|" .. V.Tronquer(tostring(titre or ""), 120))
            V.NoterTitre(video, tostring(titre or ""))
        end)
        s:AddFunction("villa", "bloque", function(b) l.bloque = b == true end)
        s:AddFunction("villa", "erreur", function()
            if l.joue or l.rate then return end
            l.rate = true
            envoyer(id, "erreur", video)
        end)
        l.pret = true
    end
    p:OpenURL(PAGE .. "?v=" .. video .. "&timed=1" .. (position > 3 and "&start=" .. math.floor(position) or ""))
end

-- Titre du morceau donné par la radio (FIP n'en donne pas). Certaines radios l'écrivent encore en latin-1.
local function morceau(canal)
    local s = string.match(canal:GetTagsMeta() or "", "StreamTitle='(.-)';") or ""
    if not utf8.len(s) then s = string.gsub(s, "[\128-\255]", function(x) return utf8.char(string.byte(x)) end) end
    return V.Tronquer(string.Trim(s), 120)
end

-- Une radio est en direct : coupée ou en panne, on se rebranche au lieu de reprendre où on en était
local function suivreRadio(id, l, vol, t)
    local c = l.canal
    if IsValid(c) and c:GetState() ~= GMOD_CHANNEL_STOPPED then
        if vol ~= l.vol then l.vol = vol c:SetVolume(vol / 100) end
        if c:GetState() ~= GMOD_CHANNEL_STALLED then l.vue = t elseif t - l.vue > 8 then c:Stop() l.canal, l.rate = nil, true return end
        if t > (l.lu or 0) then l.lu, l.morceau = t + 2, morceau(c) end
        return
    end
    if t < (l.essai or 0) then return end
    l.essai, l.rate, l.canal = t + 12, l.rate or l.essai ~= nil, nil
    l.vol = vol
    sound.PlayURL(V.RadioDe(l.video).url, "noplay", function(neuf)
        if not IsValid(neuf) then l.rate = true return end
        if ouverts[id] ~= l or IsValid(l.canal) then neuf:Stop() return end -- changé ou coupé pendant le branchement
        l.canal, l.rate, l.vue = neuf, false, RealTime()
        neuf:SetVolume(l.vol / 100)
        neuf:Play()
    end)
end

-- Volume entendu d'ici
local function volume(a, d)
    local o, oeil = d:GetPos(), EyePos()
    local x, y, z = oeil.x - o.x, oeil.y - o.y, oeil.z - o.z
    local dist = math.sqrt((x - a.son.x) ^ 2 + (y - a.son.y) ^ 2 + (z - a.son.z) ^ 2)
    local f = math.Clamp(1 - (dist - a.pres) / (a.loin - a.pres), 0, 1) ^ 1.7
    if not a.chez(x, y) then f = f * .3 end
    return f
end

local prochain = 0
hook.Add("Think", "SunsetVilla.Media", function()
    local t = RealTime()
    if t < prochain then return end
    prochain = t + .2
    local d = V.Decor()
    local ici = d and V.Dedans(d)
    if not ici and not next(ouverts) then return end
    for id, a in pairs(APPAREILS) do
        local l = ouverts[id]
        if not ici then
            if l then fermer(id) end
        else
            local video, depart, pause = V.EtatMedia(id)
            local position, radio = pause >= 0 and pause or CurTime() - depart, V.RadioDe(video)
            local muet = not system.HasFocus() and GetConVar("snd_mute_losefocus"):GetBool()
            local v = muet and 0 or math.Round(V.VolumeMedia(id) * volume(a, d))
            if video == "" or radio and pause >= 0 or not radio and not POSSIBLE then
                if l then fermer(id) end
            elseif radio then
                if not l or l.video ~= video then
                    fermer(id)
                    l = { video = video }
                    ouverts[id] = l
                end
                suivreRadio(id, l, v, t)
            elseif not l or l.video ~= video or not IsValid(l.panneau) then
                ouvrir(id, video, math.max(0, position))
            elseif l.pret and IsValid(l.panneau) then
                local js = "if(window.MediaPlayer){"
                if v ~= l.vol or t - (l.redit or 0) > 2 then l.vol, l.redit = v, t js = js .. "MediaPlayer.setVolume(" .. v .. ");" end
                if (pause >= 0) ~= (l.pause or false) then l.pause = pause >= 0 js = js .. (l.pause and "window.villaPause=true;MediaPlayer.pause();" or "window.villaPause=false;MediaPlayer.play();") end
                if pause < 0 and t - l.ne > 4 and t - (l.cale or 0) > 5 then l.cale = t js = js .. "if(Date.now()-(window.villaAvance||0)<1500)MediaPlayer.seek(" .. math.Round(math.max(0, position), 1) .. ");" end
                js = js .. "}"
                if not l.regle or t - l.regle > 1 then l.regle = t js = js .. SURVEILLE end
                l.panneau:RunJavascript(js)
            end
        end
    end
end)

-- Quelque chose passe sur cet appareil (pour les lumières de la sono)
function V.MediaJoue(id)
    if not V.Decor() then return false end
    local video, _, pause = V.EtatMedia(id)
    return video ~= "" and pause < 0
end

-- Radio en cours sur cet appareil, morceau (ou ""), et vrai si elle ne répond pas
function V.RadioEnCours(id)
    local r, l = V.RadioDe((V.EtatMedia(id))), ouverts[id]
    return r, l and l.morceau or "", l ~= nil and l.rate == true
end

function V.MediaBloque(id) return ouverts[id] ~= nil and ouverts[id].bloque == true end

-- Le menu montre le vrai lecteur, posé dans sa fenêtre : on peut cliquer dedans (passer une pub). Sans parent : il repart sur la télé.
function V.VideoDans(id, parent, x, y, l, h)
    local q = ouverts[id]
    local p = q and q.panneau
    if not IsValid(p) then return false end
    if q.dans ~= parent then
        q.dans, q.place = parent, nil
        p:SetParent(parent or vgui.GetWorldPanel())
        p:SetPaintedManually(parent == nil)
        p:SetMouseInputEnabled(parent ~= nil)
        p:SetZPos(parent and 50 or 0)
        if not parent then x, y, l, h = 0, 0, LARGE, HAUT end
    end
    local place = x .. " " .. y .. " " .. l .. " " .. h
    if q.place ~= place then
        q.place = place
        p:SetPos(x, y)
        p:SetSize(l, h)
    end
    return true
end

-- Une pub bloque la vidéo : petit rappel quand on est à côté
hook.Add("HUDPaint", "SunsetVilla.Pub", function()
    if not next(ouverts) then return end
    local d = V.Decor()
    if not d or V.EnJeu() then return end
    for id, l in pairs(ouverts) do
        if l.bloque and not l.dans and EyePos():DistToSqr(d:GetPos() + APPAREILS[id].son) < 160000 then
            V.UI.Polices()
            V.TexteJeu("Une pub ? E sur " .. (id == "tele" and "la télé" or "la chaîne hi-fi") .. ", puis clique sur « Passer »", "Petit", ScrW() / 2, ScrH() - V.UI.U(98))
            return
        end
    end
end)

-- Appelé par les vitres (entities/sunset_villa_vitre.lua) : l'image sur la télé
function V.DessinerMedias()
    local d = V.Decor()
    if not d then return end
    for id, l in pairs(ouverts) do
        local e = APPAREILS[id].ecran
        if e and IsValid(l.panneau) and (l.joue or l.pret and RealTime() - l.ne > 3) then -- pub comprise
            local pos = d:GetPos() + e[1]
            if EyePos().x < pos.x and EyePos():DistToSqr(pos) < 1440000 then
                l.panneau:UpdateHTMLTexture()
                local mat = l.panneau:GetHTMLMaterial()
                if mat then
                    local pl, ph = l.panneau:GetSize() -- plus petit quand il est dans le menu
                    local ech = e[3] / LARGE
                    cam.Start3D2D(pos, e[2], ech)
                    surface.SetDrawColor(255, 255, 255)
                    surface.SetMaterial(mat)
                    surface.DrawTexturedRectUV(0, 0, LARGE, HAUT, 0, 0, pl / mat:Width(), ph / mat:Height())
                    cam.End3D2D()
                end
            end
        end
    end
end

-- ------------------------------------------------------------ derniers titres, gardés sur le PC du joueur
local FICHIER = "sunset_villa_titres.json"
local titres
local function lireTitres()
    if not titres then titres = util.JSONToTable(file.Read(FICHIER, "DATA") or "[]") or {} end
    return titres
end
V.Titres = lireTitres
function V.NoterTitre(video, titre)
    if titre == "" then return end
    local L = lireTitres()
    for i = #L, 1, -1 do if not istable(L[i]) or L[i].v == video then table.remove(L, i) end end
    table.insert(L, 1, { v = video, t = V.Tronquer(titre, 120) })
    while #L > 12 do table.remove(L) end
    file.Write(FICHIER, util.TableToJSON(L))
end

-- ------------------------------------------------------------ menu
local UI = V.UI
local CLAIR, GRIS, OR, LIGNE = UI.CLAIR, UI.GRIS, UI.OR, UI.LIGNE
local couper, bouton = UI.Couper, UI.Bouton
local menu

function V.MenuMedia(id)
    local u = UI.U
    local radios = V.MediaParNom[id].radios and V.Radios or {}
    local bas = #radios > 0 and 24 + math.ceil(#radios / 4) * 32 or 0 -- place prise par les radios
    local f = UI.Fenetre(V.MediaParNom[id].texte, 470, 398 + bas)
    menu = f
    f.Id = id
    f.Dessin = function(s, l)
        local video, _, pause, titre, n = V.EtatMedia(id)
        local r, joue, rate = V.RadioEnCours(id)
        local txt = r and (rate and "Cette radio ne répond pas, nouvel essai..." or joue ~= "" and r.nom .. " : " .. joue or titre) or not POSSIBLE and #radios > 0 and "Choisis une radio. YouTube demande le GMod 64 bits." or not POSSIBLE and "Il faut le GMod 64 bits (Steam > Propriétés > Bêtas > x86-64)." or video == "" and "Rien en cours. Colle un lien YouTube." or titre == "" and "Chargement..." or titre
        draw.SimpleText(couper(txt, "SunsetVilla.MMoyen", l - u(40)), "SunsetVilla.MMoyen", u(20), u(58), video == "" and GRIS or OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local note = s.Note and s.NoteFin > RealTime() and s.Note or n > 0 and n .. " dans la file d'attente" or pause >= 0 and video ~= "" and "En pause" or ""
        if note ~= "" then draw.SimpleText(note, "SunsetVilla.MPetit", l - u(54), u(26), GRIS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
    end

    local e = vgui.Create("DTextEntry", f)
    e:SetPos(u(20), u(82))
    e:SetSize(u(430), u(36))
    e:SetFont("SunsetVilla.MMoyen")
    e:SetUpdateOnType(true)
    e.Paint = function(s, l, h)
        draw.RoundedBox(7, 0, 0, l, h, Color(255, 255, 255, s:HasFocus() and 24 or 15))
        if s:GetText() == "" and not s:HasFocus() then draw.SimpleText("Lien YouTube (Ctrl+V)", "SunsetVilla.MMoyen", u(10), h / 2, GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        s:DrawTextEntryText(CLAIR, OR, CLAIR)
    end
    local function lien(ordre, v)
        v = v or e:GetText()
        if not V.LireLien(v) then f.Note, f.NoteFin = "Ce n'est pas un lien YouTube.", RealTime() + 4 return end
        envoyer(id, ordre, v)
        e:SetText("")
    end
    e.OnEnter = function() lien("lire") end
    local L = {
        { "Lire", function() lien("lire") end, true, 20, 126, 138 }, { "À la suite", function() lien("file") end, false, 166, 126, 138 }, { "Suivant", function() envoyer(id, "suivant") end, false, 312, 126, 138 },
        { function() local _, _, p = V.EtatMedia(id) return p >= 0 and "Reprendre" or "Pause" end, function() envoyer(id, "pause") end, false, 20, 168, 138 }, { "Arrêter", function() envoyer(id, "stop") end, false, 166, 168, 138 },
    }
    for _, b in ipairs(L) do local q = bouton(f, b[1], b[2], b[3]) q:SetPos(u(b[4]), u(b[5])) q:SetSize(u(b[6]), u(34)) end

    local g = vgui.Create("DPanel", f) -- volume : le même pour tout le groupe
    local vol, envoi
    g:SetPos(u(312), u(168))
    g:SetSize(u(138), u(34))
    g:SetCursor("hand")
    local function regler(s) local px = s:CursorPos() vol = math.Clamp(math.Round(px / s:GetWide() * 100), 0, 100) if RealTime() > (envoi or 0) then envoi = RealTime() + .2 envoyer(id, "volume", tostring(vol)) end end
    g.OnMousePressed = function(s) s.Tire = true s:MouseCapture(true) regler(s) end
    g.OnMouseReleased = function(s) s.Tire = false s:MouseCapture(false) envoyer(id, "volume", tostring(vol)) end
    g.OnCursorMoved = function(s) if s.Tire then regler(s) end end
    g.Paint = function(s, l, h)
        local v = s.Tire and vol or V.VolumeMedia(id)
        draw.RoundedBox(7, 0, 0, l, h, Color(255, 255, 255, 15))
        if v > 4 then draw.RoundedBox(7, 0, 0, l * v / 100, h, Color(226, 182, 104, 80)) end
        draw.SimpleText("Volume " .. v .. " %", "SunsetVilla.MPetit", l / 2, h / 2, CLAIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local function intertitre(y, txt)
        local t = vgui.Create("DLabel", f)
        t:SetPos(u(20), u(y))
        t:SetFont("SunsetVilla.MPetit")
        t:SetTextColor(GRIS)
        t:SetText(txt)
        t:SizeToContents()
    end
    if bas > 0 then intertitre(212, "Radios sans pub") end
    for i, r in ipairs(radios) do
        local b = bouton(f, r.nom, function() envoyer(id, "lire", r.cle) end, function() return (V.EtatMedia(id)) == r.cle end)
        b:SetPos(u(20 + (i - 1) % 4 * 109), u(232 + math.floor((i - 1) / 4) * 32))
        b:SetSize(u(103), u(28))
    end
    intertitre(212 + bas, "Mes derniers titres")
    for i, q in ipairs(lireTitres()) do
        if i > 6 then break end
        local b = vgui.Create("DButton", f)
        b:SetPos(u(20), u(232 + bas + (i - 1) * 26))
        b:SetSize(u(430), u(24))
        b:SetText("")
        local txt = couper(tostring(q.t), "SunsetVilla.MPetit", u(410))
        b.Paint = function(s, l, h)
            draw.RoundedBox(5, 0, 0, l, h, s:IsHovered() and Color(255, 255, 255, 26) or LIGNE)
            draw.SimpleText(txt, "SunsetVilla.MPetit", u(10), h / 2, CLAIR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() lien("lire", tostring(q.v)) end
        b.DoRightClick = function() lien("file", tostring(q.v)) end
        b:SetTooltip("Clic : lire. Clic droit : à la suite.")
    end
end

net.Receive("SunsetVilla.Media", function()
    local id, txt = net.ReadString(), net.ReadString()
    if not V.MediaParNom[id] then return end
    if txt == "" then V.MenuMedia(id) return end
    if V.NoterMenu and V.NoterMenu(id, txt) then return end
    if IsValid(menu) and menu.Id == id then menu.Note, menu.NoteFin = txt, RealTime() + 4 else chat.AddText(Color(226, 182, 104), "[Villa] ", color_white, txt) end
end)

