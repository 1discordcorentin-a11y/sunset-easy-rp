-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_html_apps.lua
--[[
    SunsetEasyRP - iPhone
    Interface, morceau 3/3 : Police, Gouvernement, Store, Jeux, Securite,
    Famille, Annonces, Darknet... puis recollage. Voir cl_html_style.lua.
]]--

SunsetPhone.HTMLParts[3] = [==[/* ---- Police ----
   Réservée à TEAM_POLICE et TEAM_CHIEF : l'icône n'apparaît pas ailleurs et le
   serveur refuse la requête de toute façon. Tout est en lecture. */

function polLoad(){ setTimeout(function(){ try { gmod.Police(); } catch(e){} }, 0); }

function polWatch(bOn){
  clearInterval(S.pl.timer);
  S.pl.timer = null;
  if (!bOn) return;
  S.pl.timer = setInterval(function(){
    if (S.app !== 'police' || S.locked || !S.open) { polWatch(false); return; }
    if (S.sub) return; /* pas de rafraichissement pendant la lecture d'une fiche */
    polLoad();
  }, 8000);
}

/* Durée longue, lisible : 2 j 4 h, 3 h 20 min, 45 s */
function polDur(sec){
  sec = Math.max(0, Math.floor(sec || 0));
  var d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600),
      m = Math.floor(sec % 3600 / 60), s = sec % 60;
  if (d > 0) return d + ' j' + (h > 0 ? ' ' + h + ' h' : '');
  if (h > 0) return h + ' h' + (m > 0 ? ' ' + m + ' min' : '');
  if (m > 0) return m + ' min' + (s > 0 ? ' ' + s + ' s' : '');
  return s + ' s';
}

function polGradeView(g){
  if (!g) {
    return '<div class="empty">' + SVG.badge + 'Aucun grade<br><small style="font-weight:400">Votre métier n\'a pas d\'échelle de grades.</small></div>';
  }

  var pct = 100;
  if (!g.top && g.segTo > g.segFrom) {
    pct = Math.max(0, Math.min(100, Math.round((g.played - g.segFrom) / (g.segTo - g.segFrom) * 100)));
  }

  var h = '<div class="plhero"><div class="lv">Grade ' + g.rank + ' sur ' + g.max + '</div>'
        + '<h2>' + esc(g.name) + '</h2>'
        + (g.prefix ? '<div class="pf">Préfixe ' + esc(g.prefix) + '</div>' : '')
        + '<div class="plbar"><i style="width:' + pct + '%"></i></div>';

  if (g.top) h += '<div class="plxp"><span>Grade le plus élevé</span><span>' + polDur(g.played) + ' de service</span></div>';
  else if (g.blocked) h += '<div class="plxp"><span>Promotion sur décision</span><span>' + polDur(g.played) + ' de service</span></div>';
  else h += '<div class="plxp"><span>Encore ' + polDur(g.left) + '</span><span>' + polDur(g.played) + ' de service</span></div>';
  h += '</div>';

  h += '<div class="famstats">'
     + '<div class="famstat"><span>Prime de grade</span><b>' + eur(g.bonus) + '</b></div>'
     + '<div class="famstat"><span>Droits</span><b style="font-size:.85rem">'
     + (g.canWant ? 'Recherche' : '—') + (g.canWarr ? ' · Mandat' : '') + '</b></div></div>';

  h += '<div class="sec">Échelle des grades</div><div class="list">';
  for (var i = 0; i < g.ladder.length; i++) {
    var r = g.ladder[i];
    h += '<div class="plrank ' + (r.current ? 'now' : (r.reached ? 'done' : '')) + '">'
      + '<span class="n">' + r.n + '</span>'
      + '<div class="t"><b>' + esc(r.name) + '</b><span>'
      + (r.req > 0 ? polDur(r.req) + ' de service' : 'Grade de départ') + '</span></div>'
      + (r.reached ? '<svg class="ck" viewBox="0 0 512 512"><path d="M470 105c9 9 9 24 0 34L191 418c-9 9-24 9-34 0L42 303c-9-9-9-24 0-34s24-9 34 0l98 98L436 105c9-9 24-9 34 0z"/></svg>' : '')
      + '</div>';
  }
  return h + '</div>';
}

function polServiceView(d){
  var h = '';

  if (d.wanted.length) {
    h += '<div class="sec">Recherchés · ' + d.wanted.length + '</div><div class="list">';
    for (var i = 0; i < d.wanted.length; i++) {
      var w = d.wanted[i];
      h += '<div class="row" style="cursor:default"><div class="ico" style="background:var(--red)">' + SVG.badge + '</div>'
        + '<div class="t"><b>' + esc(w.name) + '</b><span>' + esc(w.reason) + '</span></div></div>';
    }
    h += '</div>';
  }

  if (d.jailed.length) {
    h += '<div class="sec">En cellule · ' + d.jailed.length + '</div><div class="list">';
    for (var j = 0; j < d.jailed.length; j++) {
      h += '<div class="row" style="cursor:default"><div class="ico" style="background:var(--grey2)">' + SVG.lock + '</div>'
        + '<div class="t"><b>' + esc(d.jailed[j].name) + '</b><span>Sortie dans ' + polDur(d.jailed[j].left) + '</span></div></div>';
    }
    h += '</div>';
  }

  if (d.bail.length) {
    h += '<div class="sec">Cautions en attente</div><div class="list">';
    for (var b = 0; b < d.bail.length; b++) {
      var bb = d.bail[b];
      h += '<div class="row" style="cursor:default"><div class="ico" style="background:var(--orange)">' + SVG.coin + '</div>'
        + '<div class="t"><b>' + esc(bb.name) + '</b><span>' + esc(bb.motif || 'Sans motif') + '</span></div>'
        + '<span class="time">' + eur(bb.price) + '</span></div>';
    }
    h += '</div>';
  }

  h += '<div class="sec">En service · ' + d.officers.length + '</div><div class="list">';
  for (var o = 0; o < d.officers.length; o++) {
    var of = d.officers[o];
    h += '<div class="row" style="cursor:default"><div class="av"' + (of.me ? ' style="background:linear-gradient(160deg,#7f9bff,#2b3f9e)"' : '') + '>' + esc(initials(of.name)) + '</div>'
      + '<div class="t"><b>' + esc(of.name) + (of.me ? ' <span style="display:inline;color:var(--grey);font-weight:500">(vous)</span>' : '') + '</b>'
      + '<span>' + esc(of.rank || of.job) + ' · ' + of.dist + ' m</span></div></div>';
  }
  h += '</div>';

  if (d.plate) h += '<div class="note" style="margin:.85rem .2rem 0">Votre plaque : <b>' + esc(d.plate) + '</b></div>';
  return h;
}

function polFileView(){
  var f = S.pl.file;
  if (!f) return '<div class="empty">Chargement de la fiche…</div>';

  var tags = '';
  if (f.wanted) tags += '<span class="pltag red">Recherché</span>';
  if (f.jail > 0) tags += '<span class="pltag grey">En cellule ' + polDur(f.jail) + '</span>';
  if (f.cuffed) tags += '<span class="pltag orange">Menotté</span>';
  if (f.fine > 0) tags += '<span class="pltag orange">Amende ' + eur(f.fine) + '</span>';
  if (!tags) tags = '<span class="pltag blue">Rien à signaler</span>';

  var h = '<div class="plident"><h2>' + esc(f.name) + '</h2>'
        + '<div class="sub">' + esc(f.rank || f.job) + (f.plate ? ' · plaque ' + esc(f.plate) : '') + '</div>'
        + tags + '</div>';

  if (f.wanted) h += '<div class="gvnews" style="border-left-color:var(--red)"><span style="color:var(--red)">Motif de recherche</span><p>' + esc(f.wanted) + '</p></div>';

  h += '<div class="sec">Casier judiciaire · ' + f.record.length + '</div>';
  if (!f.record.length) h += '<div class="list"><div class="plent"><span>Casier vierge.</span></div></div>';
  else {
    h += '<div class="list">';
    for (var i = 0; i < f.record.length; i++) {
      h += '<div class="plent"><b>' + esc(f.record[i].motif) + '</b><span>' + esc(f.record[i].date) + '</span></div>';
    }
    h += '</div>';
  }

  h += '<div class="sec">Rapports · ' + f.reports.length + '</div>';
  if (!f.reports.length) h += '<div class="list"><div class="plent"><span>Aucun rapport.</span></div></div>';
  else {
    h += '<div class="list">';
    for (var r = 0; r < f.reports.length; r++) {
      var rp = f.reports[r];
      h += '<div class="plent"><b>' + esc(rp.text) + '</b><span>' + esc(rp.police) + ' · ' + esc(rp.date) + '</span></div>';
    }
    h += '</div>';
  }

  h += '<div class="note" style="margin:.85rem .2rem 0">Consultation enregistrée dans les journaux du serveur.</div>';
  return h;
}

function polListView(d){
  var q = String(S.pl.q || '').toLowerCase();
  var h = '<div class="search">' + SVG.search + '<input id="plq" placeholder="Rechercher une personne" maxlength="32" value="' + esc(S.pl.q) + '"></div>';

  var n = 0, body = '<div class="list">';
  for (var i = 0; i < d.people.length; i++) {
    var pp = d.people[i];
    if (q && pp.name.toLowerCase().indexOf(q) < 0) continue;
    n++;
    body += '<div class="row" data-act="plfile" data-id="' + esc(pp.id) + '"><div class="av">' + esc(initials(pp.name)) + '</div>'
      + '<div class="t"><b>' + esc(pp.name) + '</b><span>' + esc(pp.job) + '</span></div>'
      + '<svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';
  }
  body += '</div>';

  if (!n) return h + '<div class="empty">Personne ne correspond.</div>';
  return h + '<div class="note" style="margin:0 .2rem .8rem">' + n + ' personne' + (n > 1 ? 's' : '') + ' en ville. Touchez un nom pour ouvrir sa fiche.</div>' + body;
}

APPS.police = function(a){
  if (S.sub && S.sub.name === 'plfile') {
    setTabs(null);
    head('Fiche', {backLabel:'Fichier'});
    body(polFileView(), 'notabs');
    return;
  }

  var tab = S.tab.police || 'grade';
  setTabs([
    {id:'grade',   name:'Grade',   svg:SVG.badge},
    {id:'file',    name:'Fichier', svg:SVG.search},
    {id:'service', name:'Service', svg:SVG.siren}
  ], tab);

  polWatch(true);
  if (!S.pl.loaded) { head('Police'); polLoad(); body('<div class="empty">Connexion au commissariat…</div>'); return; }

  var d = S.pl.data;
  if (d.denied) { setTabs(null); head('Police'); body('<div class="empty">' + SVG.lock + 'Accès refusé<br><small style="font-weight:400">Réservé à la police.</small></div>', 'notabs'); return; }

  if (tab === 'file') {
    head('Fichier', {action:'plrefresh', actionIcon:SVG.refresh});
    body(polListView(d));
    var q = $('plq');
    if (q) q.oninput = function(){ S.pl.q = q.value; body(polListView(d)); var q2 = $('plq'); if (q2) { q2.value = S.pl.q; q2.focus(); q2.oninput = q.oninput; } };
    return;
  }
  if (tab === 'service') { head('Service', {action:'plrefresh', actionIcon:SVG.refresh}); body(polServiceView(d)); return; }

  head('Mon grade', {small:true, action:'plrefresh', actionIcon:SVG.refresh});
  body(polGradeView(d.grade));
};

/* ---- Gouvernement ----
   Lecture seule : le maire, ses lois, le couvre-feu, les taxes et l'élection.
   L'écran se rafraîchit tout seul tant qu'il est ouvert, parce qu'un couvre-feu
   peut tomber pendant qu'on le regarde. */

function govLoad(){ setTimeout(function(){ try { gmod.Gov(); } catch(e){} }, 0); }

function govWatch(bOn){
  clearInterval(S.gv.timer);
  S.gv.timer = null;
  if (!bOn) return;
  S.gv.timer = setInterval(function(){
    if (S.app !== 'gov' || S.locked || !S.open) { govWatch(false); return; }
    govLoad();
  }, 6000);
}

function govMairieView(g){
  var h = '';

  h += '<div class="gvban ' + (g.curfew ? 'on' : 'off') + '">' + (g.curfew ? SVG.siren : SVG.shield)
     + '<div>' + (g.curfew
        ? '<b>Couvre-feu en vigueur</b><span>La ville est fermée. Restez chez vous.</span>'
        : '<b>Ville ouverte</b><span>Aucun couvre-feu en ce moment.</span>') + '</div></div>';

  if (g.mayor) {
    h += '<div class="gvmayor"><div class="av">' + esc(initials(g.mayor.name)) + '</div>'
      + '<div class="t"><b>' + esc(g.mayor.name) + '</b><span>' + esc(g.mayor.job) + ' · ' + g.mayor.dist + ' m</span></div></div>';
  } else {
    h += '<div class="gvmayor"><div class="av">?</div><div class="t"><b>Pas de maire</b><span>Le siège est vacant.</span></div></div>';
  }

  if (g.news) h += '<div class="gvnews"><span>Annonce de la mairie</span><p>' + esc(g.news) + '</p></div>';

  if (g.warrant !== 0) {
    h += '<div class="gvban on" style="animation:none;background:linear-gradient(135deg,#ffa94d,#e8590c)">' + SVG.badge
      + '<div><b>Mandat de perquisition</b><span>'
      + (g.warrant > 0 ? 'La police peut fouiller chez vous encore ' + Math.ceil(g.warrant / 60) + ' min.' : 'La police peut fouiller chez vous.')
      + '</span></div></div>';
  }

  if (g.maxFunds > 0 || g.funds > 0) {
    h += '<div class="famstats"><div class="famstat"><span>Caisse de la ville</span><b>' + eur(g.funds) + '</b></div>'
       + '<div class="famstat"><span>Plafond</span><b>' + (g.maxFunds > 0 ? eur(g.maxFunds) : '—') + '</b></div></div>';
  }

  var e = g.election;
  if (e) {
    h += '<div class="sec">Élection</div><div class="list">';
    var cands = e.candidates || [];

    /* les candidats, avec le bouton Voter quand le scrutin est ouvert */
    for (var i = 0; i < cands.length; i++) {
      var c = cands[i];
      h += '<div class="gvvote"><span class="n">' + (i + 1) + '</span>'
        + '<b>' + esc(c.name) + (c.me ? ' <span style="color:var(--grey);font-weight:500">(vous)</span>' : '') + '</b>';
      if (e.running) {
        h += '<span class="v">' + c.votes + ' voix</span>';
        if (e.canVote && !c.me) h += '<div class="stbuy" data-act="govvote" data-i="' + c.idx + '" style="margin-left:.4rem">Voter</div>';
      } else {
        h += '<span class="v" style="color:var(--grey)">inscrit</span>';
      }
      h += '</div>';
    }

    if (e.running) {
      if (!cands.length) h += '<div class="gvvote"><b>Scrutin ouvert, aucun candidat</b></div>';
      else if (e.voted) h += '<div class="gvvote"><span style="color:var(--green);font-weight:700">Votre voix est enregistrée.</span></div>';
      else if (!e.canVote) h += '<div class="gvvote"><span style="color:var(--grey)">Les candidats ne votent pas.</span></div>';
    } else if (e.soon) {
      h += '<div class="gvvote"><b>Le scrutin s\'ouvre dans un instant</b></div>';
    } else if (e.canRun) {
      h += '<div class="gvvote" style="display:block">'
        + '<div class="btn blue" data-act="govrun">' + (g.mayor ? 'Me présenter contre le maire' : 'Me présenter comme maire') + '</div>'
        + '<div class="note" style="margin:.5rem 0 0">' + (e.cost > 0 ? 'Frais d\'inscription : ' + eur(e.cost) + '. ' : '')
        + 'Le vote s\'ouvre dès que ' + e.min + ' candidats sont inscrits' + (cands.length ? ', il en manque ' + Math.max(0, e.min - cands.length) : '') + '.</div></div>';
    } else if (e.entered) {
      h += '<div class="gvvote"><b>Vous êtes inscrit</b><span class="v" style="color:var(--grey)">' + Math.max(0, e.min - cands.length) + ' candidat' + (e.min - cands.length > 1 ? 's' : '') + ' de plus pour ouvrir le vote</span></div>';
    } else if (e.mayorBlocks) {
      h += '<div class="gvvote"><b>Un maire est en place</b><span class="v" style="color:var(--grey)">pas d\'élection</span></div>';
    } else if (e.wait > 0) {
      h += '<div class="gvvote"><b>Prochaine élection</b><span class="v">dans ' + Math.ceil(e.wait / 60) + ' min</span></div>';
    } else if (e.full) {
      h += '<div class="gvvote"><b>Liste des candidats complète</b></div>';
    } else {
      h += '<div class="gvvote"><b>Aucune élection en cours</b></div>';
    }
    h += '</div>';
  }

  h += '<div class="note" style="margin:.85rem .2rem 0">Mise à jour automatique. Vous êtes prévenu dès qu\'un couvre-feu commence ou se termine.</div>';
  return h;
}

function govLawsView(g){
  if (!g.laws.length) {
    return '<div class="empty">' + SVG.book + 'Aucune loi affichée<br><small style="font-weight:400">Le maire n\'en a encore publié aucune.</small></div>';
  }
  var h = '<div class="note" style="margin:0 .2rem .8rem">' + g.laws.length + ' loi' + (g.laws.length > 1 ? 's' : '') + ' en vigueur. Les ignorer est un motif d\'arrestation.</div><div class="list">';
  for (var i = 0; i < g.laws.length; i++) {
    h += '<div class="gvlaw"><i>' + (i + 1) + '.</i><p>' + esc(g.laws[i]) + '</p></div>';
  }
  return h + '</div>';
}

function govTaxView(g){
  if (!g.taxes.length) {
    return '<div class="empty">' + SVG.coin + 'Aucune taxe<br><small style="font-weight:400">La mairie ne prélève rien pour le moment.</small></div>';
  }
  var h = '<div class="note" style="margin:0 .2rem .8rem">Part du salaire prélevée par la mairie. Votre métier est surligné.</div><div class="list">';
  for (var i = 0; i < g.taxes.length; i++) {
    var t = g.taxes[i];
    h += '<div class="gvtax' + (t.mine ? ' mine' : '') + '"><b>' + esc(t.job) + '</b><span class="p">' + t.tax + ' %</span></div>';
  }
  return h + '</div>';
}

APPS.gov = function(a){
  var tab = S.tab.gov || 'city';
  setTabs([
    {id:'city', name:'Mairie', svg:SVG.user},
    {id:'laws', name:'Lois',   svg:SVG.badge},
    {id:'tax',  name:'Taxes',  svg:SVG.coin}
  ], tab);

  govWatch(true);
  if (!S.gv.loaded) { head('Gouvernement', {small:true}); govLoad(); body('<div class="empty">Contact avec la mairie…</div>'); return; }

  var g = S.gv.data;
  if (tab === 'laws') { head('Lois', {action:'govrefresh', actionIcon:SVG.refresh}); body(govLawsView(g)); return; }
  if (tab === 'tax')  { head('Taxes', {action:'govrefresh', actionIcon:SVG.refresh}); body(govTaxView(g)); return; }

  head('Mairie', {action:'govrefresh', actionIcon:SVG.refresh});
  body(govMairieView(g));
};

/* ---- Store ----
   Catalogue en base, payé en Suncoins. Les superadmins gèrent les articles
   depuis l'onglet Gérer : l'ajout d'un fond accepte un fichier du pack ou un
   lien web, une sonnerie doit être un .wav déjà présent dans sound/. */

function storeLoad(){ setTimeout(function(){ try { gmod.Store(); } catch(e){} }, 0); }

function storeRings(){
  var o = [];
  for (var i = 0; i < S.st.list.length; i++) {
    var it = S.st.list[i];
    if (it.type === 'ring' && it.owned) o.push({id:it.id, name:it.name, file:it.file, secs:it.secs || 0});
  }
  return o;
}
/* Apercu plein ecran d'un fond du Store : on voit ce que ca donne avant d'acheter */
function wallPreview(id){
  var it = null, l = S.st.list || [];
  for (var i = 0; i < l.length; i++) if (String(l[i].id) === String(id)) it = l[i];
  if (!it) return;
  var el = $('wprev');
  if (!el) { el = document.createElement('div'); el.id = 'wprev'; $('screen').appendChild(el); }
  var d = new Date(), owned = !!it.owned, usable = null;
  if (owned) { var w = allWalls(); for (var j = 0; j < w.length; j++) if (w[j].file === it.file) usable = w[j].id; }
  el.style.backgroundImage = 'url(' + wallSrc(it.file) + ')';
  el.innerHTML = '<div class="wpdate">' + esc(FR_DAYS[d.getDay()] + ' ' + d.getDate() + ' ' + FR_MONTHS[d.getMonth()]) + '</div>'
    + '<div class="wpclock">' + pad(d.getHours()) + ':' + pad(d.getMinutes()) + '</div>'
    + '<div class="wpname">' + esc(it.name) + (owned ? ' · déjà à vous' : ' · ' + stPrice(it.price)) + '</div>'
    + '<div class="wpbtns"><div class="btn grey" data-act="wprevclose">Fermer</div>'
    + (owned
      ? (usable !== null ? '<div class="btn blue" data-act="wprevuse" data-id="' + esc(usable) + '">Utiliser</div>' : '')
      : '<div class="btn blue" data-act="wprevbuy" data-id="' + esc(it.id) + '">Acheter</div>')
    + '</div>';
  el.classList.add('show');
}
function wallPreviewClose(){ var el = $('wprev'); if (el) el.classList.remove('show'); }
function stByType(t){
  var o = [];
  for (var i = 0; i < S.st.list.length; i++) if (S.st.list[i].type === t) o.push(S.st.list[i]);
  return o;
}
function stPrice(p){ return p > 0 ? p + ' Suncoin' + (p > 1 ? 's' : '') : 'Gratuit'; }

function stNumberCard(it){
  var total = String(S.me.number || '').length || 10;
  return '<div class="stnum"><b>' + esc(it.name) + '</b>'
    + '<p>Choisissez vous-même votre numéro. Il doit commencer par 06 et faire ' + total + ' chiffres, et ne pas être déjà pris.<br>' + esc(stPrice(it.price)) + '</p>'
    + '<div class="row2"><input id="stnum" placeholder="06 12 34 56 78" maxlength="14" value="' + esc(S.st.wanted || '06 ') + '">'
    + '<div class="stbuy" data-act="stnumbuy" data-id="' + it.id + '">Acheter</div></div></div>';
}

function stShopView(){
  var h = '<div class="stcoins" data-tip="Les Suncoins sont la monnaie de la boutique du serveur, pas l\'argent du jeu. Le solde se relit à chaque ouverture."><div class="ic">' + SVG.coin + '</div><div><span>Vos Suncoins</span><b>' + S.st.coins + '</b></div></div>';
  if (!S.st.ready) h += '<div class="note" style="margin:0 .2rem .8rem;color:var(--red)">La boutique Suncoins ne répond pas. Les achats sont indisponibles.</div>';

  var nums = stByType('number');
  if (nums.length) {
    h += '<div class="sec">Mon numéro</div>';
    for (var n = 0; n < nums.length; n++) h += stNumberCard(nums[n]);
  }

  var certs = stByType('cert');
  if (certs.length) {
    h += '<div class="sec">Certification</div>';
    for (var c = 0; c < certs.length; c++) {
      var ic = certs[c], snap = ic.file === 'snap';
      h += '<div class="stitem"><div class="th"><img src="' + ASSETS + 'apps/' + (snap ? 'snap.png' : 'x.png') + '" alt=""></div>'
        + '<div class="t"><b>' + esc(ic.name) + cert(true, snap ? 'snap' : '') + '</b><span>' + esc(stPrice(ic.price)) + '</span></div>'
        + (ic.owned ? '<span class="stbuy ok">Obtenu</span>'
                    : '<div class="stbuy" data-act="stbuy" data-id="' + ic.id + '">Acheter</div>') + '</div>';
    }
  }

  var walls = stByType('wall');
  h += '<div class="sec">Fonds d\'écran</div>';
  if (!walls.length) h += '<div class="note" style="margin:0 .2rem .8rem">Aucun fond d\'écran en vente.</div>';
  for (var w = 0; w < walls.length; w++) {
    var iw = walls[w];
    h += '<div class="stitem"><div class="th" data-act="stpreview" data-id="' + iw.id + '" data-tip="Aperçu" style="background-image:url(' + esc(wallSrc(iw.file)) + ')"></div>'
      + '<div class="t"><b>' + esc(iw.name) + '</b><span>' + esc(stPrice(iw.price)) + '</span></div>'
      + (iw.owned ? '<span class="stbuy ok">Obtenu</span>'
                  : '<div class="stbuy" data-act="stbuy" data-id="' + iw.id + '">Acheter</div>') + '</div>';
  }

  var rings = stByType('ring');
  h += '<div class="sec">Sonneries</div>';
  if (!rings.length) h += '<div class="note" style="margin:0 .2rem .8rem">Aucune sonnerie en vente.</div>';
  for (var r = 0; r < rings.length; r++) {
    var ir = rings[r];
    h += '<div class="stitem"><div class="th">' + SVG.speaker + '</div>'
      + '<div class="t"><b>' + esc(ir.name) + '</b><span>' + esc(stPrice(ir.price)) + '</span></div>'
      + '<div class="stbuy play" data-act="playring" data-f="' + esc(ir.file) + '">▶</div>'
      + (ir.owned ? '<span class="stbuy ok">Obtenu</span>'
                  : '<div class="stbuy" data-act="stbuy" data-id="' + ir.id + '">Acheter</div>') + '</div>';
  }
  return h;
}

function stMineView(){
  var walls = storeWalls(), rings = storeRings(), mycerts = [];
  for (var c = 0; c < S.st.list.length; c++) if (S.st.list[c].type === 'cert' && S.st.list[c].owned) mycerts.push(S.st.list[c]);
  if (!walls.length && !rings.length && !mycerts.length) {
    return '<div class="empty">' + SVG.coin + 'Aucun achat<br><small style="font-weight:400">Ce que vous achetez apparaît ici.</small></div>';
  }
  var h = '';
  if (mycerts.length) {
    h += '<div class="sec">Certification</div>';
    for (var c = 0; c < mycerts.length; c++) {
      var mc = mycerts[c], msnap = mc.file === 'snap';
      h += '<div class="stitem"><div class="th"><img src="' + ASSETS + 'apps/' + (msnap ? 'snap.png' : 'x.png') + '" alt=""></div>'
        + '<div class="t"><b>' + esc(mc.name) + cert(true, msnap ? 'snap' : '') + '</b><span>Visible sur votre profil</span></div>'
        + '<span class="stbuy on">Active</span></div>';
    }
  }
  if (walls.length) {
    h += '<div class="sec">Fonds d\'écran</div>';
    for (var i = 0; i < walls.length; i++) {
      var w = walls[i], on = S.settings.wallpaper === w.id;
      h += '<div class="stitem"><div class="th" data-act="stpreview" data-id="' + w.id + '" data-tip="Aperçu" style="background-image:url(' + esc(wallSrc(w.file)) + ')"></div>'
        + '<div class="t"><b>' + esc(w.name) + '</b></div>'
        + (on ? '<span class="stbuy on">Actif</span>'
              : '<div class="stbuy use" data-act="wall" data-id="' + esc(w.id) + '">Utiliser</div>') + '</div>';
    }
  }
  if (rings.length) {
    h += '<div class="sec">Sonneries</div>';
    for (var r = 0; r < rings.length; r++) {
      var rg = rings[r], onr = S.settings.ringtone === rg.file;
      h += '<div class="stitem"><div class="th">' + SVG.speaker + '</div>'
        + '<div class="t"><b>' + esc(rg.name) + '</b></div>'
        + '<div class="stbuy play" data-act="playring" data-f="' + esc(rg.file) + '">▶</div>'
        + (onr ? '<span class="stbuy on">Active</span>'
               : '<div class="stbuy use" data-act="setring" data-f="' + esc(rg.file) + '" data-s="' + (rg.secs || 0) + '">Utiliser</div>') + '</div>';
    }
  }
  return h;
}

var ST_KIND = {number:'Numéro', wall:'Fond', ring:'Sonnerie', cert:'Certif'};

function stAdminView(){
  var f = S.st.form;
  var h = '<div class="note" style="margin:0 .2rem .8rem">Réservé aux superadmins. Un fond accepte un fichier du dossier <b>materials/sunseteasy_iphone/wallpapers/</b> ou un lien d\'image. Un lien Discord est recopié sur le salon du téléphone, il ne périmera pas ; collez-le entier, tout de suite après l\'avoir copié. Une sonnerie doit être un fichier déjà présent dans <b>sound/</b>, chemin compris, par exemple sunseteasy_iphone/ring2.wav.</div>';

  h += '<div class="sec">' + (f.id > 0 ? 'Modifier l\'article' : 'Nouvel article') + '</div>';
  if (f.id === 0) {
    h += '<div class="sttypes">'
      + '<div class="sttype' + (f.type === 'wall' ? ' on' : '') + '" data-act="stftype" data-t="wall">Fond d\'écran</div>'
      + '<div class="sttype' + (f.type === 'ring' ? ' on' : '') + '" data-act="stftype" data-t="ring">Sonnerie</div></div>';
  }
  h += '<div class="list"><div class="field"><label>Nom</label><input id="stfN" maxlength="32" value="' + esc(f.name) + '"></div>'
     + '<div class="field"><label>Fichier</label><input id="stfF" maxlength="512" placeholder="' + (f.type === 'ring' ? 'sunseteasy_iphone/ring2.wav' : 'mafouille.jpg ou lien Discord') + '" value="' + esc(f.file) + '"></div>'
     + '<div class="field"><label>Prix</label><input id="stfP" maxlength="7" placeholder="100" value="' + esc(f.price) + '"></div>'
     + (f.type === 'ring' ? '<div class="field"><label>Durée (s)</label><input id="stfS" maxlength="3" placeholder="3" value="' + esc(f.secs) + '"></div>' : '')
     + '</div>';
  h += '<div style="height:.7rem"></div><div class="btn blue" data-act="stfsave">' + (f.id > 0 ? 'Enregistrer' : 'Ajouter l\'article') + '</div>';
  if (f.id > 0) h += '<div style="height:.5rem"></div><div class="btn grey" data-act="stfnew">Annuler la modification</div>';

  h += '<div class="sec">Catalogue (' + S.st.list.length + ')</div>';
  for (var i = 0; i < S.st.list.length; i++) {
    var it = S.st.list[i];
    h += '<div class="stadm"><div class="hd"><span class="k">' + esc(ST_KIND[it.type] || it.type) + '</span>'
      + '<b>' + esc(it.name) + '</b><span style="font-size:.8rem;color:var(--yellow);font-weight:700">' + it.price + '</span>'
      + '<span class="e" data-act="stfedit" data-id="' + it.id + '">Modifier</span>'
      + ((it.type === 'number' || it.type === 'cert') ? '' : '<span class="x" data-act="stfdel" data-id="' + it.id + '">×</span>')
      + '</div>' + (it.file ? '<div class="fl">' + esc(String(it.file).replace(/\?.*$/, '')) + (it.msg ? ' · hébergé' : '') + (it.secs ? ' · ' + it.secs + ' s' : '') + '</div>' : '') + '</div>';
  }
  return h;
}

/* La saisie du formulaire survit aux redessins */
function stBindForm(){
  var m = {stfN:'name', stfF:'file', stfP:'price', stfS:'secs'};
  Object.keys(m).forEach(function(id){
    var el = $(id); if (!el) return;
    el.oninput = function(){
      if (id === 'stfP' || id === 'stfS') { var v = el.value.replace(/\D/g, ''); if (v !== el.value) el.value = v; }
      S.st.form[m[id]] = el.value;
    };
  });
  var n = $('stnum');
  /* Un seul gestionnaire : il formate (06 fixe, 10 chiffres, espaces) PUIS memorise la saisie,
     sinon la memorisation ecraserait l'attribut oninput du champ et plus rien ne serait limite */
  if (n) n.oninput = function(){ n.value = typeNumPrefix(n.value); S.st.wanted = n.value; };
}

APPS.store = function(a){
  var tab = S.tab.store || 'shop';
  if (tab === 'admin' && !S.st.admin) tab = 'shop';

  var tabs = [
    {id:'shop', name:'Boutique', svg:SVG.coin},
    {id:'mine', name:'Mes achats', svg:SVG.tag}
  ];
  if (S.st.admin) tabs.push({id:'admin', name:'Gérer', svg:SVG.sliders});
  setTabs(tabs, tab);

  if (!S.st.loaded) { head('Store'); storeLoad(); body('<div class="empty">Chargement de la boutique…</div>'); return; }
  /* Le premier chargement part au demarrage du telephone, souvent AVANT que
     la boutique Suncoins ait charge le solde : on redemande a chaque
     ouverture, l'ecran se retouche sans clignoter. */
  if (!S.st.refetched) { S.st.refetched = true; storeLoad(); }

  if (tab === 'mine') { head('Mes achats', {action:'strefresh', actionIcon:SVG.refresh}); body(stMineView()); return; }
  if (tab === 'admin') { head('Gérer', {action:'strefresh', actionIcon:SVG.refresh}); body(stAdminView()); stBindForm(); return; }

  head('Store', {action:'strefresh', actionIcon:SVG.refresh});
  body(stShopView());
  stBindForm();
};

/* ---- Jeux ----
   Cinq jeux courts, tout en local : rien ne part au serveur, seuls les records
   sont rangés dans les réglages du téléphone. Chaque jeu redessine sa propre
   boite (#gmbox) pour ne pas rejouer le fondu ni remonter la page. */

var GAMES = [
  {id:'2048',    name:'2048',     sub:'Fusionnez les tuiles',   color:'#e8a33d', best:'score'},
  {id:'mines',   name:'Démineur', sub:'8 par 8, 10 mines',      color:'#4d8df6', best:'time'},
  {id:'snake',   name:'Snake',    sub:'Mangez, grandissez',     color:'#1d9c4a', best:'score'},
  {id:'morpion', name:'Morpion',  sub:'Contre le téléphone',    color:'#b06cf5', best:'wins'},
  {id:'memory',  name:'Memory',   sub:'Retrouvez les paires',   color:'#ff6b6b', best:'moves'}
];

function gmScores(){ S.settings.scores = S.settings.scores || {}; return S.settings.scores; }
function gmBest(id){ return gmScores()[id] || 0; }
function gmRecord(id, value, lowerIsBetter){
  var sc = gmScores(), cur = sc[id] || 0;
  if (!cur || (lowerIsBetter ? value < cur : value > cur)) { sc[id] = value; saveSettings(); }
}
function gmBestLabel(g){
  var v = gmBest(g.id);
  if (!v) return '';
  if (g.best === 'time') return 'Record ' + v + ' s';
  if (g.best === 'moves') return 'Record ' + v + ' coups';
  if (g.best === 'wins') return v + ' victoire' + (v > 1 ? 's' : '');
  return 'Record ' + v;
}
function gmById(id){ for (var i = 0; i < GAMES.length; i++) if (GAMES[i].id === id) return GAMES[i]; return null; }

/* Arrête tout ce qui tourne en fond quand on quitte un jeu */
function gmStop(){
  wantKeyboard(false);
  if (S.gm && S.gm.timer) { clearInterval(S.gm.timer); S.gm.timer = null; }
  if (S.gm && S.gm.wait) { clearTimeout(S.gm.wait); S.gm.wait = null; }
}

function gmBox(html){ var b = $('gmbox'); if (b) b.innerHTML = html; }
function gmSay(msg, cls){ var m = $('gmmsg'); if (m) { m.textContent = msg || ''; m.className = 'gmmsg ' + (cls || ''); } }
function gmStat(id, v){ var e = $(id); if (e) e.textContent = v; }

/* ---------- 2048 ---------- */
function g2New(){
  gmStop();
  S.gm = {b:[], score:0, over:false};
  for (var i = 0; i < 16; i++) S.gm.b.push(0);
  g2Add(); g2Add();
}
function g2Add(){
  var free = [];
  for (var i = 0; i < 16; i++) if (!S.gm.b[i]) free.push(i);
  if (!free.length) return;
  S.gm.b[free[Math.floor(Math.random() * free.length)]] = Math.random() < 0.9 ? 2 : 4;
}
function g2Stuck(){
  for (var i = 0; i < 16; i++) {
    if (!S.gm.b[i]) return false;
    var r = Math.floor(i / 4), c = i % 4;
    if (c < 3 && S.gm.b[i] === S.gm.b[i + 1]) return false;
    if (r < 3 && S.gm.b[i] === S.gm.b[i + 4]) return false;
  }
  return true;
}
/* dir : 0 haut, 1 droite, 2 bas, 3 gauche */
function g2Move(dir){
  if (S.gm.over) return;
  var b = S.gm.b, moved = false;
  for (var k = 0; k < 4; k++) {
    var cells = [];
    for (var j = 0; j < 4; j++) {
      var r, c;
      if (dir === 3) { r = k; c = j; }
      else if (dir === 1) { r = k; c = 3 - j; }
      else if (dir === 0) { r = j; c = k; }
      else { r = 3 - j; c = k; }
      cells.push(r * 4 + c);
    }
    var vals = [];
    for (var a = 0; a < 4; a++) if (b[cells[a]]) vals.push(b[cells[a]]);
    var out = [];
    for (var v = 0; v < vals.length; v++) {
      if (vals[v] === vals[v + 1]) { out.push(vals[v] * 2); S.gm.score += vals[v] * 2; v++; }
      else out.push(vals[v]);
    }
    while (out.length < 4) out.push(0);
    for (var o = 0; o < 4; o++) {
      if (b[cells[o]] !== out[o]) moved = true;
      b[cells[o]] = out[o];
    }
  }
  if (moved) g2Add();
  if (g2Stuck()) { S.gm.over = true; gmRecord('2048', S.gm.score, false); }
  g2Draw();
}
function g2Draw(){
  var h = '<div class="g2" id="g2board">';
  for (var i = 0; i < 16; i++) {
    var v = S.gm.b[i];
    h += '<i class="' + (v ? (v > 2048 ? 'big' : 'v' + v) : '') + '">' + (v || '') + '</i>';
  }
  h += '</div>';
  h += '<div class="gpad"><div></div><div data-act="g2move" data-d="0">' + SVG.arrUp + '</div><div></div>'
     + '<div data-act="g2move" data-d="3">' + SVG.arrLeft + '</div>'
     + '<div data-act="g2move" data-d="2">' + SVG.arrDown + '</div>'
     + '<div data-act="g2move" data-d="1">' + SVG.arrRight + '</div></div>';
  gmBox(h);
  gmStat('gmS1', S.gm.score);
  gmStat('gmS2', gmBest('2048'));
  gmSay(S.gm.over ? 'Perdu ! Touchez Rejouer.' : '', S.gm.over ? 'lose' : '');
  g2Swipe();
}
/* glisser du doigt ou de la souris sur la grille */
function g2Swipe(){
  var el = $('g2board'); if (!el) return;
  var sx = 0, sy = 0, on = false;
  el.onmousedown = function(e){ on = true; sx = e.clientX; sy = e.clientY; };
  el.onmouseup = function(e){
    if (!on) return; on = false;
    var dx = e.clientX - sx, dy = e.clientY - sy;
    if (Math.abs(dx) < 18 && Math.abs(dy) < 18) return;
    g2Move(Math.abs(dx) > Math.abs(dy) ? (dx > 0 ? 1 : 3) : (dy > 0 ? 2 : 0));
  };
}

/* ---------- Démineur ---------- */
var MN_W = 8, MN_N = 10;
function mnNew(){
  gmStop();
  S.gm = {mine:[], open:[], flag:[], over:false, win:false, flagMode:false, start:0, left:MN_N};
  for (var i = 0; i < MN_W * MN_W; i++) { S.gm.mine.push(false); S.gm.open.push(false); S.gm.flag.push(false); }
  var placed = 0;
  while (placed < MN_N) {
    var k = Math.floor(Math.random() * MN_W * MN_W);
    if (!S.gm.mine[k]) { S.gm.mine[k] = true; placed++; }
  }
}
function mnCount(i){
  var r = Math.floor(i / MN_W), c = i % MN_W, n = 0;
  for (var dr = -1; dr <= 1; dr++) for (var dc = -1; dc <= 1; dc++) {
    var rr = r + dr, cc = c + dc;
    if ((dr || dc) && rr >= 0 && rr < MN_W && cc >= 0 && cc < MN_W && S.gm.mine[rr * MN_W + cc]) n++;
  }
  return n;
}
function mnReveal(i){
  if (S.gm.open[i] || S.gm.flag[i]) return;
  S.gm.open[i] = true;
  if (mnCount(i) > 0) return;
  var r = Math.floor(i / MN_W), c = i % MN_W;
  for (var dr = -1; dr <= 1; dr++) for (var dc = -1; dc <= 1; dc++) {
    var rr = r + dr, cc = c + dc;
    if (rr >= 0 && rr < MN_W && cc >= 0 && cc < MN_W) mnReveal(rr * MN_W + cc);
  }
}
function mnTap(i){
  if (S.gm.over) return;
  if (!S.gm.start) S.gm.start = Date.now();
  if (S.gm.flagMode) {
    if (S.gm.open[i]) return;
    S.gm.flag[i] = !S.gm.flag[i];
    S.gm.left += S.gm.flag[i] ? -1 : 1;
  } else {
    if (S.gm.mine[i]) { S.gm.over = true; }
    else mnReveal(i);
  }
  var hidden = 0;
  for (var k = 0; k < MN_W * MN_W; k++) if (!S.gm.open[k] && !S.gm.mine[k]) hidden++;
  if (!hidden && !S.gm.over) {
    S.gm.over = true; S.gm.win = true;
    gmRecord('mines', Math.max(1, Math.round((Date.now() - S.gm.start) / 1000)), true);
  }
  mnDraw();
}
function mnDraw(){
  var h = '<div class="gm8">';
  for (var i = 0; i < MN_W * MN_W; i++) {
    var cls = '', txt = '';
    if (S.gm.over && S.gm.mine[i]) { cls = 'bo'; txt = '✱'; }
    else if (S.gm.flag[i]) { cls = 'fl'; txt = '⚑'; }
    else if (S.gm.open[i]) { var n = mnCount(i); cls = 'op' + (n ? ' n' + n : ''); txt = n || ''; }
    h += '<i class="' + cls + '" data-act="mntap" data-i="' + i + '">' + txt + '</i>';
  }
  h += '</div>';
  h += '<div style="height:.8rem"></div><div class="btn ' + (S.gm.flagMode ? 'blue' : 'grey') + '" data-act="mnflag">'
     + (S.gm.flagMode ? 'Mode drapeau activé' : 'Poser un drapeau') + '</div>';
  gmBox(h);
  gmStat('gmS1', S.gm.left);
  gmStat('gmS2', gmBest('mines') ? gmBest('mines') + ' s' : '—');
  gmSay(S.gm.over ? (S.gm.win ? 'Gagné !' : 'Boum ! Perdu.') : '', S.gm.over ? (S.gm.win ? 'win' : 'lose') : '');
}

/* ---------- Snake ---------- */
var SN_W = 13;
function snNewGame(){
  gmStop();
  S.gm = {sn:[{x:6, y:6}], dir:{x:1, y:0}, next:{x:1, y:0}, food:null, score:0, over:false, timer:null};
  snFood();
  S.gm.timer = setInterval(snTick, 200);
}
function snFood(){
  var free = [];
  for (var y = 0; y < SN_W; y++) for (var x = 0; x < SN_W; x++) {
    var hit = false;
    for (var i = 0; i < S.gm.sn.length; i++) if (S.gm.sn[i].x === x && S.gm.sn[i].y === y) { hit = true; break; }
    if (!hit) free.push({x:x, y:y});
  }
  S.gm.food = free.length ? free[Math.floor(Math.random() * free.length)] : null;
}
function snTick(){
  if (S.app !== 'games' || !S.sub || S.sub.param !== 'snake' || S.locked || !S.open) { gmStop(); return; }
  if (S.gm.over) return;
  S.gm.dir = S.gm.next;
  var head = {x:S.gm.sn[0].x + S.gm.dir.x, y:S.gm.sn[0].y + S.gm.dir.y};
  if (head.x < 0 || head.y < 0 || head.x >= SN_W || head.y >= SN_W) { snDie(); return; }
  for (var i = 0; i < S.gm.sn.length - 1; i++) if (S.gm.sn[i].x === head.x && S.gm.sn[i].y === head.y) { snDie(); return; }
  S.gm.sn.unshift(head);
  if (S.gm.food && head.x === S.gm.food.x && head.y === S.gm.food.y) { S.gm.score += 10; snFood(); }
  else S.gm.sn.pop();
  snDraw();
}
function snDie(){
  S.gm.over = true;
  gmStop();
  gmRecord('snake', S.gm.score, false);
  snDraw();
}
function snTurn(dx, dy){
  if (!S.gm.sn || S.gm.over) return;
  if (S.gm.dir.x === -dx && S.gm.dir.y === -dy) return;
  S.gm.next = {x:dx, y:dy};
}
function snDraw(){
  var grid = [];
  for (var i = 0; i < SN_W * SN_W; i++) grid.push('');
  for (var k = 0; k < S.gm.sn.length; k++) grid[S.gm.sn[k].y * SN_W + S.gm.sn[k].x] = k === 0 ? 'h' : 's';
  if (S.gm.food) grid[S.gm.food.y * SN_W + S.gm.food.x] = 'f';
  var h = '<div class="gsn">';
  for (var g = 0; g < grid.length; g++) h += '<i class="' + grid[g] + '"></i>';
  h += '</div>';
  h += '<div class="gpad"><div></div><div data-act="snturn" data-d="0">' + SVG.arrUp + '</div><div></div>'
     + '<div data-act="snturn" data-d="3">' + SVG.arrLeft + '</div>'
     + '<div data-act="snturn" data-d="2">' + SVG.arrDown + '</div>'
     + '<div data-act="snturn" data-d="1">' + SVG.arrRight + '</div></div>';
  gmBox(h);
  gmStat('gmS1', S.gm.score);
  gmStat('gmS2', gmBest('snake'));
  gmSay(S.gm.over ? 'Perdu ! Touchez Rejouer.' : '', S.gm.over ? 'lose' : '');
}

/* ---------- Morpion ---------- */
var TT_LINES = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]];
function ttNew(){ gmStop(); S.gm = {b:['','','','','','','','',''], over:false, win:null, msg:''}; }
function ttWinner(b){
  for (var i = 0; i < TT_LINES.length; i++) {
    var l = TT_LINES[i];
    if (b[l[0]] && b[l[0]] === b[l[1]] && b[l[1]] === b[l[2]]) return {who:b[l[0]], line:l};
  }
  return null;
}
function ttFull(b){ for (var i = 0; i < 9; i++) if (!b[i]) return false; return true; }
/* minimax : neuf cases, autant jouer parfaitement */
function ttScore(b, me, turn){
  var w = ttWinner(b);
  if (w) return w.who === me ? 1 : -1;
  if (ttFull(b)) return 0;
  var best = turn === me ? -2 : 2;
  for (var i = 0; i < 9; i++) {
    if (b[i]) continue;
    b[i] = turn;
    var sc = ttScore(b, me, turn === 'X' ? 'O' : 'X');
    b[i] = '';
    if (turn === me) { if (sc > best) best = sc; } else { if (sc < best) best = sc; }
  }
  return best;
}
function ttAI(){
  var best = -2, move = -1;
  for (var i = 0; i < 9; i++) {
    if (S.gm.b[i]) continue;
    S.gm.b[i] = 'O';
    var sc = ttScore(S.gm.b, 'O', 'X');
    S.gm.b[i] = '';
    if (sc > best) { best = sc; move = i; }
  }
  if (move >= 0) S.gm.b[move] = 'O';
}
function ttTap(i){
  if (S.gm.over || S.gm.b[i]) return;
  S.gm.b[i] = 'X';
  var w = ttWinner(S.gm.b);
  if (!w && !ttFull(S.gm.b)) { ttAI(); w = ttWinner(S.gm.b); }
  if (w) {
    S.gm.over = true; S.gm.win = w;
    if (w.who === 'X') { gmRecord('morpion', gmBest('morpion') + 1, false); S.gm.msg = 'Gagné !'; }
    else S.gm.msg = 'Perdu.';
  } else if (ttFull(S.gm.b)) { S.gm.over = true; S.gm.msg = 'Match nul.'; }
  ttDraw();
}
function ttDraw(){
  var h = '<div class="gtt">';
  for (var i = 0; i < 9; i++) {
    var v = S.gm.b[i];
    var win = S.gm.win && S.gm.win.line.indexOf(i) >= 0;
    h += '<i class="' + (v === 'X' ? 'x' : (v === 'O' ? 'o' : '')) + (win ? ' win' : '') + '" data-act="tttap" data-i="' + i + '">' + (v || '') + '</i>';
  }
  gmBox(h + '</div>');
  gmStat('gmS1', gmBest('morpion'));
  gmStat('gmS2', 'X');
  gmSay(S.gm.msg || '', S.gm.win ? (S.gm.win.who === 'X' ? 'win' : 'lose') : '');
}

