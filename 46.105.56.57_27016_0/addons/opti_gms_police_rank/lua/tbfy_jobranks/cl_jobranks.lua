-- oink.industries
-- lua source: addons/opti_gms_police_rank/lua/tbfy_jobranks/cl_jobranks.lua

JBR_OwnData = JBR_OwnData or {}

net.Receive("jobranks_UpdatePT", function()
    local Playtime, Team = net.ReadFloat(), net.ReadFloat()

	JBR_OwnData[Team] = Playtime
end)

local JRConf = JobRanksConfig
if JRConf.HUD then
--[[
    HUD des grades. Style "Epure" depuis le 13/12/2026 (plus de capsule) : une seule
    ligne sans fond, en bas au centre :
      trait de couleur, nom du grade, rang (3/8), barre fine de progression,
      grade suivant et temps de jeu restant (ou "Grade maximum" / "sur promotion").
    Une montee en grade affiche "PROMOTION !" quelques secondes, le trait clignote.
    Position : JobRanksConfig.UIW (50 = centre). En bas (UIH = 100), la ligne se range
    avec les autres affichages du bas de l'ecran (Sunset.Epure.Pile : conteneur, braquage).
]]
local K = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Ambre = Color(255, 177, 85),
    Orange = Color(255, 122, 72),
    Rose = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
    Vide = Color(52, 55, 72),
}

-- Polices Montserrat du HUD (lib Sunset si presente, sinon equivalent local)
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "JBR_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "JBR_Polices", function() tPolices = {} end)

local function X(v) return math.Round(v / 1920 * ScrW()) end

local function Duree(f)
    f = math.max(0, math.floor(f))
    local h, m = math.floor(f / 3600), math.floor(f % 3600 / 60)
    if h > 0 then return h .. " h " .. string.format("%02d", m) end
    if m > 0 then return m .. " min" end
    return "< 1 min"
end

local cMelange = Color(0, 0, 0)
local function Melange(a, b, t)
    cMelange.r, cMelange.g, cMelange.b, cMelange.a = Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), 255
    return cMelange
end

-- Montee en grade : detectee cote client (le grade change pour la meme table)
local iDernierRang, iDerniereTable, fPromotion = nil, nil, -100

