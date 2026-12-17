-- oink.industries
-- lua source: addons/sunseteasy_marketplace/lua/sunseteasy_marketplace/sh_util.lua
--[[
    SunsetEasyRP - Marketplace
    Helpers partages
]]--

Marketplace = Marketplace or {}

-- Catalogue complet = produits de base + import auto des packages SBuy.
-- Construit cote serveur (SBuy est server-only) ; le client recoit la liste
-- toute prete dans le payload du menu.
function Marketplace.BuildCatalog()
    local t = {}
    for _, p in ipairs(Marketplace.Config.Products or {}) do
        t[#t + 1] = p
    end

    if SERVER and Marketplace.Config.AutoImportSBuyPackages
        and SBuy and SBuy.Config and istable(SBuy.Config.ListPackages) then
        for id, pkg in pairs(SBuy.Config.ListPackages) do
            if pkg.bEnabled ~= false then
                t[#t + 1] = {
                    id       = "pkg_" .. id,
                    name     = pkg.sName or ("Package " .. id),
                    desc     = "Package boutique",
                    icon     = "ticket",
                    category = Marketplace.Config.PackageCategories[id]
                        or Marketplace.Config.DefaultPackageCategory or "avantages",
                    delivery = "sbuy_package",
                    param    = id,
                    coinCost = tonumber(pkg.iPrice) or 0,
                }
            end
        end
    end

    Marketplace._catalog = t
    return t
end

-- Retourne le catalogue (construit une fois, mis en cache).
function Marketplace.GetCatalog()
    return Marketplace._catalog or Marketplace.BuildCatalog()
end

-- Retourne la table produit par son id (ou nil).
function Marketplace.GetProduct(sId)
    for _, p in ipairs(Marketplace.GetCatalog()) do
        if p.id == sId then return p end
    end
    return nil
end

-- Prix en sunCoins paye par le preneur pour honorer une demande sur ce produit.
function Marketplace.CoinPrice(prod)
    if not prod then return 0 end
    return math.floor(tonumber(prod.coinCost) or 0)
end

-- Nombre de sunCoins livres au demandeur (produits "sbuy_coins").
function Marketplace.CoinAmount(prod)
    if not prod then return 0 end
    return math.floor(tonumber(prod.amount) or tonumber(prod.coinCost) or 0)
end

-- Prix valide : entier fini borne par MinPrice/MaxPrice. Renvoie nil si invalide.
-- /!\ net.ReadDouble peut livrer NaN / +-Inf via un message forge, et math.Clamp
-- ne neutralise PAS NaN (toute comparaison avec NaN est fausse) -> on rejette
-- explicitement avant tout calcul (sinon addMoney(-NaN) corromprait l'argent).
function Marketplace.SanitizePrice(iPrice)
    iPrice = tonumber(iPrice)
    if not iPrice then return nil end
    if iPrice ~= iPrice then return nil end                 -- NaN
    if iPrice == math.huge or iPrice == -math.huge then return nil end -- +-Inf
    iPrice = math.floor(iPrice)
    return math.Clamp(iPrice, Marketplace.Config.MinPrice or 1, Marketplace.Config.MaxPrice or 1e9)
end

if SERVER then
    -- Construit le catalogue une fois SBuy charge (import des packages).
    hook.Add("Initialize", "Marketplace:BuildCatalog", function()
        timer.Simple(1, function() Marketplace.BuildCatalog() end)
    end)

    -- Un joueur peut-il administrer (annuler) n'importe quelle demande ?
    function Marketplace.IsAdmin(ply)
        if not IsValid(ply) then return false end
        if ply:IsSuperAdmin() then return true end
        return Marketplace.Config.AdminRanks[ply:GetUserGroup()] == true
    end

    -- Un joueur peut-il PAYER en Suncoins pour honorer une demande ?
    -- Le staff gagne des Suncoins gratuitement : on l'empeche de les blanchir
    -- en argent DarkRP. Le superadmin reste autorise. (cf. C.BuyBlockedRanks)
    function Marketplace.CanBuy(ply)
        if not IsValid(ply) then return false end
        if ply:IsSuperAdmin() then return true end          -- owner : toujours autorise
        if ply:IsAdmin() then return false end              -- staff admin-flag : bloque
        if Marketplace.Config.BuyBlockedRanks[ply:GetUserGroup()] then return false end
        return true
    end

    -- Notification standardisee (DarkRP, fallback ChatPrint).
    function Marketplace.Notify(ply, iType, sMsg)
        if not IsValid(ply) then return end
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, iType or 0, 6, sMsg)
        else
            ply:ChatPrint(sMsg)
        end
    end
end

