-- oink.industries
-- lua source: addons/sunseteasy_boutique_ingame/lua/autorun/client/cl_sunset_boutique_v2_html4.lua
-- Boutique en jeu : morceau 4/5 de la page (généré par faire-addon.js, ne pas modifier à la main)
SunsetBoutiqueV2HTML = SunsetBoutiqueV2HTML or {}
SunsetBoutiqueV2HTML[4] = [==[play:grid;grid-template-columns:repeat(auto-fill,minmax(10.5rem,1fr));gap:.6rem}
.cc-k{position:relative;display:flex;flex-direction:column;border-radius:.9rem;overflow:hidden;border:2px solid var(--line);background:radial-gradient(circle at 50% 45%,rgba(255,255,255,.06),transparent 65%),linear-gradient(180deg,var(--card-a),var(--card-b));box-shadow:0 .22rem 0 rgba(0,0,0,.3)}
.cc-k:after{content:"";position:absolute;left:0;right:0;bottom:0;height:.3rem;background:var(--c);box-shadow:0 0 .8rem var(--c)}
.cc-kv{position:relative;height:6.6rem}
.cc-kv:before{content:"";position:absolute;left:20%;right:20%;top:25%;bottom:15%;border-radius:50%;background:var(--c);opacity:.18;filter:blur(1.2rem)}
.cc-kv img{position:relative;display:block;width:100%;height:100%;object-fit:contain;padding:.3rem;filter:drop-shadow(0 .35rem .45rem rgba(0,0,0,.5))}
.cc-kn{padding:.1rem .6rem .7rem}
.cc-kn b{display:block;font-size:.86rem;font-weight:900;line-height:1.2;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.cc-kn span{display:block;font-size:.74rem;font-weight:800;color:var(--muted)}
.cc-k .badge{top:.4rem;left:.4rem;font-size:.62rem}
.cc-k .badge svg{width:.7rem;height:.7rem}
.cc-k.a .cc-kv,.cc-k.a .cc-kn{opacity:.45}
.cc-k.a img{filter:grayscale(.6) drop-shadow(0 .35rem .45rem rgba(0,0,0,.5))}
/* Roulette : la bande part de 50 % de la fenêtre et glisse jusqu'au couteau gagné (--x) */
.cc-ouv .roue{height:15rem}
.cc-bande{position:absolute;top:.7rem;bottom:.7rem;left:50%;display:flex;gap:.6rem;will-change:transform;transform:translateX(var(--x0));animation:cc-roule 6s cubic-bezier(.06,.62,.12,1) forwards}
@keyframes cc-roule{from{transform:translateX(var(--x0))}to{transform:translateX(var(--x))}}
.cc-rt{position:relative;flex:none;width:13rem;height:100%;border-radius:.8rem;overflow:hidden;background:radial-gradient(circle at 50% 45%,rgba(255,255,255,.07),transparent 70%),linear-gradient(180deg,rgba(255,255,255,.05),rgba(0,0,0,.25));border:1px solid rgba(255,255,255,.08)}
.cc-rt:before{content:"";position:absolute;left:5%;right:5%;bottom:-45%;height:90%;background:radial-gradient(closest-side,var(--c),transparent);opacity:.35}
.cc-rt:after{content:"";position:absolute;left:0;right:0;bottom:0;height:.4rem;background:var(--c);box-shadow:0 0 1rem var(--c)}
.cc-rt img{position:relative;display:block;width:100%;height:9rem;object-fit:contain;padding:.6rem;filter:drop-shadow(0 .4rem .5rem rgba(0,0,0,.55))}
.cc-rt b{position:relative;display:block;text-align:center;font-size:.8rem;font-weight:900;padding:0 .4rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.cc-rt span{position:relative;display:block;text-align:center;font-size:.72rem;font-weight:800;color:var(--muted)}
.cc-info-r{display:flex;align-items:center;gap:.4rem;font-size:.82rem;font-weight:800;color:var(--muted)}
.cc-info-r svg{width:1.1rem;height:1.1rem;color:var(--green)}
.cc-info-r b{color:var(--green);font-weight:900}
/* Résultat */
.cc-res{position:relative;flex:1;display:grid;grid-template-columns:1.2fr 1fr;align-items:center;gap:1.5rem;min-height:0}
.cc-res-v{position:relative;height:100%;min-height:20rem;display:flex;align-items:center;justify-content:center;overflow:hidden}
.cc-res-v .cm-rayons{width:34rem;height:34rem;margin:-17rem 0 0 -17rem;opacity:.35}
.cc-res-v img{position:relative;width:26rem;height:26rem;max-width:100%;object-fit:contain;filter:drop-shadow(0 1rem 1.2rem rgba(0,0,0,.6)) drop-shadow(0 0 2rem var(--c));animation:rr-pop .5s}
.cc-res-i .sur{color:var(--c)}
.cc-res-i h2{font-family:var(--display);font-weight:400;font-size:3rem;line-height:1.02;margin:.2rem 0 .1rem;text-shadow:0 .2rem 0 rgba(0,0,0,.35)}
.cc-res-i h4{font-size:1.4rem;font-weight:900;color:var(--muted);margin:0}
.cc-rpill{display:inline-flex;align-items:center;gap:.45rem;margin-top:.9rem;padding:.35rem 1rem;border-radius:99rem;font-family:var(--display);font-weight:400;font-size:1.2rem;letter-spacing:.04em;text-transform:uppercase;color:#fff;background:var(--c);box-shadow:0 .25rem 0 rgba(0,0,0,.35),0 0 1.4rem var(--c)}
.cc-lignes{display:flex;flex-direction:column;gap:.45rem;margin-top:1.1rem;font-size:.9rem;font-weight:800;color:var(--muted)}
.cc-lignes span{display:flex;align-items:center;gap:.45rem}
.cc-lignes svg{width:1.05rem;height:1.05rem;color:var(--green);flex:none}
.cc-lignes .an svg{color:var(--gold)}
.cc-res-a{display:flex;flex-wrap:wrap;gap:.6rem;margin-top:1.3rem}

/* Accueil : « Nouveau en jeu » (Caisse Couteaux CS, Reroll), bandeaux larges cliquables */
.nvj-l{display:grid;grid-template-columns:repeat(auto-fit,minmax(28rem,1fr));gap:1rem}
.nvj{position:relative;display:grid;grid-template-columns:11rem 1fr auto;align-items:center;gap:1.1rem;min-height:8.6rem;padding:.6rem 1.3rem .6rem .8rem;border-radius:1.4rem;text-align:left;overflow:hidden;background:linear-gradient(180deg,var(--card-a),var(--card-b));border:2px solid var(--line);box-shadow:0 .3rem 0 rgba(0,0,0,.3);transition:transform .15s,border-color .15s}
.nvj:before{content:"";position:absolute;left:-12%;top:-40%;width:55%;height:180%;background:radial-gradient(closest-side,var(--c),transparent);opacity:.26;pointer-events:none;transition:opacity .15s}
.nvj:after{content:"";position:absolute;left:0;top:0;bottom:0;width:.35rem;background:var(--c);box-shadow:0 0 1rem var(--c)}
.nvj:hover{transform:translateY(-.2rem);border-color:var(--c)}
.nvj:hover:before{opacity:.42}
.nvj-vis{position:relative;display:block;height:7.6rem}
.nvj:hover .cc-evt{transform:translateY(-.25rem) scale(1.05)}
.nvj-pile img{height:80%;top:10%}
.nvj-pile img.g{height:60%;top:24%;transform:translateX(-50%) translateX(-58%) rotate(-16deg)}
.nvj-pile img.d{height:60%;top:24%;transform:translateX(-50%) translateX(58%) rotate(16deg)}
.nvj-t{position:relative;display:flex;flex-direction:column;gap:.2rem;min-width:0}
.nvj-sur{display:flex;align-items:center;gap:.45rem;font-family:var(--display);font-weight:400;font-size:.76rem;letter-spacing:.06em;text-transform:uppercase;color:var(--c)}
.nvj-sur i{font-style:normal;padding:.1rem .5rem;border-radius:99rem;background:var(--pink);color:#fff;font-size:.66rem;box-shadow:0 0 .7rem rgba(255,61,79,.5)}
.nvj-t b{font-family:var(--display);font-weight:400;font-size:1.65rem;line-height:1.05;text-shadow:0 .15rem 0 rgba(0,0,0,.35)}
.nvj-t>span{font-size:.84rem;font-weight:700;color:var(--muted);line-height:1.3}
.nvj-t>span.nvj-sur{color:var(--c);font-size:.76rem}
.nvj-t>span.nvj-coll{display:flex;align-items:center;gap:.35rem;margin-top:.15rem;font-weight:900;color:var(--green)}
.nvj-coll svg{width:.95rem;height:.95rem}
.nvj-a{position:relative;display:flex;flex-direction:column;align-items:center;gap:.55rem}
.nvj-a .cmh-prix s{text-decoration:none;margin-right:.1rem}
.nvj:hover .cmh-prix{background:var(--c);color:#14090a}
/* Caisse Couteaux CS : « Zéro doublon garanti » (fiche) et rappel sur la carte de la liste */
.cc-garantie{display:flex;align-items:center;gap:.8rem;max-width:42rem;margin-top:.8rem;padding:.65rem 1rem;border-radius:1rem;background:linear-gradient(90deg,rgba(150,232,106,.16),rgba(150,232,106,.05));border:2px solid var(--green);box-shadow:0 0 1.2rem rgba(150,232,106,.15)}
.cc-garantie>svg{width:2.1rem;height:2.1rem;flex:none;color:var(--green);filter:drop-shadow(0 0 .45rem rgba(150,232,106,.55))}
.cc-garantie b{display:block;font-family:var(--display);font-weight:400;font-size:1.2rem;line-height:1.1;letter-spacing:.02em;color:var(--green);text-shadow:0 .12rem 0 rgba(0,0,0,.35)}
.cc-garantie span{display:block;margin-top:.1rem;font-size:.84rem;font-weight:700;line-height:1.3;color:var(--text)}
.cc-garantie strong{color:var(--green);font-weight:900}
.cmh-sd{position:absolute;top:.6rem;right:.45rem;z-index:2;display:inline-flex;align-items:center;gap:.25rem;padding:.16rem .55rem .16rem .4rem;border-radius:99rem;font-family:var(--display);font-weight:400;font-size:.7rem;letter-spacing:.04em;text-transform:uppercase;color:#12330a;background:var(--green);box-shadow:0 0 .8rem rgba(150,232,106,.45)}
.cmh-sd svg{width:.85rem;height:.85rem}

/* ---------- En jeu ---------- */
#win{opacity:0}
body.open #win{opacity:1;transition:opacity .18s}
body.closing #win{opacity:0;transition:opacity .18s}
.toast{animation:none}
.vis.sombre{background:rgba(0,0,0,.35)}
.vis img.ci{position:relative;max-width:90%;max-height:90%;object-fit:contain}
.rang .vis{flex:none;width:4.2rem;height:3.2rem;border-radius:.5rem;background:rgba(0,0,0,.3);cursor:default}
.rang .vis>svg.ico{width:2rem;height:2rem}
</style>
</head>
<body>
<svg width="0" height="0" style="position:absolute" aria-hidden="true">
<symbol id="i-accueil" viewBox="0 0 24 24"><path d="M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10"/></symbol>
<symbol id="i-chapeau" viewBox="0 0 24 24"><path d="M7 15V6h10v9M7 12h10M3 15h18v3H3z"/></symbol>
<symbol id="i-visage" viewBox="0 0 24 24"><path d="M4 8c3-2 13-2 16 0v4c0 4-4 8-8 8s-8-4-8-8zM8 12h2.5M13.5 12H16M10 16h4"/></symbol>
<symbol id="i-lunettes" viewBox="0 0 24 24"><circle cx="7.5" cy="13.5" r="3.5"/><circle cx="16.5" cy="13.5" r="3.5"/><path d="M11 13.5h2M4 13L2.5 8M20 13l1.5-5"/></symbol>
<symbol id="i-cou" viewBox="0 0 24 24"><path d="M6 3c0 7 2.5 10 6 10s6-3 6-10M12 13v2"/><circle cx="12" cy="18" r="2.5"/></symbol>
<symbol id="i-dos" viewBox="0 0 24 24"><path d="M7 9a5 5 0 0110 0v10a2 2 0 01-2 2H9a2 2 0 01-2-2zM9.5 13h5v4h-5zM10 4h4"/></symbol>
<symbol id="i-autres" viewBox="0 0 24 24"><path d="M12 3l2.5 6.5L21 12l-6.5 2.5L12 21l-2.5-6.5L3 12l6.5-2.5z"/></symbol>
<symbol id="i-caisse" viewBox="0 0 24 24"><path d="M3 8.5l9-5 9 5v7l-9 5-9-5zM3 8.5l9 5 9-5M12 13.5v7"/></symbol>
<symbol id="i-eclair" viewBox="0 0 24 24"><path d="M13 3L5 14h6l-1 7 8-11h-6z"/></symbol>
<symbol id="i-arme" viewBox="0 0 24 24"><path d="M3 7h17v4h-8l-1 3H8l-1 5H4l1.5-8H3zM20 8.5h1.5"/></symbol>
<symbol id="i-voiture" viewBox="0 0 24 24"><path d="M3 16v-4l2.5-5h13L21 12v4zM3 12h18"/><circle cx="7.5" cy="16.5" r="1.8"/><circle cx="16.5" cy="16.5" r="1.8"/></symbol>
<symbol id="i-ped" viewBox="0 0 24 24"><circle cx="12" cy="7" r="3.5"/><path d="M5 21v-2a7 7 0 0114 0v2"/></symbol>
<symbol id="i-titre" viewBox="0 0 24 24"><path d="M4 5h16v10H4zM8 20l4-5 4 5M7.5 9h9M7.5 12h5"/></symbol>
<symbol id="i-danse" viewBox="0 0 24 24"><path d="M9 18V6l10-2v12"/><circle cx="6.5" cy="18" r="2.5"/><circle cx="16.5" cy="16" r="2.5"/></symbol>
<symbol id="i-pet" viewBox="0 0 24 24"><circle cx="6.5" cy="10" r="1.8"/><circle cx="12" cy="7" r="1.8"/><circle cx="17.5" cy="10" r="1.8"/><path d="M7.5 17c0-3 2-5 4.5-5s4.5 2 4.5 5c0 2-2 2.5-4.5 2.5S7.5 19 7.5 17z"/></symbol>
<symbol id="i-killcam" viewBox="0 0 24 24"><circle cx="12" cy="12" r="6.5"/><circle cx="12" cy="12" r="1.3"/><path d="M12 2v5M12 17v5M2 12h5M17 12h5"/></symbol>
<symbol id="i-inventaire" viewBox="0 0 24 24"><path d="M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z"/></symbol>
<symbol id="i-vip" viewBox="0 0 24 24"><path d="M3 8l4.5 4L12 5l4.5 7L21 8l-2 10H5z"/></symbol>
<symbol id="i-pack" viewBox="0 0 24 24"><path d="M4 10h16v10H4zM3 6h18v4H3zM12 6v14M12 6c-2-4-6-3-5 0M12 6c2-4 6-3 5 0"/></symbol>
<symbol id="i-avantage" viewBox="0 0 24 24"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM9 12l2 2 4-4"/></symbol>
<symbol id="i-argent" viewBox="0 0 24 24"><path d="M3 7h18v10H3zM6.5 10v4M17.5 10v4"/><circle cx="12" cy="12" r="2.5"/></symbol>
<symbol id="i-fidelite" viewBox="0 0 24 24"><path d="M12 20s-7-4.5-7-10a4 4 0 017-2.5A4 4 0 0119 10c0 5.500-7 10-7 10z"/></symbol>
<symbol id="i-piece" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/></symbol>
<symbol id="i-panier" viewBox="0 0 24 24"><path d="M3 4h2.200l2.300 11h10L20 7H6.500"/><circle cx="9" cy="19" r="1.5"/><circle cx="17" cy="19" r="1.5"/></symbol>
<symbol id="i-loupe" viewBox="0 0 24 24"><circle cx="11" cy="11" r="6"/><path d="M16 16l5 5"/></symbol>
<symbol id="i-x" viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></symbol>
<symbol id="i-skin" viewBox="0 0 24 24"><path d="M12 3c4 5 6 8 6 11a6 6 0 01-12 0c0-3 2-6 6-11z"/></symbol>
<symbol id="i-verrou" viewBox="0 0 24 24"><path d="M6 11h12v9H6zM8.500 11V8a3.500 3.500 0 017 0v3"/></symbol>
<symbol id="i-check" viewBox="0 0 24 24"><path d="M5 12.500l4.500 4.500L19 7"/></symbol>
<symbol id="i-plus" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></symbol>
<symbol id="i-lune" viewBox="0 0 24 24"><path d="M20 14A8 8 0 1110 4a6 6 0 0010 10z"/></symbol>
<symbol id="i-tel" viewBox="0 0 24 24"><path d="M8 3h8a1 1 0 011 1v16a1 1 0 01-1 1H8a1 1 0 01-1-1V4a1 1 0 011-1zM11 18h2"/></symbol>
<symbol id="i-horloge" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></symbol>
<symbol id="i-reroll" viewBox="0 0 24 24"><path d="M20 11a8 8 0 0 0-14.3-4.9L4 8M4 4v4h4M4 13a8 8 0 0 0 14.3 4.9L20 16M20 20v-4h-4"/></symbol>
<symbol id="i-cible" viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 1.5v4M12 18.5v4M1.5 12h4M18.5 12h4"/></symbol>
<symbol id="i-echange" viewBox="0 0 24 24"><path d="M4 8h16l-4-4M20 16H4l4 4"/></symbol>
<symbol id="i-fleche" viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6"/></symbol>
<symbol id="i-annonce" viewBox="0 0 24 24"><path d="M3 10v4h3l7 4V6l-7 4H3zM16.500 9.500a3.500 3.500 0 010 5M19 7a7 7 0 010 10"/></symbol>
<symbol id="i-steam" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><circle cx="15" cy="10" r="2.500"/><path d="M3.500 13.500l5 2M11 16.500a2 2 0 10-2.500-1"/></symbol>
</svg>

<div id="jeu">
  <div id="win">
    <header id="tete"><div class="tete">
      <div class="marque"><img class="logo" id="logoImg" src="https://sunsetgames.fr/boutique-assets/logo-sunset-easyrp.png.p.webp" alt=""><div><b id="marqueNom">Sunset EasyRP</b><small id="marqueSous">La boutique, en jeu</small></div></div>
      <label class="cherche"><svg class="ico"><use href="#i-loupe"/></svg><input id="q" type="text" placeholder="Chercher un article, une arme, une voiture..." autocomplete="off"></label>
      <span class="espace"></span>
      <div class="solde"><i class="sc"></i><b id="soldeTxt">0</b><small>Suncoins</small><button class="rond" data-a="recharger" title="Recharger"><svg class="ico"><use href="#i-plus"/></svg></button></div>
      <button class="compte" data-a="tiroir" data-v="compte"><i id="compteI">?</i><span><b id="compteNom">Joueur</b><small id="compteEtat">Connecté par Steam</small></span></button>
      <button class="btn btn-p" data-a="tiroir" data-v="panier"><svg class="ico"><use href="#i-panier"/></svg>Panier <span class="nb" id="panierNb">0</span></button>
      <button class="fermer" data-a="fermer" title="Fermer la boutique"><svg class="ico"><use href="#i-x"/></svg></button>
    </div></header>
    <aside id="cote"></aside>
    <main id="page"></main>
  </div>
  <div id="voile" data-a="fermerTiroir"></div>
  <aside id="tiroir"></aside>
  <div id="toasts"></div>
</div>

<script>
var WEB = {"p":{"6547160":{"id":6547160,"nom":"1.000 Suncoins","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/sun-1.png.p.webp","cat":"suncoins","ri":"https://sunsetgames.fr/boutique-assets/produits/a30aa35cf086843bd9e27de45447ecd6c78a9598.png","q":1},"6547161":{"id":6547161,"nom":"2.500 Suncoins (+500)","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/sun-2.png.p.webp","cat":"suncoins","ri":"https://sunsetgames.fr/boutique-assets/produits/7db131d5e805016863a1852cdbf90600654d3a5f.png","q":1},"6547164":{"id":6547164,"nom":"5.000 Suncoins (+1250)","prix":49.99,"img":"https://sunsetgames.fr/boutique-assets/sun-3.png.p.webp","cat":"suncoins","ri":"https://sunsetgames.fr/boutique-assets/produits/ccae27ac68faeca49f17fae7299703527f42231d.png","q":1},"6547167":{"id":6547167,"nom":"10.000 Suncoins (+3000)","prix":99.99,"img":"https://sunsetgames.fr/boutique-assets/sun-4.png.p.webp","cat":"suncoins","ri":"https://sunsetgames.fr/boutique-assets/produits/b96c1259f6555de1376ae6b91049a09f670c9075.png","q":1},"6547169":{"id":6547169,"nom":"20.000 Suncoins (+7000)","prix":199.99,"img":"https://sunsetgames.fr/boutique-assets/sun-5.png.p.webp","cat":"suncoins","ri":"https://sunsetgames.fr/boutique-assets/produits/74603b0bc4d0cdf6ccca412f2388e8a8627b70df.png","q":1},"6547176":{"id":6547176,"nom":"VIP Or","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/produits/4b398165644f54ce7784c56bdd2be1bd8f9a05f5.png.p.webp","cat":"vip","ab":1},"6547184":{"id":6547184,"nom":"VIP Diamond","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/produits/c7e96dec76fedac40f31d19cba4597ded0d35602.png.p.webp","cat":"vip","ab":1},"6559013":{"id":6559013,"nom":"1.000.000€ sur EasyRP","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/produits/b679359b0a993a4ef094e966b887085450bd685a.png.p.webp","cat":"argent","q":1},"6559016":{"id":6559016,"nom":"2.500.000€ sur EasyRP","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/produits/d1426759d62adf34b90ae187d7c1e7941e2215c7.png.p.webp","cat":"argent","q":1},"6559019":{"id":6559019,"nom":"5.000.000€ sur EasyRP","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/produits/cddbbd42b4a3d11d9f7396e990269748a636cc31.png.p.webp","cat":"argent","q":1},"6803273":{"id":6803273,"nom":"REVOLVER","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/tour/revolver-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/9bd6b3431f16d37c252f67a70754fe8a2a94e769.png"},"6806486":{"id":6806486,"nom":"VECTOR","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/tour/vector-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/8c69f2a236bb78f280293d555e2e07d9da7ae037.png"},"6806488":{"id":6806488,"nom":"MP40","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/tour/mp40-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/690bb1066d6faf4bdde5d961f64cd2bc30cbdd46.png"},"6806496":{"id":6806496,"nom":"SCAR-H","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/tour/scar_h-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/cf81dbf6efc990e0530b76b9d48da6c0d92b9420.png"},"6806515":{"id":6806515,"nom":"AK-47","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/tour/ak74-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/086a24658de7c04c9db81e7f1ed54301ceb0db47.png"},"6806519":{"id":6806519,"nom":"L85","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/tour/l85-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/cee352ca11d30f4d3b3ad4cce74078a461c02aa6.png"},"6813737":{"id":6813737,"nom":"500.000€ sur EasyRP","prix":4.99,"img":"https://sunsetgames.fr/boutique-assets/produits/0f1f63891e03e87d965185f7d455b8dbdd36b513.png.p.webp","cat":"argent","q":1},"6813811":{"id":6813811,"nom":"VIP Legendary","prix":49.99,"img":"https://sunsetgames.fr/boutique-assets/produits/a3b5f5a3f29655fddbf48f10786d9a0e4399a9d7.png.p.webp","cat":"vip","ab":1},"6813817":{"id":6813817,"nom":"VAPE AMERICAINE","prix":7.99,"img":"https://sunsetgames.fr/boutique-assets/produits/3d329ac6843ae44a93dfb162c5a83c4d54d76bbc.png.p.webp","cat":"avantages"},"6813822":{"id":6813822,"nom":"VAPE JUICY","prix":7.99,"img":"https://sunsetgames.fr/boutique-assets/produits/97782aa52c8c7730737992852132ce2954f49db9.png.p.webp","cat":"avantages"},"6813823":{"id":6813823,"nom":"VAPE HALLUCINOGÈNE","prix":7.99,"img":"https://sunsetgames.fr/boutique-assets/produits/05205b3447b50fdc8e010b82a61ee0c35bb99647.png.p.webp","cat":"avantages"},"6815074":{"id":6815074,"nom":"PLAQUE PERSO","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/produits/8425e52bb11eade377e31bf9b9e42299185a59e6.png.p.webp","cat":"avantages"},"6819579":{"id":6819579,"nom":"KEVLAR 100","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/produits/f521f4bd614bbbd1a760ec9014f7df618978730d.png.p.webp","cat":"avantages"},"6819583":{"id":6819583,"nom":"KEVLAR 150","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/produits/da9a85c837a0a1ad1b41ffb637d59de9d50d3164.png.p.webp","cat":"avantages"},"6819605":{"id":6819605,"nom":"MUNITIONS ILLIMITEES","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/produits/aae5a3141eb617afc4fb49e8abdefcc13d4650b6.png.p.webp","cat":"avantages"},"6819613":{"id":6819613,"nom":"LICENCE D'ARME PERM","prix":4.99,"img":"https://sunsetgames.fr/boutique-assets/produits/ed48f0587bb0452609e3cc127f736b9f3570d17b.png.p.webp","cat":"avantages"},"6876509":{"id":6876509,"nom":"ARC","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/tour/arc-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/a71cb8539b829665816c768836c3ac2b1690e80f.png"},"6876515":{"id":6876515,"nom":"DEAGLE","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/tour/deagle-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/7cff85bbadc41a363da3565db0434dae9d87fbe6.png"},"6876520":{"id":6876520,"nom":"MP5K","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/tour/mp5k-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/af76de5fa7146bfd43cbe0d3cf0966072864ba8a.png"},"6876529":{"id":6876529,"nom":"MK18","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/tour/mk18-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/d0df8432afd2b65c3913e7f42f1a5ecd2bff080b.png"},"6876532":{"id":6876532,"nom":"FAMAS","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/tour/famas-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/67742b3c299840645e7b2e6457b3c3601b3f2730.png"},"6876533":{"id":6876533,"nom":"M4A1","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/tour/m4a1-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/f1285b30f95744286396d32a966066018fddb5f0.png"},"6876542":{"id":6876542,"nom":"SPAS12","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/tour/spas12-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/b987708db31a063470a12ba6793c0326d65ce97f.png"},"6876544":{"id":6876544,"nom":"M870","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/tour/m870-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/86d71893ca232e90f3a04265f0e6c4e6c58deb6b.png"},"6876546":{"id":6876546,"nom":"Canon Scié","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/tour/canon_scie-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/c559fef071e4e94df115b2eea58851e7f721df71.png"},"6876561":{"id":6876561,"nom":"M24","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/tour/m24-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/459e14556ec497dde59fcda56d2a7442b5b666df.png"},"6876566":{"id":6876566,"nom":"L115A3","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/tour/l115a3-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/c590b7bc0310478c7194b6e848a3602c50cc8c27.png"},"6876573":{"id":6876573,"nom":"M200","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/tour/m200-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/d50dc1ed8a286413b042805ba6495146736a6661.png"},"6876577":{"id":6876577,"nom":"MINIGUN","prix":49.99,"img":"https://sunsetgames.fr/boutique-assets/tour/minigun-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/df6aa64bb38c6a10ed51a91ef922fce24a2fd8e3.png"},"6876581":{"id":6876581,"nom":"M249","prix":49.99,"img":"https://sunsetgames.fr/boutique-assets/tour/m249-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/47215215c2a0613f1a7beb5980559baae52856cc.png"},"6876583":{"id":6876583,"nom":"PKM","prix":49.99,"img":"https://sunsetgames.fr/boutique-assets/tour/pkm-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/34465e5f720d937b5db401f8a5ef8380a17bf021.png"},"6914841":{"id":6914841,"nom":"UNBAN","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/produits/9e380e134cca456ca87d66645d218fa3aaa5da85.png.p.webp","cat":"avantages"},"6971699":{"id":6971699,"nom":"COUTEAU SQUID","prix":4.99,"img":"https://sunsetgames.fr/boutique-assets/tour/couteau_squid-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/4daa8d9275dde0915e9fcb4b40011857c601853b.png"},"6971703":{"id":6971703,"nom":"ARX 160","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/tour/arx160-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/f14a9688c4ddd6f819de5772d69b3180f6768e0f.png"},"6971704":{"id":6971704,"nom":"DSR1 NIKKE","prix":59.99,"img":"https://sunsetgames.fr/boutique-assets/tour/dsr1-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/6c01646dea2889404a8d73d8174638695c4abcd0.png"},"7361609":{"id":7361609,"nom":"COUTEAU LAPIN","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/tour/couteau_lapin-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/b2fe05ae1055bef99a4fc1fafe44ee12c08f7ed3.png"},"7500122":{"id":7500122,"nom":"TRANSFERT DE COMPTE","prix":69.99,"img":"https://sunsetgames.fr/boutique-assets/produits/c97ff34b55a9a806418a863080d62378f2fdd393.png.p.webp","cat":"avantages"},"7624361":{"id":7624361,"nom":"PACK VOLEUR","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/produits/7365784d2cbf1db8794c4928acc815ce04b68c26.png.p.webp","cat":"packs"},"7624362":{"id":7624362,"nom":"PACK EVOLUTION","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/produits/pack-evolution.png.p.webp","cat":"packs"},"7624365":{"id":7624365,"nom":"PACK IMPRENABLE","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/produits/pack-imprenable.png.p.webp","cat":"packs"},"7647309":{"id":7647309,"nom":"PISTOLET A EAU","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/tour/pistolet_eau-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/04f8d6d57bafb393a30ecac407685a764c0f5b7d.png"},"7647335":{"id":7647335,"nom":"Glock 18 Automatique","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/tour/glock-0.webp","cat":"armes","ri":"https://sunsetgames.fr/boutique-assets/produits/9b87b8cff979a510ed6bc6a2291ed17c8b6b3aa7.png"},"7647345":{"id":7647345,"nom":"BALLON","prix":7.99,"img":"https://sunsetgames.fr/boutique-assets/produits/a5a1dc01fd6acd55a92335ace3c37dab62b7a3f9.png.p.webp","cat":"avantages"},"9000022":{"id":9000022,"nom":"Porsche Panamera","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/gkqlYDGl.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2010,"t":"Intégrale","m":"Porsche","py":"Allemagne","mo":"Turbo"}},"9000023":{"id":9000023,"nom":"BMW X5M","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/YCBxfrZl.jpeg.p.webp","cat":"voitures","v":{"g":"SUV","a":2011,"t":"Intégrale","m":"BMW","py":"Allemagne","mo":"Turbo"}},"9000024":{"id":9000024,"nom":"McLaren 570S","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/El6C7cBl.jpeg.p.webp","cat":"voitures","v":{"g":"Sportive","a":2013,"t":"Propulsion","m":"McLaren","py":"Royaume-Uni","mo":"Atmosphérique"}},"9000025":{"id":9000025,"nom":"Range Rover Sport","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/FACf4gDl.jpeg.p.webp","cat":"voitures","v":{"g":"SUV","a":2015,"t":"Intégrale","m":"Range Rover","py":"Royaume-Uni","mo":"Turbo"}},"9000026":{"id":9000026,"nom":"Audi RS6","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/cdkO0nLl.jpeg.p.webp","cat":"voitures","v":{"g":"Break","a":2020,"t":"Intégrale","m":"Audi","py":"Allemagne","mo":"Turbo"}},"9000027":{"id":9000027,"nom":"Shelby GT350R","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/RhzDFRol.jpeg.p.webp","cat":"voitures","v":{"g":"Muscle","a":2018,"t":"Propulsion","m":"Shelby","py":"États-Unis","mo":"Compresseur"}},"9000028":{"id":9000028,"nom":"Koenigsegg Gemera","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/C03HIoxl.jpeg.p.webp","cat":"voitures","v":{"g":"Sportive","a":2021,"t":"Propulsion","m":"Koenigsegg","py":"Suède","mo":"Turbo"}},"9000029":{"id":9000029,"nom":"McLaren Senna GTR","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/QZNIT5Il.jpeg.p.webp","cat":"voitures","v":{"g":"Hypercar","a":2015,"t":"Propulsion","m":"McLaren","py":"Royaume-Uni","mo":"Turbo"}},"9000030":{"id":9000030,"nom":"Mercedes S63 AMG","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/p7Or2kGl.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2016,"t":"Intégrale","m":"Mercedes","py":"Allemagne","mo":"Turbo"}},"9000031":{"id":9000031,"nom":"Aston Martin DBX","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/Zz93pk1l.jpeg.p.webp","cat":"voitures","v":{"g":"SUV","a":2023,"t":"Intégrale","m":"Aston Martin","py":"Royaume-Uni","mo":"Turbo"}},"9000032":{"id":9000032,"nom":"Aston Martin Vantage V12","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/orcmhhel.jpeg.p.webp","cat":"voitures","v":{"g":"Supercar","a":2023,"t":"Propulsion","m":"Aston Martin","py":"Royaume-Uni","mo":"Turbo"}},"9000033":{"id":9000033,"nom":"Audi RS3","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/ZzMPwOcl.jpeg.p.webp","cat":"voitures","v":{"g":"Compacte","a":2021,"t":"Intégrale","m":"Audi","py":"Allemagne","mo":"Turbo"}},"9000034":{"id":9000034,"nom":"Bentley Continental GT","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/3LcEJril.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2020,"t":"Intégrale","m":"Bentley","py":"Royaume-Uni","mo":"Turbo"}},"9000035":{"id":9000035,"nom":"BMW M3","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/CUOLqvwl.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2021,"t":"Propulsion","m":"BMW","py":"Allemagne","mo":"Turbo"}},"9000036":{"id":9000036,"nom":"Brabus G900 6x6","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/vlQKzJXl.jpeg.p.webp","cat":"voitures","v":{"g":"4x4","a":2021,"t":"Intégrale","m":"Brabus","py":"Allemagne","mo":"Turbo"}},"9000037":{"id":9000037,"nom":"Brabus G900","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/0KHF3FKl.jpeg.p.webp","cat":"voitures","v":{"g":"SUV","a":2021,"t":"Intégrale","m":"Brabus","py":"Allemagne","mo":"Turbo"}},"9000038":{"id":9000038,"nom":"Cadillac CT5-V","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/vgLz6Pol.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2022,"t":"Propulsion","m":"Cadillac","py":"États-Unis","mo":"Compresseur"}},"9000039":{"id":9000039,"nom":"Mercedes AMG A45S","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/fcrhinRl.jpeg.p.webp","cat":"voitures","v":{"g":"Compacte","a":2020,"t":"Intégrale","m":"Mercedes","py":"Allemagne","mo":"Turbo"}},"9000040":{"id":9000040,"nom":"Mercedes E63s AMG","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/K3pBkVDl.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2021,"t":"Propulsion","m":"Mercedes","py":"Allemagne","mo":"Turbo"}},"9000041":{"id":9000041,"nom":"Porsche 718 Cayman GT4","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/VjoaAUZl.jpeg.p.webp","cat":"voitures","v":{"g":"Sportive","a":2022,"t":"Propulsion","m":"Porsche","py":"Allemagne","mo":"Turbo"}},"9000042":{"id":9000042,"nom":"Porsche 911 Turbo S","prix":24.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/SnfEEk3l.jpeg.p.webp","cat":"voitures","v":{"g":"Sportive","a":2021,"t":"Propulsion","m":"Porsche","py":"Allemagne","mo":"Turbo"}},"9000043":{"id":9000043,"nom":"Volkswagen Golf GTI","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/tLAUb0Dl.jpeg.p.webp","cat":"voitures","v":{"g":"Compacte","a":2020,"t":"Traction","m":"Volkswagen","py":"Allemagne","mo":"Turbo"}},"9000044":{"id":9000044,"nom":"Volvo V60","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/a1sl24Jl.jpeg.p.webp","cat":"voitures","v":{"g":"Break","a":2018,"t":"Intégrale","m":"Volvo","py":"Suède","mo":"Turbo"}},"9000045":{"id":9000045,"nom":"Alfa Romeo Giulia GTAm","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/FrI5ICKl.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2017,"t":"Intégrale","m":"Alfa Romeo","py":"Italie","mo":"Turbo"}},"9000046":{"id":9000046,"nom":"Lamborghini Revuelto","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/K0qu7uAl.jpeg.p.webp","cat":"voitures","v":{"g":"Supercar","a":2023,"t":"Propulsion","m":"Lamborghini","py":"Italie","mo":"Turbo"}},"9000047":{"id":9000047,"nom":"Bugatti Vision","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/ZkUP7gCl.jpeg.p.webp","cat":"voitures","v":{"g":"Hypercar","a":2015,"t":"Propulsion","m":"Bugatti","py":"France","mo":"Turbo"}},"9000048":{"id":9000048,"nom":"Honda Civic Type R","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/zilCcdhl.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2017,"t":"Traction","m":"Honda","py":"Japon","mo":"Turbo"}},"9000049":{"id":9000049,"nom":"Fiat Multipla","prix":9.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/eRYkrO9l.jpeg.p.webp","cat":"voitures","v":{"g":"Compacte","a":2002,"t":"Traction","m":"Fiat","py":"Italie","mo":"Atmosphérique"}},"9000050":{"id":9000050,"nom":"MINI Cooper S JCW","prix":14.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/bZ6Qn7Kl.jpeg.p.webp","cat":"voitures","v":{"g":"Compacte","a":2020,"t":"Traction","m":"MINI","py":"Allemagne","mo":"Turbo"}},"9000054":{"id":9000054,"nom":"Peugeot 406 Taxi","prix":4.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/whg2zSil.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":1999,"t":"Traction","m":"Peugeot","py":"France","mo":"Turbo"}},"9000055":{"id":9000055,"nom":"Skoda Karoq","prix":4.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/XDXPzRHl.jpeg.p.webp","cat":"voitures","v":{"g":"SUV","a":2018,"t":"Traction","m":"Skoda","py":"Tchéquie","mo":"Turbo"}},"9000057":{"id":9000057,"nom":"Lamborghini Huracan Sterrato","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/QX7pUEHl.jpeg.p.webp","cat":"voitures","v":{"g":"Supercar","a":2024,"t":"Intégrale","m":"Lamborghini","py":"Italie","mo":"Turbo"}},"9000058":{"id":9000058,"nom":"Cadillac Escalade","prix":29.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/nzibdADl.jpeg.p.webp","cat":"voitures","v":{"g":"SUV","a":2020,"t":"Intégrale","m":"Cadillac","py":"États-Unis","mo":"Compresseur"}},"9000060":{"id":9000060,"nom":"Audi RS 5 Sportback","prix":19.99,"img":"https://sunsetgames.fr/boutique-assets/voitures/Demoln3l.jpeg.p.webp","cat":"voitures","v":{"g":"Berline","a":2026,"t":"Intégrale","m":"Audi","py":"Allemagne","mo":"Turbo"}},"9600001":{"id":9600001,"nom":"PACK NOËL","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/produits/pack-noel.png.p.webp","cat":"packs"},"9600002":{"id":9600002,"nom":"PACK NOËL 2","prix":39.99,"img":"https://sunsetgames.fr/boutique-assets/produits/pack-noel-2-v2.png.p.webp","cat":"packs"}},"suncoins":[6547160,6547161,6547164,6547167,6547169],"vip":[6547176,6547184,6813811],"argent":[6813737,6559013,6559016,6559019],"packs":[9600002,9600001,7624362,7624365,7624361],"armes":[{"t":"Snipers","n":"Pour la longue portée.","ids":[6971704,6876566,6876561,6876573]},{"t":"Fusils d’assaut","n":"Polyvalents, à toutes les distances.","ids":[6971703,6806515,6876529,6806519,6806496,6876533,6876532]},{"t":"Mitrailleuses","n":"Gros chargeur, tir continu.","ids":[6876577,6876581,6876583]},{"t":"Fusils à pompe","n":"Pour le combat rapproché.","ids":[6876542,6876544,6876546]},{"t":"Mitraillettes","n":"Légères et rapides.","ids":[6806486,6806488,6876520]},{"t":"Pistolets","n":"L’arme de poing.","ids":[6876515,6803273,7647309,7647335]},{"t":"Couteaux et arc","n":"Au corps à corps, ou en silence.","ids":[6971699,7361609,6876509]}],"voitures":[{"t":"Supercars et hypercars","n":"Le haut du panier.","ids":[9000029,9000032,9000046,9000047,9000057]},{"t":"Sportives","n":"Faites pour aller vite.","ids":[9000024,9000028,9000041,9000042,9000027]},{"t":"Berlines et breaks","n":"De la place et du moteur.","ids":[9000034,9000026,9000030,9000035,9000038,9000040,9000045,9000048,9000060,9000044,9000022,9000054]},{"t":"SUV et 4x4","n":"Hauts sur roues.","ids":[9000036,9000058,9000031,9000037,9000023,9000025,9000055]},{"t":"Compactes","n":"Petites et nerveuses.","ids":[9000033,9000039,9000043,9000050,9000049]}],"avantages":[{"t":"Protection","n":"","ids":[6819583,6819579]},{"t":"Équipement","n":"","ids":[6819605,6819613]},{"t":"Style","n":"","ids":[6815074,7647345,6813817,6813822,6813823]},{"t":"Compte","n":"","ids":[6914841,7500122]}],"noel":{"2026-12-07":["-15 %","sur toutes les voitures","#/categorie/voitures",15,[],["voitures"],{},0],"2026-12-08":["+50 %","de bonus sur les packs de Suncoins","#/categorie/suncoins",0,[],[],{},50],"2026-12-09":["-20 %","sur les pistolets, couteaux et l'arc","#/categorie/armes",20,[6803273,6876515,7647335,7361609,6971699,6876509,7647309],[],{},0],"2026-12-10":["x2","Suncoins de parrainage doublés","#/compte",0,[],[],{},0],"2026-12-11":["29,99 €","le Pack Noël au lieu de 39,99 €","#/produit/9600001",0,[],[],{"9600001":29.99},0],"2026-12-12":["-20 %","sur les fusils d'assaut","#/categorie/armes",20,[6806515,6876533,6806496,6876532,6876529,6806519,6971703],[],{},0],"2026-12-13":["-20 %","sur ton pack à composer","#/composer",0,[],[],{},0],"2026-12-14":["-20 %","sur l'argent en jeu","#/categorie/argent",20,[6813737,6559013,6559016,6559019],[],{},0],"2026-12-15":["x2","Suncoins pour chaque avis laissé","#/compte",0,[],[],{},0],"2026-12-16":["-25 %","sur les snipers","#/categorie/armes",25,[6876561,6876566,6876573,6971704],[],{},0],"2026-12-17":["-20 %","sur les SMG et les pompes","#/categorie/armes",20,[6806486,6806488,6876520,6876542,6876544,6876546],[],{},0],"2026-12-18":["-20 %","sur les packs de Suncoins","#/categorie/suncoins",20,[6547160,6547161,6547164,6547167,6547169],[],{},0],"2026-12-19":["-25 %","sur les packs","#/categorie/packs",25,[9600001,7624362,7624365],[],{},0],"2026-12-20":["NOEL20","-20 % sur ta commande avec ce code, aujourd'hui seulement","#/panier",0,[],[],{},0],"2026-12-21":["-20 %","sur les avantages","#/categorie/avantages",20,[7647345,7500122,6914841,6819579,6819583,6819605,6819613,6815525,6815074,6813817,6813822,6813823],[],{},0],"2026-12-22":["-20 %","sur trois armes, et -30 % sur les compléments au panier","#/categorie/armes",20,[6876577,6876581,6876583],[],{},0],"2026-12-23":["+60 %","de bonus sur les packs de Suncoins","#/categorie/suncoins",0,[],[],{},60],"2026-12-24":["23,99 €","le Pack Noël, dernière chance avant qu'il parte","#/produit/9600001",0,[],[],{"9600001":23.99},0]},"noelFin":"2026-12-24","sc":[[6547160,1000,0,0,""],[6547161,2500,500,0,""],[6547164,5000,1250,0,""],[6547167,10000,3000,0,""],[6547169,20000,7000,1,"Le plus gros bonus"]],"vedette":9600001,"vipt":{"paliers":[{"id":6547176,"r":0,"c":"#ffc93c","ac":"Idéal pour commencer.","dr":"","eq":"4,99 €","ve":0},{"id":6547184,"r":1,"c":"#5dc8ff","ac":"Le palier des joueurs sérieux.","dr":"Le plus populaire","eq":"14,98 €","ve":1},{"id":6813811,"r":2,"c":"#ff6b78","ac":"Le sommet du VIP, rien au-dessus.","dr":"Le plus rentable","eq":"39,99 €","ve":0}],"lignes":[["Salaire",null,"x1,5","x2","x4"],["Suncoins toutes les 30 min de jeu",null,"+1","+2","+5"],["Props de construction","50","75","100","150"],["Emplacements d'inventaire","4","8","12","16"],["Emplacements de banque","20","20","30","40"],["Voitures sorties en même temps","1","2","4","6"],["Caméras","1","2","4","6"],["Printers en même temps","1","2","2","2","2 printers en même temps"],["Prix des plats du Cuisinier",null,"-10 %","-25 %","-50 %"],["Prix chez le Vendeur d'armes",null,"-10 %","-25 %","-50 %"],["Grade VIP sur Discord, le chat et le tableau des scores",null,true,true,true,"le grade VIP affiché"]],"cadeau":["Argent offert chaque mois",null,"500.000€","1.500.000€","5.000.000€"],"inclus":["Un 3e personnage","Métier Pyromane","Métier Chef des pompiers VIP","Métier Chef de Police VIP","Pêche automatique","Outil AdvDupe2","Vidéos YouTube sur les télés","Étoile VIP au-dessus de la tête"],"horsEssai":["Outil AdvDupe2","Métier Pyromane","Métier Chef de Police VIP","Métier Chef des pompiers VIP","Vidéos YouTube sur les télés"]},"essai":{"jours":7,"heures":10},"tests":{"cats":["armes","voitures"],"h":24,"v":{"parJour":5,"secondes":80,"regles":["Il faut être Citoyen en jeu : tu es mis au volant à l'autre bout de la carte, puis ramené au centre-ville.","Interdit de faire du RP avec la voiture d'essai."]},"a":{"parJour":0,"secondes":80,"regles":["L'essai se passe au stand de tir, une zone fermée, puis tu reviens là où tu étais."]}},"pop":{"ids":[6971703,6819583,6971699,6819605,6971704,6806515,6876529,6806519,6819579,6819613,6547160],"ph":{"6547160":"Skins et caisses du menu F1","6806515":"Fusil d'assaut","6806519":"Fusil d'assaut","6819579":"Armure à chaque réapparition","6819583":"Armure à chaque réapparition","6819605":"Munitions à chaque réapparition","6819613":"Licence d'arme à chaque réapparition","6876529":"Fusil d'assaut","6971699":"Couteau","6971703":"Fusil d'assaut automatique","6971704":"Sniper"}},"nouveaux":[9600002,9600001,9000060,9000058,9000057,9000055,9000054,9000050,9000049,9000048,9000047,9000046],"fiche":{"ph":{"6815525":"Crochet et Keypad Cracker permanents.","6819579":"100 % d'armure, remise à chaque réapparition.","6819583":"150 % d'armure, remise à chaque réapparition.","6819605":"9 999 munitions à chaque réapparition, pour tes armes permanentes actives.","6819613":"Ta licence d'arme à chaque réapparition. Plus de souci avec la police.","6914841":"Débannissement complet du serveur. Efface aussi les peines de jail.","7500122":"Tous tes achats boutique déplacés vers ton nouveau compte Steam.","7624361":"Crochet et Keypad Cracker permanents.","7624362":"Fusil Plasma permanent et la Lamborghini Huracan Sterrato.","7624365":"Deep Space permanente et le Cadillac Escalade.","7625085":"Fusil Plasma permanent et la Lamborghini Huracan Sterrato.","7625087":"Deep Space permanente et le Cadillac Escalade.","7767247":"RA15sp Halloween permanente avec son silencieux, et l’Audi RS 5 Sportback.","7768051":"RA15sp Halloween permanente avec son silencieux, et l’Audi RS 5 Sportback.","9600001":"AS VAL Noël permanente et la motoneige Nagasaki décorée.","9600002":"AKM Noël et USP Noël permanents, sous la neige."},"dg":{"6803273":25,"6806486":20,"6806488":20,"6806496":25,"6806515":28,"6806519":28,"6876509":50,"6876515":25,"6876520":20,"6876529":28,"6876532":25,"6876533":25,"6876542":48,"6876544":48,"6876546":48,"6876561":80,"6876566":80,"6876573":80,"6876577":15,"6876581":20,"6876583":20,"6971699":50,"6971703":28,"6971704":120,"7361609":50,"7647309":28,"7647335":12},"st":{"6803273":[300,6,"Coup par coup"],"6806486":[600,33,"Automatique"],"6806488":[550,32,"Automatique"],"6806496":[550,20,"Automatique"],"6806515":[650,30,"Automatique"],"6806519":[650,30,"Automatique"],"6876515":[350,7,"Coup par coup"],"6876520":[900,30,"Auto et rafale"],"6876529":[740,30,"Automatique"],"6876532":[900,25,"Auto et rafale"],"6876533":[850,30,"Automatique"],"6876542":[600,9,"Coup par coup"],"6876544":[335,8,"Pompe"],"6876546":[600,2,"Deux coups"],"6876561":[300,5,"Verrou"],"6876566":[52,5,"Verrou"],"6876573":[180,7,"Verrou"],"6876577":[900,250,"Automatique"],"6876581":[500,150,"Automatique"],"6876583":[500,150,"Automatique"],"6971703":[850,40,"Automatique"],"6971704":[165,5,"Coup par coup"],"7647309":[850,40,"Automatique"],"7647335":[1200,33,"Automatique"]},"pk":{"6815525":{"e":"Deux outils permanents","a":"Aucune serrure, aucun digicode ne te ralentit plus.","c":[["Crochet permanent","force n'importe quelle serrure"],["Keypad Cracker permanent","pirate les digicodes"]]},"7624361":{"e":"Deux outils permanents","a":"Aucune serrure, aucun digicode ne te ralentit plus.","c":[["Crochet permanent","force n'importe quelle serrure"],["Keypad Cracker permanent","pirate les digicodes"]]},"7624362":{"e":"Arme et voiture","a":"Un fusil à plasma venu du futur, et une Lamborghini qui ne craint aucun terrain.","c":[["Fusil Plasma","arme permanente, blanche et noire, néons bleus le long du canon"],["Lamborghini Huracan Sterrato","vert vif, surélevée pour quitter la route sans ralentir"]]},"7624365":{"e":"Arme et voiture","a":"Une arme venue du futur, et le gros SUV pour arriver en patron.","c":[["Deep Space","arme permanente, blanche et noire façon vaisseau spatial"],["Cadillac Escalade","noir intégral, jantes noires et étriers rouges"]]},"7625085":{"e":"Arme et voiture","a":"Un fusil à plasma venu du futur, et une Lamborghini qui ne craint aucun terrain.","c":[["Fusil Plasma","arme permanente, blanche et noire, néons bleus le long du canon"],["Lamborghini Huracan Sterrato","vert vif, surélevée pour quitter la route sans ralentir"]]},"7625087":{"e":"Arme et voiture","a":"Une arme venue du futur, et le gros SUV pour arriver en patron.","c":[["Deep Space","arme permanente, blanche et noire façon vaisseau spatial"],["Cadillac Escalade","noir intégral, jantes noires et étriers rouges"]]},"7767247":{"e":"Édition Halloween","a":"Cette année, Halloween se joue en grand.","c":[["RA15sp Halloween","arme permanente, skin violet aux citrouilles, chauves-souris et petits fantômes"],["Silencieux assorti","moins de bruit, -10 % de recul et de dispersion"],["Audi RS 5 Sportback","blanche, jantes sport foncées et calandre noire"]]},"7768051":{"e":"Édition Halloween","a":"Cette année, Halloween se joue en grand.","c":[["RA15sp Halloween","arme permanente, skin violet aux citrouilles, chauves-souris et petits fantômes"],["Silencieux assorti","moins de bruit, -10 % de recul et de dispersion"],["Audi RS 5 Sportback","blanche, jantes sport foncées et calandre noire"]]},"9500001":{"e":"Offre de bienvenue","a":"Une arme permanente et une voiture pour bien démarrer sur le serveur. Une seule fois, pour ta première commande.","c":[["MP5K","arme permanente"],["Porsche Panamera","ta voiture en jeu"]]},"9600001":{"e":"Édition Noël","a":"Cet hiver, Noël se fête à pleine vitesse.","c":[["AS VAL Noël","arme permanente, sucre d’orge et guirlande qui clignote"],["Motoneige Nagasaki","décorée pour Noël : sapin illuminé, bois de renne, guirlandes et nez rouge"]]},"9600002":{"e":"Édition Noël","a":"Cet hiver, Noël arrive en double : un fusil et un pistolet sous la neige.","c":[["AKM Noël","arme permanente, rouge et or sous la neige, avec son chalet, ses sapins et le traîneau du Père Noël"],["USP Noël","pistolet permanent, culasse rouge et or enneigée, glaçons et poignée peinte d’un chalet sous la neige"]]}}}};
var CLS = {"tfa_m29satan":6803273,"tfa_vector":6806486,"tfa_ins2_wpn_steyrmp40":6806488,"tfa_ins2_scar_h_ssr":6806496,"tfa_ins2_wpn_ak74izh":6806515,"tfa_ins2_l85a2":6806519,"rust_bow":6876509,"tfa_ins2_deagle":6876515,"tfa_ins2_wpn_hkmp5kpdw":6876520,"tfa_ins2_mk18":6876529,"tfa_ins2_famas":6876532,"tfa_ins2_eftm4a1":6876533,"tfa_ins2_spas12":6876542,"tfa_ins2_remington_m870":6876544,"tfa_custom_ranger":6876546,"tfa_ins2_remington_m24_sws":6876561,"tfa_cod_accuracy_international_l115a3":6876566,"tfa_ins2_warface_cheytac_m200":6876573,"tfa_minigun":6876577,"tfa_m249lmg":6876581,"tfa_pkm":6876583,"weapon_squid_knife":6971699,"tfa_ins2_arx160":6971703,"tfa_ins2_warface_amp_dsr1_nikke_d":6971704,"tfa_knif_pool_m":7361609,"tfa_watergun":7647309,"tfa_glock":7647335};
var DATA = __PAYLOAD__;

</script>
<script>
/* Boutique en jeu Sunset EasyRP (DHTML d'AShop). ES5 strict, comme le navigateur du jeu. */
(function () {
  'use strict';

  /* ---------- Outils ---------- */
  function $(s, r) { return (r || document).querySelector(s); }
  function ic(n, cl) { return '<svg class="ico' + (cl ? ' ' + cl : '') + '"><use href="#i-' + n + '"/></svg>'; }
  function esc(s) { return String(s === null || s === undefined ? '' : s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
  function nf(n) { return String(Math.round(+n || 0)).replace(/\B(?=(\d{3})+(?!\d))/g, ' '); }
  function eur(n) { return Number(n).toFixed(2).replace('.', ',') + ' €'; }
  function sc(n) { return '<i class="sc"></i>' + nf(n); }
  function pl(n, s, p) { return n > 1 ? (p || s + 's') : s; }
  function norm(s) {
    s = String(s === null || s === undefined ? '' : s).toLowerCase();
    if (s.normalize) s = s.normalize('NFD').replace(/[̀-ͯ]/g, '');
    return s.replace(/[’']/g, ' ');
  }
  function btn(cl, a, v, txt, extra) {
    return '<button class="btn ' + cl + '" data-a="' + a + '"' + (v !== null && v !== undefined ? ' data-v="' + esc(v) + '"' : '') + (extra || '') + '>' + txt + '</button>';
  }
  /* Nom du site en capitales → plus lisible (« KEVLAR 100 » → « Kevlar 100 », « AK-47 » reste tel quel) */
  function joli(s) {
    return String(s).replace(/[A-ZÀ-ÖØ-Þ]{4,}/g, function (m) { return m.charAt(0) + m.slice(1).toLowerCase(); });
  }
  function rep() { return ''; }
  function couleur(c) {
    if (!c) return '#ff8a1f';
    if (typeof c === 'string') return /^#[0-9a-f]{3,8}$/i.test(c) || /^rgba?\([\d.,\s]+\)$/i.test(c) ? c : '#ff8a1f';
    if (typeof c === 'object' && c.r !== undefined) return 'rgb(' + (+c.r || 0) + ',' + (+c.g || 0) + ',' + (+c.b || 0) + ')';
    return '#ff8a1f';
  }

  /* ---------- Pont vers le Lua ---------- */
  var GM = typeof window.gmod === 'object' && window.gmod !== null;
  function call(nom) {
    var args = Array.prototype.slice.call(arguments, 1);
    try {
      if (window.gmod && typeof window.gmod[nom] === 'function') window.gmod[nom].apply(window.gmod, args);
    } catch (e) { /* le Lua n'a pas cette fonction */ }
  }
  if (GM) document.body.classList.add('gm');

  /* ---------- Données du site ---------- */
  var RAY = {
    suncoins: { nom: 'Suncoins', c: '#ff8a1f', ico: 'piece', des: '9,99 €', desc: 'La monnaie de tout ce qui est « En jeu » : accessoires, caisses, skins, danses…' },
    vip: { nom: 'VIP', c: '#ffc93c', ico: 'vip', des: '9,99 €/mois', desc: 'Trois grades en abonnement, au mois ou à l’année, annulables à tout moment. Les avantages s’activent dès le paiement.' },
    armes: { nom: 'Armes', c: '#ff5d5d', ico: 'arme', des: '4,99 €', desc: 'Armes permanentes : tu les gardes à chaque réapparition.' },
    voitures: { nom: 'Voitures', c: '#35d6c7', ico: 'voiture', des: '4,99 €', desc: 'Les voitures de la boutique, les mêmes que chez le concessionnaire du serveur. Elles sont permanentes : une fois achetée, la voiture est à toi pour de bon.' },
    packs: { nom: 'Packs', c: '#5db7ff', ico: 'pack', des: '14,99 €', desc: 'Plusieurs objets réunis dans une seule offre. Tout est permanent.' },
    avantages: { nom: 'Avantages', c: '#b98bff', ico: 'avantage', des: '4,99 €', desc: 'Bonus et privilèges pour ton personnage.' },
    argent: { nom: 'Argent', c: '#7fe07a', ico: 'argent', des: '4,99 €', desc: 'De l’argent en jeu, crédité sur ton compte EasyRP.' },
    fidelite: { nom: 'Fidélité', c: '#ff5d8f', ico: 'fidelite', des: 'Prochainement', desc: 'Tes points, gagnés à chaque achat sur la boutique.' }
  };
  /* Vrai rayon de la boutique (pas « constructor » ou autre propriété héritée), pour les données venues du site */
  function rayon(r) { return typeof r === 'string' && Object.prototype.hasOwnProperty.call(RAY, r); }
  var ORDRE_WEB = ['suncoins', 'vip', 'armes', 'voitures', 'packs', 'avantages', 'argent', 'fidelite'];
  var COMPOSE = { armes: 1, voitures: 1, avantages: 1 };
  /* Packs de Suncoins du site : [id, base, bonus du jour, vedette, drapeau, bonus normal] (bonus relevé les jours « bonusPacks ») */
  function SC() {
    var bp = bonusJour();
    return (WEB.sc || []).filter(function (s) { var p = P(s[0]); return p && !cache(p.id); }).map(function (s) {
      return [s[0], s[1], bp > 0 && s[2] > 0 ? Math.round(s[2] * (1 + bp / 100)) : s[2], s[3], s[4], s[2]];
    });
  }
  function pctSc(s) { return s[1] ? Math.round(s[2] / s[1] * 100) : 0; }
  function maxPctSc() { var m = 0; SC().forEach(function (s) { m = Math.max(m, pctSc(s)); }); return m; }
  var VIP = [
    [6547176, 'VIP Or', 'Idéal pour commencer', ['Salaire x1,5', '+1 Suncoin toutes les 30 min', '75 props', '8 emplacements d’inventaire', '2 voitures', '500.000€ offerts par mois'], 10],
    [6547184, 'VIP Diamond', 'Le plus populaire', ['Salaire x2', '+2 Suncoins toutes les 30 min', '100 props', '12 emplacements d’inventaire', '4 voitures', '1.500.000€ offerts par mois'], 20],
    [6813811, 'VIP Legendary', 'Le plus rentable', ['Salaire x4', '+5 Suncoins toutes les 30 min', '150 props', '16 emplacements d’inventaire', '6 voitures', '5.000.000€ offerts par mois'], 30]
  ];
  var VIP_NOM = {};
  VIP.forEach(function (g) { VIP_NOM[g[0]] = g[1]; });
  var VIP_RE = [/\bor\b|gold|_or$|vipor/, /diamond|diamant/, /legend/];
  var PACKS = { 9600002: 'AKM Noël + USP Noël permanents', 9600001:'AS VAL Noël permanente + motoneige Nagasaki décorée', 7624365: 'Deep Space + Cadillac Escalade', 7624362: 'Fusil Plasma + Lamborghini Huracan Sterrato', 7624361: 'Crochet et Keypad Cracker permanents' };
  var PIECE = 'https://sunsetgames.fr/boutique-assets/suncoin-64.png';
  var SITE = 'https://sunsetgames.fr/boutique-easyrp/';
  // Catalogue en direct du site (notes, populaires, nouveautés) et avis par produit, reçus par AShopWeb
  var LIVE = null, AVIS = {};

  function P(id) { return WEB.p[id]; }
  function virgule(m) { return (Math.round(m * 10) / 10).toFixed(1).replace('.', ','); }
  /* Étoiles en SVG, au demi-point près (4,3 → 4,5 ; 4,2 → 4) */
  var ET_P = '10,1 12.6,6.6 18.7,7.3 14.2,11.5 15.4,17.5 10,14.5 4.6,17.5 5.8,11.5 1.3,7.3 7.4,6.6';
  var ET_D = '10,1 7.4,6.6 1.3,7.3 5.8,11.5 4.6,17.5 10,14.5';
  function etoiles(m) {
    var r = Math.max(0, Math.min(5, Math.round((+m || 0) * 2) / 2)), h = '';
    for (var i = 0; i < 5; i++) {
      h += '<g transform="translate(' + i * 20 + ' 0)"><polygon points="' + ET_P + '" fill="rgba(255,255,255,.16)"/>' +
        (r >= i + 1 ? '<polygon points="' + ET_P + '" fill="#ffc93c"/>' : r >= i + 0.5 ? '<polygon points="' + ET_D + '" fill="#ffc93c"/>' : '') + '</g>';
    }
    return '<svg class="etoiles" viewBox="0 0 100 20" role="img" aria-label="' + virgule(r) + ' sur 5">' + h + '</svg>';
  }

  /* ---------- Prix du site, recalculés chaque jour comme js/catalogue.js ----------
     Base : reglages.js figé à l'assemblage. Par-dessus : le prix du gérant (api/catalogue.js, reçu en direct),
     puis l'offre de Noël du jour de Paris (calendrier figé à l'assemblage, WEB.noel). */
  function jourParis(t) {
    var d = new Date(t === undefined ? Date.now() : t), j = '';
    try { j = new Intl.DateTimeFormat('fr-CA', { timeZone: 'Europe/Paris', year: 'numeric', month: '2-digit', day: '2-digit' }).format(d); } catch (e) { j = ''; }
    if (!/^\d{4}-\d{2}-\d{2}$/.test(j)) j = new Date(d.getTime() + 36e5).toISOString().slice(0, 10); // repli : heure d'hiver de Paris
    return j;
  }
  function decaler(j, n) { return new Date(Date.parse(j + 'T12:00:00Z') + n * 864e5).toISOString().slice(0, 10); }
  function noelJ(j) { return (WEB.noel && WEB.noel[j]) || null; }
  function prixNoel(j, id, cat, base) {
    var O = noelJ(j), s = String(id);
    if (!O) return null;
    if (O[6] && O[6][s] !== undefined && O[6][s] !== null) return Number(O[6][s]);
    var dans = O[4].some(function (x) { return String(x) === s; }) || O[5].indexOf(cat) >= 0;
    return dans && O[3] ? Math.round(base * (1 - O[3] / 100) * 100) / 100 : null;
  }
  function gerant(id) {
    var pr = LIVE && LIVE.produits;
    if (!pr || typeof pr !== 'object') return null;
    if (pr.length !== undefined) { for (var i = 0; i < pr.length; i++) if (pr[i] && String(pr[i].id) === String(id)) return pr[i]; return null; }
    return pr[id] && typeof pr[id] === 'object' ? pr[id] : null;
  }
  function cache(id) { var g = gerant(id); return !!(g && g.cache); }
  /* { prix, barre (prix barré ou 0), r (% de remise affiché), noel, fin (ms) } */
  function prixW(p) {
    var now = Date.now(), g = gerant(p.id) || {}, base = Math.round(p.prix * 100) / 100;
    var finie = !!g.fin && Number(g.fin) <= now;
    var x = { prix: g.prix !== undefined && g.prix !== null && !finie ? Number(g.prix) : base, barre: 0, r: 0, noel: false, fin: 0 };
    if (g.barre !== undefined && g.barre !== null && !finie) x.barre = Number(g.barre);
    if (g.fin && !finie && ((g.prix !== undefined && g.prix !== null) || x.barre)) x.fin = Number(g.fin);
    var auj = jourParis(now);
    var np = noelJ(auj) && !p.ab && p.cat !== 'bienvenue' ? prixNoel(auj, p.id, p.cat, base) : null;
    if (np !== null && np < x.prix - 0.004) {
      var ref = base, depuis = decaler(auj, -30);
      Object.keys(WEB.noel).forEach(function (j) {
        if (j < auj && j >= depuis) { var y = prixNoel(j, p.id, p.cat, base); if (y !== null && y < ref) ref = y; }
      });
      x.prix = np; x.noel = true; x.fin = Date.parse(decaler(auj, 1) + 'T00:00:00+01:00');
      x.barre = ref > np + 0.004 ? ref : 0;
    }
    if (x.barre && x.barre > x.prix + 0.004) x.r = Math.round((1 - x.prix / x.barre) * 100); else x.barre = 0;
    return x;
  }
  /* Bonus des packs de Suncoins du jour (0 sauf les jours « bonusPacks » du calendrier) */
  function bonusJour() { var O = noelJ(jourParis()); return O ? O[7] : 0; }
  /* Offre du jour : { gros, quoi, lien, rayon } ou null */
  function dealDuJour() {
    var O = noelJ(jourParis());
    if (!O || !(O[0] || O[1])) return null;
    var m = /#\/categorie\/([a-z-]+)/.exec(O[2] || ''), r = m ? m[1] : (O[5][0] || '');
    if (!r && O[4].length) { var p0 = P(O[4][0]); r = p0 ? p0.cat : ''; }
    if (!r && O[7] > 0) r = 'suncoins';
    return { gros: O[0], quoi: O[1], lien: O[2], rayon: rayon(r) ? r : '', bp: O[7] };
  }
  /* Étiquette du jour dans la barre latérale : uniquement sur le rayon concerné */
  function badgeRayon(r) {
    var d = dealDuJour();
    if (!d) return '';
    if (r === 'suncoins' && d.bp > 0) return '+' + d.bp + ' %';
    return d.rayon === r ? String(d.gros || 'Promo').slice(0, 9) : '';
  }
  function finPromoTxt(x) {
    if (!x.fin) return '';
    if (x.noel) return 'Promo du jour · se termine ce soir';
    if (jourParis(x.fin - 1) === jourParis()) return 'Promo · se termine ce soir';
    var j = Math.ceil((x.fin - Date.now()) / 864e5);
    return 'Promo · encore ' + j + ' ' + pl(j, 'jour');
  }
  function noteDe(id) {
    var n = LIVE && LIVE.notes && LIVE.notes[id];
    return n && n.length > 1 && +n[0] > 0 ? { n: +n[0], m: +n[1] } : null;
  }
  // Même logique que le site : la liste du gérant si elle existe, sinon celle du site, sans les abonnements
  function populaires() {
    var src = LIVE && LIVE.populaires && LIVE.populaires.length ? LIVE.populaires : WEB.pop.ids, vu = {}, l = [];
    src.forEach(function (x) {
      var id = x && typeof x === 'object' ? x.id : x, p = P(id);
      if (!p || p.ab || vu[id] || l.length >= 6) return;
      vu[id] = 1;
      l.push({ id: p.id, ph: (x && x.phrase) || WEB.pop.ph[id] || '' });
    });
    return l;
  }
  function nouveautes() {
    var l = [], vu = {}, pr = LIVE && LIVE.produits;
    function ok(id) { var p = P(id); if (p && !p.ab && !vu[p.id] && l.length < 6) { vu[p.id] = 1; l.push(p.id); } }
    if (pr) (pr.length !== undefined ? pr : Object.keys(pr).map(function (k) { var x = pr[k]; if (x && typeof x === 'object' && x.id === undefined) x.id = k; return x; }))
      .forEach(function (x) { if (x && x.nouveau) ok(x.id); });
    WEB.nouveaux.forEach(ok);
    return l;
  }
  function nomP(p) {
    if (VIP_NOM[p.id]) return VIP_NOM[p.id];
    var n = joli(p.nom);
    if (p.cat === 'argent') n = n.split(' sur ')[0];
    return n;
  }

  /* ---------- Données en jeu (envoyées par AShop) ---------- */
  var SLOTICO = { hat: 'chapeau', mask: 'visage', glasses: 'lunettes', scarf: 'cou', backpack: 'dos', sparkle: 'autres', box: 'autres', caisses: 'caisse' };
  var ICOS = ' accueil chapeau visage lunettes cou dos autres caisse arme voiture ped titre danse pet killcam inventaire vip pack avantage argent fidelite piece skin ';
  var CATS = [], CAT = {}, A = {}, LISTE = [], POSS = {}, OWN = {}, SLOTS = {};

  function icoCat(c) {
    if (c.weapons) return 'arme';
    var n = norm(c.name);
    if (c.sims) return 'visage';
    if (/skin/.test(n) && /arme/.test(n)) return 'arme';
    if (/voiture|vehicule/.test(n)) return 'voiture';
    if (/ped|model|personnage/.test(n) || /^\s*skins?\s*$/.test(n)) return 'ped';
    if (/danse|emote/.test(n)) return 'danse';
    if (/pet|familier/.test(n)) return 'pet';
    if (/kill/.test(n)) return 'killcam';
    if (/titre/.test(n)) return 'titre';
    if (/caisse/.test(n)) return 'caisse';
    if (/skin/.test(n)) return 'skin';
    return 'autres';
  }
  function icoSlot(s) {
    var i = s.icon ? String(s.icon) : '';
    if (SLOTICO[i]) return SLOTICO[i];
    if (i && ICOS.indexOf(' ' + i + ' ') >= 0) return i;
    return 'autres';
  }
  function parOrdre(a, b) { return (+a.order || 0) - (+b.order || 0); }
  /* « Peds jouables » s'appelle « Skins » dans la boutique (« Skins d'armes », « Skins voiture » ne bougent pas) */
  function renommer(n) {
    return String(n).replace(/\bpeds?\s+jouables?\b/gi, function (m) { return /s\s/i.test(m) || /s$/i.test(m) ? 'Skins' : 'Skin'; })
      .replace(/^\s*peds?\s*$/i, 'Skins');
  }

  function construire() {
    CATS = []; CAT = {}; A = {}; LISTE = []; POSS = {}; OWN = {}; SLOTS = {};
    (DATA.categories || []).slice().sort(parOrdre).forEach(function (c) {
      // c.caisses : onglet Reroll de l'ancienne page ; ici il a sa propre vue (vReroll)
      if (!c || c.id === undefined || c.caisses) return;
      var o = { id: String(c.id), nom: renommer(c.name || ''), types: c.types || [], sims: !!c.sims, weapons: !!c.weapons, slots: (c.slots || []).slice().sort(parOrdre) };
      o.ico = icoCat(c);
      if (o.ico === 'ped' && !/skin/i.test(o.nom)) o.nom = 'Skins';
      o.slots.forEach(function (s) { s.ico = icoSlot(s); if (s.name) s.name = renommer(String(s.name)); if (s.sub !== undefined && s.sub !== null && o.sims) SLOTS[s.key] = s; });
      CAT[o.id] = o; CATS.push(o);
    });
    (DATA.items || []).forEach(function (it) {
      if (!it || it.id === undefined) return;
      A[it.id] = it; LISTE.push(it);
    });
    // Les caisses ont leur propre onglet (Caisse mystère) : plus de rubrique « Caisses » dans les accessoires
    var tc = {};
    LISTE.forEach(function (it) { if (it.isCase) tc[it.type] = 1; });
    CATS.forEach(function (c) { c.slots = c.slots.filter(function (s) { return !(s.type && tc[s.type] && (s.sub === undefined || s.sub === null)); }); });
    (DATA.owned || []).forEach(function (o) {
      if (!o || o.pid === undefined) return;
      OWN[o.pid] = o;
      (POSS[o.id] = POSS[o.id] || []).push(o);
    });
  }
  function catOf(it) {
    for (var i = 0; i < CATS.length; i++) {
      var c = CATS[i];
      if (!c.weapons && c.types.indexOf(it.type) >= 0) return c;
    }
    return null;
  }
  function slotOk(s, it) {
    if (!s.type) return true;
    if (it.type !== s.type) return false;
    if (s.sub !== undefined && s.sub !== null) return (+it.sub || 0) === +s.sub;
    return true;
  }
  /* Emplacement portable (chapeau, lunettes...) d'un article : un seul essai par emplacement */
  function slotOfItem(it) {
    for (var i = 0; i < CATS.length; i++) {
      var c = CATS[i];
      if (!c.sims || c.types.indexOf(it.type) < 0) continue;
      for (var j = 0; j < c.slots.length; j++) {
        var s = c.slots[j];
        if (s.sub !== undefined && s.sub !== null && s.type && slotOk(s, it)) return s;
      }
    }
    return null;
  }
  function sousArticle(it) {
    var c = catOf(it), s = slotOfItem(it), t = s ? s.name : (c ? c.nom : '');
    if (it.rarity && it.rarity.name) t += (t ? ' · ' : '') + it.rarity.name;
    if (it.expire) t += (t ? ' · ' : '') + 'durée limitée';
    return t;
  }
  function solde() { return DATA.money && DATA.money.raw !== undefined ? +DATA.money.raw : 0; }
  function soldeFmt() { return DATA.money && DATA.money.fmt ? String(DATA.money.fmt) : nf(solde()); }
  function grade() { return DATA.player && DATA.player.grade ? String(DATA.player.grade).toLowerCase() : ''; }
  function estVip() { return /vip/.test(grade()); }
  function vipActuel() {
    if (!estVip()) return -1;
    for (var i = VIP_RE.length - 1; i >= 0; i--) if (VIP_RE[i].test(grade())) return i;
    return -1;
  }
  function nomGrade() {
    var i = vipActuel();
    if (i >= 0) return VIP[i][1];
    var g = grade();
    if (!g || g === 'user') return 'Joueur';
    return g.charAt(0).toUpperCase() + g.slice(1);
  }

  /* ---------- État ---------- */
  var E = {
    vue: 'accueil', slot: 'tout', tri: 'reco', budget: false, q: '', essais: [], apercu: null, carteOuverte: false, modal: null,
    panier: {}, duree: null, appoint: null, tiroir: null, arg: null, invFiltre: 'tout', armesF: 'tout',
    chaine: [], chaineT: 0, windowReady: false, closing: false, fiche: null, ficheTout: false, test: null,
    caisse: null, qte: 1, rapide: false, ouv: null, amelio: null, amArme: null, amPg: null, amConf: null, tir: null, srv: null, svConf: null, svPg: null, echDe: null, echVers: null, chx: null
  };
  function modaleOuverte() { return !!(E.modal || E.fiche || E.test || E.ouv || E.cs); }
  function catVue() { return E.vue === 'inventaire' ? CAT[E.invFiltre] : CAT[E.vue]; }

  /* ---------- Prix ---------- */
  function prixDe(it) {
    var r = +it.promo || 0;
    return { prix: r > 0 && it.pricePromo !== undefined ? +it.pricePromo : +it.price || 0, base: +it.price || 0, r: r > 0 ? r : 0 };
  }
  function prixHtml(it) {
    var x = prixDe(it);
    return '<div class="prix"><b>' + sc(x.prix) + '</b>' + (x.r ? '<s>' + nf(x.base) + '</s><em>−' + x.r + ' %</em>' : '') + '</div>';
  }
  function verrou(it) { return !!it.lockDesc && it.lockCan === false; }

  /* ---------- Essayage ---------- */
  function estEssaye(id) {
    for (var i = 0; i < E.essais.length; i++) if (String(E.essais[i].id) === String(id)) return true;
    return false;
  }
  function aAcheter() { return E.essais.filter(function (e) { return !POSS[e.id] && A[e.id]; }).map(function (e) { return e.id; }); }
  function totalSel() {
    var t = 0;
    aAcheter().forEach(function (id) { t += prixDe(A[id]).prix; });
    return t;
  }
  function envoyerEssais() { call('TryOnList', JSON.stringify(E.essais.map(function (e) { return { id: e.id, pid: e.pid || 0 }; }))); }

  /* ---------- Cartes en jeu ---------- */
  /* Les Kill Cams ont une vidéo .webm comme visuel : dans un <img> elle ne s'affiche pas (il ne restait que le halo) */
  function estVideo(u) { return /\.(webm|mp4)$/i.test(String(u || '').split('?')[0].split('#')[0]); }
  function media(u, cl) {
    if (estVideo(u)) return '<video class="' + cl + '" src="' + esc(u) + '" autoplay muted loop playsinline preload="metadata"></video>';
    return '<img class="' + cl + '" src="' + esc(u) + '" alt="">';
  }
  function visuel(it, k, extra) {
    var c = couleur(it.rarity && it.rarity.clr);
    if (it.cardImg) {
      return '<div class="vis' + (it.dark ? ' sombre' : '') + '" style="--c:' + c + '" data-a="modale" data-v="' + esc(it.id) + '" title="Voir en grand">' + media(it.cardImg, 'ci') + ic((catOf(it) || {}).ico || 'killcam', 'repli') + extra + '</div>';
    }
    var c2 = catOf(it), s = slotOfItem(it), ico = it.isCase ? 'caisse' : (s ? s.ico : (c2 ? c2.ico : 'autres'));
    var haut = !it.isCase && c2 && (c2.ico === 'ped' || c2.ico === 'danse');
    return '<div class="vis lua tileZone' + (haut ? ' haut' : '') + '" data-k="item" data-id="' + esc(it.id) + '" data-pid="' + esc(k || 0) + '" style="--c:' + c + '">' + ic(ico) + extra + '</div>';
  }
  function actionsPossede(o, it, plus) {
    var h = '<div class="actions">' + (plus || ''), w = slotOfItem(it), ex = o.extras || [];
    if (o.canOpen) h += btn('btn-s btn-sm', 'contenu', o.pid, 'Contenu') + btn('btn-p btn-sm', 'ouvrirCaisse', o.pid, 'Ouvrir');
    else if (w || !ex.length) h += btn(o.equipped ? 'btn-f btn-sm' : 'btn-p btn-sm', 'equiper', o.pid, o.equipped ? 'Retirer' : 'Équiper');
    else ex.slice(0, 2).forEach(function (x, i) {
      var n = typeof x === 'object' && x ? (x.name || '') : String(x);
      h += btn(i ? 'btn-f btn-sm' : 'btn-p btn-sm', 'extra', o.pid + '|' + n, esc(n));
    });
    h += '</div>';
    var bas = '';
    (o.params || []).slice(0, 2).forEach(function (p) { bas += btn('btn-f btn-sm', 'param', o.pid + '|' + p.paramId, esc(p.name || 'Réglage')); });
    if (+o.sellPrice > 0) bas += btn('btn-f btn-sm', 'vendre', o.pid, 'Vendre · ' + nf(o.sellPrice));
    return h + (bas ? '<div class="actions">' + bas + '</div>' : '');
  }
  function carteJeu(it) {
    var x = prixDe(it), mes = POSS[it.id] || [], o = mes[0], ess = estEssaye(it.id), caisse = !!it.isCase;
    var eq = mes.some(function (m) { return m.equipped; });
    var gauche = '';
    if (caisse && mes.length) gauche = '<span class="badge ok">Tu en as ' + mes.length + '</span>';
    else if (eq) gauche = '<span class="badge ok">Équipé</span>';
    else if (o) gauche = '<span class="badge gris">À toi</span>';
    else if (verrou(it)) gauche = '<span class="badge or">' + ic('verrou') + 'Verrouillé</span>';
    var droite = x.r && (!o || caisse) ? '<span class="badge d">Promo −' + x.r + ' %</span>' : '';
    var h = '<div class="carte' + (ess ? ' essai' : '') + '">' + visuel(it, o && !caisse ? o.pid : 0, gauche + droite);
    h += '<div class="corps"><div class="nom">' + esc(it.name) + '</div><div class="sous">' + esc(sousArticle(it)) + '</div>';
    var essBtn = btn('btn-s btn-sm', 'essayer', it.id, ess ? 'Enlever' : 'Essayer');
    if (caisse) {
      h += prixHtml(it) + '<div class="actions">' + btn('btn-p btn-sm', 'caisseVoir', it.id, mes.length ? 'Ouvrir' : 'Voir la caisse') + '</div>';
      if (verrou(it)) h += '<div class="etat verrou">' + ic('verrou') + esc(it.lockDesc) + '</div>';
    } else if (o) {
      h += '<div class="etat">' + ic('check') + 'À toi' + (mes.length > 1 ? ' · ' + mes.length + ' exemplaires' : '') + '</div>' + actionsPossede(o, it);
    } else if (verrou(it)) {
      h += prixHtml(it) + '<div class="etat verrou">' + ic('verrou') + esc(it.lockDesc) + '</div><div class="actions">' + essBtn +
        (/vip/i.test(it.lockDesc) ? btn('btn-p btn-sm', 'vue', 'vip', 'Devenir VIP') : btn('btn-f btn-sm', 'rien', null, 'Grade requis', ' disabled')) + '</div>';
    } else if (x.prix > solde()) {
      h += prixHtml(it) + '<div class="manque">Il te manque ' + sc(x.prix - solde()) + '</div><div class="actions">' + essBtn + btn('btn-p btn-sm', 'rechargerPour', it.id, 'Recharger') + '</div>';
    } else {
      h += prixHtml(it) + '<div class="actions">' + essBtn + btn('btn-p btn-sm', 'acheter', it.id, 'Acheter') + '</div>';
    }
    return h + '</div></div>';
  }
  /* Carte d'un objet possédé (inventaire) */
  function carteOwned(o) {
    var it = A[o.id] || { id: o.id, name: o.name, type: o.type, rarity: o.rarity, cardImg: o.cardImg, dark: o.dark, sub: o.sub, price: 0 };
    var gauche = o.equipped ? '<span class="badge ok">Équipé</span>' : (o.expire ? '<span class="badge gris">Temporaire</span>' : '');
    var c = catVue(), ess = estEssaye(it.id);
    var plus = c && c.sims && A[o.id] && slotOfItem(it) && !o.canOpen ? btn('btn-s btn-sm', 'essayer', it.id, ess ? 'Enlever' : 'Essayer') : '';
    var h = '<div class="carte' + (ess ? ' essai' : '') + '">' + visuel(it, o.pid, gauche);
    h += '<div class="corps"><div class="nom">' + esc(o.name || it.name) + '</div><div class="sous">' + esc(sousArticle(it)) + '</div>';
    return h + actionsPossede(o, it, plus) + '</div></div>';
  }

  /* ---------- Cabine ---------- */
  function cabine(c) {
    var h = '<div class="panneau cabine"><h3>' + ic(c.sims ? 'visage' : c.ico) + (c.sims ? 'Cabine d’essayage' : 'Aperçu') + '</h3>';
    h += '<div class="scene lua" id="previewZone"><div class="legende">' + (c.sims ? 'Ton personnage · fais-le tourner à la souris' : 'Clique sur un article pour le voir ici') + '</div></div>';
    if (!c.sims) {
      var it = A[E.apercu];
      if (!it) return h + '<p class="aide">Clique sur <b>Essayer</b> sous un article pour le voir en 3D.</p></div>';
      var x = prixDe(it), o = (POSS[it.id] || [])[0];
      h += '<div class="sur">Tu regardes</div><div class="ess"><i style="--c:' + couleur(it.rarity && it.rarity.clr) + '"></i><span>' + esc(it.name) + '</span>' + (o ? '<small>À toi</small>' : '<b>' + sc(x.prix) + '</b>') + '</div>';
      if (!o && !it.isCase && !verrou(it)) h += x.prix > solde() ? btn('btn-p btn-bloc', 'rechargerPour', it.id, 'Recharger mes Suncoins') : btn('btn-p btn-bloc', 'acheter', it.id, 'Acheter · ' + nf(x.prix));
      return h + btn('btn-f btn-bloc btn-sm', 'viderEssais', null, 'Fermer l’aperçu') + '</div>';
    }
    if (!E.essais.length) {
      return h + '<p class="aide">Clique sur <b>Essayer</b> sous un article : il apparaît sur ton perso. Combine un chapeau, des lunettes, un sac… puis achète tout d’un coup.</p></div>';
    }
    h += '<div class="sur">Tu essaies</div>';
    E.essais.forEach(function (e) {
      var it = A[e.id];
      if (!it) return;
      var s = slotOfItem(it);
      h += '<div class="ess"><i style="--c:' + couleur(it.rarity && it.rarity.clr) + '"></i><span>' + esc(it.name) + ' <small>' + esc(s ? s.name : '') + '</small></span>' +
        (POSS[it.id] ? '<small>À toi</small>' : '<b>' + sc(prixDe(it).prix) + '</b>') +
        '<button data-a="retirerEssai" data-v="' + esc(it.id) + '" title="Enlever">' + ic('x') + '</button></div>';
    });
    var n = aAcheter().length, t = totalSel();
    if (n) {
      h += '<div class="total"><span>Total · ' + n + ' ' + pl(n, 'article') + '</span><b>' + sc(t) + '</b></div>';
      if (t > solde()) h += '<div class="manque">Il te manque ' + sc(t - solde()) + '</div>' + btn('btn-p btn-bloc', 'rechargerSel', null, 'Recharger mes Suncoins');
      else h += btn('btn-p btn-bloc', 'acheterSel', null, (n > 1 ? 'Acheter la sélection · ' : 'Acheter · ') + n);
    }
    return h + btn('btn-f btn-bloc btn-sm', 'viderEssais', null, 'Tout retirer') + '</div>';
  }

  /* ---------- Vues en jeu ---------- */
  function titreJeu(c, desc) {
    return '<div class="titre"><h2>' + esc(c.nom) + '</h2><p>' + esc(desc || '') + '</p><span class="monde"><i class="sc"></i>Payé en Suncoins</span></div>';
  }
  function bandeauGrade() {
    var p = +DATA.promoPercent || 0;
    if (p <= 0) return '';
    return '<div class="bandeau ok">' + ic('piece') + '<span><b>Promo : −' + p + ' %</b> sur les articles en jeu, déjà déduits des prix affichés.</span></div>';
  }
  function trier(l) {
    l = l.slice();
    if (E.tri === 'asc') l.sort(function (a, b) { return prixDe(a).prix - prixDe(b).prix; });
    else if (E.tri === 'desc') l.sort(function (a, b) { return prixDe(b).prix - prixDe(a).prix; });
    else if (E.tri === 'promo') l.sort(function (a, b) { return prixDe(b).r - prixDe(a).r; });
    return l;
  }
  function slotCourant(c) {
    for (var i = 0; i < c.slots.length; i++) if (c.slots[i].key === E.slot) return c.slots[i];
    return null;
  }
  function vJeu(c) {
    var s = slotCourant(c);
    var l = LISTE.filter(function (it) { return !it.isCase && c.types.indexOf(it.type) >= 0 && (!s || slotOk(s, it)); });
    if (E.budget) l = l.filter(function (it) { return POSS[it.id] || prixDe(it).prix <= solde(); });
    l = trier(l);
    var h = titreJeu(c, c.sims ? 'Essaie sur ton perso avant d’acheter. Tout est payé en Suncoins.' : 'Payé en Suncoins, à toi pour de bon une fois acheté.');
    h += '<div class="outils">';
    if (c.slots.length > 1) {
      h += '<button class="puce' + (!s ? ' on' : '') + '" data-a="slot" data-v="tout">Tout</button>';
      c.slots.forEach(function (x) {
        h += '<button class="puce' + (s === x ? ' on' : '') + '" data-a="slot" data-v="' + esc(x.key) + '">' + ic(x.ico) + esc(x.name) + '</button>';
      });
      h += '<span class="sep"></span>';
    }
    h += '<span class="segs">';
    [['reco', 'Recommandés'], ['promo', 'Promos d’abord'], ['asc', 'Prix croissant'], ['desc', 'Prix décroissant']].forEach(function (t) {
      h += '<button class="puce' + (E.tri === t[0] ? ' on' : '') + '" data-a="tri" data-v="' + t[0] + '">' + t[1] + '</button>';
    });
    h += '</span>';
    h += '<button class="puce' + (E.budget ? ' on' : '') + '" data-a="budget">' + ic('piece') + 'Dans mon budget</button>';
    h += '<span class="droite">' + l.length + ' ' + pl(l.length, 'article') + '</span></div>';
    h += bandeauGrade();
    // Rayon fait seulement de cartes (killcams) : pas d'aperçu 3D, la grille prend toute la largeur
    var tous = LISTE.filter(function (it) { return !it.isCase && c.types.indexOf(it.type) >= 0; });
    var cartes = !c.sims && tous.length && tous.every(function (it) { return it.cardImg; });
    var vide = '<div class="vide">' + (E.budget ? 'Rien dans ton budget ici. ' + btn('btn-p btn-sm', 'recharger', null, 'Recharger') : 'Aucun article ici pour l’instant.') + '</div>';
    if (cartes) return h + '<div class="bandeau">' + ic('check') + '<span>Clique sur une carte pour la voir en grand.</span></div>' + (l.length ? '<div class="grille g5">' + l.map(carteJeu).join('') + '</div>' : vide);
    var grille = l.length ? '<div class="grille g4">' + l.map(carteJeu).join('') + '</div>' : vide;
    return h + '<div class="deux">' + grille + cabine(c) + '</div>';
  }
  /* Armes perm. en petites tuiles (un joueur peut en avoir plus de 40 avec les couteaux CS:GO).
     Clic sur la tuile = activer / ranger. Couteaux CS:GO (classes csgo_*) à part : un seul sorti à la fois,
     le serveur range l'autre (opti_sunset_f1menu, sv_network.lua). */
  function estCouteau(w) { return /^csgo_/.test(w['class'] || ''); }
  /* « Karambit Knife | Fade » -> ['Karambit', 'Fade'] ; une arme normale -> [nom, ''] */
  function nomArme(w) {
    var n = String(w.name || w['class'] || 'Arme'), i = n.indexOf(' | ');
    if (i < 0) return [n, ''];
    return [n.slice(0, i).replace(/ Knife$/, ''), n.slice(i + 3)];
  }
  function tuileArme(w) {
    var on = !!w.equipped, n = nomArme(w);
    return '<div class="arme-m' + (on ? ' on' : '') + '" data-a="armeEq" data-v="' + esc(w['class']) + '" title="' + (on ? 'Clique pour la ranger' : 'Clique pour l’activer') + '">' +
      '<div class="lua tileZone arme-mz" data-k="wep" data-cls="' + esc(w['class']) + '">' + ic('arme') + '</div>' +
      '<div class="arme-mn"><b>' + esc(n[0]) + '</b>' + (n[1] ? '<span>' + esc(n[1]) + '</span>' : '') + '</div>' +
      '<div class="arme-me">' + (on ? '<i class="o">' + ic('check') + 'Active</i><i class="h">Ranger</i>' : 'Activer') + '</div></div>';
  }
  function groupeArmes(titre, aide, l) {
    if (!l.length) return '';
    var nOn = l.filter(function (w) { return w.equipped; }).length;
    return '<div class="armes-gr"><div class="armes-grt"><b>' + titre + '</b><span>' + l.length + (nOn ? ' · ' + nOn + ' ' + pl(nOn, 'active') : '') + '</span>' +
      (aide ? '<em>' + aide + '</em>' : '') + '</div><div class="armes-mini">' + l.map(tuileArme).join('') + '</div></div>';
  }
  function rangsArmes() {
    if (!DATA.weaponsLoaded) return '<div class="vide">Chargement de tes armes…</div>';
    var l = (DATA.weapons || []).slice();
    if (!l.length) return '<div class="vide">Tu n’as pas encore d’arme permanente. Elles s’achètent sur la boutique, en €.</div>';
    l.sort(function (a, b) { return String(a.name || a['class']).localeCompare(String(b.name || b['class'])); });
    var armes = l.filter(function (w) { return !estCouteau(w); }), couteaux = l.filter(estCouteau);
    var nOn = l.filter(function (w) { return w.equipped; }).length, f = E.armesF;
    if ((f === 'armes' && !armes.length) || (f === 'couteaux' && !couteaux.length) || (f === 'actives' && !nOn)) f = E.armesF = 'tout';
    var h = '<div class="resume-armes"><b>' + l.length + ' ' + pl(l.length, 'arme') + ' à toi</b><span>' + nOn + ' ' + pl(nOn, 'active') + ' à chaque réapparition</span></div>';
    if (armes.length && couteaux.length || nOn) {
      h += '<div class="outils">';
      [['tout', 'Toutes · ' + l.length], ['actives', 'Actives · ' + nOn], ['armes', 'Armes · ' + armes.length], ['couteaux', 'Couteaux CS:GO · ' + couteaux.length]].forEach(function (x) {
        if ((x[0] === 'armes' && !armes.length) || (x[0] === 'couteaux' && !couteaux.length) || (x[0] === 'actives' && !nOn)) return;
        h += '<button class="puce' + (f === x[0] ? ' on' : '') + '" data-a="armesF" data-v="' + x[0] + '">' + x[1] + '</button>';
      });
      h += '</div>';
    }
    function garde(x) { return f !== 'actives' || x.equipped; }
    if (f !== 'couteaux') h += groupeArmes('Armes', '', armes.filter(garde));
    if (f !== 'armes') h += groupeArmes('Couteaux CS:GO', 'Un seul couteau sorti à la fois : en activer un range l’autre.', couteaux.filter(garde));
    return h;
  }
  /* Vitrine des armes en € sous l'inventaire : l'offre du jour d'abord, puis les populaires et les autres */
  function vitrineArmes() {
    var ids = [], vu = {};
    function ok(id) { var p = P(id); if (p && p.cat === 'armes' && !cache(p.id) && !vu[p.id] && ids.length < 8) { vu[p.id] = 1; ids.push(p.id); } }
    var tous = [];
    WEB.armes.forEach(function (f) { f.ids.forEach(function (id) { tous.push(id); }); });
    tous.filter(function (id) { return P(id) && prixW(P(id)).r; }).forEach(ok);
    populaires().forEach(function (x) { ok(x.id); });
    tous.forEach(ok);
    if (!ids.length) return '';
    var d = dealDuJour(), promo = d && d.rayon === 'armes';
    var h = '<div class="vitrine-armes"><div class="tete-v"><div><div class="sur">Boutique · payé en €</div><h3>' + (promo ? esc(d.gros) + ' ' + esc(d.quoi) : 'Complète ton arsenal') + '</h3>' +
      '<p>Des armes permanentes : achetées une fois, tu les retrouves à chaque réapparition.' + (promo ? ' <b>Promo du jour, se termine ce soir.</b>' : '') + '</p></div>' +
      btn('btn-p', 'vue', 'armes', 'Voir toutes les armes') + '</div>';
    return h + '<div class="grille g4">' + ids.map(function (id) { return carteWeb(id); }).join('') + '</div></div>';
  }
  function catWeapons() { for (var i = 0; i < CATS.length; i++) if (CATS[i].weapons) return CATS[i]; return null; }
  function puceInv(v, txt) { return '<button class="puce' + (E.invFiltre === v ? ' on' : '') + '" data-a="invFiltre" data-v="' + esc(v) + '">' + txt + '</button>'; }
  function vInventaire() {
    var mien = DATA.owned || [], cats = {}, cw = catWeapons(), f = E.invFiltre;
    mien.forEach(function (o) { var c = A[o.id] ? catOf(A[o.id]) : catOf(o); if (c) cats[c.id] = 1; });
    if (f === 'armes-perm' && !cw) f = E.invFiltre = 'tout';
    var h = '<div class="titre"><h2>Mon inventaire</h2><p>Tout ce qui est à toi. Équipe ou retire en un clic.</p></div><div class="outils">';
    h += puceInv('tout', 'Tout · ' + mien.length);
    CATS.forEach(function (c) { if (cats[c.id] && !c.weapons) h += puceInv(c.id, ic(c.ico) + esc(c.nom)); });
    if (cw) h += puceInv('armes-perm', ic('arme') + 'Armes perm.');
    h += '</div>';
    if (f === 'armes-perm') {
      h += '<div class="bandeau">' + ic('arme') + '<span>Tes armes permanentes. Clique sur une arme pour l’avoir à chaque réapparition, reclique pour la ranger.</span></div>' + rangsArmes();
      return h + vitrineArmes();
    }
    var cf = CAT[f], s = cf && cf.sims ? slotCourant(cf) : null;
    var l = mien.filter(function (o) {
      if (f === 'tout') return true;
      var it = A[o.id], c = it ? catOf(it) : catOf(o);
      return c && c.id === f && (!s || slotOk(s, it || o));
    });
    if (cf && cf.sims && cf.slots.length > 1) {
      h += '<div class="outils"><button class="puce' + (!s ? ' on' : '') + '" data-a="slot" data-v="tout">Tout</button>';
      cf.slots.forEach(function (x) { h += '<button class="puce' + (s === x ? ' on' : '') + '" data-a="slot" data-v="' + esc(x.key) + '">' + ic(x.ico) + esc(x.name) + '</button>'; });
      h += '</div>';
    }
    var caisses = mien.filter(function (o) { return o.canOpen; });
    if (caisses.length && f === 'tout') {
      h += '<div class="bandeau ok">' + ic('caisse') + '<span>Tu as <b>' + caisses.length + ' ' + pl(caisses.length, 'caisse') + '</b> à ouvrir.</span>' + btn('btn-p btn-sm', 'vue', 'caisses', 'Caisse mystère') + '</div>';
    }
    if (cf && cf.sims) return h + '<div class="deux">' + (l.length ? '<div class="grille g4">' + l.map(carteOwned).join('') + '</div>' : '<div class="vide">Rien ici pour l’instant.</div>') + cabine(cf) + '</div>';
    return h + (l.length ? '<div class="grille g6">' + l.map(carteOwned).join('') + '</div>' : '<div class="vide">Rien ici pour l’instant.</div>');
  }

  /* ---------- Caisse mystère ----------
     Les caisses sont les articles AShop « Case Opening » : it.isCase, contenu dans it.case.lots = [[id, taux], ...].
     En jeu, le Lua achète, ouvre (CaseOpen) et fait tourner la roulette en 3D par-dessus la page (CaseSpin).
     Hors du jeu (aperçu), un tirage local et une roulette HTML le remplacent. */
  var QTE_MAX = 5;
  /* Visuels des caisses (faits avec ChatGPT, originaux dans maquettes/visuels-caisses, en ligne dans boutique-assets/caisses).
     Une caisse est reliée à son visuel par son numéro AShop, avec la couleur de son halo.
     Une nouvelle caisse sans visuel prend « mystere » : lui en faire un, puis l'ajouter ici. */
  var CM_IMG = 'https://sunsetgames.fr/boutique-assets/caisses/';
  var CM_VIS = {
    781: ['animaux', '#35e08a'],   /* Caisse Animaux */
    815: ['voiture', '#ff8a1f'],   /* Caisse Skin Voiture */
    816: ['killcam', '#ff3b4f'],   /* Caisse Kill Cam */
    817: ['arme', '#a35bff'],      /* Caisse Skin Arme */
    818: ['animation', '#2fd3ff']  /* Caisse Animation */
  };
  function visDe(it) { return it && CM_VIS[it.id] || null; }
  function imgCaisse(it) { var v = visDe(it); return CM_IMG + (v ? v[0] : 'mystere') + '.webp'; }
  function visuelCaisse(it, cl) {
    return '<img class="' + cl + '" src="' + esc(imgCaisse(it)) + '" alt="" draggable="false" onerror="this.onerror=null;this.src=\'' + CM_IMG + 'mystere.webp\'">';
  }
  function caisses() { return LISTE.filter(function (it) { return it.isCase; }).sort(function (a, b) { return prixDe(a).prix - prixDe(b).prix; }); }
  function aOuvrirDe(id) { return (POSS[id] || []).filter(function (o) { return o.canOpen; }); }
  function nbAOuvrir() { return (DATA.owned || []).filter(function (o) { return o.canOpen; }).length; }
  function infoCaisse(it) { return it && it.case && typeof it.case === 'object' ? it.case : {}; }
  function clrCaisse(it) { var v = visDe(it); return couleur(v ? v[1] : infoCaisse(it).clr || (it.rarity && it.rarity.clr)); }
  function clrDe(it) { return couleur(it && it.rarity && it.rarity.clr); }
  function vendable(it) { return prixDe(it).prix > 0; }
  function icoArticle(it) { if (it.isCase) return 'caisse'; var s = slotOfItem(it), c = catOf(it); return s ? s.ico : (c ? c.ico : 'autres'); }
  /* Contenu : [{ it, r (taux), p (%) }], du plus rare au plus courant */
  function lotsDe(it) {
    var L = [], t = 0;
    (infoCaisse(it).lots || []).forEach(function (l) {
      var x = l && A[l[0]], r = l ? +l[1] : 0;
      if (x && r > 0) { L.push({ it: x, r: r }); t += r; }
    });
    L.forEach(function (l) { l.p = t ? l.r / t * 100 : 0; });
    return L.sort(function (a, b) { return a.p - b.p || prixDe(b.it).prix - prixDe(a.it).prix; });
  }
  function pct(p) {
    if (p >= 99.95) return '100 %';
    var d = p < 0.1 ? 3 : p < 1 ? 2 : p < 10 ? 1 : 0;
    return String(+p.toFixed(d)).replace('.', ',') + ' %';
  }
  /* Chances par rareté, de la plus rare à la plus courante */
  function raretes(lots) {
    var g = {}, l = [];
    lots.forEach(function (x) {
      var n = (x.it.rarity && x.it.rarity.name) || 'Commun';
      if (!g[n]) { g[n] = { n: n, c: clrDe(x.it), p: 0 }; l.push(g[n]); }
      g[n].p += x.p;
    });
    return l.sort(function (a, b) { return a.p - b.p; });
  }
  /* Ce que coûte l'ouverture de q caisses : celles déjà à toi passent d'abord */
  function devis(it, q) {
    var g = Math.min(aOuvrirDe(it.id).length, q), n = q - g;
    return { q: q, g: g, n: n, total: n * prixDe(it).prix };
  }
  function bloque(it, d) { return d.n > 0 && (verrou(it) || !vendable(it)); }
  /* Zone où le Lua pose le modèle 3D de l'article (ou l'image d'une Kill Cam) */
  function zone3d(it, cl, extra) {
    cl = 'cmz ' + cl;
    if (it.cardImg) return '<div class="' + cl + '">' + media(it.cardImg, 'ci') + extra + '</div>';
    return '<div class="' + cl + ' lua tileZone" data-k="item" data-id="' + esc(it.id) + '" data-pid="0">' + ic(icoArticle(it)) + extra + '</div>';
  }
  function carteCaisse(it) {
    var x = prixDe(it), mes = aOuvrirDe(it.id).length, p;
    if (mes) p = 'Ouvrir';
    else if (vendable(it)) p = (x.r ? '<s>' + nf(x.base) + '</s>' : '') + sc(x.prix);
    else p = 'Voir';
    return '<button class="cmh" data-a="caisse" data-v="' + esc(it.id) + '" style="--c:' + clrCaisse(it) + '"><span class="cmh-vis">' + visuelCaisse(it, 'cmh-img') +
      (mes ? '<span class="badge ok">' + mes + ' à ouvrir</span>' : '') + (x.r ? '<span class="badge d">−' + x.r + ' %</span>' : '') +
      '</span><span class="cmh-nom">' + esc(it.name) + '</span><span class="cmh-prix">' + (verrou(it) ? ic('verrou') : '') + p + '</span></button>';
  }
  /* ---------- Reroll : améliorations d'armes (addon sunseteasy_ameliorations) ----------
     Cartes envoyées par le Lua (DATA.amelio : id, nom, desc, prix, c, caisse, page). Les fiches sont dans la page (plus
     bas) : rerolls (caisse = true), compteur et échange (page = true). Sinon, si le Lua du jeu est plus ancien : son
     panneau posé sur .am-zone (collectTiles l'envoie dans SetTiles, champ « caisse »).
     Visuels (ChatGPT) : boutique-assets/caisses/reroll-<id>.webp, sinon « mystere » (cf. maquettes/visuels-caisses). */
  var AM_ICO = { compteur: 'cible', echange: 'echange' };
  function amelios() { return (DATA.amelio || []).filter(function (a) { return a && a.id; }); }
  function amelioDe(id) { var l = amelios(); for (var i = 0; i < l.length; i++) if (String(l[i].id) === String(id)) return l[i]; return null; }
  function carteReroll(a) {
    var g = amGratuits();
    return '<button class="cmh" data-a="amelio" data-v="' + esc(a.id) + '" style="--c:' + couleur(a.c) + '"><span class="cmh-vis">' +
      '<img class="cmh-img" src="' + esc(CM_IMG + 'reroll-' + a.id + '.webp') + '" alt="" draggable="false" onerror="this.onerror=null;this.src=\'' + CM_IMG + 'mystere.webp\'">' +
      '</span><span class="cmh-nom">' + esc(a.nom) +
      '</span><span class="cmh-prix' + (g ? ' gr' : '') + '">' + (g ? ic('reroll') + '<b>' + g + '</b> ' + pl(g, 'gratuit') : sc(+a.prix || 0)) + '</span></button>';
  }
  function carteService(a) {
    return '<button class="am-serv" data-a="amelio" data-v="' + esc(a.id) + '" style="--c:' + couleur(a.c) + '">' +
      '<span class="am-ico">' + ic(AM_ICO[a.id] || 'arme') + '</span>' +
      '<span class="am-txt"><b>' + esc(a.nom) + '</b><span>' + esc(a.desc || '') + '</span></span>' +
      '<span class="cmh-prix">' + sc(+a.prix || 0) + '</span><span class="am-cta">Acheter</span></button>';
  }
  /* ---------- Reroll : fiches dans la page ----------
     Reroll d'arme : tes armes à gauche, la scène au centre, les raretés à droite. Couleurs : une carte par couleur.
     AMS = l'état envoyé par le Lua (window.AmelioEtat ; addon sunseteasy_ameliorations, cl_caisses.lua) : raretés, ce que
     donne chacune, armes du joueur et leurs bonus, couleurs. Le serveur paie et tire ; la page met le résultat en scène
     (window.AmelioResultat). Les chances ne sont jamais envoyées ici.
     Un tirage : E.tir = { k: 'arme' | 'couleurs', fiche, etat: attente | roule | fini, i (case allumée), r (résultat) }.
     La fiche peut être redessinée à tout moment (tout()) : tout se lit dans E.tir, rien n'est gardé dans la page. */
  var AMS = null, AMS_SUIVANT = null, SANS_IMG = {};
  var ARME_SITE = typeof CLS === 'object' && CLS ? CLS : {};
  var TIR_MS = 4300, TIR_PAS = 28, ARMES_PAGE = 9;
  function amDansPage(a) { return !!(a.caisse || a.page) && (!GM || (window.gmod && typeof window.gmod.AmelioAction === 'function')); }
  function amListe(x) { return x && typeof x === 'object' && x.length !== undefined ? x : []; }
  function amToutes() { return AMS ? amListe(AMS.armes) : []; }
  function amArmes() { return amToutes().filter(function (x) { return x && !x.h; }); }
  function amArme(c) { var l = amToutes(); for (var i = 0; i < l.length; i++) if (l[i] && l[i].c === c) return l[i]; return null; }
  function amRar(i) { var r = AMS ? amListe(AMS.rar)[i - 1] : null; return r ? { n: String(r.n || ''), c: couleur(r.c) } : { n: '', c: '#c9d4ef' }; }
  function amAnnonce() { return AMS && +AMS.annonce ? +AMS.annonce : 5; }
  function amBonus(w, typ) { var e = w && w['a_' + typ]; return e && typeof e === 'object' ? e : null; }
  /* Bonus de l'arme, en comptant le tirage qui vient de finir (l'état du Lua peut arriver juste après) */
  function amCourant(w, typ) {
    var T = E.tir;
    if (T && T.k === 'arme' && T.etat === 'fini' && T.typ === typ && w && T.cls === w.c) return { r: T.r.rar, t: T.r.texte, v: T.r.valeur };
    return amBonus(w, typ);
  }
  function amPaliers(w, typ) {
    if (typ === 'chargeur' && w && amListe(w.pc).length) return amListe(w.pc);
    var t = AMS && AMS.types && AMS.types[typ];
    return t ? amListe(t.p) : [];
  }
  function amCouleur(id) { var l = AMS ? amListe(AMS.coul) : []; for (var i = 0; i < l.length; i++) if (l[i] && l[i].id === id) return l[i]; return null; }
  function amPrix(a) { return Math.max(0, +a.prix || 0); }
  /* Rerolls gratuits (donnés par le gérant) : le serveur les prend avant les Suncoins, sur n'importe quel reroll */
  function amGratuits() { return AMS ? Math.max(0, Math.floor(+AMS.gratuits || 0)) : 0; }
  function amPaye(a) { return amGratuits() > 0 ? 0 : amPrix(a); }
  function grTxt(g) { return g + ' ' + pl(g, 'reroll') + ' ' + pl(g, 'gratuit'); }
  function amAppliquer() { if (AMS_SUIVANT) { AMS = AMS_SUIVANT; AMS_SUIVANT = null; } }
  /* « +13 à +14 % de dégâts » -> ['+13 à +14 %', 'de dégâts'] ; « 31 à 36 balles » -> ['31 à 36', 'balles'] */
  function rrVal(t) { var m = /^(.*\d(?:\s?%)?)\s+(\D+)$/.exec(String(t || '')); return m ? [m[1], m[2]] : [String(t || ''), '']; }
  function rrCourt(typ, t) { return typ === 'chargeur' ? String(t || '') : rrVal(t)[0]; }
  function rrRetour() { return '<button class="btn btn-f cm-retour" data-a="amelio" data-v="">' + ic('fleche') + 'Retour aux rerolls</button>'; }
  function rrArt(id) {
    return '<img class="rr-art" src="' + esc(CM_IMG + 'reroll-' + id + '.webp') + '" alt="" draggable="false" onerror="this.onerror=null;this.src=\'' + CM_IMG + 'mystere.webp\'">';
  }
  /* Image d'une arme : celle du site si l'arme est vendue sur la boutique, sinon l'icône du jeu posée par le Lua */
  function imgArme(c, cl) {
    var id = ARME_SITE[c], p = id ? P(id) : null;
    if (p && p.img && !SANS_IMG[c]) return '<span class="rr-im ' + cl + '"><img src="' + esc(p.img) + '" data-arme="' + esc(c) + '" alt="" draggable="false"></span>';
    return '<span class="rr-im ' + cl + '"><span class="lua tileZone" data-k="wep" data-cls="' + esc(c) + '">' + ic('arme') + '</span></span>';
  }
  function rrCta(txt, prix, extra) {
    return '<button class="rr-cta cm-brille' + (extra || '') + '" data-a="amLancer">' + txt + '<span class="rr-px">' + (amGratuits() ? 'Gratuit' : sc(prix)) + '</span></button>';
  }
  function rrEclats() {
    var h = '<span class="rr-eclats">';
    for (var i = 0; i < 16; i++) h += '<i style="--a:' + Math.round(i * 22.5 + Math.random() * 14) + 'deg;--d:' + (9 + Math.random() * 9).toFixed(1) + 'rem;--t:' + (0.7 + Math.random() * 0.6).toFixed(2) + 's"></i>';
    return h + '</span>';
  }
  function confArme() { return E.amConf && Date.now() - E.amConf.t < 5000 ? E.amConf.k : ''; }

  /* Fiche d'un reroll d'arme (chargeur, canon, poignée, rechargement) */
  function vRerollArme(a0) {
    var typ = String(a0.id), h = '<div class="cm am rr" style="--c:' + couleur(a0.c) + '">' + rrRetour();
    if (!AMS || !AMS.charge) return h + '<div class="vide">Chargement de tes améliorations…</div></div>';
    var l = amArmes();
    if (!l.length) {
      if (!AMS.armesOk) return h + '<div class="vide">Chargement de tes armes…</div></div>';
      return h + '<div class="vide rr-vide"><b>Aucune arme à améliorer pour l’instant.</b><span>Prends une arme en main, ou achète une arme permanente : elle apparaîtra ici.</span>' +
        btn('btn-p', 'vue', 'armes', 'Voir les armes') + '</div></div>';
    }
    var T = E.tir && E.tir.k === 'arme' && E.tir.fiche === typ ? E.tir : null;
    var roule = !!T && T.etat !== 'fini', fini = !!T && T.etat === 'fini';
    var w = (T && amArme(T.cls)) || amArme(E.amArme) || amArme(AMS.main) || l[0];
    E.amArme = w.c;
    var cur = amCourant(w, typ), prix = amPrix(a0), g = amGratuits(), paye = amPaye(a0), ann = amAnnonce(), i;

    /* Tes armes */
    var pages = Math.ceil(l.length / ARMES_PAGE);
    if (E.amPg === null || E.amPg >= pages) E.amPg = Math.floor(Math.max(0, l.indexOf(w)) / ARMES_PAGE);
    h += '<div class="rr-f"><div class="rr-col"><div class="rr-tete"><h3>Tes armes</h3><span>' + l.length + ' ' + pl(l.length, 'possédée') + '</span></div>';
    l.slice(E.amPg * ARMES_PAGE, (E.amPg + 1) * ARMES_PAGE).forEach(function (x) {
      var e = x === w ? cur : amBonus(x, typ), r = e ? amRar(+e.r || 1) : null;
      h += '<button class="rr-arme' + (x === w ? ' on' : '') + '" data-a="amArme" data-v="' + esc(x.c) + '"' + (roule ? ' disabled' : '') + '>' + imgArme(x.c, 'pt') +
        '<span class="rr-arme-t"><b>' + esc(x.n) + '</b>' + (e ? '<span style="color:' + r.c + '">' + esc(rrCourt(typ, e.t)) + ' · ' + esc(r.n) + '</span>' : '<span>Pas encore amélioré</span>') + '</span></button>';
    });
    if (pages > 1) {
      h += '<div class="rr-pg"><button class="btn btn-f btn-sm" data-a="amPage" data-v="' + (E.amPg - 1) + '"' + (E.amPg <= 0 || roule ? ' disabled' : '') + ' title="Armes précédentes">' + ic('fleche') + '</button><span>' + (E.amPg + 1) + ' / ' + pages + '</span>' +
        '<button class="btn btn-f btn-sm" data-a="amPage" data-v="' + (E.amPg + 1) + '"' + (E.amPg >= pages - 1 || roule ? ' disabled' : '') + ' title="Armes suivantes">' + ic('fleche') + '</button></div>';
    }
    h += '</div>';

    /* La scène */
    var rg = fini ? amRar(T.r.rar) : null, grand = fini && T.r.rar >= ann, neuf = fini && Date.now() - T.tf < 1500;
    var teinte = fini ? rg.c : (roule && T.i ? amRar(T.i).c : couleur(a0.c));
    h += '<div class="rr-scene' + (roule ? ' tire' : '') + (fini ? ' fini' : '') + (neuf ? ' neuf' : '') + (grand ? ' grand' : '') + '" style="--r:' + teinte + '">';
    h += '<div class="rr-s-tete">' + rrArt(typ) + '<div class="rr-s-t"><h2>' + esc(a0.nom) + '</h2><p>' + esc(a0.desc || '') + '</p></div><div class="rr-prix">' + (g ? '<b class="rr-gratuit">Gratuit</b><span>' + g + ' ' + pl(g, 'restant') + '</span>' : '<b>' + sc(prix) + '</b><span>le reroll</span>') + '</div></div>';
    h += '<div class="rr-plateau"><i class="rr-an a1"></i><i class="rr-an a2"></i><i class="rr-rayons"></i>' + (neuf ? '<i class="rr-flash"></i>' + (grand ? rrEclats() : '') : '') + imgArme(w.c, 'gd');
    if (fini) {
      h += '<div class="rr-gain"><span class="rr-g-r">' + esc(rg.n) + '</span><b class="rr-g-v">' + esc(T.r.texte) + '</b>' + (grand ? '<span class="rr-g-a">' + ic('annonce') + 'Annoncé à tout le serveur !</span>' : '') + '</div>';
    } else if (roule) {
      h += '<div class="rr-gain"><span class="rr-g-r" id="rrGr">' + (T.i ? esc(amRar(T.i).n) : 'Tirage…') + '</span><b class="rr-g-v" id="rrGv">' + (T.i ? esc(rrVal(amPaliers(w, typ)[T.i - 1])[0]) : '?') + '</b></div>';
    } else {
      h += '<div class="rr-gain"><span class="rr-g-r">Arme choisie</span><b class="rr-g-v">' + esc(w.n) + '</b></div>';
    }
    h += '</div><div class="rr-bas">';
    var note = (g ? 'Tu as ' + grTxt(g) + ' : ce reroll ne te coûte rien. ' : '') + 'Le nouveau résultat remplace l’ancien, même s’il est moins bon.' +
      (!g && AMS.seuil !== undefined ? ' Chaque reroll payé : +1 point (' + amPoints() + ' / ' + amSeuil() + ' pour un ' + esc(amRar(amLeg()).n) + ' au choix).' : '');
    if (fini) {
      var av = T.avant, v = ['Première amélioration', ''];
      if (av) v = T.r.valeur > av.v ? ['Mieux qu’avant', ' haut'] : T.r.valeur < av.v ? ['Moins bien qu’avant', ' bas'] : ['Pareil qu’avant', ''];
      h += '<div class="rr-act"><small>' + (av ? 'Avant : ' + esc(rrCourt(typ, av.t)) + ' · ' + esc(amRar(+av.r || 1).n) : esc(w.n)) + '</small><b class="rr-verdict' + v[1] + '">' + v[0] + '</b></div>';
    } else {
      h += '<div class="rr-act"><small>Bonus actuel' + (cur ? '<span class="rr-chip" style="--k:' + amRar(+cur.r || 1).c + '">' + esc(amRar(+cur.r || 1).n) + '</span>' : '') + '</small><b>' + (cur ? esc(cur.t) : 'Pas encore amélioré') + '</b></div>';
    }
    if (roule) h += '<button class="rr-cta" disabled>Tirage en cours…</button>';
    else if (paye > solde()) {
      h += '<button class="rr-cta" data-a="recharger">Recharger mes Suncoins</button>';
      note = '<span class="manque">Il te manque ' + sc(paye - solde()) + ' pour ce reroll.</span>';
    } else if (cur && confArme() === w.c + '|' + typ) {
      h += rrCta('Remplacer ton ' + esc(amRar(+cur.r || 1).n) + ' ?', prix, ' conf');
      note = '<span class="manque">Ton bonus actuel sera perdu. Clique encore pour confirmer.</span>';
    } else h += rrCta(fini ? 'Relancer' : cur ? 'Relancer le reroll' : 'Lancer le reroll', prix);
    h += '</div><p class="rr-note">' + note + '</p></div>';

    /* Les raretés, de la plus rare à la plus courante */
    var pal = amPaliers(w, typ);
    h += '<div class="rr-col"><div class="rr-tete"><h3>Ce que tu peux obtenir</h3></div>';
    for (i = amListe(AMS.rar).length; i >= 1; i--) {
      var R = amRar(i), pv = rrVal(pal[i - 1]), ici = !!cur && +cur.r === i, gagne = fini && T.r.rar === i;
      h += '<div class="rr-p' + (ici ? ' ici' : '') + ((roule && T.i === i) || gagne ? ' on' : '') + (gagne ? ' gagne' : '') + '" data-r="' + i + '" style="--k:' + R.c + '"><i></i><span class="rr-p-n"><b>' + esc(R.n) + '</b>' +
        (i >= ann ? '<small>' + ic('annonce') + 'Annoncé à tout le serveur</small>' : '') + (ici ? '<small class="ici">' + ic('check') + 'Ton arme est ici</small>' : '') +
        '</span><span class="rr-p-v">' + esc(pv[0]) + (pv[1] ? '<small>' + esc(pv[1]) + '</small>' : '') + '</span></div>';
    }
    return h + '</div></div></div>';
  }

  /* Fiche du reroll Couleurs : la collection en cartes, traçantes puis flammes */
  function rrCarte(x, i, eq, T, roule, gagne, neuf) {
    var R = amRar(+x.r || 1), o = !!x.o, e = o && x.id === eq, g = !!gagne && x.id === gagne;
    return '<button class="rr-c' + (o ? ' o' : '') + (e ? ' eq' : '') + (roule && T.i === i ? ' on' : '') + (g ? ' gagne' + (neuf ? ' neuf' : '') : '') + '" data-a="amPorter" data-v="' + esc(x.t + '|' + x.id) + '" data-i="' + i +
      '" style="--k:' + couleur(x.c) + ';--q:' + R.c + '"' + (!o || roule ? ' disabled' : '') + (o ? ' title="' + (e ? 'Retirer cette couleur' : 'Équiper cette couleur') + '"' : '') + '>' +
      '<span class="rr-c-vis ' + (x.t === 'flamme' ? 'v-fl' : 'v-tr') + (x.e ? ' e-' + esc(x.e) : '') + '"><i></i>' + (o ? '' : ic('verrou')) + '</span><b>' + esc(x.n) + '</b><span class="rr-c-r">' + esc(R.n) + '</span>' +
      '<span class="rr-c-e">' + (e ? 'Équipée' : o ? 'À toi' : 'À débloquer') + '</span></button>';
  }
  function vRerollCouleurs(a0) {
    var h = '<div class="cm am rr" style="--c:' + couleur(a0.c) + '">' + rrRetour();
    if (!AMS || !AMS.charge) return h + '<div class="vide">Chargement de ta collection…</div></div>';
    var L = amListe(AMS.coul), T = E.tir && E.tir.k === 'couleurs' ? E.tir : null;
    var roule = !!T && T.etat !== 'fini', fini = !!T && T.etat === 'fini', prix = amPrix(a0), paye = amPaye(a0), g = amGratuits(), ann = amAnnonce();
    var neuf = fini && Date.now() - T.tf < 1500;
    h += '<div class="rr-ban">' + rrArt('couleurs') + '<div class="rr-ban-t"><h2>' + esc(a0.nom) + '</h2><p>Une couleur de balle traçante ou de flamme, au hasard. Elle est à toi pour toujours, sur toutes tes armes.</p></div><div class="rr-ban-a">';
    if (fini) {
      var X = amCouleur(T.r.couleur), Rg = amRar(T.r.rar), eqX = X && (X.t === 'flamme' ? AMS.flEq : AMS.trEq) === X.id;
      var suite = T.r.rendu > 0 ? 'Déjà dans ta collection : ' + sc(T.r.rendu) + ' te sont rendus.' : eqX ? 'Débloquée et équipée sur toutes tes armes !' : 'Débloquée ! Clique sa carte pour l’équiper.';
      h += '<div class="rr-res' + (neuf ? ' neuf' : '') + '" style="--r:' + Rg.c + ';--k:' + couleur(X && X.c) + '"><i class="rr-orbe' + (X && X.e ? ' e-' + esc(X.e) : '') + '"></i><div><small>' + esc(Rg.n) + ' · ' + (X && X.t === 'flamme' ? 'Flamme du canon' : 'Balle traçante') +
        '</small><b>' + esc(X ? X.n : 'Couleur') + '</b><span>' + suite + (T.r.rar >= ann ? ' Tout le serveur est prévenu !' : '') + '</span></div></div>' +
        '<div class="rr-res-b"><button class="btn btn-f" data-a="amGarder">OK</button>' + (paye > solde() ? '<button class="rr-cta" data-a="recharger">Recharger mes Suncoins</button>' : rrCta('Relancer', prix)) + '</div>';
    } else {
      if (roule) h += '<button class="rr-cta" disabled>Tirage en cours…</button>';
      else if (paye > solde()) h += '<button class="rr-cta" data-a="recharger">Recharger mes Suncoins</button>';
      else h += rrCta('Lancer le reroll', prix);
      h += '<p class="rr-note">' + (paye > solde() && !roule ? '<span class="manque">Il te manque ' + sc(paye - solde()) + ' pour ce reroll.</span>' :
        (g ? 'Tu as ' + grTxt(g) + ' : ce reroll ne te coûte rien. ' : '') + 'Couleur déjà obtenue : ' + sc(+AMS.rendu || 0) + ' rendus. ' + amRar(amAnnonce()).n + ' et mieux : tout le serveur est prévenu.') + '</p>';
    }
    h += '</div></div>';
    [['traceur', 'Balles traçantes', AMS.trEq], ['flamme', 'Flammes du canon', AMS.flEq]].forEach(function (g) {
      var l = [], nb = 0;
      L.forEach(function (x, i) { if (x && x.t === g[0]) { l.push([x, i + 1]); if (x.o) nb++; } });
      if (!l.length) return;
      h += '<div class="rr-rang"><div class="rr-tete g"><h3>' + g[1] + '</h3><span>' + nb + ' sur ' + l.length + (nb ? ' · clique une couleur à toi pour l’équiper' : '') + '</span></div><div class="rr-cartes">';
      l.forEach(function (y) { h += rrCarte(y[0], y[1], g[2], T, roule, fini ? T.r.couleur : '', neuf); });
      h += '</div></div>';
    });
    return h + '</div>';
  }

  /* ---------- Le tirage ----------
     Pendant l'attente de la réponse, les cases s'allument vite. À la réponse, un parcours qui ralentit et finit sur le
     résultat : les raretés une à une pour une arme, des cartes au hasard pour une couleur. */
  var tirMin = null;
  function tirEnCours() { return !!(E.tir && E.tir.etat !== 'fini'); }
  function tirVisible(T) { return E.vue === 'reroll' && E.amelio === T.fiche && !E.closing; }
  /* En quittant une fiche : le résultat affiché s'en va (un tirage en cours continue, il finira en message) */
  function tirOublier() { if (E.tir && E.tir.etat === 'fini') E.tir = null; E.amConf = null; E.amPg = null; E.svPg = null; srvOublier(); }
  function tirArret() { clearTimeout(tirMin); tirMin = null; }
  function tirAbandon() { tirArret(); E.tir = null; amAppliquer(); }
  function tirDelais(n) {
    var a = 1, q = Math.pow(9, 1 / Math.max(1, n - 1)), l = [], s = 0, k;
    for (k = 0; k < n; k++) { l.push(a); s += a; a *= q; }
    return l.map(function (x) { return Math.round(x / s * TIR_MS); });
  }
  function tirSuivant(T) {
    if (T.k === 'arme') return T.i % (amListe(AMS.rar).length || 6) + 1;
    var m = amListe(AMS.coul).length || 1, i = T.i;
    while (m > 1 && i === T.i) i = 1 + Math.floor(Math.random() * m);
    return i || 1;
  }
  /* Allume la case i, directement dans la page (pas de rendu complet à chaque pas) */
  function tirPas(T, i) {
    T.i = i;
    var k;
    if (T.k === 'arme') {
      var ps = document.querySelectorAll('#page .rr-p'), R = amRar(i), s = $('#page .rr-scene'), a = $('#rrGr'), b = $('#rrGv');
      for (k = 0; k < ps.length; k++) ps[k].classList.toggle('on', +ps[k].getAttribute('data-r') === i);
      if (s) s.style.setProperty('--r', R.c);
      if (a) a.textContent = R.n;
      if (b) b.textContent = rrVal(amPaliers(amArme(T.cls), T.typ)[i - 1])[0];
    } else {
      var cs = document.querySelectorAll('#page .rr-c');
      for (k = 0; k < cs.length; k++) cs[k].classList.toggle('on', +cs[k].getAttribute('data-i') === i);
    }
    if (tirVisible(T)) call('AmelioSon', 'tic');
  }
  function tirBoucle() {
    tirArret();
    var T = E.tir;
    if (!T || T.etat === 'fini' || !AMS) return;
    if (T.etat === 'attente') {
      if (Date.now() - T.t > 10000) {
        tirAbandon();
        toast('Le serveur ne répond pas. Réessaie dans un instant.', '', true);
        if (!E.closing) tout();
        return;
      }
      tirPas(T, tirSuivant(T));
      tirMin = setTimeout(tirBoucle, 75);
      return;
    }
    var p = T.plan[T.p++];
    if (!p) { tirFin(); return; }
    tirPas(T, p[0]);
    tirMin = setTimeout(tirBoucle, p[1]);
  }
  function tirTexte(T) {
    var r = ' (<b>' + esc(amRar(T.r.rar).n) + '</b>)';
    if (T.k === 'arme') return esc(T.r.texte) + (T.nom ? ' sur ' + esc(T.nom) : '') + r;
    var X = amCouleur(T.r.couleur);
    return esc(X ? (X.t === 'flamme' ? 'flamme ' : 'traçante ') + X.n : 'une couleur') + r + (T.r.rendu > 0 ? ', déjà à toi : ' + nf(T.r.rendu) + ' Suncoins rendus' : '');
  }
  function tirFin() {
    tirArret();
    var T = E.tir;
    if (!T || !T.r) return;
    T.etat = 'fini'; T.tf = Date.now();
    amAppliquer();
    var w = T.k === 'arme' ? amArme(T.cls) : amCouleur(T.r.couleur);
    if (w && T.k === 'arme') w['a_' + T.typ] = { v: T.r.valeur, r: T.r.rar, t: T.r.texte };
    else if (w) w.o = true;
    if (!E.closing) call('AmelioSon', T.r.rar >= amAnnonce() ? 'rare' : 'fin');
    /* Fiche quittée pendant le tirage : le résultat arrive en message */
    if (!tirVisible(T)) { E.tir = null; toast('Ton reroll : ' + tirTexte(T)); }
    if (!E.closing) tout();
  }
  function tirLancer() {
    var a0 = E.amelio ? amelioDe(E.amelio) : null;
    if (!a0 || !AMS || tirEnCours() || srvAttente() || !amDansPage(a0)) return;
    var id = String(a0.id), prix = amPaye(a0), T = { fiche: id, etat: 'attente', t: Date.now(), i: 0, r: null, aff: solde() - prix };
    if (prix > solde()) { E.tiroir = 'recharge'; E.arg = { besoin: prix - solde() }; return; }
    if (id === 'couleurs') T.k = 'couleurs';
    else {
      var w = amArme(E.amArme), cur = w ? amCourant(w, id) : null, cle = w ? w.c + '|' + id : '';
      if (!w) return;
      /* Un bon tirage (Épique et plus) ne se remplace pas d'un seul clic */
      if (cur && +cur.r >= 4 && confArme() !== cle) {
        E.amConf = { k: cle, t: Date.now() };
        setTimeout(function () { if (E.amConf && !confArme()) { E.amConf = null; if (!E.closing && !tirEnCours()) tout(); } }, 5200);
        return;
      }
      T.k = 'arme'; T.typ = id; T.cls = w.c; T.nom = w.n;
      T.avant = cur ? { r: +cur.r || 1, t: String(cur.t || ''), v: +cur.v || 0 } : null;
    }
    E.amConf = null;
    E.tir = T;
    if (T.k === 'arme') call('AmelioAction', 'arme', T.typ, T.cls);
    else call('AmelioAction', 'couleurs');
    setTimeout(tirBoucle, 0);
  }
  /* État du joueur, envoyé par le Lua. Pendant un tirage il attend la fin : il contient déjà le résultat. */
  window.AmelioEtat = function (d) {
    if (!d || typeof d !== 'object') return;
    if (tirEnCours()) { AMS_SUIVANT = d; return; }
    AMS = d; AMS_SUIVANT = null;
    if (srvAttente()) E.srv.vu = true;
    if (E.vue === 'reroll' && !E.closing) tout();
  };
  /* ---------- Options du gérant : dons de rerolls gratuits ----------
     Le bouton n'apparaît que pour le compte du gérant (AMS.admin, posé par le Lua). Ce n'est que de l'affichage :
     le serveur (sv_ameliorations.lua) n'accepte ces demandes que de son SteamID, et revérifie tout.
     Chaque don demande un 2e clic. ADM = la réponse du serveur : { ok, msg, joueurs: [{ s, n, g, c }] }. */
  var ADM = null, ADM_N = [1, 2, 5, 10, 20, 50];
  function admEtat() { if (!E.adm) E.adm = { ouvert: false, sel: '', n: 1, conf: null, attente: 0, msg: null, tri: 'nom' }; return E.adm; }
  /* tri « payes » : ceux qui ont payé le plus de rerolls d'abord (r = rerolls payés en Suncoins, compté par le serveur) */
  function admJoueurs() {
    var l = ADM ? amListe(ADM.joueurs).slice() : [];
    if (admEtat().tri === 'payes') l.sort(function (a, b) { return (+b.r || 0) - (+a.r || 0) || String(a.n).localeCompare(String(b.n)); });
    return l;
  }
  function admPayes(x) { var r = Math.max(0, Math.floor(+x.r || 0)); return '<i class="adm-r' + (r ? '' : ' zero') + '">' + r + ' ' + pl(r, 'payé') + '</i>'; }
  function admJoueur(s) { var l = admJoueurs(); for (var i = 0; i < l.length; i++) if (l[i] && l[i].s === s) return l[i]; return null; }
  function admConf(k) { var D = admEtat(); return !!D.conf && D.conf.k === k && Date.now() - D.conf.t < 5000; }
  function admAttente() { var D = admEtat(); return !!D.attente && Date.now() - D.attente < 10000; }
  function admBouton(k, txt, conf, cl, off) {
    var c = admConf(k);
    return '<button class="btn ' + (c ? 'btn-p adm-conf' : cl) + '" data-a="admDo" data-v="' + k + '"' + (off || admAttente() ? ' disabled' : '') + '>' + (c ? conf : txt) + '</button>';
  }
  function vAdmin() {
    var D = admEtat();
    var h = '<div class="cm-sec adm-sec"><button class="btn btn-f adm-ouvrir" data-a="admOuvrir">' + ic('verrou') + (D.ouvert ? 'Fermer les options' : 'Options') + '</button>';
    if (!D.ouvert) return h + '</div>';
    var l = admJoueurs(), j = admJoueur(D.sel), n = D.n, nb = l.length, qui = j ? esc(j.n) : 'un joueur';
    h += '<div class="adm"><div class="adm-tete"><h3>' + ic('reroll') + 'Rerolls gratuits</h3><span>Réservé à ton compte. Chaque don est noté dans le journal des rerolls.</span>' +
      '<div class="adm-tri"><span>Trier :</span>' +
      [['nom', 'Nom'], ['payes', 'Rerolls payés']].map(function (t) { return '<button class="puce' + (D.tri === t[0] ? ' on' : '') + '" data-a="admTri" data-v="' + t[0] + '">' + t[1] + '</button>'; }).join('') + '</div>' +
      '<button class="btn btn-f btn-sm" data-a="admListe"' + (admAttente() ? ' disabled' : '') + '>Actualiser</button></div><div class="adm-cols"><div class="adm-j">';
    if (!ADM) h += '<div class="vide">Chargement des joueurs…</div>';
    else if (!nb) h += '<div class="vide">Aucun joueur connecté.</div>';
    else l.forEach(function (x) {
      var k = Math.max(0, Math.floor(+x.g || 0));
      h += '<button class="adm-p' + (x.s === D.sel ? ' on' : '') + '" data-a="admJ" data-v="' + esc(x.s) + '"><b>' + esc(x.n) + '</b><span>' + admPayes(x) +
        '<i class="adm-sep">·</i>' + (x.c ? k + ' ' + pl(k, 'gratuit') : 'chargement…') + '</span></button>';
    });
    h += '</div><div class="adm-a"><div class="adm-l">Combien de rerolls gratuits ?</div><div class="adm-n">' +
      ADM_N.map(function (k) { return '<button class="puce' + (k === n ? ' on' : '') + '" data-a="admN" data-v="' + k + '">' + k + '</button>'; }).join('') + '</div>';
    if (j) {
      var kj = Math.max(0, Math.floor(+j.g || 0));
      h += '<div class="adm-choisi"><span>Joueur choisi : <b>' + esc(j.n) + '</b> · ' + admPayes(j) + ' en tout</span><span class="adm-cpt' + (j.c && kj ? ' ok' : '') + '">' +
        (j.c ? ic('reroll') + '<b>' + kj + '</b> ' + pl(kj, 'gratuit') + ' en ce moment' : 'chargement…') + '</span></div>';
    } else h += '<div class="adm-l">Choisis un joueur dans la liste</div>';
    h += admBouton('donner', 'Donner ' + n + ' à ' + qui, 'Confirmer : ' + n + ' à ' + qui + ' ?', 'btn-p', !j);
    h += admBouton('retirer', 'Retirer ' + n + ' à ' + qui, 'Confirmer : retirer ' + n + ' à ' + qui + ' ?', 'btn-f', !j);
    h += '<div class="adm-l">Tout le serveur</div>';
    h += admBouton('hasard', 'Donner ' + n + ' à un joueur au hasard', 'Confirmer : ' + n + ' à un joueur tiré au sort ?', 'btn-f', nb < 2);
    h += admBouton('tous', 'Donner ' + n + ' à chacun des ' + nb + ' ' + pl(nb, 'joueur'), 'Confirmer : ' + n + ' à chacun des ' + nb + ' ' + pl(nb, 'joueur') + ' ?', 'btn-f', !nb);
    if (admAttente()) h += '<p class="adm-msg">Envoi au serveur…</p>';
    else if (D.msg) h += '<p class="adm-msg ' + (D.msg.ok ? 'ok' : 'err') + '">' + esc(D.msg.txt) + '</p>';
    return h + '</div></div></div></div>';
  }
  /* Tant que le panneau est ouvert, le serveur y pousse les compteurs en direct ; on le lui rappelle toutes les 4 minutes */
  function admVeille() {
    clearTimeout(E.admT);
    E.admT = setTimeout(function () {
      var D = admEtat();
      if (!D.ouvert || E.closing) return;
      if (!admAttente()) call('AmelioAdmin', 'liste', 0, '');
      admVeille();
    }, 240000);
  }
  window.AmelioAdminInfo = function (d) {
    if (!d || typeof d !== 'object') return;
    ADM = d;
    var D = admEtat(), msg = typeof d.msg === 'string' ? d.msg : '';
    if (msg) { D.attente = 0; D.msg = { ok: !!d.ok, txt: msg }; toast(esc(msg), '', !d.ok); }
    if (D.sel && !admJoueur(D.sel)) D.sel = '';
    if (E.vue === 'reroll' && !E.amelio && !E.closing) tout();
  };
  /* Réponse du serveur à un tirage ou à un changement de couleur portée */
  window.AmelioResultat = function (r) {
    if (!r || typeof r !== 'object') return;
    var T = E.tir, msg = esc(typeof r.message === 'string' && r.message ? r.message : 'Impossible pour le moment.');
    if (r.quoi === 'porter') {
      if (!r.ok) { toast(msg, '', true); call('AmelioDemande'); }
      return;
    }
    if (r.quoi === 'choix') { chxResultat(r, msg); return; }
    if (r.quoi === 'compteur' || r.quoi === 'echange') { srvResultat(r, typeof r.message === 'string' && r.message ? msg : 'C’est fait !'); return; }
    if (!T || T.etat !== 'attente' || T.k !== r.quoi || !AMS) {
      /* Réponse arrivée après l'abandon : le tirage a quand même eu lieu */
      if (!r.ok) toast(msg, '', true);
      else { toast('Ton reroll est fait : le résultat est sur la fiche.'); call('AmelioDemande'); }
      return;
    }
    if (!r.ok) { tirAbandon(); toast(msg, '', true); if (!E.closing) tout(); return; }
    T.r = { rar: Math.max(1, Math.floor(+r.rarete) || 1), valeur: +r.valeur || 0, texte: String(r.texte || ''), couleur: String(r.couleur || ''), rendu: Math.max(0, +r.rendu || 0) };
    var plan = [], d, k, n, cible;
    if (T.k === 'arme') {
      n = amListe(AMS.rar).length || 6;
      cible = Math.min(n, T.r.rar);
      var N = TIR_PAS + (((cible - T.i - TIR_PAS) % n) + n) % n;
      d = tirDelais(N);
      for (k = 1; k <= N; k++) plan.push([(T.i - 1 + k + n * 8) % n + 1, d[k - 1]]);
    } else {
      var L = amListe(AMS.coul), prec = T.i, i;
      cible = 0;
      L.forEach(function (x, j) { if (x && x.id === T.r.couleur) cible = j + 1; });
      n = cible ? TIR_PAS : 0;
      d = tirDelais(n);
      for (k = 0; k < n; k++) {
        i = cible;
        if (k < n - 1) do { i = 1 + Math.floor(Math.random() * L.length); } while (L.length > 2 && (i === prec || (k === n - 2 && i === cible)));
        plan.push([i, d[k]]);
        prec = i;
      }
    }
    T.plan = plan; T.p = 0; T.etat = 'roule';
    tirBoucle();
  };
  /* ---------- Compteur d'éliminations et Échange : fiches dans la page ----------
     Pas de tirage : le serveur paie et applique. E.srv = { k: 'compteur' | 'echange', etat: attente | fini, a, b (classes
     d'arme), t, aff (solde affiché en attendant la réponse), av (échange : les bonus d'avant) }. Deuxième clic pour payer.
     Les animations de fin reprennent où elles en étaient si la page est redessinée (--e = temps déjà passé). */
  var srvMin = null, TYPES_COURT = { chargeur: 'Chargeur', canon: 'Canon', poignee: 'Poignée', recharge: 'Rechargement' };
  function amOrdre() { var o = AMS ? amListe(AMS.ordre) : []; return o.length ? o : ['chargeur', 'canon', 'poignee', 'recharge']; }
  function amNomType(typ) { var t = AMS && AMS.types && AMS.types[typ]; return TYPES_COURT[typ] || (t && t.n ? Str]==]