/* ---------- Memory ---------- */
var MEM_ICONS = ['heart', 'badge', 'printer', 'tag', 'flag', 'shield', 'users', 'lock'];
function memNew(){
  gmStop();
  var deck = [];
  for (var i = 0; i < MEM_ICONS.length; i++) { deck.push(i); deck.push(i); }
  for (var j = deck.length - 1; j > 0; j--) { var k = Math.floor(Math.random() * (j + 1)); var t = deck[j]; deck[j] = deck[k]; deck[k] = t; }
  S.gm = {deck:deck, up:[], done:[], moves:0, over:false, wait:null};
  for (var d = 0; d < deck.length; d++) S.gm.done.push(false);
}
function memTap(i){
  if (S.gm.wait || S.gm.done[i] || S.gm.up.indexOf(i) >= 0 || S.gm.over) return;
  S.gm.up.push(i);
  if (S.gm.up.length === 2) {
    S.gm.moves++;
    var a = S.gm.up[0], b = S.gm.up[1];
    if (S.gm.deck[a] === S.gm.deck[b]) {
      S.gm.done[a] = true; S.gm.done[b] = true; S.gm.up = [];
      var left = 0;
      for (var k = 0; k < S.gm.done.length; k++) if (!S.gm.done[k]) left++;
      if (!left) { S.gm.over = true; gmRecord('memory', S.gm.moves, true); }
    } else {
      S.gm.wait = setTimeout(function(){ S.gm.up = []; S.gm.wait = null; memDraw(); }, 700);
    }
  }
  memDraw();
}
function memDraw(){
  var h = '<div class="gmem">';
  for (var i = 0; i < S.gm.deck.length; i++) {
    var shown = S.gm.done[i] || S.gm.up.indexOf(i) >= 0;
    h += '<i class="' + (S.gm.done[i] ? 'done' : (shown ? 'up' : 'back')) + '" data-act="memtap" data-i="' + i + '">'
      + (shown ? SVG[MEM_ICONS[S.gm.deck[i]]] : '?') + '</i>';
  }
  gmBox(h + '</div>');
  gmStat('gmS1', S.gm.moves);
  gmStat('gmS2', gmBest('memory') || '—');
  gmSay(S.gm.over ? 'Terminé en ' + S.gm.moves + ' coups !' : '', S.gm.over ? 'win' : '');
}

