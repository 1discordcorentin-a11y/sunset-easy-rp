-- oink.industries
-- lua source: addons/sunseteasy_megaphone/lua/sunseteasy_megaphone/cl_megaphone.lua
--[[
    SunsetEasyRP - Megaphone
    Client

      - volume de la voix des porteurs de megaphone (2D lointain, mur) : regle
        joueur par joueur avec SetVoiceVolumeScale, puis rendu tel quel ;
      - sons : petit larsen au debut de chaque phrase, claquement a la fin, souffle
        du haut-parleur pendant qu'il parle (etouffes derriere un mur) ;
      - anneau au sol autour du porteur : jusqu'ou on l'entend ;
      - commande de reglage du modele de vue : sunset_megaphone_vm.

    Le moteur ne permet pas de filtrer la voix elle-meme en Lua (pas d'egaliseur
    sur le flux vocal) : l'effet "megaphone" vient des sons ajoutes, l'effet
    "etouffe" de la baisse de volume + des sons passes en DSP passe-bas.
]]--

local C = SunsetMegaphone.Config

function SunsetMegaphone:HoldsEnabled(pPlayer)
    if not IsValid(pPlayer) then return false end
    local wep = pPlayer:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == C.WeaponClass and wep.GetEnabled ~= nil and wep:GetEnabled()
end

-- ---------------------------------------------------------------------------
-- Volume des parleurs
-- ---------------------------------------------------------------------------

local tTargets = {}  -- [parleur] = { vol = 0..1, muffled = bool, b3D = bool }
local tOrig = {}     -- [parleur] = volume choisi par le joueur avant le megaphone
local tCur = {}      -- [parleur] = volume applique en ce moment
local tHiss = {}     -- [parleur] = CSoundPatch du souffle
local tHissMuffled = {} -- [parleur] = le souffle a ete lance etouffe (DSP)

local function StopHiss(pTalker)
    local snd = tHiss[pTalker]
    if snd then
        snd:Stop()
        tHiss[pTalker] = nil
    end
    tHissMuffled[pTalker] = nil
end

local StartHiss

local function Restore(pTalker)
    if tOrig[pTalker] ~= nil and IsValid(pTalker) then
        pTalker:SetVoiceVolumeScale(tOrig[pTalker])
    end
    tOrig[pTalker], tCur[pTalker] = nil, nil
    StopHiss(pTalker)
end

net.Receive("SunsetMegaphone.Vol", function()
    local tNew = {}
    for _ = 1, net.ReadUInt(7) do
        local iIndex = net.ReadUInt(8)
        local fVol = net.ReadUInt(5) / 20
        local bMuffled = net.ReadBool()
        local b3D = net.ReadBool()
        local pTalker = Entity(iIndex)
        if IsValid(pTalker) and pTalker:IsPlayer() and not pTalker:IsBot() then
            tNew[pTalker] = { vol = fVol, muffled = bMuffled, b3D = b3D }
        end
    end

    for pTalker in pairs(tTargets) do
        if not tNew[pTalker] then Restore(pTalker) end
    end
    tTargets = tNew

    -- le souffle suit le volume pendant que le porteur parle (relance si un mur
    -- apparait ou disparait : le DSP se choisit au lancement)
    for pTalker, snd in pairs(tHiss) do
        local t = tTargets[pTalker]
        if t then
            if t.muffled ~= tHissMuffled[pTalker] then
                StartHiss(pTalker, t)
            else
                snd:ChangeVolume(C.HissVolume * t.vol, 0.2)
            end
        end
    end
end)

-- Approche en douceur du volume voulu (pas de saut quand on passe un mur)
hook.Add("Think", "SunsetMegaphone:Volume", function()
    if not next(tTargets) then return end
    local fStep = FrameTime() * 2.5
    for pTalker, t in pairs(tTargets) do
        if not IsValid(pTalker) then
            tTargets[pTalker] = nil
            tOrig[pTalker], tCur[pTalker] = nil, nil
            StopHiss(pTalker)
        else
            if tOrig[pTalker] == nil then
                tOrig[pTalker] = pTalker:GetVoiceVolumeScale() or 1
                tCur[pTalker] = tOrig[pTalker]
            end
            local fWant = tOrig[pTalker] * t.vol
            local fCur = tCur[pTalker]
            if fCur ~= fWant then
                fCur = math.Approach(fCur, fWant, fStep)
                tCur[pTalker] = fCur
                pTalker:SetVoiceVolumeScale(fCur)
            end
        end
    end
end)

