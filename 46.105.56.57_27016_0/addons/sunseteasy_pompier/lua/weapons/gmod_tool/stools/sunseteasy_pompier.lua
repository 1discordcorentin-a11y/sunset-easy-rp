-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/weapons/gmod_tool/stools/sunseteasy_pompier.lua
--[[
    SunsetEasyRP - Pompiers
    Outil : "Pompiers : points de la carte" (staff : Config.EditRanks / superadmin)

    Trois modes (menu de l'outil) :
      - Depart de feu : clic gauche = pose un point de depart de feu aleatoire
        (poubelle, court-circuit, broussailles) sur la surface visee ;
      - Zone de mega-feu : 3 clics = un coin, le coin oppose (au sol ou sur le
        toit), puis la hauteur : on monte ou on baisse la visee, la boite suit la
        verticale de la zone (pas le point touche derriere) ; ca marche vers le
        haut comme vers le bas. La zone (ou le batiment) s'embrasera d'un coup ;
      - Point de ronde : clic gauche = pose l'objet a controler pendant les rondes
        de prevention (extincteur, bloc de secours, alarme : sur un mur, a la
        hauteur visee ; borne d'incendie : au sol, tournee vers soi). Apercu
        fantome de l'objet avant de cliquer.
    Clic droit : retire le point vise (ou la zone dans laquelle on vise).
    Recharger : annule la zone en cours de trace, sinon la derniere pose.
    L'etat de la zone en cours vit sur le serveur (apercu envoye au client) : un
    clic rejoue par la prediction du client ne peut plus le decaler.
    Tout est enregistre pour la carte et visible en 3D tant qu'on a l'outil en main.
]]--

TOOL.Category = "SunsetEasy"
TOOL.Name = "#tool.sunseteasy_pompier.name"
TOOL.ClientConVar = {
    mode = "depart",
    depart = "poubelle",
    ronde = "extincteur",
    nom = "",
}
TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if CLIENT then
    language.Add("tool.sunseteasy_pompier.name", "Pompiers : points de la carte")
    language.Add("tool.sunseteasy_pompier.desc", "Départs de feu aléatoires, zones de méga-feu et points de ronde (enregistrés pour la carte)")
    language.Add("tool.sunseteasy_pompier.left", "Poser (zone : coin, coin opposé, puis la hauteur)")
    language.Add("tool.sunseteasy_pompier.right", "Retirer le point visé (ou la zone où l'on vise)")
    language.Add("tool.sunseteasy_pompier.reload", "Annuler la zone en cours / la dernière pose")
end

local function Notifier(pPlayer, sText, iType)
    if not IsValid(pPlayer) then return end
    if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, iType or 0, 4, sText) else pPlayer:ChatPrint(sText) end
end

-- Position / angle de l'objet d'un point de ronde vise ; bOk = bonne surface (mur ou sol)
local function PoseRonde(sType, tr, pPlayer)
    local tType = SunsetPompier:RondeType(sType)
    local n = tr.HitNormal
    if tType.mur then
        return tr.HitPos, Angle(0, n:Angle().y, 0), math.abs(n.z) < 0.5, tType
    end
    local v = pPlayer:GetPos() - tr.HitPos
    return tr.HitPos, Angle(0, math.deg(math.atan2(v.y, v.x)), 0), n.z > 0.7, tType
end

local function AnnulerZone(pPlayer)
    if not pPlayer.tSunsetZone then return false end
    pPlayer.tSunsetZone = nil
    SunsetPompier:SendZoneEdit(pPlayer, 0)
    return true
end

function TOOL:LeftClick(tr)
    if not tr.Hit or tr.HitSky then return false end
    if CLIENT then return true end   -- tout se decide ici, cote serveur

    local pPlayer = self:GetOwner()
    if not SunsetPompier:CanEdit(pPlayer) then
        Notifier(pPlayer, "Outil réservé au staff.", 1)
        return false
    end
    local sMode = self:GetClientInfo("mode")
    if sMode ~= "zone" then AnnulerZone(pPlayer) end

    if sMode == "zone" then
        local z = pPlayer.tSunsetZone
        if not z then
            pPlayer.tSunsetZone = { a = Vector(tr.HitPos) }
            SunsetPompier:SendZoneEdit(pPlayer, 1, tr.HitPos)
            Notifier(pPlayer, "Coin 1 posé. Cliquez sur le coin opposé.", 0)
            return true
        elseif not z.b then
            z.b = Vector(tr.HitPos)
            SunsetPompier:SendZoneEdit(pPlayer, 2, z.a, z.b)
            Notifier(pPlayer, "Coin 2 posé. Montez ou baissez la visée pour régler la hauteur, puis cliquez.", 0)
            return true
        end
        local fZ = SunsetPompier.ZoneAimZ(pPlayer:EyePos(), pPlayer:GetAimVector(), z.a, z.b)
        if not fZ then
            Notifier(pPlayer, "Visez vers la zone (pas à la verticale) pour régler sa hauteur.", 1)
            return false
        end
        local sNom, sErr = SunsetPompier:AddZone(pPlayer, z.a, z.b, fZ, self:GetClientInfo("nom"))
        if not sNom then
            Notifier(pPlayer, sErr, 1)
            return false
        end
        AnnulerZone(pPlayer)
        Notifier(pPlayer, "Zone de méga-feu « " .. sNom .. " » enregistrée.", 0)
        return true
    elseif sMode == "ronde" then
        local sType = self:GetClientInfo("ronde")
        local vPos, aAng, bOk, tType = PoseRonde(sType, tr, pPlayer)
        if not bOk then
            Notifier(pPlayer, tType.mur and (tType.nom .. " : visez un mur, à la hauteur voulue.")
                or (tType.nom .. " : visez le sol."), 1)
            return false
        end
        local n = SunsetPompier:AddRonde(pPlayer, vPos, tr.HitNormal, sType, aAng.y)
        Notifier(pPlayer, tType.nom .. " : point de ronde n°" .. n .. " posé.", 0)
    else
        local sType = self:GetClientInfo("depart")
        local n = SunsetPompier:AddDepart(pPlayer, tr.HitPos, tr.HitNormal, sType)
        Notifier(pPlayer, SunsetPompier:DepartType(sType).nom .. " : point de départ n°" .. n .. " posé.", 0)
    end
    return true
end

function TOOL:RightClick(tr)
    if not tr.Hit then return false end
    if CLIENT then return true end
    local pPlayer = self:GetOwner()
    if not SunsetPompier:CanEdit(pPlayer) then return false end
    local sCat, t = SunsetPompier:RemoveNear(tr.HitPos)
    if not sCat then
        Notifier(pPlayer, "Rien à retirer ici (visez un point, ou l'intérieur d'une zone).", 1)
        return false
    end
    local tNoms = { departs = "Point de départ de feu", rondes = "Point de ronde", zones = "Zone « " .. tostring(t.nom) .. " »" }
    Notifier(pPlayer, tNoms[sCat] .. " retiré(e).", 0)
    return true
end

function TOOL:Reload()
    if CLIENT then return true end
    local pPlayer = self:GetOwner()
    if not SunsetPompier:CanEdit(pPlayer) then return false end
    if AnnulerZone(pPlayer) then
        Notifier(pPlayer, "Zone en cours annulée.", 0)
        return true
    end
    local sCat = SunsetPompier:UndoLast(pPlayer)
    Notifier(pPlayer, sCat and "Dernière pose annulée." or "Rien à annuler.", sCat and 0 or 1)
    return sCat ~= nil
end

function TOOL:Holster()
    if SERVER and IsValid(self:GetOwner()) then AnnulerZone(self:GetOwner()) end
    self:ReleaseGhostEntity()
end

-- Apercu fantome de l'objet en mode "point de ronde" (rouge si la surface ne convient pas)
function TOOL:Think()
    if self:GetClientInfo("mode") ~= "ronde" then
        self:ReleaseGhostEntity()
        return
    end
    local pPlayer = self:GetOwner()
    local sType = self:GetClientInfo("ronde")
    local tType = SunsetPompier:RondeType(sType)
    if not IsValid(self.GhostEntity) or self.GhostEntity:GetModel() ~= tType.modele then
        self:MakeGhostEntity(tType.modele, vector_origin, angle_zero)
    end
    local ent = self.GhostEntity
    if not IsValid(ent) then return end
    local tr = pPlayer:GetEyeTrace()
    if not tr.Hit or tr.HitSky then
        ent:SetNoDraw(true)
        return
    end
    local vPos, aAng, bOk = PoseRonde(sType, tr, pPlayer)
    ent:SetPos(vPos)
    ent:SetAngles(aAng)
    ent:SetColor(bOk and Color(255, 255, 255, 170) or Color(255, 60, 60, 170))
    ent:SetNoDraw(false)
end

-- ---------------------------------------------------------------------------
-- Menu de l'outil
-- ---------------------------------------------------------------------------
function TOOL.BuildCPanel(pPanel)
    pPanel:AddControl("Header", { Description = "Points de la carte pour le métier de pompier, enregistrés pour tout le serveur. "
        .. "Tous les points sont visibles en 3D tant que vous tenez l'outil." })

    local function Combo(sTitre, sConVar, tChoix)
        pPanel:AddControl("Label", { Text = sTitre })
        local p = vgui.Create("DComboBox", pPanel)
        p:SetTall(22)
        local sActuel = GetConVarString(sConVar)
        for _, c in ipairs(tChoix) do p:AddChoice(c[2], c[1], c[1] == sActuel) end
        p.OnSelect = function(_, _, _, sVal) RunConsoleCommand(sConVar, sVal) end
        pPanel:AddItem(p)
    end

    Combo("Que poser ?", "sunseteasy_pompier_mode", {
        { "depart", "Départ de feu aléatoire" },
        { "zone", "Zone de méga-feu (zone ou bâtiment)" },
        { "ronde", "Point de ronde de prévention" },
    })

    local tDeparts = {}
    for _, t in ipairs(SunsetPompier.Config.DepartTypes) do tDeparts[#tDeparts + 1] = { t.id, t.nom } end
    Combo("Type de départ de feu :", "sunseteasy_pompier_depart", tDeparts)

    pPanel:TextEntry("Nom de la zone (ex. Mairie, Entrepôt du port)", "sunseteasy_pompier_nom")
    pPanel:ControlHelp("Zone en 3 clics : un coin, le coin opposé (au sol, ou sur le toit), puis montez ou baissez "
        .. "la visée : la boîte suit, vers le haut comme vers le bas. Cliquez quand elle couvre le bâtiment. "
        .. "Le méga-feu allume les sols compris dans la boîte (un bâtiment fermé, sans intérieur, ne brûle que dehors et sur le toit).")

    local tRondes = {}
    for _, t in ipairs(SunsetPompier.Config.RondeTypes) do tRondes[#tRondes + 1] = { t.id, t.nom } end
    Combo("Type de point de ronde :", "sunseteasy_pompier_ronde", tRondes)
    pPanel:ControlHelp("Extincteur, bloc de secours et alarme se posent sur un mur (à la hauteur visée), "
        .. "la borne d'incendie au sol. L'objet apparaît pour tout le monde ; en ronde, on le contrôle avec E.")

    local M = SunsetPompier.Config.Mega
    pPanel:ControlHelp("Départs aléatoires : seulement avec des pompiers en service. Méga-feux : à partir de "
        .. M.MinPompiers .. " pompiers en service.")

    local function Bouton(sTexte, sCmd)
        local b = vgui.Create("DButton", pPanel)
        b:SetText(sTexte)
        b:SetTall(24)
        b.DoClick = function() RunConsoleCommand(sCmd) end
        pPanel:AddItem(b)
    end
    Bouton("Tester : départ de feu aléatoire maintenant", "pompier_depart")
    Bouton("Tester : méga-feu sur une zone au hasard", "pompier_megafeu")
    Bouton("Nombre de points posés", "pompier_points")
end

