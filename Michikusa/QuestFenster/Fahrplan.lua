if not MichikusaKern.an("QuestFenster") then return end -- Fahrplan: Wer am Hafen, am Zeppelinturm oder an der Tiefenbahn steht, sieht von selbst ein kleines Fenster: wohin es geht, wann das naechste
-- Schiff kommt oder abfaehrt und wie lange die Fahrt dauert (Wunsch vom 28.12.2026).
-- Schiffe, Zeppeline und Bahnen fahren nach dem Zaehler des Servers (Unixzeit in 32 Bit, Umlauf alle 49,7 Tage). Rundenzeiten und Halte:
-- Azeroth Tripview 1.16.3 von Cloverdev (GPL-3.0). Lage der Stege: Haltepunkte der Schiffe und Zeppeline auf ihren Fahrwegen (gemessen am 29.12.2026).
-- Gezeigt wird nur der Steg, an dem man steht oder auf den man zulaeuft; die anderen stehen klein darunter. Fenster und Rechnung: eigene Arbeit.
local QF = QuestFenster
local UMLAUF, BAHN = 4294967.296, 369   -- 369 = Tiefenbahn, die ist eine eigene Karte ohne Ortsangabe
-- Halte je Linie in Fahrtrichtung: Name, Ankunft, Abfahrt (Sekunden in der Runde), Karte, x, y (Hundertstel), Seite. q = so viele Sekunden kann es danebenliegen
local LINIEN = {
    { "Schiff", 329.31492, q = 4, { "Hafen von Menethil", 54.307, 114.307, 1437, 4.74, 63.76, "A" }, { "Theramore", 217.990, 277.990, 1445, 71.73, 56.66, "A" } },
    { "Schiff", 486.20714, q = 4, { "Hafen von Menethil", 43.526, 103.526, 1437, 4.49, 56.66, "A" }, { "Southshore", 245.665, 305.665, 1424, 50.67, 70.44, "A" }, { "Auberdine", 390.266, 450.266, 1439, 32.34, 44.13, "A" } },
    { "Schiff", 316.10283, q = 4, { "Rut'theran (Darnassus)", 42.033, 102.033, 1438, 54.81, 97.22, "A" }, { "Auberdine", 206.286, 266.286, 1439, 33.31, 39.82, "A" } },
    { "Schiff", 246.63489, q = 4, { "Auberdine", 34.394, 94.394, 1439, 30.53, 40.88, "A" }, { "Stormwind", 161.662, 221.662, 1453, 21.78, 56.86, "A" } },
    { "Schiff", 317.04420, q = 10, { "Festung Feathermoon", 287.040, 30.000, 1444, 31.01, 39.51, "A" }, { "Küste von Feralas", 90.108, 150.108, 1444, 43.13, 42.76, "A" } },
    { "Schiff", 350.82235, q = 4, { "Ratchet", 66.858, 126.858, 1413, 63.80, 38.75, "N" }, { "Booty Bay", 233.731, 293.731, 1434, 25.67, 73.08, "N" } },
    { "Schiff", 271.03630, q = 25, { "Steamwheedle (Tanaris)", 37.910, 97.910, 1446, 68.58, 22.99, "N" }, { "Flusslande", 174.382, 234.382, 2548, 80.60, 54.61, "N" } },
    { "Zeppelin", 356.28720, q = 10, { "Orgrimmar", 49.775, 109.775, 1411, 50.98, 13.91, "H" }, { "Undercity", 240.694, 300.694, 1420, 60.64, 58.93, "H" } },
    { "Zeppelin", 303.46620, q = 10, { "Grom'gol", 38.559, 98.559, 1434, 31.17, 30.45, "H" }, { "Orgrimmar", 203.577, 263.577, 1411, 50.47, 12.69, "H" } },
    { "Zeppelin", 335.29720, q = 10, { "Grom'gol", 53.877, 113.877, 1434, 31.48, 29.10, "H" }, { "Undercity", 233.155, 293.155, 1420, 61.92, 58.92, "H" } },
    { "Luftschiff", 358.81310, q = 25, { "Dalaran", 85.155, 145.155, 1416, 12.83, 51.17, "N" }, { "Insel Zephras", 252.768, 312.768, 2521, 65.84, 83.81, "N" } },
    { "Luftschiff", 346.75970, q = 25, { "Mulgore", 78.518, 138.518, 1412, 34.33, 26.05, "H" }, { "Insel Zephras", 241.910, 271.910, 2521, 57.78, 81.01, "H" } },
    { "Tiefenbahn", 143.33300, q = 2, { "Stormwind", 59.067, 71.167, 1453, 66.7, 33.2, "N" }, { "Ironforge", 129.800, 0.000, 1455, 84.1, 50.1, "N" } },   -- zwei Gleise
    { "Tiefenbahn", 143.33300, q = 2, { "Ironforge", 59.067, 71.167, 1455, 84.1, 50.1, "N" }, { "Stormwind", 129.800, 0.000, 1453, 66.7, 33.2, "N" } },
}
local HAFEN, HIER = 450, 45   -- so weit weg werden die anderen Stege desselben Hafens noch genannt; so nah heisst es "dieser Steg"
local WEITE = { Schiff = 160, Zeppelin = 110, Luftschiff = 130, Tiefenbahn = 70 }   -- Meter bis zum Steg oder Eingang
local f, zu, stadt
local mein, wahl, offen, ort, spur = nil, nil, nil, nil, {}   -- gezeigter Steg, von Hand gewaehlter Steg, Fenster zuletzt offen, Hafen, Entfernungen der letzten Sekunden
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b, c, d, e, g, h, i = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b, c, d, e, g, h, i end
end
local function an() local d = QuestFensterDB and QuestFensterDB.karte; return not (d and d.fahrplan == false) end
local sek, seit
local function uhr()   -- Serverzeit gibt es nur in ganzen Sekunden; dazwischen laeuft die eigene Uhr weiter
    local s = ruf(GetServerTime); if not s then return end
    if s ~= sek then sek, seit = s, GetTime() end
    return s + math.min(GetTime() - seit, 1)
