-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_sink/cl_init.lua
include("shared.lua")

local cTxt = Color(238, 240, 255)
local cMuted = Color(154, 160, 195)
local cCard = Color(15, 19, 38, 225)

local tDirty = PlateUp.NewItem("plate_dirty")
local tClean = PlateUp.NewItem("plate")

function ENT:DrawItems()
    local iDirty = self:GetDirty()
    local iClean = self:GetClean()
    local ang = self:GetAngles()
    local up = ang:Up()
    -- assiettes sales debout, en rangée de gauche à droite (comme dans un égouttoir),
    -- légèrement inclinées : chacune dépasse de l'eau, on les compte d'un coup d'oeil
    local n = math.min(iDirty, 12)
    if n > 0 then
        local aPlate = Angle(ang.p, ang.y, ang.r)
        aPlate:RotateAroundAxis(aPlate:Forward(), 78)
        local right = ang:Right()
        local fStep = self.DirtyStep
        local fStart = -(n - 1) * fStep / 2
        for i = 1, n do
            local vPos = self:FloorToWorld(Vector(0, 0, 34.4)) + right * (fStart + (i - 1) * fStep)
            PlateUp.DrawItem(tDirty, vPos, aPlate, 0.9)
        end
    end
    for i = 1, math.min(iClean, 8) do
        PlateUp.DrawItem(tClean, self:FloorToWorld(self.CleanLocal) + up * ((i - 1) * self.CleanStep), ang, 0.9)
    end
end

function ENT:DrawLabel()
    local iDirty = self:GetDirty()
    local iClean = self:GetClean()
    local sType = self:GetPType()
    local fProg = self:GetProg()
    if iDirty == 0 and iClean == 0 and sType == "" then return end

    local pos = self:FloorToWorld(Vector(0, 0, (self.TopZ or 35) + 24))
    PlateUp.Billboard(pos, 0.07, function()
        local sLine = string.format("%d sale%s  •  %d propre%s", iDirty, iDirty > 1 and "s" or "", iClean, iClean > 1 and "s" or "")
        surface.SetFont("PU_3D_M")
        local tw, th = surface.GetTextSize(sLine)
        local w = math.max(tw + 48, 220)
        local h = th + 24 + (sType ~= "" and 26 or 0)
        draw.RoundedBox(14, -w / 2, -h, w, h, cCard)
        draw.SimpleText("Évier", "PU_3D_S", 0, -h + 8, cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sLine, "PU_3D_M", 0, -h + 8 + 26, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        if sType ~= "" then
            PlateUp.DrawProgressBar(-w / 2 + 20, -20, w - 40, 10, fProg, sType)
        end
    end)
end

