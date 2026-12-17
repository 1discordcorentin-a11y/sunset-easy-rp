-- oink.industries
-- lua source: addons/opti_gms_maire/lua/slawer_mayor/shared/networking.lua
if SERVER then util.AddNetworkString("Slawer.Mayor") end

Slawer.Mayor.NetsList = Slawer.Mayor.NetsList or {}

function Slawer.Mayor:NetReceive(strName, fnCallback)
	Slawer.Mayor.NetsList[strName] = fnCallback
end

function Slawer.Mayor:NetStart(strName, tblToSend, pTo)
	net.Start("Slawer.Mayor")
		net.WriteString(strName)
		net.WriteTable(tblToSend or {})
	if SERVER then
		if pTo then
			net.Send(pTo)
		else
			net.Broadcast()
		end
	else
		net.SendToServer()
	end
end

net.Receive("Slawer.Mayor", function(len, pSender)
	-- net delay
	if SERVER then
		-- Garde anti-DoS : on rejette les messages anormalement gros AVANT toute
		-- désérialisation. 131072 bits = 16 Ko, très au-dessus de tout payload
		-- légitime (le plus gros, UpdateTaxs, fait ~2 Ko sur un gros serveur).
		-- (à monter si vous avez un nombre de jobs vraiment hors-norme)
		if len > 131072 then return end

		pSender.lastMayorNetSent = pSender.lastMayorNetSent or 0
		if pSender.lastMayorNetSent > CurTime() then return end
		pSender.lastMayorNetSent = CurTime() + 0.2
	end

	local strName = net.ReadString()

	-- On vérifie le net AVANT net.ReadTable() : un nom inconnu ne coûte plus
	-- une désérialisation complète de la table.
	local fnCallback = Slawer.Mayor.NetsList[strName]
	if !fnCallback then return end

	local tblToSend = net.ReadTable() or {}

	if SERVER then
		fnCallback(pSender, tblToSend)
	else
		fnCallback(tblToSend)
	end
end)

--[[
	Serverside:

	Slawer.Mayor:NetReceive(string UniqueName, function(player Sender, table Information)
	end)

	Slawer.Mayor:NetStart(string UniqueName, table Parameters, pTo)


	Clientside:

	Slawer.Mayor:NetReceive(string UniqueName, function(table Information)
	end)

	Slawer.Mayor:NetStart(string UniqueName, table Parameters)
]]--
