-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/cl_photos.lua
--[[
    SunsetEasyRP - Journaliste
    Client : photos (prise de vue, envoi au serveur, telechargement, cache disque)

    Prise de vue : la vue du joueur est redessinee dans une texture de
    Config.PhotoLargeur x Config.PhotoHauteur, sans HUD ni modele de vue, puis
    capturee en JPEG. La capture a lieu dans PostRender (render.Capture lit la
    cible de rendu courante, elle doit etre dessinee). Les filtres noir et blanc /
    sepia passent par une seconde texture (shader g_colourmodify, comme
    DrawColorModify).

    Cache : data/sunset_journal/<cle>.jpg (la cle contient un jeton aleatoire,
    deux photos differentes n'ont jamais le meme nom).
]]--

local C = SunsetJournal.Config
local CHUNK = SunsetJournal.CHUNK
local DIR = "sunset_journal"
file.CreateDir(DIR)

SunsetJournal.Photos = SunsetJournal.Photos or {}     -- cle -> { etat = "ok" / "attente" / "absent", mat }
local tPhotos = SunsetJournal.Photos

local function Chemin(sKey) return DIR .. "/" .. sKey .. ".jpg" end

local function Notifier(sText, bErreur)
    notification.AddLegacy(sText, bErreur and NOTIFY_ERROR or NOTIFY_GENERIC, 5)
    surface.PlaySound(bErreur and "buttons/button10.wav" or "buttons/button14.wav")
end
SunsetJournal.Notifier = Notifier

---------------------------------------------------------------------------
-- Telechargement (4 photos a la fois au plus)
---------------------------------------------------------------------------
local tAFaire, iEnCours = {}, 0

-- Largeur et hauteur lues dans l'en-tete du JPEG (marqueur SOF). Le materiau ne
-- convient pas : GMod agrandit l'image en puissances de 2 (1024 x 576 -> 1024 x 1024).
function SunsetJournal.TailleJpeg(s)
    if not s or #s < 10 or string.byte(s, 1) ~= 0xFF or string.byte(s, 2) ~= 0xD8 then return end
    local i, n = 3, #s
    while i + 8 <= n do
        if string.byte(s, i) ~= 0xFF then
            i = i + 1
        else
            local m = string.byte(s, i + 1)
            if m == 0xFF then
                i = i + 1
            elseif m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
                local h = string.byte(s, i + 5) * 256 + string.byte(s, i + 6)
                local w = string.byte(s, i + 7) * 256 + string.byte(s, i + 8)
                if w > 0 and h > 0 then return w, h end
                return
            elseif m == 0x01 or (m >= 0xD0 and m <= 0xD8) then
                i = i + 2
            else
                i = i + 2 + string.byte(s, i + 2) * 256 + string.byte(s, i + 3)
            end
        end
    end
end

local fRatioDefaut = C.PhotoLargeur / C.PhotoHauteur

local function ChargerFichier(sKey)
    if not file.Exists(Chemin(sKey), "DATA") then return nil end
    local mat = Material("../data/" .. Chemin(sKey), "smooth mips")
    if not mat or mat:IsError() then return nil end
    local w, h = SunsetJournal.TailleJpeg(file.Read(Chemin(sKey), "DATA"))
    return mat, (w and h) and w / h or fRatioDefaut
end

-- Renvoie le materiau de la photo (ou nil tant qu'elle n'est pas arrivee), son etat
-- et son format (largeur / hauteur)
function SunsetJournal.Photo(sKey)
    if not SunsetJournal.IsPhotoKey(sKey) then return nil, "absent", fRatioDefaut end
    local t = tPhotos[sKey]
    if t then return t.mat, t.etat, t.ratio or fRatioDefaut end
    local mat, fRatio = ChargerFichier(sKey)
    if mat then
        tPhotos[sKey] = { etat = "ok", mat = mat, ratio = fRatio }
        return mat, "ok", fRatio
    end
    tPhotos[sKey] = { etat = "attente" }
    tAFaire[#tAFaire + 1] = sKey
    return nil, "attente", fRatioDefaut
end

local function Termine(t, sEtat, mat, fRatio)
    if t.etat == "attente" and t.envoye then iEnCours = math.max(iEnCours - 1, 0) end
    t.etat, t.mat, t.ratio, t.parts, t.envoye = sEtat, mat, fRatio, nil, nil
end

hook.Add("Think", "SunsetJournal:Telechargements", function()
    while iEnCours < 4 and tAFaire[1] do
        local sKey = table.remove(tAFaire, 1)
        local t = tPhotos[sKey]
        if t and t.etat == "attente" and not t.envoye then
            t.envoye, t.depuis, t.parts, t.recu = true, RealTime(), {}, 0
            iEnCours = iEnCours + 1
            net.Start("SunsetJournal:Photo:Demande")
                net.WriteString(sKey)
            net.SendToServer()
        end
    end
    -- si plus rien n'arrive pendant 60 s, les photos en attente sont abandonnees
    -- (nouvel essai plus tard) ; tant que des morceaux arrivent, on attend
    if iEnCours > 0 then
        local fNow = RealTime()
        for sKey, t in pairs(tPhotos) do
            if t.envoye and fNow - t.depuis > 60 then
                Termine(t, "attente")
                tPhotos[sKey] = nil
            end
        end
    end
end)

net.Receive("SunsetJournal:Photo:Morceau", function()
    local sKey = net.ReadString()
    local iIndex = net.ReadUInt(8)
    local iTotal = net.ReadUInt(8)
    local iLen = net.ReadUInt(16)
    local sPart = iLen > 0 and net.ReadData(iLen) or ""
    -- accuse de reception d'abord (meme pour une photo qu'on n'attend plus) :
    -- le serveur n'envoie la suite qu'apres l'avoir recu
    if iTotal > 0 then
        net.Start("SunsetJournal:Photo:Ack")
        net.SendToServer()
    end
    local t = tPhotos[sKey]
    if not t or t.etat ~= "attente" or not t.parts then return end
    if iTotal == 0 then return Termine(t, "absent") end

    -- le flux avance : aucune des photos demandees n'est en panne
    local fNow = RealTime()
    for _, tAutre in pairs(tPhotos) do
        if tAutre.envoye then tAutre.depuis = fNow end
    end
    if not t.parts[iIndex] then
        t.parts[iIndex] = sPart
        t.recu = t.recu + 1
    end
    if t.recu < iTotal then return end
    for i = 1, iTotal do
        if not t.parts[i] then return Termine(t, "absent") end
    end
    file.Write(Chemin(sKey), table.concat(t.parts, "", 1, iTotal))
    local mat, fRatio = ChargerFichier(sKey)
    Termine(t, mat and "ok" or "absent", mat, fRatio)
end)

---------------------------------------------------------------------------
-- Pellicule du journaliste
---------------------------------------------------------------------------
SunsetJournal.MaPellicule = SunsetJournal.MaPellicule or nil

function SunsetJournal.DemanderPellicule(bForce)
    if not bForce and (SunsetJournal.fPelliculeDemande or 0) > RealTime() then return end
    SunsetJournal.fPelliculeDemande = RealTime() + 3
    net.Start("SunsetJournal:Pellicule:Demande")
    net.SendToServer()
end

function SunsetJournal.SupprimerPhoto(sKey)
    net.Start("SunsetJournal:Photo:Supprimer")
        net.WriteString(sKey)
    net.SendToServer()
end

net.Receive("SunsetJournal:Pellicule", function()
    local t = {}
    for i = 1, net.ReadUInt(8) do t[i] = net.ReadString() end
    SunsetJournal.MaPellicule = t
    hook.Run("SunsetJournal:Pellicule", t)
end)

---------------------------------------------------------------------------
-- Envoi d'une photo
---------------------------------------------------------------------------
function SunsetJournal.EnvoiEnCours()
    return SunsetJournal.sEnvoi ~= nil
end

-- Un morceau a la fois : le suivant part quand le serveur confirme (SunsetJournal:Photo:Suite)
local tEnvoi

local function EnvoyerSuivant()
    local e = tEnvoi
    if not e or e.i >= e.total then return end
    e.i = e.i + 1
    local sPart = string.sub(e.data, (e.i - 1) * CHUNK + 1, e.i * CHUNK)
    net.Start("SunsetJournal:Photo:Envoi")
        net.WriteUInt(e.i, 8)
        net.WriteUInt(e.total, 8)
        net.WriteUInt(#e.data, 24)
        net.WriteUInt(#sPart, 16)
        net.WriteData(sPart, #sPart)
    net.SendToServer()
end

function SunsetJournal.EnvoyerPhoto(sData)
    if SunsetJournal.sEnvoi then return false end
    SunsetJournal.sEnvoi = sData
    tEnvoi = { data = sData, total = math.ceil(#sData / CHUNK), i = 0 }
    EnvoyerSuivant()
    -- filet de securite si le serveur ne repond jamais
    timer.Create("SunsetJournal:EnvoiSecours", 60, 1, function()
        SunsetJournal.sEnvoi = nil
        tEnvoi = nil
    end)
    return true
end

net.Receive("SunsetJournal:Photo:Suite", function()
    EnvoyerSuivant()
end)

net.Receive("SunsetJournal:Photo:Resultat", function()
    local bOk = net.ReadBool()
    local sText = net.ReadString()
    local sData = SunsetJournal.sEnvoi
    SunsetJournal.sEnvoi = nil
    tEnvoi = nil
    timer.Remove("SunsetJournal:EnvoiSecours")
    if not bOk then return Notifier(sText, true) end
    if sData and SunsetJournal.IsPhotoKey(sText) then
        file.Write(Chemin(sText), sData)
        tPhotos[sText] = nil
    end
    local iNb = SunsetJournal.MaPellicule and (#SunsetJournal.MaPellicule + 1) or nil
    Notifier(iNb and ("Photo ajoutée à la pellicule (%d/%d)"):format(math.min(iNb, C.PhotosMax), C.PhotosMax) or "Photo ajoutée à la pellicule")
end)

---------------------------------------------------------------------------
-- Prise de vue
---------------------------------------------------------------------------
local W, H = C.PhotoLargeur, C.PhotoHauteur
local rtA, rtB, matCM

local function Cibles()
    if rtA then return end
    local iFlags = bit.bor(4, 8, 256, 512)   -- clamp S/T, sans mipmaps ni LOD
    rtA = GetRenderTargetEx("sunsetjournal_photo_a", W, H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, iFlags, 0, IMAGE_FORMAT_RGB888)
    rtB = GetRenderTargetEx("sunsetjournal_photo_b", W, H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, iFlags, 0, IMAGE_FORMAT_RGB888)
    matCM = CreateMaterial("sunsetjournal_photo_cm", "g_colourmodify", {
        ["$fbtexture"] = "sunsetjournal_photo_a",
        ["$ignorez"] = 1,
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
        ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    })
end

-- Derniere vue dessinee (position, angles, champ de vision zoom compris)
hook.Add("RenderScene", "SunsetJournal:Vue", function(vOrigin, aAngles, fFov)
    SunsetJournal.tVue = { vOrigin, aAngles, fFov }
end)

-- Demande une photo pour la prochaine image ; fnFin(sJpeg ou nil)
function SunsetJournal.Capturer(tFiltre, fnFin)
    if SunsetJournal.tCapture then return false end
    SunsetJournal.tCapture = { frame = FrameNumber() + 1, filtre = tFiltre, fin = fnFin }
    return true
end

local function Teinte(col, iW, iH)
    cam.Start2D()
        render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        surface.DrawRect(0, 0, iW, iH)
        render.OverrideBlend(false)
    cam.End2D()
end

local iPile = 0
local function Push(rt) render.PushRenderTarget(rt) iPile = iPile + 1 end
local function Pop() render.PopRenderTarget() iPile = iPile - 1 end

local function Prendre(tFiltre)
    Cibles()
    local tVue = SunsetJournal.tVue or { EyePos(), EyeAngles(), LocalPlayer():GetFOV() }
    local tCap = { format = "jpeg", quality = C.PhotoQualite, x = 0, y = 0, w = W, h = H, alpha = false }

    Push(rtA)
        render.Clear(0, 0, 0, 255, true, true)
        render.RenderView({
            origin = tVue[1], angles = tVue[2], fov = tVue[3],
            x = 0, y = 0, w = W, h = H,
            drawhud = false, drawviewmodel = false, dopostprocess = false,
        })
        if not tFiltre or tFiltre.couleur == nil then
            local sData = render.Capture(tCap)
            Pop()
            return sData
        end
    Pop()

    Push(rtB)
        matCM:SetTexture("$fbtexture", rtA)
        matCM:SetFloat("$pp_colour_colour", tFiltre.couleur)
        matCM:SetFloat("$pp_colour_contrast", tFiltre.contraste or 1)
        matCM:SetFloat("$pp_colour_brightness", tFiltre.luminosite or 0)
        render.SetMaterial(matCM)
        render.DrawScreenQuad()
        if tFiltre.teinte then Teinte(tFiltre.teinte, math.max(W, ScrW()), math.max(H, ScrH())) end
        local sData = render.Capture(tCap)
    Pop()
    return sData
end

hook.Add("PostRender", "SunsetJournal:Capture", function()
    local p = SunsetJournal.tCapture
    if not p or FrameNumber() < p.frame then return end
    SunsetJournal.tCapture = nil

    SunsetJournal.bCapture = true
    local bOk, sData = pcall(Prendre, p.filtre)
    while iPile > 0 do Pop() end
    SunsetJournal.bCapture = false

    if not bOk then
        ErrorNoHalt("[Journal] Capture impossible : " .. tostring(sData) .. "\n")
        sData = nil
    end
    if not isstring(sData) or #sData < 100 then sData = nil end
    if p.fin then p.fin(sData) end
end)

---------------------------------------------------------------------------
-- Apercu du filtre dans le viseur + eclair blanc a l'ecran
---------------------------------------------------------------------------
local tCM = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
}

function SunsetJournal.AppareilEnMain()
    local pLocal = LocalPlayer()
    local wep = IsValid(pLocal) and pLocal:GetActiveWeapon()
    if IsValid(wep) and wep.IsSunsetAppareil then return wep end
end

hook.Add("RenderScreenspaceEffects", "SunsetJournal:Filtre", function()
    if SunsetJournal.bCapture then return end
    local wep = SunsetJournal.AppareilEnMain()
    if not wep or not wep:GetViseur() then return end
    local tFiltre = C.Filtres[wep.iFiltre or 1]
    if not tFiltre or tFiltre.couleur == nil then return end
    tCM["$pp_colour_colour"] = tFiltre.couleur
    tCM["$pp_colour_contrast"] = tFiltre.contraste or 1
    tCM["$pp_colour_brightness"] = tFiltre.luminosite or 0
    DrawColorModify(tCM)
    if tFiltre.teinte then Teinte(tFiltre.teinte, ScrW(), ScrH()) end
end)

hook.Add("PostDrawHUD", "SunsetJournal:Eclair", function()
    local f = SunsetJournal.fEclair
    if not f then return end
    local a = 1 - (RealTime() - f) / 0.35
    if a <= 0 then SunsetJournal.fEclair = nil return end
    surface.SetDrawColor(255, 255, 255, 230 * a)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)

