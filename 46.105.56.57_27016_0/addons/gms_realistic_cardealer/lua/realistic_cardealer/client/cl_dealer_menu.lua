-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/client/cl_dealer_menu.lua
--[[
    Menu joueur du concessionnaire en DHTML (façon Gran Turismo 7).

    - Remplace RCD.MainMenu (seul point d'entrée : net RCD:Main:Client uInt 2, cl_dealer.lua).
    - Protocole net d'origine conservé (uInt 1 achat, 2 sortir, 3 essai, 4 ranger, 5 customisation,
      6 tout ranger, 7 assurance + RCD:BuyWithCoins). Serveur non touché.
    - Fusible : RCD.UseHTMLMenu = false (sh_gt_config.lua) => ancien menu VGUI d'origine.
    - Photos = <img> (options image1/2/3 saisies en admin). Un seul modèle 3D : l'atelier,
      DModelPanel enfant du DHTML, positionné par le JS (gmod.SetStage).
    - Le panel racine est assigné à la globale RCDMainFrame : les handlers d'origine
      (spawn/essai = uInt 5/7) le ferment comme avant, et cl_notify laisse ce menu dessiner
      ses propres notifications (RCD.DrawNotification dans PaintOver).
]]

RCD.HTMLMenu = RCD.HTMLMenu or {}
local M = RCD.HTMLMenu

local tSounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local function Num(x, default)
    return tonumber(x) or (default or 0)
end

-- Helpers partagés (sh_gt_config.lua) : valeurs tolérantes + prix Suncoins (exclusif ou converti)
local Truthy, NumLoose = RCD.GTTruthy, RCD.GTNumLoose

local function CleanURL(s)
    s = tostring(s or "")
    if not s:find("^https?://") then return "" end
    local out = s:gsub("[%s\"'<>]", "")
    return out
end

local function VehiclesTable()
    return RCD.ClientTable["vehiclesTable"] or {}
end

local function BoughtTable()
    RCD.ClientTable["vehiclesBought"] = RCD.ClientTable["vehiclesBought"] or {}
    return RCD.ClientTable["vehiclesBought"]
end

