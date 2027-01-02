-- Michikusa: Gilde beitreten, Freunde einladen, Discord. Eingeladen und geschrieben wird NUR auf einen echten Klick.
-- Ablauf Beitritt: Klick -> Wer-Liste des Spiels nach der Gilde fragen -> unsichtbare Nachricht an bis zu fuenf Mitglieder, die gerade da sind ->
-- wer das Addon hat und einladen darf, bekommt eine kleine Karte. Ohne Namen im Code: Namen der Leitung koennen im Menue stehen (nur auf diesem Rechner).
local K = MichikusaKern
local D = {}
K.gildeBeitritt = D
K.GILDE = { name = "Michikusa no Yado", seite = "A", realm = "PvE" }   -- Allianz, Realm wie im Spiel geschrieben
local PRE = "MICHIGILDE"
D.PAUSE, D.JESPIELER, D.HOECHSTENS = 180, 300, 5
local P = K.planer
local rein = P.rein
local function db() MichikusaDB = MichikusaDB or {}; MichikusaDB.gilde = MichikusaDB.gilde or {}; return MichikusaDB.gilde end
function D.passt()   -- richtige Seite und richtiger Realm?
    return P.seite() == K.GILDE.seite and P.realm() == K.GILDE.realm
end
function D.kannBeitreten() return P.gilde() == nil and D.passt() end
local function schicke(text, an) if C_ChatInfo and C_ChatInfo.SendAddonMessage then local ok, r = pcall(C_ChatInfo.SendAddonMessage, PRE, text, "WHISPER", an); return ok and (r == nil or r == 0 or r == true) end end
local function name(n) n = rein(n); if type(n) ~= "string" then return end n = P.sauberName((n:gsub("%-.*$", ""))); return n end
D.name = name
local function ignoriert(n) return C_FriendList and C_FriendList.IsIgnored and K.sicher(C_FriendList.IsIgnored, n) == true end
D.ignoriert = ignoriert
local function gleich(a, b) return type(a) == "string" and type(b) == "string" and a:lower() == b:lower() end
D.gleich = gleich

-- Bewerber ----------------------------------------------------------------------------------------------------------------------
local suche
local function niemand(grund) suche = nil; D.stand = grund or "Gerade ist niemand da, der dich einladen kann. Schreib uns im Discord, dann holen wir dich dazu."; K.neu() end
local function frageAn(leute)
    suche.leute = leute; local n = 0
    for _, l in ipairs(leute) do if n < D.HOECHSTENS and not gleich(l, P.ich()) then n = n + 1; schicke(("F~%d~%s"):format(UnitLevel("player") or 1, select(2, UnitClass("player")) or "?"), l) end end
    if n == 0 then return niemand() end
    D.stand = "Deine Anfrage ist unterwegs. Das dauert ein paar Sekunden."; K.neu()
    local s = suche; C_Timer.After(12, function() if suche == s and not s.da then niemand("Es ist jemand aus der Gilde da, aber ohne dieses Addon. Du kannst die Person anschreiben oder im Discord fragen.") D.erster = leute[1]; K.neu() end end)
