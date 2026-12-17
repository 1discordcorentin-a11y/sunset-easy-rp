-- oink.industries
-- lua source: addons/sunseteasy_kitreparation/lua/sunseteasy_kitreparation/cl_menu.lua
--[[
    SunsetEasyRP - Kit de reparation
    Client : menu du PNJ en DHTML (theme Sunset F4, comme le PPA / le marketplace)

    Une fiche produit : vitrine ou tourne le VRAI modele de la caisse (DModelPanel
    pose par-dessus la page, a l'emplacement que le JS donne via gmod.Zone), points
    forts, prix et bouton d'achat. En pied de page : mecaniciens en service et
    delais de remorquage des vehicules en panne (config du concessionnaire).
    Les donnees sont injectees a l'ouverture (__DATA__), le JS rappelle Lua par
    gmod.Acheter / gmod.Close / gmod.Zone.
]]--

SunsetKitRepa = SunsetKitRepa or {}
local C = SunsetKitRepa.Config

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
#win{position:relative;z-index:1;width:60rem;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards;padding:1.6rem 1.8rem 1.4rem}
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

/* ---------- Fiche produit ---------- */
#prod{position:relative;z-index:2;display:grid;grid-template-columns:22rem 1fr;gap:1.6rem;margin-top:1.3rem}
#vitrine{position:relative;height:21rem;border-radius:1.1rem;border:1px solid var(--stroke);overflow:hidden;
  background:radial-gradient(circle at 50% 58%,rgba(255,122,72,.26),rgba(255,77,109,.08) 42%,transparent 70%),
    repeating-linear-gradient(115deg,rgba(255,177,85,.025) 0 .06rem,transparent .06rem .9rem),
    linear-gradient(155deg,rgba(255,255,255,.06),rgba(255,255,255,.015) 60%)}
#vitrine:after{content:'';position:absolute;left:18%;right:18%;bottom:2.4rem;height:1.6rem;border-radius:50%;background:radial-gradient(ellipse,rgba(0,0,0,.55),transparent 70%)}
.tag{position:absolute;left:1rem;top:1rem;z-index:2;padding:.35rem .7rem;border-radius:.5rem;background:rgba(13,16,36,.75);border:1px solid var(--stroke2);font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--acc1)}
#infos{display:flex;flex-direction:column}
.kick{font-size:.6rem;font-weight:800;letter-spacing:.22em;text-transform:uppercase;color:var(--muted2)}
.name{font-size:2.5rem;line-height:1.05;font-weight:800;text-transform:uppercase;letter-spacing:.02em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;margin-top:.35rem}
.desc{font-size:.84rem;color:var(--muted);font-weight:600;margin-top:.45rem;line-height:1.45}
.pts{list-style:none;display:grid;gap:.55rem;margin-top:1.1rem}
.pts li{display:flex;align-items:center;gap:.75rem;padding:.6rem .8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);font-size:.8rem;font-weight:600;color:#cfd3ef}
.pts li b{color:#fff;font-weight:800}
.pts i{width:1.9rem;height:1.9rem;border-radius:.55rem;flex-shrink:0;display:flex;align-items:center;justify-content:center;background:rgba(255,122,72,.13);color:var(--acc1)}
.pts svg{width:1rem;height:1rem}
.act{display:flex;align-items:center;gap:1rem;margin-top:auto;padding-top:1.1rem}
.price{font-size:1.9rem;font-weight:800;color:var(--gold);white-space:nowrap}
#btn{margin-left:auto}
.go{display:flex;align-items:center;gap:.55rem;padding:.85rem 1.45rem;border-radius:.7rem;font-weight:800;font-size:.82rem;letter-spacing:.07em;text-transform:uppercase;background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.32);transition:all .15s ease}
.go:hover{filter:brightness(1.08);transform:translateY(-.1rem)}
.go svg{width:1.05rem;height:1.05rem}
.go.off{background:var(--card2);color:var(--muted2);box-shadow:none;cursor:default;border:1px solid var(--stroke)}
.go.off:hover{filter:none;transform:none}

