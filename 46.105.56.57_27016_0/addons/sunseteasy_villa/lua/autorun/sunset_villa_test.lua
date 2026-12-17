-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/autorun/sunset_villa_test.lua
--[[
    Villa sur l'île (QG du job perso) : la pose, les lieux et la commande !villa.
    Dans le chat :   !villa            pose la villa et t'emmène à l'entrée
                     !villa <lieu>     t'emmène ailleurs : entree, salon, cuisine, reunion, bureau, piscine, feu, jacuzzi, spa, plage,
                                       mezzanine, suite, bain, jeux, chambre, toit, sauna, sono, tele
                     !villa sortir     te ramène où tu étais
                     !villa retirer    enlève la villa
    En console, pareil avec : villa_test <lieu>
    Réservé au solo et aux superadmins. Rien n'est posé tout seul au démarrage : taper !villa.
]]
AddCSLuaFile()

SunsetVilla = SunsetVilla or {}
local V = SunsetVilla

V.Dossier = "models/sunseteasy/qg_villa/"
V.Mer = -50 -- hauteur de la mer dans le modèle
-- Tout ce que le QG occupe, rien ne dépasse (1960 x 1740 x 540)
V.Min, V.Max = Vector(-950, -950, -100), Vector(1010, 790, 440)
-- Salle vide en hauteur (celle où est posé le spawn), collée dans le coin sud-ouest. Ailleurs : posée autour du joueur.
V.Places = { rp_rockford_v2b = Vector(-6720, -6208, 4904) }
-- L'ancienne zone GF (props permanents) est construite dans ce même coin. Ce qui se trouve là est caché tant que la villa est posée,
-- et remis en place quand on la retire. Rien n'est supprimé. (Le stand de tir commence à x -3966, le spawn à y 4358.)
V.Coins = { rp_rockford_v2b = { Vector(-7900, -7700, 4650), Vector(-4200, -3700, 6500) } }

-- position dans le modèle, direction du regard (degrés)
V.Lieux = {
    entree = { Vector(0, 712, 4), -90 },
    salon = { Vector(120, 296, 14), -106 },
    piscine = { Vector(-500, -300, 11), -42 },
    feu = { Vector(-645, -330, 8), -90 },
    jacuzzi = { Vector(530, -440, 8), -116 },
    spa = { Vector(640, -450, 9), -60 },
    suite = { Vector(330, 60, 186), -32 },
    mezzanine = { Vector(60, 285, 186), -106 },
    plage = { Vector(-330, -838, -38), 75 },
    cuisine = { Vector(310, 70, 14), 40 },
    reunion = { Vector(-280, 60, 14), 160 },
    bureau = { Vector(-560, 170, 14), -150 },
    jeux = { Vector(-280, 150, 186), 150 },
    chambre = { Vector(-510, 285, 186), -165 },
    bain = { Vector(502, 200, 187), 30 },
    toit = { Vector(-400, 20, 185), 165 },
    sauna = { Vector(776, -368, 8), 90 },
    sono = { Vector(-520, -230, 10), 90 },
    tele = { Vector(60, -30, 14), 12 },
}

if CLIENT then
    local function dans(p, o)
        local a, b = V.Min, V.Max
        local x, y, z = p.x - o.x, p.y - o.y, p.z - o.z
        return x > a.x and x < b.x and y > a.y and y < b.y and z > a.z and z < b.z
    end

    -- L'oeil est dans la villa
    function V.Dedans(ent) return dans(EyePos(), ent:GetPos()) end

    -- Les murs se voient aussi de l'extérieur quand on vole autour en noclip (réglages du staff), sans la mer ni le ciel
    function V.Visible(ent)
        if V.Dedans(ent) then return true end
        local ply = LocalPlayer()
        return IsValid(ply) and ply:GetMoveType() == MOVETYPE_NOCLIP and EyePos():DistToSqr(ent:GetPos()) < 9000000
    end

    -- Dans la villa, on ne dessine ni le ciel ni le brouillard de la map
    local function chezNous()
        local ent, ply = V.Decor(), LocalPlayer()
        return ent ~= nil and IsValid(ply) and dans(ply:EyePos(), ent:GetPos())
    end
    hook.Add("PreDrawSkyBox", "SunsetVilla.Ciel", function()
        if chezNous() then return true end
    end)
    hook.Add("SetupWorldFog", "SunsetVilla.Brouillard", function()
        if not chezNous() then return end
        render.FogMode(MATERIAL_FOG_NONE)
        return true
    end)
    -- Une autre brume (hiver, purge) a pu passer avant : on l'enlève avant de dessiner la villa et les joueurs
    local function sansBrume()
        if chezNous() then render.FogMode(MATERIAL_FOG_NONE) end
    end
    hook.Add("PreDrawOpaqueRenderables", "SunsetVilla.Brouillard", sansBrume)
    hook.Add("PreDrawTranslucentRenderables", "SunsetVilla.Brouillard", sansBrume)
    -- Il fait toujours beau sur l'île : ni neige ni feuilles des saisons (sunseteasy_saisons), même sur la terrasse
    hook.Add("SunsetSaisons.Abrite", "SunsetVilla", function(v)
        local ent = V.Decor()
        if ent and dans(v, ent:GetPos()) then return true end
    end)
    return
end

local function dire(ply, txt)
    if IsValid(ply) then ply:ChatPrint("[Villa] " .. txt) else print("[Villa] " .. txt) end
