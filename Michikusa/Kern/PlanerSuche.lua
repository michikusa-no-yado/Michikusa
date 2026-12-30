-- Michikusa: Mitspieler suchen (Gruppensuche des Spiels, Chat), Antworten per Fluestern, Text fuer Discord, Erinnerungen, Gruppe einladen.
-- Nichts davon sendet, sucht oder traegt etwas ein ohne echten Klick.
local K = MichikusaKern
local P = K.planer
local S = {}
P.suche = S
S.PAUSE, S.FENSTER = 120, 3600   -- Sekunden zwischen zwei Suchen; so lange zaehlen Antworten
local rein = P.rein
local WORT = { T = { "Tank", "Tanks" }, H = { "Heiler", "Heiler" }, S = { "Schaden", "Schaden" } }
local function ort(t) return t.ort ~= "" and t.ort or t.titel ~= "" and t.titel or P.ART[t.art][1] end
local function wann(z) local d, h = date("*t", z), date("*t", GetServerTime()); local m = date("*t", GetServerTime() + 86400); local tag = d.yday == h.yday and d.year == h.year and "heute" or d.yday == m.yday and d.year == m.year and "morgen" or P.uhr(z):match("^(.-),"); return tag .. " " .. d.hour .. (d.min > 0 and (":%02d"):format(d.min) or "") .. " Uhr" end
S.ort, S.wann = ort, wann
-- hoechstens 255 Bytes; Umlaute zaehlen doppelt. Erst faellt die Stufe weg, dann das lange Beispiel.
function S.text(t)
    local st, l, bsp = P.stand(t), {}, {}
    for _, r in ipairs(P.ROLLE) do local n = st.fehlt[r[1]]; if n > 0 then l[#l + 1] = n .. " " .. WORT[r[1]][n > 1 and 2 or 1]; bsp[#bsp + 1] = "„dabei " .. (r[1] == "H" and "Heiler" or r[2]) .. "“" end end
    if #l == 0 then return nil, "Alle Plätze sind besetzt." end
    if t.plaetze.T + t.plaetze.H == 0 then   -- ohne Rollen: Leute zum Questen
        local n = st.fehlt.S; local a = ("Suche noch %d %s für %s, %s."):format(n, n == 1 and "Person" or "Leute", ort(t), wann(t.beginn)); local stufe = t.von_st > 1 and (" Stufe %d bis %d."):format(t.von_st, t.bis_st) or ""; local b = " Flüster mir „dabei“."; local q = S.quests(t, 3); q = q and " Quests: " .. q .. "." or ""
        for _, v in ipairs({ a .. stufe .. q .. b, a .. q .. b, a .. stufe .. b, a .. b, a }) do if #v <= 255 then return v end end return P.sauber(a, 120)
    end
    local wer = #l > 1 and table.concat(l, ", ", 1, #l - 1) .. " und " .. l[#l] or l[1]
    local a = ("Suche %s für %s, %s."):format(wer, ort(t), wann(t.beginn)); local stufe = t.von_st > 1 and (" Stufe %d bis %d."):format(t.von_st, t.bis_st) or ""; local b = " Flüster mir " .. (#bsp > 1 and table.concat(bsp, ", ", 1, #bsp - 1) .. " oder " .. bsp[#bsp] or bsp[1]) .. "."
    local q = S.quests(t, 2); q = q and " Quests: " .. q .. "." or ""
    for _, v in ipairs({ a .. stufe .. q .. b, a .. stufe .. b, a .. b, a .. " Flüster mir „dabei“.", a }) do if #v <= 255 then return v end end
    return P.sauber(a, 120)
end
function S.quests(t, n) local l = {}; for i, id in ipairs(t.quests or {}) do if i <= n then l[i] = K.quest.name(id) end end return #l > 0 and table.concat(l, ", ") .. (#t.quests > n and " und " .. #t.quests - n .. " weitere" or "") or nil end
function S.kanaele()   -- die Kanaele, in denen man wirklich ist; "Suche nach Gruppe" zuerst
    local l, r = { GetChannelList() }, {}
    for i = 1, #l, 3 do local nr, n = rein(l[i]), rein(l[i + 1]); if type(nr) == "number" and type(n) == "string" and not l[i + 2] then local k = n:lower(); r[#r + 1] = { nr = nr, name = n, art = "CHANNEL", vor = (k:find("suche", 1, true) or k:find("lookingforgroup", 1, true) or k:find("lfg", 1, true)) and 1 or 2 } end end
    if P.gilde() then r[#r + 1] = { name = "Gildenchat", art = "GUILD", vor = 3 } end
    table.sort(r, function(a, b) if a.vor ~= b.vor then return a.vor < b.vor end return (a.nr or 99) < (b.nr or 99) end)
    return r
end
local function merke(t) S.offen = S.offen or {}; S.offen[t.id] = { raum = t.raum, bis = GetTime() + S.FENSTER } end
S.merke = merke
function P.sucheFenster(t)
    local text, warum = S.text(t); if not text then K.sag(warum) return end
    local l, i = S.kanaele(), 1; if #l == 0 then K.sag("Du bist gerade in keinem Kanal, in dem man suchen kann.") return end
    local f; local function wort() local k = l[i]; return "Senden in " .. (k.nr and "/" .. k.nr .. " " or "") .. k.name end
    f = P.kopierFenster("Im Chat suchen", "So steht es gleich für alle lesbar im Chat. Du kannst den Text vorher ändern. Mit den Pfeilen wählst du den Kanal.", text, wort(), function(neu)
        neu = P.sauber(neu, 250); if neu == "" then return end if #neu > 255 then K.sag("Der Text ist zu lang. Bitte etwas kürzen.") return end
        local j = GetTime(); if S.zuletzt and j - S.zuletzt < S.PAUSE then K.sag(("Bitte noch %d Sekunden warten, damit der Chat ruhig bleibt."):format(math.ceil(S.PAUSE - (j - S.zuletzt)))) return end
        S.zuletzt = j; merke(t); local k = l[i]; (C_ChatInfo.SendChatMessage or SendChatMessage)(neu, k.art, nil, k.nr); f:Hide()   -- mitten im echten Klick, sonst verbietet es das Spiel
    end, true)
    f.vorK:SetScript("OnClick", function() i = (i - 2) % #l + 1; f.tu:SetText(wort()) end); f.nachK:SetScript("OnClick", function() i = i % #l + 1; f.tu:SetText(wort()) end)
end
-- Discord: Zeitstempel zeigt jedem seine Ortszeit
function S.discord(t)
    local st = P.stand(t); local z = { "**" .. (t.titel ~= "" and t.titel or ort(t)) .. "**", "Wann: <t:" .. t.beginn .. ":F> (<t:" .. t.beginn .. ":R>)", "Wo: " .. (t.ort ~= "" and t.ort or P.ART[t.art][1]) .. (t.von_st > 1 and (", Stufe %d bis %d"):format(t.von_st, t.bis_st) or "") }
    for _, r in ipairs(P.ROLLE) do local n = {}; for _, x in ipairs(st.rolle[r[1]]) do n[#n + 1] = x.name end if t.plaetze[r[1]] > 0 then z[#z + 1] = (t.plaetze.T + t.plaetze.H == 0 and "Dabei" or r[2]) .. " " .. #n .. "/" .. t.plaetze[r[1]] .. (#n > 0 and ": " .. table.concat(n, ", ") or "") end end
    if #st.warte > 0 then z[#z + 1] = "Warteliste: " .. table.concat(st.warte, ", ") end
    local q = S.quests(t, 6); if q then z[#z + 1] = "Quests: " .. q end
    if t.notiz ~= "" then z[#z + 1] = "Notiz: " .. t.notiz end
    z[#z + 1] = "Mitmachen: im Addon Michikusa unter Planer oder hier antworten. " .. K.DISCORD
    return table.concat(z, "\n")
end
function P.discordFenster(t) P.kopierFenster("Text für Discord", "Der Text ist schon markiert. Strg+C (am Mac Cmd+C), dann in Discord einfügen. Dort sieht jeder seine eigene Uhrzeit.", S.discord(t)) end

-- Gruppensuche des Spiels ------------------------------------------------------------------------------------------------------------
-- Das Fenster gehoert dem Spiel. Der gesicherte Knopf reicht den Klick an den Knopf des Spiels weiter; unser Zettel liegt daneben. Eintragen klickt der Spieler dort selbst.
S.KATEGORIE = { "Dungeons", "Schlachtzüge", "Quests und Gebiete", "Eigenes" }
function S.zettel(t) return ("Wähle dort: %s, dann %s.\nDen Text unten kannst du als Kommentar einfügen. Eintragen klickst du dort selbst."):format(S.KATEGORIE[t.art] or "Eigenes", ort(t)), (S.text(t)) or ort(t) end
function S.spielKnopf() for _, n in ipairs({ "LFDMicroButton", "LFGMicroButton" }) do local b = _G[n]; if type(b) == "table" and b.Click then return b end end end
local zettel
function P.baueSuchKnopf(eltern)
    local ziel = S.spielKnopf(); if not ziel or InCombatLockdown() then return end
    local b = CreateFrame("Button", "MichikusaGruppensuche", eltern, "SecureActionButtonTemplate,UIPanelButtonTemplate"); b:SetSize(150, 24); b:SetText("In die Gruppensuche"); b:RegisterForClicks("AnyUp"); b:SetAttribute("type", "click"); b:SetAttribute("useOnKeyDown", false); b:SetAttribute("clickbutton", ziel)
    b:HookScript("OnClick", function() if b.termin then merke(b.termin); S.zeigeZettel(b.termin) end end)
    return b
end
function S.zeigeZettel(t)
    if not zettel then
        zettel = CreateFrame("Frame", "MichikusaZettel", UIParent, "BackdropTemplate"); K.rand(zettel); zettel:SetSize(330, 190); zettel:SetPoint("CENTER", 180, 120); zettel:SetFrameStrata("DIALOG"); zettel:EnableMouse(true); zettel:SetMovable(true); zettel:RegisterForDrag("LeftButton"); zettel:SetScript("OnDragStart", zettel.StartMoving); zettel:SetScript("OnDragStop", zettel.StopMovingOrSizing)
        zettel.n = K.schrift(zettel, "GameFontNormal", K.GOLD); zettel.n:SetPoint("TOPLEFT", 18, -18); zettel.n:SetText("Für die Gruppensuche")
        zettel.s = K.schrift(zettel, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); zettel.s:SetPoint("TOPLEFT", 18, -40); zettel.s:SetWidth(294); zettel.s:SetWordWrap(true)
        zettel.e = CreateFrame("EditBox", nil, zettel, "InputBoxTemplate"); zettel.e:SetSize(284, 22); zettel.e:SetPoint("TOPLEFT", 24, -112); zettel.e:SetAutoFocus(false); zettel.e:SetScript("OnTextChanged", function(e, m) if m then e:SetText(zettel.t); e:HighlightText() end end); zettel.e:SetScript("OnMouseUp", function(e) e:SetFocus(); e:HighlightText() end); zettel.e:SetScript("OnEscapePressed", function() zettel:Hide() end)
        K.knopf(zettel, "Fertig", 110, 24, function() zettel:Hide() end):SetPoint("BOTTOM", 0, 18)
    end
    local a, b = S.zettel(t); zettel.s:SetText(a); zettel.t = b; zettel.e:SetText(b); zettel:Show()
end
-- "Gerade gesucht": liest NUR die Treffer der letzten Suche, die der Spieler im Fenster des Spiels selbst gestartet hat
S.treffer = {}
function S.liesTreffer()
    local L = C_LFGList; if not (L and L.GetFilteredSearchResults and L.GetSearchResultInfo) then return end
    local _, l = L.GetFilteredSearchResults(); local r, stufe = {}, UnitLevel("player") or 1
    for i, id in ipairs(type(l) == "table" and l or {}) do
        if i > 100 then break end
        local x = K.sicher(L.GetSearchResultInfo, id); local wer = x and rein(x.leaderName); local akt = x and rein(x.activityIDs); local a = type(akt) == "table" and akt[1] and K.sicher(L.GetActivityInfoTable, akt[1])
        if type(wer) == "string" and a and rein(x.isDelisted) ~= true and rein(x.hasSelf) ~= true then
            local von, bis, name, n, max = tonumber(rein(a.minLevelSuggestion)) or 0, tonumber(rein(a.maxLevelSuggestion)) or 0, rein(a.fullName), tonumber(rein(x.numMembers)) or 1, tonumber(rein(a.maxNumPlayers)) or 5
            if type(name) == "string" and (bis == 0 or stufe >= von - 1 and stufe <= bis + 1) and n < max then r[#r + 1] = { wer = P.sauber(wer, 40), ort = P.sauber(name, 40), von = von, bis = bis, n = n, max = max } end
        end
    end
    table.sort(r, function(a, b) if a.von ~= b.von then return a.von > b.von end return a.wer < b.wer end); S.treffer = r; K.neu()
end

-- Antworten per Fluestern ---------------------------------------------------------------------------------------------------------
local function abstand(a, b)   -- wie viele Buchstaben sind anders
    if math.abs(#a - #b) > 2 then return 9 end
    local v = {}; for j = 0, #b do v[j] = j end
    for i = 1, #a do local n = { [0] = i }; for j = 1, #b do n[j] = math.min(v[j] + 1, n[j - 1] + 1, v[j - 1] + (a:byte(i) == b:byte(j) and 0 or 1)) end v = n end
    return v[#b]
end
local ROLLEN = { tank = "T", tanke = "T", heiler = "H", heilerin = "H", heilung = "H", heal = "H", healer = "H", schaden = "S", dps = "S", dd = "S", damage = "S" }
local ROLLENWORT = {}; for k in pairs(ROLLEN) do ROLLENWORT[#ROLLENWORT + 1] = k end table.sort(ROLLENWORT)
function S.lies(text)   -- true, Rolle bei einer klaren Zusage, sonst nil
    if type(text) ~= "string" or #text > 120 or text:find("?", 1, true) then return end
    local t = text:lower():gsub("[^%w%s]", " "); local da, rolle, n = false, nil, 0
    for w in t:gmatch("%S+") do
        n = n + 1; if w == "nicht" or w == "nein" or w == "kein" or w == "keine" or w == "leider" then return end
        if #w >= 4 and (abstand(w, "dabei") <= 1 or w == "dabie") then da = true
        elseif ROLLEN[w] then rolle = rolle or ROLLEN[w]
        elseif #w >= 5 then for _, k in ipairs(ROLLENWORT) do if #k >= 5 and abstand(w, k) <= 1 then rolle = rolle or ROLLEN[k] end end end
    end
    if da or rolle and n <= 2 then return true, rolle end
end
local karten, karte, menge = {}, nil, {}
S.karten = karten
local function termine() local l = {}; for id, o in pairs(S.offen or {}) do local t = o.bis > GetTime() and P.hole(o.raum, id); if t and t.beginn > GetServerTime() - 7200 then l[#l + 1] = t else S.offen[id] = nil end end table.sort(l, function(a, b) return a.beginn < b.beginn end) return l end
S.termine = termine
local ALS = { T = "Tank", H = "Heiler", S = "Schaden" }
local function gast(k, t)   -- Zusage fuer jemanden ohne Addon eintragen
    local j = GetServerTime(); if P.legeZusage(t.raum, t.id, k.name, P.pruefeZusage({ a = "ja", r = k.r or "S", z = j, seit = j, gast = true })) then P.sendeZusage(t, k.name) end
    local platz = true; for _, w in ipairs(P.stand(P.hole(t.raum, t.id)).warte) do if w == k.name then platz = false end end
    local satz = platz and ("Schön, du bist dabei! %s, %s. Ich lade dich ein, wenn es losgeht."):format(ort(t), wann(t.beginn)) or ("Danke! %s ist gerade voll, du stehst auf der Warteliste. Ich melde mich."):format(ort(t))
    P.kopierFenster("Antwort an " .. k.name, "Möchtest du das zurückflüstern? Gesendet wird erst mit dem Klick.", satz, "Antwort flüstern", function(neu) neu = P.sauber(neu, 240); if neu ~= "" and #neu <= 255 then (C_ChatInfo.SendChatMessage or SendChatMessage)(neu, "WHISPER", nil, k.voll) end MichikusaText:Hide() end)
    K.neu()
end
local function baue()
    karte = CreateFrame("Frame", "MichikusaAntwort", UIParent, "BackdropTemplate"); K.rand(karte); karte:SetSize(380, 124); karte:SetPoint("TOP", 0, -150); karte:SetFrameStrata("HIGH"); karte:EnableMouse(true); karte:Hide()
    karte.n = K.schrift(karte, "GameFontNormal", K.GOLD); karte.n:SetPoint("TOP", 0, -20); karte.n:SetWidth(340); karte.n:SetJustifyH("CENTER")
    karte.s = K.schrift(karte, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); karte.s:SetPoint("TOP", 0, -44); karte.s:SetWidth(300); karte.s:SetJustifyH("CENTER")
    karte.vor = K.knopf(karte, "<", 24, 22, function() karte.i = (karte.i - 2) % #karte.t + 1; S.male() end); karte.vor:SetPoint("TOPLEFT", 16, -40); karte.nach = K.knopf(karte, ">", 24, 22, function() karte.i = karte.i % #karte.t + 1; S.male() end); karte.nach:SetPoint("TOPRIGHT", -16, -40)
    karte.ja = K.knopf(karte, "Annehmen", 130, 24, function() local k = table.remove(karten, 1); local t = karte.t[karte.i]; if k and t then gast(k, t) end S.zeige() end); karte.ja:SetPoint("BOTTOMLEFT", 40, 18)
    karte.nein = K.knopf(karte, "Ablehnen", 130, 24, function() table.remove(karten, 1); S.zeige() end); karte.nein:SetPoint("BOTTOMRIGHT", -40, 18)
end
function S.male() local k = karten[1]; karte.n:SetText(k.name .. " möchte " .. (k.r and "als " .. ALS[k.r] .. " " or "") .. "mit"); local t = karte.t[karte.i]; karte.s:SetText((#karte.t > 1 and "Zu welchem Termin? " or "") .. ort(t) .. ", " .. wann(t.beginn)); karte.vor:SetShown(#karte.t > 1); karte.nach:SetShown(#karte.t > 1) end
function S.zeige()
    local t = termine(); if #karten == 0 or #t == 0 or InCombatLockdown() then if karte then karte:Hide() end return false end
    if not karte then baue() end
    karte.t, karte.i = t, 1; S.male(); karte:Show(); return true
end
function S.gefluestert(text, von)
    text, von = rein(text), rein(von); if type(von) ~= "string" or #termine() == 0 then return end   -- nur solange eine eigene Suche laeuft
    local da, r = S.lies(text); if not da then return end
    local n = P.sauberName((von:gsub("%-.*$", ""))); if not n or n == P.ich() or K.gildeBeitritt.ignoriert(von) then return end
    local j = GetTime(); if menge[n:lower()] and j - menge[n:lower()] < 30 then return end menge[n:lower()] = j
    for _, k in ipairs(karten) do if k.name == n then k.r = r or k.r return end end
    if #karten >= 15 then return end
    karten[#karten + 1] = { name = n, voll = von, r = r }; S.zeige()
end

-- Erinnerung und Gruppe ----------------------------------------------------------------------------------------------------------------
local gesagt = {}
function S.erinnere()
    if P.db().ohneErinnerung or InCombatLockdown() then return end
    local j = GetServerTime()
    for _, t in ipairs(P.liste()) do
        local ich, rest = t.zusagen[P.ich()], t.beginn - j
        if ich and ich.a == "ja" and rest > 0 and rest <= 1800 then
            local stufe, k = rest <= 600 and 10 or 30, t.id .. t.beginn
            if not gesagt[k] or gesagt[k] > stufe then
                gesagt[k] = stufe; K.sag(("In %d Minuten geht es los: %s."):format(math.max(1, math.floor(rest / 60 + 0.5)), t.titel ~= "" and t.titel or ort(t)))
                local st = P.stand(t); local frei = st.plaetze - st.dabei; if P.istMein(t) and frei > 0 then K.sag((frei == 1 and "Noch ein Platz ist frei." or ("Noch %d Plätze sind frei."):format(frei)) .. " Im Planer kannst du den Termin jetzt in die Gruppensuche stellen.") end
            end
        end
    end
end
function P.ladeEin(t)   -- aus dem Klick des Erstellers
    if not P.istMein(t) then return end
    if InCombatLockdown() then K.sag("Das geht erst nach dem Kampf.") return end
    local st, n = P.stand(t), 0
    for _, r in ipairs(P.ROLLE) do for _, x in ipairs(st.rolle[r[1]]) do if x.name ~= P.ich() then n = n + 1; pcall(C_PartyInfo and C_PartyInfo.InviteUnit or InviteUnit, x.name) end end end
    K.sag(n > 0 and ("%d Einladung%s verschickt."):format(n, n > 1 and "en" or "") .. (n > 4 and " Ab sechs Personen brauchst du einen Schlachtzug." or "") or "Es hat noch niemand außer dir zugesagt.")
end
local e = CreateFrame("Frame")
for _, n in ipairs({ "PLAYER_LOGIN", "CHAT_MSG_WHISPER", "PLAYER_REGEN_ENABLED", "LFG_LIST_SEARCH_RESULTS_RECEIVED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, text, von)
    if ev == "CHAT_MSG_WHISPER" then K.sicher(S.gefluestert, text, von)
    elseif ev == "LFG_LIST_SEARCH_RESULTS_RECEIVED" then C_Timer.After(0.3, function() K.sicher(S.liesTreffer) end)
    elseif ev == "PLAYER_LOGIN" then C_Timer.NewTicker(20, function() K.sicher(S.erinnere) end)
    elseif #karten > 0 then C_Timer.After(1, S.zeige) end
end)
