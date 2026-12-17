-- oink.industries
-- lua source: addons/opti_gms_bank/lua/entities/br_vault/cl_init.lua
include("shared.lua");

net.Receive("BR_PlayMusic", function()
		BR_PlayingMusic = true;

		BR_CurrentMusic = CreateSound(LocalPlayer(), BR_RobberyMusic);
		BR_CurrentMusic:Play();
		BR_CurrentMusic:ChangeVolume(BR_RobberyMusic_Volume, 0);
end);
net.Receive("BR_StopMusic", function()
	if (BR_PlayingMusic) then
		BR_PlayingMusic = false;

		if (BR_CurrentMusic) then
			BR_CurrentMusic:FadeOut(BR_RobberyMusic_FadeTime);
		end;
	end;
end);

-- Reconstructs and prints a chat message sent via BR_SendChat (replaces SendLua).
net.Receive("BR_Chat", function()
	local n = net.ReadUInt(8);
	local parts = {};
	for i = 1, n do
		if net.ReadBool() then
			parts[i] = net.ReadColor();
		else
			parts[i] = net.ReadString();
		end;
	end;
	chat.AddText(unpack(parts));
end);

-- Plays a sound locally (replaces SendLua + LocalPlayer():EmitSound).
net.Receive("BR_Sound", function()
	local snd = net.ReadString();
	local ply = LocalPlayer();
	if IsValid(ply) then
		ply:EmitSound(snd);
	end;
end);

surface.CreateFont("bankFontCity", {
	font = "Arial",
	size = 60,
	weight = 800,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
});

surface.CreateFont("bankFontName", {
	font = "Arial",
	size = 50,
	weight = 800,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
});

surface.CreateFont("bankFont", {
	font = "Arial",
	size = 30,
	weight = 800,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
});

-- Color constants hoisted out of ENT:Draw() so they are allocated once at load
-- instead of rebuilt every frame (less GC pressure on every client).
local COL_OUTLINE = Color(25, 25, 25, 100);
local COL_GREEN   = Color(60, 220, 108, 255);
local COL_RED     = Color(155, 0, 0, 255);
local COL_WHITE   = Color(255, 255, 255, 255);
local COL_VALUE   = Color(167, 212, 64, 255);
local COL_POLICE  = Color(203, 121, 137, 255);
local COL_ALERT   = Color(255, 25, 25, 255);

function ENT:Initialize()

end;

function ENT:Draw()
	self:DrawModel();

	local pos = self:GetPos()
	local ang = self:GetAngles()

	local vaultColor;

	if (self:GetNW2Float("moneyStored")>0) then
		vaultColor = COL_GREEN;
	else
		vaultColor = COL_RED;
	end;
	
	ang:RotateAroundAxis(ang:Up(), 90);
