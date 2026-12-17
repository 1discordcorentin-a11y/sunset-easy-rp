-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/ui/panels/cl_askbox.lua

local IsValid = IsValid
local ScrW = ScrW
local ScrH = ScrH
local vgui = vgui
local select = select
local draw = draw

local PANEL = {}
local oldAskBox
local black

function PANEL:Init()
    black = ashop.GetColor('entryColor')
    if oldAskBox and IsValid(oldAskBox) then
        oldAskBox:Remove()
    end

    local w = ScrW()*0.35

    self:SetSize(w, ScrH()*0.13)
    self:Center()
    self:DockPadding(w * 0.03, w * 0.03, w * 0.03, w * 0.03)

    local title = vgui.Create("DLabel", self)
    title:SetFont("ashop_30_600")
    title:SetText("Sans titre")
    title:Dock(TOP)
    title:SetTall(select(2, title:GetContentSize()))
    title:SetContentAlignment(5)
    title:SetTextColor(color_white)

    self.title = title

    local title2 = vgui.Create("DLabel", self)
    title2:SetFont("ashop_16")
    title2:SetText("")
    title2:SetContentAlignment(5)
    title2:Dock(TOP)
    title2:SetTall(select(2, title:GetContentSize()))
    title2:SetTextColor(color_white)
    self.desc = title2

    local container = vgui.Create("EditablePanel", self)
    container:Dock(BOTTOM)
    container:SetTall(draw.GetFontHeight("ashop_14_600") + 20)

    local buttonValid = vgui.Create("DButton", container)
    buttonValid:Dock(RIGHT)
    buttonValid:DockMargin(10, 0, 0, 0)
    buttonValid:SetWide(self:GetWide()/2 - RX(25))
    buttonValid:SetFont("ashop_14_600")
    buttonValid:SetText("Accepter")
    buttonValid.oldPaint = buttonValid.Paint
    buttonValid.color = Color(17, 158, 104, 200)
    ashop.ui.WhiteHover(buttonValid, 200)

    function buttonValid:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, buttonValid.color)
    end

    self.acceptButton = buttonValid

    local buttonCancel = vgui.Create("DButton", container)
    buttonCancel:Dock(LEFT)
    buttonCancel:SetWide(self:GetWide()/2 - RX(25))
    buttonCancel:SetFont("ashop_14_600")
    buttonCancel:SetText("Annuler")
    ashop.ui.WhiteHover(buttonCancel, 200)
    
    function buttonCancel:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(168, 19, 19, 200))
    end

    local oldSelf = self
    function buttonCancel:DoClick()
        local a = oldSelf.OnRefuse
        ashop.menu:PopFocus()
        oldSelf.cleanedFocus = true
        oldSelf:Remove()

        if a then
            a()
        end
    end

    self.cancelButton = buttonCancel
    
    function buttonValid:DoClick()
        local a = oldSelf.OnAccept
        ashop.menu:PopFocus()
        oldSelf.cleanedFocus = true
        oldSelf:Remove()

        if a then
            a()
        end
    end

    oldAskBox = self
    ashop.menu:PushFocus(self)
end

function PANEL:Paint(w, h)
    draw.RoundedBox(ashop.Config.round, 0, 0, w, h, black)
end

function PANEL:OnRemove()
    if !self.cleanedFocus then
        ashop.menu:PopFocus()
    end
end

function PANEL:OnAccept()
end

vgui.Register("ashop_AskBox", PANEL, "EditablePanel")
