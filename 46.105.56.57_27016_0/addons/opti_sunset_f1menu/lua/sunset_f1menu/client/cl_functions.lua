-- oink.industries
-- lua source: addons/opti_sunset_f1menu/lua/sunset_f1menu/client/cl_functions.lua
SBuy.fcLastFunction = SBuy.fcLastFunction or notification.AddLegacy
notification.AddLegacy = function(sNotifyMessage, iNotifyType, iNotifyTime)

    -- Correction centralisée des notifs mal typées (cf. SBuy.Config.NotifyTypeRemap)
    if isstring(sNotifyMessage) and istable(SBuy.Config.NotifyTypeRemap) then
        for sPattern, iForcedType in pairs(SBuy.Config.NotifyTypeRemap) do
            if string.find(sNotifyMessage, sPattern, 1, true) then
                iNotifyType = iForcedType
                break
            end
        end
    end

    if not SBuy.Config.ListColorsTypes[iNotifyType] then return end
    local cNotifyColor = SBuy.Config.ListColorsTypes[iNotifyType]

    SBuy:Notify(sNotifyMessage, iNotifyTime, cNotifyColor, iNotifyType)

end

--[[
    Notifications « Épuré trait » (13/12/2026) : plus de carte.
    En haut à gauche, sous le rappel des touches : un petit trait de couleur
    debout (il se vide avec le temps restant) et le message, sans fond.
    Le texte a un fin contour sombre et l'ombre du HUD pour rester lisible
    sur la neige. Rien que des rectangles et du texte.
]]

-- Police du message. Mise en cache par le lib Sunset.
function SBuy:GetNotifyFonts()
    return Sunset:CreateFont("Bold", 22)
end

-- Coupe le message en lignes qui tiennent dans iMaxW (les retours à la ligne du message sont gardés)
local function notifyLines(sMessage, sFont, iMaxW)

    surface.SetFont(sFont)

    local tLines, iW = {}, 0
    for _, sPart in ipairs(string.Explode("\n", sMessage)) do

        local sLine = ""
        for sWord in string.gmatch(sPart, "%S+") do
            local sTry = sLine == "" and sWord or (sLine .. " " .. sWord)
            if sLine ~= "" and (surface.GetTextSize(sTry)) > iMaxW then
                tLines[#tLines + 1] = sLine
                sLine = sWord
            else
                sLine = sTry
            end
        end

        if sLine ~= "" then tLines[#tLines + 1] = sLine end

    end

    for _, sLine in ipairs(tLines) do
        iW = math.max(iW, (surface.GetTextSize(sLine)))
    end

    return tLines, iW

end

-- Send a notification to the LocalPlayer
function SBuy:Notify(sMessage, iTime, cColor, iType)

    if not isstring(sMessage) then return end

    iTime = tonumber(iTime) or 5
    if iTime <= 0 then iTime = 5 end
    cColor = cColor or color_white

    local sFont = SBuy:GetNotifyFonts()
    if not sFont then return end

    local iBarW   = math.max(3, math.Round(Sunset:RY(3)))
    local iTextX  = iBarW + math.Round(Sunset:RY(10))
    local iLineH  = draw.GetFontHeight(sFont)

    local tLines, iTextW = notifyLines(sMessage, sFont, Sunset:RX(SBuy.Config.NotifyWidth))
    if #tLines == 0 then return end

    local tNew = {
        ["sMessage"]    = sMessage,
        ["tLines"]      = tLines,
        ["sFont"]       = sFont,
        ["cColor"]      = cColor,
        ["iType"]       = iType,
        ["iEnd"]        = CurTime() + iTime,
        ["iDuration"]   = iTime,
        ["w"]           = iTextX + iTextW,
        ["h"]           = iLineH * #tLines,
        ["iLineH"]      = iLineH,
        ["iBarW"]       = iBarW,
        ["iTextX"]      = iTextX,
        ["iAnim"]       = 0,
        ["iY"]          = nil
    }

    table.insert(SBuy.Notifys, tNew)

end

-- Une passe de texte : toutes les lignes, à partir de (x, y)
local function notifyText(tNotify, x, y)
    for i = 1, #tNotify.tLines do
        surface.SetTextPos(x, y + (i - 1) * tNotify.iLineH)
        surface.DrawText(tNotify.tLines[i])
    end
end

-- Draw a single notification on the LocalPlayer Screen
-- a = facteur d'opacité 0..1 (arrivée / fondu géré par le hook)
function SBuy:DrawNotify(tNotify, x, y, a)

    if not tNotify.tLines then return end -- notif créée avant un lua refresh (ancien format)

    a = a or 1
    x, y = math.Round(x), math.Round(y)

    local cColor = tNotify.cColor
    local cText  = SBuy.Config.NotifyColors.cMessage
    local h      = tNotify.h

    -- Trait debout : la piste sombre, puis la couleur qui se vide par le haut
    local iBarW = tNotify.iBarW
    local iInset = math.Round(Sunset:RY(2))
    local iBarY = y + iInset
    local iBarH = h - iInset * 2
    local iFrac = math.Clamp((tNotify.iEnd - CurTime()) / tNotify.iDuration, 0, 1)
    local iFill = math.max(iBarW, math.Round(iBarH * iFrac))

    surface.SetDrawColor(0, 0, 0, 150 * a)
    surface.DrawRect(x, iBarY, iBarW, iBarH)
    surface.SetDrawColor(cColor.r, cColor.g, cColor.b, 255 * a)
    surface.DrawRect(x, iBarY + iBarH - iFill, iBarW, iFill)

    -- Message : contour fin (3 passes), ombre, puis le texte
    local iTextX = x + tNotify.iTextX
    local o1, o2 = math.max(1, math.Round(Sunset:RY(1))), math.max(1, math.Round(Sunset:RY(2)))

    surface.SetFont(tNotify.sFont)

    surface.SetTextColor(0, 0, 0, 150 * a)
    notifyText(tNotify, iTextX - o1, y)
    notifyText(tNotify, iTextX + o1, y)
    notifyText(tNotify, iTextX, y - o1)

    surface.SetTextColor(0, 0, 0, 215 * a)
    notifyText(tNotify, iTextX + o1, y + o2)

    surface.SetTextColor(cText.r, cText.g, cText.b, 255 * a)
    notifyText(tNotify, iTextX, y)

end

