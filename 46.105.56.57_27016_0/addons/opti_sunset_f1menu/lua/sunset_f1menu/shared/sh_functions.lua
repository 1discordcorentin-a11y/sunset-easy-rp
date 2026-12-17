-- oink.industries
-- lua source: addons/opti_sunset_f1menu/lua/sunset_f1menu/shared/sh_functions.lua
-- Get a const from the constants
function SBuy:GetConst(sCategory, sName)
    return self.Constants[sCategory or "cColors"][sName or "black_bg1"]
end

-- Get a material from the constants
function SBuy:GetMaterial(sName)
    return self:GetConst("mIcons", sName or "background")
end

-- Get a QueryType from the constants
function SBuy:GetQueryType(sName)
    return self:GetConst("sQueryTypes", sName or "string")
end

-- Check if the LocalPlayer own the item or not by his id
function SBuy:IsOwnedPackage(iPackageId)

    if not isnumber(iPackageId) then return end

    for iTableId, t in ipairs(SBuy.tStoreInventory or {}) do
        if tonumber(t.packageid) == iPackageId then return true end
    end

    return false

end
