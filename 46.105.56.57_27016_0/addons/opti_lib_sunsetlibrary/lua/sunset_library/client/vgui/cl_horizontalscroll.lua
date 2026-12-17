-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/vgui/cl_horizontalscroll.lua
local PANEL = {}

function PANEL:Init()
    
end

-- Hide left and right buttons
function PANEL:HideButtons()
    self.btnLeft.Paint = function() end
    self.btnRight.Paint = function() end
end

-- Set scroll position
function PANEL:SetScrollPosition(x, force)

    if not isnumber(x) then return end

    self.scrollPosTarget = x 
    if force then 
        self:SetScroll(x)
    end

end

-- Set scroll position to the middle
function PANEL:SetScrollToMiddle()

    local iPanelsCount = #self.Panels
    local iPanelWidth = self:GetWide() / iPanelsCount

    local iMiddleIndex = math.floor(iPanelsCount / 2)
    local iMiddlePosX = iMiddleIndex * iPanelWidth
    
    self:SetScrollPosition(iMiddlePosX, true)

end

function PANEL:Think()

    if isnumber(self.scrollPosTarget) then
        self:SetScroll(Lerp(FrameTime()*3, self.OffsetX, self.scrollPosTarget))
    end
    
end

function PANEL:OnMouseWheeled(delta)
    self:SetScrollPosition((self.OffsetX + delta * -200))
end

derma.DefineControl("Sunset:HorizontalScroller", "An horizontal scroll panel used for Sunset G", PANEL, "DHorizontalScroller")
