-- oink.industries
-- lua source: addons/sunseteasy_qg/lua/sunseteasy_qg/cl_villa_page.lua
--[[
    Villas : la page HTML de la fenêtre (entrée et intérieur).
    cl_villa.lua l'ouvre, lui donne les données (VillaMaj) et reçoit les clics (gmod.*).
    Tout texte venu d'un joueur passe par textContent : jamais de HTML fabriqué avec un pseudo.
]]--

SunsetQG.PageVilla = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.2);
    --txt:#eef0ff; --muted:#a3a9cb; --muted2:#7d84a6;
    --acc1:#ffb155; --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b; --blue:#6fb6ff;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;font-weight:600;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1rem;height:1rem;flex-shrink:0}
button,input{font-family:inherit;color:inherit}
.cache{display:none !important}

#fond{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,7,16,.72);opacity:0;animation:apparait .2s ease forwards}
@keyframes apparait{to{opacity:1}}
#fenetre{position:absolute;left:50%;top:50%;width:46rem;height:42rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 60%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.6);animation:ouvre .28s cubic-bezier(.2,.85,.3,1) forwards}
#fenetre.large{width:66rem}
#fenetre.etroite{width:34rem}
@keyframes ouvre{from{opacity:0;transform:translate(-50%,-48.5%) scale(.97)}to{opacity:1;transform:translate(-50%,-50%) scale(1)}}
body.ferme #fond,body.ferme #fenetre{animation:part .12s ease forwards}
@keyframes part{to{opacity:0}}

/* ---------- En-tête : une photo de la villa ---------- */
#tete{position:relative;height:11.4rem;flex-shrink:0;overflow:hidden;background:linear-gradient(180deg,#7fb2e8,#e9dccb 62%,#0e7ba3 63%,#0a5f86)}
#tete img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover;object-position:50% 50%;opacity:0;transition:opacity .3s}
#tete img.ok{opacity:1}
#tete:after{content:'';position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(180deg,rgba(13,16,36,0) 0%,rgba(13,16,36,.08) 40%,rgba(13,16,36,.95) 100%)}
#titres{position:absolute;left:1.6rem;right:5rem;bottom:1rem;z-index:2}
#titres h1{font-size:1.75rem;font-weight:800;line-height:1.15;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;text-shadow:0 .1rem .6rem rgba(0,0,0,.45)}
#titres p{font-size:.86rem;color:#d3d8f0;text-shadow:0 .1rem .4rem rgba(0,0,0,.6);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#croix{position:absolute;right:1.1rem;top:1.1rem;z-index:3;width:2.3rem;height:2.3rem;border-radius:.7rem;border:1px solid var(--stroke2);background:rgba(10,13,28,.6);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:background .15s}
#croix:hover{background:rgba(255,93,108,.85)}

#corps{flex:1;min-height:0;display:flex;gap:1.6rem;padding:1.3rem 1.6rem 1.5rem}
.col{display:flex;flex-direction:column;min-height:0;min-width:0}
.col.fixe{width:25rem;flex-shrink:0}
.col.reste{flex:1}
h2{font-size:1rem;font-weight:800;margin-bottom:.8rem;display:flex;align-items:center;gap:.6rem;flex-shrink:0}
h2 .nb{font-size:.78rem;font-weight:700;color:var(--muted)}

