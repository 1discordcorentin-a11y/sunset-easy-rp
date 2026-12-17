-- oink.industries
-- lua source: addons/sunseteasy_conteneur/lua/sunseteasy_conteneur/cl_gain.lua
--[[
    SunsetEasyRP - Braquage de conteneur
    Client : pop-up du gain (DHTML, theme Sunset F4) + effets natifs

    Demande du user : "un beau HUD en DHTML style pop up, en mode il a gagne ca, wow
    incroyable". Retours en jeu du 25/09/2026 : 5 secondes maximum ; l'ancienne version
    (page plein ecran, canvas de confettis, rayons en CSS) faisait chuter les FPS ; la roue
    des raretes est retiree : on attend que la mallette soit grande ouverte dans le monde
    (Config.DelaiPopup), puis le pop-up s'ouvre directement sur le lot.
      - le panneau DHTML n'a que la taille de la carte : rarete, exclamation, montant qui
        monte, Suncoins pour le legendaire, chance du lot ;
      - les rayons (derriere la carte, HUDPaint) et les confettis / pieces d'or (devant,
        PostRenderVGUI) sont dessines en Lua : quelques dizaines de rectangles par image ;
      - le panneau est retire au bout de Config.DureePopup (5 s), quoi qu'il arrive ; il ne
        prend ni la souris ni le clavier.
    L'argent est deja credite par le serveur : le pop-up n'est qu'un affichage.
]]--

local C = SunsetConteneur.Config
local S = SunsetConteneur
local DUREE = C.DureePopup or 5

local vPopup
local tEffet            -- effets natifs en cours (rayons + confettis)

local function FermerPopup()
    if IsValid(vPopup) then vPopup:Remove() end
    vPopup = nil
end

local function Hex(c)
    return string.format("#%02x%02x%02x", c.r, c.g, c.b)
end

local sHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet">
<style>
:root{--txt:#eef0ff;--muted:#9aa0c3;--stroke:rgba(255,255,255,.1);--card:rgba(255,255,255,.035);
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);--rar:#ffffff}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(100vw / 40)}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
#card{position:absolute;inset:0;border-radius:1.4rem;padding:1.3rem 1.8rem;text-align:center;overflow:hidden;
  display:flex;flex-direction:column;justify-content:center;align-items:center;
  background:linear-gradient(160deg,#141a36 0%,#0d1024 60%,#120f22 100%);border:1px solid var(--rar);
  box-shadow:inset 0 0 2.6rem -1.2rem var(--rar);
  opacity:0;transform:scale(.9);transition:opacity .2s ease,transform .32s cubic-bezier(.2,.85,.3,1.2)}
body.on #card{opacity:1;transform:none}
body.fin #card{opacity:0;transform:scale(.96)}
#sur{font-size:.9rem;font-weight:700;letter-spacing:.3em;color:var(--muted);text-transform:uppercase}
#sur b{background:var(--grad);-webkit-background-clip:text;background-clip:text;color:transparent}
#manif{margin-top:.25rem;font-size:.72rem;font-weight:600;letter-spacing:.16em;color:#6e7494}
#badge{margin-top:1.1rem;height:4.8rem;width:27rem;border-radius:1rem;background:var(--card);border:1px solid var(--rar);
  display:flex;align-items:center;justify-content:center}
