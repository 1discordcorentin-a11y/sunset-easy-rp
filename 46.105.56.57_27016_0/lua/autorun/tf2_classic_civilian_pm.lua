-- oink.industries
-- lua source: lua/autorun/tf2_classic_civilian_pm.lua
// Civilian (TF2 Classic) - Maygik
player_manager.AddValidModel( "Civilian (TF2 Classic)", "models/player/tf2_classic/civilian_pm.mdl" )
player_manager.AddValidHands( "Civilian (TF2 Classic)", "models/player/tf2_classic/civilian_arms.mdl", 0, "00000000" )




if CLIENT then
    local function Viewmodel( vm, ply, weapon )
        if ply:GetModel() == "models/player/tf2_classic/civilian_pm.mdl" then
		
            local skin = ply:GetSkin()
			
			
            local sfmhands = ply:GetBodygroup( 2 )
			
			
            local c_hands = ply:GetHands()
            if ( weapon.UseHands or !weapon:IsScripted() ) then
                if ( IsValid( c_hands ) ) then
				
                    c_hands:SetSkin( skin )
					
                    c_hands:SetBodygroup( 1 , sfmhands )
					
					
                end
            end
        end
    end
    hook.Add( "PostDrawViewModel", "tf2_classic_civilian_arms", Viewmodel )
end


