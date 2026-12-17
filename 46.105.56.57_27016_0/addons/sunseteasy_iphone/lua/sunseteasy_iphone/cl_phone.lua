-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_phone.lua
--[[
    SunsetEasyRP - iPhone
    Client : panneau DHTML (bas droite), pont Lua <-> JS, sons, toasts HUD,
             mode photo (viseur plein ecran) et cache disque des photos

    Clients 32 bits (SunsetUI.UseLua) : AUCUNE page DHTML, le telephone est
    dessine en Lua par cl_phone_lua.lua (meme glissement, memes donnees via
    Push -> SunsetPhone.LuaSP, memes actions via SunsetPhone.Bridge).

    Le DHTML est cree UNE fois et glisse selon l'etat
      - arme rangee        : cache sous le bord de l'ecran
      - telephone en main  : depasse du bas de l'ecran (Config.PeekFraction), verrouille
      - ouvert (clic)      : remonte entierement, devient cliquable (popup)
      - mode photo         : entierement cache, seul le viseur HUD est affiche
    Il n'est un popup avec entrees souris/clavier QUE lorsqu'il est ouvert ; ferme, les
    entrees sont coupees (le curseur disparait) mais la page reste affichee.

    Reglages et notes sont stockes cote client dans data/sunseteasy_iphone/,
    les photos deja vues dans data/sunseteasy_iphone/photos/ (voir plus bas).
]]--

SunsetPhone = SunsetPhone or {}
local C = SunsetPhone.Config

SunsetPhone.ASSETS = "asset://garrysmod/materials/sunseteasy_iphone/"
SunsetPhone.Toasts = SunsetPhone.Toasts or {}
SunsetPhone.Downloading = SunsetPhone.Downloading or {}

local tDefaultSettings = {
    wallpaper = C.DefaultWallpaper,
    silent    = false,
    sounds    = true,
    blur      = true,     -- leger flou du fond sur l'accueil, pour lire les icones
    streamer  = false,
    airplane  = false,
    notifs    = {},       -- [app] = false pour couper les notifications de cette app
}

-- =====================================================================
-- Fichiers client

file.CreateDir("sunseteasy_iphone")
file.CreateDir("sunseteasy_iphone/photos")

local function LoadJSON(sName, tDefault)
    local sData = file.Read("sunseteasy_iphone/" .. sName, "DATA")
    local tData = sData and util.JSONToTable(sData)
    if not istable(tData) then return table.Copy(tDefault) end
    return tData
end

local function SaveJSON(sName, tData)
    file.Write("sunseteasy_iphone/" .. sName, util.TableToJSON(tData or {}))
end

SunsetPhone.Settings = SunsetPhone.Settings or LoadJSON("settings.json", tDefaultSettings)
SunsetPhone.Notes = SunsetPhone.Notes or LoadJSON("notes.json", {})

-- =====================================================================
-- Cache disque
--
-- Par defaut on ne stocke RIEN chez le joueur : les photos sont affichees
-- directement depuis Discord, et le serveur redemande un lien frais quand
-- l'ancien a expire (sv_photos.lua). Inutile d'accumuler des milliers de
-- fichiers dans data/ pour des images qu'on ne regarde qu'une fois.
--
-- Deux exceptions reglables :
--   Config.PhotoCacheMax  > 0 : garde les N dernieres photos vues
--   Config.AvatarCacheMax > 0 : garde les avatars de contacts (petits, peu nombreux,
--                               affiches en permanence dans les listes)

local CACHE_DIR = "sunseteasy_iphone/photos"

-- Une cle "av<numero>" designe l'avatar d'un contact, un nombre une photo
local function IsAvatarKey(vKey)
    return isstring(vKey) and vKey:sub(1, 2) == "av"
end

function SunsetPhone:CacheAllowed(vKey)
    if IsAvatarKey(vKey) then return (C.AvatarCacheMax or 0) > 0 end
    return (C.PhotoCacheMax or 0) > 0
end

-- La cle est l'id d'une photo, ou "av<numero>" pour l'avatar d'un contact
function SunsetPhone:PhotoPath(vKey)
    local sKey = tostring(vKey or "0"):gsub("[^%w_]", "")
    if sKey == "" then sKey = "0" end
    return CACHE_DIR .. "/" .. sKey .. ".jpg"
end

function SunsetPhone:PhotoLocalUrl(vKey)
    return "asset://garrysmod/data/" .. self:PhotoPath(vKey)
end

function SunsetPhone:HasPhoto(vKey)
    return file.Exists(self:PhotoPath(vKey), "DATA")
end

-- Applique les limites : efface ce qui depasse, et tout ce qui n'est plus autorise
function SunsetPhone:PurgePhotoCache()
    local tFiles = file.Find(CACHE_DIR .. "/*.jpg", "DATA", "datedesc")
    if not istable(tFiles) then return end

    local iPhotos, iAvatars = 0, 0
    local iMaxPhotos = C.PhotoCacheMax or 0
    local iMaxAvatars = C.AvatarCacheMax or 0

    for _, sFile in ipairs(tFiles) do
        local bAvatar = sFile:sub(1, 2) == "av"
        local bKeep
        if bAvatar then
            iAvatars = iAvatars + 1
            bKeep = iAvatars <= iMaxAvatars
        else
            iPhotos = iPhotos + 1
            bKeep = iPhotos <= iMaxPhotos
        end
        if not bKeep then file.Delete(CACHE_DIR .. "/" .. sFile) end
    end
end

-- Telecharge la photo pour la garder en local, puis dit au JS d'utiliser le fichier
function SunsetPhone:DownloadPhoto(iId, sUrl)
    if iId == nil or not isstring(sUrl) or sUrl == "" then return end
    if not self:CacheAllowed(iId) then return end
    if self.Downloading[iId] or self:HasPhoto(iId) then return end
    self.Downloading[iId] = true

    http.Fetch(sUrl, function(sBody, iSize, tHeaders, iCode)
        SunsetPhone.Downloading[iId] = nil
        if iCode ~= 200 or not isstring(sBody) then return end
        if sBody:sub(1, 3) ~= "\255\216\255" then return end -- pas un JPEG
        if #sBody > 8 * 1024 * 1024 then return end

        file.Write(SunsetPhone:PhotoPath(iId), sBody)
        SunsetPhone:PurgePhotoCache()
        SunsetPhone:Push("photoUrl", { id = iId, url = SunsetPhone:PhotoLocalUrl(iId) })
    end, function()
        SunsetPhone.Downloading[iId] = nil
    end)
end

-- URL a afficher maintenant : le fichier local s'il existe, sinon le lien Discord
-- (et on lance le telechargement en fond pour la prochaine fois)
function SunsetPhone:ResolvePhoto(iId, sUrl)
    if self:CacheAllowed(iId) and self:HasPhoto(iId) then
        return self:PhotoLocalUrl(iId), sUrl
    end
    self:DownloadPhoto(iId, sUrl)
    return sUrl or "", sUrl
end

-- =====================================================================
-- Sons

local function CanPlay(sKey)
    local tSettings = SunsetPhone.Settings
    if tSettings.sounds == false then return false end
    if tSettings.airplane and (sKey == "ring" or sKey == "sms" or sKey == "dial") then return false end
    if tSettings.silent and (sKey == "ring" or sKey == "sms") then return false end
    return true
end

function SunsetPhone:PlaySound(sKey)
    local sPath = C.Sounds[sKey]
    -- Sonnerie achetee dans la boutique : elle prend la place de la sonnerie livree
    if sKey == "ring" and isstring(self.Settings.ringtone) and self.Settings.ringtone ~= "" then
        sPath = self.Settings.ringtone
    end
    if not sPath or not CanPlay(sKey) then return end
    surface.PlaySound(sPath)
end

-- Boucle de sonnerie (appel entrant) ou de tonalite (appel sortant)
function SunsetPhone:StartLoop(sKey)
    self:StopLoop()
    if not CanPlay(sKey) then return end
    local iInterval = (sKey == "ring") and C.RingLoop or C.DialLoop
    if sKey == "ring" and (tonumber(self.Settings.ringsecs) or 0) > 0 then
        iInterval = tonumber(self.Settings.ringsecs)
    end
    self:PlaySound(sKey)
    timer.Create("SunsetPhone:Loop", iInterval, 0, function()
        SunsetPhone:PlaySound(sKey)
    end)
end

function SunsetPhone:StopLoop()
    timer.Remove("SunsetPhone:Loop")
end

-- =====================================================================
-- Etat et position du telephone

function SunsetPhone:GetScreenSize()
    local iHeight = math.floor(ScrH() * C.ScreenHeight)
    local iWidth = math.floor(iHeight * 0.462)
    return iWidth, iHeight
end

function SunsetPhone:IsOpen()
    return IsValid(self.vFrame)
end

-- Client 32 bits (SunsetUI) : la page du telephone est un gros navigateur
-- Chromium qui epuise l'espace memoire du jeu et le fait planter. Le
-- telephone est alors dessine en Lua pur (cl_phone_lua.lua) et AUCUNE page
-- DHTML n'est creee. Meme protocole : Push -> SunsetPhone.LuaSP, actions ->
-- SunsetPhone.Bridge. Les clients 64 bits gardent la page HTML.
function SunsetPhone:UseLuaPhone()
    return SunsetUI ~= nil and SunsetUI.UseLua ~= nil and SunsetUI.UseLua() == true
        and self.LuaPhone ~= nil and self.LuaPhone.Ensure ~= nil
end

