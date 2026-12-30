if not MichikusaKern.an("QuestFenster") then return end -- Merkt sich die gelaufenen Wege (nur auf diesem Rechner) und fuehrt darauf zum Ziel, statt nur Luftlinie zu zeigen.
-- Raster aus 15-Meter-Feldern je Kontinent; je Feld eine Zahl: in welche der 8 Nachbarfelder man von hier gehen konnte.
-- Spruenge nach unten zaehlen nur in eine Richtung. Flug, Geist und Dungeons werden nicht aufgezeichnet.
local QF = QuestFenster
local FELD, HOECHSTENS, SUCHE = 15, 40000, 9000
local DX, DY = { 1, 1, 0, -1, -1, -1, 0, 1 }, { 0, 1, 1, 1, 0, -1, -1, -1 }
local LANG = { 1, 1.414, 1, 1.414, 1, 1.414, 1, 1.414 }
local M = 100000
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function schl(cx, cy) return (cx + 50000) * M + cy + 50000 end
local function lies(s) return math.floor(s / M) - 50000, s % M - 50000 end
local function hat(z, b) return math.floor(z / 2 ^ (b - 1)) % 2 == 1 end
local function netz(k)
    QuestFensterWege = QuestFensterWege or { an = true, n = 0, k = {} }
    if not QuestFensterWege.k[k] then QuestFensterWege.k[k] = {} end
    return QuestFensterWege.k[k]
end
local function hier()
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    local p = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    if not p then return end
    local k, w = ruf(C_Map.GetWorldPosFromMapPos, karte, p)
    if k and w then return k, w.x, w.y end
end
local ak, ax, ay, fiel = nil, nil, nil, false
local function merke()
    local w = QuestFensterWege
    if w and not w.an then return end
    if (UnitOnTaxi and ruf(UnitOnTaxi, "player")) or (UnitIsDeadOrGhost and ruf(UnitIsDeadOrGhost, "player")) or (IsInInstance and ruf(IsInInstance)) then ak = nil return end
    if IsFalling and ruf(IsFalling) then fiel = true end
    local k, x, y = hier()
    if not k then ak = nil return end
    local cx, cy = math.floor(x / FELD), math.floor(y / FELD)
    if ak == k and cx == ax and cy == ay then return end
    if ak == k and math.abs(cx - ax) <= 1 and math.abs(cy - ay) <= 1 then
        local n, s1, s2 = netz(k), schl(ax, ay), schl(cx, cy)
        for b = 1, 8 do
            if DX[b] == cx - ax and DY[b] == cy - ay then
                for _, e in ipairs({ { s1, b }, not fiel and { s2, (b + 3) % 8 + 1 } or nil }) do
                    local z = n[e[1]]
                    if not z and QuestFensterWege.n < HOECHSTENS then z = 0; QuestFensterWege.n = QuestFensterWege.n + 1 end
                    if z and not hat(z, e[2]) then n[e[1]] = z + 2 ^ (e[2] - 1) end
                end
            end
        end
    end
    ak, ax, ay, fiel = k, cx, cy, false
end
local function naechstes(n, x, y, weit)   -- naechstes bekanntes Feld
    local cx, cy, best, bd = math.floor(x / FELD), math.floor(y / FELD), nil, nil
    for i = -weit, weit do for j = -weit, weit do
        local d = i * i + j * j
        if d <= weit * weit and (not bd or d < bd) and n[schl(cx + i, cy + j)] then best, bd = schl(cx + i, cy + j), d end
    end end
    return best
