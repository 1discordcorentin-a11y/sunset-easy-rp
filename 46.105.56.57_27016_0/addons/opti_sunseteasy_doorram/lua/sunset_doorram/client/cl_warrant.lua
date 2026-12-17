-- oink.industries
-- lua source: addons/opti_sunseteasy_doorram/lua/sunset_doorram/client/cl_warrant.lua
-- Menu d'avis de recherche, ouvert au clic gauche quand la porte visee ne peut pas
-- etre enfoncee parce que son proprietaire n'est pas recherche.
-- /wanted est immediat (pas de maire a convaincre), reserve aux forces de l'ordre.

SDR = SDR or {}

-- Motif propose par defaut
local DEFAULT_REASON = "Perquisition"

-- Une commande chat ne supporte ni guillemets ni retours a la ligne
local function CleanReason(sReason)
    sReason = string.gsub(sReason or "", "[\"\r\n]", "")
    sReason = string.Trim(sReason)

    return string.sub(sReason, 1, 60)
end

-- Champ de saisie au style du serveur
local function MakeEntry(vParent, sValue, cText)
    cText = cText or color_white

    local vEntry = vParent:Add("DTextEntry")
    vEntry:SetFont(Sunset:CreateFont("Medium", 17))
    vEntry:SetValue(sValue or "")
    vEntry:SetPaintBackground(false)

    vEntry.Paint = function(pnl, w, h)
        draw.RoundedBox(Sunset:RX(6), 0, 0, w, h, Sunset:GetColor("black_bg2"))
        pnl:DrawTextEntryText(cText, Sunset:GetColor("blue_bg5"), color_white)
    end

    return vEntry
end

