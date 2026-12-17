-- oink.industries
-- lua source: addons/gms_police/lua/realistic_police/client/cl_rpt_firefox.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

function Realistic_Police.FireFox(RPTFrame)
    -- Client 32 bits (SunsetUI) : pas de navigateur dans le jeu (mémoire ->
    -- crash), la page s'ouvre dans l'overlay Steam
    if SunsetUI and SunsetUI.UseLua() then
        gui.OpenURL("https://www.google.com/")
        return
    end

    local RpRespX, RpRespY = ScrW(), ScrH()

    local RPTValue = 100
    local RPTTarget = 300
    local speed = 4

    local RPTMenu = vgui.Create("DFrame", RPTFrame)
	RPTMenu:SetSize(RpRespX*0.794, RpRespY*0.8)
    RPTMenu:SetPos(0, 0)
	RPTMenu:ShowCloseButton(false)
	RPTMenu:SetDraggable(false)
	RPTMenu:SetTitle("")
    RPTMenu.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime(), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.05 )
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

    local html = vgui.Create("DHTML", RPTMenu)
    html:Dock(FILL)
    html:OpenURL("https://www.google.com/")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    local RPTClose = vgui.Create("DButton", RPTMenu)
    RPTClose:SetSize(RpRespX*0.0295, RpRespY*0.025)
    RPTClose:SetPos(RPTMenu:GetWide()*0.96, RPTMenu:GetTall()*0.005)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTMenu:Remove()
        Realistic_Police.Clic()
    end   
end 

