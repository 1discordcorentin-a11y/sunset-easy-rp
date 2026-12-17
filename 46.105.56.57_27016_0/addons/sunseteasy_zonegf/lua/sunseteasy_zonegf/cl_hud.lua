-- oink.industries
-- lua source: addons/sunseteasy_zonegf/lua/sunseteasy_zonegf/cl_hud.lua
--[[
    SunsetEasyRP - Zone GF
    HUD bas-droite (DHTML) affiche tant qu'on est dans la zone GF.

    Badge "LOBBY GLOBAL" + nb de joueurs, et barre KILLS / DEATHS / K/D RATIO
    (totaux persistants, pousses par le serveur via "ZoneGF:HUD" a chaque
    kill/mort/entree/sortie -- pas de repaint par frame, le DHTML est statique).
]]--

ZoneGF = ZoneGF or {}

local sHudHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --txt:#eef0ff;--muted:#9aa0c3;--stroke:rgba(255,255,255,.08);
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;background:transparent;color:var(--txt);display:flex;align-items:flex-end;justify-content:flex-end}
#wrap{display:flex;flex-direction:column;align-items:flex-end;animation:slide .35s ease}
@keyframes slide{from{opacity:0;transform:translateX(3vh)}to{opacity:1;transform:none}}
#top{display:flex;align-items:center}
#badge{background:var(--grad);color:#fff;font-weight:800;font-size:12.5vh;letter-spacing:.18em;text-transform:uppercase;padding:6vh 13vh 5vh;border-radius:5vh 5vh 0 0;box-shadow:0 2vh 8vh rgba(255,99,79,.3)}
#cnt{display:flex;align-items:center;gap:4vh;color:#fff;font-weight:800;font-size:12vh;margin-left:7vh;text-shadow:0 1vh 4vh rgba(0,0,0,.6)}
#cnt svg{width:13vh;height:13vh}
#bar{display:flex;align-items:stretch;background:rgba(10,13,28,.88);border:1px solid var(--stroke);border-radius:5vh 0 5vh 5vh;overflow:hidden}
.st{display:flex;flex-direction:column;align-items:center;justify-content:center;padding:7vh 15vh 8vh}
.st b{font-size:29vh;font-weight:800;line-height:1.05;white-space:nowrap}
.st span{font-size:9vh;color:var(--muted);font-weight:800;letter-spacing:.16em;text-transform:uppercase;margin-top:1.5vh;white-space:nowrap}
.st.kd b{background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.sep{width:1px;background:var(--stroke);margin:8vh 0}
#hint{margin-top:3.5vh;font-size:9vh;font-weight:700;color:var(--muted);text-shadow:0 1vh 4vh rgba(0,0,0,.7)}
#hint b{color:#ff7a48}
</style>
</head>
<body>
<div id="wrap">
  <div id="top">
    <div id="badge">Zone GF</div>
    <div id="cnt"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg><span id="cv">0</span></div>
  </div>
  <div id="bar">
    <div class="st"><b id="k">0</b><span>Kills</span></div>
    <div class="sep"></div>
    <div class="st"><b id="d">0</b><span>Deaths</span></div>
    <div class="sep"></div>
    <div class="st kd"><b id="r">0.00</b><span>K/D Ratio</span></div>
  </div>
  <div id="hint">Appuie sur <b>F4</b> pour quitter la Zone GF</div>
</div>
<script>
window.ZGFHud=function(t){
  var k=t.kills||0,d=t.deaths||0;
  document.getElementById('cv').textContent=t.count||0;
  document.getElementById('k').textContent=k;
  document.getElementById('d').textContent=d;
  document.getElementById('r').textContent=(d>0?k/d:k).toFixed(2);
};
</script>
</body>
</html>]==]

-- Cree (ou retourne) le panel HUD
local function ensurePanel()
    if IsValid(ZoneGF.vHUD) then return ZoneGF.vHUD end

    local iH = math.Round(ScrH() * 0.115)
    local iW = math.Round(iH * 4.8)
    local iM = math.Round(ScrH() * 0.015)

    local vHUD = vgui.Create("DHTML")
    vHUD:SetSize(iW, iH)
    vHUD:SetPos(ScrW() - iW - iM, ScrH() - iH - iM)
    vHUD:SetMouseInputEnabled(false)
    vHUD:SetKeyBoardInputEnabled(false)
    vHUD:SetHTML(sHudHTML)

    ZoneGF.vHUD = vHUD
    return vHUD
end

local function pushHud(sJson)
    local vHUD = ensurePanel()
    -- sJson vient du serveur (TableToJSON) : injection JS directe sure
    vHUD:QueueJavascript("window.ZGFHud && ZGFHud(" .. sJson .. ");")
end

