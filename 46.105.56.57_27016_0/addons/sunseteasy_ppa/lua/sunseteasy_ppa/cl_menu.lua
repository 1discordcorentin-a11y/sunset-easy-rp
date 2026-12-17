-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/sunseteasy_ppa/cl_menu.lua
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Client : menu du PNJ en DHTML (theme Sunset F4, comme le marketplace)

    Chaque permis est dessine comme un document officiel : fond guilloche,
    sceau holographique, icone (imgur, C.Permis[..].Icone), champs a remplir, et un tampon
    "DELIVRE" quand le joueur l'a deja. Les donnees sont injectees a
    l'ouverture (__DATA__), le JS rappelle Lua par gmod.Choisir / gmod.Close.

    Clients 32 bits (ou "sunset_ui_lua 1") : meme menu en Lua pur avec le kit
    SunsetUI (section "Version Lua" plus bas), choisi par SunsetPPA:OuvrirMenu.
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config

local tSons = {
    click = "garrysmod/ui_click.wav",
    hover = "garrysmod/ui_hover.wav",
}

local sHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
  --stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
  --card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
  --acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#win{position:relative;z-index:1;width:64rem;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards;padding:1.6rem 1.8rem 1.4rem}
@keyframes popIn{0%{opacity:0;transform:scale(.94)}100%{opacity:1;transform:scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-16rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-18rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:scale(.95)}}

/* ---------- En-tete ---------- */
#head{position:relative;z-index:2;display:flex;align-items:center;gap:1.2rem;padding-bottom:1.2rem;border-bottom:1px solid var(--stroke)}
#logo{height:3.6rem;width:11rem;object-fit:cover;flex-shrink:0}
#logo.off{display:none}
#htxt b{display:block;font-size:1.45rem;font-weight:800;letter-spacing:.02em}
#htxt span{display:block;font-size:.78rem;color:var(--muted);font-weight:600;margin-top:.15rem}
#close{margin-left:auto;width:2.6rem;height:2.6rem;border-radius:.7rem;display:flex;align-items:center;justify-content:center;background:var(--card);border:1px solid var(--stroke);color:var(--muted);transition:all .15s ease}
#close:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#close svg{width:1rem;height:1rem}

/* ---------- Stand occupe ---------- */
#busy{position:relative;z-index:2;display:none;align-items:center;gap:.7rem;margin-top:1rem;padding:.7rem 1rem;border-radius:.8rem;background:rgba(255,93,108,.08);border:1px solid rgba(255,93,108,.25);font-size:.82rem;font-weight:700;color:#ffc9ce}
#busy.show{display:flex}
#busy i{width:.6rem;height:.6rem;border-radius:50%;background:var(--red);box-shadow:0 0 0 0 rgba(255,93,108,.6);animation:ping 1.4s infinite}
@keyframes ping{70%{box-shadow:0 0 0 .6rem rgba(255,93,108,0)}100%{box-shadow:0 0 0 0 rgba(255,93,108,0)}}
#busy b{color:#fff}

/* ---------- Permis (documents) ---------- */
#docs{position:relative;z-index:2;display:grid;grid-template-columns:1fr 1fr;gap:1.3rem;margin-top:1.2rem}
.doc{position:relative;overflow:hidden;border-radius:1.1rem;border:1px solid var(--stroke);padding:1.2rem 1.3rem 1.2rem;min-height:21rem;display:flex;flex-direction:column;
  background:
    repeating-radial-gradient(circle at 88% 18%,rgba(255,255,255,.028) 0 .08rem,transparent .08rem .5rem),
    repeating-linear-gradient(115deg,rgba(255,177,85,.022) 0 .06rem,transparent .06rem .9rem),
    linear-gradient(155deg,rgba(255,255,255,.06),rgba(255,255,255,.015) 60%);
  transition:transform .2s ease,box-shadow .2s ease,border-color .2s ease}
