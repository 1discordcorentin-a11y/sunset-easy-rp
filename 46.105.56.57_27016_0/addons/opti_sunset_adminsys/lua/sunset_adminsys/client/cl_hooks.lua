-- oink.industries
-- lua source: addons/opti_sunset_adminsys/lua/sunset_adminsys/client/cl_hooks.lua
-- Avertissement en haut de l'écran quand le staff est AFK en staffmod.
-- Cartouche bleu nuit + titre orange en majuscules, comme le reste du HUD Sunset.
local cWarnBg = Color(19, 21, 29, 235)
-- Haut de la zone libre sous la barre d'infos du HUD (elle grandit quand une
-- annonce s'ouvre). HUD caché : bas habituel de la barre (14 + 34 x 1,5).
local function HUDTop()
    if SHUD and SHUD.iInfosBottom and RealTime() - (SHUD.fInfosBottomT or 0) < 0.5 then
        return SHUD.iInfosBottom
    end
    return Sunset:RY(65)
end

function SAdmin:DrawAdminModAFKWarning()

    local fTitle = Sunset:CreateFont("Bold", 30)
    local fSub = Sunset:CreateFont("Medium", 24)

    local sTitle = "ATTENTION : NE RESTEZ PAS AFK EN STAFFMOD"
    local iAFK = math.max(0, CurTime() - LocalPlayer():GetAdminModAFKSince())
    local sSub = ("AFK depuis %s, vos suncoins staff sont gelés. Bougez pour reprendre."):format(Sunset:SecondsToTime(math.floor(iAFK)))

    surface.SetFont(fTitle)
    local iTitleW, iTitleH = surface.GetTextSize(sTitle)
    surface.SetFont(fSub)
    local iSubW, iSubH = surface.GetTextSize(sSub)

    local iPadX, iPadY, iGap = Sunset:RX(28), Sunset:RY(12), Sunset:RY(4)
    local iW = math.max(iTitleW, iSubW) + iPadX * 2
    local iH = iTitleH + iSubH + iGap + iPadY * 2
    local x, y = (Sunset.ScrW - iW) / 2, HUDTop() + Sunset:RY(72)

    draw.RoundedBox(8, x, y, iW, iH, cWarnBg)

    -- Le titre pulse doucement pour attirer l'oeil sans clignoter
    local cOrange = Sunset:GetColor("orange_bg1")
    local iAlpha = 175 + 80 * math.abs(math.sin(CurTime() * 2))
    draw.SimpleText(sTitle, fTitle, Sunset.ScrW / 2, y + iPadY, Color(cOrange.r, cOrange.g, cOrange.b, iAlpha), 1, 0)
    draw.SimpleText(sSub, fSub, Sunset.ScrW / 2, y + iPadY + iTitleH + iGap, Sunset:GetColor("white"), 1, 0)

end

-- Hook à part : l'avertissement s'affiche même si le HUD du staffmod est
-- désactivé dans la config (le hook principal sort tôt dans ce cas).
hook.Add("HUDPaint", "SAdmin:HUDPaint:AFKWarning", function()
    if not LocalPlayer():IsAdminModAFK() then return end
    SAdmin:DrawAdminModAFKWarning()
end)

-- Noms, ID et vie des joueurs proches à travers les murs (wallhack du staff).
-- Sorti du hook le 14/12/2026 : un superadmin peut aussi l'allumer hors
-- staffmod depuis le F7 (SAdmin.GlobalVars.bShowNamesHS, coupé par défaut).
local function DrawStaffNames()

    local tDistanceConfig = SAdmin.Config.DistanceConfig["PlayerHUD"]

    -- Draw the player's name
    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if p == LocalPlayer() then continue end

        local vecPos = p:GetShootPos()
        if p:GetPos():DistToSqr(LocalPlayer():GetPos()) > tDistanceConfig.showHUD then continue end

        local bCanSeeId = (p:GetPos():DistToSqr(LocalPlayer():GetPos()) < tDistanceConfig.showId)

        vecPos.z = vecPos.z + 10
        vecPos = vecPos:ToScreen()

        if not vecPos.visible then continue end
        local x, y = vecPos.x + 10, vecPos.y

        local fName = Sunset:CreateFont("Bold", 30)
        local sName = bCanSeeId and ("[%i] %s"):format(p:UserID(), p:Nick()) or p:Nick()
        -- SUNSET PERF 24/09/2026 : SimpleTextOutlined = 10 dessins par texte (x2 avec "NEW")
        -- pour chaque joueur a 4500 u. Ombre portee en 2 dessins, meme lisibilite.
        draw.SimpleText(sName, fName, x + 1, y - 39, color_black, 1, 1)
        local iTextW = draw.SimpleText(sName, fName, x, y - 40, Sunset:GetColor("white"), 1, 1)

        -- Indicateur "NEW" à droite du pseudo : joueurs récents (< NewPlayerTime
        -- de jeu), et TOUJOURS sur les bots pour pouvoir tester sans vrais joueurs.
        -- Temps de jeu lu depuis SAM (sam_get_play_time, networké à tous les clients).
        if SAdmin.Config.EnableNewPlayerTag then
            local bIsNew = p:IsBot()
            if not bIsNew and isfunction(p.sam_get_play_time) then
                bIsNew = p:sam_get_play_time() < SAdmin.Config.NewPlayerTime
            end

            if bIsNew then
                -- SUNSET PERF 24/09/2026 : ombre en 2 dessins au lieu du contour (10 dessins).
                draw.SimpleText("NEW", fName, x + iTextW / 2 + Sunset:RX(8) + 1, y - 39, color_black, 0, 1)
                draw.SimpleText("NEW", fName, x + iTextW / 2 + Sunset:RX(8), y - 40, Sunset:GetColor("blue_bg5"), 0, 1)
            end
        end

        local iNameW = iTextW - 30
        iNameW = math.Clamp(iNameW, 0, 75)

        draw.RoundedBox(0, x - iNameW / 2 - 2, y - 20, iNameW + 4, 10, Sunset:GetColor("black_bg1"))
        draw.RoundedBox(0, x - iNameW / 2, y - 18, iNameW, 6, Sunset:GetColor("gray_bg1"))
        draw.RoundedBox(0, x - iNameW / 2, y - 18, (math.Clamp(p:Health(), 0, 100) / 100) * iNameW, 6, Sunset:GetColor("white"))

    end

