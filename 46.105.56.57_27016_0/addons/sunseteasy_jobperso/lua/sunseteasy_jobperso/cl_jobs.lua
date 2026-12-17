-- oink.industries
-- lua source: addons/sunseteasy_jobperso/lua/sunseteasy_jobperso/cl_jobs.lua
--[[
    Job perso : réception des jobs, et le métier dans le menu F4 de son propriétaire (lui seul le voit).
]]--

local J = SunsetJobPerso
local C = J.Config

-- Le F4 ne montre que les métiers de sa liste, par nom
local sNomF4

function J.MajF4()
    local F, ply = SF4 and SF4.Config, LocalPlayer()
    if not F or not F.JobsList or not IsValid(ply) then return end
    local sNom
    for _, j in pairs(J.Jobs) do
        if j.sid == ply:SteamID64() and J.Actif(j) then sNom = j.nom end
    end
    if sNomF4 and sNomF4 ~= sNom then F.JobsList[sNomF4] = nil end
    sNomF4 = sNom
    local bRubrique = table.HasValue(F.CategoriesAvailable, C.CategorieF4)
    if sNom then
        F.JobsList[sNom] = C.CategorieF4
        if not bRubrique then table.insert(F.CategoriesAvailable, 1, C.CategorieF4) end
    elseif bRubrique then
        table.RemoveByValue(F.CategoriesAvailable, C.CategorieF4)
    end
end

net.Receive("SunsetJobPerso:Jobs", function()
    local t = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))) or "")
    if not istable(t) then return end
    local tJobs = {}
    for _, j in ipairs(t) do tJobs[j.p] = j end
    J.Appliquer(tJobs)
    J.MajF4()
    if IsValid(J.vAdmin) then J.vAdmin:Rafraichir() end
end)

local function Demander()
    net.Start("SunsetJobPerso:Pret")
    net.SendToServer()
end
hook.Add("InitPostEntity", "SunsetJobPerso:Demande", Demander)

