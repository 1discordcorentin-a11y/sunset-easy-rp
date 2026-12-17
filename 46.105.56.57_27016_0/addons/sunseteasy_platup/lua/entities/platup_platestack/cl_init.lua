-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_platestack/cl_init.lua
include("shared.lua")

local cTxt = Color(238, 240, 255)
local cMuted = Color(154, 160, 195)
local cCard = Color(15, 19, 38, 225)
local tPlate = PlateUp.NewItem("plate")

function ENT:DrawItems()
    local n = self:GetCount()
    local ang = self:GetAngles()
    local top = self:GetTopPos()
    for i = 1, math.min(n, 12) do
        PlateUp.DrawItem(tPlate, top + ang:Up() * ((i - 1) * 1.5), ang, 1)
    end
end

function ENT:DrawLabel()
    local n = self:GetCount()
    local pos = self:FloorToWorld(Vector(0, 0, (self.TopZ or 26) + 30))
    PlateUp.Billboard(pos, 0.07, function()
        local s = n .. " assiette" .. (n > 1 and "s" or "")
        surface.SetFont("PU_3D_M")
        local tw, th = surface.GetTextSize(s)
        local w = math.max(tw + 48, 200)
        local h = th + 34
        draw.RoundedBox(14, -w / 2, -h, w, h, cCard)
        draw.SimpleText("Pile d'assiettes", "PU_3D_S", 0, -h + 8, cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(s, "PU_3D_M", 0, -h + 8 + 26, n > 0 and cTxt or Color(255, 93, 108), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end)
end