end

-- Show the AdminMod HUD
hook.Add("HUDPaint", "SAdmin:HUDPaint", function()
        
    if not LocalPlayer():IsInAdminMod() then
        -- Superadmin hors staffmod : seulement les noms, s'il les a allumés dans le F7
        if SAdmin.GlobalVars.bShowNamesHS and SAdmin.Config.EnableWallhackHUD and LocalPlayer():IsAdminMenuFree() then
            DrawStaffNames()
        end
        return
    end
    if not SAdmin.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

    if not SAdmin.Config.EnableAdminModHUD then return end
    local x, y = SAdmin.Config.HUDPosition["x"], SAdmin.Config.HUDPosition["y"]

    WasiedImgur:GetMaterial(SAdmin.Config.ImgurIcons["sadmin_adminmod"], function(mIcon)

        surface.SetDrawColor(Sunset:GetColor("green_bg2"))
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(Sunset:RX(x), Sunset:RY(y), Sunset:RX(48), Sunset:RY(48), 0)

    end)

    -- SUNSET PERF 24/09/2026 : l'ombre BSHADOWS (copie plein ecran + flou 2 passes + 4 quads
    -- plein ecran A CHAQUE image) est remplacee par un texte decale, comme dans le HUD.
    if not SF5Menu.GlobalVars.bFPSActive then
        draw.SimpleText("STAFFMOD ACTIF", Sunset:CreateFont("Bold", 30), Sunset:RX(x + 40) + 1, Sunset:RY(y) + 2, color_black, 0, 1)
    end
    draw.SimpleText("STAFFMOD ACTIF", Sunset:CreateFont("Bold", 30), Sunset:RX(x + 40), Sunset:RY(y), Sunset:GetColor("white"), 0, 1)

    local bAFK = LocalPlayer():IsAdminModAFK()

    local sOsHour = os.date("%H", os.time())
    if not SAdmin.Config.HoursDontWork[sOsHour] then

        -- Compte à rebours tenu par le serveur (cf. SAdmin:CreateTimerCoins) :
        -- il se fige pendant l'AFK et recule des minutes d'inactivité
        local iLeft = math.max(0, SAdmin.Config.TimeBetweenGive - LocalPlayer():GetNWInt("SAdmin:CoinSecs", 0))

        local sCoins = bAFK and "Suncoins staff gelés : vous êtes AFK"
            or ("Prochains %i suncoins dans %s"):format(SAdmin.Config.AmountWinSuncoins, Sunset:SecondsToTime(iLeft))

        -- Sous la barre du HUD (le compteur de tickets n'est plus affiché)
        local iTop = HUDTop()
        draw.SimpleText(sCoins, Sunset:CreateFont("Medium", 30), Sunset.ScrW / 2, iTop + Sunset:RY(22), Sunset:GetColor(bAFK and "orange_bg1" or "white"), 1, 1)
        draw.SimpleText(("Solde actuel : %s suncoins"):format(Sunset:FormatCoins(LocalPlayer():GetSunCoins())), Sunset:CreateFont("Bold", 30), Sunset.ScrW / 2, iTop + Sunset:RY(50), Sunset:GetColor("white"), 1, 1)

    end

    if SAdmin.Config.EnableWallhackHUD and SAdmin.GlobalVars.bShowNames then
        DrawStaffNames()
    end

end)

-- Remove the sound of foot if the player is in a house
hook.Add("PlayerFootstep", "SAdmin:PlayerFootStep", function(pPlayer)

    if IsValid(LocalPlayer()) and pPlayer == LocalPlayer() then return end

    if IsValid(pPlayer) and pPlayer:IsInAdminMod() then
        return true -- Disable default sound of footstep
    end

end)

-- Remove the PhysgunBeam if the player is on adminmod
hook.Add("DrawPhysgunBeam", "SAdmin:DrawPhysgunBeam", function(pPlayer, pWeapon, bEnabled, pTarget, vHitPos, nBoneIndex, vOffset)

    if IsValid(LocalPlayer()) and pPlayer == LocalPlayer() then return end

    if IsValid(pPlayer) and pPlayer:IsInAdminMod() then
        return false -- Disable default PhysgunBeam
    end

end)
