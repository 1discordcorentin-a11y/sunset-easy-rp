-- oink.industries
-- lua source: addons/opti_sunseteasy_announcesys/lua/sansys/sh_config.lua
-- The command (serverside) to send a announcement to all the players
SAnSys.Config.CommandServer = "annonce"

-- Default delay for displaying the announcement before the next one in the queue
SAnSys.Config.DelayDefault = 20

-- How many hours we need to add to the returned value (os.time) to have the correct time
SAnSys.Config.AddedHoursReturn = 1 -- Be careful, don't edit this if you don't know what are you doing :(

-- Enable / Disable the announcement sound when a new is sended
SAnSys.Config.EnableAnnouncementSound = true

-- Path of the sound we need to play when a annoucement is make
SAnSys.Config.SoundPath = "sound/mkprod/announcement.wav"

-- Automatic announcement config (depend the current hour)
SAnSys.Config.AutoAnnouncement = {

    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 30 minutes",
        sHoursDisplay = "04h30",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 15 minutes",
        sHoursDisplay = "04h45",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 10 minutes",
        sHoursDisplay = "04h50",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 5 minutes",
        sHoursDisplay = "04h55",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 3 minutes",
        sHoursDisplay = "04h57",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 2 minutes",
        sHoursDisplay = "04h58",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 1 minutes. Rester sur le serveur vous serez reconnecter automatiquement",
        sHoursDisplay = "04h59",
    },

}
