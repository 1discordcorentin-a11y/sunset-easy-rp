-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/object_types/title_code/text/sh_text.lua
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TextClass')
OBJECT_TYPE.DefaultRender = "Titles"
OBJECT_TYPE.UniqueIdentifier = "TitleText"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('TextClass'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    }
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.NoChild = true
OBJECT_TYPE.BlockSlotEdit = true

ashop.RegisterObjectType(OBJECT_TYPE)
