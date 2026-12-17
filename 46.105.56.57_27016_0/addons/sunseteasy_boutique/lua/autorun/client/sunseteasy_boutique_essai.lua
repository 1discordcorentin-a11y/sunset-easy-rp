-- oink.industries
-- lua source: addons/sunseteasy_boutique/lua/autorun/client/sunseteasy_boutique_essai.lua
--[[
  Sunset EasyRP - Boutique : côté joueur, l'essai en jeu et la commande !boutique (28/11/2026).

    - La fenêtre « Tu as demandé à essayer l'AK-47 », avec « Y aller » et « Plus tard ». C'est le seul message que
      l'addon envoie au serveur : le numéro de la fenêtre et oui/non, rien d'autre (essais.lua dit comment le serveur
      le vérifie). Sans réponse dans le temps donné, la fenêtre se ferme : c'est « Plus tard ».
    - Pendant l'essai, un compte à rebours en haut de l'écran, les cibles touchées (arme), et « Échap : arrêter ».
      Échap envoie au serveur « j'arrête mon essai » (rien d'autre) ; le menu du jeu ne s'ouvre pas à ce moment-là.
    - « !boutique » : le serveur envoie le lien de la boutique, qui s'ouvre dans le navigateur du jeu (seulement un
      lien https://sunsetgames.fr/).
]]

if not CLIENT then return end

surface.CreateFont("SunsetBoutique.EssaiPetit", { font = "Roboto", size = 16, weight = 700, extended = true })
surface.CreateFont("SunsetBoutique.EssaiNom", { font = "Roboto", size = 28, weight = 800, extended = true })
surface.CreateFont("SunsetBoutique.EssaiTexte", { font = "Roboto", size = 18, weight = 500, extended = true })
surface.CreateFont("SunsetBoutique.EssaiBouton", { font = "Roboto", size = 19, weight = 800, extended = true })
surface.CreateFont("SunsetBoutique.EssaiChrono", { font = "Roboto", size = 24, weight = 800, extended = true })

local FOND = Color(22, 13, 39, 248)
local BORD = Color(255, 201, 60, 110)
local OR = Color(255, 201, 60)
local OR_CLAIR = Color(255, 218, 110)
local NOIR = Color(30, 18, 6)
local BLANC = Color(255, 255, 255)
local GRIS = Color(190, 178, 214)
local GRIS_FONCE = Color(70, 58, 96)

local TOUCHE, OFFRE, DEBUT, FIN = 0, 1, 2, 3

local fenetre = nil
local essai = nil   -- { nom, fin, arme, touches } pendant l'essai

local function repondre(jeton, oui)
  net.Start("SunsetBoutique.EssaiReponse")
    net.WriteUInt(jeton, 30)
    net.WriteBool(oui)
  net.SendToServer()
end

