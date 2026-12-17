-- oink.industries
-- lua source: addons/opti_gms_radio/lua/realistic_radio/client/cl_main.lua
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

function Realistic_Radio.GetFrequency(ply)
    return (math.Round(ply:GetNWFloat("rdo_frequency"), 1) or 0.0)
end 

local function CheckBaseFrequency()
    local Result = false 
    for k,v in pairs(Realistic_Radio.BaseFrequencies) do
        if not Realistic_Radio.SecureFrequencyChange then
            if v.Team[team.GetName(LocalPlayer():Team())] then 
                Result = true 
            end
        end
    end 
    return Result
end 

local function SaveSettings()
    if not file.Exists("realistic_radio", "DATA") then 
        file.CreateDir("realistic_radio")
    end 
    local TableToWrite = {
        ["HUDTurnOff"] = Realistic_Radio.MainTable["HUDTurnOff"], 
        ["KeyMuteMicro"] = Realistic_Radio.MainTable["KeyMuteMicro"],
        ["KeyMuteSound"] = Realistic_Radio.MainTable["KeyMuteSound"], 
    }
    file.Write("realistic_radio/settings.txt", util.TableToJSON(TableToWrite, true))
end 

local function LoadSettings()
    local RDOFile = file.Read("realistic_radio/settings.txt", "DATA") or ""
    local RDOTab = util.JSONToTable(RDOFile) or {}

    if isbool(RDOTab["HUDTurnOff"]) then
        Realistic_Radio.MainTable["HUDTurnOff"] = RDOTab["HUDTurnOff"]
    end 
    if isnumber(tonumber(RDOTab["KeyMuteMicro"])) then
        Realistic_Radio.MainTable["KeyMuteMicro"] = tonumber(RDOTab["KeyMuteMicro"])
    end 
    if isnumber(tonumber(RDOTab["KeyMuteSound"])) then
        Realistic_Radio.MainTable["KeyMuteSound"] = tonumber(RDOTab["KeyMuteSound"])
    end 
end

-- Main Table for all information of the Radio
Realistic_Radio.MainTable = Realistic_Radio.MainTable or {
    ["Statut"] = true, 
    ["Mute"] = true,
    ["StopSound"] = false,
    ["CanTalk"] = true, 
    ["Freq"] = 0, 
    ["Selected"] = 0,
    ["RDOSecureFreq"] = 0, 
    ["RDOButtonSelect"] = 1,
    ["KeyMuteSound"] = Realistic_Radio.KeyNoSound, 
    ["KeyMuteMicro"] = Realistic_Radio.KeyMute, 
    ["HUDTurnOff"] = false, 
    ["ScrollRadio"] = 0, 
}

local RDOFrequencies = {
    [0] = (Realistic_Radio.MainTable["Freq"] or 0), [1] = 0, [2] = (Realistic_Radio.MainTable["Dispatch"] or 0), 
}

-- Table for the Password
local TableText = string.ToTable("----")

