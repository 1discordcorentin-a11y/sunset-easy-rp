-- oink.industries
-- lua source: lua/autorun/sunseteasy_motoneige.lua
-- Motoneige Nagasaki : vehicule prop_vehicle_jeep (physique du buggy HL2) avec la position
-- de conduite de l'aeroglisseur HL2 (sequence "drive_airboat" du joueur).
-- Genere par _sources/sunseteasy_motoneige/build.py

local MODELE = "models/sunseteasy_motoneige/motoneige.mdl"

-- Sequence de conduite memorisee par modele de joueur (LookupSequence est appele a chaque image)
local cache = {}
local function poseAeroglisseur(veh, ply)
    local mdl = ply:GetModel()
    local seq = cache[mdl]
    if not seq then
        seq = ply:LookupSequence("drive_airboat")
        if seq < 0 then seq = ply:LookupSequence("drive_jeep") end
        cache[mdl] = seq
    end
    return seq
end

list.Set("Vehicles", "sunseteasy_motoneige", {
    Name = "Motoneige Nagasaki",
    Class = "prop_vehicle_jeep",
    Category = "Sunset EasyRP",
    Author = "MkProd",
    Information = "Motoneige (base buggy HL2, position de l'aeroglisseur)",
    Model = MODELE,
    KeyValues = {
        vehiclescript = "scripts/vehicles/sunseteasy_motoneige/motoneige.txt",
    },
    Members = {
        HandleAnimation = poseAeroglisseur,
    },
})

-- Filet de securite : une motoneige creee sans SetVehicleClass (autre addon, duplication...)
-- garde quand meme la pose de l'aeroglisseur.
hook.Add("OnEntityCreated", "sunseteasy_motoneige_pose", function(ent)
    if not IsValid(ent) or ent:GetClass() ~= "prop_vehicle_jeep" then return end
    timer.Simple(0, function()
        if IsValid(ent) and ent:GetModel() == MODELE and not isfunction(ent.HandleAnimation) then
            ent.HandleAnimation = poseAeroglisseur
        end
    end)
end)

if CLIENT then
    -- Couleur (outil Couleur, concessionnaire...) : seulement la carrosserie.
    -- 1) le materiau de peinture principale lit la couleur de l'entite (blanc = couleur du skin) ;
    -- 2) le modele est dessine sans la teinte du moteur, donc le reste (noir, chrome, chenille,
    --    vitres, deco de Noel...) garde ses couleurs d'origine.
    matproxy.Add({
        name = "SunsetMotoneigePeinture",
        init = function(self, mat, values)
            self.ResultTo = values.resultvar
            self.Skin = mat:GetVector(self.ResultTo)
        end,
        bind = function(self, mat, ent)
            if not self.Skin then self.Skin = mat:GetVector(self.ResultTo) end
            local c = IsValid(ent) and ent:GetColor()
            if c and (c.r < 255 or c.g < 255 or c.b < 255) then
                mat:SetVector(self.ResultTo, Vector(c.r / 255, c.g / 255, c.b / 255))
            elseif self.Skin then
                mat:SetVector(self.ResultTo, self.Skin)
            end
        end,
    })

    local function dessinSansTeinte(self, flags)
        render.SetColorModulation(1, 1, 1)
        self:DrawModel(flags)
    end

    local function preparer(ent)
        if IsValid(ent) and ent:GetModel() == MODELE and ent.RenderOverride == nil then
            ent.RenderOverride = dessinSansTeinte
        end
    end
    hook.Add("OnEntityCreated", "sunseteasy_motoneige_couleur", function(ent)
        timer.Simple(0, function() preparer(ent) end)
    end)
    hook.Add("NetworkEntityCreated", "sunseteasy_motoneige_couleur", preparer)
end

if SERVER then
    -- Posture du pilote par-dessus "drive_airboat" (angles calcules hors jeu par pose_pilote.py) :
    -- buste penche, mains sur les poignees, jambes ecartees, pieds sur les repose-pieds, genoux hors
    -- du carenage. Posee en entrant, retiree en sortant (les anciennes valeurs sont restaurees).
    local POSTURE = {
        { "ValveBiped.Bip01_Spine1", Angle(0, 9.2, 0) },
        { "ValveBiped.Bip01_L_UpperArm", Angle(0.5, 28.1, 7.5) },
        { "ValveBiped.Bip01_L_Forearm", Angle(0, 3.7, 0) },
        { "ValveBiped.Bip01_R_UpperArm", Angle(11, 32.7, -7.3) },
        { "ValveBiped.Bip01_R_Forearm", Angle(0, -1.4, 0) },
        { "ValveBiped.Bip01_L_Thigh", Angle(-39.8, 4.3, 35.3) },
        { "ValveBiped.Bip01_L_Calf", Angle(0, 48.7, 0) },
        { "ValveBiped.Bip01_R_Thigh", Angle(40.7, 5.1, -32.2) },
        { "ValveBiped.Bip01_R_Calf", Angle(0, 52, 0) },
    }

    local function retirer(ply)
        local avant = IsValid(ply) and ply.SunsetMotoneigePosture
        if not avant then return end
        ply.SunsetMotoneigePosture = nil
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
        ply.SunsetMotoneigePosture = avant
    end

    hook.Add("PlayerEnteredVehicle", "sunseteasy_motoneige_posture", function(ply, veh)
        if IsValid(veh) and veh:GetModel() == MODELE then appliquer(ply) end
    end)
    hook.Add("PlayerLeaveVehicle", "sunseteasy_motoneige_posture", retirer)
    hook.Add("PlayerDeath", "sunseteasy_motoneige_posture", retirer)
    hook.Add("PlayerSpawn", "sunseteasy_motoneige_posture", retirer)
end

