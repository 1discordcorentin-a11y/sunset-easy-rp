-- oink.industries
-- lua source: addons/opti_sunset_characterscreator/lua/sunset_characterscreator/client/cl_network.lua
-- When a player want to open the character menu
net.Receive("SCC:OpenMenu", function(_, pPlayer)

    local iAction = net.ReadUInt(8)

    if iAction == 1 then -- Open the character menu
        
        local tTable, bBool = net.ReadTable(), net.ReadBool()
		SCC:OpenMainMenu(tTable, bBool or false)

    elseif iAction == 2 then -- Close the character menu
        if IsValid(SCC.vMainMenu) then
            -- Anim de fermeture JS + fondu Lua, puis suppression du panel.
            -- (référence locale: SCC.vMainMenu peut avoir été remplacé entre temps)
            local vMenu = SCC.vMainMenu
            if IsValid(vMenu.vHTML) then
                vMenu.vHTML:QueueJavascript("window.SCCClose && SCCClose();")
            elseif vMenu.SCCClose then
                -- Menu Lua (clients 32 bits) : rend la main au joueur
                -- tout de suite, le fondu ci-dessous fait l'animation
                vMenu:SCCClose()
            end
            vMenu:AlphaTo(0, 0.3, 0, function()
                if IsValid(vMenu) then vMenu:Remove() end
            end)
        end
    end
    
end)

