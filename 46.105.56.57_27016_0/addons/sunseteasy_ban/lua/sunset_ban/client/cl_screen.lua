-- oink.industries
-- lua source: addons/sunseteasy_ban/lua/sunset_ban/client/cl_screen.lua
--[[
    SunsetEasyRP - Ban System
    Ecran de ban fullscreen en DHTML (meme pattern que le menu echap :
    payload JSON injecte dans le HTML, bridge JS -> Lua via AddFunction).

    Points importants :
    - Fond noir OPAQUE (la map n'est pas visible derriere).
    - Le panel n'a PAS le focus clavier : Echap part a l'engine ->
      OnPauseMenuShow -> le menu echap (opti_sunset_echapmenu) s'ouvre
      AU-DESSUS de l'ecran de ban (son popup est cree apres le notre).
      Ne JAMAIS remettre de handler OnPauseMenuShow ici : l'ancien pattern
      "cacher puis re-MakePopup" repassait par-dessus le menu echap.
    - Le decompte tourne en JS (vitesse x2), resynchronise par le Lua a
      chaque changement de la NWVar (~3s).
]]--

local screenPanel = nil

-- Sons UI joues depuis le JS (whitelist, le JS n'envoie qu'une cle)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- URLs ouvrables depuis le JS (whitelist, le JS n'envoie qu'une cle)
local function URLFromKey(sKey)
    if sKey == "discord" then return SBan.Config.DiscordURL end
    if sKey == "shop" then return SBan.Config.UnbanShopURL end
end

-- ============================================================================
-- PAYLOAD Lua -> JS
-- ============================================================================

local function BuildPayload(ply)
    return {
        perma = ply:SBan_IsPerma(),
        timeLeft = ply:SBan_TimeLeft(),
        money = ply:SBan_Money(),
        moneyPerMin = SBan.Config.MoneyPerMinute,
        multiplier = SBan.Config.TimeMultiplier or 2,
        reason = ply:SBan_Reason(),
        staff = ply:SBan_Staff(),
        discordUrl = SBan.Config.DiscordURL,
        -- Logo serveur recupere du menu F4 / menu echap si presents
        logo = (SF4 and SF4.Config and SF4.Config.LogoImgur)
            or (SEchap and SEchap.Config and SEchap.Config.Logo) or ""
    }
end

-- ============================================================================
-- TEMPLATE HTML
-- ============================================================================

local sBanHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#04050c; --bg1:#0f1326;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --gradGold:linear-gradient(135deg,#ffd964,#ffb13b 55%,#ff8a2b);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
    --blurple:#5865f2;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
/* Fond noir COMPLET : on ne doit pas voir la map derriere */
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:var(--bg0)}
svg{width:1.05rem;height:1.05rem;flex-shrink:0}
button{font-family:inherit}

/* Halos decoratifs sur le fond noir */
#bgfx{position:absolute;inset:0;pointer-events:none;overflow:hidden}
#bgfx:before{content:'';position:absolute;width:60rem;height:60rem;left:50%;top:-38rem;transform:translateX(-50%);background:radial-gradient(circle,rgba(255,122,72,.10),transparent 62%)}
#bgfx:after{content:'';position:absolute;width:52rem;height:52rem;left:50%;bottom:-36rem;transform:translateX(-50%);background:radial-gradient(circle,rgba(255,77,109,.07),transparent 62%)}

/* ---------- Carte centree ---------- */
#window{position:absolute;left:50%;top:50%;width:46rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.3rem;overflow:hidden;background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.75);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:26rem;height:26rem;left:-10rem;top:-12rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
#window:after{content:'';position:absolute;width:28rem;height:28rem;right:-12rem;bottom:-14rem;background:radial-gradient(circle,rgba(120,80,255,.11),transparent 65%);pointer-events:none}

/* ---------- Header (banniere degrade) ---------- */
#head{position:relative;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.15rem;padding:1.5rem 1.3rem 1.35rem;background:var(--grad);z-index:1}
#head h1{font-size:1.9rem;font-weight:800;letter-spacing:.06em;color:#fff;text-shadow:0 .15rem .6rem rgba(0,0,0,.25)}
#head p{font-size:.8rem;color:rgba(255,255,255,.85);font-weight:600}
#head .logo{position:absolute;left:1.1rem;top:50%;transform:translateY(-50%);width:7.5rem;height:2.6rem;overflow:hidden;display:flex;align-items:center}
#head .logo img{width:100%;height:100%;object-fit:cover}

/* ---------- Compteur ---------- */
#timerZone{display:flex;flex-direction:column;align-items:center;gap:.3rem;padding:1.35rem 1.3rem 1.1rem;position:relative;z-index:1}
#timerZone .lbl{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
#time{font-size:2.7rem;font-weight:800;letter-spacing:.02em;color:var(--red);text-shadow:0 0 1.6rem rgba(255,93,108,.35);font-variant-numeric:tabular-nums}
#time.soon{animation:pulse 1s ease-in-out infinite}
@keyframes pulse{0%,100%{transform:scale(1)}50%{transform:scale(1.05)}}

