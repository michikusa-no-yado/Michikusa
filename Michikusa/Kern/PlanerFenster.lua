-- Michikusa: Fenster des Planers (Monatskalender, Liste, Termin, Anlegen). Die Daten kommen aus Planer.lua, gesendet wird in PlanerNetz.lua.
local K = MichikusaKern
local P = K.planer
local GOLD, HELL, GRAU = K.GOLD, { 0.96, 0.92, 0.84 }, { 0.66, 0.62, 0.55 }
P.FARBE = { gilde = { 0.95, 0.76, 0.30 }, gruppe = { 0.42, 0.68, 1.00 }, welt = { 0.42, 0.86, 0.48 } }
P.NAME = { gilde = "Gilde", gruppe = "Geschlossene Gruppe", welt = "Freie Spielwelt" }
local FARBE, NAME = P.FARBE, P.NAME
local MONAT = { "Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember" }
local TAG = { "Mo", "Di", "Mi", "Do", "Fr", "Sa", "So" }
local TAGLANG = { "Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag" }
local ROLLE = { { "T", "Tank", { 0, 0.2617, 0.2617, 0.5234 } }, { "H", "Heilung", { 0.2617, 0.5234, 0, 0.2617 } }, { "S", "Schaden", { 0.2617, 0.5234, 0.2617, 0.5234 } } }
P.ROLLE = ROLLE
local s = {}   -- Teile der Seite
local monat, jahr, ansicht, offen, entwurf
local function text(e, v, r, w) local t = K.schrift(e, v, r); if w then t:SetWidth(w) end return t end
local function klassenFarbe(k) local c = k and RAID_CLASS_COLORS and RAID_CLASS_COLORS[k]; if c then return c.r, c.g, c.b end return HELL[1], HELL[2], HELL[3] end
local function kasten(e, a) local f = CreateFrame("Frame", nil, e, "BackdropTemplate"); f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); f:SetBackdropColor(0.09, 0.075, 0.05, a or 0.9); f:SetBackdropBorderColor(0.45, 0.35, 0.16, 0.9) return f end
function P.uhr(z, lang)   -- "Fr 1.1., 20:00 Uhr" in deiner Ortszeit; lang: mit Wochentag ausgeschrieben
    local d = date("*t", z)
    if lang then return ("%s, %d. %s %d, %02d:%02d Uhr"):format(TAGLANG[d.wday], d.day, MONAT[d.month], d.year, d.hour, d.min) end
    return ("%s %d.%d., %02d:%02d"):format(TAG[(d.wday + 5) % 7 + 1], d.day, d.month, d.hour, d.min)
end
local function kurz(t) local a = P.ART[t.art] return (t.ort ~= "" and t.ort) or a[1] end
local function zahl(t) local z = P.stand(t); return z.dabei, z.plaetze end