-- ===========================================================================
-- Pop-up « Mise à jour » (13/12/2026)
-- Une fois par connexion, 2 s après le choix du personnage (SCC:CharId passe
-- de 0 à un numéro), sauf si le joueur a déjà cliqué « Passer » pour cette
-- version (cookie sur son PC). Échap = il revient à la prochaine connexion.
-- 64 bits : DHTML. 32 bits : même fenêtre en Lua (le DHTML les fait planter).
-- Placé ici (fichier déjà chargé) pour partir en lua refresh, sans reboot.
-- « Ce que tu as raté » : sous la dernière version, le pop-up montre aussi toutes celles sorties
-- depuis le dernier « Passer » du joueur (toutes s'il n'a jamais cliqué).
-- Prochaine mise à jour : ajouter UN bloc en haut de M.Versions ci-dessous et donner à l'ancien
-- son adresse (Lien). Ne pas retirer les anciens : ce sont eux qui servent au rattrapage.
-- Console : sunset_maj (rouvrir), sunset_maj_oublier (effacer « Passer »),
--           sunset_maj_oublier 2.05 (faire comme si la dernière vue était la 2.05).
-- Source de la maquette : Dev EasyRP/_outils/maj_popup
-- ===========================================================================
do
    SunsetMaj = SunsetMaj or {}
    local M = SunsetMaj

    local SITE = "https://sunsetgames.fr/patchnote_easyrp/"
    M.Logo = "https://i.imgur.com/o0W9WLl.png"

    -- La plus récente en premier. Num : des chiffres à comparer (2.06 < 2.07 < 2.10).
    -- Img : dossier des vignettes ; Fond : image de gauche, en jpg (le Lua 32 bits ne lit pas le webp).
    M.Versions = {
        {
            Num = "2.07", Date = "16 décembre 2026", Lien = SITE,
            Img = SITE .. "img/207/", Fond = SITE .. "img/207/popup.jpg",
            Intro = "Une villa sur son île, un métier rien qu'à toi et une nouvelle arène. Tout le détail est dans le patchnote.",
            Cases = {
                { "pop-villa.webp",  "Les villas",        "Une piscine, une île, et rien que ton groupe dedans." },
                { "pop-essai.webp",  "Essai gratuit",     "15 minutes offertes, puis location à la semaine." },
                { "pop-soiree.webp", "Soirée à la villa", "Billard, fléchettes, arcade, bar et mode soirée." },
                { "pop-radio.webp",  "Télé et radios",    "YouTube et 12 radios, avec le même son pour tous." },
                { "pop-job.webp",    "Job perso",         "Ton métier à toi : nom, skin, armes et paie." },
                { "pop-arene.webp",  "Arène de Noël",     "La Zone GF devient un marché de Noël enneigé." },
            },
            Aussi = "des peines de prison mieux enregistrées, des accessoires mieux affichés et moins de petits gels.",
        },
        {
            Num = "2.06", Date = "15 décembre 2026", Lien = SITE .. "2.06/",
            Img = SITE .. "img/206/", Fond = SITE .. "img/206/popup.jpg",
            Cases = {
                { "pop-easybuild.webp", "EasyBuild",           "Construis en deux clics. VIP Diamant et Légendaire." },
                { "pop-objets.webp",    "Objets animés",       "20 objets 3D à la place des PNJ de service." },
                { "pop-coffre.webp",    "Coffre de la banque", "Porte blindée et infos du braquage à l'écran." },
                { "pop-vote.webp",      "Élection du maire",   "Le vote, avec la photo Steam des candidats." },
                { "pop-neige.webp",     "Neige en ville",      "Elle s'entasse le long des trottoirs." },
                { "pop-qualite.webp",   "Qualité des effets",  "4 niveaux, de Basse à Ultra, dans le F6." },
            },
            Aussi = "le tazer suit la même règle avec les armes récentes, et un message te prévient quand ton VIP se termine.",
        },
        {
            Num = "2.05", Date = "13 décembre 2026", Lien = SITE .. "2.05/",
            Img = SITE .. "img/", Fond = SITE .. "img/partage.jpg",
            Cases = {
                { "hud-epure.webp",    "Nouveau HUD",      "Plus léger, sans fond. 6 styles au choix dans le F6." },
                { "caisse.webp",       "36 couteaux CS",   "Et une caisse qui ne donne jamais deux fois le même." },
                { "f6-menu.webp",      "Menu F6 refait",   "Tes réglages gardés d'une connexion à l'autre." },
                { "reroll-canon.webp", "Le Reroll",        "Améliore tes armes dans la boutique F1." },
                { "residence-1.webp",  "Résidence Sunset", "Un logement sur le toit de la banque." },
                { "hd-1-apres.webp",   "Rockford en HD",   "Premier aperçu : routes et trottoirs refaits." },
            },
            Aussi = "recul des armes revu, police rééquipée, filtres photo, l'hiver en ville et plein de corrections.",
        },
    }
    M.Version = M.Versions[1].Num

    local COOKIE = "sunset_maj_passee"

    -- Les versions à montrer et le titre du rattrapage (nil s'il n'a rien raté)
    function M:AMontrer()
        local iVue = tonumber(cookie.GetString(COOKIE, "")) or 0
        local sTitre = "Ce que tu as raté"
        if iVue == 0 then
            sTitre = "Ce que tu as peut-être raté"           -- jamais cliqué « Passer » : on ne sait pas
        elseif iVue >= tonumber(self.Version) then
            iVue, sTitre = 0, "Les mises à jour précédentes" -- rouvert à la main avec sunset_maj
        end
        local t = {}
        for i, v in ipairs(self.Versions) do
            if i == 1 or tonumber(v.Num) > iVue then t[#t + 1] = v end
        end
        return t, #t > 1 and sTitre or nil
    end

    local function Liste(t)
        local tNoms = {}
        for i = 2, #t do tNoms[#tNoms + 1] = "V" .. t[i].Num end
        return table.concat(tNoms, ", ")
    end

    -- -----------------------------------------------------------------------
    -- Version HTML (64 bits)
    -- -----------------------------------------------------------------------
    local HTML = [==[<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Inter+Tight:wght@600;700;800&family=JetBrains+Mono:wght@500;600&display=swap" rel="stylesheet">
<style>
:root{--bg:#0e1014;--bg2:#14171c;--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.14);--text:#eceef1;--muted:#8d939d;--soft:#b9bec6;--accent:#ff6a2b;--accent2:#ffae5c}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;font-family:Inter,"Segoe UI",Arial,sans-serif;color:var(--text);-webkit-font-smoothing:antialiased;user-select:none}
.scene{position:fixed;top:0;right:0;bottom:0;left:0;display:flex;align-items:center;justify-content:center;zoom:{{ZOOM}}}
.carte{width:1000px;height:{{HAUT}}px;display:flex;border-radius:14px;overflow:hidden;background:var(--bg);border:1px solid var(--line2);box-shadow:0 30px 80px rgba(0,0,0,.6);animation:entree .35s cubic-bezier(.2,.8,.2,1) both}
@keyframes entree{from{opacity:0;transform:translateY(14px) scale(.98)}to{opacity:1;transform:none}}
.gauche{position:relative;width:360px;flex:none;background:#000;overflow:hidden}
.gauche>.fond{position:absolute;z-index:0;top:0;right:0;bottom:0;left:0;background-position:center;background-size:cover;opacity:0;transition:opacity .35s}
.gauche>.fond.on{opacity:1}
.gauche::after{content:"";position:absolute;top:0;right:0;bottom:0;left:0;background:linear-gradient(180deg,rgba(8,9,11,.35) 0%,rgba(8,9,11,.15) 35%,rgba(8,9,11,.92) 78%,#0e1014 100%)}
.gauche>*{position:relative;z-index:1}
.logo{position:absolute;top:22px;left:24px;height:78px;filter:drop-shadow(0 2px 8px rgba(0,0,0,.45))}
.version{position:absolute;left:28px;right:28px;bottom:30px}
.version .mini{font:600 12px/1 "JetBrains Mono",monospace;letter-spacing:.18em;color:var(--accent2);text-transform:uppercase}
.version .num{font:800 104px/.9 "Inter Tight",Inter,sans-serif;letter-spacing:-.04em;margin:12px 0 10px;background:linear-gradient(180deg,#fff 30%,#ffd2b3);-webkit-background-clip:text;color:transparent}
.version .num span{color:var(--accent);-webkit-text-fill-color:var(--accent)}
.version .date{font:500 14px/1.3 Inter,sans-serif;color:var(--soft)}
.puces{display:flex;flex-wrap:wrap;gap:8px;margin-top:18px}
.puces button{font:600 13px/1 "Inter Tight",Inter,sans-serif;color:var(--soft);background:rgba(14,16,20,.7);border:1px solid var(--line2);border-radius:99px;padding:8px 13px;cursor:pointer;transition:border-color .15s,color .15s,background .15s}
.puces button:hover{border-color:rgba(255,255,255,.35);color:#fff}
.puces button.on{background:var(--accent);border-color:var(--accent);color:#14080a}
.droite{flex:1;min-width:0;display:flex;flex-direction:column;padding:0 0 26px}
.defile{flex:1;min-height:0;overflow-x:hidden;overflow-y:auto;position:relative;padding:32px 36px 4px}
.defile::-webkit-scrollbar{width:8px}
.defile::-webkit-scrollbar-track{background:transparent}
.defile::-webkit-scrollbar-thumb{background:rgba(255,255,255,.16);border-radius:8px}
.defile::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.3)}
.rate{display:flex;align-items:center;gap:14px;margin:56px 0 4px;font:700 25px/1.15 "Inter Tight",Inter,sans-serif;letter-spacing:-.02em;color:var(--accent2)}
.rate::after{content:"";flex:1;height:1px;background:var(--line2)}
.tv{display:flex;align-items:baseline;gap:12px;padding-top:20px}
.tv b{font:700 21px/1 "Inter Tight",Inter,sans-serif}
.tv span{font-size:13px;color:var(--muted)}
.tv a{margin-left:auto;font-size:13px;font-weight:600;color:var(--accent2);cursor:pointer}
.tv a:hover{text-decoration:underline}
.ancien .grille{margin:12px 0 11px}
.ancien:last-child{padding-bottom:18px}
.saut{display:flex;align-items:center;gap:10px;margin:8px 36px 0;padding:12px 16px;border-radius:9px;border:1px solid rgba(255,106,43,.4);background:rgba(255,106,43,.1);color:var(--text);font:600 14px/1.2 Inter,sans-serif;cursor:pointer;text-align:left;transition:background .15s}
.saut:hover{background:rgba(255,106,43,.2)}
.saut span{color:var(--soft);font-weight:500}
.saut i{margin-left:auto;font-style:normal;color:var(--accent2)}
.kicker{display:flex;align-items:center;gap:10px;font:600 12px/1 "JetBrains Mono",monospace;letter-spacing:.16em;color:var(--accent);text-transform:uppercase}
.kicker i{width:8px;height:8px;border-radius:50%;background:var(--accent);box-shadow:0 0 0 4px rgba(255,106,43,.18)}
h1{font:700 34px/1.1 "Inter Tight",Inter,sans-serif;letter-spacing:-.02em;margin:14px 0 8px}
.intro{font-size:15px;line-height:1.5;color:var(--soft)}
.grille{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:10px 14px;margin:20px 0 14px}
.item{display:flex;gap:12px;align-items:center;padding:9px;border-radius:10px;background:var(--bg2);border:1px solid var(--line)}
.item img{width:74px;height:46px;object-fit:cover;border-radius:6px;flex:none;background:#1b1f26}
.item b{display:block;font:600 14px/1.2 Inter,sans-serif;margin-bottom:3px}
.item p{font-size:12.5px;line-height:1.35;color:var(--muted)}
.aussi{font-size:13px;line-height:1.45;color:var(--muted)}
.aussi strong{color:var(--soft);font-weight:600}
.bas{margin:14px 36px 0;display:flex;align-items:center;gap:12px}
.btn{font:600 15px/1 Inter,sans-serif;border-radius:9px;padding:14px 20px;cursor:pointer;border:1px solid transparent;transition:background .15s,border-color .15s,transform .1s}
.btn:active{transform:translateY(1px)}
.btn.lire{background:var(--accent);color:#14080a}.btn.lire:hover{background:#ff7d45}
.btn.passer{background:transparent;color:var(--text);border-color:var(--line2)}.btn.passer:hover{background:rgba(255,255,255,.06);border-color:rgba(255,255,255,.28)}
.aide{margin-left:auto;text-align:right;font-size:12px;line-height:1.5;color:var(--muted)}
.aide b{color:var(--soft);font-weight:600}
.aide kbd{font:600 11px/1 "JetBrains Mono",monospace;color:var(--soft);border:1px solid var(--line2);border-radius:4px;padding:2px 5px}
</style></head><body>
<div class="scene"><div class="carte">
<div class="gauche">{{FONDS}}<img class="logo" src="{{LOGO}}" alt="">
<div class="version"><div class="mini">Mise à jour</div><div class="num" id="num">{{NUM}}</div><div class="date" id="date">{{DATE}}</div>{{PUCES}}</div></div>
<div class="droite"><div class="defile" id="defile">
<section data-num="{{VERSION}}" data-date="{{DATE}}">
<div class="kicker"><i></i>Nouvelle mise à jour</div>
<h1>Sunset EasyRP passe en V{{VERSION}}</h1>
<p class="intro">{{INTRO}}</p>
<div class="grille">{{CASES}}</div>
<p class="aussi"><strong>Et aussi :</strong> {{AUSSI}}</p>
</section>{{ANCIENS}}</div>
{{SAUT}}
<div class="bas">
<button class="btn lire" onclick="appel('lire',1)">Lire le patchnote ↗</button>
<button class="btn passer" onclick="appel('passer')">Passer</button>
<div class="aide"><b>Passer</b> : tu ne le reverras plus.<br><kbd>Échap</kbd> : il reviendra à ta prochaine connexion.</div>
</div></div></div></div>
<script>
function appel(n,a){if(window.sunset&&sunset[n])sunset[n](a);}
(function(){
  var d=document.getElementById('defile'),s=[].slice.call(d.querySelectorAll('section')),p=[].slice.call(document.querySelectorAll('.puces button'));
  var f=[].slice.call(document.querySelectorAll('.fond')),j=document.getElementById('saut'),r=document.getElementById('rate'),ici=-1,bas=null,vise=-1,fin=0;
  function haut(i){return i===0?0:(i===1&&r?r:s[i]).offsetTop-18}
  window.aller=function(i){vise=i;clearTimeout(fin);fin=setTimeout(function(){vise=-1;suivre()},900);d.scrollTo({top:haut(i),behavior:'smooth'});montrer(i)};
  window.sauter=function(){aller(bas?0:1)};
  function montrer(n){
    if(n===ici)return;ici=n;
    document.getElementById('num').innerHTML='V'+s[n].getAttribute('data-num').replace('.','<span>.</span>');
    document.getElementById('date').textContent=s[n].getAttribute('data-date');
    p.forEach(function(b,i){b.className=i===n?'on':''});
    f.forEach(function(e,i){e.className=i===n?'fond on':'fond'});
    var b=n>0;
    if(j&&b!==bas){bas=b;j.innerHTML=b?'Revenir à la V'+s[0].getAttribute('data-num')+'<i>↑</i>':j.getAttribute('data-texte')+'<i>↓</i>'}
  }
  function suivre(){
    if(vise>=0)return;
    var y=d.scrollTop,n=0;
    s.forEach(function(e,i){if(i&&y+d.clientHeight*.4>=(i===1&&r?r:e).offsetTop)n=i});
    if(s.length>1&&y+d.clientHeight>=d.scrollHeight-4)n=s.length-1;
    montrer(n);
  }
  d.addEventListener('scroll',suivre);suivre();
})();
</script>
</body></html>]==]

    local function esc(s)
        return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
    end

    local function CasesHtml(v)
        local t = {}
        for _, c in ipairs(v.Cases) do
            t[#t + 1] = ('<div class="item"><img src="%s%s" alt=""><div><b>%s</b><p>%s</p></div></div>')
                :format(esc(v.Img), esc(c[1]), esc(c[2]), esc(c[3]))
        end
        return table.concat(t)
    end

    function M:Html(fZoom, tListe, sTitre)
        local v1 = tListe[1]
        local tFonds, tPuces, tAnciens = {}, {}, {}
        for i, v in ipairs(tListe) do
            tFonds[i] = ('<div class="fond%s" style="background-image:url(%s)"></div>'):format(i == 1 and " on" or "", esc(v.Fond))
            tPuces[i] = ('<button onclick="aller(%d)">V%s</button>'):format(i - 1, esc(v.Num))
            if i > 1 then
                tAnciens[#tAnciens + 1] = ('<section class="ancien" data-num="%s" data-date="%s"><div class="tv"><b>V%s</b><span>%s</span><a onclick="appel(\'lire\',%d)">Tout le détail ↗</a></div><div class="grille">%s</div><p class="aussi"><strong>Et aussi :</strong> %s</p></section>')
                    :format(esc(v.Num), esc(v.Date), esc(v.Num), esc(v.Date), i, CasesHtml(v), esc(v.Aussi))
            end
        end
        local sSaut, bRate = "", sTitre ~= nil
        if bRate then
            local sTexte = esc(sTitre) .. " <span>" .. esc(Liste(tListe)) .. "</span>"
            sSaut = ('<button class="saut" id="saut" onclick="sauter()" data-texte="%s">%s<i>↓</i></button>'):format(esc(sTexte), sTexte)
        end
        local tVars = {
            ZOOM = ("%.4f"):format(fZoom), HAUT = bRate and "650" or "580", LOGO = esc(self.Logo),
            NUM = "V" .. esc(v1.Num):gsub("%.", "<span>.</span>", 1), DATE = esc(v1.Date), VERSION = esc(v1.Num),
            INTRO = esc(v1.Intro), CASES = CasesHtml(v1), AUSSI = esc(v1.Aussi),
            FONDS = table.concat(tFonds), PUCES = bRate and '<div class="puces">' .. table.concat(tPuces) .. "</div>" or "",
            ANCIENS = bRate and '<div class="rate" id="rate">' .. esc(sTitre) .. "</div>" .. table.concat(tAnciens) or "",
            SAUT = sSaut,
        }
        return (HTML:gsub("{{(%u+)}}", function(k) return tVars[k] or "" end))
    end

    -- -----------------------------------------------------------------------
    -- Ouverture / fermeture
    -- -----------------------------------------------------------------------
    function M:Fermer(bPasser)
        if bPasser then cookie.Set(COOKIE, self.Version) end
        local v = self.Panel
        self.Panel = nil
        if SunsetUI and SunsetUI.PopMenu and IsValid(v) then SunsetUI.PopMenu(v) end
        if IsValid(v) then
            v.bClosing = true
            v:SetMouseInputEnabled(false)
            v:SetKeyboardInputEnabled(false)
            v:AlphaTo(0, 0.2, 0, function() if IsValid(v) then v:Remove() end end)
        end
    end

    local function UseLua()
        if SunsetUI and SunsetUI.UseLua then return SunsetUI.UseLua() end
        return not (jit and jit.arch == "x64")
    end

    -- Échelle commune aux deux versions : la carte est pensée pour du 1080p
    local function Echelle()
        return math.min(ScrH() / 1080, ScrW() / 1100)
    end

    function M:Ouvrir()
        if IsValid(self.Panel) then return end
        local tListe, sTitre = self:AMontrer()

        local v = vgui.Create("EditablePanel")
        v:SetSize(ScrW(), ScrH())
        v:SetPos(0, 0)
        v:SetAlpha(0)
        v:AlphaTo(255, 0.25)
        v:MakePopup()
        v.fStart = SysTime()
        v.Close = function() M:Fermer(false) end -- Échap (SunsetUI.CloseTop)
        v.Paint = function(s, w, h)
            Derma_DrawBackgroundBlur(s, s.fStart)
            surface.SetDrawColor(5, 6, 8, 160)
            surface.DrawRect(0, 0, w, h)
        end
        self.Panel = v
        if SunsetUI and SunsetUI.PushMenu then SunsetUI.PushMenu(v) end

        if UseLua() then
            local bOk, sErr = pcall(self.RemplirLua, self, v, tListe, sTitre)
            if not bOk then
                ErrorNoHalt("[SunsetMaj] " .. tostring(sErr) .. "\n")
                self:Fermer(false)
            end
        else
            local html = vgui.Create("DHTML", v)
            html:Dock(FILL)
            html:SetAlpha(0)
            html:AddFunction("sunset", "lire", function(i) gui.OpenURL((tListe[tonumber(i) or 1] or tListe[1]).Lien) end)
            html:AddFunction("sunset", "passer", function() M:Fermer(true) end)
            html:AddFunction("sunset", "plustard", function() M:Fermer(false) end)
            html.OnDocumentReady = function(s) if IsValid(s) then s:AlphaTo(255, 0.15) end end
            html:SetHTML(self:Html(Echelle(), tListe, sTitre))
            -- filet de sécurité si OnDocumentReady n'arrive pas
            timer.Simple(3, function() if IsValid(html) and html:GetAlpha() < 255 then html:SetAlpha(255) end end)
        end
    end

    -- -----------------------------------------------------------------------
    -- Version Lua (32 bits) : même mise en page, sans les vignettes (webp)
    -- -----------------------------------------------------------------------
    local cBg, cBg2 = Color(14, 16, 20), Color(20, 23, 28)
    local cLine, cLine2 = Color(30, 32, 36), Color(46, 48, 52)
    local cText, cSoft, cMuted = Color(236, 238, 241), Color(185, 190, 198), Color(141, 147, 157)
    local cAcc, cAccH, cAcc2 = Color(255, 106, 43), Color(255, 125, 69), Color(255, 174, 92)
    local cDark = Color(20, 8, 10)

    function M:RemplirLua(v, tListe, sTitre)
        local SUI = SunsetUI
        local f = Echelle()
        local function S(n) return math.Round(n * f) end
        -- police : taille en pixels d'une maquette 1080p
        local function F(sPoids, iPx)
            if SUI and SUI.Font then return SUI.Font(sPoids, iPx * f / (math.min(ScrH() / 52, ScrW() / 82))) end
            return "DermaLarge"
        end

        local W, H = S(1000), S(sTitre and 650 or 580)
        local X, Y = math.Round((ScrW() - W) / 2), math.Round((ScrH() - H) / 2)
        local LW = S(360)
        local R = math.max(S(18), 17) -- arrondi > 16 px : lisse en jeu

        local tFonds, mLogo = {}
        local iIci = 1 -- version affichée à gauche, suit le défilement
        if SUI and SUI.WebMaterial then
            for i, t in ipairs(tListe) do SUI.WebMaterial(t.Fond, function(m) tFonds[i] = m end) end
            SUI.WebMaterial(self.Logo, function(m) mLogo = m end)
        end

        local fTitre, fIntro, fKick = F("Bold", 34), F("Medium", 15), F("SemiBold", 12)
        local fCase, fCaseTxt, fAide = F("SemiBold", 14), F("Medium", 13), F("Medium", 12)
        local fNum, fDate, fBtn = F("Bold", 96), F("Medium", 14), F("SemiBold", 15)

        local carte = vgui.Create("DPanel", v)
        carte:SetPos(X, Y)
        carte:SetSize(W, H)
        local function Peindre(s, w, h)
            draw.RoundedBox(R, 0, 0, w, h, cLine2)
            draw.RoundedBox(R, 1, 1, w - 2, h - 2, cBg)

            -- colonne de gauche (image, logo, version)
            if SUI and SUI.ClipBegin then
                SUI.ClipBegin(R, 1, 1, LW, h - 2, true, false, true, false)
                if tFonds[iIci] then SUI.DrawMaterialCover(tFonds[iIci], 1, 1, LW, h - 2) end
                surface.SetDrawColor(8, 9, 11, 90)
                surface.DrawRect(1, 1, LW, h - 2)
                -- fondu vers le bas (gradient-d : opaque en BAS), dans la découpe arrondie
                surface.SetMaterial(SUI.Mat.GradD)
                surface.SetDrawColor(cBg)
                surface.DrawTexturedRect(1, math.Round(h * 0.3), LW, math.Round(h * 0.7))
                SUI.ClipEnd()
            end
            if mLogo and SUI then SUI.DrawMaterialContain(mLogo, S(24), S(22), S(160), S(78)) end
            local yV = h - (sTitre and S(42) or 0) -- place des boutons de version
            draw.SimpleText(SUI and SUI.Upper("Mise à jour") or "MISE À JOUR", fKick, S(28), yV - S(150), cAcc2)
            draw.SimpleText("V" .. tListe[iIci].Num, fNum, S(24), yV - S(132), cText)
            draw.SimpleText(tListe[iIci].Date, fDate, S(28), yV - S(48), cSoft)

            -- aide en bas à droite
            draw.SimpleText("Passer : tu ne le reverras plus.", fAide, w - S(36), h - S(62), cSoft, TEXT_ALIGN_RIGHT)
            draw.SimpleText("Échap : il reviendra à ta prochaine connexion.", fAide, w - S(36), h - S(42), cMuted, TEXT_ALIGN_RIGHT)
        end
        -- une erreur de dessin ferme la fenêtre au lieu de bloquer l'écran du joueur
        carte.Paint = function(s, w, h)
            local bOk, sErr = pcall(Peindre, s, w, h)
            if not bOk then
                if SUI and SUI.ClipEnd then pcall(SUI.ClipEnd) end
                ErrorNoHalt("[SunsetMaj] " .. tostring(sErr) .. "\n")
                M:Fermer(false)
            end
        end

        local function Bouton(sTexte, bPlein, x, w, fnClic)
            local b = vgui.Create("DButton", carte)
            b:SetText("")
            b:SetPos(x, H - S(26) - S(44))
            b:SetSize(w, S(44))
            b.Paint = function(s, bw, bh)
                local bHov = s:IsHovered()
                if bPlein then
                    draw.RoundedBox(S(8), 0, 0, bw, bh, bHov and cAccH or cAcc)
                    draw.SimpleText(sTexte, fBtn, bw / 2, bh / 2, cDark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                else
                    draw.RoundedBox(S(8), 0, 0, bw, bh, bHov and cLine2 or cLine)
                    draw.RoundedBox(S(8), 1, 1, bw - 2, bh - 2, bHov and cBg2 or cBg)
                    draw.SimpleText(sTexte, fBtn, bw / 2, bh / 2, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            b.DoClick = fnClic
            return b
        end
        local x = LW + S(36)
        Bouton("Lire le patchnote", true, x, S(170), function() gui.OpenURL(tListe[1].Lien) end)
        Bouton("Passer", false, x + S(180), S(100), function() M:Fermer(true) end)

        if not SUI then return end

        -- colonne de droite : un bloc par version, dans une zone qui défile
        local wR = W - x - S(36)
        local vZone = vgui.Create(sTitre and "SUI.Scroll" or "DPanel", carte)
        vZone:SetPos(x, S(30))
        vZone:SetSize(wR + S(22), H - S(30) - S(84) - (sTitre and S(54) or 0))
        vZone.Paint = function() end

        local gx, gy = S(14), S(10)
        local cw, ch = math.floor((wR - gx) / 2), S(64)
        local tY, y = {}, 0
        local function Bloc(h, fnPeindre)
            local p = vgui.Create("DPanel", vZone)
            p:Dock(TOP)
            p:SetTall(h)
            p.Paint = function(s, w, hh)
                local bOk, sErr = pcall(fnPeindre, w, hh)
                if not bOk then
                    s.Paint = function() end
                    ErrorNoHalt("[SunsetMaj] " .. tostring(sErr) .. "\n")
                end
            end
            y = y + h
            return p
        end
        local function Cases(t, y1)
            for i, c in ipairs(t.Cases) do
                local cx = ((i - 1) % 2) * (cw + gx)
                local cy = y1 + math.floor((i - 1) / 2) * (ch + gy)
                draw.RoundedBox(S(6), cx, cy, cw, ch, cLine)
                draw.RoundedBox(S(6), cx + 1, cy + 1, cw - 2, ch - 2, cBg2)
                draw.RoundedBox(S(2), cx + S(10), cy + S(12), S(3), ch - S(24), cAcc)
                draw.SimpleText(c[2], fCase, cx + S(24), cy + S(10), cText)
                SUI.DrawLines(c.tLignes, fCaseTxt, cx + S(24), cy + S(29), cMuted, nil, 1.15)
            end
        end
        local function Lignes(s, sFont, iMax, fH)
            surface.SetFont(sFont)
            local _, iH = surface.GetTextSize("Ag")
            local t = SUI.Wrap(s, sFont, wR, iMax)
            return t, #t * math.Round(iH * fH)
        end

        local hCases = 3 * ch + 2 * gy
        local fRate, fVer = F("Bold", 25), F("Bold", 21)
        for i, t in ipairs(tListe) do
            for _, c in ipairs(t.Cases) do c.tLignes = SUI.Wrap(c[3], fCaseTxt, cw - S(34), 2) end
            local tAussi, hAussi = Lignes("Et aussi : " .. t.Aussi, fAide, 2, 1.35)
            if i == 1 then
                local tIntro, hIntro = Lignes(t.Intro, fIntro, 2, 1.3)
                local y1 = S(68) + hIntro + S(18)
                tY[1] = 0
                Bloc(y1 + hCases + S(14) + hAussi, function()
                    draw.RoundedBox(S(4), 0, S(4), S(8), S(8), cAcc)
                    draw.SimpleText(SUI.Upper("Nouvelle mise à jour"), fKick, S(18), S(2), cAcc)
                    draw.SimpleText("Sunset EasyRP passe en V" .. t.Num, fTitre, 0, S(22), cText)
                    SUI.DrawLines(tIntro, fIntro, 0, S(68), cSoft, nil, 1.3)
                    Cases(t, y1)
                    SUI.DrawLines(tAussi, fAide, 0, y1 + hCases + S(14), cMuted, nil, 1.35)
                end)
            else
                if i == 2 then
                    tY[2] = y + S(38)
                    Bloc(S(86), function()
                        draw.SimpleText(sTitre, fRate, 0, S(52), cAcc2)
                        local iT = SUI.TextSize(sTitre, fRate)
                        surface.SetDrawColor(cLine2)
                        surface.DrawRect(iT + S(14), S(68), wR - iT - S(14), 1)
                    end)
                else
                    tY[i] = y
                end
                local y1 = S(48)
                local p = Bloc(y1 + hCases + S(11) + hAussi + S(6), function()
                    draw.SimpleText("V" .. t.Num, fVer, 0, S(16), cText)
                    local iT = SUI.TextSize("V" .. t.Num, fVer)
                    draw.SimpleText(t.Date, fAide, iT + S(12), S(24), cMuted)
                    Cases(t, y1)
                    SUI.DrawLines(tAussi, fAide, 0, y1 + hCases + S(11), cMuted, nil, 1.35)
                end)
                local b = vgui.Create("DButton", p)
                b:SetText("")
                b:SetSize(S(120), S(26))
                b:SetPos(wR - S(120), S(16))
                b.Paint = function(s, bw, bh)
                    draw.SimpleText("Tout le détail", fAide, bw, bh / 2, s:IsHovered() and cText or cAcc2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                b.DoClick = function() gui.OpenURL(t.Lien) end
            end
        end
        if not sTitre then return end

        -- aller à une version : boutons de gauche et bandeau « Ce que tu as raté »
        local vBar = vZone:GetVBar()
        local iVise, fVise = 0, 0
        local function Aller(i)
            iVise, fVise, iIci = i, RealTime() + 0.6, i
            vBar:AnimateTo(tY[i], 0.4)
        end
        local hZone = vZone:GetTall()
        carte.Think = function()
            if RealTime() < fVise then iIci = iVise return end
            local yS = vBar:GetScroll()
            local n = 1
            for i = 2, #tListe do if yS + hZone * 0.4 >= tY[i] then n = i end end
            if yS + hZone >= y - 4 then n = #tListe end
            iIci = n
        end

        local xP = S(28)
        for i, t in ipairs(tListe) do
            local b = vgui.Create("DButton", carte)
            b:SetText("")
            b:SetPos(xP, H - S(58))
            b:SetSize(S(62), S(30))
            b.Paint = function(s, bw, bh)
                local bOn = iIci == i
                draw.RoundedBox(S(8), 0, 0, bw, bh, bOn and cAcc or (s:IsHovered() and cLine2 or cLine))
                draw.SimpleText("V" .. t.Num, fCase, bw / 2, bh / 2, bOn and cDark or cSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() Aller(i) end
            xP = xP + S(70)
        end

        local cSaut, cSautH = Color(42, 27, 24), Color(62, 36, 28)
        local sSaut = Liste(tListe)
        local b = vgui.Create("DButton", carte)
        b:SetText("")
        b:SetPos(x, H - S(84) - S(46))
        b:SetSize(wR, S(40))
        b.Paint = function(s, bw, bh)
            draw.RoundedBox(S(8), 0, 0, bw, bh, s:IsHovered() and cSautH or cSaut)
            local bBas = iIci > 1
            local sT = bBas and ("Revenir à la V" .. tListe[1].Num) or sTitre
            draw.SimpleText(sT, fCase, S(16), bh / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if not bBas then draw.SimpleText(sSaut, fCase, S(16) + SUI.TextSize(sT, fCase) + S(8), bh / 2, cSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            draw.SimpleText(bBas and "↑" or "↓", fCase, bw - S(16), bh / 2, cAcc2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() Aller(iIci > 1 and 1 or 2) end
    end

    -- -----------------------------------------------------------------------
    -- Déclenchement : une fois par connexion, après le choix du personnage
    -- -----------------------------------------------------------------------
    local function CharId()
        local lp = LocalPlayer()
        if not IsValid(lp) then return 0 end
        return lp:GetNWInt("SCC:CharId", 0)
    end

    -- Fichier rechargé (lua refresh) alors que le joueur joue déjà : rien.
    if M.Etat == nil then
        M.Etat = (CharId() > 0) and "fait" or "attente"
    end

    timer.Create("SunsetMaj:Attente", 1, 0, function()
        if M.Etat ~= "attente" then timer.Remove("SunsetMaj:Attente") return end
        if CharId() <= 0 then return end
        if SCC and IsValid(SCC.vMainMenu) then return end -- menu perso encore ouvert
        if SPL and SPL.IsInMenu and IsValid(SPL.MainMenu) then return end

        M.Etat = "fait"
        timer.Remove("SunsetMaj:Attente")
        if cookie.GetString(COOKIE, "") == M.Version then return end
        timer.Simple(2, function() ProtectedCall(function() M:Ouvrir() end) end)
    end)

    concommand.Add("sunset_maj", function() M:Ouvrir() end)
    concommand.Add("sunset_maj_oublier", function(_, _, tArgs)
        if tonumber(tArgs and tArgs[1]) then
            cookie.Set(COOKIE, tArgs[1])
            MsgN("[Sunset] Dernière mise à jour vue : V" .. tArgs[1] .. ". Tape sunset_maj pour voir le rattrapage.")
            return
        end
        cookie.Delete(COOKIE)
        MsgN("[Sunset] « Passer » oublié : le pop-up de mise à jour reviendra à la prochaine connexion.")
    end)
end

