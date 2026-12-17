-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/client/cl_admin_menu.lua
--[[
    Menu admin du concessionnaire (/rcd) en DHTML — même habillage que le menu joueur.

    - Remplace les globales RCD.Settings / RCD.AdminMenu / RCD.CreateVehicle / RCD.CreateGroup /
      RCD.ManagePlayers / RCD.UpdateOwnedVehicles / RCD.NPCMenu / RCD.NPCResellerMenu : les
      net.Receive d'origine (cl_admin.lua) appellent ces globales, ils restent le point d'entrée.
    - Protocole net RCD:Admin:Configuration (uInt 1..10) et RCD:Admin:Players d'origine conservé,
      serveur non touché. Les options d'un véhicule existant sont FUSIONNÉES (aucune clé perdue).
    - Fusible : RCD.UseHTMLAdmin = false (sh_gt_config.lua) => anciens menus VGUI.
    - Aperçu 3D du formulaire véhicule = DModelPanel enfant du DHTML posé sur #stagehole.
]]

RCD.HTMLAdmin = RCD.HTMLAdmin or {}
local A = RCD.HTMLAdmin

local tSounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local function Num(x, default)
    return tonumber(x) or (default or 0)
end

local function IsAdmin()
    local ply = LocalPlayer()
    return IsValid(ply) and RCD.AdminRank[ply:GetUserGroup()] == true
end

--[[ ---------- Lua -> JS ---------- ]]
local function PushJS(sFn, tbl)
    local vHTML = A.vHTML
    if not IsValid(vHTML) then return end

    local sJson = util.TableToJSON(tbl) or "{}"

    vHTML:QueueJavascript("window.__rcdabuf='';")
    for i = 1, #sJson, 4096 do
        local sPart = sJson:sub(i, i + 4095):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__rcdabuf+='" .. sPart .. "';")
    end
    vHTML:QueueJavascript("window." .. sFn .. " && " .. sFn .. "(JSON.parse(window.__rcdabuf));")
end

--[[ ---------- import / export des valeurs (Color / Angle / Vector <-> JSON) ---------- ]]
local function IsColorTable(v)
    return istable(v) and not isangle(v) and not isvector(v) and v.r ~= nil and v.g ~= nil and v.b ~= nil
end

local function ExportOptions(o)
    local out = {}
    for k, v in pairs(istable(o) and o or {}) do
        if isangle(v) then
            out[k] = { p = v.p, y = v.y, r = v.r }
        elseif isvector(v) then
            out[k] = { x = v.x, y = v.y, z = v.z }
        elseif IsColorTable(v) then
            out[k] = { r = math.Round(Num(v.r, 255)), g = math.Round(Num(v.g, 255)), b = math.Round(Num(v.b, 255)) }
        elseif k == "defaultBodygroups" and istable(v) then
            local t = {}
            for id, idx in pairs(v) do t[tostring(id)] = math.Round(Num(idx)) end
            out[k] = t
        else
            out[k] = v
        end
    end
    return out
end

local function ImportOptions(existing, draft)
    local o = table.Copy(istable(existing) and existing or {})

    for k, v in pairs(istable(draft) and draft or {}) do
        if k == "defaultColor" or k == "defaultUnderglow" then
            if istable(v) then
                o[k] = Color(math.Round(Num(v.r, 255)), math.Round(Num(v.g, 255)), math.Round(Num(v.b, 255)), 255)
            end
        elseif k == "angle" then
            if istable(v) then o[k] = Angle(Num(v.p), Num(v.y), Num(v.r)) end
        elseif k == "vector" then
            if istable(v) then o[k] = Vector(Num(v.x), Num(v.y), Num(v.z)) end
        elseif k == "defaultBodygroups" then
            local t = {}
            for id, idx in pairs(istable(v) and v or {}) do
                local n = tonumber(id)
                if n then t[n] = math.Round(Num(idx)) end
            end
            o[k] = t
        else
            o[k] = v
        end
    end

    return o
end

-- Écriture typée (même convention que cl_admin.lua : type, clé, valeur)
local function WriteOption(k, v)
    local t = type(v)
    local netType = RCD.TypeNet[t]
    if not netType then return false end

    net.WriteString(t)
    net.WriteString(tostring(k))
    net["Write" .. netType](v, (netType == "Int") and 32 or nil)
    return true
end

