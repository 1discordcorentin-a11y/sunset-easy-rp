-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_table/cl_init.lua
include("shared.lua")

local cTxt = Color(238, 240, 255)
local cMuted = Color(154, 160, 195)
local cCard = Color(15, 19, 38, 225)
local cAcc = Color(255, 122, 72)
local cGreen = Color(46, 230, 168)
local cRed = Color(255, 93, 108)

function ENT:DrawItems()
    local ang = self:GetAngles()
    for i = 1, math.min(self.Seats or 2, 4) do
        local it = PlateUp.ItemFromString(self:GetSeatItem(i))
        if it then PlateUp.DrawItem(it, self:DishWorldPos(i), ang, 0.9) end
    end
end

local tStateText = {
    [1] = { "Les clients réfléchissent...", cMuted },
    [2] = { "Commande à prendre  (clic gauche)", cAcc },
    [3] = { "En attente des plats", cTxt },
}

function ENT:DrawLabel()
    local iState = self:GetTState()
    local iDirty = self:GetDirty()
    local t = tStateText[iState]
    local sText, cCol
    if iDirty > 0 and iState ~= 3 then
        sText, cCol = iDirty .. " assiette" .. (iDirty > 1 and "s" or "") .. " sale" .. (iDirty > 1 and "s" or "") .. " à ramasser  (clic gauche)", cRed
    elseif t then
        sText, cCol = t[1], t[2]
    else
        return
    end

    local pos = self:FloorToWorld(Vector(0, 0, (self.TopZ or 30) + 36))
    PlateUp.Billboard(pos, 0.07, function()
        surface.SetFont("PU_3D_M")
        local tw, th = surface.GetTextSize(sText)
        local w = tw + 48
        local h = th + 20
        draw.RoundedBox(14, -w / 2, -h, w, h, cCard)
        draw.SimpleText(sText, "PU_3D_M", 0, -h / 2, cCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)
end

