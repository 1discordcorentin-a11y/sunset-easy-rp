-- oink.industries
-- lua source: addons/opti_sunset_f5menu/lua/sunset_f5menu/client/cl_interfaces.lua
--[[---------------------------------------------------------------------------
    F6 : les pages du menu (refonte du 12/12/2026)

    Menu principal : fiche du joueur, Mon véhicule (en voiture), Informations,
    Animations, Actions rapides, Options (Affichage, Sons et voix, Graphismes,
    Caméra, S'asseoir), ticket, Aide, Boutique, Discord.
    Les pages s'empilent (vFrame:OpenPage) : Effacer revient à la page d'avant,
    sur la ligne d'où on venait.
---------------------------------------------------------------------------]]

SF5Menu = SF5Menu or {}

-- Couleurs du composant (chargé après ce fichier : on les lit au dessin)
local function Col() return Sunset.GTAColors end

local tFonts = {}
local function Font(sWeight, iSize)
    local k = sWeight .. iSize
    if not tFonts[k] then tFonts[k] = Sunset:CreateFont(sWeight, iSize) or "DermaDefault" end
    return tFonts[k]
end
hook.Add("Sunset:Library:OnScreenSizeChanged", "SF5Menu:Polices", function() tFonts = {} end)

local cPillRed = Color(255, 93, 108, 46)
local cPillNew = Color(255, 177, 85, 46)

-- ---------------------------------------------------------------------------
-- Petits outils
-- ---------------------------------------------------------------------------
local function GradeName(ply)
    local sGroup = ply:GetUserGroup() or "user"
    local sName = SF5Menu.Config.GradeNames and SF5Menu.Config.GradeNames[sGroup]
    if not sName then sName = (sGroup:gsub("^%l", string.upper)) end
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026) : « VIP Or » pour un joueur, « Admin + VIP Or » pour un staff
    local sVIP = SunsetVIP and SunsetVIP.Nom(ply)
    if sVIP and not (SunsetVIP.Grades and SunsetVIP.Grades[sGroup]) then
        return sGroup == "user" and sVIP or (sName .. " + " .. sVIP)
    end
    return sName
end

local function Initials(s)
    local t = {}
    for sWord in string.gmatch(s or "", "%S+") do
        local bOk, iCode = pcall(utf8.codepoint, sWord, 1)
        t[#t + 1] = (bOk and iCode) and utf8.char(iCode) or string.sub(sWord, 1, 1)
        if #t == 2 then break end
    end
    local sOut = table.concat(t)
    if SunsetUI and SunsetUI.Upper then return SunsetUI.Upper(sOut) end
    return string.upper(sOut)
end

local function Meters(fUnits)
    local m = fUnits * 0.01905
    if m < 1000 then return ("%i m"):format(math.Round(m)) end
    return ("%.1f km"):format(m / 1000)
end

-- Ligne qui ouvre une sous-page
local function PageRow(vFrame, t, sId, fcBuild)
    t.bChevron = true
    t.fcAction = function() vFrame:OpenPage(sId, fcBuild) end
    return vFrame:AddRow(t)
end

-- Interrupteur branché sur une convar d'un autre addon (caché si elle n'existe pas)
local function CvarToggle(vFrame, sCvar, t, bInverse)
    if not SF5Menu.Has(sCvar) then return end
    t.sType = "toggle"
    t.fcGet = function()
        local b = SF5Menu.GetBool(sCvar)
        if bInverse then return not b end
        return b
    end
    t.fcSet = function(b)
        if bInverse then b = not b end
        SF5Menu.Set(sCvar, b)
    end
    return vFrame:AddRow(t)
end

-- Choix branché sur une convar : la valeur affichée est le choix le plus proche
local function CvarChoice(vFrame, sCvar, t)
    if not SF5Menu.Has(sCvar) then return end
    t.sType = "choice"
    t.fcGet = function()
        local f = SF5Menu.GetNum(sCvar, 0)
        local best, fBest = t.tChoices[1][2], math.huge
        for _, c in ipairs(t.tChoices) do
            local d = math.abs((tonumber(c[2]) or 0) - f)
            if d < fBest then best, fBest = c[2], d end
        end
        return best
    end
    t.fcSet = function(v) SF5Menu.Set(sCvar, v) end
    return vFrame:AddRow(t)
end

-- Curseur 0-100 % branché sur une convar 0-1
local function CvarSlider01(vFrame, sCvar, t)
    if not SF5Menu.Has(sCvar) then return end
    t.sType = "slider"
    t.iMin, t.iMax, t.iStep = 0, 100, t.iStep or 10
    t.fcGet = function() return math.Round(SF5Menu.GetNum(sCvar, 0) * 100) end
    t.fcSet = function(v) SF5Menu.Set(sCvar, ("%.2f"):format(v / 100)) end
    return vFrame:AddRow(t)
end

-- ---------------------------------------------------------------------------
-- Ouverture
-- ---------------------------------------------------------------------------
function SF5Menu:OpenMainMenu(bNoAnim)

    if IsValid(Sunset.vGTAMenu) then Sunset.vGTAMenu:Remove() end

    local vFrame = vgui.Create("Sunset:GTAMenu")
    vFrame:SetSize(Sunset:RX(460), Sunset:RY(400))
    vFrame:SetPos(Sunset:RX(50), Sunset:RY(50))
    if not bNoAnim then vFrame:ActiveOpenAnim(true, 0.3) end
    vFrame:ActiveCloseAnim(true)
    vFrame:SetCloseKey("F6")

    vFrame:SetPage("main", function(v) SF5Menu:BuildMain(v) end)

    Sunset.vGTAMenu = vFrame
    return vFrame

end

