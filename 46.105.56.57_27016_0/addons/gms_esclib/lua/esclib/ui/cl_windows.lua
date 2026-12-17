-- oink.industries
-- lua source: addons/gms_esclib/lua/esclib/ui/cl_windows.lua
-- esclib Windows
-- Popup windows and dialogs

local esclib = esclib
local clamp = math.Clamp
local TimeFraction = math.TimeFraction
local random = math.random

---------------------
-- QUICK WINDOWS --
---------------------

---Generate background clicker panel
---@param key_input boolean|nil
---@param disable_anim boolean|nil
---@return Panel
function esclib:GenerateBGClicker(key_input, disable_anim)
    local clr = esclib.addon:GetColors()
    
    local uid = tostring(SysTime()):gsub("%.", "_")
    local hook_id = "esclib.bg_clicker_" .. uid
    
    local scrw, scrh = esclib.scrw, esclib.scrh
    local bg = vgui.Create("EditablePanel")
    bg:SetSize(scrw, scrh)
    bg:MakePopup()
    bg:SetKeyboardInputEnabled(key_input or false)
    bg:SetAlpha(0)
    if not disable_anim then
        bg:AlphaTo(255, 0.1)
    end
    bg:SetZPos(102)
    
    function bg:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, clr.background.col)
    end
    
    function bg:Close()
        if self.OnClose then self:OnClose() end
        if not disable_anim then
            self:AlphaTo(0, esclib.addon:GetVar("animtime") or 0.01, 0, function()
                self:Remove()
            end)
        else
            self:Remove()
        end
        
        hook.Remove("OnPauseMenuShow", hook_id)
    end
    
    function bg:OnMousePressed(key)
        self:Close()
    end
    
    function bg:OnKeyCodePressed(key)
        if (key == KEY_F4) or (key == KEY_ESCAPE) then
            self:Close()
        end
    end
    
    hook.Add("OnPauseMenuShow", hook_id, function()
        if not IsValid(bg) then
            hook.Remove("OnPauseMenuShow", hook_id)
            return
        end
        
        bg:Close()
        hook.Remove("OnPauseMenuShow", hook_id)
        return false
    end)
    
    return bg
end

---Generate popup window with background
---@param key_input boolean|nil
---@return Panel
function esclib:GeneratePopWindow(key_input)
    self.ready2close = false
    
    local clr = esclib.addon:GetColors()
    
    local scrw, scrh = esclib.scrw, esclib.scrh
    local bg = self:GenerateBGClicker(key_input)
    
    local pnl = vgui.Create("esclib.frame", bg)
    pnl.bg = bg
    pnl:SetSize(scrw * 0.3, scrh * 0.2)
    pnl:Center()
    
    function pnl:OnRemove()
        bg:Remove()
    end
    
    function pnl:Close()
        bg:Close()
    end
    
    return pnl
end

