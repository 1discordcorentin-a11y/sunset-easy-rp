-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/vgui/cl_dcombobox.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetText("")
    self:SetSize(RCD.ScrW*0.1949, RCD.ScrH*0.05)
    self:SetFont("RCD:Font:13")
    self:SetTextColor(RCD.Colors["white100"])
    self.RCDRounded = 0
end

function PANEL:SetRounded(number)
    self.RCDRounded = (number or 0)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

function PANEL:Paint(w,h)
    draw.RoundedBox(self.RCDRounded, 0, 0, w, h, RCD.Colors["white5"])
    self:DrawTextEntryText(RCD.Colors["white100"], RCD.Colors["white100"], RCD.Colors["white100"])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

derma.DefineControl("RCD:DComboBox", "RCD DComboBox", PANEL, "DComboBox")

