-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/sunset_custom.lua
-- SUNSET CUSTOM 24/09/2026 : pose « vitrine » de l'arme pendant la
-- personnalisation (facon ARC9) et position a l'ecran des reperes 3D.
-- L'arme est mesuree (os du modele hors bras + bouche du canon), mise de
-- profil canon a gauche, centree et a une distance qui la fait tenir a ~58 %
-- de la largeur de l'ecran. Souris : rotation / deplacement / zoom (TFA.Sunset.View).
-- Reglage manuel possible par arme :
--   SWEP.SunsetVitrine = { Centre = Vector(x, y, z), Longueur = 30, Hauteur = 8, Angle = Angle(0, 0, 0) }
-- Menu et effets : tfa/modules/cl_tfa_sunset_custom.lua

local S = TFA.Sunset
if not S then return end

local Vector = Vector
local Angle = Angle
local math = math
local angle_zero = Angle()

--[[----------------------------------------------------------------------
	Mesure de l'arme dans le repere du viewmodel
------------------------------------------------------------------------]]
local function GunBones(vm)
	local mdl = vm:GetModel() or ""
	local c = S.GunBonesCache[mdl]
	if c then return c end

	c = {}

	for i = 0, vm:GetBoneCount() - 1 do
		local n = vm:GetBoneName(i)

		if n and n ~= "__INVALIDBONE__" and not S.IsBodyBone(n) then
			c[#c + 1] = i
		end
	end

	S.GunBonesCache[mdl] = c
	return c
end

-- Sur un modele inverse (ViewModelFlip), le moteur mirroir les os autour du
-- plan vertical de la camera : on les remet a l'endroit avant de mesurer.
local function Unmirror(self2, pos)
	if not self2.ViewModelFlip or not self2.SunsetEyePos then return pos end

	local r = self2.SunsetEyeAng:Right()
	local d = (pos - self2.SunsetEyePos):Dot(r)

	return pos - r * (2 * d)
end

-- Le moteur deplace les points d'attache du viewmodel pour qu'ils tombent au
-- bon endroit de l'ecran avec la FOV du monde (FormatViewModelAttachment de
-- Source : ecarts lateraux a l'axe de vue multiplies par tan(fov monde/2) /
-- tan(fov viewmodel/2)). On annule ce deplacement pour retrouver le vrai point
-- du modele : sinon la bouche du canon « bouge » selon la place de l'arme a
-- l'ecran, et les stickers se decalaient vers la crosse.
local function UnwarpVM(pos, wep)
	local vs = S.MainView
	local o, a, f

	if vs and vs.origin and vs.angles and vs.fov and vs.fovviewmodel and vs.fovviewmodel > 0 then
		o, a = vs.origin, vs.angles
		f = math.tan(math.rad(vs.fov * 0.5)) / math.tan(math.rad(vs.fovviewmodel * 0.5))
	else
		local ply = LocalPlayer()
		local vmf = tonumber(wep and wep.ViewModelFOV) or 0
		if not IsValid(ply) or vmf <= 0 then return pos end

		o, a = EyePos(), EyeAngles()
		f = math.tan(math.rad(ply:GetFOV() * 0.5)) / math.tan(math.rad(vmf * 0.5))
	end

	if not f or f <= 0 or f ~= f then return pos end

	local d = pos - o
	local r, u, fw = a:Right(), a:Up(), a:Forward()

	return o + r * (d:Dot(r) / f) + u * (d:Dot(u) / f) + fw * d:Dot(fw)
end
S.UnwarpVM = UnwarpVM

