-- oink.industries
-- lua source: addons/sunseteasy_caisse_couteaux/lua/sunseteasy_caisse_couteaux/cl_caisse_couteaux.lua
--[[
    Caisse Couteaux CS : client.
    Branché par le menu F1 (gms_ashop, wasied/cl_menu.lua) :
      - SunsetCouteaux.InfosMenu()        dans le payload de la page (champ « couteaux ») ;
      - SunsetCouteaux.BrancherPage(vHTML) quand la page est créée : gmod.CouteauxOuvrir() et gmod.CouteauxSon(k).
    La réponse du serveur arrive à la page par window.CouteauxResultat({ ok, message, classe, rarete }).
    Les couteaux possédés, la page les lit dans les armes perm. (SBuy) qu'elle a déjà.
]]--

local K = SunsetCouteaux
local C = K.Config

-- Ce que la page doit savoir (rien de secret : pas de chances)
function K.InfosMenu()
    local liste, raretes = {}, {}
    for _, d in ipairs(C.Couteaux) do
        liste[#liste + 1] = { c = d[1], f = d[2], s = d[3], r = d[4] }
    end
    for i, r in ipairs(C.Raretes) do raretes[i] = { n = r.nom, c = r.couleur } end
    return {
        nom = C.Nom, prix = C.Prix, img = C.Images, annonce = C.AnnonceRareteMin,
        duree = C.DureeAnimation, raretes = raretes, liste = liste,
    }
end

-- JSON vers une fonction de la page, en morceaux (RunJavascript a une limite de taille)
local function PageJS(vHTML, fn, json)
    if not IsValid(vHTML) then return end
    vHTML:QueueJavascript("window.__coutbuf = '';")
    local i, n = 1, #json
    while i <= n do
        local j = math.min(i + 3999, n)
        while j < n and j > i and bit.band(string.byte(json, j + 1), 0xC0) == 0x80 do j = j - 1 end
        local part = string.gsub(string.gsub(string.sub(json, i, j), "\\", "\\\\"), "'", "\\'")
        vHTML:QueueJavascript("window.__coutbuf += '" .. part .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("window." .. fn .. " && " .. fn .. "(JSON.parse(window.__coutbuf));")
end

local SONS = {
    tic = "garrysmod/ui_hover.wav",
    fin = "garrysmod/content_downloaded.wav",
    rare = "buttons/bell1.wav",
}

function K.BrancherPage(vHTML)
    if not IsValid(vHTML) then return end

    vHTML:AddFunction("gmod", "CouteauxOuvrir", function()
        if (K.prochain or 0) > CurTime() then return end
        K.prochain = CurTime() + 1
        K.pageAttend = vHTML
        net.Start("SunsetCouteaux.Ouvrir")
        net.SendToServer()
    end)

    vHTML:AddFunction("gmod", "CouteauxSon", function(k)
        local s = SONS[k]
        if s then surface.PlaySound(s) end
    end)
end

net.Receive("SunsetCouteaux.Resultat", function()
    local t = {
        ok = net.ReadBool(),
        message = net.ReadString(),
        classe = net.ReadString(),
        rarete = net.ReadUInt(4),
    }

    local p = K.pageAttend
    K.pageAttend = nil
    if IsValid(p) then
        PageJS(p, "CouteauxResultat", util.TableToJSON(t) or "{}")
        return
    end

    -- Menu fermé pendant l'ouverture : on le dit quand même au joueur
    if t.ok then
        local r = K.Rarete(t.rarete)
        chat.AddText(Color(255, 77, 109), "[" .. C.Nom .. "] ", color_white, "Tu as gagné ", Color(255, 210, 120), K.Nom(t.classe),
            color_white, " (" .. r.nom .. ") ! Il est dans tes armes perm. (F1).")
    elseif t.message ~= "" then
        chat.AddText(Color(255, 77, 109), "[" .. C.Nom .. "] ", color_white, t.message)
    end
end)

