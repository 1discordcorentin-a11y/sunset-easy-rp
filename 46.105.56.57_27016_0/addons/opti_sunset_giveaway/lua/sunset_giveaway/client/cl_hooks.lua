-- oink.industries
-- lua source: addons/opti_sunset_giveaway/lua/sunset_giveaway/client/cl_hooks.lua
-- Cache des polices / couleurs / positions du HUD.
-- Construit une seule fois (puis reconstruit uniquement au changement de résolution)
-- au lieu d'être recalculé à chaque frame dans HUDPaint.
local cache

local function SGWBuildHUDCache()

    cache = {
        fBarLabel = Sunset:CreateFont("Bold", 15),
        fBarTime  = Sunset:CreateFont("Bold", 15),
        fWin      = Sunset:CreateFont("Bold", 26),
        fWinSub   = Sunset:CreateFont("Bold", 17),
    }

    -- Barre fine (état inscrit), sous le HUD infos citoyen
    cache.x       = Sunset:RX(SGW.Config.HUDPosX)
    cache.y       = Sunset:RY(SGW.Config.HUDPosY)
    cache.w       = Sunset:RX(SGW.Config.HUDWidth)
    cache.labelY  = cache.y + Sunset:RY(2)
    cache.barY    = cache.y + Sunset:RY(20)
    cache.barH    = Sunset:RY(3)
    cache.timeRX  = cache.x + cache.w

    -- Bannière gagnant (position configurable, centrée en haut par défaut)
    cache.winX = Sunset:RX(SGW.Config.WinnerPosX)
    cache.winY = Sunset:RY(SGW.Config.WinnerPosY)
    cache.winH = Sunset:RY(54)

    -- Config utilisée pour ce cache : permet de le reconstruire dès que tu
    -- changes une position (sinon la barre garderait l'ancienne tant que la
    -- résolution ne change pas, contrairement au popup qui lit la config en direct).
    cache.cfgX,  cache.cfgY,  cache.cfgW  = SGW.Config.HUDPosX, SGW.Config.HUDPosY, SGW.Config.HUDWidth
    cache.cfgWX, cache.cfgWY              = SGW.Config.WinnerPosX, SGW.Config.WinnerPosY

end

-- Le cache est invalide s'il n'existe pas ou si une position de config a changé
local function SGWCacheStale()
    return not cache
        or cache.cfgX  ~= SGW.Config.HUDPosX or cache.cfgY ~= SGW.Config.HUDPosY or cache.cfgW ~= SGW.Config.HUDWidth
        or cache.cfgWX ~= SGW.Config.WinnerPosX or cache.cfgWY ~= SGW.Config.WinnerPosY
end

-- Invalide le cache : il sera reconstruit à la frame suivante
hook.Add("OnScreenSizeChanged", "SGW:RebuildHUDCache", function()
    cache = nil
end)

-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset).
-- Annonce du gagnant, visible par tous : plus de bannière dorée, deux lignes dorées sans
-- fond, en haut au centre sous la barre du HUD (Sunset.Epure.Pile range les affichages du
-- haut de l'écran ; WinnerPosX règle toujours le centre, WinnerPosY ne sert plus).
local function SGWDrawWinnerBanner(sName)

    local E = Sunset.Epure

    local sTitle = ("%s a gagné le giveaway !"):format(sName)
    local sSub   = ("%i suncoins remportés"):format(SGW.Config.WinAmountSCoins)

    local iTitleW, iTitleH = E.Largeur(sTitle, cache.fWin)
    local _, iSubH = E.Largeur(sSub, cache.fWinSub)
    local h = iTitleH + iSubH
    local y = E.Pile("hc", "giveaway", 2, h)

    -- deux petits traits dorés qui pulsent de chaque côté du titre
    local iT, iL = math.max(3, E.U(3)), E.U(26)
    local fPouls = 0.5 + 0.5 * math.abs(math.sin(CurTime() * 2))
    for _, x in ipairs({ cache.winX - iTitleW / 2 - E.U(14) - iL, cache.winX + iTitleW / 2 + E.U(14) }) do
        surface.SetDrawColor(0, 0, 0, 150)
        surface.DrawRect(math.Round(x), math.Round(y + iTitleH / 2 - iT / 2), iL, iT)
        surface.SetDrawColor(255, 213, 138, 255 * fPouls)
        surface.DrawRect(math.Round(x), math.Round(y + iTitleH / 2 - iT / 2), iL, iT)
    end

    E.Texte(sTitle, cache.fWin, cache.winX, y, E.cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    E.Texte(sSub, cache.fWinSub, cache.winX, y + iTitleH, E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

end

-- Fonction de dessin du HUD (enregistrée/retirée à la demande, voir cl_network)
local cBarre = Color(255, 138, 80)

function SGW.HUDPaint()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not (Sunset and Sunset.Epure) then return end
    if SGWCacheStale() then SGWBuildHUDCache() end

    -- Annonce du gagnant : visible par tout le monde (avant le filtre participant)
    if IsValid(ply.eWinner) then
        SGWDrawWinnerBanner(ply.eWinner:Nick())
    end

    -- Barre fine discrète : uniquement pour les joueurs inscrits au giveaway en cours
    if not ply:GetGiveStatus() then return end

    local E = Sunset.Epure
    local x, y, w = cache.x, cache.y, cache.w

    local iPlayers   = GetGlobalInt("SGW:GiveawayPlayers") or 0
    local iRemaining = math.max(0, (GetGlobalInt("SGW:GiveawayEnd") or 0) - CurTime())
    local fFrac      = math.Clamp(iRemaining / math.max(1, SGW.Config.GiveawayDuration), 0, 1)

    -- Libellé : "GIVEAWAY · N participant(s)" à gauche, temps restant à droite
    local sLeft = ("GIVEAWAY  ·  %i participant%s"):format(iPlayers, iPlayers > 1 and "s" or "")
    E.Texte(sLeft, cache.fBarLabel, x, cache.labelY, E.cTexte)
    E.Texte(os.date("%M:%S", iRemaining), cache.fBarTime, cache.timeRX, cache.labelY, E.cOr, TEXT_ALIGN_RIGHT)

    -- Barre très fine
    E.Barre(x, cache.barY, w, math.max(3, math.Round(cache.barH)), fFrac, cBarre)

end

function SGW.RegisterHUD()
    hook.Add("HUDPaint", "SGW:HUDPaint", SGW.HUDPaint)
end

function SGW.UnregisterHUD()
    hook.Remove("HUDPaint", "SGW:HUDPaint")
end

