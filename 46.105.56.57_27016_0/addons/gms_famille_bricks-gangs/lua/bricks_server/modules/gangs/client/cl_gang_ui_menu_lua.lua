-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_ui_menu_lua.lua
--[[
    Sunset Famille UI - version Lua pure (clients 32 bits)

    POURQUOI
    En 32 bits, chaque panneau DHTML lance un navigateur Chromium dans un
    espace mémoire (~4 Go) déjà presque rempli par le contenu du serveur :
    à l'ouverture du menu DHTML le jeu crashe. Ce fichier reproduit le menu
    Famille (cl_gang_ui_html.lua) en VGUI + surface avec le kit SunsetUI
    (opti_lib_sunsetlibrary). Choisi par net "BRS.Net.OpenGangMenu"
    (cl_gang_ui_menu.lua) quand SunsetUI.UseLua() : client 32 bits, ou
    convar "sunset_ui_lua 1" pour tester depuis un client 64 bits.

    DONNÉES / ACTIONS
    Mêmes données que le HTML (SG.BuildPayload) et mêmes actions
    (SG.Actions.*, partagées avec le pont JS) : protocole réseau identique.
    Les mises à jour (SG_Update, alliances, admin, journal, chat) arrivent par
    SG:LuaReceive et reconstruisent la page courante en place : onglet,
    défilement, champ en cours de saisie et popup ouverte sont conservés.

    CHARGEMENT
    Bricks charge avant la lib Sunset : SunsetUI est résolu à l'ouverture,
    aucune classe VGUI héritant du kit n'est enregistrée au chargement.
    Le nom du fichier le fait charger après cl_gang_ui_menu.lua (ordre alpha).

    RÈGLES 32 BITS
    Polices uniquement via SunsetUI.Font (peu de couples), aucune allocation
    dans les Paint (textes / couleurs précalculés, découpes en cache), pas de
    glyphe hors Latin-1 dans les textes dessinés.
]]

local SG = BRICKS_SERVER.SGANG or {}
BRICKS_SERVER.SGANG = SG

