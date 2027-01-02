if not MichikusaKern.an("Berater") then return end -- Jaeger: Tier ausbilden, wie es sich der Spieler wuenscht (28.12.2026): Beim Tierausbilder kauft man selbst. Ist das Tier noch zu niedrig, blinkt ein
-- Knopf, sobald es die Stufe hat. Ein Klick oeffnet das Ausbildungsfenster, dort steht eine eigene Liste mit zwei Seiten: "noch nicht gelernt" und
-- "bereits gelernt", je Faehigkeit der hoechste Rang, der mit Stufe UND Punkten jetzt geht, darunter klein der naechste. Dieselbe Liste gibt es beim Tierausbilder.
-- WICHTIG: Das Lernen (BuyTrainerService) ist Addons verboten und loest das Fenster "Berater wurde geblockt" aus, auch aus einem echten Klick heraus.
-- Darum lernt hier nie eigener Code. Der Knopf "Ausbilden" an einer Zeile ist ein sicherer Knopf (SecureActionButtonTemplate): Ein Klick darauf klickt erst die
-- passende Zeile des Spiels und dann den Knopf des Spiels, beides fuehrt das Spiel selbst aus. Ein Klick, eine Faehigkeit. Sperrt das Spiel das doch einmal
-- (ADDON_ACTION_FORBIDDEN), merkt sich der Berater das bis zur naechsten Spielfassung, waehlt nur noch die Zeile aus und zeigt auf den Knopf des Spiels.
-- Ab Werk liegt die kurze Liste UEBER der langen des Spiels (Wunsch vom 31.12.2026: nicht fuenfmal Ausdauer). Darunter bleibt alles, wie es ist; "Alle Raenge zeigen" deckt es auf.
-- An Liste, Filter, Auswahl und Knopf des Spiels wird hier nichts veraendert, sonst sperrt das Spiel auch seinen eigenen Knopf.
-- Die Filter des Spiels werden hoechstens einmal und nur bei geschlossenem Fenster alle angeschaltet; gefiltert wird hier.
local WIR, B = MichikusaKern.modul("Berater")
local hol = B.hol
local AUSBILDEN = 5149
-- Nummer des ersten Rangs je Faehigkeit; den Namen in der Sprache des Spiels nennt das Spiel
local NR = { growl = 1853, stamina = 4195, armor = 24547, bite = 17254, claw = 2980, cower = 1747, dash = 23100, dive = 23146, charge = 7370, swipe = 1264727, cobra = 25077, shell = 26065, thunder = 26094, screech = 24424, howl = 24609,
    lightning = 24845, lava = 444680, scorpid = 24641, rend = 1265831, dismember = 1264937, prowl = 24451, arcane = 24495, fire = 24440, frost = 24475, nature = 24494, shadow = 24490,
    dust = 1265907, harass = 23163, mine = 1265059, pinch = 1264745, tendon = 1265043, trick = 1310617, web = 1265887 }
local RANG = {
    tank = { "growl", "stamina", "armor", "shell", "thunder", "swipe", "claw", "bite", "charge", "screech", "scorpid", "cobra", "dash", "dive" },
    allein = { "growl", "bite", "claw", "stamina", "armor", "cobra", "rend", "dismember", "lightning", "lava", "scorpid", "howl", "charge", "dash", "dive", "swipe" },
    gruppe = { "bite", "claw", "cobra", "rend", "dismember", "lightning", "lava", "scorpid", "howl", "dash", "dive", "charge", "growl", "stamina", "armor", "swipe" } }
local ZULETZT = { nature = 90, fire = 91, frost = 92, shadow = 93, arcane = 94, cower = 95 }   -- Widerstaende und Ducken kosten Punkte und bringen selten etwas
local namen
local function name(sp) return sp and sp > 0 and B.text(hol(C_Spell and C_Spell.GetSpellName or GetSpellInfo, sp)) or nil end
local function wichtig(n)   -- kleine Zahl = zuerst
    if not namen then namen = {}; for k, sp in pairs(NR) do local x = name(sp); if x then namen[x] = k end end end
    local k = namen[n]
    if not k then return 50 end   -- unbekannt: nach dem Wichtigen, vor den Widerstaenden
    if ZULETZT[k] then return ZULETZT[k] end
    for i, x in ipairs(RANG[B.zweck()] or RANG.allein) do if x == k then return i end end
    return 49