-- All things that the radio will do with different key
local RDOButtonFunction = {
	[0] = {
		[KEY_RIGHT] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] < 3 and (Realistic_Radio.MainTable["RDOButtonSelect"] + 1) or 1
		end, 
		[KEY_LEFT] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] > 1 and (Realistic_Radio.MainTable["RDOButtonSelect"] - 1) or 3
		end,
		[KEY_ENTER] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 1 then 
               if CheckBaseFrequency() then Realistic_Radio.Notify(Realistic_Radio.GetSentence("cantcreatesecure1"), 10) return end 
                Realistic_Radio.MainTable["Selected"] = Realistic_Radio.MainTable["RDOButtonSelect"]
                Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
            elseif Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then 
                net.Start("RDO:SecureFrequencies")
                    net.WriteUInt(3, 5)
                net.SendToServer()
                Realistic_Radio.MainTable["Selected"] = Realistic_Radio.MainTable["RDOButtonSelect"]
                Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
            elseif Realistic_Radio.MainTable["RDOButtonSelect"] == 3 then 
                net.Start("RDO:SetFrequencies")
                    net.WriteUInt(2, 5)
                    net.WriteString("Statut")
                net.SendToServer()
            end 
		end,
	},
    [1] = {
        [KEY_DOWN] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] == 1 and 2 or 1
        end,
        [KEY_UP] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] == 1 and 2 or 1
        end,
        [KEY_RIGHT] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then Realistic_Radio.MainTable["RDOButtonSelect"] = 3 end  
        end,
        [KEY_LEFT] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 3 then Realistic_Radio.MainTable["RDOButtonSelect"] = 2 end  
        end,
        [KEY_ENTER] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 3 then 
                if RDOFrequencies[1] != 0 then 
                    if TableText[1] != "-" && TableText[2] != "-" && TableText[3] != "-" && TableText[4] != "-" then 
                        net.Start("RDO:SecureFrequencies")
                            net.WriteUInt(1, 5)
                            net.WriteUInt(RDOFrequencies[1], 32)
                            net.WriteString(TableText[1]..TableText[2]..TableText[3]..TableText[4])
                        net.SendToServer()
                    else 
                        Realistic_Radio.Notify(Realistic_Radio.GetSentence("passwordproblem"), 10)
                    end 
                else 
                    Realistic_Radio.Notify(Realistic_Radio.GetSentence("frequencyno0"), 10)
                end 
            end 
        end,
        [KEY_BACKSPACE] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] != 2 then 
                RDOFrequencies[1] = 0 
                TableText = string.ToTable("----")
                Realistic_Radio.MainTable["Selected"] = 0 
            end 
        end,
    },
    [2] = {
        [KEY_BACKSPACE] = function()
            Realistic_Radio.MainTable["Selected"] = 0 
            Realistic_Radio.MainTable["RDOButtonSelect"] = 2
        end,
        [KEY_ENTER] = function()
            if CheckBaseFrequency() then 
                if istable(RDOSecureTable) then 
                    net.Start("RDO:SetFrequencies")
                        net.WriteUInt(1, 5)
                        net.WriteUInt((RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Frequency"] or 0), 32)
                        net.WriteUInt((RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Dispatch"] or 0), 32)
                    net.SendToServer()
                    Realistic_Radio.Notify(Realistic_Radio.GetSentence("joinedfrequency").." "..(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Frequency"] or 0).."."..(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Dispatch"] or 0).." mhz", 10)
                end 
            else 
                if istable(RDOSecureTable) && #RDOSecureTable > 0 && IsValid(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Owner"]) then 
                    if LocalPlayer() != RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Owner"] then 
                        Realistic_Radio.MainTable["Selected"] = 3
                    else 
                        Realistic_Radio.Notify(Realistic_Radio.GetSentence("cantjoinyoursecure"), 10)
                    end 
                end 
            end 
        end, 
        [KEY_DOWN] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 1 && (Realistic_Radio.MainTable["RDOButtonSelect"] + 1) <= #RDOSecureTable then 
                Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] + 1 
            elseif Realistic_Radio.MainTable["ScrollRadio"] < #RDOSecureTable - 2 then 
                Realistic_Radio.MainTable["ScrollRadio"] =  Realistic_Radio.MainTable["ScrollRadio"] + 1 
            end 
        end,
        [KEY_UP] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then 
                Realistic_Radio.MainTable["RDOButtonSelect"] = (Realistic_Radio.MainTable["RDOButtonSelect"]) - 1
            elseif Realistic_Radio.MainTable["ScrollRadio"] > 0 then 
                Realistic_Radio.MainTable["ScrollRadio"] =  Realistic_Radio.MainTable["ScrollRadio"] - 1  
            end 
        end  
    },
}

-- Get the Global Table with all Informations ( Frequency, Mute, Sound, Statut )
net.Receive("RDO:SetFrequencies", function()
	local Table = net.ReadTable()
    for k,v in pairs(Table) do
        Realistic_Radio.MainTable[k] = v 
    end 
    RDOFrequencies[0] = Table["Freq"]
    RDOFrequencies[2] = Table["Dispatch"]
end )

function Realistic_Radio.BaseFunction()
    -- BackGround Screen
    surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
    surface.SetMaterial( Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["background"] )
    surface.DrawTexturedRect( 0, 0, 500, 250 )

    if Realistic_Radio.MainTable["Statut"] then 
        if isfunction(Realistic_Radio.Application[Realistic_Radio.MainTable["Selected"]]) then 
            Realistic_Radio.Application[tonumber(Realistic_Radio.MainTable["Selected"])]() 
        end
    else 
        draw.DrawText(Realistic_Radio.GetSentence("radiooff"), "rdo_font_13", 249, 25, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
        draw.DrawText("[ "..Realistic_Radio.GetSentence("rightclick").." ]\n⦿ "..Realistic_Radio.GetSentence("turnon"), "rdo_font_7", 249, 110, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    end 
end 

local function MainMenu()
	-- Frequencies BackGround
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["frequencies"] )
	surface.DrawTexturedRect( 0, -2, 500, 212 )

	-- Create Freq Boutton 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 1 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plusover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plus"] )
	surface.DrawTexturedRect( 20, 149, 110, 60 )

	-- Join Freq Button 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 2 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["searchover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["search"] )
	surface.DrawTexturedRect( 140, 149, 110, 60 )

	-- Turn On/Off Button 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 3 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["quitover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["quit"])
	surface.DrawTexturedRect( 368, 149, 110, 60 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6

    RDOFrequencies = RDOFrequencies or {}
	draw.DrawText(math.ceil(RDOFrequencies[0] or 0).."."..math.ceil(RDOFrequencies[2] or 0), "rdo_font_1", 249, 16, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
end 

local function CreateChanel()
    if not isstring(RDOArrow) then RDOArrow = "➜" end 

    -- Play the Arrow Animation 
	RDOSpamArrow = RDOSpamArrow or CurTime()
	if RDOSpamArrow < CurTime() then 
		if RDOArrow == "➜" then RDOArrow = "" else RDOArrow = "➜" end 
		RDOSpamArrow = CurTime() + 0.5
    end 
    
	-- Chanel BackGround
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["chanelbackground"] )
	surface.DrawTexturedRect( -2, -5, 500, 236 )

	draw.DrawText(Realistic_Radio.GetSentence("createfreq"), "rdo_font_4", 250, 20, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
	draw.DrawText(math.ceil(RDOFrequencies[Realistic_Radio.MainTable["Selected"]])..".0", "rdo_font_2", 250, 80, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    draw.DrawText(TableText[1].." "..TableText[2].." "..TableText[3].." "..TableText[4], "rdo_font_5", 210, 155, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)

    if Realistic_Radio.MainTable["RDOButtonSelect"] == 1 then 
	    draw.DrawText(RDOArrow, "rdo_font_2", 80, 80, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    elseif Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then 
	    draw.DrawText(RDOArrow, "rdo_font_3", 110, 155, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    end 

	-- Join Freq Button 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 3 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plusover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plus"] )
	surface.DrawTexturedRect( 378, 155, 100, 55 )
end

local function PlaySoundRadio()
    if Realistic_Radio.DisableSound then return end

    RDOSound = CreateSound(LocalPlayer(), "rdo_sound/rdo_sound_radio01.wav" )
    RDOSound:Play()
    RDOSound:ChangeVolume(1, 1)
end 

local function JoinSecureFrequency()
    if not istable(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]) or not IsValid(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Owner"]) then 
        Realistic_Radio.MainTable["Selected"] = 0 
        Realistic_Radio.MainTable["RDOButtonSelect"] = 1
    end
    if not isstring(RDOArrow) then RDOArrow = "➜" end 

    -- Play the Arrow Animation 
	RDOSpamArrow = RDOSpamArrow or CurTime()
	if RDOSpamArrow < CurTime() then 
		if RDOArrow == "➜" then RDOArrow = "" else RDOArrow = "➜" end 
		RDOSpamArrow = CurTime() + 0.5
    end 

	-- Chanel BackGround
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["generaltext"] )
	surface.DrawTexturedRect( -2, -5, 500, 236 )
 
    surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
    surface.SetMaterial( Realistic_Radio.Colors["listplayer"] )
    surface.DrawTexturedRect( 20, 90, 460, 55 )

    draw.DrawText(Realistic_Radio.GetSentence("joinfreq"), "rdo_font_4", 250, 20, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    draw.DrawText("⦿ "..Realistic_Radio.GetSentence("insertpassword"), "rdo_font_7", 245, 155, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)

    draw.DrawText(RDOArrow, "rdo_font_4", 140, 90, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    draw.DrawText(TableText[1].." "..TableText[2].." "..TableText[3].." "..TableText[4], "rdo_font_6", 250, 90, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
end 

local function GetBaseFrequency()
    local TblResult = {}
    for k,v in pairs(Realistic_Radio.BaseFrequencies) do 
        if Realistic_Radio.BaseFrequencies[k]["Team"][team.GetName(LocalPlayer():Team())] then 
            TblResult[#TblResult + 1] = v 
        end 
    end 
    return TblResult
end 

local function RDOReadSecureFreqList()
    local list = {}
    local count = net.ReadUInt(16)
    for i = 1, count do
        list[i] = {
            ["Owner"] = net.ReadEntity(),
            ["Freq"] = net.ReadUInt(32),
            ["Password"] = net.ReadString(),
        }
    end
    return list
end

net.Receive("RDO:SecureFrequencies", function()
    local RDOUint = net.ReadUInt(5)
    if RDOUint == 1 then 
        -- Get all Secure Frequencies created by all players 
        if CheckBaseFrequency() then 
            RDOSecureTable = GetBaseFrequency()
        else
            RDOSecureTable = RDOReadSecureFreqList()
        end
    elseif RDOUint == 2 then 
        -- Get all Secure Frequencies and reset the password when the player joined a secure frequency
        RDOSecureTable = RDOReadSecureFreqList()
        TableText = string.ToTable("----")
        Realistic_Radio.MainTable["Selected"] = 0 
        Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
        RDOFrequencies[1] = 0 
    elseif RDOUint == 3 then 
        -- Reset the password when it was wrong
        TableText = string.ToTable("----")
    elseif RDOUint == 4 then 
        -- Play the sound if you can't hear players in the frequency 
        PlaySoundRadio()
        Realistic_Radio.MainTable["CanTalk"] = false 
        timer.Create("rdo_sound", SoundDuration( "rdo_sound_radio01.wav" ), 0, function()
            PlaySoundRadio()
        end ) 
    elseif RDOUint == 5 then 
        Realistic_Radio.MainTable["CanTalk"] = true 
        Realistic_Radio.MainTable["Selected"] = 0 
        RDOSecureTable = {}
        timer.Remove("rdo_sound") 
        if RDOSound then RDOSound:Stop() end 
    end 
end )

local function ListSecureFrequency()
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["generaltext"] )
	surface.DrawTexturedRect( -2, -5, 500, 236 )

    draw.DrawText(Realistic_Radio.GetSentence("joinfreq"), "rdo_font_4", 250, 20, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)

    if istable(RDOSecureTable) && #RDOSecureTable > 0 then 

        for i=1, #RDOSecureTable do 
            i = i - Realistic_Radio.MainTable["ScrollRadio"]
            if i <= 2 && i > 0 then 
                surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
                surface.SetMaterial( Realistic_Radio.Colors["listplayer"] )
                surface.DrawTexturedRect( 20, 80 * ( i *0.9 ) + 10, 460, 55 )

                if IsValid(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"]) && RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"] == LocalPlayer() then 
                    draw.DrawText("⦿ "..Realistic_Radio.GetSentence("yourfreq").." ( *"..(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Password"] or "xxxx").."  )", "rdo_font_7", 40, 80 * ( i *0.9 ) + 15, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_LEFT)  
                else 
                    draw.DrawText("⦿ "..Realistic_Radio.GetSentence("freq").." : "..(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Freq"] or RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Frequency"]).."."..(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Dispatch"] or 0), "rdo_font_7", 40, 80 * ( i *0.9 ) + 15, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_LEFT)  
                end 
            end  
        end 
        if #RDOSecureTable >= 1 then  
            surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
            surface.SetMaterial( Realistic_Radio.Colors["arrow"] )
            surface.DrawTexturedRect( 422, 80 * ( Realistic_Radio.MainTable["RDOButtonSelect"] *0.9 ) + 13, 48, 48 )
        end 
    else 
        draw.DrawText(Realistic_Radio.GetSentence("nothingfreq"), "rdo_font_7", 250, 110, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    end 
end 

-- Play a Sound when you start talking with the radio 
hook.Add("PlayerStartVoice", "RDO:PlayerStartVoice", function(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    if not ply:HasWeapon("weapon_rdo_radio") then return end 
    if not Realistic_Radio.MainTable["CanTalk"] or not Realistic_Radio.MainTable["Statut"] then return end 
    if not istable(RDOPlayersSound) then RDOPlayersSound = {} end 
    if not istable(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]]) then RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] = {} end 
    if tonumber(Realistic_Radio.MainTable["Freq"]) == 0 then return end 

    if not Realistic_Radio.MainTable["Mute"] then 
        if not Realistic_Radio.MainTable["StopSound"] or ( ply == LocalPlayer() && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer())) then     
            if not Realistic_Radio.DisableSound then
                RDOSoundOn = CreateSound(LocalPlayer(), "rdo_sound/mic_click_self_on.wav" )
                RDOSoundOn:Play()
                RDOSoundOn:ChangeVolume(1, 0.05)
            end
        end 
    end 
    if not table.HasValue(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]], ply) then 
        if ply == LocalPlayer() && not Realistic_Radio.MainTable["Mute"] && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer()) then 
            RDOPlayersSound[Realistic_Radio.MainTable["Freq"]][#RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] + 1] = ply
        elseif ply != LocalPlayer() && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer()) then
            RDOPlayersSound[Realistic_Radio.MainTable["Freq"]][#RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] + 1] = ply
        end 
    end 
end )

-- Play a Sound when you stop talking with the radio 
hook.Add("PlayerEndVoice", "RDOPlayerEndVoice", function(ply) 
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    if not Realistic_Radio.MainTable["CanTalk"] or not Realistic_Radio.MainTable["Statut"] then return end 
    if not istable(RDOPlayersSound) then RDOPlayersSound = {} end 
    if not istable(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]]) then RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] = {} end 
    if tonumber(Realistic_Radio.MainTable["Freq"]) == 0 then return end 

    if table.HasValue(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]], ply) then 
        table.RemoveByValue(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]], ply)
        ply.LerpTalk = 0
    end 
    if not Realistic_Radio.MainTable["Mute"] then 
        if not Realistic_Radio.MainTable["StopSound"] or ply == LocalPlayer() && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer()) then 
            if not Realistic_Radio.DisableSound then
                RDOSoundOff = CreateSound(LocalPlayer(), "rdo_sound/mic_click_self_off.wav" )
                RDOSoundOff:Play()
                RDOSoundOff:ChangeVolume(1, 0.1)
            end
        end 
    end 
end )

-- Remove the scroll when you manipulate the radio
hook.Add("PlayerBindPress", "RDO:PlayerBindPress2", function(pPlayer, sBind, bPressed)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    local weapon = ply:GetActiveWeapon()

    if IsValid(weapon) && weapon:IsWeapon() && weapon:GetClass() == "weapon_rdo_radio" && weapon:GetNWBool("rdo_manipulate") then  
        if sBind == "invnext" or sBind == "invprev" then  
            return true 
        end 
    end 
end )

-- Set frequency when you scroll with your mouse
hook.Add("InputMouseApply", "RDO:InputMouseApply", function(cmd)
    if not Realistic_Radio.MainTable["Statut"] then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or not weapon:IsWeapon() then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58

    if weapon:GetNWBool("rdo_manipulate") then 
        local mouseWheel = cmd:GetMouseWheel()
        if mouseWheel == -1 or mouseWheel == 1 then

            local wheel = mouseWheel/7

            RDOFrequencies = RDOFrequencies or {}
            Realistic_Radio.MainTable["Selected"] = Realistic_Radio.MainTable["Selected"] or 0
            RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = RDOFrequencies[Realistic_Radio.MainTable["Selected"]] or 0

            if not CheckBaseFrequency() then 
                local RDOFreq = RDOFrequencies[Realistic_Radio.MainTable["Selected"]] + wheel
                if RDOFreq >= 0 && RDOFreq <= Realistic_Radio.MaxFrequencies then
                    RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = RDOFreq
                end 
            else 
                if RDOFrequencies[2] + wheel >= 0 && RDOFrequencies[2] + wheel <= 9 then 
                    RDOFrequencies[2] = RDOFrequencies[2] + wheel
                end 
            end 
            weapon:SendWeaponAnim(ACT_VM_DRAW_DEPLOYED)
            -- Timer for send only one time the information 
            if Realistic_Radio.MainTable["Selected"] == 0 then 
                timer.Create("rdo_radio_freqencies", 0.5, 1, function()
                    if timer.Exists("rdo_sound") then timer.Remove("rdo_sound") end 
                    if RDOSound then RDOSound:Stop() end  
                    Realistic_Radio.MainTable["CanTalk"] = true 
                    net.Start("RDO:SetFrequencies")
                        net.WriteUInt(1, 5)
                        net.WriteUInt(math.ceil(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]), 32)
                        net.WriteUInt(math.ceil(RDOFrequencies[2] or 0), 32)
                    net.SendToServer()
                end )
            end 
        end 
	end 
end)

