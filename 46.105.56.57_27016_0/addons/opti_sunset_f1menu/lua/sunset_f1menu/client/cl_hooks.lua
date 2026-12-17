-- oink.industries
-- lua source: addons/opti_sunset_f1menu/lua/sunset_f1menu/client/cl_hooks.lua
SBuy.Notifys = SBuy.Notifys or {}

-- Show the notifications to the localPlayer (haut gauche, sous le rappel des touches, la plus récente en haut)
hook.Add("DrawOverlay", "SBuy:DrawOverlay", function()

    local iCount = #SBuy.Notifys
    if iCount == 0 then return end

    local iMarginX  = Sunset:RX(SBuy.Config.PosNotifys.iMarginX)
    local iMarginY  = Sunset:RY(SBuy.Config.PosNotifys.iMarginY)
    -- Sous ce qui est déjà affiché en haut à gauche (rappel des touches, radio, cartes de famille) :
    -- Sunset.Epure.Pile donne la première place libre, jamais plus haut que iMarginY
    if Sunset.Epure then iMarginY = math.max(iMarginY, Sunset.Epure.Pile("hg", "notifs", 9, 0)) end
    local iGap      = Sunset:RY(7)
    local iSlide    = Sunset:RX(28)
    local iFrameDt  = FrameTime()
    local fNow      = CurTime()

    -- Pas plus de NotifyMax à l'écran : les plus anciennes partent tout de suite
    local iMax = SBuy.Config.NotifyMax or 6
    for i = 1, iCount - iMax do
        local tNotify = SBuy.Notifys[i]
        if tNotify.iEnd > fNow then tNotify.iEnd = fNow end
    end

    -- Position Y cible de chaque notif (la plus récente en haut, les autres dessous)
    local iStackY = iMarginY
    for i = iCount, 1, -1 do
        local tNotify = SBuy.Notifys[i]
        tNotify.iTargetY = iStackY
        iStackY = iStackY + tNotify.h + iGap
    end

    for i = iCount, 1, -1 do

        local tNotify = SBuy.Notifys[i]
        if not tNotify then continue end

        local bExpired = fNow >= tNotify.iEnd

        -- Arrivée par la gauche + fondu (0 = invisible, 1 = en place)
        tNotify.iAnim = Lerp(math.min(1, iFrameDt * 9), tNotify.iAnim, bExpired and 0 or 1)
        -- Empilement vertical lissé
        tNotify.iY = tNotify.iY and Lerp(math.min(1, iFrameDt * 14), tNotify.iY, tNotify.iTargetY) or tNotify.iTargetY

        local iAnim = math.Clamp(tNotify.iAnim, 0, 1)

        SBuy:DrawNotify(tNotify, iMarginX - (1 - iAnim) * iSlide, tNotify.iY, iAnim)

        -- Retrait une fois expirée et effacée
        if bExpired and tNotify.iAnim <= 0.02 then
            table.remove(SBuy.Notifys, i)
        end

    end

end)

