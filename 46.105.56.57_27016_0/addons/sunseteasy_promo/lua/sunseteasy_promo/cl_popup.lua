-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/sunseteasy_promo/cl_popup.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    cl_popup.lua : fiche produit vue par le joueur (E sur l'entite).

    Popup centre dans le style du menu echap (opti_sunset_echapmenu) :
    fond assombri, carte centree, degrade Sunset. Contenu volontairement
    epure : titre centre, separateur degrade, description, puis prix +
    bouton Acheter (pas d'apercu du modele : l'entite est deja sous les
    yeux du joueur).

    Acheter -> etape d'avertissement "site externe a Garry's Mod" ->
    Continuer ouvre le lien boutique (gui.OpenURL = navigateur overlay
    Steam). Lien vide = bouton indisponible.
]]--

SunsetPromo = SunsetPromo or {}

local HTML = [==[
<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
	--stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
	--card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
	--txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
	--acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
	--grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
	--gold:#ffc24b;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;
	overflow:hidden;color:var(--txt);background:transparent}
button{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;
	background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.9));
	opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

#window{position:absolute;left:50%;top:50%;width:34rem;transform:translate(-50%,-50%);
	display:flex;flex-direction:column;border-radius:1.3rem;overflow:hidden;
	background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);
	border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);
	animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}
	100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:22rem;height:22rem;left:-9rem;top:-11rem;
	background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}

body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

/* Croix flottante en haut a droite (pas de header, le titre est direct) */
#closeBtn{position:absolute;top:.9rem;right:.9rem;z-index:2;width:2.4rem;height:2.4rem;
	border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);
	color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;
	transition:all .15s ease;font-size:.95rem;font-weight:800}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

#main,#confirm{padding:1.7rem 1.6rem 1.5rem;position:relative;z-index:1}
.hidden{display:none !important}

#title{font-size:1.7rem;font-weight:800;letter-spacing:.01em;line-height:1.25;
	background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;
	word-break:break-word;text-align:center;padding:0 2.6rem;margin-top:.4rem}
/* Fin separateur degrade sous le titre */
#sep{width:5rem;height:.18rem;border-radius:.2rem;background:var(--grad);
	margin:1.15rem auto 0;opacity:.85}
#descr{font-size:.9rem;color:var(--muted);line-height:1.7;margin-top:1.15rem;
	white-space:pre-wrap;word-break:break-word;max-height:16rem;overflow-y:auto;
	text-align:center;padding:0 .6rem}
#descr::-webkit-scrollbar{width:.35rem}
#descr::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:.2rem}

#footer{display:flex;align-items:center;gap:.9rem;margin-top:1.5rem}
#price{display:flex;align-items:center;padding:.6rem 1.1rem;border-radius:2rem;
	background:rgba(255,194,75,.1);border:1px solid rgba(255,194,75,.3);color:var(--gold);
	font-weight:800;font-size:1rem;white-space:nowrap;flex:0 0 auto}
#buy{flex:1;padding:.85rem 1rem;border:none;border-radius:.85rem;background:var(--grad);
	color:#20121a;font-size:.95rem;font-weight:800;letter-spacing:.03em;cursor:pointer;
	transition:all .15s ease}
#buy:hover{transform:translateY(-2px);box-shadow:0 .5rem 1.6rem rgba(255,99,79,.35)}
#buy:active{transform:scale(.98)}
#buy.off{background:var(--card2);color:var(--muted2);cursor:default;box-shadow:none}
#buy.off:hover{transform:none}

/* ---- Etape redirection ---- */
#confirm .warn{width:3.2rem;height:3.2rem;border-radius:50%;margin:0 auto;
	background:rgba(255,194,75,.12);border:1px solid rgba(255,194,75,.35);color:var(--gold);
	display:flex;align-items:center;justify-content:center;font-size:1.5rem;font-weight:800}
#confirm h2{font-size:1.15rem;font-weight:800;text-align:center;margin-top:.9rem}
#confirm p{font-size:.85rem;color:var(--muted);line-height:1.6;text-align:center;margin-top:.6rem}
#linkbox{font-family:Consolas,monospace;font-size:.7rem;color:var(--acc1);text-align:center;
	margin-top:.9rem;padding:.7rem .9rem;border-radius:.7rem;background:rgba(0,0,0,.25);
	border:1px solid var(--stroke);word-break:break-all;line-height:1.5}
#confirm .btns{display:flex;gap:.7rem;margin-top:1.3rem}
#confirm .btns button{flex:1;padding:.8rem 1rem;border-radius:.85rem;font-size:.9rem;
	font-weight:800;cursor:pointer;transition:all .15s ease}
