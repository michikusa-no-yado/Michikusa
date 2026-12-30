if not MichikusaKern.an("Berater") then return end -- Das Fenster "Wie möchtest du spielen?": hoechstens drei Fragen, ein Satz je Antwort. Gilt erst mit "Fertig", Esc aendert nichts.
local _, B = MichikusaKern.modul("Berater")
local hol = B.hol
local BR, ZH = 430, 38   -- Breite des Fensters, Hoehe einer Antwort
local f, ent, seite2     -- ent: Entwurf { nr, allein, kleid, aufgabe, gruppe }; seite2: "Andere Kleidung waehlen" ist offen
local malen
local ICON = "Interface\\Icons\\"
local function liste() return B.SPIELWEISEN[B.klasse()] end
local function gutFuerAnfang(nr) return nr == B.VORGABE[B.klasse()] end
function B.auswahlOffen(gruppe)   -- was gerade angesehen wird (fuer den Zielbaum im Talentfenster)
    if f and f:IsShown() and ent and ent.gruppe == (gruppe or B.gruppe()) then return ent.nr, ent.allein end
end
local function geaendert() malen(); if B.neuZeichnen then B.neuZeichnen() end end

-- Bausteine: Antwortzeile (Bild, Name, Satz, Haken), Ueberschrift, Text. Werden je Zeichnen der Reihe nach vergeben.
local function kasten(k, an, drauf)
    if not k.SetBackdropColor then return end
    if an then k:SetBackdropColor(0.24, 0.17, 0.04, 0.95); k:SetBackdropBorderColor(1, 0.82, 0.1, 1)
    else k:SetBackdropColor(drauf and 0.17 or 0.1, drauf and 0.14 or 0.085, drauf and 0.09 or 0.06, 0.95); k:SetBackdropBorderColor(drauf and 0.75 or 0.42, drauf and 0.62 or 0.35, drauf and 0.4 or 0.24, 1) end
end
local function antwort(i)
    local k = f.zeilen[i]
    if k then return k end
    k = CreateFrame("Button", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
    if k.SetBackdrop then k:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } }) end
    k.bild = k:CreateTexture(nil, "ARTWORK"); k.bild:SetSize(26, 26); k.bild:SetPoint("LEFT", 7, 0)
    k.name = k:CreateFontString(nil, "ARTWORK", "GameFontNormal"); k.name:SetPoint("TOPLEFT", 41, -6); k.name:SetJustifyH("LEFT")
    k.satz = k:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); k.satz:SetPoint("BOTTOMLEFT", 41, 6); k.satz:SetJustifyH("LEFT"); k.satz:SetWordWrap(false)
    k.gut = k:CreateFontString(nil, "ARTWORK", "GameFontGreenSmall"); k.gut:SetPoint("LEFT", k.name, "RIGHT", 8, 0); k.gut:SetText("gut für den Anfang")
    k.haken = k:CreateTexture(nil, "OVERLAY"); k.haken:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); k.haken:SetSize(24, 24); k.haken:SetPoint("RIGHT", -5, 0)
    k:SetScript("OnEnter", function() kasten(k, k.an, true) end)
    k:SetScript("OnLeave", function() kasten(k, k.an) end)
    f.zeilen[i] = k
    return k
end
local function text(i, schrift)
    local t = f.texte[i]
    if not t then t = f:CreateFontString(nil, "ARTWORK", schrift); t:SetJustifyH("LEFT"); f.texte[i] = t end
    t:SetFontObject(schrift)
    return t
end
local function bauen()
    f = CreateFrame("Frame", "BeraterWahl", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
        f:SetBackdropColor(0.05, 0.04, 0.03, 0.97); f:SetBackdropBorderColor(0.75, 0.6, 0.35, 1)
    end
    f:SetWidth(BR); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton"); f:Hide()
    f:SetScript("OnDragStart", function() f:StartMoving() end)
    f:SetScript("OnDragStop", function()   -- den Platz merken
        f:StopMovingOrSizing()
        local p, _, q, x, y = hol(f.GetPoint, f, 1)
        if p and x and y then B.db().fenster = { p, q or p, x, y } end
    end)
    f:SetScript("OnHide", function() ent = nil; seite2 = nil; if B.neuZeichnen then B.neuZeichnen() end end)
    f.zeilen, f.texte = {}, {}
    f.kopf = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); f.kopf:SetPoint("TOPLEFT", 14, -13)
    f.zu = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.zu:SetSize(24, 24); f.zu:SetPoint("TOPRIGHT", -4, -4); f.zu:SetScript("OnClick", function() f:Hide() end)
    f.kleid = CreateFrame("Button", nil, f); f.kleid:SetHeight(16)
    f.kleid.t = f.kleid:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); f.kleid.t:SetPoint("LEFT")
    f.kleid:SetScript("OnEnter", function() f.kleid.t:SetTextColor(1, 1, 1) end); f.kleid:SetScript("OnLeave", function() f.kleid.t:SetTextColor(1, 0.82, 0) end)
    f.kleid:SetScript("OnClick", function() seite2 = true; malen() end)
    f.fertig = CreateFrame("Button", nil, f, "UIPanelButtonTemplate"); f.fertig:SetSize(120, 24); f.fertig:SetPoint("BOTTOMRIGHT", -12, 11)
    f.fertig:SetScript("OnClick", function()
        if seite2 then seite2 = nil; malen() return end
        local e = ent
        f:Hide()
        if e then B.uebernimm(e) end
    end)
    if UISpecialFrames then table.insert(UISpecialFrames, "BeraterWahl") end   -- Esc schliesst