end
-- Wegsuche (A*) mit einfachem Haufen
local function suche(n, von, nach)
    local zx, zy = lies(nach)
    local function rest(s) local x, y = lies(s); local a, b = math.abs(x - zx), math.abs(y - zy); return math.max(a, b) + 0.414 * math.min(a, b) end
    local kost, her, fertig, h, f = { [von] = 0 }, {}, {}, { von }, { rest(von) }
    local function rein(s, w)
        local i = #h + 1; h[i], f[i] = s, w
        while i > 1 do local p = math.floor(i / 2); if f[p] <= f[i] then break end; h[p], h[i], f[p], f[i] = h[i], h[p], f[i], f[p]; i = p end
    end
    local function raus()
        local s, l = h[1], #h
        h[1], f[1] = h[l], f[l]; h[l], f[l] = nil, nil; l = l - 1
        local i = 1
        while true do
            local c = i * 2
            if c > l then break end
            if c < l and f[c + 1] < f[c] then c = c + 1 end
            if f[i] <= f[c] then break end
            h[c], h[i], f[c], f[i] = h[i], h[c], f[i], f[c]; i = c
        end
        return s
    end
    local schritte = 0
    while #h > 0 and schritte < SUCHE do
        local s = raus()
        if s == nach then
            local l = { s }
            while her[s] do s = her[s]; table.insert(l, 1, s) end
            return l, kost[nach] * FELD
        end
        if not fertig[s] then
            fertig[s] = true; schritte = schritte + 1
            local z, x, y = n[s] or 0, lies(s)
            for b = 1, 8 do
                if hat(z, b) then
                    local t, w = schl(x + DX[b], y + DY[b]), kost[s] + LANG[b]
                    if n[t] or t == nach then if not kost[t] or w < kost[t] then kost[t], her[t] = w, s; rein(t, w + rest(t)) end end
                end
            end
        end
    end
end
local weg, wegZiel, wegZeit, wegX, wegY = nil, nil, -99, 0, 0
-- Liefert zum Ziel (Weltpunkt) den naechsten Punkt auf einem bekannten Weg, dazu Restlaenge und alle Punkte
function QF.AufSpur(k, zx, zy)
    if not (QuestFensterWege and QuestFensterWege.an) then return end
    local hk, x, y = hier()
    if not hk or hk ~= k then return end
    local luft = math.sqrt((zx - x) ^ 2 + (zy - y) ^ 2)
    if luft < 45 then return end   -- so nah reicht der gerade Pfeil
    local merk = ("%d/%.0f/%.0f"):format(k, zx, zy)
    local z, alt = QF.Ziel(), GetTime() - wegZeit
    -- ein Mitspieler bewegt sich staendig: dann hoechstens alle 4 Sekunden neu suchen, ausser das Ziel ist ein ganz anderes
    local geht = z and z.guid and wegZiel and alt < 4 and math.abs(zx - wegX) + math.abs(zy - wegY) < 120
    if not geht and merk ~= wegZiel or alt > 6 then
        wegZiel, wegZeit, weg, wegX, wegY = merk, GetTime(), nil, zx, zy
        local n = netz(k)
        local von, nach = naechstes(n, x, y, 3), naechstes(n, zx, zy, 5)
        if von and nach and von ~= nach then
            local l, lang = suche(n, von, nach)
            if l and lang < luft * 4 + 200 then
                weg = { lang = lang, k = k }
                for i, s in ipairs(l) do local a, b = lies(s); weg[i] = { (a + 0.5) * FELD, (b + 0.5) * FELD } end
            end
        end
    end
    if not weg then return end
    local nah, nd = 1, nil
    for i, p in ipairs(weg) do local d = (p[1] - x) ^ 2 + (p[2] - y) ^ 2; if not nd or d < nd then nah, nd = i, d end end
    local p = weg[math.min(#weg, nah + 3)]
    local letzter = weg[#weg]
    return p[1], p[2], math.max(0, #weg - nah) / math.max(1, #weg) * weg.lang + math.sqrt((letzter[1] - zx) ^ 2 + (letzter[2] - zy) ^ 2), weg
end
function QF.SpurBefehl(was)
    QuestFensterWege = QuestFensterWege or { an = true, n = 0, k = {} }
    if was == "weg" then QuestFensterWege = { an = QuestFensterWege.an, n = 0, k = {} }; weg = nil
    else QuestFensterWege.an = not QuestFensterWege.an end
    print("|cffffd100Quest-Fenster:|r Wege merken ist " .. (QuestFensterWege.an and "an" or "aus") .. ", " .. QuestFensterWege.n .. " Wegstücke gespeichert.")
end
C_Timer.NewTicker(0.4, merke)