-- Le volume regle reste en memoire de GMod jusqu'a sa fermeture : on le rend
hook.Add("ShutDown", "SunsetMegaphone:Restore", function()
    for pTalker in pairs(tTargets) do Restore(pTalker) end
end)

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------

-- 3D (porteur proche et transmis) : son pose sur le porteur ; sinon son "2D".
local function PlayMega(pTalker, sSound, fVolume, t)
    local pMe = LocalPlayer()
    local iDSP = (t and t.muffled) and C.MuffleDSP or 0
    local fVol = fVolume * (t and t.vol or 1)
    if pTalker == pMe or (t and t.b3D and not pTalker:IsDormant()) then
        pTalker:EmitSound(sSound, 80, 100, fVol, CHAN_AUTO, 0, iDSP)
    else
        pMe:EmitSound(sSound, 0, 100, fVol, CHAN_AUTO, 0, iDSP)
    end
end

StartHiss = function(pTalker, t)
    StopHiss(pTalker)
    if (C.HissVolume or 0) <= 0 then return end
    local bOnTalker = t.b3D and not pTalker:IsDormant()
    local snd = CreateSound(bOnTalker and pTalker or LocalPlayer(), C.Sounds.Hiss)
    if not snd then return end
    snd:SetSoundLevel(bOnTalker and 80 or 0)
    if t.muffled and C.MuffleDSP ~= 0 then snd:SetDSP(C.MuffleDSP) end
    snd:PlayEx(C.HissVolume * t.vol, 100)
    tHiss[pTalker] = snd
    tHissMuffled[pTalker] = t.muffled
end

hook.Add("PlayerStartVoice", "SunsetMegaphone:Start", function(pTalker)
    if not IsValid(pTalker) then return end
    if pTalker == LocalPlayer() then
        if SunsetMegaphone:HoldsEnabled(pTalker) then PlayMega(pTalker, C.Sounds.Key, C.KeyVolume * 0.6) end
        return
    end
    local t = tTargets[pTalker]
    if not t then return end
    PlayMega(pTalker, C.Sounds.Key, C.KeyVolume, t)
    StartHiss(pTalker, t)
end)

hook.Add("PlayerEndVoice", "SunsetMegaphone:End", function(pTalker)
    if not IsValid(pTalker) then return end
    if pTalker == LocalPlayer() then
        if SunsetMegaphone:HoldsEnabled(pTalker) then PlayMega(pTalker, C.Sounds.Unkey, C.KeyVolume * 0.6) end
        return
    end
    StopHiss(pTalker)
    local t = tTargets[pTalker]
    if t then PlayMega(pTalker, C.Sounds.Unkey, C.KeyVolume, t) end
end)