/* ---------- Infos raison / staff ---------- */
#grid{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;padding:0 1.3rem;position:relative;z-index:1}
.box{display:flex;flex-direction:column;align-items:center;gap:.3rem;padding:.85rem .9rem;border-radius:.85rem;background:var(--card);border:1px solid var(--stroke);text-align:center}
.box .k{font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
.box .v{font-size:.95rem;font-weight:700;color:var(--txt);max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}

/* ---------- Chips avantages ---------- */
#chips{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;padding:.7rem 1.3rem 0;position:relative;z-index:1}
.chip{display:flex;flex-direction:column;align-items:center;gap:.25rem;padding:.85rem .9rem;border-radius:.85rem;text-align:center}
.chip .t{font-size:.95rem;font-weight:800}
.chip .d{font-size:.74rem;color:var(--muted);font-weight:500;line-height:1.45}
.chip.gold{background:rgba(255,194,75,.09);border:1px solid rgba(255,194,75,.28)}
.chip.gold .t{color:var(--gold)}
.chip.green{background:rgba(46,230,168,.08);border:1px solid rgba(46,230,168,.26)}
.chip.green .t{color:var(--green)}
.chip.red{grid-column:1/-1;background:rgba(255,93,108,.09);border:1px solid rgba(255,93,108,.3)}
.chip.red .t{color:var(--red)}
#moneyVal{color:var(--green);font-weight:800;display:inline-block}
#moneyVal.bump{animation:bump .4s ease}
@keyframes bump{0%{transform:scale(1)}40%{transform:scale(1.25)}100%{transform:scale(1)}}

/* ---------- Discord ---------- */
#discordBox{margin:.85rem 1.3rem 0;padding:1rem 1.1rem .95rem;border-radius:.9rem;background:var(--card);border:1px solid var(--stroke);text-align:center;position:relative;z-index:1}
#discordBox .t{font-size:.95rem;font-weight:800}
#discordBox .d{font-size:.76rem;color:var(--muted);font-weight:500;margin-top:.15rem}
#discordBox .url{font-size:.85rem;font-weight:800;color:var(--gold);margin-top:.3rem}
#discordBox .row{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;margin-top:.8rem}
.btn{display:flex;align-items:center;justify-content:center;gap:.55rem;padding:.78rem .9rem;border-radius:.8rem;border:none;font-weight:800;font-size:.85rem;letter-spacing:.03em;cursor:pointer;transition:all .15s ease}
.btn:active{transform:scale(.97)}
.btn.grad{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.3rem rgba(255,99,79,.32)}
.btn.grad:hover{filter:brightness(1.12);transform:translateY(-1px)}
.btn.ghost{background:var(--card2);color:var(--muted);border:1px solid var(--stroke)}
.btn.ghost:hover{color:var(--txt);border-color:var(--stroke2);transform:translateY(-1px)}
.btn.gold{background:var(--gradGold);color:#3a2300;box-shadow:0 .4rem 1.3rem rgba(255,170,50,.3)}
.btn.gold:hover{filter:brightness(1.08);transform:translateY(-1px)}

/* ---------- Payer un deban ---------- */
#payBox{display:flex;align-items:center;gap:1rem;margin:.7rem 1.3rem 0;padding:.85rem 1rem;border-radius:.9rem;background:rgba(255,194,75,.07);border:1px solid rgba(255,194,75,.25);position:relative;z-index:1}
#payBox .txt{flex:1;min-width:0;text-align:left}
#payBox .t{font-size:.92rem;font-weight:800;color:var(--gold)}
#payBox .d{font-size:.74rem;color:var(--muted);font-weight:500;margin-top:.12rem}
#payBox .btn{flex-shrink:0;padding:.78rem 1.3rem}

/* ---------- Footer ---------- */
#foot{padding:1rem 1.3rem 1.2rem;text-align:center;position:relative;z-index:1}
#foot p{font-size:.72rem;color:var(--muted2);font-weight:500;line-height:1.6}

/* ---------- Toast ---------- */
#toast{position:absolute;bottom:1.4rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:50;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
</style>
</head>
<body>
<div id="bgfx"></div>
<div id="window">
    <header id="head">
        <div class="logo"><img id="logoImg" alt=""></div>
        <h1>VOUS ÊTES BANNI</h1>
        <p>SunsetEasyRP — Système de sanction</p>
    </header>

    <section id="timerZone">
        <div class="lbl" id="timeLbl">Temps restant avant votre déban</div>
        <div id="time">--</div>
    </section>

    <section id="grid">
        <div class="box"><div class="k">Raison</div><div class="v" id="reason"></div></div>
        <div class="box"><div class="k">Banni par</div><div class="v" id="staff"></div></div>
    </section>

    <section id="chips"></section>

    <section id="discordBox">
        <div class="t">Vous pensez que ce ban est injustifié ?</div>
        <div class="d">Faites une demande de déban sur notre Discord :</div>
        <div class="url" id="discordUrl"></div>
        <div class="row">
            <button class="btn grad" id="btnDiscord"></button>
            <button class="btn ghost" id="btnCopy"></button>
        </div>
    </section>

    <section id="payBox">
        <div class="txt">
            <div class="t">Vous voulez réparer vos erreurs ?</div>
            <div class="d">Vous pouvez payer un déban sur la boutique pour revenir jouer immédiatement.</div>
        </div>
        <button class="btn gold" id="btnPay"></button>
    </section>

    <footer id="foot"><p id="footTxt"></p></footer>
    <div id="toast"></div>
</div>
<script>
var DATA = __PAYLOAD__;

var ICONS = {
    msg:'<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>',
    copy:'<rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>',
    cart:'<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+ICONS[n]+'</svg>';}

function snd(){try{gmod.PlaySound('click');}catch(e){}}
var toastTimer;
function toast(msg){
    var t=document.getElementById('toast');
    t.textContent=msg;t.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer=setTimeout(function(){t.classList.remove('show');},1800);
}

function fmtMoney(n){return String(Math.max(0,Math.floor(n))).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function fmtTime(s){
    s=Math.max(0,Math.ceil(s));
    var j=Math.floor(s/86400),h=Math.floor(s%86400/3600),m=Math.floor(s%3600/60),sec=s%60;
    function p(n){return (n<10?'0':'')+n;}
    if(j>0)return j+'j '+p(h)+'h '+p(m)+'m '+p(sec)+'s';
    if(h>0)return h+'h '+p(m)+'m '+p(sec)+'s';
    if(m>0)return m+'m '+p(sec)+'s';
    return sec+'s';
}

/* ---------- Etat ---------- */
var t=DATA.timeLeft||0;
var money=DATA.money||0;

function renderTime(){
    var el=document.getElementById('time');
    if(DATA.perma){el.textContent='PERMANENT';return;}
    el.textContent=fmtTime(t);
    el.classList.toggle('soon',t<=60);
}
function renderMoney(){
    var el=document.getElementById('moneyVal');
    if(el)el.textContent=fmtMoney(money)+' $';
}

/* Resync depuis le Lua (a chaque changement de NWVar) */
window.SBanSync=function(nt,nm){
    t=nt;
    if(nm!==money){
        money=nm;
        renderMoney();
        var el=document.getElementById('moneyVal');
        if(el){el.classList.remove('bump');void el.offsetWidth;el.classList.add('bump');}
    }
    renderTime();
};

/* Decompte local a vitesse x2 entre deux resyncs */
setInterval(function(){
    if(DATA.perma)return;
    t-=0.25*(DATA.multiplier||2);
    renderTime();
},250);

/* ---------- Init ---------- */
function init(){
    if(DATA.logo){
        var im=document.getElementById('logoImg');
        im.src=DATA.logo;
        im.onerror=function(){im.style.display='none';};
    }

    document.getElementById('reason').textContent=DATA.reason||'Aucune raison';
    document.getElementById('staff').textContent=DATA.staff||'Console';
    document.getElementById('discordUrl').textContent=DATA.discordUrl||'';

    if(DATA.perma){
        document.getElementById('timeLbl').textContent='Durée du ban';
        document.getElementById('chips').innerHTML=
            '<div class="chip red"><div class="t">BAN PERMANENT</div>'+
            '<div class="d">Seule une demande de déban acceptée sur notre Discord peut lever cette sanction.</div></div>';
        document.getElementById('footTxt').innerHTML='Vous pouvez quitter le jeu à tout moment (touche Échap).';
    }else{
        var mult=DATA.multiplier||2;
        document.getElementById('chips').innerHTML=
            '<div class="chip gold"><div class="t">TEMPS x'+mult+'</div>'+
            '<div class="d">En restant connecté ici, votre temps<br>s\'écoule '+mult+'x plus vite !</div></div>'+
            '<div class="chip green"><div class="t">+'+fmtMoney(DATA.moneyPerMin||0)+' $ / MINUTE</div>'+
            '<div class="d">Gagnés en attendant :<br><span id="moneyVal"></span></div></div>';
        document.getElementById('footTxt').innerHTML=
            'Vous serez automatiquement déban à la fin du temps.<br>'+
            'Si vous vous déconnectez, le temps continue à vitesse normale (x1).';
        renderMoney();
    }

    var bd=document.getElementById('btnDiscord');
    bd.innerHTML=I('msg')+'<span>OUVRIR LE DISCORD</span>';
    bd.onclick=function(){snd();try{gmod.OpenURL('discord');}catch(e){}};
    bd.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};

    var bc=document.getElementById('btnCopy');
    bc.innerHTML=I('copy')+'<span>COPIER LE LIEN</span>';
    bc.onclick=function(){snd();try{gmod.CopyDiscord();}catch(e){}toast('Lien Discord copié !');};
    bc.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};

    var bp=document.getElementById('btnPay');
    bp.innerHTML=I('cart')+'<span>PAYER UN DÉBAN</span>';
    bp.onclick=function(){snd();try{gmod.OpenURL('shop');}catch(e){}};
    bp.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};

    renderTime();
}
init();
</script>
</body>
</html>]==]

