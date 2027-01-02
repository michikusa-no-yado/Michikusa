if not MichikusaKern.an("QuestFenster") then return end -- Weitblick: Die Minikarte des Spiels laesst sich nicht weiter herauszoomen, da sperrt das Spiel. Dreht man am Anschlag weiter, legt sich
-- hier die Gebietskarte rund ueber die Minikarte, mit dir in der Mitte: zwei Stufen Gebiet, eine Stufe Kontinent. Zurueckdrehen schliesst sie.
local QF = QuestFenster
local STUFEN = { { 450, "450 Meter ringsum" }, { 1000, "1 km ringsum" }, { 2600, "2,6 km ringsum", kontinent = true } }
local stufe, f, stand, zeigBis = 0, nil, nil, 0
local teile, marken = {}, {}
local abgabe, abgabeZeit
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function ort(kontinent)   -- Karte, eigene Stelle (0 bis 1), Breite und Hoehe der Karte in Metern
    local k = ruf(C_Map.GetBestMapForUnit, "player")
    if not k then return end
    local p = ruf(C_Map.GetPlayerMapPosition, k, "player")
    if not (p and p.x and p.y) then return end   -- in Dungeons verraet das Spiel die Stelle nicht
    local x, y = p.x, p.y
    if kontinent then
        local i, n = ruf(C_Map.GetMapInfo, k), 0
        local kont, welt = ruf(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(x, y))
        while i and i.mapType and i.mapType > 2 and i.parentMapID and i.parentMapID > 0 and n < 5 do k = i.parentMapID; i = ruf(C_Map.GetMapInfo, k); n = n + 1 end
        local _, q = ruf(C_Map.GetMapPosFromWorldPos, kont, welt, k)
        if not (i and i.mapType == 2 and q) then return end
        x, y = q.x, q.y
    end
    local _, a = ruf(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(0, 0))
    local _, b = ruf(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(1, 1))
    if not (a and b) then return end
    local breit, hoch = math.abs(a.y - b.y), math.abs(a.x - b.x)
    if breit < 1 or hoch < 1 then return end
    return k, x, y, breit, hoch
end
local function teil(i)
    if not teile[i] then
        local t = f:CreateTexture(nil, "ARTWORK")
        if t.AddMaskTexture and f.maske then t:AddMaskTexture(f.maske) end
        teile[i] = t
    end
    return teile[i]
end
local function ladeKarte(k)   -- Kacheln der Karte und aufgedeckte Gebiete wie auf der grossen Karte; Lage in Kartenpunkten
    local schichten = ruf(C_Map.GetMapArtLayers, k)
    local s, bilder, n = schichten and schichten[1], ruf(C_Map.GetMapArtLayerTextures, k, 1), 0
    if not (s and bilder and s.layerWidth and s.layerWidth > 0) then return end
    local tb, th = s.tileWidth, s.tileHeight
    local spalten = math.ceil(s.layerWidth / tb)
    local function setze(datei, x, y, b, h, u, v, ebene)
        n = n + 1
        local t = teil(n)
        t:SetTexture(datei); t:SetTexCoord(0, u, 0, v); t:SetDrawLayer("ARTWORK", ebene)
        t.x, t.y, t.b, t.h = x, y, b, h
    end
    for i, datei in ipairs(bilder) do
        local sp, ze = (i - 1) % spalten, math.floor((i - 1) / spalten)
        setze(datei, sp * tb, ze * th, tb, th, 1, 1, 0)
    end
    for _, e in ipairs(C_MapExplorationInfo and ruf(C_MapExplorationInfo.GetExploredMapTextures, k) or {}) do
        if not e.isShownByMouseOver then
            local breit, hoch = math.ceil(e.textureWidth / tb), math.ceil(e.textureHeight / th)
            for j = 1, hoch do
                for i = 1, breit do
                    local b = i < breit and tb or (e.textureWidth % tb == 0 and tb or e.textureWidth % tb)
                    local h = j < hoch and th or (e.textureHeight % th == 0 and th or e.textureHeight % th)
                    local db, dh = 16, 16
                    while db < b do db = db * 2 end
                    while dh < h do dh = dh * 2 end
                    if i < breit then db = tb end
                    if j < hoch then dh = th end
                    setze(e.fileDataIDs[(j - 1) * breit + i], e.offsetX + tb * (i - 1), e.offsetY + th * (j - 1), b, h, b / db, h / dh, e.isDrawOnTopLayer and 2 or 1)
                end
            end
        end
    end
    for i = n + 1, #teile do teile[i]:Hide(); teile[i].b = nil end
    return { k = k, b = s.layerWidth, h = s.layerHeight, n = n }
