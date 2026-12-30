-- Michikusa: Hilfe im Auktionshaus. Das Fenster des Spiels bleibt, wie es ist. Wir merken uns Preise, die du ohnehin siehst, starten gespeicherte Suchen auf Klick
-- und schlagen einen Verkaufspreis vor. Gekauft, geboten und eingestellt wird nur mit den Knoepfen des Spiels, von dir.
local K = MichikusaKern
local P, Z = K.planer, K.zusatz
local rein = P.rein
local A = {}
K.auktion = A
local TAGE, MAX = 14, 4000
local function preise() local d = Z.db(); d.preise = d.preise or {}; local s = P.seite(); d.preise[s] = d.preise[s] or {}; return d.preise[s] end
local function listen() local d = Z.db(); d.suchen = d.suchen or {}; return d.suchen end
local function heute() return math.floor(GetServerTime() / 86400) end
function A.geld(n) return C_CurrencyInfo.GetCoinTextureString(n) end
function A.merke(id, preis)   -- je Tag der niedrigste Preis fuer ein Stueck
    id, preis = tonumber(rein(id)), tonumber(rein(preis)); if not id or not preis or preis < 1 then return end
    local t, x = heute(), preise()[id]; if not x then x = {}; preise()[id] = x end
    if x[1] and x[1][1] == t then x[1][2] = math.min(x[1][2], preis) else table.insert(x, 1, { t, preis }) end
    for i = #x, 2, -1 do if x[i][1] < t - TAGE then table.remove(x, i) end end
end
function A.raeumeAuf(hoechstens)
    hoechstens = hoechstens or MAX; local n, l = 0, {}; for id, x in pairs(preise()) do n = n + 1; l[n] = { id, x[1] and x[1][1] or 0 } end
    if n > hoechstens then table.sort(l, function(a, b) return a[2] < b[2] end) for i = 1, n - hoechstens do preise()[l[i][1]] = nil end end
end
function A.preis(id) local x = id and preise()[id]; if not x or not x[1] then return end return x[1][2], heute() - x[1][1] end
function A.ueblich(id)   -- Mitte der letzten 14 Tage
    local x = preise()[id]; if not x or #x == 0 then return end local l = {}; for _, y in ipairs(x) do l[#l + 1] = y[2] end table.sort(l); return l[math.ceil(#l / 2)], #l
end
function A.vorschlag(id, billigster)   -- Preis je Stueck und ein Satz dazu
    local haendler = tonumber(rein(select(11, (C_Item.GetItemInfo or GetItemInfo)(id)))) or 0; local u, tage = A.ueblich(id); local p = billigster or A.preis(id)
    if not p then return nil, "Dafür habe ich noch keinen Preis gesehen." end
    if p <= haendler then return nil, "Der Händler zahlt dir gleich viel oder mehr: " .. A.geld(haendler) .. " je Stück." end
    if billigster and u and tage >= 3 and billigster < u * 0.6 then return math.floor(u), "Gerade bietet es jemand sehr billig an. Üblich sind " .. A.geld(u) .. "." end
    return p, billigster and "So viel kostet gerade das billigste." or "So viel kostete es zuletzt."
end

-- Mitlesen, was das Fenster des Spiels gerade zeigt -----------------------------------------------------------------------------------
function A.billigster(id) return A.jetzt and A.jetzt.id == id and GetTime() - A.jetzt.t < 600 and A.jetzt.p or nil end
local function vonStoebern(l) for _, r in ipairs(type(l) == "table" and l or {}) do local k = r.itemKey; if type(k) == "table" and (tonumber(rein(k.itemSuffix)) or 0) == 0 and (tonumber(rein(r.totalQuantity)) or 0) > 0 then A.merke(k.itemID, r.minPrice) end end end
local function vonWare(id) local r = K.sicher(C_AuctionHouse.GetCommoditySearchResultInfo, id, 1); if type(r) == "table" and rein(r.unitPrice) then A.merke(id, r.unitPrice); A.jetzt = { id = id, p = tonumber(r.unitPrice), t = GetTime() } end end
local function vonStueck(k)
    local id, best = type(k) == "table" and rein(k.itemID), nil; if not id then return end
    for i = 1, math.min(50, tonumber(rein(K.sicher(C_AuctionHouse.GetNumItemSearchResults, k))) or 0) do
        local r = K.sicher(C_AuctionHouse.GetItemSearchResultInfo, k, i); local p = type(r) == "table" and tonumber(rein(r.buyoutAmount))
        if p and p > 0 then p = p / math.max(1, tonumber(rein(r.quantity)) or 1); best = best and math.min(best, p) or p end
    end
    if best then best = math.floor(best); if (tonumber(rein(k.itemSuffix)) or 0) == 0 then A.merke(id, best) end A.jetzt = { id = id, p = best, t = GetTime() } end
end

-- Seitenleiste ----------------------------------------------------------------------------------------------------------------------------
local f
function A.suche(text)   -- aus dem Klick; das Ergebnis zeigt das Fenster des Spiels
    if not (C_AuctionHouse and AuctionHouseFrame and AuctionHouseFrame:IsShown()) then K.sag("Dafür muss das Auktionshaus offen sein.") return false end
    if C_AuctionHouse.IsThrottledMessageSystemReady and rein(C_AuctionHouse.IsThrottledMessageSystemReady()) == false then K.sag("Einen Moment, das Auktionshaus antwortet noch.") return false end
    C_AuctionHouse.SendBrowseQuery({ searchString = text, sorts = { { sortOrder = 0, reverseSort = false }, { sortOrder = 1, reverseSort = false } }, filters = {}, itemClassFilters = {} }); return true
end
function A.neueSuche(t)
    t = P.sauber(t or "", 60); if t == "" or #listen() >= 30 then return false end
    for _, x in ipairs(listen()) do if x:lower() == t:lower() then return false end end table.insert(listen(), t); table.sort(listen()); return true
end
local function verkauf()
    for _, n in ipairs({ "CommoditiesSellFrame", "ItemSellFrame" }) do
        local s = AuctionHouseFrame and AuctionHouseFrame[n]; if s and s.IsShown and s:IsShown() and s.GetItem then local o = K.sicher(s.GetItem, s); local id = o and rein(K.sicher(C_Item.GetItemID, o)); if id then return s, id end end
    end