/* ---------- l'écran ---------- */
var GM_START = {'2048':g2New, mines:mnNew, snake:snNewGame, morpion:ttNew, memory:memNew};
var GM_DRAW = {'2048':g2Draw, mines:mnDraw, snake:snDraw, morpion:ttDraw, memory:memDraw};
var GM_LABEL = {
  '2048':   ['Score', 'Record'],
  mines:    ['Mines', 'Record'],
  snake:    ['Score', 'Record'],
  morpion:  ['Victoires', 'Vous'],
  memory:   ['Coups', 'Record']
};

APPS.games = function(a){
  if (S.sub && S.sub.name === 'g') {
    var g = gmById(S.sub.param);
    if (!g) { S.sub = null; render(); return; }
    head(g.name, {backLabel:'Jeux', action:'gmreplay', actionLabel:'Rejouer'});

    var lab = GM_LABEL[g.id];
    body('<div class="gmbar"><div class="gmstat"><span>' + esc(lab[0]) + '</span><b id="gmS1">0</b></div>'
       + '<div class="gmstat"><span>' + esc(lab[1]) + '</span><b id="gmS2">0</b></div></div>'
       + '<div class="gmmsg" id="gmmsg"></div><div id="gmbox"></div>');

    if (!S.gm || S.gm.game !== g.id) { GM_START[g.id](); S.gm.game = g.id; }
    GM_DRAW[g.id]();
    return;
  }

  gmStop();
  head('Jeux');
  var h = '<div class="note" style="margin:0 .2rem .8rem">Cinq jeux pour patienter. 2048 et Snake se jouent aussi au clavier, en ZQSD ou avec les flèches. Les records restent sur votre téléphone.</div><div class="gmgrid">';
  for (var i = 0; i < GAMES.length; i++) {
    var gg = GAMES[i], best = gmBestLabel(gg);
    h += '<div class="gmcard" data-act="gmopen" data-id="' + gg.id + '">'
      + '<div class="ic" style="background:' + gg.color + '">' + SVG['gm_' + gg.id] + '</div>'
      + '<b>' + esc(gg.name) + '</b><span>' + esc(gg.sub) + '</span>'
      + (best ? '<div class="best">' + esc(best) + '</div>' : '') + '</div>';
  }
  body(h + '</div>');
};

/* ---- Sécurité du domicile ---- */
function scLoad(){ setTimeout(function(){ try { gmod.Security(); } catch(e){} }, 0); }

function scWatch(bOn){
  clearInterval(S.sc.timer);
  S.sc.timer = null;
  if (!bOn) return;
  S.sc.timer = setInterval(function(){
    if (S.app !== 'security' || S.locked || !S.open) { scWatch(false); return; }
    scLoad();
  }, 5000);
}

var SC_LOG = {
  start: {label:'Cracker posé',      cls:'warn'},
  done:  {label:'Porte forcée',      cls:'warn'},
  fail:  {label:'Tentative échouée', cls:''},
  abort: {label:'Cracker retiré',    cls:'safe'}
};

function scBanner(){
  if (S.sc.alarm > 0) {
    return '<div class="secalarm">' + SVG.siren + '<div><b>Effraction en cours</b><span>'
      + S.sc.alarm + ' keypad' + (S.sc.alarm > 1 ? 's' : '') + ' sous attaque · rentrez vite</span></div></div>';
  }
  var forced = 0;
  for (var i = 0; i < S.sc.list.length; i++) if (S.sc.list[i].hacked) forced++;
  if (forced > 0) {
    return '<div class="secalarm" style="animation:none;background:linear-gradient(135deg,#ffa94d,#e8590c)">' + SVG.lock
      + '<div><b>Porte laissée ouverte</b><span>' + forced + ' keypad' + (forced > 1 ? 's' : '') + ' cracké' + (forced > 1 ? 's' : '') + ' · à réinitialiser</span></div></div>';
  }
  return '<div class="seccalm">' + SVG.shield + '<div><b>Domicile sécurisé</b><span>'
    + S.sc.list.length + ' keypad' + (S.sc.list.length > 1 ? 's' : '') + ' surveillé' + (S.sc.list.length > 1 ? 's' : '') + '</span></div></div>';
}

function scRows(){
  var h = '';
  for (var i = 0; i < S.sc.list.length; i++) {
    var k = S.sc.list[i], tag, cls;
    if (k.cracking)   { tag = 'Attaque'; cls = 'warn'; }
    else if (k.hacked){ tag = 'Ouvert';  cls = 'open'; }
    else if (k.safe)  { tag = 'Blindé';  cls = 'safe'; }
    else              { tag = 'Fermé';   cls = ''; }

    h += '<div class="row" style="cursor:default"><div class="ico" style="background:' + (k.cracking ? 'var(--red)' : (k.hacked ? 'var(--orange)' : 'var(--blue)')) + '">' + SVG.lock + '</div>'
      + '<div class="t"><b>' + esc(k.name) + '</b><span>' + esc(k.auth) + ' · ' + k.dist + ' m'
      + (k.shield > 0 ? ' · blindage ' + k.shield : '') + '</span></div>'
      + '<span class="sectag ' + cls + '">' + tag + '</span></div>';
  }
  return h;
}

function scLogRows(){
  if (!S.sc.log.length) return '<div class="row" style="cursor:default"><div class="t"><span>Aucune tentative enregistrée.</span></div></div>';
  var h = '';
  for (var i = 0; i < S.sc.log.length; i++) {
    var l = S.sc.log[i], m = SC_LOG[l.state] || SC_LOG.fail;
    h += '<div class="row" style="cursor:default"><div class="t"><b>' + esc(l.who) + '</b>'
      + '<span>' + esc(m.label) + (l.name ? ' · ' + esc(l.name) : '') + '</span></div>'
      + '<span class="time">il y a ' + ago(l.time) + '</span></div>';
  }
  return h;
}

/* Meme principe que Printers : on repeint sans rejouer le fondu */
function scPatch(){
  var b = $('scban'), l = $('sclist'), g = $('sclog');
  if (!b || !l || !g || !S.sc.list.length) return false;
  b.innerHTML = scBanner();
  l.innerHTML = scRows();
  g.innerHTML = scLogRows();
  return true;
}

APPS.security = function(a){
  head('Sécurité', {action:'screfresh', actionIcon:SVG.refresh});
  scWatch(true);

  if (!S.sc.loaded) { scLoad(); body('<div class="empty">Contrôle de vos accès…</div>'); return; }

  if (!S.sc.list.length) {
    body('<div class="empty">' + SVG.shield + 'Aucun keypad<br><small style="font-weight:400">Posez un keypad chez vous pour surveiller vos portes.</small></div>');
    return;
  }

  body('<div id="scban">' + scBanner() + '</div>'
     + '<div class="sec">Mes accès</div><div class="list" id="sclist">' + scRows() + '</div>'
     + '<div class="sec">Dernières tentatives</div><div class="list seclog" id="sclog">' + scLogRows() + '</div>'
     + '<div class="note" style="margin:.8rem .2rem 0">Vous êtes prévenu dès qu\'un cracker est posé sur une de vos portes, même téléphone rangé.</div>');
};

/* ---- Famille ---- */
function faLoad(){ setTimeout(function(){ try { gmod.Family(); } catch(e){} }, 0); }

function famBubble(m){
  var mine = m.id && S.fa.mySteam && m.id === S.fa.mySteam;
  return '<div class="fambub ' + (mine ? 'me' : 'them') + '">'
       + (mine ? '' : '<b>' + esc(m.who) + '</b>')
       + esc(m.text) + '<time>' + fmtClock(m.time) + '</time></div>';
}

function famChatView(f){
  var h = '<div class="conv" id="famconv">';
  for (var i = 0; i < S.fa.chat.length; i++) h += famBubble(S.fa.chat[i]);
  if (!S.fa.chat.length) h += '<div class="empty" style="padding:2rem 0">Aucun message.<br><small style="font-weight:400">Lancez la discussion avec votre famille.</small></div>';
  h += '</div>';
  if (f.canChat) {
    h += '<div style="height:3.4rem"></div>'
       + '<div class="compose intabs"><input id="famIn" placeholder="Message à la famille" maxlength="300"><div class="send off" id="famSend" data-act="famsend">' + SVG.send + '</div></div>';
  } else {
    h += '<div class="note" style="margin:.6rem .9rem">Votre rang ne vous autorise pas à écrire dans le chat.</div>';
  }
  return h;
}

function famTerrView(f){
  var t = f.territories || [];
  if (!t.length) return '<div class="empty">' + SVG.flag + 'Aucun territoire<br><small style="font-weight:400">Capturez une zone en groupe pour la voir ici.</small></div>';
  var h = '<div class="note" style="margin:0 .2rem .8rem">Vous êtes prévenu dès qu\'une autre famille entre sur un de vos territoires.</div><div class="list">';
  for (var i = 0; i < t.length; i++) {
    h += '<div class="row" style="cursor:default"><div class="ico" style="background:#7c3aed">' + SVG.flag + '</div>'
      + '<div class="t"><b>' + esc(t[i].name) + '</b><span>' + (t[i].since > 0 ? 'Tenu depuis ' + ago(t[i].since) : 'Sous contrôle') + '</span></div></div>';
  }
  return h + '</div>';
}

APPS.family = function(a){
  if (!S.fa.loaded) { setTabs(null); head('Famille'); faLoad(); body('<div class="empty">Chargement…</div>'); return; }

  var f = S.fa.data;
  if (!f) {
    setTabs(null);
    head('Famille');
    body('<div class="empty">' + SVG.users + 'Aucune famille<br><small style="font-weight:400">Rejoignez ou créez une famille en jeu pour la suivre ici.</small></div>');
    return;
  }

  var tab = S.tab.family || 'members';
  setTabs([
    {id:'members', name:'Famille',     svg:SVG.users},
    {id:'chat',    name:'Chat',        svg:SVG.msg},
    {id:'terr',    name:'Territoires', svg:SVG.flag}
  ], tab);

  if (tab === 'chat') {
    S.fa.unread = 0;
    head(esc(f.name), {small:true, action:'farefresh', actionIcon:SVG.refresh});
    body(famChatView(f));
    var b = $('abody'); b.scrollTop = b.scrollHeight;
    var inp = $('famIn');
    if (inp) {
      inp.focus();
      inp.oninput = function(){ $('famSend').className = 'send' + (inp.value.trim() ? '' : ' off'); };
      inp.onkeydown = function(e){ if (e.keyCode === 13 || e.key === 'Enter') ACT.famsend(); };
    }
    return;
  }

  if (tab === 'terr') {
    head('Territoires', {action:'farefresh', actionIcon:SVG.refresh});
    body(famTerrView(f));
    return;
  }

  head('Famille', {action:'farefresh', actionIcon:SVG.refresh});

  var pct = f.expMax > 0 ? Math.max(0, Math.min(100, Math.round(f.exp / f.expMax * 100))) : 0;
  var online = 0;
  for (var i = 0; i < f.members.length; i++) if (f.members[i].online) online++;

  var h = '<div class="famhero"><div class="lv">Niveau ' + f.level + '</div><h2>' + esc(f.name) + '</h2>'
        + '<div class="fambar"><i style="width:' + pct + '%"></i></div>'
        + '<div class="famxp"><span>' + f.exp + ' XP</span><span>' + (f.expMax > 0 ? f.expMax + ' XP' : 'niveau max') + '</span></div></div>';

  h += '<div class="famstats">'
     + '<div class="famstat"><span>Coffre</span><b>' + eur(f.money) + '</b></div>'
     + '<div class="famstat"><span>Membres</span><b>' + f.members.length + ' / ' + f.max + '</b></div></div>';

  h += '<div class="sec">Membres · ' + online + ' en ligne</div><div class="list">';
  for (var j = 0; j < f.members.length; j++) {
    var m = f.members[j];
    /* f.web : reponse du telephone web, qui ne connait ni le metier ni la distance */
    var sub = m.online ? (f.web ? (m.job || 'En jeu') : (m.job + (m.dist > 0 ? ' · ' + m.dist + ' m' : ' · ici'))) : 'Hors ligne';
    if (m.me) sub = 'Vous · ' + sub;
    h += '<div class="row" style="cursor:default"><div class="av"' + (m.online ? ' style="background:linear-gradient(160deg,#c084fc,#7c3aed)"' : '') + '>' + esc(initials(m.name)) + '</div>'
      + '<div class="t"><b>' + esc(m.name) + '</b><span>' + esc(sub) + '</span></div>'
      + '<div class="dot" style="background:' + (m.online ? 'var(--green)' : 'var(--grey2)') + '"></div>'
      + '<span class="famrole' + (m.owner ? ' boss' : '') + '">' + esc(m.role) + '</span></div>';
  }
  h += '</div>';
  h += '<div class="note" style="margin:.8rem .2rem 0">La gestion de la famille reste dans le menu en jeu. Seul le chat est utilisable ici.</div>';
  body(h);
};

/* ---- Darknet ----
   Application cachée. Sept taps sur l'heure en moins de quatre secondes lancent
   une fausse intrusion en plein écran, puis le réseau s'ouvre. Même moteur que
   les annonces, mais un pseudo à la place du nom, et une catégorie `dark_`. */

var DK_CATS = [
  {id:'tous',         name:'Tout'},
  {id:'dark_arme',    name:'Armes'},
  {id:'dark_drogue',  name:'Drogues'},
  {id:'dark_service', name:'Services'},
  {id:'dark_objet',   name:'Objets volés'},
  {id:'dark_autre',   name:'Autre'}
];
function dkCatName(id){ for (var i = 0; i < DK_CATS.length; i++) if (DK_CATS[i].id === id) return DK_CATS[i].name; return 'Autre'; }
function dkById(id){ for (var i = 0; i < S.dk.list.length; i++) if (String(S.dk.list[i].id) === String(id)) return S.dk.list[i]; return null; }
function dkLoad(){ S.dk.loading = true; setTimeout(function(){ try { gmod.Dark(S.dk.cat, S.dk.query); } catch(e){} }, 0); }

function dkTap(){
  var now = Date.now();
  if (now - S.dk.tapT > 4000) S.dk.taps = 0;
  S.dk.tapT = now;
  S.dk.taps++;
  if (S.dk.taps >= 7) { S.dk.taps = 0; dkIntro(); }
}

var DK_LINES = [
  ['> init relais.onion ........ ', ''],
  ['> handshake 0x7F3A9C .. ', 'ok'],
  ['> pare-feu SunsetNet ....... ', 'contourné', 'warn'],
  ['> chiffrement AES-256 ...... ', 'ok'],
  ['> identité ................. ', 'masquée'],
  ['> traçage .................. ', 'désactivé', 'bad'],
  ['> 4f 6e 20 6e 65 20 76 6f 75 73 20 61 20 6a 61 6d 61 69 73 20 76 75', ''],
  ['> accès accordé.', '', 'ok']
];