end
local function marke(i, datei, x, y, g, r, gr, bl)
    local m = marken[i]
    if not m then m = f:CreateTexture(nil, "OVERLAY"); marken[i] = m end
    m:SetTexture(datei); m:SetVertexColor(r or 1, gr or 1, bl or 1); m:SetSize(g, g); m:ClearAllPoints(); m:SetPoint("CENTER", f, "CENTER", x, y); m:Show()
end
function QF.Weitblick() local s = f and f:IsShown() and STUFEN[stufe]; return s and s[1] or nil end   -- Meter bis zum Rand, sonst nil
local function schliesse() stufe, stand = 0, nil; if f then f:Hide() end end
local function zeichne()
    local s = STUFEN[stufe]
    if not (s and f) then return end
    local k, x, y, breit, hoch = ort(s.kontinent)
    if not k then schliesse() return end
    if not stand or stand.k ~= k then stand = ladeKarte(k); if not stand then schliesse() return end end
    local radius = Minimap:GetWidth() / 2
    local proMeter = radius / s[1]
    local fx, fy = breit * proMeter / stand.b, hoch * proMeter / stand.h   -- Bildschirm je Kartenpunkt
    local ox, oy = -x * breit * proMeter, y * hoch * proMeter
    for i = 1, stand.n do
        local t = teile[i]
        local l, o, b, h = ox + t.x * fx, oy - t.y * fy, t.b * fx, t.h * fy
        if l < radius and l + b > -radius and o > -radius and o - h < radius then   -- nur was in den Kreis ragt
            t:ClearAllPoints(); t:SetPoint("TOPLEFT", f, "CENTER", l, o); t:SetSize(b, h); t:Show()
        else t:Hide() end
    end
    local n = 0
    local function punkt(px, py, datei, g, r, gr, bl, amRand)
        local dx, dy = (px - x) * breit * proMeter, -(py - y) * hoch * proMeter
        local d, rand = math.sqrt(dx * dx + dy * dy), radius - 9
        if d > rand then if not amRand then return end dx, dy = dx / d * rand, dy / d * rand end
        n = n + 1; marke(n, datei, dx, dy, g, r, gr, bl)
    end
    local function aufKarte(o)
        if o.k == k then return o.x, o.y end
        local kont, welt = ruf(C_Map.GetWorldPosFromMapPos, o.k, CreateVector2D(o.x, o.y))
        local _, q = ruf(C_Map.GetMapPosFromWorldPos, kont, welt, k)
        if q then return q.x, q.y end
    end
    if QF.Orte then
        for _, schl in ipairs({ "gasthaus", "flug" }) do
            for _, o in ipairs(QF.Orte(schl)) do
                local px, py = aufKarte(o)
                if px then punkt(px, py, "Interface\\Minimap\\Tracking\\" .. (schl == "flug" and "FlightMaster" or "Innkeeper"), 13) end
            end
        end
    end
    if QF.QuestOrte then   -- eigene Fragezeichen im richtigen Massstab, weil die von Questie hier verdeckt sind
        if not abgabe or GetTime() - abgabeZeit > 3 then abgabe, abgabeZeit = ruf(QF.QuestOrte, "abgabe") or {}, GetTime() end
        for _, o in ipairs(abgabe) do
            local px, py
            if o.k and o.x then px, py = aufKarte(o) end
            if px then punkt(px, py, "Interface\\GossipFrame\\ActiveQuestIcon", 14) end
        end
    end
    for i = 1, 4 do
        local p = ruf(C_Map.GetPlayerMapPosition, k, "party" .. i)
        if p and p.x then punkt(p.x, p.y, "Interface\\CharacterFrame\\TempPortraitAlphaMask", 8, 0.3, 0.6, 1, true) end
    end
    local z = QF.Ziel()
    if z then
        local px, py = aufKarte(z)
        if px then punkt(px, py, "Interface\\CharacterFrame\\TempPortraitAlphaMask", z.bild and 19 or 9, 1, 0.82, 0, true); if z.bild then punkt(px, py, z.bild, 14, 1, 1, 1, true) end end
    end
    for i = n + 1, #marken do marken[i]:Hide() end
    local blick = ruf(GetPlayerFacing)
    if blick then f.pfeil:SetRotation(blick) end
    f.text:SetAlpha(GetTime() < zeigBis and 1 or 0)
