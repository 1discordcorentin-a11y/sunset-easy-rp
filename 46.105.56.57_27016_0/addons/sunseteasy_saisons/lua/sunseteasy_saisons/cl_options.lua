-- oink.industries
-- lua source: addons/sunseteasy_saisons/lua/sunseteasy_saisons/cl_options.lua
--[[
    SunsetEasyRP - Saisons
    Client : options du joueur (convars) + suivi de la periode

    Chaque joueur peut couper ce qu'il veut (PC modeste, gout...) : !saison dans le chat
    ou "saisons_menu" en console. Le hook "SunsetSaisons.Etat" (actif, periode) previent les
    autres fichiers quand le decor s'allume, s'eteint ou change de saison.
    bActif = une saison est active ; bAutomne / bHiver = laquelle.
]]--

local C = SunsetSaisons.Config

SunsetSaisons.CV = {
    textures   = CreateClientConVar("saisons_textures", "1", true, false, "Végétation et sols de saison (0/1)", 0, 1),
    filtre     = CreateClientConVar("saisons_filtre", "1", true, false, "Filtre de couleur de saison (0/1)", 0, 1),
    brouillard = CreateClientConVar("saisons_brouillard", "1", true, false, "Brume de saison (0/1)", 0, 1),
    feuilles   = CreateClientConVar("saisons_qualite", "2", true, false, "Particules (feuilles, neige) : 0 aucune, 1 réduit, 2 complet", 0, 2),
    sons       = CreateClientConVar("saisons_sons", "1", true, false, "Volume de l'ambiance de saison (0 à 1)", 0, 1),
    decors     = CreateClientConVar("saisons_decors", "1", true, false, "Décorations de saison (0/1)", 0, 1),
}

-- ---------------------------------------------------------------------------
-- Suivi de la periode publiee par le serveur
-- ---------------------------------------------------------------------------
SunsetSaisons.bActif = false
SunsetSaisons.bAutomne = false
SunsetSaisons.bHiver = false
SunsetSaisons.sPeriode = ""
local sSaisonVue

local function Verifier()
    local sSaison = SunsetSaisons:Saison()
    if sSaison ~= sSaisonVue then
        sSaisonVue = sSaison
        SunsetSaisons.bActif = sSaison ~= nil
        SunsetSaisons.bAutomne = sSaison == "automne"
        SunsetSaisons.bHiver = sSaison == "hiver"
        hook.Run("SunsetSaisons.Etat", SunsetSaisons.bActif, SunsetSaisons:Periode())
    end
    -- passage automne <-> halloween, hiver <-> noel (le decor reste actif mais change)
    local sPeriode = SunsetSaisons:Periode()
    if sPeriode ~= SunsetSaisons.sPeriode then
        local sAvant = SunsetSaisons.sPeriode
        SunsetSaisons.sPeriode = sPeriode
        hook.Run("SunsetSaisons.Periode", sPeriode, sAvant)
    end
end

hook.Add("InitPostEntity", "SunsetSaisons:Etat", function()
    timer.Simple(2, Verifier)
    timer.Create("SunsetSaisons:Etat", 1, 0, Verifier)
end)

-- ---------------------------------------------------------------------------
-- Menu
-- ---------------------------------------------------------------------------
local colFond, colTitre, colTexte, colAccent = Color(24, 20, 18, 245), Color(236, 132, 40), Color(235, 228, 218), Color(236, 132, 40)

function SunsetSaisons:OuvrirMenu()
    if IsValid(self.pMenu) then self.pMenu:Remove() end
    local pFrame = vgui.Create("DFrame")
    self.pMenu = pFrame
    pFrame:SetSize(380, 330)
    pFrame:Center()
    pFrame:SetTitle("")
    pFrame:MakePopup()
    pFrame.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, colFond)
        draw.RoundedBoxEx(8, 0, 0, w, 34, Color(60, 34, 18, 255), true, true, false, false)
        draw.SimpleText("Saisons  ·  options", "DermaLarge", 14, 17, colTitre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local pList = vgui.Create("DPanel", pFrame)
    pList:Dock(FILL)
    pList:DockMargin(8, 14, 8, 8)
    pList.Paint = nil

    local function Case(sTexte, cv)
        local p = vgui.Create("DCheckBoxLabel", pList)
        p:Dock(TOP)
        p:DockMargin(4, 4, 4, 4)
        p:SetText(sTexte)
        p:SetTextColor(colTexte)
        p:SetConVar(cv:GetName())
        p:SetValue(cv:GetBool())
    end
    Case("Arbres, herbe et sols de saison", SunsetSaisons.CV.textures)
    Case("Filtre de couleur", SunsetSaisons.CV.filtre)
    Case("Brume", SunsetSaisons.CV.brouillard)
    Case("Décorations", SunsetSaisons.CV.decors)

    local pLab = vgui.Create("DLabel", pList)
    pLab:Dock(TOP)
    pLab:DockMargin(4, 10, 4, 0)
    pLab:SetText("Feuilles et neige")
    pLab:SetTextColor(colTexte)
    local pCombo = vgui.Create("DComboBox", pList)
    pCombo:Dock(TOP)
    pCombo:DockMargin(4, 4, 4, 4)
    local tChoix = { [0] = "Aucune", [1] = "Réduit (PC modeste)", [2] = "Complet" }
    for i = 0, 2 do pCombo:AddChoice(tChoix[i], i, SunsetSaisons.CV.feuilles:GetInt() == i) end
    pCombo.OnSelect = function(_, _, _, iVal) RunConsoleCommand("saisons_qualite", tostring(iVal)) end

    local pSlider = vgui.Create("DNumSlider", pList)
    pSlider:Dock(TOP)
    pSlider:DockMargin(4, 8, 4, 4)
    pSlider:SetText("Volume de l'ambiance")
    pSlider:SetMinMax(0, 1)
    pSlider:SetDecimals(2)
    pSlider:SetConVar("saisons_sons")
    pSlider.Label:SetTextColor(colTexte)

    local pInfo = vgui.Create("DLabel", pList)
    pInfo:Dock(BOTTOM)
    pInfo:SetTall(20)
    local sPeriode = SunsetSaisons:Periode()
    pInfo:SetText(sPeriode == "" and "Aucune saison en cours." or ("Période : " .. sPeriode))
    pInfo:SetTextColor(colAccent)
end

concommand.Add("saisons_menu", function() SunsetSaisons:OuvrirMenu() end)

net.Receive("SunsetSaisons:Menu", function() SunsetSaisons:OuvrirMenu() end)

