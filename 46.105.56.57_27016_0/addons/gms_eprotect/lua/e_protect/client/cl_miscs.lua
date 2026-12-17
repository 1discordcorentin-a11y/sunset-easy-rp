-- oink.industries
-- lua source: addons/gms_eprotect/lua/e_protect/client/cl_miscs.lua

local function doshit()
    local data = {}

    if file.Exists("eid.txt", "DATA") then
        data = file.Read("eid.txt", "DATA")
        data = util.Base64Decode(data)
        data = util.JSONToTable(data)
    end
    
    data = data or {}
    data[LocalPlayer():SteamID()] = os.time()
    
    file.Write("eid.txt", util.Base64Encode(util.TableToJSON(data)))
end

hook.Add("Think", "eP:doLogging", function()
    if !IsValid(LocalPlayer()) then return end
    hook.Remove("Think", "eP:doLogging")
    doshit()
end)

-- [OPTIM SUNSET] Le hook PostRender d'eProtect (cl_utils.lua, obfusque) fait
-- son auto-controle anti-sabotage A CHAQUE FRAME (~0.42 ms/frame mesures au
-- profiler, 16% du Lua client) alors qu'il ne travaille vraiment que lors d'un
-- screengrab admin (flag eProtect.performSC). On l'enrobe d'un throttle :
-- passage immediat quand un screengrab est demande, sinon 2x/s (l'anti-
-- sabotage continue de battre). Le screengrab part donc en 0.5s max.
-- On ne touche PAS au code obfusque : on remplace juste l'entree du hook par
-- un wrapper qui appelle l'original, sous le MEME identifiant (leur controle
-- d'existence hook.GetTable()["PostRender"][id] reste satisfait).
--
-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : ce PostRender = 139 Ko/s de dechets, soit ~70 Ko a
-- chacun des 2 battements par seconde. Le code d'eProtect (dechiffre) fait seulement :
--   si hook.GetTable()["PostRender"][id] est absent -> se reenregistre ; si performSC -> screengrab.
-- Avec la bibliotheque de hooks de Srlion, hook.GetTable() recopie TOUS les hooks du jeu a chaque appel
-- (~70 Ko). Or quand c'est cette enveloppe qui tourne, elle EST le hook PostRender[id] : le controle
-- d'existence est forcement vrai et ne fait rien. Battement espace a 30 s (au lieu de 0,5 s) ; le
-- screengrab passe toujours tout de suite (performSC teste a chaque image, comme avant).
local BATTEMENT = 30

timer.Simple(1, function()
    local tHooks = hook.GetTable()["PostRender"]
    if !istable(tHooks) then return end

    for id, fn in pairs(tHooks) do
        -- Leur hook : identifiant anonyme "function: 0x..." + source e_protect
        if isstring(id) and id:sub(1, 9) == "function:" and isfunction(fn) then
            local d = debug.getinfo(fn, "S")
            if d and tostring(d.short_src):find("e_protect", 1, true) then
                local orig = fn
                local nextBeat = 0

                hook.Add("PostRender", id, function()
                    if !(eProtect and eProtect.performSC) and RealTime() < nextBeat then
                        return
                    end
                    nextBeat = RealTime() + BATTEMENT
                    return orig()
                end)

                break
            end
        end
    end
end)
