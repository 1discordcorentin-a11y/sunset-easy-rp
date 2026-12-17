-- oink.industries
-- lua source: addons/gms_police/lua/realistic_police/client/cl_rpt_main.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

local PrechargerPolicesPlaques -- (defini plus bas)

-- Information of the License Plate Position
net.Receive("RealisticPolice:SendInformation", function()
    RPTInformationVehicle = {}
    local Number = net.ReadInt(32)
    local RPTInformationDecompress = util.Decompress(net.ReadData(Number)) or ""
    local RPTTable = util.JSONToTable(RPTInformationDecompress)

    RPTInformationVehicle = Realistic_Police.BaseVehicles

    if istable(util.JSONToTable(RPTInformationDecompress)) then
        table.Merge(RPTInformationVehicle, util.JSONToTable(RPTInformationDecompress))
    end

    -- SUNSET PERF 30/10/2026 : polices des plaques creees a l'avance (voir PrechargerPolicesPlaques)
    timer.Simple(1, function() if PrechargerPolicesPlaques then PrechargerPolicesPlaques() end end)
end )

local FontTable = {}
-- SUNSET PERF 29/10/2026 : appele 2 a 4 fois par plaque et par image : table.HasValue sur FontTable + 2
-- concatenations a chaque fois. Le nom est garde par taille une fois la police dans FontTable (qui ne
-- fait que grandir) : meme nom renvoye, meme creation de police la premiere fois.
local tFontNom = {}
function Realistic_Police.Fonts(SizeId, fontName)
    local iTaille = math.Round( SizeId, 0 )
    local sNom = tFontNom[iTaille]
    if sNom then return sNom end
    if table.HasValue(FontTable, "rpt_generate"..iTaille) then
        if iTaille == iTaille then tFontNom[iTaille] = "rpt_generate"..iTaille end
        return "rpt_generate"..iTaille
    end
    local succ, err = pcall(function() 
        local font = "License Plate"
        if isstring(fontName) then
            font = fontName
        end

        surface.CreateFont("rpt_generate"..math.Round( SizeId, 0 ), {
            font = font, 
            size = math.Round( SizeId, 0 ), 
            weight = 800,
            antialias = true,
            extended = true, 
        })
        table.insert(FontTable, "rpt_generate"..math.Round( SizeId, 0 ))
    end)
    return succ and "rpt_generate"..math.Round( SizeId, 0 ) or "rpt_notify_24"
end

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : en arrivant en ville (teleporteur du spawn),
-- RPT:LicensePlateD a pris 143 ms dans une image : chaque taille de plaque cree sa police
-- (surface.CreateFont, lent) au premier dessin, et plusieurs tailles arrivaient ensemble. Les
-- polices de toutes les tailles connues (texte /6, pays /12, departement /13, memes appels que
-- RealisticPolicePlate) sont creees a l'avance, une par image, une fois les plaques recues du
-- serveur. Memes noms, memes polices : le dessin les trouve deja pretes.
PrechargerPolicesPlaques = function()
    if not istable(RPTInformationVehicle) then return end
    local sFontTexte = (Realistic_Police.Lang == "ru" and "DermaDefault" or nil)
    local tA, tVu = {}, {}
    local function ajouter(fTaille, sFont)
        local i = math.Round(fTaille, 0)
        if tVu[i] or tFontNom[i] then return end
        tVu[i] = true
        tA[#tA + 1] = { fTaille, sFont }
    end
    for _, tModele in pairs(RPTInformationVehicle) do
        if istable(tModele) then
            for _, tInfo in pairs(tModele) do
                if istable(tInfo) and isnumber(tInfo.PlateSizeW) then
                    ajouter(tInfo.PlateSizeW / 6, sFontTexte)
                    ajouter(tInfo.PlateSizeW / 12)
                    ajouter(tInfo.PlateSizeW / 13)
                end
            end
        end
    end
    if #tA == 0 then return end
    local i = 0
    timer.Create("RPT:PolicesPlaques", 0, #tA, function()
        i = i + 1
        local t = tA[i]
        if t then Realistic_Police.Fonts(t[1], t[2]) end
    end)
end
if istable(RPTInformationVehicle) then timer.Simple(5, PrechargerPolicesPlaques) end -- lua refresh

-- SUNSET PERF 28/10/2026 : le polygone ne depend que des 4 arguments, toujours les memes (coffre :
-- 0, 0, 50/45, 64 ; curseurs des menus : 1000 segments = 1002 tables) : il est garde par
-- arguments exacts au lieu d'etre refait a chaque image (134 tables par voiture de police proche).
-- surface.DrawPoly ne modifie pas la table. Cache vide au-dela de 64 cercles differents.
local tCercles, nCercles = {}, 0
function Realistic_Police.Circle( x, y, radius, seg )
	local tX = tCercles[x] or {}
	tCercles[x] = tX
	local tY = tX[y] or {}
	tX[y] = tY
	local tR = tY[radius] or {}
	tY[radius] = tR
	local cir = tR[seg]
	if not cir then
		if nCercles >= 64 then
			tCercles, nCercles = {}, 0
			return Realistic_Police.Circle( x, y, radius, seg )
		end
		cir = {}
		table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
		for i = 0, seg do
			local a = math.rad( ( i / seg ) * -360 )
			table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )
		end
		local a = math.rad( 0 )
		table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )
		tR[seg] = cir
		nCercles = nCercles + 1
	end
	surface.DrawPoly( cir )
end