-- Le joueur a-t-il le telephone en main ?
function SunsetPhone:IsDeployed()
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:Alive() then return false end
    local eWeapon = pPlayer:GetActiveWeapon()
    return IsValid(eWeapon) and eWeapon:GetClass() == C.WeaponClass
end

function SunsetPhone:GetScreenX()
    local iWidth = self:GetScreenSize()
    return ScrW() - iWidth - math.floor(ScrH() * C.ScreenMargin)
end

-- Ordonnee cible : ouvert = entierement visible, en main = depasse du bas, sinon cache.
-- Un autre menu ouvert (curseur visible) ou le mode photo cachent le telephone.
function SunsetPhone:GetTargetY()
    local _, iHeight = self:GetScreenSize()
    if self:IsOpen() then
        return ScrH() - iHeight - math.floor(ScrH() * C.ScreenMargin)
    end
    if self.bCameraMode then
        return ScrH() + 8
    end
    if self:IsDeployed() and not vgui.CursorVisible() and not self:IsBlocked32() then
        return ScrH() - math.floor(iHeight * C.PeekFraction)
    end
    return ScrH() + 8
end

-- Client 32 bits (SunsetUI) : telephone Lua, construit seulement a
-- l'ouverture, donc pas d'ecran "en main" qui depasse du bas.
function SunsetPhone:IsBlocked32()
    return SunsetUI and SunsetUI.UseLua() or false
end

function SunsetPhone:NotifyBlocked32()
    if (self.fNextBlockMsg or 0) > RealTime() then return end
    self.fNextBlockMsg = RealTime() + 3
    surface.PlaySound("buttons/button10.wav")
    chat.AddText(Color(255, 122, 72), "[Téléphone] ", color_white, "Ton jeu est lancé en 32 bits : le téléphone n'est disponible qu'en 64 bits.")
    chat.AddText(Color(255, 194, 75), "Quitte le jeu, lance Garry's Mod depuis Steam et choisis \"Play Garry's Mod (64-bit)\".")
    notification.AddLegacy("Téléphone disponible uniquement en 64 bits", NOTIFY_ERROR, 5)
end

-- Glissement du telephone (chaque frame)
hook.Add("Think", "SunsetPhone:Slide", function()
    -- Le mode photo s'arrete si le telephone n'est plus en main
    if SunsetPhone.bCameraMode and not SunsetPhone:IsDeployed() then
        SunsetPhone:ExitCamera(false)
    end

    local bLua = SunsetPhone:UseLuaPhone()
    local tLua = SunsetPhone.LuaPhone
    local iTarget = SunsetPhone:GetTargetY()
    local vPanel
    if bLua then
        -- Telephone Lua : une page DHTML ne doit jamais exister (convar basculee en jeu)
        if IsValid(SunsetPhone.vHTML) and not SunsetPhone:IsOpen() then SunsetPhone:DestroyPanel() end
        -- le panneau n'est cree que lorsqu'il doit se montrer (ouvert ou en main)
        vPanel = tLua.GetPanel(iTarget < ScrH())
    else
        if tLua and IsValid(tLua.vPhone) and not SunsetPhone:IsOpen() then tLua.Destroy() end
        vPanel = SunsetPhone.vHTML
    end
    if not IsValid(vPanel) then return end

    -- Changement de metier : la grille d'accueil doit suivre
    local iTeam = LocalPlayer():Team()
    if (bLua or SunsetPhone.bReady) and SunsetPhone.iLastTeam ~= iTeam then
        SunsetPhone.iLastTeam = iTeam
        SunsetPhone:Push("apps", { apps = SunsetPhone:GetApps(iTeam) })
    end

    local fY = SunsetPhone.fY or iTarget
    if math.abs(iTarget - fY) < 0.5 then
        fY = iTarget
    else
        fY = Lerp(math.min(1, FrameTime() * C.SlideSpeed), fY, iTarget)
    end
    SunsetPhone.fY = fY

    vPanel:SetPos(SunsetPhone:GetScreenX(), math.Round(fY))

    -- Reste au-dessus des notifications et autres panneaux crees apres lui
    if fY < ScrH() then vPanel:MoveToFront() end

    -- Telephone Lua range hors de l'ecran : plus rien a dessiner
    if bLua then
        tLua.SetHidden(not SunsetPhone:IsOpen() and fY >= ScrH())
        return
    end

    -- SUNSET PERF 24/09/2026 : telephone range (glissement fini, hors ecran, ecran ferme) :
    -- panneau cache et page en pause (animations CSS, horloge). Sons, sonnerie, toasts et
    -- donnees poussees restent geres cote Lua / QueueJavascript : rien ne se perd.
    SunsetPhone:SetSleeping(SunsetPhone.bReady and not SunsetPhone:IsOpen() and fY >= ScrH())
end)

-- SUNSET PERF 24/09/2026 : met en veille / reveille la page DHTML (un seul appel par changement)
function SunsetPhone:SetSleeping(bSleep)
    bSleep = bSleep == true
    if bSleep == (self.bSleeping == true) then return end
    local vHTML = self.vHTML
    if not IsValid(vHTML) then return end
    self.bSleeping = bSleep
    if bSleep then
        self:JS("window.SP&&SP.sleep&&SP.sleep();")
        vHTML:SetVisible(false)
    else
        vHTML:SetVisible(true)
        self:JS("window.SP&&SP.wake&&SP.wake();")
    end
end

-- =====================================================================
-- Pont JS

function SunsetPhone:JS(sCode)
    if not IsValid(self.vHTML) then return end
    self.vHTML:QueueJavascript(sCode)
end

-- Pousse une table au JS : window.SP.<fonction>(table), en morceaux (limite de QueueJavascript)
-- Telephone Lua : la fonction SunsetPhone.LuaSP.<fonction> equivalente est appelee
-- directement (les fonctions sans equivalent Lua sont ignorees)
function SunsetPhone:Push(sFunction, tData)
    if self:UseLuaPhone() then
        local fcLua = self.LuaSP and self.LuaSP[sFunction]
        if fcLua then
            local bOk, sErr = pcall(fcLua, tData or {})
            if not bOk then ErrorNoHalt("[SunsetPhone] LuaSP." .. tostring(sFunction) .. " : " .. tostring(sErr) .. "\n") end
        end
        return
    end
    if not IsValid(self.vHTML) then return end
    local sJson = util.TableToJSON(tData or {})
    self:JS("window.__spbuf='';")
    local iChunk = 4096
    for i = 1, #sJson, iChunk do
        local sPart = sJson:sub(i, i + iChunk - 1):gsub("\\", "\\\\"):gsub("'", "\\'")
        self:JS("window.__spbuf+='" .. sPart .. "';")
    end
    self:JS(("window.SP&&SP.%s&&SP.%s(JSON.parse(window.__spbuf));"):format(sFunction, sFunction))
end

function SunsetPhone:BuildHTML()
    local sAssets = self.ASSETS
    return (self.HTML:gsub("__ASSETS__", function() return sAssets end))
end

