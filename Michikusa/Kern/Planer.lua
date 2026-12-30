-- Michikusa: Planer, die Regeln. Hier steht, was ein Termin ist, wer ihn sehen und aendern darf und wer einen Platz hat. Kein Senden, kein Fenster.
-- Raum = wem ein Termin gehoert:  g:Seite:Realm:Gilde   p:Nummer (geschlossene Gruppe)   w:Seite:Realm (freie Spielwelt)
local K = MichikusaKern
local P = {}
K.planer = P
P.ART = { { "Dungeon", 1, 1, 3 }, { "Schlachtzug", 2, 5, 13 }, { "Quests", 0, 0, 5 }, { "Gildentreffen", 0, 0, 40 } }   -- Name, uebliche Plaetze Tank, Heilung, Schaden
P.GRENZE = { titel = 40, notiz = 120, ort = 40, name = 40, gruppe = 24, voraus = 180 * 86400, alt = 2 * 86400, weg = 30 * 86400, jeRaum = 200, jeSpielerWelt = 3, zusagen = 120 }
local G = P.GRENZE
function P.db() MichikusaDB = MichikusaDB or {}; local d = MichikusaDB; d.planer = d.planer or {}; d.planer.raeume = d.planer.raeume or {}; return d.planer end
function P.cdb() MichikusaCharDB = MichikusaCharDB or {}; return MichikusaCharDB end
local function rein(v) if issecretvalue and issecretvalue(v) then return nil end return v end   -- geheime Werte des Spiels nie anfassen
P.rein = rein

-- Wer bin ich -------------------------------------------------------------------------------------------------------------
function P.voll(einheit)   -- in Forever ist der zweite Rueckgabewert der Nachname, nicht der Realm
    if not UnitName then return end
    local a, b = UnitName(einheit); a, b = rein(a), rein(b); if type(a) ~= "string" or a == "" then return end
    if type(b) == "string" and b ~= "" and not a:find(" ", 1, true) then return a .. " " .. b end return a
end
function P.ich() return P.voll("player") or "?" end
-- Der Server nennt denselben Realm mal CAMWOWEU4Realm5PvE, mal CAMWOWEU5Realm5PvE: nur der hintere Teil zaehlt
function P.realmKern(x) x = tostring(x or "?"):gsub("%s", ""); return x:match("Realm%d+(%a+)$") or x end
function P.realm()   -- manchmal nennt das Spiel (noch) keinen Realm: dann gilt der zuletzt gesehene
    local v = GetNormalizedRealmName and rein(GetNormalizedRealmName()) or ""; if v == "" then v = GetRealmName and rein(GetRealmName()) or "" end
    if v ~= "" then P.cdb().realm = P.realmKern(v) end return P.cdb().realm or "PvE"
end
function P.seite() return (UnitFactionGroup and rein((UnitFactionGroup("player")))) == "Horde" and "H" or "A" end
function P.gilde() if not (IsInGuild and IsInGuild()) then return nil end local n = GetGuildInfo and rein((GetGuildInfo("player"))); return type(n) == "string" and n ~= "" and n or nil end
function P.rang() local _, _, r = GetGuildInfo("player"); return tonumber(rein(r)) or 99 end
function P.gildenRaum() local g = P.gilde(); return g and ("g:%s:%s:%s"):format(P.seite(), P.realm(), g) end
function P.weltRaum() return ("w:%s:%s"):format(P.seite(), P.realm()) end
function P.sichtVon(raum) local a = type(raum) == "string" and raum:sub(1, 2); return a == "g:" and "gilde" or a == "p:" and "gruppe" or a == "w:" and "welt" or nil end
function P.weltAn() return P.cdb().welt == true end
local function r(raum) return P.db().raeume[raum] end
function P.binMitglied(raum)   -- darf DIESER Charakter den Raum sehen? Jede Anzeige und jedes Senden fragt hier.
    local s = P.sichtVon(raum)
    if s == "gilde" then return raum == P.gildenRaum() elseif s == "welt" then return raum == P.weltRaum() end   -- "Freie Spielwelt" liegt nur auf diesem Rechner
    local x = r(raum); local m = x and x.mitglieder and x.mitglieder[P.ich()]; return m ~= nil and m.s == "ja" and x.seite == P.seite() and x.realm == P.realm()