/* Crâne qui rit : la mâchoire claque en SMIL, le crâne tremble */
function dkSkull(){
  return '<svg viewBox="0 0 120 130"><g>'
    + '<path d="M60 6C32 6 14 26 14 52c0 14 6 24 14 31v14c0 4 3 7 7 7h50c4 0 7-3 7-7V83c8-7 14-17 14-31C106 26 88 6 60 6z" fill="#f2f2f2"/>'
    + '<ellipse cx="41" cy="52" rx="12" ry="14" fill="#000"/><ellipse cx="79" cy="52" rx="12" ry="14" fill="#000"/>'
    + '<circle cx="43" cy="54" r="3" fill="#f33"><animate attributeName="opacity" values="1;.2;1" dur=".5s" repeatCount="indefinite"/></circle>'
    + '<circle cx="81" cy="54" r="3" fill="#f33"><animate attributeName="opacity" values="1;.2;1" dur=".5s" begin=".25s" repeatCount="indefinite"/></circle>'
    + '<path d="M60 64l-6 12h12z" fill="#000"/>'
    + '<path d="M40 92h40v6c0 2-1 4-3 4H43c-2 0-3-2-3-4z" fill="#ddd"/>'
    + '<g fill="#000"><rect x="44" y="92" width="1.5" height="10"/><rect x="51" y="92" width="1.5" height="10"/><rect x="58" y="92" width="1.5" height="10"/><rect x="65" y="92" width="1.5" height="10"/><rect x="72" y="92" width="1.5" height="10"/></g>'
    + '<animateTransform attributeName="transform" type="rotate" values="0 60 60;-3 60 60;3 60 60;-2 60 60;0 60 60" dur=".55s" repeatCount="indefinite"/>'
    + '</g>'
    + '<g><path d="M38 104h44v8c0 6-5 10-11 10H49c-6 0-11-4-11-10z" fill="#e6e6e6"/>'
    + '<g fill="#000"><rect x="46" y="104" width="1.5" height="7"/><rect x="53" y="104" width="1.5" height="7"/><rect x="60" y="104" width="1.5" height="7"/><rect x="67" y="104" width="1.5" height="7"/><rect x="74" y="104" width="1.5" height="7"/></g>'
    + '<animateTransform attributeName="transform" type="translate" values="0 0;0 9;0 2;0 9;0 0" dur=".55s" repeatCount="indefinite"/>'
    + '</g></svg>';
}

function dkIntro(){
  var h = $('dkhack');
  if (!h) {
    h = document.createElement('div'); h.id = 'dkhack';
    $('screen').appendChild(h);
  }
  h.className = 'show';
  h.innerHTML = '<div class="term" id="dkterm"></div><div class="skull">' + dkSkull()
    + '<div class="ha">HA HA HA</div><div class="title">DARKNET</div><div class="sub">RÉSEAU ANONYME · ACCÈS ACCORDÉ</div></div>';
  snd('tap');
  var term = $('dkterm'), i = 0;
  function line(){
    if (i >= DK_LINES.length) {
      setTimeout(function(){ h.className = 'show reveal'; snd('unlock'); }, 350);
      setTimeout(function(){ h.className = ''; h.innerHTML = ''; dkOpen(); }, 3400);
      return;
    }
    var l = DK_LINES[i++];
    var d = document.createElement('div');
    d.innerHTML = esc(l[0]) + (l[1] ? '<span class="' + (l[2] || 'ok') + '">' + esc(l[1]) + '</span>' : '') + (i === DK_LINES.length ? '' : ' <i class="cur"></i>');
    var prev = term.querySelector('.cur'); if (prev) prev.parentNode.removeChild(prev);
    term.appendChild(d);
    setTimeout(line, 180 + Math.random() * 260);
  }
  line();
}

function dkOpen(){
  if (S.locked) unlock();
  closeCC();
  S.dk.loaded = false;
  openApp('darknet');
}

function dkSetupView(){
  return '<div class="dksetup">' + dkSkull() + '<h2>DARKNET</h2>'
    + '<p>Ici personne ne porte son nom. Choisissez un pseudo : c\'est lui qui signera vos annonces. Lettres, chiffres, _ et - seulement.</p>'
    + '<input id="dkname" placeholder="pseudo" maxlength="16" value="' + esc(S.dk.name) + '">'
    + '<div class="btn blue" data-act="dkhandle">Entrer sur le réseau</div>'
    + '<div class="note" style="margin-top:.8rem">Le staff voit qui se cache derrière chaque pseudo.</div></div>';
}

function dkListView(){
  var h = '<div class="dkhead">' + SVG.mask + '<div><b>DARKNET</b><span>connecté en tant que ' + esc(S.dk.handle) + '</span></div>'
        + '<div class="ed" data-act="dkrename">changer</div></div>';
  h += '<div class="search">' + SVG.search + '<input id="dkq" placeholder="Rechercher" maxlength="40" value="' + esc(S.dk.query) + '"></div>';
  h += '<div class="adcats">';
  for (var i = 0; i < DK_CATS.length; i++) {
    h += '<div class="adchip' + (DK_CATS[i].id === S.dk.cat ? ' on' : '') + '" data-act="dkcat" data-id="' + DK_CATS[i].id + '">' + esc(DK_CATS[i].name) + '</div>';
  }
  h += '</div>';

  if (!S.dk.loaded) return h + '<div class="empty">Connexion au réseau…</div>';
  if (!S.dk.list.length) {
    return h + '<div class="empty">' + SVG.mask + 'Rien sur le réseau'
      + (S.dk.query || S.dk.cat !== 'tous' ? '<br><small style="font-weight:400">Essayez une autre recherche.</small>'
                                           : '<br><small style="font-weight:400">Publiez la première avec le +.</small>') + '</div>';
  }
  h += '<div class="adlist">';
  for (var j = 0; j < S.dk.list.length; j++) {
    var a = S.dk.list[j];
    h += '<div class="adcard" data-act="dkopen" data-id="' + esc(a.id) + '">'
      + '<div class="th">' + (a.url ? '<img src="' + esc(a.url) + '" onerror="this.style.display=\'none\'" alt="">' : SVG.mask) + '</div>'
      + '<div class="t"><b>' + esc(a.title) + '</b>'
      + '<i class="pr">' + (a.price > 0 ? eur(a.price) : 'À débattre') + '</i>'
      + '<span>' + esc(a.seller) + ' · ' + esc(dkCatName(a.cat)) + ' · il y a ' + ago(a.time) + '</span>'
      + (a.mine ? '<div class="mine">Mon annonce</div>' : '') + '</div>'
      + '<svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';
  }
  return h + '</div>';
}

function dkDetailView(id){
  var a = dkById(id);
  if (!a) return '<div class="empty">Cette annonce a disparu du réseau.</div>';
  var h = a.url ? '<img class="adbig" src="' + esc(a.url) + '" onerror="this.style.display=\'none\'" alt="">' : '';
  h += '<div class="adprice">' + (a.price > 0 ? eur(a.price) : 'Prix à débattre') + '</div>';
  h += '<div class="adtitle">' + esc(a.title) + '</div>';
  h += '<div class="admeta">' + esc(dkCatName(a.cat)) + ' · il y a ' + ago(a.time) + '</div>';
  if (a.text) h += '<div class="addesc">' + esc(a.text) + '</div>';
  h += '<div class="sec">Vendeur</div><div class="list"><div class="row" style="cursor:default"><div class="av" style="background:#1a1a1a">' + SVG.mask + '</div>'
     + '<div class="t"><b>' + esc(a.seller) + '</b><span>pseudo · identité masquée</span>'
     + (S.dk.staff && a.authorSteam ? '<div class="dkmod">' + SVG.shield + ' ' + esc(a.authorNick || '') + ' · <span data-act="copy" data-v="' + esc(a.authorSteam) + '" style="cursor:pointer;text-decoration:underline">' + esc(a.authorSteam) + '</span></div>' : '')
     + '</div></div></div>';
  h += '<div style="height:.9rem"></div>';
  if (!a.mine) h += '<div class="btn blue" data-act="dkmsg" data-id="' + esc(a.id) + '">' + SVG.msg + 'Contacter le vendeur</div>';
  if (a.mine) h += '<div class="btn red" data-act="dkdel" data-id="' + esc(a.id) + '">Retirer mon annonce</div>';
  else if (S.dk.staff) h += '<div style="height:.55rem"></div><div class="btn red" data-act="dkdel" data-id="' + esc(a.id) + '">' + SVG.shield + 'Retirer (modération)</div>';
  return h;
}

function dkFormView(){
  var d = S.dk.draft;
  var h = '<div class="adform"><div class="list"><div class="field"><label>Titre</label><input id="dkT" placeholder="Ce que vous proposez" maxlength="48" value="' + esc(d.title) + '"></div>'
        + '<div class="field"><label>Prix</label><input id="dkP" placeholder="0 pour à débattre" maxlength="12" value="' + esc(d.price) + '"></div></div>';
  h += '<div class="sec">Catégorie</div><div class="adcats" style="padding-bottom:.2rem">';
  for (var i = 1; i < DK_CATS.length; i++) {
    h += '<div class="adchip' + (DK_CATS[i].id === d.cat ? ' on' : '') + '" data-act="dkfcat" data-id="' + DK_CATS[i].id + '">' + esc(DK_CATS[i].name) + '</div>';
  }
  h += '</div><div class="sec">Description</div><textarea id="dkD" placeholder="Détails, point de rendez-vous…" maxlength="240">' + esc(d.text) + '</textarea>';
  if (S.dk.pickPhoto) {
    var ph = photoById(S.dk.pickPhoto);
    if (ph) h += '<div class="adprev"><img src="' + esc(ph.url) + '" alt=""><div class="rm" data-act="dkrmphoto">×</div></div>';
  } else h += '<div style="height:.7rem"></div><div class="btn grey" data-act="dkpickphoto">' + SVG.images + 'Ajouter une photo</div>';
  h += '<div style="height:.9rem"></div><div class="btn blue" data-act="dksend">Publier sur le réseau</div>';
  h += '<div class="note" style="margin:.7rem .2rem 0">Signée de votre pseudo, jamais de votre nom. 5 annonces maximum, retirées au bout d\'une semaine.</div>';
  return h + '</div>';
}

function dkPickView(){
  loadPhotos(!S.photos.length);
  var h = '<div class="note" style="margin:0 .2rem .8rem">Choisissez la photo.</div><div class="pickgrid">';
  for (var i = 0; i < S.photos.length; i++) h += '<div class="ph" data-act="dkphoto" data-id="' + esc(S.photos[i].id) + '"><img' + imgAttrs(S.photos[i].id, S.photos[i].url, S.photos[i].remote) + ' alt=""></div>';
  h += '</div>';
  if (!S.photos.length) h += '<div class="empty">' + SVG.images + (S.photosLoading ? 'Chargement…' : 'Aucune photo.') + '</div>';
  return h;
}

function dkBindForm(){
  var m = {dkT:'title', dkP:'price', dkD:'text'};
  Object.keys(m).forEach(function(id){
    var el = $(id); if (!el) return;
    el.oninput = function(){
      if (id === 'dkP') { var v = el.value.replace(/\D/g, '').slice(0, 12); if (v !== el.value) el.value = v; }
      S.dk.draft[m[id]] = el.value;
    };
  });
  var n = $('dkname'); if (n) n.oninput = function(){ S.dk.name = n.value; };
}

/* Le pied : tout en bas, un tap ferme le réseau et ramène à l'accueil */
var DK_EXIT = '<div class="dkexit" data-act="home">' + '<svg viewBox="0 0 24 24"><path d="M12 4 4 12l8 8 1.4-1.4L7.8 13H20v-2H7.8l5.6-5.6z"/></svg>QUITTER LE RÉSEAU</div>';

APPS.darknet = function(a){
  var opts = {backLabel:'Retour'};
  if (!S.dk.loaded && !S.dk.loading) dkLoad();

  if (S.dk.loaded && !S.dk.handle) {
    head('Darknet', {small:true});
    body(dkSetupView() + DK_EXIT, 'notabs dark'); dkBindForm(); return;
  }
  if (S.sub && S.sub.name === 'dk')     { head('Annonce', opts); body(dkDetailView(S.sub.param) + DK_EXIT, 'notabs dark'); return; }
  if (S.sub && S.sub.name === 'dknew')  { head('Publier', opts); body(dkFormView() + DK_EXIT, 'notabs dark'); dkBindForm(); return; }
  if (S.sub && S.sub.name === 'dkpick') { head('Photo', opts); body(dkPickView() + DK_EXIT, 'notabs dark'); return; }

  head('Darknet', {action:'dknew', actionIcon:SVG.plus});
  body(dkListView() + DK_EXIT, 'notabs dark');
  var q = $('dkq');
  if (q) q.oninput = function(){ S.dk.query = q.value; clearTimeout(S.dk.qT); S.dk.qT = setTimeout(dkLoad, 350); };
};

/* ---- Annonces ---- */
var AD_CATS = [
  {id:'tous',    name:'Tout'},
  {id:'vehicule',name:'Véhicules'},
  {id:'arme',    name:'Armes'},
  {id:'immo',    name:'Immobilier'},
  {id:'objet',   name:'Objets'},
  {id:'service', name:'Services'},
  {id:'autre',   name:'Autre'}
];
function adCatName(id){ for (var i = 0; i < AD_CATS.length; i++) if (AD_CATS[i].id === id) return AD_CATS[i].name; return 'Autre'; }
function adById(id){ for (var i = 0; i < S.ad.list.length; i++) if (String(S.ad.list[i].id) === String(id)) return S.ad.list[i]; return null; }
function eur(n){ n = Math.max(0, Math.floor(Number(n) || 0)); return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ' ') + ' €'; }

function adLoad(){
  S.ad.loading = true;
  setTimeout(function(){ try { gmod.Ads(S.ad.cat, S.ad.query); } catch(e){} }, 0);
}

function adListView(){
  var h = '<div class="search">' + SVG.search + '<input id="adq" placeholder="Rechercher une annonce" maxlength="40" value="' + esc(S.ad.query) + '"></div>';
  h += '<div class="adcats">';
  for (var i = 0; i < AD_CATS.length; i++) {
    h += '<div class="adchip' + (AD_CATS[i].id === S.ad.cat ? ' on' : '') + '" data-act="adcat" data-id="' + AD_CATS[i].id + '">' + esc(AD_CATS[i].name) + '</div>';
  }
  h += '</div>';

  if (!S.ad.loaded) return h + '<div class="empty">Chargement des annonces…</div>';
  if (!S.ad.list.length) {
    return h + '<div class="empty">' + SVG.tag + 'Aucune annonce'
      + (S.ad.query || S.ad.cat !== 'tous' ? '<br><small style="font-weight:400">Essayez une autre recherche.</small>'
                                           : '<br><small style="font-weight:400">Publiez la première avec le +.</small>') + '</div>';
  }

  h += '<div class="adlist">';
  for (var j = 0; j < S.ad.list.length; j++) {
    var a = S.ad.list[j];
    h += '<div class="adcard" data-act="adopen" data-id="' + esc(a.id) + '">'
      + '<div class="th">' + (a.url ? '<img src="' + esc(a.url) + '" onerror="this.style.display=\'none\'" alt="">' : SVG.tag) + '</div>'
      + '<div class="t"><b>' + esc(a.title) + '</b>'
      + '<i class="pr">' + (a.price > 0 ? eur(a.price) : 'À débattre') + '</i>'
      + '<span>' + esc(a.seller) + ' · ' + esc(adCatName(a.cat)) + ' · il y a ' + ago(a.time) + '</span>'
      + (a.mine ? '<div class="mine">Mon annonce</div>' : '') + '</div>'
      + '<svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';
  }
  return h + '</div>';
}

function adDetailView(id){
  var a = adById(id);
  if (!a) return '<div class="empty">Cette annonce n\'existe plus.</div>';

  var h = a.url ? '<img class="adbig" src="' + esc(a.url) + '" onerror="this.style.display=\'none\'" alt="">' : '';
  h += '<div class="adprice">' + (a.price > 0 ? eur(a.price) : 'Prix à débattre') + '</div>';
  h += '<div class="adtitle">' + esc(a.title) + '</div>';
  h += '<div class="admeta">' + esc(adCatName(a.cat)) + ' · publiée il y a ' + ago(a.time) + '</div>';
  if (a.text) h += '<div class="addesc">' + esc(a.text) + '</div>';

  h += '<div class="sec">Vendeur</div><div class="list"><div class="row" style="cursor:default">'
     + '<div class="av">' + esc(initials(a.seller)) + '</div>'
     + '<div class="t"><b>' + esc(a.seller) + '</b><span>' + esc(showNum(a.number)) + '</span></div></div></div>';

  h += '<div style="height:.9rem"></div>';
  h += '<div class="btn blue" data-act="admsg" data-n="' + esc(a.number) + '">' + SVG.msg + 'Contacter par SMS</div>';
  h += '<div style="height:.55rem"></div>';
  h += '<div class="btn" data-act="call" data-n="' + esc(a.number) + '" style="color:var(--green)">' + SVG_PHONE + 'Appeler le vendeur</div>';
  if (a.mine) {
    h += '<div style="height:.55rem"></div><div class="btn red" data-act="addel" data-id="' + esc(a.id) + '">Retirer mon annonce</div>';
  } else if (S.ad.staff) {
    h += '<div style="height:.55rem"></div><div class="btn red" data-act="addel" data-id="' + esc(a.id) + '">' + SVG.shield + 'Retirer (modération)</div>';
  }
  return h;
}

function adFormView(){
  var d = S.ad.draft;
  var h = '<div class="adform"><div class="list"><div class="field"><label>Titre</label>'
        + '<input id="adT" placeholder="Ce que vous vendez" maxlength="48" value="' + esc(d.title) + '"></div>'
        + '<div class="field"><label>Prix</label>'
        + '<input id="adP" placeholder="0 pour à débattre" maxlength="12" value="' + esc(d.price) + '"></div></div>';

  h += '<div class="sec">Catégorie</div><div class="adcats" style="padding-bottom:.2rem">';
  for (var i = 1; i < AD_CATS.length; i++) {
    h += '<div class="adchip' + (AD_CATS[i].id === d.cat ? ' on' : '') + '" data-act="adfcat" data-id="' + AD_CATS[i].id + '">' + esc(AD_CATS[i].name) + '</div>';
  }
  h += '</div>';

  h += '<div class="sec">Description</div>'
     + '<textarea id="adD" placeholder="Décrivez votre article, où vous retrouver…" maxlength="240">' + esc(d.text) + '</textarea>';

  if (S.ad.pickPhoto) {
    var ph = photoById(S.ad.pickPhoto);
    if (ph) h += '<div class="adprev"><img src="' + esc(ph.url) + '" alt=""><div class="rm" data-act="adrmphoto">×</div></div>';
  } else {
    h += '<div style="height:.7rem"></div><div class="btn grey" data-act="adpickphoto">' + SVG.images + 'Ajouter une photo</div>';
  }

  h += '<div style="height:.9rem"></div><div class="btn blue" data-act="adsend">Publier l\'annonce</div>';
  h += '<div class="note" style="margin:.7rem .2rem 0">Votre nom et votre numéro sont joints à l\'annonce. 5 annonces maximum, retirées automatiquement au bout d\'une semaine.</div>';
  return h + '</div>';
}

function adPickView(){
  loadPhotos(!S.photos.length);
  var h = '<div class="note" style="margin:0 .2rem .8rem">Choisissez la photo de l\'annonce.</div><div class="pickgrid">';
  for (var i = 0; i < S.photos.length; i++) {
    h += '<div class="ph" data-act="adphoto" data-id="' + esc(S.photos[i].id) + '"><img' + imgAttrs(S.photos[i].id, S.photos[i].url, S.photos[i].remote) + ' alt=""></div>';
  }
  h += '</div>';
  if (!S.photos.length) h += '<div class="empty">' + SVG.images + (S.photosLoading ? 'Chargement…' : 'Aucune photo.') + '</div>';
  return h;
}

/* La saisie survit aux redessins : on la recopie dans le brouillon a chaque frappe */
function adBindForm(){
  var m = {adT:'title', adP:'price', adD:'text'};
  Object.keys(m).forEach(function(id){
    var el = $(id); if (!el) return;
    el.oninput = function(){
      if (id === 'adP') { var v = el.value.replace(/\D/g, '').slice(0, 12); if (v !== el.value) el.value = v; }
      S.ad.draft[m[id]] = el.value;
    };
  });
}

APPS.ads = function(a){
  if (S.sub && S.sub.name === 'ad') { head('Annonce', {backLabel:'Annonces'}); body(adDetailView(S.sub.param)); return; }
  if (S.sub && S.sub.name === 'adnew') { head('Nouvelle annonce', {backLabel:'Annonces', small:true}); body(adFormView()); adBindForm(); return; }
  if (S.sub && S.sub.name === 'adpick') { head('Photo', {backLabel:'Retour'}); body(adPickView()); return; }

  head('Annonces', {action:'adnew', actionIcon:SVG.plus});
  if (!S.ad.loaded && !S.ad.loading) adLoad();
  body(adListView());

  var q = $('adq');
  if (q) {
    q.oninput = function(){
      S.ad.query = q.value;
      clearTimeout(S.ad.qT);
      S.ad.qT = setTimeout(adLoad, 350);
    };
  }
};

/* ---- Printers ---- */
/* differe : si la reponse arrive dans la foulee, elle redessinerait par-dessus
   l'ecran en cours de construction */
function prLoad(){ setTimeout(function(){ try { gmod.Printers(); } catch(e){} }, 0); }

/* L'ecran se rafraichit tout seul tant qu'il est affiche */
function prWatch(bOn){
  clearInterval(S.pr.timer);
  S.pr.timer = null;
  if (!bOn) return;
  S.pr.timer = setInterval(function(){
    if (S.app !== 'printers' || S.locked || !S.open) { prWatch(false); return; }
    prLoad();
  }, (window.PRINTER_REFRESH || 4) * 1000);
}