end
local function ist() return B.klasse() == "HUNTER" end
local function tier() return hol(UnitExists, "pet") and B.text(hol(UnitName, "pet")) or nil end
local function schule() local d = B.cdb(); d.schule = d.schule or {}; return d.schule end
local auf = false   -- Lehrerfenster offen? Die Art des Lehrers kann nach dem Schliessen stehen bleiben
local function fenster() return auf and C_Trainer and Enum and Enum.TrainerType and hol(C_Trainer.GetTrainerType) == Enum.TrainerType.Pet end   -- auch leer: dann ist alles gelernt
local function offen() return fenster() and (hol(GetNumTrainerServices) or 0) > 0 end
local function punkte() local a, b = hol(C_PetInfo and C_PetInfo.GetPetTrainingPoints); return math.max((a or 0) - (b or 0), 0) end
local function rangZahl(s) return tonumber(tostring(s or ""):match("%d+")) or 1 end
local function sag(t) print("|cffffd100Berater:|r " .. t) end
local HOCH, ZEILEN = 52, 6
local knopf, tafel, gekauft, versteckt, hatte, gefiltert
local seite, ab = "neu", 0
local function beimHaendler()   -- Tierausbilder in der Stadt: verkauft dem Jaeger die Faehigkeiten fuer das Tier
    if not auf or fenster() then return false end
    for i = 1, math.min(hol(GetNumTrainerServices) or 0, 6) do
        local n = hol(GetTrainerServiceInfo, i)
        if n and wichtig(n) ~= 50 then return true end
    end
    return false
