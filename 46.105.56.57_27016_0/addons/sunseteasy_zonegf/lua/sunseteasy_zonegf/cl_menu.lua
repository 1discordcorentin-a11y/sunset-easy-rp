-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/sunseteasy_zonegf/cl_menu.lua
--[[
    SunsetEasyRP - Zone GF
    Menu DHTML (thème Sunset F4, structure calquee sur les screens Gunfight)

    Sidebar : LOBBIES / CLASSEMENT GLOBAL / CLASSEMENT K/D + bouton FERMER.
    Pas de creation de lobby : uniquement le Lobby Global (cap config).

    Pattern identique au F4 : HTML/CSS/JS en long-string, payload pousse en
    chunks via QueueJavascript, bridge JS->Lua "gmod.*".
]]--

ZoneGF = ZoneGF or {}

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
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;--silver:#c9d4ef;--bronze:#e29a63;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#win{position:relative;z-index:1;width:72rem;height:46rem;display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:scale(.94)}100%{opacity:1;transform:scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:scale(.95)}}

/* ---------- Sidebar ---------- */
#side{width:16.5rem;flex-shrink:0;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.2rem;position:relative;z-index:2}
/* Logo serveur (meme PNG que le F4 : carre avec grandes marges transparentes
   haut/bas -> conteneur au ratio du contenu reel + object-fit:cover) */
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
#closeWrap{margin-top:auto}
#closeBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.12em;text-transform:uppercase;transition:all .15s ease}
#closeBtn:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#closeBtn svg{width:.95rem;height:.95rem}

