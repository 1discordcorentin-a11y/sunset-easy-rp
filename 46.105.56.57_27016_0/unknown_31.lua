-- oink.industries
-- lua source: wasied_restart_ui
local WASIED_RC_SCREEN = true
if WasiedRestartUI then return end
WasiedRestartUI = true
local URL, SRV = "https://cp.wasied.com/live/srv-8-41e9-9b6f-35258fa884d7", "My Garry's Mod Server"
local HTML = [=[<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8" />
<style>
  html,body{background:transparent;margin:0;padding:0;overflow:hidden;
    width:100%;height:100%;-webkit-user-select:none;user-select:none;cursor:none}
  :root{
    --brand:#4DA3FF; --warn:#F5B942; --ok:#5FD08A;
    --text:#EFF2F7; --dim:#98A2B1;
    --surface:rgba(13,16,22,.88); --stroke:rgba(255,255,255,.10);
  }
  *{box-sizing:border-box;
    font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Inter,Roboto,Helvetica,Arial,sans-serif;
    -webkit-font-smoothing:antialiased}

  /* ---------- PHASE 1: top-center pill ---------- */
  #pill{position:fixed;top:16px;left:50%;transform:translateX(-50%) translateY(-14px);
    display:flex;align-items:center;padding:9px 15px;border-radius:999px;
    background:var(--surface);border:1px solid var(--stroke);
    box-shadow:0 6px 22px rgba(0,0,0,.38);
    opacity:0;transition:opacity .25s ease, transform .25s ease;white-space:nowrap}
  #pill.on{opacity:1;transform:translateX(-50%) translateY(0)}
  #pill .arc{width:18px;height:18px;flex:none;margin-right:10px;transform:rotate(-90deg)}
  #pill .arc circle{fill:none;stroke-width:2.5;stroke-linecap:round}
  #pill .lbl{font-size:13px;font-weight:600;color:var(--text)}
  #pill .sep{width:1px;height:13px;background:rgba(255,255,255,.16);flex:none;margin:0 10px}
  #pill .time{font-size:13.5px;font-weight:700;font-variant-numeric:tabular-nums;
    font-feature-settings:"tnum";color:var(--accent,#4DA3FF)}

  /* ---------- PHASE 2: full screen ---------- */
  #full{position:fixed;top:0;left:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center;
    background:rgba(7,9,13,.93);opacity:0;transform:scale(.985);pointer-events:none;
    transition:opacity .3s ease, transform .3s ease}
  #full.on{opacity:1;transform:scale(1)}
  #inner{width:74%;max-width:460px;text-align:center}

  .ring{width:62px;height:62px;margin:0 auto 22px;position:relative}
  .ring svg{width:100%;height:100%;transform:rotate(-90deg)}
  .ring circle{fill:none;stroke-width:3;stroke-linecap:round}
  .ring .bgc{stroke:rgba(255,255,255,.10)}
  .ring .fgc{stroke:var(--accent,#4DA3FF);stroke-dasharray:170;stroke-dashoffset:44;
    transform-origin:50% 50%;animation:spin 1.15s linear infinite}
  @keyframes spin{to{transform:rotate(360deg)}}
  .ring.done .fgc{animation:none;stroke:var(--ok);stroke-dashoffset:0}
  .ring.idle .fgc{animation:spin 3.4s linear infinite;stroke:rgba(152,162,177,.55)}
  .ring .tick{position:absolute;top:0;left:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center;
    font-size:27px;color:var(--ok);opacity:0;transition:opacity .25s}
  .ring.done .tick{opacity:1}

  #title{font-size:27px;font-weight:800;letter-spacing:-.02em;line-height:1.2;color:var(--text)}
  #sub{font-size:14.5px;color:var(--dim);margin-top:11px;line-height:1.6}
  #status{margin-top:24px;display:inline-flex;align-items:center;padding:9px 16px;
    border-radius:999px;background:rgba(255,255,255,.05);border:1px solid var(--stroke);
    font-size:13px;font-weight:600;color:var(--text)}
  #status .sdot{width:7px;height:7px;border-radius:50%;background:var(--accent,#4DA3FF);flex:none;margin-right:9px;
    animation:pulse 1.6s ease-out infinite}
  @keyframes pulse{0%{box-shadow:0 0 0 0 rgba(77,163,255,.5)}
    70%{box-shadow:0 0 0 9px rgba(77,163,255,0)}100%{box-shadow:0 0 0 0 rgba(77,163,255,0)}}
  #meta{margin-top:26px;display:flex;justify-content:center;font-size:12px;color:var(--dim)}
  #meta>div{margin:0 13px}
  #meta b{display:block;color:var(--text);font-size:15px;font-weight:700;
    font-variant-numeric:tabular-nums;font-feature-settings:"tnum";margin-bottom:2px}
  #note{margin-top:26px;font-size:12px;color:#6D7684;line-height:1.6}
  #foot{position:fixed;bottom:17px;left:0;right:0;text-align:center;font-size:11.5px;color:#5A626F}
  #foot .d{opacity:.5;margin:0 7px}
  #foot .wm{color:#7E8896;font-weight:600;letter-spacing:.02em}
