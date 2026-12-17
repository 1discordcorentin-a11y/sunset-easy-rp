-- oink.industries
-- lua source: addons/opti_sunseteasy_quesjob/lua/mkquesjobs/client/cl_functions.lua
MKQuesJobs.ScrW = MKQuesJobs.ScrW or ScrW()
MKQuesJobs.ScrH = MKQuesJobs.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKQuesJobs.ScrW end
RY = RY or function(y) return y / 1080 * MKQuesJobs.ScrH end

function MKQuesJobs:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKQuesJobs:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKQuesJobs:Font:3D2D:%s:%i" or "MKQuesJobs:Font:%s:%i")):format(sFont, iSize)

    if not MKQuesJobs.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKQuesJobs.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKQuesJobs:Font3D2D(sFont, iSize)
    return MKQuesJobs:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKQuesJobs:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local iTextSize = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if iTextSize then
			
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
