-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/vgui/cl_circular_avatar.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

function PANEL:Init()
    self.RCDAvatar = vgui.Create("AvatarImage", self)
    self.RCDAvatar:Dock(FILL)
    self.RCDAvatar:SetPaintedManually(true)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function PANEL:Paint(w, h)
    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)

    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)

    RCD.DrawCircle(w/2, h/2, w/2, 0, 380, RCD.Colors["white"])

    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    self.RCDAvatar:PaintManual()

    render.SetStencilEnable(false)
    render.ClearStencil()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

vgui.Register("RCD:CircularAvatar", PANEL)

