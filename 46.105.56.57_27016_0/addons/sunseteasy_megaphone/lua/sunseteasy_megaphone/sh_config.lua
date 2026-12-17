-- oink.industries
-- lua source: addons/sunseteasy_megaphone/lua/sunseteasy_megaphone/sh_config.lua
--[[
    SunsetEasyRP - Megaphone
    Configuration partagee (client + serveur)

    Le megaphone est un SWEP (weapon_sunseteasy_megaphone). Clic gauche : on / off.
    Allume et en main, la voix du porteur :
      - porte jusqu'a Config.Range (au lieu de voiceDistance de DarkRP, 550) ;
      - traverse les murs, mais arrive etouffee (volume reduit) derriere un mur ;
      - reste spatialisee (3D) de pres, puis passe en 2D avec une baisse de volume
        progressive jusqu'au bout de la portee (le moteur ne sait pas regler la
        distance d'attenuation de la voix 3D).
    Le porteur voit au sol un anneau qui marque jusqu'ou on l'entend.

    Distances en unites Source (1 unite ~ 2,5 cm : 400 ~ 10 m).
]]--

SunsetMegaphone = SunsetMegaphone or {}
SunsetMegaphone.Config = SunsetMegaphone.Config or {}

local C = SunsetMegaphone.Config

-- Logs en console (activation, nombre d'auditeurs). Laisser a false en production.
C.Debug = false

C.WeaponClass = "weapon_sunseteasy_megaphone"

-- Portee de la voix avec le megaphone allume (DarkRP : voiceDistance = 550).
-- 825 ~ 21 m.
C.Range = 825

-- En dessous de cette distance (et si le porteur est dans le champ du moteur de
-- l'auditeur), la voix reste en 3D (on entend d'ou elle vient). Au-dela : 2D.
C.Range3D = 600

-- Volume de la voix en 2D : C.FarVolumeStart juste apres Range3D, puis baisse
-- lineaire jusqu'a C.FarVolumeEnd au bout de la portee (0 a 1).
C.FarVolumeStart = 0.8
C.FarVolumeEnd = 0.3

-- Voix entendue a travers un mur : volume multiplie par cette valeur (0 a 1).
C.MuffleVolume = 0.45

-- Frequence de recalcul des auditeurs (secondes). DarkRP recalcule toutes les 0,3 s.
C.UpdateInterval = 0.25

-- Sons (generes pour l'addon, envoyes aux joueurs par sv_resources.lua)
C.Sounds = {
    On    = "sunseteasy_megaphone/megaphone_on.wav",     -- allumage (clic gauche)
    Off   = "sunseteasy_megaphone/megaphone_off.wav",    -- extinction
    Key   = "sunseteasy_megaphone/megaphone_key.wav",    -- debut de parole (petit larsen)
    Unkey = "sunseteasy_megaphone/megaphone_unkey.wav",  -- fin de parole
    Hiss  = "sunseteasy_megaphone/megaphone_hiss.wav",   -- souffle du haut-parleur (boucle)
}
C.KeyVolume = 0.55
-- Souffle continu du haut-parleur pendant que le porteur parle (0 = desactive).
C.HissVolume = 0.16
-- Effet DSP applique aux sons du megaphone entendus a travers un mur
-- (31 = "Lowpass 2", son etouffe). 0 = aucun.
C.MuffleDSP = 31

-- Anneau au sol (vu par le porteur, megaphone allume en main)
C.ShowRing = true
C.RingColor = Color(255, 80, 60)
C.RingSegments = 72
-- Largeur de la ligne (unites) : ligne pleine, halo lumineux 2,5 fois plus large.
C.RingWidth = 16
-- Voir aussi l'anneau des AUTRES megaphones allumes pendant qu'ils parlent.
C.RingOthers = false

-- Tenue du megaphone vue par les autres (holdtypes HL2) : au repos / en parlant.
C.HoldTypeIdle = "normal"
C.HoldTypeTalk = "pistol"

-- Premiere personne : decalage du modele de vue (repere de l'oeil :
-- Vector(avant, gauche, haut), Angle(tangage, lacet, roulis)). Au repos, le
-- megaphone est tenu sur le cote ; quand on parle, le micro vient a la bouche.
-- Reglable en jeu : sunset_megaphone_vm idle|talk x y z p y r
C.VMIdlePos = Vector(-3.111, -6.995, 1.091)
C.VMIdleAng = Angle(0, 12, -4)
C.VMTalkPos = Vector(-17.797, 5.896, -4.661)
C.VMTalkAng = Angle(-3.32, -10.26, 0.29)
-- Vitesse du mouvement vers la bouche (1 = une seconde, 6 = ~0,17 s).
C.VMTalkSpeed = 6

-- Envoyer modeles, textures et sons aux joueurs (resource.AddSingleFile).
-- Mettre a false une fois le contenu ajoute a la collection workshop.
C.SendResources = true

for _, sSound in pairs(C.Sounds) do util.PrecacheSound(sSound) end
util.PrecacheModel("models/sunseteasy_megaphone/c_megaphone.mdl")
util.PrecacheModel("models/sunseteasy_megaphone/w_megaphone.mdl")