end
function P.raum(raum) local d = P.db().raeume; d[raum] = d[raum] or { termine = {} }; return d[raum] end
function P.raumName(t) if t.sicht == "gilde" then return P.gilde() or "Gilde" elseif t.sicht == "welt" then return "Freie Spielwelt" end local x = r(t.raum); return x and x.name or "Geschlossene Gruppe" end

-- Texte saeubern: keine Farbcodes, Links, Bilder, Zeilenumbrueche; Laenge in Zeichen, nie mitten im Umlaut trennen ---------------------
function P.sauber(t, lang)
    if type(t) ~= "string" then return "" end
    t = t:gsub("[%c]", " "):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:|]*:", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|K.-|k", ""):gsub("|n", " "):gsub("|", ""):gsub("%s+", " "):match("^%s*(.-)%s*$")
    local n, i = 0, 1
    while i <= #t do
        local b = t:byte(i); local l = b < 128 and 1 or b >= 194 and b < 224 and 2 or b >= 224 and b < 240 and 3 or b >= 240 and b < 245 and 4 or 0
        local ok = l > 0 and i + l - 1 <= #t; for k = i + 1, i + l - 1 do local c = t:byte(k); if not c or c < 128 or c > 191 then ok = false end end
        if not ok then t = t:sub(1, i - 1) .. t:sub(i + 1) else n = n + 1; if n > lang then return (t:sub(1, i - 1):gsub("%s+$", "")) end i = i + l end
    end
    return t
