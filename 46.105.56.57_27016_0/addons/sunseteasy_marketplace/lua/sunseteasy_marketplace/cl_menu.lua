-- oink.industries
-- lua source: addons/sunseteasy_marketplace/lua/sunseteasy_marketplace/cl_menu.lua
--[[
    SunsetEasyRP - Marketplace
    Menu DHTML (theme Sunset F4)

    Onglets : BOUTIQUE (catalogue + demandes par produit) / MES DEMANDES.
    Le demandeur propose un montant en $ contre un produit. Un preneur clique
    "Acheter" : transaction instantanee (ses sunCoins -> le produit au demandeur,
    le $ au preneur).

    Pattern F4 / Zone GF : HTML/CSS/JS en long-string, payload pousse en chunks
    via QueueJavascript, bridge JS->Lua "gmod.*".

    Clients 32 bits (ou "sunset_ui_lua 1") : meme menu en Lua pur avec le kit
    SunsetUI, dans cl_menu_lua.lua (choisi par Marketplace:OpenMenu).
]]--

Marketplace = Marketplace or {}

local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --bg0:#0a0d1c;--bg1:#0f1326;--bg2:#151a33;
  --card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
  --stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
  --txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
  --acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;--blue:#5b8cff;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}
input{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#win{position:relative;z-index:1;width:74rem;height:47rem;display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:scale(.94)}100%{opacity:1;transform:scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:scale(.95)}}

/* ---------- Sidebar ---------- */
#side{width:16.5rem;flex-shrink:0;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.2rem;position:relative;z-index:2}
#brand{display:flex;flex-direction:column;align-items:center;gap:.45rem;padding:.2rem .2rem .9rem;border-bottom:1px solid var(--stroke)}
#brand .logo{width:12rem;height:3.8rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#brand .logo img{width:100%;height:100%;object-fit:cover}
#brand .logo #brandIco{display:none}
#brand .logo.noimg{width:3.2rem;height:3.2rem;border-radius:.9rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#brand .logo.noimg #brandIco{display:flex}
#brand .logo svg{width:1.7rem;height:1.7rem;color:#fff}
#brand b{display:block;font-size:1.05rem;font-weight:800;letter-spacing:.18em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#tabs{margin-top:1.1rem;display:flex;flex-direction:column;gap:.35rem}
.tab{display:flex;align-items:center;gap:.8rem;padding:.8rem .9rem;border-radius:.7rem;color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;cursor:pointer;transition:all .15s ease}
.tab svg{width:1.05rem;height:1.05rem}
.tab span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;line-height:1.25}
.tab:hover{color:var(--txt);background:var(--card2)}
.tab.on{color:#fff;background:var(--grad);box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
.tab .pill{margin-left:auto;background:rgba(255,255,255,.14);color:#fff;border-radius:1rem;font-size:.62rem;padding:.12rem .5rem;font-weight:800}
.tab.on .pill{background:rgba(0,0,0,.22)}
#bottom{margin-top:auto;display:flex;flex-direction:column;gap:.6rem;padding-top:1rem;border-top:1px solid var(--stroke)}
#wallet,#walletCoins{background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:.85rem .9rem}
#wallet .lab,#walletCoins .lab{font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
#wallet .val,#walletCoins .val{font-size:1.25rem;font-weight:800;margin-top:.2rem}
#wallet .val{color:var(--green)}
#walletCoins .val{color:var(--gold)}
#closeBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.12em;text-transform:uppercase;transition:all .15s ease}
#closeBtn:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#closeBtn svg{width:.95rem;height:.95rem}

/* ---------- Main ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:1rem;padding:0 1.5rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#backBtn{display:none;align-items:center;justify-content:center;width:2.3rem;height:2.3rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted)}
#backBtn.show{display:flex}
#backBtn:hover{color:var(--txt);border-color:var(--stroke2)}
#tabTitle{font-size:1.3rem;font-weight:800;letter-spacing:.04em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tabSub{margin-left:auto;font-size:.74rem;color:var(--muted2);font-weight:800;letter-spacing:.12em;text-transform:uppercase;white-space:nowrap}
#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.2rem 1.5rem;position:relative}
::-webkit-scrollbar{width:.45rem;height:.45rem}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
.fadeIn{animation:fade .25s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:translateY(0)}}

/* ---------- Catalogue ---------- */
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:1rem;margin-bottom:1.1rem}
.prod{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:1.1rem;display:flex;flex-direction:column;cursor:pointer;transition:all .15s ease}
.prod:hover{border-color:transparent;box-shadow:0 0 0 2px var(--acc2),0 .6rem 1.6rem rgba(255,99,79,.25);transform:translateY(-.25rem)}
.prod .ico{width:3rem;height:3rem;border-radius:.8rem;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--acc2);margin-bottom:.8rem}
.prod .ico svg{width:1.5rem;height:1.5rem}
.prod b{font-size:1.02rem;font-weight:800}
.prod .pdesc{font-size:.76rem;color:var(--muted);font-weight:600;margin-top:.2rem;flex:1}
.prod .cost{margin-top:.7rem;font-size:.78rem;font-weight:800;color:var(--gold)}
.prod .cnt{margin-top:.5rem;display:flex;align-items:center;gap:.45rem;font-size:.72rem;font-weight:800;letter-spacing:.04em;color:var(--muted2)}
.prod .cnt em{font-style:normal;color:var(--acc2)}

