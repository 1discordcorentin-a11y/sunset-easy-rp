-- oink.industries
-- lua source: addons/sunseteasy_iphone/lua/sunseteasy_iphone/cl_html_style.lua
--[[
    SunsetEasyRP - iPhone
    Interface DHTML (HTML/CSS/JS en long-string), style iPhone recent : Dynamic
    Island, coins tres arrondis, effets verre.

    L'interface est decoupee en TROIS fichiers, parce que GMod refuse d'envoyer
    aux clients un .lua de plus de 64 Ko compresse (elle en faisait 80) :
      cl_html_style.lua  <head>, CSS et squelette HTML     (HTMLParts[1])
      cl_html_core.lua   JS : mecanique du telephone       (HTMLParts[2])
      cl_html_apps.lua   JS : apps recentes, puis recollage (HTMLParts[3])
    Les trois morceaux sont concatenes a la fin de cl_html_apps.lua dans
    SunsetPhone.HTML. Une coupe est un simple saut de ligne : le contenu ne
    change pas, seul le fichier ou l'on edite change.

    Pont JS -> Lua : objet global "gmod" (AddFunction dans cl_phone.lua)
    Pont Lua -> JS : window.SP.<fonction>(table)  (SunsetPhone:Push)

    __ASSETS__ est remplace par asset://garrysmod/materials/sunseteasy_iphone/
    (icones dans apps/, fonds dans wallpapers/ du pack content).

    Ouvert dans un navigateur normal (sans "gmod"), la page recollee charge des
    donnees de demonstration : pratique pour retoucher le design.
]]--

SunsetPhone = SunsetPhone or {}
SunsetPhone.HTMLParts = {}

