-- oink.industries
-- lua source: addons/opti_sunseteasy_doorram/lua/sunset_doorram/client/cl_crack_tools.lua
-- Les outils de diagnostic vivent sur le serveur, mais une commande enregistree
-- uniquement la-bas renvoie "Unknown command" dans la console du jeu. On les declare
-- donc aussi ici : elles relaient simplement la demande au serveur, qui verifie le rang.

SDR = SDR or {}

local tTools = {
    ["bkeypads_crack_debug"]  = 1,
    ["bkeypads_crack_state"]  = 2,
    ["bkeypads_crack_unlock"] = 3
}

for sCommand, iTool in pairs(tTools) do
    concommand.Add(sCommand, function(_, __, tArgs)
        -- net.Start echoue si le serveur n'a pas charge sa moitie de l'addon :
        -- autant le dire, plutot que de laisser la commande sans effet
        if not net.Start("SDR:Tools") then
            print("[bKeypads] Le serveur n'a pas charge l'addon (sv_crack_tools.lua). Redemarrage necessaire ?")
            return
        end

        net.WriteUInt(iTool, 3)
        net.WriteString(tArgs[1] or "")
        net.SendToServer()

        print(("[bKeypads] %s : demande envoyee au serveur."):format(sCommand))
    end)
end

