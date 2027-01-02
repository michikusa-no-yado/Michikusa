-- Michikusa: Taschen. Das Spiel kann schon: alle Taschen in EINEM Fenster (Einstellung combinedBags), Suche und Sortieren per Knopf.
-- Wir bauen das nicht nach, sondern schalten es ein und legen unsere Leiste mit Kategorien dazu.
-- Die Plaetze bleiben die Knoepfe des Spiels: nichts wird angefasst, bewegt oder benutzt. Den Pfeil "besser fuer mich" malt der Berater dort ohnehin.
local K = MichikusaKern
local P, Q, Z = K.planer, K.quest, K.zusatz
local rein = P.rein
local T = {}
K.taschen = T
T.ART = { { "alle", "Alles" }, { "besser", "Besser" }, { "kleidung", "Ausrüstung" }, { "verbrauch", "Verbrauch" }, { "handwerk", "Handwerk" }, { "quest", "Quests" }, { "grau", "Plunder" } }
local function info(b, s)
    local i = K.sicher(C_Container.GetContainerItemInfo, b, s); if type(i) ~= "table" or not rein(i.itemID) then return end
    local q = K.sicher(C_Container.GetContainerItemQuestInfo, b, s)
    return { id = rein(i.itemID), n = tonumber(rein(i.stackCount)) or 1, guete = tonumber(rein(i.quality)) or 1, link = rein(i.hyperlink), quest = type(q) == "table" and (rein(q.isQuestItem) == true or rein(q.questID) ~= nil) or false }
end
function T.art(i)   -- genau eine Kategorie je Gegenstand; Questsachen und Startgegenstaende zuerst, damit sie nie als Plunder gelten
    local klasse = tonumber(rein(select(6, (C_Item.GetItemInfoInstant or GetItemInfoInstant)(i.id))))
    if i.quest or klasse == 12 or klasse == 13 or Q.nochGebraucht(i.id) then return "quest" end
    if i.guete == 0 then return "grau" end
    if klasse == 2 or klasse == 4 or klasse == 1 or klasse == 11 then return "kleidung" elseif klasse == 7 or klasse == 9 or klasse == 5 or klasse == 3 then return "handwerk" end
    return "verbrauch"
end
function T.besser(i) return K.besser(i.id) == true end
function T.passt(i, wahl) if wahl == "alle" then return true elseif wahl == "besser" then return T.besser(i) end return T.art(i) == wahl end
function T.zaehle()
    local r = { frei = 0, platz = 0, geld = 0 }; for _, a in ipairs(T.ART) do r[a[1]] = 0 end
    for b = 0, 4 do for s = 1, tonumber(rein(C_Container.GetContainerNumSlots(b))) or 0 do
        r.platz = r.platz + 1; local i = info(b, s)
        if not i then r.frei = r.frei + 1 else
            r.alle = r.alle + 1; local a = T.art(i); r[a] = r[a] + 1; if T.besser(i) then r.besser = r.besser + 1 end
            if a == "grau" then r.geld = r.geld + (tonumber(rein(select(11, (C_Item.GetItemInfo or GetItemInfo)(i.link or i.id)))) or 0) * i.n end
        end
    end end
    return r