-- This hook permit to use the menu && enter number with keys
hook.Add( "PlayerButtonDown", "RDO:PlayerButtonDown", function( ply, b )
    if not Realistic_Radio.MainTable["Statut"] then return end
    if not IsValid(LocalPlayer()) then return end
    if not LocalPlayer():HasWeapon("weapon_rdo_radio") then return end
    if not isnumber(RDOId) then RDOId = 0 end

    -- Change Settings Mute / StopSound / Turn On or Off the radio 
    if b == tonumber(Realistic_Radio.MainTable["KeyMuteMicro"]) or b == tonumber(Realistic_Radio.MainTable["KeyMuteSound"]) then

        RDOAntiSpam = RDOAntiSpam or CurTime()
        if RDOAntiSpam > CurTime() then return end 
        RDOAntiSpam = CurTime() + 0.001
        
        surface.PlaySound( "UI/buttonclick.wav" )
        net.Start("RDO:SetFrequencies")
            net.WriteUInt(2, 5)
            net.WriteString(b == tonumber(Realistic_Radio.MainTable["KeyMuteMicro"]) and "Mute" or b == tonumber(Realistic_Radio.MainTable["KeyMuteSound"]) and "StopSound")
        net.SendToServer()
    end 

    local weapon = LocalPlayer():GetActiveWeapon()
    if not IsValid(weapon) or not weapon:IsWeapon() then return end

    if weapon:GetNWBool("rdo_manipulate") then 
        RDOAntiSpam = RDOAntiSpam or CurTime()
        if RDOAntiSpam > CurTime() then return end 
        RDOAntiSpam = CurTime() + 0.001
        
        if istable(RDOButtonFunction[Realistic_Radio.MainTable["Selected"]]) && isfunction(RDOButtonFunction[Realistic_Radio.MainTable["Selected"]][b]) then 
            RDOButtonFunction[Realistic_Radio.MainTable["Selected"]][b]() 
        end 
        -- Write a Number / Remove a number of the password 
        if Realistic_Radio.MainTable["Selected"] == 1 or Realistic_Radio.MainTable["Selected"] == 3 then 
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 2 or Realistic_Radio.MainTable["Selected"] == 3 then 
                if isnumber(Realistic_Radio.NumberKey[b]) then 
                    -- Replace the First Character by the number 
                    for i=1, #TableText do 
                        if TableText[i] == "-" then 
                            TableText[i] = Realistic_Radio.NumberKey[b]
                            break 
                        end 
                    end 
                    -- Join the secure chanel when you have write the 4 numbers
                    if Realistic_Radio.MainTable["Selected"] == 3 && TableText[1] != "-" && TableText[2] != "-" && TableText[3] != "-" && TableText[4] != "-" then 
                        if istable(RDOSecureTable) && IsValid(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"]) then
                            net.Start("RDO:SecureFrequencies")
                                net.WriteUInt(2, 5)
                                net.WriteEntity(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"])
                                net.WriteString(TableText[1]..TableText[2]..TableText[3]..TableText[4])
                            net.SendToServer()
                        end 
                    end 

                elseif b == KEY_BACKSPACE then 
                    -- Remove one Numbers of the Password
                    RDOId = 0 
                    for i=0, 4 do 
                        if TableText[4-i] != "-" then 
                            TableText[4-i] = "-"
                            RDOId = RDOId + 1 
                            if RDOId == 4 then 
                                timer.Simple(0, function()
                                    RDOId = 0 
                                end) 
                            end 
                            break 
                        end 
                    end 
                    if RDOId == 0 then 
                        if Realistic_Radio.MainTable["Selected"] == 3 then 
                            Realistic_Radio.MainTable["Selected"] = 2
                        else 
                            RDOFrequencies[1] = 0 
                            Realistic_Radio.MainTable["Selected"] = 0
                            Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
                        end 
                    end 
                end
            end 
        end 

        -- Write a number for choose the frequency 
        if Realistic_Radio.MainTable["Selected"] == 1 then 
            if Realistic_Radio.MainTable["RDOButtonSelect"] != 1 then return end 
        end 

        if isnumber(Realistic_Radio.NumberKey[b]) then 
            weapon:SendWeaponAnim(ACT_VM_DRAW_DEPLOYED)
            RDOTimeRemove = RDOTimeRemove or CurTime()
            if not CheckBaseFrequency() then if RDOTimeRemove < CurTime() then RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = "" end end 
            RDOTimeRemove = CurTime() + 1
            if Realistic_Radio.MainTable["Selected"] == 0 then 
                timer.Create("rdo_changefrequency", 0.1, 0, function()
                    if RDOTimeRemove < CurTime() then   
                        if timer.Exists("rdo_sound") then timer.Remove("rdo_sound") end 
                        if timer.Exists("rdo_changefrequency") then timer.Remove("rdo_changefrequency") end 
                        if RDOSound then RDOSound:Stop() end 
                        Realistic_Radio.MainTable["CanTalk"] = true

                        local dispatch = tonumber(RDOFrequencies[2]) or 0
                        if not isnumber(dispatch) then dispatch = 0 end

                        net.Start("RDO:SetFrequencies")
                            net.WriteUInt(1, 5)
                            net.WriteUInt(RDOFrequencies[Realistic_Radio.MainTable["Selected"]], 32)
                            net.WriteUInt(dispatch, 32)
                        net.SendToServer() 
                    end 
                end ) 
            end 
            if RDOFrequencies[Realistic_Radio.MainTable["Selected"]] == 0 or RDOFrequencies[Realistic_Radio.MainTable["Selected"]] == 1 then RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = "" end 
            
            if not CheckBaseFrequency() then 
                if  Realistic_Radio.MainTable["Selected"] != 0 && Realistic_Radio.MainTable["Selected"] != 1 then return end 
                if isnumber(tonumber(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b])) && tonumber(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b]) <= Realistic_Radio.MaxFrequencies && tostring(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b]) != "00" then 
                    RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b]
                end 
            else 
                RDOFrequencies[2] = Realistic_Radio.NumberKey[b]
            end 
        end 
    end 
