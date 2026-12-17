-- oink.industries
-- lua source: addons/opti_sunseteasy_doorram/lua/sunset_doorram/sh_config.lua
--[[
    Sunset Door Ram
    Mini-jeu de belier sur les fading doors (Billy's Keypads).

    Le policier vise une fading door avec le belier (clic droit pour epauler),
    une barre horizontale apparait avec un curseur qui fait des allers-retours :
        - vert (centre)  : la porte cede en 1 coup
        - orange         : 2 coups
        - rouge (bords)  : 3 coups

    Quand la porte cede, elle s'ouvre EN CONTINU comme un keypad cracke : seul un
    keypad colle au prop peut ensuite la refermer (voir gms_bkeypads/sh_fading_doors.lua).
]]

SDR = SDR or {}
SDR.Config = SDR.Config or {}

-- Zones du curseur
SDR.ZONE_GREEN  = 1
SDR.ZONE_ORANGE = 2
SDR.ZONE_RED    = 3

-- Etat d'une porte pour le joueur qui la vise (calcule par le serveur, le client le demande
-- avant d'afficher quoi que ce soit : le mandat n'est pas une information client)
SDR.STATUS_OK          = 1 -- la porte peut etre enfoncee : mini-jeu affiche
SDR.STATUS_NO_WARRANT  = 2 -- le proprietaire n'est ni recherche, ni mandate, ni arrete
SDR.STATUS_ALREADY     = 3 -- la porte est deja enfoncee et maintenue ouverte

-- Duree (secondes) d'un aller simple du curseur (gauche -> droite).
-- Plus c'est court, plus le mini-jeu est difficile.
SDR.Config.SweepTime = 1.1

-- Demi-largeur des zones, en fraction de la barre, de part et d'autre du centre.
-- 0.07 = zone verte de 14% de la barre au total.
SDR.Config.GreenSize = .07
SDR.Config.OrangeSize = .22

-- Progression apportee par un coup selon la zone touchee.
-- Avec un total de 3 a atteindre : vert = 1 coup, orange = 2 coups, rouge = 3 coups.
SDR.Config.ProgressNeeded = 3
SDR.Config.Progress = {
    [SDR.ZONE_GREEN]  = 3,
    [SDR.ZONE_ORANGE] = 1.5,
    [SDR.ZONE_RED]    = 1
}

-- Temps (secondes) sans coup au bout duquel la porte "recupere" (progression remise a zero)
SDR.Config.ProgressTimeout = 45

-- Delai (secondes) entre deux coups de belier. Tant qu'il n'est pas ecoule, le clic ne
-- fait rien du tout : ni animation, ni paquet reseau, ni progression sur la porte.
-- Le belier de DarkRP impose lui aussi 2.5 s apres un coup reussi.
SDR.Config.HitCooldown = 2.5

-- Distance maximale (unites source) entre le joueur et le point touche.
-- DarkRP utilise 100 unites pour le belier sur les fading doors.
SDR.Config.MaxDistance = 100

-- Exiger, comme DarkRP, que le proprietaire du prop soit recherche, mandate ou arrete ?
-- false = la police peut enfoncer n'importe quelle fading door.
SDR.Config.RequireWarrant = true

-- Sons joues au joueur qui tape
SDR.Config.Sounds = {
    [SDR.ZONE_GREEN]  = "buttons/button17.wav",
    [SDR.ZONE_ORANGE] = "buttons/lightswitch2.wav",
    [SDR.ZONE_RED]    = "buttons/combine_button_locked.wav",
    ["open"]          = "physics/metal/metal_box_break1.wav"
}

