-- oink.industries
-- lua source: addons/opti_sunseteasy_policesystem/lua/mkpolices/client/cl_functions.lua
MKPoliceS.ScrW = MKPoliceS.ScrW or ScrW()
MKPoliceS.ScrH = MKPoliceS.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKPoliceS.ScrW end
RY = RY or function(y) return y / 1080 * MKPoliceS.ScrH end

-- Caches client (vidés sur changement de résolution dans cl_hooks)
MKPoliceS.tFontCache = MKPoliceS.tFontCache or {}
MKPoliceS.tWrapCache = MKPoliceS.tWrapCache or {}

function MKPoliceS:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then

		local sKey = ("%s|%s|%s|%s"):format(tostring(sFont), tostring(iSize), tostring(iWeigth), tostring(b3D2D))
		local xCached = MKPoliceS.tFontCache[sKey]
		if xCached ~= nil then return xCached end

		local xFont = Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
		if xFont ~= nil then MKPoliceS.tFontCache[sKey] = xFont end

		return xFont

	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKPoliceS:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKPoliceS:Font:3D2D:%s:%i" or "MKPoliceS:Font:%s:%i")):format(sFont, iSize)

    if not MKPoliceS.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKPoliceS.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKPoliceS:Font3D2D(sFont, iSize)
    return MKPoliceS:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKPoliceS:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local sCacheKey = ("%s|%s|%s|%s"):format(tostring(sText), tostring(iSizeMax), tostring(sFont), tostring(iMaxLines))
	local sCached = MKPoliceS.tWrapCache[sCacheKey]
	if sCached ~= nil then return sCached end

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	MKPoliceS.tWrapCache[sCacheKey] = sShouldDraw

	return sShouldDraw

end