var PR_STATE = {
  printing:  {label:'En marche',   sub:'imprime'},
  full:      {label:'Pleine',      sub:'à vider'},
  empty:     {label:"Plus d'encre", sub:'à recharger'},
  broken:    {label:'Hors service', sub:'usée'},
  exploding: {label:'Surchauffe',  sub:'danger'}
};

function prTiles(){
  var h = '';
  for (var i = 0; i < S.pr.list.length; i++) {
    var p = S.pr.list[i];
    var st = PR_STATE[p.state] || PR_STATE.printing;
    var fill = (p.max > 0) ? Math.min(100, Math.round(p.money / p.max * 100)) : 0;
    var wear = Math.max(0, Math.min(100, p.dura));

    h += '<div class="prt ' + esc(p.state) + '">'
      + '<div class="top"><div class="dot"></div><b>' + esc(p.name) + '</b></div>'
      + '<div class="money">' + esc(p.moneyStr) + '</div>'
      + (p.max > 0 ? '<div class="prbar"><i style="width:' + fill + '%"></i></div>'
                     + '<div class="prfoot"><span>' + fill + '% plein</span><span>' + esc(p.maxStr) + '</span></div>' : '')
      + '<div class="sub">' + esc(st.label) + ' · ' + p.dist + ' m</div>'
      + '<div class="prbar wear ' + (wear <= 25 ? 'low' : '') + '"><i style="width:' + wear + '%"></i></div>'
      + '<div class="prfoot"><span>État</span><span>' + wear + '%</span></div>'
      + (p.maxInk > 0 ? '<div class="sub">Encre : ' + p.ink + '/' + p.maxInk + '</div>' : '')
      + '</div>';
  }
  return h;
}

/* Rafraichissement discret : on ne touche qu'au total et aux tuiles. Rend
   false si l'ecran n'est pas deja dans cet etat, pour laisser render() faire. */
function prPatch(){
  var grid = $('prgrid'), tot = $('prtotv');
  if (!grid || !tot || !S.pr.list.length) return false;
  tot.textContent = S.pr.total;
  grid.innerHTML = prTiles();
  return true;
}

APPS.printers = function(a){
  head('Printers', {action:'prrefresh', actionLabel:'', actionIcon:SVG.refresh});

  if (!S.pr.loaded) { prLoad(); prWatch(true); body('<div class="empty">Recherche de vos imprimantes…</div>'); return; }
  prWatch(true);

  if (!S.pr.list.length) {
    body('<div class="empty">' + SVG.printer + 'Pas de printer<br><small style="font-weight:400">Vous n\'en possédez aucun pour le moment.</small></div>');
    return;
  }

  body('<div class="prtot"><div class="ic">' + SVG.printer + '</div><div class="t">'
     + '<span>Total accumulé</span><b id="prtotv">' + esc(S.pr.total) + '</b></div></div>'
     + '<div class="prgrid" id="prgrid">' + prTiles() + '</div>'
     + '<div class="note" style="margin:.9rem .2rem 0">Mise à jour automatique. Les montants sont ceux stockés dans chaque imprimante.</div>');
};

/* ---- Snap ---- */
function snLoad(){ try { gmod.SnapList(); } catch(e){} }

/* Une photo recue ne se regarde qu'une fois : elle se ferme toute seule */
function snShow(id, url){
  var v = $('snview');
  if (!url) { alertBox('Snap', 'Cette photo a déjà été vue.', {cancel:false}); return; }
  var left = 8;
  v.innerHTML = '<img src="' + esc(url) + '" alt=""><div class="close" data-act="snclose">×</div><div class="timer" id="sntimer">' + left + '</div>';
  v.classList.add('show');
  clearInterval(S.sn.viewT);
  S.sn.viewT = setInterval(function(){
    left--;
    var t = $('sntimer'); if (t) t.textContent = left;
    if (left <= 0) { clearInterval(S.sn.viewT); snClose(); }
  }, 1000);
}
function snClose(){
  clearInterval(S.sn.viewT);
  var v = $('snview'); v.classList.remove('show'); v.innerHTML = '';
  if (S.sn.chat) { try { gmod.SnapChat(S.sn.chat.target); } catch(e){} }
}

function snSetupView(){
  var N = S.sn;
  var h = '<div class="xsetup">' + xAvatar(N.setupUrl, N.setupName || S.me.name)
    + '<div class="edit" data-act="snpickavatar" style="color:var(--blue);font-size:.82rem;font-weight:600;cursor:pointer">Choisir une photo</div>'
    + (N.me ? '<p>Vos amis vous trouvent avec ce pseudo.</p></div>'
            : '<h2>Bienvenue sur Snap</h2><p>Choisissez un pseudo. Vos amis vous trouveront avec.</p></div>');
  h += '<div class="list"><div class="field"><label>@</label><input id="snh" placeholder="pseudo" maxlength="15" value="' + esc(N.setupHandle || '') + '"></div>'
     + '<div class="field"><label>Nom</label><input id="snn" placeholder="Nom affiché" maxlength="24" value="' + esc(N.setupName || S.me.name) + '"></div></div>';
  h += '<div class="alerr" id="snerr" style="margin:.5rem .9rem 0;min-height:1.1rem;font-size:.76rem;font-weight:700;color:var(--red)"></div>';
  h += '<div style="height:.4rem"></div><div class="btn blue" data-act="sncreate">' + (N.me ? 'Enregistrer' : 'Créer mon compte') + '</div>';
  return h;
}

/* Flammes perdues encore rachetables. restoreIn est compte a la reception de
   la liste : on retranche le temps passe depuis pour ne pas afficher un delai fige. */
function snRestoreLeft(f){ return Math.floor((f.restoreIn || 0) - (Date.now() - (S.sn.listAt || Date.now())) / 1000); }
function snCanRestore(f){ return (f.lost || 0) > 0 && snRestoreLeft(f) > 0; }
function snLeft(s){
  s = Math.max(0, s || 0);
  var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60);
  return h > 0 ? h + ' h ' + (m < 10 ? '0' : '') + m : m + ' min';
}

function snHome(){
  var N = S.sn;
  var h = '<div class="sn"><div data-act="snedit" style="cursor:pointer">' + xAvatar(N.me && N.me.url, N.me && N.me.name) + '</div>'
        + '<div class="logo">Snap</div><div class="add" data-act="snadd">+ Ami</div></div>'
        + '<div class="mecard" data-act="snedit"><div class="t"><b>' + esc((N.me && N.me.name) || '') + cert(N.cert, 'snap') + '</b>'
        + '<span>@' + esc((N.me && N.me.handle) || '') + ' · modifier mon profil</span></div>'
        + '<svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';

  if (N.requests.length) {
    h += '<div class="sec">Demandes reçues</div>';
    for (var r = 0; r < N.requests.length; r++) {
      var q = N.requests[r];
      h += '<div class="snrow">' + xAvatar(q.url, q.name)
        + '<div class="t"><b>' + esc(q.name) + cert(q.cert, 'snap') + '</b><span>@' + esc(q.handle) + '</span></div>'
        + '<div class="act"><div class="btnAct btnBuy" data-act="snaccept" data-s="' + esc(q.steam) + '">Accepter</div></div></div>';
    }
  }

  if (!N.friends.length) {
    h += '<div class="snbig"><div class="fire">🔥</div><b>Aucun ami pour l\'instant</b>'
      + 'Ajoutez vos amis avec « + Ami » et leur pseudo, puis envoyez-vous une photo chacun dans la journée : c\'est comme ça que les flammes démarrent.</div>';
    return h;
  }

  h += '<div class="sec">Mes amis (' + N.friends.length + ')</div>';
  var bAnyStreak = false;
  for (var i = 0; i < N.friends.length; i++) {
    var f = N.friends[i];
    if (f.streak > 0 || snCanRestore(f)) bAnyStreak = true;
    var texts = f.utext || 0, photos = Math.max(0, f.unread - texts);
    var sub = f.unread > 0
      ? (photos > 0
        ? '<span class="dotnew"></span><span class="new">' + photos + ' nouveau' + (photos > 1 ? 'x' : '') + ' snap' + (texts ? ' · ' + texts + ' message' + (texts > 1 ? 's' : '') : '') + '</span>'
        : '<span class="dotchat"></span><span class="newchat">' + texts + ' nouveau' + (texts > 1 ? 'x' : '') + ' message' + (texts > 1 ? 's' : '') + '</span>')
      : '<span class="dotopen"></span>' + (f.last ? 'Vu ' + ago(f.last) : '@' + esc(f.handle));
    h += '<div class="snrow" data-act="snchat" data-s="' + esc(f.steam) + '">' + xAvatar(f.url, f.name)
      + '<div class="t"><b>' + esc(f.name) + cert(f.cert, 'snap') + '</b><span>' + sub + '</span></div>'
      + (snCanRestore(f)
        ? '<div class="snlost" data-act="snrestore" data-s="' + esc(f.steam) + '" data-tip="Flammes perdues. Encore ' + esc(snLeft(snRestoreLeft(f))) + ' pour les rallumer, pour vous deux."><b>' + f.lost + ' 🔥</b><span>Rallumer</span></div>'
        : (f.streak > 0 ? '<div class="fire">' + f.streak + ' 🔥</div>' : '')) + '</div>';
  }
  if (!bAnyStreak) {
    h += '<div class="snbig" style="padding:1.2rem 1rem"><b>Pas encore de flamme</b>Envoyez-vous une photo chacun dans la même journée pour lancer le compteur.</div>';
  }
  return h;
}

function snChatView(){
  var N = S.sn;
  var f = null;
  for (var i = 0; i < N.friends.length; i++) if (N.friends[i].steam === N.target) f = N.friends[i];
  /* meme mise en page que Messages : seule la zone des messages defile,
     la barre d'ecriture reste collee en bas quelle que soit la longueur */
  var h = '<div class="convscroll" id="snScroll"><div class="snmsg">';
  var list = (N.chat && N.chat.list) || [];
  if (!list.length) h += '<div class="snbig" style="padding:1.4rem 1rem"><b>Rien pour le moment</b>Envoyez le premier snap.</div>';
  for (var j = 0; j < list.length; j++) {
    var m = list[j];
    if (m.kind === 'photo') {
      var done = m.opened || m.mine;
      h += '<div class="snbub snap ' + (m.mine ? 'me' : 'them') + (done ? ' done' : '') + '"'
        + (done ? '' : ' data-act="snopen" data-id="' + esc(m.id) + '"') + '>'
        + SVG.images + (m.mine ? (m.opened ? 'Ouvert' : 'Envoyé') : (m.opened ? 'Ouvert' : 'Appuyez pour voir'))
        + '<time>' + fmtClock(m.time) + '</time></div>';
    } else {
      h += '<div class="snbub ' + (m.mine ? 'me' : 'them') + '">' + esc(m.text) + '<time>' + fmtClock(m.time) + '</time></div>';
    }
  }
  h += '</div></div>';
  h += '<div class="compose"><input id="snin" placeholder="Message" maxlength="200"><div class="send off" id="snsend" data-act="sntext">' + SVG.send + '</div></div>';
  return h;
}

/* Choisir a qui envoyer la photo qu'on vient de prendre */
function snSendView(){
  var N = S.sn;
  var h = '<div class="note" style="margin:0 .2rem .8rem">À qui envoyer ce snap ?</div>';
  if (!N.friends.length) return h + '<div class="snbig"><div class="fire">🔥</div><b>Aucun ami</b>Ajoutez d\'abord des amis.</div>';
  for (var i = 0; i < N.friends.length; i++) {
    var f = N.friends[i], on = !!N.pick[f.steam];
    h += '<div class="snrow" data-act="sntoggle" data-s="' + esc(f.steam) + '">' + xAvatar(f.url, f.name)
      + '<div class="t"><b>' + esc(f.name) + '</b><span>@' + esc(f.handle) + (f.streak > 0 ? ' · ' + f.streak + ' 🔥' : '') + '</span></div>'
      + '<div class="sw ' + (on ? 'on' : '') + '"></div></div>';
  }
  h += '<div style="height:.8rem"></div><div class="btn blue" data-act="snsendnow">Envoyer</div>';
  return h;
}

APPS.snap = function(a){
  var N = S.sn;

  if (!N.me) {
    if (!N.loaded) { N.loaded = true; snLoad(); }
    head('Snap', {small:true});
    body(snSetupView()); setTabs(null);
    var sh = $('snh'); if (sh) sh.oninput = function(){ N.setupHandle = sh.value.toLowerCase().replace(/[^a-z0-9_]/g, ''); if (sh.value !== N.setupHandle) sh.value = N.setupHandle; };
    var sn = $('snn'); if (sn) sn.oninput = function(){ N.setupName = sn.value; };
    return;
  }

  if (S.sub && S.sub.name === 'snavatar') {
    head('Photo de profil', {backLabel:'Retour'});
    loadPhotos(!S.photos.length);
    var ha = '<div class="pickgrid">';
    for (var ai = 0; ai < S.photos.length; ai++) ha += '<div class="ph" data-act="snavatarpick" data-id="' + esc(S.photos[ai].id) + '"><img' + imgAttrs(S.photos[ai].id, S.photos[ai].url, S.photos[ai].remote) + ' alt=""></div>';
    ha += '</div>';
    if (!S.photos.length) ha += '<div class="empty">' + SVG.images + 'Aucune photo.</div>';
    body(ha); setTabs(null); return;
  }
  if (S.sub && S.sub.name === 'snedit') {
    head('Mon profil', {backLabel:'Retour'});
    N.setupHandle = (N.setupHandle !== '' && N.setupHandle) || N.me.handle;
    N.setupName = (N.setupName !== '' && N.setupName) || N.me.name;
    if (!N.setupUrl) N.setupUrl = N.me.url;
    body(snSetupView()); setTabs(null);
    var eh = $('snh'); if (eh) eh.oninput = function(){ N.setupHandle = eh.value.toLowerCase().replace(/[^a-z0-9_]/g, ''); if (eh.value !== N.setupHandle) eh.value = N.setupHandle; };
    var en = $('snn'); if (en) en.oninput = function(){ N.setupName = en.value; };
    return;
  }
  if (S.sub && S.sub.name === 'snsend') { head('Envoyer à…', {small:true, backLabel:'Annuler'}); body(snSendView()); setTabs(null); return; }
  if (S.sub && S.sub.name === 'snchat') {
    var name = '@?';
    for (var i = 0; i < N.friends.length; i++) if (N.friends[i].steam === N.target) name = N.friends[i].name;
    head(name, {small:true, backLabel:'Snap', action:'snshoot', actionLabel:'', actionIcon:SVG.camera});
    body(snChatView(), 'notabs convfull'); setTabs(null);
    var b = $('snScroll') || $('abody'); if (b) b.scrollTop = b.scrollHeight;
    var inp = $('snin');
    if (inp) {
      inp.oninput = function(){ $('snsend').className = 'send' + (inp.value.trim() ? '' : ' off'); };
      inp.onkeydown = function(e){ if (e.keyCode === 13 || e.key === 'Enter') ACT.sntext(); };
    }
    return;
  }

  if (!N.loaded) { N.loaded = true; snLoad(); }
  head('', {backLabel:'Accueil'});
  body(snHome() + (N.capturing ? '<div class="empty">Envoi de la photo…</div>' : ''));
  setTabs(null);

  if (!document.querySelector('.sncam')) {
    var cam = document.createElement('div');
    cam.className = 'sncam';
    cam.innerHTML = '<div class="shoot" data-act="snshoot">' + SVG.camera + '</div>';
    $('app').appendChild(cam);
  }
};

/* ---- Services (911) ---- */
/* Chaque service a sa couleur et son pictogramme, reconnus sur le nom */
/* Pastille bleue sur X, dorée sur Snap. Rien si le compte n'est pas certifié. */
function cert(on, kind){
  if (!on) return '';
  return '<i class="cert ' + (kind === 'snap' ? 'snap' : '') + '">'
    + '<svg viewBox="0 0 512 512"><path d="M256 16a56 56 0 0 1 44 21l14 18 22-6a56 56 0 0 1 69 69l-6 22 18 14a56 56 0 0 1 0 88l-18 14 6 22a56 56 0 0 1-69 69l-22-6-14 18a56 56 0 0 1-88 0l-14-18-22 6a56 56 0 0 1-69-69l6-22-18-14a56 56 0 0 1 0-88l18-14-6-22a56 56 0 0 1 69-69l22 6 14-18a56 56 0 0 1 44-21zm105 158a24 24 0 0 0-41-17L224 253l-44-44a24 24 0 0 0-34 34l61 61a24 24 0 0 0 34 0l113-113a24 24 0 0 0 7-17z"/></svg></i>';
}

function serviceLook(id){
  var k = String(id || '').toLowerCase();
  if (k.indexOf('polic') >= 0 || k.indexOf('pd') >= 0) return {color:'var(--blue)', svg:SVG.badge};
  if (k.indexOf('medec') >= 0 || k.indexOf('méde') >= 0 || k.indexOf('secour') >= 0 || k.indexOf('ems') >= 0 || k.indexOf('samu') >= 0) return {color:'var(--red)', svg:SVG.cross};
  if (k.indexOf('meca') >= 0 || k.indexOf('méca') >= 0 || k.indexOf('garag') >= 0) return {color:'var(--orange)', svg:SVG.wrench};
  if (k.indexOf('taxi') >= 0) return {color:'var(--yellow)', svg:SVG.taxi};
  if (k.indexOf('pompi') >= 0 || k.indexOf('feu') >= 0) return {color:'var(--orange)', svg:SVG.fire};
  return {color:'var(--green)', svg:SVG.siren};
}

/* Les avis de recherche sont publics : tout le monde les consulte, personne
   n'est notifie. On recharge a l'ouverture de l'onglet. */
function wtLoad(){ S.wt.loading = true; setTimeout(function(){ try { gmod.Wanted(); } catch(e){} }, 0); }

function wantedView(){
  /* liste volatile : au-dela de 10 s on redemande, sans vider l'ecran */
  if (!S.wt.loading && (!S.wt.loaded || Date.now() - S.wt.at > 10000)) wtLoad();
  if (!S.wt.loaded) return '<div class="empty">Consultation du fichier…</div>';
  if (!S.wt.list.length) return '<div class="empty">' + SVG.badge + 'Aucun avis de recherche<br><small style="font-weight:400">Personne n\'est recherché en ce moment.</small></div>';

  var h = '<div class="note" style="margin:0 .2rem .8rem">' + S.wt.list.length + ' personne' + (S.wt.list.length > 1 ? 's' : '') + ' recherchée' + (S.wt.list.length > 1 ? 's' : '') + '. Liste publique, mise à jour à chaque ouverture.</div><div class="list">';
  for (var i = 0; i < S.wt.list.length; i++) {
    var w = S.wt.list[i];
    h += '<div class="row" style="cursor:default"><div class="ico" style="background:' + (w.jailed ? 'var(--grey2)' : 'var(--red)') + '">' + SVG.badge + '</div>'
      + '<div class="t"><b>' + esc(w.name) + '</b><span>' + esc(w.reason) + '</span></div>'
      + '<span class="wtag' + (w.jailed ? ' jail' : '') + '">' + (w.jailed ? 'En prison' : 'Recherché') + '</span></div>';
  }
  return h + '</div>';
}

APPS.services = function(a){
  var tab = S.tab.services || 'call';
  setTabs([
    {id:'call', name:'Appeler', svg:SVG.siren},
    {id:'wanted', name:'Recherchés', svg:SVG.badge}
  ], tab);

  if (tab === 'wanted') { head('Recherchés', {action:'wtrefresh', actionIcon:SVG.refresh}); body(wantedView()); return; }

  head('Services');
  if (!S.services.length) { body('<div class="empty">' + SVG.siren + 'Aucun service disponible</div>'); return; }
  var h = '<div class="note" style="margin:0 .2rem .8rem">Appelez un service : votre position est transmise aux agents en service.</div><div class="list">';
  for (var i = 0; i < S.services.length; i++) {
    var s = S.services[i], look = serviceLook(s.id);
    h += '<div class="row" data-act="service" data-id="' + esc(s.id) + '"><div class="ico" style="background:' + look.color + '">' + look.svg + '</div><div class="t"><b>' + esc(s.name) + '</b><span>' + esc(s.desc || '') + (s.price ? ' · ' + s.price + ' $' : '') + '</span></div><svg class="chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></div>';
  }
  body(h + '</div>');
};

/* ============================================================
   Actions (delegation de clics)
   ============================================================ */