end
-- Eintraege des Fensters: Name, Rang, Art (available, unavailable, used), Preis, Stufe, Bild
local function alle()
    local l = {}
    for i = 1, hol(GetNumTrainerServices) or 0 do
        local n, art, bild, stufe, unter = hol(GetTrainerServiceInfo, i)
        if n and (art == "available" or art == "unavailable" or art == "used") then
            l[#l + 1] = { name = n, rang = rangZahl(unter), art = art, bild = bild, stufe = stufe or 0, preis = hol(GetTrainerServiceCost, i) or 0, wichtig = wichtig(n) }
        end
    end
    return l
end
function B.schulListe(welche)   -- "neu" oder "da"
    local l, kann, r = alle(), {}, {}
    for _, e in ipairs(l) do if e.art == "used" and (kann[e.name] or 0) < e.rang then kann[e.name] = e.rang end end
    if beimHaendler() then   -- hier kauft man jeden Rang einzeln, darum alle zeigen
        for _, e in ipairs(l) do if (e.art == "used") == (welche == "da") then r[#r + 1] = e end end
    elseif welche == "da" then
        local best = {}; for _, e in ipairs(l) do if e.art == "used" and (not best[e.name] or best[e.name].rang < e.rang) then best[e.name] = e end end
        for _, e in pairs(best) do r[#r + 1] = e end
    else   -- beim Tier: je Faehigkeit eine Zeile. Massgeblich ist der Preis, den das Spiel nennt: genau damit vergleicht es auch vor dem Lernen
        local frei, best, danach = punkte(), {}, {}
        for _, e in ipairs(l) do if e.art ~= "used" and e.rang > (kann[e.name] or 0) then
            e.reicht = e.art == "available" and e.preis <= frei; local b = best[e.name]
            if e.reicht and (not b or b.rang < e.rang) then best[e.name] = e end
        end end
        for _, e in ipairs(l) do if e.art ~= "used" and e.rang > (kann[e.name] or 0) and not e.reicht then   -- der naechste darueber
            local b, d = best[e.name], danach[e.name]; if (not b or e.rang > b.rang) and (not d or e.rang < d.rang) then danach[e.name] = e end
        end end
        for n, e in pairs(best) do e.danach = danach[n]; r[#r + 1] = e end
        for n, e in pairs(danach) do if not best[n] then r[#r + 1] = e end end
    end
    table.sort(r, function(a, b)
        if (a.reicht or false) ~= (b.reicht or false) then return a.reicht == true end
        if (a.art == "available") ~= (b.art == "available") then return a.art == "available" end
        if a.art == "unavailable" and a.stufe ~= b.stufe then return a.stufe < b.stufe end
        if a.wichtig ~= b.wichtig then return a.wichtig < b.wichtig end
        if a.name ~= b.name then return a.name < b.name end
        return a.rang < b.rang
    end)
    return r
end
local function geld(n) return hol(C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString or GetCoinTextureString, n) or tostring(n) end
local zeichne, lernWeg
local offenKlick, meldung   -- worauf gerade geklickt wurde; was danach zu sagen ist
local function fassung() return tostring(hol(GetBuildInfo and function() return (select(2, GetBuildInfo())) end) or "?") end
local function nurWahl() return B.db().lernSperre == fassung() end   -- das Spiel hat den sicheren Knopf abgelehnt
local function kurz() return fenster() and not B.db().alleRaenge and not nurWahl() end   -- kurze Liste ueber der des Spiels
local function spielZeile(e)   -- die Zeile des Spiels zu genau diesem Rang, wenn sie gerade geladen ist
    local s, gefunden = ClassTrainerFrame and ClassTrainerFrame.ScrollBox, nil; if not (s and s.ForEachFrame) then return end
    pcall(s.ForEachFrame, s, function(z) local n, art, _, _, unter = hol(GetTrainerServiceInfo, z.GetID and z:GetID() or 0); if not gefunden and n == e.name and art == "available" and rangZahl(unter) == e.rang then gefunden = z end end)
    return gefunden
end
local marken = {}   -- gruener Rahmen je Zeile des Spiels; die Zeilen werden beim Rollen wiederverwendet, darum laufend neu
local function markiere(l)
    for _, m in pairs(marken) do m:Hide() end
    local s = ClassTrainerFrame and ClassTrainerFrame.ScrollBox
    if not (l and s and s.ForEachFrame) then return end
    pcall(s.ForEachFrame, s, function(z)
        local n, art, _, _, unter = hol(GetTrainerServiceInfo, z.GetID and z:GetID() or 0)
        if not n or art ~= "available" then return end
        for _, e in ipairs(l) do
            if e.art == "available" and e.name == n and e.rang == rangZahl(unter) and e.reicht then
                local m = marken[z]
                if not m then
                    m = CreateFrame("Frame", nil, z, "BackdropTemplate"); m:SetAllPoints(z); m:EnableMouse(false)
                    m:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14 }); m:SetBackdropBorderColor(0.3, 1, 0.3, 1); marken[z] = m
                end
                m:Show() return
            end
        end
    end)
end
local function reiter(name, text, links)
    local b = CreateFrame("Button", nil, tafel); b:SetSize(150, 22); b:SetPoint("TOPLEFT", links, -5)
    b.t = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); b.t:SetPoint("CENTER"); b.t:SetWidth(148); b.t:SetWordWrap(false)
    b.strich = b:CreateTexture(nil, "ARTWORK"); b.strich:SetTexture("Interface\\Buttons\\WHITE8X8"); b.strich:SetVertexColor(1, 0.82, 0); b.strich:SetPoint("BOTTOMLEFT", 6, 0); b.strich:SetSize(130, 2)
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    b:SetScript("OnClick", function() seite = name; ab = 0; zeichne() end)
    b.name, b.text = name, text
    return b
end
local function baueTafel()
    local f = ClassTrainerFrame
    tafel = CreateFrame("Frame", "BeraterTierTafel", f); tafel:SetFrameStrata("HIGH"); tafel:EnableMouse(true); tafel:EnableMouseWheel(true)
    tafel:SetFrameLevel(520); tafel:SetClampedToScreen(true); tafel:SetScript("OnHide", function() lernWeg() end)
    tafel.grund = tafel:CreateTexture(nil, "BACKGROUND"); tafel.grund:SetAllPoints(); tafel.grund:SetTexture("Interface\\Buttons\\WHITE8X8"); tafel.grund:SetVertexColor(0.09, 0.07, 0.05, 1)
    tafel.hilfe = tafel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); tafel.hilfe:SetPoint("BOTTOMLEFT", 10, 8); tafel.hilfe:SetWidth(296); tafel.hilfe:SetJustifyH("LEFT")
    local function klein(name, eltern, text, br, klick) local b = CreateFrame("Button", name, eltern, "BackdropTemplate"); b:SetSize(br, 22); b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 }); b:SetBackdropColor(0.20, 0.15, 0.08, 1); b:SetBackdropBorderColor(0.75, 0.6, 0.25, 1); b.t = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); b.t:SetPoint("CENTER"); b.t:SetText(text); b:SetScript("OnClick", klick); return b end
    -- Dieser Knopf liegt genau auf "Ausbilden" des Spiels: Solange die lange Liste verdeckt ist, soll niemand blind lernen, was dort gerade ausgewaehlt ist
    tafel.alle = klein("BeraterTierAlle", f, "Alle Ränge zeigen", 132, function() B.db().alleRaenge = true; ab = 0; zeichne() end); tafel.alle:SetFrameStrata("HIGH"); tafel.alle:SetFrameLevel(530); tafel.alle:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
    tafel.beste = klein("BeraterTierBeste", tafel, "Nur beste Ränge", 120, function() B.db().alleRaenge = nil; ab = 0; zeichne() end); tafel.beste:SetPoint("BOTTOMRIGHT", -8, 8)
    tafel.pfeil = CreateFrame("Frame", nil, f, "BackdropTemplate"); tafel.pfeil:SetFrameStrata("HIGH"); tafel.pfeil:SetFrameLevel(530); tafel.pfeil:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0); tafel.pfeil:SetSize(112, 28); tafel.pfeil:EnableMouse(false); tafel.pfeil:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14 }); tafel.pfeil:SetBackdropBorderColor(0.3, 1, 0.3, 1); tafel.pfeil:Hide()
    tafel.reiter = { reiter("neu", "Kannst du beibringen", 6), reiter("da", "Kann dein Tier", 160) }
    tafel.leer = tafel:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); tafel.leer:SetPoint("TOPLEFT", 16, -48); tafel.leer:SetWidth(280); tafel.leer:SetJustifyH("LEFT")
    -- Ausbildungspunkte: Das Feld des Spiels ist fuer das deutsche Wort zu schmal, der Rahmen liegt auf der Zahl. Es bleibt unberuehrt, darueber steht ein eigenes
    local p = CreateFrame("Frame", "BeraterTierPunkte", f); tafel.punkte = p; p:SetFrameStrata("HIGH"); p:SetFrameLevel(510); p:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 5, 3); p:SetSize(200, 22); p:EnableMouse(true)
    p.g = p:CreateTexture(nil, "BACKGROUND"); p.g:SetAllPoints(); p.g:SetTexture("Interface\\Buttons\\WHITE8X8"); p.g:SetVertexColor(0.13, 0.11, 0.10, 1)
    p.t = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); p.t:SetPoint("LEFT", 8, 0); p.t:SetWordWrap(false)
    p:SetScript("OnEnter", function(x) GameTooltip:SetOwner(x, "ANCHOR_RIGHT"); GameTooltip:SetText(TRAINING_POINTS_TUTORIAL or "Ausbildungspunkte", 1, 1, 1, 1, true); GameTooltip:Show() end); p:SetScript("OnLeave", function() GameTooltip:Hide() end)
    tafel.zeilen = {}
    for i = 1, ZEILEN do
        local z = CreateFrame("Frame", nil, tafel); z:SetSize(306, HOCH - 2); z:SetPoint("TOPLEFT", 4, -31 - (i - 1) * HOCH)
        z.grund = z:CreateTexture(nil, "BACKGROUND"); z.grund:SetAllPoints(); z.grund:SetTexture("Interface\\Buttons\\WHITE8X8"); z.grund:SetVertexColor(0.17, 0.13, 0.09, 0.9)
        z.bild = z:CreateTexture(nil, "ARTWORK"); z.bild:SetSize(32, 32); z.bild:SetPoint("LEFT", 5, 0)
        z.n = z:CreateFontString(nil, "OVERLAY", "GameFontNormal"); z.n:SetPoint("TOPLEFT", 44, -5); z.n:SetWidth(254); z.n:SetJustifyH("LEFT"); z.n:SetWordWrap(false)
        z.u = z:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); z.u:SetPoint("TOPLEFT", 44, -21); z.u:SetWidth(254); z.u:SetJustifyH("LEFT"); z.u:SetWordWrap(false)
        z.k = z:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); z.k:SetPoint("TOPRIGHT", -8, -21); z.k:SetText("|cff40ff40jetzt möglich|r")   -- in der zweiten Zeile, damit der Name die ganze Breite hat
        z.w = z:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); z.w:SetPoint("TOPLEFT", 44, -36); z.w:SetWidth(254); z.w:SetJustifyH("LEFT"); z.w:SetWordWrap(false)
        z.a = CreateFrame("Frame", nil, z, "BackdropTemplate"); z.a:SetSize(94, 20); z.a:SetPoint("TOPRIGHT", -6, -16); z.a:EnableMouse(false)   -- das Bild des Knopfs; geklickt wird der sichere darueber
        z.a:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 }); z.a:SetBackdropColor(0.10, 0.36, 0.10, 1); z.a:SetBackdropBorderColor(0.35, 0.9, 0.35, 1)
        z.a.t = z.a:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); z.a.t:SetPoint("CENTER")
        z.wo = klein(nil, z, "Wo?", 56, function() local M = (MichikusaKern or {}).raenge; if M and z.e then M.zeige(z.e.schluessel) end end); z.wo:SetPoint("TOPRIGHT", -6, -16); z.wo:SetSize(56, 20); z.wo:Hide()
        tafel.zeilen[i] = z
    end
    tafel:SetScript("OnMouseWheel", function(_, d) ab = ab - d; zeichne() end)
    local seit = 0
    tafel:SetScript("OnUpdate", function(_, dt) seit = seit + dt; if seit >= 0.1 then seit = 0; markiere(tafel.neu); B.schulKnoepfe() end end)
    tafel.um = CreateFrame("Button", "BeraterTierUmschalten", f); tafel.um:SetSize(150, 20); tafel.um:SetPoint("TOPLEFT", 64, -34); tafel.um:SetFrameStrata("HIGH"); tafel.um:SetFrameLevel(510)
    tafel.um.t = tafel.um:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); tafel.um.t:SetPoint("LEFT")
    tafel.um:SetScript("OnClick", function() versteckt = not versteckt; zeichne() end)
