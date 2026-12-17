-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/weapons/gmod_tool/stools/sunseteasy_conteneur.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Outil : "Conteneur : points d'apparition" (staff : Config.EditRanks / superadmin)

      - clic gauche : pose un point ou un conteneur pourra arriver, portes
        tournees vers soi (apercu fantome du conteneur, rouge s'il n'y a pas la
        place : murs, pente, place du braqueur devant le cadenas) ;
      - clic droit : retire le point le plus proche de la visee ;
      - recharger : tourne l'apercu de 90 degres.
    Nom du lieu facultatif (affiche dans l'annonce : "Port", "Zone industrielle").
    Tous les points de la carte sont dessines tant qu'on tient l'outil.
]]--

TOOL.Category = "SunsetEasy"
TOOL.Name = "#tool.sunseteasy_conteneur.name"
TOOL.ClientConVar = { nom = "", rotation = "0" }
TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if CLIENT then
    language.Add("tool.sunseteasy_conteneur.name", "Conteneur : points d'apparition")
    language.Add("tool.sunseteasy_conteneur.desc", "Endroits où le conteneur à braquer peut arriver (enregistrés pour la carte)")
    language.Add("tool.sunseteasy_conteneur.left", "Poser un point (portes tournées vers vous)")
    language.Add("tool.sunseteasy_conteneur.right", "Retirer le point le plus proche")
    language.Add("tool.sunseteasy_conteneur.reload", "Tourner de 90°")
end

local S = SunsetConteneur

local function Lacet(p, vHit, iRot)
    local v = p:GetPos() - vHit
    return math.NormalizeAngle(math.deg(math.atan2(v.y, v.x)) + (iRot or 0))
end

-- Le conteneur tient-il ici ? (murs, sol sous les 4 coins, place du braqueur)
local tTr = { mask = MASK_SOLID_BRUSHONLY }
function S.PlaceValide(vPos, fLacet)
    local ang = Angle(0, fLacet, 0)
    tTr.mins, tTr.maxs = Vector(-13, -13, 0), Vector(13, 13, 78)
    for _, x in ipairs({ -32, 0, 32 }) do
        for _, y in ipairs({ -28, 0, 28 }) do
            local v = Vector(x, y, 12)
            v:Rotate(ang)
            v = vPos + v
            tTr.start, tTr.endpos = v, v
            if util.TraceHull(tTr).StartSolid then return false, "Pas assez de place pour le conteneur ici." end
        end
    end
    for _, x in ipairs({ -44, 44 }) do
        for _, y in ipairs({ -40, 40 }) do
            local v = Vector(x, y, 10)
            v:Rotate(ang)
            v = vPos + v
            local tr = util.TraceLine({ start = v, endpos = v - Vector(0, 0, 26), mask = MASK_SOLID_BRUSHONLY })
            if not tr.Hit then return false, "Sol trop en pente ou vide sous un coin." end
        end
    end
    local v = Vector(S.P.Decoupeur.x, S.P.Decoupeur.y, 6)
    v:Rotate(ang)
    v = vPos + v
    tTr.mins, tTr.maxs = Vector(-16, -16, 0), Vector(16, 16, 70)
    tTr.start, tTr.endpos = v, v
    if util.TraceHull(tTr).StartSolid then return false, "Il faut de la place devant les portes (braqueur)." end
    return true
end

local function Notifier(p, s, i)
    if S.Notifier then S:Notifier(p, s, i) elseif IsValid(p) then p:ChatPrint(s) end
end

function TOOL:LeftClick(tr)
    if not tr.Hit or tr.HitSky then return false end
    if CLIENT then return true end
    local p = self:GetOwner()
    if not S:PeutEditer(p) then
        Notifier(p, "Outil réservé au staff.", 1)
        return false
    end
    if tr.HitNormal.z < 0.7 then
        Notifier(p, "Visez le sol.", 1)
        return false
    end
    local fLacet = Lacet(p, tr.HitPos, tonumber(self:GetClientInfo("rotation")) or 0)
    local bOk, sRaison = S.PlaceValide(tr.HitPos, fLacet)
    if not bOk then
        Notifier(p, sRaison, 1)
        return false
    end
    local n, sErr = S:AjouterPoint(tr.HitPos, fLacet, self:GetClientInfo("nom"))
    if not n then
        Notifier(p, sErr or "Impossible.", 1)
        return false
    end
    Notifier(p, "Point d'apparition n°" .. n .. " posé.", 0)
    return true
end

function TOOL:RightClick(tr)
    if not tr.Hit then return false end
    if CLIENT then return true end
    local p = self:GetOwner()
    if not S:PeutEditer(p) then return false end
    local n = S:RetirerPointProche(tr.HitPos, 160)
    Notifier(p, n and ("Point n°" .. n .. " retiré.") or "Aucun point ici (visez le centre d'un point).", n and 0 or 1)
    return n ~= nil
end

function TOOL:Reload()
    if CLIENT and IsFirstTimePredicted() then
        local r = (tonumber(self:GetClientInfo("rotation")) or 0) + 90
        RunConsoleCommand("sunseteasy_conteneur_rotation", tostring(r % 360))
    end
    return false
end

function TOOL:Holster()
    self:ReleaseGhostEntity()
end

-- Apercu fantome du conteneur (rouge s'il ne tient pas)
function TOOL:Think()
    if SERVER then return end
    local p = self:GetOwner()
    if not IsValid(self.GhostEntity) then
        self:MakeGhostEntity(S.Config.Modele, vector_origin, angle_zero)
    end
    local g = self.GhostEntity
    if not IsValid(g) then return end
    local tr = p:GetEyeTrace()
    if not tr.Hit or tr.HitSky then
        g:SetNoDraw(true)
        return
    end
    local fLacet = Lacet(p, tr.HitPos, tonumber(self:GetClientInfo("rotation")) or 0)
    local bOk = tr.HitNormal.z >= 0.7 and S.PlaceValide(tr.HitPos, fLacet)
    g:SetPos(tr.HitPos)
    g:SetAngles(Angle(0, fLacet, 0))
    g:SetColor(bOk and Color(255, 255, 255, 150) or Color(255, 60, 60, 150))
    g:SetNoDraw(false)
end

function TOOL.BuildCPanel(pPanel)
    pPanel:AddControl("Header", { Description = "Endroits où le conteneur à braquer peut arriver (un toutes les 25 min, "
        .. "de 17h00 à minuit). Le conteneur apparaît portes tournées vers l'endroit où vous vous teniez. "
        .. "Tous les points sont dessinés tant que vous tenez l'outil." })
    pPanel:AddControl("TextBox", { Label = "Nom du lieu (facultatif)", Command = "sunseteasy_conteneur_nom", MaxLenth = "40" })
    local function Bouton(sTexte, sCmd)
        local b = vgui.Create("DButton", pPanel)
        b:SetText(sTexte)
        b:SetTall(26)
        b.DoClick = function() RunConsoleCommand(unpack(string.Explode(" ", sCmd))) end
        pPanel:AddItem(b)
    end
    Bouton("Envoyer un conteneur maintenant", "conteneur_forcer")
    Bouton("Retirer le conteneur en ville", "conteneur_retirer")
    Bouton("Statut (horaires, prochain conteneur) → console", "conteneur_statut")
    Bouton("Liste des points → console", "conteneur_points")
    Bouton("Aperçu du pop-up de gain (légendaire)", "conteneur_test_gain 4")
end

