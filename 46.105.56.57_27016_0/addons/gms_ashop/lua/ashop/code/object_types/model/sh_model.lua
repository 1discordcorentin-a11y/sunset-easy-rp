-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/object_types/model/sh_model.lua
local OBJECT_TYPE = {}

-- Capture l'etat des bodygroups sous forme de map id -> valeur selectionnee.
-- IMPORTANT : ply:GetBodyGroups() (pluriel) renvoie un tableau de DESCRIPTEURS
-- ({id, name, num...}), pas les valeurs. Stocker ca tel quel faisait passer une
-- table a SetBodygroup() lors de la restauration -> crash. On stocke donc
-- id -> ply:GetBodygroup(id) (un nombre), exploitable directement au remove.
local function captureBodygroups(ply)
    local t = {}
    for _, v in ipairs(ply:GetBodyGroups() or {}) do
        t[v.id] = ply:GetBodygroup(v.id)
    end
    return t
end

OBJECT_TYPE.Name = ashop.L('PlayerModelClass')
OBJECT_TYPE.DefaultRender = "Accessories"
OBJECT_TYPE.UniqueIdentifier = "PlayerModel"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('PlayerModel1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },
    [2] = {
        name = ashop.L('PlayerModel2'),
        type = TYPE_STRING,
    },
    [3] = {
        name = ashop.L('PlayerModel3'),
        type = TYPE_NUMBER,
    },
    [4] = {
        name = ashop.L('PreviewPos'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 200,
        }
    }
}

OBJECT_TYPE.SlotDefault = 1

// All players
function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    if !plyItem.ent then return end

    if metadataKey == 1 then
        ply:SetModel(newValue)
    elseif ply:GetModel() == item.metadata[1] then
        if metadataKey == 2 then
            ply:SetBodyGroups(newValue)
        elseif metadataKey == 3 then
            ply:SetSkin(newValue)
        end
    end
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    if ply.DModelPanel then
        if string.lower(ply.DModelPanel:GetModel()) != string.lower(ashop.GetItemAttribute(plyItem, item, 1)) then
            ply.ashop_oldmodel = ply:GetModel()
            ply.ashop_oldskin = ply:GetSkin()
            ply.ashop_oldbodygroups = captureBodygroups(ply)
            ply.DModelPanel:SetModel(ashop.GetItemAttribute(plyItem, item, 1))

            local s = ashop.GetItemAttribute(plyItem, item, 3)
            if s then
                ply.DModelPanel:SetSkin(s)
            end

            local b = ashop.GetItemAttribute(plyItem, item, 2)
            if b then
                ply.DModelPanel:SetBodyGroups(b)
            end
        end
    else
        ply.ashop_oldmodel = ply:GetModel()
        ply.ashop_oldskin = ply:GetSkin()
        ply.ashop_oldbodygroups = captureBodygroups(ply)

        ply:SetModel(ashop.GetItemAttribute(plyItem, item, 1))

        local s = ashop.GetItemAttribute(plyItem, item, 3)

        if s then
            ply:SetSkin(s)
        end

        local b = ashop.GetItemAttribute(plyItem, item, 2)

        if b then
            ply:SetBodyGroups(b)
        end
    end
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    if ply.ashop_oldmodel then
        local oldModel = ply.ashop_oldmodel
        ply.ashop_oldmodel = nil

        if ply:GetModel() == ashop.GetItemAttribute(plyItem, item, 1) then
            if ply.DModelPanel then
                ply.DModelPanel:SetModel(oldModel)
                ply.DModelPanel:SetSkin(ply.ashop_oldskin or 0)

                for k, v in pairs(ply.DModelPanel.Entity:GetBodyGroups() or {}) do
                    local bgid = v.id
                    local bgs = ply.ashop_oldbodygroups or {}
                    ply.DModelPanel.Entity:SetBodygroup(bgid, bgs[bgid] or 0)
                end
            else
                ply:SetModel(oldModel)
                ply:SetSkin(ply.ashop_oldskin or 0)

                for k, v in pairs(ply:GetBodyGroups() or {}) do
                    local bgid = v.id
                    local bgs = ply.ashop_oldbodygroups or {}
                    ply:SetBodygroup(bgid, bgs[bgid] or 0)
                end
            end
        end
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)
