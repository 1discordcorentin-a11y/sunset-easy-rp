-- oink.industries
-- lua source: addons/sunseteasy_vip/lua/sunseteasy_vip/sh_vip.lua
--[[
  sunseteasy_vip : le VIP à part du grade SAM (14/12/2026).

  POURQUOI. Avant, le VIP était un grade SAM (vipor, vipdiamond, viplegendary), au même titre que modo ou admin. Un
  joueur n'a qu'un grade SAM : un staff ne pouvait pas prendre le VIP sans perdre son grade de staff.
  Maintenant SAM ne garde que le grade de fonction (user et les grades du staff). Le VIP est rangé à part : table MySQL
  « sunset_vip » (même base que SAM, voir sv_vip.lua), et variable réseau « SunsetVIP » sur le joueur en jeu.

  POUR LES AUTRES ADDONS (serveur et client) :
    SunsetVIP.Grade(ply)          "vipor" | "vipdiamond" | "viplegendary" | nil        (aussi : ply:SunsetVIP())
    SunsetVIP.Niveau(ply)         0 (pas VIP), 1 (Or), 2 (Diamant), 3 (Légendaire)
    SunsetVIP.Est(ply, min)       vrai si VIP. min (facultatif) : un niveau (1 à 3) ou un nom de grade, au moins celui-là
    SunsetVIP.Nom(ply)            "VIP Or", "VIP Diamant", "VIP Légendaire" ou nil
    SunsetVIP.Dans(ply, liste)    pour une liste { grade = true } : vrai si le grade SAM OU le VIP du joueur y est
    SunsetVIP.Valeur(ply, t, plusPetit)
                                  pour un tableau { grade = nombre } : le meilleur des deux valeurs (grade SAM et VIP),
                                  la plus grande, ou la plus petite si plusPetit (une réduction : 0.5 = paie la moitié).
                                  nil si ni l'un ni l'autre n'y est.
    SunsetVIP.MeilleureCle(ply, t, plusPetit)
                                  la clé (grade SAM ou VIP) qui donne cette meilleure valeur ; le grade SAM si aucune
                                  des deux n'est un nombre. Pour un addon qui lit t[grade] puis d'autres tableaux.
    SunsetVIP.Cle(ply, t)         la clé à lire dans un tableau rangé par grade : le VIP s'il y est, sinon le grade SAM
    SunsetVIP.Essai(ply)          vrai si son VIP est l'essai gratuit de la boutique (7 jours, pas encore payé). Le
                                  site annonce que certains avantages n'y sont pas inclus (anti-troll) : c'est à chaque
                                  addon de les refuser avec cette fonction. Repère : la boutique écrit « essai gratuit »
                                  (SunsetVIP.MARQUE_ESSAI) dans la colonne « par » de la table ; le premier vrai paiement
                                  repose le VIP sans ce repère (14/12/2026).
  Un staff VIP a donc les deux : ses droits de staff, et les avantages de son VIP.

  LE GRADE SAM NE COMPTE PLUS COMME VIP (15/12/2026). Avant, un joueur encore en grade SAM « vipor » comptait comme VIP.
  Or FAdmin (DarkRP) garde sa propre liste de grades et la remet à chaque connexion : des VIP finis redevenaient VIP.
  Seule la table compte ; un grade VIP posé dans SAM est changé en VIP à part dans la seconde (voir sv_vip.lua).

  LES DROITS SAM DU VIP (15/12/2026). Un VIP est « user » dans SAM : il reçoit en plus ce que SAM donne à son grade VIP
  (menu SAM, grades vipor / vipdiamond / viplegendary : permission AdvDupe2, limites de props et de caméras) et ses
  métiers bWhitelist. Tout se règle donc encore dans ces deux menus. Voir la fin de ce fichier.
]]

SunsetVIP = SunsetVIP or {}

SunsetVIP.Grades = {
  vipor        = { niveau = 1, nom = "VIP Or",         couleur = Color(255, 225, 35) },
  vipdiamond   = { niveau = 2, nom = "VIP Diamant",    couleur = Color(35, 172, 255) },
  viplegendary = { niveau = 3, nom = "VIP Légendaire", couleur = Color(213, 28, 0) },
}

local Grades = SunsetVIP.Grades

-- Le repère de l'essai gratuit dans la colonne « par » (voir SunsetVIP.Essai)
SunsetVIP.MARQUE_ESSAI = "essai gratuit"

--- Le grade VIP du joueur, ou nil.
function SunsetVIP.Grade(ply)
  if not IsValid(ply) or not ply:IsPlayer() then return nil end
  local g = ply:GetNW2String("SunsetVIP", "")
  return Grades[g] and g or nil
end

function SunsetVIP.Niveau(ply)
  local g = SunsetVIP.Grade(ply)
  return g and Grades[g].niveau or 0
end

function SunsetVIP.Est(ply, min)
  local n = SunsetVIP.Niveau(ply)
  if n == 0 then return false end
  if isstring(min) then min = Grades[min] and Grades[min].niveau or 1 end
  return n >= (tonumber(min) or 1)
end

function SunsetVIP.Nom(ply)
  local g = SunsetVIP.Grade(ply)
  return g and Grades[g].nom or nil
end

