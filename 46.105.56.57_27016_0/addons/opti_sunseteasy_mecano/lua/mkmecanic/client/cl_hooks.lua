-- oink.industries
-- lua source: addons/opti_sunseteasy_mecano/lua/mkmecanic/client/cl_hooks.lua
-- Local aliases for fast lookups inside render loops
local RX, RY = MKMecanic.RX, MKMecanic.RY

-- Pre-built font names so we don't reformat/lookup a font every frame
local fHealthFont  = MKMecanic:Font3D2D("Bold", 220)

-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKMecanic:OnScreenSizeChanged", function()

	MKMecanic.ScrW = ScrW()
	MKMecanic.ScrH = ScrH()

	MKMecanic.tRegistedFonts = {}

	-- Rebuild the cached font names for the new resolution
	fHealthFont  = MKMecanic:Font3D2D("Bold", 220)

end)

-- Shared early-out: returns the local player only if he is a mechanic
-- currently holding the wrench, nil otherwise.
local function GetActiveMecanic()

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	local eActiveWeapon = ply:GetActiveWeapon()
	if not IsValid(eActiveWeapon) or eActiveWeapon:GetClass() ~= "mkmecanic_wrench" then return end
	if not MKMecanic.Config.MechanicsJobs[team.GetName(ply:Team())] then return end

	return ply

end

-- Reparation en cours : style "Epure" du serveur (13/12/2026), un titre, le
-- pourcentage et une barre fine sous le viseur (outil Sunset.Epure.Action de la lib)
local fBarLerp = 0
hook.Add("HUDPaint", "MKMecanic:HUDPaint", function()

	local ply = GetActiveMecanic()
	if not ply then return end

	local bIsReparing = ply:GetNWBool("MKMecanic:Repairing", false)
	if not bIsReparing then fBarLerp = 0 return end

	local E = Sunset and Sunset.Epure
	if not E then return end

	local iTime = ply:GetNWInt("MKMecanic:RepairTime", 0)

	local iRepairTime = MKMecanic.Config.RepairTime or 5
	local iPercentage = math.Round(iTime / iRepairTime * 100)

	fBarLerp = Lerp(FrameTime() * 3, fBarLerp, math.Clamp(iPercentage / 100, 0, 1))

	E.Action("RÉPARATION DU VÉHICULE", ("%i %%"):format(iPercentage), fBarLerp, E.cAmbre)

end)

-- Draw the health of the vehicle
-- The expensive nearby-vehicle scan is cached and only refreshed a few times
-- per second instead of every single frame.
local tCachedVehicles, flNextScan = {}, 0
hook.Add("PostDrawTranslucentRenderables", "MKMecanic:PostDrawTranslucentRenderables", function()

	local ply = GetActiveMecanic()
	if not ply then return end

	if CurTime() >= flNextScan then
		tCachedVehicles = MKMecanic:FindVehiclesAroundPlayer(ply, MKMecanic.Config.DistanceHealth)
		flNextScan = CurTime() + 0.25
	end

	local iEyeYaw = ply:EyeAngles().y - 90

	for i, e in ipairs(tCachedVehicles) do

		if not IsValid(e) then continue end
		if not SVMOD or not SVMOD:IsVehicle(e) then continue end

		local vecPos = e:GetPos() + e:GetUp() * (e:OBBMaxs().z + 20)
		local angPos = Angle(0, iEyeYaw, 90)

		local iHealthVehicle = math.Round(e:SV_GetPercentHealth())

		cam.Start3D2D(vecPos, angPos, 0.05)
			draw.SimpleTextOutlined(("%i%%"):format(iHealthVehicle), fHealthFont, 0, 0, color_white, 1, 1, 4, color_black)
		cam.End3D2D()

	end

end)

