-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_methsystem/lua/mkmeth/client/cl_interfaces.lua
-- Show the start menu
function MKMeth:ShowStartMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKMeth.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonStartPanel", 300, 1150, 2965, 420, function() 

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendiquer cette tente", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the main menu
function MKMeth:ShowMainMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    draw.RoundedBox(0, 100, 100, 850, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKMeth:Font3D2D("Bold", 150), 525, 295, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKMeth:Font3D2D("Bold", 150), 1830, 295, MKMeth:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKMeth.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    draw.RoundedBox(0, 100, 900, 3365, 380, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Meth Produite: %s kg"):format(iMethAmount), MKMeth:Font3D2D("Bold", 160), 3565/2, 1080, MKMeth:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonProduc", 100, 1850, 1645, 420, function()
    
        if eEntity.iMenuId == 9 then return end
        eEntity.iMenuId = 9

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Voir la production", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonResell", 1825, 1850, 1645, 420, function()
    
        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(6, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendre la production", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonShop", 100, 1350, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Accèdez a la boutique", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonLevel", 100, 560, 850, 300, function()
    
        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(5, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Acheter un niveau", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 100), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Shop menu
function MKMeth:ShowShopMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostProduc", 100, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 3 then return end
        eEntity.iMenuId = 3
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de production", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostResell", 100, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 4 then return end
        eEntity.iMenuId = 4
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de revente", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostSpeed", 100, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 5 then return end
        eEntity.iMenuId = 5
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de vitesses", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonSilent", 3365/2 + 120, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 6 then return end
        eEntity.iMenuId = 6
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Machine silencieuse", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonAuto", 3365/2 + 120, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 7 then return end
        eEntity.iMenuId = 7
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Production automatique", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonStock", 3365/2 + 120, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 8 then return end
        eEntity.iMenuId = 8
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Stockage", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    draw.SimpleText("Les achats de boosts sont permanant", MKMeth:Font3D2D("Bold", 180), 3565/2, 1530, MKMeth:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Produc menu
function MKMeth:ShowBoostProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iProducBoost = eEntity:GetBoostProducLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_produc"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iProducBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyProduc", 100, 530, 3365, 420, function() 

        if iProducBoost == tConfig.iMaxLevel then return end
        
        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_produc")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iProducBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iProducBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Resell menu
function MKMeth:ShowBoostResellMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iResellBoost = eEntity:GetBoostResellLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_resell"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iResellBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyResell", 100, 530, 3365, 420, function() 

        if iResellBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_resell")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iResellBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iResellBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Speed menu
function MKMeth:ShowBoostSpeedMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_speed"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iSpeedBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuySpeed", 100, 530, 3365, 420, function() 

        if iSpeedBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_speed")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSpeedBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iSpeedBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Silent menu
function MKMeth:ShowBoostSilentMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iSilentBoost = eEntity:GetBoostSilentLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_silent"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iSilentBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("%s%%"):format((1 - i * tConfig.iBoostPerLevel) * 100), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuySilent", 100, 530, 3365, 420, function() 

        if iSilentBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_silent")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSilentBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (%s%%) - %i SunCoins"):format((1 - (iSilentBoost+1) * tConfig.iBoostPerLevel) * 100, tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost AutoProduc menu
function MKMeth:ShowBoostAutoMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local bAutoProduc = eEntity:GetAutoProduc()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    local tConfig = MKMeth.Config.ShopConfig["produc_auto"]
    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyAutoProduc", 100, 100, 3365, 420, function() 

        if bAutoProduc then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("produc_auto")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((bAutoProduc and "Boost achetée" or ("Acheter la production automatique - %i SunCoins"):format(tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 8)
    
    draw.RoundedBox(0, 100, 600, 3365, 1180, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 660, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Stock menu
function MKMeth:ShowBoostStockMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iStockBoost = eEntity:GetBoostStockLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_stock"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iStockBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyStock", 100, 530, 3365, 420, function() 

        if iStockBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_stock")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iStockBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iStockBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the produc menu
local iLerpTime = 0
function MKMeth:ShowProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local bProducStart = eEntity:GetProducStarted()

    local iMaxStock = MKMeth:CalculateMaxStock(eEntity)

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 1747, 600, 40, 1150, color_black)

    draw.RoundedBox(0, 100, 100, 850, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKMeth:Font3D2D("Bold", 150), 525, 295, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKMeth:Font3D2D("Bold", 150), 1830, 295, MKMeth:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKMeth.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    local iStockSeed, iStockSoil, iStockWater, iStockFertilizer = eEntity:GetSeedStock(), eEntity:GetSoilStock(), eEntity:GetWaterStock(), eEntity:GetFertilizerStock()

    draw.RoundedBox(0, 100, 600, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Ammoniac: %i/%i"):format(iStockSeed, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 730, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonSeed", 1430, 640, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(1, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 895, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Éphédrine: %i/%i"):format(iStockSoil, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 1020, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonSoil", 1430, 935, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(2, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1185, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Acide: %i/%i"):format(iStockWater, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 1310, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonWater", 1430, 1225, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(3, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1475, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Aluminium: %i/%i"):format(iStockFertilizer, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 1600, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonFertilizer", 1430, 1515, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(4, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 1885, 600, 1550, 340, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Meth Produite: %s kg"):format(iMethAmount), MKMeth:Font3D2D("Bold", 150), 2650, 760, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1000, 1550, 340, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Valeur: %s"):format(DarkRP.formatMoney(MKMeth:CalculateValuesMeth(eEntity))), MKMeth:Font3D2D("Bold", 150), 2650, 1160, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1400, 1550, 340, MKMeth:GetColor("blue_bg2"))

    local iTimeProduc = eEntity:GetTimeProduc()
    local iCalcProduc = MKMeth:CalculatuteProducTime(eEntity)

    local iPercentage = math.Clamp((iTimeProduc / iCalcProduc) * 100, 0, 100)
    iLerpTime = Lerp(FrameTime() * 2, iLerpTime, (iTimeProduc / iCalcProduc) * 1550)

    draw.RoundedBox(0, 1885, 1400, iLerpTime, 340, MKMeth:GetColor("green_bg2"))

    if eEntity:GetProducStarted() then
        draw.SimpleText(("%i%%"):format(iPercentage), MKMeth:Font3D2D("Bold", 150), 2650, 1560, MKMeth:GetColor("white"), 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonStartStop", 100, 1850, 1632, 420, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(4, 8)
            net.WriteEntity(eEntity)
            net.WriteBool(not bProducStart)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText((bProducStart and "Arrêter la production" or "Lancer la production"), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 1807, 1850, 1632, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

local tMenuTable = {

    [0] = function(eEntity) MKMeth:ShowStartMenu(eEntity) end,
    [1] = function(eEntity) MKMeth:ShowMainMenu(eEntity) end,
    [2] = function(eEntity) MKMeth:ShowShopMenu(eEntity) end,
    [3] = function(eEntity) MKMeth:ShowBoostProducMenu(eEntity) end,
    [4] = function(eEntity) MKMeth:ShowBoostResellMenu(eEntity) end,
    [5] = function(eEntity) MKMeth:ShowBoostSpeedMenu(eEntity) end,
    [6] = function(eEntity) MKMeth:ShowBoostSilentMenu(eEntity) end,
    [7] = function(eEntity) MKMeth:ShowBoostAutoMenu(eEntity) end,
    [8] = function(eEntity) MKMeth:ShowBoostStockMenu(eEntity) end,
    [9] = function(eEntity) MKMeth:ShowProducMenu(eEntity) end

}

function MKMeth:Show3D2DMenu(iMenuId, eEntity)

    if not isnumber(iMenuId) then return end

    if tMenuTable[iMenuId] then
        tMenuTable[iMenuId](eEntity)
    end

end