-- Donnees d'initialisation (apps, fonds, reglages, notes, services)
function SunsetPhone:GetInitData()
    local tServices = {}
    if istable(CONFIG_SERVICES) and istable(CONFIG_SERVICES.Settings) then
        for sName, tService in pairs(CONFIG_SERVICES.Settings) do
            tServices[#tServices + 1] = { id = sName, name = sName, desc = tService.Description or "", price = tService.price or 0 }
        end
        table.sort(tServices, function(a, b) return a.name < b.name end)
    end

    return {
        apps       = self:GetApps(LocalPlayer():Team()),
        wallpapers = C.Wallpapers,
        settings   = self.Settings,
        notes      = self.Notes,
        services   = tServices,
        carrier    = C.Carrier,
        version    = C.Version,
        prRefresh  = C.PrinterRefresh or 4,
        me         = { name = LocalPlayer():Nick(), number = LocalPlayer():GetNWString("SunsetPhoneNumber", "") },
    }
end

-- Annuaire : joueurs connectes avec leur numero
function SunsetPhone:GetDirectory()
    if not C.PublicDirectory then return {} end
    local tList = {}
    for _, pPlayer in ipairs(player.GetAll()) do
        local sNumber = pPlayer:GetNWString("SunsetPhoneNumber", "")
        if sNumber ~= "" and pPlayer ~= LocalPlayer() then
            tList[#tList + 1] = { name = pPlayer:Nick(), number = sNumber, job = team.GetName(pPlayer:Team()) }
        end
    end
    table.sort(tList, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
    return tList
end

local TellAirplane   -- defini juste apres

local function RequestSync()
    net.Start("SunsetPhone:Action")
        net.WriteUInt(SunsetPhone.ACT_SYNC, 8)
    net.SendToServer()
    -- Chaque synchro rappelle l'etat de la ligne : une reconnexion ne doit pas
    -- rouvrir le telephone d'un joueur qui l'avait coupe.
    TellAirplane()
end

-- Copie des reglages en base, pour que le telephone web les retrouve
local function SendPrefs()
    net.Start("SunsetPhone:Action")
        net.WriteUInt(SunsetPhone.ACT_PREFS, 8)
        net.WriteString(util.TableToJSON(SunsetPhone.Settings or {}))
    net.SendToServer()
end

-- Annonce le mode avion au serveur : sans ca il continuerait a faire sonner
function TellAirplane()
    net.Start("SunsetPhone:Action")
        net.WriteUInt(SunsetPhone.ACT_AIRPLANE, 8)
        net.WriteString(SunsetPhone.Settings.airplane and "1" or "0")
    net.SendToServer()
end
SunsetPhone.TellAirplane = TellAirplane

local function SendAction(iAction, ...)
    net.Start("SunsetPhone:Action")
        net.WriteUInt(iAction, 8)
        for _, sArg in ipairs({ ... }) do
            net.WriteString(tostring(sArg))
        end
    net.SendToServer()
end

-- =====================================================================
-- Pont commun : actions de la page (gmod.*) et du telephone Lua
--
-- Chaque fonction porte le nom de la fonction gmod.* appelee par le JS : la page
-- DHTML les enregistre telles quelles (EnsurePanel), le telephone Lua
-- (cl_phone_lua.lua) les appelle directement. Le protocole serveur est donc
-- identique dans les deux versions.

SunsetPhone.Bridge = SunsetPhone.Bridge or {}
local Bridge = SunsetPhone.Bridge

function Bridge.Close()
    SunsetPhone:Close()
end

function Bridge.PlaySound(sKey)
    SunsetPhone:PlaySound(tostring(sKey))
end

function Bridge.Sync()
    RequestSync()
end

function Bridge.SmsReact(sId, sKind)
    SendAction(SunsetPhone.ACT_SMS_REACT, tostring(sId), tostring(sKind or ""))
end

function Bridge.SendSMS(sNumber, sText)
    SendAction(SunsetPhone.ACT_SMS, sNumber, sText)
end

function Bridge.AddContact(sNumber, sName)
    SendAction(SunsetPhone.ACT_CONTACT_ADD, sNumber, sName)
end

function Bridge.RemoveContact(sNumber)
    SendAction(SunsetPhone.ACT_CONTACT_DEL, sNumber)
end

function Bridge.Call(sNumber)
    SendAction(SunsetPhone.ACT_CALL, sNumber)
end

function Bridge.Answer()
    SendAction(SunsetPhone.ACT_ANSWER)
end
function Bridge.Hangup()
    SendAction(SunsetPhone.ACT_HANGUP)
end

-- Apps "command" : seule la commande declaree dans le registre est executee
function Bridge.RunApp(sAppId)
    for _, tApp in ipairs(SunsetPhone.Apps) do
        if tApp.id == sAppId and tApp.kind == "command" and isstring(tApp.command) then
            SunsetPhone:Close()
            timer.Simple(0.1, function() RunConsoleCommand(tApp.command) end)
            return
        end
    end
end

function Bridge.SaveSettings(sJson)
    local tData = util.JSONToTable(tostring(sJson))
    if not istable(tData) then return end
    local tNotifs = {}
    if istable(tData.notifs) then
        for sApp, bOn in pairs(tData.notifs) do
            if isstring(sApp) and bOn == false then tNotifs[sApp] = false end
        end
    end
    -- Records des jeux : uniquement des entiers positifs, cles courtes
    local tScores = {}
    if istable(tData.scores) then
        for sGame, iValue in pairs(tData.scores) do
            if isstring(sGame) and #sGame <= 16 and isnumber(iValue) then
                tScores[sGame] = math.Clamp(math.floor(iValue), 0, 10000000)
            end
        end
    end
    SunsetPhone.Settings = {
        wallpaper = isstring(tData.wallpaper) and tData.wallpaper or C.DefaultWallpaper,
        scores    = tScores,
        ringtone  = isstring(tData.ringtone) and tData.ringtone:sub(1, 120) or "",
        ringsecs  = isnumber(tData.ringsecs) and math.Clamp(math.floor(tData.ringsecs), 0, 120) or 0,
        silent    = tData.silent == true,
        sounds    = tData.sounds ~= false,
        blur      = tData.blur ~= false,
        streamer  = tData.streamer == true,
        airplane  = tData.airplane == true,
        notifs    = tNotifs,
    }
    SunsetPhone.Settings.updated = os.time()
    SaveJSON("settings.json", SunsetPhone.Settings)
    TellAirplane()
    SendPrefs()
end

-- La page demande le clavier quand elle en a besoin (champ de texte, jeu) ;
-- le reste du temps il reste au jeu : touche « parler », deplacements
function Bridge.Keyboard(bWant)
    SunsetPhone:WantKeyboard(bWant == true or bWant == "true")
end
function Bridge.CallOpt(sWhat, sOn)
    SendAction(SunsetPhone.ACT_CALL_OPT, tostring(sWhat), tostring(sOn))
end

function Bridge.SaveNotes(sJson)
    local tData = util.JSONToTable(tostring(sJson))
    if not istable(tData) then return end
    SunsetPhone.Notes = tData
    SaveJSON("notes.json", tData)
end

-- App Services : branche sur l'addon 911 (net "services_request")
function Bridge.ServiceCall(sGroup, sMessage)
    sGroup = tostring(sGroup)
    local tService = istable(CONFIG_SERVICES) and istable(CONFIG_SERVICES.Settings) and CONFIG_SERVICES.Settings[sGroup]
    if not tService or util.NetworkStringToID("services_request") == 0 then
        SunsetPhone:LocalNotify("services", "Services", "Service indisponible.")
        return
    end
    net.Start("services_request")
        net.WriteVector(LocalPlayer():GetPos())
        net.WriteString(sGroup)
        net.WriteString(string.sub(tostring(sMessage or ""), 1, 80))
        net.WriteString(tService.icon or "")
    net.SendToServer()
end

function Bridge.CopyText(sText)
    SetClipboardText(tostring(sText))
end

-- Lampe torche du joueur (meme commande que la touche F)
function Bridge.Flashlight()
    RunConsoleCommand("impulse", "100")
end

-- Numeros bloques
function Bridge.Block(sNumber, sOn)
    SendAction(SunsetPhone.ACT_BLOCK, sNumber, sOn)
end

-- Application X
function Bridge.XProfile(sHandle, sName, sPhotoId)
    SendAction(SunsetPhone.ACT_X_PROFILE, sHandle, sName, sPhotoId or "0")
end
function Bridge.XFeed(sView, sParam)
    SendAction(SunsetPhone.ACT_X_FEED, sView, sParam or "")
end
function Bridge.XPost(sText, sPhotoId, sReplyTo)
    SendAction(SunsetPhone.ACT_X_POST, sText, sPhotoId or "0", sReplyTo or "0")
end
function Bridge.XAction(sKind, sValue)
    SendAction(SunsetPhone.ACT_X_ACTION, sKind, sValue)
end
function Bridge.XThread(sId)
    SendAction(SunsetPhone.ACT_X_THREAD, sId)
end
function Bridge.XMod(sKind, sId)
    SendAction(SunsetPhone.ACT_X_MOD, sKind, sId)
end

-- Application Snap
function Bridge.SnapProfile(sHandle, sName, sPhotoId)
    SendAction(SunsetPhone.ACT_SNAP_PROFILE, sHandle, sName, sPhotoId or "0")
end
function Bridge.SnapList()
    SendAction(SunsetPhone.ACT_SNAP_LIST)
end
function Bridge.SnapFriend(sKind, sValue)
    SendAction(SunsetPhone.ACT_SNAP_FRIEND, sKind, sValue)
end
function Bridge.SnapSend(sKind, sTargets, sText)
    SendAction(SunsetPhone.ACT_SNAP_SEND, sKind, sTargets or "", sText or "")
end
function Bridge.SnapOpen(sId)
    SendAction(SunsetPhone.ACT_SNAP_OPEN, sId)
end
function Bridge.SnapChat(sTarget)
    SendAction(SunsetPhone.ACT_SNAP_CHAT, sTarget)
end

-- Application Printers
function Bridge.Printers()
    SendAction(SunsetPhone.ACT_PRINTERS)
end

-- Avis de recherche, securite, annonces, famille
function Bridge.Wanted()
    SendAction(SunsetPhone.ACT_WANTED)
end
function Bridge.Security()
    SendAction(SunsetPhone.ACT_SECURITY)
end
function Bridge.Ads(sCat, sQuery)
    SendAction(SunsetPhone.ACT_ADS, sCat or "", sQuery or "")
end
function Bridge.AdPost(sTitle, sText, sPrice, sCat, sPhoto)
    SendAction(SunsetPhone.ACT_AD_POST, sTitle, sText, sPrice, sCat, sPhoto or "0")
end
function Bridge.AdDelete(sId)
    SendAction(SunsetPhone.ACT_AD_DEL, sId)
end
function Bridge.Family()
    SendAction(SunsetPhone.ACT_FAMILY)
end
function Bridge.FamChat(sText)
    SendAction(SunsetPhone.ACT_FAM_CHAT, sText)
end

-- Boutique
function Bridge.Gov()
    SendAction(SunsetPhone.ACT_GOV)
end
function Bridge.GovRun()
    SendAction(SunsetPhone.ACT_GOV_RUN)
end
-- Darknet
function Bridge.Dark(sCat, sQuery)
    SendAction(SunsetPhone.ACT_DARK, sCat or "", sQuery or "")
end
function Bridge.DarkHandle(sHandle)
    SendAction(SunsetPhone.ACT_DARK_HANDLE, sHandle)
end
function Bridge.DarkPost(sTitle, sText, sPrice, sCat, sPhoto)
    SendAction(SunsetPhone.ACT_DARK_POST, sTitle, sText, sPrice, sCat, sPhoto or "0")
end
function Bridge.DarkDelete(sId)
    SendAction(SunsetPhone.ACT_DARK_DEL, sId)
end
function Bridge.DarkContact(sId)
    SendAction(SunsetPhone.ACT_DARK_MSG, sId)
end
function Bridge.GovVote(sIndex)
    SendAction(SunsetPhone.ACT_GOV_VOTE, sIndex)
end
function Bridge.Marley()
    SendAction(SunsetPhone.ACT_MARLEY)
end
function Bridge.MarleyAdopt(sName, sBreed)
    SendAction(SunsetPhone.ACT_MARLEY_ADOPT, sName, sBreed or "")
end
function Bridge.MarleyAct(sWhat, sArg)
    SendAction(SunsetPhone.ACT_MARLEY_ACT, sWhat, sArg or "")
end
function Bridge.Police()
    SendAction(SunsetPhone.ACT_POLICE)
end
function Bridge.PoliceFile(sId)
    SendAction(SunsetPhone.ACT_POLICE_FILE, sId)
end
function Bridge.Store()
    SendAction(SunsetPhone.ACT_STORE)
end
function Bridge.StoreBuy(sId, sArg)
    SendAction(SunsetPhone.ACT_STORE_BUY, sId, sArg or "")
end
function Bridge.StoreAdmin(sWhat, sId, sType, sName, sFile, sPrice, sSecs)
    SendAction(SunsetPhone.ACT_STORE_ADMIN, sWhat, sId, sType, sName, sFile, sPrice, sSecs or "0")
end
-- Ecouter une sonnerie avant de la choisir (purement local)
function Bridge.PlayRing(sPath)
    sPath = tostring(sPath or "")
    if sPath == "" then sPath = C.Sounds.ring end
    if sPath:find("%.%.") then return end
    surface.PlaySound(sPath)
end
-- Prise de vue reservee a Snap : la photo ne va pas dans la pellicule
function Bridge.SnapCamera(sSelfie)
    SunsetPhone:EnterCamera("snap", sSelfie)
end

-- Camera / Photos
function Bridge.Camera(sSelfie)
    SunsetPhone:EnterCamera(nil, sSelfie)
end
function Bridge.LoadPhotos()
    SendAction(SunsetPhone.ACT_PHOTOS)
end
function Bridge.DeletePhoto(sId)
    local iId = tonumber(sId)
    if iId and SunsetPhone:HasPhoto(iId) then file.Delete(SunsetPhone:PhotoPath(iId)) end
    SendAction(SunsetPhone.ACT_PHOTO_DEL, sId)
end
-- Carte de visite et AirDrop
function Bridge.SetCard(sName, sPhotoId)
    SendAction(SunsetPhone.ACT_CARD, sName, sPhotoId or "0")
end
function Bridge.AirdropNear()
    SendAction(SunsetPhone.ACT_AIRDROP_NEAR)
end
function Bridge.AirdropSend(sSteamID, sKind, sValue)
    SendAction(SunsetPhone.ACT_AIRDROP_SEND, sSteamID, sKind, sValue or "")
end
function Bridge.AirdropAnswer(sId, sAccept)
    SendAction(SunsetPhone.ACT_AIRDROP_ANS, sId, sAccept)
end

-- sIds : un ou plusieurs identifiants separes par des virgules (la page groupe
-- ses demandes, le serveur n'en accepte qu'une par 0,05 s)
function Bridge.PhotoUrl(sIds, sForce)
    local bForce = (sForce == true or sForce == "1" or sForce == "true")
    local tWanted = {}
    for sId in tostring(sIds or ""):gmatch("%d+") do
        local iId = tonumber(sId)
        if iId then
            -- Deja en cache : pas besoin de deranger le serveur (sauf si la
            -- page dit que l'image n'a pas pu etre chargee)
            if not bForce and SunsetPhone:HasPhoto(iId) then
                SunsetPhone:Push("photoUrl", { id = iId, url = SunsetPhone:PhotoLocalUrl(iId) })
            else
                tWanted[#tWanted + 1] = tostring(iId)
            end
        end
        if #tWanted >= 10 then break end
    end
    if #tWanted == 0 then return end
    SendAction(SunsetPhone.ACT_PHOTO_URL, table.concat(tWanted, ","), bForce and "1" or "0")
end

-- =====================================================================
-- Panneau

function SunsetPhone:EnsurePanel()
    if IsValid(self.vHTML) then return end
    -- 32 bits : telephone Lua, jamais de page DHTML
    if self:UseLuaPhone() then return end

    local iWidth, iHeight = self:GetScreenSize()

    -- Support plein ecran, transparent, sans aucune entree : il ne gene rien
    local vHolder = vgui.Create("DPanel")
    vHolder:SetSize(ScrW(), ScrH())
    vHolder:SetPos(0, 0)
    vHolder:SetMouseInputEnabled(false)
    vHolder:SetKeyboardInputEnabled(false)
    vHolder:SetZPos(32700)
    function vHolder:Paint() end
    self.vHolder = vHolder

    local vHTML = vgui.Create("DHTML", vHolder)
    vHTML:SetSize(iWidth, iHeight)
    vHTML:SetPos(self:GetScreenX(), ScrH() + 8)
    vHTML:SetMouseInputEnabled(false)
    vHTML:SetKeyboardInputEnabled(false)
    vHTML:SetAllowLua(false)
    self.vHTML = vHTML
    self.fY = ScrH() + 8
    self.bReady = false
    self.bSleeping = false -- SUNSET PERF 24/09/2026 : nouveau panneau = visible, page active

    function vHTML:ConsoleMessage(sMessage)
        if C.Debug then print("[SunsetPhone JS] " .. tostring(sMessage)) end
    end

    vHTML:AddFunction("gmod", "Ready", function()
        SunsetPhone.bReady = true
        SunsetPhone:Push("init", SunsetPhone:GetInitData())
        if SunsetPhone:IsOpen() then
            SunsetPhone:JS("window.SP&&SP.open();")
            RequestSync()
        end
    end)

    -- Toutes les autres fonctions gmod.* : le pont commun (voir plus haut)
    for sName, fcBridge in pairs(Bridge) do
        vHTML:AddFunction("gmod", sName, fcBridge)
    end

    vHTML:SetHTML(self:BuildHTML())
end

function SunsetPhone:Open()
    if self:IsOpen() then return end
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    -- Ouvrir l'ecran quitte le mode photo (sinon le telephone resterait cache)
    self.bCameraMode = false

    if C.RequireWeapon then
        local eWeapon = pPlayer:GetWeapon(C.WeaponClass)
        if not IsValid(eWeapon) then
            if DarkRP then DarkRP.notify(pPlayer, 1, 4, "Vous n'avez pas de téléphone.") end
            return
        end
        if pPlayer:GetActiveWeapon() ~= eWeapon then
            -- On sort d'abord le telephone (les autres le voient), puis on ouvre l'ecran
            input.SelectWeapon(eWeapon)
            self.iSelectTries = (self.iSelectTries or 0) + 1
            if self.iSelectTries <= 4 then
                timer.Simple(0.25, function() SunsetPhone:Open() end)
            else
                self.iSelectTries = 0
            end
            return
        end
    end
    self.iSelectTries = 0

    -- 32 bits : telephone Lua (cl_phone_lua.lua), aucune page DHTML
    local bLua = self:UseLuaPhone()
    if bLua then
        if IsValid(self.vHTML) then self:DestroyPanel() end
        if not self.LuaPhone.Ensure() then return end
    else
        self:EnsurePanel()
        self:SetSleeping(false) -- SUNSET PERF 24/09/2026 : reveil de la page avant l'ouverture
    end

    local iWidth, iHeight = self:GetScreenSize()

    -- Popup plein ecran transparent : clic en dehors du telephone = fermer
    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:SetZPos(32767)
    vFrame:MakePopup()
    vFrame:SetKeyboardInputEnabled(false) -- le clavier reste au jeu
    function vFrame:Paint() end
    function vFrame:OnMousePressed() SunsetPhone:Close() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then SunsetPhone:Close() end
    end
    function vFrame:Think()
        local pLocal = LocalPlayer()
        if not IsValid(pLocal) or not pLocal:Alive() then SunsetPhone:Close() return end
        if C.RequireWeapon and not SunsetPhone:IsDeployed() then SunsetPhone:Close() end
    end
    self.vFrame = vFrame
    -- Avertissement "menu 32 bits" (kit SunsetUI), téléphone Lua seulement
    if self:UseLuaPhone() and SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(vFrame) end

    -- Telephone Lua : il passe dans le popup, recoit les donnees d'init et la
    -- synchro (ce que fait la page sur Ready / open)
    if bLua then
        self.LuaPhone.Attach(vFrame)
        self.LuaPhone.OnOpen()
        RequestSync()
        return
    end

    -- Le DHTML devient un popup cliquable, avec le clavier (zones de texte)
    self.vHTML:SetParent(vFrame)
    self.vHTML:SetSize(iWidth, iHeight)
    self.vHTML:SetPos(self:GetScreenX(), math.Round(self.fY or ScrH()))
    self.vHTML:SetMouseInputEnabled(true)
    self.vHTML:MakePopup()
    -- Le clavier ne va a la page que si elle l'a demande (gmod.Keyboard) : sinon
    -- la touche « parler » et les deplacements restent au jeu, telephone en main
    self.vHTML:SetKeyboardInputEnabled(self.bWantKeyboard == true)

    if self.bReady then
        self:JS("window.SP&&SP.open();")
        RequestSync()
    end
end

function SunsetPhone:Close()
    if not self:IsOpen() then return end

    self:JS("window.SP&&SP.close();")

    -- Telephone Lua : retour sur son support, sans entree (il glisse vers le bas)
    local tLua = self.LuaPhone
    if tLua and (self:UseLuaPhone() or IsValid(tLua.vPhone)) then
        tLua.Detach()
        self.bWantKeyboard = false
    end

    -- Plus aucune entree : le curseur disparait, la page reste affichee (glisse vers le bas)
    if IsValid(self.vHTML) then
        self.vHTML:SetMouseInputEnabled(false)
        self.vHTML:SetKeyboardInputEnabled(false)
        self.vHTML:KillFocus()
        self.bWantKeyboard = false
        if IsValid(self.vHolder) then
            self.vHTML:SetParent(self.vHolder)
            self.vHTML:SetPos(self:GetScreenX(), math.Round(self.fY or ScrH()))
        end
    end

    local vFrame = self.vFrame
    self.vFrame = nil
    if IsValid(vFrame) then vFrame:Remove() end
end

function SunsetPhone:Toggle()
    if self:IsOpen() then self:Close() else self:Open() end
end

-- Detruit la page (recreee a la prochaine ouverture)
function SunsetPhone:DestroyPanel()
    if IsValid(self.vHolder) then self.vHolder:Remove() end
    self.vHolder = nil
    self.vHTML = nil
    self.fY = nil
    self.bReady = false
    self.bSleeping = false -- SUNSET PERF 24/09/2026 : le panneau sera recree
end

-- Recree tout si la resolution change
hook.Add("OnScreenSizeChanged", "SunsetPhone:Resize", function()
    SunsetPhone:ExitCamera(false)
    SunsetPhone:Close()
    SunsetPhone:DestroyPanel()
    if SunsetPhone.LuaPhone and SunsetPhone.LuaPhone.Destroy then SunsetPhone.LuaPhone.Destroy() end
end)

-- Pre-creation du panneau apres la connexion : premiere ouverture instantanee
hook.Add("InitPostEntity", "SunsetPhone:Precreate", function()
    timer.Simple(8, function() SunsetPhone:EnsurePanel() end)
end)

-- =====================================================================
-- Mode photo : le telephone disparait, un viseur s'affiche en plein ecran
--
-- Le joueur garde la souris pour viser (aucun curseur, aucun popup) :
--   clic gauche  -> photo, puis retour automatique a l'app Photos
--   clic droit   -> retour au telephone sans photo
-- Les deux clics passent par le SWEP (weapon_sunset_iphone).

-- sMode = nil (pellicule), "snap" (la photo part dans l'app Snap)
-- bSelfie = la camera se place devant le joueur, bras tendu
function SunsetPhone:EnterCamera(sMode, bSelfie)
    if self.bCameraMode then return end
    if not self:IsDeployed() then
        self:LocalNotify("camera", "Caméra", "Sortez votre téléphone.")
        return
    end
    self.bCameraMode = true
    self.sCameraMode = sMode
    self.bSelfie = bSelfie == true or bSelfie == "1"
    self.fZoom = 1
    self.fNextSelfie = 0
    self.fCameraSince = CurTime()
    self:Close()
end

-- La touche de rechargement est maintenue plusieurs ticks : sans ce delai,
-- le mode selfie s'activait et se coupait dans la foulee.
function SunsetPhone:ToggleSelfie()
    if not self.bCameraMode then return end
    if (self.fNextSelfie or 0) > CurTime() then return end
    self.fNextSelfie = CurTime() + 0.35
    self.bSelfie = not self.bSelfie
end

-- Zoom de l'appareil photo (molette)
function SunsetPhone:Zoom(iDir)
    if not self.bCameraMode then return end
    local fStep = (C.ZoomStep or 0.15) * iDir
    self.fZoom = math.Clamp((self.fZoom or 1) + fStep, C.ZoomMin or 1, C.ZoomMax or 3.2)
end

function SunsetPhone:ExitCamera(bOpenApp)
    if not self.bCameraMode then return end
    local sMode = self.sCameraMode
    self.bCameraMode = false
    self.sCameraMode = nil
    self.bSelfie = false

    if bOpenApp and self:IsDeployed() then
        self:Open()
        local sApp = (sMode == "snap") and "snap" or "photos"
        if self:UseLuaPhone() then
            self:Push("openApp", { app = sApp })
        else
            self:JS(("window.SP&&SP.openApp&&SP.openApp({app:'%s'});"):format(sApp))
        end
    end
end

-- Capture : le HUD et le telephone ne sont pas dessines sur la frame capturee
function SunsetPhone:TakePhoto()
    if self.bCapturing then return end
    if (self.iNextPhoto or 0) > CurTime() then return end
    self.iNextPhoto = CurTime() + (C.PhotoCooldown or 4)
    self.bCapturing = true

    local vHUD = GetHUDPanel and GetHUDPanel() or nil
    local bHUDVisible = IsValid(vHUD) and vHUD:IsVisible()
    if bHUDVisible then vHUD:SetVisible(false) end

    local function Restore()
        if bHUDVisible and IsValid(vHUD) then vHUD:SetVisible(true) end
        SunsetPhone.bCapturing = false
    end

    -- On laisse passer une frame complete sans HUD avant de lire l'image
    local iSkip = 1
    hook.Add("PostRender", "SunsetPhone:Capture", function()
        if iSkip > 0 then iSkip = iSkip - 1 return end
        hook.Remove("PostRender", "SunsetPhone:Capture")

        local bOk, sData = pcall(render.Capture, {
            format  = "jpeg",
            quality = math.Clamp(C.PhotoQuality or 80, 1, 100),
            x = 0, y = 0,
            w = ScrW(), h = ScrH(),
            alpha = false,
        })

        Restore()

        if bOk and isstring(sData) and #sData > 0 then
            SunsetPhone.fFlash = CurTime()
            SunsetPhone:PlaySound("tap")

            local bSnap = SunsetPhone.sCameraMode == "snap"
            if bSnap then
                -- on previent le serveur que la capture qui arrive est un snap
                SendAction(SunsetPhone.ACT_SNAP_SEND, "prepare", "", "")
                timer.Simple(0.15, function() SunsetPhone:SendPhoto(sData) end)
            else
                SunsetPhone:SendPhoto(sData)
            end

            SunsetPhone:ExitCamera(true)
            SunsetPhone:Push(bSnap and "snapCapturing" or "uploading", { on = true })
        else
            SunsetPhone:LocalNotify("camera", "Photo", "La capture a échoué.")
            print("[SunsetPhone] render.Capture a echoue : " .. tostring(sData))
        end
    end)

    -- Filet de securite : si PostRender ne se declenche pas, on remet tout en place
    timer.Simple(1, function()
        if SunsetPhone.bCapturing then
            hook.Remove("PostRender", "SunsetPhone:Capture")
            Restore()
        end
    end)
end

function SunsetPhone:SendPhoto(sData)
    local iChunk = C.PhotoChunk or 30000
    local iTotal = math.ceil(#sData / iChunk)
    local iIndex = 0

    timer.Create("SunsetPhone:PhotoSend", C.PhotoChunkDelay or 0.04, iTotal, function()
        iIndex = iIndex + 1
        local sPart = string.sub(sData, (iIndex - 1) * iChunk + 1, iIndex * iChunk)
        net.Start("SunsetPhone:Photo")
            net.WriteUInt(iIndex, 16)
            net.WriteUInt(iTotal, 16)
            net.WriteUInt(#sPart, 16)
            net.WriteData(sPart, #sPart)
        net.SendToServer()
    end)
end

-- Rien du HUD standard pendant la capture
hook.Add("HUDShouldDraw", "SunsetPhone:Capture", function()
    if SunsetPhone.bCapturing then return false end
end)

-- Selfie : la vue part devant le joueur et le regarde. Le modele du joueur doit
-- donc etre dessine, sinon on photographierait le vide.
hook.Add("CalcView", "SunsetPhone:Selfie", function(pPlayer, vOrigin, aAngles, iFov)
    if not SunsetPhone.bCameraMode then return end

    local fZoom = SunsetPhone.fZoom or 1

    -- Vue normale : seul le zoom change
    if not SunsetPhone.bSelfie then
        if fZoom <= 1.001 then return end
        return { origin = vOrigin, angles = aAngles, fov = iFov / fZoom, drawviewer = false }
    end

    local vEyes = pPlayer:EyePos()
    local aEye = aAngles or pPlayer:EyeAngles()
    local iDist = C.SelfieDistance or 55

    -- On evite de traverser un mur : la camera s'arrete avant
    local tTrace = util.TraceHull({
        start  = vEyes,
        endpos = vEyes + aEye:Forward() * iDist + aEye:Up() * (C.SelfieHeight or 4),
        mins   = Vector(-4, -4, -4),
        maxs   = Vector(4, 4, 4),
        filter = pPlayer,
    })

    local vPos = tTrace.HitPos - aEye:Forward() * 4
    return {
        origin = vPos,
        angles = (vEyes - vPos):Angle(),
        fov    = iFov / fZoom,
        drawviewer = true,
    }
end)

-- La molette zoome au lieu de changer d'arme, et les touches de slot sont
-- neutralisees pour ne pas ranger le telephone par accident.
hook.Add("PlayerBindPress", "SunsetPhone:CameraKeys", function(pPlayer, sBind, bPressed)
    if not SunsetPhone.bCameraMode then return end
    if not bPressed then return end

    if sBind == "invnext" then SunsetPhone:Zoom(1) return true end
    if sBind == "invprev" then SunsetPhone:Zoom(-1) return true end
    if sBind:sub(1, 4) == "slot" then return true end
end)

hook.Add("ShouldDrawLocalPlayer", "SunsetPhone:Selfie", function()
    if SunsetPhone.bCameraMode and SunsetPhone.bSelfie then return true end
end)

-- ---------------------------------------------------------------------
-- Viseur

surface.CreateFont("SunsetPhone_CamTitle", { font = "Roboto", size = math.max(15, ScreenScale(6)), weight = 800, extended = true })
surface.CreateFont("SunsetPhone_CamHint",  { font = "Roboto", size = math.max(13, ScreenScale(4.8)), weight = 600, extended = true })

local function DrawCorners(x, y, w, h, iLen, iThick, cColor)
    surface.SetDrawColor(cColor)
    -- haut gauche
    surface.DrawRect(x, y, iLen, iThick)
    surface.DrawRect(x, y, iThick, iLen)
    -- haut droit
    surface.DrawRect(x + w - iLen, y, iLen, iThick)
    surface.DrawRect(x + w - iThick, y, iThick, iLen)
    -- bas gauche
    surface.DrawRect(x, y + h - iThick, iLen, iThick)
    surface.DrawRect(x, y + h - iLen, iThick, iLen)
    -- bas droit
    surface.DrawRect(x + w - iLen, y + h - iThick, iLen, iThick)
    surface.DrawRect(x + w - iThick, y + h - iLen, iThick, iLen)
end

hook.Add("HUDPaint", "SunsetPhone:Camera", function()
    if SunsetPhone.bCapturing then return end

    if SunsetPhone.bCameraMode then
        local iW, iH = ScrW(), ScrH()
        local iMargin = math.floor(iH * 0.06)
        local fAlpha = math.Clamp((CurTime() - (SunsetPhone.fCameraSince or 0)) * 6, 0, 1)
        local iA = math.floor(255 * fAlpha)

        -- Cadre du viseur
        DrawCorners(iMargin, iMargin, iW - iMargin * 2, iH - iMargin * 2,
            math.floor(iH * 0.05), math.max(2, math.floor(iH * 0.004)), Color(255, 255, 255, math.floor(iA * 0.85)))

        draw.SimpleText("MODE PHOTO", "SunsetPhone_CamTitle", iW * 0.5, iMargin * 0.55,
            Color(255, 255, 255, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Declencheur : anneau + disque, il se retrecit quand on ne peut pas encore tirer
        local iCX, iCY = iW * 0.5, iH - iMargin * 1.5
        local iRing = math.floor(iH * 0.045)
        local bReady = (SunsetPhone.iNextPhoto or 0) <= CurTime()
        local iInner = math.floor(iRing * (bReady and 0.78 or 0.55))

        surface.DrawCircle(iCX, iCY, iRing, 255, 255, 255, iA)
        surface.DrawCircle(iCX, iCY, iRing - 1, 255, 255, 255, iA)
        surface.DrawCircle(iCX, iCY, iRing - 2, 255, 255, 255, math.floor(iA * 0.7))

        local iSteps = 32
        local tPoly = {}
        for i = 0, iSteps do
            local fA = math.rad((i / iSteps) * 360)
            tPoly[#tPoly + 1] = { x = iCX + math.cos(fA) * iInner, y = iCY + math.sin(fA) * iInner }
        end
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, bReady and iA or math.floor(iA * 0.45))
        surface.DrawPoly(tPoly)

        draw.SimpleText("Clic gauche : photographier", "SunsetPhone_CamHint", iCX, iCY - iRing - math.floor(iH * 0.035),
            Color(255, 255, 255, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Recharger : " .. (SunsetPhone.bSelfie and "vue normale" or "selfie") .. "   ·   Molette : zoom   ·   Clic droit : retour",
            "SunsetPhone_CamHint", iCX, iCY - iRing - math.floor(iH * 0.013),
            Color(220, 220, 230, math.floor(iA * 0.8)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local sMode = SunsetPhone.bSelfie and "SELFIE" or ""
        local fZoom = SunsetPhone.fZoom or 1
        if fZoom > 1.001 then
            sMode = (sMode ~= "" and (sMode .. "  ·  ") or "") .. ("x%.1f"):format(fZoom)
        end
        if sMode ~= "" then
            draw.SimpleText(sMode, "SunsetPhone_CamHint", iW * 0.5, iMargin * 0.55 + math.floor(iH * 0.03),
                Color(255, 200, 80, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Flash de prise de vue
    local fFlash = SunsetPhone.fFlash or 0
    if fFlash > 0 then
        local fDelta = CurTime() - fFlash
        if fDelta > 0.35 then
            SunsetPhone.fFlash = 0
        else
            surface.SetDrawColor(255, 255, 255, math.floor(255 * (1 - fDelta / 0.35)))
            surface.DrawRect(0, 0, ScrW(), ScrH())
        end
    end
end)

-- =====================================================================
-- Reception des donnees serveur

-- Toast HUD seulement quand le telephone n'est pas visible (range)
local function ShouldToast()
    return not SunsetPhone:IsOpen() and not SunsetPhone:IsDeployed()
end

-- L'app a-t-elle le droit de notifier ? (mode avion et reglage par application)
function SunsetPhone:NotifyAllowed(sApp)
    local tSettings = self.Settings
    if tSettings.airplane then return false end
    return (tSettings.notifs or {})[tostring(sApp or "")] ~= false
end

-- Notification locale (banniere JS + toast HUD si le telephone est range)
function SunsetPhone:LocalNotify(sApp, sTitle, sText)
    self:EnsurePanel()
    self:Push("notify", { app = sApp, title = sTitle, text = sText })
    if ShouldToast() then
        self:Toast(sApp, sTitle, sText)
    end
end

local tHandlers = {}

-- (definie plus bas, utilisee des la synchronisation)
local ResolveAvatarSync

tHandlers[SunsetPhone.DATA_SYNC] = function(tData)
    for _, tContact in ipairs(tData.contacts or {}) do
        ResolveAvatarSync(tContact)
    end
    tData.directory = SunsetPhone:GetDirectory()
    tData.me = { name = LocalPlayer():Nick(), number = tData.number or LocalPlayer():GetNWString("SunsetPhoneNumber", "") }
    -- Un appel deja en cours (reconnexion, premiere ouverture) alimente le bandeau HUD
    if istable(tData.call) and tData.call.state and tData.call.state ~= "ended" then
        SunsetPhone.Call = {
            state   = tData.call.state,
            name    = tData.call.name or SunsetPhone:ShowNumber(tData.call.number),
            started = CurTime() - (tonumber(tData.call.duration) or 0),
        }
    end
    SunsetPhone:Push("sync", tData)
end

tHandlers[SunsetPhone.DATA_SMS] = function(tData)
    SunsetPhone:Push("sms", tData)
    local sMine = LocalPlayer():GetNWString("SunsetPhoneNumber", "")
    if tData.msg and tData.msg.from ~= sMine and SunsetPhone:NotifyAllowed("sms") then
        SunsetPhone:PlaySound("sms")
        if ShouldToast() then
            SunsetPhone:Toast("sms", tData.name or SunsetPhone:ShowNumber(tData.other), tData.msg.text)
        end
    end
end

tHandlers[SunsetPhone.DATA_CALL] = function(tData)
    SunsetPhone:Push("call", tData)
    local sState = tData.state

    -- Garde pour le bandeau HUD : l'appel reste visible telephone rangé
    if not sState or sState == "ended" then
        SunsetPhone.Call = nil
    else
        SunsetPhone.Call = {
            state   = sState,
            name    = tData.name or SunsetPhone:ShowNumber(tData.number),
            started = CurTime() - (tonumber(tData.duration) or 0),
        }
    end
    if sState == "incoming" then
        SunsetPhone:StartLoop("ring")
        if ShouldToast() then
            SunsetPhone:Toast("phone", "Appel entrant", (tData.name or SunsetPhone:ShowNumber(tData.number)) .. " vous appelle", 8)
        end
    elseif sState == "outgoing" then
        SunsetPhone:StartLoop("dial")
    else
        SunsetPhone:StopLoop()
    end
end

tHandlers[SunsetPhone.DATA_NOTIFY] = function(tData)
    if not SunsetPhone:NotifyAllowed(tData.app) then return end
    SunsetPhone:Push("notify", tData)
    -- Le son part que le telephone soit sorti ou range : surface.PlaySound est
    -- en 2D et ne depend pas de l'arme en main.
    SunsetPhone:PlaySound("sms")
    if ShouldToast() then
        SunsetPhone:Toast(tData.app, tData.title, tData.text)
    end
end

-- Avatars : meme cache disque que les photos, cle "av<numero>"
local function ResolveAvatar(tEntry, sKey)
    if not istable(tEntry) or not isstring(tEntry.url) or tEntry.url == "" then return end
    local sShow, sRemote = SunsetPhone:ResolvePhoto(sKey, tEntry.url)
    tEntry.url = sShow
    tEntry.remote = sRemote
end

tHandlers[SunsetPhone.DATA_CONTACTS] = function(tData)
    for _, tContact in ipairs(tData.contacts or {}) do
        ResolveAvatar(tContact, "av" .. tostring(tContact.number))
    end
    SunsetPhone:Push("contacts", tData)
end

ResolveAvatarSync = function(tContact)
    ResolveAvatar(tContact, "av" .. tostring(tContact.number))
end

tHandlers[SunsetPhone.DATA_CARD] = function(tData)
    if istable(tData.card) and tData.card.photo and tData.card.photo ~= 0 then
        ResolveAvatar(tData.card, tData.card.photo)
    end
    SunsetPhone:Push("card", tData)
end

tHandlers[SunsetPhone.DATA_PREFS] = function(tData)
    local tRemote = util.JSONToTable(tostring(tData.settings or ""))
    if not istable(tRemote) then return end

    local iRemote = tonumber(tData.updated) or 0
    local iLocal = tonumber(SunsetPhone.Settings.updated) or 0
    if iRemote <= iLocal then return end   -- le telephone en main est plus a jour

    -- Les notes ne voyagent pas : trop lourdes pour le reseau du jeu
    tRemote.updated = iRemote
    SunsetPhone.Settings = tRemote
    SaveJSON("settings.json", SunsetPhone.Settings)
    SunsetPhone:Push("prefs", { settings = SunsetPhone.Settings })
end

tHandlers[SunsetPhone.DATA_SMS_REACT] = function(tData)
    SunsetPhone:Push("smsReact", tData)
end

tHandlers[SunsetPhone.DATA_BLOCKED] = function(tData)
    SunsetPhone:Push("blocked", tData)
end

tHandlers[SunsetPhone.DATA_X] = function(tData)
    SunsetPhone:Push("x", tData)
end

tHandlers[SunsetPhone.DATA_SNAP] = function(tData)
    SunsetPhone:Push("snap", tData)
end

tHandlers[SunsetPhone.DATA_PRINTERS] = function(tData)
    SunsetPhone:Push("printers", tData)
end

tHandlers[SunsetPhone.DATA_WANTED] = function(tData)
    SunsetPhone:Push("wanted", tData)
end

tHandlers[SunsetPhone.DATA_SECURITY] = function(tData)
    SunsetPhone:Push("security", tData)
end

tHandlers[SunsetPhone.DATA_ADS] = function(tData)
    SunsetPhone:Push("ads", tData)
end

tHandlers[SunsetPhone.DATA_FAMILY] = function(tData)
    SunsetPhone:Push("family", tData)
end

tHandlers[SunsetPhone.DATA_FAM_MSG] = function(tData)
    SunsetPhone:Push("fammsg", tData)
end

tHandlers[SunsetPhone.DATA_STORE] = function(tData)
    SunsetPhone:Push("store", tData)
end

tHandlers[SunsetPhone.DATA_GOV] = function(tData)
    SunsetPhone:Push("gov", tData)
end

tHandlers[SunsetPhone.DATA_POLICE] = function(tData)
    SunsetPhone:Push("police", tData)
end

tHandlers[SunsetPhone.DATA_POLICE_FILE] = function(tData)
    SunsetPhone:Push("policefile", tData)
end

tHandlers[SunsetPhone.DATA_MARLEY] = function(tData)
    SunsetPhone:Push("marley", tData)
end

tHandlers[SunsetPhone.DATA_DARK] = function(tData)
    SunsetPhone:Push("dark", tData)
end

tHandlers[SunsetPhone.DATA_NEARBY] = function(tData)
    SunsetPhone:Push("nearby", tData)
end

tHandlers[SunsetPhone.DATA_AIRDROP] = function(tData)
    -- Aperçu de ce qu'on nous propose (carte ou photo)
    if istable(tData.payload) then
        local sKey = (tData.kind == "card") and ("av" .. tostring(tData.payload.number)) or tData.payload.id
        ResolveAvatar(tData.payload, sKey)
    end
    SunsetPhone:Push("airdrop", tData)

    if tData.state == "incoming" then
        SunsetPhone:PlaySound("unlock")
        if not SunsetPhone:IsOpen() then
            SunsetPhone:Toast("settings", "AirDrop", (tData.from or "Quelqu'un") .. " vous envoie quelque chose", 8)
        end
    end
end

tHandlers[SunsetPhone.DATA_PHOTO] = function(tData)
    if tData.error then
        SunsetPhone:Push("uploading", { on = false })
        SunsetPhone:LocalNotify("camera", "Photo non enregistrée", tostring(tData.error))
        return
    end
    if not istable(tData.photo) then return end

    local sShow, sRemote = SunsetPhone:ResolvePhoto(tData.photo.id, tData.photo.url)
    tData.photo.remote = sRemote
    tData.photo.url = sShow
    SunsetPhone:Push("photo", tData)
end

tHandlers[SunsetPhone.DATA_PHOTOS] = function(tData)
    for _, tPhoto in ipairs(tData.list or {}) do
        local sShow, sRemote = SunsetPhone:ResolvePhoto(tPhoto.id, tPhoto.url)
        tPhoto.remote = sRemote
        tPhoto.url = sShow
    end
    SunsetPhone:Push("photos", tData)
end

tHandlers[SunsetPhone.DATA_PHOTO_DEL] = function(tData)
    local iId = tonumber(tData.id)
    if iId and SunsetPhone:HasPhoto(iId) then file.Delete(SunsetPhone:PhotoPath(iId)) end
    SunsetPhone:Push("photoDeleted", tData)
end

tHandlers[SunsetPhone.DATA_PHOTO_URL] = function(tData)
    local sShow, sRemote = SunsetPhone:ResolvePhoto(tData.id, tData.url)
    tData.remote = sRemote
    tData.url = sShow
    SunsetPhone:Push("photoUrl", tData)
end

net.Receive("SunsetPhone:Data", function()
    local iType = net.ReadUInt(8)
    local tData = SunsetPhone:ReadTable()
    SunsetPhone:EnsurePanel()
    local fcHandler = tHandlers[iType]
    if fcHandler then fcHandler(tData) end
end)

net.Receive("SunsetPhone:Open", function()
    SunsetPhone:Open()
end)

-- Caler le telephone dans la main (modele vu par les AUTRES joueurs), en jeu :
--   sunsetphone_hand                       affiche les valeurs courantes
--   sunsetphone_hand 3.4 -1.6 0.2          position : avant, gauche, haut
--   sunsetphone_hand 3.4 -1.6 0.2 0 90 0   + angles : pitch, yaw, roll
-- L'effet est immediat (le SWEP relit la config a chaque image). Une fois content,
-- recopier les valeurs dans sh_config.lua (C.WorldModelPos / C.WorldModelAng).
concommand.Add("sunsetphone_hand", function(_, _, tArgs)
    if #tArgs >= 3 then
        C.WorldModelPos = Vector(tonumber(tArgs[1]) or 0, tonumber(tArgs[2]) or 0, tonumber(tArgs[3]) or 0)
    end
    if #tArgs >= 6 then
        C.WorldModelAng = Angle(tonumber(tArgs[4]) or 0, tonumber(tArgs[5]) or 0, tonumber(tArgs[6]) or 0)
    end
    local v, a = C.WorldModelPos or Vector(0, 0, 0), C.WorldModelAng or Angle(0, 0, 0)
    print(("[SunsetPhone] Main : C.WorldModelPos = Vector(%s, %s, %s)   C.WorldModelAng = Angle(%s, %s, %s)"):format(v.x, v.y, v.z, a.p, a.y, a.r))
end)

concommand.Add(C.OpenCommand, function()
    SunsetPhone:Toggle()
end)

if (C.OpenKey or 0) > 0 then
    hook.Add("PlayerButtonDown", "SunsetPhone:OpenKey", function(pPlayer, iButton)
        if not IsFirstTimePredicted() or pPlayer ~= LocalPlayer() then return end
        if iButton ~= C.OpenKey then return end
        if vgui.GetKeyboardFocus() then return end
        SunsetPhone:Toggle()
    end)
end

-- =====================================================================
-- Toasts HUD (quand le telephone est range)

surface.CreateFont("SunsetPhone_ToastTitle", { font = "Roboto", size = math.max(14, ScreenScale(5.2)), weight = 700, extended = true })
surface.CreateFont("SunsetPhone_ToastText",  { font = "Roboto", size = math.max(13, ScreenScale(4.6)), weight = 500, extended = true })

-- Haut des bandeaux du telephone (notifications, appel en cours) : juste sous la
-- barre du HUD, ou sous l'avis de recherche du HUD (opti_sunset_hud) quand le
-- joueur est recherche — ils tombaient au meme endroit et il les cachait.
local function HudTop()
    local iTop = math.floor(ScrH() * 0.075)
    if SHUD and SHUD.GetWantedHUDBottom then
        local bOk, iBottom = pcall(SHUD.GetWantedHUDBottom, SHUD, LocalPlayer())
        if bOk and isnumber(iBottom) and iBottom > 0 then
            iTop = math.max(iTop, math.floor(iBottom + ScrH() * 0.012))
        end
    end
    return iTop
end

local tIconCache = {}
local function GetAppIcon(sApp)
    sApp = tostring(sApp or "settings")
    if tIconCache[sApp] == nil then
        local mIcon = Material("sunseteasy_iphone/apps/" .. sApp .. ".png", "smooth")
        tIconCache[sApp] = (not mIcon:IsError()) and mIcon or false
    end
    return tIconCache[sApp]
end

-- Numero tel qu'on l'affiche a l'ecran (mode streamer = chiffres masques)
function SunsetPhone:ShowNumber(sNumber)
    local sClean = tostring(sNumber or ""):gsub("%D", "")
    if sClean == "" then return "" end
    if self.Settings.streamer then return sClean:sub(1, 2) .. " •• •• •• ••" end
    return self:FormatNumber(sClean)
end

function SunsetPhone:Toast(sApp, sTitle, sText, iDuration)
    table.insert(self.Toasts, 1, {
        app   = sApp,
        title = tostring(sTitle or ""),
        text  = tostring(sText or ""),
        born  = CurTime(),
        die   = CurTime() + (iDuration or 5),
    })
    while #self.Toasts > 4 do table.remove(self.Toasts) end
end

-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de
-- boîte sombre, l'icône de l'appli, le titre et le texte sans fond. En haut au centre, sous la
-- barre du HUD : Sunset.Epure.Pile range l'appel, ces notifications et les annonces du serveur.
local function ToastCourt(s)
    if utf8.len(s) and utf8.len(s) > 64 then return utf8.sub(s, 1, 62) .. "…" end
    return s
end

hook.Add("HUDPaint", "SunsetPhone:Toasts", function()
    local tToasts = SunsetPhone.Toasts
    if #tToasts == 0 or SunsetPhone.bCameraMode then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    local iNow = CurTime()
    for i = #tToasts, 1, -1 do
        local tToast = tToasts[i]
        if tToast.die < iNow then
            table.remove(tToasts, i)
        end
    end
    if #tToasts == 0 then return end

    local U = E.U
    local fTitre, fTexte = Sunset:CreateFont("Bold", 16), Sunset:CreateFont("Bold", 15)
    local iIcon, iLigne, iEcart = U(34), U(38), U(8)

    -- un seul bloc centré : toutes les notifications alignées à gauche sur la plus large
    local iW = 0
    for _, tToast in ipairs(tToasts) do
        tToast.court = tToast.court or ToastCourt(tToast.text)
        iW = math.max(iW, (E.Largeur(tToast.title, fTitre)), (E.Largeur(tToast.court, fTexte)))
    end
    local iX = math.floor((ScrW() - (iIcon + U(10) + iW)) / 2)
    local iY = E.Pile("hc", "tel_notifs", 4, #tToasts * iLigne + (#tToasts - 1) * iEcart)

    for _, tToast in ipairs(tToasts) do
        local fAlpha = math.Clamp(math.min(1, (iNow - tToast.born) * 4, (tToast.die - iNow) * 2), 0, 1)

        local mIcon = GetAppIcon(tToast.app)
        if mIcon then
            E.Image(mIcon, iX, iY + (iLigne - iIcon) / 2, iIcon, iIcon, nil, fAlpha)
        else
            E.Trait(iX + iIcon - U(3), iY, iLigne, E.cAmbre, fAlpha)
        end

        local iTextX = iX + iIcon + U(10)
        E.Texte(tToast.title, fTitre, iTextX, iY + U(10), E.cTexte, nil, nil, fAlpha)
        E.Texte(tToast.court, fTexte, iTextX, iY + U(28), E.cGris, nil, nil, fAlpha)

        iY = iY + iLigne + iEcart
    end
end)

-- =====================================================================
-- Appel en cours, affiche en HUD
--
-- Le telephone peut etre rangé (une autre arme en main) pendant un appel : sans
-- ce rappel, plus rien ne dit qu'on est en ligne ni depuis combien de temps.
-- Il s'efface des que l'ecran du telephone est ouvert, qui le montre deja.
-- SUNSET 13/12/2026 : style « Épuré » : trait vert (orange tant que ça sonne),
-- icône, nom et durée, sans fond.

SunsetPhone.iCallHudH = 0 -- l'empilement est fait par Sunset.Epure.Pile

local cAppelActif, cAppelSonne = Color(46, 230, 168), Color(255, 177, 85)

local function CallHudText(tCall)
    if tCall.state == "incoming" then return "Appel entrant" end
    if tCall.state == "outgoing" then return "Appel en cours…" end
    local iSecs = math.max(0, math.floor(CurTime() - (tCall.started or CurTime())))
    return ("%02d:%02d"):format(math.floor(iSecs / 60), iSecs % 60)
end

hook.Add("HUDPaint", "SunsetPhone:CallHud", function()
    local tCall = SunsetPhone.Call
    if not tCall or SunsetPhone.bCameraMode or SunsetPhone:IsOpen() then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    local U = E.U
    local sName = tostring(tCall.name or "")
    local sTime = CallHudText(tCall)
    local fNom = Sunset:CreateFont("Bold", 17)

    local iH, iIcon = U(26), U(24)
    local iTrait = math.max(3, U(3))
    local iNameW = E.Largeur(sName, fNom)
    local iTimeW = E.Largeur(sTime, fNom)
    local mIcon = GetAppIcon("phone")

    local iW = iTrait + U(10) + (mIcon and (iIcon + U(9)) or 0) + iNameW + U(14) + iTimeW
    local iX = math.floor((ScrW() - iW) / 2)
    local iY = E.Pile("hc", "tel_appel", 3, iH)
    local iCy = iY + iH / 2

    -- Un appel qui sonne clignote doucement, un appel en cours reste stable
    local bActif = tCall.state == "active"
    local cAccent = bActif and cAppelActif or cAppelSonne
    local fA = bActif and 1 or (0.6 + 0.4 * math.abs(math.sin(CurTime() * 2.2)))

    iX = iX + E.Trait(iX, iY, iH, cAccent, fA) + U(10)
    if mIcon then
        E.Image(mIcon, iX, iCy - iIcon / 2, iIcon, iIcon, nil, fA)
        iX = iX + iIcon + U(9)
    end
    E.Texte(sName, fNom, iX, iCy, E.cTexte, nil, nil, fA)
    E.Texte(sTime, fNom, iX + iNameW + U(14), iCy, cAccent, nil, nil, fA)
end)

-- Nettoyage du cache au chargement
SunsetPhone:PurgePhotoCache()

-- =====================================================================
-- Clavier : au jeu par defaut, a la page sur demande
--
-- Un popup VGUI capte tout le clavier : la touche de la voix n'arrivait plus au
-- jeu et il fallait ranger le telephone pour parler. RunConsoleCommand
-- ("+voicerecord") est bloque par GMod, donc on fait l'inverse : le panneau ne
-- prend le clavier que quand la page le demande (champ de texte, jeu).

function SunsetPhone:WantKeyboard(bWant)
    bWant = bWant == true
    local bChanged = self.bWantKeyboard ~= bWant
    self.bWantKeyboard = bWant
    if not self:IsOpen() then return end

    -- Telephone Lua : seul le popup bascule ; le champ actif reprend le focus
    if self:UseLuaPhone() then
        if bChanged and IsValid(self.vFrame) then self.vFrame:SetKeyboardInputEnabled(bWant) end
        -- le telephone est lui-meme un popup (comme la page DHTML) : il bascule aussi
        local vPhone = self.LuaPhone and self.LuaPhone.vPhone
        if bChanged and IsValid(vPhone) then vPhone:SetKeyboardInputEnabled(bWant) end
        if bWant and not self.bGameChat and not gui.IsGameUIVisible() and self.LuaPhone then
            self.LuaPhone.KeepFocus()
        end
        return
    end
    if not IsValid(self.vHTML) then return end

    -- Les deux panneaux basculent ensemble : quand la page veut le clavier, c'est
    -- exactement la configuration d'origine (popup + page avec clavier)
    if bChanged then
        if IsValid(self.vFrame) then self.vFrame:SetKeyboardInputEnabled(bWant) end
        self.vHTML:SetKeyboardInputEnabled(bWant)
    end

    -- Le clavier peut nous echapper sans que la page le sache (un panneau ouvert
    -- par-dessus, le chat du jeu qui se ferme) : on le reprend des qu'il manque,
    -- mais jamais au chat du jeu ni au menu Echap, qui sont prioritaires.
    if bWant and not self.bGameChat and not gui.IsGameUIVisible() and vgui.GetKeyboardFocus() ~= self.vHTML then
        self.vHTML:SetKeyboardInputEnabled(true)
        self.vHTML:RequestFocus()
    end
end

-- Securite : on demande regulierement a la page si elle a besoin du clavier (un
-- champ actif, un jeu ouvert). Les evenements focus de la page ne suffisent pas :
-- quand un SMS arrive pendant qu'on ecrit, l'ecran est redessine et le champ
-- recree, et l'aller-retour « focus perdu / focus repris » pouvait laisser le
-- clavier coupe. Cette reconciliation remet tout d'aplomb en moins d'une seconde.
-- Le joueur ecrit dans le chat du jeu : on ne lui prend pas le clavier
hook.Add("StartChat", "SunsetPhone:GameChat", function() SunsetPhone.bGameChat = true end)
hook.Add("FinishChat", "SunsetPhone:GameChat", function()
    SunsetPhone.bGameChat = false
    -- le champ du telephone reprend la main s'il en avait besoin
    if SunsetPhone.bWantKeyboard then SunsetPhone:WantKeyboard(true) end
end)

hook.Add("Think", "SunsetPhone:KeyboardProbe", function()
    if not SunsetPhone:IsOpen() or SunsetPhone.bGameChat then return end
    if (SunsetPhone.fKeyboardProbe or 0) > RealTime() then return end
    SunsetPhone.fKeyboardProbe = RealTime() + 0.35
    if SunsetPhone:UseLuaPhone() then
        SunsetPhone:WantKeyboard(SunsetPhone.LuaPhone.NeedsKeyboard())
        return
    end
    SunsetPhone:JS("try{gmod.Keyboard(!!(window.SP&&SP.needsKeyboard&&SP.needsKeyboard()))}catch(e){}")
end)

-- Echap ferme le telephone (le panneau n'a plus le clavier pour le voir passer)
hook.Add("OnPauseMenuShow", "SunsetPhone:Escape", function()
    -- Telephone Lua : ferme la fenetre ouverte, sinon rend le clavier, sinon range
    if SunsetPhone:IsOpen() and SunsetPhone:UseLuaPhone() then
        SunsetPhone.LuaPhone.Escape()
        return false
    end
    if SunsetPhone:IsOpen() and not SunsetPhone.bWantKeyboard then
        SunsetPhone:Close()
        return false
    end
end)

