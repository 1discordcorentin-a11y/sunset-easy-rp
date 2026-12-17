-- oink.industries
-- lua source: addons/opti_sunset_echapmenu/lua/sunset_echapmenu/client/cl_interface.lua
--[[
    Sunset - Menu Échap (UI DHTML)

    Menu centré au milieu de l'écran, dans le style du menu F4
    (opti_sunset_f4menu) : profil du joueur, boutons d'action et boîte à
    suggestions. Tout le visuel est rendu en HTML/CSS/JS dans un panel DHTML
    plein écran (transparent), le menu lui-même est une carte centrée.

    Communication:
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    L'avatar Steam reste un AvatarImage Lua superposé au HTML, le JS envoie le
    rectangle (getBoundingClientRect) où le placer.
]]

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- ============================================================================
-- PAYLOAD Lua -> JS
-- ============================================================================

-- Type visuel d'un bouton de la config (le JS choisit icône + style)
local function GetButtonKind(sText)
    sText = sText or ""
    if sText == "DISCORD" then return "discord" end
    if sText == "BOUTIQUE WEB" then return "web" end
    if sText == "BOUTIQUE INGAME" then return "ingame" end
    if sText == "PARAMETRES" then return "settings" end
    if sText:find("AFK") then return "afk" end
    if sText == "MENU PRINCIPAL" then return "main" end
    if sText == "RETOUR" then return "back" end
    return "default"
end