-- Découpe un texte en lignes qui tiennent dans la largeur
local function lignes(texte, police, largeur)
  surface.SetFont(police)
  local l, courante = {}, ""
  for mot in string.gmatch(texte, "%S+") do
    local essaiLigne = courante == "" and mot or (courante .. " " .. mot)
    if surface.GetTextSize(essaiLigne) > largeur and courante ~= "" then
      l[#l + 1] = courante
      courante = mot
    else
      courante = essaiLigne
    end
  end
  if courante ~= "" then l[#l + 1] = courante end
  return l
end

local function bouton(parent, texte, plein, x, y, w, h, clic)
  local b = vgui.Create("DButton", parent)
  b:SetPos(x, y)
  b:SetSize(w, h)
  b:SetText("")
  b.Paint = function(s, bw, bh)
    local survol = s:IsHovered()
    if plein then
      draw.RoundedBox(10, 0, 0, bw, bh, survol and OR_CLAIR or OR)
      draw.SimpleText(texte, "SunsetBoutique.EssaiBouton", bw / 2, bh / 2, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
      draw.RoundedBox(10, 0, 0, bw, bh, survol and GRIS or GRIS_FONCE)
      draw.RoundedBox(9, 1, 1, bw - 2, bh - 2, FOND)
      draw.SimpleText(texte, "SunsetBoutique.EssaiBouton", bw / 2, bh / 2, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
  end
  b.DoClick = function()
    surface.PlaySound("garrysmod/ui_click.wav")
    clic()
  end
  return b
end

local function montrerOffre(jeton, nom, explication, secondes)
  if IsValid(fenetre) then fenetre:Remove() end
  local w = math.min(460, ScrW() - 32)
  local place = w - 48
  local intro = lignes("Tu as demandé à essayer cet objet sur la boutique. Tu es prêt ?", "SunsetBoutique.EssaiTexte", place)
  local detail = lignes(explication, "SunsetBoutique.EssaiTexte", place)
  local h = 24 + 20 + 36 + #intro * 22 + 10 + #detail * 22 + 18 + 46 + 30

  local fin = CurTime() + secondes
  local f = vgui.Create("DPanel")
  fenetre = f
  f:SetSize(w, h)
  f:Center()
  f:MakePopup()
  f:SetKeyboardInputEnabled(false)   -- le joueur peut encore bouger ; seule la souris sert à la fenêtre
  f.Paint = function(_, pw, ph)
    draw.RoundedBox(16, 0, 0, pw, ph, BORD)
    draw.RoundedBox(15, 1, 1, pw - 2, ph - 2, FOND)
    draw.RoundedBox(2, 24, 22, 36, 4, OR)
    draw.SimpleText("TON ESSAI EST PRÊT", "SunsetBoutique.EssaiPetit", 68, 16, OR)
    draw.SimpleText(nom, "SunsetBoutique.EssaiNom", 24, 40, BLANC)
    local y = 80
    for _, l in ipairs(intro) do draw.SimpleText(l, "SunsetBoutique.EssaiTexte", 24, y, GRIS) y = y + 22 end
    y = y + 10
    for _, l in ipairs(detail) do draw.SimpleText(l, "SunsetBoutique.EssaiTexte", 24, y, BLANC) y = y + 22 end
    local reste = math.max(0, math.ceil(fin - CurTime()))
    draw.SimpleText("Sans réponse, il te sera reproposé plus tard (" .. reste .. " s)", "SunsetBoutique.EssaiPetit", pw / 2, ph - 20, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  end
  local yb = h - 30 - 46
  local lb = math.floor((w - 48 - 12) / 2)
  bouton(f, "Y aller", true, 24, yb, lb, 46, function()
    repondre(jeton, true)
    if IsValid(f) then f:Remove() end
  end)
  bouton(f, "Plus tard", false, 24 + lb + 12, yb, lb, 46, function()
    repondre(jeton, false)
    if IsValid(f) then f:Remove() end
  end)
  f.Think = function(s)
    if CurTime() > fin then s:Remove() end
  end
  surface.PlaySound("garrysmod/content_downloaded.wav")
end

net.Receive("SunsetBoutique.Essai", function()
  local sorte = net.ReadUInt(2)
  if sorte == TOUCHE then
    local n = net.ReadUInt(12)
    if essai then essai.touches = n end
    surface.PlaySound("garrysmod/balloon_pop_cute.wav")
  elseif sorte == OFFRE then
    local jeton = net.ReadUInt(30)
    local nom = string.sub(net.ReadString(), 1, 60)
    local explication = string.sub(net.ReadString(), 1, 300)
    local secondes = math.Clamp(net.ReadUInt(9), 5, 300)
    if not pcall(montrerOffre, jeton, nom, explication, secondes) and IsValid(fenetre) then fenetre:Remove() end
  elseif sorte == DEBUT then
    local nom = string.sub(net.ReadString(), 1, 60)
    essai = { nom = nom, fin = CurTime() + net.ReadUInt(10), touches = 0 }
    essai.arme = net.ReadBool()
    essai.arret = false
    if IsValid(fenetre) then fenetre:Remove() end
  elseif sorte == FIN then
    essai = nil
  end
end)

-- Le compte à rebours, en haut au milieu de l'écran
hook.Add("HUDPaint", "SunsetBoutique.Essai", function()
  if not essai then return end
  local reste = essai.fin - CurTime()
  if reste < -5 then essai = nil return end
  reste = math.max(0, math.ceil(reste))
  local texte = ("%d:%02d"):format(math.floor(reste / 60), reste % 60)
  local bas = (essai.arme and ("Cibles touchées : " .. (essai.touches or 0) .. "   ·   ") or "") .. "Échap : arrêter l'essai"
  surface.SetFont("SunsetBoutique.EssaiPetit")
  local lt = math.max(surface.GetTextSize("ESSAI · " .. essai.nom), surface.GetTextSize(bas))
  local w = math.max(lt, 80) + 40
  local x, y = math.floor((ScrW() - w) / 2), 24
  draw.RoundedBox(12, x, y, w, 80, BORD)
  draw.RoundedBox(11, x + 1, y + 1, w - 2, 78, FOND)
  draw.SimpleText("ESSAI · " .. essai.nom, "SunsetBoutique.EssaiPetit", ScrW() / 2, y + 16, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  draw.SimpleText(texte, "SunsetBoutique.EssaiChrono", ScrW() / 2, y + 39, reste <= 10 and OR_CLAIR or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  draw.SimpleText(bas, "SunsetBoutique.EssaiPetit", ScrW() / 2, y + 63, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- Échap pendant l'essai : on referme le menu du jeu qui s'ouvre, et on demande l'arrêt (une seule fois)
hook.Add("PreRender", "SunsetBoutique.EssaiEchap", function()
  if not essai or essai.arret then return end
  if not input.IsKeyDown(KEY_ESCAPE) then return end
  if gui.IsGameUIVisible() then gui.HideGameUI() end
  essai.arret = true
  net.Start("SunsetBoutique.EssaiArret")
  net.SendToServer()
end)

-- « !boutique » : le lien vient du serveur, et seulement vers sunsetgames.fr
net.Receive("SunsetBoutique.Ouvrir", function()
  local lien = net.ReadString()
  if #lien <= 200 and string.match(lien, "^https://sunsetgames%.fr/") then gui.OpenURL(lien) end
end)

