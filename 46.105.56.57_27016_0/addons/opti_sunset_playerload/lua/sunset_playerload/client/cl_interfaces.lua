-- oink.industries
-- lua source: addons/opti_sunset_playerload/lua/sunset_playerload/client/cl_interfaces.lua
--[[
    Sunset PlayerLoad - Interfaces Client (UI DHTML)

    Toute l'interface (accueil + écran de chargement) est rendue en HTML/CSS/JS
    dans un panel DHTML plein écran, même pattern que opti_sunset_f4menu.

    Communication:
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture, puis
                    progression poussée via QueueJavascript (SPLProgress/SPLData/SPLDone)
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    Une seule page avec 2 vues (accueil / chargement), le JS bascule entre les
    deux. Le fond HTML est opaque: le hook RenderScene (cl_network) coupe le
    rendu du monde tant que GetAlpha() >= 255, le fondu de fermeture se fait
    donc côté Lua (AlphaTo) pour relancer le rendu du monde pendant le fade.

    Clients 32 bits (ou "sunset_ui_lua 1") : même écran en Lua pur, construit
    sur le même cadre par cl_interfaces_lua.lua (vFrame.bLuaMenu = true). Les
    appels Lua -> JS y deviennent des méthodes du cadre (vFrame:SPLProgress...).
]]

SPL = SPL or {}
SPL.MainMenu = nil

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "ButtonClick",
    ["hover"] = "ButtonHover"
}

-- Échappe une string pour l'injecter dans un string literal JS entre quotes
local function JsStr(s)
    s = tostring(s or "")
    return (s:gsub("\\", "\\\\"):gsub("'", "\\'"):gsub("\r", ""):gsub("\n", "\\n"))
end

-- Construit le payload envoyé au JS (textes, logo, boutons, AFK auto)
local function BuildPayload(sView)

    local sJoinLabel = "Rejoindre"
    local tButtons = {}

    for i, tBtn in ipairs(SPL.Config.Buttons or {}) do
        if tBtn.bIsJoinButton then
            sJoinLabel = tBtn.sName or sJoinLabel
        else
            tButtons[#tButtons + 1] = {
                idx = i,
                name = tBtn.sName or "",
                type = string.lower(tBtn.sType or "default")
            }
        end
    end

    local tPayload = {
        view = sView or "home",
        logo = SPL.Config.LogoURL or "",
        server = SPL.Config.ServerName or "",
        welcome = SPL.Config.WelcomeText or "",
        joinLabel = sJoinLabel,
        buttons = tButtons,
        warning = SPL.Config.EnableWarningText and SPL.Config.WarningText or ""
    }

    if SPL.Config.EnableAutoAFK then
        tPayload.afk = {
            delay = SPL.Config.AutoAFKDelay or 300,
            text = SPL.Config.AutoAFKText or "%s"
        }
    end

    -- Avertissement 32 bits (uniquement si le client tourne en x86)
    if SPL.Config.Enable32BitWarning and SPL:Is32Bit() then
        local tSteps = {}
        for _, sStep in ipairs(SPL.Config.Warning32BitSteps or {}) do
            tSteps[#tSteps + 1] = sStep
        end

        tPayload.x86 = {
            title = SPL.Config.Warning32BitTitle or "",
            text = SPL.Config.Warning32BitText or "",
            steps = tSteps,
            note = SPL.Config.Warning32BitNote or "",
            btn = SPL.Config.Warning32BitButton or "J'ai compris",
            delay = math.max(0, tonumber(SPL.Config.Warning32BitDelay) or 0)
        }
    end

    return tPayload

end

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326;
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.18);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --amber:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 56, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:var(--bg0)}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit}

#app{position:absolute;left:0;top:0;right:0;bottom:0;transition:opacity .3s ease}
body.closing #app{opacity:0}

