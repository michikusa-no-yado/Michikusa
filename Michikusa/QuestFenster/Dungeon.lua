if not MichikusaKern.an("QuestFenster") then return end -- Dungeon-Infos: Bosse mit Tipps, Karte des Spiels, Quests, Beute und Fortschritt. Daten in DungeonDaten.lua.
-- Zeigt nur an und merkt sich, was besiegt und gesammelt ist. Quests teilen nur auf Klick.
local QF = QuestFenster
local ALLE = QuestFensterDungeons or {}
-- Bosse, Tipps, Beute und Quests eines Dungeons entstehen erst, wenn man sie braucht
for _, x in ipairs(ALLE) do
    if x.mehr then
        setmetatable(x, { __index = function(t, k)
            local m = rawget(t, "mehr")
            if not m or (k ~= "bosse" and k ~= "tipps" and k ~= "beute" and k ~= "quests" and k ~= "vorher") then return end
            t.mehr = nil
            for n, v in pairs(m()) do rawset(t, n, v) end
            return rawget(t, k)
        end })
    end
end
local BR = 440
local BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local f, d, reiter, ab, etage, alleTeile   -- Fenster, gezeigter Dungeon, Reiter, Rollstand, Etage, auch Beute fuer andere Klassen
local male
local function ok(v) if v == nil or (issecretvalue and issecretvalue(v)) then return nil end return v end
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local r = { pcall(fn, ...) }
    if not r[1] then return end
    for i = 2, 10 do r[i] = ok(r[i]) end
    return (unpack or table.unpack)(r, 2, 10)
end
local function sag(t) print("|cffffd100Quest-Fenster:|r " .. t) end
local function klasse() return select(2, UnitClass("player")) end
local function stufe() return ruf(UnitLevel, "player") or 1 end
local function seite() return (ruf(UnitFactionGroup, "player") or ""):sub(1, 1) end
local function hat(maske, b) return b > 0 and math.floor(maske / b) % 2 == 1 end
local function an(schl) local k = QuestFensterDB and QuestFensterDB.dungeon; return not (k and k[schl] == false) end
local function schalte(schl) QuestFensterDB = QuestFensterDB or {}; QuestFensterDB.dungeon = QuestFensterDB.dungeon or {}; QuestFensterDB.dungeon[schl] = not an(schl) end