--[[ ---------- stats (même logique que l'ancien ReloadInformations, avec cache par classe) ---------- ]]
M.StatsCache = M.StatsCache or {}

local function ResolveVehiclePath(class)
    local vehcPath = (RCD.VehiclesList or {})[class] or {}

    if istable(vehcPath["KeyValues"]) and isstring(vehcPath["KeyValues"]["vehiclescript"]) and file.Exists(vehcPath["KeyValues"]["vehiclescript"], "GAME") then
        local keyValues = file.Read(vehcPath["KeyValues"]["vehiclescript"], "GAME") or ""

        local realExplode = {}
        for _, line in ipairs(string.Explode("\n", keyValues) or {}) do
            local str = line:Trim()
            if str:StartWith('"') or str:StartWith("{") or str:StartWith("}") then
                realExplode[#realExplode + 1] = line:TrimRight()
            end
        end

        vehcPath = util.KeyValuesToTable(table.concat(realExplode, "\n")) or vehcPath
    end

    return vehcPath
end

local function GetStats(v)
    local class = v.class
    if M.StatsCache[class] then return M.StatsCache[class] end

    local addon = (v.options or {})["addon"] or "default"
    local vehcPath = ResolveVehiclePath(class)
    local toKmh = RCD.GetSetting("unitChoose", "string") ~= "mph"

    local out = {}
    for _, s in ipairs(RCD.SettingsSlider[addon] or {}) do
        local ok, val = pcall(s.func, vehcPath)
        local value, max = Num(ok and val or 0), s.max or 100

        -- "maxspeed" des scripts de véhicule Source est en mph
        if s.name == "maxSpeed" and toKmh then
            value, max = value * 1.609344, max * 1.609344
        end

        out[#out + 1] = {
            key = s.name,
            label = RCD.GetSentence(s.name),
            value = math.Round(value),
            max = math.Round(max),
        }
    end

    M.StatsCache[class] = out
    return out
end

--[[ ---------- accès (rang / métier) ---------- ]]
local function AccessInfo(id, v)
    local ply = LocalPlayer()
    if ply:RCDCanAccessVehicle(id) == true then return true, "" end

    local group = RCD.GetVehicleGroupInfo(v.groupId) or {}
    local rankAccess, jobAccess = group["rankAccess"] or {}, group["jobAccess"] or {}

    local parts = {}
    if not rankAccess["*"] and not rankAccess[ply:GetUserGroup()] then
        local t = {}
        for k in pairs(rankAccess) do t[#t + 1] = tostring(k) end
        table.sort(t)
        parts[#parts + 1] = "Rang : " .. (#t > 0 and table.concat(t, ", ") or "?")
    end
    if not jobAccess["*"] and not jobAccess[team.GetName(ply:Team())] then
        local t = {}
        for k in pairs(jobAccess) do t[#t + 1] = tostring(k) end
        table.sort(t)
        parts[#parts + 1] = "Métier : " .. (#t > 0 and table.concat(t, ", ") or "?")
    end

    return false, (#parts > 0 and table.concat(parts, " · ") or "Accès restreint")
end

--[[ ---------- assurance (même calcul que l'ancien reloadInsuranceButton) ---------- ]]
local function InsurancePrice(v)
    local o = v.options or {}

    local pct = RCD.GetSetting("insurancePourcentPrice", "number")
    if Num(o["pourcentInsuranceVehicle"]) ~= 0 then
        pct = Num(o["pourcentInsuranceVehicle"])
    end

    local price = Num(v.price) * pct / 100
    return math.Clamp(price, 0, RCD.GetSetting("maxInsurancePrice", "number"))
end

local function GetCoins()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply.GetSunCoins then return nil end

    local ok, val = pcall(ply.GetSunCoins, ply)
    if not ok then return nil end

    return tonumber(val)
end

--[[ ---------- customisation -> JSON ---------- ]]
local function ColorOut(c)
    if not istable(c) then return nil end
    return { r = math.Round(Num(c.r, 255)), g = math.Round(Num(c.g, 255)), b = math.Round(Num(c.b, 255)) }
end

local function CustomOut(c)
    c = istable(c) and c or {}

    local bg = {}
    for k, v in pairs(c["vehicleBodygroups"] or {}) do
        bg[tostring(k)] = math.Round(Num(v))
    end

    return {
        color = ColorOut(c["vehicleColor"]),
        neon = ColorOut(c["vehicleUnderglow"]),
        skin = math.Round(Num(c["vehicleSkin"])),
        nitro = math.Round(Num(c["vehicleNitro"])),
        bodygroups = bg,
    }
end

--[[ ---------- payload ---------- ]]
local function BuildVehicle(id, v)
    local o = v.options or {}
    local access, reason = AccessInfo(id, v)
    local coinsPrice, exclusive = RCD.GTCoinsPrice(v)
    local coins = (coinsPrice and exclusive) and coinsPrice or nil
    local coinsAlt = (coinsPrice and not exclusive) and coinsPrice or nil

    return {
        id = id,
        name = tostring(v.name or ""),
        class = tostring(v.class or ""),
        groupId = v.groupId,
        price = Num(v.price),
        coins = coins,
        coinsAlt = coinsAlt,
        access = access,
        accessReason = reason,
        cantBuy = o["cantBuyVehicle"] == true,
        canTest = o["canTestVehicle"] == true,
        insurance = InsurancePrice(v),
        brand = tostring(o["brand"] or ""),
        country = tostring(o["country"] or ""),
        year = tostring(o["year"] or ""),
        category = tostring(o["category"] or ""),
        drivetrain = tostring(o["drivetrain"] or ""),
        aspiration = tostring(o["aspiration"] or ""),
        images = { CleanURL(o["image1"]), CleanURL(o["image2"]), CleanURL(o["image3"]) },
        stats = GetStats(v),
        custom = {
            color = o["canChangeColor"] == true,
            neon = o["canChangeUngerglow"] == true,
            skin = o["canChangeSkin"] == true,
            body = o["canChangeBodygroup"] == true,
            nitro = o["canBuyNitro"] == true,
            priceColor = Num(o["priceColor"]),
            priceNeon = Num(o["priceUnderglow"]),
            priceSkin = Num(o["priceSkin"]),
            priceBody = Num(o["priceBodygroup"]),
            priceNitro = Num(o["priceNitro"]),
        },
    }
end

function M.BuildState()
    local ply = LocalPlayer()
    local vehicles = VehiclesTable()

    local owned = {}
    for id, b in pairs(BoughtTable()) do
        if vehicles[id] then
            local c = istable(b) and b["customization"] or {}
            owned[tostring(id)] = {
                insured = c["hasInsurance"] == true,
                spawned = ply:RCDIsVehicleSpawned(id) == true,
                custom = CustomOut(c),
            }
        end
    end

    return {
        money = Num(ply:RCDGetMoney()),
        coins = GetCoins(),
        spawned = table.Count(RCD.ClientTable["vehicleSpawned"] or {}),
        owned = owned,
    }
end

function M.BuildPayload(npc)
    local ply = LocalPlayer()

    local groups, vehicles = {}, {}
    for id, v in pairs(VehiclesTable()) do
        vehicles[#vehicles + 1] = BuildVehicle(id, v)
        groups[tostring(v.groupId)] = RCD.VehicleGroupGetName(v.groupId) or ("Groupe " .. tostring(v.groupId))
    end
    table.sort(vehicles, function(a, b) return a.id < b.id end)

    local maxTable = RCD.GetSetting("maxPlayerVehicles", "table") or {}
    local maxOut = tonumber(maxTable[ply:GetUserGroup()]) or 1

    local currency = RCD.GetSetting("currency", "string")
    local moneyFmt = (currency == "€") and { prefix = "", suffix = " €" } or { prefix = currency, suffix = "" }

    local unit = RCD.GetSetting("unitChoose", "string")

    return {
        logo = (SF4 and SF4.Config and tostring(SF4.Config.LogoImgur or "")) or "",
        npc = (IsValid(npc) and RCD.GetNWVariables("rcd_npc_name", npc)) or "Concessionnaire",
        money = moneyFmt,
        unit = (unit == "mph") and "mph" or "km/h",
        player = {
            name = ply:Nick(),
            job = team.GetName(ply:Team()),
            maxOut = maxOut,
        },
        flags = {
            shop = RCD.GetNWVariables("rcd_npc_disable_shop", npc) ~= true,
            garage = RCD.GetNWVariables("rcd_npc_disable_garage", npc) ~= true,
            insurance = RCD.GetSetting("insuranceModuleActivated", "boolean"),
            testTime = RCD.GetSetting("testTime", "number"),
        },
        rate = tonumber(RCD.GTCoinsRate) or 0,
        store = M.GetStoreURL() ~= nil,
        groups = groups,
        countries = RCD.GTCountries or {},
        vehicles = vehicles,
        state = M.BuildState(),
    }
end

function M.GetStoreURL()
    local url = RCD.GTCoinsStoreURL
    if not isstring(url) or url == "" then
        url = ashop and ashop.Config and ashop.Config.StoreLink or nil
    end
    if not isstring(url) or not url:find("^https?://") then return nil end
    return url
end

--[[ ---------- Lua -> JS (chunké pour la limite de QueueJavascript) ---------- ]]
local function PushJS(sFn, tbl)
    local vHTML = M.vHTML
    if not IsValid(vHTML) then return end

    local sJson = util.TableToJSON(tbl) or "{}"

    vHTML:QueueJavascript("window.__rcdbuf='';")
    for i = 1, #sJson, 4096 do
        local sPart = sJson:sub(i, i + 4095):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__rcdbuf+='" .. sPart .. "';")
    end
    vHTML:QueueJavascript("window." .. sFn .. " && " .. sFn .. "(JSON.parse(window.__rcdbuf));")
end

function M.PushState()
    if not IsValid(M.vHTML) then return end
    PushJS("RCD_State", M.BuildState())
end

--[[ ---------- atelier : modèle 3D ---------- ]]
local function RemoveWheels(ent)
    if not IsValid(ent) then return end
    for _, w in ipairs(ent["wheels"] or {}) do
        if IsValid(w) then w:Remove() end
    end
    ent["wheels"] = nil
end

local function DraftToCustom(draft)
    draft = istable(draft) and draft or {}

    local bg = {}
    for k, val in pairs(istable(draft.bodygroups) and draft.bodygroups or {}) do
        local id = tonumber(k)
        if id then bg[id] = math.Round(Num(val)) end
    end

    local color, neon
    if istable(draft.color) then
        color = Color(math.Round(Num(draft.color.r, 255)), math.Round(Num(draft.color.g, 255)), math.Round(Num(draft.color.b, 255)))
    end
    if istable(draft.neon) then
        neon = Color(math.Round(Num(draft.neon.r, 255)), math.Round(Num(draft.neon.g, 255)), math.Round(Num(draft.neon.b, 255)))
    end

    return {
        ["vehicleColor"] = color,
        ["vehicleUnderglow"] = neon,
        ["vehicleSkin"] = math.Clamp(math.Round(Num(draft.skin)), 0, 255),
        ["vehicleNitro"] = math.Clamp(math.Round(Num(draft.nitro)), 0, 3),
        ["vehicleBodygroups"] = bg,
    }
end

function M.ComputePrice(id, draft)
    local v = VehiclesTable()[id]
    if not istable(v) then return 0 end

    local old = (BoughtTable()[id] or {})["customization"] or {}
    local ok, price = pcall(RCD.GetPriceCustomization, v.options or {}, old, DraftToCustom(draft))

    return ok and Num(price) or 0
end

function M.PushAtelierInfo(p, id)
    if not IsValid(p) or not IsValid(p.Entity) then return end
    local ent = p.Entity

    local bgs = {}
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        if bg.num > 1 and bg.name ~= "" then
            bgs[#bgs + 1] = { id = bg.id, name = bg.name, num = bg.num }
        end
    end

    PushJS("RCD_AtelierInfo", { id = id, skins = ent:SkinCount() or 1, bodygroups = bgs })
end

function M.ApplyDraft(draft)
    M.lastDraft = draft

    local p = M.vStage
    if not IsValid(p) or not IsValid(p.Entity) then return end

    local ent = p.Entity
    local v = VehiclesTable()[p.rcdId]
    if not istable(v) then return end
    local o = v.options or {}

    draft = istable(draft) and draft or {}

    if istable(draft.color) then
        p.rcdColor = Color(Num(draft.color.r, 255), Num(draft.color.g, 255), Num(draft.color.b, 255))
    elseif istable(o["defaultColor"]) then
        p.rcdColor = Color(Num(o["defaultColor"].r, 255), Num(o["defaultColor"].g, 255), Num(o["defaultColor"].b, 255))
    else
        p.rcdColor = nil
    end

    ent:SetSkin(math.Clamp(math.Round(Num(draft.skin, Num(o["skin"]))), 0, 255))

    -- bodygroups : défaut du véhicule puis choix du joueur
    local defaults = istable(o["defaultBodygroups"]) and o["defaultBodygroups"] or {}
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        local def = defaults[bg.id] or defaults[tostring(bg.id)] or 0
        ent:SetBodygroup(bg.id, math.Round(Num(def)))
    end
    for k, val in pairs(istable(draft.bodygroups) and draft.bodygroups or {}) do
        local id = tonumber(k)
        if id then ent:SetBodygroup(id, math.Round(Num(val))) end
    end

    PushJS("RCD_CustomPrice", { price = M.ComputePrice(p.rcdId, draft) })
end

function M.LoadStage(p, id)
    local v = VehiclesTable()[id]
    if not istable(v) then return end
    local o = v.options or {}

    local model = ((RCD.VehiclesList or {})[v.class] or {})["Model"] or ""
    if model == "" then return end

    RemoveWheels(p.Entity)

    -- util.IsValidModel est faux tant que le modèle n'est pas précaché : ne jamais filtrer avec
    util.PrecacheModel(model)
    p:SetModel(model)
    p.rcdId = id
    p.rcdColor = nil

    local ent = p.Entity
    if not IsValid(ent) then return end

    local scale = Num(o["scale"], 1)
    ent:SetModelScale(scale > 0 and scale or 1)
    ent:SetAngles(isangle(o["angle"]) and o["angle"] or Angle(0, 0, 0))

    if o["addon"] == "simfphys" then
        RCD.GenerateWheels(ent, v.class)
    end

    p:FitCamera()
    M.ApplyDraft(M.lastDraft)
    M.PushAtelierInfo(p, id)
end

function M.EnsureStage()
    if IsValid(M.vStage) then return M.vStage end
    if not IsValid(M.vHTML) then return end

    local p = vgui.Create("DModelPanel", M.vHTML)
    p:SetFOV(40)
    p:SetVisible(false)
    p.rcdColor = nil

    function p:LayoutEntity() end

    -- Cadrage : centre des bounds, recul = demi-diagonale / tan(FOV/2) (le FOV des panels 3D
    -- GMod se comporte en horizontal, convention Source), légère plongée, vue 3/4 avant.
    function p:FitCamera()
        local ent = self.Entity
        if not IsValid(ent) then return end

        local mn, mx = ent:GetRenderBounds()
        local scale = ent:GetModelScale() or 1
        local center = ent:LocalToWorld((mn + mx) * 0.5)
        local size = (mx - mn) * scale
        local radius = math.max(size:Length() * 0.5, 10)

        local dist = radius / math.tan(math.rad(self:GetFOV() * 0.5)) * 1.12
        local lookAt = center - Vector(0, 0, size.z * 0.08)

        self:SetCamPos(center + Angle(-14, 35, 0):Forward() * dist)
        self:SetLookAt(lookAt)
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

    -- rotation à la souris (cliquer-glisser)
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

    M.vStage = p
    return p
end

function M.SetStage(rect)
    if not istable(rect) then
        if IsValid(M.vStage) then M.vStage:SetVisible(false) end
        return
    end

    local id = RCD.ClientTable["vehicleId"]
    if not isnumber(id) or not VehiclesTable()[id] then return end

    local p = M.EnsureStage()
    if not IsValid(p) then return end

    p:SetPos(math.Round(Num(rect.x)), math.Round(Num(rect.y)))
    p:SetSize(math.max(1, math.Round(Num(rect.w))), math.max(1, math.Round(Num(rect.h))))
    p:SetVisible(true)

    if p.rcdId ~= id or not IsValid(p.Entity) then
        M.LoadStage(p, id)
    else
        p:FitCamera()
    end
end

function M.SendCustom(id, draft)
    local c = DraftToCustom(draft)
    local hasColor, hasNeon = istable(c["vehicleColor"]), istable(c["vehicleUnderglow"])

    net.Start("RCD:Main:Client")
        net.WriteUInt(5, 4)
        net.WriteUInt(id, 32)
        net.WriteUInt(c["vehicleSkin"] or 0, 8)
        net.WriteUInt(c["vehicleNitro"] or 0, 2)
        net.WriteBool(hasColor)
        net.WriteColor(hasColor and c["vehicleColor"] or RCD.Colors["white"])
        net.WriteBool(hasNeon)
        net.WriteColor(hasNeon and c["vehicleUnderglow"] or RCD.Colors["white"])
        net.WriteUInt(table.Count(c["vehicleBodygroups"]), 8)
        for k, v in pairs(c["vehicleBodygroups"]) do
            net.WriteUInt(math.Clamp(k, 0, 255), 8)
            net.WriteUInt(math.Clamp(v, 0, 255), 8)
        end
    net.SendToServer()
end

--[[ ---------- ouverture / fermeture ---------- ]]
local function SendMain(uInt, id)
    net.Start("RCD:Main:Client")
        net.WriteUInt(uInt, 4)
        if id then net.WriteUInt(id, 32) end
    net.SendToServer()
end

local function ValidId(id)
    id = tonumber(id)
    if not id or not VehiclesTable()[id] then return nil end
    return id
end

function M.Close()
    local vFrame = M.vFrame
    if not IsValid(vFrame) or vFrame.bClosing then return end
    vFrame.bClosing = true

    if IsValid(M.vStage) then M.vStage:SetVisible(false) end
    if IsValid(M.vHTML) then M.vHTML:QueueJavascript("window.RCD_Close && RCD_Close();") end

    timer.Simple(0.2, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)
end

function M.Open(npc)
    if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end
    if IsValid(M.vFrame) then M.vFrame:Remove() end

    M.HookNet()

    RCD.ClientTable["customize"] = false
    RCD.ClientTable["npcUsed"] = npc
    RCD.ClientTable["vehicleSpawned"] = RCD.ClientTable["vehicleSpawned"] or {}
    RCD.VehiclesList = RCD.VehiclesList or RCD.GetAllVehicles() or {}

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:PaintOver()
        RCD.DrawNotification()
    end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then M.Close() end
    end
    function vFrame:OnRemove()
        if IsValid(M.vStage) then M.vStage:Remove() end
        M.vStage, M.vFrame, M.vHTML, M.lastDraft = nil, nil, nil, nil
        RCD.ClientTable["customize"] = false
    end
    -- rafraîchit argent / Suncoins / véhicules sortis dès qu'ils changent
    function vFrame:Think()
        if (self.nextPoll or 0) > CurTime() then return end
        self.nextPoll = CurTime() + 0.5

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local sig = tostring(ply:RCDGetMoney()) .. "|" .. tostring(GetCoins()) .. "|" .. tostring(table.Count(RCD.ClientTable["vehicleSpawned"] or {}))
        if sig ~= self.lastSig then
            self.lastSig = sig
            M.PushState()
        end
    end

    RCDMainFrame = vFrame
    M.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML
    M.vHTML = vHTML

    -- Bridge JS -> Lua (tout est guardé : les appels peuvent arriver après fermeture)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)
    vHTML:AddFunction("gmod", "Close", function() M.Close() end)
    vHTML:AddFunction("gmod", "BuySuncoins", function()
        local url = M.GetStoreURL()
        if url then gui.OpenURL(url) end
    end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tSounds[sKey] then surface.PlaySound(tSounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Select", function(id)
        id = ValidId(id)
        if not id then return end
        RCD.ClientTable["vehicleId"] = id
        RCD.ClientTable["vehicleSelected"] = VehiclesTable()[id]
    end)
    vHTML:AddFunction("gmod", "Buy", function(id)
        id = ValidId(id)
        if not id or BoughtTable()[id] then return end
        net.Start("RCD:Main:Client")
            net.WriteUInt(1, 4)
            net.WriteBool(false)
            net.WriteUInt(id, 32)
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "BuyCoins", function(id)
        id = ValidId(id)
        if not id or BoughtTable()[id] then return end
        net.Start("RCD:BuyWithCoins")
            net.WriteUInt(id, 32)
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "Spawn", function(id)
        id = ValidId(id)
        if id then SendMain(2, id) end
    end)
    vHTML:AddFunction("gmod", "Test", function(id)
        id = ValidId(id)
        if id then SendMain(3, id) end
    end)
    vHTML:AddFunction("gmod", "Return", function(id)
        id = ValidId(id)
        if id then SendMain(4, id) end
    end)
    vHTML:AddFunction("gmod", "ReturnAll", function()
        SendMain(6)
    end)
    vHTML:AddFunction("gmod", "Insure", function(id)
        id = ValidId(id)
        if id then SendMain(7, id) end
    end)
    vHTML:AddFunction("gmod", "SetStage", function(sJson)
        local rect = (isstring(sJson) and sJson ~= "") and util.JSONToTable(sJson) or nil
        M.SetStage(rect)
    end)
    vHTML:AddFunction("gmod", "Custom", function(sJson)
        M.ApplyDraft(isstring(sJson) and util.JSONToTable(sJson) or {})
    end)
    vHTML:AddFunction("gmod", "ApplyCustom", function(sJson)
        local id = ValidId(RCD.ClientTable["vehicleId"])
        if not id or not BoughtTable()[id] then return end
        M.SendCustom(id, isstring(sJson) and util.JSONToTable(sJson) or {})
    end)

    local sJson = util.TableToJSON(M.BuildPayload(npc)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = RCD.DealerHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même : nécessaire pour que la frappe clavier atteigne le CEF
    vHTML:MakePopup()
end

--[[ ---------- branchements sur le code d'origine ---------- ]]

-- Après chaque message RCD:Main:Client traité par cl_dealer.lua (achat, sync customisation,
-- assurance, véhicules sortis...), on renvoie l'état au HTML. Le handler d'origine n'est
-- pas modifié : on l'enveloppe.
function M.HookNet()
    local cur = net.Receivers and net.Receivers["rcd:main:client"]
    if not cur or cur == M.NetWrapper then return end

    M.NetOrig = cur
    M.NetWrapper = function(len, ply)
        M.NetOrig(len, ply)
        if IsValid(M.vFrame) then M.PushState() end
    end
    net.Receive("RCD:Main:Client", M.NetWrapper)
end
M.HookNet()

hook.Add("DarkRPVarChanged", "RCD:HTMLMenu:Money", function(ply, var)
    if ply ~= LocalPlayer() or var ~= "money" then return end
    if IsValid(M.vFrame) then M.PushState() end
end)

-- Override du point d'entrée. RCD.UseHTMLMenu = false => menu VGUI d'origine.
M.OrigMainMenu = M.OrigMainMenu or RCD.MainMenu
function RCD.MainMenu(customize, noAnim, npc)
    -- Client 32 bits : le DHTML plein écran épuise la mémoire -> menu d'origine
    if not RCD.UseHTMLMenu or (SunsetUI and SunsetUI.UseLua()) then
        local r = M.OrigMainMenu(customize, noAnim, npc)
        -- Avertissement "menu 32 bits" (kit SunsetUI)
        if SunsetUI and SunsetUI.UseLua() and SunsetUI.Notice32 and IsValid(RCDMainFrame) then SunsetUI.Notice32(RCDMainFrame) end
        return r
    end

    M.Open(npc or RCD.ClientTable["npcUsed"])
end

--[[ Aide admin : liste en console les véhicules sans photo / avec des infos N/C (commande rcd_gt_missing) ]]
concommand.Add("rcd_gt_missing", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not RCD.AdminRank[ply:GetUserGroup()] then return end

    local list = RCD.AdvancedConfiguration["vehiclesList"] or {}
    local count = 0

    print("[Sunset Auto] Véhicules incomplets :")
    for id, v in SortedPairs(list) do
        local o = istable(v.options) and v.options or {}
        local missing = {}

        if CleanURL(o["image1"]) == "" then missing[#missing + 1] = "photo principale" end
        if CleanURL(o["image2"]) == "" then missing[#missing + 1] = "photo arrière" end
        if CleanURL(o["image3"]) == "" then missing[#missing + 1] = "photo de côté" end
        for _, key in ipairs({ "brand", "country", "year", "category", "drivetrain", "aspiration" }) do
            if tostring(o[key] or "") == "" then missing[#missing + 1] = key end
        end

        if #missing > 0 then
            count = count + 1
            print(("  #%s %s -> %s"):format(tostring(id), tostring(v.name), table.concat(missing, ", ")))
        end
    end
    print(("[Sunset Auto] %d véhicule(s) à compléter."):format(count))
end)

--[[ Diagnostic : affiche en console les options brutes liées aux Suncoins de chaque véhicule (rcd_gt_debug) ]]
concommand.Add("rcd_gt_debug", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not RCD.AdminRank[ply:GetUserGroup()] then return end

    print("[Sunset Auto] Diagnostic Suncoins :")
    for id, v in SortedPairs(RCD.AdvancedConfiguration["vehiclesList"] or {}) do
        local o = istable(v.options) and v.options or {}
        local price = NumLoose(o["coinsPrice"])
        print(("  #%s %s | prix=%s | coinsEnabled=%s (%s) | coinsPrice=%s (%s) | => Suncoins:%s"):format(
            tostring(id), tostring(v.name), tostring(v.price),
            tostring(o["coinsEnabled"]), type(o["coinsEnabled"]),
            tostring(o["coinsPrice"]), type(o["coinsPrice"]),
            (Truthy(o["coinsEnabled"]) and price > 0) and tostring(price) or ("non (conversion : " .. tostring((RCD.GTCoinsPrice(v)) or "-") .. ")")))
    end
end)