end
function QF.Abfahrt(linie, halt, jetzt)   -- steht gerade hier?, Sekunden bis Ankunft (0, wenn da), Sekunden bis Abfahrt
    local t = (jetzt - math.floor((jetzt - 1) / UMLAUF) * UMLAUF) % linie[2]
    local h, runde = linie[halt + 2], linie[2]
    local steht, drin = (h[3] - h[2]) % runde, (t - h[2]) % runde
    if drin <= steht then return true, 0, steht - drin end
    local bis = (h[2] - t) % runde
    return false, bis, bis + steht
end
function QF.Anleger(k, x, y)   -- Steg an dieser Kartenstelle: genaue Lage und wohin es dort geht (Ziele.lua)
    local best, bd, nach, da = nil, nil, {}, {}
    for _, l in ipairs(LINIEN) do for i = 3, #l do
        local h = l[i]
        local d = h[4] == k and math.abs(h[5] / 100 - x) + math.abs(h[6] / 100 - y)
        if d and d < 0.03 and (not bd or d < bd) then best, bd = { art = l[1], x = h[5] / 100, y = h[6] / 100 }, d end
    end end
    if not best then return end
    for _, l in ipairs(LINIEN) do for i = 3, #l do
        local h = l[i]
        local gleich = h[4] == k and (h[5] / 100 == best.x and h[6] / 100 == best.y or l[1] == best.art and l[1] ~= "Schiff" and math.abs(h[5] / 100 - best.x) + math.abs(h[6] / 100 - best.y) < 0.03)   -- ein Turm hat zwei Seiten
        if gleich then for j = 3, #l do if j ~= i and not da[l[j][1]] then da[l[j][1]] = true; nach[#nach + 1] = l[j][1] end end end
    end end
    best.nach = table.concat(nach, " und ")
    return best
