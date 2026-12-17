-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_announcements.lua
-- Annonces de famille : en haut à gauche, affichées quelques secondes à réception d'une annonce d'un membre.
-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de carte bleu
-- nuit, un trait orange, « ANNONCE · FAMILLE » et le message sans fond. La place en haut à gauche est
-- donnée par Sunset.Epure.Pile (sous le rappel des touches et la radio, au-dessus du territoire et des notifs).

local cOr   = Color( 255, 177, 85 )
local cTxt  = Color( 238, 240, 255 )

local current = nil        -- { name, msg, start, expiry, lines }
BRS_GANG_ANNOUNCE_H = 0    -- hauteur occupée (global lu par le HUD des territoires pour se décaler)

local function WrapText( text, font, maxW )
    surface.SetFont( font )
    local lines, cur = {}, ""
    for _, word in ipairs( string.Explode( " ", text ) ) do
        local test = (cur == "") and word or (cur .. " " .. word)
        if( surface.GetTextSize( test ) > maxW and cur ~= "" ) then
            lines[#lines+1] = cur
            cur = word
        else
            cur = test
        end
    end
    if( cur ~= "" ) then lines[#lines+1] = cur end
    return lines
end

net.Receive( "BRS.Net.GangAnnouncement", function()
    local name = net.ReadString()
    local msg = net.ReadString()
    local dur = BRICKS_SERVER.DEVCONFIG.GangAnnounceDuration or 5

    current = { name = name, msg = msg, start = CurTime(), expiry = CurTime() + dur }
    surface.PlaySound( "ambient/water/drip3.wav" )
end )

hook.Add( "HUDPaint", "BRS_GangAnnounceHUD", function()
    if( not current ) then BRS_GANG_ANNOUNCE_H = 0 return end

    local E = Sunset and Sunset.Epure
    if( not E ) then return end

    local now = CurTime()
    if( now >= current.expiry ) then current = nil BRS_GANG_ANNOUNCE_H = 0 return end

    local U = E.U
    local fLbl, fMsg = Sunset:CreateFont( "Bold", 14 ), Sunset:CreateFont( "Bold", 18 )

    -- Découpe du message (mise en cache, refaite si la résolution change)
    if( not current.lines or current.sw ~= ScrW() ) then
        current.lines = WrapText( current.msg, fMsg, U( 440 ) )
        current.sw = ScrW()
    end

    local _, lblH = E.Largeur( "A", fLbl )
    local _, lineH = E.Largeur( "A", fMsg )
    local h = lblH + #current.lines * lineH

    -- Fondu entrée / sortie
    local a = 1
    if( now - current.start < 0.2 ) then a = (now - current.start) / 0.2 end
    if( current.expiry - now < 0.5 ) then a = (current.expiry - now) / 0.5 end
    a = math.Clamp( a, 0, 1 )

    local x = U( 25 )
    local y = E.Pile( "hg", "famille_annonce", 3, h )
    local tx = x + E.Trait( x, y, h, cOr, a ) + U( 10 )

    E.Texte( "ANNONCE · " .. string.upper( current.name or "" ), fLbl, tx, y, cOr, nil, TEXT_ALIGN_TOP, a )

    local yy = y + lblH
    for _, line in ipairs( current.lines ) do
        E.Texte( line, fMsg, tx, yy, cTxt, nil, TEXT_ALIGN_TOP, a )
        yy = yy + lineH
    end

    BRS_GANG_ANNOUNCE_H = h + U( 10 )
end )