end
local function baue()
    f = CreateFrame("Frame", "QuestFensterUmgebung", Minimap)
    f:SetAllPoints(Minimap); f:SetFrameLevel(9500)   -- Questie zeichnet seine Zeichen auf Ebene 2016 bis 9000; darunter laegen sie im falschen Massstab auf dieser Karte
    f:EnableMouse(true); if f.SetHitRectInsets then local r = Minimap:GetWidth() * 0.15; f:SetHitRectInsets(r, r, r, r) end   -- keine Hinweise und kein Klick auf Verdecktes; die Knoepfe am Rand bleiben frei
    if f.CreateMaskTexture then
        f.maske = f:CreateMaskTexture(); f.maske:SetAllPoints()
        f.maske:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    end
    f.grund = f:CreateTexture(nil, "BACKGROUND"); f.grund:SetAllPoints(); f.grund:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); f.grund:SetVertexColor(0.16, 0.13, 0.09)
    f.pfeil = f:CreateTexture(nil, "OVERLAY", nil, 7); f.pfeil:SetTexture("Interface\\Minimap\\MinimapArrow"); f.pfeil:SetPoint("CENTER"); f.pfeil:SetSize(28, 28)
    f.text = f:CreateFontString(nil, "OVERLAY"); f.text:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE"); f.text:SetPoint("BOTTOM", 0, 16)
    f:Hide()
end
local function dreh(d)
    if d < 0 then
        if stufe == 0 and QF.minikarteZoom ~= 0 then return end   -- das Spiel hat in diesem Dreh selbst noch gezoomt
        if stufe >= #STUFEN then return end
        if not ort(STUFEN[stufe + 1].kontinent) then return end
        if not f then baue() end
        stufe = stufe + 1
    elseif stufe > 0 then
        stufe = stufe - 1
        if ruf(Minimap.GetZoom, Minimap) ~= 0 then pcall(Minimap.SetZoom, Minimap, 0) end   -- das Spiel zoomt sonst gleichzeitig hinein
        if stufe == 0 then schliesse() return end
    else return end
    f.text:SetText("|cffffd100" .. STUFEN[stufe][2] .. "|r"); zeigBis = GetTime() + 2
    f:Show(); zeichne()
end
if Minimap and Minimap.HookScript then
    Minimap:HookScript("OnMouseWheel", function(_, d)
        dreh(d); QF.minikarteZoom = ruf(Minimap.GetZoom, Minimap)
    end)
    C_Timer.NewTicker(0.1, function()
        QF.minikarteZoom = ruf(Minimap.GetZoom, Minimap)
        if stufe > 0 then zeichne() end
    end)
