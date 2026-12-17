-- oink.industries
-- lua source: addons/sunseteasy_discord_lua/lua/autorun/client/sunset_discord_client.lua
-- =====================================================================
--  Sunset EasyRP — Liaison Discord — CLIENT (UI DHTML)
--
--  Pop-up "Rejoins le Discord" + écran de confirmation "Récompense reçue",
--  et les notifications des paliers de Suncoins (toutes les 30 min).
--  L'interface est rendue en HTML/CSS/JS dans un panel DHTML (même pattern
--  et même style que le menu F4 : navy + dégradé orange→corail, Plus Jakarta
--  Sans). Le panel Lua plein écran ne sert qu'à porter le DHTML et le focus.
--
--  Communication :
--    - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture (__PAYLOAD__),
--                  + petits ordres via QueueJavascript (switch reward / close).
--    - JS -> Lua : interface "gmod" (DHTML:AddFunction).
--
--  Clients 32 bits (ou "sunset_ui_lua 1") : le même pop-up est dessiné en
--  Lua pur avec le kit SunsetUI (section "Version Lua" plus bas), car le
--  Chromium du DHTML fait crasher le jeu faute de mémoire.
--
--  Ce fichier n'envoie RIEN au serveur : il ne fait qu'afficher. Tous les gains
--  sont décidés et appliqués côté serveur (cf. sunset_discord_server.lua).
-- =====================================================================

local CFG  = SunsetDiscord.Config
local NET  = SunsetDiscord.Net
local TICK = SunsetDiscord.Tick
local T    = SunsetDiscord.Theme

-- Sons UI joués depuis le JS (whitelist : le JS n'envoie qu'une clé)
local tUISounds = {
    click  = "garrysmod/ui_click.wav",
    hover  = "garrysmod/ui_hover.wav",
    reward = "garrysmod/content_downloaded.wav",
}

-- Construit le payload envoyé au JS (mode = "join", "back", "wait" ou "reward")
local function BuildPayload(sMode)
    return {
        mode       = sMode or "join",
        backSub    = "toutes les " .. CFG.SunCoinEvery .. " de jeu — EN PAUSE",
        backWarn   = "Tu n'es plus membre du Discord, donc tes Suncoins ne tombent plus. " ..
                     "Tes " .. CFG.RewardLabel .. " déjà reçus, eux, te restent.",
        backInfo   = "Reviens sur le Discord et les Suncoins repartent tout seuls : " ..
                     "rien à refaire, pas de nouvelle vérification.",
        server     = CFG.ServerName,
        reward     = CFG.RewardLabel,
        rewardOnce = "une seule fois, à la vérification",
        coin       = "+" .. CFG.SunCoinLabel,
        coinEvery  = "toutes les " .. CFG.SunCoinEvery .. " de jeu, à vie",
        warn       = "Tu dois RESTER sur le Discord : si tu le quittes, les Suncoins s'arrêtent immédiatement. " ..
                     "(Les VIP et le staff n'y ont pas droit : ils gagnent déjà des Suncoins avec leur grade.)",
        info       = "La vérification prend 30 secondes : rejoins le Discord puis lie ton compte Steam.",
        waitInfo   = "Pense à lier ton compte Steam sur le Discord : ta récompense s'affichera ici automatiquement dès la vérification validée.",
        rewardNext = "Et ce n'est pas fini : tant que tu restes sur le Discord, tu gagnes " ..
                     CFG.SunCoinLabel .. " toutes les " .. CFG.SunCoinEvery .. " de jeu.",
    }
