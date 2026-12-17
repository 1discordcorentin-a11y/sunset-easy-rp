-- oink.industries
-- lua source: addons/opti_sunseteasy_foodsystem/lua/mkfood/client/cl_functions.lua
MKFood.ScrW = MKFood.ScrW or ScrW()
MKFood.ScrH = MKFood.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKFood.ScrW end
RY = RY or function(y) return y / 1080 * MKFood.ScrH end

function MKFood:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKFood:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKFood:Font:3D2D:%s:%i" or "MKFood:Font:%s:%i")):format(sFont, iSize)

    if not MKFood.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKFood.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKFood:Font3D2D(sFont, iSize)
    return MKFood:Font(sFont, iSize, nil, true)
end

