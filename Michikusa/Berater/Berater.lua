if not MichikusaKern.an("Berater") then return end -- Berater: sagt dezent, was fuer die gewaehlte Spielweise am besten passt (Kleidung, Beute, Talente, Tier).
-- Zeigt nur an: legt nichts an, verteilt keine Talente, wuerfelt nicht. GPL-3.0, athleticasyn GAMES.
local _, B = MichikusaKern.modul("Berater")
_G.BeraterDaten = B   -- fuer Tests und andere eigene Addons (nur lesen)

-- Werkzeug -------------------------------------------------------------------------------------------------
function B.ok(v) if v == nil or (issecretvalue and issecretvalue(v)) then return nil end return v end
function B.hol(fn, ...)   -- ruft eine Spielfunktion gefahrlos auf, geheime Werte werden zu nil
    if type(fn) ~= "function" then return end
    local r = { pcall(fn, ...) }
    if not r[1] then return end
    for i = 2, 12 do r[i] = B.ok(r[i]) end
    return unpack(r, 2, 12)
end
local hol = B.hol
local function text(v) v = B.ok(v); return type(v) == "string" and v or nil end
B.text = text
function B.klasse() local _, k = hol(UnitClass, "player"); return k end
function B.stufe() return hol(UnitLevel, "player") or 1 end
function B.imKampf() return hol(InCombatLockdown) and true or false end
function B.db() BeraterDB = BeraterDB or {}; return BeraterDB end                -- Einstellungen, fuer alle Charaktere gleich
function B.cdb() BeraterCharDB = BeraterCharDB or {}; BeraterCharDB.wahl = BeraterCharDB.wahl or {}; return BeraterCharDB end

-- Spielweise: je Charakter und Talentgruppe (primaer, sekundaer) -------------------------------------------
function B.gruppe() return C_SpecializationInfo and hol(C_SpecializationInfo.GetActiveSpecGroup) or 1 end
local vermutet
function B.vermute(raenge)   -- aus den verteilten Talenten, sonst Vorgabe der Klasse
    local k = B.klasse()
    if not B.SPIELWEISEN[k] then return end
    local p = B.punkte(raenge or {}, k)
    local baum, hoch = nil, 0
    for i = 1, 3 do if p[i] > hoch then baum, hoch = i, p[i] end end
    if not baum then return B.VORGABE[k] end
    if k == "DRUID" and baum == 2 then   -- Katze oder Baer: dickes Fell, Natuerliche Reaktion sprechen fuer den Baeren
        for sp, t in pairs(B.TALENTE.DRUID) do if (t[6] == "Dickes Fell" or t[6] == "Natürliche Reaktion") and (raenge[sp] or 0) > 0 then return 3 end end
        return 2
    end
    for i, s in ipairs(B.SPIELWEISEN[k]) do if s[3] == baum then return i end end
end
function B.wahl(gruppe)   -- Nummer der Spielweise, zweiter Wert: vom Spieler bestaetigt
    local w = B.cdb().wahl[gruppe or B.gruppe()]
    local k = B.klasse()
    if w and B.SPIELWEISEN[k] and B.SPIELWEISEN[k][w] then return w, true end
    if not vermutet then vermutet = B.vermute(B.raenge()) end
    return vermutet, false
end
-- Zweite, eigene Einstellung: allein oder in der Gruppe. Je Charakter und Talentgruppe, die Aufgabe bleibt dabei stehen.
-- Vorauswahl nach der Aufgabe (Heilung und Tank: Gruppe, sonst allein). Sie wechselt nie von selbst, auch nicht beim Beitritt zu einer Gruppe.
function B.unterwegs(gruppe, nr)   -- true = allein; zweiter Wert: vom Spieler gewaehlt
    local d = B.cdb(); d.unterwegs = d.unterwegs or {}
    local u = d.unterwegs[gruppe or B.gruppe()]
    if u then return u == "allein", true end
    local l = B.SPIELWEISEN[B.klasse()]
    local s = l and l[nr or B.wahl(gruppe)]
    return not s or s.hinweis ~= nil or s[2] ~= "Heilung" and s[2] ~= "Tank", false   -- hinweis: das Tier tankt, das ist fuer allein gedacht
end
function B.setzeUnterwegs(allein, gruppe)
    local d = B.cdb(); d.unterwegs = d.unterwegs or {}
    d.unterwegs[gruppe or B.gruppe()] = allein and "allein" or "gruppe"; B.vergiss()
    if B.neuZeichnen then B.neuZeichnen() end
