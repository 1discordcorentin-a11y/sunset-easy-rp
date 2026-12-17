-- oink.industries
-- lua source: addons/sunseteasy_platup/lua/entities/platup_table/shared.lua
--[[
    Table clients. Les clients PNJ apparaissent assis, réfléchissent, appellent
    le serveur, attendent leurs plats, mangent, laissent des assiettes sales.
    Classes concrètes : platup_table2 (2 places) et platup_table4 (4 places).

    États (NWInt pu_state) :
      0 libre  1 réfléchissent  2 commande à prendre  3 attendent les plats  4 assiettes sales
]]--

ENT.Base = "platup_base"
ENT.Type = "anim"
ENT.PrintName = "Table clients"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.PlatupKind = "table"
ENT.ModelKey = "table2"
ENT.Seats = 2

ENT.ST_IDLE = 0
ENT.ST_THINK = 1
ENT.ST_SERVICE = 2
ENT.ST_WAIT = 3
ENT.ST_DIRTY = 4

function ENT:GetSeatDefs()
    return PlateUp.Config.TableSeats[self.Seats] or PlateUp.Config.TableSeats[2]
end

-- Objets posés devant chaque place (assiette servie, assiette sale), sérialisés dans
-- la DT string "Seats" séparés par ";"
function ENT:GetSeatItem(i)
    local t = string.Explode(";", self:GetSeats() or "")
    return t[i] or ""
end

if SERVER then
    function ENT:SetSeatItem(i, sItem)
        local t = string.Explode(";", self:GetSeats() or "")
        for k = 1, 4 do t[k] = t[k] or "" end
        t[i] = sItem or ""
        self:SetSeats(table.concat(t, ";", 1, 4))
    end
end

-- Position monde d'une chaise (à hauteur d'assise) + orientation du client
function ENT:SeatWorldPos(i)
    local s = self:GetSeatDefs()[i]
    if not s then return self:GetPos(), self:GetAngles() end
    return self:FloorToWorld(s.pos + Vector(0, 0, PlateUp.Config.SeatHeight)), Angle(0, self:GetAngles().y + s.yaw, 0)
end

function ENT:DishWorldPos(i)
    local s = self:GetSeatDefs()[i]
    if not s then return self:GetTopPos() end
    return self:FloorToWorld(s.dish)
end

local function register(sClass, sName, iSeats, sModel)
    scripted_ents.Register({
        Base = "platup_table",
        Type = "anim",
        PrintName = sName,
        Author = "Sunset",
        Category = "Sunset PlateUp",
        Spawnable = true,
        AdminOnly = true,
        PlatupKind = "table",
        ModelKey = sModel,
        Seats = iSeats,
    }, sClass)
end

register("platup_table2", "Table clients (2 places)", 2, "table2")
register("platup_table4", "Table clients (4 places)", 4, "table4")

