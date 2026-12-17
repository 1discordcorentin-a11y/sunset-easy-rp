-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/modules/gangs/client/cl_gang_garage.lua
-- Popup du PNJ Garage : liste des voitures débloquées par la famille + apparition (paie la banque famille).
-- Ouvert par le serveur (BRS.Net.OpenGangGarage) quand un membre autorisé fait E sur bricks_server_garagenpc.

local GARAGE = BRICKS_SERVER.SGARAGE or {}
BRICKS_SERVER.SGARAGE = GARAGE

local tSounds = { click = "garrysmod/ui_click.wav" }

local GARAGE_HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Segoe UI',Tahoma,sans-serif;-webkit-user-select:none;user-select:none}
:root{--bg:#0e1230;--card:#171c3a;--card2:#1e244a;--stroke:rgba(255,255,255,.08);--txt:#eef0ff;--muted:#a6acd6;--muted2:#7a80ab;--green:#2ee6a8;--gold:#ffc24b;--grad:linear-gradient(135deg,#ffb155,#ff7a48 55%,#ff4d6d)}
html,body{width:100vw;height:100vh;background:transparent;overflow:hidden;color:var(--txt)}
#wrap{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center;background:rgba(6,8,22,.72);opacity:0;transition:opacity .18s ease}
#wrap.on{opacity:1}
#win{width:min(860px,92vw);max-height:86vh;background:var(--bg);border:1px solid var(--stroke);border-radius:1.2rem;box-shadow:0 1rem 2rem rgba(0,0,0,.5);display:flex;flex-direction:column;transform:translateY(12px);transition:transform .18s ease}
#wrap.on #win{transform:none}
.hd{display:flex;align-items:center;gap:.9rem;padding:1.1rem 1.3rem;border-bottom:1px solid var(--stroke)}
.hdIco{width:2.8rem;height:2.8rem;border-radius:.8rem;background:var(--grad);display:flex;align-items:center;justify-content:center;color:#fff;flex-shrink:0}
.hdIco svg{width:1.5rem;height:1.5rem}
.hdTx b{display:block;font-size:1.15rem;font-weight:800}
.hdTx span{display:block;font-size:.78rem;color:var(--muted);font-weight:500}
.bank{margin-left:auto;text-align:right}
.bank span{display:block;font-size:.62rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--muted2)}
.bank b{display:block;font-size:1.25rem;font-weight:800;color:var(--green)}
.close{margin-left:.6rem;width:2.4rem;height:2.4rem;border-radius:.7rem;background:var(--card2);border:none;color:var(--muted);cursor:pointer;display:flex;align-items:center;justify-content:center;flex-shrink:0}
.close:hover{color:#fff;background:#ff4d6d}
.close svg{width:1.1rem;height:1.1rem}
#body{padding:1.1rem 1.3rem;overflow-y:auto}
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:.7rem}
.tile{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:.9rem;display:flex;flex-direction:column;gap:.6rem}
.tHead{display:flex;align-items:center;gap:.55rem}
.tHead .ico{width:2.1rem;height:2.1rem;border-radius:.6rem;background:var(--card2);color:var(--gold);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.tHead .ico svg{width:1.15rem;height:1.15rem}
.tHead .nm{font-weight:800;font-size:.9rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.cat{font-size:.64rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--muted2)}
.price{display:flex;justify-content:space-between;align-items:center;font-size:.78rem}
.price span{font-size:.6rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:var(--muted2)}
.price b{font-weight:800}
.btn{border:none;border-radius:.7rem;padding:.55rem;font-family:inherit;font-weight:800;font-size:.78rem;cursor:pointer;color:#fff;background:linear-gradient(135deg,#2ee6a8,#1a9e72);margin-top:auto;transition:filter .15s}
.btn:hover{filter:brightness(1.08)}
.btn.dis{opacity:.45;cursor:not-allowed;filter:grayscale(.4)}
.hasCar{display:flex;align-items:center;gap:.8rem;background:rgba(255,77,109,.1);border:1px solid rgba(255,77,109,.3);border-radius:.8rem;padding:.7rem .9rem;margin-bottom:.9rem}
.hasCar .hcTx{flex:1;min-width:0}
.hasCar .hcTx b{display:block;font-size:.9rem;color:#ff8095;font-weight:800}
.hasCar .hcTx span{display:block;font-size:.76rem;color:var(--muted);margin-top:.1rem}
.btnDel{border:none;border-radius:.6rem;padding:.6rem .9rem;font-family:inherit;font-weight:800;font-size:.8rem;cursor:pointer;color:#fff;background:linear-gradient(135deg,#ff5d6c,#c0392b);flex-shrink:0}
.btnDel:hover{filter:brightness(1.08)}
.empty{text-align:center;padding:3rem 1rem;color:var(--muted2)}
.empty b{display:block;font-size:1rem;color:var(--muted);margin-bottom:.3rem}
#toast{position:fixed;left:50%;bottom:2rem;transform:translateX(-50%) translateY(1rem);background:var(--card2);border:1px solid var(--stroke);color:var(--txt);padding:.7rem 1.1rem;border-radius:.7rem;font-size:.82rem;font-weight:700;opacity:0;transition:all .2s;pointer-events:none}
#toast.on{opacity:1;transform:translateX(-50%)}
</style></head><body>
<div id="wrap"><div id="win">
<div class="hd"><div class="hdIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 13l1.5-4.5A2 2 0 0 1 8.4 7h7.2a2 2 0 0 1 1.9 1.5L19 13"/><path d="M4 13h16a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1H9v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1v-1H5a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1z"/><path d="M7 16h.01M17 16h.01"/></svg></div>
<div class="hdTx"><b>Garage de la famille</b><span>Choisis une voiture débloquée à faire apparaître</span></div>
<div class="bank"><span>Banque</span><b id="bank">-</b></div>
<button class="close" id="close"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg></button></div>
<div id="body"></div>
</div></div>
<div id="toast"></div>
<script>
var DATA=__PAYLOAD__;
function esc(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;')}
function snd(){try{gmod.PlaySound('click')}catch(e){}}
var CAR='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 13l1.5-4.5A2 2 0 0 1 8.4 7h7.2a2 2 0 0 1 1.9 1.5L19 13"/><path d="M4 13h16a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1H9v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1v-1H5a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1z"/><path d="M7 16h.01M17 16h.01"/></svg>';
function toast(t){var e=document.getElementById('toast');e.textContent=t;e.classList.add('on');clearTimeout(window._tt);window._tt=setTimeout(function(){e.classList.remove('on')},2200)}
function bindDel(){
    var d=document.getElementById('delCar');
    if(d)d.onclick=function(){snd();try{gmod.RemoveCar()}catch(e){}};
}
function render(){
    document.getElementById('bank').textContent=DATA.bankFmt||'-';
    var list=DATA.cars||[];
    var b=document.getElementById('body');
    var h='';
    if(DATA.hasCar){
        h+='<div class="hasCar"><div class="hcTx"><b>Tu as déjà une voiture sortie</b><span>Supprime-la pour en faire apparaître une autre (1 par personne).</span></div>'
            +'<button class="btnDel" id="delCar">Supprimer ma voiture</button></div>';
    }
    if(!list.length){b.innerHTML=h+'<div class="empty"><b>Aucune voiture débloquée</b><span>Débloque des voitures dans le menu Famille (onglet Voitures).</span></div>';bindDel();return}
    h+='<div class="grid">';
    list.forEach(function(c,i){
        var dis=DATA.hasCar||!c.canAfford;
        h+='<div class="tile"><div class="tHead"><div class="ico">'+CAR+'</div><div class="nm">'+esc(c.name)+'</div></div>'
            +(c.category?'<div class="cat">'+esc(c.category)+'</div>':'')
            +'<div class="price"><span>Apparition</span><b>'+esc(c.priceFmt)+'</b></div>'
            +'<button class="btn'+(dis?' dis':'')+'" data-i="'+i+'">Faire apparaître</button></div>';
    });
    h+='</div>';b.innerHTML=h;
    b.querySelectorAll('[data-i]').forEach(function(el){el.onclick=function(){
        snd();
        if(DATA.hasCar){toast('Supprime d’abord ta voiture actuelle');return}
        var c=list[parseInt(el.dataset.i,10)];if(!c)return;
        if(!c.canAfford){toast('Banque de la famille insuffisante');return}
        gmod.Spawn(c.class);
    }});
    bindDel();
}
document.getElementById('close').onclick=function(){snd();gmod.Close()};
document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.Close()});
window.GARAGE_Close=function(){document.getElementById('wrap').classList.remove('on')};
render();
requestAnimationFrame(function(){document.getElementById('wrap').classList.add('on');try{gmod.Ready()}catch(e){}});
</script></body></html>
]==]

function GARAGE:Close()
    local f = self.vFrame
    if( not IsValid( f ) or f.bClosing ) then return end
    f.bClosing = true
    if( IsValid( f.vHTML ) ) then f.vHTML:QueueJavascript( "window.GARAGE_Close && GARAGE_Close();" ) end
    timer.Simple( 0.2, function() if( IsValid( f ) ) then f:Remove() end end )
end

--[[ ---------------------------------------------------------------- version Lua (clients 32 bits) ]]--
-- Même popup sans DHTML (kit SunsetUI) : un navigateur Chromium par
-- ouverture épuise la mémoire du jeu en 32 bits -> crash.

local cHasCarBg, cHasCarLine, cHasCarTxt = Color( 52, 27, 50 ), Color( 98, 40, 62 ), Color( 255, 128, 149 )

function GARAGE:OpenLua( npc, payloadTbl )
    local SUI = SunsetUI
    local C = SUI.Col
    local DATA = payloadTbl or {}
    local tCars = DATA.cars or {}
    local bHasCar = DATA.hasCar == true

    local vMenu = SUI.CreateMenu( { bNoWindow = true, bKeyboard = false } )
    self.vFrame = vMenu

    local iW = math.min( SUI.S( 860 ), math.floor( ScrW() * 0.92 ) )
    local iPad = SUI.R( 1.1 )
    local iHeadH = SUI.R( 4.6 )
    local iTileH = SUI.R( 8.4 )
    local iRows = math.max( 1, math.ceil( #tCars / 3 ) )
    local iBodyH = ( bHasCar and SUI.R( 4.4 ) or 0 ) + ( #tCars > 0 and ( iRows * iTileH + ( iRows - 1 ) * SUI.R( 0.7 ) ) or SUI.R( 9 ) )
    local iH = math.min( iHeadH + iPad * 2 + iBodyH, math.floor( ScrH() * 0.86 ) )

    local vWin = vMenu:Add( "SUI.Window" )
    vWin:SetSize( iW, iH )
    vWin:Center()

    -- En-tête : icône, titre, banque, fermer
    local vHead = vWin:Add( "DPanel" )
    vHead:Dock( TOP )
    vHead:SetTall( iHeadH )
    vHead:DockPadding( SUI.R( 1.3 ), SUI.R( 1.1 ), SUI.R( 1.3 ), SUI.R( 1.1 ) )
    local sBank = DATA.bankFmt or "-"
    function vHead:Paint( w, h )
        surface.SetDrawColor( C.StrokeO )
        surface.DrawRect( 1, h - 1, w - 2, 1 )
        local iBox = SUI.R( 2.8 )
        local x = SUI.R( 1.3 )
        SUI.Accent( SUI.R( 0.8 ), x, ( h - iBox ) / 2, iBox, iBox )
        local iI = SUI.R( 1.5 )
        SUI.DrawIcon( "car", x + ( iBox - iI ) / 2, ( h - iI ) / 2, iI, C.White )
        local tx = x + iBox + SUI.R( 0.9 )
        draw.SimpleText( "Garage de la famille", SUI.Font( "Bold", 1.1 ), tx, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( "Choisis une voiture débloquée à faire apparaître", SUI.Font( "Medium", 0.78 ), tx, h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

        local bx = w - SUI.R( 1.3 ) - SUI.R( 2.4 ) - SUI.R( 0.8 )
        draw.SimpleText( "BANQUE", SUI.Font( "Bold", 0.64 ), bx, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( sBank, SUI.Font( "Bold", 1.1 ), bx, h / 2, C.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
    end

    local vClose = vHead:Add( "SUI.Button" )
    vClose:Dock( RIGHT )
    vClose:SetWide( SUI.R( 2.4 ) )
    vClose:SetStyle( "close" )
    vClose:SetIcon( "x" )
    function vClose:DoClick() vMenu:Close() end

    local vBody = vWin:Add( "SUI.Scroll" )
    vBody:Dock( FILL )
    vBody:DockMargin( iPad, iPad, iPad, iPad )

    local function Toast( s ) SUI.Toast( vWin, s, 2.2 ) end

    if bHasCar then
        local vHas = vBody:Add( "DPanel" )
        vHas:Dock( TOP )
        vHas:SetTall( SUI.R( 3.7 ) )
        vHas:DockMargin( 0, 0, 0, SUI.R( 0.7 ) )
        vHas:DockPadding( SUI.R( 0.9 ), SUI.R( 0.6 ), SUI.R( 0.9 ), SUI.R( 0.6 ) )
        function vHas:Paint( w, h )
            SUI.BoxStroke( SUI.R( 0.8 ), 0, 0, w, h, cHasCarBg, cHasCarLine )
            draw.SimpleText( "Tu as déjà une voiture sortie", SUI.Font( "Bold", 0.84 ), SUI.R( 0.9 ), h / 2, cHasCarTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
            draw.SimpleText( "Supprime-la pour en faire apparaître une autre (1 par personne).", SUI.Font( "Medium", 0.74 ), SUI.R( 0.9 ), h / 2 + SUI.R( 0.1 ), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
        local vDel = vHas:Add( "SUI.Button" )
        vDel:Dock( RIGHT )
        vDel:SetStyle( "danger" )
        vDel:SetLabel( "Supprimer ma voiture" )
        vDel:SetFontSize( 0.8 )
        vDel:SizeToLabel()
        -- Le serveur rouvre le garage rafraîchi
        function vDel:DoClick()
            net.Start( "BRS.Net.GangCarRemoveMine" )
                net.WriteEntity( IsValid( npc ) and npc or NULL )
            net.SendToServer()
        end
    end

    if #tCars == 0 then
        local vEmpty = SUI.EmptyPanel( vBody, "car", "Aucune voiture débloquée", "Débloque des voitures dans le menu Famille (onglet Voitures)." )
        vEmpty:Dock( TOP )
        vEmpty:SetTall( SUI.R( 9 ) )
        return
    end

    local vGrid = vBody:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 3 )
    vGrid:SetGap( SUI.R( 0.7 ) )
    vGrid:SetItemHeight( iTileH )

    for _, c in ipairs( tCars ) do
        local vTile = vGrid:Add( "DPanel" )
        vTile:DockPadding( SUI.R( 0.9 ), SUI.R( 0.9 ), SUI.R( 0.9 ), SUI.R( 0.9 ) )
        local sName, sCat, sPrice = tostring( c.name or c.class or "?" ), SUI.Upper( c.category or "" ), tostring( c.priceFmt or "" )
        function vTile:Paint( w, h )
            SUI.BoxStroke( SUI.R( 1 ), 0, 0, w, h, C.CardO, C.StrokeO )
            local x, y = SUI.R( 0.9 ), SUI.R( 0.9 )
            local iBox = SUI.R( 2.1 )
            draw.RoundedBox( SUI.R( 0.6 ), x, y, iBox, iBox, C.Card2O )
            local iI = SUI.R( 1.15 )
            SUI.DrawIcon( "car", x + ( iBox - iI ) / 2, y + ( iBox - iI ) / 2, iI, C.Gold )
            draw.SimpleText( SUI.Ellipsis( sName, SUI.Font( "Bold", 0.9 ), w - x * 2 - iBox - SUI.R( 0.55 ) ), SUI.Font( "Bold", 0.9 ), x + iBox + SUI.R( 0.55 ), y + iBox / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            y = y + iBox + SUI.R( 0.6 )
            if sCat ~= "" then
                draw.SimpleText( sCat, SUI.Font( "Bold", 0.64 ), x, y, C.Muted2 )
            end
            y = y + SUI.R( 1.3 )
            draw.SimpleText( "APPARITION", SUI.Font( "Bold", 0.64 ), x, y, C.Muted2 )
            draw.SimpleText( sPrice, SUI.Font( "Bold", 0.78 ), w - x, y, C.Txt, TEXT_ALIGN_RIGHT )
        end

        local vBtn = vTile:Add( "SUI.Button" )
        vBtn:Dock( BOTTOM )
        vBtn:SetTall( SUI.R( 2.1 ) )
        vBtn:SetStyle( "success" )
        vBtn:SetLabel( "Faire apparaître" )
        vBtn:SetFontSize( 0.78 )
        local bDisabled = bHasCar or not c.canAfford
        if bDisabled then vBtn:SetAlpha( 115 ) end
        function vBtn:DoClick()
            if bHasCar then Toast( "Supprime d'abord ta voiture actuelle" ) return end
            if not c.canAfford then Toast( "Banque de la famille insuffisante" ) return end
            if not isstring( c.class ) or c.class == "" then return end
            if not IsValid( npc ) then vMenu:Close() return end

            net.Start( "BRS.Net.GangCarSpawn" )
                net.WriteEntity( npc )
                net.WriteString( c.class )
            net.SendToServer()

            vMenu:Close()
        end
    end
end

function GARAGE:Open( npc, payloadTbl )
    if( IsValid( self.vFrame ) ) then self.vFrame:Remove() end

    -- Client 32 bits : version Lua (le DHTML plein écran épuise la mémoire)
    if( SunsetUI and SunsetUI.UseLua() ) then
        return self:OpenLua( npc, payloadTbl )
    end

    local vFrame = vgui.Create( "DPanel" )
    vFrame:SetSize( ScrW(), ScrH() )
    vFrame:SetPos( 0, 0 )
    vFrame:MakePopup()
    function vFrame:Paint() end

    local vHTML = vgui.Create( "DHTML", vFrame )
    vHTML:Dock( FILL )
    vHTML:SetMouseInputEnabled( true )
    vHTML:SetKeyBoardInputEnabled( true )
    vFrame.vHTML = vHTML

    vHTML:AddFunction( "gmod", "PlaySound", function( k ) if( tSounds[k] ) then surface.PlaySound( tSounds[k] ) end end )
    vHTML:AddFunction( "gmod", "Ready", function() if( IsValid( vHTML ) ) then vHTML:RequestFocus() end end )
    vHTML:AddFunction( "gmod", "Close", function() GARAGE:Close() end )

    vHTML:AddFunction( "gmod", "Spawn", function( sClass )
        if( not isstring( sClass ) or sClass == "" ) then return end
        if( not IsValid( npc ) ) then GARAGE:Close() return end

        net.Start( "BRS.Net.GangCarSpawn" )
            net.WriteEntity( npc )
            net.WriteString( sClass )
        net.SendToServer()

        GARAGE:Close()
    end )

    -- Supprime la voiture actuelle du joueur (le serveur réouvre le garage rafraîchi).
    vHTML:AddFunction( "gmod", "RemoveCar", function()
        net.Start( "BRS.Net.GangCarRemoveMine" )
            net.WriteEntity( IsValid( npc ) and npc or NULL )
        net.SendToServer()
    end )

    local sJson = util.TableToJSON( payloadTbl or {} ) or "{}"
    sJson = sJson:gsub( "</", "<\\/" )

    local sHtml = GARAGE_HTML:gsub( "__PAYLOAD__", function() return sJson end, 1 )
    vHTML:SetHTML( sHtml )
    vHTML:MakePopup()

    self.vFrame = vFrame
    surface.PlaySound( tSounds.click )
end

net.Receive( "BRS.Net.OpenGangGarage", function()
    local npc = net.ReadEntity()
    local len = net.ReadUInt( 32 )
    local data = net.ReadData( len )

    local json = util.Decompress( data )
    local tbl = (json and util.JSONToTable( json )) or {}

    GARAGE:Open( npc, tbl )
end )

