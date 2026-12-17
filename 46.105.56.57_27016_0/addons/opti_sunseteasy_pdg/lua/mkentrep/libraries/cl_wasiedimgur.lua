-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/mkentrep/libraries/cl_wasiedimgur.lua
-- just because joeyyfrench is so fucking stupid, we need to rework it entirely just for mkprod...
-- and make it 2000% easier because why tf is it that hard?

WasiedImgur = WasiedImgur or {}
WasiedImgur.Cache = {}
WasiedImgur.CacheExpire = {}
WasiedImgur.Downloading = {}
WasiedImgur.DownloadQueue = {}

-- Some configurations
local iCacheDuration = 10 * 60 -- How long the image will be memory-stored before being automatically deleted

-- Get the filename based on a imgur link
function WasiedImgur:GetFilenameFromLink(sLink)
    return string.match(sLink, "i%.imgur%.com/(.+)$")
end

-- Download an imgur image and return the material containing the image
-- Warning: This must be a link with this format: i.imgur.com/XXX.XXX
function WasiedImgur:DownloadFromImgur(sImageLink, fcSuccess, fcError)

    if not string.match(sImageLink, "^https?://i%.imgur%.com/[%w%p]+%.%a%a%a%a?$") then
        return fcError(("Invalid imgur link format: '%s'"):format(sImageLink))
    end

    http.Fetch(sImageLink, function(sData)

        if not file.IsDir("wasied_imgur", "DATA") then
            file.CreateDir("wasied_imgur")
        end

        local sFilename = "wasied_imgur/"..self:GetFilenameFromLink(sImageLink)
        file.Write(sFilename, sData)

        if isfunction(fcSuccess) then
        
            local mMaterial = Material(("../data/%s"):format(sFilename))
            fcSuccess(mMaterial)
        
        end

        -- SUNSET 16/12/2026 : le fichier reste sur le disque. Quand le jeu recharge ses textures
        -- (alt-tab en plein écran, 2e jeu lancé...), il relit l'image depuis ce fichier. Il était effacé
        -- ici : le logo et l'étoile VIP devenaient des carrés de couleur jusqu'au redémarrage du jeu.

    end, function(sError)

        if isfunction(fcError) then
            fcError(("Unable to download image '%s' from HTTP. Error: %s"):format(sImageLink, sError))
        end

    end)

end

-- Get a material or download it if it's not already existing
function WasiedImgur:GetMaterial(sLink, fcHasCallback)

    -- If the cache exists, call the draw function
    if WasiedImgur.Cache[sLink] then

        WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration
        if isfunction(fcHasCallback) then fcHasCallback(WasiedImgur.Cache[sLink]) end

        return WasiedImgur.Cache[sLink]

    end

    -- If not, then download it and do not draw
    if WasiedImgur.Downloading[sLink] then return end
    WasiedImgur.Downloading[sLink] = true

    -- Insert it to the download queue
    local iIdx = table.insert(WasiedImgur.DownloadQueue, {
        sLink = sLink,
        fcDo = function()
            WasiedImgur:DownloadFromImgur(sLink, function(mMaterial)
                
                WasiedImgur.Cache[sLink] = mMaterial
                WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                fcHasCallback(mMaterial)

                -- Trigger the next download if there's any
                if WasiedImgur.DownloadQueue[1] then
                    WasiedImgur.DownloadQueue[1].fcDo()
                end

            end, function(sError)

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                print("WasiedImgur Error: ", sError)

            end)
        end
    })

    if iIdx == 1 then
        WasiedImgur.DownloadQueue[1].fcDo()
    end

end

-- Create the timer that will clear the cache
timer.Create("WasiedImgur:ClearCache", 5, 0, function()
    ProtectedCall(function()
    
        local iCur = CurTime()

        for sLink, iExpireAt in pairs(WasiedImgur.CacheExpire) do
            
            if iExpireAt < iCur then
                WasiedImgur.Cache[sLink] = nil
                WasiedImgur.CacheExpire[sLink] = nil
            end
        
        end
    
    end)
end)
