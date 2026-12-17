-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/_kernel/sh_permissions.lua
function ashop.PermissionCreate(name, minAccess, desc)
    CAMI.RegisterPrivilege({
        Name = name,
        MinAccess = minAccess,
        Description = desc
    })
end