hook.Add("HUDPaint", "DrawRanksInfo", function()
    local E = Sunset and Sunset.Epure
    if not E then return end
    local Player = LocalPlayer()
    if not IsValid(Player) or not Player:Alive() then return end
    local Jobrank = Player:GetJobRank()
    local Job = Player:GetJobRankTableID()
    local JobRankTbl = JobRanks[Job]
    if not (Jobrank > 0 and JobRankTbl and JBR_OwnData[Job]) then return end

    local fNow = RealTime()
    if iDerniereTable == Job and iDernierRang and Jobrank > iDernierRang then
        fPromotion = fNow
        surface.PlaySound("garrysmod/save_load4.wav")
    end
    iDernierRang, iDerniereTable = Jobrank, Job

    -- progression vers le grade suivant
    local bMax = Jobrank >= JobRankTbl.MaxJobRank
    local bManuel = not bMax and (JobRankTbl.DisableProgression or JobRankTbl.DisableTimeProgression
        or (JobRankTbl.RankDisableProgression and JobRankTbl.RankDisableProgression[Jobrank + 1]))
    local fFrac, fReste = 1, 0
    if not bMax then
        local fJoue = JBR_OwnData[Job] or 0
        local fDebut = JobRankTbl.ReqRanks[Jobrank] or 0
        local fFin = JobRankTbl.ReqRanks[Jobrank + 1] or fDebut
        fFrac = math.Clamp((fJoue - fDebut) / math.max(fFin - fDebut, 1), 0, 1)
        fReste = fFin - fJoue
    end

    -- mise en page : une ligne
    local sw, sh = ScrW(), ScrH()
    local fPromo = math.Clamp(1 - (fNow - fPromotion) / 5, 0, 1)
    local sGrade = Player:GetJobRankName()
    local sRang = Jobrank .. "/" .. JobRankTbl.MaxJobRank
    local sSuiv, sTemps
    if bMax then
        sSuiv = "Grade maximum"
    elseif bManuel then
        sSuiv, sTemps = JobRankTbl.NameRanks[Jobrank + 1] or "", "sur promotion"
    else
        sSuiv, sTemps = JobRankTbl.NameRanks[Jobrank + 1] or "", "dans " .. Duree(fReste)
    end
    local sPromo = fPromo > 0 and "PROMOTION !" or nil
    local fGrade, fRang, fSuiv = Police("Bold", 17), Police("Bold", 13), Police("Bold", 15)
    local wPromo = sPromo and (E.Largeur(sPromo, fGrade) + X(10)) or 0
    local wGrade, wRang, wSuiv = E.Largeur(sGrade, fGrade), E.Largeur(sRang, fRang), E.Largeur(sSuiv, fSuiv)
    local wTemps = sTemps and (E.Largeur(sTemps, fSuiv) + X(6)) or 0
    local wBarre, hBarre = X(70), math.max(3, X(4))
    local wTrait, h = math.max(3, X(3)), X(24)
    local w = wTrait + X(10) + wPromo + wGrade + X(7) + wRang + (bMax and 0 or (X(14) + wBarre)) + X(14) + wSuiv + wTemps

    local x = math.Round(math.Clamp((sw - w) * (JRConf.UIW / 100), X(10), sw - w - X(10)))
    local y
    if JRConf.UIH >= 100 then
        y = E.Pile("bc", "grade", 1, h)
    else
        y = math.Round(math.Clamp((sh - h - X(18)) * (JRConf.UIH / 100), X(10), sh - h - X(18)))
    end
    local cy = y + h / 2
    local cAccent = bMax and K.Vert or K.Ambre

    -- le trait clignote pendant une promotion
    E.Trait(x, y, h, cAccent, fPromo > 0 and (0.45 + 0.55 * math.abs(math.sin(fNow * 6))) or 1)
    x = x + wTrait + X(10)
    if sPromo then
        E.Texte(sPromo, fGrade, x, cy, K.Ambre)
        x = x + wPromo
    end
    E.Texte(sGrade, fGrade, x, cy, K.Texte)
    x = x + wGrade + X(7)
    E.Texte(sRang, fRang, x, cy + X(1), E.cGris)
    x = x + wRang + X(14)
    if not bMax then
        E.Barre(x, cy - hBarre / 2, wBarre, hBarre, fFrac, Melange(K.Ambre, K.Rose, fFrac))
        x = x + wBarre + X(14)
    end
    E.Texte(sSuiv, fSuiv, x, cy, bMax and K.Vert or E.cGris)
    if sTemps then E.Texte(sTemps, fSuiv, x + wSuiv + X(6), cy, K.Ambre) end
end)
end

//Recommend moving this piece of code over to cl_hud.lua
//If you don't know how, contact me and I'll help out
//it's the code that draws Jobrank Name
local plyMeta = FindMetaTable("Player")

local colors = {}
colors.black = Color(0, 0, 0, 255)
colors.blue = Color(0, 0, 255, 255)
colors.brightred = Color(200, 30, 30, 255)
colors.darkred = Color(0, 0, 70, 100)
colors.darkblack = Color(0, 0, 0, 200)
colors.gray1 = Color(0, 0, 0, 155)
colors.gray2 = Color(51, 58, 51,100)
colors.red = Color(255, 0, 0, 255)
colors.white = Color(255, 255, 255, 255)
colors.white1 = Color(255, 255, 255, 200)

local Page = Material("icon16/page_white_text.png")

