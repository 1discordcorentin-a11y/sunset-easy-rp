-- oink.industries
-- lua source: addons/sunseteasy_visuel/lua/sunseteasy_visuel/cl_menu.lua
--[[
    Sunset EasyRP - VISUEL
    cl_menu.lua : OUTIL DE REGLAGE (menu DHTML colle a droite de l'ecran).

    Particularite volontaire : le menu ne couvre QUE la bande de droite et
    n'assombrit pas le reste -> on voit la map changer en direct pendant
    qu'on bouge les sliders. Le bouton "Comparer" coupe tous les filtres
    tant qu'on le maintient (avant / apres).

    Style Sunset habituel (navy + degrade orange->corail).
    Ouverture : !visuel  |  console : sunset_visuel
]]--

SunsetVisuel = SunsetVisuel or {}

local C = SunsetVisuel.Config
local PANEL_W = 430

-- =====================================================================
--  Payload envoye au HTML
-- =====================================================================
local function buildPayload()
    local admin = SunsetVisuel.IsAdmin()
    local canTune = admin or not C.ForceDefault

    local groups = {}
    for _, g in ipairs(SunsetVisuel.Groups) do
        local items = {}
        if admin then
            for _, p in ipairs(SunsetVisuel.Params) do
                if p.group == g.id then
                    items[#items + 1] = {
                        key = p.key,
                        label = p.label,
                        min = p.min,
                        max = p.max,
                        unit = p.unit or "",
                        adv = p.adv and true or false,
                        help = p.help,
                        value = math.Round((tonumber(SunsetVisuel.Get(p.key)) or 0) / p.scale),
                    }
                end
            end
        end

        local toggle = nil
        if g.toggle and canTune then
            toggle = { key = g.toggle, value = SunsetVisuel.Get(g.toggle) and true or false }
        end

        -- Un groupe sans slider ni interrupteur n'a rien a montrer.
        if #items > 0 or toggle then
            groups[#groups + 1] = {
                id = g.id, label = g.label, icon = g.icon, note = g.note,
                toggle = toggle, items = items,
            }
        end
    end

    local presets = {}
    if canTune then
        for _, p in ipairs(SunsetVisuel.Presets) do
            presets[#presets + 1] = { id = p.id, label = p.label }
        end
    end

    return {
        admin = admin,
        forced = C.ForceDefault and true or false,
        enabled = SunsetVisuel.Get("enabled") and true or false,
        intensity = math.Round((tonumber(SunsetVisuel.Get("intensity")) or 1) * 100),
        groups = groups,
        presets = presets,
    }
end

-- =====================================================================
--  Gabarit HTML / CSS / JS
-- =====================================================================
local HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
:root{
	--bg0:#0a0d1c;--card:#151a33;
	--tx:#eef0ff;--tx2:#9aa0c3;--tx3:#6e7494;
	--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.16);
	--surf:rgba(255,255,255,.04);--surf2:rgba(255,255,255,.08);
	--g1:#ffb155;--g2:#ff7a48;--g3:#ff4d6d;--green:#2ee6a8;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;
	font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif;color:var(--tx);
	-webkit-font-smoothing:antialiased;font-size:13px;}
#app{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;
	background:linear-gradient(180deg,rgba(16,21,45,.97) 0%,rgba(9,12,26,.97) 100%);
	border-left:1px solid var(--line2);
	transform:translateX(105%);transition:transform .2s ease;}
body.show #app{transform:translateX(0);}

/* ---- Header ---- */
#head{padding:16px 18px 14px;border-bottom:1px solid var(--line);
	display:flex;align-items:flex-start;justify-content:space-between;gap:10px;flex:0 0 auto;}
#head h1{font-size:16px;font-weight:800;letter-spacing:.4px;
	background:linear-gradient(90deg,var(--g1),var(--g3));-webkit-background-clip:text;
	-webkit-text-fill-color:transparent;}
#head .sub{font-size:10px;color:var(--tx3);margin-top:4px;letter-spacing:2.2px;text-transform:uppercase;}
#close{width:30px;height:30px;border-radius:8px;background:var(--surf);flex:0 0 auto;
	display:flex;align-items:center;justify-content:center;cursor:pointer;color:var(--tx2);
	font-size:14px;transition:.12s;}
#close:hover{background:var(--red);color:#fff;}

/* ---- Contenu ---- */
#content{flex:1;overflow-y:auto;padding:14px 18px 4px;}
#content::-webkit-scrollbar{width:7px;}
#content::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:4px;}

.card{background:var(--surf);border:1px solid var(--line);border-radius:12px;
	padding:12px 13px;margin-bottom:11px;}
.card.off .items{display:none;}
.chead{display:flex;align-items:center;justify-content:space-between;gap:10px;}
.chead .ttl{display:flex;align-items:center;gap:9px;font-size:12.5px;font-weight:700;letter-spacing:.3px;}
.chead .ic{width:21px;height:21px;border-radius:6px;flex:0 0 auto;display:flex;
	align-items:center;justify-content:center;font-size:10px;font-weight:800;color:#20121a;
	background:linear-gradient(140deg,var(--g1),var(--g3));}
.note{font-size:10.5px;color:var(--tx3);line-height:1.45;margin-top:8px;}
.items{margin-top:6px;}