---Text input window
---@param title string
---@param text string
---@param is_multiline boolean
---@param is_numeric boolean
---@param callback function
---@param custom_check function|nil
---@param try_language string|nil
---@return Panel
function esclib:TextInputWindow(title, text, is_multiline, is_numeric, callback, custom_check, try_language)
    local wide = esclib.scrw * 0.35
    local tall = 0
    if is_numeric then is_multiline = false end
    local font = esclib:AdaptiveFont("esclib", 20, 500)
    local multiline_data = esclib.text:Multiline(text, font, wide)
    local font_height = draw.GetFontHeight(font)
    local clr = esclib.addon:GetColors()
    
    local pnl = self:GeneratePopWindow()
    pnl:SetTitle(title)
    pnl:SetSize(wide, esclib.scrh * 0.3)
    pnl:Center()
    pnl:SetRoundSize(8)
    pnl:SetGradientColor(clr.frame.bg)
    pnl:SetColorThink(true)
    pnl:SetAutoRestoreColor(true)
    local content = pnl:GetContent()
    
    local lbl = content:Add("DPanel")
    lbl:SetSize(wide, multiline_data.height + 5)
    lbl:Dock(TOP)
    lbl:DockMargin(0, 10, 0, 0)
    function lbl:Paint(w, h)
        esclib.text:DrawMultiline(multiline_data, w * 0.5, 0, clr.frame.text, TEXT_ALIGN_CENTER)
    end
    tall = tall + lbl:GetTall() + 20
    
    local offset = 10
    local input_base = content:Add("DPanel")
    if not is_multiline then
        input_base:SetSize(wide - offset * 2, font_height + offset + 4)
    else
        input_base:SetSize(wide - offset * 2, font_height * 2 + offset + 4)
    end
    input_base:Dock(TOP)
    input_base:DockMargin(10, 5, 10, 5)
    function input_base:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, clr.frame.accent)
    end
    
    local textinput = input_base:Add("DTextEntry")
    textinput:Dock(FILL)
    textinput:DockMargin(5, 5, 5, 5)
    textinput:SetFont(font)
    textinput:SetTextColor(clr.frame.text)
    if is_multiline then
        textinput:SetMultiline(true)
        textinput:SetVerticalScrollbarEnabled(true)
    end
    
    tall = tall + input_base:GetTall() + 10
    
    if is_numeric then
        textinput:SetPlaceholderText("500")
        textinput:SetNumeric(true)
        function textinput:AllowInput(str)
            local disallow = true
            local text = self:GetText()
            
            if string.find(str, "%d") or (str == ".") then
                if string.find(text, "%.") then
                    return str == "."
                end
                disallow = false
            end
            
            return disallow
        end
    end
    
    function textinput:Paint(w, h)
        local textcol = self:GetTextColor()
        self:DrawTextEntryText(textcol, clr.frame.text_hover, textcol)
    end
    
    function textinput:OnGetFocus()
        pnl.bg:SetKeyboardInputEnabled(true)
    end
    
    function textinput:OnLoseFocus()
        pnl.bg:SetKeyboardInputEnabled(false)
    end
    
    function textinput:Shake()
        local x = input_base:GetX()
        local copy_clr = table.Copy(self:GetTextColor())
        local anim = self:NewAnimation(0.2, 0, -1, function(anim, pnl)
            input_base:SetX(x)
            self:SetTextColor(copy_clr)
            input_base:Dock(TOP)
        end)
        
        anim.Think = function(anim, pnl, fraction)
            local sin_v = math.sin(Lerp(fraction, -math.pi, math.pi))
            copy_clr.g = clamp(copy_clr.g + sin_v * 50, 0, 255)
            copy_clr.b = clamp(copy_clr.b + sin_v * 50, 0, 255)
            pnl:SetTextColor(copy_clr)
            input_base:SetPos(x + sin_v * 10, input_base:GetY())
        end
    end
    
    function textinput:OnEnter(text)
        if isfunction(custom_check) then
            local check_result = custom_check(text)
            if check_result then
                self:Shake()
                return
            end
        end
        if is_numeric then
            callback(self:GetFloat() or 0)
        else
            callback(text)
        end
        pnl:Close()
    end
    
    local buttonlist = content:Add("DPanel")
    buttonlist:SetSize(content:GetWide(), content:GetTall() * 0.15)
    buttonlist:Dock(BOTTOM)
    buttonlist:DockMargin(0, 10, 0, 10)
    buttonlist.Paint = nil
    
    tall = tall + content:GetTall() * 0.18 + 40
    
    local border = 25
    local revert = buttonlist:Add("esclib.button")
    revert:SetText(esclib.addon:Translate("button_Discard", try_language))
    revert:SetSize(buttonlist:GetWide() * 0.5 - border, buttonlist:GetTall())
    revert:SetX(border * 0.5)
    revert:SetIcon(esclib:GetMaterial("cross.png"))
    revert:SetIconColor(clr.button.discard)
    function revert:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.discard_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.discard_hover) end
    end
    function revert:DoClick()
        pnl:Close()
    end
    
    local confirm = buttonlist:Add("esclib.button")
    confirm:SetSize(revert:GetWide(), revert:GetTall())
    confirm:SetX(revert:GetX() + revert:GetWide() + border)
    confirm:SetText(esclib.addon:Translate("button_Confirm", try_language))
    confirm:SetIcon(esclib:GetMaterial("true.png"))
    confirm:SetIconColor(clr.button.apply)
    function confirm:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.apply_hover) end
    end
    function confirm:DoClick()
        textinput:OnEnter(textinput:GetText())
    end
    
    pnl:SetTall(tall)
    
    return textinput
end