var ACT = {
  power: function(){ try { gmod.Close(); } catch(e){} },
  unlock: function(){ unlock(); },
  home: function(){ if (S.app) { goHome(); } },
  lock: function(){ lock(true); },
  back: function(){ back(); },
  tab: function(el){
    var id = el.getAttribute('data-id');
    if (S.app === 'x') {
      S.x.view = id; S.x.list = []; S.sub = null;
      if (id === 'search') { S.x.query = ''; xLoad('search', ''); }
      else if (id === 'notifs') xLoad('notifs');
      else if (id === 'me') xLoad('profile', '');
      else xLoad('home');
      render();
      return;
    }
    S.tab[S.app] = id; S.tab.q = ''; render();
  },
  app: function(el){ openApp(el.getAttribute('data-id')); },
  notif: function(el){ openNotif(parseInt(el.getAttribute('data-i'), 10)); },
  banner: function(el){ openNotif(0); },
  dial: function(el){ if (S.dial.length < 14) { S.dial += el.getAttribute('data-k'); snd('tap'); render(); } },
  dialdel: function(){ S.dial = S.dial.slice(0, -1); snd('tap'); render(); },
  call: function(el){ var n = cleanNum(el.getAttribute('data-n')); if (n.length < 10) { alertBox('Numéro incomplet', 'Composez un numéro à 10 chiffres.', {cancel:false}); return; } if (S.call) { alertBox('Déjà en appel', '', {cancel:false}); return; } try { gmod.Call(n); } catch(e){} },
  answer: function(){ try { gmod.Answer(); } catch(e){} },
  hangup: function(){ try { gmod.Hangup(); } catch(e){} },
  contact: function(el){ S.sub = {name:'contact', param:el.getAttribute('data-n')}; render(); },
  dircontact: function(el){ S.sub = {name:'contact', param:el.getAttribute('data-n')}; render(); },
  contactfromconv: function(){
    if (!S.sub || !S.sub.param) return;
    var n = S.sub.param;
    S.app = 'phone'; S.tab.phone = 'contacts'; S.sub = {name:'contact', param:n};
    render();
  },
  openconv: function(el){ var n = cleanNum(el.getAttribute('data-n')); S.app = 'sms'; S.sub = {name:'conv', param:n}; if (!S.convs[n]) S.convs[n] = []; render(); },
  newsms: function(){ S.sub = {name:'new'}; render(); },
  newto: function(el){ ACT.openconv(el); },
  newgo: function(){ var n = cleanNum(($('toIn') || {}).value); if (n.length !== 10) { alertBox('Numéro invalide', 'Un numéro fait 10 chiffres.', {cancel:false}); return; } S.sub = {name:'conv', param:n}; if (!S.convs[n]) S.convs[n] = []; render(); },
  sendsms: function(el){ var inp = $('smsIn'); if (!inp) return; var t = inp.value.trim(); if (!t) return; /* on vide AVANT d'envoyer : l'echo du serveur redessine l'ecran et garderait le texte */ inp.value = ''; S.smsDraft[el.getAttribute('data-n')] = ''; $('smsSend').className = 'send off'; try { gmod.SendSMS(el.getAttribute('data-n'), t); } catch(e){} },
  newcontact: function(){
    alertBox('Nouveau contact', 'Numéro à ' + DIGITS + ' chiffres', {
      input:'06 12 34 56 78', max:DIGITS + 4, phone:true, ok:'Suivant',
      cb:function(n){ setTimeout(function(){ askContactName(n, ''); }, 50); }
    });
  },
  addcontact: function(el){
    var n = el.getAttribute('data-n'), def = el.getAttribute('data-name') || '';
    askContactName(n, /^[0-9 ]+$/.test(def) ? '' : def);
  },
  renamecontact: function(el){ var n = el.getAttribute('data-n'); askContactName(n, nameOf(n), 'Renommer'); },
  delcontact: function(el){ var n = el.getAttribute('data-n'); alertBox('Supprimer ce contact ?', nameOf(n), {ok:'Supprimer', danger:true, cb:function(){ try { gmod.RemoveContact(n); } catch(e){} S.sub = null; }}); },
  copy: function(el){
    var v = el.getAttribute('data-v') || '';
    try { gmod.CopyText(v); } catch(e){}
    island({app:'settings', title:'Copié', text:(v.length > 22 ? v.slice(0, 22) + '…' : v)}, 2000);
  },
  photoview: function(el){ S.sub = {name:'view', param:el.getAttribute('data-id')}; render(); },
  photodel: function(el){ var id = el.getAttribute('data-id'); alertBox('Supprimer cette photo ?', 'Elle sera aussi retir\u00e9e du salon Discord.', {ok:'Supprimer', danger:true, cb:function(){ try { gmod.DeletePhoto(String(id)); } catch(e){} }}); },
  photosend: function(el){ S.pendingPhoto = el.getAttribute('data-id'); S.app = 'sms'; S.sub = {name:'new'}; render(); },
  selfie: function(){ try { gmod.Camera('1'); } catch(e){} },
  photoair: function(el){ S.sendPhoto = {id:el.getAttribute('data-id')}; openCC(); S.ccView = 'airdrop'; renderCC(); },

  /* ----- centre de controle ----- */
  cc: function(){ if (S.ccOpen) closeCC(); else openCC(); },
  ccclose: function(){ closeCC(); },
  cctoggle: function(el){ var k = el.getAttribute('data-k'); S.settings[k] = !S.settings[k]; saveSettings(); renderCC(); if (S.app === 'settings') render(); },
  ccapp: function(el){ var id = el.getAttribute('data-id'); closeCC(); openApp(id); },
  cclock: function(){ closeCC(); lock(true); },
  ccairdrop: function(){ S.ccView = (S.ccView === 'airdrop') ? null : 'airdrop'; renderCC(); if (S.ccView) { try { gmod.AirdropNear(); } catch(e){} } },
  ccpick: function(el){
    var sid = el.getAttribute('data-sid'), name = el.getAttribute('data-name');
    if (S.sendPhoto) { var id = S.sendPhoto.id; S.sendPhoto = null; closeCC(); try { gmod.AirdropSend(sid, 'photo', String(id)); } catch(e){} return; }
    closeCC();
    airdropTo(sid, name);
  },
  airdropphoto: function(el){
    var sid = el.getAttribute('data-sid');
    closeAlert();
    S.sendPhoto = {sid:sid};
    openApp('photos');
  },
  airdropno: function(el){ var id = el.getAttribute('data-id'); closeAlert(); try { gmod.AirdropAnswer(String(id), '0'); } catch(e){} },
  sendcancel: function(){ S.sendPhoto = null; render(); },
  sendpick: function(el){
    var id = el.getAttribute('data-id'), sid = S.sendPhoto && S.sendPhoto.sid;
    S.sendPhoto = null;
    if (sid) { try { gmod.AirdropSend(sid, 'photo', String(id)); } catch(e){} render(); }
    else render();
  },

  /* ----- ma carte ----- */
  mecard: function(){ loadPhotos(); S.sub = {name:'mecard'}; render(); },
  pickavatar: function(){ S.sub = {name:'pickavatar'}; render(); },
  flash: function(){ try { gmod.Flashlight(); } catch(e){} },
  lockcam: function(){ try { gmod.Camera(); } catch(e){} },
  cardname: function(){
    alertBox('Mon nom', 'Ce nom apparaît chez les autres joueurs.', {
      input:'Nom', max:24, value:(S.card.name || S.me.name),
      validate:function(v){ return String(v).trim().length < 2 ? 'Nom trop court.' : null; },
      ok:'Enregistrer',
      cb:function(v){ try { gmod.SetCard(String(v).trim(), String(S.card.photo || 0)); } catch(e){} }
    });
  },
  cardphoto: function(el){
    var id = el.getAttribute('data-id');
    try { gmod.SetCard(S.card.name || S.me.name, String(id)); } catch(e){}
    if (S.sub && S.sub.name === 'pickavatar') { S.sub = {name:'mecard'}; render(); }
  },
  cardshare: function(){ openCC(); S.ccView = 'airdrop'; renderCC(); },
  settingssub: function(el){ S.sub = {name:el.getAttribute('data-n')}; render(); },
  notiftoggle: function(el){
    var id = el.getAttribute('data-id');
    S.settings.notifs = S.settings.notifs || {};
    if (notifOn(id)) S.settings.notifs[id] = false; else delete S.settings.notifs[id];
    saveSettings(); render();
  },
  blocknum: function(el){
    var n = el.getAttribute('data-n'), on = isBlocked(n);
    if (on) { try { gmod.Block(n, '0'); } catch(e){} return; }
    alertBox('Bloquer ce numéro ?', showNum(n) + ' ne pourra plus vous appeler ni vous écrire.', {ok:'Bloquer', danger:true, cb:function(){ try { gmod.Block(n, '1'); } catch(e){} }});
  },
  unblock: function(el){ try { gmod.Block(el.getAttribute('data-n'), '0'); } catch(e){} },

  /* ----- X ----- */
  xview: function(el){ S.x.view = el.getAttribute('data-v'); S.x.list = []; xLoad(S.x.view); render(); },
  tabx: function(){},
  xnew: function(){ S.sub = {name:'xcompose', param:0}; render(); },
  xreply: function(el){ S.x.draft = null; S.sub = {name:'xcompose', param:parseInt(el.getAttribute('data-id'), 10)}; render(); },
  xsend: function(el){
    var t = $('xtext'), txt = t ? t.value.trim() : (S.x.draft || '');
    if (!txt && !S.x.pickPhoto) return;
    try { gmod.XPost(txt, String(S.x.pickPhoto || 0), el.getAttribute('data-r') || '0'); } catch(e){}
  },
  xpickphoto: function(){ S.sub = {name:'xpick'}; render(); },
  xphoto: function(el){ S.x.pickPhoto = parseInt(el.getAttribute('data-id'), 10) || 0; S.sub = {name:'xcompose', param:0}; render(); },
  xrmphoto: function(){ S.x.pickPhoto = 0; render(); },
  xlike: function(el){ try { gmod.XAction('like', el.getAttribute('data-id')); } catch(e){} },
  xrepost: function(el){ try { gmod.XAction('repost', el.getAttribute('data-id')); } catch(e){} },
  xfollow: function(el){ try { gmod.XAction('follow', el.getAttribute('data-s')); } catch(e){} },
  xdelete: function(el){
    var id = el.getAttribute('data-id');
    alertBox('Supprimer cette publication ?', '', {ok:'Supprimer', danger:true, cb:function(){ try { gmod.XAction('delete', id); } catch(e){} }});
  },
  xopen: function(el){ var id = parseInt(el.getAttribute('data-id'), 10); if (!id) return; S.sub = {name:'xthread'}; S.x.thread = null; xLoad('thread', id); render(); },
  xtrend: function(el){ var t = '#' + el.getAttribute('data-t'); S.x.query = t; xLoad('search', t); render(); },
  xcreate: function(){
    var h = ($('xh') || {}).value || S.x.setupHandle || '', n = ($('xn') || {}).value || S.x.setupName || '';
    var e = $('xerr');
    if (h.replace(/[^a-z0-9_]/g, '').length < 3) { if (e) e.textContent = "L'identifiant fait au moins 3 caractères."; return; }
    try { gmod.XProfile(h, n, String(S.x.setupPhoto || 0)); } catch(err){}
    /* l'ecran se ferme quand le serveur confirme, pas avant : une erreur doit rester lisible */
  },
  xedit: function(){ S.sub = {name:'xedit'}; render(); },
  xmod: function(el){
    var id = el.getAttribute('data-id');
    alertBox('Modération', 'Que voulez-vous faire ?', {
      ok:'Voir l\'auteur', cancelLabel:'Supprimer', altAct:'xmoddel', altData:' data-id="' + esc(id) + '"',
      cb:function(){ try { gmod.XMod('info', String(id)); } catch(e){} }
    });
  },
  xmoddel: function(el){
    var id = el.getAttribute('data-id');
    closeAlert();
    alertBox('Supprimer cette publication ?', 'Action de modération, elle sera consignée.', {ok:'Supprimer', danger:true,
      cb:function(){ try { gmod.XMod('delete', String(id)); } catch(e){} }});
  },

  /* ----- Snap ----- */
  sncreate: function(){
    var h = ($('snh') || {}).value || S.sn.setupHandle || '', n = ($('snn') || {}).value || S.sn.setupName || '';
    var e = $('snerr');
    if (h.replace(/[^a-z0-9_]/g, '').length < 3) { if (e) e.textContent = 'Le pseudo fait au moins 3 caractères.'; return; }
    try { gmod.SnapProfile(h, n, String(S.sn.setupPhoto || 0)); } catch(err){}
  },
  govrefresh: function(){ govLoad(); },
  govrun: function(){
    var g = S.gv.data || {}, e = g.election || {};
    alertBox('Se présenter', (e.cost > 0 ? 'L\'inscription coûte ' + eur(e.cost) + '. ' : '') + 'Vous serez candidat à la mairie, visible de tous. Confirmer ?',
      {ok:'Me présenter', cb:function(){ try { gmod.GovRun(); } catch(err){} }});
  },
  govvote: function(el){
    var i = el.getAttribute('data-i');
    alertBox('Voter', 'Un seul vote par élection, sans retour possible. Confirmer ?',
      {ok:'Voter', cb:function(){ try { gmod.GovVote(String(i)); } catch(err){} }});
  },
  mkadopt: function(){
    var n = $('mkname');
    var name = (n ? n.value : S.mk.name).trim() || 'Marley';
    try { gmod.MarleyAdopt(name, S.mk.breed || 'husky'); } catch(e){}
  },
  mkbreed: function(el){
    var id = el.getAttribute('data-id');
    if (!MK_BREEDS[id] || id === S.mk.breed) return;
    S.mk.breed = id;
    var list = document.querySelectorAll('#mkbreeds .mkbr');
    for (var i = 0; i < list.length; i++) list[i].className = 'mkbr' + (list[i].getAttribute('data-id') === id ? ' on' : '');
    var dd = $('mkbreeddesc'); if (dd) dd.innerHTML = mkBreedDesc();
    mkMove('hop', 'happy', 900);
  },
  mkpet:  function(){ mkDoPet(); },
  mkplay: function(){ mkDoPlay(); },
  mkfeedopen: function(){ var d = S.mk.data; if (d && d.dog && d.dog.kennel > 0) { mkSay('Il est nourri au chenil.', true); return; } mkTray(true); },
  mkfeedclose: function(){ mkTray(false); },
  mkfeed: function(el){ mkDoFeed(el.getAttribute('data-id')); },
  mklove: function(){
    var dog = S.mk.data && S.mk.data.dog; if (!dog) return;
    var cap = (typeof dog.loveMax === 'number') ? dog.loveMax : 100;
    alertBox('L\'affection',
      dog.name + ' est arrivé le cœur plein. Ensuite son affection suit sa forme, la moyenne de sa faim et de sa joie, '
      + 'qui est de ' + cap + ' en ce moment.\n\n'
      + (dog.grace
          ? 'Premier jour : elle reste à 100 quoi qu\'il arrive, encore ' + mkLeft(dog.grace) + '. Profitez-en pour remonter sa forme.'
          : (cap < Math.round(dog.love)
              ? 'Elle est au-dessus, donc elle va lentement redescendre vers ' + cap + '. Nourrissez-le pour remonter sa forme.'
              : 'Elle est dans les clous, rien ne la tire vers le bas.'))
      + '\n\nChaque caresse et chaque gamelle la font monter tout de suite, et la première attention de la journée donne un gros bonus. '
      + 'Sauter une journée entière la fait chuter d\'un coup.', {cancel:false, ok:'Compris'});
  },
  mkgraves: function(){ var sh = $('mksheet'); if (sh) sh.className = 'mksheet show'; },
  mkgravesclose: function(){ var sh = $('mksheet'); if (sh) sh.className = 'mksheet'; },
  mkkennel: function(){
    var d = S.mk.data || {};
    var price = d.kennelPrice || 25, max = d.kennelMax || 14, coins = d.coins || 0;
    alertBox('Chenil', price + ' Suncoins par jour, il est gardé et nourri. Vous en avez ' + coins + '. Combien de jours ?',
      {input:'Nombre de jours', value:'3', max:2, ok:'Déposer', cb:function(v){
        var n = parseInt(String(v).replace(/\D/g, ''), 10) || 0;
        if (n < 1) { mkSay('Indiquez au moins un jour.', true); return; }
        if (n > max) { mkSay('Au maximum ' + max + ' jours d\'affilée.', true); return; }
        if (n * price > coins) { mkSay('Il vous faut ' + (n * price) + ' Suncoins.', true); return; }
        try { gmod.MarleyAct('kennel', String(n)); } catch(e){}
      }});
  },
  mkrename: function(){
    var cur = (S.mk.data && S.mk.data.dog && S.mk.data.dog.name) || '';
    alertBox('Renommer', 'Comment voulez-vous l\'appeler ?', {input:'Son nom', value:cur, max:16, ok:'Valider', cb:function(v){
      if (!v) return;
      try { gmod.MarleyAct('rename', v); } catch(e){}
    }});
  },
  plrefresh: function(){ polLoad(); },
  plfile: function(el){
    S.pl.file = null;
    S.sub = {name:'plfile'};
    try { gmod.PoliceFile(el.getAttribute('data-id')); } catch(e){}
    render();
  },
  strefresh: function(){ storeLoad(); },
  stbuy: function(el){
    var id = el.getAttribute('data-id');
    try { gmod.StoreBuy(String(id), ''); } catch(e){}
  },
  stnumbuy: function(){
    var inp = $('stnum');
    var n = cleanNum(inp ? inp.value : S.st.wanted);
    if (n.length !== DIGITS) { alertBox('Numéro incomplet', 'Il faut ' + DIGITS + ' chiffres, en commençant par 06.', {cancel:false}); return; }
    var it = stByType('number')[0];
    if (!it) return;
    alertBox('Acheter ce numéro ?', fmtNum(n) + ' pour ' + stPrice(it.price) + '.', {ok:'Acheter', cb:function(){
      try { gmod.StoreBuy(String(it.id), n); } catch(e){}
    }});
  },
  playring: function(el){ try { gmod.PlayRing(el.getAttribute('data-f') || ''); } catch(e){} },
  setring: function(el){
    S.settings.ringtone = el.getAttribute('data-f') || '';
    S.settings.ringsecs = parseInt(el.getAttribute('data-s'), 10) || 0;
    saveSettings();
    render();
  },
  stftype: function(el){ S.st.form.type = el.getAttribute('data-t'); render(); stBindForm(); },
  stfnew: function(){ S.st.form = {id:0, type:'wall', name:'', file:'', price:'100', secs:''}; render(); stBindForm(); },
  stfedit: function(el){
    var id = parseInt(el.getAttribute('data-id'), 10);
    for (var i = 0; i < S.st.list.length; i++) {
      var it = S.st.list[i];
      if (it.id === id) {
        S.st.form = {id:it.id, type:it.type, name:it.name, file:it.file, price:String(it.price || ''), secs:String(it.secs || '')};
        break;
      }
    }
    render(); stBindForm();
    $('abody').scrollTop = 0;
  },
  stfdel: function(el){
    var id = el.getAttribute('data-id');
    alertBox('Retirer cet article ?', 'Il disparaît du catalogue et des achats des joueurs.', {ok:'Retirer', danger:true, cb:function(){
      try { gmod.StoreAdmin('del', String(id), '', '', '', '0', '0'); } catch(e){}
    }});
  },
  stfsave: function(){
    var f = S.st.form;
    if (!String(f.name).trim()) { alertBox('Nom manquant', 'Donnez un nom à l\'article.', {cancel:false}); return; }
    var what = f.id > 0 ? 'edit' : 'add';
    try { gmod.StoreAdmin(what, String(f.id), f.type, f.name, f.file, String(parseInt(f.price, 10) || 0), String(parseInt(f.secs, 10) || 0)); } catch(e){}
    if (what === 'add') S.st.form = {id:0, type:f.type, name:'', file:'', price:'100', secs:''};
  },
  gmopen: function(el){ gmStop(); S.gm = {}; S.sub = {name:'g', param:el.getAttribute('data-id')}; render(); wantKeyboard(true); },
  gmreplay: function(){ var g = S.sub && S.sub.param; if (!g) return; gmStop(); GM_START[g](); S.gm.game = g; GM_DRAW[g](); },
  g2move: function(el){ g2Move(parseInt(el.getAttribute('data-d'), 10)); },
  mntap: function(el){ mnTap(parseInt(el.getAttribute('data-i'), 10)); },
  mnflag: function(){ S.gm.flagMode = !S.gm.flagMode; mnDraw(); },
  snturn: function(el){
    var d = parseInt(el.getAttribute('data-d'), 10);
    snTurn(d === 3 ? -1 : (d === 1 ? 1 : 0), d === 0 ? -1 : (d === 2 ? 1 : 0));
  },
  tttap: function(el){ ttTap(parseInt(el.getAttribute('data-i'), 10)); },
  memtap: function(el){ memTap(parseInt(el.getAttribute('data-i'), 10)); },
  screfresh: function(){ scLoad(); },
  famsend: function(){
    var inp = $('famIn');
    if (!inp) return;
    var t = inp.value.trim();
    if (!t) return;
    try { gmod.FamChat(t); } catch(e){}
    inp.value = '';
    $('famSend').className = 'send off';
  },
  farefresh: function(){ faLoad(); },
  clocktap: function(){ dkTap(); },
  dkcat: function(el){ S.dk.cat = el.getAttribute('data-id'); dkLoad(); render(); },
  dkfcat: function(el){ S.dk.draft.cat = el.getAttribute('data-id'); render(); dkBindForm(); },
  dkopen: function(el){ S.sub = {name:'dk', param:el.getAttribute('data-id')}; render(); },
  dknew: function(){ S.sub = {name:'dknew'}; render(); },
  dkpickphoto: function(){ S.sub = {name:'dkpick'}; render(); },
  dkphoto: function(el){ S.dk.pickPhoto = parseInt(el.getAttribute('data-id'), 10) || 0; S.sub = {name:'dknew'}; render(); },
  dkrmphoto: function(){ S.dk.pickPhoto = 0; render(); dkBindForm(); },
  dkhandle: function(){
    var n = $('dkname'); var v = (n ? n.value : S.dk.name).trim();
    if (v.length < 3) { alertBox('Darknet', 'Au moins 3 caractères.', {cancel:false}); return; }
    try { gmod.DarkHandle(v); } catch(e){}
  },
  dkrename: function(){
    alertBox('Pseudo', 'Nouveau pseudo. Vos annonces en cours le prendront aussi.', {input:'pseudo', value:S.dk.handle, max:16, ok:'Changer', cb:function(v){
      if (!v || v.trim().length < 3) return;
      try { gmod.DarkHandle(v.trim()); } catch(e){}
    }});
  },
  dksend: function(){
    var d = S.dk.draft;
    if (!String(d.title).trim()) { alertBox('Titre manquant', 'Donnez un titre.', {cancel:false}); return; }
    try { gmod.DarkPost(d.title, d.text, String(parseInt(d.price, 10) || 0), d.cat, String(S.dk.pickPhoto || 0)); } catch(e){}
  },
  dkdel: function(el){
    var id = el.getAttribute('data-id');
    alertBox('Retirer cette annonce ?', 'Elle disparaît du réseau.', {ok:'Retirer', danger:true, cb:function(){ try { gmod.DarkDelete(String(id)); } catch(e){} }});
  },
  dkmsg: function(el){
    /* Le numéro reste caché dans la fiche : le message part vers le pseudo, et
       c'est la conversation SMS qui devient le canal. */
    var a = dkById(el.getAttribute('data-id')); if (!a) return;
    alertBox('Contacter ' + a.seller, 'Un SMS sera envoyé au vendeur depuis votre numéro. Continuer ?', {ok:'Écrire', cb:function(){
      try { gmod.DarkContact(String(a.id)); } catch(e){}
    }});
  },
  adcat: function(el){ S.ad.cat = el.getAttribute('data-id'); adLoad(); render(); },
  adfcat: function(el){ S.ad.draft.cat = el.getAttribute('data-id'); render(); adBindForm(); },
  adopen: function(el){ S.sub = {name:'ad', param:el.getAttribute('data-id')}; render(); },
  adnew: function(){ S.sub = {name:'adnew'}; render(); },
  adpickphoto: function(){ S.sub = {name:'adpick'}; render(); },
  adphoto: function(el){ S.ad.pickPhoto = parseInt(el.getAttribute('data-id'), 10) || 0; S.sub = {name:'adnew'}; render(); },
  adrmphoto: function(){ S.ad.pickPhoto = 0; render(); adBindForm(); },
  adsend: function(){
    var d = S.ad.draft;
    if (!String(d.title).trim()) { alertBox('Titre manquant', 'Donnez un titre à votre annonce.', {cancel:false}); return; }
    try { gmod.AdPost(d.title, d.text, String(parseInt(d.price, 10) || 0), d.cat, String(S.ad.pickPhoto || 0)); } catch(e){}
  },
  addel: function(el){
    var id = el.getAttribute('data-id');
    alertBox('Retirer cette annonce ?', 'Elle disparaîtra pour tout le monde.', {ok:'Retirer', danger:true, cb:function(){
      try { gmod.AdDelete(String(id)); } catch(e){}
    }});
  },
  admsg: function(el){
    var n = cleanNum(el.getAttribute('data-n'));
    if (!n) return;
    S.app = 'sms'; S.sub = {name:'conv', param:n};
    if (!S.convs[n]) S.convs[n] = [];
    render();
  },
  prrefresh: function(){ prLoad(); },
  wtrefresh: function(){ wtLoad(); },
  snedit: function(){ S.sub = {name:'snedit'}; loadPhotos(!S.photos.length); render(); },
  snpickavatar: function(){ S.sub = {name:'snavatar'}; render(); },
  snavatarpick: function(el){
    var id = parseInt(el.getAttribute('data-id'), 10) || 0, ph = photoById(id);
    S.sn.setupPhoto = id; S.sn.setupUrl = ph ? ph.url : '';
    S.sub = S.sn.me ? {name:'snedit'} : null;
    render();
  },
  snadd: function(){
    alertBox('Ajouter un ami', 'Entrez son pseudo Snap.', {input:'pseudo', max:15, ok:'Ajouter', keepOpen:true,
      validate:function(v){ return String(v).replace(/[^a-zA-Z0-9_]/g, '').length < 3 ? 'Pseudo trop court.' : null; },
      cb:function(v){ try { gmod.SnapFriend('add', String(v)); } catch(e){} setTimeout(closeAlert, 400); }});
  },
  snaccept: function(el){ try { gmod.SnapFriend('accept', el.getAttribute('data-s')); } catch(e){} },
  snrestore: function(el){
    var s = el.getAttribute('data-s'), f = null;
    for (var i = 0; i < S.sn.friends.length; i++) if (S.sn.friends[i].steam === s) f = S.sn.friends[i];
    if (!f || !snCanRestore(f)) { render(); return; }
    alertBox('Rallumer les flammes',
      'Vos ' + f.lost + ' jour' + (f.lost > 1 ? 's' : '') + ' de flammes avec ' + f.name + ' sont perdus. '
      + 'Rallumez-les pour vous deux contre ' + f.lostPrice + ' Suncoins (' + Math.round(f.lostPrice / f.lost) + ' par jour). '
      + 'Il reste ' + snLeft(snRestoreLeft(f)) + ' pour le faire. Ensuite, envoyez-vous chacun un snap dans les 24 h.',
      {ok:'Payer ' + f.lostPrice + ' Suncoins', cb:function(){ try { gmod.SnapFriend('restore', s); } catch(e){} }});
  },
  snchat: function(el){
    S.sn.target = el.getAttribute('data-s'); S.sn.chat = null;
    S.sub = {name:'snchat'};
    try { gmod.SnapChat(S.sn.target); } catch(e){}
    render();
  },
  snshoot: function(){ try { gmod.SnapCamera(); } catch(e){} },
  sntoggle: function(el){ var s = el.getAttribute('data-s'); if (S.sn.pick[s]) delete S.sn.pick[s]; else S.sn.pick[s] = true; render(); },
  snsendnow: function(){
    var ids = [];
    for (var k in S.sn.pick) ids.push(k);
    if (!ids.length) { alertBox('Snap', 'Choisissez au moins un ami.', {cancel:false}); return; }
    try { gmod.SnapSend('snap', ids.join(','), ''); } catch(e){}
  },
  sntext: function(){
    var i = $('snin'); if (!i || !i.value.trim()) return;
    try { gmod.SnapSend('text', S.sn.target, i.value.trim()); } catch(e){}
    i.value = ''; $('snsend').className = 'send off';
    setTimeout(function(){ try { gmod.SnapChat(S.sn.target); } catch(e){} }, 400);
  },
  snopen: function(el){ try { gmod.SnapOpen(el.getAttribute('data-id')); } catch(e){} },
  snclose: function(){ snClose(); },
  xpickavatar: function(){ S.sub = {name:'xavatar'}; render(); },
  xavatarpick: function(el){
    var id = parseInt(el.getAttribute('data-id'), 10) || 0;
    var ph = photoById(id);
    S.x.setupPhoto = id; S.x.setupUrl = ph ? ph.url : '';
    S.sub = S.x.me ? {name:'xedit'} : null;
    render();
  },
  wall: function(el){ S.settings.wallpaper = el.getAttribute('data-id'); applyWall(); saveSettings(); render(); },
  stpreview: function(el){ wallPreview(el.getAttribute('data-id')); },
  wprevclose: function(){ wallPreviewClose(); },
  wprevbuy: function(el){ wallPreviewClose(); ACT.stbuy(el); },
  wprevuse: function(el){ wallPreviewClose(); ACT.wall(el); },
  cmute: function(){ callOpt('mute'); },
  cspk: function(){ callOpt('speaker'); },
  msgtap: function(el){ openReacts(el); },
  react: function(el){
    var id = el.getAttribute('data-m'), kind = el.getAttribute('data-k');
    var mine = (S.reacts[id] || {}).mine;
    /* la meme deux fois = on l'enleve, comme sur iMessage */
    try { gmod.SmsReact(String(id), mine === kind ? '' : kind); } catch (e) {}
    closeReacts();
  },
  notifx: function(el){ var i = parseInt(el.getAttribute('data-i'), 10); if (S.notifs[i]) { S.notifs.splice(i, 1); renderLock(); } },
  smsphoto: function(el){ var n = el.getAttribute('data-n'); S.smsPick = (S.smsPick === n) ? null : n; if (S.smsPick) loadPhotos(true); render(); },
  smssendphoto: function(el){ var n = el.getAttribute('data-n'), id = el.getAttribute('data-id'); S.smsPick = null; try { gmod.SendSMS(n, '[photo:' + id + ']'); } catch(e){} render(); },
  toggle: function(el){ var k = el.getAttribute('data-k'); var on = (k === 'sounds' || k === 'blur') ? S.settings[k] !== false : !!S.settings[k]; S.settings[k] = !on; if (k === 'blur') applyWall(); saveSettings(); render(); },
  calc: function(el){ calcKey(el.getAttribute('data-k')); },
  newnote: function(){ S.notes.unshift({text:'', time:Date.now() / 1000}); saveNotes(); S.noteSaved = true; S.sub = {name:'edit', param:0}; render(); },
  editnote: function(el){ S.sub = {name:'edit', param:parseInt(el.getAttribute('data-i'), 10)}; render(); },
  delnote: function(){ if (!S.sub) return; var i = S.sub.param; alertBox('Supprimer la note ?', '', {ok:'Supprimer', danger:true, cb:function(){ S.notes.splice(i, 1); saveNotes(); S.sub = null; render(); }}); },
  service: function(el){ var id = el.getAttribute('data-id'); alertBox('Appeler : ' + id, 'Message pour les agents (facultatif)', {input:'Ex : agression rue principale', max:80, ok:'Appeler', cb:function(msg){ try { gmod.ServiceCall(id, msg || ''); } catch(e){} pushNotif('services', 'Services', 'Appel envoyé : ' + id); }}); },
  alok: function(){
    var opts = S.alertOpts || {}, i = $('alIn'), v = i ? i.value : '';
    if (opts.phone) { var pe = numError(v); if (pe) { showAlertError(pe); return; } }
    if (opts.validate) { var e = opts.validate(v); if (e) { showAlertError(e); return; } }
    var cb = S.alertCb;
    if (!opts.keepOpen) closeAlert();
    if (cb) cb(opts.phone ? cleanNum(v) : v);
  },
  alcancel: function(){ closeAlert(); }
};
function saveSettings(){ try { gmod.SaveSettings(JSON.stringify(S.settings)); } catch(e){} }

