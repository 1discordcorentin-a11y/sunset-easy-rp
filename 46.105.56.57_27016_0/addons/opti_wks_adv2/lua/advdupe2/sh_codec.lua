-- oink.industries
-- lua source: addons/opti_wks_adv2/lua/advdupe2/sh_codec.lua
--[[
	Title: Adv. Dupe 2 Codec

	Desc: Dupe encoder/decoder.

	Author: emspike

	Version: 2.0
]]

local REVISION = 5
AdvDupe2.CodecRevision = REVISION
AdvDupe2.MaxDupeSize = 32e6 -- 32 MB

include( "sh_codec_legacy.lua" )
AddCSLuaFile( "sh_codec_legacy.lua" )

local pairs = pairs
local type = type
local error = error
local Vector = Vector
local Angle = Angle
local format = string.format
local char = string.char
local byte = string.byte
local sub = string.sub
local gsub = string.gsub
local find = string.find
local gmatch = string.gmatch
local match = string.match
local concat = table.concat
local compress = util.Compress
local decompress = util.Decompress

--[[
	In-memory byte buffer used instead of round-tripping every encode/decode
	through data/ad2temp.txt on disk. It is a drop-in for the subset of GMod's
	File API the codec relies on, and produces little-endian bytes.

	It is enabled ONLY if a load-time self-test proves it is byte-for-byte
	identical to GMod's File on this build (see the `do ... end` block below).
	Otherwise the original file-based path is kept, so the dupe binary format
	and cross-server portability can never be broken by this optimization.
]]
local floor = math.floor
local frexp = math.frexp
local ldexp = math.ldexp

local POW = {}
for i = 0, 56 do POW[i] = 2 ^ i end

-- IEEE-754 double <-> 8 little-endian bytes (matches File:WriteDouble/ReadDouble)
local function doubleToBytes(x)
	local sign = 0
	if x < 0 then
		sign = 1; x = -x
	elseif x == 0 and 1 / x == -math.huge then
		sign = 1 -- negative zero
	end

	local mantissa, exponent
	if x ~= x then
		exponent, mantissa = 2047, POW[51] -- NaN
	elseif x == math.huge then
		exponent, mantissa = 2047, 0 -- +/- infinity
	elseif x == 0 then
		exponent, mantissa = 0, 0
	else
		mantissa, exponent = frexp(x)
		exponent = exponent - 1 + 1023
		if exponent <= 0 then -- subnormal
			mantissa = floor(ldexp(x, 1074) + 0.5)
			exponent = 0
			if mantissa >= POW[52] then exponent = 1; mantissa = mantissa - POW[52] end
		elseif exponent >= 2047 then -- overflow to infinity
			exponent, mantissa = 2047, 0
		else -- normal (the (m*2-1)*2^52 product is exact for a real double)
			mantissa = floor((mantissa * 2 - 1) * POW[52] + 0.5)
			if mantissa >= POW[52] then
				mantissa = 0; exponent = exponent + 1
				if exponent >= 2047 then exponent, mantissa = 2047, 0 end
			end
		end
	end

	return char(
		mantissa % 256,
		floor(mantissa / POW[8]) % 256,
		floor(mantissa / POW[16]) % 256,
		floor(mantissa / POW[24]) % 256,
		floor(mantissa / POW[32]) % 256,
		floor(mantissa / POW[40]) % 256,
		(exponent % 16) * 16 + floor(mantissa / POW[48]),
		sign * 128 + floor(exponent / 16)
	)
end

local function bytesToDouble(b1, b2, b3, b4, b5, b6, b7, b8)
	local sign = (b8 >= 128) and -1 or 1
	local exponent = (b8 % 128) * 16 + floor(b7 / 16)
	local mantissa = (b7 % 16) * POW[48] + b6 * POW[40] + b5 * POW[32] +
		b4 * POW[24] + b3 * POW[16] + b2 * POW[8] + b1

	if exponent == 0 then
		if mantissa == 0 then return sign < 0 and -0.0 or 0.0 end
		return sign * ldexp(mantissa, -1074)
	elseif exponent == 2047 then
		if mantissa == 0 then return sign * math.huge end
		return 0 / 0
	end
	return sign * ldexp(mantissa + POW[52], exponent - 1075)
