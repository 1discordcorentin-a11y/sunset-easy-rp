-- oink.industries
-- lua source: addons/opti_sunset_f4menu/lua/sunset_f4menu/client/cl_interfaces.lua
--[[
    Sunset - F4 Menu (UI DHTML)

    Toute l'interface est rendue en HTML/CSS/JS dans un panel DHTML plein écran.
    Les onglets (cl_tabs.lua + tabs/*.lua) ne fournissent que des données,
    le rendu visuel est fait côté JS.

    Communication:
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture,
                    puis rafraîchi via SF4Update() (envoi chunké pour éviter
                    la limite de taille de RunJavascript)
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    L'aperçu 3D du métier reste un DModelPanel: il est superposé au HTML,
    le JS envoie le rectangle (getBoundingClientRect) où le placer.
]]

--[[
    Avatars Steam

    L'interface est rendue en DHTML: impossible d'y poser un panel AvatarImage.
    On recupere donc l'URL publique de l'avatar via la fiche XML Steam
    (https://steamcommunity.com/profiles/<id64>/?xml=1) - aucune cle d'API
    necessaire - et le JS l'affiche dans une simple balise <img>.

    Le resultat est mis en cache: une seule requete par joueur, conservee
    entre les ouvertures du menu. En cas d'echec (profil introuvable, reseau)
    on garde les initiales et on ne retente qu'au bout de iAvatarRetry secondes.
]]

local tAvatarCache = {}   -- [id64] = url
local tAvatarFailed = {}  -- [id64] = CurTime() avant nouvelle tentative
local tAvatarPending = {} -- [id64] = { callbacks }

local iAvatarRetry = 120
local sAvatarURL = "https://steamcommunity.com/profiles/%s/?xml=1"

-- Extrait l'URL de l'avatar de la fiche XML (medium = 64px, suffisant ici)
local function ParseAvatar(sBody)

    if not isstring(sBody) then return end

    local sUrl = sBody:match("<avatarMedium><!%[CDATA%[(.-)%]%]></avatarMedium>")
        or sBody:match("<avatarIcon><!%[CDATA%[(.-)%]%]></avatarIcon>")
    if not isstring(sUrl) then return end

    sUrl = string.Trim(sUrl)
    if not sUrl:find("^https?://") then return end

    return sUrl

end

local function ResolveAvatar(sID64, sUrl)

    local tCallbacks = tAvatarPending[sID64]
    tAvatarPending[sID64] = nil

    if not sUrl then
        tAvatarFailed[sID64] = CurTime() + iAvatarRetry
        return
    end

    tAvatarCache[sID64] = sUrl
    if not tCallbacks then return end

    for _, fn in ipairs(tCallbacks) do
        fn(sID64, sUrl)
    end

end

-- Demande l'URL de l'avatar d'un SteamID64.
-- fnCallback(sID64, sURL) n'est appele qu'en cas de succes.
function SF4:GetAvatarURL(sID64, fnCallback)

    if not isstring(sID64) or #sID64 ~= 17 or not tonumber(sID64) then return end

    if tAvatarCache[sID64] then
        if fnCallback then fnCallback(sID64, tAvatarCache[sID64]) end
        return
    end

    if (tAvatarFailed[sID64] or 0) > CurTime() then return end
    tAvatarFailed[sID64] = nil

    -- Requete deja en vol: on s'ajoute simplement a la liste d'attente
    if tAvatarPending[sID64] then
        if fnCallback then table.insert(tAvatarPending[sID64], fnCallback) end
        return
    end

    tAvatarPending[sID64] = fnCallback and { fnCallback } or {}

    http.Fetch(sAvatarURL:format(sID64), function(sBody, _, _, iCode)

        if iCode and iCode ~= 200 then return ResolveAvatar(sID64, nil) end
        ResolveAvatar(sID64, ParseAvatar(sBody))

    end, function()
        ResolveAvatar(sID64, nil)
    end)

end

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- Recherche d'un métier par nom dans RPExtraTeams
local function FindJobByName(sName)

    for iJobId, tJob in pairs(RPExtraTeams or {}) do
        if tJob.name == sName then return iJobId, tJob end
    end

end

-- Retourne le path du model d'un métier (gère les models multiples)
local function GetJobModel(tJob, iModel)

    local mModel = tJob.model
    if istable(mModel) then
        if #mModel == 0 then return end
        iModel = math.Clamp(math.Round(tonumber(iModel) or 1), 1, #mModel)
        return mModel[iModel]
    end

    return mModel

end

-- Construit le payload complet envoyé au JS (onglets + liens + joueur)
local function BuildPayload()

    local tTabs = {}
    local tSorted = table.Copy(SF4Tabs.tRegisteredTabs)
    table.sort(tSorted, function(a, b) return a.iOrder < b.iOrder end)

    local bSeeWeapons = SF4.Config.JobsSeeWeapons[team.GetName(LocalPlayer():Team())] and true or false

    for _, tTab in ipairs(tSorted) do

        -- L'onglet Armement n'est visible que pour les métiers whitelistés
        if tTab.sTabId == "shipments" and not bSeeWeapons then continue end

        local bOk, tData = pcall(tTab.fcBuildData)
        tTabs[#tTabs + 1] = {
            id = tTab.sTabId,
            name = tTab.sTabName,
            iconOff = tTab.sTabIconOff,
            iconOn = tTab.sTabIconOn,
            data = (bOk and istable(tData)) and tData or {}
        }

    end

    local tLinks = {}
    for _, t in ipairs(SF4.Config.ButtonsLink) do
        tLinks[#tLinks + 1] = {
            name = t.sName,
            link = t.sLink,
            iconOff = t.sIconOff,
            iconOn = t.sIconOn
        }
    end

    return {
        tabs = tTabs,
        links = tLinks,
        logo = SF4.Config.LogoImgur,
        brand = {
            name = SF4.Config.BrandName or "Sunset EasyRP",
            sub = SF4.Config.BrandSub or "Menu F4"
        },
        player = {
            name = LocalPlayer():Nick(),
            money = Sunset:FormatMoney(LocalPlayer():getDarkRPVar("money") or 0)
        }
    }

end

-- Partagé avec la version Lua du menu (cl_interfaces_lua.lua, clients 32 bits)
SF4.BuildPayload = BuildPayload

-- Renvoie un payload frais au JS (chunké: RunJavascript a une limite de taille)
local function PushPayload(vHTML)

    if not IsValid(vHTML) then return end

    local sJson = util.TableToJSON(BuildPayload()) or "{}"

    vHTML:QueueJavascript("window.__sf4buf = '';")

    local iChunk = 4096
    for i = 1, #sJson, iChunk do
        -- Échappement par chunk APRES découpe (une découpe au milieu d'une
        -- séquence échappée casserait le string literal JS)
        local sPart = sJson:sub(i, i + iChunk - 1):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__sf4buf += '" .. sPart .. "';")
    end

    vHTML:QueueJavascript("window.SF4Update && SF4Update(JSON.parse(window.__sf4buf));")

end

local sMenuHTML = [==[<!DOCTYPE html>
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
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b; --silver:#c9d4ef; --bronze:#e29a63;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

#window{position:absolute;left:50%;top:50%;width:72rem;height:46rem;transform:translate(-50%,-50%);display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
#window:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}

body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

/* ---------- Sidebar ---------- */
#side{width:16.5rem;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.2rem;position:relative;z-index:2}
/* Le logo contient déjà le nom du serveur: gros logo centré + "Menu F4" dessous.
   Le PNG est carré avec de grandes marges transparentes haut/bas: le conteneur
   est au ratio du contenu réel (~3.5:1) et object-fit:cover coupe le vide */
#brand{display:flex;flex-direction:column;align-items:center;gap:.55rem;padding:.2rem}
#brand .logo{width:12rem;height:3.8rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#brand .logo img{width:100%;height:100%;object-fit:cover}
#brand .logo #brandIco{display:none}
/* Fallback si le logo imgur ne charge pas: tuile dégradé + icône soleil + nom en texte */
#brand .logo.noimg{width:3.4rem;height:3.4rem;border-radius:.9rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#brand .logo.noimg #brandIco{display:flex}
#brand .logo svg{width:1.8rem;height:1.8rem;color:#fff}
#brand b{display:none;font-size:1rem;font-weight:800;letter-spacing:.04em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;white-space:nowrap}
#brand .logo.noimg~b{display:block}
#brand span{font-size:.72rem;color:var(--muted);font-weight:800;letter-spacing:.22em;text-transform:uppercase}
#tabs{margin-top:1.6rem;display:flex;flex-direction:column;gap:.35rem}
.tab{display:flex;align-items:center;gap:.8rem;padding:.8rem .9rem;border-radius:.7rem;color:var(--muted);font-weight:700;font-size:.92rem;cursor:pointer;transition:all .15s ease}
.tab span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tab:hover{color:var(--txt);background:var(--card2)}
.tab.on{color:#fff;background:var(--grad);box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
.tab .cnt{margin-left:auto;background:var(--red);color:#fff;font-size:.65rem;font-weight:800;padding:.12rem .45rem;border-radius:.5rem}
.tab.on .cnt{background:rgba(0,0,0,.25)}
#linksWrap{margin-top:auto}
.sep{font-size:.62rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);margin:1rem .4rem .5rem}
.link{display:flex;align-items:center;gap:.7rem;padding:.6rem .9rem;border-radius:.6rem;color:var(--muted);font-size:.84rem;font-weight:600;cursor:pointer;transition:all .15s ease;border:1px solid transparent}
.link:hover{color:var(--txt);background:var(--card2);border-color:var(--stroke)}
.link svg{width:1rem;height:1rem}
.link .ext{margin-left:auto;width:.8rem;height:.8rem;opacity:.35}
/* Icônes imgur (système de la config) + fallback SVG si l'image ne charge pas */
.tab img.tabImg,.link img.lnkImg{width:1.15rem;height:1.15rem;object-fit:contain;flex-shrink:0}
.icoFb{display:none;align-items:center;justify-content:center;flex-shrink:0}
.icoFb svg{width:1.1rem;height:1.1rem}
.link .icoFb svg{width:1rem;height:1rem}

/* ---------- Main ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.8rem;flex-shrink:0;display:flex;align-items:center;gap:.9rem;padding:0 1.4rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#topTitles{flex:1;min-width:0}
#tabTitle{font-size:1.25rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tabSub{font-size:.78rem;color:var(--muted);font-weight:500}
.searchWrap{display:none;align-items:center;gap:.5rem;background:var(--card);border:1px solid var(--stroke);border-radius:.65rem;padding:.55rem .8rem;width:15rem;transition:border-color .15s}
.searchWrap svg{width:.95rem;height:.95rem;color:var(--muted)}
.searchWrap input{flex:1;min-width:0;background:transparent;border:none;outline:none;color:var(--txt);font-family:inherit;font-size:.85rem;font-weight:600;-webkit-user-select:text;user-select:text}
.searchWrap input::placeholder{color:var(--muted2)}
#moneyChip{display:flex;align-items:center;gap:.55rem;padding:.55rem .95rem;border-radius:.65rem;background:var(--card);border:1px solid var(--stroke);font-weight:800;font-size:.9rem;white-space:nowrap}
#moneyChip svg{width:1rem;height:1rem;color:var(--acc1)}
.iconBtn{width:2.35rem;height:2.35rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0}
.iconBtn svg{width:1rem;height:1rem}
.iconBtn:hover{color:#fff;border-color:var(--stroke2)}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.3rem 1.4rem;position:relative}
::-webkit-scrollbar{width:.45rem;height:.45rem}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}

.page{min-height:100%}
.page.fill{height:100%;display:flex;flex-direction:column;min-height:0}
.fadeIn{animation:fade .25s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:translateY(0)}}

/* ---------- Cards / listes ---------- */
.card{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;display:flex;flex-direction:column;min-height:0;overflow:hidden}
.cardHead{display:flex;align-items:center;gap:.6rem;padding:.85rem 1rem;border-bottom:1px solid var(--stroke);font-weight:800;font-size:.92rem;flex-shrink:0}
.cardHead svg{width:1rem;height:1rem;color:var(--acc2)}
.cardHead .chip{margin-left:auto;font-size:.68rem;background:var(--card2);padding:.18rem .55rem;border-radius:.5rem;color:var(--muted);font-weight:800}
.list{flex:1;min-height:0;overflow-y:auto;padding:.7rem;display:flex;flex-direction:column;gap:.45rem}
.row{display:flex;align-items:center;gap:.7rem;padding:.5rem .65rem;background:rgba(255,255,255,.04);border-radius:.7rem}
.avatar{position:relative;overflow:hidden;width:2.15rem;height:2.15rem;border-radius:50%;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.78rem;color:#fff;flex-shrink:0}
.avatar img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover;opacity:0;transition:opacity .2s ease}
.avatar img.on{opacity:1}
.tx{min-width:0;flex:1}
.tx b{display:block;font-size:.84rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tx span{display:block;font-size:.72rem;color:var(--muted);font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.dot{width:.55rem;height:.55rem;border-radius:50%;flex-shrink:0}
.dot.on{background:var(--green);box-shadow:0 0 .5rem var(--green)}
.dot.off{background:var(--red);box-shadow:0 0 .5rem var(--red)}
.rk{margin-left:auto;font-weight:800;font-size:.78rem;color:var(--muted2);flex-shrink:0}
.rk.r1{color:var(--gold)} .rk.r2{color:var(--silver)} .rk.r3{color:var(--bronze)}
.emptyRow{padding:1rem;text-align:center;color:var(--muted2);font-size:.8rem;font-weight:600}

/* ---------- Accueil ---------- */
.stats{display:grid;grid-template-columns:repeat(4,1fr);gap:1rem;margin-bottom:1.1rem;flex-shrink:0}
.stat{display:flex;align-items:center;gap:.85rem;background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:.95rem 1rem;min-width:0}
.stat .ico{width:2.6rem;height:2.6rem;border-radius:.8rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .35rem 1rem rgba(255,99,79,.3)}
.stat .ico svg{width:1.2rem;height:1.2rem;color:#fff}
.stat span{display:block;font-size:.68rem;color:var(--muted);font-weight:800;text-transform:uppercase;letter-spacing:.06em}
.stat b{display:block;font-size:1rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.cols3{flex:1;min-height:0;display:grid;grid-template-columns:1fr 1fr 1fr;gap:1rem}
/* Bandeau Zone AFK en bas de l'Accueil : carré jaune plein, cliquable, avec un reflet qui passe */
.afkPromo{flex-shrink:0;margin-top:1rem;display:flex;align-items:center;gap:1rem;padding:.95rem 1.15rem;border-radius:1rem;background:linear-gradient(135deg,#ffe36e,#ffc83d);color:#1d1705;cursor:pointer;position:relative;overflow:hidden;box-shadow:0 .5rem 1.6rem rgba(255,200,61,.2);transition:transform .15s ease,box-shadow .15s ease,filter .15s ease}
.afkPromo:hover{transform:translateY(-.12rem);box-shadow:0 .75rem 2.1rem rgba(255,200,61,.34);filter:brightness(1.04)}
.afkPromo:active{transform:scale(.99)}
.afkPromo:after{content:'';position:absolute;top:0;bottom:0;left:-40%;width:28%;background:linear-gradient(100deg,transparent,rgba(255,255,255,.5),transparent);transform:skewX(-20deg);animation:afkShine 4s ease-in-out infinite;pointer-events:none}
@keyframes afkShine{0%,62%{left:-40%}100%{left:130%}}
.afkPromo .aIco{width:2.6rem;height:2.6rem;border-radius:.8rem;background:rgba(29,23,5,.12);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.afkPromo .aIco svg{width:1.25rem;height:1.25rem}
.afkPromo p{flex:1;min-width:0;font-size:1rem;font-weight:800;line-height:1.3}
.afkGo{display:flex;align-items:center;gap:.35rem;flex-shrink:0;background:#1d1705;color:#ffd84d;font-size:.76rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;padding:.55rem .6rem .55rem .9rem;border-radius:.65rem;transition:gap .15s ease}
.afkGo svg{width:.95rem;height:.95rem}
.afkPromo:hover .afkGo{gap:.55rem}

/* ---------- Commandes / warns ---------- */
.cmds{display:flex;flex-direction:column;gap:.6rem}
.cmd{display:flex;align-items:center;gap:1rem;padding:.85rem 1rem;background:var(--card);border:1px solid var(--stroke);border-radius:.8rem;transition:border-color .15s}
.cmd:hover{border-color:var(--stroke2)}
.cmd kbd{font-family:Consolas,monospace;background:rgba(255,122,72,.12);color:var(--acc1);padding:.4rem .7rem;border-radius:.5rem;font-weight:700;font-size:.84rem;border:1px solid rgba(255,122,72,.25);white-space:nowrap}
.cmd p{color:var(--muted);font-size:.86rem;font-weight:500}
.warn{background:var(--card);border:1px solid var(--stroke);border-left:.28rem solid var(--red);border-radius:.8rem;padding:.9rem 1.1rem}
.wTop{display:flex;justify-content:space-between;align-items:center;margin-bottom:.25rem}
.wTop b{font-size:.95rem}
.wDate{font-size:.74rem;color:var(--muted);font-weight:600}
.wReason{font-size:.88rem;font-weight:500;margin-bottom:.6rem;color:var(--txt)}
.wMeta{display:flex;gap:1.2rem;font-size:.78rem;color:var(--muted);font-weight:600}
.wMeta span{display:flex;align-items:center;gap:.35rem}
.wMeta svg{width:.85rem;height:.85rem}
.wMeta b{color:var(--txt)}
.wJail{color:var(--red)!important;font-weight:800}
/* Sections du casier (bans / jails / warns) */
.casSec{display:flex;align-items:center;gap:.5rem;font-size:.74rem;font-weight:800;text-transform:uppercase;letter-spacing:.08em;color:var(--muted2);margin:1.2rem .15rem .6rem}
.casSec:first-child{margin-top:.1rem}
.casSec svg{width:.95rem;height:.95rem;color:var(--acc2)}
.casSec em{font-style:normal;background:var(--card2);color:var(--muted);padding:.1rem .55rem;border-radius:.5rem;font-size:.7rem}
.warn.warnBan{border-left-color:#ff3344}
.warn.warnJail{border-left-color:var(--gold)}

/* ---------- Filtres par catégorie ---------- */
.filters{display:flex;flex-wrap:wrap;gap:.5rem;margin-bottom:1rem}
.fchip{display:inline-flex;align-items:center;gap:.4rem;padding:.45rem .95rem;border-radius:2rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-size:.8rem;font-weight:700;cursor:pointer;transition:all .15s ease}
.fchip:hover{color:var(--txt);border-color:var(--stroke2)}
.fchip.on{background:var(--grad);color:#fff;border-color:transparent;box-shadow:0 .3rem 1rem rgba(255,99,79,.35)}
.fchip em{font-style:normal;font-weight:800;font-size:.68rem;opacity:.65}

/* ---------- Accordéons + cartes (métiers / boutique) ---------- */
.acc{margin-bottom:1rem;border:1px solid var(--stroke);border-radius:1rem;background:var(--card);overflow:hidden}
.accHead{display:flex;align-items:center;gap:.7rem;padding:.9rem 1.1rem;cursor:pointer;font-weight:800;font-size:.95rem}
.accHead:hover{background:rgba(255,255,255,.025)}
.accHead .n{color:var(--muted);font-size:.72rem;font-weight:800;background:var(--card2);padding:.18rem .55rem;border-radius:.45rem}
.accHead .chev{margin-left:auto;display:flex;color:var(--muted);transition:transform .25s ease}
.accHead .chev svg{width:1rem;height:1rem}
.acc.closed .chev{transform:rotate(-90deg)}
.accBody{overflow:hidden;transition:max-height .3s ease}
.grid2{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;padding:.2rem .9rem .9rem}
.jcard{position:relative;display:flex;align-items:center;gap:.8rem;background:rgba(255,255,255,.04);border:1px solid var(--stroke);border-radius:.8rem;padding:.65rem .8rem;cursor:pointer;transition:all .15s ease;min-width:0}
.jcard:hover{transform:translateY(-2px);border-color:var(--stroke2);background:rgba(255,255,255,.07)}
.jcard:active{transform:scale(.98)}
.jcard.vip{border-color:rgba(255,194,75,.4)}
.jcard.vip:hover{border-color:var(--gold)}
.jcard.new{border-color:rgba(255,93,108,.4)}
.jcard.new:hover{border-color:var(--red)}
.jicon{width:2.4rem;height:2.4rem;border-radius:.6rem;object-fit:contain;background:var(--card2);padding:.25rem;flex-shrink:0}
.jfallback{width:2.4rem;height:2.4rem;border-radius:.6rem;display:none;align-items:center;justify-content:center;font-weight:800;font-size:.95rem;color:#fff;background:var(--grad);flex-shrink:0}
.eicon{width:2.4rem;height:2.4rem;border-radius:.6rem;display:flex;align-items:center;justify-content:center;background:var(--card2);flex-shrink:0}
.eicon svg{width:1.1rem;height:1.1rem;color:var(--acc1)}
.price{margin-left:auto;font-weight:800;font-size:.82rem;color:var(--acc1);flex-shrink:0}
.amt{font-style:normal;color:var(--muted);font-weight:800;font-size:.72rem}
.bdg{font-size:.58rem;font-weight:800;padding:.18rem .45rem;border-radius:.4rem;letter-spacing:.06em}
.bdg.vip{background:linear-gradient(135deg,#ffd34b,#ff9d2b);color:#3a2300}
.bdg.new{background:linear-gradient(135deg,#ff5d6c,#ff2e63);color:#fff}
.jcard > .bdg{position:absolute;top:-.45rem;right:-.3rem;box-shadow:0 .2rem .6rem rgba(0,0,0,.4)}

/* ---------- Métiers : colonne de catégories + tuiles carrées ---------- */
/* La colonne reste fixe, seule la grille défile */
.jobsWrap{flex:1;min-height:0;display:flex;gap:.9rem}
.jobsSide{width:12.6rem;flex-shrink:0;min-height:0;display:flex;flex-direction:column;gap:.7rem}
.catCol{flex:0 1 auto;min-height:0;overflow-y:auto;display:flex;flex-direction:column;gap:.25rem;padding:.45rem;background:var(--card);border:1px solid var(--stroke);border-radius:1rem}
.jcat{display:flex;align-items:center;gap:.55rem;padding:.62rem .6rem;border-radius:.65rem;border:1px solid transparent;color:var(--muted);font-weight:700;font-size:.82rem;cursor:pointer;transition:all .15s ease}
.jcat svg{width:1rem;height:1rem}
.jcat span{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.jcat em{font-style:normal;font-size:.66rem;font-weight:800;background:var(--card2);color:var(--muted);padding:.12rem .45rem;border-radius:.45rem;flex-shrink:0}
.jcat:hover{color:var(--txt);background:var(--card2)}
.jcat.on{color:#fff;background:rgba(255,255,255,.08);border-color:var(--stroke2)}
.jcat.on svg{color:var(--acc1)}
.jcat.on em{background:var(--grad);color:#fff}
.jcat.zero{opacity:.4}
/* Bouton rouge « Job perso », sous les catégories */
.persoBtn,.btn.red{background:#d81e2c;color:#fff}
.persoBtn{flex-shrink:0;display:flex;align-items:center;justify-content:center;gap:.5rem;padding:.8rem .6rem;border:none;border-radius:1rem;font-family:inherit;font-weight:800;font-size:.92rem;cursor:pointer;transition:background .15s ease,transform .15s ease}
.persoBtn svg{width:1rem;height:1rem}
.persoBtn:hover,.btn.red:hover{background:#ee2f3e}
.persoBtn:active,.btn.red:active{transform:scale(.98)}
.pSteps{list-style:none;display:flex;flex-direction:column;gap:.75rem;margin:1.15rem 0 1.3rem}
.pSteps li{display:flex;gap:.75rem;align-items:flex-start;font-size:.86rem;font-weight:600;line-height:1.45}
.pSteps b{width:1.6rem;height:1.6rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;flex-shrink:0;font-size:.78rem;margin-top:-.15rem}
.catSep{height:1px;background:var(--stroke);margin:.2rem .35rem}
.jobsPane{flex:1;min-width:0;overflow-y:auto;padding:.25rem .35rem .4rem .1rem}
.gridSq{display:grid;grid-template-columns:repeat(6,1fr);gap:.6rem}
.jsq{position:relative;height:6rem;min-width:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.4rem;padding:.45rem .4rem;text-align:center;background:rgba(255,255,255,.04);border:1px solid var(--stroke);border-radius:.85rem;cursor:pointer;transition:transform .15s ease,border-color .15s ease,background .15s ease}
@supports (aspect-ratio:1/1){.jsq{height:auto;aspect-ratio:1/1}}
.jsq:hover{transform:translateY(-2px);border-color:var(--stroke2);background:rgba(255,255,255,.075)}
.jsq:active{transform:scale(.96)}
.jsq.vip{border-color:rgba(255,194,75,.4)}
.jsq.vip:hover{border-color:var(--gold)}
.jsq.new{border-color:rgba(255,93,108,.4)}
.jsq.new:hover{border-color:var(--red)}
/* VIP + NOUVEAU : le liseré reste doré (comme la version Lua) */
.jsq.vip.new{border-color:rgba(255,194,75,.4)}
.jsq.vip.new:hover{border-color:var(--gold)}
.jsq .jicon,.jsq .jfallback{width:2.7rem;height:2.7rem;border-radius:.7rem}
.jsq .jfallback{font-size:1.1rem}
/* Nom sur 2 lignes max (« Conducteur de Taxi » ne tient pas sur une) */
.jsq b{width:100%;font-size:.72rem;font-weight:700;line-height:1.2;word-break:break-word;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
/* Badge DANS la tuile (un débordement serait rogné par le défilement de la grille) */
.jsq > .bdg{position:absolute;top:.3rem;right:.3rem;font-size:.5rem;padding:.12rem .32rem;box-shadow:0 .2rem .6rem rgba(0,0,0,.4)}
/* Les deux badges : VIP passe dans le coin gauche, NOUVEAU reste à droite */
.jsq.vip.new > .bdg.vip{right:auto;left:.3rem}

/* ---------- États vides ---------- */
.bigEmpty{height:100%;min-height:16rem;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.3rem;color:var(--muted)}
.bigEmpty .bIco{width:4.5rem;height:4.5rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;margin-bottom:.7rem}
.bigEmpty .bIco svg{width:2rem;height:2rem;color:var(--acc2)}
.bigEmpty .bIco.ok svg{color:var(--green)}
.bigEmpty h3{font-size:1.05rem;color:var(--txt)}
.bigEmpty p{font-size:.84rem;font-weight:500}

/* ---------- Popup détails métier ---------- */
/* Le backdrop couvre tout le menu: cliquer dessus ferme UNIQUEMENT le popup,
   rien ne passe au travers (pas d'ouverture d'onglet ou d'autre métier) */
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,8,18,.62);display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity .2s ease;z-index:10}
#modal.open{opacity:1;pointer-events:auto}
#jobCard{width:46rem;max-width:92%;height:31rem;background:linear-gradient(165deg,#1d2348,#131734);border:1px solid var(--stroke2);border-radius:1.1rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6);padding:1.3rem;display:flex;gap:1.3rem;transform:scale(.93) translateY(.6rem);transition:transform .25s cubic-bezier(.2,.85,.3,1.12)}
#modal.open #jobCard{transform:scale(1) translateY(0)}
.jmLeft{width:16.5rem;flex-shrink:0;display:flex;flex-direction:column;min-height:0}
.jmRight{flex:1;min-width:0;display:flex;flex-direction:column;min-height:0}
.jmRight .meta{margin:1rem 0 .8rem}
.jmRight .desc{flex:1;max-height:none;min-height:0}
.dHead{display:flex;align-items:flex-start;gap:.6rem;flex-shrink:0}
.dHead h2{font-size:1.12rem;font-weight:800;line-height:1.2}
.dBadges{margin-top:.35rem;display:flex;gap:.4rem}
.dHead .iconBtn{margin-left:auto}
.meta{display:grid;grid-template-columns:1fr 1fr;gap:.6rem;margin:1rem 0;flex-shrink:0}
.mItem{background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:.55rem .8rem;min-width:0}
.mItem span{display:block;font-size:.62rem;color:var(--muted);text-transform:uppercase;font-weight:800;letter-spacing:.06em}
.mItem b{display:block;font-size:.88rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#modelArea{flex:1;min-height:9rem;border:1px dashed rgba(255,255,255,.14);border-radius:.9rem;background:radial-gradient(ellipse at 50% 85%,rgba(255,122,72,.12),transparent 70%)}
.mnav{display:flex;align-items:center;justify-content:center;gap:1rem;margin:.75rem 0;min-height:2.2rem;flex-shrink:0}
.mbtn{width:2.2rem;height:2.2rem;border-radius:.6rem;background:var(--card2);border:1px solid var(--stroke);color:var(--txt);cursor:pointer;display:flex;align-items:center;justify-content:center;transition:all .15s}
.mbtn svg{width:1rem;height:1rem}
.mbtn:hover{border-color:var(--acc2);color:var(--acc1)}
#mCount{font-size:.8rem;font-weight:800;color:var(--muted)}
.desc{max-height:6.2rem;overflow-y:auto;font-size:.8rem;color:var(--muted);line-height:1.55;margin-bottom:1rem;font-weight:500;white-space:pre-line;-webkit-user-select:text;user-select:text;flex-shrink:0}
.cta{display:flex;gap:.7rem;flex-shrink:0}
.btn{flex:1;padding:.85rem;border-radius:.7rem;border:none;font-weight:800;font-size:.9rem;cursor:pointer;transition:all .15s ease}
.btn.go{background:var(--grad);color:#fff;box-shadow:0 .5rem 1.5rem rgba(255,99,79,.35)}
.btn.go:hover{filter:brightness(1.12)}
.btn.go:active{transform:scale(.97)}
.btn.ghost{background:var(--card2);color:var(--muted);border:1px solid var(--stroke)}
.btn.ghost:hover{color:var(--txt);border-color:var(--stroke2)}

/* ---------- Tuiles de raccourcis ---------- */
.gridC{display:grid;grid-template-columns:1fr 1fr;gap:.8rem}
.ctile{display:flex;align-items:center;gap:.9rem;background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:.85rem 1rem;cursor:pointer;transition:all .15s ease;min-width:0}
.ctile:hover{transform:translateY(-2px);border-color:var(--stroke2);background:var(--card2)}
.ctile:active{transform:scale(.985)}
.ctile .cIco{width:2.7rem;height:2.7rem;border-radius:.7rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .3rem .9rem rgba(255,99,79,.3)}
.ctile .cIco svg{width:1.25rem;height:1.25rem;color:#fff}
.ctile .cTx{flex:1;min-width:0}
.ctile .cTx b{display:block;font-size:.92rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ctile .cTx span{display:block;font-size:.75rem;color:var(--muted);font-weight:500;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ctile .cTag{display:flex;align-items:center;gap:.3rem;font-size:.64rem;font-weight:800;text-transform:uppercase;letter-spacing:.04em;color:var(--muted2);background:rgba(255,255,255,.04);padding:.32rem .55rem;border-radius:.45rem;flex-shrink:0}
.ctile .cTag svg{width:.8rem;height:.8rem}

/* ---------- Popup de saisie d'un raccourci ---------- */
#cmdModal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,8,18,.62);display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity .2s ease;z-index:11}
#cmdModal.open{opacity:1;pointer-events:auto}
#cmdCard{width:31rem;max-width:92%;background:linear-gradient(165deg,#1d2348,#131734);border:1px solid var(--stroke2);border-radius:1.1rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6);padding:1.4rem;transform:scale(.93) translateY(.6rem);transition:transform .25s cubic-bezier(.2,.85,.3,1.12)}
#cmdModal.open #cmdCard{transform:scale(1) translateY(0)}
.cmHint{font-size:.82rem;color:var(--muted);font-weight:500;margin-top:.35rem}
.cmFields{display:flex;flex-direction:column;gap:.85rem;margin:1.1rem 0 .9rem}
.cmField label{display:block;font-size:.68rem;font-weight:800;text-transform:uppercase;letter-spacing:.05em;color:var(--muted);margin-bottom:.4rem}
.cmField label em{font-style:normal;color:var(--muted2);text-transform:none;letter-spacing:0}
.cmField input,.cmField textarea{width:100%;background:var(--card);border:1px solid var(--stroke);border-radius:.65rem;padding:.7rem .85rem;color:var(--txt);font-family:inherit;font-size:.9rem;font-weight:600;outline:none;-webkit-user-select:text;user-select:text;transition:border-color .15s}
.cmField input::placeholder,.cmField textarea::placeholder{color:var(--muted2)}
.cmField input:focus,.cmField textarea:focus{border-color:var(--acc2)}
.cmField textarea{resize:none;height:5rem;line-height:1.45}
.cmPreview{display:flex;align-items:center;gap:.5rem;background:rgba(255,122,72,.08);border:1px solid rgba(255,122,72,.2);border-radius:.6rem;padding:.6rem .8rem;font-family:Consolas,monospace;font-size:.82rem;color:var(--acc1);font-weight:700;word-break:break-word;margin-bottom:1rem;min-height:2.4rem}
.cmPreview svg{width:.9rem;height:.9rem;color:var(--acc1);flex-shrink:0}
.cmPreview span{min-width:0}

/* ---------- Toast ---------- */
#toast{position:absolute;bottom:1.2rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:50;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
    <aside id="side">
        <div id="brand">
            <div class="logo"><span id="brandIco"></span></div>
            <b id="brandName"></b>
            <span id="brandSub"></span>
        </div>
        <nav id="tabs"></nav>
        <div id="linksWrap">
            <div class="sep">Liens utiles</div>
            <nav id="links"></nav>
        </div>
    </aside>
    <main id="main">
        <header id="top">
            <div id="topTitles">
                <h1 id="tabTitle"></h1>
                <p id="tabSub"></p>
            </div>
            <div class="searchWrap" id="searchWrap">
                <span id="searchIco"></span>
                <input id="search" placeholder="Rechercher...">
            </div>
            <div id="moneyChip"><span id="moneyIco"></span><span id="moneyVal"></span></div>
            <button class="iconBtn" id="closeBtn"></button>
        </header>
        <section id="content"></section>
    </main>
    <div id="modal"><div id="jobCard"></div></div>
    <div id="cmdModal"><div id="cmdCard"></div></div>
    <div id="toast"></div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- Icones (style feather, stroke) ---------- */
var ICONS = {
    sun:'<circle cx="12" cy="12" r="4"/><line x1="12" y1="2" x2="12" y2="4"/><line x1="12" y1="20" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.34" y2="6.34"/><line x1="17.66" y1="17.66" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4" y2="12"/><line x1="20" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.34" y2="17.66"/><line x1="17.66" y1="6.34" x2="19.07" y2="4.93"/>',
    home:'<path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/>',
    terminal:'<polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/>',
    briefcase:'<rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/>',
    box:'<path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/>',
    crosshair:'<circle cx="12" cy="12" r="10"/><line x1="22" y1="12" x2="18" y2="12"/><line x1="6" y1="12" x2="2" y2="12"/><line x1="12" y1="6" x2="12" y2="2"/><line x1="12" y1="22" x2="12" y2="18"/>',
    shield:'<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>',
    shieldOk:'<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><polyline points="9 11.5 11 13.5 15 9.5"/>',
    cart:'<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>',
    tool:'<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
    msg:'<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>',
    book:'<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/>',
    wallet:'<rect x="1" y="4" width="22" height="16" rx="2"/><line x1="1" y1="10" x2="23" y2="10"/>',
    clock:'<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
    users:'<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
    star:'<polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/>',
    x:'<line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>',
    chev:'<polyline points="6 9 12 15 18 9"/>',
    chevL:'<polyline points="15 18 9 12 15 6"/>',
    chevR:'<polyline points="9 18 15 12 9 6"/>',
    search:'<circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>',
    coin:'<circle cx="12" cy="12" r="10"/><path d="M12 6v12"/><path d="M15.5 9.5c0-1.4-1.57-2.5-3.5-2.5s-3.5 1.1-3.5 2.5 1.57 2.5 3.5 2.5 3.5 1.1 3.5 2.5-1.57 2.5-3.5 2.5-3.5-1.1-3.5-2.5"/>',
    zap:'<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>',
    external:'<path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/>',
    megaphone:'<path d="M3 11l15-5v12L3 13v-2z"/><path d="M18 8a3 3 0 0 1 0 6"/><path d="M6 13v3a2 2 0 0 0 2 2h1a2 2 0 0 0 2-2v-2"/>',
    send:'<line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/>',
    help:'<circle cx="12" cy="12" r="10"/><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/><line x1="12" y1="17" x2="12.01" y2="17"/>',
    alert:'<path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/>',
    car:'<path d="M5 11l1.5-4.5A2 2 0 0 1 8.4 5h7.2a2 2 0 0 1 1.9 1.5L19 11"/><path d="M3 13a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v3a1 1 0 0 1-1 1h-1"/><path d="M4 17H3"/><circle cx="7.5" cy="16.5" r="1.5"/><circle cx="16.5" cy="16.5" r="1.5"/>',
    edit:'<path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.12 2.12 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/>',
    mute:'<polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/>',
    lock:'<rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
    moon:'<path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>',
    grid:'<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/>',
    heart:'<path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/>',
    landmark:'<line x1="3" y1="22" x2="21" y2="22"/><line x1="6" y1="18" x2="6" y2="11"/><line x1="10" y1="18" x2="10" y2="11"/><line x1="14" y1="18" x2="14" y2="11"/><line x1="18" y1="18" x2="18" y2="11"/><polygon points="12 2 20 7 4 7"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(ICONS[n]||ICONS.star)+'</svg>';}

var TABMETA = {
    welcome:  {icon:'home',      sub:"Vue d'ensemble du serveur"},
    commands: {icon:'terminal',  sub:"Cliquez sur un raccourci pour l'exécuter", search:1},
    jobs:     {icon:'briefcase', sub:"Choisissez votre prochain métier", search:1},
    entities: {icon:'box',       sub:"Achetez vos entités", search:1},
    shipments:{icon:'crosshair', sub:"Caisses d'armes disponibles", search:1},
    warns:    {icon:'shield',    sub:"Votre casier : jails et bans"}
};

var state = {tab:null, search:'', catFilter:null, casFilter:null, job:null, cmd:null, mIdx:1, closing:false, _jobs:[], _items:[], _cmds:[], _ship:false, _mt:0};

/* ---------- Helpers ---------- */
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function snd(){try{gmod.PlaySound('click');}catch(e){}}
function tabData(id){for(var i=0;i<DATA.tabs.length;i++){if(DATA.tabs[i].id===id)return DATA.tabs[i];}return null;}
function matchSearch(s){return !state.search || String(s).toLowerCase().indexOf(state.search)>=0;}
/* Avatar Steam si on connait le SteamID64, sinon initiales sur degrade */
var AVATARS={}, AVREQ={};
function avatar(n,id){
    n=String(n||'?');var h=0;
    for(var i=0;i<n.length;i++)h=(h*31+n.charCodeAt(i))%360;
    var p=n.trim().split(/\s+/);
    var ini=((p[0]?p[0].charAt(0):'?')+(p[1]?p[1].charAt(0):'')).toUpperCase();
    var at=(id&&/^[0-9]{17}$/.test(String(id)))?' data-av="'+esc(id)+'"':'';
    return '<div class="avatar"'+at+' style="background:linear-gradient(135deg,hsl('+h+',65%,52%),hsl('+((h+45)%360)+',65%,40%))">'+esc(ini)+'</div>';
}
/* L'image se pose par-dessus les initiales: si elle ne charge pas, on garde le fallback */
function applyAvatar(el,url){
    if(!url||el.getAttribute('data-avok'))return;
    el.setAttribute('data-avok','1');
    var im=document.createElement('img');
    im.onload=function(){im.className='on';};
    im.onerror=function(){el.removeAttribute('data-avok');if(im.parentNode)im.parentNode.removeChild(im);};
    im.src=url;
    el.appendChild(im);
}
/* Apres chaque rendu: on applique les URLs connues et on demande les manquantes au Lua */
function hydrateAvatars(root){
    (root||document).querySelectorAll('.avatar[data-av]').forEach(function(el){
        var id=el.getAttribute('data-av');
        if(!id)return;
        if(AVATARS[id]){applyAvatar(el,AVATARS[id]);return;}
        if(AVREQ[id])return;
        AVREQ[id]=1;
        try{gmod.RequestAvatar(id);}catch(e){}
    });
}
/* Appele par le Lua quand l'URL Steam est resolue */
window.SF4Avatar=function(id,url){
    if(!id||!url)return;
    AVATARS[id]=url;
    document.querySelectorAll('.avatar[data-av="'+id+'"]').forEach(function(el){applyAvatar(el,url);});
};
function linkIcon(n){
    n=(n||'').toLowerCase();
    if(n.indexOf('bout')>=0||n.indexOf('shop')>=0)return 'cart';
    if(n.indexOf('work')>=0)return 'tool';
    if(n.indexOf('disc')>=0)return 'msg';
    if(n.indexOf('regl')>=0||n.indexOf('règl')>=0)return 'book';
    return 'external';
}
var toastTimer;
function toast(msg){
    var t=document.getElementById('toast');
    t.textContent=msg;t.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer=setTimeout(function(){t.classList.remove('show');},1600);
}

/* ---------- Sidebar ---------- */
/* Icône imgur (off=repos, on=survol/actif) avec fallback SVG, comme le système config d'origine */
function imgurIco(off,active,cls,fbIcon){
    if(!off)return I(fbIcon);
    return '<img class="'+cls+'" src="'+esc(active||off)+'" onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'">'
        +'<span class="icoFb">'+I(fbIcon)+'</span>';
}
function hoverSwap(el,sel,off,on){
    var im=el.querySelector(sel);
    if(!im||!off||!on)return;
    var pre=new Image();pre.src=on;
    el.addEventListener('mouseenter',function(){if(!el.classList.contains('on'))im.src=on;});
    el.addEventListener('mouseleave',function(){if(!el.classList.contains('on'))im.src=off;});
}
function renderSidebar(){
    var nav=document.getElementById('tabs');nav.innerHTML='';
    DATA.tabs.forEach(function(t){
        var m=TABMETA[t.id]||{icon:'star'};
        var on=t.iconOn||t.iconOff;
        var el=document.createElement('div');
        el.className='tab'+(state.tab===t.id?' on':'');
        el.dataset.id=t.id;
        if(t.iconOff){el.dataset.off=t.iconOff;el.dataset.on=on;}
        var cnt='';
        if(t.id==='warns'&&t.data){var _cn=((t.data.warns||[]).length)+((t.data.jails||[]).length)+((t.data.bans||[]).length);if(_cn)cnt='<span class="cnt">'+_cn+'</span>';}
        el.innerHTML=imgurIco(t.iconOff,(state.tab===t.id?on:t.iconOff),'tabImg',m.icon)+'<span>'+esc(t.name)+'</span>'+cnt;
        el.onclick=function(){if(state.tab!==t.id){snd();openTab(t.id);}};
        hoverSwap(el,'img.tabImg',t.iconOff,on);
        nav.appendChild(el);
    });
    var lk=document.getElementById('links');lk.innerHTML='';
    (DATA.links||[]).forEach(function(l){
        var el=document.createElement('div');
        el.className='link';
        el.innerHTML=imgurIco(l.iconOff,l.iconOff,'lnkImg',linkIcon(l.name))+'<span>'+esc(l.name)+'</span><span class="ext">'+I('external')+'</span>';
        el.onclick=function(){snd();try{gmod.OpenLink(l.link);}catch(e){}};
        hoverSwap(el,'img.lnkImg',l.iconOff,l.iconOn);
        lk.appendChild(el);
    });
}

/* ---------- Renderers ---------- */
function stat(ic,label,val){
    return '<div class="stat"><div class="ico">'+I(ic)+'</div><div class="tx"><span>'+label+'</span><b>'+esc(val)+'</b></div></div>';
}
function emptyRow(msg){return '<div class="emptyRow">'+esc(msg)+'</div>';}
function bigEmpty(ic,title,sub,ok){
    return '<div class="bigEmpty"><div class="bIco'+(ok?' ok':'')+'">'+I(ic)+'</div><h3>'+esc(title)+'</h3><p>'+esc(sub)+'</p></div>';
}
function accHtml(title,count,inner){
    return '<div class="acc"><div class="accHead"><span class="n">'+count+'</span>'+esc(title)+'<span class="chev">'+I('chev')+'</span></div><div class="accBody">'+inner+'</div></div>';
}
/* Pastilles de filtre par catégorie: un clic filtre, re-clic = affichage complet */
function catFilters(cats,countFn){
    if(!cats||cats.length<2)return '';
    var h='<div class="filters">';
    cats.forEach(function(c){
        var n=countFn?countFn(c):0;
        if(!n)return;
        h+='<span class="fchip'+(state.catFilter===c?' on':'')+'" data-f="'+esc(c)+'">'+esc(c)+'<em>'+n+'</em></span>';
    });
    return h+'</div>';
}

function rWelcome(d){
    var p=d.player||{};
    var html='<div class="stats">'
        +stat('wallet','Portefeuille',p.money||'0')
        +stat('briefcase','Métier actuel',p.job||'—')
        +stat('coin','Suncoins',p.suncoins||'0')
        +stat('zap','AFKCoins',p.afkcoins||'0')
    +'</div><div class="cols3">';

    var st=d.staff||[];
    html+='<div class="card"><div class="cardHead">'+I('users')+'Staff connecté<span class="chip">'+st.length+'</span></div><div class="list">';
    if(!st.length)html+=emptyRow('Aucun staff connecté');
    st.forEach(function(s){
        html+='<div class="row">'+avatar(s.name,s.id64)+'<div class="tx"><b>'+esc(s.name)+'</b><span>'+esc(s.rank)+'</span></div><div class="dot '+(s.admin?'on':'off')+'"></div></div>';
    });
    html+='</div></div>';

    var rc=d.rich||[];
    html+='<div class="card"><div class="cardHead">'+I('coin')+'Les plus riches<span class="chip">TOP 10</span></div><div class="list">';
    if(!rc.length)html+=emptyRow('Personne à afficher');
    rc.forEach(function(r,i){
        html+='<div class="row">'+avatar(r.name,r.id64)+'<div class="tx"><b>'+esc(r.name)+'</b><span>'+esc(r.money)+'</span></div><span class="rk r'+(i+1)+'">#'+(i+1)+'</span></div>';
    });
    html+='</div></div>';

    var ac=d.active||[];
    html+='<div class="card"><div class="cardHead">'+I('clock')+'Actifs du mois<span class="chip">TOP 3</span></div><div class="list">';
    if(!ac.length)html+=emptyRow('Pas encore de classement');
    ac.forEach(function(a,i){
        html+='<div class="row">'+avatar(a.name,a.id64)+'<div class="tx"><b>'+esc(a.name)+'</b><span>'+esc(a.time)+'</span></div><span class="rk r'+(i+1)+'">#'+(i+1)+'</span></div>';
    });
    html+='</div></div></div>';

    // Bandeau Zone AFK : un clic ferme le F4 et envoie le joueur en zone AFK
    html+='<div class="afkPromo" id="afkPromo"><div class="aIco">'+I('moon')+'</div>'
        +'<p>Reçois des Suncoins gratuitement en restant dans notre Zone AFK !</p>'
        +'<span class="afkGo">Y aller'+I('chevR')+'</span></div>';
    return html;
}

function cmdIcon(k){
    var m={chat:'msg',drop:'box',gang:'users',doors:'home',action:'edit',letter:'book',money:'wallet'};
    if(m[k])return m[k];
    if(k&&ICONS[k])return k;
    return 'zap';
}
function rCommands(d){
    state._cmds=d.shortcuts||[];
    var items=[];
    state._cmds.forEach(function(c,i){
        if(matchSearch(c.name)||matchSearch(c.desc))items.push({c:c,i:i});
    });
    if(!items.length)return bigEmpty('search','Aucun raccourci','Essayez une autre recherche.');
    var html='<div class="gridC">';
    items.forEach(function(o){
        var c=o.c;
        var direct=!(c.fields&&c.fields.length);
        html+='<div class="ctile" data-c="'+o.i+'">'
            +'<div class="cIco">'+I(cmdIcon(c.icon))+'</div>'
            +'<div class="cTx"><b>'+esc(c.name)+'</b><span>'+esc(c.desc)+'</span></div>'
            +'<div class="cTag">'+(direct?I('zap')+'<span>Direct</span>':I('edit')+'<span>Saisie</span>')+'</div>'
        +'</div>';
    });
    return html+'</div>';
}

/* Icône d'une catégorie de métiers d'après son nom ("illégal" contient "légal": testé avant) */
function catIcon(n){
    n=String(n||'').toLowerCase();
    if(n.indexOf('illég')>=0||n.indexOf('illeg')>=0)return 'alert';
    if(n.indexOf('police')>=0||n.indexOf('gendarm')>=0)return 'shield';
    if(n.indexOf('mairie')>=0||n.indexOf('gouv')>=0)return 'landmark';
    if(n.indexOf('service')>=0||n.indexOf('public')>=0)return 'heart';
    if(n.indexOf('fun')>=0||n.indexOf('vip')>=0)return 'star';
    return 'briefcase';
}
/* Métiers : catégories en colonne à gauche (« Tous » = toutes, avec un titre par
   catégorie), tuiles carrées à droite avec seulement l'icône et le nom.
   Salaire et places restent dans le popup de détail. */
function rJobs(d){
    state._jobs=[];
    var cats=d.categories||[];
    if(!cats.length)return bigEmpty('briefcase','Aucun métier','Aucune catégorie configurée.');
    var byCat={}, total=0;
    cats.forEach(function(c){
        byCat[c]=(d.jobs||[]).filter(function(j){return j.cat===c&&matchSearch(j.name);});
        total+=byCat[c].length;
    });
    if(state.catFilter&&!byCat[state.catFilter])state.catFilter=null;
    var sel=state.catFilter;

    function catItem(key,label,ic,n){
        var on=(sel||'')===key;
        return '<div class="jcat'+(on?' on':'')+(n?'':' zero')+'" data-jc="'+esc(key)+'">'+I(ic)+'<span>'+esc(label)+'</span><em>'+n+'</em></div>';
    }
    var col='<div class="catCol">'+catItem('','Tous','grid',total)+'<div class="catSep"></div>';
    cats.forEach(function(c){col+=catItem(c,c,catIcon(c),byCat[c].length);});
    col+='</div>';
    state._perso=d.perso||null;
    if(d.perso)col+='<button class="persoBtn" data-perso="1">'+I('star')+esc(d.perso.nom)+'</button>';

    function tiles(jobs){
        var h='';
        jobs.forEach(function(j){
            var gi=state._jobs.length;state._jobs.push(j);
            h+='<div class="jsq'+(j.vip?' vip':'')+(j.new?' new':'')+'" data-j="'+gi+'" title="'+esc(j.name)+'">'
                +(j.icon?'<img class="jicon" src="'+esc(j.icon)+'" onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'">':'')
                +'<div class="jfallback"'+(j.icon?'':' style="display:flex"')+'>'+esc(String(j.name||'?').charAt(0).toUpperCase())+'</div>'
                +'<b>'+esc(j.name)+'</b>'
                +(j.vip?'<span class="bdg vip">VIP</span>':'')+(j.new?'<span class="bdg new">NOUVEAU</span>':'')
            +'</div>';
        });
        return '<div class="gridSq">'+h+'</div>';
    }
    var pane='';
    if(sel){
        pane=byCat[sel].length?tiles(byCat[sel])
            :bigEmpty('search','Aucun métier ici',total?'Essayez « Tous » ou une autre catégorie.':'Essayez une autre recherche.');
    }else{
        cats.forEach(function(c){
            if(!byCat[c].length)return;
            pane+=casSection(catIcon(c),c,byCat[c].length)+tiles(byCat[c]);
        });
        if(!pane)pane=bigEmpty('search','Aucun métier trouvé','Essayez une autre recherche.');
    }
    return '<div class="jobsWrap"><div class="jobsSide">'+col+'</div><div class="jobsPane">'+pane+'</div></div>';
}

function rShop(d,ic,ship){
    state._items=[];state._ship=ship;
    var chips=catFilters((d.cats||[]).map(function(c){return c.name;}),function(name){
        var c=(d.cats||[]).filter(function(x){return x.name===name;})[0];
        return c?(c.items||[]).length:0;
    });
    var html='';
    (d.cats||[]).forEach(function(c){
        if(state.catFilter&&state.catFilter!==c.name)return;
        var items=(c.items||[]).filter(function(it){return matchSearch(it.name);});
        if(!items.length)return;
        var rows='';
        items.forEach(function(it){
            var gi=state._items.length;state._items.push(it);
            rows+='<div class="jcard ecard" data-e="'+gi+'"><div class="eicon">'+I(ic)+'</div>'
                +'<div class="tx"><b>'+esc(it.name)+(it.amount?' <em class="amt">×'+it.amount+'</em>':'')+'</b><span>Cliquez pour acheter</span></div>'
                +'<span class="price">'+esc(it.price)+'</span></div>';
        });
        html+=accHtml(c.name,items.length,'<div class="grid2">'+rows+'</div>');
    });
    if(!html)html=bigEmpty('search','Aucun résultat','Essayez une autre recherche.');
    return chips+html;
}

function casSection(ic,title,n){
    return '<div class="casSec">'+I(ic)+'<span>'+esc(title)+'</span><em>'+n+'</em></div>';
}
function casChip(key,label,n,active){
    return '<span class="fchip'+(active?' on':'')+'" data-cf="'+key+'">'+esc(label)+'<em>'+n+'</em></span>';
}
function rWarns(d){
    var js=d.jails||[], bs=d.bans||[];
    if(!js.length&&!bs.length)
        return bigEmpty('shieldOk','Casier vierge',"Aucune sanction à votre actif. Continuez comme ça !",true);

    // Filtre Tout / Bans / Jails : affiché seulement s'il y a les deux types
    var canFilter=js.length>0&&bs.length>0;
    var f=canFilter?(state.casFilter||'all'):'all';

    var html='';
    if(canFilter){
        html+='<div class="filters">'
            +casChip('all','Tout',js.length+bs.length,f==='all')
            +casChip('bans','Bans',bs.length,f==='bans')
            +casChip('jails','Jails',js.length,f==='jails')
        +'</div>';
    }

    // Bannissements (SAM)
    if((f==='all'||f==='bans')&&bs.length){
        html+=casSection('alert','Bannissements',bs.length)+'<div class="cmds">';
        bs.forEach(function(b,i){
            html+='<div class="warn warnBan"><div class="wTop"><b>Ban #'+(i+1)+'</b><span class="wDate">'+esc(b.date)+'</span></div>'
                +'<p class="wReason">'+esc(b.reason)+'</p>'
                +'<div class="wMeta"><span>'+I('users')+'Par&nbsp;<b>'+esc(b.admin)+'</b></span>'
                +'<span class="wJail">'+I('clock')+esc(b.len)+'</span></div></div>';
        });
        html+='</div>';
    }

    // Prisons (jail)
    if((f==='all'||f==='jails')&&js.length){
        html+=casSection('lock','Prisons (jail)',js.length)+'<div class="cmds">';
        js.forEach(function(j,i){
            html+='<div class="warn warnJail"><div class="wTop"><b>Jail #'+(i+1)+'</b><span class="wDate">'+esc(j.date)+'</span></div>'
                +'<p class="wReason">'+esc(j.reason)+'</p>'
                +'<div class="wMeta"><span>'+I('users')+'Par&nbsp;<b>'+esc(j.admin)+'</b></span>'
                +'<span class="wJail">'+I('clock')+esc(j.dur)+'</span></div></div>';
        });
        html+='</div>';
    }

    return html;
}

/* ---------- Contenu ---------- */
function renderContent(anim){
    var c=document.getElementById('content');
    var t=tabData(state.tab);
    var html='';
    if(t){
        var d=t.data||{};
        if(state.tab==='welcome')html=rWelcome(d);
        else if(state.tab==='commands')html=rCommands(d);
        else if(state.tab==='jobs')html=rJobs(d);
        else if(state.tab==='entities')html=rShop(d,'box',false);
        else if(state.tab==='shipments')html=rShop(d,'crosshair',true);
        else if(state.tab==='warns')html=rWarns(d);
        else html=bigEmpty('star',t.name,'Rien à afficher.');
    }
    var cls='page'+((state.tab==='welcome'||state.tab==='jobs')?' fill':'')+(anim===false?'':' fadeIn');
    c.innerHTML='<div class="'+cls+'">'+html+'</div>';
    bindContent();
}

function bindContent(){
    var c=document.getElementById('content');
    c.querySelectorAll('.acc').forEach(function(acc){
        var body=acc.querySelector('.accBody');
        body.style.maxHeight=body.scrollHeight+'px';
        acc.querySelector('.accHead').onclick=function(){
            snd();
            var closed=acc.classList.toggle('closed');
            body.style.maxHeight=closed?'0px':body.scrollHeight+'px';
        };
    });
    c.querySelectorAll('[data-f]').forEach(function(el){
        el.onclick=function(){
            snd();
            var f=el.dataset.f;
            state.catFilter=(state.catFilter===f)?null:f;
            renderContent(false);
        };
    });
    c.querySelectorAll('[data-jc]').forEach(function(el){
        el.onclick=function(){
            var f=el.dataset.jc||null;
            if(state.catFilter===f)return;
            snd();
            state.catFilter=f;
            renderContent(false);
        };
    });
    c.querySelectorAll('[data-perso]').forEach(function(el){
        el.onclick=function(){snd();openPerso();};
    });
    c.querySelectorAll('[data-cf]').forEach(function(el){
        el.onclick=function(){
            snd();
            state.casFilter=el.dataset.cf;
            renderContent(false);
        };
    });
    c.querySelectorAll('[data-j]').forEach(function(el){
        el.onclick=function(){snd();var j=state._jobs[parseInt(el.dataset.j,10)];if(j)openDrawer(j);};
    });
    c.querySelectorAll('[data-c]').forEach(function(el){
        el.onclick=function(){snd();openCmd(parseInt(el.dataset.c,10));};
    });
    c.querySelectorAll('[data-e]').forEach(function(el){
        el.onclick=function(){
            snd();
            var it=state._items[parseInt(el.dataset.e,10)];
            if(!it)return;
            try{if(state._ship)gmod.BuyShipment(it.buy);else gmod.BuyEntity(it.buy);}catch(e){}
            toast('Achat envoyé : '+it.name);
        };
    });
    var afk=document.getElementById('afkPromo');
    if(afk)afk.onclick=function(){snd();try{gmod.GoAFK();}catch(e){}};
    hydrateAvatars(c);
}

/* ---------- Onglets ---------- */
function openTab(id){
    state.tab=id;state.search='';state.catFilter=null;state.casFilter=null;
    document.getElementById('search').value='';
    var m=TABMETA[id]||{};
    var t=tabData(id);
    document.getElementById('tabTitle').textContent=t?t.name:'';
    document.getElementById('tabSub').textContent=m.sub||'';
    document.getElementById('searchWrap').style.display=m.search?'flex':'none';
    document.querySelectorAll('#tabs .tab').forEach(function(el){
        var act=el.dataset.id===id;
        el.classList.toggle('on',act);
        var im=el.querySelector('img.tabImg');
        if(im&&el.dataset.off)im.src=act?el.dataset.on:el.dataset.off;
    });
    closeDrawer();
    closeCmd();
    renderContent();
    try{gmod.RequestData();}catch(e){}
}

/* ---------- Popup détails métier ---------- */
function mItem(label,val){return '<div class="mItem"><span>'+label+'</span><b>'+esc(val)+'</b></div>';}

function openDrawer(j){
    state.job=j;
    var n=j.models||1;
    state.mIdx=1+Math.floor(Math.random()*n);
    var dr=document.getElementById('jobCard');
    dr.innerHTML='<div class="jmLeft">'
            +'<div id="modelArea"></div>'
            +(n>1
                ?'<div class="mnav"><button class="mbtn" id="mPrev">'+I('chevL')+'</button><span id="mCount">'+state.mIdx+' / '+n+'</span><button class="mbtn" id="mNext">'+I('chevR')+'</button></div>'
                :'<div class="mnav"></div>')
        +'</div>'
        +'<div class="jmRight">'
            +'<div class="dHead"><div><h2>'+esc(j.name)+'</h2><div class="dBadges">'
                +(j.vip?'<span class="bdg vip">VIP</span>':'')+(j.new?'<span class="bdg new">NOUVEAU</span>':'')
            +'</div></div><button class="iconBtn" id="dClose">'+I('x')+'</button></div>'
            +'<div class="meta">'
                +mItem('Salaire',j.salary)
                +mItem('Places',j.count+' / '+(j.max>0?j.max:'∞'))
                +mItem('Catégorie',j.cat)
                +mItem('Apparences',n)
            +'</div>'
            +'<div class="desc">'+esc(j.desc||'Aucune description.')+'</div>'
            +'<div class="cta"><button class="btn ghost" id="dCancel">Fermer</button><button class="btn go" id="dGo">Changer de métier</button></div>'
        +'</div>';
    document.getElementById('modal').classList.add('open');
    document.getElementById('dClose').onclick=function(){snd();closeDrawer();};
    document.getElementById('dCancel').onclick=function(){snd();closeDrawer();};
    document.getElementById('dGo').onclick=function(){
        snd();
        if(!state.job)return;
        toast('Changement de métier demandé');
        try{gmod.SelectJob(state.job.name,state.mIdx);}catch(e){}
    };
    if(n>1){
        document.getElementById('mPrev').onclick=function(){snd();navModel(-1);};
        document.getElementById('mNext').onclick=function(){snd();navModel(1);};
    }
    clearTimeout(state._mt);
    state._mt=setTimeout(placeModel,280);
}

function placeModel(){
    if(!state.job)return;
    var area=document.getElementById('modelArea');
    if(!area)return;
    var r=area.getBoundingClientRect();
    try{gmod.ShowModel(state.job.name,state.mIdx,r.left,r.top,r.width,r.height);}catch(e){}
}

function navModel(dir){
    if(!state.job)return;
    var n=state.job.models||1;
    state.mIdx=Math.min(n,Math.max(1,state.mIdx+dir));
    var c=document.getElementById('mCount');
    if(c)c.textContent=state.mIdx+' / '+n;
    try{gmod.UpdateModel(state.job.name,state.mIdx);}catch(e){}
}

function closeDrawer(){
    if(!state.job)return;
    state.job=null;
    clearTimeout(state._mt);
    try{gmod.HideModel();}catch(e){}
    document.getElementById('modal').classList.remove('open');
}

/* ---------- Popup de saisie d'un raccourci ---------- */
function buildCmdText(c,vals){
    var parts=[c.cmd];
    (vals||[]).forEach(function(v){if(v)parts.push(v);});
    return parts.join(' ');
}
function sendCmd(c,vals){
    try{gmod.RunCommand(buildCmdText(c,vals),c.console===true);}catch(e){}
    // Une commande exécutée ferme le menu F4
    requestClose();
}
function openCmd(i){
    var c=state._cmds[i];
    if(!c)return;
    // Pas de champ -> envoi direct (et fermeture du menu)
    if(!c.fields||!c.fields.length){
        sendCmd(c,[]);
        return;
    }
    state.cmd=c;
    var card=document.getElementById('cmdCard');
    var fh='';
    c.fields.forEach(function(f,fi){
        var ph=esc(f.placeholder||'');
        var lab=esc(f.label)+(f.optional?' <em>(optionnel)</em>':'');
        if(f.area)
            fh+='<div class="cmField"><label>'+lab+'</label><textarea data-fi="'+fi+'" placeholder="'+ph+'"></textarea></div>';
        else
            fh+='<div class="cmField"><label>'+lab+'</label><input type="text" data-fi="'+fi+'" placeholder="'+ph+'"></div>';
    });
    card.innerHTML='<div class="dHead"><div><h2>'+esc(c.name)+'</h2></div><button class="iconBtn" id="cmClose">'+I('x')+'</button></div>'
        +'<p class="cmHint">'+esc(c.desc)+'</p>'
        +'<div class="cmFields">'+fh+'</div>'
        +'<div class="cmPreview">'+I('terminal')+'<span id="cmPrev"></span></div>'
        +'<div class="cta"><button class="btn ghost" id="cmCancel">Annuler</button><button class="btn go" id="cmSend">Envoyer</button></div>';
    document.getElementById('cmdModal').classList.add('open');

    var inputs=[].slice.call(card.querySelectorAll('[data-fi]'));
    function vals(){return inputs.map(function(el){return el.value.trim();});}
    function refresh(){document.getElementById('cmPrev').textContent=buildCmdText(c,vals());}
    function doSend(){
        var v=vals();
        for(var k=0;k<c.fields.length;k++){
            if(!c.fields[k].optional&&!v[k]){
                toast('Veuillez remplir : '+c.fields[k].label);
                inputs[k].focus();
                return;
            }
        }
        // sendCmd exécute la commande puis ferme le menu F4
        sendCmd(c,v);
    }
    inputs.forEach(function(el){
        el.addEventListener('input',refresh);
        el.addEventListener('keydown',function(e){
            if(e.keyCode===13&&el.tagName!=='TEXTAREA'){e.preventDefault();doSend();}
        });
    });
    refresh();
    document.getElementById('cmClose').onclick=function(){snd();closeCmd();};
    document.getElementById('cmCancel').onclick=function(){snd();closeCmd();};
    document.getElementById('cmSend').onclick=function(){snd();doSend();};
    setTimeout(function(){if(inputs[0])inputs[0].focus();},60);
}
/* « Job perso » : comment l'acheter, puis le lien de la boutique. Même popup que les raccourcis (closeCmd la ferme). */
function openPerso(){
    var p=state._perso;
    if(!p)return;
    state.cmd={perso:true};
    document.getElementById('cmdCard').innerHTML='<div class="dHead"><div><h2>'+esc(p.titre)+'</h2></div><button class="iconBtn" id="cmClose">'+I('x')+'</button></div>'
        +'<p class="cmHint">'+esc(p.texte)+'</p>'
        +'<ol class="pSteps">'+(p.etapes||[]).map(function(t,i){return '<li><b>'+(i+1)+'</b><span>'+esc(t)+'</span></li>';}).join('')+'</ol>'
        +'<div class="cta"><button class="btn ghost" id="cmCancel">Fermer</button><button class="btn red" id="cmSend">'+esc(p.bouton)+'</button></div>';
    document.getElementById('cmdModal').classList.add('open');
    document.getElementById('cmClose').onclick=function(){snd();closeCmd();};
    document.getElementById('cmCancel').onclick=function(){snd();closeCmd();};
    document.getElementById('cmSend').onclick=function(){snd();try{gmod.OpenLink(p.lien);}catch(e){}};
}
function closeCmd(){
    if(!state.cmd)return;
    state.cmd=null;
    document.getElementById('cmdModal').classList.remove('open');
}

/* ---------- Fermeture ---------- */
function requestClose(){
    if(state.closing)return;
    state.closing=true;
    closeDrawer();closeCmd();
    document.body.classList.add('closing');
    setTimeout(function(){try{gmod.CloseMenu();}catch(e){}},180);
}
window.SF4Close=function(){
    if(state.closing)return;
    state.closing=true;
    document.body.classList.add('closing');
};

/* ---------- Mise à jour des données depuis le Lua ---------- */
window.SF4Update=function(d){
    if(!d||!d.tabs)return;
    DATA=d;
    document.getElementById('moneyVal').textContent=(DATA.player&&DATA.player.money)||'';
    renderSidebar();
    if(!tabData(state.tab)){
        if(DATA.tabs.length)openTab(DATA.tabs[0].id);
        return;
    }
    renderContent(false);
};

/* ---------- Init ---------- */
function init(){
    document.getElementById('brandIco').innerHTML=I('sun');
    // Logo + titre depuis la config (fallback: tuile dégradé + icône soleil)
    document.getElementById('brandName').textContent=(DATA.brand&&DATA.brand.name)||'Sunset EasyRP';
    document.getElementById('brandSub').textContent=(DATA.brand&&DATA.brand.sub)||'Menu F4';
    var lg=document.querySelector('#brand .logo');
    if(DATA.logo){
        var lim=document.createElement('img');
        lim.src=DATA.logo;
        lim.onerror=function(){lim.style.display='none';lg.className='logo noimg';};
        lg.insertBefore(lim,lg.firstChild);
    }else{
        lg.className='logo noimg';
    }
    document.getElementById('searchIco').innerHTML=I('search');
    document.getElementById('moneyIco').innerHTML=I('wallet');
    document.getElementById('closeBtn').innerHTML=I('x');
    document.getElementById('moneyVal').textContent=(DATA.player&&DATA.player.money)||'';
    document.getElementById('closeBtn').onclick=function(){snd();requestClose();};
    // Un popup ouvert: le clic hors du menu ferme d'abord le popup, pas tout le menu
    document.getElementById('dim').onclick=function(){
        if(state.cmd){snd();closeCmd();return;}
        if(state.job){snd();closeDrawer();return;}
        requestClose();
    };
    document.getElementById('search').addEventListener('input',function(){
        state.search=this.value.toLowerCase();
        renderContent(false);
    });
    document.addEventListener('keydown',function(e){
        if(e.keyCode===115){e.preventDefault();requestClose();}
    });
    // Backdrop du popup métier: cliquer à côté de la carte ferme le popup
    // (le backdrop bloque tout, rien ne s'ouvre en dessous)
    document.getElementById('modal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#jobCard'))return;
        snd();closeDrawer();
    });
    // Idem pour le popup de saisie d'un raccourci
    document.getElementById('cmdModal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#cmdCard'))return;
        snd();closeCmd();
    });
    renderSidebar();
    if(DATA.tabs&&DATA.tabs.length)openTab(DATA.tabs[0].id);
    // Signale au Lua que la page est prête pour récupérer le focus clavier
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- Open the F4 Menu base
function SF4:OpenMainMenu()

    if IsValid(self.vMainMenu) then
        self.vMainMenu:Remove()
    end

    -- Client 32 bits : version Lua (le DHTML plein écran épuise la mémoire)
    if SunsetUI and SunsetUI.UseLua() and isfunction(self.OpenMainMenuLua) then
        return self:OpenMainMenuLua()
    end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    vFrame.bCanClose = true
    function vFrame:Paint(w, h) end
    function vFrame:OnKeyCodePressed(iButton)
        -- Fallback si le focus clavier est sur le panel Lua et pas sur le CEF
        if iButton == KEY_F4 and self.bCanClose then
            SF4:CloseMainMenu()
        end
    end

    -- Fermeture F4 garantie quel que soit le panel qui a le focus:
    -- input.IsKeyDown lit l'état brut du clavier (indépendant du focus VGUI).
    -- On attend d'abord le relâchement du F4 qui vient d'ouvrir le menu.
    vFrame.bF4Armed = false
    function vFrame:Think()
        if input.IsKeyDown(KEY_F4) then
            if self.bF4Armed and self.bCanClose then
                self.bF4Armed = false
                SF4:CloseMainMenu()
            end
        else
            self.bF4Armed = true
        end
    end

    self.vMainMenu = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    -- Sans ça, le clavier reste capté par le DPanel parent (MakePopup) et
    -- les champs HTML (recherche, raccourcis...) ne reçoivent jamais la frappe
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Bridge JS -> Lua (les callbacks peuvent arriver après fermeture: tout est guardé)
    vHTML:AddFunction("gmod", "CloseMenu", function()
        SF4:CloseMainMenu()
    end)

    vHTML:AddFunction("gmod", "OpenLink", function(sUrl)
        if isstring(sUrl) and sUrl:find("^https?://") then
            gui.OpenURL(sUrl)
        end
    end)

    vHTML:AddFunction("gmod", "BuyEntity", function(sCmd)
        if isstring(sCmd) and sCmd ~= "" then
            RunConsoleCommand("say", "/" .. sCmd)
        end
    end)

    vHTML:AddFunction("gmod", "BuyShipment", function(sName)
        if isstring(sName) and sName ~= "" then
            RunConsoleCommand("DarkRP", "buyshipment", sName)
        end
    end)

    -- Exécute un raccourci: par défaut envoie le texte dans le chat
    -- (ex: "/advert mon message"); bConsole = commande console client (ex: stopsound)
    vHTML:AddFunction("gmod", "RunCommand", function(sText, bConsole)
        if not isstring(sText) or sText == "" then return end
        -- Pas de saut de ligne dans le chat, et on borne la longueur
        sText = sText:gsub("[\r\n]+", " ")
        if #sText > 200 then sText = sText:sub(1, 200) end

        if bConsole then
            local tArgs = string.Explode(" ", sText)
            local sCmd = table.remove(tArgs, 1)
            if sCmd and sCmd ~= "" then RunConsoleCommand(sCmd, unpack(tArgs)) end
        else
            RunConsoleCommand("say", sText)
        end
    end)

    vHTML:AddFunction("gmod", "SelectJob", function(sJobName, iModel)

        if not isstring(sJobName) then return end

        net.Start("SF4:ActionsMenu")
            net.WriteUInt(1, 8)
            net.WriteString(sJobName)
            net.WriteUInt(math.Clamp(math.Round(tonumber(iModel) or 1), 1, 255), 8)
        net.SendToServer()

    end)

    vHTML:AddFunction("gmod", "ShowModel", function(sJobName, iModel, x, y, w, h)
        SF4:ShowJobModel(sJobName, iModel, x, y, w, h)
    end)

    vHTML:AddFunction("gmod", "UpdateModel", function(sJobName, iModel)
        SF4:UpdateJobModel(sJobName, iModel)
    end)

    vHTML:AddFunction("gmod", "HideModel", function()
        SF4:HideJobModel()
    end)

    vHTML:AddFunction("gmod", "RequestData", function()
        PushPayload(vHTML)
    end)

    -- Bandeau "Zone AFK" de l'Accueil : on ferme le F4 puis on passe par la
    -- même confirmation que le menu Échap / le PNJ (passer AFK supprime les
    -- entités du joueur et le remet citoyen : pas question sur un clic raté).
    -- Délai = le temps que le F4 finisse de disparaître (0.25s).
    vHTML:AddFunction("gmod", "GoAFK", function()
        SF4:CloseMainMenu()
        timer.Simple(0.3, function()
            if sunsetAFK and isfunction(sunsetAFK.GenerateConfirmMenu) then
                sunsetAFK:GenerateConfirmMenu(
                    "Êtes-vous sûr de vouloir passer en mode AFK ?",
                    "En passant en mode AFK, vous pourriez gagner des\nSuncoins Boutique F1 et de l'argent.",
                    function() RunConsoleCommand("sunsetAFK_goAFK") end
                )
            else
                RunConsoleCommand("sunsetAFK_goAFK")
            end
        end)
    end)

    -- Avatars Steam: le JS demande l'URL quand il affiche un joueur,
    -- on la lui renvoie des qu'elle est connue (cache cote Lua, 1 requete par joueur)
    vHTML:AddFunction("gmod", "RequestAvatar", function(sID64)

        if not isstring(sID64) or not isfunction(SF4.GetAvatarURL) then return end

        SF4:GetAvatarURL(sID64, function(sID, sURL)

            if not IsValid(vHTML) then return end

            vHTML:QueueJavascript(("window.SF4Avatar && SF4Avatar('%s','%s');"):format(
                string.JavascriptSafe(sID), string.JavascriptSafe(sURL)))

        end)

    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Appelé par le JS quand la page est prête: on (re)donne le focus clavier
    -- au CEF maintenant qu'il est chargé, pour que la saisie fonctionne
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload()) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même: c'est le fix connu pour que la frappe
    -- clavier atteigne réellement le CEF (RequestFocus seul ne suffit pas
    -- toujours, le focus reste sinon sur le panel Lua parent)
    vHTML:MakePopup()

end

-- Close the F4 Menu (anim JS puis suppression du panel)
function SF4:CloseMainMenu()

    local vFrame = self.vMainMenu
    if not IsValid(vFrame) or vFrame.bClosing then return end
    if vFrame.bCanClose == false then return end

    -- Version Lua : fermeture du kit SunsetUI (fondu + suppression)
    if vFrame.bSUI then
        vFrame:Close()
        return
    end

    vFrame.bClosing = true
    self:HideJobModel()

    if IsValid(vFrame.vHTML) then
        vFrame.vHTML:QueueJavascript("window.SF4Close && SF4Close();")
    end

    timer.Simple(0.25, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)

end

-- Aperçu 3D du métier: DModelPanel superposé au HTML, positionné par le JS
function SF4:ShowJobModel(sJobName, iModel, x, y, w, h)

    local vFrame = self.vMainMenu
    if not IsValid(vFrame) then return end

    local _, tJob = FindJobByName(sJobName)
    if not tJob then return end

    local sModel = GetJobModel(tJob, iModel)
    if not isstring(sModel) then return end

    self:HideJobModel()

    -- Enfant du DHTML (qui est un popup): un enfant se dessine au-dessus de
    -- son parent, sinon le model serait caché derrière le popup HTML.
    -- Coordonnées identiques: le DHTML remplit la frame plein écran en (0,0).
    local vParent = IsValid(vFrame.vHTML) and vFrame.vHTML or vFrame
    local vModel = vgui.Create("DModelPanel", vParent)
    vModel:SetPos(math.Round(tonumber(x) or 0), math.Round(tonumber(y) or 0))
    vModel:SetSize(math.Round(tonumber(w) or 0), math.Round(tonumber(h) or 0))
    vModel:SetModel(sModel)
    vModel:SetCamPos(Vector(300, 0, 45))
    vModel:SetLookAt(Vector(0, 0, 17))
    vModel:SetFOV(18)
    vModel:SetMouseInputEnabled(false)
    function vModel:LayoutEntity(eEntity)
        -- Rotation lente, purement cosmétique
        eEntity:SetAngles(Angle(0, RealTime() * 25 % 360, 0))
    end

    vFrame.vModelPanel = vModel

end

function SF4:UpdateJobModel(sJobName, iModel)

    local vFrame = self.vMainMenu
    if not IsValid(vFrame) or not IsValid(vFrame.vModelPanel) then return end

    local _, tJob = FindJobByName(sJobName)
    if not tJob then return end

    local sModel = GetJobModel(tJob, iModel)
    if isstring(sModel) then
        vFrame.vModelPanel:SetModel(sModel)
    end

end

function SF4:HideJobModel()

    local vFrame = self.vMainMenu
    if IsValid(vFrame) and IsValid(vFrame.vModelPanel) then
        vFrame.vModelPanel:Remove()
        vFrame.vModelPanel = nil
    end

end

