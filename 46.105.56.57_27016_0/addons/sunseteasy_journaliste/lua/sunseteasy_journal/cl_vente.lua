-- oink.industries
-- lua source: addons/sunseteasy_journaliste/lua/sunseteasy_journal/cl_vente.lua
--[[
    SunsetEasyRP - Journaliste
    Client : offre d'achat recue d'un journaliste

    La fenetre prend la souris mais laisse le clavier au jeu : on peut continuer
    a marcher pendant qu'on decide.
]]--

local T = SunsetJournal.Theme
local FontUI = SunsetJournal.FontUI
local matIcone = Material("entities/sunseteasy_journal.png", "smooth mips")

local function Repondre(id, bAccepte)
    net.Start("SunsetJournal:Vente:Reponse")
        net.WriteUInt(id, 32)
        net.WriteBool(bAccepte)
    net.SendToServer()
end

net.Receive("SunsetJournal:Vente:Offre", function()
    local id = net.ReadUInt(32)
    local pVendeur = net.ReadEntity()
    net.ReadUInt(20)                        -- edition (interne)
    local iNumero = net.ReadUInt(16)
    local sTitre = net.ReadString()
    local iPrix = net.ReadUInt(20)
    local fDuree = net.ReadFloat()

    if IsValid(SunsetJournal.pOffre) then SunsetJournal.pOffre:Remove() end
    local k = ScrH() / 1080
    local fw, fh = math.Round(500 * k), math.Round(170 * k)

    local p = vgui.Create("EditablePanel")
    SunsetJournal.pOffre = p
    p:SetSize(fw, fh)
    p:SetPos((ScrW() - fw) / 2, ScrH() - fh - math.Round(150 * k))
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.fFin = CurTime() + fDuree
    p.fDebut = CurTime()
    surface.PlaySound("physics/cardboard/cardboard_box_impact_soft3.wav")

    local sVendeur = IsValid(pVendeur) and pVendeur:Nick() or "Un journaliste"
    p.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.fond)
        local iIco = math.Round(110 * k)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matIcone)
        surface.DrawTexturedRect(math.Round(12 * k), math.Round(8 * k), iIco, iIco)
        local x = math.Round(132 * k)
        draw.SimpleText(sVendeur .. " vous propose le journal", FontUI(16), x, 22 * k, T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("« " .. sTitre .. " »", FontUI(20, true), x, 52 * k, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("%s n°%d  ·  %s"):format(SunsetJournal.NOM, iNumero, SunsetJournal.Prix(iPrix)), FontUI(17, true), x, 82 * k, T.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local f = math.Clamp((self.fFin - CurTime()) / (self.fFin - self.fDebut), 0, 1)
        draw.RoundedBox(2, 0, h - 4, w * f, 4, T.accent)
    end
    p.Think = function(self)
        if CurTime() > self.fFin then self:Remove() end
    end

    local bas = vgui.Create("DPanel", p)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(42 * k))
    bas:DockMargin(math.Round(132 * k), 0, math.Round(14 * k), math.Round(14 * k))
    bas.Paint = nil
    local bOui = SunsetJournal.Bouton(bas, "Acheter", Color(39, 174, 96), function()
        Repondre(id, true)
        p:Remove()
    end)
    bOui:Dock(LEFT)
    bOui:SetWide(math.Round(170 * k))
    local bNon = SunsetJournal.Bouton(bas, "Refuser", T.ligne, function()
        Repondre(id, false)
        p:Remove()
    end)
    bNon:Dock(RIGHT)
    bNon:SetWide(math.Round(160 * k))
end)

