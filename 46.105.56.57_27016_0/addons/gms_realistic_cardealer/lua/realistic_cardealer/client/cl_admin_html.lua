-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/client/cl_admin_html.lua
--[[
    Template HTML/CSS/JS du menu admin (/rcd) — même habillage que le menu joueur.
    Injecté par cl_admin_menu.lua (__PAYLOAD__). Pont JS -> Lua : gmod.* ; Lua -> JS : window.RCD_Admin*.
]]

RCD.AdminHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>Sunset Auto — Administration</title>
<link href="https://fonts.googleapis.com/css2?family=Barlow:ital,wght@0,500;0,600;0,700;0,800;1,800&family=Noto+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>
:root{
  --page:#e3e4e7;--card:#ffffff;--line:#d6d8dc;--line2:#c2c5cb;
  --ink:#17181b;--ink2:#34363c;--muted:#6f727a;--faint:#a3a6ad;
  --top:#0d0d10;--red:#d5202f;--yellow:#f5c400;--gold:#c98a12;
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
button,input,select{font:inherit;color:inherit}
button{cursor:pointer;background:none;border:0}
svg{display:block}
input,select{-webkit-user-select:text;user-select:text}
#app{height:100%;display:flex;flex-direction:column}

/* ---------- barre noire ---------- */
#topbar{height:3.1rem;background:var(--top);color:#fff;display:flex;align-items:stretch;flex:none;font-family:var(--fh);position:relative;z-index:5}
#topbar .seg{display:flex;align-items:center;padding:0 1rem;border-right:1px solid rgba(255,255,255,.1)}
#topbar .seg>*+*{margin-left:.6rem}
#topbar .seg.push{margin-left:auto}
#topbar .seg:last-child{border-right:0}
#topbar .lab{font-size:.68rem;letter-spacing:.08em;text-transform:uppercase;color:#9d9fa8;line-height:1}
#topbar .val{font-size:.95rem;font-weight:700;letter-spacing:.02em;line-height:1.1;white-space:nowrap}
#topbar .stack{display:flex;flex-direction:column}
#topbar .stack>*+*{margin-top:.18rem}
#topbar .logo img{width:2.1rem;height:2.1rem;border-radius:.4rem;object-fit:cover;background:#222}
#topbar .logo b{font-style:italic;font-weight:800;font-size:1.05rem;letter-spacing:.02em;white-space:nowrap}
#topbar .logo small{display:block;font-size:.62rem;color:#9d9fa8;letter-spacing:.14em;text-transform:uppercase;font-style:normal;font-weight:600;white-space:nowrap}
#topbar .tag{font-size:.7rem;padding:.18rem .5rem;border-radius:.25rem;background:#2b2b31;color:#dcdde3;letter-spacing:.06em;text-transform:uppercase;font-weight:600}
#topbar .close{width:2.2rem;height:2.2rem;border-radius:.4rem;display:flex;align-items:center;justify-content:center}
#topbar .close svg{width:1rem;height:1rem;fill:#c9cad0}
#topbar .close:hover{background:#2a2a30} #topbar .close:hover svg{fill:#fff}

/* ---------- structure ---------- */
#body{flex:1;min-height:0;display:grid;grid-template-columns:15rem 1fr;grid-gap:1.2rem;gap:1.2rem;padding:1.1rem 2.4rem 1.4rem}
.nav{background:#fff;border:1px solid var(--line);border-radius:.7rem;padding:.6rem;display:flex;flex-direction:column;align-self:start}
.nav button{display:flex;align-items:center;padding:.65rem .8rem;border-radius:.45rem;font-family:var(--fh);text-transform:uppercase;letter-spacing:.08em;font-size:.78rem;font-weight:700;color:var(--ink2);text-align:left;margin-bottom:.2rem;white-space:nowrap}
.nav button svg{width:1rem;height:1rem;fill:var(--muted);margin-right:.6rem;flex:none}
.nav button b{margin-left:auto;font-size:.7rem;color:var(--faint);font-weight:700}
.nav button:hover{background:#f3f3f6}
.nav button.on{background:var(--ink);color:#fff} .nav button.on svg{fill:#fff} .nav button.on b{color:#bbb}
.nav .wm{padding:.4rem .8rem .9rem;border-bottom:1px solid var(--line);margin-bottom:.5rem}
.nav .wm .mark{font-family:var(--fh);font-style:italic;font-weight:800;font-size:1.5rem;line-height:1;color:#1d1e22;white-space:nowrap}
.nav .wm .mark em{font-style:italic;color:var(--sun2)}
.nav .wm small{display:block;font-family:var(--fh);font-size:.62rem;letter-spacing:.14em;text-transform:uppercase;color:var(--muted);font-weight:600;margin-top:.2rem}
.panel{background:#fff;border:1px solid var(--line);border-radius:.7rem;min-height:0;overflow-y:auto;display:flex;flex-direction:column;position:relative}
.panel::-webkit-scrollbar{width:.45rem}.panel::-webkit-scrollbar-thumb{background:#c9ccd2;border-radius:99px}
.phead{display:flex;align-items:center;padding:.9rem 1.3rem;border-bottom:1px solid var(--line);position:sticky;top:0;background:#fff;z-index:2}
.phead>*+*{margin-left:1rem}
.phead h2{font-family:var(--fh);font-weight:800;font-size:1.2rem;text-transform:uppercase;letter-spacing:.06em;white-space:nowrap}
.phead .sub{font-size:.74rem;color:var(--muted)}
.spacer{flex:1}
.back{display:inline-flex;align-items:center;font-family:var(--fh);text-transform:uppercase;letter-spacing:.1em;font-size:.76rem;font-weight:700;color:var(--ink2);padding:.4rem .2rem;white-space:nowrap}
.back svg{width:.8rem;height:.8rem;fill:var(--ink2);margin-right:.5rem}
.back:hover{color:var(--red)} .back:hover svg{fill:var(--red)}

/* ---------- composants ---------- */
.search{display:flex;align-items:center;background:#fff;border:1px solid var(--line2);border-radius:.4rem;padding:0 .7rem;height:2.2rem;min-width:14rem}
.search svg{width:.9rem;height:.9rem;fill:var(--muted);margin-right:.5rem;flex:none}
.search input{border:0;outline:0;background:none;flex:1;min-width:0;font-size:.85rem}
.search input::placeholder{color:var(--faint)}
.btn{height:2.5rem;border-radius:.45rem;font-family:var(--fh);font-weight:700;text-transform:uppercase;letter-spacing:.08em;font-size:.8rem;display:inline-flex;align-items:center;justify-content:center;padding:0 1rem;border:1px solid transparent;white-space:nowrap;transition:transform .1s}
.btn svg{width:1rem;height:1rem;fill:currentColor;margin-right:.5rem;flex:none}
.btn:hover{transform:translateY(-1px)}
.btn.primary{background:linear-gradient(90deg,var(--sun1),var(--sun2),var(--sun3));color:#fff;box-shadow:0 .4rem 1rem rgba(255,122,72,.3)}
.btn.dark{background:var(--ink);color:#fff}
.btn.ghost{background:#fff;border-color:var(--line2);color:var(--ink2)}
.btn.danger{background:#fff;border-color:#f3c3c8;color:var(--red)}
.btn.sm{height:2.1rem;font-size:.72rem;padding:0 .75rem}
.btn.disabled{background:#f0f1f3;color:var(--faint);border-color:var(--line);cursor:default;box-shadow:none}
.btn.disabled:hover{transform:none}
.rows{display:flex;flex-direction:column}
.row{display:grid;align-items:center;grid-gap:1rem;gap:1rem;padding:.6rem 1.3rem;border-bottom:1px solid var(--line)}
.row:hover{background:#f7f7f9}
.row .name{font-family:var(--fh);font-weight:700;font-size:.98rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row .cell{font-size:.78rem;color:var(--ink2);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row .cell small{display:block;font-size:.62rem;color:var(--muted);text-transform:uppercase;letter-spacing:.08em}
.row .acts{display:flex;justify-content:flex-end}
.row .acts>*+*{margin-left:.4rem}
.ib{width:2.1rem;height:2.1rem;border-radius:.4rem;border:1px solid var(--line2);background:#fff;display:inline-flex;align-items:center;justify-content:center}
.ib svg{width:.9rem;height:.9rem;fill:var(--ink2)}
.ib:hover{border-color:var(--ink)} .ib.del:hover{border-color:var(--red)} .ib.del:hover svg{fill:var(--red)}
.thumb{width:5.4rem;padding-bottom:62%;border-radius:.3rem;position:relative;overflow:hidden;background:radial-gradient(120% 90% at 50% 20%,#fbfbfc,#dfe1e5)}
.thumb img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.thumb .ph{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center}
.thumb .ph svg{width:1.6rem;height:1.6rem;fill:#c3c6cc}
.thumb.none img{display:none}
.warn{font-family:var(--fh);font-size:.6rem;font-weight:700;letter-spacing:.08em;text-transform:uppercase;padding:.18rem .42rem;border-radius:.22rem;background:#fff4e0;color:#b25e00;border:1px solid #f3d9a8;display:inline-block;margin:.1rem .3rem .1rem 0;white-space:nowrap}
.warn.ok{background:var(--green-bg);color:var(--green);border-color:#bfe4cb}
.warn.gold{background:#fff7e0;color:var(--gold);border-color:#f0d9a0}
.empty{text-align:center;color:var(--muted);padding:3rem 0;font-size:.9rem}
.form{padding:1rem 1.3rem 1.4rem;display:grid;grid-gap:1rem;gap:1rem}
.fs{border:1px solid var(--line);border-radius:.6rem;padding:1rem 1.1rem;display:grid;grid-gap:.8rem;gap:.8rem}
.fs h3{font-family:var(--fh);font-weight:800;text-transform:uppercase;letter-spacing:.12em;font-size:.76rem;color:var(--ink2);display:flex;align-items:center;cursor:pointer}
.fs h3::before{content:"";width:.5rem;height:.5rem;border-right:2px solid var(--red);border-bottom:2px solid var(--red);transform:rotate(45deg);margin-right:.6rem;transition:transform .12s}
.fs.closed h3::before{transform:rotate(-45deg)}
.fs.closed>*:not(h3){display:none}
.fs h3 small{font-weight:500;letter-spacing:0;text-transform:none;color:var(--muted);font-size:.7rem;margin-left:.5rem}
.g2{display:grid;grid-template-columns:1fr 1fr;grid-gap:.8rem;gap:.8rem} .g3{display:grid;grid-template-columns:1fr 1fr 1fr;grid-gap:.8rem;gap:.8rem}
.f label{display:block;font-size:.64rem;text-transform:uppercase;letter-spacing:.1em;color:var(--muted);font-weight:700;margin-bottom:.3rem}
.f label b{color:var(--red)}
.f input,.f select{width:100%;height:2.4rem;border:1px solid var(--line2);border-radius:.4rem;padding:0 .7rem;font-size:.85rem;background:#fff;outline:0}
.f input:focus,.f select:focus{border-color:var(--ink)}
.f .help{font-size:.66rem;color:var(--muted);margin-top:.3rem}
.line{display:flex;align-items:center;justify-content:space-between;padding:.5rem .7rem;border:1px solid var(--line);border-radius:.4rem;min-height:2.9rem}
.line .t{font-size:.8rem;font-weight:600;padding-right:.8rem}
.line .t small{display:block;font-size:.64rem;color:var(--muted);font-weight:500}
.line .r{display:flex;align-items:center;flex:none}
.line .r>*+*{margin-left:.5rem}
.line input,.line select{height:2rem;border:1px solid var(--line2);border-radius:.35rem;padding:0 .5rem;font-size:.8rem;background:#fff;outline:0}
.line input.num{width:7rem;text-align:right}
.line input.txt{width:14rem}
.line select{max-width:14rem}
.tg{width:2.6rem;height:1.4rem;border-radius:99px;background:#cfd2d8;position:relative;cursor:pointer;flex:none}
.tg::after{content:"";position:absolute;top:.2rem;left:.2rem;width:1rem;height:1rem;border-radius:50%;background:#fff;transition:left .12s;box-shadow:0 1px 2px rgba(0,0,0,.2)}
.tg.on{background:var(--green)} .tg.on::after{left:1.4rem}
.kbd{font-family:Consolas,monospace;font-size:.78rem;background:#f3f3f5;border:1px solid var(--line2);border-radius:.3rem;padding:.3rem .55rem;min-width:6rem;text-align:center}
.kbd.cap{background:#fff4e0;border-color:#f3d9a8;color:#b25e00;font-family:var(--fh);text-transform:uppercase;letter-spacing:.06em;font-weight:700}
.chk{display:grid;grid-template-columns:repeat(3,1fr);grid-gap:.4rem;gap:.4rem}
.ck{display:flex;align-items:center;padding:.5rem .6rem;border:1px solid var(--line);border-radius:.4rem;font-size:.8rem;cursor:pointer;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ck i{width:1rem;height:1rem;border-radius:.25rem;border:1px solid var(--line2);margin-right:.5rem;flex:none;display:flex;align-items:center;justify-content:center;font-style:normal}
.ck i svg{width:.7rem;height:.7rem;fill:#fff;display:none}
.ck.on{border-color:var(--green);background:var(--green-bg)} .ck.on i{background:var(--green);border-color:var(--green)} .ck.on i svg{display:block}
.swatches{display:grid;grid-template-columns:repeat(12,1fr);grid-gap:.35rem;gap:.35rem;flex:1;margin-right:.8rem}
.sw{padding-bottom:100%;border-radius:.3rem;border:2px solid transparent;cursor:pointer;box-shadow:inset 0 0 0 1px rgba(0,0,0,.12)}
.sw.on{border-color:var(--ink)}
.cprev{width:2rem;height:2rem;border-radius:.35rem;box-shadow:inset 0 0 0 1px rgba(0,0,0,.15);flex:none}
.hexin{width:6.5rem!important;font-family:Consolas,monospace}
.picker{position:relative}
.picker .list{position:absolute;left:0;right:0;top:100%;margin-top:.2rem;background:#fff;border:1px solid var(--line2);border-radius:.4rem;max-height:14rem;overflow-y:auto;z-index:9;box-shadow:0 .6rem 1.2rem rgba(0,0,0,.14)}
.picker .list div{padding:.45rem .7rem;font-size:.8rem;cursor:pointer;border-bottom:1px solid var(--line)}
.picker .list div small{display:block;color:var(--muted);font-size:.64rem}
.picker .list div:hover{background:#f3f3f6}
.stage{position:relative;border-radius:.6rem;overflow:hidden;background:radial-gradient(90% 70% at 40% 40%,#5e6470 0%,#2c2f36 45%,#101114 100%);padding-bottom:62%}
.stage .hint{position:absolute;left:.8rem;bottom:.6rem;font-size:.66rem;color:#b9bbc4;letter-spacing:.06em;font-family:var(--fh);text-transform:uppercase}
.stage .nomodel{position:absolute;left:0;right:0;top:44%;text-align:center;color:#8d9096;font-size:.8rem}
#stagehole{position:absolute;left:0;top:0;right:0;bottom:1.8rem}
.rng{display:grid;grid-template-columns:6rem 1fr 3.4rem;align-items:center;grid-gap:.6rem;gap:.6rem;font-size:.7rem;color:var(--ink2);text-transform:uppercase;letter-spacing:.08em;font-family:var(--fh);font-weight:600}
.rng input{-webkit-appearance:none;appearance:none;height:.45rem;border-radius:99px;background:#dfe1e5;outline:0;width:100%}
.rng input::-webkit-slider-thumb{-webkit-appearance:none;width:1rem;height:1rem;border-radius:50%;background:var(--ink);cursor:pointer}
.rng b{text-align:right;font-family:Consolas,monospace;font-weight:600}
.ffoot{display:flex;justify-content:flex-end;position:sticky;bottom:0;background:#fff;padding:.8rem 1.3rem;border-top:1px solid var(--line);z-index:2}
.ffoot>*+*{margin-left:.6rem}
.two{display:grid;grid-template-columns:1fr 1.25fr;grid-gap:1rem;gap:1rem;align-items:start}
.note{font-size:.72rem;color:var(--muted);padding:.2rem 0}
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(10,10,14,.62);display:none;align-items:center;justify-content:center;z-index:50}
#modal.show{display:flex}
#modal .box{width:30rem;max-width:90%;background:#fff;color:var(--ink);border-radius:.7rem;padding:1.4rem 1.5rem;box-shadow:0 1rem 2rem rgba(0,0,0,.35)}
#modal h3{font-family:var(--fh);font-weight:800;font-size:1.2rem;text-transform:uppercase;letter-spacing:.04em;margin-bottom:.5rem}
#modal p{font-size:.86rem;color:var(--ink2);line-height:1.45}
#modal .mbtn{display:grid;grid-template-columns:1fr 1fr;grid-gap:.6rem;gap:.6rem;margin-top:1.2rem}
.toast{position:absolute;right:1.4rem;bottom:1.4rem;background:var(--ink);color:#fff;padding:.6rem 1rem;border-radius:.45rem;font-size:.8rem;z-index:60;display:none}
.toast.show{display:block}
/* ---------- écrans étroits ---------- */
@media (max-width:1300px){
  #body{grid-template-columns:11rem 1fr;padding:.8rem 1rem 1rem}
  .two{grid-template-columns:1fr}
  .row{grid-template-columns:5.4rem 1fr auto !important}
  .row .cell{display:none}
  .chk{grid-template-columns:1fr 1fr}
  .g3{grid-template-columns:1fr 1fr}
  .swatches{grid-template-columns:repeat(8,1fr)}
  .phead .sub{display:none}
}
</style>
</head>
<body>
<svg width="0" height="0" style="position:absolute">
  <symbol id="i-car" viewBox="0 0 24 24"><path d="M18.9 6.5A1.5 1.5 0 0 0 17.5 5.5h-11c-.6 0-1.2.4-1.4 1L3 12v8a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-1h12v1a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-8l-2.1-5.5zM6.5 16a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zm11 0a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zM5 11l1.5-4h11l1.5 4H5z"/></symbol>
  <symbol id="i-list" viewBox="0 0 24 24"><path d="M3 5h18v3H3zm0 5.5h18v3H3zM3 16h18v3H3z"/></symbol>
  <symbol id="i-cog" viewBox="0 0 24 24"><path d="M19.4 13a7.6 7.6 0 0 0 0-2l2.1-1.6-2-3.5-2.5 1a7.6 7.6 0 0 0-1.7-1L15 3H9l-.3 2.9a7.6 7.6 0 0 0-1.7 1l-2.5-1-2 3.5L4.6 11a7.6 7.6 0 0 0 0 2l-2.1 1.6 2 3.5 2.5-1a7.6 7.6 0 0 0 1.7 1L9 21h6l.3-2.9a7.6 7.6 0 0 0 1.7-1l2.5 1 2-3.5-2.1-1.6zM12 15.5a3.5 3.5 0 1 1 0-7 3.5 3.5 0 0 1 0 7z"/></symbol>
  <symbol id="i-users" viewBox="0 0 24 24"><path d="M16 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm-8 0a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm0 2c-2.3 0-7 1.2-7 3.5V19h14v-2.5C15 14.2 10.3 13 8 13zm8 0h-.9c1.2.8 1.9 1.9 1.9 3.5V19h6v-2.5c0-2.3-4.7-3.5-7-3.5z"/></symbol>
  <symbol id="i-pin" viewBox="0 0 24 24"><path d="M12 2a7 7 0 0 0-7 7c0 5.2 7 13 7 13s7-7.8 7-13a7 7 0 0 0-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/></symbol>
  <symbol id="i-plus" viewBox="0 0 24 24"><path d="M11 5h2v6h6v2h-6v6h-2v-6H5v-2h6z"/></symbol>
  <symbol id="i-edit" viewBox="0 0 24 24"><path d="M3 17.3V21h3.7L17.8 9.9l-3.7-3.7L3 17.3zm17.7-10.2a1 1 0 0 0 0-1.4l-2.4-2.4a1 1 0 0 0-1.4 0l-1.8 1.8 3.7 3.7 1.9-1.7z"/></symbol>
  <symbol id="i-del" viewBox="0 0 24 24"><path d="M6 19a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z"/></symbol>
  <symbol id="i-search" viewBox="0 0 24 24"><path d="M15.5 14h-.8l-.3-.3A6.5 6.5 0 1 0 14 15.5l.3.3v.8l5 5 1.5-1.5-5-5zm-6 0a4.5 4.5 0 1 1 0-9 4.5 4.5 0 0 1 0 9z"/></symbol>
  <symbol id="i-back" viewBox="0 0 24 24"><path d="M20 11H7.8l5.6-5.6L12 4l-8 8 8 8 1.4-1.4L7.8 13H20z"/></symbol>
  <symbol id="i-close" viewBox="0 0 24 24"><path d="M19 6.4 17.6 5 12 10.6 6.4 5 5 6.4l5.6 5.6L5 17.6 6.4 19l5.6-5.6 5.6 5.6 1.4-1.4-5.6-5.6z"/></symbol>
  <symbol id="i-check" viewBox="0 0 24 24"><path d="M9.5 16.2 5.3 12l-1.4 1.4 5.6 5.6 12-12-1.4-1.4z"/></symbol>
  <symbol id="i-user" viewBox="0 0 24 24"><path d="M12 12a5 5 0 1 0 0-10 5 5 0 0 0 0 10zm0 2c-3.3 0-10 1.7-10 5v3h20v-3c0-3.3-6.7-5-10-5z"/></symbol>
  <symbol id="i-save" viewBox="0 0 24 24"><path d="M17 3H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V7l-4-4zm-5 16a3 3 0 1 1 0-6 3 3 0 0 1 0 6zm3-10H5V5h10v4z"/></symbol>
  <symbol id="i-refresh" viewBox="0 0 24 24"><path d="M17.6 6.4A8 8 0 0 0 4.3 10h2.1a6 6 0 0 1 9.8-2.2L13.5 10H20V3.5l-2.4 2.9zM6.4 17.6A8 8 0 0 0 19.7 14h-2.1a6 6 0 0 1-9.8 2.2l2.7-2.2H4v6.5l2.4-2.9z"/></symbol>
</svg>

<div id="app">
  <header id="topbar">
    <div class="seg logo">
      <img id="tb-logo" alt="" src="">
      <div><b>SUNSET <span style="color:#ffb155">AUTO</span></b><small>Administration</small></div>
    </div>
    <div class="seg"><div class="stack"><span class="lab">Connecté</span><span class="val" id="tb-name"></span></div><span class="tag" id="tb-group"></span></div>
    <div class="seg push"><span class="lab" id="tb-hint">Échap = retour / fermer</span></div>
    <div class="seg"><button class="close" id="btn-close" title="Fermer"><svg><use href="#i-close"/></svg></button></div>
  </header>
  <div id="body">
    <nav class="nav" id="nav"></nav>
    <div class="panel" id="panel"></div>
  </div>
</div>
<div id="modal"></div>
<div class="toast" id="toast"></div>

<script>
var P = __PAYLOAD__;
var st = {view:'vehicles', q:'', form:null, gform:null, sdraft:{}, pdata:null, pchanges:{}, npc:null, capture:null, modelInfo:null, modal:false, onOk:null, pick:'', closed:{}};
var NB = ' ';
var SWATCHES=['#f8f7fc','#e8e8e8','#9aa3ad','#5b5f66','#2b2d33','#101318','#f2c40c','#f0b429','#ff7a48','#e0342b','#d5202f','#8b1a1a','#ff4d6d','#c02c7c','#7a2fb8','#3a3d9e','#1d5bd6','#2c63c9','#00b5c9','#2f7d4a','#22a24a','#8bc34a','#8b5a2b','#e9d27a'];

function G(fn){var a=Array.prototype.slice.call(arguments,1);try{if(window.gmod&&gmod[fn])return gmod[fn].apply(null,a);}catch(e){}}
function snd(){G('PlaySound','click');}
function $(s){return document.querySelector(s);}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function fmt(n){n=Math.round(n||0);var neg=n<0;n=Math.abs(n);return (neg?'-':'')+String(n).replace(/\B(?=(\d{3})+(?!\d))/g,NB);}
function money(n){return (P.currency==='€')?(fmt(n)+' €'):(P.currency||'$')+fmt(n);}
function copy(o){return JSON.parse(JSON.stringify(o==null?null:o));}
function L(k){return (P.labels&&P.labels[k])||k;}
function groupName(id){for(var i=0;i<P.groups.length;i++)if(P.groups[i].id==id)return P.groups[i].name;return '?';}
function vehById(id){for(var i=0;i<P.vehicles.length;i++)if(P.vehicles[i].id==id)return P.vehicles[i];return null;}
function grpById(id){for(var i=0;i<P.groups.length;i++)if(P.groups[i].id==id)return P.groups[i];return null;}
function classById(c){for(var i=0;i<(P.classes||[]).length;i++)if(P.classes[i].c===c)return P.classes[i];return null;}
function hex2rgb(h){h=String(h||'').replace('#','');if(h.length===3)h=h[0]+h[0]+h[1]+h[1]+h[2]+h[2];if(!/^[0-9a-fA-F]{6}$/.test(h))return null;return {r:parseInt(h.substr(0,2),16),g:parseInt(h.substr(2,2),16),b:parseInt(h.substr(4,2),16)};}
function rgb2hex(c){if(!c)return '#ffffff';var h=function(n){n=Math.max(0,Math.min(255,Math.round(n||0)));return ('0'+n.toString(16)).slice(-2);};return '#'+h(c.r)+h(c.g)+h(c.b);}
function toast(t){var el=$('#toast');el.textContent=t;el.className='toast show';clearTimeout(st.toastT);st.toastT=setTimeout(function(){el.className='toast';},2200);}

/* ---------- navigation ---------- */
var NAV=[['vehicles','i-car','Véhicules'],['groups','i-list','Groupes'],['settings','i-cog','Paramètres'],['players','i-users','Joueurs']];
function navKey(v){return {vehicle:'vehicles',group:'groups',player:'players'}[v]||v;}
function renderNav(){
  var h='<div class="wm"><div class="mark">SUNSET <em>AUTO</em></div><small>Admin · concessionnaire</small></div>';
  for(var i=0;i<NAV.length;i++){var n=NAV[i],cnt=n[0]==='vehicles'?P.vehicles.length:n[0]==='groups'?P.groups.length:n[0]==='players'?P.players.length:'';h+='<button class="'+(navKey(st.view)===n[0]?'on':'')+'" data-nav="'+n[0]+'"><svg><use href="#'+n[1]+'"/></svg>'+n[2]+(cnt!==''?'<b>'+cnt+'</b>':'')+'</button>';}
  if(st.npc)h+='<button class="'+(st.view==='npc'?'on':'')+'" data-nav="npc"><svg><use href="#i-pin"/></svg>PNJ #'+st.npc.id+'</button>';
  $('#nav').innerHTML=h;
}
function show(view){
  st.view=view; renderNav();
  if(view!=='vehicle')G('SetStage','');
  var r={vehicles:renderVehicles,vehicle:renderVehicleForm,groups:renderGroups,group:renderGroupForm,settings:renderSettings,players:renderPlayers,player:renderPlayer,npc:renderNPC}[view];
  if(r)r();
  $('#panel').scrollTop=0;
}

/* ---------- véhicules : liste ---------- */
function thumb(v){var u=(v.options||{}).image1||'';return '<div class="thumb'+(u?'':' none')+'">'+(u?'<img src="'+esc(u)+'" onerror="this.parentNode.className+=\' none\'">':'')+'<div class="ph"><svg><use href="#i-car"/></svg></div></div>';}
function vehWarn(v){
  var o=v.options||{},w='',miss=0;
  ['brand','country','year','category','drivetrain','aspiration'].forEach(function(k){if(!(o[k]||'').trim())miss++;});
  var ph=[o.image1,o.image2,o.image3].filter(function(u){return !!(u||'').trim();}).length;
  if(ph<3)w+='<span class="warn">Photos '+ph+'/3</span>';
  if(miss)w+='<span class="warn">'+miss+' info'+(miss>1?'s':'')+' N/C</span>';
  if(o.coinsEnabled&&+o.coinsPrice>0)w+='<span class="warn gold">'+fmt(+o.coinsPrice)+' Suncoins</span>';
  if(o.cantBuyVehicle)w+='<span class="warn">Non achetable</span>';
  if(!w)w='<span class="warn ok">Complet</span>';
  return w;
}
function renderVehicles(){
  var q=st.q.toLowerCase(), list=P.vehicles.filter(function(v){return !q||((v.name||'')+' '+(v.class||'')+' '+((v.options||{}).brand||'')+' '+groupName(v.groupId)).toLowerCase().indexOf(q)>=0;});
  var h='<div class="phead"><h2>'+esc(L('vehicles'))+'</h2><span class="sub">'+P.vehicles.length+' véhicules · '+P.vehicles.filter(function(v){return vehWarn(v).indexOf('warn ok')<0;}).length+' à compléter</span><div class="spacer"></div><label class="search"><svg><use href="#i-search"/></svg><input id="vq" placeholder="Filtrer…" value="'+esc(st.q)+'"></label><button class="btn dark sm" data-act="newvehicle"><svg><use href="#i-plus"/></svg>'+esc(L('createVehicle'))+'</button></div><div class="rows">';
  if(!list.length)h+='<div class="empty">Aucun véhicule.</div>';
  for(var i=0;i<list.length;i++){var v=list[i],o=v.options||{};
    h+='<div class="row" style="grid-template-columns:5.4rem 1.4fr 1fr .9fr .9fr 1.4fr auto" data-edit="'+v.id+'">'+thumb(v)
      +'<div><div class="name">'+esc(v.name)+'</div><div class="cell" style="color:var(--muted)">#'+v.id+' · '+esc(o.brand||'N/C')+'</div></div>'
      +'<div class="cell"><small>Classe</small>'+esc(v.class)+'</div><div class="cell"><small>Groupe</small>'+esc(groupName(v.groupId))+'</div>'
      +'<div class="cell"><small>Prix</small>'+money(v.price)+'</div><div>'+vehWarn(v)+'</div>'
      +'<div class="acts"><button class="ib" data-edit="'+v.id+'" title="Modifier"><svg><use href="#i-edit"/></svg></button><button class="ib del" data-delveh="'+v.id+'" title="Supprimer"><svg><use href="#i-del"/></svg></button></div></div>';
  }
  $('#panel').innerHTML=h+'</div>';
}

/* ---------- véhicules : formulaire ---------- */
function newForm(v){
  var f={id:v?v.id:null,name:v?v.name:'',class:v?v.class:'',groupId:v?v.groupId:(P.groups[0]?P.groups[0].id:0),price:v?v.price:0,options:copy(v?v.options:{})||{}};
  P.vehicleSchema.forEach(function(sec){(sec.items||[]).forEach(function(it){if(f.options[it.k]==null)f.options[it.k]=copy(it.def);});});
  if(!f.options.angle)f.options.angle={p:0,y:0,r:0};
  if(f.options.scale==null)f.options.scale=1;
  return f;
}
function previewPayload(){var f=st.form,o=f.options;return {class:f.class,angle:o.angle,scale:o.scale,color:o.defaultColor,skin:o.skin||0,bodygroups:o.defaultBodygroups||{}};}
var pvT=null;function pushPreview(){clearTimeout(pvT);pvT=setTimeout(function(){if(st.view==='vehicle'&&st.form&&st.form.class)G('Preview',JSON.stringify(previewPayload()));},40);}
function syncStage(){if(st.view!=='vehicle'||st.modal){G('SetStage','');return;}var el=$('#stagehole');if(!el)return;var r=el.getBoundingClientRect();G('SetStage',JSON.stringify({x:Math.round(r.left),y:Math.round(r.top),w:Math.round(r.width),h:Math.round(r.height)}));}
window.addEventListener('resize',function(){setTimeout(syncStage,50);});
function field(it,val,scope){
  var k=it.k,id='data-o="'+k+'"';
  if(it.t==='bool')return '<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><div class="tg'+(val?' on':'')+'" '+id+'></div></div></div>';
  if(it.t==='number')return '<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><input class="num" type="number" step="any" '+id+' value="'+esc(val==null?'':val)+'"></div></div>';
  if(it.t==='text')return '<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><input class="txt" type="text" '+id+' value="'+esc(val==null?'':val)+'"></div></div>';
  if(it.t==='select'){var h='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><select '+id+'><option value="">N/C — non configuré</option>';(it.opts||[]).forEach(function(o){var c=o[0],n=o[1];h+='<option value="'+esc(c)+'"'+(String(val)===String(c)?' selected':'')+'>'+esc(n)+'</option>';});return h+'</select></div></div>';}
  if(it.t==='color'){var hx=rgb2hex(val),h2='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r" style="flex:1;justify-content:flex-end"><div class="swatches">';SWATCHES.forEach(function(s){h2+='<div class="sw'+(hx===s?' on':'')+'" data-col="'+k+'" data-hex="'+s+'" style="background:'+s+'"></div>';});return h2+'</div><div class="cprev" style="background:'+hx+'"></div><input class="hexin" type="text" data-hex-in="'+k+'" value="'+hx+'"></div></div>';}
  if(it.t==='skin'){var n=(st.modelInfo&&st.modelInfo.skins)||0,h3='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><select '+id+'>';if(!n)h3+='<option value="'+esc(val||0)+'">'+esc(L('skin'))+' '+esc(val||0)+'</option>';for(var i=0;i<n;i++)h3+='<option value="'+i+'"'+(+val===i?' selected':'')+'>'+esc(L('skin'))+' '+i+'</option>';return h3+'</select></div></div>';}
  if(it.t==='nitro'){var h4='<div class="line"><div class="t">'+esc(it.l)+'</div><div class="r"><select '+id+'>';for(var j=0;j<=3;j++)h4+='<option value="'+j+'"'+(+val===j?' selected':'')+'>'+(j===0?esc(L('none')):esc(L('nitro'))+' '+j)+'</option>';return h4+'</select></div></div>';}
  if(it.t==='bodygroups'){var bgs=(st.modelInfo&&st.modelInfo.bodygroups)||[];if(!bgs.length)return '<div class="line"><div class="t">'+esc(it.l)+'<small>'+(st.form.class?'Aucun bodygroup sur ce modèle':'Choisis d\'abord une classe')+'</small></div></div>';var h5='';bgs.forEach(function(bg){var cur=+((val||{})[String(bg.id)]||0);h5+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+esc(bg.name)+'</small></div><div class="r"><select data-bg="'+bg.id+'">';for(var x=0;x<bg.num;x++)h5+='<option value="'+x+'"'+(cur===x?' selected':'')+'>'+x+' — '+esc((bg.subs||[])[x]||'')+'</option>';h5+='</select></div></div>';});return h5;}
  return '';
}
function renderVehicleForm(){
  var f=st.form; if(!f){st.form=f=newForm(null);}
  var cls=classById(f.class), a=f.options.angle||{p:0,y:0,r:0};
  var h='<div class="phead"><button class="back" data-nav="vehicles"><svg><use href="#i-back"/></svg>Liste</button><h2>'+(f.id?'Modifier · '+esc(f.name):esc(L('createVehicle')))+'</h2><span class="sub">'+(f.id?'id #'+f.id+' — les champs vides s\'affichent « N/C » côté joueur':'')+'</span></div>';
  h+='<div class="form"><div class="two"><div>';
  h+='<div class="fs"><h3 data-sec="view">'+esc(L('vehicleView'))+'<small>cliquer-glisser pour tourner</small></h3><div class="stage"><div id="stagehole"></div>'+(f.class?'':'<div class="nomodel">Choisis une classe pour voir le modèle</div>')+'<div class="hint">Aperçu 3D</div></div>'
    +'<div class="rng"><span>Angle P</span><input type="range" min="-180" max="180" step="1" data-ang="p" value="'+(a.p||0)+'"><b>'+(a.p||0)+'</b></div>'
    +'<div class="rng"><span>Angle Y</span><input type="range" min="-180" max="180" step="1" data-ang="y" value="'+(a.y||0)+'"><b>'+(a.y||0)+'</b></div>'
    +'<div class="rng"><span>Angle R</span><input type="range" min="-180" max="180" step="1" data-ang="r" value="'+(a.r||0)+'"><b>'+(a.r||0)+'</b></div>'
    +'<div class="rng"><span>Échelle</span><input type="range" min="0.1" max="2" step="0.05" data-scale="1" value="'+(f.options.scale||1)+'"><b>'+(f.options.scale||1)+'</b></div>'
    +'<div class="note">L\'angle est appliqué au modèle dans l\'atelier joueur. Le cadrage caméra est automatique.</div></div>';
  h+='</div><div>';
  h+='<div class="fs"><h3 data-sec="core">Identité<small>* obligatoire</small></h3>'
    +'<div class="f"><label>'+esc(L('enterVehicleName'))+' <b>*</b></label><input type="text" data-core="name" value="'+esc(f.name)+'"></div>'
    +'<div class="f picker"><label>'+esc(L('chooseVehicleClass'))+' <b>*</b></label><input type="text" id="clsq" placeholder="Rechercher une classe…" value="'+esc(cls?(cls.n+' ('+cls.c+')'):(f.class||''))+'"><div class="list" id="clslist" style="display:none"></div><div class="help">'+(f.class?esc(f.class)+(cls?' · '+esc(cls.m):''):'Tape pour filtrer parmi '+(P.classes||[]).length+' classes')+'</div></div>'
    +'<div class="g2"><div class="f"><label>'+esc(L('chooseVehicleGroup'))+' <b>*</b></label><select data-core="groupId">';
  P.groups.forEach(function(g){h+='<option value="'+g.id+'"'+(g.id==f.groupId?' selected':'')+'>'+esc(g.name)+'</option>';});
  h+='</select></div><div class="f"><label>'+esc(L('enterVehiclePrice'))+'</label><input type="number" step="1" min="0" data-core="price" value="'+esc(f.price)+'"></div></div></div>';
  P.vehicleSchema.forEach(function(sec){h+='<div class="fs'+(st.closed[sec.id]?' closed':'')+'"><h3 data-sec="'+sec.id+'">'+esc(sec.title)+'</h3>';(sec.items||[]).forEach(function(it){h+=field(it,f.options[it.k]);});h+='</div>';});
  h+='</div></div></div>';
  h+='<div class="ffoot">'+(f.id?'<button class="btn danger" data-delveh="'+f.id+'">Supprimer</button>':'')+'<div class="spacer"></div><button class="btn ghost" data-nav="vehicles">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="savevehicle"><svg><use href="#i-save"/></svg>Enregistrer le véhicule</button></div>';
  $('#panel').innerHTML=h;
  setTimeout(syncStage,60); pushPreview();
}
function renderClassList(q){
  var box=$('#clslist'); if(!box)return; q=(q||'').toLowerCase().trim();
  var list=(P.classes||[]).filter(function(c){return !q||(c.n+' '+c.c).toLowerCase().indexOf(q)>=0;}).slice(0,60);
  if(!q&&!list.length){box.style.display='none';return;}
  box.innerHTML=list.map(function(c){return '<div data-cls="'+esc(c.c)+'">'+esc(c.n)+'<small>'+esc(c.c)+' · '+esc(c.m)+'</small></div>';}).join('')||'<div>Aucune classe</div>';
  box.style.display='block';
}
function saveVehicle(){
  var f=st.form; if(!f.name.trim()){toast('Nom obligatoire');return;} if(!f.class){toast('Classe obligatoire');return;} if(!f.groupId){toast('Groupe obligatoire');return;}
  var o=copy(f.options); for(var k in o){if(typeof o[k]==='string')o[k]=o[k].trim();}
  P.vehicleSchema.forEach(function(sec){(sec.items||[]).forEach(function(it){if(it.t==='number')o[it.k]=+o[it.k]||0;});});
  G('SaveVehicle',JSON.stringify({id:f.id,name:f.name.trim(),class:f.class,groupId:+f.groupId,price:Math.max(0,Math.floor(+f.price||0)),options:o}));
  toast('Enregistrement…');
}

/* ---------- groupes ---------- */
function renderGroups(){
  var h='<div class="phead"><h2>'+esc(L('groups'))+'</h2><span class="sub">'+P.groups.length+' groupes · accès par rang et par métier</span><div class="spacer"></div><button class="btn dark sm" data-act="newgroup"><svg><use href="#i-plus"/></svg>'+esc(L('createGroup'))+'</button></div><div class="rows">';
  if(!P.groups.length)h+='<div class="empty">Aucun groupe. Crée-en un pour y ranger des véhicules.</div>';
  P.groups.forEach(function(g){var nv=P.vehicles.filter(function(v){return v.groupId==g.id;}).length;
    h+='<div class="row" style="grid-template-columns:1.2fr 1fr 1fr .6fr auto" data-editgrp="'+g.id+'"><div><div class="name">'+esc(g.name)+'</div><div class="cell" style="color:var(--muted)">#'+g.id+'</div></div>'
      +'<div class="cell"><small>Rangs</small>'+esc(g.ranks.indexOf('*')>=0?'Tous':(g.ranks.join(', ')||'Aucun'))+'</div><div class="cell"><small>Métiers</small>'+esc(g.jobs.indexOf('*')>=0?'Tous':(g.jobs.join(', ')||'Aucun'))+'</div><div class="cell"><small>Véhicules</small>'+nv+'</div>'
      +'<div class="acts"><button class="ib" data-editgrp="'+g.id+'"><svg><use href="#i-edit"/></svg></button><button class="ib del" data-delgrp="'+g.id+'"><svg><use href="#i-del"/></svg></button></div></div>';});
  $('#panel').innerHTML=h+'</div>';
}
function checkList(items,sel,key){var h='<div class="chk">';items.forEach(function(it){var on=sel.indexOf(it)>=0;h+='<div class="ck'+(on?' on':'')+'" data-'+key+'="'+esc(it)+'"><i><svg><use href="#i-check"/></svg></i>'+esc(it)+'</div>';});return h+'</div>';}
function renderGroupForm(){
  var g=st.gform;
  var h='<div class="phead"><button class="back" data-nav="groups"><svg><use href="#i-back"/></svg>Liste</button><h2>'+(g.id?'Modifier · '+esc(g.name):esc(L('createGroup')))+'</h2></div><div class="form">'
    +'<div class="fs"><h3>Groupe</h3><div class="f"><label>'+esc(L('enterGroupName'))+' <b>*</b></label><input type="text" data-g="name" value="'+esc(g.name)+'"></div></div>'
    +'<div class="fs"><h3>'+esc(L('rankAccess'))+'<small>aucun coché = personne · « * » = tous</small></h3>'+checkList(['*'].concat(P.ranks||[]),g.ranks,'rank')+'</div>'
    +'<div class="fs"><h3>'+esc(L('jobAccess'))+'<small>aucun coché = personne · « * » = tous</small></h3>'+checkList(['*'].concat(P.jobs||[]),g.jobs,'job')+'</div></div>'
    +'<div class="ffoot">'+(g.id?'<button class="btn danger" data-delgrp="'+g.id+'">Supprimer</button>':'')+'<div class="spacer"></div><button class="btn ghost" data-nav="groups">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="savegroup"><svg><use href="#i-save"/></svg>Enregistrer le groupe</button></div>';
  $('#panel').innerHTML=h;
}

/* ---------- paramètres ---------- */
function sVal(k){return (k in st.sdraft)?st.sdraft[k]:P.settings[k];}
function sChanged(){var c={};for(var k in st.sdraft){if(JSON.stringify(st.sdraft[k])!==JSON.stringify(P.settings[k]))c[k]=st.sdraft[k];}return c;}
function renderSettings(){
  var nc=Object.keys(sChanged()).length;
  var h='<div class="phead"><h2>Paramètres</h2><span class="sub">'+esc(L('configureAddon'))+'</span><div class="spacer"></div><span class="sub">'+(nc?nc+' modification'+(nc>1?'s':'')+' non enregistrée'+(nc>1?'s':''):'Aucune modification')+'</span></div><div class="form">';
  P.schema.forEach(function(sec){
    h+='<div class="fs'+(st.closed[sec.id]?' closed':'')+'"><h3 data-sec="'+sec.id+'">'+esc(sec.title)+'</h3>';
    if(sec.buttons){sec.buttons.forEach(function(b){h+='<div class="line"><div class="t">'+esc(b.l)+'</div><div class="r"><button class="btn ghost sm" data-cmd="'+esc(b.cmd)+'">'+esc(L('import'))+'</button></div></div>';});}
    (sec.items||[]).forEach(function(it){var v=sVal(it.k),k=it.k,id='data-s="'+k+'"';
      if(it.t==='bool')h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><div class="tg'+(v?' on':'')+'" '+id+'></div></div></div>';
      else if(it.t==='number')h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><input class="num" type="number" step="any" '+id+' value="'+esc(v==null?'':v)+'"></div></div>';
      else if(it.t==='text')h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><input class="txt" type="text" '+id+' value="'+esc(v==null?'':v)+'"></div></div>';
      else if(it.t==='select'){h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><select '+id+'>';(it.opts||[]).forEach(function(o){h+='<option value="'+esc(o)+'"'+(String(v)===String(o)?' selected':'')+'>'+esc(o)+'</option>';});h+='</select></div></div>';}
      else if(it.t==='key'){var nm=(st.capture===k)?'Appuie sur une touche… (Échap = annuler)':((k in st.sdraft)?(st.knames&&st.knames[k])||('code '+v):(P.keyNames&&P.keyNames[k])||('code '+v));h+='<div class="line"><div class="t">'+esc(it.l)+'<small>'+k+'</small></div><div class="r"><span class="kbd'+(st.capture===k?' cap':'')+'">'+esc(nm)+'</span><button class="btn ghost sm" data-key="'+k+'">Modifier</button></div></div>';}
      else if(it.t==='maxvehicles'){var t=v||{};h+='<div class="line" style="display:block"><div class="t">'+esc(it.l)+'<small>'+k+' — véhicules sortis simultanément, par rang (défaut 1)</small></div><div class="chk" style="margin-top:.6rem">';(it.ranks||[]).forEach(function(r){h+='<div class="line" style="min-height:2.4rem;padding:.3rem .6rem"><div class="t" style="font-weight:500">'+esc(r)+'</div><div class="r"><input class="num" type="number" min="0" step="1" data-mv="'+esc(r)+'" value="'+esc(t[r]!=null?t[r]:1)+'"></div></div>';});h+='</div></div>';}
    });
    h+='</div>';
  });
  h+='</div><div class="ffoot"><button class="btn ghost" data-act="playersfromsettings"><svg><use href="#i-users"/></svg>'+esc(L('adminMenuPlayer'))+'</button><div class="spacer"></div><button class="btn ghost" data-act="resetsettings">Annuler les modifications</button><button class="btn primary'+(nc?'':' disabled')+'" data-act="savesettings"><svg><use href="#i-save"/></svg>'+esc(L('validateSaveSettings'))+'</button></div>';
  $('#panel').innerHTML=h;
}
function updHead(){var el=document.querySelector('.phead .sub:last-child');var nc=Object.keys(sChanged()).length;if(el&&st.view==='settings')el.textContent=nc?nc+' modification'+(nc>1?'s':'')+' non enregistrée'+(nc>1?'s':''):'Aucune modification';var b=document.querySelector('[data-act="savesettings"]');if(b)b.className='btn primary'+(nc?'':' disabled');}

/* ---------- joueurs ---------- */
function renderPlayers(){
  var h='<div class="phead"><h2>'+esc(L('adminMenuPlayer'))+'</h2><span class="sub">Donner ou retirer des véhicules</span><div class="spacer"></div><button class="btn ghost sm" data-act="refreshplayers"><svg><use href="#i-refresh"/></svg>'+esc(L('refreshList'))+'</button></div><div class="form"><div class="two">'
    +'<div class="fs"><h3>'+esc(L('connectedPlayers'))+'<small>'+P.players.length+'</small></h3><div class="rows" style="margin:0 -1.1rem">';
  if(!P.players.length)h+='<div class="empty">Personne en ligne.</div>';
  P.players.forEach(function(p){h+='<div class="row" style="grid-template-columns:2.2rem 1fr auto;padding:.5rem 1.1rem;cursor:pointer" data-player="'+esc(p.sid)+'"><div class="ib" style="border:0;background:#f3f3f6"><svg><use href="#i-user"/></svg></div><div><div class="name">'+esc(p.name)+'</div><div class="cell" style="color:var(--muted)">'+esc(p.sid)+' · '+esc(p.group||'')+'</div></div><div class="acts"><button class="ib" data-player="'+esc(p.sid)+'"><svg><use href="#i-edit"/></svg></button></div></div>';});
  h+='</div></div><div class="fs"><h3>'+esc(L('searchDisconnected'))+'</h3><div class="f"><label>'+esc(L('searchSteamId2'))+'</label><input type="text" id="psearch" placeholder="STEAM_0:… ou 7656119…"></div><button class="btn dark" data-act="searchplayer"><svg><use href="#i-search"/></svg>'+esc(L('searchPlayer'))+'</button><div class="note">Fonctionne aussi pour un joueur déconnecté (SteamID ou SteamID64).</div></div></div></div>';
  $('#panel').innerHTML=h;
}
function renderPlayer(){
  var p=st.pdata; if(!p){show('players');return;}
  var owned=p.owned||[];
  var h='<div class="phead"><button class="back" data-nav="players"><svg><use href="#i-back"/></svg>Joueurs</button><h2>'+esc(p.name||'Joueur')+'</h2><span class="sub">'+esc(p.sid)+' · '+owned.length+' véhicule'+(owned.length>1?'s':'')+' possédé'+(owned.length>1?'s':'')+'</span></div><div class="form"><div class="fs"><h3>'+esc(L('allVehicles'))+'<small>coché = possédé</small></h3><div class="chk">';
  var list=P.vehicles.slice().sort(function(a,b){return String(a.name).localeCompare(String(b.name));});
  list.forEach(function(v){var on=(v.id in st.pchanges)?st.pchanges[v.id]:owned.indexOf(v.id)>=0;h+='<div class="ck'+(on?' on':'')+'" data-pv="'+v.id+'"><i><svg><use href="#i-check"/></svg></i>'+esc(v.name)+' <span style="color:var(--muted);margin-left:.3rem">· '+esc(groupName(v.groupId))+'</span></div>';});
  h+='</div></div></div><div class="ffoot"><div class="spacer"></div><button class="btn ghost" data-nav="players">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="saveplayer"><svg><use href="#i-save"/></svg>'+esc(L('savePlayerInfo'))+'</button></div>';
  $('#panel').innerHTML=h;
}

/* ---------- PNJ ---------- */
function renderNPC(){
  var n=st.npc; if(!n){show('vehicles');return;}
  var dealer=n.class!=='rcd_reseller';
  var h='<div class="phead"><h2>'+esc(dealer?L('dealerConfiguration'):L('resellerConfigTitle'))+'</h2><span class="sub">PNJ #'+n.id+' · '+esc(n.class)+'</span></div><div class="form">'
    +'<div class="fs"><h3>PNJ</h3><div class="g2"><div class="f"><label>'+esc(L('enterDealerName'))+'</label><input type="text" data-n="name" value="'+esc(n.name)+'"></div><div class="f"><label>Modèle</label><input type="text" data-n="model" value="'+esc(n.model)+'" placeholder="models/breen.mdl"></div></div></div>';
  if(dealer){
    h+='<div class="fs"><h3>Mode</h3><div class="g2"><div class="line"><div class="t">'+esc(L('disableGarage'))+'<small>le PNJ ne sort/range pas les véhicules</small></div><div class="r"><div class="tg'+(n.disableGarage?' on':'')+'" data-n="disableGarage"></div></div></div><div class="line"><div class="t">'+esc(L('disableShop'))+'<small>le PNJ ne vend pas</small></div><div class="r"><div class="tg'+(n.disableShop?' on':'')+'" data-n="disableShop"></div></div></div></div></div>';
    h+='<div class="fs"><h3>'+esc(L('groupsConfig'))+'<small>groupes de véhicules proposés par ce PNJ</small></h3><div class="chk">';
    P.groups.forEach(function(g){var on=!!n.groups[String(g.id)];h+='<div class="ck'+(on?' on':'')+'" data-ng="'+g.id+'"><i><svg><use href="#i-check"/></svg></i>'+esc(g.name)+'</div>';});
    h+='</div></div><div class="fs"><h3>Plateformes de spawn<small>'+n.plateforms+' configurée'+(n.plateforms>1?'s':'')+'</small></h3><div class="g2"><button class="btn dark" data-act="npcplat"><svg><use href="#i-pin"/></svg>'+esc(L('newPlateforms'))+'</button><button class="btn danger" data-act="npcclearplat">'+esc(L('deletePlateforms'))+' ('+n.plateforms+')</button></div><div class="note">« Nouvelle plateforme » ferme ce menu et te donne le toolgun en mode placement.</div></div>';
  }
  h+='</div><div class="ffoot"><button class="btn danger" data-act="npcdelete">'+esc(L('deleteNPC'))+'</button><div class="spacer"></div><button class="btn ghost" id="btn-close2">'+esc(L('cancel'))+'</button><button class="btn primary" data-act="npcsave"><svg><use href="#i-save"/></svg>'+esc(L('saveInformations'))+'</button></div>';
  $('#panel').innerHTML=h;
}

/* ---------- modale ---------- */
function modal(o){st.modal=true;st.onOk=o.onOk||null;$('#modal').innerHTML='<div class="box"><h3>'+o.title+'</h3><p>'+o.text+'</p><div class="mbtn"><button class="btn ghost" data-m="cancel">Annuler</button><button class="btn '+(o.cls||'dark')+'" data-m="ok">'+o.ok+'</button></div></div>';$('#modal').className='show';syncStage();}
function closeModal(){st.modal=false;st.onOk=null;$('#modal').className='';setTimeout(syncStage,30);}

/* ---------- événements ---------- */
document.addEventListener('click',function(e){
  var t=e.target.closest('[data-m],[data-nav],[data-act],[data-edit],[data-delveh],[data-editgrp],[data-delgrp],[data-o],[data-s],[data-col],[data-sec],[data-rank],[data-job],[data-key],[data-cmd],[data-player],[data-pv],[data-n],[data-ng],[data-cls],#btn-close,#btn-close2');
  var pk=$('#clslist'); if(pk&&!(e.target.closest('.picker')))pk.style.display='none';
  if(!t)return; var ds=t.dataset;
  if(ds.m){snd();var f=st.onOk;closeModal();if(ds.m==='ok'&&f)f();return;}
  if(st.modal)return;
  if(t.id==='btn-close'||t.id==='btn-close2'){snd();G('Close');return;}
  if(ds.nav){snd();if(ds.nav==='vehicles')st.form=null;if(ds.nav==='players')st.pchanges={};show(ds.nav);return;}
  if(ds.sec){var fs=t.closest('.fs');if(fs&&ds.sec!=='view'&&ds.sec!=='core'){fs.classList.toggle('closed');st.closed[ds.sec]=fs.classList.contains('closed');}return;}
  if(ds.edit){snd();var v=vehById(ds.edit);if(!v)return;st.form=newForm(v);st.modelInfo=null;show('vehicle');return;}
  if(ds.delveh){snd();var dv=vehById(ds.delveh);modal({title:'Supprimer ce véhicule ?',text:'<b>'+esc(dv?dv.name:'#'+ds.delveh)+'</b> sera retiré du concessionnaire et des garages des joueurs qui le possèdent.',ok:'Supprimer',cls:'danger',onOk:function(){G('DeleteVehicle',+ds.delveh);st.form=null;show('vehicles');}});return;}
  if(ds.editgrp){snd();var g=grpById(ds.editgrp);if(!g)return;st.gform={id:g.id,name:g.name,ranks:g.ranks.slice(),jobs:g.jobs.slice()};show('group');return;}
  if(ds.delgrp){snd();var dg=grpById(ds.delgrp);modal({title:'Supprimer ce groupe ?',text:'<b>'+esc(dg?dg.name:'#'+ds.delgrp)+'</b> — les véhicules de ce groupe ne seront plus accessibles tant qu\'ils ne sont pas réaffectés.',ok:'Supprimer',cls:'danger',onOk:function(){G('DeleteGroup',+ds.delgrp);show('groups');}});return;}
  if(ds.act){snd();
    if(ds.act==='newvehicle'){st.form=newForm(null);st.modelInfo=null;show('vehicle');}
    else if(ds.act==='savevehicle')saveVehicle();
    else if(ds.act==='newgroup'){st.gform={id:null,name:'',ranks:['*'],jobs:['*']};show('group');}
    else if(ds.act==='savegroup'){var gf=st.gform;if(!gf.name.trim()){toast('Nom obligatoire');return;}G('SaveGroup',JSON.stringify({id:gf.id,name:gf.name.trim(),ranks:gf.ranks,jobs:gf.jobs}));toast('Enregistrement…');}
    else if(ds.act==='savesettings'){var ch=sChanged();if(!Object.keys(ch).length)return;G('SaveSettings',JSON.stringify(ch));st.sdraft={};toast('Paramètres envoyés');}
    else if(ds.act==='resetsettings'){st.sdraft={};renderSettings();}
    else if(ds.act==='playersfromsettings'){show('players');}
    else if(ds.act==='refreshplayers'){G('RefreshPlayers');}
    else if(ds.act==='searchplayer'){var q=($('#psearch').value||'').trim();if(!q){toast('Entre un SteamID');return;}G('SearchPlayer',q);toast('Recherche…');}
    else if(ds.act==='saveplayer'){G('SavePlayerVehicles',st.pdata.sid,JSON.stringify(st.pchanges));toast('Enregistrement…');}
    else if(ds.act==='npcsave'){G('NPCSave',JSON.stringify(st.npc));}
    else if(ds.act==='npcdelete'){modal({title:'Supprimer ce PNJ ?',text:'Le PNJ #'+st.npc.id+' sera supprimé définitivement.',ok:'Supprimer',cls:'danger',onOk:function(){G('NPCDelete',st.npc.id,st.npc.class);}});}
    else if(ds.act==='npcplat'){G('NPCNewPlateform',st.npc.id);}
    else if(ds.act==='npcclearplat'){modal({title:'Supprimer toutes les plateformes ?',text:'Les '+st.npc.plateforms+' plateformes de spawn de ce PNJ seront effacées.',ok:'Supprimer',cls:'danger',onOk:function(){G('NPCClearPlateforms',st.npc.id);}});}
    return;}
  if(ds.o!=null&&t.classList.contains('tg')){snd();st.form.options[ds.o]=!t.classList.contains('on');t.classList.toggle('on');return;}
  if(ds.s!=null&&t.classList.contains('tg')){snd();st.sdraft[ds.s]=!t.classList.contains('on');t.classList.toggle('on');updHead();return;}
  if(ds.n!=null&&t.classList.contains('tg')){snd();st.npc[ds.n]=!t.classList.contains('on');t.classList.toggle('on');return;}
  if(ds.col){snd();var c=hex2rgb(ds.hex);st.form.options[ds.col]=c;var line=t.closest('.line');line.querySelector('.cprev').style.background=ds.hex;line.querySelector('.hexin').value=ds.hex;var sws=line.querySelectorAll('.sw');for(var i=0;i<sws.length;i++)sws[i].classList.toggle('on',sws[i].dataset.hex===ds.hex);if(ds.col==='defaultColor')pushPreview();return;}
  if(ds.rank!=null){snd();var arr=st.gform.ranks,ix=arr.indexOf(ds.rank);if(ix>=0)arr.splice(ix,1);else arr.push(ds.rank);t.classList.toggle('on');return;}
  if(ds.job!=null){snd();var arj=st.gform.jobs,ij=arj.indexOf(ds.job);if(ij>=0)arj.splice(ij,1);else arj.push(ds.job);t.classList.toggle('on');return;}
  if(ds.ng!=null){snd();st.npc.groups[ds.ng]=!st.npc.groups[ds.ng];t.classList.toggle('on');return;}
  if(ds.pv!=null){snd();var id=+ds.pv,cur=t.classList.contains('on');st.pchanges[id]=!cur;t.classList.toggle('on');return;}
  if(ds.key){snd();st.capture=ds.key;G('CaptureKey',ds.key);renderSettings();return;}
  if(ds.cmd){snd();G('RunCommand',ds.cmd);toast('Import lancé : '+ds.cmd);return;}
  if(ds.player){snd();G('SearchPlayer',ds.player);toast('Chargement…');return;}
  if(ds.cls){snd();st.form.class=ds.cls;st.modelInfo=null;var cl=classById(ds.cls);if(cl&&!st.form.name.trim())st.form.name=cl.n;renderVehicleForm();return;}
});
document.addEventListener('input',function(e){
  var t=e.target,ds=t.dataset||{};
  if(t.id==='clsq'){renderClassList(t.value);return;}
  if(t.id==='vq'){st.q=t.value;var list=$('#panel .rows');renderVehicles();var q=$('#vq');if(q){q.focus();q.setSelectionRange(q.value.length,q.value.length);}return;}
  if(ds.core!=null){st.form[ds.core]=(ds.core==='price'||ds.core==='groupId')?+t.value:t.value;return;}
  if(ds.o!=null){var v=t.value;if(t.type==='number')v=(v===''?'':+v);st.form.options[ds.o]=v;if(ds.o==='skin')pushPreview();return;}
  if(ds.bg!=null){st.form.options.defaultBodygroups=st.form.options.defaultBodygroups||{};st.form.options.defaultBodygroups[String(ds.bg)]=+t.value;pushPreview();return;}
  if(ds.hexIn!=null){var c=hex2rgb(t.value);if(c){st.form.options[ds.hexIn]=c;var line=t.closest('.line');line.querySelector('.cprev').style.background=rgb2hex(c);if(ds.hexIn==='defaultColor')pushPreview();}return;}
  if(ds.ang!=null){st.form.options.angle=st.form.options.angle||{p:0,y:0,r:0};st.form.options.angle[ds.ang]=+t.value;t.parentNode.querySelector('b').textContent=t.value;pushPreview();return;}
  if(ds.scale!=null){st.form.options.scale=+t.value;t.parentNode.querySelector('b').textContent=t.value;pushPreview();return;}
  if(ds.s!=null){var sv=t.value;if(t.type==='number')sv=(sv===''?'':+sv);st.sdraft[ds.s]=sv;updHead();return;}
  if(ds.mv!=null){var cur=copy(sVal('maxPlayerVehicles')||{});cur[ds.mv]=+t.value||0;st.sdraft.maxPlayerVehicles=cur;updHead();return;}
  if(ds.n!=null){st.npc[ds.n]=t.value;return;}
  if(ds.g!=null){st.gform[ds.g]=t.value;return;}
});
document.addEventListener('change',function(e){
  var t=e.target,ds=t.dataset||{};
  if(t.tagName==='SELECT'){
    if(ds.core!=null){st.form[ds.core]=(ds.core==='groupId')?+t.value:t.value;}
    else if(ds.o!=null){var v=t.value;if(ds.o==='skin'||ds.o==='defaultNitro')v=+v;st.form.options[ds.o]=v;if(ds.o==='skin')pushPreview();}
    else if(ds.bg!=null){st.form.options.defaultBodygroups=st.form.options.defaultBodygroups||{};st.form.options.defaultBodygroups[String(ds.bg)]=+t.value;pushPreview();}
    else if(ds.s!=null){st.sdraft[ds.s]=t.value;updHead();}
  }
});
document.addEventListener('focusin',function(e){if(e.target.id==='clsq')renderClassList(e.target.value);});
document.addEventListener('keydown',function(e){
  if(e.key==='Escape'||e.keyCode===27){
    if(st.capture)return;
    if(st.modal){closeModal();return;}
    var pk=$('#clslist');if(pk&&pk.style.display!=='none'){pk.style.display='none';return;}
    if(st.view==='vehicle'){st.form=null;show('vehicles');return;}
    if(st.view==='group'){show('groups');return;}
    if(st.view==='player'){st.pchanges={};show('players');return;}
    G('Close');
  }
});

/* ---------- init + appels Lua -> JS ---------- */
function applyExtra(view,extra){
  extra=extra||{};
  if(view==='vehicle'){var v=extra.id?vehById(extra.id):null;st.form=newForm(v);st.modelInfo=null;}
  if(view==='group'){var g=extra.id?grpById(extra.id):null;st.gform=g?{id:g.id,name:g.name,ranks:g.ranks.slice(),jobs:g.jobs.slice()}:{id:null,name:'',ranks:['*'],jobs:['*']};}
  if(view==='player'&&extra.player){st.pdata=extra.player;st.pchanges={};}
  if(view==='npc'&&extra.npc){st.npc=extra.npc;}
}
(function init(){
  var lg=$('#tb-logo'); if(P.logo){lg.src=P.logo;lg.onerror=function(){lg.style.display='none';};}else lg.style.display='none';
  $('#tb-name').textContent=(P.player||{}).name||''; $('#tb-group').textContent=(P.player||{}).group||'';
  var view=P.view||'vehicles'; applyExtra(view,P.extra); show(view);
})();
window.RCD_AdminData=function(d){
  d=d||{}; if(d.vehicles)P.vehicles=d.vehicles; if(d.groups)P.groups=d.groups; if(d.players)P.players=d.players;
  if(d.settings){var changed=JSON.stringify(d.settings)!==JSON.stringify(P.settings);P.settings=d.settings;P.keyNames=d.keyNames||P.keyNames;if(changed)st.sdraft={};}
  if(d.view){applyExtra(d.view,d.extra);show(d.view);return;}
  renderNav();
  if(st.view==='vehicles'||st.view==='groups'||st.view==='players'||st.view==='settings')show(st.view);
};
window.RCD_AdminModelInfo=function(info){if(st.view!=='vehicle'||!st.form||info.class!==st.form.class)return;st.modelInfo=info;renderVehicleForm();};
window.RCD_AdminKey=function(k){st.capture=null;if(!k.cancel){st.sdraft[k.key]=k.code;st.knames=st.knames||{};st.knames[k.key]=k.name;}if(st.view==='settings')renderSettings();};
window.RCD_Close=function(){document.body.className='closing';};
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