/* ---- Ligne de reglage ---- */
.row{padding:9px 0 3px;border-top:1px solid rgba(255,255,255,.05);}
.row:first-child{border-top:none;}
.row .lab{display:flex;align-items:baseline;justify-content:space-between;gap:10px;margin-bottom:6px;}
.row .lab span{font-size:12px;color:var(--tx2);font-weight:600;}
.row .lab b{font-size:12px;color:var(--g1);font-weight:800;min-width:52px;text-align:right;}
.row .hlp{font-size:10.5px;color:var(--tx3);line-height:1.4;margin:-1px 0 6px;}
input[type=range]{-webkit-appearance:none;width:100%;height:4px;border-radius:3px;
	background:rgba(255,255,255,.14);outline:none;display:block;}
input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:13px;height:13px;
	border-radius:50%;background:#fff;cursor:pointer;box-shadow:0 0 0 3px rgba(255,122,72,.5);}

/* ---- Interrupteur ---- */
.sw{width:40px;height:23px;border-radius:12px;background:rgba(255,255,255,.13);
	position:relative;cursor:pointer;flex:0 0 auto;transition:background .15s;}
.sw.on{background:linear-gradient(90deg,var(--g2),var(--g3));}
.sw .kn{position:absolute;top:3px;left:3px;width:17px;height:17px;border-radius:50%;
	background:#fff;transition:left .15s;box-shadow:0 1px 3px rgba(0,0,0,.4);}
.sw.on .kn{left:20px;}

/* ---- Master ---- */
#master{background:linear-gradient(120deg,rgba(255,122,72,.16),rgba(255,77,109,.07));
	border:1px solid rgba(255,146,96,.28);}
#master .chead .ttl{font-size:13.5px;}

/* ---- Presets ---- */
.presets{display:flex;flex-wrap:wrap;gap:6px;margin-top:9px;}
.pst{padding:7px 12px;border-radius:8px;font-size:11.5px;font-weight:700;cursor:pointer;
	border:1px solid var(--line2);color:var(--tx2);background:rgba(0,0,0,.22);transition:.12s;}
.pst:hover{color:#fff;border-color:var(--g2);}

/* ---- Pied ---- */
#foot{flex:0 0 auto;padding:12px 18px 14px;border-top:1px solid var(--line);
	background:rgba(6,8,18,.55);}
.btnrow{display:flex;gap:8px;}
.btn{flex:1;text-align:center;padding:10px 12px;border-radius:9px;font-size:12px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:var(--surf);
	transition:.12s;user-select:none;}
.btn:hover{background:var(--surf2);}
.btn.grad{border:none;background:linear-gradient(90deg,var(--g1),var(--g2),var(--g3));color:#20121a;}
.btn.cmp:active,.btn.cmp.held{background:linear-gradient(90deg,var(--g2),var(--g3));color:#fff;border-color:transparent;}
.hint{font-size:10.5px;color:var(--tx3);text-align:center;margin-top:9px;line-height:1.45;}
.adv{display:flex;align-items:center;justify-content:space-between;gap:10px;
	padding:9px 12px;border:1px solid var(--line);border-radius:10px;margin-bottom:11px;
	background:rgba(0,0,0,.18);}
.adv span{font-size:11.5px;font-weight:700;color:var(--tx2);letter-spacing:.3px;}
.hidden{display:none !important;}

/* ---- Modale export ---- */
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(4,6,14,.9);
	display:none;flex-direction:column;padding:16px;}
#modal.open{display:flex;}
#modal h2{font-size:14px;font-weight:800;margin-bottom:4px;}
#modal .path{font-size:10.5px;color:var(--tx3);margin-bottom:10px;word-break:break-all;line-height:1.5;}
#modal pre{flex:1;overflow:auto;background:#05070f;border:1px solid var(--line);border-radius:10px;
	padding:11px;font-family:Consolas,monospace;font-size:10.5px;line-height:1.5;color:#cfd6ff;
	white-space:pre;}
#modal pre::-webkit-scrollbar{width:7px;height:7px;}
#modal pre::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:4px;}
#modal .btnrow{margin-top:11px;}
</style></head>
<body>
<div id="app">
	<div id="head">
		<div>
			<h1>REGLAGE VISUEL</h1>
			<div class="sub">Sunset EasyRP</div>
		</div>
		<div id="close">X</div>
	</div>
	<div id="content"></div>
	<div id="foot">
		<div class="btnrow">
			<div class="btn cmp" id="cmp">Comparer</div>
			<div class="btn" id="reset">Reinitialiser</div>
		</div>
		<div class="btnrow" id="exportrow" style="margin-top:8px;">
			<div class="btn grad" id="export">Exporter la config</div>
		</div>
		<div class="hint">Maintiens <b>Comparer</b> pour voir l'image d'origine.<br>
			Echap ferme le menu : les reglages restent appliques.</div>
	</div>
</div>

<div id="modal">
	<h2>Config a coller dans sh_config.lua</h2>
	<div class="path" id="mpath"></div>
	<pre id="mtext"></pre>
	<div class="btnrow">
		<div class="btn grad" id="mclose">Fermer</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;
var showAdv = false;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}

function fillTrack(inp){
	var mn=parseFloat(inp.min),mx=parseFloat(inp.max),v=parseFloat(inp.value);
	var p=mx>mn?((v-mn)/(mx-mn)*100):0;
	inp.style.background='linear-gradient(90deg,#ff7a48 '+p+'%,rgba(255,255,255,.14) '+p+'%)';
}

function makeSwitch(on,cb){
	var sw=el('div','sw'+(on?' on':''));
	sw.innerHTML='<div class="kn"></div>';
	sw.onclick=function(e){
		e.stopPropagation();
		on=!on;sw.className='sw'+(on?' on':'');
		cb(on);
	};
	return sw;
}