</style>
</head>
<body>

<div id="pill">
  <svg class="arc" viewBox="0 0 18 18">
    <circle cx="9" cy="9" r="7" stroke="rgba(255,255,255,.14)"></circle>
    <circle id="parc" cx="9" cy="9" r="7"></circle>
  </svg>
  <span class="lbl" id="plbl">Redémarrage du serveur</span>
  <span class="sep" id="psep"></span>
  <span class="time" id="ptime">2:00</span>
</div>

<div id="full">
  <div id="inner">
    <div class="ring" id="ring">
      <svg viewBox="0 0 62 62">
        <circle class="bgc" cx="31" cy="31" r="28"></circle>
        <circle class="fgc" cx="31" cy="31" r="28"></circle>
      </svg>
      <div class="tick">&#10003;</div>
    </div>
    <div id="title">Serveur hors ligne</div>
    <div id="sub"></div>
    <div id="status"><span class="sdot"></span><span id="stxt"></span></div>
    <div id="meta"><div><b id="m1">0:00</b>hors ligne</div><div><b id="m2">0</b><span id="m2l">tentative</span></div></div>
    <div id="note"></div>
  </div>
  <div id="foot"><span id="srv">Serveur</span><span class="d">·</span><span class="wm">wasied.com</span></div>
</div>

<script>
var DASH = 2 * Math.PI * 7;
var hideT = null;
var ST = {
  down:{a:'#F5B942',t:'Serveur hors ligne',
    s:"Le serveur redémarre. On te reconnecte dès qu'il répond, reste sur cet écran.",
    st:'Redémarrage en cours',n:'Ne ferme pas ton jeu : la reconnexion se fait toute seule.',meta:1},
  retry:{a:'#4DA3FF',t:'Reconnexion en cours',
    s:'Le serveur répond de nouveau. On te remet en jeu.',
    st:'Tentative de reconnexion',n:'Ne ferme pas ton jeu : la reconnexion se fait toute seule.',meta:1},
  back:{a:'#5FD08A',t:'Serveur en ligne',s:'Tu reviens en jeu dans un instant.',
    st:'Connecté',n:'',meta:1,done:1},
  lost:{a:'#F5B942',t:'Connexion perdue',
    s:"Impossible de joindre le serveur ni le panel. Ça peut venir du serveur comme de ta connexion.",
    st:'Vérification',n:"On continue d'essayer. Si ça dure, vérifie ta connexion Internet.",meta:1},
  stopped:{a:'#98A2B1',t:'Serveur arrêté',
    s:"Le serveur a été arrêté, il ne redémarre pas tout de suite.",
    st:'Pas de reconnexion automatique',n:'Tu peux rejoindre un autre serveur.',meta:0,idle:1},
  gaveup:{a:'#98A2B1',t:'Reconnexion abandonnée',
    s:"Le serveur n'a pas répondu après plusieurs minutes.",
    st:'Arrêt des tentatives',n:'Reconnecte-toi manuellement quand il sera de nouveau en ligne.',meta:1,idle:1}
};
function fmt(s){s=Math.max(0,Math.ceil(s));return Math.floor(s/60)+':'+('0'+(s%60)).slice(-2);}

