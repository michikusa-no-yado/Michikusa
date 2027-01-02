if not MichikusaKern.an("QuestFenster") then return end -- Ziele rundum (Wunsch vom 28.12.2026): Schiffe, Zeppeline und Tiefenbahn auf der Karte anklicken; Ziele mit der Gruppe teilen; jede Markierung
-- steht auch im Quest-Fenster und laesst sich dort loeschen; Erledigtes (gekauft, angesprochen, angekommen) verschwindet von selbst.
local QF = QuestFenster
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function sag(t) print("|cffffd100Quest-Fenster:|r " .. t) end
local function welt(k, x, y) local w, p = ruf(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(x, y)); if p then return w, p.x, p.y end end
local function weit(z)   -- Meter bis zum Ziel, nil auf einem anderen Kontinent
    local k = ruf(C_Map.GetBestMapForUnit, "player")
    local p = k and ruf(C_Map.GetPlayerMapPosition, k, "player")
    if not p then return end
    local a, x, y = welt(k, p.x, p.y); local b, zx, zy = welt(z.k, z.x, z.y)
    if x and zx and a == b then return math.sqrt((x - zx) ^ 2 + (y - zy) ^ 2) end
end
local function anzahl(nr) return ruf(C_Item and C_Item.GetItemCount or GetItemCount, nr) or 0 end
-- 1) Setzen: bei einer Ware merken, wie viele man schon hat
local setze = QF.SetzeZiel
function QF.SetzeZiel(z)
    if z and z.ware then z.stand = anzahl(z.ware) end
    setze(z)
end
-- 2) Erledigt: weg damit
local function fertig(warum) QF.ZielLoeschen(); if warum then sag(warum) end end
local function tasche()
    local z = QF.Ziel()
    if not (z and z.ware) then return end
    local n = anzahl(z.ware)
    if not z.stand or n < z.stand then z.stand = n return end   -- verkauft oder verbraucht: ab hier zaehlen
    if n >= z.stand + (z.noch or 1) then fertig((z.warenname or "Die Ware") .. " ist in deiner Tasche, das Ziel ist erledigt.") end
end
local function gespraech()   -- Haendler ohne bestimmte Ware, Lehrer, Flugmeister, Bank ...: ansprechen genuegt
    local z = QF.Ziel()
    if not z or z.guid or z.ware then return end
    local n, m = ruf(UnitName, "npc"), weit(z)
    if n and n == z.name or m and m < 12 then fertig() end
end
-- 3) Markierung des Spiels (von Hand auf der Karte oder von einem anderen Addon) ins Fenster uebernehmen, damit man sie dort sieht und loeschen kann
local neu, seit, da = nil, 0, 0
local function gleich(z, k, x, y)
    if z.k == k then return math.abs(z.x - x) + math.abs(z.y - y) < 0.004 end
    local a, ax, ay = welt(z.k, z.x, z.y); local b, bx, by = welt(k, x, y)
    return ax ~= nil and bx ~= nil and a == b and math.abs(ax - bx) + math.abs(ay - by) < 25
end
local function markierung()
    if QF.markeOffen == true then return end   -- wird erst nach dem Kampf nachgezogen
    local z = QF.Ziel()
    local p = ruf(C_Map.GetUserWaypoint)
    local k, o = type(p) == "table" and p.uiMapID, type(p) == "table" and p.position
    if not (k and o) then
        neu = nil
        if z and z.marke then QF.ZielLoeschen() end   -- auf der Karte wieder weggenommen
        return
    end
    local folgt = not (C_SuperTrack and C_SuperTrack.IsSuperTrackingUserWaypoint) or ruf(C_SuperTrack.IsSuperTrackingUserWaypoint)
    if not folgt or z and (z.guid or gleich(z, k, o.x, o.y)) then neu = nil return end
    local merk = ("%d/%.4f/%.4f"):format(k, o.x, o.y)
    if merk ~= neu then neu, seit = merk, GetTime() return end
    if GetTime() - seit < 1.5 then return end   -- manche Addons setzen sie nur kurz
    neu = nil
    QF.markeStumm = true; local von = type(MichikusaKern) == "table" and MichikusaKern.pin; if type(von) ~= "table" or type(von.name) ~= "string" or von.k ~= k or math.abs(von.x - o.x) + math.abs(von.y - o.y) > 0.002 then von = nil end   -- ein Knopf im Handbuch hat sie gesetzt: dann ist der Name bekannt
    QF.SetzeZiel({ k = k, x = o.x, y = o.y, name = von and von.name or "Markierung auf der Karte", titel = von and von.zweck or "", zusatz = "", marke = true }); QF.markeStumm = nil
