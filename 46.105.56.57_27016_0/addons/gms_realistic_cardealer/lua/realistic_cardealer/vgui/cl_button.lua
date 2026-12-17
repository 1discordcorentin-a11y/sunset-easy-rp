-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/vgui/cl_button.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetSize(RCD.ScrH*0.03, RCD.ScrH*0.03)
    self:SetText("")
    self.RCDBackgroundColor = RCD.Colors["white100"]
    self.RCDHoveredAlpha = 0
    self.RCDIcon = nil
    self.RCDAlignement = TEXT_ALIGN_LEFT
    self.RCDTextPos = 0
    self.RCDMinMaxLerp = {60, 0}
    self.RCDValue = RCD.GetSentence("invalidText")

    self:SetFont("RCD:Font:09")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

function PANEL:SetValue(value)
    self.RCDValue = value
end

function PANEL:GetValue()
    return self.RCDValue or ""
end

function PANEL:SetBackgroundColor(color)
    self.RCDBackgroundColor = color
end

function PANEL:SetHoveredColor(color)
    self.RCDHoveredColor = color
end

function PANEL:SetIconMaterial(mat)
    self.RCDIcon = mat
end

function PANEL:SetTextAlignement(align) 
    self.RCDAlignement = align
end

function PANEL:Paint(w, h)
    self.RCDHoveredAlpha = Lerp(FrameTime()*3, self.RCDHoveredAlpha, (self:IsHovered() and self.RCDMinMaxLerp[1] or self.RCDMinMaxLerp[2]))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

    surface.SetDrawColor(ColorAlpha(self.RCDBackgroundColor, self.RCDHoveredAlpha))
    surface.DrawRect(0, 0, w, h)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    if self.RCDIcon then
        self.RCDTextPos = RCD.ScrW*0.025
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

        RCD.DrawCircle(RCD.ScrW*0.012, h/2, h*0.4, 0, 360, RCD.Colors["white30"])
        
        surface.SetMaterial(self.RCDIcon)
        surface.SetDrawColor(RCD.Colors["white100"])
        surface.DrawTexturedRect(RCD.ScrW*0.012 - h*0.18, h/2-h*0.4/2, h*0.4, h*0.4)
    else
        self.RCDTextPos = self.RCDAlignement == TEXT_ALIGN_CENTER and w/2 or RCD.ScrW*0.005
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    draw.SimpleText(self.RCDValue, self:GetFont(), self.RCDTextPos, h/2, RCD.Colors["white"], self.RCDAlignement, TEXT_ALIGN_CENTER)
end

derma.DefineControl("RCD:Button", "RCD Button", PANEL, "DButton")

