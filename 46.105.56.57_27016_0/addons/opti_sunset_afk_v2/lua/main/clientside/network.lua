-- oink.industries
-- lua source: addons/opti_sunset_afk_v2/lua/main/clientside/network.lua
-- Cache locales
local sunsetAFK = sunsetAFK

net.Receive("sunsetAFK_onSetPlayerAsAFK", function()
    -- Temps restant (en secondes) avant le prochain gain argent / Suncoin
    local moneyRemaining = net.ReadFloat()
    local sunRemaining = net.ReadFloat()
    sunsetAFK.ui.createBody(moneyRemaining, sunRemaining)
end)

net.Receive("sunsetAFK_onSetPlayerAsNotAFK", function()
    sunsetAFK.ui.closeBody()
end)

net.Receive("sunsetAFK_onGeneration", function()
    local generatedSunCoin = net.ReadBool()
    local body = sunsetAFK.ui.body
    if not IsValid(body) then return end

    if body.moneyFrame and body.moneyFrame.onGeneration then
        body.moneyFrame.onGeneration()
    end
    if generatedSunCoin and body.sunCoinFrame and body.sunCoinFrame.onGeneration then
        body.sunCoinFrame.onGeneration()
    end
end)

net.Receive("sunsetAFK_onPlayerRequestGoAFK", function()
    sunsetAFK:GenerateConfirmMenu(
        "Êtes-vous sûr de vouloir passer en mode AFK ?",
        "En passant en mode AFK, vous pourriez gagner des\nSuncoins Boutique F1 et de l'argent.",
        function() RunConsoleCommand("sunsetAFK_goAFK") end
    )
end)

