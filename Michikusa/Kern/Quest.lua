-- Michikusa: Wer braucht was fuer eine Quest? Alles wird JE PERSON UND QUEST berechnet, nie fuer die Gruppe.
-- Reihenfolge der Pruefung (der wichtigste Grund zuerst, hoechstens einer je Person):
--   hat, abgabe, erledigt, seite, volk, klasse, stufe, andere, vor, hatsache, gegenstand, holen, voll, kann
-- Kein Teilen, kein Annehmen, kein Wegwerfen von selbst.
local K = MichikusaKern
local P = K.planer
local Q = {}
K.quest = Q
local rein, ganz = P.rein, P.ganz
local PRE = "MICHIQUEST"
local function ruf(f, ...) if type(f) ~= "function" then return end local ok, a, b, c = pcall(f, ...); if ok then return rein(a), rein(b), rein(c) end end

-- Daten -----------------------------------------------------------------------------------------------------------------------
local D = K.QUESTDATEN; local ORTE, merk, sachen
for _, b in ipairs({ "quests", "sachen" }) do if D and D[b]:sub(1, 1) ~= "\n" then D[b] = "\n" .. D[b] end end   -- Lua verschluckt den ersten Zeilenumbruch, sonst faende man die erste Zeile nie
local function trenne(t) local r = {}; for x in (t .. "|"):gmatch("([^|]*)|") do r[#r + 1] = x end return r end
local function zahlen(t) local r = {}; for x in (t or ""):gmatch("%-?%d+") do r[#r + 1] = tonumber(x) end return r end
local function ort(n)
    if not ORTE then ORTE = {}; for z in D.orte:gmatch("[^\n]+") do ORTE[#ORTE + 1] = z end end
    local z = ORTE[n]; if type(z) == "string" then local a, k, x, y, art, nr = z:match("^(.-)~(%d+)~([%d.]+)~([%d.]+)~(%a)(%d+)$"); z = { name = a, k = tonumber(k), x = tonumber(x) / 100, y = tonumber(y) / 100, art = art, nr = tonumber(nr) }; ORTE[n] = z end
    return z
end
local function zeile(block, id) local a = D[block]:find("\n" .. id .. "|", 1, true); if a then return D[block]:sub(a + 1, D[block]:find("\n", a + 1, true) - 1) end end
merk, sachen = {}, {}
function Q.sache(id)   -- Gegenstand: Name in deiner Sprache, sonst aus den Daten; dazu Fundorte
    id = tonumber(id); if not id then return end
    local s = sachen[id]
    if not s then local z = zeile("sachen", id); if not z then return end z = trenne(z); s = { id = id, roh = z[2], orte = {} }; for _, n in ipairs(zahlen(z[3])) do s.orte[#s.orte + 1] = ort(n) end; sachen[id] = s end
    local n = ruf(C_Item and C_Item.GetItemNameByID, id) or ruf(C_Item and C_Item.GetItemInfo or GetItemInfo, id); s.name = type(n) == "string" and n ~= "" and n or s.roh
    return s
end
local kurz
function Q.daten(id)
    id = tonumber(id); if not id or not D then return end
    if merk[id] ~= nil then return merk[id] or nil end if kurz and kurz[id] ~= nil then return kurz[id] or nil end
     local ab = kurz or merk; local z = zeile("quests", id); if not z then ab[id] = false return end
    z = trenne(z)
    local q = { id = id, name = z[2], ab = tonumber(z[3]) or 0, stufe = tonumber(z[4]) or 0, seite = z[5], volk = tonumber(z[6]), klasse = tonumber(z[7]), eine = zahlen(z[8]), alle = zahlen(z[9]), zu = zahlen(z[10]), nach = tonumber(z[11]),
        teilbar = z[12] == "1" and true or z[12] == "0" and false or nil, start = {}, brief = zahlen(z[14])[1], gibt = tonumber(z[15]), braucht = zahlen(z[16]), karte = tonumber(z[17]), extra = z[18] == "1", teil = tonumber(z[19]), fuehrt = tonumber(z[20]) }
    for _, n in ipairs(zahlen(z[13])) do q.start[#q.start + 1] = ort(n) end
    ab[id] = q; return q
end
Q.ortNr = ort
function Q.kurzMerken(an) kurz = an and {} or nil end   -- fuer lange Listen: auch die Vorquests nur kurz behalten, danach wird bei Bedarf neu aufgeschluesselt
function Q.name(id) local n = ruf(C_QuestLog and C_QuestLog.GetTitleForQuestID, id); if type(n) == "string" and n ~= "" then return n end local q = Q.daten(id); return q and q.name or "Quest " .. tostring(id) end
function Q.nachName(name)   -- alle Nummern mit diesem Titel
    local r, a = {}, 1; if type(name) ~= "string" or name == "" or not D then return r end
    while #r < 20 do local s = D.quests:find("|" .. name .. "|", a, true); if not s then break end
        local anf = s; while anf > 1 and D.quests:byte(anf - 1) ~= 10 do anf = anf - 1 end
        local id = D.quests:sub(anf, s - 1):match("^%d+$"); if id then r[#r + 1] = tonumber(id) end a = s + 1 end
    return r
end
function Q.gebiet(k) local i = k and k > 0 and C_Map and ruf(C_Map.GetMapInfo, k); return type(i) == "table" and rein(i.name) or nil end
function Q.wo(o) if not o then return "Fundort nicht bekannt" end local g = Q.gebiet(o.k); return o.name .. (g and " (" .. g .. ")" or "") end

-- Personen ----------------------------------------------------------------------------------------------------------------------
local BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local VOLK = { Human = 1, Orc = 2, Dwarf = 4, NightElf = 8, Scourge = 16, Tauren = 32, Gnome = 64, Troll = 128 }
local function bit(m, b) return b and math.floor(m / b) % 2 == 1 end
local function imLog(id) return ruf(C_QuestLog.GetLogIndexForQuestID, id) ~= nil end
local function dabei(id)   -- Tasche und Bank, soweit das Spiel es weiss
    return (tonumber((ruf(C_Item and C_Item.GetItemCount or GetItemCount, id, true))) or 0) > 0
end
function Q.voll() local _, n = ruf(C_QuestLog.GetNumQuestLogEntries); local m = ruf(C_QuestLog.GetMaxNumQuestsCanAccept) or 40; return type(n) == "number" and n >= m end
function Q.ich()
    return { ich = true, sicher = true, name = P.ich(), guid = ruf(UnitGUID, "player"), stufe = ruf(UnitLevel, "player") or 1, klasse = select(2, UnitClass("player")), volk = select(2, UnitRace("player")), seite = P.seite(),
        log = function(id) if imLog(id) then return ruf(C_QuestLog.IsComplete, id) and 2 or 1 end end, fertig = function(id) return ruf(C_QuestLog.IsQuestFlaggedCompleted, id) == true end, sache = dabei, voll = Q.voll }
end
Q.geht, Q.antwort, Q.meldung = {}, {}, {}   -- je guid und Quest: was der Mitspieler (mit Addon) oder das Spiel gesagt hat
local function qf() return K.an("QuestFenster") and K.teil("QuestFenster").ns and QuestFenster or nil end
function Q.leute()   -- Mitspieler der Gruppe, im Schlachtzug alle
    local r, vor, n = {}, IsInRaid() and "raid" or "party", IsInGroup() and (GetNumGroupMembers and GetNumGroupMembers() or 5) or 0
    for i = 1, n do
        local u = vor .. i
        if ruf(UnitExists, u) and not ruf(UnitIsUnit, u, "player") then
            local g = ruf(UnitGUID, u); local m = { unit = u, guid = g, name = P.voll(u) or "?", stufe = ruf(UnitLevel, u), klasse = select(2, ruf(UnitClass, u)), volk = select(2, ruf(UnitRace, u)), seite = ruf(UnitFactionGroup, u) == "Horde" and "H" or "A" }
            local F = qf(); local function stand(id) return F and F.StandVon and K.sicher(F.StandVon, { guid = g, name = (m.name:match("^%S+")), voll = (m.name:match("^%S+")), unit = u }, id) end
            m.log = function(id) local p = stand(id); if p and (p.status == 1 or p.status == 2) then return p.status end local hat = ruf(C_QuestLog.IsUnitOnQuest, u, id); if hat == true then return 1 elseif hat == false then return false end end
            m.fertig = function(id) local p = stand(id); if p and p.status == 3 then return true end return nil end   -- "nicht erledigt" weiss man bei Fremden nie sicher
            m.sache = function() return nil end; m.voll = function() return nil end; r[#r + 1] = m
        end
    end
    return r
end

-- Questreihe ------------------------------------------------------------------------------------------------------------------------
local function passtSeite(p, q) return q.seite == "N" or q.seite == p.seite end
local function passtVolk(p, q) return not q.volk or not VOLK[p.volk] or bit(q.volk, VOLK[p.volk]) end   -- unbekanntes Volk: keine Behauptung
local function passtKlasse(p, q) return not q.klasse or not BIT[p.klasse] or bit(q.klasse, BIT[p.klasse]) end
local function passt(p, q) return passtSeite(p, q) and passtVolk(p, q) and passtKlasse(p, q) end
function Q.davor(p, q)   -- die direkten Vorquests, die fuer diese Person zaehlen; bei "eine von mehreren" die sinnvollste
    if #q.alle > 0 then local r = {}; for _, v in ipairs(q.alle) do v = math.abs(v); local d = Q.daten(v); if not d or passt(p, d) then r[#r + 1] = v end end return r end
    local w = {}
    for _, v in ipairs(q.eine) do v = math.abs(v); if p.fertig(v) == true then return { v } end local d = Q.daten(v); if not d or passt(p, d) then w[#w + 1] = v end end
    for _, v in ipairs(w) do if p.log(v) then return { v } end end
    return { w[1] }
end
function Q.reihe(p, id)   -- vom ersten Teil bis zu dieser Quest und weiter bis zum Ende; Stelle dieser Quest
    local r, da = {}, {}
    local function vor(n, tief) if da[n] or tief > 30 then return end da[n] = true; local q = Q.daten(n); if q then for _, v in ipairs(Q.davor(p, q)) do vor(v, tief + 1) end end r[#r + 1] = n end
    vor(id, 0); local stelle = #r
    local n = Q.daten(id); n = n and n.nach
    while n and not da[n] and #r < 40 do local q = Q.daten(n); if not q or not passt(p, q) then break end local folgt; for _, v in ipairs(Q.davor(p, q)) do if da[v] then folgt = true end end if not folgt then break end da[n] = true; r[#r + 1] = n; n = q.nach end
    return r, stelle
end

-- Zustand --------------------------------------------------------------------------------------------------------------------------------
-- s = Kennung, sicher = wissen wir das genau?   vor: quest, teil, von   gegenstand/hatsache: sache   holen: ort
function Q.rechne(p, id)
    local q = Q.daten(id); local l = p.log(id)
    if l == 2 then return { s = "abgabe", sicher = true } elseif l then return { s = "hat", sicher = true } end
    if p.fertig(id) == true then return { s = "erledigt", sicher = true } end
    if not q then return { s = "unbekannt" } end
    if not passtSeite(p, q) then return { s = "seite", sicher = true } end
    if not passtVolk(p, q) then return { s = "volk", sicher = true } end
    if not passtKlasse(p, q) then return { s = "klasse", sicher = true } end
    if p.stufe and p.stufe > 0 and p.stufe < q.ab then return { s = "stufe", ab = q.ab, sicher = true } end
    if p.sicher then for _, v in ipairs(q.zu) do if p.fertig(v) == true or p.log(v) then return { s = "andere", quest = v, sicher = true } end end end
    local offen = {}
    for _, v in ipairs(Q.davor(p, q)) do if p.fertig(v) ~= true then offen[#offen + 1] = v end end
    if #offen > 0 then
        local r, bis = Q.reihe(p, id)
        for i = 1, bis - 1 do   -- der NAECHSTE offene Teil der Reihe
            local v = r[i]
            if p.fertig(v) ~= true then
                local vq, bereit = Q.daten(v), true; if vq then for _, w in ipairs(Q.davor(p, vq)) do if p.fertig(w) ~= true then bereit = false end end end
                if bereit or i == bis - 1 or not p.sicher then if not p.sicher then v = offen[#offen]; for n = 1, #r do if r[n] == v then i = n end end end return { s = "vor", quest = v, teil = i, von = #r, laeuft = p.log(v) and true or nil, sicher = p.sicher } end
            end
        end
    end
    if q.teil and p.sicher and not p.log(q.teil) and p.fertig(q.teil) ~= true then return { s = "vor", quest = q.teil, sicher = true } end
    local ding = q.brief or q.gibt; local geht = Q.teilbar(id)
    if ding and not (geht and not q.brief) then
        if q.brief and p.sache(ding) then return { s = "hatsache", sache = ding, sicher = true } end
        return { s = "gegenstand", sache = ding, sicher = p.sicher }
    end
    if geht == false then return { s = "holen", sicher = p.sicher } end
    if p.voll() then return { s = "voll", sicher = true } end
    return { s = "kann", sicher = p.sicher }
end
function Q.teilbar(id)   -- wer die Quest selbst hat, dem sagt es das Spiel genau; sonst die Daten
    if imLog(id) and C_QuestLog.IsPushableQuest then return ruf(C_QuestLog.IsPushableQuest, id) == true end
    if Q.geht[id] ~= nil then return Q.geht[id] end   -- jemand in der Gruppe hat sie und hat es uns gesagt
    local q = Q.daten(id); if q and q.brief and #q.start == 0 then return false end return q and q.teilbar
end
local WERT = { hat = 1, abgabe = 1, erledigt = 1, seite = 1, volk = 1, klasse = 1, stufe = 1, andere = 1, vor = 1, hatsache = 1, gegenstand = 1, holen = 1, voll = 1, kann = 1, unbekannt = 1 }
function Q.zustand(p, id)
    if type(p.fern) == "function" then return p.fern(id) end   -- Person aus einem Termin, nicht in der Gruppe
    if p.ich then return Q.rechne(p, id) end
    local a = Q.antwort[p.guid or "?"]; a = a and a[id]; local z = Q.rechne(p, id)
    if z.s == "hat" or z.s == "abgabe" or z.s == "erledigt" then return z end
    if a and GetTime() - a.t < 600 then a.addon = true return a end   -- sein eigenes Addon weiss es am besten
    local m = Q.meldung[p.guid or "?"]; m = m and m[id]   -- was das Spiel beim Teilen gesagt hat
    if m and GetTime() - m.t < 1800 then
        if m.s == "vor" then local q = Q.daten(id); local v = q and Q.davor(p, q)[1]; return { s = "vor", quest = v, teil = z.quest == v and z.teil or nil, von = z.quest == v and z.von or nil, sicher = true } end
        return { s = m.s, ab = m.s == "stufe" and (Q.daten(id) or {}).ab or nil, sicher = true }
    end
    return z
end
local FEHLT = { vor = true, stufe = true, gegenstand = true, hatsache = true, holen = true, voll = true, klasse = true, volk = true, seite = true, andere = true }
function Q.fehlt(z) return FEHLT[z.s] == true end   -- hier ist etwas zu tun oder es geht nicht

-- Saetze ------------------------------------------------------------------------------------------------------------------------------------
local function vorname(p) return p.ich and "Du" or (p.name:match("^%S+") or p.name) end
Q.vorname = vorname
local function anf(t) return "„" .. t .. "“" end
function Q.satz(p, id, z)   -- genau ein Satz fuer genau diese Person
    z = z or Q.zustand(p, id); local q, du, n = Q.daten(id), p.ich, vorname(p); local s = z.s
    local wohl = not z.sicher and not du
    if s == "kann" then return du and "Du kannst sie annehmen." or wohl and n .. " hat die Quest nicht. Teilen müsste gehen." or n .. " kann sie annehmen." end
    if s == "hat" then return n .. (du and " hast" or " hat") .. " die Quest." elseif s == "abgabe" then return n .. (du and " kannst" or " kann") .. " sie abgeben." elseif s == "erledigt" then return n .. (du and " hast" or " hat") .. " sie schon erledigt." end
    if s == "seite" then return n .. (du and " gehörst" or " gehört") .. " zur anderen Seite. Diese Quest gibt es nur für " .. (q.seite == "A" and "die Allianz." or "die Horde.") end
    if s == "volk" then return "Diese Quest gibt es nicht für " .. (du and "dein Volk." or "das Volk von " .. n .. ".") end
    if s == "klasse" then return "Diese Quest gibt es nicht für " .. (du and "deine Klasse." or "die Klasse von " .. n .. ".") end
    if s == "stufe" then return (du and "Dafür brauchst du Stufe %d, du bist %d." or n .. " braucht Stufe %d und ist %d."):format(z.ab or q and q.ab or 0, p.stufe or 0) end
    if s == "andere" then return n .. (du and " hast" or " hat") .. " schon " .. anf(Q.name(z.quest)) .. " gemacht. Beides zusammen geht nicht." end
    if s == "voll" then return (du and "Dein Questlog ist voll." or "Das Questlog von " .. n .. " ist voll.") end
    if s == "vor" then
        if not z.quest then return n .. (du and " fehlt" or " fehlt") .. " noch eine Quest davor." end
        local v = Q.daten(z.quest); local teil = z.teil and z.von and z.von > 1 and ("Teil %d von %d: "):format(z.teil, z.von) or ""; local wem = du and "Dir" or n
        if z.laeuft then return wem .. " fehlt vorher noch " .. teil .. anf(Q.name(z.quest)) .. ". " .. (du and "Die hast du" or "Die hat " .. n) .. " schon im Questlog." end
        local wo = Q.beginnt(z.quest)
        if wohl then return n .. " hat die Quest nicht. Wahrscheinlich fehlt eine davor: " .. teil .. anf(Q.name(z.quest)) .. "." end
        return wem .. " fehlt vorher noch " .. teil .. anf(Q.name(z.quest)) .. "." .. (wo and " " .. wo or "") .. (v and p.stufe and p.stufe < v.ab and " Ab Stufe " .. v.ab .. "." or "")
    end
    if s == "hatsache" then local d = Q.sache(z.sache); return n .. (du and " hast " or " hat ") .. anf(d and d.name or "den Gegenstand") .. " schon in der Tasche oder Bank. " .. (du and "Rechtsklick darauf startet die Quest." or "Ein Rechtsklick darauf startet die Quest.") end
    if s == "gegenstand" then
        local d = Q.sache(z.sache); local o = Q.fundort(id); local name = anf(d and d.name or "einen Gegenstand")
        if not (q and q.brief) then   -- den Gegenstand gibt es erst zusammen mit der Quest: kein eigener Schritt davor
            local wo = o and " bei " .. Q.wo(o) .. "." or ". Fundort nicht bekannt."
            return wohl and n .. " hat die Quest nicht. Die gibt es zusammen mit " .. name .. wo or n .. (du and " holst" or " holt") .. " die Quest zusammen mit " .. name .. wo
        end
        if wohl then return n .. " hat die Quest nicht. Wahrscheinlich fehlt " .. name .. ". " .. (o and "Zu holen bei " .. Q.wo(o) .. "." or "Fundort nicht bekannt.") end
        return n .. (du and " brauchst" or " braucht") .. " noch " .. name .. ". " .. (o and (o.beute and "Zu finden bei " or "Zu holen bei ") .. Q.wo(o) .. "." or "Fundort nicht bekannt.")
    end
    if s == "holen" then local o = Q.fundort(id); return n .. (du and " musst" or " muss") .. " sie selbst holen, teilen geht nicht. " .. (o and "Sie beginnt bei " .. Q.wo(o) .. "." or "Fundort nicht bekannt.") end
    return "Über diese Quest ist nichts bekannt."
end
function Q.beginnt(id) local q = Q.daten(id); if not q then return end local o = Q.fundort(id); if not o then return "Fundort nicht bekannt." end if o.beute then return "Sie beginnt mit dem Fund " .. anf(o.beute) .. " bei " .. Q.wo(o) .. "." end return "Sie beginnt bei " .. Q.wo(o) .. "." end
function Q.fundort(id)   -- wohin gehen, um diese Quest zu bekommen
    local q = Q.daten(id); if not q then return end
    if q.start[1] then return q.start[1] end
    if q.brief then local d = Q.sache(q.brief); local o = d and d.orte[1]; if o then return setmetatable({ beute = d.name }, { __index = o }) end end
end
function Q.zielFuer(p, id, z)   -- der Ort, der DIESER Person weiterhilft
    z = z or Q.zustand(p, id); if z.s == "vor" and z.quest and not z.laeuft then return Q.fundort(z.quest), z.quest elseif z.s == "gegenstand" or z.s == "holen" or z.s == "kann" then return Q.fundort(id), id end
end
function Q.bericht(leute, id)   -- Saetze nur fuer die, denen etwas fehlt; der Nachsatz nennt, wer versorgt ist
    local r, haben, ding = {}, {}, false
    for _, p in ipairs(leute) do
        local z = Q.zustand(p, id)
        if Q.fehlt(z) then r[#r + 1] = { p = p, z = z, t = Q.satz(p, id, z) }; ding = ding or z.s == "gegenstand"
        elseif z.s == "hat" or z.s == "abgabe" or z.s == "erledigt" then haben[#haben + 1] = p end
    end
    if ding and #haben > 0 then
        table.sort(haben, function(a, b) if (a.ich or false) ~= (b.ich or false) then return a.ich == true end return a.name < b.name end)
        local n = {}; for i, p in ipairs(haben) do n[i] = i == 1 and vorname(p) or p.ich and "du" or vorname(p) end
        local wer = #n == 1 and n[1] or table.concat(n, ", ", 1, #n - 1) .. " und " .. n[#n]
        r.nachsatz = wer .. (haben[1].ich and (#n == 1 and " hast" or " habt") or #n == 1 and " hat" or " haben") .. " das schon."
    end
    return r
end

-- Abgleich in der Gruppe: Jeder rechnet fuer sich selbst und antwortet nur mit dem Ergebnis ----------------------------------------------------
local letzte = {}
local function kanal() if not IsInGroup() then return end return (LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)) and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY" end
local zahl, ab = 0, 0
local function sende(t) local k = kanal(); if not k or C_ChatInfo.InChatMessagingLockdown and ruf(C_ChatInfo.InChatMessagingLockdown) == true then return end local j = GetTime(); if j - ab > 10 then ab, zahl = j, 0 end if zahl >= 9 then return end zahl = zahl + 1; pcall(C_ChatInfo.SendAddonMessage, PRE, t, k) return true end
Q.sende = sende
local function meine(id) local z = Q.rechne(Q.ich(), id); return ("%s:%d:%s:%s:%s:%s"):format(z.s, id, z.quest or z.sache or z.ab or "", z.teil or "", z.von or "", z.laeuft and 1 or "") end
function Q.frage(ids)   -- bis zu 12 Quests auf einmal
    local l = {}; for _, id in ipairs(ids) do if #l < 12 then l[#l + 1] = (imLog(id) and (Q.teilbar(id) and "+" or "-") or "") .. id end end
    local t = table.concat(l, ","); if t == "" or letzte[t] and GetTime() - letzte[t] < 8 then return end letzte[t] = GetTime(); sende("F~" .. t)
end
function Q.antworte(t) local r = {}; for id in t:gmatch("%d+") do if #r < 12 then r[#r + 1] = meine(tonumber(id)) end end local s = ""; for _, x in ipairs(r) do if #s + #x > 230 then sende("S~" .. s); s = "" end s = s .. (s ~= "" and ";" or "") .. x end if s ~= "" then sende("S~" .. s) end end
local function guidVon(name) for _, p in ipairs(Q.leute()) do if p.name == name or p.name:match("^%S+") == name then return p.guid, p end end end
local geantwortet = {}
function Q.empfang(text, von)
    text, von = rein(text), P.netz.name(rein(von)); if type(text) ~= "string" or not von or von == P.ich() or #text > 255 then return end
    local guid, wer = guidVon(von); if not guid then return end
    local art, rest = text:match("^(%u)~(.*)$")
    if art == "F" then if not rest:match("^[%d,+-]+$") or Q.aus() then return end if geantwortet[von] and GetTime() - geantwortet[von] < 1.5 then return end geantwortet[von] = GetTime(); for z, id in rest:gmatch("([+-])(%d+)") do Q.geht[tonumber(id)] = z == "+" end C_Timer.After(0.2 + math.random() * 0.8, function() Q.antworte(rest) end)
    elseif art == "S" then
        Q.antwort[guid] = Q.antwort[guid] or {}
        for s, id, a, teil, vonN, l in rest:gmatch("(%a+):(%d+):(%d*):(%d*):(%d*):(%d*)") do
            id = ganz(id, 1, 9999999); if WERT[s] and id then local z = { s = s, sicher = true, t = GetTime(), teil = ganz(teil, 1, 99), von = ganz(vonN, 1, 99), laeuft = l == "1" or nil }; a = ganz(a, 1, 9999999)
                if s == "vor" or s == "andere" then z.quest = a elseif s == "stufe" then z.ab = a else z.sache = a end
                if (s == "gegenstand" or s == "hatsache" or s == "andere") and not a then z.s = "unbekannt" end
                Q.antwort[guid][id] = z end
        end
        if Q.zeichne then Q.zeichne() end
    elseif art == "B" then if K.berufe then K.berufe.empfang(wer, rest) end   -- Berufe, siehe Berufe.lua
    elseif art == "P" then   -- "ich teile gerade Quest X mit euch"
        local id = ganz(rest, 1, 9999999); if id then Q.geht[id] = true; Q.teiltGerade = { id = id, t = GetTime() }; C_Timer.After(1.5, function() Q.eingehend(vorname(wer), id) end) end
    elseif art == "Z" then   -- jemand schickt ein Ziel; gesetzt wird es erst mit deinem Klick
        local id, an = rest:match("^(%d+)~(.+)$"); if id and P.sauberName(an) == P.ich() then Q.zielAngebot(vorname(wer), tonumber(id)) end
    end
end
Q.sendeText = sende
function Q.schickeZiel(p, quest) return sende("Z~" .. quest .. "~" .. p.name) end
function Q.aus() return MichikusaDB and MichikusaDB.ohneQuestHilfe == true end

-- Meldungen des Spiels ----------------------------------------------------------------------------------------------------------------------------
-- Forever kennt fuer fast jeden Grund zwei Saetze: einen fuer den, der teilt (..._S), einen fuer den, der sie bekommen sollte (..._TO_RECIPIENT_S)
local GRUND = { PREREQUISITE = "vor", LOW_LEVEL = "stufe", CLASS = "klasse", RACE = "volk", WRONG_FACTION = "seite", LOG_FULL = "voll", ONQUEST = "hat", ALREADY_DONE = "erledigt", INVALID = "unklar", DEAD = "tot", HIGH_LEVEL = "zuhoch", LOW_FACTION = "ruf" }
local MUSTER
local function muster(t) return "^" .. t:gsub("%%%d*%$?s", "\1"):gsub("([%(%)%.%-%+%[%]%?%*%^%$%%])", "%%%1"):gsub("\1", "(.-)") .. "$" end
local function rein2(t) return (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", ""):gsub("[%[%]]", "")) end
function Q.lies(text)   -- Grund, Name, Titel oder nichts
    if type(text) ~= "string" or #text > 400 then return end
    if not MUSTER then MUSTER = {}; for k, s in pairs(GRUND) do for _, e in ipairs({ "_TO_RECIPIENT_S", "_S" }) do local g = _G["ERR_QUEST_PUSH_" .. k .. e]; if type(g) == "string" then MUSTER[#MUSTER + 1] = { muster(g), s, e == "_TO_RECIPIENT_S" } end end end
        table.sort(MUSTER, function(a, b) return #a[1] > #b[1] end) end
    text = rein2(text)
    for _, m in ipairs(MUSTER) do local a, b = text:match(m[1]); if a then return m[2], a, m[3] and b or nil, m[3] end end
end
local geteilt = {}   -- was ICH zuletzt geteilt habe
function Q.gemeldet(text, nochmal)
    local s, name, titel, anMich = Q.lies(text); if not s then return end
    if anMich and titel and not nochmal then C_Timer.After(1, function() K.sicher(Q.gemeldet, text, true) end) return true end   -- kurz warten: hat der andere unser Addon, kommt gleich die genaue Nummer
    if anMich then
        local g = Q.teiltGerade; if g and GetTime() - g.t < 10 and Q.name(g.id) == titel then Q.eingehend(vorname({ name = name }), g.id, s, titel) return true end
        local l = Q.nachName(titel); local p, best = Q.ich(), nil
        for _, id in ipairs(l) do local z = Q.rechne(p, id); if z.s == s or not best then best = id; if z.s == s then break end end end   -- mehrere mit gleichem Titel: die, bei der der Grund stimmt
        Q.eingehend(vorname({ name = name }), best, s, titel) return true
    end
    if not geteilt.id or GetTime() - geteilt.t > 30 then return end
    if K.diagnose then K.diagnose.teile2(nil, text) end
    local guid = guidVon((name:gsub("%-.*$", ""))); if guid and s ~= "unklar" and s ~= "tot" then Q.meldung[guid] = Q.meldung[guid] or {}; Q.meldung[guid][geteilt.id] = { s = s, t = GetTime() } end
    return true
end
function Q.habeGeteilt(id)
    if not id or id == 0 then return end geteilt.id, geteilt.t = id, GetTime(); if K.diagnose then K.diagnose.teile2(id) end
    if Q.aus() or not IsInGroup() then return end sende("P~" .. id); Q.frage({ id })
    if not geteilt.sammelt then geteilt.sammelt = { id }; geteilt.seit = GetTime(); local function schau() if GetTime() - geteilt.t < 4 and GetTime() - geteilt.seit < 60 then C_Timer.After(2, schau) return end local l = geteilt.sammelt; geteilt.sammelt = nil; Q.nachTeilen(l) end C_Timer.After(4, schau)
    else geteilt.sammelt[#geteilt.sammelt + 1] = id end
end
function Q.nachTeilen(ids)   -- Rueckmeldung: eine Zeile, Einzelheiten nur, wenn jemandem etwas fehlt
    local gut, r = 0, {}
    for _, id in ipairs(ids) do local b = Q.bericht(Q.leute(), id); if #b == 0 then gut = gut + 1 else r[#r + 1] = { id, b } end end
    Q.stand = { gut = gut, schlecht = #r }
    if #r > 0 then
        K.sag(("%s, %s"):format(gut == 1 and "1 Quest geteilt" or gut .. " Quests geteilt", #r == 1 and "bei 1 klappt es nicht für alle:" or "bei " .. #r .. " klappt es nicht für alle:"))
        for i, x in ipairs(r) do if i <= 4 then for _, e in ipairs(x[2]) do K.sag(anf(Q.name(x[1])) .. ": " .. e.t) end end end
    end
    if Q.zeichne then Q.zeichne() end
end

-- Jemand wollte mit UNS teilen ---------------------------------------------------------------------------------------------------------------------------
local gezeigt = {}
function Q.eingehend(wer, id, grund, titel)
    if Q.aus() then return end
    local p = Q.ich(); local z = id and Q.rechne(p, id); local k = tostring(id or titel)
    if grund == "hat" or grund == "erledigt" or grund == "tot" then return end   -- hier hilft kein Hinweis
    if not grund and (not z or not Q.fehlt(z)) then return end   -- ohne Meldung des Spiels nur, wenn wir sicher einen Grund kennen
    if gezeigt[k] and GetTime() - gezeigt[k] < 60 then return end gezeigt[k] = GetTime()
    local satz
    if z and Q.fehlt(z) and (not grund or z.s == grund or grund == "unklar") then satz = Q.satz(p, id, z)
    elseif grund == "vor" then local v = id and Q.davor(p, Q.daten(id))[1]; satz = v and "Dir fehlt vorher noch „" .. Q.name(v) .. "“. " .. (Q.beginnt(v) or "") or "Dir fehlt vorher noch eine andere Quest."; z = v and { s = "vor", quest = v, sicher = true } or z
    elseif grund == "stufe" then satz = id and ("Dafür brauchst du Stufe %d, du bist %d."):format(Q.daten(id).ab, p.stufe) or "Deine Stufe reicht dafür noch nicht."; z = id and { s = "stufe", ab = Q.daten(id).ab, sicher = true } or z
    elseif grund == "zuhoch" then satz = "Deine Stufe ist dafür schon zu hoch." elseif grund == "ruf" then satz = "Dein Ruf reicht dafür noch nicht." elseif grund == "voll" then satz = "Dein Questlog ist voll."
    elseif grund == "klasse" then satz = "Diese Quest gibt es nicht für deine Klasse." elseif grund == "volk" then satz = "Diese Quest gibt es nicht für dein Volk." elseif grund == "seite" then satz = "Diese Quest gibt es nur für die andere Seite."
    else satz = "Du erfüllst noch nicht alles, was diese Quest verlangt." end
    local o, zielQuest; if id and z and z.s ~= "stufe" then o, zielQuest = Q.zielFuer(p, id, z) end
    Q.karteZeigen({ titel = wer .. " wollte „" .. (id and Q.name(id) or titel or "eine Quest") .. "“ mit dir teilen.", satz = satz, id = id, ort = o, quest = zielQuest, stufe = z and z.s == "stufe" and z.ab or nil })
end
function Q.zielAngebot(wer, id)
    if Q.aus() then return end local o = Q.fundort(id); if not o then return end
    Q.karteZeigen({ titel = wer .. " schickt dir ein Ziel.", satz = "„" .. Q.name(id) .. "“. " .. (Q.beginnt(id) or ""), id = id, ort = o, quest = id })
end
function Q.fuehre(o, id)   -- aus dem Klick: gelber Weg des Quest-Fensters
    local F = qf(); if not F or not F.SetzeZiel or not o or not o.k or o.k == 0 then K.sag(o and ("Du findest es bei " .. Q.wo(o) .. ". Einen Weg kann ich dorthin nicht zeigen.") or "Fundort nicht bekannt.") return false end
    F.SetzeZiel({ k = o.k, x = o.x, y = o.y, name = o.name, titel = Q.name(id), zusatz = "" }); return true
end

function Q.fuehreOrt(o, titel)   -- dasselbe fuer Haendler, Gegner und Truhen
    local F = qf(); if not F or not F.SetzeZiel or not o or not o.k or o.k == 0 then K.sag(o and ("Du findest es bei " .. o.name .. (o.dungeon and " (" .. o.dungeon .. ")" or "") .. ". Einen Weg kann ich dorthin nicht zeigen.") or "Fundort nicht bekannt.") return false end
    F.SetzeZiel({ k = o.k, x = o.x, y = o.y, name = o.name, titel = titel or "", zusatz = "" }); return true
end

-- Merken bis zur Stufe --------------------------------------------------------------------------------------------------------------------------------------
function Q.merke(id, ab) local d = P.cdb(); d.questMerker = d.questMerker or {}; d.questMerker[id] = ab end
function Q.stufeErreicht(st)
    local m = P.cdb().questMerker; if not m then return end
    for id, ab2 in pairs(m) do if st >= ab2 then m[id] = nil; if not imLog(id) and ruf(C_QuestLog.IsQuestFlaggedCompleted, id) ~= true then Q.karteZeigen({ titel = "Du bist jetzt Stufe " .. st .. ".", satz = "Du wolltest an „" .. Q.name(id) .. "“ erinnert werden. " .. (Q.beginnt(id) or ""), id = id, ort = Q.fundort(id), quest = id }) end end end
end

-- Gegenstaende, die eine Quest starten: nicht aus Versehen verkaufen oder wegwerfen --------------------------------------------------------------------------------
local startet
function Q.startet(sache)   -- Nummer der Quest, die dieser Gegenstand startet
    if not startet then startet = {}; for z in D.quests:gmatch("[^\n]+") do local t = trenne(z); local b = tonumber((t[14] or ""):match("^%d+")); if b then startet[b] = startet[b] or tonumber(t[1]) end end end
    return startet[sache]
end
function Q.nochGebraucht(sache)   -- fuer mich: startet eine Quest, die ich noch machen kann
    local id = Q.startet(sache); if not id then return end
    local z = Q.rechne(Q.ich(), id); if z.s == "hat" or z.s == "abgabe" or z.s == "erledigt" or z.s == "seite" or z.s == "volk" or z.s == "klasse" or z.s == "andere" then return end
    return id
end

local e = CreateFrame("Frame")
for _, n in ipairs({ "PLAYER_LOGIN", "CHAT_MSG_ADDON", "CHAT_MSG_SYSTEM", "UI_INFO_MESSAGE", "UI_ERROR_MESSAGE", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED", "GROUP_ROSTER_UPDATE" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, a, b, c, d)
    if ev == "CHAT_MSG_ADDON" then if rein(a) == PRE and rein(c) ~= "WHISPER" and rein(c) ~= "GUILD" then K.sicher(Q.empfang, b, d) end
    elseif ev == "CHAT_MSG_SYSTEM" then K.sicher(Q.gemeldet, rein(a)) elseif ev == "UI_INFO_MESSAGE" or ev == "UI_ERROR_MESSAGE" then K.sicher(Q.gemeldet, rein(b))
    elseif ev == "PLAYER_LEVEL_UP" then local st = tonumber(rein(a)); C_Timer.After(4, function() K.sicher(Q.stufeErreicht, st or UnitLevel("player")) end)
    elseif ev == "PLAYER_REGEN_ENABLED" then if Q.wartet then C_Timer.After(1, function() local w = Q.wartet; Q.wartet = nil; if w then Q.karteZeigen(w) end end) end
    elseif ev == "GROUP_ROSTER_UPDATE" then if not IsInGroup() then wipe(Q.antwort); wipe(Q.meldung); wipe(Q.geht) end
    elseif ev == "PLAYER_LOGIN" then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, PRE)
        if type(QuestLogPushQuest) == "function" and hooksecurefunc then hooksecurefunc("QuestLogPushQuest", function(i) local id = i and ruf(C_QuestLog.GetQuestIDForLogIndex, i) or ruf(C_QuestLog.GetSelectedQuest); K.sicher(Q.habeGeteilt, id) end) end
    end
end)
