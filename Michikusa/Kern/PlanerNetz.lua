-- Michikusa: Abgleich des Planers ueber unsichtbare Addon-Nachrichten.
-- Gilde: nur ueber den Gildenkanal der EIGENEN Gilde (Nachholen gefluestert an Gildenmitglieder).   Geschlossene Gruppe: nur gefluestert an angenommene Mitglieder.
-- Freie Spielwelt: wird NIE gesendet. Fremde finden den Termin ueber die Gruppensuche des Spiels oder den Chat, beides nur auf Klick.
-- Jede Sendung ist an ihren Raum gebunden und wird unmittelbar vor dem Absenden noch einmal geprueft (Gildenwechsel, Austritt).
local K = MichikusaKern
local P = K.planer
local N = {}
P.netz = N
local PRE = "MICHIPLAN"
N.TEMPO = { stoss = 8, je = 1.25, schlange = 400 }   -- das Spiel erlaubt je Kennung einen Stoss von 10 und danach 1 je Sekunde
local rein, ganz = P.rein, P.ganz
local function jetzt() return GetServerTime() end

-- Verpacken -----------------------------------------------------------------------------------------------------------------
local function summe(t) local a, b = 1, 0; for i = 1, #t do a = (a + t:byte(i)) % 65521; b = (b + a) % 65521 end return ("%04x%04x"):format(b, a) end
N.summe = summe
local function packe(...) local r = {}; for i = 1, select("#", ...) do local v = select(i, ...); r[i] = tostring(v == nil and "" or v):gsub("[~\n]", " ") end return table.concat(r, "~") end
local function teile(t) local r = {}; for x in (t .. "~"):gmatch("([^~]*)~") do r[#r + 1] = x end return r end
local function marke(raum) return P.sichtVon(raum) == "gilde" and "g" or raum end
local function alsText(t)
    if t.weg then return packe("T", marke(t.raum), t.id, t.von, t.v, t.zeit, 1, t.beginn, t.durch or t.von) end
    return packe("T", marke(t.raum), t.id, t.von, t.v, t.zeit, 0, t.beginn, t.art, t.von_st, t.bis_st, t.plaetze.T, t.plaetze.H, t.plaetze.S, t.titel, t.ort, t.notiz, table.concat(t.quests or {}, ","), t.punkt and ("%d:%d:%d"):format(t.punkt.k, math.floor(t.punkt.x * 1000 + 0.5), math.floor(t.punkt.y * 1000 + 0.5)) or "", t.sofort and 1 or 0)
end
local function zusageText(t, name) local z = t.zusagen[name]; return packe("Z", marke(t.raum), t.id, name, z.a, z.r, z.k, z.stufe, z.z, z.seit, z.gast and 1 or 0, z.q or "") end
N.alsText, N.zusageText = alsText, zusageText

-- Senden mit Tempo-Grenze --------------------------------------------------------------------------------------------------------
local schlange, guthaben, zuletzt, paketNr = {}, N.TEMPO.stoss, GetTime(), 0
N.schlange, N.gefluestert, N.weg = schlange, {}, {}
local function darf(s)   -- letzte Pruefung vor dem Senden: kein Raum verlaesst seinen Weg
    local sicht = P.sichtVon(s.raum)
    if s.offen then return s.weg == "WHISPER" and sicht == "gruppe" end   -- Einladung in eine Gruppe: nur der Name der Gruppe, nur an diese Person
    if sicht == "gilde" then return s.raum == P.gildenRaum() and (s.weg == "GUILD" or s.weg == "WHISPER" and s.gilde == true) end
    if sicht == "gruppe" then local x = P.db().raeume[s.raum]; local m = x and x.mitglieder and x.mitglieder[s.an]; return s.weg == "WHISPER" and P.binMitglied(s.raum) and m ~= nil and m.s == "ja" end
    return false
end
N.darf = darf
local function schicke(raum, weg, an, text, mehr)
    if P.sichtVon(raum) == "welt" then return false end
    paketNr = (paketNr + 1) % 46656; local voll = summe(text) .. text; local n = math.ceil(#voll / 220); if n > 12 or #schlange + n > N.TEMPO.schlange then return false end
    for i = 1, n do local s = { raum = raum, weg = weg, an = an, text = ("%x~%d~%d~%s"):format(paketNr, i, n, voll:sub((i - 1) * 220 + 1, i * 220)) }; for k, v in pairs(mehr or {}) do s[k] = v end schlange[#schlange + 1] = s end
    return true
end
N.schicke = schicke
local function pumpe()
    local t = GetTime(); guthaben = math.min(N.TEMPO.stoss, guthaben + (t - zuletzt) / N.TEMPO.je); zuletzt = t
    while guthaben >= 1 and schlange[1] do
        local s = table.remove(schlange, 1)
        if darf(s) then
            if C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() == true then table.insert(schlange, 1, s) return end
            if s.weg == "WHISPER" then N.gefluestert[s.an:lower()] = t end
            local ok, erg = pcall(C_ChatInfo.SendAddonMessage, PRE, s.text, s.weg, s.an); guthaben = guthaben - 1
            if ok and (erg == 3 or erg == 8) then table.insert(schlange, 1, s); guthaben = -2 return end   -- zu schnell: Pause und noch einmal
            if ok and erg == 12 then N.weg[s.an:lower()] = t; for i = #schlange, 1, -1 do if schlange[i].an == s.an then table.remove(schlange, i) end end end
        end
    end
end
local function mitglieder(raum) local l, x = {}, P.db().raeume[raum]; for n, m in pairs(x and x.mitglieder or {}) do if m.s == "ja" and n ~= P.ich() then l[#l + 1] = n end end table.sort(l) return l end
N.mitglieder = mitglieder
local function streue(raum, text)   -- an alle, die den Raum sehen duerfen
    local s = P.sichtVon(raum); if s == "welt" or not P.binMitglied(raum) then return end
    if s == "gilde" then schicke(raum, "GUILD", nil, text) return end
    for _, n in ipairs(mitglieder(raum)) do if not (N.weg[n:lower()] and GetTime() - N.weg[n:lower()] < 300) then schicke(raum, "WHISPER", n, text) end end
end
function P.sendeTermin(t) streue(t.raum, alsText(t)) end
function P.sendeZusage(t, name) if t.zusagen[name] then streue(t.raum, zusageText(t, name)) end end

-- Stand vergleichen ----------------------------------------------------------------------------------------------------------------
local function zahl(t) local l = {}; for n, z in pairs(t.zusagen or {}) do l[#l + 1] = n .. P.zeile(z) .. z.z end table.sort(l); return tonumber(summe(table.concat(l)):sub(5), 16) end
local function eintraege(raum) local l, x = {}, P.db().raeume[raum]; for id, t in pairs(x and x.termine or {}) do l[#l + 1] = ("%s:%d:%d:%x"):format(id, t.v, t.zeit, zahl(t)) end table.sort(l) return l end
function N.fingerabdruck(raum) local x = P.db().raeume[raum]; return summe(table.concat(eintraege(raum), ",") .. "|" .. (x and x.gv or 0)) end
function N.gruss(raum) if P.binMitglied(raum) and P.sichtVon(raum) ~= "welt" then P.raum(raum); streue(raum, packe("H", marke(raum), N.fingerabdruck(raum))) end end   -- "das ist mein Stand": wer etwas anderes hat, meldet sich
local function gilde(raum) return { gilde = P.sichtVon(raum) == "gilde" or nil } end
local function listeAn(raum, wen, bitte) local l = eintraege(raum); for i = 1, math.max(1, #l), 40 do schicke(raum, "WHISPER", wen, packe("L", marke(raum), bitte and 1 or 0, i == 1 and 1 or 0, table.concat(l, ",", i, math.min(#l, i + 39))), gilde(raum)) end end
local function gibTermin(raum, wen, t) schicke(raum, "WHISPER", wen, alsText(t), gilde(raum)); if not t.weg then local l = {} for n in pairs(t.zusagen) do l[#l + 1] = n end table.sort(l) for _, n in ipairs(l) do schicke(raum, "WHISPER", wen, zusageText(t, n), gilde(raum)) end end end

-- Empfangen ---------------------------------------------------------------------------------------------------------------------------
local offen, zaehler = {}, {}
function N.name(von) if type(von) ~= "string" then return end local n, r = von:match("^(.-)%-(.+)$"); if r and P.realmKern(r) ~= P.realm() then return end return P.sauberName(n or von) end
local function zuviel(n)   -- Flutschutz je Absender
    local z, t = zaehler[n], GetTime(); if not z or t - z.ab > 60 then z = { ab = t, n = 0, zu = z and z.zu }; zaehler[n] = z end
    if z.zu and z.zu > t then return true end
    z.n = z.n + 1; if z.n > 240 then z.zu = t + 600 return true end
    return false
end
function N.gildenRang(name)
    if name == P.ich() then return P.rang() end
    for i = 1, math.min(1000, (GetNumGuildMembers and tonumber(rein((GetNumGuildMembers())))) or 0) do local n, _, r = GetGuildRosterInfo(i); n = rein(n); if type(n) == "string" and n:match("^[^%-]+") == name then return tonumber(rein(r)) end end
end
local function neuZeichnen() if not N.geplant then N.geplant = true; C_Timer.After(0.5, function() N.geplant = nil; K.neu() end) end end
local tun = {}
function tun.T(raum, x)
    local t = { raum = raum, id = x[3], von = x[4], v = x[5], zeit = x[6] }
    if x[7] == "1" then t.weg, t.beginn = true, x[8] else
        t.beginn, t.art, t.von_st, t.bis_st, t.plaetze, t.titel, t.ort, t.notiz, t.sofort = x[8], x[9], x[10], x[11], { T = x[12], H = x[13], S = x[14] }, x[15], x[16], x[17], x[20] == "1"
        t.quests = {}; for q in (x[18] or ""):gmatch("%d+") do t.quests[#t.quests + 1] = tonumber(q) end
        local k, a, b = (x[19] or ""):match("^(%d+):(%d+):(%d+)$"); if k then t.punkt = { k = tonumber(k), x = tonumber(a) / 1000, y = tonumber(b) / 1000 } end
    end
    t = P.pruefe(t); if not t then return end
    local alt = P.roh(raum, t.id); local wer = t.weg and (P.sauberName(x[9]) or t.von) or t.von
    local leitung = t.weg and t.sicht == "gilde" and wer ~= t.von and (N.gildenRang(wer) or 99) <= P.leitungBis()
    if t.weg then t.durch = wer; if wer ~= t.von and not leitung then return end end   -- absagen darf nur der Ersteller oder die Leitung der Gilde
    if t.von == P.ich() then   -- jemand erzaehlt mir von MEINEM Termin: gilt nur, was ich selbst gesagt habe oder die Leitung abgesagt hat
        if not alt or not P.neuer(t, alt) then return end
        if not leitung then if not alt.weg then alt.v, alt.zeit = t.v + 1, jetzt(); P.sendeTermin(alt) end return end
    end
    if P.lege(t) then neuZeichnen() end
end
function tun.Z(raum, x, von)
    local t, n = P.roh(raum, x[3]), P.sauberName(x[4]); if not t or not n or t.weg then return end
    local z = P.pruefeZusage({ a = x[5], r = x[6], k = x[7], stufe = x[8], z = x[9], seit = x[10], gast = x[11] == "1", q = x[12] }); if not z then return end
    if t.sicht == "gruppe" and not z.gast then local m = P.db().raeume[raum].mitglieder[n]; if not (m and m.s == "ja") and n ~= t.von then return end end
    if n == P.ich() then local alt = t.zusagen[n]; if alt and z.z > alt.z then alt.z = z.z + 1; P.sendeZusage(t, n) end return end   -- niemand antwortet fuer mich
    if P.legeZusage(raum, t.id, n, z) then neuZeichnen() end
end
function tun.H(raum, x, von)
    if x[3] == N.fingerabdruck(raum) then return end
    N.antwort = N.antwort or {}; local k = raum .. "|" .. von; if N.antwort[k] and GetTime() - N.antwort[k] < 20 then return end; N.antwort[k] = GetTime()
    local g = P.sichtVon(raum) == "gilde"; if not g then N.gruppeAn(raum, von) end
    N.uebernommen = N.uebernommen or {}; N.uebernommen[von] = nil   -- in der Gilde antworten nicht alle auf einmal: zufaellig warten, dann nur, wenn es noch niemand uebernommen hat
    C_Timer.After(g and 0.5 + math.random() * 6 or 0.2, function() if g and N.uebernommen[von] or not P.binMitglied(raum) then return end if g then schicke(raum, "GUILD", nil, packe("U", "g", von)) end listeAn(raum, von, true) end)
end
function tun.U(_, x) N.uebernommen = N.uebernommen or {}; if x[3] ~= P.ich() then N.uebernommen[x[3]] = true end end
function tun.L(raum, x, von)   -- Liste des anderen: Neueres schicken, Fehlendes erfragen
    N.gesehen = N.gesehen or {}; local k = raum .. "|" .. von; if x[4] == "1" then N.gesehen[k] = {} end local g = N.gesehen[k]; if not g then return end
    local fehlt = {}
    for id, v, z, s in (x[5] or ""):gmatch("([%w%-]+):(%d+):(%d+):(%x+)") do
        g[id] = true; local t = P.roh(raum, id); v, z = tonumber(v), tonumber(z)
        if not t or v > t.v or (v == t.v and z > t.zeit) then fehlt[#fehlt + 1] = id
        elseif v < t.v or z < t.zeit then gibTermin(raum, von, t)
        elseif s ~= ("%x"):format(zahl(t)) then fehlt[#fehlt + 1] = id; gibTermin(raum, von, t) end
    end
    for i = 1, #fehlt, 5 do schicke(raum, "WHISPER", von, packe("W", marke(raum), table.concat(fehlt, ",", i, math.min(#fehlt, i + 4))), gilde(raum)) end
    if x[3] == "1" then C_Timer.After(3, function() local da, r = N.gesehen[k], P.db().raeume[raum]; if da and r then for id, t in pairs(r.termine) do if not da[id] then gibTermin(raum, von, t) end end end end) end
end
function tun.W(raum, x, von) local n = 0 for id in (x[3] or ""):gmatch("[%w%-]+") do n = n + 1; local t = P.roh(raum, id); if t and n <= 5 then gibTermin(raum, von, t) end end end

-- Geschlossene Gruppen: Die Mitgliederliste bestimmt allein der Ersteller. Andere duerfen sie weitersagen, aber dabei nur verkleinern, nie erweitern. ----------
function N.gruppeAn(raum, wen) local x, l = P.db().raeume[raum], {}; for n, m in pairs(x.mitglieder) do if m.s == "ja" then l[#l + 1] = n end end table.sort(l); schicke(raum, "WHISPER", wen, packe("G", raum, x.name, x.von, x.gv, table.concat(l, ","))) end
local function gruppeStreuen(raum) for _, n in ipairs(mitglieder(raum)) do N.gruppeAn(raum, n) end end
local function trageAus(x, wer) for _, t in pairs(x.termine) do if t.zusagen then t.zusagen[wer] = nil end end end
function P.gruppeNeu(name)
    name = P.sauber(name, P.GRENZE.gruppe); if name == "" then return nil, "Bitte gib der Gruppe einen Namen." end
    local raum = "p:" .. P.nummer(); local x = P.raum(raum); x.name, x.von, x.gv, x.seite, x.realm, x.mitglieder = name, P.ich(), 1, P.seite(), P.realm(), { [P.ich()] = { s = "ja" } }; return raum
end
function P.gruppeLadeEin(raum, wen)
    local x = P.db().raeume[raum]; wen = P.sauberName(wen or ""); if not x or x.von ~= P.ich() then return false, "Einladen kann nur, wer die Gruppe angelegt hat." end
    if not wen or wen == P.ich() then return false, "Bitte einen Namen eintippen." end
    if x.mitglieder[wen] and x.mitglieder[wen].s == "ja" then return false, wen .. " ist schon dabei." end
    local n = 0 for _ in pairs(x.mitglieder) do n = n + 1 end if n >= 40 then return false, "Mehr als 40 Personen gehen nicht." end
    x.mitglieder[wen] = { s = "offen", z = jetzt() }; schicke(raum, "WHISPER", wen, packe("E", raum, x.name), { offen = true }); return true
end
function P.gruppeEntferne(raum, wen)
    local x = P.db().raeume[raum]; if not x or x.von ~= P.ich() or wen == P.ich() or not x.mitglieder[wen] then return false end
    schicke(raum, "WHISPER", wen, packe("R", raum), { offen = true }); x.mitglieder[wen] = nil; x.gv = x.gv + 1; trageAus(x, wen); gruppeStreuen(raum); return true
end
function P.gruppeVerlasse(raum)
    local x = P.db().raeume[raum]; if not x then return end
    if x.von == P.ich() then for n in pairs(x.mitglieder) do if n ~= P.ich() then schicke(raum, "WHISPER", n, packe("R", raum), { offen = true }) end end else schicke(raum, "WHISPER", x.von, packe("X", raum), { offen = true }) end
    P.db().raeume[raum] = nil
end
function P.einladungen() local d = P.cdb(); d.einladungen = d.einladungen or {}; return d.einladungen end
function P.antwortGruppe(raum, ja)
    local e = P.einladungen()[raum]; if not e then return end
    P.einladungen()[raum] = nil
    if ja then local x = P.raum(raum); x.name, x.von, x.gv, x.seite, x.realm, x.mitglieder, x.wartet = e.name, e.von, 0, P.seite(), P.realm(), { [P.ich()] = { s = "ja" }, [e.von] = { s = "ja" } }, true end
    schicke(raum, "WHISPER", e.von, packe(ja and "A" or "N", raum), { offen = true })
end
function tun.E(raum, x, von)
    if P.db().raeume[raum] then return end
    local e, n = P.einladungen(), 0; for _ in pairs(e) do n = n + 1 end; if e[raum] or n >= 5 or K.gildeBeitritt.ignoriert(von) or P.db().keineGruppen then return end
    e[raum] = { von = von, name = P.sauber(x[3], P.GRENZE.gruppe), z = jetzt() }; K.sag(von .. " lädt dich in die Gruppe „" .. e[raum].name .. "“ ein. Antworten kannst du im Menü unter Planer."); neuZeichnen()
end
function tun.A(raum, _, von) local x = P.db().raeume[raum]; local m = x and x.von == P.ich() and x.mitglieder[von]; if not m then return end m.s = "ja"; x.gv = x.gv + 1; gruppeStreuen(raum); C_Timer.After(1, function() listeAn(raum, von, true) end); neuZeichnen() end
function tun.N(raum, _, von) local x = P.db().raeume[raum]; if x and x.von == P.ich() and x.mitglieder[von] and x.mitglieder[von].s == "offen" then x.mitglieder[von] = nil; neuZeichnen() end end
function tun.X(raum, _, von) local x = P.db().raeume[raum]; if x and x.von == P.ich() and x.mitglieder[von] and von ~= x.von then x.mitglieder[von] = nil; x.gv = x.gv + 1; trageAus(x, von); gruppeStreuen(raum); neuZeichnen() end end
function tun.R(raum, _, von) local x, e = P.db().raeume[raum], P.einladungen()[raum]; if x and x.von == von then P.db().raeume[raum] = nil; neuZeichnen() elseif e and e.von == von then P.einladungen()[raum] = nil end end
function tun.G(raum, x, von)
    local g = P.db().raeume[raum]; local v = ganz(x[5], 1, 1e6); if not g or not v or P.sauberName(x[4]) ~= g.von or v <= (g.gv or 0) or g.von == P.ich() then return end
    local neu = {}; for n in (x[6] or ""):gmatch("[^,]+") do n = P.sauberName(n); if n then neu[n] = { s = "ja" } end end; neu[g.von] = { s = "ja" }
    if von == g.von then g.mitglieder, g.gv, g.wartet, g.name = neu, v, nil, P.sauber(x[3], P.GRENZE.gruppe)
    else for n in pairs(g.mitglieder) do if not neu[n] then g.mitglieder[n] = nil end end end   -- weitergesagt: nur Austritte uebernehmen
    if not neu[P.ich()] then P.db().raeume[raum] = nil else for _, t in pairs(g.termine) do for n, z in pairs(t.zusagen or {}) do if not neu[n] and not z.gast then t.zusagen[n] = nil end end end end
    neuZeichnen()
end
N.tun = tun

local OHNE = { E = true, A = true, N = true, X = true, R = true }   -- kommen von oder an Personen, die (noch) nicht Mitglied sind; sie enthalten keine Termine
function N.empfang(text, art, von)
    text, art, von = rein(text), rein(art), rein(von); if type(text) ~= "string" or #text > 255 then return end
    local n = N.name(von); if not n or n == P.ich() or zuviel(n) then return end
    local nr, i, m, s = text:match("^(%x+)~(%d+)~(%d+)~(.*)$"); i, m = tonumber(i), tonumber(m); if not nr or m < 1 or m > 12 or i < 1 or i > m then return end
    if m > 1 then
        local k = n .. nr .. art; local o = offen[k]; if not o or GetTime() - o.t > 60 or o.m ~= m then o = { t = GetTime(), m = m, n = 0, s = {} }; offen[k] = o end
        if not o.s[i] then o.s[i] = s; o.n = o.n + 1 end; if o.n < m then return end offen[k] = nil; s = table.concat(o.s)
    end
    local t = s:sub(9); if summe(t) ~= s:sub(1, 8) then return end
    local x = teile(t); local fn, r, raum = tun[x[1]], x[2], nil; if not fn then return end
    if r == "g" then raum = P.gildenRaum(); if OHNE[x[1]] or x[1] == "G" or not raum or art ~= "GUILD" and not (art == "WHISPER" and N.gildenRang(n)) then return end
    elseif type(r) == "string" and r:match("^p:[%w%-]+$") and #r < 48 then
        raum = r; if art ~= "WHISPER" then return end   -- geschlossene Gruppen gibt es nur gefluestert
        if not OHNE[x[1]] then local g = P.db().raeume[raum]; local mi = g and g.mitglieder and g.mitglieder[n]; if not P.binMitglied(raum) or not (mi and mi.s == "ja") then return end end
    end
    if not raum then return end
    if r == "g" then P.raum(raum) end
    fn(raum, x, n)
end

-- Ablauf ----------------------------------------------------------------------------------------------------------------------------------------
local gildeVorher
local function runde()
    P.aufraeumen(); if K.quest then P.frischeQuests() end local g = P.gildenRaum()
    if g ~= gildeVorher then gildeVorher = g; for i = #schlange, 1, -1 do if P.sichtVon(schlange[i].raum) == "gilde" and schlange[i].raum ~= g then table.remove(schlange, i) end end K.neu() end
    if g then P.raum(g) end
    local l = {}; for raum in pairs(P.db().raeume) do l[#l + 1] = raum end table.sort(l)
    for _, raum in ipairs(l) do local x = P.db().raeume[raum]
        N.gruss(raum)
        if P.sichtVon(raum) == "gruppe" and x.seite == P.seite() then   -- Einladungen und Zusagen nachholen, falls jemand nicht da war
            if x.wartet and x.von ~= P.ich() and P.binMitglied(raum) then schicke(raum, "WHISPER", x.von, packe("A", raum), { offen = true }) end
            if x.von == P.ich() then for n, m in pairs(x.mitglieder) do if m.s == "offen" and jetzt() - (m.z or 0) < 14 * 86400 then schicke(raum, "WHISPER", n, packe("E", raum, x.name), { offen = true }) end end end
        end
    end
end
N.runde = runde
local e = CreateFrame("Frame")
for _, n in ipairs({ "PLAYER_LOGIN", "CHAT_MSG_ADDON", "PLAYER_GUILD_UPDATE" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, pre, text, art, von)
    if ev == "CHAT_MSG_ADDON" then if rein(pre) == PRE then K.sicher(N.empfang, text, art, von) end
    elseif ev == "PLAYER_GUILD_UPDATE" then if N.laeuft then C_Timer.After(5, function() if P.gildenRaum() ~= gildeVorher then runde() end end) end
    else
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, PRE); N.laeuft = true; gildeVorher = P.gildenRaum()
        C_Timer.After(20 + math.random() * 8, function() K.sicher(runde) end); C_Timer.NewTicker(300, function() K.sicher(runde) end); C_Timer.NewTicker(0.5, function() K.sicher(pumpe) end)
    end
end)
-- "Spieler nicht gefunden" nur dann verschlucken, wenn WIR gerade unsichtbar gefluestert haben
local muster = type(ERR_CHAT_PLAYER_NOT_FOUND_S) == "string" and ERR_CHAT_PLAYER_NOT_FOUND_S:gsub("([%(%)%.%-%+%[%]%?%*%^%$])", "%%%1"):gsub("%%%%?s", "(.+)")
function N.filter(_, _, t) t = rein(t); local n = muster and type(t) == "string" and t:match(muster); if n and N.gefluestert[n:lower()] and GetTime() - N.gefluestert[n:lower()] < 6 then N.weg[n:lower()] = GetTime() return true end return false end
local dazu = ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter or ChatFrame_AddMessageEventFilter; if dazu then pcall(dazu, "CHAT_MSG_SYSTEM", N.filter) end
;(function(...)   -- Kern/Fassung.lua
-- Michikusa: Hinweis auf eine neue Fassung und "Neu in dieser Fassung". Eigene Kennung MICHIVER, unabhaengig vom Handbuch-Original.
-- Ein Addon kann nicht ins Internet. Es fragt darum Gilde und Gruppe, welche Fassung sie haben. Geglaubt wird erst zwei verschiedenen Spielern
-- oder der Gildenleitung, und nur Nummern, die zu unseren passen koennen.
local K = MichikusaKern
local P = K.planer
local rein = P.rein
local F = { gemeldet = {} }
K.fassung = F
local PRE = "MICHIVER"
F.NEU = {   -- je Fassung hoechstens fuenf kurze Saetze
    ["1.9.4"] = {   -- gegenueber 1.9.2, 1.9.3 war nie oeffentlich
        "Berufe: Der Ratgeber zeigt gute Stellen zum Sammeln, führt dich auf einer Runde hin und sagt, wann du zum Lehrer musst.",
        "Dungeons: „Bereit für den Dungeon?“ holt dir die Quests zusammen. Klick auf der Karte einen Boss an und sieh Beute oder Weg.",
        "Auktionshaus: „Alle Preise einlesen“ zeigt dir danach bei Gegenständen den Preis. Das geht ohne weiteres Addon.",
        "Würfeln: Haken heißt Bedarf, Münze Gier, Hand: Lass es den anderen. Neue Tasche? Zieh sie auf die alte, der Inhalt wandert mit um.",
        "Neu im Ratgeber: „Was kann ich?“ mit 31 Tipps. Für Jäger dazu seltene Tiere und was du deinem Tier als Nächstes beibringst.",
    },
    ["1.9.2"] = { "Für neue Spieler: Danke sagen, schneller plündern und die Flugkarte handeln erst, wenn du sie einschaltest.", "Hattest du Michikusa schon, bleibt bei dir alles, wie es war." },
    ["1.9.1"] = { "Mehrere Quests zugleich: Bei jeder Zahl steht jetzt, wem sie gehört.", "Steckbrief: Lange Hinweise werden nicht mehr abgeschnitten. Fehlt das Bild, siehst du einen Umriss." },
    ["1.9.0"] = {
        "Mehrere Quests zugleich im Quest-Fenster, bis zu fünf. Einschalten im Menü unter Quests, dann Umschalt-Klick auf eine Quest.",
        "Start-Assistent: Einsteiger, Ausgewogen oder Schlank. Du findest ihn im Menü ganz oben.",
        "Er zeigt auch auf einen Blick, was von selbst handeln darf. Ohne deinen Haken tut nichts davon etwas.",
        "Schatzkammer: „In den Leitfaden“ legt dir die ganze Questreihe Schritt für Schritt an.",
        "Zwei neue Tasten zum Belegen: Lauf-Fenster und Steckbrief der angeklickten Figur.",
    },
    ["1.8.0"] = {
        "Höhenpfeil: Draußen steht im Quest-Fenster, ob dein Ziel deutlich höher oder tiefer liegt. Ist es unsicher, steht nichts da.",
        "Steckbrief: Klick bei einer Quest auf „Beginnt bei“ oder „Abgeben bei“. Du siehst Bild, Platz und alle Aufgaben.",
        "Für eine Figur im Spiel: anklicken und /michi wer eingeben. Eine eigene Notiz merkt er sich auch.",
    },
    ["1.7.0"] = {
        "Der Ratgeber hat eine neue Seite: Berufe. Sie sagt, welche Berufe sich in eurer Gruppe ergänzen und warum.",
        "Sie zeigt auch, was ein Wechsel kostet und wo der nächste Lehrer steht. Gelernt wird nie von selbst.",
        "Dazu die Seite Vermächtnis: wohin mit den Vermächtnispunkten, je nach Ziel, und was du schon gesetzt hast.",
    },
    ["1.6.0"] = {
        "Neu auf jeder Dungeonseite: „Vorbereiten“. Schritt für Schritt siehst du, welche Aufgaben du dir vorher holst.",
        "Dabei steht auch, wie du hinfindest. In der Gruppe hat jeder seinen eigenen Stand.",
        "Vor dem Eingang erinnert dich ein kleiner Hinweis, wenn noch etwas fehlt. Er lässt sich abschalten.",
    },
    ["1.5.2"] = { "In der Tasche stehen leere Köcherplätze jetzt bei den Pfeilen. „Leer“ zeigt nur noch die normalen Taschen.", "Dungeon-Quests: „Zum Questgeber“ führt dich zu der Figur, bei der du die Quest annimmst, mit Pfeil und Wegbeschreibung.", "Hast du sie angenommen, geht es von selbst zur nächsten, die dir noch fehlt." },
    ["1.5.1"] = { "Ausrüstungsplaner: Die Wörter und Knöpfe liegen nicht mehr übereinander.", "Durch das Handbuch scheinen Chat und Leisten nicht mehr durch. In den Einstellungen kannst du das ändern." },
    ["1.5.0"] = {
        "Neu im Handbuch: der Ratgeber mit der Schatzkammer. Sie zeigt große Taschen und gute Sachen für deine Stufe.",
        "Zu jedem Stück steht der Weg: Quest, Händler, Gegner oder Truhe. „Hinführen“ setzt den Pfeil.",
        "In der Gruppe siehst du dort auch, wie es für die anderen steht.",
    },
    ["1.4.1"] = { "Auf der Weltkarte flackert das Kästchen an Quest-Zeichen nicht mehr.", "Die Knöpfe unter dem Lauf-Fenster sehen jetzt aus wie die im Quest-Fenster.", "Die oberste Chatzeile ist wieder ganz zu lesen." },
    ["1.4.0"] = {
        "Unter dem Lauf-Fenster im Dungeon stehen jetzt Karte, Journal und die Quests mit dem Stand deiner Gruppe.",
        "Mit dem Minus wird das Lauf-Fenster eine Zeile, ein Klick klappt es wieder auf.",
        "/dj blendet das Lauf-Fenster ein und aus. Draußen öffnet es das Handbuch, mit Namen genau diesen Dungeon.",
    },
    ["1.3.3"] = {
        "Ruf-Quests: Der Balken ist jetzt sauber gezeichnet. Einen Ruf, den ihr schon habt, zeigt das Quest-Fenster nicht mehr an.",
        "Über der obersten Chatzeile schauen keine Striche mehr heraus.",
    },
    ["1.3.2"] = { "Quests, die einen Ruf verlangen, zeigen jetzt deinen echten Stand mit Balken und was bis zur nächsten Stufe fehlt.", "In der Gruppe siehst du auch den Ruf der anderen, wenn sie dieses Addon haben." },
    ["1.3.1"] = {
        "Links am Chat sind die Knöpfe des Spiels wieder immer da, auch die Zahl der Freunde, die online sind.",
        "Die Namen zum Flüstern werden kleiner, wenn viele in der Gruppe sind. Die Reihe bleibt gleich groß.",
        "Im Schlachtzug stehen dort die Leute aus deiner Gruppe.",
        "Die oberste Chatzeile ist nicht mehr halb abgeschnitten.",
    },
    ["1.3.0"] = {
        "Quests: Oben im Handbuch steht jede Quest mit Stand, Erfahrung, Ort und Reihe. „Lohnt sich jetzt“ zeigt das Beste für deine Stufe.",
        "Heute, Kalender, Gilde und Zusammen questen haben große Knöpfe. Eine Zahl zeigt, was auf dich wartet.",
        "Die Dungeonliste zeigt den Stand jeder Quest und ob der Dungeon auf deinem Kontinent liegt.",
        "In der Gruppe stehen die Mitspieler zum Flüstern unter dem Chat.",
        "Das Handbuch rückt einmal über deine Leisten. Danach bleibt es, wo du es hinziehst.",
    },
    ["1.2.1"] = { "Im Chat stehen die Knöpfe jetzt unter dem Schreibfeld und bleiben beim Schreiben sichtbar.", "Ein Klick wechselt den Kanal, dein Text bleibt stehen. Der aktive Kanal ist hervorgehoben." },
    ["1.2.0"] = {
        "Quests, die ihr beide habt: Mit „Ziel teilen“ im Quest-Fenster fragst du die anderen, ob sie mitmachen.",
        "Am Hafen siehst du nur noch den Steg, an dem du stehst. Die anderen stehen klein darunter, ein Klick schaltet um.",
        "An den Zeppelintürmen zeigt das Fenster jetzt die richtige Seite des Turms.",
        "Ist die Chatzeile voll, sagt sie das jetzt. Was darüber hinausgeht, schneidet das Spiel ab.",
        "Die Weltaktualisierung ist nur noch ein kleines Zeichen unter deinem Bild. Den Text zeigt die Maus darüber.",
    },
    ["1.1.1"] = { "Beim Schreiben im Chat ist wieder die ganze Zeile frei.", "Eingefügter Text ist zu sehen, und /s, /g oder /p wechseln den Kanal wie gewohnt." },
    ["1.1.0"] = {
        "Bosse, Orte und Schlüssel haben jetzt auch auf der Dungeon-Karte deutsche Namen.",
        "Der Chat ist schöner und übersichtlicher, mit Knöpfen zum Schreiben. Drei Designs findest du im Menü unter Chat.",
        "Kalender, Gilde und Menü haben eigene Knöpfe oben im Handbuch. Den Kalender öffnet auch /planer.",
        "Der Knopf Karte im Handbuch öffnet die Weltkarte jetzt gleich am richtigen Ort.",
        "Das Addon sagt dir Bescheid, wenn es eine neue Fassung gibt.",
    },
}
function F.db() MichikusaDB = MichikusaDB or {}; MichikusaDB.fassung = MichikusaDB.fassung or {}; return MichikusaDB.fassung end
function F.lies(t)   -- "1.2.3" -> Zahl zum Vergleichen, alles andere nil
    if type(t) ~= "string" then return end local a, b, c = t:match("^(%d%d?)%.(%d%d?)%.(%d%d?%d?)$"); if not a then return end
    return tonumber(a) * 100000 + tonumber(b) * 1000 + tonumber(c)
end
local MEINE = F.lies(K.VERSION)
function F.glaubhaft(t)   -- neuer als unsere und nicht absurd weit weg
    local n = F.lies(t); if not n or n <= MEINE then return end
    local a, b = math.floor(n / 100000) - math.floor(MEINE / 100000), math.floor(n / 1000) % 100; if a > 1 or (a == 0 and b - math.floor(MEINE / 1000) % 100 > 20) or (a == 1 and b > 5) then return end
    return n
end
function F.neuere() local b = F.db().bekannt; return not F.db().aus and F.glaubhaft(b) and b or nil end
function F.punkt()   -- kleiner Punkt am Fuchs
    local m = _G.OneForAllMinimapButton; if not m then return end
    if not m.michiPunkt then if not F.neuere() then return end m.michiPunkt = m:CreateTexture(nil, "OVERLAY", nil, 7); m.michiPunkt:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"); m.michiPunkt:SetVertexColor(0.95, 0.30, 0.20); m.michiPunkt:SetSize(9, 9); m.michiPunkt:SetPoint("TOPRIGHT", -3, -3) end
    m.michiPunkt:SetShown(F.neuere() ~= nil)
end
function F.sage()   -- einmal je Sitzung und Fassung, nie im Kampf
    local v = F.neuere(); F.punkt(); if not v or F.gesagt == v then return false end
    if InCombatLockdown() then F.wartet = true return false end
    F.gesagt, F.wartet = v, nil; K.sag(("Neue Fassung %s von Michikusa ist da. Hol sie dir mit WowUp oder im Gilden-Discord. |Haddon:Michikusa:fassung|h|cffffd100[Links zeigen]|r|h"):format(v)); if K.neu then K.neu() end return true
end
local function melde(v, von, rang)   -- jemand hat eine neuere Fassung
    if F.db().aus or not F.glaubhaft(v) then return end
    F.gemeldet[von] = v; local leitung = rang and P.gilde() == K.GILDE.name and rang <= P.leitungBis(); local sicher = leitung and v or nil
    if not sicher then   -- die hoechste Fassung, die mindestens zwei Spieler erreichen
        local l = {}; for _, x in pairs(F.gemeldet) do l[#l + 1] = x end table.sort(l, function(a, b) return F.lies(a) > F.lies(b) end); sicher = l[2]
    end
    if sicher and (not F.neuere() or F.lies(sicher) > F.lies(F.neuere())) then F.db().bekannt = sicher; F.sage() end
end
local function sende(text, weg) if C_ChatInfo and C_ChatInfo.SendAddonMessage and not (C_ChatInfo.InChatMessagingLockdown and rein(K.sicher(C_ChatInfo.InChatMessagingLockdown)) == true) then pcall(C_ChatInfo.SendAddonMessage, PRE, text, weg) end end
local function gruppe() if not IsInGroup() then return end return (LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)) and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY" end
local zuletzt, antwort = {}, {}
function F.frage(weg) if not weg or F.db().aus then return end local j = GetTime(); if zuletzt[weg] and j - zuletzt[weg] < 120 then return end zuletzt[weg] = j; sende("Q~" .. K.VERSION, weg) end
local function antworte(weg)   -- einer genuegt: wer zuerst dran ist, die anderen schweigen
    if antwort[weg] then return end antwort[weg] = true
    C_Timer.After(1 + math.random() * 6, function() if antwort[weg] == true then sende("V~" .. K.VERSION, weg) end antwort[weg] = nil end)
end
local WEGE = { GUILD = true, PARTY = true, RAID = true, INSTANCE_CHAT = true }
local stimmen = {}
function F.empfang(text, art, von)
    text, art, von = rein(text), rein(art), rein(von); if type(text) ~= "string" or type(von) ~= "string" or not WEGE[art] then return end
    local was, v = text:match("^(%u)~([%d%.]+)$"); local n = (was == "Q" or was == "V") and F.lies(v); if not n then return end
    local name = P.netz.name(von) or von; if name == P.ich() then return end
    if n > MEINE then melde(v, name, art == "GUILD" and P.netz.gildenRang(name) or nil) end
    -- Geschwiegen wird erst nach zwei Antworten: Zwei Stimmen braucht der andere, damit er es glaubt
    if was == "V" and n >= MEINE and antwort[art] then stimmen[art] = (stimmen[art] or 0) + 1; if stimmen[art] >= 2 then antwort[art] = false end end
    if was == "Q" and n < MEINE then stimmen[art] = 0; antworte(art == "RAID" and "RAID" or art) end
end

-- "Neu in dieser Fassung": einmal nach dem Einspielen, nicht beim allerersten Mal ----------------------------------------------------------------------
local w
function F.neuesSeit(alt)   -- alles, was seit der zuletzt gesehenen Fassung dazukam, Neuestes zuerst; hoechstens drei Fassungen, damit es kurz bleibt
    local v, l = {}, {}; for n in pairs(F.NEU) do if F.lies(n) <= MEINE and (alt == nil or F.lies(n) > alt) then v[#v + 1] = n end end table.sort(v, function(a, b) return F.lies(a) > F.lies(b) end)
    for i = 1, math.min(3, #v) do for _, t in ipairs(F.NEU[v[i]]) do l[#l + 1] = t end end return l
end
function F.zeigeNeues(v, alt)
    local l = v and F.NEU[v] or F.neuesSeit(alt or MEINE - 1); if not l or #l == 0 then return false end
    if not w then
        w = CreateFrame("Frame", "MichikusaNeues", UIParent, "BackdropTemplate"); K.rand(w); w:SetWidth(460); w:SetPoint("CENTER", 0, 120); w:SetFrameStrata("DIALOG"); w:EnableMouse(true); w:SetMovable(true); w:RegisterForDrag("LeftButton"); w:SetScript("OnDragStart", w.StartMoving); w:SetScript("OnDragStop", w.StopMovingOrSizing)
        local b = w:CreateTexture(nil, "ARTWORK"); b:SetTexture(K.BILDER .. "wappen"); b:SetSize(54, 54); b:SetPoint("TOPLEFT", 18, -18)
        w.t = K.schrift(w, "GameFontNormalLarge", K.GOLD); w.t:SetPoint("TOPLEFT", 86, -26)
        w.s = K.schrift(w, "GameFontHighlight", { 0.96, 0.92, 0.84 }); w.s:SetPoint("TOPLEFT", 86, -54); w.s:SetWidth(350); w.s:SetJustifyH("LEFT"); if w.s.SetSpacing then w.s:SetSpacing(4) end
        w.ok = K.knopf(w, "Alles klar", 130, 24, function() w:Hide() end); w.ok:SetPoint("BOTTOM", 0, 18); if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "MichikusaNeues" end
    end
    w.t:SetText("Neu in Fassung " .. (v or K.VERSION)); w.s:SetText(table.concat(l, "\n\n")); w:SetHeight(math.max(130, 118 + (w.s:GetStringHeight() or 60))); w:Show(); return true
end
local function nachEinspielen()
    local d = F.db(); if d.gesehen == K.VERSION then return end
    if InCombatLockdown() or (IsInInstance and (IsInInstance()) == true) then return end   -- spaeter noch einmal
    local neuling, alt = d.gesehen == nil and not F.warDa, F.lies(d.gesehen) or 0; d.gesehen = K.VERSION
    if not neuling then F.zeigeNeues(nil, alt) end
end

local e = CreateFrame("Frame")
for _, n in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "CHAT_MSG_ADDON", "GROUP_JOINED", "PLAYER_REGEN_ENABLED", "ZONE_CHANGED_NEW_AREA" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, a, b, c, d)
    if ev == "CHAT_MSG_ADDON" then if rein(a) == PRE then F.empfang(b, c, d) end
    elseif ev == "ADDON_LOADED" then if a == "Michikusa" then F.warDa = type(MichikusaDB) == "table" and MichikusaDB.laufFenster ~= nil end   -- war schon einmal da
    elseif ev == "PLAYER_LOGIN" then
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then pcall(C_ChatInfo.RegisterAddonMessagePrefix, PRE) end
        C_Timer.After(8, nachEinspielen); C_Timer.After(22, function() F.sage(); if P.gilde() then F.frage("GUILD") end F.frage(gruppe()) end)
    elseif ev == "GROUP_JOINED" then C_Timer.After(6, function() F.frage(gruppe()) end)
    else if F.wartet then C_Timer.After(3, F.sage) end if F.db().gesehen ~= K.VERSION then C_Timer.After(4, nachEinspielen) end end
end)
if EventRegistry and EventRegistry.RegisterCallback then pcall(EventRegistry.RegisterCallback, EventRegistry, "SetItemRef", function(_, link) if type(link) == "string" and link:find("^addon:Michikusa:fassung") then K.menue(true); K.waehle("start") end end, F) end

-- Menue -----------------------------------------------------------------------------------------------------------------------------------------------
local g = "Neue Fassung"
K.zeile("start", { art = "feld", g = g, t = "Mit WowUp oder von GitHub", s = "", nur = function() local v = F.neuere(); if v then F.zeile.s = ("Neu ist %s. Ins Feld klicken, dann Strg+C, am Mac Cmd+C."):format(v) end return v ~= nil end, inhalt = function() return K.NETZ end, mehr = "update version aktualisieren" }); F.zeile = K.zeilen[#K.zeilen]
K.zeile("start", { art = "feld", g = g, t = "Oder im Gilden-Discord", s = "Dort liegt dieselbe Datei.", nur = function() return F.neuere() ~= nil end, inhalt = function() return K.DISCORD end, mehr = "update version aktualisieren" })

end)(...)
