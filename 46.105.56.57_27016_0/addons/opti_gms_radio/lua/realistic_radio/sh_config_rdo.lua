-- oink.industries
-- lua source: addons/opti_gms_radio/lua/realistic_radio/sh_config_rdo.lua
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.BaseFrequencies = Realistic_Radio.BaseFrequencies or {}

Realistic_Radio.Lang = "fr" -- Langage of the Addon ( en, fr, pl, tr, ru, cn, de )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

Realistic_Radio.RadioTheme = "lighttheme" -- Theme of the Radio ( darktheme / lighttheme )

Realistic_Radio.MaxFrequencies = 999 -- Max frequencies

Realistic_Radio.UseCustomNotify = false -- Do you want to use custom Notify 

Realistic_Radio.MaxSecureFrequency = 50 -- Max Secure frequency for all player
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6 */

Realistic_Radio.SeePlayerName = true -- Can see player name when a person talk 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

Realistic_Radio.KeyMute = KEY_P -- This is the key for mute your microphone

Realistic_Radio.KeyNoSound = KEY_G -- This is the key for mute the sound

Realistic_Radio.CommandChat = "/r" -- The command for talk on the chat in the frequency

Realistic_Radio.CommandTutorial = "/rdo" -- The command for open the tutorial menu of the radio 

Realistic_Radio.KeysCommand = "/rdokeys" -- Command for open the keys settings 

Realistic_Radio.ColorTextFreq = Color(231, 76, 60) -- Color of the Start of the text 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58 */

Realistic_Radio.ColorTextMessage = Color(211, 84, 0) -- Color of the message 

Realistic_Radio.PosXY = {0, 0} -- Position X, Y of the menu 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a59a3970488bac3bd43388fec9e24ff10127285ef5869fe412c4af20a8cbe6e9

Realistic_Radio.HUDPosition = true -- true == left or false ==right rotation 

Realistic_Radio.SaveFrequencyOnDeath = true -- Does frequency is saved when you death

Realistic_Radio.DisableSound = false -- Disable sound when you talk

Realistic_Radio.ChanelName = {
    [911] = "Police", 
    [18] = "Pompiers",
}

Realistic_Radio.SecureFrequencyChange = false -- Enable people in base frequencies can switch to standar frequencies

Realistic_Radio.BaseFrequencies[1] = { -- You can create a base frequency for a job 
    ["Frequency"] = 911, 
    ["Dispatch"] = 1, 
    ["Team"] = {
        ["Policier"] = true,
        ["*VIP* Chef de Police"] = true, 
    }
}

Realistic_Radio.BaseFrequencies[2] = { -- You can create a base frequency for a job 
    ["Frequency"] = 912, 
    ["Dispatch"] = 1, 
    ["Team"] = {
        ["Policier"] = true,
        ["*VIP* Chef de Police"] = true, 
    }
}

-- Sapeurs-pompiers (addon sunseteasy_pompier) : frequence 18, comme le numero des pompiers.
-- Les metiers listes recoivent la radio a l'apparition et sont places d'office sur le 18.
Realistic_Radio.BaseFrequencies[3] = {
    ["Frequency"] = 18,
    ["Dispatch"] = 0,
    ["Team"] = {
        ["Sapeur-pompier"] = true,
        ["*VIP* Chef des pompiers"] = true,
    }
}

-- Realistic_Radio.BaseFrequencies[2] = { -- You can create a base frequency for a job 
--     ["Frequency"] = 10, 
--     ["Dispatch"] = 0, 
--     ["Team"] = {
--         ["Civil Protection"] = true,
--         ["Civil Protection Chief"] = true,
--     }
-- }

Realistic_Radio.SetFrenquencyByJob = {
    -- ["Civil Protection"] = 10
}