/* ---------- Filtres categories ---------- */
#catbar{position:sticky;top:-1.2rem;z-index:5;display:flex;flex-wrap:wrap;gap:.5rem;padding:1.2rem 0 .9rem;margin:-1.2rem 0 .5rem;background:rgba(13,16,36,.97)}
.chip{display:inline-flex;align-items:center;gap:.45rem;padding:.5rem .9rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.74rem;letter-spacing:.04em;text-transform:uppercase;cursor:pointer;transition:all .15s ease}
.chip svg{width:.95rem;height:.95rem}
.chip:hover{color:var(--txt);border-color:var(--stroke2)}
.chip.on{color:#fff;background:var(--grad);border-color:transparent;box-shadow:0 .3rem 1rem rgba(255,99,79,.3)}
.chip .cb{background:rgba(255,255,255,.16);color:#fff;border-radius:1rem;font-size:.62rem;padding:.08rem .42rem;font-weight:800;line-height:1.4}
.chip.on .cb{background:rgba(0,0,0,.22)}

/* ---------- Offres ---------- */
.bar{display:flex;align-items:center;gap:1rem;margin-bottom:1rem}
.bar .ttl{display:flex;align-items:center;gap:.7rem}
.bar .ttl .ico{width:2.4rem;height:2.4rem;border-radius:.7rem;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--acc2)}
.bar .ttl b{font-size:1.05rem;font-weight:800}
.bar .ttl span{display:block;font-size:.72rem;color:var(--muted);font-weight:600}
.btnNew{margin-left:auto;display:flex;align-items:center;gap:.5rem;padding:.7rem 1.3rem;border-radius:.7rem;font-weight:800;font-size:.78rem;letter-spacing:.06em;text-transform:uppercase;background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.3);transition:all .15s ease}
.btnNew:hover{filter:brightness(1.08);transform:translateY(-.1rem)}
.btnNew svg{width:1rem;height:1rem}

.offer{display:flex;align-items:center;gap:1rem;padding:.85rem 1.1rem;background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;margin-bottom:.55rem}
.offer.mineRow{border-color:rgba(255,122,72,.35);background:rgba(255,122,72,.07)}
.offer.goneRow{opacity:.6}
.offer .av{width:2.3rem;height:2.3rem;border-radius:50%;background:var(--grad);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.82rem;color:#fff;flex-shrink:0}
.offer .who{flex:1;min-width:0}
.offer .who b{display:block;font-size:.92rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.offer .who span{display:block;font-size:.74rem;color:var(--muted);font-weight:600;margin-top:.05rem}
.offer .price{text-align:right;flex-shrink:0}
.offer .price b{display:block;font-size:1.05rem;font-weight:800;color:var(--green)}
.offer .price span{display:block;font-size:.66rem;color:var(--muted2);font-weight:800;letter-spacing:.1em;text-transform:uppercase}
.badge{display:inline-flex;align-items:center;gap:.4rem;padding:.4rem .75rem;border-radius:.5rem;font-size:.7rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;flex-shrink:0;white-space:nowrap}
.badge.mine{background:rgba(255,122,72,.16);color:var(--acc2)}
.badge.staff{background:rgba(110,116,148,.18);color:var(--muted)}
.btnAct{padding:.6rem 1.2rem;border-radius:.6rem;font-weight:800;font-size:.76rem;letter-spacing:.04em;text-transform:uppercase;transition:all .15s ease;flex-shrink:0;border:1px solid transparent}
.btnBuy{background:transparent;border-color:rgba(46,230,168,.5);color:var(--green)}
.btnBuy:hover{background:rgba(46,230,168,.14)}
.btnCancel{background:transparent;border-color:rgba(255,93,108,.45);color:var(--red)}
.btnCancel:hover{background:rgba(255,93,108,.14)}

.emptyBox{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.7rem;color:var(--muted2);font-size:.88rem;font-weight:600;padding:3rem 0;text-align:center}
.emptyBox svg{width:2.4rem;height:2.4rem;opacity:.4}
.secTitle{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);margin:.2rem .2rem .7rem}

/* ---------- Modale nouvelle demande ---------- */
#ov{position:absolute;left:0;top:0;right:0;bottom:0;z-index:10;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.82)}
#ov.show{display:flex;animation:fade .2s ease}
#box{width:34rem;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.7rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#box h3{text-align:center;font-size:1.3rem;font-weight:800;margin-bottom:.25rem}
#box .psub{text-align:center;font-size:.82rem;color:var(--muted);font-weight:600;margin-bottom:1.3rem}
.field{margin-bottom:1rem}
.field label{display:block;font-size:.68rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--muted2);margin-bottom:.45rem}
.field input{width:100%;background:rgba(0,0,0,.28);border:1px solid var(--stroke);border-radius:.6rem;padding:.75rem .9rem;color:var(--txt);font-size:1rem;font-weight:700;outline:none;transition:border .15s ease}
.field input:focus{border-color:var(--acc2)}
.field .hint{font-size:.68rem;color:var(--muted2);font-weight:600;margin-top:.35rem}
#recap{background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:.8rem 1rem;margin-bottom:1.1rem;display:flex;justify-content:space-between;align-items:center;font-size:.85rem;font-weight:700}
#recap .r{color:var(--green);font-weight:800}
#err{color:var(--red);font-size:.78rem;font-weight:700;text-align:center;min-height:1rem;margin-bottom:.6rem}
.row2{display:flex;gap:.8rem}
.row2 button{flex:1;padding:.8rem;border-radius:.65rem;font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;transition:all .15s ease}
#btnSubmit,#cfSubmit{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
#btnSubmit:hover,#cfSubmit:hover{filter:brightness(1.08)}
#btnClose,#cfClose{background:var(--card);border:1px solid var(--stroke);color:var(--muted)}
#btnClose:hover,#cfClose:hover{color:var(--red);border-color:rgba(255,93,108,.4)}

