-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/players/sync_datas/client/cl_openui.lua
-- Ancien menu Lua (AShop_Main) au lieu du skin DHTML SunsetShop :
--   - convar "ashop_old_menu 1"
--   - ou client 32 bits : le DHTML plein écran (et son préchargement caché
--     gardé toute la session) épuise la mémoire du jeu -> crash (cf. SunsetUI)
function ashop.UseOldMenu()
    local cvOld = GetConVar("ashop_old_menu")
    if cvOld and cvOld:GetBool() then return true end
    if SunsetUI and SunsetUI.UseLua then return SunsetUI.UseLua() end
    return not (jit and jit.arch == "x64")
end

net.Receive('ashop_readMissingItemsUI', function()
    local bAny = false

    while(net.ReadBool()) do
        local itemData = ashop.Network.R_ItemData()
        ashop.items[itemData.id] = itemData
        bAny = true
    end

    -- Nouveaux items au catalogue : le cache JSON du menu est périmé, et le
    -- menu ouvert se met à jour
    if bAny and SunsetShop then
        SunsetShop:InvalidateCatalog()
        if SunsetShop:IsOpen() then SunsetShop:QueueRefresh() end
    end
end)

net.Receive('ashop_openUI', function()

    LocalPlayer().ashop_data = LocalPlayer().ashop_data or {items = {}}
    local plyItems = LocalPlayer().ashop_data.items

    local iNew = 0
    while(net.ReadBool()) do
        local itemData = ashop.Network.R_PlyItem()
        plyItems[itemData.id] = itemData
        iNew = iNew + 1
    end

    -- Préchargement silencieux envoyé par le serveur après le join
    -- (sv_openui.lua) : on range les données sans rien ouvrir, et on en
    -- profite pour préparer le menu caché -> même le premier F1 est instantané.
    -- (Un serveur sans ce bit renvoie false : comportement d'origine.)
    if net.ReadBool() then
        timer.Simple(2, function()
            if SunsetShop then SunsetShop:PrewarmMenu() end
        end)
        return
    end

    if ashop.UseOldMenu() then
        ashop.menu = vgui.Create("AShop_Main")
        -- Avertissement "menu 32 bits" (kit SunsetUI) quand c'est le 32 bits qui l'impose
        if SunsetUI and SunsetUI.UseLua() and SunsetUI.Notice32 then SunsetUI.Notice32(ashop.menu) end
        return
    end

    -- Si le menu est déjà ouvert (ouverture client instantanée ci-dessous),
    -- la réponse serveur ne sert qu'à apporter des items possédés inconnus :
    -- s'il n'y en a aucun, rien à rafraîchir.
    if SunsetShop:IsOpen() then
        if iNew > 0 then SunsetShop:QueueRefresh() end
        return
    end

    SunsetShop:OpenMenu()
end)

CreateClientConVar("ashop_old_menu", "0", true, false, "Use the old AShop menu")

-- Ouverture INSTANTANÉE côté client: le hook serveur PlayerButtonDown ouvre via
-- un aller-retour réseau (latence). Comme toutes les données sont déjà
-- synchronisées au join, on ouvre tout de suite côté client; le serveur
-- continue son flux normal (marque inMenus + renvoie les items à jour) et la
-- réponse rafraîchit simplement le menu déjà ouvert.
hook.Add("PlayerButtonDown", "SunsetShop_InstantOpen", function(ply, iButton)
    if ply ~= LocalPlayer() then return end
    if iButton ~= (ashop.Config.OpenKey or KEY_F1) then return end
    if ashop.UseOldMenu() then return end -- l'ancien menu garde le flux serveur

    -- Données prêtes ? (sync au join) sinon on laisse le flux serveur gérer
    if not istable(ashop.render) or not istable(ashop.rarity) or not istable(ashop.items) then return end
    if not istable((LocalPlayer().ashop_data or {}).items) then return end

    -- Déjà ouvert (ou en cours de fermeture): ne pas ré-ouvrir, le Think gère la touche.
    -- (Le menu caché entre deux ouvertures, lui, n'est pas « ouvert ».)
    if not SunsetShop or SunsetShop:IsOpen() then return end

    -- Pas en train de taper dans un champ (chat, etc.). Un panel caché qui
    -- garderait le focus (le menu lui-même) ne compte pas.
    local vFocus = vgui.GetKeyboardFocus()
    if IsValid(vFocus) and vFocus:IsVisible() then return end

    SunsetShop:OpenMenu()
end)

