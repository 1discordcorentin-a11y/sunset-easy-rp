-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/main/clientside/ui/body.lua
--[[
    UI CLIENT - sunset_afk_v2 (écran AFK DHTML)

    Écran plein écran affiché tant que le joueur est en zone AFK, dans le style
    des autres menus Sunset (F4 / échap) : tout le visuel est rendu en
    HTML/CSS/JS dans un panel DHTML plein écran opaque.

    Le cookie clicker a été retiré : l'écran ne fait plus qu'afficher les gains
    passifs (argent + Suncoins) avec compte à rebours jusqu'au prochain gain.

    Communication :
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture, puis
        QueueJavascript (SunsetAFK.onMoney / onSun / close) sur événements
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)
]]

local config = sunsetAFK.config
local sunsetAFK = sunsetAFK

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
    ["money"] = "garrysmod/save_load1.wav",
    ["sun"]   = "garrysmod/save_load2.wav",
}

-- ============================================================================
-- TEMPLATE HTML
-- ============================================================================

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#070a18; --bg1:#0f1326;
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.18);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --gold:#ffc24b; --red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:var(--bg0)}
button{font-family:inherit}

/* ---------- Fond (dégradés radiaux, pas de blur : rasterizer CEF) ---------- */
#bg{position:absolute;left:0;top:0;right:0;bottom:0;overflow:hidden}
#bg .glowSun{position:absolute;left:50%;bottom:-40rem;width:120rem;height:62rem;margin-left:-60rem;background:radial-gradient(ellipse at 50% 100%,rgba(255,122,72,.30),rgba(255,77,109,.10) 45%,transparent 70%)}
#bg .glowVio{position:absolute;right:-20rem;top:-18rem;width:60rem;height:44rem;background:radial-gradient(ellipse,rgba(120,80,255,.13),transparent 65%)}
.star{position:absolute;border-radius:50%;background:#fff;animation:tw ease-in-out infinite}
@keyframes tw{0%,100%{opacity:.12}50%{opacity:.65}}
body.night #bg{display:none}

#stage{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;opacity:0;animation:fadeIn .45s ease .05s forwards}
@keyframes fadeIn{to{opacity:1}}
body.closing #stage{transition:opacity .22s ease;opacity:0}

/* ---------- Barre du haut ---------- */
#top{display:flex;align-items:center;gap:.9rem;padding:1.5rem 2.2rem}
#brand{display:flex;align-items:center;gap:.95rem}
/* Logo serveur (SF4.Config.LogoImgur) : PNG carré avec de grandes marges
   transparentes haut/bas -> conteneur au ratio du contenu réel (~3.2:1),
   object-fit:cover coupe le vide (même traitement que le menu échap).
   Fallback si le logo ne charge pas : tuile dégradé + icône soleil. */
#brand .logo{width:9.5rem;height:3rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#brand .logo img{width:100%;height:100%;object-fit:cover;display:block}
#brand .logo.noimg{width:3.1rem;height:3.1rem;border-radius:.95rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
#brand .logo svg{display:none;width:1.6rem;height:1.6rem;color:#fff}
#brand .logo.noimg svg{display:block}
#brand .logo.noimg img{display:none}
#brand h1{font-size:1.15rem;font-weight:800;letter-spacing:.01em}
#brand p{font-size:.76rem;color:var(--muted);font-weight:600}
#top .sp{flex:1}
.iconBtn{width:2.8rem;height:2.8rem;border-radius:.8rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0}
.iconBtn svg{width:1.15rem;height:1.15rem}
.iconBtn:hover{color:#fff;border-color:var(--stroke2);background:rgba(255,255,255,.12)}
.iconBtn.off{color:var(--red);border-color:rgba(255,93,108,.35)}
#quitBtn{display:flex;align-items:center;gap:.6rem;padding:.8rem 1.35rem;border-radius:.8rem;border:1px solid rgba(255,93,108,.4);background:rgba(255,93,108,.12);color:var(--red);font-weight:800;font-size:.9rem;cursor:pointer;transition:all .15s ease;flex-shrink:0}
#quitBtn svg{width:1rem;height:1rem}
#quitBtn:hover{background:var(--red);border-color:var(--red);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,93,108,.35)}
#quitBtn:active{transform:scale(.97)}

/* ---------- Zone centrale ---------- */
#mid{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2.2rem;padding:0 2rem;min-height:0}
#hero{text-align:center}
/* pas de filter:drop-shadow sur le texte-dégradé : rasterizer CEF fragile */
#hero h2{font-size:3.4rem;font-weight:800;letter-spacing:.14em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#hero .sub{margin-top:.5rem;font-size:.95rem;font-weight:600;color:var(--muted)}
#elapsed{display:inline-flex;align-items:center;gap:.55rem;margin-top:1rem;padding:.5rem 1.05rem;border-radius:2rem;background:var(--card);border:1px solid var(--stroke);font-size:.8rem;font-weight:700;color:var(--muted)}
#elapsed svg{width:.95rem;height:.95rem;color:var(--acc1)}
#elapsed b{color:var(--txt);font-weight:800}

/* ---------- Cartes de gains ---------- */
#cards{display:flex;gap:1.6rem}
.card{position:relative;width:25rem;border-radius:1.2rem;background:linear-gradient(165deg,#141a36 0%,#0d1024 100%);border:1px solid var(--stroke);padding:1.5rem 1.6rem;overflow:hidden}
.card:before{content:'';position:absolute;left:0;top:0;right:0;height:3px;background:var(--ca)}
.card.money{--ca:linear-gradient(90deg,#2ee6a8,#19b884);--cc:#2ee6a8;--csoft:rgba(46,230,168,.12);--cline:rgba(46,230,168,.3)}
.card.sun{--ca:linear-gradient(90deg,#ffc24b,#ff9d2b);--cc:#ffc24b;--csoft:rgba(255,194,75,.12);--cline:rgba(255,194,75,.3)}
.card .head{display:flex;align-items:center;gap:.8rem}
.card .cIco{width:2.6rem;height:2.6rem;border-radius:.75rem;background:var(--csoft);border:1px solid var(--cline);color:var(--cc);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.card .cIco svg{width:1.25rem;height:1.25rem}
.card .cName{flex:1;font-size:.72rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted)}
.card .rate{padding:.32rem .7rem;border-radius:2rem;background:var(--csoft);border:1px solid var(--cline);color:var(--cc);font-size:.68rem;font-weight:800;white-space:nowrap}
.card .val{margin-top:1.05rem;font-size:2.5rem;font-weight:800;color:var(--txt);line-height:1.1}
.card .val.pop{animation:pop .45s cubic-bezier(.2,.85,.3,1.4)}
@keyframes pop{0%{transform:scale(1)}35%{transform:scale(1.12);color:var(--cc)}100%{transform:scale(1)}}
.card .valSub{font-size:.78rem;font-weight:600;color:var(--muted2);margin-top:.15rem}
.card .track{margin-top:1.15rem;height:.55rem;border-radius:.3rem;background:rgba(255,255,255,.07);overflow:hidden}
.card .fill{height:100%;width:0%;border-radius:.3rem;background:var(--ca);transition:width .3s linear}
.card .fill.snap{transition:none}
.card .foot{display:flex;align-items:center;justify-content:space-between;margin-top:.6rem;font-size:.74rem;font-weight:700}
.card .foot .lbl{color:var(--muted2)}
.card .foot .cd{color:var(--cc);font-variant-numeric:tabular-nums}
.gain{position:absolute;right:1.4rem;top:4.2rem;font-size:1.05rem;font-weight:800;color:var(--cc);pointer-events:none;animation:gainUp 1.5s ease forwards;text-shadow:0 .15rem .6rem rgba(0,0,0,.5)}
@keyframes gainUp{0%{opacity:0;transform:translateY(.6rem)}15%{opacity:1}100%{opacity:0;transform:translateY(-2.6rem)}}

/* ---------- Pied de page ---------- */
#foot{text-align:center;padding:1.5rem 2rem 1.8rem}
#foot p{font-size:.8rem;font-weight:600;color:var(--muted2)}
#foot p b{color:var(--acc1);font-weight:800}

/* ---------- Mode nuit (écran noir, GPU au repos) ---------- */
#night{position:absolute;left:0;top:0;right:0;bottom:0;background:#000;z-index:100;display:none;flex-direction:column;align-items:center;justify-content:center;gap:.9rem;cursor:pointer}
body.night #night{display:flex}
#night .nTitle{font-size:1.25rem;font-weight:800;color:#fff}
#night .nSub{font-size:.85rem;font-weight:600;color:#9aa0c3}
#night.quiet .nTitle,#night.quiet .nSub{display:none}
</style>
</head>
<body>
<div id="bg"><div class="glowSun"></div><div class="glowVio"></div></div>

<div id="stage">
    <header id="top">
        <div id="brand">
            <div class="logo" id="brandLogo"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><line x1="12" y1="2" x2="12" y2="4"/><line x1="12" y1="20" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.34" y2="6.34"/><line x1="17.66" y1="17.66" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4" y2="12"/><line x1="20" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.34" y2="17.66"/><line x1="17.66" y1="6.34" x2="19.07" y2="4.93"/></svg></div>
            <div><h1>Zone AFK</h1><p id="brandSub"></p></div>
        </div>
        <div class="sp"></div>
        <button class="iconBtn" id="soundBtn" title="Son"></button>
        <button class="iconBtn" id="nightBtn" title="Mode nuit"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg></button>
        <button id="quitBtn"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg><span>Quitter la zone AFK</span></button>
    </header>

    <main id="mid">
        <div id="hero">
            <h2>ZONE AFK</h2>
            <div class="sub" id="heroSub"></div>
            <div id="elapsed"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg><span>En AFK depuis&nbsp;<b id="elapsedVal">00:00</b></span></div>
        </div>

        <div id="cards">
            <div class="card money">
                <div class="head">
                    <div class="cIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="1" y="4" width="22" height="16" rx="2"/><circle cx="12" cy="12" r="3"/><line x1="5" y1="12" x2="5" y2="12"/><line x1="19" y1="12" x2="19" y2="12"/></svg></div>
                    <div class="cName">Argent</div>
                    <div class="rate" id="moneyRate"></div>
                </div>
                <div class="val" id="moneyVal">0 €</div>
                <div class="valSub">gagnés cette session</div>
                <div class="track"><div class="fill" id="moneyFill"></div></div>
                <div class="foot"><span class="lbl">Prochain gain</span><span class="cd" id="moneyCd">--:--</span></div>
            </div>

            <div class="card sun">
                <div class="head">
                    <div class="cIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></div>
                    <div class="cName">Suncoins</div>
                    <div class="rate" id="sunRate"></div>
                </div>
                <div class="val" id="sunVal">0</div>
                <div class="valSub">gagnés cette session</div>
                <div class="track"><div class="fill" id="sunFill"></div></div>
                <div class="foot"><span class="lbl">Prochain gain</span><span class="cd" id="sunCd">--:--</span></div>
            </div>
        </div>
    </main>

    <footer id="foot"><p id="footTxt"></p></footer>
</div>

<div id="night">
    <div class="nTitle" id="nightHint"></div>
    <div class="nSub" id="nightCd"></div>
</div>

<script>
var DATA = __PAYLOAD__;

var ICONS = {
    soundOn:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07"/></svg>',
    soundOff:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>'
};

var state = {
    closing: false,
    night: false,
    sound: true,
    money: 0,
    sun: 0,
    openAt: Date.now(),
    moneyDeadline: Date.now() + (DATA.moneyRemaining || DATA.moneySeconds || 60) * 1000,
    sunDeadline: Date.now() + (DATA.sunRemaining || DATA.sunSeconds || 600) * 1000
};

function snd(k){ if(!state.sound) return; try{gmod.PlaySound(k);}catch(e){} }
function fmt(n){ return String(Math.floor(n)).replace(/\B(?=(\d{3})+(?!\d))/g,' '); }
function pad(n){ return (n<10?'0':'')+n; }
function mmss(ms){
    var s=Math.max(0,Math.ceil(ms/1000));
    var h=Math.floor(s/3600); s-=h*3600;
    var m=Math.floor(s/60);   s-=m*60;
    return (h>0? h+':'+pad(m):m<10?'0'+m:m)+':'+pad(s);
}

/* ---------- Fond étoilé (généré une fois, purement décoratif) ---------- */
(function(){
    var bg=document.getElementById('bg');
    for(var i=0;i<26;i++){
        var st=document.createElement('div');
        st.className='star';
        var sz=(1+Math.random()*2.2);
        st.style.width=sz+'px'; st.style.height=sz+'px';
        st.style.left=(Math.random()*100)+'%';
        st.style.top=(Math.random()*55)+'%';
        st.style.animationDuration=(2.2+Math.random()*3)+'s';
        st.style.animationDelay=(Math.random()*3)+'s';
        bg.appendChild(st);
    }
})();

/* ---------- Compteurs / barres (4 Hz, pas besoin de rAF) ---------- */
function setBar(fillId, cdId, deadline, total){
    var remaining=deadline-Date.now();
    if(remaining<0) remaining=0;
    var pct=100*(1-remaining/(total*1000));
    if(pct<0)pct=0; if(pct>100)pct=100;
    document.getElementById(fillId).style.width=pct+'%';
    document.getElementById(cdId).textContent=mmss(remaining);
}
function tick(){
    if(state.closing) return;
    setBar('moneyFill','moneyCd',state.moneyDeadline,DATA.moneySeconds||60);
    setBar('sunFill','sunCd',state.sunDeadline,DATA.sunSeconds||600);
    document.getElementById('elapsedVal').textContent=mmss(Date.now()-state.openAt);
}
setInterval(tick,250);

function renderTotals(){
    document.getElementById('moneyVal').textContent=fmt(state.money)+' €';
    document.getElementById('sunVal').textContent=fmt(state.sun);
}
function popValue(sel){
    var el=document.getElementById(sel);
    el.classList.remove('pop');
    void el.offsetWidth; /* re-déclenche l'animation */
    el.classList.add('pop');
}
function spawnGain(cardSel,text){
    var card=document.querySelector(cardSel);
    var g=document.createElement('div');
    g.className='gain'; g.textContent=text;
    card.appendChild(g);
    setTimeout(function(){ if(g.parentNode) g.parentNode.removeChild(g); },1600);
}
/* Remet la barre à 0 sans jouer la transition de largeur à l'envers */
function resetBar(fillId){
    var f=document.getElementById(fillId);
    f.classList.add('snap'); f.style.width='0%';
    void f.offsetWidth;
    f.classList.remove('snap');
}

/* ---------- API appelée depuis le Lua ---------- */
window.SunsetAFK = {
    onMoney: function(){
        state.money += (DATA.moneyPerGen||0);
        state.moneyDeadline = Date.now() + (DATA.moneySeconds||60)*1000;
        renderTotals(); popValue('moneyVal'); resetBar('moneyFill');
        spawnGain('.card.money','+'+fmt(DATA.moneyPerGen||0)+' €');
        snd('money'); tick();
    },
    onSun: function(){
        state.sun += (DATA.sunPerGen||0);
        state.sunDeadline = Date.now() + (DATA.sunSeconds||600)*1000;
        renderTotals(); popValue('sunVal'); resetBar('sunFill');
        spawnGain('.card.sun','+'+fmt(DATA.sunPerGen||0)+' Suncoin'+((DATA.sunPerGen||0)>1?'s':''));
        snd('sun'); tick();
    },
    close: function(){
        if(state.closing) return;
        state.closing=true;
        document.body.classList.add('closing');
    }
};

/* ---------- Mode nuit ---------- */
var nightTimer=null;
function enterNight(){
    if(state.night) return;
    state.night=true;
    document.body.classList.add('night');
    var night=document.getElementById('night');
    night.classList.remove('quiet');
    var left=30;
    var cd=document.getElementById('nightCd');
    cd.textContent='Ce message disparaît dans : '+left+'s';
    clearInterval(nightTimer);
    nightTimer=setInterval(function(){
        left--;
        if(left<=0){ clearInterval(nightTimer); night.classList.add('quiet'); return; }
        cd.textContent='Ce message disparaît dans : '+left+'s';
    },1000);
}
function exitNight(){
    if(!state.night) return;
    state.night=false;
    clearInterval(nightTimer);
    document.body.classList.remove('night');
}
document.addEventListener('keydown',function(){ if(state.night) exitNight(); });
document.getElementById('night').addEventListener('mousedown',exitNight);

/* ---------- Init ---------- */
function init(){
    document.getElementById('brandSub').textContent=DATA.welcome||'';

    var lg=document.getElementById('brandLogo');
    if(DATA.logo){
        var lim=document.createElement('img');
        lim.src=DATA.logo;
        lim.onerror=function(){lg.className='logo noimg';};
        lg.insertBefore(lim,lg.firstChild);
    }else{
        lg.className='logo noimg';
    }
    document.getElementById('heroSub').textContent=DATA.motivation||'';
    document.getElementById('footTxt').innerHTML='Tu gagnes <b>'+fmt(DATA.moneyPerGen||0)+' €</b> par minute et <b>'+fmt(DATA.sunPerGen||1)+' Suncoin</b> toutes les '+Math.round((DATA.sunSeconds||600)/60)+' minutes tant que tu restes ici.';
    document.getElementById('moneyRate').textContent=fmt(DATA.moneyPerGen||0)+' € / min';
    document.getElementById('sunRate').textContent=fmt(DATA.sunPerGen||1)+' Suncoin / '+Math.round((DATA.sunSeconds||600)/60)+' min';
    document.getElementById('nightHint').textContent=DATA.nightHint||'Appuie sur n’importe quelle touche pour quitter le mode nuit.';

    var sb=document.getElementById('soundBtn');
    function refreshSound(){
        sb.innerHTML=state.sound?ICONS.soundOn:ICONS.soundOff;
        sb.classList.toggle('off',!state.sound);
    }
    sb.onclick=function(){ state.sound=!state.sound; refreshSound(); snd('click'); };
    refreshSound();

    document.getElementById('nightBtn').onclick=function(){ snd('click'); enterNight(); };
    document.getElementById('quitBtn').onclick=function(){ snd('click'); try{gmod.Leave();}catch(e){} };
    document.getElementById('quitBtn').onmouseenter=function(){ snd('hover'); };

    renderTotals(); tick();
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================================================
-- PAYLOAD Lua -> JS
-- ============================================================================

local function BuildPayload(moneyRemaining, sunRemaining)
    return {
        -- Logo serveur récupéré du menu F4 ; fallback JS (tuile soleil) si
        -- l'addon F4 n'est pas chargé ou si l'image ne charge pas.
        logo = SF4 and SF4.Config and SF4.Config.LogoImgur or nil,
        welcome = config.welcomeText,
        motivation = config.motivationText,
        nightHint = config.nightModeOffText,
        moneyPerGen = config.moneyGeneratedPerGeneration,
        moneySeconds = config.secondsPerMoneyGeneration,
        sunPerGen = config.sunCoinGeneratedPerGeneration,
        sunSeconds = config.secondsPerSunCoinGeneration,
        moneyRemaining = moneyRemaining or config.secondsPerMoneyGeneration,
        sunRemaining = sunRemaining or config.secondsPerSunCoinGeneration,
    }
end

-- Même payload pour la version Lua (body_lua.lua)
sunsetAFK.ui.BuildPayload = BuildPayload

-- ============================================================================
-- CRÉATION / FERMETURE
-- ============================================================================

function sunsetAFK.ui.createBody(moneyRemaining, sunRemaining)

    -- Clients 32 bits (ou sunset_ui_lua 1) : écran en Lua pur, sans Chromium
    -- (body_lua.lua). Le HTML ci-dessus reste la version 64 bits.
    if SunsetUI and SunsetUI.UseLua() and sunsetAFK.ui.createBodyLua then
        return sunsetAFK.ui.createBodyLua(moneyRemaining, sunRemaining)
    end

    if IsValid(sunsetAFK.ui.body) then sunsetAFK.ui.body:Remove() end

    local frame = vgui.Create("DPanel")
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:MakePopup()
    frame.Paint = function() end

    local vHTML = vgui.Create("DHTML", frame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    frame.vHTML = vHTML

    -- Bridge JS -> Lua
    vHTML:AddFunction("gmod", "Leave", function()
        RunConsoleCommand("sunsetAFK_returnFromAFK")
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Page prête : focus clavier au CEF (mode nuit = sortie sur touche)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload(moneyRemaining, sunRemaining)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même : fix connu pour que la frappe clavier
    -- atteigne réellement le CEF (nécessaire pour sortir du mode nuit)
    vHTML:MakePopup()

    -- API conservée pour clientside/network.lua (événements de génération)
    frame.moneyFrame = {
        onGeneration = function()
            if IsValid(vHTML) then
                vHTML:QueueJavascript("window.SunsetAFK&&window.SunsetAFK.onMoney();")
            end
        end
    }
    frame.sunCoinFrame = {
        onGeneration = function()
            if IsValid(vHTML) then
                vHTML:QueueJavascript("window.SunsetAFK&&window.SunsetAFK.onSun();")
            end
        end
    }

    sunsetAFK.ui.body = frame

end

-- Fermeture douce : fondu JS puis suppression du panel
function sunsetAFK.ui.closeBody()

    local frame = sunsetAFK.ui.body
    if not IsValid(frame) then return end

    -- Écran en Lua pur (clients 32 bits) : fondu géré par body_lua.lua
    if frame.bSunsetLua and sunsetAFK.ui.closeBodyLua then
        return sunsetAFK.ui.closeBodyLua(frame)
    end

    if frame.bClosing then return end
    frame.bClosing = true

    if IsValid(frame.vHTML) then
        frame.vHTML:QueueJavascript("window.SunsetAFK&&window.SunsetAFK.close();")
    end

    timer.Simple(0.28, function()
        if IsValid(frame) then frame:Remove() end
    end)

end

