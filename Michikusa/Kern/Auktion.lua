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
function A.hatPreise() return next(preise()) ~= nil end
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
-- Preiszeile im Infofenster (31.12.2026): fuer alle gleich, auch ohne die Hilfe im Auktionshaus. Gemerkt wird nur, was dein Auktionshaus ohnehin anzeigt.
-- Zeigt Auctionator schon einen Preis, schweigen wir; kennt es keinen, springt unserer ein. Gibt es gar keinen, steht da, wie einer entsteht.
function A.zeileAn() return Z.db().ohnePreiszeile ~= true end
local function auctionator(id)   -- laeuft es, und kennt es einen Preis?
    if K.sicher(C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded, "Auctionator") ~= true then return false end
    local a = _G.Auctionator; a = type(a) == "table" and a.API and a.API.v1; return true, a and a.GetAuctionPriceByItemID and tonumber(rein(K.sicher(a.GetAuctionPriceByItemID, "Michikusa", id))) or nil
end
function A.verkaeuflich(id, zeilen)   -- seelengebunden und Questdinge kommen nie ins Auktionshaus
    local bindung = rein((select(14, (C_Item.GetItemInfo or GetItemInfo)(id)))); if bindung == 1 or bindung == 4 then return false end
    for i, z in ipairs(type(zeilen) == "table" and zeilen or {}) do if i > 8 then break end local t = rein(z.leftText); if type(t) == "string" and (t == ITEM_SOULBOUND or t == ITEM_BIND_QUEST) then return false end end
    return true
end
function A.preisText(id, zeilen)   -- rechte Seite der Zeile, zweiter Wert: ist es ein Preis?
    local laeuft, fremd = auctionator(id); if fremd then return end
    local p, alt = (K.preise and K.preise.selbst or A.preis)(id); if p then return A.geld(p) .. (alt == 1 and ", gestern" or alt > 1 and ", vor " .. alt .. " Tagen" or ""), true end
    if not A.verkaeuflich(id, zeilen) then return end
    return "noch kein Preis, lies sie dort einmal ein", false, laeuft
end
function A.frische()   -- ein Preis ist gekommen, waehrend das Infofenster noch offen ist: nur diese eine Zeile neu schreiben
    local o = A.offen; if not o or not GameTooltip:IsShown() then return end local r = _G["GameTooltipTextRight" .. tostring(rein(o.nr))]; if not r or rein(r:GetText()) ~= o.text then return end
    local t, echt = A.preisText(o.id, o.zeilen); if t and echt then A.offen = nil; r:SetText(t); r:SetTextColor(1, 1, 1); GameTooltip:Show() end
end
local tippDa
function A.anwenden()
    if (A.zeileAn() or Z.an("auktion")) and not tippDa and TooltipDataProcessor and Enum.TooltipDataType then
        tippDa = true; TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, d)
            if not (A.zeileAn() or Z.an("auktion")) or type(d) ~= "table" or not tip.AddDoubleLine then return end local id = tonumber(rein(d.id)); if not id then return end
            local t, echt = A.preisText(id, d.lines); if t then local h = echt and 1 or 0.62; tip:AddDoubleLine("Auktionshaus", t, 0.9, 0.72, 0.32, h, h, h); if not echt and tip == GameTooltip then A.offen = { id = id, zeilen = d.lines, nr = tip:NumLines(), text = t } end end
        end)
    end
    if f then f:SetShown(Z.an("auktion")) end
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED", "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, a)
    local ganz = Z.an("auktion"); if not (ganz or A.zeileAn()) or not C_AuctionHouse then return end
    if ev == "PLAYER_LOGIN" then A.anwenden(); A.raeumeAuf()
    elseif ev == "AUCTION_HOUSE_SHOW" then
        if not ganz then return end
        C_Timer.After(0.2, function() if AuctionHouseFrame and not f then K.sicher(baue) end if f then f:Show(); K.sicher(A.male) end end)
        if not A.takt then A.takt = C_Timer.NewTicker(1, function() if f and f:IsVisible() then K.sicher(A.male) end end) end
    elseif ev == "AUCTION_HOUSE_CLOSED" then if A.takt then A.takt:Cancel(); A.takt = nil end
    elseif ev == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then K.sicher(vonStoebern, K.sicher(C_AuctionHouse.GetBrowseResults))
    elseif ev == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then K.sicher(vonStoebern, a)
    elseif ev == "COMMODITY_SEARCH_RESULTS_UPDATED" then K.sicher(vonWare, rein(a))
    elseif ev == "ITEM_SEARCH_RESULTS_UPDATED" then K.sicher(vonStueck, a) end
