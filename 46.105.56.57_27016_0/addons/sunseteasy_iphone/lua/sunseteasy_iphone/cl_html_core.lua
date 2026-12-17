-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_html_core.lua
--[[
    SunsetEasyRP - iPhone
    Interface, morceau 2/3 : le script du telephone (etat, ecrans, appels, SMS,
    photos, X, Snap, reglages, Marley...). Voir l'en-tete de cl_html_style.lua.
]]--

SunsetPhone.HTMLParts[2] = [==[<script>
/* ============================================================
   Etat
   ============================================================ */
var ASSETS = '__ASSETS__';
var S = {
  ready:false, open:false, locked:true, app:null, sub:null, tab:{},
  apps:[], me:{name:'', number:''}, carrier:'', version:'',
  contacts:[], convs:{}, names:{}, unread:{}, notifs:[], directory:[], services:[], badges:{x:0, snap:0},
  reacts:{},   /* [id du message] = { "\u2764": 2, mine: "\u2764" } */
  wallpapers:[], settings:{wallpaper:'night', silent:false, sounds:true, streamer:false}, notes:[],
  call:null, callSince:0, recents:[], dial:'', calc:null, bannerT:null, islandT:null, alertCb:null,
  photos:[], photoUrls:{}, photoRemote:{}, photoReq:{}, photoRetry:{}, photoTries:{}, photosLoaded:false, photosLoading:false, uploading:false, pendingPhoto:null,
  card:{name:'', number:'', url:'', photo:0}, nearby:[], ccOpen:false, ccView:null, airdrop:null, sendPhoto:null, cardEdit:false,
  blocked:[], noteSaved:true, noteT:null,
  x:{ me:null, view:'home', list:[], trends:[], notifs:[], thread:null, target:null, query:'', loading:false, draft:null, pickPhoto:0, staff:false, mySteam:null },
  pr:{ list:[], total:'', loaded:false, timer:null },
  wt:{ list:[], loaded:false, loading:false, at:0 },
  ad:{ list:[], cat:'tous', query:'', loaded:false, loading:false, pickPhoto:0,
       draft:{title:'', text:'', price:'', cat:'objet'} },
  sc:{ list:[], log:[], alarm:0, loaded:false, timer:null },
  fa:{ data:null, loaded:false, chat:[], unread:0, mySteam:null },
  gm:{},
  dk:{ list:[], cat:'tous', query:'', loaded:false, loading:false, handle:'', staff:false, pickPhoto:0,
       draft:{title:'', text:'', price:'', cat:'dark_arme'}, taps:0, tapT:0, name:'' },
  gv:{ data:null, loaded:false, timer:null },
  pl:{ data:null, file:null, loaded:false, timer:null, q:'' },
  mk:{ data:null, loaded:false, timer:null, tick:null, idleT:null, exprT:null, sayT:null, msg:'', name:'', breed:'husky', busy:false, mood:'' },
  st:{ list:[], coins:0, admin:false, number:'', ready:true, loaded:false,
       form:{id:0, type:'wall', name:'', file:'', price:'100', secs:''}, wanted:'' },
  sn:{ me:null, mySteam:null, friends:[], requests:[], chat:null, target:null, loaded:false, capturing:false, ready:false, pick:{}, setupHandle:'', setupName:'', setupUrl:'', setupPhoto:0 }
};
var DIGITS = 10; /* longueur d'un numero */
S.avatars = {}; /* numero -> {url, remote} recu avec les contacts */
var FR_DAYS = ['dimanche','lundi','mardi','mercredi','jeudi','vendredi','samedi'];
var FR_MONTHS = ['janvier','février','mars','avril','mai','juin','juillet','août','septembre','octobre','novembre','décembre'];
var $ = function(id){ return document.getElementById(id); };
function esc(s){ return String(s == null ? '' : s).replace(/[&<>"']/g, function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); }
function pad(n){ return (n < 10 ? '0' : '') + n; }
function fmtNum(n){ n = String(n || '').replace(/\D/g, ''); return n.replace(/(\d\d)(?=\d)/g, '$1 '); }
function cleanNum(n){ return String(n || '').replace(/\D/g, '').slice(0, DIGITS); }
/* saisie : on garde les chiffres, on bloque a 10, on groupe par deux */
function typeNum(v){ return fmtNum(cleanNum(v)); }
/* Saisie d'un numero a choisir : le prefixe 06 est fixe et ne s'efface pas,
   les chiffres au-dela de 10 sont refuses, les espaces se posent tout seuls */
function typeNumPrefix(v){
  var d = String(v || '').replace(/\D/g, '');
  /* Le 06 est deja affiche ; celui qui le retape quand meme (« 06 06 69 42… ») voit le doublon
     disparaitre des que son numero deborde, et retombe sur le bon numero */
  if (d.length > DIGITS && d.indexOf('0606') === 0) d = d.slice(2);
  if (d.indexOf('06') === 0) d = d.slice(2);
  else if (d.charAt(0) === '0') d = d.slice(1);
  return fmtNum('06' + d.slice(0, DIGITS - 2));
}
/* Numero tel qu'on l'AFFICHE : masque si le mode streamer est actif.
   La saisie, elle, reste toujours lisible (on garde fmtNum). */
function showNum(n){
  n = cleanNum(n);
  if (!n) return '';
  if (!S.settings.streamer) return fmtNum(n);
  return n.slice(0, 2) + ' •• •• •• ••';
}
function numError(v){
  var n = cleanNum(v);
  if (n.length === 0) return 'Entrez un numéro.';
  if (n.length < DIGITS) { var m = DIGITS - n.length; return 'Il manque ' + m + ' chiffre' + (m > 1 ? 's' : '') + '.'; }
  return null;
}
function nameOf(num){ if (S.names[num]) return S.names[num]; for (var i = 0; i < S.contacts.length; i++) if (S.contacts[i].number === num) return S.contacts[i].name; for (var j = 0; j < S.directory.length; j++) if (S.directory[j].number === num) return S.directory[j].name; return showNum(num); }
function isBlocked(num){ for (var i = 0; i < S.blocked.length; i++) if (S.blocked[i].number === num) return true; return false; }
function isKnown(num){ for (var i = 0; i < S.contacts.length; i++) if (S.contacts[i].number === num) return true; return false; }
function initials(name){ var p = String(name || '?').trim().split(/\s+/).filter(function(w){ return /[0-9A-Za-zÀ-ÿ]/.test(w); }); if (!p.length) return '?'; var s = p[0].charAt(0) + (p.length > 1 ? p[1].charAt(0) : ''); return /^\d/.test(s) ? '#' : s; }
function icon(id){ return ASSETS + 'apps/' + id + '.png'; }
function appById(id){ for (var i = 0; i < S.apps.length; i++) if (S.apps[i].id === id) return S.apps[i]; return null; }
function fmtClock(t){ var d = new Date(t * 1000); return pad(d.getHours()) + ':' + pad(d.getMinutes()); }
function fmtWhen(t){ var d = new Date(t * 1000), n = new Date(); if (d.toDateString() === n.toDateString()) return pad(d.getHours()) + ':' + pad(d.getMinutes()); return pad(d.getDate()) + '/' + pad(d.getMonth() + 1); }
function fmtDur(s){ s = Math.max(0, Math.floor(s)); return pad(Math.floor(s / 60)) + ':' + pad(s % 60); }
function snd(k){ try { gmod.PlaySound(k); } catch(e){} }
function fmtDate(t){ var d = new Date(t * 1000); return d.getDate() + ' ' + FR_MONTHS[d.getMonth()] + ' \u00b7 ' + pad(d.getHours()) + ':' + pad(d.getMinutes()); }
function photoById(id){ for (var i = 0; i < S.photos.length; i++) if (String(S.photos[i].id) === String(id)) return S.photos[i]; return null; }
/* un SMS "[photo:ID]" affiche la photo ; l'URL a jour est demandee au serveur */
function photoToken(t){ var m = /^\[photo:(\d+)\]$/.exec(String(t || '').trim()); return m ? m[1] : null; }
function smsDisplayText(t){ return photoToken(t) ? '\ud83d\udcf7 Photo' : t; }
/* Les demandes d'URL partent groupees (dix au plus) : le serveur n'accepte qu'une
   demande par 0,05 s et jette le reste sans repondre, ce qui laissait des photos
   vides pour toujours dans une conversation qui en contient plusieurs. */
var phQ = [], phQT = null, phForce = false;
function phFlush(){
  phQT = null;
  var batch = phQ.splice(0, 10), force = phForce;
  if (!batch.length) return;
  if (!phQ.length) phForce = false;
  try { gmod.PhotoUrl(batch.join(','), force ? '1' : '0'); } catch(e){}
  for (var i = 0; i < batch.length; i++) phWatch(batch[i]);
  if (phQ.length) phQT = setTimeout(phFlush, 250);
}
/* Sans reponse au bout de 4 s, la demande a ete jetee : on la repose (2 fois au plus) */
function phWatch(id){
  setTimeout(function(){
    if (S.photoUrls[id] !== undefined) return;
    S.photoTries[id] = (S.photoTries[id] || 0) + 1;
    if (S.photoTries[id] > 2) { S.photoUrls[id] = ''; S.photoReq[id] = false; return; }
    S.photoReq[id] = false;
    requestPhoto(id);
  }, 4000);
}
function requestPhoto(id, force){
  if (!force && (S.photoUrls[id] || S.photoReq[id])) return;
  if (force) { if (S.photoRetry[id]) return; S.photoRetry[id] = true; phForce = true; }
  S.photoReq[id] = true;
  if (phQ.indexOf(String(id)) < 0) phQ.push(String(id));
  if (!phQT) phQT = setTimeout(phFlush, 40);
}
/* Pastille des reactions, accrochee au coin de la bulle (comme iMessage).
   `mine` dit laquelle j'ai posee : elle se teinte alors en bleu. */
function bubbleReacts(id){
  var r = S.reacts[id];
  if (!r) return '';
  var h = '', total = 0;
  for (var k in r) {
    if (k === 'mine' || !r[k]) continue;
    h += '<i>' + k + '</i>';
    total += r[k];
  }
  if (!h) return '';
  return '<div class="reacts' + (r.mine ? ' mine' : '') + '">' + h + (total > 1 ? '<b>' + total + '</b>' : '') + '</div>';
}
function bubbleContent(t){ var id = photoToken(t); if (!id) return esc(t); requestPhoto(id); var u = S.photoUrls[id]; if (u === '') return '<i>Photo indisponible</i>'; if (!u) return '<img class="pimg" data-photo="' + esc(id) + '" alt="Photo">'; return '<img class="pimg"' + imgAttrs(id, u, S.photoRemote[id]) + ' alt="Photo">'; }
/* une image de photo : source locale si le client l'a en cache, repli sur le lien Discord */
window.SPimgErr = function(img){
  var r = img.getAttribute('data-remote');
  if (r && r !== img.getAttribute('src')) { img.removeAttribute('data-remote'); img.src = r; return; }
  /* plus de repli : le lien Discord est mort, on en redemande un frais (une fois) */
  var id = img.getAttribute('data-photo');
  if (id && !/^av/.test(id)) { img.removeAttribute('src'); requestPhoto(id, true); }
  else if (img.hasAttribute('data-ini')) SPavErr(img);
};
/* photo de profil illisible : les initiales, plutot que l'icone d'image cassee */
window.SPavErr = function(img){ var p = img.parentNode; if (p) p.textContent = img.getAttribute('data-ini') || ''; };
function imgAttrs(id, url, remote){ return ' data-photo="' + esc(id) + '"' + (remote && remote !== url ? ' data-remote="' + esc(remote) + '"' : '') + ' src="' + esc(url) + '" onerror="SPimgErr(this)"'; }
/* pastille d'un contact : sa photo si on l'a recue par AirDrop, sinon ses initiales */
function avatarOf(number){ return S.avatars[number] || null; }
function avatarHTML(name, entry, key, cls){
  cls = cls || '';
  if (entry && entry.url) return '<div class="av ' + cls + '"><img' + imgAttrs(key, entry.url, entry.remote) + ' data-ini="' + esc(initials(name)) + '" alt=""></div>';
  return '<div class="av ' + cls + '">' + esc(initials(name)) + '</div>';
}
function rememberPhoto(p){ if (!p) return; S.photoUrls[p.id] = p.url; if (p.remote) S.photoRemote[p.id] = p.remote; }

/* ============================================================
   Pont Lua -> JS
   ============================================================ */
window.SP = {
  init: function(d){
    setTimeout(storeLoad, 0);
    S.apps = d.apps || []; S.wallpapers = d.wallpapers || []; S.services = d.services || [];
    if (d.settings && !Array.isArray(d.settings)) S.settings = d.settings;
    S.notes = Array.isArray(d.notes) ? d.notes : []; S.carrier = d.carrier || ''; S.version = d.version || '';
    if (d.prRefresh) window.PRINTER_REFRESH = d.prRefresh;
    if (d.me) S.me = d.me;
    S.ready = true;
    applyWall(); renderHome();
  },
  sync: function(d){
    if (d.number) S.me.number = d.number;
    if (d.me) S.me = d.me;
    S.contacts = d.contacts || [];
    S.directory = d.directory || [];
    /* une table Lua vide arrive en [] : on ne garde que les objets */
    var isObj = function(o){ return o && typeof o === 'object' && !Array.isArray(o); };
    if (Array.isArray(d.blocked)) S.blocked = d.blocked;
    if (isObj(d.convs)) {
      S.convs = isObj(d.convs.list) ? d.convs.list : {};
      var nm = isObj(d.convs.names) ? d.convs.names : {}; for (var k in nm) S.names[k] = nm[k];
      if (isObj(d.convs.reacts)) S.reacts = d.convs.reacts;
    }
    else S.convs = {};
    if (d.call) SP.call(d.call);
    render();
  },
  prefs: function(d){
    /* Reglages venus d'un autre appareil (le telephone web) : on les adopte et
       on repeint, sans rien recharger d'autre. */
    if (!d || !d.settings || Array.isArray(d.settings)) return;
    S.settings = d.settings;
    applyWall();
    if (!S.app) renderHome(); else render();
  },
  smsReact: function(d){
    if (!d || !d.msg) return;
    var id = String(d.msg);
    var r = d.reacts || {};
    var vide = true;
    for (var k in r) { if (k !== 'mine' && r[k]) { vide = false; break; } }
    if (vide) delete S.reacts[id]; else S.reacts[id] = r;

    /* on ne repeint que la bulle concernee */
    var bub = document.querySelector('.bub[data-m="' + id + '"]');
    if (!bub) return;
    var old = bub.querySelector('.reacts');
    if (old) old.parentNode.removeChild(old);
    var html = bubbleReacts(id);
    if (html) bub.insertAdjacentHTML('beforeend', html);
  },
  contacts: function(d){
    S.contacts = Array.isArray(d.contacts) ? d.contacts : [];
    for (var i = 0; i < S.contacts.length; i++) if (S.contacts[i].url) S.avatars[S.contacts[i].number] = S.contacts[i];
    if (d.error) { SPalertError(d.error); return; }  /* la fenetre d'ajout reste ouverte */
    if (S.alertOpts && S.alertOpts.closeOnContacts) closeAlert();
    render();
  },
  card: function(d){
    if (d.card) S.card = d.card;
    /* photos de carte des contacts et des joueurs presents : les pastilles ne restent pas grises */
    if (d.avatars && typeof d.avatars === 'object' && !Array.isArray(d.avatars)) { for (var k in d.avatars) S.avatars[k] = d.avatars[k]; }
    render();
  },
  blocked: function(d){ S.blocked = Array.isArray(d.list) ? d.list : []; render(); },
  printers: function(d){
    S.pr.list = Array.isArray(d.list) ? d.list : [];
    S.pr.total = d.totalStr || '';
    S.pr.loaded = true;
    /* prPatch() remplace juste les chiffres : pas de fondu, pas de retour en
       haut de page. Il rend false quand la structure change (premiere arrivee,
       liste devenue vide), et la on redessine pour de bon. */
    if (S.app === 'printers' && !prPatch()) render();
  },
  security: function(d){
    S.sc.list = Array.isArray(d.list) ? d.list : [];
    S.sc.log = Array.isArray(d.log) ? d.log : [];
    S.sc.alarm = d.alarm || 0;
    S.sc.loaded = true;
    if (S.app === 'security' && !scPatch()) render();
  },
  apps: function(d){
    S.apps = Array.isArray(d.apps) ? d.apps : S.apps;
    /* l'app ouverte vient peut-etre de disparaitre avec le changement de metier */
    if (S.app && !appById(S.app)) { goHome(); return; }
    if (!S.locked && !S.app) renderHome();
  },
  marley: function(d){
    var before = S.mk.data && S.mk.data.dog;
    var had = !!before;
    var gain = (before && d.dog) ? {
      love: Math.round(d.dog.love) - Math.round(before.love),
      food: Math.round(d.dog.food) - Math.round(before.food),
      happy: Math.round(d.dog.happy) - Math.round(before.happy)
    } : null;
    S.mk.data = d;
    S.mk.loaded = true;
    if (d.died) alertBox(d.died + ' nous a quittés', 'Il n\'a pas tenu. Vous pouvez adopter un nouveau chiot.', {cancel:false});
    if (S.app !== 'marley') return;
    /* meme chien, ecran deja construit : retouche silencieuse */
    if (d.dog && had && $('mkroom') && $('mkbar')) {
      mkPatch();
      if (gain) {
        if (gain.love > 0) mkGain('love', gain.love);
        if (gain.food > 0) mkGain('food', gain.food);
        if (gain.happy > 0) mkGain('happy', gain.happy);
      }
    }
    else { if (d.adopted) S.mk.msg = 'Bienvenue à la maison, ' + d.adopted + ' !'; render(); }
    if (d.error) mkSay(d.error, true);
    else if (d.ok) mkSay(d.ok);
  },
  police: function(d){
    S.pl.data = d;
    S.pl.loaded = true;
    if (S.app === 'police') render();
  },
  policefile: function(d){
    if (d.error) { alertBox('Fiche introuvable', d.error, {cancel:false}); return; }
    S.pl.file = d;
    if (S.app === 'police') render();
  },
  gov: function(d){
    if (d.error) { alertBox('Élection', d.error, {cancel:false}); return; }
    S.gv.data = d;
    S.gv.loaded = true;
    if (S.app === 'gov') render();
  },
  store: function(d){
    if (d.error) { alertBox('Achat impossible', d.error, {cancel:false}); }
    if (d.bought) { alertBox('C\'est fait', d.bought, {cancel:false}); }
    S.st.list = Array.isArray(d.list) ? d.list : S.st.list;
    if (typeof d.coins === 'number') S.st.coins = d.coins;
    S.st.admin = !!d.admin;
    S.st.ready = d.ready !== false;
    if (d.number) { S.st.number = d.number; S.me.number = d.number; }
    S.st.loaded = true;
    applyWall();
    if (S.app === 'store' || S.app === 'settings') render();
  },
  family: function(d){
    S.fa.data = d.none ? null : d;
    S.fa.chat = (d && Array.isArray(d.chat)) ? d.chat : [];
    S.fa.mySteam = (d && d.mySteam) || S.fa.mySteam || null;
    S.fa.loaded = true;
    if (S.app === 'family') render();
  },
  fammsg: function(d){
    S.fa.chat.push(d);
    while (S.fa.chat.length > 60) S.fa.chat.shift();
    /* si le chat est deja a l'ecran on ajoute la bulle sans tout redessiner */
    if (S.app === 'family' && (S.tab.family || 'members') === 'chat') {
      var c = $('famconv');
      if (c) { c.insertAdjacentHTML('beforeend', famBubble(d)); var b = $('abody'); b.scrollTop = b.scrollHeight; return; }
      render();
    } else {
      S.fa.unread++;
    }
  },
  dark: function(d){
    if (d.error) { S.dk.loading = false; alertBox('Darknet', d.error, {cancel:false}); return; }
    if (d.contacted) { alertBox('Message envoyé', 'Votre SMS est parti vers ' + d.contacted + '. La suite se passe dans Messages.', {cancel:false}); return; }
    if (d.handleSet) { S.dk.handle = d.handleSet; S.sub = null; }
    if (d.posted) { S.dk.draft = {title:'', text:'', price:'', cat:S.dk.draft.cat}; S.dk.pickPhoto = 0; S.sub = null; }
    if (d.deleted) S.sub = null;
    S.dk.list = Array.isArray(d.list) ? d.list : S.dk.list;
    if (typeof d.handle === 'string') S.dk.handle = d.handle;
    S.dk.staff = !!d.staff;
    S.dk.loaded = true; S.dk.loading = false;
    if (S.app === 'darknet') render();
  },
  ads: function(d){
    if (d.error) { S.ad.loading = false; alertBox('Annonce refusée', d.error, {cancel:false}); return; }
    if (d.posted) {
      S.ad.draft = {title:'', text:'', price:'', cat:S.ad.draft.cat};
      S.ad.pickPhoto = 0; S.sub = null; adLoad();
      return;
    }
    if (d.deleted) { S.sub = null; adLoad(); return; }
    S.ad.list = Array.isArray(d.list) ? d.list : [];
    S.ad.staff = !!d.staff;
    S.ad.loaded = true; S.ad.loading = false;
    if (S.app === 'ads') render();
  },
  wanted: function(d){
    S.wt.list = Array.isArray(d.list) ? d.list : [];
    S.wt.loaded = true; S.wt.loading = false; S.wt.at = Date.now();
    if (S.app === 'services' && (S.tab.services || 'call') === 'wanted') render();
  },
  snap: function(d){
    if (d.kind === 'profile') S.sn.cert = !!d.cert;
    var N = S.sn;
    if (d.kind === 'profile') {
      N.me = d.user || null; N.mySteam = d.steam || N.mySteam;
      if (S.sub && S.sub.name === 'snedit') S.sub = null;
      if (S.app === 'snap') render();
      return;
    }
    if (d.kind === 'profile_error') { profileError('snap', d.error); return; }
    if (d.kind === 'friend_error') { if ($('alert').classList.contains('show')) SPalertError(d.error); else alertBox('Snap', d.error, {cancel:false}); return; }
    if (d.kind === 'restored') { island({app:'snap', title:'Snap', text:'Flammes rallumées : ' + d.streak + ' 🔥'}, 3000); return; }
    if (d.kind === 'list') {
      N.friends = Array.isArray(d.friends) ? d.friends : [];
      N.requests = Array.isArray(d.requests) ? d.requests : [];
      N.loaded = true; N.listAt = Date.now();
      var tot = N.requests.length;
      for (var i = 0; i < N.friends.length; i++) tot += N.friends[i].unread || 0;
      S.badges.snap = tot;
      if (!S.app) renderHome();
      if (S.app === 'snap') render();
      return;
    }
    if (d.kind === 'chat') { N.chat = {target:d.target, list:Array.isArray(d.list) ? d.list : []}; dropNotifs(function(n){ return n.app === 'snap' && n.target && n.target.sub && n.target.sub.param === d.target; }); if (S.app === 'snap') render(); return; }
    if (d.kind === 'captured') { N.capturing = false; N.ready = true; S.sub = {name:'snsend'}; render(); return; }
    if (d.kind === 'capture_error') { N.capturing = false; alertBox('Snap', d.error || 'Envoi impossible.', {cancel:false}); return; }
    if (d.kind === 'sent') { N.ready = false; N.pick = {}; S.sub = null; render(); island({app:'snap', title:'Snap', text:'Envoyé à ' + d.n + ' ami' + (d.n > 1 ? 's' : '')}, 2500); return; }
    if (d.kind === 'open') { snShow(d.id, d.url); return; }
  },
  snapCapturing: function(){ S.sn.capturing = true; if (S.app === 'snap') render(); },
  x: function(d){
    if (d.kind === 'profile') S.x.cert = !!d.cert;
    var X = S.x;
    if (d.kind === 'profile') {
      X.me = d.user || null; X.mySteam = d.steam || X.mySteam; X.staff = !!d.staff;
      X.loading = false;
      if (S.sub && S.sub.name === 'xedit') S.sub = null;
      if (S.app === 'x') render();
      return;
    }
    if (d.kind === 'modinfo') {
      var when = new Date(d.time * 1000);
      /* chaque ligne se copie d'un clic : pratique pour un ban ou un rapport */
      var line = function(label, value, copy){
        return '<div class="modline"' + (copy ? ' data-act="copy" data-v="' + esc(copy) + '"' : '') + '>'
          + '<span>' + esc(label) + '</span><b>' + esc(value) + '</b>'
          + (copy ? SVG.copy : '') + '</div>';
      };
      alertBox('Auteur de la publication', 'Appuyez sur une ligne pour la copier.', {cancel:false, ok:'Fermer', preview:
        '<div class="modinfo">'
        + line('Joueur', d.nick, d.nick)
        + line('Compte X', '@' + d.handle + ' · ' + d.name, '@' + d.handle)
        + line('SteamID', d.steam, d.steam)
        + line('Métier', d.job)
        + line('Publié', when.getDate() + '/' + (when.getMonth() + 1) + ' à ' + pad(when.getHours()) + ':' + pad(when.getMinutes()))
        + '</div>'});
      return;
    }
    if (d.kind === 'badge') { S.badges.x = d.n || 0; if (!S.app) renderHome(); else if (S.app === 'x') render(); return; }
    if (d.kind === 'profile_error') { profileError('x', d.error); return; }
    if (d.kind === 'feed') {
      X.loading = false;
      X.list = Array.isArray(d.list) ? d.list : [];
      if (d.query !== undefined) X.query = d.query;
      if (d.target) X.target = d.target;
      if (S.app === 'x') render();
      return;
    }
    if (d.kind === 'trends') { X.loading = false; X.trends = Array.isArray(d.list) ? d.list : []; if (S.app === 'x') render(); return; }
    if (d.kind === 'notifs') { X.loading = false; X.notifs = Array.isArray(d.list) ? d.list : []; S.badges.x = 0; dropNotifs(function(n){ return n.app === 'x'; }); if (S.app === 'x') render(); return; }
    if (d.kind === 'thread') { X.loading = false; X.thread = {post:d.post, list:Array.isArray(d.list) ? d.list : []}; if (S.app === 'x') render(); return; }
    if (d.kind === 'image') {
      var imgs = document.querySelectorAll('img[data-xpost="' + d.id + '"]');
      for (var i = 0; i < imgs.length; i++) imgs[i].src = d.url;
      return;
    }
    if (d.kind === 'posted') { X.draft = null; X.pickPhoto = 0; closeAlert(); if (d.reply_to > 0 && X.thread) xLoad('thread', X.thread.post.id); else { S.sub = null; xLoad(X.view); } return; }
    if (d.kind === 'toggled') {
      for (var j = 0; j < X.list.length; j++) if (X.list[j].id === d.id) xApplyToggle(X.list[j], d);
      if (X.thread) { if (X.thread.post.id === d.id) xApplyToggle(X.thread.post, d); for (var k = 0; k < X.thread.list.length; k++) if (X.thread.list[k].id === d.id) xApplyToggle(X.thread.list[k], d); }
      if (S.app === 'x') render();
      return;
    }
    if (d.kind === 'followed') { X.followed = d.on; if (S.app === 'x') render(); return; }
    if (d.kind === 'deleted') { xLoad(X.view); return; }
  },
  nearby: function(d){ S.nearby = Array.isArray(d.list) ? d.list : []; if (S.ccOpen) renderCC(); },
  airdrop: function(d){
    if (d.state === 'incoming') { S.airdrop = d; askAirdrop(d); return; }
    if (d.state === 'sent') { island({app:'settings', title:'AirDrop', text:'Envoyé à ' + (d.to || '')}, 2500); return; }
    if (d.state === 'accepted') { island({app:'settings', title:'AirDrop', text:(d.by || '') + ' a accepté'}, 3000); return; }
    if (d.state === 'declined') { island({app:'settings', title:'AirDrop', text:(d.by || '') + ' a refusé'}, 3000); return; }
    if (d.state === 'failed') { alertBox('AirDrop', d.error || 'Envoi impossible.', {cancel:false}); }
  },
  sms: function(d){
    var m = d.msg; if (!m) return;
    var other = d.other || (m.from === S.me.number ? m.to : m.from);
    if (d.name) S.names[other] = d.name;
    if (!S.convs[other]) S.convs[other] = [];
    S.convs[other].push(m);
    if (S.convs[other].length > 80) S.convs[other].shift();
    var mine = (m.from === S.me.number);
    var viewing = (S.app === 'sms' && S.sub && S.sub.name === 'conv' && S.sub.param === other);
    if (!mine && !viewing) {
      S.unread[other] = (S.unread[other] || 0) + 1;
      pushNotif('sms', nameOf(other), smsDisplayText(m.text), {app:'sms', sub:{name:'conv', param:other}});
    }
    render();
  },
  call: function(d){
    var prev = S.call;
    if (d.state === 'ended') {
      if (prev) {
        var type = 'out';
        if (prev.state === 'incoming') type = (d.reason === 'declined') ? 'in' : 'missed';
        else if (prev.state === 'active' && prev.dir === 'in') type = 'in';
        S.recents.unshift({number:prev.number, name:prev.name, type:type, time:Date.now() / 1000});
        if (S.recents.length > 30) S.recents.pop();
        if (type === 'missed') pushNotif('phone', 'Appel manqué', prev.name || fmtNum(prev.number), {app:'phone'});
      }
      var reasons = {hangup:'Appel terminé', declined:'Appel refusé', noanswer:'Pas de réponse', busy:'Occupé', unreachable:'Injoignable · pas en jeu', disconnected:'Injoignable · a quitté la partie', dead:'Appel terminé'};
      showCall({state:'ended', number:d.number || (prev && prev.number), name:d.name || (prev && prev.name), text:reasons[d.reason] || 'Appel terminé', duration:d.duration});
      S.call = null;
      setTimeout(function(){ if (!S.call) { $('callov').classList.remove('show'); island(null); } }, 1800);
      render();
      return;
    }
    d.dir = (d.state === 'incoming') ? 'in' : ((prev && prev.dir) || 'out');
    S.call = d;
    if (d.state === 'active') S.callSince = Date.now() / 1000 - (d.duration || 0);
    showCall(d);
  },
  photo: function(d){
    S.uploading = false;
    if (!d.photo) { render(); return; }
    S.photos.unshift(d.photo); rememberPhoto(d.photo);
    island({app:'photos', title:'Photo enregistr\u00e9e', text:'Ajout\u00e9e \u00e0 vos photos'}, 2500);
    render();
  },
  uploading: function(d){ S.uploading = !!d.on; if (S.app === 'photos') render(); },
  openApp: function(d){ if (S.locked) unlock(); openApp(d.app, d.sub); },
  photos: function(d){
    S.photos = Array.isArray(d.list) ? d.list : []; S.photosLoaded = true; S.photosLoading = false;
    for (var i = 0; i < S.photos.length; i++) rememberPhoto(S.photos[i]);
    if (S.app === 'sms' && S.smsPick) render();
    /* la pellicule sert aussi aux photos de profil et aux publications :
       on redessine quel que soit l'ecran ouvert */
    render();
  },
  photoDeleted: function(d){
    S.photos = S.photos.filter(function(p){ return String(p.id) !== String(d.id); });
    if (S.sub && S.sub.name === 'view' && String(S.sub.param) === String(d.id)) S.sub = null;
    if (S.app === 'photos') render();
  },
  photoUrl: function(d){
    S.photoUrls[d.id] = d.url || ''; S.photoReq[d.id] = false;
    if (d.url) S.photoRetry[d.id] = false;
    if (d.remote) S.photoRemote[d.id] = d.remote;
    for (var i = 0; i < S.photos.length; i++) if (String(S.photos[i].id) === String(d.id)) { S.photos[i].url = d.url; S.photos[i].remote = d.remote; }
    var imgs = document.querySelectorAll('img[data-photo="' + d.id + '"]');
    for (var j = 0; j < imgs.length; j++) {
      if (!d.url) { imgs[j].outerHTML = '<i>Photo indisponible</i>'; continue; }
      if (d.remote && d.remote !== d.url) imgs[j].setAttribute('data-remote', d.remote);
      imgs[j].src = d.url;
    }
  },
  notify: function(d){ var x = d.extra || {}; pushNotif(d.app || 'settings', d.title || '', d.text || '', x.app ? {app:x.app, sub:x.sub || null, view:x.view || null} : null); },
  /* on ouvre sur l'ecran verrouille : les notifications sont visibles, un tap deverrouille */
  open: function(){ S.open = true; tick(); },
  /* SUNSET PERF 24/09/2026 : telephone range (panneau cache) : animations CSS en pause et horloge figee, reprise a la sortie */
  sleep: function(){ S.sleeping = true; document.body.classList.add('spsleep'); },
  wake: function(){ S.sleeping = false; document.body.classList.remove('spsleep'); tick(); },
  close: function(){ S.open = false; prWatch(false); scWatch(false); govWatch(false); polWatch(false); mkWatch(false); gmStop(); closeAlert(); closeCC(); lock(false); }
};

/* ============================================================
   Horloge (la batterie reste a 100 %, elle ne se vide plus)
   ============================================================ */
function tick(){
  /* SUNSET PERF 24/09/2026 : rien a redessiner tant que le telephone est range (sauf appel en cours : l'ilot reste a jour) */
  if (S.sleeping && !(S.call && S.call.state)) return;
  var d = new Date();
  var t = pad(d.getHours()) + ':' + pad(d.getMinutes());
  $('stTime').textContent = t; $('lkTime').textContent = t;
  var ds = FR_DAYS[d.getDay()] + ' ' + d.getDate() + ' ' + FR_MONTHS[d.getMonth()];
  $('lkDate').textContent = ds.charAt(0).toUpperCase() + ds.slice(1);
  var air = !!S.settings.airplane;
  var sig = $('stSig'), net = $('stNet');
  if (sig) sig.style.display = air ? 'none' : 'flex';
  if (net) net.innerHTML = air ? '<svg style="width:.95rem;height:.95rem;fill:#fff" viewBox="0 0 576 512"><path d="M482.3 192c34.2 0 93.7 29 93.7 64 0 36-59.5 64-93.7 64h-116.6L265.2 495.9c-5.7 10-16.3 16.1-27.8 16.1h-56.2c-10.6 0-18.3-10.2-15.4-20.4l49-171.6H112l-43.2 57.6c-3 4-7.8 6.4-12.8 6.4H16.2C7.4 384 .7 376.1 2.1 367.4L16 288 2.1 208.6C.7 199.9 7.4 192 16.2 192h39.8c5 0 9.8 2.4 12.8 6.4L112 256h102.9l-49-171.6C163 74.2 170.7 64 181.3 64h56.2c11.5 0 22.1 6.2 27.8 16.1L365.7 192h116.6z"/></svg>' : '5G';
  if (S.call && S.call.state === 'active') {
    var el = document.getElementById('cvSt'); if (el) el.textContent = fmtDur(Date.now() / 1000 - S.callSince);
    var it = document.getElementById('islTxt'); if (it && it.getAttribute('data-call')) it.innerHTML = '<b>Appel</b>' + fmtDur(Date.now() / 1000 - S.callSince);
  }
  /* tant qu'un appel est en cours, on repousse la fermeture de l'ilot */
  if (S.call && S.call.state) { clearTimeout(S.islandT); S.islandT = setTimeout(function(){ $('island').classList.remove('big'); }, 4000); }
}
setInterval(tick, 1000);

/* ============================================================
   Fond d'ecran, verrouillage, accueil
   ============================================================ */
/* Fonds livres avec l'addon + ceux achetes dans la boutique */
function storeWalls(){
  var o = [];
  for (var i = 0; i < S.st.list.length; i++) {
    var it = S.st.list[i];
    if (it.type === 'wall' && it.owned) o.push({id:'s' + it.id, name:it.name, file:it.file});
  }
  return o;
}
function allWalls(){ return S.wallpapers.concat(storeWalls()); }
/* un fond peut etre un fichier du pack ou un lien web */
function wallSrc(f){ return /^https?:/i.test(String(f || '')) ? f : (ASSETS + 'wallpapers/' + f); }
function wallFile(id){ var w = allWalls(); for (var i = 0; i < w.length; i++) if (w[i].id === id) return w[i].file; return w.length ? w[0].file : ''; }
function wallName(id){ var w = allWalls(); for (var i = 0; i < w.length; i++) if (w[i].id === id) return w[i].name; return w.length ? w[0].name : ''; }

/* Tous les fonds, ceux du pack et ceux du Store, en grille : on voit tout, on touche pour choisir */
function wallsView(){
  var walls = allWalls(), bought = {};
  var sw = storeWalls(); for (var k = 0; k < sw.length; k++) bought[sw[k].id] = true;
  var h = '<div class="walls">';
  for (var i = 0; i < walls.length; i++) {
    var w = walls[i], on = w.id === S.settings.wallpaper;
    h += '<div class="wall' + (on ? ' on' : '') + '" data-act="wall" data-id="' + esc(w.id) + '" style="background-image:url(' + esc(wallSrc(w.file)) + ')">'
      + (bought[w.id] ? '<div class="tag">Store</div>' : '')
      + '<div class="ck"><svg viewBox="0 0 512 512"><path d="M470 105c9 9 9 24 0 34L191 418c-9 9-24 9-34 0L42 303c-9-9-9-24 0-34s24-9 34 0l98 98L436 105c9-9 24-9 34 0z"/></svg></div>'
      + '<span>' + esc(w.name) + '</span></div>';
  }
  h += '</div><div class="note" style="margin:.2rem .2rem 0">D\'autres fonds sont en vente dans le Store, en Suncoins.</div>';
  return h;
}
function applyWall(){ var f = wallFile(S.settings.wallpaper); $('wall').style.backgroundImage = f ? 'url(' + wallSrc(f) + ')' : 'none'; document.body.classList.toggle('hblur', S.settings.blur !== false); }
function lock(byUser){ lastBodyKey = null; S.userLocked = !!byUser; S.locked = true; S.cardEdit = false; $('banner').classList.remove('show'); island(null); closeCC(); S.app = null; S.sub = null; document.body.classList.add('locked'); document.body.classList.remove('inapp'); $('lock').classList.remove('hide'); $('home').classList.remove('show'); $('app').classList.remove('show'); renderLock(); }
function unlock(){ if (!S.locked) return; S.locked = false; S.userLocked = false; snd('unlock'); document.body.classList.remove('locked'); $('lock').classList.add('hide'); goHome(); }
function goHome(){ closeReacts(); lastBodyKey = null; S.st.refetched = false; prWatch(false); scWatch(false); govWatch(false); polWatch(false); mkWatch(false); gmStop(); S.app = null; S.sub = null; S.pendingPhoto = null; S.smsPick = null; wallPreviewClose(); document.body.classList.remove('inapp'); $('app').classList.remove('show'); $('home').classList.add('show'); renderHome(); }
function renderLock(){
  var h = '';
  for (var i = 0; i < S.notifs.length && i < 5; i++) {
    var n = S.notifs[i];
    h += '<div class="notif" data-act="notif" data-i="' + i + '"><img src="' + icon(n.app) + '" onerror="this.style.visibility=\'hidden\'"><div class="t"><b>' + esc(n.title) + '</b><span>' + esc(n.text) + '</span></div><em>' + fmtClock(n.time) + '</em><i class="nx" data-act="notifx" data-i="' + i + '" data-tip="Effacer"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></i></div>';
  }
  $('lkNotifs').innerHTML = h;
}
/* Pastille rouge d'une icone : SMS non lus, notifications X pas vues, snaps et messages non ouverts */
function badgeCount(id){
  if (id === 'sms') { var u = 0; for (var k in S.unread) u += S.unread[k]; return u; }
  if (id === 'x') return S.badges.x || 0;
  if (id === 'snap') return S.badges.snap || 0;
  return 0;
}
function appTile(a){
  var n = badgeCount(a.id);
  /* la pastille vit a cote de l'icone, pas dedans : l'icone rogne ce qui depasse de ses coins arrondis */
  var badge = n > 0 ? '<div class="badge">' + (n > 99 ? '99+' : n) + '</div>' : '';
  return '<div class="app" data-act="app" data-id="' + esc(a.id) + '"><div class="icw"><div class="ic" data-l="' + esc(a.name.charAt(0)) + '"><img src="' + ASSETS + 'apps/' + esc(a.icon) + '" onerror="this.parentNode.classList.add(\'fb\');this.parentNode.removeChild(this)"></div>' + badge + '</div><span>' + esc(a.name) + '</span></div>';
}
function renderHome(){
  var g = '', d = [];
  for (var i = 0; i < S.apps.length; i++) { var a = S.apps[i]; if (a.hidden) continue; if (a.dock) d[a.dock - 1] = a; else g += appTile(a); }
  $('grid').innerHTML = g;
  var dh = ''; for (var j = 0; j < d.length; j++) if (d[j]) dh += appTile(d[j]);
  $('dock').innerHTML = dh;
  renderLock();
}

/* ============================================================
   Notifications, banniere, Dynamic Island, pop-up
   ============================================================ */
/* Ce qui merite de rester sur l'ecran verrouille : un appel, un message, un snap,
   une publication, un service. Le reste (confirmations) ne fait que passer. */
var KEEP = {phone:true, sms:true, snap:true, x:true, services:true, contacts:true};
var BANNER_MS = 6000; /* une banniere se lit : six secondes */
function showBanner(app, title, text, notifIndex){
  var b = $('banner');
  b.innerHTML = '<div class="notif"><img src="' + icon(app) + '" onerror="this.style.visibility=\'hidden\'"><div class="t"><b>' + esc(title) + '</b><span>' + esc(text) + '</span></div><em>maintenant</em></div>';
  if (notifIndex === null || notifIndex === undefined) b.removeAttribute('data-i'); else b.setAttribute('data-i', String(notifIndex));
  b.classList.add('show');
  clearTimeout(S.bannerT); S.bannerT = setTimeout(function(){ b.classList.remove('show'); }, BANNER_MS);
}
function pushNotif(app, title, text, target){
  if (!KEEP[app]) {
    /* pas de trace sur l'ecran verrouille, mais une vraie banniere, lisible */
    if (!S.locked) showBanner(app, title, text, null); else island({app:app, title:title, text:text}, 5000);
    return;
  }
  S.notifs.unshift({app:app, title:title, text:text, time:Date.now() / 1000, target:target});
  if (S.notifs.length > 8) S.notifs.pop();
  renderLock();
  if (!S.locked) showBanner(app, title, text, 0);
  else island({app:app, title:title, text:text}, 5000);
}
/* L'ilot revient TOUJOURS a sa taille de repos : chaque affichage porte sa duree.
   Pendant un appel, tick() le reconduit chaque seconde. */
function island(data, ms){
  var el = $('island'), ico = $('islIco'), txt = $('islTxt');
  clearTimeout(S.islandT);
  if (!data || (!data.title && !data.text)) {
    el.classList.remove('big'); txt.removeAttribute('data-call');
    setTimeout(function(){ if (!el.classList.contains('big')) { txt.innerHTML = ''; ico.removeAttribute('src'); } }, 400);
    return;
  }
  ico.src = icon(data.app);
  if (data.callState) {
    txt.setAttribute('data-call', '1');
    txt.innerHTML = '<b>' + esc(data.title) + '</b>' + esc(data.text) + (data.callState === 'active' ? '' : '');
  } else { txt.removeAttribute('data-call'); txt.innerHTML = '<b>' + esc(data.title) + '</b>' + esc(data.text); }
  el.classList.add('big');
  S.islandT = setTimeout(function(){
    el.classList.remove('big'); txt.removeAttribute('data-call');
    setTimeout(function(){ if (!el.classList.contains('big')) { txt.innerHTML = ''; ico.removeAttribute('src'); } }, 400);
  }, ms || 3500);
}
/* Les six reactions d'iMessage. Ce sont des caracteres, pas des images : le
   navigateur du jeu les dessine deja ailleurs (les series de Snap et de Marley). */
var REACTIONS = ['\u2764', '\uD83D\uDC4D', '\uD83D\uDC4E', '\uD83D\uDE02', '\u203C', '\u2753'];
var reactFor = null;

function openReacts(el){
  var id = el.getAttribute('data-m');
  if (!id) return;
  if (reactFor === id) { closeReacts(); return; }   /* re-toucher la bulle referme */
  reactFor = id;

  var bar = $('reactbar');
  if (!bar) {
    bar = document.createElement('div');
    bar.id = 'reactbar';
    $('screen').appendChild(bar);
  }
  var mine = (S.reacts[id] || {}).mine;
  var h = '';
  for (var i = 0; i < REACTIONS.length; i++) {
    h += '<i class="' + (mine === REACTIONS[i] ? 'on' : '') + '" data-act="react" data-m="' + id + '" data-k="' + REACTIONS[i] + '">' + REACTIONS[i] + '</i>';
  }
  bar.innerHTML = h;
  bar.classList.add('show');

  /* Au-dessus de la bulle, et jamais en dehors de l'ecran */
  var b = el.getBoundingClientRect(), s = $('screen').getBoundingClientRect();
  var w = bar.offsetWidth || 200;
  var left = Math.min(Math.max(b.left - s.left, 8), s.width - w - 8);
  var top = b.top - s.top - bar.offsetHeight - 6;
  if (top < 4) top = b.bottom - s.top + 6;   /* pas de place au-dessus : en dessous */
  bar.style.left = left + 'px';
  bar.style.top = top + 'px';
}

function closeReacts(){
  if (!reactFor) return;
  reactFor = null;
  var bar = $('reactbar');
  if (bar) bar.classList.remove('show');
}

/* Un clic ailleurs referme la barre : on ne doit pas avoir a retoucher la bulle.
   En phase de capture, donc avant que l'action du clic ne soit jouee — la bulle
   et la barre elle-meme sont laissees tranquilles, elles se gerent toutes seules. */
document.addEventListener('click', function(e){
  if (!reactFor) return;
  var el = e.target;
  while (el && el !== document.body) {
    var act = el.getAttribute && el.getAttribute('data-act');
    if (act === 'react' || act === 'msgtap') return;
    el = el.parentNode;
  }
  closeReacts();
}, true);

/* Faire defiler la conversation emporterait la barre loin de sa bulle */
document.addEventListener('scroll', function(){ closeReacts(); }, true);

function openNotif(i){
  $('banner').classList.remove('show');
  var n = S.notifs[i]; if (!n) return;
  S.notifs.splice(i, 1);
  if (S.locked) unlock();
  if (n.target && n.target.app) openApp(n.target.app, n.target.sub, n.target.view);
  else renderLock();
}
/* Retire de l'ecran verrouille les notifs devenues sans objet (conversation lue...) */
function dropNotifs(fn){
  var keep = [];
  for (var i = 0; i < S.notifs.length; i++) if (!fn(S.notifs[i])) keep.push(S.notifs[i]);
  if (keep.length !== S.notifs.length) { S.notifs = keep; renderLock(); }
}
/* opts : input (placeholder), value, max, phone (saisie d'un numero),
   validate(v) -> message d'erreur ou null, preview (HTML), ok, cancel, danger, cb */
function alertBox(title, text, opts){
  opts = opts || {};
  var a = $('alert');
  a.innerHTML = '<div class="box"><div class="m"><h3>' + esc(title) + '</h3>'
    + (text ? '<p>' + esc(text) + '</p>' : '')
    + (opts.preview || '')
    + (opts.input ? '<input id="alIn" placeholder="' + esc(opts.input) + '" maxlength="' + (opts.max || 40) + '" value="' + esc(opts.value || '') + '"><div class="alerr" id="alErr"></div>' : '')
    + '</div><div class="bb">'
    + (opts.cancel !== false ? '<button data-act="' + (opts.altAct || 'alcancel') + '"' + (opts.altData || '') + '>' + esc(opts.cancelLabel || 'Annuler') + '</button>' : '')
    + '<button data-act="alok" class="' + (opts.danger ? 'red' : '') + '">' + esc(opts.ok || 'OK') + '</button></div></div>';
  S.alertCb = opts.cb || null;
  S.alertOpts = opts;
  a.classList.add('show');

  var i = $('alIn');
  if (i) {
    setTimeout(function(){ i.focus(); }, 50);
    i.oninput = function(){
      if (opts.phone) { var p = typeNum(i.value); if (p !== i.value) i.value = p; }
      showAlertError(null);
    };
  }
}
function showAlertError(msg){
  var e = $('alErr'), i = $('alIn');
  if (e) e.textContent = msg || '';
  if (i) { if (msg) i.classList.add('bad'); else i.classList.remove('bad'); }
}
/* affiche une erreur renvoyee par le serveur dans la fenetre ouverte */
window.SPalertError = function(msg){ if ($('alert').classList.contains('show')) showAlertError(msg); };
function profileError(app, msg){
  msg = msg || 'Impossible.';
  if ($('alert').classList.contains('show')) { showAlertError(msg); return; }
  var e = $(app === 'x' ? 'xerr' : 'snerr');
  if (e) { e.textContent = msg; return; }
  alertBox(app === 'x' ? 'X' : 'Snap', msg, {cancel:false});
}
function closeAlert(){ $('alert').classList.remove('show'); $('alert').innerHTML = ''; S.alertCb = null; S.alertOpts = null; }

/* ============================================================
   Centre de controle (poignee en haut a droite)
   ============================================================ */
function openCC(){ if (S.locked) return; S.ccOpen = true; S.ccView = null; $('cc').classList.add('show'); renderCC(); try { gmod.AirdropNear(); } catch(e){} }
function closeCC(){ S.ccOpen = false; S.ccView = null; $('cc').classList.remove('show'); }

function ccTile(act, on, svg, title, sub, wide, data){
  return '<div class="cctile ' + (on ? 'on' : '') + (wide ? ' wide' : '') + '" data-act="' + act + '"' + (data || '') + '>'
    + '<div class="ci">' + svg + '</div><div><b>' + esc(title) + '</b>' + (sub ? '<span>' + esc(sub) + '</span>' : '') + '</div></div>';
}

function renderCC(){
  var h = '<h4>Centre de contrôle</h4><div class="cctiles">';
  h += ccTile('cctoggle', S.settings.silent, SVG.bellOff, 'Silencieux', S.settings.silent ? 'Activé' : 'Désactivé', false, ' data-k="silent"');
  h += ccTile('cctoggle', S.settings.sounds !== false, SVG.speaker, 'Sons', S.settings.sounds !== false ? 'Activés' : 'Coupés', false, ' data-k="sounds"');
  h += ccTile('ccapp', false, SVG.camera, 'Caméra', 'Prendre une photo', false, ' data-id="camera"');
  h += ccTile('cclock', false, SVG.lock, 'Verrouiller', "L'écran", false, '');
  h += ccTile('ccairdrop', S.ccView === 'airdrop', SVG.airdrop, 'AirDrop', S.nearby.length + ' personne' + (S.nearby.length > 1 ? 's' : '') + ' à proximité', true, '');
  h += '</div>';

  if (S.ccView === 'airdrop') {
    h += '<div class="ccdrop">';
    if (!S.nearby.length) {
      h += '<div class="ccnone">Personne à proximité.<br>La personne doit avoir son téléphone en main.</div>';
    } else {
      for (var i = 0; i < S.nearby.length; i++) {
        var n = S.nearby[i];
        h += '<div class="ccrow" data-act="ccpick" data-sid="' + esc(n.steamid) + '" data-name="' + esc(n.name) + '">'
          + '<div class="av">' + esc(initials(n.name)) + '</div>'
          + '<div class="t"><b>' + esc(n.name) + '</b><span>' + esc(n.job || '') + ' · ' + n.dist + ' m</span></div>'
          + '<svg class="chev" viewBox="0 0 24 24" fill="none" stroke="var(--grey2)" stroke-width="2.4"><path d="M9 5l7 7-7 7"/></svg></div>';
      }
    }
    h += '</div>';
  }
  $('ccBody').innerHTML = h;
}

/* choisir quoi envoyer a la personne selectionnee */
function airdropTo(sid, name){
  var h = '<div class="prev">' + SVG.user + '<div><b>' + esc(name) + '</b><span>À proximité</span></div></div>';
  alertBox('Envoyer à ' + name, 'Que voulez-vous partager ?', {
    preview: h, ok: 'Ma carte',
    cancelLabel: 'Une photo', altAct: 'airdropphoto', altData: ' data-sid="' + esc(sid) + '"',
    cb: function(){ try { gmod.AirdropSend(sid, 'card', ''); } catch(e){} }
  });
}

/* demande entrante */
function askAirdrop(d){
  var prev;
  if (d.kind === 'card') {
    prev = '<div class="prev">' + (d.payload.url
      ? '<img' + imgAttrs('av' + d.payload.number, d.payload.url, d.payload.remote) + ' alt="">'
      : '<div class="av">' + esc(initials(d.payload.name)) + '</div>')
      + '<div><b>' + esc(d.payload.name) + '</b><span>' + esc(showNum(d.payload.number)) + '</span></div></div>';
  } else {
    prev = '<div class="prev">' + (d.payload.url ? '<img' + imgAttrs(d.payload.id, d.payload.url, d.payload.remote) + ' alt="">' : '')
      + '<div><b>Photo</b><span>Sera ajoutée à vos photos</span></div></div>';
  }
  alertBox('AirDrop de ' + (d.from || '?'), d.kind === 'card' ? 'Ajouter cette fiche à vos contacts ?' : 'Accepter cette photo ?', {
    preview: prev, ok: 'Accepter',
    cancelLabel: 'Refuser', altAct: 'airdropno', altData: ' data-id="' + esc(d.id) + '"',
    cb: function(){ try { gmod.AirdropAnswer(String(d.id), '1'); } catch(e){} }
  });
}

/* ============================================================
   Appels
   ============================================================ */
var SVG_PHONE = '<svg viewBox="0 0 512 512"><path d="M164.9 24.6c-7.7-18.6-28-28.5-47.4-23.2l-88 24C12.1 30.2 0 46 0 64 0 311.4 200.6 512 448 512c18 0 33.8-12.1 38.6-29.5l24-88c5.3-19.4-4.6-39.7-23.2-47.4l-96-40c-16.3-6.8-35.2-2.1-46.3 11.6L304.7 368C234.3 334.7 177.3 277.7 144 207.3l49.3-40.3c13.7-11.2 18.4-30 11.6-46.3l-40-96z"/></svg>';
var SVG_HANG = '<svg viewBox="0 0 512 512" style="transform:rotate(135deg)"><path d="M164.9 24.6c-7.7-18.6-28-28.5-47.4-23.2l-88 24C12.1 30.2 0 46 0 64 0 311.4 200.6 512 448 512c18 0 33.8-12.1 38.6-29.5l24-88c5.3-19.4-4.6-39.7-23.2-47.4l-96-40c-16.3-6.8-35.2-2.1-46.3 11.6L304.7 368C234.3 334.7 177.3 277.7 144 207.3l49.3-40.3c13.7-11.2 18.4-30 11.6-46.3l-40-96z"/></svg>';
/* Muet / haut-parleur : le serveur coupe le micro vers l'interlocuteur, ou fait
   entendre l'interlocuteur aux joueurs proches. Tout repart a zero a chaque appel. */
S.callOpt = {mute:false, speaker:false};
S.smsDraft = {}; /* [numero] = texte en cours, garde tant qu'il n'est pas envoye */
function callOpt(what, el){
  if (!S.call || S.call.state !== 'active') return;
  S.callOpt[what] = !S.callOpt[what];
  try { gmod.CallOpt(what, S.callOpt[what] ? '1' : '0'); } catch(e){}
  callOptPaint();
}
function callOptPaint(){
  var m = $('cvMute'), s = $('cvSpk');
  if (m) m.classList.toggle('on', !!S.callOpt.mute);
  if (s) s.classList.toggle('on', !!S.callOpt.speaker);
}
function showCall(c){
  var ov = $('callov');
  if (c.state !== 'active') { S.callOpt = {mute:false, speaker:false}; }
  callOptPaint();
  if (c.state !== 'ended') closeCC();
  var name = c.name || fmtNum(c.number);
  $('cvAv').textContent = initials(name);
  $('cvWho').textContent = name;
  var st = {incoming:'Appel entrant…', outgoing:'Appel en cours…', active:'00:00', ended:c.text || 'Appel terminé'}[c.state];
  $('cvSt').textContent = st;
  var b = '';
  if (c.state === 'incoming') b = '<div class="cbtn red" data-act="hangup"><i>' + SVG_HANG + '</i>Refuser</div><div class="cbtn green" data-act="answer"><i>' + SVG_PHONE + '</i>Accepter</div>';
  else if (c.state !== 'ended') b = '<div class="cbtn red" data-act="hangup"><i>' + SVG_HANG + '</i>Raccrocher</div>';
  $('cvBtns').innerHTML = b;
  ov.classList.add('show');
  if (S.locked && c.state !== 'ended') unlock();
  if (c.state === 'ended') island(null);
  else island({app:'phone', title:name, text:c.state === 'active' ? '00:00' : (c.state === 'incoming' ? 'Appel entrant' : 'Appel…'), callState:c.state}, 4000);
}

/* ============================================================
   Navigation apps
   ============================================================ */
function openApp(id, sub, view){
  var a = appById(id); if (!a) return;
  closeReacts();
  if (a.kind === 'command') { try { gmod.RunApp(id); } catch(e){} return; }
  /* la camera n'a pas d'ecran : le telephone s'efface et le viseur prend la main */
  if (a.kind === 'camera') { try { gmod.Camera(); } catch(e){} return; }
  /* Une notification peut viser un ecran precis : un onglet X, une publication, une conversation Snap */
  if (id === 'x' && view) { S.x.view = view; S.x.list = []; xLoad(view); }
  else if (id === 'x' && !S.x.list.length && !S.x.loading) xLoad(S.x.view || 'home');
  if (id === 'x' && sub && sub.name === 'xthread' && sub.param) { S.x.thread = null; xLoad('thread', sub.param); }
  if (id === 'snap') snLoad();
  if (id === 'snap' && sub && sub.name === 'snchat' && sub.param) { S.sn.target = sub.param; S.sn.chat = null; try { gmod.SnapChat(sub.param); } catch(e){} }
  S.app = id; S.sub = sub || null;
  document.body.classList.add('inapp');
  $('home').classList.remove('show');
  $('app').classList.add('show');
  render();
}
function back(){
  if (!S.sub) { goHome(); return; }
  if (S.sub.name === 'new') S.pendingPhoto = null;
  S.sub = (S.sub.name === 'pickavatar') ? {name:'mecard'} : null;
  render();
}
function head(title, opts){
  opts = opts || {};
  $('ahead').innerHTML = '<div class="back" data-act="' + (opts.backAct || 'back') + '"><svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg>' + esc(opts.backLabel || (S.sub ? '' : 'Accueil')) + '</div><h1 class="' + (opts.small ? 'small' : '') + '">' + esc(title) + '</h1>' + (opts.action ? '<div class="act ' + (opts.actionClass || '') + '" data-act="' + opts.action + '"' + (opts.actionId ? ' data-id="' + esc(opts.actionId) + '"' : '') + '>' + (opts.actionIcon || esc(opts.actionLabel)) + '</div>' : '<div class="act"></div>');
}
var lastBodyKey = null;
function screenKey(){
  return (S.app || '') + '|' + (S.sub ? S.sub.name + ':' + (S.sub.param == null ? '' : S.sub.param) : '')
       + '|' + ((S.app && S.tab[S.app]) || '') + '|' + (S.app === 'x' ? S.x.view : '');
}
function body(html, cls){
  var b = $('abody'), key = screenKey();
  var soft = (key === lastBodyKey);
  lastBodyKey = key;
  b.className = cls || '';
  if (soft) {
    var st = b.scrollTop;
    /* ce qu'on est en train de taper survit au redessin (un message qui arrive, un rafraichissement) */
    var ae = document.activeElement, keep = null;
    if (ae && ae.id && b.contains(ae) && (ae.tagName === 'INPUT' || ae.tagName === 'TEXTAREA')) keep = {id:ae.id, v:ae.value, s:ae.selectionStart, e:ae.selectionEnd};
    b.innerHTML = '<div>' + html + '</div>';
    b.scrollTop = st;
    if (keep) { var el = $(keep.id); if (el) { el.value = keep.v; try { el.focus(); el.setSelectionRange(keep.s, keep.e); } catch(e){} wantKeyboard(true); } }
  } else {
    b.innerHTML = '<div class="fade">' + html + '</div>';
    b.scrollTop = 0;
  }
}
/* La barre d'onglets vit en dehors du contenu : changer d'onglet ne la redessine
   pas, on ne fait que deplacer la surbrillance (comme sur un vrai telephone). */
var tabsKey = null;
function setTabs(list, cur){
  var el = $('atabs'), app = $('app');
  var key = list ? list.map(function(t){ return t.id + (t.badge ? ':' + t.badge : ''); }).join(',') : '';
  if (key !== tabsKey) {
    tabsKey = key;
    el.innerHTML = list ? list.map(function(t){
      return '<div class="tab" data-act="tab" data-id="' + t.id + '">' + t.svg + esc(t.name) + (t.badge ? '<i class="tn">' + esc(t.badge) + '</i>' : '') + '</div>';
    }).join('') : '';
    app.classList.toggle('hastabs', !!list);
  }
  if (!list) return;
  for (var i = 0; i < el.children.length; i++) {
    el.children[i].className = 'tab' + (list[i].id === cur ? ' on' : '');
  }
}
function render(){
  if (S.locked) { renderLock(); return; }
  var fab = document.querySelector('.xfab'); if (fab) fab.parentNode.removeChild(fab);
  var cam = document.querySelector('.sncam'); if (cam) cam.parentNode.removeChild(cam);
  /* seule l'app Telephone a des onglets, et seulement sur ses ecrans racine */
  if (S.app !== 'phone' && S.app !== 'x' && S.app !== 'services' && S.app !== 'family' && S.app !== 'store' && S.app !== 'gov' && S.app !== 'police') setTabs(null);
  else if (S.app === 'phone' && S.sub && S.sub.name) setTabs(null);
  if (!S.app) { renderHome(); return; }
  var a = appById(S.app);
  if (!a) { goHome(); return; }
  var r = APPS[S.app];
  if (a.kind === 'soon' || !r) { renderSoon(a); return; }
  r(a);
}
function renderSoon(a){
  head(a.name);
  body('<div class="empty" style="padding-top:7rem"><img src="' + ASSETS + 'apps/' + esc(a.icon) + '" onerror="this.style.display=\'none\'"><h2>' + esc(a.name) + '</h2>Bientôt disponible</div>', 'notabs');
}

/* ============================================================
   Apps
   ============================================================ */
var APPS = {};
var SVG = {
  fire: '<svg viewBox="0 0 512 512"><path fill-rule="evenodd" d="M256 16C300 110 408 170 408 318C408 428 340 496 256 496C172 496 104 428 104 318C104 236 146 186 178 150C184 214 204 248 234 262C222 180 226 96 256 16ZM256 440C300 440 330 408 330 366C330 316 296 290 280 250C270 296 250 312 226 322C200 334 182 350 182 372C182 410 214 440 256 440Z"/></svg>',
  clock: '<svg viewBox="0 0 512 512"><path d="M464 256a208 208 0 1 1-416 0 208 208 0 1 1 416 0zM0 256a256 256 0 1 0 512 0 256 256 0 1 0-512 0zm232-136v136c0 8 4 15.5 10.7 20l96 64c11 7.4 25.9 4.4 33.3-6.7s4.4-25.9-6.7-33.3L280 243.2V120c0-13.3-10.7-24-24-24s-24 10.7-24 24z"/></svg>',
  book: '<svg viewBox="0 0 512 512"><path d="M96 0C60.7 0 32 28.7 32 64v384c0 35.3 28.7 64 64 64h288c35.3 0 64-28.7 64-64V64c0-35.3-28.7-64-64-64H96zm96 320h64c44.2 0 80 35.8 80 80 0 8.8-7.2 16-16 16H128c-8.8 0-16-7.2-16-16 0-44.2 35.8-80 80-80zm-32-96a64 64 0 1 1 128 0 64 64 0 1 1-128 0zM480 96h16c8.8 0 16 7.2 16 16v64c0 8.8-7.2 16-16 16h-16V96zm0 128h16c8.8 0 16 7.2 16 16v64c0 8.8-7.2 16-16 16h-16v-96zm0 128h16c8.8 0 16 7.2 16 16v64c0 8.8-7.2 16-16 16h-16v-96z"/></svg>',
  pad: '<svg viewBox="0 0 24 24"><circle cx="5" cy="4" r="2"/><circle cx="12" cy="4" r="2"/><circle cx="19" cy="4" r="2"/><circle cx="5" cy="10" r="2"/><circle cx="12" cy="10" r="2"/><circle cx="19" cy="10" r="2"/><circle cx="5" cy="16" r="2"/><circle cx="12" cy="16" r="2"/><circle cx="19" cy="16" r="2"/><circle cx="12" cy="21.5" r="2"/></svg>',
  search: '<svg viewBox="0 0 512 512"><path d="M416 208c0 45.9-14.9 88.3-40 122.7l126.6 126.7c12.5 12.5 12.5 32.8 0 45.3s-32.8 12.5-45.3 0L330.7 376c-34.4 25.2-76.8 40-122.7 40C93.1 416 0 322.9 0 208S93.1 0 208 0s208 93.1 208 208zM208 352a144 144 0 1 0 0-288 144 144 0 1 0 0 288z"/></svg>',
  msg: '<svg viewBox="0 0 512 512"><path d="M256 448c141.4 0 256-93.1 256-208S397.4 32 256 32 0 125.1 0 240c0 45.1 17.7 86.8 47.7 120.9-1.9 24.5-11.4 46.3-21.4 62.9-5.5 9.2-11.1 16.6-15.2 21.6-2.1 2.5-3.7 4.4-4.9 5.7-.6.6-1 1.1-1.3 1.4l-.3.3C1.5 455.7.5 460.6 2.2 465s5.9 7.2 10.6 7.2c26.3 0 52.8-8.1 76-17.3 24.5-9.8 46.1-22.1 61.6-33.4 32.6 16.7 69.4 26.5 105.6 26.5z"/></svg>',
  send: '<svg viewBox="0 0 384 512"><path d="M214.6 41.4c-12.5-12.5-32.8-12.5-45.3 0l-160 160c-12.5 12.5-12.5 32.8 0 45.3s32.8 12.5 45.3 0L160 141.2V448c0 17.7 14.3 32 32 32s32-14.3 32-32V141.2l105.4 105.4c12.5 12.5 32.8 12.5 45.3 0s12.5-32.8 0-45.3l-160-160z"/></svg>',
  plus: '<svg viewBox="0 0 448 512"><path d="M256 80c0-17.7-14.3-32-32-32s-32 14.3-32 32v144H48c-17.7 0-32 14.3-32 32s14.3 32 32 32h144v144c0 17.7 14.3 32 32 32s32-14.3 32-32V288h144c17.7 0 32-14.3 32-32s-14.3-32-32-32H256V80z"/></svg>',
  del: '<svg viewBox="0 0 576 512"><path d="M576 128c0-35.3-28.7-64-64-64H205.3c-17 0-33.3 6.7-45.3 18.7L9.4 233.4c-6 6-9.4 14.1-9.4 22.6s3.4 16.6 9.4 22.6L160 429.3c12 12 28.3 18.7 45.3 18.7H512c35.3 0 64-28.7 64-64V128zM271 175c9.4-9.4 24.6-9.4 33.9 0l47 47 47-47c9.4-9.4 24.6-9.4 33.9 0s9.4 24.6 0 33.9l-47 47 47 47c9.4 9.4 9.4 24.6 0 33.9s-24.6 9.4-33.9 0l-47-47-47 47c-9.4 9.4-24.6 9.4-33.9 0s-9.4-24.6 0-33.9l47-47-47-47c-9.4-9.4-9.4-24.6 0-33.9z"/></svg>',
  trash: '<svg viewBox="0 0 448 512"><path d="M135.2 17.7 128 32H32C14.3 32 0 46.3 0 64s14.3 32 32 32h384c17.7 0 32-14.3 32-32s-14.3-32-32-32h-96l-7.2-14.3C307.4 6.8 296.3 0 284.2 0H163.8c-12.1 0-23.2 6.8-28.6 17.7zM416 128H32l21.2 339c1.6 25.3 22.6 45 47.9 45h245.8c25.3 0 46.3-19.7 47.9-45L416 128z"/></svg>',
  copy: '<svg viewBox="0 0 448 512"><path d="M208 0h124.1C344.8 0 357 5.1 366 14.1L433.9 82c9 9 14.1 21.2 14.1 33.9V336c0 26.5-21.5 48-48 48H208c-26.5 0-48-21.5-48-48V48c0-26.5 21.5-48 48-48zM48 128h80v64H64v256h192v-32h64v48c0 26.5-21.5 48-48 48H48c-26.5 0-48-21.5-48-48V176c0-26.5 21.5-48 48-48z"/></svg>',
  arrowIn: '<svg viewBox="0 0 512 512"><path d="M320 96c0-17.7 14.3-32 32-32s32 14.3 32 32v96h96c17.7 0 32 14.3 32 32s-14.3 32-32 32H352c-17.7 0-32-14.3-32-32V96zM41.4 470.6c-12.5-12.5-12.5-32.8 0-45.3L297.4 169.4l45.3 45.3L86.6 470.6c-12.5 12.5-32.8 12.5-45.3 0z"/></svg>',
  arrowOut: '<svg viewBox="0 0 512 512"><path d="M320 32h160c17.7 0 32 14.3 32 32v160c0 17.7-14.3 32-32 32s-32-14.3-32-32v-82.7L214.6 374.6c-12.5 12.5-32.8 12.5-45.3 0s-12.5-32.8 0-45.3L402.7 96H320c-17.7 0-32-14.3-32-32s14.3-32 32-32z"/></svg>',
  badge: '<svg viewBox="0 0 512 512"><path d="M256 0 61 82c-14 6-23 20-22 35 4 122 54 336 192 393 8 3 17 3 25 0 138-57 188-271 192-393 1-15-8-29-22-35L256 0zm0 116 30 61 67 10-48 47 11 67-60-32-60 32 11-67-48-47 67-10 30-61z"/></svg>',
  cross: '<svg viewBox="0 0 448 512"><path d="M192 0c-17.7 0-32 14.3-32 32v96H64c-17.7 0-32 14.3-32 32v96c0 17.7 14.3 32 32 32h96v96c0 17.7 14.3 32 32 32h64c17.7 0 32-14.3 32-32v-96h96c17.7 0 32-14.3 32-32v-96c0-17.7-14.3-32-32-32h-96V32c0-17.7-14.3-32-32-32h-64z"/></svg>',
  wrench: '<svg viewBox="0 0 512 512"><path d="M352 320c88.4 0 160-71.6 160-160 0-15.3-2.2-30.1-6.2-44.2-3.1-10.8-16.4-13.2-24.3-5.3l-76.8 76.8c-3 3-7.1 4.7-11.3 4.7H336c-8.8 0-16-7.2-16-16v-57.4c0-4.2 1.7-8.3 4.7-11.3l76.8-76.8c7.9-7.9 5.4-21.2-5.3-24.3C382.1 2.2 367.3 0 352 0 263.6 0 192 71.6 192 160v3.3L39 316.3C14 341.3 0 375.2 0 410.5 0 484.2 59.8 544 133.5 544c35.3 0 69.2-14 94.2-39l153-153h3.3z" transform="translate(0,-32)"/></svg>',
  taxi: '<svg viewBox="0 0 512 512"><path d="M176 0c-13.3 0-24 10.7-24 24s10.7 24 24 24h16v22.1L98.6 145.6 39.6 256H32c-17.7 0-32 14.3-32 32s14.3 32 32 32h6.7c-4.3 9.8-6.7 20.6-6.7 32v48c0 17.7 14.3 32 32 32v32c0 17.7 14.3 32 32 32h32c17.7 0 32-14.3 32-32v-32h192v32c0 17.7 14.3 32 32 32h32c17.7 0 32-14.3 32-32v-32c17.7 0 32-14.3 32-32v-48c0-11.4-2.4-22.2-6.7-32h6.7c17.7 0 32-14.3 32-32s-14.3-32-32-32h-7.6l-59-110.4L320 70.1V48h16c13.3 0 24-10.7 24-24S349.3 0 336 0H176zm-50.8 288 40.5-75.9c5.6-10.5 16.5-17 28.4-17h123.8c11.9 0 22.8 6.5 28.4 17l40.5 75.9H125.2zM96 352a32 32 0 1 1 0 64 32 32 0 1 1 0-64zm288 32a32 32 0 1 1 64 0 32 32 0 1 1-64 0z"/></svg>',
  siren: '<svg viewBox="0 0 512 512"><path d="M256 0a64 64 0 1 1 0 128 64 64 0 1 1 0-128zM64 160a64 64 0 1 1 0 128 64 64 0 1 1 0-128zm384 0a64 64 0 1 1 0 128 64 64 0 1 1 0-128zM128 288h256c35.3 0 64 28.7 64 64v96c0 35.3-28.7 64-64 64H128c-35.3 0-64-28.7-64-64v-96c0-35.3 28.7-64 64-64z"/></svg>',
  images: '<svg viewBox="0 0 576 512"><path d="M160 32c-35.3 0-64 28.7-64 64l0 224c0 35.3 28.7 64 64 64l352 0c35.3 0 64-28.7 64-64l0-224c0-35.3-28.7-64-64-64L160 32zM396 138.7l96 144c4.9 7.4 5.4 16.8 1.2 24.6S480.9 320 472 320l-144 0-48 0-80 0c-9.2 0-17.6-5.3-21.6-13.6s-2.9-18.2 2.9-25.4l64-80c4.6-5.7 11.4-9 18.7-9s14.2 3.3 18.7 9l17.3 21.6 56-84C360.5 132 368 128 376 128s15.5 4 20 10.7zM192 128a32 32 0 1 1 64 0 32 32 0 1 1 -64 0zM48 120c0-13.3-10.7-24-24-24S0 106.7 0 120L0 344c0 75.1 60.9 136 136 136l320 0c13.3 0 24-10.7 24-24s-10.7-24-24-24l-320 0c-48.6 0-88-39.4-88-88l0-224z"/></svg>',
  airdrop: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M12 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4z" fill="currentColor" stroke="none"/><path d="M8.5 13.5a5 5 0 0 1 7 0"/><path d="M5.5 10a9 9 0 0 1 13 0"/><path d="M2.5 6.5a13 13 0 0 1 19 0"/></svg>',
  bellOff: '<svg viewBox="0 0 640 512"><path d="M38.8 5.1C28.4-3.1 13.3-1.2 5.1 9.2S-1.2 34.7 9.2 42.9l592 464c10.4 8.2 25.5 6.3 33.7-4.1s6.3-25.5-4.1-33.7L525.6 386.9c4.1-6.2 6.4-13.6 6.4-21.6v-1.6c0-19.8-7.9-38.8-21.9-52.8l-14.1-14.1V208c0-77.4-55-142-128-156.8V32c0-17.7-14.3-32-32-32s-32 14.3-32 32v19.2c-30.9 6.3-59 20.6-81.8 40.6L38.8 5.1zM160 400c-26.5 0-48-21.5-48-48v-6.1L98.8 332.7C84.8 318.7 76.9 299.7 76.9 280V208c0-12.9 1.5-25.4 4.4-37.4L15.5 118.9C5.6 145.1 0 175.3 0 208v72c0 19.8 7.9 38.8 21.9 52.8L48 358.9V352c0-8.8 7.2-16 16-16h34.7L160 400zm96 112c35.3 0 64-28.7 64-64H192c0 35.3 28.7 64 64 64z"/></svg>',
  speaker: '<svg viewBox="0 0 640 512"><path d="M533.6 32.5C598.5 85.3 640 165.8 640 256s-41.5 170.8-106.4 223.5c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C557.5 398.2 592 331.2 592 256s-34.5-142.2-88.7-186.3c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zM301.1 34.8C312.6 40 320 51.4 320 64v384c0 12.6-7.4 24-18.9 29.2s-25 3.1-34.4-5.3L131.8 352H64c-35.3 0-64-28.7-64-64v-64c0-35.3 28.7-64 64-64h67.8L266.7 40.1c9.4-8.4 22.9-10.4 34.4-5.3z"/></svg>',
  lock: '<svg viewBox="0 0 448 512"><path d="M144 144v48h160v-48c0-44.2-35.8-80-80-80s-80 35.8-80 80zM80 192v-48C80 64.5 144.5 0 224 0s144 64.5 144 144v48h16c35.3 0 64 28.7 64 64v192c0 35.3-28.7 64-64 64H64c-35.3 0-64-28.7-64-64V256c0-35.3 28.7-64 64-64h16z"/></svg>',
  user: '<svg viewBox="0 0 448 512"><path d="M224 256a128 128 0 1 0 0-256 128 128 0 1 0 0 256zm-45.7 48C79.8 304 0 383.8 0 482.3 0 498.7 13.3 512 29.7 512h388.6c16.4 0 29.7-13.3 29.7-29.7 0-98.5-79.8-178.3-178.3-178.3h-91.4z"/></svg>',
  printer: '<svg viewBox="0 0 512 512"><path d="M128 0C110.3 0 96 14.3 96 32v96h320V32c0-17.7-14.3-32-32-32H128zM64 160c-35.3 0-64 28.7-64 64v128c0 35.3 28.7 64 64 64h32v-64c0-17.7 14.3-32 32-32h256c17.7 0 32 14.3 32 32v64h32c35.3 0 64-28.7 64-64V224c0-35.3-28.7-64-64-64H64zm32 64a24 24 0 1 1 0 48 24 24 0 0 1 0-48zm32 168v88c0 17.7 14.3 32 32 32h192c17.7 0 32-14.3 32-32v-88H128z"/></svg>',
  mask: '<svg viewBox="0 0 512 512"><path d="M256 32C132 32 32 132 32 256c0 27 5 53 14 77 4 12 15 20 28 20h84l-8 79c-1 14 10 26 24 26h164c14 0 25-12 24-26l-8-79h84c13 0 24-8 28-20 9-24 14-50 14-77C480 132 380 32 256 32zM160 288c-27 0-48-21-48-48s21-48 48-48 48 21 48 48-21 48-48 48zm192 0c-27 0-48-21-48-48s21-48 48-48 48 21 48 48-21 48-48 48zm-96 96l-40-48h80z"/></svg>',
  sliders: '<svg viewBox="0 0 512 512"><path d="M0 416c0-17.7 14.3-32 32-32h54.7c12.3-28.3 40.5-48 73.3-48s61 19.7 73.3 48H480c17.7 0 32 14.3 32 32s-14.3 32-32 32H233.3c-12.3 28.3-40.5 48-73.3 48s-61-19.7-73.3-48H32c-17.7 0-32-14.3-32-32zm192 0a32 32 0 1 0-64 0 32 32 0 1 0 64 0zm160-160a32 32 0 1 0-64 0 32 32 0 1 0 64 0zm-32-80c32.8 0 61 19.7 73.3 48H480c17.7 0 32 14.3 32 32s-14.3 32-32 32h-86.7c-12.3 28.3-40.5 48-73.3 48s-61-19.7-73.3-48H32c-17.7 0-32-14.3-32-32s14.3-32 32-32h214.7c12.3-28.3 40.5-48 73.3-48zM192 96a32 32 0 1 0-64 0 32 32 0 1 0 64 0zm-32-80c32.8 0 61 19.7 73.3 48H480c17.7 0 32 14.3 32 32s-14.3 32-32 32H233.3c-12.3 28.3-40.5 48-73.3 48s-61-19.7-73.3-48H32C14.3 128 0 113.7 0 96s14.3-32 32-32h54.7C99 35.7 127.2 16 160 16z"/></svg>',
  bowl: '<svg viewBox="0 0 24 24"><path d="M2.5 10.5h19a9.5 9.5 0 0 1-19 0zM5 7h14a1.2 1.2 0 0 1 0 2.4H5A1.2 1.2 0 0 1 5 7z"/></svg>',
  star: '<svg viewBox="0 0 24 24"><path d="M12 2l2.9 6.6 7.1.7-5.4 4.8 1.6 7L12 17.5 5.8 21l1.6-7L2 9.3l7.1-.7z"/></svg>',
  home: '<svg viewBox="0 0 576 512"><path d="M303 34a24 24 0 0 0-30 0L28 234a24 24 0 0 0 30 37l14-11v210c0 26 21 48 48 48h336c26 0 48-22 48-48V260l14 11a24 24 0 0 0 30-37L303 34zM224 304h128c18 0 32 14 32 32v144H192V336c0-18 14-32 32-32z"/></svg>',
  bone: '<svg viewBox="0 0 512 512"><path d="M120 64a56 56 0 0 0-42 93 56 56 0 0 0 15 96l153 0 153 0a56 56 0 0 0 15-96 56 56 0 1 0-97-52l-71 0a56 56 0 0 0-56-41h-70zM78 255a56 56 0 0 0-15 96 56 56 0 1 0 97 52h71a56 56 0 1 0 97-52 56 56 0 0 0-15-96H78z"/></svg>',
  hand: '<svg viewBox="0 0 512 512"><path d="M288 32c0-17.7-14.3-32-32-32s-32 14.3-32 32V240c0 8.8-7.2 16-16 16s-16-7.2-16-16V64c0-17.7-14.3-32-32-32S128 46.3 128 64V336l-39-52c-11-14-31-17-45-6s-17 31-6 45l86 115c24 32 62 50 102 50h72c71 0 128-57 128-128V128c0-17.7-14.3-32-32-32s-32 14.3-32 32v80c0 8.8-7.2 16-16 16s-16-7.2-16-16V96c0-17.7-14.3-32-32-32s-32 14.3-32 32V208c0 8.8-7.2 16-16 16s-16-7.2-16-16V32z"/></svg>',
  ball: '<svg viewBox="0 0 512 512"><path d="M256 0a256 256 0 1 0 0 512A256 256 0 1 0 256 0zM96 256a160 160 0 0 1 32-96c40 24 68 62 80 104-36 26-62 62-74 102A159 159 0 0 1 96 256zm160 160c-18 0-35-3-51-9 10-34 32-64 62-84 30 20 52 50 62 84-16 6-34 9-73 9zm118-50c-12-40-38-76-74-102 12-42 40-80 80-104a160 160 0 0 1-6 206z"/></svg>',
  coin: '<svg viewBox="0 0 24 24"><path d="M12 2a10 10 0 1 0 0 20 10 10 0 1 0 0-20zm0 4a6 6 0 1 1 0 12 6 6 0 1 1 0-12zm0 3a3 3 0 1 0 0 6 3 3 0 1 0 0-6z"/></svg>',
  arrUp:    '<svg viewBox="0 0 24 24"><path d="M12 4l8 9h-5v7H9v-7H4z"/></svg>',
  arrDown:  '<svg viewBox="0 0 24 24"><path d="M12 20l-8-9h5V4h6v7h5z"/></svg>',
  arrLeft:  '<svg viewBox="0 0 24 24"><path d="M4 12l9-8v5h7v6h-7v5z"/></svg>',
  arrRight: '<svg viewBox="0 0 24 24"><path d="M20 12l-9 8v-5H4V9h7V4z"/></svg>',
  gm_2048:    '<svg viewBox="0 0 24 24"><path d="M3 3h8v8H3zm10 0h8v8h-8zM3 13h8v8H3zm10 0h8v8h-8z"/></svg>',
  gm_mines:   '<svg viewBox="0 0 512 512"><path d="M459 53a24 24 0 0 0-34 0l-36 36-19-19a24 24 0 0 0-34 34l19 19-25 25a168 168 0 1 0 34 34l25-25 19 19a24 24 0 0 0 34-34l-19-19 36-36a24 24 0 0 0 0-34zM208 216a96 96 0 0 0-96 96 16 16 0 0 1-32 0 128 128 0 0 1 128-128 16 16 0 0 1 0 32z"/></svg>',
  gm_snake:   '<svg viewBox="0 0 24 24"><path d="M3 4h5v5H3zm5 5h5v5H8zm5 5h5v5h-5zm5-10h3v3h-3z"/></svg>',
  gm_morpion: '<svg viewBox="0 0 24 24"><path d="M8 2h2v20H8zm6 0h2v20h-2zM2 8h20v2H2zm0 6h20v2H2z"/></svg>',
  gm_memory:  '<svg viewBox="0 0 24 24"><path d="M3 4h7v16H3zm11 0h7v16h-7zm1.5 5.5h4v1.5h-4zM4.5 9.5h4V11h-4z"/></svg>',
  flag: '<svg viewBox="0 0 448 512"><path d="M48 24C48 10.7 37.3 0 24 0S0 10.7 0 24V488c0 13.3 10.7 24 24 24s24-10.7 24-24V348l80.3-20.1c41.1-10.3 84.6-5.5 122.5 13.4c44.2 22.1 95.5 24.8 141.7 7.4l34.7-13c12.5-4.7 20.8-16.6 20.8-30V66.1c0-23-24.2-38-44.8-27.7l-9.6 4.8c-46.3 23.2-100.8 23.2-147.1 0c-35.1-17.6-75.4-22-113.5-12.5L48 52V24z"/></svg>',
  users: '<svg viewBox="0 0 640 512"><path d="M144 160a80 80 0 1 0 0-160 80 80 0 1 0 0 160zm368 0a80 80 0 1 0 0-160 80 80 0 1 0 0 160zM0 298.7C0 310.4 9.6 320 21.3 320H234.7c.2 0 .4 0 .7 0c-26.6-23.5-43.3-57.8-43.3-96c0-7.6 .7-15 1.9-22.3c-13.6-6.3-28.7-9.7-44.6-9.7H106.7C47.8 192 0 239.8 0 298.7zM405.3 320H618.7c11.8 0 21.3-9.6 21.3-21.3c0-58.9-47.8-106.7-106.7-106.7H490.7c-15.9 0-31 3.5-44.6 9.7c1.3 7.2 1.9 14.7 1.9 22.3c0 38.2-16.8 72.5-43.3 96c.2 0 .4 0 .7 0zM320 320a96 96 0 1 0 0-192 96 96 0 1 0 0 192zm-98.7 32C163.6 352 117 398.6 117 456.3c0 13.1 10.6 23.7 23.7 23.7H499.3c13.1 0 23.7-10.6 23.7-23.7c0-57.7-46.8-104.3-104.3-104.3H221.3z"/></svg>',
  tag: '<svg viewBox="0 0 448 512"><path d="M0 80V229.5c0 17 6.7 33.3 18.7 45.3l176 176c25 25 65.5 25 90.5 0L418.7 317.3c25-25 25-65.5 0-90.5l-176-176c-12-12-28.3-18.7-45.3-18.7H48C21.5 32 0 53.5 0 80zm112 96a32 32 0 1 1 0-64 32 32 0 1 1 0 64z"/></svg>',
  badge: '<svg viewBox="0 0 384 512"><path d="M192 0c-41.8 0-77.4 26.7-90.5 64H64C28.7 64 0 92.7 0 128V448c0 35.3 28.7 64 64 64H320c35.3 0 64-28.7 64-64V128c0-35.3-28.7-64-64-64H282.5C269.4 26.7 233.8 0 192 0zm0 64a32 32 0 1 1 0 64 32 32 0 1 1 0-64zM112 192H272c8.8 0 16 7.2 16 16s-7.2 16-16 16H112c-8.8 0-16-7.2-16-16s7.2-16 16-16zm0 64H272c8.8 0 16 7.2 16 16s-7.2 16-16 16H112c-8.8 0-16-7.2-16-16s7.2-16 16-16zm0 64H208c8.8 0 16 7.2 16 16s-7.2 16-16 16H112c-8.8 0-16-7.2-16-16s7.2-16 16-16z"/></svg>',
  refresh: '<svg viewBox="0 0 512 512"><path d="M463.5 224h24.5c13.3 0 24-10.7 24-24V72c0-9.7-5.8-18.5-14.8-22.2s-19.3-1.7-26.2 5.2L413.4 96.6c-87.6-86.5-228.7-86.2-315.8 1c-87.5 87.5-87.5 229.3 0 316.8s229.3 87.5 316.8 0c12.5-12.5 12.5-32.8 0-45.3s-32.8-12.5-45.3 0c-62.5 62.5-163.8 62.5-226.3 0s-62.5-163.8 0-226.3c62.2-62.2 162.7-62.5 225.3-1L327 183c-6.9 6.9-8.9 17.2-5.2 26.2s12.5 14.8 22.2 14.8h119.5z"/></svg>',
  shield: '<svg viewBox="0 0 512 512"><path d="M269.4 2.9C265.2 1 260.7 0 256 0s-9.2 1-13.4 2.9L54.3 82.8c-22 9.3-38.4 31-38.3 57.2.5 99.2 41.3 280.7 213.6 363.2 16.7 8 36.1 8 52.8 0C454.7 420.7 495.5 239.2 496 140c.1-26.2-16.3-47.9-38.3-57.2L269.4 2.9z"/></svg>',
  bell: '<svg viewBox="0 0 448 512"><path d="M224 0c-17.7 0-32 14.3-32 32v19.2C119 66 64 130.6 64 208v25.4c0 45.4-15.5 89.5-43.8 124.9L5.3 377c-5.8 7.2-6.9 17.1-2.9 25.4S14.8 416 24 416h400c9.2 0 17.6-5.3 21.6-13.6s2.9-18.2-2.9-25.4l-14.9-18.6c-28.3-35.5-43.8-79.6-43.8-124.9V208c0-77.4-55-142-128-156.8V32c0-17.7-14.3-32-32-32zm45.3 493.3c12-12 18.7-28.3 18.7-45.3H160c0 17 6.7 33.3 18.7 45.3S207 512 224 512s33.3-6.7 45.3-18.7z"/></svg>',
  xlogo: '<svg viewBox="0 0 24 24"><path d="M13.97 10.47 21.3 2h-1.74l-6.37 7.36L8.11 2H2.25l7.69 11.09L2.25 22h1.74l6.72-7.78L16.09 22h5.86l-7.98-11.53zm-2.38 2.75-.78-1.11L4.61 3.3h2.67l5 7.15.78 1.11 6.5 9.29h-2.67l-5.3-7.58z"/></svg>',
  reply: '<svg viewBox="0 0 512 512"><path d="M256 448c141.4 0 256-93.1 256-208S397.4 32 256 32 0 125.1 0 240c0 45.1 17.7 86.8 47.7 120.9-1.9 24.5-11.4 46.3-21.4 62.9-5.5 9.2-11.1 16.6-15.2 21.6-2.1 2.5-3.7 4.4-4.9 5.7-.6.6-1 1.1-1.3 1.4l-.3.3C1.5 455.7.5 460.6 2.2 465s5.9 7.2 10.6 7.2c26.3 0 52.8-8.1 76-17.3 24.5-9.8 46.1-22.1 61.6-33.4 32.6 16.7 69.4 26.5 105.6 26.5z"/></svg>',
  rt: '<svg viewBox="0 0 576 512"><path d="M272 416c17.7 0 32-14.3 32-32s-14.3-32-32-32H160c-17.7 0-32-14.3-32-32V192h32c12.9 0 24.6-7.8 29.6-19.8s2.2-25.7-6.9-34.9l-64-64c-12.5-12.5-32.8-12.5-45.3 0l-64 64c-9.2 9.2-11.9 22.9-6.9 34.9S18 192 31 192h33v128c0 53 43 96 96 96h112zm32-320c-17.7 0-32 14.3-32 32s14.3 32 32 32h112c17.7 0 32 14.3 32 32v128h-32c-12.9 0-24.6 7.8-29.6 19.8s-2.2 25.7 6.9 34.9l64 64c12.5 12.5 32.8 12.5 45.3 0l64-64c9.2-9.2 11.9-22.9 6.9-34.9S558 320 545 320h-33V192c0-53-43-96-96-96H304z"/></svg>',
  heart: '<svg viewBox="0 0 512 512"><path d="M47.6 300.4 228.3 469.1c7.5 7 17.4 10.9 27.7 10.9s20.2-3.9 27.7-10.9l180.7-168.7c30.5-28.5 47.7-68.3 47.7-110V187c0-70.3-50.6-130.3-119.9-142C347 36.9 300 51.5 268 84l-12 12-12-12c-32-32.5-79-47.1-124.1-39C50.6 56.7 0 116.7 0 187v3.3c0 41.7 17.2 81.5 47.6 110z"/></svg>',
  heartOn: '<svg viewBox="0 0 512 512"><path d="M47.6 300.4 228.3 469.1c7.5 7 17.4 10.9 27.7 10.9s20.2-3.9 27.7-10.9l180.7-168.7c30.5-28.5 47.7-68.3 47.7-110V187c0-70.3-50.6-130.3-119.9-142C347 36.9 300 51.5 268 84l-12 12-12-12c-32-32.5-79-47.1-124.1-39C50.6 56.7 0 116.7 0 187v3.3c0 41.7 17.2 81.5 47.6 110z"/></svg>',
  userPlus: '<svg viewBox="0 0 640 512"><path d="M96 128a128 128 0 1 1 256 0 128 128 0 1 1-256 0zM0 482.3C0 383.8 79.8 304 178.3 304h91.4c98.5 0 178.3 79.8 178.3 178.3 0 16.4-13.3 29.7-29.7 29.7H29.7C13.3 512 0 498.7 0 482.3zM504 312V248h-64c-13.3 0-24-10.7-24-24s10.7-24 24-24h64v-64c0-13.3 10.7-24 24-24s24 10.7 24 24v64h64c13.3 0 24 10.7 24 24s-10.7 24-24 24h-64v64c0 13.3-10.7 24-24 24s-24-10.7-24-24z"/></svg>',
  blocked: '<svg viewBox="0 0 512 512"><path d="M367.2 412.5 99.5 144.8C77.1 176.1 64 214.5 64 256c0 106 86 192 192 192 41.5 0 79.9-13.1 111.2-35.5zm45.3-45.3C434.9 335.9 448 297.5 448 256c0-106-86-192-192-192-41.5 0-79.9 13.1-111.2 35.5L412.5 367.2zM0 256a256 256 0 1 1 512 0 256 256 0 1 1-512 0z"/></svg>',
  plusBig: '<svg viewBox="0 0 448 512"><path d="M256 80c0-17.7-14.3-32-32-32s-32 14.3-32 32v144H48c-17.7 0-32 14.3-32 32s14.3 32 32 32h144v144c0 17.7 14.3 32 32 32s32-14.3 32-32V288h144c17.7 0 32-14.3 32-32s-14.3-32-32-32H256V80z"/></svg>',
  camera: '<svg viewBox="0 0 512 512"><path d="M149.1 64.8L138.7 96 64 96C28.7 96 0 124.7 0 160L0 416c0 35.3 28.7 64 64 64l384 0c35.3 0 64-28.7 64-64l0-256c0-35.3-28.7-64-64-64l-74.7 0L362.9 64.8C356.4 45.2 338.1 32 317.4 32L194.6 32c-20.7 0-39 13.2-45.5 32.8zM256 192a96 96 0 1 1 0 192 96 96 0 1 1 0-192z"/></svg>'
};

/* ---- Telephone ---- */
var PHONE_TABS = [{id:'recents', name:'Récents', svg:SVG.clock}, {id:'contacts', name:'Contacts', svg:SVG.book}, {id:'keypad', name:'Clavier', svg:SVG.pad}];
function contactRows(list, act){
  var h = '';
  for (var i = 0; i < list.length; i++) {
    var c = list[i];
    h += '<div class="row" data-act="' + act + '" data-n="' + esc(c.number) + '">'
      + avatarHTML(c.name, avatarOf(c.number), 'av' + c.number)
      + '<div class="t"><b>' + esc(c.name) + '</b><span>' + esc(showNum(c.number)) + (c.job ? ' · ' + esc(c.job) : '') + '</span></div>'
      + '<svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';
  }
  return h;
}

/* bandeau "Ma carte" en tete de l'annuaire */
function myCardRow(){
  var name = S.card.name || S.me.name;
  return '<div class="mecard" data-act="mecard">'
    + (S.card.url ? '<div class="av"><img' + imgAttrs(S.card.photo, S.card.url, S.card.remote) + ' alt=""></div>' : '<div class="av">' + esc(initials(name)) + '</div>')
    + '<div class="t"><b>' + esc(name) + '</b><span>Ma carte · ' + esc(showNum(S.me.number)) + '</span></div>'
    + '<svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';
}

/* ecran "Ma carte" : nom, photo de profil, partage */
function myCardView(){
  var name = S.card.name || S.me.name;
  var h = '<div class="cardhero">'
    + '<div data-act="pickavatar" style="position:relative;cursor:pointer">'
    + (S.card.url ? '<div class="av"><img' + imgAttrs(S.card.photo, S.card.url, S.card.remote) + ' alt=""></div>' : '<div class="av">' + esc(initials(name)) + '</div>')
    + '<div class="avedit">' + SVG.camera + '</div></div>'
    + '<h2 style="font-size:1.5rem;font-weight:700">' + esc(name) + '</h2>'
    + '<p style="color:var(--grey);font-size:.9rem">' + esc(showNum(S.me.number)) + '</p>'
    + '<div class="edit" data-act="cardname">Modifier le nom</div></div>';

  h += '<div class="actions"><div class="btn" data-act="cardshare">' + SVG.airdrop + 'AirDrop</div>'
    + '<div class="btn" data-act="copy" data-v="' + esc(S.me.number) + '">' + SVG.copy + 'Copier</div></div>';

  return h;
}

/* Choix de la photo de profil parmi ses propres photos */
function pickAvatarView(){
  loadPhotos(!S.photos.length);
  var h = '<div class="note" style="margin:0 .2rem .8rem">Choisissez une de vos photos.</div>';
  h += '<div class="pickgrid"><div class="ph none ' + (S.card.photo ? '' : 'on') + '" data-act="cardphoto" data-id="0"><span>AUCUNE</span></div>';
  for (var i = 0; i < S.photos.length; i++) {
    var ph = S.photos[i];
    h += '<div class="ph ' + (String(S.card.photo) === String(ph.id) ? 'on' : '') + '" data-act="cardphoto" data-id="' + esc(ph.id) + '"><img' + imgAttrs(ph.id, ph.url, ph.remote) + ' alt=""></div>';
  }
  h += '</div>';
  if (!S.photos.length) h += '<div class="empty">' + SVG.images + (S.photosLoading ? 'Chargement…' : 'Aucune photo.<br><small style="font-weight:400">Prenez-en une avec l\u2019app Caméra.</small>') + '</div>';
  return h;
}

/* Demande la pellicule au serveur si on ne l'a pas encore */
/* bForce : redemande la pellicule meme si une reponse (vide) est deja arrivee,
   par exemple quand on ouvre un selecteur de photo apres en avoir pris une */
function loadPhotos(bForce){
  if (S.photosLoading) return;
  if (S.photosLoaded && !bForce) return;
  S.photosLoading = true;
  try { gmod.LoadPhotos(); } catch(e){}
}
function filterList(list, q){ if (!q) return list; q = q.toLowerCase(); var o = []; for (var i = 0; i < list.length; i++) if ((list[i].name + ' ' + list[i].number).toLowerCase().indexOf(q) >= 0) o.push(list[i]); return o; }
function contactsView(withHeader){
  var q = S.tab.q || '';
  var h = myCardRow();
  h += '<div class="search">' + SVG.search + '<input id="cq" placeholder="Rechercher" maxlength="32" value="' + esc(q) + '"></div>';
  var mine = filterList(S.contacts, q);
  h += '<div class="sec">Mes contacts (' + S.contacts.length + ')</div>';
  h += mine.length ? '<div class="list">' + contactRows(mine, 'contact') + '</div>' : '<div class="list"><div class="row" style="cursor:default"><span>Aucun contact. Demandez son numéro en jeu, puis ajoutez-le avec « + ».</span></div></div>';
  var dir = filterList(S.directory, q);
  if (S.directory.length) {
    h += '<div class="sec">Annuaire · joueurs connectés (' + S.directory.length + ')</div>';
    h += dir.length ? '<div class="list">' + contactRows(dir, 'dircontact') + '</div>' : '<div class="list"><div class="row" style="cursor:default"><span>Aucun résultat.</span></div></div>';
  }
  return h;
}
function contactDetail(num){
  var name = nameOf(num), known = isKnown(num);
  var av = avatarOf(num);
  var h = '<div class="hero">' + (av && av.url
      ? '<div class="av big"><img' + imgAttrs('av' + num, av.url, av.remote) + ' alt=""></div>'
      : '<div class="av big">' + esc(initials(name)) + '</div>')
    + '<h2>' + esc(name) + '</h2><p>' + esc(showNum(num)) + '</p></div>';
  h += '<div class="actions"><div class="btn" data-act="call" data-n="' + esc(num) + '">' + SVG_PHONE + 'Appeler</div><div class="btn" data-act="openconv" data-n="' + esc(num) + '">' + SVG.msg + 'Message</div><div class="btn" data-act="copy" data-v="' + esc(num) + '">' + SVG.copy + 'Copier</div></div>';
  var isBlk = isBlocked(num);
  h += '<div class="list"><div class="row" data-act="blocknum" data-n="' + esc(num) + '"><div class="t"><b style="color:' + (isBlk ? 'var(--blue)' : 'var(--red)') + '">' + (isBlk ? 'Débloquer ce numéro' : 'Bloquer ce numéro') + '</b></div></div></div>';
  h += '<div class="list">' + (known ? '<div class="row" data-act="renamecontact" data-n="' + esc(num) + '"><div class="t"><b>Renommer</b></div><svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div><div class="row" data-act="delcontact" data-n="' + esc(num) + '"><div class="t"><b style="color:var(--red)">Supprimer le contact</b></div></div>' : '<div class="row" data-act="addcontact" data-n="' + esc(num) + '" data-name="' + esc(name) + '"><div class="t"><b style="color:var(--blue)">Ajouter aux contacts</b></div></div>') + '</div>';
  return h;
}
APPS.phone = function(a){
  var tab = S.tab.phone || 'keypad';
  if (S.sub && S.sub.name === 'contact') { head(nameOf(S.sub.param), {backLabel:'Retour'}); body(contactDetail(S.sub.param), 'notabs'); return; }
  if (S.sub && S.sub.name === 'mecard') { head('Ma carte', {backLabel:'Retour'}); body(myCardView()); return; }
  if (S.sub && S.sub.name === 'pickavatar') { head('Photo de profil', {backLabel:'Ma carte'}); body(pickAvatarView()); return; }
  if (tab === 'recents') {
    head('Récents');
    var h = '';
    if (!S.recents.length) h = '<div class="empty">' + SVG.clock + 'Aucun appel récent</div>';
    else {
      h = '<div class="list">';
      for (var i = 0; i < S.recents.length; i++) {
        var r = S.recents[i], col = r.type === 'missed' ? 'var(--red)' : '#fff';
        h += '<div class="row" data-act="call" data-n="' + esc(r.number) + '"><div class="ico" style="background:transparent;width:1.4rem">' + (r.type === 'out' ? SVG.arrowOut : SVG.arrowIn) + '</div><div class="t"><b style="color:' + col + '">' + esc(r.name || fmtNum(r.number)) + '</b><span>' + (r.type === 'missed' ? 'Appel manqué' : (r.type === 'out' ? 'Appel sortant' : 'Appel entrant')) + '</span></div><span class="time">' + fmtWhen(r.time) + '</span></div>';
      }
      h += '</div>';
    }
    body(h); setTabs(PHONE_TABS, tab);
  } else if (tab === 'contacts') {
    head('Contacts', {action:'newcontact', actionLabel:'', actionIcon:SVG.plusBig});
    body(contactsView()); setTabs(PHONE_TABS, tab);
    var cq = $('cq'); if (cq) { cq.oninput = function(){ S.tab.q = cq.value; var v = cq.value; var pos = v.length; var parent = cq.parentNode.parentNode; parent.innerHTML = contactsView(); var n = $('cq'); n.focus(); n.value = v; n.oninput = cq.oninput; }; if (S.tab.qfocus) cq.focus(); }
  } else {
    head('Clavier');
    var d = S.dial, n = nameOf(d), isName = d.length >= 10 && n !== showNum(d);
    var h2 = '<div class="numdisp ' + (d ? '' : 'ph') + '">' + (d ? esc(fmtNum(d)) : 'Composez un numéro') + '</div><div class="numname">' + (isName ? esc(n) : '') + '</div><div class="pad">';
    var keys = [['1',''],['2','ABC'],['3','DEF'],['4','GHI'],['5','JKL'],['6','MNO'],['7','PQRS'],['8','TUV'],['9','WXYZ'],['*',''],['0','+'],['#','']];
    for (var k = 0; k < keys.length; k++) h2 += '<div class="key" data-act="dial" data-k="' + keys[k][0] + '">' + keys[k][0] + '<small>' + keys[k][1] + '</small></div>';
    h2 += '<div class="key blank"></div><div class="key call" data-act="call" data-n="' + esc(d) + '">' + SVG_PHONE + '</div><div class="key del" data-act="dialdel">' + (d ? SVG.del : '') + '</div></div>';
    body(h2); setTabs(PHONE_TABS, tab);
  }
};
/* ---- Messages ---- */
function convList(){
  var arr = [];
  for (var k in S.convs) { var c = S.convs[k]; if (c.length) arr.push({number:k, last:c[c.length - 1]}); }
  arr.sort(function(a, b){ return b.last.time - a.last.time; });
  if (!arr.length) return '<div class="empty">' + SVG.msg + 'Aucune conversation<br><small style="font-weight:400">Appuyez sur « Nouveau » pour écrire un message.</small></div>';
  var h = '<div class="list">';
  for (var i = 0; i < arr.length; i++) {
    var o = arr[i], u = S.unread[o.number] || 0, mine = (o.last.from === S.me.number);
    h += '<div class="row" data-act="openconv" data-n="' + esc(o.number) + '">' + (u ? '<div class="dot" style="background:var(--blue)"></div>' : '<div class="dot"></div>') + avatarHTML(nameOf(o.number), avatarOf(o.number), 'cv' + o.number) + '<div class="t"><b>' + esc(nameOf(o.number)) + '</b><span>' + (mine ? 'Vous : ' : '') + esc(smsDisplayText(o.last.text)) + '</span></div><span class="time">' + fmtWhen(o.last.time) + '</span></div>';
  }
  return h + '</div>';
}
/* Bande de la pellicule au-dessus de la saisie : on touche une photo, elle part */
/* Pellicule pour joindre une photo : meme grille que l'app Photos, elle prend la
   moitie de l'ecran et defile. Une bande de cinq vignettes ne laissait rien voir. */
function smsPickStrip(num){
  var h = '<div class="picksheet"><div class="pkhead">' + SVG.images
    + '<b>Pellicule</b><span>' + (S.photos.length ? S.photos.length + ' photo' + (S.photos.length > 1 ? 's' : '') + ' · appuyez pour envoyer' : '') + '</span>'
    + '<i data-act="smsphoto" data-n="' + esc(num) + '" data-tip="Fermer"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></i></div>';
  if (!S.photos.length) {
    h += '<div class="pknone">' + (S.photosLoading ? 'Chargement…' : 'Aucune photo.<br><small>Prenez-en une avec l\'app Caméra.</small>') + '</div>';
    return h + '</div>';
  }
  h += '<div class="pkgrid">';
  for (var i = 0; i < S.photos.length; i++) {
    var ph = S.photos[i];
    h += '<div class="ph" data-act="smssendphoto" data-n="' + esc(num) + '" data-id="' + esc(ph.id) + '"><img' + imgAttrs(ph.id, ph.url, ph.remote) + ' alt=""></div>';
  }
  return h + '</div></div>';
}
function convView(num){
  var msgs = S.convs[num] || [], h = '<div class="convscroll" id="convScroll"><div class="conv">', lastDay = '';
  for (var i = 0; i < msgs.length; i++) {
    var m = msgs[i], d = new Date(m.time * 1000), day = d.toDateString();
    if (day !== lastDay) { lastDay = day; var isToday = day === new Date().toDateString(); h += '<div class="dayline">' + (isToday ? "Aujourd'hui" : (FR_DAYS[d.getDay()] + ' ' + d.getDate() + ' ' + FR_MONTHS[d.getMonth()])) + '</div>'; }
    h += '<div class="bub ' + (m.from === S.me.number ? 'me' : 'them') + '"'
      + (m.id ? ' data-act="msgtap" data-m="' + m.id + '"' : '')
      + '>' + bubbleContent(m.text) + '<time>' + fmtClock(m.time) + '</time>' + bubbleReacts(m.id) + '</div>';
  }
  if (!msgs.length) h += '<div class="empty" style="padding:2rem 0">Aucun message. Dites bonjour !</div>';
  h += '</div></div>';
  if (S.smsPick === num) h += smsPickStrip(num);
  h += '<div class="compose"><div class="attach' + (S.smsPick === num ? ' on' : '') + '" data-act="smsphoto" data-n="' + esc(num) + '" data-tip="Envoyer une photo">' + SVG.images + '</div><input id="smsIn" placeholder="Message" maxlength="300" value="' + esc(S.smsDraft[num] || '') + '"><div class="send' + (S.smsDraft[num] ? '' : ' off') + '" id="smsSend" data-act="sendsms" data-n="' + esc(num) + '">' + SVG.send + '</div></div>';
  return h;
}
APPS.sms = function(a){
  if (S.sub && S.sub.name === 'conv') {
    var num = S.sub.param;
    S.unread[num] = 0;
    dropNotifs(function(n){ return n.app === 'sms' && n.target && n.target.sub && n.target.sub.param === num; });
    if (S.pendingPhoto) { var pid = S.pendingPhoto; S.pendingPhoto = null; try { gmod.SendSMS(num, '[photo:' + pid + ']'); } catch(e){} }
    head(nameOf(num), {small:true, backLabel:'Messages', action:'contactfromconv', actionLabel:'ⓘ'});
    body(convView(num), 'notabs convfull');
    var b = $('convScroll') || $('abody'); b.scrollTop = b.scrollHeight;
    var inp = $('smsIn'); if (inp) { if (document.activeElement !== inp) inp.focus(); inp.oninput = function(){ S.smsDraft[num] = inp.value; $('smsSend').className = 'send' + (inp.value.trim() ? '' : ' off'); }; inp.onkeydown = function(e){ if (e.keyCode === 13 || e.key === 'Enter') ACT.sendsms($('smsSend')); }; }
    return;
  }
  if (S.sub && S.sub.name === 'new') {
    head(S.pendingPhoto ? 'Envoyer la photo \u00e0\u2026' : 'Nouveau message', {small:true, backLabel:'Annuler'});
    var h = '<div class="list"><div class="field"><label>À :</label><input id="toIn" placeholder="Numéro (06 12 34 56 78)" maxlength="14" oninput="this.value=typeNum(this.value)" value="' + esc(S.sub.param || '') + '"></div></div><div class="note">Ou choisissez un contact :</div>';
    var all = S.contacts.slice(); for (var i = 0; i < S.directory.length; i++) if (!isKnown(S.directory[i].number)) all.push(S.directory[i]);
    h += all.length ? '<div class="list">' + contactRows(all, 'newto') + '</div>' : '';
    h += '<div style="height:.8rem"></div><div class="btn blue" data-act="newgo">Écrire le message</div>';
    body(h, 'notabs');
    var ti = $('toIn'); if (ti) ti.focus();
    return;
  }
  head('Messages', {action:'newsms', actionLabel:'Nouveau'});
  body(convList(), 'notabs');
};

/* ---- Reglages ---- */
/* Une app peut-elle notifier ? (reglage par application) */
function notifOn(id){ return S.settings.notifs && S.settings.notifs[id] === false ? false : true; }

function notifsView(){
  var h = '<div class="note" style="margin:0 .2rem .8rem">Les applications décochées n\'afficheront plus de notification.</div><div class="list">';
  var apps = S.apps.filter(function(a){ return !a.hidden; }).sort(function(a, b){ return a.name.localeCompare(b.name); });
  for (var i = 0; i < apps.length; i++) {
    var a = apps[i];
    h += '<div class="row" data-act="notiftoggle" data-id="' + esc(a.id) + '"><div class="ico"><img src="' + ASSETS + 'apps/' + esc(a.icon) + '" onerror="this.style.display=\'none\'"></div><div class="t"><b>' + esc(a.name) + '</b></div><div class="sw ' + (notifOn(a.id) ? 'on' : '') + '"></div></div>';
  }
  return h + '</div>';
}

function blockedView(){
  if (!S.blocked.length) return '<div class="empty">' + SVG.blocked + 'Aucun numéro bloqué<br><small style="font-weight:400">Bloquez depuis une fiche de contact.</small></div>';
  var h = '<div class="note" style="margin:0 .2rem .8rem">Ces numéros ne peuvent ni vous appeler ni vous écrire.</div><div class="list">';
  for (var i = 0; i < S.blocked.length; i++) {
    var b = S.blocked[i];
    h += '<div class="row"><div class="av">' + esc(initials(b.name)) + '</div><div class="t"><b>' + esc(b.name) + '</b><span>' + esc(showNum(b.number)) + '</span></div><div class="btnAct btnCancel" data-act="unblock" data-n="' + esc(b.number) + '">Débloquer</div></div>';
  }
  return h + '</div>';
}

APPS.settings = function(a){
  if (S.sub && S.sub.name === 'notifs') { head('Notifications', {backLabel:'Réglages'}); body(notifsView()); return; }
  if (S.sub && S.sub.name === 'blocked') { head('Numéros bloqués', {backLabel:'Réglages'}); body(blockedView()); return; }
  if (S.sub && S.sub.name === 'walls') { head('Fond d\'écran', {backLabel:'Réglages'}); body(wallsView()); return; }
  head('Réglages');
  var h = '<div class="list"><div class="row" data-act="copy" data-v="' + esc(S.me.number) + '"><div class="av" style="background:linear-gradient(160deg,#ffb155,#ff4d6d)">' + esc(initials(S.me.name)) + '</div><div class="t"><b>' + esc(S.me.name) + '</b><span>' + esc(showNum(S.me.number) || 'Numéro en attente…') + ' · appuyer pour copier</span></div><svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div></div>';
  h += '<div class="sec">Fond d\'écran</div><div class="list"><div class="row" data-act="settingssub" data-n="walls"><div class="ico" style="background:linear-gradient(135deg,#6a5cff,#ff5c8a)">' + SVG.images + '</div><div class="t"><b>Fond d\'écran</b><span>' + esc(wallName(S.settings.wallpaper)) + ' · ' + allWalls().length + ' disponible' + (allWalls().length > 1 ? 's' : '') + '</span></div><svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>'
    + '<div class="row" data-act="toggle" data-k="blur"><div class="ico" style="background:#5e5ce6"><svg viewBox="0 0 512 512"><path d="M448 256c0-106-86-192-192-192V448c106 0 192-86 192-192zM0 256a256 256 0 1 1 512 0A256 256 0 1 1 0 256z"/></svg></div><div class="t"><b>Flou d\'accueil</b><span>Adoucit le fond derrière les icônes</span></div><div class="sw ' + (S.settings.blur !== false ? 'on' : '') + '"></div></div></div>';
  var rings = storeRings();
  if (rings.length) {
    h += '<div class="sec">Sonnerie</div><div class="list">';
    h += '<div class="row" data-act="setring" data-f="" data-s="0"><div class="ico" style="background:var(--grey2)">' + SVG.speaker + '</div><div class="t"><b>Sonnerie d\'origine</b></div>'
       + (S.settings.ringtone ? '' : '<span class="stbuy on">Active</span>') + '</div>';
    for (var r = 0; r < rings.length; r++) {
      var rg = rings[r], on = S.settings.ringtone === rg.file;
      h += '<div class="row" data-act="setring" data-f="' + esc(rg.file) + '" data-s="' + (rg.secs || 0) + '"><div class="ico" style="background:var(--blue)">' + SVG.speaker + '</div>'
        + '<div class="t"><b>' + esc(rg.name) + '</b></div>'
        + '<div class="stbuy play" data-act="playring" data-f="' + esc(rg.file) + '">▶</div>'
        + (on ? '<span class="stbuy on">Active</span>' : '') + '</div>';
    }
    h += '</div>';
  }
  h += '<div class="sec">Réseau</div><div class="list"><div class="row" data-act="toggle" data-k="airplane"><div class="ico" style="background:var(--orange)"><svg viewBox="0 0 576 512"><path d="M482.3 192c34.2 0 93.7 29 93.7 64 0 36-59.5 64-93.7 64h-116.6L265.2 495.9c-5.7 10-16.3 16.1-27.8 16.1h-56.2c-10.6 0-18.3-10.2-15.4-20.4l49-171.6H112l-43.2 57.6c-3 4-7.8 6.4-12.8 6.4H16.2C7.4 384 .7 376.1 2.1 367.4L16 288 2.1 208.6C.7 199.9 7.4 192 16.2 192h39.8c5 0 9.8 2.4 12.8 6.4L112 256h102.9l-49-171.6C163 74.2 170.7 64 181.3 64h56.2c11.5 0 22.1 6.2 27.8 16.1L365.7 192h116.6z"/></svg></div><div class="t"><b>Mode avion</b><span>Coupe appels, messages et notifications</span></div><div class="sw ' + (S.settings.airplane ? 'on' : '') + '"></div></div>';
  h += '<div class="row" data-act="settingssub" data-n="notifs"><div class="ico" style="background:var(--red)">' + SVG.bell + '</div><div class="t"><b>Notifications</b><span>Choisir les applications autorisées</span></div><svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';
  h += '<div class="row" data-act="settingssub" data-n="blocked"><div class="ico" style="background:var(--grey)">' + SVG.blocked + '</div><div class="t"><b>Numéros bloqués</b><span>' + S.blocked.length + ' numéro' + (S.blocked.length > 1 ? 's' : '') + '</span></div><svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div></div>';
  h += '<div class="sec">Sons</div><div class="list"><div class="row" data-act="toggle" data-k="silent"><div class="ico" style="background:var(--red)"><svg viewBox="0 0 640 512"><path d="M38.8 5.1C28.4-3.1 13.3-1.2 5.1 9.2s-6.3 25.5 4.1 33.7l592 464c10.4 8.2 25.5 6.3 33.7-4.1s6.3-25.5-4.1-33.7l-90.2-70.7c15.2-10.3 25.9-27.8 25.9-48.4v-32c0-14.9-10.2-27.3-24-30.9V296c0-58.5-24.1-111.5-63.1-149.4L38.8 5.1zM225.2 39.5C199.1 51.2 176 67.9 156.6 88.1l403.4 316c.1-1.4.1-2.7.1-4.1V296c0-77.2-41.2-144.9-102.8-182.2l1.8-15.6C463.2 49.2 425 0 375 0h-40.2c-25.4 0-46.4 19.3-49.7 44.2L279 84.3c-17.6-8.5-36.8-14.4-57-17.2l3.2-27.6zM432 464c0-28.9-21-52.9-48.6-57.4L120.9 200.9C107.7 232.6 100 264.8 100 296v62.7c0 38.6-14.5 75.9-40.6 104.3l-6.6 7.2c-6.3 6.9-8 16.6-4.3 25.1S60.2 512 69.9 512H464c10.8 0 20.6-7.2 24-17.5L432 464z"/></svg></div><div class="t"><b>Mode silencieux</b><span>Sonnerie et SMS coupés</span></div><div class="sw ' + (S.settings.silent ? 'on' : '') + '"></div></div><div class="row" data-act="toggle" data-k="sounds"><div class="ico" style="background:var(--blue)"><svg viewBox="0 0 640 512"><path d="M533.6 32.5C598.5 85.3 640 165.8 640 256s-41.5 170.8-106.4 223.5c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C557.5 398.2 592 331.2 592 256s-34.5-142.2-88.7-186.3c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zM301.1 34.8C312.6 40 320 51.4 320 64v384c0 12.6-7.4 24-18.9 29.2s-25 3.1-34.4-5.3L131.8 352H64c-35.3 0-64-28.7-64-64v-64c0-35.3 28.7-64 64-64h67.8L266.7 40.1c9.4-8.4 22.9-10.4 34.4-5.3z"/></svg></div><div class="t"><b>Sons de l\'interface</b><span>Clics, déverrouillage</span></div><div class="sw ' + (S.settings.sounds !== false ? 'on' : '') + '"></div></div></div>';
  h += '<div class="row" data-act="toggle" data-k="streamer"><div class="ico" style="background:var(--grey2)"><svg viewBox="0 0 640 512"><path d="M38.8 5.1C28.4-3.1 13.3-1.2 5.1 9.2S-1.2 34.7 9.2 42.9l592 464c10.4 8.2 25.5 6.3 33.7-4.1s6.3-25.5-4.1-33.7L525.6 386.7c39.6-40.6 66.4-86.1 79.9-118.4 3.3-7.9 3.3-16.7 0-24.6-14.9-35.7-46.2-87.7-93-131.1C465.5 68.8 400.8 32 320 32c-68.2 0-125 26.3-169.3 60.8L38.8 5.1zM223.1 149.5C248.6 126.2 282.7 112 320 112c79.5 0 144 64.5 144 144 0 24.9-6.3 48.3-17.4 68.7l-38.6-30.3c5.2-14.9 6.5-31.3 2.5-47.7-8.9-36.5-42.2-61.5-79.5-59.7-1.6.1-3.1.2-4.6.4l-38.6-30.3c11.6-4.7 24.4-7.3 37.8-7.3z"/></svg></div><div class="t"><b>Mode streamer</b><span>Masque les numéros à l\'écran</span></div><div class="sw ' + (S.settings.streamer ? 'on' : '') + '"></div></div>';
  h += '<div class="sec">À propos</div><div class="list"><div class="row" style="cursor:default"><div class="t"><b>Opérateur</b></div><span class="val">' + esc(S.carrier) + '</span></div><div class="row" style="cursor:default"><div class="t"><b>Version</b></div><span class="val">SunsetPhone ' + esc(S.version) + '</span></div><div class="row" data-act="lock"><div class="t"><b style="color:var(--blue)">Verrouiller l\'écran</b></div></div></div>';
  body(h, 'notabs');
};

/* ---- Calculatrice ---- */
function calcInit(){ if (!S.calc) S.calc = {disp:'0', acc:null, op:null, fresh:true}; return S.calc; }
function calcFmt(v){ if (!isFinite(v)) return 'Erreur'; var s = String(Math.round(v * 1e10) / 1e10); if (s.length > 12) s = Number(v).toPrecision(9).replace(/\.?0+$/, ''); return s.replace('.', ','); }
function calcApply(c){ var a = c.acc, b = parseFloat(c.disp.replace(',', '.')); var r = b; if (c.op === '+') r = a + b; else if (c.op === '-') r = a - b; else if (c.op === '*') r = a * b; else if (c.op === '/') r = b === 0 ? NaN : a / b; return r; }
function calcKey(k){
  var c = calcInit();
  if (k === 'AC') { S.calc = null; c = calcInit(); }
  else if (k === '+-') { c.disp = c.disp.charAt(0) === '-' ? c.disp.slice(1) : (c.disp === '0' ? '0' : '-' + c.disp); }
  else if (k === '%') { c.disp = calcFmt(parseFloat(c.disp.replace(',', '.')) / 100); }
  else if (k === '=') { if (c.op !== null && c.acc !== null) { c.disp = calcFmt(calcApply(c)); c.acc = null; c.op = null; } c.fresh = true; }
  else if ('+-*/'.indexOf(k) >= 0) { if (c.op !== null && c.acc !== null && !c.fresh) c.disp = calcFmt(calcApply(c)); c.acc = parseFloat(c.disp.replace(',', '.')); c.op = k; c.fresh = true; }
  else if (k === ',') { if (c.fresh) { c.disp = '0,'; c.fresh = false; } else if (c.disp.indexOf(',') < 0) c.disp += ','; }
  else { if (c.fresh || c.disp === '0') { c.disp = k; c.fresh = false; } else if (c.disp.replace(/[-,]/g, '').length < 12) c.disp += k; }
  render();
}
APPS.calculator = function(a){
  var c = calcInit();
  head('Calculatrice');
  var rows = [['AC','g'],['+-','g','±'],['%','g'],['/','o','÷'],['7'],['8'],['9'],['*','o','×'],['4'],['5'],['6'],['-','o','−'],['1'],['2'],['3'],['+','o'],['0','z'],[',',''],['=','o']];
  var h = '<div class="calc"><div class="cdisp ' + (c.disp.length > 8 ? 'sm' : '') + '">' + esc(c.disp) + '</div><div class="cgrid">';
  for (var i = 0; i < rows.length; i++) { var r = rows[i], cls = 'ck ' + (r[1] || ''); if (r[1] === 'o' && c.op === r[0] && c.fresh) cls += ' on'; h += '<div class="' + cls + '" data-act="calc" data-k="' + esc(r[0]) + '">' + esc(r[2] || r[0]) + '</div>'; }
  body(h + '</div></div>', 'notabs calcfull');
};

/* ---- Notes ---- */
function saveNotes(){ try { gmod.SaveNotes(JSON.stringify(S.notes)); } catch(e){} }
/* le titre de l'ecran Notes sert d'indicateur d'enregistrement */
function setNoteTitle(){
  var h = document.querySelector('#ahead h1');
  if (h) h.textContent = S.noteSaved ? 'Enregistré' : 'Enregistrement…';
}
APPS.notes = function(a){
  if (S.sub && S.sub.name === 'edit') {
    var n = S.notes[S.sub.param]; if (!n) { S.sub = null; render(); return; }
    head(S.noteSaved ? 'Enregistré' : 'Enregistrement…', {small:true, backLabel:'Notes', action:'delnote', actionLabel:'Supprimer', actionClass:'red'});
    body('<div class="note" style="margin:0 0 .4rem">' + esc(fmtWhen(n.time)) + '</div><textarea class="noteed" id="noteTxt" placeholder="Écrivez votre note…" maxlength="4000">' + esc(n.text) + '</textarea>', 'notabs');
    var t = $('noteTxt'); t.focus(); var idx = S.sub.param;
    t.oninput = function(){
      S.notes[idx].text = t.value; S.notes[idx].time = Date.now() / 1000;
      if (S.noteSaved) { S.noteSaved = false; setNoteTitle(); }
      clearTimeout(S.noteT);
      S.noteT = setTimeout(function(){ saveNotes(); S.noteSaved = true; setNoteTitle(); }, 600);
    };
    return;
  }
  head('Notes', {action:'newnote', actionLabel:'Nouvelle'});
  if (!S.notes.length) { body('<div class="empty"><svg viewBox="0 0 448 512"><path d="M64 32C28.7 32 0 60.7 0 96v320c0 35.3 28.7 64 64 64h320c35.3 0 64-28.7 64-64V96c0-35.3-28.7-64-64-64H64zm32 128h256v32H96v-32zm0 96h256v32H96v-32zm0 96h160v32H96v-32z"/></svg>Aucune note</div>', 'notabs'); return; }
  var h = '<div class="list">';
  for (var i = 0; i < S.notes.length; i++) { var t2 = (S.notes[i].text || '').split('\n'); h += '<div class="row" data-act="editnote" data-i="' + i + '"><div class="t"><b>' + esc(t2[0] || 'Nouvelle note') + '</b><span>' + esc(fmtWhen(S.notes[i].time)) + (t2[1] ? ' · ' + esc(t2[1]) : '') + '</span></div><svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>'; }
  body(h + '</div>', 'notabs');
};

/* ---- Photos ---- */
APPS.photos = function(a){
  loadPhotos();
  if (S.sub && S.sub.name === 'view') {
    var p = photoById(S.sub.param);
    if (!p) { S.sub = null; render(); return; }
    head(fmtDate(p.taken), {backLabel:'Photos'});
    body('<div class="pview"><img' + imgAttrs(p.id, p.url, p.remote) + ' alt="Photo"></div><div class="ptools"><div class="btn" data-act="photosend" data-id="' + esc(p.id) + '">' + SVG.send + 'Envoyer</div><div class="btn" data-act="photoair" data-id="' + esc(p.id) + '">' + SVG.airdrop + 'AirDrop</div><div class="btn red" data-act="photodel" data-id="' + esc(p.id) + '">' + SVG.trash + 'Supprimer</div></div>', 'notabs');
    return;
  }
  if (S.sendPhoto) {
    head('Envoyer une photo', {backLabel:'Annuler', backAct:'sendcancel'});
  } else {
    head('Photos', {action:'app', actionId:'camera', actionLabel:'Cam\u00e9ra'});
  }
  if (S.sub) S.sub = null;
  var h;
  var head2 = S.sendPhoto ? '' : camButtons();
  if (S.photosLoading && !S.photosLoaded && !S.uploading) h = head2 + '<div class="empty">Chargement\u2026</div>';
  else if (!S.photos.length && !S.uploading) h = head2 + '<div class="empty">' + SVG.images + 'Aucune photo<br><small style="font-weight:400">Prenez-en une avec les boutons ci-dessus.</small></div>';
  else {
    h = '<div class="pgrid">';
    if (S.uploading) h += '<div class="ph up"><span>Envoi\u2026</span></div>';
    var act = S.sendPhoto ? 'sendpick' : 'photoview';
    for (var i = 0; i < S.photos.length; i++) h += '<div class="ph" data-act="' + act + '" data-id="' + esc(S.photos[i].id) + '"><img' + imgAttrs(S.photos[i].id, S.photos[i].url, S.photos[i].remote) + ' alt=""></div>';
    h += '</div>';
    h = head2 + h;
  }
  body(h, 'notabs');
};

/* ---- X ---- */
var XT = [
  {id:'home',   name:'Accueil',       svg:'<svg viewBox="0 0 576 512"><path d="M575.8 255.5c0 18-15 32.1-32 32.1h-32l.7 160.2c0 2.7-.2 5.4-.5 8.1V472c0 22.1-17.9 40-40 40h-16c-1.1 0-2.2 0-3.3-.1-1.4.1-2.8.1-4.2.1H416h-24c-22.1 0-40-17.9-40-40V448 384c0-17.7-14.3-32-32-32H256c-17.7 0-32 14.3-32 32v64 24c0 22.1-17.9 40-40 40H160 137.6c-1.5 0-3-.1-4.5-.2-1.2.1-2.4.2-3.6.2H112c-22.1 0-40-17.9-40-40V360c0-.9 0-1.9.1-2.8V287.6H32c-18 0-32-14-32-32.1 0-9 3-17 10-24L266.4 8c7-7 15-8 22-8s15 2 21 7L564.8 231.5c8 7 12 15 11 24z"/></svg>'},
  {id:'search', name:'Rechercher',    svg:SVG.search},
  {id:'notifs', name:'Notifications', svg:SVG.bell},
  {id:'me',     name:'Profil',        svg:SVG.user}
];

function xApplyToggle(p, d){
  if (d.what === 'like') { p.liked = d.on; p.likes += d.on ? 1 : -1; }
  else { p.reposted = d.on; p.reposts += d.on ? 1 : -1; }
}
/* Le serveur ignore une demande qui suit la precedente de trop pres (anti-spam) :
   sans reponse au bout d'1,5 s on redemande, sinon l'ecran restait sur « Chargement… » */
function xLoad(view, param){
  S.x.loading = true;
  clearTimeout(S.x.retryT);
  var send = function(){
    if (view === 'thread') { try { gmod.XThread(String(param)); } catch(e){} return; }
    try { gmod.XFeed(view, param === undefined ? '' : String(param)); } catch(e){}
  };
  var tries = 0;
  var again = function(){
    if (!S.x.loading || S.app !== 'x' || tries >= 3) return;
    tries++; send();
    S.x.retryT = setTimeout(again, 1500);
  };
  send();
  S.x.retryT = setTimeout(again, 1500);
}
function ago(t){
  var d = Math.max(0, Math.floor(Date.now() / 1000 - t));
  if (d < 60) return d + ' s';
  if (d < 3600) return Math.floor(d / 60) + ' min';
  if (d < 86400) return Math.floor(d / 3600) + ' h';
  if (d < 604800) return Math.floor(d / 86400) + ' j';
  var dt = new Date(t * 1000);
  return dt.getDate() + ' ' + FR_MONTHS[dt.getMonth()].slice(0, 4);
}
/* Deux facons de prendre une photo : vue normale, ou bras tendu */
function camButtons(){
  return '<div class="actions" style="margin:.2rem 0 .8rem">'
    + '<div class="btn" data-act="app" data-id="camera">' + SVG.camera + 'Photo</div>'
    + '<div class="btn" data-act="selfie">' + SVG.user + 'Selfie</div></div>';
}
function xAvatar(url, name, cls){
  if (url) return '<div class="av ' + (cls || '') + '"><img src="' + esc(url) + '" data-ini="' + esc(initials(name)) + '" onerror="SPavErr(this)" alt=""></div>';
  return '<div class="av ' + (cls || '') + '">' + esc(initials(name)) + '</div>';
}
/* liens et mots-cles mis en avant dans le texte */
function xText(t){
  return esc(t).replace(/(^|\s)(#[\w]{1,24})/g, '$1<span style="color:var(--blue)">$2</span>')
               .replace(/(^|\s)(@[\w]{1,15})/g, '$1<span style="color:var(--blue)">$2</span>');
}
function xPostHTML(p, bThread){
  var h = '<div class="xpost" data-act="xopen" data-id="' + esc(p.id) + '">' + xAvatar(p.avatar, p.name);
  h += '<div class="body"><div class="who"><b>' + esc(p.name) + cert(p.cert) + '</b><span>@' + esc(p.handle) + ' · ' + ago(p.time) + '</span>'
     + (S.x.staff ? '<span class="more shield" data-act="xmod" data-id="' + esc(p.id) + '">' + SVG.shield + '</span>' : '')
     + (p.author === S.x.mySteam ? '<span class="more" data-act="xdelete" data-id="' + esc(p.id) + '">×</span>' : '') + '</div>';
  if (p.text) h += '<div class="txt">' + xText(p.text) + '</div>';
  if (p.photo_url) h += '<div class="img"><img data-xpost="' + esc(p.id) + '" src="' + esc(p.photo_url) + '" alt=""></div>';
  h += '<div class="xacts">'
    + '<div data-act="xreply" data-id="' + esc(p.id) + '">' + SVG.reply + (p.replies || 0) + '</div>'
    + '<div class="' + (p.reposted ? 'on rt' : '') + '" data-act="xrepost" data-id="' + esc(p.id) + '">' + SVG.rt + (p.reposts || 0) + '</div>'
    + '<div class="' + (p.liked ? 'on like' : '') + '" data-act="xlike" data-id="' + esc(p.id) + '">' + SVG.heart + (p.likes || 0) + '</div>'
    + '</div></div></div>';
  return h;
}

/* Premiere ouverture : on cree son compte */
function xSetupView(){
  var X = S.x;
  var h = '<div class="xsetup">' + xAvatar(X.setupUrl, X.setupName || S.me.name)
    + '<div class="edit" data-act="xpickavatar" style="color:var(--blue);font-size:.82rem;font-weight:600;cursor:pointer">Choisir une photo</div>'
    + (X.me ? '<p>Votre identifiant et votre nom sont visibles par tout le monde.</p></div>'
             : '<h2>Bienvenue sur X</h2><p>Choisissez un identifiant et un nom. Ils seront visibles par tout le monde.</p></div>');
  h += '<div class="list"><div class="field"><label>@</label><input id="xh" placeholder="identifiant" maxlength="15" value="' + esc(X.setupHandle || '') + '"></div>'
     + '<div class="field"><label>Nom</label><input id="xn" placeholder="Nom affiché" maxlength="24" value="' + esc(X.setupName || S.me.name) + '"></div></div>';
  h += '<div class="alerr" id="xerr" style="margin:.5rem .9rem 0;min-height:1.1rem;font-size:.76rem;font-weight:700;color:var(--red)"></div>';
  h += '<div style="height:.4rem"></div><div class="btn blue" data-act="xcreate">' + (X.me ? 'Enregistrer' : 'Créer mon compte') + '</div>';
  return h;
}

function xFeedView(){
  var X = S.x;
  var h = '<div class="xhead">' + xAvatar(X.me && X.me.url, X.me && X.me.name)
        + '<div class="logo">' + SVG.xlogo + '</div><div style="width:2.2rem"></div></div>';
  h += '<div class="xtabs"><div class="' + (X.view === 'home' ? 'on' : '') + '" data-act="xview" data-v="home">Tout</div>'
     + '<div class="' + (X.view === 'following' ? 'on' : '') + '" data-act="xview" data-v="following">Suivi(e)s</div></div>';
  if (X.loading && !X.list.length) h += '<div class="empty">Chargement…</div>';
  else if (!X.list.length) h += '<div class="empty">' + SVG.xlogo + (X.view === 'following' ? 'Suivez des comptes pour voir leurs publications.' : 'Aucune publication pour le moment.') + '</div>';
  else for (var i = 0; i < X.list.length; i++) h += xPostHTML(X.list[i]);
  return h;
}

function xSearchView(){
  var X = S.x;
  var h = '<div class="search">' + SVG.search + '<input id="xq" placeholder="Rechercher sur X" maxlength="40" value="' + esc(X.query || '') + '"></div>';
  if (X.query) {
    if (!X.list.length) h += '<div class="empty">Aucun résultat pour « ' + esc(X.query) + ' »</div>';
    else for (var i = 0; i < X.list.length; i++) h += xPostHTML(X.list[i]);
    return h;
  }
  h += '<div class="sec">Tendances</div>';
  if (!X.trends.length) h += '<div class="empty">Pas encore de tendance.</div>';
  else for (var j = 0; j < X.trends.length; j++) {
    h += '<div class="xtrend" data-act="xtrend" data-t="' + esc(X.trends[j].tag) + '"><b>#' + esc(X.trends[j].tag) + '</b><span>' + X.trends[j].n + ' publication' + (X.trends[j].n > 1 ? 's' : '') + '</span></div>';
  }
  return h;
}

function xNotifsView(){
  var X = S.x;
  if (!X.notifs.length) return '<div class="empty">' + SVG.bell + 'Aucune notification</div>';
  var tLabel = {like:'a aimé votre publication', repost:'a reposté votre publication', reply:'a répondu à votre publication', follow:'a commencé à vous suivre'};
  var tIcon = {like:'<span style="color:#f91880">' + SVG.heart + '</span>', repost:'<span style="color:#00ba7c">' + SVG.rt + '</span>',
               reply:'<span style="color:var(--blue)">' + SVG.reply + '</span>', follow:'<span style="color:var(--blue)">' + SVG.userPlus + '</span>'};
  var h = '';
  for (var i = 0; i < X.notifs.length; i++) {
    var n = X.notifs[i];
    h += '<div class="xnotif" data-act="xopen" data-id="' + esc(n.post) + '"><div class="ic">' + (tIcon[n.kind] || '') + '</div>'
      + '<div class="t">' + xAvatar(n.avatar, n.name, '') + '<b>' + esc(n.name) + '</b> ' + (tLabel[n.kind] || '')
      + (n.text ? '<span>' + esc(n.text) + '</span>' : '') + '</div></div>';
  }
  return h;
}

function xProfileView(){
  var X = S.x;
  var bMe = !X.target || X.target === X.mySteam;
  var tUser = bMe ? X.me : (X.list[0] || null);
  var sName = bMe ? (X.me && X.me.name) : (tUser && tUser.name) || '?';
  var sHandle = bMe ? (X.me && X.me.handle) : (tUser && tUser.handle) || '?';
  var sUrl = bMe ? (X.me && X.me.url) : (tUser && tUser.avatar) || '';

  var bCert = bMe ? !!X.cert : !!(X.list[0] && X.list[0].cert);
  var h = '<div class="xprofhead">' + xAvatar(sUrl, sName)
    + '<h2>' + esc(sName) + cert(bCert) + '</h2><div class="at">@' + esc(sHandle) + '</div>';
  if (bMe) h += '<div class="btn following" data-act="xedit">Modifier le profil</div>';
  else h += '<div class="btn ' + (X.followed ? 'following' : '') + '" data-act="xfollow" data-s="' + esc(X.target) + '">' + (X.followed ? 'Abonné' : 'Suivre') + '</div>';
  h += '</div>';

  if (!X.list.length) h += '<div class="empty">Aucune publication</div>';
  else for (var i = 0; i < X.list.length; i++) h += xPostHTML(X.list[i]);
  return h;
}

function xThreadView(){
  var X = S.x;
  if (!X.thread) return '<div class="empty">Chargement…</div>';
  var h = xPostHTML(X.thread.post, true);
  h += '<div class="sec">Réponses</div>';
  if (!X.thread.list.length) h += '<div class="empty">Aucune réponse</div>';
  else for (var i = 0; i < X.thread.list.length; i++) h += xPostHTML(X.thread.list[i]);
  return h;
}

function xComposeView(){
  var X = S.x;
  var iReply = (S.sub && S.sub.param) || 0;
  var h = '';
  if (iReply > 0 && X.thread) h += '<div class="note" style="margin:0 .2rem .4rem">En réponse à @' + esc(X.thread.post.handle) + '</div>';
  h += '<div class="xcomp">' + xAvatar(X.me && X.me.url, X.me && X.me.name)
     + '<textarea id="xtext" placeholder="Quoi de neuf ?" maxlength="280">' + esc(X.draft || '') + '</textarea></div>';
  if (X.pickPhoto) {
    var ph = photoById(X.pickPhoto);
    if (ph) h += '<div class="xprev"><img src="' + esc(ph.url) + '" alt=""><div class="rm" data-act="xrmphoto">×</div></div>';
  }
  h += '<div class="xbottom"><div class="pick" data-act="xpickphoto">' + SVG.images + 'Photo</div><div class="count" id="xcount">280</div></div>';
  h += '<div style="height:.6rem"></div><div class="btn blue" data-act="xsend" data-r="' + iReply + '">Publier</div>';
  return h;
}

function xPickView(){
  loadPhotos(!S.photos.length);
  var h = '<div class="note" style="margin:0 .2rem .8rem">Choisissez une photo à joindre.</div><div class="pickgrid">';
  for (var i = 0; i < S.photos.length; i++) {
    h += '<div class="ph" data-act="xphoto" data-id="' + esc(S.photos[i].id) + '"><img' + imgAttrs(S.photos[i].id, S.photos[i].url, S.photos[i].remote) + ' alt=""></div>';
  }
  h += '</div>';
  if (!S.photos.length) h += '<div class="empty">' + SVG.images + (S.photosLoading ? 'Chargement…' : 'Aucune photo.') + '</div>';
  return h;
}

APPS.x = function(a){
  var X = S.x;
  X.mySteam = X.mySteam || null;

  /* pas encore de compte : ecran de creation */
  if (!X.me) {
    if (!X.loading && !X.asked) { X.asked = true; xLoad('home'); }
    head('X', {small:true});
    body(xSetupView());
    setTabs(null);
    var xh = $('xh'); if (xh) xh.oninput = function(){ X.setupHandle = xh.value.toLowerCase().replace(/[^a-z0-9_]/g, ''); if (xh.value !== X.setupHandle) xh.value = X.setupHandle; };
    var xn = $('xn'); if (xn) xn.oninput = function(){ X.setupName = xn.value; };
    return;
  }

  if (S.sub && S.sub.name === 'xcompose') {
    head(S.sub.param > 0 ? 'Répondre' : 'Publier', {small:true, backLabel:'Annuler'});
    body(xComposeView());
    setTabs(null);
    var t = $('xtext');
    if (t) { t.focus(); t.oninput = function(){ X.draft = t.value; var c = $('xcount'); if (c) { c.textContent = 280 - t.value.length; c.className = 'count' + (t.value.length > 280 ? ' bad' : ''); } }; }
    return;
  }
  if (S.sub && S.sub.name === 'xpick') { head('Photo', {backLabel:'Retour'}); body(xPickView()); setTabs(null); return; }
  if (S.sub && S.sub.name === 'xavatar') {
    head('Photo de profil', {backLabel:'Retour'});
    loadPhotos(!S.photos.length);
    var ha = '<div class="pickgrid">';
    for (var ai = 0; ai < S.photos.length; ai++) ha += '<div class="ph" data-act="xavatarpick" data-id="' + esc(S.photos[ai].id) + '"><img' + imgAttrs(S.photos[ai].id, S.photos[ai].url, S.photos[ai].remote) + ' alt=""></div>';
    ha += '</div>';
    if (!S.photos.length) ha += '<div class="empty">' + SVG.images + 'Aucune photo.</div>';
    body(ha); setTabs(null); return;
  }
  if (S.sub && S.sub.name === 'xthread') { head('Publication', {small:true, backLabel:'Retour'}); body(xThreadView()); setTabs(null); return; }
  if (S.sub && S.sub.name === 'xedit') {
    head('Mon profil', {backLabel:'Retour'});
    X.setupHandle = X.setupHandle || X.me.handle; X.setupName = X.setupName || X.me.name; X.setupUrl = X.setupUrl || X.me.url;
    body(xSetupView());
    setTabs(null);
    var eh = $('xh'); if (eh) eh.oninput = function(){ X.setupHandle = eh.value.toLowerCase().replace(/[^a-z0-9_]/g, ''); if (eh.value !== X.setupHandle) eh.value = X.setupHandle; };
    var en = $('xn'); if (en) en.oninput = function(){ X.setupName = en.value; };
    return;
  }

  var view = X.view;
  head('', {backLabel:'Accueil'});
  if (view === 'search') body(xSearchView());
  else if (view === 'notifs') { head('Notifications', {small:true, backLabel:'Accueil'}); body(xNotifsView()); }
  else if (view === 'me') { head('Profil', {small:true, backLabel:'Accueil'}); body(xProfileView()); }
  else body(xFeedView());

  XT[2].badge = S.badges.x > 0 ? (S.badges.x > 9 ? '9+' : String(S.badges.x)) : '';
  setTabs(XT, (view === 'following') ? 'home' : view);

  if (view === 'home' || view === 'following') {
    var b = $('abody');
    if (b && !document.querySelector('.xfab')) {
      var fab = document.createElement('div');
      fab.className = 'xfab'; fab.setAttribute('data-act', 'xnew');
      fab.innerHTML = SVG.plusBig;
      $('app').appendChild(fab);
    }
  }
  var q = $('xq');
  if (q) q.onkeydown = function(e){ if (e.keyCode === 13 || e.key === 'Enter') { X.query = q.value; xLoad('search', q.value); } };
};

/* ---- Marley ----
   Une salle, un husky au milieu, une barre d'actions claire en bas.
   Les jauges descendent côté serveur ; ici on n'affiche et on n'anime.
   L'écran est construit UNE fois, puis retouché sur place : jamais de fondu
   ni de remontée pendant qu'on s'occupe du chien. */

function mkLoad(){ setTimeout(function(){ try { gmod.Marley(); } catch(e){} }, 0); }

function mkWatch(bOn){
  clearInterval(S.mk.timer); S.mk.timer = null;
  clearInterval(S.mk.tick); S.mk.tick = null;
  clearTimeout(S.mk.idleT); S.mk.idleT = null;
  clearTimeout(S.mk.exprT); S.mk.exprT = null;
  clearTimeout(S.mk.sayT); S.mk.sayT = null;
  if (!bOn) return;
  /* relecture silencieuse des chiffres : rien ne bouge à l'écran sauf les jauges */
  S.mk.timer = setInterval(function(){
    if (S.app !== 'marley' || S.locked || !S.open) { mkWatch(false); return; }
    mkLoad();
  }, 60000);
  /* les délais d'attente descendent tout seuls */
  S.mk.tick = setInterval(function(){
    var d = S.mk.data && S.mk.data.dog; if (!d) return;
    if (d.kennel > 0) { d.kennel--; if (d.kennel === 0) mkPatch(); }
    if (d.grace > 0) { d.grace--; if (d.grace === 0) mkPatch(); }
  }, 1000);
  mkIdleNext();
}

function mkS(sec){ return sec >= 60 ? Math.ceil(sec / 60) + ' min' : sec + ' s'; }
function mkLeft(sec){
  sec = Math.max(0, Math.floor(sec || 0));
  var d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60);
  if (d > 0) return d + ' j' + (h > 0 ? ' ' + h + ' h' : '');
  if (h > 0) return h + ' h' + (m > 0 ? ' ' + m + ' min' : '');
  return Math.max(1, m) + ' min';
}

function mkMood(d){
  if (!d) return 'puppy';
  if (d.kennel > 0) return 'kennel';
  if (d.health < 35) return 'sick';
  if (d.food < 20) return 'hungry';
  if (d.happy < 25) return 'sad';
  if (d.happy > 70 && d.food > 50) return 'happy';
  return 'ok';
}
var MK_SAY = {
  puppy:  'Il vous regarde avec de grands yeux.',
  happy:  'Il remue la queue, tout va bien.',
  ok:     'Il somnole tranquillement.',
  sad:    'Il s\'ennuie, jouez un peu avec lui.',
  hungry: 'Il tourne autour de sa gamelle vide.',
  sick:   'Il est faible et tremble. Nourrissez-le vite.',
  kennel: 'Il est au chenil, entre de bonnes mains.'
};

/* ---------- les chiens ----------
   Cinq races, une seule fonction de dessin : chaque race apporte ses couleurs,
   ses oreilles (dressées ou tombantes), sa queue, son masque et sa tête
   (collerette, poil ras ou nuage de poils). Le reste — expressions, yeux,
   gueule, animations — est commun.
   Dessin en couches : queue, corps assis, collier, tête. Des dégradés donnent
   le volume, sans aucun filtre (coûteux dans le CEF du jeu).
   mood : humeur au repos. expr : expression passagère
   (pet, eat, yawn, look, happy, sniff).
   Mouvements déclenchés par mkMove() : corps entier `mkm_*` (pivot sur les
   pattes, 100 198), tête seule `mkh_*` (pivot sur le cou, 100 140), ombre
   au sol `mks_*`. Toutes les rotations SMIL portent leur centre : aucun
   transform-origin à négocier avec le CEF. */
var MK_BREEDS = {
  husky: { name:'Husky', desc:'Noir et blanc, yeux bruns. Bavard, joueur, infatigable.',
    coat:['#56607a','#303748','#1b1f29'], light:['#fff','#f7f5f0','#e2ddd3'], muzzle:['#fff','#fbfaf7','#ebe7df'],
    legs:['#e3ded4','#fff','#f6f4ef','#d9d3c8'], ear:['#ef9aab','#ffd3dc'], tuft:'#f4f1ea',
    iris:['#f3b866','#b96c26','#4b2408'], collar:['#ff6e76','#cf2f3e'],
    head:'ruff', face:'husky', ears:'up', earSize:[1, 1], tail:'sickle', brow:'spot', browFill:'#f4f1ea', eye:1 },
  shiba: { name:'Shiba', desc:'Roux, masque crème. Fier et têtu, mais fidèle à la vie.',
    coat:['#f3a650','#d8792a','#a4521a'], light:['#fffaf2','#fbeedc','#ead5b8'], muzzle:['#fffaf2','#fbf1e2','#ecdcc4'],
    legs:['#ecd9bd','#fffaf2','#f8ecda','#e0c9a5'], ear:['#f3c29a','#fde6cf'], tuft:'#fbeedc',
    iris:['#9a5c28','#4f2810','#1d0c03'], collar:['#43d6c6','#169488'],
    head:'ruff', face:'urajiro', ears:'up', earSize:[.96, .74], tail:'curl', brow:'spot', browFill:'#fbeedc', browSize:[5.6, 3.8], eye:.86 },
  labrador: { name:'Labrador', desc:'Pelage sable, oreilles tombantes. Doux, gourmand, ami de tous.',
    coat:['#f5d08e','#dba65a','#b27a34'], light:['#fbeccb','#f3dba8','#dfbd80'], muzzle:['#fdf0d4','#f4dfb2','#e1c186'],
    legs:['#d4a862','#f5dcaa','#ebcb8f','#c3944f'], ear:['#f0c98a','#f7ddb0'], mask:['#dfa555','#bf8338','#94601f'],
    iris:['#c07f3c','#74441c','#2c1506'], collar:['#5aa9ff','#2a6fd6'],
    head:'smooth', face:'plain', ears:'flop', tail:'otter', brow:'arc', browFill:'rgba(150,95,35,.5)', eye:1 },
  samoyede: { name:'Samoyède', desc:'Tout blanc et son fameux sourire. Une boule de poils câline.',
    coat:['#fff','#f4f5f9','#d8dbe6'], light:['#fff','#fbfbfd','#e8eaf1'], muzzle:['#fff','#fcfcfd','#eceef4'],
    legs:['#e1e3eb','#fff','#f7f8fb','#d7dae4'], ear:['#f1b3bf','#ffe0e6'], tuft:'#fff',
    iris:['#7a4520','#3a1c08','#140702'], collar:['#ff94c9','#df569c'],
    head:'fluffy', face:'none', ears:'up', earSize:[.86, .7], outline:'rgba(140,150,180,.45)', tail:'plume', brow:'arc', browFill:'rgba(150,158,182,.55)', eye:.9, smile:true, fluff:true },
  malinois: { name:'Malinois', desc:'Fauve au masque noir. Vif, loyal, toujours prêt.',
    coat:['#e6ad63','#c4823a','#8f5521'], light:['#f2cd95','#e4b476','#c99350'], muzzle:['#f2cd95','#e4b476','#c99350'],
    legs:['#c28544','#eec28a','#e0af6d','#b27637'], ear:['#6e4b35','#a2765a'], tuft:'#7b5a44', mask:['#4d433b','#2b2521','#141110'],
    iris:['#f5bd4c','#bb7a20','#5a3208'], collar:['#ffa94d','#e0781d'],
    head:'wedge', snout:.84, face:'mask', ears:'up', earSize:[1.06, 1.12], earDark:true, tail:'long', brow:'arc', browFill:'rgba(70,40,15,.45)', eye:.94, lip:'#7a6555', dots:'#6f5e50', blush:.55 }
};
var MK_BREED_ORDER = ['husky', 'shiba', 'labrador', 'samoyede', 'malinois'];
function mkBreed(id){ return MK_BREEDS[id] || MK_BREEDS.husky; }

/* contours de tête (servent aussi de masque au motif du visage) */
var MK_HEADS = {
  /* collerette de poils sur les joues */
  ruff: 'M100 30 C128 30 150 43 158 64 C163 77 164 90 162 102 Q168 103 169 107 Q167 110 163 111 Q169 114 167 119 Q164 121 160 121 Q163 126 160 129 Q156 131 151 129 C140 140 121 145 100 145 C79 145 60 140 49 129 Q44 131 40 129 Q37 126 40 121 Q36 121 33 119 Q31 114 37 111 Q33 110 31 107 Q32 103 38 102 C36 90 37 77 42 64 C50 43 72 30 100 30 Z',
  /* poil ras, bajoues douces */
  smooth: 'M100 31 C128 31 150 44 157 65 C162 79 163 94 160 108 C156 126 134 145 100 145 C66 145 44 126 40 108 C37 94 38 79 43 65 C50 44 72 31 100 31 Z',
  /* berger : front large, mâchoire plus fine */
  wedge: 'M100 31 C127 31 148 43 155 63 C160 77 160 92 155 105 C148 123 129 141 100 143 C71 141 52 123 45 105 C40 92 40 77 45 63 C52 43 73 31 100 31 Z',
  /* nuage de poils du samoyède */
  fluffy: 'M100 28 C130 28 152 42 160 62 C166 76 167 90 165 100 Q175 100 175 107 Q173 112 168 113 Q177 118 173 124 Q169 127 164 127 Q168 133 163 137 Q158 140 152 137 Q148 144 140 142 C128 150 114 152 100 152 C86 152 72 150 60 142 Q52 144 48 137 Q42 140 37 137 Q32 133 36 127 Q31 127 27 124 Q23 118 32 113 Q27 112 25 107 Q25 100 35 100 C33 90 34 76 40 62 C48 42 70 28 100 28 Z'
};

function mkDog(breed, mood, expr){
  expr = expr || '';
  var B = mkBreed(breed);
  var dead = (mood === 'dead'), sick = (mood === 'sick');
  var low = (mood === 'sad' || mood === 'hungry' || sick) && expr !== 'pet' && expr !== 'happy';
  var joy = !dead && !low && (mood === 'happy' || mood === 'puppy' || mood === 'kennel' || expr === 'happy' || expr === 'pet');
  var INK = '#1b1d25', LIP = B.lip || INK;
  var HEADP = MK_HEADS[B.head] || MK_HEADS.ruff;
  var DARK = B.earDark ? 'url(#mkgK)' : 'url(#mkgD)';
  /* un liseré discret pour un chien blanc sur un fond clair */
  var OL = B.outline ? ' stroke="' + B.outline + '" stroke-width="1.2"' : '';

  function A(type, values, dur, more){
    if (!dur) return '';
    return '<animateTransform attributeName="transform" type="' + type + '" values="' + values + '" dur="' + dur + 's" repeatCount="indefinite"' + (more || '') + '/>';
  }
  function once(id, type, values, dur, keys){
    return '<animateTransform id="' + id + '" attributeName="transform" type="' + type + '" values="' + values + '"'
      + (keys ? ' keyTimes="' + keys + '"' : '') + ' dur="' + dur + 's" begin="indefinite"/>';
  }
  /* une rotation autour de (x y) pour chaque angle de la liste */
  function rot(list, x, y){ return list.map(function(a){ return a + ' ' + x + ' ' + y; }).join(';'); }
  /* le côté droit est le gauche vu dans un miroir */
  function mirror(s){ return '<g transform="translate(200 0) scale(-1 1)">' + s + '</g>'; }
  function both(fn){ return fn() + mirror(fn()); }
  function grad(tag, id, cols, offs, attrs){
    var h = '<' + tag + ' id="' + id + '"' + attrs + '>';
    for (var i = 0; i < cols.length; i++) h += '<stop offset="' + offs[i] + '" stop-color="' + cols[i] + '"/>';
    return h + '</' + tag + '>';
  }

  var defs = '<defs>'
    + grad('radialGradient', 'mkgD', B.coat, [0, .55, 1], ' cx=".38" cy=".26" r=".9"')
    + grad('radialGradient', 'mkgW', B.light, [0, .62, 1], ' cx=".45" cy=".3" r=".9"')
    + grad('radialGradient', 'mkgM', B.muzzle, [0, .7, 1], ' cx=".5" cy=".35" r=".75"')
    + grad('linearGradient', 'mkgL', B.legs, [0, .35, .75, 1], ' x1="0" y1="0" x2="1" y2="0"')
    + grad('linearGradient', 'mkgE', B.ear, [0, 1], ' x1="0" y1="1" x2="0" y2="0"')
    + grad('radialGradient', 'mkgI', B.iris, [0, .46, 1], ' cx=".5" cy=".64" r=".62"')
    + grad('linearGradient', 'mkgC', B.collar, [0, 1], ' x1="0" y1="0" x2="0" y2="1"')
    + (B.mask ? grad('radialGradient', 'mkgK', B.mask, [0, .55, 1], ' cx=".42" cy=".3" r=".9"') : '')
    + '<linearGradient id="mkgN" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4d5465"/><stop offset="1" stop-color="#111318"/></linearGradient>'
    + '<radialGradient id="mkgG" cx=".34" cy=".3" r=".8"><stop offset="0" stop-color="#fff3c2"/><stop offset=".5" stop-color="#f4c542"/><stop offset="1" stop-color="#c38a10"/></radialGradient>'
    + '<radialGradient id="mkgS"><stop offset="0" stop-color="#fff" stop-opacity=".13"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'
    + '<clipPath id="mkclip"><path d="' + HEADP + '"/></clipPath>'
    + '</defs>';

  /* ---- queue ---- */
  var wag = dead ? 0 : (joy ? 0.42 : (low ? 2.6 : 1.2));
  var wagA = joy ? 20 : (low ? 5 : 12);
  var tailArt;
  if (B.tail === 'curl') {          /* shiba : enroulée sur le dos, dessous crème */
    wagA = Math.round(wagA * 0.5);
    tailArt = '<path d="M134 186 C157 187 174 173 175 156 C176 141 165 131 153 133 C143 135 141 147 149 151" fill="none" stroke="url(#mkgD)" stroke-width="16" stroke-linecap="round"/>'
      + '<path d="M150.5 148 C146.5 146 146 139 153 137.5 C160 136.5 166 141 166.5 149" fill="none" stroke="' + B.light[1] + '" stroke-width="5" stroke-linecap="round"/>';
  } else if (B.tail === 'plume') {  /* samoyède : un panache de poils sur le dos */
    wagA = Math.round(wagA * 0.5);
    tailArt = '<circle cx="146" cy="162" r="15" fill="url(#mkgW)"' + OL + '/><circle cx="160" cy="151" r="14" fill="url(#mkgW)"' + OL + '/>'
      + '<circle cx="168" cy="137" r="12" fill="url(#mkgW)"' + OL + '/><circle cx="163" cy="124" r="10.5" fill="url(#mkgW)"' + OL + '/>'
      + '<circle cx="151" cy="121" r="9.5" fill="url(#mkgW)"' + OL + '/><circle cx="143" cy="130" r="8.5" fill="url(#mkgW)"' + OL + '/>';
  } else if (B.tail === 'otter') {  /* labrador : épaisse, en loutre */
    tailArt = '<path d="M134 186 C150 190 168 186 181 172 C185 167 187 162 185 160 C181 159 177 164 171 168 C160 176 148 179 134 178 Z" fill="url(#mkgD)"/>';
  } else if (B.tail === 'long') {   /* malinois : longue et basse, bout noir */
    tailArt = '<path d="M134 186 C148 194 164 199 180 198 C189 197 194 192 192 187 C184 190 170 189 156 184 C148 181 141 179 134 178 Z" fill="url(#mkgD)"/>'
      + '<path d="M179 198 C188.5 197 194 192 192 187 C188 188.5 183.5 189.5 178 189.5 Z" fill="url(#mkgK)"/>';
  } else {                          /* husky : en faucille, touffue, bout blanc */
    tailArt = '<path d="M132 192 C148 197 165 195 177 187 Q184 187.5 184 182 C189 175 192 167 193 159 Q198.5 156 194.5 150.5 C195 140 192 128 186 119 Q189.5 113 183 112 C178 107 172 105 167 106 C163 107 160 109 160 112 C170 120 177 136 174 152 C171 167 157 177 138 178 Z" fill="url(#mkgD)"/>'
      + '<path d="M138 178 C157 177 171 167 174 152 C176 142 175 132 171 124 C177 130 181 142 180 155 C178 170 164 183 142 185 Z" fill="url(#mkgW)"/>'
      + '<path d="M160 112 C160 106 168 103 175 106 C180 108 183 112 184 117 C177 115 170 116 165 118 C162 116 160 114 160 112 Z" fill="' + B.light[1] + '"/>';
  }
  var tail = (dead || sick)
    ? '<g transform="rotate(16 134 190)">' + tailArt + '</g>'
    : '<g>' + tailArt + A('rotate', rot([-wagA, wagA, -wagA], 134, 190), wag) + '</g>';

  /* ---- corps assis ---- */
  var haunch = '<ellipse cx="60" cy="182" rx="22" ry="18" fill="url(#mkgD)"' + OL + '/>'
    + '<ellipse cx="140" cy="182" rx="22" ry="18" fill="url(#mkgD)"' + OL + '/>'
    + '<path d="M43 175 Q54 164 70 167 M157 175 Q146 164 130 167" fill="none" stroke="rgba(255,255,255,.1)" stroke-width="3" stroke-linecap="round"/>';
  var torso = '<path d="M62 196 C54 176 58 152 72 140 C80 134 90 131 100 131 C110 131 120 134 128 140 C142 152 146 176 138 196 Z" fill="url(#mkgD)"' + OL + '/>';
  var legs = both(function(){ return '<path d="M79.5 166 C79 175 78.3 182 77.8 188 C74.6 191.5 73.2 196 74.8 199.6 C76.6 203.4 82.5 204.2 87.5 204.2 C92.5 204.2 97.8 203.4 98.6 199.2 C99.3 195.4 98 191 96.6 187.8 C96.2 181 95.9 174 95.7 166 Z" fill="url(#mkgL)"/>'
    + '<path d="M82 198.5 L82.3 203 M87.8 199 L87.8 203.6 M93.4 198.5 L93.2 203" stroke="rgba(90,70,50,.22)" stroke-width="1.3" stroke-linecap="round"/>'; });
  var bib = '<path d="M100 134 C117 134 127 148 128.5 162 C129 170 126.5 176.5 122 180 Q118.5 185.5 112.5 181.5 Q106.5 187.5 100 182.5 Q93.5 187.5 87.5 181.5 Q81.5 185.5 78 180 C73.5 176.5 71 170 71.5 162 C73 148 83 134 100 134 Z" fill="url(#mkgW)"/>';
  /* samoyède : une collerette de poils sous la tête */
  var fluff = '';
  if (B.fluff) for (var fx = 66; fx <= 134; fx += 11.3) fluff += '<circle cx="' + fx.toFixed(1) + '" cy="' + (143 + Math.abs(fx - 100) * 0.12).toFixed(1) + '" r="10" fill="url(#mkgW)"/>';
  var brea = dead ? 0 : (joy ? 1.8 : (low ? 4.2 : 3.0));
  var feet = both(function(){ return '<ellipse cx="46" cy="197" rx="15.5" ry="7.8" fill="url(#mkgW)"' + OL + '/>'
    + '<path d="M40 199.5 L40.5 203.5 M46.5 200 L46.5 204.3" stroke="rgba(90,70,50,.22)" stroke-width="1.3" stroke-linecap="round"/>'; });
  var body = haunch + feet
    + '<g transform="translate(100 196)"><g>' + A('scale', '1 1;1.02 1.03;1 1', brea) + '<g transform="translate(-100 -196)">' + torso + legs + bib + fluff + '</g></g></g>';

  /* ---- collier et médaille qui se balance ---- */
  var collar = '<path d="M67 133 Q100 152 133 133 L134 141 Q100 161 66 141 Z" fill="url(#mkgC)"/>'
    + '<path d="M69 135.5 Q100 152.5 131 135.5" fill="none" stroke="rgba(255,255,255,.35)" stroke-width="1.3"/>'
    + '<g>' + A('rotate', rot([-7, 7, -7], 100, 151), joy ? 1.1 : 2.4)
    + '<circle cx="100" cy="152.5" r="2.2" fill="none" stroke="#c38a10" stroke-width="1.3"/>'
    + '<circle cx="100" cy="159" r="6.2" fill="url(#mkgG)" stroke="#b27c0c" stroke-width=".8"/>'
    + '<path d="M100 162 C97 160 95.5 158.6 95.5 157.2 C95.5 155.4 97.8 154.8 100 156.6 C102.2 154.8 104.5 155.4 104.5 157.2 C104.5 158.6 103 160 100 162 Z" fill="#c9900f" opacity=".75"/>'
    + '</g>';

  /* ---- oreilles (dessinées à gauche, la droite est le miroir) ---- */
  var ears = '', flops = '';
  if (B.ears === 'flop') {
    /* tombantes : devant la tête, elles pendent et se balancent */
    var fRest = dead ? 16 : (low ? 9 : (expr === 'pet' ? 14 : (joy ? -3 : 0)));
    var flopArt = '<path d="M60 42 C46 40 33 50 30 68 C27 86 29 102 35 111 C39 118 48 117 52 108 C57 95 61 78 64 58 C65 50 64 44 60 42 Z" fill="url(#mkgK)"/>'
      + '<path d="M58 50 C50 52 42 62 40 76" fill="none" stroke="rgba(255,255,255,.14)" stroke-width="3" stroke-linecap="round"/>';
    var flop = function(dur){
      return '<g transform="rotate(' + fRest + ' 60 46)">'
        + (dead ? '' : '<animateTransform attributeName="transform" type="rotate" values="' + rot([fRest, fRest, fRest + 5, fRest], 60, 46) + '" keyTimes="0;.86;.93;1" dur="' + dur + 's" repeatCount="indefinite"/>')
        + flopArt + '</g>';
    };
    flops = flop(5.2) + mirror(flop(6.6));
  } else {
    var earRest = dead ? -42 : (low ? -30 : (expr === 'pet' ? -22 : (joy ? -2 : -6)));
    var es = B.earSize || [1, 1];
    var earArt = '<g transform="translate(68 52) scale(' + es[0] + ' ' + es[1] + ') translate(-68 -52)">'
      + '<path d="M47 70 C41 48 40 26 46 10 C48 5 53 4 57 8 C69 19 81 32 90 46 Z" fill="' + DARK + '"' + OL + '/>'
      + '<path d="M54 60 C50 44 49 28 53 16 C62 26 71 36 79 47 Z" fill="url(#mkgE)"/>'
      + '<path d="M54 61 L56.5 52 L60 57 L62 48 L66 55 L69 47 L72 54 L77 49 L79 58 Z" fill="' + B.tuft + '"/></g>';
    var ear = function(dur){
      if (dead) return '<g transform="rotate(' + earRest + ' 68 52)">' + earArt + '</g>';
      return '<g transform="rotate(' + earRest + ' 68 52)">'
        + '<animateTransform attributeName="transform" type="rotate" values="' + rot([earRest, earRest, earRest - 9, earRest], 68, 52) + '" keyTimes="0;.86;.93;1" dur="' + dur + 's" repeatCount="indefinite"/>'
        + earArt + '</g>';
    };
    ears = ear(5.2) + mirror(ear(6.6));
  }

  /* ---- motif du visage, découpé dans la tête ---- */
  var pattern = '';
  if (B.face === 'husky')        /* calotte sombre, pointe entre les yeux, visage blanc */
    pattern = '<path d="M100 79 C95 71 86 66 75 67 C63 68 54 77 51 89 C49 98 46 106 40 112 L28 118 L28 160 L172 160 L172 118 L160 112 C154 106 151 98 149 89 C146 77 137 68 125 67 C114 66 105 71 100 79 Z" fill="url(#mkgW)"/>';
  else if (B.face === 'urajiro') /* shiba : joues et gorge crème */
    pattern = '<path d="M26 101 C40 99 52 105 62 108 C72 110 82 104 92 100 L100 97 L108 100 C118 104 128 110 138 108 C148 105 160 99 174 101 L174 170 L26 170 Z" fill="url(#mkgW)"/>';
  else if (B.face === 'mask')    /* malinois : masque noir autour des yeux et du museau */
    pattern = '<path d="M100 81 C95 81 89 77.5 81 78.5 C71 79.5 64.5 85 65 93 C65.5 100 70.5 104.5 74 110 C78 117 81 136 100 139 C119 136 122 117 126 110 C129.5 104.5 134.5 100 135 93 C135.5 85 129 79.5 119 78.5 C111 77.5 105 81 100 81 Z" fill="url(#mkgK)"/>';
  var mask = '<g clip-path="url(#mkclip)">' + pattern
    + '<ellipse cx="90" cy="47" rx="34" ry="16" fill="url(#mkgS)"/></g>';

  /* sourcils : leur pente fait tout le regard */
  var browRot = dead ? 0 : (low ? -22 : (joy ? -3 : -8));
  var browY = low ? -1.5 : (joy ? -2.5 : 0);
  var bs = B.browSize || [7.6, 4.2];
  var brows = both(function(){
    if (B.brow === 'arc') return '<path d="M72.5 ' + (66 + browY) + ' Q80 ' + (61 + browY) + ' 87.5 ' + (65 + browY) + '" fill="none" stroke="' + B.browFill + '" stroke-width="2.8" stroke-linecap="round" transform="rotate(' + browRot + ' 80 ' + (64 + browY) + ')"/>';
    return '<ellipse cx="80" cy="' + (57 + browY) + '" rx="' + bs[0] + '" ry="' + bs[1] + '" fill="' + B.browFill + '" transform="rotate(' + browRot + ' 80 ' + (57 + browY) + ')"/>';
  });

  /* ---- yeux ----
     f = 1 pour l'oeil gauche, -1 pour le droit (dessiné dans le miroir) :
     les deux pupilles regardent du MÊME côté et le reflet vient du même endroit */
  function eye(f){
    var cx = 78, cy = 90;
    if (dead) return '<path d="M71 83 L85 97 M85 83 L71 97" stroke="' + INK + '" stroke-width="4" stroke-linecap="round"/>';
    if (expr === 'pet') return '<path d="M67.5 93 Q78 81 88.5 93" fill="none" stroke="' + INK + '" stroke-width="3.8" stroke-linecap="round"/>';
    if (expr === 'yawn') return '<path d="M68.5 89 Q78 95 87.5 89" fill="none" stroke="' + INK + '" stroke-width="3.6" stroke-linecap="round"/>';
    var ry = low ? 11.6 : 11, pr = low ? 6.6 : (joy ? 5.3 : 5.8);
    var dx = (expr === 'eat' ? -2.4 : 0) * f, dy = (mood === 'hungry' && expr === '') ? 2.6 : (expr === 'sniff' || expr === 'eat' ? 2.4 : 0);
    /* le regard suit la tête (mkh_look) : gauche, puis droite */
    var look = expr === 'look' ? '<animateTransform attributeName="transform" type="translate" values="0 0;' + (-3.6 * f) + ' 0;' + (-3.6 * f) + ' 0;' + (3.6 * f) + ' 0;' + (3.6 * f) + ' 0;0 0" keyTimes="0;.2;.45;.6;.85;1" dur="2s" fill="freeze"/>' : '';
    var shine = expr === 'happy' ? 3.6 : 3.1;
    return '<g transform="translate(' + cx + ' ' + cy + ') scale(' + (B.eye || 1) + ')"><g>'
      + '<animateTransform attributeName="transform" type="scale" values="1 1;1 1;1 .08;1 1" keyTimes="0;.93;.965;1" dur="4.6s" repeatCount="indefinite"/>'
      + '<ellipse rx="12.6" ry="' + (ry + 1.4) + '" fill="' + INK + '"/>'
      + '<ellipse rx="11" ry="' + ry + '" fill="url(#mkgI)"/>'
      + '<path d="M-11 -1.5 Q0 -13 11 -1.5 Q0 -8 -11 -1.5 Z" fill="rgba(0,0,0,.28)"/>'
      + '<g>' + look
      + '<circle cx="' + dx + '" cy="' + dy + '" r="' + pr + '" fill="#130b05"/>'
      + '<circle cx="' + (dx + 3.8 * f) + '" cy="' + (dy - 4.3) + '" r="' + shine + '" fill="#fff"/>'
      + '<circle cx="' + (dx - 3.7 * f) + '" cy="' + (dy + 3.9) + '" r="1.35" fill="#fff" opacity=".85"/>'
      + '</g>'
      + (low && !sick ? '<path d="M-8.5 6.5 Q0 11.5 8.5 6.5" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="1.6" stroke-linecap="round"/>' : '')
      + (sick ? '<path d="M-13.4 -0.5 Q0 -5 13.4 -0.5 A13.4 14.2 0 0 0 -13.4 -0.5 Z" fill="' + (B.face === 'mask' ? '#2b2521' : (B.face === 'husky' ? B.light[0] : B.coat[1])) + '"/><path d="M-12.6 -0.8 Q0 -5 12.6 -0.8" fill="none" stroke="' + INK + '" stroke-width="2.4" stroke-linecap="round"/>'
        + '<path d="M-8 15.5 Q0 19 8 15.5" fill="none" stroke="rgba(120,110,150,.4)" stroke-width="1.6" stroke-linecap="round"/>' : '')
      + '</g></g>';
  }
  var eyes = eye(1) + mirror(eye(-1));

  /* ---- museau, truffe, joues ---- */
  var blushA = sick ? 0 : (joy ? .55 : (low ? .18 : .32)) * (B.blush || 1);
  /* snout < 1 : museau plus étroit (malinois) */
  var muzzle = '<path d="M100 97 C117 97 128 106 128 118 C128 131 116 138 100 138 C84 138 72 131 72 118 C72 106 83 97 100 97 Z" fill="' + (B.face === 'mask' ? 'url(#mkgK)' : 'url(#mkgM)') + '"'
      + (B.snout ? ' transform="translate(100 0) scale(' + B.snout + ' 1) translate(-100 0)"' : '') + '/>'
    + both(function(){ var c = B.dots || '#bdb6aa'; return '<circle cx="84" cy="116" r=".95" fill="' + c + '"/><circle cx="88.5" cy="120.5" r=".95" fill="' + c + '"/><circle cx="83" cy="122" r=".95" fill="' + c + '"/>'
      + '<ellipse cx="62" cy="112" rx="8.5" ry="4.8" fill="#ff8fa3" opacity="' + blushA + '"/>'; });
  var nose = '<g transform="translate(100 106)"><g>'
    + (expr === 'sniff' ? A('scale', '1 1;1.1 .92;1 1', 0.26) : '')
    + '<path d="M-12 -3 C-12 -7.5 12 -7.5 12 -3 C12 3 5 8 0 8 C-5 8 -12 3 -12 -3 Z" fill="url(#mkgN)"/>'
    + '<ellipse cx="-4.5" cy="-4.2" rx="4.4" ry="1.9" fill="#fff" opacity=".5"/>'
    + '</g></g>';

  /* ---- gueule ---- */
  var lipPath = B.smile   /* le « sourire samoyède » : coins bien relevés */
    ? 'M100 114 L100 119 M83.5 117.5 C88 124.5 95 123.5 100 119 C105 123.5 112 124.5 116.5 117.5'
    : 'M100 114 L100 119 M85 120.5 C90 123.5 95 122.5 100 119 C105 122.5 110 123.5 115 120.5';
  var lips = '<path d="' + lipPath + '" fill="none" stroke="' + LIP + '" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>';
  var mouth;
  if (dead) {
    mouth = '<path d="M100 114 L100 120 M90 123 L110 123" stroke="' + LIP + '" stroke-width="2.5" stroke-linecap="round"/>';
  } else if (expr === 'yawn') {
    mouth = '<path d="M100 114 L100 116" stroke="' + LIP + '" stroke-width="2.5" stroke-linecap="round"/>'
      + '<g transform="translate(100 115)"><g>'
      + '<animateTransform attributeName="transform" type="scale" values="1 .25;1 1;1 1;1 .25" keyTimes="0;.3;.75;1" dur="1.6s" fill="freeze"/>'
      + '<g transform="translate(-100 -115)"><ellipse cx="100" cy="128" rx="12.5" ry="13" fill="#5b2231"/>'
      + '<path d="M90 136 Q100 129 110 136 Q110 141 100 141 Q90 141 90 136 Z" fill="#f27b8f"/>'
      + '<path d="M91 117 L93.5 122.5 L96 117.5 Z M104 117.5 L106.5 122.5 L109 117 Z" fill="#fff"/></g>'
      + '</g></g>';
  } else if (expr === 'eat') {
    mouth = '<g transform="translate(100 121)"><g>' + A('scale', '1 .35;1 1;1 .35', 0.38)
      + '<ellipse cx="0" cy="3" rx="10" ry="7" fill="#5b2231"/><ellipse cx="0" cy="7" rx="6" ry="3" fill="#f27b8f"/></g></g>'
      + '<path d="M100 114 L100 119" stroke="' + LIP + '" stroke-width="2.5" stroke-linecap="round"/>';
  } else if (joy) {
    mouth = '<path d="M85 120.5 C88 132 94 137 100 137 C106 137 112 132 115 120.5 C110 123.5 105 122.5 100 119 C95 122.5 90 123.5 85 120.5 Z" fill="#5b2231"/>'
      + '<g>' + A('translate', '0 0;0 2.6;0 0', 0.5)
      + '<path d="M92.5 128 C91.5 139 95 145.5 100 145.5 C105 145.5 108.5 139 107.5 128 C104 130.5 96 130.5 92.5 128 Z" fill="#f27b8f"/>'
      + '<path d="M100 130.5 L100 140" stroke="#d65f74" stroke-width="1.6" stroke-linecap="round"/></g>'
      + lips;
  } else if (low) {
    mouth = '<path d="M100 114 L100 121.5 M88.5 126 Q100 118.5 111.5 126" fill="none" stroke="' + LIP + '" stroke-width="2.5" stroke-linecap="round"/>'
      + (mood === 'hungry' ? '<g>' + A('translate', '0 0;0 2.6;0 0', 2.4)
        + '<path d="M110.5 126 C112.8 129.5 114 131.5 112.6 133.4 C111.3 135 108.6 134.2 108.8 131.8 C109 129.8 110 128 110.5 126 Z" fill="#cdeeff" stroke="#8ec9ee" stroke-width=".8"/></g>' : '');
  } else if (expr === 'sniff') {
    mouth = '<path d="M100 114 L100 119.5 M93.5 121.5 Q100 124.5 106.5 121.5" fill="none" stroke="' + LIP + '" stroke-width="2.5" stroke-linecap="round"/>';
  } else {
    mouth = lips;
  }

  var sweat = sick ? '<g>' + A('translate', '0 0;0 2.4;0 0', 1.8)
    + '<path d="M143 58 C146.5 63.5 148.5 66.5 148.5 69.2 A5.5 5.5 0 0 1 137.5 69.2 C137.5 66.5 139.5 63.5 143 58 Z" fill="#cdeeff" stroke="#7fbbe6" stroke-width="1"/></g>' : '';

  var headArt = ears
    + '<path d="' + HEADP + '" fill="url(#mkgD)"' + OL + '/>'
    + mask + flops + brows
    + muzzle + eyes + nose + mouth + sweat;

  var headMoves = once('mkh_look', 'rotate', rot([0, -9, -9, 9, 9, 0], 100, 140), 2, '0;.2;.45;.6;.85;1')
    + once('mkh_nuzzle', 'rotate', rot([0, 13, 8, 13, 0], 100, 140), 1.4)
    + once('mkh_tilt', 'rotate', rot([0, -16, -16, 0], 100, 140), 1.8, '0;.25;.75;1')
    + once('mkh_shake', 'rotate', rot([0, -6, 6, -6, 6, 0], 100, 140), 0.9)
    + once('mkh_eat', 'translate', '0 0;0 9;0 4;0 9;0 4;0 9;0 0', 2.1)
    + once('mkh_sniff', 'translate', '0 0;0 6;1 5;0 6;0 0', 1.5)
    + once('mkh_sigh', 'translate', '0 0;0 5;0 5;0 0', 2.4)
    + once('mkh_stretch', 'translate', '0 0;0 -4;0 -4;0 0', 1.6);
  var head = '<g>' + (dead ? '' : A('translate', '0 0;0 -1.4;0 0', brea * 1.15))
    + '<g>' + headMoves + headArt + '</g></g>';

  /* Mouvements du corps entier, déclenchés par beginElement() (voir mkMove) */
  var moves = once('mkm_hop', 'translate', '0 0;0 -24;0 0;0 -14;0 0', 0.9, '0;.28;.55;.78;1')
    + once('mkm_nuzzle', 'rotate', rot([0, -7, 6, -3, 0], 100, 198), 1.4)
    + once('mkm_eat', 'rotate', rot([0, 5, 0, 5, 0, 5, 0], 100, 198), 2.1)
    + once('mkm_wiggle', 'rotate', rot([0, -5, 5, -5, 5, 0], 100, 198), 1.1)
    + once('mkm_look', 'rotate', rot([0, -3, -3, 3, 3, 0], 100, 198), 2)
    + once('mkm_shake', 'rotate', rot([0, 8, -8, 8, -8, 0], 100, 198), 0.9)
    + once('mkm_sniff', 'rotate', rot([0, 6, 6, 0], 100, 198), 1.5)
    + once('mkm_sigh', 'translate', '0 0;0 5;0 5;0 0', 2.4)
    + once('mkm_stretch', 'translate', '0 0;0 5;-2 -3;0 0', 1.6);

  var shadow = '<ellipse cx="100" cy="204" rx="62" ry="7.5" fill="rgba(60,30,10,.2)">'
    + '<animate id="mks_hop" attributeName="rx" values="62;46;62;52;62" keyTimes="0;.28;.55;.78;1" dur="0.9s" begin="indefinite"/></ellipse>';

  /* Dégradés et masque reçoivent un suffixe propre à ce dessin : deux chiens
     dans la page (ou un ancien encore caché) ne se volent pas leurs couleurs. */
  var u = '_' + (mkDog.n = ((mkDog.n || 0) + 1) % 10000);
  return ('<svg class="mkdog" viewBox="0 0 200 215">' + defs + shadow
    + '<g id="mkall">' + tail + body + collar + head + moves + '</g>'
    + '</svg>').replace(/(mkg[A-Z]|mkclip)/g, '$1' + u);
}
/* race du chien affiché : le sien, ou celle choisie sur l'écran d'adoption */
function mkBreedId(){ var d = S.mk.data && S.mk.data.dog; return (d && d.breed) || S.mk.breed || 'husky'; }
/* petit portrait sans animation (choix de la race) : aucun id qui ferait doublon avec le grand */
function mkMini(breed){ return mkDog(breed, 'happy', '').replace(/<animate(Transform)?\b[^>]*\/>/g, '').replace(' id="mkall"', ''); }

/* Redessine le visage au repos ou avec une expression passagère */
function mkFace(expr){
  var w = $('mkdogwrap'); if (!w) return;
  var d = S.mk.data && S.mk.data.dog;
  w.innerHTML = mkDog(mkBreedId(), mkMood(d), expr);
}

/* Un mouvement + une expression pendant ms, puis retour au repos */
function mkMove(move, expr, ms){
  if (!$('mkdogwrap')) return;
  mkFace(expr || '');
  /* corps entier, tete seule, ombre au sol : chacun a ses propres animations */
  ['mkm_', 'mkh_', 'mks_'].forEach(function(p){
    var a = move && $(p + move);
    if (a && a.beginElement) { try { a.beginElement(); } catch(e){} }
  });
  clearTimeout(S.mk.exprT);
  S.mk.exprT = setTimeout(function(){ if (!S.mk.busy) mkFace(''); }, ms || 1500);
}

function mkSay(text, bad){
  var b = $('mkbubble'); if (!b) return;
  clearTimeout(S.mk.sayT);
  b.textContent = text;
  b.className = 'mkbubble show' + (bad ? ' bad' : '');
  S.mk.sayT = setTimeout(function(){ b.className = 'mkbubble'; }, 3200);
}

/* Petits effets au-dessus de la tête : coeurs, étoiles, zzz */
function mkFx(kind, n, mini){
  var fx = $('mkfx'), w = $('mkdogwrap'); if (!fx || !w) return;
  var cx = w.offsetLeft + w.offsetWidth / 2, ty = w.offsetTop + w.offsetHeight * 0.18;
  for (var i = 0; i < (n || 1); i++) {
    var el = document.createElement('i');
    el.className = kind === 'star' ? 'fxstar' : (kind === 'z' ? 'fxz' : 'fxheart' + (mini ? ' mini' : ''));
    el.style.left = Math.round(cx + (Math.random() - 0.5) * w.offsetWidth * 0.55) + 'px';
    el.style.top  = Math.round(ty + (Math.random() - 0.5) * w.offsetHeight * 0.14) + 'px';
    el.style.animationDelay = (i * 0.11) + 's';
    el.innerHTML = kind === 'z' ? 'z' : (kind === 'star' ? SVG.star : SVG.heart);
    fx.appendChild(el);
    (function(e){ setTimeout(function(){ if (e.parentNode) e.parentNode.removeChild(e); }, 2600); })(el);
  }
}

/* ---------- vie propre : il fait des choses tout seul ---------- */
var MK_IDLE = {
  happy:  ['hop', 'wiggle', 'look', 'tilt', 'stretch', 'sniff'],
  puppy:  ['hop', 'wiggle', 'look', 'tilt', 'sniff'],
  ok:     ['look', 'tilt', 'stretch', 'sniff', 'wiggle', 'yawn'],
  sad:    ['sigh', 'look', 'yawn'],
  hungry: ['sniff', 'sigh', 'tilt', 'look'],
  sick:   ['sigh', 'shake'],
  kennel: ['look', 'stretch', 'yawn']
};
function mkIdleNext(){
  clearTimeout(S.mk.idleT);
  S.mk.idleT = setTimeout(function(){
    if (S.app !== 'marley' || !$('mkdogwrap')) return;
    if (!S.mk.busy) mkIdle();
    mkIdleNext();
  }, 4000 + Math.random() * 5000);
}
function mkIdle(){
  var d = S.mk.data && S.mk.data.dog;
  var mood = mkMood(d), list = MK_IDLE[mood] || MK_IDLE.ok;
  var pick = list[Math.floor(Math.random() * list.length)];
  if (pick === 'yawn')  { mkMove('stretch', 'yawn', 1600); if (mood === 'ok' && Math.random() < 0.5) mkFx('z', 1); return; }
  if (pick === 'look')  { mkMove('look', 'look', 2000); return; }
  if (pick === 'tilt')  { mkMove('tilt', '', 1800); return; }
  if (pick === 'sniff') { mkMove('sniff', 'sniff', 1500); return; }
  if (pick === 'sigh')  { mkMove('sigh', '', 2400); if (mood === 'hungry' && d) mkSay(d.name + ' fixe sa gamelle vide…'); return; }
  if (pick === 'hop')   { mkMove('hop', 'happy', 1000); return; }
  mkMove(pick, '', 1200);
}

/* ---------- actions ---------- */
function mkDoPet(){
  var d = S.mk.data && S.mk.data.dog; if (!d) return;
  if (d.kennel > 0) { mkSay('Il est au chenil, revenez le chercher.', true); return; }
  if (S.mk.busy) return;                 /* on laisse finir le câlin en cours */
  S.mk.busy = true;
  mkMove('nuzzle', 'pet', 1500);
  mkFx('heart', 4);
  setTimeout(function(){ S.mk.busy = false; mkFace(''); }, 1500);
  try { gmod.MarleyAct('pet', ''); } catch(e){}
}
function mkDoPlay(){
  var d = S.mk.data && S.mk.data.dog; if (!d) return;
  if (d.kennel > 0) { mkSay('Il est au chenil, revenez le chercher.', true); return; }
  if (S.mk.busy) return;                 /* on attend que la balle retombe */
  var ball = $('mkball');
  if (ball) { ball.className = 'mkball'; void ball.offsetWidth; ball.className = 'mkball go'; }
  S.mk.busy = true;
  setTimeout(function(){ mkMove('hop', 'happy', 1500); mkFx('star', 3); }, 450);
  setTimeout(function(){ S.mk.busy = false; mkFace(''); }, 2100);
  try { gmod.MarleyAct('play', ''); } catch(e){}
}
function mkDoFeed(id){
  var d = S.mk.data; if (!d || !d.dog) return;
  var f = null;
  for (var i = 0; i < d.foods.length; i++) if (d.foods[i].id === id) f = d.foods[i];
  if (!f) return;
  if (d.dog.kennel > 0) { mkSay('Il est nourri au chenil.', true); return; }
  if (f.price > d.money) { mkSay('Pas assez d\'argent pour ' + f.name.toLowerCase() + '.', true); return; }
  if (f.treat && d.dog.treats >= d.treatsMax) { mkSay('Plus de friandise aujourd\'hui.', true); return; }
  mkTray(false);
  var bowl = $('mkbowl'); if (bowl) bowl.className = 'mkbowl show';
  S.mk.busy = true;
  setTimeout(function(){ mkMove('eat', 'eat', 2200); mkFx('star', 3); }, 380);
  setTimeout(function(){ if (bowl) bowl.className = 'mkbowl'; S.mk.busy = false; mkFace(''); }, 2800);
  try { gmod.MarleyAct('feed', id); } catch(e){}
}
function mkTray(bOn){
  var t = $('mktray'); if (t) t.className = 'mktray' + (bOn ? ' show' : '');
  var r = $('mkroom'); if (r) r.className = 'mkroom' + (bOn ? ' trayopen' : '');
}

/* On le caresse en CLIQUANT dessus. Pas de survol : la seule attente est que
   l'animation en cours se termine. */
function mkBindDog(){
  var w = $('mkdogwrap'); if (!w) return;
  w.onclick = function(){ mkDoPet(); };
}

/* ---------- construction de l'écran ---------- */
var SVG_BOWL = '<svg viewBox="0 0 64 36"><ellipse cx="32" cy="31" rx="30" ry="4.5" fill="rgba(0,0,0,.18)"/><path d="M4 14h56l-6 16H10z" fill="#e0483f"/><ellipse cx="32" cy="14" rx="28" ry="6" fill="#ff6b61"/><ellipse cx="32" cy="14" rx="20" ry="3.6" fill="#8b5a2b"/><circle cx="26" cy="13" r="1.6" fill="#c98b52"/><circle cx="36" cy="14" r="1.6" fill="#c98b52"/><circle cx="31" cy="15.5" r="1.6" fill="#c98b52"/></svg>';
var SVG_BALL = '<svg viewBox="0 0 32 32"><circle cx="16" cy="16" r="14" fill="#ff5c5c"/><path d="M4 12c8 3 16 3 24 0M4 20c8-3 16-3 24 0" fill="none" stroke="#fff" stroke-width="2.5"/></svg>';
var SVG_PLANT = '<svg viewBox="0 0 40 64"><path d="M12 44h16l-2 18H14z" fill="#c0603a"/><path d="M20 46C8 40 4 26 10 14c8 6 12 18 10 32zM20 46c12-6 16-20 10-32-8 6-12 18-10 32zM20 46c-2-14 0-28 8-40 4 12 2 28-8 40z" fill="#4caf50"/></svg>';

var MK_TIPS = {
  food:  'Descend avec le temps, même hors ligne. Nourrissez-le : le ventre vide, sa santé baisse et il peut mourir.',
  happy: 'Descend avec le temps. Caresses, jeux et friandises la font remonter.',
  love:  'Monte à chaque soin, bonus à la première attention du jour. Plafonnée par sa forme, la moyenne de sa faim et de sa joie. Chute si vous sautez un jour. Touchez pour le détail.',
  life:  'Ne baisse que le ventre vide. Remonte quand il est nourri et content.'
};
function mkRing(cls, label, v, warn, cap, act){
  v = Math.max(0, Math.min(100, Math.round(v || 0)));
  var C = 56.5; /* 2 * pi * 9 */
  return '<div class="mkring ' + cls + (v <= warn ? ' low' : '') + '"' + (act ? ' data-act="' + act + '" style="cursor:pointer"' : '') + ' id="mkring_' + cls + '" data-tip="' + esc(MK_TIPS[cls] || '') + '">'
    + '<svg viewBox="0 0 24 24"><g transform="rotate(-90 12 12)"><circle class="bg" cx="12" cy="12" r="9"/>'
    + '<circle class="fg" cx="12" cy="12" r="9" stroke-dasharray="' + C + '" stroke-dashoffset="' + (C * (1 - v / 100)).toFixed(1) + '"/></g></svg>'
    + '<b>' + v + '</b><span>' + label + (cap ? '<i class="cap down"> ↓ ' + cap + '</i>' : '') + '</span></div>';
}
function mkHud(dog){
  var cap = (!dog.grace && typeof dog.loveMax === 'number' && dog.loveMax < Math.round(dog.love)) ? dog.loveMax : 0;
  return mkRing('food', 'Faim', dog.food, 25) + mkRing('happy', 'Joie', dog.happy, 25)
       + mkRing('love', 'Amour', dog.love, 15, cap, 'mklove')
       + (dog.health < 100 ? mkRing('life', 'Santé', dog.health, 40) : '');
}
/* "+2" qui s'envole au-dessus de l'anneau concerne */
function mkGain(cls, n){
  var r = $('mkring_' + cls); if (!r || n <= 0) return;
  var el = document.createElement('i');
  el.className = 'mkgain';
  el.textContent = '+' + n;
  r.appendChild(el);
  setTimeout(function(){ if (el.parentNode) el.parentNode.removeChild(el); }, 1800);
}
function mkBadges(dog){
  var h = '';
  if (dog.kennel > 0) h += '<div class="mkbadge k" data-tip="Il est en pension : rien ne descend, il ne peut pas mourir, et la série de jours continue. Vous pouvez la prolonger.">Chenil · ' + mkLeft(dog.kennel) + '</div>';
  if (dog.grace > 0) h += '<div class="mkbadge love" data-tip="Premier jour à la maison : son affection reste à 100 quoi qu\'il arrive. Ensuite elle suivra sa forme, nourrissez-le bien d\'ici là.">Lune de miel · ' + mkLeft(dog.grace) + '</div>';
  if (dog.streak > 0) h += '<div class="mkbadge" data-tip="Jours d\'affilée où vous vous êtes occupé de lui. Une caresse suffit à compter la journée. Sauter un jour remet la série à zéro.">' + dog.streak + ' j 🔥</div>';
  h += '<div class="mkbadge" data-tip="Depuis combien de temps il vit avec vous.">' + (dog.days > 0 ? dog.days + ' jour' + (dog.days > 1 ? 's' : '') : 'Nouveau') + '</div>';
  return h;
}
function mkRoomHTML(dog, expr){
  var mood = mkMood(dog);
  S.mk.mood = mood;
  /* sans chien (adoption), le chiot se tient au-dessus de la carte au lieu d'être caché dessous */
  return '<div class="mkroom' + (dog ? '' : ' adopting') + '" id="mkroom"><div class="window"></div><div class="skirt"></div><div class="floor"></div>'
    + '<div class="plant">' + SVG_PLANT + '</div><div class="frame">' + SVG.heart + '</div><div class="rug"></div>'
    + '<div class="mkhud" id="mkhud">' + (dog ? mkHud(dog) : '') + '</div>'
    + '<div class="mkbadges" id="mkbadges">' + (dog ? mkBadges(dog) : '') + '</div>'
    + '<div class="mkbowl" id="mkbowl">' + SVG_BOWL + '</div>'
    + '<div class="mkball" id="mkball">' + SVG_BALL + '</div>'
    + '<div class="mkdogwrap" id="mkdogwrap" data-tip="Cliquez sur lui pour le caresser.">' + mkDog(mkBreedId(), mood, expr || '') + '</div>'
    + '<div class="mkbubble" id="mkbubble"></div>'
    + '<div class="mkfx" id="mkfx"></div></div>';
}
function mkBarHTML(d){
  var dog = d.dog, k = dog.kennel > 0;
  return '<div class="mkbtn feed' + (k ? ' off' : '') + '" data-act="mkfeedopen" data-tip="Ouvre la gamelle. Six recettes, payées avec votre argent, de 500 à 25 000 €."><div class="ic">' + SVG.bowl + '</div><b>Nourrir</b><span>' + (k ? 'au chenil' : 'gamelle') + '</span></div>'
    + '<div class="mkbtn pet' + (k ? ' off' : '') + '" data-act="mkpet" data-tip="Gratuit. Un peu de joie et d\'affection. Vous pouvez aussi cliquer directement sur lui."><div class="ic">' + SVG.hand + '</div><b>Caresser</b><span>gratuit</span></div>'
    + '<div class="mkbtn play' + (k ? ' off' : '') + '" id="mkplaybtn" data-act="mkplay" data-tip="Beaucoup de joie, mais ça creuse l\'appétit."><div class="ic">' + SVG.ball + '</div><b>Jouer</b><span>la balle</span></div>'
    + '<div class="mkbtn kennel" data-act="mkkennel" data-tip="' + d.kennelPrice + ' Suncoins par jour. Gardé et nourri pendant vos vacances : rien ne descend, il ne peut pas mourir."><div class="ic">' + SVG.home + '</div><b>Chenil</b><span>' + (k ? mkLeft(dog.kennel) : d.kennelPrice + ' SC/j') + '</span></div>'
    + '<div class="mkbtn more" data-act="mkgraves" data-tip="Les chiens que vous avez eus avant lui."><div class="ic">' + SVG.heartOn + '</div><b>Souvenirs</b><span>' + (d.graves.length ? d.graves.length : '') + '</span></div>';
}
function mkTrayHTML(d){
  var h = '<div class="hd"><b>La gamelle</b><span>' + eur(d.money) + '</span><div class="x" data-act="mkfeedclose">×</div></div><div class="mkcards">';
  for (var i = 0; i < d.foods.length; i++) {
    var f = d.foods[i];
    var full = f.treat && d.dog.treats >= d.treatsMax, poor = f.price > d.money, off = full || poor;
    h += '<div class="mkcard' + (off ? ' off' : '') + '"' + (off ? '' : ' data-act="mkfeed" data-id="' + esc(f.id) + '"') + '>'
      + '<div class="ic" style="background:' + (f.treat ? '#ff5c8a' : '#ff9f43') + '">' + (f.treat ? SVG.heart : SVG.bowl) + '</div>'
      + '<b>' + esc(f.name) + '</b><span class="st">' + (full ? 'plus aujourd\'hui' : '+' + f.hunger + ' faim · +' + f.happy + ' joie') + '</span>'
      + '<span class="pr">' + eur(f.price) + '</span></div>';
  }
  h += '</div><div class="note" style="margin:.5rem .2rem 0">Les friandises sont limitées à ' + d.treatsMax + ' par jour. Payé avec votre argent.</div>';
  return h;
}
function mkGraveList(graves){
  if (!graves.length) return '<div class="empty" style="padding:1.5rem 0">Aucun souvenir. Prenez soin de lui.</div>';
  var h = '<div class="list">';
  for (var i = 0; i < graves.length; i++) {
    var g = graves[i];
    h += '<div class="mkgrave"><svg class="st" viewBox="0 0 24 24"><path d="M12 2a7 7 0 0 0-7 7v13h14V9a7 7 0 0 0-7-7zm-1 5h2v3h3v2h-3v3h-2v-3H8v-2h3V7z"/></svg>'
      + '<div class="t"><b>' + esc(g.name) + '</b><span>' + (g.breed ? esc(mkBreed(g.breed).name) + ' · ' : '') + g.days + ' jour' + (g.days > 1 ? 's' : '') + ' à vos côtés · ' + esc(g.cause) + '</span></div></div>';
  }
  return h + '</div>';
}

/* Retouche sur place après une réponse du serveur : chiffres, badges, boutons */
function mkPatch(){
  var d = S.mk.data, dog = d && d.dog;
  if (!dog || !$('mkroom')) return;
  var hud = $('mkhud'); if (hud) hud.innerHTML = mkHud(dog);
  var bd = $('mkbadges'); if (bd) bd.innerHTML = mkBadges(dog);
  var bar = $('mkbar'); if (bar) bar.innerHTML = mkBarHTML(d);
  var tray = $('mktray'); if (tray) { var open = tray.className.indexOf('show') >= 0; tray.innerHTML = mkTrayHTML(d); tray.className = 'mktray' + (open ? ' show' : ''); }
  var mood = mkMood(dog);
  if (S.mk.mood !== mood) { S.mk.mood = mood; if (!S.mk.busy) mkFace(''); }
}

/* choix de la race : cinq portraits, le chiot du dessus change aussitôt */
function mkBreedsHTML(){
  var h = '', cur = S.mk.breed || 'husky';
  for (var i = 0; i < MK_BREED_ORDER.length; i++) {
    var id = MK_BREED_ORDER[i];
    h += '<div class="mkbr' + (id === cur ? ' on' : '') + '" data-act="mkbreed" data-id="' + id + '"><div class="pic">' + mkMini(id) + '</div><span>' + esc(mkBreed(id).name) + '</span></div>';
  }
  return h;
}
function mkBreedDesc(){
  return '<span class="bn">' + esc(mkBreed(S.mk.breed).name) + '.</span> ' + esc(mkBreed(S.mk.breed).desc)
    + ' Le ventre plein, il tient trois jours sans vous.';
}

APPS.marley = function(a){
  if (!S.mk.loaded) { head('Marley'); mkLoad(); body('<div class="empty">Un instant…</div>'); return; }
  var d = S.mk.data;
  mkWatch(true);

  if (!d.dog) {
    head('Marley');
    body(mkRoomHTML(null, '')
       + '<div class="mkadopt"><b>Un chiot cherche un maître</b>'
       + '<div class="mkbreeds" id="mkbreeds">' + mkBreedsHTML() + '</div>'
       + '<p id="mkbreeddesc">' + mkBreedDesc() + '</p>'
       + '<input id="mkname" placeholder="Son nom" maxlength="16" value="' + esc(S.mk.name) + '">'
       + '<div class="go" data-act="mkadopt">Adopter ce chiot</div></div>'
       + '<div class="mksheet" id="mksheet"><div class="in">' + mkGraveList(d.graves) + '<div class="btn grey" data-act="mkgravesclose" style="margin-top:.6rem">Fermer</div></div></div>', 'mkfull');
    var bd = $('mkbadges'); if (bd && d.graves.length) bd.innerHTML = '<div class="mkbadge" data-act="mkgraves" style="cursor:pointer">Souvenirs · ' + d.graves.length + '</div>';
    var n = $('mkname'); if (n) n.oninput = function(){ S.mk.name = n.value; };
    mkBindDog();
    return;
  }

  head(d.dog.name, {small:true, action:'mkrename', actionLabel:'Renommer'});
  body(mkRoomHTML(d.dog, '')
     + '<div class="mkbar" id="mkbar">' + mkBarHTML(d) + '</div>'
     + '<div class="mktray" id="mktray">' + mkTrayHTML(d) + '</div>'
     + '<div class="mksheet" id="mksheet"><div class="in">' + mkGraveList(d.graves) + '<div class="btn grey" data-act="mkgravesclose" style="margin-top:.6rem">Fermer</div></div></div>', 'mkfull');
  mkBindDog();
  if (S.mk.msg) { mkSay(S.mk.msg); S.mk.msg = ''; }
  else mkSay(MK_SAY[mkMood(d.dog)]);
};

]==]