.doc:hover{transform:translateY(-.25rem);border-color:var(--stroke2);box-shadow:0 1rem 2.4rem rgba(0,0,0,.45)}
.kick{display:flex;align-items:center;justify-content:space-between;font-size:.6rem;font-weight:800;letter-spacing:.22em;text-transform:uppercase;color:var(--muted2)}
.seal{width:3.4rem;height:3.4rem;border-radius:50%;flex-shrink:0;position:absolute;right:1.2rem;top:2.2rem;
  background:conic-gradient(from 0deg,#ffb155,#ff4d6d,#7a5cff,#2ee6a8,#ffc24b,#ffb155);opacity:.55;
  -webkit-mask:radial-gradient(circle,transparent 38%,#000 40%,#000 62%,transparent 64%,transparent 70%,#000 72%);
  animation:spin 14s linear infinite}
.doc:hover .seal{opacity:.9;animation-duration:3s}
@keyframes spin{to{transform:rotate(360deg)}}
.cls{margin-top:1.1rem;font-size:.72rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted)}
.name{font-size:2.4rem;line-height:1.05;font-weight:800;text-transform:uppercase;letter-spacing:.02em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;margin-top:.1rem}
.desc{font-size:.82rem;color:var(--muted);font-weight:600;margin-top:.35rem;max-width:15rem;min-height:2.3rem}
.ico{position:absolute;right:1.6rem;top:5.8rem;width:6.8rem;height:6.8rem;object-fit:contain;filter:drop-shadow(0 .7rem 1.3rem rgba(0,0,0,.45));transition:transform .3s ease}
.ico.off{display:none}
.doc:hover .ico{transform:translateY(-.3rem) rotate(-4deg)}
.fields{display:grid;grid-template-columns:1fr 1.35fr 1fr;gap:.9rem;margin-top:auto;padding-top:1.1rem}
.fld label{display:block;font-size:.58rem;font-weight:800;letter-spacing:.18em;text-transform:uppercase;color:var(--muted2)}
.fld b{display:block;font-size:1rem;font-weight:800;margin-top:.25rem;padding-bottom:.35rem;border-bottom:1px dashed rgba(255,255,255,.18);white-space:nowrap}
.fld b small{font-size:.7rem;color:var(--muted);font-weight:700}
.act{display:flex;align-items:center;gap:1rem;margin-top:1.2rem}
.price{font-size:1.55rem;font-weight:800;color:var(--gold);white-space:nowrap}
.go{margin-left:auto;display:flex;align-items:center;gap:.55rem;padding:.8rem 1.35rem;border-radius:.7rem;font-weight:800;font-size:.8rem;letter-spacing:.07em;text-transform:uppercase;background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.32);transition:all .15s ease}
.go:hover{filter:brightness(1.08);transform:translateY(-.1rem)}
.go svg{width:1rem;height:1rem}
.go.off{background:var(--card2);color:var(--muted2);box-shadow:none;cursor:default;border:1px solid var(--stroke)}
.go.off:hover{filter:none;transform:none}
.valid{margin-left:auto;font-size:.76rem;font-weight:700;color:var(--muted)}

