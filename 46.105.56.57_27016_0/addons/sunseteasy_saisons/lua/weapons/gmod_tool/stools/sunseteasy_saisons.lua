-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/weapons/gmod_tool/stools/sunseteasy_saisons.lua
--[[
    SunsetEasyRP - Saisons
    Outil : "Decorations d'automne" (staff : Config.RangsEdition / superadmin)

    - Clic gauche : pose l'objet ou le kit choisi la ou l'on vise (tourne vers soi) ;
    - Clic droit  : retire la decoration visee (viser sa base) ;
    - Recharger   : annule la derniere pose.
    Tout est enregistre pour la carte (data/sunseteasy_automn/deco_<carte>.json) et partage
    avec tous les joueurs. Le menu de l'outil propose aussi de revenir a la disposition par defaut.
]]--

TOOL.Category = "SunsetEasy"
TOOL.Name = "#tool.sunseteasy_saisons.name"
TOOL.ClientConVar = {
    objet = "citrouille",
    kit = "",
    skin = "-1",        -- -1 = au hasard
    echelle = "1",
    solide = "-1",      -- -1 = selon l'objet, 0 = non, 1 = oui
    hasard = "1",       -- petite rotation / taille au hasard (plus naturel)
    texte = "",         -- nom ecrit sur une tombe nominative (vide = liste de la config)
}
TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if CLIENT then
    language.Add("tool.sunseteasy_saisons.name", "Décorations de saison")
    language.Add("tool.sunseteasy_saisons.desc", "Pose les décorations de saison (enregistrées pour la carte, visibles par tous)")
    language.Add("tool.sunseteasy_saisons.left", "Poser l'objet ou le kit choisi")
    language.Add("tool.sunseteasy_saisons.right", "Retirer la décoration visée (viser sa base)")
    language.Add("tool.sunseteasy_saisons.reload", "Annuler la dernière pose")
end

local function Notifier(pPlayer, sText, iType)
    if not IsValid(pPlayer) then return end
    if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, iType or 0, 4, sText) else pPlayer:ChatPrint(sText) end
end

function TOOL:Selection()
    local sKit = self:GetClientInfo("kit")
    local tKit = sKit ~= "" and SunsetSaisons:Kit(sKit)
    if tKit then return nil, tKit end
    local sObjet = self:GetClientInfo("objet")
    if SunsetSaisons.Props[sObjet] then return sObjet, nil end
    return "citrouille", nil
end

local function LacetVers(pPlayer, vPos)
    local v = pPlayer:GetPos() - vPos
    return math.deg(math.atan2(v.y, v.x))
end

-- Position et lacet d'un objet seul : une toile d'araignee se colle a la paroi visee
local function Pose(sObjet, tr, fLacet, fEchelle)
    local tProp = SunsetSaisons.Props[sObjet]
    if tProp and tProp.mur then
        if tr.HitNormal and tr.HitNormal.z < 0.7 then
            return tr.HitPos + tr.HitNormal * 0.6, tr.HitNormal:Angle().y
        end
        return tr.HitPos + Vector(0, 0, 24 * (fEchelle or 1)), fLacet
    end
    return tr.HitPos, fLacet
end

