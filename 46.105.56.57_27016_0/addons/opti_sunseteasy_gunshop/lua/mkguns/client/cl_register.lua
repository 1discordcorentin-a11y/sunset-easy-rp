-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/mkguns/client/cl_register.lua
--[[
    MKGunS - Caisse enregistreuse (client)

    Menu DHTML volontairement "vieux site web des années 2000" : fond blanc,
    Times New Roman, tableaux à bordures, boutons gris biseautés, marquee.
    Fausse fenêtre Internet Explorer par-dessus le jeu.

    Pattern F4 / marketplace : HTML en long-string, payload injecté via
    __PAYLOAD__, bridge JS->Lua "gmod.*".
]]--

local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<style>
:root{
  --silver:#d4d0c8; --silverDark:#808080; --silverLight:#ffffff;
  --navy:#000080; --blue2:#1084d0;
  --link:#0000EE; --visited:#551A8B;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 56, 100vw / 96))}
body{font-family:'Times New Roman',Times,serif;width:100vw;height:100vh;overflow:hidden;background:transparent;display:flex;align-items:center;justify-content:center}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(0,0,0,.45)}

/* ---------- Fausse fenêtre IE ---------- */
#win{position:relative;z-index:1;width:66rem;height:48rem;display:flex;flex-direction:column;background:var(--silver);border:2px outset var(--silverLight);box-shadow:.4rem .4rem 0 rgba(0,0,0,.35)}
#titlebar{height:1.7rem;flex-shrink:0;display:flex;align-items:center;gap:.4rem;padding:0 .25rem 0 .45rem;background:linear-gradient(90deg,var(--navy),var(--blue2));color:#fff;font-family:Tahoma,Arial,sans-serif;font-size:.82rem;font-weight:bold}
#titlebar .tt{flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.winbtn{width:1.3rem;height:1.3rem;background:var(--silver);border:2px outset var(--silverLight);font-family:Tahoma,Arial,sans-serif;font-size:.75rem;font-weight:bold;color:#000;display:flex;align-items:center;justify-content:center;cursor:pointer}
.winbtn:active{border-style:inset}
#menubar{height:1.5rem;flex-shrink:0;display:flex;align-items:center;gap:1rem;padding:0 .6rem;font-family:Tahoma,Arial,sans-serif;font-size:.78rem;color:#000;border-bottom:1px solid var(--silverDark)}
#addrbar{height:1.9rem;flex-shrink:0;display:flex;align-items:center;gap:.5rem;padding:0 .5rem;font-family:Tahoma,Arial,sans-serif;font-size:.78rem;border-bottom:2px groove var(--silverLight)}
#addrbar .url{flex:1;background:#fff;border:2px inset var(--silverLight);padding:.15rem .4rem;font-size:.8rem;color:#000;white-space:nowrap;overflow:hidden}

/* ---------- La page ---------- */
#page{flex:1;min-height:0;overflow-y:scroll;overflow-x:hidden;background:#fff;color:#000;padding:.8rem 1rem 1.4rem;font-size:.95rem;cursor:default}
#page::-webkit-scrollbar{width:1rem}
#page::-webkit-scrollbar-track{background:var(--silver)}
#page::-webkit-scrollbar-thumb{background:var(--silver);border:2px outset var(--silverLight)}

