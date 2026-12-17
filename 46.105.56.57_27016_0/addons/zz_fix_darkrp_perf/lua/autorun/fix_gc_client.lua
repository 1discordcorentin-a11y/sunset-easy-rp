-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_gc_client.lua
-- =====================================================================
--  Sunset EasyRP — Ramasse-miettes Lua dans le JEU DES JOUEURS : gels plus courts
--
--  SUNSET PERF 28/10/2026 : capture client du 28/10 19h44 (65-70 joueurs, PC de
--  l'admin, 49 images/s) : 9 Mo/s de dechets Lua pour un tas vivant de 160 a
--  185 Mo. Avec le reglage par defaut de LuaJIT (setpause 200 : un cycle demarre
--  quand le tas a double), le tas monte a ~380 Mo avant chaque cycle et la phase
--  atomique du ramasse-miettes (la seule etape qu'il ne sait pas decouper) dure
--  64 a 89 ms toutes les ~21 s : une image de 80 a 120 ms, le gel que les joueurs
--  sentent. Elle dure d'autant plus que le cycle a accumule d'objets : chaque
--  Vector / Angle cree depuis le cycle precedent (userdata) y est repasse en revue,
--  et les tables modifiees pendant le marquage y sont reparcourues.
--
--  Meme remede que sur le serveur (fix_gc_reglage.lua) : setpause 120 et
--  setstepmul 400, le cycle demarre plus tot et avance plus vite, il accumule
--  moins avant la phase atomique.
--  Banc LuaJIT 2.1, 300 s (tas vivant de 170 Mo qui grossit de 5 Mo/min, 9 Mo/s
--  de dechets a 49 img/s : 1 600 Vector, 1 300 chaines et 360 tables par image,
--  tables des joueurs reecrites a chaque image ; au reglage par defaut, le banc
--  retrouve la capture : atome de 80 ms en moyenne) :
--    reglage     atome moy / max   pire image hors atome   cout GC moyen / image
--    200 / 200   80 / 100 ms       182 ms                  0,87 ms
--    150 / 400   45 /  52 ms        14 ms                  0,70 ms
--    120 / 400   29 /  38 ms        22 ms                  0,85 ms
--    110 / 400   24 /  35 ms        22 ms                  1,03 ms
--  120 / 400 : atome divise par ~3 (un cycle toutes les ~7 s au lieu de ~30 s),
--  sans surcout moyen ; p99 des autres images 4,4 -> 5,5 ms. Meme sens sur LuaJIT
--  2.0 (jeu 32 bits : atome 187 -> 70 ms) et avec plus de tables que de Vector
--  (43 -> 18 ms). Si les Vector avaient un finaliseur __gc, le gain serait moindre
--  (77 -> 45 ms, p99 6 -> 17 ms) : la capture dit que non (le tas double
--  exactement avant chaque cycle, ce qu'un finaliseur empecherait).
--
--  Reglable pour tous les joueurs depuis la console serveur (relu chez eux toutes
--  les 5 s) : sunset_gc_client_pause / sunset_gc_client_stepmul (defaut LuaJIT :
--  200 / 200). Etat (console du joueur) : sunset_gc_client_etat. La mesure :
--  capture client du profiler, section Ramasse-miettes (duree et ecart des phases
--  atomiques).
--
--  Fichier partage (le serveur ne fait que creer les ConVars). Nouveau fichier :
--  les joueurs le recoivent au prochain redemarrage. Lua refresh possible.
-- =====================================================================

AddCSLuaFile()

local cvPause = CreateConVar("sunset_gc_client_pause", "120", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "Ramasse-miettes Lua des joueurs : setpause (defaut LuaJIT 200 ; plus bas = cycles plus tot, pauses plus courtes)")
local cvStep = CreateConVar("sunset_gc_client_stepmul", "400", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "Ramasse-miettes Lua des joueurs : setstepmul (defaut LuaJIT 200 ; plus haut = cycles plus rapides)")

if SERVER then return end

SunsetGCClient = SunsetGCClient or {} -- origine = reglage trouve au premier chargement
local G = SunsetGCClient
local iPause, iStep -- reglage pose par ce chargement du fichier

local function appliquer()
    local p = math.Clamp(cvPause:GetInt(), 100, 400)
    local s = math.Clamp(cvStep:GetInt(), 100, 2000)
    if p == iPause and s == iStep then return end
    local bOk1, p0 = pcall(collectgarbage, "setpause", p)
    local bOk2, s0 = pcall(collectgarbage, "setstepmul", s)
    if not (bOk1 and bOk2) then
        print("[Sunset] Ramasse-miettes (jeu du joueur) : reglage refuse (" .. tostring(bOk1 and s0 or p0) .. ")")
        iPause, iStep = p, s -- pas de nouvel essai toutes les 5 s
        return
    end
    G.pause0, G.step0 = G.pause0 or p0, G.step0 or s0
    iPause, iStep = p, s
    print(("[Sunset] Ramasse-miettes (jeu du joueur) : setpause %d -> %d, setstepmul %d -> %d"):format(p0, p, s0, s))
end

appliquer()

-- ConVars repliquees : leur callback ne se declenche pas chez le joueur, on les relit
timer.Create("SunsetGCClient", 5, 0, appliquer)

concommand.Add("sunset_gc_client_etat", function()
    -- setpause / setstepmul renvoient la valeur en place : on la lit puis on la remet
    local p = collectgarbage("setpause", iPause or 200)
    collectgarbage("setpause", p)
    local s = collectgarbage("setstepmul", iStep or 200)
    collectgarbage("setstepmul", s)
    print(("[Sunset] Ramasse-miettes (jeu du joueur) : setpause %d, setstepmul %d (origine %s / %s), tas Lua %.0f Mo")
        :format(p, s, tostring(G.pause0), tostring(G.step0), collectgarbage("count") / 1024))
end)

