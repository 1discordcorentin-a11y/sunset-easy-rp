-- oink.industries
-- lua source: addons/opti_gms_itemstore/lua/itemstore/config.lua
-- The maximum allowable size for stacked items. Set to math.huge for infinite stacks.
-- SOME ITEMS DO NOT OBEY THIS CONFIG OPTION!! Ammo and money are exempt for obvious reasons.
itemstore.config.MaxStack = 1

-- Where to save player data. Values are none, text, mysqloo (recommended) and tmysql4 (deprecated)
itemstore.config.DataProvider = "mysqloo"

-- If true, saves the player's inventory every time it's changed.
itemstore.config.SaveOnWrite = true

-- The gamemode to enable support for. Valid values are darkrp and darkrp24.
itemstore.config.GamemodeProvider = "darkrp"

-- Prefix for chat commands
itemstore.config.ChatCommandPrefix = "/"

-- The jobs that have access to an inventory. If this is empty, all teams have access.
-- Admins will still have access to their inventory though.
-- Names must be exact.
-- example: itemstore.config.LimitToTeams = { TEAM_CITIZEN, TEAM_COP }
itemstore.config.LimitToJobs = {}

-- The interval at which the inventory saves all players automatically, in seconds.
itemstore.config.SaveInterval = 180

-- The language of the inventory.
-- There are two languages by default, en (English), fr (French), de (German) and ru (Russian)
itemstore.config.Language = "fr"

-- Enable quick inventory viewing by holding the context menu key, default C.
itemstore.config.ContextInventory = true

-- If context inventory is enabled, this defines where it appears on the player's screen.
-- Valid values are "top", "bottom", "left", "right", "topleft", "topright", "bottomleft" and "bottomright"
itemstore.config.ContextInventoryPosition = "bottom"

-- Allow the use of the /invholster command
itemstore.config.EnableInvholster = false

-- Force player to holster all of their ammo as well as their gun when they use /invholster, ala DarkRP.
itemstore.config.InvholsterTakesAmmo = false

-- Split ammo on spawned_weapons instead of giving all ammo at once when used
itemstore.config.SplitWeaponAmmo = true

-- Force player to retrieve their items from the bank before being able to use them.
itemstore.config.PickupsGotoBank = false

-- The distance that the player is able to "reach" when picking up items.
itemstore.config.PickupDistance = 100

-- The distance that items will drop at relative to the player
itemstore.config.DropDistance = 100

-- The key to use in combination with +use (E) to pick up items.
-- A list of keys for this option is here: http://wiki.garrysmod.com/page/Enums/IN
-- Set this to -1 to disable the key combo.
itemstore.config.PickupKey = IN_DUCK

-- Whether or not trading should be enabled. Set this to false to disable.
itemstore.config.TradingEnabled = false

-- How long in seconds the player needs to wait after a trade to trade again
itemstore.config.TradeCooldown = 60

-- How close in hammer units two players need to be to trade. 0 means infinite.
itemstore.config.TradeDistance = 0

-- Whether or not the player should drop their inventory on death.
itemstore.config.DeathLoot = false

-- How long in seconds the player's dropped inventory should exist for.
itemstore.config.DeathLootTimeout = 60 * 2

-- Makes boxes breakable if enough damage is inflicted
itemstore.config.BoxBreakable = false

-- Amount of health for boxes to have
itemstore.config.BoxHealth = 100

-- Should users be able to pick up other users' entities
itemstore.config.IgnoreOwner = true

-- Fixes an old duplication exploit. This shouldn't be required anymore but is here in case it is still somehow possible.
itemstore.config.AntiDupe = true

-- Migrates text data from 2.0 to the current format.
-- This is experimental and may not function correctly. Please be careful if you decide to use this.
-- !!IMPORTANT!!
-- PLEASE make backups of your data -- this process is DESTRUCTIVE and will delete old data files 
-- and overwrite any inventory data that players currently have.
itemstore.config.MigrateOldData = false

-- Set to true to use the new container UI including search bar
itemstore.config.UseNewUI = false