-- Client 32 bits (SunsetUI) : HUD dessiné en HUDPaint, sans DHTML (un
-- navigateur Chromium gardé en vie tant qu'on est en zone = crash mémoire)
local function UseLua()
    return SunsetUI and SunsetUI.UseLua()
end

net.Receive("ZoneGF:HUD", function()
    local sJson = net.ReadString()
    ZoneGF.sHudData = sJson
    if UseLua() then
        ZoneGF.tHudLua = util.JSONToTable(sJson) or {}
        if IsValid(ZoneGF.vHUD) then ZoneGF.vHUD:Remove() end
        ZoneGF.vHUD = nil
        return
    end
    pushHud(sJson)
end)

-- Version Lua : mêmes proportions que le HTML (unités en % de la hauteur du HUD)
local cBarBg = Color(10, 13, 28, 224)
local cHintShadow = Color(0, 0, 0, 160)

local function DrawStat(sValue, sLabel, x, y, w, fNum, fLab, cNum, vh)
    local SUI = SunsetUI
    draw.SimpleText(sValue, fNum, x + w / 2, y + 7 * vh, cNum, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(sLabel, fLab, x + w / 2, y + 7 * vh + draw.GetFontHeight(fNum) + 1.5 * vh, SUI.Col.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

hook.Add("HUDPaint", "ZoneGF:HUDLua", function()
    local t = ZoneGF.tHudLua
    if not t or not UseLua() then return end

    local SUI = SunsetUI
    local C = SUI.Col
    local iH = math.Round(ScrH() * 0.115)
    local vh = iH / 100
    local iM = math.Round(ScrH() * 0.015)
    local xR, yB = ScrW() - iM, ScrH() - iM

    local fNum, fLab = SUI.Font("Bold", 1.7), SUI.Font("Bold", 0.55)
    local fBadge, fHint = SUI.Font("Bold", 0.75), SUI.Font("SemiBold", 0.6)

    -- Indication tout en bas
    local sHintA, sHintKey, sHintB = "Appuie sur ", "F4", " pour quitter la Zone GF"
    local wB = SUI.TextSize(sHintB, fHint)
    local wK = SUI.TextSize(sHintKey, fHint)
    local wA = SUI.TextSize(sHintA, fHint)
    local iHintH = draw.GetFontHeight(fHint)
    local yHint = yB - iHintH
    draw.SimpleText(sHintB, fHint, xR, yHint, C.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(sHintKey, fHint, xR - wB, yHint, C.Acc2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(sHintA, fHint, xR - wB - wK, yHint, C.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    -- Barre Kills | Deaths | K/D
    local iK, iD = tonumber(t.kills) or 0, tonumber(t.deaths) or 0
    local tStats = {
        { tostring(iK), "KILLS" },
        { tostring(iD), "DEATHS" },
        { string.format("%.2f", iD > 0 and iK / iD or iK), "K/D RATIO" },
    }
    local iStatW = 0
    for _, s in ipairs(tStats) do
        iStatW = math.max(iStatW, SUI.TextSize(s[1], fNum), SUI.TextSize(s[2], fLab))
    end
    iStatW = iStatW + 30 * vh
    local iBarW = iStatW * 3 + 2
    local iBarH = 7 * vh + draw.GetFontHeight(fNum) + 1.5 * vh + draw.GetFontHeight(fLab) + 8 * vh
    local xBar, yBar = xR - iBarW, yHint - 3.5 * vh - iBarH
    local r = math.Round(5 * vh)
    draw.RoundedBoxEx(r, xBar, yBar, iBarW, iBarH, cBarBg, true, false, true, true)
    for i, s in ipairs(tStats) do
        local x = xBar + (i - 1) * (iStatW + 1)
        DrawStat(s[1], s[2], x, yBar, iStatW, fNum, fLab, i == 3 and C.Acc2 or C.Txt, vh)
        if i < 3 then
            surface.SetDrawColor(C.Stroke)
            surface.DrawRect(x + iStatW, yBar + 8 * vh, 1, iBarH - 16 * vh)
        end
    end

    -- Ligne du haut : badge "ZONE GF" + nombre de joueurs
    local sCount = tostring(tonumber(t.count) or 0)
    local wCount = SUI.TextSize(sCount, fBadge)
    local iIco = math.Round(13 * vh)
    local yTop = yBar
    draw.SimpleText(sCount, fBadge, xR, yTop - 2 * vh, C.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    SUI.DrawIcon("users", xR - wCount - 4 * vh - iIco, yTop - 2 * vh - draw.GetFontHeight(fBadge) / 2 - iIco / 2, iIco, C.White)

    local sBadge = "ZONE GF"
    local wBadge = SUI.TextSize(sBadge, fBadge) + 26 * vh
    local hBadge = draw.GetFontHeight(fBadge) + 11 * vh
    local xBadge = xR - wCount - 4 * vh - iIco - 7 * vh - wBadge
    SUI.Gradient(r, xBadge, yTop - hBadge, wBadge, hBadge, C.Acc2, C.Acc1, C.Acc3, { true, true, false, false })
    draw.SimpleText(sBadge, fBadge, xBadge + wBadge / 2, yTop - hBadge / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- Watcher : enleve le HUD en sortant de zone, le recree si besoin en zone
-- (ex: ecran redimensionne). Throttle 0.5s, cout nul.
local nextCheck = 0
hook.Add("Think", "ZoneGF:HUDWatch", function()
    if CurTime() < nextCheck then return end
    nextCheck = CurTime() + 0.5

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local bInZone = lp:GetNWBool("ZoneGF:InZone", false)

    if not bInZone then
        if IsValid(ZoneGF.vHUD) then ZoneGF.vHUD:Remove() end
        ZoneGF.vHUD = nil
        ZoneGF.sHudData = nil
        ZoneGF.tHudLua = nil
        return
    end

    -- Version Lua (32 bits) : les données arrivent déjà décodées, pas de panel
    if UseLua() then
        if ZoneGF.sHudData and not ZoneGF.tHudLua then
            ZoneGF.tHudLua = util.JSONToTable(ZoneGF.sHudData) or {}
        end
        return
    end

    if ZoneGF.sHudData and not IsValid(ZoneGF.vHUD) then
        pushHud(ZoneGF.sHudData)
    end
end)

-- Recree a la bonne taille si la resolution change
hook.Add("OnScreenSizeChanged", "ZoneGF:HUDResize", function()
    if IsValid(ZoneGF.vHUD) then ZoneGF.vHUD:Remove() end
    ZoneGF.vHUD = nil
end)