-- boite de l'arme dans le repere du viewmodel (os hors bras + bouche du canon),
-- crosse comprise : sert au cadrage de la vitrine et a la pose des stickers
function SWEP:SunsetRawBox(vm)
	local self2 = self:GetTable()
	local vpos, vang = vm:GetPos(), vm:GetAngles()

	local minx, miny, minz = math.huge, math.huge, math.huge
	local maxx, maxy, maxz = -math.huge, -math.huge, -math.huge
	local n = 0

	local function add(wpos)
		local lp = WorldToLocal(Unmirror(self2, wpos), angle_zero, vpos, vang)

		if lp.x < -2 or lp.x > 90 or math.abs(lp.y) > 40 or math.abs(lp.z) > 40 then return end
		if lp:LengthSqr() < 4 then return end

		n = n + 1
		if lp.x < minx then minx = lp.x end
		if lp.y < miny then miny = lp.y end
		if lp.z < minz then minz = lp.z end
		if lp.x > maxx then maxx = lp.x end
		if lp.y > maxy then maxy = lp.y end
		if lp.z > maxz then maxz = lp.z end
	end

	for _, i in ipairs(GunBones(vm)) do
		local m = vm:GetBoneMatrix(i)

		if m then
			add(m:GetTranslation())
		end
	end

	local mz = self:GetMuzzlePos()

	if mz and mz.Pos then
		add(self2.ViewModelFlip and mz.Pos or UnwarpVM(mz.Pos, self))
	end

	if n < 2 then return end

	-- la crosse n'a presque jamais d'os (ARX-160 coupee a droite) : on prolonge vers l'arriere
	minx = minx - (maxx - minx) * 0.18

	return { minx = minx, maxx = maxx, miny = miny, maxy = maxy, minz = minz, maxz = maxz }
end

function SWEP:SunsetMeasure(vm)
	local self2 = self:GetTable()
	local box = self:SunsetRawBox(vm)
	if not box then return end

	self2.SunsetBox = box

	local center = Vector((box.minx + box.maxx) * 0.5, (box.miny + box.maxy) * 0.5, (box.minz + box.maxz) * 0.5)
	local len = math.max(box.maxx - box.minx, 6) * 1.15 + 2
	local height = math.max((box.maxz - box.minz) * 1.25 + 3, len * 0.25)

	local b = self2.SunsetBounds

	if not b then
		self2.SunsetBounds = { center = center, len = len, height = height }
		return
	end

	-- lissage : l'animation d'attente fait bouger les os
	local k = 1 - math.exp(-RealFrameTime() * 4)
	b.center = LerpVector(k, b.center, center)
	b.len = Lerp(k, b.len, len)
	b.height = Lerp(k, b.height, height)
end

-- bouche du canon dans le repere du viewmodel : attache « muzzle » (ou la 1re),
-- jamais celle du silencieux, pour que les stickers ne bougent pas quand on en pose un
function SWEP:SunsetMuzzleLocal(vm)
	local id = vm:LookupAttachment("muzzle")
	if not id or id <= 0 then id = 1 end

	local ap = vm:GetAttachment(id)
	if not ap or not ap.Pos then return end

	return WorldToLocal(UnwarpVM(ap.Pos, self), angle_zero, vm:GetPos(), vm:GetAngles())
end

