-- oink.industries
-- lua source: addons/opti_gms_radio/lua/realistic_radio/client/cl_notify.lua
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Kobralost = Kobralost or {}
Kobralost.NotifyTable = Kobralost.NotifyTable or {}

local CoolDownnNotify
function Realistic_Radio.Notify(msg, time)
    CoolDownnNotify = CoolDownnNotify or 0 
    if CoolDownnNotify > CurTime() then return end 
    CoolDownnNotify = CurTime() + 1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a59a3970488bac3bd43388fec9e24ff10127285ef5869fe412c4af20a8cbe6e9
    
    if Realistic_Radio.UseCustomNotify then
        Kobralost.NotifyTable[#Kobralost.NotifyTable + 1] = {
            ["Message"] = msg,
            ["Time"] = CurTime() + time, 
            ["Color1"] = Realistic_Radio.Colors["black41200"], 
            ["Color2"] = Realistic_Radio.Colors["blue41200"], 
            ["Material"] = "rdo_materials/walkie_talkie_icon.png", 
            ["Font"] = "rdo_font_10",
        }
    else
        notification.AddLegacy(msg, 1, 5)
    end
end 

local tNotifyMats = {} -- SUNSET PERF 24/09/2026 : cache des Material() des notifications
hook.Add("DrawOverlay", "RDO:DrawOverlayNotify", function()
    if Kobralost.NotifyTable && #Kobralost.NotifyTable > 0 then 
        for k,v in pairs(Kobralost.NotifyTable) do 
            if not isnumber(v.RLerp) then v.RLerp = -(ScrW()*0.25 + #v.Message*ScrW()*0.0057) end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

            if v.Time > CurTime() then 
                v.RLerp = math.Round(Lerp(3*FrameTime(), v.RLerp, ScrW()*0.03))
            else 
                v.RLerp = math.Round(Lerp(3*FrameTime(), v.RLerp, -(ScrW()*0.25 + #v.Message*ScrW()*0.0057+ScrW()*0.032)))
                if v.RLerp < -(ScrW()*0.1 + #v.Message*ScrW()*0.0057+ScrW()*0.032) then Kobralost.NotifyTable[k] = nil Kobralost.NotifyTable = table.ClearKeys( Kobralost.NotifyTable ) end 
            end 
            
            draw.RoundedBox(4, v.RLerp, (ScrH()*0.055*k)-ScrH()*0.038, #v.Message*ScrW()*0.0055+ScrW()*0.032, ScrH()*0.043, v.Color1)
            draw.RoundedBox(4, v.RLerp, (ScrH()*0.055*k)-ScrH()*0.038, ScrH()*0.043, ScrH()*0.043, v.Color2)

            surface.SetDrawColor( Realistic_Radio.Colors["white240"] )
            -- SUNSET PERF 24/09/2026 : Material() mis en cache par chemin au lieu d'un appel par frame
            local mNotify = tNotifyMats[v.Material]
            if not mNotify then
                mNotify = Material(v.Material)
                tNotifyMats[v.Material] = mNotify
            end
            surface.SetMaterial(mNotify)
		    surface.DrawTexturedRect( v.RLerp + ScrW()*0.001, (ScrH()*0.055*k)-ScrH()*0.0365, ScrH()*0.04, ScrH()*0.04 )

            draw.SimpleText(v.Message, v.Font, v.RLerp+ScrW()*0.03, (ScrH()*0.055*k) + ScrH()*0.043/2-ScrH()*0.038, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end 
    end 
end ) 

net.Receive("Kobralost:Notifications", function()
    local TableNotify = net.ReadTable()
    Realistic_Radio.Notify(TableNotify["message"], TableNotify["time"])
end) 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3638529714206fd31e200ece9c1de1801c0b5820211321d71fe94ae938b9f28a