end)

-- ---------------------------------------------------------------------------
-- HUD de la radio (refait le 24/09/2026 dans la charte du serveur, comme les HUD
-- des pompiers et du PPA) : une seule ligne en haut a gauche (sans fond depuis
-- le 13/12/2026) : canal + frequence, icone micro + touche, icone son + touche
-- (barrees quand coupes). Les joueurs qui parlent s'affichent a droite, sur la
-- meme ligne (plus de liste qui descend sur les autres HUD).
-- Position : Realistic_Radio.PosXY (fractions de l'ecran, 0 / 0 = en haut a gauche).
-- ---------------------------------------------------------------------------
local RDO_K = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Ambre = Color(255, 177, 85),
    Rose = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
}

local tRDOPolices = {}
local function RDOPolice(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tRDOPolices[sCle] then return tRDOPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "RDO_HUD_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tRDOPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "RDO:Polices", function() tRDOPolices = {} end)

local function RX(v) return math.Round(v / 1920 * ScrW()) end

-- Trait epais (sommets dans le sens horaire pour DrawPoly)
local tRDOTrait = { {}, {}, {}, {} }
local function RDOTrait(x1, y1, x2, y2, e, c)
    local dx, dy = x2 - x1, y2 - y1
    local l = math.sqrt(dx * dx + dy * dy)
    if l <= 0 then return end
    local nx, ny = dy / l * e / 2, -dx / l * e / 2
    tRDOTrait[1].x, tRDOTrait[1].y = x1 + nx, y1 + ny
    tRDOTrait[2].x, tRDOTrait[2].y = x2 + nx, y2 + ny
    tRDOTrait[3].x, tRDOTrait[3].y = x2 - nx, y2 - ny
    tRDOTrait[4].x, tRDOTrait[4].y = x1 - nx, y1 - ny
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tRDOTrait)
end