/* ---------- Pop-up de confirmation d'achat ---------- */
#cf{position:absolute;left:0;top:0;right:0;bottom:0;z-index:20;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.86)}
#cf.show{display:flex;animation:fade .2s ease}
#cfBox{width:32rem;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.7rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#cfBox h3{display:flex;align-items:center;justify-content:center;gap:.55rem;text-align:center;font-size:1.25rem;font-weight:800;margin-bottom:.25rem}
#cfBox h3 svg{width:1.3rem;height:1.3rem;color:var(--acc2)}
.cfRows{margin:1.2rem 0 .9rem}
.cfRow{display:flex;justify-content:space-between;align-items:center;padding:.85rem 1rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;margin-bottom:.6rem}
.cfRow .lab{display:flex;align-items:center;gap:.55rem;font-size:.84rem;font-weight:700;color:var(--muted)}
.cfRow .lab svg{width:1rem;height:1rem}
.cfRow b{font-size:1.1rem;font-weight:800}
.cfRow.spend b{color:var(--gold)}
.cfRow.gain b{color:var(--green)}
.cfWarn{text-align:center;font-size:.74rem;font-weight:700;color:var(--muted2);margin-bottom:1.1rem}

/* ---------- Pop-up d'aide (onboarding) ---------- */
#help{position:absolute;left:0;top:0;right:0;bottom:0;z-index:30;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.88)}
#help.show{display:flex;animation:fade .2s ease}
#helpBox{width:39rem;max-height:92vh;overflow:auto;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.8rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#helpBox h3{display:flex;align-items:center;justify-content:center;gap:.55rem;text-align:center;font-size:1.35rem;font-weight:800;margin-bottom:.3rem}
#helpBox h3 svg{width:1.4rem;height:1.4rem;color:var(--acc1)}
#helpBox .hsub{text-align:center;font-size:.82rem;color:var(--muted);font-weight:600;margin-bottom:1.4rem}
.hstep{display:flex;gap:.9rem;align-items:flex-start;background:var(--card);border:1px solid var(--stroke);border-radius:.8rem;padding:.9rem 1rem;margin-bottom:.7rem}
.hstep .hi{flex-shrink:0;width:2.3rem;height:2.3rem;border-radius:.6rem;display:flex;align-items:center;justify-content:center;background:rgba(255,122,72,.14);color:var(--acc1);font-weight:900;font-size:1rem}
.hstep .hi svg{width:1.25rem;height:1.25rem}
.hstep .ht{font-size:.85rem;line-height:1.5;color:var(--muted);font-weight:600}
.hstep .ht b{color:var(--txt);font-weight:800;display:block;margin-bottom:.2rem;font-size:.93rem}
.hstep .ht .c1{color:var(--green);font-weight:800}
.hstep .ht .c2{color:var(--gold);font-weight:800}
.hrow{display:flex;align-items:center;justify-content:space-between;margin-top:1.3rem;gap:1rem}
#helpAgain{display:flex;align-items:center;gap:.55rem;font-size:.78rem;font-weight:700;color:var(--muted2);cursor:pointer;transition:color .15s ease}
#helpAgain:hover{color:var(--txt)}
#helpAgain .ck{flex-shrink:0;width:1.15rem;height:1.15rem;border:1.5px solid var(--stroke2);border-radius:.32rem;display:flex;align-items:center;justify-content:center;transition:all .15s ease}
#helpAgain .ck svg{width:.82rem;height:.82rem;opacity:0;color:#fff;transition:opacity .15s ease}
#helpAgain.on .ck{border-color:var(--acc2);background:var(--acc2)}
#helpAgain.on .ck svg{opacity:1}
#helpClose{flex-shrink:0;background:var(--grad);color:#fff;padding:.8rem 1.7rem;border-radius:.65rem;font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35);transition:filter .15s ease}
#helpClose:hover{filter:brightness(1.08)}
/* bouton "?" dans la barre du haut */
#helpBtn{flex-shrink:0;width:2.2rem;height:2.2rem;border-radius:.55rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;transition:all .15s ease}
#helpBtn:hover{color:var(--acc1);border-color:rgba(255,122,72,.4)}
#helpBtn svg{width:1.2rem;height:1.2rem}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="side">
    <div id="brand">
      <div class="logo" id="logoBox">
        <img src="__LOGO__" onerror="document.getElementById('logoBox').className='logo noimg';this.style.display='none';">
        <div id="brandIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l1-5h16l1 5M4 9h16v10a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V9zM9 13h6"/></svg></div>
      </div>
      <b>MARKETPLACE</b>
    </div>
    <div id="tabs">
      <div class="tab on" data-tab="catalog" onclick="setTab('catalog')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l1-5h16l1 5M4 9h16v10a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V9z"/></svg><span>Boutique</span></div>
      <div class="tab" data-tab="market" onclick="setTab('market')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 6h18M3 12h12M3 18h6"/></svg><span>Marketplace</span><span class="pill" id="pillMarket">0</span></div>
    </div>
    <div id="bottom">
      <div id="wallet">
        <div class="lab">Mon argent</div>
        <div class="val" id="walletVal">0 $</div>
      </div>
      <div id="walletCoins">
        <div class="lab">Mes SunCoins</div>
        <div class="val" id="coinsVal">0</div>
      </div>
      <div class="tab" data-tab="mine" onclick="setTab('mine')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 11l3 3L22 4M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg><span>Mes demandes</span><span class="pill" id="pillMine">0</span></div>
      <button id="closeBtn" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M6 6l12 12M18 6L6 18"/></svg>Fermer</button>
    </div>
  </div>

  <div id="main">
    <div id="top">
      <button id="backBtn" onclick="goBack()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M15 18l-6-6 6-6"/></svg></button>
      <div id="tabTitle">Boutique</div>
      <div id="tabSub"></div>
      <button id="helpBtn" onclick="openHelp()" title="Comment ca marche ?"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M9.1 9a3 3 0 0 1 5.8 1c0 2-3 2.5-3 4M12 17h.01"/></svg></button>
    </div>
    <div id="content"></div>
  </div>

  <div id="ov">
    <div id="box">
      <h3 id="ovTitle">Nouvelle demande</h3>
      <div class="psub" id="ovSub"></div>
      <div class="field">
        <label>Montant propose (argent DarkRP)</label>
        <input id="inPrice" type="text" inputmode="numeric" oninput="recalc()" placeholder="0">
        <div class="hint" id="priceHint"></div>
      </div>
      <div id="recap"><span>Sera debite immediatement</span><span class="r" id="recapVal">0 $</span></div>
      <div id="err"></div>
      <div class="row2">
        <button id="btnClose" onclick="closeOv()">Annuler</button>
        <button id="btnSubmit" onclick="submitOffer()">Deposer la demande</button>
      </div>
    </div>
  </div>

  <div id="cf">
    <div id="cfBox">
      <h3><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 9v4M12 17h.01M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z"/></svg>Confirmer l'achat</h3>
      <div class="psub" id="cfSub"></div>
      <div class="cfRows">
        <div class="cfRow spend"><span class="lab"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M9 9.5A2.5 2.5 0 0 1 14.5 9M9 14.5a2.5 2.5 0 0 0 5 .5M12 6v12"/></svg>Vous depensez</span><b id="cfSpend"></b></div>
        <div class="cfRow gain"><span class="lab"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/></svg>Vous recevez</span><b id="cfGain"></b></div>
      </div>
      <div class="cfWarn">Transaction immediate et definitive.</div>
      <div class="row2">
        <button id="cfClose" onclick="closeCf()">Annuler</button>
        <button id="cfSubmit" onclick="confirmBuy()">Confirmer l'achat</button>
      </div>
    </div>
  </div>

  <div id="help">
    <div id="helpBox">
      <h3><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M9.1 9a3 3 0 0 1 5.8 1c0 2-3 2.5-3 4M12 17h.01"/></svg>Comment ca marche ?</h3>
      <div class="hsub">Echange ton argent DarkRP contre des produits de la boutique.</div>

      <div class="hstep">
        <div class="hi">1</div>
        <div class="ht"><b>Tu veux un produit boutique ?</b>Choisis le produit de ton choix et <b style="display:inline">pose une offre</b> en indiquant le montant en <span class="c1">argent DarkRP</span> que tu es pret a payer. Ton argent est mis de cote immediatement.</div>
      </div>

      <div class="hstep">
        <div class="hi">2</div>
        <div class="ht"><b>Un acheteur boutique l'honore</b>Un joueur qui possede des <span class="c2">Suncoins</span> voit ton offre, te livre le produit boutique, et recupere en echange l'<span class="c1">argent</span> que tu avais propose.</div>
      </div>

      <div class="hstep">
        <div class="hi">3</div>
        <div class="ht"><b>Toi, tu as des Suncoins ?</b>Va dans l'onglet <b style="display:inline">Marketplace</b>, clique sur <span class="c1">Acheter</span> : tes <span class="c2">Suncoins</span> livrent le produit au demandeur et tu encaisses son <span class="c1">argent</span> instantanement.</div>
      </div>

      <div class="hrow">
        <div id="helpAgain" onclick="toggleAgain()"><span class="ck"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="M5 12l5 5L20 6"/></svg></span>Ne plus afficher ce message</div>
        <button id="helpClose" onclick="closeHelp()">J'ai compris</button>
      </div>
    </div>
  </div>
