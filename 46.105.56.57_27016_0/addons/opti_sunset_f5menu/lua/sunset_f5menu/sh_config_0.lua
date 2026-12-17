-- oink.industries
-- lua source: addons/opti_sunset_f5menu/lua/sunset_f5menu/sh_config.lua
SF5Menu = SF5Menu or {}
SF5Menu.Config = SF5Menu.Config or {}
SF5Menu.GlobalVars = SF5Menu.GlobalVars or {}

-- Button to open the menu
SF5Menu.Config.ButtonMenu = KEY_F6

-- VIP Ranks
SF5Menu.Config.VIPRanks = {
    ["superadmin"] = true,
    ["responsable"] = true,
    ["admin"] = true,
    ["admintest"] = true,
    ["modovip"] = true,
    ["modotestvip"] = true,
    ["vipdiamond"] = true,
    ["vipor"] = true
}

-- Nom affiché des grades (sinon le nom du groupe avec une majuscule)
SF5Menu.Config.GradeNames = {
    ["superadmin"] = "Fondateur",
    ["responsable"] = "Responsable",
    ["admin"] = "Admin",
    ["admintest"] = "Admin test",
    ["modovip"] = "Modo VIP",
    ["modotestvip"] = "Modo test VIP",
    ["vipdiamond"] = "VIP Diamant",
    ["vipor"] = "VIP Or",
    ["vip"] = "VIP",
    ["user"] = "Joueur",
}

--[[ Actions rapides
     sName, sIcon (icône du kit SunsetUI), sDesc = phrase d'aide
     bConfirm = demande un 2e appui sur Entrée
     fcShow() = false pour cacher la ligne
     fcAction(vFrame) : peut renvoyer un texte, affiché en vert sous le menu
     (« Changer d'apparence » retiré le 12/12/2026 : la garde-robe qu'il
     ouvrait n'existe plus, la ligne fermait juste le menu. « Changer de vue »
     est dans Options › Caméra, et reste sur F8.) ]]
SF5Menu.Config.ActionsMenu = {
    {
        sName = "Jeter mon arme",
        sIcon = "drop",
        sDesc = "Pose l'arme que tu as en main par terre.",
        fcAction = function(vFrame)
            RunConsoleCommand("say", "/drop")
        end
    },
    {
        sName = "Supprimer tous mes props",
        sIcon = "box",
        bConfirm = true,
        sDesc = "Retire tous les props que tu as posés. Moins d'objets sur la map, c'est plus de FPS pour tout le monde.",
        fcAction = function(vFrame)
            RunConsoleCommand("gmod_cleanup", "props")
            return "Tes props ont été supprimés."
        end
    },
    {
        sName = "Passer AFK",
        sIcon = "moon",
        bConfirm = true,
        sDesc = "Tu passes en mode AFK : tu peux gagner des SunCoins et de l'argent en attendant.",
        fcShow = function() return sunsetAFK ~= nil end,
        fcAction = function(vFrame)
            vFrame:CustomRemove()
            RunConsoleCommand("sunsetAFK_goAFK")
        end
    },
    {
        sName = "Copier mon SteamID",
        sIcon = "letter",
        sDesc = "Le staff et la boutique te le demandent souvent.",
        fcAction = function(vFrame)
            SetClipboardText(LocalPlayer():SteamID())
            return "Ton SteamID est copié. Colle-le dans un ticket ou sur la boutique avec Ctrl + V."
        end
    },
    {
        sName = "Appeler un service",
        sIcon = "alert",
        sDesc = "Police, médecins, dépanneuse… Le menu d'appel s'ouvre.",
        fcAction = function(vFrame)
            vFrame:CustomRemove()
            RunConsoleCommand("say", "!911")
        end
    },
    {
        sName = "Arrêter les sons ambiants",
        sIcon = "mute",
        sDesc = "Coupe d'un coup les sons qui restent bloqués (alarme, musique…).",
        fcAction = function(vFrame)
            RunConsoleCommand("stopsound")
            return "Sons arrêtés."
        end
    }
}