-- Welcher Dungeon ist gemeint? -------------------------------------------------------------------------------
-- Manche haben mehrere Fluegel unter einem Eingang und einer Nummer: dann der Fluegel, der zur eigenen Stufe passt.
local function fluegel(x)   -- alle Fluegel dieses Dungeons, sonst nur er selbst
    local l = {}
    for _, y in ipairs(ALLE) do if y == x or x.fluegel and y.ort == x.ort then l[#l + 1] = y end end
    return l
end
local function nachOrt(name)
    local r
    for _, x in ipairs(ALLE) do if x.ort == name and (not r or x.von <= stufe()) then r = x end end
    return r
end
QF.Dungeon = nachOrt
-- Neue Dungeons von Forever, die in der Liste der Orte noch fehlen (Karte.lua liest sie danach)
for _, x in ipairs(ALLE) do
    local o = QuestFensterOrte
    if x.platz and o and o.dungeon and not o.dungeon:find("|" .. x.ort .. "|", 1, true) then o.dungeon = o.dungeon .. ";" .. x.platz .. "|N|" .. x.ort .. "|" .. (x.art or "Dungeon") .. "||" end
end
-- Farbe zur eigenen Stufe: gruen passt, gelb schwer, rot zu hoch, grau zu niedrig
function QF.DungeonFarbe(x)
    local s = stufe()
    if s > x.bis then return "|cff9d9d9d", "zu leicht für dich, kaum noch Erfahrung" end
    if s >= x.von then return "|cff40ff40", "passt zu deiner Stufe" end
    if s >= x.von - 3 then return "|cffffd100", "noch schwer für dich" end
    return "|cffff5555", x.ab > 0 and s < x.ab and "du kommst noch nicht hinein" or "noch zu schwer für dich"
end

-- Fortschritt ------------------------------------------------------------------------------------------------
local function merk(x)   -- Speicher dieses Charakters: lauf = jetziger Durchgang, je = jemals besiegt, teile = gesammelte Beute
    QuestFensterCharDB = QuestFensterCharDB or {}
    local c, schl = QuestFensterCharDB, x.instanz .. x.name
    c.dungeon = c.dungeon or {}
    c.dungeon[schl] = c.dungeon[schl] or { lauf = {}, je = {}, teile = {} }
    return c.dungeon[schl]
end
local function zaehle(x)   -- besiegt, alle (seltene und solche ohne eigenen Kampf im Spiel zaehlen nur mit, wenn man sie besiegt hat)
    local m, n, von = merk(x), 0, 0
    for _, b in ipairs(x.bosse) do
        if m.lauf[b.nr] then n = n + 1 end
        if not (b.selten or b.ohne) or m.lauf[b.nr] then von = von + 1 end
    end
    return n, von
end
local hier   -- erkannter Fluegel
local function drin()   -- Dungeon, in dem man gerade steht
    local da, art = ruf(IsInInstance)
    if not da or (art ~= "party" and art ~= "raid") then return end
    local _, _, _, _, _, _, _, nr = ruf(GetInstanceInfo)
    local erster
    for _, x in ipairs(ALLE) do
        if x.instanz == nr then
            if not x.fluegel or hier == x then return x end
            erster = erster or x
        end
    end
    return nil, erster   -- in einem Dungeon mit Fluegeln, aber noch nicht erkannt in welchem
end
-- In welchem Fluegel? Das Spiel sagt es nicht. Es verraten der Name des Raums (deutsch und englisch) und Gegner, die nur dort leben.
local function sucheFluegel()
    local x, erster = drin()
    x = x or erster
    if not x or not x.fluegel then hier = nil return end
    local g = ruf(UnitGUID, "target")
    local npc = type(g) == "string" and g:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    for _, y in ipairs(fluegel(x)) do
        if npc and ("," .. y.wesen .. ","):find("," .. npc .. ",", 1, true) then hier = y return end
    end
    for _, r in ipairs({ ruf(GetMinimapZoneText) or "", ruf(GetSubZoneText) or "" }) do
        for _, y in ipairs(fluegel(x)) do for w in y.raeume:gmatch("[^;]+") do if r:find(w, 1, true) then hier = y return end end end
    end
end
local zaehler
local function zeigeZaehler()   -- eine Zeile ueber dem Quest-Fenster, nur im Dungeon
    local x = drin()
    if not x or not an("zaehler") then if zaehler then zaehler:Hide() end return end
    if not zaehler then
        zaehler = CreateFrame("Button", "QuestFensterZaehler", UIParent)
        zaehler:SetSize(260, 18); zaehler:SetPoint("BOTTOMLEFT", QF, "TOPLEFT", 6, 3); zaehler:SetFrameStrata("LOW")
        zaehler.text = zaehler:CreateFontString(nil, "OVERLAY"); zaehler.text:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE"); zaehler.text:SetPoint("LEFT")
        zaehler:SetScript("OnClick", function() if not InCombatLockdown() then QF.ZeigeDungeon((drin())) end end)
    end
    zaehler.text:SetText(("|cffffd100%s:|r |cffffffff%d von %d besiegt|r"):format(x.name, zaehle(x))); zaehler:Show()
end
local function besiegt(x, nr)
    local m = merk(x)
    if m.lauf[nr] then return end
    m.lauf[nr] = time(); m.je[nr] = (m.je[nr] or 0) + 1; m.zeit = time()
    zeigeZaehler(); if f and f:IsShown() and not InCombatLockdown() then male() end
end
local function kampfEnde(nr)   -- Nummer des Kampfes aus dem Spiel -> Boss
    local x, erster = drin()
    x = x or erster
    for _, y in ipairs(x and fluegel(x) or ALLE) do
        for _, b in ipairs(y.bosse) do for _, k in ipairs(b.kampf) do if k == nr then if y.fluegel then hier = y end; besiegt(y, b.nr) end end end   -- ein Kampf kann zwei Bosse haben
    end
end
-- Seltene Gegner haben keinen eigenen Kampf im Spiel: hier hilft nur das tote Ziel. Haelt das Spiel seine Kennung geheim, bleibt der Haken weg.
local function zielTot()
    local x = drin()
    if not x or not ruf(UnitIsDead, "target") then return end
    local g = ruf(UnitGUID, "target")
    local nr = type(g) == "string" and tonumber(g:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
    for _, b in ipairs(x.bosse) do if b.nr == nr then besiegt(x, nr) end end
end
-- Neuer Durchgang? Geloescht wird nur auf Klick, sonst wird gefragt.
local function neuerDurchgang(x)
    local m = merk(x)
    m.lauf, m.neu, m.zeit = {}, nil, nil
    zeigeZaehler(); if f and f:IsShown() then male() end
end
local frage
local function frageNeu(x)
    local m = merk(x)
    if InCombatLockdown() or not m.neu then return end
    if not next(m.lauf) then m.neu = nil return end   -- nichts gezaehlt, nichts zu fragen
    if not frage then
        frage = CreateFrame("Frame", "QuestFensterNeuerDurchgang", UIParent, "BackdropTemplate"); QF.Rahmen(frage)
        frage:SetSize(330, 92); frage:SetPoint("TOP", 0, -150); frage:SetFrameStrata("HIGH"); frage:EnableMouse(true)
        frage.text = frage:CreateFontString(nil, "OVERLAY"); frage.text:SetFont(STANDARD_TEXT_FONT, 13, ""); frage.text:SetPoint("TOP", 0, -14); frage.text:SetWidth(300)
        frage.ja = CreateFrame("Button", nil, frage, "UIPanelButtonTemplate"); frage.ja:SetSize(140, 22); frage.ja:SetPoint("BOTTOMLEFT", 16, 12); frage.ja:SetText("Ja, von vorn")
        frage.nein = CreateFrame("Button", nil, frage, "UIPanelButtonTemplate"); frage.nein:SetSize(140, 22); frage.nein:SetPoint("BOTTOMRIGHT", -16, 12); frage.nein:SetText("Nein, weiterzählen")
    end
    frage.text:SetText(("|cffffd100%s:|r Ist das ein neuer Durchgang? Dann zähle ich die Bosse wieder von vorn."):format(x.name))
    frage.ja:SetScript("OnClick", function() neuerDurchgang(x); frage:Hide() end)
    frage.nein:SetScript("OnClick", function() m.neu = nil; m.zeit = time(); frage:Hide() end)
    frage:Show()
end
local function kennung()   -- das Spiel gibt jedem Durchgang eine Nummer, sie steckt in der Kennung jedes Gegners
    local x, g = drin(), ruf(UnitGUID, "target")
    local k = type(g) == "string" and g:match("^Creature%-%d+%-%d+%-%d+%-(%d+)%-")
    if not (x and k) then return end
    local m = merk(x)
    if m.kennung and m.kennung ~= k then m.neu = true end
    m.kennung = k
    frageNeu(x)
end
-- Gesammelte Beute: was man einmal in Tasche, Bank oder angelegt hatte, bleibt abgehakt
local BESITZ = {}
local function besitzVon(x)
    local l = BESITZ[x]
    if not l then
        l = {}; BESITZ[x] = l
        local t = { x.beute }
        for _, b in ipairs(x.bosse) do t[#t + 1] = b.beute end
        for nr in table.concat(t, ","):gmatch("(%d+):") do l[#l + 1] = tonumber(nr) end
    end
    local zahl, m, neu = C_Item and C_Item.GetItemCount or GetItemCount, merk(x).teile, false
    for _, nr in ipairs(l) do if not m[nr] and (ruf(zahl, nr, true) or 0) > 0 then m[nr] = true; neu = true end end
    return neu
end
local function besitz()   -- nur der Dungeon, in dem man steht, und der im offenen Fenster: alle durchzusehen dauert bei jeder Taschenaenderung zu lange
    local x, erster = drin()
    local neu = false
    x = x or erster
    if x then for _, y in ipairs(fluegel(x)) do neu = besitzVon(y) or neu end end
    if f and f:IsShown() and d and not (x and d.ort == x.ort) then neu = besitzVon(d) or neu end
    if neu and f and f:IsShown() and not InCombatLockdown() then male() end
end
local function beuteListe(x)   -- { Nummer, von wem }
    local l, da, b = {}, {}, BIT[klasse()] or 0
    local function dazu(text, wer)
        for a, m in text:gmatch("(%d+):(%d+)") do
            local nr = tonumber(a)
            if not da[nr] and (alleTeile or hat(tonumber(m), b)) then da[nr] = true; l[#l + 1] = { nr, wer } end
        end
    end
    for _, y in ipairs(x.bosse) do dazu(y.beute, y.name) end
    dazu(x.beute, "von normalen Gegnern im Dungeon")
    return l
end

-- Quests des Dungeons ----------------------------------------------------------------------------------------
local function lies(x)
    if x.q then return x.q end
    x.q = {}
    for _, z in ipairs(x.quests) do
        local t = {}
        for e in (z .. "|"):gmatch("([^|]*)|") do t[#t + 1] = e end
        local q = { id = tonumber(t[1]), s = t[2], kl = tonumber(t[3]), beruf = tonumber(t[4]), rang = tonumber(t[5]), ab = tonumber(t[6]), lv = tonumber(t[7]), vor = {}, teil = t[9] == "1",
            innen = tonumber(t[10]), hin = tonumber(t[11]), k = tonumber(t[12]), x = tonumber(t[13]) / 100, y = tonumber(t[14]) / 100, wer = t[15], name = t[16] }
        for v in t[8]:gmatch("%d+") do q.vor[#q.vor + 1] = tonumber(v) end
        q.alle = t[8]:sub(1, 1) == "a"
        x.q[#x.q + 1] = q
    end
    return x.q
end
local function fertig(id) return ruf(C_QuestLog.IsQuestFlaggedCompleted, id) == true end
local function imLog(id) return ruf(C_QuestLog.GetLogIndexForQuestID, id) ~= nil end
local function kannBeruf(q)
    if q.beruf == 0 then return true end
    local i = C_SkillInfo and ruf(C_SkillInfo.GetSkillLineInfoByID, q.beruf)
    return i ~= nil and (ok(i.rank) or 0) >= q.rang
end
-- Was kommt vor einer Quest? Die Schritte stehen in einem Text und werden erst beim ersten Bedarf zerlegt.
local SCHRITT
local function schritt(id)
    if not SCHRITT then
        SCHRITT = {}
        for z in (QuestFensterSchritte or ""):gmatch("[^\n]+") do
            local nr, se, kl, st, vor, k, px, py, wer, name = z:match("^(%d+)|(%a)|(%d+)|(%d+)|([^|]*)|(%d+)|([%d.]+)|([%d.]+)|([^|]*)|(.*)$")
            if nr then
                local v = {}
                for n in vor:gmatch("%d+") do v[#v + 1] = tonumber(n) end
                SCHRITT[tonumber(nr)] = { id = tonumber(nr), s = se, kl = tonumber(kl), ab = tonumber(st), vor = v, alle = vor:sub(1, 1) == "a", k = tonumber(k), x = tonumber(px) / 100, y = tonumber(py) / 100, wer = wer, name = name }
            end
        end
    end
    return SCHRITT[id]
end
local function passt(i) return not i or (i.s == "N" or i.s == seite()) and (i.kl == 0 or hat(i.kl, BIT[klasse()] or 0)) end
local function kette(vor, alle)   -- die noch offenen Quests davor, die erste zuerst
    local l, da = {}, {}
    local function dazu(liste, jede, tief)
        if #liste == 0 or tief > 40 then return end
        local w = {}
        for _, v in ipairs(liste) do
            if fertig(v) then if not jede then return end elseif passt(schritt(v)) then w[#w + 1] = v end
        end
        if not jede and #w > 1 then   -- eine genuegt: die, die schon im Questbuch steht, sonst die erste
            for _, v in ipairs(w) do if imLog(v) then w = { v } break end end
            w = { w[1] }
        end
        for _, v in ipairs(w) do
            if not da[v] then
                da[v] = true
                local i = schritt(v)
                if i and not imLog(v) then dazu(i.vor, i.alle, tief + 1) end
                l[#l + 1] = i or { id = v, k = 0, wer = "", name = ruf(C_QuestLog.GetTitleForQuestID, v) or "eine andere Quest", ab = 0 }
            end
        end
    end
    dazu(vor, alle, 0)
    return l
end
local function schrittText(i)
    if imLog(i.id) then return i.name .. " (hast du dabei)" end
    return i.name .. (i.wer:sub(1, 6) == "Fund: " and ", beginnt mit einem Fund" or i.wer ~= "" and " bei " .. i.wer .. (i.k > 0 and ", " .. (QF.KartenName(i.k) or "?") or "") or "") .. (stufe() < i.ab and ", ab Stufe " .. i.ab or "")
end
local function zeige(i, titel)   -- als Ziel setzen und die Karte oeffnen
    QF.SetzeZiel({ k = i.k, x = i.x, y = i.y, name = i.wer, titel = titel, zusatz = "" })
    if not InCombatLockdown() and C_Map.OpenWorldMap then pcall(C_Map.OpenWorldMap, i.k) end
end
local function schritteTipp(l)
    for n, i in ipairs(l) do
        if n > 12 then GameTooltip:AddLine("und noch " .. #l - 12 .. " weitere", 0.6, 0.6, 0.6) break end
        GameTooltip:AddLine(n .. ". " .. schrittText(i), n == 1 and 1 or 0.7, n == 1 and 0.82 or 0.7, n == 1 and 0 or 0.7, true)
    end
end

local function quests(x)   -- drei Listen: dabei, fehlt, erledigt
    local b, s, je, folge = BIT[klasse()] or 0, seite(), {}, {}
    for _, q in ipairs(lies(x)) do
        if (q.s == "N" or q.s == s) and (q.kl == 0 or hat(q.kl, b)) then
            local st = imLog(q.id) and 2 or fertig(q.id) and 3 or 1
            local weg = st == 1 and (not kannBeruf(q) or q.hin > 0 and (fertig(q.hin) or imLog(q.hin)))   -- Wegweiser, der schon ueberfluessig ist
            if not weg then
                local alt = je[q.name]   -- gleicher Name = dieselbe Aufgabe in mehreren Fassungen: der beste Stand zaehlt
                if not alt then je[q.name] = { q = q, st = st, name = q.name }; folge[#folge + 1] = q.name
                elseif (st == 2 and alt.st ~= 2) or (st == 3 and alt.st == 1) then alt.q, alt.st = q, st end
            end
        end
    end
    local r = { {}, {}, {} }
    for _, n in ipairs(folge) do
        local e = je[n]; local q = e.q
        if e.st == 2 then
            if ruf(C_QuestLog.IsComplete, q.id) then e.text = "|cff40ff40fertig, jetzt abgeben|r"
            else
                for _, o in ipairs(ruf(C_QuestLog.GetQuestObjectives, q.id) or {}) do if not e.text and ok(o.finished) == false and ok(o.text) and o.text ~= "" then e.text = o.text end end
                e.text = e.text or "angenommen"
            end
            r[1][#r[1] + 1] = e
        elseif e.st == 3 then e.text = ""; r[3][#r[3] + 1] = e
        else
            local vorl = kette(q.vor, q.alle)
            local vor = vorl[#vorl] and vorl[#vorl].id
            if stufe() < q.ab then e.rang, e.text = 4, "erst ab Stufe " .. q.ab
            elseif q.hin > 0 then e.rang, e.text = 5, "nicht nötig, schickt dich nur zu einer anderen Quest"
            elseif q.innen == 2 then e.rang, e.text = 3, "beginnt mit einem Fund im Dungeon"
            elseif vor then
                local drinnen = q.innen > 0
                for _, y in ipairs(x.q) do for _, i in ipairs(vorl) do if y.id == i.id then drinnen = drinnen or y.innen > 0 end end end   -- Vorquest gibt es erst im Dungeon: vorher nichts zu tun
                e.rang, e.kette = drinnen and 3 or 2, vorl
                e.text = #vorl == 1 and "davor kommt: " .. (imLog(vor) and schrittText(vorl[1]) or vorl[1].name) or ("davor kommen %d Quests, jetzt: %s"):format(#vorl, schrittText(vorl[1]))
            elseif q.innen == 1 then e.rang, e.text = 3, "bekommst du im Dungeon: " .. q.wer
            else e.rang, e.text = 1, q.wer ~= "" and "bei " .. q.wer or "Questgeber noch unbekannt" end
            e.n = #r[2] + 1; r[2][e.n] = e
        end
    end
    table.sort(r[2], function(a, c) if a.rang ~= c.rang then return a.rang < c.rang end return a.n < c.n end)
    return r
end
QF.DungeonQuests = quests

-- Alle Quests des Dungeons teilen ----------------------------------------------------------------------------
-- Ein Klick teilt der Reihe nach. Beim Mitspieler steht je Quest die normale Annahme-Frage, darum wird vor der naechsten gewartet.
-- Laesst das Spiel nur eine Teilung je Klick zu (es meldet dann ADDON_ACTION_FORBIDDEN oder BLOCKED), teilt jeder Klick eine Quest.
local teil = { liste = {}, i = 0, laeuft = false, einzeln = false }
QF.DungeonTeil = teil
local PAUSE, LANGE = 2, 12   -- Sekunden: mindestens und hoechstens bis zur naechsten Quest
local function teilEnde(grund)
    local n, rest = teil.i, #teil.liste - teil.i
    teil.laeuft = false; teil.liste = {}; teil.i = 0
    sag((grund and grund .. " " or "") .. (n == 1 and "1 Quest geteilt" or n .. " Quests geteilt") .. (rest > 0 and ", " .. rest .. " noch übrig." or "."))
    if f and f:IsShown() and not InCombatLockdown() then male() end
end
local function naechste()
    if not teil.laeuft then return end
    if not IsInGroup() then teilEnde("Du bist nicht mehr in einer Gruppe.") return end
    if InCombatLockdown() then teil.laeuft = false; teil.wartet = true return end   -- nach dem Kampf geht es weiter
    local q = teil.liste[teil.i + 1]
    if not q then teilEnde() return end
    teil.i = teil.i + 1; teil.seit = GetTime()
    QF.TeileQuest(q.id)
    if teil.einzeln then teil.laeuft = false; if teil.i >= #teil.liste then teilEnde() return end end
    if f and f:IsShown() then male() end
    local nr = teil.i
    local function schau()   -- weiter, sobald alle die Quest haben, sonst nach der laengsten Wartezeit
        if not teil.laeuft or teil.i ~= nr then return end
        local t = GetTime() - teil.seit
        if t >= LANGE or t >= PAUSE and not QF.FehltJemandem(q.id) then naechste() else QF.FrageGruppe(q.id); C_Timer.After(1, schau) end
    end
    if teil.laeuft then C_Timer.After(PAUSE, schau) end
end
local function teileAlle(x)
    if teil.laeuft then teilEnde("Angehalten.") return end
    if InCombatLockdown() then sag("Teilen geht erst nach dem Kampf.") return end
    if #teil.liste == 0 then
        for _, e in ipairs(quests(x)[1]) do if e.q.teil and QF.Teilbar(e.q.id) and QF.FehltJemandem(e.q.id) then teil.liste[#teil.liste + 1] = e.q end end
        if #teil.liste == 0 then sag("Nichts zu teilen. Die anderen haben schon alles, oder die Quests lassen sich nicht teilen.") return end
    end
    teil.laeuft = true; naechste()
end
local function teilText()
    if teil.laeuft then return ("teile %d von %d ..."):format(teil.i, #teil.liste) end
    if #teil.liste > 0 then return ("Nächste teilen (%d von %d)"):format(teil.i + 1, #teil.liste) end
    return "Alle mit der Gruppe teilen"
end

-- Fenster ----------------------------------------------------------------------------------------------------
local REITER = { { "bosse", "Bosse" }, { "quests", "Quests" }, { "beute", "Beute" }, { "karte", "Karte" } }
local ROLLE = { t = "Als Tank", s = "Als Angreifer", h = "Als Heiler" }
local function schrift(eltern, g, ...)
    local t = eltern:CreateFontString(nil, "OVERLAY")
    t:SetFont(STANDARD_TEXT_FONT, g, ""); t:SetJustifyH("LEFT"); if ... then t:SetPoint(...) end
    return t
end
local function faerbe(k, gold, drauf)
    if gold then k:SetBackdropColor(0.24, 0.17, 0.04, 0.95); k:SetBackdropBorderColor(1, 0.82, 0.1, 1)
    else k:SetBackdropColor(drauf and 0.17 or 0.1, drauf and 0.14 or 0.085, drauf and 0.09 or 0.06, 0.95); k:SetBackdropBorderColor(0.42, 0.35, 0.24, 1) end
end
local function knopf(eltern, name, breite, klick)
    local b = CreateFrame("Button", nil, eltern, "UIPanelButtonTemplate")
    b:SetSize(breite, 23); b:SetText(name); b:SetScript("OnClick", klick)
    return b
end
local function rolle()   -- Aufgabe aus dem Berater: t, s, h oder nichts
    if klasse() == "HUNTER" or klasse() == "WARLOCK" then return "s" end   -- hier haelt hoechstens das Tier die Gegner
    local _, r = ruf(BeraterDaten and BeraterDaten.name)
    return r == "Tank" and "t" or r == "Heilung" and "h" or r == "Schaden" and "s" or nil
end
local function baueZeile(i)   -- eine Zeile fuer alles: Bosse mit lebendem Bild, Quests, Beute
    local z = CreateFrame("Button", nil, f, "BackdropTemplate"); QF.Rahmen(z); faerbe(z)
    z:SetWidth(BR - 24)
    z.modell = CreateFrame("PlayerModel", nil, z); z.modell:SetSize(56, 60); z.modell:SetPoint("LEFT", 5, 0)
    z.modell:SetScript("OnModelLoaded", function(m) pcall(m.SetPortraitZoom, m, 0.75); pcall(m.SetRotation, m, 0.35) end)
    z.bild = z:CreateTexture(nil, "ARTWORK"); z.bild:SetPoint("LEFT", 7, 0)
    z.name = schrift(z, 13); z.name:SetWordWrap(false)
    z.text = schrift(z, 12); z.text:SetWordWrap(true)
    z.haken = z:CreateTexture(nil, "OVERLAY"); z.haken:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); z.haken:SetSize(24, 24); z.haken:SetPoint("TOPRIGHT", -5, -4)
    z:SetScript("OnEnter", function() faerbe(z, false, true); if z.tipp then z.tipp(z) end end)
    z:SetScript("OnLeave", function() faerbe(z); GameTooltip:Hide() end)
    f.zeilen[i] = z
    return z
end
local function setze(i, e, y, hoch)   -- e: { nr = NPC, item, name, text, haken, klick, tipp }
    local z = f.zeilen[i] or baueZeile(i)
    z:ClearAllPoints(); z:SetPoint("TOPLEFT", 12, y); z:SetHeight(hoch)
    local links = e.nr and 66 or e.item and 42 or 11
    z.modell:SetShown(e.nr ~= nil); z.bild:SetShown(e.item ~= nil)
    if e.nr and z.figur ~= e.nr then z.figur = e.nr; if type(QF.FigurSetze) == "function" then QF.FigurSetze(z.modell, e.nr, function() return z.figur == e.nr end) else pcall(z.modell.ClearModel, z.modell); pcall(z.modell.SetCreature, z.modell, e.nr) end end
    if e.item then z.bild:SetSize(30, 30); z.bild:SetTexture(ruf(C_Item and C_Item.GetItemIconByID or GetItemIcon, e.item)) end
    z.name:ClearAllPoints(); z.name:SetPoint("TOPLEFT", links, -7); z.name:SetWidth(BR - 24 - links - 34); z.name:SetText(e.name)
    z.text:ClearAllPoints(); z.text:SetPoint("TOPLEFT", links, -23); z.text:SetWidth(BR - 24 - links - (e.nr and 12 or 30)); z.text:SetText(e.text)
    hoch = math.max(hoch, 31 + (tonumber(z.text:GetStringHeight()) or 0)); z:SetHeight(hoch)   -- langer Text: Zeile waechst mit
    z.haken:SetShown(e.haken or false); z.tipp = e.tipp
    z:SetScript("OnClick", e.klick); z:Show()
    return hoch
end
local function tippBoss(b)
    return function(z)
        GameTooltip:SetOwner(z, "ANCHOR_RIGHT"); GameTooltip:AddLine(b.name, 1, 0.82, 0)
        GameTooltip:AddLine((b.stufe ~= "" and "Stufe " .. b.stufe or "Boss") .. (b.selten and ", selten, nicht immer da" or ""), 1, 1, 1)
        GameTooltip:AddLine(b.a, 1, 1, 1, true)
        for _, r in ipairs({ "t", "s", "h" }) do if b[r] then GameTooltip:AddLine("|cffffd100" .. ROLLE[r] .. ":|r " .. b[r], 0.85, 0.82, 0.75, true) end end
        local je = merk(d).je[b.nr]
        if je then GameTooltip:AddLine(je == 1 and "Schon einmal besiegt" or "Schon " .. je .. " Mal besiegt", 0.25, 1, 0.25) end
        GameTooltip:Show(); if QF.FigurZeig and b.nr > 0 then QF.FigurZeig(b.nr) end
    end
end
local function planBosse()
    local l, r, m = {}, rolle(), merk(d)
    for i, b in ipairs(d.bosse) do
        l[i] = { nr = b.nr, name = ("|cffffd100%d. %s|r |cff9d9d9d%s%s|r"):format(i, b.name, b.stufe ~= "" and "Stufe " .. b.stufe or "", b.selten and (b.stufe ~= "" and ", selten" or "selten") or ""),
            text = "|cffffffff" .. b.a .. "|r" .. (r and b[r] and " |cffffd100" .. ROLLE[r] .. ":|r |cffc8c0b0" .. b[r] .. "|r" or ""), haken = m.lauf[b.nr] ~= nil, tipp = tippBoss(b),
            klick = function() if b.pos ~= "" then reiter = "karte"; etage = tonumber(b.pos:match("^%d+")); GameTooltip:Hide(); male() end end }
    end
    return l, 76, 5
end
local TITEL = { "|cff40ff40Hast du dabei:|r", "|cffff8855Fehlt dir noch:|r", "|cff9d9d9dSchon erledigt:|r" }
-- Vorbereitung: Schluessel und Dinge fuer freiwillige Bosse. Was man hat, ist abgehakt, sonst steht da der naechste Schritt.
local function dinge(nr) return ruf(C_Item and C_Item.GetItemCount or GetItemCount, nr, true) or 0 end
local function planVorher(l)
    if not d.vorher or not an("vorher") then return end
    l[#l + 1] = { kopf = "|cffffd100Vorbereiten:|r" }
    for _, v in ipairs(d.vorher) do
        local da, text, schau, titel, tipp = dinge(v.nr) > 0, nil, nil, nil, nil
        if v.alle then
            local t = {}
            da = true
            for _, a in ipairs(v.alle) do
                local n = math.min(dinge(a[1]), a[2])
                if n < a[2] then da = false end
                t[#t + 1] = (n >= a[2] and "|cff40ff40" or "|cffc8c0b0") .. a[3] .. " " .. n .. "/" .. a[2] .. "|r"
            end
            text = table.concat(t, ", ")
        elseif v.q then
            local ids = {}
            for n in (v.q[seite()] or ""):gmatch("%d+") do ids[#ids + 1] = tonumber(n) end
            local offen, erledigt = {}, 0
            for _, n in ipairs(ids) do if fertig(n) then erledigt = erledigt + 1 else offen[#offen + 1] = schritt(n) or { id = n, k = 0, wer = "", name = "eine Quest", ab = 0 } end end
            da = da or #ids > 0 and #offen == 0
            if offen[1] then
                text = ("Schritt %d von %d: %s"):format(erledigt + 1, #ids, schrittText(offen[1]))
                if offen[1].k > 0 and not imLog(offen[1].id) then schau, titel = offen[1], "Quest: " .. offen[1].name end
                tipp = function() schritteTipp(offen) end
            end
        elseif v.schritte then
            local n = 1
            for i, z in ipairs(v.schritte) do if dinge(z[3]) > 0 then n = i + 1 end end
            local z = v.schritte[n]
            if z then
                text = (#v.schritte > 1 and ("Schritt %d von %d: "):format(n, #v.schritte) or "") .. z[1]
                local k, px, py = z[2]:match("^(%d+)|([%d.]+)|([%d.]+)$")
                if k then schau, titel = { k = tonumber(k), x = tonumber(px) / 100, y = tonumber(py) / 100, wer = v.name }, "Vorbereiten" end
                tipp = function() for i, y in ipairs(v.schritte) do GameTooltip:AddLine((#v.schritte > 1 and i .. ". " or "") .. y[1], 0.85, 0.82, 0.75, true) end end
            end
        end
        l[#l + 1] = { item = v.nr, haken = da, name = "|cffffffff" .. v.name .. "|r " .. (v.muss and "|cffff8855nötig|r" or "|cff9d9d9dfreiwillig|r"), text = da and "|cff40ff40hast du|r" or "|cffc8c0b0" .. (text or v.wozu) .. "|r",
            klick = schau and not da and function() zeige(schau, titel) end or nil,
            tipp = function(z)
                GameTooltip:SetOwner(z, "ANCHOR_RIGHT"); GameTooltip:AddLine(v.name, 1, 0.82, 0); GameTooltip:AddLine(v.wozu, 1, 1, 1, true)
                if tipp and not da then tipp() end
                if schau and not da then GameTooltip:AddLine("|cffffd166Klick:|r auf der Karte zeigen", 1, 1, 1) end
                GameTooltip:Show()
            end }
    end
end
local function planQuests()
    local r, l = quests(d), {}
    planVorher(l)
    for g = 1, 3 do
        local zahl = 0
        for _, e in ipairs(r[g]) do if e.rang ~= 5 then zahl = zahl + 1 end end   -- reine Wegweiser zaehlen nicht mit
        if #r[g] > 0 then l[#l + 1] = { kopf = TITEL[g] .. " |cffffffff" .. zahl .. "|r" } end
        for _, e in ipairs(r[g]) do
            local q = e.q
            local geht = g == 2 and q.innen == 0 and q.k > 0
            local erst = e.kette and e.kette[1]
            if erst then geht = erst.k > 0 and not imLog(erst.id) end
            l[#l + 1] = { name = (g == 3 and "|cff9d9d9d" or "|cffffffff") .. e.name .. "|r |cff9d9d9d[" .. q.lv .. "]|r", haken = g == 3,
                text = "|cffc8c0b0" .. e.text .. (geht and e.rang == 1 and ", " .. (QF.KartenName(q.k) or "?") or "") .. "|r",
                klick = geht and function() zeige(erst or q, "Quest: " .. (erst or q).name) end or nil,
                tipp = function(z)
                    GameTooltip:SetOwner(z, "ANCHOR_RIGHT"); GameTooltip:AddLine(q.name, 1, 0.82, 0)
                    GameTooltip:AddLine("Queststufe " .. q.lv .. ", annehmen ab Stufe " .. q.ab, 1, 1, 1)
                    if g == 1 then GameTooltip:AddLine(q.teil and "Lässt sich mit der Gruppe teilen" or "Lässt sich nicht teilen", 0.8, 0.78, 0.72) end
                    if g == 2 and q.innen < 2 and q.wer ~= "" then GameTooltip:AddLine("Annehmen bei: " .. q.wer .. (q.k > 0 and ", " .. (QF.KartenName(q.k) or "?") or ""), 0.8, 0.78, 0.72) end
                    if e.kette then GameTooltip:AddLine("Davor der Reihe nach:", 1, 1, 1); schritteTipp(e.kette) end
                    if geht then GameTooltip:AddLine(erst and "Klick: den nächsten Schritt auf der Karte zeigen" or "Klick: auf der Karte zeigen", 0.25, 1, 0.25) end
                    GameTooltip:Show()
                end }
        end
    end
    return l, 42, 9
end
local function planBeute()   -- alle Bosse zusammen; mit dem Addon Berater steht oben, was fuer die gewaehlte Spielweise am meisten bringt
    local l, m, zahl, B = {}, merk(d).teile, 8, BeraterDaten and type(BeraterDaten.urteil) == "function" and BeraterDaten or nil
    local liste, gefragt = beuteListe(d), 0
    f.besser = 0
    for n, e in ipairs(liste) do
        e.n = n
        e.name, e.link = ruf(C_Item and C_Item.GetItemInfo or GetItemInfo, e[1])
        if not e.name then
            f.laedt = true
            if gefragt < 40 then gefragt = gefragt + 1; ruf(C_Item and C_Item.RequestLoadItemDataByID, e[1]) end   -- nicht alles auf einmal beim Spiel nachfragen
        elseif B then
            local u = ruf(B.urteil, "item:" .. e[1])
            if type(u) == "table" and u.art == "besser" then e.gut = (type(u.proz) == "number" and u.proz or 100000) + (u.spaeter and 0 or 1000000); e.u = u; f.besser = f.besser + 1 end
        end
    end
    table.sort(liste, function(a, c) if (a.gut or 0) ~= (c.gut or 0) then return (a.gut or 0) > (c.gut or 0) end return a.n < c.n end)
    for n, e in ipairs(liste) do
        local nr, plus = e[1], ""
        if e.u then plus = "  |cff20ff00" .. (type(e.u.proz) == "number" and ruf(B.plus, e.u.proz) or "besser für dich") .. "|r" .. (e.u.spaeter and " |cff9d9d9d" .. (e.u.abStufe and "ab Stufe " .. e.u.abStufe or "später") .. "|r" or "") end
        l[n] = { item = nr, name = (type(e.link) == "string" and e.link:match("^(|c.-)|H") or "|cffffffff") .. (e.name or "wird geladen ...") .. "|r", haken = m[nr] or false,
            text = "|cffc8c0b0" .. e[2] .. "|r" .. plus,
            tipp = function(z) GameTooltip:SetOwner(z, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:" .. nr); GameTooltip:Show() end }
    end
    return l, 42, zahl
end
local function nadel(n)
    local k = f.karte
    local p = CreateFrame("Button", nil, k); p:SetSize(24, 24); p:SetFrameLevel(k:GetFrameLevel() + 5)
    p.grund = p:CreateTexture(nil, "BACKGROUND"); p.grund:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); p.grund:SetAllPoints(); p.grund:SetVertexColor(1, 0.82, 0.1)
    p.innen = p:CreateTexture(nil, "ARTWORK"); p.innen:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); p.innen:SetPoint("CENTER"); p.innen:SetSize(20, 20)
    p.text = schrift(p, 13, "CENTER"); p:SetScript("OnLeave", function() GameTooltip:Hide() end)
    k.nadeln[n] = p
    return p
end
local function planKarte()   -- die Karte des Spiels aus 12 Bildern, Bosse mit Nummern
    local k, n = f.karte, 0
    etage = math.max(1, math.min(etage or 1, #d.etagen))
    local pfad = "Interface\\WorldMap\\" .. (d.bild or d.karte .. "\\" .. d.karte) .. (d.ebenen and d.ebenen[etage] or etage) .. "_"
    local da = d.karte ~= "" and (not GetFileIDFromPath or ruf(GetFileIDFromPath, pfad .. 1) ~= nil)
    k:Show(); k.leer:SetShown(not da)
    for i = 1, 12 do k.teile[i]:SetShown(da); if da then k.teile[i]:SetTexture(pfad .. i) end end
    for i, b in ipairs(d.bosse) do
        local e, x, y = b.pos:match("^(%d+),([%d.]+),([%d.]+)$")
        if da and tonumber(e) == etage then
            n = n + 1
            local p, t = k.nadeln[n] or nadel(n), tippBoss(b)
            if merk(d).lauf[b.nr] then p.innen:SetVertexColor(0.1, 0.4, 0.1) else p.innen:SetVertexColor(0.45, 0.05, 0.05) end
            p.text:SetText("|cffffffff" .. i .. "|r"); p:SetScript("OnEnter", function() t(p) end)
            p:ClearAllPoints(); p:SetPoint("CENTER", k, "TOPLEFT", tonumber(x) / 100 * k.b, -tonumber(y) / 100 * k.h); p:Show()
        end
    end
    for i = n + 1, #k.nadeln do k.nadeln[i]:Hide() end
    k.name:SetText(not da and "" or #d.etagen == 1 and "|cffffd100" .. d.etagen[1] .. "|r" or ("|cffffd100%s|r |cff9d9d9d(Karte %d von %d)|r"):format(d.etagen[etage] or "", etage, #d.etagen))
    k.vor:SetShown(etage < #d.etagen); k.zurueck:SetShown(etage > 1)
    return da
end
local function baue()
    f = CreateFrame("Frame", "QuestFensterDungeon", UIParent, "BackdropTemplate"); QF.Rahmen(f)
    f:SetSize(BR, 560); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true); f:EnableMouse(true); f:EnableMouseWheel(true); f:SetMovable(true); f:RegisterForDrag("LeftButton"); f:Hide()
    f:SetScript("OnDragStart", function() f:StartMoving() end)
    f:SetScript("OnDragStop", function()   -- den Platz merken
        f:StopMovingOrSizing()
        local p, _, q, x, y = ruf(f.GetPoint, f, 1)
        if p and x and y then QuestFensterDB = QuestFensterDB or {}; QuestFensterDB.dungeonPlatz = { p, q or p, x, y } end
    end)
    f:SetScript("OnMouseWheel", function(_, w) if reiter ~= "karte" then ab = (ab or 0) - w * 2; GameTooltip:Hide(); male() end end)
    f.zeilen, f.koepfe, f.reiter = {}, {}, {}
    f.kopf = schrift(f, 18, "TOPLEFT", 14, -13)
    f.info = schrift(f, 12, "TOPLEFT", 14, -38); f.info:SetWidth(BR - 28); f.info:SetWordWrap(true)
    f.stand = schrift(f, 13, "TOPRIGHT", -34, -17)
    f.zu = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.zu:SetSize(24, 24); f.zu:SetPoint("TOPRIGHT", -4, -4); f.zu:SetScript("OnClick", function() f:Hide() end)
    f.fluegel = {}
    for i = 1, 4 do   -- Dungeons mit Fluegeln: je Fluegel ein Knopf
        local b = CreateFrame("Button", nil, f, "BackdropTemplate"); QF.Rahmen(b); b:SetSize((BR - 33) / 4, 24); b:SetPoint("TOPLEFT", 12 + (i - 1) * ((BR - 33) / 4 + 3), -74)
        b.text = schrift(b, 12, "CENTER"); b:Hide(); f.fluegel[i] = b
        b:SetScript("OnClick", function() if b.x and b.x ~= d then d, ab, etage = b.x, 0, 1; GameTooltip:Hide(); male() end end)
    end
    local br = (BR - 24 - 9) / 4
    for i, r in ipairs(REITER) do
        local b = CreateFrame("Button", nil, f, "BackdropTemplate"); QF.Rahmen(b); b:SetSize(br, 26); b.links = 12 + (i - 1) * (br + 3)
        b.text = schrift(b, 13, "CENTER"); b:SetScript("OnClick", function() reiter = r[1]; ab = 0; male() end); f.reiter[i] = b
    end
    f.fuss = schrift(f, 12); f.fuss:SetWidth(BR - 28); f.fuss:SetWordWrap(true)
    f.weg = knopf(f, "Weg dorthin", 118, function()
        local o = f.ort
        if o then QF.SetzeZiel({ k = o.k, x = o.x, y = o.y, name = o.name, titel = o.titel, zusatz = o.zusatz }); if QF.ZeigeWeg then QF.ZeigeWeg() end end
    end)
    f.weg:SetPoint("BOTTOMLEFT", 12, 11)
    f.mitte = knopf(f, "", 190, function()
        if reiter == "quests" then teileAlle(d) elseif reiter == "beute" then alleTeile = not alleTeile; ab = 0; male() else neuerDurchgang(d) end
    end)
    f.mitte:SetPoint("BOTTOMRIGHT", -12, 11)
    local h = CreateFrame("Button", nil, f); f.schalter = h; h:SetSize(BR - 28, 18)
    h.kasten = h:CreateTexture(nil, "BACKGROUND"); h.kasten:SetTexture("Interface\\Buttons\\UI-CheckBox-Up"); h.kasten:SetSize(20, 20); h.kasten:SetPoint("LEFT")
    h.haken = h:CreateTexture(nil, "ARTWORK"); h.haken:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); h.haken:SetSize(20, 20); h.haken:SetPoint("LEFT")
    h.text = schrift(h, 12, "LEFT", 24, 0); 
    h:SetScript("OnClick", function() schalte(reiter == "quests" and "vorher" or "zaehler"); zeigeZaehler(); male() end)
    local k = CreateFrame("Frame", nil, f); f.karte = k
    k.b, k.h, k.teile, k.nadeln = BR - 24, (BR - 24) * 668 / 1002, {}, {}
    k:SetSize(k.b, k.h)
    local g = k.b / 1002
    for i = 1, 12 do   -- vier Spalten, drei Reihen zu 256 Punkten; rechts und unten ist Rand, der nicht dazugehoert
        local s, r = (i - 1) % 4, math.floor((i - 1) / 4)
        local w, hh = math.min(256, 1002 - s * 256), math.min(256, 668 - r * 256)
        local t = k:CreateTexture(nil, "ARTWORK"); t:SetSize(w * g, hh * g); t:SetTexCoord(0, w / 256, 0, hh / 256); t:SetPoint("TOPLEFT", s * 256 * g, -r * 256 * g); k.teile[i] = t
    end
    k.name = schrift(k, 13, "BOTTOM", k, "TOP", 0, 7)
    k.leer = schrift(k, 12, "TOPLEFT", 6, -20); k.leer:SetWidth(k.b - 12); k.leer:SetText("Für diesen Dungeon hat das Spiel keine Karte. Die Reihenfolge steht bei „Bosse“.")
    k.zurueck = knopf(k, "<", 28, function() etage = etage - 1; male() end); k.zurueck:SetPoint("BOTTOMLEFT", k, "TOPLEFT", 0, 3)
    k.vor = knopf(k, ">", 28, function() etage = etage + 1; male() end); k.vor:SetPoint("BOTTOMRIGHT", k, "TOPRIGHT", 0, 3)
    if UISpecialFrames then table.insert(UISpecialFrames, "QuestFensterDungeon") end   -- Esc schliesst
end
local function fussQuests()
    local r, fehlt = quests(d), 0
    for _, e in ipairs(r[2]) do if e.rang <= 2 then fehlt = fehlt + 1 end end
    local n, l = QF.QuestZahl and QF.QuestZahl() or 0, ruf(C_QuestLog.GetMaxNumQuestsCanAccept) or 40
    if #r[1] + #r[2] + #r[3] == 0 then return "Für deine Klasse und dein Volk gibt es hier keine Quests." end
    if fehlt == 0 then return "|cff40ff40Du hast alles, was du vor dem Dungeon annehmen kannst.|r" end
    if n >= l then return ("|cffff8855Dein Questbuch ist voll (%d von %d). Gib erst etwas ab, dann passen die fehlenden hinein.|r"):format(n, l) end
    return fehlt == 1 and "Hol dir noch 1 Quest, dann bist du bereit." or ("Hol dir noch %d Quests, dann bist du bereit."):format(fehlt)
end
local function fussBeute()
    local l, ja = beuteListe(d), 0
    for _, e in ipairs(l) do if merk(d).teile[e[1]] then ja = ja + 1 end end
    return ("Gesammelt: |cffffffff%d von %d|r%s"):format(ja, #l, (alleTeile and ", für alle Klassen." or ", nur was du tragen kannst.") .. ((f.besser or 0) > 0 and " |cff20ff00" .. f.besser .. " davon besser für dich, das Beste steht oben.|r" or ""))
end
function male()
    if not (f and d) then return end
    local farbe, wie = QF.DungeonFarbe(d)
    f.kopf:SetText("|cffffd100" .. d.name .. "|r")
    f.info:SetText(("|cffffffffGut mit Stufe %s%s.|r %s%s.|r\n|cffc8c0b0%s%d Spieler%s.|r"):format(d.von == d.bis and d.von or d.von .. " bis " .. d.bis, d.ab > 0 and ", hinein ab " .. d.ab or "", farbe, wie:sub(1, 1):upper() .. wie:sub(2), d.art and d.art .. ", " or "", d.leute, d.dauer ~= "" and ", dauert etwa " .. d.dauer or ""))
    local n, von = zaehle(d)
    f.stand:SetText(("|cff%s%d von %d besiegt|r"):format(n > 0 and "40ff40" or "c8c0b0", n, von))
    local fl = d.fluegel and fluegel(d) or {}
    local v = #fl > 0 and 28 or 0   -- so viel tiefer rutscht der Rest, wenn die Fluegel oben stehen
    for i, b in ipairs(f.fluegel) do
        local x = fl[i]
        b.x = x; b:SetShown(x ~= nil)
        if x then faerbe(b, x == d); b.text:SetText((x == d and "|cffffd100" or QF.DungeonFarbe(x)) .. x.fluegel .. "|r") end
    end
    f.karte:ClearAllPoints(); f.karte:SetPoint("TOPLEFT", 12, -134 - v)
    for i, r in ipairs(REITER) do f.reiter[i]:ClearAllPoints(); f.reiter[i]:SetPoint("TOPLEFT", f.reiter[i].links, -74 - v); faerbe(f.reiter[i], reiter == r[1]); f.reiter[i].text:SetText((reiter == r[1] and "|cffffd100" or "|cffc8c0b0") .. r[2] .. "|r") end
    for _, z in ipairs(f.zeilen) do z:Hide() end
    for _, t in ipairs(f.koepfe) do t:Hide() end
    f.karte:Hide(); f.laedt = false
    local y, fuss = -106 - v, nil
    if reiter == "karte" then
        local da = planKarte(); y = -134 - v - (da and f.karte.h or 50) - 6; fuss = da and "Die Zahlen sind die Reihenfolge der Bosse. Maus darauf zeigt Bild und Tipps." or ""
    else
        local plan = reiter == "bosse" and planBosse or reiter == "quests" and planQuests or planBeute
        local l, hoch, zahl = plan()
        local soll = math.max(0, math.min(ab or 0, #l - zahl))
        if soll ~= ab then ab = soll; l = plan() end
        local zn, kn = 0, 0
        for i = 1, zahl do
            local e = l[i + ab]
            if e and e.kopf then
                kn = kn + 1
                local t = f.koepfe[kn] or schrift(f, 13); f.koepfe[kn] = t
                t:ClearAllPoints(); t:SetPoint("TOPLEFT", 16, y - 5); t:SetText(e.kopf); t:Show(); y = y - 24
            elseif e then zn = zn + 1; y = y - setze(zn, e, y, hoch) - 3 end
        end
        fuss = reiter == "bosse" and table.concat(d.tipps, " ") or reiter == "quests" and fussQuests() or fussBeute()
        if #l > zahl then fuss = fuss .. ("  |cff9d9d9d(%d bis %d von %d, Mausrad rollt)|r"):format(ab + 1, math.min(#l, ab + zahl), #l) end
    end
    f.fuss:ClearAllPoints(); f.fuss:SetPoint("TOPLEFT", 14, y - 5); f.fuss:SetText("|cffc8c0b0" .. fuss .. "|r"); y = y - 5 - f.fuss:GetStringHeight()
    local schl = reiter == "bosse" and "zaehler" or reiter == "quests" and d.vorher and "vorher"
    f.schalter:SetShown(schl ~= nil and schl ~= false)
    if schl then
        f.schalter.text:SetText("|cffc8c0b0" .. (schl == "vorher" and "Vorbereitung für diesen Dungeon zeigen" or "Im Dungeon mitzählen und beim Betreten Bescheid sagen") .. "|r")
        f.schalter:ClearAllPoints(); f.schalter:SetPoint("TOPLEFT", 11, y - 6); f.schalter.haken:SetShown(an(schl)); y = y - 26
    end
    f.mitte:SetShown(reiter == "beute" or reiter == "quests" and IsInGroup() == true or reiter == "bosse" and n > 0)
    f.mitte:SetText(reiter == "quests" and teilText() or reiter == "beute" and (alleTeile and "Nur meine Klasse zeigen" or "Alle Teile zeigen") or "Neuer Durchgang")
    f.weg:SetShown(f.ort ~= nil)
    f:SetHeight(-y + 46)
end
function QF.ZeigeDungeon(x, ort)
    if not x then return end
    if InCombatLockdown() then sag("Die Dungeon-Infos gehen erst nach dem Kampf auf.") return end
    if not f then baue() end
    if f:IsShown() and (d == x or x.fluegel and d.ort == x.ort) then f:Hide() return end
    if d ~= x then d, reiter, ab, etage = x, "bosse", 0, 1 end
    f.ort = ort or QF.DungeonOrt and QF.DungeonOrt(x.ort) or nil
    local p = QuestFensterDB and QuestFensterDB.dungeonPlatz
    f:ClearAllPoints()
    if p then f:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else f:SetPoint("RIGHT", UIParent, "RIGHT", -90, 20) end
    if IsInGroup() then for _, e in ipairs(quests(x)[1]) do QF.FrageGruppe(e.q.id) end end
    f:Show(); besitz(); male()
end

-- Beim Betreten: ein kleiner Hinweis, der von selbst wieder geht ---------------------------------------------------
local hinweis
local function begruesse(x)
    if not an("zaehler") or InCombatLockdown() then return end
    if not hinweis then
        hinweis = CreateFrame("Button", "QuestFensterDungeonHinweis", UIParent, "BackdropTemplate"); QF.Rahmen(hinweis)
        hinweis:SetSize(300, 34); hinweis:SetPoint("TOP", 0, -110); hinweis:SetFrameStrata("MEDIUM"); hinweis.text = schrift(hinweis, 13, "CENTER")
        hinweis:SetScript("OnClick", function() hinweis:Hide(); QF.ZeigeDungeon(hinweis.d) end)
    end
    hinweis.d = x; hinweis.nr = (hinweis.nr or 0) + 1
    hinweis.text:SetText("|cffffd100Infos zu " .. (drin() and x.name or x.ort) .. "|r |cffc8c0b0(hier klicken)|r"); hinweis:Show()
    local nr = hinweis.nr
    C_Timer.After(12, function() if hinweis.nr == nr then hinweis:Hide() end end)
end
local e, zuletzt, ort, neuMalen = CreateFrame("Frame", "QuestFensterDungeonWache"), nil, nil, nil
for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "MINIMAP_ZONE_CHANGED", "ENCOUNTER_END", "BOSS_KILL", "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "BAG_UPDATE_DELAYED",
    "QUEST_LOG_UPDATE", "GET_ITEM_INFO_RECEIVED", "CHAT_MSG_SYSTEM", "ADDON_ACTION_FORBIDDEN", "ADDON_ACTION_BLOCKED" }) do pcall(e.RegisterEvent, e, n) end
local function spaeter()
    if not (f and f:IsShown()) or neuMalen then return end
    neuMalen = true
    C_Timer.After(0.5, function() neuMalen = nil; if f:IsShown() and not InCombatLockdown() then male() end end)
end
e:SetScript("OnEvent", function(_, ev, a, _, _, _, erfolg)
    if ev == "ENCOUNTER_END" then if ok(a) and ok(erfolg) == 1 then kampfEnde(a) end
    elseif ev == "BOSS_KILL" then if ok(a) then kampfEnde(a) end
    elseif ev == "PLAYER_TARGET_CHANGED" then
        local vor = hier
        sucheFluegel(); if hier ~= vor then zeigeZaehler() end
        if drin() then zielTot(); kennung() end
    elseif ev == "PLAYER_REGEN_DISABLED" then
        if hinweis then hinweis:Hide() end
        if frage then frage:Hide() end
    elseif ev == "PLAYER_REGEN_ENABLED" then
        zielTot(); zeigeZaehler(); besitz(); spaeter()
        if teil.wartet then teil.wartet = nil; teil.laeuft = true; naechste() end
        local x = drin(); if x then frageNeu(x) end
    elseif ev == "BAG_UPDATE_DELAYED" then if not InCombatLockdown() then besitz() end
    elseif ev == "QUEST_LOG_UPDATE" then spaeter()
    elseif ev == "GET_ITEM_INFO_RECEIVED" then if f and f.laedt then spaeter() end
    elseif ev == "CHAT_MSG_SYSTEM" then   -- "Gnomeregan wurde zurückgesetzt.": beim naechsten Betreten nachfragen
        local t, m = ok(a), type(INSTANCE_RESET_SUCCESS) == "string" and INSTANCE_RESET_SUCCESS:gsub("([%(%)%.%-%+%[%]%?%*%^%$])", "%%%1"):gsub("%%%%?s", "(.+)")
        local n = type(t) == "string" and m and t:match(m)
        if n then for _, x in ipairs(ALLE) do if x.name == n or x.ort == n or x.spiel == n then merk(x).neu = true end end end
    elseif ev == "ADDON_ACTION_FORBIDDEN" or ev == "ADDON_ACTION_BLOCKED" then
        if a == "Michikusa" and teil.laeuft then teil.einzeln = true; teil.laeuft = false; teil.i = math.max(0, teil.i - 1); spaeter() end
    else
        sucheFluegel()
        local x, erster = drin()
        local was = x and x.ort or erster and erster.ort
        if x == zuletzt and was == ort then return end
        local neu = was ~= ort   -- in einem anderen Fluegel weiterzaehlen, aber nur beim Betreten gruessen
        zuletzt, ort = x, was; zeigeZaehler()
        if neu and was then begruesse(x or nachOrt(was)) end
        if not x then return end
        local m = merk(x)
        if m.zeit and time() - m.zeit > 7200 then m.neu = true end   -- letzter Boss vor mehr als zwei Stunden
        C_Timer.After(3, function() if drin() == x then frageNeu(x) end end)
    end
end)
