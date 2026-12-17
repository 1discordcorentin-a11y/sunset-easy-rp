-- oink.industries
-- lua source: LuaCmd
if WasiedCleanChat then return end
WasiedCleanChat = true
local DEBUG  = false
-- Same brand blue as `COL.brand` above (--accent of the dark theme, #4d97f2):
-- it is the same « [Wasied] » prefix, rendered here in the chat instead of the console.
-- ⚠️ The HTML loading screen further down in this file keeps ITS own set of
-- colors (#4DA3FF, #F5B942, #5FD08A): it is a different surface, seen by the
-- PLAYERS and not in the panel, and it has not been aligned - a separate decision.
local BRAND  = Color(77, 151, 242)
local TEXT   = Color(238, 241, 246)
local WINDOW = 2
local churn  = {}
local function dbg(m) if DEBUG then MsgC(BRAND, "[Wasied] ", TEXT, m .. "\n") end end

-- EXACT name of the churning player: from the gameevent (raw, never translated).
-- "Connection closing" = non-localized engine reason -> reliable marker.
gameevent.Listen("player_disconnect")
hook.Add("player_disconnect", "WasiedCleanChat", function(data)
  if string.find(data.reason or "", "Connection closing", 1, true) then
    local n = data.name or ""
    if n ~= "" then churn[n] = SysTime() + WINDOW end
  end
end)

local original = chat.AddText
function chat.AddText(...)
  local hay = ""
  for i = 1, select("#", ...) do
    local v = select(i, ...)
    if isstring(v) then hay = hay .. v end
  end
  -- 1) Departure line « (Connection closing) »: hidden in every language.
  if string.find(hay, "(Connection closing)", 1, true) then
    dbg("départ de reconnexion masqué")
    return
  end
  -- 2) Re-arrival line (the duplicate): hidden if it names a player who is
  --    churning, within the window; name provided by the gameevent.
  for n, exp in pairs(churn) do
    if exp <= SysTime() then
      churn[n] = nil
    elseif string.find(hay, n, 1, true) then
      churn[n] = nil
      dbg("reconnexion masquée : " .. n)
      return
    end
  end
  return original(...)
end