-- Arc epais de a0 a a1 (degres, 0 = droite, sens horaire a l'ecran)
local tRDOArc = { {}, {}, {}, {} }
local function RDOArc(x, y, r, e, a0, a1, c)
    local n = math.max(3, math.ceil(math.abs(a1 - a0) / 12))
    draw.NoTexture()
    surface.SetDrawColor(c)
    for i = 0, n - 1 do
        local b0, b1 = math.rad(a0 + (a1 - a0) * i / n), math.rad(a0 + (a1 - a0) * (i + 1) / n)
        local c0, s0, c1, s1 = math.cos(b0), math.sin(b0), math.cos(b1), math.sin(b1)
        tRDOArc[1].x, tRDOArc[1].y = x + c0 * (r + e / 2), y + s0 * (r + e / 2)
        tRDOArc[2].x, tRDOArc[2].y = x + c1 * (r + e / 2), y + s1 * (r + e / 2)
        tRDOArc[3].x, tRDOArc[3].y = x + c1 * (r - e / 2), y + s1 * (r - e / 2)
        tRDOArc[4].x, tRDOArc[4].y = x + c0 * (r - e / 2), y + s0 * (r - e / 2)
        surface.DrawPoly(tRDOArc)
    end
end

-- Pictogrammes dessines (pas d'image a telecharger), s = taille en pixels
local function RDOIconeMicro(x, y, s, c, bCoupe)
    local e = math.max(2, s * 0.1)
    draw.RoundedBox(s * 0.17, x - s * 0.17, y - s * 0.5, s * 0.34, s * 0.62, c)
    RDOArc(x, y - s * 0.02, s * 0.3, e, 0, 180, c)
    RDOTrait(x, y + s * 0.28, x, y + s * 0.44, e, c)
    RDOTrait(x - s * 0.2, y + s * 0.46, x + s * 0.2, y + s * 0.46, e, c)
    if bCoupe then RDOTrait(x - s * 0.42, y - s * 0.48, x + s * 0.42, y + s * 0.48, e * 1.2, RDO_K.Rose) end
end

local tRDOHp = { {}, {}, {}, {} }
local function RDOIconeSon(x, y, s, c, bCoupe, bOmbre)
    local e = math.max(2, s * 0.09)
    local g = x - s * 0.12
    draw.RoundedBox(0, g - s * 0.34, y - s * 0.14, s * 0.18, s * 0.28, c)
    tRDOHp[1].x, tRDOHp[1].y = g - s * 0.16, y - s * 0.14
    tRDOHp[2].x, tRDOHp[2].y = g + s * 0.1, y - s * 0.4
    tRDOHp[3].x, tRDOHp[3].y = g + s * 0.1, y + s * 0.4
    tRDOHp[4].x, tRDOHp[4].y = g - s * 0.16, y + s * 0.14
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tRDOHp)
    if bOmbre then return end
    if bCoupe then
        RDOTrait(x + s * 0.14, y - s * 0.16, x + s * 0.44, y + s * 0.16, e, RDO_K.Rose)
        RDOTrait(x + s * 0.14, y + s * 0.16, x + s * 0.44, y - s * 0.16, e, RDO_K.Rose)
    else
        RDOArc(g + s * 0.12, y, s * 0.2, e, -45, 45, c)
        RDOArc(g + s * 0.12, y, s * 0.38, e, -45, 45, c)
    end
end

local function RDONomTouche(iTouche)
    local s = input.GetKeyName(tonumber(iTouche) or 0) or "?"
    return string.upper(string.sub(s, 1, 1))
end

-- SUNSET 13/12/2026 : style "Epure" (outils communs Sunset.Epure de la lib Sunset). Plus de
-- capsule : une ligne sans fond, trait vert (rouge quand le micro est coupe), canal,
-- frequence, micro + touche, son + touche. Les joueurs qui parlent suivent sur la meme
-- ligne (point vert + nom). En haut a gauche, la ligne se range sous le rappel des
-- touches et au-dessus des notifications (Sunset.Epure.Pile).
local cRDOOmbre = Color(0, 0, 0, 170)

hook.Add("DrawOverlay", "RDO:DrawOverlayRadio", function()
    if not Realistic_Radio.MainTable["Statut"] then return end
    if Realistic_Radio.MainTable["HUDTurnOff"] then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    local T = Realistic_Radio.MainTable
    local iFreq = T["Freq"] or 0
    local sCanal = string.upper(string.sub(Realistic_Radio.ChanelName[iFreq] or "Radio", 1, 20))
    local sFreq = iFreq .. "." .. (T["Dispatch"] or 0) .. " MHz"
    local bMute, bSilence = T["Mute"] and true or false, T["StopSound"] and true or false

    local fCanal, fFreq = RDOPolice("Bold", 15), RDOPolice("Bold", 14)
    local h, ico = RX(22), RX(17)
    local fX, fY = Realistic_Radio.PosXY[1] or 0, Realistic_Radio.PosXY[2] or 0
    local x = math.Round(ScrW() * fX) + RX(25)
    local y = (fX == 0 and fY == 0) and E.Pile("hg", "radio", 2, h) or (math.Round(ScrH() * fY) + RX(18))
    local cy = y + h / 2
    local sP, sG = RDONomTouche(T["KeyMuteMicro"]), RDONomTouche(T["KeyMuteSound"])
    local o1, o2 = math.max(1, RX(1)), math.max(1, RX(2))

    local cx = x + E.Trait(x, y, h, bMute and RDO_K.Rose or RDO_K.Vert) + RX(10)
    cx = cx + E.Texte(sCanal, fCanal, cx, cy, RDO_K.Texte) + RX(8)
    cx = cx + E.Texte(sFreq, fFreq, cx, cy, RDO_K.Ambre) + RX(16)

    RDOIconeMicro(cx + ico / 2 + o1, cy + o2, ico, cRDOOmbre, false)
    RDOIconeMicro(cx + ico / 2, cy, ico, bMute and E.cGris or RDO_K.Texte, bMute)
    cx = cx + ico + RX(5)
    cx = cx + E.Touche(cx, cy, sP, 12) + RX(14)
    RDOIconeSon(cx + ico / 2 + o1, cy + o2, ico, cRDOOmbre, true, true)
    RDOIconeSon(cx + ico / 2, cy, ico, bSilence and E.cGris or RDO_K.Texte, bSilence)
    cx = cx + ico + RX(5)
    cx = cx + E.Touche(cx, cy, sG, 12)

    -- joueurs qui parlent : point vert + nom, sur la meme ligne
    local tParlent = istable(RDOPlayersSound) and RDOPlayersSound[iFreq]
    if not istable(tParlent) then return end
    local px = cx + RX(18)
    local fNom = RDOPolice("Bold", 14)
    local nVus, nCaches = 0, 0
    for k, v in pairs(tParlent) do
        if IsValid(v) and (not v:IsSpeaking() or not v:Alive()) then tParlent[k] = nil end
        local bAffiche = IsValid(v) and tParlent[k] and (not bSilence or v == ply)
        local sNom, pw
        if bAffiche then
            sNom = Realistic_Radio.SeePlayerName and string.sub(v:Name(), 1, 16) or (v == ply and string.sub(v:Name(), 1, 16) or "********")
            pw = RX(8) + RX(7) + E.Largeur(sNom, fNom)
            -- 2 noms au plus, et jamais jusqu'a la barre d'infos du haut du HUD du serveur
            if nVus >= 2 or px + pw > RX(620) then nCaches = nCaches + 1 bAffiche = false end
        end
        if bAffiche then
            nVus = nVus + 1
            local fPouls = 0.5 + 0.5 * math.abs(math.sin(RealTime() * 6 + k))
            local r = RX(4)
            draw.RoundedBox(r + 1, px - 1, cy - r - 1, r * 2 + 2, r * 2 + 2, cRDOOmbre)
            surface.SetAlphaMultiplier(0.45 + 0.55 * fPouls)
            draw.RoundedBox(r, px, cy - r, r * 2, r * 2, RDO_K.Vert)
            surface.SetAlphaMultiplier(1)
            E.Texte(sNom, fNom, px + RX(8) + RX(7), cy, RDO_K.Texte)
            px = px + pw + RX(14)
        end
    end
    if nCaches > 0 then
        E.Texte("+" .. nCaches, fNom, px, cy, E.cGris)
    end
end)

local SettingsFrame
local function OpenOption()
    local W,H = ScrW(), ScrH()

    LoadSettings()

    if IsValid(SettingsFrame) then return end
    SettingsFrame = vgui.Create("DFrame")
    SettingsFrame:SetSize(W*0.14, H*0.3)
    SettingsFrame:Center()
    SettingsFrame:MakePopup()
    SettingsFrame:ShowCloseButton(false)
    SettingsFrame:SetTitle("")
    SettingsFrame.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Radio.Colors["white"] )
        surface.SetMaterial( Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["keysettingback"] )
        surface.DrawTexturedRect( 0, 0, w, h )

        draw.DrawText("Keys Settings", "rdo_font_12", w*0.05, h*0.015, Realistic_Radio.Colors["white"], TEXT_ALIGN_LEFT)

        draw.DrawText("Mute Micro Key", "rdo_font_12", w/2, h*0.14, Realistic_Radio.Colors["white"], TEXT_ALIGN_CENTER)
        draw.DrawText("Mute Sound Key", "rdo_font_12", w/2, h*0.44, Realistic_Radio.Colors["white"], TEXT_ALIGN_CENTER)

        draw.DrawText("Activate / Desactivate HUD", "rdo_font_12", w*0.14, H*0.24, Realistic_Radio.Colors["white"], TEXT_ALIGN_LEFT) 
    end 

    local Binder1 = vgui.Create("DBinder", SettingsFrame)
    Binder1:SetSize(W*0.13, 50)
    Binder1:SetPos(W*0.005, H*0.065)
    Binder1:SetTextColor(Realistic_Radio.Colors["white"])
    function Binder1:OnChange(num)
        Realistic_Radio.MainTable["KeyMuteMicro"] = num
        SaveSettings()
    end
    Binder1.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0,0,0,100))
    end
    if isnumber(Realistic_Radio.MainTable["KeyMuteMicro"]) then
        Binder1:SetValue(Realistic_Radio.MainTable["KeyMuteMicro"])
    end

    local Binder2 = vgui.Create("DBinder", SettingsFrame)
    Binder2:SetSize(W*0.13, 50)
    Binder2:SetPos(W*0.005, H*0.155)
    Binder2:SetTextColor(Realistic_Radio.Colors["white"])
    function Binder2:OnChange(num)
        Realistic_Radio.MainTable["KeyMuteSound"] = num
        SaveSettings()
    end
    Binder2.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0,0,0,100))
    end 
    if isnumber(Realistic_Radio.MainTable["KeyMuteSound"]) then
        Binder2:SetValue(Realistic_Radio.MainTable["KeyMuteSound"])
    end

    local checkBox = vgui.Create("DCheckBox", SettingsFrame)
    checkBox:SetPos(W*0.007, H*0.24) 
    checkBox:SetValue(false)
    function checkBox:OnChange(num)
        Realistic_Radio.MainTable["HUDTurnOff"] = num
        SaveSettings()
    end
    checkBox:SetValue(Realistic_Radio.MainTable["HUDTurnOff"])

    local close = vgui.Create("DButton", SettingsFrame)
    close:SetSize(W*0.02, W*0.02)
    close:SetPos(SettingsFrame:GetWide()*0.85, H*-0.005)
    close:SetText("X")
    close:SetTextColor(Realistic_Radio.Colors["white"])
    close:SetFont("rdo_font_8")
    close.Paint = function() end 
    close.DoClick = function() SettingsFrame:Remove() end 