end
-- Die sicheren Knoepfe: haengen an UIParent, damit das Fenster des Spiels nicht selbst geschuetzt wird. Im Kampf gibt es sie nicht.
local lern, wahl = {}, nil
function lernWeg() if InCombatLockdown() then return end for _, b in ipairs(lern) do b:Hide() end end
local function lernKnopf(i)
    if lern[i] then return lern[i] end
    if not wahl then wahl = CreateFrame("Button", "BeraterTierWahl", UIParent, "SecureActionButtonTemplate"); wahl:RegisterForClicks("AnyUp", "AnyDown"); wahl:SetAttribute("useOnKeyDown", false); wahl:SetAttribute("type", "click"); wahl:SetSize(1, 1); wahl:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -50, 50) end
    local b = CreateFrame("Button", "BeraterTierLern" .. i, UIParent, "SecureActionButtonTemplate"); lern[i] = b; b:Hide(); b:SetFrameStrata("HIGH"); b:SetFrameLevel(600); b:RegisterForClicks("LeftButtonUp"); b:SetAttribute("useOnKeyDown", false); b:SetAttribute("type", "macro")
    b:SetHighlightTexture("Interface\\Buttons\\WHITE8X8", "ADD"); local h = b:GetHighlightTexture(); if h then h:SetVertexColor(1, 1, 1, 0.15) end
    b:SetScript("PreClick", function(k)   -- erst im Moment des Klicks wird die Zeile gesucht: Die Zeilen des Spiels werden beim Rollen wiederverwendet
        if InCombatLockdown() then return end local e = k.e; local z = e and not offenKlick and e.reicht and fenster() and punkte() >= e.preis and spielZeile(e)
        if not z then k:SetAttribute("macrotext", ""); return end
        wahl:SetAttribute("clickbutton", z); k:SetAttribute("macrotext", "/click BeraterTierWahl LeftButton" .. (nurWahl() and "" or "\n/click ClassTrainerTrainButton LeftButton"))
        if nurWahl() then tafel.pfeil:Show(); meldung = { t = "Ausgewählt. Jetzt unten im Fenster auf „Ausbilden“.", gut = true, bis = GetTime() + 12 } else local o = { name = e.name, rang = e.rang, preis = e.preis, frei = punkte() }; offenKlick = o; meldung = nil; C_Timer.After(2.5, function() if offenKlick == o then B.schulPruefe(true) end end) end
    end)
    b:SetScript("PostClick", function() if nurWahl() then zeichne() end end)
    b:SetScript("OnEnter", function(k) local e = k.e; if not e then return end GameTooltip:SetOwner(k, "ANCHOR_RIGHT"); GameTooltip:SetText(e.name .. " Rang " .. e.rang, 1, 0.82, 0); GameTooltip:AddLine(e.preis == 0 and "Kostet keine Punkte." or "Kostet " .. e.preis .. " von deinen " .. punkte() .. " Ausbildungspunkten.", 1, 1, 1, true); GameTooltip:AddLine(nurWahl() and "Klick wählt die Zeile aus. Ausbilden musst du unten im Fenster." or "Ein Klick bildet genau das aus.", 0.6, 1, 0.6, true); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end); return b
