-- oink.industries
-- lua source: addons/opti_wks_piano/lua/autorun/client/cl_piano_options.lua
--[[
    opti_wks_piano
    cl_piano_options.lua : OPTION VOLUME DU PIANO (menu Options du spawnmenu)

    Ajoute, dans l'onglet "Options" du menu Q, sous la categorie GENERIQUE
    "EasyRP Option", un reglage de VOLUME pour les pianos / instruments.

    C'est exactement la meme valeur que celle reglable sur le panneau 3D2D
    pres du piano : la convar client "gmt_piano_volume" (0-100 %). Le slider
    du menu et le panneau in-game sont donc TOUJOURS synchronises, et la
    sauvegarde (data/volume_piano.txt) est geree par gmt_instrument_base
    (cl_init.lua) via son callback de changement.

    Fichier dans lua/autorun/client/ -> charge et envoye au client
    automatiquement, sans AddCSLuaFile.
]]--

-- Garde-creation avec EXACTEMENT les memes flags que gmt_instrument_base
-- (shouldsave = false : la persistance se fait dans un fichier .txt, pas un .cfg).
-- Ne fait rien si la convar existe deja -> ne casse pas la valeur sauvegardee.
if not ConVarExists("gmt_piano_volume") then
    CreateClientConVar("gmt_piano_volume", "100", false, false,
        "Volume personnel des instruments, de 0 a 100 %.", 0, 100)
end

-- Declare la categorie GENERIQUE "EasyRP Option" (en-tete visible dans l'onglet
-- Options). Chaque addon EasyRP qui ajoute une option la (re)declare : ainsi le
-- piano reste autonome meme si l'addon radio n'est pas installe. AddToolCategory
-- est idempotent (la declarer plusieurs fois ne cree pas de doublon).
hook.Add("AddToolMenuCategories", "Piano_EasyRPOptionCategory", function()
    spawnmenu.AddToolCategory("Options", "EasyRP Option", "EasyRP Option")
end)

-- Enregistrement de l'entree dans l'onglet "Options" du spawnmenu.
hook.Add("PopulateToolMenu", "Piano_OptionsMenu", function()
    spawnmenu.AddToolMenuOption(
        "Options",          -- onglet
        "EasyRP Option",    -- categorie generique (memes que la radio)
        "piano_volume",              -- identifiant unique
        "Piano - Volume",            -- nom affiche
        "", "",
        function(panel)
            panel:ClearControls()

            panel:Help("Reglez le volume des pianos / instruments que les autres " ..
                "jouent autour de vous. C'est un reglage personnel : il n'affecte que VOUS. " ..
                "(Identique au panneau pres du piano.)")

            local slider = panel:NumSlider("Volume des instruments", "gmt_piano_volume", 0, 100, 0)
            if IsValid(slider) then
                slider:SetTooltip("0 % = muet   |   100 % = volume normal")
            end
            panel:ControlHelp("0 % = vous n'entendez plus les pianos joues autour de vous.")

            local reset = panel:Button("Reinitialiser (100 %)")
            if IsValid(reset) then
                reset.DoClick = function()
                    RunConsoleCommand("gmt_piano_volume", "100")
                end
            end
        end
    )
end)