end

net.Receive("RDO:Other", function()
    local UInt = net.ReadUInt(5)
    if UInt == 1 then 
        local String = net.ReadString()
        local Ply = net.ReadEntity()
        chat.AddText(Realistic_Radio.ColorTextFreq, Realistic_Radio.GetSentence("freq").." ["..(Realistic_Radio.MainTable["Freq"] or 0).."."..(Realistic_Radio.MainTable["Dispatch"] or 0).."] - ", Realistic_Radio.ColorTextMessage, Ply:Name().." :"..String)
    elseif UInt == 2 then 
        Realistic_Radio.TutorialMenu()
    elseif UInt == 3 then 
        OpenOption()
    end 
end )

-- Initialize All Applications 
Realistic_Radio.Application = {
    [0] = function()
        MainMenu()
    end,
    [1] = function()
        CreateChanel()
    end,
    [2] = function()
        ListSecureFrequency()
    end, 
    [3] = function()
        JoinSecureFrequency()
    end, 
}

local function UpdateTutorial(RDOTutorialId, DScroll)
    local RespX, RespY = ScrW(), ScrH()
    DScroll:Clear()
    for k,v in ipairs(Realistic_Radio.Tutorial[RDOTutorialId]["KeyTutorial"]) do 
        local DPanel = vgui.Create("DPanel", DScroll)
        DPanel:SetSize(0,RespY*0.078)
        DPanel:Dock(TOP)
        DPanel.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Radio.Colors["white"] )
            surface.SetMaterial( Realistic_Radio.Colors["tutoriallign"] )
            surface.DrawTexturedRect(  0, -8, RespX*0.255, RespY*0.092 )

            surface.SetDrawColor( Realistic_Radio.Colors["white"] )
            surface.SetMaterial( v.KeyImage )
            surface.DrawTexturedRect(  RespX*0.005, RespY*0.008, RespX*0.036, RespX*0.036 )
        end 

        local Text = vgui.Create("RichText", DPanel)
		Text:SetSize(RespX*0.1565, RespX*0.035)
		Text:SetPos(RespX*0.049, RespY*0.008)
		Text:InsertColorChange(255, 255, 255, 255)
		Text:AppendText(v.Text)
		Text:SetContentAlignment(7)
        Text:SetVerticalScrollbarEnabled(false)
        function Text:PerformLayout(w, h)
			self:SetFontInternal("rdo_font_12")
		end
    end 