/* tampon DELIVRE */
.stamp{display:none;position:absolute;left:50%;top:44%;transform:translate(-50%,-50%) rotate(-14deg);padding:.45rem 1.3rem;border:.28rem double rgba(46,230,168,.85);border-radius:.6rem;color:rgba(46,230,168,.9);font-size:2.1rem;font-weight:800;letter-spacing:.3em;text-transform:uppercase;text-align:center;line-height:1.1;
  -webkit-mask-image:repeating-linear-gradient(30deg,#000 0 .5rem,rgba(0,0,0,.72) .5rem .6rem,#000 .6rem 1.1rem)}
.stamp small{display:block;font-size:.6rem;letter-spacing:.2em;margin-top:.15rem}
.doc.got .stamp{display:block;animation:thump .45s cubic-bezier(.3,1.6,.5,1)}
@keyframes thump{0%{opacity:0;transform:translate(-50%,-50%) rotate(-14deg) scale(1.6)}100%{opacity:1;transform:translate(-50%,-50%) rotate(-14deg) scale(1)}}
.doc.got .ico,.doc.got .fields,.doc.got .name{opacity:.45}

#foot{position:relative;z-index:2;display:flex;align-items:center;gap:1.4rem;margin-top:1.3rem;padding-top:1rem;border-top:1px solid var(--stroke);font-size:.74rem;color:var(--muted2);font-weight:700}
#foot span{display:flex;align-items:center;gap:.45rem}
#foot svg{width:.95rem;height:.95rem;color:var(--acc2)}
</style>
</head>
<body>
<div id="dim" onclick="closeMenu()"></div>
<div id="win">
  <div id="head">
    <img id="logo" src="__LOGO__" onerror="this.className='off'">
    <div id="htxt"><b>Permis de port d'arme</b><span>Examen pratique au stand de tir &middot; un seul candidat à la fois</span></div>
    <button id="close" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button>
  </div>
  <div id="busy"><i></i><span><b id="busyName"></b> passe son examen en ce moment, reviens dans un instant.</span></div>
  <div id="docs"></div>
  <div id="foot">
    <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4"/><path d="M12 1v4M12 19v4M1 12h4M19 12h4"/></svg>Tir raté ou cible trop lente = 1 erreur</span>
    <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3l9 16H3z"/><path d="M12 10v4M12 17h.01"/></svg>__ERR__ erreurs : examen annulé, non remboursé</span>
    <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>Valable jusqu'à ta déconnexion</span>
  </div>
</div>
<script>
var DATA=__DATA__;
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function sec(n){return String(Math.round(n*10)/10).replace('.',',');}

var CLASSES=['I','II','III','IV'];

function docHTML(p,i){
  var got=p.obtenu, btn;
  if(got){btn='<span class="valid">Valable jusqu\'à ta déconnexion</span>';}
  else if(DATA.occupant){btn='<button class="go off">Stand occupé</button>';}
  else if(!p.assez){btn='<button class="go off">Fonds insuffisants</button>';}
  else{btn='<button class="go" onclick="choisir(\''+esc(p.id)+'\')">Passer l\'examen<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M5 12h14M13 6l6 6-6 6"/></svg></button>';}
  return '<div class="doc'+(got?' got':'')+'" onmouseenter="snd(\'hover\')">'+
    '<div class="kick"><span>Préfecture de Sunset EasyRP</span><span>N&deg; PPA-'+(i+1)+'</span></div>'+
    '<div class="seal"></div>'+
    '<div class="cls">Permis de classe '+(CLASSES[i]||(i+1))+'</div>'+
    '<div class="name">'+esc(p.court)+'</div>'+
    '<div class="desc">'+esc(p.desc)+'</div>'+
    (p.icone?'<img class="ico" src="'+esc(p.icone)+'" onerror="this.className=\'ico off\'">':'')+
    '<div class="fields">'+
      '<div class="fld"><label>Cibles</label><b>'+p.cibles+'</b></div>'+
      '<div class="fld"><label>Temps par cible</label><b>'+sec(p.delai)+' <small>s</small></b></div>'+
      '<div class="fld"><label>Erreurs</label><b>'+p.erreurs+' <small>max</small></b></div>'+
    '</div>'+
    '<div class="act"><div class="price">'+esc(p.prix)+'</div>'+btn+'</div>'+
    '<div class="stamp">Délivré<small>'+esc(DATA.joueur)+'</small></div>'+
  '</div>';
}

function render(){
  var h='';
  for(var i=0;i<DATA.permis.length;i++)h+=docHTML(DATA.permis[i],i);
  document.getElementById('docs').innerHTML=h;
  if(DATA.occupant){document.getElementById('busyName').textContent=DATA.occupant;document.getElementById('busy').classList.add('show');}
}
function choisir(id){snd();try{gmod.Choisir(id);}catch(e){}closeMenu(true);}
function closeMenu(silent){
  if(document.body.classList.contains('closing'))return;
  if(!silent)snd();
  document.body.classList.add('closing');
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}
document.addEventListener('keydown',function(e){if(e.keyCode===27)closeMenu();});
window.PPAClose=function(){document.body.classList.add('closing');};
render();
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Donnees du menu (table) : lues telles quelles par la version Lua (32 bits)
local function DonneesTable(sOccupant)
    local ply = LocalPlayer()
    local t = { permis = {}, occupant = sOccupant or "", joueur = IsValid(ply) and ply:Nick() or "" }
    for _, sId in ipairs(C.Ordre) do
        local tP = C.Permis[sId]
        t.permis[#t.permis + 1] = {
            id = sId,
            court = string.Trim((string.gsub(tP.Nom, "^PPA", ""))),
            desc = tP.Description,
            prix = SunsetPPA:Argent(tP.Prix),
            cibles = tP.Cibles,
            delai = tP.Delai,
            erreurs = C.ErreursMax,
            icone = string.gsub(tostring(tP.Icone or ""), "[\"<>']", ""),
            obtenu = IsValid(ply) and ply:GetNWBool("SunsetPPA:" .. sId, false) or false,
            assez = not (IsValid(ply) and ply.canAfford) or ply:canAfford(tP.Prix),
        }
    end
    return t
end

-- Donnees du menu en JSON (injectees dans la page HTML a l'ouverture)
local function Donnees(sOccupant)
    -- "<" echappe : un pseudo ne peut pas fermer la balise <script>
    return (string.gsub(util.TableToJSON(DonneesTable(sOccupant)), "<", "\\u003c"))
end

-- =====================================================================
--  Version Lua (clients 32 bits, kit SunsetUI) : meme menu sans DHTML
--  Le rem de cette page vaut min(vh/52, vw/82) : identique au kit (K = 1).
--  Memes donnees (DonneesTable), meme demande (net "SunsetPPA:Demande").
--  Simplifie : pas de motifs guilloches ni de halos radiaux, tampon droit
--  (sans rotation ni texture d'encre), nom en accent uni (pas de texte degrade).
-- =====================================================================

local SUI, tCol -- kit et palette, resolus a l'ouverture (C = config PPA)

-- Couleurs propres au menu (pre-melangees sur la fenetre)
local cOccFond    = Color(37, 28, 52)        -- stand occupe : rgba(255,93,108,.08)
local cOccLigne   = Color(77, 40, 62)        -- rgba(255,93,108,.25)
local cOccTexte   = Color(255, 201, 206)     -- #ffc9ce
local cDocHaut    = Color(29, 32, 53)        -- document : rgba(255,255,255,.06)
local cDocBas     = Color(19, 22, 43)        -- -> rgba(255,255,255,.015)
local cDocLigne   = Color(34, 37, 57)        -- --stroke
local cDocLigneH  = Color(53, 56, 74)        -- --stroke2 (survol)
local cPointille  = Color(255, 255, 255)     -- border-bottom dashed rgba(255,255,255,.18)

-- Degrade conique du sceau holographique
local tHolo = {
    Color(255, 177, 85), Color(255, 77, 109), Color(122, 92, 255),
    Color(46, 230, 168), Color(255, 194, 75), Color(255, 177, 85),
}

-- Polices (peu de combinaisons, partagees avec le reste du kit)
local tPolicesLua = {
    titre  = { "Bold", 1.45 },      -- titre de la fenetre
    nom    = { "Bold", 2.4 },       -- LEGER / LOURD
    prix   = { "Bold", 1.55 },      -- prix, tampon
    champ  = { "Bold", 1 },         -- valeurs des champs
    btn    = { "Bold", 0.8 },       -- bouton, bandeau "stand occupe"
    petitb = { "Bold", 0.72 },      -- classe, pied de page, petites unites
    mini   = { "Bold", 0.6 },       -- en-tete du document, etiquettes
    texte  = { "SemiBold", 0.8 },   -- sous-titre, description
}
local tPolicesCache = {}

local function P(sCle)
    local sPolice = tPolicesCache[sCle]
    if sPolice then return sPolice end
    local t = tPolicesLua[sCle] or tPolicesLua.texte
    sPolice = SUI.Font(t[1], t[2])
    tPolicesCache[sCle] = sPolice
    return sPolice
end

hook.Add("OnScreenSizeChanged", "SunsetPPA:PolicesLua", function()
    tPolicesCache = {}
end)

-- sec() du JS : une decimale, virgule ("2,5" ; "3")
local function Sec(n)
    return (string.gsub(tostring(math.Round((tonumber(n) or 0) * 10) / 10), "%.", ","))
end

local CLASSES = { "I", "II", "III", "IV" }

-- Icone d'un permis : d'abord le fichier livre par l'addon (meme image que la
-- carte, cl_carte.lua), sinon l'image configuree (C.Permis[..].Icone)
local tIconesLua = {}
local function IconePermis(sId, sURL, fnPret)
    if tIconesLua[sId] == nil then
        local m = Material("sunseteasy_ppa/nom_" .. sId .. ".png", "smooth mips")
        tIconesLua[sId] = (m and not m:IsError()) and m or false
    end
    if tIconesLua[sId] then return tIconesLua[sId] end
    if isstring(sURL) and sURL ~= "" then return SUI.WebMaterial(sURL, fnPret) end
end

-- ---------------------------------------------------------------------------
-- Sceau holographique (.seal) : deux anneaux du degrade conique qui tournent
-- (14 s par tour, 3 s au survol). Anneaux du masque CSS : 40-62 % et 72-100 %.
-- Sommets pre-alloues par sceau : rien n'est cree a chaque image.
-- ---------------------------------------------------------------------------
local SCEAU_N = 24
local tAnneaux = { { 0.40, 0.62 }, { 0.72, 1.00 } }
local tSceauCouleurs
local tCos, tSin = {}, {}

local function SceauCouleurs()
    if tSceauCouleurs then return tSceauCouleurs end
    tSceauCouleurs = {}
    local cTmp = Color(0, 0, 0)
    for i = 1, SCEAU_N do
        local f = (i - 0.5) / SCEAU_N * (#tHolo - 1)
        local k = math.floor(f)
        SUI.LerpColor(f - k, tHolo[k + 1], tHolo[k + 2], cTmp)
        tSceauCouleurs[i] = Color(math.Round(cTmp.r), math.Round(cTmp.g), math.Round(cTmp.b))
    end
    return tSceauCouleurs
end

local function NouveauSceau()
    local t = { fAngle = math.Rand(0, math.pi * 2), tPolys = {} }
    for i = 1, SCEAU_N * #tAnneaux do
        t.tPolys[i] = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
    end
    return t
end

local function DessinerSceau(tS, cx, cy, r, fVitesse, iAlpha)
    tS.fAngle = (tS.fAngle + FrameTime() * fVitesse) % (math.pi * 2)
    for i = 0, SCEAU_N do
        local a = tS.fAngle + i / SCEAU_N * math.pi * 2
        tCos[i], tSin[i] = math.cos(a), math.sin(a)
    end
    local tCouleurs = SceauCouleurs()
    draw.NoTexture()
    for iA, tR in ipairs(tAnneaux) do
        local rIn, rOut = r * tR[1], r * tR[2]
        for i = 1, SCEAU_N do
            -- meme ordre de sommets que le Sceau de cl_carte.lua (sens horaire)
            local tP = tS.tPolys[(iA - 1) * SCEAU_N + i]
            local c0, s0, c1, s1 = tCos[i - 1], tSin[i - 1], tCos[i], tSin[i]
            tP[1].x, tP[1].y = cx + c0 * rOut, cy + s0 * rOut
            tP[2].x, tP[2].y = cx + c1 * rOut, cy + s1 * rOut
            tP[3].x, tP[3].y = cx + c1 * rIn, cy + s1 * rIn
            tP[4].x, tP[4].y = cx + c0 * rIn, cy + s0 * rIn
            local c = tCouleurs[i]
            surface.SetDrawColor(c.r, c.g, c.b, iAlpha)
            surface.DrawPoly(tP)
        end
    end
end

-- Bouton d'examen (.go) : degrade + fleche ; .go.off : grise, inactif
local function BoutonExamen(vParent, sLabel, bActif, iH)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor(bActif and "hand" or "arrow")
    v.fHover = 0
    sLabel = SUI.Upper(sLabel)
    local tw = SUI.TextSize(sLabel, P("btn"))
    local iI, iEsp = SUI.R(1), SUI.R(0.55)
    v:SetSize(SUI.R(1.35) * 2 + tw + (bActif and (iEsp + iI) or 0), iH)

    function v:Paint(w, h)
        local r = SUI.R(0.7)
        if not bActif then
            SUI.BoxStroke(r, 0, 0, w, h, tCol.Card2O, tCol.StrokeO)
            draw.SimpleText(sLabel, P("btn"), w / 2, h / 2, tCol.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
        SUI.Accent(r, 0, 0, w, h)
        if self.fHover > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(tCol.White, 22 * self.fHover)) end
        local x = SUI.R(1.35)
        draw.SimpleText(sLabel, P("btn"), x, h / 2, tCol.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        SUI.DrawIcon("arrowr", x + tw + iEsp, (h - iI) / 2, iI, tCol.White)
        return true
    end
    function v:OnDepressed()
        if bActif then SUI.Sound("click") end
    end
    return v
end

-- Un permis dessine comme un document officiel (.doc)
local function CartePermis(vParent, tD, p, i, fnChoisir)
    local v = vParent:Add("DPanel")
    v.fHover = 0
    v.cTmpLigne = Color(0, 0, 0)
    v.tSceau = NouveauSceau()
    v.fApparition = RealTime()
    v.mIcone = IconePermis(p.id, p.icone, function(m) if IsValid(v) then v.mIcone = m end end)

    local bObtenu = p.obtenu == true
    local iA = bObtenu and 115 or 255   -- .doc.got : nom, icone et champs a 45 %
    local sKickG = SUI.Upper("Préfecture de Sunset EasyRP")
    local sKickD = "N° PPA-" .. i
    local sClasse = SUI.Upper("Permis de classe " .. (CLASSES[i] or tostring(i)))
    local sNom = SUI.Upper(p.court or "")
    local sPrix = tostring(p.prix or "")
    local sValable = "Valable jusqu'à ta déconnexion"
    local tDesc = SUI.Wrap(tostring(p.desc or ""), P("texte"), SUI.R(15), 3)
    local tChamps = {
        { SUI.Upper("Cibles"), tostring(p.cibles or 0) },
        { SUI.Upper("Temps par cible"), Sec(p.delai), " s" },
        { SUI.Upper("Erreurs"), tostring(p.erreurs or 0), " max" },
    }

    local iPadH, iPadX = SUI.R(1.2), SUI.R(1.3)
    local iLift = SUI.R(0.25)
    local iBtnH = draw.GetFontHeight(P("btn")) + SUI.R(0.8) * 2
    local iChampsH = draw.GetFontHeight(P("mini")) + SUI.R(0.25) + draw.GetFontHeight(P("champ")) + SUI.R(0.35) + 1

    -- Tampon "DELIVRE" : lettres espacees (letter-spacing), mesurees une fois
    local sTampon, sJoueur = SUI.Upper("Délivré"), SUI.Upper(tD.joueur or "")
    local tLettres, iTamponTW = {}, 0
    local iEspL = SUI.R(0.45)
    for _, iCode in utf8.codes(sTampon) do
        local sL = utf8.char(iCode)
        tLettres[#tLettres + 1] = { s = sL, x = iTamponTW }
        iTamponTW = iTamponTW + SUI.TextSize(sL, P("prix")) + iEspL
    end
    iTamponTW = iTamponTW - iEspL
    local iTamponW = math.max(iTamponTW, SUI.TextSize(sJoueur, P("mini"))) + SUI.R(1.3) * 2
    local iTamponH = SUI.R(0.45) * 2 + draw.GetFontHeight(P("prix")) + SUI.R(0.15) + draw.GetFontHeight(P("mini"))

    -- Bouton : deja obtenu -> texte "Valable..." ; stand occupe / fonds insuffisants -> inactif
    local vBouton
    if not bObtenu then
        local sLabel, bActif = "Passer l'examen", true
        if tD.occupant ~= "" then
            sLabel, bActif = "Stand occupé", false
        elseif not p.assez then
            sLabel, bActif = "Fonds insuffisants", false
        end
        vBouton = BoutonExamen(v, sLabel, bActif, iBtnH)
        if bActif then
            local sId = p.id
            function vBouton:DoClick() fnChoisir(sId) end
        end
    end

    -- Hauteur voulue (sans la marge de levee), min-height 21rem du CSS
    function v:Hauteur()
        local iH = iPadH + draw.GetFontHeight(P("mini")) + SUI.R(1.1) + draw.GetFontHeight(P("petitb")) + SUI.R(0.1)
            + draw.GetFontHeight(P("nom")) + SUI.R(0.35) + math.max(SUI.R(2.3), #tDesc * draw.GetFontHeight(P("texte")))
            + SUI.R(1.1) + iChampsH + SUI.R(1.2) + iBtnH + iPadH
        return math.max(SUI.R(21), iH)
    end

    function v:PerformLayout(w, h)
        if IsValid(vBouton) then
            vBouton:SetPos(w - iPadX - vBouton:GetWide(), (self.iY0 or iLift) + (h - iLift) - iPadH - iBtnH)
        end
    end

    function v:Paint(w, h)
        -- survol (le bouton enfant compte), son "hover" a l'entree comme le HTML
        local bDedans = self:IsHovered() or self:IsChildHovered()
        if bDedans and not self.bDedans then SUI.Sound("hover") end
        self.bDedans = bDedans
        self.fHover = SUI.Approach(self.fHover, bDedans and 1 or 0, 10)
        local f = self.fHover

        -- le document monte au survol (le bouton suit via PerformLayout)
        local y0 = math.Round(iLift * (1 - f))
        if y0 ~= self.iY0 then
            self.iY0 = y0
            self:InvalidateLayout()
        end
        local hh = h - iLift
        local r = SUI.R(1.1)

        draw.RoundedBox(r, 0, y0, w, hh, SUI.LerpColor(f, cDocLigne, cDocLigneH, self.cTmpLigne))
        SUI.GradientV(r - 1, 1, y0 + 1, w - 2, hh - 2, cDocHaut, cDocBas)

        -- en-tete du document
        local x, y = iPadX, y0 + iPadH
        draw.SimpleText(sKickG, P("mini"), x, y, tCol.Muted2)
        draw.SimpleText(sKickD, P("mini"), w - iPadX, y, tCol.Muted2, TEXT_ALIGN_RIGHT)

        local iR = SUI.R(1.7)
        DessinerSceau(self.tSceau, w - SUI.R(1.2) - iR, y0 + SUI.R(2.2) + iR, iR, Lerp(f, 0.449, 2.094), math.Round(Lerp(f, 140, 230)))

        -- icone du permis (object-fit contain), penchee et levee au survol
        local m = self.mIcone
        if m then
            local iS = SUI.R(6.8)
            local tw, th = m:Width(), m:Height()
            if tw > 0 and th > 0 then
                local fK = math.min(iS / tw, iS / th)
                local dw, dh = tw * fK, th * fK
                local cx = w - SUI.R(1.6) - iS / 2
                local cy = y0 + SUI.R(5.8) + iS / 2 - SUI.R(0.3) * f
                local fRot = 4 * f
                surface.SetMaterial(m)
                surface.SetDrawColor(0, 0, 0, bObtenu and 40 or 90)   -- drop-shadow simplifiee
                surface.DrawTexturedRectRotated(cx, cy + SUI.R(0.6), dw, dh, fRot)
                surface.SetDrawColor(255, 255, 255, iA)
                surface.DrawTexturedRectRotated(cx, cy, dw, dh, fRot)
            end
        end

        -- classe, nom (degrade du CSS -> accent uni), description
        y = y + draw.GetFontHeight(P("mini")) + SUI.R(1.1)
        draw.SimpleText(sClasse, P("petitb"), x, y, tCol.Muted)
        y = y + draw.GetFontHeight(P("petitb")) + SUI.R(0.1)
        draw.SimpleText(sNom, P("nom"), x, y, SUI.Alpha(tCol.Acc2, iA))
        y = y + draw.GetFontHeight(P("nom")) + SUI.R(0.35)
        local iLH = draw.GetFontHeight(P("texte"))
        for k, s in ipairs(tDesc) do
            draw.SimpleText(s, P("texte"), x, y + (k - 1) * iLH, tCol.Muted)
        end

        -- champs Cibles / Temps par cible / Erreurs (colonnes 1fr 1.35fr 1fr)
        local yAct = y0 + hh - iPadH - iBtnH
        local yCh = yAct - SUI.R(1.2) - iChampsH
        local iGap = SUI.R(0.9)
        local fUnite = (w - iPadX * 2 - iGap * 2) / 3.35
        local iDash, iEsp = math.max(2, SUI.S(4)), math.max(2, SUI.S(3))
        local cx = x
        for k, t in ipairs(tChamps) do
            local cw = math.floor(fUnite * (k == 2 and 1.35 or 1))
            draw.SimpleText(t[1], P("mini"), cx, yCh, SUI.Alpha(tCol.Muted2, iA))
            local yv = yCh + draw.GetFontHeight(P("mini")) + SUI.R(0.25)
            local vw = draw.SimpleText(t[2], P("champ"), cx, yv, SUI.Alpha(tCol.Txt, iA))
            if t[3] then
                draw.SimpleText(t[3], P("petitb"), cx + vw, yv + draw.GetFontHeight(P("champ")) - SUI.R(0.12), SUI.Alpha(tCol.Muted, iA), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
            local yl = yv + draw.GetFontHeight(P("champ")) + SUI.R(0.35)
            surface.SetDrawColor(cPointille.r, cPointille.g, cPointille.b, bObtenu and 21 or 46)
            for dx = 0, cw - 1, iDash + iEsp do
                surface.DrawRect(cx + dx, yl, math.min(iDash, cw - dx), 1)
            end
            cx = cx + cw + iGap
        end

        -- prix + bouton (ou "Valable..." si deja obtenu)
        draw.SimpleText(sPrix, P("prix"), x, yAct + iBtnH / 2, tCol.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if bObtenu then
            draw.SimpleText(sValable, P("petitb"), w - iPadX, yAct + iBtnH / 2, tCol.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            -- tampon "DELIVRE" (droit, bordure double), apparait en fondu
            local fA = math.Clamp((RealTime() - self.fApparition) / 0.45, 0, 1)
            local bx = math.Round((w - iTamponW) / 2)
            local by = math.Round(y0 + hh * 0.44 - iTamponH / 2)
            local iT = math.max(1, math.Round(SUI.R(0.28) / 3))
            local cVert = SUI.Alpha(tCol.Green, 217 * fA)
            SUI.Outline(SUI.R(0.6), bx, by, iTamponW, iTamponH, cVert, iT)
            SUI.Outline(math.max(SUI.R(0.6) - iT * 2, 0), bx + iT * 2, by + iT * 2, iTamponW - iT * 4, iTamponH - iT * 4, cVert, iT)
            local cTexte = SUI.Alpha(tCol.Green, 230 * fA)
            local tx = bx + math.Round((iTamponW - iTamponTW) / 2)
            local ty = by + SUI.R(0.45)
            for _, tL in ipairs(tLettres) do
                draw.SimpleText(tL.s, P("prix"), tx + tL.x, ty, cTexte)
            end
            draw.SimpleText(sJoueur, P("mini"), bx + iTamponW / 2, ty + draw.GetFontHeight(P("prix")) + SUI.R(0.15), cTexte, TEXT_ALIGN_CENTER)
        end
    end
    return v
end

function SunsetPPA:OuvrirMenuLua(eNpc, sOccupant)
    SUI = SunsetUI
    tCol = SUI and SUI.Col
    if not SUI then return end
    if IsValid(self.vMenuLua) then self.vMenuLua:Remove() end

    local tD = DonneesTable(sOccupant)
    local bOccupe = tD.occupant ~= ""

    -- gmod.Choisir du HTML, puis fermeture silencieuse
    local function Choisir(sPermis)
        if C.Permis[sPermis] and IsValid(eNpc) then
            net.Start("SunsetPPA:Demande")
                net.WriteEntity(eNpc)
                net.WriteString(sPermis)
            net.SendToServer()
        end
        SunsetPPA:FermerMenu()
    end

    -- Clic sur le fond = fermer (le #dim du HTML), avec le son du clic
    local vMenu, vWin = SUI.CreateMenu({ w = 64, h = 40 })
    vMenu.bSUI = true
    self.vMenuLua = vMenu
    function vMenu:OnMousePressed(iCode)
        if iCode ~= MOUSE_LEFT then return end
        SUI.Sound("click")
        self:Close()
    end
    function vMenu:OnClose()
        if SunsetPPA.vMenuLua == self then SunsetPPA.vMenuLua = nil end
    end
    function vMenu:OnRemoved()
        if SunsetPPA.vMenuLua == self then SunsetPPA.vMenuLua = nil end
    end

    local iPadT, iPadX, iPadB = SUI.R(1.6), SUI.R(1.8), SUI.R(1.4)
    local iLift = SUI.R(0.25)
    vWin:DockPadding(iPadX, iPadT, iPadX, iPadB)

    -- ----- En-tete : logo, titre, croix -----
    local iLogoH = SUI.R(3.6)
    local vTete = vWin:Add("DPanel")
    vTete:Dock(TOP)
    vTete:SetTall(iLogoH + SUI.R(1.2))
    local vLogo = vTete:Add("SUI.Image")
    vLogo:SetURL(tostring(C.LogoURL or ""), "cover")
    vLogo:SetPos(0, 0)
    vLogo:SetSize(SUI.R(11), iLogoH)
    local vFermer = vTete:Add("SUI.Button")
    vFermer:SetStyle("close")
    vFermer:SetIcon("x")
    vFermer:SetSize(SUI.R(2.6), SUI.R(2.6))
    function vFermer:DoClick() SunsetPPA:FermerMenu() end
    function vTete:PerformLayout(w, h)
        vFermer:SetPos(w - vFermer:GetWide(), math.floor((iLogoH - vFermer:GetTall()) / 2))
    end
    local sTitre = "Permis de port d'arme"
    local sSousTitre = "Examen pratique au stand de tir · un seul candidat à la fois"
    function vTete:Paint(w, h)
        -- logo absent (erreur de chargement) : le texte prend sa place, comme le onerror du HTML
        local x = vLogo:HasImage() and (SUI.R(11) + SUI.R(1.2)) or 0
        local iMax = math.max(0, vFermer:GetX() - SUI.R(1.2) - x)
        draw.SimpleText(SUI.Ellipsis(sTitre, P("titre"), iMax), P("titre"), x, iLogoH / 2 + SUI.R(0.1), tCol.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sSousTitre, P("texte"), iMax), P("texte"), x, iLogoH / 2 + SUI.R(0.25), tCol.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(tCol.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end
    local iH = iPadT + vTete:GetTall()

    -- ----- Stand occupe (point rouge qui pulse) -----
    if bOccupe then
        local vOcc = vWin:Add("DPanel")
        vOcc:Dock(TOP)
        vOcc:SetTall(draw.GetFontHeight(P("btn")) + SUI.R(0.7) * 2)
        vOcc:DockMargin(0, SUI.R(1), 0, 0)
        local sNomOcc = tostring(tD.occupant)
        local sSuite = " passe son examen en ce moment, reviens dans un instant."
        function vOcc:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.8), 0, 0, w, h, cOccFond, cOccLigne)
            local iD = SUI.R(0.3)
            local cx, cy = SUI.R(1) + iD, math.floor(h / 2)
            -- onde qui s'elargit et s'efface (animation "ping" du CSS, 1,4 s)
            local fT = (RealTime() % 1.4) / 1.4
            if fT < 0.7 then
                local fP = fT / 0.7
                local iOnde = math.Round(iD + SUI.R(0.6) * fP)
                draw.RoundedBox(iOnde, cx - iOnde, cy - iOnde, iOnde * 2, iOnde * 2, SUI.Alpha(tCol.Red, 153 * (1 - fP)))
            end
            draw.RoundedBox(iD, cx - iD, cy - iD, iD * 2, iD * 2, tCol.Red)
            local x = cx + iD + SUI.R(0.7)
            x = x + draw.SimpleText(sNomOcc, P("btn"), x, h / 2, tCol.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sSuite, P("btn"), x, h / 2, cOccTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        iH = iH + SUI.R(1) + vOcc:GetTall()
    end

    -- ----- Permis : grille de 2 colonnes -----
    local iGapDocs = SUI.R(1.3)
    local vDocs = SUI.Container(vWin)
    vDocs:Dock(TOP)
    vDocs:DockMargin(0, SUI.R(1.2) - iLift, 0, 0)   -- la marge de levee est dans la carte
    local tCartes = {}
    for i, p in ipairs(tD.permis) do
        tCartes[i] = CartePermis(vDocs, tD, p, i, Choisir)
    end
    local iDocH = 0
    for _, v in ipairs(tCartes) do iDocH = math.max(iDocH, v:Hauteur()) end
    iDocH = iDocH + iLift
    local iRangs = math.ceil(#tCartes / 2)
    vDocs:SetTall(math.max(0, iRangs * iDocH + (iRangs - 1) * iGapDocs))
    function vDocs:PerformLayout(w, h)
        local iCw = math.floor((w - iGapDocs) / 2)
        for i, v in ipairs(tCartes) do
            local iCol, iRang = (i - 1) % 2, math.floor((i - 1) / 2)
            v:SetPos(iCol * (iCw + iGapDocs), iRang * (iDocH + iGapDocs))
            v:SetSize(iCw, iDocH)
        end
    end
    iH = iH + SUI.R(1.2) - iLift + vDocs:GetTall()

    -- ----- Pied : rappel des regles -----
    local vPied = vWin:Add("DPanel")
    vPied:Dock(TOP)
    vPied:DockMargin(0, SUI.R(1.3), 0, 0)
    vPied:SetTall(SUI.R(1) + math.max(draw.GetFontHeight(P("petitb")), SUI.R(0.95)))
    vPied:SetMouseInputEnabled(false)
    local tPied = {
        { "crosshair", "Tir raté ou cible trop lente = 1 erreur" },
        { "alert", tostring(C.ErreursMax) .. " erreurs : examen annulé, non remboursé" },
        { "clock", "Valable jusqu'à ta déconnexion" },
    }
    function vPied:Paint(w, h)
        surface.SetDrawColor(tCol.StrokeO)
        surface.DrawRect(0, 0, w, 1)
        local iI = SUI.R(0.95)
        local x, cy = 0, SUI.R(1) + (h - SUI.R(1)) / 2
        for _, t in ipairs(tPied) do
            SUI.DrawIcon(t[1], x, cy - iI / 2, iI, tCol.Acc2)
            x = x + iI + SUI.R(0.45)
            x = x + draw.SimpleText(t[2], P("petitb"), x, cy, tCol.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + SUI.R(1.4)
        end
    end
    iH = iH + SUI.R(1.3) + vPied:GetTall() + iPadB

    -- Hauteur automatique (comme le #win du HTML)
    vWin:SetTall(math.min(iH, ScrH() - SUI.R(1)))
    vWin:Center()
end

function SunsetPPA:FermerMenu()
    -- Version Lua : fondu de fermeture du kit SunsetUI
    if IsValid(self.vMenuLua) then self.vMenuLua:Close() end

    if IsValid(self.vHTML) then self.vHTML:QueueJavascript("window.PPAClose && PPAClose();") end
    local vCadre = self.vCadre
    self.vCadre, self.vHTML = nil, nil
    timer.Simple(0.22, function() if IsValid(vCadre) then vCadre:Remove() end end)
end

function SunsetPPA:OuvrirMenu(eNpc, sOccupant)
    if IsValid(self.vCadre) then self.vCadre:Remove() end

    -- Client 32 bits : version Lua (le DHTML plein ecran epuise la memoire)
    if SunsetUI and SunsetUI.UseLua() then
        return self:OuvrirMenuLua(eNpc, sOccupant)
    end

    local vCadre = vgui.Create("DPanel")
    vCadre:SetSize(ScrW(), ScrH())
    vCadre:SetPos(0, 0)
    vCadre:MakePopup()
    vCadre.Paint = function() end
    vCadre.OnKeyCodePressed = function(_, iKey)
        if iKey == KEY_ESCAPE then SunsetPPA:FermerMenu() end
    end
    self.vCadre = vCadre

    local vHTML = vgui.Create("DHTML", vCadre)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() SunsetPPA:FermerMenu() end)
    vHTML:AddFunction("gmod", "Ready", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
    vHTML:AddFunction("gmod", "PlaySound", function(sCle)
        if tSons[sCle] then surface.PlaySound(tSons[sCle]) end
    end)
    vHTML:AddFunction("gmod", "Choisir", function(sPermis)
        if not C.Permis[sPermis] or not IsValid(eNpc) then return end
        net.Start("SunsetPPA:Demande")
            net.WriteEntity(eNpc)
            net.WriteString(sPermis)
        net.SendToServer()
    end)

    local sLogo = string.gsub(tostring(C.LogoURL or ""), "[\"<>]", "")
    local sPage = sHTML
    sPage = string.gsub(sPage, "__LOGO__", function() return sLogo end, 1)
    sPage = string.gsub(sPage, "__ERR__", function() return tostring(C.ErreursMax) end, 1)
    sPage = string.gsub(sPage, "__DATA__", function() return Donnees(sOccupant) end, 1)
    vHTML:SetHTML(sPage)
    vHTML:MakePopup()
end

net.Receive("SunsetPPA:Menu", function()
    local eNpc = net.ReadEntity()
    local sOccupant = net.ReadString()
    SunsetPPA:OuvrirMenu(eNpc, sOccupant)
end)

