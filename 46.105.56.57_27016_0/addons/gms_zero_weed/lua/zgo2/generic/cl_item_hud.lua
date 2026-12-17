-- oink.industries
-- lua source: addons/gms_zero_weed/lua/zgo2/generic/cl_item_hud.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.HUD = zgo2.HUD or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function zgo2.HUD.Draw(ent,func,scale)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	local height = ((ent:OBBMaxs().z + ent:OBBMins().z) / 2) + 10
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	cam.Start3D2D(ent:LocalToWorld(ent:OBBCenter()) + Vector(0, 0, height + 1 * math.sin(CurTime() * 2)), zclib.HUD.GetLookAngles(),scale or 0.1)
		pcall(func)
	cam.End3D2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