SunsetPhone.HTMLParts[1] = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{--blue:#0a84ff;--green:#30d158;--red:#ff453a;--orange:#ff9f0a;--yellow:#ffd60a;--grey:#8e8e93;--grey2:#636366;--card:#1c1c1e;--card2:#2c2c2e;--sep:rgba(255,255,255,.09);--glass:rgba(255,255,255,.16);--gstroke:rgba(255,255,255,.18)}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none;-webkit-tap-highlight-color:transparent}
html{font-size:calc(100vw / 24.4)}
body{width:100vw;height:100vh;overflow:hidden;background:transparent;font-family:'Inter','SF Pro Text','Segoe UI',system-ui,sans-serif;color:#fff}
input,textarea{font-family:inherit;color:inherit;-webkit-user-select:text;user-select:text}
button{font-family:inherit;border:0;background:none;color:inherit;cursor:pointer}
svg{flex-shrink:0;width:1.1rem;height:1.1rem}
::-webkit-scrollbar{width:0;height:0}

/* ---------- Chassis ---------- */
#phone{position:absolute;left:.35rem;top:0;right:.35rem;bottom:0;border-radius:3.6rem;background:linear-gradient(160deg,#3b3b40,#151517);padding:.55rem;box-shadow:inset 0 0 0 .12rem rgba(255,255,255,.10)}
#power{position:absolute;right:-.3rem;top:11.5rem;width:.3rem;height:5.4rem;border-radius:0 .22rem .22rem 0;background:#2b2b2f;cursor:pointer}
.vol{position:absolute;left:-.3rem;width:.3rem;height:3rem;border-radius:.22rem 0 0 .22rem;background:#2b2b2f}
#screen{position:relative;width:100%;height:100%;border-radius:3.05rem;overflow:hidden;background:#000}
#wall{position:absolute;left:0;top:0;right:0;bottom:0;background:#0b0c1c center/cover no-repeat;transition:transform .45s ease,filter .45s ease}
body.inapp #wall{transform:scale(1.08);filter:blur(4px)}
body.hblur:not(.locked):not(.inapp) #wall{transform:scale(1.04);filter:blur(3px) brightness(.82)}

/* ---------- Dynamic Island + barre d'etat ---------- */
#island{position:absolute;left:50%;top:.72rem;transform:translateX(-50%);height:2.2rem;min-width:6.4rem;border-radius:1.5rem;background:#000;z-index:70;display:flex;align-items:center;gap:.55rem;padding:0 .8rem;transition:all .38s cubic-bezier(.3,1.25,.4,1);overflow:hidden;white-space:nowrap;font-size:.8rem;font-weight:600;box-shadow:0 0 0 .05rem rgba(255,255,255,.06)}
#island .cam{position:absolute;right:.7rem;top:50%;transform:translateY(-50%);width:.85rem;height:.85rem;border-radius:50%;background:radial-gradient(circle at 40% 40%,#2c3a5e,#080a12 70%)}
#island .ic{width:0;height:1.75rem;border-radius:.5rem;opacity:0;overflow:hidden;transition:opacity .2s ease .15s,width .3s ease;flex-shrink:0}
#island .txt{opacity:0;max-width:0;transition:opacity .2s ease .15s,max-width .3s ease;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:.76rem}
#island .txt b{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#island.big .ic{width:1.9rem;height:1.9rem}
#island:not(.big){gap:0;padding:0 .6rem}
#island .txt b{display:block;font-size:.72rem;opacity:.7;font-weight:600}
#island.big{min-width:10.4rem;max-width:13.2rem;height:3.6rem;top:.62rem;padding:0 .65rem}
#island.big .ic,#island.big .txt{opacity:1}
#island.big .txt{max-width:9.6rem}
#island.big .cam{display:none}
#island .call{width:.55rem;height:.55rem;border-radius:50%;background:var(--green);margin-left:.2rem;animation:pulse 1.1s ease-in-out infinite}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:.35}}
#status{position:absolute;left:0;right:0;top:0;height:3.4rem;display:flex;align-items:center;justify-content:space-between;padding:.15rem 1.9rem 0 2.1rem;z-index:60;font-size:1.02rem;font-weight:600}
#status .r{display:flex;align-items:center;gap:.42rem}
#status .l{cursor:default;padding:.3rem .5rem;margin-left:-.5rem;border-radius:.6rem;-webkit-user-select:none;user-select:none}
.sig{display:flex;align-items:flex-end;gap:.12rem;height:.82rem}.sig i{width:.21rem;background:#fff;border-radius:.06rem}
#status .net{font-size:.78rem;font-weight:700}
.bat{width:1.7rem;height:.86rem;border:.12rem solid rgba(255,255,255,.55);border-radius:.3rem;position:relative;padding:.09rem}.bat i{display:block;height:100%;background:#fff;border-radius:.12rem}
.bat:after{content:'';position:absolute;right:-.3rem;top:.2rem;width:.14rem;height:.32rem;background:rgba(255,255,255,.55);border-radius:0 .1rem .1rem 0}
#hbar{position:absolute;left:50%;bottom:0;transform:translateX(-50%);width:12rem;height:1.7rem;z-index:65;cursor:pointer}
#hbar:after{content:'';position:absolute;left:50%;bottom:.55rem;transform:translateX(-50%);width:8.6rem;height:.34rem;border-radius:.2rem;background:#fff;opacity:.9}
body.locked #hbar{display:none}

/* ---------- Ecran verrouille ---------- */
#lock{position:absolute;left:0;top:0;right:0;bottom:0;z-index:30;display:flex;flex-direction:column;align-items:center;padding-top:5.3rem;cursor:pointer;transition:opacity .35s ease,transform .35s ease}
#lock.hide{opacity:0;transform:translateY(-5%) scale(1.03);pointer-events:none}
#lock .date{font-size:1.15rem;font-weight:600;text-shadow:0 .1rem .6rem rgba(0,0,0,.35)}
#lock .time{font-size:6.2rem;font-weight:700;letter-spacing:-.035em;line-height:1;margin-top:.25rem;text-shadow:0 .2rem 1.2rem rgba(0,0,0,.35)}
#lock .notifs{width:100%;padding:1.5rem .9rem 0;display:flex;flex-direction:column;gap:.5rem;max-height:24rem;overflow:hidden}
.notif{display:flex;gap:.7rem;align-items:center;padding:.7rem .8rem;border-radius:1.25rem;background:var(--glass);backdrop-filter:blur(26px) saturate(170%);-webkit-backdrop-filter:blur(26px) saturate(170%);border:1px solid var(--gstroke);box-shadow:0 .4rem 1.2rem rgba(0,0,0,.18);animation:pop .3s ease}
@keyframes pop{from{opacity:0;transform:translateY(-.6rem) scale(.96)}to{opacity:1;transform:none}}
.notif img{width:2.3rem;height:2.3rem;border-radius:.62rem;flex-shrink:0}
.notif .t{flex:1;min-width:0}.notif b{display:block;font-size:.86rem;font-weight:700}
.notif span{display:block;font-size:.82rem;opacity:.92;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.notif em{font-style:normal;font-size:.7rem;opacity:.7;align-self:flex-start;margin-top:.1rem}
#lock .bottom{margin-top:auto;width:100%;display:flex;justify-content:space-between;padding:0 2.9rem 2.9rem}
.circ{cursor:pointer;transition:background .15s ease}
.circ:active{background:rgba(255,255,255,.32)}
.circ{width:3.3rem;height:3.3rem;border-radius:50%;background:var(--glass);backdrop-filter:blur(20px);-webkit-backdrop-filter:blur(20px);border:1px solid rgba(255,255,255,.14);display:flex;align-items:center;justify-content:center}
.circ svg{width:1.4rem;height:1.4rem;fill:#fff}
#lock .hint{position:absolute;bottom:1.35rem;left:0;right:0;text-align:center;font-size:.76rem;font-weight:600;opacity:.8;animation:breathe 2.4s ease-in-out infinite}
@keyframes breathe{0%,100%{opacity:.45}50%{opacity:.95}}
/* SUNSET PERF 24/09/2026 : telephone range : toutes les animations en pause (Chromium ne redessine plus en continu) */
body.spsleep *{animation-play-state:paused!important}

/* ---------- Accueil ---------- */
#home{position:absolute;left:0;top:0;right:0;bottom:0;z-index:20;padding:5.4rem 1.1rem 0;opacity:0;transform:scale(1.12);transition:opacity .3s ease,transform .3s ease;pointer-events:none}
#home.show{opacity:1;transform:none;pointer-events:auto}
.grid{display:grid;grid-template-columns:repeat(4,1fr);gap:1.35rem .5rem}
.app{display:flex;flex-direction:column;align-items:center;gap:.4rem;cursor:pointer;position:relative;min-width:0}
.app .ic{width:3.75rem;height:3.75rem;border-radius:1.07rem;background:#2c2c2e;overflow:hidden;box-shadow:0 .35rem .9rem rgba(0,0,0,.28);transition:transform .12s ease;position:relative}
.app:active .ic{transform:scale(.9)}
.app .ic img{width:100%;height:100%;display:block}
.app .ic.fb{display:flex;align-items:center;justify-content:center;font-size:1.6rem;font-weight:800;background:linear-gradient(160deg,#6b7280,#374151)}
.app .ic.fb:before{content:attr(data-l)}
.app span{font-size:.7rem;font-weight:500;text-shadow:0 .05rem .45rem rgba(0,0,0,.6);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:100%}
.badge{position:absolute;top:-.4rem;right:-.4rem;min-width:1.35rem;height:1.35rem;padding:0 .38rem;border-radius:.7rem;background:#ff3b30;color:#fff;font-size:.72rem;font-weight:700;display:flex;align-items:center;justify-content:center;box-shadow:0 .1rem .4rem rgba(0,0,0,.35)}
#dots{position:absolute;left:0;right:0;bottom:7.9rem;display:flex;justify-content:center;gap:.42rem}
#dots i{width:.42rem;height:.42rem;border-radius:50%;background:rgba(255,255,255,.4)}#dots i.on{background:#fff}
#dock{position:absolute;left:.85rem;right:.85rem;bottom:1.05rem;height:6.1rem;border-radius:2.3rem;background:var(--glass);backdrop-filter:blur(30px) saturate(180%);-webkit-backdrop-filter:blur(30px) saturate(180%);border:1px solid var(--gstroke);display:flex;align-items:center;justify-content:space-around;padding:0 .7rem}
#dock .app span{display:none}

/* ---------- Apps ---------- */
#app{position:absolute;left:0;top:0;right:0;bottom:0;z-index:25;background:#000;opacity:0;transform:scale(.55);transition:opacity .22s ease,transform .3s cubic-bezier(.2,.9,.3,1.08);pointer-events:none;display:flex;flex-direction:column}
#app.show{opacity:1;transform:none;pointer-events:auto}
#ahead{height:6.1rem;flex-shrink:0;display:flex;align-items:flex-end;padding:0 1rem .65rem;gap:.55rem}
#ahead .back{display:flex;align-items:center;gap:.1rem;color:var(--blue);font-size:1rem;font-weight:500;cursor:pointer;margin-left:-.3rem;min-width:5.6rem;flex-shrink:0}
#ahead .back svg{width:1.2rem;height:1.2rem;fill:none;stroke:var(--blue);stroke-width:2.6;stroke-linecap:round;stroke-linejoin:round}
#ahead h1{font-size:1.2rem;font-weight:700;letter-spacing:-.02em;flex:1;min-width:0;text-align:center;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#ahead .act{color:var(--blue);font-size:1rem;font-weight:600;cursor:pointer;white-space:nowrap;min-width:5.6rem;display:flex;align-items:center;justify-content:flex-end;gap:.3rem;flex-shrink:0}
#ahead .act:empty{visibility:hidden}
#ahead .act svg{width:1.5rem;height:1.5rem;fill:var(--blue)}
#ahead .act:active{opacity:.55}
#ahead .act.red{color:var(--red)}
#abody{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:0 1rem 2.6rem;position:relative}
#app.hastabs #abody{padding-bottom:6.2rem}
.fade{animation:fade .22s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:none}}
.sec{font-size:.72rem;font-weight:600;letter-spacing:.06em;text-transform:uppercase;color:var(--grey);margin:1.1rem .9rem .45rem}
.list{background:var(--card);border-radius:1rem;overflow:hidden}
.row{display:flex;align-items:center;gap:.75rem;padding:.72rem .9rem;min-height:3.1rem;border-bottom:1px solid var(--sep);cursor:pointer;position:relative}
.row:last-child{border-bottom:0}
.row:active{background:var(--card2)}
.row .t{flex:1;min-width:0}.row b{display:block;font-size:.98rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row span{display:block;font-size:.8rem;color:var(--grey);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;margin-top:.08rem}
.chev{width:.85rem;height:.85rem;flex-shrink:0;fill:none;stroke:var(--grey2);stroke-width:2.4;stroke-linecap:round;stroke-linejoin:round}
.row .time{font-size:.78rem;color:var(--grey);white-space:nowrap}
.row .ico{width:2.1rem;height:2.1rem;border-radius:.55rem;display:flex;align-items:center;justify-content:center;flex-shrink:0}
.row .ico svg{width:1.15rem;height:1.15rem;fill:#fff}
.row .ico img{width:100%;height:100%;border-radius:.55rem}
.av{width:2.6rem;height:2.6rem;border-radius:50%;background:linear-gradient(160deg,#8e8e93,#48484a);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:1rem;flex-shrink:0;text-transform:uppercase}
.av.big{width:5.6rem;height:5.6rem;font-size:2.1rem}
.dot{width:.62rem;height:.62rem;border-radius:50%;flex-shrink:0}
.empty{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.6rem;color:var(--grey);text-align:center;padding:3.4rem 1rem;font-size:.9rem;font-weight:500}
.empty svg{width:2.6rem;height:2.6rem;fill:var(--grey2)}
.empty img{width:5rem;height:5rem;border-radius:1.4rem;box-shadow:0 .5rem 1.2rem rgba(0,0,0,.35)}
.empty h2{color:#fff;font-size:1.25rem;font-weight:700;margin-top:.4rem}
.search{display:flex;align-items:center;gap:.5rem;background:var(--card);border-radius:.75rem;padding:.55rem .8rem;margin:.2rem 0 .8rem}
.search svg{width:1rem;height:1rem;fill:var(--grey)}
.search input{flex:1;min-width:0;background:none;border:0;outline:0;font-size:.95rem;color:#fff}
.search input::placeholder{color:var(--grey)}
#atabs{position:absolute;left:0;right:0;bottom:0;height:5.5rem;background:rgba(18,18,20,.88);backdrop-filter:blur(22px);-webkit-backdrop-filter:blur(22px);border-top:1px solid rgba(255,255,255,.08);display:none;justify-content:space-around;padding:.55rem .4rem 1.5rem;z-index:5}
#app.hastabs #atabs{display:flex}
.tab{display:flex;flex-direction:column;align-items:center;gap:.28rem;font-size:.64rem;font-weight:500;color:var(--grey);cursor:pointer;min-width:4rem}
.tab.on{color:var(--blue)}.tab svg{width:1.55rem;height:1.55rem;fill:currentColor}
.btn{display:flex;align-items:center;justify-content:center;gap:.5rem;padding:.85rem 1rem;border-radius:.9rem;background:var(--card);font-size:.98rem;font-weight:600;cursor:pointer;width:100%}
.btn.blue{background:var(--blue)}.btn.green{background:var(--green)}.btn.red{color:var(--red)}.btn.grey{color:var(--blue)}
.btn svg{width:1.1rem;height:1.1rem;fill:currentColor}
.btn:active{filter:brightness(1.2)}
.field{display:flex;align-items:center;gap:.7rem;padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.field:last-child{border-bottom:0}
.field label{font-size:.95rem;color:#fff;width:5.2rem;flex-shrink:0}
.field input{flex:1;min-width:0;background:none;border:0;outline:0;font-size:.98rem;color:#fff;text-align:left}
.field input::placeholder{color:var(--grey2)}
.actions{display:flex;gap:.7rem;margin:1rem 0}
.actions .btn{flex:1;flex-direction:column;gap:.35rem;padding:.7rem .4rem;font-size:.7rem;font-weight:600;color:var(--blue)}
.actions .btn svg{width:1.35rem;height:1.35rem}
.actions .btn.red{color:var(--red)}
.hero{display:flex;flex-direction:column;align-items:center;gap:.6rem;padding:.6rem 0 1rem}
.hero h2{font-size:1.5rem;font-weight:700;text-align:center}
.hero p{color:var(--grey);font-size:.9rem}
.note{font-size:.76rem;color:var(--grey);margin:.55rem .9rem 0;line-height:1.35}
.err{color:var(--red);font-size:.8rem;font-weight:600;margin:.5rem .9rem 0;min-height:1rem}

/* Telephone : clavier */
.numdisp{height:4.2rem;display:flex;align-items:center;justify-content:center;font-size:2.15rem;font-weight:400;letter-spacing:.02em;margin:.5rem 0 .3rem;white-space:nowrap;overflow:hidden}
.numdisp.ph{color:var(--grey2);font-size:1.1rem;font-weight:500}
.numname{text-align:center;color:var(--blue);font-size:.9rem;font-weight:600;height:1.2rem;margin-bottom:.6rem}
.pad{display:grid;grid-template-columns:repeat(3,4.7rem);gap:.85rem 1.35rem;justify-content:center}
.key{width:4.7rem;height:4.7rem;border-radius:50%;background:var(--card2);display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:2rem;font-weight:400;line-height:1;cursor:pointer;transition:background .1s ease}
.key small{font-size:.5rem;letter-spacing:.16em;font-weight:700;opacity:.7;margin-top:.15rem;height:.6rem}
.key:active{background:#5a5a5e}
.key.call{background:var(--green)}.key.call svg{width:2rem;height:2rem;fill:#fff}
.key.del{background:none}.key.del svg{width:1.9rem;height:1.9rem;fill:var(--grey)}
.key.blank{background:none;cursor:default}

/* Messages */
.conv{display:flex;flex-direction:column;gap:.28rem;padding:.6rem 0 1rem}
.bub{max-width:76%;padding:.55rem .8rem;border-radius:1.15rem;font-size:.95rem;line-height:1.3;word-wrap:break-word;-webkit-user-select:text;user-select:text}
.bub.me{align-self:flex-end;background:var(--blue);border-bottom-right-radius:.3rem}
.bub.them{align-self:flex-start;background:var(--card2);border-bottom-left-radius:.3rem}
.bub time{display:block;font-size:.62rem;opacity:.6;margin-top:.2rem;text-align:right}
.dayline{align-self:center;font-size:.68rem;color:var(--grey);font-weight:600;margin:.6rem 0 .3rem}
.compose{position:absolute;left:0;right:0;bottom:0;padding:.6rem .8rem 1.5rem;background:rgba(0,0,0,.85);backdrop-filter:blur(20px);-webkit-backdrop-filter:blur(20px);display:flex;align-items:flex-end;gap:.5rem;z-index:5}
#app.hastabs .compose.intabs{bottom:5.5rem;padding-bottom:.6rem}
.compose input{flex:1;min-width:0;background:var(--card);border:1px solid rgba(255,255,255,.12);border-radius:1.2rem;padding:.6rem .9rem;font-size:.95rem;outline:0;color:#fff}
.compose input::placeholder{color:var(--grey2)}
.compose .send{width:2.35rem;height:2.35rem;border-radius:50%;background:var(--blue);display:flex;align-items:center;justify-content:center;flex-shrink:0;cursor:pointer}
.compose .send svg{width:1.1rem;height:1.1rem;fill:#fff}
.compose .send.off{background:var(--card2)}

/* Calculatrice */
#abody.calcfull{padding:0 1rem 1rem;overflow:hidden;display:flex;flex-direction:column}
#abody.calcfull>div{flex:1;min-height:0;display:flex;flex-direction:column}
.calc{display:flex;flex-direction:column;flex:1;min-height:0;justify-content:flex-end}
.cdisp{flex:1;display:flex;align-items:flex-end;justify-content:flex-end;font-size:4.4rem;font-weight:300;padding:0 .6rem .5rem;overflow:hidden;white-space:nowrap;letter-spacing:-.02em}
.cdisp.sm{font-size:2.9rem}
.cgrid{display:grid;grid-template-columns:repeat(4,1fr);gap:.62rem;padding:0 .1rem .4rem}
.ck{height:4.75rem;border-radius:50%;background:#333336;display:flex;align-items:center;justify-content:center;font-size:1.95rem;font-weight:500;cursor:pointer}
.ck:active{filter:brightness(1.35)}
.ck.g{background:#a5a5a5;color:#000}.ck.o{background:var(--orange)}.ck.o.on{background:#fff;color:var(--orange)}
.ck.z{grid-column:span 2;border-radius:3rem;justify-content:flex-start;padding-left:1.85rem}

/* Notes */
.noteed{width:100%;height:100%;min-height:26rem;background:none;border:0;outline:0;resize:none;font-size:1rem;line-height:1.45;color:#fff;padding:.2rem .2rem 2rem}
.noteed::placeholder{color:var(--grey2)}

/* Reglages */
.sw{width:3.1rem;height:1.9rem;border-radius:1rem;background:#39393d;position:relative;flex-shrink:0;transition:background .2s ease}
.sw:after{content:'';position:absolute;top:.15rem;left:.15rem;width:1.6rem;height:1.6rem;border-radius:50%;background:#fff;box-shadow:0 .1rem .4rem rgba(0,0,0,.4);transition:left .2s ease}
.sw.on{background:var(--green)}.sw.on:after{left:1.35rem}
.walls{display:grid;grid-template-columns:repeat(3,1fr);gap:.6rem;padding:.2rem 0 .6rem}
.wall{height:10.4rem;border-radius:.9rem;background:#222 center/cover;cursor:pointer;border:.18rem solid transparent;position:relative}
.wall .ck{position:absolute;right:.4rem;top:.4rem;width:1.3rem;height:1.3rem;border-radius:50%;background:var(--blue);display:none;align-items:center;justify-content:center}
.wall.on .ck{display:flex}
.wall .ck svg{width:.75rem;height:.75rem;fill:#fff}
.wall .tag{position:absolute;left:.4rem;top:.4rem;font-size:.55rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;background:rgba(0,0,0,.55);border-radius:.35rem;padding:.12rem .32rem}
.wall.on{border-color:var(--blue)}
.wall span{position:absolute;left:0;right:0;bottom:.35rem;text-align:center;font-size:.62rem;font-weight:700;text-shadow:0 0 .4rem #000}
.row .val{color:var(--grey);font-size:.9rem;white-space:nowrap}

/* ---------- Photos ---------- */
.pgrid{display:grid;grid-template-columns:repeat(3,1fr);gap:.2rem;margin:0 -.8rem}
.pgrid .ph{position:relative;padding-top:100%;background:#151517;cursor:pointer;overflow:hidden}
.pgrid .ph img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.pgrid .ph.up{background:var(--card2);cursor:default}
.pgrid .ph.up span{position:absolute;left:0;top:50%;width:100%;transform:translateY(-50%);text-align:center;font-size:.64rem;font-weight:700;letter-spacing:.06em;text-transform:uppercase;color:var(--grey);animation:breathe 1.6s ease-in-out infinite}
.pview{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center;background:#000}
.pview img{max-width:100%;max-height:100%;object-fit:contain}
.ptools{position:absolute;left:0;right:0;bottom:0;padding:.9rem 1rem 2.3rem;background:linear-gradient(0deg,rgba(0,0,0,.9),rgba(0,0,0,0));display:flex;justify-content:space-around}
.ptools .btn{background:none;width:auto;flex-direction:column;gap:.3rem;font-size:.66rem;color:var(--blue);padding:.4rem .6rem}
.ptools .btn svg{width:1.4rem;height:1.4rem}
.ptools .btn.red{color:var(--red)}
.bub img.pimg{display:block;max-width:100%;min-width:9rem;min-height:5rem;border-radius:.6rem;background:#111;margin:.1rem 0}

/* ---------- Application X ---------- */
.xhead{display:flex;align-items:center;gap:.7rem;padding:.1rem .2rem .7rem}
.xhead .av{width:2.2rem;height:2.2rem;font-size:.8rem;cursor:pointer}
.xhead .logo{flex:1;display:flex;justify-content:center}
.xhead .logo svg{width:1.5rem;height:1.5rem;fill:#fff}
.xtabs{display:flex;border-bottom:1px solid var(--sep);margin:0 -1rem .2rem}
.xtabs div{flex:1;text-align:center;padding:.75rem 0;font-size:.88rem;font-weight:700;color:var(--grey);cursor:pointer;position:relative}
.xtabs div.on{color:#fff}
.xtabs div.on:after{content:'';position:absolute;left:50%;transform:translateX(-50%);bottom:0;width:3.4rem;height:.2rem;border-radius:.2rem;background:var(--blue)}
.xpost{display:flex;gap:.7rem;padding:.8rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.xpost .av{width:2.6rem;height:2.6rem;font-size:.95rem;flex-shrink:0}
.xpost .body{flex:1;min-width:0}
.xpost .who{display:flex;align-items:baseline;gap:.3rem;font-size:.9rem;min-width:0}
.xpost .who b{font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:8.5rem}
.xpost .who span{color:var(--grey);font-size:.82rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.xpost .who .more{margin-left:auto;color:var(--grey);font-weight:700;padding:0 .2rem}
.xpost .who .more + .more{margin-left:.2rem}
.xpost .who .shield{color:var(--orange)}
.xpost .who .shield svg{width:1rem;height:1rem;fill:currentColor;vertical-align:-.15rem}
.xpost .txt{font-size:.93rem;line-height:1.35;margin-top:.15rem;word-wrap:break-word;-webkit-user-select:text;user-select:text}
.xpost .img{margin-top:.55rem;border-radius:.9rem;overflow:hidden;background:#111;border:1px solid var(--sep)}
.xpost .img img{display:block;width:100%;max-height:16rem;object-fit:cover}
.xacts{display:flex;justify-content:space-between;margin-top:.6rem;padding-right:2rem}
.xacts div{display:flex;align-items:center;gap:.35rem;color:var(--grey);font-size:.78rem;font-weight:600}
.xacts svg{width:1rem;height:1rem;fill:currentColor}
.xacts .on.like{color:#f91880}
.xacts .on.rt{color:#00ba7c}
.xfab{position:absolute;right:1.1rem;bottom:6.6rem;width:3.4rem;height:3.4rem;border-radius:50%;background:var(--blue);display:flex;align-items:center;justify-content:center;box-shadow:0 .5rem 1.2rem rgba(10,132,255,.45);z-index:6;cursor:pointer}
.xfab svg{width:1.4rem;height:1.4rem;fill:#fff}
.xcomp{display:flex;gap:.7rem;padding:.5rem .2rem}
.xcomp .av{width:2.6rem;height:2.6rem;font-size:.95rem;flex-shrink:0}
.xcomp textarea{flex:1;min-height:7rem;background:none;border:0;outline:0;resize:none;font-size:1.05rem;line-height:1.4;color:#fff;font-family:inherit}
.xcomp textarea::placeholder{color:var(--grey2)}
.xbottom{display:flex;align-items:center;gap:.8rem;padding:.7rem .2rem;border-top:1px solid var(--sep)}
.xbottom .pick{display:flex;align-items:center;gap:.4rem;color:var(--blue);font-size:.82rem;font-weight:700;cursor:pointer}
.xbottom .count{margin-left:auto;font-size:.8rem;font-weight:700;color:var(--grey)}
.xbottom .count.bad{color:var(--red)}
.xprev{position:relative;margin:.2rem .2rem .6rem;border-radius:.9rem;overflow:hidden;border:1px solid var(--sep)}
.xprev img{display:block;width:100%;max-height:12rem;object-fit:cover}
.xprev .rm{position:absolute;right:.5rem;top:.5rem;width:1.8rem;height:1.8rem;border-radius:50%;background:rgba(0,0,0,.65);display:flex;align-items:center;justify-content:center;color:#fff;font-weight:700}
.xsetup{display:flex;flex-direction:column;align-items:center;gap:.6rem;padding:1.4rem 0 .6rem}
.xsetup .av{width:6rem;height:6rem;font-size:2.2rem;cursor:pointer;position:relative}
.xsetup h2{font-size:1.3rem;font-weight:800}
.xsetup p{font-size:.85rem;color:var(--grey);text-align:center;padding:0 1rem}
.xtrend{padding:.75rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.xtrend b{display:block;font-size:.95rem;font-weight:700;color:var(--blue)}
.xtrend span{display:block;font-size:.76rem;color:var(--grey);margin-top:.1rem}
.xnotif{display:flex;gap:.7rem;padding:.8rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.xnotif .ic{width:1.6rem;flex-shrink:0;display:flex;justify-content:center;padding-top:.15rem}
.xnotif .ic svg{width:1.3rem;height:1.3rem;fill:currentColor}
.xnotif .av{width:2rem;height:2rem;font-size:.78rem;margin-bottom:.35rem}
.xnotif .t{flex:1;min-width:0;font-size:.88rem}
.xnotif .t b{font-weight:700}
.xnotif .t span{color:var(--grey);display:block;font-size:.82rem;margin-top:.15rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.xprofhead{padding:.2rem .2rem 1rem;border-bottom:1px solid var(--sep)}
.xprofhead .av{width:5rem;height:5rem;font-size:1.9rem}
.xprofhead h2{font-size:1.25rem;font-weight:800;margin-top:.5rem}
.xprofhead .at{color:var(--grey);font-size:.88rem}
.xprofhead .btn{width:auto;padding:.5rem 1.2rem;border-radius:1.2rem;font-size:.85rem;margin-top:.6rem;display:inline-flex;background:#fff;color:#000}
.xprofhead .btn.following{background:transparent;color:#fff;border:1px solid var(--stroke2)}

.cert{display:inline-block;font-style:normal;width:.85rem;height:.85rem;vertical-align:-.1rem;margin-left:.22rem;flex-shrink:0}
.cert svg{width:100%;height:100%;fill:#1d9bf0;display:block}
.cert.snap svg{fill:#f5c518}

/* ---------- Application Marley ---------- */
#abody.mkfull{padding:0;overflow:hidden;display:flex;flex-direction:column}
#abody.mkfull>div{flex:1;min-height:0;display:flex;flex-direction:column}
.mkroom{flex:1;min-height:0;position:relative;overflow:hidden;background:linear-gradient(180deg,#ffe6cc 0%,#ffd2ad 100%);-webkit-user-select:none;user-select:none}
.mkroom .floor{position:absolute;left:0;right:0;bottom:0;height:36%;background:repeating-linear-gradient(90deg,#d9964f 0 3.1rem,#c6813f 3.1rem 3.25rem);box-shadow:inset 0 .4rem .8rem rgba(0,0,0,.14)}
.mkroom .skirt{position:absolute;left:0;right:0;bottom:36%;height:.55rem;background:#fff4e8;box-shadow:0 .15rem .3rem rgba(0,0,0,.12)}
.mkroom .window{position:absolute;left:50%;top:1.1rem;width:9.4rem;height:7rem;margin-left:-3.6rem;border-radius:2.2rem 2.2rem .7rem .7rem;background:linear-gradient(180deg,#8fd3ff 0%,#d8f1ff 58%,#9fdc7a 58%,#78c35a 100%);border:.42rem solid #fff;box-shadow:0 .3rem .8rem rgba(0,0,0,.12)}
.mkroom .window:before{content:'';position:absolute;left:50%;top:0;bottom:0;width:.3rem;margin-left:-.15rem;background:#fff}
.mkroom .window:after{content:'';position:absolute;left:1.3rem;top:1.1rem;width:2.4rem;height:1rem;border-radius:1rem;background:#fff;opacity:.9;box-shadow:1.7rem .5rem 0 -.1rem #fff}
.mkroom .plant{position:absolute;left:.9rem;bottom:33%;width:2.4rem;height:3.9rem}
.mkroom .frame{position:absolute;right:1.2rem;top:9.6rem;width:3.4rem;height:2.8rem;border:.32rem solid #fff;border-radius:.4rem;background:linear-gradient(180deg,#ffd6e0,#ffb3c6);box-shadow:0 .2rem .5rem rgba(0,0,0,.12)}
.mkroom .frame svg{width:100%;height:100%;fill:#ff5c8a}
.mkroom .plant svg{width:100%;height:100%}
.mkroom .rug{position:absolute;left:50%;bottom:9%;width:17rem;height:5.2rem;margin-left:-8.5rem;border-radius:50%;background:radial-gradient(ellipse at center,#dcbdff 0%,#c49bff 55%,#a97bf2 100%);box-shadow:0 .2rem .4rem rgba(0,0,0,.14)}
.mkroom .rug:after{content:'';position:absolute;left:12%;top:16%;right:12%;bottom:16%;border-radius:50%;border:.22rem solid rgba(255,255,255,.38)}
.mkhud{position:absolute;left:.55rem;top:.55rem;display:flex;flex-direction:column;gap:.32rem;z-index:3}
.mkring{display:flex;align-items:center;gap:.35rem;background:rgba(255,255,255,.92);border-radius:2rem;padding:.2rem .6rem .2rem .22rem;color:#3c2a1f;box-shadow:0 .15rem .4rem rgba(0,0,0,.15)}
.mkring svg{width:1.6rem;height:1.6rem}
.mkring circle{fill:none;stroke-width:3.2}
.mkring .bg{stroke:rgba(0,0,0,.1)}
.mkring .fg{stroke-linecap:round}
.mkring b{font-size:.76rem;font-weight:800;min-width:1.4rem;text-align:right}
.mkring span{font-size:.62rem;font-weight:700;color:#7a6357}
.mkring.food .fg{stroke:#ff9f43}.mkring.happy .fg{stroke:#3fbf5f}.mkring.love .fg{stroke:#ff5c8a}.mkring.life .fg{stroke:#3b8dff}
.mkring.low{animation:mklow 1.2s ease-in-out infinite}
.mkring{position:relative}
.mkring .cap{font-size:.56rem;font-weight:700;color:#a99287;margin-left:.1rem;font-style:normal}
.mkring .cap.down{color:#e0483f}
.mkgain{position:absolute;left:100%;top:0;margin-left:.3rem;font-size:.8rem;font-weight:900;color:#ff5c8a;white-space:nowrap;animation:fxfloat 1.6s ease-out forwards;pointer-events:none}
@keyframes mklow{0%,100%{box-shadow:0 .15rem .4rem rgba(0,0,0,.15)}50%{box-shadow:0 0 0 .3rem rgba(255,69,58,.4)}}
.mkbadges{position:absolute;right:.55rem;top:.55rem;display:flex;flex-direction:column;gap:.32rem;align-items:flex-end;z-index:3}
.mkbadge{background:rgba(255,255,255,.92);color:#3c2a1f;border-radius:2rem;padding:.3rem .6rem;font-size:.72rem;font-weight:800;box-shadow:0 .15rem .4rem rgba(0,0,0,.15)}
.mkbadge.k{background:#3b8dff;color:#fff}
.mkbadge.love{background:#ff5c8a;color:#fff}
.mkbubble{position:absolute;left:50%;bottom:calc(9.5% + 16.4rem);width:80%;margin-left:-40%;opacity:0;background:#fff;color:#3c2a1f;border-radius:1.1rem;padding:.5rem .8rem;font-size:.8rem;font-weight:700;text-align:center;box-shadow:0 .3rem .8rem rgba(0,0,0,.18);transition:opacity .25s ease,bottom .25s ease;z-index:4;pointer-events:none}
.mkbubble:after{content:'';position:absolute;left:50%;bottom:-.45rem;margin-left:-.45rem;border:.45rem solid transparent;border-top-color:#fff;border-bottom:0}
.mkbubble.show{opacity:1;bottom:calc(9.5% + 16.8rem)}
.mkbubble.bad{background:#ffe1e1;color:#a11}
.mkbubble.bad:after{border-top-color:#ffe1e1}
.mkdogwrap{position:absolute;left:50%;bottom:9.5%;width:15.6rem;height:16.8rem;margin-left:-7.8rem;z-index:2;cursor:pointer;transition:bottom .32s cubic-bezier(.2,1,.3,1)}
.mkroom.trayopen .mkdogwrap{bottom:38%}
.mkroom .rug{transition:bottom .32s cubic-bezier(.2,1,.3,1)}
.mkroom.trayopen .rug{bottom:37%}
.mkroom.trayopen .mkbowl{bottom:39%}
.mkroom.trayopen .mkbubble{bottom:calc(38% + 16.4rem)}
.mkroom.trayopen .mkbubble.show{bottom:calc(38% + 16.8rem)}
.mkdogwrap .mkdog{width:100%;height:100%;display:block}
.mkfx{position:absolute;left:0;top:0;right:0;bottom:0;pointer-events:none;z-index:5;overflow:hidden}
.fxheart{position:absolute;width:1.15rem;height:1.15rem;animation:fxfloat 1.4s ease-out forwards}
.fxheart svg{width:100%;height:100%;fill:#ff5c8a}
.fxheart.mini{width:.75rem;height:.75rem;animation-duration:1s}
@keyframes fxfloat{0%{margin-top:0;opacity:0}15%{opacity:1}100%{margin-top:-4rem;opacity:0}}
.fxstar{position:absolute;width:.9rem;height:.9rem;animation:fxpop .9s ease-out forwards}
.fxstar svg{width:100%;height:100%;fill:#ffd23f}
@keyframes fxpop{0%{opacity:0;margin-top:.4rem}30%{opacity:1;margin-top:0}100%{opacity:0;margin-top:-1.6rem}}
.fxz{position:absolute;font-weight:900;color:#5b6b8a;font-size:1rem;animation:fxfloat 2.2s ease-out forwards}
.mkbowl{position:absolute;left:50%;bottom:10.5%;margin-left:-9.4rem;width:4.8rem;height:2.7rem;z-index:3;opacity:0;transition:opacity .3s,margin-left .35s ease}
.mkbowl.show{opacity:1;margin-left:-8.2rem}
.mkbowl svg{width:100%;height:100%}
.mkball{position:absolute;left:78%;bottom:12%;width:2rem;height:2rem;z-index:3;opacity:0}
.mkball.go{animation:mkballgo 1.7s cubic-bezier(.35,.9,.6,1) forwards}
.mkball svg{width:100%;height:100%}
@keyframes mkballgo{0%{opacity:1;left:78%;bottom:12%}30%{left:60%;bottom:36%}55%{left:44%;bottom:12%}72%{left:36%;bottom:20%}88%{left:30%;bottom:12%;opacity:1}100%{left:29%;bottom:12%;opacity:0}}
.mkbar{flex-shrink:0;display:flex;gap:.4rem;padding:.6rem .55rem 1.3rem;background:#111116;border-top:1px solid rgba(255,255,255,.08)}
.mkbtn{flex:1;background:var(--card);border-radius:1rem;padding:.55rem .15rem .45rem;text-align:center;cursor:pointer;border:1px solid rgba(255,255,255,.06)}
.mkbtn:active{background:var(--card2)}
.mkbtn .ic{width:2.2rem;height:2.2rem;border-radius:.7rem;margin:0 auto .28rem;display:flex;align-items:center;justify-content:center}
.mkbtn .ic svg{width:1.25rem;height:1.25rem;fill:#fff}
.mkbtn b{display:block;font-size:.66rem;font-weight:750}
.mkbtn span{display:block;font-size:.56rem;color:var(--grey);margin-top:.08rem;min-height:.7rem;white-space:nowrap}
.mkbtn.off{opacity:.45;cursor:default}
.mkbtn.feed .ic{background:#ff9f43}.mkbtn.pet .ic{background:#ff5c8a}.mkbtn.play .ic{background:#3fbf5f}.mkbtn.kennel .ic{background:#3b8dff}.mkbtn.more .ic{background:#8e8e93}
.mktray{position:absolute;left:0;right:0;bottom:-100%;z-index:8;background:#1c1c1e;border-radius:1.4rem 1.4rem 0 0;padding:.8rem .8rem 1.4rem;transition:bottom .32s cubic-bezier(.2,1,.3,1);box-shadow:0 -.5rem 1.5rem rgba(0,0,0,.5)}
.mktray.show{bottom:0}
.mktray .hd{display:flex;align-items:center;margin-bottom:.6rem}
.mktray .hd b{flex:1;font-size:1rem;font-weight:800}
.mktray .hd span{font-size:.78rem;color:var(--grey);margin-right:.6rem}
.mktray .x{width:1.8rem;height:1.8rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;font-size:1.1rem;cursor:pointer}
.mkcards{display:grid;grid-template-columns:repeat(3,1fr);gap:.45rem}
.mkcard{background:var(--card2);border-radius:.9rem;padding:.55rem .3rem .5rem;text-align:center;cursor:pointer;border:1px solid rgba(255,255,255,.06);min-width:0}
.mkcard:active{filter:brightness(1.15)}
.mkcard .ic{width:2.1rem;height:2.1rem;border-radius:.65rem;margin:0 auto .3rem;display:flex;align-items:center;justify-content:center}
.mkcard .ic svg{width:1.2rem;height:1.2rem;fill:#fff}
.mkcard b{display:block;font-size:.7rem;font-weight:750;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mkcard .st{display:block;font-size:.54rem;line-height:1.25;color:var(--grey);margin:.1rem 0 .3rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mkcard .pr{display:inline-block;font-size:.66rem;font-weight:800;color:var(--green);background:rgba(48,209,88,.14);border-radius:.45rem;padding:.14rem .38rem}
.mkcard.off{opacity:.4;cursor:default}
.mkcard.off .pr{color:var(--red);background:rgba(255,69,58,.14)}
.mkroom.adopting .mkdogwrap{bottom:auto;top:.4rem;width:9.6rem;height:10.3rem;margin-left:-4.8rem}
.mkadopt p .bn{font-weight:800;color:#3c2a1f}
.mkbreeds{display:flex;gap:.3rem;margin:.45rem 0 .35rem}
.mkbr{flex:1;min-width:0;background:#f3e6dc;border-radius:.75rem;padding:.2rem 0 .25rem;text-align:center;cursor:pointer;border:.13rem solid transparent;transition:background .15s,border-color .15s}
.mkbr.on{background:#fff;border-color:var(--blue)}
.mkbr .pic{height:3rem}
.mkbr .pic svg{width:100%;height:100%;display:block}
.mkbr span{display:block;font-size:.6rem;font-weight:800;color:#3c2a1f;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mkadopt{position:absolute;left:.7rem;right:.7rem;bottom:.7rem;z-index:4;background:rgba(255,255,255,.95);border-radius:1.2rem;padding:.8rem;color:#3c2a1f;box-shadow:0 .4rem 1rem rgba(0,0,0,.2)}
.mkadopt b{display:block;font-size:1rem;font-weight:800}
.mkadopt p{font-size:.72rem;line-height:1.35;color:#7a6357;margin:.25rem 0 .55rem}
.mkadopt input{width:100%;box-sizing:border-box;background:#f3e6dc;border:0;outline:0;border-radius:.7rem;padding:.55rem .75rem;font-size:1rem;color:#3c2a1f;margin-bottom:.55rem}
.mkadopt .go{background:var(--blue);color:#fff;border-radius:.8rem;padding:.65rem;text-align:center;font-weight:800;cursor:pointer}
.mksheet{position:absolute;left:0;right:0;top:0;bottom:0;z-index:9;background:rgba(0,0,0,.55);display:none;align-items:flex-end}
.mksheet.show{display:flex}
.mksheet .in{width:100%;background:#1c1c1e;border-radius:1.4rem 1.4rem 0 0;padding:.8rem .8rem 1.4rem;max-height:70%;overflow-y:auto}
.mkgrave{display:flex;align-items:center;gap:.7rem;padding:.6rem .85rem;border-bottom:1px solid var(--sep)}
.mkgrave:last-child{border-bottom:0}
.mkgrave .st{width:2rem;height:2rem;flex-shrink:0;fill:var(--grey2)}
.mkgrave b{display:block;font-size:.92rem;font-weight:650}
.mkgrave span{display:block;font-size:.72rem;color:var(--grey);margin-top:.05rem}

/* ---------- Application Police ---------- */
.plhero{border-radius:1.2rem;padding:1rem;background:linear-gradient(135deg,#4d6fe8,#16267a);margin-bottom:.9rem}
.plhero .lv{display:inline-block;font-size:.64rem;font-weight:800;letter-spacing:.09em;text-transform:uppercase;background:rgba(255,255,255,.22);border-radius:.4rem;padding:.2rem .45rem;margin-bottom:.35rem}
.plhero h2{font-size:1.3rem;font-weight:800;letter-spacing:-.02em;line-height:1.2}
.plhero .pf{font-size:.78rem;color:rgba(255,255,255,.78);margin-top:.1rem}
.plbar{height:.4rem;border-radius:.25rem;background:rgba(0,0,0,.3);overflow:hidden;margin:.75rem 0 .3rem}
.plbar i{display:block;height:100%;border-radius:.25rem;background:#fff}
.plxp{display:flex;justify-content:space-between;font-size:.68rem;font-weight:700;color:rgba(255,255,255,.85)}
.plrank{display:flex;align-items:center;gap:.7rem;padding:.55rem .9rem;border-bottom:1px solid var(--sep)}
.plrank:last-child{border-bottom:0}
.plrank .n{width:1.6rem;font-weight:800;font-size:.8rem;color:var(--grey2)}
.plrank .t{flex:1;min-width:0}
.plrank b{display:block;font-size:.92rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.plrank span{display:block;font-size:.72rem;color:var(--grey);margin-top:.05rem}
.plrank.done b{color:var(--grey)}
.plrank.now{background:rgba(77,111,232,.16)}
.plrank.now b{color:#8fa9ff;font-weight:750}
.plrank .ck{width:1.1rem;height:1.1rem;fill:var(--green);flex-shrink:0}
.plfile{display:flex;flex-direction:column;gap:.5rem}
.pltag{display:inline-block;font-size:.62rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;border-radius:.38rem;padding:.16rem .4rem;margin-right:.3rem}
.pltag.red{background:var(--red);color:#fff}
.pltag.orange{background:var(--orange);color:#3d2500}
.pltag.grey{background:var(--card2);color:var(--grey)}
.pltag.blue{background:var(--blue);color:#fff}
.plident{background:var(--card);border-radius:1rem;padding:.9rem;margin-bottom:.8rem}
.plident h2{font-size:1.2rem;font-weight:750}
.plident .sub{font-size:.8rem;color:var(--grey);margin:.15rem 0 .5rem}
.plent{padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.plent:last-child{border-bottom:0}
.plent b{display:block;font-size:.9rem;font-weight:600;line-height:1.35;word-break:break-word}
.plent span{display:block;font-size:.72rem;color:var(--grey);margin-top:.15rem}

/* ---------- Application Gouvernement ---------- */
.gvban{display:flex;align-items:center;gap:.75rem;padding:.85rem .95rem;border-radius:1rem;margin-bottom:.85rem}
.gvban svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.gvban b{display:block;font-size:1rem;font-weight:750}
.gvban span{display:block;font-size:.76rem;color:rgba(255,255,255,.85);margin-top:.05rem}
.gvban.on{background:linear-gradient(135deg,#ff5f52,#a91409);animation:secpulse 1.3s ease-in-out infinite}
.gvban.off{background:linear-gradient(135deg,#3f8cf5,#1c48c4)}
.gvmayor{display:flex;align-items:center;gap:.8rem;padding:.85rem;border-radius:1rem;background:linear-gradient(135deg,#4c566f,#242a38);margin-bottom:.85rem}
.gvmayor .av{width:3rem;height:3rem;font-size:1.1rem;background:linear-gradient(160deg,#ffd15c,#e8890c);color:#3d2500}
.gvmayor .t{flex:1;min-width:0}
.gvmayor b{display:block;font-size:1.05rem;font-weight:750;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.gvmayor span{display:block;font-size:.76rem;color:rgba(255,255,255,.72);margin-top:.08rem}
.gvnews{border-left:.2rem solid var(--yellow);background:var(--card);border-radius:.3rem 1rem 1rem .3rem;padding:.7rem .85rem;margin-bottom:.85rem}
.gvnews span{display:block;font-size:.62rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--yellow)}
.gvnews p{font-size:.92rem;line-height:1.4;margin-top:.22rem;word-break:break-word}
.gvlaw{display:flex;gap:.7rem;padding:.65rem .9rem;border-bottom:1px solid var(--sep);align-items:flex-start}
.gvlaw:last-child{border-bottom:0}
.gvlaw i{font-style:normal;font-weight:800;font-size:.78rem;color:var(--grey2);min-width:1.3rem;padding-top:.1rem}
.gvlaw p{flex:1;font-size:.92rem;line-height:1.4;word-break:break-word}
.gvtax{display:flex;align-items:center;gap:.7rem;padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.gvtax:last-child{border-bottom:0}
.gvtax b{flex:1;font-size:.92rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.gvtax .p{font-size:1rem;font-weight:800;color:var(--orange)}
.gvtax.mine{background:rgba(10,132,255,.1)}
.gvtax.mine b{color:var(--blue)}
.gvvote{display:flex;align-items:center;gap:.7rem;padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.gvvote:last-child{border-bottom:0}
.gvvote .n{width:1.5rem;font-weight:800;color:var(--grey2);font-size:.85rem}
.gvvote b{flex:1;font-size:.94rem;font-weight:650}
.gvvote .v{font-size:.8rem;font-weight:800;color:var(--green)}

/* ---------- Application Store ---------- */
.stcoins{display:flex;align-items:center;gap:.8rem;padding:.85rem 1rem;border-radius:1rem;background:linear-gradient(135deg,#ffd15c,#f0932b);margin-bottom:.9rem;color:#3d2500}
.stcoins .ic{width:2.5rem;height:2.5rem;border-radius:50%;background:rgba(255,255,255,.35);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.stcoins .ic svg{width:1.3rem;height:1.3rem;fill:#3d2500}
.stcoins span{display:block;font-size:.66rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;opacity:.75}
.stcoins b{display:block;font-size:1.4rem;font-weight:800;letter-spacing:-.02em}
.stitem{background:var(--card);border-radius:1rem;padding:.75rem .85rem;margin-bottom:.55rem;display:flex;align-items:center;gap:.75rem}
.stitem .th{width:3rem;height:3rem;border-radius:.6rem;background:var(--card2);flex-shrink:0;background-size:cover;background-position:center;display:flex;align-items:center;justify-content:center}
.stitem .th svg{width:1.3rem;height:1.3rem;fill:var(--grey)}
.stitem .t{flex:1;min-width:0}
.stitem .t b{display:block;font-size:.95rem;font-weight:650;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.stitem .t span{display:block;font-size:.74rem;color:var(--grey);margin-top:.1rem}
.stitem .th img{width:100%;height:100%;border-radius:.6rem;display:block}
.stbuy{flex-shrink:0;padding:.42rem .7rem;border-radius:.7rem;background:var(--blue);font-size:.8rem;font-weight:700;cursor:pointer;white-space:nowrap}
.stbuy:active{filter:brightness(1.2)}
.stbuy.off{background:var(--card2);color:var(--grey);cursor:default}
.stbuy.ok{background:rgba(48,209,88,.18);color:var(--green);cursor:default}
.stbuy.use{background:var(--card2);color:var(--blue)}
.stbuy.on{background:var(--green);color:#06340f}
.stbuy.play{background:var(--card2);color:#fff;padding:.42rem .55rem}
.stnum{background:var(--card);border-radius:1rem;padding:.85rem;margin-bottom:.55rem}
.stnum b{display:block;font-size:.95rem;font-weight:650}
.stnum p{font-size:.76rem;color:var(--grey);margin:.2rem 0 .6rem;line-height:1.35}
.stnum .row2{display:flex;gap:.5rem;align-items:center}
.stnum input{flex:1;min-width:0;background:var(--card2);border:0;outline:0;border-radius:.7rem;padding:.55rem .75rem;font-size:1rem;letter-spacing:.06em;color:#fff}
.stadm{background:var(--card);border-radius:1rem;padding:.6rem .85rem;margin-bottom:.55rem}
.stadm .hd{display:flex;align-items:center;gap:.5rem}
.stadm .hd b{flex:1;font-size:.92rem;font-weight:650;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.stadm .hd .k{font-size:.6rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:var(--grey);border:1px solid var(--sep);border-radius:.35rem;padding:.12rem .32rem}
.stadm .hd .x{color:var(--red);font-size:1.2rem;cursor:pointer;padding:0 .2rem}
.stadm .hd .e{color:var(--blue);font-size:.78rem;font-weight:700;cursor:pointer}
.stadm .fl{font-size:.7rem;color:var(--grey2);margin-top:.2rem;word-break:break-all}
.sttypes{display:flex;gap:.4rem;margin:.2rem 0 .7rem}
.sttype{flex:1;text-align:center;padding:.45rem;border-radius:.7rem;background:var(--card);font-size:.8rem;font-weight:650;color:var(--grey);cursor:pointer}
.sttype.on{background:var(--blue);color:#fff}

/* ---------- Application Jeux ---------- */
.gmgrid{display:grid;grid-template-columns:repeat(2,1fr);gap:.6rem}
.gmcard{background:var(--card);border-radius:1rem;padding:.9rem .8rem;cursor:pointer;display:flex;flex-direction:column;gap:.5rem}
.gmcard:active{background:var(--card2)}
.gmcard .ic{width:2.8rem;height:2.8rem;border-radius:.8rem;display:flex;align-items:center;justify-content:center}
.gmcard .ic svg{width:1.5rem;height:1.5rem;fill:#fff}
.gmcard b{font-size:.95rem;font-weight:700}
.gmcard span{font-size:.7rem;color:var(--grey);line-height:1.3}
.gmcard .best{font-size:.64rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:var(--yellow)}
.gmbar{display:flex;gap:.5rem;margin-bottom:.8rem}
.gmstat{flex:1;background:var(--card);border-radius:.8rem;padding:.5rem .7rem;text-align:center}
.gmstat span{display:block;font-size:.6rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--grey)}
.gmstat b{display:block;font-size:1.15rem;font-weight:800;letter-spacing:-.02em}
.gmmsg{text-align:center;font-size:.95rem;font-weight:700;margin:.7rem 0;min-height:1.2rem}
.gmmsg.win{color:var(--green)}.gmmsg.lose{color:var(--red)}

/* 2048 */
.g2{display:grid;grid-template-columns:repeat(4,1fr);gap:.4rem;background:var(--card);border-radius:.9rem;padding:.4rem;-webkit-user-select:none;user-select:none}
.g2 i{height:3.7rem;border-radius:.6rem;background:rgba(255,255,255,.05);display:flex;align-items:center;justify-content:center;font-style:normal;font-weight:800;font-size:1.25rem;color:#1c1c1e}
.g2 i.v2{background:#efe4da;}.g2 i.v4{background:#ece0c8}
.g2 i.v8{background:#f2b179;color:#fff}.g2 i.v16{background:#f59563;color:#fff}
.g2 i.v32{background:#f67c5f;color:#fff}.g2 i.v64{background:#f65e3b;color:#fff}
.g2 i.v128{background:#edcf72;color:#fff;font-size:1.05rem}.g2 i.v256{background:#edcc61;color:#fff;font-size:1.05rem}
.g2 i.v512{background:#edc850;color:#fff;font-size:1.05rem}.g2 i.v1024{background:#edc53f;color:#fff;font-size:.85rem}
.g2 i.v2048{background:#edc22e;color:#fff;font-size:.85rem}.g2 i.big{background:#3c3a32;color:#fff;font-size:.85rem}
.gpad{display:grid;grid-template-columns:repeat(3,3.2rem);grid-template-rows:repeat(2,3.2rem);gap:.4rem;justify-content:center;margin-top:.9rem}
.gpad div{background:var(--card2);border-radius:.7rem;display:flex;align-items:center;justify-content:center;cursor:pointer}
.gpad div:active{background:#5a5a5e}
.gpad svg{width:1.3rem;height:1.3rem;fill:#fff}

/* Démineur */
.gm8{display:grid;grid-template-columns:repeat(8,1fr);gap:.22rem;-webkit-user-select:none;user-select:none}
.gm8 i{aspect-ratio:auto;height:2.5rem;border-radius:.35rem;background:#3a3a3c;display:flex;align-items:center;justify-content:center;font-style:normal;font-weight:800;font-size:.95rem;cursor:pointer;box-shadow:inset 0 1px 0 rgba(255,255,255,.07)}
.gm8 i.op{background:rgba(255,255,255,.03);cursor:default;box-shadow:none}
.gm8 i.fl{background:#3a2a2a;color:var(--red)}
.gm8 i.bo{background:var(--red);color:#fff}
.gm8 i.n1{color:#5aa9ff}.gm8 i.n2{color:#4fd06a}.gm8 i.n3{color:#ff6b6b}.gm8 i.n4{color:#b388ff}
.gm8 i.n5{color:#ffa94d}.gm8 i.n6{color:#4dd0e1}.gm8 i.n7{color:#e0e0e0}.gm8 i.n8{color:#9e9e9e}

/* Snake */
.gsn{display:grid;grid-template-columns:repeat(13,1fr);gap:1px;background:var(--card);border-radius:.7rem;padding:.35rem}
.gsn i{height:1.42rem;border-radius:.15rem;background:rgba(255,255,255,.04)}
.gsn i.s{background:var(--green)}
.gsn i.h{background:#8affa8}
.gsn i.f{background:var(--red);border-radius:50%}

/* Morpion */
.gtt{display:grid;grid-template-columns:repeat(3,1fr);gap:.45rem;-webkit-user-select:none;user-select:none}
.gtt i{height:5.4rem;border-radius:.8rem;background:var(--card);display:flex;align-items:center;justify-content:center;font-style:normal;font-weight:800;font-size:2.6rem;cursor:pointer}
.gtt i.x{color:var(--blue)}.gtt i.o{color:var(--orange)}
.gtt i.win{background:rgba(48,209,88,.22)}

/* Memory */
.gmem{display:grid;grid-template-columns:repeat(4,1fr);gap:.45rem;-webkit-user-select:none;user-select:none}
.gmem i{height:4.2rem;border-radius:.7rem;background:var(--card2);display:flex;align-items:center;justify-content:center;cursor:pointer}
.gmem i svg{width:1.7rem;height:1.7rem;fill:rgba(255,255,255,.12)}
.gmem i.up{background:var(--card)}
.gmem i.up svg{fill:currentColor}
.gmem i.done{background:rgba(48,209,88,.18)}
.gmem i.done svg{fill:var(--green)}
.gmem i.back{font-style:normal;font-weight:800;font-size:1.5rem;color:rgba(255,255,255,.18)}

/* ---------- Application Sécurité ---------- */
.secalarm{display:flex;align-items:center;gap:.7rem;padding:.8rem .9rem;border-radius:1rem;background:linear-gradient(135deg,#ff5f52,#c81e10);margin-bottom:.8rem;animation:secpulse 1.3s ease-in-out infinite}
@keyframes secpulse{0%,100%{box-shadow:0 0 0 0 rgba(255,69,58,.45)}50%{box-shadow:0 0 0 .55rem rgba(255,69,58,0)}}
.secalarm svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.secalarm b{display:block;font-size:.98rem;font-weight:700}
.secalarm span{display:block;font-size:.76rem;color:rgba(255,255,255,.85);margin-top:.05rem}
.seccalm{display:flex;align-items:center;gap:.7rem;padding:.8rem .9rem;border-radius:1rem;background:linear-gradient(135deg,#3f8cf5,#1c48c4);margin-bottom:.8rem}
.seccalm svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.seccalm b{display:block;font-size:.98rem;font-weight:700}
.seccalm span{display:block;font-size:.76rem;color:rgba(255,255,255,.82);margin-top:.05rem}
.sectag{font-size:.62rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;border-radius:.4rem;padding:.2rem .42rem;flex-shrink:0;color:#fff;background:var(--green)}
.sectag.warn{background:var(--red)}
.sectag.open{background:var(--orange)}
.sectag.safe{background:var(--blue)}
.seclog .row b{font-weight:600;font-size:.92rem}

/* ---------- Application Famille ---------- */
.famhero{border-radius:1.2rem;padding:1rem;background:linear-gradient(135deg,#a855f7,#6d28d9);margin-bottom:.9rem}
.famhero h2{font-size:1.4rem;font-weight:800;letter-spacing:-.02em}
.famhero .lv{display:inline-block;font-size:.66rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;background:rgba(255,255,255,.22);border-radius:.4rem;padding:.2rem .45rem;margin-bottom:.35rem}
.fambar{height:.4rem;border-radius:.25rem;background:rgba(0,0,0,.28);overflow:hidden;margin:.7rem 0 .3rem}
.fambar i{display:block;height:100%;border-radius:.25rem;background:#fff}
.famxp{display:flex;justify-content:space-between;font-size:.68rem;font-weight:700;color:rgba(255,255,255,.82)}
.famstats{display:grid;grid-template-columns:repeat(2,1fr);gap:.55rem;margin-bottom:.9rem}
.famstat{background:var(--card);border-radius:.9rem;padding:.7rem .8rem}
.famstat span{display:block;font-size:.64rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--grey)}
.famstat b{display:block;font-size:1.15rem;font-weight:800;letter-spacing:-.02em;margin-top:.15rem}
.famrole{font-size:.62rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:#c4a2fb;border:1px solid rgba(168,85,247,.55);border-radius:.4rem;padding:.16rem .38rem;flex-shrink:0}
.famrole.boss{color:#fff;background:#8b5cf6;border-color:#8b5cf6}

.fambub{max-width:80%;padding:.5rem .75rem;border-radius:1.1rem;font-size:.92rem;line-height:1.3;word-wrap:break-word}
.fambub.me{align-self:flex-end;background:#7c3aed;border-bottom-right-radius:.3rem}
.fambub.them{align-self:flex-start;background:var(--card2);border-bottom-left-radius:.3rem}
.fambub b{display:block;font-size:.7rem;font-weight:700;color:#c4a2fb;margin-bottom:.1rem}
.fambub time{display:block;font-size:.6rem;opacity:.6;margin-top:.18rem;text-align:right}

/* ---------- Infobulles ---------- */
#tip{position:absolute;z-index:120;max-width:15rem;background:rgba(20,20,24,.96);color:#fff;border:1px solid rgba(255,255,255,.14);border-radius:.7rem;padding:.5rem .65rem;font-size:.72rem;line-height:1.4;font-weight:500;box-shadow:0 .4rem 1rem rgba(0,0,0,.45);pointer-events:none;opacity:0;transition:opacity .15s ease}
#tip.show{opacity:1}
#tip:after{content:'';position:absolute;left:var(--ax,50%);bottom:-.4rem;margin-left:-.4rem;border:.4rem solid transparent;border-top-color:rgba(20,20,24,.96);border-bottom:0}
#tip.below:after{bottom:auto;top:-.4rem;border-top:0;border-bottom:.4rem solid rgba(20,20,24,.96)}

/* ---------- Darknet ---------- */
#dkhack{position:absolute;left:0;top:0;right:0;bottom:0;z-index:95;background:#000;color:#fff;font-family:'Courier New',Consolas,monospace;display:none;flex-direction:column;overflow:hidden;padding:3.6rem 1rem 1rem}
#dkhack.show{display:flex}
#dkhack .term{flex:1;min-height:0;overflow:hidden;font-size:.72rem;line-height:1.45;white-space:pre-wrap;word-break:break-all}
#dkhack .term div{opacity:0;animation:dkline .12s steps(1) forwards}
@keyframes dkline{to{opacity:1}}
#dkhack .term .ok{color:#7dff9a}
#dkhack .term .warn{color:#ffd23f}
#dkhack .term .bad{color:#ff5c5c}
#dkhack .cur{display:inline-block;width:.55rem;height:.9rem;background:#fff;vertical-align:-.1rem;animation:dkblink .7s steps(1) infinite}
@keyframes dkblink{50%{opacity:0}}
#dkhack .skull{display:none;flex-direction:column;align-items:center;justify-content:center;flex:1}
#dkhack.reveal .term{display:none}
#dkhack.reveal .skull{display:flex}
#dkhack .skull svg{width:11rem;height:11rem}
#dkhack .ha{font-size:.95rem;font-weight:700;letter-spacing:.3em;margin-top:.4rem;color:#ccc;animation:dkflick .35s steps(1) infinite}
@keyframes dkflick{0%{opacity:1}50%{opacity:.35}}
#dkhack .title{font-size:2.6rem;font-weight:900;letter-spacing:.32em;margin-top:.8rem;padding-left:.32em;animation:dkglitch 1.1s steps(1) infinite}
@keyframes dkglitch{0%,100%{text-shadow:0 0 0 #fff}20%{text-shadow:.12rem 0 #f33,-.12rem 0 #3ff}40%{text-shadow:-.1rem 0 #f33,.1rem 0 #3ff}60%{text-shadow:0 0 .6rem #fff}80%{text-shadow:.06rem .06rem #f33}}
#dkhack .sub{font-size:.66rem;letter-spacing:.2em;color:#888;margin-top:.5rem}

#abody.dark{background:#050505;padding-bottom:5.2rem}
#abody.dark .search{background:#111;border:1px solid #222}
#abody.dark .adchip{background:#141414;color:#8a8a8a;border:1px solid #232323}
#abody.dark .adchip.on{background:#fff;color:#000}
#abody.dark .adcard{background:#0e0e0e;border:1px solid #1e1e1e}
#abody.dark .adcard .t .pr{color:#7dff9a}
#abody.dark .adcard .th{background:#161616}
#abody.dark .adcard .mine{color:#7dff9a;border-color:#7dff9a}
#abody.dark .adprice{color:#7dff9a}
#abody.dark .list{background:#0e0e0e;border:1px solid #1e1e1e}
#abody.dark .sec{color:#6f6f6f}
#abody.dark .btn.blue{background:#fff;color:#000}
#abody.dark .btn.grey{background:#141414;color:#fff}
#abody.dark .btn.red{background:#1a0a0a;color:#ff5c5c}
#abody.dark .field input,#abody.dark .adform textarea{background:#101010}
#abody.dark .note{color:#6f6f6f}
.dkhead{display:flex;align-items:center;gap:.6rem;padding:.7rem .85rem;border-radius:.9rem;background:#0e0e0e;border:1px solid #1e1e1e;margin-bottom:.8rem;font-family:'Courier New',Consolas,monospace}
.dkhead svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.dkhead b{display:block;font-size:.82rem;letter-spacing:.14em}
.dkhead span{display:block;font-size:.66rem;color:#7dff9a;margin-top:.1rem}
.dkhead .ed{margin-left:auto;font-size:.66rem;color:#8a8a8a;cursor:pointer;letter-spacing:.06em}
.dkmod{font-size:.66rem;color:#ff5c5c;font-family:'Courier New',Consolas,monospace;margin-top:.2rem;word-break:break-all}
.dkexit{position:absolute;left:0;right:0;bottom:0;height:4.6rem;display:flex;align-items:center;justify-content:center;gap:.5rem;background:#000;border-top:1px solid #1e1e1e;color:#8a8a8a;font-family:'Courier New',Consolas,monospace;font-size:.72rem;letter-spacing:.22em;cursor:pointer;z-index:6}
.dkexit:active{color:#fff}
.dkexit svg{width:.9rem;height:.9rem;fill:currentColor}
.dksetup{padding:1.4rem .2rem 0;text-align:center;font-family:'Courier New',Consolas,monospace}
.dksetup svg{width:5.4rem;height:5.4rem;margin-bottom:.6rem}
.dksetup h2{font-size:1.3rem;letter-spacing:.3em;font-weight:900;padding-left:.3em}
.dksetup p{font-size:.72rem;color:#8a8a8a;line-height:1.5;margin:.5rem 0 1rem}
.dksetup input{width:100%;box-sizing:border-box;background:#101010;border:1px solid #2a2a2a;color:#7dff9a;font-family:inherit;font-size:1.05rem;letter-spacing:.1em;padding:.7rem .9rem;border-radius:.6rem;outline:0;text-align:center;margin-bottom:.7rem}

/* ---------- Application Annonces ---------- */
.adcats{display:flex;gap:.4rem;overflow-x:auto;padding:.1rem .1rem .7rem;-ms-overflow-style:none;scrollbar-width:none}
.adcats::-webkit-scrollbar{display:none}
.adchip{flex-shrink:0;padding:.38rem .7rem;border-radius:1rem;background:var(--card);font-size:.78rem;font-weight:600;color:var(--grey);cursor:pointer;white-space:nowrap}
.adchip.on{background:#e8590c;color:#fff}
.adlist{display:flex;flex-direction:column;gap:.55rem}
.adcard{display:flex;gap:.7rem;background:var(--card);border-radius:.9rem;padding:.6rem;cursor:pointer;align-items:center}
.adcard:active{background:var(--card2)}
.adcard .th{width:4.1rem;height:4.1rem;border-radius:.6rem;background:var(--card2);flex-shrink:0;overflow:hidden;display:flex;align-items:center;justify-content:center}
.adcard .th img{width:100%;height:100%;object-fit:cover}
.adcard .th svg{width:1.5rem;height:1.5rem;fill:var(--grey2)}
.adcard .t{flex:1;min-width:0}
.adcard .t b{display:block;font-size:.92rem;font-weight:650;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.adcard .t .pr{display:block;font-style:normal;font-size:1.02rem;font-weight:800;color:#ff9f43;margin:.12rem 0}
.adcard .t span{display:block;font-size:.72rem;color:var(--grey);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.adcard .mine{font-size:.6rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:#ff9f43;border:1px solid #ff9f43;border-radius:.35rem;padding:.08rem .3rem;display:inline-block;margin-top:.2rem}
.adbig{width:100%;border-radius:1rem;display:block;margin-bottom:.8rem;background:var(--card2)}
.adprice{font-size:1.9rem;font-weight:800;letter-spacing:-.02em;color:#ff9f43}
.adtitle{font-size:1.2rem;font-weight:700;margin:.15rem 0 .35rem;line-height:1.25}
.addesc{font-size:.92rem;line-height:1.45;color:#e6e6ea;white-space:pre-wrap;word-break:break-word;margin:.7rem 0}
.admeta{font-size:.76rem;color:var(--grey);margin-bottom:.6rem}
.adform textarea{width:100%;background:var(--card);border:0;outline:0;border-radius:.9rem;padding:.75rem .9rem;font:inherit;font-size:.95rem;color:#fff;resize:none;height:7.5rem;line-height:1.4}
.adform textarea::placeholder{color:var(--grey2)}
.adprev{position:relative;margin:.7rem 0}
.adprev img{width:100%;border-radius:.9rem;display:block}
.adprev .rm{position:absolute;right:.5rem;top:.5rem;width:1.7rem;height:1.7rem;border-radius:50%;background:rgba(0,0,0,.65);display:flex;align-items:center;justify-content:center;font-size:1.1rem;cursor:pointer}

.wtag{font-size:.64rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:#fff;background:var(--red);border-radius:.45rem;padding:.22rem .45rem;flex-shrink:0}
.wtag.jail{background:var(--grey2)}

/* ---------- Application Printers ---------- */
.prtot{display:flex;align-items:center;gap:.8rem;padding:.9rem 1rem;border-radius:1rem;background:linear-gradient(135deg,#1d9c4a,#12703a);margin-bottom:.9rem}
.prtot .ic{width:2.6rem;height:2.6rem;border-radius:.8rem;background:rgba(255,255,255,.18);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.prtot .ic svg{width:1.4rem;height:1.4rem;fill:#fff}
.prtot .t{flex:1;min-width:0}
.prtot span{display:block;font-size:.68rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:rgba(255,255,255,.75)}
.prtot b{display:block;font-size:1.45rem;font-weight:800;letter-spacing:-.02em;margin-top:.1rem}
.prgrid{display:grid;grid-template-columns:repeat(2,1fr);gap:.6rem}
.prt{background:var(--card);border:1px solid var(--sep);border-radius:1rem;padding:.85rem;display:flex;flex-direction:column;gap:.45rem;position:relative;overflow:hidden}
.prt:before{content:'';position:absolute;left:0;top:0;bottom:0;width:.24rem;background:var(--green)}
.prt.full:before{background:var(--yellow)}
.prt.broken:before,.prt.exploding:before{background:var(--red)}
.prt.empty:before{background:var(--grey)}
.prt .top{display:flex;align-items:center;gap:.4rem}
.prt .top b{font-size:.82rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;flex:1;min-width:0}
.prt .dot{width:.5rem;height:.5rem;border-radius:50%;background:var(--green);flex-shrink:0}
.prt.full .dot{background:var(--yellow)}
.prt.broken .dot,.prt.exploding .dot{background:var(--red)}
.prt.empty .dot{background:var(--grey)}
.prt .money{font-size:1.22rem;font-weight:800;letter-spacing:-.02em;color:var(--green)}
.prt.full .money{color:var(--yellow)}
.prt .sub{font-size:.7rem;color:var(--grey);font-weight:600}
.prbar{height:.32rem;border-radius:.2rem;background:rgba(255,255,255,.1);overflow:hidden}
.prbar i{display:block;height:100%;border-radius:.2rem;background:var(--green)}
.prbar.wear i{background:var(--blue)}
.prbar.wear.low i{background:var(--red)}
.prfoot{display:flex;justify-content:space-between;font-size:.64rem;font-weight:700;letter-spacing:.04em;text-transform:uppercase;color:var(--grey2)}

/* ---------- Application Snap ---------- */
.sn{display:flex;align-items:center;gap:.7rem;padding:.1rem .2rem .8rem}
.sn .av{width:2.2rem;height:2.2rem;font-size:.8rem;cursor:pointer}
.sn .logo{flex:1;text-align:center;font-size:1.15rem;font-weight:800;letter-spacing:-.02em}
.sn .add{color:var(--blue);font-weight:700;font-size:.85rem;cursor:pointer}
.snrow{display:flex;align-items:center;gap:.75rem;padding:.75rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.snrow .av{width:2.8rem;height:2.8rem;font-size:1rem;flex-shrink:0}
.snrow .t{flex:1;min-width:0}
.snrow b{display:block;font-size:.95rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.snrow span{display:block;font-size:.8rem;color:var(--grey);margin-top:.1rem;display:flex;align-items:center;gap:.3rem}
.snrow .new{color:var(--red);font-weight:700}
.snrow .dotnew{width:.62rem;height:.62rem;border-radius:.14rem;background:var(--red);flex-shrink:0}
.snrow .dotopen{width:.62rem;height:.62rem;border-radius:.14rem;border:1.5px solid var(--grey2);flex-shrink:0}
.snrow .fire{margin-left:auto;font-size:.85rem;font-weight:800;color:var(--orange);white-space:nowrap}
.snrow .snlost{margin-left:auto;display:flex;flex-direction:column;align-items:center;gap:.2rem;flex-shrink:0}
.snrow .snlost b{font-size:.78rem;font-weight:800;color:var(--grey);text-decoration:line-through;filter:grayscale(1)}
.snrow .snlost span{display:block;margin:0;padding:.28rem .6rem;border-radius:1rem;background:var(--orange);color:#fff;font-size:.68rem;font-weight:800}
.snrow .act{margin-left:auto;display:flex;gap:.4rem}
.snrow .act .btnAct{padding:.4rem .7rem;font-size:.7rem}
.snbig{display:flex;flex-direction:column;align-items:center;gap:.5rem;padding:2rem 1rem;text-align:center;color:var(--grey);font-size:.9rem;font-weight:600}
.snbig .fire{font-size:2.4rem}
.snbig b{color:#fff;font-size:1.05rem}
.sncam{position:absolute;left:0;right:0;bottom:6.2rem;display:flex;justify-content:center;z-index:6}
.sncam .shoot{width:4.4rem;height:4.4rem;border-radius:50%;border:.3rem solid #fff;background:var(--yellow);display:flex;align-items:center;justify-content:center;cursor:pointer;box-shadow:0 .5rem 1.4rem rgba(0,0,0,.45)}
.sncam .shoot svg{width:1.7rem;height:1.7rem;fill:#000}
.snmsg{display:flex;flex-direction:column;gap:.3rem;padding:.6rem 0 1rem}
.snbub{max-width:76%;padding:.5rem .8rem;border-radius:1.1rem;font-size:.93rem}
.snbub.me{align-self:flex-end;background:var(--card2);border-bottom-right-radius:.3rem}
.snbub.them{align-self:flex-start;background:rgba(255,230,0,.14);border:1px solid rgba(255,230,0,.3);border-bottom-left-radius:.3rem}
.snbub.snap{display:flex;align-items:center;gap:.5rem;font-weight:700;cursor:pointer}
.snbub.snap.done{opacity:.55;font-weight:500;cursor:default}
.snbub.snap svg{width:1rem;height:1rem;fill:currentColor}
.snbub time{display:block;font-size:.62rem;opacity:.6;margin-top:.2rem;text-align:right}
#snview{position:absolute;left:0;top:0;right:0;bottom:0;z-index:60;background:#000;display:none;align-items:center;justify-content:center}
#snview.show{display:flex}
#snview img{max-width:100%;max-height:100%;object-fit:contain}
#snview .close{position:absolute;left:1rem;top:4.2rem;font-size:1.6rem;font-weight:700;color:#fff;cursor:pointer}
#snview .timer{position:absolute;right:1rem;top:4.2rem;font-size:1rem;font-weight:800;color:#fff;background:rgba(0,0,0,.5);border-radius:1rem;padding:.2rem .7rem}

/* ---------- Appel ---------- */
#callov{position:absolute;left:0;top:0;right:0;bottom:0;z-index:55;display:none;flex-direction:column;align-items:center;padding-top:7.2rem;background:rgba(10,10,14,.72);backdrop-filter:blur(30px) saturate(150%);-webkit-backdrop-filter:blur(30px) saturate(150%)}
#callov.show{display:flex;animation:fade .25s ease}
#callov .who{font-size:1.9rem;font-weight:700;letter-spacing:-.02em;margin-top:1rem;text-align:center;padding:0 1rem;max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#callov .st{font-size:1rem;color:rgba(255,255,255,.75);margin-top:.35rem;font-weight:500}
#callov .btns{margin-top:auto;width:100%;display:flex;justify-content:space-around;padding:0 2.4rem 4.2rem}
.cbtn{display:flex;flex-direction:column;align-items:center;gap:.6rem;font-size:.76rem;font-weight:500;cursor:pointer}
.cbtn i{width:4.4rem;height:4.4rem;border-radius:50%;display:flex;align-items:center;justify-content:center;box-shadow:0 .5rem 1.4rem rgba(0,0,0,.35)}
.cbtn i svg{width:2.1rem;height:2.1rem;fill:#fff}
.cbtn.red i{background:var(--red)}.cbtn.green i{background:var(--green);animation:ringpulse 1.2s ease-in-out infinite}
@keyframes ringpulse{0%,100%{transform:scale(1)}50%{transform:scale(1.08)}}
#callov .mini{display:flex;gap:1.6rem;margin-top:2.4rem}
#callov .mini .circ{width:3.6rem;height:3.6rem;opacity:.7}

/* ---------- Centre de controle ---------- */
#grab{position:absolute;right:1.15rem;top:.35rem;width:3.6rem;height:2.9rem;z-index:82;cursor:pointer;display:flex;align-items:flex-start;justify-content:center;padding-top:.28rem}
#grab i{width:2.1rem;height:.28rem;border-radius:.2rem;background:rgba(255,255,255,.55);transition:all .15s ease}
#grab:hover i{background:#fff;width:2.4rem}
body.locked #grab{display:none}
#cc{position:absolute;left:0;top:0;right:0;bottom:0;z-index:78;display:none}
#cc.show{display:block}
#cc .ccdim{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(0,0,0,.45);animation:fade .2s ease}
#cc .ccpanel{position:absolute;left:.7rem;right:.7rem;top:.7rem;border-radius:2rem;padding:1rem;background:rgba(40,40,46,.72);backdrop-filter:blur(34px) saturate(180%);-webkit-backdrop-filter:blur(34px) saturate(180%);border:1px solid var(--gstroke);box-shadow:0 1rem 2.4rem rgba(0,0,0,.45);animation:ccIn .28s cubic-bezier(.2,.9,.3,1.08)}
@keyframes ccIn{from{opacity:0;transform:translateY(-1.2rem)}to{opacity:1;transform:none}}
#cc h4{font-size:.68rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:rgba(255,255,255,.55);margin:.2rem .3rem .7rem}
.cctiles{display:grid;grid-template-columns:repeat(2,1fr);gap:.6rem}
.cctile{display:flex;align-items:center;gap:.6rem;padding:.8rem .8rem;border-radius:1.1rem;background:rgba(255,255,255,.10);cursor:pointer;transition:background .15s ease}
.cctile:active{background:rgba(255,255,255,.2)}
.cctile.on{background:var(--blue)}
.cctile .ci{width:2.2rem;height:2.2rem;border-radius:50%;background:rgba(255,255,255,.16);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.cctile.on .ci{background:rgba(255,255,255,.22)}
.cctile .ci svg{width:1.1rem;height:1.1rem;fill:#fff}
.cctile b{display:block;font-size:.8rem;font-weight:700}
.cctile span{display:block;font-size:.68rem;color:rgba(255,255,255,.65)}
.cctile.wide{grid-column:span 2}
#cc .ccdrop{margin-top:.6rem;background:rgba(0,0,0,.28);border-radius:1.1rem;padding:.7rem;max-height:20rem;overflow-y:auto}
.ccrow{display:flex;align-items:center;gap:.7rem;padding:.55rem .6rem;border-radius:.8rem;cursor:pointer}
.ccrow:active{background:rgba(255,255,255,.12)}
.ccrow .av{width:2.2rem;height:2.2rem;font-size:.85rem}
.ccrow .t{flex:1;min-width:0}
.ccrow b{display:block;font-size:.88rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ccrow span{display:block;font-size:.7rem;color:rgba(255,255,255,.6)}
.ccnone{padding:1.2rem .6rem;text-align:center;font-size:.8rem;color:rgba(255,255,255,.6);font-weight:600}

/* ---------- Carte de visite et avatars ---------- */
.av img{width:100%;height:100%;border-radius:50%;object-fit:cover;display:block}
.mecard{display:flex;align-items:center;gap:.8rem;padding:.8rem .9rem;background:var(--card);border-radius:1rem;cursor:pointer;margin-bottom:.2rem}
.mecard:active{background:var(--card2)}
.mecard .av{width:3.2rem;height:3.2rem;font-size:1.2rem;background:linear-gradient(160deg,#ffb155,#ff4d6d)}
.mecard .t{flex:1;min-width:0}
.mecard b{display:block;font-size:1.05rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mecard span{display:block;font-size:.78rem;color:var(--grey)}
.cardhero{display:flex;flex-direction:column;align-items:center;gap:.55rem;padding:1rem 0 .4rem}
.cardhero .av{width:7rem;height:7rem;font-size:2.6rem;background:linear-gradient(160deg,#8e8e93,#48484a)}
.cardhero .edit{font-size:.82rem;color:var(--blue);font-weight:600;cursor:pointer}
.avedit{position:absolute;right:0;bottom:.15rem;width:2.1rem;height:2.1rem;border-radius:50%;background:var(--blue);border:.18rem solid #000;display:flex;align-items:center;justify-content:center}
.avedit svg{width:1rem;height:1rem;fill:#fff}
.pickgrid{display:grid;grid-template-columns:repeat(4,1fr);gap:.3rem;margin-top:.5rem}
.pickgrid .ph{position:relative;padding-top:100%;border-radius:.5rem;overflow:hidden;background:#151517;cursor:pointer}
.pickgrid .ph img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.pickgrid .ph.on{outline:.18rem solid var(--blue);outline-offset:-.18rem}
.pickgrid .ph.none{background:var(--card2)}
.pickgrid .ph.none span{position:absolute;left:0;top:50%;width:100%;transform:translateY(-50%);text-align:center;font-size:.6rem;font-weight:700;letter-spacing:.06em;color:var(--grey)}

/* ---------- Banniere ---------- */
#banner{position:absolute;left:.7rem;right:.7rem;top:.55rem;z-index:75;transform:translateY(-130%);transition:transform .35s cubic-bezier(.3,1.1,.4,1);cursor:pointer}
#banner.show{transform:none}
#banner .notif{background:rgba(40,40,44,.72)}

/* ---------- Pop-up ---------- */
#alert{position:absolute;left:0;top:0;right:0;bottom:0;z-index:90;display:none;align-items:center;justify-content:center;background:rgba(0,0,0,.45)}
#alert.show{display:flex;animation:fade .2s ease}
#alert .box{width:16.5rem;background:rgba(40,40,44,.92);backdrop-filter:blur(30px);-webkit-backdrop-filter:blur(30px);border-radius:1.2rem;overflow:hidden;text-align:center;animation:pop .2s ease}
#alert .box .m{padding:1.2rem 1rem .9rem}
#alert .box h3{font-size:1.05rem;font-weight:700}#alert .box p{font-size:.82rem;color:rgba(255,255,255,.75);margin-top:.35rem;line-height:1.35}
#alert .box input{width:100%;margin-top:.8rem;background:rgba(0,0,0,.35);border:1px solid rgba(255,255,255,.14);border-radius:.55rem;padding:.5rem .6rem;font-size:1rem;outline:0;color:#fff;text-align:center;letter-spacing:.02em}
#alert .box input.bad{border-color:var(--red)}
#alert .box .alerr{min-height:1.1rem;margin-top:.45rem;font-size:.76rem;font-weight:700;color:var(--red)}
#alert .box .prev{display:flex;align-items:center;gap:.7rem;margin-top:.9rem;padding:.6rem;background:rgba(255,255,255,.07);border-radius:.7rem;text-align:left}
#alert .box .prev img{width:3.2rem;height:3.2rem;border-radius:.5rem;object-fit:cover;flex-shrink:0}
#alert .box .prev .av{width:3.2rem;height:3.2rem}
#alert .box .prev b{display:block;font-size:.9rem}
#alert .box .modinfo{margin-top:.8rem;text-align:left}
#alert .box .modline{display:flex;align-items:center;gap:.5rem;padding:.5rem .6rem;border-radius:.6rem;background:rgba(255,255,255,.07);margin-bottom:.35rem}
#alert .box .modline[data-act]{cursor:pointer}
#alert .box .modline[data-act]:active{background:rgba(255,255,255,.16)}
#alert .box .modline span{font-size:.68rem;font-weight:700;letter-spacing:.06em;text-transform:uppercase;color:rgba(255,255,255,.5);width:4.6rem;flex-shrink:0}
#alert .box .modline b{flex:1;min-width:0;font-size:.8rem;font-weight:600;word-break:break-all;display:block}
#alert .box .modline svg{width:.9rem;height:.9rem;fill:rgba(255,255,255,.45);flex-shrink:0}
#alert .box .prev span{display:block;font-size:.75rem;color:rgba(255,255,255,.7)}
#alert .box .bb{display:flex;border-top:1px solid rgba(255,255,255,.12)}
#alert .box .bb button{flex:1;padding:.8rem;font-size:1rem;color:var(--blue);border-right:1px solid rgba(255,255,255,.12)}
#alert .box .bb button:last-child{border-right:0;font-weight:700}
#alert .box .bb button.red{color:var(--red)}
.app .icw{position:relative}
.badge{z-index:2}
.notif .nx{width:1.45rem;height:1.45rem;border-radius:50%;background:rgba(255,255,255,.22);display:flex;align-items:center;justify-content:center;flex-shrink:0;align-self:center;cursor:pointer;font-style:normal}
.notif .nx svg{width:.72rem;height:.72rem;stroke:#fff;stroke-width:2.6;fill:none;stroke-linecap:round}
#banner .notif .nx{display:none}
.tab{position:relative}
.tab .tn{position:absolute;top:-.2rem;left:calc(50% + .35rem);min-width:1.1rem;height:1.1rem;padding:0 .3rem;border-radius:.55rem;background:#ff3b30;color:#fff;font-size:.62rem;font-weight:700;display:flex;align-items:center;justify-content:center;font-style:normal}
.compose .attach{width:2.35rem;height:2.35rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;flex-shrink:0;cursor:pointer}
.compose .attach svg{width:1.15rem;height:1.15rem;fill:var(--blue)}
.compose .attach.on{background:var(--blue)}.compose .attach.on svg{fill:#fff}
.pickstrip{position:absolute;left:0;right:0;bottom:4.55rem;padding:.55rem .8rem;background:rgba(0,0,0,.85);display:flex;gap:.5rem;overflow-x:auto;z-index:6;border-top:1px solid var(--sep)}
.pickstrip .ph{width:4.4rem;height:4.4rem;border-radius:.7rem;overflow:hidden;flex-shrink:0;background:#222;cursor:pointer}
.pickstrip .ph img{width:100%;height:100%;object-fit:cover;display:block}
.pickstrip .none{font-size:.8rem;color:var(--grey);padding:.4rem .2rem}
.snrow .newchat{color:var(--blue);font-weight:700}
.snrow .dotchat{width:.62rem;height:.62rem;border-radius:.14rem;background:var(--blue);flex-shrink:0}
#callov .mini .circ.on{background:#fff;opacity:1}
#callov .mini .circ.on svg{fill:#111}
#abody.convfull{padding:0 1rem;overflow:hidden;display:flex;flex-direction:column}
#abody.convfull>div{flex:1;min-height:0;display:flex;flex-direction:column}
.convscroll{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden}
#abody.convfull .compose{position:static;margin:0 -1rem;flex-shrink:0}
.stitem .th[data-act]{cursor:pointer}
#wprev{position:absolute;left:0;top:0;right:0;bottom:0;z-index:80;background:#000 center/cover no-repeat;display:none}
#wprev.show{display:block}
#wprev .wpdate{position:absolute;left:0;right:0;top:3.7rem;text-align:center;font-size:1rem;font-weight:600;text-shadow:0 .1rem .5rem rgba(0,0,0,.45)}
#wprev .wpclock{position:absolute;left:0;right:0;top:5rem;text-align:center;font-size:4.6rem;font-weight:700;letter-spacing:-.05em;text-shadow:0 .2rem 1rem rgba(0,0,0,.45)}
#wprev .wpname{position:absolute;left:1rem;right:1rem;bottom:8.4rem;text-align:center;font-size:.9rem;font-weight:600;background:rgba(0,0,0,.5);border-radius:1rem;padding:.55rem .8rem}
#wprev .wpbtns{position:absolute;left:1rem;right:1rem;bottom:3rem;display:flex;gap:.6rem}
#wprev .wpbtns .btn{flex:1;text-align:center;padding:.85rem;border-radius:1rem;font-weight:700;cursor:pointer}
.picksheet{flex-shrink:0;margin:0 -1rem;max-height:52%;display:flex;flex-direction:column;background:#0d0d0f;border-top:1px solid var(--sep)}
.pkhead{display:flex;align-items:center;gap:.5rem;padding:.6rem .85rem .45rem;flex-shrink:0}
.pkhead svg{width:1rem;height:1rem;fill:var(--blue);flex-shrink:0}
.pkhead b{font-size:.88rem;font-weight:700}
.pkhead span{flex:1;min-width:0;font-size:.7rem;color:var(--grey);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pkhead i{width:1.6rem;height:1.6rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;flex-shrink:0;cursor:pointer;font-style:normal}
.pkhead i svg{width:.7rem;height:.7rem;fill:none;stroke:#fff;stroke-width:2.4;stroke-linecap:round}
.pkgrid{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;display:grid;grid-template-columns:repeat(3,1fr);gap:.22rem;padding:0 .22rem .5rem}
.pkgrid .ph{position:relative;padding-top:100%;overflow:hidden;background:#151517;cursor:pointer}
.pkgrid .ph img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.pkgrid .ph:active img{opacity:.6}
.pknone{padding:1.4rem 1rem;text-align:center;font-size:.85rem;color:var(--grey)}
.pknone small{font-weight:400;opacity:.8}
.bub{position:relative}
.reacts{position:absolute;top:-.72rem;right:.35rem;display:flex;align-items:center;gap:.04rem;
  background:var(--card2);border:1px solid rgba(255,255,255,.16);border-radius:1rem;
  padding:.04rem .3rem;font-size:.72rem;line-height:1.45;white-space:nowrap}
.bub.me .reacts{right:auto;left:.35rem}
.reacts.mine{background:var(--blue);border-color:transparent}
.reacts i{font-style:normal}
.reacts b{font-size:.6rem;font-weight:700;margin-left:.12rem;opacity:.85}
#reactbar{position:absolute;z-index:90;display:none;gap:.1rem;padding:.3rem .45rem;border-radius:1.5rem;
  background:rgba(44,44,48,.97);border:1px solid var(--gstroke);box-shadow:0 .5rem 1.5rem rgba(0,0,0,.5)}
#reactbar.show{display:flex}
#reactbar i{font-style:normal;font-size:1.2rem;line-height:1;padding:.18rem .22rem;border-radius:50%;cursor:pointer}
#reactbar i.on{background:var(--blue)}
</style>
</head>
<body class="locked">
<div id="phone">
  <div class="vol" style="top:9rem;height:1.6rem"></div>
  <div class="vol" style="top:11.6rem"></div>
  <div class="vol" style="top:15.2rem"></div>
  <div id="power" data-act="power" title="Ranger le téléphone"></div>
  <div id="screen">
    <div id="wall"></div>

    <div id="status"><div class="l" id="stTime" data-act="clocktap">--:--</div><div class="r"><div class="sig" id="stSig"><i style="height:30%"></i><i style="height:50%"></i><i style="height:75%"></i><i style="height:100%"></i></div><span class="net" id="stNet">5G</span><div class="bat"><i id="batFill" style="width:100%"></i></div></div></div>
    <div id="island"><img class="ic" id="islIco" alt=""><div class="txt" id="islTxt"></div><div class="cam"></div></div>

    <div id="lock" data-act="unlock">
      <div class="date" id="lkDate"></div>
      <div class="time" id="lkTime">--:--</div>
      <div class="notifs" id="lkNotifs"></div>
      <div class="bottom">
        <div class="circ" data-act="flash" title="Lampe torche"><svg viewBox="0 0 384 512"><path d="M96 24C96 10.7 106.7 0 120 0h144c13.3 0 24 10.7 24 24v56H96V24zm0 104h192v24c0 11.3 3.9 22.2 11.1 30.9L320 208v264c0 22.1-17.9 40-40 40H104c-22.1 0-40-17.9-40-40V208l20.9-25.1c7.2-8.7 11.1-19.6 11.1-30.9v-24zm96 112a40 40 0 1 0 0 80 40 40 0 1 0 0-80z"/></svg></div>
        <div class="circ" data-act="lockcam" title="Appareil photo"><svg viewBox="0 0 512 512"><path d="M149.1 64.8 138.7 96H64c-35.3 0-64 28.7-64 64v256c0 35.3 28.7 64 64 64h384c35.3 0 64-28.7 64-64V160c0-35.3-28.7-64-64-64h-74.7l-10.4-31.2C356.4 45.2 338.1 32 317.4 32H194.6c-20.7 0-39 13.2-45.5 32.8zM256 192a96 96 0 1 1 0 192 96 96 0 1 1 0-192z"/></svg></div>
      </div>
      <div class="hint">Appuyez pour déverrouiller</div>
    </div>

    <div id="home">
      <div class="grid" id="grid"></div>
      <div id="dots"><i class="on"></i><i></i></div>
      <div id="dock"></div>
    </div>

    <div id="app">
      <div id="ahead"></div>
      <div id="abody"></div>
      <div id="atabs"></div>
    </div>

    <div id="callov">
      <div class="av big" id="cvAv"></div>
      <div class="who" id="cvWho"></div>
      <div class="st" id="cvSt"></div>
      <div class="mini"><div class="circ" id="cvMute" data-act="cmute" data-tip="Couper le micro"><svg viewBox="0 0 384 512"><path d="M192 0C139 0 96 43 96 96v160c0 53 43 96 96 96s96-43 96-96V96c0-53-43-96-96-96zM64 216c0-13.3-10.7-24-24-24s-24 10.7-24 24v40c0 89.1 66.2 162.7 152 174.4V464H120c-13.3 0-24 10.7-24 24s10.7 24 24 24h144c13.3 0 24-10.7 24-24s-10.7-24-24-24h-48v-33.6c85.8-11.7 152-85.3 152-174.4v-40c0-13.3-10.7-24-24-24s-24 10.7-24 24v40c0 70.7-57.3 128-128 128S64 326.7 64 256v-40z"/></svg></div><div class="circ" id="cvSpk" data-act="cspk" data-tip="Haut-parleur"><svg viewBox="0 0 640 512"><path d="M533.6 32.5C598.5 85.3 640 165.8 640 256s-41.5 170.8-106.4 223.5c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C557.5 398.2 592 331.2 592 256s-34.5-142.2-88.7-186.3c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zM473.1 107c43.2 35.2 70.9 88.9 70.9 149s-27.7 113.8-70.9 149c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C475.3 341.3 496 301.1 496 256s-20.7-85.3-53.2-111.8c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zm-60.5 74.5C434.1 199.1 448 225.9 448 256s-13.9 56.9-35.4 74.5c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C393.1 284.4 400 271 400 256s-6.9-28.4-17.7-37.3c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zM301.1 34.8C312.6 40 320 51.4 320 64v384c0 12.6-7.4 24-18.9 29.2s-25 3.1-34.4-5.3L131.8 352H64c-35.3 0-64-28.7-64-64v-64c0-35.3 28.7-64 64-64h67.8L266.7 40.1c9.4-8.4 22.9-10.4 34.4-5.3z"/></svg></div></div>
      <div class="btns" id="cvBtns"></div>
    </div>

    <div id="grab" data-act="cc"><i></i></div>
    <div id="cc"><div class="ccdim" data-act="ccclose"></div><div class="ccpanel" id="ccBody"></div></div>
    <div id="snview"></div>
    <div id="banner" data-act="banner"></div>
    <div id="alert"></div>
    <div id="hbar" data-act="home"></div>
  </div>
</div>

]==]

