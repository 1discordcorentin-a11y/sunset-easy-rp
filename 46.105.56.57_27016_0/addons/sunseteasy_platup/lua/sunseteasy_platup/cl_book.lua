-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/sunseteasy_platup/cl_book.lua
--[[
    Sunset EasyRP - PlateUp
    Livre de recettes (DHTML, pattern payload/bridge du F4).
    Ouverture : R avec les mains de cuisinier, !recettes, clic gauche sur le panneau menu,
    commande console platup_recettes. Fermeture : Échap, R, bouton.
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config

local tApplianceNames = {
    counter = "Plan de travail", hob = "Plaque de cuisson", oven = "Four", sink = "Évier",
    platestack = "Pile d'assiettes", bin = "Poubelle", table = "Table",
}

local function buildPayload()
    local today = PlateUp.GetDishOfDay()
    local tDishes = {}
    for _, d in ipairs(PlateUp.Dishes) do
        local ing, app, ex = {}, {}, {}
        for _, id in ipairs(d.ingredients) do ing[#ing + 1] = PlateUp.ProviderName(id) end
        for _, k in ipairs(d.appliances) do app[#app + 1] = tApplianceNames[k] or k end
        for _, e in ipairs(d.extras or {}) do ex[#ex + 1] = PlateUp.ExtraLabel(e.id) end
        tDishes[#tDishes + 1] = {
            id = d.id, name = d.name, icon = d.icon or "", priceMult = d.priceMult or 1,
            ingredients = ing, appliances = app, extras = ex, extrasMax = d.extrasMax or 0,
            steps = d.steps or {}, variants = d.variants or {},
        }
    end
    local lp = LocalPlayer()
    local tUp = {}
    for id, u in SortedPairs(C.Upgrades) do
        tUp[#tUp + 1] = { id = id, name = u.name, desc = u.desc, owned = PlateUp.HasUpgrade(lp, id),
            price = math.max(0, math.floor(u.price or C.UpgradePrice or 500)) }
    end
    -- solde Suncoins (NWVar SBuy, lisible côté client) ; nil si la boutique est absente
    local iCoins = (lp.GetSunCoins and tonumber(lp:GetSunCoins())) or nil
    return {
        today = today and today.id or "",
        dishes = tDishes,
        upgrades = tUp,
        coins = iCoins,
        shopHelp = C.ShopHelp or "",
        money = { plate = C.PricePerPlate, extra = C.PricePerExtra },
        controls = {
            { "Clic gauche", "Prendre, poser, combiner, dresser sur une assiette, prendre la commande, servir, ramasser les assiettes sales : tout se fait au clic gauche." },
            { "Clic droit (maintenir)", "Découper, pétrir, plier, servir une portion (avec une assiette en main), laver une assiette à l'évier : elle arrive propre en main, rangez-la sur la pile puis revenez pour la suivante." },
            { "Touche E", "Manger : appuyez sur E sur un plat dressé posé sur un plan de travail (n'importe quel joueur, avec n'importe quelle arme), ou maintenez E avec le plat en main. Le joueur est nourri, l'assiette sale revient en cuisine." },
            { "Donner un plat", "Clic gauche sur un joueur avec un plat dressé en main : il le reçoit et peut le manger (touche E maintenue), l'assiette sale revient toute seule en cuisine. Pratique pour vendre vos plats en RP." },
            { "Touche R", "Ouvrir / fermer ce livre de recettes (aussi : !recettes dans le chat). !cuisine réaffiche le panneau d'aide." },
            { "Plaque / Four", "Posez l'aliment et attendez : la barre indique la cuisson. Un aliment oublié finit par brûler, il faut alors le jeter à la poubelle." },
            { "Clients", "Ils s'installent seuls. Quand un « ! » apparaît, prenez la commande (clic gauche sur la table), préparez ce qui est affiché au-dessus de chaque client, servez, puis ramassez les assiettes sales et lavez-les à l'évier." },
        },
    }
end

local sBookHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326; --bg2:#151a33;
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
button{font-family:inherit}
#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#window{position:absolute;left:50%;top:50%;width:68rem;height:44rem;transform:translate(-50%,-50%);display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 1rem 2rem rgba(0,0,0,.55);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

#side{width:17rem;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.2rem;position:relative;z-index:2}
#brand{display:flex;flex-direction:column;gap:.2rem;padding:.2rem .4rem .9rem}
#brand b{font-size:1.15rem;font-weight:800;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#brand span{font-size:.7rem;color:var(--muted);font-weight:800;letter-spacing:.2em;text-transform:uppercase}
#list{flex:1;overflow-y:auto;display:flex;flex-direction:column;gap:.3rem;padding-right:.3rem}
#list::-webkit-scrollbar{width:.35rem}#list::-webkit-scrollbar-thumb{background:var(--card2);border-radius:1rem}
.dish{display:flex;align-items:center;gap:.7rem;padding:.6rem .75rem;border-radius:.7rem;color:var(--muted);font-weight:700;font-size:.9rem;cursor:pointer;border:1px solid transparent;transition:all .15s ease}
.dish:hover{color:var(--txt);background:var(--card2)}
.dish.active{color:var(--txt);background:var(--card2);border-color:var(--stroke2)}
.dish .ico{width:1.9rem;height:1.9rem;border-radius:.55rem;background:var(--card2);display:flex;align-items:center;justify-content:center;font-size:1.1rem;flex-shrink:0}
.dish.today .ico{background:var(--grad)}
.dish .tag{margin-left:auto;font-size:.6rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:#1a0d05;background:var(--acc1);padding:.15rem .4rem;border-radius:.4rem}
#sidefoot{font-size:.7rem;color:var(--muted2);padding-top:.8rem;line-height:1.5}
#sidefoot kbd{font-family:inherit;background:var(--card2);border:1px solid var(--stroke2);border-radius:.3rem;padding:0 .3rem;color:var(--txt);font-weight:700}

#main{flex:1;display:flex;flex-direction:column;min-width:0;position:relative;z-index:2}
#head{display:flex;align-items:center;gap:1rem;padding:1.2rem 1.5rem 1rem;border-bottom:1px solid var(--stroke)}
#head .big{width:3.6rem;height:3.6rem;border-radius:1rem;background:var(--grad);display:flex;align-items:center;justify-content:center;font-size:2rem;box-shadow:0 .4rem 1rem rgba(255,99,79,.35)}
#head h1{font-size:1.5rem;font-weight:800;line-height:1.1}
#head .sub{font-size:.78rem;color:var(--muted);font-weight:600;margin-top:.15rem}
#close{margin-left:auto;width:2.4rem;height:2.4rem;border-radius:.7rem;border:1px solid var(--stroke2);background:var(--card);color:var(--muted);font-size:1.1rem;font-weight:800;cursor:pointer}
#close:hover{color:var(--txt);background:var(--card2)}
#content{flex:1;overflow-y:auto;padding:1.2rem 1.5rem 1.5rem;display:flex;flex-direction:column;gap:1.1rem}
#content::-webkit-scrollbar{width:.4rem}#content::-webkit-scrollbar-thumb{background:var(--card2);border-radius:1rem}
.chips{display:flex;flex-wrap:wrap;gap:.4rem}
.chip{font-size:.74rem;font-weight:700;padding:.3rem .6rem;border-radius:.5rem;background:var(--card2);border:1px solid var(--stroke);color:var(--txt)}
.chip.k{color:var(--acc1)}
.sec{background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:1rem 1.1rem}
.sec h2{font-size:.72rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted);margin-bottom:.7rem}
.steps{list-style:none;display:flex;flex-direction:column;gap:.55rem;counter-reset:s}
.steps li{display:flex;gap:.75rem;align-items:flex-start;font-size:.9rem;line-height:1.45;font-weight:500}
.steps li:before{counter-increment:s;content:counter(s);flex-shrink:0;width:1.6rem;height:1.6rem;border-radius:.5rem;background:var(--grad);color:#1a0d05;font-weight:800;font-size:.8rem;display:flex;align-items:center;justify-content:center}
.vars{display:grid;grid-template-columns:1fr 1fr;gap:.6rem}
.var{background:var(--card2);border:1px solid var(--stroke);border-radius:.7rem;padding:.7rem .8rem}
.var b{display:block;font-size:.85rem;margin-bottom:.35rem;color:var(--acc1)}
.var p{font-size:.78rem;color:var(--muted);line-height:1.45;font-weight:500}
.kv{display:flex;flex-direction:column;gap:.5rem}
.kv div{display:flex;gap:.8rem;align-items:flex-start;font-size:.8rem;line-height:1.45;color:var(--muted);font-weight:500}
.kv kbd{font-family:inherit;flex-shrink:0;min-width:8.5rem;text-align:center;background:var(--card2);border:1px solid var(--stroke2);border-radius:.4rem;padding:.2rem .5rem;color:var(--txt);font-weight:700;font-size:.74rem}
.ups{display:grid;grid-template-columns:1fr 1fr;gap:.6rem}
.up{display:flex;gap:.7rem;align-items:flex-start;background:var(--card2);border:1px solid var(--stroke);border-radius:.7rem;padding:.7rem .8rem;transition:all .15s ease}
.up.buy{cursor:pointer}
.up.buy:hover{background:rgba(255,255,255,.11);border-color:rgba(255,194,75,.45)}
.up .dot{width:.7rem;height:.7rem;border-radius:50%;background:var(--muted2);flex-shrink:0;margin-top:.3rem}
.up.owned .dot{background:var(--green);box-shadow:0 0 .6rem rgba(46,230,168,.6)}
.up .txt{flex:1;min-width:0}
.up b{display:block;font-size:.84rem}
.up p{font-size:.74rem;color:var(--muted);line-height:1.4;font-weight:500}
.up .price{flex-shrink:0;text-align:right;font-weight:800;color:var(--gold);font-size:1.05rem;line-height:1.05;padding-left:.5rem}
.up .price small{display:block;font-size:.58rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:var(--gold);opacity:.85;margin-top:.15rem}
.up.owned .price,.up.owned .price small{color:var(--green)}
.upshead{display:flex;align-items:center;gap:.8rem;margin-bottom:.7rem}
.upshead h2{margin:0;flex:1}
.coinbal{font-size:.78rem;font-weight:800;color:var(--gold);background:rgba(255,194,75,.12);border:1px solid rgba(255,194,75,.35);border-radius:.5rem;padding:.25rem .6rem}
.hint{font-size:.72rem;color:var(--muted2);font-weight:500;margin-top:.6rem}
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(4,6,14,.62);display:none;align-items:center;justify-content:center;z-index:5}
#modal.on{display:flex}
.mbox{width:27rem;max-width:90%;background:linear-gradient(160deg,#171d3d,#0f1329);border:1px solid var(--stroke2);border-radius:1rem;padding:1.2rem 1.3rem;box-shadow:0 1rem 2rem rgba(0,0,0,.5)}
.mbox h3{font-size:1.05rem;font-weight:800;margin-bottom:.4rem}
.mbox p{font-size:.82rem;color:var(--muted);line-height:1.5;font-weight:500;margin-bottom:.45rem}
.mbox p b{color:var(--txt)}
.mbox .big{font-size:1.5rem;font-weight:800;color:var(--gold);margin:.25rem 0 .6rem}
.mbox .ok{color:var(--green)} .mbox .bad{color:var(--red)}
.mbox .btns{display:flex;gap:.6rem;justify-content:flex-end;margin-top:.9rem}
.btn{border:1px solid var(--stroke2);background:var(--card2);color:var(--txt);border-radius:.6rem;padding:.5rem .95rem;font-weight:700;font-size:.82rem;cursor:pointer}
.btn:hover{background:rgba(255,255,255,.12)}
.btn.p{background:var(--grad);color:#1a0d05;border-color:transparent}
.btn.p:hover{filter:brightness(1.08)}
.btn[disabled]{opacity:.5;cursor:default}
.money{display:flex;gap:.6rem;flex-wrap:wrap}
.money div{flex:1;min-width:9rem;background:var(--card2);border:1px solid var(--stroke);border-radius:.7rem;padding:.7rem .8rem}
.money b{display:block;font-size:1.1rem;font-weight:800;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.money span{font-size:.72rem;color:var(--muted);font-weight:600}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
  <div id="side">
    <div id="brand"><b>Livre de recettes</b><span>Cuisine Sunset</span></div>
    <div id="list"></div>
    <div id="sidefoot"><kbd>Échap</kbd> ou <kbd>R</kbd> pour fermer<br>Un plat différent chaque jour</div>
  </div>
  <div id="main">
    <div id="head">
      <div class="big" id="hIco"></div>
      <div><h1 id="hName"></h1><div class="sub" id="hSub"></div></div>
      <button id="close" title="Fermer">✕</button>
    </div>
    <div id="content"></div>
  </div>
  <div id="modal"><div class="mbox" id="mbox"></div></div>
</div>
<script>
var DATA = __PAYLOAD__;
var current = DATA.today;

function esc(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
function money(n){return String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g,' ')+' $';}
function coins(n){return String(Math.round(n||0)).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function findUp(id){var u=null;DATA.upgrades.forEach(function(x){if(x.id===id)u=x;});return u;}

// ---- Améliorations : prix en Suncoins, achat au clic (confirmation), vérifié serveur ----
function upgradesHtml(){
  var have=(DATA.coins==null)?null:DATA.coins;
  var h='<div class="sec"><div class="upshead"><h2>Améliorations (boutique)</h2>'+(have==null?'':'<span class="coinbal">Mes Suncoins : '+coins(have)+'</span>')+'</div><div class="ups">';
  h+=DATA.upgrades.map(function(u){
    return '<div class="up'+(u.owned?' owned':' buy')+'" data-id="'+esc(u.id)+'"><div class="dot"></div><div class="txt"><b>'+esc(u.name)+'</b><p>'+esc(u.desc)+'</p></div><div class="price">'+(u.owned?'✓<small>débloquée</small>':coins(u.price)+'<small>Suncoins</small>')+'</div></div>';
  }).join('');
  return h+'</div><p class="hint">Cliquez sur une amélioration pour l\'acheter avec vos Suncoins. Les achats sont définitifs et conservés d\'une session à l\'autre.</p></div>';
}
var pending=null;
function modal(html){document.getElementById('mbox').innerHTML=html;document.getElementById('modal').className='on';if(window.gmod&&gmod.Modal)gmod.Modal(true);}
function closeModal(){document.getElementById('modal').className='';pending=null;if(window.gmod&&gmod.Modal)gmod.Modal(false);}
function openBuy(id){
  var u=findUp(id); if(!u||u.owned)return;
  if(window.gmod&&gmod.PlaySound)gmod.PlaySound('click');
  var have=(DATA.coins==null)?null:DATA.coins;
  var head='<h3>'+esc(u.name)+'</h3><p>'+esc(u.desc)+'</p><div class="big">'+coins(u.price)+' Suncoins</div>';
  if(have!=null&&have<u.price){
    modal(head+'<p class="bad"><b>Il vous manque '+coins(u.price-have)+' Suncoins</b> (vous en avez '+coins(have)+').</p><p>'+esc(DATA.shopHelp)+'</p><div class="btns"><button class="btn p" onclick="closeModal()">Compris</button></div>');
    return;
  }
  pending=id;
  modal(head+'<p>En confirmant, <b>'+coins(u.price)+' Suncoins</b> seront débités de votre compte'+(have!=null?' (solde actuel : <b>'+coins(have)+'</b>)':'')+'. L\'amélioration est définitive et conservée entre les sessions.</p><div class="btns"><button class="btn" onclick="closeModal()">Annuler</button><button class="btn p" id="mconfirm" onclick="confirmBuy()">Payer '+coins(u.price)+' Suncoins</button></div>');
}
function confirmBuy(){
  if(!pending)return;
  var b=document.getElementById('mconfirm'); if(b){b.disabled=true;b.textContent='Achat en cours…';}
  if(window.gmod&&gmod.Buy)gmod.Buy(pending);
}
window.PUBuyResult=function(r){
  if(r.owned){DATA.upgrades.forEach(function(u){u.owned=r.owned.indexOf(u.id)>=0;});}
  if(r.have!=null)DATA.coins=r.have;
  var u=findUp(r.id); var h='<h3>'+esc(u?u.name:r.id)+'</h3>';
  if(r.status==='ok'){h+='<p class="ok"><b>Amélioration débloquée !</b></p><p>'+coins(r.price)+' Suncoins débités. Nouveau solde : <b>'+coins(r.have)+' Suncoins</b>.</p>';}
  else if(r.status==='poor'){h+='<p class="bad"><b>Il vous manque '+coins(r.price-r.have)+' Suncoins</b> (vous en avez '+coins(r.have)+').</p><p>'+esc(DATA.shopHelp)+'</p>';}
  else if(r.status==='owned'){h+='<p class="ok">Vous possédez déjà cette amélioration.</p>';}
  else if(r.status==='wait'){h+='<p>Vos améliorations sont en train de se charger. Réessayez dans quelques secondes.</p>';}
  else if(r.status==='unavailable'){h+='<p class="bad">La boutique Suncoins n\'est pas disponible pour le moment. Aucun Suncoin n\'a été débité.</p>';}
  else {h+='<p class="bad">L\'achat n\'a pas pu être enregistré. Aucun Suncoin n\'a été débité, réessayez plus tard.</p>';}
  h+='<div class="btns"><button class="btn p" onclick="closeModal()">OK</button></div>';
  pending=null; var sc=document.getElementById('content').scrollTop; renderDish(); document.getElementById('content').scrollTop=sc; modal(h);
};

function renderList(){
  var el=document.getElementById('list'); var h='';
  DATA.dishes.forEach(function(d){
    var today=d.id===DATA.today;
    h+='<div class="dish'+(today?' today':'')+(d.id===current?' active':'')+'" data-id="'+d.id+'"><div class="ico">'+esc(d.icon)+'</div><span>'+esc(d.name)+'</span>'+(today?'<span class="tag">Aujourd\'hui</span>':'')+'</div>';
  });
  el.innerHTML=h;
  Array.prototype.forEach.call(el.querySelectorAll('.dish'),function(n){n.onclick=function(){current=n.getAttribute('data-id');render();if(window.gmod&&gmod.PlaySound)gmod.PlaySound('click');};});
}

function renderDish(){
  var d=null; DATA.dishes.forEach(function(x){if(x.id===current)d=x;}); if(!d)d=DATA.dishes[0]; if(!d)return;
  document.getElementById('hIco').textContent=d.icon;
  document.getElementById('hName').textContent=d.name;
  var base=DATA.money.plate*d.priceMult;
  document.getElementById('hSub').textContent=(d.id===DATA.today?'Plat du jour · ':'')+money(base)+' par assiette'+(d.extras.length?' + '+money(DATA.money.extra*d.priceMult)+' par variante':'');
  var h='';
  h+='<div class="chips">'+d.appliances.map(function(a){return '<span class="chip k">'+esc(a)+'</span>';}).join('')+d.ingredients.map(function(a){return '<span class="chip">'+esc(a)+'</span>';}).join('')+'</div>';
  h+='<div class="sec"><h2>Préparation</h2><ol class="steps">'+d.steps.map(function(s){return '<li>'+esc(s)+'</li>';}).join('')+'</ol></div>';
  if(d.variants.length){
    h+='<div class="sec"><h2>Variantes'+(d.extrasMax?' · jusqu\'à '+d.extrasMax+' par commande':'')+'</h2><div class="vars">'+d.variants.map(function(v){return '<div class="var"><b>'+esc(v.name)+'</b><p>'+v.steps.map(esc).join('<br>')+'</p></div>';}).join('')+'</div></div>';
  }
  if(DATA.upgrades.length)h+=upgradesHtml();
  h+='<div class="sec"><h2>Rappels</h2><div class="kv">'+DATA.controls.map(function(c){return '<div><kbd>'+esc(c[0])+'</kbd><span>'+esc(c[1])+'</span></div>';}).join('')+'</div></div>';
  h+='<div class="sec"><h2>Gains</h2><div class="money"><div><b>'+money(DATA.money.plate)+'</b><span>par assiette servie (base)</span></div><div><b>+'+money(DATA.money.extra)+'</b><span>par variante demandée</span></div><div><b>× plat</b><span>chaque plat a son multiplicateur (raviolis, sauté… payent plus)</span></div></div></div>';
  var el=document.getElementById('content');
  el.innerHTML=h;
  el.scrollTop=0;
  Array.prototype.forEach.call(el.querySelectorAll('.up.buy'),function(n){n.onclick=function(){openBuy(n.getAttribute('data-id'));};});
}

function render(){renderList();renderDish();}

function closeBook(){ if(document.body.className==='closing')return; document.body.className='closing'; if(window.gmod&&gmod.Close)gmod.Close(); }
window.PUClose=function(){document.body.className='closing';};

document.getElementById('close').onclick=closeBook;
document.addEventListener('keydown',function(e){
  if(e.key==='Escape'||e.keyCode===27||e.key==='r'||e.key==='R'){
    e.preventDefault();
    if(document.getElementById('modal').className==='on'){closeModal();}else{closeBook();}
  }
});
render();
if(window.gmod&&gmod.Ready)gmod.Ready();
</script>
</body>
</html>]==]

local tUISounds = { click = "ui/buttonclick.wav", open = "ui/buttonclickrelease.wav", buy = "garrysmod/content_downloaded.wav" }

function PlateUp.CloseBook()
    local vFrame = PlateUp.BookFrame
    if not IsValid(vFrame) or vFrame.bClosing then return end
    -- Livre Lua (32 bits) : fermeture animée du kit, popup compris
    if vFrame.bSUI then
        vFrame.bForceClose = true
        vFrame:Close()
        return
    end
    vFrame.bClosing = true
    if IsValid(vFrame.vHTML) then vFrame.vHTML:QueueJavascript("window.PUClose && PUClose();") end
    timer.Simple(0.22, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)
end

function PlateUp.OpenBookLocal()
    if IsValid(PlateUp.BookFrame) then
        PlateUp.CloseBook()
        return
    end
    -- réservé aux cuisiniers (et admins)
    local lp = LocalPlayer()
    if not (PlateUp.CanCook(lp) or PlateUp.IsAdmin(lp)) then return end

    -- Client 32 bits : version Lua (cl_book_lua.lua), le DHTML épuise la mémoire
    if SunsetUI and SunsetUI.UseLua() and PlateUp.OpenBookLua then return PlateUp.OpenBookLua(buildPayload()) end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint(w, h) end
    -- Échap / R : ferme d'abord la fenêtre d'achat si elle est ouverte, sinon le livre
    function vFrame:CloseRequest()
        if self.bModal and IsValid(self.vHTML) then
            self.vHTML:QueueJavascript("window.closeModal && closeModal();")
        else
            PlateUp.CloseBook()
        end
    end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE or iKey == KEY_R then self:CloseRequest() end
    end
    -- R ferme quel que soit le panel qui a le focus (on attend d'abord le relâchement)
    vFrame.bArmed = false
    function vFrame:Think()
        if input.IsKeyDown(KEY_R) or input.IsKeyDown(KEY_ESCAPE) then
            if self.bArmed then
                self.bArmed = false
                self:CloseRequest()
            end
        else
            self.bArmed = true
        end
    end
    PlateUp.BookFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() PlateUp.CloseBook() end)
    vHTML:AddFunction("gmod", "Ready", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local s = tUISounds[sKey]
        if s then surface.PlaySound(s) end
    end)
    vHTML:AddFunction("gmod", "Modal", function(bOpen) vFrame.bModal = tobool(bOpen) end)
    -- achat d'une amélioration : simple demande, tout est vérifié et débité côté serveur
    vHTML:AddFunction("gmod", "Buy", function(sId)
        if not isstring(sId) or #sId > 32 or not C.Upgrades[sId] then return end
        if (PlateUp.NextBuy or 0) > CurTime() then return end
        PlateUp.NextBuy = CurTime() + 1
        net.Start("PlateUp_BuyUpgrade")
        net.WriteString(sId)
        net.SendToServer()
    end)

    local sJson = util.TableToJSON(buildPayload()) or "{}"
    sJson = sJson:gsub("</", "<\\/")
    local sHtml = sBookHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()
    surface.PlaySound(tUISounds.open)
end

net.Receive("PlateUp_OpenBook", function() PlateUp.OpenBookLocal() end)

-- Résultat d'un achat : la fenêtre du livre affiche le message et met à jour la liste
net.Receive("PlateUp_BuyResult", function()
    local t = {
        status = net.ReadString(),
        id = net.ReadString(),
        have = net.ReadInt(32),
        price = net.ReadInt(32),
        owned = {},
    }
    for _, id in ipairs(string.Explode(",", net.ReadString())) do
        if id ~= "" then t.owned[#t.owned + 1] = id end
    end
    if t.status == "ok" then surface.PlaySound(tUISounds.buy) end
    local vFrame = PlateUp.BookFrame
    -- Livre Lua (32 bits) : le popup de résultat est géré côté Lua
    if IsValid(vFrame) and vFrame.bSUI then
        if PlateUp.BookLuaBuyResult then PlateUp.BookLuaBuyResult(vFrame, t) end
        return
    end
    if IsValid(vFrame) and IsValid(vFrame.vHTML) then
        local sJson = (util.TableToJSON(t) or "{}"):gsub("</", "<\\/")
        vFrame.vHTML:QueueJavascript("window.PUBuyResult && PUBuyResult(" .. sJson .. ");")
    end
end)
concommand.Add("platup_recettes", function() PlateUp.OpenBookLocal() end)

