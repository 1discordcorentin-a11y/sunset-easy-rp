-- oink.industries
-- lua source: addons/opti_sunseteasy_hobojob/lua/shobojob/client/cl_network.lua
-- Precache the sounds once on load to avoid a first-use hitch when a player farts/rots.
for _, sPath in ipairs(SHoboJob.Config.FartSounds) do util.PrecacheSound(sPath) end
for _, sPath in ipairs(SHoboJob.Config.RotSounds) do util.PrecacheSound(sPath) end

-- When a player fart or rot with the SDF Swep, we make the particule and sound
net.Receive("SHoboJob:ActionsSWEP", function(_, pPlayer)
    
    local iAction = net.ReadUInt(4)
    local pPlayerOwner = net.ReadPlayer()

    if not IsValid(pPlayerOwner) then return end

    if iAction == 1 then -- Fart action

        vape_do_pulse(pPlayerOwner, 1, 0, 1, Color(5, 180, 49), pPlayerOwner:GetPos() + Vector(0, 0, 35), true)

        local tFartSounds = SHoboJob.Config.FartSounds
        local iFartSound = math.random(1, #tFartSounds)
        -- EmitSound is engine-precached and 3D-positional: far cheaper than sound.PlayFile,
        -- which re-decodes the file from disk on every call.
        pPlayerOwner:EmitSound(tFartSounds[iFartSound], SHoboJob.Config.SoundLevel, 100, SHoboJob.Config.FartVolume)

    elseif iAction == 2 then -- Rot action

        vape_do_pulse(pPlayerOwner, 1, 0, 5, Color(209, 231, 5))

        local tRotSounds = SHoboJob.Config.RotSounds
        local iRotSound = math.random(1, #tRotSounds)
        pPlayerOwner:EmitSound(tRotSounds[iRotSound], SHoboJob.Config.SoundLevel, 100, SHoboJob.Config.RotVolume)

    elseif iAction == 3 then -- Poop action

        local vecPos = net.ReadVector()

        -- Trace to find the ground position
        local traceData = {}
        traceData.start = vecPos
        traceData.endpos = vecPos - Vector(0, 0, 10000) -- Trace downward
        traceData.filter = nil -- No specific filter
        local traceResult = util.TraceLine(traceData)

        local groundPos = traceResult.HitPos or vecPos

        local ePoopModel = ClientsideModel("models/poo/poo.mdl")
        if not IsValid(ePoopModel) then return end

        ePoopModel:SetPos(groundPos)
        ePoopModel:Spawn()

        timer.Simple(5, function()
            if IsValid(ePoopModel) then ePoopModel:Remove() end
        end)

    end

end)
