-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/cl_tfa_sunset_custom.lua
-- SUNSET CUSTOM 24/09/2026 : menu de personnalisation TFA facon ARC9.
-- Touche C (inspection TFA) : l'arme passe de profil au centre de l'ecran,
-- sans bras, fond flou et assombri ; reperes « + » poses sur l'arme ; barre
-- d'emplacements en bas ; onglets Personnaliser / Statistiques / Infos /
-- Inspecter ; prereglages sauvegardes cote client.
-- Ce fichier : reglages, polices, effets d'ecran, masquage des bras et le panneau.
-- La pose de l'arme et le calcul des reperes 3D sont dans
-- weapons/tfa_gun_base/client/sunset_custom.lua.
-- Secours : cl_tfa_sunset_menu 0 = menu TFA d'origine.

if SERVER then return end

TFA.Sunset = TFA.Sunset or {}
local S = TFA.Sunset

local cv_menu = CreateClientConVar("cl_tfa_sunset_menu", "1", true, false, "Menu de personnalisation Sunset (0 = menu TFA d'origine)", 0, 1)
local cv_hud = CreateClientConVar("cl_tfa_sunset_cacher_hud", "1", true, false, "Masquer le HUD pendant la personnalisation", 0, 1)
local cv_flou = CreateClientConVar("cl_tfa_sunset_flou", "1", true, false, "Flou de l'arriere-plan pendant la personnalisation", 0, 1)

local cl_tfa_inspect_hide = GetConVar("cl_tfa_inspect_hide")
local cl_drawhud = GetConVar("cl_drawhud")

function S.Enabled()
	return cv_menu:GetBool()
end

-- avancement de la vitrine (0 = en main, 1 = arme au centre), lisse
function S.Progress(wep)
	local p = wep.CustomizingProgressUnpredicted or wep:GetInspectingProgress()
	return TFA.Quintic(math.Clamp(p or 0, 0, 1))
end

-- etat de la camera de vitrine : cibles (souris) et valeurs lissees
S.View = S.View or { yaw = 0, pitch = 0, panx = 0, pany = 0, zoom = 1 }
S.ViewS = S.ViewS or { yaw = 0, pitch = 0, panx = 0, pany = 0, zoom = 1 }

function S.ResetView(instant)
	local v = S.View
	v.yaw, v.pitch, v.panx, v.pany, v.zoom = 0, 0, 0, 0, 1

	if instant then
		local s = S.ViewS
		s.yaw, s.pitch, s.panx, s.pany, s.zoom = 0, 0, 0, 0, 1
	end
end

--[[ Os des bras : exclus du calcul de taille de l'arme, et caches sur les
modeles a bras integres (v_). Mots entiers pour ne pas attraper « Handguard »,
« Firing_pin »... ]]
local ARM_WORDS = { "hand", "arm", "palm", "ring", "mid", "wrist", "elbow", "thumb", "index", "pinky", "pinkie", "finger", "fingers" }
local ARM_SUBSTR = { "finger", "clavicle", "forearm", "upperarm", "wrist", "elbow", "shoulder", "pinky", "pinkie", "ulna", "bicep", "thumb",
	"lefthand", "righthand", "leftarm", "rightarm", "j_index", "j_mid", "j_ring", "j_pinky" }
local BODY_SUBSTR = { "camera", "tag_view", "tag_torso", "tag_cam", "spine", "neck", "pelvis", "bip01" }
local BODY_WORDS = { "cam", "head", "root", "base" }

local function HasWord(name, word)
	return string.find(name, "%f[%a]" .. word .. "%f[%A]") ~= nil
end

local armCache = {}

function S.IsArmBone(name)
	local c = armCache[name]
	if c ~= nil then return c end

	local n = string.lower(name)
	c = false

	for _, w in ipairs(ARM_SUBSTR) do
		if string.find(n, w, 1, true) then c = true break end
	end

	if not c then
		for _, w in ipairs(ARM_WORDS) do
			if HasWord(n, w) then c = true break end
		end
	end

	armCache[name] = c
	return c
end

function S.IsBodyBone(name)
	if S.IsArmBone(name) then return true end

	local n = string.lower(name)

	for _, w in ipairs(BODY_SUBSTR) do
		if string.find(n, w, 1, true) then return true end
	end

	for _, w in ipairs(BODY_WORDS) do
		if HasWord(n, w) then return true end
	end

	return false
end

S.GunBonesCache = S.GunBonesCache or {}

--[[----------------------------------------------------------------------
	Etat de la vitrine pour l'arme du joueur local
------------------------------------------------------------------------]]
S.P = 0

local function ActiveTFA()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not wep.IsTFAWeapon then return end

	return wep, ply
end
S.ActiveTFA = ActiveTFA

--[[----------------------------------------------------------------------
	Effets d'ecran : decor assombri, desature et flou (avant les viewmodels,
	donc l'arme reste nette)
------------------------------------------------------------------------]]
local matBlur = Material("pp/blurscreen")
local colorTab = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0
}

-- appele par cl_tfa_inspection.lua a la place de l'effet d'origine
function S.DrawBackdrop(p)
	if p <= 0.01 then return end

	if cv_flou:GetBool() then
		cam.Start2D()
		surface.SetMaterial(matBlur)
		surface.SetDrawColor(255, 255, 255, 255)

		for i = 1, 3 do
			matBlur:SetFloat("$blur", i * 1.7 * p)
			matBlur:Recompute()
			render.UpdateScreenEffectTexture()
			surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
		end

		cam.End2D()
	end

	colorTab["$pp_colour_brightness"] = -0.09 * p
	colorTab["$pp_colour_contrast"] = 1 - 0.28 * p
	colorTab["$pp_colour_colour"] = 1 - 0.55 * p
	DrawColorModify(colorTab)
end

--[[----------------------------------------------------------------------
	HUD masque pendant la vitrine (CHudGMod coupe tous les HUDPaint)
------------------------------------------------------------------------]]
local hudAllowed = { CHudChat = true, CHudMenu = true, CHudCloseCaption = true }

hook.Add("HUDShouldDraw", "TFASunset_CacherHUD", function(name)
	if S.P < 0.3 or hudAllowed[name] then return end
	if not cv_menu:GetBool() or not cv_hud:GetBool() then return end
	if not IsValid(S.Panel) then return end

	return false
end)

--[[----------------------------------------------------------------------
	Bras : mains c_ en fondu, bras integres (v_) reduits a zero
------------------------------------------------------------------------]]
local handsBlend = false

hook.Add("PreDrawPlayerHands", "TFASunset_Mains", function(hands, vm, ply, wep)
	if not IsValid(wep) or not wep.IsTFAWeapon or not cv_menu:GetBool() then return end
	if ply ~= LocalPlayer() then return end

	local p = S.Progress(wep)
	if p <= 0.01 then return end
	if p >= 0.6 then return true end

	render.SetBlend(1 - p / 0.6)
	handsBlend = true
end)

hook.Add("PostDrawPlayerHands", "TFASunset_Mains", function()
	if handsBlend then
		render.SetBlend(1)
		handsBlend = false
	end
end)

local hidden -- { vm, mdl, bones = {id,...} }
local vecZero = Vector(0, 0, 0)
local vecOne = Vector(1, 1, 1)

local function RestoreArms()
	if hidden and IsValid(hidden.vm) then
		for _, b in ipairs(hidden.bones) do
			hidden.vm:ManipulateBoneScale(b, vecOne)
		end
	end

	hidden = nil
end
S.RestoreArms = RestoreArms

local armBonesCache = {}

