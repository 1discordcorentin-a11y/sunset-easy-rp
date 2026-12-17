-- oink.industries
-- lua source: addons/sunseteasy_anti_doublecompte/lua/autorun/client/antidc_token.lua
-- =====================================================================
--  Sunset EasyRP — Anti Double-Compte (antidc) — EMPREINTE MACHINE (client)
--
--  Dépose un jeton unique dans le data/ du joueur, déguisé dans le dossier
--  de VCMod (déjà présent) sous un nom anodin. Ce jeton survit au changement
--  de compte Steam, au rachat de GMod et au VPN : si le joueur revient avec
--  un nouveau compte, on relit ce jeton et le serveur fait le lien.
--
--  Le serveur n'associe le jeton qu'au SteamID RÉEL du joueur : un client ne
--  peut donc pas usurper le jeton d'un autre. Aucune sanction n'est appliquée.
-- =====================================================================

-- Camouflage : VCMod crée déjà data/vcmod/ et y écrit des .txt. Notre fichier
-- passe pour un fichier de langue/cache VCMod parmi les autres.
local DIR  = "vcmod"
local FILE = "vcmod/data_fr.txt"

-- Entropie pour le jeton (Date.now/Math.random sont OK en Lua GMod).
math.randomseed(os.time() + math.floor(SysTime() * 1000) % 100000)

local function genToken()
    local hex, t = "0123456789abcdef", {}
    for i = 1, 32 do
        local n = math.random(1, 16)
        t[i] = hex:sub(n, n)
    end
    return table.concat(t)
end

local function readToken()
    if not file.Exists(FILE, "DATA") then return nil end
    local content = file.Read(FILE, "DATA") or ""
    return content:match("build=(%x+)") -- extrait le jeton du faux fichier de cache
end

local function writeToken(token)
    file.CreateDir(DIR) -- déjà créé par VCMod, sans effet si présent
    file.Write(FILE, "// VCMod localization cache\nlang=fr\nbuild=" .. token .. "\n")
end

local function sendToken()
    local token = readToken()
    if not token then
        token = genToken()
        writeToken(token)
    end
    net.Start("antidc_token")
    net.WriteString(token)
    net.SendToServer()
end

-- Répond à la demande du serveur (déclencheur principal).
net.Receive("antidc_req_token", sendToken)

-- Filet de sécurité : envoie aussi spontanément au chargement complet.
hook.Add("InitPostEntity", "AntiDC_SendToken", function()
    timer.Simple(8, sendToken)
end)