end)
;(function(...)   -- Kern/Preistausch.lua
-- Michikusa: Auktionspreise in der Gilde (Wunsch vom 31.12.2026). Ab Werk AUS, weil dabei etwas gesendet wird. Fehlt dir ein Preis, fragt das Addon still die Gilde; wer ihn kennt, antwortet mit Preis und Tag.
-- Gefragt werden Gilde und eigene Gruppe. Gefragt wird nur, was du dir gerade ansiehst, geantwortet nur auf Fragen, hoechstens eine Nachricht je Sekunde. Fremde Preise stehen getrennt und heissen "von der Gilde".
local K = MichikusaKern
local A, P, Z = K.auktion, K.planer, K.zusatz
local rein = P.rein
local T = { KENN = "MICHIPREIS", TAGE = 14, HOECHST = 2000 }
K.preistausch = T
function T.an() return Z.db().preisTausch == true end
local function heute() return math.floor(GetServerTime() / 86400) end
local function lager() local d = Z.db(); d.gildenPreise = d.gildenPreise or {}; local s = P.seite(); d.gildenPreise[s] = d.gildenPreise[s] or {}; return d.gildenPreise[s] end
function T.preis(id) local x = lager()[id]; if x and heute() - x[1] <= T.TAGE then return x[2], heute() - x[1] end end
local offen, gefragt, letzte, schlange = {}, {}, -9, {}
local helfer = {}   -- wer seit dem Anmelden geantwortet hat
function T.antwortende() local n = 0; for _ in pairs(helfer) do n = n + 1 end return n end
function T.zustand()   -- ein Satz fuer Menue, Arsenal, Planer und Berufe
    if not T.an() then return "Der Austausch ist aus." end if IsInGuild() ~= true and not IsInGroup() then return "Austausch an, aber du bist in keiner Gilde oder Gruppe." end
    local n = T.antwortende(); return n == 0 and "Austausch an, noch niemand hat geantwortet." or n == 1 and "Austausch an, 1 Person antwortet." or "Austausch an, " .. n .. " Personen antworten."
end
function T.hatPreise() return next(lager()) ~= nil end
local function gruppe() return IsInRaid and IsInRaid() and "RAID" or IsInGroup and IsInGroup() and "PARTY" or nil end
local function sende(t, kanal) schlange[#schlange + 1] = { t, kanal } end
local function frageAlle(t) if IsInGuild() == true then sende(t, "GUILD") end if gruppe() then sende(t, "GRUPPE") end end
local function takt()
    if not schlange[1] or GetTime() - letzte < 1 then return end letzte = GetTime(); local x = table.remove(schlange, 1); local kanal = x[2] == "GRUPPE" and gruppe() or x[2] == "GUILD" and IsInGuild() == true and "GUILD" or nil; if not kanal or not T.an() then return end
    if C_ChatInfo and C_ChatInfo.SendAddonMessage then K.sicher(C_ChatInfo.SendAddonMessage, T.KENN, x[1], kanal) end
end
function T.frage(id)   -- je Gegenstand hoechstens einmal in zehn Minuten; gesammelt, bis zu zwoelf in einer Nachricht
    if not T.an() or IsInGuild() ~= true and not gruppe() or not id or InCombatLockdown() or gefragt[id] and GetTime() - gefragt[id] < 600 then return end gefragt[id] = GetTime(); offen[#offen + 1] = id; if #offen > 1 then return end
    C_Timer.After(2, function() local l = {}; for i = 1, math.min(12, #offen) do l[i] = table.remove(offen, 1) end frageAlle("F~" .. P.seite():sub(1, 1) .. "~" .. table.concat(l, ",")); for _, x in ipairs(offen) do gefragt[x] = nil end offen = {} end)
end
function T.holen(ids, hoechstens)   -- auf Klick bis zu 60 auf einmal, von selbst weniger, je zwoelf in einer Nachricht
    local l, n = {}, 0; if not T.an() then return 0 end for i = #ids, 1, -1 do local id = ids[i]; if not (gefragt[id] and GetTime() - gefragt[id] < 600) and n < (hoechstens or 60) then gefragt[id] = GetTime(); n = n + 1; l[#l + 1] = id; if #l == 12 then frageAlle("F~" .. P.seite():sub(1, 1) .. "~" .. table.concat(l, ",")); l = {} end end end
    if #l > 0 then frageAlle("F~" .. P.seite():sub(1, 1) .. "~" .. table.concat(l, ",")) end return n
end
local geantwortet = {}
function T.empfang(text, von, weg)
    if not T.an() or type(text) ~= "string" or #text > 255 or von == P.ich() then return end local art, s, rest = text:match("^(%u)~(%a)~([%d,:]+)$"); if not art or s ~= P.seite():sub(1, 1) then return end
    if art == "F" then
        local n = 0; for x in rest:gmatch("%d+") do local id = tonumber(x); n = n + 1; if n > 12 then break end local p, alt = (K.preise and K.preise.antwort or A.preis)(id)   -- nur eigene Beobachtungen, nie Weitergesagtes
            if p and alt <= T.TAGE and not (geantwortet[id] and GetTime() - geantwortet[id] < 60) then C_Timer.After(0.5 + math.random() * 2.5, function() if geantwortet[id] and GetTime() - geantwortet[id] < 60 then return end geantwortet[id] = GetTime(); sende(("A~%s~%d:%d:%d"):format(s, id, heute() - alt, p), weg == "GUILD" and "GUILD" or weg and "GRUPPE" or "GUILD") end) end end
    elseif art == "A" then
        local id, tag, p = rest:match("^(%d+):(%d+):(%d+)$"); id, tag, p = tonumber(id), tonumber(tag), tonumber(p); if not id or p < 1 or p > 1e9 or tag > heute() or heute() - tag > T.TAGE then return end
        geantwortet[id] = GetTime(); if von and not helfer[von] then helfer[von] = true; if K.preise then K.preise.geaendert() end end if not gefragt[id] then return end local l = lager(); local alt = l[id]; if not alt or tag > alt[1] or tag == alt[1] and p < alt[2] then l[id] = { tag, p }; if K.preise then K.preise.geaendert() end end   -- nur, wonach man selbst gefragt hat; der neueste Tag gilt, am selben Tag der niedrigste
        local n, aelt = 0, nil; for k, x in pairs(l) do n = n + 1; if not aelt or x[1] < l[aelt][1] then aelt = k end end if n > T.HOECHST then l[aelt] = nil end
    end
end
local text_ = A.preisText
function A.preisText(id, zeilen)   -- eigener Preis geht vor, dann der aus der Gilde
    local t, echt, laeuft = text_(id, zeilen); if echt or not t or not T.an() then if laeuft == nil then return t, echt end return t, echt, laeuft end local p, alt = T.preis(id); if p then return A.geld(p) .. (alt == 1 and ", gestern" or alt > 1 and ", vor " .. alt .. " Tagen" or "") .. ", von anderen", true end T.frage(id); return t, echt, laeuft
end
local gehoert
function T.setze(v) Z.db().preisTausch = v and true or nil; if v and not gehoert and C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then gehoert = true; K.sicher(C_ChatInfo.RegisterAddonMessagePrefix, T.KENN); T.e:RegisterEvent("CHAT_MSG_ADDON"); C_Timer.NewTicker(0.5, takt) end end
T.e = CreateFrame("Frame"); T.e:RegisterEvent("PLAYER_LOGIN"); T.e:SetScript("OnEvent", function(_, ev, kenn, text, weg, von) if ev == "PLAYER_LOGIN" then if T.an() then T.setze(true) end elseif rein(kenn) == T.KENN and (rein(weg) == "GUILD" or rein(weg) == "PARTY" or rein(weg) == "RAID") then K.sicher(T.empfang, rein(text), P.netz and P.netz.name(rein(von)), rein(weg)) end end)

end)(...)
;(function(...)   -- Kern/Preise.lua
-- Michikusa: EINE Stelle fuer Auktionspreise (Wunsch vom 31.12.2026: Preise muss jeder mit unserem Addon sehen, auch ohne Auctionator). Alles, was einen Preis zeigt, fragt hier oder SU.AHPriceSrc im
-- Handbuch, das hierher weitergibt. Reihenfolge: Auctionator oder TSM, wenn vorhanden (die Wahl unter "Auktionspreise von" gilt weiter), sonst was selbst eingelesen, selbst gesehen oder von anderen
-- geschickt wurde; davon zaehlt das Frischeste. "Alle Preise einlesen" ist der grosse Abruf des Spiels (hoechstens alle 15 Minuten), nur auf Klick. Gekauft und geboten wird hier nichts.
local K = MichikusaKern
local A, T, P, Z = K.auktion, K.preistausch, K.planer, K.zusatz
local rein = P.rein
local S = { MAX = 15000, TAGE = 30, LISTEN = 4 }
K.preise = S
local function heute() return math.floor(GetServerTime() / 86400) end
local function schluessel() local r = GetNormalizedRealmName and rein(GetNormalizedRealmName()) or GetRealmName and rein(GetRealmName()); return (type(r) == "string" and r ~= "" and r or "?") .. "-" .. P.seite() end
-- Liste: je Seite eine Zeichenkette "Abstand:Preis," in Basis 36, sortiert. Klein auf der Platte, aufgeschluesselt erst beim ersten Fragen
local Z36 = "0123456789abcdefghijklmnopqrstuvwxyz"
local function b36(n) if n == 0 then return "0" end local r = ""; while n > 0 do local x = n % 36; r = Z36:sub(x + 1, x + 1) .. r; n = (n - x) / 36 end return r end
function S.packe(t) local ids = {}; for id in pairs(t) do ids[#ids + 1] = id end table.sort(ids); local r, vor, n = {}, 0, math.min(#ids, S.MAX); for i = 1, n do local id = ids[i]; r[i] = b36(id - vor) .. ":" .. b36(math.min(math.floor(t[id]), 4e9)); vor = id end return table.concat(r, ","), n end
function S.lies(s) local t, id = {}, 0; for a, p in (s or ""):gmatch("(%w+):(%w+)") do id = id + tonumber(a, 36); t[id] = tonumber(p, 36) end return t end
local offen, offenVon
local function liste()
    local l = MichikusaDB and MichikusaDB.preisliste; local d = l and l[schluessel()]; if type(d) ~= "table" or type(d.s) ~= "string" then return end
    if offenVon ~= d then offen, offenVon = S.lies(d.s), d end return offen, d
end
function S.einlesen(t)   -- Ergebnis des grossen Abrufs: Nummer -> niedrigster Preis fuer ein Stueck
    if not next(t) then return end MichikusaDB.preisliste = MichikusaDB.preisliste or {}; local l, s, n = MichikusaDB.preisliste, S.packe(t); l[schluessel()] = { t = GetServerTime(), n = n, s = s }; offen, offenVon = nil, nil
    local a = {}; for k, d in pairs(l) do a[#a + 1] = { k, d.t or 0 } end table.sort(a, function(x, y) return x[2] > y[2] end); for i = S.LISTEN + 1, #a do l[a[i][1]] = nil end S.geaendert()
end
function S.stand() local _, d = liste(); if d then return GetServerTime() - (d.t or 0), d.n or 0 end end   -- Alter in Sekunden, Anzahl
function S.selbst(id)   -- eingelesen oder selbst gesehen: Preis, Alter in Tagen, Herkunft
    local t, d = liste(); local p = t and t[id]; local alt = p and heute() - math.floor((d.t or 0) / 86400); if alt and alt > S.TAGE then p = nil end local q = p and "scan" or nil
    local p2, alt2 = A.preis(id); if p2 and alt2 <= S.TAGE and (not p or alt2 < alt) then p, alt, q = p2, alt2, "gesehen" end return p, p and alt or nil, q
end
function S.eigen(id)   -- dazu, was andere geschickt haben
    local p, alt, q = S.selbst(id); if T.an() then local p2, alt2 = T.preis(id); if p2 and (not p or alt2 < alt) then return p2, alt2, "gilde" end end return p, alt, q
end
local fehlt, fehltAn = {}, {}   -- zuletzt vergeblich gefragt, fuer "Preise von anderen holen"
local frageBald, letzteFrage
function S.vonSelbst()   -- Austausch an: was gerade in einer Liste steht und keinen Preis hat, wird ohne Draufzeigen erfragt. Hoechstens 24 Nummern je Minute, nie im Kampf
    if frageBald or not T.an() then return end frageBald = true
    C_Timer.After(math.max(2, letzteFrage and letzteFrage + 60 - GetTime() or 0), function() frageBald = nil; if InCombatLockdown() or not T.an() or not S.fehltWas() then return end if T.holen(fehlt, 24) > 0 then letzteFrage = GetTime() end end)
end
local function merkeFehlt(id) if type(id) ~= "number" then return end S.vonSelbst(); if fehltAn[id] then return end fehltAn[id] = true; fehlt[#fehlt + 1] = id; if #fehlt > 60 then fehltAn[table.remove(fehlt, 1)] = nil end end
function S.fehltWas() local l = {}; fehltAn = {}; for _, id in ipairs(fehlt) do if not S.eigen(id) then l[#l + 1] = id; fehltAn[id] = true end end fehlt = l; return #l > 0 end
function S.waehle(id, p, q, wahl, alter)   -- p, q: was Auctionator oder TSM sagen; alter in Tagen, wenn bekannt
    local p2, alt2, q2 = S.eigen(id); if not p then if not p2 then merkeFehlt(id) end return p2, q2 end
    if wahl == "auto" and p2 and alter and alt2 < alter then return p2, q2 end return p, q
end
local function auctionator() local a = _G.Auctionator; a = type(a) == "table" and a.API and a.API.v1; return type(a) == "table" and type(a.GetAuctionPriceByItemID) == "function" and a or nil end
function S.vonAuctionator(id) local a = auctionator(); if not a then return end local p = tonumber(rein(K.sicher(a.GetAuctionPriceByItemID, "Michikusa", id))); if p and p > 0 then return p, a.GetAuctionAgeByItemID and tonumber(rein(K.sicher(a.GetAuctionAgeByItemID, "Michikusa", id))) or nil end end
function S.preis(id)   -- fuer alles ausserhalb des Handbuchs
    local o = K.an("OneForAll") and K.teil("OneForAll").ns; if o and o.SkillUp and o.SkillUp.AHPriceSrc then return o.SkillUp.AHPriceSrc(id) end local p, alter = S.vonAuctionator(id); return S.waehle(id, p, p and "auctionator" or nil, "auto", alter)
end
function S.fuerZeile(id)   -- Preis als Text fuer eine Listenzeile, nur bei Dingen, die ins Auktionshaus koennen; fehlt er, wird er miterfragt
    local info = C_Item and C_Item.GetItemInfo or GetItemInfo; local bindung = rein((select(14, info(id)))); if bindung ~= 0 and bindung ~= 2 and bindung ~= 3 then return end local p = S.preis(id); return p and A.geld(p) or nil
end
function S.antwort(id)   -- was wir anderen sagen duerfen: Selbstgesehenes, auch aus Auctionator, aber nur mit bekanntem Alter; nie Weitergesagtes
    local p, alt = S.selbst(id); local p2, alt2 = S.vonAuctionator(id); if p2 and alt2 and (not p or alt2 < alt) then return p2, alt2 end return p, alt
end
function S.hat() local _, d = liste(); if d and (d.n or 0) > 0 then return true end return A.hatPreise() or T.an() and T.hatPreise() or false end
-- Worte ---------------------------------------------------------------------------------------------------------------------------
function S.vor(s) if s < 3600 then local m = math.max(1, math.floor(s / 60)); return m == 1 and "vor einer Minute" or "vor " .. m .. " Minuten" elseif s < 86400 then local h = math.floor(s / 3600); return h == 1 and "vor einer Stunde" or "vor " .. h .. " Stunden" end local t = math.floor(s / 86400); return t == 1 and "gestern" or "vor " .. t .. " Tagen" end
S.LEER = "Noch keine Preise. Klick im Auktionshaus auf „Alle Preise einlesen“."
function S.satz() return S.quelle() .. (T.an() and " " .. T.zustand() or "") end
function S.quelle()   -- ein Satz fuer jede Ansicht: woher und wie alt, oder wie man Preise bekommt
    local a = S.stand(); if auctionator() then return "Preise aus Auctionator." .. (a and " Selbst eingelesen: " .. S.vor(a) .. "." or "") end
    if a then return "Preise eingelesen " .. S.vor(a) .. "." .. (a > 86400 * 3 and " Lies sie am besten neu ein." or "") end if S.hat() then return "Nur einzelne Preise bekannt. Klick im Auktionshaus auf „Alle Preise einlesen“." end return S.LEER
end
-- Neu zeichnen, wenn Preise dazukommen; gesammelt, damit nichts flackert
local bald
function S.geaendert() if bald then return end bald = true; C_Timer.After(1, function() bald = nil; local o = K.an("OneForAll") and K.teil("OneForAll").ns; local u = o and o.SkillUp; if u then K.sicher(u.SourceChanged); if u._onScan then K.sicher(u._onScan) end end K.sicher(A.frische) end) end
-- Von anderen holen: erst fragen, dann einschalten --------------------------------------------------------------------------------
function S.hole()
    S.fehltWas()
    if not (IsInGuild() == true or IsInGroup()) then K.sag("Dafür brauchst du eine Gilde oder eine Gruppe.") return false end
    local function los() local n = T.holen(fehlt); K.sag(n > 0 and "Ich frage nach " .. n .. (n == 1 and " Preis." or " Preisen.") .. " Antworten kommen in den nächsten Sekunden, wenn sie jemand kennt." or "Danach habe ich gerade erst gefragt.") end
    if T.an() then los() return true end
    K.frage("Preise von anderen holen? Dein Addon fragt Gilde und Gruppe nach den Nummern der Gegenstände, die du dir ansiehst. Es beantwortet dann auch deren Fragen mit Preis und Tag. Mehr wird nicht gesendet. Aus geht es im Menü unter Komfort.", function() T.setze(true); los() end, "Einschalten"); return true
end
local knoepfe = {}
function S.knopf(name, eltern, unter, zeigen)   -- "Preise von anderen holen" unter einem Text im Handbuch
    local k = knoepfe[name]; if not zeigen then if k then k:Hide() end return end if not k then k = K.goldknopf(eltern, "Preise von anderen holen", 176, 22, function() S.hole() end); knoepfe[name] = k end
    k:ClearAllPoints(); k:SetPoint("TOPLEFT", unter, "BOTTOMLEFT", 0, -8); k:Show(); return k
end
-- Leiste ueber dem Auktionshaus ---------------------------------------------------------------------------------------------------
local f
local function tausend(n) return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")) end
function S.leisteAn() return Z.db().ohneEinlesen ~= true end
function S.setzeLeiste(v) Z.db().ohneEinlesen = not v or nil; if f then f:SetShown(v and true or false) end end
local function scan() local o = K.an("OneForAll") and K.teil("OneForAll").ns; local s = o and o.AHScan; return s and s.Stand and s or nil end
function S.zeichne()
    if not f or not f:IsVisible() then return end local s = scan(); if not s then return end local art, prozent, rest = s.Stand(); local alt, n = S.stand(); local kann = art == "idle" and rest == 0
    f.los:SetEnabled(kann); f.los:SetAlpha(kann and 1 or 0.5)
    f.t:SetText(art == "waiting" and "Das Auktionshaus stellt die Liste zusammen ..." or art == "reading" and "Lese Preise: " .. prozent .. " %" or art == "loading" and "Gleich fertig ..."
        or (alt and "Eingelesen " .. S.vor(alt) .. ", " .. tausend(n) .. " Gegenstände." or "Noch keine Preise eingelesen.") .. (rest > 0 and " Wieder möglich in " .. math.max(1, math.ceil(rest / 60)) .. " Min." or ""))
end
local function baue()
    f = CreateFrame("Frame", "MichikusaPreisleser", AuctionHouseFrame, "BackdropTemplate"); S.f = f; f:SetSize(470, 30); f:SetPoint("BOTTOMRIGHT", AuctionHouseFrame, "TOPRIGHT", 0, 2); f:EnableMouse(true); f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); f:SetBackdropColor(0.07, 0.055, 0.04, 0.95); f:SetBackdropBorderColor(0.7, 0.55, 0.25, 1)
    f.los = K.goldknopf(f, "Alle Preise einlesen", 150, 22, function() local s = scan(); if s then local art, _, rest = s.Stand(); if art == "idle" and rest == 0 then s.Start() end S.zeichne() end end); f.los:SetPoint("LEFT", 4, 0); f.t = K.schrift(f, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); f.t:SetPoint("LEFT", 162, 0); f.t:SetWidth(300); f.t:SetJustifyH("LEFT"); f.t:SetWordWrap(false)
    f.los:SetScript("OnEnter", function(q) GameTooltip:SetOwner(q, "ANCHOR_BOTTOM"); GameTooltip:SetText("Alle Preise einlesen", 1, 0.82, 0); GameTooltip:AddLine("Merkt sich von jedem Gegenstand den niedrigsten Preis. Du siehst ihn dann im Infofenster, im Arsenal und bei den Berufen. Das Spiel erlaubt es alle 15 Minuten. Es kauft nichts.", 1, 1, 1, true); GameTooltip:Show() end); f.los:SetScript("OnLeave", function() GameTooltip:Hide() end)
    local seit = 0; f:SetScript("OnUpdate", function(_, dt) seit = seit + dt; if seit > 0.4 then seit = 0; S.zeichne() end end)
end
local e = CreateFrame("Frame"); S.e = e; e:RegisterEvent("AUCTION_HOUSE_SHOW"); e:SetScript("OnEvent", function() C_Timer.After(0.2, function() if not (AuctionHouseFrame and scan() and S.leisteAn()) then return end if not f then K.sicher(baue) end if f then f:Show(); S.zeichne() end end) end)

end)(...)
;(function(...)   -- Kern/Anprobe.lua
-- Michikusa: Anprobe und Vergleich am Auktionshaus und beim Haendler (Wunsch vom 31.12.2026). Ein Feld neben dem Fenster: links die eigene Figur mit dem Gegenstand, rechts daneben, nie darueber,
-- was er bringt: Urteil, Werte mehr oder weniger, Preis. Zeigen genuegt, ein Klick haelt den Gegenstand fest. Die Infofenster des Spiels weichen dem Feld aus.
-- Nur Ansicht: gekauft, geboten, angelegt wird nie etwas. Rechnung: Berater (B.urteil), Platz: K.vergleich.packe.
local K = MichikusaKern
local rein = K.planer.rein
local V = { BREIT = 350, HOCH = 372 }
K.anprobe = V
local FENSTER = { "AuctionHouseFrame", "MerchantFrame" }
function V.an() local d = MichikusaDB or {}; return d.anprobe ~= false end   -- nur Anzeige, ausdruecklich gewuenscht: ab Werk sichtbar
local function B() local b = K.an("Berater") and K.teil("Berater").ns; return b and b.urteil and b or nil end
local function zahl(v) v = rein(v); return type(v) == "number" and v or nil end
local rechteck = K.platz.rechteck
function V.offen() for _, n in ipairs(FENSTER) do local f = _G[n]; if f and f.IsVisible and f:IsVisible() then return f, n end end end
local function darin(o, fenster) for _ = 1, 14 do if type(o) ~= "table" then return false end if o == fenster then return true end o = o.GetParent and K.sicher(o.GetParent, o) or nil end return false end
-- Werte mehr oder weniger, das Wichtigste zuerst: { Name, Unterschied, in Prozent }
function V.unterschied(link, statt)
    local b = B(); if not b then return {} end local neu, alt = b.werte(link), statt and b.werte(statt) or {}; if not neu or not alt then return end local r, da = {}, {}
    local function dazu(k) if da[k] or not b.DEUTSCH[k] then return end da[k] = true; local d = (tonumber(neu[k]) or 0) - (tonumber(alt[k]) or 0); if math.abs(d) >= 0.05 then r[#r + 1] = { b.DEUTSCH[k], d, b.WERTUNG[k] ~= nil, k } end end
    for k in pairs(neu) do dazu(k) end for k in pairs(alt) do dazu(k) end
    table.sort(r, function(x, y) local a, c = x[4] == "armor", y[4] == "armor"; if a ~= c then return c end if math.abs(x[2]) ~= math.abs(y[2]) then return math.abs(x[2]) > math.abs(y[2]) end return x[1] < y[1] end); return r
end
function V.zahl(d, proz) local t = proz and ("%.1f"):format(math.abs(d)) or math.abs(d) < 10 and math.abs(d) % 1 > 0.05 and ("%.1f"):format(math.abs(d)) or tostring(math.floor(math.abs(d) + 0.5)); return (d < 0 and "-" or "+") .. t:gsub("%.0$", ""):gsub("%.", ",") .. (proz and " %" or "") end
-- Ort des Feldes neben dem Fenster: rechts, sonst links, wo nichts anderes steht; passt es nirgends, bleibt es weg (nie ueber einem Fenster)
function V.ort(fenster, W, H, b, h, andere, anzeige) local o = math.min(H - 4, math.max(h + 4, fenster[3])); return K.platz.suche({ { fenster[2], o, 4 }, { fenster[1] - b, o, 4 }, { W - 4 - b, o, 4 } }, b, h, W, H, { fenster, unpack(andere or {}) }, anzeige or {}) end
local f, jetzt, fest, versuche
local FARBE = { gruen = { 0.12, 1, 0 }, gelb = { 1, 0.82, 0 }, grau = { 0.7, 0.7, 0.7 } }
local function figur() local m = f.modell; if m.SetUnit then pcall(m.SetUnit, m, "player") end if m.SetFacing then pcall(m.SetFacing, m, 0) end m.zoom = 0; if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0) end end
local function baue()
    f = CreateFrame("Frame", "MichikusaAnprobe", UIParent, "BackdropTemplate"); V.rahmen = f; f:SetSize(V.BREIT, V.HOCH); f:SetFrameStrata("HIGH"); f:EnableMouse(true); f:SetClampedToScreen(true); f:Hide()
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } }); f:SetBackdropColor(0.065, 0.058, 0.048, 1); f:SetBackdropBorderColor(0.9, 0.7, 0.2, 1)
    f.kopf = K.schrift(f, "GameFontNormal", K.GOLD); f.kopf:SetPoint("TOPLEFT", 12, -10); f.kopf:SetText("Anprobe und Vergleich")
    f.zu = K.goldknopf(f, "x", 22, 20, function() V.weg = true; f:Hide() end); f.zu:SetPoint("TOPRIGHT", -8, -6)
    local m = CreateFrame("DressUpModel", "MichikusaAnprobeFigur", f); f.modell = m; m:SetPoint("TOPLEFT", 8, -32); m:SetSize(156, V.HOCH - 74); m:EnableMouse(true); m:EnableMouseWheel(true)
    m:SetScript("OnMouseWheel", function(s, d) s.zoom = math.max(0, math.min(0.9, (s.zoom or 0) + d * 0.1)); if s.SetPortraitZoom then s:SetPortraitZoom(s.zoom) end end)
    local function drehe(s) local x = GetCursorPosition(); if s.SetFacing then s:SetFacing(s.von + (x - s.maus) / (80 * s:GetEffectiveScale())) end end
    m:SetScript("OnMouseDown", function(s) s.maus = GetCursorPosition(); s.von = s.GetFacing and zahl(s:GetFacing()) or 0; s:SetScript("OnUpdate", drehe) end); m:SetScript("OnMouseUp", function(s) s:SetScript("OnUpdate", nil) end); m:SetScript("OnHide", function(s) s:SetScript("OnUpdate", nil) end)
    local x, br = 172, V.BREIT - 184
    local function text(art, farbe) local t = K.schrift(f, art, farbe); t:SetWidth(br); t:SetJustifyH("LEFT"); t:SetWordWrap(true); return t end
    f.name = text("GameFontNormal", { 1, 1, 1 }); f.name:SetPoint("TOPLEFT", x, -34); f.urteil = text("GameFontHighlight", { 1, 1, 1 }); f.urteil:SetPoint("TOPLEFT", f.name, "BOTTOMLEFT", 0, -8)
    f.klein = text("GameFontHighlightSmall", { 0.75, 0.72, 0.66 }); f.klein:SetPoint("TOPLEFT", f.urteil, "BOTTOMLEFT", 0, -4); f.werte = text("GameFontHighlight", { 1, 1, 1 }); f.werte:SetPoint("TOPLEFT", f.klein, "BOTTOMLEFT", 0, -8); if f.werte.SetSpacing then f.werte:SetSpacing(3) end
    f.preis = text("GameFontHighlightSmall", { 0.9, 0.72, 0.32 }); f.preis:SetPoint("TOPLEFT", f.werte, "BOTTOMLEFT", 0, -8); f.ohne = K.schrift(f, "GameFontHighlightSmall", { 0.75, 0.72, 0.66 }); f.ohne:SetPoint("BOTTOM", m, "BOTTOM", 0, 6); f.ohne:SetWidth(150); f.ohne:SetWordWrap(true)
    f.zurueck = K.goldknopf(f, "Zurück zum Angelegten", 186, 24, function() V.leer() end); f.zurueck:SetPoint("BOTTOMLEFT", 8, 10); f.halt = K.goldknopf(f, "Loslassen", 134, 24, function() fest = nil; V.male() end); f.halt:SetPoint("BOTTOMRIGHT", -10, 10)
end
function V.leer() jetzt, fest = nil, nil; if f then figur(); V.male() end end
function V.male()
    if not f then return end f.halt:SetShown(fest ~= nil); f.zurueck:SetShown(jetzt ~= nil); f.ohne:SetText("")
    if not jetzt then f.name:SetText("|cffd8d2c4Zeig auf einen Gegenstand.|r"); f.urteil:SetText(""); f.klein:SetText("Du siehst ihn hier an deiner Figur und daneben, was er dir bringt. Klick hält ihn fest."); f.werte:SetText(""); f.preis:SetText("") return end
    local name, _, guete = (C_Item.GetItemInfo or GetItemInfo)(jetzt); name, guete = rein(name), rein(guete); local c = guete and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[guete]; f.name:SetText(name or jetzt:match("%[(.-)%]") or "Gegenstand"); f.name:SetTextColor(c and c.r or 1, c and c.g or 1, c and c.b or 1)
    local id = tonumber(jetzt:match("item:(%d+)")); local platz = id and select(4, (C_Item.GetItemInfoInstant or GetItemInfoInstant)(id)); platz = rein(platz); local b = B(); local r = b and K.sicher(b.urteil, jetzt) or nil
    if not platz or platz == "" or platz == "INVTYPE_NON_EQUIP_IGNORE" or platz == "INVTYPE_BAG" then f.urteil:SetText("Nichts zum Anziehen."); f.urteil:SetTextColor(0.7, 0.7, 0.7); f.klein:SetText(""); f.werte:SetText("")
    elseif not r then f.urteil:SetText(b and "Werte werden geladen ..." or "Der Vergleich braucht den Berater (Menü, Ausrüstung)."); f.urteil:SetTextColor(0.7, 0.7, 0.7); f.klein:SetText(""); f.werte:SetText("")
    else
        local satz, farbe, klein = b.zeile(r); if r.art == "an" then satz, farbe = "Das trägst du schon.", "grau" elseif r.art == "schlechter" and not r.spaeter and not r.sperre then satz, farbe = "Schwächer als dein jetziges.", "grau" end
        local h = FARBE[farbe] or FARBE.grau; if r.art == "nie" then h = { 1, 0.35, 0.3 } end f.urteil:SetText((tostring(satz or ""):gsub(" %%", "\194\160%%"))); f.urteil:SetTextColor(h[1], h[2], h[3])
        local statt = r.statt and (rein((C_Item.GetItemInfo or GetItemInfo)(r.statt)) or r.statt:match("%[(.-)%]")); local k = {}; if klein then k[1] = klein end if statt and not (klein and klein:find("statt", 1, true)) then k[#k + 1] = "statt " .. statt elseif r.leer and not klein then k[#k + 1] = "der Platz ist noch leer" end f.klein:SetText(table.concat(k, ", "))
        local z, l = {}, r.art ~= "nie" and r.art ~= "an" and V.unterschied(jetzt, r.statt) or {}; for i, x in ipairs(l) do if i > 7 then break end z[i] = (x[2] > 0 and "|cff40ff40" or "|cffff7a66") .. V.zahl(x[2], x[3]) .. "|r " .. x[1] end f.werte:SetText(table.concat(z, "\n"))
    end
    local A = K.auktion; local p, alt = nil, nil; if A and A.preis and id then p, alt = A.preis(id) end f.preis:SetText(p and "Auktionshaus: " .. A.geld(p) .. (alt == 1 and ", gestern" or alt and alt > 1 and ", vor " .. alt .. " Tagen" or "") or "")
end
function V.zeige(link)   -- einmal je Gegenstand anprobieren
    if link == jetzt then return end jetzt, versuche = link, 0; local m = f.modell; if m.Dress then pcall(m.Dress, m) end local id = tonumber(link:match("item:(%d+)"))
    local geht = not (id and C_Item.IsDressableItemByID) or K.sicher(C_Item.IsDressableItemByID, id) ~= false; if geht and m.TryOn then pcall(m.TryOn, m, link) end V.male(); if not geht then f.ohne:SetText("An der Figur sieht man das nicht.") end
end
function V.lege()   -- Feld neben das offene Fenster; Antwort: steht es?
    local w = V.offen(); if not (V.an() and w) or V.weg then if f then f:Hide() end return false end if not f then baue(); V.leer() end
    local r = rechteck(w); if not r then return false end local eigene = { [w] = true, [f] = true }; local andere, anzeige = K.platz.hindernisse(eigene); for _, z in ipairs((K.platz.hindernisse(eigene, { w }))) do andere[#andere + 1] = z end   -- auch Fenster, die ein anderes Addon an das Auktionshaus haengt
    local x, y; if f:IsShown() and f.x then local jetzt_ = K.platz.suche({ { f.x, f.y, f.y - V.HOCH } }, V.BREIT, V.HOCH, UIParent:GetWidth(), UIParent:GetHeight(), { r, unpack(andere) }, {}); if jetzt_ then x, y = f.x, f.y end end   -- steht es frei, bleibt es stehen
    if not x then x, y = V.ort(r, UIParent:GetWidth(), UIParent:GetHeight(), V.BREIT, V.HOCH, andere, anzeige) end if not x then f:Hide() return false end
    if not f:IsShown() then f:Show(); figur() end if f.x ~= x or f.y ~= y then f.x, f.y = x, y; f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y) end return true
end
-- Infofenster an das Feld kleben, auf der Seite, die vom Fenster weg zeigt; sonst unter, ueber oder neben beide. Geht nichts davon, bleibt es am Platz des Spiels: dann springt auch nichts
function V.halte()   -- wahr: gehoert zu uns. Laeuft in jedem Bild nach dem Spiel, siehe K.vergleich.halte
    local w = V.offen(); if not (f and f:IsShown() and w) then return false end local o = K.sicher(GameTooltip.GetOwner, GameTooltip); if not darin(o, w) or not K.sicher(GameTooltip.GetItem, GameTooltip) then return false end
    local mein, fenster = rechteck(f), rechteck(w); if not (mein and fenster) then return false end
    local s1, s2 = ShoppingTooltip1, ShoppingTooltip2; s1 = s1 and s1:IsShown() and s1 or nil; s2 = s1 and s2 and s2:IsShown() and s2 or nil
    return K.vergleich.stelle(o, f, GameTooltip, s1, s2, mein[1] >= fenster[2] - 2 and fenster[2] or nil, mein[2] <= fenster[1] + 2 and fenster[1] or nil, false, function(t, W, H)
        local l, r = math.min(mein[1], fenster[1]), math.max(mein[2], fenster[2]); local zonen = { { mein[1], mein[1] >= fenster[2] - 2 and W or mein[2], mein[4], 0 }, { r, W, H, 0 }, { 0, l, H, 0 }, { mein[1], mein[1] >= fenster[2] - 2 and W or mein[2], H, mein[3] } }
        for n = #t, 1, -1 do for mal = 100, 80, -4 do local teil, b = {}, 0; for i = 1, n do b = math.max(b, t[i][1]) end for i = 1, n do teil[i] = { b * mal / 100, t[i][2] * mal / 100, t[i][3] } end
            for _, z in ipairs(zonen) do local p = K.vergleich.packe(teil, { z }, 0, mal / 100); if p then return p, n, nil, mal / 100 end end end end
    end) or true
end
local gehakt
local function haken()
    if gehakt or not (TooltipDataProcessor and Enum.TooltipDataType) then return end gehakt = true; K.vergleich.haken()
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, d)
        if tip ~= GameTooltip or not V.an() or V.weg or type(d) ~= "table" then return end local w = V.offen(); if not w or not darin(K.sicher(tip.GetOwner, tip), w) then return end
        local id = tonumber(rein(d.id)); local link = rein(d.hyperlink); link = type(link) == "string" and link:find("item:") and link or id and "item:" .. id or nil; if not link or not V.lege() then return end
        V.maus = link; if not fest then V.zeige(link) end K.sicher(V.halte)   -- sofort; den Rest haelt K.vergleich.halte in jedem Bild
    end)
end
V.haken = haken
local takt
local e = CreateFrame("Frame"); for _, n in ipairs({ "AUCTION_HOUSE_SHOW", "MERCHANT_SHOW", "AUCTION_HOUSE_CLOSED", "MERCHANT_CLOSED", "GLOBAL_MOUSE_UP" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, taste)
    if ev == "GLOBAL_MOUSE_UP" then   -- Klick auf den Gegenstand unter der Maus haelt ihn fest; das Spiel macht daneben, was es immer macht
        if taste == "LeftButton" and f and f:IsShown() and V.maus and GameTooltip:IsShown() and darin(K.sicher(GameTooltip.GetOwner, GameTooltip), V.offen()) then fest = V.maus; V.zeige(fest); V.male() end return end
    if ev == "AUCTION_HOUSE_CLOSED" or ev == "MERCHANT_CLOSED" then V.weg = nil; if f then f:Hide() end if takt then takt:Cancel(); takt = nil end V.maus = nil; if f then V.leer() end return end
    if not V.an() then return end haken(); V.weg = nil; C_Timer.After(0.1, function() K.sicher(V.lege) end)
    if not takt then takt = C_Timer.NewTicker(0.5, function() if not K.sicher(V.lege) then return end if jetzt and f.urteil:GetText() == "Werte werden geladen ..." and (versuche or 0) < 12 then versuche = versuche + 1; K.sicher(V.male) end end) end
end)
function V.setze(v) MichikusaDB.anprobe = v and true or false; if not v then if f then f:Hide() end elseif V.offen() then haken(); V.lege() end end

end)(...)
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
;(function(...)   -- Kern/Koordinaten.lua
-- Michikusa: Koordinaten eingeben und hinfuehren lassen (Wunsch vom 31.12.2026). Feld "Koordinaten" an der Weltkarte, /koord im Chat und anklickbare Koordinaten im Chat.
-- Verstanden wird, was Leute wirklich schreiben: "58,2 75,4", "58.2, 75.4", "Westfall 40 62", "/way Westfall 40.5 62.3 Hoehle", "[Westfall: 40, 62]". Bei Unklarem sagt ein Satz, was fehlt.
-- Das Ziel setzt das Quest-Fenster wie bei jedem anderen Punkt: Pfeil, Linie auf der Karte, Markierung. Gesendet wird nichts.
local K = MichikusaKern
local rein = K.planer.rein
local O = { BEISPIEL = "58,2 75,4" }
K.koordinaten = O
local function qf() return K.an("QuestFenster") and _G.QuestFenster or nil end
-- Namen aus dem deutschen Classic, die in Forever anders heissen; so schreiben es viele noch
local ALT = { ["Düstermarschen"] = 1445, ["Winterquell"] = 1452, ["Mondlichtung"] = 1450, ["Eschental"] = 1440, ["Sturmwind"] = 1453, ["Eisenschmiede"] = 1455, ["Unterstadt"] = 1458, ["Donnerfels"] = 1456, ["Gebirgspass der Totenwinde"] = 1430 }
local GROSS = { ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü" }
function O.glatt(t)   -- klein, ohne Zeichensetzung; Umlaute bleiben heil
    t = tostring(t or ""):gsub("’", "'"):gsub("´", "'"); for a, b in pairs(GROSS) do t = t:gsub(a, b) end
    t = t:gsub("[A-Z]", string.lower):gsub("[^a-z0-9\128-\255]", " "):gsub(" +", " "); return (t:gsub("^ ", ""):gsub(" $", ""))
end
local function ohneArtikel(n) return (n:gsub("^der ", ""):gsub("^die ", ""):gsub("^das ", ""):gsub("^the ", "")) end
local liste
function O.gebiete()   -- { { name = glatt, karte, zeige } }, laengste zuerst: deutsche, englische und alte Namen
    if liste then return liste end local F = K.an("OneForAll") and K.teil("OneForAll").ns; if not (F and F.MAP_IDS) then return {} end
    local l, da = {}, {}
    local function rein_(n, k, zeige) n = ohneArtikel(O.glatt(n)); if #n >= 4 and not da[n] then da[n] = true; l[#l + 1] = { n = n, k = k, zeige = zeige } end end
    for en, k in pairs(F.MAP_IDS) do local de = K.quest.gebiet(k); rein_(de or en, k, de or en) end for en, k in pairs(F.MAP_IDS) do rein_(en, k, K.quest.gebiet(k) or en) end for n, k in pairs(ALT) do rein_(n, k, K.quest.gebiet(k) or n) end
    table.sort(l, function(a, b) if #a.n ~= #b.n then return #a.n > #b.n end return a.n < b.n end); liste = l; return l
end
local function wort(t, n) local a, b = (" " .. t .. " "):find(" " .. n .. " ", 1, true); return a ~= nil, a, b end
function O.gebiet(t)   -- Karte, Name, eindeutig; sonst nil und Vorschlaege. t = nur der Text ohne Zahlen
    local g = O.glatt(t); if g == "" then return end for _, x in ipairs(O.gebiete()) do if wort(g, x.n) then return x.k, x.zeige end end
    local treffer, da = {}, {}; local kurz = ohneArtikel(g); if #kurz >= 3 then for _, x in ipairs(O.gebiete()) do if x.n:sub(1, #kurz) == kurz and not da[x.k] then da[x.k] = true; treffer[#treffer + 1] = x end end end
    if #treffer == 1 then return treffer[1].k, treffer[1].zeige end local r = {}; for i = 1, math.min(3, #treffer) do r[i] = treffer[i].zeige end return nil, r
end
local function z(t) t = t:gsub(",", "."); return tonumber(t) end
local function paar(t)   -- zwei Zahlen: erst mit Komma oder Punkt, dann ganze. Rueckgabe x, y, Anfang, Ende
    for _, m in ipairs({ "(%d+[%.,]%d+)%s*[;/|,:x%s]%s*(%d+[%.,]%d+)", "(%d+[%.,]%d+)%s*[;/|:x]?%s+(%d+)", "(%d+)%s*[;/|:x]?%s+(%d+[%.,]%d+)", "(%d+),%s+(%d+[%.,]%d+)", "(%d+[%.,]%d+),%s+(%d+)", "(%d+)%s*[;/|:x]%s*(%d+)", "(%d+),%s*(%d+)", "(%d+)%s+(%d+)" }) do
        local a, b, x, y = t:find(m); if a then return z(x), z(y), a, b end end
end
-- karte = offene Karte, falls kein Gebiet dabeisteht. Antwort: { k, x, y, gebiet, text } oder nil und ein freundlicher Satz
function O.lies(t, karte)
    t = tostring(t or ""); local lk, lx, ly = t:match("|Hworldmap:(%d+):(%d+):(%d+)"); if lk then return { k = tonumber(lk), x = tonumber(lx) / 10000, y = tonumber(ly) / 10000, gebiet = K.quest.gebiet(tonumber(lk)) } end
    t = t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|H.-|h", ""):gsub("|[hr]", ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("^%s*/%a+%s+", ""):gsub("°", ""):gsub("%%", " "):gsub("−", "-")
    if not t:find("[^%s]") then return nil, "Schreib zwei Zahlen, zum Beispiel " .. O.BEISPIEL .. "." end
    local nr = t:match("#(%d+)"); if nr then t = t:gsub("#%d+", " ", 1) end if t:find("%-%d") then return nil, "Minus gibt es auf der Karte nicht. Beide Zahlen liegen zwischen 0 und 100." end
    local x, y, a, b = paar(t); if t:find("^[^%d]*%d+,%d[^%d]*$") then x = nil end   -- "58,2" allein ist eine Zahl mit Komma, nicht 58 und 2
    if not x then if t:find("%d") then return nil, "Da fehlt die zweite Zahl. Zuerst nach rechts, dann nach unten, zum Beispiel " .. O.BEISPIEL .. "." end return nil, "Ich brauche zwei Zahlen, zum Beispiel " .. O.BEISPIEL .. "." end
    if x > 100 or y > 100 then return nil, ("%s gibt es auf der Karte nicht. Beide Zahlen liegen zwischen 0 und 100."):format((x > 100 and t:sub(a, b):match("^%d+") or t:sub(a, b):match("(%d+)[%.,]?%d*$"))) end
    if t:sub(b + 1):find("^%s*[,;/]?%s*%d") then return nil, "Das sind mehr als zwei Zahlen. Schreib einen Punkt statt des Kommas, zum Beispiel 58.2 75.4." end
    local vor, nach = t:sub(1, a - 1), t:sub(b + 1); local k, name, weg; local art = "genannt"
    if nr then k = tonumber(nr); name = K.quest.gebiet(k) end if not k then k, name = O.gebiet(vor); if not k then weg = name; k, name = O.gebiet(nach); if not k and type(name) == "table" and name[1] and not (weg and weg[1]) then weg = nil end end end
    if not k then
        local w = O.glatt(vor); if w ~= "" and #w <= 30 then return nil, "„" .. (vor:gsub("^%s+", ""):gsub("[%s:,%[]+$", "")) .. "“ kenne ich nicht als Gebiet." .. (weg and weg[1] and " Meinst du " .. table.concat(weg, ", ") .. "?" or " Öffne die Karte des Gebiets und gib nur die Zahlen ein.") end
        k, name, art = karte, karte and K.quest.gebiet(karte), "karte"
        if not k then return nil, "In welchem Gebiet? Schreib es davor, zum Beispiel Westfall " .. O.BEISPIEL .. "." end
        local i = C_Map and C_Map.GetMapInfo and K.sicher(C_Map.GetMapInfo, k); local typ = type(i) == "table" and rein(i.mapType) or 3
        if typ < 3 then return nil, "Diese Karte zeigt mehrere Gebiete. Klick erst dein Gebiet an oder schreib es davor." end if typ == 4 then return nil, "Im Dungeon zeigt der Pfeil keine Punkte. Auf der Dungeonkarte im Handbuch kannst du Bosse anklicken." end
    end
    return { k = k, x = x / 100, y = y / 100, gebiet = name, art = art }
end
local function zahl(v) return (("%.1f"):format(v * 100):gsub("%.", ",")) end
function O.wort(o) return zahl(o.x) .. " / " .. zahl(o.y) end
function O.geh(t, karte)   -- true und ein Satz, sonst false und warum
    local o, grund = O.lies(t, karte); if not o then return false, grund end local F = qf(); if not (F and F.SetzeZiel) then return false, "Dafür muss das Quest-Fenster an sein (Menü, Quests)." end
    local kann = not (C_Map.CanSetUserWaypointOnMap) or K.sicher(C_Map.CanSetUserWaypointOnMap, o.k) ~= false
    F.SetzeZiel({ k = o.k, x = o.x, y = o.y, name = "Punkt " .. O.wort(o), titel = o.gebiet or "", zusatz = "", marke = kann or nil })
    if WorldMapFrame and WorldMapFrame:IsShown() and not InCombatLockdown() and WorldMapFrame.SetMapID and WorldMapFrame:GetMapID() ~= o.k then pcall(WorldMapFrame.SetMapID, WorldMapFrame, o.k) end
    return true, "Der Pfeil zeigt zu " .. O.wort(o) .. (o.gebiet and " (" .. o.gebiet .. ")" or "") .. "."
end
-- Feld an der Weltkarte: unter unserer Leiste, wenn dort Platz ist, sonst darueber. Es hat die Tastatur nur, solange man hineingeklickt hat.
local feld
local function sag(t, gut) feld.satz.t:SetText(t); feld.satz.t:SetTextColor(gut and 0.55 or 1, gut and 1 or 0.72, gut and 0.55 or 0.45); feld.satz:SetHeight(math.ceil(feld.satz.t:GetStringHeight() or 14) + 16); local r = K.platz.rechteck(feld); feld.satz:ClearAllPoints(); if r and r[4] > feld.satz:GetHeight() + 6 then feld.satz:SetPoint("TOP", feld, "BOTTOM", 0, -2) else feld.satz:SetPoint("BOTTOM", feld, "TOP", 0, 2) end feld.satz:Show(); feld.bis = GetTime() + (gut and 5 or 12) end
function O.los()
    local e = feld.e; local ok, t = O.geh(e:GetText(), WorldMapFrame:GetMapID()); sag(t, ok); if ok then e:SetText(""); e:ClearFocus() end return ok
end
local function baue(leiste)
    local F = CreateFrame("Frame", "MichikusaKoordinaten", leiste, "BackdropTemplate"); feld = F; O.rahmen = F; F:SetSize(300, 28); F:EnableMouse(true); qf().Rahmen(F); if qf().EigenesBlatt then qf().EigenesBlatt(F) end
    F.wort = K.schrift(F, "GameFontNormalSmall", K.GOLD); F.wort:SetPoint("LEFT", 10, 0); F.wort:SetText("Koordinaten")
    local e = CreateFrame("EditBox", "MichikusaKoordinatenFeld", F, "BackdropTemplate"); F.e = e; e:SetPoint("LEFT", F.wort, "RIGHT", 8, 0); e:SetPoint("RIGHT", -34, 0); e:SetHeight(20); e:SetAutoFocus(false); e:SetFont(STANDARD_TEXT_FONT, 13, ""); e:SetTextInsets(6, 6, 0, 0); e:SetMaxLetters(120)
    e:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 }); e:SetBackdropColor(0, 0, 0, 0.6); e:SetBackdropBorderColor(0.55, 0.45, 0.3, 0.9)
    F.leer = e:CreateFontString(nil, "ARTWORK"); F.leer:SetFont(STANDARD_TEXT_FONT, 12, ""); F.leer:SetPoint("LEFT", 7, 0); F.leer:SetText("|cff9d9d9dzum Beispiel " .. O.BEISPIEL .. "|r")
    F.los = K.goldknopf(F, ">", 24, 20, function() O.los() end); F.los:SetPoint("RIGHT", -6, 0); F.los:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:AddLine("Hinführen", 1, 0.82, 0); GameTooltip:AddLine("Zuerst die Zahl nach rechts, dann die nach unten. Ein Gebiet darf davorstehen: Westfall " .. O.BEISPIEL, 1, 1, 1, true); GameTooltip:Show() end); F.los:SetScript("OnLeave", function() GameTooltip:Hide() end)
    e:SetScript("OnTextChanged", function() F.leer:SetShown((e:GetText() or "") == "") end); e:SetScript("OnEnterPressed", O.los); local function frei() e:ClearFocus() end e:SetScript("OnEscapePressed", frei); e:SetScript("OnHide", frei); e:SetScript("OnEditFocusGained", function() if InCombatLockdown() then e:ClearFocus() end end)
    e:RegisterEvent("PLAYER_REGEN_DISABLED"); e:SetScript("OnEvent", frei)
    F.satz = CreateFrame("Frame", nil, F, "BackdropTemplate"); qf().Rahmen(F.satz); F.satz:SetWidth(300); F.satz:SetPoint("BOTTOM", F, "TOP", 0, 2); F.satz:SetClampedToScreen(true); F.satz:SetFrameLevel((F:GetFrameLevel() or 1) + 20); F.satz.t = K.schrift(F.satz, "GameFontHighlightSmall", { 1, 1, 1 }); F.satz.t:SetPoint("TOPLEFT", 9, -7); F.satz.t:SetWidth(282); F.satz.t:SetJustifyH("LEFT"); F.satz.t:SetWordWrap(true); F.satz:Hide()
end
function O.an() return not (MichikusaDB and MichikusaDB.ohneKoordfeld) end
function O.setze(v) MichikusaDB.ohneKoordfeld = not v or nil; if feld and not v then feld.e:ClearFocus(); feld:Hide() end end
local function takt()
    local leiste = _G.QuestFensterZiele; if not O.an() then return end if not (leiste and WorldMapFrame and WorldMapFrame:IsShown() and leiste:IsShown()) then if feld then feld.e:ClearFocus(); feld.satz:Hide() end return end
    if not feld then baue(leiste) end if feld.bis and GetTime() > feld.bis then feld.bis = nil; feld.satz:Hide() end
    local r = K.platz.rechteck(leiste); if not r then return end local s = leiste:GetEffectiveScale() / UIParent:GetEffectiveScale(); local b, h = feld:GetWidth() * s, feld:GetHeight() * s
    local eigene = { [WorldMapFrame] = true, [leiste] = true, [feld] = true }; if WorldMapFrame.ScrollContainer then eigene[WorldMapFrame.ScrollContainer] = true end if WorldMapFrame.BorderFrame then eigene[WorldMapFrame.BorderFrame] = true end
    local a1, z1 = K.platz.hindernisse(eigene); local a2, z2 = K.platz.hindernisse(eigene, { WorldMapFrame, leiste }); for _, x in ipairs(a2) do a1[#a1 + 1] = x end for _, x in ipairs(z2) do z1[#z1 + 1] = x end a1[#a1 + 1] = r
    local mitte, W, H = (r[1] + r[2]) / 2 - b / 2, UIParent:GetWidth(), UIParent:GetHeight()   -- unter der Leiste, darueber, daneben; ist alles belegt (offene Liste), kommt es wieder, sobald Platz ist
    local x, y = K.platz.suche({ { mitte, r[4] - 3, r[4] - 3 - h }, { mitte, r[3] + 4 + h, r[3] + 4 }, { r[2] + 4, r[3], r[3] - h }, { r[1] - 4 - b, r[3], r[3] - h }, { r[2] - b, r[3] + 4 + h, r[3] + 4 }, { r[1], r[3] + 4 + h, r[3] + 4 } }, b, h, W, H, a1, z1)
    if not x then if not feld.e:HasFocus() then feld:Hide() end return end if not (feld.x == x and feld.y == y) then feld.x, feld.y = x, y; feld:ClearAllPoints(); feld:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s, y / s) end feld:Show()
end
O.takt = takt
C_Timer.NewTicker(0.2, takt)
-- Befehle. /way nur, wenn es niemand sonst belegt (TomTom)
SLASH_MICHIKUSAKOORD1, SLASH_MICHIKUSAKOORD2 = "/koord", "/koordinaten"
local function meine() return rein(K.sicher(C_Map.GetBestMapForUnit, "player")) end
SlashCmdList.MICHIKUSAKOORD = function(t) local _, s = O.geh(t, meine()); K.sag(s) end
local e = CreateFrame("Frame"); e:RegisterEvent("PLAYER_LOGIN"); e:SetScript("OnEvent", function()
    for _, n in ipairs({ "way", "weg" }) do local frei = not (hash_SlashCmdList and hash_SlashCmdList["/" .. n:upper()]) and not SLASH_TOMTOM_WAY1; for k in pairs(SlashCmdList) do for i = 1, 9 do local b = _G["SLASH_" .. k .. i]; if type(b) ~= "string" then break end if b:lower() == "/" .. n then frei = false end end end
        if frei then _G["SLASH_MICHIKUSA" .. n:upper() .. "1"] = "/" .. n; SlashCmdList["MICHIKUSA" .. n:upper()] = SlashCmdList.MICHIKUSAKOORD end end
end)
-- Im Chat: Koordinaten werden anklickbar. Nur wo sie sicher welche sind: beide Zahlen mit Nachkommastelle, oder ein bekanntes Gebiet steht direkt davor
O.merk = {}
local function link(text, ganz) local n = O.merk[ganz]; if not n then n = #O.merk + 1; O.merk[n], O.merk[ganz] = ganz, n end return "|Haddon:Michikusa:ort:" .. n .. "|h|cffffd166[" .. text .. "]|r|h" end
function O.verlinke(t)   -- t = Textstueck ohne Links des Spiels
    if not t:find("%d") then return t end local r, p = {}, 1
    while true do
        local best, a, b; for _, m in ipairs({ "%d+[%.,]%d+%s*[;/,]?%s*%d+[%.,]%d+", "%d+%s*[/,;]?%s+%d+", "%d+%s*[/,]%s*%d+" }) do local x, y = t:find(m, p); if x and (not a or x < a) then a, b, best = x, y, m end end
        if not a then r[#r + 1] = t:sub(p); break end
        local s = t:sub(a, b); local davor = t:sub(p, a - 1); local k, name = O.gebiet(davor:match("([^%.!%?]*)$") or ""); local x, y = paar(s); local rand = (a == 1 or not t:sub(a - 1, a - 1):find("[%w%.,:%-]")) and not t:sub(b + 1, b + 1):find("[%w%%:]") and not t:sub(b + 1, b + 2):find("^[%.,]%d")
        local dicht = false; if k then local g = O.glatt(davor); for _, q in ipairs(O.gebiete()) do if q.k == k and (g == q.n or g:sub(-#q.n - 1) == " " .. q.n) then dicht = true break end end end
        if rand and x and x <= 100 and y <= 100 and (best:find("^%%d%+%[") or dicht) then r[#r + 1] = davor .. link(s, (k and name .. " " or "") .. s) else r[#r + 1] = t:sub(p, b) end p = b + 1
    end
    return table.concat(r)
end
if EventRegistry and EventRegistry.RegisterCallback then pcall(EventRegistry.RegisterCallback, EventRegistry, "SetItemRef", function(_, l) local n = type(l) == "string" and l:match("^addon:Michikusa:ort:(%d+)"); local t = n and O.merk[tonumber(n)]; if t then local _, s = O.geh(t, meine()); K.sag(s) end end, O) end

end)(...)
;(function(...)   -- Kern/Fremdtext.lua
-- Michikusa: Chatzeilen anderer Addons auf Deutsch (Wunsch vom 31.12.2026). Nur die ANZEIGE im schoenen Chat, der Verlauf und das fremde Addon bleiben, wie sie sind; kein Dienst im Internet.
-- Angefasst wird eine Zeile nur, wenn sie von keinem Spieler kommt und mit der Kennung des Addons beginnt. Passt kein Muster ganz, bleibt sie englisch: nie halb uebersetzt.
-- Bestand vom 31.12.2026: Von den Addons bei uns schreibt nur ForeverXP Bar durchgehend Englisch, die anderen haben eine deutsche Fassung. Seine Fenstertexte ("Flight travel") sind kein Chat.
local K = MichikusaKern
local T = {}
K.fremdtext = T
function T.an() return not (MichikusaDB and MichikusaDB.fremdEnglisch) end
local AN = { on = "an", off = "aus", shown = "sichtbar", hidden = "ausgeblendet", locked = "fest", ["paused"] = "angehalten", running = "läuft weiter" }
local WAS = { ["quest segment"] = "Quest-Abschnitt", ["rested segment"] = "Abschnitt für Erholung", ["center text"] = "Text in der Mitte", ["session time text"] = "Text für die Spielzeit", ["XP/hour text"] = "Text für Erfahrung je Stunde", ["level text"] = "Text für die Stufe", ["percent text"] = "Text für Prozent", ["bar tooltip"] = "Infofenster der Leiste",
    ["auto quest"] = "Quests automatisch", ["smooth fill"] = "Weiches Füllen", ["spark"] = "Funke", ["bold text"] = "Fette Schrift", ["level-up flash"] = "Aufleuchten beim Stufenaufstieg", ["buff icons"] = "Buff-Symbole", ["minimap icon"] = "Symbol an der Minikarte", ["record panel"] = "Rekordfenster", ["bar"] = "Leiste", ["show at max level"] = "Auf Höchststufe zeigen",
    ["hide default XP bar"] = "Leiste des Spiels ausblenden", ["session summary on logout"] = "Übersicht beim Abmelden", ["show only on mouseover"] = "Nur beim Darüberfahren", ["global race"] = "Weltweites Rennen", ["race panel"] = "Rennfenster" }
local MUSTER = {   -- Lua-Muster und Antwort; ganze Zeile
    { "you are in a rest area: staying %(or logging out here%) builds rested XP faster%. Rested now: (.-)%.", "Du bist in einem Ruhegebiet. Bleibst du hier oder meldest dich hier ab, sammelst du schneller Erholung. Jetzt: %1." },
    { "session reset %- time, XP and kills start again from 0%.", "Zählung neu begonnen: Zeit, Erfahrung und besiegte Gegner starten bei 0." }, { "session paused %(time and XP are not counted%)%.", "Zählung angehalten, Zeit und Erfahrung zählen gerade nicht." }, { "session running again%.", "Zählung läuft wieder." },
    { "|cFF8EE6DESession summary|r", "|cFF8EE6DEDeine Spielzeit im Überblick|r" }, { "  Time played: (.+)", "  Gespielt: %1" }, { "  XP gained: (%S+)  %((%S+) XP/hr%)", "  Erfahrung: %1  (%2 je Stunde)" }, { "  XP gained: (%S+)", "  Erfahrung: %1" }, { "  Levels gained: (%S+)  %((%d+) %-> (%d+)%)", "  Stufen: %1  (von %2 auf %3)" }, { "  Kills: (%d+)   Quests turned in: (%d+)", "  Gegner: %1   Quests abgegeben: %2" },
    { "level (%d+) reached at (.-)  %((.+)%)", "Stufe %1 erreicht nach %2  (%3)" }, { "level (%d+) reached at (.+)", "Stufe %1 erreicht nach %2" }, { "bar locked%.", "Leiste ist fest." }, { "locked%.", "Leiste ist fest." }, { "bar unlocked %- drag to move%.", "Leiste ist lose, du kannst sie ziehen." }, { "unlocked %- drag to move%.", "Leiste ist lose, du kannst sie ziehen." },
    { "settings saved%. %(They are written to disk on /reload or logout%.%)", "Einstellungen gespeichert. Auf die Festplatte kommen sie beim Abmelden oder nach /reload." }, { "minimap icon setting changed %- type /reload to apply it%.", "Symbol an der Minikarte geändert. Mit /reload wird es übernommen." }, { "position and size reset%.", "Platz und Größe zurückgesetzt." }, { "segment positions reset to default%.", "Abschnitte stehen wieder an ihrem Platz." },
    { "couldn't read your class color right now %- try again once you're fully logged in%.", "Deine Klassenfarbe ist noch nicht bekannt. Versuch es gleich noch einmal." }, { "profile \"(.-)\" saved%.", "Profil „%1“ gespeichert." }, { "profile \"(.-)\" loaded%.", "Profil „%1“ geladen." }, { "no profile named \"(.-)\"%.", "Ein Profil „%1“ gibt es nicht." }, { "all settings are back to the Default profile%. Your saved profiles and leveling data are kept%.", "Alles steht wieder auf Vorgabe. Deine Profile und Stufendaten bleiben." },
    { "no level card yet %- gain a level first, or use Preview%.", "Noch keine Stufenkarte. Steig erst eine Stufe auf." }, { "no level card yet %- gain a level first%.", "Noch keine Stufenkarte. Steig erst eine Stufe auf." }, { "no saved level%-up card yet; showing the sample preview%.", "Noch keine Stufenkarte, hier ist ein Beispiel." }, { "record panel hidden %- show it again in Bar & Level Card Settings > Record %(or /fxpb record show%)", "Rekordfenster ausgeblendet. Mit /fxpb record show kommt es zurück." },
    { "width set to (%d+)", "Breite: %1" }, { "height set to (%d+)", "Höhe: %1" }, { "main text size set to (%d+)", "Schriftgröße: %1" }, { "Requested active guild races%. Only online guild members with this addon can reply%.", "Rennen in der Gilde angefragt. Antworten können nur Mitglieder, die gerade da sind und dieses Addon haben." }, { "Global Race chat channel is not ready%. Click Sync again after joining FXPBGlobal%.", "Der Kanal für das weltweite Rennen ist noch nicht bereit. Versuch es gleich noch einmal." },
}
local KENN = "|cff8ee6deForeverXP Bar|r "
function T.uebersetze(t)   -- t: ganze Zeile ohne Uhrzeit. Antwort: deutsch oder dieselbe Zeile
    if t:sub(1, #KENN) ~= KENN then return t end local r = t:sub(#KENN + 1)
    for _, m in ipairs(MUSTER) do if r:find("^" .. m[1] .. "$") then return KENN .. (r:gsub("^" .. m[1] .. "$", (m[2]:gsub("%%([^%d])", "%%%%%1")), 1)) end end
    local was, wie = r:match("^(.-) (%a+)%.?$"); if was and WAS[was] and AN[wie] then return KENN .. WAS[was] .. ": " .. AN[wie] end return t
end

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
local WERK = { kurz = true, klasse = true, zeit = false, gleich = true, fluestern = true, trennen = true, netz = true, knoepfe = true, fluesterer = true, erwaehnt = true }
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
        r[#r + 1] = frei:gsub("https?://[^%s|]+", eine):gsub("^www%.[%w%-]+%.[^%s|]+", eine):gsub("(%s)(www%.[%w%-]+%.[^%s|]+)", function(l, x) return l .. eine(x) end); if K.koordinaten and not r[#r]:find("|H", 1, true) then r[#r] = K.koordinaten.verlinke(r[#r]) end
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
    local art = ev; if not ev and K.fremdtext and K.fremdtext.an() then t = K.fremdtext.uebersetze(t) end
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
-- "Antworten" ist eine Benachrichtigung (31.12.2026), kein Dauerknopf: sie kommt, wenn dich jemand anfluestert, und geht, sobald du geantwortet, sie weggeklickt oder den Kanal gewechselt hast,
-- spaetestens nach fuenf Minuten ohne neue Nachricht. Bis 1.9.2 blieb der letzte Fluesterpartner die ganze Sitzung stehen, und der Zaehler ging nur zurueck, wenn die Maus ueber den Chat fuhr.
C.RUHE, C.wartet, C.inbox = 300, {}, {}   -- wartet = { { wer, zeit, weg } }, der Neueste zuerst. inbox: die letzten Nachrichten dieser Sitzung, nur im Arbeitsspeicher
C.VIELE = 40
function C.meldung(von, weg) for n, x in ipairs(C.wartet) do if x.wer == von then table.remove(C.wartet, n) break end end table.insert(C.wartet, 1, { wer = von, t = GetTime(), weg = weg }); C.blinkt = GetTime() + 1.5; C_Timer.After(C.RUHE + 1, function() C.leiste() end) end
function C.gelesen(wer)   -- ohne Namen: alle
    local war = #C.wartet; if not wer then C.wartet = {} else for n = #C.wartet, 1, -1 do local a = P.netz and P.netz.name; if C.wartet[n].wer == wer or a and a(C.wartet[n].wer) == a(wer) then table.remove(C.wartet, n) end end end C.neues.ANTWORT = nil; return #C.wartet ~= war
end
local function wartende() local j = GetTime(); for n = #C.wartet, 1, -1 do if j - C.wartet[n].t > C.RUHE then table.remove(C.wartet, n) end end return C.wartet end
local function antwortZiel() local x = wartende()[1]; return x and x.wer or nil, x and x.weg or nil end
C.WEGE = {   -- Kennung, Knopf, Kuerzel, Anrede in der Eingabezeile, Farbe aus, moeglich?
    { "SAY", "Sagen", "S", "Laut sagen: ", "SAY", function() return true end },
    { "PARTY", "Gruppe", "Gr", "An die Gruppe: ", "PARTY", function() return IsInGroup(HEIM) == true and not (IsInRaid(HEIM) == true) end },
    { "RAID", "Schlachtzug", "SZ", "An den Schlachtzug: ", "RAID", function() return IsInRaid(HEIM) == true end },
    { "INSTANCE_CHAT", "Instanz", "I", "An die Instanzgruppe: ", "INSTANCE_CHAT", function() return IsInGroup(INST) == true end },
    { "GUILD", "Gilde", "G", "An die Gilde: ", "GUILD", function() return IsInGuild() == true end },
    { "ANTWORT", "Antworten", "An", nil, "WHISPER", function() return antwortZiel() ~= nil end },
    { "GEBIET", "Gebiet", "A", nil, "CHANNEL", function() return C.kanal("GEBIET") ~= nil end, kanal = true },
    { "ZWEI", "Handel", "H", nil, "CHANNEL", function() return C.kanal("ZWEI") ~= nil end, kanal = true },
    { "WERBEN", "Werben", "W", nil, "GUILD", function() return K.werben ~= nil and K.werben.knopf() == true end, eigen = true },   -- fuer die eigene Gilde, siehe kern/Werben.lua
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
    for _, w in ipairs(l) do w[2] = kuerze(w.vor, 10) .. (da[w.vor] > 1 and w.nach ~= "" and " " .. kuerze(w.nach, 1):gsub("%.$", "") .. "." or ""); w[3] = kuerze(w.vor, 5) end   -- gleicher Vorname: erster Buchstabe des Nachnamens dazu
    return l
end
local AUFKLAPP = { "FLUESTERN", "Flüstern", "Fl", nil, "WHISPER", function() return true end }
local function istDabei(n) for _, w in ipairs(C.leute()) do if w.an == n then return w end end end
local function gewollt(w) local v = (C.db().wege or {})[w[1]]; if v == nil then return true end return v end
local leiste
local function box() return ChatFrameUtil and ChatFrameUtil.ChooseBoxForSend and ChatFrameUtil.ChooseBoxForSend() or ChatFrame1 and ChatFrame1.editBox end
local function offen(e) return e ~= nil and e:IsShown() == true and (not e.HasFocus or e:HasFocus() ~= false) end
-- Platz fuer eine zweite Reihe unter der ersten (31.12.2026): so breit, wie dort nichts im Weg steht. Gemessen an Leisten, Erfahrungsbalken und der Figur links unten; 0 heisst: kein Platz
C.IMWEG = { "MainMenuBar", "MainActionBar", "MultiBarBottomLeft", "MultiBarBottomRight", "StanceBar", "PetActionBar", "BT4BarPetBar", "BT4BarStanceBar", "BT4BarMicroMenu", "BT4BarBagBar", "LeistenStandardXP", "MichikusaErfahrung", "StatusTrackingBarManager" }
for i = 1, 10 do C.IMWEG[#C.IMWEG + 1] = "BT4Bar" .. i end
function C.frei(links, oben, unten, breit, hindernisse)   -- reine Rechnung; Rechteck = { links, rechts, oben, unten }, y von unten
    if unten < 2 then return 0 end local r = links + breit
    for _, h in ipairs(hindernisse) do if h[3] > unten - 2 and h[4] < oben and h[2] > links - 2 and h[1] < r then r = math.min(r, h[1] - 4) end end
    return math.max(0, r - links)
end
local function kasten(f, anteil)
    if type(f) ~= "table" or not f.GetLeft or not f.IsVisible or rein(f:IsVisible()) ~= true then return end local s = (rein(f:GetEffectiveScale()) or 1) / UIParent:GetEffectiveScale(); local l, r, o, u = rein(f:GetLeft()), rein(f:GetRight()), rein(f:GetTop()), rein(f:GetBottom())
    if l and r and o and u and r > l and o > u then return { l * s, r * s, (u + (o - u) * (anteil or 1)) * s, u * s } end
end
function C.darunter(e)
    local s = (rein(e:GetEffectiveScale()) or 1) / UIParent:GetEffectiveScale(); local l, o, u = rein(e:GetLeft()), rein(e:GetTop()), rein(e:GetBottom()); if not (l and o and u) then return 0 end
    local mitte = (o + u) / 2 * s - (C.anker[e] and C.HUB or 0); local h = {}; for _, n in ipairs(C.IMWEG) do local k = kasten(_G[n]); if k then h[#h + 1] = k end end
    for _, n in ipairs({ "LeistenStandardHeldLinks", "LeistenStandardHeldRechts" }) do local k = kasten(_G[n], 0.75); if k then h[#h + 1] = k end end   -- oben ist die Figur nur Luft
    return C.frei(l * s + 5, mitte - 12, mitte - 32, (e:GetWidth() or 460) * s - 10, h)
end
-- Antworten im richtigen Kanal: wurde man dort nur erwaehnt, geht die Antwort dorthin zurueck, sonst wird gefluestert. weg = { Art, Kanalnummer }
function C.richte(e, wer, weg)
    if weg and weg[1] == "CHANNEL" and weg[2] then e:SetChannelTarget(weg[2]); e:SetChatType("CHANNEL") elseif weg and weg[1] ~= "WHISPER" then e:SetChatType(weg[1]) else e:SetTellTarget(wer); e:SetChatType("WHISPER") end
    if weg and weg[1] ~= "WHISPER" then C.gelesen(wer) end   -- im Kanal gibt es keine Rueckmeldung wie beim Fluestern: mit dem Klick ist die Meldung gelesen
end
local function grossklein(s) for a, b in pairs({ ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü" }) do s = s:gsub(a, b) end return (s:gsub("[A-Z]", string.lower)) end
function C.erwaehnt(text, ich)   -- der eigene Vorname als ganzes Wort, gross oder klein; Links des Spiels zaehlen nicht
    local vor = grossklein((ich or P.ich() or ""):match("^%S+") or ""); if #vor < 3 then return false end local t = grossklein(text:gsub("|H.-|h.-|h", " "):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")); local a = 1
    while true do local i, j = t:find(vor, a, true); if not i then return false end local v, n = t:sub(i - 1, i - 1), t:sub(j + 1, j + 1); if not v:find("[%w\128-\255]") and (not n:find("[%w\128-\255]") or n == "s" and not t:sub(j + 2, j + 2):find("[%w\128-\255]")) then return true end a = j + 1 end
end
function C.merke(von, text, wo, weg) table.insert(C.inbox, 1, { von = von, text = text, wo = wo, weg = weg, uhr = date and date("%H:%M") or "" }); C.inbox[C.VIELE + 1] = nil; if C.post and C.post:IsShown() then C.postMale() end end
function C.schreibe(w)   -- nur aus einem Klick. Schon getippter Text bleibt stehen
    local e = box(); if not e then return false end local kn = w.kanal and C.kanal(w[1]) or nil; if w.kanal and not kn or not w[6]() then C.leiste() return false end   -- inzwischen nicht mehr moeglich: gar nicht erst aufmachen
    local U = ChatFrameUtil or {}; local tippt = offen(e); C.neues[w[1]] = nil
    if w.an then if not istDabei(w.an) then C.leiste() return false end e:SetTellTarget(w.an); e:SetChatType("WHISPER"); if C.klappe then C.klappe:Hide() end
    elseif w[1] == "ANTWORT" then local z, weg = antwortZiel(); if not z then return false end C.richte(e, z, weg)
    elseif w.kanal then e:SetChannelTarget(kn.nr); e:SetChatType("CHANNEL")
    else e:SetChatType(w[1]) end
    if C.db().merken and w[1] ~= "ANTWORT" and not w.an and e.SetStickyType then e:SetStickyType(e:GetChatType()) end   -- Verlaesst man Gruppe oder Gilde, faellt das Spiel selbst auf Sagen zurueck
    if not tippt and U.ActivateChat then U.ActivateChat(e) end   -- erst der Kanal, dann aufmachen. Wird schon getippt, wechselt nur der Kanal; Text, Raender und Beschriftung der Zeile gehoeren dem Spiel
    e:UpdateHeader(); C.leiste(); return true
end
local function aktuell(e) local a = e and e.GetChatType and rein(e:GetChatType()); if a == "WHISPER" or a == "BN_WHISPER" then local z = e.GetTellTarget and rein(e:GetTellTarget()); if type(z) == "string" and istDabei(z) then return "WER:" .. z end return "ANTWORT" elseif a == "CHANNEL" then local nr = tostring(rein(e:GetChannelTarget())); for _, x in ipairs({ "GEBIET", "ZWEI" }) do local k = C.kanal(x); if k and nr == tostring(k.nr) then return x end end return nil end return a end
-- Inbox (31.12.2026): die letzten Nachrichten an dich, nur diese Sitzung. Geht nur auf Klick auf, direkt an der Chatleiste: Rechtsklick auf "Antworten", im Rechtsklickmenue der Leiste oder /nachrichten
local ZEIGE = 8
function C.postMale()
    local p = C.post; if not p then return end p.ab = math.max(0, math.min(p.ab or 0, #C.inbox - ZEIGE)); p.leer:SetShown(#C.inbox == 0)
    for i = 1, ZEIGE do local z, m = p.z[i], C.inbox[i + p.ab]; z.m = m; z:SetShown(m ~= nil); if m then local n = (m.von:gsub("%-[^%-]*$", "")); z.kopf:SetText("|cffffd166" .. n .. "|r  |cff9d9d9d" .. m.wo .. ", " .. m.uhr .. "|r"); z.text:SetText((m.text:gsub("[\r\n]", " "))) end end
    p:SetHeight(42 + math.max(1, math.min(ZEIGE, #C.inbox)) * 36)
end
function C.postAuf(anker)
    local p = C.post
    if not p then p = CreateFrame("Frame", "MichikusaChatPost", UIParent, "BackdropTemplate"); C.post = p; K.rand(p); p:SetWidth(360); p:SetFrameStrata("DIALOG"); p:EnableMouse(true); p:SetClampedToScreen(true); p:Hide(); p.z = {}; if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "MichikusaChatPost" end
        local t = K.schrift(p, "GameFontNormal", K.GOLD); t:SetPoint("TOPLEFT", 16, -13); t:SetText("Nachrichten an dich"); p.leer = K.schrift(p, "GameFontHighlight", { 0.75, 0.72, 0.66 }); p.leer:SetPoint("TOPLEFT", 16, -40); p.leer:SetText("Noch keine in dieser Sitzung.")
        local x = K.goldknopf(p, "x", 20, 18, function() p:Hide() end); x:SetPoint("TOPRIGHT", -10, -9); p:EnableMouseWheel(true); p:SetScript("OnMouseWheel", function(_, d) p.ab = (p.ab or 0) - d; C.postMale() end)
        for i = 1, ZEIGE do local z = CreateFrame("Button", nil, p); p.z[i] = z; z:SetSize(336, 34); z:SetPoint("TOPLEFT", 12, 4 - i * 36); z:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD"); z.kopf = K.schrift(z, "GameFontHighlightSmall", { 1, 1, 1 }); z.kopf:SetPoint("TOPLEFT", 4, -3); z.text = K.schrift(z, "GameFontHighlight", { 0.96, 0.92, 0.84 }); z.text:SetPoint("TOPLEFT", 4, -17); z.text:SetWidth(328); z.text:SetJustifyH("LEFT"); z.text:SetWordWrap(false)
            z:SetScript("OnClick", function(s) if s.m then p:Hide(); C.antworte(s.m) end end); z:SetScript("OnLeave", function() GameTooltip:Hide() end); z:SetScript("OnEnter", function(s) if not s.m then return end GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:AddLine((s.m.von:gsub("%-[^%-]*$", "")), 1, 0.82, 0); GameTooltip:AddLine(s.m.text, 1, 1, 1, true); GameTooltip:AddLine("Klick: antworten (" .. s.m.wo .. ")", 0.25, 1, 0.25); GameTooltip:Show() end) end end
    if p:IsShown() then p:Hide() return end p.ab = 0; C.postMale(); p:ClearAllPoints(); p:SetPoint("BOTTOMLEFT", C.reihe or anker or UIParent, "TOPLEFT", 0, 10); p:Show()
end
function C.antworte(m)   -- aus der Inbox: im Kanal der Nachricht, sonst fluestern. Abgeschickt wird mit Enter
    local e = box(); if not e then return end local tippt = offen(e); C.richte(e, m.von, m.weg); local U = ChatFrameUtil or {}; if not tippt and U.ActivateChat then U.ActivateChat(e) end e:UpdateHeader(); C.leiste()
end
SLASH_MICHIKUSAPOST1 = "/nachrichten"; SlashCmdList.MICHIKUSAPOST = function() C.postAuf() end
local function wahl()   -- Rechtsklick: welche Knoepfe?
    local m = C.wahlfenster
    if not m then
        m = CreateFrame("Frame", "MichikusaChatWahl", UIParent, "BackdropTemplate"); K.rand(m); m:SetSize(230, 88 + #C.WEGE * 26); m:SetFrameStrata("DIALOG"); m:EnableMouse(true); C.wahlfenster = m; m:Hide(); if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "MichikusaChatWahl" end
        local t = K.schrift(m, "GameFontNormal", K.GOLD); t:SetPoint("TOPLEFT", 18, -16); t:SetText("Welche Knöpfe zeigen?"); m.h = {}; m.post = K.goldknopf(m, "Nachrichten an dich", 190, 24, function() m:Hide(); C.postAuf() end); m.post:SetPoint("BOTTOMLEFT", 18, 14)
        for i, w in ipairs(C.WEGE) do local h = CreateFrame("CheckButton", nil, m, "UICheckButtonTemplate"); h:SetSize(24, 24); h:SetPoint("TOPLEFT", 16, -12 - i * 26); local s = K.schrift(m, "GameFontHighlight", { 0.96, 0.92, 0.84 }); s:SetPoint("LEFT", h, "RIGHT", 6, 0); s:SetText(w[2]); h:SetScript("OnClick", function(b) local d = C.db(); d.wege = d.wege or {}; d.wege[w[1]] = b:GetChecked() and true or false; C.leiste() end); m.h[i] = h end
    end
    if m:IsShown() then m:Hide() return end
    for i, w in ipairs(C.WEGE) do m.h[i]:SetChecked(gewollt(w)) end m:ClearAllPoints(); m:SetPoint("BOTTOMLEFT", leiste, "TOPLEFT", 0, 10); m:Show()
end
C.wahl = wahl
local function wortFarbe(w) local c = w.an and (w.weg and { r = 0.55, g = 0.55, b = 0.55 } or w.klasse and RAID_CLASS_COLORS and RAID_CLASS_COLORS[w.klasse]) or ChatTypeInfo and ChatTypeInfo[w[5]] or { r = 1, g = 1, b = 1 }; return c end
local function zahlText(n) return n and n > 0 and " |cffff8c66" .. (n > 9 and "9+" or n) .. "|r" or "" end
function C.klappeNeu(n)   -- die offene Namensliste folgt der Gruppe: wer geht, verschwindet; ist niemand mehr da, schliesst sie
    if not (C.klappe and C.klappe:IsShown()) then return end if n == 0 then C.klappe:Hide() else C.klappen(true) end
end
function C.klappen(neu)   -- zu wenig Platz in der Reihe: die Namen klappen ueber dem Knopf auf, nach oben, damit unten nichts verdeckt wird
    local k = C.klappe
    if not k then k = CreateFrame("Frame", "MichikusaChatFluestern", UIParent, "BackdropTemplate"); C.klappe = k; k:SetFrameStrata("DIALOG"); k:EnableMouse(true); k.z = {}; k:SetBackdrop({ bgFile = WEISS, edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 11, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); k:SetBackdropColor(0.07, 0.055, 0.045, 0.95); k:SetBackdropBorderColor(0.75, 0.60, 0.30, 1); k:Hide() end
    if k:IsShown() and not neu then k:Hide() return end
    local l, br = C.leute(), 90; for i, w in ipairs(l) do local z = k.z[i]
        if not z then z = CreateFrame("Button", nil, k); z:SetHeight(20); z:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 20); z:SetPoint("RIGHT", -4, 0); z:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD"); z.t = z:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); z.t:SetPoint("LEFT", 6, 0); z:SetScript("OnClick", function(s) C.schreibe(s.w) end); k.z[i] = z end
        z.w = w; local c = wortFarbe(w); z.t:SetText(w.an .. (w.weg and ", offline" or "") .. zahlText(C.neues[w[1]])); z.t:SetTextColor(c.r, c.g, c.b); br = math.max(br, (z.t:GetStringWidth() or 60) + 22); z:Show() end
    for i = #l + 1, #k.z do k.z[i]:Hide() end
    if #l == 0 then k:Hide() return end k:SetSize(br, #l * 20 + 8); k:ClearAllPoints(); k:SetPoint("BOTTOMLEFT", leiste, "TOPLEFT", 0, 4); k:Show()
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
    if offen(e) then local a = aktuell(e); if a == "ANTWORT" then C.warAntwort = rein(e.GetTellTarget and e:GetTellTarget()) or true elseif C.warAntwort then C.gelesen(type(C.warAntwort) == "string" and C.warAntwort or nil); C.warAntwort = nil end end   -- aus dem Gespraech in einen anderen Kanal gewechselt, zum Beispiel mit /s
    local S, auf, jetzt = STIL[C.stil()], false, nil; if offen(e) then jetzt = aktuell(e) end
    local x, i, zeige = 0, 0, {}; local leute = C.leute(); local ziel, zielWeg = antwortZiel(); if zielWeg and zielWeg[1] ~= "WHISPER" then ziel = nil end
    for _, w in ipairs(C.WEGE) do if gewollt(w) and K.sicher(w[6]) == true and not (w[1] == "ANTWORT" and ziel and istDabei(ziel)) then zeige[#zeige + 1] = w end end   -- Antworten bleibt fuer alle, die keinen eigenen Knopf haben
    AUFKLAPP.summe = 0; for _, w in ipairs(leute) do AUFKLAPP.summe = AUFKLAPP.summe + (C.neues[w[1]] or 0) end C.neues.FLUESTERN = AUFKLAPP.summe > 0 and AUFKLAPP.summe or nil
    local werben, zwei, rest = nil, {}, 0; for n = #zeige, 1, -1 do if zeige[n].eigen then werben = table.remove(zeige, n) end end
    local platz = (e:GetWidth() or 460) - 10; local rand, gr, klein = 16, nil, {}   -- klein[Kennung]: dieser Knopf zeigt nur sein Kuerzel
    leiste.mass = leiste.mass or leiste:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); leiste.mass:Hide(); local sa, sg, su = leiste.mass:GetFont(); if not leiste.schrift then leiste.schrift = { sa, sg, su or "" } end sa, sg, su = leiste.schrift[1], leiste.schrift[2], leiste.schrift[3]; gr = sg
    local function stufe(r, minus) rand, gr = r, math.max(8, (sg or 10) - minus); if sa then leiste.mass:SetFont(sa, gr, su) end end stufe(16, 0)
    local function name(w, k) if k then return w[3] end local q = w.kanal and C.kanal(w[1]); if w[1] == "ANTWORT" then local z = antwortZiel(); local v = z and (z:gsub("%-.*$", "")):match("^(%S+)"); if v then return "Antworten: " .. kuerze(v, 10) .. (#C.wartet > 1 and " +" .. (#C.wartet - 1) or "") end end return q and kanalwort(q) or w[2] end
    local function breit(w) local k = klein[w[1]]; local neu = not k and not w.kanal and w[1] ~= "ANTWORT" and C.neues[w[1]]; leiste.mass:SetText(name(w, k) .. (neu and " " .. (neu > 9 and "9+" or neu) or "")); return math.max(k and 20 or 28, math.ceil((leiste.mass:GetStringWidth() or 20) + (k and 10 or rand))) + (w[1] == "ANTWORT" and 14 or 0) end
    local function summe() local s = -3; for _, w in ipairs(zeige) do s = s + breit(w) + 3 end return s end
    -- Zweite Reihe: "Werben" steht dort links unter "Sagen", dahinter alles, was oben keinen Platz mehr hat. Gibt es darunter keinen Platz, kommt es ans Ende der ersten
    rest = K.sicher(C.darunter, e) or 0; local function hinab(l, w) for n, x in ipairs(l) do if x == w then table.remove(l, n) end end zwei[#zwei + 1] = w; rest = rest - breit(w) - 3 end
    if werben then if breit(werben) <= rest then hinab({}, werben) else zeige[#zeige + 1] = werben end end
    local function auslagern(l, neu) for _, k in ipairs({ "ZWEI", "GEBIET", "ANTWORT", "GUILD", "INSTANCE_CHAT", "RAID" }) do if summe() > platz then for _, w in ipairs(l) do if w[1] == k and breit(w) <= rest then hinab(l, w); if neu then neu() end break end end end end end
    if #leute > 0 then   -- Mitspieler hinter Gruppe einreihen; passt es auch mit engen Raendern nicht, ein Knopf zum Aufklappen
        local ohne, wo = zeige, 1; for n, w in ipairs(zeige) do if w[1] == "SAY" or w[1] == "PARTY" or w[1] == "INSTANCE_CHAT" then wo = n + 1 end end
        local function mit(l) zeige = {}; for n, w in ipairs(ohne) do if n == wo then for _, q in ipairs(l) do zeige[#zeige + 1] = q end end zeige[#zeige + 1] = w end if wo > #ohne then for _, q in ipairs(l) do zeige[#zeige + 1] = q end end end
        mit(leute); auslagern(ohne, function() for n, w in ipairs(ohne) do if w[1] == "SAY" or w[1] == "PARTY" or w[1] == "INSTANCE_CHAT" then wo = n + 1 end end mit(leute) end); local function kanaele(k) for _, w in ipairs(zeige) do if w.kanal then klein[w[1]] = k end end end
        -- Die Namen der Gruppe gehen vor (31.12.2026): erst enger, dann "Antworten" und Kanaele kurz, dann kleiner, dann ganz ohne sie, dann gekuerzte Namen. Aufklappen nur, wenn alles nichts hilft
        local function ohneArt(f) for n = #ohne, 1, -1 do if f(ohne[n]) then table.remove(ohne, n); if n < wo then wo = wo - 1 end end end mit(leute) end
        for _, s in ipairs({ { 8, 0 }, { 8, 0, true }, { 8, 0, true, true }, { 8, 1, true, true }, { 5, 1, true, true }, { 4, 2, true, true } }) do if summe() > platz then stufe(s[1], s[2]); klein.ANTWORT = s[3]; kanaele(s[4]) end end   -- Hoehe und Breite der Reihe bleiben
        if summe() > platz then ohneArt(function(w) return w[1] == "ANTWORT" end) end
        if summe() > platz then ohneArt(function(w) return w.kanal end) end
        if summe() > platz then for _, w in ipairs(leute) do klein[w[1]] = true end end
        if summe() > platz then mit({ AUFKLAPP }); klein = {}; stufe(16, 0) end
    else auslagern(zeige) end
    C.klappeNeu(#leute)
    -- Ganze Woerter, solange es irgend geht: erst engere Raender, dann einzeln kuerzen, hinten zuerst; Sagen, Gruppe und Gilde zuletzt. Haengt nicht davon ab, ob gerade getippt wird
    if summe() > platz and rand > 8 then rand = 8 end
    for _, v in ipairs({ false, true }) do for n = #zeige, 1, -1 do local k = zeige[n][1]; if summe() > platz and (v or k ~= "SAY" and k ~= "PARTY" and k ~= "GUILD" and k ~= "RAID") then klein[k] = true end end end
    while #zeige > 1 and summe() > platz do table.remove(zeige) end   -- sehr schmal: die Kanaele hinten fallen weg, getippt gehen sie weiter
    if #zwei > 1 then local rang = {}; for n, w in ipairs(C.WEGE) do rang[w] = w.eigen and 0 or n end table.sort(zwei, function(p, q) return rang[p] < rang[q] end) end
    local breite1 = 0; for reiheNr, l in ipairs({ zeige, zwei }) do x = 0; for _, w in ipairs(l) do
        do
            i = i + 1; local b = leiste.k[i]
            if not b then b = CreateFrame("Button", nil, leiste); b:SetHeight(20); b.f = b:CreateTexture(nil, "BACKGROUND"); b.f:SetAllPoints(); b.u = b:CreateTexture(nil, "BORDER"); b.u:SetHeight(2); b.u:SetPoint("BOTTOMLEFT", 3, 0); b.u:SetPoint("BOTTOMRIGHT", -3, 0); b.t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.t:SetPoint("CENTER", 0, 1)
                b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:SetScript("OnClick", function(s, taste) if s.w.eigen then if taste == "RightButton" then K.werben.aendern() else K.werben.klick() end elseif taste == "RightButton" and s.w[1] == "ANTWORT" then C.postAuf(s) elseif taste == "RightButton" then wahl() elseif s.w == AUFKLAPP then C.klappen() else if s.w[1] == "SAY" then C.gelesen() end C.schreibe(s.w) end end)
                b:SetScript("OnEnter", function(s) s.f:SetAlpha(1); GameTooltip:SetOwner(s, "ANCHOR_TOP"); if s.w.eigen then GameTooltip:AddLine("Für die Gilde werben", 1, 0.82, 0); GameTooltip:AddLine("Legt den fertigen Text in den Kanal Allgemein. Abschicken tust du selbst mit Enter.", 1, 1, 1, true); GameTooltip:AddLine("|cffffd166Rechtsklick:|r Text ändern oder Knopf ausblenden", 1, 1, 1); GameTooltip:Show() return end local q = s.w.kanal and C.kanal(s.w[1]); GameTooltip:AddLine(q and ("Kanal %d: %s"):format(q.nr, q.name:gsub("^%d+%.%s*", "")) or s.w.an and "Flüstern an " .. s.w.an .. (s.w.weg and ", gerade offline" or "") or s.w == AUFKLAPP and "Wem aus der Gruppe?" or s.w[1] == "ANTWORT" and "Antworten: " .. (antwortZiel() or "") or s.w[2] .. " schreiben", 1, 0.82, 0); if q then GameTooltip:AddLine("Oder /" .. q.nr .. " tippen, wie gewohnt.", 0.8, 0.8, 0.8) end; GameTooltip:AddLine("|cffffd166Rechtsklick:|r Knöpfe wählen", 1, 1, 1); GameTooltip:Show() end); b:SetScript("OnLeave", function(s) s.f:SetAlpha(s.w[1] == s.jetzt and 1 or 0.75); GameTooltip:Hide() end); leiste.k[i] = b end
            b.w, b.jetzt = w, jetzt; if sa and b.gr ~= gr then b.gr = gr; b.t:SetFont(sa, gr, su) end local c = wortFarbe(w); local neu = not w.kanal and w[1] ~= "ANTWORT" and C.neues[w[1]]
            if w[1] == "ANTWORT" and not b.zu then b.zu = CreateFrame("Button", nil, b); b.zu:SetSize(14, 18); b.zu:SetPoint("RIGHT", -2, 0); b.zu.t = b.zu:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.zu.t:SetPoint("CENTER", 0, 1); b.zu.t:SetText("x"); b.zu.t:SetTextColor(0.75, 0.70, 0.60); b.zu:SetScript("OnClick", function() C.gelesen(); C.leiste() end); b.zu:SetScript("OnEnter", function(z) z.t:SetTextColor(1, 0.82, 0.2) end); b.zu:SetScript("OnLeave", function(z) z.t:SetTextColor(0.75, 0.70, 0.60) end) end
            if b.zu then b.zu:SetShown(w[1] == "ANTWORT") end b.t:SetPoint("CENTER", w[1] == "ANTWORT" and -7 or 0, 1)
            if w[1] == "ANTWORT" and C.blinkt and C.blinkt > GetTime() and b.CreateAnimationGroup then C.blinkt = nil; if not b.blitz then b.blitz = b:CreateAnimationGroup(); if b.blitz then b.blitz:SetLooping("BOUNCE"); local a = b.blitz:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.45); a:SetDuration(0.5) end end if b.blitz then b.blitz:Play(); C_Timer.After(3, function() b.blitz:Stop() end) end end
            b.t:SetText(name(w, klein[w[1]]) .. (neu and not klein[w[1]] and " |cffff8c66" .. (neu > 9 and "9+" or neu) .. "|r" or "")); b.t:SetTextColor(c.r, c.g, c.b)
            local br = breit(w); b:SetWidth(br); b:ClearAllPoints(); b:SetPoint("LEFT", leiste, "LEFT", x, reiheNr == 2 and -22 or 0); x = x + br + 3
            local h = w[1] == jetzt; b.f:SetColorTexture(S.grund[1] + (h and 0.16 or 0.03), S.grund[2] + (h and 0.13 or 0.03), S.grund[3] + (h and 0.08 or 0.03), math.min(0.95, S.grund[4] + 0.15)); b.f:SetAlpha(h and 1 or 0.75); b.u:SetShown(h); b.u:SetColorTexture(c.r, c.g, c.b, 1); b:Show()
        end
    end if reiheNr == 1 then breite1 = x end end
    x = breite1; leiste.zwei = #zwei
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
    local e = f.editBox; if e and e.UpdateHeader then hooksecurefunc(e, "UpdateHeader", anrede); e:HookScript("OnSizeChanged", function() if C.war then C.leiste() end end); e:HookScript("OnTextChanged", C.voll); e:HookScript("OnHide", C.voll); e:HookScript("OnEditFocusGained", function() C.leiste() end); e:HookScript("OnEditFocusLost", function() C.leiste() end); e:HookScript("OnShow", function() C.leiste() end); e:HookScript("OnHide", function() C.leiste() end) end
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

local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "GROUP_LEFT", "GROUP_JOINED", "PLAYER_GUILD_UPDATE", "CHANNEL_UI_UPDATE", "CHAT_MSG_CHANNEL_NOTICE", "ZONE_CHANGED_NEW_AREA", "UPDATE_CHAT_COLOR", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_GUILD", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_CHANNEL", "CHAT_MSG_OFFICER", "UNIT_CONNECTION", "UNIT_NAME_UPDATE" }) do pcall(e.RegisterEvent, e, n) end
local ZAEHLT = { CHAT_MSG_PARTY = "PARTY", CHAT_MSG_PARTY_LEADER = "PARTY", CHAT_MSG_RAID = "RAID", CHAT_MSG_RAID_LEADER = "RAID", CHAT_MSG_INSTANCE_CHAT = "INSTANCE_CHAT", CHAT_MSG_GUILD = "GUILD", CHAT_MSG_WHISPER = "ANTWORT" }
local WO = { SAY = "Sagen", YELL = "Schreien", PARTY = "Gruppe", PARTY_LEADER = "Gruppe", RAID = "Schlachtzug", RAID_LEADER = "Schlachtzug", INSTANCE_CHAT = "Instanz", GUILD = "Gilde", OFFICER = "Offiziere", CHANNEL = "Kanal" }
local ZURUECK = { YELL = "SAY", PARTY_LEADER = "PARTY", RAID_LEADER = "RAID" }
function C.nachricht(ev, text, von, ...)   -- Fluestern und Erwaehnungen in die Inbox; Erwaehnungen auch als "Antworten" in die Leiste
    text, von = rein(text), rein(von); if type(text) ~= "string" or type(von) ~= "string" or von == "" then return end local art = ev:match("^CHAT_MSG_(.+)$"); local name = P.netz and P.netz.name and P.netz.name(von) or von; if name == P.ich() then return end
    if art == "WHISPER" then C.merke(von, text, "Flüstern", { "WHISPER" }) return end if not WO[art] or not C.wert("erwaehnt") or not C.erwaehnt(text) then return end
    local nr, kanal = rein((select(6, ...))), rein((select(7, ...))); local weg = { ZURUECK[art] or art, art == "CHANNEL" and tonumber(nr) or nil }; C.merke(von, text, art == "CHANNEL" and type(kanal) == "string" and kanal:match("^(.-)%s+%-") or art == "CHANNEL" and type(kanal) == "string" and kanal ~= "" and kanal or WO[art], weg); C.meldung(von, weg); C.leiste()
end
e:SetScript("OnEvent", function(_, ev, text_, von, ...)
    if C.an() and ev:find("^CHAT_MSG_") and ev ~= "CHAT_MSG_WHISPER_INFORM" and ev ~= "CHAT_MSG_CHANNEL_NOTICE" then K.sicher(C.nachricht, ev, text_, von, ...) end
    if ev == "CHAT_MSG_SAY" or ev == "CHAT_MSG_YELL" or ev == "CHAT_MSG_CHANNEL" or ev == "CHAT_MSG_OFFICER" then return end
    if ev == "PLAYER_LOGIN" then
        C_Timer.After(2, C.anwenden)
    elseif ZAEHLT[ev] then
        if C.an() then local n = type(rein(von)) == "string" and P.netz and P.netz.name(rein(von)) or nil; if n ~= P.ich() then local k = ZAEHLT[ev]
            if k == "ANTWORT" and not (n and istDabei(n)) then if type(rein(von)) == "string" then C.meldung(rein(von)); C.leiste() end
            elseif not drauf then if k == "ANTWORT" then k = "WER:" .. n end C.neues[k] = (C.neues[k] or 0) + 1; C.leiste() end end end
    elseif ev == "CHAT_MSG_WHISPER_INFORM" then if type(rein(von)) == "string" and C.gelesen(rein(von)) then C.leiste() end local n = type(rein(von)) == "string" and P.netz and P.netz.name(rein(von)); if n and C.neues["WER:" .. n] then C.neues["WER:" .. n] = nil; C.leiste() end   -- geantwortet
    elseif C.war or ev == "PLAYER_ENTERING_WORLD" then C_Timer.After(0.5, C.leiste); if ev == "GROUP_ROSTER_UPDATE" or ev == "GROUP_LEFT" or ev == "PLAYER_ENTERING_WORLD" then C_Timer.After(3, C.leiste) end end   -- ein zweites Mal: direkt nach dem Ereignis kennt das Spiel die neue Gruppe manchmal noch nicht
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
haken("Schreiben", "erwaehnt", "Melden, wenn dich jemand nennt", "Steht dein Name im Chat, erscheint unten „Antworten“. Kein Ton, kein Fenster.")
zeile({ art = "schalter", g = "Übersicht", t = "Meldungen anderer Addons auf Deutsch", s = "Zum Beispiel von ForeverXP Bar. Nachrichten von Spielern bleiben unverändert.", nur = an, mehr = "englisch uebersetzen", get = function() return K.fremdtext.an() end, set = function(w) MichikusaDB.fremdEnglisch = not w or nil; C.anwenden() end, werk = function() MichikusaDB.fremdEnglisch = nil end })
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
