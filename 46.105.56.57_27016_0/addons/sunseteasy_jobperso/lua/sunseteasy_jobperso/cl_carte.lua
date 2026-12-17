-- oink.industries
-- lua source: addons/sunseteasy_jobperso/lua/sunseteasy_jobperso/cl_carte.lua
--[[
    Job perso : la carte pro (arme weapon_sunseteasy_carte_pro).
    Même carte en main que la carte de police, dont on reprend le placement et le fond
    (addon sunseteasy_cartepolice). Ici, seulement ce qu'il y a écrit dessus.
]]--

local J = SunsetJobPerso
local W, H = 600, 378

local cTexte, cGris, cGris2 = Color(238, 240, 255), Color(154, 160, 195), Color(98, 104, 138)
local cFond, cOrange, cJaune, cSombre = Color(17, 21, 44), Color(255, 122, 72), Color(255, 177, 85), Color(30, 18, 14)

local Carte = {}
J.Carte = setmetatable(Carte, { __index = function(_, k) return SunsetCartePolice and SunsetCartePolice[k] end })

-- Photo de profil Steam, peinte à la main
local tPhotos = {}
local function Photo(p)
    local v = tPhotos[p]
    if not IsValid(v) then
        v = vgui.Create("AvatarImage")
        v:SetPlayer(p, 184)
        v:SetPaintedManually(true)
        tPhotos[p] = v
    end
    return v
end
timer.Create("SunsetJobPerso:Photos", 30, 0, function()
    for p, v in pairs(tPhotos) do
        if not IsValid(p) then v:Remove() tPhotos[p] = nil end
    end
end)

local function Ecrire(s, sGraisse, iTaille, x, y, c, iMax, iAlign)
    local f = Sunset:Font3D2D(sGraisse, iTaille)
    if iMax then s = SunsetUI.Ellipsis(s, f, iMax) end
    draw.SimpleText(s, f, x, y, c, iAlign or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function Carte:DessinerCarte(p, bDos, mFond)
    if mFond then
        surface.SetMaterial(mFond)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, W, H)
    else
        draw.RoundedBox(28, 0, 0, W, H, cFond)
    end
    local j = J.JobDe(p)
    local sMetier = j and j.nom or p.getDarkRPVar and p:getDarkRPVar("job") or "Sans métier"
    if bDos then
        Ecrire(sMetier, "Bold", 46, W / 2, H / 2 - 16, cTexte, W - 90, TEXT_ALIGN_CENTER)
        Ecrire("Sunset EasyRP  ·  carte professionnelle", "Medium", 20, W / 2, H / 2 + 34, cGris, nil, TEXT_ALIGN_CENTER)
        return
    end

    Ecrire("SUNSET EASYRP", "SemiBold", 22, 36, 40, cGris)
    Ecrire("Carte professionnelle", "Bold", 36, 34, 78, cTexte)

    local x, y, r = 104, 200, 66
    SunsetUI.Disc(x, y, r, cOrange)
    SunsetUI.Disc(x, y, r - 5, cFond)
    r = r - 9
    SunsetUI.ClipBegin(r, x - r, y - r, r * 2, r * 2)
    local v = Photo(p)
    v:SetPos(x - r, y - r)
    v:SetSize(r * 2, r * 2)
    v:PaintManual()
    SunsetUI.ClipEnd()

    local tx = 200
    local sNom = p.getDarkRPVar and p:getDarkRPVar("rpname") or ""
    Ecrire("TITULAIRE", "SemiBold", 20, tx, 164, cGris2)
    Ecrire(sNom ~= "" and sNom or p:Nick(), "Bold", 38, tx, 200, cTexte, W - tx - 36)
    if j and j.desc ~= "" then Ecrire(j.desc, "Medium", 20, tx, 238, cGris, W - tx - 36) end

    draw.RoundedBox(29, 36, 292, W - 72, 58, cJaune)
    Ecrire(sMetier, "Bold", 30, W / 2, 321, cSombre, W - 130, TEXT_ALIGN_CENTER)
end

-- Dans la main des autres joueurs, tendue vers celui qui est en face
local function EnMain(p)
    local iOs = p:LookupBone("ValveBiped.Bip01_R_Hand")
    local vMain = iOs and p:GetBonePosition(iOs)
    if not vMain then return end
    local a = Angle(0, p:EyeAngles().y, 0)
    local vAvant, vDroite = a:Forward(), a:Right()
    J.Carte:CarteDansLEspace(p, vMain + vAvant * 4.5 - vDroite * 4 + a:Up() * 3.4, vAvant, -vDroite, 7.2)
end

hook.Add("PostDrawTranslucentRenderables", "SunsetJobPerso:Carte", function(bProfondeur, bCiel)
    if bProfondeur or bCiel or not SunsetCartePolice then return end
    local ply = LocalPlayer()
    for _, p in player.Iterator() do
        local w = p:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == "weapon_sunseteasy_carte_pro" and p:Alive() and not p:GetNoDraw() and not p:IsDormant()
            and (p ~= ply or ply:ShouldDrawLocalPlayer()) and p:GetPos():DistToSqr(ply:GetPos()) < 600 * 600 then
            EnMain(p)
        end
    end
end)

