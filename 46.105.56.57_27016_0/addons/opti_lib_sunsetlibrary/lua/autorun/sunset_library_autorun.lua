-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/autorun/sunset_library_autorun.lua
Sunset = Sunset or {}

Sunset.Override = Sunset.Override or {}
Sunset.Language = Sunset.Language or {}
Sunset.API = Sunset.API or {}

Sunset.Config = Sunset.Config or {}
Sunset.Constants = Sunset.Constants or {}

-- List of the actions for files
local tActionsFiles = {

    ["cl_"] = function(sName)

        if SERVER then
            AddCSLuaFile(sName)
        else
            include(sName)
        end

    end,
    ["sv_"] = function(sName)

        if SERVER then
            include(sName)
        end

    end,
    ["sh_"] = function(sName)

        include(sName)
        AddCSLuaFile(sName)

    end,
    ["content"] = function(sName)

        if SERVER then
            resource.AddFile(sName)
        end

    end

}

-- Load a file from the gamemode
function Sunset:LoadFile(sName)

    if sName:find(".lua") then

        if sName:find("cl_") then
            tActionsFiles["cl_"](sName)
        elseif sName:find("sv_") then
            tActionsFiles["sv_"](sName)
        elseif sName:find("sh_") then
            tActionsFiles["sh_"](sName)
        else
            tActionsFiles["sh_"](sName)
        end

    else
        tActionsFiles["content"](sName)
    end

end

-- Load a folder from the addons
function Sunset:LoadFolder(sName, sTypeFolder)

    sTypeFolder = sTypeFolder or "LUA"
    local tFiles, tFolder = file.Find(("%s/*"):format(sName), sTypeFolder)

    for i, s in ipairs(tFiles) do
        self:LoadFile(("%s/%s"):format(sName, s))
    end

    for i, s in ipairs(tFolder) do
        self:LoadFolder(("%s/%s"):format(sName, s))
    end

end

-- Search somes files and folders in a folder
function Sunset:LoadAfterFinding(sFolderName, sTypeFolder, bOnlyFiles)

    sTypeFolder = sTypeFolder or "LUA"
    bOnlyFiles = bOnlyFiles or false

    local tFiles, tFolder = file.Find(("%s/*"):format(sFolderName), sTypeFolder)

    -- Find all the files and load it on the server
    for i, s in ipairs(tFiles) do
        self:LoadFile(("%s/%s"):format(sFolderName, s))
    end

    if bOnlyFiles then return end

    -- Find all the folders and load it on the server
    for i, s in ipairs(tFolder) do
        self:LoadFolder(("%s/%s"):format(sFolderName, s))
    end

end

-- Start loading all the fouding files and folders
function Sunset:StartLoading()

    -- Loading the library first
    self:LoadFile("sunset_library/sh_constants.lua")
    self:LoadFile("sunset_library/shared/sh_functions.lua")
    
    self:LoadAfterFinding("sunset_library", "LUA")

    local tFiles, tFolder = file.Find("sunset_*", "LUA")
    
    -- Search somes files and folders after finding others sunset's folders
    for i, s in ipairs(tFolder) do
        if s == "sunset_library" or s == "sunset_weapon_pass" then continue end
        self:LoadAfterFinding(s, "LUA")
    end

    local tMatFiles, tMatFolders = file.Find("materials/sunset_*", "GAME")

    -- Search somes files and folders after finding others sunset's materiasl folders
    for i, s in ipairs(tMatFolders) do
        if not s:find("sunset") then continue end
        self:LoadAfterFinding(("materials/%s"):format(s), "GAME")
    end

    local tSoundFiles, tSoundFolders = file.Find("sound/sunset/*", "GAME")
    
    -- Search somes fonts from sunset
    for i, s in ipairs(tSoundFiles) do
        self:LoadAfterFinding(("%s/%s"):format("sound/sunset", s), "GAME")
    end

    for i, s in ipairs(tSoundFolders) do
        self:LoadAfterFinding(("%s/%s"):format("sound/sunset", s), "GAME")
    end

    local tFontsFiles, tFontsFolders = file.Find("resource/fonts/sunset/*", "GAME")
    
    -- Search somes fonts from sunset
    for i, s in ipairs(tFontsFiles) do
        self:LoadAfterFinding(("%s/%s"):format("resource/fonts/sunset", s), "GAME")
    end

end

-- Loading all the finding files in the addons
print(("[Sunset] Loading the addons..."))
Sunset:StartLoading()
print(("[Sunset] All the addons are loaded !"))
