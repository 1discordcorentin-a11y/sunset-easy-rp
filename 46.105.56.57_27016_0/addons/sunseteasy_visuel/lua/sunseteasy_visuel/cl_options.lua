-- oink.industries
-- lua source: addons/sunseteasy_visuel/lua/sunseteasy_visuel/cl_options.lua
--[[
    Sunset EasyRP - VISUEL
    cl_options.lua : entree dans l'onglet "Options" du spawnmenu (menu Q),
    categorie generique "EasyRP Option" (comme la radio et le piano).

    Le joueur y trouve l'essentiel (couper / doser / ouvrir l'outil) ;
    le reglage fin se fait dans le menu !visuel.
]]--

hook.Add("AddToolMenuCategories", "SunsetVisuel_OptionsCategory", function()
    spawnmenu.AddToolCategory("Options", "EasyRP Option", "EasyRP Option")
end)

hook.Add("PopulateToolMenu", "SunsetVisuel_OptionsMenu", function()
    spawnmenu.AddToolMenuOption(
        "Options",
        "EasyRP Option",
        "sunsetvisuel_filtres",     -- identifiant unique
        "Visuel - Filtres d'image", -- nom affiche
        "", "",
        function(panel)
            panel:ClearControls()

            panel:Help("Filtres d'image du serveur (saturation, bloom, nettete, " ..
                "vignette). Reglage PERSONNEL : il n'affecte que TOI.")

            panel:CheckBox("Activer les filtres visuels", "sunset_visuel_enabled")
            panel:ControlHelp("Decoche pour retrouver le rendu GMod d'origine.")

            local slider = panel:NumSlider("Intensite globale", "sunset_visuel_intensity", 0, 150, 0)
            if IsValid(slider) then
                slider:SetTooltip("0 % = aucun effet   |   100 % = reglage du serveur")
            end

            -- L'outil de reglage complet n'est propose qu'aux superadmin.
            if SunsetVisuel.IsAdmin() then
                local open = panel:Button("Ouvrir l'outil de reglage")
                if IsValid(open) then
                    open.DoClick = function()
                        RunConsoleCommand(SunsetVisuel.Config.ConCommand)
                    end
                end
            end

            local reset = panel:Button("Revenir a la config du serveur")
            if IsValid(reset) then
                reset.DoClick = function()
                    SunsetVisuel.Reset()
                end
            end
        end
    )
end)