#foot{position:relative;z-index:2;display:flex;align-items:center;gap:1.4rem;margin-top:1.3rem;padding-top:1rem;border-top:1px solid var(--stroke);font-size:.74rem;color:var(--muted2);font-weight:700}
#foot>span{display:flex;align-items:center;gap:.45rem}
#foot svg{width:.95rem;height:.95rem;color:var(--acc2)}
#foot b{color:#cfd3ef}
#meca i{width:.55rem;height:.55rem;border-radius:50%;background:var(--muted2)}
#meca.on i{background:var(--green);box-shadow:0 0 0 0 rgba(46,230,168,.6);animation:ping 1.6s infinite}
@keyframes ping{70%{box-shadow:0 0 0 .55rem rgba(46,230,168,0)}100%{box-shadow:0 0 0 0 rgba(46,230,168,0)}}
</style>
</head>
<body>
<div id="dim" onclick="closeMenu()"></div>
<div id="win">
  <div id="head">
    <img id="logo" src="__LOGO__" onerror="this.className='off'">
    <div id="htxt"><b>Kit de réparation</b><span>Ta voiture est en panne loin du garage ? Répare-la toi-même, sans attendre de mécanicien</span></div>
    <button id="close" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button>
  </div>
  <div id="prod">
    <div id="vitrine"><span class="tag" id="tag"></span></div>
    <div id="infos">
      <div class="kick">Garage Sunset &middot; Réf. KR-50</div>
      <div class="name">Caisse à outils</div>
      <div class="desc">Clé, tournevis, marteau et pince : tout ce qu'il faut pour remettre ton véhicule en état, où qu'il soit.</div>
      <ul class="pts" id="pts"></ul>
      <div class="act"><div class="price" id="price"></div><span id="btn"></span></div>
    </div>
  </div>
  <div id="foot">
    <span id="meca"><i></i><b id="mecaTxt"></b></span>
    <span id="remorque"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg><span id="remTxt"></span></span>
  </div>
