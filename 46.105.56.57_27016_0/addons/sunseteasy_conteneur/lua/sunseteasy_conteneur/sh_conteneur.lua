-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/sunseteasy_conteneur/sh_conteneur.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Partage : reperes du modele, etats, visee, pose du joueur a la disqueuse

    Tous les reperes sont dans le repere du conteneur (X = cote des portes,
    origine au sol au centre) et correspondent au modele genere par
    _sources/sunseteasy_conteneur/build_modeles.py (atlas.py) : a changer
    ensemble si le modele change.
]]--

local C = SunsetConteneur.Config

SunsetConteneur.CLASSE = "sunseteasy_conteneur"

-- Etats du conteneur
SunsetConteneur.FERME = 0        -- cadenas en place
SunsetConteneur.OUVERTURE = 1    -- cadenas coupe, les portes s'ouvrent
SunsetConteneur.OUVERT = 2       -- la mallette est a prendre
SunsetConteneur.PILLE = 3        -- mallette ouverte, le conteneur va repartir

local FERME, OUVERTURE, OUVERT, PILLE = 0, 1, 2, 3

-- Reperes (repere local du conteneur)
SunsetConteneur.P = {
    Cadenas = Vector(50.9, 17.3, 40.0),       -- origine du cadenas (haut interieur de l'anse)
    CadenasVisee = Vector(51.0, 17.3, 36.2),  -- point a viser pour decouper
    Coupe = Vector(50.9, 15.6, 37.6),         -- jambe de l'anse que la disqueuse attaque
    Decoupeur = Vector(76.0, 9.0, 0.0),       -- ou le joueur est place pour decouper
    Mallette = Vector(-34.0, 0.0, 33.6),      -- mallette posee sur la table (dessous)
    MalletteVisee = Vector(-34.0, 0.0, 36.5),
    Lampe = Vector(-12.0, 0.0, 84.6),
    Centre = Vector(0, 0, 48),
}
SunsetConteneur.MINS = Vector(-48, -44, 0)
SunsetConteneur.MAXS = Vector(48, 44, 96)

-- Chronologie de l'ouverture (secondes apres la coupe du cadenas)
SunsetConteneur.T = {
    BarresD = { 0.35, 0.85 }, PorteD = { 0.9, 2.6 },
    BarresG = { 1.2, 1.7 }, PorteG = { 1.8, 3.6 },
    Ouvert = 3.8,
}

-- Boites de collision (repere local) : le conteneur est creux, on peut y entrer
-- une fois les portes ouvertes. Ces boites servent a PhysicsInitMultiConvex.
local BOITES = {
    { Vector(-48, -44, 0), Vector(48, 44, 5.8) },           -- plancher
    { Vector(-48, -44, 91.5), Vector(48, 44, 96) },         -- toit
    { Vector(-48, 42, 5.8), Vector(48, 44, 91.5) },         -- flanc +Y
    { Vector(-48, -44, 5.8), Vector(48, -42, 91.5) },       -- flanc -Y
    { Vector(-48, -44, 5.8), Vector(-45.8, 44, 91.5) },     -- fond
    { Vector(43.5, 39.5, 5.8), Vector(48, 42, 91.5) },      -- poteaux avant
    { Vector(43.5, -42, 5.8), Vector(48, -39.5, 91.5) },
    { Vector(43.5, -39.5, 88), Vector(48, 39.5, 91.5) },    -- linteau
    { Vector(-43, -17, 32.4), Vector(-25, 17, 33.6) },      -- plateau de la table
    { Vector(-45.5, -40, 5.8), Vector(-29.5, -22, 23.8) },  -- caisse
    { Vector(-45, 23.5, 5.8), Vector(-31, 38.5, 19.8) },    -- cartons
}
local PORTES = { Vector(45.8, -39.5, 5.5), Vector(48.3, 39.5, 88) }

-- Rampe invisible devant l'ouverture (portes ouvertes seulement) : du sol jusqu'au plancher, pour
-- entrer en marchant (retour en jeu du 25/09/2026 : il fallait sauter). Elle commence sous le niveau
-- du sol (enterree sur un sol plat) pour rattraper un terrain plus bas devant le conteneur.
-- Pente : 15,8 u sur 40 u = 21,6 degres (un joueur monte jusqu'a ~45 degres).
SunsetConteneur.RAMPE = { x0 = 48.0, x1 = 88.0, zBas = -10.0, zHaut = 5.8, y = 39.5 }   -- zHaut = dessus du plancher
local RP = SunsetConteneur.RAMPE

-- Liste des sommets (8 coins par boite) pour PhysicsInitMultiConvex
function SunsetConteneur.Convexes(bPortes)
    local t = {}
    local function Ajout(a, b)
        t[#t + 1] = {
            Vector(a.x, a.y, a.z), Vector(b.x, a.y, a.z), Vector(a.x, b.y, a.z), Vector(b.x, b.y, a.z),
            Vector(a.x, a.y, b.z), Vector(b.x, a.y, b.z), Vector(a.x, b.y, b.z), Vector(b.x, b.y, b.z),
        }
    end
    for _, b in ipairs(BOITES) do Ajout(b[1], b[2]) end
    if bPortes then
        Ajout(PORTES[1], PORTES[2])
    else
        -- prisme triangulaire : arete haute au ras du plancher, arete basse devant, sous le sol
        t[#t + 1] = {
            Vector(RP.x0, -RP.y, RP.zHaut), Vector(RP.x0, RP.y, RP.zHaut),
            Vector(RP.x0, -RP.y, RP.zBas), Vector(RP.x0, RP.y, RP.zBas),
            Vector(RP.x1, -RP.y, RP.zBas), Vector(RP.x1, RP.y, RP.zBas),
        }
    end
    return t
end

-- ---------------------------------------------------------------------------
-- Registre des conteneurs (des deux cotes) : un seul a la fois en principe
-- ---------------------------------------------------------------------------
SunsetConteneur.Liste = SunsetConteneur.Liste or {}

function SunsetConteneur:Actif()
    for ent in pairs(self.Liste) do
        if IsValid(ent) and ent:GetEtat() < PILLE then return ent end
    end
end

function SunsetConteneur:EstDecoupeur(p)
    for ent in pairs(self.Liste) do
        if IsValid(ent) and ent:GetEtat() == FERME and ent:GetDecoupeur() == p then return ent end
    end
end

-- Progression de la decoupe (0..1)
function SunsetConteneur:Progression(ent)
    local f = ent:GetAcquis()
    if IsValid(ent:GetDecoupeur()) then
        f = f + (CurTime() - ent:GetDebutDecoupe()) / C.DureeDecoupe
    end
    return math.Clamp(f, 0, 1)
end

function SunsetConteneur:ProgressionMallette(ent)
    if not IsValid(ent:GetOuvreur()) then return 0 end
    return math.Clamp((CurTime() - ent:GetDebutMallette()) / C.DureeMallette, 0, 1)
end

function SunsetConteneur:Rarete(i)
    return C.Raretes[i]
end

-- ---------------------------------------------------------------------------
-- Droits
-- ---------------------------------------------------------------------------
function SunsetConteneur:PeutEditer(p)
    if not IsValid(p) then return true end   -- console serveur
    if p:IsSuperAdmin() then return true end
    return C.EditRanks[p:GetUserGroup()] == true
end

-- Categorie du metier telle que le joueur la voit : celle du menu F4, sinon celle de DarkRP
function SunsetConteneur:CategorieMetier(p)
    local iTeam = p:Team()
    local tJob = RPExtraTeams and RPExtraTeams[iTeam]
    local sNom = tJob and tJob.name or team.GetName(iTeam) or ""
    local tF4 = SF4 and SF4.Config and SF4.Config.JobsList
    return (tF4 and tF4[sNom]) or (tJob and tJob.category) or "", sNom
end

-- Le joueur est-il concerne par le conteneur (annonces, HUD, GPS, droit de braquer) ?
function SunsetConteneur:Concerne(p)
    if not IsValid(p) then return false end
    local sCat, sNom = self:CategorieMetier(p)
    if C.MetiersToujoursInclus[sNom] then return true end
    if C.MetiersExclus[sNom] then return false end
    return not C.CategoriesExclues[sCat]
end

function SunsetConteneur:MetierInterdit(p)
    return not self:Concerne(p)
end

function SunsetConteneur:EstPolicier(p)
    local tJob = RPExtraTeams and RPExtraTeams[p:Team()]
    local sNom = tJob and tJob.name or team.GetName(p:Team())
    return C.MetiersPolice[sNom] == true
end

-- ---------------------------------------------------------------------------
-- Visee : "cadenas" / "mallette" / nil (le rayon du regard passe pres du point)
-- ---------------------------------------------------------------------------
local tTrace = { mask = MASK_SOLID_BRUSHONLY }
-- SUNSET PERF 30/10/2026 : appele a chaque image par le HUD du conteneur (SunsetConteneur:HUD, 152 Ko/s a
-- la capture joueur du 30/10) : vCible - vOeil calcule dans un Vector reutilise (meme soustraction
-- composante par composante, seuls Length et Dot le lisent).
local vTo = Vector(0, 0, 0)
local function PresDuRayon(vOeil, vDir, vCible, fMax, fTol)
    vTo:Set(vCible)
    vTo:Sub(vOeil)
    local fD = vTo:Length()
    if fD > fMax then return false end
    local fProj = vTo:Dot(vDir)
    if fProj <= 0 then return false end
    local fPerp = math.sqrt(math.max(0, fD * fD - fProj * fProj))
    if fPerp > fTol then return false end
    tTrace.start, tTrace.endpos = vOeil, vCible
    return not util.TraceLine(tTrace).Hit, fD
end

function SunsetConteneur:Vise(p, ent, fMarge)
    if not IsValid(ent) then return end
    fMarge = fMarge or 0
    local iEtat = ent:GetEtat()
    local vOeil, vDir = p:EyePos(), p:GetAimVector()
    local P = self.P
    if iEtat == FERME then
        -- seulement devant les portes
        if ent:WorldToLocal(vOeil).x < 47 then return end
        if PresDuRayon(vOeil, vDir, ent:LocalToWorld(P.CadenasVisee), 95 + fMarge, 11 + fMarge) then return "cadenas" end
    elseif iEtat == OUVERT then
        if PresDuRayon(vOeil, vDir, ent:LocalToWorld(P.MalletteVisee), 110 + fMarge, 13 + fMarge) then return "mallette" end
    end
end

-- ---------------------------------------------------------------------------
-- Le joueur qui decoupe : pose "disqueuse a deux mains", immobile, sans tirer
-- ---------------------------------------------------------------------------
local tPose = {
    [ACT_MP_STAND_IDLE] = ACT_HL2MP_IDLE_SMG1,
    [ACT_MP_WALK] = ACT_HL2MP_IDLE_SMG1,
    [ACT_MP_RUN] = ACT_HL2MP_IDLE_SMG1,
    [ACT_MP_CROUCH_IDLE] = ACT_HL2MP_IDLE_CROUCH_SMG1,
    [ACT_MP_CROUCHWALK] = ACT_HL2MP_IDLE_CROUCH_SMG1,
    [ACT_MP_JUMP] = ACT_HL2MP_JUMP_SMG1,
}

hook.Add("TranslateActivity", "SunsetConteneur:Pose", function(p, iAct)
    if next(SunsetConteneur.Liste) == nil then return end
    if SunsetConteneur:EstDecoupeur(p) then return tPose[iAct] or ACT_HL2MP_IDLE_SMG1 end
end)

local BLOQUES = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_JUMP, IN_DUCK, IN_SPEED, IN_WALK)
hook.Add("StartCommand", "SunsetConteneur:Immobile", function(p, cmd)
    if next(SunsetConteneur.Liste) == nil then return end
    if not SunsetConteneur:EstDecoupeur(p) then return end
    cmd:ClearMovement()
    cmd:RemoveKey(BLOQUES)
end)

hook.Add("SetupMove", "SunsetConteneur:Immobile", function(p, mv)
    if next(SunsetConteneur.Liste) == nil then return end
    if not SunsetConteneur:EstDecoupeur(p) then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    local v = mv:GetVelocity()
    mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
end)

-- Personne ne deplace le conteneur (physgun, outils, proprietes)
local function EstConteneur(ent) return IsValid(ent) and ent:GetClass() == SunsetConteneur.CLASSE end
hook.Add("PhysgunPickup", "SunsetConteneur:Fixe", function(_, ent) if EstConteneur(ent) then return false end end)
hook.Add("GravGunPickupAllowed", "SunsetConteneur:Fixe", function(_, ent) if EstConteneur(ent) then return false end end)
hook.Add("CanProperty", "SunsetConteneur:Fixe", function(_, _, ent) if EstConteneur(ent) then return false end end)
hook.Add("CanTool", "SunsetConteneur:Fixe", function(_, tr)
    if tr and EstConteneur(tr.Entity) then return false end
end)

-- Majuscules qui gardent les accents
local tAccents = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î", ["û"] = "Û" }
function SunsetConteneur.Maj(s)
    s = string.upper(s or "")
    for a, b in pairs(tAccents) do s = string.gsub(s, a, b) end
    return s
end

function SunsetConteneur:Log(sFormat, ...)
    MsgC(Color(255, 150, 60), "[Conteneur] ", color_white, string.format(sFormat, ...) .. "\n")
end

