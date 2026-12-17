-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_chasse.lua
--[[
    SunsetEasyRP - Saisons
    Client : chasses saisonnieres (messages, effet de la trouvaille, aide "touche E")
]]--

local T_TROUVE, T_LIMITE, T_ANNONCE, T_SCORE, T_JOUR = 1, 2, 3, 4, 5
local colTexte, colGain = Color(235, 228, 218), Color(120, 230, 120)
local MAT_ETINCELLE = Material("sprites/light_glow02_add")

-- Textes et couleurs de chaque chasse (bNoel = cadeaux, sinon citrouilles)
local tHalloween = { tag = "[Halloween] ", col = Color(236, 120, 30), un = "citrouille", une = "Citrouille trouvée ! ", plusieurs = "citrouilles",
    son = "sunseteasy_automn/citrouille_trouvee.wav", couleur = function() return 255, math.random(110, 190), 30 end, epoque = "Halloween",
    aide = "Appuie sur E pour ramasser la citrouille", colAide = Color(255, 170, 60), cmd = "!citrouilles", chacune = " chacune" }
local tNoel = { tag = "[Noël] ", col = Color(214, 48, 49), un = "cadeau", une = "Cadeau trouvé ! ", plusieurs = "cadeaux",
    son = "sunseteasy_saisons/cadeau_trouve_v2.wav", couleur = function()
        if math.random() < 0.5 then return 230, 60, 60 end
        return 90, 220, 120
    end, epoque = "Noël", aide = "Appuie sur E pour ouvrir le cadeau", colAide = Color(255, 110, 110), cmd = "!cadeaux", chacune = " chacun" }

local function Chat(t, ...)
    chat.AddText(t.col, t.tag, colTexte, ...)
end

local function Etincelles(t, v)
    local em = ParticleEmitter(v)
    if not em then return end
    for _ = 1, 26 do
        local p = em:Add(MAT_ETINCELLE, v + Vector(0, 0, 8))
        if p then
            p:SetVelocity(Vector(math.Rand(-90, 90), math.Rand(-90, 90), math.Rand(80, 220)))
            p:SetGravity(Vector(0, 0, -320))
            p:SetDieTime(math.Rand(0.6, 1.3))
            p:SetStartSize(math.Rand(4, 8))
            p:SetEndSize(0)
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetColor(t.couleur())
            p:SetAirResistance(30)
        end
    end
    em:Finish()
end

local function Gain(iCoins, iArgent)
    local tParts = {}
    if iCoins > 0 then tParts[#tParts + 1] = "+" .. iCoins .. " Suncoin" .. (iCoins > 1 and "s" or "") end
    if iArgent > 0 then tParts[#tParts + 1] = "+" .. iArgent .. " €" end
    return table.concat(tParts, " et ")
end

net.Receive("SunsetSaisons:Chasse", function()
    local n = net.ReadUInt(3)
    local bNoel = net.ReadBool()
    local tC = bNoel and tNoel or tHalloween
    if n == T_TROUVE then
        local v = net.ReadVector()
        local iCoins, iArgent = net.ReadUInt(8), net.ReadUInt(16)
        local iTotal, iMax = net.ReadUInt(16), net.ReadUInt(16)
        surface.PlaySound(tC.son)
        Etincelles(tC, v)
        local sSuite = bNoel and (iTotal .. " / " .. iMax .. " cadeaux pour avoir le bonnet de Noël") or
            (iTotal .. " / " .. iMax .. " Suncoins pour Halloween")
        Chat(tC, tC.une, colGain, Gain(iCoins, iArgent), colTexte, iMax > 0 and ("  (" .. sSuite .. ")") or "")
    elseif n == T_LIMITE then
        local iTotal = net.ReadUInt(16)
        if bNoel then
            Chat(tC, "Tu as trouvé tes " .. iTotal .. " cadeaux, bravo ! Laisse les autres chercher.")
        else
            Chat(tC, "Tu as déjà gagné " .. iTotal .. " Suncoins avec les citrouilles : c'est le maximum pour Halloween. Laisse les autres chercher !")
        end
    elseif n == T_JOUR then
        local i = net.ReadUInt(8)
        Chat(tC, "Tu as déjà trouvé " .. i .. " " .. tC.plusieurs .. " aujourd'hui, reviens demain !")
    elseif n == T_ANNONCE then
        local i, iCoins, iArgent, iMax = net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(16), net.ReadUInt(16)
        local sMax = ""
        if iMax > 0 then
            sMax = bNoel and (". Trouve-en " .. iMax .. " pour gagner le bonnet de Noël") or (", jusqu'à " .. iMax .. " Suncoins")
        end
        Chat(tC, i .. " " .. tC.plusieurs .. " sont cachés dans la ville ! Trouve-les (touche E) : ", colGain, Gain(iCoins, iArgent),
            colTexte, tC.chacune .. sMax .. ". Ton score : " .. tC.cmd)
    elseif n == T_SCORE then
        local bEnCours = net.ReadBool()
        local iTotal, iMax, nActives = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(8)
        local iLignes = net.ReadUInt(4)
        if not bEnCours then
            Chat(tC, "La chasse aux " .. tC.plusieurs .. " n'a lieu que pendant " .. tC.epoque .. ".")
        else
            local sTotal = iTotal .. (iMax > 0 and (" / " .. iMax) or "")
            Chat(tC, bNoel and ("Tu as trouvé " .. sTotal .. " cadeaux. ") or ("Tu as gagné " .. sTotal .. " Suncoins avec les citrouilles. "),
                nActives .. " " .. tC.plusieurs .. " sont cachés en ce moment.")
        end
        for i = 1, iLignes do
            local sNom, iPts = net.ReadString(), net.ReadUInt(16)
            chat.AddText(tC.col, "  " .. i .. ". ", colTexte, sNom, colGain, "  " .. iPts)
        end
    end
end)

-- aide a l'ecran quand on regarde un objet cache de pres
hook.Add("HUDPaint", "SunsetSaisons:Chasse", function()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local tr = pLocal:GetEyeTrace()
    local ent = tr.Entity
    if not IsValid(ent) then return end
    local sClasse = ent:GetClass()
    local tC
    if sClasse == "sunseteasy_citrouille_chasse" then tC = tHalloween
    elseif sClasse == "sunseteasy_cadeau_chasse" or sClasse == "sunseteasy_cadeau_traineau" then tC = tNoel
    else return end
    if tr.HitPos:DistToSqr(pLocal:EyePos()) > 130 * 130 then return end
    draw.SimpleTextOutlined(tC.aide, "DermaLarge", ScrW() / 2, ScrH() * 0.58,
        tC.colAide, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 200))
end)

