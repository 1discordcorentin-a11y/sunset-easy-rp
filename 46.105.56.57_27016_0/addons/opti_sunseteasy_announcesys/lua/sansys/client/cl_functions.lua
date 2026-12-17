-- oink.industries
-- lua source: addons/opti_sunseteasy_announcesys/lua/sansys/client/cl_functions.lua
SAnSys.tRegistedFonts = SAnSys.tRegistedFonts or {}
SAnSys.ScrW = SAnSys.ScrW or ScrW()
SAnSys.ScrH = SAnSys.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * SAnSys.ScrW end
RY = RY or function(y) return y / 1080 * SAnSys.ScrH end

function SAnSys:CreateFont(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not SAnSys:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "SAnSys:Font:3D2D:%s:%i" or "SAnSys:Font:%s:%i")):format(sFont, iSize)

    if not SAnSys.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        SAnSys.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function SAnSys:Font3D2D(sFont, iSize)
    return SAnSys:Font(sFont, iSize, nil, true)
end

SAnSys.tRegisteredDics = SAnSys.tRegisteredDics or {}

-- Draw a filled circle
function SAnSys:DrawDisc(x, y, iRadius, iProgress, cColor, iOffset)

	if not isnumber(x) or not isnumber(y) then return end

	local tDisc = {}
	iOffset = iOffset or 0
	iRadius = iRadius or 25
	iProgress = iProgress or 360
	cColor = cColor or color_white

    local sId = ("%s_%s_%s_%s_%s"):format(x, y, iRadius, iProgress, iOffset)
    if not SAnSys.tRegisteredDics[sId] then

        table.insert(tDisc, { x = x, y = y })
        for i = 0, iProgress do
            local iRad = math.rad(-i + iOffset)
            table.insert(tDisc, { x = x + math.sin(iRad) * iRadius, y = y + math.cos(iRad) * iRadius })
        end
        
        local iRad = math.rad(0)
        table.insert(tDisc, { x = x, y = y })

        SAnSys.tRegisteredDics[sId] = tDisc

    end

	draw.NoTexture()
	surface.SetDrawColor(cColor)
	surface.DrawPoly(SAnSys.tRegisteredDics[sId])

end


-- Auto wrap a text
function SAnSys:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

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