-- ---------------------------------------------------------------------------
-- Menu principal
-- ---------------------------------------------------------------------------
local function GetMyVehicle()
    if not SVMOD then return end
    local v = LocalPlayer():GetVehicle()
    if not IsValid(v) then return end
    if SVMOD:IsVehicle(v) and v.SV_GetDriverSeat then
        local main = v:SV_GetDriverSeat()
        if IsValid(main) and main.SV_Data then return main, v end
    end
    local parent = v:GetParent()
    if IsValid(parent) and SVMOD:IsVehicle(parent) and parent.SV_Data then
        return parent, v
    end
end

function SF5Menu:BuildMain(vFrame)

    local ply = LocalPlayer()
    vFrame:SetPath({ "Menu principal" })

    -- Fiche du joueur
    vFrame:AddBlock(Sunset:RY(62), function(pnl, w, h)
        local C = Col()
        local x = Sunset:RX(14)
        local r = Sunset:RY(18)
        local cy = h / 2
        -- Photo Steam dans un liseré orange (initiales si elle ne peut pas s'afficher)
        draw.RoundedBox(r, x, cy - r, r * 2, r * 2, C.Acc2)
        local iIn = Sunset:RY(2)
        if not (Sunset.GTAAvatar and Sunset.GTAAvatar(ply, x + iIn, cy - r + iIn, r * 2 - iIn * 2, pnl)) then
            draw.SimpleText(Initials(ply:Nick()), Font("Bold", 15), x + r, cy, C.TxtSel, 1, 1)
        end
        x = x + r * 2 + Sunset:RX(12)

        local sJob = ply.getDarkRPVar and (ply:getDarkRPVar("job") or "") or ""
        local xRight = w - Sunset:RX(14)
        local iMoney = ply.getDarkRPVar and (ply:getDarkRPVar("money") or 0) or 0
        draw.SimpleText(Sunset:FormatMoney(iMoney), Font("Bold", 16), xRight, cy - Sunset:RY(9), C.Green, 2, 1)
        if SBuy and ply.GetSunCoins then
            draw.SimpleText(Sunset:FormatCoins(tonumber(ply:GetSunCoins()) or 0) .. " SunCoins", Font("Medium", 14), xRight, cy + Sunset:RY(10), C.Gold, 2, 1)
        end

        draw.SimpleText(ply:Nick(), Font("Medium", 18), x, cy - Sunset:RY(9), C.Txt, 0, 1)
        draw.SimpleText(sJob .. "  ·  " .. GradeName(ply), Font("Medium", 14), x, cy + Sunset:RY(10), C.Muted, 0, 1)
    end)

    if (SF5Menu.iCinema or 0) ~= 0 then
        vFrame:AddRow({
            sLabel = "Quitter le mode cinéma", sIcon = "glasses",
            cColor = Color(255, 177, 85),
            sDesc = "Le HUD et les noms reviennent.",
            fcAction = function()
                SF5Menu:SetCinema(0)
                vFrame:RefreshPage()
                vFrame:Flash("Mode cinéma coupé.", true)
            end
        })
    end

    if GetMyVehicle() then
        PageRow(vFrame, { sLabel = "Mon véhicule", sIcon = "car", sDesc = "Essence, état, verrou, phares, clignotants et passagers." },
            "vehicule", function(v) SF5Menu:BuildVehicle(v) end)
    end

    PageRow(vFrame, { sLabel = "Informations", sIcon = "wallet", sDesc = "Ton argent, ta banque, tes SunCoins et ton temps de jeu." },
        "infos", function(v) SF5Menu:BuildInfos(v) end)
    PageRow(vFrame, { sLabel = "Animations", sIcon = "sparkle", sDesc = "Saluer, applaudir, danser… Tout le monde autour de toi le voit." },
        "anims", function(v) SF5Menu:BuildAnimations(v) end)
    PageRow(vFrame, { sLabel = "Actions rapides", sIcon = "zap", sDesc = "Jeter ton arme, supprimer tes props, copier ton SteamID…" },
        "actions", function(v) SF5Menu:BuildActions(v) end)
    PageRow(vFrame, { sLabel = "Options", sIcon = "bulb", sDesc = "Affichage, sons, graphismes, caméra… Tes réglages sont gardés." },
        "options", function(v) SF5Menu:BuildOptions(v) end)

    vFrame:AddSeparator("Aide et liens")

    vFrame:AddRow({
        sLabel = "Ouvrir un ticket", sIcon = "chat", cIcon = Color(255, 93, 108),
        sPill = "Aide staff", cPill = cPillRed, cPillTxt = Color(255, 138, 149),
        sDesc = "Un problème avec un joueur, ou un bug ? Écris-le, un staff te répond.",
        fcAction = function()
            vFrame:CustomRemove()
            SF5Menu:OpenTicketMenu()
        end
    })
    PageRow(vFrame, { sLabel = "Aide : touches et commandes", sIcon = "help", sDesc = "Toutes les touches utiles du serveur." },
        "aide", function(v) SF5Menu:BuildHelp(v) end)
    vFrame:AddRow({
        sLabel = "Boutique", sIcon = "cart", cIcon = Color(255, 194, 75), sHint = "Ouvre le site",
        sDesc = "La boutique du serveur s'ouvre dans le navigateur de Steam.",
        fcAction = function()
            vFrame:CustomRemove()
            gui.OpenURL("https://sunsetgames.fr/boutique-easyrp/")
        end
    })
    vFrame:AddRow({
        sLabel = "Discord", sIcon = "users", cIcon = Color(143, 155, 255), sHint = "Ouvre le site",
        sDesc = "Les annonces, les events et l'aide entre joueurs.",
        fcAction = function()
            vFrame:CustomRemove()
            gui.OpenURL("https://discord.gg/mPabjxarMP")
        end
    })

end

-- ---------------------------------------------------------------------------
-- Informations
-- ---------------------------------------------------------------------------
function SF5Menu:BuildInfos(vFrame)

    local ply = LocalPlayer()
    local C = Col()
    vFrame:SetPath({ "Menu", "Informations" })

    local function Info(sLabel, fcValue, cValue)
        vFrame:AddRow({ sType = "info", sLabel = sLabel, fcValue = fcValue, cValue = cValue })
    end

    Info("Nom RP", function() return ply:Nick() end)
    Info("Métier", function() return ply.getDarkRPVar and ply:getDarkRPVar("job") or "" end)
    Info("Grade", function() return GradeName(ply) end)
    Info("Argent", function() return Sunset:FormatMoney(ply.getDarkRPVar and ply:getDarkRPVar("money") or 0) end, C.Green)

    if SlownLS and SlownLS.ATM and ply.SlownLS_ATM_Balance then
        Info("Argent en banque", function() return Sunset:FormatMoney(ply:SlownLS_ATM_Balance()) end, C.Green)
    end
    if SBuy and ply.GetSunCoins then
        Info("SunCoins", function() return Sunset:FormatCoins(tonumber(ply:GetSunCoins()) or 0) end, C.Gold)
    end
    if SAFK and ply.GetAFKCoins then
        Info("AFKCoins", function() return Sunset:FormatCoins(tonumber(ply:GetAFKCoins()) or 0) end)
    end
    if sam and ply.sam_get_play_time then
        Info("Temps sur le serveur", function() return Sunset:SecondsToTime(tonumber(ply:sam_get_play_time()) or 0) end)
    end

end

-- ---------------------------------------------------------------------------
-- Animations
-- ---------------------------------------------------------------------------
local fNextAnim = 0

function SF5Menu:BuildAnimations(vFrame)

    vFrame:SetPath({ "Menu", "Animations" })

    -- Jouées par le serveur (server/sv_network.lua) : l'arme est rangée
    for i, t in ipairs(SF5Menu.Config.Animations or {}) do
        if t.sSeq or t.iAct then
            vFrame:AddRow({
                sLabel = t.sName, sIcon = "sparkle",
                sPill = t.bAjout and "nouveau" or nil, cPill = cPillNew,
                sDesc = "Tout le monde autour de toi le voit. Ton arme est rangée pendant l'animation : la ressortir l'arrête.",
                sEnterLabel = "Jouer",
                fcAction = function()
                    if CurTime() < fNextAnim then return end
                    fNextAnim = CurTime() + 1
                    SF5Menu:PlayAnim(i)
                end
            })
        end
    end

    vFrame:AddSeparator()
    vFrame:AddRow({
        sLabel = "Arrêter l'animation", sIcon = "x",
        sDesc = "Coupe l'animation en cours, par exemple une danse.",
        fcAction = function()
            SF5Menu:PlayAnim(0)
            vFrame:Flash("Animation arrêtée.", true)
        end
    })

end

-- ---------------------------------------------------------------------------
-- Actions rapides
-- ---------------------------------------------------------------------------
function SF5Menu:BuildActions(vFrame)

    vFrame:SetPath({ "Menu", "Actions rapides" })

    for _, t in ipairs(SF5Menu.Config.ActionsMenu or {}) do
        if not t.fcShow or t.fcShow() then
            vFrame:AddRow({
                sLabel = t.sName, sIcon = t.sIcon, sDesc = t.sDesc, bConfirm = t.bConfirm,
                fcAction = function(vRow, vF)
                    local sMsg = t.fcAction and t.fcAction(vF)
                    if isstring(sMsg) and IsValid(vF) then vF:Flash(sMsg, true) end
                end
            })
        end
    end

end

-- ---------------------------------------------------------------------------
-- Options
-- ---------------------------------------------------------------------------
function SF5Menu:BuildOptions(vFrame)

    vFrame:SetPath({ "Menu", "Options" })

    -- Qualité des effets (14/12/2026). Le dernier choix, « Perso », n'est
    -- jamais choisi : on l'atteint seulement en sortant d'un bout de la liste
    -- (Ultra → Perso ou Basse → Perso), donc on passe à l'autre bout.
    local tChoixQualite = {}
    for _, q in ipairs(SF5Menu.tQualites) do tChoixQualite[#tChoixQualite + 1] = { q.label, q.id } end
    tChoixQualite[#tChoixQualite + 1] = { "Perso", "perso" }
    local tPerso = tChoixQualite[#tChoixQualite]
    local sPremier, sDernier = tChoixQualite[1][2], tChoixQualite[#tChoixQualite - 1][2]

    vFrame:AddRow({
        sType = "choice", sLabel = "Qualité des effets", sIcon = "sparkle", sPill = "nouveau", cPill = cPillNew,
        tChoices = tChoixQualite,
        sDesc = function()
            local sFin = " Tu peux ensuite régler chaque effet dans Graphismes."
            if SF5Menu.CV.PC:GetBool() then
                return "Le mode PC modeste est actif. Choisir un niveau le coupe et règle tous les effets d'un coup." .. sFin
            end
            local q = SF5Menu.GetQualiteInfo(SF5Menu.GetQualite())
            if not q then
                return "Perso : tu as changé des réglages toi-même. Choisis un niveau pour tout régler d'un coup." .. sFin
            end
            return q.label .. " : " .. q.desc .. sFin
        end,
        fcGet = function()
            tPerso[1] = SF5Menu.CV.PC:GetBool() and "PC modeste" or "Perso"
            return SF5Menu.GetQualite()
        end,
        fcSet = function(v, vRow, vF)
            if v == "perso" then
                local sCur = SF5Menu.GetQualite()
                if sCur == sDernier then v = sPremier
                elseif sCur == sPremier then v = sDernier
                else return end
            end
            local bPC = SF5Menu:SetQualite(v)
            local q = SF5Menu.GetQualiteInfo(v)
            if q and IsValid(vF) then
                vF:Flash("Qualité " .. q.label .. " appliquée" .. (bPC and ", mode PC modeste coupé." or "."), true)
            end
        end
    })

    vFrame:AddRow({
        sType = "toggle", sLabel = "Mode PC modeste", sIcon = "zap", sHint = "Tout baisser d'un coup",
        sDesc = "Coupe la neige, les feuilles, le brouillard, les filtres de couleur, les routes HD, les ombres des menus et la fumée des armes, et réduit la distance des tags. Le couper remet tes réglages d'avant.",
        fcGet = function() return SF5Menu.CV.PC:GetBool() end,
        fcSet = function(b, vRow, vF)
            SF5Menu:SetPCModeste(b)
            vF:Flash(b and "Mode PC modeste activé." or "Tes réglages d'avant sont revenus.", true)
        end
    })

    vFrame:AddSeparator("Réglages")

    PageRow(vFrame, { sLabel = "Affichage", sIcon = "glasses", sHint = "HUD, filtres, cinéma" }, "opt_affichage", function(v) SF5Menu:BuildOptDisplay(v) end)
    PageRow(vFrame, { sLabel = "Sons et voix", sIcon = "megaphone", sHint = "Voix, télés, musiques" }, "opt_sons", function(v) SF5Menu:BuildOptSound(v) end)
    PageRow(vFrame, { sLabel = "Graphismes", sIcon = "sun", sHint = "Saisons, filtres" }, "opt_graph", function(v) SF5Menu:BuildOptGraphics(v) end)
    PageRow(vFrame, { sLabel = "Caméra", sIcon = "crosshair", sHint = "Vue, épaule" }, "opt_camera", function(v) SF5Menu:BuildOptCamera(v) end)
    if SF5Menu.Has("sitting_ground_sit") or SF5Menu.Has("sitting_allow_on_me") then
        PageRow(vFrame, { sLabel = "S'asseoir", sIcon = "home", sHint = "Par terre, touche Alt" }, "opt_sit", function(v) SF5Menu:BuildOptSit(v) end)
    end

    vFrame:AddSeparator("Autre")

    vFrame:AddRow({
        sLabel = "Remettre les réglages par défaut", sIcon = "arrowl", bConfirm = true,
        sConfirm = "Appuie encore sur Entrée : tous tes réglages reviennent comme au début.",
        sDesc = "Si tu as tout déréglé : tout revient comme à ta première connexion.",
        fcAction = function(vRow, vF)
            SF5Menu:ResetSettings()
            vF:Flash("Réglages remis par défaut.", true)
        end
    })

end

function SF5Menu:BuildOptDisplay(vFrame)

    local CV = SF5Menu.CV
    vFrame:SetPath({ "Options", "Affichage" })

    -- Convar créée par le HUD (opti_sunset_hud, fin de cl_design.lua)
    CvarChoice(vFrame, "sunset_hud_style", {
        sLabel = "Style du HUD", sPill = "nouveau", cPill = cPillNew,
        tChoices = { { "Épuré", 0 }, { "Capsules", 1 }, { "Anneaux", 2 }, { "Tuiles", 3 }, { "Dock", 4 }, { "Ancien", 5 } },
        sDesc = "L'apparence de ta vie, ton armure, ta faim, ton argent et tes munitions. Change de style ici : tu vois le résultat tout de suite. « Ancien » remet le HUD d'avant."
    })

    vFrame:AddRow({
        sType = "toggle", sLabel = "HUD", sDesc = "Ton nom, ton métier, ton argent et le logo du serveur. La vie et les munitions restent affichées.",
        fcGet = function() return CV.HUD:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_hud", b and "1" or "0") end
    })

    -- Convar créée par le HUD (opti_sunset_hud, cl_hooks.lua)
    CvarChoice(vFrame, "sunset_rappel_touches", {
        sLabel = "Rappel des touches", sPill = "nouveau", cPill = cPillNew,
        tChoices = { { "Auto", 0 }, { "Complet", 1 }, { "Touches seules", 2 }, { "Caché", 3 } },
        sDesc = "F1 Boutique, F4 Métiers, F6 Menu perso en haut à gauche. Auto : complet au début, puis seulement les touches."
    })

    local tJobHud = {}
    for _, s in ipairs({ "taxi_hud", "pompier_hud", "journal_hud" }) do
        if SF5Menu.Has(s) then tJobHud[#tJobHud + 1] = s end
    end
    if #tJobHud > 0 then
        vFrame:AddRow({
            sType = "toggle", sLabel = "HUD de mon métier", sHint = "Taxi, pompier, journaliste",
            sDesc = "Le récapitulatif en haut à gauche quand tu es taxi, pompier ou journaliste.",
            fcGet = function()
                for _, s in ipairs(tJobHud) do
                    if not SF5Menu.GetBool(s) then return false end
                end
                return true
            end,
            fcSet = function(b)
                for _, s in ipairs(tJobHud) do SF5Menu.Set(s, b) end
            end
        })
    end

    CvarToggle(vFrame, "sunseteasy_speedo", { sLabel = "Compteur de vitesse", sDesc = "La vitesse en bas de l'écran quand tu conduis." })

    vFrame:AddRow({
        sType = "toggle", sLabel = "Noms au-dessus des joueurs", sDesc = "Le nom et la barre de vie au-dessus des autres joueurs.",
        fcGet = function() return CV.Noms:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_noms", b and "1" or "0") end
    })

    vFrame:AddRow({
        sType = "toggle", sLabel = "Compteur de FPS", sPill = "nouveau", cPill = cPillNew,
        sDesc = "Tes images par seconde en haut à droite de l'écran.",
        fcGet = function() return CV.FPS:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_fps", b and "1" or "0") end
    })

    vFrame:AddSeparator("Photos et vidéos")

    -- Filtres définis dans cl_settings.lua (SF5Menu.tFiltres)
    local tChoixFiltres = {}
    for _, f in ipairs(SF5Menu.tFiltres or {}) do tChoixFiltres[#tChoixFiltres + 1] = { f.label, f.id } end

    vFrame:AddRow({
        sType = "choice", sLabel = "Filtre photo", sPill = "nouveau", cPill = cPillNew,
        tChoices = tChoixFiltres,
        sDesc = function()
            local f = SF5Menu.GetFiltre()
            if f.id == "aucun" then
                return "Des filtres comme sur les applis photo : Doré, Vintage, Noir et blanc… Change avec les flèches et regarde le décor derrière le menu : le rendu change en direct."
            end
            return f.label .. " : " .. f.desc .. " Le menu et le HUD ne sont pas filtrés. Le filtre reste quand tu te reconnectes."
        end,
        fcGet = function() return SF5Menu.GetFiltre().id end,
        fcSet = function(v) RunConsoleCommand("sunset_f6_filtre", v) end
    })

    vFrame:AddRow({
        sType = "slider", sLabel = "Force du filtre", iMin = 10, iMax = 100, iStep = 10,
        sDesc = "Dose le filtre : à 100 %, il est complet ; plus bas, il est plus léger.",
        fcDisabled = function() return SF5Menu.GetFiltre().id == "aucun" end,
        fcGet = function() return CV.FiltreForce:GetInt() end,
        fcSet = function(v) RunConsoleCommand("sunset_f6_filtre_force", tostring(v)) end
    })

    vFrame:AddRow({
        sType = "choice", sLabel = "Mode cinéma", sPill = "nouveau", cPill = cPillNew,
        tChoices = { { "Coupé", 0 }, { "Sans HUD", 1 }, { "Bandes noires", 2 } },
        sDesc = function()
            local i = SF5Menu.iCinema or 0
            if i == 1 then
                return "Sans HUD : le HUD, les noms au-dessus des joueurs et les notifications sont cachés pour filmer ou faire une capture. Pour tout remettre : F6."
            elseif i == 2 then
                return "Bandes noires : comme « Sans HUD », avec des bandes en haut et en bas comme au cinéma. Pour tout remettre : F6."
            end
            return "Pour filmer ou faire une belle capture : cache le HUD, les noms et les notifications, avec ou sans bandes noires. Ça s'enlève tout seul à la reconnexion."
        end,
        fcGet = function() return SF5Menu.iCinema or 0 end,
        fcSet = function(v) SF5Menu:SetCinema(v) end
    })

end

function SF5Menu:BuildOptSound(vFrame)

    vFrame:SetPath({ "Options", "Sons et voix" })

    vFrame:AddRow({
        sType = "slider", sLabel = "Volume des voix", iMin = 0, iMax = 100, iStep = 10,
        sDesc = "Le volume des autres joueurs quand ils parlent.",
        fcGet = function() return SF5Menu.CV.Voix:GetInt() end,
        fcSet = function(v) RunConsoleCommand("sunset_f6_voix", tostring(v)) end
    })

    if SF5Menu.Has("cz_musicvolume") and SF5Menu.Has("cz_musictoggle") then
        vFrame:AddRow({
            sType = "slider", sLabel = "Musique des zones", iMin = 0, iMax = 100, iStep = 10,
            sDesc = "La musique qui se lance quand tu entres dans certaines zones. 0 % = coupée.",
            fcGet = function()
                if SF5Menu.GetNum("cz_musictoggle", 0) ~= 0 then return 0 end
                return math.Round(SF5Menu.GetNum("cz_musicvolume", 1) * 100)
            end,
            fcSet = function(v)
                if v <= 0 then
                    SF5Menu.Set("cz_musictoggle", 1)
                else
                    SF5Menu.Set("cz_musictoggle", 0)
                    SF5Menu.Set("cz_musicvolume", ("%.2f"):format(v / 100))
                end
            end
        })
    end

    CvarSlider01(vFrame, "mediaplayer_volume", { sLabel = "Son des télévisions", iStep = 5, sDesc = "Les télés, les radios et les vidéos YouTube en jeu." })
    CvarSlider01(vFrame, "saisons_sons", { sLabel = "Ambiance de saison", sDesc = "Le vent, les cloches et les sons des décors de saison." })
    CvarToggle(vFrame, "sunset_purge_sons", { sLabel = "Sons de la purge", sDesc = "La sirène et les cris pendant la purge." })
    CvarToggle(vFrame, "mediaplayer_mute_unfocused", { sLabel = "Couper les télés si je change de fenêtre", sDesc = "Le son des télés se coupe quand Garry's Mod n'est plus au premier plan." })

    vFrame:AddSeparator("Joueurs")

    PageRow(vFrame, { sLabel = "Couper la voix d'un joueur", sIcon = "mute", sHint = "Pour moi seulement",
        sDesc = "Tu n'entends plus ce joueur. Lui ne le sait pas." },
        "mute", function(v) SF5Menu:BuildMuteList(v) end)

end

function SF5Menu:BuildMuteList(vFrame)

    local me = LocalPlayer()
    vFrame:SetPath({ "Sons et voix", "Couper une voix" })

    local tPlayers = {}
    local vMe = me:GetPos()
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= me and not ply:IsBot() then
            tPlayers[#tPlayers + 1] = { ply = ply, fDist = vMe:DistToSqr(ply:GetPos()) }
        end
    end
    table.sort(tPlayers, function(a, b) return a.fDist < b.fDist end)

    if #tPlayers == 0 then
        vFrame:AddSeparator("Personne d'autre n'est connecté")
        return
    end

    vFrame:AddSeparator("Les plus proches en premier")

    for i, t in ipairs(tPlayers) do
        if i > 40 then break end
        local ply = t.ply
        vFrame:AddRow({
            sType = "toggle",
            sLabel = function() return IsValid(ply) and ply:Nick() or "Joueur parti" end,
            sSub = function() return IsValid(ply) and ("à " .. Meters(me:GetPos():Distance(ply:GetPos()))) or "" end,
            sDesc = "Interrupteur orange : tu n'entends plus sa voix. Lui ne le sait pas.",
            fcGet = function() return IsValid(ply) and ply:IsMuted() or false end,
            fcSet = function(b) if IsValid(ply) then ply:SetMuted(b) end end
        })
    end

end

function SF5Menu:BuildOptGraphics(vFrame)

    vFrame:SetPath({ "Options", "Graphismes" })

    if SF5Menu.Has("saisons_qualite") then
        vFrame:AddSeparator("Saisons")
        CvarChoice(vFrame, "saisons_qualite", {
            sLabel = "Neige et feuilles qui tombent",
            tChoices = { { "Aucune", 0 }, { "Réduit", 1 }, { "Complet", 2 } },
            sDesc = "Moins de flocons et de feuilles : gros gain de FPS sur les petits PC, surtout en ville."
        })
        CvarToggle(vFrame, "saisons_decors", { sLabel = "Décorations de saison", sDesc = "Sapins, guirlandes, citrouilles… selon la saison." })
        CvarToggle(vFrame, "saisons_textures", { sLabel = "Végétation et sols de saison", sDesc = "Les arbres et le sol changent de couleur avec la saison." })
        CvarToggle(vFrame, "saisons_brouillard", { sLabel = "Brouillard", sDesc = "La brume de saison au loin." })
        CvarToggle(vFrame, "saisons_filtre", { sLabel = "Filtre de couleur de saison", sDesc = "La teinte de l'image selon la saison." })
    end

    vFrame:AddSeparator("Image")

    if SF5Menu.Has("sunset_visuel_intensity") and SF5Menu.Has("sunset_visuel_enabled") then
        vFrame:AddRow({
            sType = "slider", sLabel = "Filtres visuels Sunset", iMin = 0, iMax = 150, iStep = 10,
            sDesc = "Les couleurs du serveur. 0 % = le rendu normal de Garry's Mod, un peu plus de FPS.",
            fcGet = function()
                if not SF5Menu.GetBool("sunset_visuel_enabled") then return 0 end
                return math.Round(SF5Menu.GetNum("sunset_visuel_intensity", 100))
            end,
            fcSet = function(v)
                if v <= 0 then
                    SF5Menu.Set("sunset_visuel_enabled", 0)
                else
                    SF5Menu.Set("sunset_visuel_enabled", 1)
                    SF5Menu.Set("sunset_visuel_intensity", v)
                end
            end
        })
    end

    CvarChoice(vFrame, "cl_sunset_tag_distance", {
        sLabel = "Distance des tags",
        tChoices = { { "Proche", 1000 }, { "Moyenne", 2000 }, { "Loin", 3000 }, { "Très loin", 5000 } },
        sDesc = "Jusqu'où tu vois les graffitis des joueurs. Plus proche = plus de FPS."
    })
    CvarToggle(vFrame, "mediaplayer_draw_thumbnails", { sLabel = "Images des télévisions éteintes", sDesc = "L'image de la dernière vidéo sur les télés éteintes." })
    CvarChoice(vFrame, "pompier_qualite", {
        sLabel = "Qualité du feu (pompiers)",
        tChoices = { { "Bas", 0 }, { "Moyen", 1 }, { "Haut", 2 } },
        sDesc = "Les flammes et la fumée des incendies."
    })

    vFrame:AddSeparator("Performances")

    vFrame:AddRow({
        sType = "toggle", sLabel = "Ombres des menus",
        sDesc = "Les couper donne un peu plus de FPS. C'était l'option « Performances (FPS) » de l'ancien menu.",
        fcGet = function() return SF5Menu.CV.Ombres:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_ombres", b and "1" or "0") end
    })
    CvarToggle(vFrame, "cl_multicore", { sLabel = "Multicœur", sHint = "Plus de FPS",
        sDesc = "Utilise plusieurs cœurs du processeur : plus de FPS sur la plupart des PC. À couper seulement si tu as des crashs." })

end

function SF5Menu:BuildOptCamera(vFrame)

    vFrame:SetPath({ "Options", "Caméra" })

    if SF5Menu.Has("simple_thirdperson_enabled") then
        vFrame:AddRow({
            sType = "choice", sLabel = "Vue",
            tChoices = { { "1re personne", false }, { "3e personne", true } },
            sDesc = "Raccourci : F8.",
            fcGet = function() return SF5Menu.GetBool("simple_thirdperson_enabled") end,
            fcSet = function(b) SF5Menu.Set("simple_thirdperson_enabled", b) end
        })
        CvarChoice(vFrame, "simple_thirdperson_cam_distance", {
            sLabel = "Distance de la caméra",
            tChoices = { { "Proche", 50 }, { "Normale", 100 }, { "Loin", 120 } },
            sDesc = "En 3e personne : la caméra plus ou moins loin derrière toi."
        })
        CvarChoice(vFrame, "simple_thirdperson_cam_right", {
            sLabel = "Épaule",
            tChoices = { { "Gauche", -10 }, { "Centre", 0 }, { "Droite", 10 } },
            sDesc = "En 3e personne : la caméra au-dessus de quelle épaule."
        })
        CvarToggle(vFrame, "simple_thirdperson_hide_crosshair", { sLabel = "Viseur en 3e personne", sDesc = "Le petit viseur au centre de l'écran en 3e personne." }, true)
    end

    CvarChoice(vFrame, "svmod_camera_smooth", {
        sLabel = "Caméra de la voiture",
        tChoices = { { "Rigide", 0 }, { "Douce", 0.15 }, { "Très douce", 0.35 } },
        sDesc = "En voiture, vue de l'extérieur : la caméra suit la voiture plus ou moins en douceur."
    })

end

function SF5Menu:BuildOptSit(vFrame)

    vFrame:SetPath({ "Options", "S'asseoir" })

    CvarToggle(vFrame, "sitting_ground_sit", { sLabel = "S'asseoir par terre", sDesc = "Pouvoir s'asseoir directement sur le sol." })
    CvarToggle(vFrame, "sitting_use_walk", { sLabel = "Alt + E pour s'asseoir",
        sDesc = "Coupé : E suffit pour s'asseoir, mais tu risques de t'asseoir sans le vouloir." })
    CvarToggle(vFrame, "sitting_allow_on_me", { sLabel = "Les autres peuvent s'asseoir sur moi", sDesc = "Les autres joueurs peuvent s'asseoir sur ta tête ou tes épaules." })

end

-- ---------------------------------------------------------------------------
-- Aide : touches et commandes
-- ---------------------------------------------------------------------------
function SF5Menu:BuildHelp(vFrame)

    vFrame:SetPath({ "Menu", "Aide" })

    local function Key(sLabel, sKey)
        vFrame:AddRow({ sType = "info", sLabel = sLabel, fcValue = sKey, cValue = Col().Acc1 })
    end

    vFrame:AddSeparator("Touches")
    Key("Boutique du serveur", "F1")
    Key("Participer à un giveaway", "F2")
    Key("Métiers et achats", "F4")
    Key("Ce menu", "F6")
    Key("1re ou 3e personne", "F8")
    Key("Carte", "M")
    Key("Faire un tag", "J")
    Key("S'asseoir", "Alt + E")

    vFrame:AddSeparator("En voiture")
    Key("Verrouiller", "N")
    Key("Klaxon", "R")
    Key("Clignotants", "Clic gauche / droit")
    Key("Warnings", "Virgule")
    Key("Changer de place", "1, 2, 3…")
    Key("Faire descendre un passager", "Alt + 2, 3…")

    vFrame:AddSeparator("Chat")
    Key("Jeter ton arme", "/drop")
    Key("Appeler un service", "!911")

end

-- ---------------------------------------------------------------------------
-- Mon véhicule (SVMod)
-- ---------------------------------------------------------------------------
local function IsPoliceCar(veh)
    return veh.SV_Data and veh.SV_Data.FlashingLights and #veh.SV_Data.FlashingLights > 0
end

-- Les passagers de la voiture, vus côté client (GetDriver n'existe que
-- côté serveur) : les joueurs assis dans un siège accroché à la voiture
local function GetPassengers(veh)
    local t = {}
    for _, p in ipairs(player.GetAll()) do
        local seat = p:GetVehicle()
        if IsValid(seat) and seat ~= veh and seat:GetParent() == veh then
            t[#t + 1] = { ply = p, seat = seat }
        end
    end
    return t
end

local function CountOccupants(veh)
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        local seat = p:GetVehicle()
        if IsValid(seat) and (seat == veh or seat:GetParent() == veh) then n = n + 1 end
    end
    return n
end

-- Numéro de place (comme Alt + chiffre) d'un siège passager
local function SeatIndex(veh, seat)
    local tSeats = veh.SV_Data and veh.SV_Data.Seats
    if not tSeats then return end
    local vPos = seat:GetLocalPos()
    local iBest, fBest
    for i = 2, #tSeats do
        local s = tSeats[i]
        if s and s.Position then
            local d = vPos:DistToSqr(s.Position)
            if not fBest or d < fBest then iBest, fBest = i, d end
        end
    end
    return iBest
end

function SF5Menu:BuildVehicle(vFrame)

    vFrame:SetPath({ "Menu", "Mon véhicule" })

    local veh, mySeat = GetMyVehicle()
    if not IsValid(veh) then
        vFrame:AddSeparator("Tu n'es plus dans une voiture")
        return
    end

    -- Essence, état, places
    local iPlaces, fNextCount = 1, 0
    vFrame:AddBlock(Sunset:RY(60), function(pnl, w, h)
        local C = Col()
        if not IsValid(veh) then return end
        if RealTime() > fNextCount then
            iPlaces, fNextCount = CountOccupants(veh), RealTime() + 0.5
        end
        local tCols = {
            { "ESSENCE", veh.SV_GetPercentFuel and (math.Round(veh:SV_GetPercentFuel()) .. " %") or "?", C.Gold },
            { "ÉTAT", veh.SV_GetPercentHealth and (math.Round(math.Clamp(veh:SV_GetPercentHealth(), 0, 100)) .. " %") or "?", C.Green },
            { "PLACES", iPlaces .. " / " .. ((veh.SV_Data and veh.SV_Data.Seats and #veh.SV_Data.Seats) or "?"), C.Txt },
        }
        local cw = w / 3
        for i, t in ipairs(tCols) do
            local x = (i - 1) * cw + Sunset:RX(14)
            if i > 1 then
                surface.SetDrawColor(255, 255, 255, 20)
                surface.DrawRect((i - 1) * cw, 0, 1, h)
            end
            draw.SimpleText(t[1], Font("Bold", 13), x, h / 2 - Sunset:RY(11), C.Muted, 0, 1)
            draw.SimpleText(t[2], Font("Bold", 18), x, h / 2 + Sunset:RY(9), t[3], 0, 1)
        end
    end)

    local bDriver = (mySeat == veh) and veh.SV_IsDriverSeat and veh:SV_IsDriverSeat()
    if not bDriver then
        vFrame:AddSeparator("Commandes : conducteur seulement")
        return
    end

    local function Gone() return not IsValid(veh) or LocalPlayer():GetVehicle() ~= mySeat end

    vFrame:AddRow({
        sLabel = "Verrouiller ou ouvrir", sIcon = "doors", sDesc = "Ferme ou ouvre les portes. Raccourci au volant : N.",
        fcAction = function(vRow, vF)
            if Gone() then return end
            SVMOD:SwitchLockState()
            vF:Flash("Verrou changé.", true)
        end
    })

    if veh.SV_GetHeadlightsState and SVMOD.SetHeadlightsState then
        vFrame:AddRow({
            sType = "toggle", sLabel = "Phares", sIcon = "bulb", sDesc = "Allume ou éteint les phares de ta voiture.",
            fcGet = function() return IsValid(veh) and veh:SV_GetHeadlightsState() or false end,
            fcSet = function(b) if not Gone() then SVMOD:SetHeadlightsState(b) end end
        })
    end

    if IsPoliceCar(veh) and veh.SV_GetFlashingLightsState and SVMOD.SetFlashingLightsState then
        vFrame:AddRow({
            sType = "toggle", sLabel = "Gyrophares", sIcon = "alert", sDesc = "Raccourci au volant : clic gauche.",
            fcGet = function() return IsValid(veh) and veh:SV_GetFlashingLightsState() or false end,
            fcSet = function(b) if not Gone() then SVMOD:SetFlashingLightsState(b) end end
        })
        if veh.SV_GetSirenState and SVMOD.SetSirenState then
            vFrame:AddRow({
                sType = "toggle", sLabel = "Sirène", sIcon = "megaphone", sDesc = "Raccourci au volant : clic droit.",
                fcGet = function() return IsValid(veh) and veh:SV_GetSirenState() or false end,
                fcSet = function(b) if not Gone() then SVMOD:SetSirenState(b) end end
            })
        end
    end

    if veh.SV_GetHazardLightsState and SVMOD.SetHazardLightsState then
        vFrame:AddRow({
            sType = "toggle", sLabel = "Warnings", sIcon = "alert", sDesc = "Les feux de détresse. Raccourci au volant : virgule.",
            fcGet = function() return IsValid(veh) and veh:SV_GetHazardLightsState() or false end,
            fcSet = function(b) if not Gone() then SVMOD:SetHazardLightsState(b) end end
        })
    end

    if not IsPoliceCar(veh) and veh.SV_GetLeftBlinkerState and SVMOD.SetLeftBlinkerState then
        vFrame:AddRow({
            sType = "choice", sLabel = "Clignotant", sIcon = "arrowl",
            tChoices = { { "Aucun", 0 }, { "Gauche", 1 }, { "Droite", 2 } },
            sDesc = "Raccourci au volant : clic gauche ou clic droit.",
            fcGet = function()
                if not IsValid(veh) then return 0 end
                if veh:SV_GetLeftBlinkerState() then return 1 end
                if veh:SV_GetRightBlinkerState() then return 2 end
                return 0
            end,
            fcSet = function(v)
                if Gone() then return end
                SVMOD:SetLeftBlinkerState(v == 1)
                SVMOD:SetRightBlinkerState(v == 2)
            end
        })
    end

    -- Passagers
    local tPassengers = {}
    for _, t in ipairs(GetPassengers(veh)) do
        local iIndex = SeatIndex(veh, t.seat)
        if iIndex then
            tPassengers[#tPassengers + 1] = { ply = t.ply, iIndex = iIndex }
        end
    end

    if #tPassengers > 0 then
        vFrame:AddSeparator("Passagers")
        for _, t in ipairs(tPassengers) do
            vFrame:AddRow({
                sLabel = "Faire descendre " .. t.ply:Nick(), sIcon = "users", bConfirm = true,
                sConfirm = "Appuie encore sur Entrée pour faire descendre " .. t.ply:Nick() .. ".",
                sDesc = "Le passager sort de la voiture. Raccourci au volant : Alt + " .. t.iIndex .. ".",
                fcAction = function(vRow, vF)
                    if Gone() then return end
                    net.Start("SV_KickSeat")
                        net.WriteUInt(t.iIndex, 4)
                    net.SendToServer()
                    vF:Flash(t.ply:Nick() .. " descend de la voiture.", true)
                    timer.Simple(0.5, function()
                        if IsValid(vF) and vF.tCurPage and vF.tCurPage.sId == "vehicule" then vF:RefreshPage() end
                    end)
                end
            })
        end
    end

end

-- ---------------------------------------------------------------------------
-- Ouvrir un ticket (fenêtre partagée avec le système staff)
-- ---------------------------------------------------------------------------
function SF5Menu:OpenTicketMenu()

    -- Une seule fenêtre « Ouvrir un ticket », celle du système staff (même style que ce menu)
    if SAdmin and SAdmin.OpenTicketMenu then SAdmin:OpenTicketMenu() end

end

