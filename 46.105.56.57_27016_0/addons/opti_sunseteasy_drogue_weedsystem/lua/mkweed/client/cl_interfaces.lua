-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_weedsystem/lua/mkweed/client/cl_interfaces.lua
-- Show the start menu
function MKWeed:ShowStartMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKWeed.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonStartPanel", 300, 1150, 2965, 420, function() 

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendiquer cette tente", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the main menu
function MKWeed:ShowMainMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    draw.RoundedBox(0, 100, 100, 850, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKWeed:Font3D2D("Bold", 150), 525, 295, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKWeed:Font3D2D("Bold", 150), 1830, 295, MKWeed:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKWeed.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    draw.RoundedBox(0, 100, 900, 3365, 380, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Weed Produite: %s kg"):format(iWeedAmount), MKWeed:Font3D2D("Bold", 160), 3565/2, 1080, MKWeed:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonProduc", 100, 1850, 1645, 420, function()
    
        if eEntity.iMenuId == 9 then return end
        eEntity.iMenuId = 9

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Voir la production", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonResell", 1825, 1850, 1645, 420, function()
    
        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(6, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendre la production", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonShop", 100, 1350, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Accèdez a la boutique", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonLevel", 100, 560, 850, 300, function()
    
        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(5, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Acheter un niveau", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 100), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Shop menu
function MKWeed:ShowShopMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostProduc", 100, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 3 then return end
        eEntity.iMenuId = 3
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de production", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostResell", 100, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 4 then return end
        eEntity.iMenuId = 4
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de revente", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostSpeed", 100, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 5 then return end
        eEntity.iMenuId = 5
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de vitesses", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonSilent", 3365/2 + 120, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 6 then return end
        eEntity.iMenuId = 6
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Machine silencieuse", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonAuto", 3365/2 + 120, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 7 then return end
        eEntity.iMenuId = 7
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Production automatique", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonStock", 3365/2 + 120, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 8 then return end
        eEntity.iMenuId = 8
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Stockage", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    draw.SimpleText("Les achats de boosts sont permanant", MKWeed:Font3D2D("Bold", 180), 3565/2, 1530, MKWeed:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Produc menu
function MKWeed:ShowBoostProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iProducBoost = eEntity:GetBoostProducLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_produc"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iProducBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyProduc", 100, 530, 3365, 420, function() 

        if iProducBoost == tConfig.iMaxLevel then return end
        
        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_produc")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iProducBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iProducBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Resell menu
function MKWeed:ShowBoostResellMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iResellBoost = eEntity:GetBoostResellLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_resell"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iResellBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyResell", 100, 530, 3365, 420, function() 

        if iResellBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_resell")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iResellBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iResellBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Speed menu
function MKWeed:ShowBoostSpeedMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_speed"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iSpeedBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuySpeed", 100, 530, 3365, 420, function() 

        if iSpeedBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_speed")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSpeedBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iSpeedBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Silent menu
function MKWeed:ShowBoostSilentMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iSilentBoost = eEntity:GetBoostSilentLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_silent"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iSilentBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("%s%%"):format((1 - i * tConfig.iBoostPerLevel) * 100), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuySilent", 100, 530, 3365, 420, function() 

        if iSilentBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_silent")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSilentBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (%s%%) - %i SunCoins"):format((1 - (iSilentBoost+1) * tConfig.iBoostPerLevel) * 100, tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost AutoProduc menu
function MKWeed:ShowBoostAutoMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local bAutoProduc = eEntity:GetAutoProduc()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))

    local tConfig = MKWeed.Config.ShopConfig["produc_auto"]
    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyAutoProduc", 100, 100, 3365, 420, function() 

        if bAutoProduc then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("produc_auto")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((bAutoProduc and "Boost achetée" or ("Acheter la production automatique - %i SunCoins"):format(tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 8)
    
    draw.RoundedBox(0, 100, 600, 3365, 1180, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 660, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Stock menu
function MKWeed:ShowBoostStockMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local iStockBoost = eEntity:GetBoostStockLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKWeed:GetColor("blue_bg2"))

    local tConfig = MKWeed.Config.ShopConfig["boost_stock"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKWeed:GetColor((iStockBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKWeed:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonBoostBuyStock", 100, 530, 3365, 420, function() 

        if iStockBoost == tConfig.iMaxLevel then return end

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_stock")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iStockBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iStockBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKWeed:AutoWrapText(tConfig.sDesc, 2900, MKWeed:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKWeed:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKWeed:Font3D2D("Bold", 130), 160, 1080, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

-- Show the produc menu
local iLerpTime = 0
function MKWeed:ShowProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkweed_panel" then return end

    local iLevel, iWeedAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetWeedAmount(), 2)
    local bProducStart = eEntity:GetProducStarted()

    local iMaxStock = MKWeed:CalculateMaxStock(eEntity)

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKWeed:GetColor("blue_bg1"))
    draw.RoundedBox(0, 1747, 600, 40, 1150, color_black)

    draw.RoundedBox(0, 100, 100, 850, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKWeed:Font3D2D("Bold", 150), 525, 295, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKWeed:Font3D2D("Bold", 150), 1830, 295, MKWeed:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKWeed.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    local iStockSeed, iStockSoil, iStockWater, iStockFertilizer = eEntity:GetSeedStock(), eEntity:GetSoilStock(), eEntity:GetWaterStock(), eEntity:GetFertilizerStock()

    draw.RoundedBox(0, 100, 600, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Graines: %i/%i"):format(iStockSeed, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 730, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonSeed", 1430, 640, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(1, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 895, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Terre: %i/%i"):format(iStockSoil, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 1020, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonSoil", 1430, 935, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(2, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1185, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Eau: %i/%i"):format(iStockWater, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 1310, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonWater", 1430, 1225, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(3, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1475, 1550, 260, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Engrais: %i/%i"):format(iStockFertilizer, iMaxStock), MKWeed:Font3D2D("Bold", 140), 180, 1600, MKWeed:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonFertilizer", 1430, 1515, 180, 180, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(4, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKWeed.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 1885, 600, 1550, 340, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Weed Produite: %s kg"):format(iWeedAmount), MKWeed:Font3D2D("Bold", 150), 2650, 760, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1000, 1550, 340, MKWeed:GetColor("blue_bg2"))
    draw.SimpleText(("Valeur: %s"):format(DarkRP.formatMoney(MKWeed:CalculateValuesWeed(eEntity))), MKWeed:Font3D2D("Bold", 150), 2650, 1160, MKWeed:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1400, 1550, 340, MKWeed:GetColor("blue_bg2"))

    local iCalcProduc = MKWeed:CalculatuteProducTime(eEntity)

    local iElapsed = eEntity:GetProducStarted() and math.max(CurTime() - eEntity:GetProducStartTime(), 0) or 0
    local iFrac = math.Clamp(iElapsed / iCalcProduc, 0, 1)

    local iPercentage = iFrac * 100
    iLerpTime = Lerp(FrameTime() * 2, iLerpTime, iFrac * 1550)

    draw.RoundedBox(0, 1885, 1400, iLerpTime, 340, MKWeed:GetColor("green_bg2"))

    if eEntity:GetProducStarted() then
        draw.SimpleText(("%i%%"):format(iPercentage), MKWeed:Font3D2D("Bold", 150), 2650, 1560, MKWeed:GetColor("white"), 1, 1)
    end

    w3d.Create("DButton", "MKWeed:Tablet:ButtonStartStop", 100, 1850, 1632, 420, function()

        net.Start("MKWeed:ActionsEntity")
            net.WriteUInt(4, 8)
            net.WriteEntity(eEntity)
            net.WriteBool(not bProducStart)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText((bProducStart and "Arrêter la production" or "Lancer la production"), MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKWeed:Tablet:ButtonReturn", 1807, 1850, 1632, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKWeed:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKWeed:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKWeed:GetColor("white"), 1, 1)
    end, false)

end

local tMenuTable = {

    [0] = function(eEntity) MKWeed:ShowStartMenu(eEntity) end,
    [1] = function(eEntity) MKWeed:ShowMainMenu(eEntity) end,
    [2] = function(eEntity) MKWeed:ShowShopMenu(eEntity) end,
    [3] = function(eEntity) MKWeed:ShowBoostProducMenu(eEntity) end,
    [4] = function(eEntity) MKWeed:ShowBoostResellMenu(eEntity) end,
    [5] = function(eEntity) MKWeed:ShowBoostSpeedMenu(eEntity) end,
    [6] = function(eEntity) MKWeed:ShowBoostSilentMenu(eEntity) end,
    [7] = function(eEntity) MKWeed:ShowBoostAutoMenu(eEntity) end,
    [8] = function(eEntity) MKWeed:ShowBoostStockMenu(eEntity) end,
    [9] = function(eEntity) MKWeed:ShowProducMenu(eEntity) end

}

function MKWeed:Show3D2DMenu(iMenuId, eEntity)

    if not isnumber(iMenuId) then return end

    if tMenuTable[iMenuId] then
        tMenuTable[iMenuId](eEntity)
    end

end
