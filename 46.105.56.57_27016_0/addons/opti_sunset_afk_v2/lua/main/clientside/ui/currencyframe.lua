-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/main/clientside/ui/currencyframe.lua
--[[
    ConfirmMenu - sunset_afk_v2 (DHTML)

    Petit menu de confirmation centré (« Êtes-vous sûr de vouloir passer en
    mode AFK ? »), affiché lors du onPlayerRequestGoAFK (commande /afk ou PNJ).
    Refait en DHTML dans le style des autres menus Sunset (F4 / échap / écran
    AFK) : carte centrée sur fond assombri, boutons Oui / Non.

    Signature conservée : sunsetAFK:GenerateConfirmMenu(sTitle, sDesc, fcYes, fcNo)
    (appelée par clientside/network.lua)

    Raccourcis : Entrée = Oui, Échap = Non, clic sur le fond = Non.
]]

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- ============================================================================
-- TEMPLATE HTML (carte centrée)
-- ============================================================================

local sConfirmHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.18);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
button{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.9));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

#window{position:absolute;left:50%;top:50%;width:30rem;transform:translate(-50%,-50%);border-radius:1.2rem;overflow:hidden;background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);border:1px solid var(--stroke);box-shadow:0 1.5rem 2rem rgba(0,0,0,.55);animation:popIn .32s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:20rem;height:20rem;left:-8rem;top:-10rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}

body.closing #dim{animation:dimOut .2s ease forwards}
body.closing #window{animation:popOut .2s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

#head{position:relative;display:flex;align-items:center;gap:.8rem;padding:1.05rem 1.2rem;border-bottom:1px solid var(--stroke);z-index:1}
#head .tile{width:2.6rem;height:2.6rem;border-radius:.75rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .35rem 1rem rgba(255,99,79,.35)}
#head .tile svg{width:1.3rem;height:1.3rem;color:#fff}
#head .ht{flex:1;min-width:0}
#head .ht h1{font-size:1rem;font-weight:800}
#head .ht p{font-size:.72rem;color:var(--muted);font-weight:600}
#closeBtn{width:2.2rem;height:2.2rem;border-radius:.6rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0}
#closeBtn svg{width:.95rem;height:.95rem}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

#bodyTxt{position:relative;padding:1.35rem 1.5rem 1.15rem;text-align:center;z-index:1}
#cTitle{font-size:1.12rem;font-weight:800;line-height:1.4;white-space:pre-line}
#cDesc{margin-top:.55rem;font-size:.84rem;font-weight:600;color:var(--muted);line-height:1.55;white-space:pre-line}

#btns{position:relative;display:flex;gap:.8rem;padding:0 1.5rem 1.4rem;z-index:1}
.btn{flex:1;display:flex;align-items:center;justify-content:center;gap:.55rem;padding:.85rem 1rem;border-radius:.8rem;font-weight:800;font-size:.88rem;cursor:pointer;transition:all .15s ease;border:1px solid transparent}
.btn svg{width:1rem;height:1rem}
.btn:active{transform:scale(.97)}
#btnYes{background:rgba(46,230,168,.14);border-color:rgba(46,230,168,.4);color:var(--green)}
#btnYes:hover{background:var(--green);border-color:var(--green);color:#06281c;box-shadow:0 .4rem 1.4rem rgba(46,230,168,.3)}
#btnNo{background:rgba(255,93,108,.12);border-color:rgba(255,93,108,.4);color:var(--red)}
#btnNo:hover{background:var(--red);border-color:var(--red);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,93,108,.3)}

