-- oink.industries
-- lua source: addons/sunseteasy_pub/lua/sunseteasy_pub/sh_config.lua
--[[
    Sunset EasyRP - PUBLICITES
    Configuration : le seul fichier a toucher.

    CHANGER LES PUBS : mets tes liens imgur dans Images ci-dessous et
    uploade ce fichier sur le serveur. C'est tout : le serveur le relit
    toutes les 5 s et les pubs changent chez tous les joueurs connectes,
    sans reboot ni deco/reco. (sunset_pub_recharger dans la console force
    la relecture tout de suite.)

      - 1 lien     -> l'image reste fixe sur toutes les pubs
      - plusieurs  -> elles defilent toutes en meme temps (Intervalle)
      - aucun      -> panneau "Votre publicite ici"

    Liens acceptes :  https://i.imgur.com/AbCdE12.png  (ou .jpg)
                      https://imgur.com/AbCdE12        (converti tout seul)
    PAS d'album (imgur.com/a/...) ni de galerie : ouvre l'image, clic droit
    > "Copier l'adresse de l'image".
    Format conseille : 1280 x 720 (16:9), PNG ou JPG, moins de 2 Mo.
    Une image d'un autre format est recadree au centre, jamais deformee.
    GIF animes et WEBP : non supportes par Garry's Mod.
]]--

SunsetPub = SunsetPub or {}

SunsetPub.Config = {
    Images = {
        "https://i.imgur.com/qW6MRg5.jpeg",
    },

    Intervalle = 10,   -- secondes entre deux images (si plusieurs liens)
    Fondu      = 0.8,  -- duree du fondu d'une image a l'autre (secondes)

    -- Distance max d'affichage (unites, 1 m ~ 52 unites). Au-dela : rien
    -- n'est dessine. Une pub hors de l'ecran n'est jamais dessinee non plus.
    Distance = {
        mur  = 3000,
        mat  = 4000,
        toit = 6000,
    },

    -- Luminosite de l'image (255 = max). Pas 255 : l'auto-exposition HDR
    -- eblouit avec un blanc pur.
    Luminosite = 225,

    -- Poids max d'une image telechargee (octets)
    PoidsMax = 4 * 1024 * 1024,

    -- Groupes qui peuvent poser / deplacer / supprimer les pubs
    -- (les superadmins le peuvent toujours)
    Groupes = {
        superadmin = true,
    },
}

