-- oink.industries
-- lua source: addons/gms_police/lua/entities/realistic_police_jailpos/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

function ENT:Draw()
    self:DrawModel()   
    self:SetColor(Realistic_Police.Colors["green"])
    self:SetRenderMode(RENDERMODE_TRANSALPHA)
    self:SetMaterial("models/wireframe")
end

