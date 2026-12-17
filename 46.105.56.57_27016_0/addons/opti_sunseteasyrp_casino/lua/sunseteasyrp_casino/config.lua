-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/sunseteasyrp_casino/config.lua
--[[
    SunsetEasyRP Casino - Crash Game & Roulette & Plinko
    Configuration File
    
    Modifiez ces valeurs selon vos besoins
]]--

SunsetCasino = SunsetCasino or {}
SunsetCasino.Config = {}

-- ============================================
-- PARAMETRES GENERAUX
-- ============================================

-- Nom du casino affiché sur le panneau
SunsetCasino.Config.CasinoName = "SUNSET CASINO"

-- Langue (fr/en)
SunsetCasino.Config.Language = "fr"

-- ============================================
-- PARAMETRES DE MISE
-- ============================================

-- Mise minimum autorisée
SunsetCasino.Config.MinBet = 100

-- Mise maximum autorisée
SunsetCasino.Config.MaxBet = 25000

-- Boutons de mise rapide pour le Crash (valeurs à ajouter)
SunsetCasino.Config.QuickBets = {
    100,       -- +100$
    1000,      -- +1,000$
    10000,     -- +10,000$
}

-- Jetons disponibles pour la Roulette
SunsetCasino.Config.RouletteChips = {
    100,       -- 100$
    1000,      -- 1,000$
    10000,     -- 10,000$
}

-- ============================================
-- PARAMETRES DU CRASH GAME
-- ============================================

-- Temps d'attente après la première mise (en secondes)
SunsetCasino.Config.WaitTime = 15

-- Vitesse d'augmentation du multiplicateur
SunsetCasino.Config.MultiplierSpeed = 0.08

-- Probabilités du Crash (doit totaliser 100%)
-- Format: {pourcentage_cumule, multiplicateur_min, multiplicateur_max}
-- ATTENTION: Les pourcentages sont CUMULATIFS
-- Exemple: 0.45 = 45% de chance, 0.70 = les 25% suivants (70-45=25), etc.
--
-- PLUS LE PREMIER CHIFFRE EST HAUT = PLUS CA CRASH TOT = PLUS C'EST DUR
--
SunsetCasino.Config.CrashOdds = {
    {0.45, 1.00, 1.20},   -- 45% de chance: crash entre 1.00x et 1.20x (crash instantané - PERTE)
    {0.70, 1.20, 1.50},   -- 25% de chance: crash entre 1.20x et 1.50x (crash très bas)
    {0.85, 1.50, 1.80},   -- 15% de chance: crash entre 1.50x et 1.80x (crash bas)
    {0.93, 1.80, 2.50},   -- 8% de chance: crash entre 1.80x et 2.50x (crash moyen)
    {0.97, 2.50, 4.00},   -- 4% de chance: crash entre 2.50x et 4.00x (crash élevé)
    {0.99, 4.00, 8.00},   -- 2% de chance: crash entre 4.00x et 8.00x (crash très élevé)
    {1.00, 8.00, 25.00},  -- 1% de chance: crash entre 8.00x et 25.00x (jackpot rare)
}

-- ============================================
-- PARAMETRES DE LA ROULETTE
-- ============================================

-- Temps pour placer les paris (en secondes)
SunsetCasino.Config.RouletteBetTime = 20

-- Durée du spin de la roue (en secondes)
SunsetCasino.Config.RouletteSpinTime = 5

-- ============================================
-- PARAMETRES DU PLINKO
-- ============================================

