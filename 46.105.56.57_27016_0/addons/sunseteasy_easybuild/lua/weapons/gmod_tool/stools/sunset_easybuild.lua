-- oink.industries
-- lua source: addons/sunseteasy_easybuild/lua/weapons/gmod_tool/stools/sunset_easybuild.lua
--[[
    Sunset EasyRP - EASY BUILD
    Tool "sunset_easybuild" (Q > Outils > Construction > EasyBuild - Exclusif EasyRP)

    Clic gauche : 1er coin (sur une surface), puis valide la plaque n'importe ou tant que
                  l'apercu est vert (ou orange) : elle est creee a la forme exacte de l'apercu
    Clic droit  : forme suivante (Mur, Sol, Rampe)
    R           : annule le 1er coin ; sans coin pose, tourne de 45 degres (Mur, Sol, Rampe)
    Maj (tenu)  : le mur garde sa direction, pour monter dans le vide
    Alt (tenu)  : sans aimant (case « Aimant » du menu pour le couper tout le temps)

    Les coins, milieux et bords des plaques deja posees attirent le viseur (aimant).
    Le dessin se fait cote client (apercu exact) ; le serveur verifie tout avant de creer
    (voir sunseteasy_easybuild/sv_easybuild.lua). Reglages : sh_config.lua.
]]--

TOOL.Category   = "Construction"
TOOL.Name       = "#tool.sunset_easybuild.name"
TOOL.Command    = nil
TOOL.ConfigName = ""

TOOL.ClientConVar["forme"]  = "1"
TOOL.ClientConVar["diag"]   = "0"
TOOL.ClientConVar["grille"] = "0"
TOOL.ClientConVar["aimant"] = "1"

TOOL.Information = {
    { name = "left", stage = 0 },
    { name = "left_1", stage = 1 },
    { name = "right" },
    { name = "reload", stage = 0 },
    { name = "reload_1", stage = 1 },
    { name = "info_1", stage = 1 },
    { name = "info_2" },
}

if CLIENT then
    language.Add("tool.sunset_easybuild.name", "EasyBuild - Exclusif EasyRP")
    language.Add("tool.sunset_easybuild.desc", "Construis des plaques sur mesure : deux coins et c'est posé.")
    language.Add("tool.sunset_easybuild.left", "Poser le 1er coin")
    language.Add("tool.sunset_easybuild.left_1", "Créer la plaque (vise où tu veux, tant que l'aperçu est vert)")
    language.Add("tool.sunset_easybuild.right", "Changer de forme : Mur, Sol, Rampe")
    language.Add("tool.sunset_easybuild.reload", "Tourner de 45° (mur, sol, rampe)")
    language.Add("tool.sunset_easybuild.reload_1", "Annuler le 1er coin")
    language.Add("tool.sunset_easybuild.info_1", "Maj (tenu) : bloquer la direction du mur pour monter dans le vide")
    language.Add("tool.sunset_easybuild.info_2", "Alt (tenu) : couper l'aimant")
end

-- Etape affichee dans l'aide du tool : le dessin est suivi cote client
function TOOL:GetStage()
    if CLIENT then return SunsetEB and SunsetEB.Etat and 1 or 0 end
    return 0
end

-- Les clics sont captes directement (PlayerBindPress, cl_easybuild.lua) : le toolgun n'appelle
-- le tool que si son rayon touche quelque chose et que CanTool accepte ce qui est vise, alors
-- qu'on doit pouvoir valider la plaque en visant le vide. Ici, rien.
function TOOL:LeftClick() return false end
function TOOL:RightClick() return false end
function TOOL:Reload() return false end

function TOOL:Holster()
    if CLIENT and SunsetEB then SunsetEB.Etat, SunsetEB.Res = nil, nil end
end

function TOOL:DrawHUD()
    if SunsetEB and SunsetEB.DessinerHUD then SunsetEB.DessinerHUD() end
end

-- Ecran du toolgun
local cFond, cTitre, cTexte, cGris = Color(14, 16, 30), Color(255, 177, 85), Color(238, 240, 255), Color(170, 176, 205)
function TOOL:DrawToolScreen(w, h)
    surface.SetDrawColor(cFond)
    surface.DrawRect(0, 0, w, h)
    local bSunset = Sunset and Sunset.Font3D2D
    local function Police(n) return bSunset and Sunset:Font3D2D("Bold", n) or (n >= 40 and "DermaLarge" or "DermaDefaultBold") end

    local EB = SunsetEB
    if not EB or not EB.Reglages then return end
    local iForme, bDiag = EB.Reglages()
    local sForme = EB.NomsFormes[iForme] or "?"

    draw.SimpleText("EASYBUILD", Police(30), w / 2, h * 0.17, cTitre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(sForme, Police(64), w / 2, h * 0.45, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local res = EB.Etat and EB.Res
    local s
    if res and res.pos then
        s = math.Round(res.sx / EB.CASE, 1) .. " x " .. math.Round(res.sy / EB.CASE, 1)
    elseif bDiag then
        s = "à 45°"
    else
        s = EB.Etat and "étire" or "1er coin"
    end
    draw.SimpleText(s, Police(36), w / 2, h * 0.75, cGris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function TOOL.BuildCPanel(panel)
    panel:Help("Réservé aux VIP Diamant et Légendaire (pas pendant l'essai gratuit).")
    panel:Help("Construis des plaques à la forme exacte : clique un 1er coin, étire, "
        .. "puis clique où tu veux tant que l'aperçu est vert : la plaque est créée telle quelle.")

    panel:AddControl("ListBox", {
        Label = "Forme (clic droit pour changer)",
        Height = 68,
        Options = {
            ["Mur (vertical)"] = { sunset_easybuild_forme = "1" },
            ["Sol / plafond"] = { sunset_easybuild_forme = "2" },
            ["Rampe à 45°"] = { sunset_easybuild_forme = "3" },
        },
    })
    panel:CheckBox("Tourné de 45° (R)", "sunset_easybuild_diag")
    panel:CheckBox("Aimant sur les plaques posées (Alt tenu : coupé)", "sunset_easybuild_aimant")
    panel:NumSlider("Arrondi des tailles (0 = libre)", "sunset_easybuild_grille", 0, 48, 0)

    local cfg = SunsetEB and SunsetEB.Config
    panel:Help("Mur : la direction suit ta souris, droit par rapport à ce que tu as visé ; R le tourne de 45°. "
        .. "Pour un mur dans le vide : pose le 1er coin au sol, glisse le long du sol, "
        .. "puis tiens Maj et monte.\n"
        .. "Sol : à la hauteur du 1er coin, bords alignés sur ce que tu as visé (R : à 45°).\n"
        .. "Rampe : la pente part dans la direction où tu regardes.")
    panel:Help("Aimant : les coins, milieux et bords des plaques déjà posées attirent le viseur "
        .. "(point jaune), pour qu'elles se touchent pile. Tiens Alt pour le couper.")
    if cfg then
        panel:Help(string.format("Limites : %s cases par côté au plus, et chaque plaque compte comme "
            .. "un prop. Les plaques posées sont figées sur place : pour en refaire une, Z ou le remover.",
            (string.gsub(string.format("%.1f", cfg.TailleMax / SunsetEB.CASE), "%.0$", ""))))
    end
end