end

local Writer = {}
Writer.__index = Writer
function Writer:WriteByte(b) self.n = self.n + 1; self.t[self.n] = char(b % 256) end
function Writer:WriteShort(n)
	n = n % 65536
	self.n = self.n + 1
	self.t[self.n] = char(n % 256, floor(n / 256) % 256)
end
function Writer:WriteULong(n)
	n = n % 4294967296
	self.n = self.n + 1
	self.t[self.n] = char(n % 256, floor(n / POW[8]) % 256, floor(n / POW[16]) % 256, floor(n / POW[24]) % 256)
end
function Writer:WriteDouble(n) self.n = self.n + 1; self.t[self.n] = doubleToBytes(n) end
function Writer:Write(s) self.n = self.n + 1; self.t[self.n] = s end
function Writer:GetString() return concat(self.t, "", 1, self.n) end
local function NewWriter() return setmetatable({ t = {}, n = 0 }, Writer) end

local Reader = {}
Reader.__index = Reader
function Reader:ReadByte() local p = self.pos; self.pos = p + 1; return byte(self.data, p) end
function Reader:ReadShort()
	local p = self.pos; self.pos = p + 2
	local lo, hi = byte(self.data, p, p + 1)
	local v = lo + hi * 256
	if v >= 32768 then v = v - 65536 end
	return v
end
function Reader:ReadULong()
	local p = self.pos; self.pos = p + 4
	local b1, b2, b3, b4 = byte(self.data, p, p + 3)
	return b1 + b2 * POW[8] + b3 * POW[16] + b4 * POW[24]
end
function Reader:ReadDouble()
	local p = self.pos; self.pos = p + 8
	local b1, b2, b3, b4, b5, b6, b7, b8 = byte(self.data, p, p + 7)
	return bytesToDouble(b1, b2, b3, b4, b5, b6, b7, b8)
end
function Reader:Read(len) local p = self.pos; self.pos = p + len; return sub(self.data, p, p + len - 1) end
function Reader:Tell() return self.pos - 1 end
function Reader:Seek(p) self.pos = p + 1 end
local function NewReader(data) return setmetatable({ data = data, pos = 1 }, Reader) end

-- Self-test: only trust the in-memory buffer if it matches File byte-for-byte.
local USE_MEMBUFFER = false
do
	local ok = pcall(function()
		local probe = {
			0, 1, -1, 0.5, -0.5, 2, -2, 1023.5, -1024.25, 16000, -16000,
			123456.789, 0.1, 1 / 3, math.pi, POW[52], POW[53], 1e30, -1e30,
			1e-30, -1e-30, math.huge, -math.huge
		}
		local fname = "advdupe2_codec_selftest.txt"
		local f = file.Open(fname, "wb", "DATA")
		if not f then error("no file handle") end
		for i = 1, #probe do f:WriteDouble(probe[i]) end
		f:WriteShort(0); f:WriteShort(1); f:WriteShort(255); f:WriteShort(256); f:WriteShort(30000)
		f:WriteULong(0); f:WriteULong(1); f:WriteULong(65535); f:WriteULong(123456789); f:WriteULong(4000000000)
		f:WriteByte(0); f:WriteByte(1); f:WriteByte(127); f:WriteByte(255)
		f:Write("Adv\0Dupe\255\1\2 test")
		f:Close()

		f = file.Open(fname, "rb", "DATA")
		local fileBytes = f:Read(f:Size())
		f:Close()

		local w = NewWriter()
		for i = 1, #probe do w:WriteDouble(probe[i]) end
		w:WriteShort(0); w:WriteShort(1); w:WriteShort(255); w:WriteShort(256); w:WriteShort(30000)
		w:WriteULong(0); w:WriteULong(1); w:WriteULong(65535); w:WriteULong(123456789); w:WriteULong(4000000000)
		w:WriteByte(0); w:WriteByte(1); w:WriteByte(127); w:WriteByte(255)
		w:Write("Adv\0Dupe\255\1\2 test")

		if w:GetString() ~= fileBytes then error("writer byte mismatch") end

		local r = NewReader(fileBytes)
		for i = 1, #probe do
			local v, e = r:ReadDouble(), probe[i]
			if e == e and v ~= e then error("reader value mismatch") end
		end
	end)
	pcall(file.Delete, "advdupe2_codec_selftest.txt")
	USE_MEMBUFFER = ok
	if SERVER then
		print("[AdvDupe2] In-memory codec buffer: " .. (ok and "ENABLED" or "DISABLED (file fallback)"))
	end
