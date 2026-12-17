-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/sunseteasy_promo/cl_menu.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    cl_menu.lua : menu d'edition DHTML colle a droite de l'ecran.

    Comme l'outil visuel : le menu ne couvre QUE la bande de droite et
    n'assombrit pas le reste -> on voit l'entite bouger EN DIRECT pendant
    qu'on manipule les sliders (taille / rotation / inclinaison / roulis /
    hauteur). Les valeurs partent au serveur via SunsetPromo_Live,
    throttlees a 60 ms.

    Ouverture : uniquement a la demande du serveur (clic du tool).
    Style Sunset habituel (navy + degrade orange->corail).
]]--

SunsetPromo = SunsetPromo or {}

local C = SunsetPromo.Config
local PANEL_W = 430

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
.chead{display:flex;align-items:center;gap:9px;font-size:12.5px;font-weight:700;
	letter-spacing:.3px;margin-bottom:4px;}
.chead .ic{width:21px;height:21px;border-radius:6px;flex:0 0 auto;display:flex;
	align-items:center;justify-content:center;font-size:10px;font-weight:800;color:#20121a;
	background:linear-gradient(140deg,var(--g1),var(--g3));}
.note{font-size:10.5px;color:var(--tx3);line-height:1.45;margin-top:7px;}

/* ---- Champs texte ---- */
.field{margin-top:8px;}
.field .flab{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:5px;}
.field .flab span{font-size:11.5px;color:var(--tx2);font-weight:600;}
.field .flab i{font-style:normal;font-size:10px;color:var(--tx3);}
input[type=text],textarea{width:100%;background:rgba(0,0,0,.28);border:1px solid var(--line2);
	border-radius:8px;color:var(--tx);font-family:inherit;font-size:12px;padding:8px 10px;
	outline:none;transition:border-color .12s;}
input[type=text]:focus,textarea:focus{border-color:var(--g2);}
input.bad,textarea.bad{border-color:var(--red) !important;}
textarea{resize:none;height:74px;line-height:1.45;}
.mrow{display:flex;gap:7px;margin-top:8px;}
.mrow input{flex:1;font-family:Consolas,monospace;font-size:11px;}
.mbtn{flex:0 0 auto;padding:8px 13px;border-radius:8px;font-size:11.5px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:var(--surf2);
	transition:.12s;user-select:none;display:flex;align-items:center;}
