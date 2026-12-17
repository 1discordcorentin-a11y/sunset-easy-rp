-- oink.industries
-- lua source: addons/opti_sunseteasy_gunshop/lua/mkguns/client/cl_functions.lua
MKGunS.ScrW = MKGunS.ScrW or ScrW()
MKGunS.ScrH = MKGunS.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKGunS.ScrW end
RY = RY or function(y) return y / 1080 * MKGunS.ScrH end

function MKGunS:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKGunS:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKGunS:Font:3D2D:%s:%i" or "MKGunS:Font:%s:%i")):format(sFont, iSize)

    if not MKGunS.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKGunS.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKGunS:Font3D2D(sFont, iSize)
    return MKGunS:Font(sFont, iSize, nil, true)
end
