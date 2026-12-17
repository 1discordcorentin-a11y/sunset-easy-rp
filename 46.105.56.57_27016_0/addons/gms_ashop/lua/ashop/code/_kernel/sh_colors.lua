-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/_kernel/sh_colors.lua
function ashop.GetColor(name, alpha)
    local clr = ashop.Config.colors[name]
    return alpha and ColorAlpha(clr, alpha) or clr
end
