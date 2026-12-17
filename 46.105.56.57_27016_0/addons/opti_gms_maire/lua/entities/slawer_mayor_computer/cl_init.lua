-- oink.industries
-- lua source: addons/opti_gms_maire/lua/entities/slawer_mayor_computer/cl_init.lua
include( "shared.lua" )

function ENT:CreateMenu()
	Slawer.Mayor.Menu = vgui.Create("Slawer.Mayor:Menu")
end

function ENT:Draw()
	self:DrawModel()

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 40000 then
		if IsValid(Slawer.Mayor.Menu) then
			Slawer.Mayor.Menu:LoadLockScreen()
			Slawer.Mayor.Menu:Remove()
			gui.EnableScreenClicker(false)
		end
		return
	end

	if not IsValid(Slawer.Mayor.Menu) then self:CreateMenu() end

	local Pos = self:GetPos() + self:GetUp() * 12.4 + self:GetForward() * -1.18 + self:GetRight() * 21.8
	local Ang = self:GetAngles()

	Ang:RotateAroundAxis(Ang:Up(),90)
	Ang:RotateAroundAxis(Ang:Forward(),85.8)

		Slawer.Mayor.Start3D2D( Pos, Ang, 0.04 )
			local menu = Slawer.Mayor.Menu

			if Slawer.Mayor.LookingTo == self then
				-- Usage actif : chemin complet (gestion souris + survol 3D2D).
				menu:SlawerMayorPaint3D2D()
			else
				-- Viewer passif (écran verrouillé affiché) : on rend le panneau
				-- À L'IDENTIQUE mais sans la machinerie de survol/souris
				-- (checkHover récursif + getCursorPos), inutile tant que le
				-- joueur ne contrôle pas l'écran. C'est ce qui coûtait cher
				-- pour chaque joueur massé devant le bureau du maire.
				menu.Origin = Pos
				menu.Scale  = 0.04
				menu.Angle  = Ang
				menu.Normal = Ang:Up()

				menu:SetPaintedManually(false)
					menu:PaintManual()
				menu:SetPaintedManually(true)
			end
		Slawer.Mayor.End3D2D()
end

-- SUNSET PERF 24/09/2026 : RENDERGROUP_BOTH sans DrawTranslucent -> le DrawTranslucent de
-- base_anim rappelait Draw() : modele + menu 3D2D peints 2 fois par frame.
function ENT:DrawTranslucent()
end

function ENT:OnRemove()
	Slawer.Mayor.FocusEntry = nil
	if Slawer.Mayor.LookingTo then
		gui.EnableScreenClicker(false)
		Slawer.Mayor.LookingTo = nil
	end
	if IsValid(Slawer.Mayor.FakeTextEntry) then Slawer.Mayor.FakeTextEntry:Remove() end
	if IsValid(Slawer.Mayor.Menu) then Slawer.Mayor.Menu:Remove() end
end
