-- oink.industries
-- lua source: addons/sunseteasy_profiler/lua/sunseteasy_profiler/sh_io.lua
--[[
    SunsetEasyRP - Profiler
    Entrees / sorties (serveur ET client) : requetes SQL, acces aux fichiers,
    ecritures de NW vars. Idee reprise de GProfiler, code ecrit pour Sunset.

    Les enveloppes ne sont posees QUE pendant une capture (SProf.IOStart, appele
    par SProf.Start / SProf.StartClientCapture) puis retirees (SProf.IOStop) :
    hors capture, les fonctions d'origine sont remises, cout nul.

      - sql      : sql.Query / QueryRow / QueryValue / QueryTyped / TableExists
                   (SQLite, appels SYNCHRONES : ils bloquent le tick), par
                   requete normalisee (valeurs remplacees par ?). Serveur :
                   mysqloo, par les metatables (tous les addons d'un coup,
                   MySQLite compris) : Database:query / prepare, temps entre
                   Query:start et le premier retour, cout des callbacks
                   (onData / onSuccess / onError) sur le thread principal, et
                   les :wait() (synchrones, bloquent le serveur).
      - fichiers : file.Read / Write / Append / Open / Exists / IsDir / Size /
                   Time / Find / Delete / CreateDir / Rename / AsyncRead et les
                   methodes de l'objet File, par fonction et par appelant
                   (fichier:ligne). Sert a reperer un file.Exists dans un Think.
      - nwvars   : (serveur) Entity:SetNW* / SetNW2* / SetNetworked*, tous
                   types : ecritures par nom et par classe, et celles qui
                   remettent la MEME valeur (lue avant avec le GetNW* qui va
                   avec), source la plus frequente, temps passe.

    Appels imbriques : file.Read (Lua) passe par file.Open + f:Read + f:Close,
    sql.QueryValue (Lua) par sql.Query : seul l'appel exterieur est compte.

    Source de l'appelant : debug.getinfo(2, "Sl") + cache par fichier et ligne.
    SQL et file.* : a chaque appel. Methodes File et NW vars (appels courts et
    nombreux) : les 64 premiers appels de chaque entree, puis 1 sur 8 tire au
    hasard (un pas fixe raterait un appelant sur deux s'ils alternent) : les
    comptes par appelant sont alors estimes, les totaux restent exacts.
    Cout mesure au banc (LuaJIT) : 0,2 a 0,6 us par appel instrumente, et
    448 octets par debug.getinfo (taille fixe dans LuaJIT).

    Lua refresh : les enveloppes sont listees dans SProf._IO (donnees, pas de
    closure) ; une nouvelle version retire celles de l'ancienne et, si une
    capture tourne, repose les siennes sans double couche.

    Un addon qui a garde la fonction en local avant la capture
    (local file_Exists = file.Exists) n'est pas vu : les chiffres sont un minimum.
]]--

SProf = SProf or {}

local VERSION = 1

local IO = SProf._IO
if not istable(IO) then
    -- wraps : { {t=, k=, orig=, wrap=} } ; orig : [enveloppe] = fonction d'origine
    IO = { wraps = {}, orig = setmetatable({}, { __mode = "kv" }) }
    SProf._IO = IO
end
-- SUNSET PERF 30/10/2026 : FUITE MEMOIRE. orig n'avait que des cles faibles. Pour une requete
-- MySQL, la valeur (le rappel d'origine, ex. DarkRP MySQLite) garde la requete, qui garde
-- l'enveloppe (q.onSuccess), qui est la cle : LuaJIT ne libere jamais ce cycle (pas
-- d'ephemerons). Chaque requete d'une capture restait en memoire avec ses resultats :
-- recensement du 30/10 a 3h : SProf._IO 190 Mo (594 419 entrees) + 220 Mo de MySQLite
-- gardes par ricochet ; tas de 113 Mo a 11h a 553 Mo a 23h, pause du ramasse-miettes de
-- 99 a 193 ms. Valeurs faibles aussi : une enveloppe vivante garde sa fonction d'origine
-- (upvalue), donc rien ne disparait tant que l'enveloppe sert. Au lua refresh, la table
-- deja pleine est corrigee sur place : le prochain cycle du ramasse-miettes la vide.
setmetatable(IO.orig, { __mode = "kv" })

local SysTime, getinfo, rawget, type, pcall, random = SysTime, debug.getinfo, rawget, type, pcall, math.random

-- Jeton de la capture en cours, neuf a chaque pose : chaque enveloppe garde
-- celui de sa pose. Une enveloppe d'une capture precedente ou d'une version
-- precedente du fichier, restee en place sous la detour d'un addon, passe donc
-- la main au lieu de compter deux fois.
local TOKEN = nil

local SRC_ALL   = 64   -- appels dont la source est toujours relevee (par entree)
local SRC_EVERY = 8    -- ensuite 1 sur SRC_EVERY au hasard (methodes File, NW vars)
local MAX_KEYS  = 400  -- requetes normalisees / chemins / noms de NW distincts
local MAX_SQL   = 300  -- longueur max d'une requete normalisee

--------------------------------------------------------------------------
-- Pose / retrait des enveloppes
--------------------------------------------------------------------------

-- Retire toutes les enveloppes listees (de cette version ou d'une precedente)
local function restoreAll()
    local t = IO.wraps
    for i = #t, 1, -1 do
        local w = t[i]
        if rawget(w.t, w.k) == w.wrap then w.t[w.k] = w.orig end
        t[i] = nil
    end
end

-- Fonction d'origine, meme si une enveloppe oubliee est encore en place
local function unwrapped(f)
    local o = IO.orig
    local n = 0
    while f ~= nil and o[f] and n < 16 do f = o[f] n = n + 1 end
    return f
end

local function origOf(t, k)
    return unwrapped(rawget(t, k))
end

local function put(t, k, orig, wrap)
    IO.orig[wrap] = orig
    IO.wraps[#IO.wraps + 1] = { t = t, k = k, orig = orig, wrap = wrap }
    t[k] = wrap
end

-- Tables ou chercher les methodes d'une metatable (elle-meme et son __index)
local function methodTables(mt)
    local t = { mt }
    local idx = rawget(mt, "__index")
    if type(idx) == "table" and idx ~= mt then t[2] = idx end
    return t
end

--------------------------------------------------------------------------
-- Source de l'appelant
--------------------------------------------------------------------------

local function addonFromSource(src)
    if SProf.AddonFromSource then return SProf.AddonFromSource(src) end
    if not src or src == "" or src == "[C]" then return "moteur (C)" end
    src = src:gsub("\\", "/")
    local addon = src:match("addons/([^/]+)/")
    if addon then return addon end
    if src:find("gamemodes/darkrp", 1, true) then return "darkrp (gamemode)" end
    local gm = src:match("gamemodes/([^/]+)/")
    if gm then return gm .. " (gamemode)" end
    if src:find("lua/includes/", 1, true) or src:match("^includes/") then return "gmod (base)" end
    local top = src:match("^lua/([^/]+)/") or src:match("^([^/]+)/")
    if top then return "workshop? " .. top end
    return "inconnu"
end

local function trimSource(src)
    src = (src or ""):gsub("\\", "/")
    return src:match("addons/[^/]+/lua/(.+)$") or src
end

local function sanitize(s)
    s = tostring(s or "")
    s = s:gsub("\226\128[\168-\175]", ""):gsub("\226\129[\166-\169]", "")
    s = s:gsub("%c", "")
    return s
end

local UNKNOWN = { s = "?", a = "inconnu" }
local SrcCache = {}  -- [short_src] = { [ligne] = { s = "fichier:ligne", a = addon } }

local function callerOf(d)
    if not d then return UNKNOWN end
    local src = d.short_src or "?"
    local f = SrcCache[src]
    if not f then f = {} SrcCache[src] = f end
    local l = d.currentline or 0
    local c = f[l]
    if not c then
        local s = sanitize(src)
        c = { s = trimSource(s) .. ":" .. l, a = sanitize(addonFromSource(s)), src = src }
        f[l] = c
    end
    return c
end

-- SQL (appels rares) : en plus de l'appelant direct, le premier code d'un
-- AUTRE fichier en remontant la pile (MySQLite, wrappers sql d'un addon...)
local function outerOf(iLvl, c)
    for i = iLvl + 2, iLvl + 9 do -- +1 : le cadre de outerOf
        local d = getinfo(i, "Sl")
        if not d then break end
        if d.what ~= "C" and d.short_src ~= c.src then return callerOf(d) end
    end
    return nil
end

--------------------------------------------------------------------------
-- Donnees de la capture
--------------------------------------------------------------------------

local D = nil  -- donnees de la capture en cours (= IO.D)

local function newData(bClient)
    return {
        v = VERSION, client = bClient or false, t0 = SysTime(), t1 = nil, refresh = 0,
        sqlite = {}, sqliteKeys = 0,               -- [requete] = entree
        moo = {}, mooKeys = 0, mooOk = false,      -- [requete] = entree
        mooMetas = 0, waits = {},                  -- [requete|source] = entree
        fileFn = {},                               -- [fonction] = entree (+ .calls[appelant])
        paths = {}, pathKeys = 0,                  -- [chemin] = { n, t }
        nw = {}, nwKeys = 0, nwCls = {},           -- [nom] = entree ; [classe] = { n, same }
        cost = 0,                                  -- appels instrumentes (tous)
    }
end

--------------------------------------------------------------------------
-- 1. SQL
--------------------------------------------------------------------------

local NormCache, NormN = {}, 0

-- Requete -> forme normalisee : sans valeurs, espaces reduits, listes repliees
local function normSql(q)
    if type(q) ~= "string" then return "<" .. type(q) .. ">" end
    local k = NormCache[q]
    if k then return k end

    k = q:gsub("\\.", "")                 -- echappements \' \" avant les chaines
    k = k:gsub("'[^']*'", "?"):gsub('"[^"]*"', "?")
    k = k:gsub("%f[%w_]%d+%.?%d*", "?")   -- nombres (pas ceux colles a un nom)
    k = k:gsub("%s+", " ")
    k = k:gsub("%?[%s]*,[%s,%?]*%?", "?,...")
    for _ = 1, 20 do                      -- VALUES (...),(...),(...) -> une fois
        local n
        k, n = k:gsub("(%b())%s*,%s*%1", "%1")
        if n == 0 then break end
    end
    k = k:match("^%s*(.-)%s*;?%s*$")
    if #k > MAX_SQL then k = k:sub(1, MAX_SQL) .. "..." end
    k = sanitize(k)

    if NormN < 2000 then
        NormN = NormN + 1
        NormCache[q] = k
    end
    return k
end

local function sqlEntry(tMap, sKey, sFn)
    local e = tMap[sKey]
    if not e then
        if D[tMap == D.sqlite and "sqliteKeys" or "mooKeys"] >= MAX_KEYS then
            sKey = "(autres requetes)"
            e = tMap[sKey]
        end
        if not e then
            e = { q = sKey, f = sFn, n = 0, t = 0, max = 0, err = 0, src = {}, srcN = 0 }
            tMap[sKey] = e
            if tMap == D.sqlite then D.sqliteKeys = D.sqliteKeys + 1 else D.mooKeys = D.mooKeys + 1 end
        end
    end
    return e
end

-- Compte une source pour une entree (20 sources distinctes max)
local function addSrc(e, c, c2, w)
    local s = e.src[c]
    if not s then
        if e.srcN >= 20 then return end
        e.srcN = e.srcN + 1
        s = { c = c, o = c2, n = 0 }
        e.src[c] = s
    end
    s.n = s.n + w
end

local SBusy = false  -- SysTime() de l'appel SQL exterieur en cours

local function sqliteDone(e, t0, r, ...)
    local dt = SysTime() - t0
    SBusy = false
    e.n = e.n + 1
    e.t = e.t + dt
    if dt > e.max then e.max = dt end
    if r == false then e.err = e.err + 1 end
    return r, ...
end

local function wrapSqlite(name)
    if not istable(sql) then return end
    local orig = origOf(sql, name)
    if type(orig) ~= "function" then return end

    local tok = TOKEN
    local wrap = function(q, ...)
        if IO.token ~= tok then return orig(q, ...) end
        local b = SBusy
        if b and SysTime() - b < 0.5 then return orig(q, ...) end -- sql.QueryRow -> sql.Query
        D.cost = D.cost + 1
        local c = callerOf(getinfo(2, "Sl"))
        local e = sqlEntry(D.sqlite, normSql(q), name)
        addSrc(e, c, outerOf(2, c), 1)
        local t0 = SysTime()
        SBusy = t0
        return sqliteDone(e, t0, orig(q, ...))
    end
    put(sql, name, orig, wrap)
end

-- mysqloo : [objet requete] = { e = entree, t0 = start } (cles faibles)
local MooQ = setmetatable({}, { __mode = "k" })
local MooMetaDone = {}  -- [metatable] = true : start / wait deja enveloppes
local MOO_CB = { "onData", "onSuccess", "onError", "onAborted" }
-- Defini plus bas, mais appele par wrapStart (requete ou transaction creee avant
-- la capture). SUNSET 29/10/2026 : sans cette declaration, wrapStart appelait une
-- globale inexistante -> erreur dans start() : les transactions SAM (sauvegarde
-- du temps de jeu) ne partaient plus pendant les captures (5 858 erreurs).
local mooEntry

local function cbDone(e, t, ...)
    local dt = SysTime() - t
    e.cbN = e.cbN + 1
    e.cb = e.cb + dt
    if dt > e.cbMax then e.cbMax = dt end
    return ...
end

local function cbWrap(info, e, f)
    local tok = TOKEN
    local w
    w = function(...)
        if IO.token ~= tok then return f(...) end
        D.cost = D.cost + 1
        local t = SysTime()
        if info.t0 then -- premier retour de ce start : temps d'attente du serveur MySQL
            local lat = t - info.t0
            info.t0 = nil
            e.latN = e.latN + 1
            e.lat = e.lat + lat
            if lat > e.latMax then e.latMax = lat end
        end
        return cbDone(e, t, f(...))
    end
    IO.orig[w] = f
    return w
end

local function waitDone(e, t0, ...)
    local dt = SysTime() - t0
    e.n = e.n + 1
    e.t = e.t + dt
    if dt > e.max then e.max = dt end
    return ...
end

local function waitEntry(sQ, c)
    local sKey = sQ .. "|" .. c.s
    local e = D.waits[sKey]
    if not e then
        e = { q = sQ, c = c, n = 0, t = 0, max = 0 }
        D.waits[sKey] = e
    end
    return e
end

local function wrapWait(tbl, sLabel)
    local orig = origOf(tbl, "wait")
    if type(orig) ~= "function" then return end
    local tok = TOKEN
    local wrap = function(o, ...)
        if IO.token ~= tok then return orig(o, ...) end
        D.cost = D.cost + 1
        local c = callerOf(getinfo(2, "Sl"))
        local info = MooQ[o]
        local e = waitEntry(info and info.e.q or sLabel, outerOf(2, c) or c)
        return waitDone(e, SysTime(), orig(o, ...))
    end
    put(tbl, "wait", orig, wrap)
end

local function wrapStart(tbl)
    local orig = origOf(tbl, "start")
    if type(orig) ~= "function" then return end
    local tok = TOKEN
    local wrap = function(q, ...)
        if IO.token ~= tok then return orig(q, ...) end
        local info = MooQ[q]
        if not info then
            -- Requete creee avant la capture (requete preparee gardee et relancee)
            local c = callerOf(getinfo(2, "Sl"))
            local e = mooEntry("(requete ou transaction creee avant la capture)", "start")
            addSrc(e, c, outerOf(2, c), 1)
            info = { e = e }
            MooQ[q] = info
        end
        do
            D.cost = D.cost + 1
            local e = info.e
            e.n = e.n + 1
            local bCb = false
            for i = 1, #MOO_CB do
                local k = MOO_CB[i]
                local f = q[k]
                if type(f) == "function" then
                    q[k] = cbWrap(info, e, unwrapped(f))
                    bCb = true
                end
            end
            if bCb then info.t0 = SysTime() else e.noCb = e.noCb + 1 end
        end
        return orig(q, ...)
    end
    put(tbl, "start", orig, wrap)
end

local function wrapQueryMeta(mt)
    if MooMetaDone[mt] then return end
    MooMetaDone[mt] = true
    D.mooMetas = D.mooMetas + 1
    for _, t in ipairs(methodTables(mt)) do
        wrapStart(t)
        wrapWait(t, "requete inconnue (:wait)")
    end
end

function mooEntry(sKey, sFn) -- (local declare plus haut)
    local e = sqlEntry(D.moo, sKey, sFn)
    if not e.lat then
        e.lat, e.latN, e.latMax, e.cb, e.cbN, e.cbMax, e.noCb, e.created = 0, 0, 0, 0, 0, 0, 0, 0
    end
    return e
end

local function wrapMooCreate(tbl, name)
    local orig = origOf(tbl, name)
    if type(orig) ~= "function" then return end
    local gmt = debug.getmetatable
    local tok = TOKEN
    local wrap = function(db, q, ...)
        if IO.token ~= tok then return orig(db, q, ...) end
        D.cost = D.cost + 1
        local o = orig(db, q, ...)
        if o ~= nil then
            local c = callerOf(getinfo(2, "Sl"))
            local e = mooEntry(normSql(q), name)
            e.created = e.created + 1
            addSrc(e, c, outerOf(2, c), 1)
            MooQ[o] = { e = e }
            local mt = gmt(o)
            if mt and not MooMetaDone[mt] then wrapQueryMeta(mt) end
        end
        return o
    end
    put(tbl, name, orig, wrap)
end

-- Metatable des connexions mysqloo : par son nom, sinon par une connexion
-- trouvee dans _G (deux niveaux). Toutes les connexions la partagent.
local MOO_DB_NAMES = { "MySQLOO Database", "MySQLOO database", "Database" }

local function findMooDbMeta()
    for _, s in ipairs(MOO_DB_NAMES) do
        local mt = FindMetaTable(s)
        if istable(mt) then
            for _, t in ipairs(methodTables(mt)) do
                if type(rawget(t, "query")) == "function" and type(rawget(t, "escape")) == "function" then
                    return mt
                end
            end
        end
    end
    local gmt = debug.getmetatable
    local function isDb(v)
        if type(v) ~= "userdata" then return nil end
        local mt = gmt(v)
        if type(mt) ~= "table" then return nil end
        for _, t in ipairs(methodTables(mt)) do
            if type(rawget(t, "query")) == "function" and type(rawget(t, "prepare")) == "function"
                and type(rawget(t, "escape")) == "function" then
                return mt
            end
        end
    end
    local n = 0
    for _, v in pairs(_G) do
        local mt = isDb(v)
        if mt then return mt end
        if type(v) == "table" and n < 3000 then
            for _, v2 in pairs(v) do
                n = n + 1
                mt = isDb(v2)
                if mt then return mt end
                if n >= 3000 then break end
            end
        end
    end
end

local function attachSql(bClient)
    for _, k in ipairs({ "Query", "QueryRow", "QueryValue", "QueryTyped", "TableExists" }) do
        wrapSqlite(k)
    end
    if bClient or not istable(mysqloo) then return end

    local mt = findMooDbMeta()
    if not mt then return end
    D.mooOk = true
    for _, t in ipairs(methodTables(mt)) do
        wrapMooCreate(t, "query")
        wrapMooCreate(t, "prepare")
        wrapWait(t, "connexion (Database:wait)")
    end
    -- Requetes : par leur nom si mysqloo les enregistre, sinon a la 1re creee
    for _, s in ipairs({ "MySQLOO Query", "MySQLOO Prepared Query", "MySQLOO Transaction" }) do
        local qmt = FindMetaTable(s)
        if istable(qmt) and qmt ~= mt then wrapQueryMeta(qmt) end
    end
end

--------------------------------------------------------------------------
-- 2. Fichiers
--------------------------------------------------------------------------

local FILE_LIB = {
    "Read", "Write", "Append", "Open", "Exists", "IsDir", "Size", "Time",
    "Find", "Delete", "CreateDir", "Rename", "AsyncRead",
}
local FILE_META = {
    "Read", "ReadLine", "ReadBool", "ReadByte", "ReadShort", "ReadUShort", "ReadLong",
    "ReadULong", "ReadFloat", "ReadDouble", "ReadUInt64", "Write", "WriteBool",
    "WriteByte", "WriteShort", "WriteUShort", "WriteLong", "WriteULong", "WriteFloat",
    "WriteDouble", "WriteUInt64", "Seek", "Tell", "Size", "Skip", "Flush", "EndOfFile", "Close",
}

local FBusy = false  -- SysTime() de l'appel file.* exterieur en cours

local function fileEntry(sLabel)
    local e = D.fileFn[sLabel]
    if not e then
        e = { f = sLabel, n = 0, t = 0, max = 0, calls = {}, est = false }
        D.fileFn[sLabel] = e
    end
    return e
end

local function fileCall(e, c, dt, w, path)
    local pc = e.calls[c]
    if not pc then
        pc = { c = c, n = 0, t = 0, max = 0, ex = path }
        e.calls[c] = pc
    end
    pc.n = pc.n + w
    pc.t = pc.t + dt * w
    if dt > pc.max then pc.max = dt end
    if w > 1 then e.est = true end
end

local function filePath(path, dt)
    local p = D.paths[path]
    if not p then
        if D.pathKeys >= MAX_KEYS then
            path = "(autres chemins)"
            p = D.paths[path]
        end
        if not p then
            p = { n = 0, t = 0 }
            D.paths[path] = p
            D.pathKeys = D.pathKeys + 1
        end
    end
    p.n = p.n + 1
    p.t = p.t + dt
end

local function fileLibDone(e, c, path, t0, ...)
    local dt = SysTime() - t0
    FBusy = false
    e.n = e.n + 1
    e.t = e.t + dt
    if dt > e.max then e.max = dt end
    fileCall(e, c, dt, 1, path)
    if type(path) == "string" then filePath(path, dt) end
    return ...
end

local function wrapFileLib(name)
    local orig = origOf(file, name)
    if type(orig) ~= "function" then return end
    local sLabel = "file." .. name
    local tok = TOKEN
    local wrap = function(a, ...)
        if IO.token ~= tok then return orig(a, ...) end
        local b = FBusy
        if b and SysTime() - b < 0.5 then return orig(a, ...) end -- file.Read -> file.Open...
        D.cost = D.cost + 1
        local c = callerOf(getinfo(2, "Sl"))
        local e = D.fileFn[sLabel] or fileEntry(sLabel)
        local t0 = SysTime()
        FBusy = t0
        return fileLibDone(e, c, a, t0, orig(a, ...))
    end
    put(file, name, orig, wrap)
end

local function fileMetaDone(e, c, w, t0, ...)
    local dt = SysTime() - t0
    e.n = e.n + 1
    e.t = e.t + dt
    if dt > e.max then e.max = dt end
    if c then fileCall(e, c, dt, w) end
    return ...
end

local function wrapFileMeta(tbl, name)
    local orig = origOf(tbl, name)
    if type(orig) ~= "function" then return end
    local sLabel = "File:" .. name
    local tok = TOKEN
    local wrap = function(f, ...)
        if IO.token ~= tok then return orig(f, ...) end
        local b = FBusy
        if b and SysTime() - b < 0.5 then return orig(f, ...) end
        D.cost = D.cost + 1
        local e = D.fileFn[sLabel] or fileEntry(sLabel)
        local n, c, w = e.n, nil, 1
        if n < SRC_ALL then
            c = callerOf(getinfo(2, "Sl"))
        elseif random(SRC_EVERY) == 1 then
            c, w = callerOf(getinfo(2, "Sl")), SRC_EVERY
        end
        return fileMetaDone(e, c, w, SysTime(), orig(f, ...))
    end
    put(tbl, name, orig, wrap)
end

local function attachFiles()
    if not istable(file) then return end
    for _, k in ipairs(FILE_LIB) do wrapFileLib(k) end
    local mt = FindMetaTable("File")
    if istable(mt) then
        for _, t in ipairs(methodTables(mt)) do
            for _, k in ipairs(FILE_META) do wrapFileMeta(t, k) end
        end
    end
end

--------------------------------------------------------------------------
-- 3. NW vars (serveur)
--------------------------------------------------------------------------

local NW_TYPES = { "Angle", "Bool", "Entity", "Float", "Int", "String", "Vector" }
local NW_METAS = { "Entity", "Player", "Weapon", "NPC", "Vehicle" }

local function absf(x) return x < 0 and -x or x end

-- Meme valeur que celle deja en place ? (lue avant l'ecriture)
local SAME = {
    Bool = function(v, old) return (not not v) == (not not old) end,
    Float = function(v, old)
        if type(v) ~= "number" or type(old) ~= "number" then return v == old end
        return absf(v - old) <= 1e-6 * (1 + absf(v))  -- stocke en flottant 32 bits
    end,
    Int = function(v, old)
        if v == old then return true end
        if type(v) ~= "number" or type(old) ~= "number" then return false end
        return old == (v >= 0 and math.floor(v) or math.ceil(v))
    end,
    String = function(v, old) return old == tostring(v) end,
    Entity = function(v, old)
        if v == old then return true end
        return not IsValid(v) and not IsValid(old)
    end,
}
local function sameDefault(v, old) return v == old end

local function nwEntry(name, sType)
    local e = D.nw[name]
    if not e then
        if D.nwKeys >= MAX_KEYS then
            name = "(autres noms)"
            e = D.nw[name]
        end
        if not e then
            e = { name = name, ty = sType, n = 0, same = 0, t = 0, max = 0, cls = {}, src = {}, srcN = 0, est = false }
            D.nw[name] = e
            D.nwKeys = D.nwKeys + 1
        end
    end
    return e
end

local function nwDone(e, ent, bSame, c, w, t0, ...)
    local dt = SysTime() - t0
    e.n = e.n + 1
    e.t = e.t + dt
    if dt > e.max then e.max = dt end
    if bSame then e.same = e.same + 1 end
    local sCls = ent:GetClass()
    e.cls[sCls] = (e.cls[sCls] or 0) + 1
    local k = D.nwCls[sCls]
    if not k then k = { n = 0, same = 0 } D.nwCls[sCls] = k end
    k.n = k.n + 1
    if bSame then k.same = k.same + 1 end
    if c then
        addSrc(e, c, nil, w)
        if w > 1 then e.est = true end
    end
    return ...
end

local function wrapNW(meta, sSet, sGet, sKind, sType)
    local orig = origOf(meta, sSet)
    if type(orig) ~= "function" then return end
    local get = meta[sGet]
    if type(get) ~= "function" then get = (FindMetaTable("Entity") or {})[sGet] end
    get = unwrapped(get)
    if type(get) ~= "function" then return end
    local same = SAME[sType] or sameDefault
    local sTy = sKind .. " " .. sType

    local tok = TOKEN
    local wrap = function(ent, name, v, ...)
        if IO.token ~= tok then return orig(ent, name, v, ...) end
        -- Entite NULL : l'ecriture d'origine leve sa propre erreur
        local bOk, old = pcall(get, ent, name)
        if not bOk then return orig(ent, name, v, ...) end
        D.cost = D.cost + 1
        local e = D.nw[name] or nwEntry(name, sTy)
        local n, c, w = e.n, nil, 1
        if n < SRC_ALL then
            c = callerOf(getinfo(2, "Sl"))
        elseif random(SRC_EVERY) == 1 then
            c, w = callerOf(getinfo(2, "Sl")), SRC_EVERY
        end
        return nwDone(e, ent, same(v, old), c, w, SysTime(), orig(ent, name, v, ...))
    end
    put(meta, sSet, orig, wrap)
end

local function attachNW()
    for _, sMeta in ipairs(NW_METAS) do
        local meta = FindMetaTable(sMeta)
        if istable(meta) then
            for _, sType in ipairs(NW_TYPES) do
                wrapNW(meta, "SetNW" .. sType, "GetNW" .. sType, "NW", sType)
                wrapNW(meta, "SetNW2" .. sType, "GetNW2" .. sType, "NW2", sType)
                wrapNW(meta, "SetNetworked" .. sType, "GetNetworked" .. sType, "NW", sType)
            end
            wrapNW(meta, "SetNW2Var", "GetNW2Var", "NW2", "Var")
            wrapNW(meta, "SetNetworkedVar", "GetNetworkedVar", "NW", "Var")
        end
    end
end

--------------------------------------------------------------------------
-- Capture
--------------------------------------------------------------------------

local function attach(bClient)
    local cfg = SProf.Config and SProf.Config.MesureES
    local function on(k) return cfg == nil or cfg == true or (istable(cfg) and cfg[k] ~= false) end

    TOKEN = {}
    IO.token = TOKEN
    IO.client = bClient or false
    if on("sql") then attachSql(bClient) end
    if on("fichiers") then attachFiles() end
    if not bClient and on("nwvars") then attachNW() end
end

-- Pose les enveloppes (debut de capture). bClient : capture client (pas de NW vars
-- ni de mysqloo).
function SProf.IOStart(bClient)
    if IO.token then SProf.IOStop() end
    if SProf.Config and SProf.Config.MesureES == false then return false end
    D = newData(bClient)
    IO.D = D
    SBusy, FBusy = false, false
    attach(bClient)
    return true
end

-- Retire les enveloppes (fin de capture). Les donnees restent pour SProf.IOReport.
function SProf.IOStop()
    IO.token = nil
    restoreAll()
    if D then D.t1 = D.t1 or SysTime() end
    SBusy, FBusy = false, false
    MooMetaDone = {}
    SrcCache = {}
    NormCache, NormN = {}, 0
end

--------------------------------------------------------------------------
-- Rapport
--------------------------------------------------------------------------

local function r2(x, d) return math.Round(x, d or 2) end
local function ms(s) return r2(s * 1000, 3) end
local function us(s, n) return n > 0 and r2(s / n * 1e6, 1) or 0 end

local function sortedValues(t, fKey, iMax)
    local out = {}
    for _, v in pairs(t) do out[#out + 1] = v end
    table.sort(out, function(a, b) return fKey(a) > fKey(b) end)
    for i = #out, iMax + 1, -1 do out[i] = nil end
    return out
end

local function topSrc(e)
    local best
    for _, s in pairs(e.src) do
        if not best or s.n > best.n then best = s end
    end
    return best
end

local function srcList(e, iMax)
    local out = {}
    for _, s in ipairs(sortedValues(e.src, function(s) return s.n end, iMax)) do
        out[#out + 1] = { src = s.c.s, addon = s.c.a, appelant = s.o and s.o.s or nil, n = math.floor(s.n + 0.5) }
    end
    return out
end

local function topCounts(t, iMax)
    local tmp = {}
    for k, n in pairs(t) do tmp[#tmp + 1] = { k = k, n = n } end
    table.sort(tmp, function(a, b) return a.n > b.n end)
    local parts = {}
    for i = 1, math.min(#tmp, iMax) do parts[i] = sanitize(tmp[i].k) .. " " .. tmp[i].n end
    return table.concat(parts, ", ")
end

-- Sections du rapport : { sql =, fichiers =, nwvars = } (nil sans capture)
function SProf.IOReport()
    local d = IO.D
    if not d then return nil end
    local dur = math.max((d.t1 or SysTime()) - d.t0, 0.001)
    local function ps(n) return r2(n / dur, 2) end

    -- SQL
    local nSq, tSq = 0, 0
    for _, e in pairs(d.sqlite) do nSq, tSq = nSq + e.n, tSq + e.t end
    local sqlite = {}
    for _, e in ipairs(sortedValues(d.sqlite, function(e) return e.t end, 40)) do
        local s = topSrc(e)
        sqlite[#sqlite + 1] = {
            q = e.q, f = e.f, n = e.n, ns = ps(e.n), ms = ms(e.t), us = us(e.t, e.n),
            max = ms(e.max), err = e.err,
            src = s and s.c.s or nil, addon = s and s.c.a or nil, appelant = s and s.o and s.o.s or nil,
            sources = e.srcN > 1 and srcList(e, 5) or nil,
        }
    end

    local nMoo, nRet, tCb = 0, 0, 0
    for _, e in pairs(d.moo) do nMoo, nRet, tCb = nMoo + e.n, nRet + e.latN, tCb + e.cb end
    local moo = {}
    for _, e in ipairs(sortedValues(d.moo, function(e) return e.n + e.cb * 1000 end, 40)) do
        local s = topSrc(e)
        moo[#moo + 1] = {
            q = e.q, f = e.f, n = e.n, crees = e.created, ns = ps(e.n),
            retours = e.latN, sansCallback = e.noCb,
            attenteMs = e.latN > 0 and ms(e.lat / e.latN) or nil, attenteMax = ms(e.latMax),
            cbMs = ms(e.cb), cbUs = us(e.cb, e.cbN), cbMax = ms(e.cbMax), cbN = e.cbN,
            src = s and s.c.s or nil, addon = s and s.c.a or nil, appelant = s and s.o and s.o.s or nil,
            sources = e.srcN > 1 and srcList(e, 5) or nil,
        }
    end

    local waits, nW, tW = {}, 0, 0
    for _, e in ipairs(sortedValues(d.waits, function(e) return e.t end, 30)) do
        nW, tW = nW + e.n, tW + e.t
        waits[#waits + 1] = { q = e.q, src = e.c.s, addon = e.c.a, n = e.n, ms = ms(e.t), max = ms(e.max) }
    end

    -- Fichiers
    local nF, tF = 0, 0
    local fonctions, calls = {}, {}
    for _, e in ipairs(sortedValues(d.fileFn, function(e) return e.t end, 60)) do
        nF, tF = nF + e.n, tF + e.t
        fonctions[#fonctions + 1] = { f = e.f, n = e.n, ns = ps(e.n), ms = ms(e.t), us = us(e.t, e.n), max = ms(e.max) }
        for _, pc in pairs(e.calls) do
            calls[#calls + 1] = { e = e, pc = pc }
        end
    end
    local function outCall(x)
        local pc, n = x.pc, math.floor(x.pc.n + 0.5)
        return {
            f = x.e.f, src = pc.c.s, addon = pc.c.a, n = n, ns = ps(n), ms = ms(pc.t),
            us = us(pc.t, pc.n), max = ms(pc.max),
            ex = type(pc.ex) == "string" and sanitize(pc.ex):sub(1, 120) or nil,
            estime = x.e.est or nil,
        }
    end
    table.sort(calls, function(a, b) return a.pc.t > b.pc.t end)
    local parTemps = {}
    for i = 1, math.min(#calls, 40) do parTemps[i] = outCall(calls[i]) end
    table.sort(calls, function(a, b) return a.pc.n > b.pc.n end)
    local parNombre = {}
    for i = 1, math.min(#calls, 25) do parNombre[i] = outCall(calls[i]) end
    local chemins = {}
    local tPaths = {}
    for p, v in pairs(d.paths) do tPaths[#tPaths + 1] = { p = p, n = v.n, t = v.t } end
    table.sort(tPaths, function(a, b) return a.n > b.n end)
    for i = 1, math.min(#tPaths, 25) do
        chemins[i] = { chemin = sanitize(tPaths[i].p):sub(1, 160), n = tPaths[i].n, ns = ps(tPaths[i].n), ms = ms(tPaths[i].t) }
    end

    local out = {
        sql = {
            dur = r2(dur, 1), refresh = d.refresh > 0 and d.refresh or nil,
            sqlite = { n = nSq, ns = ps(nSq), ms = ms(tSq), list = sqlite },
            mysqloo = (not d.client) and {
                ok = d.mooOk, metas = d.mooMetas, n = nMoo, ns = ps(nMoo), retours = nRet,
                cbMs = ms(tCb), list = moo,
            } or nil,
            waits = { n = nW, ms = ms(tW), list = waits },
        },
        fichiers = {
            dur = r2(dur, 1), n = nF, ns = ps(nF), ms = ms(tF),
            fonctions = fonctions, parTemps = parTemps, parNombre = parNombre, chemins = chemins,
            echantillon = SRC_EVERY,
        },
    }

    if not d.client then
        local nN, nSame, tN = 0, 0, 0
        for _, e in pairs(d.nw) do nN, nSame, tN = nN + e.n, nSame + e.same, tN + e.t end
        local noms = {}
        for _, e in ipairs(sortedValues(d.nw, function(e) return e.n end, 50)) do
            local s = topSrc(e)
            noms[#noms + 1] = {
                nom = sanitize(e.name), type = e.ty, n = e.n, ns = ps(e.n), meme = e.same,
                pctMeme = e.n > 0 and r2(e.same / e.n * 100, 1) or 0,
                ms = ms(e.t), us = us(e.t, e.n), max = ms(e.max),
                classes = topCounts(e.cls, 4),
                src = s and s.c.s or nil, addon = s and s.c.a or nil,
                sources = e.srcN > 1 and srcList(e, 4) or nil, estime = e.est or nil,
            }
        end
        local classes = {}
        local tCls = {}
        for c, k in pairs(d.nwCls) do tCls[#tCls + 1] = { c = c, n = k.n, same = k.same } end
        table.sort(tCls, function(a, b) return a.n > b.n end)
        for i = 1, math.min(#tCls, 30) do
            local k = tCls[i]
            classes[i] = { classe = sanitize(k.c), n = k.n, ns = ps(k.n), meme = k.same,
                pctMeme = r2(k.same / math.max(k.n, 1) * 100, 1) }
        end
        out.nwvars = {
            dur = r2(dur, 1), n = nN, ns = ps(nN), meme = nSame,
            pctMeme = nN > 0 and r2(nSame / nN * 100, 1) or 0, ms = ms(tN),
            noms = noms, classes = classes, echantillon = SRC_EVERY,
        }
    end

    out.appels = d.cost -- appels instrumentes (surcout : voir le README)
    IO.D, D = nil, nil
    return out
end

--------------------------------------------------------------------------
-- Lua refresh : retire les enveloppes de la version precedente et, si une
-- capture tourne, pose celles de cette version (compteurs gardes si le
-- format n'a pas change)
--------------------------------------------------------------------------

if IO.token ~= nil then
    IO.token = nil
    restoreAll()
    local bClient = IO.client
    if (bClient and SProf.ClientActive) or (not bClient and SProf.Active) then
        local old = IO.D
        if istable(old) and old.v == VERSION and old.client == bClient then
            D = old
        else
            D = newData(bClient)
            if istable(old) then D.t0 = old.t0 or D.t0 end
            IO.D = D
        end
        D.refresh = (D.refresh or 0) + 1
        SBusy, FBusy = false, false
        attach(bClient)
    end
elseif istable(IO.D) and IO.D.v == VERSION then
    D = IO.D -- capture finie, rapport pas encore construit
end

