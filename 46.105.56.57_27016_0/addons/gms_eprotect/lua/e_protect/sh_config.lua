-- oink.industries
-- lua source: addons/gms_eprotect/lua/e_protect/sh_config.lua
eProtect = eProtect or {}

eProtect.config = eProtect.config or {}

eProtect.config["language"] = "en"

eProtect.config["prefix"] = "[eProtect] "

eProtect.config["storage_type"] = "sql_local"-- (sql_local or mysql)

eProtect.config["disablehttplogging"] = true -- If a DRM is ran after eProtect it could break if they check for HTTP modifications! If so make this true.

eProtect.config["ignoreDRM"] = false

eProtect.config["scURL"] = "https://stromic.dev/eprotect/img.php" -- This is the URL used to handle screenshots, can be self hosted here: https://github.com/Stromic/eprotect-web

eProtect.config["punishMaliciousIntent"] = true

eProtect.config["disabledModules"] = {
    ["identifier"] = false,
    ["detection_log"] = false,
    ["net_limiter"] = false,
    ["net_logger"] = true, -- SUNSET PERF 24/09/2026 : desactive ; a chaque message net recu il bouclait sur tous les joueurs (3 SteamID() chacun). Le limiteur anti-flood reste actif
    ["exploit_patcher"] = false,
    ["exploit_finder"] = false,
    ["fake_exploits"] = false,
    ["data_snooper"] = false
}

eProtect.config["permission"] = {
    ["owner"] = true,
    ["superadmin"] = true
}
