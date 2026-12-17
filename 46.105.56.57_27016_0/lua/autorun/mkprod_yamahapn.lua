-- oink.industries
-- lua source: lua/autorun/mkprod_yamahapn.lua
-- Yamaha Tracer Police Nationale (GTA V) - moto a la maniere des motos de Dannio
-- Genere par _sources/sunseteasy_yamahapn/build.py
-- Position du pilote : sequence "drive_airboat" du joueur, corrigee par ManipulateBoneAngles (angles calcules hors
-- jeu par pose_pilote.py : mains sur les poignees, pieds sur les repose-pieds), comme la motoneige.

local MODELE = "models/dannio/mkprod/yamahapn.mdl"

local cache = {}
local function poseMoto(veh, ply)
    local mdl = ply:GetModel()
    local seq = cache[mdl]
    if not seq then
        seq = ply:LookupSequence("drive_airboat")
        if seq < 0 then seq = ply:LookupSequence("drive_jeep") end
        cache[mdl] = seq
    end
    return seq
end

list.Set("Vehicles", "mkproddannio_yamahapn", {
    Name = "Yamaha Tracer Police Nationale",
    Class = "prop_vehicle_jeep",
    Category = "Sunset EasyRP Police",
    Author = "MkProd",
    Information = "Made for MkProd",
    Model = MODELE,
    KeyValues = {
        vehiclescript = "scripts/vehicles/dannio/mkprod/yamahapn.txt",
    },
    Members = {
        HandleAnimation = poseMoto,
    },
})

-- Filet de securite : une moto creee sans SetVehicleClass (concessionnaire, duplication...) garde la pose
hook.Add("OnEntityCreated", "mkprod_yamahapn_pose", function(ent)
    if not IsValid(ent) or ent:GetClass() ~= "prop_vehicle_jeep" then return end
    timer.Simple(0, function()
        if IsValid(ent) and ent:GetModel() == MODELE and not isfunction(ent.HandleAnimation) then
            ent.HandleAnimation = poseMoto
        end
    end)
end)

if SERVER then
    local POSTURE = {
        { "ValveBiped.Bip01_Spine1", Angle(0, 25.3, 0) },
        { "ValveBiped.Bip01_L_UpperArm", Angle(-9.2, -2.6, -2.6) },
        { "ValveBiped.Bip01_L_Forearm", Angle(0, 22.9, 0) },
        { "ValveBiped.Bip01_R_UpperArm", Angle(13.4, -1.5, -0.8) },
        { "ValveBiped.Bip01_R_Forearm", Angle(0, 18, 0) },
        { "ValveBiped.Bip01_L_Thigh", Angle(-32.3, 41, 21.8) },
        { "ValveBiped.Bip01_L_Calf", Angle(0, 38.4, 0) },
        { "ValveBiped.Bip01_R_Thigh", Angle(31.5, 41.3, -18.9) },
        { "ValveBiped.Bip01_R_Calf", Angle(0, 41.7, 0) },
    }

    local function retirer(ply)
        local avant = IsValid(ply) and ply.MkprodYamahaPosture
        if not avant then return end
        ply.MkprodYamahaPosture = nil
        for id, ang in pairs(avant) do
            ply:ManipulateBoneAngles(id, ang)
        end
    end

    local function appliquer(ply)
        retirer(ply)
        local avant = {}
        for _, o in ipairs(POSTURE) do
            local id = ply:LookupBone(o[1])
            if id then
                avant[id] = ply:GetManipulateBoneAngles(id)
                ply:ManipulateBoneAngles(id, o[2])
            end
        end
        ply.MkprodYamahaPosture = avant
    end

    hook.Add("PlayerEnteredVehicle", "mkprod_yamahapn_posture", function(ply, veh)
        if IsValid(veh) and veh:GetModel() == MODELE then appliquer(ply) end
    end)
    hook.Add("PlayerLeaveVehicle", "mkprod_yamahapn_posture", retirer)
    hook.Add("PlayerDeath", "mkprod_yamahapn_posture", retirer)
    hook.Add("PlayerSpawn", "mkprod_yamahapn_posture", retirer)
end

