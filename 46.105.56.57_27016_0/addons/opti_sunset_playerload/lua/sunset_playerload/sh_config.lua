-- oink.industries
-- lua source: addons/opti_sunset_playerload/lua/sunset_playerload/sh_config.lua
--[[
    Sunset PlayerLoad - Configuration
    Version optimisée et standalone
]]

SPL = SPL or {}
SPL.Config = SPL.Config or {}

-- ============================================
-- INFORMATIONS SERVEUR
-- ============================================

-- Nom du serveur
SPL.Config.ServerName = "EASY RP"

-- Texte de bienvenue (au dessus du nom)
SPL.Config.WelcomeText = "Bienvenue sur"

-- Logo du serveur (URL Imgur). Si l'image ne charge pas, le nom du serveur
-- est affiché à la place (texte dégradé).
SPL.Config.LogoURL = "https://i.imgur.com/iSbIve0.png"

-- ============================================
-- BOUTONS DU MENU
-- ============================================

-- L'apparence (couleurs, icônes, tailles) est gérée par le template DHTML
-- dans cl_interfaces.lua. Ici on ne configure que le contenu et les actions.
-- sType sert de classe CSS pour la teinte au survol: "Discord", "Boutique"
-- ou "Default" (neutre).

SPL.Config.Buttons = {
    {
        sName = "Rejoindre la ville",
        sType = "Join",
        bIsJoinButton = true, -- Bouton principal (lance le chargement)
    },
    {
        sName = "Discord",
        sType = "Discord",
        fcFunction = function()
            gui.OpenURL("https://discord.gg/mPabjxarMP")
        end
    },
    {
        sName = "Workshop",
        sType = "Default",
        fcFunction = function()
            gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=3350286359")
        end
    },
    {
        sName = "Boutique",
        sType = "Boutique",
        fcFunction = function()
            gui.OpenURL("https://sunsetgames.fr/boutique-easyrp/")
        end
    },
}

-- ============================================
-- SONS
-- ============================================

SPL.Config.Sounds = {
    ButtonClick = "UI/buttonclick.wav",
    ButtonHover = "UI/buttonrollover.wav",
    LoadingComplete = "buttons/button14.wav",
}

-- ============================================
-- TEXTE D'AVERTISSEMENT
-- ============================================

SPL.Config.EnableWarningText = true
SPL.Config.WarningText = "Vous pourriez rencontrer des légers lags pendant le chargement..."

-- ============================================
-- AVERTISSEMENT JEU LANCÉ EN 32 BITS
-- ============================================

-- Affiche un pop-up par dessus le menu d'accueil si le joueur a lancé GMod
-- dans la branche 32 bits (jit.arch ~= "x64"), pour lui expliquer comment
-- passer en 64 bits via Steam. Le joueur peut quand même rejoindre ensuite.
SPL.Config.Enable32BitWarning = true

SPL.Config.Warning32BitTitle = "Votre jeu est lancé en 32 bits"
SPL.Config.Warning32BitText = "La version 32 bits de Garry's Mod est limitée en mémoire : sur notre serveur, elle provoque des freezes, des textures manquantes et des crashs. Passez en 64 bits, c'est gratuit et ça prend 10 secondes."

-- Étapes affichées à droite de l'illustration (3 maximum recommandé)
SPL.Config.Warning32BitSteps = {
    "Quittez le jeu, puis lancez Garry's Mod depuis Steam",
    "Dans la fenêtre qui s'ouvre, choisissez \"Play Garry's Mod (64-bit)\"",
    "Cochez \"Toujours utiliser cette option\" puis cliquez sur \"Jouer\"",
}

SPL.Config.Warning32BitNote = "Si la fenêtre ne s'affiche pas : clic droit sur Garry's Mod > Propriétés > engrenage > Options de lancement."
SPL.Config.Warning32BitButton = "J'ai compris"

