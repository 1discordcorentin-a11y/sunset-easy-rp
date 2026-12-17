-- oink.industries
-- lua source: addons/sunseteasy_livreur/lua/sdeliverys/client/cl_functions.lua
SDeliverys.ScrW = SDeliverys.ScrW or ScrW()
SDeliverys.ScrH = SDeliverys.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * SDeliverys.ScrW end
RY = RY or function(y) return y / 1080 * SDeliverys.ScrH end

function SDeliverys:Font(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not SDeliverys:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "SDeliverys:Font:3D2D:%s:%i" or "SDeliverys:Font:%s:%i")):format(sFont, iSize)

    if not SDeliverys.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        SDeliverys.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function SDeliverys:Font3D2D(sFont, iSize)
    return self:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function SDeliverys:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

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

-- Draw a 3D2D Sphere on a position
-- Draw a 3D2D Sphere on a position
function SDeliverys:Draw3D2DSphere(vecPos, iRadius, cColor, iDistance, iSphereQuality, iOffset, bDrawSphere)

    -- Patch : si vecPos est une string, on la convertit en Vector
    if isstring(vecPos) then
        local clean = vecPos:gsub("[%[%],]", " ")
        local x, y, z = clean:match("(-?[%d%.]+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)")
        if x then
            vecPos = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
        else
            vecPos = Vector(0, 0, 0)
        end
    elseif istable(vecPos) then
        vecPos = Vector(tonumber(vecPos.x or vecPos[1] or 0), tonumber(vecPos.y or vecPos[2] or 0), tonumber(vecPos.z or vecPos[3] or 0))
    end

    iRadius = iRadius or 100
    cColor = cColor or color_white
    iDistance = iDistance or 500 ^ 2
    iSphereQuality = iSphereQuality or 30
    iOffset = iOffset or 10
    bDrawSphere = bDrawSphere or true

    if not isvector(vecPos) then return end
    if LocalPlayer():GetPos():DistToSqr(vecPos) > iDistance ^ 2 then return end
    
    local iCurrentRadius = 10
    local iAnimStart = 0
    local iAnimDuration = 0.5
    local vecCurrentColor = cColor:ToVector()
    local vecNewColor = cColor:ToVector()

    local cNegative = ColorAlpha(color_black, 0)

    if iCurrentRadius ~= iRadius then
        iCurrentRadius = Lerp((SysTime() - iAnimStart) / iAnimDuration, iCurrentRadius, iRadius)
        if math.ceil(iCurrentRadius) == math.ceil(iRadius) then
            iCurrentRadius = iRadius
        end
    end

    vecCurrentColor = LerpVector(FrameTime(), vecCurrentColor, vecNewColor)

    -- Clear stencil
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()

    -- Draw our stencil
    render.SetColorMaterial()
    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilTestMask(0xFF)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)

    render.SetStencilZFailOperation(STENCILOPERATION_REPLACE)
    render.DrawSphere(vecPos, -iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_INCR)
    render.DrawSphere(vecPos, -(iCurrentRadius - iOffset), iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius - iOffset, iSphereQuality, iSphereQuality, cNegative)
    
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)

    cam.Start2D()
        surface.SetDrawColor(vecCurrentColor:ToColor())
        surface.DrawRect(0, 0, SDeliverys.ScrW, SDeliverys.ScrH)
    cam.End2D()

    render.SetStencilEnable(false)
    render.ClearStencil()

end

