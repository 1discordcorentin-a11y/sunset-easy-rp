-- oink.industries
-- lua source: addons/opti_sunseteasy_mecano/lua/mkmecanic/client/cl_functions.lua
MKMecanic.ScrW = MKMecanic.ScrW or ScrW()
MKMecanic.ScrH = MKMecanic.ScrH or ScrH()

-- Resolution scaling helpers (kept under the MKMecanic namespace to avoid
-- polluting / colliding with the global table used by other addons).
function MKMecanic.RX(x) return x / 1920 * MKMecanic.ScrW end
function MKMecanic.RY(y) return y / 1080 * MKMecanic.ScrH end

-- Local aliases for fast lookups inside render loops.
local RX, RY = MKMecanic.RX, MKMecanic.RY

function MKMecanic:Font(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKMecanic:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKMecanic:Font:3D2D:%s:%i" or "MKMecanic:Font:%s:%i")):format(sFont, iSize)

    if not MKMecanic.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKMecanic.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKMecanic:Font3D2D(sFont, iSize)
    return MKMecanic:Font(sFont, iSize, nil, true)
end
