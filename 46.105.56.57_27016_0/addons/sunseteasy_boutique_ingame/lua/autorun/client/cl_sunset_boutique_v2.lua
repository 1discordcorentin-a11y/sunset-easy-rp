-- oink.industries
-- lua source: addons/sunseteasy_boutique_ingame/lua/autorun/client/cl_sunset_boutique_v2.lua
--[[
    Nouvelle boutique en jeu (style sunsetgames.fr/boutique-easyrp), affichée par AShop.
    La page est découpée dans cl_sunset_boutique_v2_html1..5.lua
    (GMod refuse d'envoyer un fichier Lua de plus de 64 Ko compressé).
    Fichiers générés par faire-addon.js depuis maquettes/boutique-ingame.html : ne pas modifier à la main.
    SunsetBoutiqueV2GetHTML() rend la page entière (avec le repère __PAYLOAD__), ou nil si un morceau manque.

    16/12/2026 : plus d'essai gratuit du VIP. Renvoyer les gros morceaux en lua refresh fige les joueurs : les
    textes sont donc corrigés ici, à l'ouverture de la page. Les sources (app-ingame.js) le sont déjà : le prochain
    faire-addon.js réécrit ce fichier sans ce bloc, et c'est normal.
]]

SunsetBoutiqueV2HTML = SunsetBoutiqueV2HTML or {}
-- Morceau 6, vide : les joueurs déjà connectés voient la page refaite à leur prochaine ouverture (V2PageChanged)
SunsetBoutiqueV2HTML.n = 6
SunsetBoutiqueV2HTML[6] = ""

-- { texte de la page, son remplaçant } : le site envoie 0 jour d'essai, et la page n'en parle plus
local tCorrections = {
    { [["essai":{"jours":7,]], [["essai":{"jours":0,]] },
    { [[nb(e.jours, 1, 365)]], [[nb(e.jours, 0, 365)]] },
    { [[h += '<div class="panneau essai7">]], [[if (es.jours > 0) h += '<div class="panneau essai7">]] },
    { [['<p><b>7 jours gratuits</b> sur ton premier grade VIP au mois.</p>]],
      [['<p><b>Passe VIP</b> : argent offert chaque mois et avantages en jeu, sans engagement.</p>]] },
}

function SunsetBoutiqueV2GetHTML()
    local t = SunsetBoutiqueV2HTML
    if not t or not t.n then return nil end
    for i = 1, t.n do
        if type(t[i]) ~= "string" then return nil end
    end
    local s = table.concat(t, "", 1, t.n)
    for _, c in ipairs(tCorrections) do
        local a, b = string.find(s, c[1], 1, true)
        if a then s = string.sub(s, 1, a - 1) .. c[2] .. string.sub(s, b + 1) end
    end
    return s
end

