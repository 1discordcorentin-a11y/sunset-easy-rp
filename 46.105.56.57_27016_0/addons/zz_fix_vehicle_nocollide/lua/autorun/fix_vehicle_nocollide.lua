-- oink.industries
-- lua source: addons/zz_fix_vehicle_nocollide/lua/autorun/fix_vehicle_nocollide.lua
--[[
    FIX — empeche de mettre les VOITURES en nocollide (traverser les autres voitures,
    les props, les barrages de police...).

    CAUSE : le clic droit (menu C) -> "Desactiver les collisions" passe la voiture en
    COLLISION_GROUP_WORLD. Le config DarkRP (allowedProperties.collision = false) ne
    suffit pas : gProtect repond AVANT DarkRP au hook CanProperty et autorise le
    proprietaire a utiliser n'importe quelle propriete sur SES entites (sa voiture).

    SOLUTION (3 etages) :
      1) l'option "Desactiver les collisions" est retiree du menu C pour les voitures
         (client) et refusee par le serveur (meme avec un client modifie).
      2) Entity:SetCollisionGroup est verrouille pour les voitures : seuls les groupes
         "solides" sont acceptes. Couvre TOUS les autres chemins (outil nocollide clic
         droit, precision, stacker, dupes, addons...).
      3) filet de securite : toutes les 2s, une voiture dans un groupe non autorise est
         remise en COLLISION_GROUP_VEHICLE (groupe normal d'une voiture).

    Ne touche QU'aux voitures conduisibles (prop_vehicle_jeep / airboat). Les sieges
    (prop_vehicle_prisoner_pod : SVMod, sitanywhere, piano, echecs) ne sont PAS concernes.

    Bypass pour un script legitime : ent.FixVehNoCollide_Allow = true sur la voiture.
    Interrupteur : sv_fixvehiclenocollide 0 = fix suspendu (staff inclus, tout le monde).
]]--

if SERVER then AddCSLuaFile() end

FixVehNoCollide = FixVehNoCollide or {}

local cvarEnabled = CreateConVar("sv_fixvehiclenocollide", "1", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "0 = autorise a nouveau le nocollide des voitures")

-- voitures conduisibles uniquement (pas les sieges prisoner_pod)
local VEHICLE_CLASSES = {
    ["prop_vehicle_jeep"]     = true,
    ["prop_vehicle_jeep_old"] = true,
    ["prop_vehicle_airboat"]  = true,
}

-- groupes "solides" autorises pour une voiture (tout le reste = traversable => refuse)
local ALLOWED_GROUPS = {
    [COLLISION_GROUP_NONE]        = true,   -- "Activer les collisions" du menu C
    [COLLISION_GROUP_INTERACTIVE] = true,
    [COLLISION_GROUP_VEHICLE]     = true,   -- groupe normal (moteur + Realistic Car Dealer)
}

local function isProtectedVehicle(ent)
    return cvarEnabled:GetBool() and IsValid(ent) and VEHICLE_CLASSES[ent:GetClass()]
        and not ent.FixVehNoCollide_Allow
end

-- 1) menu C : option "Desactiver les collisions" retiree / refusee sur les voitures.
--    Receive() cote serveur rappelle Filter() => un client modifie est refuse aussi.
local function patchCollisionProperty()
    local prop = properties and properties.List and properties.List["collision_off"]
    if not prop or prop.FixVehNoCollide_Patched then return end

    local oldFilter = prop.Filter
    prop.Filter = function(self, ent, ply)
        if isProtectedVehicle(ent) then return false end
        return oldFilter(self, ent, ply)
    end

    prop.FixVehNoCollide_Patched = true
end

patchCollisionProperty()
hook.Add("Initialize", "FixVehNoCollide_Property", patchCollisionProperty)
hook.Add("InitPostEntity", "FixVehNoCollide_Property", patchCollisionProperty)

if not SERVER then return end

-- 2) verrou sur SetCollisionGroup (une seule surcharge, meme apres un lua refresh ;
--    s'enchaine avec celle de gProtect quel que soit l'ordre de chargement)
local logged = setmetatable({}, { __mode = "k" })   -- log une fois par voiture

FixVehNoCollide.ShouldBlock = function(ent, group)
    if ALLOWED_GROUPS[group] or not isProtectedVehicle(ent) then return false end

    if not logged[ent] then
        logged[ent] = true
        local owner = ent.CPPIGetOwner and ent:CPPIGetOwner()
        local src = debug.getinfo(3, "S")
        MsgC(Color(255,150,0), "[FIX-VEHICLE-NOCOLLIDE] nocollide refuse sur " .. tostring(ent) ..
            " (groupe " .. tostring(group) .. ", proprio " .. (IsValid(owner) and owner:Nick() .. " " .. owner:SteamID() or "?") ..
            ", source " .. (src and (src.short_src .. ":" .. tostring(src.currentline)) or "?") .. ")\n")
    end

    return true
end

if not FixVehNoCollide.Overridden then
    local meta = FindMetaTable("Entity")
    local oldSetCollisionGroup = meta.SetCollisionGroup

    function meta:SetCollisionGroup(group, ...)
        if FixVehNoCollide.ShouldBlock(self, group) then return end

        return oldSetCollisionGroup(self, group, ...)
    end

    FixVehNoCollide.Overridden = oldSetCollisionGroup
end

-- 3) filet de securite : un addon qui aurait garde l'ancienne fonction en cache
--    (local SetCollisionGroup = ...) passerait a travers le verrou ci-dessus.
timer.Create("FixVehNoCollide_Sweep", 2, 0, function()
    if not cvarEnabled:GetBool() then return end

    for class in pairs(VEHICLE_CLASSES) do
        for _, ent in ipairs(ents.FindByClass(class)) do
            if not ALLOWED_GROUPS[ent:GetCollisionGroup()] and isProtectedVehicle(ent) then
                ent:SetCollisionGroup(COLLISION_GROUP_VEHICLE)
                MsgC(Color(0,200,120), "[FIX-VEHICLE-NOCOLLIDE] voiture remise solide : " .. tostring(ent) .. "\n")
            end
        end
    end
end)

