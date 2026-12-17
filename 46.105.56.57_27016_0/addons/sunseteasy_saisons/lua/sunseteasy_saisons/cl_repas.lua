-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_repas.lua
--[[
    SunsetEasyRP - Saisons
    Client : plat du marche de Noel tenu en main (vue a la premiere personne)

    Le plat achete a un vendeur (sv_repas.lua) est dessine en 3D en bas a droite de la vue, comme
    tenu dans la main droite : il se balance a la marche et se baisse quand une arme est sortie.
    Clic gauche (mains vides, cles, poche ou poings) : une bouchee. Le plat monte vers la bouche,
    tremble, perd des miettes, et "Miam !" a la derniere bouchee. Les joueurs autour voient le geste
    de la main de celui qui mange.
]]--

local MA = SunsetSaisons.Config.Noel.Marche
local R_PLAT, R_BOUCHEE = 1, 2

surface.CreateFont("SunsetSaisons.RepasNom", { font = "Roboto", size = 20, weight = 800, extended = true })
surface.CreateFont("SunsetSaisons.RepasAide", { font = "Roboto", size = 16, weight = 600, extended = true })
surface.CreateFont("SunsetSaisons.RepasMiam", { font = "Roboto", size = 44, weight = 900, extended = true })

-- armes avec lesquelles le clic gauche sert a manger (sinon il garde son effet normal)
local MAINS = { keys = true, pocket = true, weapon_fists = true, weapon_hands = true, hands = true, weapon_empty_hands = true }

local tPlat           -- { stand, bouchees, total }
local eModele, sModele
local fBouchee = 0    -- CurTime de la derniere bouchee (animation)
local fFin = 0        -- CurTime de la fin du plat (animation "Miam !")
local tMiettes = {}
local fEnvoi = 0

local function Stand() return tPlat and MA.Stands[tPlat.stand] end

local function PeutManger()
    local p = LocalPlayer()
    if not IsValid(p) or not p:Alive() then return false end
    local w = p:GetActiveWeapon()
    return not IsValid(w) or MAINS[w:GetClass()] == true
end

local function Modele(sChemin)
    if sModele ~= sChemin or not IsValid(eModele) then
        if IsValid(eModele) then eModele:Remove() end
        eModele = ClientsideModel(sChemin, RENDERGROUP_OPAQUE)
        sModele = sChemin
        if IsValid(eModele) then
            eModele:SetNoDraw(true)
            local mn, mx = eModele:GetRenderBounds()       -- taille d'origine, avant mise a l'echelle
            eModele.Centre = (mn + mx) * 0.5
            eModele.Rayon = math.max((mx - mn):Length() * 0.5, 1)
        end
    end
    return eModele
end

net.Receive("SunsetSaisons:Repas", function()
    local iType = net.ReadUInt(2)
    if iType == R_PLAT then
        local iStand, iBouchees = net.ReadUInt(5), net.ReadUInt(4)
        if iStand == 0 or iBouchees == 0 then
            if tPlat and tPlat.bouchees > 0 and iBouchees == 0 and fBouchee > CurTime() - 1.5 then
                fFin = CurTime()            -- derniere bouchee : on garde le plat le temps du "Miam !"
                tPlat.bouchees = 0
            else
                tPlat = nil
            end
            return
        end
        if not tPlat or tPlat.stand ~= iStand or iBouchees > tPlat.bouchees then
            tPlat = { stand = iStand, bouchees = iBouchees, total = math.max(iBouchees, MA.Bouchees), t = CurTime() }
            fFin = 0
        else
            tPlat.bouchees = iBouchees
        end
    elseif iType == R_BOUCHEE then
        local p = net.ReadEntity()
        if IsValid(p) and p:IsPlayer() then
            p:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_GIVE, true)
        end
    end
end)

