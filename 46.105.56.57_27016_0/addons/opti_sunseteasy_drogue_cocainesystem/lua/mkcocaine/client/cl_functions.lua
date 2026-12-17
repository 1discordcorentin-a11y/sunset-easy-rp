-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_cocainesystem/lua/mkcocaine/client/cl_functions.lua
MKCocaine.ScrW = MKCocaine.ScrW or ScrW()
MKCocaine.ScrH = MKCocaine.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKCocaine.ScrW end
RY = RY or function(y) return y / 1080 * MKCocaine.ScrH end

function MKCocaine:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKCocaine:GetConst("sFonts", sFont) then return end

    -- Memoize the font name so we don't rebuild the string every frame for every text
    MKCocaine.tFontNameCache = MKCocaine.tFontNameCache or { [true] = {}, [false] = {} }
    local tByFont = MKCocaine.tFontNameCache[b3D2D][sFont]
    if not tByFont then tByFont = {} MKCocaine.tFontNameCache[b3D2D][sFont] = tByFont end

    local sFontName = tByFont[iSize]
    if not sFontName then
        sFontName = ((b3D2D and "MKCocaine:Font:3D2D:%s:%i" or "MKCocaine:Font:%s:%i")):format(sFont, iSize)
        tByFont[iSize] = sFontName
    end

    if not MKCocaine.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKCocaine.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKCocaine:Font3D2D(sFont, iSize)
    return MKCocaine:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
MKCocaine.tWrapCache = MKCocaine.tWrapCache or {}
function MKCocaine:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	-- The wrapped result only changes with its inputs (text is static), so cache it
	-- instead of re-measuring every word every frame. Cleared on resolution change.
	local sCacheKey = ("%s|%s|%s|%s"):format(sText, iSizeMax, sFont, iMaxLines)
	local sCached = MKCocaine.tWrapCache[sCacheKey]
	if sCached then return sCached end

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

	MKCocaine.tWrapCache[sCacheKey] = sShouldDraw
	return sShouldDraw

end

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKCocaine:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end
