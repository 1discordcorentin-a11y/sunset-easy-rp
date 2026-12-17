-- oink.industries
-- lua source: addons/sunseteasy_boutique/lua/autorun/client/sunseteasy_boutique_annonce.lua
--[[
  Sunset EasyRP - Boutique : la notification d'un achat, en haut à droite de l'écran.

      Pseudo
      a acheté dans la boutique
      • VIP Or
      • ARX 160
      Merci pour son soutien au serveur !

  C'est le seul fichier de l'addon envoyé aux joueurs. Il ne fait qu'AFFICHER ce que le serveur annonce :
  il n'envoie rien au serveur. Les réglages (durée, hauteur, son, textes) viennent du serveur avec chaque annonce
  (config.lua, bloc « annonce »).
]]

if not CLIENT then return end

surface.CreateFont("SunsetBoutique.Nom", { font = "Roboto", size = 21, weight = 800, extended = true })
surface.CreateFont("SunsetBoutique.Texte", { font = "Roboto", size = 18, weight = 500, extended = true })
surface.CreateFont("SunsetBoutique.Produit", { font = "Roboto", size = 18, weight = 700, extended = true })
surface.CreateFont("SunsetBoutique.Petit", { font = "Roboto", size = 15, weight = 500, extended = true })

local FOND = Color(22, 13, 39, 245)
local BORD = Color(255, 201, 60, 90)
local OR = Color(255, 201, 60)
local BLANC = Color(255, 255, 255)
local GRIS = Color(190, 178, 214)

local MARGE = 18          -- l'écart avec le bord droit de l'écran
local AVATAR = 56
local GAUCHE = 14 + AVATAR + 14
local PUCE = 14           -- la place de la puce devant un produit
local LIGNE = 22          -- la hauteur d'une ligne de produit
local Y_LISTE = 58        -- où commence la liste des produits

local file_attente = {}
local enCours = false

local function largeurDe(texte, police)
  surface.SetFont(police)
  return (surface.GetTextSize(texte))
end

-- Coupe un texte trop long pour la largeur donnée
local function couper(texte, police, largeur)
  surface.SetFont(police)
  if surface.GetTextSize(texte) <= largeur then return texte end
  while #texte > 1 and surface.GetTextSize(texte .. "…") > largeur do
    -- on retire un caractère entier : un accent tient sur plusieurs octets, on recule jusqu'à son premier octet
    local i = #texte
    while i > 1 and bit.band(string.byte(texte, i), 0xC0) == 0x80 do i = i - 1 end
    texte = string.sub(texte, 1, i - 1)
  end
  return texte .. "…"
end

local suivant