local function TypedList(tbl)
    local list = {}
    for k, v in pairs(istable(tbl) and tbl or {}) do
        if RCD.TypeNet[type(v)] then list[#list + 1] = { k, v } end
    end
    table.sort(list, function(a, b) return tostring(a[1]) < tostring(b[1]) end)
    return list
end

--[[ ---------- schémas (libellés via RCD.GetSentence, comme les anciens accordéons) ---------- ]]
local function L(key)
    local s = RCD.GetSentence(key)
    return (s ~= "Lang Problem") and s or key
end

local function LangList()
    local t = {}
    for k in pairs(RCD.Language or {}) do t[#t + 1] = k end
    table.sort(t)
    return t
end

local function JobsList()
    local t = {}
    for _, v in pairs(team.GetAllTeams()) do
        if v.Joinable then t[#t + 1] = v.Name end
    end
    table.sort(t)
    return t
end

local function RanksList()
    local t = {}
    for k in pairs((CAMI and CAMI.GetUsergroups()) or {}) do t[#t + 1] = tostring(k) end
    table.sort(t)
    return t
end

local function SettingsSchema()
    local jobs = JobsList()

    local function I(k, l, t, extra)
        local it = { k = k, l = L(l or k), t = t or "bool" }
        for kk, vv in pairs(extra or {}) do it[kk] = vv end
        return it
    end

    local schema = {
        { id = "generalSettings", title = L("generalSettings"), items = {
            I("activateNotification", "useCustomNotification"), I("precacheModels", "usePrecacheModels"),
            I("garageNoShop"), I("shopNoGarage"), I("searchBarActivate"), I("enterVehicle", "enterIntoVehicle"),
            I("cantReturnVehicleDestroyed"), I("lockVehicle"), I("noLoadHealth"), I("noLoadFuel"),
            I("serverName", nil, "text"), I("maxInvoice", nil, "number"),
            I("lang", "language", "select", { opts = LangList() }),
            I("unitChoose", "speedUnit", "select", { opts = { "kmh", "mph" } }),
            I("carDealerJob", "carDealerJobConfig", "select", { opts = jobs }),
            I("currency", nil, "select", { opts = { "$", "€" } }),
            I("adminCommand", nil, "text"),
            I("maxPlayerVehicles", "maxVehicle", "maxvehicles", { ranks = RanksList() }),
            I("testTime", nil, "number"), I("distToReturn", "distanceToReturn", "number"),
            I("generalPourcentSell", "pourcentSell", "number"), I("underglowKey", nil, "key"),
        } },
        { id = "insuranceSettings", title = L("insuranceSettings"), items = {
            I("insuranceModuleActivated"), I("removeVehicleInsurance"), I("removeVehicleEverytime"), I("removeVehicleStolen"),
            I("distanceToSell", nil, "number"), I("timeWithInsurance", nil, "number"), I("timeWithoutInsurance", nil, "number"),
            I("timeToStoleNewVehicle", nil, "number"), I("insurancePourcentPrice", nil, "number"), I("resellPourcentPrice", nil, "number"),
            I("maxInsurancePrice", nil, "number"), I("maxResellPrice", nil, "number"),
        } },
        { id = "beltConfig", title = L("beltConfig"), items = {
            I("beltActivate", "activateBelt"), I("beltWarningSound", "warningSound"), I("beltKey", nil, "key"),
        } },
        { id = "engineModule", title = L("engineConfig"), items = {
            I("engineActivate", "activateEngine"), I("engineKey", nil, "key"), I("engineTime", "timeToLunchVehicle", "number"),
        } },
        { id = "nitroConfig", title = L("nitroConfig"), items = {
            I("nitroKey", nil, "key"), I("nitroSpeed", nil, "number"), I("minSpeedNitro", nil, "number"),
            I("nitroDuration", nil, "number"), I("nitroCooldowns", nil, "number"),
        } },
        { id = "speedometerModule", title = L("speedometerConfig"), items = {
            I("speedometerActivate", "activateSpeedometer"), I("speedometerSize", nil, "number"),
            I("speedometerPosX", "posX", "number"), I("speedometerPosY", "posY", "number"),
            I("speedometerCount", "count", "number"), I("speedometerSpace", "space", "number"),
            I("activateSimfphysSpeedometer"),
        } },
        { id = "driveModule", title = L("driveConfig"), items = {
            I("cantExitModule", "cantLeaveVehicleInMotion"), I("smallAccidentActivate", "activateSmallAccident"),
            I("ejectActivate", "activateEjectionAccident"), I("exitKMH", "lowerSpeedToExit", "number"),
            I("smallAccidentMinDamage", "minDamageSmallAccident", "number"), I("ejectMinDamage", "minDamageEjectionAccident", "number"),
        } },
    }

    local compat = {}
    if WCD then compat[#compat + 1] = { cmd = "rcd_transfert_wcd", l = L("wcdTransfert") } end
    if VC then compat[#compat + 1] = { cmd = "rcd_transfert_vcmod", l = L("vcmodTransfert") } end
    if AdvCarDealer then compat[#compat + 1] = { cmd = "rcd_transfert_advanced", l = L("advancedTransfert") } end
    if ModernCarDealer then compat[#compat + 1] = { cmd = "rcd_transfert_modern", l = L("modernTransfert") } end
    if #compat > 0 then
        table.insert(schema, 1, { id = "compatibilities", title = L("compatibilities"), buttons = compat })
    end

    return schema
end

-- Schéma du formulaire véhicule (mêmes clés / défauts que les widgets d'origine)
local function VehicleSchema()
    local function I(k, l, t, def, extra)
        local it = { k = k, l = L(l or k), t = t or "bool", def = def }
        for kk, vv in pairs(extra or {}) do it[kk] = vv end
        return it
    end
    local function C(list)
        local t = {}
        for _, c in ipairs(list or {}) do t[#t + 1] = istable(c) and { c[1], c[2] } or { c, c } end
        return t
    end

    return {
        { id = "vehicleSettings", title = L("generalSettings"), items = {
            I("skin", "defaultSkin", "skin", 0), I("defaultNitro", nil, "nitro", 0),
            I("defaultColor", nil, "color", { r = 248, g = 247, b = 252 }), I("defaultUnderglow", nil, "color", { r = 248, g = 247, b = 252 }),
            I("defaultBodygroups", nil, "bodygroups", {}),
            I("cantResellVehicle", nil, "bool", false), I("canChangeBodygroup", "canModifyBodygroup", "bool", true),
            I("canChangeSkin", "canModifySkin", "bool", true), I("canChangeColor", "canModifyColor", "bool", true),
            I("canChangeUngerglow", "canModifyUngerglow", "bool", true), I("canTestVehicle", nil, "bool", true),
            I("canBuyNitro", nil, "bool", false), I("cantBuyVehicle", "cantBuy", "bool", false),
            I("cantSell", "cantSellSetting", "bool", false), I("isBoat", "boatSettingText", "bool", false),
            I("disableBeltVehicle", nil, "bool", false), I("disableEngineVehicle", nil, "bool", false), I("disableLockVehicle", nil, "bool", false),
        } },
        { id = "priceSettings", title = L("priceSettings"), items = {
            I("coinsEnabled", nil, "bool", false), I("coinsPrice", nil, "number", 0),
            I("pourcentInsuranceVehicle", nil, "number", 0), I("priceBodygroup", "priceToChangeBodygroups", "number", 500),
            I("priceSkin", "priceToChangeSkins", "number", 1000), I("priceColor", "priceToChangeColors", "number", 500),
            I("priceUnderglow", "priceToChangeUnderglow", "number", 2000), I("priceNitro", "priceToBuyNitro", "number", 2000),
        } },
        { id = "cardealerVehicles", title = L("cardealerJobSettings"), items = {
            I("canSellWithJob", nil, "bool", false), I("cardealerJobDiscount", nil, "number", 80), I("rentPrice", nil, "number", 10000),
            I("minCommissionPrice", nil, "number", 0), I("maxCommissionPrice", nil, "number", 1000),
        } },
        { id = "vehicleIdentity", title = L("vehicleIdentity"), items = {
            I("brand", "gt_brand", "text", ""), I("country", "gt_country", "select", "", { opts = C(RCD.GTCountries) }),
            I("year", "gt_year", "text", ""), I("category", "gt_category", "select", "", { opts = C(RCD.GTCategories) }),
            I("drivetrain", "gt_drivetrain", "select", "", { opts = C(RCD.GTDrivetrains) }),
            I("aspiration", "gt_aspiration", "select", "", { opts = C(RCD.GTAspirations) }),
            I("image1", "gt_image1", "text", ""), I("image2", "gt_image2", "text", ""), I("image3", "gt_image3", "text", ""),
        } },
    }
end

--[[ ---------- données ---------- ]]
local function ExportGroups()
    local out = {}
    for id, g in pairs(RCD.GetAllVehicleGroups() or {}) do
        local ranks, jobs = {}, {}
        for k in pairs(g["rankAccess"] or {}) do ranks[#ranks + 1] = tostring(k) end
        for k in pairs(g["jobAccess"] or {}) do jobs[#jobs + 1] = tostring(k) end
        table.sort(ranks) table.sort(jobs)
        out[#out + 1] = { id = tonumber(g.id) or tonumber(id), name = tostring(g.name or ""), ranks = ranks, jobs = jobs }
    end
    table.sort(out, function(a, b) return (a.id or 0) < (b.id or 0) end)
    return out
end

local function ExportVehicles()
    local out = {}
    for id, v in pairs(RCD.GetVehicles() or {}) do
        if istable(v) then
            out[#out + 1] = {
                id = tonumber(v.id) or tonumber(id), name = tostring(v.name or ""), class = tostring(v.class or ""),
                groupId = tonumber(v.groupId) or 0, price = Num(v.price), options = ExportOptions(v.options),
            }
        end
    end
    table.sort(out, function(a, b) return (a.id or 0) < (b.id or 0) end)
    return out
end

local function ExportPlayers()
    local out = {}
    for _, p in ipairs(player.GetAll()) do
        if not p:IsBot() then out[#out + 1] = { sid = p:SteamID64(), name = p:Nick(), group = p:GetUserGroup() } end
    end
    table.sort(out, function(a, b) return a.name:lower() < b.name:lower() end)
    return out
end

local function ExportSettings()
    local settings, keyNames = {}, {}
    for k, v in pairs(RCD.DefaultSettings or {}) do
        if isangle(v) or isvector(v) then
            settings[k] = tostring(v)
        else
            settings[k] = v
        end
        if k:find("Key$") and isnumber(v) then
            keyNames[k] = ("KEY_" .. (input.GetKeyName(v) or "?")):upper()
        end
    end
    return settings, keyNames
end

local function ExportClasses()
    RCD.VehiclesList = RCD.VehiclesList or RCD.GetAllVehicles() or {}
    local out = {}
    for class, v in pairs(RCD.VehiclesList) do
        out[#out + 1] = { c = tostring(class), n = tostring(istable(v) and v.Name or class), m = tostring(istable(v) and v.Model or "") }
    end
    table.sort(out, function(a, b) return a.n:lower() < b.n:lower() end)
    return out
end

function A.BuildData(view, extra)
    local settings, keyNames = ExportSettings()
    return {
        view = view,
        extra = extra or {},
        vehicles = ExportVehicles(),
        groups = ExportGroups(),
        players = ExportPlayers(),
        settings = settings,
        keyNames = keyNames,
    }
end

function A.BuildPayload(view, extra)
    local d = A.BuildData(view, extra)
    local ply = LocalPlayer()

    d.classes = ExportClasses()
    d.ranks = RanksList()
    d.jobs = JobsList()
    d.schema = SettingsSchema()
    d.vehicleSchema = VehicleSchema()
    d.currency = RCD.GetSetting("currency", "string")
    d.player = { name = ply:Nick(), group = ply:GetUserGroup() }
    d.logo = (SF4 and SF4.Config and tostring(SF4.Config.LogoImgur or "")) or ""
    d.labels = {
        groups = L("groups"), vehicles = L("vehicles"), createGroup = L("createGroup"), createVehicle = L("createVehicle"),
        rankAccess = L("rankAccess"), jobAccess = L("jobAccess"), enterGroupName = L("enterGroupName"),
        chooseVehicleClass = L("chooseVehicleClass"), chooseVehicleGroup = L("chooseVehicleGroup"),
        enterVehicleName = L("enterVehicleName"), enterVehiclePrice = L("enterVehiclePrice"), vehicleView = L("vehicleView"),
        configureAddon = L("configureAddon"), validateSaveSettings = L("validateSaveSettings"),
        adminMenuPlayer = L("adminMenuPlayer"), connectedPlayers = L("connectedPlayers"), searchDisconnected = L("searchDisconnected"),
        searchSteamId2 = L("searchSteamId2"), searchPlayer = L("searchPlayer"), refreshList = L("refreshList"),
        allVehicles = L("allVehicles"), savePlayerInfo = L("savePlayerInfo"),
        dealerConfiguration = L("dealerConfiguration"), resellerConfigTitle = L("resellerConfigTitle"), enterDealerName = L("enterDealerName"),
        disableGarage = L("disableGarage"), disableShop = L("disableShop"), groupsConfig = L("groupsConfig"),
        newPlateforms = L("newPlateforms"), deletePlateforms = L("deletePlateforms"), deleteNPC = L("deleteNPC"),
        saveInformations = L("saveInformations"), skin = L("skin"), none = L("none"), nitro = L("nitro"),
        import = L("import"), cancel = L("cancel"),
    }

    return d
end

--[[ ---------- aperçu 3D du formulaire véhicule ---------- ]]
local function RemoveWheels(ent)
    if not IsValid(ent) then return end
    for _, w in ipairs(ent["wheels"] or {}) do
        if IsValid(w) then w:Remove() end
    end
    ent["wheels"] = nil
end

function A.EnsureStage()
    if IsValid(A.vStage) then return A.vStage end
    if not IsValid(A.vHTML) then return end

    local p = vgui.Create("DModelPanel", A.vHTML)
    p:SetFOV(40)
    p:SetVisible(false)

    function p:LayoutEntity() end

    function p:FitCamera()
        local ent = self.Entity
        if not IsValid(ent) then return end

        local mn, mx = ent:GetRenderBounds()
        local scale = ent:GetModelScale() or 1
        local center = ent:LocalToWorld((mn + mx) * 0.5)
        local size = (mx - mn) * scale
        local radius = math.max(size:Length() * 0.5, 10)

        local dist = radius / math.tan(math.rad(self:GetFOV() * 0.5)) * 1.12
        self:SetCamPos(center + Angle(-14, 35, 0):Forward() * dist)
        self:SetLookAt(center - Vector(0, 0, size.z * 0.08))
    end

    function p:DrawModel()
        local ent = self.Entity
        if not IsValid(ent) then return end

        local c = self.rcdColor
        if c then render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255) end
        ent:DrawModel()
        render.SetColorModulation(1, 1, 1)

        for _, w in ipairs(ent["wheels"] or {}) do
            if IsValid(w) then w:DrawModel() end
        end
    end

    function p:Think()
        local ent = self.Entity
        if not IsValid(ent) then return end

        if self:IsHovered() and input.IsMouseDown(MOUSE_LEFT) then
            local x = gui.MouseX()
            if self.rcdDragX then
                local ang = ent:GetAngles()
                ent:SetAngles(Angle(ang.p, ang.y + (x - self.rcdDragX) * 0.4, ang.r))
                self:FitCamera()
            end
            self.rcdDragX = x
        else
            self.rcdDragX = nil
        end
    end

    function p:OnRemove()
        RemoveWheels(self.Entity)
    end

    A.vStage = p
    return p
end

function A.SetStage(rect)
    if not istable(rect) then
        if IsValid(A.vStage) then A.vStage:SetVisible(false) end
        return
    end

    local p = A.EnsureStage()
    if not IsValid(p) then return end

    p:SetPos(math.Round(Num(rect.x)), math.Round(Num(rect.y)))
    p:SetSize(math.max(1, math.Round(Num(rect.w))), math.max(1, math.Round(Num(rect.h))))
    p:SetVisible(true)
    if IsValid(p.Entity) then p:FitCamera() end
end

function A.PushModelInfo(p)
    if not IsValid(p) or not IsValid(p.Entity) then return end
    local ent = p.Entity

    local bgs = {}
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        if bg.num > 1 and bg.name ~= "" then
            local subs = {}
            for i, name in ipairs(bg.submodels or {}) do subs[#subs + 1] = tostring(name) end
            bgs[#bgs + 1] = { id = bg.id, name = bg.name, num = bg.num, subs = subs }
        end
    end

    PushJS("RCD_AdminModelInfo", { class = p.rcdClass, skins = ent:SkinCount() or 1, bodygroups = bgs })
end

-- draft = { class, angle{p,y,r}, scale, color{r,g,b}, skin, bodygroups{id:idx} }
function A.Preview(draft)
    draft = istable(draft) and draft or {}
    local p = A.EnsureStage()
    if not IsValid(p) then return end

    local class = tostring(draft.class or "")
    RCD.VehiclesList = RCD.VehiclesList or RCD.GetAllVehicles() or {}
    local info = RCD.VehiclesList[class]

    if p.rcdClass ~= class or not IsValid(p.Entity) then
        RemoveWheels(p.Entity)
        p.rcdClass = class

        local model = istable(info) and tostring(info.Model or "") or ""
        if model == "" then
            p:SetModel("models/error.mdl")
            return
        end

        util.PrecacheModel(model)
        p:SetModel(model)
        if not IsValid(p.Entity) then return end

        if RCD.GetVehicleAddon(class) == "simfphys" then
            RCD.GenerateWheels(p.Entity, class)
        end

        A.PushModelInfo(p)
    end

    local ent = p.Entity
    if not IsValid(ent) then return end

    local scale = Num(draft.scale, 1)
    ent:SetModelScale(scale > 0 and scale or 1)

    local a = istable(draft.angle) and draft.angle or {}
    ent:SetAngles(Angle(Num(a.p), Num(a.y), Num(a.r)))

    p.rcdColor = istable(draft.color) and Color(Num(draft.color.r, 255), Num(draft.color.g, 255), Num(draft.color.b, 255)) or nil
    ent:SetSkin(math.Clamp(math.Round(Num(draft.skin)), 0, 255))

    for _, bg in ipairs(ent:GetBodyGroups() or {}) do ent:SetBodygroup(bg.id, 0) end
    for id, idx in pairs(istable(draft.bodygroups) and draft.bodygroups or {}) do
        local n = tonumber(id)
        if n then ent:SetBodygroup(n, math.Round(Num(idx))) end
    end

    p:FitCamera()
end

--[[ ---------- capture de touche (les DBinder d'origine) ---------- ]]
function A.CaptureKey(settingKey)
    A.capturing = tostring(settingKey or "")
    A.captureStart = CurTime()

    hook.Add("Think", "RCD:HTMLAdmin:KeyCapture", function()
        if not A.capturing or not IsValid(A.vFrame) then
            hook.Remove("Think", "RCD:HTMLAdmin:KeyCapture")
            return
        end
        if CurTime() - A.captureStart < 0.3 then return end

        for code = KEY_FIRST, KEY_LAST do
            if input.IsKeyDown(code) then
                local k = A.capturing
                A.capturing = nil
                hook.Remove("Think", "RCD:HTMLAdmin:KeyCapture")

                if code == KEY_ESCAPE then
                    PushJS("RCD_AdminKey", { key = k, cancel = true })
                else
                    PushJS("RCD_AdminKey", { key = k, code = code, name = ("KEY_" .. (input.GetKeyName(code) or "?")):upper() })
                end
                return
            end
        end
    end)
end

--[[ ---------- envois réseau (formats identiques à cl_admin.lua) ---------- ]]
local function Send(fn)
    net.Start("RCD:Admin:Configuration")
    fn()
    net.SendToServer()
end

function A.SaveVehicle(d)
    if not istable(d) then return end
    local id = tonumber(d.id)
    local existing = id and (RCD.GetVehicles() or {})[id] or nil
    local options = ImportOptions(existing and existing.options, d.options)
    local list = TypedList(options)

    Send(function()
        net.WriteUInt(3, 4)
        net.WriteString(tostring(d.name or ""))
        net.WriteString(tostring(math.max(0, math.floor(Num(d.price)))))
        net.WriteString(tostring(d.class or ""))
        net.WriteUInt(math.max(0, math.floor(Num(d.groupId))), 32)
        net.WriteUInt(#list, 12)
        for _, e in ipairs(list) do WriteOption(e[1], e[2]) end
        net.WriteBool(id ~= nil)
        net.WriteUInt(id or 0, 32)
    end)
end

function A.SaveGroup(d)
    if not istable(d) then return end
    local id = tonumber(d.id)
    local ranks, jobs = istable(d.ranks) and d.ranks or {}, istable(d.jobs) and d.jobs or {}

    Send(function()
        net.WriteUInt(1, 4)
        net.WriteBool(id ~= nil)
        net.WriteUInt(id or 0, 32)
        net.WriteString(tostring(d.name or ""))
        net.WriteUInt(math.min(#ranks, 255), 8)
        for i = 1, math.min(#ranks, 255) do net.WriteString(tostring(ranks[i])) end
        net.WriteUInt(math.min(#jobs, 255), 8)
        for i = 1, math.min(#jobs, 255) do net.WriteString(tostring(jobs[i])) end
    end)
end

function A.SaveSettings(changes)
    if not istable(changes) then return end

    -- typage : bool -> Bool, nombre -> Float, texte -> String, table -> Table
    local typed = {}
    for k, v in pairs(changes) do
        if k == "maxPlayerVehicles" and istable(v) then
            local t = {}
            for rank, n in pairs(v) do t[tostring(rank)] = math.max(0, math.floor(Num(n, 1))) end
            typed[k] = t
        elseif isbool(v) or isnumber(v) or isstring(v) or istable(v) then
            typed[k] = v
        end
    end
    local list = TypedList(typed)

    Send(function()
        net.WriteUInt(10, 4)
        net.WriteUInt(#list, 12)
        for _, e in ipairs(list) do WriteOption(e[1], e[2]) end
    end)
end

function A.NPCSave(d)
    if not istable(d) then return end
    local npcId = math.floor(Num(d.id))
    local class = (d.class == "rcd_reseller") and "rcd_reseller" or "rcd_cardealer"

    Send(function()
        net.WriteUInt(5, 4)
        net.WriteUInt(npcId, 32)
        net.WriteString(tostring(d.name or ""))
        net.WriteString(tostring(d.model or ""))
        net.WriteString(class)
        if class == "rcd_cardealer" then
            local plats = A.npcPlateforms or {}
            net.WriteUInt(#plats, 12)
            for _, pl in ipairs(plats) do
                net.WriteVector(pl.pos)
                net.WriteAngle(pl.ang)
            end
            local groups = istable(d.groups) and d.groups or {}
            local list = {}
            for gid, on in pairs(groups) do
                local n = tonumber(gid)
                if n then list[#list + 1] = { n, on == true } end
            end
            net.WriteUInt(#list, 12)
            for _, e in ipairs(list) do
                net.WriteUInt(e[1], 32)
                net.WriteBool(e[2])
            end
            net.WriteBool(d.disableGarage == true)
            net.WriteBool(d.disableShop == true)
        end
    end)
end

--[[ ---------- fenêtre ---------- ]]
function A.Close()
    local vFrame = A.vFrame
    if not IsValid(vFrame) or vFrame.bClosing then return end
    vFrame.bClosing = true

    if IsValid(A.vStage) then A.vStage:SetVisible(false) end
    if IsValid(A.vHTML) then A.vHTML:QueueJavascript("window.RCD_Close && RCD_Close();") end

    timer.Simple(0.2, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)
end

function A.PushData(view, extra)
    if not IsValid(A.vHTML) then return end
    PushJS("RCD_AdminData", A.BuildData(view, extra))
end

function A.Open(view, extra)
    if not IsAdmin() then return end

    if IsValid(A.vFrame) and not A.vFrame.bClosing then
        A.PushData(view, extra)
        return
    end
    if IsValid(A.vFrame) then A.vFrame:Remove() end

    A.HookNet()

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then A.Close() end
    end
    function vFrame:OnRemove()
        if IsValid(A.vStage) then A.vStage:Remove() end
        A.vStage, A.vFrame, A.vHTML, A.capturing = nil, nil, nil, nil
        hook.Remove("Think", "RCD:HTMLAdmin:KeyCapture")
    end
    A.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML
    A.vHTML = vHTML

    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)
    vHTML:AddFunction("gmod", "Close", function() A.Close() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tSounds[sKey] then surface.PlaySound(tSounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "SaveVehicle", function(sJson)
        A.SaveVehicle(util.JSONToTable(tostring(sJson or "")))
    end)
    vHTML:AddFunction("gmod", "DeleteVehicle", function(id)
        id = tonumber(id)
        if not id then return end
        Send(function()
            net.WriteUInt(4, 4)
            net.WriteUInt(id, 32)
        end)
    end)
    vHTML:AddFunction("gmod", "SaveGroup", function(sJson)
        A.SaveGroup(util.JSONToTable(tostring(sJson or "")))
    end)
    vHTML:AddFunction("gmod", "DeleteGroup", function(id)
        id = tonumber(id)
        if not id then return end
        Send(function()
            net.WriteUInt(2, 4)
            net.WriteUInt(id, 32)
        end)
    end)
    vHTML:AddFunction("gmod", "SaveSettings", function(sJson)
        A.SaveSettings(util.JSONToTable(tostring(sJson or "")))
    end)
    vHTML:AddFunction("gmod", "CaptureKey", function(sKey)
        A.CaptureKey(sKey)
    end)
    vHTML:AddFunction("gmod", "RunCommand", function(sCmd)
        sCmd = tostring(sCmd or "")
        if sCmd:find("^rcd_transfert_[a-z]+$") then RunConsoleCommand(sCmd) end
    end)
    vHTML:AddFunction("gmod", "RefreshPlayers", function()
        A.PushData()
    end)
    vHTML:AddFunction("gmod", "SearchPlayer", function(sId)
        sId = string.Trim(tostring(sId or ""))
        if sId == "" then return end
        net.Start("RCD:Admin:Players")
            net.WriteUInt(1, 4)
            net.WriteString(sId)
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "SavePlayerVehicles", function(sId, sJson)
        local changes = util.JSONToTable(tostring(sJson or "")) or {}
        local list = {}
        for id, add in pairs(changes) do
            local n = tonumber(id)
            if n then list[#list + 1] = { n, add == true } end
        end
        net.Start("RCD:Admin:Players")
            net.WriteUInt(2, 4)
            net.WriteString(tostring(sId or ""))
            net.WriteUInt(#list, 12)
            for _, e in ipairs(list) do
                net.WriteUInt(e[1], 32)
                net.WriteBool(e[2])
            end
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "NPCSave", function(sJson)
        A.NPCSave(util.JSONToTable(tostring(sJson or "")))
        A.Close()
    end)
    vHTML:AddFunction("gmod", "NPCDelete", function(id, sClass)
        id = tonumber(id)
        if not id then return end
        Send(function()
            net.WriteUInt(6, 4)
            net.WriteUInt(id, 32)
            net.WriteString((sClass == "rcd_reseller") and "rcd_reseller" or "rcd_cardealer")
        end)
        A.Close()
    end)
    vHTML:AddFunction("gmod", "NPCNewPlateform", function(id)
        id = tonumber(id)
        if not id then return end
        Send(function()
            net.WriteUInt(7, 4)
            net.WriteUInt(id, 32)
        end)
        A.Close()
    end)
    vHTML:AddFunction("gmod", "NPCClearPlateforms", function(id)
        id = tonumber(id)
        if not id then return end
        Send(function()
            net.WriteUInt(9, 4)
            net.WriteUInt(id, 32)
            net.WriteString("rcd_cardealer")
        end)
        A.npcPlateforms = {}
        A.Close()
    end)
    vHTML:AddFunction("gmod", "Preview", function(sJson)
        A.Preview(util.JSONToTable(tostring(sJson or "")))
    end)
    vHTML:AddFunction("gmod", "SetStage", function(sJson)
        local rect = (isstring(sJson) and sJson ~= "") and util.JSONToTable(sJson) or nil
        A.SetStage(rect)
    end)

    local sJson = util.TableToJSON(A.BuildPayload(view, extra)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = RCD.AdminHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()
end

--[[ ---------- branchements ---------- ]]
local function WrapReceiver(sName, tKey)
    local cur = net.Receivers and net.Receivers[sName]
    if not cur or cur == A[tKey] then return end

    local orig = cur
    A[tKey] = function(len, ply)
        orig(len, ply)
        if IsValid(A.vFrame) and not A.vFrame.bClosing then A.PushData() end
    end
    net.Receive(sName, A[tKey])
end

function A.HookNet()
    WrapReceiver("rcd:admin:configuration", "WrapConfig")
    WrapReceiver("rcd:admin:players", "WrapPlayers")
end
A.HookNet()

local function ExportNPC(npcId, info, class)
    info = istable(info) and info or {}
    local groups = {}
    for gid, on in pairs(info["groups"] or {}) do groups[tostring(gid)] = on == true end

    A.npcPlateforms = istable(info["plateforms"]) and info["plateforms"] or {}

    return {
        id = tonumber(npcId) or 0, class = class,
        name = tostring(info["name"] or ""), model = tostring(info["model"] or ""),
        disableShop = info["disableShop"] == true, disableGarage = info["disableGarage"] == true,
        groups = groups, plateforms = #A.npcPlateforms,
    }
end

A.Orig = A.Orig or {}
for _, name in ipairs({ "Settings", "AdminMenu", "CreateVehicle", "CreateGroup", "ManagePlayers", "UpdateOwnedVehicles", "NPCMenu", "NPCResellerMenu" }) do
    A.Orig[name] = A.Orig[name] or RCD[name]
end

local function Enabled()
    -- Client 32 bits : menus VGUI d'origine (le DHTML épuise la mémoire)
    if SunsetUI and SunsetUI.UseLua() then return false end
    return RCD.UseHTMLAdmin == true
end

function RCD.Settings()
    if not Enabled() then return A.Orig.Settings() end
    A.Open("settings")
end

function RCD.AdminMenu()
    if not Enabled() then return A.Orig.AdminMenu() end
    A.Open("vehicles")
end

function RCD.CreateVehicle(editVehicle)
    if not Enabled() then return A.Orig.CreateVehicle(editVehicle) end
    A.Open("vehicle", { id = istable(editVehicle) and tonumber(editVehicle.id) or nil })
end

function RCD.CreateGroup(editTable)
    if not Enabled() then return A.Orig.CreateGroup(editTable) end
    A.Open("group", { id = istable(editTable) and tonumber(editTable.id) or nil })
end

function RCD.ManagePlayers()
    if not Enabled() then return A.Orig.ManagePlayers() end
    A.Open("players")
end

function RCD.UpdateOwnedVehicles(steamId, vehiclesOwned)
    if not Enabled() then return A.Orig.UpdateOwnedVehicles(steamId, vehiclesOwned) end

    local owned = {}
    for id in pairs(istable(vehiclesOwned) and vehiclesOwned or {}) do owned[#owned + 1] = tonumber(id) end
    table.sort(owned)

    local target = player.GetBySteamID64(tostring(steamId))
    A.Open("player", { player = { sid = tostring(steamId), name = IsValid(target) and target:Nick() or nil, owned = owned } })
end

function RCD.NPCMenu(npcId, infoTable)
    if not Enabled() then return A.Orig.NPCMenu(npcId, infoTable) end
    A.Open("npc", { npc = ExportNPC(npcId, infoTable, "rcd_cardealer") })
end

function RCD.NPCResellerMenu(npcId, infoTable)
    if not Enabled() then return A.Orig.NPCResellerMenu(npcId, infoTable) end
    A.Open("npc", { npc = ExportNPC(npcId, infoTable, "rcd_reseller") })
end