end

--[[
	Name:	GenerateDupeStamp
	Desc:	Generates an info table.
	Params:	<player> ply
	Return:	<table> stamp
]]
function AdvDupe2.GenerateDupeStamp(ply)
	local stamp = {}
	stamp.name = ply:GetName()
	stamp.time = os.date("%I:%M %p")
	stamp.date = os.date("%d %B %Y")
	stamp.timezone = os.date("%z")
	hook.Call("AdvDupe2_StampGenerated",GAMEMODE,stamp)
	return stamp
end

local function makeInfo(tbl)
	local info = ""
	for k, v in pairs(tbl) do
		info = concat{info,k,"\1",v,"\1"}
	end
	return info.."\2"
end

local AD2FF = "AD2F%s\n%s\n%s"

local tables, buff

local function noserializer() end

local enc = {}
for i = 1, 255 do enc[i] = noserializer end

local function isArray(tbl)
	local ret = true
	local m = 0

	for k, v in pairs(tbl) do
		m = m + 1
		if k ~= m or enc[TypeID(v)] == noserializer then
			ret = false
			break
		end
	end

	return ret
end

local function write(obj)
	enc[TypeID(obj)](obj)
end

local len, tables, tablesLookup

enc[TYPE_TABLE] = function(obj) --table
	if not tablesLookup[obj] then
		tables = tables + 1
		tablesLookup[obj] = tables
	else
		buff:WriteByte(247)
		buff:WriteShort(tablesLookup[obj])
		return
	end

	if isArray(obj) then
		buff:WriteByte(254)
		for i, v in pairs(obj) do
			write(v)
		end
	else
		buff:WriteByte(255)
		for k, v in pairs(obj) do
			if(enc[TypeID(k)] ~= noserializer and enc[TypeID(v)] ~= noserializer) then
				write(k)
				write(v)
			end
		end
	end
	buff:WriteByte(246)
end

enc[TYPE_BOOL] = function(obj) --boolean
	buff:WriteByte(obj and 253 or 252)
end

enc[TYPE_NUMBER] = function(obj) --number
	buff:WriteByte(251)
	buff:WriteDouble(obj)
end

enc[TYPE_VECTOR] = function(obj) --vector
	buff:WriteByte(250)
	buff:WriteDouble(obj.x)
	buff:WriteDouble(obj.y)
	buff:WriteDouble(obj.z)
end

enc[TYPE_ANGLE] = function(obj) --angle
	buff:WriteByte(249)
	buff:WriteDouble(obj.p)
	buff:WriteDouble(obj.y)
	buff:WriteDouble(obj.r)
end

enc[TYPE_STRING] = function(obj) --string
	len = #obj
	if len < 246 then
		buff:WriteByte(len)
		buff:Write(obj)
	else
		buff:WriteByte(248)
		buff:WriteULong(len)
		buff:Write(obj)
	end
end

local function error_nodeserializer()
	buff:Seek(buff:Tell()-1)
	error(format("Couldn't find deserializer for type {typeid:%d}!", buff:ReadByte()))
