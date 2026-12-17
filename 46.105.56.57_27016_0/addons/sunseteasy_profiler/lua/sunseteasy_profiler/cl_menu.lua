-- oink.industries
-- lua source: addons/sunseteasy_profiler/lua/sunseteasy_profiler/cl_menu.lua
--[[
    SunsetEasyRP - Profiler serveur
    Panel DHTML (theme Sunset F4)

    Vues : PAR ADDON (liste triee par cout, clic -> detail hook par hook) /
    GELS (journal des ticks et images lents, clic -> appels du gel) /
    EVENEMENTS (top hooks globaux) / RESEAU / CLIENT. Le serveur pousse le
    rapport compresse, on le decompresse ici et on l'injecte dans le JS en chunks.

    Pattern F4 / Marketplace : HTML/CSS/JS en long-string, payload pousse via
    QueueJavascript, bridge JS->Lua "gmod.*".
]]--

SProf = SProf or {}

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
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;--blue:#5b8cff;--purple:#b06bff;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}

#dim{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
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
#brand{display:flex;align-items:center;gap:.7rem;padding:.2rem .2rem .9rem;border-bottom:1px solid var(--stroke)}
#brand .logo{width:2.9rem;height:2.9rem;border-radius:.85rem;background:var(--grad);display:flex;align-items:center;justify-content:center;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#brand .logo svg{width:1.5rem;height:1.5rem;color:#fff}
#brand b{display:block;font-size:1rem;font-weight:800;letter-spacing:.16em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#brand small{display:block;font-size:.6rem;font-weight:800;letter-spacing:.2em;color:var(--muted2);text-transform:uppercase}
#tabs{margin-top:1.1rem;display:flex;flex-direction:column;gap:.35rem}
.tab{display:flex;align-items:center;gap:.8rem;padding:.62rem .9rem;border-radius:.7rem;color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;cursor:pointer;transition:all .15s ease}
.tab:hover{color:var(--txt);background:var(--card2)}
.tab.on{color:#fff;background:var(--grad);box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
/* SUNSET 30/10/2026 : selecteur Serveur | Client (onglets, boutons et export du mode affiche) */
#mode{margin-top:1rem;display:grid;grid-template-columns:1fr 1fr;gap:.3rem;padding:.25rem;border-radius:.8rem;background:var(--card);border:1px solid var(--stroke)}
.mode{padding:.55rem 0;border-radius:.6rem;color:var(--muted);font-weight:800;font-size:.74rem;letter-spacing:.12em;text-transform:uppercase;transition:all .15s ease}
.mode:hover{color:var(--txt);background:var(--card2)}
.mode.on{color:#fff;background:var(--grad);box-shadow:0 .3rem 1rem rgba(255,99,79,.3)}
.mode[data-mode="cl"].on{color:#04241a;background:linear-gradient(135deg,#2ee6a8,#1db4ff);box-shadow:0 .3rem 1rem rgba(46,230,168,.3)}

/* Capture (bas de sidebar) */
#capture{margin-top:auto;display:flex;flex-direction:column;gap:.5rem;padding-top:1rem;border-top:1px solid var(--stroke)}
#capture .lab{font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
#durs{display:grid;grid-template-columns:repeat(4,1fr);gap:.4rem}
.dur{padding:.5rem 0;text-align:center;border-radius:.55rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.74rem;transition:all .15s ease}
.dur:hover{color:var(--txt);border-color:var(--stroke2)}
.dur.on{color:#fff;background:var(--grad);border-color:transparent;box-shadow:0 .3rem 1rem rgba(255,99,79,.3)}
#goBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.85rem;border-radius:.7rem;background:var(--grad);color:#fff;font-weight:800;font-size:.85rem;letter-spacing:.12em;text-transform:uppercase;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35);transition:all .15s ease}
#goBtn:hover{filter:brightness(1.12)}
#goBtn.busy{filter:grayscale(.4) brightness(.75);cursor:default}
#capState{background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:.7rem .9rem}
#capState .st{display:flex;align-items:center;gap:.5rem;font-size:.74rem;font-weight:800}
#capState .dotIdle{width:.55rem;height:.55rem;border-radius:50%;background:var(--muted2)}
#capState.run .dotIdle{background:var(--red);box-shadow:0 0 .6rem var(--red);animation:blink 1s infinite}
@keyframes blink{50%{opacity:.35}}
#capBar{margin-top:.55rem;height:.45rem;border-radius:1rem;background:rgba(255,255,255,.07);overflow:hidden;display:none}
#capState.run #capBar{display:block}
#capBar i{display:block;height:100%;width:0%;background:var(--grad);border-radius:1rem;transition:width .4s linear}
#expBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.12em;text-transform:uppercase;transition:all .15s ease}
#expBtn:hover{background:rgba(46,230,168,.12);color:var(--green);border-color:rgba(46,230,168,.4)}
#expBtn.off{opacity:.35;cursor:default;pointer-events:none}
#expBtn svg{width:.95rem;height:.95rem}
#closeBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.12em;text-transform:uppercase;transition:all .15s ease}
#closeBtn:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#closeBtn svg{width:.95rem;height:.95rem}

/* ---------- Main ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:1rem;padding:0 1.5rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#backBtn{display:none;align-items:center;justify-content:center;width:2.3rem;height:2.3rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted)}
#backBtn.show{display:flex}
#backBtn:hover{color:var(--txt);border-color:var(--stroke2)}
#tabTitle{font-size:1.25rem;font-weight:800;letter-spacing:.04em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tabSub{margin-left:auto;font-size:.72rem;color:var(--muted2);font-weight:800;letter-spacing:.1em;text-transform:uppercase;white-space:nowrap}
#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.2rem 1.5rem;position:relative}
::-webkit-scrollbar{width:.45rem}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
.fadeIn{animation:fade .25s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:translateY(0)}}

/* Stats */
#stats{display:grid;grid-template-columns:repeat(6,1fr);gap:.7rem;margin-bottom:1.1rem}
.stat{background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:.75rem .9rem}
.stat .k{font-size:.58rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);white-space:nowrap}
.stat .v{font-size:1.15rem;font-weight:800;margin-top:.15rem;white-space:nowrap}
.stat .v em{font-style:normal;font-size:.68rem;color:var(--muted2);margin-left:.15rem}
.stat .v.ok{color:var(--green)}.stat .v.warn{color:var(--gold)}.stat .v.bad{color:var(--red)}

/* Lignes addons / entrees / evenements */
.row{display:flex;align-items:center;gap:1rem;background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:.8rem 1rem;margin-bottom:.55rem;transition:all .15s ease}
.row.click{cursor:pointer}
.row.click:hover{border-color:transparent;box-shadow:0 0 0 2px var(--acc2),0 .5rem 1.4rem rgba(255,99,79,.22);transform:translateX(.2rem)}
.row .rank{width:1.9rem;flex-shrink:0;text-align:center;font-size:.9rem;font-weight:800;color:var(--muted2)}
.row .info{flex:1;min-width:0}
.row .info b{display:block;font-size:.95rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row .info small{display:block;font-size:.68rem;color:var(--muted2);font-weight:600;margin-top:.15rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row .barwrap{width:16rem;flex-shrink:0}
.row .bar{height:.5rem;border-radius:1rem;background:rgba(255,255,255,.06);overflow:hidden}
.row .bar i{display:block;height:100%;background:var(--grad);border-radius:1rem}
.row .nums{width:9.5rem;flex-shrink:0;text-align:right}
.row .nums b{display:block;font-size:1rem;font-weight:800}
.row .nums small{display:block;font-size:.66rem;color:var(--muted2);font-weight:700;margin-top:.1rem}
.row .chev{color:var(--muted2);flex-shrink:0}
.badge{flex-shrink:0;font-size:.58rem;font-weight:800;letter-spacing:.1em;padding:.28rem .55rem;border-radius:.45rem;text-transform:uppercase}
.b-hook{background:rgba(255,122,72,.16);color:var(--acc2)}
.b-timer{background:rgba(91,140,255,.16);color:var(--blue)}
.b-net{background:rgba(46,230,168,.14);color:var(--green)}
.b-ent{background:rgba(176,107,255,.16);color:var(--purple)}
.b-gm{background:rgba(255,93,108,.16);color:var(--red)}
.b-cmd{background:rgba(255,194,75,.16);color:var(--gold)}

/* Chronologie (onglet Gels) : une barre par seconde */
.chart{display:flex;align-items:flex-end;height:6.5rem;background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:.6rem;margin-bottom:1rem}
.chart i{flex:1;min-width:1px;background:rgba(91,140,255,.55);border-radius:1px}
.chart i.hot{background:var(--red)}
.chart i.gc{background:var(--gold)}
.chart.gap{gap:1px}

.hint{display:flex;align-items:center;gap:.6rem;background:rgba(91,140,255,.08);border:1px solid rgba(91,140,255,.25);border-radius:.8rem;padding:.7rem 1rem;margin-bottom:1rem;font-size:.74rem;color:var(--muted);font-weight:600}
.hint svg{color:var(--blue)}

.sect{display:flex;align-items:center;gap:.7rem;margin:1.2rem 0 .7rem;font-size:.72rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
.sect:after{content:'';flex:1;height:1px;background:var(--stroke)}

#clientBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.85rem;border-radius:.7rem;background:linear-gradient(135deg,#2ee6a8,#1db4ff);color:#04241a;font-weight:800;font-size:.85rem;letter-spacing:.12em;text-transform:uppercase;box-shadow:0 .4rem 1.4rem rgba(46,230,168,.3);transition:all .15s ease}
#clientBtn:hover{filter:brightness(1.12)}
#moreBtns{display:grid;grid-template-columns:1fr 1fr;gap:.4rem}
#moreBtns button{display:flex;align-items:center;justify-content:center;gap:.45rem;padding:.5rem .3rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);color:var(--txt);font-weight:800;font-size:.72rem;letter-spacing:.1em;text-transform:uppercase;transition:all .15s ease}
#moreBtns svg{width:.95rem;height:.95rem}
#memBtn,#fuiteBtn{grid-column:span 2}
#memBtn:hover{background:rgba(176,107,255,.14);color:var(--purple);border-color:rgba(176,107,255,.45)}
#entBtn:hover{background:rgba(91,140,255,.14);color:var(--blue);border-color:rgba(91,140,255,.45)}
#memClBtn:hover{background:rgba(46,230,168,.12);color:var(--green);border-color:rgba(46,230,168,.45)}
#fuiteBtn:hover{background:rgba(255,194,75,.12);color:var(--gold);border-color:rgba(255,194,75,.45)}

/* Etat vide */
#empty{display:flex;flex-direction:column;align-items:center;justify-content:center;height:100%;gap:1rem;text-align:center}
#empty .big{width:5rem;height:5rem;border-radius:1.4rem;background:var(--grad);display:flex;align-items:center;justify-content:center;box-shadow:0 .8rem 2.4rem rgba(255,99,79,.4)}
#empty .big svg{width:2.4rem;height:2.4rem;color:#fff}
#empty h2{font-size:1.3rem;font-weight:800}
#empty p{font-size:.82rem;color:var(--muted);font-weight:600;max-width:30rem;line-height:1.6}
#empty button{margin-top:.4rem;padding:.85rem 1.8rem;border-radius:.7rem;background:var(--grad);color:#fff;font-weight:800;font-size:.85rem;letter-spacing:.1em;text-transform:uppercase;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
#empty button:hover{filter:brightness(1.12)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="side">
    <div id="brand">
      <div class="logo"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20a8 8 0 1 0-8-8"/><path d="M12 12l4-4"/><path d="M4 12h2"/><path d="M6.3 6.3l1.4 1.4"/></svg></div>
      <div><b>PROFILER</b><small>Sunset Games</small></div>
    </div>
    <div id="mode"><button class="mode on" data-mode="sv">Serveur</button><button class="mode" data-mode="cl">Client</button></div>
    <div id="tabs">
      <div class="tab on" data-view="addons" data-mode="sv"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg><span>Par addon</span></div>
      <div class="tab" data-view="freeze" data-mode="sv"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg><span>Gels</span></div>
      <div class="tab" data-view="events" data-mode="sv"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/></svg><span>Événements</span></div>
      <div class="tab" data-view="net" data-mode="sv"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.55a11 11 0 0 1 14.08 0"/><path d="M1.42 9a16 16 0 0 1 21.16 0"/><path d="M8.53 16.11a6 6 0 0 1 6.95 0"/><circle cx="12" cy="20" r="1"/></svg><span>Réseau</span></div>
      <div class="tab" data-view="client" data-mode="cl"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg><span>Client</span></div>
      <div class="tab" data-view="freeze" data-mode="cl"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg><span>Gels</span></div>
    </div>
    <div id="capture">
      <div class="lab">Durée d'analyse</div>
      <div id="durs"></div>
      <button id="goBtn" data-mode="sv"><svg viewBox="0 0 24 24" fill="currentColor"><polygon points="6 3 20 12 6 21"/></svg><span>Analyser serveur</span></button>
      <button id="clientBtn" data-mode="cl"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg><span>Analyser client</span></button>
      <div id="capState">
        <div class="st"><i class="dotIdle"></i><span id="capTxt">En attente</span></div>
        <div id="capBar"><i></i></div>
      </div>
      <div id="moreBtns">
        <button id="memBtn" data-mode="sv" title="Ce qui remplit la mémoire Lua du serveur (sans gel, résultat dans le chat)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="4" width="16" height="16" rx="2"/><rect x="9" y="9" width="6" height="6"/><line x1="9" y1="1" x2="9" y2="4"/><line x1="15" y1="1" x2="15" y2="4"/><line x1="9" y1="20" x2="9" y2="23"/><line x1="15" y1="20" x2="15" y2="23"/><line x1="20" y1="9" x2="23" y2="9"/><line x1="1" y1="9" x2="4" y2="9"/><line x1="20" y1="15" x2="23" y2="15"/><line x1="1" y1="15" x2="4" y2="15"/></svg><span>Mémoire</span></button>
        <button id="entBtn" data-mode="cl" title="Entités que ton jeu reçoit pendant 60 s (reste là où ça saccade)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="2"/><path d="M16.24 7.76a6 6 0 0 1 0 8.49m-8.48-.01a6 6 0 0 1 0-8.49m11.31-2.82a10 10 0 0 1 0 14.14m-14.14 0a10 10 0 0 1 0-14.14"/></svg><span>Entités</span></button>
        <button id="memClBtn" data-mode="cl" title="Ce qui remplit la mémoire Lua de TON jeu (sans gel, 10 à 30 s, résultat dans le chat). Re-clic : arrêter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg><span>Mém. jeu</span></button>
        <button id="fuiteBtn" data-mode="cl" title="Fuite mémoire de ton jeu : 2 recensements espacés de la durée choisie (1 min minimum, 5 conseillées), puis ce qui a grossi. Re-clic : arrêter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 6 13.5 15.5 8.5 10.5 1 18"/><polyline points="17 6 23 6 23 12"/></svg><span>Fuite jeu</span></button>
      </div>
      <button id="expBtn" class="off"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg><span>Exporter</span></button>
      <button id="closeBtn"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><path d="M18 6L6 18M6 6l12 12"/></svg><span>Fermer</span></button>
    </div>
  </div>
  <div id="main">
    <div id="top">
      <button id="backBtn"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M15 18l-6-6 6-6"/></svg></button>
      <div id="tabTitle">Par addon</div>
      <div id="tabSub"></div>
    </div>
    <div id="content"></div>
  </div>
</div>

<script>
var DATA  = null;          // dernier rapport serveur
var CDATA = null;          // dernier rapport client
var CAP   = {run:false, pct:0};
var state = {view:'addons', sel:null, csel:null, fsel:null, dur:15, mode:'sv'};  // fsel = {side:'sv'|'cl', i}
/* SUNSET 30/10/2026 : mode affiche ('sv' serveur, 'cl' client). Chaque element
   de la barre laterale marque data-mode n'apparait que dans son mode ; l'export
   n'enregistre que les rapports du mode affiche. */
var MODE_VIEWS = {sv:['addons','freeze','events','net'], cl:['client','freeze']};

var $ = function(s){ return document.querySelector(s); };
function esc(s){ return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function snd(k){ try{ gmod.PlaySound(k); }catch(e){} }
function fmtMs(v){ v = Number(v)||0; return (v>=10?v.toFixed(1):v>=0.1?v.toFixed(2):v.toFixed(3)); }
function fmtInt(v){ return String(Math.round(Number(v)||0)).replace(/\B(?=(\d{3})+(?!\d))/g,' '); }
function fmtDur(d){ d = Number(d)||0; return (d>=60 && d%60===0) ? (d/60)+' min' : d+'s'; }
function fmtT(t){ t = Math.floor(Number(t)||0); var m = Math.floor(t/60), s = t%60; return m+':'+(s<10?'0':'')+s; }

var KIND = {
  hook:  {cls:'b-hook',  name:'HOOK'},
  timer: {cls:'b-timer', name:'TIMER'},
  net:   {cls:'b-net',   name:'NET'},
  ent:   {cls:'b-ent',   name:'ENTITÉ'},
  gm:    {cls:'b-gm',    name:'GAMEMODE'},
  cmd:   {cls:'b-cmd',   name:'CMD'},
  out:   {cls:'b-ent',   name:'HORS MESURE'}
};
function badge(k){ var b = KIND[k]||KIND.hook; return '<span class="badge '+b.cls+'">'+b.name+'</span>'; }

var ICO_INFO = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>';
var ICO_CHEV = '<svg class="chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>';
function hintHTML(t){ return '<div class="hint">'+ICO_INFO+'<span>'+t+'</span></div>'; }
function sectHTML(t){ return '<div class="sect">'+t+'</div>'; }
function statHTML(k, v, em, cls){ return '<div class="stat"><div class="k">'+k+'</div><div class="v '+(cls||'')+'">'+v+(em?'<em>'+em+'</em>':'')+'</div></div>'; }
function barHTML(v, top){ return '<div class="barwrap"><div class="bar"><i style="width:'+(top>0?Math.max(1,v/top*100):0)+'%"></i></div></div>'; }

/* Infos en plus d'une entree : appels lents, memoire allouee, octets recus */
function extraTxt(e){
  var t = '';
  if (e.n20) t += ' · '+fmtInt(e.n20)+'× ≥ 20 ms';
  else if (e.n5) t += ' · '+fmtInt(e.n5)+'× ≥ 5 ms';
  if (e.kbs >= 1) t += ' · alloc '+fmtInt(e.kbs)+' Ko/s';
  if (e.uds >= 1) t += ' · '+fmtInt(e.uds)+' Vector/s';
  if (e.kbIn != null) t += ' · reçu '+fmtInt(e.kbIn)+' Ko';
  return t;
}

/* Cause probable d'un gel. GC : la phase atomique du ramasse-miettes (le gel qui ne se decoupe
   pas) a eu lieu pendant ce tick ; son temps tombe sur l'appel qui tournait, d'ou le test en
   premier. LUA : le Lua en plus d'un tick normal (luaBase) couvre au moins la moitie du
   depassement (au-dela de base, budget du tick ou image mediane). GC aussi : le ramasse-miettes
   a fini un cycle. Sinon rien de mesurable cote Lua. */
function causeOf(f, base, luaBase){
  if (f.atom) return {cls:'b-timer', t:'GC'};
  var excess = Math.max(f.ms - (base||0), 1), extra = f.lua - (luaBase||0);
  if (extra >= excess*0.5) return {cls:'b-gm', t:'LUA'};
  if (f.gc) return {cls:'b-timer', t:'GC'};
  return {cls:'b-ent', t:'HORS LUA'};
}

/* ---------- Rendu ---------- */

function statsHTML(){
  var m = DATA.meta;
  /* luaTop (v2) : temps Lua reel ; luaTick compte deux fois les hooks imbriques */
  var lua = m.luaTop != null ? m.luaTop : m.luaTick;
  var luaCls = lua > m.tickMs*0.6 ? 'bad' : (lua > m.tickMs*0.3 ? 'warn' : 'ok');
  var frCls  = m.frameAvg > m.tickMs*1.05 ? 'bad' : 'ok';
  return '<div id="stats">'
    + '<div class="stat"><div class="k">Lua / tick</div><div class="v '+luaCls+'">'+fmtMs(lua)+'<em>ms</em></div></div>'
    + '<div class="stat"><div class="k">Frame moyen</div><div class="v '+frCls+'">'+fmtMs(m.frameAvg)+'<em>ms</em></div></div>'
    + '<div class="stat"><div class="k">Pic frame</div><div class="v">'+fmtMs(m.frameMax)+'<em>ms</em></div></div>'
    + '<div class="stat"><div class="k">Budget tick</div><div class="v">'+fmtMs(m.tickMs)+'<em>ms · '+m.tickrate+' tick/s</em></div></div>'
    + '<div class="stat"><div class="k">Capture</div><div class="v">'+m.dur+'<em>s · '+fmtInt(m.ticks)+' ticks</em></div></div>'
    + '<div class="stat"><div class="k">Joueurs</div><div class="v">'+m.players+'</div></div>'
    + '</div>';
}

function renderAddons(c){
  var h = statsHTML();
  h += '<div class="hint"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>'
     + 'ms/tick = coût Lua moyen par tick serveur. Clique sur un addon pour voir le détail hook par hook.</div>';

  var list = DATA.addons||[];
  var top = list.length ? list[0].ms : 0;
  for (var i=0; i<list.length; i++){
    var a = list[i];
    h += '<div class="row click" data-sel="'+i+'">'
      + '<div class="rank">'+(i+1)+'</div>'
      + '<div class="info"><b>'+esc(a.name)+'</b><small>'+a.n+' source'+(a.n>1?'s':'')+' · '+fmtInt(a.calls)+' appels</small></div>'
      + '<div class="barwrap"><div class="bar"><i style="width:'+(top>0?Math.max(1,a.ms/top*100):0)+'%"></i></div></div>'
      + '<div class="nums"><b>'+fmtMs(a.ms)+' ms/tick</b><small>'+a.pct+'% du Lua</small></div>'
      + '<svg class="chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>'
      + '</div>';
  }
  c.innerHTML = h;

  var rows = c.querySelectorAll('.row.click');
  for (var j=0; j<rows.length; j++){
    rows[j].onclick = function(){
      snd('click');
      state.sel = Number(this.getAttribute('data-sel'));
      render(true);
    };
  }
}

function renderDetail(c){
  var a = (DATA.addons||[])[state.sel];
  if (!a){ state.sel = null; renderAddons(c); return; }

  var h = '<div class="hint"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>'
    + '<b>'+esc(a.name)+'</b>&nbsp;·&nbsp;'+fmtMs(a.ms)+' ms/tick ('+a.pct+'% du Lua mesuré). '
    + '"max" = le pire appel de la capture (pic de lag).</div>';

  var list = a.entries||[];
  var top = list.length ? list[0].ms : 0;
  for (var i=0; i<list.length; i++){
    var e = list[i];
    var sub = (e.detail ? esc(e.detail)+' · ' : '') + esc(e.src) + extraTxt(e);
    h += '<div class="row">'
      + badge(e.kind)
      + '<div class="info"><b>'+esc(e.label)+'</b><small>'+sub+'</small></div>'
      + '<div class="barwrap"><div class="bar"><i style="width:'+(top>0?Math.max(1,e.ms/top*100):0)+'%"></i></div></div>'
      + '<div class="nums"><b>'+fmtMs(e.ms)+' ms/tick</b><small>'+fmtInt(e.calls)+' appels · moy '+fmtMs(e.avg)+' · max '+fmtMs(e.max)+' ms</small></div>'
      + '</div>';
  }
  c.innerHTML = h;
}

/* ---------- Gels ---------- */

/* Une barre par seconde : pire tick (ou image) de la seconde, en rouge au-dela du seuil, en
   jaune si le ramasse-miettes a fait sa phase atomique dans la seconde */
function chartHTML(F){
  var tl = F.tl, thr = F.thr;
  if (!tl || !tl.length) return '';
  var ia = (F.tlCols||[]).indexOf('gcAtom');
  var top = thr*2;
  for (var i=0; i<tl.length; i++) if (tl[i][1] > top) top = tl[i][1];
  var h = '<div class="chart'+(tl.length <= 240 ? ' gap' : '')+'">';
  for (var j=0; j<tl.length; j++){
    var v = tl[j][1], gc = ia >= 0 && tl[j][ia] > 0;
    h += '<i class="'+(gc ? 'gc' : (v >= thr ? 'hot' : ''))+'" style="height:'+Math.max(2, v/top*100)+'%" title="'+fmtT(tl[j][0])+' · '+fmtMs(v)+' ms'+(gc ? ' · GC' : '')+'"></i>';
  }
  return h + '</div>';
}

/* Appel pendant lequel la phase atomique du GC a eu lieu (null : hors des gros appels) */
function gcCall(f){
  var calls = f.calls||[];
  for (var i=0; i<calls.length; i++) if (calls[i].g) return calls[i];
  return null;
}

/* SUNSET PERF 30/10/2026 : contexte moteur d'une image lente (client, f.ctx) */
function ctxTxt(f){
  var x = f.ctx; if (!x) return '';
  var t = '';
  if (x.veh) t += ' · en véhicule '+x.kmh+' km/h';
  if (x.mdl > 0) t += ' · '+x.mdl+' modèle'+(x.mdl > 1 ? 's' : '')+' jamais vu'+(x.mdl > 1 ? 's' : '');
  if (x.snd > 0) t += ' · '+x.snd+' son'+(x.snd > 1 ? 's' : '')+' jamais joué'+(x.snd > 1 ? 's' : '');
  if (x.pvs > 0) t += ' · '+x.pvs+' entrée'+(x.pvs > 1 ? 's' : '')+' en vue';
  if (x.ec > 0) t += ' · '+x.ec+' créée'+(x.ec > 1 ? 's' : '');
  return t;
}

function freezeRowsHTML(F, side, unit){
  var list = F.list||[], h = '';
  var top = list.length ? list[0].ms : 0;
  var base = side === 'cl' ? (F.p ? F.p.p50 : 0) : ((DATA && DATA.meta.tickMs) || 0);
  var luaBase = F.luaP ? F.luaP.p50 : 0;
  for (var i=0; i<list.length; i++){
    var f = list[i], cz = causeOf(f, base, luaBase), c0 = (f.calls||[])[0], cg = f.atom ? gcCall(f) : null;
    var name = f.atom ? 'Ramasse-miettes (phase atomique)'+(cg ? ' · pendant '+esc(cg.l)+(cg.d ? ' · '+esc(cg.d) : '') : '')
             : c0 ? esc(c0.l)+(c0.d ? ' · '+esc(c0.d) : '')+' ('+fmtMs(c0.ms)+' ms)'
                  : (cz.t === 'GC' ? 'Ramasse-miettes Lua' : 'Aucun appel Lua de plus de '+fmtMs(F.bigMs)+' ms');
    var sub = 'à '+fmtT(f.t)+' · Lua '+fmtMs(f.lua)+' ms sur '+fmtMs(f.ms)+' ms';
    if (f.nb > 1) sub += ' · '+f.nb+' gros appels';
    if (f.atom) sub += ' · mémoire '+f.heap+' Mo';
    else if (f.gc) sub += ' · fin de cycle GC';
    if (f.join) sub += ' · arrivée d\'un joueur';
    if (f.leave) sub += ' · départ d\'un joueur';
    sub += ctxTxt(f);
    h += '<div class="row click" data-fs="'+side+'" data-fi="'+i+'">'
      + '<span class="badge '+cz.cls+'">'+cz.t+'</span>'
      + '<div class="info"><b>'+name+'</b><small>'+sub+'</small></div>'
      + barHTML(f.ms, top)
      + '<div class="nums"><b>'+fmtMs(f.ms)+' ms</b><small>'+unit+(f.ply ? ' · '+f.ply+' joueurs' : '')+'</small></div>'
      + ICO_CHEV
      + '</div>';
  }
  if (!list.length) h += hintHTML('Aucun gel au-dessus du seuil pendant la capture.');
  return h;
}

function histRowsHTML(hist){
  var h = '', top = 0;
  for (var i=0; i<hist.length; i++) if (hist[i].n > top) top = hist[i].n;
  for (var j=0; j<hist.length; j++){
    var b = hist[j];
    h += '<div class="row">'
      + '<div class="info"><b>'+esc(b.label)+'</b></div>'
      + barHTML(b.n, top)
      + '<div class="nums"><b>'+fmtInt(b.n)+'</b><small>'+b.pct+' %</small></div>'
      + '</div>';
  }
  return h;
}

/* mode : 'max' (pire appel), 'alloc' (Ko/s alloues) ou 'ud' (Vector / Angle crees par s) */
function topRowsHTML(list, mode){
  var h = '';
  var val = function(e){ return mode === 'alloc' ? e.kbs : (mode === 'ud' ? e.uds : e.max); };
  var top = list.length ? val(list[0]) : 0;
  for (var i=0; i<list.length; i++){
    var e = list[i];
    var sub = esc(e.addon)+' · '+(e.detail ? esc(e.detail)+' · ' : '')+esc(e.src);
    var nums = mode === 'alloc'
      ? '<b>'+fmtInt(e.kbs)+' Ko/s</b><small>'+fmtInt(e.calls)+' appels'+(e.gcIn ? ' · GC pendant '+fmtInt(e.gcIn) : '')+'</small>'
      : mode === 'ud'
      ? '<b>'+fmtInt(e.uds)+' /s</b><small>'+(e.calls ? fmtInt(e.calls)+' appels · alloc '+fmtInt(e.kbs)+' Ko/s' : 'Vector / Angle')+'</small>'
      : '<b>'+fmtMs(e.max)+' ms</b><small>'+fmtInt(e.calls)+' appels · '+fmtInt(e.n20)+'× ≥ 20 · '+fmtInt(e.n5)+'× ≥ 5 ms</small>';
    h += '<div class="row">'
      + badge(e.kind)
      + '<div class="info"><b>'+esc(e.label)+'</b><small>'+sub+'</small></div>'
      + barHTML(val(e), top)
      + '<div class="nums">'+nums+'</div>'
      + '</div>';
  }
  return h;
}

function gcStats(g){
  var cyc;
  if (g && g.atomN != null) cyc = statHTML('Passages GC', fmtInt(g.atomN), g.atomN ? 'pire '+fmtMs(g.atomMax)+' ms' : '');
  else cyc = (g && g.cycles >= 0) ? statHTML('Ramasse-miettes', fmtInt(g.cycles), g.perMin+' cycles/min') : statHTML('Ramasse-miettes', 'n/d');
  var al = (g && g.alloc) ? statHTML('Alloc Lua', fmtMs(g.allocMBs), 'Mo/s · '+g.heap1+' Mo') : statHTML('Alloc Lua', 'off');
  return cyc + al;
}

/* Ramasse-miettes : chaque phase atomique (le gel incompressible du GC) de la capture */
function gcSectHTML(F, sv){
  var g = F.gc||{}, at = g.atoms||[];
  if (g.atomN == null) return '';
  var u = sv ? 'tick' : 'image';
  var h = sectHTML('Ramasse-miettes · phase atomique ('+fmtInt(g.atomN)+')');
  h += '<div id="stats">'
    + statHTML('Passages', fmtInt(g.atomN), g.atomEvery ? 'toutes les '+fmtMs(g.atomEvery)+' s' : '')
    + statHTML('Pire '+u+' GC', fmtMs(g.atomMax), 'ms', g.atomMax >= F.thr ? 'bad' : 'ok')
    + statHTML(u+' GC moyen', fmtMs(g.atomAvg), 'ms')
    + statHTML('Mémoire au sommet', fmtMs(g.atomHeap), 'Mo')
    + (g.uds != null ? statHTML('Vector / Angle', fmtInt(g.uds), 'créés /s') : statHTML('Cycles finis', fmtInt(g.cycles), g.perMin+' /min'))
    + statHTML('Réglage GC', g.pause != null ? String(g.pause) : 'n/d', g.stepmul != null ? 'pause · stepmul '+g.stepmul : 'pause')
    + '</div>';
  h += hintHTML('La phase atomique est la seule étape du ramasse-miettes qui ne se découpe pas : le '+u+' est figé le temps qu\'elle finisse. '
    + 'Son temps tombe sur l\'appel qui tournait à ce moment-là (souvent une fonction anodine), pas sur son code. '
    + 'Elle dure d\'autant plus longtemps que des Vector / Angle ont été créés depuis le passage précédent (voir plus bas).');
  if (!at.length) return h + hintHTML('Aucune phase atomique pendant la capture.');
  var top = 0;
  for (var i=0; i<at.length; i++) if (at[i].ms > top) top = at[i].ms;
  for (var j=0; j<at.length && j<60; j++){
    var a = at[j];
    var name = a.l ? 'pendant '+esc(a.l)+(a.d ? ' · '+esc(a.d) : '') : 'hors des appels Lua mesurés';
    var sub = 'à '+fmtT(a.t)+' · mémoire '+a.heap+' Mo'+(a.cms != null ? ' · cet appel '+fmtMs(a.cms)+' ms' : '')+(a.a ? ' · '+esc(a.a) : '');
    h += '<div class="row">'
      + '<span class="badge '+(a.ms >= F.thr ? 'b-gm' : 'b-timer')+'">GC</span>'
      + '<div class="info"><b>'+name+'</b><small>'+sub+'</small></div>'
      + barHTML(a.ms, top)
      + '<div class="nums"><b>'+fmtMs(a.ms)+' ms</b><small>'+u+(a.ply ? ' · '+a.ply+' joueurs' : '')+'</small></div>'
      + '</div>';
  }
  if (at.length > 60) h += hintHTML((at.length - 60)+' autres passages dans le rapport exporté.');
  return h;
}

/* Vector / Angle crees : par fonction mesuree, et par fonction C qui les cree */
function udSectHTML(F){
  var h = '';
  if ((F.udTop||[]).length){
    h += sectHTML('Vector / Angle créés (ce qui allonge la phase atomique du GC)');
    h += hintHTML('Chaque création est comptée sur l\'appel mesuré le plus interne qui tournait. Un addon qui a mis la fonction en local avant la capture '
      + '(local Vector = Vector) n\'est pas compté : ces chiffres sont un minimum.');
    h += topRowsHTML(F.udTop, 'ud');
  }
  var out = F.udOut||[];
  if (out.length){
    h += sectHTML('Vector / Angle créés hors appel mesuré : code qui les crée');
    h += hintHTML('Échantillon (1 création sur 32) des créations faites en dehors des hooks, timers, net et fonctions d\'entité mesurés. '
      + 'Chaque ligne donne la fonction qui crée les Vector, puis son point d\'entrée : la première fonction Lua que le moteur a appelée.');
    var otop = out[0].ns;
    for (var j=0; j<out.length; j++){
      var o = out[j];
      h += '<div class="row">'
        + '<div class="rank">'+(j+1)+'</div>'
        + '<div class="info"><b>'+esc(o.caller)+'</b><small>'+esc(o.a)+(o.root !== o.caller ? ' · point d\'entrée '+esc(o.root) : '')+'</small></div>'
        + barHTML(o.ns, otop)
        + '<div class="nums"><b>≈ '+fmtInt(o.ns)+' /s</b><small>'+o.pct+' % du hors mesure</small></div>'
        + '</div>';
    }
  }
  var src = F.udSrc||[];
  if (src.length){
    h += sectHTML('Fonctions qui les créent');
    var top = src[0].ns;
    for (var i=0; i<src.length; i++){
      var s = src[i];
      h += '<div class="row">'
        + '<div class="rank">'+(i+1)+'</div>'
        + '<div class="info"><b>'+esc(s.name)+'</b></div>'
        + barHTML(s.ns, top)
        + '<div class="nums"><b>'+fmtInt(s.ns)+' /s</b><small>'+s.pct+' % des créations</small></div>'
        + '</div>';
    }
  }
  return h;
}

function renderFreeze(c){
  /* SUNSET 30/10/2026 : seulement les gels du mode affiche */
  var F = state.mode === 'sv' ? (DATA && DATA.freezes) : null;
  var CF = state.mode === 'cl' ? (CDATA && CDATA.freezes) : null;
  if (!F && !CF){
    c.innerHTML = hintHTML('Pas encore de journal des gels : lance une analyse '+(state.mode === 'cl' ? 'client' : 'serveur')+' avec cette version du profiler. '
      + 'Une capture de 5 ou 10 min en pleine heure attrape les gels rares (connexions, déconnexions, actions staff).');
    return;
  }
  var h = '';
  if (F){
    var pc = F.n === 0 ? 'ok' : (F.pct > 1 ? 'bad' : 'warn');
    h += sectHTML('Serveur · '+DATA.meta.players+' joueurs · '+DATA.meta.dur+' s · '+fmtInt(F.joins)+' arrivées · '+fmtInt(F.leaves)+' départs');
    h += '<div id="stats">'
      + statHTML('Ticks lents', fmtInt(F.n), F.pct+' % · > '+fmtMs(F.thr)+' ms', pc)
      + statHTML('Tick p99', fmtMs(F.p.p99), 'ms · p99,9 '+fmtMs(F.p.p999))
      + statHTML('Pire tick', fmtMs(F.p.max), 'ms')
      + statHTML('Lua p99', fmtMs(F.luaP.p99), 'ms/tick')
      + gcStats(F.gc)
      + '</div>';
    h += hintHTML('Une barre = le pire tick de chaque seconde (rouge : au-dessus du seuil, jaune : passage du ramasse-miettes). Badge GC : la phase atomique du ramasse-miettes Lua, '
      + 'le gel qui ne se découpe pas, a eu lieu pendant ce tick (ou il a fini un cycle). LUA : le Lua de ce tick, au-delà d\'un tick normal, explique au moins la moitié du dépassement. '
      + 'HORS LUA : moteur (physique, réseau, entités), ou CPU de l\'hébergeur. Clique sur un gel pour voir ses appels.');
    h += chartHTML(F);
    h += sectHTML('Pires ticks (sur '+fmtInt(F.n)+')');
    h += freezeRowsHTML(F, 'sv', 'tick');
    h += gcSectHTML(F, true);
    h += udSectHTML(F);
    h += sectHTML('Répartition des ticks');
    h += histRowsHTML(F.hist||[]);
    h += sectHTML('Pires appels de la capture');
    h += topRowsHTML(F.spikes||[], 'max');
    if ((F.allocTop||[]).length){
      h += sectHTML('Mémoire allouée (ce qui fait tourner le ramasse-miettes)');
      h += topRowsHTML(F.allocTop, 'alloc');
    }
    var ph = F.phys||[];
    if (ph.length){
      var aw = 0, pr = 0;
      for (var i=0; i<ph.length; i++){ if (ph[i][2] > aw){ aw = ph[i][2]; pr = ph[i][1]; } }
      h += hintHTML('Physique : jusqu\'à '+fmtInt(aw)+' props réveillés sur '+fmtInt(pr)+' (prop_physics) pendant la capture.');
    }
  }
  if (CF){
    var cc = CF.n === 0 ? 'ok' : (CF.pct > 1 ? 'bad' : 'warn');
    h += sectHTML('Client (ton jeu) · '+CDATA.meta.dur+' s · '+CDATA.meta.fps+' FPS moyen');
    h += '<div id="stats">'
      + statHTML('1 % low', fmtMs(CF.low1), 'FPS')
      + statHTML('0,1 % low', fmtMs(CF.low01), 'FPS')
      + statHTML('Images lentes', fmtInt(CF.n), CF.pct+' % · > '+fmtMs(CF.thr)+' ms', cc)
      + statHTML('Pire image', fmtMs(CF.p.max), 'ms')
      + gcStats(CF.gc)
      + '</div>';
    h += chartHTML(CF);
    h += sectHTML('Pires images (sur '+fmtInt(CF.n)+')');
    h += freezeRowsHTML(CF, 'cl', 'image');
    h += gcSectHTML(CF, false);
    h += sectHTML('Répartition des images');
    h += histRowsHTML(CF.hist||[]);
    h += sectHTML('Pires appels client');
    h += topRowsHTML(CF.spikes||[], 'max');
    if ((CF.allocTop||[]).length){
      h += sectHTML('Mémoire allouée côté client');
      h += topRowsHTML(CF.allocTop, 'alloc');
    }
  }
  c.innerHTML = h;

  var rows = c.querySelectorAll('.row.click');
  for (var j=0; j<rows.length; j++){
    rows[j].onclick = function(){
      snd('click');
      state.fsel = {side:this.getAttribute('data-fs'), i:Number(this.getAttribute('data-fi'))};
      render(true);
    };
  }
}

function selFreeze(){
  if (!state.fsel) return null;
  var F = state.fsel.side === 'cl' ? (CDATA && CDATA.freezes) : (DATA && DATA.freezes);
  var f = F && (F.list||[])[state.fsel.i];
  return f ? {F:F, f:f} : null;
}

function renderFreezeDetail(c){
  var s = selFreeze();
  if (!s){ state.fsel = null; renderFreeze(c); return; }
  var F = s.F, f = s.f, sv = state.fsel.side !== 'cl';
  var t = (sv ? 'Tick' : 'Image')+' de <b>'+fmtMs(f.ms)+' ms</b> à '+fmtT(f.t)+' (seuil '+fmtMs(F.thr)+' ms) · Lua mesuré '+fmtMs(f.lua)+' ms'
    + ' · mémoire Lua '+f.heap+' Mo ('+(f.dk >= 0 ? '+' : '')+f.dk+' Mo)'
    + (f.atom ? ' · phase atomique du ramasse-miettes' : '')
    + (f.gc ? ' · le ramasse-miettes a fini un cycle' : '')
    + (f.ply ? ' · '+f.ply+' joueurs' : '')
    + (f.join ? ' · un joueur arrive' : '') + (f.leave ? ' · un joueur part' : '') + '.';
  var h = hintHTML(t);
  if (f.ctx){
    var x = f.ctx;
    h += hintHTML('Autour de cette image (elle et la précédente)'+(x.veh ? ', en véhicule à <b>'+x.kmh+' km/h</b>' : '')+' : '
      + '<b>'+x.ec+'</b> entités créées, <b>'+x.pvs+'</b> entrées en vue, <b>'+x.mdl+'</b> modèles jamais vus (lus sur le disque)'
      + ', <b>'+x.snd+'</b> sons jamais joués · '+x.ents+' entités en tout'
      + (x.ex ? '<br>Modèles : '+x.ex.map(esc).join(', ') : '') + (x.sx ? '<br>Sons : '+x.sx.map(esc).join(', ') : ''));
  }
  if (f.atom){
    var cg = gcCall(f);
    h += hintHTML('Le ramasse-miettes Lua a fait sa phase atomique pendant '+(sv ? 'ce tick' : 'cette image')
      + (cg ? ', au milieu de <b>'+esc(cg.l)+'</b> (ligne marquée GC) : ce temps est surtout celui du ramasse-miettes, pas du code de cet appel.' : ', hors des gros appels Lua listés.')
      + ' Pour l\'écourter : créer moins de Vector / Angle (voir la section du même nom dans l\'onglet Gels).');
  }
  var calls = f.calls||[];
  for (var i=0; i<calls.length; i++){
    var k = calls[i];
    var sub = (k.g ? 'phase atomique du GC pendant cet appel · ' : '')
      + (k.d ? esc(k.d)+' · ' : '')+esc(k.s)+' · '+esc(k.a)+(k.n > 0 ? ' · appelé dans un autre appel (niveau '+k.n+')' : '');
    h += '<div class="row">'
      + badge(k.k)
      + '<div class="info"><b>'+esc(k.l)+'</b><small>'+sub+'</small></div>'
      + barHTML(k.ms, f.ms)
      + '<div class="nums"><b>'+fmtMs(k.ms)+' ms</b><small>'+Math.round(k.ms/Math.max(f.ms,0.001)*100)+' % '+(sv ? 'du tick' : 'de l\'image')+'</small></div>'
      + '</div>';
  }
  if (f.nb > calls.length) h += hintHTML(f.nb+' appels de plus de '+fmtMs(F.bigMs)+' ms dans '+(sv ? 'ce tick' : 'cette image')+' : '
    + (calls.length === 1 ? 'le plus long est listé.' : 'les '+calls.length+' plus longs sont listés.'));
  if (!calls.length) h += hintHTML('Aucun appel Lua de plus de '+fmtMs(F.bigMs)+' ms : le temps est passé hors du Lua mesuré'
    + (f.atom ? ' (phase atomique du ramasse-miettes).'
       : f.gc ? ' (le ramasse-miettes a tourné : piste la plus probable).' : ' (moteur, physique, réseau, ou CPU de l\'hébergeur).'));
  c.innerHTML = h;
}

function renderEvents(c){
  var h = statsHTML();
  h += '<div class="hint"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>'
    + 'Coût total de chaque événement (tous addons + gamemode confondus).</div>';

  var list = DATA.events||[];
  var top = list.length ? list[0].ms : 0;
  for (var i=0; i<list.length; i++){
    var e = list[i];
    h += '<div class="row">'
      + '<div class="rank">'+(i+1)+'</div>'
      + '<div class="info"><b>'+esc(e.name)+'</b><small>'+fmtInt(e.calls)+' appels · pic '+fmtMs(e.max)+' ms</small></div>'
      + '<div class="barwrap"><div class="bar"><i style="width:'+(top>0?Math.max(1,e.ms/top*100):0)+'%"></i></div></div>'
      + '<div class="nums"><b>'+fmtMs(e.ms)+' ms/tick</b><small>'+e.pct+'% du Lua</small></div>'
      + '</div>';
  }
  c.innerHTML = h;
}

function renderNet(c){
  var n = DATA && DATA.net;
  if (!n){
    c.innerHTML = '<div class="hint"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>'
      + 'Ce rapport vient d\'une version précédente du profiler — relance une analyse serveur pour obtenir les données réseau.</div>';
    return;
  }

  var totKbs = 0, totMsg = 0;
  var msgs = n.msgs||[];
  for (var i=0; i<msgs.length; i++){ totKbs += msgs[i].kbs; totMsg += msgs[i].count; }
  var entPct = Math.round(n.entTotal / n.entMax * 100);
  var entCls = entPct > 75 ? 'bad' : (entPct > 50 ? 'warn' : 'ok');

  var h = '<div id="stats" style="grid-template-columns:repeat(4,1fr)">'
    + '<div class="stat"><div class="k">Entités serveur</div><div class="v '+entCls+'">'+fmtInt(n.entTotal)+'<em>/ '+fmtInt(n.entMax)+' ('+entPct+'%)</em></div></div>'
    + '<div class="stat"><div class="k">Débit sortant Lua</div><div class="v">'+totKbs.toFixed(1)+'<em>Ko/s</em></div></div>'
    + '<div class="stat"><div class="k">Messages envoyés</div><div class="v">'+fmtInt(totMsg)+'<em>en '+DATA.meta.dur+'s</em></div></div>'
    + '<div class="stat"><div class="k">Joueurs</div><div class="v">'+DATA.meta.players+'</div></div>'
    + '</div>';
  h += '<div class="hint"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>'
    + 'Trafic net.* mesuré côté Lua (les snapshots moteur — positions, entités — s\'y ajoutent). Ko = octets réellement envoyés (taille × destinataires).</div>';

  h += '<div class="sect">Messages sortants</div>';
  var top = msgs.length ? msgs[0].kb : 0;
  for (var i2=0; i2<msgs.length; i2++){
    var msg = msgs[i2];
    h += '<div class="row">'
      + badge('net')
      + '<div class="info"><b>'+esc(msg.name)+'</b><small>'+esc(msg.addon)+' · '+esc(msg.src)+' · '+fmtInt(msg.count)+' envois</small></div>'
      + '<div class="barwrap"><div class="bar"><i style="width:'+(top>0?Math.max(1,msg.kb/top*100):0)+'%"></i></div></div>'
      + '<div class="nums"><b>'+msg.kbs.toFixed(2)+' Ko/s</b><small>'+fmtInt(msg.kb)+' Ko · moy '+fmtInt(msg.avg)+' o · max '+fmtInt(msg.max)+' o</small></div>'
      + '</div>';
  }
  if (!msgs.length) h += '<div class="hint">Aucun message net.* envoyé pendant la capture.</div>';

  var mi = n.msgsIn||[];
  if (mi.length){
    h += sectHTML('Messages reçus (joueurs → serveur)');
    var topI = mi[0].calls;
    for (var i4=0; i4<mi.length; i4++){
      var r = mi[i4];
      var sub = esc(r.addon)+' · '+esc(r.src)+(r.top ? ' · surtout '+esc(r.top)+' ('+fmtInt(r.topN)+')' : '');
      h += '<div class="row">'
        + badge('net')
        + '<div class="info"><b>'+esc(r.label)+'</b><small>'+sub+'</small></div>'
        + barHTML(r.calls, topI)
        + '<div class="nums"><b>'+fmtInt(r.calls)+' reçus</b><small>'+fmtMs(r.ms)+' ms/tick · '+fmtInt(r.kbIn)+' Ko · max '+fmtMs(r.max)+' ms</small></div>'
        + '</div>';
    }
  }

  h += '<div class="sect">Entités par classe</div>';
  var cls = n.classes||[];
  var topC = cls.length ? cls[0].n : 0;
  for (var i3=0; i3<cls.length; i3++){
    var cl = cls[i3];
    h += '<div class="row">'
      + '<div class="rank">'+(i3+1)+'</div>'
      + '<div class="info"><b>'+esc(cl.name)+'</b></div>'
      + '<div class="barwrap"><div class="bar"><i style="width:'+(topC>0?Math.max(1,cl.n/topC*100):0)+'%"></i></div></div>'
      + '<div class="nums"><b>'+fmtInt(cl.n)+'</b><small>entités</small></div>'
      + '</div>';
  }

  var ch = n.churn||[];
  if (ch.length){
    h += sectHTML('Entités créées / supprimées pendant la capture');
    var topH = ch[0].add + ch[0].del;
    for (var i5=0; i5<ch.length; i5++){
      var q = ch[i5];
      h += '<div class="row">'
        + '<div class="rank">'+(i5+1)+'</div>'
        + '<div class="info"><b>'+esc(q.name)+'</b></div>'
        + barHTML(q.add + q.del, topH)
        + '<div class="nums"><b>+'+fmtInt(q.add)+' / −'+fmtInt(q.del)+'</b><small>créées / supprimées</small></div>'
        + '</div>';
    }
  }
  c.innerHTML = h;
}

function clientStatsHTML(){
  var m = CDATA.meta;
  /* luaTop (v2) : temps Lua reel ; luaFrame compte deux fois les hooks imbriques */
  var lua = m.luaTop != null ? m.luaTop : m.luaFrame;
  var fpsCls = m.fps < 40 ? 'bad' : (m.fps < 75 ? 'warn' : 'ok');
  var luaCls = lua > 4 ? 'bad' : (lua > 1.5 ? 'warn' : 'ok');
  return '<div id="stats">'
    + '<div class="stat"><div class="k">FPS moyen</div><div class="v '+fpsCls+'">'+m.fps+'</div></div>'
    + '<div class="stat"><div class="k">Frame moyen</div><div class="v">'+fmtMs(m.msFrame)+'<em>ms</em></div></div>'
    + '<div class="stat"><div class="k">Pire frame</div><div class="v">'+fmtMs(m.frameMax)+'<em>ms</em></div></div>'
    + '<div class="stat"><div class="k">Lua / frame</div><div class="v '+luaCls+'">'+fmtMs(lua)+'<em>ms</em></div></div>'
    + '<div class="stat"><div class="k">Frames</div><div class="v">'+fmtInt(m.frames)+'</div></div>'
    + '<div class="stat"><div class="k">Capture</div><div class="v">'+m.dur+'<em>s</em></div></div>'
    + '</div>';
}

function renderClient(c){
  if (!CDATA){
    c.innerHTML = '<div id="empty">'
      + '<div class="big"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg></div>'
      + '<h2>Analyse ton propre client</h2>'
      + '<p>Le panel se replie pendant la capture : balade-toi sur la map pour exposer le HUD, les armes et les entités affichées. À la fin, le panel se rouvre avec le coût de chaque addon en ms par frame.</p>'
      + '<button id="emptyGoC">Analyser mon client '+fmtDur(state.dur)+'</button>'
      + '</div>';
    var b = $('#emptyGoC');
    if (b) b.onclick = startClientCapture;
    return;
  }

  var h = clientStatsHTML();
  h += '<div class="hint"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>'
    + 'ms/frame = coût Lua CLIENT par image. À 100 FPS, 1 ms/frame ≈ 10% de ton temps de rendu. Clique sur un addon pour le détail.</div>';

  var list = CDATA.addons||[];
  var top = list.length ? list[0].ms : 0;
  for (var i=0; i<list.length; i++){
    var a = list[i];
    h += '<div class="row click" data-csel="'+i+'">'
      + '<div class="rank">'+(i+1)+'</div>'
      + '<div class="info"><b>'+esc(a.name)+'</b><small>'+a.n+' source'+(a.n>1?'s':'')+' · '+fmtInt(a.calls)+' appels</small></div>'
      + '<div class="barwrap"><div class="bar"><i style="width:'+(top>0?Math.max(1,a.ms/top*100):0)+'%"></i></div></div>'
      + '<div class="nums"><b>'+fmtMs(a.ms)+' ms/frame</b><small>'+a.pct+'% du Lua client</small></div>'
      + '<svg class="chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>'
      + '</div>';
  }
  c.innerHTML = h;

  var rows = c.querySelectorAll('.row.click');
  for (var j=0; j<rows.length; j++){
    rows[j].onclick = function(){
      snd('click');
      state.csel = Number(this.getAttribute('data-csel'));
      render(true);
    };
  }
}

function renderClientDetail(c){
  var a = (CDATA.addons||[])[state.csel];
  if (!a){ state.csel = null; renderClient(c); return; }

  var h = '<div class="hint"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="M12 16v-5M12 8h.01"/></svg>'
    + '<b>'+esc(a.name)+'</b>&nbsp;·&nbsp;'+fmtMs(a.ms)+' ms/frame ('+a.pct+'% du Lua client). "max" = la pire frame de la capture.</div>';

  var list = a.entries||[];
  var top = list.length ? list[0].ms : 0;
  for (var i=0; i<list.length; i++){
    var e = list[i];
    var sub = (e.detail ? esc(e.detail)+' · ' : '') + esc(e.src) + extraTxt(e);
    h += '<div class="row">'
      + badge(e.kind)
      + '<div class="info"><b>'+esc(e.label)+'</b><small>'+sub+'</small></div>'
      + '<div class="barwrap"><div class="bar"><i style="width:'+(top>0?Math.max(1,e.ms/top*100):0)+'%"></i></div></div>'
      + '<div class="nums"><b>'+fmtMs(e.ms)+' ms/frame</b><small>'+fmtInt(e.calls)+' appels · moy '+fmtMs(e.avg)+' · max '+fmtMs(e.max)+' ms</small></div>'
      + '</div>';
  }
  c.innerHTML = h;
}

function renderEmpty(c){
  c.innerHTML = '<div id="empty">'
    + '<div class="big"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20a8 8 0 1 0-8-8"/><path d="M12 12l4-4"/></svg></div>'
    + '<h2>Aucune capture pour le moment</h2>'
    + '<p>Lance une analyse : le serveur va chronométrer chaque hook, timer, message réseau et Think d\'entité pendant la durée choisie, puis afficher ici ce que chaque addon coûte en ms par tick.</p>'
    + '<button id="emptyGo">Analyser '+fmtDur(state.dur)+'</button>'
    + '</div>';
  var b = $('#emptyGo');
  if (b) b.onclick = startCapture;
}

function render(anim){
  var c = $('#content');
  var title = $('#tabTitle');
  var sub = $('#tabSub');
  var back = $('#backBtn');

  if (state.fsel && !selFreeze()) state.fsel = null;
  var bDetail = state.sel != null || state.csel != null || state.fsel != null;
  back.className = bDetail ? 'show' : '';
  if (state.mode === 'cl'){
    sub.textContent = CDATA ? ('CLIENT · '+CDATA.meta.stamp) : 'CLIENT';
  } else {
    sub.textContent = DATA ? (DATA.meta.stamp+' · '+DATA.meta.map) : '';
  }

  var tabs = document.querySelectorAll('.tab');
  for (var i=0; i<tabs.length; i++)
    tabs[i].className = 'tab' + (tabs[i].getAttribute('data-view')===state.view && !bDetail ? ' on' : '');

  if (state.view==='freeze'){
    if (state.fsel){ title.textContent = 'Gel à '+fmtT(selFreeze().f.t); renderFreezeDetail(c); }
    else { title.textContent = 'Gels'; renderFreeze(c); }
  }
  else if (state.view==='client'){
    if (state.csel != null && CDATA){ title.textContent = (CDATA.addons[state.csel]||{}).name||''; renderClientDetail(c); }
    else { title.textContent = 'Client'; renderClient(c); }
  }
  else if (!DATA){ title.textContent = 'Profiler'; renderEmpty(c); }
  else if (state.sel != null){ title.textContent = (DATA.addons[state.sel]||{}).name||''; renderDetail(c); }
  else if (state.view==='events'){ title.textContent = 'Événements'; renderEvents(c); }
  else if (state.view==='net'){ title.textContent = 'Réseau'; renderNet(c); }
  else { title.textContent = 'Par addon'; renderAddons(c); }

  if (anim){ c.classList.remove('fadeIn'); void c.offsetWidth; c.classList.add('fadeIn'); }
  c.scrollTop = 0;
}

/* ---------- Capture ---------- */

function startCapture(){
  if (CAP.run) return;
  snd('click');
  try{ gmod.Capture(state.dur); }catch(e){}
}

function startClientCapture(){
  snd('click');
  try{ gmod.CaptureClient(state.dur); }catch(e){}
}

function renderCap(){
  var st = $('#capState');
  st.className = CAP.run ? 'run' : '';
  var R = state.mode === 'cl' ? CDATA : DATA;  /* rapport du mode affiche */
  $('#capTxt').textContent = CAP.run ? ('Capture... '+Math.round(CAP.pct*100)+'%') : (R ? 'Dernière : '+R.meta.stamp : 'En attente');
  $('#capBar').firstElementChild.style.width = Math.round(CAP.pct*100)+'%';
  $('#goBtn').className = CAP.run ? 'busy' : '';
  $('#expBtn').className = R ? '' : 'off';
}

/* SUNSET 30/10/2026 : affiche les onglets / boutons du mode, garde la vue si
   elle existe dans ce mode, sinon prend la premiere vue du mode */
function applyMode(){
  var m = state.mode;
  var els = document.querySelectorAll('#side [data-mode]');
  for (var i=0; i<els.length; i++){
    var el = els[i];
    if (el.className.indexOf('mode') === 0) el.className = 'mode' + (el.getAttribute('data-mode') === m ? ' on' : '');
    else el.style.display = el.getAttribute('data-mode') === m ? '' : 'none';
  }
  if (MODE_VIEWS[m].indexOf(state.view) < 0){ state.view = MODE_VIEWS[m][0]; state.sel = null; state.csel = null; state.fsel = null; }
  if (state.fsel && state.fsel.side !== m) state.fsel = null;
  if (m === 'cl') state.sel = null; else state.csel = null;
}
function setMode(m){
  if (m !== 'sv' && m !== 'cl') return;
  state.mode = m;
  applyMode();
  renderCap();
  render(true);
}

/* ---------- Bridge Lua -> JS ---------- */

window.SPUpdate = function(d){
  DATA = d;
  if (state.sel != null && !(DATA.addons||[])[state.sel]) state.sel = null;
  if (state.fsel && state.fsel.side === 'sv') state.fsel = null;  /* nouveau rapport : autre liste de gels */
  renderCap();
  render(true);
};
window.SPState = function(run, pct){
  CAP.run = !!run; CAP.pct = pct||0;
  renderCap();
};
window.SPClientUpdate = function(d, keep){
  CDATA = d;
  if (!keep){ state.mode = 'cl'; state.view = 'client'; state.sel = null; state.csel = null; state.fsel = null; applyMode(); }
  if (state.csel != null && !(CDATA.addons||[])[state.csel]) state.csel = null;
  renderCap();
  render(true);
};
window.SPClose = function(){ document.body.classList.add('closing'); };
window.SPExported = function(){
  var s = $('#expBtn').querySelector('span');
  s.textContent = 'Enregistré ✓';
  setTimeout(function(){ s.textContent = 'Exporter'; }, 2500);
};

/* ---------- Init ---------- */

(function(){
  var durs = __DURS__;
  if (durs.indexOf(state.dur) < 0) state.dur = durs[Math.min(1, durs.length-1)];
  var d = $('#durs'), h = '';
  for (var i=0; i<durs.length; i++)
    h += '<button class="dur'+(durs[i]===state.dur?' on':'')+'" data-d="'+durs[i]+'">'+fmtDur(durs[i])+'</button>';
  d.innerHTML = h;
  var btns = d.querySelectorAll('.dur');
  for (var j=0; j<btns.length; j++){
    btns[j].onclick = function(){
      snd('hover');
      state.dur = Number(this.getAttribute('data-d'));
      for (var k=0; k<btns.length; k++) btns[k].className = 'dur';
      this.className = 'dur on';
      if (state.mode === 'cl' ? !CDATA : !DATA) render(false);  /* libelle du bouton de l'ecran vide */
    };
  }

  var tabs = document.querySelectorAll('.tab');
  for (var i2=0; i2<tabs.length; i2++){
    tabs[i2].onclick = function(){
      snd('click');
      state.view = this.getAttribute('data-view');
      state.sel = null;
      state.csel = null;
      state.fsel = null;
      render(true);
    };
  }

  var modes = document.querySelectorAll('#mode .mode');
  for (var i3=0; i3<modes.length; i3++){
    modes[i3].onclick = function(){
      var m = this.getAttribute('data-mode');
      if (m === state.mode) return;
      snd('click');
      setMode(m);
    };
  }

  $('#goBtn').onclick = startCapture;
  $('#clientBtn').onclick = startClientCapture;
  $('#memBtn').onclick = function(){ snd('click'); try{ gmod.Memoire(); }catch(e){} };
  $('#entBtn').onclick = function(){ snd('click'); try{ gmod.Entites(); }catch(e){} };
  $('#memClBtn').onclick = function(){ snd('click'); try{ gmod.MemoireJeu(); }catch(e){} };
  $('#fuiteBtn').onclick = function(){ snd('click'); try{ gmod.FuiteJeu(state.dur); }catch(e){} };
  $('#expBtn').onclick = function(){
    var R = state.mode === 'cl' ? CDATA : DATA;  /* seulement le mode affiche */
    if (!R) return;
    snd('click');
    try{
      gmod.Export(state.mode);
    }catch(e){
      /* Preview navigateur : telechargement direct */
      var a = document.createElement('a');
      a.href = 'data:application/json;charset=utf-8,' + encodeURIComponent(JSON.stringify(R));
      a.download = 'sunset_profiler_rapport_' + (state.mode === 'cl' ? 'client' : 'serveur') + '.json';
      document.body.appendChild(a); a.click(); a.remove();
      SPExported();
    }
  };
  $('#backBtn').onclick = function(){ snd('click'); state.sel = null; state.csel = null; state.fsel = null; render(true); };
  $('#closeBtn').onclick = function(){ snd('click'); try{ gmod.Close(); }catch(e){ SPClose(); } };
})();

applyMode();
render(false);
renderCap();

/* En jeu : signaler qu'on est pret. Hors jeu (preview) : donnees de demo. */
try{
  gmod.Ready();
}catch(e){
  window.SPMock && window.SPMock();
}
</script>
</body>
</html>]==]

--------------------------------------------------------------------------

-- Pousse un rapport JSON au JS (chunke pour la limite de QueueJavascript)
local function pushJS(vHTML, sJson, sFunc, sBuf, sArgs)
    if not IsValid(vHTML) then return end

    vHTML:QueueJavascript("window." .. sBuf .. "='';")
    local iChunk = 4096
    local i, n = 1, #sJson
    while i <= n do
        local j = math.min(i + iChunk - 1, n)
        -- Ne coupe pas un caractere UTF-8 en deux (accents, "≥") : recule tant
        -- que l'octet suivant est un octet de suite (0x80-0xBF)
        while j < n and j > i do
            local b = sJson:byte(j + 1)
            if b < 0x80 or b >= 0xC0 then break end
            j = j - 1
        end
        local sPart = sJson:sub(i, j)
            :gsub("\\", "\\\\"):gsub("'", "\\'"):gsub("\r", ""):gsub("\n", "\\n")
        vHTML:QueueJavascript("window." .. sBuf .. "+='" .. sPart .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("window." .. sFunc .. " && " .. sFunc ..
        "(JSON.parse(window." .. sBuf .. ")" .. (sArgs or "") .. ");")
end

function SProf:PushData(sJson)
    -- Version Lua (32 bits, cl_menu_lua.lua) : meme mise a jour, sans JS
    if IsValid(self.vLua) then
        self.vLua:SPUpdate(util.JSONToTable(sJson))
        return
    end
    pushJS(self.vHTML, sJson, "SPUpdate", "__spbuf")
end

-- bKeep = true : met a jour les donnees sans forcer l'ouverture de l'onglet
function SProf:PushClientData(sJson, bKeep)
    if IsValid(self.vLua) then
        self.vLua:SPClientUpdate(util.JSONToTable(sJson), bKeep)
        return
    end
    pushJS(self.vHTML, sJson, "SPClientUpdate", "__spcbuf", bKeep and ",true" or "")
end

-- Capture CLIENT : replie le panel (le joueur doit pouvoir se deplacer),
-- cl_core affiche un mini indicateur HUD, puis on rouvre avec le rapport.
function SProf:StartClientProfiling(nSeconds)
    if SProf.ClientActive then return end

    -- cl_core.lua absent (loader pas a jour / addon partiellement uploade)
    if not SProf.StartClientCapture then
        chat.AddText(Color(255, 177, 85), "[Profiler] ", Color(255, 93, 108),
            "cl_core.lua n'est pas chargé — re-upload le dossier sunseteasy_profiler COMPLET "
            .. "(dont lua/autorun/!!sunseteasy_profiler.lua) puis redémarre et reconnecte-toi.")
        return
    end

    self:CloseMenu()

    SProf.StartClientCapture(nSeconds, function(tReport)
        if not tReport then return end
        SProf.sLastClientReport = util.TableToJSON(tReport)
        SProf.bOpenClientTab = true

        if IsValid(SProf.vHTML) or IsValid(SProf.vLua) then
            SProf:PushClientData(SProf.sLastClientReport, false)
            SProf.bOpenClientTab = nil
        else
            SProf:OpenMenu() -- gmod.Ready poussera le rapport et ouvrira l'onglet
        end
        surface.PlaySound("garrysmod/content_downloaded.wav")
    end)
end

local ACT_OPEN, ACT_SYNC, ACT_START, ACT_CLOSE = 1, 2, 3, 4
local ACT_MEMOIRE = 5 -- recensement memoire du serveur (sv_memoire.lua)

local function sendAct(iAct, iArg)
    net.Start("SProf:Action")
        net.WriteUInt(iAct, 8)
        if iArg then net.WriteUInt(iArg, 16) end
    net.SendToServer()
end

function SProf:OpenMenu()
    if IsValid(self.vFrame) then return end

    -- Client 32 bits (SunsetUI) : le DHTML plein écran épuise la mémoire -> crash.
    -- Même panel en Lua (VGUI) : cl_menu_lua.lua
    if SunsetUI and SunsetUI.UseLua() and self.OpenMenuLua then
        return self:OpenMenuLua()
    end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then SProf:CloseMenu() end
    end
    self.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() SProf:CloseMenu() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tUISounds[sKey] then surface.PlaySound(tUISounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
        sendAct(ACT_SYNC)
        if SProf.sLastClientReport then
            SProf:PushClientData(SProf.sLastClientReport, not SProf.bOpenClientTab)
            SProf.bOpenClientTab = nil
        end
    end)
    local iMaxDur = SProf.Config.MaxDuration or 300
    vHTML:AddFunction("gmod", "Capture", function(nSeconds)
        sendAct(ACT_START, math.Clamp(math.floor(tonumber(nSeconds) or 15), 2, iMaxDur))
    end)
    vHTML:AddFunction("gmod", "CaptureClient", function(nSeconds)
        SProf:StartClientProfiling(math.Clamp(math.floor(tonumber(nSeconds) or 15), 2, iMaxDur))
    end)
    -- Memoire / Entites : le panel se ferme pour laisser voir le chat
    -- (progression et resultat), le rapport JSON s'enregistre tout seul
    vHTML:AddFunction("gmod", "Memoire", function()
        SProf:CloseMenu()
        sendAct(ACT_MEMOIRE)
    end)
    vHTML:AddFunction("gmod", "Entites", function()
        SProf:CloseMenu()
        if SProf.StartEntNet then SProf.StartEntNet(60) end
    end)
    -- Memoire du jeu (fin du fichier) : photo, ou comparaison a N minutes
    -- d'ecart (duree choisie dans le panel). Re-clic pendant un travail : arret.
    vHTML:AddFunction("gmod", "MemoireJeu", function()
        SProf:CloseMenu()
        if SProf.MemoireJeu then SProf.MemoireJeu("photo") end
    end)
    vHTML:AddFunction("gmod", "FuiteJeu", function(nSeconds)
        SProf:CloseMenu()
        if SProf.MemoireJeu then SProf.MemoireJeu("comparer", (tonumber(nSeconds) or 300) / 60) end
    end)
    -- SUNSET 30/10/2026 : le JS envoie le mode affiche ('sv' ou 'cl')
    vHTML:AddFunction("gmod", "Export", function(sMode)
        SProf:ExportReport((sMode == "sv" or sMode == "cl") and sMode or nil)
    end)

    local sDurs = util.TableToJSON(SProf.Config.Durations or { 5, 15, 30, 60 })
    vHTML:SetHTML(sMenuHTML:gsub("__DURS__", function() return sDurs end, 1))
    vHTML:MakePopup()
end

-- Enregistre les rapports (serveur + client) en JSON dans garrysmod/data/
-- SUNSET 30/10/2026 : sMode = "sv" (fichiers serveur seulement), "cl" (fichier
-- client seulement) ou nil (les deux, menu de secours cl_menu_lua.lua)
function SProf:ExportReport(sMode)
    local sSv = sMode ~= "cl" and self.sLastReport or nil
    local sCl = sMode ~= "sv" and self.sLastClientReport or nil
    if not sSv and not sCl then return end

    file.CreateDir("sunset_profiler")
    local sStamp = os.date("%Y-%m-%d_%H-%M-%S")
    local iWrote = 0

    local function writeOne(sSuffix, sJson)
        if not sJson then return end
        local sName = "sunset_profiler/rapport_" .. sSuffix .. "_" .. sStamp .. ".json"
        file.Write(sName, sJson)
        if file.Exists(sName, "DATA") then
            iWrote = iWrote + 1
            chat.AddText(Color(255, 177, 85), "[Profiler] ", color_white,
                "Rapport " .. sSuffix .. " : ", Color(46, 230, 168), "garrysmod/data/" .. sName)
        end
    end

    -- Le rapport serveur est scinde en fichiers : CPU (addons/evenements),
    -- reseau (messages + entites) et gels (journal des ticks lents,
    -- chronologie, ramasse-miettes), pour les differencier facilement
    if sSv then
        local tSv = util.JSONToTable(sSv)
        if tSv then
            writeOne("addons", util.TableToJSON({
                meta = tSv.meta, addons = tSv.addons, events = tSv.events,
            }))
            if tSv.net then
                writeOne("reseau", util.TableToJSON({
                    meta = tSv.meta, net = tSv.net,
                }))
            end
            if tSv.freezes then
                writeOne("gels", util.TableToJSON({
                    meta = tSv.meta, freezes = tSv.freezes,
                }))
            end
            -- Entrees / sorties : requetes SQL, acces aux fichiers, NW vars
            if tSv.sql or tSv.fichiers or tSv.nwvars then
                writeOne("io", util.TableToJSON({
                    meta = tSv.meta, sql = tSv.sql, fichiers = tSv.fichiers, nwvars = tSv.nwvars,
                }))
            end
        else
            writeOne("serveur", sSv)
        end
    end
    writeOne("client", sCl)

    if iWrote > 0 then
        if IsValid(self.vLua) then self.vLua:SPExported() end
        if IsValid(self.vHTML) then
            self.vHTML:QueueJavascript("window.SPExported && SPExported();")
        end
    else
        chat.AddText(Color(255, 177, 85), "[Profiler] ", Color(255, 93, 108),
            "Échec de l'enregistrement du rapport.")
    end
end

function SProf:CloseMenu()
    sendAct(ACT_CLOSE)

    -- Version Lua (32 bits) : fondu du SUI.Menu puis Remove
    local vLua = self.vLua
    if IsValid(vLua) then
        self.vLua = nil
        self.vFrame = nil
        vLua:Close()
        return
    end

    if IsValid(self.vHTML) then
        self.vHTML:QueueJavascript("window.SPClose && SPClose();")
    end
    local vFrame = self.vFrame
    self.vFrame = nil
    self.vHTML = nil
    timer.Simple(0.22, function() if IsValid(vFrame) then vFrame:Remove() end end)
end

--------------------------------------------------------------------------
-- Reseau
--------------------------------------------------------------------------

net.Receive("SProf:Open", function()
    SProf:OpenMenu()
end)

net.Receive("SProf:State", function()
    local bRun = net.ReadBool()
    local nPct = net.ReadFloat()
    if IsValid(SProf.vLua) then
        SProf.vLua:SPState(bRun, nPct)
    end
    if IsValid(SProf.vHTML) then
        SProf.vHTML:QueueJavascript(("window.SPState && SPState(%s,%f);")
            :format(bRun and "true" or "false", nPct))
    end
end)

-- Rapport compresse, potentiellement en plusieurs chunks
local tParts, iExpected = {}, 0

net.Receive("SProf:Report", function()
    local iPart = net.ReadUInt(16)
    local iTotal = net.ReadUInt(16)
    local iLen = net.ReadUInt(32)
    local sData = net.ReadData(iLen)

    if iPart == 1 then tParts = {} end
    iExpected = iTotal
    tParts[iPart] = sData

    for i = 1, iExpected do
        if not tParts[i] then return end
    end

    local sJson = util.Decompress(table.concat(tParts))
    tParts = {}
    if not sJson then return end

    SProf.sLastReport = sJson
    if IsValid(SProf.vHTML) or IsValid(SProf.vLua) then
        SProf:PushData(sJson)
    end
end)

concommand.Add(SProf.Config.OpenCommand or "sunset_profiler", function()
    sendAct(ACT_OPEN)
end)

--------------------------------------------------------------------------
--------------------------------------------------------------------------
-- COEUR CLIENT (ex-cl_core.lua, fusionne ici : un lua refresh suffit,
-- pas besoin d'un restart pour un nouveau fichier).
--
-- Memes techniques que sv_core, adaptees au client : mesure le cout Lua
-- CLIENT par frame (hooks HUD/rendu, fonctions GAMEMODE, timers,
-- net.Receive, et les fonctions que le moteur appelle sur les entites et
-- les armes : Draw, Think, RenderOverride, DrawWorldModel...) pendant une
-- capture, agrege par addon. Rapport construit localement, aucun
-- aller-retour reseau.
--
-- SUNSET PERF 26/10/2026 - journal des gels : chaque image est chronometree ;
-- une image plus longue que SeuilImageLenteMs est gardee avec son temps
-- Lua, ses appels de plus de GrosAppelMs, la memoire Lua et le passage du
-- ramasse-miettes. En plus : 1 % low / 0,1 % low, repartition des images,
-- chronologie seconde par seconde, memoire allouee par fonction.
-- SUNSET PERF 27/10/2026 : phases atomiques du ramasse-miettes reperees
-- (le gel du GC qui ne se decoupe pas, voir GCW).
--
-- Pendant la capture le panel est replie : un petit indicateur HUD en bas
-- de l'ecran affiche la progression, le joueur se deplace librement.
--
-- Les timers clients sont wrappes en permanence des le chargement (ce
-- fichier est inclus par le !!autorun, avant les autres addons) mais ne
-- mesurent que pendant une capture : cout nul le reste du temps.
--------------------------------------------------------------------------
--------------------------------------------------------------------------

-- Lua refresh pendant une capture client : SProf.StopClientCapture est encore
-- celui de la version chargee avant, lie a ses variables locales. On l'appelle
-- pour qu'il retire son instrumentation (sinon hook.Add / net.Receive
-- resteraient detournes jusqu'a la reconnexion).
if SProf.ClientActive and isfunction(SProf.StopClientCapture) then
    local bOk, sErr = pcall(SProf.StopClientCapture)
    if not bOk then ErrorNoHalt("[SProf] Arret de la capture client avant refresh : " .. tostring(sErr) .. "\n") end
end
SProf.ClientActive = false

local Session    = nil  -- session en cours (voir SProf.StartClientCapture)
local CurEntries = nil  -- [key] = {kind,label,detail,src,addon,total,count,max,...}
local DoneCb     = nil
local cg = collectgarbage

--------------------------------------------------------------------------
-- Attribution d'une fonction a un addon (copie client de sv_core)
--------------------------------------------------------------------------

local function addonFromSource(src)
    if not src or src == "" or src == "[C]" then return "moteur (C)" end
    src = src:gsub("\\", "/")

    local addon = src:match("addons/([^/]+)/")
    if addon then return addon end

    if src:find("gamemodes/darkrp", 1, true) then return "darkrp (gamemode)" end
    local gm = src:match("gamemodes/([^/]+)/")
    if gm then return gm .. " (gamemode)" end

    if src:find("lua/includes/", 1, true) or src:match("^includes/") then
        return "gmod (base)"
    end

    local top = src:match("^lua/([^/]+)/") or src:match("^([^/]+)/")
    if top then return "workshop? " .. top end
    return "inconnu"
end

local function trimSource(src)
    src = (src or ""):gsub("\\", "/")
    return src:match("addons/[^/]+/lua/(.+)$") or src
end

local function sanitize(s)
    s = tostring(s or "")
    s = s:gsub("\226\128[\168-\175]", ""):gsub("\226\129[\166-\169]", "")
    s = s:gsub("%c", "")
    return s
end

local infoCache = setmetatable({}, { __mode = "k" })

local function fnInfo(fn)
    local i = infoCache[fn]
    if i then return i end

    local d = debug.getinfo(fn, "S")
    local src = sanitize(d and d.short_src or "[C]")
    local line = d and d.linedefined or 0

    i = {
        addon = addonFromSource(src),
        disp  = trimSource(src) .. (line > 0 and (":" .. line) or ""),
    }
    infoCache[fn] = i
    return i
end

--------------------------------------------------------------------------
-- Enregistrement d'une mesure
--------------------------------------------------------------------------

local function getEntry(key, kind, label, detail, info)
    local e = CurEntries[key]
    if not e then
        e = {
            kind = kind, label = label, detail = detail or "",
            src = info and info.disp or "", addon = info and info.addon or "inconnu",
            total = 0, count = 0, max = 0,
            n5 = 0, n20 = 0,       -- appels de plus de 5 ms / de plus de 20 ms
            alloc = 0, gcIn = 0,   -- Ko alloues / appels pendant lesquels le GC a libere
        }
        CurEntries[key] = e
    end
    return e
end

-- Etat de la mesure en cours (remis a zero a chaque image)
local Depth   = 0      -- appels mesures imbriques en cours
local LuaTop  = 0      -- temps Lua des appels de premier niveau depuis la derniere image
local BigN    = 0      -- gros appels notes depuis la derniere image
local BigLost = 0      -- gros appels au-dela de BIG_MAX (non detailles)
local BigE, BigT, BigD = {}, {}, {}
local BIG_MAX = 64
local BIG     = 0.001  -- SProf.Config.GrosAppelMs
local Alloc   = true   -- SProf.Config.MesureAllocations
local IV_MAX  = 200000 -- images gardees pour les percentiles (~10 min a 330 FPS)

-- Phase atomique du ramasse-miettes (copie client de sv_core) : LuaJIT ne
-- vide les tables a valeurs faibles QUE pendant cette etape qui ne se decoupe
-- pas ; l'objet garde dans GCW disparait exactement a ce moment-la.
local GCW      = setmetatable({}, { __mode = "v" })
local AtomSeen = false  -- phase atomique vue depuis la derniere image
local AtomLvl  = -1     -- niveau de l'appel mesure qui la contient (0 = hors appel mesure)
local AtomE, AtomDt = nil, 0  -- cet appel et sa duree, une fois termine

local function account(e, dt)
    e.total = e.total + dt
    e.count = e.count + 1
    if dt > e.max then e.max = dt end
    if dt >= BIG then
        if dt >= 0.005 then
            e.n5 = e.n5 + 1
            if dt >= 0.02 then e.n20 = e.n20 + 1 end
        end
        if BigN < BIG_MAX then
            BigN = BigN + 1
            BigE[BigN], BigT[BigN], BigD[BigN] = e, dt, Depth
        else
            BigLost = BigLost + 1
        end
    end
    if Depth <= 0 then
        Depth = 0
        LuaTop = LuaTop + dt
    end
end

local function done(e, t0, k0, ...)
    local dt = SysTime() - t0
    if not AtomSeen and GCW[1] == nil then AtomSeen, AtomLvl = true, Depth end
    if AtomLvl == Depth then AtomE, AtomDt, AtomLvl = e, dt, -1 end
    Depth = Depth - 1
    account(e, dt)
    if k0 then
        local da = cg("count") - k0
        if da > 0 then
            e.alloc = e.alloc + da
        elseif da < 0 then
            e.gcIn = e.gcIn + 1
        end
    end
    return ...
end

-- Appelle fn(...) en le chronometrant dans l'entree e (renvoie tous ses retours).
-- Si fn plante, Depth reste incremente : il est remis a zero a l'image suivante.
-- Phase atomique vue au debut d'un appel : elle a eu lieu dans le code de
-- l'appel parent (niveau Depth), hors de ses sous-appels mesures.
local function measure(e, fn, ...)
    if not AtomSeen and GCW[1] == nil then AtomSeen, AtomLvl = true, Depth end
    Depth = Depth + 1
    local k0 = Alloc and cg("count") or nil
    local t0 = SysTime()
    return done(e, t0, k0, fn(...))
end

-- Mesure faite APRES coup (wrappers de timers poses par une version
-- precedente de ce fichier, voir plus bas) : memes compteurs, sans
-- imbrication ni allocations
function SProf.RecordCl(key, kind, label, detail, info, dt)
    if not CurEntries then return end
    account(getEntry(key, kind, label, detail, info), dt)
end

--------------------------------------------------------------------------
-- Timers clients : wrappes en permanence, mesure uniquement si capture.
-- Garde anti double-wrap : en cas de lua refresh de ce fichier, on ne
-- re-wrappe pas les fonctions deja wrappees.
--------------------------------------------------------------------------

if not SProf._ClTimersWrapped and not SProf._ClTimerOrig then
    SProf._ClTimerOrig = { Create = timer.Create, Simple = timer.Simple, Adjust = timer.Adjust }
end
local tTimerOrig = SProf._ClTimerOrig or {}
local timer_Create = tTimerOrig.Create or timer.Create
local timer_Simple = tTimerOrig.Simple or timer.Simple
local timer_Adjust = tTimerOrig.Adjust or timer.Adjust

local tKeyCache = setmetatable({}, { __mode = "k" })

-- Appele par les wrappers permanents, cherche dans SProf a chaque appel :
-- un lua refresh met donc a jour la mesure des timers deja crees.
function SProf.MeasureTimerCl(label, fn, ...)
    if not CurEntries then return fn(...) end
    local info = fnInfo(fn)
    local key = tKeyCache[fn]
    if not key then
        key = "t|" .. label .. "|" .. info.disp
        tKeyCache[fn] = key
    end
    return measure(getEntry(key, "timer", label, "", info), fn, ...)
end

if not SProf._ClTimersWrapped then
    SProf._ClTimersWrapped = true

    -- SUNSET PERF 24/09/2026 : fnInfo calcule seulement a la 1re execution
    -- pendant une capture (plus a la creation de chaque timer).
    local function wrapTimerFn(label, fn)
        return function(...)
            if not SProf.ClientActive then return fn(...) end
            return SProf.MeasureTimerCl(label, fn, ...)
        end
    end

    function timer.Create(name, delay, reps, fn)
        if isfunction(fn) then fn = wrapTimerFn(tostring(name), fn) end
        return timer_Create(name, delay, reps, fn)
    end

    function timer.Simple(delay, fn)
        if isfunction(fn) then fn = wrapTimerFn("timer.Simple", fn) end
        return timer_Simple(delay, fn)
    end

    function timer.Adjust(name, delay, reps, fn)
        if isfunction(fn) then fn = wrapTimerFn(tostring(name), fn) end
        return timer_Adjust(name, delay, reps, fn)
    end
end

-- Lua refresh depuis une version precedente : ses wrappers de timers (deja
-- poses sur tous les timers existants) appellent la fonction locale "record"
-- de l'ancien fichier, qui ne voit plus aucune capture. Cette fonction est une
-- seule variable partagee par tous les anciens wrappers : on la redirige vers
-- SProf.RecordCl, et les timers sont mesures tout de suite, sans reconnexion.
if not SProf._ClTimerOrig and isfunction(debug.getupvalue) and isfunction(debug.setupvalue) then
    pcall(function()
        local function findUp(fn, sName)
            for i = 1, 200 do
                local sN, v = debug.getupvalue(fn, i)
                if sN == nil then return end
                if sN == sName then return i, v end
            end
        end
        local _, fnWrap = findUp(timer.Create, "wrapTimerFn")
        local iRec = isfunction(fnWrap) and findUp(fnWrap, "record")
        if iRec then
            debug.setupvalue(fnWrap, iRec, function(...) return SProf.RecordCl(...) end)
        end
    end)
end

--------------------------------------------------------------------------
-- Instrumentation de session (posee au Start, retiree au Stop)
--------------------------------------------------------------------------

local origHookAdd
local wrappedHooks = {}
local savedNetCl   = {}
local origNetRecv  = nil
local wrappedGM    = {}
local wrappedEnts  = {}  -- [ent] = { {tbl=, m=, orig=, wrap=, own=} } ou false

-- [wrapper] = fonction d'origine (cles faibles) : un addon qui re-enregistre en
-- cours de capture une fonction deja enveloppee la recupere telle quelle, sans
-- deuxieme couche. Les wrappers passent la main si la capture est finie.
local WrapOrig = setmetatable({}, { __mode = "k" })

local function unwrap(fn)
    return WrapOrig[fn] or fn
end

local function makeHookWrap(event, id, fn)
    fn = unwrap(fn)
    local info = fnInfo(fn)
    local idl
    if isstring(id) then
        idl = id
    elseif IsValid(id) and id.GetClass then
        idl = "<" .. id:GetClass() .. ">"
    else
        idl = "<objet>"
    end

    local entry = getEntry("h|" .. event .. "|" .. idl .. "|" .. info.disp,
        "hook", event, idl, info)

    local wrap = function(...)
        if not SProf.ClientActive then return fn(...) end
        return measure(entry, fn, ...)
    end
    WrapOrig[wrap] = fn
    return wrap, fn
end

local function isOwnHook(id)
    return isstring(id) and id:sub(1, 5) == "SProf"
end

-- Hooks jamais mesures (SProf.Config.NoWrap, voir sh_config.lua)
local function noWrap(event, id)
    local t = SProf.Config.NoWrap
    return istable(t) and istable(t[event]) and t[event][id] == true
end

-- hook.Add refuse un objet NULL comme identifiant
local function okHookId(id)
    return isstring(id) or IsValid(id)
end

-- Ramasse-miettes : un objet sentinelle sans reference est detruit au cycle
-- suivant, son __gc note la fin du cycle et en arme un nouveau.
local function armGC(s)
    if not s.gcOk then return end
    local p = newproxy(true)
    getmetatable(p).__gc = function()
        if Session ~= s then return end
        s.gcCycles = s.gcCycles + 1
        s.gcFlag = true
        s.sec.gc = s.sec.gc + 1
        armGC(s)
    end
end

-- Une phase atomique du ramasse-miettes : son image, l'appel pendant lequel
-- elle a eu lieu, et la memoire Lua a ce moment (le sommet du cycle)
local ATOM_MAX = 300

local function recordAtom(s, now, fd, kb)
    s.atomN = s.atomN + 1
    s.atomSum = s.atomSum + fd
    if fd > s.atomMax then s.atomMax = fd end
    s.sec.atom = s.sec.atom + 1
    local fHeap = math.max(s.lastKb, kb) / 1024
    if fHeap > s.atomHeap then s.atomHeap = fHeap end
    if #s.atoms >= ATOM_MAX then return end

    local e = AtomE
    s.atoms[#s.atoms + 1] = {
        t = math.Round(now - s.t0, 1), ms = math.Round(fd * 1000, 1),
        heap = math.Round(fHeap, 1),
        l = e and sanitize(e.label) or nil, d = e and sanitize(e.detail) or nil,
        a = e and sanitize(e.addon) or nil, k = e and e.kind or nil,
        cms = e and math.Round(AtomDt * 1000, 2) or nil,
    }
end

-- SUNSET PERF 30/10/2026 : contexte moteur des images lentes. Un gel sans gros appel Lua (en roulant :
-- 170 a 190 ms d'image pour 6 a 9 ms de Lua le 30/10) vient du moteur, que le profileur ne mesure pas.
-- On note ce qui se passe autour : entites creees, entites entrees dans la zone du joueur (PVS),
-- modeles et sons JAMAIS vus depuis la connexion (chargement depuis le disque a la 1re apparition),
-- vehicule et vitesse. Compte sur l'intervalle de l'image lente ET le precedent : un modele charge a
-- la creation de l'entite (reseau) est dessine pour la 1re fois a l'image suivante.
-- Modeles / sons deja vus : suivis en permanence (une recherche dans une table par entite creee ou
-- son joue, rien d'autre), pour savoir ce qui est vraiment nouveau pendant une capture.
local tModelesVus, tSonsVus = {}, {}
local function nouveauCtx() return { ec = 0, pvs = 0, mdl = 0, snd = 0, ex = {}, sx = {} } end
local CtxCur, CtxPrev = nouveauCtx(), nouveauCtx()

local function ctxModele(e)
    if Session then CtxCur.ec = CtxCur.ec + 1 end
    local m = e.GetModel and e:GetModel()
    if not isstring(m) or m == "" or tModelesVus[m] then return end
    tModelesVus[m] = true
    if Session then
        CtxCur.mdl = CtxCur.mdl + 1
        if #CtxCur.ex < 4 then CtxCur.ex[#CtxCur.ex + 1] = m end
    end
end
hook.Add("OnEntityCreated", "SProfCtxModeles", ctxModele)
local function ctxModelesExistants()
    for _, e in ipairs(ents.GetAll()) do
        local m = e:GetModel()
        if isstring(m) and m ~= "" then tModelesVus[m] = true end
    end
end
hook.Add("InitPostEntity", "SProfCtxModeles", ctxModelesExistants)
if IsValid(LocalPlayer()) then ctxModelesExistants() end -- rechargement du fichier en jeu

hook.Add("EntityEmitSound", "SProfCtxSons", function(t)
    local sNom = t.OriginalSoundName or t.SoundName
    if not isstring(sNom) or tSonsVus[sNom] then return end
    tSonsVus[sNom] = true
    if Session then
        CtxCur.snd = CtxCur.snd + 1
        if #CtxCur.sx < 3 then CtxCur.sx[#CtxCur.sx + 1] = sNom end
    end
end)

local function ctxPVS(e, bTransmet)
    if bTransmet and Session then CtxCur.pvs = CtxCur.pvs + 1 end
end

-- fin d'intervalle (onFrame) : l'intervalle courant devient le precedent
local function ctxTourne()
    local c = CtxPrev
    c.ec, c.pvs, c.mdl, c.snd = 0, 0, 0, 0
    for i = #c.ex, 1, -1 do c.ex[i] = nil end
    for i = #c.sx, 1, -1 do c.sx[i] = nil end
    CtxPrev, CtxCur = CtxCur, c
end

local function ctxImage()
    local a, b = CtxCur, CtxPrev
    local r = { ec = a.ec + b.ec, pvs = a.pvs + b.pvs, mdl = a.mdl + b.mdl, snd = a.snd + b.snd }
    local ex, sx = {}, {}
    for _, m in ipairs(b.ex) do if #ex < 4 then ex[#ex + 1] = sanitize(m) end end
    for _, m in ipairs(a.ex) do if #ex < 4 then ex[#ex + 1] = sanitize(m) end end
    for _, m in ipairs(b.sx) do if #sx < 3 then sx[#sx + 1] = sanitize(m) end end
    for _, m in ipairs(a.sx) do if #sx < 3 then sx[#sx + 1] = sanitize(m) end end
    if #ex > 0 then r.ex = ex end
    if #sx > 0 then r.sx = sx end
    r.ents = ents.GetCount()
    local lp = LocalPlayer()
    if IsValid(lp) then
        local v = lp:InVehicle() and lp:GetVehicle()
        if IsValid(v) then
            -- siege SVMod / Glide parente au vehicule : la vitesse est celle du vehicule
            local eRoule = IsValid(v:GetParent()) and v:GetParent() or v
            r.veh = true
            r.kmh = math.Round(eRoule:GetVelocity():Length() * 0.06858) -- unites/s -> km/h (1 u = 1,905 cm)
        end
    end
    return r
end

-- Une image lente : garde son detail (les MaxGels pires de la capture)
local function recordSlow(s, now, fd, kb, dk, bAtom)
    local idx = {}
    for i = 1, BigN do idx[i] = i end
    table.sort(idx, function(a, b) return BigT[a] > BigT[b] end)

    local calls = {}
    for j = 1, math.min(#idx, 8) do
        local i = idx[j]
        local e = BigE[i]
        calls[j] = {
            k = e.kind, l = sanitize(e.label), d = sanitize(e.detail),
            s = e.src, a = sanitize(e.addon),
            ms = math.Round(BigT[i] * 1000, 2), n = BigD[i],
            -- la phase atomique du GC a eu lieu pendant cet appel
            g = (bAtom and e == AtomE and BigT[i] == AtomDt) or nil,
        }
    end

    local r = {
        t = math.Round(now - s.t0, 2), ms = math.Round(fd * 1000, 1),
        lua = math.Round(LuaTop * 1000, 1), nb = BigN + BigLost,
        heap = math.Round(kb / 1024, 1), dk = math.Round(dk / 1024, 2),
        gc = s.gcFlag, atom = bAtom or nil, calls = calls,
        ctx = ctxImage(), -- SUNSET PERF 30/10/2026 : contexte moteur (voir ctxImage)
    }

    local list = s.slow
    if #list < s.maxSlow then
        list[#list + 1] = r
        return
    end
    local iMin, fMin = 1, list[1].ms
    for i = 2, #list do
        if list[i].ms < fMin then iMin, fMin = i, list[i].ms end
    end
    if r.ms > fMin then list[iMin] = r end
end

-- Chronologie : une ligne par seconde (colonnes : voir tlCols du rapport)
local function pushSecond(s, now, kb)
    local sec = s.sec
    s.tl[#s.tl + 1] = {
        math.Round(now - s.t0),
        math.Round(sec.max * 1000, 1),
        sec.n > 0 and math.Round(sec.lua / sec.n * 1000, 2) or 0,
        sec.slow,
        math.Round(kb / 1024, 1),
        sec.n,
        sec.gc,
        sec.atom,
    }
    sec.max, sec.lua, sec.n, sec.slow, sec.gc, sec.atom = 0, 0, 0, 0, 0, 0
end

local function onFrame()
    local s = Session
    if not s then return end
    local now = SysTime()
    local kb = cg("count")
    s.frames = s.frames + 1
    local bAtom = AtomSeen or GCW[1] == nil

    if s.lastFrame then
        local fd = now - s.lastFrame
        s.frameSum = s.frameSum + fd
        s.frameN = s.frameN + 1
        if fd > s.frameMax then s.frameMax = fd end

        if s.ivN < IV_MAX then
            local n = s.ivN + 1
            s.ivN = n
            s.iv[n], s.lt[n] = fd, LuaTop
        end

        local dk = kb - s.lastKb
        if dk < 0 then s.freed = s.freed - dk end

        local sec = s.sec
        sec.n = sec.n + 1
        sec.lua = sec.lua + LuaTop
        if fd > sec.max then sec.max = fd end

        if bAtom then recordAtom(s, now, fd, kb) end
        if fd >= s.slowThr then
            s.slowN = s.slowN + 1
            sec.slow = sec.slow + 1
            recordSlow(s, now, fd, kb, dk, bAtom)
        end
    end

    -- Nouvelle sentinelle : elle disparaitra a la prochaine phase atomique
    if bAtom then GCW[1] = {} end
    AtomSeen, AtomLvl, AtomE, AtomDt = false, -1, nil, 0

    s.lastKb = kb
    s.lastFrame = now
    LuaTop, Depth, BigN, BigLost = 0, 0, 0, 0
    s.gcFlag = false
    ctxTourne()

    if now >= s.nextSec then
        s.nextSec = now + 1
        pushSecond(s, now, kb)
    end
end

local function attachHooks()
    local snap = {}
    for event, tbl in pairs(hook.GetTable()) do
        for id, fn in pairs(tbl) do
            if isfunction(fn) and not isOwnHook(id) and okHookId(id) and not noWrap(event, id) then
                snap[#snap + 1] = { event, id, fn }
            end
        end
    end

    for _, h in ipairs(snap) do
        local wrap, orig = makeHookWrap(h[1], h[2], h[3])
        wrappedHooks[#wrappedHooks + 1] = { event = h[1], id = h[2], orig = orig, wrap = wrap }
        origHookAdd(h[1], h[2], wrap)
    end

    hook.Add = function(event, id, fn, ...)
        if SProf.ClientActive and isfunction(fn) and isstring(event) and not isOwnHook(id) and not noWrap(event, id) then
            local wrap, orig = makeHookWrap(event, id, fn)
            wrappedHooks[#wrappedHooks + 1] = { event = event, id = id, orig = orig, wrap = wrap }
            return origHookAdd(event, id, wrap, ...)
        end
        return origHookAdd(event, id, unwrap(fn), ...)
    end

    -- Comptage des frames + duree entre frames (Think client = 1x par frame)
    origHookAdd("Think", "SProfFrameCount", onFrame)
    origHookAdd("NotifyShouldTransmit", "SProfCtxPVS", ctxPVS) -- SUNSET PERF 30/10/2026 : contexte moteur
    ctxTourne() ctxTourne()
end

local function detachHooks()
    hook.Remove("Think", "SProfFrameCount")
    hook.Remove("NotifyShouldTransmit", "SProfCtxPVS")
    if not origHookAdd then return end
    hook.Add = origHookAdd

    local tbl = hook.GetTable()
    for _, h in ipairs(wrappedHooks) do
        local cur = tbl[h.event]
        if cur and cur[h.id] == h.wrap and okHookId(h.id) then
            origHookAdd(h.event, h.id, h.orig)
        end
    end
    wrappedHooks = {}
end

local function attachGamemode()
    local gm = (gmod and gmod.GetGamemode and gmod.GetGamemode()) or GAMEMODE
    if not istable(gm) then return end

    wrappedGM = {}
    for name, fn0 in pairs(gm) do
        if isstring(name) and isfunction(fn0) then
            local fn = unwrap(fn0)
            local info = fnInfo(fn)
            local entry = getEntry("g|" .. name, "gm", name, "GAMEMODE:" .. name, info)
            local wrap = function(...)
                if not SProf.ClientActive then return fn(...) end
                return measure(entry, fn, ...)
            end
            WrapOrig[wrap] = fn
            wrappedGM[name] = { gm = gm, orig = fn, wrap = wrap }
            gm[name] = wrap
        end
    end
end

local function detachGamemode()
    for name, t in pairs(wrappedGM) do
        if t.gm[name] == t.wrap then t.gm[name] = t.orig end
    end
    wrappedGM = {}
end

local function attachNetRecv()
    origNetRecv = net.Receive

    local function wrapNet(name, fn)
        fn = unwrap(fn)
        local info = fnInfo(fn)
        local entry = getEntry("n|" .. name, "net", name, "", info)
        entry.bytes = entry.bytes or 0   -- bits recus
        local wrap = function(len, ply)
            if not SProf.ClientActive then return fn(len, ply) end
            entry.bytes = entry.bytes + (tonumber(len) or 0)
            return measure(entry, fn, len, ply)
        end
        WrapOrig[wrap] = fn
        savedNetCl[name] = { orig = fn, wrap = wrap }
        return wrap
    end

    for name, fn in pairs(net.Receivers) do
        if isfunction(fn) then
            net.Receivers[name] = wrapNet(name, fn)
        end
    end

    net.Receive = function(name, fn)
        if SProf.ClientActive and isfunction(fn) then
            return origNetRecv(name, wrapNet(tostring(name):lower(), fn))
        end
        return origNetRecv(name, unwrap(fn))
    end
end

local function detachNetRecv()
    if not origNetRecv then return end
    net.Receive = origNetRecv
    for name, t in pairs(savedNetCl) do
        if net.Receivers[name] == t.wrap then
            net.Receivers[name] = t.orig
        end
    end
    savedNetCl = {}
end

-- Fonctions appelees directement par le moteur sur les entites et les armes.
-- Think et RenderOverride : sur toute entite qui en a un ; le reste : entites
-- scriptees et armes seulement.
local ENT_METHODS = {
    "Think", "RenderOverride", "Draw", "DrawTranslucent",
    "DrawWorldModel", "DrawWorldModelTranslucent", "ViewModelDrawn",
    "PreDrawViewModel", "PostDrawViewModel", "DrawHUD",
}

local function wrapEntity(ent)
    if not IsValid(ent) or wrappedEnts[ent] ~= nil then return end
    local tbl = ent:GetTable()
    if not istable(tbl) then wrappedEnts[ent] = false return end

    local bScripted = ent:IsScripted()
    local class = ent:GetClass()
    local tList = false

    for _, m in ipairs(ENT_METHODS) do
        -- tbl[m] et pas ent[m] : ne ramasse pas les fonctions C du metatable
        -- Entity, seulement celles de la classe Lua ou de l'instance
        local fn = (m == "Think" or m == "RenderOverride" or bScripted) and tbl[m] or nil
        if isfunction(fn) then
            local info = fnInfo(fn)
            local entry = getEntry("e|" .. class .. "|" .. m, "ent", class, m, info)
            local wrap = function(self, ...)
                if not SProf.ClientActive then return fn(self, ...) end
                return measure(entry, fn, self, ...)
            end
            tList = tList or {}
            tList[#tList + 1] = { tbl = tbl, m = m, orig = fn, wrap = wrap, own = rawget(tbl, m) ~= nil }
            tbl[m] = wrap
        end
    end
    wrappedEnts[ent] = tList
end

local function attachEnts()
    for _, ent in ipairs(ents.GetAll()) do
        wrapEntity(ent)
    end
    -- Entites qui apparaissent pendant la capture (via l'original : notre
    -- propre hook ne doit pas etre wrappe ni mesure)
    origHookAdd("OnEntityCreated", "SProfEntWrap", function(ent)
        timer_Simple(0, function()
            if SProf.ClientActive then wrapEntity(ent) end
        end)
    end)
end

local function detachEnts()
    hook.Remove("OnEntityCreated", "SProfEntWrap")
    for ent, tList in pairs(wrappedEnts) do
        if tList and IsValid(ent) then
            for _, w in ipairs(tList) do
                -- Ne restaure que si notre wrapper est toujours en place
                if rawget(w.tbl, w.m) == w.wrap then
                    w.tbl[w.m] = w.own and w.orig or nil
                end
            end
        end
    end
    wrappedEnts = {}
end

--------------------------------------------------------------------------
-- Indicateur HUD pendant la capture (le panel est ferme, le joueur bouge)
--------------------------------------------------------------------------

local COL_BG  = Color(10, 13, 28, 235)
local COL_BAR = Color(255, 122, 72, 255)
local COL_TXT = Color(238, 240, 255, 255)
local COL_MUT = Color(154, 160, 195, 255)

local function attachHUD()
    origHookAdd("HUDPaint", "SProfClientHUD", function()
        local s = Session
        if not s then return end

        local frac = math.Clamp((SysTime() - s.t0) / s.duration, 0, 1)
        local w, h = 340, 46
        local x = (ScrW() - w) / 2
        local y = ScrH() - h - 18

        draw.RoundedBox(8, x, y, w, h, COL_BG)
        draw.SimpleText("PROFILER CLIENT — " .. math.Round(frac * 100) .. "%",
            "DermaDefaultBold", x + 12, y + 8, COL_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Déplace-toi sur la map pour exposer un max de code",
            "DermaDefault", x + 12, y + 22, COL_MUT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        surface.SetDrawColor(255, 255, 255, 18)
        surface.DrawRect(x + 12, y + h - 8, w - 24, 4)
        surface.SetDrawColor(COL_BAR)
        surface.DrawRect(x + 12, y + h - 8, math.floor((w - 24) * frac), 4)
    end)
end

local function detachHUD()
    hook.Remove("HUDPaint", "SProfClientHUD")
end

--------------------------------------------------------------------------
-- Sessions client
--------------------------------------------------------------------------

function SProf.StartClientCapture(duration, doneCb)
    if SProf.ClientActive then return false end
    local cfg = SProf.Config

    duration = math.Clamp(tonumber(duration) or 15, 2, cfg.MaxDuration or 300)
    DoneCb = doneCb

    Alloc = cfg.MesureAllocations ~= false
    BIG = (cfg.GrosAppelMs or 1) / 1000
    Depth, LuaTop, BigN, BigLost = 0, 0, 0, 0

    CurEntries = {}
    local t0 = SysTime()
    local kb = cg("count")
    Session = {
        t0 = t0, duration = duration,
        frames = 0, frameSum = 0, frameN = 0, frameMax = 0,

        -- Journal des gels
        iv = {}, lt = {}, ivN = 0,      -- duree de chaque image / son temps Lua (s)
        slowThr = (cfg.SeuilImageLenteMs or 50) / 1000,
        slowN = 0, slow = {}, maxSlow = cfg.MaxGels or 120,
        heap0 = kb, lastKb = kb, freed = 0,
        gcOk = isfunction(newproxy), gcCycles = 0, gcFlag = false,
        atomN = 0, atomSum = 0, atomMax = 0, atomHeap = 0, atoms = {},
        sec = { max = 0, lua = 0, n = 0, slow = 0, gc = 0, atom = 0 }, nextSec = t0 + 1, tl = {},
    }
    armGC(Session)
    GCW[1] = {}
    AtomSeen, AtomLvl, AtomE, AtomDt = false, -1, nil, 0

    origHookAdd = hook.Add

    -- Entrees / sorties (sh_io.lua, charge au redemarrage) : SQLite client, fichiers
    Session.es = false
    if isfunction(SProf.IOStart) then
        local bOk, vRes = pcall(SProf.IOStart, true)
        if bOk then
            Session.es = vRes == true
        else
            ErrorNoHalt("[SProf] Entrees / sorties : " .. tostring(vRes) .. "\n")
            if isfunction(SProf.IOStop) then pcall(SProf.IOStop) end
        end
    end

    attachHooks()
    attachGamemode()
    attachNetRecv()
    attachEnts()
    attachHUD()

    SProf.ClientActive = true
    print(("[SProf] Capture CLIENT demarree (%ds)..."):format(duration))

    timer_Simple(duration, function() SProf.StopClientCapture() end)
    return true
end

function SProf.StopClientCapture()
    if not SProf.ClientActive then return end
    SProf.ClientActive = false

    detachHUD()
    detachHooks()
    detachGamemode()
    detachNetRecv()
    detachEnts()
    if isfunction(SProf.IOStop) then pcall(SProf.IOStop) end

    local ok, report = pcall(SProf.BuildClientReport)
    CurEntries, Session = nil, nil
    Depth, LuaTop, BigN, BigLost = 0, 0, 0, 0
    AtomSeen, AtomLvl, AtomE, AtomDt = false, -1, nil, 0

    if not ok then
        ErrorNoHalt("[SProf] Erreur rapport client : " .. tostring(report) .. "\n")
        report = nil
    else
        print(("[SProf] Capture client terminee : %d frames, Lua %.3f ms/frame, %d images lentes.")
            :format(report.meta.frames, report.meta.luaTop or report.meta.luaFrame, report.freezes.n))
    end

    local cb = DoneCb
    DoneCb = nil
    if cb then cb(report) end
end

--------------------------------------------------------------------------
-- Rapport client (ms par FRAME, pas par tick)
--------------------------------------------------------------------------

-- Percentiles d'une serie de durees (s) -> ms
local function percentiles(t, n, iDec)
    local c = {}
    for i = 1, n do c[i] = t[i] end
    table.sort(c)
    local function p(q)
        if n == 0 then return 0 end
        return math.Round(c[math.Clamp(math.ceil(q * n), 1, n)] * 1000, iDec)
    end
    return { p50 = p(0.5), p90 = p(0.9), p99 = p(0.99), p999 = p(0.999), max = p(1) }
end

-- Repartition des images (bornes en ms : 120, 60, 40, 30 FPS puis gels)
local HIST_MS = { 8.3, 16.7, 25, 33.3, 50, 75, 100, 200, 500 }

local function histogram(t, n)
    local tCount = {}
    for i = 1, #HIST_MS + 1 do tCount[i] = 0 end
    for i = 1, n do
        local v = t[i] * 1000
        local b = #HIST_MS + 1
        for j = 1, #HIST_MS do
            if v < HIST_MS[j] then b = j break end
        end
        tCount[b] = tCount[b] + 1
    end
    local out = {}
    for i = 1, #HIST_MS + 1 do
        local lo, hi = HIST_MS[i - 1], HIST_MS[i]
        local sLabel = (not lo) and ("< " .. hi .. " ms")
            or ((not hi) and ("≥ " .. lo .. " ms") or (lo .. " - " .. hi .. " ms"))
        out[i] = { label = sLabel, n = tCount[i], pct = n > 0 and math.Round(tCount[i] / n * 100, 2) or 0 }
    end
    return out
end

function SProf.BuildClientReport()
    local cfg = SProf.Config
    local s = Session
    local frames = math.max(s.frames, 1)
    local dur = SysTime() - s.t0

    local luaTotal = 0
    for _, e in pairs(CurEntries) do luaTotal = luaTotal + e.total end

    local msFrame = function(total) return math.Round(total / frames * 1000, 4) end
    local pctLua = function(total)
        return luaTotal > 0 and math.Round(total / luaTotal * 100, 1) or 0
    end

    local function outEntry(e)
        local t = {
            kind   = e.kind,
            label  = sanitize(e.label),
            detail = sanitize(e.detail),
            src    = e.src,
            ms     = msFrame(e.total),
            pct    = pctLua(e.total),
            calls  = e.count,
            avg    = math.Round(e.total / math.max(e.count, 1) * 1000, 3),
            max    = math.Round(e.max * 1000, 2),
            n5     = e.n5,
            n20    = e.n20,
            kbs    = math.Round(e.alloc / math.max(dur, 0.001), 1),
            gcIn   = e.gcIn,
        }
        if e.bytes then t.kbIn = math.Round(e.bytes / 8 / 1024, 1) end
        return t
    end

    local byAddon = {}
    for _, e in pairs(CurEntries) do
        if e.total >= cfg.MinTotal then
            local a = byAddon[e.addon]
            if not a then
                a = { name = e.addon, total = 0, count = 0, entries = {} }
                byAddon[e.addon] = a
            end
            a.total = a.total + e.total
            a.count = a.count + e.count
            a.entries[#a.entries + 1] = e
        end
    end

    local addons = {}
    for _, a in pairs(byAddon) do addons[#addons + 1] = a end
    table.sort(addons, function(x, y) return x.total > y.total end)

    local outAddons = {}
    for i = 1, math.min(#addons, cfg.MaxAddons) do
        local a = addons[i]
        table.sort(a.entries, function(x, y) return x.total > y.total end)

        local entries = {}
        for j = 1, math.min(#a.entries, cfg.MaxEntriesPerAddon) do
            entries[#entries + 1] = outEntry(a.entries[j])
        end

        outAddons[#outAddons + 1] = {
            name    = sanitize(a.name),
            ms      = msFrame(a.total),
            pct     = pctLua(a.total),
            calls   = a.count,
            n       = #a.entries,
            entries = entries,
        }
    end

    -- Pires appels et allocations, tous addons confondus
    local all = {}
    for _, e in pairs(CurEntries) do all[#all + 1] = e end
    local iTop = cfg.MaxTop or 30

    local function topBy(fnKey)
        table.sort(all, function(x, y) return fnKey(x) > fnKey(y) end)
        local out = {}
        for i = 1, math.min(#all, iTop) do
            if fnKey(all[i]) <= 0 then break end
            local t = outEntry(all[i])
            t.addon = sanitize(all[i].addon)
            out[#out + 1] = t
        end
        return out
    end
    local spikes = topBy(function(e) return e.max end)
    local allocTop = Alloc and topBy(function(e) return e.alloc end) or {}

    -- Journal des gels
    local n = s.ivN
    local luaSum = 0
    for i = 1, n do luaSum = luaSum + s.lt[i] end

    local slow = s.slow
    table.sort(slow, function(a, b) return a.ms > b.ms end)

    local tES = nil
    if s.es and isfunction(SProf.IOReport) then
        local bOk, vRes = pcall(SProf.IOReport)
        tES = bOk and vRes or { erreur = tostring(vRes) }
    end

    local p = percentiles(s.iv, n, 1)
    local atoms = s.atoms
    local fEvery = (#atoms >= 2) and (atoms[#atoms].t - atoms[1].t) / (#atoms - 1) or nil
    local heap1 = cg("count")
    local freezes = {
        thr      = math.Round(s.slowThr * 1000, 1),
        n        = s.slowN,
        pct      = n > 0 and math.Round(s.slowN / n * 100, 2) or 0,
        p        = p,
        luaP     = percentiles(s.lt, n, 2),
        low1     = p.p99 > 0 and math.Round(1000 / p.p99, 1) or 0,   -- "1 % low" en FPS
        low01    = p.p999 > 0 and math.Round(1000 / p.p999, 1) or 0, -- "0,1 % low" en FPS
        hist     = histogram(s.iv, n),
        list     = slow,
        spikes   = spikes,
        allocTop = allocTop,
        bigMs    = math.Round(BIG * 1000, 2),
        gc = {
            ok       = s.gcOk,
            cycles   = s.gcOk and s.gcCycles or -1,
            perMin   = s.gcOk and math.Round(s.gcCycles / math.max(dur, 1) * 60, 1) or -1,
            heap0    = math.Round(s.heap0 / 1024, 1),
            heap1    = math.Round(heap1 / 1024, 1),
            freed    = math.Round(s.freed / 1024, 1),
            -- borne basse : on ne voit que ce qui a ete libere entre deux images
            allocMBs = math.Round(math.max(heap1 - s.heap0 + s.freed, 0) / 1024 / math.max(dur, 0.001), 2),
            alloc    = Alloc,
            -- Phases atomiques (gel incompressible du GC) : duree de l'image qui la contient
            atomN    = s.atomN,
            atomMax  = math.Round(s.atomMax * 1000, 1),
            atomAvg  = s.atomN > 0 and math.Round(s.atomSum / s.atomN * 1000, 1) or 0,
            atomHeap = math.Round(s.atomHeap, 1),
            atomEvery = fEvery and math.Round(fEvery, 1) or nil,
            atoms    = atoms,
        },
        tl     = s.tl,
        tlCols = { "t", "pireImageMs", "luaMsImage", "imagesLentes", "memoireMo", "fps", "gc", "gcAtom" },
    }

    return {
        meta = {
            dur      = math.Round(dur, 1),
            frames   = s.frames,
            fps      = math.Round(frames / math.max(dur, 0.001), 1),
            msFrame  = s.frameN > 0 and math.Round(s.frameSum / s.frameN * 1000, 2) or 0,
            frameMax = math.Round(s.frameMax * 1000, 1),
            luaFrame = math.Round(luaTotal / frames * 1000, 3),
            luaTop   = n > 0 and math.Round(luaSum / n * 1000, 3) or 0,
            map      = game.GetMap(),
            stamp    = os.date("%d/%m/%Y %H:%M:%S"),
            version  = 2,
        },
        addons  = outAddons,
        freezes = freezes,
        -- Entrees / sorties (sh_io.lua) : SQLite client et fichiers
        sql      = tES and (tES.sql or (tES.erreur and { erreur = tES.erreur })) or nil,
        fichiers = tES and tES.fichiers or nil,
    }
end


--------------------------------------------------------------------------
-- SUNSET PERF 27/10/2026 : RAPPORTS A PART (recensement memoire du serveur,
-- entites reseau de ce client). Enregistres comme les autres rapports dans
-- garrysmod/data/sunset_profiler/.
--------------------------------------------------------------------------

local function saveExtraReport(sSuffix, sJson)
    file.CreateDir("sunset_profiler")
    local sName = "sunset_profiler/rapport_" .. sSuffix .. "_" .. os.date("%Y-%m-%d_%H-%M-%S") .. ".json"
    file.Write(sName, sJson)
    chat.AddText(Color(255, 177, 85), "[Profiler] ", color_white, "Rapport " .. sSuffix .. " : ",
        Color(46, 230, 168), "garrysmod/data/" .. sName)
end

-- Recensement memoire du serveur (sv_memoire.lua), recu en morceaux
local tMemParts = {}
net.Receive("SProf:Memoire", function()
    local i, n = net.ReadUInt(16), net.ReadUInt(16)
    local iLen = net.ReadUInt(32)
    if i == 1 then tMemParts = {} end
    tMemParts[i] = net.ReadData(iLen)
    if i < n then return end
    for j = 1, n do
        if not tMemParts[j] then tMemParts = {} return end
    end

    local sJson = util.Decompress(table.concat(tMemParts, "", 1, n))
    tMemParts = {}
    if not sJson then return end
    saveExtraReport("memoire", sJson)

    local t = util.JSONToTable(sJson)
    if not t or not t.meta or not t.top then return end
    chat.AddText(Color(255, 177, 85), "[Profiler] ", color_white,
        ("Mémoire Lua du serveur : %s Mo recensés (tas %s Mo). Les plus gros :"):format(t.meta.totalMo, t.meta.tasDebutMo))
    for k = 1, math.min(5, #t.top) do
        chat.AddText(Color(170, 170, 170), ("   %s Mo  %s"):format(t.top[k].mo, t.top[k].nom))
    end
end)

--------------------------------------------------------------------------
-- ENTITES RESEAU : que recoit CE client a chaque mise a jour du serveur ?
-- (le rouge "entities" du net_graph). Par classe d'entite :
--   recues    : entites transmises a ce client (non dormantes), moyenne / max
--   majS      : entites qui ont change entre deux ticks (position, angle ou
--               NetworkVar) : chacune est renvoyee a ce client
--   bougeS, angleS, varS : le detail ; nw2S : SetNW2Var recues
--   microS    : changements de moins d'1 unite / 1 degre (physique qui tremble :
--               envoye pour rien si l'objet est cense etre immobile)
--   videS     : mises a jour de vehicules sans personne dedans
--   loin      : recues alors qu'elles sont a plus de 5000 unites du joueur.
--               Beaucoup d'entites "loin" = envoyees a tout le monde quelle
--               que soit la distance (TRANSMIT_ALWAYS), souvent pour rien.
--   entreesS  : entites qui entrent dans la zone recue (envoi complet)
-- Reception (meta.reception) : le serveur numerote chaque tick sur ce joueur
-- (SProf.StartTicker). Numero saute = mise a jour jamais recue (le "choke"
-- ou la perte du net_graph) ; numero suivant arrive tard = gel du serveur ou
-- reseau (ou de ce jeu, compte a part). Plus le "var" du serveur et le ping.
-- Lecture seule, rien n'est envoye au serveur. Coute ~1 ms par tick pendant
-- la mesure. !perfent (60 s) ou "sunset_profiler_entites <secondes>".
--------------------------------------------------------------------------

local ENT_FAR2 = 5000 * 5000
local EntNet = nil
local ACT_ENTNET = 6 -- meme valeur que sv_network.lua

local function angDiff(a, b) return math.abs((a - b + 180) % 360 - 180) end

local function entClass(S, sClass)
    local C = S.cls[sClass]
    if not C then
        C = { n = 0, cur = 0, max = 0, upd = 0, mv = 0, ang = 0, dt = 0, nw = 0, far = 0,
            enter = 0, created = 0, micro = 0, empty = 0, vars = {} }
        S.cls[sClass] = C
    end
    return C
end

local function entNetFinish()
    local S = EntNet
    if not S then return end
    EntNet = nil
    hook.Remove("Tick", "SProfEntNet")
    hook.Remove("EntityNetworkedVarChanged", "SProfEntNet")
    hook.Remove("NotifyShouldTransmit", "SProfEntNet")
    hook.Remove("NetworkEntityCreated", "SProfEntNet")

    local nDur = math.max(SysTime() - S.t0, 0.001)
    local nTicks = math.max(S.ticks, 1)
    local tList, nRecues, nMaj = {}, 0, 0
    for sClass, C in pairs(S.cls) do
        local tVars = {}
        for k, v in pairs(C.vars) do tVars[#tVars + 1] = { nom = tostring(k), parS = math.Round(v / nDur, 1) } end
        table.sort(tVars, function(a, b) return a.parS > b.parS end)
        for i = #tVars, 6, -1 do tVars[i] = nil end

        local r = {
            classe = sClass,
            recues = math.Round(C.n / nTicks, 1), max = C.max,
            majS = math.Round(C.upd / nDur, 1), bougeS = math.Round(C.mv / nDur, 1),
            angleS = math.Round(C.ang / nDur, 1), varS = math.Round(C.dt / nDur, 1),
            nw2S = math.Round(C.nw / nDur, 1), loin = math.Round(C.far / nTicks, 1),
            microS = math.Round(C.micro / nDur, 1), videS = math.Round(C.empty / nDur, 1),
            entreesS = math.Round(C.enter / nDur, 2), creeesS = math.Round(C.created / nDur, 2),
            vars = tVars,
        }
        nRecues, nMaj = nRecues + r.recues, nMaj + r.majS
        tList[#tList + 1] = r
    end
    -- Une entree dans la zone recue = un envoi complet de l'entite
    local function cost(r) return r.majS + r.nw2S + r.entreesS * 10 end
    table.sort(tList, function(a, b) return cost(a) > cost(b) end)
    for i = #tList, 61, -1 do tList[i] = nil end

    local tRep = {
        meta = {
            stamp = os.date("%d/%m/%Y %H:%M:%S"), map = game.GetMap(), dur = math.Round(nDur, 1),
            ticks = S.ticks, recues = math.Round(nRecues), majS = math.Round(nMaj),
            joueurs = player.GetCount(), entitesClient = #ents.GetAll(), loinUnites = 5000,
            reception = {
                recues = S.rxN, sautees = S.rxSkip,
                -- dont ticks rattrapes d'un coup par le serveur apres un gel ;
                -- le reste = choke ou perte
                rattrapageServeur = (S.rxCatch or 0) - (S.rxCatch0 or S.rxCatch or 0),
                chokeOuPerte = math.max(0, S.rxSkip - ((S.rxCatch or 0) - (S.rxCatch0 or S.rxCatch or 0))),
                pctSautees = (S.rxN + S.rxSkip) > 0 and math.Round(S.rxSkip / (S.rxN + S.rxSkip) * 100, 2) or nil,
                enRetard = S.rxLate, enRetardCeJeu = S.rxLateCl,
                ecartMaxMs = math.Round(S.rxMaxGap * 1000),
                varMoyMs = S.varN > 0 and math.Round(S.varSum / S.varN * 1000, 2) or nil,
                varMaxMs = math.Round(S.varMax * 1000, 2),
                pingMoy = math.Round(S.pingSum / nTicks),
                -- 0 recue : serveur pas a jour (numerotation absente)
            },
        },
        classes = tList,
    }
    saveExtraReport("entites", util.TableToJSON(tRep))

    chat.AddText(Color(255, 177, 85), "[Profiler] ", color_white,
        ("Entités reçues : %d en moyenne, %d mises à jour/s. Les plus coûteuses :"):format(nRecues, nMaj))
    local tRx = tRep.meta.reception
    if tRx.recues > 0 then
        chat.AddText(Color(255, 177, 85), "[Profiler] ", color_white,
            ("Réception : %d mises à jour reçues, %d sautées (%d rattrapées par le serveur après un gel, %d choke ou perte), %d en retard (+%d dues à ce jeu), pire écart %d ms, var moyen %s ms, ping %d.")
                :format(tRx.recues, tRx.sautees, tRx.rattrapageServeur, tRx.chokeOuPerte, tRx.enRetard, tRx.enRetardCeJeu,
                    tRx.ecartMaxMs, tostring(tRx.varMoyMs or "?"), tRx.pingMoy))
    end
    print("[SProf] Entites reseau : classe | recues (max) | maj/s | bouge/s | angle/s | var/s | NW2/s | loin | entrees/s")
    for i = 1, math.min(30, #tList) do
        local r = tList[i]
        if i <= 8 then
            chat.AddText(Color(170, 170, 170), ("   %s : %s reçues, %s maj/s (%s micro, %s vides), %s NW2/s, %s loin")
                :format(r.classe, r.recues, r.majS, r.microS, r.videS, r.nw2S, r.loin))
        end
        print(("  %-32s %7s (%d) %7s %7s %7s %7s %7s %6s %6s | micro %s vide %s"):format(r.classe, r.recues, r.max,
            r.majS, r.bougeS, r.angleS, r.varS, r.nw2S, r.loin, r.entreesS, r.microS, r.videS))
    end
end

local function entNetTick()
    local S = EntNet
    if not S then return end
    if SysTime() >= S.tEnd then entNetFinish() return end

    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local vMe = pLocal:GetPos()
    local px, py, pz = vMe.x, vMe.y, vMe.z
    S.ticks = S.ticks + 1

    local _, nVar = engine.ServerFrameTime() -- "var" du net_graph (s)
    if nVar then
        S.varSum, S.varN = S.varSum + nVar, S.varN + 1
        if nVar > S.varMax then S.varMax = nVar end
    end
    S.pingSum = S.pingSum + pLocal:Ping()

    -- Vehicules occupes (conducteur, ou passager sur un siege attache)
    local tDriven = S.driven
    for k in pairs(tDriven) do tDriven[k] = nil end
    for _, p in ipairs(player.GetAll()) do
        if p:InVehicle() then
            local v = p:GetVehicle()
            if IsValid(v) then
                tDriven[v] = true
                local vPar = v:GetParent()
                if IsValid(vPar) then tDriven[vPar] = true end
            end
        end
    end

    local tState, tAll = S.st, ents.GetAll()
    for i = 1, #tAll do
        local e = tAll[i]
        -- EntIndex <= 0 : entite cree par le client seul (rien de recu)
        if e:EntIndex() > 0 and not e:IsDormant() then
            local C = entClass(S, e:GetClass())
            C.n, C.cur = C.n + 1, C.cur + 1

            local o, a = e:GetNetworkOrigin(), e:GetNetworkAngles()
            local x, y, z, ap, ay, ar = o.x, o.y, o.z, a.p, a.y, a.r
            local s = tState[e]
            local bChanged = false
            if s then
                local dx, dy, dz = x - s[1], y - s[2], z - s[3]
                local bMoved = dx ~= 0 or dy ~= 0 or dz ~= 0
                local bTurned = ap ~= s[4] or ay ~= s[5] or ar ~= s[6]
                if bMoved then C.mv = C.mv + 1 end
                if bTurned then C.ang = C.ang + 1 end
                if bMoved or bTurned then
                    bChanged = true
                    if dx * dx + dy * dy + dz * dz < 1 and angDiff(ap, s[4]) < 1
                       and angDiff(ay, s[5]) < 1 and angDiff(ar, s[6]) < 1 then
                        C.micro = C.micro + 1
                    end
                end
            else
                s = {}
                tState[e] = s
            end
            s[1], s[2], s[3], s[4], s[5], s[6] = x, y, z, ap, ay, ar

            -- NetworkVar des entites scriptees (armes, props DarkRP, vehicules...)
            local fVars = e.GetNetworkVars
            if fVars then
                local tNow = fVars(e)
                local tOld = s.nv
                if tNow and tOld then
                    for k, v in pairs(tNow) do
                        if tOld[k] ~= v then
                            C.dt = C.dt + 1
                            C.vars[k] = (C.vars[k] or 0) + 1
                            bChanged = true
                        end
                    end
                end
                s.nv = tNow
            end
            if bChanged then
                C.upd = C.upd + 1
                if e:IsVehicle() and not tDriven[e] then C.empty = C.empty + 1 end
            end

            -- Position reseau d'une entite attachee = relative a son parent
            if not IsValid(e:GetParent()) then
                local dx, dy, dz = x - px, y - py, z - pz
                if dx * dx + dy * dy + dz * dz > ENT_FAR2 then C.far = C.far + 1 end
            end
        end
    end
    for _, C in pairs(S.cls) do
        if C.cur > C.max then C.max = C.cur end
        C.cur = 0
    end
end

function SProf.StartEntNet(nSeconds)
    if EntNet then
        chat.AddText(Color(255, 177, 85), "[Profiler] ", color_white, "Mesure des entités déjà en cours.")
        return
    end
    nSeconds = math.Clamp(math.floor(tonumber(nSeconds) or 60), 5, 300)
    EntNet = { t0 = SysTime(), tEnd = SysTime() + nSeconds, ticks = 0, cls = {},
        st = setmetatable({}, { __mode = "k" }), driven = {},
        tickInt = engine.TickInterval(), rxN = 0, rxSkip = 0, rxLate = 0, rxLateCl = 0, rxMaxGap = 0,
        varSum = 0, varMax = 0, varN = 0, pingSum = 0 }
    sendAct(ACT_ENTNET, nSeconds) -- le serveur numerote ses ticks pour nous

    hook.Add("Tick", "SProfEntNet", entNetTick)
    hook.Add("EntityNetworkedVarChanged", "SProfEntNet", function(ent, sName, xOld, iNew)
        local S = EntNet
        if not S or not IsValid(ent) then return end
        if sName == "SProfRattrape" then
            if ent == LocalPlayer() and isnumber(iNew) then
                if S.rxCatch0 == nil then S.rxCatch0 = isnumber(xOld) and xOld or iNew end
                S.rxCatch = iNew
            end
            return
        end
        if sName == "SProfTick" then
            if ent == LocalPlayer() and isnumber(iNew) then
                local t = SysTime()
                local iLast = S.rxTick
                if iLast and iNew > iLast then
                    local iGap, nGap = iNew - iLast, t - S.rxT
                    if iGap > 1 then
                        S.rxSkip = S.rxSkip + (iGap - 1)
                    elseif nGap > S.tickInt * 1.5 then
                        -- en retard : ce jeu a-t-il lui-meme fige ?
                        if RealFrameTime() > S.tickInt then S.rxLateCl = S.rxLateCl + 1 else S.rxLate = S.rxLate + 1 end
                    end
                    if nGap > S.rxMaxGap then S.rxMaxGap = nGap end
                end
                if not iLast or iNew > iLast then
                    S.rxN = S.rxN + 1
                    S.rxTick, S.rxT = iNew, t
                end
            end
            return
        end
        local C = entClass(S, ent:GetClass())
        C.nw = C.nw + 1
        local k = "NW2 " .. tostring(sName)
        C.vars[k] = (C.vars[k] or 0) + 1
    end)
    hook.Add("NotifyShouldTransmit", "SProfEntNet", function(ent, bTransmit)
        local S = EntNet
        if not S or not bTransmit or not IsValid(ent) then return end
        local C = entClass(S, ent:GetClass())
        C.enter = C.enter + 1
    end)
    hook.Add("NetworkEntityCreated", "SProfEntNet", function(ent)
        local S = EntNet
        if not S or not IsValid(ent) then return end
        local C = entClass(S, ent:GetClass())
        C.created = C.created + 1
    end)

    chat.AddText(Color(255, 177, 85), "[Profiler] ", color_white,
        ("Mesure des entités réseau pendant %d s : reste là où ça saccade (ou promène-toi)."):format(nSeconds))
end

net.Receive("SProf:EntNet", function()
    SProf.StartEntNet(net.ReadUInt(16))
end)

concommand.Add("sunset_profiler_entites", function(_, _, tArgs)
    local pLocal = LocalPlayer()
    if not (IsValid(pLocal) and SProf.Config.AllowedGroups[pLocal:GetUserGroup()]) then return end
    SProf.StartEntNet(tonumber(tArgs[1]) or 60)
end)


--------------------------------------------------------------------------
-- SUNSET PERF 28/10/2026 : MEMOIRE DU JEU (client), recherche de fuite.
-- Capture du 28/10 (PC de l'admin, ~70 joueurs) : la memoire Lua VIVANTE du
-- jeu monte de ~5 Mo par minute (creux apres chaque cycle du ramasse-miettes :
-- 159 -> 185 Mo en 5 min). Meme methode que sv_memoire.lua (parcours en
-- largeur de tout ce qui est encore reference, chaque objet attribue au
-- premier chemin qui l'atteint), avec ce qui fuit d'habitude cote client :
--   - tables Lua des entites par classe, des modeles clientside
--     (ClientsideModel / CSEnt) par modele, des panneaux VGUI par classe et
--     par addon (et combien sont caches mais jamais supprimes)
--   - fonctions des hooks par evenement et famille de nom ("ent_#" : un nom
--     par entite), des timers, des net.Receive
--   - references a des entites disparues (NULL) gardees dans des tables
--   - tables d'au moins 200 entrees, suivies une a une
-- Deux modes, depuis !perf :
--   "Mem. jeu"  : une photo -> rapport_memoire_client_<date>.json
--   "Fuite jeu" : une photo, N minutes de jeu (duree choisie dans le panel,
--                 1 a 10 min), une 2e photo, puis ce qui a grossi, classe par
--                 Mo et par nombre d'objets -> rapport_memoire_client_comparer_<date>.json
--                 Pendant l'attente, les creations sont notees avec leur
--                 appelant (vgui.Create, ClientsideModel, CreateMaterial,
--                 surface.CreateFont, GetRenderTarget, hook.Add, timer.Create)
--                 et combien sont encore vivantes a la fin.
-- Sans gel : parcours decoupe sur les images (Think), au plus
-- MemoireJeuBudgetMs par image (2 ms par defaut). Rien ne tourne sans la
-- demande d'un admin, rien n'est envoye au serveur. Pendant un recensement,
-- la memoire du jeu grossit de ~40 % (liste des objets deja vus), rendue a la fin.
-- Console : sunset_profiler_memoire_client [comparer <minutes> | stop]
-- Lua refresh pendant un recensement : l'ancienne version finit son travail
-- (son hook et son timer gardent son code) ; la nouvelle refuse d'en lancer
-- un autre tant que SProf.MemCl existe, et un re-clic l'arrete.
--------------------------------------------------------------------------

-- Fonction a part (et non un bloc do) : ses locales ont leur propre limite de
-- 200, le reste du fichier en a deja ~90
local function chargerMemoireJeu()

local MEMCL_VERSION = 1

local mType, mNext, mRawget, mRawequal, mTostring = type, next, rawget, rawequal, tostring
local mFloor, mRound, mMin = math.floor, math.Round, math.min
local sByte, sFind, sSub = string.byte, string.find, string.sub
local coCreate, coResume, coYield, coStatus = coroutine.create, coroutine.resume, coroutine.yield, coroutine.status
local dGetmt, dGetup, dGetinfo, dGetfenv, dGetlocal = debug.getmetatable, debug.getupvalue, debug.getinfo, debug.getfenv, debug.getlocal
local mcCg = collectgarbage
local jFuncinfo = jit and jit.util and jit.util.funcinfo -- absent : taille du code estimee par lignes

-- table.new (LuaJIT 2.1) : un ensemble "deja vu" cree a sa taille finale ne se
-- re-hache jamais en cours de route (re-hacher 65 536 -> 131 072 objets = ~5 ms
-- d'un coup). Sans table.new : ensembles 2 fois plus petits (~1 ms au pire).
local tNew
pcall(function()
    local fnPre = package and package.preload and package.preload["table.new"]
    if fnPre then tNew = fnPre("table.new") end
end)
if mType(tNew) ~= "function" then tNew = nil end
local OBJ_CHUNK   = tNew and 131072 or 65536 -- objets par ensemble "deja vu"
local STR_SHARDS  = 1024   -- chaines deja vues, reparties par une empreinte stable
local Q_CHUNK     = 16384  -- file d'attente du parcours, par morceaux
local TAB_SUIVIE  = 200    -- tables d'au moins N entrees : suivies une a une
local MAX_KIDS    = 64     -- sous-libelles par table de 1er niveau
local MAX_KIDS_HD = 200    -- sous-libelles par classe (entite, csent, vgui)
local MAX_HOOK_LB = 600    -- libelles "hook <evenement> <famille>" (au-dela : par evenement)
local NOMS_MAX    = 2000   -- noms differents gardes par appelant (mode comparer)
local APPEL_MAX   = 800    -- appelants differents notes (mode comparer)

-- GMod remplace type() : un userdata y repond "Entity", "Panel", "Vector"...
local LUA_KINDS = { ["nil"] = "nil", boolean = "boolean", number = "number", string = "string",
    table = "table", ["function"] = "function", thread = "thread" }
local function kindOf(o) return LUA_KINDS[mType(o)] or "userdata" end

-- Types GMod d'une entite (pour reperer les entites disparues gardees en cle / valeur)
local ENT_TYPES = { Entity = true, Player = true, Weapon = true, NPC = true, Vehicle = true, NextBot = true, CSEnt = true }

local function mo(b) return mRound(b / 1048576, 2) end

local function cfgBudget()
    return (tonumber(SProf.Config and SProf.Config.MemoireJeuBudgetMs) or 2) / 1000
end

local function fileOf(src)
    src = (src or ""):gsub("\\", "/")
    return src:match("addons/[^/]+/lua/(.+)$") or src
end

local function srcOf(info)
    local src = info and info.source or "?"
    if sSub(src, 1, 1) == "@" then return sSub(src, 2) end
    return info and info.short_src or "?"
end

--------------------------------------------------------------------------
-- Tailles des objets sur CE LuaJIT (32 / 64 bits), comme sv_memoire.lua
--------------------------------------------------------------------------

local function calibrate()
    local SZ = { tab = 32, node = 24, slot = 8, str = 17, fn = 20, uv = 28, ud = 24, cfn = 24, thread = 1024 }
    local N = 2000
    local keep = {}
    for i = 1, N do keep[i] = false end

    local function measure(make)
        mcCg("stop")
        local ok, k0, k1 = pcall(function()
            local a = mcCg("count")
            for i = 1, N do keep[i] = make(i) end
            return a, mcCg("count")
        end)
        mcCg("restart")
        for i = 1, N do keep[i] = false end
        if not ok then return nil end
        return (k1 - k0) * 1024 / N
    end

    local tab = measure(function() return {} end)
    local h8  = measure(function() return { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6, g = 7, h = 8 } end)
    local a16 = measure(function() return { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 } end)
    local s20 = measure(function(i) return ("sprof_calib_%08d"):format(i) end)
    local fn0 = measure(function() return function() return 1 end end)
    local fn2 = measure(function() local a, b = 1, 2 return function() return a + b end end)
    local ud  = isfunction(newproxy) and measure(function() return newproxy(false) end)

    if tab and tab > 8 and tab < 200 then SZ.tab = tab end
    if tab and h8 and h8 > tab then SZ.node = (h8 - tab) / 8 end
    if tab and a16 and a16 > tab then SZ.slot = (a16 - tab) / 17 end
    if s20 and s20 > 21 then SZ.str = s20 - 21 end
    if fn0 and fn0 > 8 then SZ.fn = fn0 end
    if fn0 and fn2 and fn2 > fn0 then SZ.uv = (fn2 - fn0) / 2 end
    if ud and ud > 8 then SZ.ud = ud end
    for k, v in pairs(SZ) do SZ[k] = mRound(v, 1) end
    return SZ
end

--------------------------------------------------------------------------
-- Etat du parcours (memes structures que sv_memoire.lua)
--------------------------------------------------------------------------

-- grp : classe a laquelle appartient le libelle ("entite prop_physics",
-- "vgui DFrame @addon"...), pour totaliser toutes ses tables
local function newLabel(S, name, lvl, head, addon, grp)
    local id = S.labByName[name]
    if id then return id end
    id = #S.lab + 1
    S.lab[id] = { name = name, lvl = lvl, head = head, kids = 0, addon = addon, grp = grp,
        bytes = 0, n = 0, nTab = 0, tabB = 0, strB = 0, fnB = 0, udB = 0, mk = 0, mv = 0 }
    S.labByName[name] = id
    return id
end

local function seen(S, o)
    local sets = S.sets
    for i = S.nSets, 1, -1 do
        if sets[i][o] then return true end
    end
    return false
end

local function mark(S, o)
    if S.curN >= OBJ_CHUNK then
        local t = tNew and tNew(0, OBJ_CHUNK) or {}
        S.nSets = S.nSets + 1
        S.sets[S.nSets] = t
        S.cur, S.curN = t, 0
    end
    S.cur[o] = true
    S.curN = S.curN + 1
end

-- Chaine deja vue ? Empreinte stable (longueur + 7 octets) -> 1024 morceaux.
-- Une seule grosse table se re-hacherait en plusieurs ms ; avec 3 octets
-- seulement, "item numero 12345" et ses voisines tombaient toutes dans le
-- meme morceau (9 000 chaines, 2 ms par re-hachage).
local function shardSeen(tShards, s)
    local n = #s
    local h = (n * 31 + (sByte(s, 1) or 0) * 7 + (sByte(s, n) or 0) * 13 + (sByte(s, n - 1) or 0) * 101
        + (sByte(s, n - 2) or 0) * 37 + (sByte(s, mFloor(n / 2) + 1) or 0) * 3
        + (sByte(s, mFloor(n / 3) + 1) or 0) * 59 + (sByte(s, mFloor(n * 2 / 3) + 1) or 0) * 211) % STR_SHARDS + 1
    local sh = tShards[h]
    if sh[s] then return true end
    sh[s] = true
    return false
end

local function newQChunk() return { o = {}, l = {}, k = {}, n = 0, nxt = false } end

local function push(S, o, lab, key)
    local c = S.qt
    if c.n >= Q_CHUNK then
        local nc = newQChunk()
        c.nxt = nc
        S.qt, c = nc, nc
    end
    local n = c.n + 1
    c.n = n
    c.o[n], c.l[n], c.k[n] = o, lab, key
    S.qLen = S.qLen + 1
    if S.qLen > S.qMax then S.qMax = S.qLen end
end

local function pop(S)
    local c = S.qh
    local i = S.qi + 1
    if i > c.n then
        if not c.nxt or c.n < Q_CHUNK then return nil end
        c = c.nxt
        S.qh, i = c, 1
        if c.n < 1 then return nil end
    end
    S.qi = i
    local o, l, k = c.o[i], c.l[i], c.k[i]
    c.o[i], c.k[i] = nil, nil
    S.qLen = S.qLen - 1
    return o, l, k
end

-- Objet atteint : chaine -> comptee tout de suite ; table / fonction /
-- userdata / coroutine -> mise en file si jamais vue. Une table "tete"
-- (table Lua d'une entite ou d'un panneau) prend le libelle de sa classe.
local function visit(S, o, lab, key, sName, iLvl, sAddon, sGrp)
    local tp = kindOf(o)
    if tp == "string" then
        if not shardSeen(S.strs, o) then
            local L = S.lab[lab]
            local b = S.SZ.str + #o + 1
            L.strB, L.bytes, L.n = L.strB + b, L.bytes + b, L.n + 1
            S.nStr = S.nStr + 1
        end
        return
    end
    if tp ~= "table" and tp ~= "function" and tp ~= "userdata" and tp ~= "thread" then return end
    if seen(S, o) then return end
    mark(S, o)

    local h = tp == "table" and S.heads[o]
    if h then
        lab = newLabel(S, h[1], 1, o, h[2], h[1])
        S.lab[lab].ent = true
    elseif sName then
        lab = newLabel(S, sName, iLvl, o, sAddon, sGrp)
    end
    push(S, o, lab, tp == "table" and key or nil)
end

local function isIdent(k)
    return mType(k) == "string" and #k <= 40 and sFind(k, "^[%a_][%w_]*$") ~= nil
end

local function childName(S, L, k)
    if L.lvl == 0 then
        if isIdent(k) then return k, 1 end
        return nil
    end
    if not isIdent(k) then return nil end
    local sName = L.name .. "." .. k
    if S.labByName[sName] then return sName, 2 end
    if L.kids >= (L.ent and MAX_KIDS_HD or MAX_KIDS) then return nil end
    L.kids = L.kids + 1
    return sName, 2
end

-- Cle d'une table dans un chemin : les chiffres deviennent "#" pour que deux
-- photos donnent le meme chemin ("STEAM_#:#:#", "[#]", "[Player]")
local function keyText(k)
    local tk = mType(k)
    if tk == "string" then return (sanitize(sSub(k, 1, 40)):gsub("%d+", "#")) end
    if tk == "number" then return "[#]" end
    return "[" .. tk .. "]"
end

local function pow2(n)
    if n <= 0 then return 0 end
    local p = 1
    while p < n do p = p * 2 end
    return p
end

--------------------------------------------------------------------------
-- Parcours des objets
--------------------------------------------------------------------------

local function walkTable(S, t, lab, key)
    local L = S.lab[lab]
    local bHead = (L.head == t or (L.ent and S.heads[t] ~= nil)) and L.lvl < 2
    local bWeakK, bWeakV = false, false

    local mt = dGetmt(t)
    if mt then
        local mode = mRawget(mt, "__mode")
        if mType(mode) == "string" then
            bWeakK = sFind(mode, "k", 1, true) ~= nil
            bWeakV = sFind(mode, "v", 1, true) ~= nil
        end
        visit(S, mt, lab)
    end

    local n, nInt, maxInt, steps, nDeadK, nDeadV = 0, 0, 0, 0, 0, 0
    local k, v = mNext(t)
    while k ~= nil do
        n = n + 1
        local tk = mType(k)
        if tk == "number" then
            if k >= 1 and k % 1 == 0 then
                nInt = nInt + 1
                if k > maxInt then maxInt = k end
            end
        elseif ENT_TYPES[tk] and not bWeakK and not IsValid(k) and not mRawequal(k, NULL) then
            nDeadK = nDeadK + 1 -- entite disparue gardee en cle : ce qu'elle indexe ne part jamais
        end
        -- Une reference faible ne retient rien : on ne la suit pas
        if not bWeakK then visit(S, k, lab) end
        if not bWeakV then
            local tv = mType(v)
            if bHead and tv == "table" then
                local sName, iLvl = childName(S, L, k)
                visit(S, v, lab, k, sName, iLvl, L.ent and L.addon or nil, L.ent and L.grp or nil)
            else
                if ENT_TYPES[tv] and not IsValid(v) and not mRawequal(v, NULL) then nDeadV = nDeadV + 1 end
                visit(S, v, lab, k)
            end
        end

        steps = steps + 1
        if steps >= 256 then
            steps = 0
            if SysTime() >= S.deadline then
                coYield()
                -- La table a pu changer pendant la pause : next protege
                local ok, nk, nv = pcall(mNext, t, k)
                if not ok then S.partial = S.partial + 1 break end
                k, v = nk, nv
            else
                k, v = mNext(t, k)
            end
        else
            k, v = mNext(t, k)
        end
    end

    local na, nh = 0, n
    if nInt > 0 and maxInt <= nInt * 2 then na, nh = maxInt + 1, n - nInt end
    local SZ = S.SZ
    local b = SZ.tab + pow2(nh) * SZ.node + na * SZ.slot
    L = S.lab[lab]
    L.tabB, L.bytes, L.n, L.nTab = L.tabB + b, L.bytes + b, L.n + 1, L.nTab + 1
    L.mk, L.mv = L.mk + nDeadK, L.mv + nDeadV
    S.nTab = S.nTab + 1
    S.nDeadK, S.nDeadV = S.nDeadK + nDeadK, S.nDeadV + nDeadV

    -- Grosse table : suivie par son chemin (la comparaison montre celles qui grossissent)
    if n >= TAB_SUIVIE then
        local sPath = (L.head == t) and L.name or (L.name .. " > ... > " .. keyText(key))
        local r = S.tabs[sPath]
        if not r then
            r = { e = 0, nb = 0, m = 0, ko = 0 }
            S.tabs[sPath] = r
        end
        r.e, r.nb, r.m, r.ko = r.e + n, r.nb + 1, r.m + nDeadK + nDeadV, r.ko + b / 1024
    end
    return n
end

local function protoBytes(f, info)
    if jFuncinfo then
        local ok, fi = pcall(jFuncinfo, f)
        if ok and fi and fi.bytecodes then
            return 80 + fi.bytecodes * 7 + ((fi.nconsts or 0) + (fi.gcconsts or 0)) * 8
        end
    end
    local span = (info.lastlinedefined or 0) - (info.linedefined or 0) + 1
    return 80 + math.max(span, 1) * 40
end

local function walkFunc(S, f, lab)
    local L = S.lab[lab]
    local info = dGetinfo(f, "S")
    local bLua = info and info.what ~= "C"
    local src, sAddon

    if bLua then
        src = srcOf(info)
        sAddon = addonFromSource(src)
        if not L.addon and L.lvl > 0 then L.addon = sAddon end -- racines : pas d'addon

        local pk = src .. ":" .. (info.linedefined or 0)
        if not shardSeen(S.protos, pk) then
            local b = protoBytes(f, info)
            local c = S.code[sAddon]
            if not c then c = { b = 0, n = 0 } S.code[sAddon] = c end
            c.b, c.n = c.b + b, c.n + 1
            S.codeB = S.codeB + b
        end
    end

    local nup, i = 0, 1
    while true do
        local name, v = dGetup(f, i)
        if name == nil then break end
        nup = i
        -- Table locale d'un fichier : libellee "fichier > nom de la variable"
        if bLua and mType(v) == "table" and name ~= "" then
            visit(S, v, lab, name, fileOf(src) .. " > " .. name, 2, sAddon)
        else
            visit(S, v, lab)
        end
        i = i + 1
    end
    local env = dGetfenv(f)
    if env then visit(S, env, lab) end

    local SZ = S.SZ
    local b = (bLua and SZ.fn or SZ.cfn) + nup * SZ.uv
    L.fnB, L.bytes, L.n = L.fnB + b, L.bytes + b, L.n + 1
    S.nFn = S.nFn + 1
    return nup
end

local function walkUserdata(S, u, lab)
    local mt = dGetmt(u)
    if mt then visit(S, mt, lab) end
    local env = dGetfenv(u)
    if env then visit(S, env, lab) end

    local L = S.lab[lab]
    local b = S.SZ.ud
    L.udB, L.bytes, L.n = L.udB + b, L.bytes + b, L.n + 1
    S.nUd = S.nUd + 1
end

local function walkThread(S, co, lab)
    if co ~= S.co then
        for lvl = 0, 200 do
            local info = dGetinfo(co, lvl, "f")
            if not info then break end
            if info.func then visit(S, info.func, lab) end
            for j = 1, 250 do
                local name, v = dGetlocal(co, lvl, j)
                if name == nil then break end
                visit(S, v, lab)
            end
        end
    end
    local L = S.lab[lab]
    local b = S.SZ.thread
    L.udB, L.bytes, L.n = L.udB + b, L.bytes + b, L.n + 1
    S.nThread = S.nThread + 1
end

--------------------------------------------------------------------------
-- Ce que le moteur garde hors de portee du Lua : entites, panneaux,
-- hooks, timers, net.Receive (debug.getregistry() est vide dans GMod)
--------------------------------------------------------------------------

local function pause(S, i)
    if (not i or i % 64 == 0) and SysTime() >= S.deadline then coYield() end
end

local function count(S, sName, n)
    S.cnt[sName] = (S.cnt[sName] or 0) + (n or 1)
end

-- Table Lua d'une entite / d'un panneau -> libelle de sa classe
local function setHead(S, t, sName, sAddon)
    local r = S.headRec[sName]
    if not r then
        r = { sName, sAddon }
        S.headRec[sName] = r
    end
    S.heads[t] = r
end

local function collectEnts(S)
    for i, e in ipairs(ents.GetAll()) do
        pause(S, i)
        if IsValid(e) then -- l'entite a pu disparaitre pendant une pause
            local sName
            if e:EntIndex() < 0 then
                -- ClientsideModel & co : jamais vu par le serveur, existe tant qu'on ne l'a pas Remove
                local m = e:GetModel()
                sName = "csent " .. sanitize((m and m ~= "") and m or e:GetClass())
                S.nCs = S.nCs + 1
            elseif e:IsPlayer() then
                sName = "entite joueur"
            else
                sName = "entite " .. sanitize(e:GetClass())
            end
            count(S, sName)
            S.nEnts = S.nEnts + 1
            local ok, t = pcall(e.GetTable, e)
            if ok and istable(t) then setHead(S, t, sName, "entites") end
        end
    end
end

-- Addon d'un panneau : celui de ses fonctions (vgui.Register les copie dans
-- la table du panneau ; un Paint ecrit par l'addon qui l'a cree passe devant)
local PANEL_FN = { "Paint", "Think", "PaintOver", "DoClick", "OnRemove", "PerformLayout", "Init" }

local function panelAddon(S, t)
    local sFirst
    for _, k in ipairs(PANEL_FN) do
        local f = mRawget(t, k)
        if mType(f) == "function" then
            local a = S.fnAddon[f]
            if not a then
                a = addonFromSource(srcOf(dGetinfo(f, "S")))
                S.fnAddon[f] = a
            end
            if a ~= "gmod (base)" and a ~= "moteur (C)" then return a end
            sFirst = sFirst or a
        end
    end
    return sFirst or "gmod (base)"
end

local function collectPanels(S)
    local stack, hidden, n, iDone = {}, {}, 0, 0
    local roots = {}
    local function add(p, bHid)
        n = n + 1
        stack[n], hidden[n] = p, bHid
    end
    local w = vgui.GetWorldPanel and vgui.GetWorldPanel()
    if IsValid(w) then roots[w] = true add(w, false) end
    local h = GetHUDPanel and GetHUDPanel()
    if IsValid(h) then roots[h] = true add(h, false) end

    while n > 0 do
        local p, bHid = stack[n], hidden[n]
        stack[n], hidden[n] = nil, nil
        n = n - 1
        iDone = iDone + 1
        pause(S, iDone)
        if IsValid(p) then
            if not roots[p] then
                bHid = bHid or not p:IsVisible()
                local t = p:GetTable()
                local sCls = istable(t) and mRawget(t, "ClassName")
                if not isstring(sCls) then sCls = p:GetClassName() or "?" end
                local sAddon = istable(t) and panelAddon(S, t) or "moteur (C)"
                local sName = "vgui " .. sanitize(sCls) .. (sAddon ~= "gmod (base)" and (" @" .. sAddon) or "")
                count(S, sName)
                S.nPanels = S.nPanels + 1
                if bHid then
                    count(S, sName .. " [cache]")
                    S.nPanHid = S.nPanHid + 1
                end
                if istable(t) then setHead(S, t, sName, sAddon) end
            end
            local ok, kids = pcall(p.GetChildren, p)
            if ok and istable(kids) then
                for _, c in ipairs(kids) do add(c, bHid) end
            end
        end
    end
end

-- "ent_1234" -> "ent_#" : un nom par entite / par joueur = une famille
local function family(id)
    local tp = mType(id)
    if tp == "string" then return (sanitize(sSub(id, 1, 48)):gsub("%d+", "#")) end
    if ENT_TYPES[tp] then return "[entite " .. (IsValid(id) and sanitize(id:GetClass()) or "disparue") .. "]" end
    return "[" .. tp .. "]"
end

local function noteFile(tMap, f, sWhat)
    local sFile = fileOf(srcOf(dGetinfo(f, "S")))
    local l = tMap[sFile]
    if not l then l = {} tMap[sFile] = l end
    if #l < 8 then l[#l + 1] = sWhat end
end

-- Racines "moteur" : { fonction, libelle } ; copie d'abord (sans pause, les
-- tables peuvent changer pendant une pause), traitement ensuite
local function collectRoots(S)
    local tList = {}

    local tH = hook.GetTable and hook.GetTable()
    if istable(tH) then
        for sEv, tEv in pairs(tH) do
            if istable(tEv) then
                for id, fn in pairs(tEv) do
                    if istable(fn) then fn = fn.fn or fn[1] end -- bibliotheques de hooks alternatives
                    if mType(fn) == "function" then tList[#tList + 1] = { fn, "h", mTostring(sEv), id } end
                end
            end
        end
    end
    local TF = SProf._MemTimerFns
    if istable(TF) then
        for fn, sName in pairs(TF) do tList[#tList + 1] = { fn, "t", sName } end
    end
    if istable(net.Receivers) then
        for sName, fn in pairs(net.Receivers) do
            if mType(fn) == "function" then tList[#tList + 1] = { fn, "n", mTostring(sName) } end
        end
    end

    local tRoots = {}
    for i, r in ipairs(tList) do
        pause(S, i)
        local fn, sKind = r[1], r[2]
        local sLab
        if sKind == "h" then
            local sFam = family(r[4])
            count(S, "hook " .. r[3] .. " " .. sFam)
            S.nHooks = S.nHooks + 1
            sLab = "hook " .. r[3] .. " " .. sFam
            if not S.labByName[sLab] then
                if S.nHookLab >= MAX_HOOK_LB then sLab = "hook " .. r[3] else S.nHookLab = S.nHookLab + 1 end
            end
            noteFile(S.hookFile, fn, r[3] .. " " .. sFam)
        elseif sKind == "t" then
            if timer.Exists(mTostring(r[3])) then
                sLab = "timer " .. family(mTostring(r[3]))
                count(S, sLab)
                S.nTimers = S.nTimers + 1
            end
        else
            sLab = "net " .. sanitize(r[3])
            S.nNet = S.nNet + 1
            noteFile(S.netFile, fn, sanitize(r[3]))
        end
        if sLab then tRoots[#tRoots + 1] = { fn, sLab } end
    end
    return tRoots
end

local function run(S)
    collectEnts(S)
    collectPanels(S)
    local tRoots = collectRoots(S)

    local function root(o, sName, iLvl)
        if seen(S, o) then return end
        mark(S, o)
        push(S, o, newLabel(S, sName, iLvl, o, nil))
    end
    root(_G, "_G", 0)
    for i, r in ipairs(tRoots) do
        pause(S, i)
        root(r[1], r[2], 2)
    end
    local i = 0
    for t, r in pairs(S.heads) do -- S.heads ne change plus : pairs sur plusieurs images sans risque
        i = i + 1
        pause(S, i)
        if not seen(S, t) then
            mark(S, t)
            local lab = newLabel(S, r[1], 1, t, r[2], r[1])
            S.lab[lab].ent = true
            push(S, t, lab)
        end
    end

    -- L'heure est relue tous les ~128 elements parcourus (et non tous les N
    -- objets : 30 tables de 250 entrees depassaient le budget de plusieurs ms)
    local done, work = 0, 0
    while true do
        local o, lab, key = pop(S)
        if o == nil then break end

        local tp = kindOf(o)
        if tp == "table" then work = work + 1 + walkTable(S, o, lab, key)
        elseif tp == "function" then work = work + 1 + walkFunc(S, o, lab)
        elseif tp == "userdata" then walkUserdata(S, o, lab) work = work + 1
        else walkThread(S, o, lab) work = work + 64 end

        done = done + 1
        S.done = done
        if work >= 128 then
            work = 0
            if SysTime() >= S.deadline then
                coYield()
                if S.stopNow then S.stopped = true break end
            end
        end
    end
end

--------------------------------------------------------------------------
-- Photo (resultat d'un recensement) et rapports
--------------------------------------------------------------------------

local function photo(S)
    local P = { v = MEMCL_VERSION, t0 = S.t0, labels = {}, tabs = S.tabs, cnt = S.cnt,
        netFile = S.netFile, hookFile = S.hookFile, code = S.code }
    local total = 0
    for i, L in ipairs(S.lab) do
        pause(S, i)
        total = total + L.bytes
        if L.n > 0 then
            -- "Addon.Cache" sans fonction a lui : l'addon de "Addon"
            local sAddon = L.addon
            if not sAddon and L.lvl == 2 then
                local iP = S.labByName[L.name:match("^(.+)%.[^%.]+$") or ""]
                sAddon = iP and S.lab[iP].addon
            end
            P.labels[L.name] = { b = L.bytes, n = L.n, t = L.nTab, mk = L.mk, mv = L.mv, a = sAddon or "?", g = L.grp,
                tb = L.tabB, sb = L.strB, fb = L.fnB, ub = L.udB }
        end
    end
    P.totalB, P.heapB = total + S.codeB, S.heap0 * 1024
    P.meta = {
        stamp = os.date("%d/%m/%Y %H:%M:%S"), map = game.GetMap(),
        dur = mRound(SysTime() - S.t0, 1), images = S.frames, budgetMs = mRound(S.budget * 1000, 1),
        tasDebutMo = mo(S.heap0 * 1024), tasFinMo = mo(mcCg("count") * 1024),
        totalMo = mo(total + S.codeB), objetsMo = mo(total), codeMo = mo(S.codeB),
        tables = S.nTab, fonctions = S.nFn, chaines = S.nStr, userdata = S.nUd, coroutines = S.nThread,
        libelles = #S.lab, fileMax = S.qMax, partielles = S.partial,
        joueurs = player.GetCount(), entites = S.nEnts, csents = S.nCs,
        panneaux = S.nPanels, panneauxCaches = S.nPanHid, hooks = S.nHooks, timersSuivis = S.nTimers,
        netReceive = S.nNet, refsMortesCles = S.nDeadK, refsMortesValeurs = S.nDeadV,
        tailles = S.SZ, codeMesure = jFuncinfo ~= nil, arch = jit and jit.arch or "?",
        arrete = S.stopped or nil,
    }
    return P
end

local function byBytes(a, b) return a[2].b > b[2].b end

local function photoReport(P, nTop, S)
    local labs = {}
    for sName, r in pairs(P.labels) do labs[#labs + 1] = { sName, r } end
    table.sort(labs, byBytes)
    if S then pause(S) end

    local top = {}
    for i = 1, mMin(#labs, nTop) do
        local sName, r = labs[i][1], labs[i][2]
        local nDead = r.mk + r.mv
        top[i] = {
            nom = sanitize(sName), addon = sanitize(r.a), mo = mo(r.b),
            tables = mo(r.tb), chaines = mo(r.sb), fonctions = mo(r.fb), userdata = mo(r.ub),
            objets = r.n, nbTables = r.t, refsMortes = nDead > 0 and nDead or nil,
        }
    end

    local byAddon, byGrp, dead = {}, {}, {}
    for _, e in ipairs(labs) do
        local sName, r = e[1], e[2]
        local a = byAddon[r.a]
        if not a then a = { addon = sanitize(r.a), b = 0, libelles = 0 } byAddon[r.a] = a end
        a.b, a.libelles = a.b + r.b, a.libelles + 1
        if r.g then
            local g = byGrp[r.g]
            if not g then
                g = { nom = sanitize(r.g), b = 0, nb = P.cnt[r.g] or 0, caches = P.cnt[r.g .. " [cache]"] }
                byGrp[r.g] = g
            end
            g.b = g.b + r.b
        end
        if r.mk + r.mv > 0 then
            dead[#dead + 1] = { nom = sanitize(sName), addon = sanitize(r.a), cles = r.mk, valeurs = r.mv, mo = mo(r.b) }
        end
    end

    local addons = {}
    for _, a in pairs(byAddon) do addons[#addons + 1] = a end
    table.sort(addons, function(x, y) return x.b > y.b end)
    for i = #addons, 41, -1 do addons[i] = nil end
    for _, a in ipairs(addons) do a.mo, a.b = mo(a.b), nil end

    local groupes = {}
    for _, g in pairs(byGrp) do groupes[#groupes + 1] = g end
    table.sort(groupes, function(x, y) return x.b > y.b end)
    for i = #groupes, 61, -1 do groupes[i] = nil end
    for _, g in ipairs(groupes) do
        g.mo = mo(g.b)
        g.parObjetKo = g.nb > 0 and mRound(g.b / g.nb / 1024, 2) or nil
        g.b = nil
    end

    table.sort(dead, function(x, y) return x.cles + x.valeurs > y.cles + y.valeurs end)
    for i = #dead, 41, -1 do dead[i] = nil end

    local grosses = {}
    for sPath, r in pairs(P.tabs) do
        grosses[#grosses + 1] = { chemin = sanitize(sPath), entrees = r.e, tables = r.nb, ko = mRound(r.ko), refsMortes = r.m > 0 and r.m or nil }
    end
    table.sort(grosses, function(x, y) return x.entrees > y.entrees end)
    for i = #grosses, 41, -1 do grosses[i] = nil end
    if S then pause(S) end

    local hooks, timers = {}, {}
    for sName, n in pairs(P.cnt) do
        if sSub(sName, 1, 5) == "hook " then hooks[#hooks + 1] = { nom = sanitize(sName), nb = n }
        elseif sSub(sName, 1, 6) == "timer " then timers[#timers + 1] = { nom = sanitize(sName), nb = n } end
    end
    table.sort(hooks, function(x, y) return x.nb > y.nb end)
    table.sort(timers, function(x, y) return x.nb > y.nb end)
    for i = #hooks, 41, -1 do hooks[i] = nil end
    for i = #timers, 21, -1 do timers[i] = nil end

    local code = {}
    for a, c in pairs(P.code) do code[#code + 1] = { addon = sanitize(a), mo = mo(c.b), fonctions = c.n } end
    table.sort(code, function(x, y) return x.mo > y.mo end)
    for i = #code, 31, -1 do code[i] = nil end

    return {
        meta = P.meta,
        top = top,             -- plus gros libelles (chemin qui atteint la memoire en premier)
        addons = addons,
        groupes = groupes,     -- par classe : entite / csent (ClientsideModel) / vgui, nombre et Mo
        refsMortes = dead,     -- tables qui gardent des entites disparues (cles / valeurs)
        grosses = grosses,     -- tables d'au moins 200 entrees, par chemin
        hooks = hooks,         -- familles de hooks les plus nombreuses
        timers = timers,       -- timers crees pendant l'attente (mode comparer), encore actifs
        code = code,
    }
end

--------------------------------------------------------------------------
-- Mode comparer : creations notees pendant l'attente
--------------------------------------------------------------------------

-- 1er appelant hors profiler, de preference hors "gmod (base)" (vgui.Create
-- appele par DFrame:Init -> on remonte jusqu'a l'addon)
local function caller()
    local sFirst, sFirstA
    for lvl = 2, 14 do
        local d = dGetinfo(lvl, "Sl")
        if not d then break end
        if d.what ~= "C" then
            local src = srcOf(d)
            if not sFind(src, "sunseteasy_profiler", 1, true) then
                local sA = addonFromSource(src)
                local s = trimSource(src) .. ":" .. (d.currentline or 0)
                if sA ~= "gmod (base)" then return sanitize(s), sA end
                sFirst, sFirstA = sFirst or s, sFirstA or sA
            end
        end
    end
    return sanitize(sFirst or "?"), sFirstA or "?"
end

local function watch()
    local W = { on = true, rec = {}, nRec = 0, wraps = {} }
    SProf._MemTimerFns = SProf._MemTimerFns or setmetatable({}, { __mode = "k" })
    local TF = SProf._MemTimerFns

    local function rec(sGenre, xNom, oObj)
        local sSrc, sAddon = caller()
        local sKey = sGenre .. "|" .. sSrc
        local r = W.rec[sKey]
        if not r then
            if W.nRec >= APPEL_MAX then
                sKey, sSrc, sAddon = sGenre .. "|autres", "autres appelants", "?"
                r = W.rec[sKey]
            end
            if not r then
                r = { genre = sGenre, src = sSrc, addon = sAddon, appels = 0, nNoms = 0, noms = {},
                    objs = setmetatable({}, { __mode = "k" }) }
                W.rec[sKey] = r
                W.nRec = W.nRec + 1
            end
        end
        r.appels = r.appels + 1
        local tn = mType(xNom)
        if tn == "string" or tn == "number" then
            xNom = mTostring(xNom)
            if r.nNoms < NOMS_MAX and not r.noms[xNom] then r.noms[xNom], r.nNoms = true, r.nNoms + 1 end
        elseif xNom ~= nil then
            oObj = oObj or xNom -- identifiant objet (entite...) : garde en cle faible, ne retient rien
        end
        if oObj ~= nil then r.objs[oObj] = true end
    end

    local function install(tbl, k, fnMake)
        local orig = istable(tbl) and tbl[k]
        if mType(orig) ~= "function" then return end
        local w = fnMake(orig)
        W.wraps[#W.wraps + 1] = { tbl, k, orig, w }
        tbl[k] = w
    end
    -- Fonction qui cree un objet : appel d'abord, note ensuite (bObj : garde
    -- l'objet en cle faible pour compter les vivants a la fin)
    local function post(sGenre, bObj)
        return function(orig)
            return function(a, ...)
                local o = orig(a, ...)
                if W.on then pcall(rec, sGenre, a, bObj and o or nil) end
                return o
            end
        end
    end
    -- Fonction qui enregistre un nom : note d'abord, appel ensuite
    local function pre(sGenre)
        return function(orig)
            return function(a, ...)
                if W.on then pcall(rec, sGenre, a) end
                return orig(a, ...)
            end
        end
    end

    install(vgui, "Create", function(orig)
        return function(sCls, ...)
            local p = orig(sCls, ...)
            if W.on then pcall(rec, "vgui.Create " .. mTostring(sCls), nil, p) end
            return p
        end
    end)
    install(_G, "ClientsideModel", post("ClientsideModel", true))
    install(_G, "ClientsideRagdoll", post("ClientsideRagdoll", true))
    install(ents, "CreateClientProp", post("ents.CreateClientProp", true))
    install(ents, "CreateClientside", post("ents.CreateClientside", true))
    install(_G, "CreateMaterial", post("CreateMaterial", false))
    install(_G, "GetRenderTarget", post("GetRenderTarget", false))
    install(_G, "GetRenderTargetEx", post("GetRenderTargetEx", false))
    install(surface, "CreateFont", pre("surface.CreateFont"))
    install(hook, "Add", function(orig)
        return function(sEv, id, ...)
            if W.on then pcall(rec, "hook.Add " .. mTostring(sEv), id) end
            return orig(sEv, id, ...)
        end
    end)
    install(timer, "Create", function(orig)
        return function(sName, nDelay, nReps, fn, ...)
            if W.on then
                pcall(rec, "timer.Create", sName)
                if mType(fn) == "function" then TF[fn] = sName end
            end
            return orig(sName, nDelay, nReps, fn, ...)
        end
    end)
    return W
end

-- Retire les enveloppes ; si un autre code a enveloppe par-dessus (capture
-- client...), la notre reste en place mais ne fait plus que passer la main
local function unwatch(W)
    W.on = false
    for i = #W.wraps, 1, -1 do
        local w = W.wraps[i]
        if w[1][w[2]] == w[4] then w[1][w[2]] = w[3] end
    end
end

-- Encore vivants a la fin de l'attente ? (materiaux, polices, render targets :
-- jamais liberes avant la fin de la partie, tous comptent)
local function vivants(W, S)
    local tH = hook.GetTable and hook.GetTable() or {}
    local i = 0
    for _, r in pairs(W.rec) do
        i = i + 1
        pause(S, i)
        local n
        if sSub(r.genre, 1, 9) == "hook.Add " then
            local tEv = tH[sSub(r.genre, 10)]
            n = 0
            if istable(tEv) then
                for id in pairs(r.noms) do if tEv[id] ~= nil then n = n + 1 end end
                for id in pairs(r.objs) do if tEv[id] ~= nil then n = n + 1 end end
            end
        elseif r.genre == "timer.Create" then
            n = 0
            for sName in pairs(r.noms) do if timer.Exists(sName) then n = n + 1 end end
        elseif sSub(r.genre, 1, 11) == "vgui.Create" or sFind(r.genre, "Client", 1, true) then
            n = 0
            for o in pairs(r.objs) do if IsValid(o) then n = n + 1 end end
        end
        r.vivants = n
    end
end

local function diffReport(A, B, W, S)
    local rows = {}
    for sName, b in pairs(B.labels) do
        local a = A.labels[sName]
        rows[#rows + 1] = { nom = sName, a = b.a, b0 = a and a.b or 0, b1 = b.b, dn = b.n - (a and a.n or 0),
            dt = b.t - (a and a.t or 0), m0 = a and (a.mk + a.mv) or 0, m1 = b.mk + b.mv }
    end
    for sName, a in pairs(A.labels) do
        if not B.labels[sName] then
            rows[#rows + 1] = { nom = sName, a = a.a, b0 = a.b, b1 = 0, dn = -a.n, dt = -a.t, m0 = a.mk + a.mv, m1 = 0 }
        end
    end
    pause(S)

    local function out(r)
        local sFile = r.nom:match("^(.-) > ")
        return {
            nom = sanitize(r.nom), addon = sanitize(r.a), avantMo = mo(r.b0), apresMo = mo(r.b1),
            deltaMo = mo(r.b1 - r.b0), deltaKo = mRound((r.b1 - r.b0) / 1024), deltaObjets = r.dn, deltaTables = r.dt,
            refsMortes = r.m1 > 0 and r.m1 or nil, deltaRefsMortes = r.m1 ~= r.m0 and (r.m1 - r.m0) or nil,
            -- meme fichier : ses net.Receive / hooks (qui remplit cette table ?)
            net = sFile and B.netFile[sFile] or nil, hooks = sFile and B.hookFile[sFile] or nil,
        }
    end

    table.sort(rows, function(x, y) return x.b1 - x.b0 > y.b1 - y.b0 end)
    local grossiMo, diminue = {}, {}
    for i = 1, mMin(#rows, 40) do
        if rows[i].b1 - rows[i].b0 <= 0 then break end
        grossiMo[i] = out(rows[i])
    end
    for i = #rows, math.max(#rows - 14, 1), -1 do
        if rows[i].b1 - rows[i].b0 >= 0 then break end
        diminue[#diminue + 1] = out(rows[i])
    end
    pause(S)
    table.sort(rows, function(x, y) return x.dn > y.dn end)
    local grossiObjets = {}
    for i = 1, mMin(#rows, 40) do
        if rows[i].dn <= 0 then break end
        grossiObjets[i] = out(rows[i])
    end
    rows = nil
    pause(S)

    -- Par addon
    local tA = {}
    for _, r in pairs(A.labels) do tA[r.a] = (tA[r.a] or 0) - r.b end
    for _, r in pairs(B.labels) do tA[r.a] = (tA[r.a] or 0) + r.b end
    local addons = {}
    for a, d in pairs(tA) do if d ~= 0 then addons[#addons + 1] = { addon = sanitize(a), d = d } end end
    table.sort(addons, function(x, y) return x.d > y.d end)
    for i = #addons, 31, -1 do addons[i] = nil end
    for _, r in ipairs(addons) do r.deltaMo, r.d = mo(r.d), nil end
    pause(S)

    -- Compteurs : entites, csent, panneaux (et caches), hooks, timers
    local tG = {}
    for _, r in pairs(A.labels) do if r.g then tG[r.g] = (tG[r.g] or 0) - r.b end end
    for _, r in pairs(B.labels) do if r.g then tG[r.g] = (tG[r.g] or 0) + r.b end end
    local compteurs = {}
    local function cmp(sName, n0, n1)
        if n0 == n1 then return end
        compteurs[#compteurs + 1] = { nom = sanitize(sName), avant = n0, apres = n1, delta = n1 - n0,
            deltaMo = tG[sName] and mo(tG[sName]) or nil }
    end
    for sName, n1 in pairs(B.cnt) do cmp(sName, A.cnt[sName] or 0, n1) end
    for sName, n0 in pairs(A.cnt) do if not B.cnt[sName] then cmp(sName, n0, 0) end end
    table.sort(compteurs, function(x, y) return x.delta > y.delta end)
    for i = #compteurs, 61, -1 do compteurs[i] = nil end
    pause(S)

    -- Grosses tables qui grossissent
    local tables = {}
    for sPath, rb in pairs(B.tabs) do
        local ra = A.tabs[sPath]
        local d = rb.e - (ra and ra.e or 0)
        if d > 0 then
            tables[#tables + 1] = { chemin = sanitize(sPath), avant = ra and ra.e or nil, nouvelle = not ra or nil,
                apres = rb.e, delta = d, tables = rb.nb, refsMortes = rb.m > 0 and rb.m or nil }
        end
    end
    table.sort(tables, function(x, y) return x.delta > y.delta end)
    for i = #tables, 41, -1 do tables[i] = nil end
    pause(S)

    -- Creations pendant l'attente
    vivants(W, S)
    local creations = {}
    for _, r in pairs(W.rec) do
        creations[#creations + 1] = { genre = sanitize(r.genre), appelant = r.src, addon = sanitize(r.addon),
            appels = r.appels, nomsDifferents = r.nNoms > 0 and r.nNoms or nil, nomsPlafond = r.nNoms >= NOMS_MAX or nil,
            vivants = r.vivants }
    end
    table.sort(creations, function(x, y)
        return (x.vivants or x.nomsDifferents or x.appels) > (y.vivants or y.nomsDifferents or y.appels)
    end)
    for i = #creations, 61, -1 do creations[i] = nil end
    pause(S)

    local nMin = math.max((B.t0 - A.t0) / 60, 0.01)
    return {
        meta = {
            mode = "comparer", minutes = mRound(nMin, 1),
            deltaRecenseMo = mo(B.totalB - A.totalB), deltaTasMo = mo(B.heapB - A.heapB),
            recenseMoParMinute = mRound((B.totalB - A.totalB) / 1048576 / nMin, 2),
            tasMoParMinute = mRound((B.heapB - A.heapB) / 1048576 / nMin, 2),
            photo1 = A.meta, photo2 = B.meta,
        },
        grossiMo = grossiMo,         -- libelles qui ont le plus grossi (Mo)
        grossiObjets = grossiObjets, -- libelles qui ont gagne le plus d'objets
        diminue = diminue,
        addons = addons,
        compteurs = compteurs,       -- nombre d'entites / csent / panneaux / hooks / timers
        tables = tables,             -- tables de 200+ entrees qui grossissent
        creations = creations,       -- appels notes pendant l'attente, et combien vivent encore
        apres = photoReport(B, 40, S),
    }
end

--------------------------------------------------------------------------
-- Travail en cours (de CETTE version du fichier)
--------------------------------------------------------------------------

local Job = nil

local function say(sMsg, bErr)
    print("[SProf] " .. sMsg)
    chat.AddText(Color(255, 177, 85), "[Profiler] ", bErr and Color(255, 93, 108) or color_white, sMsg)
end

local function sayLine(sMsg)
    print("[SProf]    " .. sMsg)
    chat.AddText(Color(170, 170, 170), "   " .. sMsg)
end

local function endJob()
    local J = Job
    Job = nil
    hook.Remove("Think", "SProfMemCl")
    timer.Remove("SProfMemClAttente")
    if J and J.W then unwatch(J.W) end
    if J and SProf.MemCl == J.pub then SProf.MemCl = nil end
end

local function stopJob()
    if not Job then
        if SProf.MemCl then SProf.MemCl = nil end
        return
    end
    endJob()
    say("Mémoire du jeu : arrêté.")
end

local function step()
    local J = Job
    local S = J and J.S
    if not S then hook.Remove("Think", "SProfMemCl") return end

    local t = SysTime()
    S.deadline = t + S.budget
    S.frames = S.frames + 1
    local ok, err = coResume(S.co)
    if not ok then
        say("Mémoire du jeu : recensement interrompu (erreur) : " .. tostring(err), true)
        endJob()
        return
    end
    if coStatus(S.co) == "dead" then
        hook.Remove("Think", "SProfMemCl")
        J.S = nil
        local res = S.result
        -- Libere tout de suite les listes d'objets vus (le GC rendra la memoire)
        S.sets, S.cur, S.strs, S.qh, S.qt, S.heads, S.headRec, S.lab, S.labByName, S.protos, S.fnAddon =
            nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
        local ok2, err2 = pcall(J.fnDone, res)
        if not ok2 then
            say("Mémoire du jeu : erreur du rapport : " .. tostring(err2), true)
            endJob()
        end
        return
    end

    -- Garde-fous : duree et memoire -> on finit avec ce qui est deja parcouru
    if not S.stopNow and (t - S.t0 > 600 or mcCg("count") > S.heap0 + S.memMaxKo) then
        S.stopNow = true
        say("Mémoire du jeu : recensement trop long ou trop gourmand, rapport partiel.", true)
    end
    if t >= S.nextMsg then
        S.nextMsg = t + 20
        say(("Mémoire du jeu : %d objets parcourus, %d en attente, %d s."):format(S.done, S.qLen, t - S.t0))
    end
end

local function census(fnPost, fnDone)
    local S = {
        t0 = SysTime(), frames = 0, done = 0, nextMsg = SysTime() + 20,
        budget = cfgBudget(), deadline = 0, heap0 = mcCg("count"),
        -- 32 bits : peu de marge avant "not enough memory"
        memMaxKo = ((jit and jit.arch == "x86") and 150 or 300) * 1024,
        sets = {}, nSets = 1, curN = 0,
        strs = {}, lab = {}, labByName = {}, heads = {}, headRec = {}, cnt = {}, tabs = {},
        fnAddon = {}, netFile = {}, hookFile = {}, code = {}, protos = {}, codeB = 0,
        qLen = 0, qMax = 0, qi = 0, partial = 0,
        nTab = 0, nFn = 0, nStr = 0, nUd = 0, nThread = 0, nEnts = 0, nCs = 0, nPanels = 0, nPanHid = 0,
        nHooks = 0, nHookLab = 0, nTimers = 0, nNet = 0, nDeadK = 0, nDeadV = 0,
    }
    S.cur = tNew and tNew(0, OBJ_CHUNK) or {}
    S.sets[1] = S.cur
    for i = 1, STR_SHARDS do S.strs[i], S.protos[i] = {}, {} end
    S.qh = newQChunk()
    S.qt = S.qh
    S.SZ = calibrate()

    S.co = coCreate(function()
        run(S)
        S.result = fnPost(photo(S), S)
    end)

    -- L'etat du recensement et du mode comparer ne se compte pas lui-meme :
    -- marque "deja vu" avant le parcours
    local W = Job.W
    for _, t in pairs({ S, S.sets, S.cur, S.strs, S.lab, S.labByName, S.heads, S.headRec, S.cnt, S.tabs,
        S.fnAddon, S.netFile, S.hookFile, S.code, S.protos, S.SZ, Job, Job.pub, Job.A, W, SProf._MemTimerFns }) do
        mark(S, t)
    end
    mark(S, S.co)

    Job.S, Job.fnDone = S, fnDone
    if W then W.on = false end -- notre propre hook.Add ne compte pas
    hook.Add("Think", "SProfMemCl", step)
    if W then W.on = true end
end

local function newJob(sMode)
    Job = { mode = sMode }
    Job.pub = { mode = sMode, version = MEMCL_VERSION, stop = stopJob, t0 = SysTime() }
    SProf.MemCl = Job.pub
end

local function printTop(R)
    for i = 1, mMin(#R.top, 25) do
        local t = R.top[i]
        print(("[SProf] %2d. %8.2f Mo  %-60s %s"):format(i, t.mo, sSub(t.nom, 1, 60), t.addon))
    end
end

local function startPhoto()
    newJob("photo")
    say(("Mémoire du jeu : recensement lancé (tas %s Mo, %s ms par image). Compter 10 à 30 s.")
        :format(mo(mcCg("count") * 1024), cfgBudget() * 1000))
    census(function(P, S) return photoReport(P, 100, S) end, function(R)
        saveExtraReport("memoire_client", util.TableToJSON(R))
        local m = R.meta
        say(("Mémoire du jeu : %s Mo recensés (tas %s Mo), %d panneaux (%d cachés), %d csent, %d refs à des entités disparues. Les plus gros :")
            :format(m.totalMo, m.tasDebutMo, m.panneaux, m.panneauxCaches, m.csents, m.refsMortesCles + m.refsMortesValeurs))
        for i = 1, mMin(5, #R.top) do sayLine(("%s Mo  %s"):format(R.top[i].mo, R.top[i].nom)) end
        printTop(R)
        endJob()
    end)
end

local function startCompare(nWait)
    newJob("comparer")
    local J = Job
    say(("Fuite du jeu : 1er recensement, puis %s min de jeu, puis le 2e. Pour arrêter : reclique sur « Fuite jeu »."):format(mRound(nWait / 60, 1)))
    census(function(P) return P end, function(A)
        if Job ~= J then return end
        J.A = A
        J.W = watch()
        say(("Fuite du jeu : 1re photo %s Mo (tas %s Mo). 2e dans %s min : joue normalement.")
            :format(A.meta.totalMo, A.meta.tasDebutMo, mRound(nWait / 60, 1)))
        timer_Create("SProfMemClAttente", nWait, 1, function()
            if Job ~= J then return end
            say("Fuite du jeu : 2e recensement...")
            census(function(B, S) return diffReport(A, B, J.W, S) end, function(R)
                saveExtraReport("memoire_client_comparer", util.TableToJSON(R))
                local m = R.meta
                say(("Fuite du jeu sur %s min : %+.2f Mo recensés (%+.2f Mo/min), tas %s -> %s Mo. Ce qui a grossi :")
                    :format(m.minutes, m.deltaRecenseMo, m.recenseMoParMinute, m.photo1.tasDebutMo, m.photo2.tasDebutMo))
                if m.recenseMoParMinute < 0.5 and m.tasMoParMinute > 2 then
                    -- Le tas compte aussi les dechets pas encore ramasses : s'il monte
                    -- sans la memoire vivante, ce n'est pas une fuite Lua
                    sayLine("La mémoire vivante ne grossit presque pas : la hausse du tas vient des déchets pas encore ramassés, pas d'une fuite Lua.")
                end
                for i = 1, mMin(5, #R.grossiMo) do
                    local g = R.grossiMo[i]
                    sayLine(("%+.2f Mo  %+d objets  %s (%s)"):format(g.deltaMo, g.deltaObjets, g.nom, g.addon))
                end
                for i = 1, mMin(3, #R.compteurs) do
                    local c = R.compteurs[i]
                    if c.delta > 0 then sayLine(("+%d  %s (%d -> %d)"):format(c.delta, c.nom, c.avant, c.apres)) end
                end
                for i = 1, mMin(3, #R.creations) do
                    local c = R.creations[i]
                    if c.vivants and c.vivants > 0 then
                        sayLine(("%d encore vivants / %d appels  %s  %s"):format(c.vivants, c.appels, c.genre, c.appelant))
                    end
                end
                for i = 6, mMin(25, #R.grossiMo) do
                    local g = R.grossiMo[i]
                    print(("[SProf]    %+.2f Mo  %+d objets  %s (%s)"):format(g.deltaMo, g.deltaObjets, g.nom, g.addon))
                end
                endJob()
            end)
        end)
    end)
end

-- Point d'entree (panel !perf, console). Re-clic pendant un travail : arret,
-- y compris d'un travail lance par une version precedente du fichier.
function SProf.MemoireJeu(sMode, nMinutes)
    local pub = SProf.MemCl
    if pub then
        if isfunction(pub.stop) then
            local ok = pcall(pub.stop)
            if not ok then SProf.MemCl = nil end
        else
            SProf.MemCl = nil
        end
        if SProf.MemCl == pub then SProf.MemCl = nil end
        return
    end
    if SProf.ClientActive then
        say("Capture client en cours : relance la mémoire du jeu après.", true)
        return
    end
    if sMode == "comparer" then
        startCompare(math.Clamp(mFloor((tonumber(nMinutes) or 5) * 60), 60, 600))
    else
        startPhoto()
    end
end

concommand.Add("sunset_profiler_memoire_client", function(_, _, tArgs)
    local pLocal = LocalPlayer()
    if not (IsValid(pLocal) and SProf.Config.AllowedGroups[pLocal:GetUserGroup()]) then return end
    if tArgs[1] == "stop" then
        if SProf.MemCl then SProf.MemoireJeu() end
    elseif tArgs[1] == "comparer" then
        if not SProf.MemCl then SProf.MemoireJeu("comparer", tonumber(tArgs[2]) or 5) end
    elseif not SProf.MemCl then
        SProf.MemoireJeu("photo")
    end
end)

end
chargerMemoireJeu()

