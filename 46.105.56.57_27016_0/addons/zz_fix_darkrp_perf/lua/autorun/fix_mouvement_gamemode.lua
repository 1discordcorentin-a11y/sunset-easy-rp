-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_mouvement_gamemode.lua
-- =====================================================================
--  Sunset EasyRP — Mouvement des joueurs : chaine du gamemode sans detours
--
--  SUNSET PERF 29/10/2026 : capture du 28/10 20h42 (85 joueurs, 10 min) : ces
--  fonctions tournent pour CHAQUE commande de CHAQUE joueur (836 721 appels en
--  10 min, ~87 par tick) :
--    - GM:SetupMove (darkrp sh_gamemode_functions.lua:1)   0,105 ms/tick
--    - GM:StartCommand (darkrp, meme fichier :8)            0,056 ms/tick
--    - GM:FinishMove (base shared.lua:189)                  0,046 ms/tick
--    - GM:Move (base shared.lua:168)                        0,043 ms/tick
--    - hook SetupMove DarkRP_DoorRamJump (door_ram)         0,057 ms/tick
--    - hook SetupMove Glide.CacheCameraLocation (Workshop)  0,047 ms/tick
--  Pour un joueur a pied, hors drive (presque tous), SetupMove/Move/FinishMove
--  passent par drive.StartMove -> drive.GetMethod -> player_manager.RunClass
--  -> LookupPlayerClass -> classe:StartMove() (vide pour player_darkrp), avec
--  plusieurs Player.__index : 5 a 7 fonctions Lua pour ne rien faire.
--
--  Ici, meme resultat, meme ordre des appels qui comptent :
--    - joueur qui ne drive pas et dont la classe est deja en cache (cas de
--      LookupPlayerClass "current class is still good") : on appelle
--      directement la fonction de la classe, comme RunClass ; sinon (drive,
--      classe a recreer, fonction absente) : fonction d'origine telle quelle ;
--    - StartCommand / DoorRamJump / Glide : memes tests, faits avec les
--      fonctions C de Entity / Player (sans passer par __index) ; Glide n'est
--      appele que pour un joueur assis dans un siege (sinon il ne fait rien).
--  Les fonctions de base appelees (drive.*, player_manager.RunClass) sont
--  comparees a celles etudiees a chaque appel : si un addon les remplace,
--  on repasse par la fonction d'origine. Chaque fonction reprise est relue
--  dans son fichier au chargement (empreinte) : si son code a change (mise a
--  jour de GMod, DarkRP ou Glide), on n'y touche pas.
--  Cote SERVEUR seulement : le joueur predit son mouvement avec le code
--  d'origine, qui donne exactement le meme resultat (rien a envoyer au client).
--
--  Coupure : sunset_mouvement_rapide 0. Etat : lua_run PrintTable(SunsetMouvement.actif)
--  Nouveau fichier : lua_openscript autorun/fix_mouvement_gamemode.lua (ou au
--  prochain redemarrage). Lua refresh possible (rien n'est enveloppe deux fois).
-- =====================================================================

if not SERVER then return end

local cvOn = CreateConVar("sunset_mouvement_rapide", "1", FCVAR_ARCHIVE,
    "1 = mouvement des joueurs sans detours dans le gamemode (resultat identique), 0 = code d'origine")

SunsetMouvement = SunsetMouvement or {}
local S = SunsetMouvement
S.orig = S.orig or {} -- [nom] = fonction d'origine
S.actif = {}

local PLY = FindMetaTable("Player")
local ENT = FindMetaTable("Entity")
local WEP = FindMetaTable("Weapon")
local VEH = FindMetaTable("Vehicle")
local SOURCE = debug.getinfo(1, "S").source
local tVide = {}

local function deCeFichier(fn)
    return isfunction(fn) and debug.getinfo(fn, "S").source == SOURCE
end

-- Empreinte du code d'une fonction (ses lignes relues dans son fichier, sans
-- les espaces), meme calcul que fix_animations_caches.lua
local function empreinte(fn)
    if not isfunction(fn) then return end
    local info = debug.getinfo(fn, "S")
    if info.what ~= "Lua" or info.source:sub(1, 1) ~= "@" then return end
    local sChemin = info.source:sub(2)
    local sLua = sChemin:match("^lua/(.+)$") or sChemin:match("/lua/(.+)$")
    local sTexte = file.Read(sChemin, "GAME") or (sLua and file.Read(sLua, "LUA"))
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

local function upvalue(fn, sName)
    if not isfunction(fn) then return end
    for i = 1, 100 do
        local n, v = debug.getupvalue(fn, i)
        if n == nil then return end
        if n == sName then return v end
    end
end

