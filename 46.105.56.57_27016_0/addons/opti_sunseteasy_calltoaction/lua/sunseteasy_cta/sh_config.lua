-- oink.industries
-- lua source: addons/opti_sunseteasy_calltoaction/lua/sunseteasy_cta/sh_config.lua
--[[
    SunsetEasy Call To Action - Configuration
    Définition des points d'affichage et produits
]]

SCTA.Config = SCTA.Config or {}

-- ============================================
-- PARAMÈTRES GÉNÉRAUX
-- ============================================

SCTA.Config.Settings = {
    ActivationRadius = 80,       -- Zone notification
    InteractionRadius = 400,     -- Zone affichage "[E] Acheter"
    BuyRadius = 100,             -- Zone pour VRAIMENT acheter (appui E)
    RenderDistance = 2000,
    RotationSpeed = 45,
    ModelHeight = 45,
    FloatAmplitude = 5,
    FloatSpeed = 2,
    FlairHeight = 500,
    GroundCircleRadius = 60,
    InteractionSound = "ui/buttonclick.wav",
    
    -- Tailles des textes (polices)
    TitleSize = 60,
    DescriptionSize = 40,
    HintSize = 36,
    
    -- Scale du texte 3D
    TextScale = 0.08,
}

-- ============================================
-- STYLES D'EFFETS (1-10)
-- ============================================

SCTA.Config.Styles = {
    [1] = { name = "Basic", rarity = "Commun" },
    [2] = { name = "Pulse", rarity = "Commun" },
    [3] = { name = "Double", rarity = "Peu Commun" },
    [4] = { name = "Spiral", rarity = "Peu Commun" },
    [5] = { name = "Hexa", rarity = "Rare" },
    [6] = { name = "Flame", rarity = "Rare" },
    [7] = { name = "Portal", rarity = "Epique" },
    [8] = { name = "Electric", rarity = "Epique" },
    [9] = { name = "Rainbow", rarity = "Legendaire" },
    [10] = { name = "Cosmic", rarity = "Legendaire" },
}

-- ============================================
-- COULEURS PAR DÉFAUT
-- ============================================

SCTA.Config.Colors = {
    Primary = Color(0, 200, 255, 255),
    Secondary = Color(255, 255, 255, 255),
    TitleColor = Color(255, 215, 0, 255),
    DescColor = Color(200, 200, 200, 255),
}

-- ============================================
-- PRODUITS À AFFICHER
-- ============================================

SCTA.Config.Products = {

    {
        id = "arx160",
        pos = Vector(-7337.799805, 7564.080566, 4800.031250),
        model = "models/weapons/tfa_ins2/w_arx160.mdl",
        modelScale = 1.5,
        title = "ARX 160 !",
        description = "28 de degats",
        url = "https://sunsetgames.fr/boutique-easyrp/produit/arx-160",
        color = Color(255, 0, 0),
        colorSecondary = Color(118, 118, 118),
        style = 10,
    },

    {
        id = "sniper120",
        pos = Vector(-6931.920410, 7559.335938, 4800.031250),
        model = "models/weapons/w_ins2_warface_amp_dsr1_d_t2.mdl",
        modelScale = 1.5,
        title = "Sniper DSR1 !",
        description = "120 de degats !",
        url = "https://sunsetgames.fr/boutique-easyrp/produit/dsr1-nikke",
        color = Color(255, 0, 0),
        colorSecondary = Color(118, 118, 118),
        style = 6,
    },

}

-- ============================================
-- COMMANDE POSITION
-- ============================================

if SERVER then
    concommand.Add("scta_getpos", function(ply)
        if not IsValid(ply) then return end

        -- Outil de dev (recuperer une position pour la config) : admin only.
        -- Evite le spam console/chat serveur par des joueurs malveillants.
        if not ply:IsAdmin() then
            ply:ChatPrint("[SCTA] Tu dois etre admin.")
            return
        end

        local pos = ply:GetPos()
        local formatted = string.format("Vector(%.2f, %.2f, %.2f)", pos.x, pos.y, pos.z)
        
        ply:ChatPrint("[SCTA] Ta position : " .. formatted)
        print("[SCTA] " .. ply:Nick() .. " : " .. formatted)
    end)
end