-- Physique de la boule (ajustez ces valeurs pour modifier le comportement)
SunsetCasino.Config.Plinko = {
    -- Gravité (plus haut = tombe plus vite)
    Gravity = 1200,
    
    -- Amortissement des rebonds (0.0 à 1.0, plus bas = moins de rebond)
    BounceDamping = 0.45,
    
    -- Force d'attraction vers le centre (0 = désactivé, plus haut = plus attiré vers le centre)
    -- Valeur recommandée: 3 à 10 pour un jeu équilibré
    CenterPull = 1,
    
    -- Friction horizontale (0.99 = peu de friction, 0.95 = beaucoup)
    HorizontalFriction = 0.985,
    
    -- Vitesse maximum de la boule
    MaxSpeed = 600,
    
    -- Randomisation lors des rebonds (plus haut = plus de hasard)
    BounceRandomness = 20,
    
    -- Vitesse initiale horizontale max
    InitialSpeedX = 20,
    
    -- Nombre maximum de boules simultanées par joueur
    MaxBallsPerPlayer = 30,
}

-- Multiplicateurs du Plinko (17 cases, de gauche à droite)
-- Les bords ont les plus gros multiplicateurs, le centre les plus petits
SunsetCasino.Config.PlinkoMultipliers = {
    22,    -- Case 1 (extrême gauche)
    10,    -- Case 2
    5,     -- Case 3
    3,     -- Case 4
    2,     -- Case 5
    1.5,   -- Case 6
    1,     -- Case 7
    0.5,   -- Case 8
    0.3,   -- Case 9 (centre)
    0.5,   -- Case 10
    1,     -- Case 11
    1.5,   -- Case 12
    2,     -- Case 13
    3,     -- Case 14
    5,     -- Case 15
    10,    -- Case 16
    22,    -- Case 17 (extrême droite)
}

-- ============================================
-- PARAMETRES VISUELS
-- ============================================

-- Couleurs du panneau (RGBA)
SunsetCasino.Config.Colors = {
    Background = Color(18, 25, 45, 250),        -- Fond principal (bleu très foncé)
    Panel = Color(28, 38, 58, 255),             -- Panneaux secondaires
    PanelLight = Color(45, 55, 80, 255),        -- Panneaux plus clairs
    Accent = Color(120, 200, 140, 255),         -- Couleur accent (vert pastel)
    AccentHover = Color(100, 180, 120, 255),    -- Couleur accent hover
    Danger = Color(200, 80, 80, 255),           -- Rouge (crash) - moins flashy
    Warning = Color(200, 160, 60, 255),         -- Jaune/Orange - moins flashy
    Text = Color(255, 255, 255, 255),           -- Texte principal
    TextSecondary = Color(140, 155, 175, 255),  -- Texte secondaire
    TextDark = Color(25, 30, 40, 255),          -- Texte foncé
    Graph = Color(240, 200, 60, 255),           -- Ligne du graphique (jaune)
    GraphBg = Color(22, 32, 52, 255),           -- Fond du graphique
    ButtonGray = Color(70, 80, 95, 255),        -- Bouton gris
    ButtonGrayHover = Color(90, 100, 115, 255), -- Bouton gris hover
    ButtonMax = Color(180, 140, 60, 255),       -- Bouton Max (or)
    ButtonMaxHover = Color(200, 160, 80, 255),  -- Bouton Max hover
}

-- Taille du panneau 3D2D
SunsetCasino.Config.PanelWidth = 1050
SunsetCasino.Config.PanelHeight = 675

-- Distance maximale d'interaction
SunsetCasino.Config.MaxInteractDistance = 300

-- ============================================
-- PARAMETRES SONORES
-- ============================================

-- Activer les sons
SunsetCasino.Config.EnableSounds = true

-- Distance du son de crash (plus bas = moins loin)
SunsetCasino.Config.CrashSoundDistance = 50

-- Sons (chemins GMod)
SunsetCasino.Config.Sounds = {
    Bet = "buttons/button14.wav",
    Win = "buttons/button15.wav",
    Lose = "buttons/button10.wav",
    Crash = "ambient/explosions/explode_4.wav",
    Tick = "buttons/lightswitch2.wav",
    Start = "buttons/button9.wav",
}

