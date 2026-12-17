-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/mkentrep/client/cl_interfaces.lua
-- Show the start menu
function MKEntreP:ShowStartMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonStartPanel", 300, 1150, 2965, 420, function() 

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Lancer mon entreprise", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the start menu
function MKEntreP:ShowChoiceMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    draw.SimpleText("Type d'entreprise pour ce bureau", MKEntreP:Font3D2D("Bold", 200), 3565/2, 1100, MKEntreP:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonLegal", 300, 1350, 2965/2 - 50, 420, function() 

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(7, 8)
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))

        WasiedImgur:GetMaterial("https://i.imgur.com/ilLd68M.png", function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + 200, y + 200, 200, 200, 0)
    
        end)

        draw.SimpleText("Légal", MKEntreP:Font3D2D("Bold", 120), x + w / 2, y + h / 2 - 50, MKEntreP:GetColor("white"), 1, 1)
        draw.SimpleText("Production x1", MKEntreP:Font3D2D("Medium", 110), x + w / 2, y + h / 2 + 50, MKEntreP:GetColor("white"), 1, 1)

    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonIllegal", 300 + 2965/2, 1350, 2965/2 - 50, 420, function() 

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(7, 8)
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
    
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
    
        WasiedImgur:GetMaterial("https://i.imgur.com/6YHOcFR.png", function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + 200, y + 200, 200, 200, 0)
    
        end)

        draw.SimpleText("Illégal", MKEntreP:Font3D2D("Bold", 120), x + w / 2, y + h / 2 - 50, MKEntreP:GetColor("white"), 1, 1)
        draw.SimpleText(("Production x%s"):format(MKEntreP.Config.MultiplicationIllegal), MKEntreP:Font3D2D("Medium", 110), x + w / 2, y + h / 2 + 50, MKEntreP:GetColor("white"), 1, 1)
    
    end, false)

end

