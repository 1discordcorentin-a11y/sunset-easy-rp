-- oink.industries
-- lua source: addons/sunseteasy_boutique_ingame/lua/autorun/client/cl_sunset_boutique_v2_html5.lua
-- Boutique en jeu : morceau 5/5 de la page (généré par faire-addon.js, ne pas modifier à la main)
SunsetBoutiqueV2HTML = SunsetBoutiqueV2HTML or {}
SunsetBoutiqueV2HTML[5] = [==[ing(t.n) : typ); }
  function amMeilleur(w) {
    var n = 0, r = 0;
    amOrdre().forEach(function (typ) { var e = amBonus(w, typ); if (e) { n++; r = Math.max(r, +e.r || 1); } });
    return { n: n, r: r };
  }
  function srvAttente() { return !!(E.srv && E.srv.etat === 'attente'); }
  function srvDe(k) { return E.srv && E.srv.k === k ? E.srv : null; }
  function srvOublier() { if (E.srv && E.srv.etat === 'fini') E.srv = null; E.svConf = null; }
  function srvVisible(S) { return E.vue === 'reroll' && E.amelio === S.k && !E.closing; }
  function srvConf(cle) { return !!E.svConf && E.svConf.k === cle && Date.now() - E.svConf.t < 5000; }
  function srvLancer(k, a, b, av) {
    var a0 = amelioDe(k);
    if (!a0 || !AMS || !a || srvAttente() || tirEnCours() || !amDansPage(a0)) return;
    var prix = amPrix(a0), cle = k + '|' + a + '|' + (b || '');
    if (prix > solde()) { E.tiroir = 'recharge'; E.arg = { besoin: prix - solde() }; return; }
    if (!srvConf(cle)) {
      E.svConf = { k: cle, t: Date.now() };
      setTimeout(function () { if (E.svConf && E.svConf.k === cle && !srvConf(cle)) { E.svConf = null; if (!E.closing && !tirEnCours()) tout(); } }, 5200);
      return;
    }
    E.svConf = null;
    E.srv = { k: k, etat: 'attente', t: Date.now(), a: a, b: b || '', aff: solde() - prix, s0: solde(), av: av || null, vu: false };
    call('AmelioAction', k, a, b || '');
    clearTimeout(srvMin);
    srvMin = setTimeout(function () {
      if (!srvAttente()) return;
      E.srv = null;
      toast('Le serveur ne répond pas. Réessaie dans un instant.', '', true);
      if (!E.closing) tout();
    }, 10000);
  }
  /* Réponse du serveur. L'état à jour arrive juste avant (window.AmelioEtat) ; sinon on l'applique ici. */
  function srvResultat(r, msg) {
    var S = srvAttente() && E.srv.k === r.quoi ? E.srv : null;
    if (!r.ok) {
      if (S) { clearTimeout(srvMin); E.srv = null; }
      toast(msg, '', true);
      if (!E.closing) tout();
      return;
    }
    if (!S) { toast(msg); call('AmelioDemande'); return; }
    clearTimeout(srvMin);
    S.etat = 'fini'; S.tf = Date.now();
    var x = amArme(S.a), y = amArme(S.b);
    if (!S.vu && S.k === 'compteur' && x && (x.k === undefined || x.k === null)) x.k = 0;
    if (!S.vu && S.k === 'echange' && x && y) {
      amOrdre().forEach(function (typ) {
        var ex = amBonus(x, typ), ey = amBonus(y, typ);
        delete x['a_' + typ]; delete y['a_' + typ];
        if (ey) x['a_' + typ] = { v: ey.v, r: ey.r, t: typ === 'chargeur' ? echTexte(typ, ey, x) : ey.t };
        if (ex) y['a_' + typ] = { v: ex.v, r: ex.r, t: typ === 'chargeur' ? echTexte(typ, ex, y) : ex.t };
      });
    }
    if (!E.closing) call('AmelioSon', 'fin');
    /* Fiche quittée entre-temps : le résultat arrive en message */
    if (!srvVisible(S)) { E.srv = null; toast(msg); }
    if (!E.closing) tout();
  }
  /* Liste d'armes à choisir (9 par page). actPg = [action, début de sa valeur] pour changer de page. */
  function svPage(l, x, pg) {
    var pages = Math.ceil(l.length / ARMES_PAGE);
    return pg === null || pg === undefined || pg >= pages || pg < 0 ? Math.floor(Math.max(0, l.indexOf(x)) / ARMES_PAGE) : pg;
  }
  function svArmes(l, sel, pg, act, actPg, sous, bloque) {
    var pages = Math.ceil(l.length / ARMES_PAGE), h = '', d = bloque ? ' disabled' : '';
    l.slice(pg * ARMES_PAGE, (pg + 1) * ARMES_PAGE).forEach(function (x) {
      h += '<button class="rr-arme' + (x === sel ? ' on' : '') + '" data-a="' + act + '" data-v="' + esc(x.c) + '"' + d + '>' + imgArme(x.c, 'pt') +
        '<span class="rr-arme-t"><b>' + esc(x.n) + '</b>' + sous(x) + '</span></button>';
    });
    if (pages > 1) {
      h += '<div class="rr-pg"><button class="btn btn-f btn-sm" data-a="' + actPg[0] + '" data-v="' + actPg[1] + (pg - 1) + '"' + (pg <= 0 || bloque ? ' disabled' : '') + ' title="Armes précédentes">' + ic('fleche') + '</button><span>' + (pg + 1) + ' / ' + pages + '</span>' +
        '<button class="btn btn-f btn-sm" data-a="' + actPg[0] + '" data-v="' + actPg[1] + (pg + 1) + '"' + (pg >= pages - 1 || bloque ? ' disabled' : '') + ' title="Armes suivantes">' + ic('fleche') + '</button></div>';
    }
    return h;
  }
  function svTete(a0, ico, sousPrix) {
    return '<div class="rr-s-tete"><span class="sv-ico">' + ic(ico) + '</span><div class="rr-s-t"><h2>' + esc(a0.nom) + '</h2><p>' + esc(a0.desc || '') + '</p></div>' +
      '<div class="rr-prix"><b>' + sc(amPrix(a0)) + '</b><span>' + sousPrix + '</span></div></div>';
  }
  function svCta(act, txt, prix, sur) {
    return '<button class="rr-cta' + (sur ? ' encore' : ' cm-brille') + '" data-a="' + act + '">' + txt + '<span class="rr-px">' + sc(prix) + '</span></button>';
  }
  function svScene(a0, S, extra) {
    var fini = !!S && S.etat === 'fini', e = fini ? Math.max(0, Date.now() - S.tf) : 0;
    return '<div class="rr-scene sv' + (extra || '') + (S && S.etat === 'attente' ? ' tire' : '') + (fini ? ' fini' : '') + (fini && e < 1500 ? ' neuf sv-neuf' : '') +
      '" style="--r:' + couleur(a0.c) + (fini ? ';--e:-' + e + 'ms' : '') + '">';
  }
  function svManque(prix) { return '<span class="manque">Il te manque ' + sc(prix - solde()) + '.</span>'; }

  /* Fiche du compteur d'éliminations */
  function nbElim(n) { return n > 1 ? 'éliminations' : 'élimination'; }
  function aCompteur(w) { return !!w && w.k !== undefined && w.k !== null; }
  function svChiffres(n, vide) {
    var s = String(Math.max(0, Math.floor(+n || 0))), h = '', z = true, i;
    while (s.length < 4) s = '0' + s;
    for (i = 0; i < s.length; i++) {
      if (s.charAt(i) !== '0' || i === s.length - 1) z = false;
      h += '<i class="' + (z ? 'z' : '') + (i && (s.length - i) % 3 === 0 ? ' m' : '') + '" style="--i:' + i + '">' + s.charAt(i) + '</i>';
    }
    return '<div class="sv-cpt' + (vide ? ' eteint' : '') + '">' + h + '</div>';
  }
  function vCompteur(a0) {
    var h = '<div class="cm am rr" style="--c:' + couleur(a0.c) + '">' + rrRetour();
    if (!AMS || !AMS.charge) return h + '<div class="vide">Chargement de tes armes…</div></div>';
    var l = amArmes();
    if (!l.length) {
      if (!AMS.armesOk) return h + '<div class="vide">Chargement de tes armes…</div></div>';
      return h + '<div class="vide rr-vide"><b>Aucune arme pour l’instant.</b><span>Prends une arme en main, ou achète une arme permanente : elle apparaîtra ici.</span>' +
        btn('btn-p', 'vue', 'armes', 'Voir les armes') + '</div></div>';
    }
    var S = srvDe('compteur'), attente = !!S && S.etat === 'attente', fini = !!S && S.etat === 'fini';
    var w = (S && amArme(S.a)) || amArme(E.amArme) || amArme(AMS.main);
    if (!w || l.indexOf(w) < 0) w = l[0];
    E.amArme = w.c;
    var a = aCompteur(w), n = a ? Math.max(0, Math.floor(+w.k) || 0) : 0, prix = amPrix(a0), cle = 'compteur|' + w.c + '|';

    E.amPg = svPage(l, w, E.amPg);
    h += '<div class="rr-f"><div class="rr-col"><div class="rr-tete"><h3>Tes armes</h3><span>' + l.length + ' ' + pl(l.length, 'possédée') + '</span></div>' +
      svArmes(l, w, E.amPg, 'amArme', ['amPage', ''], function (x) {
        var k = Math.max(0, Math.floor(+x.k) || 0);
        return aCompteur(x) ? '<span style="color:' + couleur(a0.c) + '">' + nf(k) + ' ' + nbElim(k) + '</span>' : '<span>Sans compteur</span>';
      }, attente) + '</div>';

    h += svScene(a0, S) + svTete(a0, 'cible', 'à vie, par arme');
    h += '<div class="rr-plateau"><i class="rr-an a1"></i><i class="rr-an a2"></i><i class="rr-rayons"></i>' + (fini && Date.now() - S.tf < 1500 ? '<i class="rr-flash"></i>' : '') + imgArme(w.c, 'gd') +
      '<div class="rr-gain">' + svChiffres(n, !a) + '<span class="rr-g-r">' + (fini ? 'Compteur installé !' : a ? nbElim(n) + ' avec cette arme' : 'Pas encore de compteur') + '</span></div></div>';
    var note = 'Le compteur reste à vie sur cette arme. Un échange d’améliorations ne le déplace pas.';
    h += '<div class="rr-bas"><div class="rr-act"><small>Arme choisie</small><b>' + esc(w.n) + '</b></div>';
    if (attente) h += '<button class="rr-cta" disabled>Installation…</button>';
    else if (a) {
      h += '<button class="rr-cta fait" disabled>' + ic('check') + 'Compteur installé</button>';
      note = fini ? 'C’est fait ! Il s’affiche au-dessus de tes munitions quand tu as cette arme en main.' : 'Cette arme a déjà son compteur. Choisis-en une autre pour en installer un.';
    } else if (prix > solde()) {
      h += '<button class="rr-cta" data-a="recharger">Recharger mes Suncoins</button>';
      note = svManque(prix);
    } else if (srvConf(cle)) {
      h += svCta('svCompteur', 'Clique encore pour confirmer', prix, true);
      note = 'Installer le compteur sur ' + esc(w.n) + ' pour ' + nf(prix) + ' Suncoins ?';
    } else h += svCta('svCompteur', 'Installer le compteur', prix);
    h += '</div><p class="rr-note">' + note + '</p></div>';

    var top = l.filter(aCompteur).sort(function (x, y) { return (+y.k || 0) - (+x.k || 0); }), tot = 0;
    top.forEach(function (x) { tot += Math.max(0, Math.floor(+x.k) || 0); });
    h += '<div class="rr-col"><div class="rr-tete"><h3>Comment ça marche</h3></div>' +
      '<div class="sv-pt"><i>1</i><div><b>Il compte tes éliminations</b><span>Chaque joueur éliminé avec cette arme ajoute 1 au compteur.</span></div></div>' +
      '<div class="sv-pt"><i>2</i><div><b>Toujours sous tes yeux</b><span>Il s’affiche au-dessus de tes munitions quand tu as l’arme en main.</span>' +
      '<div class="sv-hud"><small>Aperçu en jeu</small><span><b>' + nf(n) + '</b>' + nbElim(n) + '</span><span class="m"><b>30</b>/ 90</span></div></div></div>' +
      '<div class="sv-pt"><i>3</i><div><b>À vie sur ton arme</b><span>Installé une fois, il reste pour toujours. Il ne se remet jamais à zéro.</span></div></div>' +
      '<div class="sv-top"><h4>Tes compteurs<span>' + (top.length ? nf(tot) + ' ' + nbElim(tot) : 'aucun pour l’instant') + '</span></h4>';
    top.slice(0, 4).forEach(function (x) { h += '<p><span>' + esc(x.n) + '</span><b>' + nf(Math.max(0, Math.floor(+x.k) || 0)) + '</b></p>'; });
    if (!top.length) h += '<p class="rien">Installe ton premier compteur pour suivre tes éliminations.</p>';
    return h + '</div></div></div></div>';
  }

  /* Fiche de l'échange : l'arme qui donne à gauche, celle qui reçoit à droite, le avant / après au centre */
  function echTexte(typ, e, w) {
    if (typ !== 'chargeur') return rrCourt(typ, e.t);
    var b = Math.floor(+w.b) || 0;
    return b > 0 ? (b + Math.min(Math.max(0, Math.floor(+e.v) || 0), (AMS && +AMS.chMax) || 40)) + ' balles' : String(e.t || '');
  }
  /* Bonus de l'arme x une fois posés sur l'arme w (le chargeur dépend de celui d'origine de l'arme) : { typ: { t, r } } */
  function echBonus(x, w) {
    var o = {};
    if (x) amOrdre().forEach(function (typ) { var e = amBonus(x, typ); if (e) o[typ] = { t: echTexte(typ, e, w), r: +e.r || 1 }; });
    return o;
  }
  function echCarte(w, role, av, ap, caps) {
    var h = '<div class="ech-a"><span class="ech-role">' + role + '</span>' + imgArme(w.c, 'md') + '<h4>' + esc(w.n) + '</h4><div class="ech-ls">' +
      '<div class="ech-l cap"><span></span><span>' + (ap ? caps[0] : '') + '</span><i></i><b>' + (ap ? caps[1] : caps[0]) + '</b></div>';
    amOrdre().forEach(function (typ) {
      var x = ap ? av[typ] : null, y = ap ? ap[typ] : av[typ];
      h += '<div class="ech-l' + (y ? '' : ' rien') + '"' + (y ? ' style="--k:' + amRar(y.r).c + '"' : '') + '><span>' + esc(amNomType(typ)) + '</span><span class="av">' + (ap ? (x ? esc(x.t) : '—') : '') +
        '</span><i>' + (ap ? ic('fleche') : '') + '</i><b>' + (y ? esc(y.t) : '—') + '</b></div>';
    });
    return h + '</div></div>';
  }
  function vEchange(a0) {
    var h = '<div class="cm am rr" style="--c:' + couleur(a0.c) + '">' + rrRetour();
    if (!AMS || !AMS.charge) return h + '<div class="vide">Chargement de tes améliorations…</div></div>';
    var S = srvDe('echange'), attente = !!S && S.etat === 'attente', fini = !!S && S.etat === 'fini';
    var src = amToutes().filter(function (x) { return x && amMeilleur(x).n > 0; });
    if (!src.length && !S) {
      if (!AMS.armesOk) return h + '<div class="vide">Chargement de tes armes…</div></div>';
      return h + '<div class="vide rr-vide"><b>Aucune arme améliorée pour l’instant.</b><span>Fais d’abord un reroll Chargeur, Canon, Poignée ou Rechargement sur une arme : tu pourras ensuite passer ses améliorations à une autre.</span>' +
        btn('btn-p', 'amelio', '', 'Voir les rerolls') + '</div></div>';
    }
    var A1 = S ? amArme(S.a) : amArme(E.echDe), B = S ? amArme(S.b) : amArme(E.echVers);
    /* Arme sortie de la liste après l'échange (plus possédée et plus de bonus) : son nom suffit */
    if (S && !A1) A1 = { c: S.a, n: (S.av && S.av.na) || S.a };
    if (S && !B) B = { c: S.b, n: (S.av && S.av.nb) || S.b };
    if (!S && (!A1 || src.indexOf(A1) < 0)) A1 = src[0];
    var cib = amArmes().filter(function (x) { return x !== A1 || fini; });
    if (!S && (!B || B === A1 || cib.indexOf(B) < 0)) B = null;
    if (!S) { E.echDe = A1.c; E.echVers = B ? B.c : null; }
    var prix = amPrix(a0), pg = E.svPg || (E.svPg = { de: null, vers: null }), cle = 'echange|' + A1.c + '|' + (B ? B.c : '');
    function sous(x) {
      var m = amMeilleur(x);
      return m.n ? '<span style="color:' + amRar(m.r).c + '">' + m.n + ' ' + pl(m.n, 'amélioration') + ' · ' + esc(amRar(m.r).n) + '</span>' : '<span>Pas encore améliorée</span>';
    }

    pg.de = svPage(src, fini ? null : A1, pg.de);
    h += '<div class="rr-f ech"><div class="rr-col"><div class="rr-tete"><h3>1. L’arme qui donne</h3><span>' + src.length + ' ' + pl(src.length, 'améliorée') + '</span></div>' +
      (src.length ? svArmes(src, fini ? null : A1, pg.de, 'echDe', ['echPage', 'de|'], sous, attente) : '<div class="vide">Plus aucune arme améliorée.</div>') + '</div>';

    h += svScene(a0, S, ' ech') + svTete(a0, 'echange', 'l’échange') + '<div class="rr-plateau ech-pl">' + (fini && Date.now() - S.tf < 1500 ? '<i class="rr-flash"></i>' : '');
    var caps = fini ? ['Avant', 'Maintenant'] : B ? ['Aujourd’hui', 'Après'] : ['Aujourd’hui'];
    if (fini) {
      h += echCarte(A1, 'Elle a donné', S.av ? S.av.a : {}, echBonus(A1, A1), caps) + '<span class="ech-x ok">' + ic('check') + '</span>' +
        (B ? echCarte(B, 'Elle a reçu', S.av ? S.av.b : {}, echBonus(B, B), caps) : '');
    } else {
      h += echCarte(A1, 'Elle donne', echBonus(A1, A1), B ? echBonus(B, A1) : null, caps) + '<span class="ech-x">' + ic('echange') + '</span>';
      h += B ? echCarte(B, 'Elle reçoit', echBonus(B, B), echBonus(A1, B), caps) :
        '<div class="ech-a vide"><span class="ech-role">Elle reçoit</span>' + ic('arme') + '<b>Choisis l’arme qui reçoit</b><span>' + (cib.length ? 'Dans la liste de droite.' : 'Il te faut une deuxième arme.') + '</span></div>';
    }
    h += '</div><div class="rr-bas"><div class="rr-act"><small>' + (fini ? 'Échange fait' : 'Ton échange') + '</small><b>' + esc(A1.n) + (B ? ' ⇄ ' + esc(B.n) : '') + '</b></div>';
    var note = 'Les améliorations des deux armes sont échangées. Le compteur d’éliminations reste sur son arme.';
    if (attente) h += '<button class="rr-cta" disabled>Échange en cours…</button>';
    else if (fini) {
      h += '<button class="rr-cta fait" data-a="amGarder">' + ic('check') + 'Échange fait</button>';
      note = 'C’est fait ! Les améliorations sont déjà actives sur tes armes.';
    } else if (!B) h += '<button class="rr-cta" disabled>Choisis l’arme qui reçoit</button>';
    else if (prix > solde()) {
      h += '<button class="rr-cta" data-a="recharger">Recharger mes Suncoins</button>';
      note = svManque(prix);
    } else if (srvConf(cle)) {
      h += svCta('echLancer', 'Clique encore pour confirmer', prix, true);
      note = 'Échanger les améliorations de ' + esc(A1.n) + ' et de ' + esc(B.n) + ' pour ' + nf(prix) + ' Suncoins ?';
    } else h += svCta('echLancer', 'Échanger', prix);
    h += '</div><p class="rr-note">' + note + '</p></div>';

    pg.vers = svPage(cib, fini ? null : B, pg.vers);
    h += '<div class="rr-col"><div class="rr-tete"><h3>2. L’arme qui reçoit</h3><span>' + cib.length + ' ' + pl(cib.length, 'possédée') + '</span></div>' +
      (cib.length ? svArmes(cib, fini ? null : B, pg.vers, 'echVers', ['echPage', 'vers|'], sous, attente) :
        '<div class="vide">' + (AMS.armesOk ? 'Aucune autre arme : il t’en faut une deuxième pour recevoir les améliorations.' : 'Chargement de tes armes…') + '</div>') + '</div>';
    return h + '</div></div>';
  }
  function echLancer() {
    var A1 = amArme(E.echDe), B = amArme(E.echVers);
    if (!A1 || !B || A1 === B || !amMeilleur(A1).n || B.h) return;
    srvLancer('echange', A1.c, B.c, { a: echBonus(A1, A1), b: echBonus(B, B), na: A1.n, nb: B.n });
  }
  /* ---------- Légendaire au choix : les points de reroll ----------
     Chaque reroll d'arme payé en Suncoins = 1 point (compté par le serveur dans le journal des rerolls, rétroactif).
     Avec AMS.seuil points, le joueur choisit l'arme et l'amélioration : elle passe Légendaire, avec une valeur tirée par
     le serveur dans le palier Légendaire. Deuxième clic pour confirmer. Rien d'autre n'est décidé ici.
     E.chx = { typ, etat: null | attente | fini, t, conf: { k, t }, cls, r: { texte, valeur }, tf } */
  function amPoints() { return AMS ? Math.max(0, Math.floor(+AMS.points || 0)) : 0; }
  function amSeuil() { return AMS && +AMS.seuil > 0 ? Math.floor(+AMS.seuil) : 100; }
  function amLeg() { return AMS && +AMS.leg ? Math.floor(+AMS.leg) : 5; }
  function chxEtat() { if (!E.chx) E.chx = { typ: 'chargeur', etat: null, t: 0, conf: null, cls: '', r: null, tf: 0 }; return E.chx; }
  function chxAttente() { var X = E.chx; return !!X && X.etat === 'attente' && Date.now() - X.t < 15000; }
  function chxConf() { var X = E.chx; return X && X.conf && Date.now() - X.conf.t < 5000 ? X.conf.k : ''; }
  function chxOublier() { var X = E.chx; if (!X) return; if (X.etat === 'fini') { X.etat = null; X.r = null; } X.conf = null; }
  function chxLancer() {
    var X = chxEtat(), w = amArme(E.amArme);
    if (!AMS || !w || w.h || chxAttente() || X.etat === 'fini' || amPoints() < amSeuil()) return;
    var cur = amBonus(w, X.typ), cle = w.c + '|' + X.typ;
    if (cur && +cur.r >= amLeg()) return;
    if (chxConf() !== cle) {
      X.conf = { k: cle, t: Date.now() };
      setTimeout(function () { var Y = E.chx; if (Y && Y.conf && !chxConf()) { Y.conf = null; if (!E.closing && E.amelio === 'choix') tout(); } }, 5200);
      return;
    }
    X.conf = null; X.etat = 'attente'; X.t = Date.now(); X.cls = w.c;
    call('AmelioAction', 'choix', X.typ, w.c);
    setTimeout(function () {
      var Y = E.chx;
      if (Y && Y.etat === 'attente' && Date.now() - Y.t >= 15000) { Y.etat = null; toast('Le serveur ne répond pas : réessaie dans un instant.', '', true); if (!E.closing) tout(); }
    }, 15100);
  }
  function chxResultat(r, msg) {
    var X = chxEtat();
    if (!r.ok) { X.etat = null; toast(msg, '', true); call('AmelioDemande'); if (!E.closing) tout(); return; }
    X.etat = 'fini'; X.tf = Date.now(); X.cls = String(r.classe || X.cls); X.typ = String(r.typ || X.typ);
    X.r = { texte: String(r.texte || ''), valeur: +r.valeur || 0 };
    call('AmelioSon', 'rare');
    if (E.vue === 'reroll' && E.amelio === 'choix') { if (!E.closing) tout(); }
    else toast('Ton ' + esc(amRar(amLeg()).n) + ' au choix : ' + esc(X.r.texte));
  }
  /* Encadré de la page Reroll : la jauge des points */
  function vPoints() {
    if (!AMS || AMS.seuil === undefined) return '';
    var p = amPoints(), s = amSeuil(), n = Math.floor(p / s), L = amRar(amLeg());
    var pct = n ? 100 : Math.min(100, Math.round(100 * p / s));
    return '<div class="pts' + (n ? ' pret' : '') + '" style="--k:' + L.c + '"><span class="pts-ico">' + ic('reroll') + '</span>' +
      '<div class="pts-t"><b>' + esc(L.n) + ' au choix</b><span>Chaque reroll d’arme payé te donne 1 point. À ' + s + ' points, tu choisis l’arme et l’amélioration : elle passe ' + esc(L.n) + '.</span>' +
      '<span class="pts-barre"><i style="width:' + pct + '%"></i></span></div>' +
      '<div class="pts-n"><b>' + (n ? n + ' à prendre' : p + ' / ' + s) + '</b><small>' + (n ? p + ' points' : 'points') + '</small></div>' +
      (n ? btn('btn-p', 'amelio', 'choix', 'Choisir mon ' + esc(L.n)) : btn('btn-f', 'amelio', 'choix', 'Voir')) + '</div>';
  }
  /* Derniers gros tirages (Épique et mieux) : nom RP, avatar Steam, ce qui est sorti */
  function ilYa(t) {
    var s = Math.max(0, Date.now() / 1000 - (+t || 0)), n;
    if (s < 60) return 'à l’instant';
    if (s < 3600) return 'il y a ' + Math.floor(s / 60) + ' min';
    if (s < 86400) return 'il y a ' + Math.floor(s / 3600) + ' h';
    n = Math.floor(s / 86400);
    return 'il y a ' + n + ' ' + pl(n, 'jour');
  }
  function vGains() {
    if (!AMS || AMS.gains === undefined) return '';
    var l = amListe(AMS.gains), h = '<div class="cm-sec"><h3 class="cm-titre">' + ic('annonce') + 'Derniers gros tirages</h3>';
    if (!l.length) return h + '<div class="vide">Aucun gros tirage pour l’instant : le prochain s’affichera ici.</div></div>';
    h += '<div class="gn">';
    l.forEach(function (g) {
      if (!g) return;
      var R = amRar(+g.r || 1), nom = String(g.n || '') || 'Un joueur';
      h += '<div class="gn-l" style="--k:' + R.c + '"><span class="gn-av"><b>' + esc(nom.charAt(0).toUpperCase()) + '</b>' +
        (g.av ? '<img src="' + esc(g.av) + '" alt="" draggable="false" onerror="this.parentNode.removeChild(this)">' : '') + '</span>' +
        '<span class="gn-t"><b>' + esc(nom) + '</b><span>' + esc(g.x || '') + (g.a ? ' · ' + esc(g.a) : '') + '</span></span>' +
        '<span class="gn-r"><b>' + esc(R.n) + '</b><small>' + esc(ilYa(g.t)) + (g.ch ? ' · au choix' : '') + '</small></span></div>';
    });
    return h + '</div></div>';
  }
  /* La fiche : tes armes à gauche, la scène au centre, les 4 améliorations à droite */
  function vChoix() {
    var L = amRar(amLeg()), h = '<div class="cm am rr chx" style="--c:' + L.c + '">' + rrRetour();
    if (!AMS || !AMS.charge) return h + '<div class="vide">Chargement de tes améliorations…</div></div>';
    var l = amArmes();
    if (!l.length) {
      if (!AMS.armesOk) return h + '<div class="vide">Chargement de tes armes…</div></div>';
      return h + '<div class="vide rr-vide"><b>Aucune arme à améliorer pour l’instant.</b><span>Prends une arme en main, ou achète une arme permanente : elle apparaîtra ici.</span>' +
        btn('btn-p', 'vue', 'armes', 'Voir les armes') + '</div></div>';
    }
    var X = chxEtat(), ordre = amListe(AMS.ordre), leg = amLeg(), p = amPoints(), s = amSeuil();
    if (ordre.indexOf(X.typ) < 0) X.typ = ordre[0] || 'chargeur';
    var fini = X.etat === 'fini' && !!X.r, att = chxAttente();
    var w = (fini && amArme(X.cls)) || amArme(E.amArme) || amArme(AMS.main) || l[0];
    if (w.h) w = l[0];
    E.amArme = w.c;
    var typ = X.typ, cur = amBonus(w, typ), deja = !fini && !!cur && +cur.r >= leg, nomT = TYPES_COURT[typ] || typ;

    /* Tes armes */
    var pages = Math.ceil(l.length / ARMES_PAGE);
    if (E.amPg === null || E.amPg >= pages) E.amPg = Math.floor(Math.max(0, l.indexOf(w)) / ARMES_PAGE);
    h += '<div class="rr-f"><div class="rr-col"><div class="rr-tete"><h3>Tes armes</h3><span>' + l.length + ' ' + pl(l.length, 'possédée') + '</span></div>';
    l.slice(E.amPg * ARMES_PAGE, (E.amPg + 1) * ARMES_PAGE).forEach(function (x) {
      var e = amBonus(x, typ), r = e ? amRar(+e.r || 1) : null;
      h += '<button class="rr-arme' + (x === w ? ' on' : '') + '" data-a="chxArme" data-v="' + esc(x.c) + '"' + (att ? ' disabled' : '') + '>' + imgArme(x.c, 'pt') +
        '<span class="rr-arme-t"><b>' + esc(x.n) + '</b>' + (e ? '<span style="color:' + r.c + '">' + esc(rrCourt(typ, e.t)) + ' · ' + esc(r.n) + '</span>' : '<span>Pas encore amélioré</span>') + '</span></button>';
    });
    if (pages > 1) {
      h += '<div class="rr-pg"><button class="btn btn-f btn-sm" data-a="amPage" data-v="' + (E.amPg - 1) + '"' + (E.amPg <= 0 || att ? ' disabled' : '') + ' title="Armes précédentes">' + ic('fleche') + '</button><span>' + (E.amPg + 1) + ' / ' + pages + '</span>' +
        '<button class="btn btn-f btn-sm" data-a="amPage" data-v="' + (E.amPg + 1) + '"' + (E.amPg >= pages - 1 || att ? ' disabled' : '') + ' title="Armes suivantes">' + ic('fleche') + '</button></div>';
    }
    h += '</div>';

    /* La scène */
    var neuf = fini && Date.now() - X.tf < 1500;
    h += '<div class="rr-scene' + (att ? ' tire' : '') + (fini ? ' fini grand' : '') + (neuf ? ' neuf' : '') + '" style="--r:' + L.c + '">';
    h += '<div class="rr-s-tete">' + rrArt(typ) + '<div class="rr-s-t"><h2>' + esc(L.n) + ' au choix</h2><p>Choisis l’arme et l’amélioration : elle passe ' + esc(L.n) +
      ', avec une valeur au hasard dans le palier ' + esc(L.n) + '.</p></div><div class="rr-prix"><b>' + p + ' / ' + s + '</b><span>points de reroll</span></div></div>';
    h += '<div class="rr-plateau"><i class="rr-an a1"></i><i class="rr-an a2"></i><i class="rr-rayons"></i>' + (neuf ? '<i class="rr-flash"></i>' + rrEclats() : '') + imgArme(w.c, 'gd');
    if (fini) h += '<div class="rr-gain"><span class="rr-g-r">' + esc(nomT) + ' ' + esc(L.n) + '</span><b class="rr-g-v">' + esc(X.r.texte) + '</b><span class="rr-g-a">' + ic('annonce') + 'Annoncé à tout le serveur !</span></div>';
    else h += '<div class="rr-gain"><span class="rr-g-r">' + esc(nomT) + ' ' + esc(L.n) + '</span><b class="rr-g-v">' + esc(amPaliers(w, typ)[leg - 1] || '') + '</b></div>';
    h += '</div><div class="rr-bas">';
    var note = 'Chaque reroll d’arme payé en Suncoins te donne 1 point. Les rerolls gratuits et Couleurs ne comptent pas.';
    h += '<div class="rr-act"><small>' + esc(nomT) + ' actuel' + (cur ? '<span class="rr-chip" style="--k:' + amRar(+cur.r || 1).c + '">' + esc(amRar(+cur.r || 1).n) + '</span>' : '') + '</small><b>' + (cur ? esc(cur.t) : 'Pas encore amélioré') + '</b></div>';
    if (fini) h += '<button class="rr-cta fait" data-a="chxOk">' + ic('check') + 'C’est à toi !</button>';
    else if (att) h += '<button class="rr-cta" disabled>Envoi…</button>';
    else if (p < s) { h += '<button class="rr-cta" disabled>Encore ' + (s - p) + ' ' + pl(s - p, 'point') + '</button>'; }
    else if (deja) { h += '<button class="rr-cta" disabled>Déjà ' + esc(amRar(+cur.r).n) + '</button>'; note = 'Cette amélioration est déjà ' + esc(amRar(+cur.r).n) + ' : choisis-en une autre à droite.'; }
    else if (chxConf() === w.c + '|' + typ) {
      h += '<button class="rr-cta cm-brille conf" data-a="chxLancer">Confirmer : ' + esc(nomT) + ' sur ' + esc(w.n) + ' ?</button>';
      note = '<span class="manque">' + s + ' points seront utilisés' + (cur ? ', et ton bonus actuel sera remplacé' : '') + '. Clique encore pour confirmer.</span>';
    } else h += '<button class="rr-cta cm-brille" data-a="chxLancer">Prendre mon ' + esc(L.n) + '<span class="rr-px">' + s + ' points</span></button>';
    h += '</div><p class="rr-note">' + note + '</p></div>';

    /* Les 4 améliorations */
    h += '<div class="rr-col"><div class="rr-tete"><h3>Choisis l’amélioration</h3></div>';
    ordre.forEach(function (t) {
      var e = amBonus(w, t), R = e ? amRar(+e.r || 1) : null, pv = rrVal(amPaliers(w, t)[leg - 1] || ''), on = t === typ, bl = !!e && +e.r >= leg;
      h += '<button class="rr-p chx-t' + (on ? ' on' : '') + (bl ? ' bloque' : '') + '" data-a="chxType" data-v="' + esc(t) + '" style="--k:' + (on ? L.c : R ? R.c : '#c9d4ef') + '"' + (att ? ' disabled' : '') + '><i></i>' +
        '<span class="rr-p-n"><b>' + esc(TYPES_COURT[t] || t) + '</b><small>' + (e ? 'Actuel : ' + esc(rrCourt(t, e.t)) + ' · ' + esc(R.n) : 'Pas encore amélioré') + '</small></span>' +
        '<span class="rr-p-v">' + (bl ? 'Déjà ' + esc(R.n) : esc(pv[0]) + (pv[1] ? '<small>' + esc(pv[1]) + '</small>' : '')) + '</span></button>';
    });
    return h + '</div></div></div>';
  }
  function vReroll() {
    if (E.amelio === 'choix') return vChoix();
    var a0 = E.amelio ? amelioDe(E.amelio) : null;
    if (a0) {
      if (amDansPage(a0)) {
        var id0 = String(a0.id);
        return id0 === 'couleurs' ? vRerollCouleurs(a0) : id0 === 'compteur' ? vCompteur(a0) : id0 === 'echange' ? vEchange(a0) : vRerollArme(a0);
      }
      return '<div class="cm am">' + rrRetour() +
        '<div class="am-zone">' + (GM ? '' : '<span>' + esc(a0.nom) + ' : disponible en jeu.</span>') + '</div></div>';
    }
    E.amelio = null;
    var l = amelios(), rr = l.filter(function (a) { return a.caisse; }), sv = l.filter(function (a) { return !a.caisse; });
    var h = '<div class="cm">', g = amGratuits();
    if (!l.length) return h + '<div class="vide">Les rerolls arrivent bientôt !</div></div>';
    if (!AMS && GM && !E.amDemande) { E.amDemande = true; setTimeout(function () { call('AmelioDemande'); }, 0); }
    if (g) h += '<div class="bandeau ok">' + ic('reroll') + '<span>Tu as <b>' + grTxt(g) + '</b> : choisis le reroll que tu veux, il ne te coûtera rien.</span></div>';
    if (rr.length) h += '<div class="cm-sec"><h3 class="cm-titre">' + ic('reroll') + 'Reroll</h3><div class="cm-liste">' + rr.map(carteReroll).join('') + '</div></div>';
    h += '<div class="etapes"><div class="etape"><i>1</i><div><b>Choisis ton arme</b><span>Chaque arme a ses propres améliorations. Les couleurs valent pour toutes tes armes.</span></div></div>' +
      '<div class="etape"><i>2</i><div><b>Lance le reroll</b><span>Une rareté au hasard, de Commun à Mythique. La fiche montre ce que donne chacune.</span></div></div>' +
      '<div class="etape"><i>3</i><div><b>Relance si tu veux mieux</b><span>Le nouveau résultat remplace l’ancien, même s’il est moins bon.</span></div></div></div>';
    h += vPoints();
    if (sv.length) h += '<div class="cm-sec"><h3 class="cm-titre">' + ic('arme') + 'Pour tes armes</h3><div class="am-servs">' + sv.map(carteService).join('') + '</div></div>';
    h += vGains();
    if (AMS && AMS.admin) h += vAdmin();
    return h + '</div>';
  }
  /* ---------- Caisse Couteaux CS (addon sunseteasy_caisse_couteaux, 12/12/2026) ----------
     Carte en tête de la liste des caisses mystère, fiche en vitrine (couteaux rangés par rareté), roulette en HTML.
     DATA.couteaux = SunsetCouteaux.InfosMenu() : nom, prix, img (dossier des images), annonce (rareté annoncée),
     duree (roulette, s), raretes [{ n, c }] (1 = Commun ... 6 = Mythique), liste [{ c classe, f couteau, s skin, r rareté }].
     Couteaux du joueur = ses armes perm. (DATA.weapons). Le serveur paie, tire et donne ; la page affiche seulement.
     Aucune chance ici : elles restent dans sv_config.lua. */
  var CS_TUILE = 13.6, CS_GAGNE = 38, CS_NB = 46, CS_DEPART = -54.4, csMinuteur = null;
  function csInfo() { var k = DATA.couteaux; return k && k.liste && k.liste.length ? k : null; }
  function csImg(c) { var k = csInfo(); return k ? String(k.img || '') + String(c).replace(/^csgo_/, '') + '.webp' : ''; }
  function csDef(c) { var k = csInfo(), i; if (!k) return null; for (i = 0; i < k.liste.length; i++) if (k.liste[i].c === c) return k.liste[i]; return null; }
  function csRar(r) { var k = csInfo(), x = k && k.raretes && k.raretes[r - 1]; return x ? { n: String(x.n || ''), c: couleur(x.c) } : { n: '', c: '#c9d4ef' }; }
  function csMiens() { var m = {}; (DATA.weapons || []).forEach(function (w) { if (w && w['class']) m[w['class']] = 1; }); return m; }
  function csRestants() { var k = csInfo(), m = csMiens(); return k ? k.liste.filter(function (x) { return !m[x.c]; }) : []; }
  function csPrix() { var k = csInfo(); return k ? Math.max(0, Math.floor(+k.prix || 0)) : 0; }
  function csAnnonce(r) { var k = csInfo(); return !!k && r >= (+k.annonce || 99); }
  function csImgTag(c, cl) { return '<img' + (cl ? ' class="' + cl + '"' : '') + ' src="' + esc(csImg(c)) + '" alt="" draggable="false">'; }
  function csEventail() { return '<span class="cc-evt">' + csImgTag('csgo_butterfly_marblefade', 'g') + csImgTag('csgo_m9_lore', 'd') + csImgTag('csgo_karambit_fade', 'm') + '</span>'; }
  function carteCS() {
    var k = csInfo(), t = k.liste.length, n = DATA.weaponsLoaded ? t - csRestants().length : 0;
    return '<button class="cmh" data-a="caisseCS" style="--c:#ff4d6d"><span class="cmh-vis">' + csEventail() +
      (n ? '<span class="badge ok">' + n + ' / ' + t + '</span>' : '<span class="badge">Nouveau</span>') + '<span class="cmh-sd">' + ic('avantage') + 'Zéro doublon</span>' +
      '</span><span class="cmh-nom">' + esc(k.nom || 'Caisse Couteaux CS') + '</span><span class="cmh-prix">' + sc(csPrix()) + '</span></button>';
  }
  /* Encart « Zéro doublon garanti » : rassure l'acheteur (le serveur ne tire que parmi les couteaux qu'il n'a pas) */
  function csGarantie(charge, n, reste) {
    var txt = charge && n && reste ? 'Tu ne peux tomber que sur un des <strong>' + reste + ' ' + pl(reste, 'couteau', 'couteaux') + '</strong> qu’il te manque. Les ' + n + ' que tu as déjà ne peuvent plus sortir.'
      : 'Chaque caisse te donne un couteau que tu n’as pas encore. Une fois gagné, il ne peut plus jamais sortir pour toi.';
    return '<div class="cc-garantie">' + ic('avantage') + '<div><b>Zéro doublon garanti</b><span>' + txt + '</span></div></div>';
  }
  function csTuile(x, a) {
    return '<div class="cc-k' + (a ? ' a' : '') + '" style="--c:' + csRar(x.r).c + '"><div class="cc-kv">' + csImgTag(x.c) + '</div>' +
      (a ? '<span class="badge ok">' + ic('check') + 'À toi</span>' : '') + '<div class="cc-kn"><b>' + esc(x.f) + '</b><span>' + esc(x.s) + '</span></div></div>';
  }
  function vCaisseCS() {
    var k = csInfo(), m = csMiens(), t = k.liste.length, rest = csRestants(), n = t - rest.length, px = csPrix(), charge = !!DATA.weaponsLoaded;
    var nr = (k.raretes || []).length, r, l, mm, R;
    function deRarete(x) { return x.r === r; }
    function aMoi(x) { return m[x.c]; }
    var h = '<div class="cm"><button class="btn btn-f cm-retour" data-a="caisse" data-v="">' + ic('fleche') + 'Retour aux caisses</button><div class="cm-fiche" style="--c:#ff4d6d">';
    h += '<div class="cm-grand"><span class="cm-rayons"></span>' + csEventail() + '</div>';
    h += '<div class="cm-info"><div class="sur">Caisse de couteaux</div><h2>' + esc(k.nom || 'Caisse Couteaux CS') + '</h2>' +
      '<p>Un couteau de CS:GO au hasard, à toi pour toujours.</p>';
    if (!charge || rest.length) h += csGarantie(charge, n, rest.length);
    if (charge) h += '<div class="cc-coll"><span>Ta collection</span><b>' + n + ' / ' + t + '</b><span class="cc-prog"><i style="width:' + (n / t * 100).toFixed(1) + '%"></i></span></div>';
    h += '<div class="cc-rars">';
    for (r = nr; r >= 1; r--) {
      l = k.liste.filter(deRarete);
      if (!l.length) continue;
      R = csRar(r);
      h += '<span style="--c:' + R.c + '"><i></i>' + esc(R.n) + (charge ? ' <em>' + l.filter(aMoi).length + '/' + l.length + '</em>' : '') + '</span>';
    }
    h += '</div><div class="cm-cta cc-cta">';
    if (!charge) h += '<div class="cc-charge">Chargement de ta collection…</div>';
    else if (!rest.length) h += '<div class="cc-fini">' + ic('check') + 'Collection complète : tu as les ' + t + ' couteaux !</div>';
    else if (px > solde()) h += btn('btn-p btn-lg', 'rechargerCS', null, 'Recharger mes Suncoins') + '<div class="manque">Il te manque ' + sc(px - solde()) + ' pour ouvrir la caisse.</div>';
    else h += btn('btn-p btn-lg cm-ouvrir cm-brille', 'ouvrirCS', null, ic('caisse') + 'Ouvrir la caisse<span class="cm-px">' + sc(px) + '</span>');
    h += '</div><div class="cm-note">' + ic('check') + (charge && !rest.length ? 'Tous tes couteaux sont dans Mon inventaire › Armes perm.' : 'Le couteau va dans tes armes perm. Un seul couteau sorti à la fois.') + '</div></div></div>';
    h += '<div class="sec"><div class="sec-tete"><h3>Contenu de la caisse</h3><span>' + t + ' couteaux · du plus rare au plus courant' + (charge && n && rest.length ? ' · les couteaux grisés sont à toi : ils ne peuvent plus sortir' : '') + '</span></div>';
    for (r = nr; r >= 1; r--) {
      l = k.liste.filter(deRarete);
      if (!l.length) continue;
      mm = charge ? l.filter(aMoi).length : 0;
      R = csRar(r);
      h += '<div class="cc-gr" style="--c:' + R.c + '"><div class="cc-grt"><i></i><b>' + esc(R.n) + '</b><span>' + l.length + ' ' + pl(l.length, 'couteau', 'couteaux') + (mm ? ' · ' + mm + ' à toi' : '') + '</span>' +
        (csAnnonce(r) ? '<em>' + ic('annonce') + 'Annoncé à tout le serveur</em>' : '') + '</div><div class="cc-gri">' +
        l.map(function (x) { return csTuile(x, charge && m[x.c]); }).join('') + '</div></div>';
    }
    return h + '</div></div>';
  }
  /* Ouverture : E.cs = { etat (achat, roule, fini, erreur), pool (classes encore à gagner), gagne { c, r }, bande, decal, sorti, msg } */
  function csFermer() { if (csMinuteur) { clearTimeout(csMinuteur); csMinuteur = null; } E.cs = null; }
  function csDuree() { var k = csInfo(); return Math.max(2, Math.min(10, +(k && k.duree) || 6)) - 0.4; }
  function csOuvrir() {
    var k = csInfo(), rest = csRestants(), px = csPrix(), o;
    if (!k || (E.cs && (E.cs.etat === 'achat' || E.cs.etat === 'roule'))) return;
    if (!DATA.weaponsLoaded || !rest.length) return;
    if (px > solde()) { csFermer(); E.tiroir = 'recharge'; E.arg = { besoin: px - solde() }; return; }
    fermerCarte();
    csFermer();
    o = E.cs = { etat: 'achat', pool: rest.map(function (x) { return x.c; }) };
    // Pas de réponse du serveur : on ne laisse pas la fenêtre bloquée
    csMinuteur = setTimeout(function () {
      if (E.cs !== o || o.etat !== 'achat') return;
      o.etat = 'erreur';
      o.msg = 'Le serveur ne répond pas. Si tes Suncoins ont été retirés, ton couteau est dans tes armes perm.';
      call('RequestWeapons');
      if (!E.closing) tout();
    }, 15000);
    if (GM) {
      if (typeof window.gmod.CouteauxOuvrir === 'function') call('CouteauxOuvrir');
      else { o.etat = 'erreur'; o.msg = 'La caisse n’est pas encore disponible sur ce serveur.'; }
      return;
    }
    // Hors du jeu (aperçu) : un faux tirage
    setTimeout(function () { var x = rest[Math.floor(Math.random() * rest.length)]; if (E.cs === o) window.CouteauxResultat({ ok: true, classe: x.c, rarete: x.r }); }, 600);
  }
  window.CouteauxResultat = function (r) {
    if (!r || typeof r !== 'object') return;
    var o = E.cs, d = r.ok ? csDef(String(r.classe || '')) : null, b = [], i, pool;
    if (!o || o.etat !== 'achat') {
      // réponse arrivée après la fermeture de la fenêtre : le couteau est quand même à lui
      if (r.ok && d) toast('Tu as gagné ' + esc(d.f + ' | ' + d.s) + ' : il est dans tes armes perm.');
      return;
    }
    if (!r.ok || !d) {
      if (csMinuteur) { clearTimeout(csMinuteur); csMinuteur = null; }
      o.etat = 'erreur';
      o.msg = String(r.message || 'L’ouverture n’a pas pu se faire. Réessaie dans un instant.');
      if (!E.closing) tout();
      return;
    }
    pool = o.pool && o.pool.length ? o.pool : [d.c];
    for (i = 0; i < CS_NB; i++) b.push(i === CS_GAGNE ? d.c : pool[Math.floor(Math.random() * pool.length)]);
    o.gagne = { c: d.c, r: Math.max(1, Math.floor(+r.rarete) || d.r) };
    o.bande = b;
    o.decal = (Math.random() * 0.7 - 0.35) * 13;
    o.etat = 'roule';
    if (csMinuteur) clearTimeout(csMinuteur);
    if (!E.closing) tout();
    csTics(o);
    csMinuteur = setTimeout(function () { if (E.cs === o && o.etat === 'roule') csFini(o); }, csDuree() * 1000 + 150);
  };
  function csFini(o) {
    if (csMinuteur) { clearTimeout(csMinuteur); csMinuteur = null; }
    o.etat = 'fini';
    call('CouteauxSon', csAnnonce(o.gagne.r) ? 'rare' : 'fin');
    if (!E.closing) tout();
  }
  // Un petit « tic » à chaque couteau qui passe sous le trait
  function csTics(o) {
    var dern = null, tDern = 0, remPx = parseFloat(window.getComputedStyle(document.documentElement).fontSize) || 16;
    function pas() {
      if (E.cs !== o || o.etat !== 'roule') return;
      var b = document.querySelector('#modale .cc-bande'), tr, mm, x, idx, now;
      if (b) {
        tr = window.getComputedStyle(b).transform;
        mm = tr && tr.match(/matrix\(([^)]+)\)/);
        x = mm ? parseFloat(mm[1].split(',')[4]) || 0 : 0;
        idx = Math.floor(-x / remPx / CS_TUILE);
        now = Date.now();
        if (idx !== dern && now - tDern > 45) { if (dern !== null) call('CouteauxSon', 'tic'); dern = idx; tDern = now; }
      }
      raf(pas);
    }
    raf(pas);
  }
  function mOuvCS() {
    var o = E.cs, k = csInfo();
    if (!o || !k) { E.cs = null; return ''; }
    var titre = { achat: 'Ouverture…', roule: 'Bonne chance !', fini: 'Tu as gagné !', erreur: 'Ouverture impossible' }[o.etat] || '';
    var c = o.gagne ? csRar(o.gagne.r).c : '#ff4d6d', x;
    var h = '<div class="modale-fond cm-ouv" data-a="rien" style="--c:' + c + '"><div class="cm-ouv-b n1 cc-ouv"><div class="cm-ouv-t"><div><div class="sur">' + esc(k.nom || 'Caisse Couteaux CS') + '</div><h3>' + titre + '</h3></div>';
    if (o.etat === 'roule') h += btn('btn-f btn-sm', 'passerCS', null, 'Passer l’animation');
    else if (o.etat === 'fini' || o.etat === 'erreur') h += '<button class="modale-x" data-a="fermerCS" title="Fermer">' + ic('x') + '</button>';
    h += '</div>';
    if (o.etat === 'fini') return h + csGain(o, k) + '</div></div>';
    h += '<div class="cm-roues"><div class="roue demo' + (o.etat === 'roule' ? '' : ' attente') + '"><i class="fl h"></i><i class="fl b"></i><div class="roue-c">';
    if (o.etat === 'roule') {
      x = -(CS_GAGNE * CS_TUILE + 6.5 + o.decal);
      h += '<div class="cc-bande" style="--x0:' + CS_DEPART + 'rem;--x:' + x.toFixed(2) + 'rem;animation-duration:' + csDuree().toFixed(2) + 's">';
      o.bande.forEach(function (cl) {
        var d = csDef(cl) || { f: '', s: '', r: 1 };
        h += '<div class="cc-rt" style="--c:' + csRar(d.r).c + '">' + csImgTag(cl) + '<b>' + esc(d.f) + '</b><span>' + esc(d.s) + '</span></div>';
      });
      h += '</div>';
    }
    h += '</div></div></div><div class="cm-ouv-p">';
    if (o.etat === 'erreur') h += '<p class="cm-err">' + esc(o.msg) + '</p>' + btn('btn-f', 'fermerCS', null, 'Fermer');
    else {
      h += '<p class="cm-attente">' + (o.etat === 'roule' ? 'La roulette tourne…' : 'Un instant…') + '</p>';
      if (o.pool) h += '<div class="cc-info-r">' + ic('avantage') + '<b>Zéro doublon :</b> seuls les ' + o.pool.length + ' ' + pl(o.pool.length, 'couteau', 'couteaux') + ' que tu n’as pas encore ' + (o.pool.length > 1 ? 'passent' : 'passe') + ' dans la roulette.</div>';
    }
    return h + '</div></div></div>';
  }
  function csGain(o, k) {
    var d = csDef(o.gagne.c) || { f: o.gagne.c, s: '' }, R = csRar(o.gagne.r), t = k.liste.length, px = csPrix();
    var autres = csRestants().filter(function (x) { return x.c !== o.gagne.c; }).length, n = t - autres;
    var h = '<div class="cc-res" style="--c:' + R.c + '"><div class="cc-res-v"><span class="cm-rayons"></span>' + csImgTag(o.gagne.c) + '</div>' +
      '<div class="cc-res-i"><div class="sur">Nouveau couteau</div><h2>' + esc(d.f) + '</h2><h4>' + esc(d.s) + '</h4><span class="cc-rpill">' + esc(R.n) + '</span>' +
      '<div class="cc-lignes"><span>' + ic('check') + 'À toi pour toujours, rangé dans Mon inventaire › Armes perm.</span><span>' + ic('check') + 'Ta collection : ' + n + ' / ' + t + '</span>' +
      (csAnnonce(o.gagne.r) ? '<span class="an">' + ic('annonce') + 'Annoncé à tout le serveur</span>' : '') + '</div><div class="cc-res-a">';
    h += o.sorti ? '<button class="btn btn-p" disabled>' + ic('check') + 'Couteau sorti</button>' : btn('btn-p cm-brille', 'sortirCS', null, ic('arme') + 'Le sortir maintenant');
    if (autres) h += px <= solde() ? btn('btn-f', 'ouvrirCS', null, ic('caisse') + 'Rouvrir · ' + sc(px)) : btn('btn-f', 'rechargerCS', null, 'Recharger pour rouvrir');
    return h + btn('btn-s', 'fermerCS', null, 'Continuer') + '</div></div></div>';
  }

  function vCaisses() {
    if (E.caisse === 'cs' && csInfo()) return vCaisseCS();
    if (E.caisse !== null && A[E.caisse] && A[E.caisse].isCase) return vCaisse(A[E.caisse]);
    E.caisse = null;
    var l = caisses(), n = nbAOuvrir(), cs = csInfo();
    var h = '<div class="cm">';
    if (n) h += '<div class="bandeau ok">' + ic('caisse') + '<span>Tu as <b>' + n + ' ' + pl(n, 'caisse') + '</b> à ouvrir : elles sont déjà à toi, l’ouverture ne coûte rien.</span></div>';
    if (!l.length && !cs) h += '<div class="vide">Aucune caisse pour l’instant. Reviens bientôt !</div>';
    else h += '<div class="cm-sec"><h3 class="cm-titre">' + ic('caisse') + 'Caisses mystère</h3><div class="cm-liste">' + (cs ? carteCS() : '') + l.map(carteCaisse).join('') + '</div></div>';
    h += '<div class="etapes"><div class="etape"><i>1</i><div><b>Choisis ta caisse</b><span>Regarde ce qu’elle contient et tes chances pour chaque objet.</span></div></div>' +
      '<div class="etape"><i>2</i><div><b>Ouvre-la</b><span>Jusqu’à ' + QTE_MAX + ' d’un coup. La roulette s’arrête sur ton gain.</span></div></div>' +
      '<div class="etape"><i>3</i><div><b>Profite</b><span>L’objet est dans ton inventaire, prêt à être équipé.</span></div></div></div>';
    return h + '</div>';
  }
  function carteLot(l) {
    var it = l.it, c = clrDe(it), mes = (POSS[it.id] || []).length;
    return '<div class="cml" style="--c:' + c + '">' + zone3d(it, 'cml-vis', '<span class="cml-p">' + pct(l.p) + '</span>' + (mes ? '<span class="badge ok">À toi</span>' : '')) +
      '<div class="cml-c"><div class="nom">' + esc(it.name) + '</div><div class="sous" style="color:' + c + '">' + esc(it.rarity && it.rarity.name || '') + '</div></div></div>';
  }
  function vCaisse(it) {
    var x = prixDe(it), lots = lotsDe(it), q = Math.max(1, Math.min(QTE_MAX, E.qte || 1)), d = devis(it, q), mes = aOuvrirDe(it.id).length;
    var k = infoCaisse(it), rar = raretes(lots);
    var h = '<div class="cm"><button class="btn btn-f cm-retour" data-a="caisse" data-v="">' + ic('fleche') + 'Retour aux caisses</button><div class="cm-fiche" style="--c:' + clrCaisse(it) + '">';
    h += '<div class="cm-grand"><span class="cm-rayons"></span>' + visuelCaisse(it, 'cm-grand-img') + (mes ? '<span class="badge ok">Tu en as ' + mes + '</span>' : '') + (x.r ? '<span class="badge d">Promo −' + x.r + ' %</span>' : '') + '</div>';
    h += '<div class="cm-info"><div class="sur">Caisse mystère</div><h2>' + esc(it.name) + '</h2>' + (k.desc ? '<p>' + esc(k.desc) + '</p>' : '');
    if (rar.length) {
      h += '<div class="cm-chances"><div class="cm-barre">' + rar.slice().reverse().map(function (r) { return '<i style="--c:' + r.c + ';width:' + Math.max(r.p, 0.8).toFixed(2) + '%"></i>'; }).join('') +
        '</div><div class="cm-leg">' + rar.map(function (r) { return '<span style="--c:' + r.c + '"><i></i>' + esc(r.n) + ' <b>' + pct(r.p) + '</b></span>'; }).join('') + '</div></div>';
    }
    h += '<div class="cm-regl"><span class="cm-lab">Combien ?</span><span class="segs">';
    for (var i = 1; i <= QTE_MAX; i++) h += '<button class="puce' + (q === i ? ' on' : '') + '" data-a="cmQte" data-v="' + i + '">×' + i + '</button>';
    h += '</span><button class="puce' + (E.rapide ? ' on' : '') + '" data-a="rapide">' + ic('eclair') + 'Ouverture rapide</button></div><div class="cm-cta">';
    if (bloque(it, d)) {
      h += verrou(it) ? '<div class="etat verrou">' + ic('verrou') + esc(it.lockDesc) + '</div>' + (/vip/i.test(it.lockDesc) ? btn('btn-p', 'vue', 'vip', 'Devenir VIP') : '') : '<div class="manque">Cette caisse n’est pas en vente.</div>';
    } else if (d.total > solde()) {
      h += btn('btn-p btn-lg', 'rechargerCaisse', it.id, 'Recharger mes Suncoins') + '<div class="manque">Il te manque ' + sc(d.total - solde()) + ' pour en ouvrir ' + q + '.</div>';
    } else {
      h += btn('btn-p btn-lg cm-ouvrir cm-brille', 'lancer', it.id, ic('caisse') + (q > 1 ? 'Ouvrir ' + q + ' caisses' : 'Ouvrir la caisse') + '<span class="cm-px">' + (d.n ? sc(d.total) : 'Gratuit') + '</span>');
    }
    h += '</div><div class="cm-note">' + ic('check');
    if (d.g && d.n) h += 'Tu en as ' + d.g + ' : ' + (d.g > 1 ? 'elles sont ouvertes' : 'elle est ouverte') + ' d’abord, tu ne paies que ' + d.n + ' ' + pl(d.n, 'caisse') + '.';
    else if (d.g) h += (d.g > 1 ? 'Elles sont déjà à toi' : 'Elle est déjà à toi') + ' : l’ouverture ne coûte rien.';
    else h += 'Un objet gagné à chaque caisse, tout de suite dans ton inventaire.';
    h += '</div></div></div><div class="sec"><div class="sec-tete"><h3>Contenu de la caisse</h3><span>' + lots.length + ' ' + pl(lots.length, 'objet') + ' · du plus rare au plus courant</span></div>';
    h += lots.length ? '<div class="grille g6 cm-lots">' + lots.map(carteLot).join('') + '</div>' : '<div class="vide">Le contenu de cette caisse n’est pas encore disponible.</div>';
    return h + '</div></div>';
  }

  /* Ouverture : E.ouv = { id, qte, etat (achat, ouverture, roule, fini, erreur), gains, rapide, lua } */
  function luaCaisse() { return GM && window.gmod && typeof window.gmod.CaseOpen === 'function'; }
  function fermerOuv() { if (E.ouv) { E.ouv = null; call('CaseSpinClear'); } }
  function lancer(id, q) {
    var it = A[id];
    if (!it || !it.isCase || (E.ouv && E.ouv.etat !== 'fini' && E.ouv.etat !== 'erreur')) return;
    q = Math.max(1, Math.min(QTE_MAX, +q || 1));
    var d = devis(it, q);
    if (bloque(it, d)) return;
    fermerOuv();
    if (d.total > solde()) { E.tiroir = 'recharge'; E.arg = { besoin: d.total - solde() }; return; }
    if (GM && !luaCaisse()) {
      // Lua d'avant (sans CaseOpen) : l'ancienne fenêtre d'AShop
      var o = aOuvrirDe(it.id)[0];
      if (o) call('OpenCase', o.pid); else call('ConfirmBuy', it.id);
      return;
    }
    fermerCarte();
    E.ouv = { id: it.id, qte: q, etat: d.n ? 'achat' : 'ouverture', gains: [], rapide: !!E.rapide, lua: luaCaisse() };
    if (E.ouv.lua) call('CaseOpen', it.id, q);
    else {
      var o2 = E.ouv, lots = lotsDe(it);
      setTimeout(function () {
        if (E.ouv !== o2) return;
        var g = [];
        for (var i = 0; i < q; i++) g.push(tirage(lots));
        window.AShopCase({ etat: 'pret', gains: g });
      }, 700);
    }
  }
  function tirage(lots) {
    var t = 0, i;
    for (i = 0; i < lots.length; i++) t += lots[i].r;
    var x = Math.random() * t;
    for (i = 0; i < lots.length; i++) { x -= lots[i].r; if (x <= 0) return lots[i].it.id; }
    return lots.length ? lots[lots.length - 1].it.id : 0;
  }
  var BANDE = 46, GAGNE = 38;
  function mOuverture() {
    var o = E.ouv, it = A[o.id];
    if (!it) { E.ouv = null; return ''; }
    var tourne = o.etat === 'roule' || o.etat === 'fini', n = tourne ? Math.max(1, o.gains.length) : o.qte;
    var txt = { achat: 'Achat ' + (o.qte > 1 ? 'des caisses' : 'de la caisse') + '…', ouverture: 'Ouverture…', roule: 'Bonne chance !', fini: o.gains.length > 1 ? 'Tes gains' : 'Tu as gagné !', erreur: 'Ouverture impossible' }[o.etat] || '';
    // L'entrée animée seulement au premier affichage : la fenêtre ne doit plus bouger sous la roulette Lua
    var entree = !o.vu; o.vu = true;
    var h = '<div class="modale-fond cm-ouv" data-a="rien" style="--c:' + clrCaisse(it) + '"><div class="cm-ouv-b n' + Math.min(n, QTE_MAX) + (entree ? ' entree' : '') + '">';
    h += '<div class="cm-ouv-t"><div><div class="sur">Caisse mystère · ' + esc(it.name) + '</div><h3>' + txt + '</h3></div>';
    if (o.etat === 'roule') h += btn('btn-f btn-sm', 'passer', null, 'Passer l’animation');
    else if (o.etat === 'fini' || o.etat === 'erreur') h += '<button class="modale-x" data-a="fermerOuv" title="Fermer">' + ic('x') + '</button>';
    h += '</div><div class="cm-roues">';
    for (var i = 0; i < n; i++) h += '<div class="roue' + (tourne ? '' : ' attente') + (o.lua ? '' : ' demo') + '"><i class="fl h"></i><i class="fl b"></i><div class="roue-c">' + (o.lua ? '' : bandeDemo(o, i)) + '</div></div>';
    h += '</div><div class="cm-ouv-p">';
    if (o.etat === 'erreur') h += '<p class="cm-err">' + esc(o.msg || 'L’ouverture n’a pas pu se faire. Réessaie dans un instant.') + '</p>' + btn('btn-f', 'fermerOuv', null, 'Fermer');
    else if (o.etat === 'fini') h += gainsHtml(o, it);
    else h += '<p class="cm-attente">' + (o.etat === 'roule' ? 'La roulette tourne…' : 'Un instant…') + '</p>';
    return h + '</div></div></div>';
  }
  function gainsHtml(o, it) {
    var h = '<div class="cm-gains">';
    o.gains.forEach(function (id) {
      var g = A[id];
      if (g) h += '<div class="cm-g" style="--c:' + clrDe(g) + '"><i></i><div><b>' + esc(g.name) + '</b><span>' + esc(g.rarity && g.rarity.name || '') + '</span></div></div>';
    });
    var d = devis(it, o.qte), peut = !bloque(it, d) && d.total <= solde();
    h += '</div><div class="cm-ouv-a">' + btn('btn-f', 'voirInv', null, ic('inventaire') + 'Mon inventaire');
    if (!bloque(it, d)) h += peut ? btn('btn-p cm-brille', 'rouvrir', null, ic('caisse') + 'Rouvrir' + (o.qte > 1 ? ' ×' + o.qte : '') + ' · ' + (d.n ? sc(d.total) : 'gratuit')) : btn('btn-p', 'rechargerCaisse', it.id, 'Recharger pour rouvrir');
    return h + btn('btn-s', 'fermerOuv', null, 'Continuer') + '</div>';
  }
  /* Roulette HTML (hors du jeu) : bandes tirées au hasard, le gain à la case GAGNE */
  function bandeDemo(o, i) {
    if (!o.bandes || !o.bandes[i]) return '';
    var fin = o.etat === 'fini' && o.dx;
    return '<div class="bande' + (fin ? ' fin' : '') + '"' + (fin ? ' style="transform:translateX(' + (-o.dx[i]) + 'px)"' : '') + '>' + o.bandes[i].map(function (id, k) {
      var g = A[id] || {};
      return '<div class="rc' + (fin && k === GAGNE ? ' win' : '') + '" style="--c:' + clrDe(g) + '">' + ic(icoArticle(g)) + '<b>' + esc(g.name || '') + '</b></div>';
    }).join('') + '</div>';
  }
  function accent() { try { return window.getComputedStyle($('#jeu')).getPropertyValue('--gold').trim() || '#ffc93c'; } catch (e) { return '#ffc93c'; } }
  /* Après chaque rendu : la roulette Lua suit la place des fenêtres ; la roulette HTML démarre */
  var rouesPrevu = false;
  function placerRoues() {
    rouesPrevu = false;
    var o = E.ouv;
    if (!o || (o.etat !== 'roule' && o.etat !== 'fini')) return;
    var rs = document.querySelectorAll('#modale .roue'), rows = [];
    for (var i = 0; i < rs.length; i++) {
      var r = rs[i].getBoundingClientRect();
      rows.push({ x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height) });
    }
    if (!rows.length) return;
    if (o.lua) {
      if (!o.lance) { o.lance = true; call('CaseSpin', JSON.stringify({ rows: rows, fast: !!o.rapide, accent: accent() })); }
      else call('CaseSpinPlace', JSON.stringify({ rows: rows }));
    } else if (!o.lance && o.etat === 'roule') {
      o.lance = true;
      var dur = o.rapide ? 2200 : 6400;
      o.dx = [];
      for (var j = 0; j < rs.length; j++) {
        var b = rs[j].querySelector('.bande'), c = b && b.children[GAGNE];
        if (!c) continue;
        o.dx[j] = Math.round(c.offsetLeft + c.offsetWidth / 2 - rs[j].clientWidth / 2 + (Math.random() - 0.5) * c.offsetWidth * 0.7);
        b.style.transition = 'transform ' + (dur + j * 140) + 'ms cubic-bezier(.08,.62,.1,1)';
      }
      raf(function () {
        for (var j = 0; j < rs.length; j++) { var b = rs[j].querySelector('.bande'); if (b && o.dx[j] !== undefined) b.style.transform = 'translateX(' + (-o.dx[j]) + 'px)'; }
      });
      setTimeout(function () { if (E.ouv === o) window.AShopCaseFin(); }, dur + rs.length * 140 + 300);
    }
  }
  function prevoirRoues() {
    if (rouesPrevu || !E.ouv) return;
    rouesPrevu = true;
    var fait = false;
    function une() { if (!fait) { fait = true; placerRoues(); } }
    raf(function () { raf(une); });
    setTimeout(une, 120);
  }
  /* Réponses du Lua : { etat: achat | ouverture | pret (gains) | argent (besoin) | erreur (msg) } */
  window.AShopCase = function (d) {
    var o = E.ouv;
    if (!o || !d || typeof d !== 'object') return;
    if (d.etat === 'argent') { fermerOuv(); E.tiroir = 'recharge'; E.arg = { besoin: Math.max(0, +d.besoin || 0) }; }
    else if (d.etat === 'erreur') { o.etat = 'erreur'; o.msg = typeof d.msg === 'string' ? d.msg : ''; }
    else if ((d.etat === 'achat' || d.etat === 'ouverture') && (o.etat === 'achat' || o.etat === 'ouverture')) o.etat = d.etat;
    else if (d.etat === 'pret' && o.etat !== 'roule' && o.etat !== 'fini') {
      o.gains = (d.gains && d.gains.length !== undefined ? d.gains : []).map(Number).filter(function (x) { return A[x]; }).slice(0, QTE_MAX);
      if (!o.gains.length) { o.etat = 'erreur'; o.msg = ''; }
      else {
        o.etat = 'roule'; o.lance = false;
        if (!o.lua) {
          var lots = lotsDe(A[o.id]);
          o.bandes = o.gains.map(function (w) {
            var b = [];
            for (var k = 0; k < BANDE; k++) b.push(tirage(lots));
            b[GAGNE] = w;
            return b;
          });
        }
      }
    }
    if (!E.closing) tout();
  };
  /* Fin de la roulette (Lua, ou minuteur de la roulette HTML) */
  window.AShopCaseFin = function () {
    var o = E.ouv;
    if (!o || o.etat !== 'roule') return;
    o.etat = 'fini';
    if (!E.closing) tout();
  };
  /* ---------- Cartes du site ---------- */
  function dansPanier(id) { return !!E.panier[id]; }
  /* Image du site (même vignette que sunsetgames.fr) ; data-repli = l'image d'origine si la copie légère manque */
  var RATE = {};
  function imgWeb(p, cl) {
    var r = p.ri || (/\.p\.webp$/.test(p.img) ? p.img.replace(/\.p\.webp$/, '') : '');
    if (RATE[p.img]) return '<img' + (cl ? ' class="' + cl + '"' : '') + ' src="' + esc(RATE[p.img]) + '" alt="">';
    return '<img' + (cl ? ' class="' + cl + '"' : '') + ' src="' + esc(p.img) + '"' + (r ? ' data-repli="' + esc(r) + '"' : '') + ' alt="">';
  }
  function carteWeb(id, sous2) {
    var p = P(id);
    if (!p) return '';
    var r = RAY[p.cat], sous = '', n = noteDe(p.id);
    if (typeof sous2 === 'string' && sous2) sous = sous2;
    else if (p.v) sous = [p.v.g, p.v.a, p.v.t].filter(Boolean).join(' · ');
    else if (p.cat === 'packs') sous = PACKS[id] || WEB.fiche.ph[id] || 'Tout est permanent';
    else if (p.cat === 'argent') sous = 'sur ton compte EasyRP';
    else if (p.cat === 'armes') sous = 'Permanente';
    else if (p.cat === 'vip') sous = 'Abonnement, annulable à tout moment';
    var vers = p.cat === 'vip' ? 'data-a="vue" data-v="vip"' : 'data-a="fiche" data-v="' + p.id + '"';
    var x = prixW(p), dg = WEB.fiche && WEB.fiche.dg ? WEB.fiche.dg[p.id] : null;
    var h = '<div class="carte prod' + (x.r ? ' en-promo' : '') + '" style="--c:' + r.c + '">' + (x.r ? '<span class="ruban">' + (x.noel ? 'Promo du jour' : 'Promo') + '</span>' : '') +
      '<div class="img clic' + (p.cat === 'voitures' ? ' photo' : '') + '" ' + vers + ' title="Voir le produit">' + imgWeb(p) + ic(r.ico, 'repli') +
      (x.r ? '<span class="badge promo">−' + x.r + ' %</span>' : '') + (dg !== null && dg !== undefined ? '<span class="dmg"><b>' + esc(dg) + '</b>Dégâts</span>' : '') + '</div>';
    h += '<div class="corps"><div class="nom clic" ' + vers + '>' + esc(nomP(p)) + '</div>' + (sous ? '<div class="sous">' + esc(sous) + '</div>' : '');
    if (n) h += '<div class="note">' + etoiles(n.m) + '<span>' + virgule(n.m) + ' · ' + n.n + ' avis</span></div>';
    h += '<div class="prix' + (x.r ? ' promo' : '') + '"><b>' + eur(x.prix) + '</b>' + (x.r ? '<s>' + eur(x.barre) + '</s>' : '') + (p.ab ? '<small>/mois</small>' : '') + '</div>';
    if (x.r) h += '<div class="fin-promo">' + ic('horloge') + esc(finPromoTxt(x) || 'Promo en cours') + '</div>';
    h += '<div class="actions">';
    if (p.cat === 'armes' || p.cat === 'voitures') h += btn('btn-s btn-sm', 'tester', id, 'Tester', rep(14));
    if (p.cat === 'vip') h += btn('btn-s btn-sm', 'vue', 'vip', 'Voir le grade');
    else if (dansPanier(id) && !p.q) h += btn('btn-f btn-sm', 'tiroir', 'panier', ic('check') + 'Au panier');
    else h += btn('btn-p btn-sm', 'ajouter', id, 'Ajouter');
    return h + '</div></div></div>';
  }
  function titreWeb(r, extra) {
    var R = RAY[r];
    return '<div class="titre"><h2>' + R.nom + '</h2><p>' + esc(R.desc) + '</p>' + (extra || '') + '<span class="monde web">' + ic('steam') + 'Payé en € · même panier que le site</span></div>';
  }
  function bandeauCompose() {
    var n = 0;
    Object.keys(E.panier).forEach(function (id) { if (P(id) && COMPOSE[P(id).cat]) n++; });
    if (n >= 3) return '<div class="bandeau ok">' + ic('pack') + '<span><b>Compose ton pack : −10 %</b> sur tes ' + n + ' articles, remise calculée par le site au moment de payer.</span><button class="lien" data-a="tiroir" data-v="panier">Voir le panier</button></div>';
    return '<div class="bandeau">' + ic('pack') + '<span><b>Compose ton pack :</b> 3 articles parmi armes, voitures et avantages = −10 %. Encore <b>' + (3 - n) + ' ' + pl(3 - n, 'article') + '</b> pour −10 %.</span></div>';
  }
  function vSuncoins() {
    var h = titreWeb('suncoins');
    var L = SC(), bp = bonusJour(), max = maxPctSc(), ved = -1;
    L.forEach(function (s, i) { if (s[3] && ved < 0) ved = i; });
    if (ved < 0) ved = L.length - 1;
    if (bp > 0) h += '<div class="bandeau ok promo-j">' + ic('piece') + '<span><b>Promo du jour : +' + bp + ' % de bonus</b> sur les packs de Suncoins, jusqu’à +' + max + ' % en tout · se termine ce soir</span></div>';
    else if (max > 0) h += '<div class="bandeau ok">' + ic('piece') + '<span><b>Jusqu’à +' + max + ' % de bonus</b> sur les gros packs de Suncoins</span></div>';
    h += '<div class="grille g5">';
    L.forEach(function (s, i) {
      var p = P(s[0]), x = prixW(p), pct = pctSc(s), mieux = i === ved;
      h += '<div class="carte coin' + (mieux ? ' mieux' : '') + (bp > 0 && s[2] ? ' en-promo' : '') + '">' + (mieux || s[4] ? '<span class="pastille flag">' + esc(s[4] || 'Le plus gros bonus') + '</span>' : '') +
        imgWeb(p) + '<div class="gros">' + nf(s[1]) + '</div><div class="det">' + (s[2] ? '+' + nf(s[2]) + ' en bonus <span class="pastille v">+' + pct + ' %</span>' : 'Sans bonus') + '</div>' +
        (bp > 0 && s[2] ? '<div class="avant">au lieu de +' + nf(s[5]) + '</div>' : '') +
        '<div class="prixe' + (x.r ? ' promo' : '') + '">' + eur(x.prix) + (x.r ? ' <s>' + eur(x.barre) + '</s>' : '') + '</div>' + btn('btn-p btn-bloc', 'ajouter', s[0], 'Ajouter') + '</div>';
    });
    h += '</div><div class="etapes"><div class="etape"><i>1</i><div><b>Choisis ton pack</b><span>Plus il est gros, plus le bonus grimpe.</span></div></div>' +
      '<div class="etape"><i>2</i><div><b>Paie en sécurité</b><span>Avec PayPal ou par carte bancaire.</span></div></div>' +
      '<div class="etape"><i>3</i><div><b>Dépense-les en jeu</b><span>Tes Suncoins sont crédités sur ton compte.</span></div></div></div>';
    h += '<div class="bandeau" style="margin-top:1rem">' + ic('vip') + '<span>Avec un grade VIP, tu en gagnes toutes les 30 minutes de jeu : 1 en Or, 2 en Diamond, 5 en Legendary.</span><button class="lien" data-a="vue" data-v="vip">Voir le VIP</button></div>';
    h += '<div class="assure"><span>' + ic('check') + 'Paiement sécurisé : carte bancaire, PayPal, Google Pay ou Apple Pay</span><span>' + ic('check') + 'Paiement en 4X dès 30 €</span><span>' + ic('check') + 'Livraison automatique en jeu</span></div>';
    return h;
  }
  function vVip() {
    var h = titreWeb('vip'), act = vipActuel();
    var T = WEB.vipt || {}, pal = T.paliers || [], es = WEB.essai || { jours: 7, heures: 10 };
    if (estVip()) h += '<div class="bandeau ok">' + ic('check') + '<span><b>Tu es ' + esc(nomGrade()) + '</b></span><button class="lien" data-a="tiroir" data-v="compte">Mon compte</button></div>';
    else {
      var p0 = P(VIP[0][0]);
      h += '<div class="panneau essai7"><div class="gros7"><b>' + es.jours + '</b><span>jours<br>gratuits</span></div><div class="t7"><div class="sur">Essai gratuit</div>' +
        '<h3>' + es.jours + ' jours offerts sur ton premier grade VIP au mois</h3><p>Une fois par joueur, sans engagement. Sans résiliation avant la fin, le premier paiement est prélevé à la date annoncée' + (p0 ? ' (' + eur(prixW(p0).prix) + ' par mois pour le VIP Or)' : '') + '.</p>' +
        '<div class="ligne"><span class="pastille v">Sans engagement</span><span class="pastille">' + es.heures + ' h de jeu requises</span></div>' +
        '<p class="aide">Pendant l’essai, l’argent offert n’est pas versé' + (T.horsEssai && T.horsEssai.length ? ' et ces avantages ne sont pas disponibles : ' + T.horsEssai.map(function (x) { return esc(x); }).join(', ') : '') + '.</p></div></div>';
    }
    h += '<div class="grille g3">';
    VIP.forEach(function (g, i) {
      var p = P(g[0]), pa = pal[i] || {};
      if (!p) return;
      var mieux = !!pa.ve, actuel = act === i;
      h += '<div class="carte vipc' + (mieux ? ' mieux' : '') + '" style="--c:' + (pa.c || '#ffc93c') + '">' + (pa.dr ? '<span class="pastille">' + esc(pa.dr) + '</span>' : '') +
        '<div class="haut">' + imgWeb(p) + '<div><h4>' + g[1] + '</h4><span class="sous">' + esc(pa.ac || g[2]) + '</span></div></div>' +
        '<div class="tarif">' + eur(prixW(p).prix) + ' <small>/ mois</small></div><ul>' +
        g[3].map(function (x) { return '<li>' + ic('check') + '<span>' + esc(x) + '</span></li>'; }).join('') + '</ul>' +
        (pa.eq ? '<div class="eq">L’équivalent de <b>' + esc(pa.eq) + '</b> au rayon Argent, chaque mois</div>' : '') +
        '<div class="an">À l’année : −' + g[4] + ' % la première année</div>';
      if (actuel) h += btn('btn-f btn-bloc', 'tiroir', 'compte', ic('check') + 'Ton grade actuel');
      else if (dansPanier(g[0])) h += btn('btn-f btn-bloc', 'tiroir', 'panier', ic('check') + 'Dans ton panier');
      else h += btn('btn-p btn-bloc', 'ajouter', g[0], act >= 0 && i > act ? 'Passer au ' + g[1].replace('VIP ', '') : 'Ajouter au panier');
      h += '</div>';
    });
    h += '</div>';
    if (T.lignes) {
      var cel = function (v) { return v === null || v === undefined || v === false ? '<td class="non">—</td>' : v === true ? '<td>' + ic('check') + '</td>' : '<td>' + esc(v) + '</td>'; };
      var t = '<table class="vipt"><thead><tr><th></th><th>Sans VIP</th>' + VIP.map(function (g, i) { return '<th style="color:' + ((pal[i] || {}).c || '') + '">' + g[1].replace('VIP ', '') + '</th>'; }).join('') + '</tr></thead><tbody>';
      T.lignes.concat(T.cadeau ? [T.cadeau] : []).forEach(function (l) { t += '<tr><th>' + esc(l[0]) + '</th>' + cel(l[1]) + cel(l[2]) + cel(l[3]) + cel(l[4]) + '</tr>'; });
      (T.inclus || []).forEach(function (x) { t += '<tr><th>' + esc(x) + '</th>' + cel(null) + cel(true) + cel(true) + cel(true) + '</tr>'; });
      h += '<div class="sec"><div class="sec-tete"><h3>Comparer les grades</h3><span>tous les avantages, grade par grade</span></div><div class="panneau tab">' + t + '</tbody></table></div></div>';
    }
    return h;
  }
  function vFamilles(r) {
    var h = titreWeb(r) + bandeauCompose();
    WEB[r].forEach(function (f) {
      if (!f.ids.length) return;
      h += '<div class="sec"><div class="sec-tete"><h3>' + esc(f.t) + '</h3>' + (f.n ? '<span>' + esc(f.n) + '</span>' : '') + '</div><div class="grille ' + (r === 'voitures' ? 'g4' : 'g5') + '">' + f.ids.map(carteWeb).join('') + '</div></div>';
    });
    return h;
  }
  function vListeWeb(r) {
    return titreWeb(r) + '<div class="grille g4">' + WEB[r].map(carteWeb).join('') + '</div>';
  }
  /* Points de fidélité : envoyés par le jeu (AShopPoints), recopiés du site toutes les 5 min.
     -1 = inconnu (base injoignable ou pas encore reçu). On montre le solde, pas encore ce qu'il offre. */
  var POINTS = -1;
  function vFidelite() {
    var n = POINTS >= 0 ? nf(POINTS) : '—';
    return titreWeb('fidelite') + '<div class="panneau bientot">' + ic('fidelite') + '<span>Tes points de fidélité</span><b>' + n + '</b>' +
      (POINTS < 0 ? '<span class="aide">Ton solde n’a pas pu être lu pour l’instant.</span>' : '<span class="aide">Gagnés avec tes achats sur la boutique. Ce qu’ils permettent d’obtenir arrive bientôt.</span>') + '</div>';
  }

  /* ---------- Accueil ---------- */
  function totalPanier() {
    var t = 0;
    Object.keys(E.panier).forEach(function (id) { if (P(id)) t += prixW(P(id)).prix * E.panier[id]; });
    return Math.round(t * 100) / 100;
  }
  function nbPanier() {
    var n = 0;
    Object.keys(E.panier).forEach(function (id) { n += E.panier[id]; });
    return n;
  }
  /* Promo du jour : en décembre, la case du jour du calendrier de l'Avent du site ; sinon le produit à la une */
  function promoDuJour() {
    var auj = jourParis(), j = +auj.slice(8, 10), cas = auj.slice(5, 7) === '12' && j <= 24 ? noelJ(auj) : null;
    if (cas) {
      var h = '<div class="panneau avent"><div class="sur">Promo du jour · Calendrier de l’Avent</div><div class="case-j"><span>Case n°' + j + '</span><b>' + esc(cas[0]) + '</b><p>' + esc(cas[1]) + '</p></div>';
      h += '<div class="ligne">' + btn('btn-p btn-sm', 'noelLien', cas[2], 'Ouvrir la case') + '<span class="sous">' + ic('horloge') + 'Se termine ce soir à minuit</span></div><div class="cases">';
      for (var i = 1; i <= 24; i++) h += '<i class="' + (i < j ? 'passee' : i === j ? 'auj' : '') + '">' + i + '</i>';
      return h + '</div><div class="sous">Une case s’ouvre chaque jour jusqu’au 24 décembre</div></div>';
    }
    var id = WEB.vedette, v = P(id);
    if (!v) return '';
    var x = prixW(v);
    return '<div class="panneau vedette"><span class="clic" data-a="fiche" data-v="' + v.id + '">' + imgWeb(v) + '</span><div><div class="sur">' + (x.r ? 'Promo · −' + x.r + ' %' : 'À la une') + '</div><h3>' + esc(nomP(v)) + '</h3><p>' + esc(PACKS[id] || (WEB.fiche.ph[id] || '')) + '</p><div class="ligne"><div class="prix' + (x.r ? ' promo' : '') + '"><b>' + eur(x.prix) + '</b>' + (x.r ? '<s>' + eur(x.barre) + '</s>' : '') + '</div>' +
      (dansPanier(id) ? btn('btn-f btn-sm', 'tiroir', 'panier', ic('check') + 'Au panier') : btn('btn-p btn-sm', 'ajouter', id, 'Ajouter')) + '</div></div></div>';
  }
  /* « Nouveau en jeu » sur l'accueil : les nouveautés payées en Suncoins (Caisse Couteaux CS, Reroll), chacune
     seulement si son addon a envoyé ses infos au menu. Un clic mène à sa page. */
  function nouveauEnJeu() {
    var l = [], k = csInfo(), rr = amelios().filter(function (a) { return a.caisse; }), n, t, px, ims;
    if (k) {
      t = k.liste.length;
      n = DATA.weaponsLoaded ? t - csRestants().length : 0;
      l.push('<button class="nvj" data-a="caisseCS" style="--c:#ff4d6d"><span class="nvj-vis">' + csEventail() + '</span>' +
        '<span class="nvj-t"><span class="nvj-sur"><i>Nouveau</i>Caisse mystère</span><b>' + esc(k.nom || 'Caisse Couteaux CS') + '</b>' +
        '<span>Un couteau de CS:GO à toi pour toujours. Jamais de doublon : ' + t + ' couteaux à collectionner.</span>' +
        (n ? '<span class="nvj-coll">' + ic('check') + 'Ta collection : ' + n + ' / ' + t + '</span>' : '') + '</span>' +
        '<span class="nvj-a"><span class="cmh-prix">' + sc(csPrix()) + '</span><span class="btn btn-p btn-sm">Voir la caisse</span></span></button>');
    }
    if (rr.length) {
      px = Math.min.apply(null, rr.map(amPrix));
      ims = rr.slice(0, 3).map(function (a) { return CM_IMG + 'reroll-' + a.id + '.webp'; });
      while (ims.length < 3) ims.push(CM_IMG + 'mystere.webp');
      l.push('<button class="nvj" data-a="vue" data-v="reroll" style="--c:#b066ff"><span class="nvj-vis"><span class="cc-evt nvj-pile">' +
        '<img class="g" src="' + esc(ims[1]) + '" alt="" draggable="false"><img class="d" src="' + esc(ims[2]) + '" alt="" draggable="false"><img class="m" src="' + esc(ims[0]) + '" alt="" draggable="false"></span></span>' +
        '<span class="nvj-t"><span class="nvj-sur"><i>Nouveau</i>Améliorations d’armes</span><b>Reroll</b>' +
        '<span>Améliore tes armes permanentes : ' + rr.length + ' rerolls (chargeur, canon, couleurs…). Une rareté au hasard, de Commun à Mythique.</span></span>' +
        '<span class="nvj-a"><span class="cmh-prix"><s>dès</s>' + sc(px) + '</span><span class="btn btn-p btn-sm">Voir les rerolls</span></span></button>');
    }
    if (!l.length) return '';
    return '<div class="sec"><div class="sec-tete"><h3>Nouveau en jeu</h3><span>Payé en Suncoins</span></div><div class="nvj-l">' + l.join('') + '</div></div>';
  }
  function vAccueil() {
    var h = '<div class="acc"><div class="une v2">';
    h += '<div class="panneau"><div class="sur">Content de te revoir</div><h3>' + esc(DATA.player && DATA.player.name || 'Joueur') + '</h3>';
    if (estVip()) h += '<p>Ton grade : <b>' + esc(nomGrade()) + '</b></p><div class="ligne">' + btn('btn-s btn-sm', 'vue', 'vip', 'Voir les grades') + '</div>';
    else h += '<p><b>7 jours gratuits</b> sur ton premier grade VIP au mois.</p><div class="ligne">' + btn('btn-s btn-sm', 'vue', 'vip', 'Voir les grades') + '</div>';
    var ids = Object.keys(E.panier).filter(function (id) { return P(id); });
    if (ids.length) {
      h += '<div class="rappel"><div class="minis">' + ids.slice(0, 3).map(function (id) { return imgWeb(P(id)); }).join('') + '</div>' +
        '<div class="t"><b>Ton panier du site t’attend</b>' + nbPanier() + ' ' + pl(nbPanier(), 'article') + ' · ' + eur(totalPanier()) + '</div>' + btn('btn-p btn-sm', 'tiroir', 'panier', 'Voir') + '</div>';
    }
    h += '</div>' + promoDuJour();
    /* Même règle que le site : le bonus affiché est celui du jour (relevé seulement les jours « bonus packs ») */
    var bp = bonusJour(), max = maxPctSc();
    h += '<div class="panneau offre' + (bp > 0 ? ' promo-j' : '') + '"><div class="sur">' + (bp > 0 ? 'Promo du jour · Suncoins' : 'Packs de Suncoins') + '</div>' +
      (bp > 0 ? '<div class="enorme">+' + bp + ' %</div><p>de bonus en plus aujourd’hui, jusqu’à +' + max + ' % sur le plus gros pack</p>'
        : max > 0 ? '<div class="enorme">+' + max + ' %</div><p>de bonus sur le plus gros pack</p>' : '<div class="enorme">' + RAY.suncoins.des + '</div><p>le premier pack de Suncoins</p>') +
      '<div class="ligne">' + btn('btn-p', 'vue', 'suncoins', 'Voir les packs') + '</div></div>';
    h += '</div>' + nouveauEnJeu();
    var nv = nouveautes(), po = populaires();
    if (nv.length) h += '<div class="sec"><div class="sec-tete"><h3>Nouveautés de la boutique</h3><span>Payé en €</span></div><div class="grille g6">' + nv.map(function (id) { return carteWeb(id); }).join('') + '</div></div>';
    if (po.length) h += '<div class="sec"><div class="sec-tete"><h3>Les plus populaires</h3><span>Payé en €</span></div><div class="grille g6">' + po.map(function (x) { return carteWeb(x.id, x.ph); }).join('') + '</div></div>';
    h += '<div class="sec"><div class="sec-tete"><h3>Tous les rayons de la boutique</h3></div><div class="grille g7">';
    ORDRE_WEB.forEach(function (r) {
      if (r === 'fidelite') return;
      var R = RAY[r];
      h += '<button class="tuile" style="--c:' + R.c + '" data-a="vue" data-v="' + r + '">' + ic(R.ico) + '<b>' + R.nom + '</b><span>dès ' + R.des + '</span></button>';
    });
    return h + '</div></div></div>';
  }

  /* ---------- Fiche produit (modale) et essai ---------- */
  function dureeTxt(s) { var m = Math.floor(s / 60), r = s % 60; return m ? m + ' min' + (r ? ' ' + ('0' + r).slice(-2) : '') : s + ' s'; }
  function testable(p) { return WEB.tests && WEB.tests.cats.indexOf(p.cat) >= 0; }
  function avisHtml(id) {
    var a = AVIS[id], n = noteDe(id);
    var h = '<div class="f-avis"><h4>Avis des joueurs</h4><p class="sous">Chaque avis vient d’un joueur qui a acheté ce produit ici ou qui le possède en jeu. L’équipe le vérifie avant de le publier.</p>';
    if (a === 'charge' || a === undefined) return h + '<div class="vide">Chargement des avis…</div></div>';
    if (a === false) return h + '<div class="vide">Les avis ne sont pas disponibles pour l’instant.</div></div>';
    if (!a.length) return h + '<div class="vide">Pas encore d’avis sur ce produit.</div></div>';
    var t = 0, c = [0, 0, 0, 0, 0, 0];
    a.forEach(function (x) { var k = Math.max(1, Math.min(5, Math.round(+x.note || 0))); c[k]++; t += +x.note || 0; });
    var m = n ? n.m : t / a.length;
    h += '<div class="resume"><div class="moy"><b>' + virgule(m) + '</b><span>sur 5</span>' + etoiles(m) + '<small>' + a.length + ' avis</small></div><div class="barres">';
    for (var k = 5; k >= 1; k--) h += '<div><span>' + k + '</span><i><b style="width:' + Math.round(c[k] / a.length * 100) + '%"></b></i><em>' + c[k] + '</em></div>';
    h += '</div></div>';
    (E.ficheTout ? a : a.slice(0, 5)).forEach(function (x) {
      var dt = x.le ? new Date(isNaN(+x.le) ? x.le : +x.le) : null;
      h += '<div class="un-avis"><header>' + etoiles(+x.note || 0) + '<b>' + esc(x.pseudo || 'Joueur') + '</b><span class="verif">' + ic('check') + (x.ici === false ? 'Possède l’objet en jeu' : 'Achat vérifié') + '</span>' +
        (dt && !isNaN(dt.getTime()) ? '<small>' + dt.toLocaleDateString('fr-FR', { day: 'numeric', month: 'long', year: 'numeric' }) + '</small>' : '') + '</header>' + (x.message ? '<p>' + esc(x.message) + '</p>' : '') + '</div>';
    });
    if (!E.ficheTout && a.length > 5) h += btn('btn-f btn-sm', 'ficheTout', null, 'Voir les ' + (a.length - 5) + ' autres avis');
    return h + '</div>';
  }
  function mFiche(p) {
    var r = RAY[p.cat], F = WEB.fiche || { ph: {}, dg: {}, st: {}, pk: {} }, pk = F.pk[p.id], n = noteDe(p.id), st = [];
    if (F.dg[p.id]) st.push(['Dégâts', F.dg[p.id]]);
    if (F.st[p.id]) { st.push(['Cadence', F.st[p.id][0] + ' cps/min']); st.push(['Chargeur', F.st[p.id][1]]); st.push(['Tir', F.st[p.id][2]]); }
    if (p.v) [['Gamme', p.v.g], ['Marque', p.v.m], ['Année', p.v.a], ['Transmission', p.v.t], ['Pays', p.v.py], ['Moteur', p.v.mo]].forEach(function (x) { if (x[1]) st.push(x); });
    var x = prixW(p);
    var h = '<div class="modale-fond" data-a="fermerModale"><div class="modale-boite fiche' + (x.r ? ' en-promo' : '') + '" data-a="rien" style="--c:' + r.c + '">';
    h += '<button class="modale-x" data-a="fermerModale" title="Fermer">' + ic('x') + '</button><div class="f-haut"><div class="img' + (p.cat === 'voitures' ? ' photo' : '') + '">' +
      (x.r ? '<span class="ruban">' + (x.noel ? 'Promo du jour' : 'Promo') + '</span><span class="badge promo">−' + x.r + ' %</span>' : '') + imgWeb(p) + ic(r.ico, 'repli') + '</div><div>';
    h += '<div class="sur">' + esc(pk && pk.e || r.nom) + '</div><h3>' + esc(nomP(p)) + '</h3>' + (n ? '<div class="note">' + etoiles(n.m) + '<span>' + virgule(n.m) + ' · ' + n.n + ' avis</span></div>' : '');
    h += '<p>' + esc(pk && pk.a || F.ph[p.id] || PACKS[p.id] || r.desc) + '</p>';
    if (st.length) h += '<div class="f-stats">' + st.map(function (x) { return '<div><span>' + esc(x[0]) + '</span><b>' + esc(x[1]) + '</b></div>'; }).join('') + '</div>';
    if (pk && pk.c && pk.c.length) h += '<div class="f-pack"><div class="sur">Dans le pack</div>' + pk.c.map(function (x) { return '<div>' + ic('check') + '<b>' + esc(x[0]) + '</b><span>' + esc(x[1] || '') + '</span></div>'; }).join('') + '</div>';
    if (x.r) h += '<div class="fin-promo">' + ic('horloge') + esc(finPromoTxt(x) || 'Promo en cours') + ' · −' + x.r + ' %</div>';
    h += '<div class="ligne"><div class="prix' + (x.r ? ' promo' : '') + '"><b>' + eur(x.prix) + '</b>' + (x.r ? '<s>' + eur(x.barre) + '</s>' : '') + (p.ab ? '<small>/mois</small>' : '') + '</div>';
    if (testable(p)) h += btn('btn-s', 'tester', p.id, 'Tester');
    h += dansPanier(p.id) && !p.q ? btn('btn-f', 'tiroir', 'panier', ic('check') + 'Au panier') : btn('btn-p', 'ajouter', p.id, 'Ajouter au panier');
    return h + '</div></div></div>' + avisHtml(p.id) + '</div></div>';
  }
  function mTest(p) {
    var T = WEB.tests[p.cat === 'voitures' ? 'v' : 'a'];
    var h = '<div class="modale-fond" data-a="annulerTest"><div class="modale-boite test" data-a="rien">';
    h += '<button class="modale-x" data-a="annulerTest" title="Fermer">' + ic('x') + '</button><div class="sur">Essai gratuit</div><h3>Tester ' + esc(nomP(p)) + '</h3>';
    h += '<div class="ligne"><span class="pastille v">' + dureeTxt(T.secondes) + '</span>' + (T.parJour > 0 ? '<span class="pastille">' + T.parJour + ' essais par jour</span>' : '') + '</div>';
    h += '<ul>' + T.regles.map(function (x) { return '<li>' + ic('check') + '<span>' + esc(x) + '</span></li>'; }).join('') + '</ul>';
    return h + '<div class="actions">' + btn('btn-f', 'annulerTest', null, 'Annuler') + btn('btn-p', 'testerGo', p.id, 'Lancer l’essai') + '</div></div></div>';
  }

  /* ---------- Recherche ---------- */
  function vRecherche() {
    var q = norm(E.q.trim());
    var jeu = LISTE.filter(function (it) { var c = catOf(it); return norm(it.name + ' ' + (c ? c.nom : '') + ' ' + (it.rarity && it.rarity.name || '')).indexOf(q) >= 0; });
    var web = Object.keys(WEB.p).filter(function (id) {
      var p = P(id);
      return norm(nomP(p) + ' ' + RAY[p.cat].nom + ' ' + (p.v ? p.v.g : '')).indexOf(q) >= 0;
    });
    var h = '<div class="titre"><h2>« ' + esc(E.q.trim()) + ' »</h2><p>' + (jeu.length + web.length) + ' résultats, en jeu et sur la boutique.</p></div>';
    if (!jeu.length && !web.length) return h + '<div class="vide">Aucun résultat. Essaie « AK », « chapeau » ou « Audi ».</div>';
    if (jeu.length) h += '<div class="sec"><div class="sec-tete"><h3>En jeu</h3><span>' + jeu.length + ' · payé en Suncoins</span></div><div class="grille g6">' + jeu.slice(0, 60).map(carteJeu).join('') + '</div></div>';
    if (web.length) h += '<div class="sec"><div class="sec-tete"><h3>Sur la boutique</h3><span>' + web.length + ' · payé en €</span></div><div class="grille g6">' + web.map(carteWeb).join('') + '</div></div>';
    return h;
  }

  /* ---------- Colonne de gauche ---------- */
  function nav(v, ico, txt, em) {
    return '<button class="nav' + (E.vue === v ? ' on' : '') + '" data-a="vue" data-v="' + esc(v) + '">' + ic(ico) + '<span>' + esc(txt) + '</span>' + (em ? '<em>' + em + '</em>' : '') + '</button>';
  }
  function rendreCote() {
    var h = nav('accueil', 'accueil', 'Accueil', '') + nav('inventaire', 'inventaire', 'Mon inventaire', '');
    h += '<div class="groupe">En jeu<span><i class="sc"></i>Suncoins</span></div>';
    var aOuvrir = nbAOuvrir();
    if (caisses().length || csInfo()) {
      h += '<button class="nav cm-nav' + (E.vue === 'caisses' ? ' on' : '') + '" data-a="vue" data-v="caisses">' + ic('caisse') + '<span>Caisse mystère</span>' +
        (aOuvrir ? '<em>' + aOuvrir + '</em>' : '') + '</button>';
    }
    if (amelios().length) {
      h += '<button class="nav rr-nav' + (E.vue === 'reroll' ? ' on' : '') + '" data-a="vue" data-v="reroll">' + ic('reroll') + '<span>Reroll</span></button>';
    }
    CATS.forEach(function (c) {
      if (c.weapons) return;
      // Rayon fait seulement de caisses : l'onglet Caisse mystère le remplace
      var l = LISTE.filter(function (it) { return c.types.indexOf(it.type) >= 0; });
      if (l.length && l.every(function (it) { return it.isCase; })) return;
      h += nav(c.id, c.ico, c.nom, '');
    });
    h += '<div class="groupe">Boutique<span>' + ic('steam') + 'en €</span></div>';
    ORDRE_WEB.forEach(function (r) {
      h += nav(r, RAY[r].ico, RAY[r].nom, esc(badgeRayon(r)));
    });
    h += '<div class="afk"><b>' + ic('lune') + 'Mode AFK</b>Reste AFK dans la zone prévue pour gagner des Suncoins.' + btn('btn-s btn-sm btn-bloc', 'afk', null, 'Passer AFK') + '</div>';
    $('#cote').innerHTML = h;
  }

  function rendrePage() {
    var v = E.vue, h, c = CAT[v];
    if (v === 'accueil') h = vAccueil();
    else if (v === 'inventaire') h = vInventaire();
    else if (v === 'recherche') h = vRecherche();
    else if (v === 'caisses') h = vCaisses();
    else if (v === 'reroll') h = vReroll();
    else if (c && c.weapons) {
      E.vue = 'inventaire'; E.invFiltre = 'armes-perm';
      if (!DATA.weaponsLoaded) call('RequestWeapons');
      h = vInventaire();
    }
    else if (c) h = vJeu(c);
    else if (v === 'suncoins') h = vSuncoins();
    else if (v === 'vip') h = vVip();
    else if (v === 'armes' || v === 'voitures' || v === 'avantages') h = vFamilles(v);
    else if (v === 'packs' || v === 'argent') h = vListeWeb(v);
    else if (v === 'fidelite') h = vFidelite();
    else { E.vue = 'accueil'; h = vAccueil(); }
    $('#page').innerHTML = h;
  }

  /* ---------- Tiroirs ---------- */
  function tete(t) { return '<div class="t-tete"><h3>' + t + '</h3><button class="rond" data-a="fermerTiroir" title="Fermer">' + ic('x') + '</button></div>'; }
  function panierVip() {
    return Object.keys(E.panier).some(function (id) { return P(id) && P(id).cat === 'vip'; });
  }
  function tPanier() {
    var ids = Object.keys(E.panier).filter(function (id) { return P(id); });
    var h = tete('Ton panier') + '<div class="t-corps"><div class="info v">' + ic('steam') + ' Le <b>même panier que sur sunsetgames.fr</b> : ce que tu ajoutes ici t’attend aussi sur le site.</div>';
    if (!ids.length) return h + '<div class="vide">Ton panier est vide.</div></div>';
    ids.forEach(function (id) {
      var p = P(id), q = E.panier[id];
      var x = prixW(p);
      h += '<div class="rang">' + imgWeb(p, p.cat === 'voitures' ? 'ph' : '') + '<div class="t"><b>' + esc(nomP(p)) + '</b><span>' + RAY[p.cat].nom + (p.ab ? (E.duree === 'an' ? ' · à l’année' : ' · par mois') : '') + '</span>' +
        (p.q ? '<div class="qte"><button data-a="qte" data-v="' + id + ':-1">−</button><b>' + q + '</b><button data-a="qte" data-v="' + id + ':1">+</button></div>' : '') +
        (x.r ? '<span class="pastille promo">−' + x.r + ' % aujourd’hui</span>' : '') +
        '</div><div class="p' + (x.r ? ' promo' : '') + '">' + eur(x.prix * q) + (x.r ? '<s>' + eur(x.barre * q) + '</s>' : '') + '</div><button class="x" data-a="retirerPanier" data-v="' + id + '" title="Retirer">' + ic('x') + '</button></div>';
    });
    if (panierVip()) {
      h += '<div class="outils" style="margin-top:.6rem"><span class="sous">Grade VIP :</span>' +
        '<button class="puce' + (E.duree !== 'an' ? ' on' : '') + '" data-a="duree" data-v="mois">Au mois</button>' +
        '<button class="puce' + (E.duree === 'an' ? ' on' : '') + '" data-a="duree" data-v="an">À l’année</button></div>';
    }
    var n = 0;
    ids.forEach(function (id) { if (COMPOSE[P(id).cat]) n++; });
    if (n >= 3) h += '<div class="info v"><b>Compose ton pack : −10 %</b> · remise calculée par le site au moment de payer.</div>';
    else if (n) h += '<div class="info">Compose ton pack : encore <b>' + (3 - n) + ' ' + pl(3 - n, 'article') + '</b> (arme, voiture ou avantage) pour −10 %.</div>';
    h += '</div><div class="t-pied"><div class="t-total"><span>Total</span><b>' + eur(totalPanier()) + '</b></div>' +
      btn('btn-p btn-bloc btn-lg', 'payer', null, ic('steam') + 'Payer sur le site · ' + eur(totalPanier())) +
      '<div class="sous">Le site s’ouvre dans l’overlay Steam, avec ce panier. Montant final (remises, VIP à l’année) calculé par le site.</div></div>';
    return h;
  }
  function tRecharge() {
    var besoin = E.arg && E.arg.besoin > 0 ? E.arg.besoin : 0, suffit = null, L = SC(), bp = bonusJour(), max = maxPctSc();
    if (besoin) {
      for (var i = 0; i < L.length && !suffit; i++) if (L[i][1] + L[i][2] >= besoin) suffit = L[i][0];
    }
    var h = tete('Recharger mes Suncoins') + '<div class="t-corps">';
    h += '<div class="info">Ton solde : <b>' + sc(solde()) + '</b>' + (besoin ? ' · il te manque <b>' + sc(besoin) + '</b>. Le pack entouré suffit.' : '') + '</div>';
    if (bp > 0) h += '<div class="info v"><b>Promo du jour : +' + bp + ' % de bonus</b> sur les packs, jusqu’à +' + max + ' % en tout. Se termine ce soir.</div>';
    else if (max > 0) h += '<div class="info v"><b>Jusqu’à +' + max + ' % de bonus</b> sur les gros packs de Suncoins.</div>';
    L.forEach(function (s) {
      var p = P(s[0]), x = prixW(p);
      h += '<div class="pack-r' + (suffit === s[0] ? ' suffit' : '') + '">' + imgWeb(p) + '<div class="t"><b>' + nf(s[1] + s[2]) + ' Suncoins</b><span>' + (s[2] ? nf(s[1]) + ' + ' + nf(s[2]) + ' de bonus · ' : '') + eur(x.prix) + (x.r ? ' <s>' + eur(x.barre) + '</s>' : '') + '</span></div>' +
        btn(suffit === s[0] ? 'btn-p btn-sm' : 'btn-s btn-sm', 'rechargerPack', s[0], 'Choisir') + '</div>';
    });
    h += '<div class="choix" style="margin-top:.8rem"><h4>' + ic('lune') + 'Sans payer</h4><p>Le mode AFK, et avec un grade VIP tu en gagnes toutes les 30 minutes de jeu.</p>' + btn('btn-s btn-sm', 'afk', null, 'Passer AFK') + '</div>';
    return h + '</div>';
  }
  function initiale() { var n = DATA.player && DATA.player.name ? String(DATA.player.name) : '?'; return n.charAt(0).toUpperCase() || '?'; }
  function tCompte() {
    var h = tete('Mon compte') + '<div class="t-corps"><div class="fiche"><i>' + esc(initiale()) + '</i><div><b>' + esc(DATA.player && DATA.player.name || 'Joueur') + '</b><span>' + ic('steam') + 'Connecté par Steam, automatiquement</span></div></div>';
    h += '<div class="lig"><span>Grade</span><b>' + esc(nomGrade()) + '</b></div>';
    h += '<div class="lig"><span>Suncoins</span><b>' + sc(solde()) + '</b></div>';
    h += '<div class="lig"><span>Panier du site</span><b>' + nbPanier() + ' ' + pl(nbPanier(), 'article') + '</b></div>';
    h += '<div class="lig"><span>Mes commandes</span><button class="lien" data-a="site">Voir sur le site</button></div>';
    return h + '</div>';
  }
  function rendreTiroir() {
    var t = E.tiroir, h = '';
    if (t === 'panier') h = tPanier();
    else if (t === 'recharge') h = tRecharge();
    else if (t === 'compte') h = tCompte();
    else E.tiroir = null;
    $('#tiroir').innerHTML = h;
  }
  /* Grande vue d'une carte (killcam) : modale HTML, les panels 3D sont masqués pendant ce temps */
  function rendreModale() {
    var m = $('#modale');
    if (!m) { m = document.createElement('div'); m.id = 'modale'; ($('#win') || $('#jeu') || document.body).appendChild(m); }
    if (E.tiroir || E.closing) { E.modal = null; E.fiche = null; E.test = null; fermerOuv(); csFermer(); }
    var h = '';
    if (E.test && !P(E.test)) E.test = null;
    if (E.fiche && !P(E.fiche)) E.fiche = null;
    if (E.cs) h = mOuvCS();
    else if (E.ouv) h = mOuverture();
    else if (E.test) h = mTest(P(E.test));
    else if (E.fiche) h = mFiche(P(E.fiche));
    else h = mCarte();
    if (!h) { if (m.className) { m.className = ''; m.innerHTML = ''; m.setAttribute('data-h', ''); } return; }
    m.className = 'ouverte';
    if (m.getAttribute('data-h') !== h) {
      var b = $('.modale-boite', m), memeFiche = b && m.getAttribute('data-f') === String(E.fiche), y = b ? b.scrollTop : 0;
      m.innerHTML = h; m.setAttribute('data-h', h); m.setAttribute('data-f', String(E.fiche));
      if (memeFiche && (b = $('.modale-boite', m))) b.scrollTop = y;
    }
  }
  function mCarte() {
    var it = E.modal !== null && E.modal !== undefined ? A[E.modal] : null;
    if (!it || !it.cardImg) { E.modal = null; return ''; }
    var x = prixDe(it), o = (POSS[it.id] || [])[0], h = '';
    h += '<div class="modale-fond" data-a="fermerModale"><div class="modale-boite" data-a="rien">';
    h += '<button class="modale-x" data-a="fermerModale" title="Fermer">' + ic('x') + '</button>';
    h += '<div class="modale-img">' + media(it.cardImg, '') + '</div>';
    h += '<div class="modale-pied"><div class="modale-nom"><b>' + esc(it.name) + '</b><span>' + esc(sousArticle(it)) + '</span></div>';
    h += o ? '<span class="etat">' + ic('check') + 'À toi</span>' : prixHtml(it);
    h += '<div class="actions">';
    if (!o && !verrou(it)) h += x.prix > solde() ? btn('btn-p', 'rechargerPour', it.id, 'Recharger') : btn('btn-p', 'acheter', it.id, 'Acheter');
    h += btn('btn-f', 'fermerModale', null, 'Fermer') + '</div></div>';
    if (!o && verrou(it)) h += '<div class="etat verrou">' + ic('verrou') + esc(it.lockDesc) + '</div>';
    return h + '</div></div>';
  }

  /* ---------- Panels Lua par-dessus le HTML ---------- */
  var tilesPrevu = false;
  function raf(f) { (window.requestAnimationFrame || function (g) { return setTimeout(g, 16); })(f); }
  function collectTiles() {
    tilesPrevu = false;
    if (!E.windowReady || E.closing) return;
    if (E.tiroir || modaleOuverte()) { call('SetOverlays', false); return; }
    var sc0 = $('#page');
    if (!sc0) return;
    var vr = sc0.getBoundingClientRect(), st = sc0.scrollTop, tiles = [];
    var zs = sc0.querySelectorAll('.tileZone');
    for (var i = 0; i < zs.length; i++) {
      var z = zs[i], r = z.getBoundingClientRect();
      if (r.width < 2 || r.height < 2) continue;
      var t = { k: z.getAttribute('data-k'), bx: r.left - vr.left, by: r.top - vr.top + st, w: r.width, h: r.height };
      if (t.k === 'wep') t.cls = z.getAttribute('data-cls');
      else { t.id = +z.getAttribute('data-id') || z.getAttribute('data-id'); t.pid = +z.getAttribute('data-pid') || 0; }
      tiles.push(t);
    }
    var pz = $('#previewZone'), preview = null;
    if (pz) {
      var pr = pz.getBoundingClientRect(), rad = 0;
      try { rad = parseFloat(window.getComputedStyle(pz).borderTopLeftRadius) || 0; } catch (e) { rad = 0; }
      // Seulement si la zone est vraiment visible dans #page (sinon le perso resterait affiché en haut à droite)
      var visible = pr.width >= 2 && pr.height >= 2 && pr.bottom > vr.top + 1 && pr.top < vr.bottom - 1 && pr.right > vr.left + 1 && pr.left < vr.right - 1;
      if (visible) preview = { x: pr.left, y: pr.top, w: pr.width, h: pr.height, r: rad, cx: vr.left, cy: vr.top, cw: vr.width, ch: vr.height };
    }
    var out = { clip: { x: vr.left, y: vr.top, w: vr.width, h: vr.height }, scroll: st, tiles: tiles, preview: preview };
    // Fiche d'un reroll : panneau Lua sur .am-zone, qui remplit le bas de la page (il ne défile pas)
    var az = E.vue === 'reroll' && E.amelio ? sc0.querySelector('.am-zone') : null;
    if (az) {
      var pb = 16;
      try { pb = parseFloat(window.getComputedStyle(sc0).paddingBottom) || 16; } catch (e) { pb = 16; }
      var hz = Math.max(240, Math.floor(vr.bottom - az.getBoundingClientRect().top - pb));
      if (Math.abs(az.offsetHeight - hz) > 1) az.style.height = hz + 'px';
      var ar = az.getBoundingClientRect();
      out.caisse = { x: ar.left, y: ar.top, w: ar.width, h: ar.height, s: E.amelio };
    }
    call('SetOverlays', true);
    call('SetTiles', JSON.stringify(out));
  }
  function scheduleTiles() {
    if (tilesPrevu) return;
    tilesPrevu = true;
    // Double rAF pour mesurer après la mise en page ; minuteur de secours si la page ne peint pas (rAF suspendu)
    var fait = false;
    function une() { if (!fait) { fait = true; collectTiles(); } }
    raf(function () { raf(une); });
    setTimeout(une, 120);
  }

  /* ---------- Tête et rendu ---------- */
  function majTete() {
    var j = $('#jeu');
    j.className = (jourParis().slice(5, 7) === '12' ? 'noel' : '') + (E.tiroir ? ' tiroir' : '');
    /* Pendant un tirage de reroll ou un achat (compteur, échange) : le solde une fois payé, sans attendre le serveur
       (après l'achat : jusqu'à l'arrivée du vrai solde, pour ne pas revoir l'ancien un instant) */
    var S = E.srv, aff = E.tir && E.tir.etat !== 'fini' ? E.tir.aff : S && (S.etat === 'attente' || (solde() === S.s0 && Date.now() - S.tf < 4000)) ? S.aff : -1;
    $('#soldeTxt').textContent = aff >= 0 ? nf(aff) : soldeFmt();
    $('#panierNb').textContent = nbPanier();
    $('#compteEtat').textContent = estVip() ? nomGrade() + ' · connecté par Steam' : 'Connecté par Steam';
    $('#compteI').textContent = initiale();
    $('#compteNom').textContent = DATA.player && DATA.player.name || 'Joueur';
    var b = DATA.brand || {}, m = $('.marque');
    if (m) {
      if (b.name) $('b', m).textContent = b.name;
      if (typeof b.sub === 'string') $('small', m).textContent = b.sub;
      if (DATA.logo && /^(https?:|asset:|data:)/.test(String(DATA.logo))) $('img', m).src = DATA.logo;
    }
  }
  var avaitTiroir = false;
  function tout() {
    var admJ = document.querySelector('.adm-j'), admHaut = admJ ? admJ.scrollTop : 0; /* la liste des joueurs garde sa position */
    majTete();
    rendrePage();
    if (admHaut) { admJ = document.querySelector('.adm-j'); if (admJ) admJ.scrollTop = admHaut; }
    rendreCote();
    rendreTiroir();
    rendreModale();
    var bloque = !!(E.tiroir || modaleOuverte());
    if (bloque && !avaitTiroir) call('SetOverlays', false);
    avaitTiroir = bloque;
    if (!bloque) scheduleTiles();
    if (E.ouv) prevoirRoues();
  }

  function toast(msg, extra, err) {
    var d = document.createElement('div');
    d.className = err ? 'toast err' : 'toast';
    d.innerHTML = ic(err ? 'x' : 'check') + '<span>' + msg + '</span>' + (extra || '');
    $('#toasts').appendChild(d);
    setTimeout(function () { if (d.parentNode) d.parentNode.removeChild(d); }, 5000);
  }
  function fermerCarte() { if (E.carteOuverte) { E.carteOuverte = false; call('ClosePreviewCard'); } }
  function focusSlot() {
    var c = catVue();
    if (!c || !c.sims) return;
    var s = slotCourant(c);
    call('FocusSlot', s && s.focus ? s.focus : 'body');
  }
  function allerVue(v) {
    if (CAT[v] && CAT[v].weapons) {
      if (E.vue === 'inventaire') { ACT.invFiltre('armes-perm'); return; }
      v = 'inventaire'; E.invFiltre = 'armes-perm';
    }
    if (E.vue !== v) {
      var avant = catVue(), apres = v === 'inventaire' ? CAT[E.invFiltre] : CAT[v];
      fermerCarte();
      if (avant && !avant.weapons && !(apres && apres.sims && avant.sims)) {
        if (avant.sims) call('TryOn', 0, 0);
        E.apercu = null;
      }
      E.vue = v;
      E.slot = 'tout';
      E.caisse = null;
      E.amelio = null;
      tirOublier();
      $('#page').scrollTop = 0;
      call('SetScroll', 0);
      if (apres && apres.sims) { envoyerEssais(); focusSlot(); }
      if (v === 'inventaire' && E.invFiltre === 'armes-perm') call('RequestWeapons');
    }
    if (v !== 'recherche' && E.q) { E.q = ''; $('#q').value = ''; }
  }
  function ajouterPanier(id) {
    var p = P(id);
    if (!p) return false;
    E.panier[id] = p.q ? (E.panier[id] || 0) + 1 : 1;
    return true;
  }
  function idAppoint() { var a = E.appoint; return a && typeof a === 'object' ? a.id : a; }
  function envoyerPanier() {
    var a = idAppoint();
    if (a !== null && a !== undefined && E.panier[a] !== 1) E.appoint = null;
    call('CartSet', JSON.stringify({ panier: E.panier, duree: E.duree, appoint: E.appoint }));
  }
  function acheterSuivant() {
    while (E.chaine.length && POSS[E.chaine[0]]) E.chaine.shift();
    if (!E.chaine.length || Date.now() - E.chaineT > 120000) { E.chaine = []; return; }
    var it = A[E.chaine[0]];
    if (!it || prixDe(it).prix > solde() || verrou(it)) { E.chaine = []; return; }
    E.chaineT = Date.now();
    call('ConfirmBuy', it.id);
  }

  /* ---------- Actions ---------- */
  var ACT = {
    rien: function () { },
    vue: function (v) {
      E.tiroir = null;
      /* Déjà dans Caisse mystère, sur la fiche d'une caisse : le menu ramène à la liste */
      if (v === 'caisses' && E.vue === 'caisses' && E.caisse !== null) { ACT.caisse(''); return; }
      /* Pareil pour la fiche d'un reroll */
      if (v === 'reroll' && E.vue === 'reroll' && E.amelio) { ACT.amelio(''); return; }
      allerVue(v);
    },
    slot: function (v) { E.slot = v; focusSlot(); $('#page').scrollTop = 0; call('SetScroll', 0); },
    budget: function () { E.budget = !E.budget; },
    invFiltre: function (v) {
      if (E.invFiltre === v) return;
      var avant = catVue();
      fermerCarte();
      E.invFiltre = v; E.slot = 'tout';
      var apres = catVue();
      if (avant && avant.sims && !(apres && apres.sims)) { call('TryOn', 0, 0); E.apercu = null; }
      if (apres && apres.sims) { envoyerEssais(); focusSlot(); }
      if (v === 'armes-perm') call('RequestWeapons');
      $('#page').scrollTop = 0; call('SetScroll', 0);
    },
    essayer: function (v) {
      var it = A[v];
      if (!it || it.isCase) return;
      if (it.cardImg) { ACT.modale(v); return; }
      var c = catOf(it), s = slotOfItem(it), ici = c && (E.vue === c.id || (E.vue === 'inventaire' && E.invFiltre === c.id));
      if (c && !ici && E.vue !== 'inventaire' && E.vue !== 'recherche' && E.vue !== 'accueil') return;
      if (c && !ici) { E.tiroir = null; allerVue(c.id); }
      if (s) {
        if (estEssaye(it.id)) { ACT.retirerEssai(v); return; }
        E.essais = E.essais.filter(function (e) { var x = A[e.id], s2 = x && slotOfItem(x); return !s2 || s2.key !== s.key; });
        var o = (POSS[it.id] || [])[0];
        E.essais.push({ id: it.id, pid: o ? o.pid : 0 });
        envoyerEssais();
        return;
      }
      E.apercu = it.id;
      call('PreviewItem', it.id);
    },
    modale: function (v) { if (A[v] && A[v].cardImg) { fermerCarte(); E.modal = A[v].id; } },
    fermerModale: function () { if (E.test) E.test = null; else { E.fiche = null; E.modal = null; } },
    fiche: function (v) {
      if (!P(v)) return;
      fermerCarte();
      E.fiche = +v; E.ficheTout = false; E.modal = null; E.test = null;
      if (AVIS[v] === undefined || AVIS[v] === false) {
        if (GM) {
          AVIS[v] = 'charge';
          call('FetchWeb', 'avis', +v);
          setTimeout(function () { if (AVIS[v] === 'charge') { AVIS[v] = false; if (!E.closing) tout(); } }, 20000);
        } else AVIS[v] = false;
      }
    },
    ficheTout: function () { E.ficheTout = true; },
    noelLien: function (v) {
      var m = /^#\/categorie\/([\w-]+)/.exec(v || ''), n = /^#\/produit\/(\d+)/.exec(v || '');
      if (m && rayon(m[1])) { E.tiroir = null; allerVue(m[1]); }
      else if (n && P(n[1])) ACT.fiche(n[1]);
      else if (v === '#/panier') E.tiroir = 'panier';
      else call('OpenLink', SITE + (/^#\/[\w\/-]*$/.test(v || '') ? v : ''));
    },
    testerGo: function (v) {
      E.test = null;
      if (!GM) { toast('Les essais se lancent en jeu.'); return; }
      call('TestProduct', +v);
      toast('Demande d’essai envoyée…');
    },
    annulerTest: function () { E.test = null; },
    tri: function (v) { E.tri = v === 'promo' || v === 'asc' || v === 'desc' ? v : 'reco'; },
    retirerEssai: function (v) { E.essais = E.essais.filter(function (e) { return String(e.id) !== String(v); }); envoyerEssais(); },
    viderEssais: function () {
      var c = catVue();
      if (c && !c.sims) { E.apercu = null; fermerCarte(); return; }
      E.essais = []; envoyerEssais();
    },
    equiper: function (v) { call('EquipToggle', +v || v); },
    acheter: function (v) { var it = A[v]; E.modal = null; if (it) call('ConfirmBuy', it.id); },
    acheterSel: function () {
      E.chaine = aAcheter();
      E.chaineT = Date.now();
      acheterSuivant();
    },
    caisseVoir: function (v) { ACT.caisse(v); },
    contenu: function (v) { var o = OWN[v]; if (o) ACT.caisse(o.id); },
    ouvrirCaisse: function (v) { var o = OWN[v]; if (o) { ACT.caisse(o.id); lancer(o.id, 1); } },
    caisse: function (v) {
      var it = v !== null && v !== '' ? A[+v || v] : null;
      if (E.vue !== 'caisses') allerVue('caisses');
      var id = it && it.isCase ? it.id : null;
      if (id !== E.caisse) { E.caisse = id; E.qte = 1; $('#page').scrollTop = 0; call('SetScroll', 0); }
    },
    amelio: function (v) {
      var a = v && v !== 'choix' ? amelioDe(v) : null;
      if (E.vue !== 'reroll') allerVue('reroll');
      var id = v === 'choix' ? 'choix' : a ? String(a.id) : null;
      if (id !== E.amelio) {
        tirOublier(); chxOublier();
        E.amelio = id; $('#page').scrollTop = 0; call('SetScroll', 0);
        if ((a && amDansPage(a)) || id === 'choix') call('AmelioDemande');
      }
    },
    chxType: function (v) { if (chxAttente()) return; chxOublier(); chxEtat().typ = String(v); },
    chxArme: function (v) { if (chxAttente()) return; chxOublier(); E.amArme = String(v); },
    chxLancer: function () { chxLancer(); },
    chxOk: function () { chxOublier(); },
    amArme: function (v) { if (tirEnCours() || srvAttente()) return; tirOublier(); E.amArme = String(v); },
    amPage: function (v) { if (!tirEnCours()) E.amPg = Math.max(0, Math.floor(+v) || 0); },
    amLancer: function () { tirLancer(); },
    amGarder: function () { tirOublier(); },
    admOuvrir: function () { var D = admEtat(); D.ouvert = !D.ouvert; D.conf = null; if (D.ouvert) { D.msg = null; call('AmelioAdmin', 'liste', 0, ''); admVeille(); } },
    admListe: function () { if (!admAttente()) call('AmelioAdmin', 'liste', 0, ''); },
    admJ: function (v) { var D = admEtat(); D.sel = String(v || ''); D.conf = null; },
    admTri: function (v) { admEtat().tri = v === 'payes' ? 'payes' : 'nom'; var b = document.querySelector('.adm-j'); if (b) b.scrollTop = 0; },
    admN: function (v) { var D = admEtat(); D.n = Math.max(1, Math.min(100, Math.floor(+v) || 1)); D.conf = null; },
    admDo: function (v) {
      var D = admEtat(), k = String(v), j = admJoueur(D.sel);
      if (['donner', 'retirer', 'tous', 'hasard'].indexOf(k) < 0 || admAttente()) return;
      if ((k === 'donner' || k === 'retirer') && !j) return;
      if (!admConf(k)) {
        D.conf = { k: k, t: Date.now() };
        setTimeout(function () { var X = admEtat(); if (X.conf && X.conf.k === k && !admConf(k)) { X.conf = null; if (!E.closing) tout(); } }, 5200);
        return;
      }
      D.conf = null; D.msg = null; D.attente = Date.now();
      call('AmelioAdmin', k, D.n, j ? 'j' + j.s : ''); /* préfixe : un texte fait que de chiffres arriverait au Lua en nombre */
      setTimeout(function () { var X = admEtat(); if (X.attente && Date.now() - X.attente >= 10000) { X.attente = 0; X.msg = { ok: false, txt: 'Le serveur ne répond pas : réessaie.' }; if (!E.closing) tout(); } }, 10100);
    },
    svCompteur: function () { var w = amArme(E.amArme); if (w && !w.h && !aCompteur(w)) srvLancer('compteur', w.c, ''); },
    echDe: function (v) { if (srvAttente()) return; srvOublier(); E.echDe = String(v); if (E.echVers === E.echDe) E.echVers = null; },
    echVers: function (v) { if (srvAttente()) return; srvOublier(); E.echVers = E.echVers === String(v) ? null : String(v); },
    echPage: function (v) { var m = String(v).split('|'); if (!srvAttente() && E.svPg) E.svPg[m[0] === 'vers' ? 'vers' : 'de'] = Math.max(0, Math.floor(+m[1]) || 0); },
    echLancer: function () { echLancer(); },
    amPorter: function (v) {
      var m = String(v).split('|'), x = amCouleur(m[1]);
      if (!AMS || !x || !x.o || tirEnCours()) return;
      var cle = m[0] === 'flamme' ? 'flEq' : 'trEq', id = AMS[cle] === x.id ? '' : x.id;
      AMS[cle] = id; /* tout de suite à l'écran : le Lua renvoie ensuite l'état du serveur */
      call('AmelioAction', 'porter', m[0], id);
    },
    cmQte: function (v) { E.qte = Math.max(1, Math.min(QTE_MAX, Math.floor(+v) || 1)); },
    rapide: function () { E.rapide = !E.rapide; },
    lancer: function (v) { lancer(+v || v, E.qte); },
    passer: function () { if (E.ouv && E.ouv.etat === 'roule') { if (E.ouv.lua) call('CaseSpinSkip'); else window.AShopCaseFin(); } },
    fermerOuv: function () { if (E.ouv && E.ouv.etat !== 'roule') fermerOuv(); },
    rouvrir: function () { var o = E.ouv; if (o && o.etat === 'fini') lancer(o.id, o.qte); },
    voirInv: function () { fermerOuv(); E.invFiltre = 'tout'; allerVue('inventaire'); },
    rechargerCaisse: function (v) { var it = A[v], q = E.ouv ? E.ouv.qte : E.qte; fermerOuv(); E.tiroir = 'recharge'; E.arg = { besoin: it ? devis(it, q).total - solde() : 0 }; },
    vendre: function (v) { call('ConfirmSell', +v || v); },
    param: function (v) { var m = String(v).split('|'); call('EditParam', +m[0] || m[0], m.slice(1).join('|')); },
    extra: function (v) { var m = String(v).split('|'); call('ExtraOption', +m[0] || m[0], m.slice(1).join('|')); },
    armeEq: function (v) { call('WeaponAction', v); },
    /* Caisse Couteaux CS */
    caisseCS: function () {
      if (E.vue !== 'caisses') allerVue('caisses');
      if (E.caisse !== 'cs') { E.caisse = 'cs'; E.qte = 1; $('#page').scrollTop = 0; call('SetScroll', 0); }
      if (!DATA.weaponsLoaded) call('RequestWeapons');
    },
    ouvrirCS: function () { csOuvrir(); },
    passerCS: function () { var o = E.cs; if (o && o.etat === 'roule') csFini(o); },
    fermerCS: function () { if (E.cs && E.cs.etat !== 'roule' && E.cs.etat !== 'achat') csFermer(); },
    sortirCS: function () { var o = E.cs; if (o && o.etat === 'fini' && !o.sorti) { o.sorti = true; call('WeaponAction', o.gagne.c); } },
    rechargerCS: function () { var b = csPrix() - solde(); csFermer(); E.tiroir = 'recharge'; E.arg = { besoin: b > 0 ? b : 0 }; },
    armesF: function (v) { E.armesF = v; },
    recharger: function () { E.tiroir = 'recharge'; E.arg = null; },
    rechargerPour: function (v) { var it = A[v]; E.tiroir = 'recharge'; E.arg = { besoin: it ? prixDe(it).prix - solde() : 0 }; },
    rechargerSel: function () { E.tiroir = 'recharge'; E.arg = { besoin: totalSel() - solde() }; },
    rechargerPack: function (v) {
      if (ajouterPanier(v)) envoyerPanier();
      E.tiroir = null;
      call('OpenLink', DATA.storeLink || SITE);
      toast('Pack ajouté à ton panier : le site s’ouvre dans l’overlay Steam.');
    },
    tiroir: function (v) { E.tiroir = v; E.arg = null; fermerCarte(); },
    fermerTiroir: function () { E.tiroir = null; E.arg = null; },
    fermer: function () { demanderFermeture(); },
    afk: function () { call('GoAFK'); },
    site: function () { call('OpenLink', SITE); },
    ajouter: function (v) {
      var p = P(v);
      if (!ajouterPanier(v)) return;
      envoyerPanier();
      toast('<b>' + esc(nomP(p)) + '</b> ajouté au panier, aussi sur le site.', '<button class="btn btn-s btn-sm" data-a="tiroir" data-v="panier">Voir le panier</button>');
    },
    retirerPanier: function (v) { delete E.panier[v]; envoyerPanier(); },
    qte: function (v) {
      var m = String(v).split(':'), id = m[0], n = (E.panier[id] || 0) + (+m[1]);
      if (n <= 0) delete E.panier[id]; else E.panier[id] = n;
      envoyerPanier();
    },
    duree: function (v) { E.duree = v === 'an' ? 'an' : 'mois'; envoyerPanier(); },
    payer: function () {
      if (!nbPanier()) return;
      call('OpenLink', SITE);
      toast('Le site s’ouvre dans l’overlay Steam, avec ton panier.');
    },
    tester: function (v) {
      var p = P(v);
      if (!p || !testable(p)) return;
      fermerCarte();
      E.test = +v;
    }
  };

  /* ---------- Ouverture et fermeture ---------- */
  var minuteurPret = null, minuteurFin = null;
  function demanderFermeture() {
    if (E.closing) return;
    E.closing = true;
    call('SetOverlays', false);
    fermerCarte();
    E.modal = null; E.fiche = null; E.test = null;
    rendreModale();
    document.body.classList.remove('open');
    document.body.classList.add('closing');
    clearTimeout(minuteurFin);
    minuteurFin = setTimeout(function () { call('CloseMenu'); }, 180);
  }
  window.AShopShow = function () {
    clearTimeout(minuteurPret); clearTimeout(minuteurFin);
    E.closing = false; E.windowReady = false; E.tiroir = null; E.arg = null; E.q = ''; E.essais = []; E.apercu = null; E.carteOuverte = false; E.modal = null; E.fiche = null; E.ficheTout = false; E.test = null; E.chaine = [];
    fermerOuv(); csFermer(); E.caisse = null; E.qte = 1; tirOublier();
    $('#q').value = '';
    call('FetchWeb', 'jeu', 0);
    call('FetchWeb', 'cat', 0);
    allerVue('accueil');
    $('#toasts').innerHTML = '';
    document.body.classList.remove('closing');
    document.body.classList.add('open');
    tout();
    minuteurPret = setTimeout(function () { E.windowReady = true; collectTiles(); }, 600);
  };
  window.AShopClose = function () {
    E.closing = true; E.windowReady = false;
    clearTimeout(minuteurPret);
    document.body.classList.remove('open');
    document.body.classList.add('closing');
  };
  window.AShopUpdate = function (d) {
    if (!d || !d.categories) return;
    DATA = d;
    construire();
    if (E.vue !== 'accueil' && E.vue !== 'inventaire' && E.vue !== 'recherche' && E.vue !== 'caisses' && E.vue !== 'reroll' && !RAY[E.vue] && !CAT[E.vue]) E.vue = 'accueil';
    var avant = E.essais.length;
    E.essais = E.essais.filter(function (e) { return A[e.id]; }).map(function (e) {
      var o = (POSS[e.id] || [])[0];
      return { id: e.id, pid: o ? o.pid : 0 };
    });
    if (E.apercu !== null && !A[E.apercu]) E.apercu = null;
    if (E.essais.length !== avant && catVue() && catVue().sims) envoyerEssais();
    if (E.chaine.length) acheterSuivant();
    tout();
  };
  window.AShopSyncEquip = function (m) {
    if (!m || typeof m !== 'object') return;
    (DATA.owned || []).forEach(function (o) { if (m.hasOwnProperty(String(o.pid))) o.equipped = !!m[o.pid]; });
    construire();
    tout();
  };
  window.AShopSyncWeapons = function (w) {
    DATA.weapons = w && w.length !== undefined ? w : (w && w.weapons) || [];
    DATA.weaponsLoaded = true;
    tout();
  };
  /* Résultat d'un essai gratuit (réponse du serveur) */
  window.AShopTestResult = function (ok, msg) {
    toast(esc(msg || (ok ? 'Essai lancé.' : 'Essai impossible pour l’instant.')), '', !ok);
    if (!E.closing) tout();
  };
  /* ---------- Liste des produits en direct (api/boutique-jeu.json du site) ----------
     Lue en JSON seulement (jamais exécutée) et vérifiée champ par champ dans un objet neuf : identifiants numériques,
     prix > 0, rayons connus, images https de sunsetgames.fr, textes bornés (et toujours échappés à l'affichage).
     Produits, listes, calendrier de l'Avent, packs de Suncoins : tout ou rien. S'il manque quoi que ce soit, la copie
     figée à l'assemblage reste en place, sans message. Tableau VIP, essais, fiches : la copie figée remplace la partie fausse. */
  var RE_IMG = /^https:\/\/sunsetgames\.fr\/[^\s"'<>\\]*$/;
  function lireJeu(j) {
    var TS = Object.prototype.toString;
    function non() { throw new Error('jeu'); }
    function ob(x) { if (TS.call(x) !== '[object Object]') non(); return x; }
    function li(x, max) { if (TS.call(x) !== '[object Array]' || x.length > max) non(); return x; }
    function tx(x, max, vide) { if (typeof x !== 'string' || x.length > max || (!vide && !x)) non(); return x; }
    function nb(x, min, max) { if (typeof x !== 'number' || !isFinite(x) || x < min || x > max) non(); return x; }
    function nt(x) { return typeof x === 'string' ? tx(x, 20) : nb(x, 0, 1e6); }
    function id(x) { if ((typeof x !== 'number' && typeof x !== 'string') || !/^[1-9]\d{0,8}$/.test(String(x))) non(); return +x; }
    function img(x) { if (typeof x !== 'string' || x.length > 300 || !RE_IMG.test(x)) non(); return x; }
    function cles(o, f) { var r = {}, k = Object.keys(ob(o)); li(k, 2000).forEach(function (c) { r[id(c)] = f(o[c]); }); return r; }
    function textes(o, max) { return cles(o, function (v) { return tx(v, max, 1); }); }
    function rayonOk(r) { if (!rayon(r)) non(); return r; }
    function part(f, defaut) { try { return f(); } catch (e) { return defaut; } }
    ob(j);
    var p = {}, kp = li(Object.keys(ob(j.p)), 1000);
    if (!kp.length) non();
    kp.forEach(function (k) {
      var x = ob(j.p[k]), i = id(x.id);
      if (String(i) !== k || !rayon(x.cat) || x.cat === 'fidelite') non();
      var o = { id: i, nom: tx(x.nom, 120), prix: nb(x.prix, 0.01, 9999), img: img(x.img), cat: x.cat };
      if (x.ri !== undefined) o.ri = img(x.ri);
      if (x.q === 1 || x.q === true) o.q = 1;
      if (x.ab === 1 || x.ab === true) o.ab = 1;
      if (x.v !== undefined && x.v !== null) {
        var v = ob(x.v);
        o.v = {};
        ['g', 'a', 't', 'm', 'py', 'mo'].forEach(function (c) { if (v[c] !== undefined && v[c] !== null) o.v[c] = c === 'a' ? nt(v[c]) : tx(v[c], 60, 1); });
      }
      p[i] = o;
    });
    // Listes : seuls les produits présents (et du bon rayon) restent, sans doublon
    function ids(l, cat, max) {
      var r = [], vu = {};
      li(l, max || 1000).forEach(function (x) { var i = id(x); if (p[i] && (!cat || p[i].cat === cat) && !vu[i]) { vu[i] = 1; r.push(i); } });
      return r;
    }
    function fams(l, cat) { return li(l, 40).map(function (f) { ob(f); return { t: tx(f.t, 80), n: tx(f.n, 200, 1), ids: ids(f.ids, cat) }; }); }
    var n = { p: p, suncoins: ids(j.suncoins, 'suncoins'), vip: ids(j.vip, 'vip'), argent: ids(j.argent, 'argent'), packs: ids(j.packs, 'packs'),
      armes: fams(j.armes, 'armes'), voitures: fams(j.voitures, 'voitures'), avantages: fams(j.avantages, 'avantages'),
      vedette: id(j.vedette), nouveaux: ids(j.nouveaux, null, 50), noel: {}, noelFin: j.noelFin === '' ? '' : tx(j.noelFin, 10) };
    if (n.noelFin && !/^\d{4}-\d{2}-\d{2}$/.test(n.noelFin)) non();
    // Calendrier de l'Avent : [gros, quoi, lien, remise %, produits, rayons, prix imposés, bonus des packs de Suncoins %]
    li(Object.keys(ob(j.noel)), 400).forEach(function (d) {
      var c = li(j.noel[d], 8);
      if (!/^\d{4}-\d{2}-\d{2}$/.test(d) || c.length !== 8) non();
      if (!/^(#\/[\w\/-]{0,150})?$/.test(tx(c[2], 160, 1))) non();
      n.noel[d] = [tx(c[0], 40, 1), tx(c[1], 200, 1), c[2], nb(c[3], 0, 100), li(c[4], 300).map(id), li(c[5], 20).map(rayonOk),
        cles(c[6], function (v) { return nb(v, 0.01, 9999); }), nb(c[7], 0, 1000)];
    });
    // Packs de Suncoins : [id, base, bonus normal, vedette, drapeau]
    n.sc = li(j.sc, 20).map(function (s) {
      if (li(s, 5).length !== 5) non();
      return [id(s[0]), nb(s[1], 1, 1e7), nb(s[2], 0, 1e7), s[3] ? 1 : 0, tx(s[4], 60, 1)];
    });
    n.pop = { ids: ids(ob(j.pop).ids, null, 50), ph: textes(j.pop.ph, 160) };
    // Parties d'affichage : si l'une est fausse, celle de la copie figée reste
    n.fiche = part(function () {
      var F = ob(j.fiche);
      return { ph: textes(F.ph, 300), dg: cles(F.dg, nt),
        st: cles(F.st, function (v) { if (li(v, 3).length !== 3) non(); return [nt(v[0]), nt(v[1]), tx(v[2], 40, 1)]; }),
        pk: cles(F.pk, function (v) {
          ob(v);
          return { e: tx(v.e, 80, 1), a: tx(v.a, 300, 1), c: li(v.c, 30).map(function (c) { li(c, 2); return [tx(c[0], 100), c[1] === undefined || c[1] === null ? '' : tx(c[1], 200, 1)]; }) };
        }) };
    }, WEB.fiche);
    n.vipt = part(function () {
      var V = ob(j.vipt);
      function cel(v) { return v === null || typeof v === 'boolean' ? v : typeof v === 'number' ? nb(v, -1e9, 1e9) : tx(v, 120, 1); }
      function ligne(l) { li(l, 8); if (typeof l[0] !== 'string') non(); return l.map(cel); }
      function mots(l) { return li(l, 60).map(function (x) { return tx(x, 120); }); }
      return {
        paliers: li(V.paliers, 6).map(function (x) {
          ob(x);
          if (!/^#[0-9a-f]{3,8}$/i.test(tx(x.c, 9))) non();
          return { id: id(x.id), r: nb(x.r, 0, 99), c: x.c, ac: tx(x.ac, 120, 1), dr: tx(x.dr, 60, 1), eq: tx(x.eq, 40, 1), ve: x.ve ? 1 : 0 };
        }),
        lignes: li(V.lignes, 60).map(ligne), cadeau: V.cadeau === null ? null : ligne(V.cadeau), inclus: mots(V.inclus), horsEssai: mots(V.horsEssai)
      };
    }, WEB.vipt);
    n.essai = part(function () { var e = ob(j.essai); return { jours: nb(e.jours, 1, 365), heures: nb(e.heures, 0, 1e4) }; }, WEB.essai);
    n.tests = part(function () {
      if (j.tests === null) return null;
      var T = ob(j.tests);
      function un(x) { ob(x); return { parJour: nb(x.parJour, 0, 1000), secondes: nb(x.secondes, 1, 36000), regles: li(x.regles, 20).map(function (r) { return tx(r, 300); }) }; }
      return { cats: li(T.cats, 10).map(rayonOk), h: nb(T.h, 0, 1e4), v: un(T.v), a: un(T.a) };
    }, WEB.tests);
    return n;
  }
  /* Données du site (catalogue vivant, liste des produits, avis) récupérées par le Lua */
  window.AShopWeb = function (kind, id, txt) {
    var j = null;
    if (typeof txt === 'string') {
      try {
        if (kind === 'cat') { var a = txt.indexOf('{'), b = txt.lastIndexOf('}'); if (a >= 0 && b > a) j = JSON.parse(txt.slice(a, b + 1)); }
        else j = JSON.parse(txt);
      } catch (e) { j = null; }
    }
    if (kind === 'cat') { if (j && typeof j === 'object') LIVE = j; }
    else if (kind === 'jeu') {
      var n = null;
      try { n = j ? lireJeu(j) : null; } catch (e) { n = null; }
      if (!n) return; // échec, délai dépassé ou JSON faux : la copie figée reste, sans message
      Object.keys(n).forEach(function (k) { WEB[k] = n[k]; });
    }
    else if (kind === 'avis') AVIS[id] = j && j.ok && j.liste && j.liste.length !== undefined ? j.liste : false;
    if (!E.closing) tout();
  };
  window.AShopPoints = function (n) {
    n = Math.floor(+n);
    POINTS = n >= 0 && n <= 99999 ? n : -1;
    if (E.vue === 'fidelite' && !E.closing) tout();
  };
  var dernierAvis = 0;
  window.AShopSyncCart = function (d) {
    if (!d || typeof d !== 'object') return;
    if (d.panier && typeof d.panier === 'object') {
      var p = {};
      Object.keys(d.panier).forEach(function (id) { var q = Math.floor(+d.panier[id]); if (q > 0 && P(id)) p[id] = q; });
      E.panier = p;
    }
    if (d.duree !== undefined) E.duree = d.duree === 'an' || d.duree === 'mois' ? d.duree : null;
    if (d.appoint !== undefined) E.appoint = d.appoint;
    if (d.ok === false && Date.now() - dernierAvis > 60000) {
      dernierAvis = Date.now();
      toast('Le site ne répond pas : ton panier est gardé ici pour l’instant.');
    }
    tout();
  };

  /* ---------- Écouteurs ---------- */
  document.addEventListener('click', function (ev) {
    var t = ev.target;
    if (t.tagName === 'SELECT' || t.tagName === 'OPTION') return;
    while (t && t !== document && !(t.getAttribute && t.getAttribute('data-a'))) t = t.parentNode;
    if (!t || t === document) return;
    if (t.disabled) return;
    var a = t.getAttribute('data-a');
    if (!ACT[a] || a === 'rien') return;
    ev.preventDefault();
    call('PlaySound', 'click');
    var el = t;
    while (el && el !== document && (' ' + el.className + ' ').indexOf(' toast ') < 0) el = el.parentNode;
    ACT[a](t.getAttribute('data-v'), t);
    if (el && el !== document && el.parentNode) el.parentNode.removeChild(el);
    if (a !== 'fermer') tout();
  });
  $('#q').addEventListener('input', function () {
    E.q = this.value;
    if (E.q.trim()) { if (E.vue !== 'recherche') { allerVue('recherche'); E.q = this.value; } E.tiroir = null; }
    else if (E.vue === 'recherche') E.vue = 'accueil';
    tout();
  });
  document.addEventListener('keydown', function (ev) {
    var k = ev.keyCode;
    if (ev.key !== 'Escape' && k !== 27 && ev.key !== 'F1' && k !== 112) return;
    ev.preventDefault();
    if (E.ouv && (ev.key === 'Escape' || k === 27)) { if (E.ouv.etat === 'roule') ACT.passer(); else ACT.fermerOuv(); tout(); return; }
    if (E.cs) { if (E.cs.etat === 'roule') ACT.passerCS(); else ACT.fermerCS(); tout(); return; }
    if (modaleOuverte()) ACT.fermerModale();
    else if (E.carteOuverte) fermerCarte();
    else if (E.tiroir) E.tiroir = null;
    else if (E.q && (ev.key === 'Escape' || k === 27)) { E.q = ''; $('#q').value = ''; if (E.vue === 'recherche') E.vue = 'accueil'; }
    else { demanderFermeture(); return; }
    tout();
  });
  $('#page').addEventListener('scroll', function () {
    call('SetScroll', Math.round(this.scrollTop));
    if ($('#previewZone')) scheduleTiles();
  });
  window.addEventListener('resize', scheduleTiles);
  try { if (document.fonts && document.fonts.ready) document.fonts.ready.then(scheduleTiles); } catch (e) { /* pas de document.fonts */ }
  document.addEventListener('error', function (ev) {
    var t = ev.target;
    if (!t || (t.tagName !== 'IMG' && t.tagName !== 'VIDEO')) return;
    // Image du site : on retente une fois avec l'image d'origine, et on s'en souvient pour les rendus suivants
    // Image d'arme d'une fiche Reroll : l'icône du jeu à la place
    var arme = t.getAttribute('data-arme');
    if (arme) { SANS_IMG[arme] = true; if (!E.closing) tout(); return; }
    var r = t.getAttribute('data-repli');
    if (r && t.getAttribute('src') !== r) { RATE[t.getAttribute('src')] = r; t.removeAttribute('data-repli'); t.src = r; return; }
    var p = t.parentNode;
    if (p && p.classList && (p.classList.contains('img') || p.classList.contains('vis') || p.classList.contains('modale-img'))) { p.classList.add('sansimg'); t.style.display = 'none'; }
    else t.style.visibility = 'hidden';
  }, true);
  var sonde = new Image();
  sonde.onerror = function () { document.body.classList.add('sanspiece'); };
  sonde.src = PIECE;

  if (!DATA || !DATA.categories) DATA = { items: [], categories: [], owned: [], weapons: [], money: { raw: 0, fmt: '0' }, player: { name: '', grade: '' } };
  construire();
  tout();
  // À minuit (heure de Paris), la promo du jour change : on redessine sans rouvrir le menu
  var jourVu = jourParis();
  setInterval(function () { var j = jourParis(); if (j !== jourVu) { jourVu = j; if (!E.closing) tout(); } }, 60000);
  if (!GM) { document.body.classList.add('open'); E.windowReady = true; }
  call('RequestData');
  call('FetchWeb', 'jeu', 0);
  call('FetchWeb', 'cat', 0);
  try { gmod.Ready(); } catch (e) { /* hors du jeu */ }
})();

</script>
</body>
</html>
]==]

