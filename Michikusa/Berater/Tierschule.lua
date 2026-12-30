if not MichikusaKern.an("Berater") then return end -- Jaeger: Tier ausbilden, wie es sich der Spieler wuenscht (28.12.2026): Beim Tierausbilder kauft man selbst. Ist das Tier noch zu niedrig, blinkt ein
-- Knopf, sobald es die Stufe hat. Ein Klick oeffnet das Ausbildungsfenster, dort steht eine eigene Liste mit zwei Seiten: "noch nicht gelernt" und
-- "bereits gelernt", je Faehigkeit nur die hoechste Stufe. Dieselbe Liste gibt es beim Tierausbilder.
-- WICHTIG: Das Lernen (BuyTrainerService) ist Addons verboten und loest das Fenster "Berater wurde geblockt" aus, auch aus einem echten Klick heraus.
-- Darum steht die Liste NEBEN dem Fenster des Spiels, markiert dort die passenden Zeilen gruen, und gelernt wird mit dem Knopf des Spiels.
-- An Liste, Filter, Auswahl und Knopf des Spiels wird hier nichts veraendert, sonst sperrt das Spiel auch seinen eigenen Knopf.
-- Die Filter des Spiels werden hoechstens einmal und nur bei geschlossenem Fenster alle angeschaltet; gefiltert wird hier.
local _, B = MichikusaKern.modul("Berater")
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
local HOCH, ZEILEN = 41, 7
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
    else   -- beim Tier: je Faehigkeit genau eine Zeile
        local best = {}
        for _, e in ipairs(l) do
            local b = best[e.name]
            if welche == "da" then
                if e.art == "used" and (not b or b.rang < e.rang) then best[e.name] = e end
            elseif e.art ~= "used" and e.rang > (kann[e.name] or 0) then
                -- der hoechste Rang, der jetzt geht; geht keiner, der naechste
                if not b or e.art == "available" and (b.art ~= "available" or b.rang < e.rang) or e.art == "unavailable" and b.art == "unavailable" and e.rang < b.rang then best[e.name] = e end
            end
        end
        for _, e in pairs(best) do r[#r + 1] = e end
    end
    table.sort(r, function(a, b)
        if (a.art == "available") ~= (b.art == "available") then return a.art == "available" end
        if a.art == "unavailable" and a.stufe ~= b.stufe then return a.stufe < b.stufe end
        if a.wichtig ~= b.wichtig then return a.wichtig < b.wichtig end
        if a.name ~= b.name then return a.name < b.name end
        return a.rang < b.rang
    end)
    return r
end
local function geld(n) return hol(C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString or GetCoinTextureString, n) or tostring(n) end
local zeichne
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
    local b = CreateFrame("Button", nil, tafel); b:SetSize(142, 22); b:SetPoint("TOPLEFT", links, -5)
    b.t = b:CreateFontString(nil, "OVERLAY", "GameFontNormal"); b.t:SetPoint("CENTER")
    b.strich = b:CreateTexture(nil, "ARTWORK"); b.strich:SetTexture("Interface\\Buttons\\WHITE8X8"); b.strich:SetVertexColor(1, 0.82, 0); b.strich:SetPoint("BOTTOMLEFT", 6, 0); b.strich:SetSize(130, 2)
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    b:SetScript("OnClick", function() seite = name; ab = 0; zeichne() end)
    b.name, b.text = name, text
    return b
end
local function baueTafel()
    local f = ClassTrainerFrame
    tafel = CreateFrame("Frame", "BeraterTierTafel", f); tafel:SetFrameStrata("HIGH"); tafel:EnableMouse(true); tafel:EnableMouseWheel(true)
    tafel:SetPoint("TOPLEFT", f, "TOPRIGHT", 6, -22); tafel:SetSize(316, 31 + ZEILEN * HOCH + 46); tafel:SetClampedToScreen(true)
    tafel.grund = tafel:CreateTexture(nil, "BACKGROUND"); tafel.grund:SetAllPoints(); tafel.grund:SetTexture("Interface\\Buttons\\WHITE8X8"); tafel.grund:SetVertexColor(0.09, 0.07, 0.05, 1)
    tafel.hilfe = tafel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); tafel.hilfe:SetPoint("BOTTOMLEFT", 10, 8); tafel.hilfe:SetWidth(296); tafel.hilfe:SetJustifyH("LEFT")
    tafel.reiter = { reiter("neu", "Noch nicht gelernt", 6), reiter("da", "Bereits gelernt", 156) }
    tafel.leer = tafel:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); tafel.leer:SetPoint("TOPLEFT", 16, -48); tafel.leer:SetWidth(280); tafel.leer:SetJustifyH("LEFT")
    tafel.zeilen = {}
    for i = 1, ZEILEN do
        local z = CreateFrame("Frame", nil, tafel); z:SetSize(306, HOCH - 2); z:SetPoint("TOPLEFT", 4, -31 - (i - 1) * HOCH)
        z.grund = z:CreateTexture(nil, "BACKGROUND"); z.grund:SetAllPoints(); z.grund:SetTexture("Interface\\Buttons\\WHITE8X8"); z.grund:SetVertexColor(0.17, 0.13, 0.09, 0.9)
        z.bild = z:CreateTexture(nil, "ARTWORK"); z.bild:SetSize(32, 32); z.bild:SetPoint("LEFT", 5, 0)
        z.n = z:CreateFontString(nil, "OVERLAY", "GameFontNormal"); z.n:SetPoint("TOPLEFT", 44, -5); z.n:SetWidth(172); z.n:SetJustifyH("LEFT"); z.n:SetWordWrap(false)
        z.u = z:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); z.u:SetPoint("TOPLEFT", 44, -22); z.u:SetWidth(172); z.u:SetJustifyH("LEFT"); z.u:SetWordWrap(false)
        z.k = z:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); z.k:SetPoint("RIGHT", -8, 0); z.k:SetText("|cff40ff40jetzt möglich|r")
        tafel.zeilen[i] = z
    end
    tafel:SetScript("OnMouseWheel", function(_, d) ab = ab - d; zeichne() end)
    local seit = 0
    tafel:SetScript("OnUpdate", function(_, dt) seit = seit + dt; if seit >= 0.1 then seit = 0; markiere(tafel.neu) end end)
    tafel.um = CreateFrame("Button", "BeraterTierUmschalten", f); tafel.um:SetSize(150, 20); tafel.um:SetPoint("TOPLEFT", 64, -34); tafel.um:SetFrameStrata("HIGH"); tafel.um:SetFrameLevel(510)
    tafel.um.t = tafel.um:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); tafel.um.t:SetPoint("LEFT")
    tafel.um:SetScript("OnClick", function() versteckt = not versteckt; zeichne() end)
