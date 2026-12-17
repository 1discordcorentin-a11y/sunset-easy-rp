-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_provider/cl_init.lua
include("shared.lua")

local cTxt = Color(238, 240, 255)
local cMuted = Color(154, 160, 195)
local cCard = Color(15, 19, 38, 225)
local cAcc = Color(255, 122, 72)

function ENT:DrawItems()
    local sIng = self:GetIngredient()
    if not sIng then return end
    -- apercu de l'ingredient qui "flotte" dans la caisse
    local pos = self:GetTopPos() + Vector(0, 0, math.sin(CurTime() * 2 + self:EntIndex()) * 0.8)
    PlateUp.DrawItem(PlateUp.NewItem(sIng), pos, self:GetAngles(), 1)
end

local cInk = Color(15, 19, 38)
local cInkSoft = Color(70, 76, 110)

function ENT:DrawLabel()
    local sIng = self:GetIngredient()
    local iAuto = self:GetAutoIndex()
    local sName = sIng and PlateUp.Items[sIng].name or "Vide aujourd'hui"
    local sSub = iAuto and ("Caisse auto n\194\176" .. iAuto) or "Caisse"

    -- modèle compilé : le texte est écrit sur la plaque claire de la face avant
    -- (plaque de 24 x 8 unités centrée en x = 18.3, z = 20 dans le repère du modèle)
    if self.ModelData and not self.ModelData.fallback then
        local ang = self:GetAngles()
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        local pos = self:FloorToWorld(Vector(18.36, 0, 20))
        cam.Start3D2D(pos, ang, 0.05)
            -- zone utile : 480 x 160 px (24 x 8 unités)
            surface.SetFont("PU_3D_M")
            local sShown = sName
            local tw = surface.GetTextSize(sShown)
            local sFont = "PU_3D_M"
            if tw > 440 then sFont = "PU_3D_S" end
            draw.SimpleText(sShown, sFont, 0, -22, sIng and cInk or cInkSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(sSub, "PU_3D_S", 0, 30, cInkSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
        return
    end

    -- bloc de repli : étiquette flottante au-dessus
    local pos = self:FloorToWorld(Vector(0, 0, (self.TopZ or 28) + self.LabelHeight))
    PlateUp.Billboard(pos, 0.07, function()
        surface.SetFont("PU_3D_M")
        local tw, th = surface.GetTextSize(sName)
        local w = math.max(tw + 48, 200)
        local h = th + 52
        draw.RoundedBox(14, -w / 2, -h, w, h, cCard)
        draw.SimpleText(sName, "PU_3D_M", 0, -h + 12, sIng and cTxt or cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sSub, "PU_3D_S", 0, -h + 14 + th, cMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end)
end

