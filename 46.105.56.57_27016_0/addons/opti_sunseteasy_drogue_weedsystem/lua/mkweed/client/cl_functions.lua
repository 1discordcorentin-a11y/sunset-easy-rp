-- oink.industries
-- lua source: addons/opti_sunseteasy_drogue_weedsystem/lua/mkweed/client/cl_functions.lua
MKWeed.ScrW = MKWeed.ScrW or ScrW()
MKWeed.ScrH = MKWeed.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKWeed.ScrW end
RY = RY or function(y) return y / 1080 * MKWeed.ScrH end

function MKWeed:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKWeed:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKWeed:Font:3D2D:%s:%i" or "MKWeed:Font:%s:%i")):format(sFont, iSize)

    if not MKWeed.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKWeed.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKWeed:Font3D2D(sFont, iSize)
    return MKWeed:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKWeed:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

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

	return sShouldDraw

end

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKWeed:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end