/* ---------- Fond ---------- */
#bg{position:absolute;left:0;top:0;right:0;bottom:0;background:
    radial-gradient(ellipse at 50% -20%, #1a2142 0%, rgba(26,33,66,0) 55%),
    radial-gradient(ellipse at 50% 120%, #120f22 0%, rgba(18,15,34,0) 60%),
    linear-gradient(180deg,#0e1228,#0a0d1c 60%,#08090f)}
.orb{position:absolute;border-radius:50%;pointer-events:none}
#orb1{width:52rem;height:52rem;left:-16rem;top:-18rem;background:radial-gradient(circle,rgba(255,122,72,.16) 0%,rgba(255,122,72,.07) 40%,transparent 68%);animation:drift1 16s ease-in-out infinite alternate}
#orb2{width:56rem;height:56rem;right:-18rem;bottom:-20rem;background:radial-gradient(circle,rgba(120,80,255,.15) 0%,rgba(120,80,255,.06) 40%,transparent 68%);animation:drift2 19s ease-in-out infinite alternate}
@keyframes drift1{to{transform:translate(4rem,3rem)}}
@keyframes drift2{to{transform:translate(-4rem,-3rem)}}
#grid{position:absolute;left:0;top:0;right:0;bottom:0;pointer-events:none;
    background-image:linear-gradient(rgba(255,255,255,.03) 1px,transparent 1px),linear-gradient(90deg,rgba(255,255,255,.03) 1px,transparent 1px);
    background-size:3.2rem 3.2rem;
    -webkit-mask-image:radial-gradient(ellipse at 50% 45%,#000 15%,transparent 75%)}
#pts{position:absolute;left:0;top:0;right:0;bottom:0;overflow:hidden;pointer-events:none}
#pts i{position:absolute;border-radius:50%;background:rgba(255,255,255,.4);box-shadow:0 0 .4rem rgba(255,255,255,.3);animation:floaty linear infinite;opacity:0}
@keyframes floaty{0%{transform:translateY(0);opacity:0}25%{opacity:.6}60%{opacity:.35}100%{transform:translateY(-7rem);opacity:0}}
#vig{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at center,transparent 55%,rgba(0,0,0,.45));pointer-events:none}

/* ---------- Vues ---------- */
.view{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;align-items:center;justify-content:center;opacity:0;pointer-events:none;transform:scale(.985);transition:opacity .35s ease,transform .35s ease}
.view.on{opacity:1;pointer-events:auto;transform:scale(1)}

/* ---------- Accueil ---------- */
.hero{display:flex;flex-direction:column;align-items:center}
.hero>*{opacity:0;animation:rise .6s cubic-bezier(.2,.7,.3,1) forwards}
.hero>*:nth-child(1){animation-delay:.08s}
.hero>*:nth-child(2){animation-delay:.16s}
.hero>*:nth-child(3){animation-delay:.28s}
.hero>*:nth-child(4){animation-delay:.38s}
.hero>*:nth-child(5){animation-delay:.46s}
.hero>*:nth-child(6){animation-delay:.56s}
@keyframes rise{from{opacity:0;transform:translateY(1.1rem)}to{opacity:1;transform:translateY(0)}}

.eyebrow{font-size:.92rem;letter-spacing:.45em;text-indent:.45em;text-transform:uppercase;color:var(--muted);font-weight:800;margin-bottom:1.2rem}
#logoBox{height:7.5rem;display:flex;align-items:center;justify-content:center;margin-bottom:2.4rem}
#logoBox img{max-height:100%;max-width:32rem;filter:drop-shadow(0 .8rem 2rem rgba(0,0,0,.55))}
#logoFb{display:none;font-size:4.2rem;font-weight:800;letter-spacing:.06em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;filter:drop-shadow(0 .6rem 1.6rem rgba(255,99,79,.3))}

#joinBtn{position:relative;display:flex;align-items:center;gap:.9rem;padding:1.05rem 2.4rem 1.05rem 1.4rem;border:none;border-radius:1rem;background:var(--grad);color:#fff;font-weight:800;font-size:1.15rem;cursor:pointer;transition:transform .18s ease,filter .18s ease;box-shadow:0 .9rem 2.6rem rgba(255,99,79,.38)}
#joinBtn:hover{transform:translateY(-2px);filter:brightness(1.1)}
#joinBtn:active{transform:scale(.97)}
#joinBtn:before{content:'';position:absolute;left:-3px;top:-3px;right:-3px;bottom:-3px;border-radius:1.2rem;background:var(--grad);filter:blur(16px);z-index:-1;animation:breath 2.6s ease-in-out infinite}
@keyframes breath{0%,100%{opacity:.3;transform:scale(.97)}50%{opacity:.65;transform:scale(1.04)}}
#joinBtn .jIco{display:flex;width:2.2rem;height:2.2rem;border-radius:.65rem;background:rgba(255,255,255,.18);align-items:center;justify-content:center}
#joinBtn .jIco svg{width:1rem;height:1rem}
#joinBtn .arr{display:flex;opacity:.85;transition:transform .18s ease}
#joinBtn:hover .arr{transform:translateX(.3rem)}
#joinBtn .arr svg{width:1rem;height:1rem}

.orWrap{display:flex;align-items:center;gap:1rem;margin-top:1.9rem;color:var(--muted2);font-size:.7rem;font-weight:800;letter-spacing:.22em;text-indent:.22em;text-transform:uppercase}
.orWrap:before,.orWrap:after{content:'';width:6rem;height:1px;background:linear-gradient(90deg,transparent,var(--stroke2));}
.orWrap:after{background:linear-gradient(90deg,var(--stroke2),transparent)}

#secRow{display:flex;gap:.8rem;margin-top:1rem}
.sb{display:flex;align-items:center;gap:.65rem;padding:.78rem 1.2rem;border-radius:.8rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:700;font-size:.95rem;cursor:pointer;transition:all .18s ease}
.sb:hover{color:var(--txt);background:var(--card2);transform:translateY(-2px);border-color:var(--stroke2)}
.sb:active{transform:scale(.97)}
.sb svg{width:1.05rem;height:1.05rem}
.sb .ext{display:flex;opacity:.4}
.sb .ext svg{width:.8rem;height:.8rem}
.sb.discord:hover{border-color:rgba(88,101,242,.65);color:#b6bdff;box-shadow:0 .4rem 1.4rem rgba(88,101,242,.25)}
.sb.boutique:hover{border-color:rgba(255,194,75,.55);color:var(--amber);box-shadow:0 .4rem 1.4rem rgba(255,194,75,.18)}

#afkChip{display:none;align-items:center;gap:.6rem;margin-top:2rem;padding:.6rem 1.15rem;border-radius:2rem;background:rgba(255,194,75,.07);border:1px solid rgba(255,194,75,.25);color:var(--amber);font-size:.84rem;font-weight:600}
#afkChip .ico{display:flex}
#afkChip svg{width:.95rem;height:.95rem}
#afkChip b{font-variant-numeric:tabular-nums;font-weight:800;margin:0 .25rem}

/* ---------- Chargement ---------- */
.loadBox{display:flex;flex-direction:column;align-items:center;width:40rem;max-width:88vw}
#loadLogoBox{height:4.2rem;display:flex;align-items:center;justify-content:center;margin-bottom:2.2rem}
#loadLogoBox img{max-height:100%;max-width:18rem;filter:drop-shadow(0 .5rem 1.4rem rgba(0,0,0,.5))}
#loadLogoFb{display:none;font-size:2rem;font-weight:800;letter-spacing:.06em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}

#doneIco{display:none;width:5rem;height:5rem;border-radius:50%;background:rgba(46,230,168,.1);border:1px solid rgba(46,230,168,.45);color:var(--green);align-items:center;justify-content:center;margin-bottom:1.4rem;box-shadow:0 0 2.4rem rgba(46,230,168,.25);animation:pop .5s cubic-bezier(.2,.85,.3,1.35)}
#doneIco svg{width:2.2rem;height:2.2rem}
@keyframes pop{from{opacity:0;transform:scale(.4)}to{opacity:1;transform:scale(1)}}

#steps{display:flex;align-items:center;gap:.7rem;margin-bottom:1.5rem}
.stepDot{width:2.5rem;height:2.5rem;border-radius:50%;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--muted2);transition:all .35s ease}
.stepDot svg{width:1.05rem;height:1.05rem}
.stepDot.on{background:var(--grad);color:#fff;border-color:transparent;box-shadow:0 .35rem 1.4rem rgba(255,99,79,.45)}
.stepDot.done{background:rgba(46,230,168,.12);color:var(--green);border-color:rgba(46,230,168,.45)}
.stepLine{width:4.5rem;height:2px;background:var(--stroke);position:relative;overflow:hidden;border-radius:1px}
.stepLine i{position:absolute;left:0;top:0;bottom:0;width:0;background:var(--grad);transition:width .5s ease}
.stepLine.done i{width:100%}

#stTitle{font-size:1.5rem;font-weight:800;text-align:center}
#stDesc{font-size:.9rem;color:var(--muted);font-weight:500;margin-top:.45rem;text-align:center}

.barWrap{width:100%;margin-top:2.1rem}
.barTop{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:.55rem}
#pct{font-size:1.5rem;font-weight:800;font-variant-numeric:tabular-nums;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#cnt{font-size:.8rem;color:var(--muted2);font-weight:700;font-variant-numeric:tabular-nums}
.bar{width:100%;height:1.05rem;border-radius:1rem;background:rgba(255,255,255,.06);border:1px solid var(--stroke);overflow:hidden;position:relative}
#fill{height:100%;width:0%;border-radius:1rem;background:var(--grad);box-shadow:0 0 1.2rem rgba(255,122,72,.55);position:relative;overflow:hidden;min-width:0}
.sheen{position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(110deg,transparent 30%,rgba(255,255,255,.4) 50%,transparent 70%);animation:sheen 1.5s linear infinite}
@keyframes sheen{from{transform:translateX(-100%)}to{transform:translateX(100%)}}
.mChip{height:1.8rem;margin-top:.8rem;display:flex;align-items:center;justify-content:center}
#mName{font-family:Consolas,monospace;font-size:.76rem;color:var(--muted2);background:var(--card);border:1px solid var(--stroke);border-radius:.5rem;padding:.28rem .7rem;max-width:100%;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#mName:empty{display:none}

/* ---------- Avertissement bas de page ---------- */
#warn{position:absolute;bottom:1.7rem;left:0;right:0;display:none;align-items:center;justify-content:center;gap:.55rem;color:var(--muted2);font-size:.84rem;font-weight:600}
#warn svg{width:.95rem;height:.95rem;color:var(--amber);opacity:.8}

/* ---------- Pop-up "jeu en 32 bits" ---------- */
#m32{position:absolute;left:0;top:0;right:0;bottom:0;z-index:50;display:none;align-items:center;justify-content:center;background:rgba(4,6,14,.72)}
#m32.on{display:flex;animation:fade .28s ease}
@keyframes fade{from{opacity:0}to{opacity:1}}
#m32card{width:60rem;max-width:92vw;border-radius:1.2rem;background:linear-gradient(180deg,#151a33,#0d1122);border:1px solid rgba(255,194,75,.3);box-shadow:0 1.8rem 5rem rgba(0,0,0,.65),0 0 3rem rgba(255,177,85,.07);animation:mIn .38s cubic-bezier(.2,.85,.3,1.25);overflow:hidden}
@keyframes mIn{from{opacity:0;transform:translateY(1.2rem) scale(.96)}to{opacity:1;transform:none}}
#m32card .hd{display:flex;align-items:center;gap:1rem;padding:1.5rem 1.8rem 0}
#m32card .hd .ic{width:2.8rem;height:2.8rem;flex-shrink:0;border-radius:.75rem;display:flex;align-items:center;justify-content:center;color:var(--amber);background:rgba(255,194,75,.12);border:1px solid rgba(255,194,75,.42)}
#m32card .hd .ic svg{width:1.45rem;height:1.45rem}
#m32card .hd h3{font-size:1.45rem;font-weight:800;line-height:1.2}
#m32card .hd .tag{margin-left:auto;flex-shrink:0;padding:.3rem .7rem;border-radius:.45rem;background:rgba(255,93,108,.12);border:1px solid rgba(255,93,108,.4);color:var(--red);font-size:.68rem;font-weight:800;letter-spacing:.12em;text-indent:.12em;text-transform:uppercase}
#m32txt{padding:1rem 1.8rem 0;font-size:.92rem;line-height:1.6;color:var(--muted);font-weight:500}
#m32cols{display:flex;gap:1.6rem;align-items:center;padding:1.4rem 1.8rem 0}
#m32steps{flex:1;display:flex;flex-direction:column;gap:.85rem}
#m32steps li{list-style:none;display:flex;align-items:flex-start;gap:.75rem;font-size:.92rem;line-height:1.45;color:var(--txt);font-weight:600}
#m32steps .n{width:1.6rem;height:1.6rem;flex-shrink:0;margin-top:.05rem;border-radius:50%;background:var(--grad);color:#fff;font-size:.78rem;font-weight:800;display:flex;align-items:center;justify-content:center;box-shadow:0 .2rem .8rem rgba(255,99,79,.35)}
#m32note{margin-top:.3rem;display:flex;gap:.55rem;align-items:flex-start;font-size:.78rem;line-height:1.45;color:var(--muted2);font-weight:500}
#m32note svg{width:.9rem;height:.9rem;margin-top:.12rem;opacity:.7}
#m32foot{display:flex;align-items:center;gap:1rem;padding:1.5rem 1.8rem 1.6rem}
#m32ok{margin-left:auto;padding:.85rem 1.9rem;border:none;border-radius:.8rem;background:var(--grad);color:#fff;font-size:1rem;font-weight:800;cursor:pointer;transition:transform .18s ease,filter .18s ease;box-shadow:0 .6rem 1.8rem rgba(255,99,79,.32)}
#m32ok:hover{transform:translateY(-2px);filter:brightness(1.1)}
#m32ok:active{transform:scale(.97)}
#m32ok.wait{background:var(--card2);color:var(--muted2);box-shadow:none;cursor:default;pointer-events:none}
#m32hint{font-size:.8rem;color:var(--muted2);font-weight:600}

/* Reproduction de la fenêtre Steam */
.stw{width:24rem;flex-shrink:0;border-radius:.6rem;background:#22252c;border:1px solid rgba(255,255,255,.08);box-shadow:0 .8rem 2.2rem rgba(0,0,0,.45);padding:1rem;font-size:.8rem;color:#c7d0dd}
.stw .sTitle{display:flex;align-items:center;font-size:1.05rem;font-weight:700;color:#fff;margin-bottom:.9rem}
.stw .sTitle i{margin-left:auto;font-style:normal;color:#6b7280}
.stw .sLbl{font-size:.62rem;font-weight:800;letter-spacing:.1em;text-indent:.1em;text-transform:uppercase;color:#7b91a8;margin-bottom:.5rem}
.stw .sList{background:#1a1d23;border-radius:.35rem;padding:.5rem}
.stw .sOpt{position:relative;display:flex;align-items:center;gap:.6rem;padding:.55rem .6rem;border-radius:.3rem}
.stw .sOpt.sel{background:rgba(42,127,212,.1);outline:2px solid var(--amber);outline-offset:-1px;color:#fff;font-weight:700}
.stw .rad{width:.85rem;height:.85rem;border-radius:50%;background:#fff;flex-shrink:0;position:relative}
.stw .rad.on{background:#1a9fff;box-shadow:inset 0 0 0 .18rem #fff}
.stw .sChk{position:relative;display:flex;align-items:center;gap:.6rem;margin-top:.8rem;padding:.2rem 0}
.stw .box{width:.95rem;height:.95rem;border-radius:.2rem;background:#1a9fff;color:#fff;font-size:.65rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;outline:2px solid var(--amber);outline-offset:2px}
.stw .sFoot{display:flex;justify-content:center;gap:.6rem;margin-top:1.1rem}
.stw .sBtn{position:relative;padding:.45rem 1.5rem;border-radius:.25rem;background:#3d4450;color:#c7d0dd;font-weight:600}
.stw .sBtn.play{background:#2a7fd4;color:#fff;outline:2px solid var(--amber);outline-offset:2px}
</style>
</head>
<body>
<div id="app">
    <div id="bg"></div>
    <div class="orb" id="orb1"></div>
    <div class="orb" id="orb2"></div>
    <div id="grid"></div>
    <div id="pts"></div>
    <div id="vig"></div>

    <div id="vHome" class="view">
        <div class="hero">
            <div class="eyebrow" id="welcome"></div>
            <div id="logoBox"><img id="logo" alt=""><span id="logoFb"></span></div>
            <button id="joinBtn"><span class="jIco" id="jIco"></span><span id="jLabel"></span><span class="arr" id="jArr"></span></button>
            <div class="orWrap" id="orWrap">Liens utiles</div>
            <div id="secRow"></div>
            <div id="afkChip"></div>
        </div>
    </div>

    <div id="vLoad" class="view">
        <div class="loadBox">
            <div id="loadLogoBox"><img id="loadLogo" alt=""><span id="loadLogoFb"></span></div>
            <div id="doneIco"></div>
            <div id="steps">
                <div class="stepDot" id="dot1"></div>
                <div class="stepLine" id="line1"><i></i></div>
                <div class="stepDot" id="dot2"></div>
            </div>
            <h2 id="stTitle"></h2>
            <p id="stDesc"></p>
            <div class="barWrap">
                <div class="barTop"><span id="pct">0%</span><span id="cnt"></span></div>
                <div class="bar"><div id="fill"><div class="sheen"></div></div></div>
                <div class="mChip"><span id="mName"></span></div>
            </div>
        </div>
    </div>

    <div id="warn"><span id="warnIco"></span><span id="warnTxt"></span></div>

    <div id="m32">
        <div id="m32card">
            <div class="hd">
                <span class="ic" id="m32ico"></span>
                <h3 id="m32title"></h3>
                <span class="tag">32 bits</span>
            </div>
            <p id="m32txt"></p>
            <div id="m32cols">
                <div class="stw">
                    <div class="sTitle">Garry's Mod<i>&#10005;</i></div>
                    <div class="sLbl">Sélectionnez une option de lancement (2)</div>
                    <div class="sList">
                        <div class="sOpt"><span class="rad"></span>Jouer à Garry's Mod</div>
                        <div class="sOpt sel"><span class="rad on"></span>Play Garry's Mod (64-bit)</div>
                    </div>
                    <div class="sChk"><span class="box">&#10003;</span>Toujours utiliser cette option</div>
                    <div class="sFoot">
                        <span class="sBtn play">Jouer</span>
                        <span class="sBtn">Annuler</span>
                    </div>
                </div>
                <div>
                    <ol id="m32steps"></ol>
                    <div id="m32note"></div>
                </div>
            </div>
            <div id="m32foot">
                <span id="m32hint"></span>
                <button id="m32ok"></button>
            </div>
        </div>
    </div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- Icônes (style feather, stroke) ---------- */
var ICONS = {
    play:'<polygon points="6 4 20 12 6 20 6 4"/>',
    msg:'<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>',
    tool:'<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
    cart:'<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>',
    external:'<path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/>',
    clock:'<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
    alert:'<path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/>',
    check:'<polyline points="20 6 9 17 4 12"/>',
    box:'<path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/>',
    db:'<ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"/><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"/>',
    chevR:'<polyline points="9 18 15 12 9 6"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(ICONS[n]||ICONS.external)+'</svg>';}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}

var STAGES={
    1:{t:'Chargement des modèles',d:'Préparation des modèles pour votre expérience de jeu...'},
    2:{t:'Synchronisation des données',d:'Synchronisation de vos données avec le serveur...'},
    3:{t:'Chargement terminé !',d:'Téléportation en ville...'}
};

var state={started:false,closing:false,stage:0,target:0,shown:0,dataT0:0,dataDur:0};

function showView(v){
    document.getElementById('vHome').classList.toggle('on',v==='home');
    document.getElementById('vLoad').classList.toggle('on',v==='load');
}

/* ---------- Étapes du chargement ---------- */
function setStage(n){
    if(state.stage===n)return;
    state.stage=n;
    var d1=document.getElementById('dot1'),d2=document.getElementById('dot2'),l1=document.getElementById('line1');
    var st=STAGES[n]||STAGES[1];
    document.getElementById('stTitle').textContent=st.t;
    document.getElementById('stDesc').textContent=st.d;
    if(n===1){
        d1.className='stepDot on';d2.className='stepDot';l1.className='stepLine';
    }else if(n===2){
        d1.className='stepDot done';d1.innerHTML=I('check');
        d2.className='stepDot on';l1.className='stepLine done';
        state.shown=0;state.target=0;
        document.getElementById('cnt').textContent='';
        document.getElementById('mName').textContent='';
    }else if(n===3){
        d1.className='stepDot done';d2.className='stepDot done';d2.innerHTML=I('check');
        document.getElementById('steps').style.display='none';
        document.getElementById('doneIco').style.display='flex';
        state.target=100;state.dataDur=0;
        document.getElementById('cnt').textContent='';
        document.getElementById('mName').textContent='';
    }
}

/* ---------- Animation de la barre (lissée via rAF) ---------- */
function loop(){
    if(state.stage===2&&state.dataDur>0){
        state.target=Math.min(100,(Date.now()-state.dataT0)/state.dataDur*100);
    }
    state.shown+=(state.target-state.shown)*0.12;
    if(state.target-state.shown<0.05)state.shown=state.target;
    document.getElementById('fill').style.width=state.shown+'%';
    document.getElementById('pct').textContent=Math.floor(state.shown)+'%';
    requestAnimationFrame(loop);
}

/* ---------- API appelée depuis le Lua ---------- */
window.SPLShowLoading=function(){
    if(state.started)return;
    state.started=true;setStage(1);showView('load');
};
window.SPLProgress=function(p,i,t,m){
    if(state.stage!==1)setStage(1);
    state.target=Math.max(0,Math.min(100,Number(p)||0));
    document.getElementById('cnt').textContent=(t>0)?(i+' / '+t):'';
    var base=String(m||'');
    var sl=base.lastIndexOf('/');
    document.getElementById('mName').textContent=(sl>=0)?base.substring(sl+1):base;
};
window.SPLData=function(ms){
    setStage(2);
    state.dataT0=Date.now();
    state.dataDur=Math.max(300,Number(ms)||1000);
};
window.SPLDone=function(){setStage(3);};
window.SPLClose=function(){
    state.closing=true;
    document.body.classList.add('closing');
};

/* ---------- Pop-up "jeu en 32 bits" ---------- */
function hide32(){
    var m=document.getElementById('m32');
    if(m)m.classList.remove('on');
}
window.SPLShow32=function(d){
    d=d||DATA.x86;
    if(!d)return;
    var ok=document.getElementById('m32ok');
    document.getElementById('m32ico').innerHTML=I('alert');
    document.getElementById('m32title').textContent=d.title||'';
    document.getElementById('m32txt').textContent=d.text||'';

    var ol=document.getElementById('m32steps');
    ol.innerHTML='';
    // util.TableToJSON sérialise une table vide en objet: on sécurise
    var steps=(d.steps&&d.steps.length)?d.steps:[];
    steps.forEach(function(s,i){
        var li=document.createElement('li');
        li.innerHTML='<span class="n">'+(i+1)+'</span><span>'+esc(s)+'</span>';
        ol.appendChild(li);
    });

    var note=document.getElementById('m32note');
    if(d.note){note.innerHTML=I('alert')+'<span>'+esc(d.note)+'</span>';note.style.display='flex';}
    else{note.style.display='none';}

    var lbl=d.btn||'J\'ai compris';
    ok.textContent=lbl;
    ok.onclick=function(){snd('click');hide32();};
    ok.onmouseenter=function(){snd('hover');};

    var left=Math.floor(Number(d.delay)||0);
    if(left>0){
        ok.className='wait';
        ok.textContent=lbl+' ('+left+')';
        var iv=setInterval(function(){
            left--;
            if(left>0){ok.textContent=lbl+' ('+left+')';return;}
            clearInterval(iv);
            ok.className='';
            ok.textContent=lbl;
        },1000);
    }else{
        ok.className='';
    }

    document.getElementById('m32').classList.add('on');
};

/* ---------- Lancement du chargement ---------- */
function startLoading(afk){
    if(state.started||state.closing)return;
    state.started=true;
    hide32();
    setStage(1);
    showView('load');
    try{gmod.StartLoading(afk?true:false);}catch(e){}
}

/* ---------- Init ---------- */
function btnIcon(name){
    name=(name||'').toLowerCase();
    if(name.indexOf('disc')>=0)return 'msg';
    if(name.indexOf('work')>=0)return 'tool';
    if(name.indexOf('bout')>=0||name.indexOf('shop')>=0)return 'cart';
    return 'external';
}
function initLogo(imgId,fbId){
    var im=document.getElementById(imgId),fb=document.getElementById(fbId);
    fb.textContent=DATA.server||'';
    if(DATA.logo){
        im.src=DATA.logo;
        im.onerror=function(){im.style.display='none';fb.style.display='inline';};
    }else{
        im.style.display='none';fb.style.display='inline';
    }
}
function init(){
    document.getElementById('welcome').textContent=DATA.welcome||'';
    initLogo('logo','logoFb');
    initLogo('loadLogo','loadLogoFb');
    document.getElementById('jIco').innerHTML=I('play');
    document.getElementById('jArr').innerHTML=I('chevR');
    document.getElementById('jLabel').textContent=DATA.joinLabel||'Rejoindre';
    document.getElementById('dot1').innerHTML=I('box');
    document.getElementById('dot2').innerHTML=I('db');
    document.getElementById('doneIco').innerHTML=I('check');

    var jb=document.getElementById('joinBtn');
    jb.onclick=function(){snd('click');startLoading(false);};
    jb.onmouseenter=function(){snd('hover');};

    // util.TableToJSON peut sérialiser une table vide en objet: on sécurise
    var btns=(DATA.buttons&&DATA.buttons.length)?DATA.buttons:[];
    var row=document.getElementById('secRow');
    btns.forEach(function(b){
        var el=document.createElement('button');
        el.className='sb '+String(b.type||'default').toLowerCase();
        el.innerHTML=I(btnIcon(b.name))+'<span>'+esc(b.name)+'</span><span class="ext">'+I('external')+'</span>';
        el.onclick=function(){snd('click');try{gmod.Action(b.idx);}catch(e){}};
        el.onmouseenter=function(){snd('hover');};
        row.appendChild(el);
    });
    if(!btns.length){
        row.style.display='none';
        document.getElementById('orWrap').style.display='none';
    }

    if(DATA.warning){
        document.getElementById('warnIco').innerHTML=I('alert');
        document.getElementById('warnTxt').textContent=DATA.warning;
        document.getElementById('warn').style.display='flex';
    }

    if(DATA.afk&&DATA.afk.delay>0){
        var chip=document.getElementById('afkChip');
        var parts=String(DATA.afk.text||'%s').split('%s');
        chip.innerHTML='<span class="ico">'+I('clock')+'</span><span>'+esc(parts[0]||'')+'<b id="afkT">--:--</b>'+esc(parts.slice(1).join(''))+'</span>';
        chip.style.display='inline-flex';
        var end=Date.now()+DATA.afk.delay*1000;
        setInterval(function(){
            var r=Math.max(0,Math.ceil((end-Date.now())/1000));
            var mm=Math.floor(r/60),ss=r%60;
            var el=document.getElementById('afkT');
            if(el)el.textContent=(mm<10?'0':'')+mm+':'+(ss<10?'0':'')+ss;
            if(r<=0)startLoading(true);
        },250);
    }

    // Particules décoratives du fond
    var pts=document.getElementById('pts');
    for(var i=0;i<22;i++){
        var s=document.createElement('i');
        var sz=0.12+(i%4)*0.05;
        s.style.left=((i*37+13)%100)+'%';
        s.style.top=(18+(i*53)%72)+'%';
        s.style.width=sz+'rem';
        s.style.height=sz+'rem';
        s.style.animationDuration=(7+(i%7)*1.7)+'s';
        s.style.animationDelay=(-(i*1.3))+'s';
        pts.appendChild(s);
    }

    if(DATA.view==='loading'){
        state.started=true;
        setStage(1);
        showView('load');
    }else{
        showView('home');
        // Avertissement 32 bits par dessus l'accueil (jamais pendant le chargement)
        if(DATA.x86)SPLShow32(DATA.x86);
    }
    requestAnimationFrame(loop);
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================
-- CRÉATION DU PANEL DHTML PLEIN ÉCRAN
-- ============================================

local function CreateMenuPanel(sView)

    if IsValid(SPL.MainMenu) then
        SPL.MainMenu:Remove()
    end

    SPL.IsInMenu = true
    SPL.LoadingStarted = false

    -- Désactiver les hooks de rendu pour optimiser pendant le menu
    SPL:DisableHooks()

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    -- Pas de saisie clavier nécessaire (aucun champ texte), on laisse les
    -- binds bloqués par le hook PlayerBindPress (cl_network)
    vFrame:SetKeyboardInputEnabled(false)
    function vFrame:Paint(w, h) end

    function vFrame:OnRemove()
        -- Sécurité: stoppe les timers de chargement si le menu disparaît
        timer.Remove("SPL:PrecacheModels")
        timer.Remove("SPL:DataStage")
    end

    -- Client 32 bits : version Lua (cl_interfaces_lua.lua). Le DHTML plein
    -- écran lance un navigateur Chromium que l'espace mémoire 32 bits ne peut
    -- plus contenir (crash à l'ouverture). Même cadre, même payload.
    if SPL.UseLuaMenu and SPL:UseLuaMenu() then
        local bOk, sErr = pcall(SPL.BuildLuaMenu, SPL, vFrame, BuildPayload(sView))
        if bOk then
            SPL.MainMenu = vFrame
            return vFrame
        end
        ErrorNoHalt("[SPL] Interface Lua indisponible, retour au HTML : " .. tostring(sErr) .. "\n")
        vFrame:Clear()
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vFrame.vHTML = vHTML

    -- ============================================
    -- BRIDGE JS -> LUA
    -- ============================================

    -- Clic sur "Rejoindre" ou compte à rebours AFK écoulé (bAfk = true)
    vHTML:AddFunction("gmod", "StartLoading", function(bAfk)
        SPL:BeginLoading(tobool(bAfk))
    end)

    -- Boutons secondaires: exécute la fcFunction de la config (Discord, etc.)
    vHTML:AddFunction("gmod", "Action", function(iIdx)
        local tBtn = SPL.Config.Buttons[math.floor(tonumber(iIdx) or 0)]
        if tBtn and not tBtn.bIsJoinButton and isfunction(tBtn.fcFunction) then
            tBtn.fcFunction()
        end
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sType = tUISounds[sKey]
        if sType then SPL:PlaySound(sType) end
    end)

    -- Page chargée (rien à faire ici: pas de focus clavier à donner)
    vHTML:AddFunction("gmod", "Ready", function() end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload(sView)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    SPL.MainMenu = vFrame

    return vFrame

end

-- ============================================
-- MENU PRINCIPAL
-- ============================================

function SPL:OpenMainMenu()
    CreateMenuPanel("home")
end

-- ============================================
-- CHARGEMENT (précache modèles + données)
-- ============================================

-- Pilote le chargement et pousse la progression au JS (ou au panel Lua des
-- clients 32 bits : mêmes appels, en méthodes du cadre).
-- Appelé par le bridge (clic Rejoindre / AFK auto) ou par OpenLoadingMenu.
function SPL:BeginLoading(bAutoAFK)

    if self.LoadingStarted then return end

    local vFrame = self.MainMenu
    if not IsValid(vFrame) or not (vFrame.bLuaMenu or IsValid(vFrame.vHTML)) then return end

    self.LoadingStarted = true
    bAutoAFK = bAutoAFK and true or false

    local vHTML = vFrame.vHTML       -- nil en version Lua
    local bLua = vFrame.bLuaMenu == true

    -- Stage 2: données serveur (la barre s'anime toute seule côté JS, le
    -- serveur charge les données en parallèle sur la même durée)
    local function StartStage2()
        if not IsValid(vFrame) then return end

        -- Modèles chargés -> le serveur lance le chargement des données.
        -- Toujours envoyé, même sans modèle à précharger, pour que
        -- LoadPlayerDatas tourne dans tous les cas (machine à états 0->1->2).
        net.Start("SPL:LoadingProgress")
            net.WriteUInt(1, 8)
        net.SendToServer()

        timer.Simple(0.5, function()
            if not IsValid(vFrame) or not (bLua or IsValid(vHTML)) then return end

            local iDataCount = #SPL:GetAllDatas()
            local fDuration = math.max(1, iDataCount * SPL.Config.TimePerData)
            if bLua then
                vFrame:SPLData(math.floor(fDuration * 1000))
            else
                vHTML:QueueJavascript("window.SPLData && SPLData(" .. math.floor(fDuration * 1000) .. ");")
            end

            timer.Create("SPL:DataStage", fDuration + 0.2, 1, function()
                if not IsValid(vFrame) then return end

                SPL:PlaySound("LoadingComplete")

                net.Start("SPL:LoadingProgress")
                    net.WriteUInt(2, 8)
                    net.WriteBool(bAutoAFK) -- Envoi auto en Zone AFK ?
                net.SendToServer()

                if bLua then
                    vFrame:SPLDone()
                elseif IsValid(vHTML) then
                    vHTML:QueueJavascript("window.SPLDone && SPLDone();")
                end

                -- Laisser l'écran "terminé" visible un instant, puis fondu.
                -- AlphaTo < 255 => le hook RenderScene (cl_network) relance le
                -- rendu du monde pendant le fondu (pas de flash noir).
                timer.Simple(0.9, function()
                    if not IsValid(vFrame) then return end
                    vFrame:AlphaTo(0, 0.4, 0, function()
                        if IsValid(vFrame) then vFrame:Remove() end
                        SPL.IsInMenu = false
                        SPL:EnableHooks()
                    end)
                end)
            end)
        end)
    end

    -- Stage 1: précache des modèles, progression poussée au JS
    local tModels = self:GetModelsToLoad()

    if #tModels > 0 then
        if bLua then
            vFrame:SPLProgress(0, 0, #tModels, "")
        else
            vHTML:QueueJavascript("window.SPLProgress && SPLProgress(0,0," .. #tModels .. ",'');")
        end

        self:PrecacheModels(tModels,
            function(iCurrent, iTotal, sModel)
                if bLua then
                    if IsValid(vFrame) then vFrame:SPLProgress((iCurrent / iTotal) * 100, iCurrent, iTotal, sModel) end
                    return
                end
                if not IsValid(vHTML) then return end
                vHTML:QueueJavascript(string.format(
                    "window.SPLProgress && SPLProgress(%.2f,%d,%d,'%s');",
                    (iCurrent / iTotal) * 100, iCurrent, iTotal, JsStr(sModel)
                ))
            end,
            StartStage2
        )
    else
        StartStage2()
    end

end

-- Ouvre directement l'écran de chargement (net action 2 / debug).
-- Si le menu est déjà ouvert, on bascule juste la vue côté JS.
function SPL:OpenLoadingMenu(bAutoAFK)

    bAutoAFK = bAutoAFK and true or false

    if IsValid(self.MainMenu) and IsValid(self.MainMenu.vHTML) then
        self.MainMenu.vHTML:QueueJavascript("window.SPLShowLoading && SPLShowLoading();")
    elseif IsValid(self.MainMenu) and self.MainMenu.bLuaMenu then
        self.MainMenu:SPLShowLoading()
    else
        CreateMenuPanel("loading")
    end

    self:BeginLoading(bAutoAFK)

end

-- ============================================
-- FERMER LE MENU
-- ============================================

function SPL:CloseMenu()

    local vFrame = self.MainMenu

    if IsValid(vFrame) then
        if IsValid(vFrame.vHTML) then
            vFrame.vHTML:QueueJavascript("window.SPLClose && SPLClose();")
        elseif vFrame.bLuaMenu then
            vFrame:SPLClose()
        end
        vFrame:AlphaTo(0, 0.25, 0, function()
            if IsValid(vFrame) then vFrame:Remove() end
        end)
    end

    self.IsInMenu = false
    self:EnableHooks()

end

