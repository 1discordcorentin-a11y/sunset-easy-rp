-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/sunseteasy_promo/cl_list.lua
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    cl_list.lua : liste des entites de promo de la map (touche R du tool).

    Meme bande DHTML a droite que le menu d'edition. Chaque entree :
    titre, modele, distance, et les boutons Modifier / Y aller / Supprimer
    (suppression armee en deux clics comme dans le menu).
]]--

SunsetPromo = SunsetPromo or {}

local PANEL_W = 430

local HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
:root{
	--tx:#eef0ff;--tx2:#9aa0c3;--tx3:#6e7494;
	--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.16);
	--surf:rgba(255,255,255,.04);--surf2:rgba(255,255,255,.08);
	--g1:#ffb155;--g2:#ff7a48;--g3:#ff4d6d;--red:#ff5d6c;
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

#content{flex:1;overflow-y:auto;padding:14px 18px;}
#content::-webkit-scrollbar{width:7px;}
#content::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:4px;}

.item{background:var(--surf);border:1px solid var(--line);border-radius:12px;
	padding:11px 13px;margin-bottom:10px;}
.ihead{display:flex;align-items:baseline;justify-content:space-between;gap:10px;}
.ititle{font-size:13px;font-weight:800;color:var(--g1);word-break:break-word;}
.idist{font-size:10.5px;color:var(--tx3);font-weight:700;flex:0 0 auto;}
.imodel{font-family:Consolas,monospace;font-size:10px;color:var(--tx3);
	margin-top:4px;word-break:break-all;line-height:1.4;}
.ibtns{display:flex;gap:6px;margin-top:9px;}
.ibtn{flex:1;text-align:center;padding:7px 6px;border-radius:8px;font-size:11px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:rgba(0,0,0,.22);
	transition:.12s;user-select:none;}
.ibtn:hover{border-color:var(--g2);color:#fff;}
.ibtn.danger{color:var(--red);border-color:rgba(255,93,108,.35);}
.ibtn.danger:hover,.ibtn.danger.arm{background:var(--red);color:#fff;border-color:transparent;}

.empty{text-align:center;color:var(--tx3);font-size:12px;line-height:1.6;padding:30px 10px;}
#foot{flex:0 0 auto;padding:12px 18px 14px;border-top:1px solid var(--line);
	background:rgba(6,8,18,.55);}
.hint{font-size:10.5px;color:var(--tx3);text-align:center;line-height:1.45;}
</style></head>
<body>
<div id="app">
	<div id="head">
		<div>
			<h1>PROMO BOUTIQUE</h1>
			<div class="sub" id="subtitle">Liste des entites</div>
		</div>
		<div id="close">X</div>
	</div>
	<div id="content"></div>
	<div id="foot">
		<div class="hint">Modifier ouvre le menu de reglage sur place.<br>
			Y aller te teleporte devant l'entite.</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}

function makeItem(it){
	var card=el('div','item');
	var head=el('div','ihead');
	head.appendChild(el('div','ititle',esc(it.title||'(sans titre)')));
	head.appendChild(el('div','idist',it.dist+' m'));
	card.appendChild(head);
	card.appendChild(el('div','imodel',esc(it.model)));

	var btns=el('div','ibtns');
	var bEdit=el('div','ibtn','Modifier');
	bEdit.onclick=function(){gmod.listaction('edit',it.pid);};
	var bGoto=el('div','ibtn','Y aller');
	bGoto.onclick=function(){gmod.listaction('goto',it.pid);};
	var bDel=el('div','ibtn danger','Supprimer');
	var armed=false,tmr=null;
	bDel.onclick=function(){
		if(!armed){
			armed=true;bDel.classList.add('arm');bDel.textContent='Confirmer ?';
			tmr=setTimeout(function(){armed=false;bDel.classList.remove('arm');bDel.textContent='Supprimer';},3000);
			return;
		}
		clearTimeout(tmr);
		gmod.listaction('delete',it.pid);
	};
	btns.appendChild(bEdit);btns.appendChild(bGoto);btns.appendChild(bDel);
	card.appendChild(btns);
	return card;
}

function render(){
	var c=document.getElementById('content');
	c.innerHTML='';
	document.getElementById('subtitle').textContent=
		'Liste des entites ('+P.items.length+')';
	if(!P.items.length){
		c.appendChild(el('div','empty','Aucune entite de promo sur cette map.<br>'+
			'Clic gauche avec le tool pour en placer une.'));
		return;
	}
	P.items.forEach(function(it){c.appendChild(makeItem(it));});
}

document.getElementById('close').onclick=function(){gmod.closelist();};
document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.closelist();});

