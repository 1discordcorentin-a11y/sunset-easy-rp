-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/object_types/title_code/text/cl_text.lua
local OBJECT_TYPE = {}
OBJECT_TYPE.Name = ashop.L('TextClass')
OBJECT_TYPE.UniqueIdentifier = "TitleText"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:Dock(FILL)
    circleParent:SetMouseInputEnabled(false)

    local t = {}
    local str = item.metadata[1]
    
    for i = 1, string.len(str) do
        t[i] = utf8.sub(str, i, i )
    end

    function circleParent:Paint(w, h)
        //surface.SetDrawColor(ashop.rarity[item.rarity])
        //surface.SetMaterial(circle)
        //surface.DrawTexturedRect(w*0.1, h*0.1, w*0.8, h*0.8)

        ashop.DrawTitle(t, color_white, nil, w/2, h/2, item.metadata[1], TEXT_ALIGN_CENTER)
    end
end

function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    local t = {}

    for i = 1, string.len(item.metadata[1]) do
        t[i] = utf8.sub( item.metadata[1], i, i )
    end

    ply.ashop_splittedTitle = t
    ply.ashop_title = item.metadata[1]
end

function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalRemove(ply)
    OBJECT_TYPE.OnRemove(ply)
end

function OBJECT_TYPE.OnLocalFPDraw(ply)
end

function OBJECT_TYPE.OnRemove(ply)
    ply.ashop_splittedTitle = nil
    ply.ashop_title = nil
end

local function drawTitle(ply, font, fontHeight)
    if ply.ashop_splittedTitle then
        ashop.DrawTitle(ply.ashop_splittedTitle, ply.ashop_titlecolor, ply.ashop_titlestyle, 0, -fontHeight*1.25, ply.ashop_title, nil, font)
    end
end

local offset = Vector( 0, 0, 75 )
local offsetHead = Vector(0, 0, 15)
local angHead = Angle( 0, 0, 90 )

local drawTbl = {}
// SUNSET PERF 29/10/2026 : capture client du 28/10 (~90 joueurs) : AShop:DrawTitle 492 Ko/s et ashop_draw 556 Ko/s.
// drawTbl etait recree 2 fois par image (passage du skybox puis du monde) et chaque titre a moins de 300 u
// ajoutait une table neuve {pos, ang, ply, police, 18}. La liste est maintenant videe sur place et ses entrees
// sont reprises d'une image a l'autre (drawPool). Memes titres, meme ordre, memes valeurs.
local drawPool = {}

hook.Add("PostDrawTranslucentRenderables", "AShop:DrawTitle", function()
    for k, v in ipairs(drawTbl) do
        cam.Start3D2D( v[1], v[2], 0.05 )
            drawTitle(v[3], v[4], v[5])
        cam.End3D2D()
    end

    for k = #drawTbl, 1, -1 do
        drawTbl[k] = nil
    end
end)

local function addDraw(pos, ang, ply, font, fontHeight)
    local n = #drawTbl + 1
    local e = drawPool[n]
    if !e then
        e = {}
        drawPool[n] = e
    end

    e[1], e[2], e[3], e[4], e[5] = pos, ang, ply, font, fontHeight
    drawTbl[n] = e
end

local addVec = Vector(0, 0, ashop.Config.TitleVerticalPosAdd or 0)

// SUNSET PERF 28/10/2026 : capture client du 28/10 (65-70 joueurs) : ashop_draw (PostPlayerDraw) 0,291 ms
// et 446 Ko/s. Pour chaque joueur avec un titre : 2 Vector pour la distance, et 13 objets s'il est a moins
// de 300 u. La position du joueur local et l'angle de vue (EyeAngles, vehicule) ne changent pas pendant
// une image : lus une fois par image. Les additions se font sur le Vector neuf de GetPos/GetBonePosition
// (memes operations, meme ordre) : memes positions et angles qu'avant.
local titleFrame, titleLocalPos
local titleAngFrame, titleAngY

function OBJECT_TYPE.OnPostPlayerDraw(ply, plyItem, item, inModelPanel)
    if inModelPanel then
        cam.Start2D()
            cam.IgnoreZ(true)

            ashop.DrawTitle(ply.ashop_splittedTitle, ply.ashop_titlecolor, ply.ashop_titlestyle, ScrW()/2, ScrH()*0.15, item.metadata[1])
            cam.IgnoreZ(false)
        cam.End2D()
    elseif hook.Run("ashop_OverrideTitleDrawingCam", ply, plyItem, item, inModelPanel) then
        return
    else
        local l = LocalPlayer()
        local frame = FrameNumber()
        if titleFrame ~= frame then
            titleFrame = frame
            titleLocalPos = l:GetPos()
        end

        local pos = ply:GetPos()
        if ( titleLocalPos:DistToSqr( pos ) > 300 * 300 ) then return end

        if titleAngFrame ~= frame then
            titleAngFrame = frame

            local ang = l:EyeAngles()
            if l:InVehicle() then
                ang = l:GetVehicle():LocalToWorldAngles( l:EyeAngles() )
            end

            ang:RotateAroundAxis( ang:Forward(), 90 )
            ang:RotateAroundAxis( ang:Right(), 90 )

            titleAngY = ang.y
        end

        local targethead = ply:LookupBone("ValveBiped.Bip01_Head1")
        if isnumber(targethead) then
            pos = ply:GetBonePosition(targethead)
            pos:Add(offsetHead)
        else
            pos:Add(offset)
        end

        angHead.y = titleAngY

        if Flux then
            addDraw(pos + Vector(0, 0, 0.5), angHead, ply, "ashop_3D2D_" .. ashop.Config.FontSizeTitle, 18)
        else
            pos:Add(addVec)
            addDraw(pos, angHead, ply, "ashop_3D2D_" .. ashop.Config.FontSizeTitle, 18)
        end
    end
end

hook.Add('ahud_afterSHUDDraw', "AShopDrawTitle", drawTitle)

ashop.RegisterObjectType(OBJECT_TYPE)
