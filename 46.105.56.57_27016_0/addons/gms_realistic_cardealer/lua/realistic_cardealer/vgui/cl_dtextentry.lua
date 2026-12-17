-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/vgui/cl_dtextentry.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self.entry = vgui.Create("DTextEntry", self)
    self.entry:Dock(FILL)
    self.entry:DockMargin(RCD.ScrW*0.0035, 0, 0, 0)
    self.entry:SetText("")
    self.entry:SetDrawLanguageID(false)
    self.entry:SetFont("RCD:Font:13")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
    
    self.entry.RCDPlaceHolder = ""
    self.entry.RCDBackgroundColor = RCD.Colors["white5"]
    self.entry.RCDRounded = 0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    self.entry.Paint = function(pnl,w,h)
        pnl:DrawTextEntryText(RCD.Colors["white100"], RCD.Colors["white100"], RCD.Colors["white100"])
    end

    self.entry.OnGetFocus = function()
        if string.Trim(self.entry:GetValue()) == "" or tostring(self.entry:GetValue()) == tostring(self.entry.RCDPlaceHolder) then
            self.entry:SetValue("")
        end
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
    
    self.entry.OnLoseFocus = function()
        if string.Trim(self.entry:GetValue()) == "" then
            self.entry:SetText(self.entry.RCDPlaceHolder)
        end
    end
end

function PANEL:BackGroundColor(color)
    self.entry.RCDBackgroundColor = color
end

function PANEL:SetPlaceHolder(text)
    self.entry.RCDPlaceHolder = text
    self.entry:SetText(self.entry.RCDPlaceHolder)
end

function PANEL:SetNumeric()
    self.entry:SetNumeric(true)
end

function PANEL:SetRounded(number)
    self.entry.RCDRounded = (number or 0)
end

function PANEL:GetText()
    return self.entry:GetText()
end

function PANEL:SetText(text)
    return self.entry:SetText(text)
end

function PANEL:Paint(w,h) 
    draw.RoundedBox(self.entry.RCDRounded, 0, 0, w, h, self.entry.RCDBackgroundColor)
end

derma.DefineControl("RCD:TextEntry", "RCD TextEntry", PANEL, "DPanel")