</div>

<script>
var DATA={products:[],categories:[],offers:[],you:{}};
var state={tab:'catalog',product:null,cat:'all'};
var ovProduct=null;
var SHOWHELP=__SHOWHELP__;
var helpAgain=false;

function snd(){try{gmod.PlaySound('click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
function initial(n){n=String(n||'?').trim();return esc((n.charAt(0)||'?').toUpperCase());}
function fmt(n){n=Math.round(n||0);return String(n).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function money(n){return fmt(n)+' $';}
function digits(s){return String(s||'').replace(/[^0-9]/g,'');}

var ICONS={
 gem:'<path d="M6 3h12l4 6-10 12L2 9l4-6zM2 9h20M12 21L7 9l3-6M12 21l5-12-3-6"/>',
 coin:'<circle cx="12" cy="12" r="9"/><path d="M9 9.5A2.5 2.5 0 0 1 14.5 9M9 14.5a2.5 2.5 0 0 0 5 .5M12 6v12"/>',
 box:'<path d="M21 8l-9-5-9 5 9 5 9-5zM3 8v8l9 5 9-5V8M12 13v8"/>',
 gun:'<path d="M3 7h14l4 4h-3l-2 4h-4l-1-3H6a3 3 0 0 1-3-3V7zM7 16v3"/>',
 car:'<path d="M5 13l1.5-4.5A2 2 0 0 1 8.4 7h7.2a2 2 0 0 1 1.9 1.5L19 13M5 13h14v4H5v-4z"/><circle cx="8" cy="17" r="1.4"/><circle cx="16" cy="17" r="1.4"/>',
 crown:'<path d="M3 7l4 4 5-7 5 7 4-4v11H3V7zM3 18h18"/>',
 ticket:'<path d="M3 8a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2 2 2 0 0 0 0 4 2 2 0 0 1-2 2H5a2 2 0 0 1-2-2 2 2 0 0 0 0-4z"/>',
 star:'<path d="M12 3l2.9 6 6.6.9-4.8 4.6 1.2 6.5L12 18.8 6.1 21l1.2-6.5L2.5 9.9 9.1 9 12 3z"/>',
 all:'<rect x="3" y="3" width="7" height="7" rx="1.2"/><rect x="14" y="3" width="7" height="7" rx="1.2"/><rect x="3" y="14" width="7" height="7" rx="1.2"/><rect x="14" y="14" width="7" height="7" rx="1.2"/>'
};
function svg(k){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">'+(ICONS[k]||ICONS.box)+'</svg>';}

function prodById(id){for(var i=0;i<DATA.products.length;i++){if(DATA.products[i].id===id)return DATA.products[i];}return null;}
function offersFor(id){var t=[];for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].product===id)t.push(DATA.offers[i]);}return t;}
function openCount(id){var n=0;for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].product===id)n++;}return n;}
function countMine(){var n=0;for(var i=0;i<DATA.offers.length;i++)if(DATA.offers[i].mine)n++;return n;}

