if not MichikusaKern.an("QuestFenster") then return end -- Weg zum Ziel als gelbe Striche auf der grossen Karte, vom Kontinent bis ins Gebiet hinein (Wunsch vom 28.12.2026).
-- Gilt fuer jedes Ziel, auch fuer Mitspieler, die sich bewegen, und steht genauso auf der Minikarte (Wunsch vom 28.12.2026).
-- Ist das Addon DungeonJournal da, wird dessen Wegenetz im Spiel Stueck fuer Stueck gefragt (nichts davon steckt hier drin). Sonst geht es grob
-- von Gebietsuebergang zu Gebietsuebergang. Uebergaenge: Carbonite, ueber OneForAll (GPL-3.0). Karte,x,y,Zielkarte
local QF = QuestFenster
local UEBERGANG = "1417,20.34,29.73,1424;1424,81.96,56.91,1417;1417,45.45,89.06,1437;1437,51.06,11.95,1417;1439,43.69,94.7,1440;1440,29.16,14.99,1439;1440,42.34,70.96,1442;1442,78.21,42.94,1440;1440,55.85,31.7,1448;1448,54.91,92.71,1440;1440,94.56,47.6,1447;1447,10.72,75.27,1440;1440,68.63,86.25,1413;1413,48.44,11.33,1440;1448,64.97,8.36,1450;1450,35.77,72.2,1448;1448,64.97,8.36,1452;1452,27.96,34.56,1448;1411,45.54,12.28,1454;1454,52.49,84.4,1411;1411,37.2,43,1413;1413,60.8,19.8,1411;1434,40.81,4.19,1431;1431,44.5,87.51,1434;1431,10.6,63.8,1436;1436,68.9,63,1431;1436,60.9,19,1429;1429,22.3,78.2,1436;1429,32.33,49.86,1453;1453,73.34,90.73,1429;1429,93.21,72.27,1433;1433,8.95,71.9,1429;1431,93.75,11.43,1433;1433,7.1,89.26,1431;1431,89.88,41.25,1430;1430,33.05,35.96,1431;1430,58.29,41.44,1435;1435,5.84,60.78,1430;1419,52.03,5.6,1435;1435,33.83,66.07,1419;1433,46.52,8.56,1428;1428,78.85,82.5,1433;1427,34.81,83.74,1428;1428,31.83,50.44,1427;1427,76.63,56.67,1418;1418,1.09,62.92,1427;1432,47.19,80.82,1418;1418,49.36,7.97,1432;1432,19.61,62.81,1426;1426,86.13,51.16,1432;1432,19.23,17.21,1426;1426,84.37,31.09,1432;1455,21.62,77.79,1426;1426,53.4,35.01,1455;1432,25.57,10.47,1437;1437,53.97,70.33,1432;1416,51.2,65.6,1424;1424,55.5,16.6,1416;1425,9.66,55.77,1424;1424,85.06,31.27,1425;1425,24.94,45.71,1422;1422,65.48,88.64,1425;1416,80.66,36.42,1422;1422,44.05,86.19,1416;1420,84.09,70.49,1422;1422,28.62,57.46,1420;1423,8.82,66.22,1422;1422,69.67,50.24,1423;1421,66.36,79.8,1424;1424,14.35,46.2,1421;1421,67.56,5.45,1420;1420,54.14,75.77,1421;1458,66.01,36.85,1420;1420,61.86,64.95,1458;1454,18,60.43,1413;1413,63.88,0,1454;1413,39.42,29.68,1442;1442,82.78,96.94,1413;1443,53.4,5.52,1442;1442,30.21,75.61,1443;1443,40.91,90.72,1444;1444,45.45,2.82,1443;1444,89.1,41.14,1441;1441,7.98,10.93,1444;1413,44.15,91.23,1441;1441,31.92,24.22,1413;1446,50.68,24.29,1441;1441,74.24,93.62,1446;1446,27.08,57.2,1449;1449,71.44,77.23,1446;1449,29.43,22.42,1451;1451,83.68,14.26,1449;1445,30.02,47.11,1413;1413,49.53,78.41,1445;1413,41.87,58.62,1412;1412,68.59,60.59,1413;1450,35.77,72.2,1452;1452,27.96,34.56,1450;1438,36.32,54.38,1457;1457,85.73,35.93,1438;1412,37.59,33.03,1456;1456,35.69,63.08,1412;1412,34.59,27.91,1456;1412,38.97,19.09,1456;1456,51.17,31.54,1412;1412,42.13,20.2,1456"
local KONTINENT = { [0] = 1415, [1] = 1414 }
local SCHRITT = 12   -- Meter zwischen zwei Stuetzpunkten der Linie
local route, arbeit, striche, blatt, gemalt = nil, nil, {}, nil, nil
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function an() local d = QuestFensterDB and QuestFensterDB.karte; return not (d and d.weg == false) end
local function weite(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end
local function ich()
    local k = ruf(C_Map.GetBestMapForUnit, "player")
    local p = k and ruf(C_Map.GetPlayerMapPosition, k, "player")
    if p then local w, v = ruf(C_Map.GetWorldPosFromMapPos, k, p); if v then return w, v.x, v.y, k end end
end
local function dicht(r)   -- gleichmaessige Stuetzpunkte und Gesamtlaenge
    local d, lang = {}, 0
    for i = 1, #r - 1 do
        local a, b = r[i], r[i + 1]
        local l = weite(a[1], a[2], b[1], b[2]); lang = lang + l
        local n = math.max(1, math.ceil(l / SCHRITT))
        for j = 0, n - 1 do d[#d + 1] = { a[1] + (b[1] - a[1]) * j / n, a[2] + (b[2] - a[2]) * j / n } end
    end
    d[#d + 1] = r[#r]
    return d, lang
end
local function zone(k, x, y)   -- Gebiet an einem Weltpunkt
    local kont = KONTINENT[k]
    local _, p = ruf(C_Map.GetMapPosFromWorldPos, k, CreateVector2D(x, y), kont)
    local i = p and ruf(C_Map.GetMapInfoAtPosition, kont, p.x, p.y)
    return type(i) == "table" and i.mapID or nil
end
local knoten
local function grob(k, x, y, zx, zy, karte)   -- ohne Wegenetz: kuerzeste Kette von Uebergaengen
    if not knoten then
        knoten = {}
        for m, a, b, z in UEBERGANG:gmatch("(%d+),([%d.]+),([%d.]+),(%d+)") do
            local w, v = ruf(C_Map.GetWorldPosFromMapPos, tonumber(m), CreateVector2D(a / 100, b / 100))
            if v then knoten[#knoten + 1] = { w = w, m = tonumber(m), z = tonumber(z), v.x, v.y } end
        end
    end
    local von, nach = zone(k, x, y) or karte, zone(k, zx, zy)
    if not nach or von == nach then return { { x, y }, { zx, zy } } end
    local n = #knoten
    local kosten, vor, fertig = {}, {}, {}
    for i, e in ipairs(knoten) do if e.w == k and (e.m == von or e.m == karte) then kosten[i] = weite(x, y, e[1], e[2]) end end
    local ende, best
    for _ = 1, n do
        local u, c
        for i = 1, n do if kosten[i] and not fertig[i] and (not c or kosten[i] < c) then u, c = i, kosten[i] end end
        if not u or best and c >= best then break end
        fertig[u] = true
        local e = knoten[u]
        if e.m == nach then local g = c + weite(e[1], e[2], zx, zy); if not best or g < best then ende, best = u, g end end
        for i, f in ipairs(knoten) do
            if not fertig[i] and f.w == k and (f.m == e.m or f.m == e.z and f.z == e.m) then
                local g = c + weite(e[1], e[2], f[1], f[2])
                if not kosten[i] or g < kosten[i] then kosten[i], vor[i] = g, u end
            end
        end
    end
    if not ende then return end
    local r = { { zx, zy } }
    while ende do table.insert(r, 1, { knoten[ende][1], knoten[ende][2] }); ende = vor[ende] end
    table.insert(r, 1, { x, y })
    return r
end
local function setzeEnde(zx, zy)   -- Ziel ist ein Stueck gewandert: nur das letzte Stueck neu
    for i = #route.d, route.fest + 1, -1 do route.d[i] = nil end
    local l = route.d[route.fest]
    local stueck = dicht({ l, { zx, zy } })
    for i = 2, #stueck do route.d[#route.d + 1] = stueck[i] end
    route.lang = route.grund + weite(l[1], l[2], zx, zy); route.zx, route.zy, route.karte = zx, zy, nil; gemalt = nil
end
local function fertig(a, r)
    arbeit = nil
    if not r then route = { k = a.k, zx = a.zx, zy = a.zy, nichts = true, zeit = GetTime() } return end
    local d, lang = dicht(r)
    lang = math.max(lang, a.genau and a.netz or 0)
    route = { k = a.k, zx = a.zx, zy = a.zy, bx = a.zx, by = a.zy, d = d, fest = #d, grund = lang, lang = lang, genau = a.genau, spur = a.spur, zeit = GetTime() }; gemalt = nil
    if QF.WegAuffrischen then QF.WegAuffrischen() end
end
local function weiter()   -- in kleinen Happen, damit nichts ruckelt
    local a, N = arbeit, ForeverDungeonJournal_NS
    if not a then return end
    if not (type(N) == "table" and type(N.WalkNetAim) == "function" and type(N.WalkNetWarm) == "function") or a.k ~= 0 and a.k ~= 1 then fertig(a, grob(a.k, a.x, a.y, a.zx, a.zy, a.karte)) return end
    if not a.warm then
        local ok = ruf(N.WalkNetWarm, a.x, a.y, a.zx, a.zy, a.k, 400)
        a.takte = (a.takte or 0) + 1
        if ok == true then a.warm = true; a.px, a.py = a.x, a.y; a.r = { { a.x, a.y } }
        elseif ok == "none" or ok == nil or a.takte > 600 then fertig(a, grob(a.k, a.x, a.y, a.zx, a.zy, a.karte)) end
        return
    end
    for _ = 1, 12 do
        local p, rest = ruf(N.WalkNetAim, { netTrust = true }, a.zx, a.zy, a.px, a.py, a.k)
        local x, y = type(p) == "table" and (p[1] or p.x), type(p) == "table" and (p[2] or p.y)
        local neu = x and y and x .. "/" .. y
        a.da = a.da or {}; a.netz = a.netz or type(rest) == "number" and rest   -- Laenge laut Netz, die gezeichnete Linie kuerzt Kurven ab
        if not neu or a.da[neu] or #a.r > 400 then   -- angekommen oder im Kreis: der Rest geht geradeaus
            a.genau = #a.r > 1
            local rest = weite(a.px, a.py, a.zx, a.zy)
            if not a.genau and rest > 400 or rest > 1200 then   -- Netz endet zu frueh
                local g = grob(a.k, a.px, a.py, a.zx, a.zy, #a.r == 1 and a.karte or nil)
                if g then for i = 2, #g do a.r[#a.r + 1] = g[i] end else a.r[#a.r + 1] = { a.zx, a.zy } end
            else a.r[#a.r + 1] = { a.zx, a.zy } end
            fertig(a, a.r) return
        end
        a.da[neu] = true; a.px, a.py = x, y; a.r[#a.r + 1] = { x, y }
    end
end
local function strich(i)
    if not striche[i] then
        local u, o = blatt:CreateLine(nil, "BORDER"), blatt:CreateLine(nil, "ARTWORK")
        u:SetColorTexture(0.12, 0.07, 0, 0.28); o:SetColorTexture(1, 0.86, 0.25, 0.8)   -- fein und zurueckhaltend (Wunsch vom 28.12.2026)
       ; striche[i] = { u, o }
    end
    return striche[i]
end
local function weg_(ab) for i = ab, #striche do striche[i][1]:Hide(); striche[i][2]:Hide() end end
local function male(naechster)
    local c, karte = WorldMapFrame:GetCanvas(), WorldMapFrame:GetMapID()
    local b, h, s = c:GetWidth(), c:GetHeight(), c:GetScale()
    if not (b and b > 0 and s and s > 0) then return end
    if not blatt then blatt = CreateFrame("Frame", "QuestFensterRoute", c); blatt:SetAllPoints(c); blatt:SetFrameStrata("HIGH"); blatt:SetFrameLevel(2400); if QF.EigenesBlatt then QF.EigenesBlatt(blatt) end end
    blatt:Show()
    if route.karte ~= karte then   -- Stuetzpunkte auf diese Karte umrechnen, nur einmal je Karte
        route.karte, route.p = karte, {}
        for i, w in ipairs(route.d) do
            local _, p = ruf(C_Map.GetMapPosFromWorldPos, route.k, CreateVector2D(w[1], w[2]), karte)
            route.p[i] = p and p.x > 0 and p.x < 1 and p.y > 0 and p.y < 1 and { p.x * b, p.y * h } or false
        end
    end
    local STRICH, LUECKE, n = 9 / s, 6 / s, 0
    local sx, sy, lx, ly, len, malt = nil, nil, nil, nil, 0, true
    local function zieh(x1, y1, x2, y2)
        if n >= 420 then return end
        n = n + 1; local t = strich(n)
        for j = 1, 2 do t[j]:SetThickness((j == 1 and 2.4 or 1.3) / s); t[j]:SetStartPoint("TOPLEFT", c, x1, -y1); t[j]:SetEndPoint("TOPLEFT", c, x2, -y2); t[j]:Show() end
    end
    for i = naechster or 1, #route.p do
        local p = route.p[i]
        if not p then if sx and malt and lx and len > 0 then zieh(sx, sy, lx, ly) end sx, lx, len, malt = nil, nil, 0, true
        elseif not sx then sx, sy, lx, ly, len, malt = p[1], p[2], p[1], p[2], 0, true
        else
            local l = weite(lx, ly, p[1], p[2])
            while l > 0 and len + l >= (malt and STRICH or LUECKE) do   -- Strichende liegt auf diesem Stueck
                local t = ((malt and STRICH or LUECKE) - len) / l
                local ex, ey = lx + (p[1] - lx) * t, ly + (p[2] - ly) * t
                if malt then zieh(sx, sy, ex, ey) end
                malt = not malt; sx, sy, lx, ly, len = ex, ey, ex, ey, 0
                l = weite(lx, ly, p[1], p[2])
            end
            len = len + l; lx, ly = p[1], p[2]
        end
    end
    if sx and malt and lx and len > 0 then zieh(sx, sy, lx, ly) end
    weg_(n + 1)
end
local function auf() return WorldMapFrame and WorldMapFrame:IsShown() and WorldMapFrame.GetCanvas and WorldMapFrame:GetMapID() end
function QF.Route() if route and route.d and not route.nichts then return route.lang, route.genau end end   -- Laenge in Metern, true = auf Strassen
local function nah(x, y, von, bis)   -- Stuetzpunkt, der einem Punkt am naechsten liegt
    local best, bi
    for i = math.max(1, von or 1), math.min(#route.d, bis or #route.d) do local p = route.d[i]; local d = weite(x, y, p[1], p[2]); if not best or d < best then best, bi = d, i end end
    return bi, best
end
local VORAUS = 25   -- so viele Meter schaut der Pfeil auf dem gelben Weg voraus
function QF.RoutePunkt(w, x, y)   -- naechste Stelle auf dem gelben Weg, nach der sich der Pfeil richtet (Wunsch vom 28.12.2026); nil ohne Weg
    if not (route and route.d and not route.nichts and route.k == w and an()) then return end
    local i = nah(x, y, route.ab and route.ab - 12, route.ab and route.ab + 25)
    if not i then return end
    while i < #route.d and weite(x, y, route.d[i][1], route.d[i][2]) < VORAUS do i = i + 1 end
    return route.d[i][1], route.d[i][2]
end
local RUCK = 200   -- so weit darf ein Ziel wandern, bis der ganze Weg neu gesucht wird
function QF.RouteRechnen()   -- wird auch von der Wegbeschreibung (M) angestossen
    local k, zx, zy = QF.Zielpunkt()
    local w, x, y, karte = ich()
    if not (k and w == k and an()) or weite(x, y, zx, zy) < 40 then route = nil; arbeit = nil return end
    local spur = QF.WegPunkte and QF.WegPunkte()
    if spur and #spur > 1 then   -- schon einmal gelaufen: diesen Weg nehmen
        arbeit = nil
        if not route or route.spur ~= spur then
            local l = {}
            for i, p in ipairs(spur) do l[i] = { p[1], p[2] } end
            l[#l + 1] = { zx, zy }
            fertig({ k = k, zx = zx, zy = zy, spur = spur, genau = true }, l)
        end
    elseif route and route.spur then route = nil end
    if arbeit and (arbeit.k ~= k or weite(arbeit.zx, arbeit.zy, zx, zy) > RUCK) then arbeit = nil end   -- wichtig: ein laufender Mitspieler darf die Suche nicht jede Sekunde neu starten
    local neu = not route
    if route and (route.k ~= k or weite(route.zx, route.zy, zx, zy) > 1.5 * RUCK) then route = nil; neu = true end   -- anderes Ziel
    if route and route.nichts then
        neu = GetTime() - route.zeit >= 20
    elseif route then
        if route.zx ~= zx or route.zy ~= zy then setzeEnde(zx, zy) end
        local bi, ab = nah(x, y); route.ab = bi
        neu = not route.spur and GetTime() - route.zeit >= 5 and (ab >= 70 or weite(route.bx, route.by, zx, zy) > RUCK)   -- vom Weg ab oder Ziel weit gewandert; der alte Weg bleibt so lange stehen
    end
    if neu and not arbeit then
        local a = { k = k, x = x, y = y, zx = zx, zy = zy, karte = karte }
        if not route or route.nichts then fertig(a, grob(k, x, y, zx, zy, karte)) end   -- sofort eine grobe Linie, bis der Weg ueber die Strassen gefunden ist
        arbeit = a
    end
end
-- Derselbe Weg auf der Minikarte, auch im Weitblick (Umgebung.lua)
local mini, mstriche = nil, {}
local function maleMini()
    local n = 0
    local w, x, y = ich()
    if route and route.d and w == route.k and an() then
        local weitblick = QF.Weitblick and QF.Weitblick()
        if weitblick == 0 then weitblick = nil end
        local r = weitblick or C_Minimap and ruf(C_Minimap.GetViewRadius)
        if r and r > 0 then
            if not mini then mini = CreateFrame("Frame", "QuestFensterMiniRoute", Minimap); mini:SetAllPoints(Minimap) end
            local ebene = weitblick and 9600 or 9080   -- Weitblick liegt auf 9500, unsere Orte auf 9100
            if mini.ebene ~= ebene then mini.ebene = ebene; mini:SetFrameLevel(ebene) end
            local b = not weitblick and ruf(GetCVar, "rotateMinimap") == "1" and (ruf(GetPlayerFacing) or 0) or 0
            local s, c, halb = math.sin(b), math.cos(b), Minimap:GetWidth() / 2 / r
            -- Punkte aus einfachen Bildern statt Linien: Linien waren auf der Minikarte im Spiel nicht zu sehen (28.12.2026). Drei dicht beieinander, dann eine Luecke.
            local PUNKT, rand = 2.2 / halb, Minimap:GetWidth() / 2 * 0.88
            local d = route.d
            local i = nah(x, y, route.ab and route.ab - 12, route.ab and route.ab + 25)
            if not route.m or route.mzahl ~= #d or route.mende ~= d[#d] then   -- Meter ab Start je Stuetzpunkt, damit die Striche am Boden stehen bleiben
                route.m, route.mzahl, route.mende = { 0 }, #d, d[#d]
                for j = 2, #d do route.m[j] = route.m[j - 1] + weite(d[j - 1][1], d[j - 1][2], d[j][1], d[j][2]) end
            end
            local m = route.m
            local function bei(meter)
                while i < #d and m[i + 1] < meter do i = i + 1 end
                local a, z = d[i], d[math.min(i + 1, #d)]
                local l = (m[i + 1] or m[i]) - m[i]
                local t = l > 0 and math.max(0, math.min(1, (meter - m[i]) / l)) or 0
                local ost, nord = y - (a[2] + (z[2] - a[2]) * t), a[1] + (z[1] - a[1]) * t - x
                return (ost * c + nord * s) * halb, (nord * c - ost * s) * halb
            end
            local nr, grenze = math.ceil(m[i] / PUNKT), math.min(m[#d], m[i] + 3 * r)
            while nr * PUNKT < grenze and n < 150 do
                if nr % 5 < 3 then
                    local x1, y1 = bei(nr * PUNKT)
                    if x1 * x1 + y1 * y1 < rand * rand and x1 * x1 + y1 * y1 > 36 then   -- der eigene Pfeil in der Mitte bleibt frei
                        n = n + 1
                        local p = mstriche[n]
                        if not p then p = mini:CreateTexture(nil, "OVERLAY"); p:SetTexture("Interface\\Buttons\\WHITE8X8"); p:SetVertexColor(1, 0.86, 0.2, 1); p:SetSize(2, 2); mstriche[n] = p end
                        p:ClearAllPoints(); p:SetPoint("CENTER", mini, "CENTER", x1, y1); p:Show()
                    end
                end
                nr = nr + 1
            end
        end
    end
    for i = n + 1, #mstriche do mstriche[i]:Hide() end
end
local letzte, takt = 0, 0
C_Timer.NewTicker(0.05, function()
    if GetTime() - letzte >= 1 then letzte = GetTime(); QF.RouteRechnen() end
    if arbeit then weiter() end
    takt = takt + 1
    if Minimap and takt % 2 == 0 then
        local ok, f = pcall(maleMini)
        if not ok and QuestFensterDB then QuestFensterDB.routeFehler = tostring(f):sub(1, 200) end   -- damit man nach einem /reload nachsehen kann
    end
    if QuestFensterDB and GetTime() == letzte then
        local n = 0; for _, l in ipairs(mstriche) do if l:IsShown() then n = n + 1 end end
        QuestFensterDB.routeStand = (route and (route.nichts and "nichts" or "Weg " .. math.floor(route.lang or 0) .. (route.genau and " Strasse" or " grob") .. (route.spur and " Spur" or "")) or "kein Ziel") .. (arbeit and ", rechnet" or "") .. ", Minikarte " .. n .. " Punkte" .. (mini and (mini:IsVisible() and ", sichtbar" or ", verdeckt") .. ", Ebene " .. tostring(mini:GetFrameStrata()) .. " " .. tostring(mini:GetFrameLevel()) or "")
    end
    if not auf() then gemalt = nil return end
    if not (an() and route and route.d) then weg_(1); gemalt = nil return end
    local c = WorldMapFrame:GetCanvas()
    local merk = WorldMapFrame:GetMapID() .. "/" .. tostring(c:GetScale()) .. "/" .. tostring(route.ab) .. "/" .. route.zeit
    if merk ~= gemalt then gemalt = merk; male(route.ab) end
end)
