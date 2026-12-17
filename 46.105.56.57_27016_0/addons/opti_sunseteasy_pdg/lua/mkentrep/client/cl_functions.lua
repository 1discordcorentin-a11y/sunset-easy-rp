-- oink.industries
-- lua source: addons/opti_sunseteasy_pdg/lua/mkentrep/client/cl_functions.lua
MKEntreP.ScrW = MKEntreP.ScrW or ScrW()
MKEntreP.ScrH = MKEntreP.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKEntreP.ScrW end
RY = RY or function(y) return y / 1080 * MKEntreP.ScrH end

function MKEntreP:Font(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKEntreP:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKEntreP:Font:3D2D:%s:%i" or "MKEntreP:Font:%s:%i")):format(sFont, iSize)

    if not MKEntreP.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKEntreP.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

MKEntreP.tFont3D2DKeys = MKEntreP.tFont3D2DKeys or {}
function MKEntreP:Font3D2D(sFont, iSize)

    local sKey = (sFont or "Medium") .. (iSize or 25)
    local sCached = MKEntreP.tFont3D2DKeys[sKey]
    if sCached then return sCached end

    local sFontName = MKEntreP:Font(sFont, iSize, nil, true)
    MKEntreP.tFont3D2DKeys[sKey] = sFontName

    return sFontName

end

-- Auto wrap a text (cached: the input text/font are static, no need to recompute every frame)
MKEntreP.tWrapCache = MKEntreP.tWrapCache or {}
function MKEntreP:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local sCacheKey = ("%s|%s|%s|%s"):format(sText, iSizeMax, sFont, iMaxLines)
	if MKEntreP.tWrapCache[sCacheKey] then return MKEntreP.tWrapCache[sCacheKey] end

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

	MKEntreP.tWrapCache[sCacheKey] = sShouldDraw
	return sShouldDraw

end

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKEntreP:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end