var TITLES={catalog:['Boutique','Choisis un produit'],market:['Marketplace','Toutes les offres'],mine:['Mes demandes','']};

function setTab(t){
  if(state.tab===t&&!state.product)return;
  snd();state.tab=t;state.product=null;
  var tabs=document.querySelectorAll('.tab');
  for(var i=0;i<tabs.length;i++)tabs[i].className='tab'+(tabs[i].getAttribute('data-tab')===t?' on':'');
  render(true);
}
function openProduct(id){snd();state.product=id;render(true);}
function goBack(){snd();state.product=null;render(true);}
function setCat(c){if(state.cat===c)return;snd();state.cat=c;render(true);}

/* Filtres categories : "Tous" + categories (celles avec demandes en premier) */
function catCounts(){var m={};for(var i=0;i<(DATA.offers||[]).length;i++){var c=DATA.offers[i].category||'';m[c]=(m[c]||0)+1;}return m;}
function chip(id,name,icon,count,on){var cb=count>0?('<span class="cb">'+count+'</span>'):'';return '<button class="chip'+(on?' on':'')+'" onclick="setCat(\''+id+'\')">'+svg(icon)+esc(name)+cb+'</button>';}
function catBar(){
  var cats=(DATA.categories||[]).slice();var cnt=catCounts();var total=(DATA.offers||[]).length;
  cats.sort(function(a,b){return (cnt[b.id]||0)-(cnt[a.id]||0);});
  var h='<div id="catbar">'+chip('all','Tous','all',total,state.cat==='all');
  for(var i=0;i<cats.length;i++){var c=cats[i];h+=chip(c.id,c.name,c.icon,cnt[c.id]||0,state.cat===c.id);}
  return h+'</div>';
}