.mbtn:hover{border-color:var(--g2);color:#fff;}
.rotrow{display:flex;gap:7px;}
.rotrow .mbtn{flex:1;justify-content:center;}

/* ---- Ligne de reglage ---- */
.row{padding:9px 0 3px;border-top:1px solid rgba(255,255,255,.05);}
.row:first-child{border-top:none;}
.row .lab{display:flex;align-items:baseline;justify-content:space-between;gap:10px;margin-bottom:6px;}
.row .lab span{font-size:12px;color:var(--tx2);font-weight:600;}
.row .lab b{font-size:12px;color:var(--g1);font-weight:800;min-width:52px;text-align:right;
	cursor:pointer;border-bottom:1px dotted transparent;}
.row .lab b:hover{border-bottom-color:var(--g2);}
.valinput{width:64px;background:rgba(0,0,0,.35);border:1px solid var(--g2);border-radius:6px;
	color:var(--g1);font-weight:800;font-size:12px;text-align:right;padding:2px 6px;
	outline:none;font-family:inherit;}
.srow{display:flex;align-items:center;gap:9px;}
.srow input[type=range]{flex:1;}
.rst{width:22px;height:22px;flex:0 0 auto;border:1px solid var(--line2);border-radius:6px;
	display:flex;align-items:center;justify-content:center;cursor:pointer;
	color:var(--tx3);font-size:12px;line-height:1;user-select:none;transition:.12s;}
.rst:hover{color:#fff;border-color:var(--g2);background:var(--surf2);}
input[type=range]{-webkit-appearance:none;width:100%;height:4px;border-radius:3px;
	background:rgba(255,255,255,.14);outline:none;display:block;}
input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:13px;height:13px;
	border-radius:50%;background:#fff;cursor:pointer;box-shadow:0 0 0 3px rgba(255,122,72,.5);}

/* ---- Pied ---- */
#foot{flex:0 0 auto;padding:12px 18px 14px;border-top:1px solid var(--line);
	background:rgba(6,8,18,.55);}
.btnrow{display:flex;gap:8px;}
.btnrow + .btnrow{margin-top:8px;}
.btn{flex:1;text-align:center;padding:10px 12px;border-radius:9px;font-size:12px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:var(--surf);
	transition:.12s;user-select:none;}
.btn:hover{background:var(--surf2);}
.btn.grad{border:none;background:linear-gradient(90deg,var(--g1),var(--g2),var(--g3));color:#20121a;}
.btn.danger{color:var(--red);border-color:rgba(255,93,108,.35);}
.btn.danger:hover,.btn.danger.arm{background:var(--red);color:#fff;border-color:transparent;}
.hint{font-size:10.5px;color:var(--tx3);text-align:center;margin-top:9px;line-height:1.45;}
.hidden{display:none !important;}
</style></head>
<body>
<div id="app">
	<div id="head">
		<div>
			<h1 id="title">PROMO BOUTIQUE</h1>
			<div class="sub" id="subtitle">Nouvelle entite</div>
		</div>
		<div id="close">X</div>
	</div>
	<div id="content">

		<div class="card">
			<div class="chead"><div class="ic">M</div><div>Modele</div></div>
			<div class="mrow">
				<input type="text" id="model" spellcheck="false"
					placeholder="models/props_junk/wood_crate001a.mdl">
				<div class="mbtn" id="applymodel">Appliquer</div>
			</div>
			<div class="note">Chemin complet du modele (models/...). Il s'applique
				en direct sur l'entite.</div>
		</div>

		<div class="card">
			<div class="chead"><div class="ic">R</div><div>Reglages</div></div>
			<div id="sliders"></div>
		</div>

		<div class="card">
			<div class="chead"><div class="ic">T</div><div>Texte</div></div>
			<div class="field">
				<div class="flab"><span>Titre</span><i id="tcount"></i></div>
				<input type="text" id="ftitle" spellcheck="false" placeholder="Ex : Pack AK-47 Doree">
			</div>
			<div class="field">
				<div class="flab"><span>Description</span><i id="dcount"></i></div>
				<textarea id="fdescr" spellcheck="false"
					placeholder="Ce que verra le joueur dans la fiche produit..."></textarea>
			</div>
		</div>

		<div class="card">
			<div class="chead"><div class="ic">B</div><div>Boutique</div></div>
			<div class="field">
				<div class="flab"><span>Prix affiche</span></div>
				<input type="text" id="fprice" spellcheck="false" placeholder="Ex : 9,99 EUR">
			</div>
			<div class="field">
				<div class="flab"><span>Lien du produit boutique</span></div>
				<input type="text" id="flink" spellcheck="false" style="font-family:Consolas,monospace;font-size:11px;"
					placeholder="https://sunsetgames.fr/boutique/...">
			</div>
			<div class="note">Le bouton Acheter de la fiche envoie le joueur sur ce
				lien (avec un avertissement site externe). Vide = bouton indisponible.</div>
		</div>

	</div>
	<div id="foot">
		<div class="btnrow">
			<div class="btn" id="cancel">Annuler</div>
			<div class="btn grad" id="save">Creer</div>
		</div>
		<div class="btnrow" id="delrow">
			<div class="btn danger" id="del">Supprimer l'entite</div>
		</div>
		<div class="hint">Les sliders bougent l'entite en direct.<br>
			Rien n'est sauvegarde tant que tu n'enregistres pas.</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}
var DEG='\u00B0';

function fillTrack(inp){
	var mn=parseFloat(inp.min),mx=parseFloat(inp.max),v=parseFloat(inp.value);
	var p=mx>mn?((v-mn)/(mx-mn)*100):0;
	inp.style.background='linear-gradient(90deg,#ff7a48 '+p+'%,rgba(255,255,255,.14) '+p+'%)';
}

/* -------- Sliders (cle -> gmod.live) -------- */
/* Saisie directe : clic sur la valeur -> petit champ texte. Entree ou clic
   ailleurs applique (borne min/max), Echap annule. Les sliders sont trop
   imprecis pour viser un chiffre exact. */
function makeEditable(val,getRaw,setRaw,toDisplay){
	val.title='Clique pour taper la valeur';
	val.onclick=function(){
		if(val.style.display==='none')return;
		var inp2=document.createElement('input');
		inp2.type='text';inp2.className='valinput';
		inp2.value=toDisplay(getRaw());
		val.style.display='none';
		val.parentNode.insertBefore(inp2,val);
		inp2.focus();inp2.select();
		function done(apply){
			inp2.onblur=null;
			if(apply){
				var t=parseFloat(String(inp2.value).replace(',','.'));
				if(!isNaN(t))setRaw(t);
			}
			inp2.parentNode.removeChild(inp2);
			val.style.display='';
		}
		inp2.onblur=function(){done(true);};
		inp2.onkeydown=function(e){
			e.stopPropagation();
			if(e.key==='Enter')done(true);
			else if(e.key==='Escape')done(false);
		};
	};
}

var SLIDERS=[
	{key:'scale', label:'Taille',      min:P.lim.smin, max:P.lim.smax, def:100, mult:100,
		fmt:function(v){return 'x'+(v/100).toFixed(2);}},
	{key:'yaw',   label:'Rotation',    min:0,    max:360, def:0, fmt:function(v){return v+DEG;}},
	{key:'pitch', label:'Inclinaison', min:-90,  max:90,  def:0, fmt:function(v){return v+DEG;}},
	{key:'roll',  label:'Roulis',      min:-180, max:180, def:0, fmt:function(v){return v+DEG;}},
	{key:'hoff',  label:'Hauteur',     min:P.lim.hmin, max:P.lim.hmax, def:0,
		fmt:function(v){return (v>0?'+':'')+v;}},
	{key:'side',  label:'Gauche / Droite', min:-P.lim.shift, max:P.lim.shift, def:0,
		fmt:function(v){return v===0?'0':(v>0?v+' D':(-v)+' G');}},
	{key:'fwd',   label:'Avancer / Reculer', min:-P.lim.shift, max:P.lim.shift, def:0,
		fmt:function(v){return v===0?'0':(v>0?v+' A':(-v)+' R');}},
	{key:'titleh', label:'Hauteur du titre', min:P.lim.thmin, max:P.lim.thmax, def:0,
		fmt:function(v){return (v>0?'+':'')+v;}},
	{key:'tside', label:'Titre gauche / droite', min:-P.lim.shift, max:P.lim.shift, def:0,
		fmt:function(v){return v===0?'0':(v>0?v+' D':(-v)+' G');}},
	{key:'titlesize', label:'Taille du titre', min:P.lim.tsmin, max:P.lim.tsmax, def:100,
		fmt:function(v){return v+'%';}}
];

function makeSlider(s){
	var row=el('div','row');
	var lab=el('div','lab');
	var val=el('b',null,s.fmt(P[s.key]));
	lab.appendChild(el('span',null,esc(s.label)));
	lab.appendChild(val);
	row.appendChild(lab);
	var inp=document.createElement('input');
	inp.type='range';inp.min=s.min;inp.max=s.max;inp.step=1;inp.value=P[s.key];
	function setVal(v){
		P[s.key]=v;
		val.textContent=s.fmt(v);
		fillTrack(inp);
		gmod.live(s.key,v);
	}
	inp.oninput=function(){setVal(parseFloat(inp.value));};
	var mult=s.mult||1;
	makeEditable(val,
		function(){return P[s.key];},
		function(t){
			var raw=Math.round(t*mult);
			raw=Math.max(s.min,Math.min(s.max,raw));
			inp.value=raw;
			setVal(raw);
		},
		function(raw){return mult===1?String(raw):String(raw/mult);});
	var srow=el('div','srow');
	srow.appendChild(inp);
	var rst=el('div','rst');
	rst.textContent='\u21BA';
	rst.title='Remettre a '+s.fmt(s.def);
	rst.onclick=function(){
		inp.value=s.def;
		setVal(s.def);
	};
	srow.appendChild(rst);
	row.appendChild(srow);
	fillTrack(inp);
	return row;
}

var box=document.getElementById('sliders');
SLIDERS.forEach(function(s){box.appendChild(makeSlider(s));});

/* -------- Rotation du titre : boutons crantes a 90 degres -------- */
(function(){
	var row=el('div','row');
	var lab=el('div','lab');
	var val=el('b',null,Math.round(P.titleyaw)+DEG);
	lab.appendChild(el('span',null,'Rotation du titre'));
	lab.appendChild(val);
	row.appendChild(lab);
	var btns=el('div','rotrow');
	/* Crante sur les angles de base GMod (0/90/180/270) : un titre pose a
	   24 ou 235 degres saute d'abord au multiple de 90 le plus proche dans
	   le sens du clic, puis tourne par pas de 90. */
	function turn(d){
		var m=P.titleyaw/90;
		var v=(d>0?Math.ceil(m+1e-6):Math.floor(m-1e-6))*90;
		P.titleyaw=((v%360)+360)%360;
		val.textContent=Math.round(P.titleyaw)+DEG;
		gmod.live('titleyaw',P.titleyaw);
	}
	makeEditable(val,
		function(){return P.titleyaw;},
		function(t){
			P.titleyaw=((Math.round(t)%360)+360)%360;
			val.textContent=Math.round(P.titleyaw)+DEG;
			gmod.live('titleyaw',P.titleyaw);
		},
		function(v){return String(Math.round(v));});
	var b1=el('div','mbtn rot','-90'+DEG);
	b1.onclick=function(){turn(-90);};
	var b2=el('div','mbtn rot','+90'+DEG);
	b2.onclick=function(){turn(90);};
	btns.appendChild(b1);btns.appendChild(b2);
	row.appendChild(btns);
	box.appendChild(row);
})();

/* -------- Modele -------- */
var modelInp=document.getElementById('model');
modelInp.value=P.model||'';
function applyModel(){
	var m=modelInp.value.replace(/^\s+|\s+$/g,'');
	if(!m){modelInp.className='bad';return;}
	modelInp.className='';
	gmod.model(m);
}
document.getElementById('applymodel').onclick=applyModel;
modelInp.onkeydown=function(e){if(e.key==='Enter')applyModel();};

/* -------- Textes + compteurs -------- */
var tInp=document.getElementById('ftitle'),dInp=document.getElementById('fdescr');
var pInp=document.getElementById('fprice'),lInp=document.getElementById('flink');
tInp.maxLength=P.lim.tmax;dInp.maxLength=P.lim.dmax;
pInp.maxLength=P.lim.pmax;lInp.maxLength=P.lim.lmax;
tInp.value=P.title||'';dInp.value=P.descr||'';
pInp.value=P.price||'';lInp.value=P.link||'';
lInp.oninput=function(){lInp.className='';};
function counters(){
	document.getElementById('tcount').textContent=tInp.value.length+'/'+P.lim.tmax;
	document.getElementById('dcount').textContent=dInp.value.length+'/'+P.lim.dmax;
}
tInp.oninput=function(){tInp.className='';counters();};
dInp.oninput=counters;
counters();

/* -------- Entete / boutons selon nouveau ou existant -------- */
if(!P.isNew){
	document.getElementById('subtitle').textContent='Modification';
	document.getElementById('save').textContent='Enregistrer';
}else{
	document.getElementById('delrow').classList.add('hidden');
}

document.getElementById('save').onclick=function(){
	var title=tInp.value.replace(/^\s+|\s+$/g,'');
	if(!title){tInp.className='bad';tInp.focus();return;}
	var link=lInp.value.replace(/^\s+|\s+$/g,'');
	if(link&&!/^https?:\/\//i.test(link)){lInp.className='bad';lInp.focus();return;}
	gmod.action('save',JSON.stringify({title:title,descr:dInp.value,price:pInp.value,link:link}));
};

document.getElementById('cancel').onclick=function(){gmod.action('cancel','');};
document.getElementById('close').onclick=function(){gmod.action('cancel','');};

/* Supprimer : premier clic arme, second confirme (3 s pour se raviser). */
var delBtn=document.getElementById('del'),delArmed=false,delTimer=null;
delBtn.onclick=function(){
	if(!delArmed){
		delArmed=true;
		delBtn.classList.add('arm');
		delBtn.textContent='Confirmer la suppression ?';
		delTimer=setTimeout(function(){
			delArmed=false;
			delBtn.classList.remove('arm');
			delBtn.textContent="Supprimer l'entite";
		},3000);
		return;
	}
	clearTimeout(delTimer);
	gmod.action('delete','');
};

document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.action('cancel','');});

window.closeUI=function(){document.body.classList.remove('show');};

setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- =====================================================================
--  Ouverture / fermeture
-- =====================================================================

-- Etat courant des sliders (unites d'affichage) + envoi throttle.
local liveState = nil
local liveDirty = false

local function sendLive()
    if not liveState then return end
    net.Start("SunsetPromo_Live")
        net.WriteFloat(liveState.scale / 100)
        net.WriteFloat(liveState.pitch)
        net.WriteFloat(liveState.yaw)
        net.WriteFloat(liveState.roll)
        net.WriteFloat(liveState.hoff)
        net.WriteFloat(liveState.side)
        net.WriteFloat(liveState.fwd)
        net.WriteFloat(liveState.titleh)
        net.WriteFloat(liveState.tside)
        net.WriteFloat(liveState.titleyaw)
        net.WriteFloat(liveState.titlesize)
    net.SendToServer()
end

local function sendAction(sCmd, sArg)
    net.Start("SunsetPromo_Action")
        net.WriteString(sCmd)
        net.WriteString(sArg or "")
    net.SendToServer()
end

local function closePanel(bFromServer)
    local pnl = SunsetPromo.Menu
    if not IsValid(pnl) then return end
    pnl.ClosedByServer = bFromServer and true or nil
    -- Version Lua (32 bits) : glissement vers la droite puis Remove
    if pnl.SlideOut then pnl:SlideOut() return end
    pnl:QueueJavascript("if(window.closeUI)closeUI()")
    timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
end

-- =====================================================================
--  VERSION LUA (clients 32 bits)
--  En 32 bits, le DHTML lance un navigateur Chromium qui epuise la memoire
--  du jeu -> crash. Meme menu en VGUI avec le kit SunsetUI, memes envois
--  reseau : sendAction(...) et liveState/liveDirty + timer SunsetPromo_Live.
--  SunsetUI est resolu dans les fonctions (la lib peut se charger apres).
--  SunsetPromo.LuaPanel / LuaFont / LuaText servent aussi a cl_list.lua.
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
SunsetPromo.LuaFont = F

hook.Add("OnScreenSizeChanged", "SunsetPromo:LuaFonts", function()
    tLuaFonts = {}
end)

-- Couleurs propres a la bande (creees une fois)
local cLuaTop   = Color(16, 21, 45, 248)  -- rgba(16,21,45,.97)
local cLuaBot   = Color(9, 12, 26, 248)   -- rgba(9,12,26,.97)
local cLuaFoot  = Color(6, 8, 18, 140)    -- rgba(6,8,18,.55)
local cLuaRow   = Color(255, 255, 255, 13)
local cLuaTrack = Color(255, 255, 255, 36)
local cLuaRing  = Color(255, 122, 72, 128)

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
function SLIDER:GetValue() return self.iValue end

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

vgui.Register("SunsetPromo.Slider", SLIDER, "DPanel")

-- Valeur cliquable a droite d'un libelle (clic -> saisie directe)
local VALUE = {}

function VALUE:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sVal = ""
end

function VALUE:SetVal(s) self.sVal = s end

function VALUE:Paint(w, h)
    local SUI = SunsetUI
    local sFont = F("b")
    local tw = draw.SimpleText(self.sVal, sFont, w, h / 2, SUI.Col.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    if self:IsHovered() then
        surface.SetDrawColor(SUI.Col.Acc2)
        surface.DrawRect(w - tw, math.floor(h / 2 + draw.GetFontHeight(sFont) / 2), tw, 1)
    end
    return true
end

vgui.Register("SunsetPromo.Value", VALUE, "DButton")

-- Texte enveloppe (hauteur automatique), centre ou aligne a gauche
function SunsetPromo.LuaText(vParent, sText, sFontKey, cColor, bCenter)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    v:SetTall(1)
    v.sText = sText
    function v:SetTextValue(s) self.sText = s self:InvalidateLayout() end
    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local sFont = F(sFontKey)
        self.tLines = SunsetUI.Wrap(self.sText, sFont, w)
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

-- Panneau "auto-hauteur" : suit la hauteur de ses enfants dockes en haut
local function autoHeight(v)
    function v:PerformLayout()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        self:SetTall(self:GetTall() + iB)
    end
end
SunsetPromo.LuaAutoHeight = autoHeight

--[[
    Bande laterale droite (meme gabarit que le HTML : toute la hauteur,
    glisse depuis la droite, n'assombrit pas le reste de l'ecran).
    Renvoie le panel ; pnl.vScroll = contenu defilant, pnl.vFoot = pied.
    pnl:Close() (Echap, bouton X) = pnl:SlideOut() par defaut.
    pnl.OnRemoved(self) appele a la suppression.
]]
function SunsetPromo.LuaPanel(sTitle, sSub)
    local SUI = SunsetUI
    local C = SUI.Col
    local iW = math.min(SUI.R(21), math.floor(ScrW() * 0.5))

    local pnl = vgui.Create("EditablePanel")
    pnl:SetSize(iW, ScrH())
    pnl:SetPos(ScrW(), 0)
    pnl:MakePopup()
    pnl:MoveTo(ScrW() - iW, 0, 0.2, 0, 0.6)
    pnl.iRadius = 0 -- pour SunsetUI.Modal
    pnl.sTitle = sTitle
    pnl.sSub = SUI.Upper(sSub or "")
    SUI.PushMenu(pnl)

    function pnl:SetSub(s) self.sSub = SUI.Upper(s or "") end

    function pnl:Paint(w, h)
        SUI.GradientV(0, 0, 0, w, h, cLuaTop, cLuaBot)
        surface.SetDrawColor(C.Stroke2O)
        surface.DrawRect(0, 0, 1, h)
    end

    -- En-tete : titre + sous-titre + bouton X
    local vHead = pnl:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(3.6))
    function vHead:Paint(w, h)
        local x, y = SUI.R(0.9), SUI.R(0.75)
        draw.SimpleText(pnl.sTitle, F("h1"), x, y, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(pnl.sSub, F("sb"), x, y + draw.GetFontHeight(F("h1")) + SUI.R(0.15), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end

    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetSize(SUI.R(1.6), SUI.R(1.6))
    function vClose:DoClick() pnl:Close() end
    function vHead:PerformLayout(w)
        vClose:SetPos(w - SUI.R(0.9) - vClose:GetWide(), SUI.R(0.75))
    end

    -- Pied (hauteur auto). Place reservee en bas pour l'avis "menu 32 bits".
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

    -- Contenu defilant (docke en dernier : prend le reste)
    local vScroll = pnl:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    vScroll:DockMargin(SUI.R(0.9), SUI.R(0.7), SUI.R(0.5), SUI.R(0.3))

    function pnl:SlideOut()
        if self.bClosing then return end
        self.bClosing = true
        SUI.PopMenu(self)
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        self:Stop()
        self:MoveTo(ScrW(), 0, 0.2, 0, -1, function()
            if IsValid(self) then self:Remove() end
        end)
    end
    pnl.Close = pnl.SlideOut

    function pnl:OnRemove()
        SUI.PopMenu(self)
        if self.OnRemoved then self:OnRemoved() end
    end

    if SUI.Notice32 then SUI.Notice32(pnl) end

    pnl.vScroll, pnl.vFoot = vScroll, vFoot
    return pnl
end

-- Bouton "deux clics" : 1er clic arme (libelle de confirmation), 2e valide.
-- Se desarme seul apres 3 s, comme le HTML.
function SunsetPromo.LuaArmButton(vBtn, sLabel, sConfirm, fnConfirm)
    vBtn:SetLabel(sLabel)
    function vBtn:DoClick()
        if not self.fArmed then
            self.fArmed = RealTime() + 3
            self:SetLabel(sConfirm)
            self.cTextOverride = SunsetUI.Col.White
            return
        end
        self.fArmed = nil
        self:SetLabel(sLabel)
        self.cTextOverride = nil
        fnConfirm()
    end
    function vBtn:Think()
        if self.fArmed and RealTime() > self.fArmed then
            self.fArmed = nil
            self:SetLabel(sLabel)
            self.cTextOverride = nil
        end
    end
end

-- Rangee de boutons de largeur egale (docke en haut)
local function buttonRow(vParent, iTall, iMarginTop)
    local SUI = SunsetUI
    local vRow = vParent:Add("DPanel")
    vRow:Dock(TOP)
    vRow:DockMargin(0, iMarginTop or 0, 0, 0)
    vRow:SetTall(iTall)
    vRow:SetPaintBackground(false)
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
SunsetPromo.LuaButtonRow = buttonRow

-- Saisie directe d'une valeur (clic sur le chiffre) : Entree ou perte du
-- focus applique, la valeur est bornee par l'appelant.
local function startValueEdit(vVal, sInit, fnApply)
    local SUI = SunsetUI
    if IsValid(vVal.vEdit) then return end
    local vRow = vVal:GetParent()
    local e = vRow:Add("SUI.Entry")
    e:SetFontSize(0.72)
    local iW = math.max(vVal:GetWide(), SUI.R(4))
    e:SetSize(iW, vVal:GetTall())
    local vx, vy = vVal:GetPos()
    e:SetPos(vx + vVal:GetWide() - iW, vy)
    e:SetFilter(function(sChar) return string.find(sChar, "^[%d%.,%-]$") ~= nil end)
    e:SetValue(sInit)
    vVal:SetVisible(false)
    vVal.vEdit = e

    local bDone = false
    local function done(bApply)
        if bDone then return end
        bDone = true
        if bApply then
            local t = tonumber((string.gsub(e:GetValue(), ",", ".")))
            if t then fnApply(t) end
        end
        if IsValid(vVal) then vVal:SetVisible(true) vVal.vEdit = nil end
        e:Remove()
    end
    function e:OnEnter() done(true) end
    e.fStart = RealTime()
    function e:Think()
        if RealTime() - self.fStart > 0.15 and not self:HasFocus() then done(true) end
    end

    e:RequestFocus()
    e.vEntry:SelectAllText(true)
end

-- Ligne de reglage : libelle, valeur cliquable, slider, bouton de remise a zero
local function luaSliderRow(vParent, s, P, fnLive, bFirst)
    local SUI = SunsetUI
    local C = SUI.Col
    local iMult = s.mult or 1
    local iLabH, iSlH, iGap = SUI.R(1.3), SUI.R(1.1), SUI.R(0.15)

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(iLabH + iGap + iSlH + SUI.R(0.45))
    function v:Paint(w)
        if not bFirst then
            surface.SetDrawColor(cLuaRow)
            surface.DrawRect(0, 0, w, 1)
        end
        draw.SimpleText(s.label, F("m"), 0, SUI.R(0.2) + iLabH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vSl = v:Add("SunsetPromo.Slider")
    vSl:SetRange(s.min, s.max)
    vSl:SetValue(P[s.key])

    local vVal = v:Add("SunsetPromo.Value")
    vVal:SetVal(s.fmt(P[s.key]))

    local vRst = v:Add("SUI.Button")
    vRst:SetStyle("icon")
    vRst:SetIcon("refresh")
    vRst:SetRadius(SUI.R(0.35))

    local function setVal(iVal)
        P[s.key] = iVal
        vVal:SetVal(s.fmt(iVal))
        fnLive(s.key, iVal)
    end

    function vSl:OnValueChanged(iVal) setVal(iVal) end
    function vRst:DoClick()
        vSl:SetValue(s.def)
        setVal(vSl:GetValue())
    end
    function vVal:DoClick()
        local fCur = P[s.key]
        startValueEdit(self, iMult == 1 and tostring(fCur) or tostring(fCur / iMult), function(t)
            local iRaw = math.Clamp(math.Round(t * iMult), s.min, s.max)
            vSl:SetValue(iRaw)
            setVal(iRaw)
        end)
    end

    function v:PerformLayout(w)
        local iVw = SUI.R(4.5)
        vVal:SetPos(w - iVw, SUI.R(0.2))
        vVal:SetSize(iVw, iLabH)
        local y = SUI.R(0.2) + iLabH + iGap
        vRst:SetSize(iSlH, iSlH)
        vRst:SetPos(w - iSlH, y)
        vSl:SetPos(0, y)
        vSl:SetSize(w - iSlH - SUI.R(0.5), iSlH)
    end
    return v
end

-- Carte avec en-tete (icone + titre), hauteur auto
local function luaCard(vParent, sIcon, sTitle)
    local SUI = SunsetUI
    local v = vParent:Add("SUI.Card")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.6))
    v:SetHeader(sIcon, sTitle)
    local iPad = SUI.R(0.8)
    v:DockPadding(iPad, SUI.R(2.9) + SUI.R(0.4), iPad, iPad)
    autoHeight(v)
    return v
end

-- Libelle de champ avec compteur optionnel a droite
local function fieldLabel(vParent, sLabel, iMarginTop)
    local SUI = SunsetUI
    local C = SUI.Col
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, iMarginTop or 0, 0, SUI.R(0.25))
    v:SetTall(SUI.R(1.1))
    v.sCount = nil
    function v:Paint(w, h)
        draw.SimpleText(sLabel, F("m"), 0, h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if self.sCount then
            draw.SimpleText(self.sCount, F("s"), w, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    return v
end

local function luaEntry(vParent, sPlaceholder, iMaxLen, iTall)
    local SUI = SunsetUI
    local e = vParent:Add("SUI.Entry")
    e:Dock(TOP)
    e:SetTall(iTall or SUI.R(1.9))
    e:SetFontSize(0.72)
    if sPlaceholder then e:SetPlaceholder(sPlaceholder) end
    if iMaxLen then e:SetMaxLength(iMaxLen) end
    return e
end

local DEG = "°"

local function signed(v) return (v > 0 and "+" or "") .. v end
local function sideFmt(sPlus, sMinus)
    return function(v)
        if v == 0 then return "0" end
        if v > 0 then return v .. " " .. sPlus end
        return (-v) .. " " .. sMinus
    end
end

local function openMenuLua(P)
    local SUI = SunsetUI
    local C = SUI.Col
    local L = P.lim

    local pnl = SunsetPromo.LuaPanel("PROMO BOUTIQUE", P.isNew and "Nouvelle entité" or "Modification")
    SunsetPromo.Menu = pnl

    -- Slider bouge -> on note, le timer envoie au plus toutes les 60 ms
    local function live(sKey, fValue)
        if not liveState or liveState[sKey] == nil then return end
        liveState[sKey] = fValue
        liveDirty = true
    end

    local vScroll = pnl.vScroll

    -- ---- Modele ----
    local vModelCard = luaCard(vScroll, "box", "Modèle")
    local vMRow = vModelCard:Add("DPanel")
    vMRow:Dock(TOP)
    vMRow:SetTall(SUI.R(1.9))
    vMRow:SetPaintBackground(false)
    function vMRow:Paint() end

    local vApply = vMRow:Add("SUI.Button")
    vApply:Dock(RIGHT)
    vApply:DockMargin(SUI.R(0.4), 0, 0, 0)
    vApply:SetStyle("ghost")
    vApply:SetFontSize(0.78)
    vApply:SetLabel("Appliquer")
    vApply:SizeToLabel()

    local vModel = vMRow:Add("SUI.Entry")
    vModel:Dock(FILL)
    vModel:SetFontSize(0.72)
    vModel:SetPlaceholder("models/props_junk/wood_crate001a.mdl")
    vModel:SetValue(P.model or "")

    local function applyModel()
        local sModel = string.Trim(vModel:GetValue())
        if sModel == "" then vModel:SetError(true) return end
        vModel:SetError(false)
        sendAction("model", sModel)
    end
    vApply.DoClick = applyModel
    function vModel:OnEnter() applyModel() end
    function vModel:OnChange() self:SetError(false) end

    local vMNote = SunsetPromo.LuaText(vModelCard, "Chemin complet du modèle (models/...). Il s'applique en direct sur l'entité.", "s", C.Muted2)
    vMNote:DockMargin(0, SUI.R(0.45), 0, 0)

    -- ---- Reglages (memes sliders que le HTML) ----
    local tSliders = {
        { key = "scale", label = "Taille", min = L.smin, max = L.smax, def = 100, mult = 100,
          fmt = function(v) return string.format("x%.2f", v / 100) end },
        { key = "yaw", label = "Rotation", min = 0, max = 360, def = 0, fmt = function(v) return v .. DEG end },
        { key = "pitch", label = "Inclinaison", min = -90, max = 90, def = 0, fmt = function(v) return v .. DEG end },
        { key = "roll", label = "Roulis", min = -180, max = 180, def = 0, fmt = function(v) return v .. DEG end },
        { key = "hoff", label = "Hauteur", min = L.hmin, max = L.hmax, def = 0, fmt = signed },
        { key = "side", label = "Gauche / Droite", min = -L.shift, max = L.shift, def = 0, fmt = sideFmt("D", "G") },
        { key = "fwd", label = "Avancer / Reculer", min = -L.shift, max = L.shift, def = 0, fmt = sideFmt("A", "R") },
        { key = "titleh", label = "Hauteur du titre", min = L.thmin, max = L.thmax, def = 0, fmt = signed },
        { key = "tside", label = "Titre gauche / droite", min = -L.shift, max = L.shift, def = 0, fmt = sideFmt("D", "G") },
        { key = "titlesize", label = "Taille du titre", min = L.tsmin, max = L.tsmax, def = 100, fmt = function(v) return v .. "%" end },
    }

    local vSetCard = luaCard(vScroll, "settings", "Réglages")
    for i, s in ipairs(tSliders) do
        luaSliderRow(vSetCard, s, P, live, i == 1)
    end

    -- Rotation du titre : crans de 90 degres (meme logique que le HTML : un
    -- titre pose a 24 ou 235 degres saute d'abord au multiple de 90 le plus
    -- proche dans le sens du clic, puis tourne par pas de 90).
    do
        local iLabH, iBtnH = SUI.R(1.3), SUI.R(1.8)
        local vRot = vSetCard:Add("DPanel")
        vRot:Dock(TOP)
        vRot:SetTall(SUI.R(0.2) + iLabH + SUI.R(0.15) + iBtnH + SUI.R(0.45))
        function vRot:Paint(w)
            surface.SetDrawColor(cLuaRow)
            surface.DrawRect(0, 0, w, 1)
            draw.SimpleText("Rotation du titre", F("m"), 0, SUI.R(0.2) + iLabH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local vVal = vRot:Add("SunsetPromo.Value")
        local function setYaw(fYaw)
            P.titleyaw = fYaw % 360
            vVal:SetVal(math.Round(P.titleyaw) .. DEG)
            live("titleyaw", P.titleyaw)
        end
        vVal:SetVal(math.Round(P.titleyaw) .. DEG)
        function vVal:DoClick()
            startValueEdit(self, tostring(math.Round(P.titleyaw)), function(t)
                setYaw(math.Round(t))
            end)
        end

        local function turn(iDir)
            local m = P.titleyaw / 90
            local iSnap = (iDir > 0) and math.ceil(m + 1e-6) or math.floor(m - 1e-6)
            setYaw(iSnap * 90)
        end

        local vBtns = buttonRow(vRot, iBtnH, 0)
        vBtns:Dock(NODOCK) -- place a la main sous le libelle (cf. PerformLayout)
        local vMinus = vBtns:Add("SUI.Button")
        vMinus:SetStyle("ghost")
        vMinus:SetFontSize(0.78)
        vMinus:SetLabel("-90" .. DEG)
        function vMinus:DoClick() turn(-1) end
        local vPlus = vBtns:Add("SUI.Button")
        vPlus:SetStyle("ghost")
        vPlus:SetFontSize(0.78)
        vPlus:SetLabel("+90" .. DEG)
        function vPlus:DoClick() turn(1) end

        function vRot:PerformLayout(w)
            local iVw = SUI.R(4.5)
            vVal:SetPos(w - iVw, SUI.R(0.2))
            vVal:SetSize(iVw, iLabH)
            vBtns:SetPos(0, SUI.R(0.2) + iLabH + SUI.R(0.15))
            vBtns:SetSize(w, iBtnH)
        end
    end

    -- ---- Texte ----
    local vTextCard = luaCard(vScroll, "edit", "Texte")
    local vTLab = fieldLabel(vTextCard, "Titre")
    local vTitle = luaEntry(vTextCard, "Ex : Pack AK-47 Dorée", L.tmax)
    vTitle:SetValue(P.title or "")
    local vDLab = fieldLabel(vTextCard, "Description", SUI.R(0.6))
    local vDescr = luaEntry(vTextCard, "Ce que verra le joueur dans la fiche produit...", L.dmax, SUI.R(4))
    vDescr:SetMultiline(true)
    vDescr:SetValue(P.descr or "")

    local function counters()
        vTLab.sCount = (utf8.len(vTitle:GetValue()) or 0) .. "/" .. L.tmax
        vDLab.sCount = (utf8.len(vDescr:GetValue()) or 0) .. "/" .. L.dmax
    end
    function vTitle:OnChange() self:SetError(false) counters() end
    function vDescr:OnChange() counters() end
    counters()

    -- ---- Boutique ----
    local vShopCard = luaCard(vScroll, "cart", "Boutique")
    fieldLabel(vShopCard, "Prix affiché")
    local vPrice = luaEntry(vShopCard, "Ex : 9,99 EUR", L.pmax)
    vPrice:SetValue(P.price or "")
    fieldLabel(vShopCard, "Lien du produit boutique", SUI.R(0.6))
    local vLink = luaEntry(vShopCard, "https://sunsetgames.fr/boutique/...", L.lmax)
    vLink:SetValue(P.link or "")
    function vLink:OnChange() self:SetError(false) end
    local vSNote = SunsetPromo.LuaText(vShopCard, "Le bouton Acheter de la fiche envoie le joueur sur ce lien (avec un avertissement site externe). Vide = bouton indisponible.", "s", C.Muted2)
    vSNote:DockMargin(0, SUI.R(0.45), 0, 0)

    -- ---- Pied ----
    local vFoot = pnl.vFoot
    local vRow1 = buttonRow(vFoot, SUI.R(2.1))
    local vCancel = vRow1:Add("SUI.Button")
    vCancel:SetStyle("ghost")
    vCancel:SetFontSize(0.78)
    vCancel:SetLabel("Annuler")
    function vCancel:DoClick() pnl:Close() end

    local vSave = vRow1:Add("SUI.Button")
    vSave:SetStyle("accent")
    vSave:SetFontSize(0.78)
    vSave:SetLabel(P.isNew and "Créer" or "Enregistrer")
    function vSave:DoClick()
        local sTitle = string.Trim(vTitle:GetValue())
        if sTitle == "" then
            vTitle:SetError(true)
            vTitle:RequestFocus()
            return
        end
        local sLink = string.Trim(vLink:GetValue())
        if sLink ~= "" and not string.find(string.lower(sLink), "^https?://") then
            vLink:SetError(true)
            vLink:RequestFocus()
            return
        end
        sendAction("save", util.TableToJSON({
            title = sTitle, descr = vDescr:GetValue(), price = vPrice:GetValue(), link = sLink,
        }))
    end

    if not P.isNew then
        local vRow2 = buttonRow(vFoot, SUI.R(2.1), SUI.R(0.4))
        local vDel = vRow2:Add("SUI.Button")
        vDel:SetStyle("danger")
        vDel:SetFontSize(0.78)
        -- Supprimer : premier clic arme, second confirme (3 s pour se raviser)
        SunsetPromo.LuaArmButton(vDel, "Supprimer l'entité", "Confirmer la suppression ?", function()
            sendAction("delete", "")
        end)
    end

    local vHint = SunsetPromo.LuaText(vFoot, "Les sliders bougent l'entité en direct.\nRien n'est sauvegardé tant que tu n'enregistres pas.", "s", C.Muted2, true)
    vHint:DockMargin(0, SUI.R(0.5), 0, 0)

    -- Echap / X / Annuler : on demande l'annulation au serveur, qui renvoie
    -- SunsetPromo_Close (comme le HTML). Filet : s'il ne repond pas (plus de
    -- session), on ferme quand meme au bout d'1,5 s.
    function pnl:Close()
        sendAction("cancel", "")
        timer.Create("SunsetPromo_LuaCloseFallback", 1.5, 1, function()
            if IsValid(self) and not self.bClosing then self:SlideOut() end
        end)
    end

    timer.Create("SunsetPromo_Live", 0.06, 0, function()
        if not IsValid(pnl) then timer.Remove("SunsetPromo_Live") return end
        if not liveDirty then return end
        liveDirty = false
        sendLive()
    end)

    function pnl:OnRemoved()
        timer.Remove("SunsetPromo_Live")
        timer.Remove("SunsetPromo_LuaCloseFallback")
        liveState = nil
        -- ferme autrement que par le serveur (Remove direct) -> on annule
        -- proprement cote serveur (no-op s'il n'y a plus de session)
        if not self.ClosedByServer then sendAction("cancel", "") end
        if SunsetPromo.Menu == self then SunsetPromo.Menu = nil end
    end
end

local function openMenu(tPayload)
    if IsValid(SunsetPromo.Menu) then SunsetPromo.Menu:Remove() end
    -- la liste (touche R) laisse la place au menu d'edition
    if IsValid(SunsetPromo.ListMenu) then SunsetPromo.ListMenu:Remove() end

    liveState = {
        scale = tPayload.scale,
        pitch = tPayload.pitch,
        yaw   = tPayload.yaw,
        roll  = tPayload.roll,
        hoff  = tPayload.hoff,
        side  = tPayload.side,
        fwd   = tPayload.fwd,
        titleh = tPayload.titleh,
        tside  = tPayload.tside,
        titleyaw = tPayload.titleyaw,
        titlesize = tPayload.titlesize,
    }
    liveDirty = false

    -- Client 32 bits (SunsetUI) : le DHTML épuise la mémoire -> crash.
    -- Même menu en Lua (VGUI), même session serveur.
    if SunsetUI and SunsetUI.UseLua() then
        openMenuLua(tPayload)
        return
    end

    local json = string.gsub(util.TableToJSON(tPayload), "</", "<\\/")

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(PANEL_W, ScrH())
    pnl:SetPos(ScrW() - PANEL_W, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetPromo.Menu = pnl

    -- Slider bouge -> on note, le timer envoie au plus toutes les 60 ms.
    pnl:AddFunction("gmod", "live", function(key, value)
        key = tostring(key)
        value = tonumber(value)
        if not liveState or liveState[key] == nil or not value then return end
        liveState[key] = value
        liveDirty = true
    end)

    pnl:AddFunction("gmod", "model", function(sModel)
        sendAction("model", tostring(sModel or ""))
    end)

    pnl:AddFunction("gmod", "action", function(sName, sArg)
        sName = tostring(sName)
        if sName == "save" or sName == "cancel" or sName == "delete" then
            sendAction(sName, tostring(sArg or ""))
        end
    end)

    timer.Create("SunsetPromo_Live", 0.06, 0, function()
        if not IsValid(pnl) then timer.Remove("SunsetPromo_Live") return end
        if not liveDirty then return end
        liveDirty = false
        sendLive()
    end)

    pnl.OnRemove = function(self)
        timer.Remove("SunsetPromo_Live")
        liveState = nil
        -- ferme autrement que par le serveur (Remove direct) -> on annule
        -- proprement cote serveur (no-op s'il n'y a plus de session)
        if not self.ClosedByServer then sendAction("cancel", "") end
        if SunsetPromo.Menu == self then SunsetPromo.Menu = nil end
    end
end

-- =====================================================================
--  Reseau
-- =====================================================================

net.Receive("SunsetPromo_Edit", function()
    local isNew = net.ReadBool()
    local model = net.ReadString()
    local scale = net.ReadFloat()
    local p     = net.ReadFloat()
    local y     = net.ReadFloat()
    local r     = net.ReadFloat()
    local title = net.ReadString()
    local descr = net.ReadString()
    local th    = net.ReadFloat()
    local price = net.ReadString()
    local link  = net.ReadString()
    local tyaw  = net.ReadFloat()
    local tsize = net.ReadFloat()

    openMenu({
        isNew = isNew,
        model = model,
        scale = math.Round(math.Clamp(scale, C.MinScale, C.MaxScale) * 100),
        pitch = math.Round(math.Clamp(p, -90, 90)),
        yaw   = math.Round(y % 360),
        roll  = math.Round(math.Clamp(r, -180, 180)),
        hoff  = 0,
        side  = 0,
        fwd   = 0,
        titleh = math.Round(math.Clamp(th, C.MinTitleH, C.MaxTitleH)),
        tside = 0, -- decalage relatif a la vue : repart de 0 a chaque session
        titleyaw = math.Round(tyaw % 360),
        titlesize = math.Round(math.Clamp(tsize, C.MinTitleSize, C.MaxTitleSize)),
        title = title,
        descr = descr,
        price = price,
        link  = link,
        lim = {
            smin = math.Round(C.MinScale * 100),
            smax = math.Round(C.MaxScale * 100),
            hmin = C.MinHeight,
            hmax = C.MaxHeight,
            shift = C.MaxShift,
            thmin = C.MinTitleH,
            thmax = C.MaxTitleH,
            tsmin = C.MinTitleSize,
            tsmax = C.MaxTitleSize,
            tmax = C.TitleMax,
            dmax = C.DescMax,
            pmax = C.PriceMax,
            lmax = C.LinkMax,
        },
    })
end)

net.Receive("SunsetPromo_Close", function()
    closePanel(true)
end)

