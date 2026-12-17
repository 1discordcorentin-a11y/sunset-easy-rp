-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/logs/sh_init.lua
ashop.Logs = ashop.Logs or {}

ashop.Logs.CountPerPage = 17
ashop.Logs.IDs = {
    BuyItem = 1,
    BuyItemOffline = 2,

    ChangeUserMetadata = 3,
    ChangeMoney = 4,
    ChangeMoney_Offline = 7,

    RankGroupCreateBy = 5,
    RankGroupEditBy = 6,
    RankGroupDelete = 8,

    Rarity_Delete = 9,
    Rarity_Create = 10,

    Item_Delete = 11,
    Item_Update = 12,
    Item_Create = 36,

    ObjectType_Create = 13,
    ObjectType_Update = 14, //
    ObjectType_Delete = 15,

    Render_Edit = 16,
    Render_Create = 17,
    Render_Delete = 18,

    Pac3_Create = 19,
    Pac3_Update = 20,
    Pac3_Delete = 21,

    Currency_Used = 22,
    Currency_New = 23,
    Currency_Update = 24,
    Currency_Delete = 25,

    AdminInventory_Read = 26,
    AdminInventory_EditMoney = 27,
    AdminInventory_EditMoneyPremium = 37,
    AdminInventory_AddItem = 28,
    AdminInventory_RemoveItem = 29,
    AdminInventory_RemoveItemOffline = 38,

    WeaponMaterial_Update = 30,
    WeaponMaterial_Delete = 31,
    WeaponMaterial_Create = 32,

    RankPromotion_Create = 33,
    RankPromotion_Update = 34,
    RankPromotion_Delete = 35,

    CarMaterial_Update = 39,
    CarMaterial_Delete = 40,
    CarMaterial_Create = 41,
}