#back{background:var(--card);border:1px solid var(--stroke2);color:var(--txt)}
#back:hover{background:var(--card2)}
#go{border:none;background:var(--grad);color:#20121a}
#go:hover{transform:translateY(-2px);box-shadow:0 .5rem 1.6rem rgba(255,99,79,.35)}
</style></head>
<body>
<div id="dim"></div>
<div id="window">
	<div id="closeBtn">X</div>

	<div id="main">
		<div id="title"></div>
		<div id="sep"></div>
		<div id="descr"></div>
		<div id="footer">
			<div id="price"></div>
			<button id="buy">ACHETER</button>
		</div>
	</div>

	<div id="confirm" class="hidden">
		<div class="warn">!</div>
		<h2>Redirection vers la boutique</h2>
		<p>Tu vas etre redirige vers la boutique en ligne du serveur,<br>
			sur un site <b>externe a Garry's Mod</b>.</p>
		<div id="linkbox"></div>
		<div class="btns">
			<button id="back">Annuler</button>
			<button id="go">Continuer</button>
		</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;

document.getElementById('title').textContent=P.title;
document.getElementById('descr').textContent=P.descr||'Aucune description.';

/* Mode "direct" (panneau VIP) : pas de fiche, on ouvre directement
   l'avertissement site externe. Annuler ferme alors le popup. */
if(P.direct){
	document.getElementById('main').classList.add('hidden');
	document.getElementById('linkbox').textContent=P.link;
	document.getElementById('confirm').classList.remove('hidden');
}

var price=document.getElementById('price');
if(P.price){price.textContent=P.price;}else{price.style.display='none';}

var buy=document.getElementById('buy');
if(!P.link){
	buy.className='off';
	buy.textContent='INDISPONIBLE';
}
buy.onclick=function(){
	if(!P.link)return;
	document.getElementById('linkbox').textContent=P.link;
	document.getElementById('main').classList.add('hidden');
	document.getElementById('confirm').classList.remove('hidden');
};
document.getElementById('back').onclick=function(){
	if(P.direct){closeUI();return;}
	document.getElementById('confirm').classList.add('hidden');
	document.getElementById('main').classList.remove('hidden');
};
document.getElementById('go').onclick=function(){gmod.buy();};

function closeUI(){
	document.body.classList.add('closing');
	setTimeout(function(){gmod.close();},210);
}
document.getElementById('closeBtn').onclick=closeUI;
document.getElementById('dim').onclick=closeUI;
document.addEventListener('keydown',function(e){if(e.key==='Escape')closeUI();});
</script>
</body></html>
]==]

-- =====================================================================
--  Version Lua (clients 32 bits, SunsetUI) : même popup sans DHTML
--  Le rem de ce popup vaut min(vh/60, vw/100), celui du kit min(vh/52,
--  vw/82) : K convertit les tailles du CSS vers le kit.
-- =====================================================================

local K = 52 / 60
local cGoldBg   = Color(52, 47, 46)    -- rgba(255,194,75,.1) sur la fenêtre
local cGoldLine = Color(91, 77, 58)    -- rgba(255,194,75,.3)
local cBuyTxt   = Color(32, 18, 26)    -- #20121a
local cLinkBg   = Color(12, 14, 31)