end
local function angekommen()
    local z = QF.Ziel()
    local m = z and (z.marke or z.steg) and weit(z)
    if m and m < (z.steg and 20 or 10) then da = da + 1; if da >= 3 then da = 0; fertig() end else da = 0 end
end
-- 4) Mit der Gruppe teilen
local frage, geteilt = nil, -99
local function kurz(t, n)   -- hoechstens n Bytes, keinen Umlaut zerschneiden, keine Steuerzeichen
    t = tostring(t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[|%c]", " ")
    if #t <= n then return t end
    t = t:sub(1, n)
    while #t > 0 and t:byte(-1) >= 128 and t:byte(-1) < 192 do t = t:sub(1, -2) end
    if #t > 0 and t:byte(-1) >= 192 then t = t:sub(1, -2) end
    return t
end
function QF.ZielTeilbar() local z = QF.Ziel(); return z ~= nil and not z.guid and QF.Mitglieder and #QF.Mitglieder() > 0 end
function QF.ZielGeteilt() return GetTime() - geteilt < 3 end
function QF.TeileZiel()
    local z, ich = QF.Ziel(), ruf(UnitGUID, "player")
    if not (QF.ZielTeilbar() and ich) or QF.ZielGeteilt() then return end
    geteilt = GetTime()
    QF.Sende(("Z|%s|%d|%.4f:%.4f:%d:%s|%s|%s"):format(ich, z.k, z.x, z.y, z.ware or 0, z.steg and "s" or "-", kurz(z.name, 60), kurz((z.titel or "") .. (z.zusatz and z.zusatz ~= "" and ", " .. z.zusatz or ""), 80)))
end
local function baueFrage()
    frage = CreateFrame("Frame", "QuestFensterZielFrage", UIParent, "BackdropTemplate"); frage:SetSize(330, 118); frage:SetPoint("TOP", 0, -150); frage:SetFrameStrata("DIALOG"); frage:EnableMouse(true)
    QF.Rahmen(frage)
    frage.text = frage:CreateFontString(nil, "OVERLAY", "GameFontNormal"); frage.text:SetPoint("TOP", 0, -14); frage.text:SetWidth(300)
    local function knopf(name, x, f)
        local b = CreateFrame("Button", nil, frage, "UIPanelButtonTemplate"); b:SetSize(140, 24); b:SetPoint("BOTTOM", x, 12); b:SetText(name); b:SetScript("OnClick", f); return b
    end
    frage.ja = knopf("Hinführen", -76, function() frage:Hide(); local t = frage.tun; frage.tun = nil; if t then t() elseif frage.z then QF.SetzeZiel(frage.z) end end)
    frage.nein = knopf("Nicht jetzt", 76, function() frage:Hide(); frage.tun = nil end)
    frage:Hide()
end
function QF.ZielEmpfangen(guid, k, rest)
    local wer
    for _, m in ipairs(QF.Mitglieder and QF.Mitglieder() or {}) do if m.guid == guid then wer = m.name end end
    if not wer then return end   -- nur aus der eigenen Gruppe
    local x, y, ware, art, name, titel = rest:match("^([%d.]+):([%d.]+):(%d+):([s-])|([^|]+)|([^|]*)$")
    x, y, ware = tonumber(x), tonumber(y), tonumber(ware)
    if not (x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1) then return end
    local zone = ruf(C_Map.GetMapInfo, k)
    if type(zone) ~= "table" then return end
    local alt = QF.Ziel()
    if alt and gleich(alt, k, x, y) then return end   -- hat man schon
    if not frage then baueFrage() end
    titel = kurz(titel, 90)
    local w = titel:match("^Verkauft: (.+)$")
    frage.z = { k = k, x = x, y = y, name = kurz(name, 60), titel = titel, zusatz = "", ware = ware > 0 and ware or nil, warenname = w, steg = art == "s" or nil }
    frage.bis, frage.tun = GetTime() + 45, nil; frage.ja:SetText("Hinführen"); frage.nein:SetText("Nicht jetzt")
    frage.text:SetText("|cff40ff40" .. wer .. "|r teilt ein Ziel mit dir:\n|cffffffff" .. frage.z.name .. "|r\n|cff80c8ff" .. (zone.name or "") .. "|r" .. (titel ~= "" and "\n|cffd0d0d0" .. titel .. "|r" or ""))
    frage:Show()
end
-- 4b) Dieselbe Quest zusammen machen (Wunsch vom 29.12.2026). Nachricht "J": f = Frage mit Ort, m = mache mit, e = mache etwas anderes.
-- Umgestellt wird nur, wer selbst auf "Mitmachen" klickt. Wer etwas anderes waehlt, loest nur den Hinweis "zusammen mit" auf.
local spaeter
local function zu() local c = QF.CharDaten(); c.zusammen = c.zusammen or {}; return c.zusammen end   -- [guid] = Quest, uebersteht /reload
local function mitglied(guid) for _, m in ipairs(QF.Mitglieder and QF.Mitglieder() or {}) do if m.guid == guid then return m end end end
local function aktiv() return not QF.Ziel() and QF.AktiveQuest() or nil end
local function sendeJ(id, rest) local ich = ruf(UnitGUID, "player"); if ich then QF.Sende(("J|%s|%d|%s"):format(ich, id, rest)) end end
local function questOrt(id)   -- Stelle der Quest auf ihrer Karte, wie das Spiel sie zeigt
    local k = GetQuestUiMapID and ruf(GetQuestUiMapID, id); if not k or k == 0 then k = ruf(C_Map.GetBestMapForUnit, "player") end
    for _, q in ipairs(k and ruf(C_QuestLog.GetQuestsOnMap, k) or {}) do if q.questID == id and tonumber(q.x) and tonumber(q.y) then return k, q.x, q.y end end