-- Kalender ------------------------------------------------------------------------------------------------------------------
local function baueKalender(r)
    local k = CreateFrame("Frame", nil, r); k:SetAllPoints(); s.kalender = k
    s.chips, s.legendeBis = {}, 0
    for i, a in ipairs({ "gilde", "gruppe", "welt" }) do
        local b = CreateFrame("Button", nil, k); b:SetPoint("TOPLEFT", s.legendeBis or 0, 0)
        b.p = b:CreateTexture(nil, "ARTWORK"); b.p:SetTexture("Interface\\Buttons\\WHITE8X8"); b.p:SetSize(11, 11); b.p:SetPoint("LEFT", 4, 0); b.p:SetVertexColor(FARBE[a][1], FARBE[a][2], FARBE[a][3])
        b.t = text(b, "GameFontHighlightSmall", HELL); b.t:SetPoint("LEFT", 21, 0); b.t:SetText(NAME[a]); b:SetSize(math.ceil((b.t:GetStringWidth() or 90) + 29), 22); s.legendeBis = (s.legendeBis or 0) + b:GetWidth() + 2   -- so breit, wie das Wort im Spiel wirklich ist
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        b:SetScript("OnClick", function() local d = P.db(); d.ohne = d.ohne or {}; d.ohne[a] = not d.ohne[a] or nil; K.neu() end); s.chips[a] = b
    end
    s.neu = K.knopf(k, "Neuer Termin", 130, 24, function() P.neuerTermin() end); s.neu:SetPoint("TOPRIGHT", 0, 1)
    s.gruppenK = K.knopf(k, "Gruppen", 100, 24, function() ansicht = "gruppen"; K.neu() end); s.gruppenK:SetPoint("TOPRIGHT", -136, 1)
    s.zurueckM = K.knopf(k, "<", 26, 22, function() monat = monat - 1; if monat < 1 then monat, jahr = 12, jahr - 1 end K.neu() end); s.zurueckM:SetPoint("TOPLEFT", 0, -30)
    s.monat = text(k, "GameFontNormalLarge", GOLD, 330); s.monat:SetPoint("TOPLEFT", 40, -33); s.monat:SetJustifyH("CENTER")
    s.vorM = K.knopf(k, ">", 26, 22, function() monat = monat + 1; if monat > 12 then monat, jahr = 1, jahr + 1 end K.neu() end); s.vorM:SetPoint("TOPLEFT", 384, -30)
    for i, t in ipairs(TAG) do local w = text(k, "GameFontHighlightSmall", i > 5 and GOLD or GRAU, 56); w:SetPoint("TOPLEFT", (i - 1) * 59, -59); w:SetJustifyH("CENTER"); w:SetText(t) end
    s.zellen = {}
    for i = 1, 42 do
        local z = CreateFrame("Button", nil, k, "BackdropTemplate"); z:SetSize(57, 54); z:SetPoint("TOPLEFT", ((i - 1) % 7) * 59, -75 - math.floor((i - 1) / 7) * 56)
        z:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
        z.t = text(z, "GameFontHighlightSmall", HELL); z.t:SetPoint("TOPLEFT", 5, -4)
        z.e = {}
        for n = 1, 2 do
            local e = z:CreateTexture(nil, "ARTWORK"); e:SetTexture("Interface\\Buttons\\WHITE8X8"); e:SetSize(3, 12); e:SetPoint("TOPLEFT", 4, -20 - (n - 1) * 15)
            local t = text(z, "GameFontHighlightSmall", HELL, 45); t:SetFont(STANDARD_TEXT_FONT, 9, ""); t:SetPoint("TOPLEFT", 10, -20 - (n - 1) * 15); t:SetWordWrap(false); z.e[n] = { e, t }
        end
        z.mehr = text(z, "GameFontHighlightSmall", GRAU); z.mehr:SetFont(STANDARD_TEXT_FONT, 9, ""); z.mehr:SetPoint("TOPRIGHT", -4, -5)
        z:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        z:SetScript("OnClick", function() if z.liste and #z.liste == 1 then P.zeigeTermin(z.liste[1]) elseif z.liste and #z.liste > 1 then s.nurTag = z.anfang; K.neu() else P.neuerTermin(z.anfang) end end)
        z:SetScript("OnEnter", function()
            GameTooltip:SetOwner(z, "ANCHOR_RIGHT"); GameTooltip:AddLine(P.uhr(z.anfang, true):gsub(", %d%d:%d%d Uhr", ""), GOLD[1], GOLD[2], GOLD[3])
            for _, t in ipairs(z.liste or {}) do local f, a, b = FARBE[t.sicht], zahl(t); GameTooltip:AddDoubleLine(P.uhr(t.beginn):match("%d+:%d+") .. "  " .. (t.titel ~= "" and t.titel or kurz(t)), a .. "/" .. b, f[1], f[2], f[3], 1, 1, 1); if t.titel ~= "" and t.ort ~= "" then GameTooltip:AddLine("        " .. t.ort, 0.7, 0.66, 0.58) end end
            if #(z.liste or {}) == 0 then GameTooltip:AddLine("|cffffd166Klick:|r Termin für diesen Tag anlegen", 1, 1, 1) end
            GameTooltip:Show()
        end)
        z:SetScript("OnLeave", function() GameTooltip:Hide() end)
        s.zellen[i] = z
    end
    -- rechts: die naechsten Termine
    local l = kasten(k, 0.75); l:SetPoint("TOPLEFT", 426, -30); l:SetSize(268, 380)
    s.listeKopf = text(l, "GameFontNormal", GOLD); s.listeKopf:SetPoint("TOPLEFT", 12, -11)
    s.alleTage = K.knopf(l, "Alle", 54, 20, function() s.nurTag = nil; K.neu() end); s.alleTage:SetPoint("TOPRIGHT", -8, -7)
    s.reihen = {}
    for i = 1, 6 do
        local r2 = CreateFrame("Button", nil, l); r2:SetSize(252, 55); r2:SetPoint("TOPLEFT", 8, -34 - (i - 1) * 56)
        r2:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        r2.f = r2:CreateTexture(nil, "ARTWORK"); r2.f:SetTexture("Interface\\Buttons\\WHITE8X8"); r2.f:SetSize(4, 45); r2.f:SetPoint("TOPLEFT", 2, -4)
        r2.n = text(r2, "GameFontHighlight", HELL, 176); r2.n:SetPoint("TOPLEFT", 14, -5); r2.n:SetWordWrap(false)
        r2.z = text(r2, "GameFontHighlightSmall", GRAU, 176); r2.z:SetPoint("TOPLEFT", 14, -21); r2.z:SetWordWrap(false)
        r2.s = text(r2, "GameFontHighlightSmall", GRAU, 230); r2.s:SetPoint("TOPLEFT", 14, -36); r2.s:SetWordWrap(false)
        r2.p = text(r2, "GameFontNormal", HELL, 50); r2.p:SetPoint("TOPRIGHT", -8, -6); r2.p:SetJustifyH("RIGHT")
        r2:SetScript("OnClick", function() if r2.termin then P.zeigeTermin(r2.termin) end end); s.reihen[i] = r2
    end
    s.leer = text(l, "GameFontHighlightSmall", GRAU, 236); s.leer:SetPoint("TOPLEFT", 14, -44); s.leer:SetWordWrap(true)
    s.suchtK = K.knopf(k, "Gerade gesucht", 150, 22, function() s.gesucht = not s.gesucht or nil; K.neu() end); s.suchtK:SetPoint("TOPLEFT", 426, 1)
    s.fuss = text(k, "GameFontDisableSmall", nil, 690); s.fuss:SetPoint("TOPLEFT", 0, -418); s.fuss:SetWordWrap(true)
end
local WAHL = { ja = "Du bist dabei", vielleicht = "Du kommst vielleicht", nein = "Du kannst nicht" }
local function zeichneKalender()
    local jetzt = GetServerTime(); local h = date("*t", jetzt)
    if not monat then monat, jahr = h.month, h.year end
    s.monat:SetText(MONAT[monat] .. " " .. jahr)
    local ohne = P.db().ohne or {}
    for a, b in pairs(s.chips) do b:SetAlpha(ohne[a] and 0.35 or 1) end
    local tage = {}
    local alle = P.liste(); for _, x in ipairs(P.spielkalender and P.spielkalender.termine(jahr, monat) or {}) do alle[#alle + 1] = x end table.sort(alle, function(a, b) return a.beginn < b.beginn end)
    local treffer = P.suche and P.suche.treffer or {}; if #treffer == 0 then s.gesucht = nil end s.suchtK:SetShown(#treffer > 0); s.suchtK:SetText(s.gesucht and "Nächste Termine" or "Gerade gesucht: " .. #treffer)
    for _, t in ipairs(alle) do if not ohne[t.sicht] then local d = date("*t", t.beginn); local k = d.year * 10000 + d.month * 100 + d.day; tage[k] = tage[k] or {}; table.insert(tage[k], t) end end
    local erster = date("*t", time({ year = jahr, month = monat, day = 1, hour = 12 })); local versatz = (erster.wday + 5) % 7
    for i, z in ipairs(s.zellen) do
        local a = time({ year = jahr, month = monat, day = i - versatz, hour = 12 }); local d = date("*t", a); local da = d.month == monat; local heute = d.year == h.year and d.yday == h.yday
        z.anfang = time({ year = d.year, month = d.month, day = d.day, hour = 0 }); z.liste = tage[d.year * 10000 + d.month * 100 + d.day] or {}
        z.t:SetText(d.day); z.t:SetTextColor(heute and 1 or HELL[1], heute and 0.85 or HELL[2], heute and 0.4 or HELL[3]); z:SetAlpha(da and 1 or 0.35)
        z:SetBackdropColor(heute and 0.20 or 0.10, heute and 0.15 or 0.085, heute and 0.05 or 0.055, 0.95)
        if heute then z:SetBackdropBorderColor(0.95, 0.76, 0.30, 1) else z:SetBackdropBorderColor(0.30, 0.24, 0.12, 0.8) end
        for n = 1, 2 do
            local t, e = z.liste[n], z.e[n]; e[1]:SetShown(t ~= nil); e[2]:SetShown(t ~= nil)
            if t then local f = FARBE[t.sicht]; e[1]:SetVertexColor(f[1], f[2], f[3]); e[2]:SetText(kurz(t)); e[2]:SetTextColor(f[1], f[2], f[3]) end
        end
        z.mehr:SetText(#z.liste > 2 and "+" .. (#z.liste - 2) or "")
        z:SetShown(i <= 35 or versatz + 28 >= 35)
    end
    local naechste = {}
    for _, t in ipairs(alle) do if not ohne[t.sicht] and (s.nurTag and t.beginn >= s.nurTag and t.beginn < s.nurTag + 86400 or not s.nurTag and t.beginn > jetzt - 7200) then naechste[#naechste + 1] = t end end
    s.listeKopf:SetText(s.gesucht and "Gerade gesucht" or s.nurTag and P.uhr(s.nurTag):match("^(.-),") or "Nächste Termine"); s.alleTage:SetShown(s.nurTag ~= nil and not s.gesucht)
    for i, r in ipairs(s.reihen) do
        local t = naechste[i]; local g = s.gesucht and treffer[i]; r.termin = not s.gesucht and t or nil; if s.gesucht then t = nil end r:SetShown(t ~= nil or g ~= nil and g ~= false)
        if g then r.f:SetVertexColor(FARBE.welt[1], FARBE.welt[2], FARBE.welt[3]); r.n:SetText(g.ort); r.z:SetText("Stufe " .. g.von .. " bis " .. g.bis); r.p:SetText(g.n .. "/" .. g.max); r.p:SetTextColor(0.5, 0.9, 0.5); r.s:SetText("Gruppe von " .. g.wer); r.s:SetTextColor(GRAU[1], GRAU[2], GRAU[3])
        elseif t and t.spiel then r.f:SetVertexColor(FARBE.gilde[1], FARBE.gilde[2], FARBE.gilde[3]); r.n:SetText(t.titel); r.z:SetText(P.uhr(t.beginn) .. " Uhr"); r.p:SetText(""); r.s:SetText("Aus dem Kalender des Spiels"); r.s:SetTextColor(GRAU[1], GRAU[2], GRAU[3])
        elseif t then
            local f, a, b = FARBE[t.sicht], zahl(t); r.f:SetVertexColor(f[1], f[2], f[3]); r.n:SetText(t.titel ~= "" and t.titel or kurz(t)); r.z:SetText(P.uhr(t.beginn) .. " Uhr"); r.p:SetText(a .. "/" .. b); local voll = a >= b; r.p:SetTextColor(voll and 1 or 0.5, voll and 0.82 or 0.9, voll and 0.3 or 0.5)
            local ich = t.zusagen[P.ich()]; r.s:SetText(ich and WAHL[ich.a] or P.raumName(t)); if ich and ich.a == "ja" then r.s:SetTextColor(0.5, 0.9, 0.5) else r.s:SetTextColor(GRAU[1], GRAU[2], GRAU[3]) end
        end
    end
    s.leer:SetText(#naechste == 0 and not s.gesucht and "Noch nichts geplant. Klick auf „Neuer Termin“ oder auf einen Tag im Kalender." or "")
    s.fuss:SetText(s.gesucht and "Das sind die Treffer deiner letzten Suche im Fenster des Spiels, die zu deiner Stufe passen. Anmelden kannst du dich dort." or "Termine wandern nur zwischen Spielern, die dieses Addon haben, und erst, wenn jemand mit dem neuesten Stand gleichzeitig online ist.")
end

-- Ein Termin ------------------------------------------------------------------------------------------------------------------
local function baueTermin(r)
    local k = CreateFrame("Frame", nil, r); k:SetAllPoints(); s.termin = k
    k.f = k:CreateTexture(nil, "ARTWORK"); k.f:SetTexture("Interface\\Buttons\\WHITE8X8"); k.f:SetSize(5, 74); k.f:SetPoint("TOPLEFT", 0, -2)
    k.n = text(k, "GameFontNormalLarge", GOLD, 540); k.n:SetPoint("TOPLEFT", 16, 0); k.n:SetWordWrap(false)
    k.z = text(k, "GameFontHighlight", HELL, 660); k.z:SetPoint("TOPLEFT", 16, -24)
    k.o = text(k, "GameFontHighlightSmall", GRAU, 660); k.o:SetPoint("TOPLEFT", 16, -43); k.o:SetWordWrap(false)
    k.v = text(k, "GameFontHighlightSmall", GRAU, 660); k.v:SetPoint("TOPLEFT", 16, -60); k.v:SetWordWrap(false)
    k.notiz = text(k, "GameFontHighlight", HELL, 660); k.notiz:SetPoint("TOPLEFT", 16, -82); k.notiz:SetWordWrap(true)
    k.spalten = {}
    for i, ro in ipairs(ROLLE) do
        local c = kasten(k, 0.8); c:SetSize(226, 170); c:SetPoint("TOPLEFT", (i - 1) * 234, -118)
        c.i = c:CreateTexture(nil, "ARTWORK"); c.i:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-ROLES"); c.i:SetSize(28, 28); c.i:SetPoint("TOPLEFT", 8, -7); c.i:SetTexCoord(ro[3][1], ro[3][2], ro[3][3], ro[3][4])
        c.n = text(c, "GameFontNormal", GOLD); c.n:SetPoint("TOPLEFT", 42, -14); c.n:SetText(ro[2])
        c.p = text(c, "GameFontHighlight", HELL, 60); c.p:SetPoint("TOPRIGHT", -12, -14); c.p:SetJustifyH("RIGHT")
        c.l = {}
        for n = 1, 6 do local t = text(c, "GameFontHighlight", HELL, 200); t:SetPoint("TOPLEFT", 14, -42 - (n - 1) * 20); t:SetWordWrap(false); c.l[n] = t end
        k.spalten[ro[1]] = c
    end
    k.rest = text(k, "GameFontHighlightSmall", GRAU, 690); k.rest:SetPoint("TOPLEFT", 4, -296); k.rest:SetWordWrap(true)
    -- eigene Antwort
    k.frage = text(k, "GameFontNormal", GOLD); k.frage:SetPoint("TOPLEFT", 4, -334); k.frage:SetText("Kommst du mit?")
    k.rolle = {}
    for i, ro in ipairs(ROLLE) do
        local b = CreateFrame("CheckButton", nil, k, "UICheckButtonTemplate"); b:SetSize(24, 24); b:SetPoint("TOPLEFT", 130 + (i - 1) * 104, -328)
        b.t = text(b, "GameFontHighlightSmall", HELL); b.t:SetPoint("LEFT", b, "RIGHT", 2, 0); b.t:SetText(ro[2]); b:SetScript("OnClick", function() P.meineRolle(ro[1]); K.neu() end); k.rolle[ro[1]] = b
    end
    k.ja = K.knopf(k, "Dabei", 130, 26, function() P.antworte(offen, "ja"); K.neu() end); k.ja:SetPoint("TOPLEFT", 0, -358)
    k.viel = K.knopf(k, "Vielleicht", 130, 26, function() P.antworte(offen, "vielleicht"); K.neu() end); k.viel:SetPoint("TOPLEFT", 136, -358)
    k.nein = K.knopf(k, "Kann nicht", 130, 26, function() P.antworte(offen, "nein"); K.neu() end); k.nein:SetPoint("TOPLEFT", 272, -358)
    k.meine = text(k, "GameFontHighlight", { 0.5, 0.9, 0.5 }, 122); k.meine:SetPoint("TOPLEFT", 410, -364)
    k.strich = k:CreateTexture(nil, "ARTWORK"); k.strich:SetTexture(K.BILDER .. "linie"); k.strich:SetSize(690, 12); k.strich:SetPoint("TOPLEFT", 0, -390)
    k.suchen = K.knopf(k, "Im Chat suchen", 130, 24, function() P.sucheFenster(offen) end); k.suchen:SetPoint("TOPLEFT", 0, -410)
    k.discord = K.knopf(k, "Discord-Text", 118, 24, function() P.discordFenster(offen) end); k.discord:SetPoint("TOPLEFT", 136, -410)
    k.laden = K.knopf(k, "Gruppe einladen", 134, 24, function() P.ladeEin(offen) end); k.laden:SetPoint("TOPLEFT", 260, -410)
    k.aendern = K.knopf(k, "Ändern", 90, 24, function() P.bearbeite(offen) end); k.aendern:SetPoint("TOPLEFT", 400, -410)
    k.absagen = K.knopf(k, "Absagen", 90, 24, function() local t = offen; K.frage("Den Termin „" .. (t.titel ~= "" and t.titel or kurz(t)) .. "“ für alle absagen?", function() P.sageAb(t); P.zurKarte() end, "Absagen") end); k.absagen:SetPoint("TOPLEFT", 496, -410)
    k.spiel = P.baueSuchKnopf(k); if k.spiel then k.spiel:SetPoint("TOPLEFT", 540, -358) end
    k.quests = K.knopf(k, "Quests", 150, 24, function() K.quest.offneTermin(offen) end); k.quests:SetPoint("TOPLEFT", 540, -330)
    k.punkt = K.knopf(k, "Zum Treffpunkt", 130, 24, function() local pu = offen.punkt; if pu then K.quest.fuehre({ k = pu.k, x = pu.x, y = pu.y, name = "Treffpunkt" }, offen.quests[1] or 0) end end); k.punkt:SetPoint("TOPLEFT", 404, -330)
    k.kal = K.knopf(k, "In den Spielkalender", 150, 24, function() P.spielkalender.trageEin(offen) end); k.kal:SetPoint("TOPRIGHT", 0, -28)
    k.zurueck = K.knopf(k, "Zum Kalender", 110, 24, function() P.zurKarte() end); k.zurueck:SetPoint("TOPRIGHT", 0, 0)
end
local function zeichneTermin()
    local k, t = s.termin, offen; t = P.hole(t.raum, t.id) or t; offen = t
    local f, st = FARBE[t.sicht], P.stand(t); k.f:SetVertexColor(f[1], f[2], f[3]); k.n:SetText(t.titel ~= "" and t.titel or kurz(t))
    local ort, server = P.zeiten(t.beginn); k.z:SetText(ort .. (server and "   |cffa89e8c(" .. server .. " Uhr Serverzeit)|r" or ""))
    k.o:SetText(P.ART[t.art][1] .. (t.ort ~= "" and ": " .. t.ort or "") .. (t.von_st > 1 and ("   Stufe " .. t.von_st .. " bis " .. t.bis_st) or "")); k.v:SetText("Von " .. t.von .. ", sichtbar für: " .. P.raumName(t)); k.notiz:SetText(t.notiz ~= "" and "„" .. t.notiz .. "“" or "")
    local ohneRolle = t.plaetze.T + t.plaetze.H == 0; local ql = K.quest.fuerTermin(t); k.quests:SetShown(#ql > 0); k.quests:SetText("Quests (" .. #ql .. ")"); k.punkt:SetShown(t.punkt ~= nil); k.kal:SetShown(P.spielkalender.kann(t))
    for i, ro in ipairs(ROLLE) do
        local c, l, soll = k.spalten[ro[1]], st.rolle[ro[1]], t.plaetze[ro[1]] or 0; c.p:SetText(#l .. "/" .. soll)
        c:SetShown(not ohneRolle or ro[1] == "S"); c.i:SetShown(not ohneRolle); c.n:SetText(ohneRolle and "Dabei" or ro[2]); c:ClearAllPoints(); c:SetPoint("TOPLEFT", ohneRolle and 0 or (i - 1) * 234, -118); k.rolle[ro[1]]:SetShown(not ohneRolle)
        for n = 1, 6 do
            local z = l[n]
            if n == 6 and #l > 6 then c.l[n]:SetText("und " .. (#l - 5) .. " weitere"); c.l[n]:SetTextColor(GRAU[1], GRAU[2], GRAU[3])
            elseif z then c.l[n]:SetText(z.name .. (z.stufe and " |cffa89e8c" .. z.stufe .. "|r" or "")); c.l[n]:SetTextColor(klassenFarbe(z.k))
            elseif n <= soll then c.l[n]:SetText("frei"); c.l[n]:SetTextColor(0.45, 0.42, 0.36) else c.l[n]:SetText("") end
        end
    end
    local r = {}
    if #st.warte > 0 then r[#r + 1] = "Warteliste: " .. table.concat(st.warte, ", ") end
    if #st.vielleicht > 0 then r[#r + 1] = "Vielleicht: " .. table.concat(st.vielleicht, ", ") end
    if #st.nein > 0 then r[#r + 1] = "Kann nicht: " .. table.concat(st.nein, ", ") end
    k.rest:SetText(table.concat(r, "     "))
    local ro = P.rolleVorschlag(t); for a, b in pairs(k.rolle) do b:SetChecked(a == ro) end
    local ich = t.zusagen[P.ich()]; k.meine:SetText(ich and (WAHL[ich.a] .. (ich.a == "ja" and st.ichWarte and ", auf der Warteliste" or "") .. ".") or ""); if ich and ich.a ~= "ja" then k.meine:SetTextColor(GRAU[1], GRAU[2], GRAU[3]) else k.meine:SetTextColor(0.5, 0.9, 0.5) end
    local mein, darf = P.istMein(t), P.darfAendern(t); k.suchen:SetShown(mein); k.laden:SetShown(mein); k.aendern:SetShown(mein); k.absagen:SetShown(darf)
    if k.spiel and not InCombatLockdown() then k.spiel.termin = t; k.spiel:SetShown(mein and t.art <= 3) end
    k.discord:ClearAllPoints(); k.discord:SetPoint("TOPLEFT", mein and 136 or 0, -410)
end

-- Anlegen und Aendern ----------------------------------------------------------------------------------------------------------
local function gross(t) t:SetFont(STANDARD_TEXT_FONT, 14, "") return t end
local function feld(e, x, y, b, titel, lang) local t = text(e, "GameFontNormal", GOLD); t:SetPoint("TOPLEFT", x, y + 3); t:SetText(titel); local f = CreateFrame("EditBox", nil, e, "InputBoxTemplate"); f:SetSize(b, 22); f:SetPoint("TOPLEFT", x + 6, y - 14); f:SetAutoFocus(false); f:SetMaxLetters(lang or 40); f:SetScript("OnEscapePressed", f.ClearFocus); f:SetScript("OnEnterPressed", f.ClearFocus) return f end
local function blaetter(e, x, y, b, titel, dreh)
    local tt; if titel then tt = text(e, "GameFontNormal", GOLD); tt:SetPoint("TOPLEFT", x, y + 2); tt:SetText(titel) end
    local r = CreateFrame("Frame", nil, e); r.tt = tt; r:SetSize(b, 22); r:SetPoint("TOPLEFT", x, y - (titel and 14 or 0))
    local a = K.knopf(r, "<", 24, 22, function() dreh(-1); K.neu() end); a:SetPoint("LEFT", 0, 0); local c = K.knopf(r, ">", 24, 22, function() dreh(1); K.neu() end); c:SetPoint("RIGHT", 0, 0)
    r.t = gross(text(r, "GameFontHighlight", HELL, b - 52)); r.t:SetPoint("LEFT", 26, 0); r.t:SetJustifyH("CENTER"); r.t:SetWordWrap(false) return r
end
local function baueNeu(r)
    local k = CreateFrame("Frame", nil, r); k:SetAllPoints(); s.anlegen = k
    k.sicht = blaetter(k, 0, 0, 330, "Wer soll den Termin sehen?", function(d) P.dreheSicht(entwurf, d) end)
    k.sichtText = text(k, "GameFontHighlight", GRAU, 330); k.sichtText:SetPoint("TOPLEFT", 350, -14); k.sichtText:SetWordWrap(true)
    k.art = blaetter(k, 0, -56, 330, "Was habt ihr vor?", function(d) entwurf.art = (entwurf.art - 1 + d) % #P.ART + 1; entwurf.ort = ""; P.vorgabe(entwurf) end)
    k.ort = blaetter(k, 350, -56, 340, "Wohin geht es?", function(d) P.dreheOrt(entwurf, d) end)
    k.titel = feld(k, 0, -112, 320, "Titel (freiwillig)", 40); k.notiz = feld(k, 350, -112, 330, "Notiz (freiwillig)", 120)
    k.tag = blaetter(k, 0, -168, 210, "Tag", function(d) entwurf.beginn = entwurf.beginn + d * 86400 end)
    k.std = blaetter(k, 222, -168, 108, "Stunde", function(d) entwurf.beginn = entwurf.beginn + d * 3600 end)
    k.min = blaetter(k, 342, -168, 108, "Minute", function(d) local x = entwurf.beginn; entwurf.beginn = d > 0 and math.floor(x / 300) * 300 + 300 or math.ceil(x / 300) * 300 - 300 end)
    k.server = text(k, "GameFontHighlight", GRAU, 226); k.server:SetPoint("TOPLEFT", 464, -186); k.server:SetWordWrap(true)
    k.von = blaetter(k, 0, -224, 130, "Ab Stufe", function(d) entwurf.von_st = math.max(1, math.min(entwurf.bis_st, entwurf.von_st + d)) end)
    k.bis = blaetter(k, 142, -224, 130, "Bis Stufe", function(d) entwurf.bis_st = math.max(entwurf.von_st, math.min(60, entwurf.bis_st + d)) end)
    k.pl = {}
    for i, ro in ipairs(ROLLE) do k.pl[ro[1]] = blaetter(k, 290 + (i - 1) * 136, -224, 124, ro[2], function(d) entwurf.plaetze[ro[1]] = math.max(0, math.min(40, entwurf.plaetze[ro[1]] + d)) end) end
    k.fehler = text(k, "GameFontHighlight", { 1, 0.5, 0.4 }, 690); k.fehler:SetPoint("TOPLEFT", 4, -352)
    k.ok = K.knopf(k, "Termin anlegen", 170, 28, function()
        entwurf.titel, entwurf.notiz = k.titel:GetText() or "", k.notiz:GetText() or ""
        local function los() local gut, grund = P.speichere(entwurf); if gut then P.zeigeTermin(gut) else k.fehler:SetText(grund or "Das ging nicht.") end end
        local WEIT = { gruppe = 1, gilde = 2, welt = 3 }; local vorher = entwurf.altRaum and P.sichtVon(entwurf.altRaum)
        if vorher and entwurf.altRaum ~= entwurf.raum and WEIT[entwurf.sicht] >= WEIT[vorher] then K.frage("Den Termin sehen dann andere als bisher: " .. P.raumName(entwurf) .. ". Titel und Notiz sehen sie auch. So speichern?", los, "Speichern") else los() end
    end); k.ok:SetPoint("TOPLEFT", 0, -380)
    k.quests = K.knopf(k, "", 170, 26, function() P.questWahl(entwurf) end); k.quests:SetPoint("TOPLEFT", 0, -284); k.hier = K.knopf(k, "", 200, 26, function() if entwurf.punkt then entwurf.punkt = nil else local m = C_Map and K.sicher(C_Map.GetBestMapForUnit, "player"); local p = m and K.sicher(C_Map.GetPlayerMapPosition, m, "player"); if p then entwurf.punkt = { k = m, x = p.x, y = p.y } else K.sag("Hier kennt das Spiel deinen Standort nicht.") end end K.neu() end); k.hier:SetPoint("TOPLEFT", 180, -284)
    k.jetzt = K.knopf(k, "Jetzt gleich", 130, 26, function() entwurf.sofort = true; entwurf.beginn = GetServerTime() + 60; K.neu() end); k.jetzt:SetPoint("TOPLEFT", 390, -284); k.ql = text(k, "GameFontHighlight", GRAU, 690); k.ql:SetPoint("TOPLEFT", 4, -318); k.ql:SetWordWrap(true)
    k.weg = K.knopf(k, "Abbrechen", 130, 28, function() P.zurKarte() end); k.weg:SetPoint("TOPLEFT", 180, -380)
end
local SAGT = { gilde = "Alle in deiner Gilde, die dieses Addon haben.", gruppe = "Nur die Personen in dieser Gruppe. Niemand sonst erfährt davon.", welt = "Der Termin steht nur bei dir. Fremde findest du über die Gruppensuche des Spiels oder den Chat, beides erst mit deinem Klick." }
local function zeichneNeu()
    local k, e = s.anlegen, entwurf; local d = date("*t", e.beginn); local f = FARBE[e.sicht]
    k.sicht.t:SetText(P.raumName(e)); k.sicht.t:SetTextColor(f[1], f[2], f[3]); k.sichtText:SetText(SAGT[e.sicht]); k.art.t:SetText(P.ART[e.art][1]); k.ort.t:SetText(e.ort ~= "" and e.ort or "frei")
    k.tag.t:SetText(P.uhr(e.beginn):match("^(.-),") .. d.year); k.std.t:SetText(("%02d"):format(d.hour)); k.min.t:SetText(("%02d"):format(d.min)); local _, sz = P.zeiten(e.beginn); k.server:SetText(sz and "Das ist " .. sz .. " Uhr Serverzeit." or "Deine Uhr und die Serverzeit sind gleich.")
    k.von.t:SetText(e.von_st); k.bis.t:SetText(e.bis_st); local ohne = e.plaetze.T + e.plaetze.H == 0 and e.art >= 3; for a, x in pairs(k.pl) do x.t:SetText(e.plaetze[a]); local da = not ohne or a == "S"; x:SetShown(da); x.tt:SetShown(da) end; k.pl.S.tt:SetText(ohne and "Plätze" or "Schaden"); for _, y in ipairs({ k.pl.S, k.pl.S.tt }) do y:ClearAllPoints(); y:SetPoint("TOPLEFT", ohne and 290 or 562, y == k.pl.S and -238 or -222) end
    e.quests = e.quests or {}; k.quests:SetText(#e.quests > 0 and "Quests wählen (" .. #e.quests .. ")" or "Quests wählen"); k.quests:SetShown(e.art <= 3); k.hier:SetText(e.punkt and "Treffpunkt entfernen" or "Treffpunkt: wo ich stehe"); k.jetzt:SetShown(not e.id); local qn = {}; for i, id in ipairs(e.quests) do qn[i] = K.quest.name(id) end k.ql:SetText(#qn > 0 and table.concat(qn, ", ") or "")
    k.ok:SetText(e.id and "Änderung speichern" or "Termin anlegen"); k.fehler:SetText("")
end

function P.zeigeTermin(t) if t.spiel then P.spielkalender.oeffne() return end offen = t; ansicht = "termin"; K.neu() end
function P.zurKarte() ansicht = nil; K.neu() end
function P.neuerTermin(tag) entwurf = P.entwurf(tag); ansicht = "neu"; if s.anlegen then s.anlegen.titel:SetText(""); s.anlegen.notiz:SetText("") end K.neu() end
function P.bearbeite(t) entwurf = CopyTable(t); entwurf.zusagen = nil; entwurf.altRaum = t.raum; ansicht = "neu"; K.neu(); s.anlegen.titel:SetText(t.titel); s.anlegen.notiz:SetText(t.notiz) end
-- Quests fuer den Termin anhaken: Gruppenquests oben, darunter nach Gebiet
local wahlF
function P.questWahl(e)
    if not wahlF then
        wahlF = CreateFrame("Frame", "MichikusaQuestWahl", UIParent, "BackdropTemplate"); K.rand(wahlF); wahlF:SetSize(420, 470); wahlF:SetPoint("CENTER", 40, 10); wahlF:SetFrameStrata("FULLSCREEN_DIALOG"); wahlF:EnableMouse(true); wahlF:EnableMouseWheel(true); wahlF:Hide(); if UISpecialFrames then table.insert(UISpecialFrames, "MichikusaQuestWahl") end
        wahlF.t = text(wahlF, "GameFontNormalLarge", GOLD); wahlF.t:SetPoint("TOPLEFT", 24, -20); wahlF.t:SetText("Welche Quests?"); wahlF.s = text(wahlF, "GameFontHighlightSmall", GRAU, 370); wahlF.s:SetPoint("TOPLEFT", 24, -44); wahlF.z = {}
        for i = 1, 12 do local b = CreateFrame("CheckButton", nil, wahlF, "UICheckButtonTemplate"); b:SetSize(24, 24); b:SetPoint("TOPLEFT", 22, -62 - (i - 1) * 28); b.t = text(b, "GameFontHighlight", HELL, 330); b.t:SetPoint("LEFT", b, "RIGHT", 4, 0); b.t:SetWordWrap(false)
            b:SetScript("OnClick", function() local l = wahlF.e.quests; local da; for n, id in ipairs(l) do if id == b.id then da = n end end if da then table.remove(l, da) elseif #l < 12 then l[#l + 1] = b.id else K.sag("Mehr als 12 Quests gehen nicht.") end P.ausQuests(wahlF.e); wahlF.male(); K.neu() end); wahlF.z[i] = b end
        wahlF.male = function() local l = wahlF.l; wahlF.s:SetText(#l == 0 and "Dein Questlog ist leer." or #l > 12 and ("%d von %d, mit dem Mausrad blättern"):format(math.min(#l, wahlF.ab + 12), #l) or "Quests für Gruppen stehen oben."); for i, b in ipairs(wahlF.z) do local q = l[i + wahlF.ab]; b:SetShown(q ~= nil); if q then b.id = q.id; local an; for _, id in ipairs(wahlF.e.quests) do if id == q.id then an = true end end b:SetChecked(an == true); b.t:SetText((q.schwer and "|cffff9e6bGruppe|r  " or "") .. q.name .. "  |cffa89e8c" .. q.gebiet .. "|r") end end end
        wahlF:SetScript("OnMouseWheel", function(_, d) wahlF.ab = math.max(0, math.min(math.max(0, #wahlF.l - 12), wahlF.ab - d)); wahlF.male() end); K.knopf(wahlF, "Fertig", 130, 26, function() wahlF:Hide() end):SetPoint("BOTTOM", 0, 20)
    end
    e.quests = e.quests or {}; wahlF.e, wahlF.ab, wahlF.l = e, 0, K.quest.meineQuests(); wahlF.male(); wahlF:Show()
end
function P.ausQuests(e)   -- Stufen und Plaetze aus den gewaehlten Quests
    if e.art ~= 3 or #e.quests == 0 then return end
    local von, bis, schwer, da = 60, 1, false, {}; for _, q in ipairs(K.quest.meineQuests()) do da[q.id] = q end
    for _, id in ipairs(e.quests) do local d, m = K.quest.daten(id), da[id]; local st = m and m.stufe > 0 and m.stufe or d and d.stufe or 0; if d and d.ab > 0 then von = math.min(von, d.ab) elseif st > 0 then von = math.min(von, st - 3) end if st > 0 then bis = math.max(bis, st + 4) end; if m and m.schwer then schwer = true end; if m and (e.ort == "" or not e.ort) then e.ort = P.sauber(m.gebiet, 40) end end
    e.von_st = math.max(1, math.min(60, von)); e.bis_st = math.max(e.von_st, math.min(60, bis)); if schwer and e.plaetze.T + e.plaetze.H == 0 then e.plaetze = { T = 1, H = 1, S = 3 } elseif not schwer then e.plaetze = { T = 0, H = 0, S = e.plaetze.T + e.plaetze.H + e.plaetze.S } end
end
function P.questTermin(ids, sofort)   -- "Reihe zusammen machen", "Jetzt zusammen questen"
    K.menue(true); K.waehle("planer"); P.neuerTermin(); local e = entwurf; e.art, e.ort, e.quests, e.sofort = 3, "", {}, sofort; P.vorgabe(e); for _, id in ipairs(ids or {}) do e.quests[#e.quests + 1] = id end P.ausQuests(e)
    if sofort then e.beginn = GetServerTime() + 60 end; local o = e.quests[1] and K.quest.fundort(e.quests[1]); if o and o.k ~= 0 then e.punkt = { k = o.k, x = o.x, y = o.y }; if e.ort == "" then e.ort = K.quest.gebiet(o.k) or "" end end K.neu()
end
K.seiten = K.seiten or {}
K.seiten.planer = { immer = true, titel = "Kalender",
    knopf = true, baue = function(r) baueKalender(r); baueTermin(r); baueNeu(r); P.baueGruppen(r, s) end,
    zeichne = function()
        if ansicht == "termin" and not (offen and P.hole(offen.raum, offen.id)) then ansicht = nil end
        s.kalender:SetShown(not ansicht); s.termin:SetShown(ansicht == "termin"); s.anlegen:SetShown(ansicht == "neu"); s.gruppen:SetShown(ansicht == "gruppen")
        if ansicht == "gruppen" then P.zeichneGruppen(s) return end
        if ansicht == "termin" then zeichneTermin() elseif ansicht == "neu" then zeichneNeu() else zeichneKalender() end
        if K.heute and ansicht ~= "neu" then K.heute.gelesen() end
    end }

-- Kleine Fenster: Text zum Kopieren, Suche im Chat -------------------------------------------------------------------------------
local kopie
function P.kopierFenster(titel, satz, inhalt, knopfText, klick, pfeile)
    if not kopie then
        kopie = CreateFrame("Frame", "MichikusaText", UIParent, "BackdropTemplate"); K.rand(kopie); kopie:SetSize(540, 300); kopie:SetPoint("CENTER", 0, 60); kopie:SetFrameStrata("FULLSCREEN_DIALOG"); kopie:EnableMouse(true); kopie:SetMovable(true); kopie:RegisterForDrag("LeftButton"); kopie:SetScript("OnDragStart", kopie.StartMoving); kopie:SetScript("OnDragStop", kopie.StopMovingOrSizing); kopie:Hide()
        kopie.n = text(kopie, "GameFontNormalLarge", GOLD); kopie.n:SetPoint("TOPLEFT", 22, -20); kopie.s = text(kopie, "GameFontHighlightSmall", GRAU, 490); kopie.s:SetPoint("TOPLEFT", 22, -44); kopie.s:SetWordWrap(true)
        local b = kasten(kopie, 1); b:SetPoint("TOPLEFT", 20, -78); b:SetPoint("BOTTOMRIGHT", -20, 56)
        kopie.e = CreateFrame("EditBox", nil, b); kopie.e:SetMultiLine(true); kopie.e:SetPoint("TOPLEFT", 8, -8); kopie.e:SetSize(480, 150); kopie.e:SetFontObject("GameFontHighlight"); kopie.e:SetAutoFocus(false)
        kopie.e:SetScript("OnTextChanged", function(e, mensch) if mensch and not kopie.frei then e:SetText(kopie.inhalt); e:HighlightText() end end)
        kopie.e:SetScript("OnMouseUp", function(e) if not kopie.frei then e:SetFocus(); e:HighlightText() end end); kopie.e:SetScript("OnEscapePressed", function() kopie:Hide() end)
        kopie.zu = K.knopf(kopie, "Schließen", 120, 24, function() kopie:Hide() end); kopie.zu:SetPoint("BOTTOMRIGHT", -20, 20)
        kopie.tu = K.knopf(kopie, "", 200, 24, function() if kopie.klick then kopie.klick(kopie.e:GetText()) end end); kopie.tu:SetPoint("BOTTOMLEFT", 20, 20)
        kopie.vorK = K.knopf(kopie, "<", 24, 24); kopie.vorK:SetPoint("BOTTOMLEFT", 226, 20); kopie.nachK = K.knopf(kopie, ">", 24, 24); kopie.nachK:SetPoint("BOTTOMLEFT", 252, 20)
        if UISpecialFrames then table.insert(UISpecialFrames, "MichikusaText") end
    end
    kopie.inhalt, kopie.klick, kopie.frei = inhalt, klick, klick ~= nil; kopie.n:SetText(titel); kopie.s:SetText(satz); kopie.e:SetText(inhalt); kopie.tu:SetShown(klick ~= nil); kopie.tu:SetText(knopfText or ""); kopie.vorK:SetShown(pfeile == true); kopie.nachK:SetShown(pfeile == true); kopie:Show()
    if not klick then kopie.e:SetFocus(); kopie.e:HighlightText() end
    return kopie
end

-- Geschlossene Gruppen -----------------------------------------------------------------------------------------------------------------
local gewaehlt
local function meine() local l = {}; for raum, x in pairs(P.db().raeume) do if P.sichtVon(raum) == "gruppe" and P.binMitglied(raum) then l[#l + 1] = { raum, x } end end table.sort(l, function(a, b) return a[2].name < b[2].name or a[2].name == b[2].name and a[1] < b[1] end) return l end
function P.baueGruppen(r, s2)
    local k = CreateFrame("Frame", nil, r); k:SetAllPoints(); s2.gruppen = k; k.zeilen, k.leute = {}, {}
    K.knopf(k, "Zum Kalender", 110, 24, function() P.zurKarte() end):SetPoint("TOPRIGHT", 0, 0)
    k.t = text(k, "GameFontHighlightSmall", GRAU, 560); k.t:SetPoint("TOPLEFT", 0, -4); k.t:SetText("Termine einer geschlossenen Gruppe sehen nur ihre Mitglieder. Jeder braucht dafür dieses Addon.")
    k.neu = feld(k, 0, -34, 190, "Neue Gruppe", 24); k.anlegen = K.knopf(k, "Anlegen", 90, 22, function() local raum, w = P.gruppeNeu(k.neu:GetText() or ""); if raum then gewaehlt = raum; k.neu:SetText("") else K.sag(w) end K.neu() end); k.anlegen:SetPoint("TOPLEFT", 206, -48)
    for i = 1, 8 do local b = CreateFrame("Button", nil, k); b:SetSize(296, 30); b:SetPoint("TOPLEFT", 0, -84 - (i - 1) * 32); b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD"); b.t = text(b, "GameFontHighlight", HELL, 280); b.t:SetPoint("LEFT", 8, 0); b.t:SetWordWrap(false)
        b.ja = K.knopf(b, "Annehmen", 84, 22, function() P.antwortGruppe(b.raum, true); gewaehlt = b.raum; K.neu() end); b.ja:SetPoint("RIGHT", -84, 0); b.nein = K.knopf(b, "Ablehnen", 80, 22, function() P.antwortGruppe(b.raum, false); K.neu() end); b.nein:SetPoint("RIGHT", 0, 0)
        b:SetScript("OnClick", function() if not b.frage then gewaehlt = b.raum; K.neu() end end); k.zeilen[i] = b end
    local c = kasten(k, 0.75); c:SetPoint("TOPLEFT", 316, -48); c:SetSize(378, 380); k.c = c
    c.n = text(c, "GameFontNormal", GOLD, 250); c.n:SetPoint("TOPLEFT", 14, -12); c.raus = K.knopf(c, "Verlassen", 96, 22, function() local raum = gewaehlt; local mein = P.db().raeume[raum].von == P.ich(); K.frage(mein and "Diese Gruppe für alle auflösen? Ihre Termine gehen dabei verloren." or "Diese Gruppe verlassen?", function() P.gruppeVerlasse(raum); gewaehlt = nil end, mein and "Auflösen" or "Verlassen") end); c.raus:SetPoint("TOPRIGHT", -10, -8)
    c.wen = feld(c, 14, -40, 210, "Jemanden einladen", 40); c.lade = K.knopf(c, "Einladen", 96, 22, function() local ok, w = P.gruppeLadeEin(gewaehlt, c.wen:GetText()); if ok then c.wen:SetText("") else K.sag(w) end K.neu() end); c.lade:SetPoint("TOPLEFT", 246, -54)
    for i = 1, 11 do local z = CreateFrame("Frame", nil, c); z:SetSize(350, 24); z:SetPoint("TOPLEFT", 14, -86 - (i - 1) * 25); z.t = text(z, "GameFontHighlight", HELL, 240); z.t:SetPoint("LEFT", 0, 0); z.t:SetWordWrap(false); z.x = K.knopf(z, "Entfernen", 90, 20, function() P.gruppeEntferne(gewaehlt, z.wer); K.neu() end); z.x:SetPoint("RIGHT", 0, 0); k.leute[i] = z end
end
function P.zeichneGruppen(s2)
    local k, l, n = s2.gruppen, {}, 0
    for raum, e in pairs(P.einladungen()) do l[#l + 1] = { raum, e, true } end table.sort(l, function(a, b) return a[1] < b[1] end); for _, x in ipairs(meine()) do l[#l + 1] = x end
    if gewaehlt and not P.binMitglied(gewaehlt) then gewaehlt = nil end; if not gewaehlt then local m = meine()[1]; gewaehlt = m and m[1] end
    for i, b in ipairs(k.zeilen) do local x = l[i]; b:SetShown(x ~= nil); if x then b.raum, b.frage = x[1], x[3]; b.ja:SetShown(x[3] == true); b.nein:SetShown(x[3] == true); b.t:SetWidth(x[3] and 120 or 280); b.t:SetText(x[3] and x[2].name .. " (" .. x[2].von .. ")" or x[2].name); local an = x[1] == gewaehlt; b.t:SetTextColor(an and 1 or HELL[1], an and 0.82 or HELL[2], an and 0.4 or HELL[3]) end end
    local x = gewaehlt and P.db().raeume[gewaehlt]; k.c:SetShown(x ~= nil); if not x then return end
    local mein = x.von == P.ich(); k.c.n:SetText(x.name); k.c.raus:SetText(mein and "Auflösen" or "Verlassen"); k.c.wen:SetShown(mein); k.c.lade:SetShown(mein)
    local m = {}; for name, d in pairs(x.mitglieder) do m[#m + 1] = { name, d.s } end table.sort(m, function(a, b) return a[1] < b[1] end)
    for i, z in ipairs(k.leute) do local y = m[i]; z:SetShown(y ~= nil); if y then z.wer = y[1]; z.t:SetText(y[1] .. (y[1] == x.von and " |cffa89e8c(hat sie angelegt)|r" or y[2] == "offen" and " |cffa89e8c(eingeladen)|r" or "")); z.x:SetShown(mein and y[1] ~= x.von) end end
end