local function openPopupLua(tPayload)
    local SUI = SunsetUI
    local C = SUI.Col
    local function E(n) return SUI.R(n * K) end
    local function EF(sWeight, n) return SUI.Font(sWeight, n * K) end

    local sLink = tostring(tPayload.link or "")
    local sPrice = tostring(tPayload.price or "")
    local bDirect = tPayload.direct == true

    local vMenu = SUI.CreateMenu({ bNoWindow = true, bKeyboard = false })
    SunsetPromo.Popup = vMenu
    function vMenu:OnRemoved()
        if SunsetPromo.Popup == self then SunsetPromo.Popup = nil end
    end

    local iW = math.min(E(34), ScrW() - SUI.R(2))
    local iPadX, iPadT, iPadB = E(1.6), E(1.7), E(1.5)
    local iInner = iW - iPadX * 2

    local vWin = vMenu:Add("SUI.Window")
    vWin.iRadius = E(1.3)
    vWin:SetWide(iW)

    -- Étape 1 : fiche produit -------------------------------------------
    local fTitle, fDesc = EF("Bold", 1.7), EF("Medium", 0.9)
    local tTitle = SUI.Wrap(tPayload.title or "", fTitle, iInner - E(2.6) * 2)
    local sDescr = (tPayload.descr and tPayload.descr ~= "") and tPayload.descr or "Aucune description."
    local tDesc = SUI.Wrap(sDescr, fDesc, iInner - E(0.6) * 2)
    local iTitleLine = math.Round(draw.GetFontHeight(fTitle) * 1.15)
    local iDescLine = math.Round(draw.GetFontHeight(fDesc) * 1.45)
    local iDescH = math.min(#tDesc * iDescLine, E(16))

    local vMain = SUI.Container(vWin)
    vMain:Dock(TOP)
    vMain:DockPadding(iPadX, iPadT, iPadX, iPadB)
    vMain:SetTall(iPadT + E(0.4) + #tTitle * iTitleLine + E(1.15) + E(0.18) + E(1.15) + iDescH + E(1.5) + E(3) + iPadB)

    local vHead = vMain:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(E(0.4) + #tTitle * iTitleLine + E(1.15) + E(0.18) + E(1.15))
    function vHead:Paint(w, h)
        local y = E(0.4)
        for _, s in ipairs(tTitle) do
            draw.SimpleText(s, fTitle, w / 2, y, C.Acc2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iTitleLine
        end
        y = y + E(1.15)
        SUI.Accent(E(0.2), (w - E(5)) / 2, y, E(5), math.max(2, E(0.18)))
    end

    local vFoot = vMain:Add("DPanel")
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(E(3))
    vFoot:DockMargin(0, E(1.5), 0, 0)
    vFoot:SetPaintBackground(false)
    function vFoot:Paint() end

    local vDesc = vMain:Add("SUI.Scroll")
    vDesc:Dock(FILL)
    local vDescTxt = vDesc:Add("DPanel")
    vDescTxt:Dock(TOP)
    vDescTxt:SetTall(#tDesc * iDescLine)
    vDescTxt:SetMouseInputEnabled(false)
    function vDescTxt:Paint(w, h)
        for i, s in ipairs(tDesc) do
            draw.SimpleText(s, fDesc, w / 2, (i - 1) * iDescLine, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    local vPrice
    if sPrice ~= "" then
        vPrice = vFoot:Add("DPanel")
        vPrice:Dock(LEFT)
        vPrice:SetWide(SUI.TextSize(sPrice, EF("Bold", 1)) + E(1.1) * 2)
        vPrice:DockMargin(0, 0, E(0.9), 0)
        function vPrice:Paint(w, h)
            SUI.BoxStroke(math.floor(h / 2), 0, 0, w, h, cGoldBg, cGoldLine)
            draw.SimpleText(sPrice, EF("Bold", 1), w / 2, h / 2, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local vBuy = vFoot:Add("SUI.Button")
    vBuy:Dock(FILL)
    vBuy:SetRadius(E(0.85))
    vBuy:SetFontSize(0.95 * K)
    if sLink ~= "" then
        vBuy:SetStyle("accent")
        vBuy:SetLabel("ACHETER")
        vBuy.cTextOverride = cBuyTxt
    else
        vBuy:SetStyle("ghost")
        vBuy:SetLabel("INDISPONIBLE")
        vBuy:SetEnabled(false)
    end

    -- Étape 2 : avertissement site externe ------------------------------
    local fH2, fP, fLink = EF("Bold", 1.15), EF("Medium", 0.85), EF("SemiBold", 0.75)
    local tP = SUI.Wrap("Tu vas être redirigé vers la boutique en ligne du serveur, sur un site externe à Garry's Mod.", fP, iInner)
    local tLink = SUI.Wrap(sLink, fLink, iInner - E(0.9) * 2)
    local iPLine = math.Round(draw.GetFontHeight(fP) * 1.4)
    local iLinkLine = math.Round(draw.GetFontHeight(fLink) * 1.35)
    local iLinkH = #tLink * iLinkLine + E(0.7) * 2

    local vConfirm = SUI.Container(vWin)
    vConfirm:Dock(TOP)
    vConfirm:DockPadding(iPadX, iPadT, iPadX, iPadB)
    local iTextH = E(3.2) + E(0.9) + draw.GetFontHeight(fH2) + E(0.6) + #tP * iPLine + E(0.9) + iLinkH
    vConfirm:SetTall(iPadT + iTextH + E(1.3) + E(3) + iPadB)

    local vCText = vConfirm:Add("DPanel")
    vCText:Dock(TOP)
    vCText:SetTall(iTextH)
    function vCText:Paint(w, h)
        local iC = E(3.2)
        SUI.Disc(w / 2, iC / 2, iC / 2, cGoldLine)
        SUI.Disc(w / 2, iC / 2, iC / 2 - 1, cGoldBg)
        draw.SimpleText("!", EF("Bold", 1.5), w / 2, iC / 2, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local y = iC + E(0.9)
        draw.SimpleText("Redirection vers la boutique", fH2, w / 2, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + draw.GetFontHeight(fH2) + E(0.6)
        for _, s in ipairs(tP) do
            draw.SimpleText(s, fP, w / 2, y, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iPLine
        end
        y = y + E(0.9)
        SUI.BoxStroke(E(0.7), 0, y, w, iLinkH, cLinkBg, C.StrokeO)
        y = y + E(0.7)
        for _, s in ipairs(tLink) do
            draw.SimpleText(s, fLink, w / 2, y, C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iLinkLine
        end
    end

    local vBtns = SUI.Container(vConfirm)
    vBtns:Dock(TOP)
    vBtns:SetTall(E(3))
    vBtns:DockMargin(0, E(1.3), 0, 0)
    local vBack = vBtns:Add("SUI.Button")
    vBack:SetStyle("ghost")
    vBack:SetLabel("Annuler")
    vBack:SetRadius(E(0.85))
    local vGo = vBtns:Add("SUI.Button")
    vGo:SetStyle("accent")
    vGo:SetLabel("Continuer")
    vGo:SetRadius(E(0.85))
    vGo.cTextOverride = cBuyTxt
    function vBtns:PerformLayout(w, h)
        local iGap = E(0.7)
        local iHalf = math.floor((w - iGap) / 2)
        vBack:SetPos(0, 0) vBack:SetSize(iHalf, h)
        vGo:SetPos(iHalf + iGap, 0) vGo:SetSize(w - iHalf - iGap, h)
    end

    -- Affichage d'une étape : la fenêtre prend la hauteur de l'étape
    local function ShowStep(bConfirm)
        vMain:SetVisible(not bConfirm)
        vConfirm:SetVisible(bConfirm)
        vWin:SetTall(bConfirm and vConfirm:GetTall() or vMain:GetTall())
        vWin:Center()
    end

    function vBuy:DoClick()
        if sLink == "" then return end
        ShowStep(true)
    end
    function vBack:DoClick()
        if bDirect then vMenu:Close() return end
        ShowStep(false)
    end
    function vGo:DoClick()
        -- même vérification que le pont JS : on n'ouvre que du http(s)
        if sLink == "" or not string.find(sLink, "^https?://") then return end
        gui.OpenURL(sLink)
        vMenu:Close()
    end

    -- Croix flottante en haut à droite
    local vClose = vWin:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetSize(E(2.4), E(2.4))
    vClose:SetPos(iW - E(0.9) - E(2.4), E(0.9))
    function vClose:DoClick() vMenu:Close() end

    -- Mode "direct" (panneau VIP) : on ouvre directement l'avertissement
    ShowStep(bDirect)
end

-- =====================================================================
--  Ouverture
-- =====================================================================

local function openPopup(tPayload)
    if IsValid(SunsetPromo.Popup) then SunsetPromo.Popup:Remove() end

    -- Client 32 bits : version Lua (le DHTML plein écran épuise la mémoire)
    if SunsetUI and SunsetUI.UseLua() then
        return openPopupLua(tPayload)
    end

    local json = string.gsub(util.TableToJSON(tPayload), "</", "<\\/")

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(ScrW(), ScrH())
    pnl:SetPos(0, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetPromo.Popup = pnl

    pnl:AddFunction("gmod", "buy", function()
        local sLink = tostring(tPayload.link or "")
        if sLink == "" then return end
        -- re-verif cote Lua : on n'ouvre que du http(s)
        if not string.find(sLink, "^https?://") then return end
        gui.OpenURL(sLink)
        if IsValid(pnl) then pnl:Remove() end
    end)

    pnl:AddFunction("gmod", "close", function()
        if IsValid(pnl) then pnl:Remove() end
    end)

    pnl.OnRemove = function(self)
        if SunsetPromo.Popup == self then SunsetPromo.Popup = nil end
    end
end

net.Receive("SunsetPromo_Shop", function()
    openPopup({
        title  = net.ReadString(),
        model  = net.ReadString(),
        descr  = net.ReadString(),
        price  = net.ReadString(),
        link   = net.ReadString(),
        direct = net.ReadBool(), -- panneau VIP : avertissement direct
    })
end)

