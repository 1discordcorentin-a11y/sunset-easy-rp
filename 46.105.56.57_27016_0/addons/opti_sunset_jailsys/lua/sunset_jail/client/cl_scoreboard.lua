-- oink.industries
-- lua source: addons/opti_sunset_jailsys/lua/sunset_jail/client/cl_scoreboard.lua
--[[
    SunsetEasyRP - Jail System V2
    Scoreboard Integration (gms_escore2)
]]--

-- Attendre que escore2 soit charge
hook.Add("Initialize", "SJail:ScoreboardInit", function()
    timer.Simple(2, function()
        if not escore2 then return end
        
        -- Recupere la categorie admin existante ou en cree une
        local category = escore2:GetActionCategory("category_admin")
        if not category then return end
        
        -- Bouton Jail
        category:AddButton("action_sjail")
        :SetName("Jail")
        :SetIcon(Material("icon16/lock.png"))
        :SetColor(Color(255, 80, 80))
        :SetFunc(function(self, target, button_panel)
            if not IsValid(target) then return end
            SJail:OpenScoreboardJailMenu(target)
        end)
        :SetCheckFunc(function(self, target, ply)
            if ply == LocalPlayer() then return false end
            -- Verifie si le joueur local a le droit de jail
            local localPly = LocalPlayer()
            if not IsValid(localPly) then return false end
            
            local adminRanks = {
                ["modostg"] = true,
                ["modojnr"] = true,
                ["modo"] = true,
                ["modosnr"] = true,
                ["supermodo"] = true,
                ["chefmodo"] = true,
                ["adminjnr"] = true,
                ["admin"] = true,
                ["adminsnr"] = true,
                ["responsablestaff"] = true,
                ["superadmin"] = true
            }
            
            if adminRanks[localPly:GetUserGroup()] then return true end
            return false
        end)
        
        print("[SJail] Bouton scoreboard ajoute")
    end)
end)

