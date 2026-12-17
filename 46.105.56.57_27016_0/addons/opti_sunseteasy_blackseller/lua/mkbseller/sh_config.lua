-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/mkbseller/sh_config.lua
-- Jobs who can buy/access the NPC
MKBSeller.Config.AllowedJobs = {
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true
}

-- Model of the NPC
MKBSeller.Config.NPCModel = "models/Humans/Group01/Male_01.mdl"

-- Weapons in sell in the NPC
MKBSeller.Config.WeaponsConfig = {

    {
        sWeaponClass = "lockpick",
        iWeaponPrice = 1000
    },
    {
        sWeaponClass = "bkeypads_cracker",
        iWeaponPrice = 5000
    },
    {
        sWeaponClass = "weapon_rdo_radio",
        iWeaponPrice = 500
    },
    {
        sWeaponClass = "weapon_cuff_elastic",
        iWeaponPrice = 1500
    },
    {
        sWeaponClass = "weapon_leash_elastic",
        iWeaponPrice = 5000
    },

}
