-- oink.industries
-- lua source: addons/opti_gms_printers/lua/entities/sent_elegant_printer/cl_init.lua
include("shared.lua")

local tConfig = {
    PrintAmount = 250,
    PrintTime = 10 * 3,
    HeatupTime = 10,
    MaxMoney = 100000,
    InkSystem = true,
    CoolingSystem = false,
    MaxInk = 10,
    InkRefill = 5,
    UpgradedMaxInk = 20,
    LogoURL = "https://i.imgur.com/pIU5ayS.png",
    GradientDirection = "right",
    Gradient1 = Color(66, 89, 255),
    Gradient2 = Color(20, 184, 255),
    PrinterColor = Color(28, 31, 33),
    InvertColors = false,
    MaxRenderDistance = 256 ^ 2,
}

function ENT:DetermineScreens()
    -- Les render targets et materials sont mis en cache par nom et JAMAIS libérés par GMod.
    -- L'ancien code les nommait avec CurTime() -> un nom unique à chaque appel, donc 2 RT
    -- (1024x512) + 2 materials fuités par printer pour toute la session : fuite VRAM massive
    -- sur un serveur qui tourne longtemps. On les nomme désormais de façon déterministe par
    -- index d'entité (réutilisé par le moteur au respawn) -> nombre de RT borné, plus de fuite.
    -- self.RTs étant mis en cache côté entité, cette fonction ne s'exécute qu'une fois par printer.
    local id = self:EntIndex()
    local rts = {}

    -- Printer status
    local tex = GetRenderTarget("elegant_printer_status_" .. id, 1024, 512)
    local mat = CreateMaterial("elegant_printer_status_" .. id, "UnlitGeneric", {
        ["$nolod"] = 1,
        ["$alphatest"] = 1,
        ["$basetexture"] = tex:GetName()
    })
    rts[1] = {
        tex = tex,
        mat = mat
    }

    -- Back label (owner)
    local tex = GetRenderTarget("elegant_printer_label_" .. id, 1024, 512)
    local mat = CreateMaterial("elegant_printer_label_" .. id, "VertexLitGeneric", {
        ["$nolod"] = 1,
        ["$alphatest"] = 1,
        ["$translucent"] = 1,
        ["$basetexture"] = tex:GetName()
    })
    rts[2] = {
        tex = tex,
        mat = mat
    }

    return rts
end

surface.CreateFont("elegant_printers_1", {
    font = "Roboto",
    weight = 800,
    size = 48
})
surface.CreateFont("elegant_printers_2", {
    font = "Roboto",
    weight = 800,
    size = 48 * 1.33
})
surface.CreateFont("elegant_printers_3", {
    font = "Roboto",
    weight = 800,
    size = 48 * 1.66
})

local function getTextSize(text, font)
    if font then surface.SetFont(font) end
    local txtW, txtH = surface.GetTextSize(text)
    return text, txtW, txtH
end

net.Receive("elegant_printers_updatetier", function() -- GAY
    local ent = net.ReadEntity()
    local tier = net.ReadString()

    if IsValid(ent) and ent.UpdateTier then
        ent:UpdateTier(tier)
    end
end)

function ENT:Think() -- Do not let the color tool make the entity invisible
    local col = self:GetColor()
    self:SetColor(Color(col.r, col.g, col.b, 255))
    self:SetRenderMode(RENDERMODE_NORMAL)
    self:SetRenderFX(0) -- kRenderFxNone

    local lply = LocalPlayer()
    if IsValid(lply) and lply.IsSuperAdmin then
        self.Editable = lply:IsSuperAdmin()
    else
        self.Editable = true
    end

    -- SUNSET PERF 24/09/2026 : ce controle (couleur/rendu/editable) n'a pas besoin
    -- de tourner a chaque frame pour chaque printer du PVS : 1 fois par seconde.
    self:SetNextClientThink(CurTime() + 1)
    return true
end