--[[----------------------------------------------------------------------
	Stickers : point vise par la souris sur l'arme en vitrine
	Retourne d (unites derriere la bouche du canon), h (unites au-dessus de
	la bouche), le cote vu (1 gauche / -1 droit), les pixels par unite a
	cette profondeur et si le point est sur l'arme. nil sur un modele inverse.
	Reperer depuis la bouche : ce point existe aussi sur l'arme vue par les
	autres, a la meme echelle (les pourcentages de longueur ne concordaient pas).
------------------------------------------------------------------------]]
function SWEP:SunsetStickerHit(mx, my)
	local self2 = self:GetTable()
	local vm = self2.OwnerViewModel
	local box = self2.SunsetBox

	if self2.ViewModelFlip or not IsValid(vm) or not box or not self2.SunsetEyePos or not self2.SunsetTanH then return end

	local eye, ea = self2.SunsetEyePos, self2.SunsetEyeAng
	local w, h = ScrW(), ScrH()
	local k = (w * 0.5) / self2.SunsetTanH
	local dir = ea:Forward() + ea:Right() * ((mx - w * 0.5) / k) + ea:Up() * ((h * 0.5 - my) / k)

	local vpos, vang = vm:GetPos(), vm:GetAngles()
	local p0 = LocalToWorld(Vector(0, (box.miny + box.maxy) * 0.5, 0), angle_zero, vpos, vang)
	local n = -vang:Right() -- axe +Y local : flanc gauche de l'arme

	local denom = dir:Dot(n)
	if math.abs(denom) < 1e-3 then return end

	local t = (p0 - eye):Dot(n) / denom
	if t <= 0 then return end

	local hit = eye + dir * t
	local lp = WorldToLocal(hit, angle_zero, vpos, vang)
	local side = (eye - p0):Dot(n) > 0 and 1 or -1
	local z = (hit - eye):Dot(ea:Forward())
	if z <= 0 then return end

	local mz = self:SunsetMuzzleLocal(vm) or Vector(box.maxx, 0, (box.minz + box.maxz) * 0.5)
	local inside = lp.x >= box.minx and lp.x <= box.maxx and lp.z >= box.minz and lp.z <= box.maxz

	return mz.x - lp.x, lp.z - mz.z, side, k / z, inside
end

--[[----------------------------------------------------------------------
	Reperes : os des pieces (VElements) actives par chaque emplacement
------------------------------------------------------------------------]]
local function IsActiveMod(mod)
	return istable(mod) and (mod.active == true or isfunction(mod.active))
end

