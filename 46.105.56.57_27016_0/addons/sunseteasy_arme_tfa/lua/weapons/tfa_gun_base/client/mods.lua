-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/mods.lua
--[[Thanks to Clavus.  Like seriously, SCK was brilliant. Even though you didn't include a license anywhere I could find, it's only fit to credit you.]]
--

local vector_origin = Vector()
local GetBoneOrientationBase -- SWEP:GetBoneOrientation de ce fichier (plus bas) ; SUNSET PERF 30/10/2026 : declaree ici, aussi lue par VMOrientation

-- SUNSET PERF 28/10/2026 : capture client du 28/10 (65-70 joueurs) : DrawWorldModel des armes TFA
-- ~310 Ko/s au total (arx160 155 Ko/s, l85a2 82 Ko/s = ~5 Ko par dessin), surtout des Vector
-- intermediaires. pos + ang:Forward() * x + ang:Right() * y + ang:Up() * z creait 9 Vector, il en
-- reste 3 : memes operations (float) dans le meme ordre, resultat identique.
-- ATTENTION : pos est modifie, a n'utiliser que sur un Vector neuf (GetTranslation, GetAttachment...).
local function AddLocalOffset(pos, ang, x, y, z)
	local off = ang:Forward()
	off:Mul(x)
	pos:Add(off)

	off = ang:Right()
	off:Mul(y)
	pos:Add(off)

	off = ang:Up()
	off:Mul(z)
	pos:Add(off)

	return pos
end

-- SUNSET PERF 30/10/2026 : comme AddLocalOffset, mais le vecteur Haut de ang est rendu intact
-- (2e valeur). Les appelants s'en servent pour leur 1re rotation, RotateAroundAxis(ang:Up(), ...)
-- faite juste apres, ang pas encore modifie : meme axe, un Vector de moins. Memes operations
-- (float) dans le meme ordre sur pos. Meme ATTENTION que AddLocalOffset : pos est modifie.
local function AddLocalOffsetU(pos, ang, x, y, z)
	local off = ang:Forward()
	off:Mul(x)
	pos:Add(off)

	off = ang:Right()
	off:Mul(y)
	pos:Add(off)

	local up = ang:Up()
	off:Set(up)
	off:Mul(z)
	pos:Add(off)

	return pos, up
end

-- SUNSET PERF 30/10/2026 : meme principe que WMECles (plus bas) pour les elements du viewmodel :
-- "ViewModelElements.<nom>.active" etc. construites une fois par nom (avant : 3 a 5 concatenations
-- par element et par image). Memes chaines, memes lectures.
local vme_cles = {}

local function VMECles(name)
	local c = vme_cles[name]

	if not c then
		local base = "ViewModelElements." .. name
		c = { active = base .. ".active", material = base .. ".material", skin = base .. ".skin", materials = base .. ".materials", base = base, bodygroup = {} }
		vme_cles[name] = c
	end

	return c
end

local function VMECleBodygroup(c, b)
	local k = c.bodygroup[b]

	if not k then
		k = c.base .. ".bodygroup." .. b
		c.bodygroup[b] = k
	end

	return k
end