end
function QF.WeitblickStufe() return stufe end   -- eigener Name: hiess frueher auch Weitblick und meldete der Linie "0 Meter", darum fehlte sie auf der Minikarte
-- Nach dem Zoomen rechnen die Zeichen anderer Addons (Questie, GatherMate2 ...) manchmal noch mit dem alten Ausschnitt und bleiben falsch
-- stehen, bis man sich bewegt. Kurz danach einmal neu setzen lassen, ueber die Meldung, die ihre Kartenbibliothek dafuer kennt.
local function neuSetzen()
    local dreht = ruf(GetCVar, "rotateMinimap")
    local libs = {}
    if LibStub then libs[1] = ruf(LibStub, "HereBeDragons-Pins-2.0", true) end
    if type(QuestieLoader) == "table" then libs[#libs + 1] = ruf(QuestieLoader.ImportModule, QuestieLoader, "HBDPins") end
    for _, l in pairs(libs) do
        local r = type(l) == "table" and l.updateFrame
        local h = r and r.GetScript and r:GetScript("OnEvent")
        if h and dreht then pcall(h, r, "CVAR_UPDATE", "rotateMinimap", dreht) end
    end
end
if Minimap then
    local e = CreateFrame("Frame"); e:RegisterEvent("MINIMAP_UPDATE_ZOOM")
    e:SetScript("OnEvent", function() C_Timer.After(0.15, neuSetzen); C_Timer.After(0.6, neuSetzen) end)
end

-- Knopf aussen am Kreis, links oben: zurueck zur gewohnten Ansicht, egal wie weit herausgezoomt ist. Rechtsklick merkt sich die jetzige Ansicht.
-- Haengt am Bildschirm statt an der Minikarte, damit Sammel-Addons fuer Minikartenknoepfe ihn nicht einpacken.
local zurueck
local function normal()
    if stufe > 0 then schliesse() end
    local z = QuestFensterDB and tonumber(QuestFensterDB.minikarte) or 2
    local letzte = (ruf(Minimap.GetZoomLevels, Minimap) or 6) - 1
    pcall(Minimap.SetZoom, Minimap, math.max(0, math.min(letzte, z)))
    QF.minikarteZoom = ruf(Minimap.GetZoom, Minimap)
end
local function merke()
    if stufe > 0 then print("|cffffd100Quest-Fenster:|r Zoom erst auf die normale Minikarte, dann rechts klicken.") return end
    QuestFensterDB = QuestFensterDB or {}; QuestFensterDB.minikarte = ruf(Minimap.GetZoom, Minimap)
    print("|cffffd100Quest-Fenster:|r Diese Ansicht ist jetzt deine normale Minikarte.")
end
local function baueZurueck()
    zurueck = CreateFrame("Button", "QuestFensterMinikarteNormal", UIParent)
    zurueck:SetSize(24, 24); zurueck:SetFrameStrata("MEDIUM"); zurueck:SetFrameLevel(50)
    local r = Minimap:GetWidth() / 2 + 7
    zurueck:SetPoint("CENTER", Minimap, "CENTER", -r * 0.82, r * 0.57)
    zurueck.grund = zurueck:CreateTexture(nil, "BACKGROUND"); zurueck.grund:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); zurueck.grund:SetVertexColor(0.95, 0.72, 0.25); zurueck.grund:SetAllPoints()
    zurueck.innen = zurueck:CreateTexture(nil, "BORDER"); zurueck.innen:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); zurueck.innen:SetVertexColor(0.1, 0.09, 0.08); zurueck.innen:SetPoint("CENTER"); zurueck.innen:SetSize(20, 20)
    zurueck.pfeil = zurueck:CreateTexture(nil, "ARTWORK"); zurueck.pfeil:SetTexture("Interface\\Minimap\\MinimapArrow"); zurueck.pfeil:SetPoint("CENTER"); zurueck.pfeil:SetSize(22, 22)
    if zurueck.RegisterForClicks then zurueck:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    zurueck:SetScript("OnClick", function(_, taste) if taste == "RightButton" then merke() else normal() end end)
    zurueck:SetScript("OnEnter", function()
        GameTooltip:SetOwner(zurueck, "ANCHOR_LEFT"); GameTooltip:AddLine("Normale Ansicht", 1, 0.82, 0)
        GameTooltip:AddLine("|cffffd166Klick:|r zurück zu deiner gewohnten Minikarte", 1, 1, 1); GameTooltip:AddLine("|cffffd166Rechtsklick:|r jetzige Ansicht als normal merken", 1, 1, 1)
        if zurueck.zeigt == true then GameTooltip:AddLine("Der Pfeil zeigt zu deinem Ziel. Grün: du läufst richtig.", 0.3, 1, 0.3) end
        GameTooltip:Show()
    end)
    zurueck:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
if Minimap then
    C_Timer.NewTicker(1, function()
        if not zurueck then baueZurueck() end
        zurueck:SetShown(ruf(Minimap.IsVisible, Minimap) == true)
    end)
    C_Timer.NewTicker(0.05, function()   -- der Pfeil im Knopf zeigt zum Ziel und faerbt sich wie der im Quest-Fenster (Wunsch vom 28.12.2026)
        if not (zurueck and zurueck:IsShown() == true) then return end
        local winkel, r, g, b
        if QF.PfeilStand then winkel, r, g, b = QF.PfeilStand() end
        zurueck.pfeil:SetRotation(winkel or 0); zurueck.pfeil:SetVertexColor(r or 1, g or 1, b or 1)
        zurueck.zeigt = winkel ~= nil
    end)
end
