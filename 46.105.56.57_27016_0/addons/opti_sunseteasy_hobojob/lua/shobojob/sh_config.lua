-- oink.industries
-- lua source: addons/opti_sunseteasy_hobojob/lua/shobojob/sh_config.lua
-- Path of the fart sound (relative to the "sound/" folder, EmitSound format)
SHoboJob.Config.FartSounds = {
    "shobojob/fart.wav",
    "shobojob/fart.wav"
}

-- Path of the rot sound (relative to the "sound/" folder, EmitSound format)
SHoboJob.Config.RotSounds = {
    "shobojob/rot.wav",
    "shobojob/rot.wav",
}

-- Sound attenuation level (how far the sound carries). 75 is the engine default.
SHoboJob.Config.SoundLevel = 75

-- Cooldown before a fart can be used again
SHoboJob.Config.FartCooldown = 3

-- Cooldown before a rot can be used again
SHoboJob.Config.RotCooldown = 3

-- Volume of the fart sound (0.0 to 1.0 because 1 is 100%)
SHoboJob.Config.FartVolume = 1

-- Volume of the rot sound (0.0 to 1.0 because 1 is 100%)
SHoboJob.Config.RotVolume = 0.5

-- Cooldown before a another poop can be launch again
SHoboJob.Config.PoopCooldown = 1

-- Max distance to hear the fart/poop sound
SHoboJob.Config.MaxDistanceSound = 500 ^ 2

-- Max distance at which the poop model (when it lands) is networked/drawn for clients.
-- Bigger than the sound distance because a model is visible from further away than a sound is heard.
-- Players beyond this distance won't receive the network message (saves bandwidth at high player counts).
SHoboJob.Config.MaxDistancePoopVisual = 2000 ^ 2

-- Safety lifetime (seconds) for a thrown poop entity that never collides (anti-accumulation).
-- In normal play the poop explodes on impact long before this; this is only a fallback.
SHoboJob.Config.PoopMaxLifetime = 15