end
function D.beitreten()   -- aus dem Klick
    if not D.kannBeitreten() then return false, "passt nicht" end
    local j = GetTime(); if D.zuletzt and j - D.zuletzt < D.PAUSE then D.stand = ("Du hast eben schon gefragt. In %d Minuten geht es wieder."):format(math.ceil((D.PAUSE - (j - D.zuletzt)) / 60)); K.neu(); return false, "pause" end
    D.zuletzt, D.erster = j, nil; suche = { seit = j }; D.stand = "Ich schaue, wer gerade da ist."; K.neu()
    local fest = {}; for n in (db().leitung or ""):gmatch("[^,;]+") do n = P.sauberName(n:match("^%s*(.-)%s*$")); if n then fest[#fest + 1] = n end end
    if #fest > 0 then frageAn(fest); return true end
    if not (C_FriendList and C_FriendList.SendWho) then niemand(); return true end
    suche.wer = true; pcall(C_FriendList.SetWhoToUi, true)   -- Antwort still an uns, nicht als Liste in den Chat
    if not pcall(C_FriendList.SendWho, ('g-"%s"'):format(K.GILDE.name)) then niemand(); return true end
    local s = suche; C_Timer.After(8, function() if suche == s and s.wer then niemand() end end)
    return true
end
local function werListe()
    if not (suche and suche.wer) then return end
    suche.wer = nil; pcall(C_FriendList.SetWhoToUi, false)
    local l = {}; for i = 1, math.min(50, K.sicher(C_FriendList.GetNumWhoResults) or 0) do local w = K.sicher(C_FriendList.GetWhoInfo, i); local n = w and rein(w.fullName); if type(n) == "string" and rein(w.fullGuildName) == K.GILDE.name then l[#l + 1] = n end end
    if #l == 0 then niemand() else frageAn(l) end
end

-- Mitglied: kleine Karte ----------------------------------------------------------------------------------------------------------------
local wartend, gesehen, karte = {}, {}, nil
D.wartend = wartend
local function darfEinladen() return P.gilde() == K.GILDE.name and (not CanGuildInvite or CanGuildInvite() == true) end
local function stoert() return InCombatLockdown() or (IsInInstance and (IsInInstance()) == true) end
local function baueKarte()
    karte = CreateFrame("Frame", "MichikusaBeitritt", UIParent, "BackdropTemplate"); K.rand(karte); karte:SetSize(360, 128); karte:SetPoint("TOP", 0, -170); karte:SetFrameStrata("HIGH"); karte:EnableMouse(true); karte:Hide()
    local w = karte:CreateTexture(nil, "ARTWORK"); w:SetTexture(K.BILDER .. "wappen"); w:SetSize(54, 54); w:SetPoint("TOPLEFT", 18, -18)
    karte.n = K.schrift(karte, "GameFontNormal", K.GOLD); karte.n:SetPoint("TOPLEFT", 84, -22); karte.n:SetWidth(256)
    karte.s = K.schrift(karte, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); karte.s:SetPoint("TOPLEFT", 84, -44); karte.s:SetWidth(256)
    karte.ja = K.knopf(karte, "Einladen", 100, 24, function() local b = table.remove(wartend, 1); if b then D.einladen(b.name) end D.zeige() end); karte.ja:SetPoint("BOTTOMLEFT", 20, 18)
    karte.spaeter = K.knopf(karte, "Später", 100, 24, function() local b = table.remove(wartend, 1); if b then b.ab = GetTime() + 600; wartend[#wartend + 1] = b end D.zeige() end); karte.spaeter:SetPoint("BOTTOM", 0, 18)
    karte.nein = K.knopf(karte, "Ablehnen", 100, 24, function() local b = table.remove(wartend, 1); if b then gesehen[b.name:lower()] = GetTime() + 3600; schicke("N", b.voll) end D.zeige() end); karte.nein:SetPoint("BOTTOMRIGHT", -20, 18)
end
function D.zeige()
    local b
    for i, x in ipairs(wartend) do if not x.ab or x.ab <= GetTime() then b = table.remove(wartend, i); table.insert(wartend, 1, b) break end end
    if not b or db().ohneKarte or stoert() then if karte then karte:Hide() end return false end
    if not karte then baueKarte() end
    local k = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[b.klasse]; karte.n:SetText(b.name .. " möchte beitreten"); karte.s:SetText((b.stufe and "Stufe " .. b.stufe or "") .. (k and ", " .. k or "") .. ". Einladen kannst nur du selbst mit einem Klick."); karte:Show()
    return true
end
function D.einladen(n)   -- nur aus einem Klick
    local g = C_GuildInfo and C_GuildInfo.Invite or GuildInvite
    if g and n then pcall(g, n); K.sag("Einladung an " .. n .. " ist raus.") end
end
local function anfrage(voll, stufe, klasse)
    local n = name(voll); if not n or not darfEinladen() or db().ohneKarte or ignoriert(voll) then return end
    local j = GetTime(); local s = n:lower(); if gesehen[s] and gesehen[s] > j then return end
    gesehen[s] = j + D.JESPIELER; if #wartend >= 10 then return end
    wartend[#wartend + 1] = { name = n, voll = voll, stufe = P.ganz(stufe, 1, 60), klasse = type(klasse) == "string" and klasse:match("^%u+$") }
    schicke("D", voll); D.zeige()
end

-- Freunde einladen --------------------------------------------------------------------------------------------------------------------------
function D.freund(n)
    n = P.sauberName(n or ""); if not n then local t = UnitIsPlayer and UnitIsPlayer("target") and name(P.voll("target")); n = t end
    if not n then K.sag("Schreib einen Namen in das Feld oder nimm den Spieler ins Ziel.") return end
    if not P.gilde() then K.sag("Du bist in keiner Gilde.") return end
    if CanGuildInvite and not CanGuildInvite() then K.sag("Dein Rang in der Gilde darf nicht einladen. Frag jemanden aus der Leitung.") return end
    D.einladen(n)
end

local e = CreateFrame("Frame")
for _, n in ipairs({ "PLAYER_LOGIN", "CHAT_MSG_ADDON", "WHO_LIST_UPDATE", "PLAYER_REGEN_ENABLED", "ZONE_CHANGED_NEW_AREA" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, pre, text, art, von)
    if ev == "PLAYER_LOGIN" then if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then pcall(C_ChatInfo.RegisterAddonMessagePrefix, PRE) end
    elseif ev == "WHO_LIST_UPDATE" then werListe()
    elseif ev == "CHAT_MSG_ADDON" then
        pre, text, art, von = rein(pre), rein(text), rein(art), rein(von); if pre ~= PRE or art ~= "WHISPER" or type(text) ~= "string" or type(von) ~= "string" then return end
        local a, b, c = strsplit("~", text)
        if a == "F" then anfrage(von, b, c)
        elseif a == "D" and suche then suche.da = true; D.stand = "Deine Anfrage ist angekommen. Sobald jemand auf Einladen klickt, fragt dich das Spiel."; K.neu()
        elseif a == "N" and suche then niemand("Im Moment klappt es leider nicht. Schreib uns gern im Discord.") end
    elseif #wartend > 0 then C_Timer.After(2, D.zeige) end
end)

-- Zeilen im Menue ----------------------------------------------------------------------------------------------------------------------------
local g = "Unsere Gilde"
K.zeile("gruppe", { art = "knopf", g = g, t = "Gilde beitreten", s = "Fragt jemanden aus der Gilde, der gerade da ist. Du wirst dann eingeladen.", knopf = "Beitreten", nur = D.kannBeitreten, klick = D.beitreten, mehr = "michikusa einladen" })
K.zeile("gruppe", { art = "text", g = g, t = "Deine Anfrage", s = "", nur = function() local z = D.zeile; if z then z.s = D.stand or "" end return D.stand ~= nil and D.kannBeitreten() end }); D.zeile = K.zeilen[#K.zeilen]
K.zeile("gruppe", { art = "eingabe", g = g, t = "Freunde einladen", s = "Name eintippen oder Spieler ins Ziel nehmen.", knopf = "Einladen", nur = function() return P.gilde() ~= nil end, klick = D.freund, mehr = "gilde einladen freund" })
K.zeile("gruppe", { art = "knopf", g = g, t = "Gilde vorstellen", s = "Legt den fertigen Text in den Kanal Allgemein. Abschicken tust du selbst mit Enter.", knopf = "In den Chat", nur = function() return K.werben ~= nil and K.werben.knopf() end, klick = function() if K.werben.klick() and MichikusaMenue then MichikusaMenue:Hide() end end, mehr = "werben werbung mitglieder suchen" })
K.zeile("gruppe", { art = "knopf", g = g, t = "Text zum Vorstellen ändern", s = "Name, Gilde und Discord füllt das Addon selbst aus.", knopf = "Ändern", nur = function() return K.werben ~= nil and K.werben.knopf() end, klick = function() K.werben.aendern() end, mehr = "werben" })
K.zeile("gruppe", { art = "feld", g = g, t = "Discord der Gilde", s = "Ins Feld klicken, dann Strg+C, am Mac Cmd+C.", inhalt = function() return K.DISCORD end, mehr = "adresse link" })
K.zeile("gruppe", { art = "schalter", g = g, t = "Beitrittswünsche zeigen", s = "Eine kleine Karte, wenn jemand in die Gilde möchte. Nie im Kampf oder Dungeon.", nur = darfEinladen, get = function() return not db().ohneKarte end, set = function(v) db().ohneKarte = not v or nil; if v then D.zeige() elseif karte then karte:Hide() end end, werk = function() db().ohneKarte = nil end })

-- Paket fuer alle: Der Standort in der Gilde ist ab Werk aus. Gefragt wird einmal, geantwortet mit einem Klick; vorher wird nichts gesendet.
local frage
local function karteWert() local q = type(OneForAllDB) == "table" and OneForAllDB.qol; if type(q) == "table" then return q.guildMap end end
function D.mussFragen() return K.OEFFENTLICH == true and K.an("OneForAll") and P.gilde() ~= nil and karteWert() == nil and db().karteGefragt == nil end
local function antwort(ja) db().karteGefragt = true; K.teil("OneForAll").ns.QoL.Set("guildMap", ja); frage:Hide(); K.sag(ja and "Deine Gilde sieht dich jetzt auf der Karte, und du siehst sie." or "Dein Standort bleibt bei dir."); if K.neu then K.neu() end end
function D.frageKarte()
    if not D.mussFragen() or stoert() then if frage then frage:Hide() end return false end
    if not frage then
        frage = CreateFrame("Frame", "MichikusaStandort", UIParent, "BackdropTemplate"); K.rand(frage); frage:SetSize(430, 156); frage:SetPoint("TOP", 0, -170); frage:SetFrameStrata("DIALOG"); frage:EnableMouse(true)
        local w = frage:CreateTexture(nil, "ARTWORK"); w:SetTexture(K.BILDER .. "wappen"); w:SetSize(54, 54); w:SetPoint("TOPLEFT", 18, -20)
        local n = K.schrift(frage, "GameFontNormal", K.GOLD); n:SetPoint("TOPLEFT", 86, -22); n:SetWidth(322); n:SetText("Darf deine Gilde deinen Standort sehen?")
        local s = K.schrift(frage, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); s:SetPoint("TOPLEFT", 86, -46); s:SetWidth(322); s:SetText("Bei Ja erscheinst du als Punkt auf der Karte aller Mitglieder, die dieses Addon haben, und du siehst sie. Bei Nein wird dein Standort nicht gesendet. Ändern kannst du das jederzeit unter /michi, Gruppe und Gilde.")
        frage.ja = K.knopf(frage, "Ja, zeigen", 150, 24, function() antwort(true) end); frage.ja:SetPoint("BOTTOMLEFT", 50, 18)
        frage.nein = K.knopf(frage, "Nein", 150, 24, function() antwort(false) end); frage.nein:SetPoint("BOTTOMRIGHT", -50, 18)
    end
    frage:Show(); return true
end
if K.OEFFENTLICH then
    local e2 = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "PLAYER_GUILD_UPDATE", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "ZONE_CHANGED_NEW_AREA" }) do pcall(e2.RegisterEvent, e2, n) end
    e2:SetScript("OnEvent", function(_, ev) if ev == "PLAYER_REGEN_DISABLED" then if frage then frage:Hide() end else C_Timer.After(ev == "PLAYER_LOGIN" and 10 or 3, D.frageKarte) end end)
end
