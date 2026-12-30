-- Michikusa: Leitfaden-Anzeige. Wir liefern KEINE fremden Leitfaeden mit. Texte kommen nur von dir: selbst schreiben, einfuegen oder aus deinen Quests bauen lassen.
-- Schreibweise, eine Zeile je Schritt:  # Titel   annehmen 65   fertig 65   abgeben 65   stufe 12   gehe 1436 45.2 60.1 Name   sonst freier Text
-- Verstanden werden auch die ueblichen Kuerzel im Text: [QA65] annehmen, [QC65] fertig machen, [QT65] abgeben, [G45.2,60.1 Westfall] hingehen, [L12] Stufe
local K = MichikusaKern
local P, Q, Z = K.planer, K.quest, K.zusatz
local rein = P.rein
local L = {}
K.leitfaden = L
local GRENZE = { text = 200000, schritte = 3000, zahl = 40 }
local function db() local d = Z.db(); d.leitfaeden = d.leitfaeden or {}; return d.leitfaeden end
local function cdb() local d = P.cdb(); d.leitfaden = d.leitfaden or { stand = {} }; return d.leitfaden end
local function ruf(f, ...) if type(f) ~= "function" then return end local ok, a = pcall(f, ...); if ok then return rein(a) end end
local function karteNummer(name)   -- Gebiet nach Namen, einmal aus den Karten des Spiels gelesen
    if not L.karten then L.karten = {}; for k = 1411, 1500 do local n = Q.gebiet(k); if n then L.karten[n:lower()] = L.karten[n:lower()] or k end end end
    return name and L.karten[name:lower()] or nil