--[[ Animations (page Animations du F6)
     Ce sont les animations de base des joueurs de Garry's Mod (« act » de la
     console), rien à télécharger.

     13/12/2026 : elles sont jouées par le NOM de leur séquence (sSeq), plus
     par leur activité (iAct). Le pack workshop « [wOS] Animation Extension -
     Custom Taunt » (2274808442, danses de la boutique) range ses 552 danses
     Fortnite sous ACT_GMOD_TAUNT_LAUGH et ses 45 danses MMD sous
     ACT_GMOD_TAUNT_DANCE : en jouant l'activité, le jeu tirait une danse au
     hasard parmi elles (« Rire » et « Danser » donnaient n'importe quoi).
     Envoi et arme rangée : server/sv_network.lua et client/cl_network.lua.
     iAct sert seulement de secours si la séquence manque sur un modèle.

     Celles marquées bAjout n'existent pas dans le menu d'animations de
     DarkRP : elles lui sont ajoutées plus bas (ce fichier est partagé). ]]
SF5Menu.Config.Animations = {
    { sName = "Saluer de la main", sSeq = "gesture_wave", iAct = ACT_GMOD_GESTURE_WAVE },
    { sName = "Salut militaire", sSeq = "gesture_salute", iAct = ACT_GMOD_TAUNT_SALUTE, bAjout = true },
    { sName = "Pouce levé", sSeq = "gesture_agree", iAct = ACT_GMOD_GESTURE_AGREE },
    { sName = "Non de la tête", sSeq = "gesture_disagree", iAct = ACT_GMOD_GESTURE_DISAGREE },
    { sName = "Suis-moi", sSeq = "gesture_becon", iAct = ACT_GMOD_GESTURE_BECON },
    { sName = "Stop !", sSeq = "gesture_signal_halt", iAct = ACT_SIGNAL_HALT, bAjout = true },
    { sName = "En avant", sSeq = "gesture_signal_forward", iAct = ACT_SIGNAL_FORWARD, bAjout = true },
    { sName = "Applaudir", sSeq = "taunt_cheer", iAct = ACT_GMOD_TAUNT_CHEER, bAjout = true },
    { sName = "Rire", sSeq = "taunt_laugh", iAct = ACT_GMOD_TAUNT_LAUGH },
    { sName = "S'incliner", sSeq = "gesture_bow", iAct = ACT_GMOD_GESTURE_BOW },
    { sName = "Danser", sSeq = "taunt_dance", iAct = ACT_GMOD_TAUNT_DANCE },
    { sName = "Danse 2", sSeq = "taunt_muscle", iAct = ACT_GMOD_TAUNT_MUSCLE },
    { sName = "Danse du robot", sSeq = "taunt_robot", iAct = ACT_GMOD_TAUNT_ROBOT, bAjout = true },
    { sName = "Prendre la pose", sSeq = "taunt_persistence", iAct = ACT_GMOD_TAUNT_PERSISTENCE },
}
-- Arme « mains vides » prise pendant une animation (les clés DarkRP)
SF5Menu.Config.AnimHolster = "keys"

local function AjouterAnimations()
    if not DarkRP or not DarkRP.addPlayerGesture then return end
    for _, t in ipairs(SF5Menu.Config.Animations) do
        if t.bAjout and t.iAct then
            DarkRP.addPlayerGesture(t.iAct, t.sName)
        end
    end
end
-- Au démarrage : DarkRP remplit sa liste dans ce hook (après les addons)
hook.Add("loadCustomDarkRPItems", "SF5Menu:Animations", AjouterAnimations)
-- Au rechargement à chaud de ce fichier
AjouterAnimations()

-- Valeurs par défaut (les vraies sont dans les convars, cf. client/cl_settings.lua)
if SF5Menu.GlobalVars.bShowMinimap == nil then SF5Menu.GlobalVars.bShowMinimap = true end
if SF5Menu.GlobalVars.bShowLocalHUD == nil then SF5Menu.GlobalVars.bShowLocalHUD = true end
if SF5Menu.GlobalVars.bFPSActive == nil then SF5Menu.GlobalVars.bFPSActive = false end
if SF5Menu.GlobalVars.bShowPlayerHUD == nil then SF5Menu.GlobalVars.bShowPlayerHUD = true end

