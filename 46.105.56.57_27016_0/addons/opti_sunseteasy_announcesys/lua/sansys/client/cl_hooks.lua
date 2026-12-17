-- oink.industries
-- lua source: addons/opti_sunseteasy_announcesys/lua/sansys/client/cl_hooks.lua
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "SAnSys:OnScreenSizeChanged", function()

    SAnSys.ScrW = ScrW()
    SAnSys.ScrH = ScrH()

    SAnSys.tRegistedFonts = {}
    SAnSys.tRegisteredDics = {}

end)

-- Draw the current announcement if he is valid
-- SUNSET 13/12/2026 : style "Epure" (outils communs Sunset.Epure de la lib Sunset). Plus de
-- boite orange : un trait, le titre en couleur et le texte en blanc, sans fond, en haut au
-- centre sous la barre du HUD (Sunset.Epure.Pile range les affichages du haut de l'ecran).
local fAlphaLerp = 0
local cTitre = Color(255, 177, 85)

-- Layout cache: the expensive text wrapping / measuring only depends on the message,
-- the title and the screen size, so we compute it once and reuse it every frame.
local tCachedLines, iCachedW, iCachedTitleH, iCachedLineH = {}, 0, 0, 0
local sLastMessage, sLastTitle, iLastScrW, iLastScrH

hook.Add("HUDPaint", "SAnSys:HUDPaint", function()

    if not IsValid(LocalPlayer()) then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    fAlphaLerp = Lerp(math.min(1, FrameTime() * 5), fAlphaLerp, (SAnSys.bShowAnnouncement and 1 or 0))

    -- Nothing to show: skip all the draw work entirely.
    if fAlphaLerp < 0.01 then return end

    local sFontTitle = SAnSys:CreateFont("Bold", 24)
    local sFontDesc = SAnSys:CreateFont("Bold", 19)

    -- (Re)build the layout only when the content or the screen size actually changed,
    -- instead of re-wrapping / re-measuring the text on every single frame.
    if sLastMessage ~= SAnSys.sAnnouncementMessage or sLastTitle ~= SAnSys.sAnnouncementTitle
        or iLastScrW ~= SAnSys.ScrW or iLastScrH ~= SAnSys.ScrH then

        local sDesc = SAnSys:AutoWrapText(SAnSys.sAnnouncementMessage or "", RX(520), sFontDesc, 5)
        tCachedLines = string.Explode("\n", sDesc or "")

        iCachedW, iCachedTitleH = E.Largeur(SAnSys.sAnnouncementTitle or "", sFontTitle)
        iCachedLineH = select(2, E.Largeur("Ay", sFontDesc))
        for _, sLine in ipairs(tCachedLines) do
            iCachedW = math.max(iCachedW, (E.Largeur(sLine, sFontDesc)))
        end

        sLastMessage, sLastTitle = SAnSys.sAnnouncementMessage, SAnSys.sAnnouncementTitle
        iLastScrW, iLastScrH = SAnSys.ScrW, SAnSys.ScrH

    end

    local U = E.U
    local iTrait, iGap = math.max(3, U(3)), U(12)
    local h = iCachedTitleH + U(2) + iCachedLineH * #tCachedLines
    local x = math.Round(ScrW() / 2 - (iTrait + iGap + iCachedW) / 2)
    -- glisse depuis le haut en arrivant, remonte en partant
    local y = E.Pile("hc", "annonce", 1, h) - math.Round((1 - fAlphaLerp) * U(18))

    E.Trait(x, y, h, cTitre, fAlphaLerp)
    E.Texte(SAnSys.sAnnouncementTitle or "", sFontTitle, x + iTrait + iGap, y, cTitre, nil, TEXT_ALIGN_TOP, fAlphaLerp)

    local yy = y + iCachedTitleH + U(2)
    for _, sLine in ipairs(tCachedLines) do
        E.Texte(sLine, sFontDesc, x + iTrait + iGap, yy, E.cTexte, nil, TEXT_ALIGN_TOP, fAlphaLerp)
        yy = yy + iCachedLineH
    end

end)