a{color:var(--link);text-decoration:underline;cursor:pointer}
a.on{color:#CC0000;font-weight:bold;text-decoration:none}

h1{font-size:2.1rem;color:var(--navy);text-align:center;letter-spacing:.05em}
.slogan{text-align:center;font-style:italic;font-size:.95rem;margin-top:.1rem}
marquee{display:block;color:#CC0000;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.85rem;margin:.4rem 0}
hr{border:none;border-top:1px solid #808080;margin:.5rem 0}

table{border-collapse:collapse}
.navtbl{width:100%;background:#efefef;border:1px solid #808080;margin:.3rem 0 .7rem}
.navtbl td{padding:.35rem .4rem;text-align:center;font-family:Arial,Helvetica,sans-serif;font-size:.85rem}

.itemtbl{width:100%;border:1px solid #808080}
.itemtbl th{background:#c0c0c0;border:1px solid #808080;padding:.3rem .5rem;font-family:Arial,Helvetica,sans-serif;font-size:.85rem;text-align:left}
.itemtbl td{border:1px solid #a0a0a0;padding:.28rem .5rem;font-size:.92rem}
.itemtbl tr.alt td{background:#f2f2f2}
.itemtbl tr.cathead td{background:var(--navy);color:#fff;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.85rem;letter-spacing:.04em}
.prixtd{text-align:right;white-space:nowrap;font-family:'Courier New',monospace;font-weight:bold}

button{font-family:Tahoma,Arial,sans-serif;font-size:.8rem;color:#000;background:var(--silver);border:2px outset var(--silverLight);padding:.15rem .6rem;cursor:pointer}
button:active{border-style:inset}
button.big{font-size:.95rem;font-weight:bold;padding:.35rem .8rem;width:100%}

.carttbl{width:100%;border:2px solid var(--navy);background:#ffffcc}
.carttbl td.hd{background:var(--navy);color:#fff;font-family:Arial,Helvetica,sans-serif;font-weight:bold;padding:.35rem .5rem;font-size:.9rem}
.carttbl td{padding:.25rem .45rem;font-size:.88rem}
.cartline td{border-bottom:1px dotted #808080}
.qtylnk{font-family:'Courier New',monospace;font-weight:bold;text-decoration:none;color:var(--link)}
.tot{font-weight:bold;color:#CC0000;font-size:1rem;text-align:right;font-family:'Courier New',monospace}
.err{display:none;color:#CC0000;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.8rem;text-align:center;padding:.3rem 0;animation:blink 1s step-start infinite}
.err.show{display:block}
@keyframes blink{50%{opacity:0}}

.footer{text-align:center;font-family:Arial,Helvetica,sans-serif;font-size:.72rem;color:#555;margin-top:.8rem}
.counter{display:inline-block;background:#000;color:#00FF00;font-family:'Courier New',monospace;font-weight:bold;padding:.1rem .4rem;letter-spacing:.15em;border:1px solid #808080}
.constr{background:repeating-linear-gradient(45deg,#ffd700,#ffd700 .6rem,#000 .6rem,#000 1.2rem);color:#fff;text-align:center;font-family:Arial,Helvetica,sans-serif;font-weight:bold;font-size:.8rem;padding:.15rem;margin-top:.6rem}
.constr span{background:#fff;color:#000;padding:0 .5rem}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="titlebar">
    <span class="tt" id="ttl">Commande fournisseur - Microsoft Internet Explorer</span>
    <div class="winbtn" onclick="uiClose()">_</div>
    <div class="winbtn" onclick="uiClose()">X</div>
  </div>
  <div id="menubar"><span>Fichier</span><span>Edition</span><span>Affichage</span><span>Favoris</span><span>Outils</span><span>?</span></div>
  <div id="addrbar"><span>Adresse</span><div class="url" id="url"></div><button onclick="uiClose()">OK</button></div>
  <div id="page">
    <h1 id="siteName"></h1>
    <div class="slogan" id="siteSlogan"></div>
    <marquee scrollamount="5" id="mq"></marquee>
    <hr>
    <table class="navtbl"><tr><td id="nav"></td></tr></table>
    <table width="100%"><tr>
      <td valign="top" style="padding-right:.8rem"><div id="items"></div></td>
      <td valign="top" width="34%"><div id="cart"></div></td>
    </tr></table>
    <div class="constr"><span>&#9888; Merci de respecter les lois en vigueur pour toute vente d'arme &agrave; feu &#9888;</span></div>
    <div class="footer">
      &copy; 1997-2026 <span id="siteName2"></span> &mdash; Meilleur affichage en 800x600 avec Internet Explorer 5.0<br>
      Vous &ecirc;tes le visiteur n&deg; <span class="counter" id="counter">000000</span> &mdash; webmaster@armurerie-easyrp.fr
    </div>
  </div>
</div>
<script>
var DATA = __PAYLOAD__;
var CART = {};   // id -> quantité
var CUR = 'ALL';

function snd(k){ try{ gmod.PlaySound(k); }catch(e){} }
function esc(s){ return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function fmt(n){ return DATA.moneyPrefix + String(n).replace(/\B(?=(\d{3})+(?!\d))/g,','); }

function uiClose(){ snd('click'); try{ gmod.Close(); }catch(e){} }

function setCat(i){ CUR = (i < 0) ? 'ALL' : DATA.cats[i]; snd('click'); renderNav(); renderItems(); }

function renderNav(){
    var h = '[ <a class="' + (CUR === 'ALL' ? 'on' : '') + '" onclick="setCat(-1)">Tout</a> ]';
    for (var i = 0; i < DATA.cats.length; i++){
        var c = DATA.cats[i];
        h += ' | [ <a class="' + (CUR === c ? 'on' : '') + '" onclick="setCat(' + i + ')">' + esc(c) + '</a> ]';
    }
    document.getElementById('nav').innerHTML = h;
}

function itemRow(it, alt){
    return '<tr class="' + (alt ? 'alt' : '') + '"><td>' + esc(it.name) + '</td>'
         + '<td class="prixtd">' + fmt(it.price) + '</td>'
         + '<td align="center"><button onclick="addCart(\'' + it.id + '\')">Ajouter au panier &gt;&gt;</button></td></tr>';
}

function renderItems(){
    var h = '<table class="itemtbl"><tr><th>Article</th><th style="text-align:right">Prix unitaire</th><th></th></tr>';

    if (CUR === 'ALL'){
        // Un seul en-tête par catégorie, même si les articles arrivent dans le désordre
        for (var c = 0; c < DATA.cats.length; c++){
            var cat = DATA.cats[c], rows = '', alt = false;
            for (var i = 0; i < DATA.items.length; i++){
                if (DATA.items[i].cat !== cat) continue;
                rows += itemRow(DATA.items[i], alt); alt = !alt;
            }
            if (rows) h += '<tr class="cathead"><td colspan="3">&raquo; ' + esc(cat) + '</td></tr>' + rows;
        }
    } else {
        var alt2 = false;
        for (var j = 0; j < DATA.items.length; j++){
            if (DATA.items[j].cat !== CUR) continue;
            h += itemRow(DATA.items[j], alt2); alt2 = !alt2;
        }
    }

    h += '</table>';
    document.getElementById('items').innerHTML = h;
}

function itemMax(it){ return (it && it.max) ? it.max : DATA.maxPerItem; }

function addCart(id){ modCart(id, 1); }
function modCart(id, d){
    snd('click');
    var max = itemMax(itemById(id));
    var q = (CART[id] || 0) + d;
    var over = q > max;
    if (over) q = max;
    if (q <= 0){ delete CART[id]; } else { CART[id] = q; }
    renderCart();
    if (over) showErr('Maximum ' + max + ' par article !');
}
function delCart(id){ snd('click'); delete CART[id]; renderCart(); }
function clearCart(){ snd('click'); CART = {}; renderCart(); }

// units = articles comptés dans le quota (cnt 0 = munitions, hors quota)
// pieces = tout ce qui est dans le panier
function cartTotals(){
    var units = 0, pieces = 0, price = 0;
    for (var id in CART){
        var it = itemById(id);
        if (!it) continue;
        if (it.cnt !== 0) units += CART[id];
        pieces += CART[id];
        price += CART[id] * it.price;
    }
    return { units: units, pieces: pieces, price: price };
}
function itemById(id){
    for (var i = 0; i < DATA.items.length; i++){ if (DATA.items[i].id === id) return DATA.items[i]; }
    return null;
}

var errTimer = null;
function showErr(msg){
    var el = document.getElementById('err');
    if (!el) return;
    el.innerHTML = esc(msg); el.classList.add('show');
    if (errTimer) clearTimeout(errTimer);
    errTimer = setTimeout(function(){ el.classList.remove('show'); }, 3000);
}

function renderCart(){
    var t = cartTotals();
    var h = '<table class="carttbl" width="100%">'
          + '<tr><td class="hd" colspan="4">VOTRE PANIER (' + t.units + '/' + DATA.maxTotalUnits + ')</td></tr>';
    var has = false;
    for (var id in CART){
        var it = itemById(id);
        if (!it) continue;
        has = true;
        h += '<tr class="cartline"><td>' + esc(it.name) + '</td>'
           + '<td nowrap align="center"><a class="qtylnk" onclick="modCart(\'' + id + '\',-1)">[-]</a> <b>' + CART[id] + '</b> <a class="qtylnk" onclick="modCart(\'' + id + '\',1)">[+]</a></td>'
           + '<td class="prixtd">' + fmt(it.price * CART[id]) + '</td>'
           + '<td><a class="qtylnk" onclick="delCart(\'' + id + '\')" style="color:#CC0000">[X]</a></td></tr>';
    }
    if (!has) h += '<tr><td colspan="4" align="center" style="padding:.8rem"><i>(votre panier est vide)</i></td></tr>';
    h += '<tr><td colspan="2"><b>TOTAL :</b></td><td class="tot" colspan="2">' + fmt(t.price) + '</td></tr>'
       + '<tr><td colspan="4"><div class="err" id="err"></div>'
       + '<button class="big" onclick="submitOrder()">&#10003; PASSER LA COMMANDE</button><br><br>'
       + '<button style="width:100%" onclick="clearCart()">Vider le panier</button></td></tr>'
       + '</table>';
    document.getElementById('cart').innerHTML = h;
}

function submitOrder(){
    snd('click');
    var t = cartTotals();
    if (t.pieces <= 0) return showErr('Votre panier est vide !');
    if (t.units > DATA.maxTotalUnits) return showErr('Maximum ' + DATA.maxTotalUnits + ' articles par commande (munitions non comptées) !');
    var lines = [];
    for (var id in CART) lines.push({ id: id, qty: CART[id] });
    try{ gmod.Order(JSON.stringify(lines)); }catch(e){}
}

// Init
document.getElementById('siteName').innerHTML = esc(DATA.siteName);
document.getElementById('siteName2').innerHTML = esc(DATA.siteName);
document.getElementById('siteSlogan').innerHTML = esc(DATA.siteSlogan);
document.getElementById('url').innerHTML = esc(DATA.siteURL);
document.getElementById('mq').innerHTML = '&#9733;&#9733;&#9733; Bienvenue ' + esc(DATA.player) + ' !!! Promotions toute l\'ann&eacute;e sur les fusils d\'assaut !!! Livraison imm&eacute;diate en caisse s&eacute;curis&eacute;e !!! &#9733;&#9733;&#9733;';
document.getElementById('counter').innerHTML = String(Math.floor(100000 + Math.random() * 899999));
renderNav(); renderItems(); renderCart();
try{ gmod.Ready(); }catch(e){}
</script>
</body>
</html>]==]

MKGunS.tRegisterUI = MKGunS.tRegisterUI or {}

-- Le payload (catalogue, prix, limites, habillage) est construit par le SERVEUR
-- et reçu à l'ouverture : une modification de sh_config.lua suivie de
-- "mkguns_reload" est prise en compte sans reconnexion ni redémarrage.
function MKGunS:OpenRegisterMenu(eEntity, sPayload)

    local tUI = self.tRegisterUI
    if IsValid(tUI.vFrame) then return end
    if not isstring(sPayload) or sPayload == "" then return end

    -- Client 32 bits : version Lua (cl_register_lua.lua), le DHTML épuise la mémoire
    if SunsetUI and SunsetUI.UseLua() and self.OpenRegisterMenuLua then return self:OpenRegisterMenuLua(eEntity, sPayload) end

    tUI.eEntity = eEntity

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then MKGunS:CloseRegisterMenu() end
    end
    function vFrame:Think()
        -- Ferme le menu si la caisse disparaît ou si on s'éloigne trop
        local eRegister = MKGunS.tRegisterUI.eEntity
        if not IsValid(eRegister) or LocalPlayer():GetPos():DistToSqr(eRegister:GetPos()) > MKGunS.Config.Distance3D2D then
            MKGunS:CloseRegisterMenu()
        end
    end
    tUI.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    tUI.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() MKGunS:CloseRegisterMenu() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tUISounds[sKey] then surface.PlaySound(tUISounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)
    vHTML:AddFunction("gmod", "Order", function(sJson)

        local tLines = util.JSONToTable(tostring(sJson or "")) or {}
        local eRegister = MKGunS.tRegisterUI.eEntity
        if not IsValid(eRegister) then return end

        local iCount = math.min(#tLines, 32)

        net.Start("MKGunS:Register:Order")
            net.WriteEntity(eRegister)
            net.WriteUInt(iCount, 8)
            for i = 1, iCount do
                local t = tLines[i]
                net.WriteString(tostring(t.id or ""))
                net.WriteUInt(math.Clamp(math.floor(tonumber(t.qty) or 0), 0, 255), 8)
            end
        net.SendToServer()

    end)

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sPayload end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()

end

function MKGunS:CloseRegisterMenu()

    local tUI = self.tRegisterUI
    if IsValid(tUI.vFrame) then
        -- Menu Lua (32 bits) : fermeture animée du kit SunsetUI
        if tUI.vFrame.bSUI then tUI.vFrame:Close() else tUI.vFrame:Remove() end
    end
    tUI.vFrame = nil
    tUI.vHTML = nil
    tUI.eEntity = nil

end

net.Receive("MKGunS:Register:Open", function()
    local eEntity = net.ReadEntity()
    MKGunS:OpenRegisterMenu(eEntity, net.ReadString())
end)

net.Receive("MKGunS:Register:Result", function()
    if net.ReadBool() then
        MKGunS:CloseRegisterMenu()
    end
end)

-- Contenu d'une caisse de livraison (affiché sur le papier 3D2D de la caisse)
net.Receive("MKGunS:Register:CrateInfo", function()
    local eCrate = net.ReadEntity()
    local tContents = util.JSONToTable(net.ReadString()) or {}
    local tPaper = util.JSONToTable(net.ReadString() or "") or nil
    if IsValid(eCrate) then
        eCrate.tContents = tContents
        eCrate.tPaper = tPaper -- placement envoyé par le serveur (réglable à chaud)
    end
end)

-- La config a été rechargée : les caisses redemandent leurs infos au serveur
net.Receive("MKGunS:Register:Refresh", function()
    for _, eCrate in ipairs(ents.FindByClass("mkguns_deliverycrate")) do
        eCrate.tContents = nil
        eCrate.tPaper = nil
        eCrate.iNextRequest = 0
    end
end)

