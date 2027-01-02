if not MichikusaKern.an("LeistenStandard") then return end -- Erfahrung unten: schreibt Stufe, Erfahrung, Erholung und Tempo auf den XP-Balken von Bartender4
-- und blendet den grossen Balken oben (ForeverXPbar) aus. /leisten xp schaltet um.
local f = CreateFrame("Frame")
local text, ebene, start, gewonnen, letzteXP, letztesMax
local function wert(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a = pcall(fn, ...)
    if ok and not (issecretvalue and issecretvalue(a)) then return a end
end
local function an() return LeistenStandardAktiv() and not (LeistenStandardKonto and LeistenStandardKonto.xpOben) end
local function punkte(n)
    local s = tostring(math.floor(n + 0.5))
    local r
    repeat s, r = s:gsub("^(%d+)(%d%d%d)", "%1.%2") until r == 0
    return s
end
local function dauer(stunden)
    local m = math.floor(stunden * 60 + 0.5)
    if m < 60 then return m .. " Min" end
    return math.floor(m / 60) .. " Std " .. (m % 60) .. " Min"
end
local function balken()
    local lib = LibStub and LibStub("AceAddon-3.0", true)
    local bt = lib and lib:GetAddon("Bartender4", true)
    local mod = bt and bt:GetModule("StatusTrackingBar", true)
    local m = mod and mod.bar and mod.bar.manager
    return m and m.barContainers and m.barContainers[1]
end
local function zaehle()
    local xp, max = wert(UnitXP, "player"), wert(UnitXPMax, "player")
    if not xp or not max or max <= 0 then return end
    local jetzt = time()
    if not start then
        LeistenStandardDB = LeistenStandardDB or {}
        local s = LeistenStandardDB.sitzung
        if s and s.zuletzt and jetzt - s.zuletzt < 600 then start, gewonnen = s.start, s.xp   -- /reload oder kurz ausgeloggt
        else start, gewonnen = jetzt, 0 end
    elseif max ~= letztesMax or xp < letzteXP then gewonnen = gewonnen + math.max(0, letztesMax - letzteXP) + xp   -- Aufstieg
    else gewonnen = gewonnen + xp - letzteXP end
    letzteXP, letztesMax = xp, max
    LeistenStandardDB.sitzung = { start = start, xp = gewonnen, zuletzt = jetzt }
    return xp, max
end
-- Grosser Balken oben: ueber den eigenen Schalter von ForeverXPbar (/fxpb hide), der bleibt gespeichert.
-- Wegblenden von aussen flackerte, weil das Addon den Balken bei jeder Aktualisierung wieder zeigte.
local function oben(zeigen)
    local d, befehl = _G.ForeverXPBarDB, SlashCmdList and SlashCmdList.FOREVERXPBAR
    if type(d) ~= "table" or not befehl then return end
    if zeigen and d.hideBar then pcall(befehl, "show")
    elseif not zeigen and not d.hideBar then pcall(befehl, "hide") end
end
-- Bei offenem Charakterfenster schreibt das Spiel seinen eigenen Text auf denselben Balken: dann lagen zwei Texte uebereinander.
local function spielText(sichtbar)
    local b = balken()
    local s = b and wert(b.GetShownBar, b)
    local t = s and s.OverlayFrame and s.OverlayFrame.Text
    if t and t.SetAlpha then t:SetAlpha(sichtbar and 1 or 0) end
end
local function zeichne()
    local xp, max = zaehle()
    if not ebene then
        local b = balken()
        if not b then return end          -- ohne unteren Balken bleibt der obere stehen
        ebene = CreateFrame("Frame", "LeistenStandardXP", b)
        ebene:SetAllPoints(b); ebene:SetFrameLevel(b:GetFrameLevel() + 20)
        text = ebene:CreateFontString(nil, "OVERLAY")
        text:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE"); text:SetPoint("CENTER", ebene, "CENTER", 0, 1)
    end
    if an() then oben(false) end
    local stufe = wert(UnitLevel, "player")
    if not an() or not xp or wert(IsPlayerAtEffectiveMaxLevel) == true then text:SetText(""); spielText(true) return end
    local proz = ("%.1f"):format(xp / max * 100):gsub("%.", ",")
    -- Reihenfolge nach Wichtigkeit: was noch fehlt und wann es so weit ist, steht direkt hinter dem Stand
    local h, proStd = (time() - start) / 3600, nil
    if gewonnen > 0 and h > 1 / 60 then proStd = gewonnen / h end
    local t = ("|cffffd100Stufe %d|r   %s / %s  (%s %%)   |cff40ff40noch %s bis Stufe %d|r"):format(stufe or 0, punkte(xp), punkte(max), proz, punkte(max - xp), (stufe or 0) + 1)
    if proStd then t = t .. "|cffffd100, etwa " .. dauer((max - xp) / proStd) .. "|r" end
    local e, mehr = wert(GetXPExhaustion), {}
    if e and e > 0 then mehr[#mehr + 1] = "   |cff80c8ffErholt " .. punkte(e / max * 100) .. " %|r" end
    if proStd then mehr[#mehr + 1] = "   " .. punkte(proStd) .. " pro Std" end
    mehr[#mehr + 1] = "   |cff9d9d9dSitzung " .. dauer(h) .. "|r"
    text:SetText(t .. table.concat(mehr))
    local platz = ebene:GetWidth()
    while #mehr > 0 and type(platz) == "number" and platz > 50 and (text:GetStringWidth() or 0) > platz - 12 do   -- passt es nicht, faellt das Unwichtigste weg
        mehr[#mehr] = nil; text:SetText(t .. table.concat(mehr))
    end
    spielText(ebene:IsMouseOver() == true)
    text:SetAlpha(ebene:IsMouseOver() and 0 or 1)   -- beim Drueberfahren zeigt das Spiel seinen eigenen Text
end
f:RegisterEvent("PLAYER_ENTERING_WORLD"); f:RegisterEvent("PLAYER_XP_UPDATE"); f:RegisterEvent("PLAYER_LEVEL_UP")
f:SetScript("OnEvent", function(_, ev)
    if ev == "PLAYER_ENTERING_WORLD" then
        if not f.takt then f.takt = C_Timer.NewTicker(1, zeichne) end
    else zeichne() end
end)
function LeistenStandardXPUmschalten()
    LeistenStandardKonto = LeistenStandardKonto or {}
    LeistenStandardKonto.xpOben = not LeistenStandardKonto.xpOben or nil
    if not an() then oben(true) end
    zeichne()
end
function LeistenStandardXPAus() oben(true); zeichne() end   -- beim Abschalten kommt der grosse Balken zurueck

-- Ruestungsfigur zwischen Minikarte und rechten Leisten: jedes Teil zeigt als Ampel, wie heil es ist.
-- Gruen ueber 50 %, gelb bis 50 %, orange bis 20 %, rot = kaputt (0 %, wirkt nicht mehr). Masse und Bild: Haltbarkeitsfigur des Spiels.
local TEILE = {   -- Name, Platz, Breite, Hoehe, Anker, relativ zu, Anker dort, x, y, Bildausschnitt
    { "Kopf", 1, 18, 22, "TOP", nil, "TOPLEFT", 43, 0, 0, 0.140625, 0, 0.171875 },
    { "Schultern", 3, 48, 22, "TOP", 1, "BOTTOM", 0, 16, 0.140625, 0.515625, 0, 0.171875 },
    { "Brust", 5, 20, 22, "TOP", 2, "TOP", 0, -7, 0.515625, 0.6640625, 0, 0.171875 },
    { "Armschienen", 9, 44, 22, "TOP", 2, "BOTTOM", 0, 7, 0.6640625, 1, 0, 0.171875 },
    { "Hände", 10, 42, 18, "TOP", 4, "BOTTOM", 0, 15, 0, 0.328125, 0.171875, 0.3046875 },
    { "Gürtel", 6, 16, 5, "TOP", 3, "BOTTOM", 0, 6, 0.328125, 0.46875, 0.171875, 0.203125 },
    { "Beine", 7, 29, 20, "TOP", 6, "BOTTOM", 0, 2, 0.46875, 0.6875, 0.171875, 0.3203125 },
    { "Füße", 8, 41, 32, "TOP", 7, "BOTTOM", 0, 8, 0.6875, 1, 0.171875, 0.4140625 },
    { "Waffe", 16, 20, 45, "RIGHT", 4, "LEFT", 0, -6, 0, 0.140625, 0.3203125, 0.6640625 },
    { "Schild", 17, 25, 31, "LEFT", 4, "RIGHT", 0, 10, 0.1875, 0.375, 0.3203125, 0.5546875 },
    { "Zweitwaffe", 17, 20, 45, "LEFT", 4, "RIGHT", 0, -6, 0, 0.140625, 0.3203125, 0.6640625 },
    { "Fernkampfwaffe", 18, 28, 38, "TOP", 10, "BOTTOM", 0, 5, 0.1875, 0.3984375, 0.5546875, 0.84375 },
}
local GROSS = 0.62
local figur, stand, gemeldet = nil, {}, {}
local function haltbar(platz)   -- Prozent oder nil (nichts angelegt oder unzerstoerbar)
    if type(GetInventoryItemDurability) ~= "function" then return end
    local ok, jetzt, max = pcall(GetInventoryItemDurability, platz)
    if not ok or (issecretvalue and (issecretvalue(jetzt) or issecretvalue(max))) then return end
    if jetzt and max and max > 0 then return jetzt / max * 100 end
end
local function ampel(p)
    if p <= 0 then return 1, 0.1, 0.1, "|cffff2020" end
    if p <= 20 then return 1, 0.5, 0.05, "|cffff8010" end
    if p <= 50 then return 1, 0.88, 0.15, "|cffffe026" end
    return 0.25, 0.9, 0.3, "|cff40e64d"
end
local function istSchild()
    local id = wert(GetInventoryItemID, "player", 17)
    local info = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if not (id and info) then return false end
    local ok, _, _, _, art = pcall(info, id)
    return ok and art == "INVTYPE_SHIELD"
end
local function figurOrt()
    if figur.zieht then return end
    figur:ClearAllPoints()
    local k = LeistenStandardKonto and LeistenStandardKonto.figur
    if k then figur:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", k.x, k.y) return end
    -- direkt ueber der obersten Taste der rechten Leisten, rechtsbuendig
    local e, oben, rechts = UIParent:GetEffectiveScale(), nil, nil
    for _, n in ipairs({ "BT4Button25", "BT4Button37", "BT4Bar3", "BT4Bar4" }) do
        local b = _G[n]
        if b and b.GetTop and b:IsVisible() and b:GetTop() and (n:find("Button") or not oben) then
            local s = b:GetEffectiveScale() / e
            oben = math.max(oben or 0, b:GetTop() * s); rechts = math.max(rechts or 0, b:GetRight() * s)
        end
    end
    if oben then figur:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", (rechts - 1) / GROSS, (oben + 3) / GROSS)
    else figur:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -4 / GROSS, -190 / GROSS) end
end
local function baueFigur()
    figur = CreateFrame("Frame", "LeistenStandardFigur", UIParent)
    figur:SetSize(92, 77); figur:SetScale(GROSS); figur:SetFrameStrata("MEDIUM"); figur:SetClampedToScreen(true)
    figur.teile = {}
    for i, t in ipairs(TEILE) do
        local b = figur:CreateTexture(nil, "ARTWORK")
        b:SetTexture("Interface\\Durability\\UI-Durability-Icons"); b:SetSize(t[3], t[4])
        b:SetPoint(t[5], t[6] and figur.teile[t[6]] or figur, t[7], t[8], t[9]); b:SetTexCoord(t[10], t[11], t[12], t[13])
        figur.teile[i] = b
    end
    figur:EnableMouse(true); figur:SetMovable(true); figur:RegisterForDrag("LeftButton")
    figur:SetScript("OnDragStart", function() if IsShiftKeyDown() then figur.zieht = true; figur:StartMoving() end end)
    figur:SetScript("OnDragStop", function()
        if not figur.zieht then return end
        figur:StopMovingOrSizing(); figur.zieht = nil
        LeistenStandardKonto = LeistenStandardKonto or {}
        LeistenStandardKonto.figur = { x = figur:GetRight() - UIParent:GetWidth() / GROSS, y = figur:GetBottom() }
        figurOrt()
    end)
    figur:SetScript("OnEnter", function()
        GameTooltip:SetOwner(figur, "ANCHOR_LEFT")
        GameTooltip:AddLine("Zustand deiner Ausrüstung", 1, 0.82, 0)
        for i, t in ipairs(TEILE) do
            if stand[i] then
                local _, _, _, farbe = ampel(stand[i])
                GameTooltip:AddDoubleLine(t[1], farbe .. (stand[i] <= 0 and "kaputt" or math.max(1, math.floor(stand[i])) .. " %") .. "|r", 1, 1, 1)
            end
        end
        GameTooltip:AddLine("|cffffd166Umschalt halten und ziehen:|r verschieben", 1, 1, 1)
        GameTooltip:Show()
    end)
    figur:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
local function zeichneFigur()
    local aus = not LeistenStandardAktiv() or (LeistenStandardKonto and LeistenStandardKonto.figurAus)
    if aus then
        if figur and figur:IsShown() then figur:Hide(); if DurabilityFrame then DurabilityFrame:SetAlpha(1) end end
        return
    end
    if not figur then baueFigur() end
    figur:Show(); figurOrt()
    if DurabilityFrame then DurabilityFrame:SetAlpha(0) end   -- die Figur des Spiels erscheint sonst doppelt
    local schild = istSchild()
    for i, t in ipairs(TEILE) do
        local b, p = figur.teile[i], haltbar(t[2])
        if (t[1] == "Schild" and not schild) or (t[1] == "Zweitwaffe" and schild) then p = nil end
        stand[i] = p
        if p then
            local r, g, bl = ampel(p)
            b:SetVertexColor(r, g, bl); b:Show()
            b:SetAlpha(p <= 0 and math.floor(time()) % 2 == 0 and 0.45 or 1)   -- kaputt: blinkt
            if p <= 0 and not gemeldet[i] then
                gemeldet[i] = true
                print("|cffff2020Ausrüstung kaputt:|r " .. t[1] .. " wirkt nicht mehr. Bitte beim Händler reparieren.")
            elseif p > 0 then gemeldet[i] = nil end
        elseif t[2] == 16 or t[2] == 17 or t[2] == 18 then b:Hide()   -- keine solche Waffe angelegt
        else b:SetVertexColor(0.35, 0.35, 0.35); b:SetAlpha(0.6); b:Show() end
    end
end
local ff = CreateFrame("Frame")
ff:RegisterEvent("PLAYER_ENTERING_WORLD"); ff:RegisterEvent("UPDATE_INVENTORY_DURABILITY"); ff:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
ff:SetScript("OnEvent", function()
    if not ff.takt then ff.takt = C_Timer.NewTicker(1, zeichneFigur) end
    C_Timer.After(0.1, zeichneFigur)
end)
function LeistenStandardFigurUmschalten(neu)
    LeistenStandardKonto = LeistenStandardKonto or {}
    if neu then LeistenStandardKonto.figur, LeistenStandardKonto.figurAus = nil, nil
    else LeistenStandardKonto.figurAus = not LeistenStandardKonto.figurAus or nil end
    zeichneFigur()
end

-- Zahlen auf Lebens- und Manabalken: in Forever sind die Balken flacher als die Schrift des Spiels, darum lagen die Zahlen uebereinander
-- und ragten beim Tier ueber das Bild. Nur die Schriftgroesse wird angepasst, nichts verschoben.
local alt = {}
local function zahlen()
    local function hol(...)
        local o = _G[(...)]
        for i = 2, select("#", ...) do o = type(o) == "table" and o[select(i, ...)] or nil end
        return type(o) == "table" and o or nil
    end
    local function setze(b, groesse)
        for _, n in ipairs({ "TextString", "LeftText", "RightText" }) do
            local t = b and b[n]
            if type(t) == "table" and t.GetFont and t.SetFont then
                local datei, jetzt, art = t:GetFont()
                if datei and jetzt then
                    if LeistenStandardAktiv() then
                        if not alt[t] then alt[t] = { datei, jetzt, art } end
                        if math.abs(jetzt - groesse) > 0.3 then t:SetFont(datei, groesse, "OUTLINE") end
                    elseif alt[t] then t:SetFont(alt[t][1], alt[t][2], alt[t][3]); alt[t] = nil end
                end
            end
        end
    end
    setze(wert(PlayerFrame_GetHealthBar), 10); setze(wert(PlayerFrame_GetManaBar), 9)
    setze(hol("PetFrameHealthBar"), 8); setze(hol("PetFrameManaBar"), 7)
    setze(hol("TargetFrame", "TargetFrameContent", "TargetFrameContentMain", "HealthBarsContainer", "HealthBar"), 10)
    setze(hol("TargetFrame", "TargetFrameContent", "TargetFrameContentMain", "ManaBar"), 9)
end
local fz = CreateFrame("Frame")
fz:RegisterEvent("PLAYER_ENTERING_WORLD")
fz:SetScript("OnEvent", function() if not fz.takt then fz.takt = C_Timer.NewTicker(1, zahlen) end end)
LeistenStandardZahlen = zahlen

-- Entfernung zum Ziel (Addon RangeDisplay): lag hinter den Leisten. Sie kommt einmal links ueber die Umschalt-Leiste, unter den Chat,
-- und wird passend kleiner. Danach bleibt sie, wo der Spieler sie hinzieht. /leisten entfernung setzt sie erneut dorthin.
local function entfernung(erzwingen)
    LeistenStandardKonto = LeistenStandardKonto or {}
    if not LeistenStandardAktiv() or (LeistenStandardKonto.entfernung and not erzwingen) then return end
    local lib = LibStub and LibStub("AceAddon-3.0", true)
    local rd = lib and lib.GetAddon and lib:GetAddon("RangeDisplay", true)
    local d = rd and rd.db and rd.db.profile and rd.db.profile.units and rd.db.profile.units.playertarget
    local knopf = _G.BT4Button61   -- erste Taste der Leiste ueber der Hauptleiste links
    if not (d and knopf and wert(knopf.IsVisible, knopf)) then return end
    local l, o, s, u = wert(knopf.GetLeft, knopf), wert(knopf.GetTop, knopf), wert(knopf.GetEffectiveScale, knopf), wert(UIParent.GetEffectiveScale, UIParent)
    if not (l and o and s and u and u > 0) then return end
    d.point, d.relPoint, d.x, d.y = "BOTTOMLEFT", "BOTTOMLEFT", l * s / u, o * s / u + 4
    d.fontSize, d.frameWidth, d.frameHeight = 17, 84, 20
    if pcall(rd.applySettings, rd) then LeistenStandardKonto.entfernung = true end
end
local fe = CreateFrame("Frame")
fe:RegisterEvent("PLAYER_ENTERING_WORLD")
fe:SetScript("OnEvent", function() C_Timer.After(4, function() entfernung(false) end) end)   -- erst, wenn Bartender steht
LeistenStandardEntfernung = entfernung
