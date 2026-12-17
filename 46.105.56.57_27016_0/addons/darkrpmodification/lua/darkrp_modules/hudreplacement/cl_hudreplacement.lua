-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/hudreplacement/cl_hudreplacement.lua
--[[---------------------------------------------------------------------------
Quels éléments du HUD par défaut faut-il masquer ?
---------------------------------------------------------------------------]]

local hideHUDElements = {
    -- Si DarkRP_HUD est à true, TOUT le HUD de DarkRP est désactivé : la barre de vie et le reste,
    -- mais aussi l'agenda, les icônes du chat vocal, le texte du couvre-feu, le texte « arrêté » et les noms au-dessus des joueurs
    ["DarkRP_HUD"] = false,

    -- DarkRP_EntityDisplay est le texte affiché au-dessus d'un joueur quand on le regarde.
    -- Il affiche aussi les informations des portes et des véhicules
    ["DarkRP_EntityDisplay"] = false,

    -- C'est sans doute le premier que vous voudrez remplacer
    -- DarkRP_LocalPlayerHUD est le HUD par défaut en bas à gauche de l'écran
    -- Il affiche votre vie, votre métier, votre salaire et votre portefeuille, mais PAS la faim (si hungermod est activé)
    ["DarkRP_LocalPlayerHUD"] = false,

    -- Si hungermod est activé, une barre de faim s'affiche dans DarkRP_LocalPlayerHUD
    -- Elle n'est pas masquée avec DarkRP_LocalPlayerHUD : il faut aussi désactiver DarkRP_Hungermod
    ["DarkRP_Hungermod"] = false,

    -- Affichage de l'agenda DarkRP
    ["DarkRP_Agenda"] = false,

    -- Informations du couvre-feu à l'écran
    ["DarkRP_LockdownHUD"] = false,

    -- Affichage « arrêté »
    ["DarkRP_ArrestedHUD"] = false,

    -- Liste des joueurs qui vous entendent, quand vous ouvrez le chat ou parlez au micro
    ["DarkRP_ChatReceivers"] = false,

    -- Liste des morts (kill feed) affichée en haut à droite. Élément moteur GMod,
    -- pas DarkRP. Mis à true pour le masquer.
    ["CHudDeathNotice"] = true,
}

-- Voici le code qui empêche réellement l'affichage.
hook.Add("HUDShouldDraw", "HideDefaultDarkRPHud", function(name)
    if hideHUDElements[name] then return false end
end)

if true then return end -- SUPPRIMEZ CETTE LIGNE POUR ACTIVER LE HUD PERSONNALISÉ CI-DESSOUS

--[[---------------------------------------------------------------------------
Le HUD personnalisé
n'affiche que la vie
---------------------------------------------------------------------------]]
local Health = 0
local function hudPaint()
    local x, y = 30, ScrH() - 20
    local localplayer = LocalPlayer()
    Health = math.min(100, (Health == localplayer:Health() and Health) or Lerp(0.1, Health, localplayer:Health()))

    local DrawHealth = math.Min(Health / GAMEMODE.Config.startinghealth, 1)
    local Border = math.Min(6, math.pow(2, math.Round(3 * DrawHealth)))
    draw.RoundedBox(Border, x + 4, y - 30, 200 - 8, 20, Color(0,0,0,200))
    draw.RoundedBox(Border, x + 5, y - 29, (200 - 9) * DrawHealth, 18, Color(140,0,0,180))

    draw.DrawText(math.Max(0, math.Round(localplayer:Health())), "DarkRPHUD2", x + 4 + (200 - 8) / 2, y - 32, Color(255, 255, 255, 200), 1)

    -- Armure
    local armor = localplayer:Armor()
    if armor ~= 0 then
        draw.RoundedBox(2, x + 4, y - 15, (200 - 8) * armor / 100, 5, Color(0, 0, 255, 255))
    end
end
hook.Add("HUDPaint", "DarkRP_Mod_HUDPaint", hudPaint)

