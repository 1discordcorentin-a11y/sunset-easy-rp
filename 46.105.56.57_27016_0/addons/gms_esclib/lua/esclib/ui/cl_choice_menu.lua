-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/ui/cl_choice_menu.lua
-- esclib Choice Menu
-- Generic choice/selection menu

local esclib = esclib

---Choice menu with search and selection
---@param title string
---@param items table|function
---@param max_selections boolean|number
---@param item_paint function|nil
---@param callback function
---@param custom_filter function|nil
---@param need_search boolean|nil
---@param selected_values table|any|nil
---@param wide number|nil
---@return Panel
function esclib:ChoiceMenu(title, items, max_selections, item_paint, callback, custom_filter, need_search, selected_values, wide)
    local items_list
    if not istable(items) then
        if isfunction(items) then
            items_list = items()
        end
    else
        items_list = items
    end
    
    if items_list then
        if not istable(items_list) then return end
    else
        return
    end
    
    items_list = table.Copy(items)
    if table.IsEmpty(items_list) then callback() return end
    
    local clr = esclib.addon:GetColors()
    local ply = LocalPlayer()
    
    local pnl = self:GeneratePopWindow()
    pnl:SetSize(wide or esclib.scrw * 0.4, esclib.scrh * 0.9)
    local base_tall = pnl:GetTall()
    pnl:Center()
    pnl:SetRoundSize(16)
    local content = pnl:GetContent()
    
    local top_bar = content:Add("DPanel")
    if need_search ~= false then
        top_bar:SetSize(content:GetWide(), content:GetTall() * 0.05)
        top_bar:SetY(10)
    else
        top_bar:SetHeight(0)
        top_bar:Hide()
    end
    
    local font_door = esclib:AdaptiveFont("esclib", 20, 500)
    local textinput = top_bar:Add("DTextEntry")
    local offset = esclib.util.GetTextSize(esclib.addon:Translate("phrase_Search"), font_door).w + 25
    textinput:SetSize(top_bar:GetWide() - offset - 10, top_bar:GetTall())
    textinput:SetX(offset)
    textinput:CenterVertical(0.45)
    textinput:SetFont(font_door)
    textinput:SetTextColor(clr.frame.text)
    
    function textinput:OnGetFocus()
        pnl.bg:SetKeyboardInputEnabled(true)
    end
    
    function textinput:OnLoseFocus()
        pnl.bg:SetKeyboardInputEnabled(false)
    end
    
    function top_bar:Paint(w, h)
        draw.SimpleText(esclib.addon:Translate("phrase_Search") .. ":", font_door, 10, h * 0.5 - 2, clr.frame.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    function textinput:Paint(w, h)
        draw.RoundedBox(16, 0, 0, w, h, clr.frame.accent)
        local textcol = self:GetTextColor()
        self:DrawTextEntryText(textcol, clr.frame.text_hover, textcol)
    end
    
    local selected
    local max_values = 1
    
    if isnumber(max_selections) and max_selections ~= 1 then
        max_values = max_selections
        max_selections = true
    else
        max_selections = false
        max_values = 1
    end
    
    local border = 25
    local bot_bar = content:Add("DPanel")
    bot_bar:SetSize(content:GetWide(), content:GetTall() * 0.07)
    bot_bar:Dock(BOTTOM)
    bot_bar:SetMouseInputEnabled(true)
    bot_bar:SetZPos(10)
    function bot_bar:Paint(w, h)
        draw.RoundedBoxEx(16, 0, 0, w, h, clr.frame.accent, false, false, true, true)
    end
    if not max_selections then
        bot_bar:Hide()
    end
    
    local scroll = content:Add("esclib.scrollpanel")
    if top_bar:IsVisible() then
        scroll:SetY(top_bar:GetY() + top_bar:GetTall() + 5)
    end
    scroll:SetSize(content:GetWide(), content:GetTall() - top_bar:GetTall() - bot_bar:GetTall() - 20)
    
    local list = scroll:Add("DIconLayout")
    list:SetBorder(5)
    list:SetWide(content:GetWide())
    list:SetStretchHeight(true)
    list:SetSpaceY(5)
    
    local cur_count = 0
    if max_selections then
        selected = istable(selected_values) and table.Copy(selected_values) or {}
        cur_count = table.Count(selected)
    else
        selected = selected_values and selected_values or nil
    end
    
    local function UpdateTitle()
        pnl:SetTitle(("(%d/%d) "):format(cur_count, max_values) .. title)
    end
    UpdateTitle()
    
    function list:eClear()
        for k, v in ipairs(self:GetChildren()) do
            v:Remove()
        end
    end
    
    local revert = bot_bar:Add("esclib.button")
    revert:SetText(esclib.addon:Translate("button_Discard"))
    revert:SetSize(bot_bar:GetWide() * 0.5 - border, bot_bar:GetTall() * 0.6)
    revert:SetX(border * 0.5)
    revert:SetY(bot_bar:GetTall() * 0.5 - revert:GetTall() * 0.5)
    revert:SetIcon(esclib:GetMaterial("cross.png"))
    revert:SetIconColor(clr.button.discard)
    function revert:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.discard_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
    end
    function revert:DoClick()
        callback()
        pnl:Close()
    end
    
    local confirm = bot_bar:Add("esclib.button")
    confirm:SetSize(revert:GetWide(), revert:GetTall())
    confirm:SetX(revert:GetX() + revert:GetWide() + border)
    confirm:SetY(bot_bar:GetTall() * 0.5 - confirm:GetTall() * 0.5)
    confirm:SetText(esclib.addon:Translate("button_Confirm"))
    confirm:SetIcon(esclib:GetMaterial("true.png"))
    confirm:SetIconColor(clr.button.apply)
    function confirm:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
    end
    function confirm:DoClick()
        if istable(selected) then
            if table.IsEmpty(selected) then
                selected = nil
            else
                selected = table.ClearKeys(selected)
            end
        end
        callback(selected)
        pnl:Close()
    end
    
    local function Update()
        local filter = string.lower(textinput:GetValue())
        
        local has_results = false
        for k, name in ipairs(items_list) do
            if custom_filter then
                if isfunction(custom_filter) then
                    if not custom_filter(name, (filter or "")) then continue end
                end
            else
                if type(name) == "string" then
                    if not string.find(string.lower(name), filter) then continue end
                end
            end
            
            local player_panel = list:Add("DButton")
            player_panel:SetSize(scroll:GetWide() - list:GetBorder() * 2, scroll:GetTall() * 0.07)
            player_panel:SetText("")
            
            local font = esclib:AdaptiveFont("esclib", 24, 500)
            function player_panel:Paint(w, h)
                local active
                if selected ~= nil and max_selections then
                    active = selected[name]
                else
                    active = (selected == name)
                end
                
                if item_paint then
                    if isfunction(item_paint) then item_paint(self, w, h, name, active) end
                else
                    local hovered = self:IsHovered()
                    
                    draw.RoundedBox(0, 0, 0, w, h, hovered and clr.button.hover or clr.button.main)
                    if active then
                        draw.RoundedBox(0, 0, 0, 5, h, clr.button.apply)
                    end
                    
                    draw.SimpleText(name, font, w * 0.5, h * 0.5, hovered and clr.button.text_hover or clr.button.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            
            function player_panel:DoClick()
                if max_selections then
                    if selected[name] then
                        selected[name] = nil
                        cur_count = cur_count - 1
                        UpdateTitle()
                        return
                    end
                    
                    if cur_count < max_values then
                        selected[name] = name
                        cur_count = cur_count + 1
                    end
                else
                    selected = name
                    cur_count = 1
                    confirm:DoClick()
                end
                
                UpdateTitle()
            end
            has_results = true
        end
        
        local font = esclib:AdaptiveFont("esclib", 24, 500)
        if not has_results then
            local player_panel = list:Add("DPanel")
            player_panel:SetSize(scroll:GetWide(), scroll:GetTall() * 0.07)
            player_panel:SetText("")
            
            function player_panel:Paint(w, h)
                draw.SimpleText(esclib.addon:Translate("phrase_NoResults"), font, w * 0.5, h * 0.5, clr.button.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            
            return
        end
        
        timer.Simple(0, function()
            local tall = list:GetTall() + pnl.titlepanel:GetTall() + list:GetBorder()
            
            if textinput:IsVisible() then
                tall = tall + textinput:GetTall()
            end
            
            if top_bar:IsVisible() then
                tall = tall + top_bar:GetTall()
            end
            
            if bot_bar:IsVisible() then
                tall = tall + bot_bar:GetTall()
            end
            
            pnl:SetTall(math.min(tall, base_tall))
            pnl:Center()
        end)
    end
    
    Update()
    
    function textinput:OnChange()
        list:eClear()
        Update()
    end
    
    return pnl
end





