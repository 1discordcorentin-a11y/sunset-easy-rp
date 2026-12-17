-- oink.industries
-- lua source: lua/autorun/gt350r_sgm.lua
local Category = "SGM Cars"

local V = {
				// Required information
				Name =	"2016 Ford Mustang Shelby GT350R",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "SentryGunMan",
				Information = "vroom vroom",
				Model =	"models/sentry/gt350r.mdl",
 
                                           

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/sentry/gt350r.txt"
					    }
}

list.Set( "Vehicles", "gt350r_sgm", V )

if !SHELBYGT350RSGMAddProps_List then SHELBYGT350RSGMAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","SHELBYGT350RSGMAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/sentry/gt350r.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/sentry/gt350r_engine.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
		prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
		prop1:Fire("SetParentAttachment","vehicle_engine")
	
        table.insert(SHELBYGT350RSGMAddProps_List, {vehicle, prop1})
        // Ensure that things are removed
        vehicle:CallOnRemove( "RemoveProps", function( vehicle, prop1 )
            if IsValid(prop1) then
                prop1:Remove()
            end
        end, prop1 )
        prop1:CallOnRemove( "RemoveParent", function( prop1, vehicle )
            if IsValid(vehicle) then
            vehicle:Remove()
            end
        end, vehicle)
    end
end)
// Yes, freemmaann did code this 
hook.Add("Think", "SHELBYGT350RSGMSyncChanges", function()
	if SHELBYGT350RSGMAddProps_List and (!SHELBYGT350RSGMSyncChanges_Timer or CurTime() >= SHELBYGT350RSGMSyncChanges_Timer) then
		for k, v in pairs(SHELBYGT350RSGMAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				SHELBYGT350RSGMAddProps_List[k] = nil
			end
		end
		SHELBYGT350RSGMSyncChanges_Timer = CurTime()+0.5
	end
end)