-- ============================================================================
-- ECRAN - VERSION LUA (clients 32 bits, kit SunsetUI)
--
-- En 32 bits, le Chromium du DHTML plein ecran epuise la memoire et fait
-- crasher le jeu : l'ecran de ban est alors dessine en VGUI avec le kit
-- SunsetUI (choisi par OpenBanScreen quand SunsetUI.UseLua()). Meme contenu
-- (BuildPayload), memes actions (OpenURL discord / shop, copie du lien),
-- meme decompte local a vitesse x multiplicateur resynchronise par les
-- NWVars (equivalent de SBanSync).
--
-- Ce n'est PAS un SUI.Menu : il ne doit pas etre dans SunsetUI.tOpen (Echap
-- le fermerait au lieu d'ouvrir le menu echap par-dessus). Simple DPanel
-- plein ecran, clavier laisse a l'engine, comme la version DHTML.
--
-- Le rem de la page vaut min(vh/60, vw/100), celui du kit min(vh/52,
-- vw/82) : K convertit les tailles du CSS vers le kit.
-- ============================================================================

local K = 52 / 60
local TAU = math.pi * 2

-- Couleurs propres a l'ecran (creees une fois, pre-melangees sur la fenetre)
local cBanBg      = Color(4, 5, 12)           -- --bg0 : fond noir opaque
local cHeadSub    = Color(255, 255, 255, 217) -- rgba(255,255,255,.85)
local cTitleShad  = Color(0, 0, 0, 64)        -- text-shadow du titre
local cGoldBg     = Color(38, 37, 48)         -- rgba(255,194,75,.09)
local cGoldLine   = Color(84, 69, 53)         -- rgba(255,194,75,.28)
local cGreenBg    = Color(19, 38, 55)         -- rgba(46,230,168,.08)
local cGreenLine  = Color(25, 75, 77)         -- rgba(46,230,168,.26)
local cRedBg      = Color(38, 27, 51)         -- rgba(255,93,108,.09)
local cRedLine    = Color(88, 43, 64)         -- rgba(255,93,108,.3)
local cPayBg      = Color(34, 33, 47)         -- rgba(255,194,75,.07)
local cPayLine    = Color(77, 64, 53)         -- rgba(255,194,75,.25)
local cPayA       = Color(255, 217, 100)      -- --gradGold #ffd964
local cPayMid     = Color(255, 177, 59)       -- #ffb13b
local cPayB       = Color(255, 138, 43)       -- #ff8a2b
local cPayTxt     = Color(58, 35, 0)          -- #3a2300
local cHaloPurple = Color(120, 80, 255)       -- halo bas droite de la fenetre

-- Polices (peu de couples poids / taille, partages avec le reste du kit)
local tBFontDefs = {
    h1    = { "Bold", 1.9 },
    head  = { "SemiBold", 0.8 },
    lbl   = { "Bold", 0.65 },     -- intitules en majuscules espacees
    time  = { "Bold", 2.7 },
    val   = { "Bold", 0.95 },     -- valeurs, titres des encarts
    desc  = { "Medium", 0.75 },   -- descriptions, pied de page
    money = { "Bold", 0.75 },
    url   = { "Bold", 0.85 },
}
local tBFontCache = {}

local function BF(sKey)
    local sFont = tBFontCache[sKey]
    if sFont then return sFont end
    local t = tBFontDefs[sKey]
    sFont = SunsetUI.Font(t[1], t[2] * K)
    tBFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SBan:LuaFonts", function()
    tBFontCache = {}
end)

-- rem du CSS -> pixels ecran
local function E(n) return SunsetUI.R(n * K) end

-- Hauteur de ligne : une police GMod fait ~1.22 fois sa taille
local function LH(sFont, f) return math.Round(draw.GetFontHeight(sFont) * f) end

local function EaseOut(p)
    local q = 1 - p
    return 1 - q * q * q
end

-- Sons (meme whitelist que le pont JS)
local function PlayBanSound(sKey)
    local sSound = tUISounds[sKey]
    if sSound then surface.PlaySound(sSound) end
end

-- Glyphes hors Latin-1 (tirets longs, apostrophe courbe...) -> ASCII
local tLatin1 = {
    ["\226\128\147"] = "-", ["\226\128\148"] = "-",
    ["\226\128\153"] = "'", ["\226\128\166"] = "...",
}
local function Latin1(s)
    return (string.gsub(tostring(s or ""), "\226\128[\147\148\153\166]", tLatin1))
