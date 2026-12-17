-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/client/cl_dealer_html.lua
--[[
    Template HTML/CSS/JS du menu joueur du concessionnaire (façon Gran Turismo 7).
    Injecté dans un DHTML par cl_dealer_menu.lua : __PAYLOAD__ est remplacé par le JSON
    (véhicules, joueur, flags). Pont JS -> Lua via gmod.* ; Lua -> JS via window.RCD_*.
    Aucun modèle 3D dans le HTML : les photos sont des <img> (URL imgur saisies en admin),
    le seul modèle 3D (atelier) est un DModelPanel Lua posé sur #stagehole.
]]

RCD.DealerHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>Sunset Auto</title>
<link href="https://fonts.googleapis.com/css2?family=Barlow:ital,wght@0,500;0,600;0,700;0,800;1,800&family=Noto+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>
:root{
  --page:#e3e4e7;--card:#ffffff;--line:#d6d8dc;--line2:#c2c5cb;
  --ink:#17181b;--ink2:#34363c;--muted:#6f727a;--faint:#a3a6ad;
  --top:#0d0d10;--red:#d5202f;--yellow:#f5c400;--gold:#c98a12;--gold2:#f2c14e;
  --green:#22a24a;--green-bg:#e8f6ec;--blue:#2f78c4;--blue-bg:#e6f0fb;
  --sun1:#ffb155;--sun2:#ff7a48;--sun3:#ff4d6d;
  --fh:'Barlow','Segoe UI',Arial,sans-serif;--fb:'Noto Sans','Segoe UI',Arial,sans-serif;
}
html{font-size:calc(100vw / 120)}
@media (max-width:1300px){html{font-size:10px}}
*{box-sizing:border-box;margin:0;padding:0}
html,body{height:100%;width:100%}
body{font-family:var(--fb);color:var(--ink);background:var(--page);overflow:hidden;-webkit-font-smoothing:antialiased;-webkit-user-select:none;user-select:none;opacity:1;transition:opacity .18s}
body.closing{opacity:0}
button,input{font:inherit;color:inherit}
button{cursor:pointer;background:none;border:0}
svg{display:block}
#app{height:100%;display:flex;flex-direction:column}

/* ---------- barre noire ---------- */
#topbar{height:3.1rem;background:var(--top);color:#fff;display:flex;align-items:stretch;flex:none;font-family:var(--fh);position:relative;z-index:5}
#topbar .seg{display:flex;align-items:center;padding:0 1rem;border-right:1px solid rgba(255,255,255,.1)}
#topbar .seg>*+*{margin-left:.6rem}
#topbar .seg.push{margin-left:auto}
#topbar .seg:last-child{border-right:0}
#topbar .lab{font-size:.68rem;letter-spacing:.08em;text-transform:uppercase;color:#9d9fa8;line-height:1}
#topbar .val{font-size:1.02rem;font-weight:700;letter-spacing:.02em;line-height:1.1;white-space:nowrap}
#topbar .val.gold{color:var(--gold2)}
#topbar .stack{display:flex;flex-direction:column}
#topbar .stack>*+*{margin-top:.18rem}
#topbar .ico{width:1.5rem;height:1.5rem;display:flex;align-items:center;justify-content:center;border-radius:50%;background:#26262b;flex:none}
#topbar .ico svg{width:.95rem;height:.95rem;fill:#fff}
#topbar .ico.coin{background:linear-gradient(140deg,#ffd76a,#c98a12)} #topbar .ico.coin svg{fill:#5a3b00}
#topbar .lvl{width:1.7rem;height:1.7rem;border-radius:50%;background:var(--red);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.9rem;flex:none}
#topbar .menu{color:#c9cad0;font-size:.8rem;letter-spacing:.1em;text-transform:uppercase;display:flex;align-items:center}
#topbar .menu svg{width:.8rem;height:.8rem;fill:#c9cad0;margin-right:.5rem}
#topbar .menu:hover{color:#fff}
#topbar .logo img{width:2.1rem;height:2.1rem;border-radius:.4rem;object-fit:cover;background:#222}
#topbar .logo b{font-style:italic;font-weight:800;font-size:1.05rem;letter-spacing:.02em;white-space:nowrap}
#topbar .logo small{display:block;font-size:.62rem;color:#9d9fa8;letter-spacing:.14em;text-transform:uppercase;font-style:normal;font-weight:600;white-space:nowrap}
#topbar .avatar{width:1.9rem;height:1.9rem;border-radius:50%;background:linear-gradient(135deg,#ffb155,#ff4d6d);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.8rem;color:#fff;flex:none}
#topbar .tag{font-size:.7rem;padding:.18rem .5rem;border-radius:.25rem;background:#2b2b31;color:#dcdde3;letter-spacing:.06em;text-transform:uppercase;font-weight:600}
#topbar .tb{height:2.2rem;padding:0 .8rem;border-radius:.4rem;display:flex;align-items:center;font-size:.72rem;letter-spacing:.1em;text-transform:uppercase;font-weight:700;color:#e0e1e6;background:#232328;white-space:nowrap}
#topbar .tb svg{width:.9rem;height:.9rem;fill:#e0e1e6;margin-right:.45rem}
#topbar .tb:hover{background:#34343b;color:#fff}
#topbar .tb.gold{background:linear-gradient(90deg,#ffd76a,#e0a82e);color:#3c2600;margin-right:.5rem}
#topbar .tb.gold svg{fill:#3c2600}
#topbar .tb.gold:hover{background:linear-gradient(90deg,#ffe28a,#f0b53a);color:#3c2600}
#topbar .close{width:2.2rem;height:2.2rem;border-radius:.4rem;display:flex;align-items:center;justify-content:center}
#topbar .close svg{width:1rem;height:1rem;fill:#c9cad0}
#topbar .close:hover{background:#2a2a30} #topbar .close:hover svg{fill:#fff}

