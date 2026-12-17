-- oink.industries
-- lua source: addons/sunseteasy_villa/lua/sunseteasy_villa/sh_conso.lua
--[[
    Villa sur l'île : se servir au bar et dans le frigo. On reçoit un SWEP (lua/weapons/sunset_villa_conso.lua) à boire ou à manger,
    tenu en main comme une arme : il est donc caché avec le joueur pour les autres groupes. Il disparaît une fois fini ou en sortant.
    Ajouter un produit = une ligne ici + sa forme dans _outils/qg_dubai/conso.py (même ordre).
]]
local V = SunsetVilla
V.ClasseConso = "sunset_villa_conso"

-- boire : se boit, sinon se mange. n : nombre de gorgées ou de bouchées. faim : points de faim rendus en tout. ivre : ivresse du verre entier, 1 = trou noir (en moins : fait redescendre). bar, frigo : où on le trouve
V.Consos = {
    { id = "jus", nom = "Jus d'orange", boire = true, n = 4, faim = 15, bar = true, frigo = true },
    { id = "biere", nom = "Bière", boire = true, n = 5, faim = 10, ivre = .3, bar = true, frigo = true },
    { id = "cocktail", nom = "Cocktail", boire = true, n = 4, faim = 10, ivre = .4, bar = true },
    { id = "eau", nom = "Eau fraîche", boire = true, n = 4, faim = 5, ivre = -.15, bar = true, frigo = true },
    { id = "cafe", nom = "Café", boire = true, n = 3, faim = 5, ivre = -.25, bar = true, frigo = true },
    { id = "burger", nom = "Burger", n = 4, faim = 60, frigo = true },
    { id = "pizza", nom = "Part de pizza", n = 3, faim = 40, frigo = true },
    { id = "croissant", nom = "Croissant", n = 3, faim = 25, bar = true, frigo = true },
    { id = "donut", nom = "Donut", n = 3, faim = 25, frigo = true },
}
V.ConsoParId = {}
for i, c in ipairs(V.Consos) do c.i = i V.ConsoParId[c.id] = c end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Conso")

-- Dans un QG, seules les armes de cette liste peuvent être tenues : le produit en fait partie
local function permettre()
    local C = SunsetQG and SunsetQG.Config
    if C and C.Armes then C.Armes[V.ClasseConso] = true end
end
permettre()
hook.Add("InitPostEntity", "SunsetVilla.Conso", permettre)

function V.Ouvrir.bar(ply) ply.VillaLieu = "bar" V.Menu(ply, "conso", "bar") end
function V.Ouvrir.cuisine(ply) ply.VillaLieu = "frigo" V.Menu(ply, "conso", "frigo") end

function V.Servir(ply, id)
    local c = V.ConsoParId[id]
    if not c then return false end
    permettre()
    local w = ply:GetWeapon(V.ClasseConso)
    if not IsValid(w) then w = ply:Give(V.ClasseConso, true) end
    if not IsValid(w) then return false end
    w:Remplir(c.i)
    ply:SelectWeapon(V.ClasseConso)
    return true
end

-- Un peu de faim en moins à chaque bouchée (jauge du serveur), rien si le serveur n'a pas de faim
function V.Nourrir(ply, n)
    if not ply.getDarkRPVar or not ply.setSelfDarkRPVar then return end
    local e = ply:getDarkRPVar("Energy")
    if e then ply:setSelfDarkRPVar("Energy", math.Clamp(e + n, 0, 100)) end
end

local LIEUX = { bar = Vector(584, -349, 48), frigo = Vector(268, 300, 60) }
net.Receive("SunsetVilla.Conso", function(_, ply)
    local id, t = net.ReadString(), CurTime()
    local c, lieu, d = V.ConsoParId[id], ply.VillaLieu, V.Decor()
    if (ply.VillaConso or 0) > t or not c or not lieu or not c[lieu] or not d or not V.PeutMedia(ply) or ply:InVehicle() then return end
    if (ply:GetPos() - d:GetPos()):DistToSqr(LIEUX[lieu]) > 48400 then return end
    ply.VillaConso = t + .8
    V.Servir(ply, id)
end)

local function reprendre(ply)
    if IsValid(ply) and ply:HasWeapon(V.ClasseConso) then ply:StripWeapon(V.ClasseConso) end
end
hook.Add("SunsetVilla.Sort", "SunsetVilla.Conso", reprendre)
timer.Create("SunsetVilla.Conso", 3, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not V.Presents[ply] then reprendre(ply) end
    end
end)
-- Ni lâché, ni ramassé, ni rangé dans l'inventaire
hook.Add("canDropWeapon", "SunsetVilla.Conso", function(_, w) if IsValid(w) and w:GetClass() == V.ClasseConso then return false end end)