function TOOL:LeftClick(tr)
    if not tr.Hit or tr.HitSky then return false end
    if CLIENT then return true end
    local pPlayer = self:GetOwner()
    if not SunsetSaisons:PeutEditer(pPlayer) then
        Notifier(pPlayer, "Outil réservé au staff.", 1)
        return false
    end
    if not SunsetSaisons:Actif() then
        Notifier(pPlayer, "Aucune saison en cours : la pose est enregistrée mais invisible.", 1)
    end
    local bHasard = self:GetClientNumber("hasard", 1) == 1
    local iSkin = math.floor(self:GetClientNumber("skin", -1))
    local fEchelle = self:GetClientNumber("echelle", 1)
    local iSolide = math.floor(self:GetClientNumber("solide", -1))
    local fLacet = LacetVers(pPlayer, tr.HitPos)
    local sObjet, tKit = self:Selection()
    local tEntrees = {}

    if tKit then
        local aRot = Angle(0, fLacet, 0)
        local tTraceSol = { mask = MASK_SOLID_BRUSHONLY }
        for _, it in ipairs(tKit.items) do
            local vOff = Vector(it[2], it[3], 0)
            vOff:Rotate(aRot)
            local vP = tr.HitPos + vOff
            tTraceSol.start = vP + Vector(0, 0, 64)
            tTraceSol.endpos = vP - Vector(0, 0, 160)
            local trS = util.TraceLine(tTraceSol)
            local z = (trS.Hit and not trS.StartSolid) and trS.HitPos.z or tr.HitPos.z
            tEntrees[#tEntrees + 1] = { p = it[1], x = vP.x, y = vP.y, z = z + (it[7] or 0), a = fLacet + (it[4] or 0),
                s = it[5] or 1, k = it[6] or 0, d = -1, n = 0 }
        end
    else
        local tProp = SunsetSaisons.Props[sObjet]
        local k = iSkin
        if k < 0 or k >= tProp.skins then k = math.random(0, tProp.skins - 1) end
        local s = fEchelle
        local vPos, a = Pose(sObjet, tr, fLacet, s)
        if bHasard and not tProp.mur then
            s = s * math.Rand(0.9, 1.1)
            a = a + math.Rand(-20, 20)
        end
        tEntrees[1] = { p = sObjet, x = vPos.x, y = vPos.y, z = vPos.z, a = a, s = s, k = k, d = iSolide, n = 0,
            t = tProp.nomme and self:GetClientInfo("texte") or nil }
    end

    local bHalloween = false
    for _, t in ipairs(tEntrees) do
        if SunsetSaisons.Props[t.p] and SunsetSaisons.Props[t.p].halloween then bHalloween = true end
    end
    if bHalloween and SunsetSaisons:Periode() ~= "halloween" then
        Notifier(pPlayer, "Objet Halloween : il n'apparaîtra que pendant la période Halloween.", 0)
    end
    local tIds = SunsetSaisons:AjouterDeco(pPlayer, tEntrees)
    if tIds then
        Notifier(pPlayer, (tKit and ("Kit « " .. tKit.nom .. " » posé") or (SunsetSaisons.Props[sObjet].nom .. " posé(e)")) ..
            " (" .. #tIds .. " objet(s)).", 0)
        return true
    end
    return false
end

function TOOL:RightClick(tr)
    if not tr.Hit then return false end
    if CLIENT then return true end
    local pPlayer = self:GetOwner()
    if not SunsetSaisons:PeutEditer(pPlayer) then return false end
    if SunsetSaisons:RetirerPres(pPlayer, tr.HitPos, tr.Entity) then
        Notifier(pPlayer, "Décoration retirée.", 0)
        return true
    end
    Notifier(pPlayer, "Aucune décoration ici (visez la base de l'objet).", 1)
    return false
end

function TOOL:Reload(tr)
    if CLIENT then return true end
    local pPlayer = self:GetOwner()
    if not SunsetSaisons:PeutEditer(pPlayer) then return false end
    local n = SunsetSaisons:AnnulerDerniere(pPlayer)
    Notifier(pPlayer, n > 0 and ("Dernière pose annulée (" .. n .. " objet(s)).") or "Rien à annuler.", n > 0 and 0 or 1)
    return n > 0
end

-- ---------------------------------------------------------------------------
-- Fantome (apercu de la pose)
-- ---------------------------------------------------------------------------
function TOOL:Think()
    local sObjet, tKit = self:Selection()
    local sModele = SunsetSaisons.Props[tKit and tKit.items[1][1] or sObjet].modele
    if not IsValid(self.GhostEntity) or self.GhostEntity:GetModel() ~= sModele then
        self:MakeGhostEntity(sModele, vector_origin, angle_zero)
    end
    local ent = self.GhostEntity
    if not IsValid(ent) then return end
    local pPlayer = self:GetOwner()
    local tr = pPlayer:GetEyeTrace()
    if not tr.Hit or tr.HitSky then
        ent:SetNoDraw(true)
        return
    end
    local fLacet = LacetVers(pPlayer, tr.HitPos)
    if tKit then
        local it = tKit.items[1]
        local vOff = Vector(it[2], it[3], 0)
        vOff:Rotate(Angle(0, fLacet, 0))
        ent:SetPos(tr.HitPos + vOff + Vector(0, 0, it[7] or 0))
        ent:SetAngles(Angle(0, fLacet + (it[4] or 0), 0))
    else
        local fEchelle = math.Clamp(self:GetClientNumber("echelle", 1), 0.3, 2)
        local vPos, fYaw = Pose(sObjet, tr, fLacet, fEchelle)
        local tProp = SunsetSaisons.Props[sObjet]
        if tProp.flotte then vPos = vPos + Vector(0, 0, tProp.flotte * fEchelle) end
        ent:SetPos(vPos)
        ent:SetAngles(Angle(0, fYaw, 0))
        ent:SetModelScale(fEchelle, 0)
    end
    ent:SetNoDraw(false)
end

-- ---------------------------------------------------------------------------
-- Menu de l'outil
-- ---------------------------------------------------------------------------
function TOOL.BuildCPanel(pPanel)
    pPanel:AddControl("Header", { Description = "Décorations de saison : posées pour tout le serveur et enregistrées pour la carte. Réservé au staff." })

    local function Icones(sTitre, tOrdre)
        pPanel:AddControl("Label", { Text = sTitre })
        local pIcons = vgui.Create("DIconLayout", pPanel)
        pIcons:SetSpaceX(4)
        pIcons:SetSpaceY(4)
        pIcons:SetTall(140)
        for _, sId in ipairs(tOrdre) do
            local tProp = SunsetSaisons.Props[sId]
            local pIcon = pIcons:Add("SpawnIcon")
            pIcon:SetSize(64, 64)
            pIcon:SetModel(tProp.modele)
            pIcon:SetTooltip(tProp.nom)
            pIcon.DoClick = function()
                RunConsoleCommand("sunseteasy_saisons_objet", sId)
                RunConsoleCommand("sunseteasy_saisons_kit", "")
                surface.PlaySound("buttons/button15.wav")
            end
        end
        pPanel:AddItem(pIcons)
    end
    local function Kits(sTitre, bHalloween)
        pPanel:AddControl("Label", { Text = sTitre })
        for _, tKit in ipairs(SunsetSaisons.Kits) do
            if not tKit.saison and (tKit.halloween == true) == bHalloween then
                local pBtn = vgui.Create("DButton", pPanel)
                pBtn:SetText(tKit.nom)
                pBtn:SetTall(24)
                pBtn.DoClick = function()
                    RunConsoleCommand("sunseteasy_saisons_kit", tKit.id)
                    surface.PlaySound("buttons/button15.wav")
                end
                pPanel:AddItem(pBtn)
            end
        end
    end
    Icones("Automne (clic pour choisir) :", SunsetSaisons.OrdreProps)
    Kits("Kits d'automne :", false)
    Icones("Halloween (visibles seulement pendant Halloween) :", SunsetSaisons.OrdrePropsHalloween)
    Kits("Kits Halloween :", true)
    Icones("Hiver et Noël (visibles seulement pendant leur période) :", SunsetSaisons.OrdrePropsHiver)
    pPanel:AddControl("Label", { Text = "Kits d'hiver :" })
    for _, tKit in ipairs(SunsetSaisons.Kits) do
        if tKit.saison == "hiver" then
            local pBtn = vgui.Create("DButton", pPanel)
            pBtn:SetText(tKit.nom)
            pBtn:SetTall(24)
            pBtn.DoClick = function()
                RunConsoleCommand("sunseteasy_saisons_kit", tKit.id)
                surface.PlaySound("buttons/button15.wav")
            end
            pPanel:AddItem(pBtn)
        end
    end

    pPanel:TextEntry("Nom sur la tombe (vide = pris dans la liste)", "sunseteasy_saisons_texte")
    pPanel:NumSlider("Taille (objets non solides)", "sunseteasy_saisons_echelle", 0.5, 1.8, 2)
    pPanel:NumSlider("Couleur (-1 = au hasard)", "sunseteasy_saisons_skin", -1, 3, 0)
    pPanel:CheckBox("Petite variation au hasard (rotation, taille)", "sunseteasy_saisons_hasard")

    local pCombo = vgui.Create("DComboBox", pPanel)
    pCombo:SetTall(22)
    pCombo:AddChoice("Solide : selon l'objet", -1, true)
    pCombo:AddChoice("Solide : oui (on ne passe pas au travers)", 1)
    pCombo:AddChoice("Solide : non (décor léger)", 0)
    pCombo.OnSelect = function(_, _, _, iVal) RunConsoleCommand("sunseteasy_saisons_solide", tostring(iVal)) end
    pPanel:AddItem(pCombo)

    pPanel:AddControl("Label", { Text = "Période : \"" .. SunsetSaisons:Periode() .. "\"  (console serveur : sunseteasy_saison_periode auto|automne|halloween|off)" })

    local pReset = vgui.Create("DButton", pPanel)
    pReset:SetText("Revenir à la disposition par défaut")
    pReset:SetTall(26)
    pReset.DoClick = function()
        Derma_Query("Effacer toutes les retouches et remettre les décorations par défaut de la carte ?", "Décorations de saison",
            "Oui, remettre par défaut", function() RunConsoleCommand("sunseteasy_saison_reset", "oui") end,
            "Annuler")
    end
    pPanel:AddItem(pReset)
end

