-- oink.industries
-- lua source: addons/sunseteasy_crash/lua/autorun/sh_sunseteasy_crash.lua
-- =====================================================================
--  Sunset EasyRP — Crash / Reconnexion auto (sunseteasy_crash) — CONFIG
--  Fichier PARTAGÉ (serveur + client), auto-chargé et auto-envoyé au
--  client (tout ce qui est dans lua/autorun est AddCSLuaFile() d'office).
--
--  Déroulé :
--    1. Le serveur envoie un "battement" réseau régulier.
--    2. Dès que le client ne le reçoit plus (timeout / gros freeze), une
--       BANNIÈRE s'affiche en haut de l'écran ("gros lag, patientez...").
--    3. Au bout de MenuAfter secondes, on passe au MENU PLEIN ÉCRAN
--       verrouillé : "le serveur redémarre" + timer visible (RebootTime),
--       impossible à fermer.
--    4. À la fin du timer, reconnexion automatique (commande "retry").
-- =====================================================================

SunsetCrash = SunsetCrash or {}
SunsetCrash.Config = SunsetCrash.Config or {}
local C = SunsetCrash.Config

-- Détection de crash/timeout EN JEU (l'écran gelé "image de crash").
-- Mettre false pour désactiver l'écran de crash automatique.
C.Enabled = true

-- Fréquence d'envoi du battement serveur -> client (en secondes).
C.HeartbeatInterval = 1

-- Secondes SANS battement avant d'afficher la bannière (tolère un micro-lag).
C.TimeoutThreshold = 4

-- Secondes d'attente avant d'afficher le menu plein écran de redémarrage.
-- 0 = pas de bannière "gros lag", on affiche directement l'écran de reboot.
C.MenuAfter = 0

-- Durée annoncée du redémarrage = valeur du timer visible (en secondes).
-- 180 = 3 minutes.
C.RebootTime = 180

-- Si la reconnexion échoue, on retente toutes les RetryInterval secondes.
C.RetryInterval = 8

-- Commande de reconnexion. "retry" reconnecte au dernier serveur.
C.ReconnectCommand = "retry"

-- Pour qu'un décompte de plusieurs minutes survive EN JEU, on allonge le
-- timeout moteur du client (sinon GMod rend la main au menu vers ~30 s).
-- Mettre false pour ne PAS toucher à cl_timeout.
C.SetClientTimeout = true

-- ---------------------------------------------------------------------
--  Textes
-- ---------------------------------------------------------------------
C.ServerName = "Sunset EasyRP"

-- Bannière haut d'écran (phase 1). "\n" = saut de ligne.
C.BannerText = "Ho ! Il semblerait qu'il y a un gros lag sur le serveur,\nattendez que ça redevienne à la normale."

-- Menu plein écran (phase 2).
C.MenuTitle = "REDÉMARRAGE DU SERVEUR"
C.MenuDesc  = "Le serveur redémarre.\nVous serez reconnecté automatiquement, merci de patienter."

-- ---------------------------------------------------------------------
--  Couleurs (orange Sunset, cf. sunseteasy_anti_doublecompte)
-- ---------------------------------------------------------------------
C.Accent  = Color(231, 121, 7)
C.Accent2 = Color(246, 184, 46)
C.Text    = Color(236, 240, 244)
C.Muted   = Color(236, 240, 244, 140)

-- =====================================================================
--  REDÉMARRAGE PROGRAMMÉ — commande : sunsetreboot <minutes> [raison]
--  Déroulé : bannière d'avertissement (minutes) -> kick des joueurs avec un
--  message clair -> restart du serveur (API Pterodactyl). Reco manuelle.
-- =====================================================================

-- Minutes d'avertissement par défaut si "sunsetreboot" est lancé sans nombre.
C.RebootDefaultMinutes = 5

-- Commande console exécutée SUR LE SERVEUR à la fin du décompte pour
-- réellement redémarrer. ⚠️ À ADAPTER à ton hébergeur — elle DOIT couper les
-- joueurs pour qu'ils se reconnectent (un simple "changelevel" ne suffit pas) :
--   "_restart"  -> redémarrage natif srcds (selon l'hébergeur)
--   "quit"      -> arrête le process (si un watchdog / pterodactyl le relance)
--   "<commande de ton panel>"
C.RebootCommand = "_restart"

-- À la fin de l'avertissement, on KICK les joueurs avec ce message clair
-- (ils le voient à la place de "Server shutting down"), puis on redémarre.
C.RebootKickMessage = "Le serveur redémarre — reconnectez-vous dans ~2 minutes !"

-- Secondes entre le kick et le restart API (laisse le temps au kick d'arriver
-- avant que le serveur ne s'éteigne).
C.RebootKickGrace = 2

-- NOTE : sunsetreboot / sunsetreboot_myip sont volontairement réservées à la
-- CONSOLE SERVEUR (RCON / panel). Aucun joueur ne peut les lancer, même
-- superadmin (verrouillé en dur côté serveur).

-- Textes de la bannière d'avertissement (le décompte MM:SS est ajouté après).
C.RebootBannerText = "Un redémarrage du serveur aura lieu dans"