end

-- fmtTime() du JS
local function FormatBanTime(s)
    s = math.max(0, math.ceil(s))
    local j = math.floor(s / 86400)
    local h = math.floor(s % 86400 / 3600)
    local m = math.floor(s % 3600 / 60)
    local sec = s % 60
    if j > 0 then return ("%dj %02dh %02dm %02ds"):format(j, h, m, sec) end
    if h > 0 then return ("%dh %02dm %02ds"):format(h, m, sec) end
    if m > 0 then return ("%dm %02ds"):format(m, sec) end
    return ("%ds"):format(sec)
end

-- fmtMoney() du JS : milliers separes par un espace
local function FormatBanMoney(n)
    local s = tostring(math.floor(math.max(0, tonumber(n) or 0)))
    local sOut = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (sOut:gsub("^ ", ""))
end

-- ---- Dessin sans allocation ----
local mGradL = Material("vgui/gradient-l") -- opaque a gauche -> transparent a droite
local mGradR = Material("vgui/gradient-r") -- opaque a droite -> transparent a gauche
local mGradU = Material("vgui/gradient-u") -- opaque en haut  -> transparent en bas

-- Stencil sans fonction anonyme. Pendant le rendu un pixel hors masque reste
-- hors masque (FailOperation KEEP) : plusieurs couches de degrade possibles.
local function StencilBegin()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilApply()
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Disque de rayon quelconque (polygone reutilise)
local CIRCLE_SEG = 48
local tCirCos, tCirSin, tCirPoly = {}, {}, {}
for i = 1, CIRCLE_SEG do
    local a = (i - 1) / CIRCLE_SEG * TAU
    tCirCos[i], tCirSin[i] = math.cos(a), math.sin(a)
    tCirPoly[i] = { x = 0, y = 0 }
end

local function FillCircle(cx, cy, r, c)
    for i = 1, CIRCLE_SEG do
        local p = tCirPoly[i]
        p.x, p.y = cx + tCirCos[i] * r, cy + tCirSin[i] * r
    end
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tCirPoly)
end

-- Rectangle arrondi plein en polygone : masque de stencil exact (les coins
-- textures de draw.RoundedBox ecrivent aussi leurs pixels vides)
local RR_SEG = 6
local tRRCos, tRRSin, tRRPoly = {}, {}, {}
for k = 0, RR_SEG do
    local a = k / RR_SEG * math.pi / 2
    tRRCos[k], tRRSin[k] = math.cos(a), math.sin(a)
end
for i = 1, (RR_SEG + 1) * 4 do tRRPoly[i] = { x = 0, y = 0 } end

local function FillRoundRect(x, y, w, h, r, c)
    r = math.max(0, math.min(r, w / 2, h / 2))
    local n = 0
    local cx, cy = x + r, y + r
    for k = 0, RR_SEG do -- haut gauche : gauche -> haut
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx - tRRCos[k] * r, cy - tRRSin[k] * r
    end
    cx = x + w - r
    for k = 0, RR_SEG do -- haut droit : haut -> droite
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx + tRRSin[k] * r, cy - tRRCos[k] * r
    end
    cy = y + h - r
    for k = 0, RR_SEG do -- bas droit : droite -> bas
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx + tRRCos[k] * r, cy + tRRSin[k] * r
    end
    cx = x + r
    for k = 0, RR_SEG do -- bas gauche : bas -> gauche
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx - tRRSin[k] * r, cy + tRRCos[k] * r
    end
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tRRPoly)
end

-- Degrade horizontal a 3 teintes (a dessiner sous stencil) : approche les
-- linear-gradient(135deg) du CSS
local function HGrad3(x, y, w, h, cMid, cLeft, cRight)
    surface.SetDrawColor(cMid)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradL)
    surface.SetDrawColor(cLeft)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mGradR)
    surface.SetDrawColor(cRight)
    surface.DrawTexturedRect(x, y, w, h)
end

local function GradBox(r, x, y, w, h, cMid, cLeft, cRight)
    StencilBegin()
    FillRoundRect(x, y, w, h, r, color_white)
    StencilApply()
    HGrad3(x, y, w, h, cMid, cLeft, cRight)
    StencilEnd()
end

local function GradBoxV(r, x, y, w, h, cTop, cBot)
    StencilBegin()
    FillRoundRect(x, y, w, h, r, color_white)
    StencilApply()
    surface.SetDrawColor(cBot)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradU)
    surface.SetDrawColor(cTop)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- Halo radial (radial-gradient) : disques concentriques tres transparents
local HALO_STEPS = 8
local function DrawHalo(cx, cy, r, c, fAlpha)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    local cStep = SunsetUI.Alpha(c, 255 * fAlpha / HALO_STEPS * 1.1)
    for i = 0, HALO_STEPS - 1 do
        FillCircle(cx, cy, r * (1 - i / HALO_STEPS), cStep)
    end
end