/* ---------- vues ---------- */
#views{flex:1;min-height:0;position:relative}
.view{position:absolute;left:0;top:0;right:0;bottom:0;display:none;flex-direction:column;min-height:0}
.view.active{display:flex}
.page-head{display:flex;align-items:center;padding:1.1rem 2.4rem .7rem;flex:none}
.page-head>*+*{margin-left:1.2rem}
.wordmark{display:flex;align-items:center}
.wordmark>*+*{margin-left:.9rem}
.wordmark .mark{font-family:var(--fh);font-style:italic;font-weight:800;font-size:1.9rem;letter-spacing:-.01em;line-height:1;color:#1d1e22;white-space:nowrap}
.wordmark .mark em{font-style:italic;color:var(--sun2)}
.wordmark .sep{width:1px;height:1.8rem;background:var(--line2)}
.wordmark .sub{font-family:var(--fh);text-transform:uppercase;letter-spacing:.16em;font-size:.85rem;font-weight:600;color:var(--ink2);white-space:nowrap}
.wordmark .sub small{display:block;font-size:.62rem;letter-spacing:.12em;color:var(--muted);font-weight:500;margin-top:.15rem}
.spacer{flex:1}

/* ---------- toolbar ---------- */
.toolbar{display:flex;align-items:center;padding:0 2.4rem .8rem;flex:none;flex-wrap:wrap}
.toolbar>*+*{margin-left:1rem}
.tabs{display:flex;border-bottom:1px solid var(--line2)}
.tab{font-family:var(--fh);text-transform:uppercase;letter-spacing:.08em;font-weight:600;font-size:.8rem;color:var(--muted);padding:.55rem .9rem;position:relative;white-space:nowrap}
.tab b{font-weight:700;color:var(--faint);margin-left:.35rem;font-size:.72rem}
.tab:hover{color:var(--ink)}
.tab.on{color:var(--ink)} .tab.on b{color:var(--red)}
.tab.on::after{content:"";position:absolute;left:.4rem;right:.4rem;bottom:-1px;height:2px;background:var(--red)}
.chips{display:flex;flex-wrap:wrap}
.chip{font-size:.74rem;font-weight:600;padding:.38rem .75rem;border-radius:99px;border:1px solid var(--line2);background:#f6f6f8;color:var(--ink2);margin:.15rem .4rem .15rem 0;white-space:nowrap}
.chip:hover{border-color:var(--ink2)}
.chip.on{background:var(--ink);border-color:var(--ink);color:#fff}
.search{display:flex;align-items:center;background:#fff;border:1px solid var(--line2);border-radius:.4rem;padding:0 .7rem;height:2.2rem;min-width:16rem}
.search svg{width:.9rem;height:.9rem;fill:var(--muted);margin-right:.5rem;flex:none}
.search input{border:0;outline:0;background:none;flex:1;min-width:0;font-size:.85rem;-webkit-user-select:text;user-select:text}
.search input::placeholder{color:var(--faint)}
.sel{height:2.2rem;border:1px solid var(--line2);border-radius:.4rem;background:#fff;padding:0 .7rem;font-size:.8rem;font-weight:600;color:var(--ink2);outline:0}
.count{font-size:.75rem;color:var(--muted);font-weight:600;white-space:nowrap}

/* ---------- grille ---------- */
#grid{flex:1;min-height:0;overflow-y:auto;padding:.2rem 2.4rem 2rem}
#grid::-webkit-scrollbar{width:.5rem}#grid::-webkit-scrollbar-thumb{background:#bfc2c8;border-radius:99px}
.cards{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));grid-gap:.9rem;gap:.9rem}
@media (min-width:2300px){.cards{grid-template-columns:repeat(4,minmax(0,1fr))}}
@media (max-width:1300px){.cards{grid-template-columns:repeat(2,minmax(0,1fr))}}
.card{background:var(--card);border:1px solid var(--line);border-radius:.55rem;padding:.6rem;display:grid;grid-template-columns:44% 1fr;grid-gap:.75rem;gap:.75rem;cursor:pointer;position:relative;transition:transform .12s,box-shadow .12s,border-color .12s}
.card:hover{transform:translateY(-2px);box-shadow:0 .5rem 1.2rem rgba(0,0,0,.12);border-color:var(--line2)}
.card.owned{border-color:var(--green);box-shadow:inset 0 0 0 1px var(--green)}
.card.owned:hover{box-shadow:inset 0 0 0 1px var(--green),0 .5rem 1.2rem rgba(34,162,74,.18)}
.card.locked .photo img{-webkit-filter:grayscale(.6) brightness(.95);filter:grayscale(.6) brightness(.95)}
.photo{position:relative;border-radius:.4rem;overflow:hidden;background:radial-gradient(120% 90% at 50% 20%,#fbfbfc 0%,#e6e7ea 55%,#cfd2d7 100%);padding-bottom:62.5%}
.photo img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.photo .ph{position:absolute;left:0;top:0;right:0;bottom:0;display:none;flex-direction:column;align-items:center;justify-content:center;color:var(--faint)}
.photo .ph svg{width:2.6rem;height:2.6rem;fill:#c3c6cc}
.photo .ph span{font-family:var(--fh);font-size:.66rem;letter-spacing:.12em;text-transform:uppercase;font-weight:700;margin-top:.3rem}
.photo.none img{display:none} .photo.none .ph{display:flex}
.photo .pp{position:absolute;left:.45rem;bottom:.45rem;background:rgba(20,20,24,.78);color:#fff;font-family:var(--fh);font-weight:700;font-size:.68rem;padding:.2rem .45rem;border-radius:.25rem;letter-spacing:.04em}
.photo .pp small{opacity:.65;font-weight:600;margin-right:.3rem}
.info{display:flex;flex-direction:column;min-width:0}
.brand{display:flex;align-items:center;font-family:var(--fh);font-size:.7rem;font-weight:700;letter-spacing:.1em;text-transform:uppercase;color:var(--ink2)}
.brand>*+*{margin-left:.4rem}
.nc{color:var(--faint)}
.flag{width:1.05rem;height:.72rem;border-radius:.12rem;overflow:hidden;box-shadow:0 0 0 1px rgba(0,0,0,.12);flex:none;display:inline-block}
.flag svg{width:100%;height:100%}
.name{font-family:var(--fh);font-weight:700;font-size:1.05rem;line-height:1.15;margin-top:.25rem;color:var(--ink);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.meta{font-size:.72rem;color:var(--muted);margin-top:.28rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.spec{font-size:.72rem;color:var(--ink2);margin-top:.15rem;font-weight:500;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.spec i{font-style:normal;color:var(--faint);margin:0 .3rem}
.foot{margin-top:auto;display:flex;align-items:flex-end;justify-content:space-between;padding-top:.4rem}
.badges{display:flex;flex-wrap:wrap;margin-right:.5rem}
.badge{font-family:var(--fh);font-size:.62rem;font-weight:700;letter-spacing:.08em;text-transform:uppercase;padding:.18rem .42rem;border-radius:.22rem;border:1px solid transparent;margin:.1rem .3rem .1rem 0;white-space:nowrap}
.badge.out{background:var(--blue-bg);color:var(--blue);border-color:#bcd5f1}
.badge.ins{background:var(--green-bg);color:var(--green);border-color:#bfe4cb}
.badge.noins{background:#fff1f2;color:var(--red);border-color:#f3c3c8}
.badge.test{background:#f3f3f5;color:var(--muted);border-color:var(--line2)}
.price{font-family:var(--fh);font-weight:700;font-size:1.3rem;line-height:1;white-space:nowrap;display:flex;align-items:baseline}
.price small{font-size:.72rem;font-weight:600;color:var(--muted);letter-spacing:.04em;margin-left:.25rem}
.price.gold{color:var(--gold)} .price.gold small{color:var(--gold)}
.price.owned{color:var(--green);font-size:1rem;letter-spacing:.06em;text-transform:uppercase;align-items:center}
.price.owned svg{width:1rem;height:1rem;fill:var(--green);margin-right:.35rem}
.price.off{color:var(--faint);font-size:.9rem;text-transform:uppercase;letter-spacing:.06em}
.price.lock{color:var(--red);font-size:.78rem;text-transform:uppercase;letter-spacing:.06em;align-items:center}
.price.lock svg{width:.85rem;height:.85rem;fill:var(--red);margin-right:.3rem}
.empty{grid-column:1/-1;text-align:center;color:var(--muted);padding:4rem 0;font-size:.95rem}

/* ---------- fiche ---------- */
.back{display:inline-flex;align-items:center;font-family:var(--fh);text-transform:uppercase;letter-spacing:.1em;font-size:.78rem;font-weight:700;color:var(--ink2);padding:.4rem .2rem;white-space:nowrap}
.back svg{width:.8rem;height:.8rem;fill:var(--ink2);margin-right:.5rem}
.back:hover{color:var(--red)} .back:hover svg{fill:var(--red)}
.detail{flex:1;min-height:0;display:grid;grid-template-columns:1.35fr 1fr;grid-gap:1.4rem;gap:1.4rem;padding:0 2.4rem 1.6rem}
.gallery{display:flex;flex-direction:column;min-height:0}
.big{position:relative;border-radius:.7rem;overflow:hidden;background:radial-gradient(110% 80% at 50% 25%,#fdfdfe 0%,#e4e5e8 55%,#c7cad0 100%);border:1px solid var(--line);padding-bottom:56.25%;flex:none}
.big .pp{position:absolute;left:1rem;top:1rem;bottom:auto;background:rgba(20,20,24,.82);color:#fff;font-family:var(--fh);font-weight:700;font-size:.85rem;padding:.35rem .7rem;border-radius:.3rem}
.big .pp small{opacity:.65;margin-right:.35rem;font-weight:600}
.big .cap{position:absolute;right:1rem;bottom:1rem;font-family:var(--fh);font-size:.7rem;letter-spacing:.14em;text-transform:uppercase;color:var(--ink2);background:rgba(255,255,255,.7);padding:.3rem .6rem;border-radius:.25rem}
.big .ph svg{width:5rem;height:5rem}
.thumbs{display:grid;grid-template-columns:repeat(3,1fr);grid-gap:.7rem;gap:.7rem;flex:none;margin-top:.7rem}
.thumb{position:relative;border-radius:.45rem;overflow:hidden;background:radial-gradient(120% 90% at 50% 20%,#fbfbfc,#dfe1e5);border:2px solid transparent;cursor:pointer;padding-bottom:50%}
.thumb span.l{position:absolute;left:.5rem;bottom:.4rem;font-family:var(--fh);font-size:.66rem;letter-spacing:.14em;text-transform:uppercase;font-weight:700;color:var(--ink2);background:rgba(255,255,255,.75);padding:.18rem .45rem;border-radius:.2rem}
.thumb.on{border-color:var(--ink)}
.thumb .ph svg{width:1.8rem;height:1.8rem}
.thumb .ph span{font-size:.58rem}
.sheet{background:#fff;border:1px solid var(--line);border-radius:.7rem;padding:1.3rem 1.4rem;overflow-y:auto;min-height:0}
.sheet>*+*{margin-top:.9rem}
.sheet::-webkit-scrollbar{width:.4rem}.sheet::-webkit-scrollbar-thumb{background:#c9ccd2;border-radius:99px}
.sheet .brand{font-size:.78rem}
.sheet .title{font-family:var(--fh);font-weight:800;font-size:1.85rem;line-height:1.05;margin-top:.15rem;white-space:normal}
.sheet .meta{font-size:.8rem;margin-top:.3rem;white-space:normal}
.sheet .status{display:flex;flex-wrap:wrap;margin-top:.5rem}
.specs{display:grid;grid-template-columns:repeat(3,1fr);grid-gap:.5rem .8rem;gap:.5rem .8rem;border-top:1px solid var(--line);border-bottom:1px solid var(--line);padding:.8rem 0}
.specs .k{font-size:.64rem;text-transform:uppercase;letter-spacing:.1em;color:var(--muted);font-weight:600}
.specs .v{font-family:var(--fh);font-weight:700;font-size:1rem;margin-top:.1rem}
.bars>*+*{margin-top:.45rem}
.bar{display:grid;grid-template-columns:7rem 1fr 2.6rem;align-items:center;grid-gap:.6rem;gap:.6rem;font-size:.72rem}
.bar .k{text-transform:uppercase;letter-spacing:.08em;color:var(--muted);font-weight:600;font-size:.64rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.bar .t{height:.42rem;background:#eceef1;border-radius:99px;overflow:hidden}
.bar .f{height:100%;border-radius:99px;background:linear-gradient(90deg,var(--sun1),var(--sun2),var(--sun3))}
.bar .n{font-family:var(--fh);font-weight:700;text-align:right}
.pricebox{display:flex;align-items:flex-end;justify-content:space-between;margin-top:.2rem}
.pricebox .lab{font-size:.64rem;text-transform:uppercase;letter-spacing:.1em;color:var(--muted);font-weight:600}
.pricebox .price{font-size:2rem}
.pricebox .price.owned{font-size:1.25rem}
.pricebox .price.lock{font-size:.9rem}
.actions{display:grid;grid-template-columns:1fr 1fr;grid-gap:.55rem;gap:.55rem}
.actions .full{grid-column:1/-1}
.btn{height:2.7rem;border-radius:.45rem;font-family:var(--fh);font-weight:700;text-transform:uppercase;letter-spacing:.08em;font-size:.82rem;display:flex;align-items:center;justify-content:center;padding:0 1rem;border:1px solid transparent;transition:transform .1s;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.btn svg{width:1rem;height:1rem;fill:currentColor;margin-right:.5rem;flex:none}
.btn:hover{transform:translateY(-1px)}
.btn:active{transform:translateY(0)}
.btn.primary{background:linear-gradient(90deg,var(--sun1),var(--sun2),var(--sun3));color:#fff;box-shadow:0 .4rem 1rem rgba(255,122,72,.3)}
.btn.gold{background:linear-gradient(90deg,#ffd76a,#e0a82e);color:#3c2600;box-shadow:0 .4rem 1rem rgba(224,168,46,.3)}
.btn.dark{background:var(--ink);color:#fff}
.btn.ghost{background:#fff;border-color:var(--line2);color:var(--ink2)}
.btn.disabled{background:#f0f1f3;color:var(--faint);border-color:var(--line);cursor:default;box-shadow:none}
.btn.disabled:hover{transform:none}
.hint{font-size:.72rem;color:var(--muted);text-align:center}

/* ---------- atelier (GT Auto) ---------- */
#view-atelier{background:#0a0a0c;color:#fff}
.stage{position:absolute;left:0;top:0;right:0;bottom:0;overflow:hidden;background:radial-gradient(90% 70% at 35% 38%,#5e6470 0%,#2c2f36 45%,#101114 100%)}
.stage .floor{position:absolute;left:-10%;right:-10%;bottom:0;height:34%;background:linear-gradient(180deg,rgba(255,255,255,0) 0%,rgba(255,255,255,.05) 40%,rgba(0,0,0,.35) 100%)}
.stage .lines{position:absolute;left:0;right:0;top:0;bottom:0;background:repeating-linear-gradient(90deg,rgba(255,255,255,.025) 0 2px,transparent 2px 9rem)}
.stage .glow{position:absolute;left:8%;top:62%;width:48%;height:14%;border-radius:50%;background:radial-gradient(50% 50% at 50% 50%,rgba(0,0,0,.55),rgba(0,0,0,0))}
#neon{position:absolute;left:10%;top:64%;width:44%;height:12%;border-radius:50%;display:none;opacity:.85}
#stagehole{position:absolute;left:2.4rem;top:8.6rem;right:33rem;bottom:4.6rem}
.atelier-head{position:absolute;left:2.4rem;top:1.3rem;display:flex;align-items:center;z-index:2}
.atelier-head>*+*{margin-left:.9rem}
.atelier-head .mark{font-family:var(--fh);font-style:italic;font-weight:800;font-size:1.9rem;line-height:1;color:#fff;white-space:nowrap}
.atelier-head .mark em{font-style:italic;color:var(--sun1)}
.atelier-head .sep{width:1px;height:1.8rem;background:rgba(255,255,255,.3)}
.atelier-head .sub{font-family:var(--fh);text-transform:uppercase;letter-spacing:.16em;font-size:.85rem;font-weight:600;color:#fff;white-space:nowrap}
.atelier-head .sub small{display:block;font-size:.62rem;letter-spacing:.12em;color:#b9bbc4;font-weight:500;margin-top:.15rem}
.atelier-car{position:absolute;left:2.4rem;top:5.4rem;z-index:2;display:flex;align-items:center}
.atelier-car>*+*{margin-left:.6rem}
.atelier-car .brand{color:#d5d6dc}
.atelier-car .name{font-size:1.25rem;color:#fff;margin:0}
.atelier-hint{position:absolute;left:2.4rem;top:7.3rem;z-index:2;font-size:.68rem;color:#9d9fa8;letter-spacing:.06em}
.svc{position:absolute;right:0;top:0;bottom:0;width:31rem;background:rgba(12,12,15,.96);border-left:1px solid rgba(255,255,255,.08);display:flex;flex-direction:column;z-index:3}
.svc .list{flex:1;min-height:0;overflow-y:auto;padding:1.2rem 1rem 1rem}
.svc .list::-webkit-scrollbar{width:.4rem}.svc .list::-webkit-scrollbar-thumb{background:#3a3a42;border-radius:99px}
.svc .cat{display:flex;align-items:center;font-family:var(--fh);text-transform:uppercase;letter-spacing:.14em;font-size:.72rem;font-weight:700;color:#e9e9ee;margin:.6rem .2rem .5rem}
.svc .cat::before{content:"";width:.55rem;height:.55rem;border-right:2px solid var(--yellow);border-bottom:2px solid var(--yellow);transform:rotate(45deg) translate(-1px,-1px);margin-right:.5rem}
.item{display:grid;grid-template-columns:2.6rem 1fr auto;align-items:center;grid-gap:.8rem;gap:.8rem;padding:.55rem .7rem;border-radius:.35rem;margin-bottom:.35rem;cursor:pointer;background:rgba(255,255,255,.04);border:1px solid rgba(255,255,255,.06);transition:background .1s}
.item:hover{background:rgba(255,255,255,.09)}
.item .ic{width:2.6rem;height:2.6rem;border-radius:.35rem;background:rgba(255,255,255,.06);display:flex;align-items:center;justify-content:center}
.item .ic svg{width:1.4rem;height:1.4rem;fill:#e9e9ee}
.item .t{font-family:var(--fh);font-weight:700;font-size:.95rem;letter-spacing:.02em}
.item .d{font-size:.68rem;color:#a2a4ad;margin-top:.1rem}
.item .p{font-family:var(--fh);font-weight:700;font-size:.95rem;white-space:nowrap}
.item .p small{font-size:.66rem;font-weight:600;color:#b8bac2;margin-left:.2rem;letter-spacing:.04em}
.item .p.done{color:#9cdf9a;font-size:.72rem;text-transform:uppercase;letter-spacing:.08em}
.item .p.mod{color:var(--yellow);font-size:.72rem;text-transform:uppercase;letter-spacing:.08em}
.item.on{background:var(--yellow);border-color:var(--yellow);color:#111}
.item.on .ic{background:rgba(0,0,0,.12)} .item.on .ic svg{fill:#111}
.item.on .d{color:#4a4000} .item.on .p small{color:#4a4000} .item.on .p.done{color:#1c5a1c} .item.on .p.mod{color:#5a4a00}
.item.off{opacity:.42;cursor:default}
.sub{flex:none;border-top:1px solid rgba(255,255,255,.08);padding:1rem;background:rgba(255,255,255,.03);display:none;max-height:38%;overflow-y:auto}
.sub::-webkit-scrollbar{width:.4rem}.sub::-webkit-scrollbar-thumb{background:#3a3a42;border-radius:99px}
.sub.show{display:block}
.sub h4{font-family:var(--fh);text-transform:uppercase;letter-spacing:.12em;font-size:.72rem;color:#c9cad2;margin-bottom:.6rem;display:flex;justify-content:space-between}
.sub h4 span{color:var(--yellow)}
.sub h5{font-family:var(--fh);text-transform:uppercase;letter-spacing:.1em;font-size:.66rem;color:#a2a4ad;margin:.7rem 0 .35rem}
.swatches{display:grid;grid-template-columns:repeat(9,1fr);grid-gap:.4rem;gap:.4rem}
.sw{padding-bottom:100%;border-radius:.3rem;border:2px solid transparent;cursor:pointer;box-shadow:inset 0 0 0 1px rgba(255,255,255,.12);position:relative}
.sw.on{border-color:var(--yellow)}
.sw.off{background:#222}
.sw.off::after{content:"off";position:absolute;left:0;right:0;top:32%;text-align:center;font-size:.62rem;color:#aaa;font-weight:700}
.opts{display:grid;grid-template-columns:repeat(4,1fr);grid-gap:.4rem;gap:.4rem}
.opts.n6{grid-template-columns:repeat(6,1fr)}
.opt{font-family:var(--fh);font-weight:700;font-size:.78rem;text-transform:uppercase;letter-spacing:.06em;padding:.55rem .4rem;border-radius:.3rem;background:rgba(255,255,255,.06);border:1px solid rgba(255,255,255,.08);color:#e9e9ee;text-align:center;cursor:pointer;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.opt small{display:block;font-size:.6rem;color:#b8bac2;font-weight:600;letter-spacing:.02em;margin-top:.15rem;text-transform:none}
.opt.on{background:var(--yellow);color:#111;border-color:var(--yellow)}
.opt.on small{color:#5a4a00}
.row2{display:flex;justify-content:space-between;align-items:center;font-size:.8rem;color:#d5d6dc;padding:.35rem 0}
.rng{display:grid;grid-template-columns:5.5rem 1fr;align-items:center;grid-gap:.6rem;gap:.6rem;margin:.35rem 0;font-size:.7rem;color:#c9cad2;text-transform:uppercase;letter-spacing:.08em;font-family:var(--fh);font-weight:600}
.rng input{-webkit-appearance:none;appearance:none;height:.45rem;border-radius:99px;background:#3a3a42;outline:0;width:100%}
.rng input::-webkit-slider-thumb{-webkit-appearance:none;width:1rem;height:1rem;border-radius:50%;background:var(--yellow);border:2px solid #111;cursor:pointer}
.rng.hue input{background:linear-gradient(90deg,#f00,#ff0,#0f0,#0ff,#00f,#f0f,#f00)}
.prevc{display:flex;align-items:center;margin-top:.5rem;font-size:.72rem;color:#c9cad2}
.prevc i{width:1.6rem;height:1.6rem;border-radius:.3rem;margin-right:.6rem;box-shadow:inset 0 0 0 1px rgba(255,255,255,.2)}
.conds{flex:none;border-top:1px solid rgba(255,255,255,.08);padding:.9rem 1rem;display:flex;align-items:center}
.conds>*+*{margin-left:1rem}
.conds .lab{font-family:var(--fh);text-transform:uppercase;letter-spacing:.14em;font-size:.66rem;color:#a2a4ad;font-weight:700}
.cond{display:flex;align-items:center;font-size:.72rem;color:#e9e9ee}
.cond i{width:1.35rem;height:1.35rem;border-radius:50%;display:flex;align-items:center;justify-content:center;font-style:normal;margin-right:.45rem;flex:none}
.cond i svg{width:.75rem;height:.75rem;fill:#fff}
.cond i.ok{background:var(--green)} .cond i.warn{background:#d9a21b} .cond i.bad{background:var(--red)} .cond i.neutral{background:#4a4a52}
.cond small{display:block;color:#a2a4ad;font-size:.62rem}
.svc-foot{flex:none;padding:.9rem 1rem 1.1rem;border-top:1px solid rgba(255,255,255,.08)}
.svc-foot>*+*{margin-top:.5rem}
.btn.yellow{background:var(--yellow);color:#111}
.btn.yellow.disabled{background:#2a2a30;color:#7d7f88;border-color:transparent}
.btn.outline{background:transparent;border-color:rgba(255,255,255,.25);color:#fff}
.atelier-back{position:absolute;left:2.4rem;bottom:1.4rem;z-index:2}
.atelier-back .back{color:#e9e9ee} .atelier-back .back svg{fill:#e9e9ee}
.ticker{position:absolute;left:0;right:31rem;bottom:0;height:1.9rem;background:rgba(0,0,0,.55);display:flex;align-items:center;padding:0 2.4rem 0 16rem;font-size:.72rem;color:#c9cad2;z-index:1;white-space:nowrap;overflow:hidden}

/* ---------- modale ---------- */
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(10,10,14,.62);display:none;align-items:center;justify-content:center;z-index:50}
#modal.show{display:flex}
#modal .box{width:30rem;max-width:90%;background:#fff;color:var(--ink);border-radius:.7rem;padding:1.4rem 1.5rem;box-shadow:0 1rem 2rem rgba(0,0,0,.35)}
#modal h3{font-family:var(--fh);font-weight:800;font-size:1.25rem;text-transform:uppercase;letter-spacing:.04em;margin-bottom:.5rem}
#modal p{font-size:.86rem;color:var(--ink2);line-height:1.45}
#modal .mbtn{display:grid;grid-template-columns:1fr 1fr;grid-gap:.6rem;gap:.6rem;margin-top:1.2rem}
</style>
</head>
<body>
<svg width="0" height="0" style="position:absolute">
  <symbol id="i-coin" viewBox="0 0 24 24"><path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm0 3.2a6.8 6.8 0 1 1 0 13.6 6.8 6.8 0 0 1 0-13.6zm-1.3 2.6v1.3c-1.5.3-2.4 1.2-2.4 2.5 0 1.6 1.2 2.1 2.9 2.6 1.1.3 1.5.6 1.5 1.1 0 .6-.5.9-1.4.9-1 0-1.6-.4-1.8-1.2H7.6c.2 1.5 1.2 2.4 3 2.7v1.3h1.7v-1.3c1.6-.3 2.6-1.2 2.6-2.6 0-1.6-1.1-2.2-2.9-2.7-1.1-.3-1.5-.5-1.5-1 0-.5.4-.8 1.2-.8.9 0 1.4.4 1.5 1.1h1.9c-.1-1.4-1.1-2.3-2.8-2.6V7.8h-1.6z"/></symbol>
  <symbol id="i-euro" viewBox="0 0 24 24"><path d="M15.3 18.5c-2.3 0-4.2-1.3-5.1-3.3H16l.6-2H9.7a7 7 0 0 1 0-1.4H17l.6-2h-7.4c.9-2 2.8-3.3 5.1-3.3 1.3 0 2.5.4 3.4 1.2l1.4-1.9A8.2 8.2 0 0 0 15.3 4a8.3 8.3 0 0 0-7.7 5.8H5l-.6 2h2.8a9 9 0 0 0 0 1.4H4.7l-.6 2h3.5a8.3 8.3 0 0 0 7.7 5.8c2 0 3.7-.7 5-1.8l-1.4-1.9c-.9.8-2.1 1.2-3.6 1.2z"/></symbol>
  <symbol id="i-car" viewBox="0 0 24 24"><path d="M18.9 6.5A1.5 1.5 0 0 0 17.5 5.5h-11c-.6 0-1.2.4-1.4 1L3 12v8a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-1h12v1a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-8l-2.1-5.5zM6.5 16a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zm11 0a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zM5 11l1.5-4h11l1.5 4H5z"/></symbol>
  <symbol id="i-key" viewBox="0 0 24 24"><path d="M12.7 10.3a5 5 0 1 0-2.4 2.4l1.2 1.3h2v2h2v2h3v-3l-5.8-5.8zM7 8a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3z"/></symbol>
  <symbol id="i-lock" viewBox="0 0 24 24"><path d="M17 9V7a5 5 0 0 0-10 0v2H5v12h14V9h-2zm-8-2a3 3 0 0 1 6 0v2H9V7zm3 10a1.6 1.6 0 1 1 0-3.2 1.6 1.6 0 0 1 0 3.2z"/></symbol>
  <symbol id="i-check" viewBox="0 0 24 24"><path d="M9.5 16.2 5.3 12l-1.4 1.4 5.6 5.6 12-12-1.4-1.4z"/></symbol>
  <symbol id="i-paint" viewBox="0 0 24 24"><path d="M18 4V3a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v4a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V6h1v4H9v11a1 1 0 0 0 1 1h2a1 1 0 0 0 1-1v-9h8V4h-3z"/></symbol>
  <symbol id="i-neon" viewBox="0 0 24 24"><path d="M4 12h16v2H4zm2 4h12v2H6zm1.5-8L12 3l4.5 5h-9zM9 18h6v2H9z"/></symbol>
  <symbol id="i-skin" viewBox="0 0 24 24"><path d="M12 2 2 7l10 5 10-5-10-5zm-8 9.5V13l8 4 8-4v-1.5l-8 4-8-4zm0 4V17l8 4 8-4v-1.5l-8 4-8-4z"/></symbol>
  <symbol id="i-wrench" viewBox="0 0 24 24"><path d="M22.7 19 13.6 9.9a6 6 0 0 0-7.8-7.8l3.6 3.6-1.4 3.2-3.2 1.4L1.2 6.7a6 6 0 0 0 7.8 7.8l9.1 9.1a1 1 0 0 0 1.4 0l3.2-3.2a1 1 0 0 0 0-1.4z"/></symbol>
  <symbol id="i-bolt" viewBox="0 0 24 24"><path d="M13 2 3 14h7l-1 8 10-12h-7z"/></symbol>
  <symbol id="i-shield" viewBox="0 0 24 24"><path d="M12 1 3 5v6c0 5.5 3.8 10.7 9 12 5.2-1.3 9-6.5 9-12V5l-9-4zm-1.5 15.5L6.5 12l1.4-1.4 2.6 2.6 5.6-5.6 1.4 1.4-7 7z"/></symbol>
  <symbol id="i-search" viewBox="0 0 24 24"><path d="M15.5 14h-.8l-.3-.3A6.5 6.5 0 1 0 14 15.5l.3.3v.8l5 5 1.5-1.5-5-5zm-6 0a4.5 4.5 0 1 1 0-9 4.5 4.5 0 0 1 0 9z"/></symbol>
  <symbol id="i-back" viewBox="0 0 24 24"><path d="M20 11H7.8l5.6-5.6L12 4l-8 8 8 8 1.4-1.4L7.8 13H20z"/></symbol>
  <symbol id="i-close" viewBox="0 0 24 24"><path d="M19 6.4 17.6 5 12 10.6 6.4 5 5 6.4l5.6 5.6L5 17.6 6.4 19l5.6-5.6 5.6 5.6 1.4-1.4-5.6-5.6z"/></symbol>
  <symbol id="i-garage" viewBox="0 0 24 24"><path d="M12 3 2 9v12h2v-9h16v9h2V9L12 3zm-5 11h10v2H7v-2zm0 3h10v2H7v-2z"/></symbol>
  <symbol id="i-test" viewBox="0 0 24 24"><path d="M12 4a8 8 0 0 0-8 8h2a6 6 0 1 1 12 0h2a8 8 0 0 0-8-8zm-1 8 4.5-3.5L13 14a1.5 1.5 0 1 1-2-2zM3 14h18v2H3zm2 4h14v2H5z"/></symbol>
  <symbol id="i-x" viewBox="0 0 24 24"><path d="M18.3 5.7 12 12l6.3 6.3-1.4 1.4L10.6 13.4 4.3 19.7 2.9 18.3 9.2 12 2.9 5.7l1.4-1.4 6.3 6.3 6.3-6.3z"/></symbol>
</svg>

<div id="app">
  <header id="topbar">
    <div class="seg"><button class="menu" id="btn-menu"><svg><use href="#i-back"/></svg>Fermer</button></div>
    <div class="seg logo">
      <img id="tb-logo" alt="" src="">
      <div><b>SUNSET <span style="color:#ffb155">AUTO</span></b><small id="tb-npc"></small></div>
    </div>
    <div class="seg">
      <div class="avatar" id="tb-av"></div>
      <div class="stack"><span class="lab">Joueur</span><span class="val" style="font-size:.9rem"><span id="tb-name"></span> <span class="tag" id="tb-job"></span></span></div>
    </div>
    <div class="seg push">
      <div class="ico"><svg><use href="#i-euro"/></svg></div>
      <div class="stack"><span class="lab">Argent</span><span class="val" id="tb-money"></span></div>
    </div>
    <div class="seg" id="seg-coins">
      <div class="ico coin"><svg><use href="#i-coin"/></svg></div>
      <div class="stack"><span class="lab">Suncoins</span><span class="val gold" id="tb-coins"></span></div>
    </div>
    <div class="seg" id="seg-out">
      <div class="ico"><svg><use href="#i-garage"/></svg></div>
      <div class="stack"><span class="lab">Véhicules sortis</span><span class="val"><span id="tb-out">0</span> <span style="color:#7d7f88;font-weight:600">/ <span id="tb-max">1</span></span></span></div>
    </div>
    <div class="seg">
      <div class="lvl" id="tb-owned">0</div>
      <div class="stack"><span class="lab">Garage</span><span class="val" style="font-size:.85rem">véhicules possédés</span></div>
    </div>
    <div class="seg">
      <div class="stack" style="text-align:right"><span class="val" id="tb-time"></span><span class="lab" id="tb-date"></span></div>
    </div>
    <div class="seg" id="seg-tools">
      <button class="tb gold" id="btn-store" title="Ouvre la boutique du serveur"><svg><use href="#i-coin"/></svg>Acheter des Suncoins</button>
      <button class="tb" id="btn-returnall" title="Ranger tous vos véhicules autour du concessionnaire"><svg><use href="#i-garage"/></svg>Tout ranger</button>
      <button class="close" id="btn-close" title="Fermer"><svg><use href="#i-close"/></svg></button>
    </div>
  </header>

  <div id="views">
    <section id="view-grid" class="view active">
      <div class="page-head">
        <div class="wordmark">
          <div class="mark">SUNSET <em>AUTO</em></div>
          <div class="sep"></div>
          <div class="sub">Concessionnaire<small>Achat &amp; garage</small></div>
        </div>
        <div class="spacer"></div>
        <label class="search"><svg><use href="#i-search"/></svg><input id="q" placeholder="Rechercher un véhicule, une marque…"></label>
        <select class="sel" id="sort">
          <option value="price">Trier : prix croissant</option>
          <option value="price-d">Trier : prix décroissant</option>
          <option value="name">Trier : nom</option>
          <option value="pp">Trier : performance (PP)</option>
          <option value="owned">Trier : possédés d'abord</option>
        </select>
      </div>
      <div class="toolbar">
        <div class="tabs" id="tabs"></div>
        <div class="chips" id="chips"></div>
        <div class="spacer"></div>
        <span class="count" id="count"></span>
      </div>
      <div id="grid"><div class="cards" id="cards"></div></div>
    </section>

    <section id="view-detail" class="view">
      <div class="page-head" style="padding-bottom:.5rem">
        <button class="back" data-go="grid"><svg><use href="#i-back"/></svg>Retour au concessionnaire</button>
        <div class="spacer"></div>
        <div class="wordmark"><div class="sub" style="text-align:right">Fiche véhicule<small id="d-crumb"></small></div></div>
      </div>
      <div class="detail">
        <div class="gallery">
          <div class="big photo" id="d-big"></div>
          <div class="thumbs" id="d-thumbs"></div>
        </div>
        <div class="sheet" id="d-sheet"></div>
      </div>
    </section>

    <section id="view-atelier" class="view">
      <div class="stage"><div class="lines"></div><div class="floor"></div><div class="glow"></div><div id="neon"></div><div id="stagehole"></div></div>
      <div class="atelier-head">
        <div class="mark">SUNSET <em>AUTO</em></div>
        <div class="sep"></div>
        <div class="sub">Atelier &amp; services<small>Personnalisation · assurance</small></div>
      </div>
      <div class="atelier-car" id="a-title"></div>
      <div class="atelier-hint">Cliquer-glisser sur le véhicule pour le faire tourner</div>
      <div class="atelier-back"><button class="back" data-go="detail"><svg><use href="#i-back"/></svg>Retour à la fiche</button></div>
      <div class="ticker">Les modifications ne sont facturées qu'à la validation.</div>
      <aside class="svc">
        <div class="list" id="a-list"></div>
        <div class="sub" id="a-sub"></div>
        <div class="conds" id="a-conds"></div>
        <div class="svc-foot" id="a-foot"></div>
      </aside>
    </section>
  </div>
</div>
<div id="modal"></div>

<script>
var P = __PAYLOAD__;
var S = P.state || {};
var V = P.vehicles || [];
var st = {view:'grid', tab:'all', group:null, q:'', sort:'price', sel:null, photo:0, svc:null, draft:null, savedJson:'', price:0, info:null, modal:false, onOk:null};
var NB = ' ';
var UNITS = {maxSpeed:P.unit||'km/h', horsePower:'ch', wheelsPerAxles:'r/axe', brakePower:'', turnSpeed:'', mass:'kg'};
var PHOTO_LABELS = ['Principale','Arrière','Côté'];

function G(fn){var a=Array.prototype.slice.call(arguments,1);try{if(window.gmod&&gmod[fn])return gmod[fn].apply(null,a);}catch(e){}}
function snd(){G('PlaySound','click');}
function $(s){return document.querySelector(s);}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function fmt(n){n=Math.round(n||0);var neg=n<0;n=Math.abs(n);return (neg?'-':'')+String(n).replace(/\B(?=(\d{3})+(?!\d))/g,NB);}
function money(n){return (P.money&&P.money.prefix||'')+fmt(n)+(P.money&&P.money.suffix||'');}
function nc(s){s=(s==null?'':String(s)).replace(/^\s+|\s+$/g,'');return s?esc(s):'<span class="nc">N/C</span>';}
function own(v){if(!v||!S.owned)return null;return S.owned[String(v.id)]||null;}
function ownedCount(){var n=0;for(var k in (S.owned||{}))n++;return n;}
function byId(id){for(var i=0;i<V.length;i++)if(V[i].id==id)return V[i];return null;}
function groupName(v){return (P.groups&&P.groups[String(v.groupId)])||'';}
function countryName(code){var c=P.countries||[];for(var i=0;i<c.length;i++)if(c[i][0]===code)return c[i][1];return code||'';}
function pp(v){var s=v.stats||[];if(!s.length)return null;var sum=0;for(var i=0;i<s.length;i++)sum+=Math.min(1,(s[i].value||0)/(s[i].max||1));return Math.round(150+500*sum/s.length);}
function hasCustom(v){var c=v.custom||{};return !!(c.color||c.neon||c.skin||c.body||c.nitro);}
function priceVal(v){return v.coins?1e12+v.coins:(v.price||0);}
function copy(o){return JSON.parse(JSON.stringify(o||{}));}

/* drapeaux (SVG, pas d'emoji : CEF ne les rend pas) */
function flag(c){
  var F={
    JP:'<rect width="30" height="20" fill="#fff"/><circle cx="15" cy="10" r="6" fill="#bc002d"/>',
    DE:'<rect width="30" height="20" fill="#ffce00"/><rect width="30" height="13.3" fill="#d00"/><rect width="30" height="6.7" fill="#000"/>',
    FR:'<rect width="30" height="20" fill="#ed2939"/><rect width="20" height="20" fill="#fff"/><rect width="10" height="20" fill="#002395"/>',
    IT:'<rect width="30" height="20" fill="#ce2b37"/><rect width="20" height="20" fill="#fff"/><rect width="10" height="20" fill="#009246"/>',
    US:'<rect width="30" height="20" fill="#fff"/><path d="M0 1.5h30M0 4.6h30M0 7.7h30M0 10.8h30M0 13.9h30M0 17h30" stroke="#b22234" stroke-width="1.55"/><rect width="12" height="10.8" fill="#3c3b6e"/>',
    GB:'<rect width="30" height="20" fill="#012169"/><path d="M0 0l30 20M30 0L0 20" stroke="#fff" stroke-width="4"/><path d="M0 0l30 20M30 0L0 20" stroke="#c8102e" stroke-width="1.5"/><path d="M15 0v20M0 10h30" stroke="#fff" stroke-width="6"/><path d="M15 0v20M0 10h30" stroke="#c8102e" stroke-width="3"/>',
    PL:'<rect width="30" height="20" fill="#dc143c"/><rect width="30" height="10" fill="#fff"/>',
    RU:'<rect width="30" height="20" fill="#d52b1e"/><rect width="30" height="13.3" fill="#0039a6"/><rect width="30" height="6.7" fill="#fff"/>',
    SE:'<rect width="30" height="20" fill="#006aa7"/><path d="M10 0v20M0 10h30" stroke="#fecc00" stroke-width="4"/>',
    KR:'<rect width="30" height="20" fill="#fff"/><circle cx="15" cy="10" r="5" fill="#cd2e3a"/><path d="M10 10a5 5 0 0 0 10 0z" fill="#0047a0"/>',
    ES:'<rect width="30" height="20" fill="#aa151b"/><rect y="5" width="30" height="10" fill="#f1bf00"/>',
    NL:'<rect width="30" height="20" fill="#21468b"/><rect width="30" height="13.3" fill="#fff"/><rect width="30" height="6.7" fill="#ae1c28"/>',
    CZ:'<rect width="30" height="20" fill="#d7141a"/><rect width="30" height="10" fill="#fff"/><path d="M0 0l15 10L0 20z" fill="#11457e"/>',
    CN:'<rect width="30" height="20" fill="#de2910"/><circle cx="6" cy="6" r="3" fill="#ffde00"/>',
    IN:'<rect width="30" height="20" fill="#128807"/><rect width="30" height="13.3" fill="#fff"/><rect width="30" height="6.7" fill="#f93"/><circle cx="15" cy="10" r="2.4" fill="none" stroke="#008" stroke-width=".8"/>',
    AU:'<rect width="30" height="20" fill="#00008b"/><path d="M0 0l12 8M12 0L0 8" stroke="#fff" stroke-width="2"/><path d="M6 0v8M0 4h12" stroke="#fff" stroke-width="2.4"/><path d="M6 0v8M0 4h12" stroke="#f00" stroke-width="1.2"/><circle cx="22" cy="12" r="1.3" fill="#fff"/><circle cx="18" cy="16" r="1" fill="#fff"/><circle cx="26" cy="16" r="1" fill="#fff"/><circle cx="22" cy="5" r="1" fill="#fff"/>',
    BR:'<rect width="30" height="20" fill="#009c3b"/><path d="M15 2l12 8-12 8L3 10z" fill="#ffdf00"/><circle cx="15" cy="10" r="4" fill="#002776"/>',
    AT:'<rect width="30" height="20" fill="#ed2939"/><rect y="6.7" width="30" height="6.7" fill="#fff"/>',
    CH:'<rect width="30" height="20" fill="#d52b1e"/><path d="M15 5v10M10 10h10" stroke="#fff" stroke-width="3"/>',
    BE:'<rect width="30" height="20" fill="#ed2939"/><rect width="20" height="20" fill="#fae042"/><rect width="10" height="20" fill="#000"/>',
    CA:'<rect width="30" height="20" fill="#fff"/><rect width="7.5" height="20" fill="#d52b1e"/><rect x="22.5" width="7.5" height="20" fill="#d52b1e"/><path d="M15 4l1.5 3 2-1-1 4h2.5l-2 2 .5 2-3.5-1-3.5 1 .5-2-2-2H12l-1-4 2 1z" fill="#d52b1e"/>',
    MX:'<rect width="30" height="20" fill="#ce1126"/><rect width="20" height="20" fill="#fff"/><rect width="10" height="20" fill="#006847"/><circle cx="15" cy="10" r="2.2" fill="#a67c52"/>',
    RO:'<rect width="30" height="20" fill="#ce1126"/><rect width="20" height="20" fill="#fcd116"/><rect width="10" height="20" fill="#002b7f"/>',
    MY:'<rect width="30" height="20" fill="#fff"/><path d="M0 1.4h30M0 4.3h30M0 7.1h30M0 10h30M0 12.9h30M0 15.7h30M0 18.6h30" stroke="#cc0001" stroke-width="1.4"/><rect width="15" height="10" fill="#010066"/><circle cx="6" cy="5" r="3" fill="#fc0"/><circle cx="7" cy="5" r="2.4" fill="#010066"/>'
  };
  var body=F[c]||'<rect width="30" height="20" fill="#d9dbe0"/><text x="15" y="14.5" font-size="12" text-anchor="middle" fill="#8b8e96" font-family="Barlow,Arial" font-weight="700">?</text>';
  return '<span class="flag" title="'+esc(c?countryName(c):'Pays non configuré')+'"><svg viewBox="0 0 30 20">'+body+'</svg></span>';
}

/* ---------- photos ---------- */
function photoInner(v,i){
  var u=(v.images||[])[i]||'';
  return {cls:(u?'':' none'), html:(u?'<img src="'+esc(u)+'" onerror="this.parentNode.className+=\' none\'">':'')+'<div class="ph"><svg><use href="#i-car"/></svg><span>'+(i===0?'Photo à venir':'Pas de photo')+'</span></div>'};
}

/* ---------- carte ---------- */
function priceHTML(v){
  if(own(v)) return '<div class="price owned"><svg><use href="#i-check"/></svg>Possédé</div>';
  if(!v.access) return '<div class="price lock"><svg><use href="#i-lock"/></svg>Accès restreint</div>';
  if(v.cantBuy) return '<div class="price off">Non achetable</div>';
  if(v.coins) return '<div class="price gold">'+fmt(v.coins)+'<small>Suncoins</small></div>';
  if(!(v.price>0)) return '<div class="price">Gratuit</div>';
  return '<div class="price">'+money(v.price)+'</div>';
}
function statTxt(s){var u=UNITS[s.key]||'';return fmt(s.value)+(u?' '+u:'');}
function specLine(v){
  var s=v.stats||[], parts=[];
  for(var i=0;i<Math.min(2,s.length);i++)parts.push(esc(statTxt(s[i])));
  parts.push(nc(v.drivetrain)); parts.push(nc(v.aspiration));
  return parts.join('<i>/</i>');
}
function metaLine(v){return nc(v.category)+' · '+nc(v.year)+' · '+esc(groupName(v));}
function badges(v){
  var o=own(v), b=[];
  if(o){ if(o.spawned)b.push('<span class="badge out">Sorti</span>'); if(P.flags.insurance)b.push(o.insured?'<span class="badge ins">Assuré</span>':'<span class="badge noins">Non assuré</span>'); }
  else if(v.canTest&&v.access&&!v.cantBuy&&P.flags.garage) b.push('<span class="badge test">Essai</span>');
  return b.join('');
}
function cardHTML(v){
  var o=own(v), ph=photoInner(v,0), p=pp(v);
  return '<article class="card'+(o?' owned':'')+(v.access?'':' locked')+'" data-id="'+v.id+'">'
    +'<div class="photo'+ph.cls+'">'+ph.html+(p!=null?'<span class="pp"><small>PP</small>'+p+'</span>':'')+'</div>'
    +'<div class="info"><div class="brand">'+flag(v.country)+nc(v.brand)+'</div><div class="name">'+esc(v.name)+'</div>'
    +'<div class="meta">'+metaLine(v)+'</div><div class="spec">'+specLine(v)+'</div>'
    +'<div class="foot"><div class="badges">'+badges(v)+'</div>'+priceHTML(v)+'</div></div></article>';
}
function filtered(){
  var list=V.slice(), q=st.q.toLowerCase();
  list=list.filter(function(v){
    var o=own(v);
    if(st.tab==='owned'&&!o)return false;
    if(st.tab==='sale'&&(o||!v.access||v.cantBuy))return false;
    if(st.tab==='locked'&&(o||(v.access&&!v.cantBuy)))return false;
    if(st.group!=null&&String(v.groupId)!==String(st.group))return false;
    if(q&&((v.name||'')+' '+(v.brand||'')+' '+(v.category||'')+' '+groupName(v)).toLowerCase().indexOf(q)<0)return false;
    return true;
  });
  var s=st.sort;
  list.sort(function(a,b){
    if(s==='price')return priceVal(a)-priceVal(b);
    if(s==='price-d')return priceVal(b)-priceVal(a);
    if(s==='name')return String(a.name).localeCompare(String(b.name));
    if(s==='pp')return (pp(b)||0)-(pp(a)||0);
    return ((own(b)?1:0)-(own(a)?1:0))||(priceVal(a)-priceVal(b));
  });
  return list;
}
function renderTabs(){
  var nOwned=0,nSale=0,nLock=0;
  for(var i=0;i<V.length;i++){var v=V[i];if(own(v))nOwned++;else if(v.access&&!v.cantBuy)nSale++;else nLock++;}
  var t=[['all','Tous',V.length],['owned','Mes véhicules',nOwned],['sale','À vendre',nSale],['locked','Accès restreint',nLock]];
  var h='';for(var j=0;j<t.length;j++)h+='<button class="tab'+(st.tab===t[j][0]?' on':'')+'" data-tab="'+t[j][0]+'">'+t[j][1]+'<b>'+t[j][2]+'</b></button>';
  $('#tabs').innerHTML=h;
  var seen={},chips='';
  for(var k=0;k<V.length;k++){var g=String(V[k].groupId);if(seen[g])continue;seen[g]=1;chips+='<button class="chip'+(String(st.group)===g?' on':'')+'" data-group="'+g+'">'+esc(groupName(V[k])||('Groupe '+g))+'</button>';}
  $('#chips').innerHTML=chips;
}
function renderGrid(){
  renderTabs();
  var list=filtered(), h='';
  for(var i=0;i<list.length;i++)h+=cardHTML(list[i]);
  $('#cards').innerHTML=h||'<div class="empty">Aucun véhicule ne correspond.</div>';
  $('#count').textContent=list.length+' véhicule'+(list.length>1?'s':'');
}

/* ---------- fiche ---------- */
function btn(cls,ic,label,act){return '<button class="btn '+cls+'"'+(act?' data-act="'+act+'"':'')+'>'+(ic?'<svg><use href="#'+ic+'"/></svg>':'')+label+'</button>';}
function renderDetail(){
  var v=st.sel; if(!v)return;
  var o=own(v), idx=Math.min(st.photo,2), ph=photoInner(v,idx), p=pp(v);
  $('#d-crumb').textContent=(v.brand||'N/C')+' · '+groupName(v);
  var big=$('#d-big'); big.className='big photo'+ph.cls; big.innerHTML=ph.html+(p!=null?'<span class="pp"><small>PP</small>'+p+'</span>':'')+'<span class="cap">'+PHOTO_LABELS[idx]+'</span>';
  var th='';for(var i=0;i<3;i++){var t=photoInner(v,i);th+='<div class="thumb photo'+t.cls+(i===idx?' on':'')+'" data-ph="'+i+'">'+t.html+'<span class="l">'+PHOTO_LABELS[i]+'</span></div>';}
  $('#d-thumbs').innerHTML=th;

  var A=[];
  if(o){
    if(P.flags.garage) A.push(o.spawned?btn('dark full','i-garage','Ranger au garage','ret'):btn('primary full','i-key','Sortir du garage','spawn'));
    var showIns=P.flags.insurance&&P.flags.garage, showAt=P.flags.garage&&hasCustom(v);
    if(showIns) A.push(o.insured?btn('disabled'+(showAt?'':' full'),'i-shield','Assuré'):btn('ghost'+(showAt?'':' full'),'i-shield','Assurance · '+money(v.insurance||0),'insure'));
    if(showAt) A.push(btn('ghost'+(showIns?'':' full'),'i-wrench','Atelier','atelier'));
    if(!P.flags.garage) A.push(btn('disabled full','i-garage','Garage indisponible ici'));
  } else if(!v.access){
    A.push(btn('disabled full','i-lock',esc(v.accessReason||'Accès restreint')));
  } else if(v.cantBuy){
    A.push(btn('disabled full','','Véhicule non achetable'));
  } else {
    if(P.flags.shop){
      if(v.coins) A.push(btn('gold full','','Acheter · '+fmt(v.coins)+' Suncoins','buycoins'));
      else { A.push(btn('primary full','i-euro','Acheter · '+(v.price>0?money(v.price):'gratuit'),'buy')); if(v.coinsAlt&&S.coins!=null) A.push(btn('gold full','','Ou payer '+fmt(v.coinsAlt)+' Suncoins','buycoins')); }
    } else A.push(btn('disabled full','','Vente indisponible ici'));
    if(v.canTest&&P.flags.garage) A.push(btn('ghost full','i-test','Essayer ('+fmt(P.flags.testTime||60)+' s)','test'));
  }
  var stats=v.stats||[], bars='', specs='';
  for(var j=0;j<stats.length;j++){
    var s=stats[j], pct=Math.min(100,Math.round((s.value||0)/(s.max||1)*100));
    bars+='<div class="bar"><span class="k" title="'+esc(s.label)+'">'+esc(s.label)+'</span><div class="t"><div class="f" style="width:'+pct+'%"></div></div><span class="n">'+fmt(s.value)+'</span></div>';
    specs+='<div><div class="k">'+esc(s.label)+'</div><span class="v">'+esc(statTxt(s))+'</span></div>';
  }
  specs+='<div><div class="k">Transmission</div><span class="v">'+nc(v.drivetrain)+'</span></div><div><div class="k">Aspiration</div><span class="v">'+nc(v.aspiration)+'</span></div><div><div class="k">Année</div><span class="v">'+nc(v.year)+'</span></div>';
  var hint=o?(P.flags.garage?'':'Ce concessionnaire ne gère pas le garage.'):(v.coins?'Achat exclusivement en Suncoins'+(S.coins!=null?' (solde : '+fmt(S.coins)+')':'')+'.':'Solde disponible : '+money(S.money||0)+(v.coinsAlt&&S.coins!=null?' · '+fmt(S.coins)+' Suncoins (taux : '+money(P.rate||0)+' = 1 Suncoin)':'')+'.');
  var lab=o?'Statut':(v.coins?'Prix en Suncoins':'Prix');
  $('#d-sheet').innerHTML='<div><div class="brand">'+flag(v.country)+nc(v.brand)+(v.country?'<span style="color:var(--faint);font-weight:600">· '+esc(countryName(v.country))+'</span>':'')+'</div>'
    +'<div class="title">'+esc(v.name)+'</div><div class="meta">'+nc(v.category)+' · '+nc(v.year)+' · Groupe '+esc(groupName(v))+'</div><div class="status">'+badges(v)+'</div></div>'
    +'<div class="specs">'+specs+'</div>'+(bars?'<div class="bars">'+bars+'</div>':'')
    +'<div class="pricebox"><div><div class="lab">'+lab+'</div>'+priceHTML(v)+'</div>'+(o&&!o.insured&&P.flags.insurance?'<div style="text-align:right"><div class="lab">Assurance</div><div class="price" style="font-size:1.1rem;color:var(--muted)">'+money(v.insurance||0)+'</div></div>':'')+'</div>'
    +'<div class="actions">'+A.join('')+'</div>'+(hint?'<div class="hint">'+hint+'</div>':'');
}

/* ---------- atelier ---------- */
var SWATCHES=['#ffffff','#e8e8e8','#9aa3ad','#5b5f66','#2b2d33','#101318','#f2c40c','#f0b429','#ff7a48','#e0342b','#d5202f','#8b1a1a','#ff4d6d','#c02c7c','#7a2fb8','#3a3d9e','#1d5bd6','#2c63c9','#00b5c9','#2f7d4a','#22a24a','#8bc34a','#8b5a2b','#e9d27a'];
var NEONS=['#ff2d55','#ff7a48','#ffd60a','#30d158','#00d4ff','#4d6bff','#bf5af2','#ffffff'];
function hex2rgb(h){h=h.replace('#','');return {r:parseInt(h.substr(0,2),16),g:parseInt(h.substr(2,2),16),b:parseInt(h.substr(4,2),16)};}
function rgb2css(c){return c?'rgb('+c.r+','+c.g+','+c.b+')':'transparent';}
function sameC(a,b){return !!a&&!!b&&a.r===b.r&&a.g===b.g&&a.b===b.b;}
function hsl2rgb(h,s,l){s/=100;l/=100;var k=function(n){return (n+h/30)%12;},a=s*Math.min(l,1-l),f=function(n){return l-a*Math.max(-1,Math.min(k(n)-3,Math.min(9-k(n),1)));};return {r:Math.round(255*f(0)),g:Math.round(255*f(8)),b:Math.round(255*f(4))};}
function draftFrom(c){c=c||{};return {color:c.color?{r:c.color.r,g:c.color.g,b:c.color.b}:null,neon:c.neon?{r:c.neon.r,g:c.neon.g,b:c.neon.b}:null,skin:c.skin||0,nitro:c.nitro||0,bodygroups:copy(c.bodygroups||{})};}
function pushDraft(){G('Custom',JSON.stringify(st.draft||{}));renderNeon();}
function renderNeon(){var n=$('#neon');var c=st.draft&&st.draft.neon;if(c){n.style.display='block';n.style.background='radial-gradient(50% 50% at 50% 50%,'+rgb2css(c)+' 0%,rgba(0,0,0,0) 70%)';}else n.style.display='none';}
function openAtelier(){
  var v=st.sel, o=own(v); if(!v||!o)return;
  st.svc=null; st.info=null; st.price=0;
  st.draft=draftFrom(o.custom); st.savedJson=JSON.stringify(o.custom||{});
  show('atelier'); renderAtelier(); pushDraft();
  setTimeout(syncStage,80);
}
function svcList(v){
  var c=v.custom||{}, L=[];
  if(c.color)L.push({k:'color',t:'Couleur de carrosserie',d:'Peinture complète',p:c.priceColor,ic:'i-paint'});
  if(c.neon)L.push({k:'neon',t:'Néon sous-caisse',d:'Éclairage sous le véhicule',p:c.priceNeon,ic:'i-neon'});
  if(c.skin)L.push({k:'skin',t:'Livrée',d:(st.info&&st.info.skins>1)?(st.info.skins+' livrées disponibles'):(st.info?'Aucune livrée sur ce modèle':'Chargement…'),p:c.priceSkin,ic:'i-skin',off:!!(st.info&&st.info.skins<=1)});
  if(c.body)L.push({k:'parts',t:'Pièces & options',d:(st.info&&st.info.bodygroups.length)?(st.info.bodygroups.length+' groupes de pièces'):(st.info?'Aucune pièce sur ce modèle':'Chargement…'),p:c.priceBody,ic:'i-wrench',off:!!(st.info&&!st.info.bodygroups.length)});
  if(c.nitro)L.push({k:'nitro',t:'Nitro',d:'Boost temporaire (3 niveaux)',p:c.priceNitro,ic:'i-bolt'});
  return L;
}
function changed(k){
  var d=st.draft, s=JSON.parse(st.savedJson||'{}');
  if(k==='color')return !!d.color&&!sameC(d.color,s.color);
  if(k==='neon')return (!!d.neon)!==(!!s.neon)||(!!d.neon&&!sameC(d.neon,s.neon));
  if(k==='skin')return (d.skin||0)!==(s.skin||0);
  if(k==='nitro')return (d.nitro||0)!==(s.nitro||0);
  if(k==='parts')return JSON.stringify(d.bodygroups||{})!==JSON.stringify(s.bodygroups||{});
  return false;
}
function renderAtelier(){
  var v=st.sel, o=own(v); if(!v||!o)return;
  $('#a-title').innerHTML='<div class="brand">'+flag(v.country)+nc(v.brand)+'</div><div class="name">'+esc(v.name)+'</div>';
  var L=svcList(v), h='';
  if(L.length){
    h+='<div class="cat">Personnalisation</div>';
    for(var i=0;i<L.length;i++){var it=L[i];
      var pr=changed(it.k)?'<span class="p mod">Modifié</span>':'<span class="p">'+money(it.p||0)+(it.k==='nitro'?'<small>/ niv.</small>':'')+'</span>';
      h+='<div class="item'+(st.svc===it.k?' on':'')+(it.off?' off':'')+'" data-svc="'+it.k+'"><div class="ic"><svg><use href="#'+it.ic+'"/></svg></div><div><div class="t">'+it.t+'</div><div class="d">'+esc(it.d)+'</div></div>'+pr+'</div>';
    }
  }
  if(P.flags.insurance){
    h+='<div class="cat">Services</div>';
    h+='<div class="item'+(st.svc==='ins'?' on':'')+'" data-svc="ins"><div class="ic"><svg><use href="#i-shield"/></svg></div><div><div class="t">Assurance</div><div class="d">Récupération en cas de perte ou de destruction</div></div>'+(o.insured?'<span class="p done">Assuré</span>':'<span class="p">'+money(v.insurance||0)+'</span>')+'</div>';
  }
  if(!h)h='<div class="cat">Aucun service</div><div class="row2"><span>Ce véhicule ne propose aucune personnalisation.</span></div>';
  $('#a-list').innerHTML=h;
  renderSub(); renderConds(); renderFoot(); renderNeon();
}
function renderSub(){
  var v=st.sel, d=st.draft, sub=$('#a-sub'), k=st.svc, h='';
  sub.className='sub'+(k?' show':'');
  if(!k){sub.innerHTML='';return;}
  if(k==='color'){
    var cur=d.color;
    h='<h4>Teinte <span>'+(changed('color')?'Modifiée':'Actuelle')+'</span></h4><div class="swatches">';
    for(var i=0;i<SWATCHES.length;i++){var c=hex2rgb(SWATCHES[i]);h+='<div class="sw'+(sameC(cur,c)?' on':'')+'" data-color="'+SWATCHES[i]+'" style="background:'+SWATCHES[i]+'"></div>';}
    h+='</div><h5>Teinte personnalisée</h5>'
      +'<div class="rng hue"><span>Teinte</span><input type="range" min="0" max="360" value="'+(st.hsl?st.hsl[0]:0)+'" data-hsl="0"></div>'
      +'<div class="rng"><span>Saturation</span><input type="range" min="0" max="100" value="'+(st.hsl?st.hsl[1]:80)+'" data-hsl="1"></div>'
      +'<div class="rng"><span>Luminosité</span><input type="range" min="0" max="100" value="'+(st.hsl?st.hsl[2]:50)+'" data-hsl="2"></div>'
      +'<div class="prevc"><i style="background:'+rgb2css(cur)+'"></i>'+(cur?'RVB '+cur.r+', '+cur.g+', '+cur.b:'Couleur d\'origine')+'</div>'
      +'<div class="opts" style="margin-top:.6rem;grid-template-columns:1fr"><div class="opt" data-reset="color">Remettre la couleur actuelle</div></div>';
  } else if(k==='neon'){
    h='<h4>Néon <span>'+(d.neon?'Activé':'Désactivé')+'</span></h4><div class="swatches">';
    for(var j=0;j<NEONS.length;j++){var n=hex2rgb(NEONS[j]);h+='<div class="sw'+(sameC(d.neon,n)?' on':'')+'" data-neon="'+NEONS[j]+'" style="background:'+NEONS[j]+';box-shadow:0 0 .6rem '+NEONS[j]+'"></div>';}
    h+='<div class="sw off'+(d.neon?'':' on')+'" data-neon=""></div></div><div class="row2" style="margin-top:.5rem"><span>Le néon s\'allume en jeu avec la touche configurée sur le serveur.</span></div>';
  } else if(k==='skin'){
    var n=(st.info&&st.info.skins)||1;
    h='<h4>Livrée <span>'+(d.skin?'Skin '+d.skin:'Origine')+'</span></h4><div class="opts n6">';
    for(var s=0;s<n;s++)h+='<div class="opt'+(d.skin===s?' on':'')+'" data-skin="'+s+'">'+(s===0?'Origine':'Skin '+s)+'</div>';
    h+='</div>';
  } else if(k==='parts'){
    var bgs=(st.info&&st.info.bodygroups)||[];
    h='<h4>Pièces &amp; options <span>'+(changed('parts')?'Modifiées':'Actuelles')+'</span></h4>';
    for(var b=0;b<bgs.length;b++){var bg=bgs[b], curv=(d.bodygroups||{})[String(bg.id)]||0;
      h+='<h5>'+esc(bg.name)+'</h5><div class="opts n6">';
      for(var x=0;x<bg.num;x++)h+='<div class="opt'+(curv===x?' on':'')+'" data-bg="'+bg.id+'" data-bgv="'+x+'">'+x+'</div>';
      h+='</div>';
    }
  } else if(k==='nitro'){
    var pn=(st.sel.custom||{}).priceNitro||0;
    h='<h4>Nitro <span>'+(d.nitro?'Niveau '+d.nitro:'Aucune')+'</span></h4><div class="opts">';
    for(var l=0;l<=3;l++)h+='<div class="opt'+(d.nitro===l?' on':'')+'" data-nitro="'+l+'">'+(l===0?'Aucune':'Niveau '+l)+'<small>'+(l===0?'—':money(pn*l))+'</small></div>';
    h+='</div><div class="row2"><span>Activation en jeu avec la touche nitro du serveur, au-dessus d\'une vitesse minimale.</span></div>';
  } else if(k==='ins'){
    var o=own(v);
    h='<h4>Assurance <span>'+(o.insured?'Couvert':'Non couvert')+'</span></h4><div class="row2"><span>'+(o.insured?'Ce véhicule est assuré : récupération gratuite auprès du PNJ assurance.':'Sans assurance, la récupération après perte ou destruction est payante et plus longue.')+'</span></div>'
      +(o.insured?'':'<div class="opts" style="grid-template-columns:1fr;margin-top:.5rem"><div class="opt on" data-act="insure">Souscrire · '+money(v.insurance||0)+'</div></div>');
  }
  sub.innerHTML=h;
}
function renderConds(){
  var v=st.sel, o=own(v), d=st.draft;
  var cond=function(cls,ic,t,s){return '<div class="cond"><i class="'+cls+'"><svg><use href="#'+ic+'"/></svg></i><div>'+t+'<small>'+s+'</small></div></div>';};
  var h='<span class="lab">État</span>';
  if(P.flags.insurance)h+=cond(o.insured?'ok':'bad',o.insured?'i-check':'i-x','Assurance',o.insured?'Couvert':'Non couvert');
  h+=cond(o.spawned?'warn':'ok','i-garage','Garage',o.spawned?'Sorti':'Rangé');
  if((v.custom||{}).nitro)h+=cond(d.nitro?'ok':'neutral','i-bolt','Nitro',d.nitro?'Niveau '+d.nitro:'Absente');
  $('#a-conds').innerHTML=h;
}
function anyChange(){return changed('color')||changed('neon')||changed('skin')||changed('nitro')||changed('parts');}
function renderFoot(){
  var can=anyChange();
  $('#a-foot').innerHTML='<button class="btn yellow'+(can?'':' disabled')+'" data-act="apply">Appliquer les modifications · '+money(st.price||0)+'</button><button class="btn outline" data-act="resetdraft">Annuler les changements</button>';
}

/* ---------- stage (modèle 3D Lua posé sur #stagehole) ---------- */
function syncStage(){
  if(st.view!=='atelier'||st.modal){G('SetStage','');return;}
  var el=$('#stagehole'); if(!el)return;
  var r=el.getBoundingClientRect();
  G('SetStage',JSON.stringify({x:Math.round(r.left),y:Math.round(r.top),w:Math.round(r.width),h:Math.round(r.height)}));
}
window.addEventListener('resize',function(){setTimeout(syncStage,50);});

/* ---------- navigation / modale ---------- */
function show(view){
  st.view=view;
  var mb=$('#btn-menu'); if(mb)mb.innerHTML='<svg><use href="#i-back"/></svg>'+(view==='grid'?'Fermer':'Menu');
  var vs=document.querySelectorAll('.view');
  for(var i=0;i<vs.length;i++)vs[i].className='view'+(vs[i].id==='view-'+view?' active':'');
  if(view!=='atelier')G('SetStage','');
}
function go(view){
  if(view==='grid'){show('grid');renderGrid();}
  else if(view==='detail'){show('detail');renderDetail();}
}
function modal(o){
  st.modal=true; st.onOk=o.onOk||null;
  $('#modal').innerHTML='<div class="box"><h3>'+o.title+'</h3><p>'+o.text+'</p><div class="mbtn"><button class="btn ghost" data-m="cancel">Annuler</button><button class="btn '+(o.cls||'primary')+'" data-m="ok">'+o.ok+'</button></div></div>';
  $('#modal').className='show'; syncStage();
}
function closeModal(){st.modal=false;st.onOk=null;$('#modal').className='';setTimeout(syncStage,30);}

function doAct(act){
  var v=st.sel; if(!v)return;
  if(act==='spawn')G('Spawn',v.id);
  else if(act==='ret')G('Return',v.id);
  else if(act==='test')G('Test',v.id);
  else if(act==='atelier')openAtelier();
  else if(act==='buy')modal({title:'Acheter ce véhicule ?',text:'<b>'+esc(v.name)+'</b> pour <b>'+(v.price>0?money(v.price):'gratuit')+'</b>. Le montant est débité immédiatement.',ok:'Acheter',onOk:function(){G('Buy',v.id);}});
  else if(act==='buycoins'){ var cp=v.coins||v.coinsAlt||0;
    if(S.coins!=null&&S.coins<cp){ modal({title:'Solde Suncoins insuffisant',text:'Il te manque <b>'+fmt(cp-S.coins)+' Suncoins</b> pour <b>'+esc(v.name)+'</b> ('+fmt(cp)+' Suncoins, solde : '+fmt(S.coins)+').'+(P.store?' Tu peux en acheter sur la boutique du serveur.':''),ok:P.store?'Acheter des Suncoins':'OK',cls:'gold',onOk:function(){if(P.store)G('BuySuncoins');}}); return; }
    modal({title:'Acheter en Suncoins ?',text:'<b>'+esc(v.name)+'</b> pour <b>'+fmt(cp)+' Suncoins</b>'+(v.coins?'. Achat exclusivement en Suncoins.':' (équivalent '+money(v.price)+', taux '+money(P.rate||0)+' = 1 Suncoin).')+(S.coins!=null?' Solde : '+fmt(S.coins)+' Suncoins.':''),ok:'Acheter',cls:'gold',onOk:function(){G('BuyCoins',v.id);}}); }
  else if(act==='insure')modal({title:'Souscrire l\'assurance ?',text:'<b>'+esc(v.name)+'</b> — assurance pour <b>'+money(v.insurance||0)+'</b>.',ok:'Souscrire',onOk:function(){G('Insure',v.id);}});
  else if(act==='apply'){ if(!anyChange())return; var pr=st.price||0; modal({title:'Appliquer les modifications ?',text:'Total : <b>'+money(pr)+'</b>. Le véhicule doit être rangé ou à proximité.',ok:'Appliquer',cls:'dark',onOk:function(){G('ApplyCustom',JSON.stringify(st.draft||{}));}}); }
  else if(act==='resetdraft'){ st.draft=draftFrom(own(v)&&own(v).custom); st.hsl=null; pushDraft(); renderAtelier(); }
}

document.addEventListener('click',function(e){
  var t=e.target.closest('[data-m],[data-go],[data-tab],[data-group],.card,[data-ph],[data-act],[data-svc],[data-color],[data-neon],[data-skin],[data-bg],[data-nitro],[data-reset],#btn-menu,#btn-close,#btn-returnall,#btn-store');
  if(!t)return;
  var ds=t.dataset;
  if(ds.m){snd();var f=st.onOk;closeModal();if(ds.m==='ok'&&f)f();return;}
  if(st.modal)return;
  if(t.id==='btn-close'){snd();G('Close');return;}
  if(t.id==='btn-menu'){snd();if(st.view==='grid')G('Close');else go('grid');return;}
  if(t.id==='btn-returnall'){snd();modal({title:'Tout ranger ?',text:'Range tous vos véhicules garés autour du concessionnaire.',ok:'Ranger',cls:'dark',onOk:function(){G('ReturnAll');}});return;}
  if(t.id==='btn-store'){snd();G('BuySuncoins');return;}
  if(ds.go){snd();go(ds.go);return;}
  if(ds.tab){snd();st.tab=ds.tab;renderGrid();return;}
  if(ds.group){snd();st.group=(String(st.group)===ds.group)?null:ds.group;renderGrid();return;}
  if(t.classList.contains('card')){snd();st.sel=byId(t.getAttribute('data-id'));st.photo=0;G('Select',st.sel.id);go('detail');return;}
  if(ds.ph!=null){snd();st.photo=+ds.ph;renderDetail();return;}
  if(ds.act){snd();doAct(ds.act);return;}
  if(ds.svc){if(t.classList.contains('off'))return;snd();st.svc=(st.svc===ds.svc)?null:ds.svc;st.hsl=null;renderAtelier();return;}
  var d=st.draft; if(!d)return;
  if(ds.color!=null){snd();d.color=hex2rgb(ds.color);st.hsl=null;pushDraft();renderAtelier();return;}
  if(ds.neon!=null){snd();d.neon=ds.neon?hex2rgb(ds.neon):null;pushDraft();renderAtelier();return;}
  if(ds.skin!=null){snd();d.skin=+ds.skin;pushDraft();renderAtelier();return;}
  if(ds.bg!=null){snd();d.bodygroups=d.bodygroups||{};d.bodygroups[String(ds.bg)]=+ds.bgv;pushDraft();renderAtelier();return;}
  if(ds.nitro!=null){snd();d.nitro=+ds.nitro;pushDraft();renderAtelier();return;}
  if(ds.reset==='color'){snd();var sv=JSON.parse(st.savedJson||'{}');d.color=sv.color?{r:sv.color.r,g:sv.color.g,b:sv.color.b}:null;st.hsl=null;pushDraft();renderAtelier();return;}
});
document.addEventListener('input',function(e){
  var t=e.target;
  if(t.dataset&&t.dataset.hsl!=null&&st.draft){
    var ins=document.querySelectorAll('[data-hsl]');
    st.hsl=[+ins[0].value,+ins[1].value,+ins[2].value];
    st.draft.color=hsl2rgb(st.hsl[0],st.hsl[1],st.hsl[2]);
    var pv=document.querySelector('.prevc'); if(pv)pv.innerHTML='<i style="background:'+rgb2css(st.draft.color)+'"></i>RVB '+st.draft.color.r+', '+st.draft.color.g+', '+st.draft.color.b;
    var sws=document.querySelectorAll('.sw[data-color]'); for(var i=0;i<sws.length;i++)sws[i].classList.remove('on');
    pushDraft();
  }
});
document.addEventListener('change',function(e){
  if(e.target.dataset&&e.target.dataset.hsl!=null){renderAtelier();}
});
$('#q').addEventListener('input',function(e){st.q=e.target.value||'';renderGrid();});
$('#sort').addEventListener('change',function(e){st.sort=e.target.value;renderGrid();});
document.addEventListener('keydown',function(e){
  if(e.key==='Escape'||e.keyCode===27){
    if(st.modal){closeModal();return;}
    if(st.view==='atelier'){go('detail');return;}
    if(st.view==='detail'){go('grid');return;}
    G('Close');
  }
});

/* ---------- barre du haut ---------- */
function renderTop(){
  $('#tb-money').textContent=money(S.money||0);
  if(S.coins==null){$('#seg-coins').style.display='none';}else{$('#seg-coins').style.display='';$('#tb-coins').textContent=fmt(S.coins);}
  $('#tb-out').textContent=S.spawned||0; $('#tb-max').textContent=P.player.maxOut||1;
  $('#tb-owned').textContent=ownedCount();
  $('#btn-returnall').style.display=P.flags.garage?'':'none';
  $('#btn-store').style.display=P.store?'':'none';
}
function clock(){var d=new Date();$('#tb-time').textContent=('0'+d.getHours()).slice(-2)+':'+('0'+d.getMinutes()).slice(-2);var m=['janv','févr','mars','avr','mai','juin','juil','août','sept','oct','nov','déc'];$('#tb-date').textContent=d.getDate()+' '+m[d.getMonth()];}
(function init(){
  var lg=$('#tb-logo'); if(P.logo){lg.src=P.logo;lg.onerror=function(){lg.style.display='none';};}else lg.style.display='none';
  $('#tb-npc').textContent=P.npc||'Concessionnaire';
  $('#tb-name').textContent=P.player.name||''; $('#tb-job').textContent=P.player.job||'';
  var n=(P.player.name||'?').replace(/^\s+/,''); $('#tb-av').textContent=(n.charAt(0)||'?').toUpperCase();
  clock(); setInterval(clock,15000);
  renderTop(); renderGrid();
})();

/* ---------- appels Lua -> JS ---------- */
window.RCD_State=function(s){
  S=s||{}; renderTop();
  if(st.view==='grid')renderGrid();
  else if(st.view==='detail')renderDetail();
  else if(st.view==='atelier'){
    var o=own(st.sel);
    if(!o){go('detail');return;}
    var j=JSON.stringify(o.custom||{});
    if(j!==st.savedJson){st.savedJson=j;st.draft=draftFrom(o.custom);st.hsl=null;pushDraft();}
    renderAtelier();
  }
};
window.RCD_AtelierInfo=function(info){ if(st.view!=='atelier'||!st.sel||String(info.id)!==String(st.sel.id))return; st.info=info; renderAtelier(); };
window.RCD_CustomPrice=function(o){ st.price=(o&&o.price)||0; if(st.view==='atelier')renderFoot(); };
window.RCD_Close=function(){document.body.className='closing';};
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

