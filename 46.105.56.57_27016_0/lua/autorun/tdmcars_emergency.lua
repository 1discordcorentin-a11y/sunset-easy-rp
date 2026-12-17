-- oink.industries
-- lua source: lua/autorun/tdmcars_emergency.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "TDM Emergency"

local V = {
			Name = "Scania Firetruck", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Evermotion",
			Information = "A drivable Scania Firetruck by TheDanishMaster",
				Model = "models/tdmcars/trucks/scania_firetruck_v2.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/scaniafire.txt"
							}
			}
list.Set("Vehicles", "scaniafiretdm", V)

if !TaurusAddProps_List then TaurusAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","TaurusAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/tdmcars/emergency/for_taurus_13.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/tdmcars/emergency/for_taurus_13_extra.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")

        table.insert(TaurusAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "TaurusSyncChanges", function()
	if TaurusAddProps_List and (!TaurusSyncChanges_Timer or CurTime() >= TaurusSyncChanges_Timer) then
		for k, v in pairs(TaurusAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				TaurusAddProps_List[k] = nil
			end
		end
		TaurusSyncChanges_Timer = CurTime()+0.5
	end
end)