/* ---------- Catalogue ---------- */
function byPrice(a,b){return (a.coinCost||0)-(b.coinCost||0);} // moins cher -> plus cher
function gridHTML(list){
  var h='<div class="grid">';
  for(var i=0;i<list.length;i++){var p=list[i];var c=openCount(p.id);
    h+='<div class="prod" onclick="openProduct(\''+p.id+'\')">'
      +'<div class="ico">'+svg(p.icon)+'</div>'
      +'<b>'+esc(p.name)+'</b><div class="pdesc">'+esc(p.desc)+'</div>'
      +'<div class="cost">'+fmt(p.coinCost)+' sunCoins</div>'
      +'<div class="cnt">'+svg('ticket')+'<em>'+c+'</em> demande'+(c>1?'s':'')+' en cours</div>'
      +'</div>';
  }
  return h+'</div>';
}
function renderCatalog(){
  var bar=catBar();
  if(!DATA.products.length)return bar+'<div class="emptyBox">'+svg('box')+'Aucun produit configure</div>';

  // Categorie precise : liste triee du moins cher au plus cher.
  if(state.cat!=='all'){
    var list=DATA.products.filter(function(p){return p.category===state.cat;});
    list.sort(byPrice);
    if(!list.length)return bar+'<div class="emptyBox">'+svg('box')+'Aucun produit dans cette categorie</div>';
    return bar+gridHTML(list);
  }

  // Tous : groupe par categorie (lots), chaque lot trie du moins cher au plus cher.
  var cats=DATA.categories||[];
  var h=bar, used={};
  for(var i=0;i<cats.length;i++){
    var cat=cats[i];
    var list=DATA.products.filter(function(p){return p.category===cat.id;});
    if(!list.length)continue;
    list.sort(byPrice);
    used[cat.id]=true;
    h+='<div class="secTitle">'+esc(cat.name)+'</div>'+gridHTML(list);
  }
  var orphans=DATA.products.filter(function(p){return !used[p.category];});
  if(orphans.length){orphans.sort(byPrice);h+='<div class="secTitle">Autres</div>'+gridHTML(orphans);}
  return h;
}

/* Marketplace : toutes les offres, de la plus chere a la moins chere */
function renderMarket(){
  var bar=catBar();
  var list=(DATA.offers||[]).slice();
  if(state.cat!=='all')list=list.filter(function(o){return o.category===state.cat;});
  list.sort(function(a,b){return b.price-a.price;});
  if(!list.length)return bar+'<div class="emptyBox">'+svg('ticket')+'Aucune offre'+(state.cat!=='all'?' dans cette categorie':'')+' pour le moment.</div>';
  var h=bar+'<div class="secTitle">'+list.length+' offre'+(list.length>1?'s':'')+' (de la plus chere a la moins chere)</div>';
  for(var i=0;i<list.length;i++)h+=offerRow(list[i],prodById(list[i].product));
  return h;
}