-- Délai (en secondes) avant que le bouton de fermeture devienne cliquable.
-- 0 = fermable tout de suite.
SPL.Config.Warning32BitDelay = 4

-- ============================================
-- MISE EN AFK AUTOMATIQUE
-- ============================================

-- Si le joueur reste sur le menu principal sans rejoindre, il est automatiquement
-- chargé (modèles + données) puis envoyé en Zone AFK (addon opti_sunset_afk_v2)
-- une fois ce délai écoulé.
SPL.Config.EnableAutoAFK = true

-- Délai avant la mise en AFK automatique, en secondes. 300 = 5 minutes.
SPL.Config.AutoAFKDelay = 300

-- Texte affiché sous les boutons. Le %s est remplacé par le temps restant (MM:SS).
SPL.Config.AutoAFKText = "Vous serez automatiquement envoyé en Zone AFK dans : %s"

-- ============================================
-- POSITION HORS MAP (Pendant le menu)
-- ============================================

SPL.Config.SpawnPosition = Vector(-6772.798828, 6432.914062, 9016.384766)
SPL.Config.SpawnAngle = Angle(28.267996, 89.552155, 0)

-- ============================================
-- CHARGEMENT
-- ============================================

-- Temps entre chaque modèle à charger (en secondes)
SPL.Config.TimePerModel = 0.03 -- Plus rapide = plus de lag potentiel

-- Temps entre chaque donnée à charger
SPL.Config.TimePerData = 0.05

-- ============================================
-- MODÈLES À PRÉCHARGER
-- ============================================

SPL.Config.ModelsToLoad = {
    -- DarkRP Jobs
    [1] = function()
        if not DarkRP or not RPExtraTeams then return {} end
        
        local tModels = {}
        for _, job in ipairs(RPExtraTeams) do
            if istable(job.model) then
                for _, model in ipairs(job.model) do
                    tModels[model] = true
                end
            elseif isstring(job.model) then
                tModels[job.model] = true
            end
        end
        return tModels
    end,
    
    -- SCC Characters
    [2] = function()
        if not SCC or not SCC.Config or not SCC.Config.ModelsAvailable then return {} end
        
        local tModels = {}
        for _, model in ipairs(SCC.Config.ModelsAvailable) do
            tModels[model] = true
        end
        return tModels
    end,
}

-- ============================================
-- ACTION APRÈS CHARGEMENT
-- ============================================

SPL.Config.OnLoadingComplete = function(pPlayer)
    if not IsValid(pPlayer) then return end
    
    -- Vérifier si le joueur est enregistré dans SCC
    if SCC and SCC.IsValidPlayer then
        local bRegistered = SCC:IsValidPlayer(pPlayer)
        if not bRegistered and Sunset and Sunset.SQL then
            Sunset.SQL:Query("INSERT INTO scc_chars (id64, chars) VALUES(?, ?)", pPlayer:SteamID64(), util.TableToJSON({}))
        end
    end
    
    -- IMPORTANT: Utiliser SetLocalNWVar pour que SCC reconnaisse que le menu est ouvert
    -- C'est cette variable que SCC vérifie pour autoriser les actions
    pPlayer:SetLocalNWVar("SCC:HasMenuOpen", true)
    
    -- Ouvrir le menu SCC
    if SCC and SCC.GetCharactersPlayer then
        net.Start("SCC:OpenMenu", true)
            net.WriteUInt(1, 8)
            net.WriteTable(SCC:GetCharactersPlayer(pPlayer) or {})
        net.Send(pPlayer)
    end
end

-- ============================================
-- HOOKS À DÉSACTIVER PENDANT LE CHARGEMENT
-- ============================================

SPL.Config.HooksToDisable = {
    "HUDPaint",
    "PreDrawHalos",
    "PostDrawEffects",
    "RenderScreenspaceEffects",
}

-- ============================================
-- OPTIMISATIONS
-- ============================================

SPL.Config.DisableRenderingOptimizations = true -- Désactive certains rendus pendant le menu

