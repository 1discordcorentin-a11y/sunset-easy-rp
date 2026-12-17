-- oink.industries
-- lua source: addons/opti_sunset_npcrobbery/lua/sunset_npcrobbery/client/cl_network.lua
-- Registered once at load instead of on every alert
sound.Add({
    name = "snr_alarmsound2",
    channel = CHAN_STREAM,
    volume = SNR.Config.AlarmSoundVolume,
    level = 80,
    pitch = { 95, 110 },
    sound = SNR.Config.PoliceSoundEffect
})

-- When the robbery start, the policemans see the position
net.Receive("SNR:StatusRobbery", function()

    if not IsValid(LocalPlayer()) then return end

    local sEntName = net.ReadString()
    local vecEntPos = net.ReadVector()
    local bBoolean = net.ReadBool()

    if SNR.Config.PoliceTeams[team.GetName(LocalPlayer():Team())] then

        SNR.tRobberys[#SNR.tRobberys + 1] = {
                sNameEnt = sEntName,
             	vecEntPos = vecEntPos,
                bBool = bBoolean
       	}

        if bBoolean then
                
            notification.AddLegacy(("Un braquage viens d'être signaler à %s !"):format(sEntName), NOTIFY_ERROR, 30)

            LocalPlayer():EmitSound("snr_alarmsound2")

            timer.Simple(3, function()
                LocalPlayer():StopSound("snr_alarmsound2")
            end)
       	else
        	SNR.tRobberys = {}
        end

    end

end)

-- When a person enter in a robbery zone
net.Receive("SNR:EnterZone", function()

    if not IsValid(LocalPlayer()) then return end

    local eNPC = net.ReadEntity()
    local bBoolean = net.ReadBool()

    SNR.tRobberysZones[eNPC] = bBoolean

end)
