-- oink.industries
-- lua source: addons/sunseteasy_log/lua/autorun/client/slog_casier_cl.lua
-- =====================================================================
--  Sunset EasyRP — Logs (sunseteasy_log) — CASIER : réception client
--  Reçoit le casier (jails + bans) du joueur local et le stocke pour que
--  l'onglet "Casier admin" du F4 (opti_sunset_f4menu) puisse l'afficher.
--  Aucune info sensible : un joueur ne reçoit que SON propre casier.
-- =====================================================================

SunsetLog = SunsetLog or {}
SunsetLog.PlayerCasier = SunsetLog.PlayerCasier or { jails = {}, bans = {} }

net.Receive("SunsetLog:Casier", function()
    local t = net.ReadTable() or {}
    SunsetLog.PlayerCasier = {
        jails = t.jails or {},
        bans  = t.bans  or {},
    }

    -- Si le F4 est déjà ouvert, on lui demande de se rafraîchir pour afficher
    -- le casier fraîchement reçu (sinon il s'affichera à la prochaine ouverture).
    if SF4 and IsValid(SF4.vMainMenu) and IsValid(SF4.vMainMenu.vHTML) then
        SF4.vMainMenu.vHTML:QueueJavascript("try{gmod.RequestData&&gmod.RequestData()}catch(e){}")
    elseif SF4 and isfunction(SF4.RefreshMainMenuLua) then
        SF4:RefreshMainMenuLua() -- version Lua du F4 (clients 32 bits)
    end
end)

-- ---------------------------------------------------------------------
--  Casier ADMIN : demande le casier d'un AUTRE joueur (réservé au staff,
--  vérifié serveur). Utilisé par le bouton "Casier Admin" du menu admin.
--  RequestPlayerCasier(steamid64, function(data) ... end) -> data = { jails, bans }
-- ---------------------------------------------------------------------
SunsetLog.AdminCasierCB = SunsetLog.AdminCasierCB or {}

function SunsetLog.RequestPlayerCasier(sid64, cb)
    if not isstring(sid64) then return end
    SunsetLog.AdminCasierCB[sid64] = cb
    net.Start("SunsetLog:RequestCasier")
        net.WriteString(sid64)
    net.SendToServer()
end

net.Receive("SunsetLog:CasierAdmin", function()
    local sid64 = net.ReadString()
    local data  = net.ReadTable() or {}
    data.jails = data.jails or {}
    data.bans  = data.bans  or {}

    local cb = SunsetLog.AdminCasierCB[sid64]
    SunsetLog.AdminCasierCB[sid64] = nil
    if isfunction(cb) then cb(data) end
end)