// API called from Lua
function wPill(rem, total){
  var acc = rem <= 30 ? '#F5B942' : '#4DA3FF';
  if (hideT) { clearTimeout(hideT); hideT = null; }
  document.getElementById('pill').classList.add('on');
  document.getElementById('full').classList.remove('on');
  // restores the normal state: a new deadline can follow a cancellation
  document.getElementById('plbl').textContent = 'Redémarrage du serveur';
  document.getElementById('psep').style.display = '';
  document.getElementById('ptime').style.display = '';
  document.getElementById('ptime').textContent = fmt(rem);
  document.getElementById('ptime').style.color = acc;
  var c = document.getElementById('parc');
  c.setAttribute('stroke', acc);
  c.setAttribute('stroke-dasharray', DASH);
  c.setAttribute('stroke-dashoffset', DASH * (1 - Math.max(0, Math.min(1, rem / total))));
}
function wFull(kind, elapsed, tries, srv){
  var d = ST[kind] || ST.down;
  document.getElementById('pill').classList.remove('on');
  document.getElementById('full').classList.add('on');
  document.documentElement.style.setProperty('--accent', d.a);
  document.getElementById('title').textContent = d.t;
  document.getElementById('sub').textContent = d.s;
  document.getElementById('stxt').textContent = d.st;
  document.getElementById('note').textContent = d.n;
  document.getElementById('note').style.display = d.n ? 'block' : 'none';
  document.querySelector('#status .sdot').style.background = d.a;
  var r = document.getElementById('ring');
  r.className = 'ring' + (d.done ? ' done' : '') + (d.idle ? ' idle' : '');
  r.querySelector('.fgc').style.stroke = d.done ? '#5FD08A' : d.a;
  document.getElementById('meta').style.display = d.meta ? 'flex' : 'none';
  document.getElementById('m1').textContent = fmt(elapsed);
  document.getElementById('m2').textContent = tries;
  document.getElementById('m2l').textContent = tries > 1 ? 'tentatives' : 'tentative';
  if(srv) document.getElementById('srv').textContent = srv;
}
function wHide(){
  if (hideT) { clearTimeout(hideT); hideT = null; }
  document.getElementById('pill').classList.remove('on');
  document.getElementById('full').classList.remove('on');
}
// Cancellation: instead of making the countdown vanish without a word, the
// pill says so and then fades out. A player who was watching the countdown
// understands why it stops, instead of wondering whether they dreamed it.
function wCancel(){
  var p = document.getElementById('pill');
  document.getElementById('full').classList.remove('on');
  p.classList.add('on');
  document.getElementById('plbl').textContent = 'Redémarrage annulé';
  document.getElementById('psep').style.display = 'none';
  document.getElementById('ptime').style.display = 'none';
  var c = document.getElementById('parc');
  c.setAttribute('stroke', '#5FD08A');
  c.setAttribute('stroke-dasharray', DASH);
  c.setAttribute('stroke-dashoffset', 0);
  if (hideT) clearTimeout(hideT);
  hideT = setTimeout(function(){ p.classList.remove('on'); hideT = null; }, 6000);
}
</script>
</body>
</html>
]=]

-- cl_timeout widened PROACTIVELY, while still connected: raising it
-- mid-outage does NOT extend the countdown already started by the
-- engine, the client would drop to the menu anyway. Client-side global (persists).
RunConsoleCommand("cl_timeout", "300")

-- The ENGINE is the authority, always: as long as GetTimeoutInfo() does not report
-- a session going down, there is neither screen nor retry, whatever a callback
-- sent earlier thinks. `epoch` embodies this rule: it is incremented at
-- EVERY start and EVERY end of an outage, and all asynchronous work (HTTP poll,
-- retry jitter) carries the epoch of its outage and cancels itself if it changed.
-- Without this guard, a network hiccup of a few seconds on a perfectly healthy
-- server ended with an « accepting » arriving too late: screen lit again on a
-- player already reconnected, then a REAL disconnection through the retry.
local P, deadline, total, mode = nil, nil, 1, "clean"
local lastShown = -1
local epoch = 0
local down, downAt, tries, settled, gaveup = false, 0, 0, false, false

-- Seconds of silence before considering the session cut. 3 s caught the
-- slightest micro-hiccup; cl_timeout is at 300 s, so there is plenty of time.
local DOWN_AFTER = 8

