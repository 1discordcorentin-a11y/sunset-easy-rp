-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/sh_tenue.lua
--[[
    SunsetEasyRP - Pompiers
    Partage : modele de joueur "Sapeur-pompier" et ses mains

    Un modele distinct (models/sunseteasy_pompier/sapeur_pompier.mdl), fait a partir
    du citoyen male_07 : tenue de feu, casque F1 et ARI integres au modele. Le casque
    et l'ARI sont des groupes de corps : 0 = porte (par defaut), 1 = retire.

    Commandes :
      pompier_casque / pompier_ari   (tout joueur portant la tenue) : retirer / remettre
      pompier_tenue [nom]            (staff) : enfiler / quitter la tenue, pour tester
                                     sans metier DarkRP
]]--

SunsetPompier.MODEL = "models/sunseteasy_pompier/sapeur_pompier.mdl"
SunsetPompier.HANDS = "models/sunseteasy_pompier/c_arms_pompier.mdl"
SunsetPompier.MODEL_NAME = "Sapeur-pompier"

player_manager.AddValidModel(SunsetPompier.MODEL_NAME, SunsetPompier.MODEL)
player_manager.AddValidHands(SunsetPompier.MODEL_NAME, SunsetPompier.HANDS, 0, "00")

function SunsetPompier:WearsOutfit(pPlayer)
    return IsValid(pPlayer) and string.lower(pPlayer:GetModel() or "") == self.MODEL
end

if CLIENT then return end

util.PrecacheModel(SunsetPompier.MODEL)
util.PrecacheModel(SunsetPompier.HANDS)

local function Notify(pPlayer, sText)
    if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, 0, 4, sText) else pPlayer:ChatPrint(sText) end
end

-- sBodygroup : "casque" ou "ari" ; bPorte : vrai pour porter, faux pour retirer, nil pour basculer
function SunsetPompier:SetEquipement(pPlayer, sBodygroup, bPorte)
    if not self:WearsOutfit(pPlayer) then return false end
    local iGroup = pPlayer:FindBodygroupByName(sBodygroup)
    if not iGroup or iGroup < 0 then return false end
    if bPorte == nil then bPorte = pPlayer:GetBodygroup(iGroup) ~= 0 end
    pPlayer:SetBodygroup(iGroup, bPorte and 0 or 1)
    return true, bPorte
end

local tLabels = { casque = "Casque", ari = "ARI" }
for sPart, sLabel in pairs(tLabels) do
    concommand.Add("pompier_" .. sPart, function(pPlayer)
        if not IsValid(pPlayer) then return end
        if (pPlayer.fSunsetPompierEquip or 0) > CurTime() then return end
        pPlayer.fSunsetPompierEquip = CurTime() + 1
        local bOk, bPorte = SunsetPompier:SetEquipement(pPlayer, sPart, nil)
        if not bOk then
            Notify(pPlayer, "Il faut porter la tenue de sapeur-pompier.")
            return
        end
        pPlayer:EmitSound("npc/combine_soldier/gear" .. math.random(1, 6) .. ".wav", 60, 100, 0.5)
        Notify(pPlayer, sLabel .. (bPorte and " mis." or " retiré."))
    end)
end

-- Test sans metier : le staff enfile ou quitte la tenue (l'ancien modele est rendu ensuite)
concommand.Add("pompier_tenue", function(pPlayer, _, tArgs)
    if not SunsetPompier:IsStaff(pPlayer) then return end
    local pTarget = pPlayer
    if tArgs[1] and tArgs[1] ~= "" then
        local sSearch = string.lower(table.concat(tArgs, " "))
        for _, p in ipairs(player.GetAll()) do
            if string.find(string.lower(p:Nick()), sSearch, 1, true) then pTarget = p break end
        end
    end
    if not IsValid(pTarget) then return end

    if SunsetPompier:WearsOutfit(pTarget) then
        pTarget:SetModel(pTarget.sSunsetPompierOldModel or "models/player/group01/male_07.mdl")
        pTarget.sSunsetPompierOldModel = nil
    else
        pTarget.sSunsetPompierOldModel = pTarget:GetModel()
        pTarget:SetModel(SunsetPompier.MODEL)
        pTarget:SetBodygroup(pTarget:FindBodygroupByName("casque"), 0)
        pTarget:SetBodygroup(pTarget:FindBodygroupByName("ari"), 0)
    end
    pTarget:SetupHands()
    if IsValid(pPlayer) then
        pPlayer:ChatPrint("[Pompiers] " .. pTarget:Nick() .. (SunsetPompier:WearsOutfit(pTarget) and " porte la tenue." or " a quitte la tenue."))
    end
end)

