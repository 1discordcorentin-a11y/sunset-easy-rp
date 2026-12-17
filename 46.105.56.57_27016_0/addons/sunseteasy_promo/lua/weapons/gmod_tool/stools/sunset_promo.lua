-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/weapons/gmod_tool/stools/sunset_promo.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    Tool "sunset_promo" (Q > Outils > Sunset)

    Clic gauche dans le vide    : place une nouvelle entite de promo a
                                  l'endroit vise et ouvre le menu de reglage.
    Clic gauche sur une promo   : reouvre le menu pour la modifier.
    Clic droit sur une promo    : la supprime (entite + base de donnees).

    Reserve superadmin (verifie serveur, cf. SunsetPromo.CanEdit).
]]--

TOOL.Category   = "Sunset"
TOOL.Name       = "#tool.sunset_promo.name"
TOOL.Command    = nil
TOOL.ConfigName = ""

TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if CLIENT then
    language.Add("tool.sunset_promo.name",   "Promo boutique")
    language.Add("tool.sunset_promo.desc",   "Place les entites de promotion des produits boutique.")
    language.Add("tool.sunset_promo.left",   "Placer une entite / modifier celle visee")
    language.Add("tool.sunset_promo.right",  "Supprimer l'entite visee")
    language.Add("tool.sunset_promo.reload", "Liste des entites de la map")
end

local ENT_CLASS   = "sunseteasy_promo_ent"
local BOARD_CLASS = "sunseteasy_promo_vipboard"

-- La trace du toolgun traverse la boite passable du panneau VIP : on le
-- detecte par intersection de rayon, et il est prioritaire si plus proche
-- que ce que la trace a touche derriere lui.
local function aimedBoard(ply, tr)
    local board, t = SunsetPromo.GetBoardAimedAt(ply)
    if not IsValid(board) then return nil end
    local trDist = tr.Hit and tr.HitPos:Distance(ply:EyePos()) or math.huge
    if t <= trDist + 1 then return board end
    return nil
end

function TOOL:LeftClick(tr)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not SunsetPromo.CanEdit(ply) then return false end

    local board = aimedBoard(ply, tr)
    if IsValid(tr.Entity) and tr.Entity:GetClass() == BOARD_CLASS then board = tr.Entity end
    if IsValid(board) then
        -- le panneau VIP n'a pas de menu : replacement au physgun + save
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 0, 6, "Panneau VIP : clic droit pour supprimer, physgun + promo_vipboard_save pour replacer.")
        end
        return true
    end

    if IsValid(tr.Entity) and tr.Entity:GetClass() == ENT_CLASS then
        SunsetPromo.StartEdit(ply, tr.Entity)
    else
        if not tr.Hit then return false end
        -- l'entite regarde vers l'admin qui la place
        local yaw = (ply:GetPos() - tr.HitPos):Angle().y
        SunsetPromo.StartCreate(ply, tr.HitPos, yaw)
    end
    return true
end

function TOOL:RightClick(tr)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not SunsetPromo.CanEdit(ply) then return false end

    -- panneau VIP vise (via la trace si elle a touche, sinon par rayon)
    local board = aimedBoard(ply, tr)
    if IsValid(tr.Entity) and tr.Entity:GetClass() == BOARD_CLASS then board = tr.Entity end
    if IsValid(board) then
        SunsetPromo.DeleteBoard(ply, board)
        return true
    end

    if IsValid(tr.Entity) and tr.Entity:GetClass() == ENT_CLASS then
        SunsetPromo.Delete(ply, tr.Entity)
        return true
    end

    return false
end

-- Touche R : liste des entites de promo de la map.
function TOOL:Reload(tr)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not SunsetPromo.CanEdit(ply) then return false end

    SunsetPromo.OpenList(ply)
    return true
end