end

local caches = {} -- ce que la villa a caché : { entité, était visible, était solide }

local function remettre()
    for _, c in ipairs(caches) do
        if IsValid(c[1]) then
            if c[2] then c[1]:SetNoDraw(false) end
            if c[3] then c[1]:SetNotSolid(false) end
        end
    end
    caches = {}
end

local function cacher()
    remettre()
    local coin = V.Coins[game.GetMap()]
    if not coin or game.SinglePlayer() then return end
    local a, b = coin[1], coin[2]
    for _, e in ipairs(ents.FindInBox(a, b)) do
        local p, modele = e:GetPos(), e:GetModel() or ""
        -- le centre de l'objet doit être dans le coin : un grand décor voisin qui déborde n'est pas touché
        if p.x > a.x and p.x < b.x and p.y > a.y and p.y < b.y and p.z > a.z and p.z < b.z and modele ~= "" and not e:IsPlayer() and not e:IsWeapon()
            and not e:IsVehicle() and not e:CreatedByMap() and string.sub(modele, 1, 18) ~= "models/sunseteasy/" then
            local vu, solide = not e:GetNoDraw(), e:IsSolid()
            caches[#caches + 1] = { e, vu, solide }
            if vu then e:SetNoDraw(true) end
            if solide then e:SetNotSolid(true) end
        end
    end
    print("[Villa] " .. #caches .. " objet(s) de l'ancienne zone GF caché(s) tant que la villa est posée")
end

function V.Retirer()
    remettre()
    for _, classe in ipairs({ "sunset_villa", "sunset_villa_vitre", "sunset_villa_decor" }) do
        for _, e in ipairs(ents.FindByClass(classe)) do e:Remove() end
    end
    V.Pos = nil
end

function V.Poser(ply)
    V.Retirer()
    local pieces = V.Pieces
    local pos = V.Places[game.GetMap()]
    if not pos then
        local tr = util.TraceLine({ start = ply:GetPos() + Vector(0, 0, 10), endpos = ply:GetPos() - Vector(0, 0, 5000), filter = ply, mask = MASK_SOLID_BRUSHONLY })
        pos = tr.HitPos - Vector(0, 0, V.Min.z - 4)
    end
    for _, p in ipairs(pieces) do
        local chemin = V.Dossier .. p[1] .. ".mdl"
        if not file.Exists(chemin, "GAME") then return false, "modèle absent : " .. chemin end
        local e = ents.Create(p.classe or "sunset_villa")
        if not IsValid(e) then return false, "impossible de créer le décor (redémarre le jeu)" end
        e.Modele, e.Solide = chemin, p.solide
        e:SetPos(pos)
        e:SetAngles(angle_zero)
        e:Spawn()
        e:Activate()
    end
    V.Pos = pos
    cacher()
    return true
end

function V.Aller(ply, lieu)
    local l = V.Lieux[lieu]
    if not V.Retour or not V.Retour[ply] then
        V.Retour = V.Retour or {}
        V.Retour[ply] = { ply:GetPos(), ply:EyeAngles() }
    end
    if ply:InVehicle() then ply:ExitVehicle() end
    ply:SetPos(V.Pos + l[1])
    ply:SetEyeAngles(Angle(0, l[2], 0))
    ply:SetVelocity(-ply:GetVelocity())
end

local function commande(ply, mot)
    if not IsValid(ply) then return dire(nil, "à lancer depuis le jeu") end
    if not (game.SinglePlayer() or ply:IsSuperAdmin()) then return dire(ply, "réservé aux superadmins.") end
    mot = string.lower(string.Trim(mot or ""))
    if mot == "retirer" or mot == "sortir" then
        local r = V.Retour and V.Retour[ply]
        if r then ply:SetPos(r[1]) ply:SetEyeAngles(r[2]) V.Retour[ply] = nil end
        if mot == "retirer" then V.Retirer() end
        return
    end
    if mot == "" then mot = "entree" end
    if not V.Lieux[mot] then return dire(ply, "lieux : " .. table.concat(table.GetKeys(V.Lieux), ", ") .. ", sortir, retirer") end
    if not V.Pos or #ents.FindByClass("sunset_villa") == 0 then
        local ok, err = V.Poser(ply)
        if not ok then V.Retirer() return dire(ply, err) end
    end
    V.Aller(ply, mot)
    if mot == "entree" then dire(ply, "lieux : !villa salon, cuisine, reunion, bureau, piscine, feu, jacuzzi, spa, plage, mezzanine, suite, bain, jeux, chambre, toit, sauna, sono, tele. Retour : !villa sortir. Touche E sur l'eau, les feux, la fontaine et les douches.") end
end

concommand.Add("villa_test", function(ply, _, args) commande(ply, args[1]) end)
hook.Add("PlayerSay", "SunsetVilla.Chat", function(ply, txt)
    local mot = string.match(string.lower(txt), "^[!/]villa%s*(.*)$")
    if mot then commande(ply, mot) return "" end
end)

-- Morceaux posés par le serveur (liste écrite par installer_test.py ; la mer, le ciel et les bassins sont ajoutés par les entités)
V.Pieces = {
    { "qg_villa_villa", solide = true },
    { "qg_villa_jardin", solide = true },
    { "qg_villa_deco", solide = true },
    { "qg_villa_vitres", classe = "sunset_villa_vitre" },
    { "qg_villa_mur", classe = "sunset_villa_decor" },
}