---Confirmation dialog
---@param title string
---@param text string
---@param callback function
function esclib:ConfirmWindow(title, text, callback)
    local clr = esclib.addon:GetColors()
    local font = esclib:AdaptiveFont("esclib", 20, 500)
    
    local pnl = self:GeneratePopWindow(false)
    pnl:SetTitle(title)
    pnl:SetSize(esclib:AdaptiveSize(500), esclib:AdaptiveSize(150))
    pnl:Center()
    pnl:SetRoundSize(8)
    pnl:SetGradientColor(clr.frame.bg)
    pnl:SetColorThink(true)
    pnl:SetAutoRestoreColor(true)
    local content = pnl:GetContent()
    local tall = 0
    local border = 8
    local answered = false
    
    function pnl:OnRemove()
        if not answered then callback(false) end
    end
    
    if text ~= "" then
        local multiline_data = esclib.text:Multiline(text, font, content:GetWide())
        local lbl = content:Add("DPanel")
        lbl:SetSize(content:GetWide(), multiline_data.height + border)
        function lbl:Paint(w, h)
            esclib.text:DrawMultiline(multiline_data, w * 0.5, border, clr.frame.text, TEXT_ALIGN_CENTER)
        end
        tall = tall + lbl:GetTall()
    end
    
    tall = tall + pnl.titlepanel:GetTall() + border * 2
    
    local buttonlist = content:Add("DPanel")
    buttonlist:SetSize(content:GetWide(), content:GetTall() * 0.4)
    buttonlist:Dock(BOTTOM)
    buttonlist:DockMargin(border, 0, border, border)
    buttonlist.Paint = nil
    
    tall = tall + buttonlist:GetTall()
    
    local revert = buttonlist:Add("esclib.button")
    revert:SetText(esclib.addon:Translate("button_Discard"))
    revert:SetSize(buttonlist:GetWide() * 0.5 - border, buttonlist:GetTall())
    revert:SetIcon(esclib:GetMaterial("cross.png"))
    revert:SetIconColor(clr.button.discard)
    revert:Dock(LEFT)
    revert:DockMargin(0, 0, border, 0)
    function revert:DoClick()
        answered = true
        callback(false)
        pnl:Close()
    end
    function revert:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.discard_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.discard_hover) end
    end
    
    local confirm = buttonlist:Add("esclib.button")
    confirm:SetSize(revert:GetWide() - border, revert:GetTall())
    confirm:SetX(revert:GetX() + revert:GetWide())
    confirm:SetText(esclib.addon:Translate("button_Confirm"))
    confirm:SetIcon(esclib:GetMaterial("true.png"))
    confirm:SetIconColor(clr.button.apply)
    confirm:Dock(LEFT)
    function confirm:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.apply_hover) end
    end
    
    function confirm:DoClick()
        answered = true
        callback(true)
        pnl:Close()
    end
    
    pnl:SetTall(tall)
end

---Player selection window
---@param title string
---@param multi boolean|number
---@param hide_self boolean
---@param callback function
---@param custom_filter function|nil
function esclib:PlayerSelectWindow(title, multi, hide_self, callback, custom_filter)
    local player_list = player.GetAll()
    table.sort(player_list, function(a, b) return a:Nick() < b:Nick() end)
    
    local filter_func = function(ply, filter)
        if not IsValid(ply) then return false end
        if hide_self then
            if ply:Name() == LocalPlayer():Name() then return false end
        end
        
        local res = false
        
        if ply.Name then
            res = string.find(string.lower(ply:Name()), filter)
        else
            res = (filter == "")
        end
        
        if custom_filter then
            if isfunction(custom_filter) then
                if not custom_filter(ply) then res = false end
            end
        end
        
        return res
    end
    
    local font = esclib:AdaptiveFont("esclib", 24, 500)
    local player_paint = function(self, w, h, ply, active)
        local hovered = self:IsHovered()
        local clr = esclib.addon:GetColors()
        
        draw.RoundedBox(8, 0, 0, w, h, (hovered or active) and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        
        draw.SimpleText(ply:Name(), font, 15, h * 0.5, hovered and clr.button.text_hover or clr.button.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        if DarkRP then
            local jobclr = team.GetColor(ply:Team()) or color_white
            draw.SimpleText(ply:getDarkRPVar("job"), font, w - 15, h * 0.5, jobclr, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    
    local return_result = function(result)
        callback(result)
    end
    
    esclib:ChoiceMenu(title, player_list, multi, player_paint, return_result, filter_func, true)
end

---Create animation without panel
---@param length number
---@param delay number|nil
---@param ease number|nil
---@param onend function|nil
---@param think_fn function
---@return function Cancel function
function esclib:NewAnimation(length, delay, ease, onend, think_fn)
    ease = ease or -1
    delay = delay or 0
    
    local systime = SysTime()
    local starttime, endtime = systime + delay, systime + delay + length
    local h_name = "esclib.animation." .. starttime .. "." .. endtime .. "." .. random(-1000, 1000)
    local fraction, frac
    
    hook.Add("Think", h_name, function()
        systime = SysTime()
        if starttime > systime then return end
        
        fraction = clamp(TimeFraction(starttime, endtime, systime), 0, 1)
        
        if ease < 0 then
            frac = fraction ^ (1 - fraction - 0.5)
        elseif ease > 0 and ease < 1 then
            frac = 1 - (1 - fraction) ^ (1 / ease)
        end
        
        if fraction == 1 or think_fn(frac) then
            if onend then onend() end
            hook.Remove("Think", h_name)
        end
    end)
    
    return function()
        if onend then onend() end
        hook.Remove("Think", h_name)
    end
end