local function BuildPayload()

    -- Boutons dans l'ordre de la config (i = index d'origine pour retrouver le
    -- bon fcCallback au clic). Le JS rend le bouton "afk" en pleine largeur.
    local tButtons = {}
    for i, t in ipairs(SEchap.Config.Buttons) do
        tButtons[#tButtons + 1] = { i = i, text = t.sText, kind = GetButtonKind(t.sText) }
    end

    return {
        buttons = tButtons,
        -- Logo serveur récupéré du menu F4 (SF4.Config.LogoImgur) ; fallback sur
        -- le logo local si l'addon F4 n'est pas chargé.
        logo = (SF4 and SF4.Config and SF4.Config.LogoImgur) or SEchap.Config.Logo,
        minChars = SEchap.Config.MinChars or 10,
        player = {
            name = LocalPlayer():Nick(),
            steamid = LocalPlayer():SteamID(),
            money = (DarkRP and Sunset:FormatMoney(LocalPlayer():getDarkRPVar("money") or 0)) or "$0"
        }
    }

end

-- Même payload pour la version Lua (cl_interface_lua.lua)
SEchap.BuildPayload = BuildPayload

-- ============================================================================
-- TEMPLATE HTML (menu centré)
-- ============================================================================

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Press+Start+2P&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326; --bg2:#151a33;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
    --blurple:#5865f2;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.9));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

/* ---------- Carte centrée ---------- */
#window{position:absolute;left:50%;top:50%;width:44rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.3rem;overflow:hidden;background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:26rem;height:26rem;left:-10rem;top:-12rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#window:after{content:'';position:absolute;width:28rem;height:28rem;right:-12rem;bottom:-14rem;background:radial-gradient(circle,rgba(120,80,255,.13),transparent 65%);pointer-events:none}

body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

/* ---------- Header / bannière ---------- */
#head{position:relative;display:flex;align-items:center;gap:.9rem;padding:1.2rem 1.3rem;border-bottom:1px solid var(--stroke);z-index:1}
/* Comme le F4 : le PNG du logo est carré avec de grandes marges transparentes
   haut/bas -> conteneur au ratio du contenu réel (~3.2:1), object-fit:cover
   coupe le vide. Pas de fond ni bordure. */
#head .logo{width:9.5rem;height:3rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#head .logo img{width:100%;height:100%;object-fit:cover}
/* Fallback si le logo ne charge pas : tuile dégradé + icône soleil */
#head .logo.noimg{width:3rem;height:3rem;border-radius:.85rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#head .logo svg{display:none;width:1.6rem;height:1.6rem;color:#fff}
#head .logo.noimg svg{display:block}
#head .logo.noimg img{display:none}
#head .ht{flex:1;min-width:0}
#head .ht h1{font-size:1.2rem;font-weight:800;letter-spacing:.01em}
#head .ht p{font-size:.78rem;color:var(--muted);font-weight:500}
.iconBtn{width:2.4rem;height:2.4rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0}
.iconBtn svg{width:1rem;height:1rem}
.iconBtn:hover{color:#fff;border-color:var(--stroke2)}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

/* ---------- Profil ---------- */
#profile{display:flex;align-items:center;gap:1rem;padding:1.1rem 1.3rem;position:relative;z-index:1}
/* L'avatar Lua est superposé sur #avatarSlot (statique) ; l'anneau tourne derrière */
#avatarWrap{position:relative;width:4.4rem;height:4.4rem;flex-shrink:0}
#avatarRing{position:absolute;left:0;top:0;right:0;bottom:0;border-radius:50%;background:conic-gradient(from 0deg,#ffb155,#ff7a48,#ff4d6d,#ffb155);animation:spin 6s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}
#avatarSlot{position:absolute;left:.22rem;top:.22rem;right:.22rem;bottom:.22rem;border-radius:50%;background:#0c0f20}
#pInfo{flex:1;min-width:0}
#pName{font-size:1.1rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#pSteam{font-size:.72rem;color:var(--muted2);font-weight:600;margin-top:.1rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#pMoney{display:flex;align-items:center;gap:.5rem;padding:.55rem 1rem;border-radius:2rem;background:rgba(46,230,168,.1);border:1px solid rgba(46,230,168,.25);color:var(--green);font-weight:800;font-size:.95rem;flex-shrink:0;white-space:nowrap}
#pMoney svg{width:1rem;height:1rem}

/* ---------- Boutons ---------- */
.sep{font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);padding:0 1.4rem;margin-bottom:.6rem}
#acts{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;padding:0 1.3rem}
.act{display:flex;align-items:center;gap:.7rem;padding:.78rem .85rem;border-radius:.85rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:700;font-size:.86rem;cursor:pointer;transition:all .15s ease}
.act:hover{color:var(--txt);background:var(--card2);border-color:var(--stroke2);transform:translateY(-2px)}
.act:active{transform:scale(.98)}
.act .aIco{width:2.15rem;height:2.15rem;border-radius:.6rem;background:var(--card2);display:flex;align-items:center;justify-content:center;flex-shrink:0;transition:all .15s ease}
.act .aIco svg{width:1.1rem;height:1.1rem}
.act span{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
/* .tag est un <span>: il faut neutraliser le flex:1 hérité de ".act span" */
.act .tag{flex:0 0 auto;font-size:.6rem;font-weight:800;padding:.18rem .45rem;border-radius:.4rem;letter-spacing:.04em}
/* Bouton AFK "hero" : pleine largeur en haut, plus grand et centré */
.act.hero{grid-column:1/-1;justify-content:center;gap:.85rem;padding:1.05rem;font-size:1.05rem;font-weight:800;color:var(--txt);letter-spacing:.04em;margin-bottom:.15rem}
.act.hero .aIco{width:2.5rem;height:2.5rem;border-radius:.7rem}
.act.hero .aIco svg{width:1.3rem;height:1.3rem}
.act.hero span{flex:0 0 auto;overflow:visible}

.act.web .aIco{color:var(--gold)} .act.web .tag{background:linear-gradient(135deg,#ffd34b,#ff9d2b);color:#3a2300}
.act.web:hover{border-color:rgba(255,194,75,.5);box-shadow:0 .4rem 1.4rem rgba(255,194,75,.2)}
.act.web:hover .aIco{background:rgba(255,194,75,.16)}
.act.ingame .aIco{color:var(--green)} .act.ingame .tag{background:rgba(46,230,168,.18);color:var(--green)}
.act.ingame:hover{border-color:rgba(46,230,168,.5);box-shadow:0 .4rem 1.4rem rgba(46,230,168,.18)}
.act.ingame:hover .aIco{background:rgba(46,230,168,.16)}
.act.discord .aIco{color:var(--blurple)}
.act.discord:hover{background:var(--blurple);border-color:var(--blurple);color:#fff;box-shadow:0 .4rem 1.4rem rgba(88,101,242,.35)}
.act.discord:hover .aIco{background:rgba(255,255,255,.15);color:#fff}
.act.afk{position:relative;border-color:transparent;background:linear-gradient(#11142b,#11142b) padding-box,linear-gradient(110deg,#ff4d6d,#ffb155,#2ee6a8,#5865f2,#ff4d6d) border-box;background-size:auto,300% 100%;animation:rainbow 5s linear infinite}
@keyframes rainbow{to{background-position:0 0,300% 0}}
.act.afk .aIco{color:var(--acc1);background:rgba(255,177,85,.12)}
.act.afk:hover{box-shadow:0 .5rem 1.6rem rgba(255,122,72,.28)}
.act.main:hover .aIco{background:rgba(255,122,72,.14);color:var(--acc1)}

/* ---------- Suggestion ---------- */
#composer{display:flex;align-items:center;gap:.8rem;padding:1.1rem 1.3rem 1.3rem;margin-top:.3rem}
#composer .cIco{width:2.6rem;height:2.6rem;border-radius:.7rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .3rem .9rem rgba(255,99,79,.3)}
#composer .cIco svg{width:1.2rem;height:1.2rem;color:#fff}
#sugWrap{flex:1;min-width:0;display:flex;align-items:center;gap:.6rem;background:var(--card);border:1px solid var(--stroke);border-radius:.75rem;padding:.7rem .9rem;transition:border-color .15s}
#sugWrap:focus-within{border-color:var(--acc2)}
#sug{flex:1;min-width:0;background:transparent;border:none;outline:none;color:var(--txt);font-family:inherit;font-size:.88rem;font-weight:600;-webkit-user-select:text;user-select:text}
#sug::placeholder{color:var(--muted2)}
#sugCnt{font-size:.66rem;font-weight:800;color:var(--muted2);flex-shrink:0}
#sugCnt.ok{color:var(--green)}
#sugSend{display:flex;align-items:center;gap:.5rem;padding:.75rem 1.2rem;border-radius:.75rem;border:none;font-weight:800;font-size:.85rem;cursor:pointer;transition:all .15s ease;background:var(--card2);color:var(--muted2);flex-shrink:0}
#sugSend svg{width:.95rem;height:.95rem}
#sugSend.on{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
#sugSend.on:hover{filter:brightness(1.12)}
#sugSend.on:active{transform:scale(.97)}

/* ---------- Accroche AFK (flèche + texte pixel rétro doré) ---------- */
/* Placé hors du #window (qui a overflow:hidden) et positionné par le JS à
   droite du menu, aligné verticalement sur le bouton ZONE AFK. */
/* top/left posés par le JS ; la pointe de la flèche est alignée sur le bouton.
   La flèche est calée au bord GAUCHE du bloc et le texte est décalé vers la
   droite : rien ne déborde à gauche de la pointe (donc jamais sur le menu).
   Le nudge ne joue que sur X (va-et-vient vers le bouton). */
#callout{position:absolute;display:flex;flex-direction:column;align-items:flex-start;gap:.4rem;opacity:0;pointer-events:none;z-index:30;transition:opacity .5s ease}
#callout.show{opacity:1;animation:coNudge 1.15s ease-in-out infinite}
body.closing #callout{opacity:0;animation:none;transition:opacity .18s ease}
@keyframes coNudge{0%,100%{transform:translateX(0)}50%{transform:translateX(-13px)}}
.coText{font-family:'Press Start 2P','Courier New',monospace;font-size:.66rem;line-height:1.85;text-align:center;white-space:nowrap;margin-left:5.5rem;color:#ffd76a;text-shadow:0 .14rem 0 #6b3d00,.1rem .1rem 0 #b9741a,0 0 .7rem rgba(255,194,75,.55)}
.coArrow{color:#ffd055;filter:drop-shadow(0 .15rem .35rem rgba(255,170,40,.5))}
.coArrow svg{width:7.5rem;height:auto;display:block}

/* ---------- Toast ---------- */
#toast{position:absolute;bottom:1.2rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:50;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
    <header id="head">
        <div class="logo"><span id="brandIco"></span></div>
        <div class="ht"><h1>Menu Échap</h1><p id="headSub"></p></div>
        <button class="iconBtn" id="closeBtn"></button>
    </header>
    <section id="profile">
        <div id="avatarWrap"><div id="avatarRing"></div><div id="avatarSlot"></div></div>
        <div id="pInfo"><div id="pName"></div><div id="pSteam"></div></div>
        <div id="pMoney"><span id="moneyIco"></span><span id="pMoneyVal"></span></div>
    </section>
    <div class="sep">Raccourcis</div>
    <nav id="acts"></nav>
    <footer id="composer">
        <div class="cIco" id="sugIco"></div>
        <div id="sugWrap">
            <input id="sug" placeholder="Une idée pour améliorer le serveur ?">
            <span id="sugCnt"></span>
        </div>
        <button id="sugSend"></button>
    </footer>
    <div id="toast"></div>
</div>
<div id="callout">
    <div class="coText">Argent et Suncoins<br>à gagner<br>gratuitement !</div>
    <div class="coArrow"><svg viewBox="0 0 120 60" fill="none" stroke="currentColor" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"><path d="M112 8 C 104 38, 70 52, 14 30"/><path d="M14 30 L 29 49"/><path d="M14 30 L 38 26"/></svg></div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- Icones (style feather, stroke) ---------- */
var ICONS = {
    sun:'<circle cx="12" cy="12" r="4"/><line x1="12" y1="2" x2="12" y2="4"/><line x1="12" y1="20" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.34" y2="6.34"/><line x1="17.66" y1="17.66" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4" y2="12"/><line x1="20" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.34" y2="17.66"/><line x1="17.66" y1="6.34" x2="19.07" y2="4.93"/>',
    msg:'<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>',
    crown:'<path d="M2 18h20l-2-11-5 4-3-7-3 7-5-4z"/><line x1="5" y1="21" x2="19" y2="21"/>',
    cart:'<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>',
    gear:'<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/>',
    moon:'<path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>',
    home:'<path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/>',
    back:'<line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/>',
    x:'<line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>',
    wallet:'<rect x="1" y="4" width="22" height="16" rx="2"/><line x1="1" y1="10" x2="23" y2="10"/>',
    send:'<line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/>',
    bulb:'<path d="M9 18h6"/><path d="M10 22h4"/><path d="M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.4 1 2.3h6c0-.9.4-1.8 1-2.3A7 7 0 0 0 12 2z"/>',
    zap:'<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(ICONS[n]||ICONS.zap)+'</svg>';}

var KINDMETA = {
    discord: {icon:'msg'},
    web:     {icon:'crown', tag:'WEB'},
    ingame:  {icon:'cart',  tag:'F1'},
    afk:     {icon:'moon'},
    main:    {icon:'home'},
    default: {icon:'zap'}
};

var state = {closing:false};

/* ---------- Helpers ---------- */
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function snd(){try{gmod.PlaySound('click');}catch(e){}}
var toastTimer;
function toast(msg){
    var t=document.getElementById('toast');
    t.textContent=msg;t.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer=setTimeout(function(){t.classList.remove('show');},1800);
}

/* ---------- Rendu ---------- */
function renderProfile(){
    var p=DATA.player||{};
    document.getElementById('pName').textContent=p.name||'';
    document.getElementById('pSteam').textContent=p.steamid||'';
    document.getElementById('pMoneyVal').textContent=p.money||'$0';
}
function renderActs(){
    var nav=document.getElementById('acts');nav.innerHTML='';
    (DATA.buttons||[]).forEach(function(b){
        var m=KINDMETA[b.kind]||KINDMETA['default'];
        var el=document.createElement('div');
        // Le bouton AFK est rendu en "hero" pleine largeur tout en haut
        el.className='act '+b.kind+(b.kind==='afk'?' hero':'');
        el.innerHTML='<div class="aIco">'+I(m.icon)+'</div><span>'+esc(b.text)+'</span>'+(m.tag?'<span class="tag">'+m.tag+'</span>':'');
        el.onclick=function(){snd();try{gmod.ButtonAction(b.i);}catch(e){}};
        el.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};
        nav.appendChild(el);
    });
}

/* ---------- Suggestion ---------- */
function bindComposer(){
    var inp=document.getElementById('sug');
    var btn=document.getElementById('sugSend');
    var cnt=document.getElementById('sugCnt');
    function refresh(){
        var len=inp.value.trim().length;
        var min=DATA.minChars||10;
        var ok=len>=min;
        btn.classList.toggle('on',ok);
        cnt.classList.toggle('ok',ok);
        cnt.textContent=len+' / '+min;
    }
    function doSend(){
        var txt=inp.value.trim();
        if(txt.length<(DATA.minChars||10)){
            toast('Votre suggestion doit contenir au moins '+(DATA.minChars||10)+' caractères.');
            return;
        }
        try{gmod.Suggest(txt);}catch(e){}
        inp.value='';refresh();
        toast('Suggestion envoyée, merci !');
    }
    inp.addEventListener('input',refresh);
    inp.addEventListener('keydown',function(e){
        if(e.keyCode===13){e.preventDefault();doSend();}
    });
    btn.onclick=function(){snd();doSend();};
    refresh();
}

/* ---------- Avatar (panel Lua superposé) ---------- */
function placeAvatar(){
    var slot=document.getElementById('avatarSlot');
    var r=slot.getBoundingClientRect();
    try{gmod.PlaceAvatar(r.left,r.top,r.width,r.height);}catch(e){}
}

/* ---------- Accroche AFK ---------- */
/* Positionne le callout à droite du menu : la POINTE de la flèche est alignée
   sur le bord droit du menu (donc pointe vers le bouton ZONE AFK) et centrée
   verticalement sur lui. offsetLeft/offsetTop ignorent le transform (nudge),
   donc les mesures restent stables même pendant l'animation. */
function placeCallout(){
    var co=document.getElementById('callout');
    var btn=document.querySelector('.act.afk');
    var win=document.getElementById('window');
    if(!co||!btn||!win)return;
    var arrow=co.querySelector('.coArrow');
    var br=btn.getBoundingClientRect();
    var wr=win.getBoundingClientRect();
    // Position de la flèche DANS le callout (indépendante du transform)
    var arrowLeft=arrow.offsetLeft;
    var arrowMidY=arrow.offsetTop+arrow.offsetHeight/2;
    // Bord gauche de la flèche ~2px à droite du menu -> sa pointe vise le bouton
    co.style.left=(wr.right - arrowLeft + 2)+'px';
    // Flèche centrée verticalement sur le bouton ZONE AFK
    co.style.top=(br.top + br.height/2 - arrowMidY)+'px';
    co.classList.add('show');
}

/* ---------- Fermeture ---------- */
function requestClose(){
    if(state.closing)return;
    state.closing=true;
    document.body.classList.add('closing');
    // Prévenir le Lua TOUT DE SUITE (pas après l'anim) : l'avatar est un panel
    // Lua au-dessus du HTML, il doit être retiré dès le début du fondu sinon
    // il reste affiché seul quelques instants après la fermeture du menu.
    // Le Lua laisse 0.25s à l'animation JS avant de supprimer le panel.
    try{gmod.CloseMenu();}catch(e){}
}
window.SEchapClose=function(){
    if(state.closing)return;
    state.closing=true;
    document.body.classList.add('closing');
};

/* ---------- Init ---------- */
function init(){
    document.getElementById('brandIco').innerHTML=I('sun');
    document.getElementById('headSub').textContent=(DATA.player&&DATA.player.name)?('Bienvenue, '+DATA.player.name):'Accès rapide';
    var lg=document.querySelector('#head .logo');
    if(DATA.logo){
        var lim=document.createElement('img');
        lim.src=DATA.logo;
        lim.onerror=function(){lg.className='logo noimg';};
        lg.insertBefore(lim,lg.firstChild);
    }else{
        lg.className='logo noimg';
    }
    document.getElementById('moneyIco').innerHTML=I('wallet');
    document.getElementById('sugIco').innerHTML=I('bulb');
    document.getElementById('sugSend').innerHTML=I('send')+'<span>Envoyer</span>';
    document.getElementById('closeBtn').innerHTML=I('x');
    document.getElementById('closeBtn').onclick=function(){snd();requestClose();};
    document.getElementById('dim').onclick=requestClose;
    document.addEventListener('keydown',function(e){
        if(e.keyCode===27){e.preventDefault();requestClose();}
    });
    renderProfile();
    renderActs();
    bindComposer();
    // L'avatar Lua et l'accroche sont placés une fois l'anim d'ouverture finie
    setTimeout(placeAvatar,380);
    setTimeout(placeCallout,400);
    // Signale au Lua que la page est prête pour récupérer le focus clavier
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function SEchap:Create()

    -- Clients 32 bits (ou sunset_ui_lua 1) : menu en Lua pur, sans Chromium
    -- (cl_interface_lua.lua). Le HTML ci-dessus reste la version 64 bits.
    if SunsetUI and SunsetUI.UseLua() and self.CreateLua then
        return self:CreateLua()
    end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint(w, h) end

    -- Fermeture Échap garantie quel que soit le panel qui a le focus:
    -- input.IsKeyDown lit l'état brut du clavier (indépendant du focus VGUI).
    -- On attend d'abord le relâchement de la touche qui vient d'ouvrir le menu.
    vFrame.bEscArmed = false
    function vFrame:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            if self.bEscArmed then
                self.bEscArmed = false
                SEchap:Close()
            end
        else
            self.bEscArmed = true
        end
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    -- Sans ça, le clavier reste capté par le DPanel parent (MakePopup) et
    -- le champ de suggestion ne reçoit jamais la frappe
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Bridge JS -> Lua (les callbacks peuvent arriver après fermeture: tout est guardé)
    vHTML:AddFunction("gmod", "CloseMenu", function()
        SEchap:Close()
    end)

    vHTML:AddFunction("gmod", "ButtonAction", function(iIndex)

        local tButton = SEchap.Config.Buttons[math.Round(tonumber(iIndex) or 0)]
        if not tButton or not isfunction(tButton.fcCallback) then return end

        local bOk, sError = pcall(tButton.fcCallback)
        if not bOk then
            print("[SEchap] Button error:", sError)
        end

    end)

    vHTML:AddFunction("gmod", "Suggest", function(sText)

        if not isstring(sText) or #sText < (SEchap.Config.MinChars or 10) then return end
        if #sText > 500 then sText = sText:sub(1, 500) end

        net.Start("SEchap:SuggestPlayer")
            net.WriteString(sText)
        net.SendToServer()

    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Avatar Steam circulaire: AvatarImage superposé au HTML, positionné par le JS
    vHTML:AddFunction("gmod", "PlaceAvatar", function(x, y, w, h)
        SEchap:ShowAvatar(x, y, w, h)
    end)

    -- Appelé par le JS quand la page est prête: on (re)donne le focus clavier
    -- au CEF maintenant qu'il est chargé, pour que la saisie fonctionne
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload()) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même: c'est le fix connu pour que la frappe
    -- clavier atteigne réellement le CEF (RequestFocus seul ne suffit pas
    -- toujours, le focus reste sinon sur le panel Lua parent)
    vHTML:MakePopup()

    return vFrame

end

-- ============================================================================
-- AVATAR (panel Lua superposé au HTML)
-- ============================================================================

local function DrawCirclePoly(x, y, radius, seg)

    local tCir = {}
    table.insert(tCir, { x = x, y = y, u = 0.5, v = 0.5 })
    for i = 0, seg do
        local a = math.rad((i / seg) * -360)
        table.insert(tCir, { x = x + math.sin(a) * radius, y = y + math.cos(a) * radius, u = math.sin(a) / 2 + 0.5, v = math.cos(a) / 2 + 0.5 })
    end
    surface.DrawPoly(tCir)

end

function SEchap:ShowAvatar(x, y, w, h)

    local vFrame = self.vFrame
    if not IsValid(vFrame) then return end

    if IsValid(vFrame.vAvatarPanel) then
        vFrame.vAvatarPanel:Remove()
    end

    x, y = math.Round(tonumber(x) or 0), math.Round(tonumber(y) or 0)
    w, h = math.Round(tonumber(w) or 0), math.Round(tonumber(h) or 0)
    if w <= 0 or h <= 0 then return end

    -- Enfant du DHTML (qui est un popup): un enfant se dessine au-dessus de
    -- son parent, sinon l'avatar serait caché derrière le HTML.
    local vParent = IsValid(vFrame.vHTML) and vFrame.vHTML or vFrame
    local vPanel = vgui.Create("DPanel", vParent)
    vPanel:SetPos(x, y)
    vPanel:SetSize(w, h)
    vPanel:SetMouseInputEnabled(false)

    local vAvatar = vgui.Create("AvatarImage", vPanel)
    vAvatar:SetSize(w, h)
    vAvatar:SetPos(0, 0)
    vAvatar:SetPlayer(LocalPlayer(), 184)
    vAvatar:SetPaintedManually(true)

    function vPanel:Paint(pw, ph)

        local iRadius = math.min(pw, ph) / 2

        -- Masque circulaire (stencil) pour l'avatar carré
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(1)
        render.SetStencilTestMask(1)
        render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
        render.SetStencilPassOperation(STENCILOPERATION_ZERO)
        render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
        render.SetStencilReferenceValue(1)

        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, 255)
        DrawCirclePoly(pw / 2, ph / 2, iRadius - 1, 48)

        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
        render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
        vAvatar:PaintManual()

        render.SetStencilEnable(false)

        -- Point de statut (en ligne) en bas à droite
        local iDotX, iDotY = pw - iRadius * 0.32, ph - iRadius * 0.32
        draw.NoTexture()
        surface.SetDrawColor(14, 17, 38, 255)
        DrawCirclePoly(iDotX, iDotY, 7, 24)
        surface.SetDrawColor(46, 230, 168, 255)
        DrawCirclePoly(iDotX, iDotY, 4.5, 24)

    end

    vFrame.vAvatarPanel = vPanel

end