end
local function baue()
    f = CreateFrame("Frame", "MichikusaAuktion", AuctionHouseFrame, "BackdropTemplate"); K.rand(f); f:SetSize(240, 430); f:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0); f:EnableMouse(true); f:EnableMouseWheel(true); f.ab = 0
    local t = K.schrift(f, "GameFontNormal", K.GOLD); t:SetPoint("TOPLEFT", 18, -18); t:SetText("Meine Suchen")
    f.e = CreateFrame("EditBox", nil, f, "InputBoxTemplate"); f.e:SetSize(126, 22); f.e:SetPoint("TOPLEFT", 24, -38); f.e:SetAutoFocus(false); f.e:SetMaxLetters(60); f.e:SetScript("OnEscapePressed", f.e.ClearFocus)
    local function dazu() if A.neueSuche(f.e:GetText()) then f.e:SetText("") end f.e:ClearFocus(); A.male() end
    f.e:SetScript("OnEnterPressed", dazu); f.plus = K.knopf(f, "Merken", 66, 22, dazu); f.plus:SetPoint("TOPLEFT", 156, -38); f.z = {}
    for i = 1, 8 do
        local b = K.knopf(f, "", 176, 21, function() A.suche(f.z[i].was) end); b:SetPoint("TOPLEFT", 18, -66 - (i - 1) * 23); f.z[i] = b
        b.weg = K.knopf(f, "x", 26, 21, function() table.remove(listen(), i + f.ab); A.male() end); b.weg:SetPoint("TOPLEFT", 196, -66 - (i - 1) * 23)
    end
    f:SetScript("OnMouseWheel", function(_, d) f.ab = math.max(0, math.min(math.max(0, #listen() - 8), f.ab - d)); A.male() end)
    f.leer = K.schrift(f, "GameFontHighlightSmall", { 0.66, 0.62, 0.55 }); f.leer:SetPoint("TOPLEFT", 18, -70); f.leer:SetText("Noch keine Suche gemerkt."); f.mehr = K.schrift(f, "GameFontDisableSmall"); f.mehr:SetPoint("TOPRIGHT", -18, -20)
    f.v = K.schrift(f, "GameFontNormal", K.GOLD); f.v:SetPoint("TOPLEFT", 18, -262); f.v:SetText("Verkaufen")
    f.s = K.schrift(f, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); f.s:SetPoint("TOPLEFT", 18, -282); f.s:SetWidth(204); f.s:SetWordWrap(true)
    f.nimm = K.knopf(f, "Preis eintragen", 150, 24, function() local s = verkauf(); if s and s.PriceInput and f.p then s.PriceInput:SetAmount(f.p) end end); f.nimm:SetPoint("BOTTOM", 0, 20)
end
function A.male()
    if not f then return end
    local l = listen(); f.ab = math.min(f.ab, math.max(0, #l - 8)); for i, b in ipairs(f.z) do local w = l[i + f.ab]; b.was = w; b:SetShown(w ~= nil); b.weg:SetShown(w ~= nil); if w then b:SetText(w) end end
    local y = -72 - math.max(1, math.min(8, #l)) * 23; f.leer:SetShown(#l == 0); f.v:ClearAllPoints(); f.v:SetPoint("TOPLEFT", 18, y - 8); f.s:ClearAllPoints(); f.s:SetPoint("TOPLEFT", 18, y - 28); f.mehr:SetText(#l > 8 and ("%d bis %d von %d, Mausrad"):format(f.ab + 1, f.ab + 8, #l) or "")
    local function hoehe(knopf) local u = y - 28 - (f.s:GetStringHeight() or 14); f.nimm:ClearAllPoints(); f.nimm:SetPoint("TOP", 0, u - 10); f.nimm:SetShown(knopf); f:SetHeight(-u + (knopf and 54 or 22)) end
    local s, id = verkauf(); f.p = nil; if not s then f.s:SetText("Leg im Reiter Verkaufen einen Gegenstand hinein, dann schlage ich einen Preis vor."); hoehe(false) return end
    local p, satz = A.vorschlag(id, A.billigster(id)); local u = A.ueblich(id); f.p = p; f.s:SetText((p and A.geld(p) .. " je Stück\n" or "") .. satz .. (u and "\nÜblich: " .. A.geld(u) or "")); hoehe(p ~= nil)
end
local tippDa
function A.anwenden()
    if Z.an("auktion") and not tippDa and TooltipDataProcessor and Enum.TooltipDataType then
        tippDa = true; TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, d)
            if not Z.an("auktion") or type(d) ~= "table" then return end local p, alt = A.preis(rein(d.id))
            if p and tip.AddDoubleLine then tip:AddDoubleLine("Auktionshaus", A.geld(p) .. (alt == 1 and ", gestern" or alt > 1 and ", vor " .. alt .. " Tagen" or ""), 0.9, 0.72, 0.32, 1, 1, 1) end
        end)
    end
    if f then f:SetShown(Z.an("auktion")) end
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED", "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, a)
    if not Z.an("auktion") or not C_AuctionHouse then return end
    if ev == "PLAYER_LOGIN" then A.anwenden(); A.raeumeAuf()
    elseif ev == "AUCTION_HOUSE_SHOW" then
        C_Timer.After(0.2, function() if AuctionHouseFrame and not f then K.sicher(baue) end if f then f:Show(); K.sicher(A.male) end end)
        if not A.takt then A.takt = C_Timer.NewTicker(1, function() if f and f:IsVisible() then K.sicher(A.male) end end) end
    elseif ev == "AUCTION_HOUSE_CLOSED" then if A.takt then A.takt:Cancel(); A.takt = nil end
    elseif ev == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then K.sicher(vonStoebern, K.sicher(C_AuctionHouse.GetBrowseResults))
    elseif ev == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then K.sicher(vonStoebern, a)
    elseif ev == "COMMODITY_SEARCH_RESULTS_UPDATED" then K.sicher(vonWare, rein(a))
    elseif ev == "ITEM_SEARCH_RESULTS_UPDATED" then K.sicher(vonStueck, a) end
end)
;(function(...)   -- Kern/Stream.lua
-- Michikusa: Streamen. EIN Schalter: Was unter deiner Kamera liegt, rueckt zur Seite, kleine Schrift wird groesser, Privates bleibt verborgen.
-- Ein Addon kann weder OBS noch die Kamera sehen. Darum zeichnest du den Platz selbst ein.
-- Beim Einschalten wird jeder Platz gemerkt, beim Ausschalten Punkt fuer Punkt zurueckgestellt. Nichts davon wird im Spiel gespeichert: nach /reload oder Absturz
-- steht alles von selbst wie vorher, und erst dann rueckt es wieder. Nur Einstellungen des Spiels (CVars) bleiben haengen, darum stehen ihre alten Werte in unseren Daten.
local K = MichikusaKern
local P, Z = K.planer, K.zusatz
local rein = P.rein
local S = { stand = {}, meldung = {} }
K.stream = S
local RAND, LUFT = 4, 6
function S.db() MichikusaDB = MichikusaDB or {}; local d = MichikusaDB.stream; if not d then d = { ausweichen = true, lesbar = "pc", namen = true, fluestern = true, freunde = true, post = true, einladung = true }; MichikusaDB.stream = d end d.alt = d.alt or {}; return d end
function S.an() return S.db().an == true end

-- Kamera ---------------------------------------------------------------------------------------------------------------------------
-- Bereiche in Anteilen des Bildes: x, y von links oben, w, h. Groesse "mittel" = 27 Prozent der Breite.
local GROSS = { klein = 0.20, mittel = 0.27, gross = 0.34 }
S.VORLAGEN = { { "lu", "Links unten" }, { "ru", "Rechts unten" }, { "lo", "Links oben" }, { "ro", "Rechts oben" }, { "lm", "Links Mitte" }, { "eigen", "Selbst gezogen" } }
function S.vorlage(name, g)
    local w = GROSS[g or "mittel"] or GROSS.mittel; local h = w; local r = 0.012   -- 16:9 im 16:9-Bild: gleicher Anteil an Breite und Hoehe
    if name == "lu" then return { x = r, y = 1 - h - r * 1.6, w = w, h = h } elseif name == "ru" then return { x = 1 - w - r, y = 1 - h - r * 1.6, w = w, h = h } elseif name == "lo" then return { x = r, y = r * 1.6, w = w, h = h }
    elseif name == "ro" then return { x = 1 - w - r, y = r * 1.6, w = w, h = h } elseif name == "lm" then return { x = r, y = (1 - h) / 2, w = w, h = h }
    end
end
function S.bereiche()   -- Liste { x, y, w, h } in Anteilen
    local d, r = S.db(), {}
    if d.quelle == "obs" and type(K.obs) == "table" and type(K.obs.kameras) == "table" then for i, k in ipairs(K.obs.kameras) do if i <= 4 and tonumber(k.x) and tonumber(k.y) and tonumber(k.w) and tonumber(k.h) then r[#r + 1] = k end end
    else local k = (d.vorlage or "lu") == "eigen" and d.kamera or S.vorlage(d.vorlage or "lu", d.groesse) or S.vorlage("lu"); r[1] = k end
    if d.zweiter and d.zweiterPlatz then r[#r + 1] = d.zweiterPlatz end
    for i = #r, 1, -1 do local k = r[i]; local x, y = math.max(0, k.x), math.max(0, k.y); local w, h = math.min(1, k.x + k.w) - x, math.min(1, k.y + k.h) - y; if w < 0.02 or h < 0.02 then table.remove(r, i) else r[i] = { x = x, y = y, w = w, h = h, rund = k.rund } end end
    return r
end
local function schirm() return UIParent:GetWidth(), UIParent:GetHeight() end
function S.sperren() local B, H = schirm(); local r = {}; for i, k in ipairs(S.bereiche()) do r[i] = { l = k.x * B, b = (1 - k.y - k.h) * H, w = k.w * B, h = k.h * H } end return r end

-- Rechnen: reine Zahlen, ohne Spiel ------------------------------------------------------------------------------------------------------
local function trifft(a, b, luft) luft = luft or 0; return a.l < b.l + b.w + luft - 0.01 and b.l < a.l + a.w + luft - 0.01 and a.b < b.b + b.h + luft - 0.01 and b.b < a.b + a.h + luft - 0.01 end
S.trifft = trifft
local function flaeche(a, b) return math.max(0, math.min(a.l + a.w, b.l + b.w) - math.max(a.l, b.l)) * math.max(0, math.min(a.b + a.h, b.b + b.h) - math.max(a.b, b.b)) end   -- wie viel sich ueberdeckt
local function platz(t, w, h, hindernis, B, H)   -- der naechste freie Platz; Kandidaten sind die Kanten der Hindernisse
    local xs, ys = { t.l, RAND, B - w - RAND }, { t.b, RAND, H - h - RAND }
    for _, o in ipairs(hindernis) do xs[#xs + 1] = o.l - w - LUFT; xs[#xs + 1] = o.l + o.w + LUFT; ys[#ys + 1] = o.b - h - LUFT; ys[#ys + 1] = o.b + o.h + LUFT end
    local best, weit
    for _, x in ipairs(xs) do if x >= 0 and x + w <= B + 0.01 then for _, y in ipairs(ys) do if y >= 0 and y + h <= H + 0.01 then
        local d = (x + w / 2 - t.l - t.w / 2) ^ 2 + (y + h / 2 - t.b - t.h / 2) ^ 2
        if not weit or d < weit - 0.01 then
            local n, frei = { l = x, b = y, w = w, h = h }, true; for _, o in ipairs(hindernis) do if trifft(n, o, o.kamera and LUFT or 0) then frei = false break end end
            if frei then best, weit = n, d end
        end
    end end end end
    return best
end
-- teile: { id, l, b, w, h, rang }   rang 1 = am wichtigsten. Ergebnis je id: { l, b, k } (k = Verkleinerung) oder false = kein Platz. Was frei liegt, fehlt im Ergebnis und bleibt unberuehrt.
function S.loese(teile, sperren, B, H)
    local erg, dran, ruhig = {}, {}, {}
    for _, s in ipairs(sperren) do s.kamera = true end
    for _, t in ipairs(teile) do local weg = false; for _, s in ipairs(sperren) do if trifft(t, s) then weg = true end end if weg or t.l < -t.w * 0.5 or t.b < -t.h * 0.5 or t.zwang then dran[#dran + 1] = t else ruhig[#ruhig + 1] = t end end
    local function nachRang(a, b) if a.rang ~= b.rang then return a.rang < b.rang end return a.id < b.id end table.sort(dran, nachRang)
    local fertig, runde = {}, 0
    while dran[1] and runde < 200 do
        runde = runde + 1; local t = table.remove(dran, 1); local gefunden
        for _, streng in ipairs({ true, false }) do   -- erst neben allem Vorhandenen, sonst duerfen unwichtigere Teile verdraengt werden
            for _, k in ipairs({ 1, 0.9, 0.8, 0.7, 0.6 }) do
                local hin = {}; for _, s in ipairs(sperren) do hin[#hin + 1] = s end for _, o in ipairs(fertig) do hin[#hin + 1] = o end for _, o in ipairs(ruhig) do if streng or o.rang <= t.rang then hin[#hin + 1] = o end end
                gefunden = platz(t, t.w * k, t.h * k, hin, B, H); if gefunden then gefunden.k = k break end
            end
            if gefunden then break end
        end
        if gefunden then
            erg[t.id] = { l = gefunden.l, b = gefunden.b, k = gefunden.k }; fertig[#fertig + 1] = gefunden
            for i = #ruhig, 1, -1 do if trifft(ruhig[i], gefunden) and not trifft(ruhig[i], t) then dran[#dran + 1] = table.remove(ruhig, i) end end table.sort(dran, nachRang)
        else erg[t.id] = false end
    end
    return erg
end

-- Welche Teile gibt es ----------------------------------------------------------------------------------------------------------------------
-- block: gehoert zusammen und rueckt als Ganzes. immer: zaehlt auch, wenn es gerade zu ist (Ziel). schrift: Schriftgroesse, nach der die Lesbarkeit gerechnet wird.
S.TEILE = {
    { "ziel", "Zielfenster", { "TargetFrame" }, 1, immer = true, schrift = 10, sicher = true }, { "spieler", "Dein Porträt", { "PlayerFrame" }, 2, schrift = 10, sicher = true }, { "zauber", "Zauberleiste", { "PlayerCastingBarFrame" }, 3, immer = true, schrift = 10 },
    { "unten", "Leisten unten", { "BT4Bar1", "BT4Bar2", "BT4Bar5", "BT4Bar6", "BT4BarBlizzardArt", "BT4BarStatus", "BT4BarQueueStatus", "BT4BarVehicle", "BT4BarMicroMenu", "BT4BarBagBar", "BT4BarStanceBar", "BT4BarPetBar" }, 4, block = true, sicher = true }, { "unten2", "Leisten des Spiels", { "MainActionBar", "MultiBarBottomLeft", "MultiBarBottomRight" }, 4, block = true, sicher = true, ohne = "BT4Bar1" },
    { "gruppe", "Gruppe", { "PartyFrame" }, 5, sicher = true, schrift = 10 }, { "rechts", "Leisten rechts", { "BT4Bar3", "BT4Bar4" }, 6, block = true, sicher = true }, { "rechts2", "Leisten rechts des Spiels", { "MultiBarRight", "MultiBarLeft" }, 6, block = true, sicher = true, ohne = "BT4Bar1" },
    { "mini", "Minikarte", { "MinimapCluster" }, 7 }, { "quest", "Quest-Fenster", { "QuestFensterFrame" }, 8, schrift = 13 }, { "lauf", "Lauf-Fenster", { "OneForAllRunTracker" }, 9, schrift = 12 }, { "auren", "Buffs", { "BuffFrame" }, 10 }, { "auren2", "Debuffs", { "DebuffFrame" }, 10 },
    { "chat", "Chat", { "ChatFrame1" }, 11, schrift = 14 }, { "schaden", "Schadensanzeige", { "DamageMeterSessionWindow1", "DetailsBaseFrame1" }, 12, block = true }, { "kampf", "Auswertung", { "MichikusaKampf" }, 13, schrift = 11 }, { "leit", "Leitfaden", { "MichikusaLeitfaden" }, 14, schrift = 12 },
    { "ruest", "Rüstungsfigur", { "LeistenStandardFigur" }, 15 }, { "erf", "Erfahrungsbalken", { "MichikusaErfahrung" }, 16 }, { "verfolg", "Questliste des Spiels", { "ObjectiveTrackerFrame" }, 17 }, { "fahr", "Fahrplan", { "QuestFensterFahrplan" }, 18 },
}
local function masse(f)   -- Rechteck in Einheiten der ganzen Oberflaeche
    local l, b, w, h = rein(f:GetLeft()), rein(f:GetBottom()), rein(f:GetWidth()), rein(f:GetHeight()); if not l or not b or not w or not h or w < 1 or h < 1 then return end
    local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale(); return { l = l * s, b = b * s, w = w * s, h = h * s }
end
S.masse = masse
local function lies(t)   -- sichtbare Rahmen eines Teils und ihr gemeinsames Rechteck
    if t.ohne and _G[t.ohne] then return end
    local r, u = {}, nil
    for _, n in ipairs(t[3]) do
        local f = _G[n]; if type(f) == "table" and f.GetLeft and f:GetNumPoints() > 0 and (t.immer or f:IsShown()) and (t.immer or f:GetAlpha() > 0.05) then local m = masse(f)
            if m then r[#r + 1] = { f = f, n = n, m = m }; if not u then u = { l = m.l, b = m.b, r = m.l + m.w, o = m.b + m.h } else u.l, u.b, u.r, u.o = math.min(u.l, m.l), math.min(u.b, m.b), math.max(u.r, m.l + m.w), math.max(u.o, m.b + m.h) end end end
    end
    if u then return r, { l = u.l, b = u.b, w = u.r - u.l, h = u.o - u.b } end
end

-- Merken, setzen, zurueckstellen --------------------------------------------------------------------------------------------------------------------
-- Fenster des Bearbeitungsmodus haben eigene Umhuellungen; die Grundfunktionen (…Base) lassen dessen Merker in Ruhe.
local function leere(f) (f.ClearAllPointsBase or f.ClearAllPoints)(f) end
local function punkt(f, ...) (f.SetPointBase or f.SetPoint)(f, ...) end
local function groesse(f, s) (f.SetScaleBase or f.SetScale)(f, s) end
local function lage(f) local r = {}; for i = 1, f:GetNumPoints() do r[i] = { f:GetPoint(i) } end return r end
local function gleich(a, b) if #a ~= #b then return false end for i, p in ipairs(a) do for n = 1, 5 do local x, y = p[n], b[i][n]; if type(x) == "number" and type(y) == "number" then if math.abs(x - y) > 0.05 then return false end elseif x ~= y then return false end end end return true end
S.lage, S.gleich = lage, gleich
local function merke(f, n) if not S.stand[n] then S.stand[n] = { f = f, punkte = lage(f), scale = f:GetScale() } end return S.stand[n] end
local function setze(f, n, l, b, k)   -- linke untere Ecke in Einheiten der Oberflaeche, k = Groesse gegenueber dem Original
    local s = merke(f, n); if math.abs(f:GetScale() - s.scale * k) > 0.0001 then groesse(f, s.scale * k) end
    local e = f:GetEffectiveScale() / UIParent:GetEffectiveScale(); leere(f); punkt(f, "BOTTOMLEFT", UIParent, "BOTTOMLEFT", l / e, b / e); s.jetzt, s.k = lage(f), k
end
local function zurueck(n) local s = S.stand[n]; if not s then return end if math.abs(s.f:GetScale() - s.scale) > 0.0001 then groesse(s.f, s.scale) end leere(s.f); for _, p in ipairs(s.punkte) do punkt(s.f, p[1], p[2], p[3], p[4], p[5]) end S.stand[n] = nil end

-- Lesbarkeit: Wie gross kommt eine Schrift im Bild mit 1080 Zeilen an? Die Oberflaeche ist bei Groesse 1 immer 768 Einheiten hoch.
S.ZIEL = { pc = 16, handy = 22 }
function S.imStream(schrift, f) return schrift * f:GetEffectiveScale() * 1080 / 768 end
function S.faktor(t, f) local z = S.ZIEL[S.db().lesbar]; if not z or not t.schrift then return 1 end return math.max(1, math.min(1.4, z / S.imStream(t.schrift, f))) end

local function offen() local da = {}; for _, t in ipairs(S.TEILE) do for _, n in ipairs(t[3]) do local f = _G[n]; if type(f) == "table" and f.IsShown and (t.immer or f:IsShown()) then da[#da + 1] = n end end end return table.concat(da, ",") end
function S.ordne()   -- ausserhalb des Kampfes: alles vom gemerkten Stand aus neu rechnen
    if InCombatLockdown() then S.warten = true return false end
    for n in pairs(S.stand) do zurueck(n) end; S.meldung, S.bewegt, S.warDa = {}, 0, offen(); if not S.an() then return true end
    local d, B, H = S.db(), schirm(); local sperren = d.ausweichen ~= false and S.sperren() or {}; local teile, daten = {}, {}
    for _, t in ipairs(S.TEILE) do
        if not (S.fest and S.fest[t[1]]) then local r, u = lies(t); if r then teile[#teile + 1] = { id = t[1], rang = t[4], l = u.l, b = u.b, w = u.w, h = u.h }; daten[t[1]] = { t = t, r = r, u = u, k = 1 } end end
    end
    -- groesser machen, wo Platz ist: von der naechsten Bildecke aus, und nur, wenn dabei nichts staerker verdeckt wird
    for _, x in ipairs(teile) do
        local y = daten[x.id]; local k = S.faktor(y.t, y.r[1].f); local k0 = k
        while k > 1.02 do
            local n = { l = x.l + x.w / 2 > B / 2 and x.l + x.w * (1 - k) or x.l, b = x.b + x.h / 2 > H / 2 and x.b + x.h * (1 - k) or x.b, w = x.w * k, h = x.h * k }; local geht = n.l >= 0 and n.b >= 0 and n.l + n.w <= B and n.b + n.h <= H
            for _, o in ipairs(teile) do if o ~= x and flaeche(n, o) > flaeche(x, o) + 1 then geht = false end end
            for _, s in ipairs(sperren) do if trifft(n, s) and not trifft(x, s) then geht = false end end
            if geht then y.k = k; x.l, x.b, x.w, x.h = n.l, n.b, n.w, n.h; y.neu = true break end k = k - 0.05
        end
        if not y.neu and k0 > 1.02 and (x.id == "quest" or x.id == "chat" or x.id == "lauf") then y.k, y.zwang, x.zwang = k0, true, true; x.w, x.h = x.w * k0, x.h * k0 end   -- viel zu lesen und dort zu eng: an den naechsten freien Platz
    end
    local erg = S.loese(teile, sperren, B, H)
    for _, x in ipairs(teile) do
        local y, e = daten[x.id], erg[x.id]
        if e == false and y.zwang then local u = false; for _, s in ipairs(sperren) do if trifft(y.u, s) then u = true end end if not u then e = nil; y.k = 1 end end   -- dann bleibt es eben klein stehen
        if e == false then S.meldung[#S.meldung + 1] = y.t[2] elseif e or y.neu then
            local k, l, b = y.k * (e and e.k or 1), e and e.l or x.l, e and e.b or x.b; for _, r in ipairs(y.r) do setze(r.f, r.n, l + (r.m.l - y.u.l) * k, b + (r.m.b - y.u.b) * k, k) end; S.bewegt = S.bewegt + 1
        end
    end
    return true
end
function S.pruefe()   -- hat ein anderes Addon etwas zurueckgeschoben oder ist ein Fenster dazugekommen?
    if not S.an() or InCombatLockdown() then return end
    local neu = false
    for _, t in ipairs(S.TEILE) do for _, n in ipairs(t[3]) do
        local s = S.stand[n]
        if s and s.jetzt and not gleich(lage(s.f), s.jetzt) then
            s.punkte = lage(s.f); s.jetzt = nil; neu = true; S.streit = S.streit or {}; S.streit[t[1]] = (S.streit[t[1]] or 0) + 1   -- das ist jetzt der Stand, der beim Ausschalten gilt
            if S.streit[t[1]] >= 3 then S.fest = S.fest or {}; if not S.fest[t[1]] then S.fest[t[1]] = true; K.sag(t[2] .. " wird von einem anderen Addon festgehalten. Ich lasse es dort.") end end
        end
    end end
    if neu or offen() ~= S.warDa then S.ordne() end
end

-- Privates --------------------------------------------------------------------------------------------------------------------------------------------
-- Ab Fassung 1.60.2 bringt das Spiel einen eigenen Streamer-Modus mit (Namen, BattleTags, Fluestern). Gibt es ihn, schalten wir IHN und bauen nichts doppelt.
local function hatCVar(n) return rein(K.sicher(GetCVar, n)) ~= nil end
function S.spielKann() return hatCVar("streamerMode") end
local function cvar(n, w) local d = S.db(); if not hatCVar(n) then return end if d.alt[n] == nil then d.alt[n] = GetCVar(n) end SetCVar(n, w) end
local function cvarZurueck() local d = S.db(); for n, w in pairs(d.alt) do if hatCVar(n) then SetCVar(n, w) end end d.alt = {} end
S.brief = {}   -- verborgene Fluesternachrichten dieser Sitzung; stehen nach dem Stream wieder im Chat, werden nie gespeichert
local WEG = { CHAT_MSG_WHISPER = "fluestern", CHAT_MSG_WHISPER_INFORM = "fluestern", CHAT_MSG_BN_WHISPER = "fluestern", CHAT_MSG_BN_WHISPER_INFORM = "fluestern", CHAT_MSG_CHANNEL = "kanal", CHAT_MSG_BN_INLINE_TOAST_ALERT = "fluestern" }
function S.filter(_, ev, text, von)
    local d = S.db(); local was = WEG[ev]; if not d.an or not was or not d[was] or was == "fluestern" and S.spielKann() then return false end
    if ev == "CHAT_MSG_WHISPER" then
        local t, v = rein(text), rein(von); local l = S.brief[#S.brief]; if type(t) == "string" and type(v) == "string" and not (l and l[1] == v and l[2] == t and GetTime() - l[3] < 1) and #S.brief < 200 then S.brief[#S.brief + 1] = { v, t, GetTime() } end   -- mehrere Chatfenster fragen einzeln
    end
    return true
end
local gefiltert
local function filtern() if gefiltert then return end local dazu = ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter or ChatFrame_AddMessageEventFilter; if dazu then gefiltert = true; for ev in pairs(WEG) do pcall(dazu, ev, S.filter) end end end
-- Vorhang: unser eigenes Fenster liegt ueber dem des Spiels, bis du es kurz oeffnest
local VORHANG = { freunde = { "FriendsFrame", "Freundesliste" }, post = { "MailFrame", "Post" }, karte = { "WorldMapFrame", "Weltkarte" } }
S.vorhang = {}
local function vorhang(was)
    local v, d = VORHANG[was], S.db(); local f = _G[v[1]]; if type(f) ~= "table" or not f.HookScript then return end
    local h = S.vorhang[was]; local soll = d.an == true and d[was] == true
    if not h then
        if not soll then return end
        h = CreateFrame("Frame", nil, UIParent, "BackdropTemplate"); K.rand(h); h:SetFrameStrata("FULLSCREEN_DIALOG"); h:EnableMouse(true); h:Hide(); S.vorhang[was] = h
        h.t = K.schrift(h, "GameFontNormalLarge", K.GOLD); h.t:SetPoint("CENTER", 0, 24); h.t:SetText(v[2] .. " ist im Stream verborgen"); K.knopf(h, "Trotzdem zeigen", 150, 26, function() h:Hide() end):SetPoint("CENTER", 0, -14); K.knopf(h, "Schließen", 150, 26, function() h:Hide(); if not InCombatLockdown() then f:Hide() end end):SetPoint("CENTER", 0, -46)
        f:HookScript("OnShow", function() if S.an() and S.db()[was] then h:ClearAllPoints(); h:SetAllPoints(f); h:Show() end end); f:HookScript("OnHide", function() h:Hide() end)
    end
    if soll and f:IsShown() then h:ClearAllPoints(); h:SetAllPoints(f); h:Show() elseif not soll then h:Hide() end
end
local BLASS = { gold = { "ContainerFrameCombinedBags.MoneyFrame", "ContainerFrame1MoneyFrame", "MerchantMoneyFrame", "OneForAllInfoBar" }, ort = { "MinimapCluster.ZoneTextButton", "MinimapCluster.BorderTop", "ZoneTextFrame", "SubZoneTextFrame", "MinimapZoneTextButton" } }
S.blass = {}
local function hole(p) local o = _G; for t in p:gmatch("[^%.]+") do o = type(o) == "table" and o[t] or nil end return type(o) == "table" and o.SetAlpha and o or nil end
local function blass()
    for was, l in pairs(BLASS) do local soll = S.an() and S.db()[was] == true
        for _, n in ipairs(l) do local f = hole(n); if f and soll and S.blass[n] == nil then S.blass[n] = f:GetAlpha() end if f and soll and f:GetAlpha() ~= 0 then f:SetAlpha(0) elseif f and not soll and S.blass[n] ~= nil then f:SetAlpha(S.blass[n]); S.blass[n] = nil end end end
end
function S.privat()
    cvarZurueck(); local d = S.db()
    if d.an then
        filtern()
        if S.spielKann() then
            if d.namen or d.fluestern then cvar("streamerMode", "1"); cvar("streamerNameMasking", d.namen and "1" or "0"); cvar("battleTagNameMasking", "1"); cvar("realIDNameMasking", "1"); cvar("playerBattleTagNameMasking", "1"); cvar("whisperMessageMasking", d.fluestern and "1" or "0") end
        end
        if d.freunde then cvar("showToastWindow", "0") end   -- "Freund ist online" mit BattleTag
        if d.einladung then cvar("blockTrades", "1"); cvar("blockChannelInvites", "1") end
    end
    for was in pairs(VORHANG) do K.sicher(vorhang, was) end blass()
end

-- Kamerarahmen ----------------------------------------------------------------------------------------------------------------------------------------------
local rahmen = {}
local function speichere(i) local f = rahmen[i]; local B, H = schirm(); local m = masse(f); if not m then return end local k = { x = m.l / B, y = 1 - (m.b + m.h) / H, w = m.w / B, h = m.h / H }; local d = S.db(); if i == 1 then d.vorlage, d.kamera, d.quelle = "eigen", k, nil else d.zweiterPlatz = k end S.neu() end
local function baueRahmen(i)
    local f = CreateFrame("Frame", "MichikusaKamera" .. i, UIParent, "BackdropTemplate"); f:SetFrameStrata("FULLSCREEN"); f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 }); f:SetBackdropColor(0.10, 0.08, 0.05, 0.72); f:SetBackdropBorderColor(0.95, 0.76, 0.30, 1)
    f:SetMovable(true); f:SetResizable(true); f:EnableMouse(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", function() f:StopMovingOrSizing(); speichere(i) end); if f.SetResizeBounds then f:SetResizeBounds(120, 68) end
    f.t = K.schrift(f, "GameFontNormalLarge", K.GOLD); f.t:SetPoint("CENTER", 0, 10); f.t:SetText(i == 1 and "Meine Kamera" or "Zweiter Bereich"); f.s = K.schrift(f, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); f.s:SetPoint("CENTER", 0, -10); f.s:SetWidth(200); f.s:SetJustifyH("CENTER"); f.s:SetText("Ziehen verschiebt, die Ecke ändert die Größe.")
    local g = CreateFrame("Button", nil, f); g:SetSize(20, 20); g:SetPoint("BOTTOMRIGHT", -2, 2); g:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up"); g:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end); g:SetScript("OnMouseUp", function() f:StopMovingOrSizing(); if i == 1 and S.db().frei ~= true then local m = masse(f); if m then f:SetHeight(f:GetWidth() * 9 / 16) end end speichere(i) end)
    K.knopf(f, "Fertig", 80, 22, function() S.zeichne(false) end):SetPoint("BOTTOM", 0, 8); rahmen[i] = f; return f
end
function S.zeichne(auf)   -- Rahmen zum Ziehen zeigen oder wegnehmen
    S.offen = auf; local B, H = schirm(); local l = auf and S.bereiche() or {}
    for i = 1, 2 do local k = i == 1 and l[1] or i == 2 and S.db().zweiter and l[#l] or nil; local f = rahmen[i]
        if k and auf and (i == 1 or #l > 1) then f = f or baueRahmen(i); f:ClearAllPoints(); f:SetSize(k.w * B, k.h * H); f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", k.x * B, -k.y * H); f:Show() elseif f then f:Hide() end end
end
local hoch
local function hochkant()   -- Hilfslinien fuer Ausschnitte im Hochformat; nur fuer dich zum Einrichten gedacht, darum duenn
    local soll = S.an() and S.db().hochkant == true; if soll and not hoch then hoch = CreateFrame("Frame", "MichikusaHochkant", UIParent); hoch:SetAllPoints(); hoch:EnableMouse(false); hoch.l = {}; for i = 1, 2 do local t = hoch:CreateTexture(nil, "BACKGROUND"); t:SetColorTexture(0.95, 0.76, 0.30, 0.55); t:SetWidth(2); hoch.l[i] = t end end
    if not hoch then return end hoch:SetShown(soll); local B, H = schirm(); local w = H * 9 / 16; for i, t in ipairs(hoch.l) do local x = B / 2 + (i == 1 and -w / 2 or w / 2); t:ClearAllPoints(); t:SetPoint("TOPLEFT", hoch, "TOPLEFT", x, 0); t:SetPoint("BOTTOMLEFT", hoch, "BOTTOMLEFT", x, 0) end
end

-- Schalten -----------------------------------------------------------------------------------------------------------------------------------------------------
function S.neu() if S.an() then S.streit, S.fest = nil, nil; S.ordne(); S.privat(); hochkant() end if S.offen then S.zeichne(true) end end
function S.schalte(an)
    if InCombatLockdown() then K.sag("Das geht erst nach dem Kampf.") return false end
    S.db().an = an or nil; S.streit, S.fest, S.warDa = nil, nil, nil; S.ordne(); S.privat(); hochkant()
    if an then
        local n = #S.meldung; K.sag("Streamen ist an." .. (S.bewegt > 0 and (" %d Teile sind zur Seite gerückt oder größer."):format(S.bewegt) or "") .. (n > 0 and " Kein Platz mehr für: " .. table.concat(S.meldung, ", ") .. "." or ""))
        if not S.spielKann() and S.db().namen then K.sag("Namen anderer Spieler kann erst die nächste Fassung des Spiels verbergen. Dann geht es von selbst mit.") end
    else
        S.zeichne(false); K.sag("Streamen ist aus. Alles steht wieder wie vorher."); if #S.brief > 0 then K.sag(#S.brief == 1 and "Währenddessen hat dir jemand geflüstert:" or #S.brief .. " Flüsternachrichten waren verborgen:"); for _, x in ipairs(S.brief) do print("|cffff80ff[" .. P.sauber(x[1], 40) .. "]:|r " .. P.sauber(x[2], 250)) end S.brief = {} end
    end
    K.neu(); return true
end
function S.umschalten() return S.schalte(not S.an()) end
function MichikusaStream() S.umschalten() end   -- fuer die Taste (Bindings.xml)
BINDING_NAME_MICHIKUSA_STREAM = "Streamen an oder aus"
function K.befehl(m) if m:lower() == "stream" then S.umschalten() return true end end   -- /michi stream
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev)
    if ev == "PLAYER_LOGIN" then
        local d = MichikusaDB and MichikusaDB.stream; if d and not d.an and d.alt and next(d.alt) then K.sicher(cvarZurueck) end   -- Absturz mitten im Ausschalten
        if d and d.an then K.sicher(S.privat); C_Timer.After(6, function() if S.an() then K.sicher(S.ordne); K.sicher(S.privat); K.sicher(hochkant); K.sag("Streamen ist noch an.") end end) end   -- erst warten, bis alle Addons ihren Platz haben
        C_Timer.NewTicker(2, function() if S.an() then K.sicher(S.pruefe); K.sicher(blass) end end)
    elseif not S.an() then return
    elseif ev == "PLAYER_REGEN_ENABLED" then if S.warten then S.warten = nil; C_Timer.After(0.5, function() K.sicher(S.ordne) end) end
    else C_Timer.After(1, function() K.sicher(S.neu) end) end
end)

end)(...)
;(function(...)   -- Kern/Chat.lua
-- Michikusa: der Chat des Spiels, schoener und uebersichtlicher. Eigene Arbeit, nichts aus Prat, ElvUI oder Chattynator.
-- Angefasst wird nur, was man SIEHT: Nach jedem Neuzeichnen ruft das Spiel uns auf (AddOnDisplayRefreshedCallback), dann aendern wir die sichtbaren Zeilen.
-- Der gespeicherte Verlauf bleibt Wort fuer Wort, wie er ist. Geheime Texte (Kampf im Dungeon) lassen wir unveraendert stehen. Gesendet wird nichts veraendert.
-- Lage, Groesse, Reiter, Kanaele und Farben des Spielers bleiben. Alles laesst sich mit einem Klick zuruecknehmen.
local K = MichikusaKern
local P = K.planer
local rein = P.rein
local C = { netze = {}, alt = {}, fenster = {}, neues = {} }
K.chat = C
local WEISS = "Interface\\Buttons\\WHITE8X8"
local ART = "Interface\\AddOns\\Michikusa\\OneForAll\\Assets\\"
C.STILE = { { "gasthaus", "Gasthaus" }, { "klar", "Klar" }, { "nacht", "Pergament bei Nacht" } }
local STIL = {
    gasthaus = { grund = { 0.075, 0.048, 0.028, 0.80 }, bild = ART .. "leather", bildfarbe = { 0.62, 0.42, 0.26, 0.34 }, rand = { 0.80, 0.62, 0.28, 0.85 }, akzent = { 0.90, 0.72, 0.32 }, ruhig = { 0.70, 0.62, 0.50 }, luft = 7, umriss = "" },
    klar = { grund = { 0.05, 0.06, 0.08, 0.42 }, akzent = { 0.62, 0.82, 1.00 }, ruhig = { 0.66, 0.70, 0.76 }, luft = 9, schrift = "Fonts\\ARIALN.TTF", umriss = "", kante = true },
    nacht = { grund = { 0.045, 0.050, 0.095, 0.88 }, bild = ART .. "parchment", bildfarbe = { 0.34, 0.36, 0.58, 0.55 }, rand = { 0.62, 0.66, 0.82, 0.70 }, akzent = { 0.93, 0.74, 0.80 }, ruhig = { 0.64, 0.66, 0.80 }, luft = 8, umriss = "OUTLINE", zweig = true, reiter = "Fonts\\MORPHEUS.TTF" },
}
local WERK = { kurz = true, klasse = true, zeit = false, gleich = true, fluestern = true, trennen = true, netz = true, knoepfe = true, fluesterer = true }
function C.db()
    MichikusaDB = MichikusaDB or {}; local d = MichikusaDB.chat
    if type(d) ~= "table" then d = { an = not K.OEFFENTLICH, stil = not K.OEFFENTLICH and IsMacClient and IsMacClient() == true and "nacht" or nil }; MichikusaDB.chat = d end   -- bei uns auf Wunsch gleich an, am Mac mit Kirschblueten; wird gespeichert und bleibt danach, wie gewaehlt. Im Paket fuer alle aus
    return d
end
function C.an() return C.db().an == true end
function C.stil() local s = C.db().stil; return STIL[s] and s or K.OEFFENTLICH and "klar" or "gasthaus" end
function C.wert(n) local v = C.db()[n]; if v == nil then return WERK[n] end return v end

-- Zeilen --------------------------------------------------------------------------------------------------------------------------------------------------
local KURZ = { GUILD = "G", OFFICER = "O", PARTY = "Gr", RAID = "SZ", INSTANCE_CHAT = "I", GUILD_DISCORD = "DC" }
local KANAL = { Allgemein = "A", Handel = "H", Dienstleistungen = "D", LokaleVerteidigung = "LV", WeltVerteidigung = "WV", SucheNachGruppe = "SNG", Gildenrekrutierung = "GR", General = "A", Trade = "H" }
function C.kanalname(nr, name)
    local n = name:gsub("^%d+%.%s*", ""); n = n:match("^(.-)%s+%-%s") or n; local k = KANAL[n:gsub("%s", "")]; if k then return k end
    n = n:match("^(%S+)") or n; return #n > 10 and tostring(nr) or n
end
local function form(name, ersatz) local t = _G[name]; t = type(t) == "string" and t or ersatz; local a, b = t:match("^(.-)%%s(.*)$"); return a or "", b or "" end   -- Text vor und nach dem Namen
local function fest(t) return (t:gsub("(%W)", "%%%1")) end
local function klassenfarbe(guid)
    guid = rein(guid); if type(guid) ~= "string" or not guid:find("^Player%-") or not GetPlayerInfoByGUID then return end
    local ok, _, klasse = pcall(GetPlayerInfoByGUID, guid); klasse = ok and rein(klasse); local c = klasse and RAID_CLASS_COLORS and RAID_CLASS_COLORS[klasse]
    return c and ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255)
end
local function netz(t)   -- Internetadressen anklickbar; Links des Spiels bleiben heil, weil nur ausserhalb von |H...|h ersetzt wird
    local function eine(a)
        local ende = a:match("[%.,;:!%?%)]+$") or ""; a = a:sub(1, #a - #ende); local nr = C.netze[a]; if not nr then nr = #C.netze + 1; C.netze[nr], C.netze[a] = a, nr end
        return "|Haddon:Michikusa:netz:" .. nr .. "|h|cff7fc8ff[" .. a .. "]|r|h" .. ende
    end
    local r, p = {}, 1
    while true do
        local a, b = t:find("|H.-|h.-|h", p); local frei = t:sub(p, a and a - 1 or -1)
        r[#r + 1] = frei:gsub("https?://[^%s|]+", eine):gsub("^www%.[%w%-]+%.[^%s|]+", eine):gsub("(%s)(www%.[%w%-]+%.[^%s|]+)", function(l, x) return l .. eine(x) end)
        if not a then break end r[#r + 1] = t:sub(a, b); p = b + 1
    end
    return table.concat(r)
end
-- m = Eintrag des Spiels { message, timestamp, extraData = { id, zugang, art, Ereignis, { Angaben }, ... } }; Antwort: neuer Text, Art der Zeile
function C.zeile(m, anzahl)
    local t = rein(m.message); if type(t) ~= "string" then return end
    local x = type(m.extraData) == "table" and m.extraData or {}; local ev, a = rein(x[4]), x[5]; ev = type(ev) == "string" and ev:match("^CHAT_MSG_(.+)$") or nil; a = type(a) == "table" and a or {}
    local uhr = ""; local z, rest = t:match("^(%d%d?:%d%d[:%d]*%s?[AP]?M?%s)(.*)$"); if z then uhr, t = "|cff8c8c8c" .. z .. "|r", rest elseif C.wert("zeit") and tonumber(rein(m.timestamp)) then uhr = "|cff8c8c8c" .. date("%H:%M", time() - (GetTime() - m.timestamp)) .. "|r " end
    if C.wert("klasse") and ev then local f = klassenfarbe(a[12]); if f then t = t:gsub("(|Hplayer:[^|]+|h)%[([^%]|]+)%]|h", function(l, n) return l .. "[" .. f .. n .. "|r]|h" end, 1) end end
    local art = ev
    if C.wert("kurz") then
        t = t:gsub("|Hchannel:channel:(%d+)|h%[(.-)%]|h", function(nr, n) return ("|Hchannel:channel:%s|h[%s]|h"):format(nr, C.kanalname(nr, n)) end, 1)
        t = t:gsub("|Hchannel:([%u_]+)|h%[(.-)%]|h", function(k, n) return KURZ[k] and ("|Hchannel:%s|h[%s]|h"):format(k, KURZ[k]) or nil end, 1)
        if ev == "SAY" or ev == "WHISPER" then local _, b = form("CHAT_" .. ev .. "_GET", ev == "SAY" and "%s sagt: " or "%s flüstert: "); t = t:gsub("(|Hplayer:.-|h.-|h)" .. fest(b), ev == "SAY" and "%1: " or "von %1: ", 1)
        elseif ev == "WHISPER_INFORM" then local v = form("CHAT_WHISPER_INFORM_GET", "Zu %s: "); if v ~= "" and t:sub(1, #v) == v then t = "an " .. t:sub(#v + 1) end end
    end
    if C.wert("netz") and (t:find("://", 1, true) or t:find("www.", 1, true)) then t = netz(t) end
    if anzahl and anzahl > 1 then t = t .. " |cff8c8c8c(" .. anzahl .. "-mal)|r" end
    return uhr .. t, art
end
local GRUPPE = { WHISPER = "w", WHISPER_INFORM = "w", BN_WHISPER = "w", BN_WHISPER_INFORM = "w", GUILD = "g", OFFICER = "g", GUILD_DISCORD = "g", PARTY = "p", PARTY_LEADER = "p", RAID = "p", RAID_LEADER = "p", INSTANCE_CHAT = "p", INSTANCE_CHAT_LEADER = "p", CHANNEL = "k", SAY = "s", YELL = "s", EMOTE = "s", TEXT_EMOTE = "s" }
local function zubehoer(f) local o = C.fenster[f]; if not o.halter then o.halter = CreateFrame("Frame", nil, f); o.halter:SetAllPoints(); o.halter:SetFrameLevel(math.max(0, (f:GetFrameLevel() or 1) - 1)); o.toene, o.striche = {}, {} end return o end
function C.zeichne(f)   -- vom Spiel nach jedem Neuzeichnen gerufen
    local o = C.fenster[f]; if not o or not C.an() or type(f.visibleLines) ~= "table" then return end
    C.zeilenHoch(f); zubehoer(f); local S = STIL[C.stil()]; local nT, nS, vorher = 0, 0, nil; local gleich = C.wert("gleich"); local n = #f.visibleLines
    local function text(i) local l = f.visibleLines[i]; local m = l and l.messageInfo; return m and rein(m.message) or nil end
    local i = 1; o.zeilen = o.zeilen or {}
    while i <= n do   -- 1 ist die neueste Zeile
        local l = f.visibleLines[i]; local m = l.messageInfo; local zahl, bis = 1, i
        if m then
            local t0 = rein(m.message); if gleich and type(t0) == "string" then while bis < n and text(bis + 1) == t0 do bis = bis + 1; zahl = zahl + 1 end end
            local t, art = C.zeile(m, zahl); if t then l:SetText(t); for j = i + 1, bis do f.visibleLines[j]:SetText("") end end
            local g = GRUPPE[art or ""] or "x"
            if C.wert("fluestern") and g == "w" then nT = nT + 1; local b = o.toene[nT] or o.halter:CreateTexture(nil, "BACKGROUND", nil, 3); o.toene[nT] = b; b:SetColorTexture(1, 0.45, 0.85, 0.13); b:ClearAllPoints(); b:SetPoint("TOPLEFT", l, "TOPLEFT", -4, 0); b:SetPoint("BOTTOMRIGHT", l, "BOTTOMRIGHT", 0, 0); b.zeile = l; b:Show() end
            if C.wert("trennen") and vorher and vorher ~= g then nS = nS + 1; local b = o.striche[nS] or o.halter:CreateTexture(nil, "BACKGROUND", nil, 4); o.striche[nS] = b; b:SetColorTexture(S.akzent[1], S.akzent[2], S.akzent[3], 0.16); b:SetHeight(1); b:ClearAllPoints(); b:SetPoint("BOTTOMLEFT", l, "BOTTOMLEFT", 0, -1); b:SetPoint("BOTTOMRIGHT", l, "BOTTOMRIGHT", -20, -1); b.zeile = l; b:Show() end
            vorher = g
        end
        i = bis + 1
    end
    for j = nT + 1, #o.toene do o.toene[j]:Hide() end for j = nS + 1, #o.striche do o.striche[j]:Hide() end
end

-- Aussehen: alles, was wir verstecken, wird vorher gemerkt ----------------------------------------------------------------------------------------------------
local FLAECHEN = { "Background", "TopLeftTexture", "BottomLeftTexture", "TopRightTexture", "BottomRightTexture", "LeftTexture", "RightTexture", "BottomTexture", "TopTexture", "ButtonFrameBackground", "ButtonFrameTopLeftTexture", "ButtonFrameBottomLeftTexture", "ButtonFrameTopRightTexture", "ButtonFrameBottomRightTexture", "ButtonFrameLeftTexture", "ButtonFrameRightTexture", "ButtonFrameBottomTexture", "ButtonFrameTopTexture" }
local function leer(o) if type(o) == "table" and o.GetTexture and C.alt[o] == nil then local b = rein(o:GetTexture()); C.alt[o] = b or false; o:SetTexture(nil) end end   -- Bild weg, Rahmen bleibt: das Spiel darf ihn weiter ein- und ausblenden
local function reiter(f, S)
    local t = _G[f:GetName() .. "Tab"]; if type(t) ~= "table" then return end
    for _, n in ipairs({ "Left", "Middle", "Right", "ActiveLeft", "ActiveMiddle", "ActiveRight", "HighlightLeft", "HighlightMiddle", "HighlightRight", "glow" }) do leer(t[n]) end
    if not t.michi then t.michi = { fuell = t:CreateTexture(nil, "BACKGROUND", nil, -2), strich = t:CreateTexture(nil, "BORDER", nil, 2), punkt = t:CreateTexture(nil, "OVERLAY", nil, 6) }; local m = t.michi
        m.fuell:SetPoint("BOTTOMLEFT", 1, 0); m.fuell:SetPoint("TOPRIGHT", -1, -10); m.strich:SetPoint("BOTTOMLEFT", 6, 0); m.strich:SetPoint("BOTTOMRIGHT", -6, 0); m.strich:SetHeight(2)
        m.punkt:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"); m.punkt:SetSize(7, 7); m.punkt:SetPoint("TOPRIGHT", -4, -11) end
    C.reiterFarbe(t, f)
end
function C.reiterFarbe(t, f)
    local m = t.michi; if not m then return end local S = STIL[C.stil()]; local an = C.an(); f = f or _G["ChatFrame" .. (t:GetID() or 0)]; local vorn = f and f:IsShown() == true
    m.fuell:SetShown(an and vorn and not S.kante); m.strich:SetShown(an and vorn); if not an then m.punkt:Hide() return end
    m.fuell:SetColorTexture(S.grund[1], S.grund[2], S.grund[3], S.grund[4]); m.strich:SetColorTexture(S.akzent[1], S.akzent[2], S.akzent[3], 0.95); m.punkt:SetVertexColor(1, 0.45, 0.35)
    local s = t.GetFontString and t:GetFontString() or t.Text; if type(s) == "table" and s.SetTextColor then local c = vorn and S.akzent or S.ruhig; if not t.selectedColorTable then s:SetTextColor(c[1], c[2], c[3]) end
        if s.GetFont and s.SetFont then if not t.michiSchrift then t.michiSchrift = { s:GetFont() } end local a = t.michiSchrift; if a[1] then s:SetFont(S.reiter or a[1], S.reiter and 12 or a[2], a[3] or "") end end end
    local hell = ChatFrameUtil and ChatFrameUtil.IsTabAlerting and rein(K.sicher(ChatFrameUtil.IsTabAlerting, t)) == true; m.punkt:SetShown(hell and not vorn)
end
local function schriftart(f, S)
    local o = C.fenster[f]; local a, g, u = f:GetFont(); if not a then return end if not o.schrift then o.schrift = { a, g, u or "" } end
    local gr = tonumber(C.db().groesse) or o.schrift[2]; local neu, um = S.schrift or o.schrift[1], S.umriss ~= "" and S.umriss or o.schrift[3]
    if a ~= neu or g ~= gr or (u or "") ~= um then o.setzt = true; f:SetFont(neu, gr, um); o.setzt = nil end
end
-- Die oberste Zeile ist ganz zu sehen oder gar nicht. Die Zeilen haengen im Spiel am Chatfenster (von unten nach oben), nicht an ihrem Beschnittrahmen: nur dessen Oberkante rueckt, Groesse, Platz und Zeilen bleiben.
function C.ganzeZeilen(f, aus)
    local o, c = C.fenster[f], f.FontStringContainer; if not (o and type(c) == "table" and c.SetAllPoints) then return end
    if aus then if o.kapp then o.kapp = nil; c:ClearAllPoints(); c:SetAllPoints(f) end return end
    local h, a, g, u = rein(f:GetHeight()), f:GetFont(); if type(h) ~= "number" or not a then return end h = h - (f.editBox and C.anker[f.editBox] and C.HUB - 2 or 0)
    if o.zh ~= h or o.zg ~= g or o.za ~= a then
        if not o.zm then o.zm = f:CreateFontString(nil, "BACKGROUND"); o.zm:Hide() end o.zm:SetFont(a, g, u or ""); local z = o.zm.GetLineHeight and rein(o.zm:GetLineHeight()); if type(z) ~= "number" or z <= 4 then return end
        o.zh, o.zg, o.za = h, g, a; local rest = h > z and h % z or 0; if rest > z - 1 or rest < 1 then rest = 0 end o.rest = rest + z * 0.07   -- die Unterlaengen der Zeile darueber ragen 2 Bildpunkte herein, nach 5 beginnen die eigenen Buchstaben (an der Aufnahme gemessen)
    end
    if (o.kapp or 0) ~= o.rest then o.kapp = o.rest; c:ClearAllPoints(); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -o.rest); c:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0) end
end
local function grund(f, S)
    local o = C.fenster[f]; local g = o.grund
    if not g then
        g = CreateFrame("Frame", "Michikusa" .. f:GetName() .. "Grund", f, "BackdropTemplate"); o.grund = g; g:SetFrameLevel(math.max(0, (f:GetFrameLevel() or 1) - 1)); g:EnableMouse(false)
        g.bild = g:CreateTexture(nil, "BACKGROUND", nil, 1); g.bild:SetPoint("TOPLEFT", 3, -3); g.bild:SetPoint("BOTTOMRIGHT", -3, 3); g.kante = g:CreateTexture(nil, "BORDER"); g.kante:SetWidth(2); g.kante:SetPoint("TOPLEFT"); g.kante:SetPoint("BOTTOMLEFT")
        g.zweig = g:CreateTexture(nil, "BACKGROUND", nil, 2); g.zweig:SetTexture(K.BILDER .. "zweig"); g.zweig:SetSize(118, 88); g.zweig:SetPoint("TOPRIGHT", -4, -4)
    end
    local l = S.luft; g:ClearAllPoints(); g:SetPoint("TOPLEFT", f, "TOPLEFT", -l, l - 1); g:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", l + 12, -l)
    g:SetBackdrop({ bgFile = WEISS, edgeFile = S.rand and "Interface\\Tooltips\\UI-Tooltip-Border" or nil, edgeSize = S.rand and 11 or nil, insets = S.rand and { left = 2, right = 2, top = 2, bottom = 2 } or nil }); g:SetBackdropColor(S.grund[1], S.grund[2], S.grund[3], S.grund[4]); if S.rand then g:SetBackdropBorderColor(S.rand[1], S.rand[2], S.rand[3], S.rand[4]) end
    g.bild:SetShown(S.bild ~= nil); if S.bild then g.bild:SetTexture(S.bild); g.bild:SetVertexColor(S.bildfarbe[1], S.bildfarbe[2], S.bildfarbe[3], S.bildfarbe[4]) end
    g.kante:SetShown(S.kante == true); g.kante:SetColorTexture(S.akzent[1], S.akzent[2], S.akzent[3], 0.75); g.zweig:SetShown(S.zweig == true); g.zweig:SetAlpha(0.30); g:Show()
end
local function eingabe(f, S)
    local e = f.editBox or _G[f:GetName() .. "EditBox"]; if type(e) ~= "table" then return end local n = e:GetName() or ""
    for _, t in ipairs({ _G[n .. "Left"] or false, _G[n .. "Mid"] or false, _G[n .. "Right"] or false, e.focusLeft or false, e.focusMid or false, e.focusRight or false }) do if t then leer(t) end end
    if not e.michi then e.michi = CreateFrame("Frame", nil, e, "BackdropTemplate"); e.michi:SetFrameLevel(math.max(0, (e:GetFrameLevel() or 1) - 1)); e.michi:SetPoint("TOPLEFT", 3, -4); e.michi:SetPoint("BOTTOMRIGHT", -3, 4); e.michi:EnableMouse(false); e.michi.strich = e.michi:CreateTexture(nil, "BORDER"); e.michi.strich:SetHeight(1); e.michi.strich:SetPoint("BOTTOMLEFT", 5, 1); e.michi.strich:SetPoint("BOTTOMRIGHT", -5, 1) end
    e.michi:SetBackdrop({ bgFile = WEISS, edgeFile = S.rand and "Interface\\Tooltips\\UI-Tooltip-Border" or nil, edgeSize = S.rand and 9 or nil, insets = S.rand and { left = 2, right = 2, top = 2, bottom = 2 } or nil }); e.michi:SetBackdropColor(S.grund[1] * 0.7, S.grund[2] * 0.7, S.grund[3] * 0.7, math.min(0.95, S.grund[4] + 0.25)); if S.rand then e.michi:SetBackdropBorderColor(S.rand[1], S.rand[2], S.rand[3], S.rand[4] * 0.7) end
    e.michi.strich:SetShown(not S.rand); e.michi.strich:SetColorTexture(S.akzent[1], S.akzent[2], S.akzent[3], 0.6); e.michi:Show()
end

-- Knopfreihe zum Schreiben --------------------------------------------------------------------------------------------------------------------------------------
-- Zu: beschriftete Knoepfe in dem Streifen, in dem sonst die Eingabe aufgeht. Offen: nur die Kuerzel rechts in der Eingabezeile, der aktuelle leuchtet.
local HEIM, INST = LE_PARTY_CATEGORY_HOME or 1, LE_PARTY_CATEGORY_INSTANCE or 2
-- Kanaele: immer frisch gefragt, nie beigetreten oder verlassen. "Gebiet" ist der Kanal Allgemein des Ortes, an dem man gerade ist (Kennung 1 im Spiel); "ZWEI" heisst nur noch aus Gewohnheit so (gespeicherte Wahl) und meint den Handel.
local function beigetreten() local r = {}; if not GetChannelList then return r end local l = { GetChannelList() }; for i = 1, #l, 3 do local nr, n = tonumber(rein(l[i])), rein(l[i + 1]); if nr and type(n) == "string" and rein(l[i + 2]) ~= true then local q = C_ChatInfo and C_ChatInfo.GetChannelInfoFromIdentifier and K.sicher(C_ChatInfo.GetChannelInfoFromIdentifier, tostring(nr)); r[#r + 1] = { nr = nr, name = type(q) == "table" and rein(q.name) or n, kennung = type(q) == "table" and rein(q.zoneChannelID) or nil } end end return r end
function C.kanal(was)
    -- Die Nummern sind bei jedem anders (bei einem liegt Allgemein auf 2 und Handel auf 3): erkannt wird die Art, nie die Nummer.
    local gebiet, handel
    for _, k in ipairs(beigetreten()) do
        local n = k.name:gsub("^%d+%.%s*", ""); if k.kennung == 1 or n:find("^Allgemein") or n:find("^General") then gebiet = gebiet or k elseif k.kennung == 2 or n:find("^Handel") or n:find("^Trade") then handel = handel or k end
    end
    if was == "GEBIET" then return gebiet end return handel   -- kein Handel in diesem Gebiet: kein Knopf
end
local function kanalwort(k) local n = k.name:gsub("^%d+%.%s*", ""); n = n:match("^(.-)%s+%-%s") or n; n = n:gsub("%s*%(.-%)", ""); if #n > 14 then n = n:sub(1, 12):gsub("[\194-\244][\128-\191]*$", "") .. "." end return n end
local function antwortZiel() local f = ChatFrameUtil and ChatFrameUtil.GetLastTellTarget or ChatEdit_GetLastTellTarget; local n = f and rein(K.sicher(f)); return type(n) == "string" and n ~= "" and n or nil end
C.WEGE = {   -- Kennung, Knopf, Kuerzel, Anrede in der Eingabezeile, Farbe aus, moeglich?
    { "SAY", "Sagen", "S", "Laut sagen: ", "SAY", function() return true end },
    { "PARTY", "Gruppe", "Gr", "An die Gruppe: ", "PARTY", function() return IsInGroup(HEIM) == true and not (IsInRaid(HEIM) == true) end },
    { "RAID", "Schlachtzug", "SZ", "An den Schlachtzug: ", "RAID", function() return IsInRaid(HEIM) == true end },
    { "INSTANCE_CHAT", "Instanz", "I", "An die Instanzgruppe: ", "INSTANCE_CHAT", function() return IsInGroup(INST) == true end },
    { "GUILD", "Gilde", "G", "An die Gilde: ", "GUILD", function() return IsInGuild() == true end },
    { "ANTWORT", "Antworten", "Fl", nil, "WHISPER", function() return antwortZiel() ~= nil end },
    { "GEBIET", "Gebiet", "A", nil, "CHANNEL", function() return C.kanal("GEBIET") ~= nil end, kanal = true },
    { "ZWEI", "Handel", "H", nil, "CHANNEL", function() return C.kanal("ZWEI") ~= nil end, kanal = true },
}
-- Mitspieler zum Fluestern (Wunsch vom 29.12.2026): in der Gruppe bis zu vier Vornamen in Klassenfarbe, im Schlachtzug keine
local kennt = {}
local function kuerze(n, z) local t, i = {}, 0; for b in n:gmatch("[%z\1-\127\194-\244][\128-\191]*") do i = i + 1; if i <= z then t[#t + 1] = b end end return table.concat(t) .. (i > z and "." or "") end
function C.leute()
    local l, da = {}, {}; if not C.wert("fluesterer") or not IsInGroup() then return l end   -- im Schlachtzug sind party1 bis 4 die eigene Untergruppe
    for i = 1, 4 do local u = "party" .. i; if UnitExists(u) then
        local voll = P.voll(u); if voll and voll ~= P.ich() and voll ~= UNKNOWNOBJECT and voll ~= UNKNOWN and (not UnitIsPlayer or rein(UnitIsPlayer(u)) ~= false) then
            local w = kennt[voll]; if not w then w = { "WER:" .. voll, "", "", nil, "WHISPER", function() return true end, an = voll }; kennt[voll] = w end
            w.vor, w.nach = voll:match("^(%S+)%s*(.*)$"); w.klasse = rein((select(2, UnitClass(u)))); w.weg = rein(UnitIsConnected(u)) == false; l[#l + 1] = w; da[w.vor] = (da[w.vor] or 0) + 1
        end end end
    for _, w in ipairs(l) do w[2] = kuerze(w.vor, 10) .. (da[w.vor] > 1 and w.nach ~= "" and " " .. kuerze(w.nach, 1):gsub("%.$", "") .. "." or "") end   -- gleicher Vorname: erster Buchstabe des Nachnamens dazu
    return l
end
local AUFKLAPP = { "FLUESTERN", "Flüstern", "Fl", nil, "WHISPER", function() return true end }
local function istDabei(n) for _, w in ipairs(C.leute()) do if w.an == n then return w end end end
local function gewollt(w) local v = (C.db().wege or {})[w[1]]; if v == nil then return true end return v end
local leiste
local function box() return ChatFrameUtil and ChatFrameUtil.ChooseBoxForSend and ChatFrameUtil.ChooseBoxForSend() or ChatFrame1 and ChatFrame1.editBox end
local function offen(e) return e ~= nil and e:IsShown() == true and (not e.HasFocus or e:HasFocus() ~= false) end
function C.schreibe(w)   -- nur aus einem Klick. Schon getippter Text bleibt stehen
    local e = box(); if not e then return false end local kn = w.kanal and C.kanal(w[1]) or nil; if w.kanal and not kn or not w[6]() then C.leiste() return false end   -- inzwischen nicht mehr moeglich: gar nicht erst aufmachen
    local U = ChatFrameUtil or {}; local tippt = offen(e); C.neues[w[1]] = nil
    if w.an then if not istDabei(w.an) then C.leiste() return false end e:SetTellTarget(w.an); e:SetChatType("WHISPER"); if C.klappe then C.klappe:Hide() end
    elseif w[1] == "ANTWORT" then local z = antwortZiel(); if not z then return false end e:SetTellTarget(z); e:SetChatType("WHISPER")
    elseif w.kanal then e:SetChannelTarget(kn.nr); e:SetChatType("CHANNEL")
    else e:SetChatType(w[1]) end
    if C.db().merken and w[1] ~= "ANTWORT" and not w.an and e.SetStickyType then e:SetStickyType(e:GetChatType()) end   -- Verlaesst man Gruppe oder Gilde, faellt das Spiel selbst auf Sagen zurueck
    if not tippt and U.ActivateChat then U.ActivateChat(e) end   -- erst der Kanal, dann aufmachen. Wird schon getippt, wechselt nur der Kanal; Text, Raender und Beschriftung der Zeile gehoeren dem Spiel
    e:UpdateHeader(); C.leiste(); return true
end
local function aktuell(e) local a = e and e.GetChatType and rein(e:GetChatType()); if a == "WHISPER" or a == "BN_WHISPER" then local z = e.GetTellTarget and rein(e:GetTellTarget()); if type(z) == "string" and istDabei(z) then return "WER:" .. z end return "ANTWORT" elseif a == "CHANNEL" then local nr = tostring(rein(e:GetChannelTarget())); for _, x in ipairs({ "GEBIET", "ZWEI" }) do local k = C.kanal(x); if k and nr == tostring(k.nr) then return x end end return nil end return a end
local function wahl()   -- Rechtsklick: welche Knoepfe?
    local m = C.wahlfenster
    if not m then
        m = CreateFrame("Frame", "MichikusaChatWahl", UIParent, "BackdropTemplate"); K.rand(m); m:SetSize(230, 56 + #C.WEGE * 26); m:SetFrameStrata("DIALOG"); m:EnableMouse(true); C.wahlfenster = m; m:Hide(); if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "MichikusaChatWahl" end
        local t = K.schrift(m, "GameFontNormal", K.GOLD); t:SetPoint("TOPLEFT", 18, -16); t:SetText("Welche Knöpfe zeigen?"); m.h = {}
        for i, w in ipairs(C.WEGE) do local h = CreateFrame("CheckButton", nil, m, "UICheckButtonTemplate"); h:SetSize(24, 24); h:SetPoint("TOPLEFT", 16, -12 - i * 26); local s = K.schrift(m, "GameFontHighlight", { 0.96, 0.92, 0.84 }); s:SetPoint("LEFT", h, "RIGHT", 6, 0); s:SetText(w[2]); h:SetScript("OnClick", function(b) local d = C.db(); d.wege = d.wege or {}; d.wege[w[1]] = b:GetChecked() and true or false; C.leiste() end); m.h[i] = h end
    end
    if m:IsShown() then m:Hide() return end
    for i, w in ipairs(C.WEGE) do m.h[i]:SetChecked(gewollt(w)) end m:ClearAllPoints(); m:SetPoint("BOTTOMLEFT", leiste, "TOPLEFT", 0, 10); m:Show()
end
C.wahl = wahl
local function wortFarbe(w) local c = w.an and (w.weg and { r = 0.55, g = 0.55, b = 0.55 } or w.klasse and RAID_CLASS_COLORS and RAID_CLASS_COLORS[w.klasse]) or ChatTypeInfo and ChatTypeInfo[w[5]] or { r = 1, g = 1, b = 1 }; return c end
local function zahlText(n) return n and n > 0 and " |cffff8c66" .. (n > 9 and "9+" or n) .. "|r" or "" end
function C.klappen()   -- zu wenig Platz in der Reihe: die Namen klappen ueber dem Knopf auf, nach oben, damit unten nichts verdeckt wird
    local k = C.klappe
    if not k then k = CreateFrame("Frame", "MichikusaChatFluestern", UIParent, "BackdropTemplate"); C.klappe = k; k:SetFrameStrata("DIALOG"); k:EnableMouse(true); k.z = {}; k:SetBackdrop({ bgFile = WEISS, edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 11, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); k:SetBackdropColor(0.07, 0.055, 0.045, 0.95); k:SetBackdropBorderColor(0.75, 0.60, 0.30, 1); k:Hide() end
    if k:IsShown() then k:Hide() return end
    local l, br = C.leute(), 90; for i, w in ipairs(l) do local z = k.z[i]
        if not z then z = CreateFrame("Button", nil, k); z:SetHeight(20); z:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 20); z:SetPoint("RIGHT", -4, 0); z:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD"); z.t = z:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); z.t:SetPoint("LEFT", 6, 0); z:SetScript("OnClick", function(s) C.schreibe(s.w) end); k.z[i] = z end
        z.w = w; local c = wortFarbe(w); z.t:SetText(w.an .. (w.weg and ", offline" or "") .. zahlText(C.neues[w[1]])); z.t:SetTextColor(c.r, c.g, c.b); br = math.max(br, (z.t:GetStringWidth() or 60) + 22); z:Show() end
    for i = #l + 1, #k.z do k.z[i]:Hide() end
    if #l == 0 then return end k:SetSize(br, #l * 20 + 8); k:ClearAllPoints(); k:SetPoint("BOTTOMLEFT", leiste, "TOPLEFT", 0, 4); k:Show()
end
-- Wunsch vom 29.12.2026: Knoepfe UNTER dem Schreibfeld. Die Reihe bleibt, wo sie war; das Schreibfeld rueckt um ihre Hoehe nach oben in den unteren Rand des Chatfensters,
-- und die Zeilen beginnen darueber. Das Chatfenster selbst wird weder verschoben noch veraendert, Leisten und Meterzahl darunter bleiben frei.
C.HUB, C.anker = 22, {}
local feld
function C.rauf(e)   -- Schreibfeld um die Hoehe der Reihe anheben; der alte Platz ist gemerkt
    if C.anker[e] then return end local l = {}; for i = 1, e:GetNumPoints() do l[i] = { e:GetPoint(i) } end if #l == 0 then return end
    C.anker[e] = l; e:ClearAllPoints(); for _, p in ipairs(l) do e:SetPoint(p[1], p[2], p[3], p[4], (p[5] or 0) + C.HUB) end
end
function C.runter(e) local l = C.anker[e]; if not l then return end C.anker[e] = nil; e:ClearAllPoints(); for _, p in ipairs(l) do e:SetPoint(p[1], p[2], p[3], p[4], p[5]) end end
function C.zeilenHoch(f) local z = f.visibleLines and f.visibleLines[1]; if z then z:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, C.anker[f.editBox] and C.HUB - 2 or 0) end end
function C.feld(e)   -- ist gerade nichts offen: blasses Feld an derselben Stelle, ein Klick oeffnet die Zeile
    for f in pairs(C.fenster) do if f.editBox and not C.anker[f.editBox] then C.rauf(f.editBox); C.zeilenHoch(f) end end
    if not feld then
        feld = CreateFrame("Button", "MichikusaChatFeld", UIParent); feld:SetFrameStrata("LOW"); feld:SetFrameLevel(20); feld.f = feld:CreateTexture(nil, "BACKGROUND"); feld.f:SetAllPoints(); feld.t = feld:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); feld.t:SetTextColor(0.72, 0.68, 0.60); feld.t:SetPoint("LEFT", 10, 0); feld.t:SetText("Schreiben"); C.leeresFeld = feld
        feld:SetScript("OnClick", function() local b = box(); if b and not offen(b) and ChatFrameUtil and ChatFrameUtil.ActivateChat then ChatFrameUtil.ActivateChat(b) end end)
    end
    local S = STIL[C.stil()]; feld.f:SetColorTexture(S.grund[1] * 0.6, S.grund[2] * 0.6, S.grund[3] * 0.6, 0.70); feld:ClearAllPoints(); feld:SetPoint("TOPLEFT", e, "TOPLEFT", 5, -6); feld:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", -5, 6); feld:SetShown(not (e:IsShown() and (offen(e) or (e:GetAlpha() or 1) > 0.9)))
end
function C.feldWeg() if feld then feld:Hide() end for f in pairs(C.fenster) do if f.editBox then C.runter(f.editBox) end C.zeilenHoch(f) end end
function C.leiste()
    local e = box(); if not e then return end
    if not (C.an() and C.wert("knoepfe")) then if leiste then leiste:Hide() end C.feldWeg() return end
    if not leiste then leiste = CreateFrame("Frame", "MichikusaChatKnoepfe", UIParent); leiste:SetHeight(20); leiste.k = {}; C.reihe = leiste end
    C.feld(e)
    local S, auf, jetzt = STIL[C.stil()], false, nil; if offen(e) then jetzt = aktuell(e) end
    local x, i, zeige = 0, 0, {}; local leute = C.leute(); local ziel = antwortZiel()
    for _, w in ipairs(C.WEGE) do if gewollt(w) and K.sicher(w[6]) == true and not (w[1] == "ANTWORT" and ziel and istDabei(ziel)) then zeige[#zeige + 1] = w end end   -- Antworten bleibt fuer alle, die keinen eigenen Knopf haben
    AUFKLAPP.summe = 0; for _, w in ipairs(leute) do AUFKLAPP.summe = AUFKLAPP.summe + (C.neues[w[1]] or 0) end C.neues.FLUESTERN = AUFKLAPP.summe > 0 and AUFKLAPP.summe or nil
    local platz = (e:GetWidth() or 460) - 10; local rand, gr, klein = 16, nil, {}   -- klein[Kennung]: dieser Knopf zeigt nur sein Kuerzel
    leiste.mass = leiste.mass or leiste:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); leiste.mass:Hide(); local sa, sg, su = leiste.mass:GetFont(); if not leiste.schrift then leiste.schrift = { sa, sg, su or "" } end sa, sg, su = leiste.schrift[1], leiste.schrift[2], leiste.schrift[3]; gr = sg
    local function stufe(r, minus) rand, gr = r, math.max(8, (sg or 10) - minus); if sa then leiste.mass:SetFont(sa, gr, su) end end stufe(16, 0)
    local function name(w, k) if k then return w[3] end local q = w.kanal and C.kanal(w[1]); return q and kanalwort(q) or w[2] end
    local function breit(w) local k = klein[w[1]]; local neu = not k and not w.kanal and C.neues[w[1]]; leiste.mass:SetText(name(w, k) .. (neu and " " .. (neu > 9 and "9+" or neu) or "")); return math.max(k and 20 or 28, math.ceil((leiste.mass:GetStringWidth() or 20) + (k and 10 or rand))) end
    local function summe() local s = -3; for _, w in ipairs(zeige) do s = s + breit(w) + 3 end return s end
    if #leute > 0 then   -- Mitspieler hinter Gruppe einreihen; passt es auch mit engen Raendern nicht, ein Knopf zum Aufklappen
        local ohne, wo = zeige, 1; for n, w in ipairs(zeige) do if w[1] == "SAY" or w[1] == "PARTY" or w[1] == "INSTANCE_CHAT" then wo = n + 1 end end
        local function mit(l) zeige = {}; for n, w in ipairs(ohne) do if n == wo then for _, q in ipairs(l) do zeige[#zeige + 1] = q end end zeige[#zeige + 1] = w end if wo > #ohne then for _, q in ipairs(l) do zeige[#zeige + 1] = q end end end
        mit(leute); local function kanaele(k) for _, w in ipairs(zeige) do if w.kanal then klein[w[1]] = k end end end
        for _, s in ipairs({ { 8, 0 }, { 8, 1 }, { 5, 1 }, { 5, 1, true }, { 4, 2, true } }) do if summe() > platz then stufe(s[1], s[2]); kanaele(s[3]) end end   -- je mehr Namen, desto enger und kleiner; Hoehe und Breite der Reihe bleiben
        if summe() > platz then mit({ AUFKLAPP }); kanaele(nil); stufe(16, 0) end
    elseif C.klappe then C.klappe:Hide() end
    -- Ganze Woerter, solange es irgend geht: erst engere Raender, dann einzeln kuerzen, hinten zuerst; Sagen, Gruppe und Gilde zuletzt. Haengt nicht davon ab, ob gerade getippt wird
    if summe() > platz and rand > 8 then rand = 8 end
    for _, v in ipairs({ false, true }) do for n = #zeige, 1, -1 do local k = zeige[n][1]; if summe() > platz and (v or k ~= "SAY" and k ~= "PARTY" and k ~= "GUILD" and k ~= "RAID") then klein[k] = true end end end
    while #zeige > 1 and summe() > platz do table.remove(zeige) end   -- sehr schmal: die Kanaele hinten fallen weg, getippt gehen sie weiter
    for _, w in ipairs(zeige) do
        do
            i = i + 1; local b = leiste.k[i]
            if not b then b = CreateFrame("Button", nil, leiste); b:SetHeight(20); b.f = b:CreateTexture(nil, "BACKGROUND"); b.f:SetAllPoints(); b.u = b:CreateTexture(nil, "BORDER"); b.u:SetHeight(2); b.u:SetPoint("BOTTOMLEFT", 3, 0); b.u:SetPoint("BOTTOMRIGHT", -3, 0); b.t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.t:SetPoint("CENTER", 0, 1)
                b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:SetScript("OnClick", function(s, taste) if taste == "RightButton" then wahl() elseif s.w == AUFKLAPP then C.klappen() else C.schreibe(s.w) end end)
                b:SetScript("OnEnter", function(s) s.f:SetAlpha(1); GameTooltip:SetOwner(s, "ANCHOR_TOP"); local q = s.w.kanal and C.kanal(s.w[1]); GameTooltip:AddLine(q and ("Kanal %d: %s"):format(q.nr, q.name:gsub("^%d+%.%s*", "")) or s.w.an and "Flüstern an " .. s.w.an .. (s.w.weg and ", gerade offline" or "") or s.w == AUFKLAPP and "Wem aus der Gruppe?" or s.w[1] == "ANTWORT" and "Antworten: " .. (antwortZiel() or "") or s.w[2] .. " schreiben", 1, 0.82, 0); if q then GameTooltip:AddLine("Oder /" .. q.nr .. " tippen, wie gewohnt.", 0.8, 0.8, 0.8) end; GameTooltip:AddLine("Rechtsklick: Knöpfe wählen", 0.8, 0.8, 0.8); GameTooltip:Show() end); b:SetScript("OnLeave", function(s) s.f:SetAlpha(s.w[1] == s.jetzt and 1 or 0.75); GameTooltip:Hide() end); leiste.k[i] = b end
            b.w, b.jetzt = w, jetzt; if sa and b.gr ~= gr then b.gr = gr; b.t:SetFont(sa, gr, su) end local c = wortFarbe(w); local neu = not w.kanal and C.neues[w[1]]; b.t:SetText(name(w, klein[w[1]]) .. (neu and not klein[w[1]] and " |cffff8c66" .. (neu > 9 and "9+" or neu) .. "|r" or "")); b.t:SetTextColor(c.r, c.g, c.b)
            local br = breit(w); b:SetWidth(br); b:ClearAllPoints(); b:SetPoint("LEFT", leiste, "LEFT", x, 0); x = x + br + 3
            local h = w[1] == jetzt; b.f:SetColorTexture(S.grund[1] + (h and 0.16 or 0.03), S.grund[2] + (h and 0.13 or 0.03), S.grund[3] + (h and 0.08 or 0.03), math.min(0.95, S.grund[4] + 0.15)); b.f:SetAlpha(h and 1 or 0.75); b.u:SetShown(h); b.u:SetColorTexture(c.r, c.g, c.b, 1); b:Show()
        end
    end
    for j = i + 1, #leiste.k do leiste.k[j]:Hide() end
    leiste:SetWidth(math.max(1, x)); leiste:ClearAllPoints(); leiste.auf = auf
    leiste:SetPoint("LEFT", e, "LEFT", 5, C.anker[e] and -C.HUB or 0); leiste:SetFrameStrata(offen(e) and "DIALOG" or "LOW"); if offen(e) then leiste:SetFrameLevel((e:GetFrameLevel() or 1) + 5) end leiste:Show(); leiste.breite = x
end
local voll
function C.voll(e)   -- nur lesen: Das Spiel schneidet nach 255 Zeichen still ab (Umlaute zaehlen doppelt), das soll man sehen
    local t = C.an() and offen(e) and rein(e:GetText()); local ist = type(t) == "string" and #t >= 254
    if ist and not voll then voll = CreateFrame("Frame", "MichikusaChatVoll", UIParent); voll:SetSize(300, 18); voll:SetFrameStrata("DIALOG"); voll:EnableMouse(false); local f = voll:CreateTexture(nil, "BACKGROUND"); f:SetAllPoints(); f:SetColorTexture(0.28, 0.07, 0.04, 0.95); voll.t = voll:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); voll.t:SetPoint("CENTER"); voll.t:SetText("Die Zeile ist voll. Mehr wird nicht gesendet."); C.vollRahmen = voll end
    if voll then if ist then voll:ClearAllPoints(); voll:SetPoint("BOTTOMRIGHT", e, "TOPRIGHT", -6, 0) end voll:SetShown(ist == true) end
end
local function anrede() C.leiste() end   -- Beschriftung und Raender der Zeile bleiben, wie das Spiel sie setzt

-- Verlauf durchsuchen und kopieren -----------------------------------------------------------------------------------------------------------------------------------
local v
function C.sauber(t) return (t:gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|n", "\n")) end
function C.verlauf(wort)   -- Text aller gemerkten Zeilen, in denen das Wort vorkommt
    local f = SELECTED_CHAT_FRAME or ChatFrame1; local r, w = {}, (wort or ""):lower(); for i = 1, tonumber(rein(f:GetNumMessages())) or 0 do local t = rein((f:GetMessageInfo(i))); if type(t) == "string" then t = C.sauber(t); if w == "" or t:lower():find(w, 1, true) then r[#r + 1] = t end end end return table.concat(r, "\n"), #r
end
function C.zeigeVerlauf(text, titel)
    if not v then
        v = CreateFrame("Frame", "MichikusaChatVerlauf", UIParent, "BackdropTemplate"); K.rand(v); v:SetSize(560, 400); v:SetPoint("CENTER"); v:SetFrameStrata("DIALOG"); v:EnableMouse(true); v:SetMovable(true); v:RegisterForDrag("LeftButton"); v:SetScript("OnDragStart", v.StartMoving); v:SetScript("OnDragStop", v.StopMovingOrSizing); if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "MichikusaChatVerlauf" end
        CreateFrame("Button", nil, v, "UIPanelCloseButton"):SetPoint("TOPRIGHT", -4, -4); v.t = K.schrift(v, "GameFontNormalLarge", K.GOLD); v.t:SetPoint("TOPLEFT", 22, -20)
        v.s = CreateFrame("EditBox", nil, v, "InputBoxTemplate"); v.s:SetAutoFocus(false); v.s:SetSize(200, 22); v.s:SetPoint("TOPRIGHT", -44, -18); v.s:SetFontObject("GameFontHighlight"); v.s:SetScript("OnTextChanged", function(s, mensch) if mensch then C.zeigeVerlauf() end end); v.s:SetScript("OnEscapePressed", function() v:Hide() end)
        local r = CreateFrame("ScrollFrame", nil, v, "UIPanelScrollFrameTemplate"); r:SetPoint("TOPLEFT", 22, -52); r:SetPoint("BOTTOMRIGHT", -40, 40); v.e = CreateFrame("EditBox", nil, r); v.e:SetMultiLine(true); v.e:SetAutoFocus(false); v.e:SetWidth(490); v.e:SetFontObject("ChatFontNormal"); v.e:SetScript("OnEscapePressed", function() v:Hide() end); r:SetScrollChild(v.e)
        v.h = K.schrift(v, "GameFontDisableSmall"); v.h:SetPoint("BOTTOMLEFT", 24, 18)
    end
    local n; if not text then text, n = C.verlauf(v.s:GetText() or "") end v.s:SetShown(n ~= nil); v.t:SetText(titel or "Verlauf durchsuchen"); v.h:SetText(n and (n == 1 and "1 Zeile" or n .. " Zeilen") .. ". Text markieren, dann Strg+C, am Mac Cmd+C." or "Strg+C, am Mac Cmd+C."); v.e:SetText(text); v:Show(); if not n then v.e:SetFocus(); v.e:HighlightText() end return n
end

-- Eigene Reiter, nur auf Klick -----------------------------------------------------------------------------------------------------------------------------------------
C.REITER = { { "Gilde und Gruppe", { "GUILD", "OFFICER", "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING", "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER" } }, { "Flüstern", { "WHISPER", "BN_WHISPER" } }, { "Beute und System", { "LOOT", "MONEY", "SKILL", "COMBAT_FACTION_CHANGE", "SYSTEM" } } }
function C.reiterAnlegen()   -- der Reiter "Allgemein" bleibt, wie er ist: dort steht weiter alles
    if InCombatLockdown() or not FCF_OpenNewWindow then return 0 end local d, n = C.db(), 0; d.reiter = d.reiter or {}
    for _, r in ipairs(C.REITER) do local da = false; for i = 1, NUM_CHAT_WINDOWS or 10 do if rein((GetChatWindowInfo(i))) == r[1] then da = true end end
        if not da then local f = FCF_OpenNewWindow(r[1], true); if f then for _, g in ipairs(r[2]) do if f.AddMessageGroup then f:AddMessageGroup(g) end end n = n + 1; d.reiter[r[1]] = true; C.nimm(f) end end end
    C.anwenden(); return n
end
function C.reiterWeg()
    local d, n = C.db(), 0; if InCombatLockdown() or not FCF_Close then return 0 end
    for i = NUM_CHAT_WINDOWS or 10, 2, -1 do local name = rein((GetChatWindowInfo(i))); if type(name) == "string" and d.reiter and d.reiter[name] then FCF_Close(_G["ChatFrame" .. i]); d.reiter[name] = nil; n = n + 1 end end return n
end

-- Ein, aus, umschalten --------------------------------------------------------------------------------------------------------------------------------------------------
-- Die Knoepfe des Spiels links am Chat (Freunde online mit der Zahl, Sprachkanaele, Menue) fasst dieser Teil nicht an: sie bleiben, wo und wie sie sind.
function C.nimm(f)   -- ein Chatfenster kennenlernen
    if type(f) ~= "table" or C.fenster[f] or not f.AddOnDisplayRefreshedCallback then return end
    C.fenster[f] = {}; f:AddOnDisplayRefreshedCallback(function(x) C.zeichne(x or f) end)
    f:HookScript("OnMouseWheel", function(s, d) if C.an() and IsShiftKeyDown() then if d < 0 then s:ScrollToBottom() else s:ScrollToTop() end end end)
    f:HookScript("OnShow", function() C.alleReiter() end); f:HookScript("OnHide", function() C.alleReiter() end)
    local e = f.editBox; if e and e.UpdateHeader then hooksecurefunc(e, "UpdateHeader", anrede); e:HookScript("OnTextChanged", C.voll); e:HookScript("OnHide", C.voll); e:HookScript("OnEditFocusGained", function() C.leiste() end); e:HookScript("OnEditFocusLost", function() C.leiste() end); e:HookScript("OnShow", function() C.leiste() end); e:HookScript("OnHide", function() C.leiste() end) end
end
function C.alleReiter() for f in pairs(C.fenster) do local t = _G[f:GetName() .. "Tab"]; if t then C.reiterFarbe(t, f) end end end
local function neuZeichnen(f) if f.MarkDisplayDirty then f:MarkDisplayDirty() end end
local laeuft, drauf
local function waechter()   -- Zaehler gelesen beim Darueberfahren; Toenungen blenden mit ihrer Zeile aus
    if not C.an() then return end local f = SELECTED_CHAT_FRAME or ChatFrame1; local o = C.fenster[f]; local g = o and o.grund; local da = g ~= nil and MouseIsOver ~= nil and MouseIsOver(g, 40, -34, -40, 10) == true
    if da ~= drauf then drauf = da; if da and next(C.neues) then C.neues = {}; C.leiste() end end
    for x in pairs(C.fenster) do if x:IsShown() and not (IsCombatLog and IsCombatLog(x)) then C.ganzeZeilen(x) end end
    if o and o.toene then for _, l in ipairs({ o.toene, o.striche }) do for _, b in ipairs(l) do if b:IsShown() and b.zeile then b:SetAlpha(b.zeile:IsShown() and b.zeile:GetAlpha() or 0) end end end end
end
function C.anwenden()
    if not C.an() then return C.zurueck() end C.haken(); for i = 1, NUM_CHAT_WINDOWS or 10 do C.nimm(_G["ChatFrame" .. i]) end local S = STIL[C.stil()]
    for f in pairs(C.fenster) do
        for _, n in ipairs(FLAECHEN) do leer(_G[f:GetName() .. n]) end
        if not (IsCombatLog and IsCombatLog(f)) then grund(f, S); eingabe(f, S) end schriftart(f, S); reiter(f, S); neuZeichnen(f)
    end
    if not laeuft and C_Timer.NewTicker then laeuft = C_Timer.NewTicker(0.2, waechter) end drauf = nil; waechter(); C.leiste(); C.war = true
end
function C.zurueck()   -- Punkt fuer Punkt wie vorher
    if leiste then leiste:Hide() end C.feldWeg() if C.wahlfenster then C.wahlfenster:Hide() end if not C.war then return end C.war = nil
    if laeuft then laeuft:Cancel(); laeuft = nil end
    for o, b in pairs(C.alt) do if b then o:SetTexture(b) end end C.alt = {}
    for f, o in pairs(C.fenster) do
        C.ganzeZeilen(f, true); if o.grund then o.grund:Hide() end if o.toene then for _, l in ipairs({ o.toene, o.striche }) do for _, b in ipairs(l) do b:Hide() end end end
        if o.schrift then o.setzt = true; f:SetFont(o.schrift[1], o.schrift[2], o.schrift[3]); o.setzt = nil; o.schrift = nil end
        local e = f.editBox; if e and e.michi then e.michi:Hide(); if e.UpdateHeader and e:IsShown() then e:UpdateHeader() end end
        local t = _G[f:GetName() .. "Tab"]; if t and t.michi then t.michi.fuell:Hide(); t.michi.strich:Hide(); t.michi.punkt:Hide(); local s = t.GetFontString and t:GetFontString() or t.Text; if s and t.michiSchrift and t.michiSchrift[1] then s:SetFont(t.michiSchrift[1], t.michiSchrift[2], t.michiSchrift[3] or "") end t.michiSchrift = nil; if FCFTab_UpdateColors then FCFTab_UpdateColors(t, f:IsShown()) end end
        neuZeichnen(f)
    end
end
function C.schalte(an) C.db().an = an and true or false; C.anwenden() end
function C.waehle(stil) C.db().stil = stil; if C.an() then local war = C.fenster; for f, o in pairs(war) do if o.schrift then f:SetFont(o.schrift[1], o.schrift[2], o.schrift[3]) end end end C.anwenden() end

local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE", "CHANNEL_UI_UPDATE", "CHAT_MSG_CHANNEL_NOTICE", "ZONE_CHANGED_NEW_AREA", "UPDATE_CHAT_COLOR", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_GUILD", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "UNIT_CONNECTION", "UNIT_NAME_UPDATE" }) do pcall(e.RegisterEvent, e, n) end
local ZAEHLT = { CHAT_MSG_PARTY = "PARTY", CHAT_MSG_PARTY_LEADER = "PARTY", CHAT_MSG_RAID = "RAID", CHAT_MSG_RAID_LEADER = "RAID", CHAT_MSG_INSTANCE_CHAT = "INSTANCE_CHAT", CHAT_MSG_GUILD = "GUILD", CHAT_MSG_WHISPER = "ANTWORT" }
e:SetScript("OnEvent", function(_, ev, _, von)
    if ev == "PLAYER_LOGIN" then
        C_Timer.After(2, C.anwenden)
    elseif ZAEHLT[ev] then
        if C.an() and not drauf then local n = type(rein(von)) == "string" and P.netz and P.netz.name(rein(von)) or nil; if n ~= P.ich() then local k = ZAEHLT[ev]; if k == "ANTWORT" and n and istDabei(n) then k = "WER:" .. n end C.neues[k] = (C.neues[k] or 0) + 1; C.leiste() end end
    elseif ev == "CHAT_MSG_WHISPER_INFORM" then local n = type(rein(von)) == "string" and P.netz and P.netz.name(rein(von)); if n and C.neues["WER:" .. n] then C.neues["WER:" .. n] = nil; C.leiste() end   -- geantwortet
    elseif C.war or ev == "PLAYER_ENTERING_WORLD" then C_Timer.After(0.5, C.leiste) end
end)
function C.haken()   -- einmal, beim ersten Einschalten
    if C.gehakt then return end C.gehakt = true
        if FCFTab_UpdateColors then hooksecurefunc("FCFTab_UpdateColors", function(t) if C.an() then C.reiterFarbe(t) end end) end
        if FCF_SetChatWindowFontSize then hooksecurefunc("FCF_SetChatWindowFontSize", function(_, f, g) f = f or FCF_GetCurrentChatFrame and FCF_GetCurrentChatFrame(); local o = f and C.fenster[f]; if o and o.schrift and tonumber(g) then o.schrift[2] = g end end) end   -- vom Spieler geaendert: gilt auch fuer den Rueckweg
        if FCF_OpenTemporaryWindow then hooksecurefunc("FCF_OpenTemporaryWindow", function() C_Timer.After(0, function() for _, n in ipairs(CHAT_FRAMES or {}) do C.nimm(_G[n]) end C.anwenden() end) end) end
end
if EventRegistry and EventRegistry.RegisterCallback then pcall(EventRegistry.RegisterCallback, EventRegistry, "SetItemRef", function(_, link) local nr = type(link) == "string" and link:match("^addon:Michikusa:netz:(%d+)"); if nr and C.netze[tonumber(nr)] then C.zeigeVerlauf(C.netze[tonumber(nr)], "Internetadresse kopieren") end end, C) end

-- Menue ---------------------------------------------------------------------------------------------------------------------------------------------------------------------
local function zeile(z) K.zeile("chat", z) end
local an = function() return C.an() end
zeile({ art = "schalter", g = "Aussehen", t = "Schöner Chat", s = "Platz, Reiter, Kanäle und Farben bleiben, wie du sie hast.", get = C.an, set = C.schalte, mehr = "design chatfenster" })
zeile({ art = "wahl", g = "Aussehen", t = "Design", s = "Drei Vorlagen, sofort zu sehen.", nur = an, opt = C.STILE, get = C.stil, set = C.waehle })
zeile({ art = "wahl", g = "Aussehen", t = "Schriftgröße", s = "Nur solange der schöne Chat an ist.", nur = an, opt = { { 0, "Wie bisher" }, { 12, "12" }, { 14, "14" }, { 16, "16" }, { 18, "18" } }, get = function() return C.db().groesse or 0 end, set = function(w) C.db().groesse = w ~= 0 and w or nil; C.anwenden() end })
local function haken(g, k, t, s) zeile({ art = "schalter", g = g, t = t, s = s, nur = an, get = function() return C.wert(k) end, set = function(w) if w == WERK[k] then C.db()[k] = nil else C.db()[k] = w end C.anwenden() end, werk = function() C.db()[k] = nil end }) end
haken("Übersicht", "kurz", "Kurze Kanalnamen", "Zum Beispiel [G] für Gilde, [Gr] für Gruppe, [H] für Handel.")
haken("Übersicht", "klasse", "Namen in Klassenfarbe", "Du siehst gleich, wer Heiler oder Krieger ist.")
haken("Übersicht", "zeit", "Uhrzeit davor", "Klein in Grau.")
haken("Übersicht", "gleich", "Wiederholungen zusammenfassen", "Aus fünf gleichen Zeilen hintereinander wird eine.")
haken("Übersicht", "fluestern", "Flüstern hervorheben", "Zarter Farbton hinter der Zeile.")
haken("Übersicht", "trennen", "Feine Linien", "Trennt Gilde, Gruppe, Flüstern und Kanäle.")
haken("Übersicht", "netz", "Internetadressen anklickbar", "Ein Klick öffnet ein Feld zum Kopieren.")
haken("Schreiben", "fluesterer", "Mitspieler zum Flüstern", "In der Gruppe steht jeder mit Namen in der Knopfreihe. Im Schlachtzug nicht.")
haken("Schreiben", "knoepfe", "Knöpfe zum Schreiben", "Gruppe, Gilde und mehr mit einem Klick. Rechtsklick auf einen Knopf wählt aus.")
zeile({ art = "schalter", g = "Schreiben", t = "Letzten Kanal merken", s = "Die Eingabe geht beim nächsten Mal im selben Kanal auf.", nur = an, get = function() return C.db().merken == true end, set = function(w) C.db().merken = w or nil end })
zeile({ art = "knopf", g = "Verlauf und Reiter", t = "Verlauf durchsuchen und kopieren", s = "Umschalt und Mausrad springt im Chat ans Ende.", knopf = "Öffnen", klick = function() C.zeigeVerlauf() end, mehr = "suche kopieren" })
zeile({ art = "knopf", g = "Verlauf und Reiter", t = "Reiter vorschlagen", s = "Gilde und Gruppe, Flüstern, Beute und System. Allgemein bleibt, wie es ist.", knopf = function() return next(C.db().reiter or {}) and "Entfernen" or "Anlegen" end, klick = function() if next(C.db().reiter or {}) then C.reiterWeg() else K.frage("Drei neue Chat-Reiter anlegen? In „Allgemein“ steht weiter alles wie bisher.", C.reiterAnlegen, "Anlegen") end end, grund = function() return InCombatLockdown() and "Das geht erst nach dem Kampf." or nil end })

end)(...)
;(function(...)   -- Kern/Wege.lua
-- Michikusa: kurze Wege. Knoepfe im Kopf des Handbuchs (Kalender, Gilde, Menue), Befehle, Karte nach vorn, einmalige Wuensche fuer die Taschen.
local K = MichikusaKern
-- /kalender gehoert in Forever dem Spielkalender, darum /planer und /termine
local function bereich(b) K.menue(true); K.waehle(b) end
SLASH_MICHIKALENDER1, SLASH_MICHIKALENDER2 = "/planer", "/termine"
SlashCmdList.MICHIKALENDER = function() bereich("planer") end
function K.kopf(frame, UI)   -- links neben der Lupe; die vorhandenen Reiter und Knoepfe bleiben, wo sie sind
    if K.kopfknoepfe then return end K.kopfknoepfe = {}; local x = -198
    K.heute.kopf(frame)   -- Heute, Kalender, Gilde, Zusammen questen: gross im Kopfbild
    for i, w in ipairs({ { "Menü", 62, function() K.menue(true) end, "Alle Einstellungen" } }) do
        local b = CreateFrame("Button", "MichikusaKopf" .. i, frame, "UIPanelButtonTemplate"); b:SetSize(w[2], 26); b:SetPoint("TOPRIGHT", frame, "TOPRIGHT", x, -12); b:SetFrameLevel((frame:GetFrameLevel() or 1) + 25); b:SetText(w[1]); x = x - w[2] - 6
        b:SetScript("OnClick", w[3]); b:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(w[4]); GameTooltip:Show() end); b:SetScript("OnLeave", function() GameTooltip:Hide() end); K.kopfknoepfe[i] = b
    end
end
-- "Karte" im Handbuch: Die Weltkarte ist offen (das Spiel hat sie selbst geoeffnet), das Handbuch geht solange beiseite und kommt danach wieder.
local beiseite
function K.karteVorn(FLT, pad)
    if pad and FLT.Msg and FLT.L then FLT.Msg(FLT.L["Open the world map (M) - the place is marked there."]) end   -- die Zeile im Chat bleibt wie bisher
    local f = _G.OneForAllFrame; if not (f and f:IsShown()) or InCombatLockdown() then return end
    beiseite = f; f:Hide()
    if not K.karteGehakt and FLT.OnMapHidden then K.karteGehakt = true; FLT.OnMapHidden(function() local h = beiseite; beiseite = nil; if h and not h:IsShown() and not InCombatLockdown() then h:Show() end end) end
    C_Timer.After(1, function() if beiseite and not (WorldMapFrame and WorldMapFrame:IsShown()) then local h = beiseite; beiseite = nil; if not InCombatLockdown() then h:Show() end end end)   -- ging die Karte doch nicht auf: Handbuch zurueck
end
local e = CreateFrame("Frame"); e:RegisterEvent("PLAYER_LOGIN")
e:SetScript("OnEvent", function()
    if K.OEFFENTLICH then return end   -- nur bei uns
    C_Timer.After(4, function()
        local L = LibStub and LibStub("LibDBIcon-1.0", true); if L and L.ShowOnEnter and L.GetMinimapButton and K.sicher(L.GetMinimapButton, L, "OneForAll") then K.sicher(L.ShowOnEnter, L, "OneForAll", false) end   -- der Fuchs ist immer zu sehen, nicht erst beim Darueberfahren
        local b = SlashCmdList and SlashCmdList.Baganator   -- einmal: jeder leere Taschenplatz bekommt sein eigenes Feld. Danach gilt, was ihr in Baganator einstellt
        if b and not (MichikusaDB and MichikusaDB.taschenfelder) and not InCombatLockdown() then MichikusaDB.taschenfelder = true; K.sicher(b, "config category_group_empty_slots false") end
    end)
end)

end)(...)
;(function(...)   -- Kern/Weltzeichen.lua
-- Michikusa: Weltaktualisierung als kleines Zeichen unter dem eigenen Bild (Wunsch vom 29.12.2026) statt des breiten Kastens mitten im Bild.
-- Das Spiel sagt ueber GetEvictionTimeRemaining, wie lange es noch dauert. Sein Kasten (ShardTransferImminentFrame) und der rote Knopf daneben sind nur
-- weg, solange unser Zeichen wirklich zu sehen ist. Der Klick fragt nach und ruft dieselbe Funktion wie "Jetzt aktualisieren" im Fenster des Spiels.
local K = MichikusaKern
local P = K.planer
local Z = {}
K.weltzeichen = Z
local f, voll, weg, seit = nil, 600, {}, 0   -- weg: Rahmen des Spiels, die wir gerade ausgeblendet haben
local function kaesten() return { _G.ShardTransferImminentFrame, _G.ShardTransferImminentMinimizeButton } end
function Z.an() local a = MichikusaDB and MichikusaDB.weltzeichen; if a == nil then return not K.OEFFENTLICH end return a end
function Z.rest() local r = P.rein(K.sicher(GetEvictionTimeRemaining)); return type(r) == "number" and r or nil end
local function zeit(r) if r <= 0 then return "jetzt" elseif r < 60 then return math.ceil(r) .. " s" end return math.ceil(r / 60) .. " min" end
local function kasten(o) local ok, l, b, w, h = pcall(o.GetRect, o); if not ok or not (P.rein(l) and P.rein(b) and P.rein(w) and P.rein(h)) then return end local s = o:GetEffectiveScale() or 1; return l * s, b * s, (l + w) * s, (b + h) * s end
local function trifft(a, o)
    if type(o) ~= "table" or not o.IsVisible or not o:IsVisible() or (o:GetAlpha() or 1) == 0 then return false end
    local l, u, r, t = kasten(o); if not l or r <= l then return false end return a[1] < r and a[3] > l and a[2] < t and a[4] > u
end
local PLATZ = { { "TOPLEFT", "BOTTOMLEFT", -4, -13 }, { "TOPLEFT", "BOTTOMLEFT", -4, -32 }, { "BOTTOMLEFT", "TOPLEFT", -4, 8 }, { "TOPLEFT", "TOPRIGHT", 150, 2 } }   -- gegen das eigene Bild; der erste freie gilt
local function setze()
    local c = PlayerFrame and PlayerFrame.PlayerFrameContainer; local bild = c and c.PlayerPortrait or PlayerFrame; if not bild then return false end
    local andere = { _G.PetFrame, _G.TargetFrame, _G.QuestFenster, _G.CompactPartyFrame, _G.TotemFrame, _G.MichikusaKamera, _G.OneForAllFrame }
    for i = 1, 4 do andere[#andere + 1] = PartyFrame and PartyFrame["MemberFrame" .. i] end
    for _, p in ipairs(PLATZ) do
        f:ClearAllPoints(); f:SetPoint(p[1], bild, p[2], p[3], p[4]); local a = { kasten(f) }
        if a[1] then local frei = a[1] >= 0 and a[2] >= 0; for _, o in pairs(andere) do if trifft(a, o) then frei = false end end if frei then return true end end
    end
    return false   -- nirgends Platz: dann bleibt der Kasten des Spiels
end
local function zeige(s)
    local r = Z.rest() or 0; GameTooltip:SetOwner(s, "ANCHOR_BOTTOMRIGHT"); GameTooltip:SetText("Weltaktualisierung" .. (r > 0 and " in " .. zeit(r) or ""), 1, 0.82, 0)
    GameTooltip:AddLine(r > 0 and "Die Welt um dich herum wird dann neu geladen. Sei bis dahin außerhalb des Kampfes und an einem sicheren Ort." or "Es kann jeden Moment so weit sein. Spieler und Gegner um dich herum können sich ändern.", 0.9, 0.9, 0.9, true)
    GameTooltip:AddLine(InCombatLockdown() and "Im Kampf geht es nicht von Hand." or "Klick: gleich aktualisieren, mit Nachfrage.", 0.5, 0.8, 1, true); GameTooltip:Show()
end
local function klick()
    if InCombatLockdown() then K.sag("Im Kampf lässt sich die Welt nicht aktualisieren.") return end
    K.frage("Die Welt jetzt aktualisieren? Spieler und Gegner um dich herum können sich ändern.", function()
        if InCombatLockdown() then K.sag("Im Kampf lässt sich die Welt nicht aktualisieren.") elseif C_PlayerInteractionManager and C_PlayerInteractionManager.ShardTransferConfirm then K.sicher(C_PlayerInteractionManager.ShardTransferConfirm) end
    end, "Aktualisieren")
end
local function farbe(t, r, g, b, a) t:SetTexture("Interface\\Buttons\\WHITE8X8"); t:SetVertexColor(r, g, b, a or 1) end
local function baue()
    f = CreateFrame("Button", "MichikusaWeltzeichen", UIParent); f:SetSize(66, 14); f:SetFrameStrata("LOW"); f:SetFrameLevel(60); f:Hide()
    local rand = f:CreateTexture(nil, "BACKGROUND"); farbe(rand, 0.86, 0.78, 0.58); rand:SetSize(25, 12); rand:SetPoint("LEFT", 0, 0)
    local nase = f:CreateTexture(nil, "BACKGROUND"); farbe(nase, 0.86, 0.78, 0.58); nase:SetSize(2, 6); nase:SetPoint("LEFT", 25, 0)
    local innen = f:CreateTexture(nil, "BORDER"); farbe(innen, 0.07, 0.06, 0.08); innen:SetSize(23, 10); innen:SetPoint("LEFT", 1, 0)
    f.stand = f:CreateTexture(nil, "ARTWORK"); farbe(f.stand, 0.45, 0.75, 0.4); f.stand:SetSize(21, 8); f.stand:SetPoint("LEFT", 2, 0)
    f.t = f:CreateFontString(nil, "OVERLAY"); f.t:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE"); f.t:SetPoint("LEFT", 30, 0); f.t:SetTextColor(0.96, 0.92, 0.84)
    f:RegisterForClicks("LeftButtonUp"); f:SetScript("OnClick", klick); f:SetScript("OnEnter", zeige); f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    for _, o in ipairs(kaesten()) do o:HookScript("OnShow", function(s) if f:IsShown() then weg[s] = true; s:Hide() end end) end
end
function Z.schluss(echt)   -- unser Zeichen weg; laeuft die Zeit noch, kommt der Kasten des Spiels zurueck
    if f then f:Hide() end
    local r = Z.rest(); local k = _G.ShardTransferImminentFrame; if not echt and k and weg[k] and r and r > 0 then for o in pairs(weg) do o:Show() end end
    weg = {}
end
function Z.takt()
    local r = Z.rest(); if not f or not f.laeuft then return end
    if not Z.an() or not r or r <= 0 and GetTime() - seit > 900 then f.laeuft = Z.an() and f.laeuft and r ~= nil and r > 0 or nil; Z.schluss() return end
    if r > voll then voll = r end
    if not setze() then Z.schluss() return end
    f:Show(); for _, o in ipairs(kaesten()) do if o:IsShown() then weg[o] = true; o:Hide() end end
    local a = math.max(0, math.min(1, r / voll)); f.stand:SetWidth(math.max(1, 21 * a)); f.t:SetText(zeit(r))
    if r < 60 then f.stand:SetVertexColor(0.95, 0.42, 0.22); f.t:SetTextColor(1, 0.72, 0.35); f:SetAlpha(math.floor(GetTime()) % 2 == 0 and 1 or 0.75)
    elseif r < 180 then f.stand:SetVertexColor(0.93, 0.72, 0.28); f.t:SetTextColor(0.96, 0.92, 0.84); f:SetAlpha(1) else f.stand:SetVertexColor(0.45, 0.75, 0.4); f.t:SetTextColor(0.96, 0.92, 0.84); f:SetAlpha(1) end
    if GameTooltip.IsOwned and GameTooltip:IsOwned(f) then zeige(f) end
end
function Z.start()
    local r = Z.rest(); if not r or r <= 0 or not Z.an() then return end
    if not f then baue() end if not f.laeuft then voll = math.max(600, r) end f.laeuft, seit = true, GetTime(); Z.takt()
end
function Z.setze(v) MichikusaDB.weltzeichen = v and true or false; if v then Z.start() else if f then f.laeuft = nil end Z.schluss() end end
local e = CreateFrame("Frame")
for _, x in ipairs({ "SHARD_TRANSFER_IMMINENT", "SHARD_TRANSFER_CANCELLED", "SHARD_TRANSFER", "PLAYER_ENTERING_WORLD" }) do pcall(e.RegisterEvent, e, x) end
e:SetScript("OnEvent", function(_, ev)
    if ev == "SHARD_TRANSFER" or ev == "SHARD_TRANSFER_CANCELLED" then if f then f.laeuft = nil end Z.schluss(true) else C_Timer.After(0, Z.start) end
end)
C_Timer.NewTicker(1, function() if f and f.laeuft then K.sicher(Z.takt) end end)

end)(...)