plyMeta.drawPlayerInfo = function(self)
    local pos = self:EyePos()

    pos.z = pos.z + 10 -- The position we want is a bit above the position of the eyes
    pos = pos:ToScreen()
    if not self:getDarkRPVar("wanted") then
        -- Move the text up a few pixels to compensate for the height of the text
        pos.y = pos.y - 50
    end

	local Jobrank = self:GetJobRank()
	local plyTeam = self:Team()

    if GAMEMODE.Config.showname then
        -- Skin BAC porte : ni prefixe de grade ni icone de grade (voir sh_jobranks.lua)
        local bMasque = self:JBR_GradeMasque()
        local nick  = bMasque and self:JBR_NomSansGrade() or self:Nick()

		draw.DrawNonParsedText(nick, "DarkRPHUD2", pos.x + 1, pos.y + 1, colors.black, 1)
		draw.DrawNonParsedText(nick, "DarkRPHUD2", pos.x, pos.y, RPExtraTeams[plyTeam] and RPExtraTeams[plyTeam].color or team.GetColor(plyTeam) , 1)

	    local IconMaterial = not bMasque and self:GetJobRankIcon()
	    if IconMaterial then
			surface.SetFont("DarkRPHUD2")
			local TW, TH = surface.GetTextSize(nick)
			surface.SetMaterial(IconMaterial)
			surface.SetDrawColor(255,255,255,255)
			surface.DrawTexturedRect(pos.x - TW/2 - 17, pos.y, 16, 16)
	    end
	end

    if GAMEMODE.Config.showhealth then
        local health = DarkRP.getPhrase("health", self:Health())
        draw.DrawNonParsedText(health, "DarkRPHUD2", pos.x + 1, pos.y + 21, colors.black, 1)
        draw.DrawNonParsedText(health, "DarkRPHUD2", pos.x, pos.y + 20, colors.white1, 1)
    end

    -- le "job" DarkRP contient le nom du grade (ShowJobType = 2) : cache aussi en BAC
    if GAMEMODE.Config.showjob and not self:JBR_GradeMasque() then
        local teamname = self:getDarkRPVar("job") or team.GetName(self:Team())
		draw.DrawNonParsedText(teamname, "DarkRPHUD2", pos.x + 1, pos.y + 41, colors.black, 1)
		draw.DrawNonParsedText(teamname, "DarkRPHUD2", pos.x, pos.y + 40, colors.white1, 1)
    end

    if self:getDarkRPVar("HasGunlicense") then
        surface.SetMaterial(Page)
        surface.SetDrawColor(255,255,255,255)
        surface.DrawTexturedRect(pos.x-16, pos.y + 60, 32, 32)
    end
end

-- Vocal : le panneau du jeu de base (nom de celui qui parle) affiche Nick(), donc le grade.
-- En tenue BAC on y remet le nom sans grade (voir sh_jobranks.lua). Setup ET Think, car le
-- panneau rafraichit son texte a chaque frame.
local function JBR_PatchVoiceNotify()
    local tPanel = vgui.GetControlTable("VoiceNotify")
    if not tPanel or tPanel.JBR_NomBAC then return end
    tPanel.JBR_NomBAC = true

    local function NomSansGrade(pnl)
        local ply = pnl.ply
        if IsValid(ply) and IsValid(pnl.LabelName) and ply:JBR_GradeMasque() then
            local sNom = ply:JBR_NomSansGrade()
            if pnl.LabelName:GetText() ~= sNom then pnl.LabelName:SetText(sNom) end
        end
    end

    -- Setup(ply, playerIndex) depuis la maj GMod : on fait suivre TOUS les arguments, sinon
    -- plyIndex reste nil -> erreur "Unknown Player" .. nil quand le joueur n'est plus valide.
    local fcSetup, fcThink = tPanel.Setup, tPanel.Think
    function tPanel:Setup(ply, ...)
        if fcSetup then fcSetup(self, ply, ...) end
        NomSansGrade(self)
    end
    function tPanel:Think(...)
        if fcThink then fcThink(self, ...) end
        NomSansGrade(self)
    end
end
JBR_PatchVoiceNotify()
hook.Add("InitPostEntity", "JBR_TenueBAC_Vocal", JBR_PatchVoiceNotify)