function SunsetVIP.Dans(ply, liste)
  if not IsValid(ply) or not istable(liste) then return false end
  if liste[ply:GetUserGroup()] then return true end
  local g = SunsetVIP.Grade(ply)
  return g ~= nil and liste[g] and true or false
end

function SunsetVIP.MeilleureCle(ply, t, plusPetit)
  if not IsValid(ply) then return "user" end
  local ug = ply:GetUserGroup()
  local g = SunsetVIP.Grade(ply)
  if not g or not istable(t) or not isnumber(t[g]) then return ug end
  local a, b = t[ug], t[g]
  if not isnumber(a) then return g end
  if plusPetit then return b < a and g or ug end
  return b > a and g or ug
end

function SunsetVIP.Valeur(ply, t, plusPetit)
  if not IsValid(ply) or not istable(t) then return nil end
  local v = t[SunsetVIP.MeilleureCle(ply, t, plusPetit)]
  return isnumber(v) and v or nil
end

function SunsetVIP.Cle(ply, t)
  if not IsValid(ply) then return "user" end
  local g = SunsetVIP.Grade(ply)
  if g and istable(t) and t[g] ~= nil then return g end
  return ply:GetUserGroup()
end

function SunsetVIP.Essai(ply)
  return SunsetVIP.Grade(ply) ~= nil and ply:GetNW2Bool("SunsetVIPEssai", false)
end

local PLAYER = FindMetaTable("Player")
function PLAYER:SunsetVIP() return SunsetVIP.Grade(self) end

-- ------------------------------------------------------------------------------------ Les droits SAM et bWhitelist du VIP

-- Pas inclus dans l'essai gratuit (annoncé sur le site de la boutique)
SunsetVIP.PermissionsHorsEssai = { advdupe2 = true }

--- Ce que SAM donne au grade VIP du joueur. quoi : "permissions" ou "limits". On ne lit que les grades VIP, jamais
--- « user » dont ils héritent : un staff VIP ne récupère pas une permission que son grade de staff lui refuse.
function SunsetVIP.ReglageSAM(ply, quoi, cle)
  local g = SunsetVIP.Grade(ply)
  if not g or not sam or not sam.ranks or not sam.ranks.get_rank then return nil end
  for _ = 1, 4 do
    if not Grades[g] then return nil end
    local rang = sam.ranks.get_rank(g)
    if not rang then return nil end
    local t = rang.data and rang.data[quoi]
    if t and t[cle] ~= nil then return t[cle] end
    g = rang.inherit or ""
  end
  return nil
end

function SunsetVIP.PermissionSAM(ply, perm)
  if SunsetEvent and SunsetEvent.Permission(ply, perm) then return true end   -- accès event (sunseteasy_event)
  if SunsetVIP.ReglageSAM(ply, "permissions", perm) ~= true then return false end
  return not (SunsetVIP.PermissionsHorsEssai[perm] and SunsetVIP.Essai(ply))
end

--- La plus grande des limites (grade SAM, VIP, accès event). Négative : sans limite.
function SunsetVIP.LimiteSAM(ply, limite, genre)
  if not isnumber(limite) or limite < 0 then return limite end
  local v = SunsetVIP.ReglageSAM(ply, "limits", genre)
  if isnumber(v) and (v < 0 or v > limite) then limite = v end
  local e = SunsetEvent and SunsetEvent.Limite(ply, genre)
  if e and limite >= 0 and e > limite then limite = e end
  return limite
end

-- On enveloppe les fonctions de SAM et d'OpenPermissions (bWhitelist, bKeypads). Elles arrivent après nous, et SAM
-- comme le staffmod peuvent les redéfinir : on vérifie toutes les 10 s que notre version est toujours en place.
local function brancher()
  if isfunction(PLAYER.HasPermission) and PLAYER.HasPermission ~= SunsetVIP.fHasPermission then
    local base = PLAYER.HasPermission
    SunsetVIP.fHasPermission = function(self, perm)
      return base(self, perm) or SunsetVIP.PermissionSAM(self, perm)
    end
    PLAYER.HasPermission = SunsetVIP.fHasPermission
  end
  if isfunction(PLAYER.GetLimit) and PLAYER.GetLimit ~= SunsetVIP.fGetLimit then
    local base = PLAYER.GetLimit
    SunsetVIP.fGetLimit = function(self, genre)
      return SunsetVIP.LimiteSAM(self, base(self, genre), genre)
    end
    PLAYER.GetLimit = SunsetVIP.fGetLimit
  end
  local OP = OpenPermissions
  if istable(OP) and isfunction(OP.GetUserGroups) and OP.GetUserGroups ~= SunsetVIP.fGetUserGroups then
    local base = OP.GetUserGroups
    SunsetVIP.fGetUserGroups = function(self, ply, ...)
      local groupes = base(self, ply, ...)
      local g = SunsetVIP.Grade(ply)
      if not g or not istable(groupes) or groupes[g] then return groupes end
      local copie = { [g] = true }
      for k, v in pairs(groupes) do copie[k] = v end
      return copie
    end
    OP.GetUserGroups = SunsetVIP.fGetUserGroups
  end
end
SunsetVIP.Brancher = brancher

timer.Simple(5, brancher)
timer.Create("SunsetVIP.Brancher", 10, 0, brancher)

