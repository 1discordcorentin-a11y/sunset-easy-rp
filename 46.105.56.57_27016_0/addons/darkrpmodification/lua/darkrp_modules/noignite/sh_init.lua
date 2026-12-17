-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/noignite/sh_init.lua
--[[---------------------------------------------------------------------------
    Retire l'option "Ignite" (enflammer) du menu contextuel (clic droit) pour
    les joueurs : evite qu'ils mettent le feu aux props.

    Par defaut les ADMINS la conservent (pratique pour le staff). Pour la retirer
    a TOUT LE MONDE (admins compris), passe ALLOW_ADMINS a false ci-dessous.

    Methode : on enrobe le Filter de la propriete "ignite".
    - Cote client : l'option n'apparait plus dans le menu pour les non-autorises.
    - Cote serveur : le Filter est revalide avant l'action, donc l'ignite est
      refuse meme si quelqu'un tente de forcer le net message (anti-contournement).
    Independant des hooks CanProperty d'autres addons (gProtect, DarkRP...).
---------------------------------------------------------------------------]]

local ALLOW_ADMINS = true -- false = personne ne peut ignite (admins inclus)

local function cz_RestrictIgnite()
    if not properties or not properties.List then return end

    local prop = properties.List["ignite"]
    if not prop or prop.cz_ignitePatched then return end -- evite un double-wrap (reload)
    prop.cz_ignitePatched = true

    local oldFilter = prop.Filter
    prop.Filter = function(self, ent, ply)
        if not (ALLOW_ADMINS and IsValid(ply) and ply:IsAdmin()) then
            return false
        end
        -- Autorise : on respecte le comportement d'origine (proprietaire, etc.)
        if oldFilter then return oldFilter(self, ent, ply) end
        return true
    end
end

-- Les proprietes du sandbox sont enregistrees tot ; InitPostEntity garantit
-- qu'elles existent au moment ou on patche (cote client comme serveur).
hook.Add("InitPostEntity", "DRPMod_RestrictIgnite", cz_RestrictIgnite)
-- Securite : si le fichier est recharge a chaud (autorefresh) apres InitPostEntity,
-- InitPostEntity ne refire pas -> on patche aussi immediatement.
cz_RestrictIgnite()