end
function B.schulKnoepfe()   -- legt die sicheren Knoepfe auf die gezeichneten; laufend, weil das Fenster wandert und die Liste rollt
    if not tafel or InCombatLockdown() then return end local u = hol(UIParent.GetEffectiveScale, UIParent) or 1
    for i, z in ipairs(tafel.zeilen) do
        local e = z.e; local will = tafel:IsVisible() and z:IsShown() and e and e.reicht and fenster(); local da = will and spielZeile(e) ~= nil
        z.a:SetShown(da and true or false); z.a.t:SetText(nurWahl() and "Auswählen" or offenKlick and "Moment" or "Ausbilden")
        z.k:SetShown(e ~= nil and e.reicht == true and not da or false); z.k:SetText(will and "|cffffd100Mausrad drehen|r" or "|cff40ff40jetzt möglich|r"); z.u:SetWidth(e and e.reicht and 150 or 254)
        if da then local b = lernKnopf(i); b.e = e; local s = hol(z.a.GetEffectiveScale, z.a) or 1; local x, y = hol(z.a.GetLeft, z.a), hol(z.a.GetTop, z.a)
            if x and y then x, y = x * s / u, y * s / u; if not b.x or math.abs(b.x - x) > 0.3 or math.abs(b.y - y) > 0.3 then b.x, b.y = x, y; b:SetSize(94 * s / u, 20 * s / u); b:ClearAllPoints(); b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y) end b:Show() else b:Hide() end
        elseif lern[i] then lern[i].e = nil; lern[i]:Hide() end
    end
end
function B.schulPruefe(schluss)   -- hat es geklappt? Gesagt wird, was wirklich abgezogen wurde
    local o = offenKlick; if not o then return end local da, frei = false, punkte(); for _, e in ipairs(alle()) do if e.art == "used" and e.name == o.name and e.rang >= o.rang then da = true end end
    if da or o.preis > 0 and frei < o.frei then offenKlick = nil; meldung = { t = "Gelernt: " .. o.name .. " Rang " .. o.rang .. ". Gekostet: " .. o.frei - frei .. " Punkte, übrig: " .. frei .. ".", gut = true, bis = GetTime() + 10 }
        local m = B.db(); m.lernKosten = m.lernKosten or {}; table.insert(m.lernKosten, 1, { o.name, o.rang, o.preis, o.frei - frei }); m.lernKosten[21] = nil   -- Preis laut Spiel und wirklich abgezogen
    elseif schluss then offenKlick = nil; meldung = { t = "Nicht ausgebildet. " .. (o.grund or "Das Spiel hat den Klick nicht angenommen."), bis = GetTime() + 12 } end
    if schluss then zeichne() end
