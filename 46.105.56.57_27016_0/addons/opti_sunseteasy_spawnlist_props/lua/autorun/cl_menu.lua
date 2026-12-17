-- oink.industries
-- lua source: addons/opti_sunseteasy_spawnlist_props/lua/autorun/cl_menu.lua
-- Menu purement client : aucune raison de l'executer cote serveur.
if SERVER then return end

hook.Add("InitPostEntity", "KAT_PROPTABS_Load", function()
    -- En temps normal sh_config.lua (autorun) est deja charge avant ce hook.
    -- On ne fait l'include qu'en secours, sans rebuild de la table si elle existe deja.
    if not (KAT_PROPTABS and KAT_PROPTABS.sections) then
        include("autorun/sh_config.lua")
    end

    if not spawnmenu then
        RunConsoleCommand("spawnmenu_reload")
        return
    end

    spawnmenu.AddCreationTab(KAT_PROPTABS.tabName, function()
        local panel = vgui.Create("SpawnmenuContentPanel")
        local tree = panel.ContentNavBar.Tree

        local searchEntry = vgui.Create("DTextEntry", panel)
        searchEntry:Dock(TOP)
        searchEntry:SetPlaceholderText("Search props...")
        searchEntry:SetUpdateOnType(true)

        for sectionName, data in SortedPairs(KAT_PROPTABS.sections or {}) do
            local icon16 = data.icon or "icon16/box.png"

            -- Pre-calcul UNE seule fois par categorie : nom affiche + nom en minuscule
            -- pour la recherche. Evite les :match() / :lower() repetes sur des centaines
            -- de props a chaque frappe. Mis en cache sur la table (persiste entre ouvertures).
            local entries = data._entries
            if not entries then
                entries = {}
                local props = data.props or {}
                for i = 1, #props do
                    local model = props[i]
                    local propName = model:match("^.+/(.+)%.mdl$") or model
                    entries[i] = {
                        model = model,
                        nicename = propName,
                        search = propName:lower(),
                    }
                end
                data._entries = entries
            end

            local node = tree:AddNode(sectionName, icon16)

            node.DoClick = function(self)
                if self.PropPanel and IsValid(self.PropPanel) then
                    self.PropPanel:Remove()
                    self.PropPanel = nil
                end

                self.PropPanel = vgui.Create("ContentContainer", panel)
                self.PropPanel:SetVisible(false)
                self.PropPanel:SetTriggerSpawnlistChange(false)

                local function PopulateProps()
                    if not IsValid(self.PropPanel) then return end
                    self.PropPanel:Clear()
                    local searchText = searchEntry:GetValue():lower()

                    -- Liste filtree d'abord (operation legere : juste un string.find).
                    local toShow = {}
                    for i = 1, #entries do
                        local entry = entries[i]
                        if searchText == "" or string.find(entry.search, searchText, 1, true) then
                            toShow[#toShow + 1] = entry
                        end
                    end

                    -- On affiche le panel (vide) immediatement : pas d'attente perceptible.
                    panel:SwitchPanel(self.PropPanel)

                    -- Chargement progressif : on cree les icones par petits lots, UN lot
                    -- par frame, au lieu de generer des centaines de render targets 3D d'un
                    -- coup. Evite le gros freeze (et le risque de crash) a l'ouverture d'une
                    -- categorie. Le timer porte un nom fixe : le recreer (changement de
                    -- categorie ou de recherche) annule automatiquement le chargement en cours.
                    local propPanel = self.PropPanel
                    local index = 1
                    local batch = KAT_PROPTABS.loadBatch or 25

                    timer.Create("KAT_PROPTABS_LazyLoad", 0, 0, function()
                        if not IsValid(propPanel) then
                            timer.Remove("KAT_PROPTABS_LazyLoad")
                            return
                        end

                        for _ = 1, batch do
                            if index > #toShow then
                                timer.Remove("KAT_PROPTABS_LazyLoad")
                                return
                            end

                            local entry = toShow[index]
                            spawnmenu.CreateContentIcon("model", propPanel, {
                                nicename = entry.nicename,
                                model = entry.model,
                                admin = 0
                            })
                            index = index + 1
                        end
                    end)
                end

                -- Debounce : on attend 0.15s apres la derniere touche avant de
                -- reconstruire la liste, au lieu de recreer des centaines d'icones 3D
                -- (rendues en render target) a CHAQUE caractere tape.
                searchEntry.OnValueChange = function()
                    timer.Create("KAT_PROPTABS_Search", 0.15, 1, function()
                        if IsValid(self.PropPanel) then
                            PopulateProps()
                        end
                    end)
                end

                PopulateProps()
            end
        end

        local firstNode = tree:Root():GetChildNode(0)
        if IsValid(firstNode) then
            firstNode:InternalDoClick()
        end

        return panel
    end, KAT_PROPTABS.tabIcon or "icon16/box.png", 0)
end)

