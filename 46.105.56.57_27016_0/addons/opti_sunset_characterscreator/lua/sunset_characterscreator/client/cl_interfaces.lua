-- oink.industries
-- lua source: addons/opti_sunset_characterscreator/lua/sunset_characterscreator/client/cl_interfaces.lua
--[[
    Sunset Characters Creator - Interfaces Client (UI DHTML)

    Toute l'interface (slots, création, renommage, confirmation de suppression)
    est rendue en HTML/CSS/JS dans un panel DHTML plein écran, même pattern que
    opti_sunset_f4menu / opti_sunset_playerload.

    Communication:
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture,
                    toasts d'erreur via QueueJavascript (SCCToast)
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    Les aperçus 3D (slots, tuiles de modèles, aperçu de création) et l'avatar
    Steam restent des panels Lua (DModelPanel / Sunset:CercleAvatar) superposés
    au HTML : le JS envoie les rectangles (getBoundingClientRect) où les placer,
    après la fin des animations d'entrée (mesurer pendant un transform fausse
    les rects).
]]

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- Échappe une string pour l'injecter dans un string literal JS entre quotes
local function JsStr(s)
    s = tostring(s or "")
    return (s:gsub("\\", "\\\\"):gsub("'", "\\'"):gsub("\r", ""):gsub("\n", "\\n"))
end

-- ============================================
-- VÉRIFICATIONS DE NOM
-- ============================================

-- Valide une identité complète. Retourne nil si ok, sinon le message d'erreur.
-- Les règles (caractères autorisés + mots interdits) viennent des helpers
-- partagés de sh_config : client et serveur appliquent EXACTEMENT la même chose.
local function CheckIdentity(sFirstName, sLastName)

    -- ---- Prénom ----
    if not isstring(sFirstName) or sFirstName == "" or #sFirstName < 3 then
        return "Vous devez avoir un minimum de 3 caractères dans votre prénom"
    elseif #sFirstName > SCC.Config.MaxCharFirstName then
        return ("Vous ne devez pas dépasser la limite de %i caractères dans votre prénom"):format(SCC.Config.MaxCharFirstName)
    end

    if not SCC:IsNameCharsValid(sFirstName) then
        return "Votre prénom ne doit contenir ni espace, ni chiffre, ni caractère spécial"
    end

    if SCC:ContainsBlockedWord(sFirstName, SCC.Config.DisableWordsFirstName) then
        return "Vous avez utilisé un mot interdit dans votre prénom, veuillez en choisir un autre"
    end

    -- ---- Nom de famille ----
    if not isstring(sLastName) or sLastName == "" or #sLastName < 4 then
        return "Vous devez avoir un minimum de 4 caractères dans votre nom de famille"
    elseif #sLastName > SCC.Config.MaxCharLastName then
        return ("Vous ne devez pas dépasser la limite de %i caractères dans votre nom"):format(SCC.Config.MaxCharLastName)
    end

    if not SCC:IsNameCharsValid(sLastName) then
        return "Votre nom de famille ne doit contenir ni espace, ni chiffre, ni caractère spécial"
    end

    if SCC:ContainsBlockedWord(sLastName, SCC.Config.DisableWordsLastName) then
        return "Vous avez utilisé un mot interdit dans votre nom, veuillez en choisir un autre"
    end

    return nil

end

-- ============================================
-- PAYLOAD
-- ============================================

local function BuildPayload(tChars, bNoAnim)

    local sGroup = IsValid(LocalPlayer()) and LocalPlayer():GetUserGroup() or "user"
    local bAccessThree = SCC.Config.RanksAccessCharThree[sGroup] and true or false
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
    if not bAccessThree and SunsetVIP and IsValid(LocalPlayer()) then bAccessThree = SunsetVIP.Dans(LocalPlayer(), SCC.Config.RanksAccessCharThree) end

    local tSlots = {}
    for i = 1, 3 do
        if tChars[i] then
            tSlots[i] = { used = true, name = tChars[i].sName or "" }
        else
            tSlots[i] = { used = false, locked = (i == 3 and not bAccessThree) }
        end
    end

    return {
        noAnim = bNoAnim and true or false,
        server = SCC.Config.ServerName or "",
        logo = SCC.Config.LogoURL or "",
        player = IsValid(LocalPlayer()) and LocalPlayer():SteamName() or "Chargement...",
        slots = tSlots,
        models = #SCC.Config.ModelsAvailable,
        maxFirst = SCC.Config.MaxCharFirstName,
        maxLast = SCC.Config.MaxCharLastName
    }