local gradients = {
    up = Material("vgui/gradient-u"),
    down = Material("vgui/gradient-d"),
    left = Material("vgui/gradient-l"),
    right = Material("vgui/gradient-r")
}
local w, h = 985, 400
local barSpacing = 8

function ENT:GetBars()
    if self.Bars then return self.Bars end
    local bars = {}
    bars[#bars + 1] = {
        Name = "Health",
        GetValue = function() return self:GetDurability() end,
        GetMax = function() return 100 end,
        GetText = function()
            return self:GetDurability() .. "%"
        end
    }
    if self.InkSystem ~= false then
        bars[#bars + 1] = {
            Name = "Ink",
            GetValue = function() return self:GetInk() end,
            GetMax = function() return self:GetMaxInk() end,
            GetText = function()
                return self:GetInk() .. " / " .. self:GetMaxInk()
            end
        }
    end
    bars[#bars + 1] = {
        Name = "Status",
        GetValue = function() return math.max(0, self:GetNextPrint() - CurTime()) end,
        GetMax = function() return tConfig.PrintTime end,
        GetText = function(self)
            return math.ceil(math.Clamp(1 - self:GetValue() / self:GetMax(), 0, 1) * 100) .. "%"
        end,
        ShouldGrow = true,
        GetActive = function() return not self:IsInactive() end,
        InactiveRender = function()
            surface.SetFont("elegant_printers_2")
            local txt, txtW, txtH = getTextSize("⚠ " .. (self:GetMoney() >= tConfig.MaxMoney and "Storage full" or "Refill ink") .. "!") -- maybe a material would be better for the warning sign
            local white = math.abs(math.sin(CurTime() * 3.5)) * 64
            surface.SetTextColor(Color(255 - white * 0.5, 255 - white, 0))
            surface.SetTextPos(w - 16 - txtW, 16)
            surface.DrawText(txt)
        end
    }
    if not self.Bars then self.Bars = bars end
    return bars
end

local SCREEN_DRAW_DIST_SQR = 1000 ^ 2 -- SUNSET PERF 24/09/2026 : distance max des ecrans 3D2D