-- Show the main menu
function MKEntreP:ShowMainMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount, iTabletChoice = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2), eEntity:GetTabletChoice()
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    draw.RoundedBox(0, 100, 100, 850, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKEntreP:Font3D2D("Bold", 150), 525, 295, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText("Bureau d'employée", MKEntreP:Font3D2D("Bold", 150), 1830, 295, MKEntreP:GetColor("white"), 1, 1)

    draw.SimpleText(eEntity:GetPanelName() or "Maxime", MKEntreP:Font3D2D("Bold", 150), 1830, 695, MKEntreP:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    WasiedImgur:GetMaterial((iTabletChoice == 1 and "https://i.imgur.com/ilLd68M.png" or "https://i.imgur.com/6YHOcFR.png"), function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 620, 200, 200, 0)

    end)

    draw.SimpleText((iTabletChoice == 1 and "Légal" or "Illégal"), MKEntreP:Font3D2D("Bold", 110), 3070, 780, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 100, 900, 3365, 380, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Document produit: %s"):format(iCocaineAmount), MKEntreP:Font3D2D("Bold", 160), 3565/2, 1080, MKEntreP:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonProduc", 100, 1850, 1645, 420, function()
    
        if eEntity.iMenuId == 9 then return end
        eEntity.iMenuId = 9

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "gray_bg1" or "gray_bg2")))
        draw.SimpleText("Voir la production", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonResell", 1825, 1850, 1645, 420, function()
    
        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(6, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg2")))
        draw.SimpleText("Revendre les documents", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonShop", 100, 1350, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg1" or "yellow_bg2")))
        draw.SimpleText("Accèdez a la boutique", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, color_black, 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonLevel", 100, 560, 850, 300, function()
    
        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(5, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Acheter un niveau", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 100), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Shop menu
function MKEntreP:ShowShopMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostProduc", 100, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 3 then return end
        eEntity.iMenuId = 3
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de production", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostResell", 100, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 4 then return end
        eEntity.iMenuId = 4
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de revente", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostSpeed", 100, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 5 then return end
        eEntity.iMenuId = 5
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de vitesses", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonSilent", 3365/2 + 120, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 6 then return end
        eEntity.iMenuId = 6
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Machine silencieuse", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonAuto", 3365/2 + 120, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 7 then return end
        eEntity.iMenuId = 7
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Production automatique", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonStock", 3365/2 + 120, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 8 then return end
        eEntity.iMenuId = 8
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Stockage", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    draw.SimpleText("Les achats de boosts sont permanant", MKEntreP:Font3D2D("Bold", 180), 3565/2, 1530, MKEntreP:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Produc menu
function MKEntreP:ShowBoostProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iProducBoost = eEntity:GetBoostProducLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_produc"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iProducBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyProduc", 100, 530, 3365, 420, function() 

        if iProducBoost == tConfig.iMaxLevel then return end
        
        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_produc")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iProducBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iProducBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Resell menu
function MKEntreP:ShowBoostResellMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iResellBoost = eEntity:GetBoostResellLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_resell"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iResellBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyResell", 100, 530, 3365, 420, function() 

        if iResellBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_resell")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iResellBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iResellBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Speed menu
function MKEntreP:ShowBoostSpeedMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_speed"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iSpeedBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuySpeed", 100, 530, 3365, 420, function() 

        if iSpeedBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_speed")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSpeedBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iSpeedBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Silent menu
function MKEntreP:ShowBoostSilentMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iSilentBoost = eEntity:GetBoostSilentLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_silent"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iSilentBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("%s%%"):format((1 - i * tConfig.iBoostPerLevel) * 100), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuySilent", 100, 530, 3365, 420, function() 

        if iSilentBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_silent")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSilentBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (%s%%) - %i SunCoins"):format((1 - (iSilentBoost+1) * tConfig.iBoostPerLevel) * 100, tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost AutoProduc menu
function MKEntreP:ShowBoostAutoMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local bAutoProduc = eEntity:GetAutoProduc()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    local tConfig = MKEntreP.Config.ShopConfig["produc_auto"]
    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyAutoProduc", 100, 100, 3365, 420, function() 

        if bAutoProduc then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("produc_auto")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((bAutoProduc and "Boost achetée" or ("Acheter la production automatique - %i SunCoins"):format(tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 8)
    
    draw.RoundedBox(0, 100, 600, 3365, 1180, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 660, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Stock menu
function MKEntreP:ShowBoostStockMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iStockBoost = eEntity:GetBoostStockLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_stock"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iStockBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyStock", 100, 530, 3365, 420, function() 

        if iStockBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_stock")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iStockBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iStockBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the produc menu
local iLerpTime = 0
function MKEntreP:ShowProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end
    eEntity.iLerpTime = eEntity.iLerpTime or 0

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local bProducStart = eEntity:GetProducStarted()

    local iMaxStock = MKEntreP:CalculateMaxStock(eEntity)

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 1747, 600, 40, 1150, color_black)

    draw.RoundedBox(0, 100, 100, 850, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKEntreP:Font3D2D("Bold", 150), 525, 295, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText("Bureau d'employée", MKEntreP:Font3D2D("Bold", 150), 1830, 295, MKEntreP:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    local iTabletChoice = eEntity:GetTabletChoice()
    local iStockSeed, iStockSoil, iStockWater, iStockFertilizer = eEntity:GetSeedStock(), eEntity:GetSoilStock(), eEntity:GetWaterStock(), eEntity:GetFertilizerStock()

    draw.RoundedBox(0, 100, 600, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 1), iStockSeed, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 730, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonSeed", 1430, 640, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(1, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 895, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 2), iStockSoil, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 1020, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonSoil", 1430, 935, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(2, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1185, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 3), iStockWater, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 1310, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonWater", 1430, 1225, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(3, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1475, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 4), iStockFertilizer, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 1600, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonFertilizer", 1430, 1515, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(4, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 1885, 600, 1550, 340, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Document produit: %s"):format(iCocaineAmount), MKEntreP:Font3D2D("Bold", 150), 2650, 760, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1000, 1550, 340, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Valeur: %s"):format(DarkRP.formatMoney(math.floor(MKEntreP:CalculateValuesCocaine(eEntity)))), MKEntreP:Font3D2D("Bold", 150), 2650, 1160, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1400, 1550, 340, MKEntreP:GetColor("blue_bg2"))

    local iTimeProduc = eEntity:GetTimeProduc()
    local iCalcProduc = MKEntreP:CalculatuteProducTime(eEntity)

    local iPercentage = math.Clamp((iTimeProduc / iCalcProduc) * 100, 0, 100)
    eEntity.iLerpTime = Lerp(FrameTime() * 2, eEntity.iLerpTime, (iTimeProduc / iCalcProduc) * 1550)

    draw.RoundedBox(0, 1885, 1400, eEntity.iLerpTime, 340, MKEntreP:GetColor("green_bg2"))

    if eEntity:GetProducStarted() then
        draw.SimpleText(("%i%%"):format(iPercentage), MKEntreP:Font3D2D("Bold", 150), 2650, 1560, MKEntreP:GetColor("white"), 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonStartStop", 100, 1850, 1632, 420, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(4, 8)
            net.WriteEntity(eEntity)
            net.WriteBool(not bProducStart)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg2")))
        draw.SimpleText((bProducStart and "Arrêter la production" or "Lancer la production"), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 1807, 1850, 1632, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

local tMenuTable = {

    [-1] = function(eEntity) MKEntreP:ShowChoiceMenu(eEntity) end,
    [0] = function(eEntity) MKEntreP:ShowStartMenu(eEntity) end,
    [1] = function(eEntity) MKEntreP:ShowMainMenu(eEntity) end,
    [2] = function(eEntity) MKEntreP:ShowShopMenu(eEntity) end,
    [3] = function(eEntity) MKEntreP:ShowBoostProducMenu(eEntity) end,
    [4] = function(eEntity) MKEntreP:ShowBoostResellMenu(eEntity) end,
    [5] = function(eEntity) MKEntreP:ShowBoostSpeedMenu(eEntity) end,
    [6] = function(eEntity) MKEntreP:ShowBoostSilentMenu(eEntity) end,
    [7] = function(eEntity) MKEntreP:ShowBoostAutoMenu(eEntity) end,
    [8] = function(eEntity) MKEntreP:ShowBoostStockMenu(eEntity) end,
    [9] = function(eEntity) MKEntreP:ShowProducMenu(eEntity) end

}

function MKEntreP:Show3D2DMenu(iMenuId, eEntity)

    if not isnumber(iMenuId) then return end

    if tMenuTable[iMenuId] then
        tMenuTable[iMenuId](eEntity)
    end

end