-- Code etudie (empreintes des fichiers du serveur)
local EMP = {
    DarkRPSetupMove    = "150:2360800035",  -- darkrp modules/base/sh_gamemode_functions.lua:1
    DarkRPStartCommand = "215:1732395804",  -- darkrp modules/base/sh_gamemode_functions.lua:8
    BaseMove           = "124:3341319093",  -- base gamemode/shared.lua:168
    BaseSetupMove      = "151:3955223104",  -- base gamemode/shared.lua:179
    BaseFinishMove     = "142:3751931656",  -- base gamemode/shared.lua:189
    GetMethod          = "779:1705619884",  -- includes/modules/drive.lua:56
    DriveStartMove     = "116:2152497113",  -- drive.lua:169
    DriveMove          = "98:3627187959",   -- drive.lua:183
    DriveFinishMove    = "161:3631076219",  -- drive.lua:196
    LookupPlayerClass  = "822:730784675",   -- includes/modules/player_manager.lua:306
    RunClass           = "222:1113851674",  -- player_manager.lua:417
    DoorRamJump        = "255:3008123298",  -- darkrp entities/weapons/door_ram/shared.lua:314
    GlideCamera        = "278:4125832419",  -- glide sh_player.lua:96
    GlideGetVehicle    = "185:583696335",   -- glide sh_player.lua:4
}