end
local WORT = { annehmen = "an", fertig = "fertig", abgeben = "ab" }
local KURZ = { QA = "an", QC = "fertig", QT = "ab" }
function L.lies(text)   -- gibt { titel, schritte } oder nil und den Grund
    if type(text) ~= "string" or #text > GRENZE.text then return nil, "Der Text ist zu lang." end
    local r, letzte = { titel = "", schritte = {} }, nil
    for z in (text:gsub("\r", "") .. "\n"):gmatch("([^\n]*)\n") do
        z = z:match("^%s*(.-)%s*$")
        if z:sub(1, 1) == "#" then if r.titel == "" then r.titel = P.sauber(z:sub(2), 60) end
        elseif z:match("^%[N%s") and r.titel == "" then r.titel = P.sauber(z:match("^%[N%s*(.-)%]") or "", 60)
        elseif z ~= "" and z:sub(1, 2) ~= "--" and not z:match("^%[[ND]%s") then
            local s = { akt = {} }; local w, id = z:lower():match("^(%a+)%s+(%d+)%s*$")
            if WORT[w or ""] then s.akt[1] = { WORT[w], tonumber(id) }
            elseif w == "stufe" then s.akt[1] = { "stufe", tonumber(id) }
            else
                local k, x, y, n = z:match("^[Gg]ehe%s+(%d+)%s+([%d.]+)%s+([%d.]+)%s*(.*)$")
                if k and tonumber(x) and tonumber(y) then s.ort = { k = tonumber(k), x = tonumber(x) / 100, y = tonumber(y) / 100, name = P.sauber(n ~= "" and n or "Punkt", 60) }
                else
                    local t = z:gsub("%[(Q[ACT])%s*(%d+)[^%]]*%]", function(a, nr) s.akt[#s.akt + 1] = { KURZ[a], tonumber(nr) } return "„" .. Q.name(tonumber(nr)) .. "“" end)
                    t = t:gsub("%[G%s*([%d.]+)%s*,%s*([%d.]+)%s*([^%]]*)%]", function(a, b, g)
                        local kn = karteNummer((g:match("^%s*(.-)%s*$"))) or letzte; a, b = tonumber(a), tonumber(b)
                        if kn and a and b then letzte = kn; s.ort = { k = kn, x = a / 100, y = b / 100, name = "Punkt" } end return ""
                    end)
                    t = t:gsub("%[L%s*(%d+)%s*%]", function(a) s.akt[#s.akt + 1] = { "stufe", tonumber(a) } return "Stufe " .. a end)
                    s.t = P.sauber((t:gsub("%[[^%]]*%]", "")), 240)
                end
            end
            if s.ort and (s.ort.x > 1 or s.ort.y > 1) then s.ort = nil end
            if #s.akt > 0 or s.ort or s.t and s.t ~= "" then r.schritte[#r.schritte + 1] = s end
            if #r.schritte > GRENZE.schritte then return nil, "Der Leitfaden hat zu viele Schritte." end
        end
    end
    if #r.schritte == 0 then return nil, "Darin steht kein Schritt." end
    if r.titel == "" then r.titel = "Mein Leitfaden" end return r
end
function L.erledigt(s)   -- true, wenn das Spiel sagt: gemacht. Freier Text wird von Hand abgehakt.
    if #s.akt == 0 then return false end
    for _, a in ipairs(s.akt) do
        local id = a[2]; local ja
        if a[1] == "stufe" then ja = (UnitLevel("player") or 1) >= id
        elseif ruf(C_QuestLog.IsQuestFlaggedCompleted, id) == true then ja = true
        elseif a[1] == "an" then ja = ruf(C_QuestLog.GetLogIndexForQuestID, id) ~= nil
        elseif a[1] == "fertig" then ja = ruf(C_QuestLog.GetLogIndexForQuestID, id) ~= nil and ruf(C_QuestLog.IsComplete, id) == true end
        if not ja then return false end
    end
    return true
end
function L.passt(s)   -- Quests anderer Klassen, Voelker oder der anderen Seite ueberspringen
    local p = Q.ich(); for _, a in ipairs(s.akt) do if a[1] ~= "stufe" then local z = Q.rechne(p, a[2]).s; if z == "klasse" or z == "volk" or z == "seite" then return false end end end return true
end
function L.text(s)
    if s.t and s.t ~= "" then return s.t end
    if s.ort then return "Geh zu " .. s.ort.name .. (Q.gebiet(s.ort.k) and " (" .. Q.gebiet(s.ort.k) .. ")" or "") end
    local a = s.akt[1]; if not a then return "" end
    if a[1] == "stufe" then return "Erreiche Stufe " .. a[2] end
    local n = "„" .. Q.name(a[2]) .. "“"; local o = a[1] == "an" and Q.fundort(a[2])
    return (a[1] == "an" and "Nimm " .. n .. " an" or a[1] == "ab" and "Gib " .. n .. " ab" or "Erledige " .. n) .. (o and ", bei " .. Q.wo(o) or "") .. "."
end
function L.ort(s) if s.ort then return s.ort end local a = s.akt[1]; return a and a[1] == "an" and Q.fundort(a[2]) or nil end

-- Bauen lassen -------------------------------------------------------------------------------------------------------------------
function L.ausQuestlog()
    local z = { "# Meine Quests" }; for _, q in ipairs(Q.meineQuests()) do z[#z + 1] = "fertig " .. q.id; z[#z + 1] = "abgeben " .. q.id end return #z > 1 and table.concat(z, "\n") or nil
end
function L.ausReihe(id) local z = { "# " .. Q.name(id) }; for _, v in ipairs((Q.reihe(Q.ich(), id))) do z[#z + 1] = "annehmen " .. v; z[#z + 1] = "fertig " .. v; z[#z + 1] = "abgeben " .. v end return table.concat(z, "\n") end
function L.speichere(text)
    local g, warum = L.lies(text); if not g then return nil, warum end
    local l = db(); for i, x in ipairs(l) do if x.titel == g.titel then x.text = text; L.waehle(i) return i end end
    if #l >= GRENZE.zahl then return nil, "Mehr als 40 Leitfäden gehen nicht." end l[#l + 1] = { titel = g.titel, text = text }; L.waehle(#l); return #l
end

-- Ablauf --------------------------------------------------------------------------------------------------------------------------------
local jetzt
function L.waehle(i) local x = db()[i]; jetzt = x and L.lies(x.text) or nil; local c = cdb(); c.titel = x and x.titel or nil; if x then c.stand[x.titel] = c.stand[x.titel] or 1 end; L.weiter(0) end
function L.blaettere(d) local n, l = 0, db(); if #l == 0 then return end for i, x in ipairs(l) do if x.titel == cdb().titel then n = i end end L.waehle((n - 1 + d) % #l + 1) end
function L.jetzt() if not jetzt and cdb().titel then for i, x in ipairs(db()) do if x.titel == cdb().titel then L.waehle(i) end end end return jetzt end
function L.stelle() local g = L.jetzt(); return g and math.max(1, math.min(#g.schritte + 1, cdb().stand[g.titel] or 1)) or 1 end
function L.weiter(d)   -- d = 1 von Hand abhaken, -1 zurueck, 0 nur nachsehen; Erledigtes wird uebersprungen, ausser beim Zurueckgehen
    local g = jetzt; if not g then return end
    local i = math.max(1, math.min(#g.schritte + 1, (cdb().stand[g.titel] or 1) + d))
    if d >= 0 then while g.schritte[i] and (L.erledigt(g.schritte[i]) or not L.passt(g.schritte[i])) do i = i + 1 end end
    local neu = cdb().stand[g.titel] ~= i; cdb().stand[g.titel] = i; if L.male then L.male() end return neu
end
function L.loesche() local c = cdb(); for i, x in ipairs(db()) do if x.titel == c.titel then table.remove(db(), i) break end end if c.titel then c.stand[c.titel] = nil end c.titel, jetzt = nil, nil; if L.male then L.male() end end

-- Fenster ----------------------------------------------------------------------------------------------------------------------------------
local f
local function baue()
    f = CreateFrame("Frame", "MichikusaLeitfaden", UIParent, "BackdropTemplate"); K.rand(f); f:SetSize(340, 250)
    local p = Z.db().leitfadenPlatz; if p then f:SetPoint(p[1], UIParent, p[1], p[2], p[3]) else f:SetPoint("LEFT", 30, -60) end
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function() f:StopMovingOrSizing(); local a, _, _, x, y = f:GetPoint(1); Z.db().leitfadenPlatz = { a, x, y } end)
    f.links = K.knopf(f, "<", 22, 20, function() L.blaettere(-1) end); f.links:SetPoint("TOPLEFT", 16, -14); f.rechts = K.knopf(f, ">", 22, 20, function() L.blaettere(1) end); f.rechts:SetPoint("TOPRIGHT", -34, -14)
    f.n = K.schrift(f, "GameFontNormal", K.GOLD); f.n:SetPoint("TOPLEFT", 42, -17); f.n:SetWidth(238); f.n:SetWordWrap(false); f.n:SetJustifyH("CENTER")
    f.x = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.x:SetSize(26, 26); f.x:SetPoint("TOPRIGHT", -5, -5); f.x:SetScript("OnClick", function() f:Hide() end)
    f.s = K.schrift(f, "GameFontHighlight", { 0.96, 0.92, 0.84 }); f.s:SetPoint("TOPLEFT", 18, -44); f.s:SetWidth(304); f.s:SetWordWrap(true)
    f.d = K.schrift(f, "GameFontHighlightSmall", { 0.66, 0.62, 0.55 }); f.d:SetText("Danach:"); f.p = {}
    for i = 1, 3 do local a, b = K.schrift(f, "GameFontHighlightSmall", { 0.66, 0.62, 0.55 }), K.schrift(f, "GameFontHighlightSmall", { 0.66, 0.62, 0.55 }); a:SetText("•"); b:SetWidth(290); b:SetWordWrap(true); f.p[i] = { a, b } end
    f.vor = K.knopf(f, "Zurück", 78, 22, function() L.weiter(-1) end); f.vor:SetPoint("BOTTOMLEFT", 16, 16)
    f.weg = K.knopf(f, "Dorthin führen", 116, 22, function() local s = jetzt and jetzt.schritte[L.stelle()]; local o = s and L.ort(s); if o then Q.fuehre(o, s.akt[1] and s.akt[1][2] or 0) end end); f.weg:SetPoint("BOTTOMLEFT", 98, 16)
    f.nach = K.knopf(f, "Erledigt", 100, 22, function() L.weiter(1) end); f.nach:SetPoint("BOTTOMRIGHT", -16, 16); f:Hide()
end
function L.male()
    if not f or not f:IsShown() then return end
    local g = L.jetzt(); f.links:SetShown(#db() > 1); f.rechts:SetShown(#db() > 1)
    if not g then f.n:SetText("Leitfaden"); f.s:SetText("Noch kein Leitfaden gewählt. Im Menü unter Quests kannst du einen anlegen."); f.d:Hide(); for _, x in ipairs(f.p) do x[1]:Hide(); x[2]:Hide() end f.weg:SetEnabled(false); f.nach:SetEnabled(false); f.vor:SetEnabled(false); f:SetHeight(130) return end
    local i = L.stelle(); local s = g.schritte[i]; f.n:SetText(("%s, %d von %d"):format(g.titel, math.min(i, #g.schritte), #g.schritte)); f.vor:SetEnabled(i > 1); f.nach:SetEnabled(s ~= nil); f.weg:SetEnabled(s ~= nil and L.ort(s) ~= nil)
    f.s:SetText(s and L.text(s) or "Geschafft! Alle Schritte sind erledigt.")
    local n = {}; for k = i + 1, #g.schritte do if #n >= 3 then break end local y = g.schritte[k]; if not L.erledigt(y) and L.passt(y) then n[#n + 1] = L.text(y) end end
    f.d:ClearAllPoints(); f.d:SetPoint("TOPLEFT", 18, -56 - (f.s:GetStringHeight() or 14)); f.d:SetShown(#n > 0); local y = -56 - (f.s:GetStringHeight() or 14) - 16
    for k, x in ipairs(f.p) do x[1]:SetShown(n[k] ~= nil); x[2]:SetShown(n[k] ~= nil); if n[k] then x[2]:SetText(n[k]); x[1]:ClearAllPoints(); x[1]:SetPoint("TOPLEFT", 18, y); x[2]:ClearAllPoints(); x[2]:SetPoint("TOPLEFT", 30, y); y = y - (x[2]:GetStringHeight() or 12) - 3 end end
    f:SetHeight(math.max(130, -y + 54))
end
function L.anwenden() if Z.an("leitfaden") then if not f then baue() end f:Show(); L.jetzt(); L.weiter(0); L.male() elseif f then f:Hide() end end
function L.schreiben(text)
    P.kopierFenster("Leitfaden", "Eine Zeile je Schritt: annehmen 65, fertig 65, abgeben 65, stufe 12, gehe 1436 45 60 Name. Füge nur Texte ein, die du benutzen darfst.", text or "# Mein Leitfaden\n", "Speichern", function(t)
        local ok, w = L.speichere(t); if ok then MichikusaText:Hide(); K.sag("Leitfaden gespeichert."); L.anwenden(); K.neu() else K.sag(w) end
    end)
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "PLAYER_LEVEL_UP" }) do pcall(e.RegisterEvent, e, n) end
local function daSein()   -- "gehe" gilt als erledigt, wenn man dort steht
    local s = Z.an("leitfaden") and f and f:IsShown() and jetzt and jetzt.schritte[L.stelle()]; if not (s and s.ort and #s.akt == 0) then return end
    local k = K.sicher(C_Map.GetBestMapForUnit, "player"); local p = k == s.ort.k and K.sicher(C_Map.GetPlayerMapPosition, k, "player"); local x, y = p and rein(p.x), p and rein(p.y)
    if x and y and math.abs(x - s.ort.x) < 0.012 and math.abs(y - s.ort.y) < 0.018 then L.weiter(1) end
end
L.daSein = daSein
e:SetScript("OnEvent", function(_, ev)
    if ev == "PLAYER_LOGIN" then if Z.an("leitfaden") then L.anwenden() end C_Timer.NewTicker(1, function() K.sicher(daSein) end)
    elseif Z.an("leitfaden") and not L.plan then L.plan = true; C_Timer.After(0.5, function() L.plan = nil; K.sicher(L.weiter, 0) end) end
end)
