-- oink.industries
-- lua source: addons/gms_realistic_cardealer/lua/realistic_cardealer/vgui/cl_toggle.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function PANEL:Init()
    self:SetSize(RCD.ScrW*0.023, RCD.ScrH*0.019)
    self:SetText("")
    self.RCDLerp = 0
    self.RCDActivate = true
    self.RCDLerpColor = RCD.Colors["purple"]
    self.RCDCanChange = true
end

function PANEL:ChangeStatut(bool)
    self.RCDActivate = bool
end

function PANEL:GetStatut()
    return self.RCDActivate
end

function PANEL:CanChange(bool)
    self.RCDCanChange = bool
end

function PANEL:Paint(w,h)
    self.RCDLerp = Lerp(FrameTime()*5, self.RCDLerp, (self.RCDActivate and w*0.44 or 0))
    self.RCDLerpColor = RCD.LerpColor(FrameTime()*5, self.RCDLerpColor, (self.RCDActivate && self.RCDCanChange and RCD.Colors["purple"] or RCD.Colors["grey"]))

    RCD.DrawElipse(0, 0, w, h, self.RCDLerpColor, false, false)
    RCD.DrawCircle(w*0.28 + self.RCDLerp, h*0.5, h*0.4, 0, 360, RCD.Colors["white"])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function PANEL:DoClick()
    if not self.RCDCanChange then return end

    self.RCDActivate = !self.RCDActivate
    self:OnChange()
end

derma.DefineControl("RCD:Toggle", "RCD Toggle", PANEL, "DButton")