-- ============================================
-- PARAMETRES LEADERBOARD & HISTORIQUE
-- ============================================

-- Nombre de joueurs affichés dans le leaderboard (Crash)
SunsetCasino.Config.LeaderboardSize = 10

-- Nombre de crashs affichés dans l'historique (bulles en haut)
SunsetCasino.Config.HistorySize = 5

-- Nombre de résultats affichés dans l'historique (Roulette)
SunsetCasino.Config.RouletteHistorySize = 10

-- ============================================
-- PARAMETRES ADMIN
-- ============================================

-- Groupes autorisés à spawner l'entité (usergroups)
SunsetCasino.Config.AllowedGroups = {
    "superadmin",
    "admin",
    "moderator",
}

-- Autoriser tout le monde à spawner (override AllowedGroups)
SunsetCasino.Config.AllowEveryone = false

-- ============================================
-- TEXTES (Traductions)
-- ============================================

SunsetCasino.Config.Texts = {
    ["fr"] = {
        Title = "CRASH GAME",
        Bet = "MISE",
        CashOut = "RETIRER",
        Waiting = "EN ATTENTE...",
        Playing = "EN COURS",
        Crashed = "CRASHED!",
        NextRound = "Prochain round dans",
        YourBet = "Votre mise",
        Multiplier = "Multiplicateur",
        History = "Historique",
        Winners = "Gagnants",
        NoBet = "Pas de mise",
        InsufficientFunds = "Fonds insuffisants!",
        BetPlaced = "Mise placee!",
        YouWon = "Vous avez gagne",
        YouLost = "Vous avez perdu",
        CashedOut = "Retire a",
        Players = "Joueurs",
        Clear = "EFFACER LA MISE",
        MaxBet = "MAX",
        -- Roulette
        Roulette = "ROULETTE",
        PlaceYourBets = "Placez vos paris!",
        BetsClosed = "Les paris sont fermes!",
        Spinning = "La roue tourne...",
        Result = "Resultat",
    },
    ["en"] = {
        Title = "CRASH GAME",
        Bet = "BET",
        CashOut = "CASH OUT",
        Waiting = "WAITING...",
        Playing = "PLAYING",
        Crashed = "CRASHED!",
        NextRound = "Next round in",
        YourBet = "Your bet",
        Multiplier = "Multiplier",
        History = "History",
        Winners = "Winners",
        NoBet = "No bet",
        InsufficientFunds = "Insufficient funds!",
        BetPlaced = "Bet placed!",
        YouWon = "You won",
        YouLost = "You lost",
        CashedOut = "Cashed out at",
        Players = "Players",
        Clear = "CLEAR BET",
        MaxBet = "MAX",
        -- Roulette
        Roulette = "ROULETTE",
        PlaceYourBets = "Place your bets!",
        BetsClosed = "Bets are closed!",
        Spinning = "Wheel is spinning...",
        Result = "Result",
    }
}

-- Fonction helper pour obtenir un texte traduit
function SunsetCasino.GetText(key)
    local lang = SunsetCasino.Config.Language
    if SunsetCasino.Config.Texts[lang] and SunsetCasino.Config.Texts[lang][key] then
        return SunsetCasino.Config.Texts[lang][key]
    end
    return SunsetCasino.Config.Texts["en"][key] or key
end

-- ============================================
-- ANTI-SPAM RESEAU (anti-flood des net messages)
-- ============================================
-- Retourne false si le joueur déclenche cette action trop vite.
-- Protège le serveur contre le flood des net.Receive (DoS / abus).
function SunsetCasino.CanAct(ply, key, interval)
    if not IsValid(ply) then return false end
    interval = interval or 0.25

    ply.SunsetNextAct = ply.SunsetNextAct or {}
    local now = CurTime()

    if (ply.SunsetNextAct[key] or 0) > now then
        return false
    end

    ply.SunsetNextAct[key] = now + interval
    return true
end