/* Nommer un contact. La fenetre ne se ferme qu'une fois le serveur d'accord :
   si le numero n'existe pas, il renvoie l'erreur et elle s'affiche en rouge. */
function askContactName(number, def, title){
  alertBox(title || 'Nom du contact', fmtNum(number), {
    input:'Nom', max:32, value:def || '', ok:'Enregistrer', keepOpen:true, closeOnContacts:true,
    validate:function(v){ return String(v).trim().length < 1 ? 'Donnez un nom à ce contact.' : null; },
    cb:function(name){ try { gmod.AddContact(number, String(name).trim()); } catch(e){} }
  });
}

document.addEventListener('click', function(e){
  var el = e.target;
  while (el && el !== document.body) {
    var act = el.getAttribute && el.getAttribute('data-act');
    if (act && ACT[act]) { ACT[act](el); return; }
    el = el.parentNode;
  }
});
/* ZQSD, WASD ou les fleches : les deux dispositions de clavier marchent.
   On ne capte rien tant qu'on ecrit dans un champ. */
function gmKey(e){
  if (S.app !== 'games' || !S.sub || S.sub.name !== 'g') return false;
  var t = e.target;
  if (t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA')) return false;

  var k = String(e.key || '').toLowerCase(), c = e.keyCode, dir = null;
  if (k === 'z' || k === 'w' || c === 38 || c === 90 || c === 87) dir = 0;
  else if (k === 'd' || c === 39 || c === 68) dir = 1;
  else if (k === 's' || c === 40 || c === 83) dir = 2;
  else if (k === 'q' || k === 'a' || c === 37 || c === 81 || c === 65) dir = 3;
  if (dir === null) return false;

  if (S.sub.param === '2048') { g2Move(dir); return true; }
  if (S.sub.param === 'snake') {
    snTurn(dir === 3 ? -1 : (dir === 1 ? 1 : 0), dir === 0 ? -1 : (dir === 2 ? 1 : 0));
    return true;
  }
  return false;
}

document.addEventListener('keydown', function(e){
  if (gmKey(e)) { e.preventDefault(); return; }
  if (e.keyCode === 27 || e.key === 'Escape') {
    e.preventDefault();
    if ($('alert').classList.contains('show')) { closeAlert(); return; }
    if (S.ccOpen) { closeCC(); return; }
    try { gmod.Close(); } catch(err){}
    return;
  }
  if ((e.keyCode === 13 || e.key === 'Enter') && $('alert').classList.contains('show')) { e.preventDefault(); ACT.alok(); }
});
document.addEventListener('mousedown', function(e){ e.stopPropagation(); });

/* Infobulles : tout element portant data-tip explique ce qu'il est au survol.
   Le navigateur de GMod n'affiche pas les `title` natifs, d'ou cette bulle
   maison, positionnee en left/top (jamais en transform). */
var tipT = null, tipFor = null;
function tipHide(){ clearTimeout(tipT); tipT = null; tipFor = null; var t = $('tip'); if (t) t.className = ''; }
function tipShow(el, text){
  var t = $('tip');
  if (!t) { t = document.createElement('div'); t.id = 'tip'; $('screen').appendChild(t); }
  t.textContent = text;
  t.className = '';
  var sr = $('screen').getBoundingClientRect(), r = el.getBoundingClientRect();
  var W = sr.width, tw = Math.min(t.offsetWidth || 200, W - 16);
  var cx = r.left - sr.left + r.width / 2;
  var left = Math.max(8, Math.min(W - tw - 8, cx - tw / 2));
  var top = r.top - sr.top - t.offsetHeight - 10, below = false;
  if (top < 44) { top = r.bottom - sr.top + 10; below = true; }
  t.style.left = left + 'px'; t.style.top = top + 'px';
  t.style.setProperty('--ax', Math.max(12, Math.min(tw - 12, cx - left)) + 'px');
  t.className = 'show' + (below ? ' below' : '');
}
document.addEventListener('mouseover', function(e){
  var el = e.target;
  while (el && el !== document.body && !(el.getAttribute && el.getAttribute('data-tip'))) el = el.parentNode;
  if (!el || el === document.body) { if (tipFor) tipHide(); return; }
  if (el === tipFor) return;
  tipHide(); tipFor = el;
  tipT = setTimeout(function(){ if (tipFor === el) tipShow(el, el.getAttribute('data-tip')); }, 260);
});
document.addEventListener('mouseout', function(e){
  var to = e.relatedTarget, el = to;
  while (el && el !== document.body && el !== tipFor) el = el.parentNode;
  if (el !== tipFor) tipHide();
});
document.addEventListener('click', function(){ tipHide(); }, true);

/* ============================================================
   Demo hors jeu (pas d'objet gmod)
   ============================================================ */
if (!window.gmod) {
  var now = Date.now() / 1000;
  var DEMOGOV = { election:{running:false, soon:false, wait:0, cost:0, min:2, max:4, entered:false, voted:false,
    canRun:true, canVote:false, mayorBlocks:false, full:false,
    candidates:[{idx:1, name:'Nina Roche', job:'Citoyen', votes:0, me:false}]} };
  var DEMOSN = { me:null, next:5,
    friends:[{steam:'f1', handle:'jean', name:'Jean Dupont', url:'', streak:3, unread:2, last:Date.now()/1000 - 600, online:true},
             {steam:'f2', handle:'sarah', name:'Sarah Connor', url:'', streak:0, lost:12, lostPrice:36, restoreIn:150000, unread:0, last:Date.now()/1000 - 90000, online:false}],
    requests:[{steam:'f3', handle:'kevin', name:'Kevin', url:''}],
    msgs:[{id:1, mine:false, kind:'photo', text:'', time:Date.now()/1000 - 600, opened:false},
          {id:2, mine:true, kind:'text', text:'trop bien ce spawn', time:Date.now()/1000 - 300, opened:false}]
  };
  var DEMOX = { me:null, next:10, posts:[
    {id:1, author:'xan', handle:'xaneiram', name:'Xavier Neiram', avatar:'', text:'Eregent à vendre 45M Stock - 47M Full perf + couleur au choix #LSCoFD', photo_url:'assets/wallpapers/sunset.jpg', reply_to:0, time:now - 21600, likes:3, reposts:1, replies:2, liked:false, reposted:false},
    {id:2, author:'sha', handle:'shadowww', name:'Shadow', avatar:'', text:'regardez ces employes ils ouvrent mm pas les portes', photo_url:'', reply_to:0, time:now - 39600, likes:0, reposts:0, replies:0, liked:false, reposted:false},
    {id:3, author:'tay', handle:'taytay', name:'Tyron', avatar:'', text:'TAXI EN COLERE GASOIL TROP CHERE #taxi', photo_url:'assets/wallpapers/night.jpg', reply_to:0, time:now - 86000, likes:5, reposts:0, replies:1, liked:true, reposted:false}
  ]};
  window.gmod = {
    Ready: function(){
      SP.init({apps:[{id:'settings',name:'Réglages',icon:'settings.png',kind:'screen'},{id:'store',name:'Store',icon:'store.png',kind:'screen'},{id:'calculator',name:'Calculatrice',icon:'calculator.png',kind:'screen'},{id:'notes',name:'Notes',icon:'notes.png',kind:'screen'},{id:'camera',name:'Caméra',icon:'camera.png',kind:'camera',dock:3},{id:'photos',name:'Photos',icon:'photos.png',kind:'screen',dock:4},{id:'x',name:'X',icon:'x.png',kind:'screen'},{id:'snap',name:'Snap',icon:'snap.png',kind:'screen'},{id:'printers',name:'Printers',icon:'printers.png',kind:'screen'},{id:'ads',name:'Annonces',icon:'ads.png',kind:'screen'},{id:'security',name:'Sécurité',icon:'security.png',kind:'screen'},{id:'family',name:'Famille',icon:'family.png',kind:'screen'},{id:'games',name:'Jeux',icon:'games.png',kind:'screen'},{id:'gov',name:'Gouvernement',icon:'gov.png',kind:'screen'},{id:'police',name:'Police',icon:'police.png',kind:'screen'},{id:'marley',name:'Marley',icon:'marley.png',kind:'screen'},{id:'darknet',name:'Darknet',icon:'darknet.png',kind:'screen',hidden:true},{id:'services',name:'Services',icon:'services.png',kind:'screen'},{id:'phone',name:'Téléphone',icon:'phone.png',kind:'screen',dock:1},{id:'sms',name:'Messages',icon:'sms.png',kind:'screen',dock:2}],
        wallpapers:[{id:'night',name:'Nuit',file:'night.jpg'},{id:'sunset',name:'Sunset',file:'sunset.jpg'},{id:'dark',name:'Sombre',file:'dark.jpg'}],
        settings:{wallpaper:'night',silent:false,sounds:true,streamer:false}, notes:[{text:'Courses\nPain, lait, munitions', time:now - 3600}],
        services:[{id:'Police',name:'Police',desc:'Appelle la Police !',price:0},{id:'Médecin',name:'Médecin',desc:'Appelle un médecin !',price:0},{id:'Mecanicien',name:'Mecanicien',desc:'Appelle un mécanicien !',price:0},{id:'Taxi',name:'Taxi',desc:'Appelle un taxi !',price:0}],
        carrier:'Sunset', version:'1.0.0', me:{name:'Maxime', number:'0612345678'}});
      SP.card({card:{name:'Maxime', number:'0612345678', url:'', photo:0}});
      SP.open();
      SP.sync({number:'0612345678', contacts:[{number:'0655443322',name:'Jean Dupont'},{number:'0699887766',name:'Police - Sarah'}], directory:[{number:'0655443322',name:'Jean Dupont',job:'Citoyen'},{number:'0611223344',name:'Marco Polo',job:'Mécanicien'},{number:'0699887766',name:'Sarah Connor',job:'Policier'}],
        convs:{list:{'0655443322':[{from:'0655443322',to:'0612345678',text:'Salut, t\'es dispo ce soir ?',time:now - 5400},{from:'0612345678',to:'0655443322',text:'Oui vers 21h, je passe te prendre',time:now - 5300},{from:'0655443322',to:'0612345678',text:'Hey',time:now - 2200},{from:'0655443322',to:'0612345678',text:'[photo:2]',time:now - 2100}]}, names:{'0655443322':'Jean Dupont'}}});
      pushNotif('services', 'SERVICE', 'Personne blessée rue principale', null);
      pushNotif('sms', 'Jean Dupont', 'Hey', {app:'sms', sub:{name:'conv', param:'0655443322'}});
    },
    Close: function(){ SP.close(); },
    PlaySound: function(){}, Sync: function(){}, RunApp: function(id){ alertBox('Commande', 'Ouvre le menu : ' + id, {cancel:false}); },
    SendSMS: function(n, t){ var m = {from:'0612345678', to:n, text:t, time:Date.now() / 1000}; SP.sms({msg:m, other:n}); setTimeout(function(){ SP.sms({msg:{from:n, to:'0612345678', text:'Reçu : ' + t, time:Date.now() / 1000}, other:n}); }, 1500); },
    AddContact: function(n, name){ var f = false; for (var i = 0; i < S.contacts.length; i++) if (S.contacts[i].number === n) { S.contacts[i].name = name; f = true; } if (!f) S.contacts.push({number:n, name:name}); S.names[n] = name; SP.contacts({contacts:S.contacts}); },
    RemoveContact: function(n){ S.contacts = S.contacts.filter(function(c){ return c.number !== n; }); delete S.names[n]; SP.contacts({contacts:S.contacts}); },
    Call: function(n){ SP.call({state:'outgoing', number:n, name:nameOf(n)}); setTimeout(function(){ if (S.call) SP.call({state:'active', number:n, name:nameOf(n), duration:0}); }, 2500); },
    Answer: function(){ if (S.call) SP.call({state:'active', number:S.call.number, name:S.call.name, duration:0}); },
    Hangup: function(){ SP.call({state:'ended', reason:'hangup', duration:12}); },
    SaveSettings: function(){}, SaveNotes: function(){}, ServiceCall: function(){}, CopyText: function(){},
    XMod: function(kind, id){
      if (kind === 'info') SP.x({kind:'modinfo', id:id, handle:'xaneiram', name:'Xavier Neiram', nick:'Xavier Neiram', job:'Citoyen', steam:'STEAM_0:1:123 / 7656119', time:Date.now()/1000 - 3600, text:'...'});
      else SP.x({kind:'deleted', id:id});
    },
    Security: function(){
      SP.security({alarm:1, list:[
        {id:1, name:'Porte d\'entrée', auth:'Code PIN', dist:3, cracking:true, hacked:false, broken:false, safe:false, shield:0},
        {id:2, name:'Garage', auth:'Carte', dist:11, cracking:false, hacked:true, broken:false, safe:false, shield:0},
        {id:3, name:'Coffre', auth:'Face ID', dist:6, cracking:false, hacked:false, broken:false, safe:true, shield:120}
      ], log:[
        {who:'Leo Martin', state:'start', name:'Porte d\'entrée', time:Math.floor(Date.now()/1000)-20},
        {who:'Nina Roche', state:'fail', name:'Garage', time:Math.floor(Date.now()/1000)-900}
      ]});
    },
    Marley: (function(){
      var DOG = {name:'Marley', breed:'husky', days:4, hours:103, food:62, happy:78, love:41, health:100,
                 streak:4, caredToday:true, treats:1, petIn:0, playIn:0, kennel:0, loveMax:70, grace:0};
      var FOODS = [
        {id:'croquettes',name:'Croquettes',desc:'La ration de base.',price:500,hunger:30,happy:2,treat:false},
        {id:'patee',name:'Pâtée',desc:'Plus nourrissante.',price:1500,hunger:50,happy:6,treat:false},
        {id:'os',name:'Os à mâcher',desc:'Il s\'occupe des heures.',price:4000,hunger:8,happy:30,treat:true},
        {id:'viande',name:'Viande',desc:'Un vrai repas de chien.',price:8000,hunger:80,happy:16,treat:false},
        {id:'steak',name:'Steak de bœuf',desc:'Le grand luxe.',price:15000,hunger:100,happy:32,treat:false},
        {id:'festin',name:'Festin royal',desc:'Le repas de fête.',price:25000,hunger:100,happy:60,treat:true}
      ];
      var GRAVES = [{name:'Nanouk', breed:'shiba', days:11, died:0, love:74, cause:'Faim et manque de soins'}];
      function send(extra){
        DOG.loveMax = Math.round((DOG.food + DOG.happy) / 2);
        var d = {dog:DOG, foods:FOODS, graves:GRAVES, money:26400, treatsMax:3,
                 coins:320, kennelPrice:25, kennelMax:14};
        for (var k in extra) d[k] = extra[k];
        SP.marley(d);
      }
      var api = function(){ send(); };
      api.adopt = function(n, b){ DOG.name = n || 'Marley'; DOG.breed = b || 'husky'; DOG.days = 0; DOG.hours = 0; DOG.food = 50; DOG.happy = 50; DOG.love = 100; DOG.grace = 86400; send({adopted:DOG.name}); };
      api.act = function(what, arg){
        function love(){ DOG.love = Math.min(100, Math.min(DOG.love + 2, Math.max((DOG.food + DOG.happy) / 2, DOG.love))); }
        if (what === 'pet') { DOG.happy = Math.min(100, DOG.happy + 6); love(); send({ok:DOG.name + ' se colle contre vous.'}); }
        else if (what === 'play') { DOG.happy = Math.min(100, DOG.happy + 22); DOG.food = Math.max(0, DOG.food - 8); love(); send({ok:DOG.name + ' rapporte la balle, épuisé et ravi.'}); }
        else if (what === 'rename') { DOG.name = arg; send({ok:'Il répond déjà à son nouveau nom.'}); }
        else if (what === 'kennel') { var n = parseInt(arg, 10) || 1; DOG.kennel += n * 86400; send({ok:DOG.name + ' part au chenil pour ' + n + ' jour(s).'}); }
        else { for (var i=0;i<FOODS.length;i++) if (FOODS[i].id===arg) { DOG.food=Math.min(100,DOG.food+FOODS[i].hunger); DOG.happy=Math.min(100,DOG.happy+FOODS[i].happy); }
               love(); send({ok:DOG.name + ' engloutit sa gamelle.'}); }
      };
      return api;
    })(),
    MarleyAdopt: function(n, b){ window.gmod.Marley.adopt(n, b); },
    MarleyAct: function(w, a){ window.gmod.Marley.act(w, a); },
    Police: function(){
      var now = Math.floor(Date.now()/1000);
      SP.police({
        plate:'FR 482 KL',
        grade:{rank:4, max:10, name:'Brigadier', prefix:'BRG', played:41000, segFrom:32400, segTo:64800,
               left:23800, top:false, blocked:false, bonus:60, canWant:true, canWarr:true, ladder:[
          {n:1,name:'Gardien de la Paix Stagiaire',prefix:'GDP-STG',req:0,reached:true,current:false},
          {n:2,name:'Gardien de la Paix',prefix:'GDP',req:3600,reached:true,current:false},
          {n:3,name:'Sous-Brigadier de Police',prefix:'S-Brigadier',req:14400,reached:true,current:false},
          {n:4,name:'Brigadier',prefix:'BRG',req:32400,reached:true,current:true},
          {n:5,name:'Brigadier Chef',prefix:'BRG-C',req:64800,reached:false,current:false},
          {n:6,name:'Brigadier Major',prefix:'BRG-M',req:115200,reached:false,current:false}
        ]},
        officers:[{name:'Maxime',job:'Policier',rank:'Brigadier',dist:0,me:true},
                  {name:'Lea Fontaine',job:'*VIP* Chef de Police',rank:'Commissaire Principal',dist:34,me:false}],
        wanted:[{name:'Leo Martin',job:'Citoyen',reason:'Vol à main armée'}],
        jailed:[{name:'Nina Roche',left:240}],
        bail:[{name:'Nina Roche',motif:'Trafic de stupéfiants',price:15000}],
        people:[{id:'1',name:'Leo Martin',job:'Citoyen'},{id:'2',name:'Nina Roche',job:'Dealer'},{id:'3',name:'Lea Fontaine',job:'*VIP* Chef de Police'}]
      });
    },
    PoliceFile: function(id){
      SP.policefile({id:id, name:'Leo Martin', job:'Citoyen', rank:'', plate:'FR 118 AB',
        wanted:'Vol à main armée', jail:0, cuffed:true, fine:2500,
        record:[{date:'21/09/2026',motif:'Port d\'arme prohibé en centre-ville'},
                {date:'14/09/2026',motif:'Refus d\'obtempérer'}],
        reports:[{date:'21/09/2026',police:'Lea Fontaine',text:'Interpellé près de la banque, arme de poing saisie.'}]});
    },
    Gov: function(){
      SP.gov({
        curfew:true, warrant:540, funds:1250000, maxFunds:5000000,
        mayor:null,
        news:'Fermeture du centre-ville jusqu\'à nouvel ordre suite au braquage de la banque.',
        laws:['Le port d\'arme est interdit en centre-ville.',
              'Tout raid doit être précédé d\'un avertissement.',
              'La vente de stupéfiants est passible de 10 minutes de prison.'],
        taxes:[{job:'Citoyen', tax:5, mine:true},{job:'Vendeur d\'armes', tax:18, mine:false},{job:'Banquier', tax:12, mine:false}],
        election:DEMOGOV.election
      });
    },
    GovRun: function(){
      var e = DEMOGOV.election;
      e.entered = true; e.canRun = false;
      e.candidates.push({idx:e.candidates.length + 1, name:'Maxime', job:'Citoyen', votes:0, me:true});
      if (e.candidates.length >= e.min) { e.running = true; e.canVote = true; }
      window.gmod.Gov();
    },
    GovVote: function(i){
      var e = DEMOGOV.election;
      for (var k = 0; k < e.candidates.length; k++) if (String(e.candidates[k].idx) === String(i)) e.candidates[k].votes++;
      e.voted = true; e.canVote = false;
      window.gmod.Gov();
    },
    Store: function(){
      SP.store({coins:1250, admin:true, ready:true, number:'0612345678', list:[
        {id:1, type:'number', name:'Numéro personnalisé', file:'', price:500, secs:0, owned:false},
        {id:5, type:'cert', name:'Certification X', file:'x', price:500, secs:0, owned:true},
        {id:6, type:'cert', name:'Certification Snap', file:'snap', price:500, secs:0, owned:false},
        {id:2, type:'wall', name:'Coucher de soleil', file:'sunset.jpg', price:100, secs:0, owned:true, msg:''},
        {id:7, type:'wall', name:'Sunset EasyRP', file:'night.jpg', price:100, secs:0, owned:true, msg:'1551911553341857872'},
        {id:3, type:'wall', name:'Ville la nuit', file:'dark.jpg', price:100, secs:0, owned:false},
        {id:4, type:'ring', name:'Sonnerie classique', file:'sunseteasy_iphone/ring.wav', price:100, secs:3, owned:true}
      ]});
    },
    StoreBuy: function(){ SP.store({bought:'Article débloqué.'}); },
    StoreAdmin: function(){ SP.store({bought:'Catalogue enregistré.'}); },
    PlayRing: function(){},
    FamChat: function(t){ SP.fammsg({time:Math.floor(Date.now()/1000), text:t, who:'Leo Martin', id:'STEAM_0:1:2'}); },
    Family: function(){
      SP.family({mySteam:'STEAM_0:0:1', name:'Les Corbeaux', level:14, exp:820, expMax:1400, money:4250000, max:12, owner:false, canChat:true,
        territories:[{name:'Le port', since:Math.floor(Date.now()/1000)-7200},{name:'La casse', since:Math.floor(Date.now()/1000)-600}],
        chat:[
          {time:Math.floor(Date.now()/1000)-900, text:'On se retrouve au port dans 5 min', who:'Maxime', id:'STEAM_0:0:1'},
          {time:Math.floor(Date.now()/1000)-300, text:'Ok j arrive', who:'Leo Martin', id:'STEAM_0:1:2'}
        ], members:[
        {name:'Maxime', role:'Chef', owner:true, me:false, online:true, job:'Citoyen', dist:24},
        {name:'Leo Martin', role:'Bras droit', owner:false, me:true, online:true, job:'Dealer', dist:0},
        {name:'Nina Roche', role:'Membre', owner:false, me:false, online:false, job:'', dist:0}
      ]});
    },
    Dark: (function(){
      var H = '', LIST = [
        {id:901, title:'Glock 18 neuve, jamais servie', text:'Remise en main propre, quartier nord, pas de questions.', price:38000, cat:'dark_arme', seller:'gh0st', number:'', url:'', time:Math.floor(Date.now()/1000)-1800, mine:false, authorNick:'Leo Martin', authorSteam:'76561198000000001'},
        {id:902, title:'Meth pure 5 kg', text:'Lot unique. Paiement cash.', price:90000, cat:'dark_drogue', seller:'blanche', number:'', url:'', time:Math.floor(Date.now()/1000)-7200, mine:false, authorNick:'hors ligne', authorSteam:'76561198000000002'}
      ];
      var api = function(cat, q){ SP.dark({list:LIST, cat:cat, query:q, staff:true, handle:H}); };
      api.handle = function(h){ H = h; SP.dark({list:LIST, cat:'tous', query:'', staff:true, handle:H, handleSet:H}); };
      api.post = function(t, x, p, c){ LIST.unshift({id:900+LIST.length+1, title:t, text:x, price:parseInt(p,10)||0, cat:c, seller:H, number:'', url:'', time:Math.floor(Date.now()/1000), mine:true}); SP.dark({list:LIST, staff:true, handle:H, posted:true}); };
      api.del = function(id){ for (var i=LIST.length-1;i>=0;i--) if (String(LIST[i].id)===String(id)) LIST.splice(i,1); SP.dark({list:LIST, staff:true, handle:H, deleted:id}); };
      return api;
    })(),
    DarkHandle: function(h){ window.gmod.Dark.handle(h); },
    DarkPost: function(t, x, p, c){ window.gmod.Dark.post(t, x, p, c); },
    DarkDelete: function(id){ window.gmod.Dark.del(id); },
    DarkContact: function(){ alertBox('Darknet', 'SMS envoyé (démo).', {cancel:false}); },
    Ads: function(cat, q){
      SP.ads({list:[
        {id:1, title:'Nissan GTR full options', text:'Très peu servie, entretien à jour.\nVisible au garage nord.', price:485000, cat:'vehicule', seller:'Leo Martin', number:'0612345678', url:'', time:Math.floor(Date.now()/1000)-3600, mine:false},
        {id:2, title:'Appartement 2 pièces centre', text:'Keypad neuf, vue sur la place.', price:120000, cat:'immo', seller:'Maxime', number:'0698765432', url:'', time:Math.floor(Date.now()/1000)-86400, mine:true}
      ], cat:cat, query:q});
    },
    AdPost: function(){ SP.ads({posted:true}); },
    AdDelete: function(){ SP.ads({deleted:1}); },
    Wanted: function(){
      SP.wanted({list:[
        {name:'Leo Martin', job:'Citoyen', reason:'Vol à main armée', jailed:false},
        {name:'Nina Roche', job:'Dealer', reason:'Trafic de stupéfiants', jailed:true}
      ]});
    },
    Printers: function(){
      SP.printers({total:12500, totalStr:'12,500€', list:[
        {id:1, name:'Sunset Printer', money:8200, moneyStr:'8,200€', max:100000, maxStr:'100,000€', dura:72, ink:0, maxInk:0, state:'printing', dist:14},
        {id:2, name:'Sunset Printer Vip', money:4300, moneyStr:'4,300€', max:100000, maxStr:'100,000€', dura:18, ink:0, maxInk:0, state:'full', dist:14}
      ]});
    },
    SnapProfile: function(handle, name, photo){
      if (handle === 'pris') { SP.snap({kind:'profile_error', error:'Ce pseudo est déjà pris.'}); return; }
      var ph = photoById(parseInt(photo, 10));
      DEMOSN.me = {handle:handle, name:name, url:ph ? ph.url : ''};
      SP.snap({kind:'profile', steam:'me', user:DEMOSN.me});
      setTimeout(function(){ gmod.SnapList(); }, 100);
    },
    SnapList: function(){ SP.snap({kind:'list', friends:DEMOSN.friends, requests:DEMOSN.requests}); },
    SnapFriend: function(kind, value){
      if (kind === 'add') {
        if (value === 'inconnu') { SP.snap({kind:'friend_error', error:'Aucun compte @inconnu.'}); return; }
        DEMOSN.friends.push({steam:'f' + DEMOSN.friends.length, handle:value, name:value, url:'', streak:0, unread:0, last:0, online:true});
      }
      if (kind === 'restore') { for (var r = 0; r < DEMOSN.friends.length; r++) if (DEMOSN.friends[r].steam === value) { var fr = DEMOSN.friends[r]; fr.streak += fr.lost; fr.lost = 0; SP.snap({kind:'restored', friend:value, streak:fr.streak}); } }
      if (kind === 'accept') { DEMOSN.friends.push({steam:value, handle:'kevin', name:'Kevin', url:'', streak:0, unread:0, last:0, online:true}); DEMOSN.requests = []; }
      SP.snap({kind:'list', friends:DEMOSN.friends, requests:DEMOSN.requests});
    },
    SnapSend: function(kind, targets, text){
      if (kind === 'prepare') return;
      if (kind === 'text') { DEMOSN.msgs.push({id:DEMOSN.next++, mine:true, kind:'text', text:text, time:Date.now()/1000, opened:false}); SP.snap({kind:'chat', target:targets, list:DEMOSN.msgs}); return; }
      var n = targets.split(',').length;
      for (var i = 0; i < DEMOSN.friends.length; i++) if (targets.indexOf(DEMOSN.friends[i].steam) >= 0) DEMOSN.friends[i].streak++;
      SP.snap({kind:'sent', n:n});
      SP.snap({kind:'list', friends:DEMOSN.friends, requests:DEMOSN.requests});
    },
    SnapChat: function(target){ SP.snap({kind:'chat', target:target, list:DEMOSN.msgs}); },
    SnapOpen: function(id){
      for (var i = 0; i < DEMOSN.msgs.length; i++) if (String(DEMOSN.msgs[i].id) === String(id)) DEMOSN.msgs[i].opened = true;
      SP.snap({kind:'open', id:id, url:'assets/wallpapers/night.jpg'});
    },
    SnapCamera: function(){ SP.snapCapturing({}); setTimeout(function(){ SP.snap({kind:'captured', url:'assets/wallpapers/sunset.jpg'}); }, 900); },
    XProfile: function(handle, name, photo){
      if (handle === 'pris') { SP.x({kind:'profile_error', error:'Cet identifiant est déjà pris.'}); return; }
      var ph = photoById(parseInt(photo, 10));
      DEMOX.me = {handle:handle, name:name, url:ph ? ph.url : ''};
      SP.x({kind:'profile', user:DEMOX.me, steam:'me', staff:true});
    },
    XFeed: function(view, param){
      if (view === 'search' && !param) { SP.x({kind:'trends', list:[{tag:'LSCoFD', n:4},{tag:'taxi', n:2},{tag:'sunset', n:1}]}); return; }
      if (view === 'notifs') { SP.x({kind:'notifs', list:[
        {id:1, kind:'like', handle:'jake', name:'Jake Parker', avatar:'', text:'Eregent à vendre 45M', post:1, time:Date.now()/1000 - 900},
        {id:2, kind:'follow', handle:'rn99', name:'RN99', avatar:'', text:'', post:0, time:Date.now()/1000 - 4000}]}); return; }
      var list = DEMOX.posts.slice();
      if (view === 'following') list = [];
      if (view === 'search') list = list.filter(function(p){ return (p.text + p.handle).toLowerCase().indexOf(String(param).toLowerCase().replace('#','')) >= 0; });
      if (view === 'profile') list = list.filter(function(p){ return p.author === 'me'; });
      SP.x({kind:'feed', view:view, list:list, query:(view === 'search' ? param : undefined)});
    },
    XPost: function(text, photo, reply){
      var ph = photoById(parseInt(photo, 10));
      DEMOX.posts.unshift({id:DEMOX.next++, author:'me', handle:(DEMOX.me && DEMOX.me.handle) || 'moi', name:(DEMOX.me && DEMOX.me.name) || 'Moi',
        avatar:(DEMOX.me && DEMOX.me.url) || '', text:text, photo_url:ph ? ph.url : '', reply_to:parseInt(reply, 10) || 0,
        time:Date.now()/1000, likes:0, reposts:0, replies:0, liked:false, reposted:false});
      SP.x({kind:'posted', reply_to:parseInt(reply, 10) || 0});
    },
    XAction: function(kind, value){
      if (kind === 'like' || kind === 'repost') { var id = parseInt(value, 10); for (var i = 0; i < DEMOX.posts.length; i++) if (DEMOX.posts[i].id === id) { var on = !(kind === 'like' ? DEMOX.posts[i].liked : DEMOX.posts[i].reposted); SP.x({kind:'toggled', id:id, what:kind, on:on}); } return; }
      if (kind === 'follow') { SP.x({kind:'followed', target:value, on:true}); return; }
      if (kind === 'delete') { DEMOX.posts = DEMOX.posts.filter(function(p){ return String(p.id) !== String(value); }); SP.x({kind:'deleted', id:value}); }
    },
    XThread: function(id){
      id = parseInt(id, 10);
      var post = null;
      for (var i = 0; i < DEMOX.posts.length; i++) if (DEMOX.posts[i].id === id) post = DEMOX.posts[i];
      if (post) SP.x({kind:'thread', post:post, list:[]});
    },
    Block: function(n, on){ if (on === '1') S.blocked.push({number:n, name:nameOf(n)}); else S.blocked = S.blocked.filter(function(b){ return b.number !== n; }); SP.blocked({list:S.blocked}); },
    SetCard: function(name, photo){ S.card.name = name; S.card.photo = parseInt(photo, 10) || 0; var ph = photoById(S.card.photo); S.card.url = ph ? ph.url : ''; SP.card({card:S.card}); },
    AirdropNear: function(){ SP.nearby({list:[{steamid:'1', name:'Marco Polo', job:'Mécanicien', dist:4},{steamid:'2', name:'Sarah Connor', job:'Policier', dist:9}]}); },
    AirdropSend: function(sid, kind){ SP.airdrop({state:'sent', to:'Marco Polo'}); setTimeout(function(){ SP.airdrop({state:'accepted', by:'Marco Polo'}); }, 1500); },
    AirdropAnswer: function(){},
    Camera: function(){ SP.uploading({on:true}); openApp('photos'); setTimeout(function(){ SP.photo({photo:{id:Date.now() % 100000, url:'assets/wallpapers/sunset.jpg', taken:Date.now() / 1000}}); }, 1400); },
    LoadPhotos: function(){ setTimeout(function(){ SP.photos({list:[{id:1, url:'assets/wallpapers/night.jpg', taken:now - 3600},{id:2, url:'assets/wallpapers/dark.jpg', taken:now - 7200},{id:3, url:'assets/wallpapers/sunset.jpg', taken:now - 86400}]}); }, 400); },
    DeletePhoto: function(id){ SP.photoDeleted({id:id}); },
    PhotoUrl: function(id){ setTimeout(function(){ SP.photoUrl({id:id, url:'assets/wallpapers/dark.jpg'}); }, 300); }
  };
  setTimeout(function(){ SP.airdrop({state:'incoming', id:1, kind:'card', from:'Marco Polo', payload:{name:'Marco Polo', number:'0611223344', url:''}}); }, 6000);
  setTimeout(function(){ SP.call({state:'incoming', number:'0611223344', name:'Marco Polo'}); }, 14000);
}

/* Le clavier reste au jeu (touche « parler », deplacements) sauf quand la page en a
   besoin : un champ de texte a le focus, ou un jeu est ouvert */
function isField(t){ return !!(t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.isContentEditable)); }
/* Rendre le clavier au jeu est DIFFERE puis verifie : un redessin (un SMS qui
   arrive pendant qu'on ecrit) detruit le champ puis le recree, et couper le
   clavier entre les deux le laissait coupe. */