local function CreateNumSlider(id, x, y, panel, min, max)
    local TableSlider = {
        [1] = Realistic_Police.GetSentence("moveX"),
        [2] = Realistic_Police.GetSentence("moveY"),
        [3] = Realistic_Police.GetSentence("moveZ"),
        [4] = Realistic_Police.GetSentence("rotateX"),
        [5] = Realistic_Police.GetSentence("rotateY"),
        [6] = Realistic_Police.GetSentence("rotateZ"),
        [7] = Realistic_Police.GetSentence("width"),
        [8] = Realistic_Police.GetSentence("height"),
    }

    local W,H = ScrW(), ScrH()
    DermaNumSlider = vgui.Create( "DNumSlider", panel )
    DermaNumSlider:SetPos( W*x, H*y  )
    DermaNumSlider:SetSize( W*0.25, H*0.01 )
    DermaNumSlider:SetText( "" )
    DermaNumSlider:SetMin( min )
    DermaNumSlider:SetMax( max )	
    DermaNumSlider:SetDecimals( 0 )
    DermaNumSlider:SetDefaultValue ( 1 )
    function DermaNumSlider.Slider:Paint(w, h)
        surface.SetDrawColor( Realistic_Police.Colors["black13"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    function DermaNumSlider.Slider.Knob:Paint(w, h)
        surface.SetDrawColor( Realistic_Police.Colors["black"] )
	    draw.NoTexture()
	    Realistic_Police.Circle( 0, H*0.007, 8, 1000 )
    end 
    DermaNumSlider.OnValueChanged = function( panel, value )
        if RPTStepID == 2 then 
            RPTPosition[id] = value
        elseif RPTStepID == 3 then 
            RPTPosition2[id] = value
        end 
    end  

    local PosX, PosY = DermaNumSlider:GetPos()
    if id > 0 && id < 4 or id == 7 then 
        local DLabel = vgui.Create( "DLabel", panel )
        DLabel:SetSize(W*0.3, H*0.02)
        DLabel:SetPos( DermaNumSlider:GetWide()*0.052, PosY - H *0.03)
        DLabel:SetText( TableSlider[id] )
        DLabel:SetFont("rpt_font_18")
    elseif id != 7 then 
        local DLabel = vgui.Create( "DLabel", panel )
        DLabel:SetSize(W*0.3, H*0.02)
        DLabel:SetPos( DermaNumSlider:GetWide()*0.66, PosY - H *0.03)
        DLabel:SetText( TableSlider[id] )
        DLabel:SetFont("rpt_font_18")
    end 
end 

function Realistic_Police.Clic()
    surface.PlaySound("rptsound2.mp3")
end 

local function RPTComputerView(ply, pos, angles, fov)
    local view = {}
    view.origin = pos
    view.angles = angles
    view.fov = fov
    view.drawviewer = true
    return view
end

function Realistic_Police.OpenMenu(RPTEntComputer, BoolTablet)
    if IsValid(RPTBaseFrame) then RPTBaseFrame:Remove() end 
    local RpRespX, RpRespY = ScrW(), ScrH()
    
	local RPTAngle = RPTEntComputer:GetAngles() + Angle(-RPTEntComputer:GetAngles().pitch * 2, 180,-RPTEntComputer:GetAngles().roll *2)
	local RPTAng = RPTEntComputer:GetAngles()
	local RPTPos = RPTEntComputer:GetPos() + RPTAng:Up() * 19.5 + RPTAng:Right() * -1 + RPTAng:Forward() * 8
	local RPTStartTime = CurTime()
    
    local RPTValue = 300
    local RPTTarget = 200
    local speed = 40
    local Timer = 1.1 

    local Hours = os.date("%H:%M", os.time())
    hook.Add("CalcView", "RPTCalcView", function(ply, pos, angles, fov) 
        local FOV = 90 
        if not BoolTablet then 
            if RPTInt != 0 then 
                RPTAngleOrigin = LerpVector( math.Clamp(CurTime()-RPTStartTime,0,1), LocalPlayer():EyePos(), RPTPos)
                RPTAngleAngles = LerpAngle( math.Clamp(CurTime()-RPTStartTime,0,1), LocalPlayer():GetAngles(), RPTAngle)
                FOV = 90 
            else 
                RPTAngleOrigin = pos
                RPTAngleAngles = angles
                FOV = fov
            end 
            return RPTComputerView(LocalPlayer(), RPTAngleOrigin, RPTAngleAngles, FOV)
        end 
    end )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
    
    RPTBaseFrame = vgui.Create("DFrame")
	RPTBaseFrame:SetSize(RpRespX, RpRespY)
	RPTBaseFrame:MakePopup()
	RPTBaseFrame:ShowCloseButton(false)
	RPTBaseFrame:SetDraggable(false)
	RPTBaseFrame:SetTitle("")
    LocalPlayer():SetNoDraw(true)
    RPTBaseFrame.Paint = function(self,w,h) 
        if BoolTablet then 
            surface.SetDrawColor( Realistic_Police.Colors["white"] )
            surface.SetMaterial( Realistic_Police.Colors["Material10"] )
            surface.DrawTexturedRect( RpRespX*0.0625, RpRespY*0.025, w*0.865, h*0.89 )
        end 
    end 
    if BoolTablet then 
        Timer = 0 
    end  
    timer.Simple(Timer, function()
        RPTFrame = vgui.Create("DPanel", RPTBaseFrame) 
        RPTFrame:SetSize(RpRespX*0.794, RpRespY*0.793)
        RPTFrame:SetPos(RpRespX*0.1, RpRespY*0.06)
        RPTFrame.Paint = function(self,w,h)
            if not BoolTablet then 
                surface.SetDrawColor( Realistic_Police.Colors["white"] )
                surface.SetMaterial( Realistic_Police.Colors["Material2"] )
                surface.DrawTexturedRect( 0, 0, w, h )
            end 

            surface.SetDrawColor( Realistic_Police.Colors["white200"] )
            surface.SetMaterial( Realistic_Police.Colors["Material3"] )
            surface.DrawTexturedRect( RpRespX*0.015, RpRespY*0.73, w*0.9713, h*0.0555 )
            draw.SimpleText(Hours, "rpt_font_15", RpRespX*0.764, RpRespY*0.738, Realistic_Police.Colors["white"], 1, 0)
        end 

        for k,v in pairs(Realistic_Police.Application) do 
            if k >= 99 then break end 
            local row = math.floor((k - 1)/7)
            local rowmarge = row * RpRespY
            local colum = k - (row * RpRespY*0.02)
            local colmarge = (colum  * 464) - 464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

            local Buttons = vgui.Create("DButton", RPTFrame)
            Buttons:SetSize(RpRespX*0.047,RpRespX*0.047)
            Buttons:SetPos(RpRespX*0.013 + rowmarge, RpRespY*0.092 * colum - RpRespY*0.08)
            Buttons:SetText("")
            Buttons.Paint = function(self,w,h)
                if self:IsHovered() then 
                    RPTValue = Lerp( speed * FrameTime( ), RPTValue, RPTTarget )
                    surface.SetDrawColor( Realistic_Police.Colors["white"].r, Realistic_Police.Colors["white"].g, Realistic_Police.Colors["white"].b, RPTValue )
                    surface.SetMaterial( v.Materials )
                    surface.DrawTexturedRect( 5, 5, w - 15, h - 15  )
                else 
                    surface.SetDrawColor( Realistic_Police.Colors["white"] )
                    surface.SetMaterial( v.Materials )
                    surface.DrawTexturedRect( 5, 5, w - 15, h - 15  )
                end 
            end 
            Buttons.DoClick = function()
                Realistic_Police.Clic()
                if Realistic_Police.OpenComputer[team.GetName(LocalPlayer():Team())] then 
                    v.Function(RPTFrame, RPTEntComputer)
                end 
                if Realistic_Police.HackerJob[team.GetName(LocalPlayer():Team())] && RPTEntComputer:GetNWBool("rpt_hack") or v.Type == "hacker" then 
                    v.Function(RPTFrame, RPTEntComputer)
                elseif not Realistic_Police.OpenComputer[team.GetName(LocalPlayer():Team())] then 
                    RealisticPoliceNotify(Realistic_Police.GetSentence("computerMustBeHacked"))
                end 
            end 

            local DLabel = vgui.Create( "DLabel", RPTFrame )
            DLabel:SetSize(RpRespX*0.08, RpRespY*0.01)
            DLabel:SetPos(-7 + rowmarge, RpRespY*0.092 * colum)
            DLabel:SetText( v.Name )
            DLabel:SetFont("rpt_font_14")
            DLabel:SetContentAlignment(5)
            DLabel:SetTextColor(Realistic_Police.Colors["gray"])
        end 

        local RPTClose = vgui.Create("DButton", RPTFrame)
        RPTClose:SetSize(RpRespX*0.021,RpRespX*0.0199)
        RPTClose:SetPos(RpRespX*0.018, RPTFrame:GetTall()*0.928)
        RPTClose:SetText("")
        RPTClose.DoClick = function()
            RPTBaseFrame:Remove()
            LocalPlayer():SetNoDraw(false)
            Realistic_Police.Clic()
            hook.Remove("CalcView", "RPTCalcView")
            net.Start("RealisticPolice:SecurityCamera")
                net.WriteString("DontShowCamera")
            net.SendToServer()
        end 
        RPTClose.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Police.Colors["white150"] )
            surface.SetMaterial( Realistic_Police.Colors["Material6"] )
            surface.DrawTexturedRect( 0, 0, w, h )
        end 
    end ) 
end

net.Receive("RealisticPolice:SetupVehicle", function()
    if not Realistic_Police.AdminRank[LocalPlayer():GetUserGroup()] then return end 
    local W,H = ScrW(), ScrH()
    local Ent = net.ReadEntity()
    local TableToSave = {}
    
    if IsValid(RPTMain) then RPTMain:Remove() end 
    RPTMain = vgui.Create("DFrame")
    RPTMain:SetSize(W*0.3, H*0.36)
    RPTMain:SetPos(W*0.35, H*0.65)
    RPTMain:SetTitle("")
    RPTMain:ShowCloseButton(false)
    RPTMain.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["black49"] )
        surface.DrawRect( 0, 0, w, h/1.95 )

        surface.SetDrawColor( Realistic_Police.Colors["black49"] )
        surface.DrawRect( 0, h/1.90, w, h/5 )
    end 
    -- Right Sliders
    CreateNumSlider(4, 0.06,0.05, RPTMain,-200, 200)
    CreateNumSlider(5, 0.06, 0.10, RPTMain,-200, 200)
    CreateNumSlider(6, 0.06, 0.15, RPTMain,-200, 200)
    -- Left Sliders 
    CreateNumSlider(1,-0.09,0.05, RPTMain,-100, 100)
    CreateNumSlider(2, -0.09, 0.10, RPTMain,-100, 100)
    CreateNumSlider(3, -0.09, 0.15, RPTMain,-100, 100)
    -- Back Sliders 
    CreateNumSlider(8, 0.06, 0.235, RPTMain, -200, 1000)
    CreateNumSlider(7, -0.09, 0.235, RPTMain, -1200, 1200)

    local Save = vgui.Create("DButton", RPTMain)
    Save:SetSize(W*0.3, H*0.07)
    Save:SetPos(0,RPTMain:GetTall()*0.74)
    Save:SetText(string.upper(Realistic_Police.GetSentence("save")))
    Save:SetFont("rpt_font_18")
    Save:SetTextColor(Realistic_Police.Colors["white200"])
    Save.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["green"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    Save.DoClick = function()
        if not isvector(PosPlate) && not isangle(AngleEnt) then return end 
        local VectorEnt = PosPlate + Vector(RPTPosition[1],RPTPosition[2],RPTPosition[3]) 
        local AngleEnt = AngPlate + Angle(RPTPosition[4],RPTPosition[5],RPTPosition[6])
        local pos = Ent:WorldToLocal(VectorEnt)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        local VectorEnt2 = nil 
        local AngleEnt2 = nil   
        local pos2 = nil
        if isvector(PosPlate2) && isangle(AngPlate2) then 
            VectorEnt2 = PosPlate2 + Vector(RPTPosition2[1],RPTPosition2[2],RPTPosition2[3]) 
            AngleEnt2 = AngPlate2 + Angle(RPTPosition2[4],RPTPosition2[5],RPTPosition2[6])
            pos2 = Ent:WorldToLocal(VectorEnt2)      
        end 

        TableToSave[Ent:GetModel()] = {
            Plate1 = {
                PlateVector = pos, 
                PlateAngle = AngleEnt, 
                PlateSizeW = 1400 + RPTPosition[7],
                PlateSizeH = 400 + RPTPosition[8], 
            },
            Plate2 = {
                PlateVector = pos2, 
                PlateAngle = AngleEnt2, 
                PlateSizeW = 1400 + RPTPosition2[7],
                PlateSizeH = 400 + RPTPosition2[8], 
            },
        }
        if PosPlate2 == nil or AngPlate2 == nil then
            TableToSave[Ent:GetModel()]["Plate2"] = nil 
        end 
    
        net.Start("RealisticPolice:SetupVehicle")
            net.WriteTable(TableToSave)
            net.WriteEntity(Ent)
        net.SendToServer()

        RPTMain:Remove()
        PosPlate = nil 
        RPTToolSetup = false 
        RPTStepID = 1
        VectorEnt2 = nil 
        AngleEnt2 = nil   
        pos2 = nil

        RPTPosition = {}
        RPTPosition2 = {}
        Realistic_Police.Clic()
    end  
end ) 

function Realistic_Police.PoliceTrunk()
    local RespX, RespY = ScrW(), ScrH()
    if IsValid(Frame) then Frame:Remove() end 
    if IsValid(RPTEGhostent) then RPTEGhostent:Remove() end 
    RealisticPoliceGhost = false 
    RealisticPoliceModel = nil 
    Frame = vgui.Create("DFrame")
    Frame:SetSize(RespX*0.289, RespX*0.08)
    Frame:MakePopup()
    Frame:SetDraggable(false)
    Frame:ShowCloseButton(false)
    Frame:SetTitle("")
    Frame:Center()
    Frame.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["black25"] )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( Realistic_Police.Colors["gray60200"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )
        draw.DrawText(Realistic_Police.GetSentence("policeCartrunk"), "rpt_font_7", RespX*0.003, RespY*0.002, Realistic_Police.Colors["gray220"], TEXT_ALIGN_LEFT)
    end 

    local DScroll = vgui.Create("DScrollPanel", Frame) 
    DScroll:SetSize(RespX*0.2788, RespY*0.096)
    DScroll:SetPos(RespX*0.005, RespY*0.035)
    DScroll.Paint = function() end 
    DScroll:GetVBar():SetSize(0,0)

    local List = vgui.Create( "DIconLayout", DScroll )
    List:Dock( FILL )
    List:SetSpaceY( 5 )
    List:SetSpaceX( 5 ) 

    for k,v in pairs(Realistic_Police.Trunk) do
        local ListItem = List:Add( "SpawnIcon" ) 
        ListItem:SetSize( RespX*0.0541, RespX*0.0541 )
        ListItem:SetModel(k)
        ListItem:SetTooltip( false )
        ListItem.DoClick = function()
            RealisticPoliceGhost = true 
            RealisticPoliceModel = k
            Frame:Remove()
            RealisticPoliceNotify(Realistic_Police.GetSentence("spawnPropText"))
        end 
    end

    local RPTClose = vgui.Create("DButton", Frame)
    RPTClose:SetSize(RespX*0.03, RespY*0.025)
    RPTClose:SetPos(Frame:GetWide()*0.89, Frame:GetTall()*0.008)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        LocalPlayer():SetNoDraw(false)
        Frame:Remove()
        Realistic_Police.Clic()
    end   
end 

-- SUNSET PERF 28/10/2026 : texte affiche d'une plaque ("AB 123 CD" -> "AB123CD" ou "AB-123-CD"),
-- garde par plaque au lieu d'un string.Explode (une table neuve) par plaque et par image.
local tPlaqueColle, tPlaqueTirets = {}, {}
local function PlaqueAffichee(plateName, bTirets)
    local t = bTirets and tPlaqueTirets or tPlaqueColle
    local s = t[plateName]
    if s then return s end
    s = plateName
    local StringExplode = string.Explode(" ", plateName) or ""
    if istable(StringExplode) && isstring(StringExplode[1]) && isstring(StringExplode[2]) && isstring(StringExplode[3]) then
        if bTirets then
            s = StringExplode[1].."-"..StringExplode[2].."-"..StringExplode[3]
        else
            s = StringExplode[1]..StringExplode[2]..StringExplode[3]
        end
    end
    t[plateName] = s
    return s
end

-- SUNSET PERF 29/10/2026 : par plaque et par image, ent:GetModel() etait appele ~20 fois, GetVehicleClass
-- 2 fois et la config relue par ent.Plate (__index de l'entite) ~15 fois. Lus une fois par plaque : rien de
-- tout cela ne change pendant le dessin. Memes appels de dessin, memes arguments, meme ordre.
-- SUNSET PERF 30/10/2026 : 443 Ko/s de dechets a la capture joueur du 30/10 (RPT:LicensePlateD). Il
-- restait, par plaque et par image, ent:LocalToWorld (un Vector) et ent:LocalToWorldAngles (un Angle)
-- pour cam.Start3D2D. Ils ne dependent que de la position et des angles du vehicule et de
-- PlateVector / PlateAngle : gardes tant que ces nombres sont exactement les memes (vehicules gares).
-- La position du vehicule est deja lue par le hook (vehPos) ; si elle a change, le vehicule a bouge
-- et GetAngles n'est pas lu (rien a reprendre) : 0 objet de plus pour un vehicule qui roule, 1
-- GetAngles au lieu de 2 objets par plaque pour un vehicule a l'arret. Chaque pose recoit un numero
-- unique, garde seulement si position ET angles sont confirmes identiques. cam.Start3D2D copie ce
-- qu'il recoit : le resultat garde n'est jamais modifie. Memes appels, memes arguments, meme ordre.
local tPoseVeh = setmetatable({}, { __mode = "k" })   -- [vehicule] = { x, y, z, p, y, r, angles lus, version }
local tPlaqueMonde = setmetatable({}, { __mode = "k" }) -- [vehicule] = { [String] = { version, 6 nombres, Vector, Angle } }
local iVersionPose = 0
local function VersionPose(ent, vehPos)
    local x, y, z = vehPos:Unpack()
    local e = tPoseVeh[ent]
    if not e then
        e = {}
        tPoseVeh[ent] = e
    end
    if e[1] == x and e[2] == y and e[3] == z then
        local p, yw, r = ent:GetAngles():Unpack()
        if e[7] and e[4] == p and e[5] == yw and e[6] == r then return e[8] end
        e[4], e[5], e[6], e[7] = p, yw, r, true
    else
        e[1], e[2], e[3], e[7] = x, y, z, false
    end
    iVersionPose = iVersionPose + 1
    e[8] = iVersionPose
    return iVersionPose
end

local function RealisticPolicePlate(ent, pos, ang, String, iVer)
    local tP = tPlaqueMonde[ent]
    if not tP then
        tP = {}
        tPlaqueMonde[ent] = tP
    end
    local c = tP[String]
    local lx, ly, lz = pos:Unpack()
    local ap, ay, ar = ang:Unpack()
    if not (c and c[1] == iVer and c[2] == lx and c[3] == ly and c[4] == lz and c[5] == ap and c[6] == ay and c[7] == ar) then
        if not c then
            c = {}
            tP[String] = c
        end
        c[1], c[2], c[3], c[4], c[5], c[6], c[7] = iVer, lx, ly, lz, ap, ay, ar
        c[8] = ent:LocalToWorld(pos)
        c[9] = ent:LocalToWorldAngles(ang)
    end
    cam.Start3D2D( c[8], c[9], 0.02 )
        if not IsValid(ent) then return end
        local sVehClass = ent:GetVehicleClass()
        local sPlate
        if isstring(Realistic_Police.PlateVehicle[sVehClass]) then
            sPlate = Realistic_Police.PlateVehicle[sVehClass]
        else
            sPlate = Realistic_Police.LangagePlate
        end
        ent.Plate = sPlate
        local tCfg = Realistic_Police.PlateConfig[sPlate]
        local tInfo = RPTInformationVehicle[ent:GetModel()][String]
        if tCfg["Image"] != nil then
            surface.SetDrawColor( Realistic_Police.Colors["gray240"] )
            surface.SetMaterial( tCfg["Image"] )
            surface.DrawTexturedRect( 0, 0, tInfo["PlateSizeW"], tInfo["PlateSizeH"] )
        end
        local plateName = ent:GetNWString("rpt_plate")
        if not tCfg["PlateText"] then
            if plateName != "" then
                plateName = PlaqueAffichee(plateName, false)
                draw.SimpleText(plateName, Realistic_Police.Fonts(tInfo["PlateSizeW"]/6, (Realistic_Police.Lang == "ru" and "DermaDefault" or nil)),tInfo["PlateSizeW"]/tCfg["PlatePos"][1] - 5, tInfo["PlateSizeH"]/ tCfg["PlatePos"][2]+5, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(plateName, Realistic_Police.Fonts(tInfo["PlateSizeW"]/6, (Realistic_Police.Lang == "ru" and "DermaDefault" or nil)),tInfo["PlateSizeW"]/tCfg["PlatePos"][1], tInfo["PlateSizeH"]/ tCfg["PlatePos"][2], tCfg["TextColor"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        else
            if plateName != "" then
                plateName = PlaqueAffichee(plateName, true)
                draw.SimpleText(plateName, Realistic_Police.Fonts(tInfo["PlateSizeW"]/6, (Realistic_Police.Lang == "ru" and "DermaDefault" or nil)),tInfo["PlateSizeW"]/tCfg["PlatePos"][1] - 5, tInfo["PlateSizeH"]/ tCfg["PlatePos"][2]+5, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(plateName, Realistic_Police.Fonts(tInfo["PlateSizeW"]/6, (Realistic_Police.Lang == "ru" and "DermaDefault" or nil)),tInfo["PlateSizeW"]/tCfg["PlatePos"][1], tInfo["PlateSizeH"]/ tCfg["PlatePos"][2], tCfg["TextColor"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        if tCfg["Country"] != nil then
            draw.SimpleText(tCfg["Country"], Realistic_Police.Fonts(tInfo["PlateSizeW"]/12), tInfo["PlateSizeW"] - tInfo["PlateSizeW"]/tCfg["CountryPos"][1], tInfo["PlateSizeH"]/tCfg["CountryPos"][2], tCfg["CountryColor"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if tCfg["Department"] != nil then
            draw.SimpleText(tCfg["Department"], Realistic_Police.Fonts(tInfo["PlateSizeW"]/13), tInfo["PlateSizeW"]/1.06, tInfo["PlateSizeH"]/1.4, Realistic_Police.Colors["gray"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if tCfg["ImageServer"] != nil then
            surface.SetDrawColor( Realistic_Police.Colors["gray"] )
            surface.SetMaterial( tCfg["ImageServer"] )
            surface.DrawTexturedRect( tInfo["PlateSizeW"]/1.104, tInfo["PlateSizeH"]/6, tInfo["PlateSizeW"]/14, tInfo["PlateSizeH"]/3 )
        end
    cam.End3D2D()
end

-- SUNSET PERF 28/10/2026 : liste gardee dans Realistic_Police : un lua refresh de ce fichier ne la
-- vide plus (avant, les plaques des vehicules deja presents disparaissaient jusqu'a leur respawn).
local VehicleTable = Realistic_Police.ClientVehicleTable
if not VehicleTable then
    VehicleTable = {}
    Realistic_Police.ClientVehicleTable = VehicleTable
    -- refresh depuis l'ancienne version (liste locale perdue) : on reprend les vehicules deja la
    if IsValid(LocalPlayer()) then
        for _, ent in ipairs(ents.GetAll()) do
            if IsValid(ent) && ent:IsVehicle() or ent:GetClass() == "gmod_sent_vehicle_fphysics_base" then
                VehicleTable[#VehicleTable + 1] = ent
            end
        end
    end
end
hook.Add( "OnEntityCreated", "RPT:OnEntityCreated", function( ent )
    if IsValid(ent) && ent:IsVehicle() or ent:GetClass() == "gmod_sent_vehicle_fphysics_base" then 
        VehicleTable[#VehicleTable + 1] = ent
    end 
end )

-- SUNSET PERF 28/10/2026 : 612 Ko/s de dechets a la capture joueur du 28/10 (pics a 85 ms quand le
-- ramasse-miettes tombait dedans). Pour CHAQUE vehicule et a chaque image : 2 GetPos, une
-- soustraction, et 3 Vector (OBBMaxs, Vector, LocalToWorld) pour le coffre meme quand ce n'est pas
-- un vehicule de police. Maintenant : 1 GetPos par vehicule (meme position, meme image), le test
-- de cote dans un Vector reutilise, et le coffre regarde d'abord si le vehicule a un coffre de
-- police (meme condition, dans un autre ordre, sans effet de bord). Texte des plaques garde par
-- plaque (string.Explode creait une table a chaque image). Rendu identique.
local vVersVehicule = Vector(0, 0, 0)

hook.Add("PostDrawTranslucentRenderables", "RPT:LicensePlateD", function(bDepth, bSkybox) -- Draw Plate
    -- [OPTIM] La passe de profondeur redessinait tout une 2e fois pour rien
    if ( bDepth ) then return end
    if ( bSkybox ) then return end
    local lpPos = LocalPlayer():GetPos()
    -- SUNSET PERF 24/09/2026 : vue en cours (EyePos/EyeVector valent aussi pour les rendus des cameras de police)
    local eyePos, eyeVec = EyePos(), EyeVector()
    for k, ent in pairs( VehicleTable ) do
        -- SUNSET PERF 30/10/2026 : sieges (prop_vehicle_prisoner_pod des passagers SVMod, chaises) : la
        -- liste prend tous les vehicules, et pour eux rien n'est jamais dessine (coffre : jeep ou
        -- fphysics seulement ; plaque : modele absent de RPTInformationVehicle). On saute leur GetPos
        -- (un Vector par siege et par image) et le reste, sans effet : un vehicule valide n'est retire
        -- de la liste que s'il n'est plus IsVehicle, ce qui est exige ici.
        if IsValid(ent) then
            local sClasse = ent:GetClass()
            if sClasse != "prop_vehicle_jeep" && sClasse != "gmod_sent_vehicle_fphysics_base" && ent:IsVehicle() && !(istable(RPTInformationVehicle) && istable(RPTInformationVehicle[ent:GetModel()])) then continue end
        end
        local vehPos = IsValid(ent) && ent:GetPos()
        -- SUNSET PERF 24/09/2026 : vehicule entierement derriere la camera (sphere englobante comprise) -> rien de visible, on saute le 3D2D
        if vehPos then
            vVersVehicule:Set(vehPos)
            vVersVehicule:Sub(eyePos)
            if vVersVehicule:Dot(eyeVec) < -ent:BoundingRadius() then continue end
        end
        if Realistic_Police.TrunkSystem && Realistic_Police.KeyTrunkHUD then
            if IsValid(ent) && ent:IsVehicle() then
                if ent:GetClass() == "prop_vehicle_jeep" or ent:GetClass() == "gmod_sent_vehicle_fphysics_base" then
                    if Realistic_Police.VehiclePoliceTrunk[ent:GetVehicleClass()] && lpPos:DistToSqr(ent:LocalToWorld(Vector(0, - ent:OBBMaxs().y))) < 60000 then
                        
                        cam.Start3D2D( istable(Realistic_Police.TrunkPosition[ent:GetVehicleClass()]) and ent:LocalToWorld(Vector(0 + Realistic_Police.TrunkPosition[ent:GetVehicleClass()]["Pos"].x, - ent:OBBMaxs().y + Realistic_Police.TrunkPosition[ent:GetVehicleClass()]["Pos"].y, ent:OBBMaxs().z*0.5 + Realistic_Police.TrunkPosition[ent:GetVehicleClass()]["Pos"].z)) or ent:LocalToWorld(Vector(0, - ent:OBBMaxs().y, ent:OBBMaxs().z*0.5)), ent:GetAngles() + Angle(0,0,90), 0.1 )
                            surface.SetDrawColor( Realistic_Police.Colors["gray60200"] )
                            draw.NoTexture()
                            -- [OPTIM] 64 segments suffisent largement (etait 1000)
                            Realistic_Police.Circle( 0, 0, 50, 64 )
                            surface.SetDrawColor( Realistic_Police.Colors["black20"] )
                            draw.NoTexture()
                            Realistic_Police.Circle( 0, 0, 45, 64 )
                            draw.SimpleText("E", "rpt_font_23",0, 0, Color(240,240,240, lpPos:DistToSqr(ent:GetPos()) * 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        cam.End3D2D()
                    end
                end
            end 
        end 
        if Realistic_Police.PlateActivate then 
            if IsValid(ent) && ent:IsVehicle() then 
                -- [OPTIM] 700 units (une plaque est illisible au-dela ; etait 1732)
                if vehPos:DistToSqr(lpPos) < 490000 then
                    -- SUNSET PERF 29/10/2026 : infos du modele lues une fois (ent:GetModel() appele 8 fois avant)
                    local tVeh = istable(RPTInformationVehicle) && RPTInformationVehicle[ent:GetModel()]
                    if istable(tVeh) then
                        local iVer -- SUNSET PERF 30/10/2026 : pose du vehicule, lue a la premiere plaque
                        if istable(tVeh["Plate1"]) && isvector(tVeh["Plate1"]["PlateVector"]) && isangle(tVeh["Plate1"]["PlateAngle"]) then
                            iVer = VersionPose(ent, vehPos)
                            RealisticPolicePlate(ent, tVeh["Plate1"]["PlateVector"], tVeh["Plate1"]["PlateAngle"], "Plate1", iVer)
                        end
                        if istable(tVeh["Plate2"]) && isangle(tVeh["Plate2"]["PlateAngle"]) && isvector(tVeh["Plate2"]["PlateVector"]) then
                            iVer = iVer or VersionPose(ent, vehPos)
                            RealisticPolicePlate(ent, tVeh["Plate2"]["PlateVector"], tVeh["Plate2"]["PlateAngle"], "Plate2", iVer)
                        end
                    end
                end 
            else 
                VehicleTable[k] = nil 
            end 
        end	
    end 
end )

hook.Add("Think", "RPT:Think", function()
    -- Ghost entity for the trunk 
    if RealisticPoliceGhost then 
        if IsValid(RPTEGhostent) then RPTEGhostent:Remove() end 
        RPTEGhostent = ClientsideModel(RealisticPoliceModel, RENDERGROUP_OPAQUE)
        RPTEGhostent:SetModel("")
        RPTEGhostent:SetMaterial("models/wireframe")
        RPTEGhostent:SetPos(LocalPlayer():GetEyeTrace().HitPos + Realistic_Police.Trunk[RealisticPoliceModel]["GhostPos"])
        RPTEGhostent:SetAngles(Angle(0,LocalPlayer():GetAngles().y + 90,0))
        RPTEGhostent:Spawn()
        RPTEGhostent:Activate()	
        RPTEGhostent:SetRenderMode(RENDERMODE_TRANSALPHA)
    end 
end ) 

hook.Add("HUDPaint", "RealisticPolicesd:HUDPaint", function()
    if Realistic_Police.CameraBrokeHud then 
        if Realistic_Police.CameraWorker[team.GetName(LocalPlayer():Team())] then 
            for k,v in pairs(ents.FindByClass("realistic_police_camera")) do 
                if v:GetRptCam() then 
                    if not isvector(v:GetPos()) then return end 
                    local tscreen = v:GetPos():ToScreen()			
                    local sx, sy = surface.GetTextSize( "Crime Scene" )
                    local dist = math.Round(v:GetPos():DistToSqr(LocalPlayer():GetPos())/(25600))
                    if dist > 0.25 then 		
                        draw.SimpleText( dist.."m" , "rpt_font_2", tscreen.x, tscreen.y, Realistic_Police.Colors["white"], 1)
                        surface.SetDrawColor( Realistic_Police.Colors["white"].r, Realistic_Police.Colors["white"].g, Realistic_Police.Colors["white"].b, RPTValue )
                        surface.SetMaterial( Realistic_Police.Colors["Material5"] )
                        surface.DrawTexturedRect( tscreen.x - 12.5, tscreen.y - 23, 25, 25  )
                    end 
                end  
            end 
        end 
    end 
    if IsValid(LocalPlayer():GetEyeTrace().Entity) then 
        if LocalPlayer():GetEyeTrace().Entity:GetClass() == "realistic_police_screen" or LocalPlayer():GetEyeTrace().Entity:GetClass() == "realistic_police_policescreen" then 
            if LocalPlayer():GetEyeTrace().Entity:GetPos():DistToSqr((LocalPlayer():GetPos())) < 10000 then 
                surface.SetDrawColor(Realistic_Police.Colors["white"])
                surface.SetMaterial( Realistic_Police.Colors["Material4"] )
                surface.DrawTexturedRect(ScrW()/2-25, ScrH()*0.9,50,50)
            end 
        end 
    end 
end)

net.Receive("RealisticPolice:StunGun", function()
    local Players = net.ReadEntity()
    Players.TimerTazerStart = CurTime() + 5
    timer.Simple(0, function()
        if IsValid(Players) && IsValid(Players:GetRagdollEntity()) then 
            Phys = Players:GetRagdollEntity():GetPhysicsObject()
            
            hook.Add("Think", "RPT:StunGunThink"..Players:EntIndex(), function()
                if IsValid(Players) && Players:IsPlayer() then 
                    if Players.TimerTazerStart > CurTime() then 
                        if IsValid(Phys) then 
                            Phys:ApplyForceOffset( Vector(math.random(-40,40),math.random(-40,40),0), Phys:GetPos() + Vector(0,0,50))
                        end 
                    else 
                        hook.Remove("Think", "RPT:StunGunThink"..Players:EntIndex())
                    end 
                end 
            end )
        end 
    end ) 
end ) 

hook.Add( "PlayerButtonDown", "RPT:PlayerButtonDownTrunk", function( ply, button )
	if button == (Realistic_Police.KeyForOpenTrunk or KEY_E) then 
        if IsValid(RPTEGhostent) then 
            if isstring(RealisticPoliceModel) then 
                net.Start("RealisticPolice:PlaceProp")
                    net.WriteString(RealisticPoliceModel)
                net.SendToServer()
            end 
            RealisticPoliceGhost = false
            RPTEGhostent:Remove()
        end 

        local ent = ply:GetEyeTrace().Entity

        if not IsValid(ent) or not ent:IsVehicle() or not Realistic_Police.TrunkSystem then return end
        if not ent:GetClass() == "prop_vehicle_jeep" && not ent:GetClass() == "gmod_sent_vehicle_fphysics_base" then return end
        if not Realistic_Police.VehiclePoliceTrunk[ent:GetVehicleClass()] or not Realistic_Police.CanOpenTrunk[team.GetName(ply:Team())] then return end 
        
        if ply:GetPos():DistToSqr(Realistic_Police.TrunkPosition[ent:GetVehicleClass()] and Realistic_Police.TrunkPosition[ent:GetVehicleClass()]["Pos"] + ent:LocalToWorld(Vector(0, - ent:OBBMaxs().y, ent:OBBMaxs().z*0.5)) or ent:LocalToWorld(Vector(0, - ent:OBBMaxs().y, ent:OBBMaxs().z*0.5))) > 7500 then return end
        Realistic_Police.PoliceTrunk()
    end 
end)

net.Receive("RealisticPolice:Open", function()
    local String = net.ReadString() 
    if String == "OpenFiningMenu" then 
        local Bool = net.ReadBool()
        Realistic_Police.OpenFiningMenu(Bool)
    elseif String == "OpenMainMenu" then 
        local Ent = net.ReadEntity()
        local Bool = net.ReadBool()
        Realistic_Police.OpenMenu(Ent, Bool)
    elseif String == "OpenTrunk" then 
       -- Realistic_Police.PoliceTrunk()
    elseif String == "Notify" then 
        local msg = net.ReadString()
        RealisticPoliceNotify(msg)
    end 
end )

hook.Add("SetupMove", "RPT:SetupMove", function(ply, data)
    local wep = ply:GetActiveWeapon()
    if IsValid(wep) then 
        if wep:GetClass() == "weapon_rpt_surrender" or wep:GetClass() == "weapon_rpt_cuffed" then 
            data:SetMaxSpeed(80)
            data:SetMaxClientSpeed(80)
        end 
    end 
end ) 

hook.Add("PlayerSwitchWeapon", "RPT:PlayerSwitchWeapon", function(ply, wp, wep)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

    if wep:GetClass() == "weapon_rpt_surrender" or wep:GetClass() == "weapon_rpt_cuffed" or timer.Exists("rpt_animation"..ply:EntIndex()) then 
        return true
    end 
end)

function Realistic_Police.NameCamera(CEntity)
    local RpRespX, RpRespY = ScrW(), ScrH()

    local RPTValue = 0
    local RPTTarget = 300
    local speed = 20

    local RPTLFrame = vgui.Create("DFrame")
	RPTLFrame:SetSize(RpRespX*0.272, RpRespY*0.2)
    RPTLFrame:Center()
	RPTLFrame:ShowCloseButton(false)
    RPTLFrame:MakePopup()
	RPTLFrame:SetDraggable(false)
	RPTLFrame:SetTitle("")
    RPTLFrame.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime(), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )

        surface.SetDrawColor( Realistic_Police.Colors["gray60200"] )
        surface.DrawOutlinedRect( 0, 0, w, h )

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( w*0.003, 0, w*0.995, h*0.15 )

        draw.DrawText(Realistic_Police.GetSentence("cameraConfiguration"), "rpt_font_7", RpRespX*0.004, RpRespY*0.005, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
    end 

    local PanelCT = vgui.Create("DTextEntry", RPTLFrame)
    PanelCT:SetSize(RpRespX*0.251, RpRespY*0.05)
    PanelCT:SetPos(RpRespX*0.01, RpRespY*0.05)
    PanelCT:SetText(" "..Realistic_Police.GetSentence("cameraName"))
    PanelCT:SetFont("rpt_font_7")
    PanelCT:SetDrawLanguageID(false)
    PanelCT.OnGetFocus = function(self) 
        if PanelCT:GetText() == " "..Realistic_Police.GetSentence("cameraName") then  
            PanelCT:SetText("") 
        end
    end 
    PanelCT.Paint = function(self,w,h)
		surface.SetDrawColor(Realistic_Police.Colors["black"])
		surface.DrawOutlinedRect( 0, 0, w, h )

        surface.SetDrawColor( Realistic_Police.Colors["black180"] )
        surface.DrawRect( 0, 0, w, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		self:DrawTextEntryText(Realistic_Police.Colors["white"], Realistic_Police.Colors["white"], Realistic_Police.Colors["white"])
        surface.SetDrawColor( Realistic_Police.Colors["darkblue"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
	end
	PanelCT.OnLoseFocus = function(self)
		if PanelCT:GetText() == "" then  
			PanelCT:SetText(" "..Realistic_Police.GetSentence("infractionReason"))
		end
	end 
    PanelCT.AllowInput = function( self, stringValue )
        if string.len(PanelCT:GetValue()) > 18 then 
            return true 
        end 
    end

    DButtonAccept = vgui.Create("DButton", RPTLFrame)
    DButtonAccept:SetSize(RpRespX*0.257, RpRespY*0.05)
    DButtonAccept:SetPos(RpRespX*0.007, RpRespY*0.11)
    DButtonAccept:SetText(Realistic_Police.GetSentence("confirm"))
    DButtonAccept:SetFont("rpt_font_9")
    DButtonAccept:SetTextColor(Realistic_Police.Colors["white"])
    DButtonAccept.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["green"] )
        surface.DrawRect( 5, 0, w-10, h )
    end 
    DButtonAccept.DoClick = function()
        net.Start("RealisticPolice:NameCamera")
            net.WriteEntity(CEntity)
            net.WriteString(PanelCT:GetText())
        net.SendToServer()
        RPTLFrame:Remove()
    end 

    local RPTClose = vgui.Create("DButton", RPTLFrame)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTLFrame:GetWide()*0.885, RPTLFrame:GetTall()*0.008)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTLFrame:Remove()
        Realistic_Police.Clic()
    end   
end 

net.Receive("RealisticPolice:NameCamera", function()
    local CEntity = net.ReadEntity()
    Realistic_Police.NameCamera(CEntity)
end )

