-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/libraries/client/cl_shadow.lua
shadow = shadow or {}
SHADOW = SHADOW or {}

-- Initialize shadow
function shadow.Initialize()

	local tShadows = {}
	local iScrW, iScrH = Sunset.ScrW, Sunset.ScrH
	local sResStr = iScrW..iScrH

	tShadows.oRT1 = GetRenderTarget("sunset_shadow_original_"..sResStr, iScrW, iScrH)
	tShadows.oRT2 = GetRenderTarget("sunset_shadow_shadow_"..sResStr, iScrW, iScrH)

	tShadows.mShadowMaterialOriginal = CreateMaterial("sunset_shadows_original", "UnlitGeneric", {
		["$translucent"] = 1,
		["$vertexalpha"] = 1,
		["$alpha"] = 1
	})

	tShadows.mShadowMaterialGray = CreateMaterial("sunset_shadows_grayscale", "UnlitGeneric", {
		["$translucent"] = 1,
		["$vertexalpha"] = 1,
		["$alpha"] = 1,
		["$color"] = "0 0 0",
		["$color2"] = "0 0 0"
	})

	function tShadows:IsEnabled()
		return (SF5Menu and not SF5Menu.GlobalVars.bFPSActive or true)
	end

	function tShadows:BeginShadow()

		if not self:IsEnabled() then return end

		render.PushRenderTarget(self.oRT1)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0,0,0,0)
		render.OverrideAlphaWriteEnable(false, false)
		cam.Start2D()

	end

	function tShadows:EndShadow(iItensity, iBlurOffset, iBlur, iOpacity, iDirection, iDistance, bShadowOnly)

		if not self:IsEnabled() then return end

		iOpacity = iOpacity or 255
		iDirection = iDirection or 0
		iDistance = iDistance or 0
		bShadowOnly = bShadowOnly or false

		render.CopyRenderTargetToTexture(self.oRT2)

		if iBlur > 0 then
			render.OverrideAlphaWriteEnable(true, true)
			render.BlurRenderTarget(self.oRT2, iBlurOffset, iBlurOffset, iBlur)
			render.OverrideAlphaWriteEnable(false, false) 
		end

		render.PopRenderTarget()

		self.mShadowMaterialOriginal:SetTexture("$basetexture", self.oRT1)
		self.mShadowMaterialGray:SetTexture("$basetexture", self.oRT2)

		local iOffX = math.sin(math.rad(iDirection)) * iDistance 
		local iOffY = math.cos(math.rad(iDirection)) * iDistance

		self.mShadowMaterialGray:SetFloat("$alpha", iOpacity / 255)

		render.SetMaterial(self.mShadowMaterialGray)
		for i = 1 , math.ceil(iItensity) do
			render.DrawScreenQuadEx(iOffX, iOffY, iScrW, iScrH)
		end

		if not bShadowOnly then
			self.mShadowMaterialOriginal:SetTexture("$basetexture", self.oRT1)

			render.SetMaterial(self.mShadowMaterialOriginal)
			render.DrawScreenQuad()
		end

		cam.End2D()

	end

	function tShadows:DrawShadowTexture(texture, iItensity, iBlurOffset, iBlur, iOpacity, iDirection, iDistance, bShadowOnly)

		if not self:IsEnabled() then return end

		iOpacity = iOpacity or 255
		iDirection = iDirection or 0
		iDistance = iDistance or 0
		bShadowOnly = bShadowOnly or false

		render.CopyTexture(texture, self.oRT2)

		if iBlur > 0 then
			render.PushRenderTarget(self.oRT2)
			render.OverrideAlphaWriteEnable(true, true)
			render.BlurRenderTarget(self.oRT2, iBlurOffset, iBlurOffset, iBlur)
			render.OverrideAlphaWriteEnable(false, false) 
			render.PopRenderTarget()
		end

		self.mShadowMaterialGray:SetTexture("$basetexture", self.oRT2)

		local iOffX = math.sin(math.rad(iDirection)) * iDistance 
		local iOffY = math.cos(math.rad(iDirection)) * iDistance

		self.mShadowMaterialGray:SetFloat("$alpha", iOpacity / 255)

		render.SetMaterial(self.mShadowMaterialGray)
		for i = 1 , math.ceil(iItensity) do
			render.DrawScreenQuadEx(iOffX, iOffY, iScrW, iScrH)
		end

		if not bShadowOnly then
			self.mShadowMaterialOriginal:SetTexture("$basetexture", texture)
			render.SetMaterial(self.mShadowMaterialOriginal)
			render.DrawScreenQuad()
		end

	end

	SHADOW = tShadows
	
end
hook.Add("OnScreenSizeChanged", "Sunset:Shadow:ReloadShadows", shadow.Initialize)
hook.Add("HUDPaintReady", "Sunset:Shadow:HUDPaintReady", shadow.Initialize)
shadow.Initialize()
