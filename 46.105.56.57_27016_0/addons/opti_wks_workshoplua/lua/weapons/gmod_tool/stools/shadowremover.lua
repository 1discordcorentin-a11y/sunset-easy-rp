-- oink.industries
-- lua source: addons/opti_wks_workshoplua/lua/weapons/gmod_tool/stools/shadowremover.lua
TOOL.Category = "Render"
TOOL.Name = "#tool.shadowremover.name"
TOOL.Information = {
	{name = "left"},
	{name = "right"}
}

local function MakeShadowRemoved(ply, ent, data)
	-- Double check to prevent exploits
	if ent:GetClass() == "prop_physics" then
		if data.Shadow then
			ent:SetNW2Bool("ShadowRemover", true)
			duplicator.StoreEntityModifier(ent, "ShadowRemover", data)
		else
			ent:SetNW2Bool("ShadowRemover", nil)
			duplicator.ClearEntityModifier(ent, "ShadowRemover")
		end
	end
end

if SERVER then
	duplicator.RegisterEntityModifier("ShadowRemover", MakeShadowRemoved)
else
	language.Add("tool.shadowremover.name", "Shadow Remover")
	language.Add("tool.shadowremover.desc", "Retire les ombres sur les props")
	language.Add("tool.shadowremover.left", "Retire les ombres")
	language.Add("tool.shadowremover.right", "Remets les ombres")

	hook.Add("EntityNetworkedVarChanged", "ShadowRemover", function(ent, name, old, new)
		if name == "ShadowRemover" then
			if new then
				function ent:RenderOverride()
					render.SuppressEngineLighting(true)
					self:DrawModel()
					render.SuppressEngineLighting(false)
				end
			else
				ent.RenderOverride = nil
			end
		end
	end)
end

function TOOL:LeftClick(trace)
    local ent = trace.Entity

    if IsValid(ent) and ent:GetClass() == "prop_physics" then
        if CLIENT then return true end

        MakeShadowRemoved(self:GetOwner(), ent, {Shadow = true})

        return true
    end

    return false
end

function TOOL:RightClick(trace)
    local ent = trace.Entity

    if IsValid(ent) and ent:GetClass() == "prop_physics" then
        if CLIENT then return true end

        MakeShadowRemoved(self:GetOwner(), ent, {Shadow = false})

        return true
    end

    return false
end

