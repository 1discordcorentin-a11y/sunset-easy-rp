-- oink.industries
-- lua source: addons/sunseteasy_svmod/lua/svmod/vehicles/cl_view.lua
hook.Add("SV_PlayerEnteredVehicle", "SV_AddWheelMouse", function()
	hook.Add("StartCommand", "SV_Wheel", function(ply, cmd)
		local veh = ply:GetVehicle()
		if not SVMOD:IsVehicle(veh) then return end

		veh = veh:SV_GetDriverSeat()

		local A, B = veh:GetModelBounds()
		local Width = B.y - A.y
		if ply:GetVehicle():GetThirdPersonMode() and cmd:GetMouseWheel() ~= 0 then
			veh:SetCameraDistance(math.Clamp(veh:GetCameraDistance() + (-cmd:GetMouseWheel() / 40), Width / 1000 * 3, Width / 1000 * 7))
		end

		-- Disable default camera distance
		cmd:SetMouseWheel(0)
	end)
end)

hook.Add("SV_PlayerLeaveVehicle", "SV_RemoveWheelMouse", function()
	hook.Remove("StartCommand", "SV_Wheel")
end)

-- Souplesse de la camera exterieure : temps (en secondes) que met la camera a
-- rattraper l'orientation du vehicule. Plus la valeur est haute, plus la camera
-- traine en virage. 0 = camera rigide (ancien comportement).
-- Ne concerne QUE les mouvements du vehicule : la souris reste rigide.
local cvSmooth = CreateClientConVar("svmod_camera_smooth", "0.15", true, false,
	"Souplesse de la camera exterieure en vehicule (secondes de rattrapage, 0 = rigide)", 0, 1)

local smoothVehAng, smoothFrame

-- Interpolation d'angle en passant par le plus court chemin (gere le franchissement
-- de la limite 180/-180, sinon la camera fait un tour complet).
-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 15h44 : SV_VehicleView 151 Ko/s de dechets en
-- conduisant (~2,9 Ko par image : une fonction de filtre, 2 tables de trace, ~15 Vector / Angle).
-- L'angle lisse (a nous, jamais rendu : LocalToWorld le copie) est mis a jour sur place, composante par
-- composante, chacune calculee a partir de l'ancienne valeur de la meme composante : memes nombres.
local function ApproachAngle(cur, target, frac)
	cur.p = cur.p + math.AngleDifference(target.p, cur.p) * frac
	cur.y = cur.y + math.AngleDifference(target.y, cur.y) * frac
	cur.r = cur.r + math.AngleDifference(target.r, cur.r) * frac
	return cur
end

-- SUNSET PERF 30/10/2026 : trace de la camera avec des tables gardees (le moteur copie start / endpos /
-- mins / maxs et remplit output), et un filtre unique qui lit le vehicule et le joueur de l'image en
-- cours (fPly / fSiege / fVehicule, poses juste avant la trace) : memes regles que l'ancien filtre.
local fPly, fSiege, fVehicule
local function filtreCamera(e)
	-- Le filtre doit retourner true pour que l'entite bloque la camera.
	-- Retourner nil revient a tout ignorer (bug : la camera traversait les props).
	if e == fPly or e == fSiege or e == fVehicule then return false end
	if e:IsVehicle() then return false end
	if e:IsPlayer() or e:IsNPC() then return false end

	-- Tout ce qui est accroche au vehicule (sieges, accessoires, feux SVMOD...)
	local parent = e:GetParent()
	while IsValid(parent) do
		if parent == fVehicule or parent == fSiege or parent:IsVehicle() then return false end
		parent = parent:GetParent()
	end

	if not e:IsSolid() then return false end

	local group = e:GetCollisionGroup()
	if group == COLLISION_GROUP_DEBRIS or group == COLLISION_GROUP_DEBRIS_TRIGGER
		or group == COLLISION_GROUP_WEAPON or group == COLLISION_GROUP_IN_VEHICLE
		or group == COLLISION_GROUP_PROJECTILE then
		return false
	end

	return true
end
local tTrCamera = { filter = filtreCamera, mask = MASK_SOLID, mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4) }
local tTrCameraRes = {}
tTrCamera.output = tTrCameraRes
local vHautFocus = Vector(0, 0, 75)
local vRecul, vOrigineCam = Vector(0, 0, 0), Vector(0, 0, 0)

hook.Add("CalcVehicleView", "SV_VehicleView", function(veh, ply, view)
	local veh = ply:GetVehicle()
	if not SVMOD:IsVehicle(veh) or not veh:GetThirdPersonMode() then return end

	local vehicle = veh
	veh = veh:SV_GetDriverSeat()

	if veh:GetCameraDistance() == 0 then
		veh:SetCameraDistance(0.8)
	end

	-- On ne lisse que l'orientation du vehicule.
	-- Si la vue exterieure n'etait pas active a la frame precedente (montee dans le
	-- vehicule, bascule 1ere/3eme personne, respawn...), on repart de l'angle reel
	-- pour eviter que la camera balaye tout l'ecran au premier affichage.
	local vehAng = veh:GetAngles()
	local smoothTime = cvSmooth:GetFloat()
	if smoothTime <= 0 or smoothFrame ~= FrameNumber() - 1 or not smoothVehAng then
		if smoothVehAng then smoothVehAng:Set(vehAng) else smoothVehAng = Angle(vehAng.p, vehAng.y, vehAng.r) end
	else
		-- Lissage exponentiel : independant du framerate, sans depassement.
		local frac = math.Clamp(1 - math.exp(-FrameTime() / smoothTime), 0, 1)
		smoothVehAng = ApproachAngle(smoothVehAng, vehAng, frac)
	end
	smoothFrame = FrameNumber()

	-- On isole l'orientation donnee par le joueur (exprimee dans le repere du
	-- vehicule), puis on la recompose sur le repere lisse. La souris agit donc a
	-- l'image pres, seule la rotation de la voiture traine.
	local _, mouseAng = WorldToLocal(vector_origin, view.angles, vector_origin, vehAng)
	local _, camAng = LocalToWorld(vector_origin, mouseAng, vector_origin, smoothVehAng)

	-- SUNSET PERF 30/10/2026 : focus = veh:GetPos() (Vector neuf, a nous) + (0, 0, 75) sur place ;
	-- origin = focus - (Forward * 250) * distance dans des Vector gardes (memes operations, meme ordre)
	local focus = veh:GetPos()
	focus:Add(vHautFocus)
	vRecul:Set(camAng:Forward())
	vRecul:Mul(250)
	vRecul:Mul(veh:GetCameraDistance())
	vOrigineCam:Set(focus)
	vOrigineCam:Sub(vRecul)

	fPly, fSiege, fVehicule = ply, veh, vehicle
	tTrCamera.start, tTrCamera.endpos = view.origin, vOrigineCam
	local tr = util.TraceHull(tTrCamera)
	tTrCamera.start = nil
	fPly, fSiege, fVehicule = nil, nil, nil

	view.origin = tr.HitPos
	view.drawviewer = true

	if tr.Hit and not tr.StartSolid then
		view.origin = view.origin + tr.HitNormal * 4
	end

	-- On vise le vehicule depuis la position finale de la camera : il reste centre
	-- meme quand la camera traine en virage ou qu'elle est repoussee par un mur.
	-- SUNSET PERF 30/10/2026 : focus (a nous, plus lu ensuite) devient focus - view.origin sur place
	focus:Sub(view.origin)
	local look = focus
	if look:LengthSqr() > 1 then
		view.angles = look:Angle()
	end

	return view
end)

