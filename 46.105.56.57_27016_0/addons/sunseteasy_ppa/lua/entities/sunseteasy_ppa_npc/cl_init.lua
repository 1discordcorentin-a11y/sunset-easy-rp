-- oink.industries
-- lua source: addons/sunseteasy_ppa/lua/entities/sunseteasy_ppa_npc/cl_init.lua
include("shared.lua")

-- Cartouche au-dessus de la tete : meme DA que les PNJ Zone GF / Marketplace /
-- Famille / Menu personnage (bleu nuit arrondi, titre orange, sous-titre blanc)
surface.CreateFont("SunsetPPA_NPC_Title", { font = "Tahoma", size = 42, weight = 900, extended = true, antialias = true })
surface.CreateFont("SunsetPPA_NPC_Sub",   { font = "Tahoma", size = 24, weight = 600, extended = true, antialias = true })

local cNavy = Color(21, 26, 51, 235)
local cOr   = Color(255, 177, 85)
local cTxt  = Color(238, 240, 255, 235)

local sTitre = "PERMIS DE PORT D'ARME"
local sSous = "Passe ton examen au stand de tir"
local iLargeur

function ENT:Draw()
    if not self.bSansIK then
        self:SetIK(false) -- jambes droites : pas d'adaptation des pieds au sol
        self.bSansIK = true
    end
    self:DrawModel()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if ply:EyePos():DistToSqr(self:GetPos()) > (700 * 700) then return end

    -- largeur du cartouche : 450 comme les autres, elargi si le titre est plus long
    if not iLargeur then
        surface.SetFont("SunsetPPA_NPC_Title")
        local iT = surface.GetTextSize(sTitre)
        surface.SetFont("SunsetPPA_NPC_Sub")
        local iS = surface.GetTextSize(sSous)
        iLargeur = math.max(450, math.max(iT, iS) + 64)
    end

    local vecPos = self:GetPos() + self:GetUp() * (SunsetPNJObjets and SunsetPNJObjets.Hauteur(self, 82) or 82)
    local angPos = Angle(0, ply:EyeAngles().y - 90, 90)

    cam.Start3D2D(vecPos, angPos, 0.1)
        local w, h = iLargeur, 124
        draw.RoundedBox(18, -w / 2, -h / 2, w, h, cNavy)
        draw.SimpleText(sTitre, "SunsetPPA_NPC_Title", 0, -h / 2 + 40, cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sSous, "SunsetPPA_NPC_Sub", 0, -h / 2 + 86, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

