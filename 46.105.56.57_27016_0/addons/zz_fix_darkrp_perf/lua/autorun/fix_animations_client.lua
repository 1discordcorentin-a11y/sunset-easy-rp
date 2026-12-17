-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_animations_client.lua
-- =====================================================================
--  Sunset EasyRP — Animations des joueurs, dans le JEU DES JOUEURS : moins de calcul par image
--
--  SUNSET PERF 28/10/2026 : capture client du 28/10 19h44 (65-70 joueurs,
--  49 images/s, 8,1 ms de Lua par image) : le jeu de chaque joueur calcule
--  l'animation de chaque joueur visible a CHAQUE IMAGE (~39 par image), ~1 ms
--  de Lua par image en tout. Memes lenteurs que sur le serveur
--  (fix_animations_caches.lua), plus cheres ici (images bien plus frequentes que
--  les ticks, LookupSequence ~7 us chez le joueur) :
--    - sitanywhere (SitAnyG_CalcMainActivity, 0,293 ms par image) fait
--      ply:LookupSequence("pose_ducking_02") (recherche par nom dans toutes les
--      sequences du modele) a CHAQUE appel, avant de regarder si le joueur est
--      assis par terre (presque jamais) ;
--    - GM:HandlePlayerDriving (0,114 ms) refait 2 a 4 LookupSequence par image
--      pour chaque joueur en vehicule (siege sitanywhere, chaise, voiture) ;
--    - Glide (0,042 + 0,030 ms) cherche un vehicule Glide meme pour les pietons ;
--    - GM:UpdateAnimation : en vehicule, Vector(0, 0, 1) neuf a chaque image.
--  Ici, a resultat identique pour tous les joueurs (memes activites, sequences,
--  vitesses de lecture et poses : meme rendu) :
--    - sitanywhere et Glide ne sont appeles que dans le seul cas ou ils font
--      quelque chose (assis par terre / en vehicule) ;
--    - les LookupSequence de HandlePlayerDriving sont memorises par modele (le
--      numero d'une sequence ne depend que du modele) ;
--    - UpdateAnimation : Vector(0, 0, 1) cree une fois pour toutes et la pose
--      vehicle_steer d'un siege n'est plus lue pour rien (elle est remplacee).
--  Banc LuaJIT : memes appels moteur (poses, sequences, gestes, flex), memes
--  activites renvoyees et meme etat final des joueurs et vehicules, sur ~600 000
--  appels tires au hasard (lua refresh, double chargement, coupure, code d'origine
--  modifie, profil de la capture : 11 % des joueurs visibles en vehicule).
--  LookupSequence par appel : 1,31 -> 0,03 ; Vector crees : -0,11 par appel.
--  Gain attendu : ~-0,4 ms de Lua par image (sitanywhere -0,28, conduite -0,09,
--  Glide -0,03) et ~-12 Ko/s de dechets.
--  Chaque fonction reprise (GM:HandlePlayerDriving et GM:UpdateAnimation du
--  base, hooks sitanywhere et Glide) est relue dans son fichier au chargement :
--  si son code a change (mise a jour de GMod ou de l'addon), on n'y touche pas.
--  (La bouche, GM:MouthMoveAnimation, est allegee dans opti_sunseteasy_vape.)
--
--  Coupure, pour tous les joueurs (console serveur, suivie en 5 s) :
--  sunset_anim_client 0. Etat (console du joueur) : sunset_anim_client_etat
--
--  Fichier partage (le serveur ne fait que creer la ConVar). Nouveau fichier :
--  les joueurs le recoivent au prochain redemarrage. Lua refresh possible (rien
--  n'est enveloppe deux fois).
-- =====================================================================

AddCSLuaFile()

local cvOn = CreateConVar("sunset_anim_client", "1", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "1 = chez les joueurs, animations sans les recherches inutiles (sitanywhere, Glide, vehicules), resultat identique, 0 = code d'origine")

if SERVER then return end

SunsetAnimClient = SunsetAnimClient or {}
local S = SunsetAnimClient
S.orig = S.orig or setmetatable({}, { __mode = "k" }) -- [enveloppe] = hook d'origine
S.actif = {}

-- Enveloppes posees par CE chargement du fichier (au lua refresh, celles de la
-- version precedente sont refaites a partir du hook d'origine)
local tActuelles = setmetatable({}, { __mode = "k" })
local SOURCE = debug.getinfo(1, "S").source
local bRapide = cvOn:GetBool()

local function upvalue(fn, sName)
    if not isfunction(fn) then return end
    for i = 1, 100 do
        local n, v = debug.getupvalue(fn, i)
        if n == nil then return end
        if n == sName then return v end
    end
end

local function deCeFichier(fn)
    return isfunction(fn) and debug.getinfo(fn, "S").source == SOURCE
end

-- Texte d'un fichier Lua chez le joueur : d'abord la version envoyee par le
-- serveur (celle qui tourne), sinon celle du disque (base, Workshop)
local function lire(sChemin)
    local sLua = sChemin:match("^lua/(.+)$") or sChemin:match("/lua/(.+)$")
    return (sLua and file.Read(sLua, "LUA")) or file.Read(sChemin, "LUA") or file.Read(sChemin, "GAME")
end

-- Empreinte du code d'une fonction (ses lignes relues dans son fichier, sans
-- les espaces) : on ne reprend une fonction que si c'est exactement celle etudiee
local function empreinte(fn)
    if not isfunction(fn) then return end
    local info = debug.getinfo(fn, "S")
    if info.what ~= "Lua" or info.source:sub(1, 1) ~= "@" then return end
    local sTexte = lire(info.source:sub(2))
    if not sTexte then return end
    local t, i = {}, 0
    for sLigne in (sTexte .. "\n"):gmatch("(.-)\n") do
        i = i + 1
        if i > info.lastlinedefined then break end
        if i >= info.linedefined then t[#t + 1] = sLigne end
    end
    local s, h = table.concat(t):gsub("%s", ""), 0
    for k = 1, #s do h = (h * 31 + s:byte(k)) % 4294967296 end
    return #s .. ":" .. h
end

-- ---------------------------------------------------------------------
--  Numero d'une sequence par son nom : ne depend que du modele, memorise
-- ---------------------------------------------------------------------
local tSequences = {} -- [modele] = { [nom] = numero }

local function sequence(ply, sNom)
    local sModele = ply:GetModel()
    local t = tSequences[sModele]
    if not t then
        if not sModele then return (ply:LookupSequence(sNom)) end
        t = {}
        tSequences[sModele] = t
    end
    local iSeq = t[sNom]
    if not iSeq then
        iSeq = ply:LookupSequence(sNom)
        t[sNom] = iSeq
    end
    return iSeq
end

-- GM:HandlePlayerDriving du base (gamemodes/base/gamemode/animations.lua:139),
-- meme code, LookupSequence memorise (meme empreinte que cote serveur)
local EMPREINTE_CONDUITE = "1746:1977572378"

local function HandlePlayerDrivingRapide(self, ply, plyTable)
    if not plyTable then plyTable = ply:GetTable() end

    -- Sans parent, le joueur est dans l'animation de sortie du vehicule
    if not ply:InVehicle() or not IsValid(ply:GetParent()) then return false end

    local pVehicle = ply:GetVehicle()

    if not pVehicle.HandleAnimation and pVehicle.GetVehicleClass then
        local listEntr = list.GetEntry("Vehicles", pVehicle:GetVehicleClass())
        if listEntr and listEntr.Members and listEntr.Members.HandleAnimation then
            pVehicle.HandleAnimation = listEntr.Members.HandleAnimation
        else
            pVehicle.HandleAnimation = true -- une seule recherche dans la liste par vehicule
        end
    end

    if isfunction(pVehicle.HandleAnimation) then
        local seq = pVehicle:HandleAnimation(ply)
        if seq ~= nil then
            plyTable.CalcSeqOverride = seq
        end
    end

    if plyTable.CalcSeqOverride == -1 then -- pas d'animation donnee par le vehicule
        local class = pVehicle:GetClass()
        if class == "prop_vehicle_jeep" then
            plyTable.CalcSeqOverride = sequence(ply, "drive_jeep")
        elseif class == "prop_vehicle_airboat" then
            plyTable.CalcSeqOverride = sequence(ply, "drive_airboat")
        elseif class == "prop_vehicle_prisoner_pod" and pVehicle:GetModel() == "models/vehicles/prisoner_pod_inner.mdl" then
            plyTable.CalcSeqOverride = sequence(ply, "drive_pd")
        else
            plyTable.CalcSeqOverride = sequence(ply, "sit_rollercoaster")
        end
    end

    local use_anims = plyTable.CalcSeqOverride == sequence(ply, "sit_rollercoaster") or plyTable.CalcSeqOverride == sequence(ply, "sit")
    if use_anims and ply:GetAllowWeaponsInVehicle() and IsValid(ply:GetActiveWeapon()) then
        local holdtype = ply:GetActiveWeapon():GetHoldType()
        if holdtype == "smg" then holdtype = "smg1" end

        local seqid = sequence(ply, "sit_" .. holdtype)
        if seqid ~= -1 then
            plyTable.CalcSeqOverride = seqid
        end
    end

    return true
end

-- GM:UpdateAnimation du base (animations.lua:197) cote joueur, meme code :
-- Vector(0, 0, 1) cree une fois, vehicle_steer d'un siege pas lu pour rien
-- (meme empreinte que cote serveur : c'est le meme fichier)
local EMPREINTE_UPDATE = "1278:3133902089"
local vHaut = Vector(0, 0, 1)

local function UpdateAnimationRapide(self, ply, velocity, maxseqgroundspeed)
    local len = velocity:Length()
    local movement = 1.0

    if len > 0.2 then
        movement = len / maxseqgroundspeed
    end

    local rate = math.min(movement, 2)

    -- sous l'eau : toujours en train de nager
    if ply:WaterLevel() >= 2 then
        rate = math.max(rate, 0.5)
    elseif not ply:IsOnGround() and len >= 1000 then
        rate = 0.1
    end

    ply:SetPlaybackRate(rate)

    if ply:InVehicle() then
        -- bras de l'animation "rollercoaster"
        local Vehicle = ply:GetVehicle()
        local Velocity = Vehicle:GetVelocity()
        local fwd = Vehicle:GetUp()
        local dp = fwd:Dot(vHaut)
        ply:SetPoseParameter("vertical_velocity", (dp < 0 and dp or 0) + fwd:Dot(Velocity) * 0.005)

        -- volant du vehicule transmis au joueur (siege : 0,5, pas de volant)
        local steer
        if Vehicle:GetClass() == "prop_vehicle_prisoner_pod" then
            steer = 0.5
            ply:SetPoseParameter("aim_yaw", math.NormalizeAngle(ply:GetAimVector():Angle().y - Vehicle:GetAngles().y - 90))
        else
            steer = Vehicle:GetPoseParameter("vehicle_steer")
        end

        -- 0..1 (reseau) -> -1..1 (pose) cote joueur
        steer = steer * 2 - 1
        ply:SetPoseParameter("vehicle_steer", steer)
    end

    GAMEMODE:GrabEarAnimation(ply)
    GAMEMODE:MouthMoveAnimation(ply)
end

-- ---------------------------------------------------------------------
--  Hooks d'addons appeles seulement dans le cas ou ils font quelque chose
-- ---------------------------------------------------------------------
local function enVehicule(ply) return ply:InVehicle() end

-- glide/sh_player.lua : Player:GlideGetVehicle() renvoie nil hors vehicule
local function glideOk()
    return empreinte(FindMetaTable("Player").GlideGetVehicle) == "185:583696335"
end

local GARDES = {
    CalcMainActivity = {
        -- sitanywhere/ground_sit.lua : ne renvoie rien sauf assis par terre
        -- (NWBool "SitAnyG_"), mais fait son LookupSequence avant de regarder
        SitAnyG_CalcMainActivity = {
            verifier = function(fn) return empreinte(fn) == "205:3460052552" and upvalue(fn, "TAG") == "SitAnyG_" end,
            garde = function(ply) return ply:GetNWBool("SitAnyG_") end,
        },
        -- glide/sh_anims.lua : ne renvoie rien hors d'un vehicule Glide
        ["Glide.OverridePlayerActivity"] = {
            verifier = function(fn) return empreinte(fn) == "1061:3367697473" and glideOk() end,
            garde = enVehicule,
        },
    },
    UpdateAnimation = {
        ["Glide.OverridePlayerAnim"] = {
            verifier = function(fn) return empreinte(fn) == "738:3599540628" and glideOk() end,
            garde = enVehicule,
        },
    },
}

local function envelopperHook(sEvent, sName, fOrig, tG)
    local garde = tG.verifier(fOrig) and tG.garde
    S.actif[sName] = garde and true or false
    if not garde then
        -- code different : hook d'origine tel quel (enveloppe d'une version precedente retiree)
        if hook.GetTable()[sEvent][sName] ~= fOrig then hook.Add(sEvent, sName, fOrig) end
        tActuelles[fOrig] = true -- deja examine : pas relu toutes les 5 s
        return
    end

    local fNew = function(ply, ...)
        if bRapide and not garde(ply) then return end
        return fOrig(ply, ...)
    end
    S.orig[fNew] = fOrig
    tActuelles[fNew] = true
    hook.Add(sEvent, sName, fNew)
end

local function envelopper()
    local GM = GAMEMODE
    if not istable(GM) then return end

    -- Fonctions du gamemode : remplacees seulement si c'est le code etudie, et
    -- jamais par-dessus celle d'un autre (notre version, refaite au lua refresh)
    if isfunction(GM.HandlePlayerDriving) and not GM.SunsetHandlePlayerDrivingOrig
        and empreinte(GM.HandlePlayerDriving) == EMPREINTE_CONDUITE then
        GM.SunsetHandlePlayerDrivingOrig = GM.HandlePlayerDriving
    end
    S.actif.HandlePlayerDriving = GM.SunsetHandlePlayerDrivingOrig ~= nil
    if GM.SunsetHandlePlayerDrivingOrig and (GM.HandlePlayerDriving == GM.SunsetHandlePlayerDrivingOrig or deCeFichier(GM.HandlePlayerDriving)) then
        GM.HandlePlayerDriving = bRapide and HandlePlayerDrivingRapide or GM.SunsetHandlePlayerDrivingOrig
    end

    if isfunction(GM.UpdateAnimation) and not GM.SunsetUpdateAnimationOrig
        and empreinte(GM.UpdateAnimation) == EMPREINTE_UPDATE then
        GM.SunsetUpdateAnimationOrig = GM.UpdateAnimation
    end
    S.actif.UpdateAnimation = GM.SunsetUpdateAnimationOrig ~= nil
    if GM.SunsetUpdateAnimationOrig and (GM.UpdateAnimation == GM.SunsetUpdateAnimationOrig or deCeFichier(GM.UpdateAnimation)) then
        GM.UpdateAnimation = bRapide and UpdateAnimationRapide or GM.SunsetUpdateAnimationOrig
    end

    -- Hooks des addons (sitanywhere, Glide)
    for sEvent, tEvent in pairs(GARDES) do
        local t = hook.GetTable()[sEvent]
        for sName, tG in pairs(tEvent) do
            local fn = istable(t) and t[sName]
            if isfunction(fn) and not tActuelles[fn] then
                -- enveloppe d'une version precedente : on repart du hook d'origine
                envelopperHook(sEvent, sName, S.orig[fn] or fn, tG)
            end
        end
    end
end

local function resume()
    if not bRapide then return "COUPE (sunset_anim_client 1 cote serveur pour activer)" end
    local t = {}
    for k, v in SortedPairs(S.actif) do t[#t + 1] = k .. (v and " oui" or " NON (code different, laisse tel quel)") end
    return #t > 0 and table.concat(t, ", ") or "en attente (InitPostEntity)"
end

-- Apres les addons (hooks poses au chargement) ; une seconde passe rattrape les
-- hooks ajoutes un peu plus tard
hook.Add("InitPostEntity", "SunsetAnimClient", function()
    envelopper()
    timer.Simple(10, envelopper)
end)
if GAMEMODE then envelopper() end -- lua refresh en cours de partie

-- SUNSET PERF 29/10/2026 (2) : recharger sitanywhere ou Glide (lua refresh) refait
-- leur hook.Add et remet leur hook brut par-dessus notre enveloppe (vu cote
-- serveur le 29/10). Un hook repris qui n'est plus le notre est re-enveloppe
-- dans les 5 s, sauf pendant une capture du profileur (il enveloppe lui-meme
-- chaque hook, puis remet le notre a la fin).
-- Srlion's Hook Library (en prod, Workshop 1907060869, aussi chez les joueurs) :
-- hook.GetTable() y recopie tous les hooks du jeu a chaque appel. Le controle lit
-- sa table interne (upvalue "events" de hook.GetTable : [evenement] = { [0] =
-- listes d'appel, [nom] = { real_func = fonction passee a hook.Add } }), sans
-- copie ; avec une autre bibliotheque, hook.GetTable() comme avant.
local function eventsSrlion()
    if hook.Author ~= "Srlion" then return end
    local t = upvalue(hook.GetTable, "events")
    return istable(t) and t or nil
end

local function hookBrut()
    local tEv = eventsSrlion()
    local tAll = tEv or hook.GetTable()
    for sEvent, tEvent in pairs(GARDES) do
        local t = tAll[sEvent]
        if istable(t) then
            for sName in pairs(tEvent) do
                local fn = t[sName]
                if tEv then fn = istable(fn) and fn.real_func end
                if isfunction(fn) and not tActuelles[fn] then return true end
            end
        end
    end
    return false
end

-- ConVar repliquee : son callback ne se declenche pas chez le joueur, on la relit
timer.Create("SunsetAnimClient", 5, 0, function()
    local b = cvOn:GetBool()
    if b ~= bRapide then
        bRapide = b
        envelopper()
    elseif not (SProf and SProf.ClientActive) and hookBrut() then
        envelopper()
    end
end)

concommand.Add("sunset_anim_client_etat", function() print("[Sunset] Animations (jeu du joueur), calcul allege : " .. resume()) end)