local function panel()
  if IsValid(P) then return P end
  P = vgui.Create("DHTML")
  P:SetSize(ScrW(), ScrH())
  P:SetPos(0, 0)
  P:SetMouseInputEnabled(false)
  P:SetKeyboardInputEnabled(false)
  P:SetPaintedManually(true)
  P:SetHTML(HTML)
  return P
end
local function js(s) local p = panel() if IsValid(p) then p:RunJavascript(s) end end
-- Clearing: NEVER create the panel just to tell it to hide. It has nothing
-- to hide, and on a server whose addon took over it must not exist.
local function jsIfShown(s) if IsValid(P) then P:RunJavascript(s) end end
local function dropUI() if IsValid(P) then P:Remove() end P = nil end

hook.Add("PostRenderVGUI", "WasiedRestartUI", function()
  if IsValid(P) then P:PaintManual() end
end)
hook.Add("OnScreenSizeChanged", "WasiedRestartUI", function()
  if IsValid(P) then P:SetSize(ScrW(), ScrH()) end
end)

-- Panel setting « Écran d'attente au redémarrage » (per-server flag
-- WAIT_SCREEN). `WASIED_RC_SCREEN` is the value at the time the server
-- served us this code (prefix set by it); a later toggle arrives through
-- `WasiedRestartUI_Screen`. Off, it removes ONLY the full-screen page of the
-- outage: detection, poll, reconnection, events and the countdown
-- badge BEFORE the restart remain (that is not « during the outage »).
local screenOn = WASIED_RC_SCREEN ~= false
local FULL = { down = true, retry = true, back = true, lost = true, stopped = true, gaveup = true }

-- `draws`: is OUR screen allowed to show for this state? An addon that
-- returns false from `WasiedShouldDrawRestartUI` draws its own instead; nothing
-- else changes (detection, poll, reconnection and events go on).
local function draws(state)
  if FULL[state] and not screenOn then
    return false
  end
  return hook.Run("WasiedShouldDrawRestartUI", state) ~= false
end

function WasiedRestartUI_Screen(on)
  screenOn = on ~= false
end

local function showFull(kind)
  local elapsed = math.max(0, RealTime() - downAt)
  -- The event ALWAYS fires, screen shown or not: it is the information, not
  -- the display, and an addon that took over needs it more than we do.
  hook.Run("WasiedRestartState", kind, elapsed, tries)
  if not draws(kind) then
    dropUI()
    return
  end
  js(string.format("wFull(%q,%d,%d,%q)", kind, elapsed, tries, SRV))
end

-- Countdown badge. The hook fires on every displayed second: an
-- addon that draws its own countdown thus has nothing to recount on its side.
local function pill(rem)
  hook.Run("WasiedRestartWarning", rem, total, mode)
  if not draws("warning") then
    dropUI()
    return
  end
  js(string.format("wPill(%d,%d)", rem, total))
end

-- `stale`: is this response about an outage that is no longer current? A
-- callback may act only if its outage is STILL the current one.
local function stale(gen)
  return gen ~= epoch or not down
end

local function poll(gen)
  tries = tries + 1
  http.Fetch(URL, function(body)
    if stale(gen) or settled then return end
    local st = string.match(body or "", "\"state\"%s*:%s*\"(%a+)\"")
    if st == "accepting" then
      settled = true
      showFull("retry")
      -- jitter: 64 players coming back in the same millisecond is a spike
      -- of connections on a server that has barely reopened.
      local wait = math.Rand(0, 4)
      hook.Run("WasiedReconnecting", wait, math.max(0, RealTime() - downAt), tries)
      timer.Simple(wait, function()
        -- Back on its own during the jitter: above all do not fire the retry,
        -- it would cut for good a session that has just recovered.
        if gen ~= epoch then return end
        -- Addon veto: it puts its players back in game its own way (button, choice
        -- screen). We told it the server accepts again, we cut nothing ourselves.
        if hook.Run("WasiedShouldReconnect", math.max(0, RealTime() - downAt), tries) == false then
          return
        end
        showFull("back")
        RunConsoleCommand("retry")
      end)
    elseif st == "stopped" then
      settled = true
      showFull("stopped")
    else
      showFull("down")
    end
  end, function()
    -- API unreachable: no way to know whether it is the server or the player's
    -- connection. We do not claim either, we say it as is.
    if not stale(gen) and not settled then showFull("lost") end
  end)
