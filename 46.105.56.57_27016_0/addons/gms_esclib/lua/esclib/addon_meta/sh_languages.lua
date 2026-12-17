-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/addon_meta/sh_languages.lua
-- esclib Addon Languages
-- Localization system for addons

local esclib = esclib
local ADDON_META = esclib.ADDON_META

---Register languages for addon
---@param langs table
function ADDON_META:RegisterLanguages(langs)
    if not langs then return end
    if not istable(langs) then return end
    esclib:SafeMerge(self.data.languages, langs, true)
end

---Get current language
---@return string
function ADDON_META:GetLanguage()
    return self.info.language
end

---Get default language
---@return string
function ADDON_META:GetDefaultLanguage()
    return self.info.default_language
end

---Get all languages
---@return table
function ADDON_META:GetLanguages()
    return self.data.languages
end

---Check if language exists
---@param lang string
---@return boolean
function ADDON_META:HasLanguage(lang)
    return self.data.languages[lang] ~= nil
end

---Save current language (handled by server, kept for compatibility)
function ADDON_META:SaveLanguage()
    -- Language is now saved on server globally
end

---Load language - use default language (server will override)
function ADDON_META:LoadLanguage()
    local game_language = GetConVar("gmod_language"):GetString()
    if self:HasLanguage(game_language) then
        self:SetLanguage(game_language)
    else
        self:SetLanguage(self:GetDefaultLanguage())
    end
end

---Set current language
---@param lang string
---@return boolean
function ADDON_META:SetLanguage(lang)
    if not lang then return false end
    if not isstring(lang) then return false end
    lang = string.lower(lang)
    
    if self:HasLanguage(lang) then
        self.info.language = lang
        return true
    end
    return false
end

---Set default language
---@param lang string
---@param dont_load boolean|nil (deprecated, language is now global)
function ADDON_META:SetDefaultLanguage(lang, dont_load)
    if self:HasLanguage(lang) then
        self.info.default_language = lang
        -- Set initial language if not already set by server
        if not self.info.language then
            self:LoadLanguage()
        end
    end
end

---Translate key to current language
---@param var string Translation key
---@param lang string|nil Optional language override
---@return string
function ADDON_META:Translate(var, lang)
    if not var or var == "" then return "" end
    
    local def_lang = self:GetDefaultLanguage()
    local cLang = lang or (self:GetLanguage() or def_lang)
    local languages = self:GetLanguages()
    
    if languages[cLang] then
        if not languages[cLang][var] then
            return "#" .. var
        end
        return languages[cLang][var]
    else
        if cLang == def_lang then -- prevent recursion
            return "#" .. var
        end
        return self:Translate(var, def_lang)
    end
end

---Translate if string starts with #
---@param var string
---@param lang string|nil
---@return string
function ADDON_META:TranslateIf(var, lang)
    if string.StartsWith(var, "#") then
        var = string.TrimLeft(var, "#")
        return self:Translate(var, lang)
    else
        return var
    end
end

---Check if translation exists
---@param var string
---@param lang string|nil
---@return boolean
function ADDON_META:CanTranslate(var, lang)
    if not var then return false end
    lang = lang or (self.info.language or (self.info.default_language or "en"))
    local lv = self:GetLanguages()[lang]
    
    if lv then
        return lv[var] ~= nil
    else
        return false
    end
end