end
function zeichne()
    if not tafel then return end
    local handel = beimHaendler()
    tafel.um:SetShown(fenster() or handel); tafel.um.t:SetText(versteckt and "|cff80c8ffÜbersicht vom Berater|r" or "|cff9d9d9dÜbersicht ausblenden|r")
    if versteckt or not (fenster() or handel) then tafel:Hide(); markiere() return end
    local neu, da = B.schulListe("neu"), B.schulListe("da")
    local l = seite == "da" and da or neu
    for _, r in ipairs(tafel.reiter) do
        local an = r.name == seite
        r.t:SetText((an and "|cffffd100" or "|cff9d9d9d") .. (handel and (r.name == "neu" and "Noch nicht gekauft" or "Schon gekauft") or r.text) .. " (" .. (r.name == "neu" and #neu or #da) .. ")|r"); r.strich:SetShown(an)
    end
    ab = math.max(0, math.min(ab, #l - ZEILEN))
    local frei, geldDa = punkte(), hol(GetMoney) or 0
    for _, e in ipairs(neu) do e.reicht = e.art == "available" and (handel and geldDa or frei) >= e.preis end
    tafel.neu = neu; markiere(neu)
    tafel.hilfe:SetText(handel and "Zum Kaufen links eine |cff40ff40grün umrandete|r Zeile anklicken, dann unten auf „Ausbilden“." or "Zum Lernen links eine |cff40ff40grün umrandete|r Zeile anklicken, dann unten auf „Ausbilden“.")
    for i, z in ipairs(tafel.zeilen) do
        local e = l[i + ab]
        z.e = e; z:SetShown(e ~= nil)
        if e then
            local geht, genug = e.art == "available", handel and geldDa >= e.preis or not handel and frei >= e.preis
            z.bild:SetTexture(e.bild); z.bild:SetDesaturated(e.art == "unavailable")
            z.n:SetText((e.art == "unavailable" and "|cff9d9d9d" or "|cffffd100") .. e.name .. (e.rang > 1 and " |cffffffffRang " .. e.rang .. "|r" or "|r"))
            z.u:SetText(e.art == "used" and "|cff40ff40" .. (handel and "gekauft" or "gelernt") .. "|r"
                or e.art == "unavailable" and "|cffff8040ab Stufe " .. e.stufe .. "|r"
                or handel and (genug and "" or "|cffff5555zu wenig Geld: |r") .. geld(e.preis)
                or e.preis == 0 and "kostet keine Punkte" or (genug and "" or "|cffff5555") .. e.preis .. " von " .. frei .. " Punkten" .. (genug and "" or ", reicht nicht|r"))
            z.k:SetShown(geht and genug)
        end
    end
    tafel.leer:SetShown(#l == 0)
    tafel.leer:SetText(seite == "da" and "Hier ist noch nichts." or handel and "Du hast schon alles gekauft, was es hier gibt." or "Dein Tier kann alles, was du bisher gekauft hast.\n\nNeue Fähigkeiten gibt es beim Tierausbilder.")
    tafel:Show()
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
function B.schuleUm() local d = B.db(); d.ohneSchule = not d.ohneSchule or nil; sag(d.ohneSchule and "Hilfe beim Ausbilden deines Tiers ist aus." or "Hilfe beim Ausbilden deines Tiers ist an. Ich melde mich, sobald es die Stufe für etwas Gekauftes hat."); if d.ohneSchule then versteckt = nil; if tafel then tafel:Hide(); tafel.um:Hide(); markiere() end end; B.tierschule() end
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
        auf = false; if tafel then tafel:Hide(); tafel.um:Hide(); markiere() end
        if gekauft then local t = tier(); if t then schule()[t] = math.min(schule()[t] or 99, gekauft) end gekauft = nil end
        C_Timer.After(1, function() if ist() and not B.db().ohneSchule then filterAn() end B.tierschule() end)
    elseif was == "UNIT_LEVEL" and wer ~= "pet" then return
    else C_Timer.After(2, B.tierschule) end
end)