end

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit}
input{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

#win{position:absolute;left:50%;top:50%;width:70rem;height:44.5rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.noanim #dim{animation-duration:0s}
body.noanim #win{animation-duration:0s}

body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

/* ---------- Header ---------- */
#top{height:4.8rem;flex-shrink:0;display:flex;align-items:center;gap:.9rem;padding:0 1.4rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015);position:relative;z-index:2}
#brand{flex:1;min-width:0;display:flex;align-items:center;gap:.9rem}
#logoImg{height:3rem;max-width:15rem;object-fit:contain;filter:drop-shadow(0 .3rem .8rem rgba(0,0,0,.45))}
#brandFb{display:none;align-items:center;gap:.7rem;min-width:0}
#brandFb h1{font-size:1.2rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.brandIco{width:2.7rem;height:2.7rem;border-radius:.8rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .35rem 1rem rgba(255,99,79,.35)}
.brandIco svg{width:1.3rem;height:1.3rem;color:#fff}
#brandSep{width:1px;height:2.1rem;background:var(--stroke2);flex-shrink:0}
#brandSub{font-size:.82rem;color:var(--muted);font-weight:700;white-space:nowrap}
#plyChip{display:flex;align-items:center;gap:.7rem;padding:.45rem .6rem .45rem .45rem;border-radius:2rem;background:var(--card);border:1px solid var(--stroke)}
#avRing{width:2.7rem;height:2.7rem;border-radius:50%;padding:2px;background:var(--grad);flex-shrink:0}
#avSlot{width:100%;height:100%;border-radius:50%;background:#0c1024;overflow:hidden}
#plyChip .ptx{min-width:0;padding-right:.4rem}
#plyChip b{display:block;font-size:.88rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#plyChip span{display:block;font-size:.7rem;color:var(--acc1);font-weight:800}

/* ---------- Slots ---------- */
#slots{flex:1;min-height:0;display:flex;gap:1rem;padding:1.1rem 1.4rem;position:relative;z-index:1}
.slot{flex:1;min-width:0;display:flex;flex-direction:column;background:var(--card);border:1px solid var(--stroke);border-radius:1rem;overflow:hidden;position:relative;opacity:0;animation:rise .5s cubic-bezier(.2,.7,.3,1) forwards}
.slot:nth-child(1){animation-delay:.10s}
.slot:nth-child(2){animation-delay:.18s}
.slot:nth-child(3){animation-delay:.26s}
body.noanim .slot{animation-duration:0s;animation-delay:0s}
@keyframes rise{from{opacity:0;transform:translateY(.9rem)}to{opacity:1;transform:translateY(0)}}
/* Label centré en haut du panneau, sans fond ni bordure (juste le texte).
   text-indent = letter-spacing compense l'espace de fin du letter-spacing. */
.slotTag{position:absolute;top:.95rem;left:0;right:0;text-align:center;line-height:1;font-size:.64rem;font-weight:800;letter-spacing:.16em;text-indent:.16em;color:var(--muted2);z-index:2;pointer-events:none}

/* bordure solide (le CEF GMod casse les tirets dans les coins arrondis).
   margin-top large : laisse une bande propre pour le label "SLOT n" centré */
.modelArea{flex:1;min-height:0;margin:2.4rem .9rem 0;border:1px solid rgba(255,255,255,.10);border-radius:.8rem;background:radial-gradient(ellipse at 50% 88%,rgba(255,122,72,.12),transparent 70%)}
.ident{padding:.75rem 1rem .15rem;text-align:center;flex-shrink:0}
.ident span{font-size:.62rem;letter-spacing:.18em;text-transform:uppercase;color:var(--muted2);font-weight:800}
.ident b{display:block;font-size:1.12rem;margin-top:.15rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.btns{padding:.85rem .9rem .9rem;display:flex;flex-direction:column;gap:.55rem;flex-shrink:0}
.btnRow{display:flex;gap:.55rem}
.btnRow .btn{flex:1}

.btn{padding:.72rem .9rem;border-radius:.7rem;border:none;font-weight:800;font-size:.86rem;cursor:pointer;transition:all .15s ease;display:flex;align-items:center;justify-content:center;gap:.45rem}
.btn svg{width:.95rem;height:.95rem}
.btn.go{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.3)}
.btn.go:hover{filter:brightness(1.12);transform:translateY(-1px)}
.btn.go:active{transform:scale(.97)}
.btn.ghost{background:var(--card2);color:var(--muted);border:1px solid var(--stroke)}
.btn.ghost:hover{color:var(--txt);border-color:var(--stroke2)}
.btn.danger{background:var(--card2);color:var(--muted);border:1px solid var(--stroke)}
.btn.danger:hover{color:#fff;background:rgba(255,93,108,.16);border-color:rgba(255,93,108,.5)}
.btn.dangerFull{background:linear-gradient(135deg,#ff5d6c,#ff2e63);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,46,99,.3)}
.btn.dangerFull:hover{filter:brightness(1.1)}

/* Slot vide / verrouillé */
.ctr{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.45rem;padding:1rem;text-align:center}
.plus{width:5.4rem;height:5.4rem;border-radius:50%;border:2px dashed rgba(255,255,255,.22);background:transparent;display:flex;align-items:center;justify-content:center;color:var(--muted);cursor:pointer;transition:all .2s ease;margin-bottom:.7rem}
.plus svg{width:1.9rem;height:1.9rem}
.plus:hover{border-color:transparent;background:var(--grad);color:#fff;box-shadow:0 .6rem 2rem rgba(255,99,79,.4);transform:scale(1.06)}
.plus:active{transform:scale(.98)}
.ctr h3{font-size:1.08rem;font-weight:800}
.ctr .sub{font-size:.8rem;color:var(--muted);font-weight:600}
.ctr .hint{font-size:.74rem;color:var(--muted2);font-weight:500;max-width:14rem;line-height:1.5;margin-top:.4rem}
.lockIco{width:5.4rem;height:5.4rem;border-radius:50%;background:rgba(255,194,75,.08);border:1px solid rgba(255,194,75,.3);display:flex;align-items:center;justify-content:center;color:var(--gold);margin-bottom:.7rem}
.lockIco svg{width:1.9rem;height:1.9rem}
.bdg{display:inline-flex;align-items:center;gap:.3rem;font-size:.6rem;font-weight:800;padding:.25rem .6rem;border-radius:.4rem;letter-spacing:.08em}
.bdg.vip{background:linear-gradient(135deg,#ffd34b,#ff9d2b);color:#3a2300}
.slot.locked{border-color:rgba(255,194,75,.22)}

/* ---------- Footer ---------- */
#foot{flex-shrink:0;padding:.65rem 1.4rem .95rem;display:flex;align-items:center;justify-content:center;gap:.5rem;color:var(--muted2);font-size:.76rem;font-weight:600;position:relative;z-index:1}
#foot svg{width:.85rem;height:.85rem;color:var(--acc1);opacity:.8}

/* ---------- Modales ---------- */
.modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,8,18,.66);display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity .2s ease;z-index:10}
.modal.open{opacity:1;pointer-events:auto}
.mCard{background:linear-gradient(165deg,#1d2348,#131734);border:1px solid var(--stroke2);border-radius:1.1rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6);padding:1.3rem;transform:scale(.93) translateY(.6rem);transition:transform .25s cubic-bezier(.2,.85,.3,1.12)}
.modal.open .mCard{transform:scale(1) translateY(0)}
#crCard{width:47rem;max-width:94%;display:flex;gap:1.2rem}
#rnCard{width:30rem;max-width:92%}
#cfCard{width:26rem;max-width:92%}

.dHead{display:flex;align-items:flex-start;gap:.6rem}
.dHead h2{font-size:1.1rem;font-weight:800;line-height:1.25}
.dHead p{font-size:.78rem;color:var(--muted);font-weight:500;margin-top:.2rem}
.iconBtn{width:2.2rem;height:2.2rem;border-radius:.6rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0;margin-left:auto}
.iconBtn svg{width:.95rem;height:.95rem}
.iconBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

/* Création: colonne aperçu */
.crLeft{width:15rem;flex-shrink:0;display:flex;flex-direction:column}
#pvArea{flex:1;min-height:18rem;border:1px solid rgba(255,255,255,.12);border-radius:.9rem;background:radial-gradient(ellipse at 50% 85%,rgba(255,122,72,.12),transparent 70%)}
#pvLabel{text-align:center;font-size:.74rem;color:var(--muted2);font-weight:700;margin-top:.6rem;min-height:1rem}
.crRight{flex:1;min-width:0;display:flex;flex-direction:column}

.fLabel{font-size:.64rem;font-weight:800;text-transform:uppercase;letter-spacing:.12em;color:var(--muted2);margin:.95rem 0 .45rem}
.fLabel:first-child{margin-top:0}
.inRow{display:flex;gap:.7rem}
.field{flex:1;min-width:0}
.field input{width:100%;background:var(--card);border:1px solid var(--stroke);border-radius:.65rem;padding:.65rem .8rem;color:var(--txt);font-size:.9rem;font-weight:600;outline:none;-webkit-user-select:text;user-select:text;transition:border-color .15s}
.field input::placeholder{color:var(--muted2)}
.field input:focus{border-color:var(--acc2)}
.cnt{display:block;text-align:right;font-size:.64rem;color:var(--muted2);font-weight:700;margin-top:.25rem}

#tiles{display:grid;grid-template-columns:repeat(7,1fr);gap:.5rem}
/* hauteur fixe (aspect-ratio nécessite Chromium 88+, le CEF GMod est en 86) */
.tile{position:relative;height:3.5rem;border-radius:.6rem;background:rgba(255,255,255,.045);border:1px solid var(--stroke);cursor:pointer;transition:all .15s ease;overflow:hidden}
.tile:hover{border-color:var(--stroke2);background:rgba(255,255,255,.08)}
.tile.sel{border-color:var(--acc2);box-shadow:0 0 .9rem rgba(255,122,72,.45), inset 0 0 0 1px var(--acc2)}
.tile.sel:after{content:'';position:absolute;right:.25rem;top:.25rem;width:.55rem;height:.55rem;border-radius:50%;background:var(--grad)}

.cta{display:flex;gap:.7rem;margin-top:1.1rem}
.cta .btn{flex:1;padding:.8rem}

.cfTxt{font-size:.88rem;color:var(--muted);font-weight:500;line-height:1.55;margin:.9rem 0 .2rem}
.cfTxt b{color:var(--txt)}

/* ---------- Toast ---------- */
#toast{position:absolute;bottom:1.2rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:50;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
#toast.err{border-color:rgba(255,93,108,.5)}

/* ---------- Cooldown actions (anti-spam serveur: 1 action / 2s) ---------- */
body.busy .btn,body.busy .plus{pointer-events:none;opacity:.55}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
    <header id="top">
        <div id="brand">
            <img id="logoImg" alt="">
            <div id="brandFb"><div class="brandIco" id="brandIco"></div><h1 id="srvName"></h1></div>
            <div id="brandSep"></div>
            <p id="brandSub">Création de personnage</p>
        </div>
        <div id="plyChip">
            <div id="avRing"><div id="avSlot"></div></div>
            <div class="ptx"><b id="plyName"></b><span id="charCount"></span></div>
        </div>
    </header>
    <section id="slots"></section>
    <footer id="foot"><span id="footIco"></span><span>Choisissez un personnage pour entrer en ville — vous pourrez en changer auprès du PNJ « Menu Personnage ».</span></footer>

    <div class="modal" id="crModal"><div class="mCard" id="crCard"></div></div>
    <div class="modal" id="rnModal"><div class="mCard" id="rnCard"></div></div>
    <div class="modal" id="cfModal"><div class="mCard" id="cfCard"></div></div>
    <div id="toast"></div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- Icônes (style feather, stroke) ---------- */
var ICONS = {
    sun:'<circle cx="12" cy="12" r="4"/><line x1="12" y1="2" x2="12" y2="4"/><line x1="12" y1="20" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.34" y2="6.34"/><line x1="17.66" y1="17.66" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4" y2="12"/><line x1="20" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.34" y2="17.66"/><line x1="17.66" y1="6.34" x2="19.07" y2="4.93"/>',
    plus:'<line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>',
    lock:'<rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
    check:'<polyline points="20 6 9 17 4 12"/>',
    x:'<line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>',
    edit:'<path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.12 2.12 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/>',
    trash:'<polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>',
    user:'<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
    info:'<circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/>',
    alert:'<path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(ICONS[n]||ICONS.user)+'</svg>';}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}

var state={sel:0,crSlot:0,rnSlot:0,cfSlot:0,closing:false};

var toastTimer;
function SCCToast(msg,err){
    var t=document.getElementById('toast');
    t.textContent=msg;
    t.className=err?'show err':'show';
    clearTimeout(toastTimer);
    toastTimer=setTimeout(function(){t.classList.remove('show');},2200);
}
window.SCCToast=SCCToast;

/* Cooldown anti-spam: le Lua bloque les boutons d'action le temps de la file */
var busyTimer;
window.SCCBusy=function(ms){
    document.body.classList.add('busy');
    clearTimeout(busyTimer);
    busyTimer=setTimeout(function(){document.body.classList.remove('busy');},Math.max(120,Number(ms)||500));
};

/* ---------- Placement des overlays Lua (avatar + models des slots) ---------- */
function placeOverlays(){
    var a=document.getElementById('avSlot').getBoundingClientRect();
    try{gmod.PlaceAvatar(a.left,a.top,a.width,a.height);}catch(e){}
    DATA.slots.forEach(function(s,ix){
        if(!s.used)return;
        var el=document.getElementById('ma'+(ix+1));
        if(!el)return;
        var b=el.getBoundingClientRect();
        try{gmod.ShowSlotModel(ix+1,b.left,b.top,b.width,b.height);}catch(e){}
    });
}
function hideOverlays(){try{gmod.HideOverlays();}catch(e){}}

/* ---------- Rendu des slots ---------- */
function renderSlots(){
    var host=document.getElementById('slots');
    host.innerHTML='';
    var used=0;
    DATA.slots.forEach(function(s,ix){
        var i=ix+1;
        var el=document.createElement('div');
        if(s.used){
            used++;
            el.className='slot';
            el.innerHTML='<span class="slotTag">SLOT '+i+'</span>'
                +'<div class="modelArea" id="ma'+i+'"></div>'
                +'<div class="ident"><span>Identité du personnage</span><b>'+esc(s.name)+'</b></div>'
                +'<div class="btns">'
                    +'<button class="btn go" data-sel="'+i+'">'+I('check')+'Choisir ce personnage</button>'
                    +'<div class="btnRow">'
                        +'<button class="btn ghost" data-rn="'+i+'">'+I('edit')+'Renommer</button>'
                        +'<button class="btn danger" data-del="'+i+'">'+I('trash')+'Supprimer</button>'
                    +'</div>'
                +'</div>';
        }else if(s.locked){
            el.className='slot locked';
            el.innerHTML='<span class="slotTag">SLOT '+i+'</span>'
                +'<div class="ctr">'
                    +'<div class="lockIco">'+I('lock')+'</div>'
                    +'<h3>Personnage #'+i+'</h3>'
                    +'<span class="bdg vip">RÉSERVÉ VIP</span>'
                    +'<p class="hint">Cet emplacement est réservé aux membres VIP. Rendez-vous sur la boutique pour le débloquer.</p>'
                +'</div>';
        }else{
            el.className='slot empty';
            el.innerHTML='<span class="slotTag">SLOT '+i+'</span>'
                +'<div class="ctr">'
                    +'<button class="plus" data-new="'+i+'">'+I('plus')+'</button>'
                    +'<h3>Personnage #'+i+'</h3>'
                    +'<span class="sub">Emplacement libre</span>'
                    +'<p class="hint">Cliquez sur le + pour créer un nouveau personnage.</p>'
                +'</div>';
        }
        host.appendChild(el);
    });
    document.getElementById('charCount').textContent=used+' personnage(s)';

    host.querySelectorAll('[data-sel]').forEach(function(b){
        b.onclick=function(){snd();try{gmod.SelectChar(parseInt(b.dataset.sel,10));}catch(e){}};
        b.onmouseenter=function(){snd('hover');};
    });
    host.querySelectorAll('[data-rn]').forEach(function(b){
        b.onclick=function(){snd();openRename(parseInt(b.dataset.rn,10));};
        b.onmouseenter=function(){snd('hover');};
    });
    host.querySelectorAll('[data-del]').forEach(function(b){
        b.onclick=function(){snd();openConfirm(parseInt(b.dataset.del,10));};
        b.onmouseenter=function(){snd('hover');};
    });
    host.querySelectorAll('[data-new]').forEach(function(b){
        b.onclick=function(){snd();openCreation(parseInt(b.dataset.new,10));};
        b.onmouseenter=function(){snd('hover');};
    });
}

/* ---------- Helpers champs identité ---------- */
function fieldHtml(id,ph,max){
    return '<div class="field"><input id="'+id+'" type="text" placeholder="'+esc(ph)+'" maxlength="'+max+'"><span class="cnt" id="'+id+'Cnt">0 / '+max+'</span></div>';
}
function bindCounter(id,max){
    var el=document.getElementById(id);
    el.addEventListener('input',function(){
        document.getElementById(id+'Cnt').textContent=el.value.length+' / '+max;
    });
}
function checkNames(f,l){
    if(f.length<3)return 'Vous devez avoir un minimum de 3 caractères dans votre prénom';
    if(f.length>DATA.maxFirst)return 'Vous ne devez pas dépasser la limite de '+DATA.maxFirst+' caractères dans votre prénom';
    if(l.length<4)return 'Vous devez avoir un minimum de 4 caractères dans votre nom de famille';
    if(l.length>DATA.maxLast)return 'Vous ne devez pas dépasser la limite de '+DATA.maxLast+' caractères dans votre nom';
    return null;
}

/* ---------- Modale de création ---------- */
function openCreation(iSlot){
    state.crSlot=iSlot;
    state.sel=0;
    var tiles='';
    for(var i=1;i<=DATA.models;i++){
        tiles+='<div class="tile" id="tile'+i+'" data-t="'+i+'"></div>';
    }
    document.getElementById('crCard').innerHTML=
        '<div class="crLeft"><div id="pvArea"></div><div id="pvLabel">Choisissez un modèle</div></div>'
        +'<div class="crRight">'
            +'<div class="dHead"><div><h2>Création — emplacement #'+iSlot+'</h2><p>Définissez l\'identité et l\'apparence de votre personnage.</p></div><button class="iconBtn" id="crClose">'+I('x')+'</button></div>'
            +'<div class="fLabel" style="margin-top:1rem">Identité du personnage</div>'
            +'<div class="inRow">'+fieldHtml('crFirst','Prénom',DATA.maxFirst)+fieldHtml('crLast','Nom de famille',DATA.maxLast)+'</div>'
            +'<div class="fLabel">Modèle du personnage</div>'
            +'<div id="tiles">'+tiles+'</div>'
            +'<div class="cta"><button class="btn ghost" id="crCancel">Annuler</button><button class="btn go" id="crGo">'+I('check')+'Créer le personnage</button></div>'
        +'</div>';

    hideOverlays();
    document.getElementById('crModal').classList.add('open');

    bindCounter('crFirst',DATA.maxFirst);
    bindCounter('crLast',DATA.maxLast);
    document.getElementById('crClose').onclick=function(){snd();closeCreation();};
    document.getElementById('crCancel').onclick=function(){snd();closeCreation();};
    document.getElementById('crGo').onclick=function(){snd();submitCreation();};
    document.querySelectorAll('#tiles .tile').forEach(function(t){
        t.onclick=function(){
            snd();
            state.sel=parseInt(t.dataset.t,10);
            document.querySelectorAll('#tiles .tile').forEach(function(o){o.classList.toggle('sel',o===t);});
            document.getElementById('pvLabel').textContent='Modèle '+state.sel+' / '+DATA.models;
            var r=document.getElementById('pvArea').getBoundingClientRect();
            try{gmod.ShowPreview(state.sel,r.left,r.top,r.width,r.height);}catch(e){}
        };
    });
    [document.getElementById('crFirst'),document.getElementById('crLast')].forEach(function(el){
        el.addEventListener('keydown',function(e){if(e.keyCode===13){e.preventDefault();submitCreation();}});
    });

    // Les mini-aperçus 3D sont placés une fois la transition de la carte finie
    // (mesurer pendant un transform:scale fausse les rects)
    setTimeout(function(){
        if(!document.getElementById('crModal').classList.contains('open'))return;
        for(var i=1;i<=DATA.models;i++){
            var t=document.getElementById('tile'+i);
            if(!t)continue;
            var b=t.getBoundingClientRect();
            try{gmod.ShowTile(i,b.left,b.top,b.width,b.height);}catch(e){}
        }
        setTimeout(function(){if(document.getElementById('crFirst'))document.getElementById('crFirst').focus();},40);
    },300);
}
function submitCreation(){
    var f=document.getElementById('crFirst').value.trim();
    var l=document.getElementById('crLast').value.trim();
    var err=checkNames(f,l);
    if(err)return SCCToast(err,true);
    if(!state.sel)return SCCToast('Veuillez choisir un modèle',true);
    try{gmod.CreateChar(state.crSlot,f,l,state.sel);}catch(e){}
}
function closeCreation(){
    if(!state.crSlot)return;
    state.crSlot=0;
    try{gmod.HideCreationModels();}catch(e){}
    document.getElementById('crModal').classList.remove('open');
    placeOverlays();
}

/* ---------- Modale de renommage ---------- */
function openRename(iSlot){
    state.rnSlot=iSlot;
    var s=DATA.slots[iSlot-1]||{};
    document.getElementById('rnCard').innerHTML=
        '<div class="dHead"><div><h2>Renommer — emplacement #'+iSlot+'</h2><p>Identité actuelle : <b style="color:var(--txt)">'+esc(s.name||'')+'</b></p></div><button class="iconBtn" id="rnClose">'+I('x')+'</button></div>'
        +'<div class="fLabel" style="margin-top:1rem">Nouvelle identité</div>'
        +'<div class="inRow">'+fieldHtml('rnFirst','Prénom',DATA.maxFirst)+fieldHtml('rnLast','Nom de famille',DATA.maxLast)+'</div>'
        +'<div class="cta"><button class="btn ghost" id="rnCancel">Annuler</button><button class="btn go" id="rnGo">'+I('check')+'Valider la nouvelle identité</button></div>';

    hideOverlays();
    document.getElementById('rnModal').classList.add('open');

    bindCounter('rnFirst',DATA.maxFirst);
    bindCounter('rnLast',DATA.maxLast);
    document.getElementById('rnClose').onclick=function(){snd();closeRename();};
    document.getElementById('rnCancel').onclick=function(){snd();closeRename();};
    document.getElementById('rnGo').onclick=function(){snd();submitRename();};
    [document.getElementById('rnFirst'),document.getElementById('rnLast')].forEach(function(el){
        el.addEventListener('keydown',function(e){if(e.keyCode===13){e.preventDefault();submitRename();}});
    });
    setTimeout(function(){if(document.getElementById('rnFirst'))document.getElementById('rnFirst').focus();},280);
}
function submitRename(){
    var f=document.getElementById('rnFirst').value.trim();
    var l=document.getElementById('rnLast').value.trim();
    var err=checkNames(f,l);
    if(err)return SCCToast(err,true);
    try{gmod.RenameChar(state.rnSlot,f,l);}catch(e){}
}
function closeRename(){
    if(!state.rnSlot)return;
    state.rnSlot=0;
    document.getElementById('rnModal').classList.remove('open');
    placeOverlays();
}

/* ---------- Confirmation de suppression ---------- */
function openConfirm(iSlot){
    state.cfSlot=iSlot;
    var s=DATA.slots[iSlot-1]||{};
    document.getElementById('cfCard').innerHTML=
        '<div class="dHead"><div><h2>Supprimer ce personnage ?</h2></div><button class="iconBtn" id="cfClose">'+I('x')+'</button></div>'
        +'<p class="cfTxt">Le personnage <b>'+esc(s.name||'')+'</b> (emplacement #'+iSlot+') sera définitivement supprimé. Cette action est irréversible.</p>'
        +'<div class="cta"><button class="btn ghost" id="cfCancel">Annuler</button><button class="btn dangerFull" id="cfGo">'+I('trash')+'Supprimer</button></div>';

    hideOverlays();
    document.getElementById('cfModal').classList.add('open');

    document.getElementById('cfClose').onclick=function(){snd();closeConfirm();};
    document.getElementById('cfCancel').onclick=function(){snd();closeConfirm();};
    document.getElementById('cfGo').onclick=function(){
        snd();
        var i=state.cfSlot;
        closeConfirm();
        try{gmod.DeleteChar(i);}catch(e){}
    };
}
function closeConfirm(){
    if(!state.cfSlot)return;
    state.cfSlot=0;
    document.getElementById('cfModal').classList.remove('open');
    placeOverlays();
}

/* ---------- Fermeture (appelée depuis le Lua) ---------- */
window.SCCClose=function(){
    if(state.closing)return;
    state.closing=true;
    document.body.classList.add('closing');
};

/* ---------- Init ---------- */
function init(){
    if(DATA.noAnim)document.body.classList.add('noanim');
    document.getElementById('brandIco').innerHTML=I('sun');
    document.getElementById('footIco').innerHTML=I('info');
    document.getElementById('srvName').textContent=DATA.server||'';
    document.getElementById('plyName').textContent=DATA.player||'';

    // Logo en haut à gauche (même visuel que le playerload), fallback
    // tuile soleil + nom du serveur si l'image ne charge pas
    var lg=document.getElementById('logoImg');
    if(DATA.logo){
        lg.src=DATA.logo;
        lg.onerror=function(){lg.style.display='none';document.getElementById('brandFb').style.display='flex';};
    }else{
        lg.style.display='none';
        document.getElementById('brandFb').style.display='flex';
    }
    renderSlots();

    // Backdrop des modales: cliquer à côté de la carte ferme la modale
    document.getElementById('crModal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#crCard'))return;
        snd();closeCreation();
    });
    document.getElementById('rnModal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#rnCard'))return;
        snd();closeRename();
    });
    document.getElementById('cfModal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#cfCard'))return;
        snd();closeConfirm();
    });

    // Avatar + models placés une fois TOUTES les animations d'entrée finies
    // (fenêtre .35s + slots .26s de délai + .5s de rise)
    setTimeout(placeOverlays,DATA.noAnim?80:850);

    // Re-placement si la résolution change (les overlays Lua sont en px figés)
    var rsTimer;
    window.addEventListener('resize',function(){
        clearTimeout(rsTimer);
        rsTimer=setTimeout(function(){
            if(state.crSlot||state.rnSlot||state.cfSlot)return;
            placeOverlays();
        },150);
    });
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================
-- FILE D'ATTENTE DES ACTIONS (anti-spam serveur)
-- ============================================

-- Le serveur (sv_network) ignore SILENCIEUSEMENT toute action reçue moins de
-- 2s après la précédente. Plutôt que de perdre le clic (impression de bouton
-- mort quand on enchaîne vite), on diffère l'envoi côté client et on grise
-- les boutons pendant l'attente. SCC.fNextActionTime vit sur la table SCC :
-- le menu est recréé par le serveur après chaque action, le cooldown doit
-- survivre à la recréation.
local ACTION_INTERVAL = 2.1 -- marge sur les 2s serveur (latence comprise)

local function QueueNetAction(vHTML, fcSend)

    local fNow = CurTime()
    local fAt = math.max(fNow, SCC.fNextActionTime or 0)
    local fDelay = fAt - fNow
    SCC.fNextActionTime = fAt + ACTION_INTERVAL

    if fDelay <= 0.01 then
        fcSend()
    else
        timer.Simple(fDelay, function()
            -- Le serveur a pu fermer le menu entre temps (perso choisi) :
            -- une action qui arriverait menu fermé serait flaguée en exploit
            if not IsValid(SCC.vMainMenu) then return end
            fcSend()
        end)
    end

    -- Grise les boutons d'action le temps de la file + un délai de grâce
    -- (évite aussi les double-clics quand l'envoi est immédiat)
    if IsValid(vHTML) and vHTML.SCCBusy then
        -- Menu Lua (cl_interfaces_lua.lua, clients 32 bits) : mêmes appels,
        -- sur des fonctions Lua du panel au lieu du JavaScript
        vHTML:SCCBusy(math.floor((fDelay + 0.4) * 1000))
        if fDelay > 0.75 then
            vHTML:SCCToast("Un instant...")
        end
    elseif IsValid(vHTML) then
        vHTML:QueueJavascript("window.SCCBusy && SCCBusy(" .. math.floor((fDelay + 0.4) * 1000) .. ");")
        if fDelay > 0.75 then
            vHTML:QueueJavascript("window.SCCToast && SCCToast('Un instant...');")
        end
    end

end

-- ============================================
-- OVERLAYS LUA (avatar + aperçus 3D)
-- ============================================

-- Crée un DModelPanel superposé au HTML (enfant du DHTML: un enfant se
-- dessine au-dessus de son parent, coordonnées identiques au plein écran)
local function CreateModelOverlay(vParent, sModel, x, y, w, h, vLookAt, iFOV, bRotate)

    local vModel = vgui.Create("DModelPanel", vParent)
    vModel:SetPos(math.Round(tonumber(x) or 0), math.Round(tonumber(y) or 0))
    vModel:SetSize(math.Round(tonumber(w) or 0), math.Round(tonumber(h) or 0))
    vModel:SetModel(sModel)
    vModel:SetCamPos(Vector(300, 0, vLookAt.z))
    vModel:SetLookAt(vLookAt)
    vModel:SetFOV(iFOV)
    vModel:SetMouseInputEnabled(false)

    if IsValid(vModel.Entity) then
        local iSeq = vModel.Entity:LookupSequence("pose_standing_02")
        if iSeq and iSeq > 0 then vModel.Entity:SetSequence(iSeq) end
    end

    if bRotate then
        function vModel:LayoutEntity(eEnt)
            -- Rotation lente, purement cosmétique
            eEnt:SetAngles(Angle(0, RealTime() * 20 % 360, 0))
        end
    else
        function vModel:LayoutEntity(eEnt) return end
    end

    return vModel

end

-- ============================================
-- PARTAGE AVEC LA VERSION LUA (cl_interfaces_lua.lua)
-- ============================================

-- Le menu Lua (clients 32 bits) appelle EXACTEMENT les mêmes fonctions :
-- mêmes validations, même file d'envoi, mêmes données, mêmes aperçus 3D.
SCC.CheckIdentity = CheckIdentity
SCC.BuildPayload = BuildPayload
SCC.QueueNetAction = QueueNetAction
SCC.CreateModelOverlay = CreateModelOverlay

-- ============================================
-- MENU PRINCIPAL
-- ============================================

function SCC:OpenMainMenu(tChars, bNoAnim)

    -- Clients 32 bits (ou sunset_ui_lua 1) : le DHTML lance un navigateur
    -- Chromium qui fait crasher le jeu, on ouvre la version Lua pure
    if SunsetUI and SunsetUI.UseLua() then return self:OpenMainMenuLua(tChars, bNoAnim) end

    tChars = tChars or {}
    bNoAnim = bNoAnim or false

    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    self.tChars = tChars

    -- Accès au slot 3 (VIP)
    local sGroup = IsValid(LocalPlayer()) and LocalPlayer():GetUserGroup() or "user"
    local bAccessThree = SCC.Config.RanksAccessCharThree[sGroup] and true or false
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
    if not bAccessThree and SunsetVIP and IsValid(LocalPlayer()) then bAccessThree = SunsetVIP.Dans(LocalPlayer(), SCC.Config.RanksAccessCharThree) end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint(w, h) end

    self.vMainMenu = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    -- Sans ça, le clavier reste capté par le DPanel parent (MakePopup) et
    -- les champs HTML (prénom/nom) ne reçoivent jamais la frappe
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Overlays Lua superposés au HTML
    vFrame.vAvatar = nil
    vFrame.tSlotModels = {}
    vFrame.tTiles = {}
    vFrame.vPreview = nil

    local function RemoveOverlays()
        if IsValid(vFrame.vAvatar) then vFrame.vAvatar:Remove() end
        for _, v in pairs(vFrame.tSlotModels) do
            if IsValid(v) then v:Remove() end
        end
        vFrame.tSlotModels = {}
    end

    local function RemoveCreationModels()
        for _, v in pairs(vFrame.tTiles) do
            if IsValid(v) then v:Remove() end
        end
        vFrame.tTiles = {}
        if IsValid(vFrame.vPreview) then vFrame.vPreview:Remove() end
    end

    -- ============================================
    -- BRIDGE JS -> LUA
    -- ============================================

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Appelé par le JS quand la page est prête: on (re)donne le focus clavier
    -- au CEF maintenant qu'il est chargé, pour que la saisie fonctionne
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Avatar Steam (cercle) dans le header
    vHTML:AddFunction("gmod", "PlaceAvatar", function(x, y, w, h)
        if not IsValid(vFrame) then return end
        if IsValid(vFrame.vAvatar) then vFrame.vAvatar:Remove() end

        local vAvatar = vgui.Create("Sunset:CercleAvatar", vHTML)
        vAvatar:SetPos(math.Round(tonumber(x) or 0), math.Round(tonumber(y) or 0))
        vAvatar:SetSize(math.Round(tonumber(w) or 0), math.Round(tonumber(h) or 0))
        vAvatar:SetPlayer(LocalPlayer(), 512)
        vAvatar:SetMouseInputEnabled(false)
        vFrame.vAvatar = vAvatar
    end)

    -- Aperçu 3D du personnage d'un slot
    vHTML:AddFunction("gmod", "ShowSlotModel", function(iSlot, x, y, w, h)
        if not IsValid(vFrame) then return end

        iSlot = math.floor(tonumber(iSlot) or 0)
        local tChar = SCC.tChars[iSlot]
        if not tChar or not isstring(tChar.sModel) then return end

        if IsValid(vFrame.tSlotModels[iSlot]) then vFrame.tSlotModels[iSlot]:Remove() end
        vFrame.tSlotModels[iSlot] = CreateModelOverlay(vHTML, tChar.sModel, x, y, w, h, Vector(0, 0, 38), 15, true)
    end)

    vHTML:AddFunction("gmod", "HideOverlays", function()
        if not IsValid(vFrame) then return end
        RemoveOverlays()
    end)

    -- Mini-aperçu 3D d'un modèle (grille de la modale de création)
    vHTML:AddFunction("gmod", "ShowTile", function(iModel, x, y, w, h)
        if not IsValid(vFrame) then return end

        iModel = math.floor(tonumber(iModel) or 0)
        local sModel = SCC.Config.ModelsAvailable[iModel]
        if not isstring(sModel) then return end

        if IsValid(vFrame.tTiles[iModel]) then vFrame.tTiles[iModel]:Remove() end
        -- Cadré buste/visage comme l'ancienne grille (lookat haut, FOV serré)
        vFrame.tTiles[iModel] = CreateModelOverlay(vHTML, sModel, x, y, w, h, Vector(0, 0, 61), 5, false)
    end)

    -- Grand aperçu du modèle sélectionné (colonne gauche de la création)
    vHTML:AddFunction("gmod", "ShowPreview", function(iModel, x, y, w, h)
        if not IsValid(vFrame) then return end

        iModel = math.floor(tonumber(iModel) or 0)
        local sModel = SCC.Config.ModelsAvailable[iModel]
        if not isstring(sModel) then return end

        if IsValid(vFrame.vPreview) then vFrame.vPreview:Remove() end
        vFrame.vPreview = CreateModelOverlay(vHTML, sModel, x, y, w, h, Vector(0, 0, 38), 15, true)
    end)

    vHTML:AddFunction("gmod", "HideCreationModels", function()
        if not IsValid(vFrame) then return end
        RemoveCreationModels()
    end)

    -- ---- Actions ----

    vHTML:AddFunction("gmod", "SelectChar", function(iSlot)
        iSlot = math.floor(tonumber(iSlot) or 0)
        if not SCC.tChars[iSlot] then return end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(4, 8)
                net.WriteUInt(iSlot, 8)
            net.SendToServer()
        end)
    end)

    vHTML:AddFunction("gmod", "DeleteChar", function(iSlot)
        iSlot = math.floor(tonumber(iSlot) or 0)
        if not SCC.tChars[iSlot] then return end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(2, 8)
                net.WriteUInt(iSlot, 8)
            net.SendToServer()
        end)
    end)

    -- Toast d'erreur côté JS
    local function Toast(sMsg)
        if IsValid(vHTML) then
            vHTML:QueueJavascript("window.SCCToast && SCCToast('" .. JsStr(sMsg) .. "',true);")
        end
    end

    vHTML:AddFunction("gmod", "CreateChar", function(iSlot, sFirstName, sLastName, iModel)

        iSlot = math.floor(tonumber(iSlot) or 0)
        if iSlot < 1 or iSlot > 3 or SCC.tChars[iSlot] then return end

        if iSlot == 3 and not bAccessThree then
            return Toast("Vous devez être VIP pour accéder à cet emplacement de personnage")
        end

        local sError = CheckIdentity(sFirstName, sLastName)
        if sError then return Toast(sError) end

        iModel = math.floor(tonumber(iModel) or 0)
        if not SCC.Config.ModelsAvailable[iModel] then
            return Toast("Veuillez choisir un modèle")
        end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(1, 8)
                net.WriteUInt(iSlot, 8)
                net.WriteString(sFirstName)
                net.WriteString(sLastName)
                net.WriteUInt(iModel, 10)
            net.SendToServer()
        end)

    end)

    vHTML:AddFunction("gmod", "RenameChar", function(iSlot, sFirstName, sLastName)

        iSlot = math.floor(tonumber(iSlot) or 0)
        if not SCC.tChars[iSlot] then return end

        local sError = CheckIdentity(sFirstName, sLastName)
        if sError then return Toast(sError) end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(3, 8)
                net.WriteUInt(iSlot, 8)
                net.WriteString(sFirstName)
                net.WriteString(sLastName)
            net.SendToServer()
        end)

    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload(tChars, bNoAnim)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même: c'est le fix connu pour que la frappe
    -- clavier atteigne réellement le CEF (RequestFocus seul ne suffit pas
    -- toujours, le focus reste sinon sur le panel Lua parent)
    vHTML:MakePopup()

end

