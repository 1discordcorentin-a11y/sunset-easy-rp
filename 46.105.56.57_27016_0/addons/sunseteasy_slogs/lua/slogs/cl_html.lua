-- oink.industries
-- lua source: addons/sunseteasy_slogs/lua/slogs/cl_html.lua
--[[
    Sunset Logs - la page HTML du panneau (clients 64 bits), dans le style des menus Sunset (F4)

    Chargée par cl_menu_html.lua : __PAYLOAD__ est remplacé par l'état de départ (JSON).
    Le JS parle au Lua par l'objet « slogs » (DHTML:AddFunction), le Lua au JS par SL.* :
      SL.recu(nom)   lit window.__sl (JSON envoyé en morceaux) et appelle SL[nom](données)
      SL.t(...)      15 fois par seconde pendant un replay : temps, lecture, vitesse, caméra
      SL.echap()     Échap : ferme le menu ouvert, la recherche avancée ou le replay
    Texte enrichi : les codes \1 à \6 arrivent en caractères U+E001 à U+E006.
]]

SLogs = SLogs or {}
SLogs.HTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{--bg0:#0a0d1c;--bg1:#0f1326;--card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);--stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);--txt:#eef0ff;--txt2:#d6daf0;--muted:#9aa0c3;--muted2:#6e7494;--acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;--grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);--green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;font-size:.8rem}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit;font-size:inherit}
input{font-family:inherit;-webkit-user-select:text;user-select:text}
::-webkit-scrollbar{width:.45rem;height:.45rem}::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:fIn .25s ease forwards}
@keyframes fIn{to{opacity:1}}
#win{position:absolute;left:50%;top:50%;width:80rem;height:47rem;transform:translate(-50%,-50%);display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:pop .3s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes pop{0%{opacity:0;transform:translate(-50%,-48%) scale(.95)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.13),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.11),transparent 65%);pointer-events:none}
body.closing #dim{animation:fOut .2s ease forwards}body.closing #win{animation:popOut .2s ease forwards}
@keyframes fOut{to{opacity:0}}@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.96)}}
/* ---------- colonne des catégories ---------- */
#side{width:15.5rem;flex-shrink:0;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;position:relative;z-index:2}
#brand{display:flex;align-items:center;gap:.7rem;padding:1.15rem 1.1rem .9rem}
#brand .ico{width:2.4rem;height:2.4rem;border-radius:.75rem;background:var(--grad);display:flex;align-items:center;justify-content:center;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35);flex-shrink:0}
#brand .ico svg{width:1.3rem;height:1.3rem;color:#fff}
#brand b{display:block;font-size:1.05rem;font-weight:800}
#brand span{font-size:.62rem;color:var(--muted);font-weight:800;letter-spacing:.18em;text-transform:uppercase}
#srv{margin-left:auto;font-size:.6rem;font-weight:800;letter-spacing:.08em;padding:.25rem .5rem;border-radius:.45rem;background:rgba(46,230,168,.14);color:var(--green);border:1px solid rgba(46,230,168,.3)}
#srv.dev{background:rgba(255,194,75,.14);color:var(--gold);border-color:rgba(255,194,75,.35)}
#mods{flex:1;overflow-y:auto;padding:.2rem .8rem .8rem}
.grp{font-size:.6rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);margin:1rem .55rem .4rem}
.mod{display:flex;align-items:center;gap:.6rem;padding:.55rem .65rem;border-radius:.6rem;color:var(--muted);font-weight:700;font-size:.8rem;cursor:pointer;transition:background .12s,color .12s;margin-bottom:.12rem;position:relative}
.mod:hover{color:var(--txt);background:var(--card2)}
.mod .dot{width:.55rem;height:.55rem;border-radius:50%;flex-shrink:0}
.mod .n{margin-left:auto;font-size:.68rem;font-weight:700;color:var(--muted2)}
.mod.on{color:#fff}
.mod.on:before{content:'';position:absolute;left:0;top:.45rem;bottom:.45rem;width:.18rem;border-radius:.2rem;background:var(--c)}
.mod.on .n{color:var(--txt2)}
.mod.all.on{background:var(--grad);box-shadow:0 .4rem 1.3rem rgba(255,99,79,.3)}
.mod.all.on:before{display:none}.mod.all.on .n{color:#fff}
#aide{padding:.8rem 1.1rem 1.1rem;font-size:.66rem;color:var(--muted2);line-height:1.5;border-top:1px solid var(--stroke)}
#aide b{color:var(--muted)}
/* ---------- partie principale ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.4rem;flex-shrink:0;display:flex;align-items:center;gap:.8rem;padding:0 1.3rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#tAv{width:2.3rem;height:2.3rem;border-radius:50%;overflow:hidden;flex-shrink:0;display:none;background:var(--card2);align-items:center;justify-content:center;font-weight:800;font-size:.8rem;border:2px solid rgba(255,177,85,.6)}
#tAv img{width:100%;height:100%;object-fit:cover}
#tTxt{flex:1;min-width:0}
#tTitre{font-size:1.2rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tSous{font-size:.72rem;color:var(--muted);font-weight:600;margin-top:.1rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.live{display:flex;align-items:center;gap:.5rem;padding:.5rem .85rem;border-radius:.65rem;background:rgba(46,230,168,.1);border:1px solid rgba(46,230,168,.3);color:var(--green);font-weight:800;font-size:.74rem;white-space:nowrap}
.live i{width:.5rem;height:.5rem;border-radius:50%;background:var(--green);box-shadow:0 0 .6rem var(--green);animation:pulse 1.4s ease-in-out infinite}
@keyframes pulse{50%{opacity:.25}}
.btn{display:inline-flex;align-items:center;justify-content:center;gap:.45rem;padding:.55rem .9rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);font-weight:700;font-size:.76rem;color:var(--txt2);white-space:nowrap;transition:all .12s}
.btn:hover{color:#fff;border-color:var(--stroke2);background:rgba(255,255,255,.1)}
.btn.on{background:var(--grad);border-color:transparent;color:#fff;box-shadow:0 .3rem 1rem rgba(255,99,79,.3)}
.btn.plein{background:var(--grad);border-color:transparent;color:#fff}
.btn svg{width:.95rem;height:.95rem}
.icoBtn{width:2.3rem;height:2.3rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;flex-shrink:0;transition:all .12s}
.icoBtn svg{width:1rem;height:1rem}
#close:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}
#bar{display:flex;gap:.6rem;padding:.9rem 1.3rem .5rem;position:relative}
.search{flex:1;display:flex;align-items:center;gap:.55rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:0 .85rem;height:2.5rem;transition:border-color .15s}
.search:focus-within{border-color:rgba(255,177,85,.55)}
.search svg{width:1rem;height:1rem;color:var(--muted);flex-shrink:0}
.search input{flex:1;min-width:0;background:transparent;border:none;outline:none;color:var(--txt);font-size:.82rem;font-weight:600}
.search input::placeholder{color:var(--muted2)}
#per{height:2.5rem;min-width:6.5rem}
#sug{position:absolute;left:1.3rem;top:3.5rem;width:22rem;background:#171c38;border:1px solid var(--stroke2);border-radius:.75rem;padding:.3rem;box-shadow:0 1rem 2.5rem rgba(0,0,0,.55);z-index:20;display:none}
.sg{display:flex;align-items:center;gap:.6rem;padding:.45rem .55rem;border-radius:.55rem;cursor:pointer}
.sg:hover,.sg.sel{background:var(--card2)}
.sg b{font-size:.8rem;flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.sg span{font-size:.7rem;font-weight:700}
.av{width:1.7rem;height:1.7rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;font-size:.62rem;font-weight:800;color:var(--muted);overflow:hidden;flex-shrink:0}
.av img{width:100%;height:100%;object-fit:cover}
#chips{display:flex;flex-wrap:wrap;gap:.4rem;padding:0 1.3rem .55rem;min-height:2.1rem;align-items:center}
.chip{display:inline-flex;align-items:center;gap:.45rem;padding:.3rem .45rem .3rem .7rem;border-radius:2rem;font-size:.72rem;font-weight:700;background:var(--cb);border:1px solid var(--cc);cursor:pointer}
.chip i{font-style:normal;width:1.1rem;height:1.1rem;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:.62rem;background:rgba(0,0,0,.25);color:var(--muted)}
.chip:hover i{background:var(--red);color:#fff}
.hint{font-size:.72rem;color:var(--muted2);font-weight:600}
/* ---------- liste ---------- */
#list{flex:1;min-height:0;overflow-y:auto;padding:0 1rem 0 1.3rem}
.row{display:flex;align-items:flex-start;gap:.8rem;padding:.55rem .7rem;border-radius:.55rem;position:relative}
.row:nth-child(even){background:rgba(255,255,255,.035)}
.row:hover{background:rgba(255,255,255,.075)}
.row.neuf{animation:neuf 3.5s ease-out}
@keyframes neuf{0%{background:rgba(46,230,168,.22)}100%{}}
.tm{width:4.6rem;flex-shrink:0;font-size:.72rem;font-weight:600;color:var(--muted);padding-top:.12rem;font-variant-numeric:tabular-nums}
.tag{width:7.2rem;flex-shrink:0;font-size:.64rem;font-weight:800;padding:.22rem .5rem;border-radius:.4rem;text-align:center;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tx{flex:1;min-width:0;font-size:.8rem;line-height:1.5;color:var(--txt2);font-weight:500;word-wrap:break-word;-webkit-user-select:text;user-select:text}
.pl{font-weight:800;color:#fff;cursor:pointer;border-radius:.25rem}
.pl:hover{color:var(--acc1);text-decoration:underline}
.jb{color:var(--muted);font-size:.72rem;font-weight:600}
.k4{color:var(--acc1);font-weight:700}.k5{color:var(--green);font-weight:800}.k6{color:var(--red);font-weight:700}
.rv{flex-shrink:0;padding:.3rem .65rem;border-radius:.5rem;background:var(--grad);color:#fff;font-weight:800;font-size:.68rem;white-space:nowrap;box-shadow:0 .2rem .8rem rgba(255,99,79,.25)}
.rv:hover{filter:brightness(1.12)}
#vide{padding:4rem 1rem;text-align:center;color:var(--muted);font-weight:700;font-size:.95rem;display:none}
#vide small{display:block;margin-top:.4rem;font-size:.75rem;color:var(--muted2);font-weight:600}
#foot{height:2.3rem;flex-shrink:0;display:flex;align-items:center;gap:.6rem;padding:0 1.3rem;border-top:1px solid var(--stroke);font-size:.68rem;color:var(--muted2);font-weight:600}
#foot .r{margin-left:auto;color:var(--acc1)}
/* ---------- menu, bulle ---------- */
#menu{position:absolute;z-index:50;min-width:15rem;background:#171c38;border:1px solid var(--stroke2);border-radius:.75rem;padding:.3rem;box-shadow:0 1rem 2.5rem rgba(0,0,0,.6);display:none}
#menu .mh{padding:.45rem .6rem .35rem;font-size:.66rem;font-weight:800;color:var(--muted2);letter-spacing:.08em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:20rem}
#menu .mi{display:flex;align-items:center;gap:.55rem;padding:.5rem .6rem;border-radius:.5rem;font-size:.78rem;font-weight:700;color:var(--txt2);cursor:pointer;white-space:nowrap}
#menu .mi:hover{background:var(--card2);color:#fff}
#menu .mi.fort{color:var(--acc1)}
#menu .ms{height:1px;background:var(--stroke);margin:.3rem .2rem}
#toast{position:absolute;left:50%;bottom:2rem;transform:translateX(-50%);background:#2a1420;border:1px solid rgba(255,93,108,.5);color:#ffd4d8;padding:.7rem 1.1rem;border-radius:.7rem;font-weight:700;font-size:.8rem;z-index:60;display:none;box-shadow:0 1rem 2.5rem rgba(0,0,0,.5)}
/* ---------- recherche avancée ---------- */
#adv{position:absolute;left:0;right:0;top:4.4rem;bottom:0;background:linear-gradient(160deg,#121733,#0d1024);z-index:15;padding:1.4rem 1.6rem;overflow-y:auto;display:none}
#adv h2{font-size:1.15rem;font-weight:800;margin-bottom:1.1rem}
.fl{margin-bottom:1rem;max-width:44rem}
.fl label{display:block;font-size:.78rem;font-weight:800;margin-bottom:.4rem}
.fl label small{color:var(--muted2);font-weight:600;margin-left:.4rem}
.fl .ln{display:flex;gap:.5rem;align-items:center}
.inp{flex:1;height:2.3rem;background:var(--card);border:1px solid var(--stroke);border-radius:.6rem;padding:0 .75rem;color:var(--txt);font-size:.8rem;font-weight:600;outline:none}
.inp:focus{border-color:rgba(255,177,85,.55)}
.inp.err{border-color:var(--red)}
.inp.court{flex:0 0 5.5rem;text-align:center}
select.inp{flex:0 0 13rem;cursor:pointer}
select.inp option{background:#151a33}
.pills{display:flex;flex-wrap:wrap;gap:.4rem}
.pill{padding:.38rem .75rem;border-radius:2rem;background:var(--card);border:1px solid var(--stroke);font-size:.72rem;font-weight:700;color:var(--muted);cursor:pointer;display:inline-flex;align-items:center;gap:.4rem}
.pill .dot{width:.45rem;height:.45rem;border-radius:50%}
.pill.on{color:#fff;border-color:var(--cc,rgba(255,177,85,.7));background:var(--cb,rgba(255,177,85,.18))}
#advBtns{display:flex;gap:.6rem;margin-top:1.4rem}
/* ---------- replay d'un combat ---------- */
#cv{position:absolute;left:0;right:0;top:4.4rem;bottom:0;z-index:10;display:none;flex-direction:column;padding:.8rem 1.1rem 1rem;background:linear-gradient(160deg,#111631,#0d1024)}
#cvTop{display:flex;align-items:center;gap:.8rem;margin-bottom:.7rem}
#cvTitre{font-size:.9rem;font-weight:800;flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#cvMap{font-size:.7rem;color:var(--red);font-weight:700}
#cvBody{flex:1;min-height:0;display:flex;gap:.9rem}
#cvG{flex:1;min-width:0;display:flex;flex-direction:column}
#vue{flex:1;min-height:0;border-radius:.7rem;background:#05070f;border:1px solid var(--stroke2);display:flex;align-items:center;justify-content:center;color:var(--muted);font-weight:700;font-size:.9rem;text-align:center;padding:1rem}
#vue.err{color:var(--red)}
#ctrl{display:flex;align-items:center;gap:.4rem;margin-top:.6rem;flex-wrap:wrap}
#ctrl .btn{padding:.42rem .7rem;font-size:.7rem}
#bLire{min-width:5.6rem}
#moment{font-size:.7rem;font-weight:800;margin-left:.4rem;white-space:nowrap}
#ctrl .sp{flex:1}
#tl{margin-top:.55rem;cursor:pointer;padding:.9rem 0 .3rem;position:relative}
#tlTr{height:.4rem;border-radius:.3rem;background:rgba(255,255,255,.08);position:relative}
#tlAvant{position:absolute;left:0;top:0;bottom:0;background:rgba(255,194,75,.22);border-radius:.3rem 0 0 .3rem}
#tlProg{position:absolute;left:0;top:0;bottom:0;background:var(--grad);border-radius:.3rem;opacity:.85}
#tlKnob{position:absolute;top:50%;width:.95rem;height:.95rem;border-radius:50%;background:#fff;transform:translate(-50%,-50%);box-shadow:0 0 .6rem rgba(255,177,85,.8)}
.mk{position:absolute;width:2px;transform:translateX(-50%)}
.mk.tir{top:-.45rem;height:.35rem;opacity:.55}
.mk.deg{top:.5rem;height:.45rem}
.mk.mort{top:.45rem;width:auto;color:var(--red);font-size:.75rem;font-weight:800;line-height:1}
.mk.zero{top:-.6rem;height:1.6rem;background:var(--muted)}
#tlInfo{display:flex;justify-content:space-between;font-size:.66rem;font-weight:700;color:var(--muted);margin-top:.85rem}
#tlInfo .a{color:var(--gold)}
#cvD{width:19rem;flex-shrink:0;overflow-y:auto;padding-right:.2rem}
.sec{font-size:.6rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);margin:.2rem 0 .45rem}
.pc{border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);padding:.6rem .7rem .6rem .85rem;margin-bottom:.45rem;cursor:pointer;position:relative;transition:background .12s}
.pc:before{content:'';position:absolute;left:0;top:.6rem;bottom:.6rem;width:.2rem;border-radius:.2rem;background:var(--c)}
.pc:hover{background:var(--card2)}
.pc.sel{border-color:var(--c);background:rgba(255,255,255,.06)}
.pc.mort{background:rgba(255,93,108,.08)}
.pcH{display:flex;align-items:center;gap:.55rem}
.pcH .av{width:2rem;height:2rem}
.pcN{flex:1;min-width:0}
.pcN b{display:block;font-size:.8rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pcN span{font-size:.68rem;font-weight:700}
.pcE{font-size:.66rem;font-weight:800;text-align:right;white-space:nowrap}
.hp{height:.3rem;border-radius:.2rem;background:rgba(255,255,255,.08);margin:.5rem 0 .35rem;overflow:hidden}
.hp i{display:block;height:100%;width:100%;background:var(--green);border-radius:.2rem;transition:width .15s}
.pcS{font-size:.68rem;color:var(--txt2);font-weight:600;line-height:1.45}
.pcS2{font-size:.66rem;color:var(--muted);font-weight:600}
.tem{font-size:.72rem;color:var(--txt2);padding:.3rem .5rem;border-radius:.4rem;cursor:pointer;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tem:hover{background:var(--card2)}
.ev{padding:.4rem .5rem;border-radius:.5rem;cursor:pointer;margin-bottom:.12rem}
.ev:hover{background:var(--card2)}
.ev.now{background:rgba(255,177,85,.14)}
.ev.tue{background:rgba(255,93,108,.12)}
.ev.tue.now{background:rgba(255,93,108,.26)}
.evH{display:flex;align-items:baseline;gap:.4rem;font-size:.72rem;font-weight:800}
.evH .t{color:var(--muted);font-weight:600;font-size:.64rem;width:2.6rem;flex-shrink:0}
.evH .nm{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.evH .d{color:var(--red)}
.evB{font-size:.64rem;color:var(--muted);font-weight:600;margin-left:3rem}
.ev.tue .evB{color:var(--red)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="side">
    <div id="brand"><div class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 3H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V9z"/><path d="M14 3v6h6M8 13h8M8 17h5"/></svg></div><div><b>Logs</b><span>Staff</span></div><div id="srv"></div></div>
    <div id="mods"></div>
    <div id="aide"><b>Ctrl + clic</b> : plusieurs catégories.<br>Clic sur un nom : ses logs. Clic droit : plus d'options.<br>Les logs sont effacés au bout de 24 h.</div>
  </div>
  <div id="main">
    <div id="top">
      <div id="tAv"></div>
      <div id="tTxt"><div id="tTitre">Tous les logs</div><div id="tSous"></div></div>
      <div class="live" title="Les nouveaux logs arrivent en haut tout seuls"><i></i>En direct</div>
      <button class="btn" id="bAdv"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M4 6h16M7 12h10M10 18h4"/></svg>Recherche avancée</button>
      <button class="icoBtn" id="close" title="Fermer (Échap)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button>
    </div>
    <div id="bar">
      <div class="search"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg><input id="q" placeholder="Rechercher : un nom, un mot, un SteamID…" autocomplete="off" spellcheck="false"></div>
      <button class="btn" id="per"></button>
      <div id="sug"></div>
    </div>
    <div id="chips"></div>
    <div id="list"></div>
    <div id="vide">Aucun log ne correspond.<small>Change les filtres ou la période.</small></div>
    <div id="foot"><span id="fL"></span><span class="r" id="fR"></span></div>
    <div id="adv"></div>
    <div id="cv">
      <div id="cvTop"><button class="btn" id="cvRet">‹ Retour aux logs</button><div id="cvTitre"></div><div id="cvMap"></div></div>
      <div id="cvBody">
        <div id="cvG">
          <div id="vue">Chargement de la scène…</div>
          <div id="ctrl">
            <button class="btn plein" id="bLire">▶ Lire</button>
            <button class="btn vit" data-v="0.25">0.25×</button><button class="btn vit" data-v="0.5">0.5×</button><button class="btn vit" data-v="1">1×</button><button class="btn vit" data-v="2">2×</button><button class="btn vit" data-v="4">4×</button>
            <span id="moment"></span><span class="sp"></span>
            <button class="btn opt" data-o="rayons" title="Voir les joueurs à travers les murs">À travers les murs</button><button class="btn opt" data-o="temoins">Témoins</button><button class="btn opt" data-o="traces">Traces</button><button class="btn" id="bRecadrer">Recadrer</button>
          </div>
          <div id="tl"><div id="tlTr"><div id="tlAvant"></div><div id="tlProg"></div><div id="tlMk"></div><div id="tlKnob"></div></div><div id="tlInfo"><span id="tlL"></span><span id="tlR"></span></div></div>
        </div>
        <div id="cvD"></div>
      </div>
    </div>
  </div>
</div>
<div id="menu"></div>
<div id="toast"></div>
<script>
var P=__PAYLOAD__;
var $=function(i){return document.getElementById(i)};
function A(x){return Array.isArray(x)?x:[]}
function appel(n){var a=[].slice.call(arguments,1),G=window.slogs;try{if(G&&G[n])G[n].apply(G,a)}catch(e){}}
var MODS={},ORDRE=[];A(P.mods).forEach(function(m){MODS[m.id]=m;ORDRE.push(m.id)});
var st={f:{mods:[],s1:'',n1:'',s2:'',n2:'',txt:'',depuis:0,jusqua:0,per:''},compte:{},lignes:[],suite:false,charge:true,attente:true,ms:null,
  joueurs:A(P.joueurs),av:{},avDemande:{},cb:null,menu:false,adv:false,sugI:-1,niveau:-1};
A(P.compte).forEach(function(c){st.compte[c[0]]=c[1]});
function E(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]})}
function rgba(h,a){var n=parseInt(h.slice(1),16);return'rgba('+(n>>16&255)+','+(n>>8&255)+','+(n&255)+','+a+')'}
function nb(n){return String(n).replace(/\B(?=(\d{3})+(?!\d))/g,' ')}
function deux(n){return(n<10?'0':'')+n}
function heure(t){var d=new Date(t*1000),now=new Date(),h=deux(d.getHours())+':'+deux(d.getMinutes())+':'+deux(d.getSeconds());
  if(d.toDateString()===now.toDateString())return h;var y=new Date(now.getTime()-864e5);if(d.toDateString()===y.toDateString())return'hier '+h;return deux(d.getDate())+'/'+deux(d.getMonth()+1)+' '+h}
function ilya(t){var n=Math.max(0,Math.floor(Date.now()/1000-t));if(n<60)return"à l'instant";if(n<3600)return'il y a '+Math.floor(n/60)+' min';return'il y a '+Math.floor(n/3600)+' h '+deux(Math.floor(n%3600/60))}
function niveau(){var n=st.menu||st.adv||$('sug').style.display==='block'?1:(st.cb?2:0);if(n!==st.niveau){st.niveau=n;appel('Etat',n)}}
/* ---------- texte enrichi ---------- */
function seg(s){var r=[],i=0,n=s.length;while(i<n){var a=-1;for(var j=i;j<n;j++){var c=s.charCodeAt(j);if(c===0xE001||c===0xE004||c===0xE005||c===0xE006){a=j;break}}
  if(a<0){r.push({k:0,t:s.slice(i)});break}if(a>i)r.push({k:0,t:s.slice(i,a)});var b=s.indexOf('',a+1);if(b<0){r.push({k:0,t:s.slice(a+1)});break}
  var x=s.slice(a+1,b),k=s.charCodeAt(a)-0xE000;if(k===1){var p=x.split('');if(p.length>1)r.push({k:1,sid:p[0],t:p[1],job:p[2]||''});else r.push({k:1,sid:'',t:x,job:''})}else r.push({k:k,t:x});i=b+1}return r}
function brut(s){return seg(s).map(function(g){return g.k===1?g.t+(g.job?' ('+g.job+')':''):g.t}).join('')}
function rendreTexte(s){return seg(s).map(function(g){if(g.k===1){return'<span class="pl" data-sid="'+E(g.sid)+'" data-n="'+E(g.t)+'">'+E(g.t)+'</span>'+(g.job?' <span class="jb">('+E(g.job)+')</span>':'')}
  if(g.k===0)return E(g.t);return'<span class="k'+g.k+'">'+E(g.t)+'</span>'}).join('')}
/* ---------- avatars ---------- */
function initiales(n){n=String(n||'?').trim();var p=n.split(/\s+/);return((p[0]||'?')[0]+(p[1]?p[1][0]:'')).toUpperCase()}
function avatar(sid,nom){if(!sid||sid==='0')return'<div class="av">'+E(initiales(nom))+'</div>';
  if(st.av[sid])return'<div class="av"><img src="'+E(st.av[sid])+'"></div>';if(!st.avDemande[sid]){st.avDemande[sid]=1;appel('Avatar',sid)}
  return'<div class="av" data-av="'+E(sid)+'">'+E(initiales(nom))+'</div>'}
/* ---------- catégories ---------- */
function total(){var n=0;for(var k in st.compte)n+=st.compte[k];return n}
function rendreMods(){var h='',f=st.f;h+='<div class="mod all'+(f.mods.length?'':' on')+'" data-m="0"><span>Tous les logs</span><span class="n">'+nb(total())+'</span></div>';
  A(P.groupes).forEach(function(g){h+='<div class="grp">'+E(g)+'</div>';ORDRE.forEach(function(id){var m=MODS[id];if(m.groupe!==g)return;var on=f.mods.indexOf(id)>=0;
    h+='<div class="mod'+(on?' on':'')+'" data-m="'+id+'" style="--c:'+m.c+(on?';background:'+rgba(m.c,.16):'')+'"><span class="dot" style="background:'+m.c+'"></span><span>'+E(m.nom)+'</span><span class="n">'+nb(st.compte[id]||0)+'</span></div>'})});
  $('mods').innerHTML=h}
$('mods').addEventListener('click',function(e){var el=e.target.closest('.mod');if(!el)return;var id=+el.dataset.m;appel('Son');
  if(!id){st.f.mods=[]}else if(e.ctrlKey){var i=st.f.mods.indexOf(id);if(i>=0)st.f.mods.splice(i,1);else st.f.mods.push(id)}
  else{st.f.mods=(st.f.mods.length===1&&st.f.mods[0]===id)?[]:[id]}chercher()});
/* ---------- en-tête, filtres ---------- */
var PERIODES=[['Tout (24 h)',0],['15 dernières min',900],['Dernière heure',3600],['3 dernières h',10800],['6 dernières h',21600],['12 dernières h',43200]];
function perTexte(){var f=st.f;if(f.per)return f.per;for(var i=0;i<PERIODES.length;i++)if(PERIODES[i][1]===f.depuis&&!f.jusqua)return PERIODES[i][0];return'Période perso'}
function rendreHaut(){var f=st.f,t;if(f.s1){t='Logs de '+(f.n1||'ce joueur')+(f.s2?' avec '+(f.n2||'un joueur'):'')}
  else if(f.mods.length===1)t=MODS[f.mods[0]].nom;else if(f.mods.length>1)t=f.mods.map(function(i){return MODS[i].nom}).join(' + ');else t='Tous les logs';
  $('tTitre').textContent=t;var av=$('tAv');if(f.s1){av.style.display='flex';av.innerHTML=st.av[f.s1]?'<img src="'+E(st.av[f.s1])+'">':E(initiales(f.n1));if(!st.av[f.s1])avatar(f.s1,f.n1)}else av.style.display='none';
  $('tSous').textContent=(P.srv===1?'Serveur DEV':'Serveur principal')+' · '+(f.depuis||f.jusqua?perTexte().toLowerCase():'24 dernières heures')+' · '+nb(total())+' logs en tout';
  $('per').textContent=perTexte()+' ▾';rendreMods();rendreChips()}
function rendreChips(){var f=st.f,h='';function c(txt,col,act){h+='<span class="chip" data-a="'+act+'" style="--cb:'+rgba(col,.16)+';--cc:'+rgba(col,.45)+'">'+E(txt)+'<i>✕</i></span>'}
  if(f.s1)c('Joueur : '+(f.n1||f.s1),'#ffb155','s1');if(f.s2)c('Avec : '+(f.n2||f.s2),'#ff7a48','s2');if(f.txt)c('Texte : « '+f.txt+' »','#6eaaff','txt');
  if(f.depuis||f.jusqua)c('Période : '+perTexte(),'#2ee6a8','per');
  $('chips').innerHTML=h||'<span class="hint">Aucun filtre : tous les logs des 24 dernières heures. Clique sur un nom pour voir ses logs.</span>'}
$('chips').addEventListener('click',function(e){var c=e.target.closest('.chip');if(!c)return;var a=c.dataset.a,f=st.f;appel('Son');
  if(a==='s1'){f.s1=f.s2;f.n1=f.n2;f.s2='';f.n2=''}else if(a==='s2'){f.s2='';f.n2=''}else if(a==='txt'){f.txt='';$('q').value=''}else if(a==='per'){f.depuis=0;f.jusqua=0;f.per=''}chercher()});
function chercher(){st.charge=true;st.attente=true;st.lignes=[];st.suite=false;$('list').innerHTML='';$('vide').style.display='none';rendreHaut();rendreFoot();
  appel('Filtres',JSON.stringify({mods:st.f.mods,s1:st.f.s1||'',n1:st.f.n1||'',s2:st.f.s2||'',n2:st.f.n2||'',txt:st.f.txt||'',depuis:st.f.depuis||0,jusqua:st.f.jusqua||0,per:st.f.per||''}));
  if(st.cb)fermerCombat(true)}
/* ---------- liste ---------- */
function ligneHTML(l,neuf){var m=MODS[l[2]]||{nom:'?',c:'#9aa0c3'};
  return'<div class="row'+(neuf?' neuf':'')+'" data-k="'+l.k+'"><div class="tm" title="'+E(ilya(l[1]))+'">'+E(heure(l[1]))+'</div><div class="tag" style="background:'+rgba(m.c,.15)+';color:'+m.c+'">'+E(m.nom)+'</div><div class="tx">'+rendreTexte(l[4])+'</div>'+(l[3]>0?'<button class="rv" data-ref="'+l[3]+'">▶ Revoir</button>':'')+'</div>'}
var cle=0;
function rendreListe(){var h='';st.lignes.forEach(function(l){h+=ligneHTML(l)});$('list').innerHTML=h;$('vide').style.display=(!st.charge&&!st.lignes.length)?'block':'none';rendreFoot()}
function rendreFoot(){var n=st.lignes.length,s=nb(n)+' log'+(n>1?'s':'')+' affiché'+(n>1?'s':'');if(st.ms!=null)s+=' · recherche en '+st.ms+' ms';if(st.suite)s+=' · descends pour voir les plus anciens';
  $('fL').textContent=s;$('fR').textContent=st.charge?'Chargement…':''}
function parLigne(k){for(var i=0;i<st.lignes.length;i++)if(st.lignes[i].k==k)return st.lignes[i]}
$('list').addEventListener('scroll',function(){var L=$('list');if(st.suite&&!st.charge&&L.scrollTop+L.clientHeight>=L.scrollHeight-200){st.charge=true;rendreFoot();appel('Suite')}});
$('list').addEventListener('click',function(e){var p=e.target.closest('.pl');if(p&&p.dataset.sid){appel('Son');filtrerJoueur(p.dataset.sid,p.dataset.n,false);return}
  var r=e.target.closest('.rv');if(r){appel('Son');ouvrirCombat(+r.dataset.ref)}});
$('list').addEventListener('contextmenu',function(e){e.preventDefault();var p=e.target.closest('.pl');if(p&&p.dataset.sid){menuJoueur(e.clientX,e.clientY,p.dataset.sid,p.dataset.n);return}
  var row=e.target.closest('.row');if(!row)return;var l=parLigne(row.dataset.k);if(!l)return;var it=[['Copier la ligne',function(){appel('Copier',heure(l[1])+' ['+(MODS[l[2]]||{nom:'?'}).nom+'] '+brut(l[4]))}]];
  if(l[3]>0)it.push(['Revoir le combat en 3D',function(){ouvrirCombat(l[3])},1]);ouvrirMenu(e.clientX,e.clientY,null,it)});
function filtrerJoueur(sid,nom,tous){var f=st.f;if(tous)f.mods=[];f.s1=sid;f.n1=nom||'';f.s2='';f.n2='';f.txt='';$('q').value='';if(tous){f.depuis=0;f.jusqua=0;f.per=''}chercher()}
/* ---------- menu ---------- */
function ouvrirMenu(x,y,titre,items){var h=titre?'<div class="mh">'+E(titre)+'</div>':'';items.forEach(function(it,i){if(!it){h+='<div class="ms"></div>';return}h+='<div class="mi'+(it[2]?' fort':'')+'" data-i="'+i+'">'+E(it[0])+'</div>'});
  var m=$('menu');m.innerHTML=h;m.style.display='block';var W=window.innerWidth,H=window.innerHeight,r=m.getBoundingClientRect();
  m.style.left=Math.min(x,W-r.width-8)+'px';m.style.top=Math.min(y,H-r.height-8)+'px';m._items=items;st.menu=true;niveau();majVue()}
function fermerMenu(){if(!st.menu)return;$('menu').style.display='none';st.menu=false;niveau();majVue()}
$('menu').addEventListener('click',function(e){var it=e.target.closest('.mi');if(!it)return;var f=$('menu')._items[+it.dataset.i];fermerMenu();appel('Son');if(f)f[1]()});
document.addEventListener('mousedown',function(e){if(st.menu&&!e.target.closest('#menu'))fermerMenu();if(!e.target.closest('#bar'))cacherSug()},true);
function sid32(s){try{var n=BigInt(s)-76561197960265728n;return'STEAM_0:'+(n%2n)+':'+(n/2n)}catch(e){return s}}
function menuJoueur(x,y,sid,nom){var f=st.f,it=[['Tous ses logs (toutes catégories)',function(){filtrerJoueur(sid,nom,true)},1],['Ses logs dans les catégories choisies',function(){filtrerJoueur(sid,nom,false)}]];
  if(f.s1&&f.s1!==sid)it.push(['Logs entre lui et '+(f.n1||'le joueur filtré'),function(){f.s2=sid;f.n2=nom||'';chercher()}]);
  it.push(null,['Copier le SteamID64',function(){appel('Copier',sid)}],['Copier le SteamID',function(){appel('Copier',sid32(sid))}]);if(nom)it.push(['Copier le nom',function(){appel('Copier',nom)}]);
  it.push(['Profil Steam',function(){appel('Profil',sid)}]);ouvrirMenu(x,y,nom||sid,it)}
var tToast;function toast(s){var t=$('toast');t.textContent=s;t.style.display='block';clearTimeout(tToast);tToast=setTimeout(function(){t.style.display='none'},4200)}
/* ---------- recherche et suggestions ---------- */
var tQ;function estSid(s){s=s.trim();return/^7656119\d{10}$/.test(s)||/^STEAM_[0-5]:[01]:\d+$/i.test(s)||/^\[?U:1:\d+\]?$/i.test(s)||/steamcommunity\.com\/profiles\/\d+/.test(s)}
$('q').addEventListener('input',function(){var v=this.value;sugg(v);clearTimeout(tQ);tQ=setTimeout(function(){appliquerQ(v)},450)});
$('q').addEventListener('keydown',function(e){var s=$('sug'),items=s.querySelectorAll('.sg');
  if(e.key==='ArrowDown'||e.key==='ArrowUp'){if(!items.length)return;e.preventDefault();st.sugI=(st.sugI+(e.key==='ArrowDown'?1:-1)+items.length)%items.length;items.forEach(function(x,i){x.classList.toggle('sel',i===st.sugI)});return}
  if(e.key==='Enter'){clearTimeout(tQ);if(st.sugI>=0&&items[st.sugI]){items[st.sugI].click();return}cacherSug();appliquerQ(this.value)}});
function appliquerQ(v){v=v.trim();if(estSid(v)){st.f.txt=v;$('q').value='';chercher();return}if(v===st.f.txt)return;st.f.txt=v;chercher()}
function sugg(v){v=v.trim().toLowerCase();var s=$('sug');st.sugI=-1;if(v.length<2||estSid(v)){cacherSug();return}
  var r=st.joueurs.filter(function(j){return j[1].toLowerCase().indexOf(v)>=0}).slice(0,6);if(!r.length){cacherSug();return}
  s.innerHTML=r.map(function(j){return'<div class="sg" data-sid="'+E(j[0])+'" data-n="'+E(j[1])+'">'+avatar(j[0],j[1])+'<b>'+E(j[1])+'</b><span style="color:'+E(j[3])+'">'+E(j[2])+'</span></div>'}).join('');s.style.display='block';niveau()}
function cacherSug(){var s=$('sug');if(s.style.display!=='block')return;s.style.display='none';niveau()}
$('sug').addEventListener('click',function(e){var g=e.target.closest('.sg');if(!g)return;appel('Son');clearTimeout(tQ);$('q').value='';st.f.txt='';cacherSug();filtrerJoueur(g.dataset.sid,g.dataset.n,false)});
$('per').addEventListener('click',function(){var r=this.getBoundingClientRect();ouvrirMenu(r.left,r.bottom+6,'Période',PERIODES.map(function(p){return[p[0],function(){st.f.depuis=p[1];st.f.jusqua=0;st.f.per='';chercher()},p[1]===st.f.depuis&&!st.f.jusqua?1:0]}))});
/* ---------- recherche avancée ---------- */
function optionsJoueurs(){return'<option value="">Choisir un joueur connecté…</option>'+st.joueurs.slice().sort(function(a,b){return a[1].localeCompare(b[1])}).map(function(j){return'<option value="'+E(j[0])+'">'+E(j[1])+' ('+E(j[2])+')</option>'}).join('')}
function hhmm(s){var m=String(s||'').trim().match(/^(\d{1,2})(?:[:hH](\d{2}))?[hH]?$/);if(!m)return null;var h=+m[1],mi=+(m[2]||0);if(h>23||mi>59)return null;
  var d=new Date();d.setHours(h,mi,0,0);var t=d.getTime()/1000,now=Date.now()/1000;if(t>now)t-=86400;return Math.max(0,Math.floor(now-t))}
function ouvrirAdv(){var f=st.f,a=$('adv'),mods=f.mods.slice(),per={d:f.depuis,j:f.jusqua,perso:!!f.jusqua||!!f.per};
  a.innerHTML='<h2>Recherche avancée</h2>'+
  '<div class="fl"><label>Joueur<small>tous les logs qui le concernent</small></label><div class="ln"><input class="inp" id="a1" placeholder="SteamID, SteamID64 ou lien de profil" value="'+E(f.s1||'')+'"><select class="inp" id="a1s">'+optionsJoueurs()+'</select></div></div>'+
  '<div class="fl"><label>Avec le joueur<small>seulement les logs entre les deux</small></label><div class="ln"><input class="inp" id="a2" placeholder="SteamID, SteamID64 ou lien de profil" value="'+E(f.s2||'')+'"><select class="inp" id="a2s">'+optionsJoueurs()+'</select></div></div>'+
  '<div class="fl"><label>Le log contient<small>un mot, un nom RP, une arme, un keypad…</small></label><div class="ln"><input class="inp" id="aT" placeholder="Texte (facultatif)" value="'+E(f.txt||'')+'"></div></div>'+
  '<div class="fl"><label>Catégories<small>aucune choisie = toutes</small></label><div class="pills" id="aM">'+ORDRE.map(function(id){var m=MODS[id];return'<span class="pill'+(mods.indexOf(id)>=0?' on':'')+'" data-m="'+id+'" style="--cc:'+m.c+';--cb:'+rgba(m.c,.2)+'"><span class="dot" style="background:'+m.c+'"></span>'+E(m.nom)+'</span>'}).join('')+'</div></div>'+
  '<div class="fl"><label>Période<small>heures du jour ; si « de » est après maintenant, c\'est la veille</small></label><div class="pills" id="aP">'+PERIODES.map(function(p){return'<span class="pill'+(!per.perso&&per.d===p[1]?' on':'')+'" data-d="'+p[1]+'">'+E(p[0])+'</span>'}).join('')+'</div>'+
  '<div class="ln" style="margin-top:.6rem"><span style="font-weight:700;color:var(--muted)">ou de</span><input class="inp court" id="aDe" placeholder="14:00"><span style="font-weight:700;color:var(--muted)">à</span><input class="inp court" id="aA" placeholder="15:30"></div></div>'+
  '<div id="advBtns"><button class="btn plein" id="aOk">Rechercher</button><button class="btn" id="aRaz">Tout effacer</button><button class="btn" id="aAnn">Annuler</button></div>';
  a.style.display='block';st.adv=true;niveau();majVue();
  $('a1s').onchange=function(){if(this.value)$('a1').value=this.value};$('a2s').onchange=function(){if(this.value)$('a2').value=this.value};
  $('aM').onclick=function(e){var p=e.target.closest('.pill');if(!p)return;var id=+p.dataset.m,i=mods.indexOf(id);if(i>=0)mods.splice(i,1);else mods.push(id);p.classList.toggle('on')};
  $('aP').onclick=function(e){var p=e.target.closest('.pill');if(!p)return;per={d:+p.dataset.d,j:0,perso:false};$('aDe').value='';$('aA').value='';[].forEach.call(this.children,function(x){x.classList.toggle('on',x===p)})};
  $('aDe').oninput=$('aA').oninput=function(){per.perso=true;[].forEach.call($('aP').children,function(x){x.classList.remove('on')})};
  $('aAnn').onclick=fermerAdv;$('aRaz').onclick=function(){st.f={mods:[],s1:'',n1:'',s2:'',n2:'',txt:'',depuis:0,jusqua:0,per:''};$('q').value='';fermerAdv();chercher()};
  $('aOk').onclick=function(){var v1=$('a1').value.trim(),v2=$('a2').value.trim(),ok=true;['a1','a2','aDe','aA'].forEach(function(i){$(i).classList.remove('err')});
    if(v1&&!estSid(v1)){$('a1').classList.add('err');ok=false}if(v2&&!estSid(v2)){$('a2').classList.add('err');ok=false}
    var dDe=$('aDe').value.trim(),dA=$('aA').value.trim(),iDe=dDe?hhmm(dDe):0,iA=dA?hhmm(dA):0;if(dDe&&iDe===null){$('aDe').classList.add('err');ok=false}if(dA&&iA===null){$('aA').classList.add('err');ok=false}
    if(!ok){toast('Vérifie les champs en rouge (SteamID, ou heure écrite comme 14:00).');return}
    var f=st.f;function nom(sid,ancien,ancienNom){if(sid===ancien)return ancienNom;for(var i=0;i<st.joueurs.length;i++)if(st.joueurs[i][0]===sid)return st.joueurs[i][1];return''}
    f.n1=nom(v1,f.s1,f.n1);f.n2=nom(v2,f.s2,f.n2);f.s1=v1;f.s2=v2;f.txt=$('aT').value.trim();$('q').value=f.txt;f.mods=mods;
    if(per.perso&&(dDe||dA)){f.depuis=iDe||0;f.jusqua=iA||0;f.per=(dDe?'de '+dDe:'')+(dA?(dDe?' ':'')+'à '+dA:'')}else{f.depuis=per.d||0;f.jusqua=0;f.per=''}
    fermerAdv();chercher()}}
function fermerAdv(){if(!st.adv)return;$('adv').style.display='none';st.adv=false;niveau();majVue()}
$('bAdv').addEventListener('click',function(){appel('Son');if(st.adv)fermerAdv();else{appel('Joueurs');ouvrirAdv()}});
$('close').addEventListener('click',function(){appel('Fermer')});
/* ---------- replay d'un combat ---------- */
function ouvrirCombat(ref){fermerMenu();fermerAdv();cacherSug();st.cb={ref:ref,d:null,t:0,lec:0,vit:1,sui:0,mode:'libre',o:{rayons:1,temoins:1,traces:1}};
  $('cv').style.display='flex';$('cvTitre').textContent='Combat n° '+ref;$('cvMap').textContent='';$('cvD').innerHTML='';$('tlMk').innerHTML='';
  var v=$('vue');v.className='';v.textContent='Chargement de la scène…';niveau();appel('Combat',ref)}
function fermerCombat(sansLua){if(!st.cb)return;st.cb=null;$('cv').style.display='none';appel('Vue',0,0,0,0);if(!sansLua)appel('FermerCombat');niveau()}
$('cvRet').addEventListener('click',function(){appel('Son');fermerCombat()});
function majVue(){if(!st.cb||!st.cb.d||st.menu||st.adv){appel('Vue',0,0,0,0);return}var r=$('vue').getBoundingClientRect();appel('Vue',Math.round(r.left),Math.round(r.top),Math.round(r.width),Math.round(r.height))}
window.addEventListener('resize',function(){setTimeout(majVue,50)});
function dt(t){return(t<0?'−':'')+Math.abs(t).toFixed(1)+' s'}
function rendreCombat(){var d=st.cb.d,v=$('vue');v.textContent='';
  var dd=new Date(d.t0*1000);$('cvTitre').textContent='Combat du '+deux(dd.getDate())+'/'+deux(dd.getMonth()+1)+' à '+deux(dd.getHours())+':'+deux(dd.getMinutes())+':'+deux(dd.getSeconds())+' · '+d.duree+' s · '+d.j.length+' joueurs · '+d.s.length+' tirs · '+d.e.length+' dégâts';
  $('cvMap').textContent=(d.map&&d.map!==d.mapIci)?'enregistré sur '+d.map:'';
  var span=d.tMax-d.tMin,X=function(t){return((t-d.tMin)/span*100)+'%'},h='';
  d.s.forEach(function(s){var j=d.j[s[1]-1];h+='<div class="mk tir" style="left:'+X(s[0])+';background:'+(j?'rgb('+j.c.join(',')+')':'#9aa0c3')+'"></div>'});
  d.e.forEach(function(e){var j=d.j[e[1]-1];h+='<div class="mk deg" style="left:'+X(e[0])+';background:'+(j?'rgb('+j.c.join(',')+')':'#ff5d6c')+'"></div>';if(e[9])h+='<div class="mk mort" style="left:'+X(e[0])+'">☠</div>'});
  if(d.tMin<0)h+='<div class="mk zero" style="left:'+X(0)+'" title="Premier dégât"></div>';$('tlMk').innerHTML=h;$('tlAvant').style.width=d.tMin<0?X(0):'0';
  var c='<div class="sec">Joueurs (clic : suivre · 2e clic : sa vue)</div>';
  d.j.forEach(function(j,i){var col='rgb('+j.c.join(',')+')',jc='rgb('+j.jc.join(',')+')';
    c+='<div class="pc" data-i="'+(i+1)+'" style="--c:'+col+'"><div class="pcH">'+avatar(j.s,j.n)+'<div class="pcN"><b style="color:'+col+'">'+E(j.n)+'</b><span style="color:'+jc+'">'+E(j.job)+'</span></div><div class="pcE" id="pe'+i+'"></div></div>'+
    '<div class="hp"><i id="ph'+i+'"></i></div><div class="pcS">'+j.donne+' dégâts infligés · '+j.recu+' reçus ('+j.touche+' touche'+(j.touche>1?'s':'')+')</div>'+
    '<div class="pcS2">'+j.coups+' touche'+(j.coups>1?'s':'')+(j.tete?' ('+j.tete+' à la tête)':'')+' · '+j.tirs+' tir'+(j.tirs>1?'s':'')+(j.arme?' · '+E(j.arme):'')+'</div></div>'});
  if(d.w.length){c+='<div class="sec" style="margin-top:.8rem">Témoins (joueurs proches)</div>';d.w.forEach(function(w){c+='<div class="tem" data-sid="'+E(w.s)+'" data-n="'+E(w.n)+'">'+E(w.n)+' · <span style="color:var(--muted)">'+E(w.job)+'</span></div>'})}
  c+='<div class="sec" style="margin-top:.8rem">Déroulé (clic : y aller)</div>';
  d.e.forEach(function(e,k){var a=d.j[e[1]-1],vv=d.j[e[2]-1];var nm=(a&&e[1]!==e[2]?'<span style="color:rgb('+a.c.join(',')+')">'+E(a.n)+'</span> → ':'')+(vv?'<span style="color:rgb('+vv.c.join(',')+')">'+E(vv.n)+'</span>':'');
    var b=E(e[5])+(e[4]?' · '+E(e[4]):'')+(e[8]>0?' · '+e[8]+' m':'')+(e[9]?' · ☠ TUÉ':' · reste '+e[6]+' PV'+(e[7]>0?', '+e[7]+' armure':''));
    c+='<div class="ev'+(e[9]?' tue':'')+'" data-k="'+k+'"><div class="evH"><span class="t">'+dt(e[0])+'</span><span class="nm">'+nm+'</span><span class="d">-'+e[3]+'</span></div><div class="evB">'+b+'</div></div>'});
  if(!d.e.length)c+='<div class="hint">Aucun dégât.</div>';
  $('cvD').innerHTML=c;majCombat();setTimeout(majVue,30)}
function etatJoueur(j,i,t){var d=st.cb.d,hp=null;for(var k=0;k<d.e.length;k++){var e=d.e[k];if(e[0]>t)break;if(e[2]===i+1)hp=e[6]}
  if(j.deco>=0&&t>=j.deco)return{s:'déconnecté',c:'var(--red)',hp:hp,m:1};if(j.mort>=0&&t>=j.mort)return{s:'MORT',c:'var(--red)',hp:0,m:1};
  if(j.mort>=0)return{s:'meurt à '+dt(j.mort),c:'var(--gold)',hp:hp};return{s:j.deco>=0?'se déconnecte à '+dt(j.deco):'en vie',c:'var(--green)',hp:hp}}
function majCombat(){var cb=st.cb;if(!cb||!cb.d)return;var d=cb.d,t=cb.t,span=d.tMax-d.tMin,p=Math.max(0,Math.min(1,(t-d.tMin)/span))*100;
  $('tlProg').style.width=p+'%';$('tlKnob').style.left=p+'%';$('tlL').innerHTML=d.tMin<0?'<span class="a">'+dt(d.tMin)+' : avant le 1er dégât</span>':'';$('tlR').textContent=dt(t)+' / '+dt(d.tMax);
  $('bLire').textContent=cb.lec?'❚❚ Pause':'▶ Lire';document.querySelectorAll('.vit').forEach(function(b){b.classList.toggle('on',+b.dataset.v===cb.vit)});
  document.querySelectorAll('.opt').forEach(function(b){b.classList.toggle('on',!!cb.o[b.dataset.o])});
  var mo=$('moment');if(t<0){mo.textContent='Avant le combat · '+dt(-t);mo.style.color='var(--gold)'}else{mo.textContent='Combat · '+dt(t);mo.style.color='var(--red)'}
  d.j.forEach(function(j,i){var e=etatJoueur(j,i,t),pe=$('pe'+i),ph=$('ph'+i);if(!pe)return;pe.textContent=e.s+(e.hp!=null&&!e.m?' · '+e.hp+' PV':'');pe.style.color=e.c;
    ph.style.width=(e.hp==null?100:Math.max(0,Math.min(100,e.hp)))+'%';ph.style.background=e.m?'var(--red)':(e.hp!=null&&e.hp<35?'var(--gold)':'var(--green)');
    var pc=pe.closest('.pc');pc.classList.toggle('mort',!!e.m);pc.classList.toggle('sel',cb.sui===i+1)});
  document.querySelectorAll('.ev').forEach(function(el){var e=d.e[+el.dataset.k];el.classList.toggle('now',Math.abs(t-e[0])<.6)})}
var SL=window.SL={};
SL.t=function(t,lec,vit,sui,mode,ra,te,tr){var cb=st.cb;if(!cb||!cb.d)return;if(!st.glisse)cb.t=t;cb.lec=lec;cb.vit=vit;cb.sui=sui;cb.mode=mode;cb.o={rayons:ra,temoins:te,traces:tr};majCombat()};
$('bLire').addEventListener('click',function(){appel('Lire',-1)});
document.querySelectorAll('.vit').forEach(function(b){b.addEventListener('click',function(){appel('Vitesse',+b.dataset.v)})});
document.querySelectorAll('.opt').forEach(function(b){b.addEventListener('click',function(){var cb=st.cb;if(!cb)return;appel('Option',b.dataset.o,cb.o[b.dataset.o]?0:1)})});
$('bRecadrer').addEventListener('click',function(){appel('Recadrer')});
$('cvD').addEventListener('click',function(e){var pc=e.target.closest('.pc');if(pc){appel('Son');appel('Suivre',+pc.dataset.i);return}
  var ev=e.target.closest('.ev');if(ev&&st.cb&&st.cb.d){var x=st.cb.d.e[+ev.dataset.k];appel('Aller',x[0]-1.5);appel('Lire',1)}
  var tm=e.target.closest('.tem');if(tm){var r=tm.getBoundingClientRect();menuJoueur(r.left,r.bottom,tm.dataset.sid,tm.dataset.n)}});
$('cvD').addEventListener('contextmenu',function(e){e.preventDefault();var pc=e.target.closest('.pc');if(!pc||!st.cb||!st.cb.d)return;var j=st.cb.d.j[+pc.dataset.i-1];menuJoueur(e.clientX,e.clientY,j.s,j.n)});
var dernierEnvoi=0;function tDe(x){var r=$('tlTr').getBoundingClientRect(),d=st.cb.d;return d.tMin+Math.max(0,Math.min(1,(x-r.left)/r.width))*(d.tMax-d.tMin)}
function glisser(x,fin){if(!st.cb||!st.cb.d)return;var t=tDe(x);st.cb.t=t;majCombat();var n=Date.now();if(fin||n-dernierEnvoi>40){dernierEnvoi=n;appel('Aller',t)}}
$('tl').addEventListener('mousedown',function(e){if(!st.cb||!st.cb.d)return;st.glisse=true;glisser(e.clientX)});
document.addEventListener('mousemove',function(e){if(st.glisse)glisser(e.clientX)});
document.addEventListener('mouseup',function(e){if(st.glisse){st.glisse=false;glisser(e.clientX,true)}});
document.addEventListener('keydown',function(e){if(!st.cb||!st.cb.d||e.target.tagName==='INPUT')return;
  if(e.code==='Space'){e.preventDefault();appel('Lire',-1)}else if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();appel('Aller',st.cb.t+(e.key==='ArrowLeft'?-1:1)*(e.shiftKey?5:1))}});
/* ---------- messages du Lua ---------- */
SL.recu=function(n){var d;try{d=JSON.parse(window.__sl)}catch(e){window.__sl='';return}window.__sl='';if(SL[n])SL[n](d)};
SL.liste=function(d){var nouv=!!d.neuf,L=A(d.l);L.forEach(function(l){l.k=++cle});if(nouv){st.lignes=L;st.attente=false;$('list').scrollTop=0}else st.lignes=st.lignes.concat(L);
  st.suite=!!d.suite;st.ms=d.ms;st.charge=false;if(nouv)rendreListe();else{var h='';L.forEach(function(l){h+=ligneHTML(l)});$('list').insertAdjacentHTML('beforeend',h);rendreFoot()}
  $('vide').style.display=(!st.lignes.length)?'block':'none'};
SL.nouveaux=function(d){A(d.c).forEach(function(c){st.compte[c[0]]=(st.compte[c[0]]||0)+c[1]});rendreMods();$('tSous').textContent=$('tSous').textContent.replace(/[\d\s]+ logs en tout/,nb(total())+' logs en tout');
  var N=A(d.l);if(!N.length||st.attente)return;var L=$('list'),h0=L.scrollHeight,h='';N.forEach(function(l){l.k=++cle;h+=ligneHTML(l,true)});st.lignes=N.concat(st.lignes);
  L.insertAdjacentHTML('afterbegin',h);if(L.scrollTop>0)L.scrollTop+=L.scrollHeight-h0;$('vide').style.display='none';rendreFoot()};
SL.filtres=function(f){st.f={mods:A(f.mods).map(Number),s1:f.s1||'',n1:f.n1||'',s2:f.s2||'',n2:f.n2||'',txt:f.txt||'',depuis:f.depuis||0,jusqua:f.jusqua||0,per:f.per||''};
  if(document.activeElement!==$('q'))$('q').value=st.f.txt;rendreHaut()};
SL.erreur=function(d){st.charge=false;rendreFoot();toast(d[0])};
SL.combat=function(d){if(!st.cb)return;st.cb.d=d;st.cb.t=d.tMin;rendreCombat()};
SL.combatErreur=function(d){if(!st.cb)return;var v=$('vue');v.className='err';v.textContent=d[0];appel('Vue',0,0,0,0)};
SL.joueurs=function(d){st.joueurs=A(d);if(st.adv){['a1s','a2s'].forEach(function(i){var e=$(i);if(e)e.innerHTML=optionsJoueurs()})}};
SL.fermerCombat=function(){fermerCombat(true)};
SL.avatar=function(sid,url){st.av[sid]=url;document.querySelectorAll('[data-av="'+sid+'"]').forEach(function(el){el.innerHTML='<img src="'+E(url)+'">';el.removeAttribute('data-av')});if(st.f.s1===sid)rendreHaut()};
SL.echap=function(){if(st.menu){fermerMenu();return}if($('sug').style.display==='block'){cacherSug();return}if(st.adv){fermerAdv();return}if(st.cb){fermerCombat();return}appel('Fermer')};
SL.fermer=function(){document.body.className='closing'};
SL.ouvrirCombat=function(ref){ouvrirCombat(ref)};
/* ---------- départ ---------- */
$('srv').textContent=P.srv===1?'DEV':'PROD';if(P.srv===1)$('srv').className='dev';
if(P.f)SL.filtres(P.f);else rendreHaut();rendreFoot();if(!P.pret)toast("La base des logs n'est pas encore prête.");
niveau();appel('Pret');window.addEventListener('load',function(){appel('Pret')});
</script>
</body>
</html>]==]