-- SUNSET PERF 29/10/2026 : cles de stat des elements du modele monde ("WorldModelElements.<nom>.active",
-- ".material", ".skin", ".bodygroup.<n>") construites une fois par nom, au lieu de 3 a 6 concatenations
-- par element et par dessin (12 elements sur l'arx160). Memes chaines, memes lectures.
local wme_cles = {}

local function WMECles(name)
	local c = wme_cles[name]

	if not c then
		local base = "WorldModelElements." .. name
		c = { active = base .. ".active", material = base .. ".material", skin = base .. ".skin", materials = base .. ".materials", base = base, bodygroup = {} }
		wme_cles[name] = c
	end

	return c
end

local function WMECleBodygroup(c, b)
	local k = c.bodygroup[b]

	if not k then
		k = c.base .. ".bodygroup." .. b
		c.bodygroup[b] = k
	end

	return k
end

--[[
Function Name:  InitMods
Syntax: self:InitMods().  Should be called only once for best performance.
Returns:  Nothing.
Notes:  Creates the VElements and WElements table, and sets up mods.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:InitMods()
	--Create a new table for every weapon instance.
	self.SWEPConstructionKit = true

	self.ViewModelElements = self:CPTbl(self.ViewModelElements)
	self.WorldModelElements = self:CPTbl(self.WorldModelElements)
	self.ViewModelBoneMods = self:CPTbl(self.ViewModelBoneMods)

	-- i have no idea how this gonna behave without that with SWEP Construction kit
	-- so we gonna leave this thing alone and precache everything
	self:CreateModels(self.ViewModelElements, true) -- create viewmodels
	self:CreateModels(self.WorldModelElements) -- create worldmodels

	--Build the bones and such.
	if self:OwnerIsValid() then
		local vm = self.OwnerViewModel

		if IsValid(vm) then
			--self:ResetBonePositions(vm)
			if (self.ShowViewModel == nil or self.ShowViewModel) then
				vm:SetColor(Color(255, 255, 255, 255))
				--This hides the viewmodel, FYI, lol.
			else
				vm:SetMaterial("Debug/hsv")
			end
		end
	end
end

--[[
Function Name:  UpdateProjectedTextures
Syntax: self:UpdateProjectedTextures().  Automatically called already.
Returns:  Nothing.
Notes:  This takes care of our flashlight and laser.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--

function SWEP:UpdateProjectedTextures(view)
	self:DrawLaser(view)
	self:DrawFlashlight(view)
end

local ShouldSkipVMDraw = TFA.ShouldSkipVMDraw

--[[
Function Name:  ViewModelDrawn
Syntax: self:ViewModelDrawn().  Automatically called already.
Returns:  Nothing.
Notes:  This draws the mods.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:PreDrawViewModel(vm, wep, ply, flags)
	if ShouldSkipVMDraw(vm, wep, flags) then return end

	self:ProcessBodygroups()

	--vm:SetupBones()

	if self:GetHidden() then
		render.SetBlend(0)
	end
end

SWEP.CameraAttachmentOffsets = {{"p", 0}, {"y", 0}, {"r", 0}}
SWEP.CameraAttachment = nil
SWEP.CameraAttachments = {"camera", "attach_camera", "view", "cam", "look"}
SWEP.CameraAngCache = nil
local tmpvec = Vector(0, 0, -2000)

do
	local reference_table

	local function rendersorter(a, b)
		local ar, br = reference_table[a], reference_table[b]

		if ar == br then
			return a > b
		end

		return ar > br
	end

	local function inc_references(lookup, name, entry, output, level)
		output[name] = (output[name] or 0) + level
		local elemother = lookup[entry.rel]

		if elemother then
			inc_references(lookup, entry.rel, elemother, output, level + 1)
		end
	end

	function SWEP:RebuildModsRenderOrder()
		self.vRenderOrder = {}
		self.wRenderOrder = {}
		self.VElementsBodygroupsCache = {}
		self.WElementsBodygroupsCache = {}

		local ViewModelElements = self:GetStatRaw("ViewModelElements", TFA.LatestDataVersion) or {}
		local WorldModelElements = self:GetStatRaw("WorldModelElements", TFA.LatestDataVersion) or {}

		if istable(ViewModelElements) then
			local target = self.vRenderOrder
			reference_table = {}

			for k, v in pairs(ViewModelElements) do
				if v.type == "Model" then
					table.insert(target, k)
					inc_references(ViewModelElements, k, v, reference_table, 10000)
				elseif v.type == "Sprite" or v.type == "Quad" or v.type == "Bodygroup" then
					table.insert(target, k)
					inc_references(ViewModelElements, k, v, reference_table, 1)
				end
			end

			table.sort(target, rendersorter)
		end

		if istable(WorldModelElements) then
			local target2 = self.wRenderOrder
			reference_table = {}

			for k, v in pairs(WorldModelElements) do
				if v.type == "Model" then
					table.insert(target2, 1, k)
					inc_references(WorldModelElements, k, v, reference_table, 10000)
				elseif v.type == "Sprite" or v.type == "Quad" or v.type == "Bodygroup" then
					table.insert(target2, k)
					inc_references(WorldModelElements, k, v, reference_table, 1)
				end
			end

			table.sort(target2, rendersorter)
		end

		return self.vRenderOrder, self.wRenderOrder
	end
end

function SWEP:RemoveModsRenderOrder()
	self.vRenderOrder = nil
end

local drawfn, drawself, fndrawpos, fndrawang, fndrawsize

local function dodrawfn()
	drawfn(drawself, fndrawpos, fndrawang, fndrawsize)
end

local next_setup_bones = 0

function TFA._IncNextSetupBones()
	next_setup_bones = next_setup_bones + 1
end

function TFA._GetNextSetupBones()
	return next_setup_bones
end

local mirror_scale = Vector(1, -1, 1)
local normal_scale = Vector(1, 1, 1)

local mirror = Matrix()

local DRAW_AND_SETUP = 0
local ONLY_DRAW = 1
local ONLY_SETUP = 2

-- SUNSET PERF 30/10/2026 : capture client du 30/10 14h18 : ViewModelDrawn de weapon_neon_rifle
-- 343 Ko/s (13,6 Ko par image), surtout des Vector/Angle/Matrix intermediaires : 10 elements sur
-- 3 os, et pour chacun GetBoneMatrix + GetTranslation + GetAngles (3 objets), puis
-- pos + ang:Forward() * x + ang:Right() * y + ang:Up() * z (9 Vector) et 3 axes de rotation.
-- 1) Pendant le tour des elements de ViewModelDrawn, l'orientation d'un os (ou d'une attache) du
--    viewmodel est lue une fois : les os sont deja calcules (SetupBones juste avant, et
--    GetBoneOrientation ne les recalcule plus tant que next_setup_bones ne change pas), donc chaque
--    element suivant lirait exactement les memes nombres. Chaque element recoit une COPIE (:Set)
--    dans pos/ang de travail, qu'il modifie comme avant ; ils ne vont qu'a des fonctions qui
--    copient (SetPos, SetAngles, DrawSprite, cam.Start3D2D), jamais stockes ni rendus a du Lua.
--    Seulement avec le GetBoneOrientation de la base, sans "rel" (meme os que la base).
-- 2) Les axes Forward/Right/Up de l'os sont les memes pour tous ses elements : calcules une fois,
--    et les produits par element.pos faits dans un Vector de travail (:Set puis :Mul, meme
--    arrondi float que Vector * nombre), ajoutes a pos dans le meme ordre. Le 1er axe de rotation
--    (ang:Up(), ang pas encore tourne) est ce meme Up. Memes nombres, memes appels de dessin.
local vmo_tour = 0 -- numero du tour d'elements en cours (0 = hors tour : pas de cache)
local vmo_os, vmo_att = {}, {}
local vmo_pos, vmo_ang, vmo_tmp = Vector(), Angle(), Vector()

local function VMOrientation(self, self2, ViewModelElements, element, vm)
	if vmo_tour == 0 or self2.GetBoneOrientation ~= GetBoneOrientationBase
		or (element.rel and element.rel ~= "" and not element.bonemerge) then
		return self:GetBoneOrientation(ViewModelElements, element, vm, nil, true)
	end

	local att = element.attachment ~= nil
	local nom
	if att then nom = element.attachment else nom = element.bone end
	if nom == nil then
		return self:GetBoneOrientation(ViewModelElements, element, vm, nil, true)
	end

	local cache = att and vmo_att or vmo_os
	local e = cache[nom]
	local flip = self2.ViewModelFlip

	if not (e and e.tour == vmo_tour and e.ent == vm and e.gen == next_setup_bones and e.flip == flip
		and vm.tfa_next_setup_bones == next_setup_bones) then
		local pos, ang = GetBoneOrientationBase(self, ViewModelElements, element, vm, nil, true)
		if not pos then return end

		e = e or {}
		cache[nom] = e
		e.tour, e.ent, e.gen, e.flip = vmo_tour, vm, next_setup_bones, flip
		e.pos, e.ang = pos, ang
		e.F, e.R, e.U = nil, nil, nil
	end

	vmo_pos:Set(e.pos)
	vmo_ang:Set(e.ang)

	return vmo_pos, vmo_ang, e
end

-- axes de l'os (ang de la base, jamais modifie) ; tmp = axe * n, comme axe * n
local function VMAxes(e)
	if not e.F then
		local a = e.ang
		e.F, e.R, e.U = a:Forward(), a:Right(), a:Up()
	end

	return e.F, e.R, e.U
end

local function VMProduit(axe, n)
	vmo_tmp:Set(axe)
	vmo_tmp:Mul(n)

	return vmo_tmp
end

-- pos + F * x + R * y (ou - R * y) + U * z, dans pos (copie de travail)
local function VMDecale(pos, e, ep, flip)
	local F, R, U = VMAxes(e)
	pos:Add(VMProduit(F, ep.x))

	if flip then
		pos:Sub(VMProduit(R, ep.y))
	else
		pos:Add(VMProduit(R, ep.y))
	end

	pos:Add(VMProduit(U, ep.z))

	return U
end

local function draw_element_closure(self, self2, name, index, vm, ViewModelElements, element, nodraw)
	local cles = VMECles(name)
	if self2.GetStatL(self, cles.active) == false then return end
	if self2.TFA_IsDrawingStencilSights and self2.GetStatL(self, "StencilSight_VElement") == name then return end

	local pos, ang, vmo = VMOrientation(self, self2, ViewModelElements, element, vm)
	if not pos and not element.bonemerge then return end

	self:PrecacheElement(element, true)

	local model = element.curmodel
	local sprite = element.spritemat

	local dodraw = nodraw == DRAW_AND_SETUP or nodraw == ONLY_DRAW
	local dosetup = nodraw == DRAW_AND_SETUP or nodraw == ONLY_SETUP

	if element.type == "Model" and IsValid(model) then
		if not element.bonemerge and dosetup then
			mirror:Identity()

			if self2.ViewModelFlip then
				if vmo then
					local U = VMDecale(pos, vmo, element.pos, true)
					model:SetPos(pos)

					ang:RotateAroundAxis(U, -element.angle.y)
				else
					model:SetPos(pos + ang:Forward() * element.pos.x - ang:Right() * element.pos.y + ang:Up() * element.pos.z)

					ang:RotateAroundAxis(ang:Up(), -element.angle.y)
				end

				ang:RotateAroundAxis(ang:Right(), element.angle.p)
				ang:RotateAroundAxis(ang:Forward(), -element.angle.r)

				mirror:Scale(mirror_scale)
				mirror:Scale(element.size)
			else
				if vmo then
					local U = VMDecale(pos, vmo, element.pos, false)
					model:SetPos(pos)

					ang:RotateAroundAxis(U, element.angle.y)
				else
					model:SetPos(pos + ang:Forward() * element.pos.x + ang:Right() * element.pos.y + ang:Up() * element.pos.z)

					ang:RotateAroundAxis(ang:Up(), element.angle.y)
				end

				ang:RotateAroundAxis(ang:Right(), element.angle.p)
				ang:RotateAroundAxis(ang:Forward(), element.angle.r)

				mirror:Scale(normal_scale)
				mirror:Scale(element.size)
			end

			model:SetAngles(ang)
			model:EnableMatrix("RenderMultiply", mirror)
		end

		if dodraw then
			if element.surpresslightning then
				render.SuppressEngineLighting(true)
			end

			local material = self:GetStatL(cles.material)

			if not material or material == "" then
				model:SetMaterial("")
			elseif model:GetMaterial() ~= material then
				model:SetMaterial(material)
			end

			local skin = self:GetStatL(cles.skin)

			if skin and skin ~= model:GetSkin() then
				model:SetSkin(skin)
			end

			if not self2.SCKMaterialCached_V[name] then
				self2.SCKMaterialCached_V[name] = true

				local materialtable = self:GetStatL(cles.materials, {})
				local entmats = table.GetKeys(model:GetMaterials())

				for _, k in ipairs(entmats) do
					model:SetSubMaterial(k - 1, materialtable[k] or "")
				end
			end
		end

		if dosetup then
			if not self2.VElementsBodygroupsCache[index] then
				self2.VElementsBodygroupsCache[index] = #model:GetBodyGroups() - 1
			end

			if self2.VElementsBodygroupsCache[index] then
				for _b = 0, self2.VElementsBodygroupsCache[index] do
					local newbg = self2.GetStatL(self, VMECleBodygroup(cles, _b), 0) -- names are not supported, use overridetable

					if model:GetBodygroup(_b) ~= newbg then
						model:SetBodygroup(_b, newbg)
					end
				end
			end

			if element.bonemerge then
				model:SetPos(pos)
				model:SetAngles(ang)

				if element.rel and ViewModelElements[element.rel] and IsValid(ViewModelElements[element.rel].curmodel) then
					element.parModel = ViewModelElements[element.rel].curmodel
				else
					element.parModel = self2.OwnerViewModel or self
				end

				if model:GetParent() ~= element.parModel then
					model:SetParent(element.parModel)
				end

				if not model:IsEffectActive(EF_BONEMERGE) then
					model:AddEffects(EF_BONEMERGE)
					model:AddEffects(EF_BONEMERGE_FASTCULL)
					model:SetMoveType(MOVETYPE_NONE)
					model:SetLocalPos(vector_origin)
					model:SetLocalAngles(angle_zero)
				end
			elseif model:IsEffectActive(EF_BONEMERGE) then
				model:RemoveEffects(EF_BONEMERGE)
				model:SetParent(NULL)
			end
		end

		if dodraw then
			render.SetColorModulation(element.color.r / 255, element.color.g / 255, element.color.b / 255)
			render.SetBlend(element.color.a / 255)
		end

		if dosetup and model.tfa_next_setup_bones ~= next_setup_bones then
			model:InvalidateBoneCache()
			model:SetupBones()
			model.tfa_next_setup_bones = next_setup_bones
		end

		if dodraw then
			if self2.ViewModelFlip then
				render.CullMode(MATERIAL_CULLMODE_CW)
			end

			model:DrawModel()

			render.SetBlend(1)
			render.SetColorModulation(1, 1, 1)

			if self2.ViewModelFlip then
				render.CullMode(MATERIAL_CULLMODE_CCW)
			end

			if element.surpresslightning then
				render.SuppressEngineLighting(false)
			end
		end
	elseif dodraw and element.type == "Sprite" and sprite then
		local drawpos

		if vmo then
			VMDecale(pos, vmo, element.pos, false)
			drawpos = pos
		else
			drawpos = pos + ang:Forward() * element.pos.x + ang:Right() * element.pos.y + ang:Up() * element.pos.z
		end

		render.SetMaterial(sprite)
		render.DrawSprite(drawpos, element.size.x, element.size.y, element.color)
	elseif dodraw and element.type == "Quad" and element.draw_func then
		local drawpos

		if vmo then
			local U = VMDecale(pos, vmo, element.pos, false)
			drawpos = pos
			ang:RotateAroundAxis(U, element.angle.y)
		else
			drawpos = pos + ang:Forward() * element.pos.x + ang:Right() * element.pos.y + ang:Up() * element.pos.z
			ang:RotateAroundAxis(ang:Up(), element.angle.y)
		end

		ang:RotateAroundAxis(ang:Right(), element.angle.p)
		ang:RotateAroundAxis(ang:Forward(), element.angle.r)

		cam.Start3D2D(drawpos, ang, element.size)
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
		render.PushFilterMag(TEXFILTER.ANISOTROPIC)

		drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func, self, nil, nil, nil
		ProtectedCall(dodrawfn)

		render.PopFilterMin()
		render.PopFilterMag()
		cam.End3D2D()
	end
end

function SWEP:ViewModelDrawn()
	local self2 = self:GetTable()
	render.SetBlend(1)

	if self2.DrawHands then
		self2.DrawHands(self)
	end

	local vm = self.OwnerViewModel
	if not IsValid(vm) then return end
	if not self:GetOwner().GetHands then return end

	if self2.UseHands then
		local hands = self:GetOwner():GetHands()

		if IsValid(hands) then
			if not self2.GetHidden(self) then
				hands:SetParent(vm)
			else
				hands:SetParent(nil)
				hands:SetPos(tmpvec)
			end
		end
	end

	self2.UpdateBonePositions(self, vm)

	if not self2.CameraAttachment then
		self2.CameraAttachment = -1

		for _, v in ipairs(self2.CameraAttachments) do
			local attid = vm:LookupAttachment(v)

			if attid and attid > 0 then
				self2.CameraAttachment = attid
				break
			end
		end
	end

	if self2.CameraAttachment and self2.CameraAttachment > 0 then
		local angpos = vm:GetAttachment(self2.CameraAttachment)

		if angpos and angpos.Ang then
			local ftv = FrameTime()
			local angv = angpos.Ang
			local off = vm:WorldToLocalAngles(angv)
			local spd = 15
			local cycl = vm:GetCycle()
			self2.CameraAngCache = self2.CameraAngCache or off

			for _, v in pairs(self2.CameraAttachmentOffsets) do
				local offtype = v[1]
				local offang = v[2]

				if offtype == "p" then
					off:RotateAroundAxis(off:Right(), offang)
				elseif offtype == "y" then
					off:RotateAroundAxis(off:Up(), offang)
				elseif offtype == "r" then
					off:RotateAroundAxis(off:Forward(), offang)
				end
			end

			if self2.ViewModelFlip then
				off = Angle()
			end

			local stat = self:GetStatus()

			if (stat == TFA.Enum.STATUS_DRAW) and cycl < 0.05 then
				local mul = cycl / 0.05

				self2.CameraAngCache.p = self2.CameraAngCache.p * mul
				self2.CameraAngCache.y = self2.CameraAngCache.y * mul
				self2.CameraAngCache.r = self2.CameraAngCache.r * mul
			elseif TFA.Enum.HolsterStatus[stat] and cycl > 0.95 and not self2.GetStatL(self, "ProceduralHolsterEnabled") then
				local mul = 1 - (cycl - 0.95) / 0.05

				self2.CameraAngCache.p = self2.CameraAngCache.p * mul
				self2.CameraAngCache.y = self2.CameraAngCache.y * mul
				self2.CameraAngCache.r = self2.CameraAngCache.r * mul
			end

			self2.CameraAngCache.p = math.Approach(self2.CameraAngCache.p, off.p, (self2.CameraAngCache.p - off.p) * ftv * spd)
			self2.CameraAngCache.y = math.Approach(self2.CameraAngCache.y, off.y, (self2.CameraAngCache.y - off.y) * ftv * spd)
			self2.CameraAngCache.r = math.Approach(self2.CameraAngCache.r, off.r, (self2.CameraAngCache.r - off.r) * ftv * spd)
		else
			self2.CameraAngCache.p = 0
			self2.CameraAngCache.y = 0
			self2.CameraAngCache.r = 0
		end
	end

	local ViewModelElements = self:GetStatRawL("ViewModelElements") or {}
	local ViewModelBodygroups = self:GetStatRawL("ViewModelBodygroups")

	if ViewModelElements and self2.HasInitAttachments then
		-- ViewModelElements = self:GetStatL("ViewModelElements")
		-- self:CreateModels(ViewModelElements, true)

		self2.SCKMaterialCached_V = self2.SCKMaterialCached_V or {}

		if not self2.vRenderOrder then
			self:RebuildModsRenderOrder()
		end

		vm:InvalidateBoneCache()
		vm:SetupBones()
		next_setup_bones = next_setup_bones + 1

		-- SUNSET PERF 30/10/2026 : tour d'elements : orientations des os lues une fois (voir VMOrientation)
		vmo_tour = (vmo_tour % 1000000) + 1

		for index = 1, #self2.vRenderOrder do
			local name = self2.vRenderOrder[index]
			local element = ViewModelElements[name]

			if not element then
				self:RebuildModsRenderOrder()
				break
			end

			if element.type == "Bodygroup" then
				if element.index and element.value_active then
					-- SUNSET PERF 30/10/2026 : table creee ici seulement s'il n'y en a pas (avant : "or {}" a chaque image)
					ViewModelBodygroups = ViewModelBodygroups or {}
					ViewModelBodygroups[element.index] = self2.GetStatL(self, VMECles(name).active) and element.value_active or (element.value_inactive or 0)
				end

				goto CONTINUE
			end

			if element.hide then goto CONTINUE end

			if element.type == "Quad" and element.draw_func_outer then goto CONTINUE end
			if not element.bone and not element.attachment then goto CONTINUE end

			draw_element_closure(self, self2, name, index, vm, ViewModelElements, element, element.translucent == true and ONLY_SETUP or DRAW_AND_SETUP)

			::CONTINUE::
		end

		vmo_tour = 0
	end

	if not self2.UseHands and self2.ViewModelDrawnPost then
		self:ViewModelDrawnPost()
		self:ViewModelDrawnPostFinal()
	end

	if self2.ShellEjectionQueue ~= 0 then
		for i = 1, self2.ShellEjectionQueue do
			self:MakeShell(true)
		end

		self2.ShellEjectionQueue = 0
	end
end

function SWEP:ViewModelDrawnPostFinal()
	local self2 = self:GetTable()
	local vm = self.OwnerViewModel
	if not IsValid(vm) then return end

	local ViewModelElements = self:GetStatRawL("ViewModelElements")
	if not ViewModelElements then return end

	for index = 1, #self2.vRenderOrder do
		local name = self2.vRenderOrder[index]
		local element = ViewModelElements[name]

		if element.hide or not element.translucent then goto CONTINUE end

		if element.type == "Quad" and element.draw_func_outer then goto CONTINUE end
		if not element.bone and not element.attachment then goto CONTINUE end

		draw_element_closure(self, self2, name, index, vm, ViewModelElements, element, ONLY_DRAW)

		::CONTINUE::
	end
end

function SWEP:ViewModelDrawnPost()
	local self2 = self:GetTable()
	if not self2.VMIV(self) then return end

	if not self.ViewModelFlip then
		self2.CacheSightsPos(self, self.OwnerViewModel, false)
	end

	local ViewModelElements = self:GetStatRaw("ViewModelElements", TFA.LatestDataVersion)

	if not ViewModelElements or not self2.vRenderOrder then return end

	for index = 1, #self2.vRenderOrder do
		local name = self2.vRenderOrder[index]
		local element = ViewModelElements[name]

		if element.type == "Quad" and element.draw_func_outer and not element.hide and (element.bone or element.attachment and element.attachment ~= "") and self:GetStatL("ViewModelElements." .. name .. ".active") ~= false then
			local pos, ang = self:GetBoneOrientation(ViewModelElements, element, self2.OwnerViewModel)

			if pos then
				local drawpos = pos + ang:Forward() * element.pos.x + ang:Right() * element.pos.y + ang:Up() * element.pos.z

				ang:RotateAroundAxis(ang:Up(), element.angle.y)
				ang:RotateAroundAxis(ang:Right(), element.angle.p)
				ang:RotateAroundAxis(ang:Forward(), element.angle.r)

				drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func_outer, self, drawpos, ang, element.size
				ProtectedCall(dodrawfn)
			end
		end
	end
end

--[[
Function Name:  DrawWorldModel
Syntax: self:DrawWorldModel().  Automatically called already.
Returns:  Nothing.
Notes:  This draws the world model, plus its attachments.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
-- SUNSET PERF 24/09/2026 : vrai si l'arme appartient a un AUTRE joueur plus loin
-- que cl_tfa_perf_wmodel_distance (cree par sunseteasy_armes/autorun/cl_tfa_performance.lua,
-- 1500 u par defaut, 0 = LOD desactive). Distance depuis la vue en cours (EyePos).
local sunset_lod_cv
-- GetBoneOrientationBase : declaree en haut du fichier (SWEP:GetBoneOrientation de ce fichier, plus bas)

local function SunsetWorldModelIsFar(ply)
	if ply == LocalPlayer() then return false end

	sunset_lod_cv = sunset_lod_cv or GetConVar("cl_tfa_perf_wmodel_distance")
	local dist = sunset_lod_cv and sunset_lod_cv:GetFloat() or 1500
	if dist <= 0 then return false end

	return EyePos():DistToSqr(ply:GetPos()) > dist * dist
end

function SWEP:DrawWorldModel()
	local self2 = self:GetTable()

	local skinStat = self2.GetStatL(self, "Skin")
	if isnumber(skinStat) then
		if self:GetSkin() ~= skinStat then
			self:SetSkin(skinStat)
		end
	end

	if not self2.MaterialCached_W and self2.GetStatL(self, "MaterialTable_W") then
		self2.MaterialCached_W = {}
		self:SetSubMaterial()

		local collectedKeys = table.GetKeys(self2.GetStatL(self, "MaterialTable_W"))
		table.Merge(collectedKeys, table.GetKeys(self2.GetStatL(self, "MaterialTable")))

		for _, k in ipairs(collectedKeys) do
			if (k == "BaseClass") then goto CONTINUE end

			local v = self2.GetStatL(self, "MaterialTable_W")[k]

			if not self2.MaterialCached_W[k] then
				self:SetSubMaterial(k - 1, v)
				self2.MaterialCached_W[k] = true
			end

			::CONTINUE::
		end
	end

	local ply = self:GetOwner()
	local validowner = IsValid(ply)

	-- SUNSET PERF 24/09/2026 : LOD distance pour les armes des AUTRES joueurs
	-- (au-dela de cl_tfa_perf_wmodel_distance, 1500 u par defaut) : on ne force
	-- plus le recalcul des os du joueur (ply:SetupBones + InvalidateBoneCache =
	-- os calcules 2x par frame) et on ne dessine plus WElements / laser / lampe.
	-- Le modele de base de l'arme reste dessine.
	local sunset_far = validowner and SunsetWorldModelIsFar(ply)

	if validowner then
		-- why? this tanks FPS because source doesn't have a chance to setup bones when it needs to
		-- instead we ask it to do it `right now`
		-- k then
		if not sunset_far then
			ply:SetupBones()
			ply:InvalidateBoneCache()
		end
		self:InvalidateBoneCache()
	end

	if self2.ShowWorldModel == nil or self2.ShowWorldModel or not validowner then
		self2.WorldModelOffsetUpdate(self, ply)
		self2.ProcessBodygroups(self)

		self:DrawModel()
	end

	-- SUNSET PERF 24/09/2026 : arme lointaine -> modele de base seul. Les
	-- projected textures laser/lampe deja creees sont retirees (sinon figees).
	-- Exception : ShowWorldModel == false (l'arme visible EST un WElement) ->
	-- on garde les WElements pour qu'elle ne disparaisse pas.
	if sunset_far then
		self2.UpdateWMBonePositions(self)

		if self2.ShowWorldModel == false then
			self:SetupBones()
			self:DrawWElements()
		end

		self:CleanLaser()
		self:CleanFlashlight()

		return
	end

	self:SetupBones()
	self2.UpdateWMBonePositions(self)

	self:DrawWElements()

	if IsValid(self) and self.IsTFAWeapon and (self:GetOwner() ~= LocalPlayer() or not self:IsFirstPerson()) then
		self2.UpdateProjectedTextures(self, false)
	end
end

function SWEP:DrawWElements()
	local self2 = self:GetTable()

	local WorldModelElements = self2.GetStatRaw(self, "WorldModelElements", TFA.LatestDataVersion)

	if not WorldModelElements then return end

	if not self2.SCKMaterialCached_W then
		self2.SCKMaterialCached_W = {}
	end

	if not self2.wRenderOrder then
		self2.RebuildModsRenderOrder(self)
	end

	local ply = self:GetOwner()
	local validowner = IsValid(ply)

	-- SUNSET PERF 29/10/2026 (serie 8) : les accessoires fusionnes (bonemerge, tous ceux des INS2 :
	-- viseur, rail, silencieux, poignee...) lisent tous le meme os de l'arme (os 0 pour bone = "") :
	-- GetBoneMatrix + GetTranslation + GetAngles (3 objets) et 2 LookupBone par accessoire actif. Le
	-- resultat est le meme pour tous dans ce dessin (os de l'arme deja calcules, pos/ang seulement
	-- passes a SetPos/SetAngles, jamais modifies dans ce cas) : lu une fois par dessin et par
	-- (entite, os ou attache). Seulement avec le GetBoneOrientation de la base, et pour le type Model.
	local lb_arg, lb_ent
	local mo_ok, mo_ent, mo_att, mo_nom, mo_gen, mo_pos, mo_ang

	for index = 1, #self2.wRenderOrder do
		local name = self2.wRenderOrder[index]
		local element = WorldModelElements[name]

		if not element then
			self2.RebuildModsRenderOrder(self)
			break
		end

		local cles = WMECles(name)

		if element.type == "Bodygroup" then
			if element.index and element.value_active then
				self2.WorldModelBodygroups[element.index] = self2.GetStatL(self, cles.active) and element.value_active or (element.value_inactive or 0)
			end

			goto CONTINUE
		end

		if element.hide then goto CONTINUE end
		if self2.GetStatL(self, cles.active) == false then goto CONTINUE end

		local bone_ent
		local bone_arg = element.bone or "ValveBiped.Bip01_R_Hand"

		if lb_ent and bone_arg == lb_arg then
			bone_ent = lb_ent
		else
			bone_ent = (validowner and ply:LookupBone(bone_arg)) and ply or self
			lb_arg, lb_ent = bone_arg, bone_ent
		end

		local pos, ang

		if element.bonemerge and element.type == "Model" and self2.GetBoneOrientation == GetBoneOrientationBase then
			-- meme os que GetBoneOrientation (branche "rel" ignoree en bonemerge)
			local att = element.attachment ~= nil
			local nom = element.bone and (att and element.attachment or element.bone) or "ValveBiped.Bip01_R_Hand"

			if mo_ok and mo_ent == bone_ent and mo_att == att and mo_nom == nom and mo_gen == next_setup_bones then
				pos, ang = mo_pos, mo_ang
			else
				if element.bone then
					pos, ang = GetBoneOrientationBase(self, WorldModelElements, element, bone_ent)
				else
					pos, ang = GetBoneOrientationBase(self, WorldModelElements, element, bone_ent, "ValveBiped.Bip01_R_Hand")
				end

				mo_ok, mo_ent, mo_att, mo_nom, mo_gen, mo_pos, mo_ang = true, bone_ent, att, nom, next_setup_bones, pos, ang
			end
		elseif element.bone then
			pos, ang = self2.GetBoneOrientation(self, WorldModelElements, element, bone_ent)
		else
			pos, ang = self2.GetBoneOrientation(self, WorldModelElements, element, bone_ent, "ValveBiped.Bip01_R_Hand")
		end

		if not pos and not element.bonemerge then goto CONTINUE end

		self2.PrecacheElement(self, element, true)

		local model = element.curmodel
		local sprite = element.spritemat

		if element.type == "Model" and IsValid(model) then
			if element.bonemerge then
				model:SetPos(pos)
				model:SetAngles(ang)
			else
				-- SUNSET PERF 28/10/2026 : pos est neuf (GetBoneOrientation), voir AddLocalOffset
				-- SUNSET PERF 30/10/2026 : 1er axe = Up rendu par AddLocalOffsetU (ang pas encore tourne)
				local up
				pos, up = AddLocalOffsetU(pos, ang, element.pos.x, element.pos.y, element.pos.z)
				model:SetPos(pos)

				ang:RotateAroundAxis(up, element.angle.y)
				ang:RotateAroundAxis(ang:Right(), element.angle.p)
				ang:RotateAroundAxis(ang:Forward(), element.angle.r)

				model:SetAngles(ang)
			end

			local material = self2.GetStatL(self, cles.material)

			if not material or material == "" then
				model:SetMaterial("")
			elseif model:GetMaterial() ~= material then
				model:SetMaterial(material)
			end

			local skin = self2.GetStatL(self, cles.skin)

			if skin and skin ~= model:GetSkin() then
				model:SetSkin(skin)
			end

			if not self2.SCKMaterialCached_W[name] then
				self2.SCKMaterialCached_W[name] = true

				local materialtable = self2.GetStatL(self, cles.materials, {})
				local entmats = table.GetKeys(model:GetMaterials())

				for _, k in ipairs(entmats) do
					model:SetSubMaterial(k - 1, materialtable[k] or "")
				end
			end

			if not self2.WElementsBodygroupsCache[index] then
				self2.WElementsBodygroupsCache[index] = #model:GetBodyGroups() - 1
			end

			if self2.WElementsBodygroupsCache[index] then
				for _b = 0, self2.WElementsBodygroupsCache[index] do
					local newbg = self2.GetStatL(self, WMECleBodygroup(cles, _b), 0) -- names are not supported, use overridetable

					if model:GetBodygroup(_b) ~= newbg then
						model:SetBodygroup(_b, newbg)
					end
				end
			end

			if element.surpresslightning then
				render.SuppressEngineLighting(true)
			end

			if element.bonemerge then
				if element.rel and WorldModelElements[element.rel] and IsValid(WorldModelElements[element.rel].curmodel) and WorldModelElements[element.rel].bone ~= "oof" then
					element.parModel = WorldModelElements[element.rel].curmodel
				else
					element.parModel = self
				end

				if model:GetParent() ~= element.parModel then
					model:SetParent(element.parModel)
				end

				if not model:IsEffectActive(EF_BONEMERGE) then
					model:AddEffects(EF_BONEMERGE)
					model:SetLocalPos(vector_origin)
					model:SetLocalAngles(angle_zero)
				end
			elseif model:IsEffectActive(EF_BONEMERGE) then
				model:RemoveEffects(EF_BONEMERGE)
				model:SetParent(nil)
			end

			render.SetColorModulation(element.color.r / 255, element.color.g / 255, element.color.b / 255)
			render.SetBlend(element.color.a / 255)

			model:DrawModel()

			render.SetBlend(1)
			render.SetColorModulation(1, 1, 1)

			if element.surpresslightning then
				render.SuppressEngineLighting(false)
			end
		elseif element.type == "Sprite" and sprite then
			local drawpos = AddLocalOffset(pos, ang, element.pos.x, element.pos.y, element.pos.z)
			render.SetMaterial(sprite)
			render.DrawSprite(drawpos, element.size.x, element.size.y, element.color)
		elseif element.type == "Quad" and element.draw_func then
			-- SUNSET PERF 30/10/2026 : 1er axe = Up rendu par AddLocalOffsetU (ang pas encore tourne)
			local drawpos, up = AddLocalOffsetU(pos, ang, element.pos.x, element.pos.y, element.pos.z)
			ang:RotateAroundAxis(up, element.angle.y)
			ang:RotateAroundAxis(ang:Right(), element.angle.p)
			ang:RotateAroundAxis(ang:Forward(), element.angle.r)
			cam.Start3D2D(drawpos, ang, element.size)

			drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func, self, nil, nil, nil
			ProtectedCall(dodrawfn)

			cam.End3D2D()
		end

		::CONTINUE::
	end
end

function SWEP:WorldModelOffsetUpdate(ply)
	if not IsValid(ply) then
		self:SetRenderOrigin(nil)
		self:SetRenderAngles(nil)

		local WorldModelOffset = self:GetStatRawL("WorldModelOffset")

		if WorldModelOffset and WorldModelOffset.Scale then
			self:SetModelScale(WorldModelOffset.Scale, 0)
		end

		return
	end


	local WorldModelOffset = self:GetStatRawL("WorldModelOffset")

		-- THIS IS DANGEROUS
	if WorldModelOffset and WorldModelOffset.Pos and WorldModelOffset.Ang then
		-- TO DO ONLY CLIENTSIDE
		-- since this will break hitboxes!
		local handBone = ply:LookupBone("ValveBiped.Bip01_R_Hand")

		if handBone then
			--local pos, ang = ply:GetBonePosition(handBone)
			local pos, ang
			local mat = ply:GetBoneMatrix(handBone)

			if mat then
				pos, ang = mat:GetTranslation(), mat:GetAngles()
			else
				pos, ang = ply:GetBonePosition(handBone)
			end

			local opos, oang, oscale = WorldModelOffset.Pos, WorldModelOffset.Ang, WorldModelOffset.Scale

			-- SUNSET PERF 28/10/2026 : pos est neuf (GetTranslation / GetBonePosition), voir AddLocalOffset
			-- SUNSET PERF 30/10/2026 : 1er axe = Up rendu par AddLocalOffsetU (ang pas encore tourne),
			-- un Vector de moins par arme dessinee (capture du 30/10 : deagle 137 Ko/s)
			local up
			pos, up = AddLocalOffsetU(pos, ang, opos.Forward, opos.Right, opos.Up)
			ang:RotateAroundAxis(up, oang.Up)
			ang:RotateAroundAxis(ang:Right(), oang.Right)
			ang:RotateAroundAxis(ang:Forward(), oang.Forward)
			self:SetRenderOrigin(pos)
			self:SetRenderAngles(ang)
			--if WorldModelOffset.Scale and ( !self2.MyModelScale or ( WorldModelOffset and self2.MyModelScale!=WorldModelOffset.Scale ) ) then
			self:SetModelScale(oscale or 1, 0)
			--end
		end
	end
end

--[[
Function Name:  GetBoneOrientation
Syntax: self:GetBoneOrientation( base bone mod table, bone mod table, entity, bone override ).
Returns:  Position, Angle.
Notes:  This is a very specific function for a specific purpose, and shouldn't be used generally to get a bone's orientation.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:GetBoneOrientation(basetabl, tabl, ent, bone_override, isVM, isAttachment, isNonRoot)
	local bone, pos, ang

	if not IsValid(ent) then return Vector(), Angle() end

	if not isNonRoot and tabl.rel and tabl.rel ~= "" and not tabl.bonemerge then
		local v = basetabl[tabl.rel]
		if not v then return Vector(), Angle() end

		local boneName = tabl.bone

		if tabl.attachment and tabl.attachment ~= "" and v.curmodel:LookupAttachment(tabl.attachment) ~= 0 then
			pos, ang = self:GetBoneOrientation(basetabl, v, v.curmodel, tabl.attachment, isVM, true, true)

			if pos and ang then return pos, ang end
		elseif v.curmodel and ent ~= v.curmodel and (v.bonemerge or (boneName and boneName ~= "" and v.curmodel:LookupBone(boneName))) then
			pos, ang = self:GetBoneOrientation(basetabl, v, v.curmodel, boneName, isVM, false, true)

			if pos and ang then return pos, ang end
		else
			--As clavus states in his original code, don't make your elements named the same as a bone, because recursion.
			pos, ang = self:GetBoneOrientation(basetabl, v, ent, nil, isVM, false, true)

			if pos and ang then
				-- SUNSET PERF 28/10/2026 : pos est neuf (appel ci-dessus), voir AddLocalOffset
				-- SUNSET PERF 30/10/2026 : 1er axe = Up rendu par AddLocalOffsetU (ang pas encore tourne)
				local up
				pos, up = AddLocalOffsetU(pos, ang, v.pos.x, v.pos.y, v.pos.z)

				ang:RotateAroundAxis(up, v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				-- For mirrored viewmodels.  You might think to scale negatively on X, but this isn't the case.

				return pos, ang
			end
		end
	end

	if isAttachment == nil then isAttachment = tabl.attachment ~= nil end

	if isnumber(bone_override) then
		bone = bone_override
	elseif isAttachment then
		bone = ent:LookupAttachment(bone_override or tabl.attachment)
	else
		bone = ent:LookupBone(bone_override or tabl.bone) or 0
	end

	if not bone or bone == -1 then return end
	-- SUNSET PERF 28/10/2026 : le Vector/Angle nuls n'etaient utilises que si l'os ou l'attache manque ;
	-- ils etaient crees a chaque appel puis remplaces. Crees seulement dans ce cas (resultat identique).
	local found

	if ent.tfa_next_setup_bones ~= next_setup_bones then
		ent:InvalidateBoneCache()
		ent:SetupBones()
		ent.tfa_next_setup_bones = next_setup_bones
	end

	if isAttachment then
		-- mmmm yes tasty LuaVM memory
		-- GC screams in agony
		local get = ent:GetAttachment(bone)

		if get then
			pos, ang, found = get.Pos, get.Ang, true
		end
	else

		local m = ent:GetBoneMatrix(bone)

		if m then
			pos, ang, found = m:GetTranslation(), m:GetAngles(), true
		end
	end

	if not found then
		pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
	end

	-- SUNSET PERF 29/10/2026 : local owner = self:GetOwner() retire (jamais lu, un appel C par element dessine)

	if isVM and self.ViewModelFlip then
		ang.r = -ang.r
	end

	return pos, ang
end

GetBoneOrientationBase = SWEP.GetBoneOrientation
--[[
Function Name:  CleanModels
Syntax: self:CleanModels( elements table ).
Returns:   Nothing.
Notes:  Removes all existing models.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:CleanModels(input)
	if not istable(input) then return end

	for _, v in pairs(input) do
		if (v.type == "Model" and v.curmodel) then
			if IsValid(v.curmodel) then
				v.curmodel:Remove()
			end

			v.curmodel = nil
		elseif (v.type == "Sprite" and v.sprite and v.sprite ~= "" and (not v.spritemat or v.cursprite ~= v.sprite)) then
			v.cursprite = nil
			v.spritemat = nil
		end
	end
end

function SWEP:PrecacheElementModel(element, is_vm)
	element.curmodel = ClientsideModel(element.model, RENDERGROUP_OTHER)
	element.curmodel.tfa_gun_parent = self
	element.curmodel.tfa_gun_clmodel = true

	if self.SWEPConstructionKit then
		TFA.RegisterClientsideModel(element.curmodel, self)
	end

	if not IsValid(element.curmodel) then
		element.curmodel = nil
		return
	end

	element.curmodel:SetPos(self:GetPos())
	element.curmodel:SetAngles(self:GetAngles())
	element.curmodel:SetParent(self)
	element.curmodel:SetOwner(self)
	element.curmodel:SetNoDraw(true)

	if element.material then
		element.curmodel:SetMaterial(element.material or "")
	end

	if element.skin then
		element.curmodel:SetSkin(element.skin)
	end

	local matrix = Matrix()
	matrix:Scale(element.size)

	element.curmodel:EnableMatrix("RenderMultiply", matrix)
	element.curmodelname = element.model
	element.view = is_vm == true

	-- // make sure we create a unique name based on the selected options
end

do
	local tocheck = {"nocull", "additive", "vertexalpha", "vertexcolor", "ignorez"}

	function SWEP:PrecacheElementSprite(element, is_vm)
		if element.vmt then
			element.spritemat = Material(element.sprite)
			element.cursprite = element.sprite
			return
		end

		local name = "tfa-" .. element.sprite .. "-"

		local params = {
			["$basetexture"] = element.sprite
		}

		for _, element_property in ipairs(tocheck) do
			if (element[element_property]) then
				params["$" .. element_property] = 1
				name = name .. "1"
			else
				name = name .. "0"
			end
		end

		element.cursprite = element.sprite
		element.spritemat = CreateMaterial(name, "UnlitGeneric", params)
	end
end

function SWEP:PrecacheElement(element, is_vm)
	if element.type == "Model" and element.model and (not IsValid(element.curmodel) or element.curmodelname ~= element.model) and element.model ~= "" then
		if IsValid(element.curmodel) then
			element.curmodel:Remove()
		end

		self:PrecacheElementModel(element, is_vm)
	elseif (element.type == "Sprite" and element.sprite and element.sprite ~= "" and (not element.spritemat or element.cursprite ~= element.sprite)) then
		self:PrecacheElementSprite(element, is_vm)
	end
end

--[[
Function Name:  CreateModels
Syntax: self:CreateModels( elements table ).
Returns:   Nothing.
Notes:  Creates the elements for whatever you give it.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:CreateModels(input, is_vm)
	if not istable(input) then return end

	for _, element in pairs(input) do
		self:PrecacheElement(element, is_vm)
	end
end

--[[
Function Name:  UpdateBonePositions
Syntax: self:UpdateBonePositions( viewmodel ).
Returns:   Nothing.
Notes:   Updates the bones for a viewmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
local bpos, bang
local onevec = Vector(1, 1, 1)
local getKeys = table.GetKeys

local function appendTable(t, t2)
	for i = 1, #t2 do
		t[#t + 1] = t2[i]
	end
end

SWEP.ChildrenScaled = {}
SWEP.ViewModelBoneMods_Children = {}

function SWEP:ScaleChildBoneMods(ent,bone,cumulativeScale)
	if self.ChildrenScaled[bone] then
		return
	end
	self.ChildrenScaled[bone] = true
	local boneid = ent:LookupBone(bone)
	if not boneid then return end
	local curScale = (cumulativeScale or Vector(1,1,1)) * 1
	if self.ViewModelBoneMods[bone] then
		curScale = curScale * self.ViewModelBoneMods[bone].scale
	end
	local ch = ent:GetChildBones(boneid)
	if ch and #ch > 0 then
		for _, boneChild in ipairs(ch) do
			self:ScaleChildBoneMods(ent,ent:GetBoneName(boneChild),curScale)
		end
	end
	if self.ViewModelBoneMods[bone] then
		self.ViewModelBoneMods[bone].scale = curScale
	else
		self.ViewModelBoneMods_Children[bone] = {
			["pos"] = vector_origin,
			["angle"] = angle_zero,
			["scale"] = curScale * 1
		}
	end
end

local vmbm_old_count = 0

-- SUNSET PERF 30/10/2026 : lecture directe d'une table de stat de la liste noire du cache (voir
-- bonemodsDirects plus bas, meme regle) : quand ni accessoire, ni table-fonction, ni traduction de
-- version, ni hook TFA_GetStat ne touche a la table de l'arme, GetStatL rend une copie
-- (table.Copy : memes cles, memes valeurs, meme metatable) de cette table. Lecture seule ici.
local function statDirecte(self, self2, nom)
	local statPath, currentVersionStat, translate = self2.GetStatPath(self, nom, TFA.LatestDataVersion)
	local n = #statPath
	local src = self2

	for i = 1, n - 1 do
		src = src[statPath[i]]
		if not istable(src) then return end
	end

	local raw = src[statPath[n]]
	if not istable(raw) or raw.functionTable then return end

	local att = self2.AttachmentTableCache
	for i = 1, n do
		if not istable(att) then att = nil break end
		att = att[statPath[i]]
	end
	if att ~= nil then return end

	if translate(raw) ~= raw then return end
	if hook.Run("TFA_GetStat", self, currentVersionStat, raw) ~= nil then return end

	return raw
end

-- corps de la boucle de UpdateBonePositions, pour un nom d'os (inchange)
local function UpdateBoneMod(self, self2, vm, vmbm, k)
	if k == "wepEnt" then return end

	local v = vmbm[k] or self2.GetStatL(self, "ViewModelBoneMods." .. k)
	if not v then return end

	local vscale, vangle, vpos = v.scale, v.angle, v.pos

	local bone = vm:LookupBone(k)
	if not bone then return end

	local b = self2.GetStatL(self, "BlowbackBoneMods." .. k)

	if b then
		vscale = Lerp(self2.BlowbackCurrent, vscale, vscale * b.scale)
		vangle = vangle + b.angle * self2.BlowbackCurrent
		vpos = vpos + b.pos * self2.BlowbackCurrent
	end

	if vm:GetManipulateBoneScale(bone) ~= vscale then
		vm:ManipulateBoneScale(bone, vscale)
	end

	if vm:GetManipulateBoneAngles(bone) ~= vangle then
		vm:ManipulateBoneAngles(bone, vangle)
	end

	if vm:GetManipulateBonePosition(bone) ~= vpos then
		vm:ManipulateBonePosition(bone, vpos)
	end
end

function SWEP:UpdateBonePositions(vm)
	local self2 = self:GetTable()
	-- SUNSET PERF 30/10/2026 : capture client du 30/10 14h18 (weapon_neon_rifle, 1 os modifie) :
	-- ViewModelBoneMods est dans la liste noire du cache des stats, GetStatL en refaisait une copie
	-- profonde a chaque image. Lue directement (statDirecte) des la 2e image : a la 1re
	-- (HasSetMetaVMBM pas encore pose), ScaleChildBoneMods et "wepEnt" modifient la table de l'arme
	-- APRES cette lecture, la copie d'avant est gardee pour cette image-la.
	local vmbm = self2.HasSetMetaVMBM and statDirecte(self, self2, "ViewModelBoneMods") or self2.GetStatL(self, "ViewModelBoneMods")

	local vmbm_count = 0

	if vmbm then
		vmbm_count = table.Count(vmbm)
	end

	if vmbm_old_count ~= vmbm_count then
		self:ResetBonePositions()
	end

	vmbm_old_count = vmbm_count

	if vmbm then
		local stat = self:GetStatus()

		if not self2.BlowbackBoneMods then
			self2.BlowbackBoneMods = {}
			self2.BlowbackCurrent = 0
		end

		if not self2.HasSetMetaVMBM then
			for k,v in pairs(self2.ViewModelBoneMods) do
				if (k == "BaseClass") then goto CONTINUE end -- do not name your bones like this pls

				local scale = v.scale

				if scale and scale.x ~= 1 or scale.y ~= 1 or scale.z ~= 1 then
					self:ScaleChildBoneMods(vm, k)
				end

				::CONTINUE::
			end

			for _,v in pairs(self2.BlowbackBoneMods) do
				v.pos_og = v.pos
				v.angle_og = v.angle
				v.scale_og = v.scale or onevec
			end

			self2.HasSetMetaVMBM = true
			self2.ViewModelBoneMods["wepEnt"] = self

			setmetatable(self2.ViewModelBoneMods, {__index = function(t,k)
				if not IsValid(self) then return end
				if self2.ViewModelBoneMods_Children[k] then return self2.ViewModelBoneMods_Children[k] end
				if not self2.BlowbackBoneMods[k] then return end
				if not ( self2.SequenceEnabled[ACT_VM_RELOAD_EMPTY] and TFA.Enum.ReloadStatus[stat] and self2.Blowback_PistolMode ) then
					self2.BlowbackBoneMods[k].pos = self2.BlowbackBoneMods[k].pos_og * self2.BlowbackCurrent
					self2.BlowbackBoneMods[k].angle = self2.BlowbackBoneMods[k].angle_og * self2.BlowbackCurrent
					self2.BlowbackBoneMods[k].scale = Lerp(self2.BlowbackCurrent, onevec, self2.BlowbackBoneMods[k].scale_og)
					return self2.BlowbackBoneMods[k]
				end
			end})
		end

		if not ( self2.SequenceEnabled[ACT_VM_RELOAD_EMPTY] and TFA.Enum.ReloadStatus[stat] and self2.Blowback_PistolMode ) then
			self2.BlowbackCurrent = math.Approach(self2.BlowbackCurrent, 0, self2.BlowbackCurrent * FrameTime() * 30)
		end

		-- SUNSET PERF 30/10/2026 : les 3 listes de cles (3 tables par image) ne sont plus construites :
		-- memes tables parcourues dans le meme ordre (vmbm, Blowback, enfants), lues aux memes moments,
		-- aucune n'est modifiee pendant la boucle (seuls des champs de BlowbackBoneMods[k] le sont).
		local bbm = self2.GetStatL(self, "BlowbackBoneMods") or self2.BlowbackBoneMods
		local enfants = self2.ViewModelBoneMods_Children

		for k in pairs(vmbm) do
			UpdateBoneMod(self, self2, vm, vmbm, k)
		end

		for k in pairs(bbm) do
			UpdateBoneMod(self, self2, vm, vmbm, k)
		end

		for k in pairs(enfants) do
			UpdateBoneMod(self, self2, vm, vmbm, k)
		end
	elseif self2.BlowbackBoneMods then
		for bonename, tbl in pairs(self2.BlowbackBoneMods) do
			local bone = vm:LookupBone(bonename)

			if bone and bone >= 0 then
				bpos = tbl.pos * self2.BlowbackCurrent
				bang = tbl.angle * self2.BlowbackCurrent
				vm:ManipulateBonePosition(bone, bpos)
				vm:ManipulateBoneAngles(bone, bang)
			end
		end
	end
end

--[[
Function Name:  ResetBonePositions
Syntax: self:ResetBonePositions( viewmodel ).
Returns:   Nothing.
Notes:   Resets the bones for a viewmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:ResetBonePositions(val)
	if SERVER then
		self:CallOnClient("ResetBonePositions", "")

		return
	end

	local vm = self.OwnerViewModel
	if not IsValid(vm) then return end
	if (not vm:GetBoneCount()) then return end

	for i = 0, vm:GetBoneCount() do
		vm:ManipulateBoneScale(i, Vector(1, 1, 1))
		vm:ManipulateBoneAngles(i, Angle(0, 0, 0))
		vm:ManipulateBonePosition(i, vector_origin)
	end
end

--[[
Function Name:  UpdateWMBonePositions
Syntax: self:UpdateWMBonePositions( worldmodel ).
Returns:   Nothing.
Notes:   Updates the bones for a worldmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
-- SUNSET PERF 29/10/2026 : capture client du 28/10 22h22 (74 joueurs) : DrawWorldModel de
-- tfa_ins2_arx160 510 Ko/s (5,5 Ko et 0,243 ms par dessin), ins2_ddm4v5 100 Ko/s (4,8 Ko par
-- dessin), tfa_ump45 0,55 Ko seulement. Cause : WorldModelBoneMods est dans la liste noire du cache
-- des stats (stat.lua), GetStatL le recalculait a chaque dessin avec 3 copies profondes de la table
-- (table.Copy, table.Copy, table.Merge). Meme remede que bodygroupsDirects (attachments.lua) : quand
-- ni accessoire, ni table-fonction, ni traduction de version, ni hook TFA_GetStat ne touche a la
-- table de l'arme, GetStatL rend exactement son contenu : on la lit directement (lecture seule ici).
-- Sinon, GetStatL comme avant.
-- SUNSET PERF 30/10/2026 : meme corps, mis en commun dans statDirecte (plus haut)
local function bonemodsDirects(self, self2)
	return statDirecte(self, self2, "WorldModelBoneMods")
end

-- SUNSET PERF 29/10/2026 : noms et parents des os du modele monde, fixes pour un modele : lus une
-- fois par modele (et par nombre d'os, au cas ou le modele n'etait pas encore charge) au lieu d'un
-- GetBoneName par os et par dessin (+ GetBoneParent / GetBoneName des parents des os modifies).
local wm_squelettes = {}

local function WMSquelette(ent)
	local mdl = ent:GetModel()
	local n = ent:GetBoneCount()
	local sq = mdl and wm_squelettes[mdl]

	if sq and sq.n == n then return sq end

	sq = { n = n, noms = {}, parents = {} }

	for bone = 0, n - 1 do
		sq.noms[bone] = ent:GetBoneName(bone)
		sq.parents[bone] = ent:GetBoneParent(bone)
	end

	if mdl and n > 0 then
		wm_squelettes[mdl] = sq
	end

	return sq
end

function SWEP:UpdateWMBonePositions()
	if not self.WorldModelBoneMods then
		self.WorldModelBoneMods = {}
	end

	local WM_BoneMods = bonemodsDirects(self, self:GetTable()) or self:GetStatL("WorldModelBoneMods", self.WorldModelBoneMods)

	if next(WM_BoneMods) then
		local sq = WMSquelette(self)
		local noms, parents = sq.noms, sq.parents

		for bone = 0, sq.n - 1 do
			local bonemod = WM_BoneMods[noms[bone]]
			if not bonemod then goto CONTINUE end

			local childscale
			local cur = parents[bone]

			while (cur ~= -1) do
				local par = WM_BoneMods[noms[cur]]

				if par then
					childscale = (childscale or onevec) * (par.scale or onevec)
				end

				cur = parents[cur] or -1
			end

			local s = (bonemod.scale or onevec)
			if childscale then
				s = s * childscale
			end

			if self:GetManipulateBoneScale(bone) ~= s then
				self:ManipulateBoneScale(bone, s)
			end

			local a = bonemod.angle or angle_zero

			if self:GetManipulateBoneAngles(bone) ~= a then
				self:ManipulateBoneAngles(bone, a)
			end

			local p = bonemod.pos or vector_origin

			if self:GetManipulateBonePosition(bone) ~= p then
				self:ManipulateBonePosition(bone, p)
			end

			::CONTINUE::
		end
	end
end

--[[
Function Name:  ResetWMBonePositions
Syntax: self:ResetWMBonePositions( worldmodel ).
Returns:   Nothing.
Notes:   Resets the bones for a worldmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:ResetWMBonePositions(wm)
	if SERVER then
		self:CallOnClient("ResetWMBonePositions", "")

		return
	end

	if not wm then
		wm = self
	end

	if not IsValid(wm) then return end

	for i = 0, wm:GetBoneCount() - 1 do
		wm:ManipulateBoneScale(i, Vector(1, 1, 1))
		wm:ManipulateBoneAngles(i, Angle(0, 0, 0))
		wm:ManipulateBonePosition(i, vector_origin)
	end
end

function SWEP:PreDrawStencilSight(vm, ply, SightElementTable)
end

function SWEP:PostDrawStencilSight(vm, ply, SightElementTable)
end