end
local function zeit(s) s = math.max(0, math.floor(s + 0.5)); return ("%d:%02d"):format(math.floor(s / 60), s % 60) end
local function halte(l) return #l - 2 end
local function hier()   -- Liste { Linie, Halt } der Stege in Reichweite, naechster zuerst
    local r = {}
    if select(8, ruf(GetInstanceInfo)) == BAHN then
        local a, b = ruf(UnitPosition, "player")   -- Ironforge liegt bei 0, Stormwind bei 2490
        local weit = type(a) == "number" and type(b) == "number" and math.max(math.abs(a), math.abs(b)) or nil
        local ende = weit and weit > 0 and (weit > 1250 and "Stormwind" or "Ironforge") or stadt
        for _, l in ipairs(LINIEN) do if l[1] == "Tiefenbahn" then for i = 1, 2 do if l[i + 2][1] == ende or ende == nil then r[#r + 1] = { l, i } end end end end
        return r, "bahn" .. tostring(ende), ende
    end
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    local p = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    if not p then return r end
    local hk, w = ruf(C_Map.GetWorldPosFromMapPos, karte, p)
    if not w then return r end
    if karte == 1455 then stadt = "Ironforge" elseif karte == 1453 then stadt = "Stormwind" end
    local seite = (ruf(UnitFactionGroup, "player") or ""):sub(1, 1)
    for _, l in ipairs(LINIEN) do
        for i = 1, halte(l) do
            local h = l[i + 2]
            if h[7] == "N" or h[7] == seite then
                if h.w == nil then local k, v = ruf(C_Map.GetWorldPosFromMapPos, h[4], CreateVector2D(h[5] / 100, h[6] / 100)); h.k, h.w = k, v or false end
                if h.w and h.k == hk then
                    local d = math.sqrt((h.w.x - w.x) ^ 2 + (h.w.y - w.y) ^ 2)
                    if d <= HAFEN then r[#r + 1] = { l, i, d = d, nord = h.w.x - w.x, west = h.w.y - w.y } end
                end
            end
        end
    end
    table.sort(r, function(a, b) return a.d < b.d end)
    if not r[1] or r[1].d > WEITE[r[1][1][1]] + (offen and 25 or 0) then return {} end   -- am Rand nicht auf und zu
    local art, l = r[1][1][1], {}
    for _, e in ipairs(r) do if e[1][1] == art and (art == "Schiff" or e.d <= WEITE[art] + 60) then l[#l + 1] = e end end
    return l, karte .. art
end
local function richtung(e)
    local ns, ow = math.abs(e.nord) > e.d * 0.38 and (e.nord > 0 and "Nord" or "Süd") or "", math.abs(e.west) > e.d * 0.38 and (e.west > 0 and "West" or "Ost") or ""
    return ns .. (ns ~= "" and ow:lower() or ow) .. "en"
end
local function schluessel(e) local h = e[1][e[2] + 2]; return h[4] .. ":" .. h[5] .. ":" .. h[6] end
local function naeher(e, m)   -- so viel naeher muss ein anderer Steg sein, bevor umgeschaltet wird; an Tuermen liegen die Seiten dicht beieinander
    return math.min(25, 0.3 * math.sqrt((e.nord - m.nord) ^ 2 + (e.west - m.west) ^ 2))
end
local function waehle(l)   -- welcher Steg? eigene Wahl, sonst der bisherige, bis ein anderer deutlich naeher ist oder man klar auf ihn zulaeuft
    local da, j = {}, GetTime(); for _, e in ipairs(l) do local k = schluessel(e); if not da[k] then da[k] = e end end
    while spur[1] and j - spur[1].t > 3 do table.remove(spur, 1) end
    local alt = spur[1]; local d = {}; for k, e in pairs(da) do d[k] = e.d end spur[#spur + 1] = { t = j, d = d }
    if wahl and da[wahl] then mein = wahl return da[wahl], da end
    local m = mein and da[mein]; if not m then mein = schluessel(l[1]) return l[1], da end
    local function zu_(k) return alt and alt.d[k] and alt.d[k] - d[k] or 0 end   -- Meter, um die man ihm in den letzten Sekunden naeher kam
    for _, e in ipairs(l) do
        local k = schluessel(e)
        if k ~= mein and (m.d - e.d > naeher(e, m) or l[1][1][1] == "Schiff" and zu_(k) >= 10 and zu_(k) - zu_(mein) >= 6 and e.d - m.d < 20) then mein, m = k, e end
    end
    return m, da
end
local function ziele(e)   -- Namen der Halte in Fahrtreihenfolge
    local r, li = {}, e[1]; for s = 1, halte(li) - 1 do r[s] = li[(e[2] - 1 + s) % halte(li) + 3] end return r
end
local function passt(da)   -- Ziel oder markierte Quest: der einzige Steg, dessen Schiff dorthin faehrt
    local z = QF.Ziel and QF.Ziel()
    if z and z.steg then for k, e in pairs(da) do local h = e[1][e[2] + 2]; if h[4] == z.k and math.abs(h[5] / 100 - z.x) + math.abs(h[6] / 100 - z.y) < 0.006 then return k end end return end
    local k = z and z.k or not z and QF.AktiveQuest and QF.AktiveQuest() and ruf(GetQuestUiMapID, QF.AktiveQuest())
    if not k or k == 0 or k == ruf(C_Map.GetBestMapForUnit, "player") then return end
    local eins, n = nil, 0
    for s, e in pairs(da) do for _, h in ipairs(ziele(e)) do if h[4] == k then eins, n = s, n + 1 end end end
    if n == 1 then return eins elseif n > 1 then return end
    local kont = ruf(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(0.5, 0.5)); if not kont then return end
    for s, e in pairs(da) do
        if e[1][e[2] + 2].k == kont then return end   -- kein Schiff noetig
        for _, h in ipairs(ziele(e)) do if h.k == nil then h.k = ruf(C_Map.GetWorldPosFromMapPos, h[4], CreateVector2D(h[5] / 100, h[6] / 100)) or false end if h.k == kont then eins, n = s, n + 1 break end end
    end
    return n == 1 and eins or nil
end
local function baue()
    f = CreateFrame("Frame", "QuestFensterFahrplan", UIParent, "BackdropTemplate"); f:Hide()
    f:SetSize(400, 60); f:SetFrameStrata("MEDIUM"); f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
    local o = QuestFensterDB and QuestFensterDB.fahrplanOrt
    if type(o) == "table" and o[1] then f:SetPoint(o[1], UIParent, o[2], o[3], o[4]) else f:SetPoint("TOP", UIParent, "TOP", 0, -120) end
    f:SetScript("OnDragStart", function() f:StartMoving() end)
    f:SetScript("OnDragStop", function()
        f:StopMovingOrSizing(); local a, _, b, x, y = f:GetPoint()
        QuestFensterDB = QuestFensterDB or {}; if a then QuestFensterDB.fahrplanOrt = { a, b, x, y } end
    end)
    f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    f:SetBackdropColor(0.05, 0.05, 0.08, 0.92); f:SetBackdropBorderColor(0.6, 0.5, 0.35, 1)
    f.kopf = f:CreateFontString(nil, "OVERLAY"); f.kopf:SetFont(STANDARD_TEXT_FONT, 14, ""); f.kopf:SetPoint("TOPLEFT", 12, -10)
    local x = CreateFrame("Button", nil, f, "UIPanelCloseButton"); x:SetSize(22, 22); x:SetPoint("TOPRIGHT", -2, -2); f.x = x
    f.zeilen = {}
end
local function zeile(i)
    if not f.zeilen[i] then local t = f:CreateFontString(nil, "OVERLAY"); t:SetFont(STANDARD_TEXT_FONT, 13, ""); t:SetJustifyH("LEFT"); t:SetWordWrap(false); f.zeilen[i] = t
        local b = CreateFrame("Button", nil, f); b:SetPoint("TOPLEFT", t, "TOPLEFT", -2, 2); b:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", 0, -2); b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD"); t.b = b   -- Klick auf den Steg: der Pfeil fuehrt hin; Klick auf "Anderer Steg": umschalten
        b:SetScript("OnClick", function() if b.wechsel then wahl = b.wechsel; QF.FahrplanTakt() return end local h = b.steg; if h and QF.SetzeZiel then QF.SetzeZiel({ k = h[4], x = h[5] / 100, y = h[6] / 100, name = "Anleger nach " .. b.nach, titel = "", zusatz = "", steg = true }) end end)
    end
    return f.zeilen[i]
end
local takt
function QF.FahrplanTakt() takt() end
function takt()
    if UnitOnTaxi and ruf(UnitOnTaxi, "player") then if f then f:Hide() end return end   -- im Flug kann niemand einsteigen, und dort steht das Kaestchen mit der Flugzeit
    local jetzt, l, wo, ende
    if an() then l, wo, ende = hier() end
    if l and #l > 0 then jetzt = uhr() end
    if not jetzt then zu, mein, wahl, offen, ort, spur = nil, nil, nil, nil, nil, {}; if f then f:Hide() end return end
    if ort ~= wo then ort, mein, wahl, spur = wo, nil, nil, {} end offen = true
    if zu == wo then return end   -- weggeklickt: erst am naechsten Ort wieder
    if not f then baue() end
    f.x:SetScript("OnClick", function() zu = wo; f:Hide() end)
    local n, ungenau, erste, nBahn, e_ = 0, 0, l[1][1][1], 0, nil
    local tief = 10 + math.max(f.kopf:GetStringHeight() or 0, 14) + 4   -- Unterkante des Geschriebenen: aus der echten Hoehe, damit auch eine groessere Schrift hineinpasst
    local function schreib(t, steg, nach, wechsel)
        n = n + 1; local z = zeile(n); z:SetFont(STANDARD_TEXT_FONT, wechsel and 11 or 13, ""); z:SetText(t); z:Show()
        z:ClearAllPoints(); z:SetPoint("TOPLEFT", 12, -tief); z:SetPoint("RIGHT", -10, 0); tief = tief + math.max(z:GetStringHeight() or 0, wechsel and 11 or 13) + 4
        z.b.steg, z.b.nach, z.b.wechsel = steg, nach, wechsel; z.b:SetShown(steg ~= nil or wechsel ~= nil)
    end
    f.kopf:SetText("|cffffd100" .. (erste == "Tiefenbahn" and "Tiefenbahn" or erste == "Schiff" and "Schiffe" or erste == "Zeppelin" and "Zeppeline" or "Luftschiffe") .. "|r")
    if erste == "Tiefenbahn" then   -- zwei Gleise: was zuerst faehrt, steht oben
        for _, e in ipairs(l) do local _, _, ab = QF.Abfahrt(e[1], e[2], jetzt); e.ab = ab end
        table.sort(l, function(a, b) return a.ab < b.ab end)
    end
    local alle, da_, passend = l, nil, nil
    if erste ~= "Tiefenbahn" then
        local m; m, da_ = waehle(l); passend = passt(da_)
        l = {}; for _, e in ipairs(alle) do if schluessel(e) == schluessel(m) then l[#l + 1] = e end end
    end
    for _, e in ipairs(l) do
        local li, i = e[1], e[2]
        local da, an_, ab = QF.Abfahrt(li, i, jetzt)
        local nach = {}
        for s = 1, halte(li) - 1 do nach[s] = li[(i - 1 + s) % halte(li) + 3] end
        local ich, dann = li[i + 2], nach[1]
        local dauer = (dann[2] - ich[3]) % li[2]
        ungenau = math.max(ungenau, li.q)
        local bahn = li[1] == "Tiefenbahn"
        if bahn then nBahn = nBahn + 1 end
        if not bahn then   -- welcher Steg ist das?
            local neu = not e_ or e_[5] ~= ich[5] or e_[6] ~= ich[6]; e_ = ich
            if neu then
                local wort = li[1] == "Schiff" and "Steg" or "Turm"
                schreib(e.d <= HIER and "|cff40ff40" .. (wort == "Steg" and "Dieser Steg" or "Diese Seite des Turms") .. " hier:|r" or "|cffffa040" .. (wort == "Steg" and "Steg" or "Turmseite") .. " im " .. richtung(e) .. ", " .. math.floor(e.d / 10 + 0.5) * 10 .. " m:|r", ich, dann[1])
            end
        end
        if not bahn or nBahn == 1 or ende == nil and stadt == nil then
            schreib("|cffffffffNach " .. dann[1] .. "|r" .. (nach[2] and "|cffb0b0b0, dann " .. nach[2][1] .. "|r" or "") .. "  |cff80c8ffFahrzeit " .. zeit(dauer) .. "|r")
        end
        schreib(da and "   |cff40ff40Steht " .. (e.d and e.d > HIER and "dort" or "hier") .. ", fährt ab in " .. zeit(ab) .. "|r" or "   |cffffd100" .. (bahn and nBahn > 1 and "Danach: k" or "K") .. "ommt in " .. zeit(an_) .. "|r|cffb0b0b0, Abfahrt in " .. zeit(ab) .. "|r")
    end
    if da_ then
        local wort = erste == "Schiff" and "Steg" or "Seite"
        if passend == mein then schreib("|cff40ff40Passt zu deinem Ziel.|r") end
        for _, e in ipairs(alle) do
            local k = schluessel(e)
            if k ~= mein and da_[k] == e then
                local r = {}; for _, h in ipairs(ziele(e)) do r[#r + 1] = h[1] end
                schreib((passend == k and "|cff40ff40Für dein Ziel: |r" or "") .. "|cffffa040" .. (wort == "Steg" and "Anderer Steg" or "Andere Seite") .. " im " .. richtung(e) .. ": |r|cffd0d0d0" .. table.concat(r, ", dann ") .. "|r", nil, nil, k)
            end
        end
    end
    if ungenau >= 10 then schreib("|cff9d9d9dUngefähr, bis zu " .. ungenau .. " Sekunden daneben|r") end
    for i = n + 1, #f.zeilen do f.zeilen[i]:Hide(); f.zeilen[i].b:Hide() end
    f:SetHeight(tief + 8); f:Show()
    local fremd = OneForAllDockTimer   -- dasselbe Fenster von OneForAll nicht noch einmal
    if fremd and fremd:GetAlpha() > 0 then fremd:SetAlpha(0); fremd:EnableMouse(false) end
end
C_Timer.NewTicker(0.5, takt)
function QF.Ueberfahrt(von, nach, kontinent)   -- Fahrt vom Kontinent "von" nach "nach" fuer die eigene Seite: Art, Abfahrtsort, Ziel. Naechster Anleger zuerst, soweit bekannt
    local seite, best, bd = (ruf(UnitFactionGroup, "player") or ""):sub(1, 1), nil, nil
    local karte = ruf(C_Map.GetBestMapForUnit, "player"); local p = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player"); local hk, w; if p then hk, w = ruf(C_Map.GetWorldPosFromMapPos, karte, p) end
    for _, l in ipairs(LINIEN) do if l[1] ~= "Tiefenbahn" then for i = 1, #l - 2 do
        local h = l[i + 2]
        if (h[7] == "N" or h[7] == seite) and kontinent(h[4]) == von then for j = 1, #l - 3 do
            local z = l[(i - 1 + j) % (#l - 2) + 3]
            if kontinent(z[4]) == nach then
                local k, v = ruf(C_Map.GetWorldPosFromMapPos, h[4], CreateVector2D(h[5] / 100, h[6] / 100)); local d = w and v and k == hk and math.sqrt((v.x - w.x) ^ 2 + (v.y - w.y) ^ 2) or 1e9
                if not best or d < bd then best, bd = { l[1], h[1], z[1] }, d end
                break
            end
        end end
    end end end
    if best then return best[1], best[2], best[3] end
end