local function Croquer()
    if not tPlat or tPlat.bouchees <= 0 then return end
    if fEnvoi > CurTime() then return end
    fEnvoi = CurTime() + MA.DelaiBouchee
    fBouchee = CurTime()
    for i = 1, 9 do
        tMiettes[#tMiettes + 1] = { t = CurTime(), x = math.Rand(-0.35, 0.35), vx = math.Rand(-60, 60), vy = math.Rand(-140, -40),
            r = math.Rand(2, 4.5), c = math.random(170, 230) }
    end
    net.Start("SunsetSaisons:Repas")
    net.SendToServer()
end

hook.Add("PlayerBindPress", "SunsetSaisons:Repas", function(_, sBind, bPresse)
    if not bPresse or not tPlat or tPlat.bouchees <= 0 then return end
    if not string.find(sBind, "+attack", 1, true) or string.find(sBind, "+attack2", 1, true) then return end
    if vgui.CursorVisible() or not PeutManger() then return end
    Croquer()
    return true
end)

-- ---------------------------------------------------------------------------
-- Dessin : le plat en 3D dans la main droite
-- ---------------------------------------------------------------------------
local COUL_PLEIN = Color(255, 215, 110)
local COUL_VIDE = Color(255, 255, 255, 60)
local COUL_AIDE = Color(200, 235, 255)
local COUL_GRIS = Color(210, 210, 210)
local COUL_OMBRE = Color(0, 0, 0, 200)

local FOV = 62                              -- champ de vision propre au plat, comme un viewmodel
local TAILLE = 3.2                          -- rayon du plat a l'ecran, en unites
local POS_MAIN = Vector(24, -9, -5.5)       -- devant, a droite, en dessous des yeux
local POS_BOUCHE = Vector(17, -2, -2.5)     -- ou va le plat pendant une bouchee
local ANG_MAIN = Angle(-22, -20, 0)         -- le dessus du plat penche vers le joueur

local fBaisse = 1                           -- 0 = en main, 1 = baisse (arme sortie)

