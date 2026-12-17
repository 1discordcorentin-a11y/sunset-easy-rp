-- oink.industries
-- lua source: addons/sunseteasy_tags/lua/sunseteasy_tags/sh_tags.lua
--[[
    SunsetEasyRP - Tags : partage (catalogue, placement, reseau)
]]--

local T = SunsetTags
local C = T.Config

T.NET = {
    Poser = "SunsetTags_Poser",     -- client -> serveur : taguer (id du sticker), le serveur fait sa propre trace
    Sync = "SunsetTags_Sync",       -- client -> serveur : liste complete a l'arrivee en jeu
    Menu = "SunsetTags_Menu",       -- client -> serveur : grille ouverte (annule la reddition sur T)
    Acheter = "SunsetTags_Acheter", -- client -> serveur : debloquer un tag (id du sticker)
    Etat = "SunsetTags_Etat",       -- serveur -> joueur : tags debloques + delai restant
    Ajout = "SunsetTags_Ajout",     -- serveur -> clients : nouveaux tags
    Retrait = "SunsetTags_Retrait", -- serveur -> clients : tags effaces
    Vider = "SunsetTags_Vider",     -- serveur -> clients : plus aucun tag
    Msg = "SunsetTags_Msg"          -- serveur -> joueur : resultat d'une action
}

--[[----------------------------------------------------------------------
    Catalogue : les stickers d'armes (tfa_sunset_stickers.lua). TFA se
    charge apres cet addon : on le lit a la demande, jamais au chargement.
------------------------------------------------------------------------]]
function T.Stickers()
    local S = TFA and TFA.Sunset
    return S and S.StickerList or {}
end

function T.Sticker(id)
    local S = TFA and TFA.Sunset
    return isstring(id) and S and S.StickerById and S.StickerById[id] or nil
end

--[[----------------------------------------------------------------------
    Placement : le meme calcul cote client (retour immediat) et cote serveur
    (seul a faire foi).
------------------------------------------------------------------------]]
local WORLD_UP = Vector(0, 0, 1)

-- Repere du tag. n : normale de la surface, eyeUp : haut de l'ecran du joueur.
-- Renvoie u (haut de l'image) et r (droite de l'image vue de face).
--  * mur : l'image reste droite (haut = haut du monde) ;
--  * sol / plafond : l'image est lisible depuis l'endroit ou se tient le joueur.
function T.Repere(n, eyeUp)
    local u

    if math.abs(n.z) < 0.7 then
        u = WORLD_UP - n * n.z
    else
        u = eyeUp - n * n:Dot(eyeUp)

        if u:LengthSqr() < 1e-4 then
            u = Vector(1, 0, 0) - n * n.x
        end
    end

    u:Normalize()
    return u, u:Cross(n)
end

local function SurfaceInterdite(tr)
    if tr.HitSky or tr.HitNoDraw then return true end
    if bit.band(tr.SurfaceFlags or 0, SURF_NODECALS or 8192) ~= 0 then return true end

    -- brosses outils (murs invisibles, clips...)
    return string.sub(string.upper(tr.HitTexture or ""), 1, 6) == "TOOLS/"
end

local COINS = { { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } }

-- Renvoie pos, n, u (point vise, normale, haut de l'image) ou nil, raison
function T.Placement(ply)
    local start = ply:GetShootPos()
    local ang = ply:EyeAngles()

    local tr = util.TraceLine({
        start = start,
        endpos = start + ang:Forward() * C.Distance,
        filter = ply,
        mask = MASK_SOLID
    })

    if not tr.Hit then
        return nil, "Approche-toi d'un mur ou du sol."
    end

    if not tr.HitWorld then
        return nil, "Tu ne peux taguer que sur la map (pas sur un objet)."
    end

    if SurfaceInterdite(tr) then
        return nil, "Impossible de taguer ici."
    end

    local n = tr.HitNormal
    local u, r = T.Repere(n, Angle(ang.p, ang.y, 0):Up())

    -- les 4 coins doivent etre sur la meme surface : pas de tag a moitie dans
    -- le vide au bord d'un mur, ni a moitie dans un mur au pied d'un autre
    local h = C.Taille * 0.45

    for _, k in ipairs(COINS) do
        local c = tr.HitPos + r * (k[1] * h) + u * (k[2] * h)

        local tc = util.TraceLine({
            start = c + n * 3,
            endpos = c - n * 4,
            mask = MASK_SOLID_BRUSHONLY
        })

        if tc.StartSolid or not tc.Hit or tc.HitNormal:Dot(n) < 0.8 or SurfaceInterdite(tc) then
            return nil, "Pas assez de place ici."
        end
    end

    return tr.HitPos, n, u
end

--[[----------------------------------------------------------------------
    Reseau : un tag = { id, s (sticker), pos, n (normale), u (haut), t (taille),
    fin (CurTime de disparition, nil = jamais) }. La fin part en secondes
    restantes (horloges client / serveur pas forcement identiques).
------------------------------------------------------------------------]]
local function EcrireVec(v)
    net.WriteFloat(v.x)
    net.WriteFloat(v.y)
    net.WriteFloat(v.z)
end

local function LireVec()
    return Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
end

function T.EcrireTag(tag)
    net.WriteUInt(tag.id, 16)
    net.WriteString(tag.s)
    EcrireVec(tag.pos)
    EcrireVec(tag.n)
    EcrireVec(tag.u)
    net.WriteUInt(tag.t, 8)
    -- 0 = sans fin
    net.WriteUInt(tag.fin and math.Clamp(math.ceil(tag.fin - CurTime()), 1, 65535) or 0, 16)
end

function T.LireTag()
    local tag = {
        id = net.ReadUInt(16),
        s = net.ReadString(),
        pos = LireVec(),
        n = LireVec(),
        u = LireVec(),
        t = net.ReadUInt(8)
    }

    local restant = net.ReadUInt(16)
    tag.fin = restant > 0 and (CurTime() + restant) or nil

    return tag
end

