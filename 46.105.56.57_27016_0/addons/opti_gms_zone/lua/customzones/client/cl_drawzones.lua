-- oink.industries
-- lua source: addons/opti_gms_zone/lua/customzones/client/cl_drawzones.lua
// Multiple Customizable Zone Areas
// The Commander

--[[
	This bit of code is what draws the zone boundary boxes
]]--

local beam_text = Material("cable/blue_elec")

hook.Add("PostDrawOpaqueRenderables", "drawZones", function( a, b )
	if LocalPlayer():GetInfoNum( "cz_showzones", 0 ) ~= 1 then return end
	if not LocalPlayer():IsSuperAdmin() then return end
	for k, v in pairs( Zones ) do
		local test
		local test2
		if v.StartVector.y > v.EndVector.y then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z

		cam.Start3D()
			render.SetMaterial( beam_text )
			render.DrawBeam( Vector(x, y, z), Vector(x2, y, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y, z), Vector(x2, y2, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y2, z), Vector(x, y2, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y2, z), Vector(x, y, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y, z2), Vector(x2, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y, z2), Vector(x2, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y2, z2), Vector(x, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y2, z2), Vector(x, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y2, z), Vector(x, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y2, z), Vector(x2, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y, z), Vector(x, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y, z), Vector(x2, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
		cam.End3D()
		
		--Top
		if v.StartVector.z > v.EndVector.z then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		
		local ang = Angle(0,180,0)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x2,y,z2), ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, y2-y, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (y2-y) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Bottom		
		local ang = Angle(180,180,0)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(test, ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, y2-y, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (y2-y) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 1
		if v.StartVector.x > v.EndVector.x then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,90,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x2,y,z2), ang, 1)
			draw.RoundedBox( 0, 0, 0, y2-y, z2-z, col )
			draw.SimpleText( k, "ZoneWallText", (y2-y) / 2, (z2-z) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 2
		if v.StartVector.x > v.EndVector.x then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,-90,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x,y2,z2), ang, 1)
			draw.RoundedBox( 0, 0, 0, y2-y, z2-z, col )
			draw.SimpleText( k, "ZoneWallText", (y2-y) / 2, (z2-z) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 3
		if v.StartVector.y > v.EndVector.y then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,180,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x2,y2,z), ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, z-z2, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (z-z2) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 4
		if v.StartVector.y > v.EndVector.y then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,0,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x,y,z), ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, z-z2, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (z-z2) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
	end
end )
