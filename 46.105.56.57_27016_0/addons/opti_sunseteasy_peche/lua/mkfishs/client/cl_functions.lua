-- oink.industries
-- lua source: addons/opti_sunseteasy_peche/lua/mkfishs/client/cl_functions.lua
MKFishs.ScrW = MKFishs.ScrW or ScrW()
MKFishs.ScrH = MKFishs.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKFishs.ScrW end
RY = RY or function(y) return y / 1080 * MKFishs.ScrH end

function MKFishs:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKFishs:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKFishs:Font:3D2D:%s:%i" or "MKFishs:Font:%s:%i")):format(sFont, iSize)

    if not MKFishs.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKFishs.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKFishs:Font3D2D(sFont, iSize)
    return MKFishs:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKFishs:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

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
function MKFishs:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end