</div>
<script>
var DATA=__DATA__;
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
var IC={
  cle:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14.7 6.3a4 4 0 0 0-5.4 5.2L3 17.8V21h3.2l6.3-6.3a4 4 0 0 0 5.2-5.4l-2.6 2.6-2.4-.6-.6-2.4z"/></svg>',
  horloge:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>',
  boite:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M3 9h18v11H3z"/><path d="M8 9V6h8v3M3 13h18"/></svg>',
  voiture:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 16V11l2-5h10l2 5v5"/><path d="M3 16h18v3H3z"/><circle cx="7.5" cy="13" r=".6"/><circle cx="16.5" cy="13" r=".6"/></svg>',
  panier:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 4h2l2.4 11h10.2L20 8H6.2"/><circle cx="9" cy="19.5" r="1.3"/><circle cx="17" cy="19.5" r="1.3"/></svg>'
};
function render(){
  var u=DATA.util, s=u>1?'s':'';
  document.getElementById('tag').textContent=u+' utilisation'+s;
  var pts=[
    [IC.cle,'<b>Réparation complète</b> de ton véhicule, même en flammes'],
    [IC.horloge,'Vise-le et maintiens <b>clic gauche '+esc(DATA.duree)+' s</b>'],
    [IC.boite,'<b>'+u+' utilisation'+s+'</b> : la caisse disparaît une fois vide'],
    [IC.voiture,'Uniquement <b>tes véhicules</b>, vides, à portée de main']
  ];
  var h='';
  for(var i=0;i<pts.length;i++)h+='<li onmouseenter="snd(\'hover\')"><i>'+pts[i][0]+'</i><span>'+pts[i][1]+'</span></li>';
  document.getElementById('pts').innerHTML=h;
  document.getElementById('price').textContent=DATA.prix;
  var b;
  if(DATA.possede){b='<button class="go off">Déjà sur toi</button>';}
  else if(!DATA.assez){b='<button class="go off">Fonds insuffisants</button>';}
  else{b='<button class="go" onclick="acheter()">Acheter'+IC.panier+'</button>';}
  document.getElementById('btn').innerHTML=b;
  var m=DATA.mecanos;
  document.getElementById('mecaTxt').textContent=m>0?(m+' mécanicien'+(m>1?'s':'')+' en service'):'Aucun mécanicien en service';
  if(m>0)document.getElementById('meca').className='on';
  if(DATA.sans>0){document.getElementById('remTxt').innerHTML='Véhicule en panne non réparé : remorqué après <b>'+esc(DATA.sans)+' min</b>, <b>'+esc(DATA.avec)+' min</b> si un mécanicien est en service';}
  else{document.getElementById('remorque').style.display='none';}
}
function zone(){
  var r=document.getElementById('vitrine').getBoundingClientRect();
  try{gmod.Zone(Math.round(r.left),Math.round(r.top),Math.round(r.width),Math.round(r.height));}catch(e){}
}
function acheter(){snd();try{gmod.Acheter();}catch(e){}closeMenu(true);}
function closeMenu(silent){
  if(document.body.classList.contains('closing'))return;
  if(!silent)snd();
  document.body.classList.add('closing');
  try{gmod.Cacher();}catch(e){}
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}
document.addEventListener('keydown',function(e){if(e.keyCode===27)closeMenu();});
window.addEventListener('resize',zone);
window.KitClose=function(){document.body.classList.add('closing');};
render();
setTimeout(zone,380);
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Donnees du menu (injectees dans la page a l'ouverture)
local function Donnees()
    local ply = LocalPlayer()
    local G = RCD and RCD.SunsetGarage
    local t = {
        prix = SunsetKitRepa:Argent(C.Prix),
        assez = not (IsValid(ply) and ply.canAfford) or ply:canAfford(C.Prix),
        possede = (C.UnSeulKit and IsValid(ply) and ply:HasWeapon(C.Arme)) and true or false,
        util = C.Utilisations,
        duree = C.DureeReparation,
        mecanos = SunsetKitRepa:NombreMecanos(),
        avec = G and math.Round((G.DelaiAvecMecano or 0) / 60) or 0,
        sans = G and math.Round((G.DelaiSansMecano or 0) / 60) or 0,
    }
    return (string.gsub(util.TableToJSON(t), "<", "\\u003c"))
end

function SunsetKitRepa:FermerMenu()
    if IsValid(self.vModele) then self.vModele:SetVisible(false) end
    if IsValid(self.vHTML) then self.vHTML:QueueJavascript("window.KitClose && KitClose();") end
    local vCadre = self.vCadre
    self.vCadre, self.vHTML, self.vModele = nil, nil, nil
    timer.Simple(0.22, function() if IsValid(vCadre) then vCadre:Remove() end end)
end

-- Caisse qui tourne dans la vitrine (invisible tant que la page n'a pas donne sa place)
local function Vitrine(vParent)
    local v = vgui.Create("DModelPanel", vParent)
    v:SetZPos(10)
    v:SetVisible(false)
    v:SetMouseInputEnabled(false)
    v:SetModel(C.Modele)
    v:SetFOV(30)
    v:SetAmbientLight(Color(70, 72, 95))
    v:SetDirectionalLight(BOX_TOP, Color(255, 244, 230))
    v:SetDirectionalLight(BOX_FRONT, Color(255, 190, 140))
    v:SetDirectionalLight(BOX_RIGHT, Color(120, 130, 255))
    local e = v:GetEntity()
    if IsValid(e) then
        local vMin, vMax = e:GetRenderBounds()
        local vCentre = (vMin + vMax) * 0.5
        v:SetLookAt(vCentre)
        v:SetCamPos(vCentre + Vector(40, -30, 22))
    end
    function v:LayoutEntity(ent)
        ent:SetAngles(Angle(0, (RealTime() * 28) % 360, 0))
    end
    function v:Think()
        if self.fApparition then
            self:SetAlpha(math.Clamp((RealTime() - self.fApparition) / 0.25, 0, 1) * 255)
        end
    end
    return v
end

function SunsetKitRepa:OuvrirMenu(eNpc)
    if IsValid(self.vCadre) then self.vCadre:Remove() end

    local vCadre = vgui.Create("DPanel")
    vCadre:SetSize(ScrW(), ScrH())
    vCadre:SetPos(0, 0)
    vCadre:MakePopup()
    vCadre.Paint = function() end
    vCadre.OnKeyCodePressed = function(_, iKey)
        if iKey == KEY_ESCAPE then SunsetKitRepa:FermerMenu() end
    end
    self.vCadre = vCadre

    local vHTML = vgui.Create("DHTML", vCadre)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    local vModele = Vitrine(vCadre)
    self.vModele = vModele

    vHTML:AddFunction("gmod", "Close", function() SunsetKitRepa:FermerMenu() end)
    vHTML:AddFunction("gmod", "Cacher", function() if IsValid(vModele) then vModele:SetVisible(false) end end)
    vHTML:AddFunction("gmod", "Ready", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
    vHTML:AddFunction("gmod", "PlaySound", function(sCle)
        if tSons[sCle] then surface.PlaySound(tSons[sCle]) end
    end)
    vHTML:AddFunction("gmod", "Zone", function(x, y, w, h)
        if not IsValid(vModele) or not isnumber(x) or not isnumber(w) or w <= 0 then return end
        vModele:SetPos(x, y)
        vModele:SetSize(w, h)
        if not vModele:IsVisible() then
            vModele:SetAlpha(0)
            vModele.fApparition = RealTime()
            vModele:SetVisible(true)
        end
    end)
    vHTML:AddFunction("gmod", "Acheter", function()
        if not IsValid(eNpc) then return end
        net.Start("SunsetKitRepa:Acheter")
            net.WriteEntity(eNpc)
        net.SendToServer()
    end)

    local sLogo = string.gsub(tostring(C.LogoURL or ""), "[\"<>]", "")
    local sPage = sHTML
    sPage = string.gsub(sPage, "__LOGO__", function() return sLogo end, 1)
    sPage = string.gsub(sPage, "__DATA__", function() return Donnees() end, 1)
    vHTML:SetHTML(sPage)
    -- pas de MakePopup sur la page : elle passerait au-dessus de la vitrine 3D
    -- (le cadre est deja un popup, la page prend le focus dans gmod.Ready)
    vHTML:RequestFocus()
end

net.Receive("SunsetKitRepa:Menu", function()
    SunsetKitRepa:OuvrirMenu(net.ReadEntity())
end)