ang:RotateAroundAxis(ang:Forward(), 90);
if LocalPlayer():GetPos():DistToSqr(pos) < (BR_DrawDistance * BR_DrawDistance) then
	-- objet 3D du coffre (sunseteasy_pnj_objets) : le texte va sur l'ecran du haut
	local objet = SunsetPNJObjets and SunsetPNJObjets.Infos(self)
	cam.Start3D2D(pos+ang:Up()*30.35+self:GetUp()*(objet and objet.texte_z or 0), ang, 0.15)
		draw.SimpleTextOutlined(BR_BankName, "bankFontCity", -5, -395, BR_BankNameColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		draw.SimpleTextOutlined("Coffre-fort", "bankFontName", -5, -352.5, vaultColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		draw.SimpleTextOutlined("Citoyens :", "bankFont", -185, -310, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		draw.SimpleTextOutlined(""..self:GetNW2Float("citizens").." ("..self:GetNW2Float("moneyPerCitizen").."$/1)", "bankFont", -10, -310, COL_VALUE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);		
		
		draw.SimpleTextOutlined("Revenu :", "bankFont", -185, -280, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		draw.SimpleTextOutlined("+"..(self:GetNW2Float("moneyPerCitizen")*self:GetNW2Float("citizens")).."$ ("..self:GetNW2Float("timeIncome").."s)", "bankFont", 0, -280, COL_VALUE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
					
		draw.SimpleTextOutlined("Argent :", "bankFont", -185, -250, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		draw.SimpleTextOutlined(self:GetNW2Float("moneyStored").."$", "bankFont", -8.5, -250, COL_VALUE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);	
		
		draw.SimpleTextOutlined("Policiers :", "bankFont", -185, -190, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		if (self:GetNW2Float("police")>0) then
			draw.SimpleTextOutlined(""..self:GetNW2Float("police").." ("..self:GetNW2Float("moneyPerCop").."$/1)", "bankFont", -32, -190, COL_POLICE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);								
		else
			draw.SimpleTextOutlined("0 (0$/1)", "bankFont", -32, -190, COL_POLICE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);			
		end;
			
		draw.SimpleTextOutlined("Dépenses :", "bankFont", -185, -160, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		draw.SimpleTextOutlined("-"..self:GetNW2Float("policeExpense").."$ ("..self:GetNW2Float("policePaymentTime").."s)", "bankFont", 10, -160, COL_POLICE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);		
		
		draw.SimpleTextOutlined("Paiement :", "bankFont", -185, -130, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		draw.SimpleTextOutlined(math.Round((self:GetNW2Float("policePayment")*100), 2).."%", "bankFont", 10, -130, COL_POLICE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
		
		if table.HasValue(BR_RobberJobs, team.GetName(LocalPlayer():Team())) then
			if ((self:GetNW2Int("vaultStatus") == 0) and (self:GetNW2Float("coolDown")==0)) then
				draw.SimpleTextOutlined("Commencer le braquage", "bankFont", -20, -100, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
				draw.SimpleTextOutlined("Les policiers seront rapidement alertés !", "bankFont", -20, -70, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);	
			elseif ((self:GetNW2Int("vaultStatus") == 0) and (self:GetNW2Float("coolDown")>0)) then
				draw.SimpleTextOutlined("Attendez "..math.Round(self:GetNW2Float("coolDown")/60).."min", "bankFont", -20, -100, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
				draw.SimpleTextOutlined("Attendez et planifiez votre braquage !", "bankFont", -20, -70, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);						
			elseif ((self:GetNW2Int("vaultStatus") == 1) and (self:GetNW2Float("coolDown")==0)) then
				draw.SimpleTextOutlined("En cours de braquage ("..self:GetNW2Float("timeOpen").."s)", "bankFont", -20, -100, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
				draw.SimpleTextOutlined("Volez autant que vous pouvez !", "bankFont", -20, -70, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);	
			end;
		end;
		
		if table.HasValue(BR_PoliceJobs, team.GetName(LocalPlayer():Team())) then
			if ((self:GetNW2Int("vaultStatus") == 0) and (self:GetNW2Float("coolDown")==0)) then
				draw.SimpleTextOutlined("Peut être braqué", "bankFont", -20, -100, BR_BankNameColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
				draw.SimpleTextOutlined("Protégez-le des braqueurs !", "bankFont", -20, -70, BR_BankNameColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);	
			elseif ((self:GetNW2Int("vaultStatus") == 0) and (self:GetNW2Float("coolDown")>0)) then
				draw.SimpleTextOutlined("Peut être braqué dans "..math.Round(self:GetNW2Float("coolDown")/60).."min", "bankFont", -20, -100, BR_BankNameColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
				draw.SimpleTextOutlined("Vous pouvez vous détendre un peu.", "bankFont", -20, -70, BR_BankNameColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);						
			elseif ((self:GetNW2Int("vaultStatus") == 1) and (self:GetNW2Float("coolDown")==0)) then
				draw.SimpleTextOutlined("En cours de braquage ("..self:GetNW2Float("timeOpen").."s)", "bankFont", -20, -100, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);
				draw.SimpleTextOutlined("Protégez-le immédiatement !", "bankFont", -20, -70, COL_ALERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);	
			end;
		end;

			
			--draw.SimpleTextOutlined("Bank Vault", "bankFont1", -5, -172.5, vaultColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL_OUTLINE);			
		cam.End3D2D();		
	end;
end;

-- maxAmount = 60
-- amount = x


