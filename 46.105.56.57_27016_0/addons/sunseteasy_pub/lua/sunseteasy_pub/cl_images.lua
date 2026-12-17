-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/sunseteasy_pub/cl_images.lua
--[[
    Sunset EasyRP - PUBLICITES
    Images (client) : telechargement imgur, cache disque, defilement.

    Rien n'est telecharge tant que le joueur n'a vu aucune pub : la
    premiere pub dessinee appelle SunsetPub.DemarrerImages().
    Une image a la fois, gardee dans data/sunseteasy_pub/ (nom = CRC du
    lien) : au prochain join, pas de nouveau telechargement.
    Pas de DHTML (crash des clients 32 bits) : http.Fetch + Material().

    Defilement cale sur CurTime() : tous les joueurs et toutes les pubs
    changent d'image en meme temps.
]]--

SunsetPub = SunsetPub or {}

local DOSSIER = "sunseteasy_pub"

local tListe          -- liens recus du serveur (nil = pas encore recus)
local nIntervalle, nFondu
local tEtat  = {}     -- lien -> { mat, u0, v0, u1, v1 } ou { erreur = "..." }
local tEssais = {}    -- lien -> nombre d'echecs
local tFile  = {}     -- liens a traiter
local bDemarre, bOccupe = false, false

local function liste()
    if tListe then return tListe end
    -- avant la reponse du serveur : le meme fichier config, cote client
    local t, tVus = {}, {}
    for _, sBrut in ipairs(SunsetPub.Config.Images or {}) do
        local sLien = SunsetPub.NormaliserLien(sBrut)
        if sLien and not tVus[sLien] then
            tVus[sLien] = true
            t[#t + 1] = sLien
        end
    end
    return t
end

-- Largeur, hauteur et type ("png"/"jpg") lus dans l'en-tete du fichier.
local function enTete(s)
    if string.sub(s, 1, 8) == "\137PNG\r\n\26\n" and #s >= 24 then
        local function u32(i)
            local a, b, c, d = string.byte(s, i, i + 3)
            return ((a * 256 + b) * 256 + c) * 256 + d
        end
        return u32(17), u32(21), "png"
    end

    if string.sub(s, 1, 3) == "\255\216\255" then
        local i, n = 3, #s
        while i + 8 <= n do
            if string.byte(s, i) ~= 255 then
                i = i + 1
            else
                local m = string.byte(s, i + 1)
                if m == 255 then
                    i = i + 1
                elseif m == 0xD8 or m == 0x01 or (m >= 0xD0 and m <= 0xD7) then
                    i = i + 2
                else
                    -- SOF0..SOF15 (sauf DHT C4, JPG C8, DAC CC) : dimensions
                    if m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
                        local h = string.byte(s, i + 5) * 256 + string.byte(s, i + 6)
                        local w = string.byte(s, i + 7) * 256 + string.byte(s, i + 8)
                        return w, h, "jpg"
                    end
                    i = i + 2 + string.byte(s, i + 2) * 256 + string.byte(s, i + 3)
                end
            end
        end
        return nil, nil, "jpg"
    end

    return nil
end

-- Recadrage centre en 16:9 (jamais deforme).
local function uvRecadrage(w, h)
    local nCible = 16 / 9
    if not w or not h or w <= 0 or h <= 0 then return 0, 0, 1, 1 end
    local r = w / h
    if r > nCible then
        local k = (1 - nCible / r) / 2
        return k, 0, 1 - k, 1
    end
    local k = (1 - r / nCible) / 2
    return 0, k, 1, 1 - k
end

local suivant

local function echec(sLien, sRaison)
    bOccupe = false
    tEssais[sLien] = (tEssais[sLien] or 0) + 1
    if tEssais[sLien] < 2 then
        -- un seul nouvel essai, une minute plus tard (imgur qui rame...)
        timer.Simple(60, function()
            tFile[#tFile + 1] = sLien
            suivant()
        end)
    else
        tEtat[sLien] = { erreur = sRaison }
        print(("[SunsetPub] Image non chargee : %s (%s)"):format(sLien, sRaison))
    end
    timer.Simple(0, suivant)
end

local function chargerMateriau(sLien, sChemin, sContenu)
    local w, h = enTete(sContenu)
    local mat = Material("data/" .. sChemin, "smooth mips")
    if not mat or mat:IsError() then
        tEtat[sLien] = { erreur = "image illisible par Garry's Mod" }
        print(("[SunsetPub] Image illisible : %s"):format(sLien))
        return
    end
    local u0, v0, u1, v1 = uvRecadrage(w, h)
    tEtat[sLien] = { mat = mat, u0 = u0, v0 = v0, u1 = u1, v1 = v1 }
end

function suivant()
    if bOccupe then return end
    local sLien = table.remove(tFile, 1)
    if not sLien then return end
    if tEtat[sLien] then return suivant() end

    local sBase = DOSSIER .. "/" .. util.CRC(sLien)
    for _, sExt in ipairs({ "png", "jpg" }) do
        local sChemin = sBase .. "." .. sExt
        if file.Exists(sChemin, "DATA") then
            chargerMateriau(sLien, sChemin, file.Read(sChemin, "DATA") or "")
            timer.Simple(0, suivant) -- un Material() par frame au plus
            return
        end
    end

    bOccupe = true
    http.Fetch(sLien, function(sCorps, nTaille, _, nCode)
        if nCode ~= 200 then return echec(sLien, "HTTP " .. tostring(nCode)) end
        if nTaille > (SunsetPub.Config.PoidsMax or 4194304) then return echec(sLien, "image trop lourde") end
        local _, _, sExt = enTete(sCorps)
        if not sExt then return echec(sLien, "pas un PNG/JPG (GIF et WEBP non supportes)") end

        file.CreateDir(DOSSIER)
        local sChemin = sBase .. "." .. sExt
        file.Write(sChemin, sCorps)
        bOccupe = false
        chargerMateriau(sLien, sChemin, sCorps)
        timer.Simple(0, suivant)
    end, function(sErr)
        echec(sLien, tostring(sErr))
    end)
end

-- Appelee par la premiere pub dessinee.
function SunsetPub.DemarrerImages()
    if bDemarre then return end
    bDemarre = true
    for _, sLien in ipairs(liste()) do tFile[#tFile + 1] = sLien end
    suivant()
end

-- Supprime du cache disque les images qui ne sont plus dans la config.
local function nettoyerCache(t)
    local tGarder = {}
    for _, sLien in ipairs(t) do tGarder[util.CRC(sLien)] = true end
    for _, sFichier in ipairs((file.Find(DOSSIER .. "/*", "DATA"))) do
        local sCrc = string.match(sFichier, "^(%d+)%.")
        if sCrc and not tGarder[sCrc] then file.Delete(DOSSIER .. "/" .. sFichier) end
    end
end

net.Receive("SunsetPub_Images", function()
    local t = {}
    for i = 1, net.ReadUInt(6) do t[i] = net.ReadString() end
    nIntervalle = net.ReadFloat()
    nFondu = net.ReadFloat()
    tListe = t
    nettoyerCache(t)
    if bDemarre then
        for _, sLien in ipairs(t) do
            if not tEtat[sLien] then tFile[#tFile + 1] = sLien end
        end
        suivant()
    end
end)

hook.Add("InitPostEntity", "SunsetPub_Demande", function()
    net.Start("SunsetPub_Demande")
    net.SendToServer()
end)

-- =====================================================
--  Defilement
-- =====================================================

local nFrame, tPretes = -1, {}

-- Images chargees, dans l'ordre de la config (calcule une fois par frame).
function SunsetPub.ImagesPretes()
    local f = FrameNumber()
    if f == nFrame then return tPretes end
    nFrame = f
    tPretes = {}
    for _, sLien in ipairs(liste()) do
        local e = tEtat[sLien]
        if e and e.mat then tPretes[#tPretes + 1] = e end
    end
    return tPretes
end

-- Image a afficher, image precedente (pendant le fondu) et avancement du
-- fondu (0 -> 1).
function SunsetPub.ImageCourante(t)
    local n = #t
    if n <= 1 then return t[1], nil, 1 end
    local nI = math.max(tonumber(nIntervalle or SunsetPub.Config.Intervalle) or 10, 1)
    local nF = math.Clamp(tonumber(nFondu or SunsetPub.Config.Fondu) or 0.8, 0.01, nI)
    local T = CurTime()
    local iCreneau = math.floor(T / nI)
    local nDans = T - iCreneau * nI
    local cur = t[iCreneau % n + 1]
    if nDans < nF then
        return cur, t[(iCreneau - 1) % n + 1], nDans / nF
    end
    return cur, nil, 1
end