function makeSlider(it){
	var row=el('div','row'+(it.adv?' advrow':''));
	if(it.adv&&!showAdv)row.classList.add('hidden');
	var lab=el('div','lab');
	var val=el('b',null,it.value+(it.unit||''));
	lab.appendChild(el('span',null,esc(it.label)));
	lab.appendChild(val);
	row.appendChild(lab);
	if(it.help)row.appendChild(el('div','hlp',esc(it.help)));
	var inp=document.createElement('input');
	inp.type='range';inp.min=it.min;inp.max=it.max;inp.step=1;inp.value=it.value;
	inp.oninput=function(){
		val.textContent=inp.value+(it.unit||'');
		fillTrack(inp);
		gmod.set(it.key,parseFloat(inp.value));
	};
	row.appendChild(inp);
	fillTrack(inp);
	return row;
}

function render(){
	var c=document.getElementById('content');
	c.innerHTML='';

	/* --- Carte principale : on/off + dosage --- */
	var master=el('div','card');master.id='master';
	var mh=el('div','chead');
	mh.appendChild(el('div','ttl','<div class="ic">V</div><div>Filtres visuels</div>'));
	mh.appendChild(makeSwitch(P.enabled,function(on){P.enabled=on;gmod.toggle('enabled',on);}));
	master.appendChild(mh);
	var mi=el('div','items');
	mi.appendChild(makeSlider({key:'intensity',label:'Intensite globale',min:0,max:150,unit:'%',
		value:P.intensity,help:'Dose tous les effets d\'un coup. 0 % = image d\'origine.'}));
	master.appendChild(mi);
	if(P.presets.length){
		var pr=el('div','presets');
		P.presets.forEach(function(p){
			var b=el('div','pst',esc(p.label));
			b.onclick=function(){gmod.action('preset',p.id);};
			pr.appendChild(b);
		});
		master.appendChild(pr);
	}
	c.appendChild(master);

	/* --- Interrupteur "reglages avances" --- */
	if(P.admin){
		var adv=el('div','adv');
		adv.appendChild(el('span',null,'REGLAGES AVANCES'));
		adv.appendChild(makeSwitch(showAdv,function(on){
			showAdv=on;
			[].forEach.call(document.querySelectorAll('.advrow'),function(r){
				if(on)r.classList.remove('hidden');else r.classList.add('hidden');
			});
			[].forEach.call(document.querySelectorAll('input[type=range]'),fillTrack);
		}));
		c.appendChild(adv);
	}

	/* --- Groupes --- */
	P.groups.forEach(function(g){
		var card=el('div','card');
		var head=el('div','chead');
		head.appendChild(el('div','ttl','<div class="ic">'+esc(g.icon||'*')+'</div><div>'+esc(g.label)+'</div>'));
		if(g.toggle){
			head.appendChild(makeSwitch(g.toggle.value,function(on){
				g.toggle.value=on;
				if(on)card.classList.remove('off');else card.classList.add('off');
				gmod.toggle(g.toggle.key,on);
			}));
			if(!g.toggle.value)card.classList.add('off');
		}
		card.appendChild(head);
		var box=el('div','items');
		g.items.forEach(function(it){box.appendChild(makeSlider(it));});
		if(g.note)box.appendChild(el('div','note',esc(g.note)));
		card.appendChild(box);
		c.appendChild(card);
	});

	if(P.forced&&!P.admin){
		c.appendChild(el('div','hint','Le rendu est impose par le serveur.<br>Tu peux seulement le couper ou le doser.'));
	}
}

/* -------- Pied de page -------- */
document.getElementById('close').onclick=function(){gmod.action('close','');};
document.getElementById('reset').onclick=function(){gmod.action('reset','');};
document.getElementById('export').onclick=function(){gmod.action('export','');};
if(!P.admin)document.getElementById('exportrow').classList.add('hidden');

var cmp=document.getElementById('cmp');
function cmpOn(){cmp.classList.add('held');gmod.action('bypass','1');}
function cmpOff(){cmp.classList.remove('held');gmod.action('bypass','0');}
cmp.onmousedown=cmpOn;
cmp.onmouseup=cmpOff;
cmp.onmouseleave=cmpOff;

/* -------- Modale export -------- */
document.getElementById('mclose').onclick=function(){document.getElementById('modal').classList.remove('open');};

/* -------- Rappels Lua -> JS -------- */
window.showExport=function(d){
	document.getElementById('mtext').textContent=d.text;
	document.getElementById('mpath').innerHTML='Copie dans le presse-papier + ecrite dans '+esc(d.path);
	document.getElementById('modal').classList.add('open');
};
window.refresh=function(p){P=p;render();};
window.closeUI=function(){document.body.classList.remove('show');};

document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.action('close','');});

render();
setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- =====================================================================
--  Ouverture / fermeture
-- =====================================================================
local function pushPayload(pnl)
    local json = string.gsub(util.TableToJSON(buildPayload()), "</", "<\\/")
    pnl:QueueJavascript("if(window.refresh)refresh(" .. json .. ")")
end

-- =====================================================================
--  VERSION LUA (clients 32 bits)
--  En 32 bits, le DHTML lance un navigateur Chromium qui epuise la memoire
--  du jeu -> crash. Meme outil en VGUI (kit SunsetUI) : memes appels que le
--  pont JS (SunsetVisuel.Set, Bypass, Reset, SetPreset, WriteExport) et
--  meme payload (buildPayload), reconstruit apres reset / preset.
--  SunsetUI est resolu dans les fonctions (la lib peut se charger apres).
-- =====================================================================