#hint{position:relative;text-align:center;padding:0 1.5rem 1.1rem;font-size:.68rem;font-weight:600;color:var(--muted2);z-index:1}
#hint b{color:var(--muted);font-weight:800}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
    <header id="head">
        <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg></div>
        <div class="ht"><h1>Zone AFK</h1><p>Menu de confirmation</p></div>
        <button id="closeBtn"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg></button>
    </header>
    <div id="bodyTxt">
        <div id="cTitle"></div>
        <div id="cDesc"></div>
    </div>
    <div id="btns">
        <button class="btn" id="btnYes"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg><span>Oui, je suis sûr</span></button>
        <button class="btn" id="btnNo"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg><span>Non, j'annule</span></button>
    </div>
    <div id="hint"><b>Entrée</b> pour confirmer — <b>Échap</b> pour annuler</div>
</div>
<script>
var DATA = __PAYLOAD__;
var state = {closing:false};

function snd(k){try{gmod.PlaySound(k);}catch(e){}}

function answer(bYes){
    if(state.closing) return;
    state.closing = true;
    document.body.classList.add('closing');
    snd('click');
    try{gmod.Answer(!!bYes);}catch(e){}
}

document.getElementById('cTitle').textContent = DATA.title || '';
document.getElementById('cDesc').textContent = DATA.desc || '';

document.getElementById('btnYes').onclick = function(){ answer(true); };
document.getElementById('btnNo').onclick = function(){ answer(false); };
document.getElementById('closeBtn').onclick = function(){ answer(false); };
document.getElementById('dim').onclick = function(){ answer(false); };
document.getElementById('btnYes').onmouseenter = function(){ snd('hover'); };
document.getElementById('btnNo').onmouseenter = function(){ snd('hover'); };

document.addEventListener('keydown', function(e){
    if(e.keyCode === 13){ e.preventDefault(); answer(true); }
    else if(e.keyCode === 27){ e.preventDefault(); answer(false); }
});

try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function sunsetAFK:GenerateConfirmMenu(sTitle, sDesc, fcYes, fcNo)

    -- Clients 32 bits (ou sunset_ui_lua 1) : popup en Lua pur, sans Chromium
    -- (currencyFrame_lua.lua). Le HTML ci-dessous reste la version 64 bits.
    if SunsetUI and SunsetUI.UseLua() and self.GenerateConfirmMenuLua then
        return self:GenerateConfirmMenuLua(sTitle, sDesc, fcYes, fcNo)
    end

    if IsValid(self.vConfirmMenu) then
        self.vConfirmMenu:Remove()
    end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    vFrame.Paint = function() end

    -- Fermeture Échap garantie quel que soit le panel qui a le focus :
    -- input.IsKeyDown lit l'état brut du clavier (indépendant du focus VGUI).
    -- On attend d'abord le relâchement de la touche qui vient d'ouvrir le menu.
    vFrame.bEscArmed = false
    vFrame.Think = function(s)
        if input.IsKeyDown(KEY_ESCAPE) then
            if s.bEscArmed then
                s.bEscArmed = false
                if IsValid(s.vHTML) then
                    s.vHTML:QueueJavascript("document.getElementById('btnNo').click();")
                end
            end
        else
            s.bEscArmed = true
        end
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Bridge JS -> Lua : réponse Oui/Non (le JS lance son fondu de fermeture
    -- AVANT d'appeler, le Lua laisse 0.22s à l'animation puis supprime)
    local bAnswered = false
    vHTML:AddFunction("gmod", "Answer", function(bYes)
        if bAnswered then return end
        bAnswered = true

        timer.Simple(0.22, function()
            if IsValid(vFrame) then vFrame:Remove() end
        end)

        local fcCallback = bYes and fcYes or fcNo
        if isfunction(fcCallback) then
            local bOk, sError = pcall(fcCallback)
            if not bOk then print("[SunsetAFK] Confirm callback error:", sError) end
        end
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Page prête : focus clavier au CEF (Entrée / Échap gérés par le JS)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON({
        title = sTitle or "Êtes-vous sûr ?",
        desc = sDesc or "",
    }) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sConfirmHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même : fix connu pour que la frappe clavier
    -- atteigne réellement le CEF
    vHTML:MakePopup()

    self.vConfirmMenu = vFrame

end

