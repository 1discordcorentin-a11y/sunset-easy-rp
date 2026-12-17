-- oink.industries
-- lua source: addons/opti_sunset_echapmenu/lua/sunset_echapmenu/sh_config.lua
SEchap = SEchap or {}
SEchap.Config = SEchap.Config or {}

-- Time before a player can send a suggest
SEchap.Config.SuggestCooldown = 10 * 60

-- Minimun chars to send a suggest
SEchap.Config.MinChars = 10

-- Imgur link of the logo (aussi utilisé par la lib opti_lib_sunsetlibrary/cl_gtamenu)
SEchap.Config.Logo = "https://i.imgur.com/MFNeoVq.png"

-- Buttons configuration
-- L'ordre définit l'affichage : le bouton "ZONE AFK" (kind afk) est rendu en
-- pleine largeur tout en haut, les suivants forment la grille 2 colonnes.
SEchap.Config.Buttons = {

	{
		sText = "ZONE AFK",
		fcCallback = function()
			if CLIENT and sunsetAFK then
				sunsetAFK:GenerateConfirmMenu("Êtes-vous sûr de vouloir passer en mode AFK ?", "En passant en mode AFK, vous pourriez gagner des\nSuncoins boutique et de l'argent !", function()
					SEchap:Close()
					RunConsoleCommand("sunsetAFK_goAFK")
				end)
			end
		end
	},
	{
		sText = "BOUTIQUE INGAME",
		fcCallback = function()
			if CLIENT then
				SEchap:Close()
				-- Ouvre la boutique du script "ashop" (la vraie boutique F1) via sa
				-- concommand serveur, équivalent direct de l'appui sur la touche F1.
				RunConsoleCommand("ashop_menu")
			end
		end
	},
	{
		sText = "BOUTIQUE WEB",
		fcCallback = function()
			if CLIENT then
				gui.OpenURL("https://sunsetgames.fr/boutique-easyrp/")
			end
		end
	},
	{
		sText = "DISCORD",
		fcCallback = function()
			if CLIENT then
				gui.OpenURL("https://discord.gg/mPabjxarMP")
			end
		end
	},
	{
		sText = "MENU PRINCIPAL",
		fcCallback = function()
			if CLIENT then
				SEchap:Close()
				gui.ActivateGameUI()
			end
		end
	},

}