end
function QF.TeileQuestZiel(id)
    if not id or QF.ZielGeteilt() or not (QF.Mitglieder and #QF.Mitglieder() > 0) then return end geteilt = GetTime()
    local k, x, y = questOrt(id); sendeJ(id, ("f:%d:%.4f:%.4f|%s"):format(k or 0, x or 0, y or 0, kurz(ruf(C_QuestLog.GetTitleForQuestID, id) or "Quest", 70)))
end
function QF.ZusammenZeile(id)
    local l = {}; for _, m in ipairs(QF.Mitglieder and QF.Mitglieder() or {}) do if zu()[m.guid] == id then l[#l + 1] = m.name end end
    if #l > 0 then return "|cff40ff40zusammen mit " .. (#l > 1 and table.concat(l, ", ", 1, #l - 1) .. " und " .. l[#l] or l[1]) .. "|r" end
end
function QF.PruefeZusammen()   -- ich mache etwas anderes: Bescheid sagen, Hinweis weg
    local a, melden = QF.AktiveQuest(), {}; if not a and (ruf(C_QuestLog.GetNumQuestLogEntries) or 0) == 0 then return end   -- nach dem Einloggen ist das Questbuch noch leer; ein Haendler als Zwischenziel aendert nichts
    for g, id in pairs(zu()) do if id ~= a then zu()[g] = nil; if mitglied(g) then melden[id] = true end end end
    for id in pairs(melden) do sendeJ(id, "e") end
end
local function mitmachen(guid, id) zu()[guid] = id; sendeJ(id, "m"); if aktiv() ~= id then QF.QuestWaehlen(id) end zu()[guid] = id; QF.Zeichne() end
local function frageGemeinsam(p)
    local m = mitglied(p.guid); if not m or GetTime() - p.seit > 120 then return end
    if aktiv() == p.id then mitmachen(p.guid, p.id) return end   -- beide sind schon dabei: nichts zu fragen
    if InCombatLockdown() then spaeter = p return end
    if not frage then baueFrage() end
    local st = QF.QuestStatus(p.id); local hab = st == 1 or st == 2; local da = p.k > 0 and p.x > 0 and type(ruf(C_Map.GetMapInfo, p.k)) == "table"
    local t = "|cff40ff40" .. m.name .. "|r möchte diese Quest mit dir machen:\n|cffffffff" .. p.titel .. "|r\n" .. (st == 2 and "|cff40ff40Du hast schon alles und kannst sie abgeben.|r" or st == 1 and "" or st == 3 and "|cff9d9d9dDu hast sie schon abgegeben.|r" or "|cffff8040Dir fehlt diese Quest.|r") .. (not hab and da and " |cffd0d0d0Du kannst trotzdem mitlaufen.|r" or "")
    frage.z = nil; frage.bis = GetTime() + 45; frage.text:SetText(t); frage.nein:SetText(hab and "Nein danke" or "Nicht jetzt"); frage.ja:SetText(hab and "Mitmachen" or da and "Hinführen" or "Gut")
    frage.tun = function()
        if hab then mitmachen(p.guid, p.id) elseif da then QF.SetzeZiel({ k = p.k, x = p.x, y = p.y, name = p.titel, titel = "mit " .. m.name, zusatz = "" }) end
    end
    frage:Show()
end
function QF.GemeinsamEmpfangen(guid, id, rest)
    if not mitglied(guid) then return end   -- nur aus der eigenen Gruppe
    if rest == "m" then if aktiv() == id then zu()[guid] = id end
    elseif rest == "e" then if zu()[guid] == id then zu()[guid] = nil end
    else
        local k, x, y, titel = rest:match("^f:(%d+):([%d.]+):([%d.]+)|(.*)$"); k, x, y = tonumber(k), tonumber(x), tonumber(y); if not (k and x and y and x <= 1 and y <= 1) then return end
        titel = kurz(ruf(C_QuestLog.GetTitleForQuestID, id) or titel, 70); if titel == "" then titel = "Quest" end
        frageGemeinsam({ guid = guid, id = id, k = k, x = x, y = y, titel = titel, seit = GetTime() }); return
    end
    QF.Zeichne()
end
-- 5) Schiffe, Zeppeline und Tiefenbahn: Linksklick fuehrt hin, Rechtsklick zeigt wie bisher das Gebiet am anderen Ende. Die Zeichen stammen von OneForAll.
local REISE = { shipA = "Schiff", shipH = "Schiff", zeppelin = "Luftschiff", tram = "Tiefenbahn" }
local alt = {}
local function hin(e)
    local a = QF.Anleger and QF.Anleger(e.mapID, e.x / 100, e.y / 100)
    QF.SetzeZiel({ k = e.mapID, x = a and a.x or e.x / 100, y = a and a.y or e.y / 100, name = (a and a.art or REISE[e.kind]) .. (a and " nach " .. a.nach or ""), titel = "", zusatz = "", steg = true })
end
local function reise()
    if not (WorldMapFrame and WorldMapFrame:IsShown() and WorldMapFrame.GetCanvas) then return end
    for _, p in ipairs({ WorldMapFrame:GetCanvas():GetChildren() }) do
        local e = type(p.entry) == "table" and p.entry
        if e and REISE[e.kind] and e.dest and e.mapID and p.GetScript then
            if not alt[p] then
                alt[p] = p:GetScript("OnClick") or function() end
                p:RegisterForClicks("LeftButtonUp", "RightButtonUp")
                p:SetScript("OnClick", function(self, taste, ...)
                    local j = self.entry
                    if taste ~= "RightButton" and type(j) == "table" and REISE[j.kind] and j.dest and j.mapID then hin(j); GameTooltip:Hide() return end
                    if taste == "RightButton" and not (type(j) == "table" and REISE[j.kind]) then return end   -- andere Zeichen kannten nur Links
                    return alt[self](self, "LeftButton", ...)
                end)
            end
            if GameTooltip.IsOwned and GameTooltip:IsOwned(p) and GameTooltip.NumLines then
                for i = 1, GameTooltip:NumLines() do
                    local l = _G["GameTooltipTextLeft" .. i]
                    local t = l and ruf(l.GetText, l)
                    if type(t) == "string" and (t:find("^Klick") or t:find("^Click")) and not t:find("hinführen", 1, true) then l:SetText("Klick: hinführen, Rechtsklick: Gebiet zeigen"); GameTooltip:Show() end
                end
            end
        end
    end
end
local w = CreateFrame("Frame", "QuestFensterZieleWache")
for _, e in ipairs({ "BAG_UPDATE_DELAYED", "MERCHANT_SHOW", "TRAINER_SHOW", "TAXIMAP_OPENED", "BANKFRAME_OPENED", "AUCTION_HOUSE_SHOW", "PET_STABLE_SHOW", "GOSSIP_SHOW", "PLAYER_REGEN_ENABLED" }) do pcall(w.RegisterEvent, w, e) end
w:SetScript("OnEvent", function(_, ev)
    if ev == "BAG_UPDATE_DELAYED" then tasche()
    elseif ev == "PLAYER_REGEN_ENABLED" then
        if spaeter then local p = spaeter; spaeter = nil; frageGemeinsam(p) end
        if QF.markeOffen == true then QF.markeOffen = nil; local z = QF.Ziel(); if z then QF.Markiere(z) else ruf(C_Map.ClearUserWaypoint) end end
    else gespraech() end
end)
C_Timer.NewTicker(0.5, function() reise(); if frage and frage:IsShown() and GetTime() > (frage.bis or 0) then frage:Hide() end end)
C_Timer.NewTicker(1, function() if QF.Ziel then markierung(); angekommen() end end)