end

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326; --bg2:#151a33;
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
    --disc:#5865f2; --disc2:#7c83ff;
    --gradDisc:linear-gradient(135deg,#7c83ff,#5865f2 55%,#4752e0);
    --gradGold:linear-gradient(135deg,#ffe49a,#ffc24b 50%,#f5a623);
    --gradGreen:linear-gradient(135deg,#5bf0c0,#2ee6a8 60%,#1fc78f);
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{flex-shrink:0}
button{font-family:inherit;cursor:pointer;outline:none}

/* ---------- Fond / dim ---------- */
#dim{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 42%,rgba(10,13,28,.55),rgba(4,6,14,.85));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
body.closing #dim{animation:dimOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}

/* ---------- Carte ---------- */
#card{position:absolute;left:50%;top:50%;width:25.5rem;transform:translate(-50%,-50%);
    background:linear-gradient(165deg,#161d3c 0%,#0f1228 55%,#140f24 100%);
    border:1px solid var(--stroke);border-radius:1.5rem;overflow:hidden;
    box-shadow:0 2.5rem 6rem rgba(0,0,0,.6);padding:2.4rem 2.1rem 1.8rem;
    animation:popIn .42s cubic-bezier(.2,.85,.3,1.12) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-46%) scale(.92)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
body.closing #card{animation:popOut .22s ease forwards}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-53%) scale(.95)}}
/* Halos de coin (orange + blurple discord), comme la fenêtre du F4 */
#card:before{content:'';position:absolute;width:22rem;height:22rem;left:-9rem;top:-11rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#card:after{content:'';position:absolute;width:24rem;height:24rem;right:-11rem;bottom:-13rem;background:radial-gradient(circle,rgba(88,101,242,.18),transparent 65%);pointer-events:none}
#accent{position:absolute;left:0;top:0;right:0;height:.32rem;background:var(--grad)}

#closeBtn{position:absolute;top:1.05rem;right:1.05rem;width:2.1rem;height:2.1rem;border-radius:.6rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;transition:all .15s;z-index:5}
#closeBtn svg{width:1rem;height:1rem}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

/* ---------- Écrans ---------- */
.screen{display:none;flex-direction:column;align-items:center;text-align:center;position:relative;z-index:2}
#card[data-mode="join"] #joinScreen{display:flex}
#card[data-mode="back"] #backScreen{display:flex}
#card[data-mode="wait"] #waitScreen{display:flex}
#card[data-mode="reward"] #rewardScreen{display:flex}

/* Entrée staggerée des enfants */
.an{opacity:0;animation:rise .5s cubic-bezier(.2,.8,.3,1) forwards}
@keyframes rise{from{opacity:0;transform:translateY(.7rem)}to{opacity:1;transform:translateY(0)}}
.an.d1{animation-delay:.05s}.an.d2{animation-delay:.10s}.an.d3{animation-delay:.16s}
.an.d4{animation-delay:.22s}.an.d5{animation-delay:.28s}.an.d6{animation-delay:.34s}

/* ---------- Hero (icône Discord) ---------- */
.hero{width:4.7rem;height:4.7rem;border-radius:1.35rem;background:var(--gradDisc);display:flex;align-items:center;justify-content:center;box-shadow:0 .9rem 1.9rem rgba(88,101,242,.5);margin-bottom:1.15rem;position:relative}
.hero svg{width:2.55rem;height:2.55rem;color:#fff}
.hero:after{content:'';position:absolute;inset:-.42rem;border-radius:1.7rem;border:1px solid rgba(124,131,255,.45);animation:halo 2.6s ease-in-out infinite}
@keyframes halo{0%,100%{opacity:.55;transform:scale(1)}50%{opacity:.12;transform:scale(1.13)}}
/* Variante « tu es parti » : orange/corail au lieu du blurple, pour signaler la perte */
.hero.sad{background:var(--grad);box-shadow:0 .9rem 1.9rem rgba(255,99,79,.45)}
.hero.sad:after{border-color:rgba(255,122,72,.5)}

h1{font-size:1.55rem;font-weight:800;line-height:1.15;letter-spacing:-.01em}
h1 .g{background:var(--grad);-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent}
.server{margin-top:.4rem;font-size:.74rem;font-weight:800;letter-spacing:.2em;text-transform:uppercase;color:var(--muted)}

.rwLabel{margin:1.25rem 0 .55rem;font-size:.72rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:var(--muted2)}

/* ---------- Tuiles récompense ---------- */
.tile{width:100%;border-radius:1.05rem;background:var(--gradGold);padding:1.6px;box-shadow:0 .7rem 1.7rem rgba(245,166,35,.24)}
.tile+.tile{margin-top:.6rem}
.tileIn{border-radius:.96rem;background:linear-gradient(180deg,#1a1f3e,#141733);padding:1.05rem 1rem;display:flex;align-items:center;justify-content:center;gap:.65rem}
.tileIn .gift{width:1.55rem;height:1.55rem;color:var(--gold)}
.amt{font-size:2.05rem;font-weight:800;letter-spacing:-.01em;background:var(--gradGold);-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent;white-space:nowrap}

/* Variante « ligne » : icône à gauche, valeur + sous-titre empilés */
.tileIn.row{justify-content:flex-start;gap:.85rem;padding:.9rem 1.05rem}
.tileIn.row .ico{width:1.9rem;height:1.9rem}
.tileTxt{display:flex;flex-direction:column;align-items:flex-start;line-height:1.12}
.tileTxt .amt{font-size:1.5rem}
.tileSub{margin-top:.18rem;font-size:.72rem;font-weight:700;color:var(--muted);letter-spacing:.01em}

/* Tuile Suncoins : liseré orange (≠ or des 200k) */
.tile.coin{background:var(--grad);box-shadow:0 .7rem 1.7rem rgba(255,99,79,.22)}
.tile.coin .ico{color:var(--acc1)}
.tile.coin .amt{background:var(--grad);-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent}

/* ---------- Avertissement « reste sur le Discord » ---------- */
.warn{width:100%;margin-top:.75rem;display:flex;align-items:flex-start;gap:.6rem;text-align:left;
    background:rgba(255,93,108,.09);border:1px solid rgba(255,93,108,.28);border-radius:.75rem;padding:.65rem .8rem}
.warn svg{width:1.05rem;height:1.05rem;color:var(--red);margin-top:.06rem}
.warn span{font-size:.75rem;line-height:1.42;font-weight:600;color:#ffc7cd}

/* ---------- Stepper ---------- */
.steps{width:100%;margin-top:.9rem;display:flex;flex-direction:column;gap:.45rem}
.step{display:flex;align-items:center;gap:.7rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:.55rem .75rem;font-size:.8rem;font-weight:700;color:var(--txt);text-align:left}
.step .num{width:1.5rem;height:1.5rem;flex-shrink:0;border-radius:50%;background:var(--card2);border:1px solid var(--stroke2);display:flex;align-items:center;justify-content:center;font-size:.72rem;font-weight:800;color:var(--acc1)}
.step svg{width:1rem;height:1rem;color:var(--muted2);margin-left:auto}

/* ---------- Boutons ---------- */
.cta{width:100%;height:3.15rem;border:none;border-radius:.9rem;font-weight:800;font-size:.98rem;color:#fff;display:flex;align-items:center;justify-content:center;gap:.6rem;transition:transform .12s ease,filter .15s ease}
.cta svg{width:1.25rem;height:1.25rem}
.cta:active{transform:scale(.98)}
.cta.join{margin-top:1.1rem;background:var(--grad);box-shadow:0 .8rem 1.7rem rgba(255,99,79,.42)}
.cta.join:hover{filter:brightness(1.1)}
.cta.ok{margin-top:1.3rem;background:var(--grad);box-shadow:0 .8rem 1.7rem rgba(255,99,79,.42)}
.cta.ok:hover{filter:brightness(1.1)}

.info{margin-top:.8rem;font-size:.75rem;line-height:1.5;color:var(--muted);font-weight:500;max-width:21rem}

/* ---------- Écran récompense ---------- */
.checkWrap{position:relative;width:6rem;height:6rem;display:flex;align-items:center;justify-content:center;margin-bottom:1.2rem}
.check{width:5rem;height:5rem;border-radius:50%;background:radial-gradient(circle at 50% 38%,rgba(46,230,168,.28),rgba(46,230,168,.05));border:2px solid rgba(46,230,168,.55);display:flex;align-items:center;justify-content:center;box-shadow:0 0 2.2rem rgba(46,230,168,.35);animation:pop .5s cubic-bezier(.2,.9,.3,1.5) both}
.check svg{width:2.5rem;height:2.5rem;color:var(--green)}
@keyframes pop{0%{transform:scale(0)}60%{transform:scale(1.12)}100%{transform:scale(1)}}
.ring{position:absolute;inset:0;border-radius:50%;border:2px solid rgba(46,230,168,.5);opacity:0}
#card[data-mode="reward"] .ring{animation:ring 1s ease-out .15s forwards}
#card[data-mode="reward"] .ring.r2{animation-delay:.32s}
@keyframes ring{0%{opacity:.6;transform:scale(.6)}100%{opacity:0;transform:scale(1.7)}}
.spark{position:absolute;width:.4rem;height:.4rem;border-radius:50%;opacity:0}
#card[data-mode="reward"] .spark{animation:spark .8s ease-out .2s forwards}
@keyframes spark{0%{opacity:1;transform:translate(0,0) scale(1)}100%{opacity:0;transform:translate(var(--dx),var(--dy)) scale(.3)}}

.subok{margin-top:.85rem;font-size:.84rem;font-weight:600;color:var(--muted)}

/* Bandeau « et maintenant, les Suncoins » sur l'écran de confirmation */
.next{width:100%;margin-top:.9rem;display:flex;align-items:flex-start;gap:.6rem;text-align:left;
    background:rgba(255,177,85,.09);border:1px solid rgba(255,177,85,.3);border-radius:.75rem;padding:.7rem .85rem}
.next svg{width:1.15rem;height:1.15rem;color:var(--acc1);margin-top:.05rem}
.next span{font-size:.76rem;line-height:1.45;font-weight:600;color:#ffdcb8}

/* ---------- Écran attente (loader) ---------- */
.loaderWrap{position:relative;width:5.4rem;height:5.4rem;display:flex;align-items:center;justify-content:center;margin-bottom:1.15rem}
.loaderWrap .loader{position:absolute;inset:0;border-radius:50%;border:.28rem solid rgba(124,131,255,.18);border-top-color:var(--disc2);animation:spin 1s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}
.loaderWrap .lico{width:2.3rem;height:2.3rem;color:var(--disc2);display:flex;align-items:center;justify-content:center}
.loaderWrap .lico svg{width:2.3rem;height:2.3rem}
.waitNote{margin-top:1.05rem;font-size:.78rem;line-height:1.5;color:var(--muted);font-weight:600;max-width:21rem}
</style>
</head>
<body>
<div id="dim"></div>
<div id="card" data-mode="join">
    <div id="accent"></div>
    <button id="closeBtn" title="Fermer"></button>

    <!-- ===== Écran 1 : Rejoindre le Discord ===== -->
    <div class="screen" id="joinScreen">
        <div class="hero an" id="heroIco"></div>
        <h1 class="an d1">Rejoins le <span class="g">Discord</span></h1>
        <div class="server an d1" id="serverName"></div>

        <div class="rwLabel an d2">Tes récompenses</div>
        <div class="tile an d2">
            <div class="tileIn row">
                <span class="ico" id="giftIco"></span>
                <span class="tileTxt">
                    <span class="amt amtJoin"></span>
                    <span class="tileSub" id="joinOnce"></span>
                </span>
            </div>
        </div>
        <div class="tile coin an d3">
            <div class="tileIn row">
                <span class="ico" id="coinIco"></span>
                <span class="tileTxt">
                    <span class="amt amtCoin"></span>
                    <span class="tileSub coinEvery"></span>
                </span>
            </div>
        </div>

        <div class="warn an d3"><span id="warnIco"></span><span class="warnTxt"></span></div>

        <div class="steps an d4">
            <div class="step"><span class="num">1</span>Rejoins le serveur Discord<span id="step1Ico"></span></div>
            <div class="step"><span class="num">2</span>Lie ton compte Steam<span id="step2Ico"></span></div>
        </div>

        <button class="cta join an d5" id="joinBtn"></button>
        <p class="info an d6" id="joinInfo"></p>
    </div>

    <!-- ===== Écran 1 bis : Déjà payé mais parti du Discord ===== -->
    <div class="screen" id="backScreen">
        <div class="hero sad an" id="backIco"></div>
        <h1 class="an d1">Reviens sur le <span class="g">Discord</span>&nbsp;!</h1>
        <div class="server an d1" id="serverName2"></div>

        <div class="rwLabel an d2">Ce que tu rates en ce moment</div>
        <div class="tile coin an d2">
            <div class="tileIn row">
                <span class="ico" id="coinIco4"></span>
                <span class="tileTxt">
                    <span class="amt amtCoin"></span>
                    <span class="tileSub" id="backSub"></span>
                </span>
            </div>
        </div>

        <div class="warn an d3"><span id="warnIco4"></span><span id="backWarn"></span></div>

        <button class="cta join an d4" id="backBtn"></button>
        <p class="info an d5" id="backInfo"></p>
    </div>

    <!-- ===== Écran 1.5 : En attente de la récompense ===== -->
    <div class="screen" id="waitScreen">
        <div class="loaderWrap an">
            <div class="loader"></div>
            <div class="lico" id="waitIco"></div>
        </div>
        <h1 class="an d1">Patiente un <span class="g">instant</span>&nbsp;!</h1>
        <div class="subok an d1">Encore ~1 minute, le temps de recevoir ta récompense.</div>

        <div class="rwLabel an d2">Tes récompenses arrivent ici</div>
        <div class="tile an d2">
            <div class="tileIn row">
                <span class="ico" id="giftIco3"></span>
                <span class="tileTxt">
                    <span class="amt amtJoin"></span>
                    <span class="tileSub" id="waitOnce"></span>
                </span>
            </div>
        </div>
        <div class="tile coin an d3">
            <div class="tileIn row">
                <span class="ico" id="coinIco3"></span>
                <span class="tileTxt">
                    <span class="amt amtCoin"></span>
                    <span class="tileSub coinEvery"></span>
                </span>
            </div>
        </div>

        <div class="warn an d3"><span id="warnIco3"></span><span class="warnTxt"></span></div>

        <p class="waitNote an d4" id="waitNote"></p>
    </div>

    <!-- ===== Écran 2 : Récompense reçue ===== -->
    <div class="screen" id="rewardScreen">
        <div class="checkWrap an">
            <div class="ring"></div><div class="ring r2"></div>
            <div class="check" id="checkIco"></div>
        </div>
        <h1 class="an d1">Récompense reçue&nbsp;!</h1>
        <div class="subok an d1">Merci d'avoir rejoint le Discord.</div>

        <div class="rwLabel an d2">Ajoutés à ton compte en jeu</div>
        <div class="tile an d2">
            <div class="tileIn">
                <span class="gift" id="giftIco2"></span>
                <span class="amt" id="amtReward"></span>
            </div>
        </div>

        <div class="next an d3"><span id="coinIco2"></span><span class="nextTxt"></span></div>
        <div class="warn an d4"><span id="warnIco2"></span><span class="warnTxt"></span></div>

        <button class="cta ok an d5" id="okBtn">Parfait, merci&nbsp;!</button>
    </div>
</div>

<script>
var DATA = __PAYLOAD__;

/* ---------- Icônes ---------- */
var ICONS = {
    discord:'<svg viewBox="0 0 24 24" fill="currentColor"><path d="M20.317 4.369a19.79 19.79 0 0 0-4.885-1.515.074.074 0 0 0-.079.037c-.21.375-.444.864-.608 1.249a18.27 18.27 0 0 0-5.487 0 12.6 12.6 0 0 0-.617-1.25.077.077 0 0 0-.079-.036A19.736 19.736 0 0 0 3.677 4.369a.07.07 0 0 0-.032.027C.533 9.046-.32 13.58.099 18.057a.082.082 0 0 0 .031.057 19.9 19.9 0 0 0 5.993 3.03.078.078 0 0 0 .084-.028 14.09 14.09 0 0 0 1.226-1.994.076.076 0 0 0-.041-.106 13.1 13.1 0 0 1-1.872-.892.077.077 0 0 1-.008-.128 10.2 10.2 0 0 0 .372-.292.074.074 0 0 1 .077-.01c3.928 1.793 8.18 1.793 12.061 0a.074.074 0 0 1 .078.01c.12.098.246.198.373.292a.077.077 0 0 1-.006.127 12.3 12.3 0 0 1-1.873.892.077.077 0 0 0-.041.107c.36.698.772 1.362 1.225 1.993a.076.076 0 0 0 .084.028 19.84 19.84 0 0 0 6.002-3.03.077.077 0 0 0 .032-.054c.5-5.177-.838-9.674-3.549-13.66a.061.061 0 0 0-.031-.03zM8.02 15.331c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.956-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.956 2.418-2.157 2.418zm7.975 0c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.955-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.946 2.418-2.157 2.418z"/></svg>',
    gift:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 12 20 22 4 22 4 12"/><rect x="2" y="7" width="20" height="5"/><line x1="12" y1="22" x2="12" y2="7"/><path d="M12 7H7.5a2.5 2.5 0 0 1 0-5C11 2 12 7 12 7z"/><path d="M12 7h4.5a2.5 2.5 0 0 0 0-5C13 2 12 7 12 7z"/></svg>',
    coin:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.4"/><circle cx="12" cy="12" r="3.9"/><line x1="12" y1="1.2" x2="12" y2="3.2"/><line x1="12" y1="20.8" x2="12" y2="22.8"/><line x1="1.2" y1="12" x2="3.2" y2="12"/><line x1="20.8" y1="12" x2="22.8" y2="12"/></svg>',
    warn:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M10.29 3.86 1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13.4"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>',
    check:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg>',
    x:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>',
    arrow:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="5" y1="12" x2="19" y2="12"/><polyline points="12 5 19 12 12 19"/></svg>'
};

function $(id){return document.getElementById(id);}
function all(sel){return document.querySelectorAll(sel);}
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}

var state={closing:false};

/* ---------- Confettis légers (écran récompense) ---------- */
function buildSparks(){
    var wrap=document.querySelector('#rewardScreen .checkWrap');
    if(!wrap||wrap.dataset.sparks)return;
    wrap.dataset.sparks='1';
    var cols=['#2ee6a8','#ffc24b','#ff7a48','#7c83ff'];
    for(var i=0;i<10;i++){
        var a=(Math.PI*2/10)*i, d=2.6+(i%3)*0.5;
        var s=document.createElement('div');
        s.className='spark';
        s.style.background=cols[i%cols.length];
        s.style.left='50%';s.style.top='50%';
        s.style.setProperty('--dx',(Math.cos(a)*d).toFixed(2)+'rem');
        s.style.setProperty('--dy',(Math.sin(a)*d).toFixed(2)+'rem');
        wrap.appendChild(s);
    }
}

/* ---------- Remplissage du contenu ---------- */
function fill(){
    $('heroIco').innerHTML=ICONS.discord;
    $('giftIco').innerHTML=ICONS.gift;
    $('giftIco2').innerHTML=ICONS.gift;
    $('giftIco3').innerHTML=ICONS.gift;
    $('coinIco').innerHTML=ICONS.coin;
    $('coinIco2').innerHTML=ICONS.coin;
    $('coinIco3').innerHTML=ICONS.coin;
    $('coinIco4').innerHTML=ICONS.coin;
    $('warnIco').innerHTML=ICONS.warn;
    $('warnIco2').innerHTML=ICONS.warn;
    $('warnIco3').innerHTML=ICONS.warn;
    $('warnIco4').innerHTML=ICONS.warn;
    $('backIco').innerHTML=ICONS.discord;
    $('waitIco').innerHTML=ICONS.discord;
    $('waitNote').textContent=DATA.waitInfo||'';
    $('checkIco').innerHTML=ICONS.check;
    $('closeBtn').innerHTML=ICONS.x;
    $('step1Ico').innerHTML=ICONS.arrow;
    $('step2Ico').innerHTML=ICONS.arrow;
    $('serverName').textContent=DATA.server||'';
    $('serverName2').textContent=DATA.server||'';
    $('backSub').textContent=DATA.backSub||'';
    $('backWarn').textContent=DATA.backWarn||'';
    $('backInfo').textContent=DATA.backInfo||'';
    $('backBtn').innerHTML=ICONS.discord+'<span>Revenir sur le Discord</span>';

    var rw=DATA.reward||'';
    all('.amtJoin').forEach(function(e){e.textContent=rw;});
    $('amtReward').textContent='+ '+rw;
    $('joinOnce').textContent=DATA.rewardOnce||'';
    $('waitOnce').textContent=DATA.rewardOnce||'';

    all('.amtCoin').forEach(function(e){e.textContent=DATA.coin||'';});
    all('.coinEvery').forEach(function(e){e.textContent=DATA.coinEvery||'';});
    all('.warnTxt').forEach(function(e){e.textContent=DATA.warn||'';});
    all('.nextTxt').forEach(function(e){e.textContent=DATA.rewardNext||'';});

    $('joinBtn').innerHTML=ICONS.discord+'<span>Rejoindre le Discord</span>';
    $('joinInfo').textContent=DATA.info||'';
    buildSparks();
    $('card').dataset.mode=DATA.mode||'join';
}

/* ---------- Rejoue les animations d'entrée d'un écran ---------- */
function replay(id){
    var s=$(id);
    if(!s)return;
    s.querySelectorAll('.an').forEach(function(el){
        el.style.animation='none'; void el.offsetWidth; el.style.animation='';
    });
}

/* ---------- Passage à l'écran d'attente (après clic "Rejoindre") ---------- */
window.SDWait=function(){
    var c=$('card');
    if(c.dataset.mode==='reward')return; // récompense déjà reçue : ne pas revenir en arrière
    c.dataset.mode='wait';
    replay('waitScreen');
};

/* ---------- Passage à l'écran récompense (animé, sur place) ---------- */
window.SDReward=function(){
    snd('reward');
    buildSparks();
    $('card').dataset.mode='reward';
    replay('rewardScreen');
};

/* ---------- Fermeture ---------- */
function requestClose(){
    if(state.closing)return;state.closing=true;
    document.body.classList.add('closing');
    setTimeout(function(){try{gmod.Close();}catch(e){}},200);
}
// Appelé par le Lua avant de retirer le panel (idempotent)
window.SDClose=function(){document.body.classList.add('closing');};

/* ---------- Init ---------- */
function init(){
    fill();
    $('closeBtn').onclick=function(){snd();requestClose();};
    $('joinBtn').onclick=function(){snd();try{gmod.Join();}catch(e){} if(window.SDWait)SDWait();};
    // Écran « reviens » : il est déjà vérifié, rien à attendre ici — on ouvre
    // l'invitation et on lui rend son jeu. Le bot le repère dès qu'il revient.
    $('backBtn').onclick=function(){snd();try{gmod.Join();}catch(e){} requestClose();};
    $('okBtn').onclick=function(){snd();requestClose();};
    // Clic sur le fond (hors carte) = fermeture
    $('dim').onclick=function(){snd();requestClose();};
    document.addEventListener('keydown',function(e){
        if(e.keyCode===27){e.preventDefault();requestClose();}
    });
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- =====================================================================
--  Version Lua (clients 32 bits, kit SunsetUI) : même pop-up sans DHTML
--
--  En 32 bits, le Chromium du DHTML plein écran épuise la mémoire et fait
--  crasher le jeu : le pop-up est alors dessiné en VGUI avec le kit
--  SunsetUI (choisi par SunsetDiscord.OpenPopup quand SunsetUI.UseLua()).
--  Mêmes 4 écrans (join / back / wait / reward, bascule sur place), mêmes
--  textes (BuildPayload + Config), mêmes actions (Join = invitation puis
--  écran d'attente, fermeture par X / boutons / fond / Échap, sons de la
--  whitelist).
--
--  Le rem de cette page vaut min(vh/60, vw/100), celui du kit
--  min(vh/52, vw/82) : K convertit les tailles du CSS vers le kit.
-- =====================================================================

local K = 52 / 60
local TAU = math.pi * 2

-- Couleurs propres au pop-up (créées une fois). "Sur la carte" = teinte
-- translucide du CSS pré-mélangée sur le fond de la carte (reste opaque).
local cDisc      = Color(88, 101, 242)    -- --disc #5865f2
local cDisc2     = Color(124, 131, 255)   -- --disc2 #7c83ff
local cDisc3     = Color(71, 82, 224)     -- #4752e0 (fin du dégradé Discord)
local cCoral     = Color(255, 99, 79)     -- ombres orangées rgba(255,99,79,..)
local cGoldA     = Color(255, 228, 154)   -- --gradGold #ffe49a
local cGoldB     = Color(245, 166, 35)    -- #f5a623
local cTileTop   = Color(26, 31, 62)      -- fond des tuiles #1a1f3e
local cTileBot   = Color(20, 23, 51)      -- #141733
local cWarnBg    = Color(38, 27, 51)      -- rgba(255,93,108,.09) sur la carte
local cWarnLine  = Color(84, 41, 63)      -- rgba(255,93,108,.28)
local cWarnTxt   = Color(255, 199, 205)   -- #ffc7cd
local cNextBg    = Color(38, 35, 49)      -- rgba(255,177,85,.09)
local cNextLine  = Color(88, 68, 57)      -- rgba(255,177,85,.3)
local cNextTxt   = Color(255, 220, 184)   -- #ffdcb8
local cNumBg     = Color(43, 46, 67)      -- pastille du n° d'étape (--card2)
local cNumLine   = Color(64, 66, 85)      -- (--stroke2)
local cCheckBg   = Color(22, 54, 65)      -- disque de la coche
local cCheckLine = Color(33, 136, 113)    -- rgba(46,230,168,.55)
local cDimMid    = Color(10, 13, 28, 140) -- fond : rgba(10,13,28,.55) au centre
local cDimEdge   = Color(4, 6, 14, 170)   -- bords plus sombres (~.85)

-- Polices (peu de couples poids / taille, partagés avec le reste du kit)
local tDFontDefs = {
    h1    = { "Bold", 1.55 },
    amt   = { "Bold", 1.5 },
    big   = { "Bold", 2.05 },
    label = { "Bold", 0.73 },      -- serveur, intitulés, sous-titres des tuiles, n° d'étape
    step  = { "Bold", 0.8 },
    note  = { "SemiBold", 0.76 },  -- avertissement, bandeau "next", note d'attente
    sub   = { "SemiBold", 0.84 },
    info  = { "Medium", 0.75 },
}
local tDFontCache = {}

local function DF(sKey)
    local sFont = tDFontCache[sKey]
    if sFont then return sFont end
    local t = tDFontDefs[sKey]
    sFont = SunsetUI.Font(t[1], t[2] * K)
    tDFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SunsetDiscord:LuaFonts", function()
    tDFontCache = {}
end)

-- rem du CSS -> pixels écran
local function E(n) return SunsetUI.R(n * K) end

-- Hauteur de ligne : une police GMod fait ~1.22 fois sa taille, le CSS
-- donne line-height x taille -> facteur f = line-height / 1.22
local function LH(sFont, f) return math.Round(draw.GetFontHeight(sFont) * f) end

local function EaseOut(p)
    local q = 1 - p
    return 1 - q * q * q
end

-- Sons (même whitelist que le pont JS)
local function PlayUISound(sKey)
    local sSound = tUISounds[sKey]
    if sSound then surface.PlaySound(sSound) end
end

-- Glyphes hors Latin-1 (tirets longs, apostrophe courbe...) : les polices
-- du kit sont en jeu latin, on les remplace par de l'ASCII
local tLatin1 = {
    ["\226\128\147"] = "-", ["\226\128\148"] = "-",
    ["\226\128\153"] = "'", ["\226\128\166"] = "...",
}
local function Latin1(s)
    return (string.gsub(tostring(s or ""), "\226\128[\147\148\153\166]", tLatin1))
end

-- ---------------------------------------------------------------------
-- Dessin sans allocation (polygones et stencil réutilisés)
-- ---------------------------------------------------------------------
local mGradL = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mGradR = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mGradU = Material("vgui/gradient-u") -- opaque en haut  -> transparent en bas
local mGradD = Material("vgui/gradient-d") -- opaque en bas   -> transparent en haut

-- Stencil sans fonction anonyme. Pendant le rendu un pixel hors masque
-- reste hors masque (FailOperation KEEP) : on peut empiler plusieurs
-- couches de dégradé sans déborder des coins arrondis.
local function StencilBegin()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilApply()
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Disque de rayon quelconque : un seul polygone réutilisé (le cache de
-- Sunset:DrawDisc garde une entrée par rayon, à éviter pour un rayon animé)
local CIRCLE_SEG = 48
local tCirCos, tCirSin, tCirPoly = {}, {}, {}
for i = 1, CIRCLE_SEG do
    local a = (i - 1) / CIRCLE_SEG * TAU
    tCirCos[i], tCirSin[i] = math.cos(a), math.sin(a)
    tCirPoly[i] = { x = 0, y = 0 }
end

local function FillCircle(cx, cy, r, c)
    for i = 1, CIRCLE_SEG do
        local p = tCirPoly[i]
        p.x, p.y = cx + tCirCos[i] * r, cy + tCirSin[i] * r
    end
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tCirPoly)
end

-- Arc d'anneau (rayon extérieur r, épaisseur t) de fA0 sur fSpan radians,
-- sens horaire à l'écran, découpé en iSeg quadrilatères
local tQuad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function DrawArc(cx, cy, r, t, fA0, fSpan, iSeg, c)
    draw.NoTexture()
    surface.SetDrawColor(c)
    local ri = r - t
    local ca, sa = math.cos(fA0), math.sin(fA0)
    local p1, p2, p3, p4 = tQuad[1], tQuad[2], tQuad[3], tQuad[4]
    for i = 1, iSeg do
        local a = fA0 + fSpan * i / iSeg
        local cb, sb = math.cos(a), math.sin(a)
        p1.x, p1.y = cx + ca * r, cy + sa * r
        p2.x, p2.y = cx + cb * r, cy + sb * r
        p3.x, p3.y = cx + cb * ri, cy + sb * ri
        p4.x, p4.y = cx + ca * ri, cy + sa * ri
        surface.DrawPoly(tQuad)
        ca, sa = cb, sb
    end
end

-- Rectangle arrondi plein en polygone : masque de stencil exact (les
-- coins texturés de draw.RoundedBox écrivent aussi leurs pixels vides)
local RR_SEG = 6
local tRRCos, tRRSin, tRRPoly = {}, {}, {}
for k = 0, RR_SEG do
    local a = k / RR_SEG * math.pi / 2
    tRRCos[k], tRRSin[k] = math.cos(a), math.sin(a)
end
for i = 1, (RR_SEG + 1) * 4 do tRRPoly[i] = { x = 0, y = 0 } end

local function FillRoundRect(x, y, w, h, r, c)
    r = math.max(0, math.min(r, w / 2, h / 2))
    local n = 0
    local cx, cy = x + r, y + r
    for k = 0, RR_SEG do -- haut gauche : gauche -> haut
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx - tRRCos[k] * r, cy - tRRSin[k] * r
    end
    cx = x + w - r
    for k = 0, RR_SEG do -- haut droit : haut -> droite
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx + tRRSin[k] * r, cy - tRRCos[k] * r
    end
    cy = y + h - r
    for k = 0, RR_SEG do -- bas droit : droite -> bas
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx + tRRCos[k] * r, cy + tRRSin[k] * r
    end
    cx = x + r
    for k = 0, RR_SEG do -- bas gauche : bas -> gauche
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx - tRRSin[k] * r, cy + tRRCos[k] * r
    end
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tRRPoly)
end

-- Liseré d'un rectangle arrondi, translucide et sans stencil (4 côtés + 4 coins)
local function DrawRoundOutline(x, y, w, h, r, t, c)
    surface.SetDrawColor(c)
    surface.DrawRect(x + r, y, w - r * 2, t)
    surface.DrawRect(x + r, y + h - t, w - r * 2, t)
    surface.DrawRect(x, y + r, t, h - r * 2)
    surface.DrawRect(x + w - t, y + r, t, h - r * 2)
    local q = math.pi / 2
    DrawArc(x + r, y + r, r, t, math.pi, q, 6, c)
    DrawArc(x + w - r, y + r, r, t, -q, q, 6, c)
    DrawArc(x + w - r, y + h - r, r, t, 0, q, 6, c)
    DrawArc(x + r, y + h - r, r, t, q, q, 6, c)
end

-- Dégradé horizontal à 3 teintes (base cMid, bords cLeft / cRight) : à
-- dessiner sous stencil. Approche les linear-gradient(135deg) du CSS.
local function HGrad3(x, y, w, h, cMid, cLeft, cRight)
    surface.SetDrawColor(cMid)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradL)
    surface.SetDrawColor(cLeft)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mGradR)
    surface.SetDrawColor(cRight)
    surface.DrawTexturedRect(x, y, w, h)
end

local function GradBox(r, x, y, w, h, cMid, cLeft, cRight)
    StencilBegin()
    FillRoundRect(x, y, w, h, r, color_white)
    StencilApply()
    HGrad3(x, y, w, h, cMid, cLeft, cRight)
    StencilEnd()
end

-- Boîte arrondie en dégradé vertical (cTop -> cBot)
local function GradBoxV(r, x, y, w, h, cTop, cBot)
    StencilBegin()
    FillRoundRect(x, y, w, h, r, color_white)
    StencilApply()
    surface.SetDrawColor(cBot)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradU)
    surface.SetDrawColor(cTop)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- Halo radial (radial-gradient(circle, c, transparent)) : disques
-- concentriques très transparents
local HALO_STEPS = 8
local function DrawHalo(cx, cy, r, c, fAlpha)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    local cStep = SunsetUI.Alpha(c, 255 * fAlpha / HALO_STEPS * 1.1)
    for i = 0, HALO_STEPS - 1 do
        FillCircle(cx, cy, r * (1 - i / HALO_STEPS), cStep)
    end
end

-- Ombre colorée douce (box-shadow) : quelques boîtes translucides
local tGlowK = { 0.2, 0.13, 0.08, 0.05 }
local function Glow(r, x, y, w, h, c, iSpread, fAlpha)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    for i = 1, 4 do
        local e = math.Round(iSpread * i / 4)
        draw.RoundedBox(r + e, x - e, y - e, w + e * 2, h + e * 2, SunsetUI.Alpha(c, 255 * fAlpha * tGlowK[i]))
    end
end

-- Lettres espacées (letter-spacing du CSS) : positions calculées une fois
local function BuildSpaced(sText, sFont, iSpacing)
    surface.SetFont(sFont)
    local t = { sFont = sFont }
    local x = 0
    for _, iCode in utf8.codes(sText) do
        local sChar = utf8.char(iCode)
        t[#t + 1] = { sChar, x }
        x = x + surface.GetTextSize(sChar) + iSpacing
    end
    t.iWide = math.max(0, x - iSpacing)
    return t
end

local function DrawSpaced(t, x, y, cColor)
    local sFont = t.sFont
    for i = 1, #t do
        local tL = t[i]
        draw.SimpleText(tL[1], sFont, x + tL[2], y, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end

-- Titre h1 multicolore coupé en lignes centrées (mots entiers).
-- tWords = { { texte, bAccent, sSuffixe } } : le suffixe (" !") reste collé
-- au mot comme le &nbsp; du HTML. Renvoie les segments { s, x, y, couleur }.
local function BuildTitle(tWords, sFont, iMaxW, iLineH, cTxt, cAcc)
    surface.SetFont(sFont)
    local iSpace = surface.GetTextSize(" ")
    local tLines, tCur, iCurW = {}, {}, 0
    for _, tW in ipairs(tWords) do
        local iW = surface.GetTextSize(tW[1])
        if tW[3] then iW = iW + iSpace + surface.GetTextSize(tW[3]) end
        local iTry = (#tCur > 0) and (iCurW + iSpace + iW) or iW
        if #tCur > 0 and iTry > iMaxW then
            tLines[#tLines + 1] = { tCur, iCurW }
            tCur, iTry = {}, iW
        end
        tCur[#tCur + 1] = { tW, iW }
        iCurW = iTry
    end
    if #tCur > 0 then tLines[#tLines + 1] = { tCur, iCurW } end

    local tSegs = {}
    for iL, tL in ipairs(tLines) do
        local x = math.Round((iMaxW - tL[2]) / 2)
        local y = (iL - 1) * iLineH
        for _, tE in ipairs(tL[1]) do
            local tW = tE[1]
            tSegs[#tSegs + 1] = { tW[1], x, y, tW[2] and cAcc or cTxt }
            if tW[3] then
                tSegs[#tSegs + 1] = { tW[3], x + surface.GetTextSize(tW[1]) + iSpace, y, cTxt }
            end
            x = x + tE[2] + iSpace
        end
    end
    return tSegs, #tLines
end

-- ---------------------------------------------------------------------
-- Pop-up
-- ---------------------------------------------------------------------
local function OpenPopupLua(sMode)
    local SUI = SunsetUI
    local C = SUI.Col

    -- Textes : même payload que le HTML (glyphes hors Latin-1 remplacés)
    local P = BuildPayload(sMode)
    for k, v in pairs(P) do
        if isstring(v) then P[k] = Latin1(v) end
    end

    local vMenu = SUI.CreateMenu({ bNoWindow = true, bCloseOnDim = false })
    vMenu.bSUI = true
    vMenu.sMode = sMode
    SunsetDiscord.Popup = vMenu

    function vMenu:OnRemoved()
        if SunsetDiscord.Popup == self then SunsetDiscord.Popup = nil end
    end

    -- Clic sur le fond (hors carte) = fermeture, avec le son du JS
    function vMenu:OnMousePressed(iCode)
        if iCode ~= MOUSE_LEFT then return end
        PlayUISound("click")
        SunsetDiscord.ClosePopup()
    end

    -- Géométrie (rem du CSS)
    local iW = math.min(E(25.5), ScrW() - SUI.R(2))
    local iPadX, iPadT, iPadB = E(2.1), E(2.4), E(1.8)
    local iInner = iW - iPadX * 2
    local iR = E(1.5)
    local iRise = E(0.7)                 -- montée des blocs à l'entrée ("rise")
    local iAccentH = math.max(2, E(0.32))
    local iHaloA, iHaloAX = E(10.1), E(2)            -- #card:before (orange, haut gauche)
    local iHaloB, iHaloBX, iHaloBY = E(11), E(1), E(1) -- #card:after (blurple, bas droite)
    local iShadow = E(1.4)

    local vCard = vMenu:Add("DPanel")
    vCard:SetWide(iW)

    -- Fond assombri en vignette (radial-gradient du #dim) + ombre de la carte
    function vMenu:Paint(w, h)
        surface.SetDrawColor(cDimMid)
        surface.DrawRect(0, 0, w, h)
        local iEw, iEh = math.Round(w * 0.38), math.Round(h * 0.38)
        surface.SetDrawColor(cDimEdge)
        surface.SetMaterial(mGradL)
        surface.DrawTexturedRect(0, 0, iEw, h)
        surface.SetMaterial(mGradR)
        surface.DrawTexturedRect(w - iEw, 0, iEw, h)
        surface.SetMaterial(mGradU)
        surface.DrawTexturedRect(0, 0, w, iEh)
        surface.SetMaterial(mGradD)
        surface.DrawTexturedRect(0, h - iEh, w, iEh)
        if IsValid(vCard) then
            local x, y = vCard:GetPos()
            SUI.Shadow(iR, x, y, vCard:GetWide(), vCard:GetTall(), iShadow)
        end
    end

    -- Carte : dégradé + liseré, halos de coin, bande d'accent en haut
    function vCard:Paint(w, h)
        draw.RoundedBox(iR, 0, 0, w, h, C.StrokeO)
        GradBoxV(iR - 1, 1, 1, w - 2, h - 2, C.WinTop, C.WinBot)
        StencilBegin()
        FillRoundRect(1, 1, w - 2, h - 2, iR - 1, color_white)
        StencilApply()
        DrawHalo(iHaloAX, 0, iHaloA, C.Acc2, 0.16)
        DrawHalo(w - iHaloBX, h + iHaloBY, iHaloB, cDisc, 0.18)
        HGrad3(0, 0, w, iAccentH, C.Acc2, C.Acc1, C.Acc3)
        StencilEnd()
    end
    function vCard:OnMousePressed() end -- un clic sur la carte ne ferme pas

    -- -----------------------------------------------------------------
    -- Écrans : colonnes de blocs centrés. Un bloc couvre toute la largeur
    -- de la carte (le contenu commence à iPadX), garde sa place (iBaseY)
    -- et son délai d'entrée (classes .an .dN du CSS). iOver = marge de
    -- dessin au-dessus / en dessous (halo, ombre), hors du flux.
    -- -----------------------------------------------------------------
    local tScreens = {}

    local function NewScreen(sId)
        local v = vCard:Add("DPanel")
        function v:Paint() end
        function v:OnMousePressed() end -- un clic dans la carte ne ferme pas
        v:SetVisible(false)
        v.tBlocks = {}
        v.iY = 0
        tScreens[sId] = v
        return v
    end

    local function AddBlock(vScreen, iH, iMarginTop, fDelay, iOver)
        iOver = iOver or 0
        vScreen.iY = vScreen.iY + iMarginTop
        local v = vScreen:Add("DPanel")
        v:SetMouseInputEnabled(false)
        v.iBaseY = iPadT + vScreen.iY - iOver
        v.fDelay = fDelay
        v:SetPos(0, v.iBaseY)
        v:SetSize(iW, iH + iOver * 2)
        vScreen.iY = vScreen.iY + iH
        vScreen.tBlocks[#vScreen.tBlocks + 1] = v
        return v
    end

    -- Icône Discord en tuile dégradée + halo pulsé (bSad : variante orange)
    local function AddHero(vScreen, bSad)
        local iSize, iOver = E(4.7), E(2.2)
        local iRad, iHaloR, iHaloIn = E(1.35), E(1.7), E(0.42)
        local iIco, iShadowY, iSpread = E(2.55), E(0.45), E(1.1)
        local cMid, cL, cRt, cHalo, fHaloA, cShadow = cDisc, cDisc2, cDisc3, cDisc2, 0.45, cDisc
        if bSad then cMid, cL, cRt, cHalo, fHaloA, cShadow = C.Acc2, C.Acc1, C.Acc3, C.Acc2, 0.5, cCoral end

        local v = AddBlock(vScreen, iSize, 0, 0, iOver)
        function v:Paint(w)
            local x, y = math.Round((w - iSize) / 2), iOver
            Glow(iRad, x, y + iShadowY, iSize, iSize, cShadow, iSpread, 0.5)

            -- Halo : animation "halo" du CSS (2,6 s aller-retour, opacité .55 -> .12, x1.13)
            local f = (1 - math.cos((RealTime() % 2.6) / 2.6 * TAU)) / 2
            local fScale = 1 + 0.13 * f
            local iHalf = math.Round((iSize / 2 + iHaloIn) * fScale)
            DrawRoundOutline(math.Round(w / 2) - iHalf, y + iSize / 2 - iHalf, iHalf * 2, iHalf * 2,
                math.Round(iHaloR * fScale), 1, SUI.Alpha(cHalo, 255 * fHaloA * (0.55 - 0.43 * f)))

            GradBox(iRad, x, y, iSize, iSize, cMid, cL, cRt)
            SUI.DrawIcon("discord", x + (iSize - iIco) / 2, y + (iSize - iIco) / 2, iIco, C.White)
        end
    end

    -- Titre h1 (le mot en dégradé du HTML passe en couleur d'accent pleine)
    local function AddTitle(vScreen, tWords, iMarginTop, fDelay)
        local sF = DF("h1")
        local iLineH = LH(sF, 0.95)
        local tSegs, iLines = BuildTitle(tWords, sF, iInner, iLineH, C.Txt, C.Acc2)
        local v = AddBlock(vScreen, iLines * iLineH, iMarginTop, fDelay)
        function v:Paint()
            for i = 1, #tSegs do
                local t = tSegs[i]
                draw.SimpleText(t[1], sF, iPadX + t[2], t[3], t[4], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
    end

    -- Ligne en majuscules espacées (nom du serveur, intitulés)
    local function AddSpaced(vScreen, sText, sFontKey, fEm, cColor, iMarginTop, fDelay)
        local sF = DF(sFontKey)
        local t = BuildSpaced(SUI.Upper(sText), sF, math.Round(E(tDFontDefs[sFontKey][2]) * fEm))
        local x = iPadX + math.Round((iInner - t.iWide) / 2)
        local v = AddBlock(vScreen, LH(sF, 1), iMarginTop, fDelay)
        function v:Paint() DrawSpaced(t, x, 0, cColor) end
    end

    -- Texte centré sur plusieurs lignes
    local function AddText(vScreen, sText, sFontKey, cColor, fLH, iMaxW, iMarginTop, fDelay)
        local sF = DF(sFontKey)
        local tLines = SUI.Wrap(sText, sF, iMaxW)
        local iLH = LH(sF, fLH)
        local v = AddBlock(vScreen, #tLines * iLH, iMarginTop, fDelay)
        function v:Paint(w)
            for i = 1, #tLines do
                draw.SimpleText(tLines[i], sF, w / 2, (i - 1) * iLH + iLH / 2, cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- Cadre des tuiles : liseré dégradé (or / orange) + fond sombre + ombre
    local iTileR, iTileB = E(1.05), math.max(1, SUI.S(1.6))
    local iTileRi = math.max(0, iTileR - iTileB)
    local iTileGlowY, iTileGlow, iTileOver = E(0.35), E(0.9), E(1.3)

    local function DrawTileFrame(x, y, w, h, bCoin)
        if bCoin then
            Glow(iTileR, x, y + iTileGlowY, w, h, cCoral, iTileGlow, 0.22)
            GradBox(iTileR, x, y, w, h, C.Acc2, C.Acc1, C.Acc3)
        else
            Glow(iTileR, x, y + iTileGlowY, w, h, cGoldB, iTileGlow, 0.24)
            GradBox(iTileR, x, y, w, h, C.Gold, cGoldA, cGoldB)
        end
        GradBoxV(iTileRi, x + iTileB, y + iTileB, w - iTileB * 2, h - iTileB * 2, cTileTop, cTileBot)
    end

    -- Tuile "ligne" : icône à gauche, montant + sous-titre empilés
    local function AddTile(vScreen, bCoin, sIcon, sAmt, sSub, iMarginTop, fDelay)
        local sFA, sFS = DF("amt"), DF("label")
        local iAmtLH, iSubLH, iGapTxt = LH(sFA, 0.92), LH(sFS, 0.92), E(0.18)
        local iPadY, iPadIn, iIco = E(0.9), E(1.05), E(1.9)
        local iH = iTileB * 2 + iPadY * 2 + iAmtLH + iGapTxt + iSubLH
        local iTx = iTileB + iPadIn + iIco + E(0.85)
        local iTxtW = iInner - iTx - iPadIn
        local sAmtD = SUI.Ellipsis(sAmt, sFA, iTxtW)
        local sSubD = SUI.Ellipsis(sSub, sFS, iTxtW)
        local cIco, cAmt = bCoin and C.Acc1 or C.Gold, bCoin and C.Acc2 or C.Gold
        local iTxtY = math.Round((iH - (iAmtLH + iGapTxt + iSubLH)) / 2)

        local v = AddBlock(vScreen, iH, iMarginTop, fDelay, iTileOver)
        function v:Paint()
            local y = iTileOver
            DrawTileFrame(iPadX, y, iInner, iH, bCoin)
            SUI.DrawIcon(sIcon, iPadX + iTileB + iPadIn, y + (iH - iIco) / 2, iIco, cIco)
            local ty = y + iTxtY
            draw.SimpleText(sAmtD, sFA, iPadX + iTx, ty + iAmtLH / 2, cAmt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sSubD, sFS, iPadX + iTx, ty + iAmtLH + iGapTxt + iSubLH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- Grande tuile centrée de l'écran récompense (cadeau + montant)
    local function AddTileBig(vScreen, sAmt, iMarginTop, fDelay)
        local sF = DF("big")
        local iAmtLH = LH(sF, 1)
        local iH = iTileB * 2 + E(1.05) * 2 + iAmtLH
        local iIco, iGap = E(1.55), E(0.65)
        local iTw = SUI.TextSize(sAmt, sF)
        local iX = iPadX + math.Round((iInner - (iIco + iGap + iTw)) / 2)

        local v = AddBlock(vScreen, iH, iMarginTop, fDelay, iTileOver)
        function v:Paint()
            local y = iTileOver
            DrawTileFrame(iPadX, y, iInner, iH, false)
            SUI.DrawIcon("gift", iX, y + (iH - iIco) / 2, iIco, C.Gold)
            draw.SimpleText(sAmt, sF, iX + iIco + iGap, y + iH / 2, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- Encadré : avertissement rouge (warn) ou bandeau orange "et ensuite" (next)
    local function AddNote(vScreen, sText, bNext, iMarginTop, fDelay)
        local sF = DF("note")
        local iPx, iPy = E(bNext and 0.85 or 0.8), E(bNext and 0.7 or 0.65)
        local iIco, iGap = E(bNext and 1.15 or 1.05), E(0.6)
        local iTx = iPx + iIco + iGap
        local tLines = SUI.Wrap(sText, sF, iInner - iTx - iPx)
        local iLH = LH(sF, bNext and 1.19 or 1.16)
        local iH = iPy * 2 + math.max(#tLines * iLH, iIco)
        local iRad = E(0.75)
        local iIcoY = iPy + E(bNext and 0.05 or 0.06)
        local cBg, cLine, cTxt = cWarnBg, cWarnLine, cWarnTxt
        local sIcon, cIco = "warn", C.Red
        if bNext then cBg, cLine, cTxt, sIcon, cIco = cNextBg, cNextLine, cNextTxt, "coin", C.Acc1 end

        local v = AddBlock(vScreen, iH, iMarginTop, fDelay)
        function v:Paint(w, h)
            SUI.BoxStroke(iRad, iPadX, 0, iInner, h, cBg, cLine)
            SUI.DrawIcon(sIcon, iPadX + iPx, iIcoY, iIco, cIco)
            for i = 1, #tLines do
                draw.SimpleText(tLines[i], sF, iPadX + iTx, iPy + (i - 1) * iLH + iLH / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- Les 2 étapes (Discord puis liaison Steam)
    local tStepTxt = { "Rejoins le serveur Discord", "Lie ton compte Steam" }
    local tStepNum = { "1", "2" }

    local function AddSteps(vScreen, iMarginTop, fDelay)
        local sF, sFN = DF("step"), DF("label")
        local iStepH, iGap = E(2.6), E(0.45)
        local iPx, iNum, iArrow, iRad = E(0.75), E(1.5), E(1), E(0.7)
        local iTx = iPx + iNum + E(0.7)

        local v = AddBlock(vScreen, iStepH * 2 + iGap, iMarginTop, fDelay)
        function v:Paint()
            for i = 1, 2 do
                local y = (i - 1) * (iStepH + iGap)
                local cy = y + iStepH / 2
                local ncx = iPadX + iPx + iNum / 2
                SUI.BoxStroke(iRad, iPadX, y, iInner, iStepH, C.RowO, C.StrokeO)
                FillCircle(ncx, cy, iNum / 2, cNumLine)
                FillCircle(ncx, cy, iNum / 2 - 1, cNumBg)
                draw.SimpleText(tStepNum[i], sFN, ncx, cy, C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(tStepTxt[i], sF, iPadX + iTx, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                SUI.DrawIcon("arrow", iPadX + iInner - iPx - iArrow, cy - iArrow / 2, iArrow, C.Muted2)
            end
        end
    end

    -- Bouton principal (dégradé + ombre orangée)
    local function AddCta(vScreen, sLabel, sIcon, fnClick, iMarginTop, fDelay)
        local iH, iOver, iRad = E(3.15), E(1.8), E(0.9)
        local iGlowY, iGlow = E(0.5), E(1)
        local v = AddBlock(vScreen, iH, iMarginTop, fDelay, iOver)
        v:SetMouseInputEnabled(true)
        function v:Paint()
            Glow(iRad, iPadX, iOver + iGlowY, iInner, iH, cCoral, iGlow, 0.42)
        end

        local vBtn = v:Add("SUI.Button")
        vBtn:SetPos(iPadX, iOver)
        vBtn:SetSize(iInner, iH)
        vBtn:SetStyle("accent")
        vBtn:SetLabel(sLabel)
        if sIcon then vBtn:SetIcon(sIcon) end
        vBtn:SetFontSize(0.98 * K)
        vBtn:SetRadius(iRad)
        vBtn:SetClickSound(false) -- son joué via la whitelist
        function vBtn:DoClick()
            PlayUISound("click")
            fnClick()
        end
    end

    -- Écran d'attente : anneau qui tourne autour de l'icône Discord
    local function AddSpinner(vScreen)
        local iSize = E(5.4)
        local iThick, iIco = math.max(2, E(0.28)), E(2.3)
        local cTrack = SUI.Alpha(cDisc2, 46) -- rgba(124,131,255,.18)

        local v = AddBlock(vScreen, iSize, 0, 0)
        function v:Paint(w)
            local cx, cy, r = w / 2, iSize / 2, iSize / 2
            DrawArc(cx, cy, r, iThick, 0, TAU, 48, cTrack)
            DrawArc(cx, cy, r, iThick, -0.75 * math.pi + (RealTime() % 1) * TAU, math.pi / 2, 14, cDisc2)
            SUI.DrawIcon("discord", cx - iIco / 2, cy - iIco / 2, iIco, cDisc2)
        end
    end

    -- Écran récompense : coche qui "pop", 2 anneaux qui s'élargissent et
    -- 10 étincelles (buildSparks du JS)
    local function AddCheck(vScreen)
        local iWrap, iOver = E(6), E(2.4)
        local iCheck, iIco, iSpark = E(5), E(2.5), E(0.2)
        local iBorder = math.max(1, SUI.S(2))
        local iGlow = E(1.4)
        local cHi = SUI.Alpha(C.Green, 26)
        local tGlowCols = { SUI.Alpha(C.Green, 18), SUI.Alpha(C.Green, 12), SUI.Alpha(C.Green, 7) }
        local tCols = { C.Green, C.Gold, C.Acc2, cDisc2 }
        local tSparks = {}
        for i = 0, 9 do
            local a = (TAU / 10) * i
            local d = E(2.6 + (i % 3) * 0.5)
            tSparks[#tSparks + 1] = { math.cos(a) * d, math.sin(a) * d, tCols[i % 4 + 1] }
        end

        local v = AddBlock(vScreen, iWrap, 0, 0, iOver)
        function v:Paint(w)
            local t = RealTime() - (vScreen.fStart or 0)
            local cx, cy = w / 2, iOver + iWrap / 2

            -- Anneaux (départs à .15 s et .32 s, 1 s) : opacité .6 -> 0, x0.6 -> x1.7
            for k = 1, 2 do
                local p = t - (k == 1 and 0.15 or 0.32)
                if p > 0 and p < 1 then
                    local e = 1 - (1 - p) * (1 - p)
                    local fScale = 0.6 + 1.1 * e
                    DrawArc(cx, cy, iWrap / 2 * fScale, math.max(1, iBorder * fScale), 0, TAU, 40,
                        SUI.Alpha(C.Green, 255 * 0.5 * 0.6 * (1 - e)))
                end
            end

            -- Coche : 0 -> x1.12 -> x1 en .5 s
            local q = math.Clamp(t / 0.5, 0, 1)
            local fPop = (q < 0.6) and (1.12 * EaseOut(q / 0.6)) or (1.12 - 0.12 * (q - 0.6) / 0.4)
            local r = iCheck / 2 * fPop
            if r >= 1 then
                for i = 3, 1, -1 do FillCircle(cx, cy, r + iGlow * i / 3, tGlowCols[i]) end
                FillCircle(cx, cy, r, cCheckLine)
                FillCircle(cx, cy, r - iBorder, cCheckBg)
                FillCircle(cx, cy - r * 0.24, r * 0.55, cHi) -- reflet (radial-gradient à 38 %)
                local iI = iIco * fPop
                SUI.DrawIcon("check", cx - iI / 2, cy - iI / 2, iI, C.Green)
            end

            -- Étincelles (départ .2 s, .8 s) : s'éloignent, rétrécissent, s'effacent
            local p = (t - 0.2) / 0.8
            if p > 0 and p < 1 then
                local e = 1 - (1 - p) * (1 - p)
                local rs = iSpark * (1 - 0.7 * e)
                local a = 255 * (1 - e)
                for i = 1, #tSparks do
                    local s = tSparks[i]
                    FillCircle(cx + s[1] * e, cy + s[2] * e, rs, SUI.Alpha(s[3], a))
                end
            end
        end
    end

    local iInfoW = math.min(iInner, E(21))

    -- ===== Écran 1 : Rejoindre le Discord =====
    local vJoin = NewScreen("join")
    AddHero(vJoin, false)
    AddTitle(vJoin, { { "Rejoins" }, { "le" }, { "Discord", true } }, E(1.15), 0.05)
    AddSpaced(vJoin, P.server, "label", 0.2, C.Muted, E(0.4), 0.05)
    AddSpaced(vJoin, "Tes récompenses", "label", 0.06, C.Muted2, E(1.25), 0.10)
    AddTile(vJoin, false, "gift", P.reward, P.rewardOnce, E(0.55), 0.10)
    AddTile(vJoin, true, "coin", P.coin, P.coinEvery, E(0.6), 0.16)
    AddNote(vJoin, P.warn, false, E(0.75), 0.16)
    AddSteps(vJoin, E(0.9), 0.22)
    AddCta(vJoin, "Rejoindre le Discord", "discord", function()
        gui.OpenURL(CFG.InviteURL) -- = gmod.Join()
        if IsValid(vMenu) then vMenu:SDWait() end
    end, E(1.1), 0.28)
    AddText(vJoin, P.info, "info", C.Muted, 1.23, iInfoW, E(0.8), 0.34)

    -- ===== Écran 1 bis : déjà payé mais parti du Discord =====
    local vBack = NewScreen("back")
    AddHero(vBack, true)
    AddTitle(vBack, { { "Reviens" }, { "sur" }, { "le" }, { "Discord", true, "!" } }, E(1.15), 0.05)
    AddSpaced(vBack, P.server, "label", 0.2, C.Muted, E(0.4), 0.05)
    AddSpaced(vBack, "Ce que tu rates en ce moment", "label", 0.06, C.Muted2, E(1.25), 0.10)
    AddTile(vBack, true, "coin", P.coin, P.backSub, E(0.55), 0.10)
    AddNote(vBack, P.backWarn, false, E(0.75), 0.16)
    -- Déjà vérifié, rien à attendre : on ouvre l'invitation et on lui rend
    -- son jeu (le bot le repère dès qu'il revient)
    AddCta(vBack, "Revenir sur le Discord", "discord", function()
        gui.OpenURL(CFG.InviteURL)
        SunsetDiscord.ClosePopup()
    end, E(1.1), 0.22)
    AddText(vBack, P.backInfo, "info", C.Muted, 1.23, iInfoW, E(0.8), 0.28)

    -- ===== Écran 1.5 : en attente de la récompense =====
    local vWait = NewScreen("wait")
    AddSpinner(vWait)
    AddTitle(vWait, { { "Patiente" }, { "un" }, { "instant", true, "!" } }, E(1.15), 0.05)
    AddText(vWait, "Encore ~1 minute, le temps de recevoir ta récompense.", "sub", C.Muted, 1, iInner, E(0.85), 0.05)
    AddSpaced(vWait, "Tes récompenses arrivent ici", "label", 0.06, C.Muted2, E(1.25), 0.10)
    AddTile(vWait, false, "gift", P.reward, P.rewardOnce, E(0.55), 0.10)
    AddTile(vWait, true, "coin", P.coin, P.coinEvery, E(0.6), 0.16)
    AddNote(vWait, P.warn, false, E(0.75), 0.16)
    AddText(vWait, P.waitInfo, "note", C.Muted, 1.23, iInfoW, E(1.05), 0.22)

    -- ===== Écran 2 : récompense reçue =====
    local vReward = NewScreen("reward")
    AddCheck(vReward)
    AddTitle(vReward, { { "Récompense" }, { "reçue", false, "!" } }, E(1.2), 0.05)
    AddText(vReward, "Merci d'avoir rejoint le Discord.", "sub", C.Muted, 1, iInner, E(0.85), 0.05)
    AddSpaced(vReward, "Ajoutés à ton compte en jeu", "label", 0.06, C.Muted2, E(1.25), 0.10)
    AddTileBig(vReward, "+ " .. P.reward, E(0.55), 0.10)
    AddNote(vReward, P.rewardNext, true, E(0.9), 0.16)
    AddNote(vReward, P.warn, false, E(0.75), 0.22)
    AddCta(vReward, "Parfait, merci !", nil, function()
        SunsetDiscord.ClosePopup()
    end, E(1.3), 0.28)

    -- Croix en haut à droite (créée après les écrans : reste au-dessus)
    local iCloseS, iCloseM = E(2.1), E(1.05)
    local vClose = vCard:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetRadius(E(0.6))
    vClose:SetSize(iCloseS, iCloseS)
    vClose:SetPos(iW - iCloseM - iCloseS, iCloseM)
    vClose:SetClickSound(false)
    function vClose:DoClick()
        PlayUISound("click")
        SunsetDiscord.ClosePopup()
    end

    -- Affiche un écran : la carte prend sa hauteur, les entrées sont rejouées
    local function ShowScreen(sId)
        if not tScreens[sId] then sId = "join" end
        local vScreen = tScreens[sId]
        vMenu.sMode = sId
        for _, v in pairs(tScreens) do v:SetVisible(v == vScreen) end

        local iH = iPadT + vScreen.iY + iPadB
        vCard:SetTall(iH)
        vCard.iBaseX = math.Round((ScrW() - iW) / 2)
        vCard.iBaseY = math.max(0, math.Round((ScrH() - iH) / 2))
        vCard.iPopOff = math.Round(iH * 0.04)
        vCard:SetPos(vCard.iBaseX, vCard.iBaseY)
        vScreen:SetPos(0, 0)
        vScreen:SetSize(iW, iH)

        -- replay() du JS
        vScreen.fStart = RealTime()
        vScreen.bAnimDone = false
        for i = 1, #vScreen.tBlocks do
            local b = vScreen.tBlocks[i]
            b:SetAlpha(0)
            b:SetPos(0, b.iBaseY + iRise)
        end
        vCard.vScreen = vScreen
    end

    -- Animations : entrée de la carte (popIn) + montée décalée des blocs
    function vCard:Think()
        local fNow = RealTime()
        if self.fPopStart then
            local p = math.min((fNow - self.fPopStart) / 0.42, 1)
            self:SetPos(self.iBaseX, self.iBaseY + math.Round((1 - EaseOut(p)) * self.iPopOff))
            if p >= 1 then self.fPopStart = nil end
        end

        local vScreen = self.vScreen
        if IsValid(vScreen) and not vScreen.bAnimDone then
            local bDone = true
            local tBlocks = vScreen.tBlocks
            for i = 1, #tBlocks do
                local b = tBlocks[i]
                local p = math.Clamp((fNow - vScreen.fStart - b.fDelay) / 0.5, 0, 1)
                if p < 1 then bDone = false end
                local e = EaseOut(p)
                b:SetAlpha(255 * e)
                b:SetPos(0, b.iBaseY + math.Round((1 - e) * iRise))
            end
            vScreen.bAnimDone = bDone
        end
    end

    -- Équivalents de window.SDWait / window.SDReward du JS
    function vMenu:SDWait()
        if self.sMode == "reward" then return end -- récompense déjà reçue : pas de retour en arrière
        ShowScreen("wait")
    end

    function vMenu:SDReward()
        PlayUISound("reward")
        ShowScreen("reward")
    end

    ShowScreen(sMode)
    vCard.fPopStart = RealTime()
    vCard:SetPos(vCard.iBaseX, vCard.iBaseY + vCard.iPopOff)
end

-- === Ouverture du pop-up ==============================================
function SunsetDiscord.OpenPopup(sMode)
    sMode = sMode or "join"
    if IsValid(SunsetDiscord.Popup) then SunsetDiscord.Popup:Remove() end

    -- Client 32 bits : version Lua (le DHTML plein écran épuise la mémoire)
    if SunsetUI and SunsetUI.UseLua() then return OpenPopupLua(sMode) end

    local vFrame = vgui.Create("DPanel")
    SunsetDiscord.Popup = vFrame
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    vFrame.sMode = sMode
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then SunsetDiscord.ClosePopup() end
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    -- Sans ça la frappe reste captée par le DPanel parent (MakePopup)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Bridge JS -> Lua (tout est guardé : un callback peut arriver après fermeture)
    vHTML:AddFunction("gmod", "Close", function()
        SunsetDiscord.ClosePopup()
    end)
    vHTML:AddFunction("gmod", "Join", function()
        gui.OpenURL(CFG.InviteURL)
    end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload ("</" échappé pour ne pas fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload(sMode)) or "{}"
    sJson = sJson:gsub("</", "<\\/")
    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML : le fix connu pour que la frappe atteigne le CEF
    vHTML:MakePopup()
end

-- Alias historique
function SunsetDiscord.OpenRewardPopup()
    SunsetDiscord.OpenPopup("reward")
end

-- Bascule le pop-up déjà ouvert sur l'écran d'attente (aperçu admin).
function SunsetDiscord.PreviewWait()
    local vFrame = SunsetDiscord.Popup
    if IsValid(vFrame) and not vFrame.bClosing and vFrame.bSUI then
        vFrame:SDWait() -- version Lua (32 bits)
    elseif IsValid(vFrame) and not vFrame.bClosing and IsValid(vFrame.vHTML) then
        vFrame.vHTML:QueueJavascript("window.SDWait && SDWait();")
    else
        SunsetDiscord.OpenPopup("wait")
    end
end

-- === Fermeture (anim JS puis suppression) ==============================
function SunsetDiscord.ClosePopup()
    local vFrame = SunsetDiscord.Popup
    if not IsValid(vFrame) or vFrame.bClosing then return end

    -- Version Lua : fondu de sortie du kit (SUI.Menu:Close gère bClosing)
    if vFrame.bSUI then
        vFrame:Close()
        return
    end

    vFrame.bClosing = true

    if IsValid(vFrame.vHTML) then
        vFrame.vHTML:QueueJavascript("window.SDClose && SDClose();")
    end

    timer.Simple(0.24, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)
end

-- === Notifications des paliers de Suncoins ============================
-- Purement décoratif : le serveur a déjà tranché avant d'envoyer le message.
local function ShowTick(iStatus, iAmount)
    local sLabel = (iAmount == 1) and "1 Suncoin" or (iAmount .. " Suncoins")

    if iStatus == TICK.Granted then
        surface.PlaySound("buttons/button24.wav")
        notification.AddLegacy("+" .. sLabel .. " — merci de rester sur le Discord !", NOTIFY_GENERIC, 6)
        chat.AddText(
            T.Orange, "[" .. CFG.ServerName .. "] ",
            T.Text, "Tu viens de gagner ",
            T.Gold, "+" .. sLabel,
            T.Text, " parce que tu es toujours sur le Discord. Prochain gain dans " .. CFG.SunCoinEvery .. " de jeu."
        )
        return
    end

    surface.PlaySound("buttons/button10.wav")

    if iStatus == TICK.LeftGuild then
        notification.AddLegacy("Dommage ! Tu as quitté le Discord : pas de Suncoin.", NOTIFY_ERROR, 7)
        chat.AddText(
            T.Orange, "[" .. CFG.ServerName .. "] ",
            T.Red, "Dommage ! ",
            T.Text, "Tu as quitté le Discord, donc tu n'as pas eu ton ",
            T.Gold, CFG.SunCoinLabel,
            T.Text, ". Reviens sur ",
            T.Orange, CFG.InviteURL,
            T.Text, " et tu en regagneras un toutes les " .. CFG.SunCoinEvery .. "."
        )
    else -- TICK.NotLinked
        notification.AddLegacy("Dommage ! Tu n'es pas vérifié sur le Discord : pas de Suncoin.", NOTIFY_ERROR, 7)
        chat.AddText(
            T.Orange, "[" .. CFG.ServerName .. "] ",
            T.Red, "Dommage ! ",
            T.Text, "Tu n'es pas sur le Discord, donc pas de ",
            T.Gold, CFG.SunCoinLabel,
            T.Text, ". Rejoins ",
            T.Orange, CFG.InviteURL,
            T.Text, " : " .. CFG.RewardLabel .. " offerts + " .. CFG.SunCoinLabel ..
                     " toutes les " .. CFG.SunCoinEvery .. " de jeu."
        )
    end
end

-- === Réseau ============================================================
-- Correspondance écran demandé par le serveur -> mode du template HTML.
local tScreenModes = {
    [SunsetDiscord.Screen.Join] = "join",
    [SunsetDiscord.Screen.Back] = "back",
}

net.Receive(NET.Open, function()
    local iScreen = net.ReadUInt(3)
    SunsetDiscord.OpenPopup(tScreenModes[iScreen] or "join")
end)

net.Receive(NET.Reward, function()
    surface.PlaySound("garrysmod/content_downloaded.wav")

    local vFrame = SunsetDiscord.Popup
    if IsValid(vFrame) and not vFrame.bClosing and vFrame.bSUI then
        -- Version Lua (32 bits) : même bascule en place
        vFrame:SDReward()
    elseif IsValid(vFrame) and not vFrame.bClosing and IsValid(vFrame.vHTML) then
        -- Pop-up déjà ouvert : on bascule vers l'écran de confirmation en place
        vFrame.sMode = "reward"
        vFrame.vHTML:QueueJavascript("window.SDReward && SDReward();")
    else
        SunsetDiscord.OpenPopup("reward")
    end

    chat.AddText(T.Orange, "[" .. CFG.ServerName .. "] ", T.Text, "Récompense reçue : ", T.Gold, CFG.RewardLabel .. " !")
end)

net.Receive(NET.Announce, function()
    local name = net.ReadString()
    chat.AddText(
        T.Orange, name,
        T.Text, " a passé la vérification sur Discord et reçoit ",
        T.Gold, CFG.RewardLabel,
        T.Text, " !"
    )
end)

net.Receive(NET.Tick, function()
    local iStatus = net.ReadUInt(3)
    local iAmount = net.ReadUInt(11)
    ShowTick(iStatus, iAmount)
end)

-- === Prévisualisation (test visuel local — aucune donnée touchée) =======
concommand.Add("sunset_discord_preview_join", function()
    SunsetDiscord.OpenPopup("join")
end)

concommand.Add("sunset_discord_preview_back", function()
    SunsetDiscord.OpenPopup("back")
end)

concommand.Add("sunset_discord_preview_wait", function()
    SunsetDiscord.OpenPopup("wait")
end)

concommand.Add("sunset_discord_preview_reward", function()
    SunsetDiscord.OpenPopup("reward")
end)

concommand.Add("sunset_discord_preview_tick", function(_, _, args)
    local sKind = string.lower(args[1] or "win")
    local tKinds = { win = TICK.Granted, miss = TICK.LeftGuild, nolink = TICK.NotLinked }
    ShowTick(tKinds[sKind] or TICK.Granted, CFG.SunCoinAmount)
end)