-- La liste DarkRP "qui vous entend" ne connait que la portee normale : masquee
-- tant que le megaphone est allume (l'anneau au sol la remplace)
hook.Add("HUDShouldDraw", "SunsetMegaphone:Receivers", function(sName)
    if sName == "DarkRP_ChatReceivers" and SunsetMegaphone:HoldsEnabled(LocalPlayer()) then return false end
end)

-- ---------------------------------------------------------------------------
-- Anneau au sol
-- ---------------------------------------------------------------------------

local mRing = Material("trails/laser")   -- halo lumineux autour de la ligne
-- coeur plein de la ligne (le laser seul est trop fin et trop sombre de loin)
local mRingCore = CreateMaterial("SunsetMegaphoneRingCore", "UnlitGeneric", {
    ["$basetexture"] = "color/white",
    ["$vertexcolor"] = 1,
    ["$vertexalpha"] = 1,
    ["$translucent"] = 1,
    ["$nocull"] = 1,
})
local tRing = {}             -- points (Vector) de l'anneau, colles au sol
local vRingBuilt, fRingNext = nil, 0
local tGround = { mask = MASK_SOLID_BRUSHONLY, collisiongroup = COLLISION_GROUP_WORLD }
local colRing = Color(255, 255, 255, 255)

local function BuildRing(vCenter, fRadius, tOut, bFlat)
    local n = C.RingSegments
    -- la ligne fait face a la camera : on la souleve de sa demi-largeur pour
    -- qu'elle ne s'enfonce pas a moitie dans le sol
    local fLift = C.RingWidth * 0.5 + 2
    for i = 1, n do
        local a = (i - 1) / n * math.pi * 2
        local x, y = vCenter.x + math.cos(a) * fRadius, vCenter.y + math.sin(a) * fRadius
        local z = vCenter.z
        if not bFlat then
            tGround.start = Vector(x, y, vCenter.z + 48)
            tGround.endpos = Vector(x, y, vCenter.z - 600)
            local tr = util.TraceLine(tGround)
            if tr.Hit and not tr.StartSolid then z = tr.HitPos.z end
        end
        local v = tOut[i]
        if v then
            v:SetUnpacked(x, y, z + fLift)
        else
            tOut[i] = Vector(x, y, z + fLift)
        end
    end
end

local function DrawStrip(tPts, fWidth, r, g, b, a)
    local n = #tPts
    if n < 3 then return end
    colRing.r, colRing.g, colRing.b, colRing.a = r, g, b, a
    render.StartBeam(n + 1)
    for i = 1, n + 1 do
        render.AddBeam(tPts[(i - 1) % n + 1], fWidth, (i - 1) / n * 40, colRing)
    end
    render.EndBeam()
end

local function DrawRing(tPts, fAlpha)
    local col = C.RingColor
    local w = C.RingWidth
    -- ligne pleine + halo, caches par les murs comme le reste du decor
    render.SetMaterial(mRingCore)
    DrawStrip(tPts, w, col.r, col.g, col.b, 235 * fAlpha)
    render.SetMaterial(mRing)
    DrawStrip(tPts, w * 2.5, col.r * fAlpha, col.g * fAlpha, col.b * fAlpha, 255 * fAlpha)
end

local tOtherRing = {}

hook.Add("PostDrawTranslucentRenderables", "SunsetMegaphone:Ring", function(bDepth, bSkybox, bSkybox3D)
    if bDepth or bSkybox or bSkybox3D or not C.ShowRing then return end
    local pMe = LocalPlayer()
    if not IsValid(pMe) then return end

    if SunsetMegaphone:HoldsEnabled(pMe) and pMe:Alive() then
        local vPos = pMe:GetPos()
        local fNow = RealTime()
        if not vRingBuilt or fNow >= fRingNext or vRingBuilt:DistToSqr(vPos) > 24 * 24 then
            BuildRing(vPos, C.Range, tRing)
            vRingBuilt = vPos
            fRingNext = fNow + 0.5
        end
        local fAlpha = pMe:IsSpeaking() and (0.85 + 0.15 * math.sin(fNow * 9)) or 0.8
        DrawRing(tRing, fAlpha)
    else
        vRingBuilt = nil
    end

    if not C.RingOthers then return end
    for _, p in ipairs(player.GetAll()) do
        if p ~= pMe and not p:IsDormant() and p:IsSpeaking() and SunsetMegaphone:HoldsEnabled(p) then
            BuildRing(p:GetPos(), C.Range, tOtherRing, true)
            DrawRing(tOtherRing, 0.5)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Reglage du modele de vue en jeu
--   sunset_megaphone_vm idle x y z p y r   /   sunset_megaphone_vm talk x y z p y r
-- Recopier ensuite la ligne affichee dans sh_config.lua.
-- ---------------------------------------------------------------------------

concommand.Add("sunset_megaphone_vm", function(_, _, tArgs)
    local sWhich = tArgs[1] == "talk" and "Talk" or "Idle"
    local n = function(i) return tonumber(tArgs[i]) or 0 end
    if #tArgs >= 4 then C["VM" .. sWhich .. "Pos"] = Vector(n(2), n(3), n(4)) end
    if #tArgs >= 7 then C["VM" .. sWhich .. "Ang"] = Angle(n(5), n(6), n(7)) end
    for _, s in ipairs({ "Idle", "Talk" }) do
        local v, a = C["VM" .. s .. "Pos"], C["VM" .. s .. "Ang"]
        print(string.format("C.VM%sPos = Vector(%.3f, %.3f, %.3f)  C.VM%sAng = Angle(%.2f, %.2f, %.2f)",
            s, v.x, v.y, v.z, s, a.p, a.y, a.r))
    end
end)

