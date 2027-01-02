if not MichikusaKern.an("QuestFenster") then return end -- Orte in der Naehe erscheinen von selbst auf der Minikarte, ohne dass man auf der grossen Karte etwas gewaehlt hat (Wunsch vom 28.12.2026).
-- Damit es in der Stadt lesbar bleibt: je Sorte nur das Naechste, Lehrer nur fuer eigene Berufe, die eigene Klasse. Ueberfahren nennt den Ort, Klick fuehrt hin.
local QF = QuestFenster
local HOECHSTENS, GROESSE = 14, 16
local pins, wahl, halter, geschaut = {}, {}, nil, 0
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function an() local d = QuestFensterDB and QuestFensterDB.karte; return not (d and d.nahe == false) end
local function radius() local r = C_Minimap and ruf(C_Minimap.GetViewRadius); return r and r > 0 and r or nil end
local function ich()   -- Kontinent und Weltpunkt; im Dungeon verraet das Spiel nichts
    local karte = not (IsInInstance and ruf(IsInInstance)) and ruf(C_Map.GetBestMapForUnit, "player")
    local p = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    if p then return ruf(C_Map.GetWorldPosFromMapPos, karte, p) end
end
local function suche()   -- alle paar Sekunden: was liegt im Umkreis?
    wahl = {}
    local hk, w = ich()
    local r = radius()
    if not (an() and w and r and QF.NaheOrte) then return end
    local ziel, l = QF.Ziel(), {}
    for rang, s in ipairs(QF.NaheOrte()) do
        for _, o in ipairs(s.liste) do
            if o.nw == nil then local k, v = ruf(C_Map.GetWorldPosFromMapPos, o.k, CreateVector2D(o.x, o.y)); o.nk, o.nw = k, v or false end
            if o.nw and o.nk == hk then
                local d = math.sqrt((o.nw.x - w.x) ^ 2 + (o.nw.y - w.y) ^ 2)
                if d < r * 1.3 and not (ziel and ziel.name == o.name) then l[#l + 1] = { o = o, d = d, rang = rang, s = s, sorte = s.schl .. (s.je and s.je(o) or "") } end   -- das Ziel hat schon sein eigenes Zeichen
            end
        end
    end
    table.sort(l, function(a, b) if a.d ~= b.d then return a.d < b.d end return a.rang < b.rang end)
    local zahl = {}
    for _, e in ipairs(l) do
        local n = zahl[e.sorte] or 0
        if n < (e.s.max or 1) and #wahl < HOECHSTENS then zahl[e.sorte] = n + 1; wahl[#wahl + 1] = e end
    end
end
local function pin(i)
    if pins[i] then return pins[i] end
    local p = CreateFrame("Button", nil, halter); p:SetSize(GROESSE, GROESSE)
    p.bild = p:CreateTexture(nil, "ARTWORK"); p.bild:SetAllPoints()
    p:SetScript("OnEnter", function()
        local e = p.e; if not e then return end
        GameTooltip:SetOwner(p, "ANCHOR_LEFT"); GameTooltip:AddLine(e.o.name, 1, 0.82, 0)
        GameTooltip:AddLine(e.s.name .. (e.o.titel ~= "" and ": " .. e.o.titel or ""), 1, 1, 1)
        if e.o.zusatz ~= "" and e.o.zusatz ~= e.o.titel then GameTooltip:AddLine(e.o.zusatz, 0.8, 0.8, 0.8) end
        GameTooltip:AddLine(math.floor((e.weit or e.d) / 5 + 0.5) * 5 .. " Meter Luftlinie", 0.5, 0.8, 1); GameTooltip:AddLine("|cffffd166Klick:|r hinführen", 1, 1, 1); GameTooltip:Show()
    end)
    p:SetScript("OnLeave", function() GameTooltip:Hide() end)
    p:SetScript("OnClick", function()
        local o = p.e and p.e.o; if not o then return end
        QF.SetzeZiel({ k = o.k, x = o.x, y = o.y, name = o.name, titel = o.titel, zusatz = o.zusatz, bild = p.e.s.bild }); GameTooltip:Hide(); suche()
    end)
    pins[i] = p
    return p
end
local function setze()
    local _, w = ich()
    local r = #wahl > 0 and w and an() and radius()
    local n = 0
    if r then
        if not halter then halter = CreateFrame("Frame", "QuestFensterNaehe", Minimap); halter:SetAllPoints(Minimap); halter:SetFrameLevel(9100) end   -- ueber Questie (bis 9000), unter dem Ziel (9300) und dem Weitblick (9500)
        local b = ruf(GetCVar, "rotateMinimap") == "1" and (ruf(GetPlayerFacing) or 0) or 0
        local s, c, halb, schon = math.sin(b), math.cos(b), Minimap:GetWidth() / 2 / r, {}
        for _, e in ipairs(wahl) do
            local ost, nord = w.y - e.o.nw.y, e.o.nw.x - w.x   -- Weltpunkte: x nach Norden, y nach Westen
            e.weit = math.sqrt(ost * ost + nord * nord)
            if e.weit < r * 0.9 then
                local x, y = (ost * c + nord * s) * halb, (nord * c - ost * s) * halb
                for _ = 1, 3 do   -- zwei am selben Fleck stehen nebeneinander
                    local eng; for _, q in ipairs(schon) do if math.abs(q[1] - x) < 11 and math.abs(q[2] - y) < 11 then eng = q break end end
                    if not eng then break end
                    x = eng[1] + 13
                end
                schon[#schon + 1] = { x, y }; n = n + 1
                local p = pin(n)
                if p.e ~= e then p.e = e; p.bild:SetTexture(e.s.bild) end
                p.x, p.y = x, y; p:ClearAllPoints(); p:SetPoint("CENTER", halter, "CENTER", x, y); p:Show()
            end
        end
    end
    for i = n + 1, #pins do pins[i]:Hide(); pins[i].e = nil end
end
-- Questie malt Gasthaus und Flugmeister auch auf die Minikarte. Solange unsere da sind, bleiben die durchsichtig.
local weg = {}
local function doppelte()
    local d = QuestFensterDB and QuestFensterDB.karte
    local aus = an() and not (d and d.questieorte == true)
    for _, f in ipairs({ Minimap:GetChildren() }) do
        local m = f.isManualIcon and f.manualType
        local soll = aus and m and QF.AuchBeiUns and QF.AuchBeiUns[m] or false
        if soll then if f:GetAlpha() > 0 then f:SetAlpha(0); f:EnableMouse(false) end weg[f] = true
        elseif weg[f] then weg[f] = nil; if f:GetAlpha() == 0 then f:SetAlpha(1) end f:EnableMouse(true) end
    end
end
if Minimap then
    C_Timer.NewTicker(0.1, function()
        local t = GetTime()
        if t - geschaut >= 2 then geschaut = t; suche(); doppelte() end
        setze()
    end)
end