-- Polices : peu de combinaisons (partagees avec le reste du kit)
local tLuaFontDefs = {
    h1 = { "Bold", 1 },
    b  = { "Bold", 0.78 },
    m  = { "Medium", 0.72 },
    s  = { "Medium", 0.62 },
    sb = { "Bold", 0.62 },
}
local tLuaFonts = {}

local function F(sKey)
    local sFont = tLuaFonts[sKey]
    if sFont then return sFont end
    local t = tLuaFontDefs[sKey] or tLuaFontDefs.m
    sFont = SunsetUI.Font(t[1], t[2])
    tLuaFonts[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SunsetVisuel:LuaFonts", function()
    tLuaFonts = {}
end)

-- Couleurs (creees une fois)
local cLuaTop    = Color(16, 21, 45, 248)  -- rgba(16,21,45,.97)
local cLuaBot    = Color(9, 12, 26, 248)   -- rgba(9,12,26,.97)
local cLuaFoot   = Color(6, 8, 18, 140)    -- rgba(6,8,18,.55)
local cLuaRow    = Color(255, 255, 255, 13)
local cLuaTrack  = Color(255, 255, 255, 36)
local cLuaRing   = Color(255, 122, 72, 128)
local cLuaSwOff  = Color(255, 255, 255, 33)
local cLuaKnobSh = Color(0, 0, 0, 90)
local cMasterL   = Color(52, 34, 42)       -- carte principale : degrade orange -> rose
local cMasterM   = Color(40, 27, 42)
local cMasterLn  = Color(81, 53, 53)
local cAdvBg     = Color(14, 17, 34)

-- Icones des groupes (le HTML affiche une lettre)
local tGroupIcons = {
    couleur = "eye", bloom = "zap", nettete = "target",
    vignette = "image", soleil = "sun", flou = "activity",
}