end
local w = CreateFrame("Frame"); for _, n in ipairs({ "ADDON_ACTION_FORBIDDEN", "ADDON_ACTION_BLOCKED", "UI_ERROR_MESSAGE", "PLAYER_REGEN_DISABLED" }) do pcall(w.RegisterEvent, w, n) end
w:SetScript("OnEvent", function(_, was, a, b)
    if was == "PLAYER_REGEN_DISABLED" then for _, k in ipairs(lern) do k:Hide() end return end if not offenKlick then return end   -- kurz vor der Sperre, hier darf man noch
    if was == "UI_ERROR_MESSAGE" then offenKlick.grund = B.text(b) and B.text(b):gsub("%.?$", ".") or nil
    elseif a == WIR or a == "Michikusa" then offenKlick = nil; B.db().lernSperre = fassung(); meldung = { t = "Das Spiel lässt diesen Knopf nicht zu. Ich wähle ab jetzt nur die Zeile aus, „Ausbilden“ klickst du unten im Fenster. Geht das nicht, hilft /reload.", bis = GetTime() + 20 }; zeichne() end
end)
local function lege()   -- kurz: genau ueber der Liste des Spiels, sonst rechts daneben
    local f, eng = ClassTrainerFrame, kurz(); tafel.zahl = eng and 5 or ZEILEN; tafel:ClearAllPoints()
    if eng then tafel:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -61); tafel:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 27) else tafel:SetPoint("TOPLEFT", f, "TOPRIGHT", 6, -22); tafel:SetSize(316, 31 + ZEILEN * HOCH + 46) end
    tafel.alle:SetShown(eng); tafel.beste:SetShown(fenster() and not eng and not nurWahl() or false); if not nurWahl() then tafel.pfeil:Hide() end
