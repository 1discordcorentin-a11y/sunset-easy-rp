-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_customer/cl_init.lua
include("shared.lua")

local cTxt = Color(238, 240, 255)
local cMuted = Color(154, 160, 195)
local cCard = Color(15, 19, 38, 230)
local cAcc = Color(255, 122, 72)
local cGreen = Color(46, 230, 168)

function ENT:Initialize()
    self.SpawnAt = CurTime()
end

function ENT:Draw()
    local st = self:GetState()
    local fAlpha
    if st == 5 then
        fAlpha = 1 - math.Clamp((CurTime() - self:GetLeaveAt()) / 0.8, 0, 1)
    else
        fAlpha = math.Clamp((CurTime() - ((self:GetSpawnAt() > 0) and self:GetSpawnAt() or (self.SpawnAt or CurTime()))) / 0.6, 0, 1)
    end
    if fAlpha < 1 then render.SetBlend(fAlpha) end
    self:DrawModel()
    if fAlpha < 1 then render.SetBlend(1) end

    -- plat commandé en 3D au-dessus de la bulle, tourne lentement
    if st == 3 and EyePos():DistToSqr(self:GetPos()) < PlateUp.LabelDistSqr then
        local o = self:GetOrder()
        if o and PlateUp.Items[o.base] then
            local tItem = { id = o.base, extras = o.extras or {}, plated = true }
            local vPos = self:GetPos() + Vector(0, 0, 66 + math.sin(CurTime() * 1.5) * 0.6)
            local tbl = self:GetTableEnt()
            if IsValid(tbl) then
                local dir = self:GetPos() - tbl:GetPos()
                dir.z = 0
                dir:Normalize()
                vPos = vPos + dir * 4
            end
            PlateUp.DrawItem(tItem, vPos, Angle(0, CurTime() * 40 % 360, 0), 1.1)
        end
    end
end

function ENT:DrawTranslucent()
    local st = self:GetState()
    if st == 0 or st == 5 then return end
    if EyePos():DistToSqr(self:GetPos()) > PlateUp.LabelDistSqr then return end

    local pos = self:GetPos() + Vector(0, 0, 52)
    local tbl = self:GetTableEnt()
    if IsValid(tbl) then
        -- bulle un peu au-dessus de la tête, décalée vers l'extérieur de la table
        local dir = (self:GetPos() - tbl:GetPos())
        dir.z = 0
        dir:Normalize()
        pos = pos + dir * 4
    end

    PlateUp.Billboard(pos, 0.07, function()
        if st == 1 then
            draw.RoundedBox(18, -50, -60, 100, 60, cCard)
            draw.SimpleText("...", "PU_3D_L", 0, -34, cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        elseif st == 2 then
            local s = "Commande à prendre"
            surface.SetFont("PU_3D_S")
            local tw, th = surface.GetTextSize(s)
            local w, h = math.max(tw + 40, 160), th + 76
            draw.RoundedBox(18, -w / 2, -h, w, h, cCard)
            draw.SimpleText("!", "PU_3D_L", 0, -h + 10, cAcc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(s, "PU_3D_S", 0, -h + 62, cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            local p0, p1 = self:GetP0(), self:GetP1()
            if p1 > p0 then
                PlateUp.DrawProgressBar(-w / 2 + 16, -14, w - 32, 8, math.Clamp((p1 - CurTime()) / (p1 - p0), 0, 1), "patience")
            end

        elseif st == 3 then
            local o = self:GetOrder()
            local sBase = o and (PlateUp.Items[o.base] and PlateUp.Items[o.base].name or o.base) or "?"
            local tLines = {}
            for _, e in ipairs(o and o.extras or {}) do tLines[#tLines + 1] = "+ " .. PlateUp.ExtraLabel(e) end
            surface.SetFont("PU_3D_M")
            local tw, th = surface.GetTextSize(sBase)
            local w = math.max(tw + 48, 200)
            surface.SetFont("PU_3D_S")
            for _, l in ipairs(tLines) do
                local lw = surface.GetTextSize(l)
                w = math.max(w, lw + 48)
            end
            local h = th + 30 + #tLines * 30 + 22
            draw.RoundedBox(18, -w / 2, -h, w, h, cCard)
            draw.SimpleText(sBase, "PU_3D_M", 0, -h + 14, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            local y = -h + 14 + th + 2
            for _, l in ipairs(tLines) do
                draw.SimpleText(l, "PU_3D_S", 0, y, cAcc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                y = y + 30
            end
            local p0, p1 = self:GetP0(), self:GetP1()
            if p1 > p0 then
                PlateUp.DrawProgressBar(-w / 2 + 16, -14, w - 32, 8, math.Clamp((p1 - CurTime()) / (p1 - p0), 0, 1), "patience")
            end

        elseif st == 4 then
            local s = "Miam !"
            draw.RoundedBox(18, -80, -66, 160, 66, cCard)
            draw.SimpleText(s, "PU_3D_M", 0, -40, cGreen, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local e0, e1 = self:GetEat0(), self:GetEat1()
            if e1 > e0 then
                PlateUp.DrawProgressBar(-64, -14, 128, 8, math.Clamp((CurTime() - e0) / (e1 - e0), 0, 1), "eat")
            end
        end
    end)
end