var kbOffT = null;
function wantKeyboard(on){
  if (kbOffT) { clearTimeout(kbOffT); kbOffT = null; }
  if (on) { try { gmod.Keyboard(true); } catch(x){} return; }
  kbOffT = setTimeout(function(){
    kbOffT = null;
    if (SP.needsKeyboard()) return;
    try { gmod.Keyboard(false); } catch(x){}
  }, 250);
}
document.addEventListener('focusin', function(e){ if (isField(e.target)) wantKeyboard(true); });
document.addEventListener('focusout', function(e){ if (isField(e.target) && !(S.app === 'games' && S.sub && S.sub.name === 'g')) wantKeyboard(false); });
/* Le Lua demande apres chaque clic : c'est la securite si l'evenement focus ne remonte pas */
SP.needsKeyboard = function(){ return isField(document.activeElement) || !!(S.app === 'games' && S.sub && S.sub.name === 'g'); };
tick();
try { gmod.Ready(); } catch(e){}
</script>
</body>
</html>]==]

-- Recollage : la page entiere, telle que cl_phone.lua la charge
local tParts = {}
for i = 1, 3 do
    if not isstring(SunsetPhone.HTMLParts[i]) then
        ErrorNoHalt("[SunsetPhone] Morceau " .. i .. " de l'interface manquant : les trois cl_html_*.lua doivent etre uploades\n")
    end
    tParts[i] = SunsetPhone.HTMLParts[i] or ""
end
SunsetPhone.HTML = table.concat(tParts)

