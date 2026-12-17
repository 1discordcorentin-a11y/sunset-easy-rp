-- oink.industries
-- lua source: addons/opti_sunset_giveaway/lua/sunset_giveaway/client/cl_interfaces.lua
-- Popup d'invitation au giveaway.
-- Carte navy arrondie (haut et bas identiques), titre centré "GIVEAWAY BOUTIQUE",
-- récompense + action "Participer". Ancré en haut à droite (même emplacement que la
-- barre HUD), avec slide-in + fondu. En DarkRP il n'y a pas de curseur souris en jeu : la
-- participation se fait au clavier (SGW.Config.JoinKey, via PlayerButtonDown),
-- comme l'addon calltoaction. Le popup se ferme seul après SGW.Config.PopupTimeout.
function SGW:OpenGiveawayMenu()

    if IsValid(self.vGW) then
        self.vGW:Remove()
    end

    local T = SGW.Theme

    -- Polices mises en cache à l'ouverture (évite le lookup à chaque frame)
    local fHeader = Sunset:CreateFont("Bold", 22)
    local fReward = Sunset:CreateFont("Medium", 17)
    local fBtn    = Sunset:CreateFont("Bold", 16)
    local fKey    = Sunset:CreateFont("Bold", 14)
    local fFoot   = Sunset:CreateFont("Medium", 13)

    local sKey = string.upper(input.GetKeyName(SGW.Config.JoinKey) or "?")

    local w  = Sunset:RX(SGW.Config.HUDWidth)
    local h  = Sunset:RY(170)
    local tx = Sunset:RX(SGW.Config.HUDPosX)
    local ty = Sunset:RY(SGW.Config.HUDPosY)
    local iSlide = Sunset:RX(40) -- décalage de départ du slide-in (depuis la droite)
    local rad = Sunset:RY(14)

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(w, h)
    vFrame:SetPos(tx + iSlide, ty)
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:ShowCloseButton(false)
    vFrame:SetAlpha(0)

    vFrame.Anim    = 0           -- progression d'animation 0→1
    vFrame.Closing = false
    vFrame.Born    = SysTime()   -- pour la barre d'auto-fermeture

    self.vGW = vFrame

    -- Lance la fermeture animée (slide-out + fondu) puis Remove
    function vFrame:StartClose()
        self.Closing = true
    end

    function vFrame:Think()

        local dt = FrameTime()

        if self.Closing then
            self.Anim = math.max(0, self.Anim - dt / 0.18)
            if self.Anim <= 0 then self:Remove() return end
        else
            self.Anim = math.min(1, self.Anim + dt / 0.30)
        end

        local e = 1 - (1 - self.Anim) * (1 - self.Anim) -- easeOutQuad
        self:SetPos(tx + iSlide * (1 - e), ty)
        self:SetAlpha(255 * self.Anim)

    end

    function vFrame:Paint(pw, ph)

        local pad = Sunset:RX(16)

        -- Carte navy arrondie (haut et bas identiques, plus de bandeau orange)
        draw.RoundedBox(rad, 0, 0, pw, ph, T.Stroke)
        draw.RoundedBox(rad, 1, 1, pw - 2, ph - 2, T.Bg)

        -- Titre centré "GIVEAWAY BOUTIQUE" (deux tons : accent + blanc)
        surface.SetFont(fHeader)
        local w1 = surface.GetTextSize("GIVEAWAY ")
        local w2 = surface.GetTextSize("BOUTIQUE")
        local sx = pw / 2 - (w1 + w2) / 2
        draw.SimpleText("GIVEAWAY ", fHeader, sx, Sunset:RY(28), T.AccLeft, 0, 1)
        draw.SimpleText("BOUTIQUE", fHeader, sx + w1, Sunset:RY(28), T.Txt, 0, 1)

        -- Récompense
        draw.SimpleText(("%i suncoins à gagner"):format(SGW.Config.WinAmountSCoins), fReward, pad, Sunset:RY(62), T.Gold, 0, 1)

        -- Pavé d'action : "[ TOUCHE ]  Participer" (dégradé accent)
        local jY = Sunset:RY(82)
        local jH = Sunset:RY(42)
        local jW = pw - pad * 2
        T.Accent(Sunset:RY(10), pad, jY, jW, jH)

        surface.SetFont(fKey)
        local iKeyTextW = surface.GetTextSize(sKey)
        local kW = math.max(Sunset:RX(32), iKeyTextW + Sunset:RX(18))
        local kH = Sunset:RY(26)

        surface.SetFont(fBtn)
        local iLblW = surface.GetTextSize("Participer")

        local iGap   = Sunset:RX(12)
        local iTotal = kW + iGap + iLblW
        local jx     = pad + (jW - iTotal) / 2
        local jcy    = jY + jH / 2

        -- Keycap
        draw.RoundedBox(Sunset:RY(6), jx, jcy - kH / 2, kW, kH, Color(0, 0, 0, 70))
        draw.SimpleText(sKey, fKey, jx + kW / 2, jcy, color_white, 1, 1)
        -- Label
        draw.SimpleText("Participer", fBtn, jx + kW + iGap, jcy, color_white, 0, 1)

        -- Pied : compte à rebours d'auto-fermeture
        local fLeft = math.Clamp(1 - (SysTime() - self.Born) / SGW.Config.PopupTimeout, 0, 1)
        local iLeft = math.ceil(fLeft * SGW.Config.PopupTimeout)

        draw.SimpleText(("Se ferme dans %is"):format(iLeft), fFoot, pad, jY + jH + Sunset:RY(15), T.Muted, 0, 1)

        local barY = jY + jH + Sunset:RY(27)
        local barH = Sunset:RY(4)
        draw.RoundedBox(barH / 2, pad, barY, jW, barH, T.Track)
        T.Accent(barH / 2, pad, barY, math.max(barH, jW * fLeft), barH)

    end

    -- Participation au clavier (pas de curseur en jeu) : écoute la touche
    -- pendant toute la durée du popup, puis se désabonne à sa fermeture.
    local sHookId = "SGW:PopupJoinKey"
    hook.Add("PlayerButtonDown", sHookId, function(_, iButton)

        if not IsValid(vFrame) or vFrame.Closing then return end
        if iButton ~= SGW.Config.JoinKey then return end

        net.Start("SGW:GiveawayJoin", true)
        net.SendToServer()

        surface.PlaySound("garrysmod/ui_click.wav")
        vFrame:StartClose()

    end)

    vFrame.OnRemove = function()
        hook.Remove("PlayerButtonDown", sHookId)
    end

    -- Fermeture automatique si le joueur ne décide pas
    timer.Simple(SGW.Config.PopupTimeout, function()
        if IsValid(vFrame) and not vFrame.Closing then
            vFrame:StartClose()
        end
    end)

end