function ENT:DrawTranslucent()
    if not self.RTs then
        self.RTs = self:DetermineScreens()
    end

    self:DrawModel()

    -- SUNSET PERF 24/09/2026 : distance calculee une fois. Au-dela de ~1000 u les ecrans
    -- (quelques pixels) ne sont plus dessines ; le modele reste affiche.
    local fDistSqr = self:GetPos():DistToSqr(LocalPlayer():GetShootPos())
    if fDistSqr > SCREEN_DRAW_DIST_SQR then return end
    local bFar = fDistSqr >= tConfig.MaxRenderDistance

    -- Printer status
    -- Le contenu du RT persiste entre deux rendus et reste affiché par les quads plus bas.
    -- SUNSET PERF 24/09/2026 : de pres, rafraichi a ~10 Hz (au lieu de 30). De loin l'ecran
    -- est un aplat fixe : rendu une seule fois au passage en "loin" (+ filet de securite
    -- toutes les 5 s si le moteur recree le RT), au lieu de 30 fois par seconde.
    local bRefresh
    if bFar then
        bRefresh = (not self._statusFar) or (self._nextStatusRender or 0) < CurTime()
        if bRefresh then self._nextStatusRender = CurTime() + 5 end
    else
        bRefresh = self._statusFar or (self._nextStatusRender or 0) < CurTime()
        if bRefresh then self._nextStatusRender = CurTime() + 0.1 end
    end
    self._statusFar = bFar
    if bRefresh then
    render.PushRenderTarget(self.RTs[1].tex)
        cam.Start2D()
            render.OverrideAlphaWriteEnable(true, true)
            render.Clear(0, 0, 0, 0, true)
                if bFar then
                    surface.SetDrawColor(tConfig.Gradient1)
                    surface.DrawRect(0, 0, w, h)
                else
                    if not self:GetExploding() then
                        local white = color_white
                        local black = color_black
                        if tConfig.InvertColors then
                            white = color_black
                            black = color_white
                        end

                        surface.SetDrawColor(tConfig.Gradient1)
                        surface.DrawRect(0, 0, w, h)

                        if tConfig.GradientDirection ~= "none" then
                            surface.SetDrawColor(tConfig.Gradient2)
                            surface.SetMaterial(gradients[tConfig.GradientDirection] or gradients.down)
                            surface.DrawTexturedRect(0, 0, w, h)
                        end

                        surface.SetFont("elegant_printers_3")
                        local txt, txtW, txtH = getTextSize(DarkRP.formatMoney(self:GetMoney()))
                        local maxedMoney = math.Clamp(self:GetMoney() / tConfig.MaxMoney, 0, 1)
                        surface.SetTextColor(Color(255 * (1 - maxedMoney), 255 * (1 - maxedMoney * 0.025), 255 * (1 - maxedMoney * 0.5)))
                        surface.SetTextPos(16, h - txtH - 16)
                        surface.DrawText(txt)

                        surface.SetFont("elegant_printers_1")

                        local txt, txtW, txtH = getTextSize("per print: " .. DarkRP.formatMoney(tConfig.PrintAmount))
                        surface.SetTextColor(white)
                        surface.SetTextPos(w - txtW - 16, h - txtH - 16)
                        surface.DrawText(txt)
                        if self:GetTier():Trim() ~= "" then
                            local txt, txtW, txtH2 = getTextSize("Tier: " .. self:CapitalizeString(self:GetTier()))
                            surface.SetTextColor(white)
                            surface.SetTextPos(w - txtW - 16, h - txtH - txtH2 - 16)
                            surface.DrawText(txt)
                        end

                        local bars = self:GetBars()
                        local barCount = 0
                        for _, bar in ipairs(bars) do if not bar.GetActive or bar:GetActive() then barCount = barCount + 1 end end
                        local barW, barH = (w - barSpacing * 2) / barCount - barSpacing * 2, 64
                        for i, bar in ipairs(bars) do
                            if bar.GetActive and not bar:GetActive() then
                                bar:InactiveRender()
                                continue
                            end

                            local spacing = 4
                            local y = h * 0.5

                            surface.SetFont("elegant_printers_2")
                            local name, nameW, nameH = getTextSize(bar.Name)
                            local barX, barY = 16 + (barW + barSpacing * 2) * (i - 1), y + spacing * 0.5

                            -- Bar name
                            surface.SetTextColor(white)
                            surface.SetTextPos(barX, y - nameH - spacing * 0.5)
                            surface.DrawText(name)

                            surface.SetFont("elegant_printers_1")
                            local val, valW, valH = getTextSize(bar:GetText())

                            -- Bar background and value
                            surface.SetDrawColor(ColorAlpha(color_black, 127))
                            surface.DrawRect(barX, barY, barW, barH)
                            surface.SetDrawColor(color_white)
                            surface.DrawOutlinedRect(barX, barY, barW, barH)
                            surface.SetTextColor(color_white)
                            surface.SetTextPos(barX + barW * 0.5 - valW * 0.5, barY + barH * 0.5 - valH * 0.5)
                            surface.DrawText(val)

                            -- Bar progress and value
                            local progress = math.Clamp((bar.ShouldGrow and 1 or 0) + bar:GetValue() / bar:GetMax() * (bar.ShouldGrow and -1 or 1), 0, 1)
                            surface.DrawRect(barX + 1, barY + 1, (barW - 2) * progress, barH - 2)
                            surface.SetTextColor(color_black)

                            render.SetScissorRect(barX, barY, barX + barW * progress, barY + barH, true)
                                surface.SetTextPos(barX + barW * 0.5 - valW * 0.5, barY + barH * 0.5 - valH * 0.5)
                                surface.DrawText(val)
                            render.SetScissorRect(0, 0, 0, 0, false)
                        end
                    else
                        surface.SetDrawColor(ColorRand())
                        surface.DrawRect(0, 0, w, h)
                    end
                end
            render.OverrideAlphaWriteEnable(false)
        cam.End2D()
    render.PopRenderTarget()
    end

    -- Front status
    local pos, ang = self:GetPos(), self:GetAngles()

    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), -90)

    pos = pos + ang:Up() * 9.3
    pos = pos + ang:Forward() * -13.45
    pos = pos + ang:Right() * -7

    cam.Start3D2D(pos, ang, 0.0165)
        surface.SetMaterial(self.RTs[1].mat)
        surface.SetDrawColor(color_white)
        surface.DrawTexturedRect(0, 0, 1024, 512)
    cam.End3D2D()

    -- Top status
    local pos, ang = self:GetPos(), self:GetAngles()

    ang:RotateAroundAxis(ang:Up(), 90)

    pos = pos + ang:Up() * 9.05
    pos = pos + ang:Forward() * -13.75
    pos = pos + ang:Right() * -6.33

    cam.Start3D2D(pos, ang, 0.0165)
        surface.SetMaterial(self.RTs[1].mat)
        surface.SetDrawColor(color_white)
        surface.DrawTexturedRect(0, 0, 1024, 512)
    cam.End3D2D()

    -- Back label (owner)
    -- Cette étiquette est statique : son contenu ne change qu'au changement de propriétaire.
    -- On ne re-rend donc le RT que dans ce cas (+ un filet de sécurité toutes les 5 s au cas où
    -- le moteur recrée le RT, ex. après alt-tab), au lieu de le refaire intégralement chaque frame.
    if IsValid(self:Getowning_ent()) then
        self.OwnerName = self:Getowning_ent():Nick() -- Persist after disconnection
    end
    local ownerName = self.OwnerName or "???"
    if ownerName ~= self._LabelRendered or (self._LabelNext or 0) < CurTime() then
        self._LabelRendered = ownerName
        self._LabelNext = CurTime() + 5
        render.PushRenderTarget(self.RTs[2].tex)
            cam.Start2D()
                render.OverrideAlphaWriteEnable(true, true)
                render.Clear(0, 0, 0, 0, true)

                surface.SetDrawColor(color_black)
                surface.DrawRect(0, 0, 1024, 512)

                surface.SetDrawColor(Color(248, 252, 248))
                local m = 8
                surface.DrawRect(m, m, 1024 - m * 2, 512 - m * 2)

                local txt = getTextSize(DarkRP.textWrap("PROPERTY OF:\n\n" .. ownerName, "elegant_printers_3", 1024 * 0.75))
                draw.DrawText(txt, "elegant_printers_3", 48, 64, color_black)

                render.OverrideAlphaWriteEnable(false)
            cam.End2D()
        render.PopRenderTarget()
    end

    local pos, ang = self:GetPos(), self:GetAngles()

    pos = pos + ang:Up() * 6.5
    pos = pos + ang:Forward() * -10.05
    pos = pos + ang:Right() * -10

    -- render.ComputeLighting est relativement coûteux et l'éclairage change lentement :
    -- on le recalcule au plus toutes les 0,2 s et on met le résultat en cache.
    if not self._labelLM or (self._nextLightCompute or 0) < CurTime() then
        self._labelLM = render.ComputeLighting(pos, ang:Forward() * -1)
        self._nextLightCompute = CurTime() + 0.2
    end
    local lm = self._labelLM
    render.SetLightingOrigin(pos)
    render.ResetModelLighting(lm.x, lm.y, lm.z)
    render.SetMaterial(self.RTs[2].mat)
    render.DrawQuadEasy(pos, ang:Forward() * -1, 7, 3.5, nil, ang.r * -1 + 180)
    render.SuppressEngineLighting(false)
end

net.Receive("elegant_printers_receivemoney", function()
    local ent = net.ReadEntity()
    local amt = net.ReadInt(32)

    notification.AddLegacy("You withdrew " .. DarkRP.formatMoney(amt) .. " from the " .. ent.PrintName .. ".", NOTIFY_GENERIC, 5)
    surface.PlaySound("elegant_printers/money_pickup.wav")
end)

language.Add("sent_elegant_printer", "Money Printer")