hook.Add("HUDPaint", "SunsetSaisons:Repas", function()
    local tS = Stand()
    if not tS or not tS.modele then fBaisse = 1 return end
    local now = CurTime()
    if fFin > 0 and now - fFin > 1.4 then tPlat = nil fFin = 0 return end
    local p = LocalPlayer()
    if not IsValid(p) then return end

    local bMange = PeutManger()
    fBaisse = math.Approach(fBaisse, bMange and 0 or 1, math.min(FrameTime(), 0.1) * 4)
    local bPremiere = not p:ShouldDrawLocalPlayer() and GetViewEntity() == p

    local fApparition = math.ease.OutCubic(math.Clamp((now - (tPlat.t or 0)) / 0.4, 0, 1))
    local fA = math.Clamp((now - fBouchee) / 0.55, 0, 1)
    local fBouge = (fA < 1) and math.sin(fA * math.pi) or 0
    local fTremble = fBouge * math.sin(now * 55)
    local fFinA = fFin > 0 and math.Clamp((now - fFin) / 0.6, 0, 1) or 0

    -- position dans la vue : balancement a la marche, respiration, sortie, bouchee
    local fVit = math.Clamp(p:GetVelocity():Length2D() / 200, 0, 1)
    local fPas = now * 9
    local vLocal = Vector(POS_MAIN)
    vLocal.y = vLocal.y + math.sin(fPas) * 0.35 * fVit
    vLocal.z = vLocal.z - math.abs(math.cos(fPas)) * 0.4 * fVit + math.sin(now * 1.6) * 0.12
    vLocal.z = vLocal.z - (1 - fApparition) * 10 - math.ease.InOutSine(fBaisse) * 10
    vLocal = LerpVector(fBouge, vLocal, POS_BOUCHE)
    local aLocal = Angle(ANG_MAIN.p - fBouge * 18 + fTremble * 3, ANG_MAIN.y + fTremble * 4, ANG_MAIN.r + fTremble * 2)

    local xEcran, yEcran = ScrW() * 0.73, ScrH() * 0.75
    local e = Modele(tS.modele)
    if bPremiere and fBaisse < 1 and IsValid(e) then
        local vEye, aEye = EyePos(), EyeAngles()
        local vPos, aAng = LocalToWorld(vLocal, aLocal, vEye, aEye)
        local fEchelle = TAILLE / e.Rayon * (1 - fFinA * 0.9)
        local vDecal = e.Centre * fEchelle      -- on tient le plat par son centre
        vDecal:Rotate(aAng)
        e:SetPos(vPos - vDecal)
        e:SetAngles(aAng)
        e:SetModelScale(fEchelle, 0)
        e:SetupBones()

        -- eclairage d'apres la lumiere ambiante, sans jamais etre tout noir la nuit
        local cL = render.GetLightColor(vEye)
        local fL = math.Clamp((cL.x + cL.y + cL.z) / 3 * 1.6, 0.35, 1)

        render.ClearDepth()                     -- le plat passe devant les murs, comme une arme
        cam.Start3D(vEye, aEye, FOV, 0, 0, ScrW(), ScrH(), 1, 500)
            render.SuppressEngineLighting(true)
            render.SetLightingOrigin(vPos)
            render.ResetModelLighting(fL * 0.55, fL * 0.53, fL * 0.52)
            render.SetModelLighting(BOX_TOP, fL, fL * 0.96, fL * 0.9)
            e:DrawModel()
            render.SuppressEngineLighting(false)
            local tEcran = vPos:ToScreen()
            xEcran, yEcran = tEcran.x, tEcran.y
        cam.End3D()
    end

    -- miettes
    for i = #tMiettes, 1, -1 do
        local m = tMiettes[i]
        local dt = now - m.t
        if dt > 0.8 then
            table.remove(tMiettes, i)
        elseif bPremiere then
            local px = xEcran + m.x * 160 + m.vx * dt
            local py = yEcran - 10 + m.vy * dt + 420 * dt * dt
            surface.SetDrawColor(m.c, m.c * 0.8, m.c * 0.45, 255 * (1 - dt / 0.8))
            surface.DrawRect(px, py, m.r, m.r)
        end
    end

    if fFin > 0 then
        local fM = math.ease.OutBack(math.Clamp((now - fFin) / 0.4, 0, 1))
        local col = Color(255, 220, 120, 255 * (1 - math.Clamp((now - fFin - 0.9) / 0.5, 0, 1)))
        local m = Matrix()
        m:Translate(Vector(xEcran, math.min(yEcran, ScrH() - 120), 0))
        m:Scale(Vector(fM, fM, 1))
        m:Rotate(Angle(0, math.sin(now * 8) * 6, 0))
        cam.PushModelMatrix(m)
            draw.SimpleTextOutlined("Miam !", "SunsetSaisons.RepasMiam", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2,
                Color(60, 20, 10, col.a))
        cam.PopModelMatrix()
        return
    end

    -- petite aide sous le plat : bouchees restantes et touche
    local xA, yA = ScrW() * 0.73, ScrH() - 44
    local n = tPlat.total or MA.Bouchees
    local fLarg = 18
    local x0 = xA - (n * fLarg + (n - 1) * 6) / 2
    for i = 1, n do
        draw.RoundedBox(5, x0 + (i - 1) * (fLarg + 6) - 1, yA - 25, fLarg + 2, 12, COUL_OMBRE)
        draw.RoundedBox(5, x0 + (i - 1) * (fLarg + 6), yA - 24, fLarg, 10, i <= tPlat.bouchees and COUL_PLEIN or COUL_VIDE)
    end
    if bMange then
        draw.SimpleTextOutlined("Clic gauche : manger", "SunsetSaisons.RepasAide", xA, yA, COUL_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COUL_OMBRE)
    else
        draw.SimpleTextOutlined("Range ton arme pour manger", "SunsetSaisons.RepasAide", xA, yA, COUL_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COUL_OMBRE)
    end
end)