-- Delay loading the player's inventory by this amount of seconds.
-- Use this if your ranks load from MySQL or other asynchronous sources (ie they won't be available right as the player initializes)
itemstore.config.LoadDelay = 1

-- Inventory sizes according to rank.
-- The format for this table is:
-- [ "<rank>" ] = { <width>, <height>, <pages> }
-- If a player's rank is not contained within this table, it defaults to default.
-- DO NOT REMOVE DEFAULT! If you remove it, there will be errors!
itemstore.config.InventorySizes = {
	[ "default" ] = { 4, 1, 1 },
	[ "superadmin" ] = { 4, 3, 1 },
	[ "vipor" ] = { 4, 2, 1 },
	[ "vipdiamond" ] = { 4, 3, 1 },
    [ "viplegendary" ] = { 4, 4, 1 },
}

-- Same as above, for banks. Same format. DON'T REMOVE DEFAULT!
itemstore.config.BankSizes = {
	[ "default" ] = { 5, 2, 2 },
	[ "superadmin" ] = { 5, 6, 1 },
	[ "vipor" ] = { 5, 4, 1 },
	[ "vipdiamond" ] = { 5, 6, 1 },
    [ "viplegendary" ] = { 5, 8, 1 },
	--[ "admin" ] = { 12, 4, 1 },
}

-- Whether or not to print ItemStore's log to the server console. Set this to true to enable.
itemstore.config.PrintLog = false

-- Log when players move their items around. Will create a lot of log noise that would not be very useful. Set this to true to enable.
itemstore.config.VerboseLogging = false

-- Whether or not to enable bLogs support. Having this enabled if you don't have bLogs shouldn't create any problems, but just in case it does, set this to false.
itemstore.config.bLogs = false

-- The skin to use. Preinstalled skins are "flat" and "classic".
itemstore.config.Skin = "flat"

-- The various colours of the VGUI in R, G, B, A 0-255 format.
-- Not available when using the flat skin
itemstore.config.Colours = {
	[ "Slot" ] = Color( 0, 0, 0, 150 ),
	[ "HoveredSlot" ] = Color( 255, 255, 255, 150 ),
	[ "Title" ] = Color( 255, 255, 255 ),
	[ "TitleBackground" ] = Color( 0, 0, 0, 200 ),
	[ "Upper" ] = Color( 100, 100, 100, 100 ),
	[ "Lower" ] = Color( 30, 30, 30, 150 ),
	[ "InnerBorder" ] = Color( 0, 0, 0, 0 ),
	[ "OuterBorder" ] = Color( 0, 0, 0, 200 )
}

-- The style of the item highlight. Options are "old", "border", "corner", subtle" and "full"
-- This is deprecated and will probably be removed in a later version
itemstore.config.HighlightStyle = "subtle"

-- Highlight colours for the various types of items. 
itemstore.config.HighlightColours = {
	[ "Weapons" ] = Color( 231, 76, 60 ),
	[ "Ammo" ] = Color( 241, 196, 15 ),
	[ "Shipments" ] = Color( 230, 126, 34 ),
	[ "Factories" ] = Color( 52, 152, 219 ), -- printers, gunlabs, microwaves, etc
	[ "Consumables" ] = Color( 26, 188, 156 ), -- drugs, food
	[ "Money" ] = Color( 46, 204, 113 ),
	[ "Other" ] = Color( 236, 240, 241 ), -- never delete this!
}

-- A table of disabled items. Set any value in this table to true to disallow picking up the item.
-- You can also add items to this array with the following format:
-- [ "my_item" ] = true,
-- This array also works for weapons, if you want to disable picking up a certain weapon in ItemStore entirely
itemstore.config.DisabledItems = {
	[ "drug" ] = true,
	[ "drug_lab" ] = true,
	[ "food" ] = true,
	[ "gunlab" ] = true,
	[ "microwave" ] = true,
	[ "money_printer" ] = true,
	[ "spawned_food" ] = false,
	[ "spawned_shipment" ] = false,
	[ "spawned_weapon" ] = false,
	[ "spawned_money" ] = true,
	[ "prop_physics" ] = true,
	["tfa_acr"] = true,
    ["tfa_ak47"] = true,
    ["tfa_auga3"] = true,
    ["tfa_famas"] = true,
    ["tfa_m416"] = true,
    ["tfa_l85"] = true,
    ["tfa_m16a4_acog"] = true,
    ["tfa_m4a1"] = true,
    ["tfa_scar"] = true,
    ["tfa_minigun"] = true,
    ["tfa_m249lmg"] = true,
    ["tfa_pkm"] = true,
    ["tfa_deagle"] = true,
    ["tfa_glock"] = true,
    ["tfa_hk45"] = true,
    ["tfa_m29satan"] = true,
    ["tfa_luger"] = true,
    ["tfa_ithacam37"] = true,
    ["tfa_spas12"] = true,
    ["tfa_1887winchester"] = true,
    ["tfa_honeybadger"] = true,
    ["tfa_vector"] = true,
    ["tfa_mp40"] = true,
    ["tfa_mp5sd"] = true,
    ["tfa_mp9"] = true,
    ["tfa_thompson"] = true,
    ["weapon_r_handcuffs"] = true,
    ["vc_spikestrip_wep"] = true,
    ["vc_jerrycan"] = true,
    ["vc_wrench"] = true,
    ["weapon_catswep"] = true,
    ["weapon_dogswep"] = true,
    ["bandage"] = true,
    ["smedicmod_defrib"] = true,
    ["smedicmod_admindefrib"] = true,
    ["smedicmod_medkit"] = true,
    ["smedicmod_syrheal"] = true,
    ["smedicmod_syrpoison"] = true,
    ["mkfishs_rod"] = true,
    ["mkmecanic_wrench"] = true,
    ["weapon_357"] = true,
    ["weapon_ar2"] = true,
    ["weapon_bugbait"] = true,
    ["weapon_crossbow"] = true,
    ["weapon_crowbar"] = true,
    ["weapon_frag"] = true,
    ["weapon_physcannon"] = true,
    ["weapon_pistol"] = true,
    ["weapon_rpg"] = true,
    ["weapon_shotgun"] = true,
    ["weapon_slam"] = true,
    ["weapon_smg1"] = true,
    ["weapon_stunstick"] = true,
    ["dps_weapon"] = true,
    ["weapon_rpt_finebook"] = true,
    ["weapon_rpt_stungun"] = true,
    ["weapon_rpt_handcuff"] = true,
    ["weapon_rpt_wrench"] = true,
    ["weapon_stungun"] = true,
    ["bkeypads_cracker"] = true,
    ["tfa_eft_glock17_christmas"] = true,
    ["tfa_ins2_cz805_chrismas"] = true,
    ["tfa_ins2_asval_noel"] = true,
    ["tfa_ins2_akm_noel"] = true,
    ["tfa_usp_noel"] = true,
    ["rust_bow"] = true,
    ["tfa_ins2_deagle"] = true,
    ["tfa_ins2_wpn_steyrmp40"] = true,
    ["tfa_ins2_wpn_hkmp5kpdw"] = true,
    ["tfa_ins2_scar_h_ssr"] = true,
    ["tfa_ins2_wpn_ak74izh"] = true,
    ["tfa_ins2_l85a2"] = true,
    ["tfa_ins2_mk18"] = true,
    ["tfa_ins2_famas"] = true,
    ["tfa_ins2_eftm4a1"] = true,
    ["tfa_ins2_spas12"] = true,
    ["tfa_custom_ranger"] = true,
    ["tfa_ins2_remington_m870"] = true,
    ["tfa_ins2_remington_m24_sws"] = true,
    ["tfa_cod_accuracy_international_l115a3"] = true,
    ["tfa_ins2_warface_cheytac_m200"] = true,
    ["tfa_ins2_warface_amp_dsr1_nikke_d"] = true,
    ["tfa_ins2_arx160"] = true,
    ["weapon_squid_knife"] = true,
    ["weapon_neon_rifle"] = true,
    ["tfa_ins2_akvalentin"] = true,
    ["tfa_bat"] = true,
    ["tfa_cane"] = true,
    ["tfa_paddle"] = true,
    ["tfa_paddle2"] = true,
    ["tfa_pump"] = true,
    ["tfa_rose"] = true,
    ["tfa_roses"] = true,
    ["tfa_whip"] = true,
    ["tfa_whip2"] = true,
    ["tfa_wine"] = true,
    ["tfa_mw_aac_deepspace"] = true,
    ["tfa_knif_pool_m"] = true,
    ["tfa_watergun"] = true,
    ["bkeycard"] = true,
    ["ins2_ddm4v5"] = true,
    -- cocktails Molotov (sunseteasy_pompier)
    ["weapon_sunseteasy_molotov"] = true,
    ["weapon_sunseteasy_pyromane"] = true
}

-- A table of weapons that cannot be invholstered. Works identically to the above table but exclusively for weapons and /invholster
itemstore.config.InvholsterDisabled = {
	[ "m9k_harpoon" ] = true,
	-- metier journaliste (sunseteasy_journaliste) : appareil, pile de journaux et journal achete
	[ "sunseteasy_appareil_photo" ] = true,
	[ "sunseteasy_journal_vente" ] = true,
	[ "sunseteasy_journal" ] = true,
	-- kit de reparation (sunseteasy_kitreparation)
	[ "weapon_sunseteasy_kitreparation" ] = true,
}

-- Custom items. Defining these will allow server owners to make certain
-- entities pickupable... but may not work 100%. If this is the case, you will probably
-- need to code the item definition yourself.
-- Format for each entry is:
-- <entity class> = { "<name>", "<description>", <stackable (optional)> }
itemstore.config.CustomItems = {
	-- mkcocaine_resellbox = { "Boîte de Cocaine", "Boîte de productio de Cocaine", true },
}

