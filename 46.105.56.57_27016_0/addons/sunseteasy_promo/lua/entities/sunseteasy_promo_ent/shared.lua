-- oink.industries
-- lua source: addons/sunseteasy_promo/lua/entities/sunseteasy_promo_ent/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Promo Boutique"
ENT.Author         = "Sunset EasyRP"
ENT.Category       = "Sunset EasyRP"
ENT.Spawnable      = false -- se place uniquement via le tool sunset_promo
ENT.AdminSpawnable = false

-- Etiquette (titre, prix, position) : variables de l'entite elle-meme,
-- envoyees AVEC elle. Les SetNW* d'avant se perdaient sur une entite creee
-- pendant que des joueurs sont connectes (titres absents jusqu'a la
-- reconnexion). Lecture/ecriture : SunsetPromo.GetTitleVars / SetTitleVars.
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "PromoTitle")
    self:NetworkVar("String", 1, "PromoPrice")
    self:NetworkVar("Float", 0, "PromoTitleH")
    self:NetworkVar("Float", 1, "PromoTitleYaw")
    self:NetworkVar("Float", 2, "PromoTitleSize")
    self:NetworkVar("Vector", 0, "PromoTitleOff")
end

SunsetPromo = SunsetPromo or {}

-- Valeurs de l'etiquette d'une entite. Repli sur les anciennes NW pour une
-- entite creee avant le chargement de ce code (lua refresh sans reboot) :
-- le serveur n'a pas ses variables d'entite et ecrit des NW, alors qu'un
-- joueur qui se (re)connecte cree les variables cote client, vides (titres
-- absents de la table de gauche le 10/12/2026).
function SunsetPromo.GetTitleVars(ent)
    if ent.GetPromoTitleSize and (SERVER or ent:GetPromoTitle() ~= "" or ent:GetNWString("PromoTitle", "") == "") then
        return {
            title     = ent:GetPromoTitle(),
            price     = ent:GetPromoPrice(),
            titleh    = ent:GetPromoTitleH(),
            titleoff  = ent:GetPromoTitleOff(),
            titleyaw  = ent:GetPromoTitleYaw(),
            titlesize = ent:GetPromoTitleSize(),
        }
    end
    return {
        title     = ent:GetNWString("PromoTitle", ""),
        price     = ent:GetNWString("PromoPrice", ""),
        titleh    = ent:GetNWFloat("PromoTitleH", 0),
        titleoff  = ent:GetNWVector("PromoTitleOff", vector_origin),
        titleyaw  = ent:GetNWFloat("PromoTitleYaw", ent:GetAngles().y),
        titlesize = ent:GetNWFloat("PromoTitleSize", 100),
    }
end