#rarete{font-size:2.6rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:var(--rar)}
body.on #rarete{animation:frappe .5s .12s cubic-bezier(.2,.9,.3,1.4) both}
@keyframes frappe{0%{transform:scale(1.6);opacity:0}100%{transform:scale(1);opacity:1}}
#cri{margin-top:1rem;height:2.9rem;font-size:2.3rem;font-weight:800;opacity:0;transform:translateY(.6rem);transition:opacity .3s .25s,transform .35s .25s}
body.on #cri{opacity:1;transform:none}
body.leg #cri{color:#ffc24b}
#gains{margin-top:.5rem;opacity:0;transition:opacity .3s .35s}
body.on #gains{opacity:1}
.gain{font-size:3rem;font-weight:800;line-height:1.15;background:var(--grad);-webkit-background-clip:text;background-clip:text;color:transparent}
#sc{display:none;align-items:center;justify-content:center;gap:.6rem;font-size:1.8rem;font-weight:800;color:#ffc24b;margin-top:.15rem}
body.leg #sc{display:flex}
#sc svg{width:2.1rem;height:2.1rem}
#chance{margin-top:.8rem;font-size:.85rem;font-weight:600;color:var(--muted);opacity:0;transition:opacity .3s .5s}
body.on #chance{opacity:1}
#chance span{color:var(--rar)}
</style>
</head>
<body>
<div id="card">
  <div id="sur">Braquage de <b>conteneur</b></div>
  <div id="manif">MALLETTE N° 0427-SE · SUNSET EASYRP</div>
  <div id="badge"><span id="rarete"></span></div>
  <div id="cri"></div>
  <div id="gains">
    <div class="gain" id="argent">+ 0</div>
    <div id="sc"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="29" fill="#e8a93a"/><circle cx="32" cy="32" r="23" fill="none" stroke="#b27416" stroke-width="3"/>
      <path d="M17 37a15 15 0 0 1 30 0z" fill="#9a6412"/><rect x="15" y="39" width="34" height="3" rx="1.5" fill="#9a6412"/><rect x="19" y="44" width="26" height="3" rx="1.5" fill="#9a6412"/></svg>
      <span id="suncoins">+ 0 Suncoins</span></div>
  </div>
  <div id="chance"></div>
</div>
<script>
var D = __DONNEES__;
var G = D.lot;
document.documentElement.style.setProperty('--rar', G.couleur);
if (G.id === 'legendaire') document.body.classList.add('leg');
function appel(f){ try{ gmod[f](); }catch(e){} }
function grouper(n){ return String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ' '); }
var CRIS = { commun: 'Joli coup !', rare: 'Beau butin !', epique: 'ÉNORME !', legendaire: 'INCROYABLE !!!' };
document.getElementById('rarete').textContent = G.nom;
document.getElementById('cri').textContent = CRIS[G.id] || 'Bravo !';
document.getElementById('chance').innerHTML = 'Lot <span>' + G.nom + '</span> · ' + G.chance + ' de chances';

function compter(el, fin, pre, suf, ms){
  var t0 = null;
  function pas(t){
    if (t0 === null) t0 = t;
    var f = Math.min(1, (t - t0) / ms);
    el.textContent = pre + grouper(fin * (1 - Math.pow(1 - f, 3))) + suf;
    if (f < 1) requestAnimationFrame(pas);
  }
  requestAnimationFrame(pas);
}
function lancer(){
  document.body.classList.add('on');
  appel('ouvert');
  var a = document.getElementById('argent');
  setTimeout(function(){ compter(a, D.argent, '+ ' + D.prefixe, D.suffixe, 800); }, 300);
  setTimeout(function(){ a.textContent = '+ ' + D.argentTexte; }, 1150);
  if (D.suncoins > 0) {
    var s = document.getElementById('suncoins');
    setTimeout(function(){ compter(s, D.suncoins, '+ ', ' Suncoins', 900); }, 450);
    setTimeout(function(){ s.textContent = '+ ' + D.suncoins + ' Suncoins'; }, 1400);
  }
  setTimeout(function(){ document.body.classList.add('fin'); }, D.total - 380);
}
window.addEventListener('load', lancer);
</script>
</body>
</html>]==]

-- ---------------------------------------------------------------------------
-- Effets natifs : rayons derriere la carte, confettis et pieces d'or devant
-- ---------------------------------------------------------------------------
local tDoreS = { Color(255, 224, 138), Color(255, 194, 75), Color(255, 159, 46), Color(255, 246, 214), Color(232, 169, 58) }
local matPiece = Material("sunseteasy_conteneur/piece.png", "smooth mips")
local cOrangeS = { Color(255, 177, 85), Color(255, 122, 72), Color(255, 77, 109), Color(255, 255, 255) }

