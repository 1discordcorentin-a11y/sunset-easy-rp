-- oink.industries
-- lua source: addons/sunseteasy_profiler/lua/sunseteasy_profiler/sh_config.lua
--[[
    SunsetEasyRP - Profiler serveur
    Config partagee
]]--

SProf = SProf or {}

SProf.Config = {
    -- Qui a acces au profiler (usergroups SAM). Superadmin = owner uniquement.
    AllowedGroups = {
        ["superadmin"] = true,
    },

    -- Commandes chat qui ouvrent le panel (verifiees cote serveur)
    ChatCommands = {
        ["!profiler"] = true,
        ["!perf"]     = true,
    },

    -- Commande console client qui demande l'ouverture du panel
    OpenCommand = "sunset_profiler",

    -- Durees de capture proposees dans le panel (secondes). Les longues captures
    -- attrapent les evenements rares (connexions, deconnexions, actions staff).
    Durations = { 15, 60, 300, 600 },

    -- Duree par defaut (console serveur sans argument)
    DefaultDuration = 15,

    -- Duree maximale d'une capture (secondes), serveur et client
    MaxDuration = 600,

    -- Journal des gels : un tick serveur plus long que SeuilTickLent x le
    -- budget du tick (1,5 x 45,5 ms = 68 ms a 22 tick) est note avec les appels
    -- Lua de plus de GrosAppelMs qui ont tourne pendant ce tick.
    SeuilTickLent     = 1.5,
    SeuilImageLenteMs = 50,    -- client : une image plus longue = gel
    GrosAppelMs       = 1,
    MaxGels           = 120,   -- gels gardes dans le rapport (les pires)

    -- Memoire Lua allouee par chaque hook / timer / entite : traque ce qui
    -- fait tourner le ramasse-miettes. Ajoute ~0,1 µs par appel mesure.
    MesureAllocations = true,

    -- Serveur : Vector / Angle crees par chaque fonction (GetPos, traces,
    -- calculs de vecteurs...). Ce sont eux qui allongent la phase atomique du
    -- ramasse-miettes, le gel incompressible du GC. Ajoute ~0,03 µs par
    -- creation pendant la capture.
    CompterVectors = true,

    -- Entrees / sorties pendant une capture (sh_io.lua) : requetes SQL,
    -- acces aux fichiers, ecritures de NW vars (serveur). false = rien ;
    -- ou { sql = true, fichiers = true, nwvars = false } pour choisir.
    -- Une capture lancee par SProf.Start(duree, console, true) s'en passe.
    MesureES = true,

    -- Recensement de la memoire Lua (!perfmem, sv_memoire.lua) : temps de
    -- parcours par tick (ms). Plus haut = plus rapide, mais ticks plus lourds.
    RecensementBudgetMs = 3,

    -- Comptage des props physiques reveilles (cout moteur), toutes les N s
    PhysiqueToutesLes = 5,

    -- Mode approfondi (serveur) : pour ces entites, TOUTES leurs fonctions sont
    -- mesurees, pas seulement celles que le moteur appelle. Sert a trouver la
    -- fonction interne lente dans le detail d'un gel. "@tfa" = toute arme TFA,
    -- sinon un debut de nom de classe ("zgo2_"...). { } pour desactiver.
    -- (27/10/2026 : TFA verifie, ses pics de ~100 ms etaient le ramasse-miettes.
    -- Mettre { "@tfa" } pour le remesurer en detail.)
    Approfondir = { },

    -- Hooks jamais mesures : ils lisent la pile d'appels a un niveau fixe et
    -- la couche du profiler les fausserait. gProtect reconnait un collage
    -- AdvDupe2 par debug.getinfo(4) (modules/sv_advdupe2.lua).
    NoWrap = {
        ["PlayerSpawnSENT"] = { ["gP:CanSpawnSENTSLogic"] = true },
        -- 28/10/2026 : appele a CHAQUE lecture de stat TFA (20 a 25 par joueur arme
        -- et par tick) : la mesure gonflait elle-meme les temps de TFA.
        ["TFA_GetStat"] = { ["TFA_IronsightsConVarToggle"] = true },
    },

    -- Garde-fous taille du rapport envoye au client
    MaxAddons          = 60,   -- nombre max d'addons listes
    MaxEntriesPerAddon = 60,   -- nombre max de lignes de detail par addon
    MaxEvents          = 40,   -- nombre max d'evenements dans l'onglet dedie
    MaxNetMessages     = 40,   -- nombre max de messages reseau dans l'onglet Reseau
    MaxEntClasses      = 30,   -- nombre max de classes d'entites recensees
    MaxTop             = 30,   -- listes "pires appels" et "allocations"

    -- En dessous de ce total (secondes cumulees sur la capture), une entree
    -- est consideree comme du bruit et n'est pas envoyee
    MinTotal = 0.0001,
}

