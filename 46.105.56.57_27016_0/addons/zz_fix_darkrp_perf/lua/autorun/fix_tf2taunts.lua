-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_tf2taunts.lua
--[[
    FIX — menu de taunts TF2 du workshop [wOS] Team Fortress 2 Taunts (2642817723).

    PROBLEME : un double appui sur F (lampe) ouvre le menu Conga / Mann-robics /
    Kazotsky. Tant qu'il est ouvert, il capture les touches de slot et R : les
    joueurs n'arrivent plus a changer d'arme ou a recharger.

    SOLUTION : on retire le menu et ses commandes, sans toucher au workshop.
    L'addon doit RESTER dans la collection : les animations de la boutique ashop
    (cl_tf2anims.lua) utilisent ses sequences wos_tf2_demo_taunt_*.
    wos_tf2_taunt_clear reste disponible pour sortir d'un taunt.
]]

if SERVER then AddCSLuaFile() end

local function RetirerMenu()
    if CLIENT then
        hook.Remove("PlayerBindPress", "wOS.TFTaunts.TFTauntMenu")
        hook.Remove("HUDPaint", "wOS.TF2Taunts.ShowMenu")
        return
    end

    concommand.Remove("wos_tf2_set_class")
    concommand.Remove("wos_tf2_taunt_mannrobics")
    concommand.Remove("wos_tf2_taunt_conga")
    concommand.Remove("wos_tf2_taunt_russian")
end

-- Ce fichier passe avant l'autorun du workshop (ordre alphabetique) : c'est
-- InitPostEntity qui retire le menu, l'appel direct couvre un rechargement.
RetirerMenu()
hook.Add("InitPostEntity", "SunsetFix.RetirerMenuTF2", RetirerMenu)

