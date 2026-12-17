-- oink.industries
-- lua source: addons/sunseteasy_residence/lua/autorun/client/cl_sunseteasy_residence.lua
--[[
	Résidence Sunset : côté joueur.
	- « [E] Ascenseur » quand on vise une porte d'ascenseur (rez-de-chaussée de la banque ou hall de la résidence)
	- un panneau au-dessus de chaque porte d'ascenseur
	Les zones doivent rester les mêmes que R.Config.ascenseur (sv_sunseteasy_residence.lua).
]]

if game.GetMap() ~= "rp_rockford_v2b" then return end

local ZONES = {
	{ mini = Vector(-2914, -3600, 30), maxi = Vector(-2846, -3570, 150), texte = "[E] Ascenseur : monter à la Résidence Sunset",
		panneau = { pos = Vector(-2880, -3583.4, 146), ang = Angle(0, 180, 90), titre = "ASCENSEUR", sous = "Résidence Sunset" } },
	{ mini = Vector(-3606, -3654, 754), maxi = Vector(-3462, -3634, 868), texte = "[E] Ascenseur : descendre à la banque",
		panneau = { pos = Vector(-3534, -3642.6, 876), ang = Angle(0, 0, 90), titre = "ASCENSEUR", sous = "Rez-de-chaussée · Banque" } },
}
local DIST = 110 * 110
local DIST_PANNEAU = 900 * 900

surface.CreateFont("SunsetResidenceIndice", { font = "Roboto", size = 26, weight = 700, extended = true })
surface.CreateFont("SunsetResidenceTitre", { font = "Roboto", size = 64, weight = 800, extended = true })
surface.CreateFont("SunsetResidenceSous", { font = "Roboto", size = 34, weight = 500, extended = true })

local OR = Color(226, 186, 104)
local FOND = Color(20, 18, 16, 200)

hook.Add("HUDPaint", "SunsetResidenceAscenseur", function()
	if not GetGlobalBool("SunsetResidence") then return end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return end
	local tr = lp:GetEyeTrace()
	if tr.HitPos:DistToSqr(lp:GetShootPos()) > DIST then return end
	for _, z in ipairs(ZONES) do
		if tr.HitPos:WithinAABox(z.mini, z.maxi) then
			draw.SimpleTextOutlined(z.texte, "SunsetResidenceIndice", ScrW() / 2, ScrH() * 0.58,
				color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
			return
		end
	end
end)

hook.Add("PostDrawTranslucentRenderables", "SunsetResidenceAscenseur", function(depth, skybox)
	if depth or skybox or not GetGlobalBool("SunsetResidence") then return end
	local oeil = EyePos()
	for _, z in ipairs(ZONES) do
		local p = z.panneau
		if oeil:DistToSqr(p.pos) < DIST_PANNEAU then
			cam.Start3D2D(p.pos, p.ang, 0.06)
				draw.RoundedBox(8, -260, -70, 520, 140, FOND)
				draw.SimpleText(p.titre, "SunsetResidenceTitre", 0, -22, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(p.sous, "SunsetResidenceSous", 0, 38, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end)

