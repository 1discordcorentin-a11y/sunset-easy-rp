-- oink.industries
-- lua source: addons/sunseteasy_purge/lua/sunseteasy_purge/cl_garage.lua
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : fenetre des garages de la purge (E sur une borne)

    Liste simple des vehicules achetes au concessionnaire : « Sortir » a cote de chacun, et
    « Ranger mes vehicules » en bas. La liste est renvoyee par le serveur apres chaque action.
]]--

local P = SunsetPurge

local vFenetre, vListe
local cRouge = Color(225, 35, 35)
local tVehicules, eGarage, iSortis, iMax = {}, nil, 0, 1

local function Envoyer(iCode, iId)
    net.Start(P.NET)
        net.WriteUInt(iCode, 4)
        net.WriteEntity(eGarage)
        if iId then net.WriteUInt(iId, 32) end
    net.SendToServer()
end

local function Remplir()
    local SUI = SunsetUI
    local C = SUI.Col
    if not IsValid(vListe) then return end
    vListe:Clear()
    if #tVehicules == 0 then
        local v = vListe:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(SUI.R(5))
        function v:Paint(w, h)
            draw.SimpleText("Tu n'as aucun vehicule disponible.", SUI.Font("SemiBold", 0.85), w / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    for _, t in ipairs(tVehicules) do
        local v = vListe:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(SUI.R(2.8))
        v:DockMargin(0, 0, 0, SUI.R(0.35))
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, C.CardO, C.StrokeO)
            draw.SimpleText(SUI.Ellipsis(t.nom, SUI.Font("Bold", 0.85), w - SUI.R(10)), SUI.Font("Bold", 0.85), SUI.R(0.9), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local b = v:Add("SUI.Button")
        b:Dock(RIGHT)
        b:DockMargin(0, SUI.R(0.4), SUI.R(0.4), SUI.R(0.4))
        b:SetWide(SUI.R(7))
        if t.sorti then
            b:SetLabel("Sorti")
            b:SetStyle("ghost")
            b:SetEnabled(false)
        else
            b:SetLabel("Sortir")
            b:SetStyle(iSortis >= iMax and "ghost" or "accent")
            b.DoClick = function() Envoyer(P.CL_GARAGE_SORTIR, t.id) end
        end
    end
end

function P:RecevoirGarage()
    eGarage = net.ReadEntity()
    tVehicules = {}
    for i = 1, net.ReadUInt(8) do
        tVehicules[i] = { id = net.ReadUInt(32), nom = net.ReadString(), sorti = net.ReadBool() }
    end
    iSortis, iMax = net.ReadUInt(8), net.ReadUInt(8)

    local SUI = SunsetUI
    if not (SUI and SUI.CreateMenu) then return end
    if IsValid(vFenetre) then Remplir() return end

    local C = SUI.Col
    local vMenu, vWin = SUI.CreateMenu({ w = 34, h = 32, bNotice = false })
    vFenetre = vMenu
    function vMenu:OnThink()
        -- loin de la borne : on ferme
        if not IsValid(eGarage) or eGarage:GetPos():DistToSqr(LocalPlayer():GetPos()) > 250 * 250 then self:Close() end
    end
    vWin:DockPadding(SUI.R(1.4), SUI.R(1.2), SUI.R(1.4), SUI.R(1.2))

    local vTete = vWin:Add("DPanel")
    vTete:Dock(TOP)
    vTete:SetTall(SUI.R(3.4))
    function vTete:Paint(w, h)
        draw.SimpleText("GARAGE DE LA PURGE", SUI.Font("Bold", 1.2), 0, 0, cRouge)
        draw.SimpleText(("Vehicules sortis : %d / %d"):format(iSortis, iMax), SUI.Font("SemiBold", 0.78), 0, SUI.R(1.9), C.Muted)
    end

    local vBas = vWin:Add("DPanel")
    vBas:Dock(BOTTOM)
    vBas:SetTall(SUI.R(2.5))
    vBas:DockMargin(0, SUI.R(0.8), 0, 0)
    vBas.Paint = nil
    local bRanger = vBas:Add("SUI.Button")
    bRanger:Dock(LEFT)
    bRanger:SetWide(SUI.R(14))
    bRanger:SetLabel("Ranger mes vehicules")
    bRanger:SetStyle("ghost")
    bRanger.DoClick = function() Envoyer(P.CL_GARAGE_RANGER) end
    local bFermer = vBas:Add("SUI.Button")
    bFermer:Dock(RIGHT)
    bFermer:SetWide(SUI.R(7))
    bFermer:SetLabel("Fermer")
    bFermer:SetStyle("close")
    bFermer.DoClick = function() vMenu:Close() end

    vListe = vWin:Add("SUI.Scroll")
    vListe:Dock(FILL)
    Remplir()
end