end 
 
function Realistic_Radio.TutorialMenu()
    local RespX, RespY = ScrW(), ScrH()
    local RDOTutorialId = 1
    if IsValid(RDOTutorialMenu) then RDOTutorialMenu:Remove() end 

    RDOTutorialMenu = vgui.Create("DFrame")
    RDOTutorialMenu:SetSize(RespX*0.26,RespY * 0.555)
    RDOTutorialMenu:Center()
    RDOTutorialMenu:SetDraggable(false)
    RDOTutorialMenu:ShowCloseButton(false)
    RDOTutorialMenu:SetTitle("")
    RDOTutorialMenu:MakePopup()
    RDOTutorialMenu.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Radio.Colors["white"] )
        surface.SetMaterial( Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["tutobackground"] )
        surface.DrawTexturedRect(  0, 0, w, h )

        surface.SetDrawColor( Realistic_Radio.Colors["white"] )
        surface.SetMaterial( Realistic_Radio.Tutorial[RDOTutorialId]["Image"] )
        surface.DrawTexturedRect(  w*0.0585, h*0.125, w*0.885, h*0.405 )

        draw.RoundedBox(8, RespX*0.021, RespY*0.02, RespX*0.215, RespY*0.035, Realistic_Radio.Colors["white24280"])
        draw.DrawText("⦿ "..Realistic_Radio.GetSentence("tutorialtitle").." ⦿", "rdo_font_11", w/2, h*0.042, Realistic_Radio.Colors["white242"], TEXT_ALIGN_CENTER)
    end 

    local DScroll = vgui.Create("DScrollPanel", RDOTutorialMenu)
    DScroll:SetSize(RespX*0.214, RespY*0.152)
    DScroll:SetPos(RespX*0.023, RespY*0.31)

    local sbar = DScroll:GetVBar()
    sbar:SetSize(RespX*0.0028, 0)
    function sbar:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["black41100"])
    end
    function sbar.btnUp:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["black41100"])
    end
    function sbar.btnDown:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["black41100"])
    end
    function sbar.btnGrip:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["white242200"])
    end

    UpdateTutorial(RDOTutorialId, DScroll)

    local ButtonBefore = vgui.Create("DButton", RDOTutorialMenu)
    ButtonBefore:SetSize(RespX*0.109, RespY*0.04)
    ButtonBefore:SetPos(RespX*0.02, RespY*0.485)
    ButtonBefore:SetText(Realistic_Radio.GetSentence("beforetutorial"))
    ButtonBefore:SetFont("rdo_font_10")
    ButtonBefore:SetTextColor(Realistic_Radio.Colors["white242"])
    ButtonBefore.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Realistic_Radio.Colors["white24280"])
    end 
    ButtonBefore.DoClick = function()
        if RDOTutorialId > 1 then 
            RDOTutorialId = RDOTutorialId - 1 
            UpdateTutorial(RDOTutorialId, DScroll)
        end 
    end 

    local ButtonNext = vgui.Create("DButton", RDOTutorialMenu)
    ButtonNext:SetSize(RespX*0.109, RespY*0.04)
    ButtonNext:SetPos(RespX*0.131, RespY*0.485)
    ButtonNext:SetText(Realistic_Radio.GetSentence("nexttutorial"))
    ButtonNext:SetFont("rdo_font_10")
    ButtonNext:SetTextColor(Realistic_Radio.Colors["white242"])
    ButtonNext.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Realistic_Radio.Colors["white24280"])
    end 
    ButtonNext.DoClick = function()
        if RDOTutorialId < #Realistic_Radio.Tutorial then 
            RDOTutorialId = RDOTutorialId + 1 
            UpdateTutorial(RDOTutorialId, DScroll)
        end 
    end 

    local CloseButton = vgui.Create("DButton", RDOTutorialMenu)
    CloseButton:SetSize(RespX*0.01, RespX*0.01)
    CloseButton:SetPos(RDOTutorialMenu:GetWide()*0.95, RespY*0.009)
    CloseButton:SetText("X")
    CloseButton:SetFont("rdo_font_10")
    CloseButton:SetTextColor(Realistic_Radio.Colors["white242"])
    CloseButton.DoClick = function()
        RDOTutorialMenu:Remove()
    end 
    CloseButton.Paint = function() end 
end  

concommand.Add("RDOSettings", function(ply, cmd, args)
    OpenOption()
end)

function RDOPanel(panel, test)
	panel:AddControl("button", {Label = "Realistic Radio Settings", command="RDOSettings"})
end

hook.Add("PopulateToolMenu", "RDO:PopulateToolMenu", function()
	spawnmenu.AddToolMenuOption("Options", "Realistic Radio", "Radio Key Settings", "RDO Key Settings", "", "", RDOPanel)
end)

timer.Simple(1, function()
    LoadSettings()
end )