end
local leiste, wahl, schleier = nil, "alle", {}
T.schleier = schleier
local function knoepfe() local r = {}; local f = ContainerFrameCombinedBags; if f and f:IsShown() and f.EnumerateValidItems then for _, k in f:EnumerateValidItems() do r[#r + 1] = k end end return r end
function T.male()
    if not leiste then return end
    local fenster = ContainerFrameCombinedBags; local da = Z.an("taschen") and fenster ~= nil and fenster:IsShown() == true; leiste:SetShown(da)
    for _, s in pairs(schleier) do s:Hide() end if not da then return end
    local z = T.zaehle(); if wahl ~= "alle" and z[wahl] == 0 then wahl = "alle" end
    for _, a in ipairs(T.ART) do local k = leiste.k[a[1]]; k:SetText(a[2] .. (a[1] ~= "alle" and z[a[1]] > 0 and " " .. z[a[1]] or "")); k:SetAlpha(a[1] == wahl and 1 or 0.65); k:SetEnabled(a[1] == "alle" or z[a[1]] > 0) end
    leiste.t:SetText(("%d von %d Plätzen frei"):format(z.frei, z.platz) .. (z.geld > 0 and "   Plunder: " .. C_CurrencyInfo.GetCoinTextureString(z.geld) or ""))
    if wahl == "alle" then return end
    for n, k in ipairs(knoepfe()) do
        local i = info(k:GetBagID(), k:GetID())
        if i and not T.passt(i, wahl) then
            local s = schleier[n]; if not s then s = CreateFrame("Frame", nil, leiste); s:EnableMouse(false); s.t = s:CreateTexture(nil, "OVERLAY"); s.t:SetAllPoints(); s.t:SetColorTexture(0, 0, 0, 0.74); schleier[n] = s end
            s:SetFrameStrata("HIGH"); s:ClearAllPoints(); s:SetAllPoints(k); s:Show()
        end
    end
end
local function baue()
    leiste = CreateFrame("Frame", "MichikusaTaschen", UIParent, "BackdropTemplate"); K.rand(leiste); leiste:SetSize(356, 104); leiste:SetFrameStrata("MEDIUM"); leiste:EnableMouse(true); leiste.k = {}
    if ContainerFrameCombinedBags then leiste:SetPoint("BOTTOMRIGHT", ContainerFrameCombinedBags, "TOPRIGHT", 0, 2) else leiste:SetPoint("CENTER") end
    for n, a in ipairs(T.ART) do
        local k = K.knopf(leiste, a[2], ({ 80, 110, 128, 90, 90, 68, 70 })[n], 20, function() T.wahl(a[1]) end)
        k:SetPoint("TOPLEFT", ({ 16, 98, 210, 16, 108, 200, 270 })[n], n <= 3 and -16 or -39); leiste.k[a[1]] = k
    end
    leiste.t = K.schrift(leiste, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); leiste.t:SetPoint("BOTTOMLEFT", 18, 18); leiste:Hide()
    if ContainerFrameCombinedBags then ContainerFrameCombinedBags:HookScript("OnShow", function() wahl = "alle"; C_Timer.After(0, function() K.sicher(T.male) end) end); ContainerFrameCombinedBags:HookScript("OnHide", function() K.sicher(T.male) end) end
end
function T.wahl(w) if w then wahl = w; T.male() end return wahl end
function T.anwenden()
    local d = Z.db()
    if Z.an("taschen") then
        if d.taschenVorher == nil then d.taschenVorher = GetCVar("combinedBags") or "0" end
        if GetCVar("combinedBags") ~= "1" and not InCombatLockdown() then SetCVar("combinedBags", "1") end
        if not leiste then baue() end
    elseif d.taschenVorher ~= nil and d.taschen ~= true and not InCombatLockdown() then SetCVar("combinedBags", d.taschenVorher); d.taschenVorher = nil end   -- wieder wie vorher
    T.male()
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "BAG_UPDATE_DELAYED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev) if ev == "PLAYER_LOGIN" then if Z.an("taschen") then T.anwenden() end elseif leiste and leiste:IsShown() then K.sicher(T.male) end end)
;(function(...)   -- Kern/TaschenDaten.lua
-- Erzeugt von taschen_bauen.py aus den Spieldaten 1.60.1.71619, nicht von Hand aendern. Nummer = { Plaetze, noetige Stufe, bindet beim Anlegen }
MichikusaKern.TASCHEN = { [184] = { 6, 0, 0 }, [804] = { 10, 0, 0 }, [805] = { 6, 0, 0 }, [806] = { 8, 0, 0 }, [828] = { 6, 0, 0 }, [855] = { 8, 0, 0 }, [856] = { 8, 0, 0 }, [857] = { 10, 0, 0 }, [918] = { 10, 0, 0 }, [930] = { 10, 0, 0 }, [931] = { 10, 0, 0 }, [933] = { 10, 0, 0 }, [965] = { 8, 0, 0 }, [1014] = { 10, 0, 0 }, [1470] = { 10, 0, 0 }, [1537] = { 8, 0, 0 }, [1623] = { 12, 0, 0 }, [1652] = { 12, 0, 0 }, [1685] = { 14, 0, 0 }, [1724] = { 10, 0, 0 }, [1725] = { 12, 0, 0 }, [1729] = { 10, 0, 0 }, [1977] = { 20, 0, 0 }, [2082] = { 8, 0, 0 }, [2115] = { 6, 0, 0 }, [2657] = { 8, 0, 0 }, [3233] = { 8, 0, 0 }, [3298] = { 8, 0, 0 }, [3343] = { 8, 0, 0 }, [3352] = { 10, 0, 0 }, [3568] = { 8, 0, 0 }, [3762] = { 12, 0, 0 }, [3914] = { 14, 0, 0 }, [4238] = { 6, 0, 0 }, [4240] = { 8, 0, 0 }, [4241] = { 10, 0, 0 }, [4245] = { 10, 0, 0 }, [4496] = { 6, 0, 0 }, [4497] = { 10, 0, 0 }, [4498] = { 8, 0, 0 }, [4499] = { 12, 0, 0 }, [4500] = { 16, 0, 0 }, [4501] = { 16, 0, 0 }, [4930] = { 6, 0, 0 }, [4957] = { 6, 0, 0 }, [4981] = { 12, 0, 0 }, [5081] = { 6, 0, 0 }, [5571] = { 6, 0, 0 }, [5572] = { 6, 0, 0 }, [5573] = { 8, 0, 0 }, [5574] = { 8, 0, 0 }, [5575] = { 10, 0, 0 }, [5576] = { 10, 0, 0 }, [5603] = { 8, 0, 0 }, [5762] = { 8, 0, 0 }, [5763] = { 10, 0, 0 }, [5764] = { 12, 0, 0 }, [5765] = { 12, 0, 0 }, [6754] = { 8, 0, 0 }, [6756] = { 6, 0, 0 }, [9587] = { 14, 0, 0 }, [10050] = { 12, 0, 0 }, [10051] = { 14, 0, 0 }, [10683] = { 16, 0, 0 }, [10959] = { 16, 0, 0 }, [11324] = { 14, 0, 0 }, [11845] = { 6, 0, 0 }, [13330] = { 18, 1, 0 }, [14046] = { 14, 0, 0 }, [14155] = { 18, 0, 0 }, [14156] = { 20, 0, 1 }, [16057] = { 12, 0, 0 }, [17966] = { 18, 0, 0 }, [19291] = { 14, 0, 0 }, [19914] = { 18, 0, 0 }, [20400] = { 16, 0, 0 }, [22233] = { 16, 0, 0 }, [22679] = { 18, 0, 0 }, [23162] = { 98, 1, 0 }, [221498] = { 12, 0, 0 }, [227844] = { 18, 0, 0 }, [239147] = { 24, 1, 1 }, [239148] = { 30, 1, 1 }, [253391] = { 32, 0, 0 }, [253664] = { 6, 0, 1 }, [253667] = { 8, 0, 1 }, [253973] = { 10, 0, 1 }, [254035] = { 12, 0, 1 }, [254079] = { 14, 0, 1 }, [254133] = { 18, 0, 1 }, [254139] = { 20, 0, 1 }, [256935] = { 6, 0, 0 }, [260307] = { 18, 0, 0 }, [262801] = { 18, 0, 0 }, [269504] = { 14, 0, 0 }, [270017] = { 10, 0, 0 }, [276891] = { 12, 0, 0 }, [276892] = { 10, 0, 0 }, [277200] = { 6, 0, 0 }, [277332] = { 8, 0, 0 }, [277715] = { 6, 0, 1 }, [277845] = { 40, 1, 0 }, [277977] = { 6, 0, 0 }, [279936] = { 6, 0, 0 }, [279939] = { 6, 0, 0 }, [280088] = { 6, 0, 0 }, [282015] = { 6, 0, 0 }, [282016] = { 8, 0, 0 }, [282017] = { 10, 0, 0 }, [282286] = { 6, 0, 0 }, [287971] = { 8, 1, 0 }, [294110] = { 22, 0, 0 } }

end)(...)
;(function(...)   -- Kern/Taschentausch.lua
-- Michikusa: Tasche tauschen mit einem Klick und Ueberblick je Tasche (Wunsch vom 31.12.2026). Eine groessere Tasche im Gepaeck laesst sich von Hand schlecht anlegen, wenn die Ansicht alles gruppiert:
-- Man sieht nicht, was in welcher Tasche liegt. Hier sagt ein Satz, was sich lohnt, ein Klick erledigt es, und eine eigene Ansicht zeigt jede Tasche einzeln. Unabhaengig von jedem Taschen-Addon.
-- Regeln: nie ohne Klick, nie im Kampf, nichts verkaufen oder loeschen, nur normale Taschen. Jeder Schritt wartet, bis das Spiel ihn bestaetigt hat, und prueft vorher, ob noch alles so liegt wie gedacht.
-- Am einfachsten (Wunsch vom selben Abend): die neue Tasche auf den Platz der alten ziehen, wie man in WoW alles wechselt. Das Spiel lehnt das ab, solange in der alten etwas liegt. Wir sehen nur
-- zu (hooksecurefunc auf PutItemInBag, daran haengen die Taschenleiste des Spiels UND die Taschenplaetze von Baganator) und raeumen danach um. An fremden Knoepfen wird nichts veraendert.
-- Erst der direkte Tausch (ob dieses Spiel eine volle Tasche annimmt, zeigt sich dabei und wird gemerkt), sonst wird die alte Tasche vorher leer geraeumt.
local K = MichikusaKern
local G, rein = K.ratgeber, K.planer.rein
local T = {}
K.taschentausch = T
local function db() MichikusaDB.taschentausch = MichikusaDB.taschentausch or {}; return MichikusaDB.taschentausch end
function T.an() return not (MichikusaDB and MichikusaDB.taschentausch and MichikusaDB.taschentausch.aus) end
local C = C_Container
local function zahl(v) return tonumber(rein(v)) end
local function inv(b) return C.ContainerIDToInventoryID and zahl(K.sicher(C.ContainerIDToInventoryID, b)) or 30 + b end
local function sache(b, s) local i = K.sicher(C.GetContainerItemInfo, b, s); if type(i) ~= "table" or not rein(i.itemID) then return end return { id = rein(i.itemID), n = zahl(i.stackCount) or 1, zu = rein(i.isLocked) == true, link = rein(i.hyperlink), bild = rein(i.iconFileID), gebunden = rein(i.isBound) == true } end
local function normal(id) local d = id and K.TASCHEN[id]; if not d then return end local ok, _, _, _, _, _, kl, ut = pcall(C_Item.GetItemInfoInstant, id); if ok and kl == 1 and ut == 0 then return d end end
local function name(id, link) local n = link and link:match("%[(.-)%]"); n = n or rein(K.sicher(C_Item.GetItemNameByID or C_Item.GetItemInfo, id)); return type(n) == "string" and n ~= "" and n or "Tasche" end
T.name = name
function T.lies()   -- alle Taschen: Platz fuer Platz, dazu ob normal
    local r = {}
    for b = 0, 4 do local n = zahl(K.sicher(C.GetContainerNumSlots, b)) or 0; local id = b > 0 and rein(K.sicher(GetInventoryItemID, "player", inv(b))) or nil
        local t = { b = b, platz = n, id = id, normal = b == 0 or normal(id) ~= nil, leer = b > 0 and not id, belegt = 0, da = {} }; t.name = b == 0 and "Rucksack" or id and name(id, rein(K.sicher(GetInventoryItemLink, "player", inv(b)))) or "Freier Taschenplatz"
        for s = 1, n do local x = sache(b, s); if x then t.da[s] = x; t.belegt = t.belegt + 1 end end r[b] = t end return r
end
-- Was lohnt sich? Die groesste passende Tasche im Gepaeck gegen die kleinste normale angelegte; ein freier Taschenplatz geht vor
function T.vorschlag(r)
    r = r or T.lies(); local st = UnitLevel("player") or 1; local neu, alt
    for b = 0, 4 do for s = 1, r[b].platz do local x = r[b].da[s]; local d = x and normal(x.id); if d and d[2] <= st and (not neu or d[1] > neu.platz or d[1] == neu.platz and neu.bindet and (d[3] == 0 or x.gebunden)) then neu = { b = b, s = s, id = x.id, platz = d[1], bindet = d[3] == 1 and not x.gebunden, name = name(x.id, x.link), bild = x.bild } end end end
    if not neu then return end
    for b = 1, 4 do local t = r[b]; if t.leer then if not (alt and alt.leer) then alt = t end elseif t.normal and not (alt and (alt.leer or alt.platz <= t.platz)) then alt = t end end
    if not alt or not alt.leer and neu.platz <= alt.platz then return end return { neu = neu, alt = alt, mehr = neu.platz - (alt.leer and 0 or alt.platz) }
end
-- Wohin mit dem Inhalt: nur auf freie Plaetze anderer normaler Taschen. fehlen > 0: reicht nicht. heraus = wohin die neue Tasche selbst muss, wenn sie in der alten liegt
function T.plan(v, r)
    r = r or T.lies(); local frei, p = {}, { zuege = {}, fehlen = 0 }; for b = 0, 4 do local t = r[b]; if t.normal and not t.leer and b ~= v.alt.b then for s = 1, t.platz do if not t.da[s] then frei[#frei + 1] = { b, s } end end end end
    local brauch = 0; if v.neu.b == v.alt.b then brauch = 1; p.heraus = table.remove(frei, 1) end
    for s = 1, v.alt.platz do local x = v.alt.da[s]; if x and not (v.neu.b == v.alt.b and v.neu.s == s) then brauch = brauch + 1; local z = table.remove(frei, 1); if z then p.zuege[#p.zuege + 1] = { b = v.alt.b, s = s, id = x.id, n = x.n, zb = z[1], zs = z[2] } else p.fehlen = p.fehlen + 1 end end end
    if brauch > 0 and v.neu.b == v.alt.b and not p.heraus then p.fehlen = p.fehlen + 1 end return p
end
function T.satz(v) return v.alt.leer and ("„%s“ (%d) passt noch auf einen freien Taschenplatz."):format(v.neu.name, v.neu.platz) or ("„%s“ (%d) ist größer als „%s“ (%d)."):format(v.neu.name, v.neu.platz, v.alt.name, v.alt.platz) end
local FENSTER = { { "MerchantFrame", "den Händler" }, { "BankFrame", "die Bank" }, { "MailFrame", "den Briefkasten" }, { "TradeFrame", "den Handel" }, { "AuctionHouseFrame", "das Auktionshaus" }, { "GuildBankFrame", "die Gildenbank" } }
local function imWeg()   -- warum es gerade nicht geht, oder nil
    if InCombatLockdown() then return "Im Kampf geht das nicht." end if rein(K.sicher(UnitIsDeadOrGhost, "player")) == true then return "Dafür musst du am Leben sein." end
    for _, f in ipairs(FENSTER) do local r = _G[f[1]]; if type(r) == "table" and r.IsShown and r:IsShown() == true then return "Schließ zuerst " .. f[2] .. "." end end
end
local function anDerMaus() local a = K.sicher(GetCursorInfo); return rein(a) ~= nil end
local function gesperrt(r) for b = 0, 4 do for _, x in pairs(r[b].da) do if x.zu then return true end end end return false end
local function zaehle(r) local m = {}; for b = 0, 4 do if r[b].id then m[r[b].id] = (m[r[b].id] or 0) + 1 end for _, x in pairs(r[b].da) do m[x.id] = (m[x.id] or 0) + x.n end end return m end
local function gleich(a, b) for k, n in pairs(a) do if b[k] ~= n then return false end end for k, n in pairs(b) do if a[k] ~= n then return false end end return true end
-- Ablauf --------------------------------------------------------------------------------------------------------------------------
local A   -- laeuft gerade: { v, plan, weiter = Funktion, fertig = Bedingung, bis = Zeit, geraeumt = Zahl, vorher = Zaehlung }
T.zustand = function() return A end
local melde, zeile
local function schluss(text, gut) local st = A and A.still; A = nil; melde(text, gut, st) end
local function abbruch(grund)
    if not A then return end if A.maus and anDerMaus() then ClearCursor() end
    local n = A.geraeumt; schluss(grund .. " Es ist nichts verloren." .. (n > 0 and (n == 1 and " Eine Sache liegt" or " " .. n .. " Sachen liegen") .. " jetzt in einer anderen Tasche." or ""))
end
T.abbruch = abbruch
local function warte(fertig, weiter) A.fertig, A.weiter, A.bis = fertig, weiter, GetTime() + 6 end   -- die Zeit ist nur die Notbremse, weiter geht es auf Meldung des Spiels
local function bewege(b, s, id, n, zb, zs, weiter)   -- ein Gegenstand von Platz zu freiem Platz
    local x, z = sache(b, s), sache(zb, zs); if not x or x.id ~= id or n and x.n ~= n or z then return abbruch("In deinen Taschen hat sich etwas verändert.") end if x.zu then return abbruch("Ein Gegenstand ist gerade gesperrt.") end
    A.maus = true; ClearCursor(); C.PickupContainerItem(b, s); local art, wer = K.sicher(GetCursorInfo); if rein(art) ~= "item" or rein(wer) ~= id then ClearCursor(); return abbruch("Das Spiel gibt den Gegenstand gerade nicht her.") end C.PickupContainerItem(zb, zs)
    warte(function() local p, q = sache(b, s), sache(zb, zs); return not p and q and q.id == id and not q.zu end, function() A.maus = nil; weiter() end)
end
function T.mehr(n) return n == 0 and "gleich viele Plätze" or (n == 1 or n == -1) and "ein Platz " .. (n > 0 and "mehr" or "weniger") or math.abs(n) .. " Plätze " .. (n > 0 and "mehr" or "weniger") end
local function fertig()
    local v, r = A.v, T.lies(); if not gleich(A.vorher, zaehle(r)) then return schluss("Die neue Tasche ist angelegt. Schau bitte kurz nach, ob alles da ist: Beim Zählen kam etwas anderes heraus als vorher.") end
    if A.still then return schluss("Getauscht, " .. T.mehr(v.mehr) .. ".", true) end schluss("Fertig, " .. (v.mehr == 1 and "ein Platz" or v.mehr .. " Plätze") .. " mehr." .. (v.alt.leer and "" or " „" .. v.alt.name .. "“ liegt jetzt im Gepäck."), true)
end
local leeren
local function lege(direkt)   -- die neue Tasche auf den Taschenplatz
    local v = A.v; local x = sache(v.neu.b, v.neu.s); if not x or x.id ~= v.neu.id then return abbruch("Die neue Tasche liegt nicht mehr dort, wo sie war.") end if x.zu then return abbruch("Die neue Tasche ist gerade gesperrt.") end
    A.maus, A.direkt, A.fehler = true, direkt, nil; ClearCursor(); C.PickupContainerItem(v.neu.b, v.neu.s); local art, wer = K.sicher(GetCursorInfo); if rein(art) ~= "item" or rein(wer) ~= v.neu.id then ClearCursor(); return abbruch("Das Spiel gibt die neue Tasche gerade nicht her.") end
    local platz = inv(v.alt.b); warte(function() return rein(K.sicher(GetInventoryItemID, "player", platz)) == v.neu.id end, function() A.maus = nil; if direkt and not v.alt.leer and v.alt.belegt > 0 then db().direkt = true end fertig() end); PutItemInBag(platz)
end
local function direktGingNicht()
    if anDerMaus() then ClearCursor() end A.maus = nil; db().direkt = false; A.direkt = nil; local p = T.plan(A.v); if p.fehlen > 0 then return abbruch(T.fehlt(p.fehlen)) end A.plan = p; leeren(1)
end
function T.fehlt(n) return "Dafür " .. (n == 1 and "fehlt noch ein freier Platz" or "fehlen noch " .. n .. " freie Plätze") .. " in deinen anderen Taschen." end
function leeren(i)
    if imWeg() then return abbruch(imWeg()) end local z = A.plan.zuege[i]; if not z then return lege(false) end melde("Räume um: " .. i .. " von " .. #A.plan.zuege); bewege(z.b, z.s, z.id, z.n, z.zb, z.zs, function() A.geraeumt = A.geraeumt + 1; leeren(i + 1) end)
end
function T.geht(v, r)   -- Grund, warum gar nicht erst angefangen wird
    local g = imWeg(); if g then return g end if anDerMaus() then return "Leg zuerst ab, was du an der Maus hast." end r = r or T.lies(); if gesperrt(r) then return "Einen Moment, in deinen Taschen bewegt sich gerade etwas." end
    if v.alt.leer then return end local p = T.plan(v, r); if v.neu.b == v.alt.b and not p.heraus then return T.fehlt(1) end if v.alt.belegt > 0 and db().direkt == false and p.fehlen > 0 then return T.fehlt(p.fehlen) end
end
function T.tausche()   -- der Klick
    if A then return false end local r = T.lies(); local v = T.vorschlag(r); if not v then melde("Gerade liegt keine größere Tasche im Gepäck."); return false end local g = T.geht(v, r); if g then melde(g); return false end
    T.starte(v, r); return true
end
function T.starte(v, r, still)   -- still: gezogen statt geklickt; das Spiel hat den direkten Weg dann schon abgelehnt
    A = { v = v, plan = T.plan(v, r), geraeumt = 0, vorher = zaehle(r), still = still }; melde("Einen Moment ...")
    local function los() if not still and (v.alt.leer or db().direkt ~= false) then lege(true) else A.plan = T.plan(v); if A.plan.fehlen > 0 then return abbruch(T.fehlt(A.plan.fehlen)) end leeren(1) end end
    if v.neu.b == v.alt.b then local h = A.plan.heraus; bewege(v.neu.b, v.neu.s, v.neu.id, nil, h[1], h[2], function() v.neu.b, v.neu.s = h[1], h[2]; v.alt = T.lies()[v.alt.b]; los() end) else los() end
end
function T.takt(ev, a, b)
    if not A then return end
    if ev == "ADDON_ACTION_FORBIDDEN" or ev == "ADDON_ACTION_BLOCKED" then if a == "Michikusa" then return abbruch("Das Spiel erlaubt den Tausch per Knopf nicht. Zieh die Tasche von Hand auf den Taschenplatz, die Übersicht hilft dir dabei.") end return end
    if ev == "EQUIP_BIND_CONFIRM" then A.fragt = true; melde("Das Spiel fragt, ob die Tasche an dich gebunden werden soll."); return end
    if ev == "UI_ERROR_MESSAGE" then if A.direkt ~= nil then A.fehler = type(rein(b)) == "string" and rein(b) or "?" end end
    if A.fertig and A.fertig() then local w = A.weiter; A.fertig, A.weiter, A.fragt = nil, nil, nil; return w() end
    local g = imWeg(); if g then return abbruch(g) end
    if A.fragt then if StaticPopup_Visible and (StaticPopup_Visible("EQUIP_BIND") or StaticPopup_Visible("AUTOEQUIP_BIND")) then A.bis = GetTime() + 6; return end A.fragt = nil; A.bis = math.min(A.bis, GetTime() + 2); A.gefragt = true; return end
    local vorbei = GetTime() > (A.bis or 0)
    if A.direkt ~= nil and (A.fehler or vorbei) then if A.gefragt then return abbruch("Die Tasche wurde nicht angelegt.") end if A.direkt and not A.v.alt.leer and A.v.alt.belegt > 0 then return direktGingNicht() end return abbruch("Das Spiel hat die Tasche nicht angenommen" .. (A.fehler and A.fehler ~= "?" and ": " .. A.fehler:gsub("%.$", "") or "") .. ".") end
    if vorbei then return abbruch("Das Spiel hat nicht geantwortet.") end
end
-- Ziehen: Was ist an der Maus, und auf welchen Taschenplatz faellt es? ----------------------------------------------------------------
local hand, wunsch
function T.inDerHand() return hand ~= nil and not hand.weg and hand or nil end
function T.maus()   -- CURSOR_CHANGED
    if A then hand = nil return end local art, id = K.sicher(GetCursorInfo); art, id = rein(art), rein(id)
    if art == "item" and normal(id) then local b, s; local o = C_Cursor and C_Cursor.GetCursorItem and K.sicher(C_Cursor.GetCursorItem); if type(o) == "table" and o.GetBagAndSlot then b, s = K.sicher(o.GetBagAndSlot, o) end hand = { id = id, b = b, s = s } elseif art then hand = nil elseif hand then hand.weg = hand.weg or GetTime() end
    if T.f and T.f:IsShown() then T.zeichne() end
end
function T.gezogen(i)   -- das Spiel hat gerade versucht, die Tasche anzulegen
    if db().ohneZiehen then hand = nil return end   -- im Menue abgeschaltet: dann ist Ziehen allein Sache des Spiels
    if A or not hand or hand.weg and GetTime() - hand.weg > 1 then return end local r = T.lies()
    for b = 1, 4 do if inv(b) == i and r[b].id ~= hand.id then wunsch = { id = hand.id, von = hand, b = b, voll = r[b].belegt, bis = GetTime() + 3 } end end hand = nil
end
local function abdruck(r) local t = {}; for b = 0, 4 do t[#t + 1] = tostring(r[b].id); for s = 1, r[b].platz do local x = r[b].da[s]; t[#t + 1] = x and x.id .. "x" .. x.n .. (x.zu and "!" or "") or "-" end end return table.concat(t, " ") end
function T.wache(ev, a, b)   -- hat das Spiel es selbst geschafft? Sonst umraeumen, sobald alles ruht
    local w = wunsch; if not w or A then return end local r = T.lies(); if r[w.b].id == w.id then wunsch = nil return end
    if ev == "UI_ERROR_MESSAGE" then w.fehler = true return end if ev == "EQUIP_BIND_CONFIRM" then w.gefragt = true return end
    if StaticPopup_Visible and (StaticPopup_Visible("EQUIP_BIND") or StaticPopup_Visible("AUTOEQUIP_BIND")) then w.gefragt = true; w.bis = GetTime() + 3 return end
    if w.voll == 0 or w.gefragt then if GetTime() > w.bis or w.fehler and w.voll == 0 then wunsch = nil end return end   -- leere Tasche und Rueckfrage sind Sache des Spiels
    if ev then return end if anDerMaus() then wunsch = nil return end if gesperrt(r) then if GetTime() > w.bis + 5 then wunsch = nil end return end
    local jetzt = abdruck(r); if w.bild ~= jetzt then w.bild = jetzt return end if not w.fehler and GetTime() < w.bis then return end   -- zweimal gleich: auch Baganator ist mit seinem eigenen Versuch fertig
    wunsch = nil; local neu; for b2 = 0, 4 do for s, x in pairs(r[b2].da) do if x.id == w.id and (not neu or b2 == w.von.b and s == w.von.s) then neu = { b = b2, s = s, id = x.id, platz = normal(x.id)[1], name = name(x.id, x.link), bild = x.bild } end end end if not neu then return end
    local g = imWeg(); if g then return zeile(g) end local alt = r[w.b]; if not alt.normal then return zeile("In „" .. alt.name .. "“ liegt noch etwas Besonderes. Räum es zuerst selbst aus.") end
    local v = { neu = neu, alt = alt, mehr = neu.platz - alt.platz }; local p = T.plan(v, r); if p.fehlen > 0 then return zeile(p.fehlen == 1 and "Dir fehlt ein freier Platz in den anderen Taschen." or "Dir fehlen " .. p.fehlen .. " freie Plätze in den anderen Taschen.") end T.starte(v, r, true)
end
function T.passt(b, r) if not hand or hand.weg then return end local t = (r or T.lies())[b]; if b == 0 or t.id == hand.id or t.belegt > 0 and not t.normal then return false end if t.leer or not t.normal then return true end local d = normal(hand.id); return d ~= nil and d[1] ~= t.platz end
function T.ablage(b)   -- Loslassen oder Klick auf eine Tasche in unserer Uebersicht: derselbe Weg wie beim Spiel
    if A or not T.inDerHand() then return false end if T.passt(b) ~= true then ClearCursor(); zeile(b == 0 and "Den Rucksack kann man nicht tauschen." or "Hier passt die Tasche nicht hin.") return false end PutItemInBag(inv(b)); return true
end
for _, n in ipairs({ "PutItemInBag", "PickupInventoryItem", "EquipCursorItem" }) do if type(_G[n]) == "function" and hooksecurefunc then pcall(hooksecurefunc, n, function(i) T.gezogen(i) end) end end
-- Hinweis: ein Satz, ein Knopf ----------------------------------------------------------------------------------------------------
local h, leg
local function baue()
    h = CreateFrame("Frame", "MichikusaTaschentausch", UIParent, "BackdropTemplate"); T.hinweis = h; h:SetSize(340, 96); h:SetFrameStrata("MEDIUM"); h:EnableMouse(true); h:SetClampedToScreen(true); h:Hide()
    h:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 13, insets = { left = 3, right = 3, top = 3, bottom = 3 } }); h:SetBackdropColor(0.07, 0.055, 0.04, 0.96); h:SetBackdropBorderColor(0.9, 0.7, 0.3, 1)
    h.bild = h:CreateTexture(nil, "ARTWORK"); h.bild:SetSize(34, 34); h.bild:SetPoint("TOPLEFT", 12, -12); h.t = G.text(h, "GameFontHighlight", G.HELL, 252, true); h.t:SetPoint("TOPLEFT", 54, -12)
    h.zu = CreateFrame("Button", nil, h, "UIPanelCloseButton"); h.zu:SetSize(24, 24); h.zu:SetPoint("TOPRIGHT", -2, -2); h.zu:SetScript("OnClick", function() if A then abbruch("Abgebrochen.") else if h.v then local d = db(); d.stumm = d.stumm or {}; d.stumm[h.v.neu.id .. ":" .. h.v.alt.platz] = true end h:Hide() end end)
    h.ok = K.goldknopf(h, "Tauschen", 100, 24, function() T.tausche() end); h.ok:SetPoint("BOTTOMRIGHT", -12, 10); h.sicht = K.goldknopf(h, "Taschen ansehen", 124, 24, function() T.zeige() end); h.sicht:SetPoint("BOTTOMRIGHT", -118, 10)
end
local function hoch() h:SetHeight(math.max(96, 24 + math.max(34, h.t:GetStringHeight() or 14) + 42)) end
function zeile(text, gut) if UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, text, gut and 0.4 or 1, gut and 1 or 0.7, gut and 0.4 or 0.3) end K.sag(text); T.letzte = text; if T.f and T.f:IsShown() then T.zeichne() end end
function melde(text, gut, still) if A and A.still then return end if still then return zeile(text, gut) end if not h then baue() end h.t:SetText((gut and "|cff59d966" or "") .. text .. (gut and "|r" or "")); h.ok:SetShown(A == nil and not gut and h.v ~= nil); hoch(); if not h:IsShown() and not leg() then h:ClearAllPoints(); h:SetPoint("CENTER", 0, 160) end h:Show(); h.bleibt = GetTime() + (gut and 8 or 12); if T.f and T.f:IsShown() then T.zeichne() end end
T.melde = function(...) return melde(...) end
function leg()   -- freier Platz, sonst lieber nicht zeigen
    local s = h:GetEffectiveScale() / UIParent:GetEffectiveScale(); local b, ho, B, H = h:GetWidth() * s, h:GetHeight() * s, UIParent:GetWidth(), UIParent:GetHeight(); local a, z = K.platz.hindernisse({ [h] = true })
    local x, y = K.platz.suche({ { B - b - 20, H * 0.62, H * 0.25 }, { B / 2 - b / 2, H - 90, H * 0.55 }, { 20, H * 0.7, H * 0.3 }, { B * 0.7 - b / 2, H - 90, H * 0.3 } }, b, ho, B, H, a, z); if not x then return false end h:ClearAllPoints(); h:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s, y / s); return true
end
function T.pruefe(klick)   -- nach jeder Aenderung in den Taschen; klick = aus dem Menue, dann auch wenn es weggeklickt war
    if A or not T.an() and not klick or InCombatLockdown() then return end local v = T.vorschlag(); local stumm = db().stumm or {}
    if not v or stumm[v.neu.id .. ":" .. v.alt.platz] and not klick then if h and h:IsShown() and not (h.bleibt and GetTime() < h.bleibt) then h:Hide() end if h then h.v = nil end return end
    if not klick and imWeg() then return end if not h then baue() end if h:IsShown() and h.bleibt and GetTime() < h.bleibt then return end
    h.v = v; h.bild:SetTexture(v.neu.bild); h.t:SetText(T.satz(v) .. (v.neu.bindet and " Beim Anlegen wird sie an dich gebunden." or "")); h.ok.t:SetText(v.alt.leer and "Anlegen" or "Tauschen"); h.ok:Show(); h.bleibt = nil; hoch(); if h:IsShown() or leg() then h:Show() end return v
end
function T.ziehen() return not (MichikusaDB and MichikusaDB.taschentausch and MichikusaDB.taschentausch.ohneZiehen) end
function T.setzeZiehen(w) db().ohneZiehen = not w or nil; wunsch = nil end
function T.setze(w) db().aus = not w or nil; if w then db().stumm = nil; T.pruefe() elseif h and not A then h:Hide() end end
-- Ueberblick: jede Tasche einzeln -------------------------------------------------------------------------------------------------
local f
local REIHE, FELD = 10, 34
function T.zeichne()
    if not f or not f:IsShown() then return end local r, y, n = T.lies(), 40, 0; local v = T.vorschlag(r)
    for b = 0, 4 do local t, z = r[b], f.t[b]; if not z then z = CreateFrame("Frame", nil, f); z.bild = z:CreateTexture(nil, "ARTWORK"); z.bild:SetSize(24, 24); z.bild:SetPoint("TOPLEFT", 0, 0); z.n = G.text(z, "GameFontNormal", G.GOLD, 200); z.n:SetPoint("TOPLEFT", 32, -5); z.z = G.text(z, "GameFontHighlightSmall", G.GRAU, 120); z.z:SetPoint("TOPRIGHT", 0, -6); z.z:SetJustifyH("RIGHT"); z.ziel = CreateFrame("Button", nil, f, "BackdropTemplate"); z.ziel:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12 }); z.ziel:SetScript("OnReceiveDrag", function() T.ablage(b) end); z.ziel:SetScript("OnClick", function() T.ablage(b) end); z.ziel:SetFrameLevel((f:GetFrameLevel() or 1) + 1); f.t[b] = z end
        local passt = T.passt(b, r); z:SetAlpha(passt == false and 0.35 or 1); z.ziel:SetBackdropBorderColor(0.35, 1, 0.35, passt and 1 or 0)
        z.bild:SetTexture(b == 0 and "Interface\\Buttons\\Button-Backpack-Up" or t.id and rein(K.sicher(GetInventoryItemTexture, "player", inv(b))) or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag"); z.n:SetText(t.name .. (t.normal and not t.leer and "" or t.leer and "" or "  |cffb3ab99nur Besonderes|r")); z.z:SetText(t.leer and "" or t.belegt .. " von " .. t.platz .. " belegt")
        for s = 1, t.platz do n = n + 1; local k = f.k[n]; if not k then k = CreateFrame("Button", nil, f); k:SetSize(FELD - 3, FELD - 3); k.g = k:CreateTexture(nil, "BACKGROUND"); k.g:SetAllPoints(); k.g:SetColorTexture(0, 0, 0, 0.45); k.b = k:CreateTexture(nil, "ARTWORK"); k.b:SetPoint("TOPLEFT", 2, -2); k.b:SetPoint("BOTTOMRIGHT", -2, 2); k.z = K.schrift(k, "NumberFontNormalSmall", G.HELL); k.z:SetPoint("BOTTOMRIGHT", -2, 2)
                k:SetFrameLevel((f:GetFrameLevel() or 1) + 3); k:RegisterForDrag("LeftButton"); local function nimm(q) if T.inDerHand() then T.ablage(q.tb) elseif q.x and normal(q.x.id) and not A and not InCombatLockdown() and not anDerMaus() then C.PickupContainerItem(q.tb, q.ts) end end k:SetScript("OnDragStart", nimm); k:SetScript("OnClick", nimm); k:SetScript("OnReceiveDrag", function(q) T.ablage(q.tb) end)
                k:SetScript("OnEnter", function(q) if q.x then GameTooltip:SetOwner(q, "ANCHOR_RIGHT"); GameTooltip:SetBagItem(q.tb, q.ts); GameTooltip:Show() end end); k:SetScript("OnLeave", function() GameTooltip:Hide() end); f.k[n] = k end
            local x = t.da[s]; k.x, k.tb, k.ts = x, b, s; k.b:SetTexture(x and x.bild or nil); k.z:SetText(x and x.n > 1 and x.n or ""); local neu = v and v.neu.b == b and v.neu.s == s; k.g:SetColorTexture(neu and 1 or 0, neu and 0.82 or 0, neu and 0.2 or 0, neu and 0.9 or 0.45)
            k:SetAlpha(passt == false and 0.35 or 1); k:ClearAllPoints(); k:SetPoint("TOPLEFT", f, "TOPLEFT", 16 + ((s - 1) % REIHE) * FELD, -y - 28 - math.floor((s - 1) / REIHE) * FELD); k:Show() end
        z:ClearAllPoints(); z:SetPoint("TOPLEFT", 16, -y); z:SetSize(REIHE * FELD - 3, 24); z.ziel:ClearAllPoints(); z.ziel:SetPoint("TOPLEFT", 11, -y + 4); z.ziel:SetSize(REIHE * FELD + 7, 34 + math.ceil(t.platz / REIHE) * FELD); y = y + 34 + math.ceil(t.platz / REIHE) * FELD end
    for i = n + 1, #f.k do f.k[i]:Hide() end f.satz:SetText(A and "Einen Moment ..." or v and T.satz(v) .. " Zieh sie einfach auf die alte oder klick auf „Tauschen“." or "Größere Taschen findest du in der Schatzkammer."); f.ok:SetShown(v ~= nil and A == nil); f.ok.t:SetText(v and v.alt.leer and "Anlegen" or "Tauschen"); f.schatz:SetShown(v == nil and A == nil); f:SetHeight(y + 52)
end
function T.zeige()
    if not f then f = CreateFrame("Frame", "MichikusaTaschenblick", UIParent, "BackdropTemplate"); T.f = f; f:Hide(); K.rand(f); f:SetSize(REIHE * FELD + 30, 400); f:SetPoint("CENTER"); f:SetFrameStrata("HIGH"); f:EnableMouse(true); f:SetMovable(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing); f.t, f.k = {}, {}
        f.kopf = G.text(f, "GameFontNormalLarge", G.GOLD, 280); f.kopf:SetPoint("TOPLEFT", 16, -14); f.kopf:SetText("Deine Taschen einzeln"); f.zu = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.zu:SetPoint("TOPRIGHT", -4, -4); f.zu:SetScript("OnClick", function() f:Hide() end)
        f.satz = G.text(f, "GameFontHighlightSmall", G.HELL, 236, true); f.satz:SetPoint("BOTTOMLEFT", 16, 14); f.ok = K.goldknopf(f, "Tauschen", 96, 24, function() T.tausche() end); f.ok:SetPoint("BOTTOMRIGHT", -14, 14); f.schatz = K.goldknopf(f, "Schatzkammer", 104, 24, function() f:Hide(); G.zeige("schatz") end); f.schatz:SetPoint("BOTTOMRIGHT", -14, 14); if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "MichikusaTaschenblick" end end
    f:Show(); T.zeichne()
end
local e = CreateFrame("Frame"); T.e = e; for _, n in ipairs({ "PLAYER_LOGIN", "BAG_UPDATE_DELAYED", "ITEM_LOCK_CHANGED", "PLAYER_EQUIPMENT_CHANGED", "UI_ERROR_MESSAGE", "EQUIP_BIND_CONFIRM", "ADDON_ACTION_FORBIDDEN", "ADDON_ACTION_BLOCKED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_LEVEL_UP", "CURSOR_CHANGED" }) do pcall(e.RegisterEvent, e, n) end
local bald
e:SetScript("OnEvent", function(_, ev, a, b)
    if ev == "PLAYER_LOGIN" then C_Timer.After(12, function() K.sicher(T.pruefe) end) C_Timer.NewTicker(0.5, function() if wunsch then K.sicher(T.wache) end if A then T.takt() elseif h and h:IsShown() and h.bleibt and GetTime() > h.bleibt then h.bleibt = nil; h:Hide(); T.pruefe() end end) return end
    if ev == "CURSOR_CHANGED" then return T.maus() end if A then return T.takt(ev, a, b) end if wunsch and (ev == "UI_ERROR_MESSAGE" or ev == "EQUIP_BIND_CONFIRM") then return T.wache(ev, a, b) end
    if ev == "PLAYER_REGEN_DISABLED" then if h then h:Hide() end return end
    if (ev == "BAG_UPDATE_DELAYED" or ev == "PLAYER_REGEN_ENABLED" or ev == "PLAYER_LEVEL_UP") and not bald then bald = true; C_Timer.After(1, function() bald = nil; K.sicher(T.pruefe); T.zeichne() end) end
end)
SLASH_MICHIKUSATASCHEN1 = "/taschen"; SlashCmdList.MICHIKUSATASCHEN = function() T.zeige() end
-- Im Ratgeber unter "Was kann ich?": nur hier, weil es das im oeffentlichen Paket noch nicht gibt
if K.FUNKTIONEN then table.insert(K.FUNKTIONEN, 7, { k = "taschen", name = "Tasche wechseln", wofuer = "Mit größeren Taschen hast du mehr Platz im Gepäck.", stufe = "ab Stufe 1", kosten = "kostenlos", schritte = { "Zieh die neue Tasche mit der Maus auf den Platz der alten, unten rechts in der Leiste.", "Ist die alte noch voll, räumt Michikusa den Inhalt von selbst um." }, gut = { "Dafür brauchst du genug freie Plätze in den anderen Taschen. Fehlt etwas, bleibt alles, wie es ist.", "Mit /taschen siehst du jede Tasche einzeln. Auch dort kannst du ziehen." } }) end

end)(...)