function SWEP:SunsetBuildSlotElems()
	local elems = {}

	for cat, slot in pairs(self.Attachments or {}) do
		if cat ~= "BaseClass" and istable(slot) and istable(slot.atts) then
			local set, list = {}, {}

			for _, attn in ipairs(slot.atts) do
				local att = isstring(attn) and TFA.Attachments.Atts[attn]
				local wt = att and att.WeaponTable
				local ov = istable(self.AttachmentTableOverride) and self.AttachmentTableOverride[attn]

				local sources = {
					wt and wt.VElements,
					wt and wt.ViewModelElements,
					istable(ov) and ov.VElements or nil,
					istable(ov) and ov.ViewModelElements or nil
				}

				for i = 1, 4 do
					local t = sources[i]

					if istable(t) then
						for name, mod in pairs(t) do
							if not set[name] and IsActiveMod(mod) then
								set[name] = true
								list[#list + 1] = name
							end
						end
					end
				end
			end

			elems[cat] = list
		end
	end

	self.SunsetSlotElems = elems
	return elems
end

local function ElementAnchor(wep, vm, elements, name, depth)
	local el = elements[name]
	if not istable(el) or depth > 4 then return end

	if el.rel and el.rel ~= "" and elements[el.rel] then
		return ElementAnchor(wep, vm, elements, el.rel, depth + 1)
	end

	if not el.bone or el.bone == "" then
		-- piece fusionnee sur tout le squelette (ex. laser de l'ARX-160) : premier
		-- point d'attache de son modele, seulement quand elle est affichee
		local mdl = el.curmodel

		if el.bonemerge and IsValid(mdl) and wep:GetStatL("ViewModelElements." .. name .. ".active") ~= false then
			local atts = mdl:GetAttachments()

			if atts and atts[1] then
				local ap = mdl:GetAttachment(atts[1].id)
				if ap and ap.Pos then return ap.Pos end
			end
		end

		return
	end

	local b = vm:LookupBone(el.bone)
	if not b then return end

	local m = vm:GetBoneMatrix(b)
	if not m then return end

	local pos = m:GetTranslation()

	if not el.bonemerge and isvector(el.pos) then
		local ang = m:GetAngles()
		pos = pos + ang:Forward() * el.pos.x + ang:Right() * el.pos.y + ang:Up() * el.pos.z
	end

	return pos
end

-- projection avec le champ de vision du viewmodel (le meme que pour la pose)
local function Project(pos, eyePos, eyeAng, tanH)
	local d = pos - eyePos
	local z = d:Dot(eyeAng:Forward())
	if z < 0.5 then return end

	local w, h = ScrW(), ScrH()
	local k = (w * 0.5) / tanH

	return w * 0.5 + d:Dot(eyeAng:Right()) / z * k, h * 0.5 - d:Dot(eyeAng:Up()) / z * k
end

function SWEP:SunsetProjectSlots(vm)
	local self2 = self:GetTable()
	if not self2.SunsetEyePos or not self2.SunsetTanH then return end

	local elems = self2.SunsetSlotElems or self:SunsetBuildSlotElems()
	local elements = self:GetStatRaw("ViewModelElements", TFA.LatestDataVersion) or self2.VElements
	if not istable(elements) then return end

	local screen = self2.SunsetSlotScreen or {}
	self2.SunsetSlotScreen = screen
	local now = RealTime()

	-- derniere position connue de chaque piece, dans le repere du viewmodel :
	-- le repere reste en place quand la piece est retiree
	S.ElemLocal = S.ElemLocal or {}
	local known = S.ElemLocal[self:GetClass()] or {}
	S.ElemLocal[self:GetClass()] = known
	local vpos, vang = vm:GetPos(), vm:GetAngles()
	local flip = self2.ViewModelFlip

	for cat, names in pairs(elems) do
		local sum, cnt = Vector(0, 0, 0), 0

		for _, name in ipairs(names) do
			local p = ElementAnchor(self, vm, elements, name, 0)

			if p then
				if not flip then
					known[name] = WorldToLocal(p, angle_zero, vpos, vang)
				end
			elseif known[name] then
				p = LocalToWorld(known[name], angle_zero, vpos, vang)
			end

			if p then
				sum:Add(p)
				cnt = cnt + 1
			end
		end

		if cnt > 0 then
			-- les os sont deja mirroirs a l'ecran sur un modele inverse : pas de correction
			local x, y = Project(sum / cnt, self2.SunsetEyePos, self2.SunsetEyeAng, self2.SunsetTanH)

			if x then
				local e = screen[cat] or {}
				e.x, e.y, e.t = x, y, now
				screen[cat] = e
			end
		end
	end
end

--[[----------------------------------------------------------------------
	Pose vitrine
------------------------------------------------------------------------]]
local FALLBACK = { center = Vector(20, -4, -6), len = 32, height = 9 }

function SWEP:SunsetShowcase(opos, oang)
	local self2 = self:GetTable()
	local b = self2.SunsetBounds or FALLBACK
	local over = self2.SunsetVitrine

	local center = (over and over.Centre) or b.center
	local len = (over and over.Longueur) or b.len
	local height = (over and over.Hauteur) or b.height

	-- reglage fait en jeu par un superadmin (ou en cours d'edition) : prioritaire
	local class = self:GetClass()
	local cfg = (S.EditClass == class and S.EditCfg) or S.Vitrines[class]
	local cfgAng

	if cfg then
		center = Vector(cfg.c[1], cfg.c[2], cfg.c[3])
		len = cfg.l
		height = 0
		cfgAng = cfg.a
	end

	local v = S.ViewS
	local flip = self2.ViewModelFlip and -1 or 1

	-- FOV horizontale du viewmodel : ViewModelFOV (4:3) elargie au format de l'ecran,
	-- comme le moteur. Pas SWEP:GetViewModelFinalFOV : elle appelle
	-- Player:GetDefaultFOV, qui n'existe pas dans GMod.
	local fov43 = math.Clamp(tonumber(self2.ViewModelFOV) or 70, 20, 150)
	local tanH = math.tan(math.rad(fov43 * 0.5)) * (ScrW() / ScrH()) * 0.75
	local tanV = tanH * ScrH() / ScrW()
	self2.SunsetTanH = tanH

	local d = math.max(len / (2 * 0.58 * tanH), height / (2 * 0.42 * tanV), 4) * v.zoom

	-- respiration legere de l'arme posee
	local t = RealTime()
	local idleYaw = math.sin(t * 0.55) * 1.2
	local idlePitch = math.sin(t * 0.8) * 0.6

	local a = Angle(oang.p, oang.y, oang.r)
	a:RotateAroundAxis(oang:Up(), flip * (90 + v.yaw + idleYaw))
	a:RotateAroundAxis(oang:Right(), v.pitch + idlePitch)

	if cfgAng then
		a:RotateAroundAxis(a:Up(), cfgAng[2])
		a:RotateAroundAxis(a:Right(), cfgAng[1])
		a:RotateAroundAxis(a:Forward(), cfgAng[3])
	elseif over and over.Angle then
		a:RotateAroundAxis(a:Up(), over.Angle.y)
		a:RotateAroundAxis(a:Right(), over.Angle.p)
		a:RotateAroundAxis(a:Forward(), over.Angle.r)
	end

	-- centre de la zone libre entre le titre et la barre du bas (~45 % de la hauteur)
	local target = opos + oang:Forward() * d
		+ oang:Right() * (flip * v.panx * 2 * d * tanH)
		+ oang:Up() * ((0.1 - v.pany * 2) * d * tanV + math.sin(t * 1.1) * 0.012 * len)

	local worldC = LocalToWorld(center, angle_zero, vector_origin, a)

	return target - worldC, a
end

local base_GetViewModelPosition = SWEP.GetViewModelPosition

function SWEP:GetViewModelPosition(opos, oang, ...)
	local pos, ang = base_GetViewModelPosition(self, opos, oang, ...)

	if not S.Enabled() then return pos, ang end

	local self2 = self:GetTable()
	self2.SunsetEyePos = opos
	self2.SunsetEyeAng = oang

	local p = S.Progress(self)
	if p <= 0.001 then return pos, ang end

	-- une erreur ici tomberait a chaque image : on garde la pose TFA et on ne l'affiche qu'une fois
	local ok, spos, sang = pcall(self.SunsetShowcase, self, opos, oang)

	if not ok then
		if not S.ShowcaseErrorShown then
			S.ShowcaseErrorShown = true
			ErrorNoHalt("[TFA Sunset] pose vitrine : " .. tostring(spos) .. "\n")
		end

		return pos, ang
	end

	if p >= 0.999 then return spos, sang end

	-- petite courbe vers le haut pendant le trajet
	spos = spos + oang:Up() * (math.sin(p * math.pi) * 1.5)

	return LerpVector(p, pos, spos), LerpAngle(p, ang, sang)
end

local base_ViewModelDrawn = SWEP.ViewModelDrawn

function SWEP:ViewModelDrawn(...)
	base_ViewModelDrawn(self, ...)

	if not S.Enabled() then return end
	if self:GetInspectingProgress() <= 0.001 then
		self.SunsetBounds = nil
		return
	end

	local vm = self.OwnerViewModel
	if not IsValid(vm) then return end

	self:SunsetMeasure(vm)
	self:SunsetProjectSlots(vm)
end

-- moment du dernier dessin du modele monde : les stickers ne sont projetes que
-- sur une arme reellement affichee (sinon la projection etait perdue)
local base_DrawWorldModel = SWEP.DrawWorldModel

function SWEP:DrawWorldModel(...)
	base_DrawWorldModel(self, ...)
	self.SunsetWMDrawnAt = RealTime()
end

-- l'ancien panneau d'inspection TFA n'est plus cree quand le menu Sunset est actif
local base_DoInspectionDerma = SWEP.DoInspectionDerma

function SWEP:DoInspectionDerma(...)
	if S.Enabled() then return end

	return base_DoInspectionDerma(self, ...)
end