/* ---------- Main ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:1rem;padding:0 1.5rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#tabTitle{font-size:1.3rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tabSub{margin-left:auto;font-size:.74rem;color:var(--muted2);font-weight:800;letter-spacing:.14em;text-transform:uppercase;white-space:nowrap}
#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.2rem 1.5rem;position:relative}
::-webkit-scrollbar{width:.45rem;height:.45rem}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
.fadeIn{animation:fade .25s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:translateY(0)}}

/* ---------- Page Lobbies ---------- */
.lobbyRow{display:flex;align-items:center;gap:1rem;padding:.95rem 1.1rem;background:var(--card);border:1px solid var(--stroke);border-radius:1rem}
.lobbyRow .ico{width:2.7rem;height:2.7rem;border-radius:.8rem;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--acc2);flex-shrink:0}
.lobbyRow .ico svg{width:1.3rem;height:1.3rem}
.lobbyRow .tx{flex:1;min-width:0}
.lobbyRow .tx b{display:block;font-size:1rem;font-weight:800}
.lobbyRow .tx span{display:block;font-size:.76rem;color:var(--muted);font-weight:600;margin-top:.1rem}
.lobbyRow .cnt{display:flex;align-items:center;gap:.45rem;font-size:.9rem;font-weight:800;color:var(--txt);white-space:nowrap}
.lobbyRow .cnt svg{width:1rem;height:1rem;color:var(--muted)}
.lobbyRow .cnt em{font-style:normal;color:var(--muted2)}
.lobbyRow .cnt.full,.lobbyRow .cnt.full em{color:var(--red)}
.btnJoin{padding:.65rem 1.4rem;border-radius:.65rem;font-weight:800;font-size:.78rem;letter-spacing:.1em;text-transform:uppercase;background:transparent;border:1px solid rgba(255,122,72,.55);color:var(--acc2);transition:all .15s ease;flex-shrink:0}
.btnJoin:hover{background:var(--grad);border-color:transparent;color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
.btnJoin.leave{border-color:rgba(255,93,108,.5);color:var(--red)}
.btnJoin.leave:hover{background:rgba(255,93,108,.16);box-shadow:none;color:var(--red)}
.btnJoin.disabled{border-color:var(--stroke);color:var(--muted2);cursor:not-allowed}
.btnJoin.disabled:hover{background:transparent;box-shadow:none}
.secTitle{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);margin:1.3rem .2rem .6rem}
#inLobby{display:flex;flex-direction:column;gap:.45rem}
.pl{display:flex;align-items:center;gap:.7rem;padding:.55rem .7rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem}
.pl .av{width:2rem;height:2rem;border-radius:50%;background:var(--grad);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.78rem;color:#fff;flex-shrink:0}
.pl .nm{flex:1;min-width:0;font-size:.85rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pl .kd{font-size:.74rem;color:var(--muted);font-weight:700;flex-shrink:0}
.emptyBox{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.6rem;color:var(--muted2);font-size:.85rem;font-weight:600;padding:2.2rem 0}
.emptyBox svg{width:2.2rem;height:2.2rem;opacity:.4}

/* ---------- Classements ---------- */
table{width:100%;border-collapse:collapse}
thead th{position:sticky;top:-1.3rem;z-index:3;background:#11152b;font-size:.66rem;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);font-weight:800;text-align:left;padding:.6rem .8rem}
thead th.r{text-align:right}
tbody tr{border-top:1px solid rgba(255,255,255,.04)}
tbody tr:hover{background:rgba(255,255,255,.03)}
tbody tr.top{background:var(--card2)}
tbody tr.top:hover{background:rgba(255,255,255,.09)}
tbody tr.meRow{background:rgba(255,122,72,.10)}
tbody td{padding:.58rem .8rem;font-size:.86rem;font-weight:600;white-space:nowrap}
td.nm{font-weight:800;max-width:24rem;overflow:hidden;text-overflow:ellipsis}
td.r{text-align:right;font-weight:800}
td.val{color:var(--acc2)}
td.val .suf{font-size:.66rem;color:var(--muted2);font-weight:800;letter-spacing:.08em;margin-left:.45rem}
.rkW{display:inline-flex;align-items:center;gap:.45rem}
.rk{min-width:1.9rem;font-weight:800;font-size:.9rem;color:var(--muted)}
.rk.g1{color:var(--gold)}.rk.g2{color:var(--silver)}.rk.g3{color:var(--bronze)}
.medal{width:1.15rem;height:1.15rem;display:inline-flex}
.medal svg{width:100%;height:100%}

/* ---------- Pop-up choix du pack ---------- */
#kitOverlay{position:absolute;left:0;top:0;right:0;bottom:0;z-index:10;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.82)}
#kitOverlay.show{display:flex;animation:fade .2s ease}
#kitBox{width:52rem;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.7rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#kitTitle{text-align:center;font-size:1.35rem;font-weight:800;letter-spacing:.03em;margin-bottom:.3rem}
#kitSub{text-align:center;font-size:.82rem;color:var(--muted);font-weight:600;margin-bottom:1.3rem}
#kitGrid{display:flex;gap:1rem}
.kit{flex:1;background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:1.1rem;display:flex;flex-direction:column;cursor:pointer;transition:all .15s ease}
.kit:hover{border-color:transparent;box-shadow:0 0 0 2px var(--acc2),0 .6rem 1.6rem rgba(255,99,79,.3);transform:translateY(-.25rem)}
.kit .kn{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);margin-bottom:.8rem}
.kit ul{list-style:none;display:flex;flex-direction:column;gap:.5rem;flex:1}
.kit li{display:flex;align-items:center;gap:.6rem;font-size:.95rem;font-weight:700}
.kit li:before{content:'';width:.5rem;height:.5rem;border-radius:50%;background:var(--grad);flex-shrink:0}
.kit .karm{margin-top:1rem;font-size:.8rem;font-weight:800;color:var(--green)}
.kit.kit3 .karm{color:var(--muted)}
.kit .kgo{margin-top:1rem;text-align:center;padding:.6rem;border-radius:.6rem;background:var(--card2);font-weight:800;font-size:.74rem;letter-spacing:.1em;text-transform:uppercase;color:var(--muted);transition:all .15s ease}
.kit:hover .kgo{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
#kitCancel{display:block;margin:1.3rem auto 0;padding:.6rem 1.8rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.76rem;letter-spacing:.1em;text-transform:uppercase;transition:all .15s ease}
#kitCancel:hover{color:var(--red);border-color:rgba(255,93,108,.4)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="side">
    <div id="brand">
      <div class="logo" id="logoBox">
        <img src="__LOGO__" onerror="document.getElementById('logoBox').className='logo noimg';this.style.display='none';">
        <div id="brandIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="2.6"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/></svg></div>
      </div>
      <b>GUNFIGHT</b>
    </div>
    <div id="tabs">
      <div class="tab on" data-tab="lobbies" onclick="setTab('lobbies')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2l9 5-9 5-9-5 9-5z"/><path d="M3 12l9 5 9-5"/><path d="M3 17l9 5 9-5"/></svg><span>Lobbies</span></div>
      <div class="tab" data-tab="global" onclick="setTab('global')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0V4zM7 4H4v2a3 3 0 0 0 3 3M17 4h3v2a3 3 0 0 1-3 3"/></svg><span>Classement Global</span></div>
      <div class="tab" data-tab="kd" onclick="setTab('kd')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 17l6-6 4 4 8-8"/><path d="M14 7h7v7"/></svg><span>Classement K/D</span></div>
    </div>
    <div id="closeWrap">
      <button id="closeBtn" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M6 6l12 12M18 6L6 18"/></svg>Fermer</button>
    </div>
  </div>

  <div id="main">
    <div id="top"><div id="tabTitle">Lobbies disponibles</div><div id="tabSub"></div></div>
    <div id="content"></div>
  </div>

  <div id="kitOverlay">
    <div id="kitBox">
      <div id="kitTitle">Choisis ton équipement</div>
      <div id="kitSub">Tu garderas ce pack à chaque respawn tant que tu restes en zone</div>
      <div id="kitGrid">
        <div class="kit" onclick="pickKit(1)">
          <div class="kn">Pack 1</div>
          <ul><li>USP</li><li>UMP-45</li><li>G36</li></ul>
          <div class="karm">+ 100 armure</div>
          <div class="kgo">Choisir</div>
        </div>
        <div class="kit" onclick="pickKit(2)">
          <div class="kn">Pack 2</div>
          <ul><li>Colt 1911</li><li>P90</li><li>TAR-21</li></ul>
          <div class="karm">+ 100 armure</div>
          <div class="kgo">Choisir</div>
        </div>
        <div class="kit kit3" onclick="pickKit(3)">
          <div class="kn">Pack 3</div>
          <ul><li>Tes armes perms</li></ul>
          <div class="karm">Équipement inchangé</div>
          <div class="kgo">Choisir</div>
        </div>
      </div>
      <button id="kitCancel" onclick="closeKit()">Annuler</button>
    </div>
  </div>
</div>

<script>
var DATA = __PAYLOAD__;
var state = {tab:'lobbies'};

function snd(){try{gmod.PlaySound('click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
function initial(n){n=String(n||'?').trim();return esc((n.charAt(0)||'?').toUpperCase());}
function fmt(n){n=Math.round(n||0);return String(n).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function kd(k,d){var r=d>0?k/d:k;return (r%1===0)?fmt(r):(Math.round(r*10)/10).toFixed(1);}

var MEDALS={
 1:'<svg viewBox="0 0 24 24" fill="#ffc24b"><path d="M5 3h14v2h2v3a4 4 0 0 1-4 4h-.35A6 6 0 0 1 13 15.65V18h3v3H8v-3h3v-2.35A6 6 0 0 1 7.35 12H7a4 4 0 0 1-4-4V5h2V3zm0 4v1a2 2 0 0 0 2 2V7H5zm14 0h-2v3a2 2 0 0 0 2-2V7z"/></svg>',
 2:'<svg viewBox="0 0 24 24" fill="#c9d4ef"><circle cx="12" cy="14" r="6"/><path d="M8 2h3l1.5 5L14 2h3l-3.5 7h-3L8 2z" opacity=".7"/></svg>',
 3:'<svg viewBox="0 0 24 24" fill="#e29a63"><circle cx="12" cy="14" r="6"/><path d="M8 2h3l1.5 5L14 2h3l-3.5 7h-3L8 2z" opacity=".7"/></svg>'
};

var TITLES={
 lobbies:['Lobbies disponibles',''],
 global:['Classement Global','Top 50 - Par nombre de kills'],
 kd:['Classement K/D','Top 50 - Par ratio kill/death']
};

function setTab(t){
  if(state.tab===t)return;
  snd();
  state.tab=t;
  var tabs=document.querySelectorAll('.tab');
  for(var i=0;i<tabs.length;i++)tabs[i].className='tab'+(tabs[i].getAttribute('data-tab')===t?' on':'');
  render(true);
}

function renderLobbies(d,you){
  var count=d.count||0,max=d.max||10,full=count>=max;
  var btnCls='btnJoin',btnTxt='Rejoindre';
  if(you.inZone){btnCls+=' leave';btnTxt='Quitter';}
  else if(full){btnCls+=' disabled';btnTxt='Complet';}

  var h='<div class="lobbyRow">'
    +'<div class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 2.6 3.9 5.7 3.9 9S14.5 18.4 12 21c-2.5-2.6-3.9-5.7-3.9-9S9.5 5.6 12 3z"/></svg></div>'
    +'<div class="tx"><b>Lobby Global</b><span>Lobby FFA ouvert à tous les joueurs</span></div>'
    +'<div class="cnt'+(full?' full':'')+'"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg>'+count+' <em>/ '+max+'</em></div>'
    +'<button class="'+btnCls+'" onclick="toggleJoin()">'+btnTxt+'</button>'
    +'</div>';

  var lobby=d.lobby||[];
  h+='<div class="secTitle">Dans le lobby</div>';
  if(!lobby.length){
    h+='<div class="emptyBox"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></svg>Personne dans la zone pour le moment</div>';
  }else{
    h+='<div id="inLobby">';
    for(var i=0;i<lobby.length;i++){var p=lobby[i];
      h+='<div class="pl"><div class="av">'+initial(p.name)+'</div><div class="nm">'+esc(p.name)+'</div><div class="kd">'+(p.kills||0)+' kills · '+(p.deaths||0)+' morts</div></div>';
    }
    h+='</div>';
  }
  return h;
}

function rankCell(r){
  var g=r<=3?(' g'+r):'';
  var m=MEDALS[r]?'<span class="medal">'+MEDALS[r]+'</span>':'';
  return '<span class="rkW"><span class="rk'+g+'">'+r+'</span>'+m+'</span>';
}

function renderGlobal(d,you){
  var board=d.boardKills||[];
  if(!board.length)return '<div class="emptyBox"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M7 4h10v5a5 5 0 0 1-10 0V4z"/></svg>Aucune stat enregistrée</div>';
  var h='<table><thead><tr><th>#</th><th>Joueur</th><th class="r">Kills</th></tr></thead><tbody>';
  for(var i=0;i<board.length;i++){var r=board[i];
    var cls=(r.rank<=3?'top':'')+((you.name&&r.name===you.name)?' meRow':'');
    h+='<tr class="'+cls+'"><td>'+rankCell(r.rank)+'</td><td class="nm">'+esc(r.name)+'</td><td class="r val">'+fmt(r.kills)+'<span class="suf">KILLS</span></td></tr>';
  }
  return h+'</tbody></table>';
}

function renderKD(d,you){
  var board=d.boardKD||[];
  if(!board.length)return '<div class="emptyBox"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M3 17l6-6 4 4 8-8"/></svg>Aucune stat enregistrée</div>';
  var h='<table><thead><tr><th>#</th><th>Joueur</th><th class="r">K/D</th><th class="r">Kills</th><th class="r">Deaths</th></tr></thead><tbody>';
  for(var i=0;i<board.length;i++){var r=board[i];
    var cls=(r.rank<=3?'top':'')+((you.name&&r.name===you.name)?' meRow':'');
    h+='<tr class="'+cls+'"><td>'+rankCell(r.rank)+'</td><td class="nm">'+esc(r.name)+'</td><td class="r val">'+kd(r.kills||0,r.deaths||0)+'</td><td class="r">'+fmt(r.kills)+'</td><td class="r">'+fmt(r.deaths)+'</td></tr>';
  }
  return h+'</tbody></table>';
}

function render(anim){
  var d=DATA||{},you=d.you||{};
  var t=TITLES[state.tab]||TITLES.lobbies;
  document.getElementById('tabTitle').textContent=t[0];
  document.getElementById('tabSub').textContent=t[1];

  var c=document.getElementById('content');
  var h='';
  if(state.tab==='lobbies')h=renderLobbies(d,you);
  else if(state.tab==='global')h=renderGlobal(d,you);
  else h=renderKD(d,you);
  c.innerHTML=anim?('<div class="fadeIn">'+h+'</div>'):h;
}

function toggleJoin(){
  var you=(DATA&&DATA.you)||{};
  var full=((DATA&&DATA.count)||0)>=((DATA&&DATA.max)||10);
  if(you.inZone){snd();try{gmod.Leave();}catch(e){}return;}
  if(full)return;
  openKit();
}
function openKit(){snd();document.getElementById('kitOverlay').classList.add('show');}
function closeKit(){snd();document.getElementById('kitOverlay').classList.remove('show');}
function pickKit(n){snd();try{gmod.JoinKit(n);}catch(e){}}

function closeMenu(){
  if(document.body.classList.contains('closing'))return;
  snd();
  document.body.classList.add('closing');
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}

window.ZGFUpdate=function(d){DATA=d;render(false);};
window.ZGFClose=function(){document.body.classList.add('closing');};

render(true);
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Pousse le payload JSON au JS (chunké pour la limite de RunJavascript)
function ZoneGF:PushData(sJson)
    -- Menu Lua (32 bits) : les données vont directement aux panneaux
    if IsValid(self.vFrame) and self.vFrame.bSUI then
        if self.PushDataLua then self:PushDataLua(sJson) end
        return
    end

    local vHTML = self.vHTML
    if not IsValid(vHTML) then return end

    vHTML:QueueJavascript("window.__zgfbuf='';")
    local iChunk = 4096
    for i = 1, #sJson, iChunk do
        local sPart = sJson:sub(i, i + iChunk - 1):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__zgfbuf+='" .. sPart .. "';")
    end
    vHTML:QueueJavascript("window.ZGFUpdate && ZGFUpdate(JSON.parse(window.__zgfbuf));")
end

local function reqData()
    net.Start("ZoneGF:Net")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

function ZoneGF:OpenMenu()
    if IsValid(self.vFrame) then self.vFrame:Remove() end

    -- Client 32 bits : version Lua (cl_menu_lua.lua), le DHTML épuise la mémoire
    if SunsetUI and SunsetUI.UseLua() and self.OpenMenuLua then return self:OpenMenuLua() end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then ZoneGF:CloseMenu() end
    end
    -- Poll live du lobby toutes les 2s tant que le menu est ouvert
    function vFrame:Think()
        if (self.nextReq or 0) > CurTime() then return end
        self.nextReq = CurTime() + 2
        if IsValid(ZoneGF.vHTML) then reqData() end
    end
    self.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() ZoneGF:CloseMenu() end)
    -- Rejoindre avec un pack d'armes (1/2/3) ; ferme le menu (on arrive en zone)
    vHTML:AddFunction("gmod", "JoinKit", function(n)
        local iKit = math.Clamp(math.floor(tonumber(n) or 3), 1, 3)
        net.Start("ZoneGF:Net") net.WriteUInt(2, 8) net.WriteUInt(iKit, 8) net.SendToServer()
        ZoneGF:CloseMenu()
    end)
    vHTML:AddFunction("gmod", "Leave", function()
        net.Start("ZoneGF:Net") net.WriteUInt(3, 8) net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "RequestData", function() reqData() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tUISounds[sKey] then surface.PlaySound(tUISounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
        reqData()
    end)

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return "{}" end, 1)
    -- Logo serveur (URL de la config, echappee pour l'attribut HTML)
    local sLogo = tostring(ZoneGF.Config.LogoURL or ""):gsub("[\"<>]", "")
    sHtml = sHtml:gsub("__LOGO__", function() return sLogo end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()
end

function ZoneGF:CloseMenu()
    -- Menu Lua (32 bits) : fermeture animée du kit SunsetUI
    if IsValid(self.vFrame) and self.vFrame.bSUI then
        local vMenu = self.vFrame
        self.vFrame = nil
        self.vHTML = nil
        vMenu:Close()
        return
    end

    if IsValid(self.vHTML) then
        self.vHTML:QueueJavascript("window.ZGFClose && ZGFClose();")
    end
    local vFrame = self.vFrame
    self.vFrame = nil
    self.vHTML = nil
    timer.Simple(0.22, function() if IsValid(vFrame) then vFrame:Remove() end end)
end

-- Reception des donnees serveur
net.Receive("ZoneGF:Data", function()
    local sJson = net.ReadString()
    ZoneGF:PushData(sJson)
end)

-- L'ouverture du menu se fait UNIQUEMENT via le totem (E -> net ZoneGF:OpenMenu,
-- cf. cl_marker.lua). Plus de commande console.