end
function zeichne()
    if not tafel then return end if offenKlick then B.schulPruefe() end
    local handel = beimHaendler()
    tafel.um:SetShown(fenster() or handel); tafel.um.t:SetText(versteckt and "|cff80c8ffÜbersicht vom Berater|r" or "|cff9d9d9dÜbersicht ausblenden|r")
    tafel.punkte:SetShown(fenster() and true or false); tafel.punkte.t:SetText("Ausbildungspunkte: |cffffffff" .. punkte() .. "|r")
    if versteckt or not (fenster() or handel) then tafel:Hide(); tafel.alle:Hide(); tafel.pfeil:Hide(); markiere() return end lege()
    local neu, da = B.schulListe("neu"), B.schulListe("da")
    local l = seite == "da" and da or neu
    if seite == "neu" and fenster() then   -- darunter, was dein Tier tragen koennte, du aber erst selbst lernen musst (kern/Raenge.lua)
        local M = (MichikusaKern or {}).raenge; local bekannt = {}; for _, e in ipairs(alle()) do bekannt[e.name] = math.max(bekannt[e.name] or 0, e.rang) end
        local ok, w = pcall(function() return M and M.offen(hol(UnitLevel, "pet") or 0, punkte(), bekannt) or {} end)
        if ok and #w > 0 then table.sort(w, function(a, b) local x, y = wichtig(a.name), wichtig(b.name); if x ~= y then return x < y end return a.name < b.name end)
            local z = {}; for i, e in ipairs(neu) do z[i] = e end for _, e in ipairs(w) do z[#z + 1] = { name = e.name, rang = e.rang, art = "wild", preis = e.punkte, stufe = e.stufe, grund = e.grund, schluessel = e.a.name, bild = hol(C_Spell and C_Spell.GetSpellTexture or GetSpellTexture, NR[namen and namen[e.name] or ""] or 0) } end l = z end
    end
    local fam = hol(UnitCreatureFamily, "pet"); local art = "Kann dein " .. (type(fam) == "string" and fam ~= "" and fam or "Tier")   -- das Tier, nicht du
    for _, r in ipairs(tafel.reiter) do
        local an = r.name == seite
        r.t:SetText((an and "|cffffd100" or "|cff9d9d9d") .. (handel and (r.name == "neu" and "Noch nicht gekauft" or "Schon gekauft") or r.name == "da" and art or r.text) .. " (" .. (r.name == "neu" and #neu or #da) .. ")|r"); r.strich:SetShown(an)
    end
    local function kennt(e) local M = (MichikusaKern or {}).raenge; if handel or not (M and M.kennt) then return false end local ok, x = pcall(M.kennt, e.name, e.rang); return ok and x == true end
    ab = math.max(0, math.min(ab, #l - tafel.zahl)); tafel:EnableMouseWheel(#l > tafel.zahl)   -- sonst rollt das Mausrad die Liste des Spiels darunter
    local frei, geldDa = punkte(), hol(GetMoney) or 0
    if handel then for _, e in ipairs(neu) do e.reicht = e.art == "available" and geldDa >= e.preis end end
    tafel.neu = neu; markiere(neu)
    if meldung and meldung.bis < GetTime() then meldung = nil end
    tafel.hilfe:SetWidth(tafel.beste:IsShown() and 176 or 296); tafel.hilfe:SetText(meldung and (meldung.gut and "|cff40ff40" or "|cffff8040") .. meldung.t .. "|r" or handel and "Zum Kaufen links eine |cff40ff40grün umrandete|r Zeile anklicken, dann unten auf „Ausbilden“."
        or seite == "da" and "Das kann dein jetziges Tier. Was du selbst beibringen kannst, steht links." or nurWahl() and "„Auswählen“ markiert die Zeile links. Dann unten auf „Ausbilden“." or "Ein Klick auf „Ausbilden“ lernt genau diesen Rang und verbraucht die Punkte.")
    for i, z in ipairs(tafel.zeilen) do
        local e = i <= tafel.zahl and l[i + ab] or nil
        z.e = e; z:SetShown(e ~= nil)
        if e then
            local geht, genug = e.art == "available", handel and geldDa >= e.preis or not handel and frei >= e.preis
            local wild = e.art == "wild"; z.wo:SetShown(wild); z.bild:SetTexture(e.bild or "Interface\\Icons\\Ability_Hunter_BeastCall02"); z.bild:SetDesaturated(e.art == "unavailable" or wild)
            z.n:SetText(((e.art == "unavailable" or wild) and "|cff9d9d9d" or "|cffffd100") .. e.name .. (e.rang > 1 and " |cffffffffRang " .. e.rang .. "|r" or "|r"))
            z.u:SetText(e.art == "used" and "|cff40ff40" .. (handel and "gekauft" or "kann es schon") .. "|r"
                or wild and "|cff80c8ffvon wilden Tieren lernen|r"
                or e.art == "unavailable" and "|cffff8040ab Stufe " .. e.stufe .. "|r"
                or handel and (genug and "" or "|cffff5555zu wenig Geld: |r") .. geld(e.preis)
                or e.preis == 0 and "kostet keine Punkte" or (genug and "" or "|cffff5555") .. e.preis .. " von " .. frei .. " Punkten" .. (genug and "" or ", reicht nicht|r"))
            local d = e.danach; z.w:SetText(e.art == "used" and (kennt(e) and "Du kannst es auch anderen Tieren beibringen." or "") or wild and (e.grund or (e.preis == 0 and "kostet keine Punkte" or e.preis .. (e.preis == 1 and " Punkt" or " Punkte"))) or d and "Danach Rang " .. d.rang .. (d.art == "unavailable" and " ab Stufe " .. d.stufe or ": " .. d.preis .. " Punkte, dir fehlen " .. d.preis - frei) or "")
        end
    end
    tafel.leer:SetShown(#l == 0)
    tafel.leer:SetText(seite == "da" and "Dein Tier kann noch nichts." or handel and "Du hast schon alles gekauft, was es hier gibt." or "Dein Tier kann alles, was du bisher gekauft hast.\n\nNeue Fähigkeiten gibt es beim Tierausbilder.")
    tafel:Show(); B.schulKnoepfe()
end
-- Wann wieder melden? Ab der kleinsten Stufe, die dem Tier fuer etwas Gekauftes noch fehlt
local function merke()
    local t = fenster() and tier(); if not t then return end
    local stufe
    for _, e in ipairs(alle()) do if e.art == "unavailable" and e.stufe > (hol(UnitLevel, "pet") or 0) and (not stufe or e.stufe < stufe) then stufe = e.stufe end end
    schule()[t] = stufe
end
-- Der Knopf: sicher, weil er "Tierausbildung" zaubert. Darf im Kampf weder erscheinen noch verschwinden.
local function baueKnopf()
    local k = CreateFrame("Button", "BeraterTierschule", UIParent, "SecureActionButtonTemplate,BackdropTemplate"); knopf = k
    k:Hide(); k:SetSize(280, 46); k:SetPoint("CENTER", UIParent, "CENTER", 0, 215); k:SetFrameStrata("HIGH")
    k:RegisterForClicks("AnyUp", "AnyDown"); k:SetAttribute("type", "spell"); k:SetAttribute("spell", AUSBILDEN)
    k:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    k:SetBackdropColor(0.05, 0.16, 0.05, 0.96); k:SetBackdropBorderColor(0.3, 0.9, 0.3, 1)
    k.bild = k:CreateTexture(nil, "ARTWORK"); k.bild:SetSize(30, 30); k.bild:SetPoint("LEFT", 9, 0); k.bild:SetTexture("Interface\\Icons\\Ability_Hunter_BeastCall02")
    k.t = k:CreateFontString(nil, "OVERLAY", "GameFontNormal"); k.t:SetPoint("TOPLEFT", 48, -8); k.t:SetWidth(206); k.t:SetJustifyH("LEFT"); k.t:SetWordWrap(false)
    k.u = k:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); k.u:SetPoint("TOPLEFT", 48, -25); k.u:SetText("Jetzt Tier ausbilden")
    k:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    k.licht = k:CreateTexture(nil, "OVERLAY"); k.licht:SetPoint("TOPLEFT", 4, -4); k.licht:SetPoint("BOTTOMRIGHT", -4, 4); k.licht:SetTexture("Interface\\Buttons\\WHITE8X8"); k.licht:SetVertexColor(0.4, 1, 0.4); k.licht:SetBlendMode("ADD"); k.licht:SetAlpha(0)
    local g = k.licht:CreateAnimationGroup()   -- nur das Licht blinkt, der geschuetzte Knopf selbst bleibt unberuehrt
    if g then g:SetLooping("BOUNCE"); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(0); a:SetToAlpha(0.35); a:SetDuration(0.6); g:Play() end
    local zu = CreateFrame("Button", nil, k, "UIPanelCloseButton"); zu:SetSize(22, 22); zu:SetPoint("TOPRIGHT", 0, 0)
    zu:SetScript("OnClick", function() local t = tier(); if t then schule()[t] = nil end if not InCombatLockdown() then k:Hide() end end)   -- weggeklickt bleibt weg
end
function B.tierschule()   -- ist das Tier so weit?
    if not ist() or InCombatLockdown() then return end
    local t = tier()
    local stufe = t and schule()[t]
    local da = stufe and not B.db().ohneSchule and (hol(UnitLevel, "pet") or 0) >= stufe and not fenster() or false
    if da and not knopf then baueKnopf() end
    if not knopf then return end
    if da then knopf.t:SetText(t .. " ist Stufe " .. hol(UnitLevel, "pet")) end
    knopf:SetShown(da)
end
function B.schuleUm() local d = B.db(); d.ohneSchule = not d.ohneSchule or nil; sag(d.ohneSchule and "Hilfe beim Ausbilden deines Tiers ist aus." or "Hilfe beim Ausbilden deines Tiers ist an. Ich melde mich, sobald es die Stufe für etwas Gekauftes hat."); if d.ohneSchule then versteckt = nil; if tafel then tafel:Hide(); tafel.um:Hide(); tafel.punkte:Hide(); tafel.alle:Hide(); tafel.pfeil:Hide(); offenKlick = nil; markiere() end end; B.tierschule() end
local function kaufMerken()   -- beim Tierausbilder neu dazugekommen: merken, ab welcher Stufe das Tier es lernen kann
    if not beimHaendler() then return end
    local jetzt = {}
    for _, x in ipairs(alle()) do if x.art == "used" and wichtig(x.name) ~= 50 then
        jetzt[x.name .. x.rang] = true
        if hatte and not hatte[x.name .. x.rang] then gekauft = math.min(gekauft or 99, x.stufe) end
    end end
    hatte = jetzt
end
local function filterAn()   -- nur bei geschlossenem Fenster und nur einmal
    if auf or gefiltert or not (GetTrainerServiceTypeFilter and SetTrainerServiceTypeFilter) then return end
    gefiltert = true
    for _, a in ipairs({ "available", "unavailable", "used" }) do if hol(GetTrainerServiceTypeFilter, a) == false then pcall(SetTrainerServiceTypeFilter, a, true) end end
end
local function oeffne()
    if not (fenster() or beimHaendler()) or B.db().ohneSchule then return end
    if ClassTrainerFrame and not tafel then baueTafel() end
    seite, ab = "neu", 0; zeichne()
end
local geplant
local e = CreateFrame("Frame")
for _, n in ipairs({ "TRAINER_SHOW", "TRAINER_UPDATE", "TRAINER_CLOSED", "UNIT_LEVEL", "UNIT_PET", "UNIT_PET_TRAINING_POINTS", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, was, wer)
    if not ist() then return end
    if was == "TRAINER_SHOW" then auf = true; versteckt = nil; hatte = nil; C_Timer.After(0.1, function() if auf then oeffne(); C_Timer.After(0.5, function() if auf then zeichne(); merke(); kaufMerken(); if knopf and fenster() and not InCombatLockdown() then knopf:Hide() end end end) end end)
    elseif was == "TRAINER_UPDATE" or was == "UNIT_PET_TRAINING_POINTS" then
        if auf and not geplant then geplant = true; C_Timer.After(0.1, function() geplant = nil; if auf and not B.db().ohneSchule then zeichne(); merke(); kaufMerken() end end) end   -- mehrere Meldungen auf einmal: nur einmal zeichnen, sonst flackert es
    elseif was == "TRAINER_CLOSED" then
        auf = false; if tafel then tafel:Hide(); tafel.um:Hide(); tafel.punkte:Hide(); tafel.alle:Hide(); tafel.pfeil:Hide(); offenKlick = nil; markiere() end
        if gekauft then local t = tier(); if t then schule()[t] = math.min(schule()[t] or 99, gekauft) end gekauft = nil end
        C_Timer.After(1, function() if ist() and not B.db().ohneSchule then filterAn() end B.tierschule() end)
    elseif was == "UNIT_LEVEL" and wer ~= "pet" then return
    else C_Timer.After(2, B.tierschule) end
end)