-- Menu de jail depuis le scoreboard
function SJail:OpenScoreboardJailMenu(target)
    if not IsValid(target) then return end
    
    local scrW, scrH = ScrW(), ScrH()
    local w, h = 450, 350
    
    local frame = vgui.Create("DFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:ShowCloseButton(false)
    
    local targetName = target:Nick()
    local targetSteamID = target:SteamID()
    local targetSteamID64 = target:SteamID64()
    
    local blurMat = Material("pp/blurscreen")
    frame.Paint = function(s, pw, ph)
        -- Blur (material mis en cache, une seule passe)
        local x, y = s:LocalToScreen(0, 0)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(blurMat)
        blurMat:SetFloat("$blur", 6)
        blurMat:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
        
        draw.RoundedBox(8, 0, 0, pw, ph, Color(20, 25, 35, 250))
        draw.RoundedBox(0, 0, 0, pw, 50, Color(180, 60, 60, 255))
        
        -- Icon cadenas
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(Material("icon16/lock.png"))
        surface.DrawTexturedRect(15, 17, 16, 16)
        
        draw.SimpleText("METTRE EN JAIL", "DermaLarge", 40, 25, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Bouton fermer
    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(30, 30)
    closeBtn:SetPos(w - 40, 10)
    closeBtn:SetText("")
    closeBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 50, 50) or Color(100, 50, 50)
        draw.RoundedBox(4, 0, 0, bw, bh, col)
        draw.SimpleText("X", "DermaDefaultBold", bw/2, bh/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Close() end
    
    -- Panel infos joueur
    local infoPanel = vgui.Create("DPanel", frame)
    infoPanel:SetPos(15, 60)
    infoPanel:SetSize(w - 30, 60)
    infoPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(40, 45, 55, 200))
        
        -- Avatar
        draw.SimpleText(targetName, "DermaDefaultBold", 60, 15, Color(255, 255, 255), TEXT_ALIGN_LEFT)
        draw.SimpleText(targetSteamID, "DermaDefault", 60, 35, Color(150, 150, 150), TEXT_ALIGN_LEFT)
    end
    
    -- Avatar
    local avatar = vgui.Create("AvatarImage", infoPanel)
    avatar:SetSize(45, 45)
    avatar:SetPos(8, 8)
    avatar:SetSteamID(targetSteamID64, 64)
    
    -- Label Duree
    local durationLabel = vgui.Create("DLabel", frame)
    durationLabel:SetPos(15, 135)
    durationLabel:SetSize(w - 30, 20)
    durationLabel:SetText("Duree (en minutes)")
    durationLabel:SetTextColor(Color(200, 200, 200))
    durationLabel:SetFont("DermaDefaultBold")
    
    -- Input Duree
    local durationEntry = vgui.Create("DTextEntry", frame)
    durationEntry:SetPos(15, 155)
    durationEntry:SetSize(w - 30, 35)
    durationEntry:SetPlaceholderText("Ex: 5, 10, 30...")
    durationEntry:SetNumeric(true)
    durationEntry:SetFont("DermaDefault")
    durationEntry.Paint = function(s, pw, ph)
        draw.RoundedBox(4, 0, 0, pw, ph, Color(40, 45, 55, 255))
        s:DrawTextEntryText(Color(255, 255, 255), Color(100, 150, 255), Color(255, 255, 255))
    end
    
    -- Label Raison
    local reasonLabel = vgui.Create("DLabel", frame)
    reasonLabel:SetPos(15, 200)
    reasonLabel:SetSize(w - 30, 20)
    reasonLabel:SetText("Raison")
    reasonLabel:SetTextColor(Color(200, 200, 200))
    reasonLabel:SetFont("DermaDefaultBold")
    
    -- Input Raison
    local reasonEntry = vgui.Create("DTextEntry", frame)
    reasonEntry:SetPos(15, 220)
    reasonEntry:SetSize(w - 30, 35)
    reasonEntry:SetPlaceholderText("Raison de la sanction...")
    reasonEntry:SetFont("DermaDefault")
    reasonEntry.Paint = function(s, pw, ph)
        draw.RoundedBox(4, 0, 0, pw, ph, Color(40, 45, 55, 255))
        s:DrawTextEntryText(Color(255, 255, 255), Color(100, 150, 255), Color(255, 255, 255))
    end
    
    -- Bouton Envoyer en Jail
    local jailBtn = vgui.Create("DButton", frame)
    jailBtn:SetPos(15, h - 60)
    jailBtn:SetSize(w - 30, 45)
    jailBtn:SetText("")
    jailBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 80, 80) or Color(150, 60, 60)
        if s:IsDown() then col = Color(120, 40, 40) end
        draw.RoundedBox(6, 0, 0, bw, bh, col)
        
        -- Icon cadenas
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(Material("icon16/lock.png"))
        surface.DrawTexturedRect(bw/2 - 60, bh/2 - 8, 16, 16)
        
        draw.SimpleText("ENVOYER EN JAIL", "DermaDefaultBold", bw/2 - 35, bh/2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    jailBtn.DoClick = function()
        local duration = tonumber(durationEntry:GetValue())
        local reason = reasonEntry:GetValue()
        
        if not duration or duration <= 0 then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une duree valide !", NOTIFY_ERROR, 3)
            return
        end
        
        if not reason or reason == "" then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une raison !", NOTIFY_ERROR, 3)
            return
        end
        
        -- Envoie au serveur
        net.Start("SJail:JailPlayer")
        net.WriteString(targetSteamID)
        net.WriteUInt(duration, 16)
        net.WriteString(reason)
        net.SendToServer()
        
        surface.PlaySound("buttons/button14.wav")
        frame:Close()
        
        -- Ferme le scoreboard si ouvert
        if escore2 and escore2.Close then
            escore2:Close()
        end
    end
end

print("[SJail] cl_scoreboard.lua charge")

