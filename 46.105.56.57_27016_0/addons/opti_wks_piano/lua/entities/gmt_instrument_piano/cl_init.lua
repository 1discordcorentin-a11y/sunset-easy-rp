-- oink.industries
-- lua source: addons/opti_wks_piano/lua/entities/gmt_instrument_piano/cl_init.lua
include("shared.lua")

ENT.AllowAdvancedMode = true

// For drawing purposes
// Override by adding MatWidth/MatHeight to key data
ENT.DefaultMatWidth = 32
ENT.DefaultMatHeight = 128
// Override by adding TextX/TextY to key data
ENT.DefaultTextX = 11
ENT.DefaultTextY = 100
ENT.DefaultTextColor = Color( 150, 150, 150, 150 )
ENT.DefaultTextColorActive = Color( 80, 80, 80, 150 )
ENT.DefaultTextInfoColor = Color( 46, 20, 6, 255 )

ENT.MaterialDir	= "gmod_tower/instruments/piano/piano_note_"

ENT.KeyMaterials = {
	["left"] = ENT.MaterialDir .. "left",
	["leftmid"] = ENT.MaterialDir .. "leftmid",
	["right"] = ENT.MaterialDir .. "right",
	["rightmid"] = ENT.MaterialDir .. "rightmid",
	["middle"] = ENT.MaterialDir .. "middle",
	["top"] = ENT.MaterialDir .. "top",
	["full"] = ENT.MaterialDir .. "full",
}

// Positions/tailles exprimées en pixels de RÉFÉRENCE (design 1080p). La mise à l'échelle
// réelle (selon la résolution) est appliquée au rendu dans gmt_instrument_base/cl_init.lua.
// BottomOffset = distance, depuis le bas de l'écran, jusqu'au haut du HUD (en px de référence).
ENT.MainHUD = {
	Material = "gmod_tower/instruments/piano/piano",
	BottomOffset = 316,
	TextureWidth = 512,
	TextureHeight = 256,
	Width = 313,
	Height = 195,
}

ENT.AdvMainHUD = {
	Material = "gmod_tower/instruments/piano/piano_large",
	BottomOffset = 316,
	TextureWidth = 1024,
	TextureHeight = 256,
	Width = 940,
	Height = 195,
}

// Partition dessinée en Lua (voir gmt_instrument_base/cl_init.lua)
ENT.BrowserHUD = {
	Show = true,
}

// Morceaux du domaine public, au format Virtual Piano (touches du mode avancé).
// [..] = ensemble, | = pause, espace / retour à la ligne = mise en page.
// Les joueurs peuvent ajouter les leurs dans garrysmod/data/partitions_piano/*.txt
ENT.Partitions = {
	{ Titre = "Hymne à la joie (Beethoven)", Notes = [=[
[8u]uio [5o]iuy [8t]tyu [5u]yy
[8u]uio [5o]iuy [8t]tyu [5y]tt
[5y]yut [5y]uiut [5y]uiuy [5t]yw
[8u]uio [5o]iuy [8t]tyu [5y]t[8t]]=] },
	{ Titre = "Lettre à Élise (Beethoven)", Notes = [=[
fDfDfads [6p]0etup [3a]0WuOa [6s]0eu
fDfDfads [6p]0etup [3a]0Wusa [6p]0easd
[8f]wtogf [5d]wrifd [6s]0euds [3a]0uf
fDfDfads [6p]0etup [3a]0Wusa [6p]]=] },
	{ Titre = "Au clair de la lune", Notes = [=[
ttty uy tuyy t
ttty uy tuyy t
yyyy ee ytre w
ttty uy tuyy t]=] },
	{ Titre = "Frère Jacques", Notes = [=[
tyut tyut uio uio
opoiut opoiut twt twt]=] },
	{ Titre = "Ah ! vous dirai-je maman", Notes = [=[
ttoo ppo iiuu yyt
ooii uuy ooii uuy
ttoo ppo iiuu yyt]=] },
	{ Titre = "Joyeux anniversaire", Notes = [=[
ttytiu ttytoi
ttspiuy PPpioi]=] },
	{ Titre = "Vive le vent (Jingle Bells)", Notes = [=[
uuu uuu uoty u
iiii iuuu uyyu yo
uuu uuu uoty u
iiii iuuu ooiy t]=] },
	{ Titre = "Douce nuit", Notes = [=[
opou opou dda sso
ppsap opou ppsap opou
ddgda sf souoiy t]=] },
	{ Titre = "Mon beau sapin", Notes = [=[
wttt yuuu uyui ryt
ooupo oii iyoi iuu
wttt yuuu uyui ryt]=] },
	{ Titre = "We wish you a merry Christmas", Notes = [=[
w ttytr eee yyuyt rww
uuiuy teww eyr t]=] },
	{ Titre = "Deck the halls", Notes = [=[
oiuy tyut yuiyuy trt
oiuy tyut yuiyuy trt
yuiy uioy uIopas apo
oiuy tyut ppppoi uyt]=] },
	{ Titre = "Berceuse (Brahms)", Notes = [=[
uuo uuo uosa ppo
yuiy yui yiap oas
ttsp io utio po
ttsp io utiu yt]=] },
	{ Titre = "Greensleeves", Notes = [=[
p sd fgf da opa sp pOp aO u
p sd fgf da opa sap OIO pp
h hGf da opa sp pOp aO u
h hGf da opa sap OIO pp]=] },
	{ Titre = "Canon (Pachelbel, simplifié)", Notes = [=[
[9G] [6f] [7d] [$S] [5a] [2p] [5a] [6S]
[9d] [6S] [7a] [$p] [5o] [2I] [5o] [6u]
[9y]Ipo [6I]yIu [7y]ryp [$o]apo
[5I]yuS [2d]Gjp [5a]opI [6y]ddS
[9d]]=] },
	{ Titre = "Menuet en sol (Petzold)", Notes = [=[
dopas doo fsdfG hoo
sdsap asapo Iopao ap
dopas doo fsdfG hoo
sdsap asapo papoI o]=] },
	{ Titre = "Dans l'antre du roi de la montagne (Grieg)", Notes = [=[
rTyu IyI iTi utu
rTyu IyIa pIyI p
aSdf GdG gSg fsf
aSdf GdGk jGdG [ra]]=] },
	{ Titre = "Marche turque (Mozart, début)", Notes = [=[
apOp s dsas f
gfDf kjHj kjHj l
jl kjhj kjhj kjhG f]=] },
}

function ENT:CtrlMod()

	self:ToggleAdvancedMode()

	if self.OldKeys then
		self.Keys = self.OldKeys
		self.OldKeys = nil
	else
		self.OldKeys = self.Keys
		self.Keys = self.AdvancedKeys
	end

end

function ENT:ShiftMod()
	self:ToggleShiftMode()
end