-- Fonctions de base attendues (relevees a l'installation)
local fGetMethod, fDriveStart, fDriveMove, fDriveFinish, fRunClass

local function baseOk()
    return drive.GetMethod == fGetMethod and player_manager.RunClass == fRunClass
end

-- Classe du joueur quand LookupPlayerClass la rendrait telle quelle (cache bon).
-- nil = pas de classe (RunClass ne fait rien), false = chemin d'origine.
local function classe(ply)
    local id = PLY.GetClassID(ply)
    if id == 0 then return nil end
    local c = (ENT.GetTable(ply) or tVide).m_CurrentPlayerClass
    if c and c.Player == ply and c.ClassID == id and c.Func then return c end
    return false
end

-- ---------------------------------------------------------------------
--  GM:SetupMove (DarkRP) + GM:SetupMove du base (self.Sandbox.SetupMove)
-- ---------------------------------------------------------------------
local fBaseSetupMove

local function SetupMoveRapide(self, ply, mv, cmd)
    if PLY.isArrested(ply) then
        mv:SetMaxClientSpeed(self.Config.arrestspeed)
    end

    -- return self.Sandbox.SetupMove(self, ply, mv, cmd), sans les detours :
    local fBase = self.Sandbox.SetupMove
    if fBase ~= fBaseSetupMove or drive.StartMove ~= fDriveStart or not baseOk() or PLY.IsDrivingEntity(ply) then
        return fBase(self, ply, mv, cmd)
    end
    local c = classe(ply)
    if c == nil then return end
    local f = c and c.StartMove
    if not f then return fBase(self, ply, mv, cmd) end
    if f(c, mv, cmd) then return true end
end

-- ---------------------------------------------------------------------
--  GM:Move et GM:FinishMove du base
-- ---------------------------------------------------------------------
local fBaseMove, fBaseFinishMove

local function MoveRapide(self, ply, mv)
    if drive.Move ~= fDriveMove or not baseOk() or PLY.IsDrivingEntity(ply) then
        return fBaseMove(self, ply, mv)
    end
    local c = classe(ply)
    if c == nil then return end
    local f = c and c.Move
    if not f then return fBaseMove(self, ply, mv) end
    if f(c, mv) then return true end
end

local function FinishMoveRapide(self, ply, mv)
    if drive.FinishMove ~= fDriveFinish or not baseOk() or PLY.IsDrivingEntity(ply) then
        return fBaseFinishMove(self, ply, mv)
    end
    local c = classe(ply)
    if c == nil then return end
    local f = c and c.FinishMove
    if not f then return fBaseFinishMove(self, ply, mv) end
    if f(c, mv) then return true end
end

-- ---------------------------------------------------------------------
--  GM:StartCommand (DarkRP) : memes tests sans Weapon.__index
-- ---------------------------------------------------------------------
-- wep:IsValid() et wep.startDarkRPCommand passent par Weapon.__index (ou
-- Entity.__index pour NULL) : Weapon[cle], Entity[cle], puis la table de
-- l'entite. Ni Weapon ni Entity n'ont de champ startDarkRPCommand.
local function StartCommandRapide(self, ply, usrcmd)
    local wep = PLY.GetActiveWeapon(ply)
    if ENT.IsValid(wep) then
        local f = (ENT.GetTable(wep) or tVide).startDarkRPCommand
        if isfunction(f) then
            f(wep, usrcmd)
        end
    end
end

-- ---------------------------------------------------------------------
--  Hooks SetupMove : DarkRP_DoorRamJump et Glide.CacheCameraLocation
-- ---------------------------------------------------------------------
local function DoorRamJumpRapide(ply, mv)
    local wep = PLY.GetActiveWeapon(ply)
    if not ENT.IsValid(wep) or ENT.GetClass(wep) ~= "door_ram" or not wep.GetIronsights or not wep:GetIronsights() then return end

    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
end

-- ply:GlideGetVehicle() rend nil si le siege n'est pas valide : le hook ne
-- fait alors rien. Sinon, hook d'origine tel quel.
local fGlideOrig
local function GlideCameraRapide(ply, mv, cmd)
    if not ENT.IsValid(PLY.GetVehicle(ply)) then return end
    return fGlideOrig(ply, mv, cmd)
end

-- ---------------------------------------------------------------------
--  Installation
-- ---------------------------------------------------------------------
-- Reprend GM[sNom] : l'original est garde dans GM["Sunset" .. sNom .. "Orig"]
-- (une seule fois), notre version est refaite a chaque chargement du fichier.
local function prendreGM(GM, sNom, sEmp, fRapide, bOk)
    local sOrig = "Sunset" .. sNom .. "Orig"
    local fCur = GM[sNom]
    if not deCeFichier(fCur) then
        if empreinte(fCur) ~= sEmp then S.actif[sNom] = false return end
        GM[sOrig] = fCur
    end
    local fOrig = GM[sOrig]
    if not isfunction(fOrig) then S.actif[sNom] = false return end
    S.orig[sNom] = fOrig
    S.actif[sNom] = bOk and true or false
    GM[sNom] = (bOk and cvOn:GetBool()) and fRapide or fOrig
    return fOrig
end

-- Reprend un hook (meme cle : il garde sa place dans la table des hooks)
local function prendreHook(sEvent, sNom, sEmp, fRapide, bOk)
    local t = hook.GetTable()[sEvent]
    local fCur = istable(t) and t[sNom]
    if not isfunction(fCur) then S.actif[sNom] = nil return end
    local fOrig = fCur
    if deCeFichier(fCur) then fOrig = S.orig[sNom] end
    if not isfunction(fOrig) or empreinte(fOrig) ~= sEmp then S.actif[sNom] = false return end
    S.orig[sNom] = fOrig
    S.actif[sNom] = bOk and true or false
    hook.Add(sEvent, sNom, (bOk and cvOn:GetBool()) and fRapide or fOrig)
    return fOrig
end

local function installer()
    local GM = GAMEMODE
    if not istable(GM) or not istable(drive) or not istable(player_manager) then return end

    -- Fonctions de base : celles etudiees, sinon rien n'est repris
    local bBase = empreinte(drive.GetMethod) == EMP.GetMethod
        and empreinte(player_manager.RunClass) == EMP.RunClass
        and empreinte(upvalue(player_manager.RunClass, "LookupPlayerClass")) == EMP.LookupPlayerClass
        and PLY.m_CurrentPlayerClass == nil and ENT.m_CurrentPlayerClass == nil
    fGetMethod, fRunClass = drive.GetMethod, player_manager.RunClass
    fDriveStart = empreinte(drive.StartMove) == EMP.DriveStartMove and drive.StartMove or nil
    fDriveMove = empreinte(drive.Move) == EMP.DriveMove and drive.Move or nil
    fDriveFinish = empreinte(drive.FinishMove) == EMP.DriveFinishMove and drive.FinishMove or nil

    -- SetupMove : celui de DarkRP, qui appelle celui du base (self.Sandbox)
    local fSandbox = istable(GM.Sandbox) and GM.Sandbox.SetupMove
    fBaseSetupMove = empreinte(fSandbox) == EMP.BaseSetupMove and fSandbox or nil
    prendreGM(GM, "SetupMove", EMP.DarkRPSetupMove, SetupMoveRapide,
        bBase and fDriveStart and fBaseSetupMove and isfunction(PLY.isArrested))

    fBaseMove = prendreGM(GM, "Move", EMP.BaseMove, MoveRapide, bBase and fDriveMove)
    fBaseFinishMove = prendreGM(GM, "FinishMove", EMP.BaseFinishMove, FinishMoveRapide, bBase and fDriveFinish)

    local bWep = WEP.IsValid == nil and WEP.GetClass == nil and WEP.startDarkRPCommand == nil
        and ENT.startDarkRPCommand == nil
    prendreGM(GM, "StartCommand", EMP.DarkRPStartCommand, StartCommandRapide, bWep)

    prendreHook("SetupMove", "DarkRP_DoorRamJump", EMP.DoorRamJump, DoorRamJumpRapide, bWep)

    local bGlide = empreinte(PLY.GlideGetVehicle) == EMP.GlideGetVehicle and (VEH == nil or VEH.IsValid == nil)
    fGlideOrig = prendreHook("SetupMove", "Glide.CacheCameraLocation", EMP.GlideCamera, GlideCameraRapide, bGlide)
end

local function resume()
    if not cvOn:GetBool() then return "COUPE (sunset_mouvement_rapide 1 pour activer)" end
    local t = {}
    for k, v in SortedPairs(S.actif) do t[#t + 1] = k .. (v and " oui" or " NON (code different, laisse tel quel)") end
    return table.concat(t, ", ")
end

hook.Add("PostGamemodeLoaded", "SunsetMouvement", installer)
hook.Add("InitPostEntity", "SunsetMouvement", function()
    installer()
    timer.Simple(10, installer) -- hooks ajoutes un peu plus tard
    print("[Sunset] Mouvement sans detours : " .. resume())
end)
if GAMEMODE then -- charge en cours de partie (lua_openscript, lua refresh)
    installer()
    print("[Sunset] Mouvement sans detours : " .. resume())
end

cvars.AddChangeCallback("sunset_mouvement_rapide", function() installer() end, "SunsetMouvement")