window.refresh=function(p){P=p;render();};
window.closeUI=function(){document.body.classList.remove('show');};

render();
setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- =====================================================================
--  Ouverture / fermeture
-- =====================================================================

function SunsetPromo.CloseList()
    local pnl = SunsetPromo.ListMenu
    if not IsValid(pnl) then return end
    -- Version Lua (32 bits) : glissement vers la droite puis Remove
    if pnl.SlideOut then pnl:SlideOut() return end
    pnl:QueueJavascript("if(window.closeUI)closeUI()")
    timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
end

local function buildPayload(tItems)
    -- distance + tri du plus proche au plus loin (1 m ~ 52.5 unites Source)
    local vMe = LocalPlayer():GetPos()
    for _, it in ipairs(tItems) do
        it.dist = math.Round(vMe:Distance(Vector(it.x, it.y, it.z)) / 52.5)
    end
    table.sort(tItems, function(a, b) return a.dist < b.dist end)
    return { items = tItems }
end

-- =====================================================================
--  VERSION LUA (clients 32 bits)
--  Le DHTML lance un navigateur Chromium : en 32 bits il epuise la memoire
--  du jeu -> crash. Meme liste en VGUI (kit SunsetUI), meme net
--  "SunsetPromo_ListAction". La bande vient de SunsetPromo.LuaPanel
--  (cl_menu.lua, charge avant ce fichier).
-- =====================================================================

local function sendListAction(sCmd, sPid)
    net.Start("SunsetPromo_ListAction")
        net.WriteString(tostring(sCmd))
        net.WriteString(tostring(sPid))
    net.SendToServer()
end