/* ---------- Boutons, champs ---------- */
.btn{height:2.5rem;padding:0 1.1rem;border-radius:.7rem;border:1px solid var(--stroke);background:var(--card2);font-size:.86rem;font-weight:700;cursor:pointer;display:inline-flex;align-items:center;justify-content:center;gap:.5rem;white-space:nowrap;transition:background .15s,border-color .15s,opacity .15s,filter .15s}
.btn:hover{background:rgba(255,255,255,.14);border-color:var(--stroke2)}
.btn:active{transform:translateY(1px)}
.btn.fort{background:var(--grad);border-color:transparent;color:#22100a;font-weight:800}
.btn.fort:hover{filter:brightness(1.08)}
.btn.vert{background:rgba(46,230,168,.14);border-color:rgba(46,230,168,.35);color:#8ff5d2}
.btn.vert:hover{background:rgba(46,230,168,.26)}
.btn.rouge{background:rgba(255,93,108,.1);border-color:rgba(255,93,108,.32);color:#ff9aa4}
.btn.rouge:hover{background:rgba(255,93,108,.24)}
.btn[disabled]{opacity:.45;cursor:default;pointer-events:none}
.btn.grand{height:3rem;font-size:.96rem;width:100%}
.btn.petit{height:2.1rem;padding:0 .9rem;font-size:.8rem}
.champ{height:2.5rem;border-radius:.7rem;border:1px solid var(--stroke);background:rgba(6,8,20,.55);padding:0 .9rem;font-size:.9rem;font-weight:700;outline:none;min-width:0;-webkit-user-select:text;user-select:text;transition:border-color .15s}
.champ:focus{border-color:var(--acc1)}
.champ::placeholder{color:var(--muted2);font-weight:600}

/* ---------- Qui peut entrer ---------- */
.choix{display:flex;background:rgba(6,8,20,.5);border:1px solid var(--stroke);border-radius:.85rem;padding:.25rem;gap:.25rem}
.choix button{flex:1;height:2.5rem;border:0;border-radius:.65rem;background:transparent;color:var(--muted);font-size:.86rem;font-weight:700;cursor:pointer;display:flex;align-items:center;justify-content:center;gap:.5rem;transition:background .15s,color .15s}
.choix button:hover{color:var(--txt)}
.choix button.on{background:var(--card2);color:var(--txt)}
.choix button.on svg{color:var(--acc1)}
.choix button.on.pub svg{color:var(--green)}
.ligne{display:flex;gap:.6rem;margin-top:.8rem}
.ligne .champ{flex:1}
.aide{font-size:.8rem;color:var(--muted);line-height:1.45;margin-top:.7rem;min-height:2.4rem}

.moi{display:flex;align-items:center;gap:.9rem;margin-bottom:1.2rem}
.moi b{display:block;font-size:.98rem;font-weight:800}
.moi span{font-size:.8rem;color:var(--muted)}
.pousse{flex:1}
#prix{font-size:1.9rem;font-weight:800;line-height:1.2;margin-top:1.2rem;color:var(--acc1)}

/* ---------- Listes ---------- */
.liste{flex:1;min-height:0;overflow-y:auto;display:flex;flex-direction:column;padding-right:.35rem}
::-webkit-scrollbar{width:.4rem}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.14);border-radius:1rem}
.rang{flex-shrink:0;border-bottom:1px solid rgba(255,255,255,.06)}
.rang .haut{display:flex;align-items:center;gap:.85rem;min-height:3.7rem;padding:.55rem .2rem}
.rang .tx{flex:1;min-width:0}
.rang .tx b{display:block;font-size:.92rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rang .tx span{display:flex;align-items:center;gap:.4rem;font-size:.78rem;color:var(--muted);white-space:nowrap}
.rang .tx span svg{width:.8rem;height:.8rem}
.rang .tx .pub{color:var(--green)} .rang .tx .cle{color:var(--gold)} .rang .tx .inv{color:var(--blue)} .rang .tx .pro{color:var(--acc1)} .rang .tx .ban{color:#ff9aa4}
.rang .bas{display:none;padding:.1rem .2rem .8rem 3.45rem}
.rang.ouvert .bas{display:block}
.rang .bas .ligne{margin-top:0}
.rang .err{font-size:.8rem;color:#ff9aa4;margin-top:.5rem}
.rang .err:empty{display:none}
.av{position:relative;width:2.4rem;height:2.4rem;border-radius:.75rem;flex-shrink:0;overflow:hidden;background:#2a3157;display:flex;align-items:center;justify-content:center;font-size:.95rem;font-weight:800;color:#cfd6ff}
.av img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.moi .av{width:3rem;height:3rem;border-radius:.9rem;font-size:1.15rem}
.vide{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:.45rem;color:var(--muted);padding:0 2rem 1rem}
.vide b{color:var(--txt);font-size:1rem;font-weight:800}
.vide p{font-size:.86rem;line-height:1.5;max-width:24rem}
.ico{width:2.1rem;height:2.1rem;padding:0;border-radius:.6rem}
.recherche{margin-bottom:.5rem;flex-shrink:0}
#pied{display:flex;gap:.8rem;margin-top:1.1rem;flex-shrink:0}

#mot{position:absolute;left:50%;bottom:1.4rem;transform:translate(-50%,1rem);z-index:9;background:#2a1524;border:1px solid rgba(255,93,108,.5);color:#ffd5d9;border-radius:.8rem;padding:.75rem 1.2rem;font-size:.88rem;opacity:0;pointer-events:none;transition:opacity .18s,transform .18s;max-width:80%}
#mot.vu{opacity:1;transform:translate(-50%,0)}
</style>
</head>
<body>
<div id="fond"></div>
<div id="fenetre">
    <div id="tete"><img id="photo" alt=""><div id="titres"><h1 id="titre"></h1><p id="sous"></p></div><div id="croix"></div></div>
    <div id="corps">
        <!-- à l'entrée : ma villa -->
        <div class="col fixe" id="cMienne">
            <div class="moi"><div class="av" id="avMoi"></div><div><b>Ta villa</b><span id="fin"></span></div></div>
            <h2>Qui peut entrer</h2>
            <div id="placeAcces1"></div>
            <div class="pousse"></div>
            <button class="btn" id="bProlonger" style="margin-bottom:.7rem"></button>
            <button class="btn fort grand" id="bMienne"></button>
        </div>
        <!-- à l'entrée : pas de villa, en louer une -->
        <div class="col fixe" id="cLouer">
            <h2 id="tLouer"></h2>
            <p class="aide" style="margin-top:0" id="descr">Une villa avec piscine sur son île, rien que pour toi et tes invités : jacuzzi, sauna, bar, télé, billard, fléchettes, soirées. Tu choisis qui entre.</p>
            <div id="prix"></div><p class="aide" id="duree" style="margin-top:.1rem;min-height:0"></p>
            <div class="pousse"></div>
            <button class="btn vert grand" id="bEssayer" style="margin-bottom:.45rem"></button>
            <p class="aide" id="aideEssai" style="margin:0 0 .5rem;min-height:0"></p>
            <p class="aide" id="manque" style="min-height:0;margin-bottom:.7rem"></p>
            <button class="btn fort grand" id="bLouer"></button>
        </div>
        <!-- à l'entrée : les villas ouvertes -->
        <div class="col reste" id="cListe">
            <h2>Villas ouvertes <span class="nb" id="nbVillas"></span></h2>
            <div class="liste" id="villas"></div>
            <div class="vide" id="videVillas"><b>Aucune villa ouverte pour l'instant</b><p>Dès qu'un propriétaire entre chez lui, sa villa apparaît ici.</p></div>
        </div>
        <!-- à l'intérieur : qui est là -->
        <div class="col reste" id="cPresents">
            <h2>À l'intérieur <span class="nb" id="nbPresents"></span></h2>
            <div class="liste" id="presents"></div>
            <div id="pied"><button class="btn fort" id="bSortir" style="flex:1">Sortir de la villa</button><button class="btn rouge" id="bFermer">Fermer la villa</button></div>
        </div>
        <!-- à l'intérieur : le propriétaire -->
        <div class="col reste" id="cGestion">
            <h2>Qui peut entrer</h2>
            <div id="placeAcces2"></div>
            <h2 style="margin-top:1.1rem">Inviter un ami Steam <span class="nb">sans mot de passe</span></h2>
            <input class="champ recherche" id="cherche" placeholder="Chercher un ami" maxlength="32">
            <div class="liste" id="joueurs"></div>
            <div class="vide" id="videJoueurs"><p></p></div>
        </div>
    </div>
    <div id="mot"></div>
</div>

<!-- réglage de l'accès : un seul bloc, placé dans la colonne qui s'affiche -->
<div class="cache"><div id="acces">
    <div class="choix"><button class="pub" id="mPublic">Tout le monde</button><button id="mCle">Mot de passe</button></div>
    <div class="ligne" id="ligneMdp"><input class="champ" id="mdp" spellcheck="false" autocomplete="off"><button class="btn" id="bMdp">Enregistrer</button></div>
    <p class="aide" id="aideAcces"></p>
</div></div>

<script>
var SVG = {
    croix: '<path d="M6 6l12 12M18 6L6 18"/>',
    monde: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
    cle: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    lettre: '<rect x="3" y="6" width="18" height="13" rx="2"/><path d="M4 8l8 6 8-6"/>'
};
function $(id) { return document.getElementById(id); }
function ico(n) { var d = document.createElement('div'); d.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">' + SVG[n] + '</svg>'; return d.firstChild; }
function el(t, c, s) { var e = document.createElement(t); if (c) e.className = c; if (s !== undefined) e.textContent = s; return e; }
function montrer(e, b) { e.classList.toggle('cache', !b); }
function txt(e, s) { if (e.textContent !== s) e.textContent = s; }
function lua(f) { var a = Array.prototype.slice.call(arguments, 1); if (window.gmod && gmod[f]) gmod[f].apply(gmod, a); }
function liste(a) { return Array.isArray(a) ? a : []; }
function clic(e, f) { e.addEventListener('click', function(ev) { lua('Son', 'click'); f(ev); }); }
function pluriel(n, s) { return n + ' ' + s + (n > 1 ? 's' : ''); }

/* ---------- photos Steam : demandées une fois, gardées ---------- */
var photos = {};
function avatar(e, sid, nom) {
    if (e.dataset.sid === sid) return;
    e.dataset.sid = sid;
    e.textContent = (nom || '?').trim().charAt(0).toUpperCase() || '?';
    if (photos[sid]) poserPhoto(e, photos[sid]);
    else if (photos[sid] === undefined) { photos[sid] = null; lua('Avatar', sid); }
}
function poserPhoto(e, url) { var i = new Image(); i.onload = function() { if (!e.querySelector('img')) e.appendChild(i); }; i.src = url; }
function VillaAvatar(sid, url) {
    photos[sid] = url;
    var t = document.querySelectorAll('.av');
    for (var i = 0; i < t.length; i++) if (t[i].dataset.sid === sid) poserPhoto(t[i], url);
}

/* ---------- listes : une ligne par clé, jamais refaite (la saisie en cours reste en place) ---------- */
function Liste(boite, creer, remplir) {
    var rangs = {};
    this.maj = function(t) {
        var vus = {};
        t.forEach(function(d, i) {
            var r = rangs[d.cle];
            if (!r) { r = rangs[d.cle] = creer(d); boite.appendChild(r.e); }
            r.d = d; r.e.style.order = i; vus[d.cle] = true; remplir(r, d);
        });
        Object.keys(rangs).forEach(function(k) { if (!vus[k]) { boite.removeChild(rangs[k].e); delete rangs[k]; } });
    };
    this.rangs = rangs;
}
function rang() {
    var e = el('div', 'rang'), h = el('div', 'haut'), a = el('div', 'av'), x = el('div', 'tx'), n = el('b'), s = el('span');
    x.appendChild(n); x.appendChild(s); h.appendChild(a); h.appendChild(x); e.appendChild(h);
    return { e: e, haut: h, av: a, nom: n, sous: s, vu: '' };
}
function sousTitre(r, classe, icone, texte, suite) {
    var k = classe + texte + suite; if (r.vu === k) return; r.vu = k;
    r.sous.textContent = '';
    var c = el('span', classe); if (icone) c.appendChild(ico(icone)); c.appendChild(document.createTextNode(texte)); r.sous.appendChild(c);
    if (suite) r.sous.appendChild(document.createTextNode(suite));
}

/* ---------- villas ouvertes ---------- */
var D = null, ouvert = null, attente = 0;
var villas = new Liste($('villas'), function(d) {
    var r = rang();
    r.b = el('button', 'btn petit'); r.haut.appendChild(r.b);
    r.bas = el('div', 'bas'); var l = el('div', 'ligne');
    r.champ = el('input', 'champ'); r.champ.placeholder = 'Mot de passe'; r.champ.maxLength = 64; r.champ.spellcheck = false;
    r.ok = el('button', 'btn fort', 'Entrer'); l.appendChild(r.champ); l.appendChild(r.ok);
    r.err = el('div', 'err'); r.bas.appendChild(l); r.bas.appendChild(r.err); r.e.appendChild(r.bas);
    clic(r.b, function() {
        if (!r.d.mdp) return entrer(r.d.id, '');
        ouvert = ouvert === r.d.cle ? null : r.d.cle; r.err.textContent = ''; afficher();
        if (ouvert) r.champ.focus();
    });
    function valider() { if (r.champ.value) entrer(r.d.id, r.champ.value); else r.champ.focus(); }
    clic(r.ok, valider);
    r.champ.addEventListener('keydown', function(e) { if (e.keyCode === 13) valider(); });
    return r;
}, function(r, d) {
    avatar(r.av, d.sid, d.nom); txt(r.nom, 'Villa de ' + d.nom);
    var reste = ' · ' + d.n + '/' + D.places;
    if (d.essai) sousTitre(r, 'cle', 'cle', 'À l\'essai', reste);
    else if (d.invite) sousTitre(r, 'inv', 'lettre', 'Tu es invité', reste);
    else if (d.publique) sousTitre(r, 'pub', 'monde', 'Ouverte à tous', reste);
    else sousTitre(r, 'cle', 'cle', d.mdp ? 'Mot de passe' : D.superadmin ? 'Mot de passe, pas pour toi (superadmin)' : 'Mot de passe déjà donné', reste);
    var plein = d.n >= D.places && !D.superadmin, o = ouvert === d.cle && d.mdp && !plein;
    r.b.disabled = plein || occupe(); txt(r.b, plein ? 'Pleine' : o ? 'Annuler' : 'Rejoindre');
    r.b.className = 'btn petit' + (o ? '' : ' vert'); r.ok.disabled = occupe();
    r.e.classList.toggle('ouvert', !!o);
});
function majVillas() { if (D && D.vue === 'entree') villas.maj(liste(D.villas)); }

/* ---------- entrer : la fenêtre se ferme quand on est dedans ---------- */
function occupe() { return attente > Date.now(); }
function entrer(id, mdp) {
    if (occupe()) return;
    attente = Date.now() + 4000; lua('Entrer', id, mdp); afficher();
    setTimeout(afficher, 4050);
}
function VillaRefus(s) {
    attente = paye = 0;
    var r = ouvert && villas.rangs[ouvert];
    if (r && D.vue === 'entree') { r.err.textContent = s; r.champ.focus(); r.champ.select(); }
    else { var m = $('mot'); m.textContent = s; m.classList.add('vu'); clearTimeout(m.t); m.t = setTimeout(function() { m.classList.remove('vu'); }, 4000); }
    afficher();
}

/* ---------- présents, joueurs à inviter ---------- */
var presents = new Liste($('presents'), function(d) {
    var r = rang(); r.b = el('button', 'btn petit', 'Faire sortir'); r.haut.appendChild(r.b);
    clic(r.b, function() { lua('Expulser', r.d.i); });
    r.ban = el('button', 'btn rouge petit', 'Bannir'); r.ban.title = 'Il ne pourra plus revenir tant que ta villa reste ouverte'; r.haut.appendChild(r.ban);
    clic(r.ban, function() { lua('Bannir', r.d.i); });
    return r;
}, function(r, d) {
    avatar(r.av, d.sid, d.nom); txt(r.nom, d.nom); montrer(r.b, d.sortir); montrer(r.ban, d.sortir);
    sousTitre(r, d.role === 'Propriétaire' ? 'pro' : '', null, d.role, '');
});
var joueurs = new Liste($('joueurs'), function(d) {
    var r = rang(); r.b = el('button', 'btn petit'); r.haut.appendChild(r.b);
    clic(r.b, function() { lua(r.d.banni ? 'Debannir' : 'Inviter', r.d.i); });
    return r;
}, function(r, d) {
    avatar(r.av, d.sid, d.nom); txt(r.nom, d.nom); sousTitre(r, d.banni ? 'ban' : d.ami ? 'pub' : '', null, d.banni ? 'Banni de ta villa' : d.sous || 'Joueur', '');
    var deja = d.deja && !d.banni; r.b.disabled = deja; txt(r.b, d.banni ? 'Débannir' : deja ? 'Invité' : 'Inviter'); r.b.className = 'btn petit' + (deja || d.banni ? '' : ' vert');
});
function majJoueurs() {
    var f = $('cherche').value.trim().toLowerCase();
    var t = liste(D.joueurs).filter(function(d) { return !f || d.nom.toLowerCase().indexOf(f) >= 0; });
    joueurs.maj(t); montrer($('joueurs'), t.length > 0); montrer($('videJoueurs'), t.length === 0);
    txt($('videJoueurs').firstChild, f ? 'Aucun ami connecté avec ce nom.' : 'Aucun de tes amis Steam n\'est connecté.');
}

/* ---------- accès ---------- */
var modeVu = 0, mdpConnu = null, saisieMode = 0;
function majAcces(v) {
    var mode = saisieMode || v.mode, cle = mode === 2, c = $('mdp');
    // le mot de passe enregistré remplit le champ, sauf si on est en train d'en taper un autre
    if (mdpConnu !== v.mdp) { if (mdpConnu === null || c.value === mdpConnu || document.activeElement !== c) c.value = v.mdp; mdpConnu = v.mdp; }
    if (saisieMode === v.mode) saisieMode = 0;
    $('mPublic').classList.toggle('on', !cle); $('mCle').classList.toggle('on', cle);
    montrer($('ligneMdp'), cle);
    var change = c.value !== v.mdp || v.mode !== 2;
    $('bMdp').disabled = !change; txt($('bMdp'), change ? 'Enregistrer' : 'Enregistré');
    txt($('aideAcces'), !cle ? 'N\'importe quel joueur peut entrer tant que ta villa est ouverte.'
        : 'De ' + D.mdpMin + ' à ' + D.mdpMax + ' caractères, sans espace. N\'utilise pas un mot de passe que tu as ailleurs.');
}
function enregistrer() { lua('Acces', 2, $('mdp').value); }

/* ---------- louer, prolonger : un deuxième clic confirme avant de payer ---------- */
var payer = 0, paye = 0;
function majLocation(o, v) {
    var b = $(v ? 'bProlonger' : 'bLouer'), semaine = o.jours === 7 ? 'une semaine' : o.jours + ' jours', sur = payer > Date.now(), cours = paye > Date.now();
    txt($('prix'), o.prix); txt($('duree'), 'pour ' + semaine + ', avec ton argent en poche.');
    txt($('manque'), o.manque ? 'Il te manque ' + o.manque + ' en poche.' : '');
    b.disabled = !!o.manque || cours;
    txt(b, cours ? 'Paiement...' : sur ? 'Payer ' + o.prix + ' ?' : v ? (o.manque ? 'Prolonger : il te manque ' + o.manque : 'Prolonger d\'' + semaine + ' (' + o.prix + ')') : 'Louer ' + semaine);
}
function louer() {
    if (paye > Date.now()) return;
    if (payer > Date.now()) { payer = 0; paye = Date.now() + 3000; lua('Louer'); setTimeout(afficher, 3050); }
    else { payer = Date.now() + 4000; setTimeout(afficher, 4050); }
    afficher();
}

/* ---------- essayer : quelques minutes, tout seul, une seule fois. En cours : la même colonne, pour la garder ---------- */
function majEssai(dehors, o) {
    var e = D.essai;
    txt($('tLouer'), e ? 'Ton essai : encore ' + e : o ? 'Loue ta villa' : 'Essaie une villa');
    txt($('descr'), e ? 'Pendant l\'essai, personne ne peut te rejoindre.' + (o ? ' Pour garder la villa et inviter tes amis, loue-la.' : '') : 'Une villa avec piscine sur son île, rien que pour toi et tes invités : jacuzzi, sauna, bar, télé, billard, fléchettes, soirées. Tu choisis qui entre.');
    montrer($('prix'), !!o); montrer($('duree'), !!o); montrer($('manque'), !!o); montrer($('bLouer'), !!o);
    montrer($('bEssayer'), dehors && !!(e || D.minutes)); montrer($('aideEssai'), dehors && !e && !!D.minutes);
    txt($('bEssayer'), e ? 'Retourner dans la villa' : 'Essayer ' + D.minutes + ' minutes'); $('bEssayer').disabled = occupe();
    txt($('aideEssai'), 'Gratuit, une seule fois. Tu es tout seul : personne ne peut te rejoindre.');
}

/* ---------- affichage ---------- */
function afficher() {
    if (!D) return;
    var dehors = D.vue === 'entree', v = D.mienne, o = (dehors || D.essai) && D.location || null, louable = !v && !!(o || D.essai || D.minutes), gere = !dehors && D.moi && !D.essai, large = dehors ? !!v || louable : gere || louable;
    $('fenetre').className = large ? 'large' : dehors ? '' : 'etroite';
    txt($('titre'), D.titre); txt($('sous'), D.sous);
    montrer($('cMienne'), dehors && !!v); montrer($('cLouer'), louable); montrer($('bProlonger'), !!v && !!o); if (louable) majEssai(dehors, o); if (o) majLocation(o, v); montrer($('cListe'), dehors); montrer($('cPresents'), !dehors); montrer($('cGestion'), gere);
    if (v) { var p = $(dehors ? 'placeAcces1' : 'placeAcces2'); if ($('acces').parentNode !== p) p.appendChild($('acces')); majAcces(v); }
    if (dehors) {
        if (v) { avatar($('avMoi'), D.sid, D.nom); txt($('fin'), v.fin); txt($('bMienne'), v.n > 0 ? 'Rejoindre ma villa (' + v.n + ' à l\'intérieur)' : 'Entrer dans ma villa'); $('bMienne').disabled = occupe(); }
        var t = liste(D.villas); montrer($('villas'), t.length > 0); montrer($('videVillas'), t.length === 0);
        txt($('nbVillas'), t.length ? String(t.length) : ''); majVillas();
    } else {
        txt($('nbPresents'), D.n + '/' + D.places); presents.maj(liste(D.presents)); montrer($('bFermer'), gere);
        txt($('bSortir'), gere && liste(D.presents).length > 1 ? 'Sortir (tout le monde sort)' : 'Sortir de la villa');
        if (gere) majJoueurs();
    }
    verifierSaisie();
}
function VillaMaj(d) { if (D && D.vue !== d.vue) ouvert = null; D = d; afficher(); }
function VillaFerme() { document.body.classList.add('ferme'); }

// pendant qu'on tape, la touche E ne doit pas fermer la fenêtre. Revérifié à chaque affichage : un champ
// caché ou enlevé ne prévient pas toujours qu'il a perdu la main.
var tape = false;
function verifierSaisie() {
    var a = document.activeElement, b = !!a && a.tagName === 'INPUT' && a.offsetParent !== null;
    if (b !== tape) { tape = b; lua('Saisie', b); }
}
document.addEventListener('focusin', verifierSaisie);
document.addEventListener('focusout', function() { setTimeout(verifierSaisie, 0); });

$('croix').appendChild(ico('croix'));
$('mPublic').insertBefore(ico('monde'), $('mPublic').firstChild); $('mCle').insertBefore(ico('cle'), $('mCle').firstChild);
clic($('croix'), function() { lua('Fermer'); });
$('fond').addEventListener('mousedown', function() { lua('Fermer'); });
clic($('bMienne'), function() { ouvert = null; entrer(0, ''); });
clic($('bLouer'), louer); clic($('bProlonger'), louer);
clic($('bEssayer'), function() {
    if (D.essai) return entrer(0, '');
    if (occupe()) return;
    attente = Date.now() + 4000; lua('Essayer'); afficher(); setTimeout(afficher, 4050);
});
clic($('mPublic'), function() { saisieMode = 0; lua('Acces', 1, ''); afficher(); });
// on montre le champ déjà rempli : rien ne change tant qu'on n'a pas enregistré
clic($('mCle'), function() { if (D.mienne.mode !== 2) { saisieMode = 2; afficher(); $('mdp').focus(); $('mdp').select(); } });
clic($('bMdp'), enregistrer);
$('mdp').addEventListener('input', afficher);
$('mdp').addEventListener('keydown', function(e) { if (e.keyCode === 13 && !$('bMdp').disabled) enregistrer(); });
$('cherche').addEventListener('input', majJoueurs);
clic($('bSortir'), function() { lua('Sortir'); });
var confirme = 0;
clic($('bFermer'), function() {
    var b = $('bFermer');
    if (confirme > Date.now()) return lua('FermerVilla');
    confirme = Date.now() + 3000; b.textContent = 'Faire sortir tout le monde ?';
    setTimeout(function() { b.textContent = 'Fermer la villa'; }, 3000);
});
$('photo').onload = function() { this.classList.add('ok'); };
$('photo').src = '__PHOTO__';
VillaMaj(__DONNEES__);
lua('Pret');
</script>
</body>
</html>]==]

