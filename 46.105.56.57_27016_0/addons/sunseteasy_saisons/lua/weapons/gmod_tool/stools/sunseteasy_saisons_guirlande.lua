-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/weapons/gmod_tool/stools/sunseteasy_saisons_guirlande.lua
--[[
    SunsetEasyRP - Saisons
    Outil : guirlandes de Noel

    Clic gauche sur deux points : pose une guirlande entre eux. Clic droit : retire la guirlande
    la plus proche. Reserve au staff (meme droit que les decorations).
    Enregistre pour la carte, visible par tout le monde pendant la periode noel.
]]--

TOOL.Category = "SunsetEasy"
TOOL.Name = "#tool.sunseteasy_saisons_guirlande.name"
TOOL.Information = {
    { name = "left" },
    { name = "right" },
}

if CLIENT then
    language.Add("tool.sunseteasy_saisons_guirlande.name", "Guirlandes de Noël")
    language.Add("tool.sunseteasy_saisons_guirlande.desc", "Pose une guirlande lumineuse entre deux points (visible pendant Noël).")
    language.Add("tool.sunseteasy_saisons_guirlande.left", "Premier point, puis deuxième point")
    language.Add("tool.sunseteasy_saisons_guirlande.right", "Retirer la guirlande la plus proche")
end

local function Notifier(pPlayer, sTexte, iType)
    if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, iType or 0, 4, sTexte) else pPlayer:ChatPrint(sTexte) end
end

function TOOL:LeftClick(tr)
    if not tr.Hit or tr.HitSky then return false end
    if CLIENT then return true end
    local pPlayer = self:GetOwner()
    if not SunsetSaisons:PeutEditer(pPlayer) then
        Notifier(pPlayer, "Outil réservé au staff.", 1)
        return false
    end
    if not self.vPremier then
        self.vPremier = tr.HitPos
        Notifier(pPlayer, "Premier point posé, vise le deuxième.")
        return true
    end
    local v1, v2 = self.vPremier, tr.HitPos
    self.vPremier = nil
    if v1:DistToSqr(v2) > SunsetSaisons.Config.Guirlandes.LongueurMax ^ 2 then
        Notifier(pPlayer, "Guirlande trop longue, recommence.", 1)
        return false
    end
    SunsetSaisons:AjouterGuirlande(v1, v2)
    Notifier(pPlayer, "Guirlande posée.")
    return true
end

function TOOL:RightClick(tr)
    if not tr.Hit then return false end
    if CLIENT then return true end
    local pPlayer = self:GetOwner()
    if not SunsetSaisons:PeutEditer(pPlayer) then return false end
    self.vPremier = nil
    if SunsetSaisons:RetirerGuirlande(tr.HitPos) then
        Notifier(pPlayer, "Guirlande retirée.")
        return true
    end
    Notifier(pPlayer, "Aucune guirlande par ici.", 1)
    return false
end

function TOOL.BuildCPanel(pPanel)
    pPanel:AddControl("Header", { Description = "Pose une guirlande entre deux points. Les lampadaires du centre-ville en ont déjà." })
end