local SUI, C, R             -- kit SunsetUI (résolu à l'ouverture)
local M                     -- menu ouvert (contexte), nil si fermé
local W = {}                -- petits widgets locaux
local Pages = {}            -- une fonction par onglet
local Receivers = {}        -- mises à jour poussées par cl_gang_ui_menu.lua

local function NoPaint() end

--[[ ---------------------------------------------------------------- polices ]]--
-- Peu de couples (graisse, taille), partagés avec les autres menus du kit (atlas 32 bits)
local tFontDefs = {
    tiny   = { "Bold", 0.64 },
    small  = { "Medium", 0.74 },
    smallb = { "Bold", 0.74 },
    body   = { "Medium", 0.84 },
    bodyb  = { "Bold", 0.84 },
    tab    = { "Bold", 0.92 },
    h2     = { "Bold", 1.12 },
    title  = { "Bold", 1.25 },
    stat   = { "Bold", 1.3 },
    big    = { "Bold", 1.6 },
}
local tFontCache = {}

local function Font( sKey )
    local sFont = tFontCache[sKey]
    if( sFont ) then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.body
    sFont = SUI.Font( t[1], t[2] )
    tFontCache[sKey] = sFont
    return sFont
end

--[[ ---------------------------------------------------------------- couleurs ]]--

local function Mix( a, b, f )
    return Color( math.Round( a.r + (b.r-a.r)*f ), math.Round( a.g + (b.g-a.g)*f ), math.Round( a.b + (b.b-a.b)*f ) )
end

-- Fonds de référence (mêmes valeurs que SunsetUI.Col) pour pré-mélanger les teintes du CSS
local cWin   = Color( 17, 21, 45 )     -- milieu du dégradé de fenêtre
local cCard  = Color( 24, 27, 50 )     -- --card
local cWhite = Color( 255, 255, 255 )
local cGold, cGreen, cRed = Color( 255, 194, 75 ), Color( 46, 230, 168 ), Color( 255, 93, 108 )
local cAcc1, cAcc2, cAcc3 = Color( 255, 177, 85 ), Color( 255, 122, 72 ), Color( 255, 77, 109 )

local K = {
    White = cWhite,
    -- boutons pleins (dégradés 135deg du CSS : gauche / droite / milieu)
    GreenL = Color( 46, 230, 168 ), GreenR = Color( 26, 158, 114 ),
    RedL = Color( 255, 93, 108 ), RedR = Color( 211, 50, 70 ),
    BlueL = Color( 87, 168, 255 ), BlueR = Color( 47, 111, 208 ),
    GoldL = Color( 255, 194, 75 ), GoldR = Color( 255, 154, 43 ), GoldTxt = Color( 42, 26, 5 ),
    -- barres des tuiles de stats
    BarGreenR = Color( 31, 180, 137 ),
    BarBlueL = Color( 87, 168, 255 ), BarBlueR = Color( 55, 138, 221 ),
    BarVioletL = Color( 176, 108, 255 ), BarVioletR = Color( 120, 80, 255 ),
    BarTrack = Color( 255, 255, 255, 15 ),
    -- pastilles (fond translucide)
    ChipGreen = Color( 46, 230, 168, 33 ),
    ChipRed = Color( 255, 93, 108, 33 ),
    ChipGold = Color( 255, 194, 75, 33 ),
    ChipBlue = Color( 55, 138, 221, 38 ), ChipBlueTxt = Color( 124, 184, 242 ),
    ReqRed = Color( 255, 93, 108, 26 ), ReqGreen = Color( 46, 230, 168, 26 ),
    -- tuiles / encarts teintés (opaques, pré-mélangés)
    MaxedLine = Mix( cWin, cGreen, 0.28 ),
    LockedLine = Mix( cWin, cGold, 0.35 ),
    StatsBg = Mix( cCard, cWhite, 0.025 ),
    SlotLine = Color( 54, 57, 76 ),
    SlotBuyBg = Mix( cWin, cGold, 0.05 ), SlotBuyBgH = Mix( cWin, cGold, 0.1 ),
    SlotBuyLine = Mix( cWin, cGold, 0.35 ), SlotBuyLineH = Mix( cWin, cGold, 0.55 ),
    GoldSoft = Mix( cWin, cGold, 0.12 ),
    HeroL = Mix( cWin, cAcc1, 0.18 ), HeroMid = Mix( cWin, cAcc3, 0.05 ),
    BoostL = Mix( cWin, cGold, 0.16 ), BoostMid = Mix( cWin, cAcc2, 0.04 ), BoostLine = Mix( cWin, cGold, 0.3 ), BoostIco = Mix( cWin, cGold, 0.14 ),
    BoostOnL = Mix( cWin, cGreen, 0.16 ), BoostOnMid = Mix( cWin, cGreen, 0.03 ), BoostOnLine = Mix( cWin, cGreen, 0.35 ), BoostOnIco = Mix( cWin, cGreen, 0.14 ),
    WarnBg = Mix( cWin, cAcc3, 0.1 ), WarnLine = Mix( cWin, cAcc3, 0.3 ),
    NoticeBg = Mix( cWin, cGold, 0.09 ), NoticeLine = Mix( cWin, cGold, 0.28 ),
    PromoL = Mix( cWin, cGold, 0.14 ), PromoMid = Mix( cWin, cAcc2, 0.06 ), PromoLine = Mix( cWin, cGold, 0.4 ), PromoLineH = Mix( cWin, cGold, 0.65 ), PromoIco = Mix( cWin, cGold, 0.16 ),
    CapMaxBg = Mix( cWin, cGreen, 0.08 ),
    PayIcoMoney = Mix( cCard, cGreen, 0.12 ), PayIcoSun = Mix( cCard, cGold, 0.12 ), PaySunLine = Mix( cWin, cGold, 0.28 ),
    LbGold = Mix( cCard, cGold, 0.18 ), LbGoldLine = Mix( cCard, cGold, 0.32 ),
    LbSilver = Mix( cCard, Color( 201, 212, 239 ), 0.15 ),
    LbBronze = Mix( cCard, Color( 226, 154, 99 ), 0.15 ),
    LbRow = Mix( cCard, cWhite, 0.03 ),
    AchDoneBg = Mix( cCard, cGreen, 0.05 ),
    GarageHint = Mix( cCard, cGreen, 0.1 ),
    DotRing = Color( 18, 22, 46 ),
    CtxBg = Color( 27, 33, 66 ),
    PopBg = Color( 24, 30, 62 ),
    PopRow = Mix( Color( 24, 30, 62 ), cWhite, 0.04 ),
    ScUrlBg = Mix( Color( 25, 30, 64 ), cGold, 0.1 ), ScUrlLine = Mix( Color( 25, 30, 64 ), cGold, 0.28 ),
    ToggleOff = Color( 255, 255, 255, 26 ),
    TextShadow = Color( 0, 0, 0, 150 ),
}
K.GreenM, K.RedM, K.BlueM, K.GoldM = Mix( K.GreenL, K.GreenR, 0.5 ), Mix( K.RedL, K.RedR, 0.5 ), Mix( K.BlueL, K.BlueR, 0.5 ), Mix( K.GoldL, K.GoldR, 0.5 )

-- Palette des rangs (mêmes couleurs que le HTML)
local tPalette = {}
for _, s in ipairs( { "f44336", "e91e63", "9c27b0", "673ab7", "3f51b5", "2196f3", "03a9f4", "00bcd4", "009688", "4caf50", "8bc34a", "cddc39", "ffeb3b", "ffc107", "ff9800", "ff5722", "bdc3c7", "ffffff" } ) do
    tPalette[#tPalette+1] = Color( tonumber( s:sub( 1, 2 ), 16 ), tonumber( s:sub( 3, 4 ), 16 ), tonumber( s:sub( 5, 6 ), 16 ) )
end

-- Couleurs CSS du payload ("rgb(r,g,b)") -> Color (cache borné)
local tCSS, iCSS = {}, 0
local function CSS( s )
    local c = tCSS[s or ""]
    if( c ) then return c end
    local r, g, b = string.match( tostring( s or "" ), "rgb%((%d+),(%d+),(%d+)%)" )
    c = r and Color( tonumber( r ), tonumber( g ), tonumber( b ) ) or Color( 154, 160, 195 )
    if( iCSS >= 256 ) then tCSS, iCSS = {}, 0 end
    tCSS[s or ""] = c
    iCSS = iCSS + 1
    return c
end

-- Pastilles : { fond, texte } (construit à l'ouverture : dépend du kit)
local tChip = {}

-- Onglets : titre, sous-titre, icône, recherche
local TABMETA = {
    home = { t = "Accueil", s = "Vue d'ensemble de ta famille", icon = "home" },
    members = { t = "Membres", s = "Gestion des membres de la famille", icon = "users", search = true },
    upgrades = { t = "Améliorations", s = "Boostez votre famille", icon = "upgrade" },
    craft = { t = "Craft d'armes", s = "Fabrique des armes avec la banque de la famille", icon = "weapon" },
    cars = { t = "Voitures", s = "Débloque des voitures, fais-les apparaître au garage", icon = "car" },
    achievements = { t = "Succès", s = "Objectifs et récompenses de famille", icon = "trophy" },
    associations = { t = "Guerres", s = "Déclare la guerre aux familles rivales", icon = "swords", search = true },
    leaderboards = { t = "Classements", s = "Les meilleures familles du serveur", icon = "chart" },
    territories = { t = "Territoires", s = "Zones de contrôle sur la carte", icon = "flag" },
    ranks = { t = "Rangs", s = "Rôles, couleurs et permissions", icon = "shield" },
    create = { t = "Créer une famille", s = "Fonde ta propre famille", icon = "star" },
    admin = { t = "Administration", s = "Gestion des familles du serveur", icon = "shield", search = true },
}
local EMPTY = {}

-- Résout le kit (à chaque ouverture : la lib Sunset charge après Bricks)
local function Resolve()
    SUI = SunsetUI
    if( not istable( SUI ) or not SUI.Col or not SUI.R or not SUI.Font ) then return false end
    C = SUI.Col
    R = SUI.R
    tChip.default = { C.Card2O, C.Muted }
    tChip.green = { K.ChipGreen, C.Green }
    tChip.red = { K.ChipRed, C.Red }
    tChip.gold = { K.ChipGold, C.Gold }
    tChip.blue = { K.ChipBlue, K.ChipBlueTxt }
    return true
end

--[[ ---------------------------------------------------------------- utilitaires ]]--

local function Initial( s )
    s = tostring( s or "" )
    return SUI.Upper( s:match( utf8.charpattern ) or "?" )
end

local function Toast( s )
    if( M and IsValid( M.vWin ) ) then SUI.Toast( M.vWin, s, 2.4 ) end
end

local function Act()
    return SG.Actions or EMPTY
end

-- Durée lisible (boost)
local function FmtDur( s )
    s = math.max( 0, math.floor( tonumber( s ) or 0 ) )
    local d = math.floor( s / 86400 ) s = s - d * 86400
    local h = math.floor( s / 3600 ) s = s - h * 3600
    local m = math.floor( s / 60 )
    if( d > 0 ) then return d .. "j " .. h .. "h" end
    if( h > 0 ) then return h .. "h " .. m .. "min" end
    return m .. "min"
end

-- Temps relatif (journal des actions)
local function RelTime( t )
    local s = math.max( 0, os.time() - (tonumber( t ) or 0) )
    if( s < 60 ) then return "à l'instant" end
    local m = math.floor( s / 60 )
    if( m < 60 ) then return "il y a " .. m .. " min" end
    local h = math.floor( m / 60 )
    if( h < 24 ) then return "il y a " .. h .. " h" end
    return "il y a " .. math.floor( h / 24 ) .. " j"
end

-- Validation du nom (mêmes règles que le HTML / CheckGangName)
local function NameChecks( v )
    local cfg = (M and M.DATA.config) or EMPTY
    local n = utf8.len( v ) or string.len( v )
    return n >= (cfg.nameMin or 5), n <= (cfg.nameMax or 20), not string.find( v, "[^%w ]" )
end

local function IsDigit( ch ) return string.match( ch, "^%d$" ) ~= nil end

--[[ ---------------------------------------------------------------- dessin sans allocation ]]--
-- Dégradé / image arrondis par masque stencil. Les fonctions de masque sont
-- créées une fois et lisent leurs paramètres dans G (pas de fermeture par image).
local G = { r = 0, mx = 0, my = 0, mw = 0, mh = 0, x = 0, y = 0, w = 0, h = 0 }

local function GMask()
    draw.RoundedBox( G.r, G.mx, G.my, G.mw, G.mh, color_white )
end

local function GFill()
    surface.SetDrawColor( G.cMid )
    surface.DrawRect( G.x, G.y, G.w, G.h )
    if( G.cL ) then
        surface.SetMaterial( SUI.Mat.GradL )
        surface.SetDrawColor( G.cL )
        surface.DrawTexturedRect( G.x, G.y, G.w, G.h )
    end
    if( G.cR ) then
        surface.SetMaterial( SUI.Mat.GradR )
        surface.SetDrawColor( G.cR )
        surface.DrawTexturedRect( G.x, G.y, G.w, G.h )
    end
end

local function GMat()
    SUI.DrawMaterialCover( G.m, G.x, G.y, G.w, G.h )
end

-- Dégradé horizontal dans (x,y,w,h), rogné par le rectangle arrondi (mx,my,mw,mh)
function W.GradClip( r, mx, my, mw, mh, x, y, w, h, cMid, cL, cR )
    if( w <= 0 or h <= 0 or mw <= 0 or mh <= 0 ) then return end
    G.r, G.mx, G.my, G.mw, G.mh = r, math.Round( mx ), math.Round( my ), math.Round( mw ), math.Round( mh )
    G.x, G.y, G.w, G.h = math.Round( x ), math.Round( y ), math.Round( w ), math.Round( h )
    G.cMid, G.cL, G.cR = cMid, cL, cR
    Sunset:DrawStencilMask( GMask, GFill )
end

function W.Grad( r, x, y, w, h, cMid, cL, cR )
    W.GradClip( r, x, y, w, h, x, y, w, h, cMid, cL, cR )
end

-- Dégradé d'accent (orange -> corail -> rose)
function W.Accent( r, x, y, w, h )
    W.Grad( r, x, y, w, h, C.Acc2, C.Acc1, C.Acc3 )
end

-- Image en mode "cover" aux coins arrondis
function W.MatRounded( m, r, x, y, w, h )
    if( w <= 0 or h <= 0 ) then return end
    G.r, G.mx, G.my, G.mw, G.mh = r, math.Round( x ), math.Round( y ), math.Round( w ), math.Round( h )
    G.m, G.x, G.y, G.w, G.h = m, G.mx, G.my, G.mw, G.mh
    Sunset:DrawStencilMask( GMask, GMat )
end

-- Cadre en pointillés (coins arrondis laissés ouverts)
function W.Dashed( x, y, w, h, c, iCorner )
    local iDash, iGap = R( 0.35 ), R( 0.25 )
    local iStep = iDash + iGap
    iCorner = iCorner or R( 0.5 )
    surface.SetDrawColor( c )
    for i = x + iCorner, x + w - iCorner - 1, iStep do
        local l = math.min( iDash, x + w - iCorner - i )
        surface.DrawRect( i, y, l, 1 )
        surface.DrawRect( i, y + h - 1, l, 1 )
    end
    for j = y + iCorner, y + h - iCorner - 1, iStep do
        local l = math.min( iDash, y + h - iCorner - j )
        surface.DrawRect( x, j, 1, l )
        surface.DrawRect( x + w - 1, j, 1, l )
    end
end

-- Disque (avatar, pastille) : RoundedBox de rayon w/2
function W.Circle( cx, cy, rad, c )
    rad = math.floor( rad )
    draw.RoundedBox( rad, math.Round( cx - rad ), math.Round( cy - rad ), rad * 2, rad * 2, c )
end

-- Pastille de texte centrée verticalement sur cy ; renvoie largeur et x gauche
function W.DrawChip( s, x, cy, t, bRight, sIcon )
    local sF = Font( "tiny" )
    local tw, th = SUI.TextSize( s, sF )
    local iI = sIcon and R( 0.75 ) or 0
    local iGap = sIcon and R( 0.3 ) or 0
    local bw, bh = tw + iI + iGap + R( 1.1 ), th + R( 0.36 )
    if( bRight ) then x = x - bw end
    draw.RoundedBox( R( 0.5 ), x, math.Round( cy - bh / 2 ), bw, bh, t[1] )
    local tx = x + R( 0.55 )
    if( sIcon ) then
        SUI.DrawIcon( sIcon, tx, cy - iI / 2, iI, t[2] )
        tx = tx + iI + iGap
    end
    draw.SimpleText( s, sF, tx, cy, t[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    return bw, x
end

function W.ChipWide( s, sIcon )
    local tw = SUI.TextSize( s, Font( "tiny" ) )
    return tw + (sIcon and R( 1.05 ) or 0) + R( 1.1 )
end

-- Avatar de famille : image arrondie ou initiale
function W.DrawGangAva( mMat, sIni, x, y, iS, r, sFontKey )
    draw.RoundedBox( r, x, y, iS, iS, C.Card2O )
    if( mMat ) then
        W.MatRounded( mMat, r, x, y, iS, iS )
    else
        draw.SimpleText( sIni, Font( sFontKey or "bodyb" ), x + iS / 2, y + iS / 2, C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
end

-- Case d'icône : image (icône de config) ou icône du kit
function W.DrawIconBox( mMat, x, y, iS, cBg, sIcon, cIcon, iIco )
    draw.RoundedBox( R( 0.7 ), x, y, iS, iS, cBg )
    if( mMat ) then
        local p = R( 0.3 )
        SUI.DrawMaterialContain( mMat, x + p, y + p, iS - p * 2, iS - p * 2 )
    else
        iIco = iIco or R( 1.3 )
        SUI.DrawIcon( sIcon, x + (iS - iIco) / 2, y + (iS - iIco) / 2, iIco, cIcon )
    end
end

-- Barre de progression (piste + remplissage dégradé)
function W.DrawBar( x, y, w, h, fPct, bGreen )
    local r = math.floor( h / 2 )
    draw.RoundedBox( r, x, y, w, h, K.BarTrack )
    if( fPct <= 0 ) then return end
    local fw = math.max( h, w * math.min( fPct, 1 ) )
    if( bGreen ) then
        W.Grad( r, x, y, fw, h, C.Green, C.Green, K.BarGreenR )
    else
        W.Accent( r, x, y, fw, h )
    end
end

--[[ ---------------------------------------------------------------- widgets ]]--

-- Image distante (http / asset://) chargée dans v.mMat
function W.LoadMat( v, sURL )
    if( not isstring( sURL ) or sURL == "" ) then return end
    v.mMat = SUI.WebMaterial( sURL, function( m )
        if( IsValid( v ) ) then v.mMat = m end
    end )
end

function W.Panel( vParent, fnPaint )
    local v = vParent:Add( "DPanel" )
    v.Paint = fnPaint or NoPaint
    return v
end

-- Zone cliquable dessinée à la main ; fnPaint( self, w, h, fHover )
local function PaintClick( self, w, h )
    self.fHover = SUI.Approach( self.fHover, self:IsHovered() and 1 or 0, 14 )
    self.fnPaint( self, w, h, self.fHover )
    return true
end

local function DoClickClick( self )
    SUI.Sound( "click" )
    if( self.fnClick ) then self.fnClick( self ) end
end

function W.Click( vParent, fnPaint, fnClick )
    local v = vParent:Add( "DButton" )
    v:SetText( "" )
    v:SetCursor( "hand" )
    v.fHover = 0
    v.cTmp = Color( 0, 0, 0 )
    v.cTmp2 = Color( 0, 0, 0 )
    v.fnPaint = fnPaint
    v.fnClick = fnClick
    v.Paint = PaintClick
    v.DoClick = DoClickClick
    return v
end

-- Boutons : go / ghost / close / icon = styles du kit ; green / red / blue / gold = dégradés pleins du CSS
local tKitStyle = { go = "accent", ghost = "ghost", close = "close", icon = "icon", flat = "flat" }
local tSolid = {
    green = { K.GreenL, K.GreenR, K.GreenM, cWhite },
    red = { K.RedL, K.RedR, K.RedM, cWhite },
    blue = { K.BlueL, K.BlueR, K.BlueM, cWhite },
    gold = { K.GoldL, K.GoldR, K.GoldM, K.GoldTxt },
}

local function PaintSolidButton( self, w, h )
    self.fHover = SUI.Approach( self.fHover, self:IsHovered() and 1 or 0, 14 )
    local t = self.tSolid
    local r = self.iRadius or R( 0.7 )
    W.Grad( r, 0, 0, w, h, t[3], t[1], t[2] )
    if( self.fHover > 0 ) then draw.RoundedBox( r, 0, 0, w, h, SUI.Alpha( cWhite, 28 * self.fHover ) ) end

    local sFont = SUI.Font( self.sWeight, self.fRem )
    local th = draw.GetFontHeight( sFont )
    local tw = (self.sLabel ~= "") and SUI.TextSize( self.sLabel, sFont ) or 0
    local iIco = self.sIcon and math.Round( th * 1.05 ) or 0
    local gap = (self.sIcon and self.sLabel ~= "") and R( 0.5 ) or 0
    local x = math.max( R( 0.6 ), math.Round( (w - iIco - gap - tw) / 2 ) )
    local cTxt = t[4]
    if( self.sIcon ) then
        SUI.DrawIcon( self.sIcon, x, math.Round( (h - iIco) / 2 ), iIco, cTxt )
        x = x + iIco + gap
    end
    if( self.sLabel ~= "" ) then
        draw.SimpleText( SUI.Ellipsis( self.sLabel, sFont, w - x - R( 0.6 ) ), sFont, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end
    return true
end

function W.Button( vParent, sLabel, sStyle, sIcon, fnClick, fRem )
    local v = vParent:Add( "SUI.Button" )
    v:SetLabel( sLabel or "" )
    if( sIcon ) then v:SetIcon( sIcon ) end
    if( fRem ) then v:SetFontSize( fRem ) end
    if( tSolid[sStyle] ) then
        v.tSolid = tSolid[sStyle]
        v.Paint = PaintSolidButton
    else
        v:SetStyle( tKitStyle[sStyle] or "accent" )
    end
    if( fnClick ) then
        function v:DoClick() fnClick( self ) end
    end
    return v
end

-- Équivalent du ".dis" CSS : estompé mais toujours cliquable (message / boutique)
function W.Dim( v, bDim )
    v:SetAlpha( bDim and 115 or 255 )
    return v
end

-- Pastille statique (barres d'outils)
local function PaintChipPanel( self, w, h )
    W.DrawChip( self.sText, 0, h / 2, self.tStyle, false, self.sIcon )
end

function W.ChipPanel( vParent, s, sStyle, sIcon )
    local v = vParent:Add( "DPanel" )
    v:SetMouseInputEnabled( false )
    v.sText, v.tStyle, v.sIcon = s, tChip[sStyle] or tChip.default, sIcon
    v:SetWide( W.ChipWide( s, sIcon ) )
    v.Paint = PaintChipPanel
    return v
end

-- Pastille pleine largeur (ex. "Au maximum")
local function PaintWideChip( self, w, h )
    local t = self.tStyle
    draw.RoundedBox( R( 0.55 ), 0, 0, w, h, t[1] )
    local sF = Font( "smallb" )
    if( self.sIcon ) then
        local tw = SUI.TextSize( self.sText, sF )
        local iI = R( 0.95 )
        local x = (w - tw - iI - R( 0.35 )) / 2
        SUI.DrawIcon( self.sIcon, x, (h - iI) / 2, iI, t[2] )
        draw.SimpleText( self.sText, sF, x + iI + R( 0.35 ), h / 2, t[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    else
        draw.SimpleText( self.sText, sF, w / 2, h / 2, t[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
end

function W.WideChip( vParent, s, sStyle, sIcon, cBg )
    local v = vParent:Add( "DPanel" )
    v:SetMouseInputEnabled( false )
    v.sText, v.sIcon = s, sIcon
    local t = tChip[sStyle] or tChip.default
    v.tStyle = cBg and { cBg, t[2] } or t
    v.Paint = PaintWideChip
    return v
end

-- Hauteur de ligne d'une police
function W.LineH( sFont, f )
    return math.Round( draw.GetFontHeight( sFont ) * (f or 1.25) )
end

function W.TextHeight( sText, sFontKey, iW, iMaxLines, fLineH )
    local sFont = Font( sFontKey )
    return #SUI.Wrap( tostring( sText or "" ), sFont, math.max( iW, 16 ), iMaxLines ) * W.LineH( sFont, fLineH )
end

-- Bloc de texte multi-ligne (découpe recalculée seulement si la largeur change)
local function TextLayout( self, w )
    if( self.iWrapW == w ) then return end
    self.iWrapW = w
    self.tLines = SUI.Wrap( self.sText, self.sFont, math.max( w, 16 ), self.iMaxLines )
    local iH = math.max( 1, #self.tLines ) * self.iLineH
    if( self:GetTall() ~= iH ) then self:SetTall( iH ) end
end

local function TextPaint( self, w, h )
    local tLines = self.tLines
    if( not tLines ) then return end
    local x = self.bCenter and w / 2 or 0
    local iAlign = self.bCenter and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], self.sFont, x, (i - 1) * self.iLineH, self.cColor, iAlign, TEXT_ALIGN_TOP )
    end
end

function W.Text( vParent, sText, sFontKey, cColor, iMaxLines, bCenter, fLineH )
    local v = vParent:Add( "DPanel" )
    v:SetMouseInputEnabled( false )
    v.sText = tostring( sText or "" )
    v.sFont = Font( sFontKey or "body" )
    v.cColor = cColor or C.Muted
    v.iMaxLines = iMaxLines
    v.bCenter = bCenter
    v.iLineH = W.LineH( v.sFont, fLineH )
    v.PerformLayout = TextLayout
    v.Paint = TextPaint
    v:SetTall( v.iLineH )
    return v
end

-- Petit intitulé de champ (majuscules)
function W.FieldLabel( vParent, s, iTop )
    local v = W.Panel( vParent )
    v:Dock( TOP )
    v:SetTall( R( 1.3 ) )
    v:DockMargin( 0, iTop or 0, 0, R( 0.4 ) )
    v.sText = SUI.Upper( s )
    v.Paint = function( self, w, h )
        draw.SimpleText( self.sText, Font( "tiny" ), 0, h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end
    return v
end

-- État vide
function W.Empty( vParent, sIcon, sTitle, sSub, iTall )
    local v = SUI.EmptyPanel( vParent, sIcon, sTitle, sSub )
    if( iTall ) then
        v:Dock( TOP )
        v:SetTall( iTall )
    else
        v:Dock( FILL )
    end
    return v
end

-- Défilement différé (le canevas n'a sa taille qu'après la mise en page)
local function ScrollThink( self )
    local n = self.iWantFrames
    if( n and n > 0 ) then
        self.iWantFrames = n - 1
        self:GetVBar():SetScroll( self.iWant )
    end
end

function W.ScrollTo( vScroll, n )
    vScroll.iWant = n
    vScroll.iWantFrames = 4
    vScroll.Think = ScrollThink
end

-- Défilements / champs suivis pour la reconstruction en place
local function Track( vScroll, sKey )
    M.tScrolls[sKey] = vScroll
    return vScroll
end

local function Focusable( vEntry, sKey )
    vEntry.sFocusKey = sKey
    M.tFocus[sKey] = vEntry
    return vEntry
end

-- Colonnes proportionnelles (enfants placés côte à côte)
local function ColumnsLayout( self, w, h )
    local tRatio = self.tRatio
    local tChildren = self:GetChildren()
    local iGap = self.iGap or R( 0.9 )
    local fSum = 0
    for i = 1, #tChildren do fSum = fSum + (tRatio[i] or 1) end
    local iFree = w - iGap * (#tChildren - 1)
    local x = 0
    for i, v in ipairs( tChildren ) do
        local iW = (i == #tChildren) and (w - x) or math.floor( iFree * (tRatio[i] or 1) / fSum )
        v:SetPos( x, 0 )
        v:SetSize( iW, h )
        x = x + iW + iGap
    end
end

-- Rangée de boutons de même largeur
local function EvenLayout( self, w, h )
    local tChildren = self:GetChildren()
    local n = #tChildren
    if( n == 0 ) then return end
    local iGap = R( 0.4 )
    local iW = math.floor( (w - iGap * (n - 1)) / n )
    for i, v in ipairs( tChildren ) do
        v:SetPos( (i - 1) * (iW + iGap), 0 )
        v:SetSize( (i == n) and (w - (i - 1) * (iW + iGap)) or iW, h )
    end
end

--[[ ---------------------------------------------------------------- popups ]]--

local function CloseCtx()
    if( M and IsValid( M.vCtx ) ) then M.vCtx:Remove() end
end

local function TitleH() return R( 1.7 ) end

-- Ouvre une popup interne (remplace la précédente, comme le #modal du HTML)
local function ModalOpen( iW, iContentH )
    CloseCtx()
    if( IsValid( M.vModal ) ) then M.vModal:Remove() end
    local iPad = R( 1.3 )
    local vCard, vOv = SUI.Modal( M.vWin, iW, iContentH + iPad * 2 )
    vCard:DockPadding( iPad, iPad, iPad, iPad )
    M.vModal = vOv
    return vCard, vOv
end

local function ModalTitle( vCard, sTitle )
    local v = W.Panel( vCard )
    v:Dock( TOP )
    v:SetTall( TitleH() )
    v.sText = tostring( sTitle or "" )
    v.Paint = function( self, w, h )
        draw.SimpleText( SUI.Ellipsis( self.sText, Font( "h2" ), w ), Font( "h2" ), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end
    return v
end

local function ModalDesc( vCard, sDesc )
    local v = W.Text( vCard, sDesc, "body", C.Muted, nil, false, 1.4 )
    v:Dock( TOP )
    v:DockMargin( 0, R( 0.4 ), 0, 0 )
    return v
end

local function DescH( sDesc, iInner )
    return W.TextHeight( sDesc, "body", iInner, nil, 1.4 )
end

-- Boutons de bas de popup, alignés à droite ; t = { label, style, fn, icon }
local function ModalCta( vCard, tBtns )
    local vCta = W.Panel( vCard )
    vCta:Dock( BOTTOM )
    vCta:SetTall( R( 2.6 ) )
    local tOut = {}
    for i = #tBtns, 1, -1 do
        local t = tBtns[i]
        local v = W.Button( vCta, t[1], t[2], t[4], t[3] )
        v:Dock( RIGHT )
        v:SetWide( v:GetContentWide() )
        if( i < #tBtns ) then v:DockMargin( 0, 0, R( 0.6 ), 0 ) end
        tOut[i] = v
    end
    return tOut
end

local function FocusLater( vEntry )
    timer.Simple( 0.06, function()
        if( IsValid( vEntry ) ) then vEntry:RequestFocus() end
    end )
end

-- Confirmation (mConfirm)
local function Confirm( sTitle, sDesc, sOk, sStyle, fnOk )
    local iW = R( 30 )
    local iInner = iW - R( 2.6 )
    local vCard, vOv = ModalOpen( iW, TitleH() + R( 0.4 ) + DescH( sDesc, iInner ) + R( 1.1 ) + R( 2.6 ) )
    ModalTitle( vCard, sTitle )
    ModalDesc( vCard, sDesc )
    ModalCta( vCard, {
        { "Annuler", "ghost", function() vOv:Close() end },
        { sOk or "Confirmer", sStyle or "go", function() vOv:Close() fnOk() end },
    } )
end

-- Saisie texte / montant (mPrompt)
local function Prompt( sTitle, sDesc, sPlaceholder, bNumeric, fnOk )
    local iW = R( 30 )
    local iInner = iW - R( 2.6 )
    local vCard, vOv = ModalOpen( iW, TitleH() + R( 0.4 ) + DescH( sDesc, iInner ) + R( 1 ) + R( 2.6 ) + R( 1.1 ) + R( 2.6 ) )
    ModalTitle( vCard, sTitle )
    ModalDesc( vCard, sDesc )

    local vIn = vCard:Add( "SUI.Entry" )
    vIn:Dock( TOP )
    vIn:SetTall( R( 2.6 ) )
    vIn:DockMargin( 0, R( 1 ), 0, 0 )
    vIn:SetPlaceholder( tostring( sPlaceholder or "" ) )
    vIn:SetMaxLength( bNumeric and 12 or 200 )
    if( bNumeric ) then vIn:SetFilter( IsDigit ) end

    local function Go()
        local v = vIn:GetValue()
        if( bNumeric ) then
            v = tonumber( (string.gsub( v, "[^0-9]", "" )) )
            if( not v or v <= 0 ) then Toast( "Montant invalide" ) return end
            v = math.floor( v )
        else
            v = string.Trim( v )
            if( v == "" ) then Toast( "Champ vide" ) return end
        end
        vOv:Close()
        fnOk( v )
    end
    function vIn:OnEnter() Go() end

    ModalCta( vCard, {
        { "Annuler", "ghost", function() vOv:Close() end },
        { "Valider", "go", Go },
    } )
    FocusLater( vIn )
end

-- Rangée de choix (mSelect)
local function PaintSelectRow( self, w, h, f )
    local r = R( 0.7 )
    SUI.BoxStroke( r, 0, 0, w, h, SUI.LerpColor( f, C.RowO, C.Card2O, self.cTmp ), SUI.LerpColor( f, C.RowO, C.StrokeO, self.cTmp2 ) )
    local iA = R( 2.4 )
    local x = R( 0.7 )
    W.Circle( x + iA / 2, h / 2, iA / 2, C.Card2O )
    draw.SimpleText( self.sIni, Font( "tab" ), x + iA / 2, h / 2, self.cIni, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    local tx = x + iA + R( 0.7 )
    local iMax = w - tx - R( 0.7 )
    if( self.sSub ) then
        draw.SimpleText( SUI.Ellipsis( self.sLabel, Font( "bodyb" ), iMax ), Font( "bodyb" ), tx, h / 2 + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( SUI.Ellipsis( self.sSub, Font( "tiny" ), iMax ), Font( "tiny" ), tx, h / 2 + R( 0.05 ), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    else
        draw.SimpleText( SUI.Ellipsis( self.sLabel, Font( "bodyb" ), iMax ), Font( "bodyb" ), tx, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end
end

local function Select( sTitle, sDesc, tItems, fnPick )
    local iW = R( 30 )
    local iInner = iW - R( 2.6 )
    local iRowH, iGap = R( 3.2 ), R( 0.4 )
    local iListH = math.min( #tItems * (iRowH + iGap), R( 16 ) )
    local vCard, vOv = ModalOpen( iW, TitleH() + R( 0.4 ) + DescH( sDesc, iInner ) + R( 0.6 ) + iListH + R( 1.1 ) + R( 2.6 ) )
    ModalTitle( vCard, sTitle )
    ModalDesc( vCard, sDesc )

    local vList = vCard:Add( "SUI.Scroll" )
    vList:Dock( TOP )
    vList:SetTall( iListH )
    vList:DockMargin( 0, R( 0.6 ), 0, 0 )
    for _, it in ipairs( tItems ) do
        local v = W.Click( vList, PaintSelectRow, function()
            vOv:Close()
            fnPick( it )
        end )
        v:Dock( TOP )
        v:SetTall( iRowH )
        v:DockMargin( 0, 0, 0, iGap )
        v.sLabel = tostring( it.label or "?" )
        v.sSub = it.sub and tostring( it.sub ) or nil
        v.sIni = Initial( it.label )
        v.cIni = it.color and CSS( it.color ) or C.Acc1
    end

    ModalCta( vCard, { { "Annuler", "ghost", function() vOv:Close() end } } )
end

-- Pas assez de Suncoins -> boutique (suncoinModal)
local function SuncoinModal()
    local sURL = (M.DATA.config and M.DATA.config.shopURL) or ""
    local bURL = isstring( sURL ) and sURL ~= ""
    local iW = R( 30 )
    local iInner = iW - R( 2.6 )
    local sDesc = "Il te manque des Suncoins pour débloquer ça. Procure-t'en sur notre boutique - livraison instantanée en jeu, puis reviens dominer la carte !"
    local iTopH = R( 3 )
    local vCard, vOv = ModalOpen( iW, iTopH + R( 0.5 ) + DescH( sDesc, iInner ) + (bURL and (R( 0.7 ) + R( 2.2 )) or 0) + R( 1.1 ) + R( 2.6 ) )

    local vTop = W.Panel( vCard, function( self, w, h )
        W.Accent( R( 0.9 ), 0, 0, iTopH, iTopH )
        local iI = R( 1.7 )
        SUI.DrawIcon( "coin", (iTopH - iI) / 2, (iTopH - iI) / 2, iI, C.White )
        local tx = iTopH + R( 0.85 )
        draw.SimpleText( "Pas assez de Suncoins", Font( "h2" ), tx, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( "Recharge et reviens plus fort", Font( "smallb" ), tx, h / 2 + R( 0.1 ), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    end )
    vTop:Dock( TOP )
    vTop:SetTall( iTopH )

    local vDesc = ModalDesc( vCard, sDesc )
    vDesc:DockMargin( 0, R( 0.5 ), 0, 0 )

    if( bURL ) then
        local vURL = W.Panel( vCard, function( self, w, h )
            SUI.BoxStroke( R( 0.55 ), 0, 0, w, h, K.ScUrlBg, K.ScUrlLine )
            draw.SimpleText( SUI.Ellipsis( sURL, Font( "bodyb" ), w - R( 1.4 ) ), Font( "bodyb" ), w / 2, h / 2, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end )
        vURL:Dock( TOP )
        vURL:SetTall( R( 2.2 ) )
        vURL:DockMargin( 0, R( 0.7 ), 0, 0 )
    end

    local tBtns = { { "Plus tard", "ghost", function() vOv:Close() end } }
    if( bURL ) then
        tBtns[2] = { "Acheter des Suncoins", "gold", function() Act().OpenSuncoinShop() end, "coin" }
    end
    ModalCta( vCard, tBtns )
end

-- Choix d'un nom de famille avec critères en direct (nameModal)
local function PaintReqs( self, w, h )
    local tChecks = self.tChecks
    if( not tChecks ) then return end
    local sF = Font( "tiny" )
    local x, y = 0, 0
    local iH = R( 1.55 )
    local iI = R( 0.75 )
    for i = 1, #tChecks do
        local c = tChecks[i]
        local tw = SUI.TextSize( c[2], sF )
        local bw = tw + iI + R( 0.35 ) + R( 1.2 )
        if( x > 0 and x + bw > w ) then x, y = 0, y + iH + R( 0.4 ) end
        local cTxt = c[1] and C.Green or C.Red
        draw.RoundedBox( R( 0.5 ), x, y, bw, iH, c[1] and K.ReqGreen or K.ReqRed )
        SUI.DrawIcon( c[1] and "check" or "x", x + R( 0.6 ), y + (iH - iI) / 2, iI, cTxt )
        draw.SimpleText( c[2], sF, x + R( 0.6 ) + iI + R( 0.35 ), y + iH / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        x = x + bw + R( 0.4 )
    end
end

local function NameModal( o )
    local cfg = M.DATA.config or EMPTY
    local iMin, iMax = cfg.nameMin or 5, cfg.nameMax or 20
    local iW = R( 30 )
    local iInner = iW - R( 2.6 )
    local sDesc = o.desc or ""
    local vCard, vOv = ModalOpen( iW, TitleH() + R( 0.4 ) + DescH( sDesc, iInner ) + R( 1 ) + R( 2.6 ) + R( 0.6 ) + R( 3.5 ) + R( 1.1 ) + R( 2.6 ) )
    ModalTitle( vCard, o.title or "Nom de la famille" )
    ModalDesc( vCard, sDesc )

    local vIn = vCard:Add( "SUI.Entry" )
    vIn:Dock( TOP )
    vIn:SetTall( R( 2.6 ) )
    vIn:DockMargin( 0, R( 1 ), 0, 0 )
    vIn:SetMaxLength( iMax )
    vIn:SetPlaceholder( "Un nom stylé pour ta famille..." )
    vIn:SetValue( o.initial or "" )

    local vReqs = W.Panel( vCard, PaintReqs )
    vReqs:Dock( TOP )
    vReqs:SetTall( R( 3.5 ) )
    vReqs:DockMargin( 0, R( 0.6 ), 0, 0 )
    local sL1, sL2, sL3 = "Au moins " .. iMin .. " caractères", "Au plus " .. iMax .. " caractères", "Lettres et chiffres uniquement"

    local tBtns = ModalCta( vCard, {
        { "Annuler", "ghost", function() vOv:Close() end },
        { o.okLabel or "Valider", o.okStyle or "go", nil },
    } )
    local vOk = tBtns[2]

    local function Update()
        local b1, b2, b3 = NameChecks( string.Trim( vIn:GetValue() ) )
        vReqs.tChecks = { { b1, sL1 }, { b2, sL2 }, { b3, sL3 } }
        W.Dim( vOk, not (b1 and b2 and b3) )
    end
    local function Go()
        local v = string.Trim( vIn:GetValue() )
        local b1, b2, b3 = NameChecks( v )
        if( not (b1 and b2 and b3) ) then Toast( "Nom invalide" ) return end
        vOv:Close()
        o.cb( v )
    end
    function vIn:OnChange() Update() end
    function vIn:OnEnter() Go() end
    function vOk:DoClick() Go() end
    Update()
    FocusLater( vIn )
end

-- Journal des actions : nil = chargement, sinon la liste reçue
local function PaintLogRow( self, w, h )
    SUI.BoxStroke( R( 0.6 ), 0, 0, w, h, C.CardO, C.StrokeO )
    local x, y = R( 0.6 ), R( 0.5 )
    draw.SimpleText( self.sTime, Font( "tiny" ), x, y + R( 0.1 ), C.Muted2 )
    local tx = x + R( 5.5 ) + R( 0.7 )
    draw.SimpleText( SUI.Ellipsis( self.sName, Font( "bodyb" ), w - tx - x ), Font( "bodyb" ), tx, y, C.Txt )
    y = y + draw.GetFontHeight( Font( "bodyb" ) ) + R( 0.1 )
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], Font( "body" ), tx, y + (i - 1) * self.iLineH, C.Muted )
    end
end

local function LogsModal( tLogs )
    local iW = R( 30 )
    local iInner = iW - R( 2.6 )
    if( not tLogs ) then
        local vCard = ModalOpen( iW, TitleH() + R( 0.4 ) + DescH( "Chargement...", iInner ) )
        ModalTitle( vCard, "Journal des actions" )
        ModalDesc( vCard, "Chargement..." )
        return
    end

    local iDays = (M.DATA.config and M.DATA.config.logDays) or 15
    local sDesc = "Actions de la famille, conservées " .. iDays .. " jours."

    -- hauteur de chaque ligne (texte découpé dans la colonne de droite)
    local iTextW = iInner - R( 0.6 ) * 2 - R( 5.5 ) - R( 0.7 ) - R( 0.9 )
    local sFB = Font( "body" )
    local iLineH = W.LineH( sFB, 1.3 )
    local tRows, iTotal = {}, 0
    for i, l in ipairs( tLogs ) do
        local tLines = SUI.Wrap( tostring( l.msg or "" ), sFB, iTextW )
        local iH = R( 0.5 ) * 2 + draw.GetFontHeight( Font( "bodyb" ) ) + R( 0.1 ) + #tLines * iLineH
        tRows[i] = { tLines, iH }
        iTotal = iTotal + iH + R( 0.3 )
    end
    local iListH = (#tLogs > 0) and math.min( iTotal, R( 22 ) ) or R( 8 )

    local vCard, vOv = ModalOpen( iW, TitleH() + R( 0.4 ) + DescH( sDesc, iInner ) + R( 0.8 ) + iListH + R( 1.1 ) + R( 2.6 ) )
    ModalTitle( vCard, "Journal des actions" )
    ModalDesc( vCard, sDesc )

    if( #tLogs == 0 ) then
        local vE = W.Empty( vCard, "list", "Aucune action enregistrée", "Les actions apparaîtront ici.", iListH )
        vE:DockMargin( 0, R( 0.8 ), 0, 0 )
    else
        local vList = vCard:Add( "SUI.Scroll" )
        vList:Dock( TOP )
        vList:SetTall( iListH )
        vList:DockMargin( 0, R( 0.8 ), 0, 0 )
        for i, l in ipairs( tLogs ) do
            local v = W.Panel( vList, PaintLogRow )
            v:Dock( TOP )
            v:SetTall( tRows[i][2] )
            v:DockMargin( 0, 0, 0, R( 0.3 ) )
            v.sTime = SUI.Upper( RelTime( l.t ) )
            v.sName = tostring( l.name or "?" )
            v.tLines = tRows[i][1]
            v.iLineH = iLineH
        end
    end

    ModalCta( vCard, { { "Fermer", "ghost", function() vOv:Close() end } } )
end

-- Menu contextuel au curseur ; items = { { label, red, fn } }
local function PaintCtxItem( self, w, h, f )
    if( f > 0 ) then draw.RoundedBox( R( 0.5 ), 0, 0, w, h, SUI.Alpha( C.Card2O, 255 * f ) ) end
    draw.SimpleText( self.sLabel, Font( "bodyb" ), R( 0.9 ), h / 2, self.bRed and C.Red or C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

local function OpenCtx( tItems )
    CloseCtx()
    local vWin = M.vWin
    local mx, my = vWin:CursorPos()

    local vOv = W.Panel( vWin )
    vOv:SetSize( vWin:GetWide(), vWin:GetTall() )
    vOv.OnMousePressed = function( self ) self:Remove() end
    M.vCtx = vOv

    local iItemH = R( 2.4 )
    local iW = R( 11 )
    for _, it in ipairs( tItems ) do
        iW = math.max( iW, SUI.TextSize( it.label, Font( "bodyb" ) ) + R( 1.8 ) )
    end
    local iH = #tItems * iItemH + R( 0.5 )

    local vMenu = W.Panel( vOv, function( self, w, h )
        draw.RoundedBox( R( 0.7 ), 0, 0, w, h, C.Stroke2O )
        draw.RoundedBox( R( 0.7 ) - 1, 1, 1, w - 2, h - 2, K.CtxBg )
    end )
    vMenu:SetSize( iW, iH )
    vMenu:SetPos( math.Clamp( mx, 0, vWin:GetWide() - iW - R( 0.6 ) ), math.Clamp( my, 0, vWin:GetTall() - iH - R( 0.6 ) ) )
    vMenu:DockPadding( R( 0.25 ), R( 0.25 ), R( 0.25 ), R( 0.25 ) )
    for _, it in ipairs( tItems ) do
        local v = W.Click( vMenu, PaintCtxItem, function()
            CloseCtx()
            it.fn()
        end )
        v:Dock( TOP )
        v:SetTall( iItemH )
        v.sLabel, v.bRed = it.label, it.red == true
    end
    vOv:MoveToFront()
end

--[[ ---------------------------------------------------------------- briques de page ]]--

local RenderContent -- (défini plus bas)

-- Ligne de membre (memberRow) : avatar initiale + point en ligne, nom, rang, état
local function PaintMemberRow( self, w, h, f )
    local r = R( 0.7 )
    SUI.BoxStroke( r, 0, 0, w, h, SUI.LerpColor( f, C.RowO, C.Card2O, self.cTmp ), SUI.LerpColor( f, C.RowO, C.StrokeO, self.cTmp2 ) )

    local iA = R( 2.4 )
    local x = R( 0.7 )
    local cx, cy = x + iA / 2, h / 2
    W.Circle( cx, cy, iA / 2, self.cAva )
    draw.SimpleText( self.sIni, Font( "tab" ), cx, cy, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    local iDot = R( 0.375 )
    local dx, dy = x + iA - R( 0.3 ), cy + iA / 2 - R( 0.3 )
    W.Circle( dx, dy, iDot + R( 0.18 ), K.DotRing )
    W.Circle( dx, dy, iDot, self.bOnline and C.Green or C.Muted2 )

    local cw, cxChip = W.DrawChip( self.bOnline and "En ligne" or "Hors ligne", w - R( 0.7 ), h / 2, self.bOnline and tChip.green or tChip.default, true )
    local tx = x + iA + R( 0.7 )
    local iMax = cxChip - tx - R( 0.6 )
    local iCrown = self.bOwner and R( 0.95 ) or 0
    local sName = SUI.Ellipsis( self.sName, Font( "bodyb" ), iMax - iCrown )
    local nw = draw.SimpleText( sName, Font( "bodyb" ), tx, h / 2 + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    if( self.bOwner ) then
        local iI = R( 0.75 )
        SUI.DrawIcon( "crown", tx + nw + R( 0.25 ), h / 2 - R( 0.05 ) - iI - R( 0.1 ), iI, C.Gold )
    end
    draw.SimpleText( SUI.Ellipsis( self.sRank, Font( "tiny" ), iMax ), Font( "tiny" ), tx, h / 2 + R( 0.1 ), self.cRank, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
end

local function MemberRow( vParent, m, fnClick )
    local v = W.Click( vParent, PaintMemberRow, fnClick )
    v.sName = tostring( m.name or "?" )
    v.sRank = SUI.Upper( m.rankName or "?" )
    v.sIni = Initial( m.name )
    v.cRank = CSS( m.rankCss )
    v.cAva = Mix( C.Card2O, v.cRank, 0.3 )
    v.bOnline = m.online == true
    v.bOwner = m.isOwner == true
    return v
end

-- Tri / filtre des membres (sortedMembers)
local function SortedMembers( tMembers, sSearch )
    local t = {}
    local q = string.lower( sSearch or "" )
    for _, m in ipairs( tMembers or EMPTY ) do
        if( q == "" or string.find( string.lower( tostring( m.name or "" ) ), q, 1, true ) ) then
            t[#t+1] = m
        end
    end
    local bDesc = M.state.sort == "desc"
    table.sort( t, function( a, b )
        local av = (a.rankId or 0) + (a.online and 0 or 100)
        local bv = (b.rankId or 0) + (b.online and 0 or 100)
        if( av == bv ) then return tostring( a.name ) < tostring( b.name ) end
        if( bDesc ) then return av > bv end
        return av < bv
    end )
    return t
end

-- Menu contextuel d'un membre de sa famille (memberCtx)
local function MemberCtx( m )
    local d = M.DATA
    local tPerms = (d.me and d.me.perms) or EMPTY
    local tItems = {}
    if( tPerms.ChangePlayerRoles ) then
        tItems[#tItems+1] = { label = "Modifier le rang", fn = function()
            local tOpts = {}
            for _, r in ipairs( (d.gang and d.gang.roles) or EMPTY ) do
                tOpts[#tOpts+1] = { label = r.name, color = r.css, id = r.id }
            end
            Select( "Modifier le rang", "Nouveau rang pour " .. tostring( m.name ) .. " :", tOpts, function( it )
                if( it.id == m.rankId ) then Toast( "Le joueur est déjà de ce rang" ) return end
                Act().SetRank( m.sid, it.id )
            end )
        end }
    end
    if( tPerms.KickPlayers and not m.isOwner ) then
        tItems[#tItems+1] = { label = "Expulser", red = true, fn = function()
            Confirm( "Expulser", "Êtes-vous sûr de vouloir virer " .. tostring( m.name ) .. " de la famille ?", "Expulser", "red", function()
                Act().Kick( m.sid )
            end )
        end }
    end
    if( #tItems > 0 ) then OpenCtx( tItems ) end
end

local function InviteFlow()
    local tOpts = {}
    for _, p in ipairs( M.DATA.playersOnline or EMPTY ) do
        tOpts[#tOpts+1] = { label = p.name, sub = p.sid, sid = p.sid }
    end
    if( #tOpts == 0 ) then Toast( "Aucun joueur invitable en ligne" ) return end
    Select( "Inviter un joueur", "Quel joueur souhaitez-vous inviter ?", tOpts, function( it )
        Act().Invite( it.sid )
        Toast( "Invitation envoyée à " .. tostring( it.label ) )
    end )
end

-- Tuile de stat (accueil / admin) : barre colorée en haut, intitulé, valeur, barre, sous-titre
local tStatBars
local function PaintStat( self, w, h )
    local r = R( 1 )
    SUI.BoxStroke( r, 0, 0, w, h, C.CardO, C.StrokeO )
    local t = self.tBar
    W.GradClip( r, 0, 0, w, h, 0, 0, w, R( 0.22 ), t[2], t[1], t[3] )

    local x = R( 1 )
    local y = R( 0.95 )
    local sTiny = Font( "tiny" )
    local lw = draw.SimpleText( self.sLabel, sTiny, x, y, C.Muted2 )
    if( self.sChip ) then
        W.DrawChip( self.sChip, x + lw + R( 0.4 ), y + draw.GetFontHeight( sTiny ) / 2, tChip.green, false, "zap" )
    end
    y = y + draw.GetFontHeight( sTiny ) + R( 0.25 )
    local sStat = Font( "stat" )
    draw.SimpleText( SUI.Ellipsis( self.sValue, sStat, w - x * 2 ), sStat, x, y, C.Txt )
    y = y + draw.GetFontHeight( sStat ) + R( 0.2 )
    if( self.fPct ) then
        W.DrawBar( x, y, w - x * 2, R( 0.45 ), self.fPct )
    end
    local tSub = self.tSub
    if( tSub ) then
        local sx = x
        for i = 1, #tSub do
            local seg = tSub[i]
            sx = sx + draw.SimpleText( seg[1], Font( seg[3] or "small" ), sx, h - R( 0.8 ), seg[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        end
    end
end

local function StatTile( vParent, t )
    tStatBars = tStatBars or {
        accent = { C.Acc1, C.Acc2, C.Acc3 },
        green = { C.Green, C.Green, K.BarGreenR },
        blue = { K.BarBlueL, K.BarBlueR, K.BarBlueR },
        violet = { K.BarVioletL, K.BarVioletR, K.BarVioletR },
    }
    local v = W.Panel( vParent, PaintStat )
    v.tBar = tStatBars[t.bar or "accent"] or tStatBars.accent
    v.sLabel = SUI.Upper( t.label or "" )
    v.sValue = tostring( t.value or "" )
    v.sChip = t.chip
    v.fPct = t.pct and math.Clamp( (tonumber( t.pct ) or 0) / 100, 0, 1 ) or nil
    v.tSub = t.sub
    return v
end

-- Bandeau d'en-tête (upgHero) : icône, titre, texte, banque optionnelle
local function PaintHero( self, w, h )
    local r = R( 1 )
    draw.RoundedBox( r, 0, 0, w, h, C.StrokeO )
    W.Grad( r - 1, 1, 1, w - 2, h - 2, K.HeroMid, K.HeroL, nil )
    local iBox = R( 3 )
    local x = R( 1.2 )
    W.Accent( R( 0.85 ), x, (h - iBox) / 2, iBox, iBox )
    local iI = R( 1.6 )
    SUI.DrawIcon( self.sIcon, x + (iBox - iI) / 2, (h - iI) / 2, iI, C.White )
    local tx = x + iBox + R( 1 )
    local tLines = self.tLines or EMPTY
    local sFT, sFD = Font( "h2" ), Font( "body" )
    local iBlock = draw.GetFontHeight( sFT ) + R( 0.15 ) + #tLines * self.iLineH
    local y = (h - iBlock) / 2
    draw.SimpleText( self.sTitle, sFT, tx, y, C.Txt )
    y = y + draw.GetFontHeight( sFT ) + R( 0.15 )
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], sFD, tx, y + (i - 1) * self.iLineH, C.Muted )
    end
    if( self.sBank ) then
        local bx = w - R( 1.2 )
        draw.SimpleText( "BANQUE", Font( "tiny" ), bx, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( self.sBank, Font( "stat" ), bx, h / 2 + R( 0.1 ), C.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
    end
end

local function HeroLayout( self, w )
    if( self.iWrapW == w ) then return end
    self.iWrapW = w
    local iTx = R( 1.2 ) + R( 3 ) + R( 1 )
    local iBankW = self.sBank and (SUI.TextSize( self.sBank, Font( "stat" ) ) + R( 2 )) or 0
    local iMaxW = math.max( R( 8 ), math.min( R( 38 ), w - iTx - R( 1.2 ) - iBankW ) )
    self.tLines = SUI.Wrap( self.sDesc, Font( "body" ), iMaxW )
    local iH = R( 1.1 ) * 2 + draw.GetFontHeight( Font( "h2" ) ) + R( 0.15 ) + #self.tLines * self.iLineH
    iH = math.max( iH, R( 5.2 ) )
    if( self:GetTall() ~= iH ) then self:SetTall( iH ) end
end

local function Hero( vParent, sIcon, sTitle, sDesc, sBank )
    local v = W.Panel( vParent, PaintHero )
    v:Dock( TOP )
    v:SetTall( R( 5.2 ) )
    v:DockMargin( 0, 0, 0, R( 1 ) )
    v.sIcon, v.sTitle, v.sDesc, v.sBank = sIcon, sTitle, sDesc, sBank
    v.iLineH = W.LineH( Font( "body" ), 1.4 )
    v.PerformLayout = HeroLayout
    return v
end

-- Encart d'information (craftWarn / craftNotice)
local function PaintNotice( self, w, h )
    SUI.BoxStroke( R( 0.8 ), 0, 0, w, h, self.cBg, self.cLine )
    local iI = R( 1.1 )
    SUI.DrawIcon( self.sIcon, R( 0.9 ), (h - iI) / 2, iI, self.cIcon )
    local tLines = self.tLines or EMPTY
    local y = (h - #tLines * self.iLineH) / 2
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], Font( "body" ), R( 0.9 ) + iI + R( 0.6 ), y + (i - 1) * self.iLineH, C.Muted )
    end
end

local function NoticeLayout( self, w )
    if( self.iWrapW == w ) then return end
    self.iWrapW = w
    self.tLines = SUI.Wrap( self.sText, Font( "body" ), math.max( R( 8 ), w - R( 0.9 ) * 2 - R( 1.7 ) ) )
    local iH = R( 0.65 ) * 2 + #self.tLines * self.iLineH
    if( self:GetTall() ~= iH ) then self:SetTall( iH ) end
end

local function Notice( vParent, sIcon, sText, cBg, cLine, cIcon )
    local v = W.Panel( vParent, PaintNotice )
    v:Dock( TOP )
    v:SetTall( R( 2.6 ) )
    v:DockMargin( 0, 0, 0, R( 1 ) )
    v.sIcon, v.sText, v.cBg, v.cLine, v.cIcon = sIcon, sText, cBg, cLine, cIcon
    v.iLineH = W.LineH( Font( "body" ), 1.35 )
    v.PerformLayout = NoticeLayout
    return v
end

-- Ligne de famille (alliances / admin) : avatar, nom, ID, pastilles à droite
local function PaintGangRow( self, w, h, f )
    f = f or 0
    SUI.BoxStroke( R( 0.9 ), 0, 0, w, h, C.CardO, SUI.LerpColor( f, C.StrokeO, C.Stroke2O, self.cTmp ) )
    local iA = R( 2.6 )
    local x = R( 0.9 )
    W.DrawGangAva( self.mMat, self.sIni, x, (h - iA) / 2, iA, R( 0.8 ), "tab" )
    local iRight = w - R( 0.9 ) - (self.iRightPad or 0)
    local tChips = self.tChips
    for i = #tChips, 1, -1 do
        local cw, cx = W.DrawChip( tChips[i][1], iRight, h / 2, tChips[i][2], true )
        iRight = cx - R( 0.5 )
    end
    local tx = x + iA + R( 0.7 )
    local iMax = iRight - tx - R( 0.4 )
    draw.SimpleText( SUI.Ellipsis( self.sName, Font( "bodyb" ), iMax ), Font( "bodyb" ), tx, h / 2 + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    draw.SimpleText( self.sID, Font( "tiny" ), tx, h / 2 + R( 0.1 ), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
end

local function GangRow( vParent, gg, tChips, fnClick )
    local v
    if( fnClick ) then
        v = W.Click( vParent, PaintGangRow, fnClick )
    else
        v = W.Panel( vParent, PaintGangRow )
        v.cTmp = Color( 0, 0, 0 )
    end
    v:Dock( TOP )
    v:SetTall( R( 4.3 ) )
    v:DockMargin( 0, 0, 0, R( 0.6 ) )
    v.sName = tostring( gg.name or "?" )
    v.sID = "ID " .. tostring( gg.id or "?" )
    v.sIni = Initial( gg.name )
    v.tChips = tChips or EMPTY
    W.LoadMat( v, gg.icon )
    return v
end

-- Saisie en haut de page (pastille d'aide sur la recherche)
local function HintRow( vParent, sText )
    local v = W.Panel( vParent )
    v:Dock( TOP )
    v:SetTall( R( 1.9 ) )
    v:DockMargin( 0, 0, 0, R( 0.8 ) )
    local vChip = W.ChipPanel( v, sText, "default" )
    vChip:Dock( LEFT )
    return v
end

--[[ ---------------------------------------------------------------- page : accueil ]]--

-- Message du chat (bulle à la taille du contenu)
local function ChatLayout( self, w )
    if( self.iWrapW == w ) then return end
    self.iWrapW = w
    local iPad = R( 0.7 )
    local iMaxW = math.floor( w * 0.92 )
    local sFM = Font( "body" )
    self.tLines = SUI.Wrap( self.sMsg, sFM, math.max( R( 4 ), iMaxW - iPad * 2 ) )
    local iHeadW = SUI.TextSize( self.sName, Font( "smallb" ) ) + R( 0.5 ) + SUI.TextSize( self.sTime, Font( "tiny" ) )
    local iLineW = 0
    for _, s in ipairs( self.tLines ) do iLineW = math.max( iLineW, SUI.TextSize( s, sFM ) ) end
    self.iBubbleW = math.min( math.max( iHeadW, iLineW ) + iPad * 2, iMaxW )
    self.iLineH = W.LineH( sFM, 1.3 )
    local iH = R( 0.5 ) * 2 + draw.GetFontHeight( Font( "smallb" ) ) + R( 0.15 ) + #self.tLines * self.iLineH
    if( self:GetTall() ~= iH ) then self:SetTall( iH ) end
end

local function ChatPaint( self, w, h )
    if( not self.tLines ) then return end
    draw.RoundedBox( R( 0.7 ), 0, 0, self.iBubbleW or w, h, C.RowO )
    local x, y = R( 0.7 ), R( 0.5 )
    local sFN = Font( "smallb" )
    local nw = draw.SimpleText( SUI.Ellipsis( self.sName, sFN, (self.iBubbleW or w) - x * 2 ), sFN, x, y, self.cName )
    draw.SimpleText( self.sTime, Font( "tiny" ), x + nw + R( 0.5 ), y + draw.GetFontHeight( sFN ) - R( 0.05 ), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    y = y + draw.GetFontHeight( sFN ) + R( 0.15 )
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], Font( "body" ), x, y + (i - 1) * self.iLineH, C.Txt )
    end
end

local function ChatMsg( vList, c )
    local v = W.Panel( vList, ChatPaint )
    v:Dock( TOP )
    v:DockMargin( 0, 0, 0, R( 0.5 ) )
    v:SetTall( R( 3 ) )
    v.sName = tostring( c.name or "?" )
    v.sTime = tostring( c.timeAgo or "" )
    v.sMsg = tostring( c.msg or "" )
    v.cName = CSS( c.color )
    v.PerformLayout = ChatLayout
    return v
end

function Pages.home( vPage )
    local d = M.DATA
    local g = d.gang
    if( not g ) then return end
    local tPerms = (d.me and d.me.perms) or EMPTY
    local cfg = d.config or EMPTY

    -- tuiles de stats
    local vStats = vPage:Add( "SUI.Grid" )
    vStats:Dock( TOP )
    vStats:SetColumns( 3 )
    vStats:SetGap( R( 0.8 ) )
    vStats:SetItemHeight( R( 6.4 ) )
    vStats:DockMargin( 0, 0, 0, R( 1 ) )

    local iOnline = 0
    for _, m in ipairs( g.members or EMPTY ) do
        if( m.online ) then iOnline = iOnline + 1 end
    end
    StatTile( vStats, { bar = "accent", label = "Membres", value = #(g.members or EMPTY) .. " / " .. tostring( g.maxMembers ),
        sub = { { tostring( iOnline ), C.Green, "smallb" }, { " en ligne", C.Muted } } } )
    StatTile( vStats, { bar = "green", label = "Banque", value = g.moneyFmt,
        sub = { { "Plafond : " .. tostring( g.maxBalanceFmt ), C.Muted } } } )
    local b = d.boost
    StatTile( vStats, { bar = "violet", label = "Niveau " .. tostring( g.level ), chip = (b and b.active) and ("x" .. tostring( b.xpMult )) or nil,
        value = tostring( g.xp.curFmt ) .. " XP", pct = g.xp.pct,
        sub = { { tostring( g.xp.goalFmt ) .. " XP pour le niveau " .. ((tonumber( g.level ) or 0) + 1), C.Muted } } } )

    -- trois colonnes : membres, chat, actions
    local vCols = W.Panel( vPage )
    vCols:Dock( FILL )
    vCols.tRatio = { 1.15, 1.5, 1 }
    vCols.PerformLayout = ColumnsLayout

    -- membres
    local vMembers = vCols:Add( "SUI.Card" )
    vMembers:DockPadding( R( 0.7 ), 0, R( 0.7 ), R( 0.7 ) )
    vMembers:SetHeader( "users", "Membres", #(g.members or EMPTY) )
    local vList = Track( vMembers:Add( "SUI.Scroll" ), "home.members" )
    vList:Dock( FILL )
    for _, m in ipairs( SortedMembers( g.members, "" ) ) do
        local v = MemberRow( vList, m, function() MemberCtx( m ) end )
        v:Dock( TOP )
        v:SetTall( R( 3.4 ) )
        v:DockMargin( 0, 0, 0, R( 0.45 ) )
    end

    -- chat
    local vChat = vCols:Add( "SUI.Card" )
    vChat:DockPadding( R( 0.7 ), 0, R( 0.7 ), R( 0.7 ) )
    vChat:SetHeader( "send", "Chat de la famille" )
    if( tPerms.SendMessages ) then
        local vIn = W.Panel( vChat )
        vIn:Dock( BOTTOM )
        vIn:SetTall( R( 2.5 ) )
        vIn:DockMargin( 0, R( 0.6 ), 0, 0 )
        local vSend = W.Button( vIn, "", "go", "send" )
        vSend:Dock( RIGHT )
        vSend:SetWide( R( 2.8 ) )
        vSend:DockMargin( R( 0.5 ), 0, 0, 0 )
        local vEntry = Focusable( vIn:Add( "SUI.Entry" ), "chat" )
        vEntry:Dock( FILL )
        vEntry:SetPlaceholder( "Message de la famille..." )
        vEntry:SetMaxLength( 450 )
        vEntry:SetValue( M.state.chatDraft or "" )
        function vEntry:OnChange( s ) if( M ) then M.state.chatDraft = s end end
        local function Send()
            local s = string.Trim( vEntry:GetValue() )
            if( s == "" ) then return end
            if( cfg.chatDisabled ) then Toast( "Le chat de famille est désactivé" ) return end
            Act().SendChat( s )
            vEntry:SetValue( "" )
            if( M ) then M.state.chatDraft = "" end
        end
        function vEntry:OnEnter()
            Send()
            self:RequestFocus()
        end
        function vSend:DoClick() Send() end
    end
    local vChatList = vChat:Add( "SUI.Scroll" )
    vChatList:Dock( FILL )
    M.vChatList = vChatList
    local tChat = d.chat or EMPTY
    if( #tChat == 0 ) then
        M.vChatEmpty = W.Empty( vChatList, "msg", "Aucun message", "Lance la conversation !", R( 10 ) )
    else
        for _, c in ipairs( tChat ) do ChatMsg( vChatList, c ) end
    end
    W.ScrollTo( vChatList, math.huge )

    -- actions
    local vAct = vCols:Add( "SUI.Card" )
    vAct:DockPadding( R( 0.7 ), 0, R( 0.7 ), R( 0.7 ) )
    vAct:SetHeader( "gear", "Actions" )
    local vActList = Track( vAct:Add( "SUI.Scroll" ), "home.actions" )
    vActList:Dock( FILL )
    local function Btn( sLabel, sStyle, fn )
        local v = W.Button( vActList, sLabel, sStyle, nil, fn, 0.84 )
        v:Dock( TOP )
        v:SetTall( R( 2.6 ) )
        v:DockMargin( 0, 0, 0, R( 0.45 ) )
    end

    if( tPerms.DepositMoney ) then
        Btn( "Déposer de l'argent", "green", function()
            Prompt( "Déposer de l'argent", "Quel montant souhaitez-vous déposer ? (minimum " .. tostring( cfg.minDepositFmt ) .. ")", cfg.minDeposit, true, function( n )
                if( n < (cfg.minDeposit or 0) ) then Toast( "Minimum : " .. tostring( cfg.minDepositFmt ) ) return end
                if( (g.money or 0) + n > (g.maxBalance or 0) ) then Toast( "La banque de la famille ne peut pas contenir autant !" ) return end
                Act().Deposit( n )
            end )
        end )
    end
    if( tPerms.WithdrawMoney ) then
        Btn( "Retirer de l'argent", "blue", function()
            Prompt( "Retirer de l'argent", "Quel montant souhaitez-vous retirer ? (minimum " .. tostring( cfg.minWithdrawFmt ) .. ")", cfg.minWithdraw, true, function( n )
                if( n < (cfg.minWithdraw or 0) ) then Toast( "Minimum : " .. tostring( cfg.minWithdrawFmt ) ) return end
                if( n > (g.money or 0) ) then Toast( "La famille n'a pas assez de fonds !" ) return end
                Act().Withdraw( n )
            end )
        end )
    end
    if( tPerms.InvitePlayers ) then Btn( "Inviter un joueur", "go", InviteFlow ) end
    if( tPerms.SendAnnouncements ) then
        Btn( "Faire une annonce", "go", function()
            Prompt( "Faire une annonce", "Ton message sera affiché à tous les membres en ligne pendant quelques secondes.", "Ton annonce...", false, function( v )
                v = string.Trim( v )
                if( v == "" ) then Toast( "Annonce vide" ) return end
                Act().GangAnnounce( v )
                Toast( "Annonce envoyée" )
            end )
        end )
    end
    if( tPerms.EditSettings ) then
        Btn( "Renommer la famille", "ghost", function()
            NameModal( {
                title = "Renommer la famille",
                desc = "Choisis un nouveau nom pour ta famille (5 à " .. tostring( cfg.nameMax or 20 ) .. " caractères, lettres et chiffres).",
                okLabel = "Renommer", okStyle = "go", initial = g.name,
                cb = function( v )
                    if( v == g.name ) then Toast( "C'est déjà le nom actuel" ) return end
                    Act().SaveSettings( v )
                    Toast( "Nom mis à jour" )
                end
            } )
        end )
    end
    Btn( "Journal des actions", "ghost", function()
        LogsModal( nil )
        Act().RequestGangLogs()
    end )
    if( d.me and d.me.isOwner ) then
        Btn( "Dissoudre la famille", "red", function()
            local sUp = SUI.Upper( g.name )
            Prompt( "Dissoudre la famille", "La suppression est définitive. Tapez " .. sUp .. " pour confirmer.", "", false, function( t )
                if( SUI.Upper( t ) ~= sUp ) then Toast( "Nom incorrect, dissolution annulée" ) return end
                Act().Disband()
            end )
        end )
    else
        Btn( "Quitter la famille", "red", function()
            Confirm( "Quitter la famille", "Êtes-vous sûr de vouloir quitter " .. tostring( g.name ) .. " ?", "Quitter", "red", function()
                Act().Leave()
            end )
        end )
    end
end

--[[ ---------------------------------------------------------------- page : membres ]]--

local function PaintSlotEmpty( self, w, h )
    draw.RoundedBox( R( 0.7 ), 0, 0, w, h, C.RowO )
    W.Dashed( 0, 0, w, h, K.SlotLine )
    local iA = R( 2.4 )
    local x = R( 0.7 )
    W.Dashed( x, (h - iA) / 2, iA, iA, K.SlotLine, R( 0.7 ) )
    local iI = R( 1.15 )
    SUI.DrawIcon( "userplus", x + (iA - iI) / 2, (h - iI) / 2, iI, C.Muted2 )
    local tx = x + iA + R( 0.7 )
    draw.SimpleText( "Place libre", Font( "bodyb" ), tx, h / 2 + R( 0.05 ), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    draw.SimpleText( "En attente d'un membre", Font( "small" ), tx, h / 2 + R( 0.1 ), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
end

local function PaintSlotBuy( self, w, h, f )
    if( self.bDis ) then f = 0 end
    local r = R( 0.7 )
    draw.RoundedBox( r, 0, 0, w, h, SUI.LerpColor( f, K.SlotBuyBg, K.SlotBuyBgH, self.cTmp ) )
    W.Dashed( 0, 0, w, h, SUI.LerpColor( f, K.SlotBuyLine, K.SlotBuyLineH, self.cTmp2 ) )
    local iA = R( 2.4 )
    local x = R( 0.7 )
    W.Circle( x + iA / 2, h / 2, iA / 2, K.GoldSoft )
    local iI = R( 1.15 )
    SUI.DrawIcon( "lock", x + (iA - iI) / 2, (h - iI) / 2, iI, C.Gold )
    local tx = x + iA + R( 0.7 )
    draw.SimpleText( SUI.Ellipsis( self.sTitle, Font( "smallb" ), w - tx - R( 0.6 ) ), Font( "smallb" ), tx, h / 2 + R( 0.05 ), C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    draw.SimpleText( SUI.Ellipsis( self.sSub, Font( "small" ), w - tx - R( 0.6 ) ), Font( "small" ), tx, h / 2 + R( 0.1 ), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
end

function Pages.members( vPage )
    local d = M.DATA
    local g = d.gang
    if( not g ) then return end
    local st = M.state
    local tPerms = (d.me and d.me.perms) or EMPTY
    local iCount = #(g.members or EMPTY)

    -- barre d'outils
    local vBar = W.Panel( vPage )
    vBar:Dock( TOP )
    vBar:SetTall( R( 2.3 ) )
    vBar:DockMargin( 0, 0, 0, R( 0.9 ) )

    local vSort = W.Button( vBar, "Tri : " .. ((st.sort == "desc") and "rang le plus bas" or "rang le plus élevé"), "ghost", nil, function()
        st.sort = (st.sort == "desc") and "asc" or "desc"
        RenderContent( false )
    end, 0.76 )
    vSort:Dock( LEFT )
    vSort:SizeToLabel()

    local vC1 = W.ChipPanel( vBar, iCount .. " / " .. tostring( g.maxMembers ) .. " membres", "default" )
    vC1:Dock( LEFT )
    vC1:DockMargin( R( 0.6 ), 0, 0, 0 )
    local vC2
    if( (g.maxMembers or 0) < (g.memberCap or 0) ) then
        local iFree = math.max( 0, g.memberCap - g.maxMembers )
        local s = (iFree > 1) and "s" or ""
        vC2 = W.ChipPanel( vBar, iFree .. " place" .. s .. " débloquable" .. s, "gold" )
    else
        vC2 = W.ChipPanel( vBar, "Famille au maximum (" .. tostring( g.memberCap ) .. ")", "green" )
    end
    vC2:Dock( LEFT )
    vC2:DockMargin( R( 0.6 ), 0, 0, 0 )

    if( tPerms.InvitePlayers ) then
        local vInv = W.Button( vBar, "Inviter un joueur", "go", "plus", InviteFlow, 0.76 )
        vInv:Dock( RIGHT )
        vInv:SizeToLabel()
    end

    local tMembers = SortedMembers( g.members, st.search )
    if( st.search ~= "" and #tMembers == 0 ) then
        W.Empty( vPage, "search", "Aucun membre trouvé", "Essayez une autre recherche." )
        return
    end

    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "members" )
    vScroll:Dock( FILL )
    local vGrid = vScroll:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 3 )
    vGrid:SetGap( R( 0.55 ) )
    vGrid:SetItemHeight( R( 3.5 ) )

    for _, m in ipairs( tMembers ) do
        MemberRow( vGrid, m, function() MemberCtx( m ) end )
    end
    if( st.search ~= "" ) then return end

    -- places libres (débloquées mais vides)
    for i = 1, math.max( 0, (g.maxMembers or 0) - iCount ) do
        local v = W.Panel( vGrid, PaintSlotEmpty )
        v:SetMouseInputEnabled( false )
    end

    -- achat d'une place (verrouillée)
    if( (g.maxMembers or 0) < (g.memberCap or 0) ) then
        local v = W.Click( vGrid, PaintSlotBuy, function()
            if( not tPerms.PurchaseUpgrades ) then Toast( "Tu n'as pas la permission d'acheter des places" ) return end
            if( g.maxMembers >= g.memberCap ) then Toast( "Famille déjà au maximum" ) return end
            if( not g.canAffordSlot ) then SuncoinModal() return end
            Confirm( "Acheter une place", "Débloquer une place de membre supplémentaire pour " .. tostring( g.slotPriceFmt ) .. " Suncoins ? (max " .. tostring( g.memberCap ) .. " membres)", "Acheter", "gold", function()
                Act().BuyMemberSlot()
            end )
        end )
        v.sTitle = "Acheter une place · " .. tostring( g.slotPriceFmt ) .. " Suncoins"
        if( g.canAffordSlot ) then
            v.sSub = "Agrandis ta famille · max " .. tostring( g.memberCap )
        elseif( not tPerms.PurchaseUpgrades ) then
            v.sSub = "Réservé aux membres autorisés"
        else
            v.sSub = "Suncoins insuffisants"
        end
        v.bDis = not g.canAffordSlot
        if( v.bDis ) then v:SetAlpha( 128 ) end
    end
end

--[[ ---------------------------------------------------------------- page : améliorations ]]--

local function PaintBoost( self, w, h )
    local bOn = self.bOn
    local r = R( 1 )
    draw.RoundedBox( r, 0, 0, w, h, bOn and K.BoostOnLine or K.BoostLine )
    W.Grad( r - 1, 1, 1, w - 2, h - 2, bOn and K.BoostOnMid or K.BoostMid, bOn and K.BoostOnL or K.BoostL, nil )
    local iBox = R( 2.6 )
    local x = R( 1 )
    draw.RoundedBox( R( 0.7 ), x, (h - iBox) / 2, iBox, iBox, bOn and K.BoostOnIco or K.BoostIco )
    local iI = R( 1.4 )
    SUI.DrawIcon( "zap", x + (iBox - iI) / 2, (h - iI) / 2, iI, bOn and C.Green or C.Gold )
    local tx = x + iBox + R( 0.9 )
    local iMax = w - tx - (self.iRightPad or 0) - R( 1 )
    draw.SimpleText( SUI.Ellipsis( self.sTitle, Font( "tab" ), iMax ), Font( "tab" ), tx, h / 2 + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    draw.SimpleText( SUI.Ellipsis( self.sSub, Font( "small" ), iMax ), Font( "small" ), tx, h / 2 + R( 0.15 ), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
end

local function BoostCard( vParent, b, tPerms )
    local v = W.Panel( vParent, PaintBoost )
    v:Dock( TOP )
    v:SetTall( R( 4.4 ) )
    v:DockMargin( 0, 0, 0, R( 1 ) )
    v:DockPadding( R( 1 ), R( 1 ), R( 1 ), R( 1 ) )
    v.bOn = b.active == true
    local sXp, sTerr, sDur = tostring( b.xpMult ), tostring( b.terrMult ), tostring( b.durationH )
    if( v.bOn ) then
        v.sTitle = "Boost actif · x" .. sXp .. " XP · x" .. sTerr .. " territoires"
        v.sSub = "Se termine dans " .. FmtDur( b.remaining )
    else
        v.sTitle = "Boost de famille"
        v.sSub = "x" .. sXp .. " XP et x" .. sTerr .. " récompenses de territoire pendant " .. sDur .. "h."
    end
    if( b.canBuy ) then
        local sLabel = (v.bOn and ("Prolonger " .. sDur .. "h") or "Activer") .. " · " .. tostring( b.priceFmt ) .. " Suncoins"
        local vBtn = W.Button( v, sLabel, "gold", nil, function()
            if( not tPerms.PurchaseUpgrades ) then Toast( "Tu n'as pas la permission d'acheter" ) return end
            if( not b.canAfford ) then SuncoinModal() return end
            Confirm( "Boost de famille", (v.bOn and "Prolonger" or "Activer") .. " le boost x" .. sXp .. " XP / x" .. sTerr .. " récompenses de territoire pendant " .. sDur .. "h pour " .. tostring( b.priceFmt ) .. " Suncoins ?", "Confirmer", "gold", function()
                Act().BuyBoost()
            end )
        end, 0.76 )
        vBtn:Dock( RIGHT )
        vBtn:SizeToLabel()
        W.Dim( vBtn, not b.canAfford )
        v.iRightPad = vBtn:GetWide() + R( 0.6 )
    end
    return v
end

local function PaintUpgTile( self, w, h )
    self.fHover = SUI.Approach( self.fHover, self:IsHovered() and 1 or 0, 14 )
    local cLine = self.bMax and K.MaxedLine or SUI.LerpColor( self.fHover, C.StrokeO, C.Stroke2O, self.cTmp )
    SUI.BoxStroke( R( 1 ), 0, 0, w, h, C.CardO, cLine )
    local p = R( 0.9 )
    local iS = R( 2.5 )
    W.DrawIconBox( self.mMat, p, p, iS, C.Card2O, "upgrade", C.Acc1 )
    local _, cx = W.DrawChip( self.sLevel, w - p, p + iS / 2, self.bMax and tChip.green or tChip.gold, true )
    local tx = p + iS + R( 0.65 )
    draw.SimpleText( SUI.Ellipsis( self.sName, Font( "tab" ), cx - tx - R( 0.5 ) ), Font( "tab" ), tx, p + iS / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

    local y = p + iS + R( 0.65 )
    if( self.iWrapW ~= w ) then
        self.iWrapW = w
        self.tDesc = SUI.Wrap( self.sDesc, Font( "small" ), w - p * 2, 2 )
    end
    local tDesc = self.tDesc
    for i = 1, #tDesc do
        draw.SimpleText( tDesc[i], Font( "small" ), p, y + (i - 1) * self.iLineH, C.Muted )
    end
    y = y + self.iLineH * 2 + R( 0.65 )

    local tRows = self.tStats
    local iRowH = R( 1.15 )
    SUI.BoxStroke( R( 0.65 ), p, y, w - p * 2, R( 0.55 ) * 2 + #tRows * iRowH, K.StatsBg, C.StrokeO )
    for i = 1, #tRows do
        local row = tRows[i]
        local ry = y + R( 0.55 ) + (i - 1) * iRowH + iRowH / 2
        draw.SimpleText( row[1], Font( "tiny" ), p + R( 0.7 ), ry, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        draw.SimpleText( row[2], Font( "bodyb" ), w - p - R( 0.7 ), ry, row[3], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
    end
end

function Pages.upgrades( vPage )
    local d = M.DATA
    local tPerms = (d.me and d.me.perms) or EMPTY
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "upgrades" )
    vScroll:Dock( FILL )

    if( d.boost ) then BoostCard( vScroll, d.boost, tPerms ) end
    Hero( vScroll, "upgrade", "Boutique de la famille", "Investis pour faire grandir ta famille : plus de banque, plus de membres, plus de rangs. Débloque tout son potentiel." )

    local tList = d.upgrades or EMPTY
    if( #tList == 0 ) then
        W.Empty( vScroll, "upgrade", "Aucune amélioration disponible", "Reviens plus tard !", R( 12 ) )
        return
    end

    local vGrid = vScroll:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 3 )
    vGrid:SetGap( R( 0.7 ) )
    vGrid:SetItemHeight( R( 15 ) )

    for _, u in ipairs( tList ) do
        local v = W.Panel( vGrid, PaintUpgTile )
        local p = R( 0.9 )
        v:DockPadding( p, p, p, p )
        v.fHover = 0
        v.cTmp = Color( 0, 0, 0 )
        v.bMax = u.isMax == true
        v.sName = tostring( u.name or "?" )
        v.sDesc = tostring( u.desc or "" )
        v.sLevel = "Niv. " .. tostring( u.level or 0 )
        v.iLineH = W.LineH( Font( "small" ), 1.35 )
        v.tStats = { { "ACTUEL", tostring( u.curFmt or "" ), C.Txt } }
        if( not v.bMax ) then v.tStats[#v.tStats+1] = { "PROCHAIN", tostring( u.nextFmt or "" ), C.Gold } end
        v.tStats[#v.tStats+1] = { "MAXIMUM", tostring( u.maxFmt or "" ), C.Txt }
        W.LoadMat( v, u.icon )

        local vBuy = W.Panel( v )
        vBuy:Dock( BOTTOM )
        vBuy:SetTall( R( 2.2 ) )
        if( v.bMax ) then
            W.WideChip( vBuy, "Au maximum", "green" ):Dock( FILL )
        else
            vBuy.PerformLayout = EvenLayout
            if( u.moneyEnabled ) then
                W.Dim( W.Button( vBuy, tostring( u.priceMoneyFmt ), "green", nil, function()
                    if( not tPerms.PurchaseUpgrades ) then Toast( "Tu n'as pas la permission d'acheter des améliorations" ) return end
                    if( not u.canAffordMoney ) then Toast( "Argent insuffisant" ) return end
                    Confirm( "Améliorer : " .. v.sName, "Acheter cette amélioration pour " .. tostring( u.priceMoneyFmt ) .. " ?", "Acheter", "green", function()
                        Act().BuyShopUpgrade( u.key, 0 )
                    end )
                end, 0.76 ), not u.canAffordMoney )
            end
            if( u.sunEnabled ) then
                W.Dim( W.Button( vBuy, tostring( u.priceSunFmt ) .. " Suncoins", "gold", nil, function()
                    if( not tPerms.PurchaseUpgrades ) then Toast( "Tu n'as pas la permission d'acheter des améliorations" ) return end
                    if( not u.canAffordSun ) then SuncoinModal() return end
                    Confirm( "Améliorer : " .. v.sName, "Acheter cette amélioration pour " .. tostring( u.priceSunFmt ) .. " Suncoins ?", "Acheter", "gold", function()
                        Act().BuyShopUpgrade( u.key, 1 )
                    end )
                end, 0.76 ), not u.canAffordSun )
            end
        end
    end
end

--[[ ---------------------------------------------------------------- pages : craft / voitures ]]--

-- Tuile compacte 4 colonnes : icône, nom (2 lignes), pastille, catégorie, valeurs empilées
local function PaintCompactTile( self, w, h )
    self.fHover = SUI.Approach( self.fHover, self:IsHovered() and 1 or 0, 14 )
    local r = R( 1 )
    if( self.bLocked ) then
        draw.RoundedBox( r, 0, 0, w, h, C.CardO )
        W.Dashed( 0, 0, w, h, K.LockedLine, R( 0.8 ) )
    else
        SUI.BoxStroke( r, 0, 0, w, h, C.CardO, self.bMaxed and K.MaxedLine or SUI.LerpColor( self.fHover, C.StrokeO, C.Stroke2O, self.cTmp ) )
    end
    local p = R( 0.7 )
    local iS = R( 2.1 )
    W.DrawIconBox( nil, p, p, iS, C.Card2O, self.sIcon, C.Acc1, R( 1.1 ) )
    local _, cx = W.DrawChip( self.sChip, w - p, p + iS / 2, self.tChipStyle, true, self.sChipIcon )
    local tx = p + iS + R( 0.5 )
    local iNameW = math.max( R( 2 ), cx - tx - R( 0.4 ) )
    if( self.iWrapW ~= iNameW ) then
        self.iWrapW = iNameW
        self.tName = SUI.Wrap( self.sName, Font( "bodyb" ), iNameW, 2 )
    end
    local tName = self.tName
    local iNH = draw.GetFontHeight( Font( "bodyb" ) )
    local ny = p + (iS - #tName * iNH) / 2
    for i = 1, #tName do
        draw.SimpleText( tName[i], Font( "bodyb" ), tx, ny + (i - 1) * iNH, C.Txt )
    end
    local y = p + iS + R( 0.4 )
    if( self.sCat ) then
        draw.SimpleText( SUI.Ellipsis( self.sCat, Font( "tiny" ), w - p * 2 ), Font( "tiny" ), p, y, C.Muted2 )
    end
    y = y + R( 1.2 )
    local tRows = self.tStats
    local iRowH = R( 1.85 )
    SUI.BoxStroke( R( 0.65 ), p, y, w - p * 2, R( 0.5 ) * 2 + #tRows * iRowH, K.StatsBg, C.StrokeO )
    for i = 1, #tRows do
        local row = tRows[i]
        local ry = y + R( 0.5 ) + (i - 1) * iRowH
        draw.SimpleText( row[1], Font( "tiny" ), p + R( 0.55 ), ry + R( 0.1 ), C.Muted2 )
        draw.SimpleText( SUI.Ellipsis( row[2], Font( "bodyb" ), w - p * 2 - R( 1.1 ) ), Font( "bodyb" ), p + R( 0.55 ), ry + iRowH - R( 0.1 ), row[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    end
end

local function CompactTile( vGrid, t )
    local v = W.Panel( vGrid, PaintCompactTile )
    local p = R( 0.7 )
    v:DockPadding( p, p, p, p )
    v.fHover = 0
    v.cTmp = Color( 0, 0, 0 )
    v.sIcon = t.icon
    v.sName = tostring( t.name or "?" )
    v.sCat = (t.cat and t.cat ~= "") and SUI.Upper( t.cat ) or nil
    v.bLocked = t.locked
    v.bMaxed = t.maxed
    v.sChip = t.locked and "Verrouillée" or "Débloquée"
    v.sChipIcon = (not t.locked) and "check" or nil
    v.tChipStyle = t.locked and tChip.default or tChip.green
    v.tStats = t.stats
    return v
end

function Pages.craft( vPage )
    local d = M.DATA
    local g = d.gang
    if( not g ) then W.Empty( vPage, "weapon", "Aucune famille", "" ) return end
    local tPerms = (d.me and d.me.perms) or EMPTY
    local bCan = tPerms.CraftWeapons and true or false
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "craft" )
    vScroll:Dock( FILL )

    Hero( vScroll, "weapon", "Armurerie de la famille", "Débloque une arme pour toute la famille avec des Suncoins, puis fabrique-la autant de fois que tu veux en dépensant la banque de la famille.", tostring( g.moneyFmt ) )
    Notice( vScroll, "bell", "Ces armes ne sont PAS celles de la boutique permanente : ce sont des versions différentes, avec leurs propres statistiques (voir les dégâts ci-dessous).", K.NoticeBg, K.NoticeLine, C.Gold )
    if( not bCan ) then
        Notice( vScroll, "lock", "Ton rang n'a pas la permission de débloquer ni fabriquer des armes.", K.WarnBg, K.WarnLine, C.Acc3 )
    end

    local tList = d.craft or EMPTY
    if( #tList == 0 ) then
        W.Empty( vScroll, "weapon", "Aucune arme disponible", "Reviens plus tard !", R( 12 ) )
        return
    end

    local vGrid = vScroll:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 4 )
    vGrid:SetGap( R( 0.6 ) )
    vGrid:SetItemHeight( R( 12.8 ) )

    for _, wp in ipairs( tList ) do
        local bLocked = not wp.unlocked
        local tStats = {}
        if( wp.damage ~= nil ) then tStats[#tStats+1] = { "DÉGÂTS", tostring( wp.damage ), C.Txt } end
        if( bLocked ) then
            tStats[#tStats+1] = { "DÉBLOCAGE", tostring( wp.unlockCostFmt ) .. " Suncoins", C.Gold }
        else
            tStats[#tStats+1] = { "FABRICATION", tostring( wp.priceFmt ), C.Green }
        end
        local v = CompactTile( vGrid, { icon = "weapon", name = wp.name, cat = wp.category, locked = bLocked,
            maxed = not (wp.canAfford or wp.canAffordUnlock), stats = tStats } )
        local vBtn
        if( bLocked ) then
            vBtn = W.Button( v, "Débloquer", "gold", "lock", function()
                if( not tPerms.CraftWeapons ) then Toast( "Tu n'as pas la permission de débloquer des armes" ) return end
                if( not wp.canAffordUnlock ) then SuncoinModal() return end
                Confirm( "Débloquer : " .. tostring( wp.name ), "Débloquer cette arme pour toute la famille pour " .. tostring( wp.unlockCostFmt ) .. " Suncoins ? Ensuite, chaque membre pourra la fabriquer pour " .. tostring( wp.priceFmt ) .. ".", "Débloquer", "gold", function()
                    Act().CraftUnlock( wp.class )
                end )
            end, 0.76 )
            W.Dim( vBtn, not (wp.canAffordUnlock and bCan) )
        else
            vBtn = W.Button( v, "Fabriquer", "green", nil, function()
                if( not tPerms.CraftWeapons ) then Toast( "Tu n'as pas la permission de fabriquer des armes" ) return end
                if( not wp.canAfford ) then Toast( "La banque de la famille est insuffisante" ) return end
                Confirm( "Fabriquer : " .. tostring( wp.name ), "Payer " .. tostring( wp.priceFmt ) .. " depuis la banque de la famille pour recevoir cette arme ?", "Fabriquer", "green", function()
                    Act().CraftWeapon( wp.class )
                end )
            end, 0.76 )
            W.Dim( vBtn, not (wp.canAfford and bCan) )
        end
        vBtn:Dock( BOTTOM )
        vBtn:SetTall( R( 2.2 ) )
    end
end

function Pages.cars( vPage )
    local d = M.DATA
    local g = d.gang
    if( not g ) then W.Empty( vPage, "car", "Aucune famille", "" ) return end
    local tPerms = (d.me and d.me.perms) or EMPTY
    local bCan = tPerms.SpawnCars and true or false
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "cars" )
    vScroll:Dock( FILL )

    Hero( vScroll, "car", "Garage de la famille", "Débloque une voiture pour toute la famille avec des Suncoins. Ensuite, rends-toi au PNJ Garage pour la faire apparaître en payant la banque de la famille.", tostring( g.moneyFmt ) )
    if( not bCan ) then
        Notice( vScroll, "lock", "Ton rang n'a pas la permission de débloquer ni faire apparaître de voitures.", K.WarnBg, K.WarnLine, C.Acc3 )
    end

    local tList = d.cars or EMPTY
    if( #tList == 0 ) then
        W.Empty( vScroll, "car", "Aucune voiture disponible", "Reviens plus tard !", R( 12 ) )
        return
    end

    local vGrid = vScroll:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 4 )
    vGrid:SetGap( R( 0.6 ) )
    vGrid:SetItemHeight( R( 10.9 ) )

    for _, c in ipairs( tList ) do
        local bLocked = not c.unlocked
        local tStats = bLocked and { { "DÉBLOCAGE", tostring( c.unlockCostFmt ) .. " Suncoins", C.Gold } } or { { "APPARITION", tostring( c.spawnPriceFmt ), C.Green } }
        local v = CompactTile( vGrid, { icon = "car", name = c.name, cat = c.category, locked = bLocked, maxed = not bLocked, stats = tStats } )
        if( bLocked ) then
            local vBtn = W.Button( v, "Débloquer", "gold", "lock", function()
                if( not tPerms.SpawnCars ) then Toast( "Tu n'as pas la permission de débloquer des voitures" ) return end
                if( not c.canAffordUnlock ) then SuncoinModal() return end
                Confirm( "Débloquer : " .. tostring( c.name ), "Débloquer cette voiture pour toute la famille pour " .. tostring( c.unlockCostFmt ) .. " Suncoins ? Ensuite, elle sera disponible au PNJ Garage pour " .. tostring( c.spawnPriceFmt ) .. " l'apparition.", "Débloquer", "gold", function()
                    Act().CarUnlock( c.class )
                end )
            end, 0.76 )
            vBtn:Dock( BOTTOM )
            vBtn:SetTall( R( 2.2 ) )
            W.Dim( vBtn, not (c.canAffordUnlock and bCan) )
        else
            local vHint = W.WideChip( v, "Au PNJ Garage", "green", "car", K.GarageHint )
            vHint:Dock( BOTTOM )
            vHint:SetTall( R( 2.2 ) )
        end
    end
end

--[[ ---------------------------------------------------------------- page : succès ]]--

local function PaintAchTile( self, w, h )
    local r = R( 1 )
    SUI.BoxStroke( r, 0, 0, w, h, self.bDone and K.AchDoneBg or C.CardO, self.bDone and K.MaxedLine or C.StrokeO )
    local p = R( 0.9 )
    local iS = R( 2.5 )
    W.DrawIconBox( self.mMat, p, p, iS, C.Card2O, "trophy", C.Gold )
    local _, cx = W.DrawChip( self.sChip, w - p, p + iS / 2, self.bDone and tChip.green or tChip.gold, true, self.bDone and "check" or nil )
    local tx = p + iS + R( 0.65 )
    local iMax = cx - tx - R( 0.5 )
    if( self.sTier ) then
        draw.SimpleText( SUI.Ellipsis( self.sName, Font( "tab" ), iMax ), Font( "tab" ), tx, p + iS / 2 + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( SUI.Ellipsis( self.sTier, Font( "tiny" ), iMax ), Font( "tiny" ), tx, p + iS / 2 + R( 0.1 ), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    else
        draw.SimpleText( SUI.Ellipsis( self.sName, Font( "tab" ), iMax ), Font( "tab" ), tx, p + iS / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    local y = p + iS + R( 0.6 )
    if( self.iWrapW ~= w ) then
        self.iWrapW = w
        self.tDesc = SUI.Wrap( self.sDesc, Font( "small" ), w - p * 2, 2 )
    end
    local tDesc = self.tDesc
    for i = 1, #tDesc do
        draw.SimpleText( tDesc[i], Font( "small" ), p, y + (i - 1) * self.iLineH, C.Muted )
    end
    y = y + self.iLineH * 2 + R( 0.6 )

    -- barre de progression avec textes
    local bh = R( 1 )
    W.DrawBar( p, y, w - p * 2, bh, self.fPct, self.bDone )
    local sF = Font( "tiny" )
    draw.SimpleText( self.sProgress, sF, p + R( 0.55 ) + 1, y + bh / 2 + 1, K.TextShadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    draw.SimpleText( self.sProgress, sF, p + R( 0.55 ), y + bh / 2, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    if( self.sPct ) then
        draw.SimpleText( self.sPct, sF, w - p - R( 0.55 ) + 1, y + bh / 2 + 1, K.TextShadow, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
        draw.SimpleText( self.sPct, sF, w - p - R( 0.55 ), y + bh / 2, C.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
    end
    y = y + bh + R( 0.6 )

    -- récompenses
    local tRew = self.tRewards
    if( tRew and #tRew > 0 ) then
        local cy = y + R( 0.6 )
        local rx = p + draw.SimpleText( "RÉCOMPENSE :", sF, p, cy, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER ) + R( 0.4 )
        for i = 1, #tRew do
            local t = tRew[i]
            if( rx + W.ChipWide( t[1] ) > w - p ) then break end
            local cw = W.DrawChip( t[1], rx, cy, t[2], false )
            rx = rx + cw + R( 0.35 )
        end
    end
end

function Pages.achievements( vPage )
    local tList = M.DATA.achievements or EMPTY
    if( #tList == 0 ) then
        W.Empty( vPage, "trophy", "Aucun succès configuré", "" )
        return
    end
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "achievements" )
    vScroll:Dock( FILL )
    local vGrid = vScroll:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 3 )
    vGrid:SetGap( R( 0.7 ) )
    vGrid:SetItemHeight( R( 10.8 ) )

    for _, a in ipairs( tList ) do
        local v = W.Panel( vGrid, PaintAchTile )
        v.bDone = a.allDone == true
        v.sName = tostring( a.name or "?" )
        v.sTier = (not v.bDone) and tostring( a.tierName or "" ) or nil
        v.sChip = v.bDone and "Terminé" or (tostring( a.done or 0 ) .. " / " .. tostring( a.total or 0 ))
        v.sDesc = tostring( a.desc or "" )
        v.iLineH = W.LineH( Font( "small" ), 1.4 )
        if( v.bDone ) then
            v.fPct = 1
            v.sProgress = "Chaîne complétée"
        else
            v.fPct = math.Clamp( (tonumber( a.pct ) or 0) / 100, 0, 1 )
            v.sProgress = tostring( a.progressText or "" )
            v.sPct = tostring( a.pct or 0 ) .. "%"
            v.tRewards = {}
            for _, rw in ipairs( a.rewards or EMPTY ) do
                local c = CSS( rw.color )
                v.tRewards[#v.tRewards+1] = { tostring( rw.text or "" ), { SUI.Alpha( c, 38 ), c } }
            end
        end
        W.LoadMat( v, a.icon )
    end
end

--[[ ---------------------------------------------------------------- page : guerres ]]--

function Pages.associations( vPage )
    local a = M.DATA.assoc or EMPTY
    HintRow( vPage, "Recherche : tapez Entrée dans la barre du haut" )
    local tGangs = M.state.assocs or EMPTY
    if( #tGangs == 0 ) then
        W.Empty( vPage, "swords", "Aucune famille trouvée", "Essayez une autre recherche." )
        return
    end
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "associations" )
    vScroll:Dock( FILL )
    for _, gg in ipairs( tGangs ) do
        local bWar = gg.status == "War"
        local v = GangRow( vScroll, gg, { bWar and { "En guerre", tChip.red } or { "Neutre", tChip.default } } )
        v:DockPadding( R( 0.9 ), R( 1.05 ), R( 0.9 ), R( 1.05 ) )
        if( a.canRequest ) then
            local vBtn
            if( bWar ) then
                vBtn = W.Button( v, "Cesser la guerre", "ghost", nil, function()
                    Confirm( "Cesser la guerre", "Souhaitez-vous mettre fin à la guerre avec " .. tostring( gg.name ) .. " ?", "Cesser", "red", function()
                        Act().AssocDissolve( gg.id )
                    end )
                end, 0.76 )
            else
                vBtn = W.Button( v, "Déclarer la guerre", "red", nil, function()
                    Confirm( "Déclaration de guerre", "Êtes-vous sûr de vouloir déclarer la guerre à " .. tostring( gg.name ) .. " ?", "Déclarer", "red", function()
                        Act().AssocRequest( "War", gg.id )
                    end )
                end, 0.76 )
            end
            vBtn:Dock( RIGHT )
            vBtn:SizeToLabel()
            v.iRightPad = vBtn:GetWide() + R( 0.6 )
        end
    end
end

--[[ ---------------------------------------------------------------- page : classements ]]--

local function PaintLbCol( self, w, h )
    local r = R( 1 )
    SUI.BoxStroke( r, 0, 0, w, h, C.CardO, C.StrokeO )
    local iHead = R( 3 )
    surface.SetDrawColor( C.StrokeO )
    surface.DrawRect( 1, iHead - 1, w - 2, 1 )
    draw.RoundedBox( R( 0.15 ), R( 1 ), (iHead - R( 1.3 )) / 2, R( 0.28 ), R( 1.3 ), self.cColor )
    draw.SimpleText( SUI.Ellipsis( self.sName, Font( "tab" ), w - R( 2.8 ) ), Font( "tab" ), R( 1.6 ), iHead / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

local function PaintLbRow( self, w, h )
    local r = R( 0.6 )
    local iRank = self.iRank
    if( iRank == 1 ) then
        draw.RoundedBox( r, 0, 0, w, h, self.bMine and C.Acc2 or K.LbGoldLine )
        W.Grad( r - 1, 1, 1, w - 2, h - 2, K.LbRow, K.LbGold, nil )
    elseif( iRank == 2 or iRank == 3 ) then
        if( self.bMine ) then draw.RoundedBox( r, 0, 0, w, h, C.Acc2 ) end
        W.Grad( r - 1, 1, 1, w - 2, h - 2, K.LbRow, (iRank == 2) and K.LbSilver or K.LbBronze, nil )
    elseif( self.bMine ) then
        SUI.BoxStroke( r, 0, 0, w, h, K.LbRow, C.Acc2 )
    else
        draw.RoundedBox( r, 0, 0, w, h, K.LbRow )
    end
    local cRank = (iRank == 1 and C.Gold) or (iRank == 2 and C.Silver) or (iRank == 3 and C.Bronze) or C.Muted2
    local x = R( 0.55 )
    draw.SimpleText( self.sRank, Font( "bodyb" ), x + R( 0.7 ), h / 2, cRank, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    x = x + R( 1.4 ) + R( 0.55 )
    local iA = R( 1.9 )
    W.DrawGangAva( self.mMat, self.sIni, x, (h - iA) / 2, iA, R( 0.5 ), "smallb" )
    local vw = draw.SimpleText( self.sValue, Font( "smallb" ), w - R( 0.55 ), h / 2, self.cColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
    local tx = x + iA + R( 0.55 )
    draw.SimpleText( SUI.Ellipsis( self.sName, Font( "smallb" ), w - R( 0.55 ) - vw - R( 0.5 ) - tx ), Font( "smallb" ), tx, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

function Pages.leaderboards( vPage )
    local tList = M.DATA.leaderboards or EMPTY
    if( #tList == 0 ) then
        W.Empty( vPage, "chart", "Aucun classement configuré", "" )
        return
    end
    local iRowH, iGap = R( 2.75 ), R( 0.35 )
    local iMaxRows = 0
    for _, b in ipairs( tList ) do iMaxRows = math.max( iMaxRows, #(b.rows or EMPTY) ) end
    local iBody = (iMaxRows > 0) and (iMaxRows * (iRowH + iGap) - iGap) or R( 5 )

    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "leaderboards" )
    vScroll:Dock( FILL )
    local vGrid = vScroll:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( math.min( #tList, 3 ) )
    vGrid:SetGap( R( 0.9 ) )
    vGrid:SetItemHeight( R( 3 ) + R( 0.55 ) * 2 + iBody )

    for _, b in ipairs( tList ) do
        local vCol = W.Panel( vGrid, PaintLbCol )
        vCol.sName = tostring( b.name or "?" )
        vCol.cColor = CSS( b.color )
        vCol:DockPadding( R( 0.55 ), R( 3 ) + R( 0.55 ), R( 0.55 ), R( 0.55 ) )
        local tRows = b.rows or EMPTY
        if( #tRows == 0 ) then
            local vE = W.Panel( vCol, function( self, w, h )
                draw.SimpleText( "Aucune famille classée", Font( "small" ), w / 2, h / 2, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end )
            vE:Dock( FILL )
        end
        for _, row in ipairs( tRows ) do
            local v = W.Panel( vCol, PaintLbRow )
            v:Dock( TOP )
            v:SetTall( iRowH )
            v:DockMargin( 0, 0, 0, iGap )
            v.iRank = tonumber( row.rank ) or 0
            v.sRank = tostring( row.rank or "?" )
            v.bMine = row.isMine == true
            v.sName = row.gangName and tostring( row.gangName ) or ("Famille " .. tostring( row.gangId ))
            v.sIni = row.gangName and Initial( row.gangName ) or "?"
            v.sValue = tostring( row.valueText or "" )
            v.cColor = vCol.cColor
            W.LoadMat( v, row.gangIcon )
        end
    end
end

--[[ ---------------------------------------------------------------- page : territoires ]]--

local function PaintTerrTile( self, w, h )
    SUI.BoxStroke( R( 1 ), 0, 0, w, h, C.CardO, self.bClaimed and K.MaxedLine or C.StrokeO )
    local p = R( 0.9 )
    local iS = R( 2.5 )
    W.DrawIconBox( nil, p, p, iS, C.Card2O, "flag", self.cColor )
    local _, cx = W.DrawChip( self.bClaimed and "Capturé" or "Libre", w - p, p + iS / 2, self.bClaimed and tChip.green or tChip.red, true )
    local tx = p + iS + R( 0.65 )
    draw.SimpleText( SUI.Ellipsis( self.sName, Font( "tab" ), cx - tx - R( 0.5 ) ), Font( "tab" ), tx, p + iS / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

    local y = p + iS + R( 0.65 )
    local iA = R( 2.6 )
    W.DrawGangAva( self.mMat, self.sIni, p, y, iA, R( 0.8 ), "tab" )
    local wx = p + iA + R( 0.6 )
    draw.SimpleText( SUI.Ellipsis( self.sGang, Font( "bodyb" ), w - wx - p ), Font( "bodyb" ), wx, y + iA / 2 + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
    draw.SimpleText( SUI.Ellipsis( self.sSub, Font( "tiny" ), w - wx - p ), Font( "tiny" ), wx, y + iA / 2 + R( 0.1 ), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

    -- récompenses (pastilles sur deux lignes au plus)
    local cy = y + iA + R( 0.65 ) + R( 0.6 )
    local rx = p
    local tRew = self.tRewards
    local iLine = 1
    for i = 1, #tRew do
        local t = tRew[i]
        local cw = W.ChipWide( t[1] )
        if( rx > p and rx + cw > w - p ) then
            if( iLine >= 2 ) then break end
            iLine = iLine + 1
            rx = p
            cy = cy + R( 1.6 )
        end
        rx = rx + W.DrawChip( t[1], rx, cy, t[2], false ) + R( 0.35 )
    end
end

function Pages.territories( vPage )
    local tList = M.DATA.territories or EMPTY
    if( #tList == 0 ) then
        W.Empty( vPage, "flag", "Aucune zone définie", "Un admin doit délimiter les zones avec l'outil Territory Placer." )
        return
    end
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "territories" )
    vScroll:Dock( FILL )
    local vGrid = vScroll:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 3 )
    vGrid:SetGap( R( 0.7 ) )
    vGrid:SetItemHeight( R( 10.6 ) )

    for _, t in ipairs( tList ) do
        local v = W.Panel( vGrid, PaintTerrTile )
        v.bClaimed = t.claimed == true
        v.sName = tostring( t.name or "?" )
        v.cColor = CSS( t.color )
        v.sGang = t.gangName and tostring( t.gangName ) or "Aucune famille"
        v.sIni = t.gangName and Initial( t.gangName ) or "-"
        v.sSub = v.bClaimed and ("Contrôle · " .. tostring( t.claimedAgo or "" )) or "Zone non contrôlée"
        v.tRewards = {}
        for _, rw in ipairs( t.rewards or EMPTY ) do
            local c = CSS( rw.color )
            v.tRewards[#v.tRewards+1] = { tostring( rw.text or "" ), { SUI.Alpha( c, 38 ), c } }
        end
        if( t.rewardEvery ) then v.tRewards[#v.tRewards+1] = { "/ " .. tostring( t.rewardEvery ), tChip.default } end
        W.LoadMat( v, t.gangIcon )
    end
end

--[[ ---------------------------------------------------------------- page : rangs ]]--

local function ShowSave( bShow, fnReset, fnSave )
    local v = M and M.vSave
    if( not IsValid( v ) ) then return end
    v:SetVisible( bShow )
    if( bShow ) then
        v.fnReset, v.fnSave = fnReset or v.fnReset, fnSave or v.fnSave
        v:MoveToFront()
        M.vMain:InvalidateLayout()
    end
end

-- Copie éditable des rangs (initRoles) : couleurs en Color, perms toujours { clef = true }
local function InitRoles()
    local st = M.state
    if( st.roles ) then return end
    st.roles = {}
    for _, r in ipairs( (M.DATA.gang and M.DATA.gang.roles) or EMPTY ) do
        local tPerms = {}
        if( istable( r.perms ) ) then
            for k, v in pairs( r.perms ) do
                if( v ) then tPerms[k] = true end
            end
        end
        local c = r.color or EMPTY
        st.roles[#st.roles+1] = { name = tostring( r.name or "?" ), color = Color( c.r or 189, c.g or 195, c.b or 199 ), perms = tPerms }
    end
    st.rolesDirty = false
    st.rkSel = 1
end

-- Annuler / Enregistrer de la barre de sauvegarde des rangs
local function RanksReset()
    if( not M ) then return end
    M.state.roles = nil
    M.state.rolesDirty = false
    ShowSave( false )
    RenderContent( false, true )
end

local function RanksSave()
    if( not M ) then return end
    Act().SaveRoles( M.state.roles )
    M.state.rolesDirty = false
    ShowSave( false )
    Toast( "Rangs sauvegardés" )
end

local function RanksDirty()
    M.state.rolesDirty = true
    ShowSave( true, RanksReset, RanksSave )
end

local function PaintRankItem( self, w, h, f )
    local r = R( 0.7 )
    if( self.bOn ) then
        SUI.BoxStroke( r, 0, 0, w, h, C.Card2O, C.Acc2 )
    else
        SUI.BoxStroke( r, 0, 0, w, h, C.CardO, SUI.LerpColor( f, C.StrokeO, C.Stroke2O, self.cTmp ) )
    end
    local iSw = R( 0.9 )
    local x = R( 0.7 )
    draw.RoundedBox( R( 0.3 ), x, (h - iSw) / 2, iSw, iSw, self.tRole.color )
    local tx = x + iSw + R( 0.6 )
    draw.SimpleText( SUI.Ellipsis( self.tRole.name, Font( "bodyb" ), w - tx - R( 2.2 ) ), Font( "bodyb" ), tx, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

local function PaintArrow( self, w, h, f )
    draw.RoundedBox( R( 0.3 ), 0, 0, w, h, SUI.LerpColor( f, C.Card2O, C.Stroke2O, self.cTmp ) )
    local iI = math.min( w, h ) - 2
    SUI.DrawIcon( self.sIcon, (w - iI) / 2, (h - iI) / 2, iI, SUI.LerpColor( f, C.Muted, C.Txt, self.cTmp2 ) )
end

local function PaintRkPromo( self, w, h, f )
    if( self.bDis ) then f = 0 end
    local r = R( 0.85 )
    draw.RoundedBox( r, 0, 0, w, h, K.PromoMid )
    W.Grad( r, 0, 0, w, h, K.PromoMid, SUI.LerpColor( f, K.PromoL, K.PromoLineH, self.cTmp ), nil )
    W.Dashed( 0, 0, w, h, SUI.LerpColor( f, K.PromoLine, K.PromoLineH, self.cTmp2 ), R( 0.6 ) )
    local p = R( 0.75 )
    local iB = R( 2.2 )
    draw.RoundedBox( R( 0.6 ), p, p, iB, iB, K.PromoIco )
    local iI = R( 1.1 )
    SUI.DrawIcon( "lock", p + (iB - iI) / 2, p + (iB - iI) / 2, iI, C.Gold )
    local tx = p + iB + R( 0.6 )
    local y = p
    draw.SimpleText( "Débloque un rang", Font( "bodyb" ), tx, y, C.Gold )
    y = y + draw.GetFontHeight( Font( "bodyb" ) ) + R( 0.1 )
    if( self.iWrapW ~= w ) then
        self.iWrapW = w
        self.tLines = SUI.Wrap( "Crée des rôles sur-mesure et hiérarchise ta famille.", Font( "small" ), w - tx - p, 3 )
    end
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], Font( "small" ), tx, y + (i - 1) * self.iLineH, C.Muted )
    end
    y = y + #tLines * self.iLineH + R( 0.35 )
    local iC = R( 0.9 )
    SUI.DrawIcon( "coin", tx, y, iC, C.Gold )
    draw.SimpleText( self.sPrice, Font( "smallb" ), tx + iC + R( 0.25 ), y + iC / 2, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

local function PaintToggle( self, w, h, f )
    self.fKnob = SUI.Approach( self.fKnob or (self.bOn and 1 or 0), self.bOn and 1 or 0, 16 )
    local tw, th = R( 2.6 ), R( 1.35 )
    local x, y = w - tw, (h - th) / 2
    draw.RoundedBox( math.floor( th / 2 ), x, y, tw, th, self.bOn and C.Acc2 or K.ToggleOff )
    local iK = R( 1 )
    local kx = x + R( 0.18 ) + self.fKnob * (tw - iK - R( 0.36 ))
    W.Circle( kx + iK / 2, y + th / 2, iK / 2, C.White )
end

local function PaintPermRow( self, w, h )
    draw.RoundedBox( R( 0.6 ), 0, 0, w, h, C.RowO )
    draw.SimpleText( SUI.Ellipsis( self.sLabel, Font( "body" ), w - R( 4.5 ) ), Font( "body" ), R( 0.7 ), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

local function PaintSwatch( self, w, h, f )
    local iR = math.floor( math.min( w, h ) / 2 )
    if( self.bOn ) then W.Circle( w / 2, h / 2, iR, C.White ) end
    W.Circle( w / 2, h / 2, iR - (self.bOn and R( 0.18 ) or 0) - math.Round( f * 1 ), self.cCol )
end

local function PaletteLayout( self, w )
    local iS, iGap = R( 1.7 ), R( 0.45 )
    local x, y = 0, 0
    for _, v in ipairs( self:GetChildren() ) do
        if( x > 0 and x + iS > w ) then x, y = 0, y + iS + iGap end
        v:SetPos( x, y )
        v:SetSize( iS, iS )
        x = x + iS + iGap
    end
    local iH = y + iS
    if( self:GetTall() ~= iH ) then self:SetTall( iH ) end
end

function Pages.ranks( vPage )
    local d = M.DATA
    local g = d.gang
    if( not g ) then return end
    local st = M.state
    local tPerms = (d.me and d.me.perms) or EMPTY
    InitRoles()
    local tRoles = st.roles
    if( st.rkSel > #tRoles ) then st.rkSel = math.max( 1, #tRoles ) end

    local function Rerender() RenderContent( false, true ) end

    -- colonne des rangs
    local vLeft = W.Panel( vPage )
    vLeft:Dock( LEFT )
    vLeft:SetWide( R( 14 ) )
    vLeft:DockMargin( 0, 0, R( 0.9 ), 0 )
    local vSide = Track( vLeft:Add( "SUI.Scroll" ), "ranks.side" )
    vSide:Dock( FILL )

    local vHead = W.Panel( vSide )
    vHead:Dock( TOP )
    vHead:SetTall( R( 1.9 ) )
    vHead.sCount = #tRoles .. " / " .. tostring( g.maxRanks )
    vHead.Paint = function( self, w, h )
        draw.SimpleText( "RANGS", Font( "tiny" ), R( 0.3 ), h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        draw.SimpleText( self.sCount, Font( "tiny" ), w - R( 0.3 ), h / 2, C.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
    end

    for i, r in ipairs( tRoles ) do
        local v = W.Click( vSide, PaintRankItem, function()
            st.rkSel = i
            Rerender()
        end )
        v:Dock( TOP )
        v:SetTall( R( 2.6 ) )
        v:DockMargin( 0, 0, 0, R( 0.4 ) )
        v.tRole = r
        v.bOn = (i == st.rkSel)

        local vMv = W.Panel( v )
        vMv:Dock( RIGHT )
        vMv:SetWide( R( 1.15 ) )
        vMv:DockMargin( 0, R( 0.3 ), R( 0.6 ), R( 0.3 ) )
        if( i > 1 ) then
            local vUp = W.Click( vMv, PaintArrow, function()
                tRoles[i - 1], tRoles[i] = tRoles[i], tRoles[i - 1]
                if( st.rkSel == i ) then st.rkSel = i - 1 elseif( st.rkSel == i - 1 ) then st.rkSel = i end
                RanksDirty()
                Rerender()
            end )
            vUp:Dock( TOP )
            vUp:SetTall( R( 0.95 ) )
            vUp.sIcon = "chevu"
        end
        if( i < #tRoles ) then
            local vDn = W.Click( vMv, PaintArrow, function()
                tRoles[i + 1], tRoles[i] = tRoles[i], tRoles[i + 1]
                if( st.rkSel == i ) then st.rkSel = i + 1 elseif( st.rkSel == i + 1 ) then st.rkSel = i end
                RanksDirty()
                Rerender()
            end )
            vDn:Dock( BOTTOM )
            vDn:SetTall( R( 0.95 ) )
            vDn.sIcon = "chev"
        end
    end

    -- pied : ajout tant qu'il reste des rangs débloqués, sinon carte promo
    local bCanAdd = #tRoles < (g.maxRanks or 0)
    if( bCanAdd ) then
        local vAdd = W.Button( vSide, "Nouveau rang", "ghost", "plus", function()
            if( #st.roles >= (g.maxRanks or 0) ) then Toast( "Débloque un rang supplémentaire pour en créer plus" ) return end
            st.roles[#st.roles+1] = { name = "Nouveau rang", color = Color( 189, 195, 199 ), perms = {} }
            st.rkSel = #st.roles
            RanksDirty()
            Rerender()
        end, 0.76 )
        vAdd:Dock( TOP )
        vAdd:SetTall( R( 2.2 ) )
        vAdd:DockMargin( 0, R( 0.1 ), 0, 0 )
    end
    if( not bCanAdd and (g.maxRanks or 0) < (g.rankCap or 0) ) then
        local vPromo = W.Click( vSide, PaintRkPromo, function()
            if( not tPerms.PurchaseUpgrades ) then Toast( "Tu n'as pas la permission d'acheter des rangs" ) return end
            if( g.maxRanks >= g.rankCap ) then Toast( "Nombre de rangs maximum atteint" ) return end
            if( not g.canAffordRank ) then SuncoinModal() return end
            Confirm( "Débloquer un rang", "Débloquer un rang personnalisé supplémentaire pour " .. tostring( g.rankPriceFmt ) .. " Suncoins ?", "Débloquer", "gold", function()
                Act().BuyShopUpgrade( "Ranks", 1 )
            end )
        end )
        vPromo:Dock( TOP )
        vPromo:SetTall( R( 6.2 ) )
        vPromo:DockMargin( 0, R( 0.2 ), 0, 0 )
        vPromo.sPrice = tostring( g.rankPriceFmt ) .. " Suncoins"
        vPromo.iLineH = W.LineH( Font( "small" ), 1.3 )
        vPromo.bDis = not g.canAffordRank
        if( vPromo.bDis ) then vPromo:SetAlpha( 140 ) end
    elseif( (g.maxRanks or 0) >= (g.rankCap or 0) ) then
        local vMax = W.WideChip( vSide, "Maximum de " .. tostring( g.rankCap ) .. " rangs atteint", "green", nil, K.CapMaxBg )
        vMax:Dock( TOP )
        vMax:SetTall( R( 2.2 ) )
        vMax:DockMargin( 0, R( 0.5 ), 0, 0 )
    end

    -- édition du rang sélectionné
    local r = tRoles[st.rkSel]
    if( r ) then
        local vEd = W.Panel( vPage, function( self, w, h )
            SUI.BoxStroke( R( 1 ), 0, 0, w, h, C.CardO, C.StrokeO )
        end )
        vEd:Dock( FILL )
        vEd:DockPadding( R( 1.1 ), R( 1.1 ), R( 0.6 ), R( 1.1 ) )
        local vEdit = Track( vEd:Add( "SUI.Scroll" ), "ranks.edit" )
        vEdit:Dock( FILL )
        local vIn = vEdit

        W.FieldLabel( vIn, "Nom du rang" )
        local vName = Focusable( vIn:Add( "SUI.Entry" ), "rkName" )
        vName:Dock( TOP )
        vName:SetTall( R( 2.6 ) )
        vName:SetMaxLength( 30 )
        vName:SetValue( r.name )
        function vName:OnChange( s )
            r.name = s or ""
            RanksDirty()
        end

        W.FieldLabel( vIn, "Couleur", R( 1 ) )
        local vPal = W.Panel( vIn )
        vPal:Dock( TOP )
        vPal:SetTall( R( 1.7 ) )
        vPal.PerformLayout = PaletteLayout
        for _, pc in ipairs( tPalette ) do
            local vSw = W.Click( vPal, PaintSwatch, function()
                r.color = Color( pc.r, pc.g, pc.b )
                RanksDirty()
                Rerender()
            end )
            vSw.cCol = pc
            vSw.bOn = (r.color.r == pc.r and r.color.g == pc.g and r.color.b == pc.b)
        end

        -- permissions par catégorie
        local tCats, tOrder = {}, {}
        for _, p in ipairs( d.permDefs or EMPTY ) do
            if( not tCats[p.cat] ) then
                tCats[p.cat] = {}
                tOrder[#tOrder+1] = p.cat
            end
            table.insert( tCats[p.cat], p )
        end
        for _, sCat in ipairs( tOrder ) do
            W.FieldLabel( vIn, "Permissions · " .. tostring( sCat ), R( 1 ) )
            for _, p in ipairs( tCats[sCat] ) do
                local vRow = W.Panel( vIn, PaintPermRow )
                vRow:Dock( TOP )
                vRow:SetTall( R( 2.3 ) )
                vRow:DockMargin( 0, 0, 0, R( 0.3 ) )
                vRow:DockPadding( 0, 0, R( 0.7 ), 0 )
                vRow.sLabel = tostring( p.label or p.key )
                local vTgl = W.Click( vRow, PaintToggle, function( self )
                    if( r.perms[p.key] ) then r.perms[p.key] = nil else r.perms[p.key] = true end
                    self.bOn = r.perms[p.key] == true
                    RanksDirty()
                end )
                vTgl:Dock( RIGHT )
                vTgl:SetWide( R( 2.6 ) )
                vTgl.bOn = r.perms[p.key] == true
            end
        end

        local vBtns = W.Panel( vIn )
        vBtns:Dock( TOP )
        vBtns:SetTall( R( 2.2 ) )
        vBtns:DockMargin( 0, R( 1 ), 0, 0 )
        local vClear = W.Button( vBtns, "Nettoyer les permissions", "ghost", nil, function()
            r.perms = {}
            RanksDirty()
            Rerender()
        end, 0.76 )
        vClear:Dock( LEFT )
        vClear:SizeToLabel()
        local vDel = W.Button( vBtns, "Supprimer le rang", "red", nil, function()
            if( #st.roles <= 1 ) then Toast( "Impossible de supprimer le dernier rang" ) return end
            Confirm( "Supprimer le rang", "Êtes-vous sûr de vouloir supprimer le rang " .. tostring( r.name ) .. " ?", "Supprimer", "red", function()
                if( not M ) then return end
                table.remove( st.roles, st.rkSel )
                st.rkSel = math.max( 1, st.rkSel - 1 )
                RanksDirty()
                Rerender()
            end )
        end, 0.76 )
        vDel:Dock( LEFT )
        vDel:SizeToLabel()
        vDel:DockMargin( R( 0.6 ), 0, 0, 0 )
    end

    -- barre d'enregistrement (affichée dès qu'une modification est faite)
    if( st.rolesDirty ) then ShowSave( true, RanksReset, RanksSave ) end
end

--[[ ---------------------------------------------------------------- page : création ]]--

local function PaintPayCard( self, w, h, f )
    if( self.bOff ) then f = 0 end
    local r = R( 1.1 )
    SUI.BoxStroke( r, 0, 0, w, h, SUI.LerpColor( f, C.CardO, C.Card2O, self.cTmp ), self.bSun and K.PaySunLine or SUI.LerpColor( f, C.StrokeO, C.Stroke2O, self.cTmp2 ) )
    local iB = R( 3.2 )
    local y = R( 1.4 )
    draw.RoundedBox( R( 0.85 ), (w - iB) / 2, y, iB, iB, self.bSun and K.PayIcoSun or K.PayIcoMoney )
    local iI = R( 1.7 )
    SUI.DrawIcon( self.bSun and "coin" or "wallet", (w - iI) / 2, y + (iB - iI) / 2, iI, self.bSun and C.Gold or C.Green )
    y = y + iB + R( 0.6 )
    draw.SimpleText( self.sName, Font( "tab" ), w / 2, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
    y = y + draw.GetFontHeight( Font( "tab" ) ) + R( 0.35 )
    draw.SimpleText( SUI.Ellipsis( self.sBig, Font( "stat" ), w - R( 1.2 ) ), Font( "stat" ), w / 2, y, self.bSun and C.Gold or C.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
    y = y + draw.GetFontHeight( Font( "stat" ) ) + R( 0.35 )
    draw.SimpleText( SUI.Ellipsis( self.sSub, Font( "smallb" ), w - R( 1.2 ) ), Font( "smallb" ), w / 2, y, self.bOff and C.Red or C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
end

local function PaintCreateHead( self, w, h )
    local iB = R( 4 )
    W.Accent( R( 1.1 ), (w - iB) / 2, 0, iB, iB )
    local iI = R( 2 )
    SUI.DrawIcon( "star", (w - iI) / 2, (iB - iI) / 2, iI, C.White )
    local y = iB + R( 0.7 )
    draw.SimpleText( "Fonde ta propre famille", Font( "big" ), w / 2, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
    y = y + draw.GetFontHeight( Font( "big" ) ) + R( 0.5 )
    local tLines = self.tLines or EMPTY
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], Font( "body" ), w / 2, y + (i - 1) * self.iLineH, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
    end
end

function Pages.create( vPage )
    local c = M.DATA.create or EMPTY
    local sDesc = "Crée ta famille, invite tes ami(e)s, capture des territoires et grimpe dans les classements. Choisis simplement ton mode de paiement - tu choisiras le nom juste après."
    local iW = R( 34 )
    local iLineH = W.LineH( Font( "body" ), 1.5 )
    local tLines = SUI.Wrap( sDesc, Font( "body" ), R( 32 ) )
    local iHeadH = R( 4 ) + R( 0.7 ) + draw.GetFontHeight( Font( "big" ) ) + R( 0.5 ) + #tLines * iLineH
    local iCardH = R( 12.6 )
    local iH = iHeadH + R( 1.5 ) + iCardH

    local vWrap = W.Panel( vPage )
    vWrap:Dock( FILL )
    local vInner = W.Panel( vWrap )
    vInner:SetSize( iW, iH )
    vWrap.PerformLayout = function( self, w, h )
        vInner:SetPos( math.floor( (w - iW) / 2 ), math.max( 0, math.floor( (h - iH) / 2 ) ) )
    end

    local vHead = W.Panel( vInner, PaintCreateHead )
    vHead:Dock( TOP )
    vHead:SetTall( iHeadH )
    vHead.tLines, vHead.iLineH = tLines, iLineH

    local vGrid = vInner:Add( "SUI.Grid" )
    vGrid:Dock( BOTTOM )
    vGrid:SetColumns( 2 )
    vGrid:SetGap( R( 1 ) )
    vGrid:SetItemHeight( iCardH )

    local vMoney = W.Click( vGrid, PaintPayCard, function()
        if( not c.canAfford ) then Toast( "Fonds insuffisants" ) return end
        NameModal( { title = "Nom de la famille", desc = "Choisis le nom de ta famille. Paiement : " .. tostring( c.feeFmt ) .. ".",
            okLabel = "Créer ma famille", okStyle = "green", cb = function( v ) Act().CreateGang( v ) end } )
    end )
    vMoney.sName, vMoney.sBig = "Payer en argent", tostring( c.feeFmt or "" )
    vMoney.bOff = not c.canAfford
    vMoney.sSub = c.canAfford and "Argent DarkRP" or "Fonds insuffisants"
    if( vMoney.bOff ) then vMoney:SetAlpha( 128 ) end

    if( c.sunCoinsEnabled ) then
        local vSun = W.Click( vGrid, PaintPayCard, function()
            if( not c.canAffordSunCoins ) then SuncoinModal() return end
            NameModal( { title = "Nom de la famille", desc = "Choisis le nom de ta famille. Paiement : " .. tostring( c.sunCoinsFmt ) .. " Suncoins.",
                okLabel = "Créer ma famille", okStyle = "gold", cb = function( v ) Act().CreateGangSunCoins( v ) end } )
        end )
        vSun.bSun = true
        vSun.sName, vSun.sBig = "Payer en Suncoins", tostring( c.sunCoinsFmt or "" ) .. " Suncoins"
        vSun.bOff = not c.canAffordSunCoins
        vSun.sSub = c.canAffordSunCoins and ("Solde : " .. tostring( c.mySunCoinsFmt ) .. " Suncoins") or "Suncoins insuffisants"
        if( vSun.bOff ) then vSun:SetAlpha( 128 ) end
    end
end

--[[ ---------------------------------------------------------------- page : administration ]]--

local function AdminDetail( vPage )
    local st = M.state
    local d = st.admGang
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "admin.detail" )
    vScroll:Dock( FILL )

    local vBackRow = W.Panel( vScroll )
    vBackRow:Dock( TOP )
    vBackRow:SetTall( R( 2.1 ) )
    vBackRow:DockMargin( 0, 0, 0, R( 0.9 ) )
    local vBack = W.Button( vBackRow, "Retour à la liste", "ghost", "chevl", function()
        st.admView = "list"
        st.admGang = nil
        RenderContent( false )
    end, 0.76 )
    vBack:Dock( LEFT )
    vBack:SizeToLabel()

    if( not d.loaded ) then
        W.Empty( vScroll, "clock", "Chargement...", "Récupération des données de la famille.", R( 12 ) )
        return
    end

    local vHead = W.Panel( vScroll, function( self, w, h )
        local iA = R( 3.2 )
        W.DrawGangAva( self.mMat, self.sIni, 0, (h - iA) / 2, iA, R( 0.9 ), "h2" )
        draw.SimpleText( self.sName, Font( "h2" ), iA + R( 0.8 ), h / 2 + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( self.sID, Font( "tiny" ), iA + R( 0.8 ), h / 2 + R( 0.15 ), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    end )
    vHead:Dock( TOP )
    vHead:SetTall( R( 3.4 ) )
    vHead:DockMargin( 0, 0, 0, R( 1 ) )
    vHead.sName, vHead.sID, vHead.sIni = tostring( d.name or "?" ), "ID " .. tostring( d.id ), Initial( d.name )
    W.LoadMat( vHead, d.icon )

    local vStats = vScroll:Add( "SUI.Grid" )
    vStats:Dock( TOP )
    vStats:SetColumns( 4 )
    vStats:SetGap( R( 0.7 ) )
    vStats:SetItemHeight( R( 5.4 ) )
    vStats:DockMargin( 0, 0, 0, R( 1 ) )
    StatTile( vStats, { bar = "accent", label = "Membres", value = tostring( d.memberCount ) .. " / " .. tostring( d.memberMax ) } )
    StatTile( vStats, { bar = "green", label = "Banque", value = d.moneyFmt } )
    StatTile( vStats, { bar = "violet", label = "Niveau", value = tostring( d.level ), pct = d.xpPct } )
    StatTile( vStats, { bar = "blue", label = "Expérience", value = d.xpFmt } )

    local function Cmd( c, req ) Act().AdminCmd( c, d.id, req ) end

    local vAct = vScroll:Add( "SUI.Grid" )
    vAct:Dock( TOP )
    vAct:SetColumns( 5 )
    vAct:SetGap( R( 0.6 ) )
    vAct:SetItemHeight( R( 2.8 ) )
    W.Button( vAct, "Set niveau", "ghost", "star", function()
        Prompt( "Set niveau", "Quel devrait être le nouveau niveau de la famille ?", "", true, function( n ) Cmd( 1, { n } ) end )
    end, 0.76 )
    W.Button( vAct, "Ajouter XP", "ghost", "chart", function()
        Prompt( "Ajouter de l'expérience", "Combien d'expérience souhaitez-vous ajouter ?", "", true, function( n ) Cmd( 2, { n } ) end )
    end, 0.76 )
    W.Button( vAct, "Set banque", "ghost", "box", function()
        Prompt( "Set banque", "Quel devrait être le nouveau solde de la famille ?", "", true, function( n ) Cmd( 3, { n } ) end )
    end, 0.76 )
    W.Button( vAct, "Ajouter argent", "ghost", "plus", function()
        Prompt( "Ajouter de l'argent", "Combien d'argent souhaitez-vous ajouter au solde ?", "", true, function( n ) Cmd( 4, { n } ) end )
    end, 0.76 )
    W.Button( vAct, "Supprimer", "red", "x", function()
        local sUp = SUI.Upper( d.name )
        Prompt( "Supprimer la famille", "La suppression est définitive. Tapez " .. sUp .. " pour confirmer.", "", false, function( t )
            if( SUI.Upper( t ) ~= sUp ) then Toast( "Nom incorrect, suppression annulée" ) return end
            Cmd( 9, {} )
            st.admView = "list"
            st.admGang = nil
            RenderContent( false )
        end )
    end, 0.76 )

    -- membres de la famille administrée
    local tMembers = d.members or EMPTY
    local iRowH, iGap = R( 3.4 ), R( 0.45 )
    local vCard = vScroll:Add( "SUI.Card" )
    vCard:Dock( TOP )
    vCard:DockMargin( 0, R( 1 ), 0, 0 )
    vCard:DockPadding( R( 0.7 ), 0, R( 0.7 ), R( 0.7 ) )
    vCard:SetHeader( "users", "Membres", tostring( d.memberCount ) )
    vCard:SetTall( R( 2.9 ) + R( 0.6 ) + math.max( 1, #tMembers ) * (iRowH + iGap) + R( 0.7 ) )
    for _, m in ipairs( tMembers ) do
        local v = MemberRow( vCard, m, function()
            local tItems = { { label = "Modifier le rang", fn = function()
                local tOpts = {}
                for _, r in ipairs( d.roles or EMPTY ) do tOpts[#tOpts+1] = { label = r.name, color = r.css, id = r.id } end
                Select( "Modifier le rang", "Nouveau rang pour " .. tostring( m.name ) .. " :", tOpts, function( it )
                    if( it.id == m.rankId ) then Toast( "Le joueur est déjà de ce rang" ) return end
                    Cmd( 7, { m.sid, it.id } )
                end )
            end } }
            if( not m.isOwner ) then
                tItems[#tItems+1] = { label = "Mettre chef", fn = function()
                    Confirm( "Transfert", "Donner la famille à " .. tostring( m.name ) .. " ?", "Transférer", "red", function() Cmd( 8, { m.sid } ) end )
                end }
                tItems[#tItems+1] = { label = "Expulser", red = true, fn = function()
                    Confirm( "Expulser", "Virer " .. tostring( m.name ) .. " de la famille ?", "Expulser", "red", function() Cmd( 6, { m.sid } ) end )
                end }
            end
            OpenCtx( tItems )
        end )
        v:Dock( TOP )
        v:SetTall( iRowH )
        v:DockMargin( 0, 0, 0, iGap )
    end
end

function Pages.admin( vPage )
    local st = M.state
    if( st.admView == "detail" and st.admGang ) then return AdminDetail( vPage ) end

    local tGangs = st.admGangs or EMPTY
    HintRow( vPage, "Recherche : tapez Entrée dans la barre du haut · " .. #tGangs .. " résultat(s)" )
    if( #tGangs == 0 ) then
        W.Empty( vPage, "search", "Aucune famille trouvée", "Essayez une autre recherche." )
        return
    end
    local vScroll = Track( vPage:Add( "SUI.Scroll" ), "admin.list" )
    vScroll:Dock( FILL )
    for _, gg in ipairs( tGangs ) do
        GangRow( vScroll, gg, { { tostring( gg.memberCount or 0 ) .. " / " .. tostring( gg.memberMax or 0 ) .. " membres", tChip.default } }, function()
            st.admView = "detail"
            st.admGang = { id = gg.id, name = gg.name, icon = gg.icon, loaded = false }
            Act().AdminOpenGang( gg.id )
            RenderContent( false )
        end )
    end
end

--[[ ---------------------------------------------------------------- rendu / état ]]--

-- Défilements et champ actif, pour reconstruire une page sans perdre sa place
local function CaptureState()
    local t = { scroll = {} }
    for k, v in pairs( M.tScrolls or EMPTY ) do
        if( IsValid( v ) ) then t.scroll[k] = v:GetVBar():GetScroll() end
    end
    local vF = vgui.GetKeyboardFocus()
    if( IsValid( vF ) ) then
        local vOwner = vF:GetParent()
        if( IsValid( vOwner ) and vOwner.sFocusKey and M.tFocus[vOwner.sFocusKey] == vOwner ) then
            t.focus = vOwner.sFocusKey
            t.caret = vF:GetCaretPos()
        end
    end
    return t
end

local function RestoreState( t )
    for k, n in pairs( t.scroll ) do
        local v = M.tScrolls[k]
        if( IsValid( v ) and n > 0 ) then W.ScrollTo( v, n ) end
    end
    if( t.focus ) then
        local v = M.tFocus[t.focus]
        if( IsValid( v ) ) then
            v.vEntry:RequestFocus()
            v.vEntry:SetCaretPos( math.min( t.caret or 0, utf8.len( v:GetValue() ) or 0 ) )
        end
    end
end

function RenderContent( bAnim, bKeep )
    if( not M or not IsValid( M.vContent ) ) then return end
    local tKeep = bKeep and CaptureState() or nil
    M.tScrolls, M.tFocus = {}, {}
    M.vChatList, M.vChatEmpty = nil, nil
    M.vContent:Clear()
    ShowSave( false )

    local vPage = W.Panel( M.vContent )
    vPage:Dock( FILL )
    if( bAnim ) then
        vPage:SetAlpha( 0 )
        vPage:AlphaTo( 255, 0.15 )
    end
    local fn = Pages[M.state.tab or ""]
    if( fn ) then fn( vPage ) end
    if( tKeep ) then RestoreState( tKeep ) end
end

-- Barre du haut : titre, sous-titre, recherche, pastille de la boîte de réception
local function UpdateTop()
    local tMeta = TABMETA[M.state.tab or ""] or EMPTY
    M.vTop.sTitle, M.vTop.sSub = tMeta.t or "", tMeta.s or ""
    M.vSearch:SetVisible( tMeta.search == true )
    local n = #(M.DATA.inbox or EMPTY)
    M.vTop.sInboxCount = (n > 0) and tostring( n ) or nil
    M.vTop:InvalidateLayout()
end

local function UpdateTabs()
    for sId, v in pairs( M.tTabButtons or EMPTY ) do
        if( IsValid( v ) ) then v.bActive = (sId == M.state.tab) end
    end
end

local function OpenTab( sId )
    local st = M.state
    st.tab = sId
    st.search = ""
    M.vSearch:SetValue( "" )
    CloseCtx()
    if( sId == "admin" ) then
        st.admView = "list"
        Act().AdminSearch( "" )
    end
    if( sId == "associations" ) then Act().AssocSearch( "" ) end
    if( sId == "leaderboards" ) then Act().RefreshLeaderboards() end
    UpdateTabs()
    UpdateTop()
    RenderContent( true )
end

-- Boîte de réception (popup sous la cloche)
local function CloseInbox()
    if( M and IsValid( M.vInbox ) ) then M.vInbox:Remove() end
end

local function PaintInboxEntry( self, w, h )
    SUI.BoxStroke( R( 0.7 ), 0, 0, w, h, K.PopRow, C.StrokeO )
    local x, y = R( 0.8 ), R( 0.6 )
    local tw = draw.SimpleText( self.sTime, Font( "tiny" ), w - x, y, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
    draw.SimpleText( SUI.Ellipsis( self.sHead, Font( "tiny" ), w - x * 2 - tw - R( 0.5 ) ), Font( "tiny" ), x, y, C.Acc1 )
    y = y + R( 1.1 ) + R( 0.3 )
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText( tLines[i], Font( "body" ), x, y + (i - 1) * self.iLineH, C.Txt )
    end
end

local function RenderInbox()
    local vWin = M.vWin
    if( IsValid( M.vInbox ) ) then M.vInbox:Remove() end

    local vOv = W.Panel( vWin )
    vOv:SetSize( vWin:GetWide(), vWin:GetTall() )
    vOv.OnMousePressed = function( self ) self:Remove() end
    M.vInbox = vOv

    local tEntries = M.DATA.inbox or EMPTY
    local iW = R( 24 )
    local iPad = R( 0.6 )
    local iHeadH = R( 2.9 )
    local iTextW = iW - iPad * 2 - R( 0.8 ) * 2 - R( 0.9 )
    local sFB = Font( "body" )
    local iLineH = W.LineH( sFB, 1.35 )
    local tRows, iTotal = {}, 0
    for i, e in ipairs( tEntries ) do
        local tLines = SUI.Wrap( tostring( e.desc or "" ), sFB, iTextW )
        local bBtns = e.canAccept or e.canDecline
        local iH = R( 0.6 ) * 2 + R( 1.1 ) + R( 0.3 ) + #tLines * iLineH + (bBtns and (R( 0.5 ) + R( 1.9 )) or 0)
        tRows[i] = { tLines, iH }
        iTotal = iTotal + iH + R( 0.5 )
    end
    local iListH = (#tEntries > 0) and (iTotal - R( 0.5 ) + iPad * 2) or R( 9 )
    local iH = math.min( R( 26 ), iHeadH + iListH )

    local vPop = W.Panel( vOv )
    vPop:SetSize( iW, iH )
    vPop:SetPos( vWin:GetWide() - R( 4.6 ) - iW, R( 4.9 ) )
    local n = #tEntries
    vPop.sHead = "Boîte de réception · " .. n .. " message" .. ((n > 1) and "s" or "")
    vPop.Paint = function( self, w, h )
        draw.RoundedBox( R( 1 ), 0, 0, w, h, C.Stroke2O )
        draw.RoundedBox( R( 1 ) - 1, 1, 1, w - 2, h - 2, K.PopBg )
        draw.SimpleText( self.sHead, Font( "bodyb" ), R( 1 ), iHeadH / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        surface.SetDrawColor( C.StrokeO )
        surface.DrawRect( 1, iHeadH - 1, w - 2, 1 )
    end
    vPop:DockPadding( iPad, iHeadH + iPad, iPad, iPad )

    if( n == 0 ) then
        W.Empty( vPop, "bell", "Aucune notification", "Tout est calme pour le moment." )
        return
    end

    local vList = vPop:Add( "SUI.Scroll" )
    vList:Dock( FILL )
    for i, e in ipairs( tEntries ) do
        local v = W.Panel( vList, PaintInboxEntry )
        v:Dock( TOP )
        v:SetTall( tRows[i][2] )
        v:DockMargin( 0, 0, 0, R( 0.5 ) )
        v:DockPadding( R( 0.8 ), 0, R( 0.8 ), R( 0.6 ) )
        v.sHead = SUI.Upper( e.header or "" )
        v.sTime = tostring( e.timeAgo or "" )
        v.tLines = tRows[i][1]
        v.iLineH = iLineH
        if( e.canAccept or e.canDecline ) then
            local vBtns = W.Panel( v )
            vBtns:Dock( BOTTOM )
            vBtns:SetTall( R( 1.9 ) )
            if( e.canAccept ) then
                local vAcc = W.Button( vBtns, "Accepter", "green", nil, function()
                    Act().InboxAccept( tostring( e.rk ), e.key )
                end, 0.74 )
                vAcc:Dock( RIGHT )
                vAcc:SizeToLabel()
            end
            if( e.canDecline ) then
                local vDec = W.Button( vBtns, "Refuser", "red", nil, function()
                    Act().InboxDecline( tostring( e.rk ), e.key )
                end, 0.74 )
                vDec:Dock( RIGHT )
                vDec:SizeToLabel()
                if( e.canAccept ) then vDec:DockMargin( 0, 0, R( 0.4 ), 0 ) end
            end
        end
    end
end

-- Barre latérale (logo, nom, niveau, onglets, joueur) ; reconstruite à chaque mise à jour
local function PaintSideTab( self, w, h, f )
    local r = R( 0.7 )
    if( self.bActive ) then
        W.Accent( r, 0, 0, w, h )
    elseif( f > 0 ) then
        draw.RoundedBox( r, 0, 0, w, h, SUI.Alpha( C.Card2O, 255 * f ) )
    end
    local cTxt
    if( self.bActive ) then
        cTxt = C.White
    elseif( self.bAdmin ) then
        cTxt = C.Gold
    else
        cTxt = SUI.LerpColor( f, C.Muted, C.Txt, self.cTmp )
    end
    local iIco = R( 1.1 )
    local x = R( 0.85 )
    SUI.DrawIcon( self.sIcon, x, (h - iIco) / 2, iIco, cTxt )
    x = x + iIco + R( 0.75 )
    draw.SimpleText( SUI.Ellipsis( self.sLabel, Font( "tab" ), w - x - R( 0.6 ) ), Font( "tab" ), x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end

local function RenderSidebar()
    local vSide = M.vSide
    local d = M.DATA
    local g = d.gang
    vSide:Clear()
    M.tTabButtons = {}

    -- logo du serveur (repli : tuile dégradée + initiale), nom, sous-titre
    local vBrand = W.Panel( vSide )
    vBrand:Dock( TOP )
    vBrand:SetTall( R( 6.9 ) )
    local vLogo
    if( isstring( d.menuLogo ) and d.menuLogo ~= "" ) then
        vLogo = vBrand:Add( "SUI.Image" )
        vLogo:SetURL( d.menuLogo, "cover" )
    end
    vBrand.PerformLayout = function( self, w )
        if( IsValid( vLogo ) ) then
            vLogo:SetPos( 0, R( 0.4 ) )
            vLogo:SetSize( w, R( 4 ) )
        end
    end
    vBrand.sName = g and tostring( g.name or "?" ) or "Aucune famille"
    vBrand.sSub = SUI.Upper( g and ("Famille · ID " .. tostring( d.gangId )) or "Rejoins ou crée la tienne" )
    vBrand.sIni = g and Initial( g.name ) or "+"
    vBrand.Paint = function( self, w, h )
        if( not (IsValid( vLogo ) and vLogo:HasImage()) ) then
            local iT = R( 3.2 )
            W.Accent( R( 0.9 ), (w - iT) / 2, R( 0.8 ), iT, iT )
            draw.SimpleText( self.sIni, Font( "title" ), w / 2, R( 0.8 ) + iT / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        local y = R( 4.85 )
        draw.SimpleText( SUI.Ellipsis( self.sName, Font( "tab" ), w ), Font( "tab" ), w / 2, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
        draw.SimpleText( SUI.Ellipsis( self.sSub, Font( "tiny" ), w ), Font( "tiny" ), w / 2, y + R( 1.3 ), C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
    end

    -- niveau / XP
    if( g ) then
        local vLvl = W.Panel( vSide, function( self, w, h )
            SUI.BoxStroke( R( 0.8 ), 0, 0, w, h, C.CardO, C.StrokeO )
            local x = R( 0.8 )
            draw.SimpleText( self.sLvl, Font( "smallb" ), x, R( 0.65 ), C.Txt )
            draw.SimpleText( self.sXp, Font( "tiny" ), w - x, R( 0.75 ), C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
            W.DrawBar( x, h - R( 0.7 ) - R( 0.55 ), w - x * 2, R( 0.55 ), self.fPct )
        end )
        vLvl:Dock( TOP )
        vLvl:SetTall( R( 3.3 ) )
        vLvl:DockMargin( 0, R( 0.9 ), 0, 0 )
        vLvl.sLvl = "NIVEAU " .. tostring( g.level or 0 )
        vLvl.sXp = tostring( g.xp.curFmt ) .. " / " .. tostring( g.xp.goalFmt ) .. " XP"
        vLvl.fPct = math.Clamp( (tonumber( g.xp.pct ) or 0) / 100, 0, 1 )
    end

    -- joueur (bas)
    local vFoot = W.Panel( vSide, function( self, w, h )
        surface.SetDrawColor( C.StrokeO )
        surface.DrawRect( 0, 0, w, 1 )
        local iA = R( 2.2 )
        local cy = R( 0.8 ) + (h - R( 0.8 )) / 2
        W.Circle( iA / 2, cy, iA / 2, C.Stroke2O )
        W.Circle( iA / 2, cy, iA / 2 - 1, C.Card2O )
        draw.SimpleText( self.sIni, Font( "bodyb" ), iA / 2, cy, C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        local tx = iA + R( 0.6 )
        draw.SimpleText( SUI.Ellipsis( self.sName, Font( "smallb" ), w - tx ), Font( "smallb" ), tx, cy + R( 0.05 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( self.sMoney, Font( "tiny" ), tx, cy + R( 0.1 ), C.Green, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    end )
    vFoot:Dock( BOTTOM )
    vFoot:SetTall( R( 3.4 ) )
    vFoot.sName = tostring( (d.me and d.me.name) or "?" )
    vFoot.sIni = Initial( vFoot.sName )
    vFoot.sMoney = tostring( (d.me and d.me.moneyFmt) or "" )

    -- onglets
    local vTabs = vSide:Add( "SUI.Scroll" )
    vTabs:Dock( FILL )
    vTabs:DockMargin( 0, R( 0.9 ), 0, R( 0.6 ) )
    for _, t in ipairs( d.tabs or EMPTY ) do
        local sId = t.id
        local v = W.Click( vTabs, PaintSideTab, function() OpenTab( sId ) end )
        v:Dock( TOP )
        v:SetTall( R( 2.5 ) )
        v:DockMargin( 0, 0, 0, R( 0.3 ) )
        v.sLabel = tostring( t.name or sId )
        v.sIcon = (TABMETA[sId] or EMPTY).icon or "home"
        v.bAdmin = (sId == "admin")
        v.bActive = (sId == M.state.tab)
        M.tTabButtons[sId] = v
    end
end

--[[ ---------------------------------------------------------------- mises à jour poussées ]]--

function Receivers.SG_Update( d )
    if( not istable( d ) ) then return end
    M.DATA = d
    local st = M.state
    local bHas = false
    for _, t in ipairs( d.tabs or EMPTY ) do
        if( t.id == st.tab ) then bHas = true break end
    end
    RenderSidebar()
    if( IsValid( M.vInbox ) ) then RenderInbox() end
    if( not bHas ) then
        st.roles = nil
        local t1 = (d.tabs or EMPTY)[1]
        if( t1 ) then
            OpenTab( t1.id )
        else
            st.tab = nil
            UpdateTop()
            RenderContent( false )
        end
        return
    end
    if( st.tab ~= "ranks" ) then st.roles = nil end
    UpdateTop()
    RenderContent( false, true )
end

function Receivers.SG_AssocGangs( tList )
    M.state.assocs = istable( tList ) and tList or {}
    if( M.state.tab == "associations" ) then RenderContent( false, true ) end
end

function Receivers.SG_AdminGangs( tList )
    M.state.admGangs = istable( tList ) and tList or {}
    if( M.state.tab == "admin" and M.state.admView == "list" ) then RenderContent( false, true ) end
end

function Receivers.SG_AdminGangData( d )
    local st = M.state
    if( not istable( d ) or st.tab ~= "admin" or not st.admGang or st.admGang.id ~= d.id ) then return end
    d.loaded = true
    st.admGang = d
    RenderContent( false, true )
end

function Receivers.SG_Logs( tLogs )
    LogsModal( istable( tLogs ) and tLogs or {} )
end

function Receivers.SG_ChatMsg( c )
    if( not istable( c ) ) then return end
    M.DATA.chat = M.DATA.chat or {}
    table.insert( M.DATA.chat, c )
    if( IsValid( M.vChatList ) ) then
        if( IsValid( M.vChatEmpty ) ) then M.vChatEmpty:Remove() end
        ChatMsg( M.vChatList, c )
        W.ScrollTo( M.vChatList, math.huge )
    end
end

--[[ ---------------------------------------------------------------- ouverture / fermeture ]]--

function SG:IsLuaOpen()
    return M ~= nil and IsValid( M.vMenu ) and not M.vMenu.bClosing
end

function SG:CloseLua()
    if( not M or not IsValid( M.vMenu ) ) then return end
    M.vMenu.bForceClose = true
    M.vMenu:Close()
end

function SG:LuaReceive( sFunc, tbl )
    if( not self:IsLuaOpen() ) then return end
    local fn = Receivers[sFunc]
    if( fn ) then fn( tbl ) end
end

function SG:OpenLua()
    if( self:IsLuaOpen() ) then
        self:CloseLua()
        return
    end
    if( not Resolve() ) then return end
    if( IsValid( self.vFrame ) ) then self.vFrame:Remove() end -- menu HTML éventuel
    if( M and IsValid( M.vMenu ) ) then M.vMenu:Remove() end

    local d = SG.BuildPayload and SG.BuildPayload()
    if( not istable( d ) ) then return end

    local vMenu, vWin = SUI.CreateMenu( { w = 75, h = 46 } )
    M = {
        vMenu = vMenu, vWin = vWin, DATA = d,
        tScrolls = {}, tFocus = {}, tTabButtons = {},
        state = { tab = nil, search = "", sort = "asc", roles = nil, rolesDirty = false, rkSel = 1,
            admView = "list", admGang = nil, assocs = {}, admGangs = {}, chatDraft = "" },
    }
    local tMenu = M

    -- Échap / clic dehors : ferme d'abord le menu contextuel, la popup, la boîte de réception
    function vMenu:CanClose()
        if( self.bForceClose or M ~= tMenu ) then return true end
        if( IsValid( tMenu.vCtx ) ) then tMenu.vCtx:Remove() return false end
        if( IsValid( tMenu.vModal ) and not tMenu.vModal.bClosing ) then tMenu.vModal:Close() return false end
        if( IsValid( tMenu.vInbox ) ) then tMenu.vInbox:Remove() return false end
        return true
    end
    function vMenu:OnClose()
        if( M == tMenu ) then M = nil end
    end
    function vMenu:OnRemoved()
        if( M == tMenu ) then M = nil end
    end

    -- barre latérale
    local vSide = W.Panel( vWin, function( self, w, h )
        draw.RoundedBoxEx( vWin.iRadius or R( 1.2 ), 1, 1, w - 1, h - 2, C.Side, true, false, true, false )
        surface.SetDrawColor( C.StrokeO )
        surface.DrawRect( w - 1, 1, 1, h - 2 )
    end )
    vSide:Dock( LEFT )
    vSide:SetWide( R( 16.4 ) )
    vSide:DockPadding( R( 1.05 ), R( 1.05 ), R( 1.05 ), R( 1.05 ) )
    M.vSide = vSide

    -- zone principale
    local vMain = W.Panel( vWin )
    vMain:Dock( FILL )
    M.vMain = vMain

    local vTop = W.Panel( vMain, function( self, w, h )
        surface.SetDrawColor( C.StrokeO )
        surface.DrawRect( 0, h - 1, w - 1, 1 )
        local iMax = (self.iTitleMax or w) - R( 1.3 ) - R( 0.9 )
        draw.SimpleText( SUI.Ellipsis( self.sTitle or "", Font( "title" ), iMax ), Font( "title" ), R( 1.3 ), h / 2 + R( 0.1 ), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( SUI.Ellipsis( self.sSub or "", Font( "small" ), iMax ), Font( "small" ), R( 1.3 ), h / 2 + R( 0.15 ), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    end )
    vTop:Dock( TOP )
    vTop:SetTall( R( 4.4 ) )
    vTop:DockPadding( R( 1.3 ), R( 1 ), R( 1.3 ), R( 1 ) )
    M.vTop = vTop

    local vClose = W.Button( vTop, "", "close", "x", function()
        vMenu.bForceClose = true
        vMenu:Close()
    end )
    vClose:Dock( RIGHT )
    vClose:SetWide( R( 2.5 ) )

    local vInboxBtn = W.Button( vTop, "", "icon", "bell", function()
        if( IsValid( tMenu.vInbox ) ) then CloseInbox() else RenderInbox() end
    end )
    vInboxBtn:Dock( RIGHT )
    vInboxBtn:SetWide( R( 2.5 ) )
    vInboxBtn:DockMargin( 0, 0, R( 0.9 ), 0 )
    vTop.vInboxBtn = vInboxBtn

    local vSearch = vTop:Add( "SUI.Entry" )
    vSearch:Dock( RIGHT )
    vSearch:SetWide( R( 15 ) )
    vSearch:DockMargin( 0, 0, R( 0.9 ), 0 )
    vSearch:SetIcon( "search" )
    vSearch:SetPlaceholder( "Rechercher..." )
    vSearch:SetVisible( false )
    function vSearch:OnChange( s )
        if( M ~= tMenu ) then return end
        tMenu.state.search = s or ""
        if( tMenu.state.tab == "members" ) then RenderContent( false ) end
    end
    function vSearch:OnEnter()
        if( M ~= tMenu ) then return end
        local st = tMenu.state
        if( st.tab == "associations" ) then
            Act().AssocSearch( st.search )
            Toast( "Recherche..." )
        end
        if( st.tab == "admin" ) then
            st.admView = "list"
            Act().AdminSearch( st.search )
            Toast( "Recherche..." )
        end
    end
    M.vSearch = vSearch

    function vTop:PerformLayout( w )
        local iX = w
        for _, v in ipairs( { vClose, vInboxBtn, vSearch } ) do
            if( v:IsVisible() ) then iX = math.min( iX, v:GetX() ) end
        end
        self.iTitleMax = iX
    end

    -- pastille du nombre de notifications (sur la cloche)
    function vTop:PaintOver( w, h )
        local s = self.sInboxCount
        if( not s or not IsValid( vInboxBtn ) ) then return end
        local bx, by = vInboxBtn:GetPos()
        local sF = Font( "tiny" )
        local tw, th = SUI.TextSize( s, sF )
        local ph = th + R( 0.1 )
        local pw = math.max( ph, tw + R( 0.5 ) )
        local px, py = bx + vInboxBtn:GetWide() - pw + R( 0.35 ), by - R( 0.35 )
        draw.RoundedBox( math.floor( ph / 2 ), px, py, pw, ph, C.Red )
        draw.SimpleText( s, sF, px + pw / 2, py + ph / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    local vContent = W.Panel( vMain )
    vContent:Dock( FILL )
    vContent:DockPadding( R( 1.3 ), R( 1.2 ), R( 1.3 ), R( 1.2 ) )
    M.vContent = vContent

    -- barre "modifications non sauvegardées" (rangs)
    local vSave = W.Panel( vMain, function( self, w, h )
        draw.RoundedBox( R( 0.9 ), 0, 0, w, h, C.Stroke2O )
        draw.RoundedBox( R( 0.9 ) - 1, 1, 1, w - 2, h - 2, K.PopBg )
        draw.SimpleText( "Modifications non sauvegardées", Font( "bodyb" ), R( 1 ), h / 2, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end )
    vSave:SetVisible( false )
    vSave:DockPadding( R( 1 ), R( 0.6 ), R( 1 ), R( 0.6 ) )
    local vSaveGo = W.Button( vSave, "Enregistrer", "green", nil, function()
        if( vSave.fnSave ) then vSave.fnSave() end
    end, 0.76 )
    vSaveGo:Dock( RIGHT )
    vSaveGo:SizeToLabel()
    local vSaveReset = W.Button( vSave, "Annuler", "ghost", nil, function()
        if( vSave.fnReset ) then vSave.fnReset() end
    end, 0.76 )
    vSaveReset:Dock( RIGHT )
    vSaveReset:SizeToLabel()
    vSaveReset:DockMargin( 0, 0, R( 0.6 ), 0 )
    vSave:SetSize( R( 1 ) + SUI.TextSize( "Modifications non sauvegardées", Font( "bodyb" ) ) + R( 0.9 ) + vSaveReset:GetWide() + R( 0.6 ) + vSaveGo:GetWide() + R( 1 ), R( 3.3 ) )
    M.vSave = vSave
    function vMain:PerformLayout( w, h )
        vSave:SetPos( math.floor( (w - vSave:GetWide()) / 2 ), h - vSave:GetTall() - R( 1.1 ) )
    end

    RenderSidebar()
    local t1 = (d.tabs or EMPTY)[1]
    if( t1 ) then
        OpenTab( t1.id )
    else
        UpdateTop()
    end

    SUI.Sound( "click" )
end

-- Résolution changée : les tailles sont en pixels, on ferme le menu
hook.Add( "OnScreenSizeChanged", "SGANG_LuaMenuResize", function()
    tFontCache = {}
    SG:CloseLua()
end )

