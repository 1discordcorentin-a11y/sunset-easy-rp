-- oink.industries
-- lua source: addons/opti_sunseteasy_blackseller/lua/mkbseller/client/cl_interfaces.lua
-- Open the main menu
function MKBSeller:OpenMainMenu(bNoAnim)

    bNoAnim = bNoAnim or false
    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Marchand noir")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vMainMenu = vFrame

    local vScrollPanel = vgui.Create("DScrollPanel", vFrame)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(5), RY(5), RX(5), RY(15))
    vScrollPanel:GetVBar():SetWide(0)

    local vIconLayout = vgui.Create("DIconLayout", vScrollPanel)
    vIconLayout:Dock(FILL)
    vIconLayout:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vIconLayout:SetSpaceX(RX(10))
    vIconLayout:SetSpaceY(RY(10))

    -- Hoist everything constant out of the per-frame Paint() callbacks below:
    -- colors, fonts and scaled pixel sizes never change while the menu is open,
    -- so resolving them once avoids a string-format + several table lookups on
    -- every single frame, for every weapon panel.
    local cBlueBg2  = MKBSeller:GetColor("blue_bg2")
    local cBlueBg3  = MKBSeller:GetColor("blue_bg3")
    local cGreenBg4 = MKBSeller:GetColor("green_bg4")
    local cRedBg5   = MKBSeller:GetColor("red_bg5")

    local fTitle    = MKBSeller:Font("Bold", 18)
    local fBtnHover = MKBSeller:Font("Bold", 16)
    local fBtnIdle  = MKBSeller:Font("Medium", 16)

    local pPad15X = RX(15)
    local pPad15Y = RY(15)
    local pW30    = RX(30)
    local pH100   = RY(100)
    local pY135   = RY(135)

    for i, t in ipairs(MKBSeller.Config.WeaponsConfig) do

        local tWeaponInfos = MKBSeller:GetWeaponInfos(t.sWeaponClass) or {PrintName = "Inconnu"}

        -- The price never changes, so format the money string once instead of
        -- rebuilding it every frame inside the button's Paint().
        local sBuyText = ("Acheter (%s)"):format(DarkRP.formatMoney(t.iWeaponPrice))
        local sWeaponClass = t.sWeaponClass
        local sPrintName = tWeaponInfos.PrintName

        local vWeaponPanel = vgui.Create("DPanel", vIconLayout)
        vWeaponPanel:SetSize(RX(150), RY(205))
        function vWeaponPanel:Paint(w, h)

            draw.RoundedBox(0, 0, 0, w, h, cBlueBg2)
            draw.RoundedBox(0, pPad15X, pPad15Y, w - pW30, pH100, cBlueBg3)

            draw.SimpleText(sPrintName, fTitle, w / 2, pY135, color_white, 1, 1)

        end

        local vWeaponModel = vgui.Create("SpawnIcon", vWeaponPanel)
        vWeaponModel:SetSize(RX(130), RY(70))
        vWeaponModel:SetPos(RX(10), RY(25))
        vWeaponModel:SetModel(tWeaponInfos.WorldModel or "models/weapons/w_pist_deagle.mdl")
        vWeaponModel:SetTooltip(false)
        vWeaponModel.PaintOver = nil

        local vBuy = vgui.Create("DButton", vWeaponPanel)
        vBuy:SetSize(vWeaponPanel:GetWide() - RX(30), RY(30))
        vBuy:SetPos(RX(15), vWeaponPanel:GetTall() - RY(45))
        vBuy:SetText("")
        function vBuy:Paint(w, h)

            local pLocalPlayer = LocalPlayer()
            local bCanAfford = pLocalPlayer:canAfford(t.iWeaponPrice)

            draw.RoundedBox(0, 0, 0, w, h, (bCanAfford and cGreenBg4 or cRedBg5))
            draw.SimpleText((pLocalPlayer:HasWeapon(sWeaponClass) and "Achetée" or sBuyText), (self:IsHovered() and fBtnHover or fBtnIdle), w / 2, h / 2, color_white, 1, 1)

        end
        function vBuy:DoClick()

            if LocalPlayer():HasWeapon(sWeaponClass) then return end

            net.Start("MKBSeller:ActionsMenu")
                net.WriteUInt(1, 8)
                net.WriteUInt(i, 8)
            net.SendToServer()

        end

    end


end