/* ---------- Vue produit (offres) ---------- */
function offerRow(o,p){
  var av='<div class="av">'+initial(o.owner)+'</div>';
  var who='<div class="who"><b>'+esc(o.owner)+'</b><span>Demande : '+esc(o.productName||(p&&p.name)||o.product)+'</span></div>';
  var price='<div class="price"><b>'+money(o.price)+'</b><span>a gagner</span></div>';
  var act;
  if(o.mine){act='<span class="badge mine">Votre demande</span>';}
  else if(o.gone){act='<span class="badge mine">Indisponible</span>';}
  else if(DATA.you&&DATA.you.canBuy===false){act='<span class="badge staff" title="Le staff ne peut pas acheter avec des Suncoins.">Staff &middot; achat bloque</span>';}
  else{act='<button class="btnAct btnBuy" onclick="doBuy(\''+o.oid+'\')">Acheter &middot; '+fmt(o.coinPrice)+' sunCoins</button>';}
  return '<div class="offer'+(o.mine?' mineRow':'')+(o.gone?' goneRow':'')+'">'+av+who+price+act+'</div>';
}
function renderProduct(){
  var p=prodById(state.product);
  if(!p)return renderCatalog();
  var list=offersFor(p.id).slice().sort(function(a,b){return b.price-a.price;});
  var h='<div class="bar"><div class="ttl"><div class="ico">'+svg(p.icon)+'</div><div><b>'+esc(p.name)+'</b><span>Prix : '+fmt(p.coinCost)+' sunCoins pour le preneur</span></div></div>'
    +'<button class="btnNew" onclick="openOv(\''+p.id+'\')">'+svg('star')+'Faire une demande</button></div>';
  if(!list.length)return h+'<div class="emptyBox">'+svg('ticket')+'Aucune demande pour ce produit.<br>Sois le premier a en publier une !</div>';
  h+='<div class="secTitle">'+list.length+' demande'+(list.length>1?'s':'')+' (du plus offrant au moins offrant)</div>';
  for(var i=0;i<list.length;i++)h+=offerRow(list[i],p);
  return h;
}

/* ---------- Mes demandes ---------- */
function renderMine(){
  var t=[];for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].mine)t.push(DATA.offers[i]);}
  if(!t.length)return '<div class="emptyBox">'+svg('box')+'Vous n\'avez aucune demande en cours.</div>';
  t.sort(function(a,b){return b.price-a.price;});
  var h='';
  for(var i=0;i<t.length;i++){var o=t[i];var p=prodById(o.product);
    h+='<div class="offer">'
      +'<div class="av">'+svg(p?p.icon:'box')+'</div>'
      +'<div class="who"><b>'+esc(o.productName||(p&&p.name)||o.product)+'</b><span>Prix preneur : '+fmt(o.coinPrice)+' sunCoins</span></div>'
      +'<div class="price"><b>'+money(o.price)+'</b><span>sequestre</span></div>'
      +'<button class="btnAct btnCancel" onclick="doCancel(\''+o.oid+'\')">Annuler</button></div>';
  }
  return h;
}

function render(anim){
  var bk=document.getElementById('backBtn');
  var t,sub;
  if(state.product){var p=prodById(state.product);t=p?p.name:'Produit';sub=openCount(state.product)+' demande(s)';bk.className='show';}
  else{var tt=TITLES[state.tab]||TITLES.catalog;t=tt[0];sub=tt[1];bk.className='';}
  document.getElementById('tabTitle').textContent=t;
  document.getElementById('tabSub').textContent=sub;
  document.getElementById('pillMine').textContent=countMine();
  document.getElementById('pillMarket').textContent=(DATA.offers||[]).length;
  document.getElementById('walletVal').textContent=money((DATA.you&&DATA.you.money)||0);
  document.getElementById('coinsVal').textContent=fmt((DATA.you&&DATA.you.coins)||0)+' SunCoins';

  var h;
  if(state.product)h=renderProduct();
  else if(state.tab==='catalog')h=renderCatalog();
  else if(state.tab==='market')h=renderMarket();
  else h=renderMine();
  var c=document.getElementById('content');
  c.innerHTML=anim?('<div class="fadeIn">'+h+'</div>'):h;
}

/* ---------- Modale ---------- */
function openOv(id){
  snd();ovProduct=prodById(id);if(!ovProduct)return;
  document.getElementById('ovTitle').textContent='Demande : '+ovProduct.name;
  document.getElementById('ovSub').textContent=ovProduct.desc+' (le preneur depensera '+fmt(ovProduct.coinCost)+' sunCoins)';
  document.getElementById('inPrice').value='';
  document.getElementById('priceHint').textContent='Ton solde : '+money((DATA.you&&DATA.you.money)||0);
  document.getElementById('err').textContent='';
  recalc();
  document.getElementById('ov').classList.add('show');
  setTimeout(function(){try{document.getElementById('inPrice').focus();}catch(e){}},50);
}
function closeOv(){snd();document.getElementById('ov').classList.remove('show');}
function recalc(){
  var price=parseInt(digits(document.getElementById('inPrice').value),10)||0;
  document.getElementById('recapVal').textContent=money(price);
}
function submitOffer(){
  if(!ovProduct)return;
  var price=parseInt(digits(document.getElementById('inPrice').value),10)||0;
  var err=document.getElementById('err');
  if(price<=0){err.textContent='Entre un montant valide.';return;}
  if(price>((DATA.you&&DATA.you.money)||0)){err.textContent='Tu n\'as pas assez d\'argent.';return;}
  snd();
  try{gmod.Create(ovProduct.id,price);}catch(e){}
  closeOv();
}