end

hook.Add("Think", "WasiedRestartUI", function()
  local timingOut, since = GetTimeoutInfo()
  if timingOut and (since or 0) > DOWN_AFTER then
    if not down then
      epoch = epoch + 1
      down, downAt, tries, settled, gaveup = true, RealTime(), 0, false, false
      hook.Run("WasiedConnectionLost")
      -- No screen BEFORE having a signal: we ask first. A server
      -- that answers « accepting » while the player thought they were cut is a
      -- hiccup of THEIR connection, and they must see nothing at all.
      poll(epoch)
      local gen = epoch
      timer.Create("WasiedRcPoll", 4, 0, function()
        if stale(gen) or settled then timer.Remove("WasiedRcPoll") return end
        if RealTime() - downAt > 300 then -- ceiling: we stop and say so
          settled, gaveup = true, true
          timer.Remove("WasiedRcPoll")
          showFull("gaveup")
          return
        end
        poll(gen)
      end)
    end
    return
  end
  -- Live session: we clear EVERYTHING and re-arm, including after giving up or
  -- an already decided retry. This path was short-circuited by a one-way
  -- latch -> the screen stayed up forever on a player who was in game.
  if down or settled then
    epoch = epoch + 1 -- expires the in-flight callbacks of the past outage
    hook.Run("WasiedConnectionRestored", math.max(0, RealTime() - downAt))
    down, settled, gaveup, tries = false, false, false, 0
    timer.Remove("WasiedRcPoll")
    jsIfShown("wHide()")
    lastShown = -1 -- forces a re-render of the badge
  end
  if deadline then
    local rem = math.ceil(deadline - RealTime())
    if rem <= 0 then
      deadline, lastShown = nil, -1
      jsIfShown("wHide()")
    elseif rem ~= lastShown then
      -- one RunJavascript per frame would be pure waste: the badge
      -- only shows whole seconds, we push only on change.
      lastShown = rem
      pill(rem)
    end
  end
end)

concommand.Add("wasied_rc_pill", function(_, _, a)
  local rem = tonumber(a and a[1]) or 0
  mode = (a and a[2] == "forced") and "forced" or "clean"
  if rem <= 0 then
    -- rem=0 pushed by the server = CANCELLATION. The natural expiry of the
    -- countdown is handled in Think and clears without a message: at zero the
    -- restart does happen, announcing « annulé » would be wrong.
    deadline, lastShown = nil, -1
    hook.Run("WasiedRestartWarningCancelled")
    if draws("cancelled") then
      js("wCancel()")
    else
      dropUI()
    end
    return
  end
  deadline = RealTime() + rem
  -- Total duration set by the server (a[3]): it stays the same from one
  -- announcement to the next, so the ring empties continuously. A player who joins
  -- mid-countdown thus sees the real elapsed proportion.
  total = math.max(math.ceil(rem), math.ceil(tonumber(a and a[3]) or rem))
  lastShown = math.ceil(rem)
  pill(lastShown)
end)

-- HOT shutdown, requested by the server when the client turns off the
-- « Reconnexion automatique » setting: the player already connected must not wait for a
-- restart for their choice to apply. We tear everything down and clear the
-- global guard, so that a future bootstrap can reinstall the module.
function WasiedRestartUI_Off()
  timer.Remove("WasiedRcPoll")
  epoch = epoch + 1
  if IsValid(P) then P:Remove() end
  P, down, settled, deadline = nil, false, false, nil
  hook.Remove("Think", "WasiedRestartUI")
  hook.Remove("PostRenderVGUI", "WasiedRestartUI")
  hook.Remove("OnScreenSizeChanged", "WasiedRestartUI")
  concommand.Remove("wasied_rc_pill")
  -- cl_timeout is GLOBAL on the player's side and PERSISTS: we restore its engine
  -- value, otherwise a setting made on our server would keep making
  -- them wait 5 minutes on every other server they play on.
  RunConsoleCommand("cl_timeout", "30")
  WasiedRestartUI = nil
  WasiedRestartUI_Off = nil
  WasiedRestartUI_Screen = nil
end

