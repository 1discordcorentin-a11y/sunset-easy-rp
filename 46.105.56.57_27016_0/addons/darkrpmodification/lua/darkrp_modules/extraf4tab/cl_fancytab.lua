-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/extraf4tab/cl_fancytab.lua
--[[---------------------------------------------------------------------------
Module d'exemple : ajouter un onglet au menu F4.
---------------------------------------------------------------------------]]

if true then return end -- SUPPRIMEZ CETTE LIGNE POUR ACTIVER CE MODULE

local url = "https://darkrp.miraheze.org/wiki/Main_Page"
local tabName = "Accueil"

local function createF4MenuTab()
    -- DarkRP.switchTabOrder(2, 3) -- Retirez le "--" de cette ligne pour placer le troisième onglet à gauche du deuxième !
    -- DarkRP.removeF4MenuTab("Munitions") -- Retirez le "--" de cette ligne pour supprimer l'onglet des munitions !

    local webPage = vgui.Create("F1HTML")
    webPage:OpenURL(url)
    DarkRP.addF4MenuTab(tabName, webPage)
end
hook.Add("F4MenuTabs", "MyCustomF4MenuTab", createF4MenuTab)

