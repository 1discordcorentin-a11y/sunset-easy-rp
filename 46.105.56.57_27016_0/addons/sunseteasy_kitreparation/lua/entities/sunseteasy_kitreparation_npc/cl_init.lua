-- oink.industries
-- lua source: addons/sunseteasy_kitreparation/lua/entities/sunseteasy_kitreparation_npc/cl_init.lua
include("shared.lua")

-- Cartouche au-dessus de la tete : meme DA que les PNJ PPA / Zone GF / Marketplace
-- (bleu nuit arrondi, titre orange, sous-titre blanc)
surface.CreateFont("SunsetKitRepa_NPC_Title", { font = "Tahoma", size = 42, weight = 900, extended = true, antialias = true })
surface.CreateFont("SunsetKitRepa_NPC_Sub",   { font = "Tahoma", size = 24, weight = 600, extended = true, antialias = true })

local cNavy = Color(21, 26, 51, 235)
local cOr   = Color(255, 177, 85)
local cTxt  = Color(238, 240, 255, 235)

local sTitre = "KIT DE RÉPARATION"
local sSous = "Réparez votre véhicule vous-même"
local iLargeur

local function calculerLargeur()
    surface.SetFont("SunsetKitRepa_NPC_Title")
    local iT = surface.GetTextSize(sTitre)
    surface.SetFont("SunsetKitRepa_NPC_Sub")
    local iS = surface.GetTextSize(sSous)
    iLargeur = math.max(450, math.max(iT, iS) + 64)
end

-- SUNSET PERF 29/10/2026 : capture du 28/10 : Draw du PNJ a 0,26 ms par appel en moyenne,
-- mais c'est un seul pic de 25,6 ms (sinon ~0,013 ms) : la premiere fois que le cartouche
-- s'affiche, le moteur prepare les deux polices Tahoma (42 gras, 24) et leurs lettres. On le
-- fait a la premiere image du HUD apres l'arrivee, en ecrivant hors de l'ecran (rien de
-- visible), au lieu de le faire en jeu quand on arrive au garage.
hook.Add("HUDPaint", "SunsetKitRepa_PrechauffePolices", function()
    hook.Remove("HUDPaint", "SunsetKitRepa_PrechauffePolices")
    if not iLargeur then calculerLargeur() end
    draw.SimpleText(sTitre, "SunsetKitRepa_NPC_Title", -10000, -10000, cOr)
    draw.SimpleText(sSous, "SunsetKitRepa_NPC_Sub", -10000, -10000, cTxt)
end)

function ENT:Draw()
    if not self.bSansIK then
        self:SetIK(false) -- jambes droites : pas d'adaptation des pieds au sol
        self.bSansIK = true
    end
    self:DrawModel()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if ply:EyePos():DistToSqr(self:GetPos()) > (700 * 700) then return end

    if not iLargeur then calculerLargeur() end

    local vecPos = self:GetPos() + self:GetUp() * (SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 82) or 82)
    local angPos = Angle(0, ply:EyeAngles().y - 90, 90)

    cam.Start3D2D(vecPos, angPos, 0.1)
        local w, h = iLargeur, 124
        draw.RoundedBox(18, -w / 2, -h / 2, w, h, cNavy)
        draw.SimpleText(sTitre, "SunsetKitRepa_NPC_Title", 0, -h / 2 + 40, cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sSous, "SunsetKitRepa_NPC_Sub", 0, -h / 2 + 86, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

