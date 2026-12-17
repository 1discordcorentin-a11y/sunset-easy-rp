-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/weapons/gmod_tool/stools/sunset_pub.lua
--[[
    Sunset EasyRP - PUBLICITES
    Tool "sunset_pub" (Q > Outils > Sunset > Publicite)

    Clic gauche  : pose le support choisi dans le menu du tool
                   (mur : vise un mur ; mat / toit : vise le sol, la pub
                   se tourne vers toi). Un fantome vert montre le resultat.
    Clic droit   : supprime la pub visee.
    R            : tourne la pub visee de 15 degres (Maj + R : sens inverse).
    Physgun      : deplacement fin, sauvegarde au lacher.

    Tout est sauvegarde tout de suite (data/sunseteasy_pub/<map>.json).
    Reserve superadmin + Config.Groupes (verifie serveur).
]]--

TOOL.Category   = "Sunset"
TOOL.Name       = "#tool.sunset_pub.name"
TOOL.Command    = nil
TOOL.ConfigName = ""

TOOL.ClientConVar["type"]   = "mat"
TOOL.ClientConVar["taille"] = "100"

TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if CLIENT then
    language.Add("tool.sunset_pub.name",   "Publicite")
    language.Add("tool.sunset_pub.desc",   "Pose les panneaux de pub (images : sh_config.lua de sunseteasy_pub).")
    language.Add("tool.sunset_pub.left",   "Poser le support choisi (mur : vise un mur / mat et toit : vise le sol)")
    language.Add("tool.sunset_pub.right",  "Supprimer la pub visee")
    language.Add("tool.sunset_pub.reload", "Tourner la pub visee de 15 degres (Maj + R : sens inverse)")
end

local ENT_CLASS = "sunseteasy_pub"

local function pubVisee(tr)
    if IsValid(tr.Entity) and tr.Entity:GetClass() == ENT_CLASS then return tr.Entity end
end

function TOOL:LeftClick(tr)
    if pubVisee(tr) then return false end

    local ply = self:GetOwner()
    if not SunsetPub.PeutEditer(ply) then return false end

    local sType = self:GetClientInfo("type")
    if not SunsetPub.Supports[sType] then sType = "mat" end
    local pos, ang, sErr = SunsetPub.Placement(ply, tr, sType)
    if CLIENT then return pos ~= nil end

    if not pos then
        SunsetPub.Notifier(ply, 1, sErr)
        return false
    end
    SunsetPub.Ajouter(sType, pos, ang, self:GetClientNumber("taille", 100) / 100)
    SunsetPub.Notifier(ply, 0, SunsetPub.Supports[sType].Nom .. " pose et sauvegarde.")
    return true
end

function TOOL:RightClick(tr)
    local pub = pubVisee(tr)
    if not pub then return false end

    local ply = self:GetOwner()
    if not SunsetPub.PeutEditer(ply) then return false end
    if CLIENT then return true end

    SunsetPub.Supprimer(pub)
    SunsetPub.Notifier(ply, 0, "Pub supprimee (sauvegarde mise a jour).")
    return true
end

function TOOL:Reload(tr)
    local pub = pubVisee(tr)
    if not pub then return false end

    local ply = self:GetOwner()
    if not SunsetPub.PeutEditer(ply) then return false end
    if CLIENT then return true end

    SunsetPub.Tourner(ply, pub, ply:KeyDown(IN_SPEED) and -15 or 15)
    return true
end

function TOOL.BuildCPanel(panel)
    panel:Help("Pose les panneaux de pub de la ville. Toutes les pubs affichent les memes images.")

    local tOptions = {}
    for _, sType in ipairs(SunsetPub.Ordre) do
        tOptions[SunsetPub.Supports[sType].Nom] = { sunset_pub_type = sType }
    end
    panel:AddControl("ListBox", { Label = "Support", Height = 76, Options = tOptions })
    panel:NumSlider("Taille (%)", "sunset_pub_taille", 50, 150, 0)

    panel:Help("Mur : vise le mur, la pub se plaque dessus.\n"
        .. "Mat et toit : vise le sol, la pub se tourne vers toi.\n"
        .. "Deplacement fin : physgun (sauvegarde au lacher).")
    panel:Help("Changer les images : liens imgur dans\n"
        .. "sunseteasy_pub/lua/sunseteasy_pub/sh_config.lua.\n"
        .. "Uploade le fichier : les pubs changent en ~5 s,\n"
        .. "sans reboot ni deco/reco.")
end