local function montrer(a)
  enCours = true

  -- La largeur : celle de la ligne la plus longue, entre 300 pixels et ce que l'écran permet
  local besoin = math.max(largeurDe(a.pseudo, "SunsetBoutique.Nom"), largeurDe(a.texte, "SunsetBoutique.Texte"), largeurDe(a.merci, "SunsetBoutique.Petit"))
  for _, nom in ipairs(a.produits) do besoin = math.max(besoin, PUCE + largeurDe(nom, "SunsetBoutique.Produit")) end
  if a.encore ~= "" then besoin = math.max(besoin, PUCE + largeurDe(a.encore, "SunsetBoutique.Petit")) end
  local l = math.Clamp(GAUCHE + besoin + 18, 300, math.min(520, ScrW() - 2 * MARGE))
  local place = l - GAUCHE - 18

  local pseudo = couper(a.pseudo, "SunsetBoutique.Nom", place)
  local texte = couper(a.texte, "SunsetBoutique.Texte", place)
  local merci = couper(a.merci, "SunsetBoutique.Petit", place)
  local encore = couper(a.encore, "SunsetBoutique.Petit", place - PUCE)
  local produits = {}
  for i, nom in ipairs(a.produits) do produits[i] = couper(nom, "SunsetBoutique.Produit", place - PUCE) end

  -- La hauteur suit le nombre de produits
  local yEncore = Y_LISTE + #produits * LIGNE
  local yMerci = yEncore + (encore ~= "" and 20 or 0) + 4
  local h = math.max(14 + AVATAR + 14, merci ~= "" and (yMerci + 28) or (yMerci + 8))

  local p = vgui.Create("DPanel")
  p:SetSize(l, h)
  p:SetPos(ScrW(), a.haut)
  p:ParentToHUD()
  p:SetMouseInputEnabled(false)
  p:SetKeyboardInputEnabled(false)
  p.Paint = function(_, w, hh)
    draw.RoundedBox(14, 0, 0, w, hh, BORD)
    draw.RoundedBox(13, 1, 1, w - 2, hh - 2, FOND)
    draw.RoundedBox(2, 5, 14, 4, hh - 28, OR)
    draw.SimpleText(pseudo, "SunsetBoutique.Nom", GAUCHE, 11, OR)
    draw.SimpleText(texte, "SunsetBoutique.Texte", GAUCHE, 34, GRIS)
    for i, nom in ipairs(produits) do
      local y = Y_LISTE + (i - 1) * LIGNE
      draw.SimpleText("•", "SunsetBoutique.Produit", GAUCHE, y, OR)
      draw.SimpleText(nom, "SunsetBoutique.Produit", GAUCHE + PUCE, y, BLANC)
    end
    if encore ~= "" then draw.SimpleText(encore, "SunsetBoutique.Petit", GAUCHE + PUCE, yEncore + 1, GRIS) end
    if merci ~= "" then draw.SimpleText(merci, "SunsetBoutique.Petit", GAUCHE, yMerci, GRIS) end
  end

  local avatar = vgui.Create("AvatarImage", p)
  avatar:SetSize(AVATAR, AVATAR)
  avatar:SetPos(16, 14)
  avatar:SetMouseInputEnabled(false)
  if a.id64 ~= "" then avatar:SetSteamID(a.id64, 64) end

  if a.son then surface.PlaySound(a.sonNom ~= "" and a.sonNom or "garrysmod/content_downloaded.wav") end

  -- Elle glisse depuis la droite, reste, puis repart
  p:MoveTo(ScrW() - l - MARGE, a.haut, 0.35, 0, 0.3)
  -- Le départ est lancé plus tard, par une minuterie : MoveTo ne fait rien si le panneau est déjà à l'endroit
  -- demandé, et au moment de sa création il est justement hors de l'écran, là où il doit repartir.
  timer.Simple(0.35 + a.duree, function()
    if not IsValid(p) then suivant() return end
    p:MoveTo(ScrW() + 4, a.haut, 0.35, 0, 0.3, function()
      if IsValid(p) then p:Remove() end
      suivant()
    end)
    -- Filet : si l'animation ne se termine pas, le panneau est quand même retiré
    timer.Simple(1.5, function()
      if IsValid(p) then p:Remove() suivant() end
    end)
  end)
end

suivant = function()
  local a = table.remove(file_attente, 1)
  if not a then enCours = false return end
  -- Si l'affichage échoue (écran pas prêt), on ne bloque pas les annonces suivantes
  if not pcall(montrer, a) then enCours = false end
end

net.Receive("SunsetBoutique.Annonce", function()
  local a = { pseudo = net.ReadString(), id64 = net.ReadString(), texte = net.ReadString(), produits = {} }
  for i = 1, net.ReadUInt(3) do a.produits[i] = net.ReadString() end
  a.encore = net.ReadString()
  a.merci = net.ReadString()
  a.duree = net.ReadUInt(5)
  a.haut = net.ReadUInt(10)
  a.son = net.ReadBool()
  -- Le son : celui de l'annonce, ou un autre pour l'acheteur (« Ton achat est arrivé ! »). Un chemin simple seulement.
  a.sonNom = net.ReadString()
  if #a.sonNom > 80 or not string.match(a.sonNom, "^[%w_/%-]+%.wav$") then a.sonNom = "" end
  if not string.match(a.id64, "^%d+$") then a.id64 = "" end
  -- Pas plus de 5 annonces en attente : une rafale ne remplit pas l'écran pendant des minutes
  if #file_attente >= 5 then table.remove(file_attente, 1) end
  file_attente[#file_attente + 1] = a
  if not enCours then suivant() end
end)