end

local reference = 0
local read4, read5

do --Version 4
	local dec = {}
	for i = 1, 255 do dec[i] = error_nodeserializer end

	local function read()
		local tt = buff:ReadByte()
		if not tt then
			error("Expected value, got EOF!")
		end
		if tt == 0 then
			return nil
		end
		return dec[tt]()
	end
	read4 = read

	dec[255] = function() --table
		local t = {}
		local k
		reference = reference + 1
		local ref = reference
		repeat
			k = read()
			if k ~= nil then
				t[k] = read()
			end
		until (k == nil)
		tables[ref] = t
		return t
	end

	dec[254] = function() --array
		local t = {}
		local k = 0
		local v
		reference = reference + 1
		local ref = reference
		repeat
			k = k + 1
			v = read()
			if(v ~= nil) then
				t[k] = v
			end

		until (v == nil)
		tables[ref] = t
		return t
	end

	dec[253] = function()
		return true
	end
	dec[252] = function()
		return false
	end
	dec[251] = function()
		return buff:ReadDouble()
	end
	dec[250] = function()
		return Vector(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[249] = function()
		return Angle(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[248] = function() --null-terminated string
		local start = buff:Tell()
		local slen = 0

		while buff:ReadByte() ~= 0 do
			slen = slen + 1
		end

		buff:Seek(start)

		local retv = buff:Read(slen)
		if(not retv) then retv="" end
		buff:ReadByte()

		return retv
	end
	dec[247] = function() --table reference
		reference = reference + 1
		return tables[buff:ReadShort()]
	end

	for i = 1, 246 do dec[i] = function() return buff:Read(i) end end
end

do --Version 5
	local dec = {}
	for i = 1, 255 do dec[i] = error_nodeserializer end

	local function read()
		local tt = buff:ReadByte()
		if not tt then
			error("Expected value, got EOF!")
		end
		return dec[tt]()
	end
	read5 = read

	dec[255] = function() --table
		local t = {}
		reference = reference + 1
		tables[reference] = t

		for k in read do
			t[k] = read()
		end

		return t
	end

	dec[254] = function() --array
		local t = {}
		reference = reference + 1
		tables[reference] = t

		local k = 1
		for v in read do
			t[k] = v
			k = k + 1
		end

		return t
	end

	dec[253] = function()
		return true
	end
	dec[252] = function()
		return false
	end
	dec[251] = function()
		return buff:ReadDouble()
	end
	dec[250] = function()
		return Vector(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[249] = function()
		return Angle(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[248] = function() -- Length>246 string
		local slen = buff:ReadULong()
		local retv = buff:Read(slen)
		if(not retv) then retv = "" end
		return retv
	end
	dec[247] = function() --table reference
		return tables[buff:ReadShort()]
	end
	dec[246] = function() --nil
		return
	end

	for i = 1, 245 do dec[i] = function() return buff:Read(i) end end

	dec[0] = function() return "" end
end

local function serialize(tbl)
	tables = 0
	tablesLookup = {}

	if USE_MEMBUFFER then
		buff = NewWriter()
		write(tbl)
		return buff:GetString()
	end

	buff = file.Open("ad2temp.txt", "wb", "DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for writing!") end
	write(tbl)
	buff:Close()

	buff = file.Open("ad2temp.txt","rb","DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for reading!") end
	local ret = buff:Read(buff:Size())
	buff:Close()
	return ret
end


local function deserialize(str, read)

	if(str == nil) then
		error("File could not be decompressed!")
		return {}
	end

	tables = {}
	reference = 0

	if USE_MEMBUFFER then
		buff = NewReader(str)
		local success, tbl = pcall(read)
		if success then
			return tbl
		else
			error(tbl)
		end
	end

	buff = file.Open("ad2temp.txt","wb","DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for writing!") end
	buff:Write(str)
	buff:Flush()
	buff:Close()

	buff = file.Open("ad2temp.txt","rb", "DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for reading!") end
	local success, tbl = pcall(read)
	buff:Close()

	if success then
		return tbl
	else
		error(tbl)
	end
end

--[[
	Name:	Encode
	Desc:	Generates the string for a dupe file with the given data.
	Params:	<table> dupe, <table> info, <function> callback, <...> args
	Return:	runs callback(<string> encoded_dupe, <...> args)
]]
function AdvDupe2.Encode(dupe, info, callback, ...)
	local encodedTable = compress(serialize(dupe))
	info.check = "\r\n\t\n"
	info.size = #encodedTable

	callback(AD2FF:format(char(REVISION), makeInfo(info), encodedTable),...)
end

--seperates the header and body and converts the header to a table
local function getInfo(str)
	local last = str:find("\2")
	if not last then
		error("Attempt to read AD2 file with malformed info block!")
	end
	local info = {}
	local ss = str:sub(1, last - 1)
	for k, v in ss:gmatch("(.-)\1(.-)\1") do
		info[k] = v
	end

	if info.check ~= "\r\n\t\n" then
		if info.check == "\10\9\10" then
			error("Detected AD2 file corrupted in file transfer (newlines homogenized)(when using FTP, transfer AD2 files in image/binary mode, not ASCII/text mode)!")
		else
			error("Attempt to read AD2 file with malformed info block!")
		end
	end
	return info, str:sub(last+2)
end

--decoders for individual versions go here
local versions = {}

versions[1] = AdvDupe2.LegacyDecoders[1]
versions[2] = AdvDupe2.LegacyDecoders[2]

versions[3] = function(encodedDupe)
	encodedDupe = encodedDupe:Replace("\r\r\n\t\r\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n\t\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n", "\n")
	encodedDupe = encodedDupe:Replace("\t\t\t\t", "\r\n\t\n")
	return versions[4](encodedDupe)
end

versions[4] = function(encodedDupe)
	local info, dupestring = getInfo(encodedDupe:sub(7))
	return deserialize(decompress(dupestring, AdvDupe2.MaxDupeSize), read4), info
end

versions[5] = function(encodedDupe)
	local info, dupestring = getInfo(encodedDupe:sub(7))
	return deserialize(decompress(dupestring, AdvDupe2.MaxDupeSize), read5), info
end

function AdvDupe2.CheckValidDupe(dupe, info)
	if not dupe.HeadEnt then return false, "Missing HeadEnt table" end
	if not dupe.Entities then return false, "Missing Entities table" end
	if not dupe.Constraints then return false, "Missing Constraints table" end
	if not dupe.HeadEnt.Z then return false, "Missing HeadEnt.Z" end
	if not dupe.HeadEnt.Pos then return false, "Missing HeadEnt.Pos" end
	if not dupe.HeadEnt.Index then return false, "Missing HeadEnt.Index" end
	if not dupe.Entities[dupe.HeadEnt.Index] then return false, "Missing HeadEnt index ["..dupe.HeadEnt.Index.."] from Entities table" end
	for key, data in pairs(dupe.Entities) do
		if not data.PhysicsObjects then return false, "Missing PhysicsObject table from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		if not data.PhysicsObjects[0] then return false, "Missing PhysicsObject[0] table from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		if info.ad1 then -- Advanced Duplicator 1
			if not data.PhysicsObjects[0].LocalPos then return false, "Missing PhysicsObject[0].LocalPos from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
			if not data.PhysicsObjects[0].LocalAngle then return false, "Missing PhysicsObject[0].LocalAngle from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		else -- Advanced Duplicator 2
			if not data.PhysicsObjects[0].Pos then return false, "Missing PhysicsObject[0].Pos from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
			if not data.PhysicsObjects[0].Angle then return false, "Missing PhysicsObject[0].Angle from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		end
	end
	return true, dupe
end

--[[
	Name:	Decode
	Desc:	Generates the table for a dupe from the given string. Inverse of Encode
	Params:	<string> encodedDupe, <function> callback, <...> args
	Return:	runs callback(<boolean> success, <table/string> tbl, <table> info)
]]
function AdvDupe2.Decode(encodedDupe)

	local sig, rev = encodedDupe:match("^(....)(.)")

	if not rev then
		return false, "Malformed dupe (wtf <5 chars long)!"
	end

	rev = rev:byte()

	if sig ~= "AD2F" then
		if sig == "[Inf" then --legacy support, ENGAGE (AD1 dupe detected)
			local success, tbl, info, moreinfo = pcall(AdvDupe2.LegacyDecoders[0], encodedDupe)

			if success then
				info.ad1 = true
				info.size = #encodedDupe
				info.revision = 0

				local index = tonumber(moreinfo.Head) or (istable(tbl.Entities) and next(tbl.Entities))
				if not index then return false, "Missing head index" end
				local pos
				if isstring(moreinfo.StartPos) then
					local spx,spy,spz = moreinfo.StartPos:match("^(.-),(.-),(.+)$")
					pos = Vector(tonumber(spx) or 0, tonumber(spy) or 0, tonumber(spz) or 0)
				else
					pos = Vector()
				end
				local z
				if isstring(moreinfo.HoldPos) then
					z = (tonumber(moreinfo.HoldPos:match("^.-,.-,(.+)$")) or 0)*-1
				else
					z = 0
				end
				tbl.HeadEnt = {
					Index = index,
					Pos = pos,
					Z = z
				}
			else
				ErrorNoHalt(tbl)
			end

			if success then
				success, tbl = AdvDupe2.CheckValidDupe(tbl, info)
			end

			return success, tbl, info, moreinfo
		else
			return false, "Unknown duplication format!"
		end
	elseif rev > REVISION then
		return false, format("Newer codec needed. (have rev %u, need rev %u) Update Advdupe2.",REVISION,rev)
	elseif rev < 1 then
		return false, format("Attempt to use an invalid format revision (rev %d)!", rev)
	else
		local success, tbl, info = pcall(versions[rev], encodedDupe)

		if success then
			success, tbl = AdvDupe2.CheckValidDupe(tbl, info)
		end
		if success then
			info.revision = rev
		end

		return success, tbl, info
	end
end

if CLIENT then

	concommand.Add("advdupe2_to_json", function(_,_,arg)
		if not arg[1] then print("Need AdvDupe2 file name argument!") return end
		local readFileName = "advdupe2/"..arg[1]
		local writeFileName = "advdupe2/"..string.StripExtension(arg[1])..".json"

		local readFile = file.Open(readFileName, "rb", "DATA")
		if not readFile then print("File could not be read or found! ("..readFileName..")") return end
		local readData = readFile:Read(readFile:Size())
		readFile:Close()
		local ok, tbl = AdvDupe2.Decode(readData)
		local writeFile = file.Open(writeFileName, "wb", "DATA")
		if not writeFile then print("File could not be written! ("..writeFileName..")") return end
		writeFile:Write(util.TableToJSON(tbl))
		writeFile:Close()
		print("File written! ("..writeFileName..")")
	end)

	concommand.Add("advdupe2_from_json", function(_,_,arg)
		if not arg[1] then print("Need json file name argument!") return end
		local readFileName = "advdupe2/"..arg[1]
		local writeFileName = "advdupe2/"..string.StripExtension(arg[1])..".txt"

		local readFile = file.Open(readFileName, "rb", "DATA")
		if not readFile then print("File could not be read or found! ("..readFileName..")") return end
		local readData = readFile:Read(readFile:Size())
		readFile:Close()

		AdvDupe2.Encode(util.JSONToTable(readData), {}, function(data)
			local writeFile = file.Open(writeFileName, "wb", "DATA")
			if not writeFile then print("File could not be written! ("..writeFileName..")") return end
			writeFile:Write(data)
			writeFile:Close()
			print("File written! ("..writeFileName..")")
		end)
	end)

end