local function ArmBones(vm)
	local mdl = vm:GetModel() or ""
	local c = armBonesCache[mdl]
	if c then return c end

	c = {}

	for i = 0, vm:GetBoneCount() - 1 do
		local n = vm:GetBoneName(i)

		if n and n ~= "__INVALIDBONE__" and S.IsArmBone(n) then
			c[#c + 1] = i
		end
	end

	armBonesCache[mdl] = c
	return c
end

hook.Add("PreDrawViewModel", "TFASunset_Vitrine", function(vm, ply, wep)
	local want = false
	local p = 0

	if IsValid(wep) and wep.IsTFAWeapon and cv_menu:GetBool() and ply == LocalPlayer() then
		p = S.Progress(wep)
		want = p > 0.35 and not wep.UseHands
	end

	if hidden and (not want or hidden.vm ~= vm or hidden.mdl ~= vm:GetModel()) then
		RestoreArms()
	end

	if want then
		if not hidden then
			hidden = { vm = vm, mdl = vm:GetModel(), bones = ArmBones(vm) }
		end

		-- TFA peut remettre ses propres echelles : on reapplique a chaque image
		for _, b in ipairs(hidden.bones) do
			if vm:GetManipulateBoneScale(b) ~= vecZero then
				vm:ManipulateBoneScale(b, vecZero)
			end
		end
	end
end)

--[[----------------------------------------------------------------------
	Stickers : projection sur l'arme (util.DecalEx), en main et sur l'arme
	vue par les autres. Catalogue et reseau : tfa_sunset_stickers.lua
	Reglages de test (console) si le sticker n'apparait pas ou est mal place :
	  cl_tfa_sunset_sticker_ecart   distance au plan median de l'arme d'ou part la projection
	  cl_tfa_sunset_sticker_sens    1 / -1 : sens de la normale donnee au moteur
	  cl_tfa_sunset_sticker_echelle multiplicateur de taille
	  cl_tfa_sunset_sticker_retourner  1 = retourner encore l'image verticalement
	  cl_tfa_sunset_sticker_compense   1 / -1 / 0 : sens de la correction d'inclinaison
------------------------------------------------------------------------]]
local cv_ecart = CreateClientConVar("cl_tfa_sunset_sticker_ecart", "2", true, false, "Stickers : distance de projection", -20, 40)
local cv_sens = CreateClientConVar("cl_tfa_sunset_sticker_sens", "1", true, false, "Stickers : sens de la normale (1 ou -1)", -1, 1)
local cv_echelle = CreateClientConVar("cl_tfa_sunset_sticker_echelle", "1", true, false, "Stickers : multiplicateur de taille", 0.01, 100)

local cv_miroir = CreateClientConVar("cl_tfa_sunset_sticker_retourner", "0", true, false, "Stickers : retourner encore l'image verticalement", 0, 1)

-- un materiau par (sticker, rotation au pas de 15 deg). La texture est un VTF
-- livre avec l'addon (deja retourne verticalement, le moteur projetant les
-- decals a l'envers) : le moteur en connait la taille des la creation du
-- materiau. Pas de render target (contenu perdu -> decals noirs) ni de
-- texture posee apres coup (decal minuscule, donc invisible).
local stickerMats = {}

local cv_compense = CreateClientConVar("cl_tfa_sunset_sticker_compense", "1", true, false, "Stickers : sens de la compensation d'inclinaison (1, -1, 0 = aucune)", -1, 1)

local function RotMatrix(rot, miroir)
	local m = Matrix()
	m:Translate(Vector(0.5, 0.5, 0))
	m:Rotate(Angle(0, rot, 0))

	if miroir then
		m:Scale(Vector(1, -1, 1))
	end

	m:Translate(Vector(-0.5, -0.5, 0))
	return m
end

-- Un materiau par (modele, emplacement 1..4) : le moteur ne garde que 2 decals
-- d'un meme materiau sur un modele, et la rotation de chaque sticker est
-- recalculee a chaque projection (compensation d'inclinaison, voir plus bas).
-- ctx : "vm" (arme en main) ou "w<index>" (arme vue par les autres).
local function StickerMaterial(id, slot, ctx, rot)
	local def = S.StickerById and S.StickerById[id]
	if not def or not def.decal then return end

	local key = ctx .. "_" .. id .. "_" .. (slot or 1)
	local mat = stickerMats[key]

	if not mat then
		mat = CreateMaterial("tfasunset_stk4_" .. key, "VertexLitGeneric", {
			["$basetexture"] = def.decal,
			["$decal"] = 1,
			["$translucent"] = 1,
			["$decalscale"] = 1,
			["$basetexturetransform"] = "center .5 .5 scale 1 1 rotate 0 translate 0 0"
		})

		stickerMats[key] = mat
	end

	-- rot nil (prechargement) : on ne touche pas a la rotation d'un sticker deja
	-- projete (elle etait remise a 0 a l'ouverture du menu : stickers a 90 deg
	-- quand l'arme avait ete sortie en regardant le sol ou le ciel)
	if rot then
		local m = RotMatrix(rot, cv_miroir:GetBool())

		-- correction mesuree sur ce PC par le test d'orientation (voir plus bas)
		if S.DecalCorrection then
			m = m * S.DecalCorrection
		end

		mat:SetMatrix("$basetexturetransform", m)
	end

	return mat
end

-- La projection du moteur garde le haut de l'image vers le haut du MONDE :
-- une arme levee au moment de la projection donnait un sticker penche sur
-- l'arme. On tourne l'image de l'angle entre le haut du monde et le haut de
-- l'arme, vus dans le plan du sticker. n : normale du sticker, gunUp : haut
-- de l'arme (vecteurs du monde).
local WORLD_UP = Vector(0, 0, 1)

local function Compensation(n, gunUp)
	local k = cv_compense:GetInt()
	if k == 0 then return 0 end

	local nu = n:Dot(WORLD_UP)
	if math.abs(nu) > 0.99 then return 0 end

	local pw = WORLD_UP - n * nu
	pw:Normalize()

	local pg = gunUp - n * n:Dot(gunUp)
	if pg:LengthSqr() < 1e-6 then return 0 end
	pg:Normalize()

	return -math.deg(math.atan2(pw:Cross(pg):Dot(n), pw:Dot(pg))) * k
end

local function Sens()
	return cv_sens:GetInt() < 0 and -1 or 1
end

-- fr : repere de l'arme { origin, ang, center, muzzle, fwd, up, left (vecteurs locaux), thick }
-- ctx : cle des materiaux de ce modele (voir StickerMaterial)
local function PoserDecals(ent, list, fr, ctx)
	ent:RemoveAllDecals()

	local rel = fr.muzzle - fr.center
	local gunUp = LocalToWorld(fr.up, angle_zero, vector_origin, fr.ang)

	for i, st in ipairs(list) do
		-- d unites derriere la bouche, h au-dessus, sur le flanc vu
		local lp = fr.center + fr.fwd * (rel:Dot(fr.fwd) - st.d) + fr.up * (rel:Dot(fr.up) + st.h)
			+ fr.left * (st.c * (fr.thick * 0.5 + cv_ecart:GetFloat()))
		local wp = LocalToWorld(lp, angle_zero, fr.origin, fr.ang)
		local wn = LocalToWorld(fr.left * st.c, angle_zero, vector_origin, fr.ang)
		local mat = StickerMaterial(st.s, i, ctx, st.r + Compensation(wn, gunUp))

		if mat then
			local size = st.t * cv_echelle:GetFloat() / 256
			util.DecalEx(mat, ent, wp, wn * Sens(), color_white, size, size)
		end
	end
end

-- repere de l'arme en main : la boite mesuree sur les os (comme la vitrine)
local function VMFrame(vm, box, wep)
	local center = Vector((box.minx + box.maxx) * 0.5, (box.miny + box.maxy) * 0.5, (box.minz + box.maxz) * 0.5)

	return {
		origin = vm:GetPos(), ang = vm:GetAngles(), center = center,
		muzzle = (wep.SunsetMuzzleLocal and wep:SunsetMuzzleLocal(vm)) or Vector(box.maxx, center.y, center.z),
		fwd = Vector(1, 0, 0), up = Vector(0, 0, 1), left = Vector(0, 1, 0), thick = 0
	}
end

-- pose de reference de chaque modele monde (os 0 dans le repere du modele),
-- pour passer des coordonnees du modele au monde meme quand l'arme est fusionnee a la main
local bindPose = {}

local function BindPose(mdl)
	local m = bindPose[mdl]
	if m ~= nil then return m or nil end

	local ent = ClientsideModel(mdl, RENDERGROUP_OTHER)

	if not IsValid(ent) then
		bindPose[mdl] = false
		return
	end

	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:SetupBones()
	m = ent:GetBoneMatrix(0)
	ent:Remove()

	bindPose[mdl] = m or false
	return m
end

-- repere de l'arme vue par les autres : boite du modele monde, canon vers
-- le point d'attache de la bouche, haut = +Z du modele
local function WMFrame(wep)
	local mdl = wep:GetModel()
	if not mdl or mdl == "" then return end

	local mins, maxs = wep:GetModelRenderBounds()
	if not mins then return end

	local boneM = wep:GetBoneMatrix(0)
	local bind = BindPose(mdl)
	local origin, ang = wep:GetPos(), wep:GetAngles()

	if boneM and bind then
		local toWorld = boneM * bind:GetInverseTR()
		origin, ang = toWorld:GetTranslation(), toWorld:GetAngles()
	end

	local size = maxs - mins
	local alongX = size.x >= size.y
	local center = (mins + maxs) * 0.5
	local fwd = alongX and Vector(1, 0, 0) or Vector(0, 1, 0)

	local att = wep:LookupAttachment("muzzle")
	if not att or att <= 0 then att = 1 end
	local ap = wep:GetAttachment(att)
	local len = alongX and size.x or size.y
	local muzzle

	if ap and ap.Pos then
		muzzle = WorldToLocal(ap.Pos, angle_zero, origin, ang)
		if (muzzle - center):Dot(fwd) < 0 then fwd = -fwd end
	else
		muzzle = center + fwd * (len * 0.5)
	end

	local up = Vector(0, 0, 1)

	return {
		origin = origin, ang = ang, center = center, muzzle = muzzle,
		fwd = fwd, up = up, left = up:Cross(fwd), thick = alongX and size.y or size.x
	}
end

local applied = setmetatable({}, { __mode = "k" })
-- Projection quand l'arme est sortie / reapparait / change de stickers, une
-- verification 0,3 s plus tard (la 1re utilisation d'une texture peut etre
-- ratee par le moteur), puis rafraichissement toutes les 15 s au cas ou le
-- moteur perdrait des decals. Sans risque d'angle : l'arme en main n'est
-- reprojetee qu'au repos, et l'inclinaison est compensee.
local nextApply = setmetatable({}, { __mode = "k" })
local CONFIRM_DELAI = 0.3
local RAFRAICHIR = 15

-- derniere image ou l'arme en main a ete dessinee : on n'y projette rien avant
-- (le modele recree a son retour effacerait les decals poses trop tot)
local vmDrawnFrame = -math.huge

hook.Add("PostDrawViewModel", "TFASunset_StickersVu", function(vm, ply)
	if ply == LocalPlayer() then
		vmDrawnFrame = FrameNumber()
	end
end)

-- a appeler a l'ouverture du menu : textures chargees avant la premiere pose
function S.PrechargerStickers()
	for id, qty in pairs(S.StickerInv or {}) do
		local def = S.StickerById and S.StickerById[id]

		if def and qty > 0 then
			local mat = StickerMaterial(id, 1, "vm")
			local tex = mat and mat:GetTexture("$basetexture")
			if tex then tex:Width() end
		end
	end
end

-- Vue principale, pour annuler le deplacement des points d'attache du viewmodel.
-- Relevee UNIQUEMENT pendant le rendu principal : lue n'importe quand, elle
-- pouvait etre celle d'un rendu secondaire d'un autre addon (carte, camera du
-- telephone, lunette...) et les stickers partaient dans le vide jusqu'au
-- rafraichissement suivant.
hook.Add("RenderScene", "TFASunset_VueMain", function(origin)
	if not render.GetViewSetup then return end

	local vs = render.GetViewSetup()

	if vs and vs.origin and vs.fov and vs.fovviewmodel and vs.origin:DistToSqr(origin) < 1 then
		S.MainView = vs
		S.MainViewFrame = FrameNumber()
	end
end)

-- nettoyage de la map : les decals des modeles partent aussi
hook.Add("PostCleanupMap", "TFASunset_Stickers", function()
	for ent in pairs(applied) do
		applied[ent] = nil
	end
end)

-- Arme en main au repos : ni sprint, ni visee, ni animation en cours, depuis
-- 0,4 s. Pendant le sprint, l'animation fait pivoter l'arme dans la main : un
-- sticker projete a ce moment gardait cet angle (vu a l'envers par un joueur).
local restSince = setmetatable({}, { __mode = "k" })

local function AuRepos(wep)
	local ok = wep:GetStatus() == TFA.Enum.STATUS_IDLE
		and not (wep.GetSprinting and wep:GetSprinting())
		and (not wep.GetSprintProgress or (wep:GetSprintProgress() or 0) < 0.02)
		and not (wep.GetIronSights and wep:GetIronSights())
		and (not wep.GetIronSightsProgress or (wep:GetIronSightsProgress() or 0) < 0.02)

	if not ok then
		restSince[wep] = nil
		return false
	end

	restSince[wep] = restSince[wep] or RealTime()
	return RealTime() - restSince[wep] >= 0.4
end

-- delai ecoule : on force une nouvelle projection
local function Echeance(ent)
	local t = nextApply[ent]

	if t and RealTime() >= t then
		nextApply[ent] = nil
		applied[ent] = (applied[ent] or "") .. "/rafraichir"
	end
end

-- apres une projection : verification rapide la 1re fois, puis rafraichissement
local function Planifier(ent, before)
	local premiere = not string.EndsWith(before or "", "/rafraichir")
	nextApply[ent] = RealTime() + (premiere and CONFIRM_DELAI or RAFRAICHIR)
end

local function CvarKey()
	return cv_ecart:GetFloat() .. "/" .. Sens() .. "/" .. cv_echelle:GetFloat() .. "/" .. cv_miroir:GetInt()
end

-- les decals sont poses une fois (ils suivent ensuite le modele), et reposes
-- quand la liste, le modele ou un reglage de test change
hook.Add("PreRender", "TFASunset_Stickers", function()
	if not S.GetStickers then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local ck = CvarKey()

	-- repli : pas de releve recent pendant le rendu principal -> vue courante
	if render.GetViewSetup and (not S.MainViewFrame or FrameNumber() - S.MainViewFrame > 2) then
		S.MainView = render.GetViewSetup()
	end

	-- 1) arme en main (viewmodel, partage entre les armes)
	local wep = me:GetActiveWeapon()
	local vm = me:GetViewModel()
	local viewEnt = GetViewEntity()
	local vmOk = IsValid(wep) and wep.IsTFAWeapon and IsValid(vm) and not wep.ViewModelFlip
	local vmVisible = me:Alive() and viewEnt == me and not me:ShouldDrawLocalPlayer()

	-- arme en main cachee (camera, vue exterieure, autre arme, mort) : le moteur
	-- peut jeter ses decals, on les reposera a son retour
	if IsValid(vm) and not (vmOk and vmVisible) then
		applied[vm] = nil
		nextApply[vm] = nil
	end

	if vmOk and vmVisible then
		local e = S.GetStickers(me, wep:GetClass())
		local list = e and e.list or {}
		local key = (e and e.version or 0) .. "/" .. (vm:GetModel() or "") .. "/" .. ck

		Echeance(vm)

		if applied[vm] ~= key and (#list > 0 or applied[vm] ~= nil) and AuRepos(wep)
			and wep.SunsetRawBox and FrameNumber() - vmDrawnFrame <= 2 then
			vm:SetupBones()
			local box = wep:SunsetRawBox(vm)

			if box then
				local before = applied[vm]
				PoserDecals(vm, list, VMFrame(vm, box, wep), "vm")
				applied[vm] = key
				if #list > 0 then Planifier(vm, before) end
			end
		end
	end

	-- 2) armes tenues par les joueurs proches (modele monde)
	local eye = EyePos()

	-- SUNSET PERF 28/10/2026 : capture client du 28/10 : 0,209 ms et 68 Ko/s par image. player.Iterator()
	-- au lieu de player.GetAll() (une table de 65 joueurs recreee a chaque image), meme liste, meme ordre.
	-- IsValid(ply) : la liste en cache peut garder un joueur qui vient de partir jusqu'a sa mise a jour
	-- (w = false : rien n'est fait pour lui, comme s'il n'etait pas dans la liste).
	-- SUNSET PERF 29/10/2026 : capture client du 28/10 22h22 (74 joueurs) : 0,161 ms par image, ~9 appels C
	-- par joueur. RealTime() lu une fois (meme valeur pendant toute l'image), IsValid(w) une fois, et
	-- "dessinee a l'instant" teste en premier : IsTFAWeapon (__index + GetTable) et IsDormant ne sont
	-- plus lus pour les armes pas dessinees (la plupart). Que des lectures : meme resultat.
	local now = RealTime()

	for _, ply in player.Iterator() do
		local w = IsValid(ply) and ply:GetActiveWeapon()
		local wok = IsValid(w)

		-- l'arme doit avoir ete DESSINEE a l'instant (SWEP:DrawWorldModel) : projeter
		-- sur une arme pas encore affichee (joueur derriere soi) etait perdu
		local drawnAt = wok and w.SunsetWMDrawnAt
		local drawn = drawnAt and now - drawnAt < 0.1

		-- SUNSET PERF 30/10/2026 : capture client du 30/10 14h18 : 0,057 ms et 31 Ko/s par image, surtout
		-- ply:GetPos() (un Vector) pour chaque arme dessinee. La distance ne sert qu'au bloc "if visible"
		-- (le nettoyage plus bas ne joue jamais pour une arme dessinee a l'instant). Ce bloc ne fait rien
		-- quand la liste de stickers deja recue est vide, sans projection posee ni prevue (applied et
		-- nextApply vides) : S.GetStickers rendrait cette meme entree sans rien envoyer, Echeance ne
		-- ferait rien, et la condition de projection est fausse. Dans ce cas, ni distance ni cle.
		local visible = drawn and w.IsTFAWeapon and not w:IsDormant()
			and (ply ~= me or me:ShouldDrawLocalPlayer() or viewEnt ~= me)

		if visible and applied[w] == nil and nextApply[w] == nil then
			local parClasse = S.StickerCache and S.StickerCache[ply]
			local e0 = parClasse and parClasse[w:GetClass()]

			if istable(e0) and istable(e0.list) and #e0.list == 0 then
				visible = false
			end
		end

		visible = visible and ply:GetPos():DistToSqr(eye) < 2500 * 2500

		-- arme hors de vue depuis un moment : ses decals peuvent etre perdus,
		-- reposes quand elle revient a l'ecran
		if wok and not visible and (not drawnAt or now - drawnAt > 2) then
			applied[w] = nil
			nextApply[w] = nil
		end

		if visible then
			local e = S.GetStickers(ply, w:GetClass())

			if e then
				local key = e.version .. "/" .. (w:GetModel() or "") .. "/" .. ck

				Echeance(w)

				if applied[w] ~= key and (#e.list > 0 or applied[w] ~= nil) then
					w:SetupBones()
					local fr = WMFrame(w)

					if fr then
						local before = applied[w]
						PoserDecals(w, e.list, fr, "w" .. w:EntIndex())
						applied[w] = key
						if #e.list > 0 then Planifier(w, before) end

						-- les versions simplifiees (LOD) du modele n'ont pas les stickers :
						-- une arme qui en porte reste toujours en version detaillee
						w:SetLOD(#e.list > 0 and 0 or -1)
					end
				end
			end
		end
	end
end)

--[[----------------------------------------------------------------------
	Test d'orientation des stickers, une fois par PC.
	Le sens dans lequel le moteur plaque l'image d'un decal n'est pas le meme
	sur tous les PC (version / branche du jeu) : des joueurs voyaient leurs
	stickers a l'envers alors que d'autres les voyaient a l'endroit.
	On projette une image de test a 4 couleurs (haut-gauche rouge, haut-droite
	vert, bas-gauche bleu, bas-droite jaune) sur une plaque invisible, on la
	« photographie » dans une render target et on essaie les 8 orientations
	possibles (4 rotations x miroir) : celle qui donne l'image attendue devient
	la correction appliquee a tous les stickers de ce PC.
	Console : tfa_sunset_sticker_orientation (relance le test et affiche le resultat).
------------------------------------------------------------------------]]
local ORIENT_TEX = "sunset_stickers2/_orientation"
local ORIENT_POS = Vector(0, 0, 0)
local ORIENT_CAM = ORIENT_POS + Vector(60, 0, 0)
local ORIENT_ANG = Angle(0, 180, 0)
local orient = { etat = -1, essais = 0 }

local function CandidateMatrix(rot, mir)
	local m = Matrix()
	m:Translate(Vector(0.5, 0.5, 0))
	m:Rotate(Angle(0, rot, 0))

	if mir then
		m:Scale(Vector(1, -1, 1))
	end

	m:Translate(Vector(-0.5, -0.5, 0))
	return m
end

local function Couleur(r, g, b)
	r, g, b = r or 0, g or 0, b or 0
	if r > 150 and g > 150 and b < 110 then return "J" end
	if r > 150 and g < 110 and b < 110 then return "R" end
	if g > 150 and r < 110 and b < 110 then return "V" end
	if b > 150 and r < 110 and g < 110 then return "B" end
	return "?"
end

-- dessine la plaque seule dans la render target et lit les 4 quarts du decal
local function OrientPhoto(o)
	render.PushRenderTarget(o.rt)
	render.Clear(0, 0, 0, 255, true, true)
	cam.Start3D(ORIENT_CAM, ORIENT_ANG, 40, 0, 0, 128, 128)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(1, 1, 1)
	render.SetColorModulation(1, 1, 1)
	o.ent:DrawModel()
	render.SuppressEngineLighting(false)
	cam.End3D()
	render.CapturePixels()
	local res = Couleur(render.ReadPixel(44, 44)) .. Couleur(render.ReadPixel(84, 44))
		.. Couleur(render.ReadPixel(44, 84)) .. Couleur(render.ReadPixel(84, 84))
	render.PopRenderTarget()
	return res
end

local function OrientFin(o, msg)
	if IsValid(o.ent) then o.ent:Remove() end
	o.ent = nil
	o.etat = 3
	S.DecalCorrectionInfo = msg
	MsgC(Color(255, 157, 43), "[Stickers] ", color_white, "test d'orientation : " .. msg .. "\n")

	-- tous les stickers sont reprojetes avec la correction
	for ent in pairs(applied) do
		applied[ent] = nil
	end
end

local function OrientEtape()
	local o = orient

	if o.etat == 0 then
		local ent = ClientsideModel("models/hunter/plates/plate1x1.mdl", RENDERGROUP_OTHER)

		if not IsValid(ent) then
			OrientFin(o, "impossible (modele de test absent), aucune correction")
			return
		end

		ent:SetNoDraw(true)
		ent:SetPos(ORIENT_POS)
		ent:SetAngles(Angle(90, 0, 0)) -- face du dessus tournee vers +X (vers la camera)
		ent:SetupBones()
		o.ent = ent
		o.rt = GetRenderTargetEx("tfasunset_orient", 128, 128, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
		o.mat = o.mat or CreateMaterial("tfasunset_orient_mat", "VertexLitGeneric", {
			["$basetexture"] = ORIENT_TEX,
			["$decal"] = 1,
			["$translucent"] = 1,
			["$decalscale"] = 1,
			["$basetexturetransform"] = "center .5 .5 scale 1 1 rotate 0 translate 0 0"
		})
		OrientPhoto(o) -- premier dessin : cree l'instance du modele
		o.etat = 1
	elseif o.etat == 1 then
		-- meme convention que les vrais stickers (normale vers la camera, Sens())
		local n = Vector(1, 0, 0)
		o.ent:RemoveAllDecals()
		o.ent:SetupBones()
		util.DecalEx(o.mat, o.ent, ORIENT_POS + n * 2, n * Sens(), color_white, 24 / 32, 24 / 32)
		o.etat = 2
	elseif o.etat == 2 then
		local vu = {}

		for rot = 0, 270, 90 do
			for _, mir in ipairs({ false, true }) do
				o.mat:SetMatrix("$basetexturetransform", CandidateMatrix(rot, mir))
				local res = OrientPhoto(o)
				vu[#vu + 1] = res

				if res == "RVBJ" then
					if rot == 0 and not mir then
						S.DecalCorrection = nil
						OrientFin(o, "aucune correction necessaire")
					else
						S.DecalCorrection = CandidateMatrix(rot, mir)
						OrientFin(o, ("correction appliquee (rotation %d, miroir %s)"):format(rot, mir and "oui" or "non"))
					end

					return
				end
			end
		end

		-- decal pas encore visible (1re utilisation de la texture) : on reessaie
		o.essais = o.essais + 1

		if o.essais < 4 then
			o.etat = 1
		else
			S.DecalCorrection = nil
			OrientFin(o, "echec (vu : " .. table.concat(vu, " ") .. "), aucune correction")
		end
	end
end

hook.Add("PostRender", "TFASunset_StickersOrientation", function()
	local o = orient

	if o.etat == -1 then
		-- lance le test quelques secondes apres l'arrivee en jeu
		if IsValid(LocalPlayer()) then
			o.debut = o.debut or (RealTime() + 5)

			if RealTime() > o.debut then
				o.etat = 0
			end
		end

		return
	end

	if o.etat >= 0 and o.etat < 3 then
		local ok, err = pcall(OrientEtape)

		if not ok then
			S.DecalCorrection = nil
			OrientFin(o, "erreur (" .. tostring(err) .. "), aucune correction")
		end
	end
end)

concommand.Add("tfa_sunset_sticker_orientation", function()
	MsgC(Color(255, 157, 43), "[Stickers] ", color_white, "dernier resultat : " .. tostring(S.DecalCorrectionInfo or "test pas encore fait") .. " ; nouveau test lance.\n")
	orient.etat, orient.essais, orient.debut = 0, 0, nil
end)

--[[----------------------------------------------------------------------
	Polices (Montserrat du serveur, tailles donnees pour 1080 de haut)
------------------------------------------------------------------------]]
local fonts = {}

local function F(graisse, taille)
	local key = graisse .. taille
	local name = fonts[key]
	if name then return name end

	name = "TFASunset_" .. key
	surface.CreateFont(name, {
		font = "Montserrat " .. graisse,
		size = math.max(10, math.Round(taille * ScrH() / 1080)),
		weight = graisse == "Bold" and 800 or 600,
		extended = true,
		antialias = true
	})

	fonts[key] = name
	return name
end

hook.Add("OnScreenSizeChanged", "TFASunset_Polices", function()
	fonts = {}
end)

--[[----------------------------------------------------------------------
	Palette : bleu nuit et orange Sunset
------------------------------------------------------------------------]]
local C = {
	panel = Color(14, 17, 36, 225),
	card = Color(24, 29, 58, 235),
	cardHover = Color(36, 43, 82, 240),
	outline = Color(255, 255, 255, 60),
	outlineHover = Color(255, 255, 255, 170),
	accent = Color(255, 157, 43),
	accentSoft = Color(255, 177, 85, 60),
	text = Color(240, 241, 247),
	dim = Color(165, 170, 196),
	faint = Color(255, 255, 255, 25),
	bad = Color(255, 93, 108),
	badSoft = Color(255, 93, 108, 45),
	shadow = Color(0, 0, 0, 170),
	tab = Color(14, 17, 36, 200)
}
S.Colors = C

local function Box(r, x, y, w, h, col)
	draw.RoundedBox(r, math.floor(x), math.floor(y), math.ceil(w), math.ceil(h), col)
end

-- contour arrondi seul (les coins en quarts d'anneau, sens horaire pour DrawPoly)
local cornerSeg = 4
local halfPi = math.pi / 2

local function RoundOutline(r, x, y, w, h, t, col)
	x, y, w, h = math.floor(x), math.floor(y), math.ceil(w), math.ceil(h)
	r = math.min(r, w / 2, h / 2)
	t = math.max(1, math.Round(t))

	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawRect(x + r, y, w - r * 2, t)
	surface.DrawRect(x + r, y + h - t, w - r * 2, t)
	surface.DrawRect(x, y + r, t, h - r * 2)
	surface.DrawRect(x + w - t, y + r, t, h - r * 2)

	if r < 1 then return end

	local ri = math.max(r - t, 0)
	-- centres des coins et angle de depart (0 = droite, sens horaire a l'ecran)
	local corners = {
		{ x + w - r, y + h - r, 0 },
		{ x + r, y + h - r, halfPi },
		{ x + r, y + r, math.pi },
		{ x + w - r, y + r, math.pi * 1.5 }
	}

	for _, c in ipairs(corners) do
		for i = 0, cornerSeg - 1 do
			local a0 = c[3] + halfPi * i / cornerSeg
			local a1 = c[3] + halfPi * (i + 1) / cornerSeg
			local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)

			surface.DrawPoly({
				{ x = c[1] + c0 * r, y = c[2] + s0 * r },
				{ x = c[1] + c1 * r, y = c[2] + s1 * r },
				{ x = c[1] + c1 * ri, y = c[2] + s1 * ri },
				{ x = c[1] + c0 * ri, y = c[2] + s0 * ri }
			})
		end
	end
end

-- fond + contour arrondi
local function Framed(r, x, y, w, h, t, colOut, colIn)
	if colIn and colIn.a > 0 then
		Box(r, x, y, w, h, colIn)
	end

	RoundOutline(r, x, y, w, h, t, colOut)
end

local function ShadowText(text, font, x, y, col, ax, ay)
	draw.SimpleText(text, font, x + 1, y + 2, C.shadow, ax, ay)
	draw.SimpleText(text, font, x, y, col, ax, ay)
end

local function Circle(x, y, r, col, seg)
	seg = seg or 24
	local poly = {}

	for i = 0, seg - 1 do
		local a = i / seg * math.pi * 2
		poly[#poly + 1] = { x = x + math.cos(a) * r, y = y + math.sin(a) * r }
	end

	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly(poly)
end

local function Bar(x, y, w, h, col)
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawRect(math.floor(x), math.floor(y), math.ceil(w), math.ceil(h))
end

local function RotRect(cx, cy, w, h, rot, col)
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawTexturedRectRotated(cx, cy, w, h, rot)
end

local function Plus(cx, cy, size, thick, col)
	Bar(cx - size / 2, cy - thick / 2, size, thick, col)
	Bar(cx - thick / 2, cy - size / 2, thick, size, col)
end

local function Fit(text, font, maxw)
	surface.SetFont(font)
	if surface.GetTextSize(text) <= maxw then return text end

	local len = utf8.len(text) or #text

	while len > 1 do
		len = len - 1
		local t = utf8.sub(text, 1, len) .. "…"
		if surface.GetTextSize(t) <= maxw then return t end
	end

	return text
end

local function Wrap(text, font, maxw)
	surface.SetFont(font)
	local lines = {}

	for _, para in ipairs(string.Explode("\n", text)) do
		local line = ""

		for _, word in ipairs(string.Explode(" ", para)) do
			local test = line == "" and word or (line .. " " .. word)

			if surface.GetTextSize(test) > maxw and line ~= "" then
				lines[#lines + 1] = line
				line = word
			else
				line = test
			end
		end

		lines[#lines + 1] = line
	end

	return lines
end

--[[----------------------------------------------------------------------
	Donnees de l'arme : emplacements, noms, icones, stats
------------------------------------------------------------------------]]
local SLOT_RULES = {
	{ "Apparence", { "skin", "camo", "paint", "black", "gold", "olive", "chrome", "plastic", "gorgona", "christmas" } },
	{ "Tactique", { "laser", "flashlight", "ub_", "fl_", "x400", "tactical", "peq" } },
	{ "Poignée", { "fg_", "grip", "foregrip", "vfg", "afg" } },
	{ "Viseur", { "si_", "sight", "scope", "optic", "rds", "eotech", "holo", "acog", "kobra", "aimpoint", "susat", "rmr", "vudu", "reflex" } },
	{ "Bouche", { "br_", "supp", "silenc", "muzzle", "comp", "brake", "hider" } },
	{ "Canon", { "barrel" } },
	{ "Chargeur", { "mag", "drum", "clip" } },
	{ "Munitions", { "am_", "ammo", "slug", "frag", "bird", "buck", "arrow", "round" } },
	{ "Crosse", { "stock" } },
	{ "Bipied", { "bipod" } },
	{ "Lance-grenades", { "gl_", "launcher" } },
	{ "Rail", { "rail" } }
}

local function SlotName(slot)
	if slot.header or slot.name then
		return language.GetPhrase(slot.header or slot.name)
	end

	local best, bestScore = "Emplacement", 0

	for _, rule in ipairs(SLOT_RULES) do
		local score = 0

		for _, attn in ipairs(slot.atts) do
			local n = string.lower(attn)

			for _, k in ipairs(rule[2]) do
				if string.find(n, k, 1, true) then
					score = score + 1
					break
				end
			end
		end

		if score > bestScore then
			best, bestScore = rule[1], score
		end
	end

	return best
end

local iconCache = {}

local function AttIcon(wep, attn)
	local override = wep:GetStat("AttachmentIconOverride." .. attn)
	if override and type(override) == "IMaterial" then return override end

	local att = TFA.Attachments.Atts[attn]
	local path = att and att.Icon or "entities/tfa_qmark.png"
	local mat = iconCache[path]

	if not mat then
		mat = Material(path, "smooth mips")

		if mat:IsError() then
			mat = Material("entities/tfa_qmark.png", "smooth mips")
		end

		iconCache[path] = mat
	end

	return mat
end

local function AttName(attn)
	local att = TFA.Attachments.Atts[attn]
	if not att then return attn end

	return language.GetPhrase(att.Name or attn)
end

local function AttShort(attn)
	local att = TFA.Attachments.Atts[attn]
	if not att then return attn end

	if att.ShortName and att.ShortName ~= "" then
		return language.GetPhrase(att.ShortName)
	end

	return AttName(attn)
end

-- emplacements tries comme dans TFA (champ order), sans les caches
local function BuildSlots(wep)
	local slots = {}
	if not istable(wep.Attachments) then return slots end

	local att_cv = GetConVar("sv_tfa_attachments_enabled")
	if att_cv and not att_cv:GetBool() then return slots end

	for cat, slot in pairs(wep.Attachments) do
		if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) and not slot.hidden then
			local atts = {}

			for id, attn in ipairs(slot.atts) do
				if isstring(attn) and TFA.Attachments.Atts[attn] then
					atts[#atts + 1] = { id = id, name = attn }
				end
			end

			if #atts > 0 then
				slots[#slots + 1] = { cat = cat, order = slot.order, atts = atts, name = SlotName(slot) }
			end
		end
	end

	table.sort(slots, function(a, b)
		if a.order or b.order then
			return (a.order or 99) < (b.order or 99)
		end

		return tostring(a.cat) < tostring(b.cat)
	end)

	return slots
end

local function SelectedAtt(wep, cat)
	local slot = wep.Attachments and wep.Attachments[cat]
	if not slot or not slot.sel then return end

	return slot.atts[slot.sel], slot.sel
end

local function AttachSound(wep, attn, attached)
	local att = TFA.Attachments.Atts[attn]
	local snd = att and (attached and att.AttachSound or att.DetachSound)

	if snd then
		wep:EmitSound(snd)
	else
		surface.PlaySound(attached and "weapons/smg1/switch_single.wav" or "weapons/smg1/switch_burst.wav")
	end
end

-- accessoires payants (tfa_sunset_accessoires.lua) : le serveur debite et
-- verifie tout, ce controle evite seulement un aller-retour pour rien
local function AccCout(wep, attn)
	return S.AccCout and S.AccCout(wep, attn) or 0
end

local function Dollars(v)
	return string.Replace(string.Comma(math.floor(v)), ",", " ") .. " $"
end

local function PeutPayer(cout)
	local ply = LocalPlayer()
	if cout <= 0 or not IsValid(ply) or not ply.canAfford then return true end

	return ply:canAfford(cout)
end

local function RefusArgent(cout, quoi)
	S.AccMsg = { texte = "Il te faut " .. Dollars(cout) .. " pour " .. quoi, ok = false, t = RealTime() }
	surface.PlaySound("buttons/button10.wav")
end

local function ToggleAtt(wep, cat, id, attn)
	local cur, curId = SelectedAtt(wep, cat)

	if curId == id then
		if wep:CanAttach(attn, true) then
			wep:SetTFAAttachment(cat, -1, true)
			AttachSound(wep, attn, false)
		end
	elseif wep:CanAttach(attn) then
		local cout = AccCout(wep, attn)

		if not PeutPayer(cout) then
			RefusArgent(cout, "installer : " .. (S.AccNom and S.AccNom(attn) or attn))
			return
		end

		wep:SetTFAAttachment(cat, id, true)
		AttachSound(wep, attn, true)
	end
end

local function DetachSlot(wep, cat)
	local cur = SelectedAtt(wep, cat)

	if cur and wep:CanAttach(cur, true) then
		wep:SetTFAAttachment(cat, -1, true)
		AttachSound(wep, cur, false)
	end
end

local TYPE_FR = {
	["pistol"] = "Pistolet",
	["machine pistol"] = "Pistolet automatique",
	["revolver"] = "Revolver",
	["sub-machine gun"] = "Pistolet-mitrailleur",
	["submachine gun"] = "Pistolet-mitrailleur",
	["smg"] = "Pistolet-mitrailleur",
	["rifle"] = "Fusil",
	["assault rifle"] = "Fusil d'assaut",
	["battle rifle"] = "Fusil de combat",
	["carbine"] = "Carabine",
	["light machine gun"] = "Mitrailleuse légère",
	["machine gun"] = "Mitrailleuse",
	["shotgun"] = "Fusil à pompe",
	["designated marksman rifle"] = "Fusil de tireur d'élite",
	["sniper rifle"] = "Fusil de précision",
	["grenade"] = "Grenade",
	["launcher"] = "Lance-projectiles",
	["melee"] = "Arme de mêlée",
	["bow"] = "Arc",
	["dual pistols"] = "Pistolets doubles",
	["weapon"] = "Arme"
}

local function WeaponType(wep)
	local t = wep:GetStatL("Type_Displayed") or (wep.GetType and wep:GetType()) or "weapon"
	t = tostring(t)

	return TYPE_FR[string.lower(t)] or language.GetPhrase(t)
end

local AccToDeg = 1 / (TFA.DegreesToAccuracy or 0.00873)
local sv_weight = GetConVar("sv_tfa_weapon_weight")

-- lignes { nom, valeur affichee, remplissage 0..1 }
local function WeaponStats(wep)
	local out = {}

	local function add(name, val, bar)
		out[#out + 1] = { name, val, bar and math.Clamp(bar, 0, 1) }
	end

	local isMelee = wep.IsMelee or wep.Base == "tfa_melee_base" or wep.Base == "tfa_knife_base"

	local dmg = tonumber(wep:GetStatL("Primary.Damage")) or 0
	local shots = math.max(math.Round(tonumber(wep:GetStatL("Primary.NumShots")) or 1), 1)
	add("Dégâts", shots > 1 and (math.Round(dmg) .. " × " .. shots) or tostring(math.Round(dmg)), dmg * math.max(math.Round(shots * 0.75), 1) / 100)

	if not isMelee then
		local rpm = tonumber(wep:GetStatL("Primary.RPM_Displayed") or wep:GetStatL("Primary.RPM")) or 0
		add("Cadence", math.Round(rpm) .. " coups/min", rpm / 1200)

		local kick = math.abs((tonumber(wep:GetStatL("Primary.KickUp")) or 0) + (tonumber(wep:GetStatL("Primary.KickDown")) or 0)) / 2
		local stab = math.Clamp(1 - kick, 0, 1)
		add("Stabilité", math.Round(stab * 100) .. " %", stab)

		local spread = tonumber(wep:GetStatL("Primary.Spread")) or 0
		add("Précision (hanche)", string.format("%.2f°", spread * AccToDeg), 1 - spread / 0.045)

		if wep:GetStatL("Secondary.IronSightsEnabled", false) then
			local iron = tonumber(wep:GetStatL("Primary.IronAccuracy")) or 0
			add("Précision (visée)", string.format("%.2f°", iron * AccToDeg), 1 - iron / 0.045)
		end

		local range = tonumber(wep:GetStatL("Primary.Range")) or 0
		if range > 0 then
			local m = range * 0.0254
			add("Portée", math.Round(m) .. " m", m / 1000)
		end

		local clip = tonumber(wep:GetStatL("Primary.ClipSize")) or 0
		if clip > 0 then
			local plus = wep.CanChamber and wep:CanChamber() and " + 1" or ""
			add("Chargeur", clip .. plus .. " coups", clip / 100)
		end
	end

	local move = tonumber(wep:GetStatL("RegularMoveSpeedMultiplier", 1)) or 1
	if sv_weight and sv_weight:GetBool() then
		add("Mobilité", math.Round(move * 100) .. " %", (move - 0.8) / 0.2)
	end

	if wep.CanBeJammed and wep:CanBeJammed() then
		local cond = math.Clamp(1 - wep:GetJamFactor() * 0.01, 0, 1)
		add("État", math.Round(cond * 100) .. " %", cond)
	end

	return out
end

local function WeaponInfos(wep)
	local out = {}

	local function add(k, v)
		if v and tostring(v) ~= "" then
			out[#out + 1] = { k, tostring(v) }
		end
	end

	add("Type", WeaponType(wep))
	add("Catégorie", wep.Category and language.GetPhrase(wep.Category))
	add("Fabricant", wep.Manufacturer and language.GetPhrase(wep.Manufacturer))

	local an = game.GetAmmoName(wep:GetPrimaryAmmoType() or -1)
	if an and #an > 1 then
		local phrase = language.GetPhrase(an .. "_ammo")
		add("Munitions", phrase ~= (an .. "_ammo") and phrase or an)
	end

	local clip = tonumber(wep:GetStatL("Primary.ClipSize")) or 0
	if clip > 0 then add("Capacité", clip) end

	add("Auteur", wep.Author and string.Trim(wep.Author))

	local desc = ""
	if wep.Purpose and string.Trim(wep.Purpose) ~= "" then desc = language.GetPhrase(wep.Purpose) end
	if wep.Description and string.Trim(wep.Description) ~= "" then
		desc = (desc ~= "" and (desc .. "\n") or "") .. language.GetPhrase(wep.Description)
	end

	return out, desc
end

--[[----------------------------------------------------------------------
	Prereglages (data/tfa_sunset/<classe>.json, cote client uniquement)
------------------------------------------------------------------------]]
local function PresetPath(wep)
	return "tfa_sunset/" .. string.gsub(string.lower(wep:GetClass()), "[^%w_]", "_") .. ".json"
end

local function LoadPresets(wep)
	local raw = file.Read(PresetPath(wep), "DATA")
	local t = raw and util.JSONToTable(raw)

	return istable(t) and t or {}
end

local function SavePresets(wep, list)
	file.CreateDir("tfa_sunset")
	file.Write(PresetPath(wep), util.TableToJSON(list, true))
end

local function CurrentLoadout(wep)
	local atts = {}

	for cat, slot in pairs(wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and slot.sel and istable(slot.atts) and slot.atts[slot.sel] then
			atts[tostring(cat)] = slot.atts[slot.sel]
		end
	end

	return atts
end

-- prix des pieces du prereglage pas encore acquises sur cette arme
local function PresetCout(wep, preset)
	local want = istable(preset.atts) and preset.atts or {}
	local total = 0

	for cat, slot in pairs(wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) then
			local target = want[tostring(cat)]

			if target and table.KeyFromValue(slot.atts, target) then
				total = total + AccCout(wep, target)
			end
		end
	end

	return total
end

local function ApplyPreset(wep, preset)
	local want = istable(preset.atts) and preset.atts or {}
	local cout = PresetCout(wep, preset)

	if not PeutPayer(cout) then
		RefusArgent(cout, "ce préréglage")
		return
	end

	-- d'abord retirer, puis poser (dependances / exclusions)
	for cat, slot in pairs(wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) then
			local cur = slot.sel and slot.atts[slot.sel]

			if cur and cur ~= want[tostring(cat)] and wep:CanAttach(cur, true) then
				wep:SetTFAAttachment(cat, -1, true)
			end
		end
	end

	for cat, slot in pairs(wep.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) then
			local target = want[tostring(cat)]
			local cur = slot.sel and slot.atts[slot.sel]

			if target and cur ~= target then
				local id = table.KeyFromValue(slot.atts, target)

				if id and wep:CanAttach(target) then
					wep:SetTFAAttachment(cat, id, true)
				end
			end
		end
	end

	surface.PlaySound("weapons/smg1/switch_single.wav")
end

--[[----------------------------------------------------------------------
	Panneau (interface immediate : zones cliquables recalculees a chaque image)
------------------------------------------------------------------------]]
local TABS = {
	{ id = "custom", label = "PERSONNALISER" },
	{ id = "stats", label = "STATISTIQUES" },
	{ id = "infos", label = "INFOS" }
}

local PANEL = {}

local function IsSuperAdmin()
	local ply = LocalPlayer()

	return IsValid(ply) and ply:IsSuperAdmin()
end

-- config equivalente au cadrage automatique actuel (point de depart de l'edition)
local function AutoVitrine(wep)
	local b = wep.SunsetBounds or { center = Vector(20, -4, -6), len = 32, height = 9 }
	-- l'auto prend le plus contraignant entre la longueur et la hauteur
	local l = math.max(b.len, (b.height or 0) * (0.58 / 0.42) * ScrW() / ScrH())

	return { c = { b.center.x, b.center.y, b.center.z }, l = l, a = { 0, 0, 0 } }
end

-- curseurs de l'editeur : { libelle, min, max, pas, lire, ecrire, format }
local EDIT_ROWS = {
	{ "Horizontal", -40, 150, 0.25, function(c) return c.c[1] end, function(c, v) c.c[1] = v end, "%.2f" },
	{ "Vertical", -60, 80, 0.25, function(c) return -c.c[3] end, function(c, v) c.c[3] = -v end, "%.2f" },
	{ "Taille", 0, 247, 0.5, function(c) return 250 - c.l end, function(c, v) c.l = 250 - v end, "%.1f" },
	{ "Rotation", -180, 180, 1, function(c) return c.a[2] end, function(c, v) c.a[2] = v end, "%.0f°" },
	{ "Inclinaison", -90, 90, 1, function(c) return c.a[1] end, function(c, v) c.a[1] = v end, "%.0f°" },
	{ "Roulis", -180, 180, 1, function(c) return c.a[3] end, function(c, v) c.a[3] = v end, "%.0f°" },
	{ "Profondeur", -60, 60, 0.25, function(c) return c.c[2] end, function(c, v) c.c[2] = v end, "%.2f" }
}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(false)
	self:SetPaintedManually(false)
	self:SetAlpha(0)

	self.Tab = "custom"
	self.Slot = nil -- emplacement ouvert (cat)
	self.Scroll = 0
	self.Hits = {}
	self.PrevHits = {}
	self.Drag = nil
	self.LastPress = 0
	self.Menu = nil -- "options" | "presets"
	self.StickerSel = nil
	self.StickerRot = 0
	self.StickerSize = 4 -- unites

	S.ResetView(true)
end

function PANEL:SetWeapon(wep)
	if S.StickersAllowed and S.StickersAllowed(LocalPlayer()) and S.PrechargerStickers then
		S.PrechargerStickers()
	end

	self.Wep = wep
	self.Slots = BuildSlots(wep)
	self.Presets = LoadPresets(wep)

	if #self.Slots == 0 then
		self.Tab = "stats"
	end
end

function PANEL:Hit(x, y, w, h, id, fn, cursor)
	self.Hits[#self.Hits + 1] = { x, y, w, h, id, fn }
end

function PANEL:IsHover(id)
	return self.HoverId == id
end

function PANEL:FindHit(list, mx, my)
	for i = #list, 1, -1 do
		local h = list[i]

		if mx >= h[1] and my >= h[2] and mx <= h[1] + h[3] and my <= h[2] + h[4] then
			return h
		end
	end
end

function PANEL:Think()
	local wep = self.Wep

	if not IsValid(wep) then
		self:Remove()
		return
	end

	local p = S.Progress(wep)
	self:SetAlpha(math.Clamp((p - 0.15) * 1.6, 0, 1) * 255)

	if ScrW() ~= self:GetWide() or ScrH() ~= self:GetTall() then
		self:SetSize(ScrW(), ScrH())
	end

	-- rotation / deplacement a la souris
	if self.Drag then
		if not input.IsMouseDown(self.Drag.button) then
			self.Drag = nil
			self:MouseCapture(false)
		else
			local mx, my = input.GetCursorPos()
			local dx, dy = mx - self.Drag.x, my - self.Drag.y
			self.Drag.x, self.Drag.y = mx, my
			local v = S.View

			if self.Drag.button == MOUSE_LEFT then
				v.yaw = math.NormalizeAngle(v.yaw + dx * 0.35)
				v.pitch = math.Clamp(v.pitch + dy * 0.35, -80, 80)
			else
				v.panx = math.Clamp(v.panx + dx / ScrW(), -0.35, 0.35)
				v.pany = math.Clamp(v.pany + dy / ScrH(), -0.3, 0.3)
			end
		end
	end

	if self.SliderDrag then
		if input.IsMouseDown(MOUSE_LEFT) then
			self:UpdateSlider()
		else
			self.SliderDrag = nil
		end
	end

	-- lissage de la camera
	local k = 1 - math.exp(-RealFrameTime() * 12)
	local v, s = S.View, S.ViewS
	s.yaw = s.yaw + math.AngleDifference(v.yaw, s.yaw) * k
	s.pitch = Lerp(k, s.pitch, v.pitch)
	s.panx = Lerp(k, s.panx, v.panx)
	s.pany = Lerp(k, s.pany, v.pany)
	s.zoom = Lerp(k, s.zoom, v.zoom)
end

function PANEL:OnMousePressed(code)
	local mx, my = self:CursorPos()
	local hit = self:FindHit(self.PrevHits, mx, my)

	if hit and code == MOUSE_LEFT then
		if hit[6] then hit[6]() end
		return
	end

	if self.Menu then
		self.Menu = nil
		return
	end

	-- onglet STICKERS : clic gauche = poser, clic droit = tourner
	if self.Tab == "stickers" and self.StickerSel then
		if code == MOUSE_LEFT then
			self:PlaceSticker()
		elseif code == MOUSE_RIGHT then
			self.StickerRot = (self.StickerRot + 15) % 360
		end

		return
	end

	if code == MOUSE_MIDDLE then
		S.ResetView()
		return
	end

	if code == MOUSE_LEFT then
		if RealTime() - self.LastPress < 0.3 then
			S.ResetView()
			self.LastPress = 0
			return
		end

		self.LastPress = RealTime()
	end

	if code == MOUSE_LEFT or code == MOUSE_RIGHT then
		local x, y = input.GetCursorPos()
		self.Drag = { button = code, x = x, y = y }
		self:MouseCapture(true)
	end
end

function PANEL:OnMouseReleased(code)
	if self.Drag and self.Drag.button == code then
		self.Drag = nil
		self:MouseCapture(false)
	end
end

function PANEL:OnMouseWheeled(delta)
	local mx, my = self:CursorPos()

	if self.BarRect and self.Tab == "custom" and my >= self.BarRect[2] and my <= self.BarRect[2] + self.BarRect[4] then
		self.Scroll = self.Scroll - delta * 60
		return true
	end

	if self.Editor and mx >= ScrW() - ScrH() / 1080 * 410 then
		return true
	end

	if self.Tab == "stickers" and self.StickerSel then
		self.StickerSize = math.Clamp(self.StickerSize * (1 + delta * 0.08), 1, 20)
		return true
	end

	local g = self.StkGridRect
	if self.Tab == "stickers" and g and mx >= g[1] and mx <= g[1] + g[3] + 20 and my >= g[2] and my <= g[2] + g[4] then
		self.StkRow = (self.StkRow or 0) - delta
		return true
	end

	S.View.zoom = math.Clamp(S.View.zoom * (1 - delta * 0.08), 0.45, 1.8)
	return true
end

local function MyStickers(wep)
	local e = S.GetStickers and S.GetStickers(LocalPlayer(), wep:GetClass())
	return e and e.list or {}
end

-- icone de menu : la texture VTF du sticker, remise a l'endroit pour l'affichage a plat
local stickerIcons = {}

local function StickerIcon(def)
	local m = stickerIcons[def.id]

	if not m then
		m = CreateMaterial("tfasunset_ui_" .. def.id, "UnlitGeneric", {
			["$basetexture"] = def.decal,
			["$translucent"] = 1,
			["$vertexalpha"] = 1,
			["$vertexcolor"] = 1,
			["$basetexturetransform"] = "center .5 .5 scale 1 -1 rotate 0 translate 0 0"
		})

		stickerIcons[def.id] = m
	end

	return m
end

local function Qty(id)
	return (id and S.StickerInv and S.StickerInv[id]) or 0
end

-- une action est partie au serveur, on attend sa reponse
local function Attente()
	return S.StickerAttente and RealTime() < S.StickerAttente
end

local function Prix(devise)
	local v = S.StickerPrix[devise] or 0
	return string.Replace(string.Comma(v), ",", " ")
end

function PANEL:PlaceSticker()
	local wep = self.Wep
	if Attente() then return end

	if #MyStickers(wep) >= S.StickerMax or Qty(self.StickerSel) < 1 then
		surface.PlaySound("buttons/button10.wav")
		return
	end

	local mx, my = self:CursorPos()
	local d, h, side, _, inside = wep:SunsetStickerHit(mx, my)

	if not d or not inside then
		surface.PlaySound("buttons/button10.wav")
		return
	end

	S.PoserSticker(wep:GetClass(), { s = self.StickerSel, d = d, h = h, c = side, t = self.StickerSize, r = self.StickerRot })
	surface.PlaySound("weapons/smg1/switch_single.wav")

	-- dernier exemplaire : on sort du mode pose
	if Qty(self.StickerSel) <= 1 then
		self.StickerSel = nil
	end
end

-- apercu du sticker sous la souris (taille reelle a la profondeur de l'arme)
function PANEL:PaintStickerPreview(sc)
	local def = self.StickerSel and S.StickerById[self.StickerSel]
	if not def then return end

	local mx, my = self:CursorPos()
	if self:FindHit(self.PrevHits, mx, my) then return end

	local d, _, _, pxPerUnit, inside = self.Wep:SunsetStickerHit(mx, my)
	local on = d and inside
	local size = (d and pxPerUnit) and (self.StickerSize * pxPerUnit) or sc * 90

	surface.SetMaterial(StickerIcon(def))
	surface.SetDrawColor(255, on and 255 or 120, on and 255 or 120, on and 220 or 120)
	surface.DrawTexturedRectRotated(mx, my, size, size, -self.StickerRot)
end

-- double clic de confirmation (achat, grattage) : 1er clic arme, 2e execute
function PANEL:Confirme(key)
	local c = self.StkConfirm

	if c and c.key == key and RealTime() < c.t then
		self.StkConfirm = nil
		return true
	end

	self.StkConfirm = { key = key, t = RealTime() + 3 }
	surface.PlaySound("ui/buttonclick.wav")
	return false
end

function PANEL:Armed(key)
	local c = self.StkConfirm
	return c and c.key == key and RealTime() < c.t
end

-- bouton rectangulaire de l'onglet stickers
function PANEL:StkButton(x, y, w, h, sc, id, label, style, enabled, fn)
	local hov = enabled and self:IsHover(id)
	local out, fill, col = C.outline, C.card, C.text

	if not enabled then
		col = Color(C.text.r, C.text.g, C.text.b, 90)
	elseif style == "accent" then
		out = C.accent
		fill = hov and C.accentSoft or C.card
		col = C.accent
	elseif style == "danger" then
		out = C.bad
		fill = hov and C.badSoft or C.card
		col = C.bad
	elseif hov then
		out = C.outlineHover
		fill = C.cardHover
	end

	Framed(6, x, y, w, h, math.max(2, math.Round(sc * 2)), out, fill)
	draw.SimpleText(Fit(label, F("Bold", 14), w - sc * 12), F("Bold", 14), x + w / 2, y + h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if enabled then
		self:Hit(x, y, w, h, id, fn)
	else
		self:Hit(x, y, w, h, id)
	end
end

function PANEL:PaintStickers(x, y, bw, bh, sc)
	local wep = self.Wep
	local pad = sc * 14

	if wep.ViewModelFlip then
		draw.SimpleText("Stickers pas encore disponibles sur cette arme (modèle inversé)", F("Medium", 18), x + bw / 2, y + bh / 2, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local busy = Attente()
	local placed = MyStickers(wep)
	local detailW = sc * 390
	local gx, gy = x + pad, y + pad
	local gw = bw - pad * 3 - detailW

	-- ---------- en-tete : filtres + stickers poses sur l'arme ----------
	local nMiens = 0
	for _, def in ipairs(S.StickerList) do
		if Qty(def.id) > 0 then nMiens = nMiens + 1 end
	end

	local fF = F("Bold", 13)
	surface.SetFont(fF)
	local fx = gx
	local filtres = { { "tous", "TOUS (" .. #S.StickerList .. ")" }, { "miens", "MES STICKERS (" .. nMiens .. ")" } }

	for _, f in ipairs(filtres) do
		local fw = surface.GetTextSize(f[2]) + sc * 24
		local id = "stk_filtre_" .. f[1]
		local on = (self.StkFiltre or "tous") == f[1]
		Framed(12, fx, gy, fw, sc * 26, math.max(1, math.Round(sc * 1.5)), on and C.accent or C.outline, on and C.accentSoft or C.card)
		draw.SimpleText(f[2], fF, fx + fw / 2, gy + sc * 13, on and C.accent or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		self:Hit(fx, gy, fw, sc * 26, id, function()
			self.StkFiltre = f[1]
			self.StkRow = 0
			surface.PlaySound("ui/buttonclick.wav")
		end)
		fx = fx + fw + sc * 8
	end

	-- stickers poses sur cette arme (2 clics pour gratter : le sticker est detruit)
	local cs = sc * 30
	local px = gx + gw - #placed * (cs + sc * 6) + sc * 6
	draw.SimpleText("Sur cette arme : " .. #placed .. " / " .. S.StickerMax, F("Medium", 13), px - sc * 10, gy + sc * 13, C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	for i, st in ipairs(placed) do
		local def = S.StickerById[st.s]
		local bx = px + (i - 1) * (cs + sc * 6)
		local id = "stk_gratte_" .. i
		local hovS = self:IsHover(id)
		local armed = self:Armed(id)
		local grace = S.StickerGraceRestant and S.StickerGraceRestant(st) or 0

		Framed(5, bx, gy - sc * 2, cs, cs, math.max(1, math.Round(sc * 1.5)), (hovS or armed) and C.bad or (grace > 0 and C.accent or C.outline), C.card)

		if def then
			surface.SetMaterial(StickerIcon(def))
			surface.SetDrawColor(255, 255, 255, (hovS or armed) and 90 or 255)
			surface.DrawTexturedRectRotated(bx + cs / 2, gy - sc * 2 + cs / 2, cs - sc * 4, cs - sc * 4, -st.r)
		end

		if hovS or armed then
			RotRect(bx + cs / 2, gy - sc * 2 + cs / 2, cs * 0.55, math.max(2, sc * 3), 45, C.bad)
			RotRect(bx + cs / 2, gy - sc * 2 + cs / 2, cs * 0.55, math.max(2, sc * 3), -45, C.bad)
		end

		-- compte a rebours du retrait gratuit
		if grace > 0 then
			local bh3 = sc * 12
			Box(3, bx + sc * 2, gy - sc * 2 + cs - bh3 - sc * 2, cs - sc * 4, bh3, C.accent)
			draw.SimpleText(math.ceil(grace) .. " s", F("Bold", 10), bx + cs / 2, gy - sc * 2 + cs - sc * 2 - bh3 / 2, Color(20, 16, 10), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		self:Hit(bx, gy - sc * 2, cs, cs, id, function()
			if busy then return end

			-- dans le delai : retrait gratuit en un clic ; apres : grattage en deux clics
			if grace > 0 or self:Confirme(id) then
				S.GratterSticker(wep:GetClass(), i)
				surface.PlaySound("weapons/smg1/switch_burst.wav")
			end
		end)

		if hovS or armed then
			if grace > 0 then
				self.StkTip = ("Retirer gratuitement (exemplaire rendu) : encore %d s"):format(math.ceil(grace))
				self.StkTipOk = true
			else
				self.StkTip = armed and "Clique encore pour gratter : le sticker sera détruit" or "Gratter ce sticker (détruit)"
				self.StkTipOk = false
			end
		end
	end

	-- ---------- grille du catalogue ----------
	local list = {}
	for _, def in ipairs(S.StickerList) do
		if (self.StkFiltre or "tous") == "tous" or Qty(def.id) > 0 then
			list[#list + 1] = def
		end
	end

	local cw, ch, gap = sc * 92, sc * 100, sc * 8
	local gridY = gy + sc * 36
	local gridH = y + bh - pad - gridY
	local cols = math.max(1, math.floor((gw + gap) / (cw + gap)))
	local rowsVis = math.max(1, math.floor((gridH + gap) / (ch + gap)))
	local rows = math.ceil(#list / cols)
	self.StkRow = math.Clamp(self.StkRow or 0, 0, math.max(rows - rowsVis, 0))
	self.StkGridRect = { gx, gridY, gw, gridH }

	if #list == 0 then
		draw.SimpleText("Tu n'as encore aucun sticker : achète-en dans « Tous ».", F("Medium", 16), gx + gw / 2, gridY + gridH / 2, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	for i, def in ipairs(list) do
		local r = math.floor((i - 1) / cols) - self.StkRow

		if r >= 0 and r < rowsVis then
			local cx = gx + ((i - 1) % cols) * (cw + gap)
			local cy = gridY + r * (ch + gap)
			local qty = Qty(def.id)

			self:Card(cx, cy, cw, ch, sc, "stk_" .. def.id, {
				label = def.nom,
				icon = StickerIcon(def),
				selected = self.StkFocus == def.id or self.StickerSel == def.id,
				fn = function()
					self.StkFocus = def.id
					self.StkConfirm = nil
					surface.PlaySound("ui/buttonclick.wav")
				end
			})

			-- exemplaires possedes
			if qty > 0 then
				local t = "x" .. qty
				local f = F("Bold", 12)
				surface.SetFont(f)
				local tw = surface.GetTextSize(t) + sc * 10
				Box(4, cx + cw - tw - sc * 4, cy + sc * 4, tw, sc * 18, C.accent)
				draw.SimpleText(t, f, cx + cw - tw / 2 - sc * 4, cy + sc * 13, Color(20, 16, 10), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end

	-- barre de defilement
	if rows > rowsVis then
		local sx = gx + gw + pad * 0.4
		local th = gridH * rowsVis / rows
		local ty = gridY + (gridH - th) * (self.StkRow / math.max(rows - rowsVis, 1))
		Box(2, sx, gridY, math.max(3, sc * 4), gridH, C.faint)
		Box(2, sx, ty, math.max(3, sc * 4), th, C.accent)
	end

	-- ---------- panneau de detail ----------
	local dx, dy, dh = x + bw - pad - detailW, y + pad, bh - pad * 2
	Framed(8, dx, dy, detailW, dh, 2, C.outline, C.card)
	self:Hit(dx, dy, detailW, dh, "stk_detail")

	local def = S.StickerById[self.StkFocus or ""]
	local ip = sc * 14

	if not def then
		draw.SimpleText("Choisis un sticker dans la liste", F("Bold", 17), dx + detailW / 2, dy + dh * 0.4, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Chaque exemplaire se pose une fois (gratté = détruit)", F("Medium", 13), dx + detailW / 2, dy + dh * 0.4 + sc * 26, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		local qty = Qty(def.id)
		local isz = sc * 92

		surface.SetMaterial(StickerIcon(def))
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(dx + ip, dy + ip, isz, isz)

		local tx = dx + ip * 2 + isz
		draw.SimpleText(Fit(def.nom, F("Bold", 18), detailW - (tx - dx) - ip), F("Bold", 18), tx, dy + ip + sc * 4, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(qty > 0 and ("Tu en as " .. qty) or "Tu n'en as pas", F("Medium", 14), tx, dy + ip + sc * 30, qty > 0 and C.accent or C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local ply = LocalPlayer()
		local money = (ply.getDarkRPVar and ply:getDarkRPVar("money")) or 0
		local coins = (ply.GetSunCoins and ply:GetSunCoins()) or 0
		draw.SimpleText("Solde : " .. string.Replace(string.Comma(math.floor(tonumber(money) or 0)), ",", " ") .. " $  ·  " .. string.Comma(math.floor(tonumber(coins) or 0)) .. " Suncoins",
			F("Medium", 12), tx, dy + ip + sc * 52, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		-- achat (2 clics)
		draw.SimpleText("Acheter 1 exemplaire :", F("Medium", 13), dx + ip, dy + ip + isz + sc * 8, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local by = dy + ip + isz + sc * 26
		local bw2 = (detailW - ip * 3) / 2
		local bh2 = sc * 36

		for k, devise in ipairs({ "argent", "suncoins" }) do
			local id = "stk_achat_" .. devise
			local label = self:Armed(id) and "CONFIRMER ?"
				or (Prix(devise) .. (devise == "argent" and " $" or " SUNCOINS"))

			self:StkButton(dx + ip + (k - 1) * (bw2 + ip), by, bw2, bh2, sc, id, label, "accent", not busy, function()
				if self:Confirme(id) then
					S.AcheterSticker(def.id, devise)
				end
			end)
		end

		-- pose
		local py = by + bh2 + sc * 10
		local posing = self.StickerSel == def.id
		local canPose = qty > 0 and #placed < S.StickerMax and not busy
		local labelPose = posing and "TERMINER LA POSE"
			or (qty < 1 and "ACHÈTE-LE POUR LE POSER" or (#placed >= S.StickerMax and "ARME PLEINE (4 STICKERS)" or "POSER SUR L'ARME"))

		-- dernier sticker pose encore dans son delai de retrait gratuit
		local dernier, dernierGrace

		for i, st in ipairs(placed) do
			local g = S.StickerGraceRestant and S.StickerGraceRestant(st) or 0

			if g > 0 and (not dernier or (st.p or 0) >= (placed[dernier].p or 0)) then
				dernier, dernierGrace = i, g
			end
		end

		local poseW = dernier and (detailW - ip * 3) / 2 or (detailW - ip * 2)

		self:StkButton(dx + ip, py, poseW, bh2, sc, "stk_pose", labelPose, nil, posing or canPose, function()
			if posing then
				self.StickerSel = nil
			else
				self.StickerSel = def.id
			end

			surface.PlaySound("ui/buttonclick.wav")
		end)

		-- annuler le dernier sticker pose : retire gratuitement, exemplaire rendu
		if dernier then
			self:StkButton(dx + ip * 2 + poseW, py, poseW, bh2, sc, "stk_annuler", "ANNULER · " .. math.ceil(dernierGrace) .. " s", "accent", not busy, function()
				S.GratterSticker(wep:GetClass(), dernier)
				surface.PlaySound("weapons/smg1/switch_burst.wav")
			end)

			if self:IsHover("stk_annuler") then
				self.StkTip = "Retire le dernier sticker posé : ton exemplaire t'est rendu"
				self.StkTipOk = true
			end
		end

		-- aide / message du serveur
		local ly = py + bh2 + sc * 10
		local msg = S.StickerMsg

		if busy then
			draw.SimpleText("En attente du serveur…", F("Medium", 13), dx + ip, ly, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		elseif msg and RealTime() - msg.t < 5 then
			for i, line in ipairs(Wrap(msg.text, F("Medium", 13), detailW - ip * 2)) do
				draw.SimpleText(line, F("Medium", 13), dx + ip, ly + (i - 1) * sc * 17, msg.ok and C.accent or C.bad, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end
		elseif self.StkTip then
			draw.SimpleText(Fit(self.StkTip, F("Medium", 13), detailW - ip * 2), F("Medium", 13), dx + ip, ly, self.StkTipOk and C.accent or C.bad, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		elseif posing then
			for i, line in ipairs(Wrap("Clic gauche sur l'arme : poser (1 exemplaire)   ·   Molette : taille   ·   Clic droit : tourner", F("Medium", 13), detailW - ip * 2)) do
				draw.SimpleText(line, F("Medium", 13), dx + ip, ly + (i - 1) * sc * 17, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end
		end
	end

	self.StkTip = nil
	self.StkTipOk = nil
end

function PANEL:OnRemove()
	if self.Drag then
		self:MouseCapture(false)
	end

	self:CloseEditor()
end

function PANEL:OpenEditor()
	local wep = self.Wep
	local class = wep:GetClass()
	local cfg = S.Vitrines[class]

	S.EditClass = class
	S.EditCfg = cfg and table.Copy(cfg) or AutoVitrine(wep)
	self.Editor = true
	self.EditDirty = false
	self.Menu = nil
	S.ResetView()
end

function PANEL:CloseEditor()
	if S.EditClass then
		S.EditClass, S.EditCfg = nil, nil
	end

	self.Editor = false
	self.SliderDrag = nil
end

function PANEL:PaintEditor(w, h, sc)
	local cfg = S.EditCfg
	if not self.Editor or not cfg then return end

	local wep = self.Wep
	local m = sc * 30
	local pw = sc * 380
	local pad = sc * 16
	local rowH = sc * 56
	local x = w - m - pw
	local y = sc * 104
	local ph = pad + sc * 52 + #EDIT_ROWS * rowH + sc * 58 + pad

	Framed(8, x, y, pw, ph, 2, C.outline, C.panel)
	self:Hit(x, y, pw, ph, "editeur_fond")

	-- titre
	draw.SimpleText("Réglage de la vitrine", F("Bold", 19), x + pad, y + pad, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	local sous = S.Vitrines[wep:GetClass()] and "Réglage enregistré" or "Cadrage automatique"
	if self.EditDirty then sous = "Modifié, non enregistré" end
	draw.SimpleText(wep:GetClass() .. "  ·  " .. sous, F("Medium", 13), x + pad, y + pad + sc * 26, self.EditDirty and C.accent or C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local fL, fV = F("Medium", 15), F("Bold", 15)
	local bsz = sc * 24
	local ry = y + pad + sc * 52

	for i, row in ipairs(EDIT_ROWS) do
		local v = row[5](cfg)
		draw.SimpleText(row[1], fL, x + pad, ry + sc * 4, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(string.format(row[7], v), fV, x + pw - pad, ry + sc * 4, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		local ty = ry + sc * 26
		local tx = x + pad + bsz + sc * 8
		local tw = pw - pad * 2 - (bsz + sc * 8) * 2

		-- boutons - / + pour le reglage fin
		for k = 0, 1 do
			local id = "ed_" .. i .. "_" .. k
			local bx = k == 0 and (x + pad) or (x + pw - pad - bsz)
			local hovB = self:IsHover(id)
			Framed(5, bx, ty, bsz, bsz, math.max(1, math.Round(sc * 1.5)), hovB and C.accent or C.outline, hovB and C.cardHover or C.card)
			Bar(bx + bsz * 0.28, ty + bsz / 2 - sc, bsz * 0.44, math.max(2, sc * 2), C.text)
			if k == 1 then Bar(bx + bsz / 2 - sc, ty + bsz * 0.28, math.max(2, sc * 2), bsz * 0.44, C.text) end

			self:Hit(bx, ty, bsz, bsz, id, function()
				local nv = math.Clamp(row[5](cfg) + (k == 0 and -row[4] or row[4]), row[2], row[3])
				row[6](cfg, nv)
				self.EditDirty = true
			end)
		end

		-- piste du curseur
		local t = math.Clamp((v - row[2]) / (row[3] - row[2]), 0, 1)
		local th = math.max(4, sc * 6)
		local cy = ty + bsz / 2
		Box(3, tx, cy - th / 2, tw, th, C.faint)
		Box(3, tx, cy - th / 2, math.max(tw * t, th), th, C.accent)
		Circle(tx + tw * t, cy, sc * 8, C.text, 16)

		self:Hit(tx - sc * 6, ty, tw + sc * 12, bsz, "ed_piste_" .. i, function()
			self.SliderDrag = { row = row, x = tx, w = tw }
			self:UpdateSlider()
		end)

		ry = ry + rowH
	end

	-- boutons du bas
	local by = ry + sc * 12
	local gap = sc * 8
	local bw = (pw - pad * 2 - gap * 2) / 3
	local bh = sc * 38
	local fB = F("Bold", 14)

	local buttons = {
		{ "ed_sauver", "ENREGISTRER", true, function()
			S.SauverVitrine(wep:GetClass(), S.EditCfg)
			self.EditDirty = false
			surface.PlaySound("buttons/button14.wav")
			chat.AddText(C.accent, "[Armes] ", C.text, "Vitrine de " .. wep:GetClass() .. " enregistrée pour tout le serveur.")
		end },
		{ "ed_auto", "AUTO", false, function()
			S.SauverVitrine(wep:GetClass(), nil)
			S.EditCfg = AutoVitrine(wep)
			self.EditDirty = false
			surface.PlaySound("ui/buttonclick.wav")
			chat.AddText(C.accent, "[Armes] ", C.text, "Vitrine de " .. wep:GetClass() .. " remise en cadrage automatique.")
		end },
		{ "ed_copier", "COPIER", false, function()
			local c = S.EditCfg
			SetClipboardText(string.format('["%s"] = { c = { %.2f, %.2f, %.2f }, l = %.2f, a = { %.1f, %.1f, %.1f } },',
				wep:GetClass(), c.c[1], c.c[2], c.c[3], c.l, c.a[1], c.a[2], c.a[3]))
			surface.PlaySound("ui/buttonclick.wav")
			chat.AddText(C.accent, "[Armes] ", C.text, "Réglage copié dans le presse-papiers.")
		end }
	}

	for i, b in ipairs(buttons) do
		local bx = x + pad + (i - 1) * (bw + gap)
		local hovB = self:IsHover(b[1])
		local fill = b[3] and (hovB and C.accentSoft or C.card) or (hovB and C.cardHover or C.card)
		Framed(6, bx, by, bw, bh, math.max(2, math.Round(sc * 2)), (b[3] or hovB) and C.accent or C.outline, fill)
		draw.SimpleText(b[2], fB, bx + bw / 2, by + bh / 2, b[3] and C.accent or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		self:Hit(bx, by, bw, bh, b[1], b[4])
	end
end

function PANEL:UpdateSlider()
	local d = self.SliderDrag
	if not d or not S.EditCfg then return end

	local mx = self:CursorPos()
	local row = d.row
	local t = math.Clamp((mx - d.x) / d.w, 0, 1)
	local v = row[2] + t * (row[3] - row[2])
	v = math.Round(v / row[4]) * row[4]

	row[6](S.EditCfg, math.Clamp(v, row[2], row[3]))
	self.EditDirty = true
end

-- boutons du haut a gauche (options, reglage vitrine)
function PANEL:IconButton(x, y, size, id, fn, painter, active)
	local hov = self:IsHover(id)
	Framed(8, x, y, size, size, 2, (hov or active) and C.accent or C.outline, hov and C.cardHover or C.panel)
	painter(x + size / 2, y + size / 2, size, active)
	self:Hit(x, y, size, size, id, fn)
end

local function PaintGear(cx, cy, size)
	local r = size * 0.22
	for i = 0, 7 do
		local a = i * 45
		local rad = math.rad(a)
		RotRect(cx + math.cos(rad) * r * 1.25, cy - math.sin(rad) * r * 1.25, size * 0.12, size * 0.14, a, C.text)
	end
	Circle(cx, cy, r * 1.1, C.text)
	Circle(cx, cy, r * 0.5, C.panel, 16)
end

local function PaintWrench(cx, cy, size, on)
	local col = on and C.accent or C.text
	RotRect(cx + size * 0.05, cy + size * 0.05, size * 0.11, size * 0.44, 45, col)
	Circle(cx - size * 0.12, cy - size * 0.12, size * 0.15, col)
	RotRect(cx - size * 0.17, cy - size * 0.17, size * 0.12, size * 0.12, 45, C.panel)
end

function PANEL:PaintTop(w, h, sc)
	local wep = self.Wep

	-- titre centre
	local title = language.GetPhrase(wep.PrintName or wep:GetClass())
	local fTitle = F("Bold", 44)
	ShadowText(title, fTitle, w / 2, sc * 20, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	surface.SetFont(fTitle)
	local tw, th = surface.GetTextSize(title)
	Bar(w / 2 - tw * 0.3, sc * 20 + th + sc * 2, tw * 0.6, math.max(1, sc * 2), Color(255, 255, 255, 70))
	ShadowText(WeaponType(wep), F("Medium", 19), w / 2, sc * 20 + th + sc * 8, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	-- boutons haut gauche
	local bs = sc * 50
	local m = sc * 30

	self:IconButton(m, m, bs, "btn_options", function()
		self.Menu = self.Menu ~= "options" and "options" or nil
	end, PaintGear, self.Menu == "options")

	-- reglage de la vitrine de l'arme : superadmins seulement (verifie aussi par le serveur)
	if IsSuperAdmin() then
		self:IconButton(m + bs + sc * 12, m, bs, "btn_vitrine", function()
			if self.Editor then
				self:CloseEditor()
			else
				self:OpenEditor()
			end

			surface.PlaySound("ui/buttonclick.wav")
		end, PaintWrench, self.Editor)
	end

	-- boutons haut droite : prereglages + fermer
	local cs = bs
	local cx = w - m - cs
	local hovClose = self:IsHover("btn_fermer")
	Framed(8, cx, m, cs, cs, 2, hovClose and C.bad or C.outline, hovClose and C.cardHover or C.panel)
	RotRect(cx + cs / 2, m + cs / 2, cs * 0.5, sc * 4, 45, C.text)
	RotRect(cx + cs / 2, m + cs / 2, cs * 0.5, sc * 4, -45, C.text)
	self:Hit(cx, m, cs, cs, "btn_fermer", function()
		RunConsoleCommand("impulse", tostring(TFA.INSPECTION_IMPULSE))
	end)

	local fBtn = F("Bold", 18)
	surface.SetFont(fBtn)
	local lw = surface.GetTextSize("Préréglages")
	local pw = lw + sc * 64
	local px = cx - sc * 12 - pw
	local hovP = self:IsHover("btn_presets") or self.Menu == "presets"
	Framed(8, px, m, pw, bs, 2, hovP and C.accent or C.outline, hovP and C.cardHover or C.panel)

	for i = 0, 2 do
		local ly = m + bs * 0.34 + i * bs * 0.16
		Bar(px + sc * 18, ly - sc * 1.5, sc * 4, sc * 4, C.text)
		Bar(px + sc * 26, ly - sc * 1, sc * 14, sc * 3, C.text)
	end

	draw.SimpleText("Préréglages", fBtn, px + sc * 50, m + bs / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	self:Hit(px, m, pw, bs, "btn_presets", function()
		self.Menu = self.Menu ~= "presets" and "presets" or nil
		self.Presets = LoadPresets(self.Wep)
	end)

	self.PresetsAnchor = { px, m + bs + sc * 8, pw }
	self.OptionsAnchor = { m, m + bs + sc * 8 }
end

function PANEL:PaintOptionsMenu(sc)
	local a = self.OptionsAnchor
	if not a then return end

	local rows = {
		{ "Masquer le HUD", cv_hud, "cl_tfa_sunset_cacher_hud" },
		{ "Flou de l'arrière-plan", cv_flou, "cl_tfa_sunset_flou" }
	}

	local rw, rh = sc * 300, sc * 40
	local x, y = a[1], a[2]
	local hTot = rh * #rows + sc * 12
	Framed(8, x, y, rw, hTot, 2, C.outline, C.panel)
	self:Hit(x, y, rw, hTot, "menu_fond")

	local f = F("Medium", 16)

	for i, row in ipairs(rows) do
		local ry = y + sc * 6 + (i - 1) * rh
		local id = "opt_" .. i
		local on = row[2] and row[2]:GetBool() or false

		if self:IsHover(id) then
			Box(6, x + sc * 6, ry, rw - sc * 12, rh, C.faint)
		end

		draw.SimpleText(row[1], f, x + sc * 18, ry + rh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local sw, sh = sc * 38, sc * 20
		local sx, sy = x + rw - sc * 18 - sw, ry + (rh - sh) / 2
		Box(sh / 2, sx, sy, sw, sh, on and C.accent or Color(255, 255, 255, 40))
		Circle(on and (sx + sw - sh / 2) or (sx + sh / 2), sy + sh / 2, sh * 0.38, C.text, 16)

		self:Hit(x + sc * 6, ry, rw - sc * 12, rh, id, function()
			RunConsoleCommand(row[3], on and "0" or "1")
			surface.PlaySound("ui/buttonclick.wav")
		end)
	end
end

function PANEL:PaintPresetsMenu(sc, w)
	local a = self.PresetsAnchor
	if not a then return end

	local list = self.Presets or {}
	local rw, rh = sc * 320, sc * 40
	local x = math.min(a[1], w - sc * 30 - rw)
	local y = a[2]
	local n = math.min(#list, 8)
	local hTot = rh * (n + 1) + sc * 12 + (n > 0 and sc * 6 or 0)
	Framed(8, x, y, rw, hTot, 2, C.outline, C.panel)
	self:Hit(x, y, rw, hTot, "menu_fond")

	local f = F("Medium", 16)
	local ry = y + sc * 6

	for i = 1, n do
		local pr = list[i]
		local id = "pre_" .. i
		local idDel = "pre_del_" .. i

		if self:IsHover(id) then
			Box(6, x + sc * 6, ry, rw - sc * 12, rh, C.faint)
		end

		local count = table.Count(pr.atts or {})
		local cout = PresetCout(self.Wep, pr)
		local droite = cout > 0 and Dollars(cout) or (count .. " pièce" .. (count > 1 and "s" or ""))
		draw.SimpleText(Fit(pr.name or ("Préréglage " .. i), f, rw - sc * 150), f, x + sc * 18, ry + rh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(droite, F(cout > 0 and "Bold" or "Medium", 13), x + rw - sc * 52, ry + rh / 2, cout > 0 and (PeutPayer(cout) and C.accent or C.bad) or C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		self:Hit(x + sc * 6, ry, rw - sc * 50, rh, id, function()
			ApplyPreset(self.Wep, pr)
			self.Menu = nil
		end)

		local dx = x + rw - sc * 40
		local hovDel = self:IsHover(idDel)
		RotRect(dx + sc * 11, ry + rh / 2, sc * 14, sc * 3, 45, hovDel and C.bad or C.dim)
		RotRect(dx + sc * 11, ry + rh / 2, sc * 14, sc * 3, -45, hovDel and C.bad or C.dim)
		self:Hit(dx, ry + sc * 6, sc * 22, rh - sc * 12, idDel, function()
			table.remove(list, i)
			SavePresets(self.Wep, list)
			surface.PlaySound("ui/buttonclick.wav")
		end)

		ry = ry + rh
	end

	if n > 0 then
		Bar(x + sc * 12, ry + sc * 2, rw - sc * 24, math.max(1, sc), C.faint)
		ry = ry + sc * 6
	end

	local idSave = "pre_save"
	local hovSave = self:IsHover(idSave)
	if hovSave then Box(6, x + sc * 6, ry, rw - sc * 12, rh, C.accentSoft) end
	Plus(x + sc * 26, ry + rh / 2, sc * 14, sc * 3, C.accent)
	draw.SimpleText("Sauvegarder la configuration", f, x + sc * 44, ry + rh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	self:Hit(x + sc * 6, ry, rw - sc * 12, rh, idSave, function()
		local num = #list + 1
		table.insert(list, 1, { name = "Préréglage " .. num, atts = CurrentLoadout(self.Wep) })

		while #list > 8 do
			table.remove(list)
		end

		SavePresets(self.Wep, list)
		surface.PlaySound("weapons/smg1/switch_single.wav")
	end)
end

-- carte d'emplacement / de piece
function PANEL:Card(x, y, cw, ch, sc, id, opts)
	local hov = self:IsHover(id)
	local out = C.outline

	if opts.selected then
		out = C.accent
	elseif opts.blocked then
		out = C.bad
	elseif hov then
		out = C.outlineHover
	end

	Framed(8, x, y, cw, ch, math.max(2, math.Round(sc * 2)), out, (hov and not opts.blocked) and C.cardHover or C.card)

	if opts.blocked then
		Box(6, x + 2, y + 2, cw - 4, ch - 4, C.badSoft)
	end

	local labelH = sc * 24
	local iy = y + sc * 8
	local ih = ch - labelH - sc * 12

	if opts.icon then
		local is = math.min(ih, cw - sc * 16)
		surface.SetDrawColor(255, 255, 255, opts.blocked and 90 or 255)
		surface.SetMaterial(opts.icon)
		surface.DrawTexturedRect(x + (cw - is) / 2, iy + (ih - is) / 2, is, is)
	elseif opts.painter then
		opts.painter(x + cw / 2, iy + ih / 2, math.min(ih, cw))
	end

	if opts.corner then
		Plus(x + sc * 12, y + ch - labelH - sc * 4, sc * 9, math.max(1, sc * 2), C.dim)
	end

	local f = F("Bold", 12)
	local label = Fit(string.upper(opts.label or ""), f, cw - sc * 10)
	draw.SimpleText(label, f, x + cw / 2, y + ch - labelH / 2 - sc * 4, opts.selected and C.accent or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	-- prix d'un accessoire pas encore acquis sur cette arme
	if opts.prix and opts.prix > 0 then
		local t = Dollars(opts.prix)
		local ok = PeutPayer(opts.prix)
		surface.SetFont(f)
		local tw = surface.GetTextSize(t) + sc * 10
		Box(4, x + cw - tw - sc * 4, y + sc * 4, tw, sc * 18, ok and C.accent or C.bad)
		draw.SimpleText(t, f, x + cw - tw / 2 - sc * 4, y + sc * 13, ok and Color(20, 16, 10) or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	self:Hit(x, y, cw, ch, id, opts.fn)
	return hov
end

local function PaintBigPlus(cx, cy, size)
	Plus(cx, cy, size * 0.42, math.max(2, size * 0.06), Color(255, 255, 255, 150))
end

local function PaintNone(cx, cy, size)
	local r = size * 0.22
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		RotRect(cx + math.cos(a) * r, cy + math.sin(a) * r, size * 0.05, size * 0.05, 0, Color(255, 255, 255, 150))
	end
	RotRect(cx, cy, r * 2.1, math.max(2, size * 0.05), 45, Color(255, 255, 255, 150))
end

local function PaintBack(cx, cy, size)
	local col = Color(255, 255, 255, 190)
	RotRect(cx - size * 0.06, cy - size * 0.08, size * 0.26, math.max(2, size * 0.06), -45, col)
	RotRect(cx - size * 0.06, cy + size * 0.08, size * 0.26, math.max(2, size * 0.06), 45, col)
end

function PANEL:TooltipFor(attn, anchorX, topY, sc, w)
	local att = TFA.Attachments.Atts[attn]
	if not att then return end

	local tw = sc * 380
	local fH, fB = F("Bold", 20), F("Medium", 15)
	local lines = {}
	local col = C.text

	if istable(att.Description) then
		for _, v in ipairs(att.Description) do
			if IsColor(v) or (istable(v) and v.r and v.g and v.b) then
				col = Color(v.r, v.g, v.b)
			elseif isstring(v) then
				for _, l in ipairs(Wrap(language.GetPhrase(v), fB, tw - sc * 32)) do
					lines[#lines + 1] = { l, col }
				end
			end
		end
	end

	-- prix (accessoires payants, perdus a la mort)
	local wep = self.Wep
	local cout = AccCout(wep, attn)

	if not wep:IsAttached(attn) then
		if #lines > 0 then lines[#lines + 1] = { "", C.text } end

		if cout > 0 then
			lines[#lines + 1] = { "Installer : " .. Dollars(cout) .. "  ·  perdu à la mort", PeutPayer(cout) and C.accent or C.bad }
		elseif wep.SunsetAccPayes and wep.SunsetAccPayes[attn] then
			lines[#lines + 1] = { "Déjà payé sur cette arme : gratuit", C.dim }
		end

		if #lines > 0 and lines[#lines][1] == "" then lines[#lines] = nil end
	end

	local lh = sc * 21
	local th = sc * 16 + sc * 28 + #lines * lh + sc * 14
	local x = math.Clamp(anchorX, sc * 30, w - sc * 30 - tw)
	local y = topY - th - sc * 10

	Framed(8, x, y, tw, th, 2, C.outline, C.panel)
	draw.SimpleText(Fit(AttName(attn), fH, tw - sc * 32), fH, x + sc * 16, y + sc * 14, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	for i, l in ipairs(lines) do
		draw.SimpleText(l[1], fB, x + sc * 16, y + sc * 46 + (i - 1) * lh, l[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	if not self.Wep:CanAttach(attn) and SelectedAtt(self.Wep, self.OpenCat) ~= attn then
		draw.SimpleText("Incompatible avec la configuration actuelle", F("Bold", 13), x + tw - sc * 16, y + sc * 18, C.bad, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end
end

-- case a cocher : rachete la config de cette arme a chaque respawn
-- (tfa_sunset_accessoires.lua), avec le prix de ce rachat
function PANEL:PaintRachat(x, y, w, h, sc)
	local wep = self.Wep
	local actif = S.RachatActif(wep)
	local prix = S.RachatPrix(wep)
	local id = "rachat"
	local hov = self:IsHover(id)

	-- meme hauteur que les cartes d'accessoires
	local ch = sc * 112
	local cx, cy, cw = x, y + (h - ch) / 2, w - sc * 14
	Framed(8, cx, cy, cw, ch, math.max(2, math.Round(sc * 2)), hov and C.outlineHover or C.outline, hov and C.cardHover or C.card)

	-- textes
	local bs = sc * 24
	local tx = cx + sc * 18 + bs + sc * 14
	local tw = cx + cw - sc * 16 - tx
	local f1, f2 = F("Bold", 15), F("Medium", 13)
	local prixTxt = S.Dollars(prix)
	surface.SetFont(f1)
	local pw = surface.GetTextSize(prixTxt)
	local label = Fit("Rachat automatique des accessoires : ", f1, tw - pw)
	local lw = surface.GetTextSize(label)
	local sous = Wrap("Rachète automatiquement vos accessoires à chaque respawn", f2, tw)
	local l1, l2 = sc * 20, sc * 17
	local ty = cy + (ch - l1 - sc * 4 - #sous * l2) / 2

	draw.SimpleText(label, f1, tx, ty, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(prixTxt, f1, tx + lw, ty, (actif and not PeutPayer(prix)) and C.bad or C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	for i, line in ipairs(sous) do
		draw.SimpleText(line, f2, tx, ty + l1 + sc * 4 + (i - 1) * l2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- case, centree sur la premiere ligne
	local bx, by = cx + sc * 18, ty + l1 / 2 - bs / 2
	Framed(5, bx, by, bs, bs, math.max(2, math.Round(sc * 2)), (actif or hov) and C.accent or C.outlineHover, actif and C.accent or C.panel)

	if actif then
		local dark, t = Color(20, 16, 10), math.max(2, sc * 3)
		RotRect(bx + bs * 0.34, by + bs * 0.60, bs * 0.30, t, -45, dark)
		RotRect(bx + bs * 0.59, by + bs * 0.51, bs * 0.52, t, 48, dark)
	end

	self:Hit(cx, cy, cw, ch, id, function()
		S.RachatBasculer(wep)
		surface.PlaySound(S.RachatActif(wep) and "weapons/smg1/switch_single.wav" or "ui/buttonclick.wav")
	end)
end

function PANEL:PaintCustomBar(x, y, bw, bh, sc, w)
	local wep = self.Wep
	local cw, ch, gap = sc * 104, sc * 112, sc * 10
	local pad = sc * 14
	local cy = y + (bh - ch) / 2

	if #self.Slots == 0 then
		draw.SimpleText("Aucun accessoire disponible pour cette arme", F("Medium", 18), x + bw / 2, y + bh / 2, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	-- case « Rachat automatique » a droite, les cartes gardent le reste
	if S.RachatBasculer then
		local rw = math.min(sc * 500, bw * 0.45)
		self:PaintRachat(x + bw - rw, y, rw, bh, sc)
		bw = bw - rw
	end

	-- cartes a afficher
	local cards = {}
	local slot = self.OpenSlot

	if slot then
		cards[#cards + 1] = { id = "back", label = "Retour", painter = PaintBack, fn = function()
			self.OpenSlot, self.OpenCat = nil, nil
			self.Scroll = 0
		end }

		local cur = SelectedAtt(wep, slot.cat)
		cards[#cards + 1] = { id = "none", label = "Aucun", painter = PaintNone, selected = cur == nil, fn = function()
			DetachSlot(wep, slot.cat)
		end }

		for _, a in ipairs(slot.atts) do
			local sel = cur == a.name
			local blocked = (not sel and not wep:CanAttach(a.name)) or (sel and not wep:CanAttach(a.name, true))
			cards[#cards + 1] = { id = "att_" .. a.name, att = a.name, label = AttShort(a.name), icon = AttIcon(wep, a.name), selected = sel, blocked = blocked, prix = AccCout(wep, a.name), fn = function()
				ToggleAtt(wep, slot.cat, a.id, a.name)
			end }
		end
	else
		for _, s in ipairs(self.Slots) do
			local cur = SelectedAtt(wep, s.cat)
			cards[#cards + 1] = {
				id = "slot_" .. tostring(s.cat),
				label = cur and AttShort(cur) or s.name,
				icon = cur and AttIcon(wep, cur) or nil,
				painter = not cur and PaintBigPlus or nil,
				corner = cur ~= nil,
				selected = self.HoverSlot == s.cat,
				fn = function() self:OpenSlotCat(s.cat) end
			}
		end
	end

	local contentW = #cards * cw + (#cards - 1) * gap
	local avail = bw - pad * 2
	self.Scroll = math.Clamp(self.Scroll, 0, math.max(contentW - avail, 0))

	render.SetScissorRect(x + pad, y, x + bw - pad, y + bh, true)

	local hoveredAtt, hoveredX

	for i, c in ipairs(cards) do
		local cx = x + pad + (i - 1) * (cw + gap) - self.Scroll

		if cx + cw >= x and cx <= x + bw then
			local hov = self:Card(cx, cy, cw, ch, sc, c.id, c)

			if hov and c.att then
				hoveredAtt, hoveredX = c.att, cx
			end

			if hov and not slot then
				self.HoverCardSlot = string.sub(c.id, 6)
			end
		end
	end

	render.SetScissorRect(0, 0, 0, 0, false)

	-- fleches de defilement
	if contentW > avail then
		local f = F("Bold", 26)
		if self.Scroll > 0 then draw.SimpleText("‹", f, x + pad * 0.5, y + bh / 2, C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		if self.Scroll < contentW - avail then draw.SimpleText("›", f, x + bw - pad * 0.5, y + bh / 2, C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	end

	self.PendingTooltip = hoveredAtt and { hoveredAtt, hoveredX } or nil
end

-- message des accessoires payants (achat, argent insuffisant) : dans la
-- rangee des onglets, a gauche d'INSPECTER, sinon juste au-dessus
function PANEL:PaintAccMsg(sc, tabY, tabH, gauche, droite)
	local msg = S.AccMsg
	if not msg then return end

	local age = RealTime() - msg.t

	if age > 4 then
		S.AccMsg = nil
		return
	end

	local a = math.Clamp((4 - age) / 0.5, 0, 1)
	local f = F("Bold", 15)
	surface.SetFont(f)
	local tw = surface.GetTextSize(msg.texte) + sc * 36
	local x, y = droite - sc * 12 - tw, tabY

	if x < gauche + sc * 12 then
		y = tabY - tabH - sc * 8
	end

	local col = msg.ok and C.accent or C.bad
	Framed(8, x, y, tw, tabH, math.max(2, math.Round(sc * 2)), ColorAlpha(col, 255 * a), ColorAlpha(C.panel, C.panel.a * a))
	draw.SimpleText(msg.texte, f, x + tw / 2, y + tabH / 2, ColorAlpha(msg.ok and C.text or C.bad, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:OpenSlotCat(cat)
	for _, s in ipairs(self.Slots) do
		if s.cat == cat then
			self.OpenSlot, self.OpenCat = s, cat
			self.Tab = "custom"
			self.Scroll = 0
			self.Menu = nil
			surface.PlaySound("ui/buttonclick.wav")
			return
		end
	end
end

function PANEL:PaintStats(x, y, bw, bh, sc)
	local stats = self.StatsCache or {}
	local pad = sc * 22
	local colW = (bw - pad * 3) / 2
	local rowH = sc * 46
	local fL, fV = F("Medium", 16), F("Bold", 16)

	for i, st in ipairs(stats) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local cx = x + pad + col * (colW + pad)
		local cy = y + pad + row * rowH

		draw.SimpleText(st[1], fL, cx, cy, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(st[2], fV, cx + colW, cy, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		if st[3] then
			local by = cy + sc * 25
			local bhh = math.max(3, sc * 6)
			Box(3, cx, by, colW, bhh, C.faint)
			if st[3] > 0 then
				Box(3, cx, by, math.max(colW * st[3], bhh), bhh, C.accent)
			end
		end
	end
end

function PANEL:PaintInfos(x, y, bw, bh, sc)
	local infos, desc = self.InfosCache[1], self.InfosCache[2]
	local pad = sc * 22
	local colW = (bw - pad * 3) / 2
	local fK, fV = F("Medium", 16), F("Bold", 16)
	local rowH = sc * 30

	for i, row in ipairs(infos) do
		local cy = y + pad + (i - 1) * rowH
		draw.SimpleText(row[1], fK, x + pad, cy, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(Fit(row[2], fV, colW * 0.62), fV, x + pad + colW, cy, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	local dx = x + pad * 2 + colW
	if desc and desc ~= "" then
		local fD = F("Medium", 16)
		local lines = Wrap(desc, fD, colW)
		local maxLines = math.floor((bh - pad * 2) / (sc * 22))

		for i = 1, math.min(#lines, maxLines) do
			draw.SimpleText(lines[i], fD, dx, y + pad + (i - 1) * sc * 22, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	else
		draw.SimpleText("Aucune description.", F("Medium", 16), dx, y + pad, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

-- reperes « + » poses sur l'arme
function PANEL:PaintMarkers(sc, p)
	local wep = self.Wep
	local screen = wep.SunsetSlotScreen
	if not screen or p < 0.85 then return end

	local ms = sc * 36
	local placed = {}
	local list = {}

	for _, s in ipairs(self.Slots) do
		local pos = screen[s.cat]
		if pos and pos.t and RealTime() - pos.t < 0.25 then
			list[#list + 1] = { s = s, x = pos.x, y = pos.y }
		end
	end

	table.sort(list, function(a, b) return a.x < b.x end)

	-- ecarter les reperes qui se chevauchent
	for _, m in ipairs(list) do
		for _ = 1, 6 do
			local moved = false

			for _, o in ipairs(placed) do
				if math.abs(o.x - m.x) < ms * 1.1 and math.abs(o.y - m.y) < ms * 1.1 then
					m.y = o.y + ms * 1.2
					moved = true
				end
			end

			if not moved then break end
		end

		placed[#placed + 1] = m
	end

	local a = math.Clamp((p - 0.85) / 0.15, 0, 1)
	local hoveredName
	self.HoverSlot = nil

	for _, m in ipairs(list) do
		local s = m.s
		local id = "mark_" .. tostring(s.cat)
		local hov = self:IsHover(id)
		local open = self.OpenCat == s.cat
		local size = hov and ms * 1.12 or ms
		local x, y = m.x - size / 2, m.y - size / 2
		local cur = SelectedAtt(wep, s.cat)

		local out = (open or hov) and C.accent or Color(255, 255, 255, 190 * a)
		Framed(7, x, y, size, size, math.max(2, math.Round(sc * 2)), out, Color(14, 17, 36, 170 * a))

		if cur then
			local is = size - sc * 10
			surface.SetDrawColor(255, 255, 255, 235 * a)
			surface.SetMaterial(AttIcon(wep, cur))
			surface.DrawTexturedRect(x + (size - is) / 2, y + (size - is) / 2, is, is)
		else
			Plus(m.x, m.y, size * 0.44, math.max(2, sc * 2.5), Color(255, 255, 255, 230 * a))
		end

		self:Hit(x, y, size, size, id, function() self:OpenSlotCat(s.cat) end)

		if hov then
			hoveredName = { s.name .. (cur and (" : " .. AttName(cur)) or ""), m.x, y }
			self.HoverSlot = s.cat
		end
	end

	-- une carte survolee dans la barre met aussi son repere en valeur
	if self.HoverCardSlotPrev then
		for _, m in ipairs(list) do
			if tostring(m.s.cat) == self.HoverCardSlotPrev then
				Framed(7, m.x - ms * 0.6, m.y - ms * 0.6, ms * 1.2, ms * 1.2, math.max(2, math.Round(sc * 2)), C.accent, Color(0, 0, 0, 0))
			end
		end
	end

	if hoveredName then
		local f = F("Bold", 15)
		surface.SetFont(f)
		local tw, th = surface.GetTextSize(hoveredName[1])
		local bx, by = hoveredName[2] - tw / 2 - sc * 10, hoveredName[3] - th - sc * 16
		Box(6, bx, by, tw + sc * 20, th + sc * 8, C.panel)
		draw.SimpleText(hoveredName[1], f, hoveredName[2], by + sc * 4, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

function PANEL:PaintHints(x, y, sc)
	local f = F("Bold", 13)
	local fk = F("Bold", 12)
	local items = {
		{ "Clic gauche", "Tourner" },
		{ "Clic droit", "Déplacer" },
		{ "Molette", "Zoom" },
		{ "Double-clic", "Recentrer" },
		{ "C", "Fermer" }
	}

	surface.SetFont(f)
	local cx = x

	for i = #items, 1, -1 do
		local it = items[i]
		local lw = surface.GetTextSize(it[2])
		surface.SetFont(fk)
		local kw, kh = surface.GetTextSize(it[1])
		surface.SetFont(f)

		cx = cx - lw
		draw.SimpleText(it[2], f, cx, y, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx - sc * 8 - kw - sc * 12
		Framed(4, cx, y - kh / 2 - sc * 3, kw + sc * 12, kh + sc * 6, math.max(1, math.Round(sc * 1.5)), Color(255, 255, 255, 120), Color(14, 17, 36, 200))
		draw.SimpleText(it[1], fk, cx + sc * 6, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx - sc * 22
	end
end

function PANEL:Paint(w, h)
	local wep = self.Wep
	if not IsValid(wep) then return end

	local sc = h / 1080
	local p = S.Progress(wep)
	local mx, my = self:CursorPos()

	-- survol calcule sur les zones de l'image precedente (la plus haute gagne)
	local hov = self:FindHit(self.PrevHits, mx, my)
	self.HoverId = hov and hov[5] or nil
	self.Hits = {}
	self.HoverCardSlotPrev = self.HoverCardSlot
	self.HoverCardSlot = nil
	self.HoverSlot = nil
	self.PendingTooltip = nil

	-- donnees rafraichies 4 fois par seconde (les pieces changent les stats)
	if not self.NextData or RealTime() > self.NextData then
		self.StatsCache = WeaponStats(wep)
		local infos, desc = WeaponInfos(wep)
		self.InfosCache = { infos, desc }
		self.NextData = RealTime() + 0.25
	end

	local m = sc * 30
	local inspect = self.Tab == "inspect"

	-- geometrie du bas
	local barH = sc * 150
	if self.Tab == "stats" then
		barH = math.max(barH, sc * 44 + math.ceil(#self.StatsCache / 2) * sc * 46)
	elseif self.Tab == "infos" then
		barH = math.max(barH, sc * 44 + #self.InfosCache[1] * sc * 30)
	elseif self.Tab == "stickers" then
		barH = sc * 300
	end

	local hintY = h - m - sc * 8
	local barY = h - m - sc * 30 - barH
	local tabH = sc * 36
	local tabY = barY - tabH
	if inspect then tabY = h - m - sc * 30 - tabH end

	if not inspect and self.Tab ~= "stickers" then
		self:PaintMarkers(sc, p)
	end

	self:PaintTop(w, h, sc)

	-- onglets
	local fTab = F("Bold", 15)
	surface.SetFont(fTab)
	local tx = m

	local tabs = TABS

	if S.StickersAllowed and S.StickersAllowed(LocalPlayer()) then
		tabs = table.Copy(TABS)
		table.insert(tabs, 2, { id = "stickers", label = "STICKERS" })
	elseif self.Tab == "stickers" then
		self.Tab = "custom"
	end

	for _, t in ipairs(tabs) do
		local label = t.label
		if t.id == "custom" and self.OpenSlot then
			label = label .. "  ›  " .. string.upper(self.OpenSlot.name)
		end

		local tw = surface.GetTextSize(label) + sc * 36
		local active = self.Tab == t.id
		local id = "tab_" .. t.id
		local hovT = self:IsHover(id)

		draw.RoundedBoxEx(8, math.floor(tx), math.floor(tabY), math.ceil(tw), math.ceil(tabH), active and C.accent or (hovT and C.cardHover or C.tab), true, true, false, false)
		draw.SimpleText(label, fTab, tx + tw / 2, tabY + tabH / 2, active and Color(20, 16, 10) or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		self:Hit(tx, tabY, tw, tabH, id, function()
			if self.Tab == t.id and t.id == "custom" then
				self.OpenSlot, self.OpenCat = nil, nil
			end

			self.Tab = t.id
			self.Scroll = 0
			surface.PlaySound("ui/buttonclick.wav")
		end)

		tx = tx + tw + sc * 4
	end

	local tabsFin, inspectX = tx, w - m

	-- onglet Inspecter a droite
	do
		local label = inspect and "RETOUR AU MENU" or "INSPECTER"
		local tw = surface.GetTextSize(label) + sc * 36
		local ix = w - m - tw
		inspectX = ix
		local hovI = self:IsHover("tab_inspect")

		draw.RoundedBoxEx(8, math.floor(ix), math.floor(tabY), math.ceil(tw), math.ceil(tabH), inspect and C.accent or (hovI and C.cardHover or C.tab), true, true, false, false)
		draw.SimpleText(label, fTab, ix + tw / 2, tabY + tabH / 2, inspect and Color(20, 16, 10) or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		self:Hit(ix, tabY, tw, tabH, "tab_inspect", function()
			self.Tab = inspect and ((#self.Slots > 0) and "custom" or "stats") or "inspect"
			self.Menu = nil
			surface.PlaySound("ui/buttonclick.wav")
		end)
	end

	-- barre du bas
	self.BarRect = nil

	if not inspect then
		local bx, bw = m, w - m * 2
		draw.RoundedBoxEx(8, math.floor(bx), math.floor(barY), math.ceil(bw), math.ceil(barH), C.panel, false, true, true, true)
		self:Hit(bx, barY, bw, barH, "barre")
		self.BarRect = { bx, barY, bw, barH }

		if self.Tab == "custom" then
			self:PaintCustomBar(bx, barY, bw, barH, sc, w)
		elseif self.Tab == "stats" then
			self:PaintStats(bx, barY, bw, barH, sc)
		elseif self.Tab == "infos" then
			self:PaintInfos(bx, barY, bw, barH, sc)
		elseif self.Tab == "stickers" then
			self:PaintStickers(bx, barY, bw, barH, sc)
		end
	end

	self:PaintHints(w - m, hintY, sc)

	if self.Tab == "stickers" then
		self:PaintStickerPreview(sc)
	else
		self.StickerSel = nil
	end

	if self.PendingTooltip then
		self:TooltipFor(self.PendingTooltip[1], self.PendingTooltip[2], tabY, sc, w)
	end

	self:PaintAccMsg(sc, tabY, tabH, tabsFin, inspectX)

	if self.Menu == "options" then
		self:PaintOptionsMenu(sc)
	elseif self.Menu == "presets" then
		self:PaintPresetsMenu(sc, w)
	end

	if self.Editor then
		if not IsSuperAdmin() then
			self:CloseEditor()
		else
			self:PaintEditor(w, h, sc)
		end
	end

	self.PrevHits = self.Hits
end

vgui.Register("TFASunsetMenu", PANEL, "EditablePanel")

--[[----------------------------------------------------------------------
	Ouverture / fermeture du panneau suivant l'inspection TFA
------------------------------------------------------------------------]]
hook.Add("Think", "TFASunset_Menu", function()
	local wep = ActiveTFA()
	local ok = wep and cv_menu:GetBool() and wep:GetInspectingProgress() > 0.01
		and not (cl_tfa_inspect_hide and cl_tfa_inspect_hide:GetBool())
		and not (cl_drawhud and not cl_drawhud:GetBool())

	if IsValid(S.Panel) and (not ok or S.Panel.Wep ~= wep) then
		S.Panel:Remove()
		S.Panel = nil
	end

	if ok and not IsValid(S.Panel) and wep:GetCustomizing() then
		S.Panel = vgui.Create("TFASunsetMenu")
		S.Panel:SetWeapon(wep)
	end

	S.P = (ok and IsValid(S.Panel)) and S.Progress(wep) or 0

	if not wep or not cv_menu:GetBool() then
		RestoreArms()
	end
end)

