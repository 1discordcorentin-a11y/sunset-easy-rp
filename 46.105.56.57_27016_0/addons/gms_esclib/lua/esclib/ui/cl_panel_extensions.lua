-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/ui/cl_panel_extensions.lua
-- esclib Panel Extensions
-- Extensions to the Panel meta table

local PANEL_META = FindMetaTable("Panel")
local esclib = esclib

---Set hover panel for element
---@param generate_panel function Function that creates the panel
---@return Panel|nil
function PANEL_META:eSetHoverPanel(generate_panel)
    if not isfunction(generate_panel) then return end
    
    local pnl = self
    
    local oldOnCursorEntered = self.OnCursorEntered
    local oldOnCursorExited = self.OnCursorExited
    
    local generated_pnl = generate_panel(self)
    generated_pnl:SetVisible(false)
    
    function self:OnCursorEntered()
        if isfunction(oldOnCursorEntered) then oldOnCursorEntered(self) end
        
        if not IsValid(generated_pnl) then return end
        
        generated_pnl:SetVisible(true)
        generated_pnl:SetMouseInputEnabled(false)
        generated_pnl:SetAlpha(0)
        generated_pnl:AlphaTo(255, 0.1)
        
        self.eHoverPanel = generated_pnl
        self.eHasHoverPanel = true
        
        local oldGeneratedPnlThink = generated_pnl.Think
        
        function generated_pnl:Think()
            if isfunction(oldGeneratedPnlThink) then oldGeneratedPnlThink(self) end
            
            if not IsValid(pnl) then
                if IsValid(generated_pnl) then generated_pnl:Remove() end
                return
            end
            
            if not pnl:IsHovered() then
                self:SetVisible(false)
            else
                self:SetVisible(true)
            end
        end
    end
    
    function self:OnCursorExited()
        if isfunction(oldOnCursorExited) then oldOnCursorExited(self) end
        
        if IsValid(self.eHoverPanel) then
            self.eHoverPanel:SetVisible(false)
        end
    end
    
    return generated_pnl
end

---Add hint panel to element
---@param text string
---@param font string
---@param align number TEXT_ALIGN enum
---@param parent_panel Panel|nil
---@return Panel
function PANEL_META:eAddHint(text, font, align, parent_panel)
    return self:eSetHoverPanel(function(hovered_panel)
        local pnl = vgui.Create("esclib.hint_panel", parent_panel)
        pnl:Setup(text, font, align, parent_panel, hovered_panel)
        return pnl
    end, true)
end