end
function B.kurz(nr, allein)   -- "Tier als Tank, in der Gruppe" oder "Heilung (Disziplin), allein", ohne etwas doppelt zu sagen
    local s = B.SPIELWEISEN[B.klasse()][nr]
    local n = (#B.aufgaben() == 1 or s[2] == "Mischung" or s[1]:find(s[2], 1, true)) and s[1] or s[2] .. " (" .. s[1] .. ")"
    return n .. ", " .. (allein and "allein" or "in der Gruppe")
end
function B.unterwegsText(allein) return not allein and "in der Gruppe" or B.stufe() < 60 and "allein leveln" or "allein" end
-- Kleidung folgt der Spielweise. Wer anders ausgeruestet sein will als geskillt (Waffenkrieger als Tank), waehlt die Aufgabe eigens.
local function kleid() local d = B.cdb(); d.kleid = d.kleid or {}; return d.kleid end
function B.rollen()   -- Aufgaben der Klasse in Reihenfolge, nur wenn es mehr als eine gibt
    local l, da = {}, {}
    for _, s in ipairs(B.SPIELWEISEN[B.klasse()] or {}) do if not s.mix and not da[s[2]] then da[s[2]] = true; l[#l + 1] = s[2] end end
    return #l > 1 and l or {}
end
function B.kleidWahlen()   -- was man bei "Kleidung fuer" anklicken kann: { Text, Schluessel }, erst einzeln, dann je zwei
    local r, l = B.rollen(), {}
    for _, a in ipairs(r) do l[#l + 1] = { a, a } end
    for i = 1, #r do for j = i + 1, #r do l[#l + 1] = { r[i] .. " und " .. r[j], r[i] .. "+" .. r[j] } end end
    return l
end
local function rolleVon(l, teil) return B.ZUSATZ[teil] and B.ZUSATZ[teil][2] or l[teil] and l[teil][2] end
local function schluessel(l, teile)   -- Aufgaben in der Reihenfolge der Klasse, "Schaden+Heilung"
    if not teile[2] then return rolleVon(l, teile[1]) end
    local da, o = { [rolleVon(l, teile[1]) or ""] = true, [rolleVon(l, teile[2]) or ""] = true }, {}
    for _, r in ipairs(B.rollen()) do if da[r] then o[#o + 1] = r end end
    return table.concat(o, "+")
end
local function doppelteAufgabe(l, nr) return l[nr].mix or B.unterwegs() and B.ALLEIN[B.klasse()] and B.ALLEIN[B.klasse()][nr] or nil end
local function nrFuer(l, nr, rolle)   -- welche Spielweise steht fuer diese Aufgabe?
    local zwei = doppelteAufgabe(l, nr)
    if zwei then for _, t in ipairs(zwei) do if rolleVon(l, t) == rolle then return t end end end
    if l[nr][2] == rolle then return nr end
    for i, s in ipairs(l) do if s[2] == rolle and s[3] == l[nr][3] then return i end end   -- gleicher Baum zuerst (Baer und Katze)
    local v = B.VORGABE[B.klasse()]
    if l[v][2] == rolle then return v end
    for i, s in ipairs(l) do if s[2] == rolle then return i end end
end
-- Wonach Kleidung und Waffen bewertet werden: { Nummer } oder { Nummer, Nummer }; zweiter Wert: eigens gewaehlt, dritter: Schluessel
function B.kleidTeile()
    local nr = B.wahl()
    local l, gewuenscht = B.SPIELWEISEN[B.klasse()], kleid()[B.gruppe()]
    if not (nr and l) then return {}, false end
    local vor = doppelteAufgabe(l, nr) or { nr }   -- eine eigene Wahl bei "Kleidung fuer" geht immer vor
    local vs = schluessel(l, vor)
    if not gewuenscht or gewuenscht == vs then return vor, false, vs end
    local t = {}
    for r in gewuenscht:gmatch("[^+]+") do
        local n = nrFuer(l, nr, r)
        if not n then return vor, false, vs end
        t[#t + 1] = n
    end
    return t, true, gewuenscht
end
function B.kleidWahl()   -- Nummer der (ersten) Spielweise dahinter; zweiter Wert: eigens gewaehlt
    local t, eigens = B.kleidTeile()
    if not eigens then return (B.wahl()), false end
    return t[1], true
end
function B.setzeKleid(rolle, gruppe) kleid()[gruppe or B.gruppe()] = rolle; B.vergiss(); if B.neuZeichnen then B.neuZeichnen() end end
function B.setzeWahl(nr, gruppe)
    gruppe = gruppe or B.gruppe()
    kleid()[gruppe] = nil; B.cdb().wahl[gruppe] = nr; B.vergiss()
    if B.neuZeichnen then B.neuZeichnen() end
end
-- EINE Wahl fuer alles: erst die Aufgabe, dann die Wege dieser Klasse dorthin
function B.aufgaben()
    local l, da = {}, {}
    for _, s in ipairs(B.SPIELWEISEN[B.klasse()] or {}) do if not da[s[2]] then da[s[2]] = true; l[#l + 1] = s[2] end end
    for i, a in ipairs(l) do if a == "Mischung" then table.remove(l, i); l[#l + 1] = a break end end   -- Mischung steht immer am Ende
    return l
end
function B.wege(aufgabe)   -- Nummern der Spielweisen zu einer Aufgabe
    local l = {}
    for i, s in ipairs(B.SPIELWEISEN[B.klasse()] or {}) do if s[2] == aufgabe then l[#l + 1] = i end end
    return l
end
function B.name(nr) local s = B.SPIELWEISEN[B.klasse()]; s = s and s[nr or B.wahl()]; return s and s[1] or "?", s and s[2] end

-- Talente --------------------------------------------------------------------------------------------------
function B.punkte(raenge, klasse)
    local p = { 0, 0, 0 }
    for sp, r in pairs(raenge) do local t = B.TALENTE[klasse][sp]; if t then p[t[1]] = p[t[1]] + r end end
    return p
end
local function frei(sp, raenge, p, T)   -- darf hier jetzt ein Punkt hin?
    local t = T[sp]
    return (raenge[sp] or 0) < t[3] and p[t[1]] >= 5 * (t[2] - 1) and (not t[5] or (raenge[t[5]] or 0) >= T[t[5]][3])
end
-- Der Talentweg: allein oder in der Gruppe. Wo es keinen eigenen Weg fuer allein gibt (WEGE mit "A" am Ende), ist es derselbe.
-- Auf Stufe 60 gilt in der Gruppe der Baum fuer Dungeons und Schlachtzuege (WEGE mit "E" am Ende); allein und beim Leveln bleibt es der Levelweg.
function B.endBaum(klasse, nr, allein) return not allein and B.stufe() >= 60 and B.WEGE[klasse .. nr .. "E"] or nil end
function B.weg(klasse, nr, allein) return B.endBaum(klasse, nr, allein) or allein and B.WEGE[klasse .. nr .. "A"] or B.WEGE[klasse .. nr] end
function B.wegUnterschied(klasse, nr)   -- wie viele der 51 Punkte liegen allein anders als in der Gruppe?
    if B.weg(klasse, nr, true) == B.weg(klasse, nr) then return end
    local n, r = 0, {}
    local g, a = B.weg(klasse, nr), B.weg(klasse, nr, true)
    for i = 1, #g, 2 do r[g[i]] = (r[g[i]] or 0) + g[i + 1] end
    for i = 1, #a, 2 do r[a[i]] = (r[a[i]] or 0) - a[i + 1] end
    for _, x in pairs(r) do if x > 0 then n = n + x end end
    return n
end
-- naechster Punkt ab dem Ist-Stand: der erste im Weg, der noch fehlt. Andere verteilte Punkte bleiben einfach stehen.
function B.naechsterPunkt(raenge, klasse, nr, allein)
    local T, weg = B.TALENTE[klasse], B.weg(klasse, nr, allein)
    if not (T and weg) then return end
    local p, soll, aufschub = B.punkte(raenge, klasse), {}, nil
    if p[1] + p[2] + p[3] >= 51 then return nil, "fertig" end
    for i = 1, #weg, 2 do
        local sp = weg[i]; soll[sp] = (soll[sp] or 0) + weg[i + 1]
        if (raenge[sp] or 0) < soll[sp] then
            if frei(sp, raenge, p, T) then return sp, T[sp][4] end
            aufschub = aufschub or sp
        end
    end
    if aufschub then   -- nur zur Sicherheit: Reihe auffuellen, bis der Weg weitergeht
        for sp, t in pairs(T) do if t[1] == T[aufschub][1] and frei(sp, raenge, p, T) then return sp, "öffnet die nächste Reihe" end end
    end
    return nil, "fertig"
end
-- Punkte gibt es ab Stufe 10, auf jeder Stufe einen, hoechstens 51. Das Vermaechtnis-Talent "Talentiert" bringt bis zu fuenf davon frueher (ab Stufe 5),
-- die 51 sind dann schon mit Stufe 55 voll. Um wie viele Stufen ist dieser Charakter also voraus? (28.12.2026, aus den Spieldaten 1.60.1.71619)
local voraus = 0
function B.setzeVoraus(gesamt, stufe) voraus = gesamt and gesamt > 0 and stufe and math.max(0, math.min(5, gesamt - (stufe - 9))) or 0 end
function B.voraus() return voraus end
function B.gesamtPunkte(configID)   -- verteilte und freie Talentpunkte zusammen; nil, wenn das Spiel es nicht sagt
    local info = configID and C_Traits and hol(C_Traits.GetConfigInfo, configID)
    local l = info and info.treeIDs and info.treeIDs[1] and hol(C_Traits.GetTreeCurrencyInfo, configID, info.treeIDs[1], false)
    local w = type(l) == "table" and l[1]
    if type(w) == "table" and type(B.ok(w.quantity)) == "number" and type(B.ok(w.spent)) == "number" then return w.quantity + w.spent end
end
-- Zielbaum: wie der Baum auf Stufe `bis` aussehen sollte, verglichen mit dem Ist-Stand. Nur Rechnung, setzt nichts.
-- Ergebnis je Zaubernummer: { ziel, ist, von, bis } (von/bis = auf welchen Stufen die fehlenden Punkte ab jetzt dran sind),
-- dazu: anders = Punkte, die nicht zum Ziel gehoeren, naechster = Zaubernummer
function B.zielbaum(raenge, klasse, nr, bis, allein)
    local T, weg = B.TALENTE[klasse], B.weg(klasse, nr, allein)
    if not (T and weg) then return end
    local z, rest, ganz = {}, math.max(0, math.min((bis or 60) - 9 + voraus, 51)), {}
    for i = 1, #weg, 2 do
        local sp, n = weg[i], math.min(weg[i + 1], rest)
        ganz[sp] = (ganz[sp] or 0) + weg[i + 1]
        if n > 0 then z[sp] = z[sp] or { ziel = 0, ist = raenge[sp] or 0 }; z[sp].ziel = z[sp].ziel + n; rest = rest - n end
    end
    local anders, summe_ = 0, 0
    for sp, r in pairs(raenge) do
        if T[sp] and r > 0 then
            summe_ = summe_ + r
            if r > (ganz[sp] or 0) then anders = anders + r - (ganz[sp] or 0); z[sp] = z[sp] or { ziel = 0, ist = r } end
        end
    end
    local r = {}
    for sp, n in pairs(raenge) do r[sp] = n end
    local naechster
    while summe_ < 51 do   -- ab jetzt Punkt fuer Punkt weitergedacht: Punkt Nummer n gibt es auf Stufe n + 9, mit "Talentiert" frueher
        local sp = B.naechsterPunkt(r, klasse, nr, allein)
        if not sp then break end
        naechster = naechster or sp
        summe_ = summe_ + 1; r[sp] = (r[sp] or 0) + 1
        if z[sp] then z[sp].von = z[sp].von or summe_ + 9 - voraus; z[sp].bis = summe_ + 9 - voraus end
    end
    return z, anders, naechster
end
-- Vorschau (28.12.2026): bis zu welcher Stufe zeigt der Baum die Zielpunkte? Je Charakter gemerkt: nichts = vollstaendig, "jetzt" = aktuelle Stufe, sonst die Stufe
function B.baumBis()
    local b, s = B.cdb().baumBis, B.stufe()
    if b == nil or s >= 60 then return 60 end
    return b == "jetzt" and s or math.min(60, math.max(s, b))
end
function B.setzeBaumBis(b)   -- Stufe, "jetzt" oder nil
    if type(b) == "number" then b = b < 60 and (b > B.stufe() and b or "jetzt") or nil end
    B.cdb().baumBis = b
end
function B.baumSchritt(richtung, weite)   -- weite 5: auf die naechste glatte Stufe (35, 40, ...), 1: eine Stufe
    local b = B.baumBis()
    if weite == 5 then b = richtung > 0 and math.floor(b / 5) * 5 + 5 or math.ceil(b / 5) * 5 - 5 else b = b + richtung end
    B.setzeBaumBis(b)
end
function B.abStufe(klasse, nr, allein, sp)   -- ab welcher Stufe ist dieses Talent im Plan dran?
    local n, weg = 0, B.weg(klasse, nr, allein)
    for i = 1, #(weg or {}), 2 do
        if weg[i] == sp then return math.max(1, n + 10 - B.voraus()) end
        n = n + weg[i + 1]
    end
end
-- Wie viele Punkte liegen JETZT falsch, weil der Weg sie erst spaeter (oder nie) vorsieht? (28.12.2026: 12 von 23 auf Stufe 32, gemeldet wurde nur 1)
function B.zuFrueh(raenge, klasse, nr, allein)
    local T, weg = B.TALENTE[klasse], B.weg(klasse, nr, allein)
    if not (T and weg) then return 0 end
    local p, soll, n = B.punkte(raenge, klasse), {}, 0
    local rest = p[1] + p[2] + p[3]
    for i = 1, #weg, 2 do local k = math.min(weg[i + 1], rest); soll[weg[i]] = (soll[weg[i]] or 0) + k; rest = rest - k end
    for sp, x in pairs(raenge) do if T[sp] then n = n + math.max(0, x - (soll[sp] or 0)) end end
    return n
end
function B.umlernen()   -- ehrlicher Satz dazu, wie man Punkte neu verteilt
    return "Neu verteilen kostet Gold beim Klassenlehrer" .. ((hol(GetNumSpecGroups) or 1) > 1 and " oder geht in deiner zweiten Talentgruppe." or ".")
end
local knoten = {}   -- [configID] = { [nodeID] = Zaubernummer }, aendert sich waehrend des Spielens nicht
function B.raenge(configID)
    local r, wo = {}, {}
    configID = configID or (C_ClassTalents and hol(C_ClassTalents.GetActiveConfigID))
    if not (configID and C_Traits) then return r, wo end
    local k = knoten[configID]
    if not k then
        k = {}
        local info = hol(C_Traits.GetConfigInfo, configID)
        for _, baum in ipairs(info and info.treeIDs or {}) do
            for _, id in ipairs(hol(C_Traits.GetTreeNodes, baum) or {}) do
                local n = hol(C_Traits.GetNodeInfo, configID, id)
                local e = n and n.entryIDs and n.entryIDs[1] and hol(C_Traits.GetEntryInfo, configID, n.entryIDs[1])
                local d = e and e.definitionID and hol(C_Traits.GetDefinitionInfo, e.definitionID)
                if d and B.ok(d.spellID) then k[id] = d.spellID end
            end
        end
        if next(k) then knoten[configID] = k end
    end
    for id, sp in pairs(k) do
        local n = hol(C_Traits.GetNodeInfo, configID, id)
        if n then r[sp] = math.max(r[sp] or 0, n.ranksPurchased or 0); if B.TALENTE[B.klasse()] and B.TALENTE[B.klasse()][sp] then wo[sp] = id end end
    end
    return r, wo
end

-- Gegenstaende ----------------------------------------------------------------------------------------------
local werte, tipps, urteile, taschen, summe = {}, {}, {}, nil, nil
local fehlt = {}   -- Gegenstaende, deren Daten das Spiel noch nachlaedt
function B.vergiss(nurTaschen)
    urteile = {}; taschen = nil
    if not nurTaschen then summe = nil; vermutet = nil end
end
function B.vergissWerte() werte = {} end   -- nach Stufenaufstieg: Wertungen rechnen sich anders um
-- ohne Verzauberung, mit Zufallswerten ("des Adlers"): verglichen wird Gegenstand gegen Gegenstand
local function blank(link)
    local s = text(link) and link:match("item:([%-%d:]+)")
    if not s then return end
    local f = {}
    for x in (s .. ":"):gmatch("([%-%d]*):") do f[#f + 1] = x end
    if (f[7] or "") == "" or f[7] == "0" then return "item:" .. f[1] end   -- Stufe und Quelle im Link sind fuer die Werte egal
    return ("item:%s::::::%s:%s"):format(f[1], f[7], f[8] or "")
end
B.blank = blank
local function nummer(link) return tonumber((text(link) or ""):match("item:(%d+)")) end
local function art(link)   -- Nummer, Platzname, Klasse und Unterklasse des Gegenstands
    local id = nummer(link)
    if not id then return end
    local _, _, _, loc, _, c, u = hol(C_Item.GetItemInfoInstant, id)
    return id, loc, c, u
end
B.art = art
local function prozent(k, v)
    local w = B.WERTUNG[k]
    if not w then return v end
    local p = hol(GetCombatRatingBonusForCombatRatingValue, w[1], v)
    if type(p) ~= "number" or p <= 0 then p = v / w[2] end
    return p
end
local WORT = { Angriffskraft = "ap rap fap", kritisch = "crit", Trefferchance = "hit", Trefferwert = "hit", Zaubermacht = "sp", Zauberschaden = "sp fire frost shadow arcane nature holy", Heilung = "heal sp", ["Mana"] = "mp5",
    ausweich = "dodge", Ausweich = "dodge", parier = "parry", Parier = "parry", block = "block bv", Block = "block bv", Verteidigung = "def", Tempo = "haste", Waffenkunde = "exp" }
local function rot(f) if not f then return false end local r, g, b = B.ok(f.r), B.ok(f.g), B.ok(f.b); return r and g and b and r > 0.95 and g < 0.2 and b < 0.2 end
-- liest den Hinweistext einmal: rote Zeilen (nicht tragbar), Klassen, Wirkungen, die nicht in den Werten stehen
local function tipp(link)
    local s = blank(link)
    if not s then return end
    if tipps[s] then return tipps[s] end
    local d = C_TooltipInfo and hol(C_TooltipInfo.GetHyperlink, s)
    if not (d and d.lines and d.lines[1]) then return end
    local t = { extra = {}, wirkung = {} }
    local kl = (ITEM_CLASSES_ALLOWED or "Klassen: %s"):gsub("%%s", "(.+)")
    local stufe = (ITEM_MIN_LEVEL or "Benötigt Stufe %d"):gsub("%%d", "(%%d+)")
    local an, nutz, proc = ITEM_SPELL_TRIGGER_ONEQUIP or "Anlegen:", ITEM_SPELL_TRIGGER_ONUSE or "Benutzen:", ITEM_SPELL_TRIGGER_ONPROC or "Trefferchance:"
    for i, z in ipairs(d.lines) do
        local l, r = text(z.leftText) or "", text(z.rightText)
        local lr = rot(z.leftColor)
        if l:match(kl) then t.klassen = l:match(kl); if lr then t.fremd = true end
        elseif l:match(stufe) then -- Stufe kommt aus GetItemInfo
        elseif i > 1 and lr and not l:find(DURABILITY or "Haltbarkeit", 1, true) then t.rot = t.rot or l end
        if r and rot(z.rightColor) then t.rotArt = r end
        if l:sub(1, #nutz) == nutz or l:sub(1, #proc) == proc then t.sonder = true
        elseif l:sub(1, #an) == an then
            local x = l:match("Trefferchance mit Distanzwaffen um ([%d.,]+)%%")
            if x then t.extra.rhit = tonumber((x:gsub(",", "."))) else t.wirkung[#t.wirkung + 1] = l end
        end
    end
    tipps[s] = t
    return t
end
-- Werte eines Gegenstands in kurzen Schluesseln, Wertungen schon in Prozent; nil = Daten kommen noch
function B.werte(link)
    local s = blank(link)
    if not s then return end
    if werte[s] then return werte[s] end
    local roh = hol(C_Item.GetItemStats, s)
    local t = tipp(s)
    if type(roh) ~= "table" or not t or not hol(C_Item.GetItemInfo, s) then
        fehlt[nummer(s)] = true; hol(C_Item.RequestLoadItemDataByID, nummer(s)); return
    end
    local w = {}
    for name, v in pairs(roh) do
        local k = B.WERTNAME[name]
        v = B.ok(v)
        if k and type(v) == "number" then w[k] = (w[k] or 0) + prozent(k, v) end
    end
    local sonder = t.sonder or false
    for _, z in ipairs(t.wirkung) do   -- steht die Wirkung schon in den Werten?
        local bekannt = false
        for wort, keys in pairs(WORT) do if z:find(wort, 1, true) then for k in keys:gmatch("%S+") do if w[k] then bekannt = true end end end end
        if not bekannt then sonder = true end
    end
    if t.extra.rhit then w.rhit = t.extra.rhit end
    w.sonder = sonder
    werte[s] = w
    return w
end
-- Punktzahl fuer die Spielweise; zweiter Wert: Beitrag je Wert
function B.punktzahl(w, g, platz, istStab)
    local sum, teile = 0, {}
    for k, v in pairs(w) do
        if type(v) == "number" then
            local f = g[k] or 0
            if k == "dps" then f = platz == 18 and (istStab and g.zdps or g.rdps) or platz == 17 and g.ndps or g.dps
            elseif k == "rhit" then f = (g.rdps or 0) >= 5 and g.hit or 0 end
            if f ~= 0 then teile[k] = v * f; sum = sum + v * f end
        end
    end
    return sum, teile
end
local function gewichte()
    local k, t = B.klasse(), B.kleidTeile()
    if not (k and t[1] and B.GEWICHT[k]) then return end
    if t[2] then return B.Mischgewichte(k, t, B.stufe(), (B.unterwegs())) end
    return B.Gewichte(k, t[1], B.stufe(), (B.unterwegs()))
end
local LEER = {}
local function wert(link, platz)
    if not link then return 0, LEER end
    local w = B.werte(link)
    if not w then return end
    local _, _, c, u = art(link)
    return B.punktzahl(w, gewichte(), platz, c == 2 and u == 19)
end
local function an(platz) return blank(hol(GetInventoryItemLink, "player", platz)) end
B.an = an
local PLAETZE = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }
local function gesamt()   -- Punktzahl von allem, was angelegt ist
    if summe then return summe end
    local s = 0
    for _, p in ipairs(PLAETZE) do local v = wert(an(p), p); if not v then return end; s = s + v end
    summe = s
    return s
end
function B.taschen()   -- alles Anlegbare in den Taschen
    if taschen then return taschen end
    taschen = {}
    for b = 0, NUM_BAG_SLOTS or 4 do
        for i = 1, hol(C_Container.GetContainerNumSlots, b) or 0 do
            local l = text(hol(C_Container.GetContainerItemLink, b, i))
            if l then local _, loc = art(l); if loc and B.PLATZ[loc] then taschen[#taschen + 1] = l end end
        end
    end
    return taschen
end

-- Kann diese Klasse das tragen?  "ja" | "spaeter" (Stufe oder Fertigkeit fehlt) | "nie", dazu ein kurzer Text
function B.tragbar(link, klasse, stufe, selbst)
    local id, loc, c, u = art(link)
    if not (id and loc and B.PLATZ[loc] and klasse and B.WAFFEN[klasse]) then return end
    local minStufe = select(5, hol(C_Item.GetItemInfo, link)) or 0
    local t = tipp(link)
    if c == 2 then
        if not B.WAFFEN[klasse][u] then return "nie", "Waffenart" end
        if u == 6 then minStufe = math.max(minStufe, 20) end   -- Stangenwaffen lehrt der Waffenmeister erst ab 20
    elseif c == 4 then
        if u == 6 then if not B.SCHILD[klasse] then return "nie", "Schild" end
        elseif u >= 7 and u <= 10 then if B.RELIKT[klasse] ~= u then return "nie", "Relikt" end
        elseif u >= 1 and u <= 4 and loc ~= "INVTYPE_CLOAK" then
            if u > B.RUESTUNG[klasse] then return "nie", "Rüstungsart" end
            if u >= 3 and u == B.RUESTUNG[klasse] then minStufe = math.max(minStufe, 40) end
        end
    end
    if t and t.klassen then   -- "Klassen: Jäger, Schamane"
        local m, f = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[klasse], LOCALIZED_CLASS_NAMES_FEMALE and LOCALIZED_CLASS_NAMES_FEMALE[klasse]
        local drin = false
        for roh in t.klassen:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gmatch("[^,]+") do local n = roh:match("^%s*(.-)%s*$"); if n == m or n == f then drin = true end end
        if not drin then return "nie", "Klasse" end
    end
    if minStufe > (stufe or 1) then return "spaeter", "ab Stufe " .. minStufe, minStufe end
    if selbst then
        if c == 2 and B.FERTIGKEIT[u] and C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID and u ~= 19 then
            local s = hol(C_SkillInfo.GetSkillLineInfoByID, B.FERTIGKEIT[u])
            if (s and (B.ok(s.rank) or 0) == 0) or (not s and t and t.rotArt) then return "spaeter", "erst beim Waffenmeister lernen" end
            local r, m = s and B.ok(s.rank), s and B.ok(s.maxRank)
            if r and m and r < m * 0.7 then return "ja", ("Übung fehlt noch: %d von %d"):format(r, m) end
        elseif t and t.rotArt then return "spaeter", "Fertigkeit beim Lehrer lernen" end
        if t and t.rot then return "spaeter", "Voraussetzung fehlt" end
    end
    return "ja"
end
-- Ruestungsart, die man auf dieser Stufe normalerweise traegt
function B.eigeneRuestung(klasse, stufe) local r = B.RUESTUNG[klasse] or 1; if r >= 3 and stufe < 40 then r = r - 1 end return r end
local function leichter(link, klasse, stufe)   -- Name der eigentlichen Traeger, wenn die Ruestung unter dem eigenen Niveau liegt
    local _, loc, c, u = art(link)
    if c == 4 and u and u >= 1 and u <= 4 and loc ~= "INVTYPE_CLOAK" and u < B.eigeneRuestung(klasse, stufe) then return B.TRAEGER[u] end
end

-- Vergleich mit dem Angelegten --------------------------------------------------------------------------------
local function doppelt(k)   -- zwei Einhandwaffen erlaubt?
    local d = hol(CanDualWield); if d ~= nil then return d end
    return k == "ROGUE" and B.stufe() >= 10 or (k == "WARRIOR" or k == "HUNTER") and B.stufe() >= 20
end
local NEBEN = { INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true, INVTYPE_WEAPONOFFHAND = true }
local function haende(loc, k, teile)   -- in welche Hand passt es bei dieser Spielweise?
    -- reine Schildtanks brauchen immer den Schild; bei einer Mischung gilt stattdessen: die jetzige Waffenhaltung bleibt (handvergleich)
    local eine = B.SPIELWEISEN[k][teile[1]]
    local schildtank = B.SCHILD[k] and not teile[2] and eine and eine[2] == "Tank" or false
    if loc == "INVTYPE_2HWEAPON" then return not schildtank, false, schildtank end
    local haupt = loc == "INVTYPE_WEAPON" or loc == "INVTYPE_WEAPONMAINHAND"
    local neben = loc == "INVTYPE_SHIELD" or (not schildtank and (loc == "INVTYPE_HOLDABLE" or (loc == "INVTYPE_WEAPON" or loc == "INVTYPE_WEAPONOFFHAND") and doppelt(k)))
    return haupt, neben, schildtank
end
local function partner(hand, ohne)   -- bestes Gegenstueck fuer die andere Hand aus der Tasche
    local k, nr, bester, bv = B.klasse(), B.kleidTeile(), nil, 0
    for _, l in ipairs(B.taschen()) do
        local _, loc = art(l)
        if blank(l) ~= blank(ohne) and (loc == "INVTYPE_WEAPON" or loc == "INVTYPE_WEAPONMAINHAND" or NEBEN[loc]) and B.tragbar(l, k, B.stufe(), true) == "ja" then
            local h, n = haende(loc, k, nr)
            if (hand == 16 and h) or (hand == 17 and n) then local v = wert(l, hand); if v and v > bv then bester, bv = l, v end end
        end
    end
    return bester, bv
end
local function handvergleich(link, loc, k, nr)
    local mh, nh = an(16), an(17)
    local vm, vn = wert(mh, 16), wert(nh, 17)
    if not (vm and vn) then return end
    local zwei = mh and select(2, art(mh)) == "INVTYPE_2HWEAPON"
    local haupt, neben, schildtank = haende(loc, k, nr)
    if nr[2] and B.SCHILD[k] then   -- Mischung: Schild gegen Zweihand ist eine Frage der Aufgabe im Kampf, nicht der Werte. Nicht dazu raten.
        local schild = nh and select(2, art(nh)) == "INVTYPE_SHIELD"
        if (schild and loc == "INVTYPE_2HWEAPON") or (zwei and loc ~= "INVTYPE_2HWEAPON") then return nil, "haltung" end
        if schild and loc ~= "INVTYPE_SHIELD" then neben = false; if not haupt then return nil, "haltung" end end
    end
    local alt, r = vm + vn, nil
    local function kandidat(neu, o) if not r or neu > r.neu then o.neu, o.alt = neu, alt; r = o end end
    if loc == "INVTYPE_2HWEAPON" then
        if not haupt then return nil, schildtank and "schild" end
        kandidat(wert(link, 16), { platz = 16, statt = mh, statt2 = nh })
    elseif zwei then   -- jetzt eine Zweihandwaffe: nur als Paar vergleichbar
        if haupt then local p, pv = partner(17, link); kandidat(wert(link, 16) + pv, { platz = 16, statt = mh, partner = p }) end
        if neben then local p, pv = partner(16, link); if p then kandidat(wert(link, 17) + pv, { platz = 17, statt = mh, partner = p }) end end
    else
        if haupt then kandidat(wert(link, 16) + vn, { platz = 16, statt = mh }) end
        if neben then kandidat(vm + wert(link, 17), { platz = 17, statt = nh }) end
    end
    -- Dolch-Angriffe von hinten: ein Dolch in der Haupthand bleibt ein Dolch
    if r and k == "ROGUE" and nr[1] ~= 2 and r.platz == 16 and mh and select(4, art(mh)) == 15 and select(4, art(link)) ~= 15 then return nil, "dolch" end
    return r
end
local ZEHNTEL = 0.01   -- unter 1 % der ganzen Ausruestung gilt es als gleich gut
-- Ergebnis: { art = "besser" | "gleich" | "schlechter" | "an" | "nie", proz, grund, statt, partner, spaeter = Text, sonder, leichter }; nil = kein Vergleich oder Daten fehlen
function B.urteil(link)
    local s = blank(link)
    if not s then return end
    if urteile[s] then return urteile[s] end
    local id, loc, c, u = art(s)
    local k, nr, stufe = B.klasse(), B.kleidTeile(), B.stufe()
    local plaetze = loc and B.PLATZ[loc]
    if not (plaetze and k and nr[1]) then return end
    local trag, tt, abStufe = B.tragbar(s, k, stufe, true)
    local r = { trag = trag, tragText = tt, leichter = leichter(s, k, stufe) }
    if trag == "nie" then r.art = "nie"; urteile[s] = r; return r end
    if trag == "spaeter" then r.spaeter = tt; r.abStufe = abStufe end
    local w, sum = B.werte(s), gesamt()
    if not (w and sum) then return end
    r.sonder = w.sonder
    for _, p in ipairs(plaetze) do if nummer(an(p)) == id then r.art = "an"; urteile[s] = r; return r end end
    local v, sperre
    if k == "HUNTER" and loc == "INVTYPE_THROWN" then sperre = "wurf"
    elseif c == 2 and loc ~= "INVTYPE_RANGED" and loc ~= "INVTYPE_RANGEDRIGHT" and loc ~= "INVTYPE_THROWN" or NEBEN[loc] then v, sperre = handvergleich(s, loc, k, nr)
    else
        for _, p in ipairs(plaetze) do   -- Ringe und Schmuck: gegen den schwaecheren
            local alt, neu = wert(an(p), p), wert(s, p)
            if not v or alt < v.alt then v = { alt = alt, neu = neu, platz = p, statt = an(p) } end
        end
    end
    if not v then r.art = "schlechter"; r.sperre = sperre; urteile[s] = r; return r end
    local d = v.neu - v.alt
    r.platz, r.statt, r.partner, r.neu, r.alt = v.platz, v.statt, v.partner, v.neu, v.alt
    if v.statt2 and v.statt then r.beide = true end
    r.leer = not v.statt
    r.proz = sum > 0 and d / sum * 100 or nil
    if d > 0 and (sum <= 0 or d / sum >= ZEHNTEL) then
        r.art = "besser"
        local _, neu = wert(s, v.platz)   -- wichtigster Zugewinn in einem Wort
        local _, alt = wert(v.statt, v.platz)
        local best = 0
        for key, x in pairs(neu) do local plus = x - (alt[key] or 0); if plus > best and B.DEUTSCH[key] then best = plus; r.grund = B.DEUTSCH[key] end end
        if v.partner and not r.grund then r.grund = B.DEUTSCH.dps end
    elseif d < 0 and (sum <= 0 or -d / sum >= ZEHNTEL) then r.art = "schlechter"
    else r.art = "gleich" end
    urteile[s] = r
    return r
end
-- bestes Stueck aus der Tasche je Platz (nur sofort Tragbares)
function B.besserJePlatz()
    local o = {}
    for _, l in ipairs(B.taschen()) do
        local r = B.urteil(l)
        if r and r.art == "besser" and not r.spaeter and r.platz and (not o[r.platz] or (r.proz or 999) > (o[r.platz].proz or 999)) then o[r.platz] = { link = l, proz = r.proz } end
    end
    return o
end

-- Texte -----------------------------------------------------------------------------------------------------
local GRUEN, GELB, GRAU = { 0.12, 1, 0 }, { 1, 0.82, 0 }, { 0.62, 0.62, 0.62 }   -- Spielfarben: gruene Schrift, Gold, Grau
B.FARBE = { gruen = GRUEN, gelb = GELB, grau = GRAU }
function B.plus(p)   -- "etwa +6 %"; ab dem Doppelten sagt eine genaue Zahl nichts mehr
    if not p then return end
    if p >= 100 then return "mehr als doppelt so gut" end
    return ("etwa +%d %%"):format(math.max(1, math.floor(p + 0.5)))
end
local function proz(r) return r.proz and ": " .. B.plus(r.proz) or "" end
local function dingName(l) return l and (hol(C_Item.GetItemInfo, l) or l:match("%[(.-)%]")) end
-- eine Zeile zum Gegenstand: Text, Farbe ("gruen", "gelb", "grau"), zweite kleine Zeile
function B.zeile(r)
    if not r or r.art == "an" then return end
    if r.art == "nie" then return "Kannst du nicht tragen", "grau" end
    local klein = {}
    if r.art == "besser" then
        local t = (r.spaeter and r.abStufe and ("Ab Stufe %d besser für dich"):format(r.abStufe) or "Besser für dich") .. proz(r) .. (r.grund and (", mehr " .. r.grund) or "")
        if r.spaeter and not r.abStufe then klein[#klein + 1] = r.spaeter end
        if r.leer then klein[#klein + 1] = "der Platz ist noch leer" end
        if r.partner then klein[#klein + 1] = "zusammen mit " .. (dingName(r.partner) or "dem Gegenstück aus der Tasche")
        elseif r.beide then klein[#klein + 1] = "statt beider Waffen"
        elseif r.statt and r.platz and r.platz >= 11 and r.platz <= 17 and r.platz ~= 15 then klein[#klein + 1] = "statt " .. (dingName(r.statt) or "?") end
        if r.trag == "ja" and r.tragText then klein[#klein + 1] = r.tragText end
        if r.leichter then klein[#klein + 1] = "eher für " .. r.leichter end
        if r.sonder then klein[#klein + 1] = "Sonderwirkung nicht mitgerechnet" end
        return t, r.spaeter and "gelb" or "gruen", klein[1] and table.concat(klein, ", ")
    end
    if r.sperre == "haltung" and not r.spaeter then return "Nicht verglichen: andere Waffenhaltung", "gelb" end
    if r.sonder then klein[1] = "Sonderwirkung nicht mitgerechnet" end
    if r.spaeter then return "Noch nicht tragbar: " .. r.spaeter, "gelb", klein[1] end
    if r.leichter then return "Tragbar, aber eher für " .. r.leichter, "gelb", klein[1] end
    return r.art == "gleich" and "Etwa so gut wie dein jetziges" or "Tragbar, aber nicht besser", "gelb", klein[1]
end

-- Wuerfel-Helfer: wem in der Gruppe passt es? ------------------------------------------------------------------
local ALLGEMEIN = { sta = true, armor = true, dps = true, sonder = true }   -- nuetzt jedem, sagt nichts ueber die Klasse
function B.passtZu(link, klasse, stufe)
    local trag, _, ab = B.tragbar(link, klasse, stufe, false)
    if trag == "nie" or not trag or (trag == "spaeter" and (ab or 99) > stufe + 3) then return false end
    if leichter(link, klasse, stufe) then return false end
    local w = B.werte(link)
    if not w then return false end
    local _, loc, c, u = art(link)
    if klasse == "HUNTER" and loc == "INVTYPE_THROWN" then return false end
    local waffe = c == 2
    for nr, sw in ipairs(B.SPIELWEISEN[klasse]) do if not sw.mix then   -- Mischungen bestehen aus dem, was hier schon geprueft wird
        local g = B.Gewichte(klasse, nr, stufe)
        local gut, alle = 0, 0
        for key, v in pairs(w) do
            if not ALLGEMEIN[key] and type(v) == "number" then alle = alle + 1; if (g[key] or 0) >= 0.45 * g.haupt then gut = gut + 1 end end
        end
        local dps = not waffe or alle > 0 and gut == alle   -- Zauberwaffen gehen nach ihren Werten
            or (loc == "INVTYPE_RANGED" or loc == "INVTYPE_RANGEDRIGHT") and (u == 19 and g.zdps or g.rdps) >= 1
            or loc == "INVTYPE_WEAPONOFFHAND" and g.ndps > 0 or g.dps >= 2 and loc ~= "INVTYPE_RANGED" and loc ~= "INVTYPE_RANGEDRIGHT" and loc ~= "INVTYPE_THROWN"
        local _, neben, schildtank = haende(loc, klasse, { nr })
        if loc == "INVTYPE_2HWEAPON" and schildtank then dps = false end
        if waffe and (u == 2 or u == 3 or u == 18) then dps = g.rdps >= 1 end   -- Bogen, Gewehr, Armbrust: Sache der Jaeger
        if dps and (alle == 0 or gut / alle > 0.5) then return true end
    end end
    return false
end
function B.gruppenHinweis(link)   -- "Passt zu: Mia (Jägerin), Tom (Krieger)" ohne den Spieler selbst
    if not hol(IsInGroup) or hol(IsInRaid) then return end
    local namen = {}
    for i = 1, 4 do
        local e = "party" .. i
        if hol(UnitExists, e) then
            local kn, k = hol(UnitClass, e)
            local n, st = hol(UnitName, e), hol(UnitLevel, e)
            if k and n and B.passtZu(link, k, (st and st > 0) and st or B.stufe()) then namen[#namen + 1] = ("%s (%s)"):format(n, kn or "?") end
        end
    end
    if namen[1] then return "Passt zu: " .. table.concat(namen, ", ") end
end
function B.beute(link)   -- fuer Wuerfelfenster und Beute: Text, Farbe, Gruppenzeile
    local _, loc = art(link)
    if not (loc and B.PLATZ[loc]) then return end
    local r = B.urteil(link)
    if not r then return end
    if r.art == "an" then return "Hast du schon angelegt", "gelb", B.gruppenHinweis(link) end
    local t, f, klein = B.zeile(r)
    if r.art == "besser" and r.leichter then t, f = "Besser für dich" .. proz(r) .. ", aber eher für " .. r.leichter, "gelb"
    elseif r.sonder and r.art ~= "besser" and r.art ~= "nie" and not r.spaeter then t = "Tragbar, Sonderwirkung nicht mitgerechnet" end
    return t, f, B.gruppenHinweis(link) or klein
end

-- Wuerfel-Ampel (neu am 31.12.2026): genau drei Zustaende, ein Satz. Zweiter Wert: die Begruendung.
-- gruen "bedarf": du kannst es jetzt tragen UND es verbessert dich. Der Verkaufswert macht nie gruen.
-- rot "passen":   dir hilft es nicht, aber jemand in der Gruppe kann es nach Klasse und Rolle gebrauchen.
-- gelb "gier":    alles andere. Braucht es niemand in der Gruppe, steht das dabei.
local function gruppe()   -- { { name, klassenwort, klasse, stufe } }, zweiter Wert: alle lesbar?
    local l, alle = {}, true
    if not hol(IsInGroup) then return l, true end
    local raid = hol(IsInRaid) and true or false
    for i = 1, raid and 40 or 4 do
        local e = (raid and "raid" or "party") .. i
        if hol(UnitExists, e) and not (raid and hol(UnitIsUnit, e, "player")) then
            local kn, k = hol(UnitClass, e); local n, st = hol(UnitName, e), hol(UnitLevel, e)
            if k and n then l[#l + 1] = { n, kn or "", k, st and st > 0 and st or B.stufe() } else alle = false end   -- im Dungeon gibt das Spiel nicht immer alles her
        end
    end
    return l, alle
end
function B.wemHilft(link)   -- wer ausser mir kann es gebrauchen? Zweiter Wert: ist das sicher?
    local r, schon = {}, {}
    local l, alle = gruppe()
    for _, m in ipairs(l) do
        local s = m[3] .. m[4]
        if schon[s] == nil then schon[s] = B.passtZu(link, m[3], m[4]) end
        if schon[s] then r[#r + 1] = m end
    end
    return r, alle, #l
end
local function lass(l)
    local a = l[1]
    if #l == 1 then return ("Lass es den anderen: %s%s kann es gebrauchen."):format(a[1], a[2] ~= "" and " (" .. a[2] .. ")" or "") end
    if #l == 2 then return ("Lass es den anderen: %s und %s können es gebrauchen."):format(a[1], l[2][1]) end
    return ("Lass es den anderen: %s, %s und %d weitere können es gebrauchen."):format(a[1], l[2][1], #l - 2)
end
function B.ampel(link, bedarfGeht)
    local _, loc, c = art(link)
    if not c then return end
    if not (loc and B.PLATZ[loc]) then
        if c == 9 then return "gier", "Rezept: Bedarf nur, wenn du es selbst lernen willst." end
        if c == 12 then return "gier", "Gehört zu einer Quest. Bedarf nur, wenn du sie hast." end
        if c == 1 or c == 11 then return "gier", "Eine Tasche hilft jedem: für alle Gier." end
        return "gier", "Nichts zum Anlegen: für alle Gier."
    end
    local r = B.urteil(link)
    if not r then return end
    local andere, sicher_, wieviele = B.wemHilft(link)
    local besser = r.art == "besser" and not r.spaeter
    if besser and not (r.leichter and andere[1]) then   -- leichtere Ruestung: erst die, die nichts Schwereres tragen
        if bedarfGeht == false then return "gier", "Macht dich stärker, aber Bedarf lässt das Spiel hier nicht zu." end
        return "bedarf", r.leer and "Macht dich stärker: Der Platz ist noch leer." or "Macht dich stärker" .. (r.proz and (r.proz >= 100 and ", mehr als doppelt so gut" or ": " .. B.plus(r.proz)) or "") .. "."
    end
    if r.art == "besser" and r.spaeter and (r.abStufe or 0) > 0 and r.abStufe <= B.stufe() + 3 then
        local n = r.abStufe - B.stufe(); return "gier", ("Erst in %s besser für dich."):format(n == 1 and "einer Stufe" or n .. " Stufen")
    end
    if andere[1] then return "passen", lass(andere) end
    if wieviele > 0 and sicher_ then return "gier", "Niemand in der Gruppe braucht es: ruhig Gier." end
    if r.art == "nie" then return "gier", "Du kannst es nicht tragen, aber verkaufen." end
    if r.art == "an" then return "gier", "Das trägst du schon." end
    if r.art == "besser" and r.spaeter then return "gier", "Noch nicht tragbar: " .. r.spaeter .. "." end
    if r.sonder then return "gier", "Keine klare Verbesserung. Lies die besondere Wirkung selbst." end
    return "gier", "Für dich keine Verbesserung."
end

-- Jaeger: Tier ----------------------------------------------------------------------------------------------
local STUFE3 = { "eher nicht", "brauchbar", "gut" }
function B.tierart(name, id)
    if id and B.TIERE[id] then return id end
    return name and B.TIERNAME[name]
end
function B.tierzeile(id, einsamerWolf)
    local t = B.TIERE[id or 0]
    if not t then return end
    local a = ("%s: allein leveln %s, Gruppe %s, Tank %s"):format(t[1], STUFE3[t[2]], STUFE3[t[3]], STUFE3[t[4]])
    local b = t[5]
    if einsamerWolf then b = b .. ". Achtung: Einsamer Wolf stärkt dich nur ohne Tier" end
    return a, b
end
-- Wofuer braucht man den Begleiter? Wahl "Tank" heisst Tank, sonst entscheidet die Einstellung allein oder Gruppe
function B.zweck()
    local _, rolle = B.name()
    if rolle == "Tank" then return "tank" end
    return B.unterwegs() and "allein" or "gruppe"
end
function B.zweckText(z) return z == "allein" and (B.stufe() < 60 and "zum Leveln allein" or "für unterwegs allein") or B.ZWECK[z] end
function B.rangliste(zweck)   -- { Name, Grund, Nummer der Tierart (nur Jaeger) }
    local o = {}
    if B.klasse() == "HUNTER" then for _, r in ipairs(B.TIERRANG[zweck]) do o[#o + 1] = { B.TIERE[r[1]][1], r[2], r[1] } end
    elseif B.klasse() == "WARLOCK" then local d = B.DAEMONRANG[B.wahl()]; for _, r in ipairs(d and d[zweck] or {}) do o[#o + 1] = { r[1], r[2] } end end
    return o
end
-- ein zaehmbares Tier der Art, das zur Stufe passt: hoechstens die eigene Stufe, moeglichst nah dran, lieber gewoehnlich als selten oder Elite
function B.fundort(art, stufe, seite)
    local bester
    local gegner = B.HEIMAT[seite == "Alliance" and "Horde" or seite == "Horde" and "Alliance" or ""] or {}
    for e in (B.FUNDORT[art] or ""):gmatch("[^;]+") do
        local hi, lo, id, k, x, y, selten, elite, name = e:match("^(%d+)|(%d+)|(%d+)|(%d+)|([%d.]+)|([%d.]+)|(%d)|(%d)|(.+)$")
        hi, k = tonumber(hi), tonumber(k)
        if hi and hi <= stufe and hi >= stufe - 10 and not gegner[k] then
            local wert_ = hi - (selten == "1" and 6 or 0) - (elite == "1" and 6 or 0)
            if not bester or wert_ > bester.wert then bester = { wert = wert_, stufe = lo == tostring(hi) and lo or lo .. "-" .. hi, npc = tonumber(id), k = k, x = tonumber(x), y = tonumber(y), selten = selten == "1", elite = elite == "1", name = name } end
        end
    end
    return bester
end
-- Alle Tiere, die zur Aufgabe passen und auf dieser Stufe zaehmbar sind (die niedrigste Stufe zaehlt, hoechstens zehn Stufen darunter).
-- Reihenfolge: Rang der Tierart, dann Entfernung (o.m in Metern, nil = anderer Kontinent). Zweiter Wert, wenn leer: das naechste Tier darueber.
function B.tierListe(zweck, stufe, seite)
    local l, da, naechst = {}, {}, nil
    local gegner = B.HEIMAT[seite == "Alliance" and "Horde" or seite == "Horde" and "Alliance" or ""] or {}
    local karte = C_Map and hol(C_Map.GetBestMapForUnit, "player")
    local ich, hier, w = karte and hol(C_Map.GetPlayerMapPosition, karte, "player"), nil, nil
    if ich then hier, w = hol(C_Map.GetWorldPosFromMapPos, karte, ich) end
    for rang, r in ipairs(B.rangliste(zweck)) do
        for e in (B.FUNDORT[r[3]] or ""):gmatch("[^;]+") do
            local hi, lo, id, k, x, y, selten, elite, name = e:match("^(%d+)|(%d+)|(%d+)|(%d+)|([%d.]+)|([%d.]+)|(%d)|(%d)|(.+)$")
            hi, lo, k = tonumber(hi), tonumber(lo), tonumber(k)
            local o = { rang = rang, art = r[1], grund = r[2], stufe = lo == hi and tostring(lo) or lo .. "-" .. hi, npc = tonumber(id), k = k, x = tonumber(x), y = tonumber(y), selten = selten == "1", elite = elite == "1", name = name }
            local info = C_Map and hol(C_Map.GetMapInfo, k)
            o.gebiet = info and text(info.name) or "?"
            if lo <= stufe and hi >= stufe - 10 and not gegner[k] then
                local schl = name .. k
                if da[schl] then o = nil else da[schl] = true end   -- dasselbe Tier unter zwei Nummern
                if o then
                    local kontinent, p = nil, nil
                    if w and CreateVector2D then kontinent, p = hol(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(o.x / 100, o.y / 100)) end
                    if p and kontinent == hier then o.m = math.sqrt((p.x - w.x) ^ 2 + (p.y - w.y) ^ 2) end
                    l[#l + 1] = o
                end
            elseif not gegner[k] then
                if lo > stufe and (not naechst or lo < naechst.lo) then naechst = o; o.lo = lo end
            end
        end
    end
    table.sort(l, function(a, b)
        if a.rang ~= b.rang then return a.rang < b.rang end
        if (a.m == nil) ~= (b.m == nil) then return a.m ~= nil end
        if a.m and b.m and a.m ~= b.m then return a.m < b.m end
        return a.npc < b.npc
    end)
    return l, naechst
end
-- Urteil zum Begleiter: Satz, passt ja/nein, Alternative { art, grund, ort }
function B.begleiter(name, id)
    local zweck = B.zweck()
    local liste = B.rangliste(zweck)
    if not liste[1] then return end
    local art = B.klasse() == "HUNTER" and B.tierart(name, id)
    local anzeige = art and B.TIERE[art][1] or name
    if anzeige == "Inkubus" then anzeige = "Sukkubus" end   -- gleiche Faehigkeiten und gleiche Talente
    local platz, grund
    for i, r in ipairs(liste) do if r[1] == anzeige then platz, grund = i, r[2] end end
    if not anzeige then return "Kein Begleiter dabei", false, { liste[1][1], liste[1][2], liste[1][3] }, zweck end
    if platz and (platz <= 3 or #liste <= 2) then return ("%s: passt %s, %s"):format(name or anzeige, B.zweckText(zweck), grund), true, nil, zweck end
    local satz = platz and "%s: geht %s, es gibt aber bessere" or "%s: %s nicht die beste Wahl"
    return satz:format(name or anzeige, B.zweckText(zweck)), false, { liste[1][1], liste[1][2], liste[1][3] }, zweck
end
function B.alternative(alt)   -- "Bär, etwa Zotteliger Bär (Stufe 26-27, Ashenvale)" mit Ort; probiert die Rangliste durch
    if B.klasse() ~= "HUNTER" then return alt[1] .. ", " .. alt[2] end
    local seite = hol(UnitFactionGroup, "player")
    for _, r in ipairs(B.rangliste(B.zweck())) do
        local o = B.fundort(r[3], B.stufe(), seite)
        if o then
            local info = C_Map and hol(C_Map.GetMapInfo, o.k)
            o.gebiet = info and text(info.name) or "?"; o.art = r[1]
            return ("%s, etwa %s (Stufe %s%s, %s)"):format(r[1], o.name, o.stufe, o.selten and ", selten" or o.elite and ", Elite" or "", o.gebiet), o
        end
    end
    return alt[1] .. ", " .. alt[2]
end
function B.begleiterHinweis(zweck)   -- welche Faehigkeit an oder aus gehoert; umschalten muss der Spieler selbst
    if B.klasse() == "WARLOCK" then
        return zweck == "tank" and "Qual an lassen, dann bleiben die Gegner beim Leerwandler." or zweck == "gruppe" and "Mit einem Tank in der Gruppe: Qual beim Leerwandler ausschalten, sonst nimmt er dem Tank die Gegner ab."
            or "Allein: Qual beim Leerwandler an lassen, dann bleibt der Gegner bei ihm."
    end
    return zweck == "tank" and "Knurren an, Ducken aus. Tankt ein Spieler, Knurren ausschalten." or zweck == "gruppe" and "Mit einem Tank in der Gruppe: Knurren aus, sonst nimmt dein Tier ihm die Gegner ab."
        or "Allein: Knurren an, Ducken aus, dann bleibt der Gegner beim Tier."
end
function B.tiertipps() local o = {}; for i, z in ipairs({ "allein", "gruppe", "tank" }) do local n = {}; for k = 1, 4 do n[k] = B.TIERE[B.TIERRANG[z][k][1]][1] end; o[i] = table.concat(n, ", ") end return "Allein leveln: " .. o[1], "Gruppe: " .. o[2], "Tank: " .. o[3] end

-- Meldung bei neuem besserem Gegenstand ------------------------------------------------------------------------
local gesehen, wartend = nil, {}
function B.sage(link, r)
    local cdb = B.cdb(); cdb.gemeldet = cdb.gemeldet or {}
    local s = blank(link)
    if cdb.gemeldet[s] then return end
    cdb.gemeldet[s] = true
    if not B.db().ohneChat then print(("|cffffd100Berater:|r %s ist besser für dich%s."):format(link, r.proz and " (" .. B.plus(r.proz) .. ")" or "")) end
    if B.db().stimme and C_VoiceChat and C_VoiceChat.SpeakText then
        local v = C_TTSSettings and hol(C_TTSSettings.GetVoiceOptionID, Enum and Enum.TtsVoiceType and Enum.TtsVoiceType.Standard or 0) or 0
        pcall(C_VoiceChat.SpeakText, v, (dingName(link) or "Ein neuer Gegenstand") .. " ist besser für dich.", C_TTSSettings and hol(C_TTSSettings.GetSpeechRate) or 0, C_TTSSettings and hol(C_TTSSettings.GetSpeechVolume) or 100, false)
    end
end
function B.pruefeNeues()
    local jetzt = {}
    for _, l in ipairs(B.taschen()) do jetzt[blank(l)] = l end
    if not gesehen then gesehen = jetzt; return end   -- beim Einloggen: nichts melden, was schon da war
    for s, l in pairs(jetzt) do if not gesehen[s] then wartend[s] = { l, 0 } end end
    gesehen = jetzt
    if B.imKampf() then return end
    for s, e in pairs(wartend) do
        local r = jetzt[s] and B.urteil(e[1])
        if r then wartend[s] = nil; if r.art == "besser" and not r.spaeter then B.sage(e[1], r) end
        elseif not jetzt[s] then wartend[s] = nil end
    end
end
function B.offen() return next(fehlt) ~= nil, next(wartend) ~= nil end
function B.geladen(id) if fehlt[id] then fehlt[id] = nil; return true end end