-- Bouton au style du serveur
local function MakeButton(vParent, sText, cColor, fcClick)
    local vButton = vParent:Add("DButton")
    vButton:SetText("")
    vButton.DoClick = fcClick

    vButton.Paint = function(pnl, w, h)
        local cBackground = pnl:IsHovered() and cColor or ColorAlpha(cColor, 170)

        draw.RoundedBox(Sunset:RX(6), 0, 0, w, h, cBackground)
        draw.SimpleText(sText, Sunset:CreateFont("Bold", 17), w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    return vButton
end

function SDR:OpenWarrantMenu(eEntity)
    if IsValid(SDR.vWarrantMenu) then return end

    local tData = SDR:GetStatusData(eEntity)
    if not tData or not tData.ownerID then
        DarkRP.notify(LocalPlayer(), 1, 4, "Propriétaire de la porte introuvable.")
        return
    end

    local sFontTitle = Sunset:CreateFont("Bold", 21)
    local sFontLabel = Sunset:CreateFont("Bold", 14)
    local sFontText = Sunset:CreateFont("Medium", 16)

    local iWidth, iHeight = Sunset:RX(560), Sunset:RY(346)
    local iPad = Sunset:RX(22)

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(iWidth, iHeight)
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:ShowCloseButton(false)
    vFrame:SetDraggable(false)
    vFrame:MakePopup()
    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, .15, 0)

    SDR.vWarrantMenu = vFrame

    local iHeaderH = Sunset:RY(58)

    vFrame.Paint = function(pnl, w, h)
        draw.RoundedBox(Sunset:RX(10), 0, 0, w, h, ColorAlpha(Sunset:GetColor("black_bg1"), 250))
        draw.RoundedBoxEx(Sunset:RX(10), 0, 0, w, iHeaderH, Sunset:GetColor("black_bg2"), true, true, false, false)
        draw.RoundedBoxEx(Sunset:RX(10), 0, 0, Sunset:RX(4), iHeaderH, Sunset:GetColor("red_bg3"), true, false, false, false)

        draw.SimpleText("AVIS DE RECHERCHE", sFontTitle, iPad, iHeaderH / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("Propriétaire : %s"):format(tData.ownerName or "?"), sFontText, w - iPad - Sunset:RX(34), iHeaderH / 2, Sunset:GetColor("gray_bg1"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- Fermeture (la touche Echap fait la meme chose)
    local vClose = MakeButton(vFrame, "X", Sunset:GetColor("black_bg3"), function() vFrame:Remove() end)
    vClose:SetSize(Sunset:RX(28), Sunset:RX(28))
    vClose:SetPos(iWidth - Sunset:RX(28) - Sunset:RX(12), (iHeaderH - Sunset:RX(28)) / 2)

    local y = iHeaderH + Sunset:RY(22)

    -- Motif de la demande
    local vLabelReason = vFrame:Add("DLabel")
    vLabelReason:SetPos(iPad, y)
    vLabelReason:SetFont(sFontLabel)
    vLabelReason:SetTextColor(Sunset:GetColor("gray_bg1"))
    vLabelReason:SetText("MOTIF DE LA RECHERCHE")
    vLabelReason:SizeToContents()

    y = y + Sunset:RY(22)

    local vReason = MakeEntry(vFrame, DEFAULT_REASON)
    vReason:SetPos(iPad, y)
    vReason:SetSize(iWidth - iPad * 2, Sunset:RY(38))

    y = y + Sunset:RY(56)

    -- Commande envoyee
    local vLabelCommand = vFrame:Add("DLabel")
    vLabelCommand:SetPos(iPad, y)
    vLabelCommand:SetFont(sFontLabel)
    vLabelCommand:SetTextColor(Sunset:GetColor("gray_bg1"))
    vLabelCommand:SetText("COMMANDE ENVOYÉE")
    vLabelCommand:SizeToContents()

    y = y + Sunset:RY(22)

    local vCommand = MakeEntry(vFrame, "", Sunset:GetColor("green_bg1"))
    vCommand:SetPos(iPad, y)
    vCommand:SetSize(iWidth - iPad * 2, Sunset:RY(38))

    local function RefreshCommand()
        local sReason = CleanReason(vReason:GetValue())
        if sReason == "" then sReason = DEFAULT_REASON end

        vCommand:SetValue(("/wanted %s %s"):format(tData.ownerID, sReason))
    end

    RefreshCommand()
    vReason.OnChange = RefreshCommand
    vReason.OnValueChange = RefreshCommand

    y = y + Sunset:RY(50)

    -- Rappel du fonctionnement DarkRP
    local vInfo = vFrame:Add("DLabel")
    vInfo:SetPos(iPad, y)
    vInfo:SetSize(iWidth - iPad * 2, Sunset:RY(32))
    vInfo:SetFont(Sunset:CreateFont("Medium", 14))
    vInfo:SetTextColor(Sunset:GetColor("gray_bg1"))
    vInfo:SetWrap(true)
    vInfo:SetText("Le joueur est mis en recherche immédiatement. Réservé aux forces de l'ordre ; le motif est obligatoire.")

    y = y + Sunset:RY(40)

    -- Boutons
    local iButtonW = (iWidth - iPad * 2 - Sunset:RX(10)) / 2

    local vCopy = MakeButton(vFrame, "Copier la commande", Sunset:GetColor("black_bg3"), function()
        SetClipboardText(vCommand:GetValue())
        DarkRP.notify(LocalPlayer(), 0, 4, "Commande copiée dans le presse-papier.")
    end)
    vCopy:SetPos(iPad, y)
    vCopy:SetSize(iButtonW, Sunset:RY(40))

    local vSend = MakeButton(vFrame, "Mettre en recherche", Sunset:GetColor("green_bg2"), function()
        local sCommand = string.Trim(vCommand:GetValue() or "")
        if sCommand == "" then return end

        RunConsoleCommand("say", sCommand)
        vFrame:Remove()
    end)
    vSend:SetPos(iPad + iButtonW + Sunset:RX(10), y)
    vSend:SetSize(iButtonW, Sunset:RY(40))

    -- Entree valide la demande, Echap ferme
    vReason.OnEnter = function() vSend:DoClick() end
    vCommand.OnEnter = function() vSend:DoClick() end

    vFrame.OnKeyCodePressed = function(pnl, iKey)
        if iKey == KEY_ESCAPE then pnl:Remove() end
    end

    vReason:RequestFocus()
    vReason:SetCaretPos(#vReason:GetValue())
end

