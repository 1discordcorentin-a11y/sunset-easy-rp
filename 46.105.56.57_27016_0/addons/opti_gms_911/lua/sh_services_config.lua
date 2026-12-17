-- oink.industries
-- lua source: addons/opti_gms_911/lua/sh_services_config.lua
 
 
 
 CONFIG_SERVICES = {}  
   
//Leave plyOnline = 0, as 0 please.   


local function CreateConfig() --VERSION 2.2.1 EDIT CONFIG WITHIN THIS FUNCTION

		CONFIG_SERVICES.Settings = {

			["Police"] = { Teams = {TEAM_POLICE, TEAM_CHIEF}, Description = "Appelle la Police !", icon = "services/siren.png", price = 0, CustomCheck = function(ply) return true end, FailMessage = "You failed the custom check!", plyOnline = 0},
			
			["Secouriste"] = { Teams = {TEAM_MEDIC}, Description = "Appelle un Medecin !", icon = "services/sign.png", price = 0, CustomCheck = function(ply) return true end, FailMessage = "You failed the custom check!", plyOnline = 0},
		
			["Mecanicien"] = { Teams = {TEAM_MECA}, Description = "Appelle un Mécanicien !", icon = "services/heart.png", price = 0, CustomCheck = function(ply) return true end, FailMessage = "You failed the custom check!", plyOnline = 0},
		}
end 

if DCONFIG then 
	hook.Add("DConfigDataLoaded", "CreateServicesConfig", function() //ANY CHANGES REQUIRE  A RESTART
		CreateConfig()		 
	end)
else 
	hook.Add("Initialize", "CreateServicesConfig", function()
		CreateConfig()
	end)

	-- Fallback : si Initialize est déjà passé, on charge la config immédiatement
	timer.Simple(0, function()
		if not istable(CONFIG_SERVICES.Settings) or next(CONFIG_SERVICES.Settings) == nil then
			CreateConfig()
		end
	end)
end 

 
CONFIG_SERVICES.ChatCommand = "!911"
CONFIG_SERVICES.ChatCommand2 = "/911"
CONFIG_SERVICES.MenuTitle = "Sunset | Services" //Title of raffle menu
CONFIG_SERVICES.BackgroundColor = Color(60,60,60,255)
CONFIG_SERVICES.HighlightColor = Color(255,255,255,10)
CONFIG_SERVICES.ThemeColor = Color(108,140,168,255)//Color(69,176,151,255)//Color(84,199,139,255)//Color(0,115,153,255)
CONFIG_SERVICES.CallPanelColor = Color(50,50,50,255)
CONFIG_SERVICES.ImagePanel = Color(45,45,45,255)
CONFIG_SERVICES.MaxDistance = 2000
CONFIG_SERVICES.MinDistance = 600
CONFIG_SERVICES.UseDefaultNotifications = false // Use DarkRP Notifications, replaces the custom notifications with the default darkrp ones
CONFIG_SERVICES.Confirmation = "Votre appel d'urgence a été envoyé."
CONFIG_SERVICES.CallAccepted = " à accepté votre appel d'urgence."
CONFIG_SERVICES.CantAfford = "Vous ne pouvez pas vous offrir un appel d'urgence."
CONFIG_SERVICES.CoolDown = 60 // Time players have to wait between calls
CONFIG_SERVICES.AutoCloseTime = 180 // Time for the accept/decline to disappear.
CONFIG_SERVICES.PopupYPos = 10 // Bottom of screen, increase to make it go higher on the screen.


//CUSTOM CHECK UPDATE:

--["Police"] = { Teams = {TEAM_POLICE, TEAM_MAYOR, TEAM_CHIEF,}, Description = "Call the police!", icon = "services/siren.png", price = 0, CustomCheck = function(ply) return true end, FailMessage = "You failed the custom check!", plyOnline = 0},

--CustomCheck = function(ply) ply refers to the player that is calling
--By default the CustomCheck is set to (return true end) meaning that the custom check is going to return true allowing the player to caller
--However if we did CustomCheck = function(ply) return ply:Health() > 100 end It will check if the player's health is above 100, if is they can call, if not they can't.
--If the player fails to achieve the custom check, a notification will appear notifying the player the FailMessage
--I will not provide any support for custom CustomChecks, it follows the same format as DarkRP's custom check for jobs, look at that for examples.
