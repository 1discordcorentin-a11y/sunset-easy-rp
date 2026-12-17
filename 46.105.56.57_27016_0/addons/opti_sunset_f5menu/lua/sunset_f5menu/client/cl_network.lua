-- oink.industries
-- lua source: addons/opti_sunset_f5menu/lua/sunset_f5menu/client/cl_network.lua
-- Le menu s'ouvre et se ferme côté client (client/cl_hooks.lua).
--
-- Animations du F6 (13/12/2026, voir server/sv_network.lua) : la séquence est
-- jouée par son NOM. Jouer l'activité (ce que fait DarkRP) tirait une danse
-- au hasard du pack workshop Custom Taunt, qui réutilise ACT_GMOD_TAUNT_LAUGH
-- et ACT_GMOD_TAUNT_DANCE pour ses propres danses.

net.Receive("SF5Menu:Anim", function()

    local ply = net.ReadEntity()
    local i = net.ReadUInt(6)
    if not IsValid(ply) then return end

    if i == 0 then
        ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
        return
    end

    local t = SF5Menu.Config.Animations and SF5Menu.Config.Animations[i]
    if not t then return end

    local iSeq = t.sSeq and ply:LookupSequence(t.sSeq) or -1
    if iSeq and iSeq >= 0 then
        ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, iSeq, 0, true)
    elseif t.iAct then
        ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, t.iAct, true)
    end

end)

-- Demande une animation au serveur (0 = arrêter)
function SF5Menu:PlayAnim(i)
    net.Start("SF5Menu:Anim")
        net.WriteUInt(math.Clamp(math.floor(tonumber(i) or 0), 0, 63), 6)
    net.SendToServer()
end