-- ---------------------------------------------------------------------
--  Slider maison (le kit n'en a pas) : valeurs entieres, glisser-deposer
-- ---------------------------------------------------------------------
local SLIDER = {}

function SLIDER:Init()
    self.iMin, self.iMax, self.iValue = 0, 100, 0
    self:SetCursor("hand")
end

function SLIDER:SetRange(iMin, iMax) self.iMin, self.iMax = iMin, iMax end
function SLIDER:SetValue(v) self.iValue = math.Clamp(math.Round(tonumber(v) or 0), self.iMin, self.iMax) end

function SLIDER:UpdateFromCursor()
    local w, h = self:GetSize()
    local iPad = math.floor(h / 2)
    local x = self:CursorPos()
    local f = math.Clamp((x - iPad) / math.max(w - iPad * 2, 1), 0, 1)
    local v = math.Round(self.iMin + f * (self.iMax - self.iMin))
    if v ~= self.iValue then
        self.iValue = v
        if self.OnValueChanged then self:OnValueChanged(v) end
    end
end

function SLIDER:OnMousePressed(iCode)
    if iCode ~= MOUSE_LEFT then return end
    self.bDrag = true
    self:MouseCapture(true)
    self:UpdateFromCursor()
end

function SLIDER:OnMouseReleased(iCode)
    if iCode ~= MOUSE_LEFT then return end
    self.bDrag = false
    self:MouseCapture(false)
end

function SLIDER:Think()
    if not self.bDrag then return end
    if not input.IsMouseDown(MOUSE_LEFT) then
        self.bDrag = false
        self:MouseCapture(false)
        return
    end
    self:UpdateFromCursor()
end

function SLIDER:Paint(w, h)
    local SUI = SunsetUI
    local iPad = math.floor(h / 2)
    local iTrack = math.max(2, math.Round(h * 0.2))
    local y = math.floor((h - iTrack) / 2)
    local iRange = self.iMax - self.iMin
    local f = iRange > 0 and (self.iValue - self.iMin) / iRange or 0
    local iFill = math.Round((w - iPad * 2) * f)
    local r = math.floor(iTrack / 2)
    draw.RoundedBox(r, iPad, y, w - iPad * 2, iTrack, cLuaTrack)
    if iFill > 0 then draw.RoundedBox(r, iPad, y, iFill, iTrack, SUI.Col.Acc2) end
    local iKnob = math.floor(h * 0.3)
    SUI.Disc(iPad + iFill, h / 2, iKnob + math.max(2, math.Round(iKnob * 0.45)), cLuaRing)
    SUI.Disc(iPad + iFill, h / 2, iKnob, SUI.Col.White)
    return true
end

vgui.Register("SunsetVisuel.Slider", SLIDER, "DPanel")

-- ---------------------------------------------------------------------
--  Interrupteur maison (le kit n'en a pas)
-- ---------------------------------------------------------------------
local SWITCH = {}

function SWITCH:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.bOn = false
    self.fAnim = 0
end

function SWITCH:SetOn(b)
    self.bOn = b and true or false
    self.fAnim = self.bOn and 1 or 0
end

function SWITCH:DoClick()
    SunsetUI.Sound("click")
    self.bOn = not self.bOn
    if self.OnToggle then self:OnToggle(self.bOn) end
end

function SWITCH:Paint(w, h)
    local SUI = SunsetUI
    self.fAnim = SUI.Approach(self.fAnim, self.bOn and 1 or 0, 16)
    local r = math.floor(h / 2)
    if self.fAnim > 0.5 then
        SUI.Gradient(r, 0, 0, w, h, SUI.Col.Acc2, nil, SUI.Col.Acc3)
    else
        draw.RoundedBox(r, 0, 0, w, h, cLuaSwOff)
    end
    local iKnob = math.floor(h / 2) - math.max(2, math.Round(h * 0.13))
    local cx = r + (w - r * 2) * self.fAnim
    SUI.Disc(cx, h / 2 + 1, iKnob, cLuaKnobSh)
    SUI.Disc(cx, h / 2, iKnob, SUI.Col.White)
    return true
end

vgui.Register("SunsetVisuel.Switch", SWITCH, "DButton")

-- ---------------------------------------------------------------------
--  Petits blocs de mise en page
-- ---------------------------------------------------------------------

-- Panneau "auto-hauteur" : suit la hauteur de ses enfants dockes en haut
local function autoHeight(v)
    function v:PerformLayout()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        self:SetTall(self:GetTall() + iB)
    end
end

-- Texte enveloppe (hauteur automatique)
local function luaText(vParent, sText, sFontKey, cColor, bCenter)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    v:SetTall(1)
    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local sFont = F(sFontKey)
        self.tLines = SunsetUI.Wrap(sText, sFont, w)
        self.iLine = math.Round(draw.GetFontHeight(sFont) * 1.3)
        local iH = #self.tLines * self.iLine
        if h ~= iH then self:SetTall(iH) end
    end
    function v:Paint(w)
        local tLines = self.tLines
        if not tLines then return end
        local sFont = F(sFontKey)
        local x = bCenter and w / 2 or 0
        local iAlign = bCenter and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT
        for i = 1, #tLines do
            draw.SimpleText(tLines[i], sFont, x, (i - 1) * self.iLine, cColor, iAlign, TEXT_ALIGN_TOP)
        end
    end
    return v
end

-- Rangee de boutons de largeur egale (dockee en haut)
local function buttonRow(vParent, iTall, iMarginTop)
    local SUI = SunsetUI
    local vRow = vParent:Add("DPanel")
    vRow:Dock(TOP)
    vRow:DockMargin(0, iMarginTop or 0, 0, 0)
    vRow:SetTall(iTall)
    function vRow:Paint() end
    function vRow:PerformLayout(w, h)
        local tKids = self:GetChildren()
        local n = #tKids
        if n == 0 then return end
        local iGap = SUI.R(0.4)
        local iW = math.floor((w - iGap * (n - 1)) / n)
        for i, v in ipairs(tKids) do
            v:SetPos((i - 1) * (iW + iGap), 0)
            v:SetSize(i == n and (w - (i - 1) * (iW + iGap)) or iW, h)
        end
    end
    return vRow
end

-- Slider -> valeur interne (memes regles que gmod.set du HTML)
local function setValueLua(sKey, fValue)
    if sKey == "intensity" then
        SunsetVisuel.Set("intensity", fValue / 100)
        return
    end
    local p = SunsetVisuel.ParamByKey[sKey]
    if not p then return end
    SunsetVisuel.Set(sKey, fValue * p.scale)
end

-- Ligne de reglage : libelle, valeur, aide optionnelle, slider
local function sliderRowLua(vParent, it, bFirst)
    local SUI = SunsetUI
    local C = SUI.Col
    local iLabH, iSlH = SUI.R(1.3), SUI.R(1.1)
    local sUnit = it.unit or ""
    local sVal = it.value .. sUnit

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(SUI.R(0.2) + iLabH + iSlH + SUI.R(0.4))

    local vSl = v:Add("SunsetVisuel.Slider")
    vSl:SetRange(it.min, it.max)
    vSl:SetValue(it.value)
    function vSl:OnValueChanged(iVal)
        it.value = iVal
        sVal = iVal .. sUnit
        setValueLua(it.key, iVal)
        if it.fnChanged then it.fnChanged(iVal) end
    end

    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local y = SUI.R(0.2) + iLabH
        if it.help then
            local sFont = F("s")
            self.tHelp = SUI.Wrap(it.help, sFont, w)
            self.iHelpLine = math.Round(draw.GetFontHeight(sFont) * 1.3)
            y = y + #self.tHelp * self.iHelpLine + SUI.R(0.2)
        end
        vSl:SetPos(0, y)
        vSl:SetSize(w, iSlH)
        local iH = y + iSlH + SUI.R(0.4)
        if h ~= iH then self:SetTall(iH) end
    end

    function v:Paint(w)
        if not bFirst then
            surface.SetDrawColor(cLuaRow)
            surface.DrawRect(0, 0, w, 1)
        end
        local cy = SUI.R(0.2) + iLabH / 2
        draw.SimpleText(it.label, F("m"), 0, cy, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sVal, F("b"), w, cy, C.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local tHelp = self.tHelp
        if tHelp then
            local sFont = F("s")
            local y = SUI.R(0.2) + iLabH
            for i = 1, #tHelp do
                draw.SimpleText(tHelp[i], sFont, 0, y + (i - 1) * self.iHelpLine, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
    end
    return v
end

-- Carte : en-tete (icone, titre, interrupteur optionnel), hauteur auto
local function cardLua(vParent, sIcon, sTitle, bToggle, fnToggle, bMaster)
    local SUI = SunsetUI
    local C = SUI.Col
    local iPad = SUI.R(0.75)
    local iHeadH = SUI.R(1.6)

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.55))
    v:DockPadding(iPad, iPad, iPad, iPad)
    autoHeight(v)

    function v:Paint(w, h)
        local r = SUI.R(0.6)
        if bMaster then
            draw.RoundedBox(r, 0, 0, w, h, cMasterLn)
            SUI.Gradient(r - 1, 1, 1, w - 2, h - 2, cMasterM, cMasterL, nil)
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        end
    end

    local vHead = v:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(iHeadH)
    function vHead:Paint(w, h)
        local iBox = SUI.R(1.05)
        local y = (h - iBox) / 2
        SUI.Accent(SUI.R(0.3), 0, y, iBox, iBox)
        SUI.DrawIconC(sIcon, iBox / 2, h / 2, SUI.R(0.62), C.White)
        draw.SimpleText(sTitle, bMaster and F("b") or F("m"), iBox + SUI.R(0.5), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    if bToggle ~= nil then
        local vSw = vHead:Add("SunsetVisuel.Switch")
        vSw:SetOn(bToggle)
        vSw:SetSize(SUI.R(2), SUI.R(1.15))
        function vSw:OnToggle(bOn) fnToggle(bOn) end
        function vHead:PerformLayout(w, h)
            vSw:SetPos(w - vSw:GetWide(), math.floor((h - vSw:GetTall()) / 2))
        end
    end
    return v
end

local function openMenuLua()
    local SUI = SunsetUI
    local C = SUI.Col

    local P = buildPayload()
    local bShowAdv = false
    local iW = math.min(SUI.R(21), math.floor(ScrW() * 0.5))

    -- Bande droite : toute la hauteur, glisse depuis la droite, n'assombrit
    -- pas le reste de l'ecran (on voit la map changer en direct)
    local pnl = vgui.Create("EditablePanel")
    pnl:SetSize(iW, ScrH())
    pnl:SetPos(ScrW(), 0)
    pnl:MakePopup()
    pnl:MoveTo(ScrW() - iW, 0, 0.2, 0, 0.6)
    pnl.iRadius = 0 -- pour SunsetUI.Modal
    SUI.PushMenu(pnl)
    SunsetVisuel.Menu = pnl

    function pnl:Paint(w, h)
        SUI.GradientV(0, 0, 0, w, h, cLuaTop, cLuaBot)
        surface.SetDrawColor(C.Stroke2O)
        surface.DrawRect(0, 0, 1, h)
    end

    local function closeMenu()
        if not IsValid(pnl) or pnl.bClosing then return end
        SunsetVisuel.Bypass = false
        pnl.bClosing = true
        SUI.PopMenu(pnl)
        pnl:SetMouseInputEnabled(false)
        pnl:SetKeyboardInputEnabled(false)
        pnl:Stop()
        pnl:MoveTo(ScrW(), 0, 0.2, 0, -1, function()
            if IsValid(pnl) then pnl:Remove() end
        end)
    end
    SunsetVisuel.CloseMenu = closeMenu
    pnl.Close = closeMenu -- Echap (SunsetUI.CloseTop)

    function pnl:OnRemove()
        SUI.PopMenu(self)
        SunsetVisuel.Bypass = false
        if SunsetVisuel.Menu == self then SunsetVisuel.Menu = nil end
    end

    -- ---- En-tete ----
    local vHead = pnl:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(3.6))
    local sSub = SUI.Upper("Sunset EasyRP")
    function vHead:Paint(w, h)
        local x, y = SUI.R(0.9), SUI.R(0.75)
        draw.SimpleText("RÉGLAGE VISUEL", F("h1"), x, y, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(sSub, F("sb"), x, y + draw.GetFontHeight(F("h1")) + SUI.R(0.15), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end
    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetSize(SUI.R(1.6), SUI.R(1.6))
    function vClose:DoClick() closeMenu() end
    function vHead:PerformLayout(w)
        vClose:SetPos(w - SUI.R(0.9) - vClose:GetWide(), SUI.R(0.75))
    end

    -- ---- Pied (place reservee en bas pour l'avis "menu 32 bits") ----
    local vFoot = pnl:Add("DPanel")
    vFoot:Dock(BOTTOM)
    local iNotice = SUI.Notice32 and SUI.R(2.9) or 0
    vFoot:DockPadding(SUI.R(0.9), SUI.R(0.7), SUI.R(0.9), SUI.R(0.7) + iNotice)
    function vFoot:Paint(w, h)
        surface.SetDrawColor(cLuaFoot)
        surface.DrawRect(1, 0, w - 1, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, 0, w - 1, 1)
    end
    autoHeight(vFoot)

    -- ---- Contenu (docke en dernier : prend le reste) ----
    local vScroll = pnl:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    vScroll:DockMargin(SUI.R(0.9), SUI.R(0.7), SUI.R(0.5), SUI.R(0.3))

    local render

    -- Reconstruit tout le contenu (comme render() du JS) en gardant le defilement
    render = function()
        if not IsValid(pnl) then return end
        local vBar = vScroll:GetVBar()
        local fScroll = vBar:GetScroll()
        vScroll:Clear()

        -- Carte principale : on/off + dosage + presets
        local vMaster = cardLua(vScroll, "eye", "Filtres visuels", P.enabled, function(bOn)
            P.enabled = bOn
            SunsetVisuel.Set("enabled", bOn)
        end, true)
        local vMI = vMaster:Add("DPanel")
        vMI:Dock(TOP)
        vMI:DockMargin(0, SUI.R(0.3), 0, 0)
        function vMI:Paint() end
        autoHeight(vMI)
        sliderRowLua(vMI, {
            key = "intensity", label = "Intensité globale", min = 0, max = 150, unit = "%",
            value = P.intensity, help = "Dose tous les effets d'un coup. 0 % = image d'origine.",
            fnChanged = function(iVal) P.intensity = iVal end,
        }, true)

        if #P.presets > 0 then
            local vFlow = vMaster:Add("DPanel")
            vFlow:Dock(TOP)
            vFlow:DockMargin(0, SUI.R(0.4), 0, 0)
            function vFlow:Paint() end
            for _, p in ipairs(P.presets) do
                local vChip = vFlow:Add("SUI.Chip")
                vChip:SetData(p.label)
                function vChip:DoClick()
                    if SunsetVisuel.SetPreset(tostring(p.id)) then
                        P = buildPayload()
                        timer.Simple(0, render) -- differe : la pastille cliquee est detruite par render
                    end
                end
            end
            -- Retour a la ligne des pastilles (flex-wrap du HTML)
            function vFlow:PerformLayout(w, h)
                if w <= 0 then return end
                local iGap = SUI.R(0.3)
                local x, y, iRowH = 0, 0, 0
                for _, vChild in ipairs(self:GetChildren()) do
                    local cw, ch = vChild:GetSize()
                    if x > 0 and x + cw > w then
                        x = 0
                        y = y + iRowH + iGap
                        iRowH = 0
                    end
                    vChild:SetPos(x, y)
                    x = x + cw + iGap
                    iRowH = math.max(iRowH, ch)
                end
                local iH = y + iRowH
                if h ~= iH then self:SetTall(iH) end
            end
        end

        -- Interrupteur "reglages avances"
        if P.admin then
            local vAdv = vScroll:Add("DPanel")
            vAdv:Dock(TOP)
            vAdv:DockMargin(0, 0, 0, SUI.R(0.55))
            vAdv:SetTall(SUI.R(2.3))
            local sAdv = SUI.Upper("Réglages avancés")
            function vAdv:Paint(w, h)
                SUI.BoxStroke(SUI.R(0.5), 0, 0, w, h, cAdvBg, C.StrokeO)
                draw.SimpleText(sAdv, F("sb"), SUI.R(0.6), h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local vSw = vAdv:Add("SunsetVisuel.Switch")
            vSw:SetOn(bShowAdv)
            vSw:SetSize(SUI.R(2), SUI.R(1.15))
            function vSw:OnToggle(bOn)
                bShowAdv = bOn
                timer.Simple(0, render)
            end
            function vAdv:PerformLayout(w, h)
                vSw:SetPos(w - SUI.R(0.6) - vSw:GetWide(), math.floor((h - vSw:GetTall()) / 2))
            end
        end

        -- Groupes
        for _, g in ipairs(P.groups) do
            local bOn, bToggle = true, nil
            if g.toggle then
                bOn = g.toggle.value and true or false
                bToggle = bOn
            end
            local vCard = cardLua(vScroll, tGroupIcons[g.id] or "settings", tostring(g.label or ""),
                bToggle, function(b)
                    g.toggle.value = b
                    SunsetVisuel.Set(tostring(g.toggle.key), b)
                    timer.Simple(0, render) -- carte coupee = reglages masques
                end)
            if bOn then
                local bFirst = true
                for _, it in ipairs(g.items) do
                    if not it.adv or bShowAdv then
                        local vRow = sliderRowLua(vCard, it, bFirst)
                        if bFirst then vRow:DockMargin(0, SUI.R(0.3), 0, 0) end
                        bFirst = false
                    end
                end
                if g.note then
                    local vNote = luaText(vCard, g.note, "s", C.Muted2)
                    vNote:DockMargin(0, SUI.R(0.4), 0, 0)
                end
            end
        end

        if P.forced and not P.admin then
            local vHint = luaText(vScroll, "Le rendu est imposé par le serveur.\nTu peux seulement le couper ou le doser.", "s", C.Muted2, true)
            vHint:DockMargin(0, 0, 0, SUI.R(0.5))
        end

        -- Defilement conserve (la toile n'a sa taille qu'apres la mise en page)
        timer.Simple(0.03, function()
            if IsValid(vScroll) then vScroll:GetVBar():SetScroll(fScroll) end
        end)
    end

    -- ---- Pied de page ----
    local vRow1 = buttonRow(vFoot, SUI.R(2.1))
    local vCmp = vRow1:Add("SUI.Button")
    vCmp:SetStyle("ghost")
    vCmp:SetFontSize(0.78)
    vCmp:SetLabel("Comparer")
    -- Comparer : maintenu = filtres coupes (avant / apres)
    local function cmpOff()
        if not vCmp.bHeld then return end
        vCmp.bHeld = false
        vCmp:SetStyle("ghost")
        SunsetVisuel.Bypass = false
    end
    function vCmp:OnDepressed()
        SUI.Sound("click")
        self.bHeld = true
        self:SetStyle("accent")
        SunsetVisuel.Bypass = true
    end
    function vCmp:OnReleased() cmpOff() end
    function vCmp:Think()
        if self.bHeld and (not input.IsMouseDown(MOUSE_LEFT) or not self:IsHovered()) then cmpOff() end
    end

    local vReset = vRow1:Add("SUI.Button")
    vReset:SetStyle("ghost")
    vReset:SetFontSize(0.78)
    vReset:SetLabel("Réinitialiser")
    function vReset:DoClick()
        SunsetVisuel.Reset()
        P = buildPayload()
        render()
    end

    if P.admin then
        local vRow2 = buttonRow(vFoot, SUI.R(2.1), SUI.R(0.4))
        local vExport = vRow2:Add("SUI.Button")
        vExport:SetStyle("accent")
        vExport:SetFontSize(0.78)
        vExport:SetLabel("Exporter la config")
        function vExport:DoClick()
            local sTxt, sPath = SunsetVisuel.WriteExport()
            sTxt = tostring(sTxt or "")

            -- Modale : texte a coller dans sh_config.lua
            local iMW = pnl:GetWide() - SUI.R(1.4)
            local iMH = math.floor(pnl:GetTall() * 0.8)
            local vCard, vOv = SUI.Modal(pnl, iMW, iMH)
            local iPad = SUI.R(0.9)
            vCard:DockPadding(iPad, iPad, iPad, iPad)

            local vTitle = vCard:Add("DPanel")
            vTitle:Dock(TOP)
            vTitle:SetTall(SUI.R(1.4))
            function vTitle:Paint(w, h)
                draw.SimpleText("Config à coller dans sh_config.lua", F("b"), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local vPath = luaText(vCard, "Copiée dans le presse-papier + écrite dans " .. tostring(sPath or "?"), "s", C.Muted2)
            vPath:DockMargin(0, SUI.R(0.2), 0, SUI.R(0.6))

            local vBtnClose = vCard:Add("SUI.Button")
            vBtnClose:Dock(BOTTOM)
            vBtnClose:DockMargin(0, SUI.R(0.6), 0, 0)
            vBtnClose:SetTall(SUI.R(2.1))
            vBtnClose:SetStyle("accent")
            vBtnClose:SetFontSize(0.78)
            vBtnClose:SetLabel("Fermer")
            function vBtnClose:DoClick() vOv:Close() end

            -- Lecture seule : frappe refusee, toute modification annulee
            local vText = vCard:Add("SUI.Entry")
            vText:Dock(FILL)
            vText:SetMultiline(true)
            vText:SetFontSize(0.62)
            vText:SetFilter(function() return false end)
            vText:SetValue(sTxt)
            vText.vEntry:SetVerticalScrollbarEnabled(true)
            function vText:OnChange(sValue)
                if sValue ~= sTxt then self:SetValue(sTxt) end
            end
        end
    end

    local vHint = luaText(vFoot, "Maintiens Comparer pour voir l'image d'origine.\nÉchap ferme le menu : les réglages restent appliqués.", "s", C.Muted2, true)
    vHint:DockMargin(0, SUI.R(0.5), 0, 0)

    if SUI.Notice32 then SUI.Notice32(pnl) end

    render()
end

function SunsetVisuel.OpenMenu()
    -- Outil de reglage reserve aux SUPERADMIN : les joueurs passent par
    -- Q > Options > EasyRP Option pour couper ou doser les filtres.
    if not SunsetVisuel.IsAdmin() then return end

    if IsValid(SunsetVisuel.Menu) then
        SunsetVisuel.CloseMenu()
        return
    end

    -- Client 32 bits (SunsetUI) : le DHTML épuise la mémoire -> crash.
    -- Même outil en Lua (VGUI), cf. section "VERSION LUA" plus haut.
    if SunsetUI and SunsetUI.UseLua() then
        openMenuLua()
        return
    end

    local json = string.gsub(util.TableToJSON(buildPayload()), "</", "<\\/")

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(PANEL_W, ScrH())
    pnl:SetPos(ScrW() - PANEL_W, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetVisuel.Menu = pnl

    local function closeMenu()
        if not IsValid(pnl) then return end
        SunsetVisuel.Bypass = false
        pnl:QueueJavascript("if(window.closeUI)closeUI()")
        timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
    end
    SunsetVisuel.CloseMenu = closeMenu

    -- Slider deplace : application immediate (unites d'affichage -> internes).
    pnl:AddFunction("gmod", "set", function(key, value)
        key = tostring(key)
        value = tonumber(value)
        if not value then return end

        if key == "intensity" then
            SunsetVisuel.Set("intensity", value / 100)
            return
        end

        local p = SunsetVisuel.ParamByKey[key]
        if not p then return end
        SunsetVisuel.Set(key, value * p.scale)
    end)

    pnl:AddFunction("gmod", "toggle", function(key, on)
        SunsetVisuel.Set(tostring(key), on and true or false)
    end)

    pnl:AddFunction("gmod", "action", function(name, arg)
        name = tostring(name)

        if name == "close" then
            closeMenu()

        elseif name == "bypass" then
            SunsetVisuel.Bypass = (tostring(arg) == "1")

        elseif name == "reset" then
            SunsetVisuel.Reset()
            pushPayload(pnl)

        elseif name == "preset" then
            if SunsetVisuel.SetPreset(tostring(arg)) then pushPayload(pnl) end

        elseif name == "export" then
            local txt, path = SunsetVisuel.WriteExport()
            local js = string.gsub(util.TableToJSON({ text = txt, path = path }), "</", "<\\/")
            pnl:QueueJavascript("if(window.showExport)showExport(" .. js .. ")")
        end
    end)

    pnl.OnRemove = function()
        SunsetVisuel.Bypass = false
        if SunsetVisuel.Menu == pnl then SunsetVisuel.Menu = nil end
    end
end

function SunsetVisuel.CloseMenu()
    if IsValid(SunsetVisuel.Menu) then SunsetVisuel.Menu:Remove() end
end

concommand.Add(C.ConCommand, function() SunsetVisuel.OpenMenu() end,
    nil, "Ouvre l'outil de reglage visuel Sunset.")

-- Ouverture demandee par le serveur (commande chat).
net.Receive("SunsetVisuel_Open", function()
    SunsetVisuel.OpenMenu()
end)

