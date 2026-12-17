-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "Sunset:Library:OnScreenSizeChanged", function()

    Sunset.ScrW = ScrW()
    Sunset.ScrH = ScrH()

    Sunset.tRegistedFonts = {}
    Sunset.tRegisteredDics = {}

    hook.Call("Sunset:Library:OnScreenSizeChanged")

end)

-- Touches gérées par les menus Sunset:GTAMenu (F6, F7)
local tMenuKeys = {
    [KEY_UP] = true, [KEY_DOWN] = true, [KEY_LEFT] = true, [KEY_RIGHT] = true,
    [KEY_ENTER] = true, [KEY_PAD_ENTER] = true, [KEY_BACKSPACE] = true,
}

hook.Add("PlayerButtonDown", "Sunset:Library:PlayerButtonDown", function(pPlayer, iButton)

    if not IsFirstTimePredicted() then return end

    if IsValid(pPlayer) and iButton == KEY_F8 then
        RunConsoleCommand("simple_thirdperson_enable_toggle")
    end

    if not IsValid(Sunset.vGTAMenu) then return end
    if not tMenuKeys[iButton] then return end

    -- Pas pendant qu'on tape dans la console ou dans une case de texte
    -- (recherche de joueur du menu staff)
    if gui.IsConsoleVisible() then return end
    local vFocus = vgui.GetKeyboardFocus()
    if IsValid(vFocus) and vFocus:GetClassName() == "TextEntry" then return end

    local vFrame = Sunset.vGTAMenu

    if iButton == KEY_BACKSPACE then

        -- Pages empilées (OpenPage) : on revient à la page d'avant
        if vFrame.tCurPage then
            return vFrame:Back()
        end

        if vFrame.iSelectedOnglet == 0 then
            return vFrame:CustomRemove()
        end

        if isfunction(vFrame.fcPreviousOnglet) then
            vFrame.fcPreviousOnglet(vFrame)
        end

    elseif iButton == KEY_UP then

        vFrame:MoveSelection(-1)

    elseif iButton == KEY_DOWN then

        vFrame:MoveSelection(1)

    elseif iButton == KEY_LEFT or iButton == KEY_RIGHT then

        local vContentPanel = vFrame.tContentsPanel[vFrame.iSelected]
        if IsValid(vContentPanel) and isfunction(vContentPanel.fcLeftRight) then
            vContentPanel.fcLeftRight(vContentPanel, vFrame, iButton == KEY_RIGHT and 1 or -1)
        end

    elseif iButton == KEY_ENTER or iButton == KEY_PAD_ENTER then

        local vContentPanel = vFrame.tContentsPanel[vFrame.iSelected]
        if not IsValid(vContentPanel) or vContentPanel.bIsCategory then return end

        if isfunction(vContentPanel.fcActionPanel) then

            vContentPanel.fcActionPanel(vContentPanel, vFrame)

            -- Menus à l'ancienne (menu staff) : après une action, Effacer
            -- appelle la page précédente au lieu de fermer
            if not vContentPanel.tRow and IsValid(vFrame) and not vFrame.tCurPage then
                vFrame.iSelectedOnglet = 1
            end

        end

    end

end)

-- Menu ouvert : les flèches, Entrée et Effacer ne font pas bouger le joueur
-- (seulement à l'appui : un relâchement passe toujours, sinon une touche
-- restée enfoncée avant l'ouverture du menu resterait bloquée)
hook.Add("PlayerBindPress", "Sunset:GTAMenu:Touches", function(pPlayer, sBind, bPressed, iCode)
    if not bPressed or not iCode then return end
    if not IsValid(Sunset.vGTAMenu) then return end
    if tMenuKeys[iCode] then return true end
end)