end
-- eine Antwort im Fenster: { Bild, Name, Satz oder nil, gewaehlt, gut fuer den Anfang, Klick }
local function plan()
    local kl, l = B.klasse(), liste()
    local p, alle = {}, B.aufgaben()
    local frage = 0
    local function neu(titel) frage = frage + 1; p[#p + 1] = { frage = frage .. ". " .. titel } end
    if #alle > 1 then
        neu("Was ist deine Aufgabe?")
        for _, a in ipairs(alle) do
            local w, d = B.wege(a), B.AUFGABE[a]
            d = d[kl] or d
            p[#p + 1] = { d[1], a, d[2], ent.aufgabe == a, #w == 1 and gutFuerAnfang(w[1]), function()
                if ent.aufgabe == a then return end
                ent.aufgabe = a; ent.kleid = nil; ent.nr = w[1]
                for _, n in ipairs(w) do if gutFuerAnfang(n) then ent.nr = n end end
                if not ent.fest then ent.allein = B.unterwegs(ent.gruppe, ent.nr) end
                geaendert()
            end }
        end
    end
    local w = B.wege(ent.aufgabe)
    if #w > 1 then
        neu("Welche Art gefällt dir?")
        for _, n in ipairs(w) do p[#p + 1] = { B.ART[kl][n][1], l[n][1], B.ART[kl][n][2], ent.nr == n, gutFuerAnfang(n), function() ent.nr = n; geaendert() end } end
    end
    neu("Mit wem bist du unterwegs?")
    for _, u in ipairs(B.UNTERWEGS) do p[#p + 1] = { u[3], u[2], nil, ent.allein == u[1], false, function() ent.allein = u[1]; ent.fest = true; geaendert() end, halb = true } end
    return p
end
local function kleidPlan()
    local p = { { frage = "Welche Kleidung soll ich dir empfehlen?" } }
    p[2] = { "INV_Chest_Leather_09", "Automatisch", "Passt immer zu deiner Auswahl.", ent.kleid == nil, false, function() ent.kleid = nil; malen() end }
    for _, w in ipairs(B.kleidWahlen()) do
        local a, b = w[2]:match("^(.-)%+(.+)$")
        p[#p + 1] = { B.AUFGABE[a or w[2]][1], "Für " .. (a and a .. " und " .. b or w[2]), nil, ent.kleid == w[2], false, function() ent.kleid = w[2]; malen() end, halb = not a }
    end
    return p
end
function malen()
    if not (f and ent) then return end
    local kl, y, zn, tn, hoch = B.klasse(), -40, 0, 0, ZH
    local halbe = false   -- halbe Breite: zwei Antworten nebeneinander
    f.kopf:SetText(seite2 and "Andere Kleidung wählen" or "Wie möchtest du spielen?")
    local function schreibe(t, schrift, r, g, b, abstand)
        tn = tn + 1
        local s = text(tn, schrift); s:ClearAllPoints(); s:SetPoint("TOPLEFT", 14, y); s:SetWidth(BR - 28); s:SetTextColor(r, g, b); s:SetText(t); s:Show()
        y = y - math.max(12, s:GetStringHeight()) - (abstand or 5)
        return s
    end
    if seite2 then schreibe("Das brauchst du nur, wenn deine Kleidung zu etwas anderem passen soll als deine Talente. Beispiel: Deine Talente sind für Schaden, aber heute hältst du die Gegner fest.", "GameFontHighlightSmall", 0.85, 0.82, 0.75, 10) end
    for _, e in ipairs(seite2 and kleidPlan() or plan()) do
        if halbe and not e.halb then y = y - hoch - 3; halbe = false end
        if e.frage then y = y - 3; schreibe(e.frage, "GameFontNormal", 1, 0.82, 0)
        else
            zn = zn + 1
            local k = antwort(zn)
            hoch = e[3] and ZH or 32
            k.bild:SetTexture(ICON .. e[1]); k.name:SetText(e[2]); k.satz:SetText(e[3] or ""); k.an = e[4] or false
            k.name:ClearAllPoints(); if e[3] then k.name:SetPoint("TOPLEFT", 41, -6) else k.name:SetPoint("LEFT", 41, 0) end
            k.haken:SetShown(k.an); k.gut:SetShown(e[5] or false); k:SetScript("OnClick", e[6]); kasten(k, k.an)
            k.satz:SetWidth(BR - 24 - 41 - 30)
            k:ClearAllPoints(); k:SetSize(e.halb and (BR - 27) / 2 or BR - 24, hoch); k:SetPoint("TOPLEFT", halbe and 12 + (BR - 21) / 2 or 12, y); k:Show()
            if e.halb and not halbe then halbe = true else halbe = false; y = y - hoch - 3 end
        end
    end
    if halbe then y = y - hoch - 3 end
    -- Kleidung: eine ruhige Zeile, mehr nur auf Wunsch
    f.kleid:Hide()
    if not seite2 then
        y = y - 6
        schreibe(ent.kleid and "Kleidung: für " .. ent.kleid:gsub("%+", " und ") or "Kleidung: passt sich deiner Auswahl an", "GameFontHighlightSmall", 1, 1, 1, 4)
        if #B.rollen() > 0 then
            f.kleid.t:SetText("Andere Kleidung wählen"); f.kleid:SetWidth(f.kleid.t:GetStringWidth()); f.kleid:ClearAllPoints(); f.kleid:SetPoint("TOPRIGHT", -14, y + 19); f.kleid:Show()
        end
        local s = liste()[ent.nr]
        y = y - 5
        if s.hinweis then schreibe(s.hinweis, "GameFontHighlightSmall", 1, 0.82, 0, 4) end
        local r = B.raenge(ent.config)
        local _, anders = B.zielbaum(r, kl, ent.nr, 60, ent.allein)
        if (anders or 0) > 0 then schreibe((anders == 1 and "1 Talentpunkt passt" or anders .. " deiner Talentpunkte passen") .. " noch nicht dazu. " .. B.umlernen(), "GameFontHighlightSmall", 0.85, 0.82, 0.75, 4) end
        schreibe("Ich zeige dir passende " .. (kl == "HUNTER" and "Talente, Kleidung und Tiere" or kl == "WARLOCK" and "Talente, Kleidung und Dämonen" or "Talente und Kleidung") .. ". Deine Talente ändere ich nicht.", "GameFontHighlightSmall", 0.62, 0.62, 0.62, 4)
    end
    for i = zn + 1, #f.zeilen do f.zeilen[i]:Hide() end
    for i = tn + 1, #f.texte do f.texte[i]:Hide() end
    f.fertig:SetText(seite2 and "Zurück" or "Fertig")
    f:SetHeight(-y + 42)
end
-- gruppe: Talentgruppe (nil = die aktive), anker: Fenster, neben dem es aufgeht, config: Talentstand dieses Fensters
function B.oeffneAuswahl(gruppe, anker, config)
    if f and f:IsShown() then f:Hide() return end
    if not liste() then return end
    if B.imKampf() then print("|cffffd100Berater:|r Das geht erst nach dem Kampf.") return end
    if not f then bauen() end
    gruppe = gruppe or B.gruppe()
    local nr = B.wahl(gruppe)
    local allein, fest = B.unterwegs(gruppe, nr)
    ent = { nr = nr, allein = allein, fest = fest, kleid = (B.cdb().kleid or {})[gruppe], aufgabe = liste()[nr][2], gruppe = gruppe, config = config }
    seite2 = nil
    local wo = B.db().fenster
    f:ClearAllPoints()
    if wo then f:SetPoint(wo[1], UIParent, wo[2], wo[3], wo[4])   -- selbst hingeschoben
    elseif anker == CharacterFrame then f:SetPoint("TOPLEFT", anker, "TOPRIGHT", 6, 0)   -- rechts neben das Charakterfenster
    else f:SetPoint("TOPRIGHT", anker or UIParent, "TOPRIGHT", -20, -70) end
    if anker and anker.HookScript and not (f.an or {})[anker] then f.an = f.an or {}; f.an[anker] = true; anker:HookScript("OnHide", function() f:Hide() end) end
    f:Show(); malen()
    if B.neuZeichnen then B.neuZeichnen() end
end
function B.schliesseAuswahl() if f then f:Hide() end end