-- Lettres espacees (letter-spacing du CSS) : positions calculees une fois
local function BuildSpaced(sText, sFont, iSpacing)
    surface.SetFont(sFont)
    local t = { sFont = sFont }
    local x = 0
    for _, iCode in utf8.codes(sText) do
        local sChar = utf8.char(iCode)
        t[#t + 1] = { sChar, x }
        x = x + surface.GetTextSize(sChar) + iSpacing
    end
    t.iWide = math.max(0, x - iSpacing)
    return t
end

local function DrawSpaced(t, x, y, cColor)
    local sFont = t.sFont
    for i = 1, #t do
        local tL = t[i]
        draw.SimpleText(tL[1], sFont, x + tL[2], y, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end

-- Texte agrandi autour du point (x, y) du panel (pulse / bump du CSS) :
-- matrice et vecteurs reutilises, aucune allocation
local mScale, vScaleS, vScaleT = Matrix(), Vector(1, 1, 1), Vector(0, 0, 0)

local function PushScale(vPanel, x, y, fScale)
    local sx, sy = vPanel:LocalToScreen(x, y)
    vScaleS:SetUnpacked(fScale, fScale, 1)
    vScaleT:SetUnpacked(sx * (1 - fScale), sy * (1 - fScale), 0)
    mScale:Identity()
    mScale:SetTranslation(vScaleT)
    mScale:SetScale(vScaleS)
    render.PushFilterMag(TEXFILTER.LINEAR)
    render.PushFilterMin(TEXFILTER.LINEAR)
    cam.PushModelMatrix(mScale, true)
end

local function PopScale()
    cam.PopModelMatrix()
    render.PopFilterMin()
    render.PopFilterMag()
end

local function OpenBanScreenLua(ply)
    local SUI = SunsetUI
    local C = SUI.Col
    local tP = BuildPayload(ply)

    local bPerma = tP.perma == true
    local fMult = tonumber(tP.multiplier) or 2      -- DATA.multiplier||2
    local sMult = tostring(tP.multiplier or 2)
    local fTime = tonumber(tP.timeLeft) or 0        -- decompte local (t du JS)
    local iMoney = tonumber(tP.money) or 0
    local sReason = (isstring(tP.reason) and tP.reason ~= "") and Latin1(tP.reason) or "Aucune raison"
    local sStaff = (isstring(tP.staff) and tP.staff ~= "") and Latin1(tP.staff) or "Console"

    -- Ouvre un lien de la whitelist (pont JS gmod.OpenURL)
    local function OpenKey(sKey)
        local sURL = URLFromKey(sKey)
        if sURL then gui.OpenURL(sURL) end
    end

    -- ---- Fond plein ecran (opaque) ----
    local vFrame = vgui.Create("DPanel")
    screenPanel = vFrame
    -- Avertissement "menu 32 bits" (kit SunsetUI)
    if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(vFrame) end
    vFrame.bSUI = true
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()

    -- Le clavier reste a l'engine : Echap declenche OnPauseMenuShow, donc le
    -- menu echap s'ouvre au-dessus. La souris reste a nous (boutons).
    vFrame:SetKeyboardInputEnabled(false)

    local iBgHaloA, iBgHaloAY = E(26.3), E(8)
    local iBgHaloB, iBgHaloBY = E(22.8), E(10)
    function vFrame:Paint(w, h)
        surface.SetDrawColor(cBanBg)
        surface.DrawRect(0, 0, w, h)
        -- Halos decoratifs (#bgfx)
        DrawHalo(w / 2, -iBgHaloAY, iBgHaloA, C.Acc2, 0.10)
        DrawHalo(w / 2, h + iBgHaloBY, iBgHaloB, C.Acc3, 0.07)
    end

    -- ---- Fenetre centree ----
    local iW = math.min(E(46), ScrW() - SUI.R(2))
    local iR = E(1.3)
    local iPadX = E(1.3)
    local iInner = iW - iPadX * 2
    local iBoxR = E(0.85)
    local iCardR = E(0.9)

    local sFH1, sFHead, sFLbl, sFTime = BF("h1"), BF("head"), BF("lbl"), BF("time")
    local sFVal, sFDesc, sFMoney, sFUrl = BF("val"), BF("desc"), BF("money"), BF("url")
    local iLblH, iValH, iDescH = LH(sFLbl, 1), LH(sFVal, 1), LH(sFDesc, 1)
    local iLblSp = math.Round(E(0.65) * 0.16)

    local vWin = vFrame:Add("DPanel")
    vWin:SetWide(iW)
    vWin:DockPadding(1, 1, 1, 1)

    -- ---- En-tete degrade : logo, titre, sous-titre ----
    local tTitle = BuildSpaced("VOUS ÊTES BANNI", sFH1, math.Round(E(1.9) * 0.06))
    local sHeadSub = "SunsetEasyRP - Système de sanction"
    local iHeadPadT = E(1.5)
    local iH1H = LH(sFH1, 1)
    local iSubY = iHeadPadT + iH1H + E(0.15)
    local iHeadH = iSubY + LH(sFHead, 1) + E(1.35)
    local iShadowOff = math.max(1, E(0.12))

    local vHead = vWin:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(iHeadH)
    function vHead:Paint(w)
        local x = math.Round((w - tTitle.iWide) / 2)
        DrawSpaced(tTitle, x, iHeadPadT + iShadowOff, cTitleShad)
        DrawSpaced(tTitle, x, iHeadPadT, C.White)
        draw.SimpleText(sHeadSub, sFHead, w / 2, iSubY, cHeadSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- Logo serveur (F4 / menu echap), masque s'il ne charge pas
    if isstring(tP.logo) and tP.logo ~= "" then
        local iLogoW, iLogoH = E(7.5), E(2.6)
        local vLogo = vHead:Add("SUI.Image")
        vLogo:SetSize(iLogoW, iLogoH)
        vLogo:SetPos(E(1.1), math.Round((iHeadH - iLogoH) / 2))
        vLogo:SetURL(tP.logo, "cover")
    end

    -- ---- Decompte ----
    local tLbl = BuildSpaced(SUI.Upper(bPerma and "Durée du ban" or "Temps restant avant votre déban"), sFLbl, iLblSp)
    local iTimerPadT = E(1.35)
    local iTimeLH = LH(sFTime, 1)
    local iTimeCY = iTimerPadT + iLblH + E(0.3) + math.Round(iTimeLH / 2)
    local iTimerH = iTimerPadT + iLblH + E(0.3) + iTimeLH + E(1.1)
    local iTimeGlow = E(0.8)
    local tTimeGlow = { SUI.Alpha(C.Red, 16), SUI.Alpha(C.Red, 10), SUI.Alpha(C.Red, 6) }

    -- Texte du compteur reconstruit seulement quand la seconde affichee change
    local sTime, iTimeW, iShownSec = "", 0, nil
    local function RefreshTime()
        if bPerma then
            if sTime ~= "PERMANENT" then
                sTime = "PERMANENT"
                iTimeW = SUI.TextSize(sTime, sFTime)
            end
            return
        end
        local iSec = math.max(0, math.ceil(fTime))
        if iSec == iShownSec then return end
        iShownSec = iSec
        sTime = FormatBanTime(iSec)
        iTimeW = SUI.TextSize(sTime, sFTime)
    end
    RefreshTime()

    local vTimer = vWin:Add("DPanel")
    vTimer:Dock(TOP)
    vTimer:SetTall(iTimerH)
    function vTimer:Paint(w)
        DrawSpaced(tLbl, math.Round((w - tLbl.iWide) / 2), iTimerPadT, C.Muted2)

        -- Lueur rouge derriere le temps (text-shadow 0 0 1.6rem)
        local cx = w / 2
        for i = 3, 1, -1 do
            local e = iTimeGlow * i / 3
            local bh = iTimeLH * 0.6 + e * 2
            draw.RoundedBox(math.floor(bh / 2), cx - iTimeW / 2 - e, iTimeCY - bh / 2, iTimeW + e * 2, bh, tTimeGlow[i])
        end

        -- Moins d'une minute : pulsation (animation "pulse" : x1.05, 1 s)
        if not bPerma and fTime <= 60 then
            local f = (1 - math.cos((RealTime() % 1) * TAU)) / 2
            PushScale(self, cx, iTimeCY, 1 + 0.05 * f)
            draw.SimpleText(sTime, sFTime, cx, iTimeCY, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            PopScale()
        else
            draw.SimpleText(sTime, sFTime, cx, iTimeCY, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ---- Raison / Banni par ----
    local tKReason = BuildSpaced("RAISON", sFLbl, iLblSp)
    local tKStaff = BuildSpaced("BANNI PAR", sFLbl, iLblSp)
    local iBoxPadY, iBoxPadX, iBoxGap = E(0.85), E(0.9), E(0.7)
    local iBoxValY = iBoxPadY + iLblH + E(0.3)
    local iBoxH = iBoxValY + iValH + iBoxPadY

    local function DrawInfoBox(x, w, h, tKey, sVal)
        SUI.BoxStroke(iBoxR, x, 0, w, h, C.CardO, C.StrokeO)
        DrawSpaced(tKey, x + math.Round((w - tKey.iWide) / 2), iBoxPadY, C.Muted2)
        draw.SimpleText(sVal, sFVal, x + w / 2, iBoxValY, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local vGrid = vWin:Add("DPanel")
    vGrid:Dock(TOP)
    vGrid:DockMargin(iPadX - 1, 0, iPadX - 1, 0)
    vGrid:SetTall(iBoxH)
    function vGrid:PerformLayout(w)
        -- textes trop longs coupes avec "..." (text-overflow:ellipsis)
        self.iBw = math.floor((w - iBoxGap) / 2)
        self.sReasonD = SUI.Ellipsis(sReason, sFVal, self.iBw - iBoxPadX * 2)
        self.sStaffD = SUI.Ellipsis(sStaff, sFVal, w - self.iBw - iBoxGap - iBoxPadX * 2)
    end
    function vGrid:Paint(w, h)
        local bw = self.iBw or math.floor((w - iBoxGap) / 2)
        DrawInfoBox(0, bw, h, tKReason, self.sReasonD or sReason)
        DrawInfoBox(bw + iBoxGap, w - bw - iBoxGap, h, tKStaff, self.sStaffD or sStaff)
    end

    -- ---- Pastilles avantages (ou ban permanent) ----
    local iChipPadY, iChipPadX, iChipGap = E(0.85), E(0.9), E(0.7)
    local iDescLH = LH(sFDesc, 1.19) -- line-height 1.45
    local iChipTxtY = iChipPadY + iValH + E(0.25)
    local sGoldT = "TEMPS x" .. sMult
    local sGoldD1, sGoldD2 = "En restant connecté ici, votre temps", "s'écoule " .. sMult .. "x plus vite !"
    local sGreenT = "+" .. FormatBanMoney(tP.moneyPerMin or 0) .. " $ / MINUTE"
    local sGreenD1 = "Gagnés en attendant :"
    local tRedLines, iChipH
    if bPerma then
        tRedLines = SUI.Wrap("Seule une demande de déban acceptée sur notre Discord peut lever cette sanction.", sFDesc, iInner - iChipPadX * 2)
        iChipH = iChipTxtY + #tRedLines * iDescLH + iChipPadY
    else
        iChipH = iChipTxtY + iDescLH * 2 + iChipPadY
    end

    -- Argent gagne : texte refait seulement quand il change, "bump" a chaque gain
    local sMoney = FormatBanMoney(iMoney) .. " $"
    local fBump

    local vChips = vWin:Add("DPanel")
    vChips:Dock(TOP)
    vChips:DockMargin(iPadX - 1, E(0.7), iPadX - 1, 0)
    vChips:SetTall(iChipH)
    function vChips:Paint(w, h)
        if bPerma then
            SUI.BoxStroke(iBoxR, 0, 0, w, h, cRedBg, cRedLine)
            draw.SimpleText("BAN PERMANENT", sFVal, w / 2, iChipPadY, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            for i = 1, #tRedLines do
                draw.SimpleText(tRedLines[i], sFDesc, w / 2, iChipTxtY + (i - 0.5) * iDescLH, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end

        local bw = math.floor((w - iChipGap) / 2)
        local x2, bw2 = bw + iChipGap, w - bw - iChipGap
        local y1, y2 = iChipTxtY + iDescLH / 2, iChipTxtY + iDescLH * 1.5

        -- TEMPS xN
        SUI.BoxStroke(iBoxR, 0, 0, bw, h, cGoldBg, cGoldLine)
        draw.SimpleText(sGoldT, sFVal, bw / 2, iChipPadY, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sGoldD1, sFDesc, bw / 2, y1, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sGoldD2, sFDesc, bw / 2, y2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- +N $ / MINUTE
        local cx2 = x2 + bw2 / 2
        SUI.BoxStroke(iBoxR, x2, 0, bw2, h, cGreenBg, cGreenLine)
        draw.SimpleText(sGreenT, sFVal, cx2, iChipPadY, C.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sGreenD1, sFDesc, cx2, y1, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Animation "bump" (x1.25 puis retour, .4 s)
        local fScale = 1
        if fBump then
            local p = (RealTime() - fBump) / 0.4
            if p >= 1 then
                fBump = nil
            elseif p < 0.4 then
                fScale = 1 + 0.25 * p / 0.4
            else
                fScale = 1 + 0.25 * (1 - (p - 0.4) / 0.6)
            end
        end
        if fScale ~= 1 then
            PushScale(self, cx2, y2, fScale)
            draw.SimpleText(sMoney, sFMoney, cx2, y2, C.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            PopScale()
        else
            draw.SimpleText(sMoney, sFMoney, cx2, y2, C.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ---- Boutons (sons de la whitelist, comme le JS : clic + survol) ----
    local iBtnH, iBtnR = E(2.6), E(0.8)
    local function MakeBanButton(vParent, sStyle, sLabel, sIcon, fnClick)
        local v = vParent:Add("SUI.Button")
        v:SetStyle(sStyle)
        v:SetLabel(sLabel)
        v:SetIcon(sIcon)
        v:SetFontSize(0.85 * K)
        v:SetRadius(iBtnR)
        v:SetClickSound(false)
        function v:OnCursorEntered() PlayBanSound("hover") end
        function v:DoClick()
            PlayBanSound("click")
            fnClick()
        end
        return v
    end

    -- ---- Discord ----
    local iDiscPadT, iDiscPadB, iDiscPadX = E(1), E(0.95), E(1.1)
    local iDiscDescY = iDiscPadT + iValH + E(0.15)
    local iDiscUrlY = iDiscDescY + iDescH + E(0.3)
    local iDiscH = iDiscUrlY + LH(sFUrl, 1) + E(0.8) + iBtnH + iDiscPadB
    local sDiscordUrl = Latin1(tP.discordUrl)

    local vDisc = vWin:Add("DPanel")
    vDisc:Dock(TOP)
    vDisc:DockMargin(iPadX - 1, E(0.85), iPadX - 1, 0)
    vDisc:SetTall(iDiscH)
    function vDisc:Paint(w, h)
        SUI.BoxStroke(iCardR, 0, 0, w, h, C.CardO, C.StrokeO)
        draw.SimpleText("Vous pensez que ce ban est injustifié ?", sFVal, w / 2, iDiscPadT, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Faites une demande de déban sur notre Discord :", sFDesc, w / 2, iDiscDescY, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sDiscordUrl, sFUrl, w / 2, iDiscUrlY, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local vOpen = MakeBanButton(vDisc, "accent", "OUVRIR LE DISCORD", "msg", function()
        OpenKey("discord")
    end)
    local vCopy = MakeBanButton(vDisc, "ghost", "COPIER LE LIEN", "copy", function()
        SetClipboardText(SBan.Config.DiscordURL)
        SUI.Toast(vWin, "Lien Discord copié !", 1.8)
    end)
    function vDisc:PerformLayout(w, h)
        local iGap = E(0.7)
        local iRowW = w - iDiscPadX * 2
        local bw = math.floor((iRowW - iGap) / 2)
        local y = h - iDiscPadB - iBtnH
        vOpen:SetPos(iDiscPadX, y)
        vOpen:SetSize(bw, iBtnH)
        vCopy:SetPos(iDiscPadX + bw + iGap, y)
        vCopy:SetSize(iRowW - bw - iGap, iBtnH)
    end

    -- ---- Payer un deban ----
    local vPay = vWin:Add("DPanel")
    vPay:Dock(TOP)
    vPay:DockMargin(iPadX - 1, E(0.7), iPadX - 1, 0)

    local vPayBtn = MakeBanButton(vPay, "gold", "PAYER UN DÉBAN", "cart", function()
        OpenKey("shop")
    end)
    vPayBtn.cTextOverride = cPayTxt

    -- Style "gold" inconnu du kit : le kit ne peint que le contenu, on peint
    -- le fond en degrade or (--gradGold) avant
    local fnBtnPaint = vPayBtn.Paint
    function vPayBtn:Paint(w, h)
        GradBox(iBtnR, 0, 0, w, h, cPayMid, cPayA, cPayB)
        if self.fHover > 0 then draw.RoundedBox(iBtnR, 0, 0, w, h, SUI.Alpha(C.White, 22 * self.fHover)) end
        return fnBtnPaint(self, w, h)
    end

    local iPayPadX, iPayPadY = E(1), E(0.85)
    local iPayBtnW = vPayBtn:GetContentWide() - SUI.R(1.1) * 2 + E(1.3) * 2
    local iPayTxtW = iInner - iPayPadX * 2 - iPayBtnW - E(1)
    local tPayLines = SUI.Wrap("Vous pouvez payer un déban sur la boutique pour revenir jouer immédiatement.", sFDesc, iPayTxtW)
    local iPayTxtH = iValH + E(0.12) + #tPayLines * iDescH
    local iPayH = iPayPadY * 2 + math.max(iPayTxtH, iBtnH)
    vPay:SetTall(iPayH)

    function vPay:PerformLayout(w, h)
        vPayBtn:SetSize(iPayBtnW, iBtnH)
        vPayBtn:SetPos(w - iPayPadX - iPayBtnW, math.Round((h - iBtnH) / 2))
    end
    function vPay:Paint(w, h)
        SUI.BoxStroke(iCardR, 0, 0, w, h, cPayBg, cPayLine)
        local y = math.Round((h - iPayTxtH) / 2)
        draw.SimpleText("Vous voulez réparer vos erreurs ?", sFVal, iPayPadX, y, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + iValH + E(0.12)
        for i = 1, #tPayLines do
            draw.SimpleText(tPayLines[i], sFDesc, iPayPadX, y + (i - 1) * iDescH, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    -- ---- Pied de page ----
    local sFoot = bPerma and "Vous pouvez quitter le jeu à tout moment (touche Échap)."
        or "Vous serez automatiquement déban à la fin du temps.\nSi vous vous déconnectez, le temps continue à vitesse normale (x1)."
    local tFoot = SUI.Wrap(sFoot, sFDesc, iInner)
    local iFootPadT = E(1)
    local iFootLH = LH(sFDesc, 1.31) -- line-height 1.6
    local iFootH = iFootPadT + #tFoot * iFootLH + E(1.2)

    local vFoot = vWin:Add("DPanel")
    vFoot:Dock(TOP)
    vFoot:SetTall(iFootH)
    function vFoot:Paint(w)
        for i = 1, #tFoot do
            draw.SimpleText(tFoot[i], sFDesc, w / 2, iFootPadT + (i - 0.5) * iFootLH, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ---- Taille / position de la fenetre ----
    local iWinH = 2 + iHeadH + iTimerH + iBoxH + E(0.7) + iChipH + E(0.85) + iDiscH + E(0.7) + iPayH + iFootH
    local iWinX = math.Round((ScrW() - iW) / 2)
    local iWinY = math.max(0, math.Round((ScrH() - iWinH) / 2))
    vWin:SetTall(iWinH)
    vWin:SetPos(iWinX, iWinY)

    -- Fond : degrade + lisere, halos de coin, bandeau d'en-tete en degrade
    local iWHaloA, iWHaloAX, iWHaloAY = E(11.95), E(3), E(1)
    local iWHaloB, iWHaloBX = E(12.87), E(2)
    function vWin:Paint(w, h)
        draw.RoundedBox(iR, 0, 0, w, h, C.StrokeO)
        GradBoxV(iR - 1, 1, 1, w - 2, h - 2, C.WinTop, C.WinBot)
        StencilBegin()
        FillRoundRect(1, 1, w - 2, h - 2, iR - 1, color_white)
        StencilApply()
        DrawHalo(iWHaloAX, iWHaloAY, iWHaloA, C.Acc2, 0.14)
        DrawHalo(w - iWHaloBX, h, iWHaloB, cHaloPurple, 0.11)
        HGrad3(1, 1, w - 2, iHeadH, C.Acc2, C.Acc1, C.Acc3)
        StencilEnd()
    end

    -- Entree (popIn) : fondu + legere montee
    local fPopStart = RealTime()
    local iPopOff = math.Round(iWinH * 0.02)
    vWin:SetAlpha(0)
    vWin:AlphaTo(255, 0.3)
    vWin:SetPos(iWinX, iWinY + iPopOff)

    -- ---- Sync + fermeture ----
    local iLastTime = ply:SBan_TimeLeft()
    local iLastMoney = ply:SBan_Money()

    -- Equivalent de window.SBanSync (resync depuis les NWVars)
    local function SBanSync(iNewTime, iNewMoney)
        fTime = iNewTime
        if iNewMoney ~= iMoney then
            iMoney = iNewMoney
            sMoney = FormatBanMoney(iMoney) .. " $"
            fBump = RealTime()
        end
        RefreshTime()
    end

    function vFrame:Think()
        local p = LocalPlayer()

        -- Deban (fin du temps, unban staff, paiement) : retour en jeu immediat
        if not IsValid(p) or not p:SBan_IsBanned() then
            screenPanel = nil
            self:Remove()
            return
        end

        local iTime, iM = p:SBan_TimeLeft(), p:SBan_Money()
        if iTime ~= iLastTime or iM ~= iLastMoney then
            iLastTime, iLastMoney = iTime, iM
            SBanSync(iTime, iM)
        end

        -- Decompte local a vitesse x multiplicateur entre deux resyncs
        if not bPerma then
            fTime = fTime - RealFrameTime() * fMult
            RefreshTime()
        end

        if fPopStart then
            local q = math.min((RealTime() - fPopStart) / 0.35, 1)
            vWin:SetPos(iWinX, iWinY + math.Round((1 - EaseOut(q)) * iPopOff))
            if q >= 1 then fPopStart = nil end
        end
    end
end

-- ============================================================================
-- ECRAN (Lua)
-- ============================================================================

local function OpenBanScreen()
    if IsValid(screenPanel) then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Client 32 bits : version Lua (le DHTML plein ecran epuise la memoire)
    if SunsetUI and SunsetUI.UseLua() then return OpenBanScreenLua(ply) end

    local vFrame = vgui.Create("DPanel")
    screenPanel = vFrame
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()

    -- Le clavier reste a l'engine : Echap declenche OnPauseMenuShow, donc le
    -- menu echap s'ouvre au-dessus (il est cree apres nous = popup superieur)
    -- et le joueur peut se deconnecter. La souris reste a nous (boutons HTML).
    vFrame:SetKeyboardInputEnabled(false)

    -- Fond noir opaque sous le HTML (couvre le chargement de la page)
    vFrame.Paint = function(s, w, h)
        surface.SetDrawColor(4, 5, 12, 255)
        surface.DrawRect(0, 0, w, h)
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetKeyboardInputEnabled(false)
    vFrame.vHTML = vHTML

    -- ---- Bridge JS -> Lua ----
    vHTML:AddFunction("gmod", "OpenURL", function(sKey)
        local sURL = URLFromKey(tostring(sKey))
        if sURL then gui.OpenURL(sURL) end
    end)

    vHTML:AddFunction("gmod", "CopyDiscord", function()
        SetClipboardText(SBan.Config.DiscordURL)
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- ---- Injection du payload ("</" echappe pour proteger la balise script) ----
    local sJson = util.TableToJSON(BuildPayload(ply)) or "{}"
    sJson = sJson:gsub("</", "<\\/")
    vHTML:SetHTML(sBanHTML:gsub("__PAYLOAD__", function() return sJson end, 1))

    -- ---- Sync + fermeture ----
    local iLastTime = ply:SBan_TimeLeft()
    local iLastMoney = ply:SBan_Money()

    vFrame.Think = function()
        local p = LocalPlayer()

        -- Deban (fin du temps, unban staff, paiement) : retour en jeu immediat
        if not IsValid(p) or not p:SBan_IsBanned() then
            screenPanel = nil
            vFrame:Remove()
            return
        end

        local iTime, iMoney = p:SBan_TimeLeft(), p:SBan_Money()
        if iTime ~= iLastTime or iMoney ~= iLastMoney then
            iLastTime, iLastMoney = iTime, iMoney
            if IsValid(vHTML) then
                vHTML:QueueJavascript(("window.SBanSync&&SBanSync(%d,%d)"):format(iTime, iMoney))
            end
        end
    end
end

-- ============================================================================
-- OUVERTURE / FERMETURE AUTOMATIQUE
-- ============================================================================

net.Receive("SBan:OpenScreen", function()
    OpenBanScreen()
end)

net.Receive("SBan:MoneyGenerated", function()
    net.ReadUInt(32)
    surface.PlaySound("garrysmod/save_load1.wav")
end)

-- Le clavier reste a l'engine (pour Echap) : on bloque donc les binds (F4, F1,
-- spawnmenu...) pendant le ban pour qu'aucun menu ne s'ouvre par-dessus.
-- Le chat reste autorise (prefixes @ et /report acceptes cote serveur).
hook.Add("PlayerBindPress", "SBan:BlockBinds", function(ply, sBind, bPressed)
    if not IsValid(screenPanel) then return end
    if sBind:lower():find("messagemode", 1, true) then return end
    return true
end)

-- Raison / staff / perma lus a l'ouverture de l'ecran. Les NWString peuvent
-- arriver APRES la NWBool SBan:Banned (l'ecran affichait alors "Aucune
-- raison"), et un re-ban change la raison : on reconstruit l'ecran.
local sShownSig

local function BanSignature(ply)
    return ply:SBan_Reason() .. "\1" .. ply:SBan_Staff() .. "\1" .. tostring(ply:SBan_IsPerma())
end

-- Filet de securite : ouvre/ferme l'ecran selon la NWVar (reconnexion, resync)
hook.Add("Think", "SBan:AutoOpenScreen", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if ply:SBan_IsBanned() then
        local sSig = BanSignature(ply)
        if IsValid(screenPanel) and sSig ~= sShownSig then
            screenPanel:Remove()
            screenPanel = nil
        end
        if not IsValid(screenPanel) then
            sShownSig = sSig
            OpenBanScreen()
        end
    elseif IsValid(screenPanel) then
        screenPanel:Remove()
        screenPanel = nil
    end
end)