-- Carte d'une entite : titre, distance, modele, 3 boutons
local function listCardLua(vParent, it)
    local SUI = SunsetUI
    local C = SUI.Col
    local F = SunsetPromo.LuaFont
    local iPad = SUI.R(0.65)
    local iBtnH = SUI.R(1.8)
    local iTitleH = draw.GetFontHeight(F("b"))
    local iModelH = draw.GetFontHeight(F("s"))

    local sTitle = tostring(it.title or "")
    if sTitle == "" then sTitle = "(sans titre)" end
    local sDist = tostring(it.dist or 0) .. " m"
    local sModel = tostring(it.model or "")
    local sPid = tostring(it.pid or "")

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.5))
    v:SetTall(iPad + iTitleH + SUI.R(0.2) + iModelH + SUI.R(0.5) + iBtnH + iPad)
    v:DockPadding(iPad, 0, iPad, iPad)

    function v:Paint(w)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, self:GetTall(), C.CardO, C.StrokeO)
        local iDistW = draw.SimpleText(sDist, F("sb"), w - iPad, iPad + iTitleH / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SUI.Ellipsis(sTitle, F("b"), w - iPad * 2 - iDistW - SUI.R(0.5)), F("b"), iPad, iPad, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(SUI.Ellipsis(sModel, F("s"), w - iPad * 2), F("s"), iPad, iPad + iTitleH + SUI.R(0.2), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vBtns = SunsetPromo.LuaButtonRow(v, iBtnH)
    vBtns:Dock(BOTTOM)

    local vEdit = vBtns:Add("SUI.Button")
    vEdit:SetStyle("ghost")
    vEdit:SetFontSize(0.78)
    vEdit:SetLabel("Modifier")
    function vEdit:DoClick() sendListAction("edit", sPid) end

    local vGoto = vBtns:Add("SUI.Button")
    vGoto:SetStyle("ghost")
    vGoto:SetFontSize(0.78)
    vGoto:SetLabel("Y aller")
    function vGoto:DoClick() sendListAction("goto", sPid) end

    local vDel = vBtns:Add("SUI.Button")
    vDel:SetStyle("danger")
    vDel:SetFontSize(0.78)
    SunsetPromo.LuaArmButton(vDel, "Supprimer", "Confirmer ?", function()
        sendListAction("delete", sPid)
    end)
    return v
end

local function fillListLua(pnl, payload)
    local SUI = SunsetUI
    local tItems = payload.items or {}
    pnl:SetSub("Liste des entités (" .. #tItems .. ")")

    local vScroll = pnl.vScroll
    vScroll:Clear()
    if #tItems == 0 then
        local vEmpty = SUI.EmptyPanel(vScroll, "box", "Aucune entité de promo sur cette map.", "Clic gauche avec le tool pour en placer une.")
        vEmpty:Dock(TOP)
        vEmpty:SetTall(SUI.R(12))
        return
    end
    for _, it in ipairs(tItems) do
        listCardLua(vScroll, it)
    end
end

local function openListLua(payload)
    local SUI = SunsetUI

    -- deja ouverte -> simple rafraichissement sur place (sans re-animer)
    local pnl = SunsetPromo.ListMenu
    if IsValid(pnl) and pnl.SlideOut and not pnl.bClosing then
        fillListLua(pnl, payload)
        return
    end
    if IsValid(pnl) then pnl:Remove() end

    -- cl_menu.lua absent ou ancien : pas de bande Lua disponible
    if not SunsetPromo.LuaPanel then
        chat.AddText(Color(255, 122, 72), "[Sunset] ", color_white, "Liste des promos indisponible (cl_menu.lua non chargé).")
        return
    end

    pnl = SunsetPromo.LuaPanel("PROMO BOUTIQUE", "Liste des entités")
    SunsetPromo.ListMenu = pnl

    local vHint = SunsetPromo.LuaText(pnl.vFoot, "Modifier ouvre le menu de réglage sur place.\nY aller te téléporte devant l'entité.", "s", SUI.Col.Muted2, true)
    vHint:DockMargin(0, 0, 0, 0)

    function pnl:OnRemoved()
        if SunsetPromo.ListMenu == self then SunsetPromo.ListMenu = nil end
    end

    fillListLua(pnl, payload)
end

local function openList(tItems)
    -- rouvrir la liste ferme le menu d'edition (ce qui annule la session
    -- serveur via son OnRemove, comme une fermeture manuelle)
    if IsValid(SunsetPromo.Menu) then SunsetPromo.Menu:Remove() end

    -- Client 32 bits (SunsetUI) : le DHTML épuise la mémoire -> crash.
    -- Même liste en Lua (VGUI).
    if SunsetUI and SunsetUI.UseLua() then
        openListLua(buildPayload(tItems))
        return
    end

    local payload = buildPayload(tItems)
    local json = string.gsub(util.TableToJSON(payload), "</", "<\\/")

    -- deja ouverte -> simple rafraichissement sans re-animer
    if IsValid(SunsetPromo.ListMenu) then
        SunsetPromo.ListMenu:QueueJavascript("if(window.refresh)refresh(" .. json .. ")")
        return
    end

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(PANEL_W, ScrH())
    pnl:SetPos(ScrW() - PANEL_W, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetPromo.ListMenu = pnl

    pnl:AddFunction("gmod", "listaction", function(sCmd, sPid)
        net.Start("SunsetPromo_ListAction")
            net.WriteString(tostring(sCmd))
            net.WriteString(tostring(sPid))
        net.SendToServer()
    end)

    pnl:AddFunction("gmod", "closelist", function()
        SunsetPromo.CloseList()
    end)

    pnl.OnRemove = function(self)
        if SunsetPromo.ListMenu == self then SunsetPromo.ListMenu = nil end
    end
end

net.Receive("SunsetPromo_List", function()
    local tItems = util.JSONToTable(net.ReadString()) or {}
    openList(tItems)
end)