end
function P.sauberName(t) t = P.sauber(t, G.name); return t ~= "" and not t:find("[%d%p]", 1) and t or t:match("^[^%d%c|;,~^]+$") end
local function ganz(v, a, b) v = tonumber(v); if not v or v ~= v or v ~= math.floor(v) or v < a or v > b then return nil end return v end
P.ganz = ganz
-- Einen fremden oder eigenen Termin pruefen. Gibt einen NEUEN, sauberen Termin zurueck oder nil und den Grund.
function P.pruefe(t, jetzt)
    jetzt = jetzt or GetServerTime()
    if type(t) ~= "table" then return nil, "kein Termin" end
    local s = P.sichtVon(t.raum); if not s then return nil, "Unbekannte Sichtbarkeit." end
    local id = type(t.id) == "string" and t.id:match("^%w[%w%-]+$"); if not id or #id > 40 then return nil, "Nummer fehlt" end
    local von = P.sauberName(t.von); if not von then return nil, "Ersteller fehlt" end
    local v, zeit = ganz(t.v, 1, 1e6), ganz(t.zeit, 1e9, jetzt + 600); if not v or not zeit then return nil, "Fassung stimmt nicht" end
    local o = { raum = t.raum, sicht = s, id = id, von = von, v = v, zeit = zeit, zusagen = {} }
    if t.weg then o.weg = true; o.beginn = ganz(t.beginn, 1e9, 4e9) or zeit; return o end
    o.art = ganz(t.art, 1, #P.ART); if not o.art then return nil, "Art fehlt." end
    o.beginn = ganz(t.beginn, 1e9, 4e9); if not o.beginn then return nil, "Zeit fehlt." end
    if o.beginn > jetzt + G.voraus then return nil, "So weit im Voraus geht es nicht. Höchstens ein halbes Jahr." end
    o.titel, o.notiz, o.ort = P.sauber(t.titel, G.titel), P.sauber(t.notiz, G.notiz), P.sauber(t.ort, G.ort)
    o.von_st, o.bis_st = ganz(t.von_st, 1, 60) or 1, ganz(t.bis_st, 1, 60) or 60; if o.von_st > o.bis_st then return nil, "Die Stufen passen nicht zusammen." end
    local p = type(t.plaetze) == "table" and t.plaetze or {}; o.plaetze = {}
    for _, a in ipairs({ "T", "H", "S" }) do o.plaetze[a] = ganz(p[a], 0, 40) or 0 end
    o.sofort = t.sofort and true or nil; o.quests = {}; for i, q in ipairs(type(t.quests) == "table" and t.quests or {}) do q = ganz(q, 1, 9999999); if q and #o.quests < 12 then o.quests[#o.quests + 1] = q end end
    local pu = t.punkt; if type(pu) == "table" and ganz(pu.k, 1, 99999) and tonumber(pu.x) and tonumber(pu.y) and pu.x >= 0 and pu.x <= 1 and pu.y >= 0 and pu.y <= 1 then o.punkt = { k = tonumber(pu.k), x = tonumber(pu.x), y = tonumber(pu.y) } end
    if o.plaetze.T + o.plaetze.H + o.plaetze.S < 1 then return nil, "Bitte mindestens einen Platz angeben." end
    return o
end
local KLASSE = { WARRIOR = 1, PALADIN = 1, HUNTER = 1, ROGUE = 1, PRIEST = 1, SHAMAN = 1, MAGE = 1, WARLOCK = 1, DRUID = 1 }
function P.pruefeZusage(z, jetzt)
    if type(z) ~= "table" then return end
    if not (z.a == "ja" or z.a == "vielleicht" or z.a == "nein") then return end
    local zeit = ganz(z.z, 1e9, (jetzt or GetServerTime()) + 600); if not zeit then return end
    return { a = z.a, r = (z.r == "T" or z.r == "H" or z.r == "S") and z.r or "S", k = KLASSE[z.k] and z.k or nil, stufe = ganz(z.stufe, 1, 60), z = zeit, seit = ganz(z.seit, 1e9, zeit) or zeit, gast = z.gast and true or nil, q = type(z.q) == "string" and z.q:match("^[%d,]*$") and #z.q <= 120 and z.q ~= "" and z.q or nil }
end

-- Ablage ---------------------------------------------------------------------------------------------------------------------------
function P.hole(raum, id) if not P.binMitglied(raum) then return end local x = r(raum); local t = x and x.termine[id]; if t and not t.weg then return t end end
function P.roh(raum, id) local x = r(raum); return x and x.termine[id] end
-- neuer Stand gewinnt: hoehere Fassung, bei gleicher die spaetere Zeit, dann der Absender im Alphabet (damit alle dasselbe behalten)
function P.neuer(a, b) if not b then return true end if a.v ~= b.v then return a.v > b.v end if a.zeit ~= b.zeit then return a.zeit > b.zeit end return (a.weg and 1 or 0) > (b.weg and 1 or 0) end
function P.lege(t)   -- t ist geprueft; true = etwas hat sich geaendert
    local x = P.raum(t.raum); local alt = x.termine[t.id]
    if alt and alt.von ~= t.von then return false end   -- eine Nummer gehoert fuer immer ihrem Ersteller
    if not P.neuer(t, alt) then return false end
    if not alt then local n = 0 for _ in pairs(x.termine) do n = n + 1 end if n >= G.jeRaum then return false end end
    if alt and not t.weg then t.zusagen = alt.zusagen or {} end
    x.termine[t.id] = t
    return true
end
function P.legeZusage(raum, id, name, z)
    local t = P.roh(raum, id); if not t or t.weg then return false end
    local alt = t.zusagen[name]
    if alt and (alt.z > z.z or (alt.z == z.z and P.zeile(alt) >= P.zeile(z))) then return false end
    if not alt then local n = 0 for _ in pairs(t.zusagen) do n = n + 1 end if n >= G.zusagen then return false end end
    if alt and alt.a == "ja" and z.a == "ja" and alt.r == z.r then z.seit = math.min(alt.seit or alt.z, z.seit or z.z) end   -- wer nur die Stufe nachmeldet, behaelt seinen Platz
    t.zusagen[name] = z
    return true
end
function P.zeile(z) return table.concat({ z.a, z.r or "", z.k or "", z.stufe or "", z.seit or "", z.gast and 1 or 0, z.q or "" }, ",") end
function P.aufraeumen(jetzt)   -- alte Termine und alte Loeschmarken verfallen; Raeume alter Gilden werden nie gezeigt und nach 30 Tagen vergessen
    jetzt = jetzt or GetServerTime()
    for raum, x in pairs(P.db().raeume) do
        for id, t in pairs(x.termine or {}) do if (t.beginn or 0) < jetzt - G.alt and (not t.weg or t.zeit < jetzt - G.weg) then x.termine[id] = nil end end
        if P.sichtVon(raum) == "gilde" then
            if raum == P.gildenRaum() then x.gesehen = jetzt elseif not next(x.termine) and (x.gesehen or 0) < jetzt - G.weg then P.db().raeume[raum] = nil end
        end
    end
end
function P.liste()
    local l = {}
    for raum, x in pairs(P.db().raeume) do if P.binMitglied(raum) then for _, t in pairs(x.termine) do if not t.weg and not (P.db().versteckt and P.db().versteckt[t.von]) then l[#l + 1] = t end end end end
    table.sort(l, function(a, b) if a.beginn ~= b.beginn then return a.beginn < b.beginn end return a.id < b.id end)
    return l
end

-- Wer hat einen Platz ------------------------------------------------------------------------------------------------------------------
function P.stand(t)
    local s = { rolle = { T = {}, H = {}, S = {} }, warte = {}, vielleicht = {}, nein = {}, offen = {}, dabei = 0, plaetze = (t.plaetze.T + t.plaetze.H + t.plaetze.S), fehlt = {} }
    local n, frei = {}, t.plaetze.T + t.plaetze.H == 0   -- ohne Rollen (Questen, Treffen) zaehlt nur, wer zuerst da war
    for name, z in pairs(t.zusagen) do
        if z.a == "vielleicht" then s.vielleicht[#s.vielleicht + 1] = name elseif z.a == "nein" then s.nein[#s.nein + 1] = name
        else n[#n + 1] = { name = name, r = z.r, k = z.k, stufe = z.stufe, seit = z.seit or z.z } end
    end
    table.sort(n, function(a, b) if a.seit ~= b.seit then return a.seit < b.seit end return a.name < b.name end)   -- wer zuerst kam, hat den Platz; auf jedem Rechner gleich
    for _, z in ipairs(n) do
        if frei then z.r = "S" end
        if #s.rolle[z.r] < t.plaetze[z.r] then table.insert(s.rolle[z.r], z); s.dabei = s.dabei + 1
        else s.warte[#s.warte + 1] = z.name; if z.name == P.ich() then s.ichWarte = true end end
    end
    for _, l in ipairs({ s.vielleicht, s.nein, s.offen }) do table.sort(l) end
    for a, x in pairs(s.rolle) do s.fehlt[a] = t.plaetze[a] - #x end
    return s
end

-- Zeit ------------------------------------------------------------------------------------------------------------------------------------
-- Gespeichert wird die Weltzeit in Sekunden. Angezeigt wird die Uhr deines Rechners; weicht die Uhr des Realms ab, steht sie dahinter.
function P.serverAbstand()   -- Realm-Uhr minus eigene Uhr, auf Viertelstunden
    if not GetGameTime then return 0 end
    local h, m = GetGameTime(); h, m = tonumber(rein(h)), tonumber(rein(m)); if not h or not m then return 0 end
    local d = date("*t", GetServerTime()); local a = (h * 60 + m) - (d.hour * 60 + d.min); a = (a + 720) % 1440 - 720
    return math.floor(a / 15 + 0.5) * 900
end
function P.zeiten(z)
    local a = P.serverAbstand(); local ort = P.uhr(z, true)
    if a == 0 then return ort end
    local d, e = date("*t", z), date("*t", z + a); local tag = e.yday ~= d.yday and (P.uhr(z + a):match("^(.-),") .. ", ") or ""
    return ort, tag .. ("%02d:%02d"):format(e.hour, e.min)
end

-- Rechte --------------------------------------------------------------------------------------------------------------------------------------
function P.istMein(t) return t.von == P.ich() end
function P.leitungBis() return tonumber(P.db().rangAendern) or 1 end   -- Raenge 0 und 1 duerfen fremde Gildentermine absagen
function P.anlegenBis() return tonumber(P.db().rangAnlegen) or 99 end
function P.darfAendern(t) return P.istMein(t) or (t.sicht == "gilde" and P.rang() <= P.leitungBis()) end
function P.darfAnlegen(sicht) if sicht == "gilde" then if not P.gilde() then return false, "Du bist in keiner Gilde." end if P.rang() > P.anlegenBis() then return false, "In deiner Gilde darf dein Rang keine Termine anlegen." end elseif sicht == "welt" and not P.weltAn() then return false, "Die freie Spielwelt ist aus. Schalte sie im Menü unter Planer ein." end return true end

-- Eigene Rolle ----------------------------------------------------------------------------------------------------------------------------------
local KANN = { WARRIOR = "T", PALADIN = "H", PRIEST = "H", SHAMAN = "H", DRUID = "H" }
function P.meineRolle(x) P.cdb().rolle = x end
function P.rolleVorschlag(t)
    local ich = t and t.zusagen and t.zusagen[P.ich()]
    if P.cdb().rolle then return P.cdb().rolle end
    if ich then return ich.r end
    local B = K.an("Berater") and K.teil("Berater").ns; local text = B and B.wahl and B.kurz and K.sicher(function() return B.kurz((B.wahl())) end)   -- der Berater kennt die gewaehlte Spielweise
    if type(text) == "string" then if text:find("Tank") and not text:find("Tier") then return "T" elseif text:find("Heil") then return "H" end end
    return "S", KANN[select(2, UnitClass("player")) or ""]
end

-- Handeln (senden uebernimmt PlanerNetz.lua ueber P.sende...) --------------------------------------------------------------------------------------
local function nummer() local g = (UnitGUID and rein(UnitGUID("player")) or "x"):gsub("[^%w]", ""):sub(-10); P.lfd = (P.lfd or 0) + 1; return ("%s-%x-%x%x"):format(g, GetServerTime(), P.lfd, math.random(1, 4095)) end
P.nummer = nummer
function P.entwurf(tag)
    local j = GetServerTime(); local b = tag and time({ year = date("*t", tag).year, month = date("*t", tag).month, day = date("*t", tag).day, hour = 20 }) or j + 86400
    if not tag or b <= j then b = math.floor(j / 1800 + 1) * 1800 end   -- naechste halbe Stunde; an einem angeklickten Tag 20 Uhr
    local sicht = P.gilde() and P.darfAnlegen("gilde") and "gilde" or "gruppe"; local e = { quests = {}, sicht = sicht, raum = sicht == "gilde" and P.gildenRaum() or P.ersteGruppe(), art = 1, ort = "", titel = "", notiz = "", beginn = b, von_st = 1, bis_st = 60, plaetze = { T = 1, H = 1, S = 3 } }
    P.vorgabe(e); return e
end
function P.vorgabe(e) local a = P.ART[e.art]; e.plaetze = { T = a[2], H = a[3], S = a[4] } end
function P.raeumeZurWahl()
    local l = {}; if P.gilde() then l[#l + 1] = { "gilde", P.gildenRaum() } end
    for raum, x in pairs(P.db().raeume) do if P.sichtVon(raum) == "gruppe" and P.binMitglied(raum) then l[#l + 1] = { "gruppe", raum, x.name or "" } end end
    table.sort(l, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return (a[3] or "") < (b[3] or "") end); if P.weltAn() then l[#l + 1] = { "welt", P.weltRaum() } end
    return l
end
function P.ersteGruppe() for _, x in ipairs(P.raeumeZurWahl()) do if x[1] == "gruppe" then return x[2] end end end
function P.dreheSicht(e, d) local l, i = P.raeumeZurWahl(), 0; if #l == 0 then return end for n, x in ipairs(l) do if x[2] == e.raum then i = n end end i = (i - 1 + d) % #l + 1; e.sicht, e.raum = l[i][1], l[i][2] end
function P.orte(art)   -- Namen und Stufen aus dem Handbuch
    if P.ortListe and P.ortListe[art] then return P.ortListe[art] end
    P.ortListe = P.ortListe or {}; local l = {}
    local F = K.an("OneForAll") and K.teil("OneForAll").ns
    for _, d in ipairs(F and F.DUNGEONS or {}) do if (art == 2) == (d.raid and true or false) and art <= 2 then l[#l + 1] = { n = P.sauber(F.DungeonName and K.sicher(F.DungeonName, d) or F.L and F.L[d.name] or d.name, G.ort), a = d.minLevel or 1, b = d.maxLevel or 60 } end end
    if art == 3 and K.quest then local da = {}; for _, q in ipairs(K.quest.meineQuests()) do if q.gebiet ~= "" and not da[q.gebiet] then da[q.gebiet] = true; l[#l + 1] = { n = P.sauber(q.gebiet, G.ort), a = 1, b = 60 } end end end   -- Gebiete aus dem Questlog
    if art == 4 then for _, k in ipairs(P.seite() == "H" and { 1454, 1456, 1458 } or { 1453, 1455, 1457 }) do local i = C_Map and K.sicher(C_Map.GetMapInfo, k); if i and rein(i.name) then l[#l + 1] = { n = i.name, a = 1, b = 60 } end end end   -- Hauptstaedte in der Sprache des Spiels
    table.sort(l, function(x, y) if x.a ~= y.a then return x.a < y.a end return x.n < y.n end); if art ~= 4 or true then table.insert(l, 1, { n = "", a = 1, b = 60 }) end
    if art ~= 3 then P.ortListe[art] = l end return l
end
function P.dreheOrt(e, d)
    local l, i = P.orte(e.art), 1; for n, x in ipairs(l) do if x.n == e.ort then i = n end end
    if e.ort == "" and d > 0 then local st = UnitLevel("player") or 1; for n, x in ipairs(l) do if n > 1 and st >= x.a and st <= x.b + 3 then i = n - 1 break end end end   -- beim ersten Klick gleich etwas Passendes
    i = (i - 1 + d) % #l + 1; e.ort, e.von_st, e.bis_st = l[i].n, l[i].a, math.min(60, l[i].b)
end
function P.speichere(e)
    local jetzt = GetServerTime(); if not e.raum then return nil, "Leg zuerst im Menü unter Planer eine Gruppe an." end
    if not e.id then local ok, warum = P.darfAnlegen(e.sicht); if not ok then return nil, warum end end
    if e.beginn < jetzt then return nil, "Dieser Zeitpunkt ist schon vorbei." end
    local alt = e.id and P.roh(e.altRaum or e.raum, e.id)
    if alt and not P.istMein(alt) then return nil, "Das kann nur " .. alt.von .. " ändern." end
    if alt and e.altRaum and e.altRaum ~= e.raum then   -- Sichtbarkeit gewechselt: im alten Raum eine Loeschmarke hinterlassen, im neuen Raum als neuer Termin beginnen
        P.sageAb(alt); e.id, alt = nil, nil
        local ok, warum = P.darfAnlegen(e.sicht); if not ok then return nil, warum end
    end
    local t, warum = P.pruefe({ raum = e.raum, id = e.id or nummer(), von = P.ich(), v = alt and alt.v + 1 or 1, zeit = jetzt, quests = e.quests, punkt = e.punkt, sofort = e.sofort, art = e.art, beginn = e.beginn, titel = e.titel, notiz = e.notiz, ort = e.ort, von_st = e.von_st, bis_st = e.bis_st, plaetze = e.plaetze }, jetzt)
    if not t then return nil, warum end
    if not P.lege(t) then return nil, "Der Termin konnte nicht gespeichert werden." end
    t = P.roh(t.raum, t.id)
    if not alt then P.legeZusage(t.raum, t.id, P.ich(), P.meineZusage(t, "ja")) end
    if P.sendeTermin then P.sendeTermin(t); if not alt then P.sendeZusage(t, P.ich()) end end
    return t
end
function P.meineZusage(t, a) local ro, j = P.rolleVorschlag(t), GetServerTime(); local alt = t.zusagen[P.ich()]; return P.pruefeZusage({ a = a, r = ro, k = select(2, UnitClass("player")), stufe = UnitLevel("player"), z = math.max(j, alt and alt.z + 1 or 0), seit = j, q = K.quest and t.quests and #t.quests > 0 and K.quest.packe(t.quests) or nil }) end
function P.frischeQuests()   -- mein Stand zu den Quests meiner Termine hat sich geaendert: neu mitteilen, Platz bleibt
    for _, t in ipairs(P.liste()) do local z = t.zusagen[P.ich()]
        if z and z.a ~= "nein" and t.quests and #t.quests > 0 and K.quest.packe(t.quests) ~= z.q then local n = P.meineZusage(t, z.a); n.r, n.seit = z.r, z.seit; if P.legeZusage(t.raum, t.id, P.ich(), n) then P.sendeZusage(P.roh(t.raum, t.id), P.ich()) end end
    end
end
function P.antworte(t, a)
    t = P.hole(t.raum, t.id); if not t then return false end
    if P.legeZusage(t.raum, t.id, P.ich(), P.meineZusage(t, a)) then if P.sendeZusage then P.sendeZusage(t, P.ich()) end return true end
    return false
end
function P.sageAb(t)
    t = P.hole(t.raum, t.id); if not t or not P.darfAendern(t) then return false end
    local w = P.pruefe({ raum = t.raum, id = t.id, von = t.von, v = t.v + 1, zeit = GetServerTime(), weg = true, beginn = t.beginn }); if not w then return false end
    w.durch = P.ich(); if not P.lege(w) then return false end
    if P.sendeTermin then P.sendeTermin(w) end return true
end