var buyOid=null;
function doBuy(oid){
  snd();
  var o=null;for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].oid===oid){o=DATA.offers[i];break;}}
  if(!o)return;
  var p=prodById(o.product);
  buyOid=oid;
  document.getElementById('cfSub').textContent=(p?p.name:(o.productName||o.product));
  document.getElementById('cfSpend').textContent='- '+fmt(o.coinPrice)+' sunCoins';
  document.getElementById('cfGain').textContent='+ '+money(o.price);
  document.getElementById('cf').classList.add('show');
}
function closeCf(){snd();document.getElementById('cf').classList.remove('show');buyOid=null;}
function confirmBuy(){if(!buyOid)return;snd();try{gmod.Buy(buyOid);}catch(e){}closeCf();}
function doCancel(oid){snd();try{gmod.Cancel(oid);}catch(e){}}

function openHelp(){snd();helpAgain=false;document.getElementById('helpAgain').classList.remove('on');document.getElementById('help').classList.add('show');}
function toggleAgain(){snd();helpAgain=!helpAgain;document.getElementById('helpAgain').classList.toggle('on',helpAgain);}
function closeHelp(){snd();document.getElementById('help').classList.remove('show');if(helpAgain){try{gmod.DismissHelp();}catch(e){}}}

function closeMenu(){
  if(document.body.classList.contains('closing'))return;
  snd();document.body.classList.add('closing');
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}

window.MPUpdate=function(d){
  DATA=d;
  if(state.product&&!prodById(state.product))state.product=null;
  render(false);
};
window.MPClose=function(){document.body.classList.add('closing');};

render(true);
if(SHOWHELP){document.getElementById('help').classList.add('show');}
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Pousse le payload JSON au JS (chunke pour la limite de QueueJavascript)
function Marketplace:PushData(sJson)
    -- Menu Lua ouvert (clients 32 bits, cf. cl_menu_lua.lua) : il prend les donnees
    if self.PushDataLua and self:PushDataLua(sJson) then return end

    local vHTML = self.vHTML
    if not IsValid(vHTML) then return end

    vHTML:QueueJavascript("window.__mpbuf='';")
    local iChunk = 4096
    for i = 1, #sJson, iChunk do
        local sPart = sJson:sub(i, i + iChunk - 1):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__mpbuf+='" .. sPart .. "';")
    end
    vHTML:QueueJavascript("window.MPUpdate && MPUpdate(JSON.parse(window.__mpbuf));")
end

local function reqData()
    net.Start("Marketplace:Action")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

function Marketplace:OpenMenu()
    if IsValid(self.vFrame) then return end

    -- Client 32 bits : version Lua (le DHTML plein ecran epuise la memoire)
    if SunsetUI and SunsetUI.UseLua() and self.OpenMenuLua then
        return self:OpenMenuLua()
    end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then Marketplace:CloseMenu() end
    end
    function vFrame:Think()
        if (self.nextReq or 0) > CurTime() then return end
        self.nextReq = CurTime() + (Marketplace.Config.PollInterval or 3)
        if IsValid(Marketplace.vHTML) then reqData() end
    end
    self.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() Marketplace:CloseMenu() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tUISounds[sKey] then surface.PlaySound(tUISounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
        reqData()
    end)
    vHTML:AddFunction("gmod", "Create", function(sProductId, nPrice)
        net.Start("Marketplace:Action")
            net.WriteUInt(2, 8)
            net.WriteString(tostring(sProductId))
            net.WriteDouble(math.max(0, math.floor(tonumber(nPrice) or 0)))
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "Buy", function(sOid)
        net.Start("Marketplace:Action") net.WriteUInt(3, 8) net.WriteString(tostring(sOid)) net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "Cancel", function(sOid)
        net.Start("Marketplace:Action") net.WriteUInt(4, 8) net.WriteString(tostring(sOid)) net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "DismissHelp", function()
        file.Write("sunset_marketplace_help.txt", "1")
    end)

    local sLogo = tostring(Marketplace.Config.LogoURL or ""):gsub("[\"<>]", "")
    local bShowHelp = (file.Read("sunset_marketplace_help.txt", "DATA") ~= "1")
    local sHtml = sMenuHTML:gsub("__LOGO__", function() return sLogo end, 1)
                           :gsub("__SHOWHELP__", function() return bShowHelp and "true" or "false" end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()
end

function Marketplace:CloseMenu()
    -- Version Lua (cl_menu_lua.lua) : fondu de fermeture du kit SunsetUI
    if IsValid(self.vMenuLua) then self.vMenuLua:Close() end

    if IsValid(self.vHTML) then
        self.vHTML:QueueJavascript("window.MPClose && MPClose();")
    end
    local vFrame = self.vFrame
    self.vFrame = nil
    self.vHTML = nil
    timer.Simple(0.22, function() if IsValid(vFrame) then vFrame:Remove() end end)
end

net.Receive("Marketplace:Data", function()
    Marketplace:PushData(net.ReadString())
end)

net.Receive("Marketplace:Open", function()
    Marketplace:OpenMenu()
end)

concommand.Add(Marketplace.Config.OpenCommand or "marketplace", function()
    Marketplace:OpenMenu()
end)

