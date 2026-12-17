-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/cl_page_html.lua
--[[
    Villa sur l'île : la page HTML des menus (télé, musique, ambiance, bar, frigo, jeux). cl_page.lua l'ouvre, lui donne les données
    (Maj) et reçoit les clics (villa.*). Même style que la fenêtre de gestion de la villa (sunseteasy_qg/cl_villa_page.lua).
    Tout texte venu d'un joueur ou de YouTube passe par textContent : jamais de HTML fabriqué avec.
]]
SunsetVilla.PageHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{--card2:rgba(255,255,255,.08);--stroke:rgba(255,255,255,.09);--stroke2:rgba(255,255,255,.2);--txt:#eef0ff;--muted:#a3a9cb;--muted2:#7d84a6;--acc1:#ffb155;--grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);--gold:#ffc24b}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 58, 100vw / 92))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;font-weight:600;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1rem;height:1rem;flex-shrink:0}
button,input{font-family:inherit;color:inherit}
.cache{display:none !important}
#fond{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,7,16,.55);opacity:0;animation:apparait .2s ease forwards}
#fond.clair{background:transparent}
@keyframes apparait{to{opacity:1}}
#fenetre{position:absolute;left:50%;top:50%;width:34rem;transform:translate(-50%,-50%);border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 60%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2rem 5rem rgba(0,0,0,.55);opacity:0;animation:apparait .22s ease forwards}
#fenetre.media{width:66rem}
#fenetre.maison{left:auto;right:3rem;width:24rem;transform:translate(0,-50%)}
#fenetre.conso{width:36rem}
#fenetre.jeu,#fenetre.defi{width:28rem}
#haut{display:flex;align-items:center;gap:1rem;padding:1.2rem 1.4rem .9rem}
#haut h1{font-size:1.35rem;font-weight:800;line-height:1.2}
#haut p{font-size:.82rem;color:var(--muted);margin-top:.25rem}
#haut p:empty{display:none}
#haut .t{flex:1;min-width:0}
#croix{width:2.2rem;height:2.2rem;border-radius:.7rem;border:1px solid var(--stroke);background:var(--card2);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:background .15s;flex-shrink:0}
#croix:hover{background:rgba(255,93,108,.8)}
.vue{padding:0 1.4rem 1.4rem}
h2{font-size:.86rem;font-weight:700;color:var(--muted);margin:1.1rem 0 .6rem}
h2:first-child{margin-top:0}
.btn{height:2.6rem;padding:0 1.1rem;border-radius:.7rem;border:1px solid var(--stroke);background:var(--card2);font-size:.88rem;font-weight:700;cursor:pointer;display:inline-flex;align-items:center;justify-content:center;gap:.5rem;white-space:nowrap;transition:background .15s,border-color .15s,filter .15s,opacity .15s}
.btn:hover{background:rgba(255,255,255,.14);border-color:var(--stroke2)}
.btn:active{transform:translateY(1px)}
.btn.fort{background:var(--grad);border-color:transparent;color:#22100a;font-weight:800}
.btn.fort:hover{filter:brightness(1.08)}
.btn.rouge{background:rgba(255,93,108,.1);border-color:rgba(255,93,108,.32);color:#ff9aa4}
.btn.rouge:hover{background:rgba(255,93,108,.24)}
.btn[disabled]{opacity:.45;cursor:default;pointer-events:none}
.ligne{display:flex;gap:.6rem}
.ligne .e{flex:1;min-width:0}
.champ{height:2.6rem;width:100%;border-radius:.7rem;border:1px solid var(--stroke);background:rgba(6,8,20,.55);padding:0 .9rem;font-size:.9rem;font-weight:600;outline:none;-webkit-user-select:text;user-select:text;transition:border-color .15s}
.champ:focus{border-color:var(--acc1)}
.champ::placeholder{color:var(--muted2)}
::-webkit-scrollbar{width:.4rem}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.14);border-radius:1rem}

/* télé et musique */
.deux{display:flex;gap:1.6rem}
.deux .g{width:38rem;flex-shrink:0}
.deux .d{flex:1;min-width:0;display:flex;flex-direction:column}
#trou{position:relative;overflow:hidden;width:38rem;height:21.375rem;border-radius:.6rem;background:#05060d;display:flex;align-items:center;justify-content:center;text-align:center;color:var(--muted);font-size:.9rem;line-height:1.5;padding:2rem}
#poste{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;align-items:center;justify-content:center;padding:2rem;background:radial-gradient(circle at 50% 120%,rgba(255,122,72,.45),transparent 62%),radial-gradient(circle at 15% 0,rgba(86,98,220,.3),transparent 55%),#0a0c1e}
#poste b{font-size:2rem;font-weight:800;color:var(--txt);line-height:1.2}
#poste em{font-style:normal;font-size:.84rem;color:var(--muted);margin-top:.5rem}
#onde{display:flex;align-items:flex-end;gap:.35rem;height:4.2rem;margin-bottom:1.5rem}
#onde i{width:.55rem;height:100%;border-radius:.3rem;background:var(--grad);transform-origin:50% 100%;transform:scaleY(.12);animation:onde 1s ease-in-out infinite alternate}
#onde.fixe i{animation:none}
@keyframes onde{0%{transform:scaleY(.14)}35%{transform:scaleY(.7)}60%{transform:scaleY(.32)}100%{transform:scaleY(1)}}
#radios{display:grid;grid-template-columns:repeat(3,1fr);gap:.45rem}
#radios .btn{padding:0 .3rem;height:2.3rem;font-size:.8rem}
#radios .btn.on{background:rgba(255,177,85,.16);border-color:var(--acc1);color:var(--acc1)}
#blocRadios{margin-bottom:1.1rem}
#aide{font-size:.8rem;color:var(--muted);margin-top:.6rem;height:1.2rem;overflow:hidden}
#aide.pub{color:var(--gold)}
#titre{font-size:1rem;font-weight:700;margin-top:.5rem;height:1.4rem;line-height:1.4rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#cmd{margin-top:.8rem}
#vol{display:flex;align-items:center;gap:1rem;margin-top:1.1rem;font-size:.86rem}
#vol span{color:var(--muted);white-space:nowrap}
#vol b{width:3.2rem;text-align:right}
input[type=range]{-webkit-appearance:none;flex:1;height:.45rem;border-radius:1rem;background:linear-gradient(90deg,var(--acc1) var(--v,60%),rgba(255,255,255,.12) var(--v,60%));outline:none;cursor:pointer}
input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:1.2rem;height:1.2rem;border-radius:50%;background:#fff;box-shadow:0 .1rem .4rem rgba(0,0,0,.4)}
#titres{flex:1;overflow-y:auto;min-height:0;max-height:19rem}
#titres .r{display:flex;align-items:center;gap:.6rem;border-bottom:1px solid rgba(255,255,255,.06);padding:.35rem 0}
#titres .r span{flex:1;min-width:0;font-size:.84rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#titres .btn{height:2rem;padding:0 .7rem;font-size:.78rem}
#aucun{font-size:.84rem;color:var(--muted2);line-height:1.5}

/* ambiance */
#ambs{display:flex;gap:.6rem}
#ambs button{flex:1;height:6rem;border-radius:.9rem;border:2px solid transparent;cursor:pointer;display:flex;align-items:flex-end;padding:.6rem .7rem;font-size:.84rem;font-weight:800;text-align:left;line-height:1.2;text-shadow:0 .1rem .5rem rgba(0,0,0,.7);transition:border-color .15s,filter .15s;filter:saturate(.75) brightness(.8)}
#ambs button:hover{filter:none}
#ambs button.on{border-color:var(--acc1);filter:none}
#ambs .jour{background:radial-gradient(circle at 72% 26%,#fff6cf 0 9%,rgba(255,240,190,.35) 10% 18%,transparent 30%),linear-gradient(180deg,#4fa8e8 0,#b9e2f6 58%,#1f8fb4 59%,#127096 100%)}
#ambs .soir{background:radial-gradient(circle at 68% 34%,#ffe6a0 0 10%,rgba(255,190,110,.5) 11% 22%,transparent 40%),linear-gradient(180deg,#4b2c6b 0,#d9576a 34%,#ffa75a 58%,#6a3550 59%,#2a1c3c 100%)}
#ambs .nuit{background:radial-gradient(circle at 74% 22%,#f1f4ff 0 7%,transparent 8%),radial-gradient(circle at 20% 20%,#fff 0 .8%,transparent 1.4%),radial-gradient(circle at 42% 34%,#cfd8ff 0 .8%,transparent 1.4%),radial-gradient(circle at 30% 44%,#fff 0 .6%,transparent 1.2%),linear-gradient(180deg,#070b24 0,#17204e 58%,#0b1433 59%,#060a1e 100%)}
#bFete{width:100%;margin-top:.8rem;height:3rem}
#bFete i{width:.7rem;height:.7rem;border-radius:50%;background:#22100a;animation:bat 1s infinite}
@keyframes bat{0%{transform:scale(1.35);opacity:1}70%,100%{transform:scale(.7);opacity:.35}}
#bpm{flex:1;display:flex;align-items:center;justify-content:center;font-size:.95rem;font-weight:800}
#tape{width:100%;margin-top:.6rem}

/* bar, frigo */
#produits{display:grid;grid-template-columns:repeat(4,1fr);gap:.7rem}
#produits button{border:1px solid var(--stroke);background:rgba(255,255,255,.04);border-radius:.9rem;cursor:pointer;padding:.7rem .4rem;display:flex;flex-direction:column;align-items:center;gap:.4rem;font-size:.84rem;font-weight:700;transition:background .15s,border-color .15s,transform .15s}
#produits button:hover{background:rgba(255,255,255,.1);border-color:var(--acc1);transform:translateY(-.15rem)}
#produits img{width:4.6rem;height:4.6rem}
#produits small{font-size:.72rem;color:var(--muted);font-weight:600}

/* jeux */
#mises{display:grid;grid-template-columns:repeat(3,1fr);gap:.5rem}
#mises button.on{background:rgba(255,177,85,.16);border-color:var(--acc1);color:var(--acc1)}
#joueurs{max-height:16rem;overflow-y:auto}
#joueurs .r{display:flex;align-items:center;gap:.8rem;border-bottom:1px solid rgba(255,255,255,.06);padding:.5rem 0}
#joueurs .r span{flex:1;min-width:0;font-size:.92rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#joueurs .btn{height:2.1rem;font-size:.8rem}
#seul{width:100%;height:3rem}
#blocDefi{margin-top:1.1rem}
#personne{font-size:.84rem;color:var(--muted);line-height:1.5;margin-top:1rem}
#defiTxt{font-size:1rem;line-height:1.5;margin-bottom:1.2rem}
#defiTxt b{color:var(--acc1)}

#mot{position:absolute;left:50%;bottom:1.2rem;transform:translate(-50%,1rem);z-index:9;background:#20254a;border:1px solid var(--stroke2);border-radius:.8rem;padding:.7rem 1.1rem;font-size:.86rem;opacity:0;pointer-events:none;transition:opacity .18s,transform .18s;max-width:90%}
#mot.vu{opacity:1;transform:translate(-50%,0)}
</style>
</head>
<body>
<div id="fond"></div>
<div id="fenetre">
    <div id="haut"><div class="t"><h1 id="nom"></h1><p id="sous"></p></div><div id="croix"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></div></div>

    <div class="vue deux" id="v_media">
        <div class="g">
            <div id="trou"><span id="vide"></span><div id="poste"><div id="onde"></div><b id="posteNom"></b><em id="posteDe"></em></div></div>
            <p id="aide"></p>
            <div id="titre"></div>
            <div class="ligne" id="cmd"><button class="btn e" id="bPause"></button><button class="btn e" id="bSuivant">Suivant</button><button class="btn rouge e" id="bStop">Arrêter</button></div>
            <div id="vol"><span>Volume pour tout le monde</span><input type="range" id="curseur" min="0" max="100"><b id="volTxt"></b></div>
        </div>
        <div class="d">
            <div id="blocRadios"><h2>Radios sans pub</h2><div id="radios"></div></div>
            <h2>Mettre une vidéo</h2>
            <input class="champ" id="lien" placeholder="Lien YouTube (Ctrl+V)" maxlength="300" spellcheck="false" autocomplete="off">
            <div class="ligne" style="margin-top:.6rem"><button class="btn fort e" id="bLire">Lire</button><button class="btn e" id="bFile">À la suite</button></div>
            <h2>Mes derniers titres</h2>
            <div id="titres"></div>
            <p id="aucun">Les vidéos que tu écoutes ici apparaîtront dans cette liste.</p>
        </div>
    </div>

    <div class="vue" id="v_maison">
        <div id="ambs"></div>
        <button class="btn" id="bFete"><i></i><span></span></button>
        <h2>Rythme des lumières</h2>
        <div class="ligne"><button class="btn" id="bMoins">−</button><div id="bpm"></div><button class="btn" id="bPlus">+</button></div>
        <button class="btn" id="tape"></button>
    </div>

    <div class="vue" id="v_conso"><div id="produits"></div></div>

    <div class="vue" id="v_jeu">
        <button class="btn fort" id="seul">Jouer seul</button>
        <div id="blocDefi">
            <div id="blocMise"><h2>Mise de chacun</h2><div id="mises"></div></div>
            <h2>Défier quelqu'un</h2><div id="joueurs"></div>
        </div>
        <p id="personne">Personne d'autre de ton groupe n'est dans la villa pour un défi.</p>
    </div>

    <div class="vue" id="v_defi">
        <p id="defiTxt"></p>
        <div class="ligne"><button class="btn fort e" id="bOui"></button><button class="btn" id="bNon">Refuser</button></div>
    </div>
    <div id="mot"></div>
</div>

<script>
var D = null;
function $(id) { return document.getElementById(id); }
function el(t, c, s) { var e = document.createElement(t); if (c) e.className = c; if (s !== undefined) e.textContent = s; return e; }
function montrer(e, b) { e.classList.toggle('cache', !b); }
function txt(e, s) { if (e.textContent !== s) e.textContent = s; }
function liste(a) { return Array.isArray(a) ? a : []; }
function lua() { if (window.villa && villa.fait) villa.fait.apply(villa, arguments); }
function clic(e, f) { e.addEventListener('click', function(ev) { lua('son'); f(ev); }); }
function nombre(n) { return String(Math.floor(n)).replace(/\B(?=(\d{3})+$)/g, ' '); }
function Mot(s) { var m = $('mot'); m.textContent = s; m.classList.add('vu'); clearTimeout(m.t); m.t = setTimeout(function() { m.classList.remove('vu'); }, 4000); }

/* ---------- télé et musique ---------- */
var tire = false, envoi = 0, titresVus = '';
// place du lecteur dans la fenêtre : le jeu y pose la vraie vidéo, cliquable
function trou() { var r = $('trou').getBoundingClientRect(); if (window.villa && villa.trou) villa.trou(Math.round(r.left), Math.round(r.top), Math.round(r.width), Math.round(r.height)); }
function lire(ordre, v) { v = v || $('lien').value.trim(); if (!v) { $('lien').focus(); return; } lua(ordre, v); $('lien').value = ''; }
function majVolume(n) { $('curseur').value = n; $('curseur').style.setProperty('--v', n + '%'); txt($('volTxt'), n + ' %'); }
function media() {
    var joue = D.video !== '', r = D.radio, rs = liste(D.radios);
    montrer($('poste'), !!r); montrer($('vide'), !r); montrer($('blocRadios'), rs.length > 0);
    if (r) { txt($('posteNom'), r.nom); txt($('posteDe'), r.de + ', en direct'); $('onde').classList.toggle('fixe', D.pause || r.rate); }
    if (!$('onde').firstChild) {
        rs.forEach(function(q) { var b = el('button', 'btn', q.nom); b.title = q.de; b.cle = q.cle; clic(b, function() { lua('radio', q.cle); }); $('radios').appendChild(b); });
        for (var i = 0; i < 15; i++) { var o = el('i'); o.style.animationDuration = .55 + (i * 37 % 11) / 14 + 's'; o.style.animationDelay = -(i * 53 % 17) / 9 + 's'; $('onde').appendChild(o); }
    }
    [].forEach.call($('radios').children, function(b) { b.classList.toggle('on', b.cle === D.video); });
    txt($('vide'), !D.possible ? 'Il faut le GMod 64 bits pour les vidéos (Steam > Propriétés > Bêtas > x86-64).' : joue ? 'Chargement...' : rs.length ? 'Rien en cours. Choisis une radio ou colle un lien YouTube à droite.' : 'Rien en cours. Colle un lien YouTube à droite.');
    $('aide').className = D.bloque ? 'pub' : '';
    txt($('aide'), !joue ? '' : r ? r.rate ? 'Cette radio ne répond pas. Nouvel essai dans quelques secondes.' : 'Radio en direct, sans pub.' : D.bloque ? 'Une pub ? Clique sur « Passer » directement dans l\'image.' : 'Tu peux cliquer dans l\'image, par exemple pour passer une pub.');
    txt($('titre'), r ? r.morceau : joue ? D.titre || '...' : '');
    txt($('bPause'), D.pause ? 'Reprendre' : 'Pause');
    $('bPause').disabled = $('bStop').disabled = $('bSuivant').disabled = !joue;
    txt($('bSuivant'), D.file > 0 ? 'Suivant (' + D.file + ')' : 'Suivant');
    if (!tire) majVolume(D.volume);
    var t = liste(D.titres), k = JSON.stringify(t);
    if (k !== titresVus) {
        titresVus = k; $('titres').textContent = '';
        t.forEach(function(q) {
            var r = el('div', 'r'), a = el('button', 'btn', 'Lire'), b = el('button', 'btn', 'À la suite');
            r.appendChild(el('span', '', q.t)); r.appendChild(a); r.appendChild(b); $('titres').appendChild(r);
            clic(a, function() { lire('lire', q.v); }); clic(b, function() { lire('file', q.v); });
        });
    }
    montrer($('titres'), t.length > 0); montrer($('aucun'), t.length === 0);
}
$('curseur').addEventListener('input', function() { tire = true; majVolume(+this.value); var n = Date.now(); if (n - envoi > 180) { envoi = n; lua('volume', +this.value); } });
$('curseur').addEventListener('change', function() { var v = +this.value; setTimeout(function() { lua('volume', v); }, 130); setTimeout(function() { tire = false; }, 600); this.blur(); });
$('lien').addEventListener('keydown', function(e) { if (e.keyCode === 13) lire('lire'); });
clic($('bLire'), function() { lire('lire'); }); clic($('bFile'), function() { lire('file'); });
clic($('bPause'), function() { lua('pause'); }); clic($('bSuivant'), function() { lua('suivant'); }); clic($('bStop'), function() { lua('stop'); });
window.addEventListener('resize', function() { if (D && D.vue === 'media') trou(); });

/* ---------- ambiance ---------- */
function maison() {
    if (!$('ambs').firstChild) liste(D.ambs).forEach(function(a) { var b = el('button', a.id, a.nom); b.id = 'a_' + a.id; clic(b, function() { lua('amb', a.id); }); $('ambs').appendChild(b); });
    liste(D.ambs).forEach(function(a) { $('a_' + a.id).classList.toggle('on', D.amb === a.id); });
    $('bFete').classList.toggle('fort', D.fete); txt($('bFete').querySelector('span'), D.fete ? 'Arrêter la soirée' : 'Lancer la soirée');
    var i = $('bFete').querySelector('i'), s = 60 / D.bpm; montrer(i, D.fete);
    i.style.animationDuration = s + 's'; i.style.animationDelay = -(((D.temps - D.phase) % s + s) % s) + 's';
    txt($('bpm'), Math.round(D.bpm) + ' bpm'); txt($('tape'), D.coups > 0 && D.coups < 4 ? 'Encore ' + (4 - D.coups) + '...' : 'Tape en rythme avec la musique');
}
clic($('bFete'), function() { lua('fete'); }); clic($('bMoins'), function() { lua('rythme', -2); }); clic($('bPlus'), function() { lua('rythme', 2); });
$('tape').addEventListener('mousedown', function() { lua('tape'); });

/* ---------- bar, frigo ---------- */
function conso() {
    if ($('produits').firstChild) return;
    liste(D.produits).forEach(function(p) {
        var b = el('button'), i = new Image(); if (p.image) i.src = 'data:image/webp;base64,' + p.image; b.appendChild(i); b.appendChild(el('span', '', p.nom)); b.appendChild(el('small', '', p.info));
        clic(b, function() { lua('prendre', p.id); }); $('produits').appendChild(b);
    });
}

/* ---------- jeux ---------- */
var mise = 0, joueursVus = null;
function jeu() {
    var t = liste(D.joueurs), k = JSON.stringify(t);
    montrer($('blocDefi'), t.length > 0); montrer($('personne'), t.length === 0); montrer($('blocMise'), D.riche);
    if (!$('mises').firstChild) liste(D.mises).forEach(function(m) { var b = el('button', 'btn' + (m === 0 ? ' on' : ''), m === 0 ? 'Sans mise' : nombre(m) + ' €'); clic(b, function() { mise = m; [].forEach.call($('mises').children, function(c) { c.classList.toggle('on', c === b); }); }); $('mises').appendChild(b); });
    if (k === joueursVus) return; joueursVus = k; $('joueurs').textContent = '';
    t.forEach(function(j) { var r = el('div', 'r'), b = el('button', 'btn', 'Défier'); r.appendChild(el('span', '', j.nom)); r.appendChild(b); $('joueurs').appendChild(r); clic(b, function() { lua('defier', j.uid, D.riche ? mise : 0); }); });
}
clic($('seul'), function() { lua('seul'); });
function defi() {
    var p = $('defiTxt'); p.textContent = ''; p.appendChild(el('b', '', D.qui)); p.appendChild(document.createTextNode(D.mise > 0 ? ' te défie. Mise : ' + D.miseTxt + ' chacun, le gagnant prend tout.' : ' te défie, sans mise.'));
    txt($('bOui'), D.mise > 0 ? 'Accepter (' + D.miseTxt + ')' : 'Accepter');
}
clic($('bOui'), function() { lua('accepter'); }); clic($('bNon'), function() { lua('refuser'); });

/* ---------- affichage ---------- */
var VUES = { media: media, maison: maison, conso: conso, jeu: jeu, defi: defi };
function Maj(d) {
    var neuf = !D; D = d;
    if (neuf) {
        $('fenetre').className = d.vue; $('fond').className = d.vue === 'maison' ? 'clair' : '';
        Object.keys(VUES).forEach(function(v) { montrer($('v_' + v), v === d.vue); });
    }
    txt($('nom'), d.nom); txt($('sous'), d.sous || ''); VUES[d.vue]();
    if (neuf && d.vue === 'media') { trou(); if (document.fonts && document.fonts.ready) document.fonts.ready.then(trou); setTimeout(trou, 400); }
}
// pendant qu'on tape un lien, la touche E ne doit pas fermer la fenêtre
var tape = false;
function saisie() { var a = document.activeElement, b = !!a && a.id === 'lien'; if (b !== tape) { tape = b; lua('saisie', b); } }
document.addEventListener('focusin', saisie); document.addEventListener('focusout', function() { setTimeout(saisie, 0); });
clic($('croix'), function() { lua('fermer'); });
$('fond').addEventListener('mousedown', function() { lua('fermer'); });
function Debut() { if (!D) Maj(__DONNEES__); }
if (window.villa) Debut(); else { var attendre = setInterval(function() { if (window.villa) { clearInterval(attendre); Debut(); } }, 20); }
</script>
</body>
</html>]==]

