-- oink.industries
-- lua source: addons/sunseteasy_pompier/lua/sunseteasy_pompier/sh_pyromane.lua
--[[
    SunsetEasyRP - Pompiers
    Partage : delai du cocktail Molotov du pyromane

    Le metier Pyromane (darkrpmodification/jobs.lua) recoit weapon_sunseteasy_pyromane :
    un cocktail qui ne s'epuise pas mais ne se relance que toutes les
    Config.Pyromane.Delai secondes.

    Le delai est garde par le serveur par SteamID64, ni sur l'arme ni sur le metier :
    mourir, changer de metier (puis revenir) ou se reconnecter ne le remet pas a zero.
    Il est recopie sur le joueur (NW2Float, en CurTime) pour l'affichage et la
    prediction cote client.

    Commande staff (pour tester) :
      pompier_pyro_reset [nom]   remet le delai a zero (le sien, ou celui des joueurs dont le nom contient [nom])
]]--

local C = SunsetPompier.Config
local NW = "SunsetPompier.PyroProchain"

SunsetPompier.PYRO_CLASS = "weapon_sunseteasy_pyromane"

-- Secondes avant le prochain cocktail (0 = pret)
function SunsetPompier:PyroRemaining(pPlayer)
    if not IsValid(pPlayer) then return 0 end
    return math.max(0, pPlayer:GetNW2Float(NW, 0) - CurTime())
end

function SunsetPompier:PyroReady(pPlayer)
    return IsValid(pPlayer) and self:PyroRemaining(pPlayer) <= 0
end

if SERVER then

    local tProchain = {}   -- [SteamID64] = CurTime du prochain lancer possible

    local function Cle(pPlayer)
        return pPlayer:SteamID64() or "solo"   -- solo : pas de SteamID64 en partie locale
    end

    local function Notify(pPlayer, iType, sText)
        if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, iType, 6, sText) else pPlayer:ChatPrint(sText) end
    end

    function SunsetPompier:PyroStartCooldown(pPlayer)
        local sCle = Cle(pPlayer)
        local fFin = CurTime() + C.Pyromane.Delai
        tProchain[sCle] = fFin
        pPlayer:SetNW2Float(NW, fFin)

        -- le joueur peut avoir change de metier ou s'etre reconnecte entre-temps
        timer.Create("SunsetPompier:Pyro:" .. sCle, C.Pyromane.Delai, 1, function()
            tProchain[sCle] = nil
            local p = player.GetBySteamID64(sCle)
            if IsValid(p) and p:HasWeapon(SunsetPompier.PYRO_CLASS) then
                Notify(p, 0, "Votre cocktail Molotov est prêt.")
            end
        end)
    end

    function SunsetPompier:PyroResetCooldown(pPlayer)
        local sCle = Cle(pPlayer)
        tProchain[sCle] = nil
        timer.Remove("SunsetPompier:Pyro:" .. sCle)
        pPlayer:SetNW2Float(NW, 0)
    end

    -- reconnexion : le delai en cours est remis sur le nouveau joueur
    hook.Add("PlayerInitialSpawn", "SunsetPompier:Pyromane", function(pPlayer)
        local fFin = tProchain[Cle(pPlayer)]
        if fFin and fFin > CurTime() then pPlayer:SetNW2Float(NW, fFin) end
    end)

    concommand.Add("pompier_pyro_reset", function(pPlayer, _, tArgs)
        if not SunsetPompier:IsStaff(pPlayer) then return end
        local sNom = string.lower(string.Trim(table.concat(tArgs, " ")))
        local n = 0
        for _, p in ipairs(player.GetAll()) do
            if (sNom == "" and p == pPlayer) or (sNom ~= "" and string.find(string.lower(p:Nick()), sNom, 1, true)) then
                SunsetPompier:PyroResetCooldown(p)
                n = n + 1
            end
        end
        local sText = "[Pompiers] Délai du cocktail remis à zéro pour " .. n .. " joueur(s)."
        if IsValid(pPlayer) then pPlayer:ChatPrint(sText) else print(sText) end
    end)

end

