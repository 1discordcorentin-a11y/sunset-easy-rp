-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_toile.lua
--[[
    SunsetEasyRP - Saisons
    Client : screamer des toiles d'araignee (periode Halloween)

    Appuyer sur E en visant une toile d'araignee (a portee de main) fait sauter une araignee sur
    l'ecran pendant une demi-seconde, avec un cri. Tout est local : les autres joueurs ne voient
    rien, aucun reseau. Anti-spam : une fois toutes les 3 secondes.
]]--

local MAT = Material("sunseteasy_automn/halloween/araignee_screamer")
local MODELE = "models/sunseteasy_automn/toile_araignee.mdl"
local DUREE = 0.55        -- secondes
local PORTEE = 110        -- distance de la main
local DEMI = 23           -- demi-cote de la toile a l'echelle 1 (carre de 46 u centre sur l'origine)
local fDebut, fProchain, fGraine = 0, 0, 0

local function Toiles()
    local t = {}
    for _, ent in pairs(SunsetSaisons:ModelesClients() or {}) do
        if IsValid(ent) and ent.AutomnProp == "toile_araignee" then t[#t + 1] = ent end
    end
    -- toile posee "solide" avec l'outil : entite serveur
    for _, ent in ipairs(ents.FindByClass("sunseteasy_saisons_prop")) do
        if ent:GetModel() == MODELE then t[#t + 1] = ent end
    end
    return t
end

-- toile visee : le regard coupe le plan de la toile a l'interieur du carre
local function ToileVisee(pLocal)
    local vEye, vDir = pLocal:EyePos(), pLocal:GetAimVector()
    local best, fBest
    for _, ent in ipairs(Toiles()) do
        local vC = ent:GetPos()
        if vC:DistToSqr(vEye) < (PORTEE + 40) ^ 2 then
            local vN = ent:GetForward()
            local fDen = vDir:Dot(vN)
            if math.abs(fDen) > 0.08 then
                local fT = (vC - vEye):Dot(vN) / fDen
                if fT > 0 and fT < PORTEE and (not fBest or fT < fBest) then
                    local vLoc = vEye + vDir * fT - vC
                    local fDemi = DEMI * ent:GetModelScale()
                    if math.abs(vLoc:Dot(ent:GetRight())) < fDemi and math.abs(vLoc:Dot(ent:GetUp())) < fDemi then
                        best, fBest = ent, fT
                    end
                end
            end
        end
    end
    if not best then return end
    -- pas de mur entre le joueur et la toile
    local tr = util.TraceLine({ start = vEye, endpos = vEye + vDir * fBest, filter = { pLocal, best }, mask = MASK_SOLID })
    if tr.Hit and tr.Fraction < 0.97 then return end
    return best
end

function SunsetSaisons:Screamer()
    local pLocal = LocalPlayer()
    fDebut = RealTime()
    fGraine = math.random() * 100
    pLocal:EmitSound("sunseteasy_automn/screamer.wav", 0, 100, 1, CHAN_STATIC)
    pLocal:EmitSound("npc/headcrab_poison/ph_scream" .. math.random(1, 3) .. ".wav", 0, math.random(108, 122), 0.9, CHAN_AUTO)
    util.ScreenShake(pLocal:GetPos(), 6, 30, 0.45, 64)
end

hook.Add("KeyPress", "SunsetSaisons:Toile", function(pPlayer, iKey)
    if iKey ~= IN_USE or pPlayer ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if not SunsetSaisons.bActif or SunsetSaisons:Periode() ~= "halloween" then return end
    if not pPlayer:Alive() or pPlayer:InVehicle() or RealTime() < fProchain then return end
    if not ToileVisee(pPlayer) then return end
    fProchain = RealTime() + 3
    SunsetSaisons:Screamer()
end)

-- l'araignee saute sur l'ecran, s'y accroche en gigotant, puis s'efface
hook.Add("DrawOverlay", "SunsetSaisons:Screamer", function()
    if fDebut == 0 then return end
    local k = (RealTime() - fDebut) / DUREE
    if k >= 1 or k < 0 then return end
    local W, H = ScrW(), ScrH()
    local fTaille, fAlpha = 1.3, 255
    if k < 0.14 then
        local e = k / 0.14
        fTaille = Lerp(1 - (1 - e) ^ 3, 0.12, 1.3)
    elseif k < 0.78 then
        fTaille = 1.3 + (k - 0.14) * 0.25
    else
        local e = (k - 0.78) / 0.22
        fTaille = 1.46 + e * 0.5
        fAlpha = 255 * (1 - e)
    end
    surface.SetDrawColor(0, 0, 0, 150 * (1 - k))
    surface.DrawRect(0, 0, W, H)
    local fS = math.min(W, H) * fTaille
    local t = RealTime() * 60 + fGraine
    local fAmp = 1 - k * 0.5
    surface.SetMaterial(MAT)
    surface.SetDrawColor(255, 255, 255, fAlpha)
    surface.DrawTexturedRectRotated(W / 2 + math.sin(t * 1.3) * 10 * fAmp, H * 0.47 + math.cos(t * 1.7) * 8 * fAmp, fS, fS,
        math.sin(t * 0.9) * 4)
end)

