-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/vgui/cl_frame.lua
local PANEL = {}

-- Initialize the panel
function PANEL:Init()

    self.bAnimClose = false

    self.vHeader = self:Add("DPanel")
    self.vHeader:Dock(TOP)
    self.vHeader:SetTall(Sunset:RY(52))
    self.vHeader:SetText("")
    self.vHeader.Paint = function(pnl, w, h)

        local x, y = pnl:LocalToScreen(0, 0)

        if not SF5Menu.GlobalVars.bFPSActive then
            
            if not SHADOW.BeginShadow then shadow.Initialize() end
            if not SF5Menu.GlobalVars.bFPSActive then SHADOW:BeginShadow() end
                draw.RoundedBoxEx(8, x, y, w, h, Sunset:GetColor("blue_bg2"), true, true, false, false)
            if not SF5Menu.GlobalVars.bFPSActive then SHADOW:EndShadow(2, 1, 1, 255, 0, 0) end
            
        else
            draw.RoundedBoxEx(8, 0, 0, w, h, Sunset:GetColor("blue_bg2"), true, true, false, false)
        end

        if isfunction(self.CustomHeaderPaint) then
            self:CustomHeaderPaint(w, h)
        end

    end

    self.vHeader.vTitle = self.vHeader:Add("DLabel")
    self.vHeader.vTitle:Dock(LEFT)
    self.vHeader.vTitle:SetFont(Sunset:CreateFont("Bold", 25, 750))
    self.vHeader.vTitle:SetTextColor(color_white)
    self.vHeader.vTitle:SetTextInset(Sunset:RX(16), 0)

    -- Generate the close button on the frame
    self:GenerateCloseBut()

end

-- Custom remove the frame
function PANEL:CustomRemove()
    self:AlphaTo(0, 0.4, 0, function() self:Remove() end)
end

-- Custom Close the frame
PANEL.CustomClose = PANEL.CustomRemove

-- Set a title to the category
function PANEL:SetTitle(sText, sFont)

    sFont = sFont or nil

    self.vHeader.vTitle:SetText(sText)
    self.vHeader.vTitle:SizeToContents()

    if isstring(sFont) then
        self.vHeader.vTitle:SetFont(sFont)
    end

end

-- Change the color of the Header
function PANEL:SetHeaderColor(cColor)

    self.vHeader.Paint = function(pnl, w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, cColor, true, true, false, false)
    end

end

-- Change the color of the background
function PANEL:SetBackgroundColor(cColor)

    self.Paint = function(pnl, w, h)
        draw.RoundedBoxEx(8, 0, self.vHeader:GetTall(), w, h - self.vHeader:GetTall() - Sunset:RY(2), cColor, true, true, true, true)
    end

end

-- Active the animation opening
function PANEL:ActiveOpenAnim(bActive, iDuration)

    if bActive then
        self:SetAlpha(0)
        self:AlphaTo(255, iDuration or 0.4, 0)
    end

end

-- Active the animation closing
function PANEL:ActiveCloseAnim(bActive)
    self.bAnimClose = bActive
end

-- Generate a close button
function PANEL:GenerateCloseBut()

    if IsValid(self.vHeader.vClose) then return end

    self.vHeader.vClose = self.vHeader:Add("DButton")
    self.vHeader.vClose:SetSize(Sunset:RX(52), self.vHeader:GetTall())
    self.vHeader.vClose:Dock(RIGHT)
    self.vHeader.vClose:DockPadding(0, 0, RX(10), 0)
    self.vHeader.vClose:SetFont(Sunset:CreateFont("Bold", 26))
    self.vHeader.vClose:SetTextColor(color_white)
    self.vHeader.vClose:SetText("✕")
    self.vHeader.vClose:SetTextInset(0, 0)
    self.vHeader.vClose.Paint = nil
    self.vHeader.vClose.DoClick = function()

        if self.bAnimClose then

            self:AlphaTo(0, 0.4, 0, function()
                self:Remove()
            end)

        else            
            self:Remove()
        end

    end

end

-- Paint the background of the frame
function PANEL:Paint(w, h)

    local x, y = self:LocalToScreen(0, 0)
    
    if not SF5Menu.GlobalVars.bFPSActive then

        if not SHADOW.BeginShadow then shadow.Initialize() end
        if not SF5Menu.GlobalVars.bFPSActive then SHADOW:BeginShadow() end
            draw.RoundedBoxEx(8, x, y + self.vHeader:GetTall(), w, h - self.vHeader:GetTall() - Sunset:RY(2), Sunset:GetColor("blue_bg1"), false, false, true, true)
        if not SF5Menu.GlobalVars.bFPSActive then SHADOW:EndShadow(4, 1, 1, 255, 0, 0) end

    else
        draw.RoundedBoxEx(8, 0, self.vHeader:GetTall(), w, h - self.vHeader:GetTall() - Sunset:RY(2), Sunset:GetColor("blue_bg1"), false, false, true, true)
    end

    if isfunction(self.CustomPaint) then
        self:CustomPaint(w, h)
    end

end

-- Custom Paint
function PANEL:CustomPaint(w, h) end    

-- Custom Header Paint
function PANEL:CustomHeaderPaint(w, h) end

-- Show the close button or not
function PANEL:ShowCloseButton(bShow)

    if bShow then

        if IsValid(self.vHeader.vClose) then
            self.vHeader.vClose:Remove()
        end

    else
        self:GenerateCloseBut()
    end

end

-- Change the size of the header
function PANEL:ChangeHeaderSize(iSize)
    self.vHeader:SetTall(iSize)
    self.vHeader.vTitle:SizeToContents()
end

-- Register the frame as name "Sunset:Frame"
vgui.Register("Sunset:Frame", PANEL, "EditablePanel")