local function LancerEffets(i, cx, cy, fFin)
    local R = C.Raretes[i]
    if not R then return end
    local X = S.X
    local bLeg = R.id == "legendaire"
    local fNow = RealTime()
    local t = { debut = fNow, fin = fFin, couleur = R.couleur, leg = bLeg, cx = cx, cy = cy, parts = {} }
    local n = ({ 36, 56, 80, 110 })[i] or 40
    for k = 1, n do
        local a = math.Rand(0, math.pi * 2)
        local v = X(math.Rand(260, bLeg and 980 or 820))
        local col = bLeg and tDoreS[k % #tDoreS + 1] or (k % 3 == 0 and R.couleur or cOrangeS[k % #cOrangeS + 1])
        t.parts[#t.parts + 1] = { x = cx, y = cy, vx = math.cos(a) * v, vy = math.sin(a) * v - X(260), r = math.Rand(0, 360),
            vr = math.Rand(-540, 540), w = X(math.Rand(7, 13)), h = X(math.Rand(4, 7)), col = col,
            piece = bLeg and k % 4 == 0, vie = math.Rand(1.6, 2.6), t0 = fNow }
    end
    if bLeg then   -- pluie de pieces d'or depuis le haut de l'ecran
        for k = 1, 34 do
            t.parts[#t.parts + 1] = { x = math.Rand(0, ScrW()), y = -X(20), vx = X(math.Rand(-30, 30)), vy = X(math.Rand(120, 260)),
                r = 0, vr = 0, w = X(math.Rand(10, 15)), h = 0, col = tDoreS[2], piece = true, vie = 3, t0 = fNow + k * 0.045 }
        end
    end
    tEffet = t
end

-- rayons qui tournent derriere la carte (HUDPaint est dessine sous le panneau)
local tRayon = { {}, {}, {} }
hook.Add("HUDPaint", "SunsetConteneur:GainRayons", function()
    local t = tEffet
    if not t then return end
    local fNow = RealTime()
    local a = math.Clamp((fNow - t.debut) / 0.3, 0, 1) * math.Clamp((t.fin - fNow) / 0.4, 0, 1)
    if a <= 0 then return end
    local c = t.couleur
    local fR = S.X(560)
    local n = 14
    draw.NoTexture()
    surface.SetDrawColor(c.r, c.g, c.b, (t.leg and 95 or 65) * a)
    local fRot = fNow * 0.35
    for k = 0, n - 1 do
        local a0 = fRot + k * (math.pi * 2 / n)
        local a1 = a0 + math.pi / n * 0.55
        tRayon[1].x, tRayon[1].y = t.cx, t.cy
        tRayon[2].x, tRayon[2].y = t.cx + math.cos(a0) * fR, t.cy + math.sin(a0) * fR
        tRayon[3].x, tRayon[3].y = t.cx + math.cos(a1) * fR, t.cy + math.sin(a1) * fR
        surface.DrawPoly(tRayon)
    end
end)

-- confettis et pieces par-dessus le pop-up (PostRenderVGUI est dessine apres les panneaux)
hook.Add("PostRenderVGUI", "SunsetConteneur:GainConfettis", function()
    local t = tEffet
    if not t then return end
    local fNow = RealTime()
    if fNow > t.fin + 0.5 then
        tEffet = nil
        return
    end
    local dt = math.min(RealFrameTime(), 0.05)
    local fG, fBas = S.X(1300), ScrH() + 40
    draw.NoTexture()
    for k = #t.parts, 1, -1 do
        local p = t.parts[k]
        if fNow >= p.t0 then
            p.vx = p.vx * (1 - 1.6 * dt)
            p.vy = p.vy + fG * dt * (p.piece and 0.55 or 0.8) - p.vy * 1.2 * dt
            p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
            p.r = p.r + p.vr * dt
            local fAge = fNow - p.t0
            local fA = math.Clamp((p.vie - fAge) / 0.5, 0, 1) * math.Clamp((t.fin - fNow) / 0.35, 0, 1)
            if fA <= 0 or p.y > fBas then
                table.remove(t.parts, k)
            elseif p.piece then
                local fL = math.max(0.12, math.abs(math.cos(fNow * 5 + k)))   -- piece qui tourne sur elle-meme
                surface.SetMaterial(matPiece)
                surface.SetDrawColor(255, 255, 255, 255 * fA)
                surface.DrawTexturedRectRotated(p.x, p.y, p.w * fL, p.w, 0)
                draw.NoTexture()
            else
                surface.SetDrawColor(p.col.r, p.col.g, p.col.b, 255 * fA)
                surface.DrawTexturedRectRotated(p.x, p.y, p.w, p.h, p.r)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Pop-up en Lua (clients 32 bits, SunsetUI) : même carte, sans DHTML.
-- Unité u = largeur / 40 (le rem de la page HTML).
-- ---------------------------------------------------------------------------
local CRIS = { commun = "Joli coup !", rare = "Beau butin !", epique = "ÉNORME !", legendaire = "INCROYABLE !!!" }
local cManif = Color(110, 116, 148)
local mPiece

local function Grouper(n)
    local s = tostring(math.Round(n))
    return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
end

local function OuvrirPopupLua(G, w, h, x, y, iArgent, iSC, sArgent, sPrefixe, sSuffixe, sChance)
    local SUI = SunsetUI
    local Col = SUI.Col
    local u = w / 40
    local function UF(sGraisse, n) return SUI.Font(sGraisse, n * u / SUI.R(1)) end

    local v = vgui.Create("DPanel")
    v:SetPos(x, y)
    v:SetSize(w, h)
    v:SetMouseInputEnabled(false)
    v:SetKeyboardInputEnabled(false)
    v.fDebut = RealTime()

    local cRar = G.couleur
    local bLeg = G.id == "legendaire"
    local sRarete = SUI.Upper(G.nom or "")
    local sCri = CRIS[G.id] or "Bravo !"
    local fTotal = DUREE - 0.25
    if bLeg and not mPiece then mPiece = Material("sunseteasy_conteneur/piece.png", "smooth mips") end

    function v:Paint(pw, ph)
        local fT = RealTime() - self.fDebut
        local fA = math.Clamp(fT / 0.2, 0, 1)
        if fT > fTotal - 0.38 then fA = math.Clamp((fTotal - fT) / 0.3, 0, 1) end
        if fA <= 0 then return end
        local iA = 255 * fA

        local r = math.Round(1.4 * u)
        draw.RoundedBox(r, 0, 0, pw, ph, SUI.Alpha(cRar, iA))
        SUI.GradientV(r - 1, 1, 1, pw - 2, ph - 2, SUI.Alpha(Col.WinTop, iA), SUI.Alpha(Col.WinBot, iA))
        SUI.Outline(r - 1, 1, 1, pw - 2, ph - 2, SUI.Alpha(cRar, 40 * fA), math.Round(0.5 * u))

        local fSur, fManif = UF("Bold", 0.9), UF("SemiBold", 0.72)
        local fRar, fCri, fGain = UF("Bold", 2.6), UF("Bold", 2.3), UF("Bold", 3)
        local fSC, fChance = UF("Bold", 1.8), UF("SemiBold", 0.85)

        -- Hauteur du bloc pour le centrer verticalement
        local iBlock = draw.GetFontHeight(fSur) + 0.25 * u + draw.GetFontHeight(fManif) + 1.1 * u + 4.8 * u
            + 1 * u + 2.9 * u + 0.5 * u + draw.GetFontHeight(fGain) + (bLeg and (0.15 * u + draw.GetFontHeight(fSC)) or 0)
            + 0.8 * u + draw.GetFontHeight(fChance)
        local cx = pw / 2
        local yy = (ph - iBlock) / 2

        local sA, sB = "BRAQUAGE DE ", "CONTENEUR"
        local wA, wB = SUI.TextSize(sA, fSur), SUI.TextSize(sB, fSur)
        draw.SimpleText(sA, fSur, cx - (wA + wB) / 2, yy, SUI.Alpha(Col.Muted, iA))
        draw.SimpleText(sB, fSur, cx - (wA + wB) / 2 + wA, yy, SUI.Alpha(Col.Acc2, iA))
        yy = yy + draw.GetFontHeight(fSur) + 0.25 * u
        draw.SimpleText("MALLETTE N° 0427-SE · SUNSET EASYRP", fManif, cx, yy, SUI.Alpha(cManif, iA), TEXT_ALIGN_CENTER)
        yy = yy + draw.GetFontHeight(fManif) + 1.1 * u

        -- Badge de rareté (apparition décalée)
        local bw, bh = 27 * u, 4.8 * u
        SUI.BoxStroke(math.Round(u), cx - bw / 2, yy, bw, bh, SUI.Alpha(Col.CardO, iA), SUI.Alpha(cRar, iA))
        local fFrappe = math.Clamp((fT - 0.12) / 0.3, 0, 1)
        draw.SimpleText(sRarete, fRar, cx, yy + bh / 2, SUI.Alpha(cRar, iA * fFrappe), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        yy = yy + bh + 1 * u

        local fCriA = math.Clamp((fT - 0.25) / 0.3, 0, 1)
        draw.SimpleText(sCri, fCri, cx, yy + 2.9 * u / 2 + (1 - fCriA) * 0.6 * u, SUI.Alpha(bLeg and Col.Gold or Col.Txt, iA * fCriA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        yy = yy + 2.9 * u + 0.5 * u

        -- Montant qui monte (ease-out cubique, 0,8 s après 0,3 s)
        local fGainA = math.Clamp((fT - 0.35) / 0.3, 0, 1)
        local sGain
        if fT >= 1.15 then
            sGain = "+ " .. sArgent
        else
            local f = math.Clamp((fT - 0.3) / 0.8, 0, 1)
            sGain = "+ " .. sPrefixe .. Grouper(iArgent * (1 - (1 - f) ^ 3)) .. sSuffixe
        end
        draw.SimpleText(sGain, fGain, cx, yy, SUI.Alpha(Col.Acc2, iA * fGainA), TEXT_ALIGN_CENTER)
        yy = yy + draw.GetFontHeight(fGain)

        if bLeg then
            yy = yy + 0.15 * u
            local iN = iSC
            if fT < 1.4 then
                local f = math.Clamp((fT - 0.45) / 0.9, 0, 1)
                iN = math.Round(iSC * (1 - (1 - f) ^ 3))
            end
            local sSC = "+ " .. iN .. " Suncoins"
            local iCoin = 2.1 * u
            local wSC = SUI.TextSize(sSC, fSC) + iCoin + 0.6 * u
            local sx = cx - wSC / 2
            if mPiece and not mPiece:IsError() then
                surface.SetMaterial(mPiece)
                surface.SetDrawColor(255, 255, 255, iA * fGainA)
                surface.DrawTexturedRect(sx, yy + (draw.GetFontHeight(fSC) - iCoin) / 2, iCoin, iCoin)
            end
            draw.SimpleText(sSC, fSC, sx + iCoin + 0.6 * u, yy, SUI.Alpha(Col.Gold, iA * fGainA))
            yy = yy + draw.GetFontHeight(fSC)
        end

        yy = yy + 0.8 * u
        local fChA = math.Clamp((fT - 0.5) / 0.3, 0, 1)
        local s1, s2, s3 = "Lot ", G.nom or "", " · " .. sChance .. " de chances"
        local w1, w2, w3 = SUI.TextSize(s1, fChance), SUI.TextSize(s2, fChance), SUI.TextSize(s3, fChance)
        local lx = cx - (w1 + w2 + w3) / 2
        draw.SimpleText(s1, fChance, lx, yy, SUI.Alpha(Col.Muted, iA * fChA))
        draw.SimpleText(s2, fChance, lx + w1, yy, SUI.Alpha(cRar, iA * fChA))
        draw.SimpleText(s3, fChance, lx + w1 + w2, yy, SUI.Alpha(Col.Muted, iA * fChA))
    end

    return v
end

-- ---------------------------------------------------------------------------
-- Pop-up
-- ---------------------------------------------------------------------------
local function OuvrirPopup(i, iArgent, iSC, sArgent)
    local G = S:Rarete(i)
    if not G then return end
    FermerPopup()
    tEffet = nil

    local fTotal = 0
    for _, R in ipairs(C.Raretes) do fTotal = fTotal + R.poids end
    local fPct = G.poids / fTotal * 100
    local sZero = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(0) or "0 $"
    local iPos = string.find(sZero, "0", 1, true) or 1
    local tDonnees = {
        lot = { id = G.id, nom = G.nom, couleur = Hex(G.couleur),
                chance = (fPct < 1 and string.format("%.1f", fPct) or tostring(math.Round(fPct))):gsub("%.", ",") .. " %" },
        argent = iArgent, argentTexte = sArgent, suncoins = iSC,
        prefixe = string.sub(sZero, 1, iPos - 1), suffixe = string.sub(sZero, iPos + 1),
        total = math.floor(DUREE * 1000) - 250,   -- la page met un instant a charger : le fondu finit avant 5 s
    }
    local sJson = util.TableToJSON(tDonnees) or "{}"
    sJson = string.gsub(sJson, "<", "\\u003c")

    local X = S.X
    local w, h = X(700), X(420)
    local x, y = math.Round(ScrW() / 2 - w / 2), math.Round(ScrH() * 0.43 - h / 2)

    -- Client 32 bits : carte en Lua, effets et son lancés tout de suite
    if SunsetUI and SunsetUI.UseLua() then
        local fFin = RealTime() + DUREE
        local v = OuvrirPopupLua(G, w, h, x, y, iArgent, iSC, sArgent, tDonnees.prefixe, tDonnees.suffixe, tDonnees.lot.chance)
        vPopup = v
        surface.PlaySound("sunseteasy_conteneur/gain_" .. G.id .. ".wav")
        LancerEffets(i, x + w / 2, y + h * 0.45, fFin)
        timer.Simple(DUREE, function() if vPopup == v then FermerPopup() end end)
        return
    end

    local v = vgui.Create("DHTML")
    v:SetPos(x, y)
    v:SetSize(w, h)
    v:SetMouseInputEnabled(false)
    v:SetKeyboardInputEnabled(false)
    v:SetAllowLua(false)
    local fFin = RealTime() + DUREE
    v:AddFunction("gmod", "ouvert", function()
        surface.PlaySound("sunseteasy_conteneur/gain_" .. G.id .. ".wav")
        LancerEffets(i, x + w / 2, y + h * 0.45, fFin)
    end)
    v:SetHTML((string.gsub(sHTML, "__DONNEES__", function() return sJson end)))
    vPopup = v
    -- 5 s maximum, quoi qu'il arrive (page lente, erreur JavaScript...)
    timer.Simple(DUREE, function() if vPopup == v then FermerPopup() end end)
end

-- Le serveur envoie le gain a l'ouverture de la mallette : on laisse le couvercle se lever
-- (grand ouvert a ~1,25 s) avant d'afficher le pop-up
function S.AfficherGain(i, iArgent, iSC, sArgent)
    timer.Simple(C.DelaiPopup or 1.4, function() OuvrirPopup(i, iArgent, iSC, sArgent) end)
end

net.Receive("SunsetConteneur:Gain", function()
    S.AfficherGain(net.ReadUInt(4), net.ReadUInt(32), net.ReadUInt(16), net.ReadString())
end)

-- Apercu du pop-up sans braquer (staff, rien n'est credite) : conteneur_test_gain 1..4
concommand.Add("conteneur_test_gain", function(_, _, args)
    local lp = LocalPlayer()
    if not IsValid(lp) or not S:PeutEditer(lp) then return end
    local i = math.Clamp(tonumber(args[1] or "") or 3, 1, #C.Raretes)
    local R = C.Raretes[i]
    local iArgent = R.argent and math.floor((R.argent[1] + R.argent[2]) / 2 / 500) * 500 or 0
    local sArgent = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(iArgent) or tostring(iArgent)
    OuvrirPopup(i, iArgent, R.suncoins or 0, sArgent)
end)

