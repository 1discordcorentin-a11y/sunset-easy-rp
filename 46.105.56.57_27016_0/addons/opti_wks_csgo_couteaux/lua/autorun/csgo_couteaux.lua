-- oink.industries
-- lua source: addons/opti_wks_csgo_couteaux/lua/autorun/csgo_couteaux.lua
-- Couteaux CS:GO (version allegee pour Sunset EasyRP) : sons + liste des 36 couteaux
-- Les noms d'armes restent ceux du pack d'origine (csgo_karambit_fade, ...).
AddCSLuaFile()

----------------------------------------------------------------- Sons
local function son( name, chan, vol, lvl, snd, pitch )
  sound.Add( { name = name, channel = chan, volume = vol, level = lvl, pitch = pitch, sound = snd } )
end
local d = "csgo_knife/"

-- Coups (script de base)
son( "csgo_knife.Deploy",  CHAN_WEAPON, 0.4, 65, d .. "knife_deploy1.wav" )
son( "csgo_knife.Hit",     CHAN_WEAPON, 1.0, 65, { d .. "knife_hit1.wav", d .. "knife_hit2.wav", d .. "knife_hit3.wav", d .. "knife_hit4.wav" } )
son( "csgo_knife.HitWall", CHAN_WEAPON, 1.0, 65, { d .. "knife_hit_01.wav", d .. "knife_hit_02.wav", d .. "knife_hit_03.wav", d .. "knife_hit_04.wav", d .. "knife_hit_05.wav" } )
son( "csgo_knife.Slash",   CHAN_WEAPON, { 0.5, 1.0 }, 65, { d .. "knife_slash1.wav", d .. "knife_slash2.wav" }, { 97, 105 } )
son( "csgo_knife.Stab",    CHAN_WEAPON, 1.0, 65, d .. "knife_stab.wav" )

-- Animations des modeles (le niveau sonore par defaut est garde, comme dans le pack d'origine)
son( "csgo_ButterflyKnife.backstab01", CHAN_ITEM, 0.4, nil, d .. "bknife_backstab01.wav" )
son( "csgo_ButterflyKnife.backstab02", CHAN_ITEM, 0.4, nil, d .. "bknife_backstab02.wav" )
son( "csgo_ButterflyKnife.draw01",     CHAN_ITEM, 0.6, nil, d .. "bknife_draw01.wav" )
son( "csgo_ButterflyKnife.draw02",     CHAN_ITEM, 0.6, nil, d .. "bknife_draw02.wav" )
for _, n in ipairs( { "look01_a", "look01_b", "look02_a", "look02_b", "look03_a", "look03_b" } ) do
  son( "csgo_ButterflyKnife." .. n, CHAN_ITEM, 0.4, nil, d .. "bknife_" .. n .. ".wav" )
end
son( "csgo_KnifeFalchion.inspect", CHAN_STATIC, 1, nil, d .. "knife_falchion_inspect.wav" )
son( "csgo_KnifeFalchion.draw",    CHAN_STATIC, { 0.4, 0.9 }, nil, d .. "knife_falchion_draw.wav", { 97, 105 } )
son( "csgo_KnifeFalchion.Catch",   CHAN_STATIC, { 0.3, 0.7 }, nil, d .. "knife_falchion_catch.wav", { 97, 105 } )
son( "csgo_Weapon.WeaponMove1", CHAN_ITEM, 0.15, nil, d .. "movement1.wav" )
son( "csgo_Weapon.WeaponMove2", CHAN_ITEM, 0.15, nil, d .. "movement2.wav" )
son( "csgo_Weapon.WeaponMove3", CHAN_ITEM, 0.15, nil, d .. "movement3.wav" )
son( "csgo_KnifePush.Attack1Heavy", CHAN_STATIC, { 0.1, 0.2 }, 65, { d .. "knife_push_attack1_heavy_01.wav", d .. "knife_push_attack1_heavy_02.wav", d .. "knife_push_attack1_heavy_03.wav", d .. "knife_push_attack1_heavy_04.wav" }, { 98, 105 } )
son( "csgo_KnifePush.LookAtStart",  CHAN_STATIC, 0.2, 65, d .. "knife_push_lookat_start.wav" )
son( "csgo_KnifePush.LookAtEnd",    CHAN_STATIC, 0.2, 65, d .. "knife_push_lookat_end.wav" )
son( "csgo_KnifePush.Draw",         CHAN_STATIC, 0.3, 65, d .. "knife_push_draw.wav" )

----------------------------------------------------------------- Couteaux
local NOMS = {
  case = "Case Hardened", crimsonwebs = "Crimson Webs", webs = "Crimson Webs", fade = "Fade", lore = "Lore",
  marblefade = "Marble Fade", night = "Night", tiger = "Tiger Tooth", ultraviolet = "Ultraviolet",
}

-- { famille, nom affiche, modele, dagues, { skin = numero du skin dans le modele } }
local COUTEAUX = {
  { "karambit",  "Karambit Knife",   "karambit",  false, { case = 2, crimsonwebs = 3, fade = 6, lore = 19, marblefade = 13, ultraviolet = 10 } },
  { "butterfly", "Butterfly Knife",  "butterfly", false, { case = 2, crimsonwebs = 3, fade = 6, marblefade = 13, night = 7, ultraviolet = 10 } },
  { "m9",        "M9 Bayonet Knife", "m9",        false, { case = 2, crimsonwebs = 3, fade = 6, lore = 19, marblefade = 13, ultraviolet = 10 } },
  { "flip",      "Flip Knife",       "flip",      false, { case = 2, crimsonwebs = 3, fade = 6, lore = 19, marblefade = 13, ultraviolet = 10 } },
  { "falchion",  "Falchion Knife",   "falchion",  false, { case = 2, crimsonwebs = 3, fade = 6, marblefade = 13, tiger = 9, ultraviolet = 10 } },
  { "daggers",   "Shadow Daggers",   "push",      true,  { case = 2, fade = 5, marblefade = 14, tiger = 9, ultraviolet = 10, webs = 11 } },
}

for _, c in ipairs( COUTEAUX ) do
  local famille, nom, modele, dagues, skins = c[1], c[2], c[3], c[4], c[5]
  local vm, wm = "models/weapons/v_csgo_" .. modele .. ".mdl", "models/weapons/w_csgo_" .. modele .. ".mdl"
  util.PrecacheModel( vm )
  util.PrecacheModel( wm )

  for skin, index in pairs( skins ) do
    local classe = "csgo_" .. famille .. "_" .. skin
    weapons.Register( {
      Base       = "csgo_baseknife",
      Folder     = "weapons/" .. classe,
      PrintName  = nom .. " | " .. NOMS[skin],
      Category   = "CS:GO Knives",
      Spawnable  = true,
      AdminSpawnable = true,
      ViewModel  = vm,
      WorldModel = wm,
      SkinIndex  = index,
      AreDaggers = dagues,
      Icon       = "vgui/entities/" .. classe .. ".vmt",
      Primary    = {},
      Secondary  = {},
    }, classe )
  end
end

