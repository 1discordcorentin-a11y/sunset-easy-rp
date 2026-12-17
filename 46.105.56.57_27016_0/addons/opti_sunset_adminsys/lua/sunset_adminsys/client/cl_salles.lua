-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/client/cl_salles.lua
--[[
    Lumière des salles admin. Sous le terrain, la map n'a aucune lumière (ambiance ~0 dans la BSP) :
    sans ça, la salle, les joueurs et l'arme en main seraient noirs. On impose donc une lumière
    (SAdmin.Config.SalleLumiere) à la salle elle-même (entités/sunset_salle_admin.lua) et, quand la
    caméra est dans une salle, à tous les modèles dessinés (joueurs, armes, mains).
]]

local iProfondeur = 0
local eSalleVue                     -- salle qui contient la caméra, recalculée à chaque image
local COTES = { BOX_FRONT, BOX_BACK, BOX_RIGHT, BOX_LEFT }

local function Lampes(eSalle)
    local c = SAdmin.Config.SalleLumiere
    local cle = tostring(eSalle:GetPos()) .. tostring(eSalle:GetAngles())
    if eSalle.SAdminLampesCle ~= cle then
        local t = {}
        for k, l in ipairs(c.Lampes or {}) do
            t[k] = {
                type = MATERIAL_LIGHT_POINT,
                color = l.couleur,
                pos = SAdmin:SalleVersMonde(eSalle, l.pos.x, l.pos.y, SAdmin.SalleGeo.Sol + l.pos.z),
                fiftyPercentDistance = l.demi,
                zeroPercentDistance = l.zero,
            }
        end
        eSalle.SAdminLampes, eSalle.SAdminLampesCle = t, cle
    end
    return eSalle.SAdminLampes
end

local function Appliquer(eSalle)
    local c = SAdmin.Config.SalleLumiere
    render.SuppressEngineLighting(true)
    render.SetModelLighting(BOX_TOP, c.Haut.x, c.Haut.y, c.Haut.z)
    render.SetModelLighting(BOX_BOTTOM, c.Bas.x, c.Bas.y, c.Bas.z)
    for _, b in ipairs(COTES) do
        render.SetModelLighting(b, c.Cotes.x, c.Cotes.y, c.Cotes.z)
    end
    render.SetLocalModelLights(Lampes(eSalle))
end

function SAdmin:SalleEclairer(eSalle)
    iProfondeur = iProfondeur + 1
    Appliquer(eSalle)
end

function SAdmin:SalleFinir()
    iProfondeur = iProfondeur - 1
    if iProfondeur > 0 then
        if IsValid(eSalleVue) then Appliquer(eSalleVue) end    -- on revient à la lumière de la salle vue
        return
    end
    iProfondeur = 0
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end

local tPasse = {}

-- Sécurité : rien ne reste allumé d'une image à l'autre (ex. un autre addon a sauté un Post*)
hook.Add("PreRender", "SAdmin:Salles", function()
    tPasse = {}
    if iProfondeur > 0 then
        iProfondeur = 1
        SAdmin:SalleFinir()
    end
end)
local function Debut(sPasse, bSkybox, b3DSky)
    if bSkybox or b3DSky then return end
    local _, e = SAdmin:SalleDePos(EyePos())
    eSalleVue = e
    if e then
        SAdmin:SalleEclairer(e)
        tPasse[sPasse] = true
    end
end
local function Fin(sPasse)
    if tPasse[sPasse] then
        tPasse[sPasse] = nil
        SAdmin:SalleFinir()
    end
end

hook.Add("PreDrawOpaqueRenderables", "SAdmin:Salles", function(_, bSkybox, b3DSky) Debut("opaque", bSkybox, b3DSky) end)
hook.Add("PostDrawOpaqueRenderables", "SAdmin:Salles", function() Fin("opaque") end)
hook.Add("PreDrawTranslucentRenderables", "SAdmin:Salles", function(_, bSkybox, b3DSky) Debut("translucide", bSkybox, b3DSky) end)
hook.Add("PostDrawTranslucentRenderables", "SAdmin:Salles", function() Fin("translucide") end)

-- Un autre addon peut avoir remis la lumière du moteur : on la réimpose avant chaque joueur
hook.Add("PrePlayerDraw", "SAdmin:Salles", function()
    if iProfondeur > 0 and IsValid(eSalleVue) then Appliquer(eSalleVue) end
end)

-- Pas de neige ni de feuilles des saisons dans une salle (sunseteasy_saisons : SunsetSaisons:Dehors)
hook.Add("SunsetSaisons.Abrite", "SAdmin:Salles", function(vPos)
    if SAdmin:SalleDePos(vPos) then return true end
end)

-- Arme en main et mains (dessinées après la scène)
hook.Add("PreDrawViewModel", "SAdmin:Salles", function()
    if IsValid(eSalleVue) then SAdmin:SalleEclairer(eSalleVue); tPasse.vm = true end
end)
hook.Add("PostDrawViewModel", "SAdmin:Salles", function() Fin("vm") end)
hook.Add("PreDrawPlayerHands", "SAdmin:Salles", function()
    if IsValid(eSalleVue) then SAdmin:SalleEclairer(eSalleVue); tPasse.mains = true end
end)
hook.Add("PostDrawPlayerHands", "SAdmin:Salles", function() Fin("mains") end)

