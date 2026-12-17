-- oink.industries
-- lua source: addons/gms_escore2/lua/escore2/core/es2_columns.lua
local floor, clamp, ceil, round, max = math.floor, math.Clamp, math.ceil, math.Round, math.max
local GetLang = LANG and LANG.GetUnsafeLanguageTable or nil

------------------------
--# SHARED FUNCTIONS #--
------------------------
function round_decimals(num, num_decimal_places)
    local mult = 10^(num_decimal_places or 0)
    return floor(num * mult + 0.5) / mult
end

--Get lighter color by amount
local function lighter(clr, amount)
    amount = amount or 50
    clr.r = clamp(clr.r+amount, 0, 255)
    clr.g = clamp(clr.g+amount, 0, 255)
    clr.b = clamp(clr.b+amount, 0, 255)
end

local function default_sort(v1, v2, inverse)
    if inverse then
        return v1 > v2
    else
        return v1 < v2
    end
end

local function default_custom_check(self)
    return true
end

local function darkrp_custom_check(self)
    return DarkRP ~= nil
end

local function shared_topbar_func(self, pnl)
    local clr = escore2.addon:GetColors()
    local font = pnl:GetFont()
    local text = self.column_name and escore2.addon:Translate(self.column_name) or ""

    local function getArrow()
        if escore2.sort_column == self.name then
            if self.inversed_sort then
                return escore2.sort_order == "ascending" and " [↑]" or " [↓]"
            else
                return escore2.sort_order == "ascending" and " [↓]" or " [↑]"
            end
        end
        return ""
    end

    if text == "" then
        local hint_pnl = pnl:eAddHint(escore2.addon:Translate(pnl.name))
        hint_pnl:SetTextColor(clr.main.text)
        hint_pnl:SetColor(color_transparent)
        hint_pnl:SetAccentColor(color_transparent)
    end


    local shadow_clr = Color(0,0,0, 100)
    local icon = self.icon
    pnl.Paint = function(self,w,h)
        local hovered = self:IsHovered()
        local arrow = getArrow()
        local hw = w*0.5
        local hh = h*0.5
        
        local full_text = text .. arrow
        if text ~= "" then
            esclib.draw:ShadowText(full_text, font, hw, hh, hovered and clr.main.text_hover or clr.main.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
        end

        if icon then
            local icon_size = h*0.25
            if text ~= "" then
                local tw, th = esclib.util:TextSize(full_text, font)
                esclib.draw:MaterialCenteredShadowed(hw - tw*0.5 - icon_size - 7, hh+1, icon_size, hovered and clr.main.text_hover or clr.main.icon, icon, 1, shadow_clr)
            else
                esclib.draw:MaterialCenteredShadowed(hw, hh+1, icon_size, hovered and clr.main.text_hover or clr.main.icon, icon, 1, shadow_clr)
                esclib.draw:ShadowText(arrow, font, hw + icon_size*2 + 5, hh, hovered and clr.main.text_hover or clr.main.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
            end
        end
    end
end

local function UpdateIf(self, condition)
    if escore2.sort_column == self.name and condition then
        escore2:SortPanels(self.name)
    end
end






-------------------------------------
--# TAGS STAFF (BAN / JAIL / AFK) #--
-------------------------------------
-- Inscriptions en couleur a droite du nom RP, visibles uniquement par le staff.
-- L'ordre de la table est l'ordre d'affichage.
local staff_tags = {
    { text = "BAN",  color = Color(235, 60, 60),  nwvar = "SBan:Banned" },       -- sunseteasy_ban
    { text = "JAIL", color = Color(255, 150, 0),  nwvar = "SJail:InJail" },      -- opti_sunset_jailsys
    { text = "AFK",  color = Color(70, 165, 255), nwvar = "SunsetAFK:InAFK" },   -- opti_sunset_afk_v2
}
for _, tag in ipairs(staff_tags) do
    tag.bg = Color(tag.color.r, tag.color.g, tag.color.b, 35)
end

-- Repli si SAdmin n'est pas charge (copie de SAdmin.Config.AdminRanks)
local fallback_staff_ranks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
    ["modo"] = true,
    ["modojnr"] = true,
    ["modostg"] = true
}

local function is_staff(ply)
    if not IsValid(ply) then return false end
    local ranks = SAdmin and SAdmin.Config and SAdmin.Config.AdminRanks or fallback_staff_ranks
    return ranks[ply:GetUserGroup()] == true
end

-- Tags actifs de ply, vide si le joueur local n'est pas staff
local function get_staff_tags(ply)
    local active = {}
    if not IsValid(ply) or not is_staff(LocalPlayer()) then return active end

    for _, tag in ipairs(staff_tags) do
        if ply:GetNWBool(tag.nwvar, false) then
            active[#active + 1] = tag
        end
    end
    return active
end

----------------
--# NICKNAME #--
----------------
local column = escore2:NewColumn("col_nickname")
column:SetFixedWide(0.28)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("user.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local clr = escore2.addon:GetColors()
    local l_ply = LocalPlayer()
    local ply = main_pnl:GetPlayer()
    local dock_margin = floor(pnl:GetTall()*0.12)

    local is_me = l_ply == ply
    local is_friend = ply:GetFriendStatus() == "friend"

    local avatar = pnl:Add("esclib.circle_avatar")
    avatar:SetSize(main_pnl:GetTall()-dock_margin*2, main_pnl:GetTall()-dock_margin*2)
    avatar:SetPlayer(ply, 128)
    avatar:DockMargin(dock_margin,dock_margin,dock_margin,dock_margin)
    avatar:Dock(LEFT)

    local nickname_pnl = pnl:Add("DPanel")
    nickname_pnl:Dock(FILL)

    local next_draw = 0
    local val = ""
    local tags = {}
    local tag_font = esclib:AdaptiveFont("escore2", 18, 700)
    local you_format = escore2.addon:Translate("you_format") or "%s"
    local friend_format = escore2.addon:Translate("friend_format") or "%s"
    nickname_pnl.Paint = function(_, w,h)

        if next_draw < RealTime() then
            val = ply:Nick()
            tags = get_staff_tags(ply)
            next_draw = RealTime()+1
        end
        
        -- grad_text:Draw(5,h*0.5-1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local text_clr = clr.player.text
        local text = val
        if is_me then
            text_clr = clr.player.me
            text = string.format(you_format, text)
        elseif is_friend then
            text_clr = clr.player.friend
            text = string.format(friend_format, text)
        end
        local font = pnl:GetFont()
        draw.SimpleText(text, font, 5 ,h*0.5-1, text_clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if #tags == 0 then return end

        -- Tags BAN / JAIL / AFK a droite du nom (staff uniquement)
        surface.SetFont(font)
        local x = 5 + surface.GetTextSize(text) + 8

        surface.SetFont(tag_font)
        local _, th = surface.GetTextSize("A")
        local pad = 6
        local tag_h = th + 4
        local tag_y = floor(h*0.5 - tag_h*0.5)

        for _, tag in ipairs(tags) do
            local tag_w = surface.GetTextSize(tag.text) + pad*2
            draw.RoundedBox(4, x, tag_y, tag_w, tag_h, tag.bg)
            draw.SimpleText(tag.text, tag_font, x + tag_w*0.5, h*0.5-1, tag.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + tag_w + 4
        end
    end
end)

column:SetInversedSort(true)
column:SetSortFunc(function(ply1, ply2, inverse)
    if escore2.search_text ~= "" then
        --levenshtein distance
        local d1 = esclib.text.distance(escore2.search_text, ply1:Nick())
        local d2 = esclib.text.distance(escore2.search_text, ply2:Nick())

        if d1 ~= d2 then
            return d1 > d2
        end
    end

    if not inverse then
        return ply1:Nick() > ply2:Nick()
    else
        return ply1:Nick() < ply2:Nick()
    end
end)

--------------------------
--# DARKRP JOBS COLUMN #--
--------------------------
local column = escore2:NewColumn("col_job")
if CLIENT and esclib:IsTTT() then column:SetName("col_role") end
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("job.png"))

local function ttt_isbody_found(ply)
    return ply:GetNWBool("body_found", false)
end

--if player dead and body is found or player not dead and he is spectator
local function is_founded_dead_or_spec(ply)
    return (ply:IsDeadTerror() and ttt_isbody_found(ply)) or (not ply:IsDeadTerror() and ply:IsSpec())
end

local function GetJobValue(ply)
    if esclib:IsTTT() then
        local L = GetLang()

        if (ply:IsDeadTerror() and ttt_isbody_found(ply)) then
            local role = ply:GetRoleStringRaw()
            return role and L[role]
        elseif (not ply:IsDeadTerror() and ply:IsSpec()) then
            return L["spectators"] or "n/a"
        else
            local role = ply:GetRoleStringRaw()
            return role and L[role]
        end
    elseif DarkRP ~= nil then
        return ply:getDarkRPVar("job")
    else
        return "?"
    end
end

local role_colors = {
    traitor = Color(255, 45, 45, 255),
    innocent = Color(45, 255, 45, 255),
    detective = Color(93, 93, 255),
    dead = Color(100,100,100)
};

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()

    local next_draw = 0
    local job = GetJobValue(ply)
    local jobcolor = team.GetColor(ply:Team()) or main_pnl.clr.player.text
    pnl.Paint = function(pnl, w,h)

        if next_draw < RealTime() then
            local newjob = GetJobValue(ply)
            UpdateIf(self, job ~= newjob)
            job = newjob

            if esclib:IsTTT() then
                jobcolor = role_colors.innocent
                --if player dead and body is found or player not dead and he is spectator
                if (is_founded_dead_or_spec(ply)) then
                    jobcolor = role_colors.dead
                elseif ply:GetTraitor() then
                    jobcolor = role_colors.traitor
                elseif ply:GetDetective() then
                    jobcolor = role_colors.detective
                end
            else
                jobcolor = team.GetColor(ply:Team()) or main_pnl.clr.player.text
                lighter(jobcolor)
            end

            next_draw = RealTime()+1
        end

        if job then
            esclib.draw:ShadowText(job, main_pnl.font, w*0.5, h*0.5, jobcolor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end)

column:SetInversedSort(true)
column:SetSortFunc(function(ply1,ply2, inverse)
    if escore2.search_text ~= "" then
        --levenshtein distance
        local d1 = esclib.text.distance(escore2.search_text, ply1:Nick())
        local d2 = esclib.text.distance(escore2.search_text, ply2:Nick())

        if d1 ~= d2 then
            return default_sort(d1, d2, true)
        end
    end

    if esclib:IsTTT() then
        local category1 = GetJobValue(ply1) or ""
        local category2 = GetJobValue(ply2) or ""
        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end

        --alive sort
        local category1 = is_founded_dead_or_spec(ply1) and 1 or 2
        local category2 = is_founded_dead_or_spec(ply2) and 1 or 2

        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end
    elseif DarkRP then
        local category1 = "1"
        local category2 = "2"
        if DarkRP ~= nil then
            category1 = ply1:getJobTable()["category"]
            category2 = ply2:getJobTable()["category"]
        end

        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end

        local job1 = GetJobValue(ply1) or "1"
        local job2 = GetJobValue(ply2) or "2"

        if job1 ~= job2 then
            return default_sort(job1, job2, not inverse)
        end
    end

    local nick1 = ply1:Nick() or "1"
    local nick2 = ply2:Nick() or "2"

    if nick1 ~= nick2 then
        return default_sort(nick1, nick2, not inverse)
    end

    return default_sort(ply1:SteamID64(), ply2:SteamID64(), not inverse) --we need to be stable there 
end)

column:SetCategoryNameFunc(function(ply)
    if not IsValid(ply) then return end
    
    if esclib:IsTTT() then
        return GetJobValue(ply) or "n/a"
    elseif DarkRP ~= nil then
        if escore2.addon:GetVar("merge_jobs") then
            local job_table = (ply.getJobTable and ply:getJobTable()) or {}
            return job_table["category"] or ""
        else
            return GetJobValue(ply) or ""
        end
    end
end)

local category_colors = {}
if DarkRP then
    for k,v in ipairs(DarkRP.getCategories().jobs) do
        local clr = v["color"]
        if clr then
            clr = table.Copy(clr)
            lighter(clr, 120)
            category_colors[v["name"]] = clr
        end
    end
end

column:SetInitCategoryFunc(function(self, panel)
    local ply = panel:GetPlayer()
    local skin_clr = escore2.addon:GetColors()
    if escore2.addon:GetVar("merge_jobs") then
        local clr = category_colors[panel:GetText()]

        if esclib:IsTTT() then
            clr = role_colors.innocent
            if is_founded_dead_or_spec(ply) then
                clr = role_colors.dead
            elseif ply:GetTraitor() then
                clr = role_colors.traitor
            elseif ply:GetDetective() then
                clr = role_colors.detective
            end
        end

        if clr then 
            panel:SetColor(clr)
            panel:SetIconColor(clr)
        end
    else
        if not IsValid(ply) then return end

        local clr = skin_clr.player.text
        if esclib:IsTTT() then
            clr = role_colors.innocent
            if is_founded_dead_or_spec(ply) then
                clr = role_colors.dead
            elseif ply:GetTraitor() then
                clr = role_colors.traitor
            elseif ply:GetDetective() then
                clr = role_colors.detective
            end
        else
            clr = team.GetColor(ply:Team()) or skin_clr.player.text
            lighter(clr, 120)
        end

        panel:SetColor(clr)
        panel:SetIconColor(clr)
    end
    panel:SetIcon(self.icon)
end)


------------------------
--# USERGROUP COLUMN #--
------------------------
local column = escore2:NewColumn("col_rank")
column:SetFixedWide(0.25) -- Sunset (15/12/2026) : « grade · VIP » sur une ligne ; la place vient de la colonne Argent
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("star.png"))

-- Sunset (14/12/2026) : le VIP est à part du grade SAM (addon sunseteasy_vip). Un staff VIP affiche ses deux
-- grades (« Modo Confirmé · VIP OR »), un joueur VIP seulement son VIP. Toujours sur une seule ligne : si ça ne
-- tient pas dans la colonne, le texte est réduit juste ce qu'il faut (RANG_TAILLE_MIN au plus petit).
-- Le grade qui classe un joueur (tri et catégories) : son grade SAM, ou son VIP pour un simple joueur.
local RANG_TAILLE = 24       -- la taille du texte des lignes (player_panel_font, es2_build.lua)
local RANG_TAILLE_MIN = 10

local function sunset_rang(ply)
    local g = ply:GetUserGroup() or "user"
    if g == "user" and SunsetVIP then
        local v = SunsetVIP.Grade(ply)
        if v then return v end
    end
    return g
end

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text

    local ug_settings = escore2.addon:GetVar("rank_form")

    local next_draw = 0
    local last_w = 0
    local group = ""
    local vip = ""
    local font = main_pnl.font

    local group_gradient = nil   -- grade SAM (ou VIP seul pour un joueur)
    local vip_gradient = nil     -- VIP d'un staff
    local sep_gradient = nil
    local radial_mat = esclib:GetMaterial("radial_gradient.png")
    local radial_color = false

    -- Le texte d'un grade d'après les réglages du scoreboard (nom, couleurs, lueur) ; nil si le grade est masqué
    local function rank_text(key, steam_id, f)
        local set = ug_settings[key]
        if steam_id and ug_settings[steam_id] then set = ug_settings[steam_id] end
        if set then
            if set["rank_draw"] == false then return nil, false end
            local col1 = set["rank_color1"] or color_white
            local col2 = set["rank_color2"] or color_white
            local glow = false
            if set["rank_glow"] then
                glow = esclib.util:ColorMean(col1, col2)
                glow.a = 20
            end
            return esclib.draw:GradientText(set["rank_name"] or key, f, col1, col2), glow
        end
        -- VIP pas réglé dans le scoreboard : nom et couleur de sunseteasy_vip
        local g = SunsetVIP and SunsetVIP.Grades and SunsetVIP.Grades[key]
        if g then
            local c = g.couleur or color_white
            return esclib.draw:GradientText(g.nom or key, f, c, c), false
        end
        return esclib.draw:GradientText(key, f, color_white, color_white), false
    end

    local function build(f)
        local steam_id = ply:SteamID() or "?"
        group_gradient, vip_gradient, sep_gradient, radial_color = nil, nil, nil, false
        local joueur = group == "user" and not ug_settings[steam_id]
        if vip == "" then
            group_gradient, radial_color = rank_text(group, steam_id, f)
        elseif joueur then
            group_gradient, radial_color = rank_text(vip, nil, f)
        else
            group_gradient, radial_color = rank_text(group, steam_id, f)
            local glow
            vip_gradient, glow = rank_text(vip, nil, f)
            if not group_gradient then
                group_gradient, vip_gradient, radial_color = vip_gradient, nil, glow
            elseif vip_gradient then
                sep_gradient = esclib.draw:GradientText("  ·  ", f, clr, clr)
            end
        end
    end

    local function text_wide()
        if not group_gradient then return 0 end
        if not vip_gradient then return group_gradient.info.text_w end
        return group_gradient.info.text_w + sep_gradient.info.text_w + vip_gradient.info.text_w
    end

    -- Le texte à sa taille normale, ou plus petit s'il dépasse la place (en pixels)
    local function build_fit(place)
        build(font)
        local wide = text_wide()
        if wide <= place or place <= 0 then return end
        local size = max(RANG_TAILLE_MIN, floor(RANG_TAILLE * place / wide))
        while true do
            build(esclib:AdaptiveFont("escore2", size, 500) or font)
            if size <= RANG_TAILLE_MIN or text_wide() <= place then return end
            size = size - 1
        end
    end

    pnl.Paint = function(pnl, w,h)

        if next_draw < RealTime() or last_w ~= w then
            last_w = w
            local new_group = ply:GetUserGroup() or "?"
            local new_vip = SunsetVIP and SunsetVIP.Grade(ply) or ""
            if new_vip == new_group then new_vip = "" end   -- ancien grade SAM VIP (avant la bascule)
            UpdateIf(self, group ~= new_group or vip ~= new_vip)
            group, vip = new_group, new_vip

            build_fit(w - 8)

            next_draw = RealTime()+3 --every 3 seconds
        end

        if not group_gradient then return end

        local tw = text_wide()
        if vip_gradient then
            local gw, sw = group_gradient.info.text_w, sep_gradient.info.text_w
            local x = w*0.5 - tw*0.5
            group_gradient:Draw(x, h*0.5, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            sep_gradient:Draw(x + gw, h*0.5, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            vip_gradient:Draw(x + gw + sw, h*0.5, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            group_gradient:Draw(w*0.5, h*0.5, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if radial_color then
            esclib.draw:Material(w*0.5 - tw,-4,tw*2,h+10,radial_color,radial_mat)
        end
    end
end)

column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = sunset_rang(ply1)
    local v2 = sunset_rang(ply2)

    if v1 == v2 then
        return default_sort(ply1:SteamID64(), ply2:SteamID64(), inverse) --we need to be stable there 
    else
        return default_sort(v1, v2, inverse)
    end
end)

column:SetCategoryNameFunc(function(ply)
    return sunset_rang(ply)
end)

column:SetInitCategoryFunc(function(self, panel)
    panel:SetIcon(self.icon)
end)


--------------------
--# DARKRP MONEY #--
--------------------
local column = escore2:NewColumn("col_darkrpmoney")
column:SetFixedWide(0.11) -- Sunset (15/12/2026) : place donnée à la colonne du grade (le métier garde la sienne)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(darkrp_custom_check)
column:SetIcon(escore2:GetMaterial("wallet.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.money
    local fmt_k = escore2.addon:Translate("money_format_k") or "%s"
    local fmt_m = escore2.addon:Translate("money_format_m") or "%s"
    local fmt_b = escore2.addon:Translate("money_format_b") or "%s"

    local next_draw = 0
    local val = 0
    local text = ""
    
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:getDarkRPVar("money") or 0
            UpdateIf(self, val ~= new_val)
            val = new_val

            local fmt = "%s"

            if val >= 1000000000 then
                new_val = new_val / 1000000000
                fmt = fmt_b
            elseif val >= 1000000 then
                new_val = new_val / 1000000
                fmt = fmt_m
            elseif val >= 10000 then
                new_val = new_val / 1000
                fmt = fmt_k
            end
            
            text = DarkRP.formatMoney( round_decimals(new_val, 2) )
            text = string.format(fmt, text)

            next_draw = RealTime()+1
        end
        draw.SimpleText(text, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

column:SetSortFunc(function(ply1,ply2, inverse)
    return default_sort(ply1:getDarkRPVar("money") or 0, ply2:getDarkRPVar("money") or 0, inverse)
end)



-------------
--# FRAGS #--
-------------
local column = escore2:NewColumn("col_frags")
column:SetFixedWide(0.05)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetName("")
column:SetIcon(escore2:GetMaterial("kill.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:Frags() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(val, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:Frags() or 0
    local v2 = ply2:Frags() or 0
    return default_sort(v1, v2, inverse)
end)



--------------
--# DEATHS #--
--------------
local column = escore2:NewColumn("col_deaths", "col_frags") --derived from class col_frags
column:SetIcon(escore2:GetMaterial("skull.png"))
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:Deaths() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(val, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:Deaths() or 0
    local v2 = ply2:Deaths() or 0
    return default_sort(v1, v2, inverse)
end)



------------
--# Time #--
------------
--Needs UTime or SAM
local column = escore2:NewColumn("col_time")
column:SetIcon(escore2:GetMaterial("time.png"))
column:SetCustomCheckFunc(default_custom_check)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    if not ply.GetUTimeTotalTime then 
        pnl.Paint = function(pnl, w,h)
            draw.SimpleText("-", main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return 
    end

    local clr = main_pnl.clr.player.time
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:GetUTimeTotalTime() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(esclib.util:NiceTime(val, true, true, false, false, escore2.addon:GetLanguage()), 
            main_pnl.font, 
            w*0.5, h*0.5, 
            clr, 
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    if not ply1.GetUTimeTotalTime or not ply2.GetUTimeTotalTime then return false end
    local v1 = ply1:GetUTimeTotalTime() or 0
    local v2 = ply2:GetUTimeTotalTime() or 0
    return default_sort(v1, v2, inverse)
end)


------------
--# Level #--
------------
-- Needs Glorified Leveling https://github.com/GlorifiedPig/GlorifiedLeveling
-- OR Leveling System https://github.com/uen/Leveling-System
local column = escore2:NewColumn("col_level")
column:SetIcon(escore2:GetMaterial("level.png"))
column:SetCustomCheckFunc(function()
    if not GlorifiedLeveling and not LevelSystemConfiguration then 
        return false 
    end
    return true --allow
end)
column:SetFixedWide(0.05)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetName("")
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    if not GlorifiedLeveling and not LevelSystemConfiguration then 
        pnl.Paint = function(pnl, w,h)
            draw.SimpleText("-", main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return 
    end

    local clr = main_pnl.clr.player.time
    local next_draw = 0
    local val = ""
    local get_val = function(ply)
        if GlorifiedLeveling then
            return GlorifiedLeveling.GetPlayerLevel(ply) or 1
        elseif LevelSystemConfiguration then
            return ply:getDarkRPVar("level")
        else
            return "-"
        end
    end
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = get_val(ply) or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        
        draw.SimpleText(val, 
            main_pnl.font, 
            w*0.5, h*0.5, 
            clr, 
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    if not GlorifiedLeveling then return false end

    local v1 = get_val(ply1) or 0
    local v2 = get_val(ply2) or 0
    return default_sort(v1, v2, inverse)
end)



-----------------
--# TTT KARMA #--
-----------------
local column = escore2:NewColumn("col_ttt_karma")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(function()
    if not esclib:IsTTT() then return false end
    return true
end)
column:SetIcon(escore2:GetMaterial("copy.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = 0
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:GetBaseKarma() or 0
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(floor(val), main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:GetBaseKarma() or 0
    local v2 = ply2:GetBaseKarma() or 0
    return default_sort(v1, v2, inverse)
end)


------------
--# PING #--
------------
local column = escore2:NewColumn("col_buttons")
column:SetFixedWide(0.08)
column:SetCustomCheckFunc(default_custom_check)

column:SetInitTopbarFunc(function(self, pnl)
    local clr = escore2.addon:GetColors()
    pnl:SetMouseInputEnabled(false)
    pnl.Paint = nil
end)

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = escore2.addon:GetColors()
    local font = esclib:AdaptiveFont("escore2", 20, 500)

    local next_draw = 0
    local ping = 0
    local postfix = escore2.addon:Translate("ping_postfix")
    local tw, th = 0, 0

    local bar_w = pnl:GetTall()*0.1
    local bar_h = ceil(pnl:GetTall()*0.3)
    local bar_gap = ceil(pnl:GetTall()*0.03)

    local bar_bg = clr.ping.bg
    local ping_ok = clr.ping.good
    local ping_medium = clr.ping.medium
    local ping_bad = clr.ping.bad
    local text_col = clr.ping.text

    local get_ping_col = function()
        local clr = ping_ok
        if ping <= 50 then
            clr = ping_ok
        elseif ping <= 100 then
            clr = ping_medium
        else
            clr = ping_bad
        end
        return clr
    end

    pnl.Paint = function(s, w,h)
        if next_draw < RealTime() then
            local new_ping = ply:Ping()
            UpdateIf(self, ping ~= new_ping)
            ping = new_ping

            tw, th = esclib.util:TextSize(ping..postfix, font)
            next_draw = RealTime()+1
        end

        local clr = get_ping_col()

        draw.SimpleText(ping..postfix, font, w-5, h*0.5, text_col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)


        local x = w - tw - 10 - bar_w-bar_gap
        local y = h-(h-bar_h)*0.5+2

        local clr = get_ping_col()
        
        draw.RoundedBox(0,x,y-bar_h, bar_w, bar_h, ping <= 50 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)

        draw.RoundedBox(0,x,y-ceil(bar_h*0.6), bar_w, ceil(bar_h*0.6), ping <= 100 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)

        draw.RoundedBox(0,x,y-ceil(bar_h*0.3), bar_w, ceil(bar_h*0.3), ping <= 1000 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)
    end
end)


if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end
