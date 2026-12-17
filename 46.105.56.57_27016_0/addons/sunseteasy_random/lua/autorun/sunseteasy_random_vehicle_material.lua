-- oink.industries
-- lua source: addons/sunseteasy_random/lua/autorun/sunseteasy_random_vehicle_material.lua
-- =====================================================================
--  Sunset EasyRP — Divers (sunseteasy_random)
--  SÉCURITÉ TOOLGUN : interdit de changer le MATÉRIEL d'un véhicule.
--
--  But : personne (joueurs ET staff/admins) ne peut appliquer l'outil
--  "Material" (ni les variantes type "submaterial") sur une voiture.
--  SEULS LES SUPERADMINS y sont autorisés.
--  Reste autorisé pour tous : supprimer le véhicule (outil "remover") et
--  changer sa couleur (outil "colour") — on ne bloque QUE le matériel.
--
--  Le hook CanTool tourne sur le serveur (autoritaire = vraie sécurité)
--  ET sur le client (prédiction propre, pas d'effet fantôme). Fichier
--  partagé dans lua/autorun/ pour couvrir les deux réalités.
-- =====================================================================

local CONFIG = {
    -- true  = les SUPERADMINS peuvent quand même changer le matériel.
    -- false = personne, même pas les superadmins.
    -- (Les admins/staff "normaux" sont TOUJOURS bloqués, comme les joueurs.)
    AllowSuperAdminBypass = true,

    -- Délai (s) entre deux messages d'avertissement par joueur (anti-spam,
    -- car le toolgun rappelle CanTool en rafale quand on maintient le clic).
    NotifyCooldown = 3,
}

-- Outils de toolgun considérés comme « changement de matériel ».
-- On bloque "material" et tout outil contenant "material" (submaterial, etc.).
local function isMaterialTool(tool)
    if not tool then return false end
    tool = string.lower(tool)
    return tool == "material" or string.find(tool, "material", 1, true) ~= nil
end

-- Détecte un véhicule, peu importe le framework employé sur le serveur.
local function isVehicleEnt(ent)
    if not IsValid(ent) then return false end

    -- prop_vehicle_jeep / airboat / prisoner_pod (HL2, VCMod, etc.)
    if ent.IsVehicle and ent:IsVehicle() then return true end

    local class = ent:GetClass() or ""

    -- Sécurité large : toute classe contenant "vehicle".
    if string.find(class, "vehicle", 1, true) then return true end

    -- Frameworks de voitures scriptées courants.
    if ent.IsSimfphyscar then return true end                 -- Simfphys
    if string.sub(class, 1, 4) == "lvs_" then return true end -- LVS

    return false
end

hook.Add("CanTool", "sunseteasy_random_block_vehicle_material", function(ply, tr, tool)
    if not isMaterialTool(tool) then return end

    local ent = tr and tr.Entity
    if not isVehicleEnt(ent) then return end

    -- Seuls les superadmins passent (staff/admins bloqués comme les joueurs).
    if CONFIG.AllowSuperAdminBypass and IsValid(ply) and ply:IsSuperAdmin() then
        return
    end

    -- Avertissement côté serveur uniquement, throttlé pour ne pas spammer.
    if SERVER and IsValid(ply) then
        local now = CurTime()
        if (ply.sser_nextMatWarn or 0) <= now then
            ply.sser_nextMatWarn = now + CONFIG.NotifyCooldown
            if DarkRP and DarkRP.notify then
                DarkRP.notify(ply, 1, 4, "Vous ne pouvez pas modifier le matériel des véhicules.")
            else
                ply:ChatPrint("[Sunset] Vous ne pouvez pas modifier le matériel des véhicules.")
            end
        end
    end

    return false
end)

