-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/object_types/weapon_perms/cl_permwep.lua
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('PermWeaponClass')
OBJECT_TYPE.UniqueIdentifier = "PermanentWeapons"


function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    if ply.DModelPanel then
        ply.DModelPanel:EquipWeapon(ashop.GetItemAttribute(plyItem, item, 1))
    end
end

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local wep = weapons.Get(item.metadata[1]) or ashop.DefaultWeaponsHL2[item.metadata[1]]
    local key

    if string.find(item.metadata[1], 'fas2') then
        key = "WM"
    elseif ashop.DefaultWeaponsHL2[item.metadata[1]] then
        key = 1
    else
        key = "WorldModel"
    end

    local m = vgui.Create( "DModelPanel" , pnl ) -- SpawnIcon
    m:Dock(FILL)
    m:SetModel( wep[key] ) -- Model we want for this spawn icon
    m:SetMouseInputEnabled(false)
    m:SetPaintedManually(true)

    m.FarZ = 4096*10

    local mn, mx = m.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    m:SetFOV( 45 )
    m:SetLookAt( (mn + mx) * 0.5 )

    local camPos = Vector(size, size, size)*1.25
    m:SetCamPos( camPos )

    function m:LayoutEntity() end

    function m:PreDrawModel(ent)
        render.SetLightingMode(1)
    end

    function m:PostDrawModel(ent)
        render.SetLightingMode(0)
    end

    if item.metadata[4] then
        m:SetCamPos(item.metadata[4])
    end

    return true, {m}
end

ashop.RegisterObjectType(OBJECT_TYPE)
