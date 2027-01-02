-- Michikusa: das Menue. Links die Bereiche, rechts die Schalter, oben die Suche. Gebaut wird erst beim ersten Oeffnen.
local K = MichikusaKern
local B = K.BILDER
local GOLD, HELL, GRAU = { 0.90, 0.72, 0.32 }, { 0.96, 0.92, 0.84 }, { 0.66, 0.62, 0.55 }
K.GOLD = GOLD
K.BEREICHE = {
    { "start", "Heute", "Interface\\Icons\\INV_Misc_Book_09" },
    { "karte", "Karte und Weg", "Interface\\Icons\\INV_Misc_Map_01" },
    { "quests", "Quests", "Interface\\Icons\\INV_Misc_Note_01" },
    { "talente", "Talente und Ausrüstung", "Interface\\Icons\\INV_Chest_Plate04" },
    { "wuerfeln", "Würfeln", "Interface\\Icons\\INV_Misc_Dice_01" },
    { "leisten", "Leisten", "Interface\\Icons\\INV_Misc_Key_03" },
    { "tier", "Tier", "Interface\\Icons\\Ability_Hunter_BeastTaming" },
    { "gruppe", "Gruppe und Gilde", "Interface\\Icons\\INV_Shirt_GuildTabard_01" },
    { "planer", "Kalender", "Interface\\Icons\\INV_Misc_PocketWatch_01" },
    { "dungeons", "Dungeons", "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01" },
    { "berufe", "Berufe", "Interface\\Icons\\Trade_BlackSmithing" },
    { "komfort", "Komfort", "Interface\\Icons\\INV_Misc_Bag_08" },
    { "chat", "Chat", "Interface\\Icons\\INV_Misc_Note_06" },
    { "stream", "Streamen", "Interface\\Icons\\INV_Misc_Spyglass_03" },
    { "aussehen", "Aussehen", "Interface\\Icons\\INV_Misc_Spyglass_02" },
    { "profile", "Profile", "Interface\\Icons\\INV_Misc_GroupLooking" },
}
K.zeilen = {}
-- art: "schalter" (get, set) | "wahl" (get, set, opt = { { wert, text } }) | "zahl" (get, set, min, max, schritt, einheit) | "knopf" (klick, knopf = Beschriftung) | "text"
-- grund: Funktion, die sagt, warum die Zeile gerade nicht geht (nil = geht). werk: Funktion fuer "Zuruecksetzen".
function K.zeile(bereich, z) z.b = bereich; K.zeilen[#K.zeilen + 1] = z; return z end
function K.sag(t) print("|cffe6b852Michikusa:|r " .. t) end

local f, liste, suche, gewaehlt, frage
local RB, RH = 690, 42   -- Breite und Hoehe einer Zeile
local function db() MichikusaDB = MichikusaDB or {}; return MichikusaDB end
local function schrift(eltern, vorlage, r, art) local t = eltern:CreateFontString(nil, "OVERLAY", vorlage); t:SetJustifyH("LEFT"); if r then t:SetTextColor(r[1], r[2], r[3]) end if art then t:SetFont(art[1], art[2], art[3] or "") end return t end
local function rand(o, dunkel)   -- goldener Rahmen aus dem Spiel auf dunklem Grund
    o:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border", tile = true, tileSize = 32, edgeSize = 24, insets = { left = 7, right = 7, top = 7, bottom = 7 } })
    o:SetBackdropColor(dunkel or 1, dunkel or 1, dunkel or 1, 1)
end
K.rand = rand
local function knopf(eltern, text, b, h, klick)
    local k = CreateFrame("Button", nil, eltern, "UIPanelButtonTemplate"); k:SetSize(b, h or 22); k:SetText(text)
    if klick then k:SetScript("OnClick", klick) end
    return k
end
K.knopf, K.schrift = knopf, schrift
local function sicher(fn, ...) if type(fn) ~= "function" then return end local ok, a, b = pcall(fn, ...); if ok then return a, b end K.fehler = a; if K.fehlerGemerkt then K.fehlerGemerkt(a) end return nil end
K.sicher = sicher

-- Eigene kleine Rueckfrage (nicht das Fenster des Spiels, damit nichts gesperrt wird)
function K.frage(text, ja, wort, neinWort, nein)
    if not frage then
        frage = CreateFrame("Frame", "MichikusaFrage", UIParent, "BackdropTemplate"); rand(frage); frage:SetSize(400, 150); frage:SetPoint("CENTER", 0, 90)
        frage:SetFrameStrata("FULLSCREEN_DIALOG"); frage:EnableMouse(true); frage:Hide()
        frage.t = schrift(frage, "GameFontHighlight", HELL); frage.t:SetPoint("TOP", 0, -28); frage.t:SetWidth(340); frage.t:SetJustifyH("CENTER")
        frage.ja = knopf(frage, "Ja", 130, 24); frage.ja:SetPoint("BOTTOMRIGHT", frage, "BOTTOM", -6, 20)
        frage.nein = knopf(frage, "Lieber nicht", 130, 24, function() frage:Hide() end); frage.nein:SetPoint("BOTTOMLEFT", frage, "BOTTOM", 6, 20)
        if UISpecialFrames then table.insert(UISpecialFrames, "MichikusaFrage") end
    end
    frage.t:SetText(text); frage.ja:SetText(wort or "Ja"); frage.ja:SetScript("OnClick", function() frage:Hide(); sicher(ja); K.neu() end)
    frage.nein:SetText(neinWort or "Lieber nicht"); frage.nein:SetScript("OnClick", function() frage:Hide(); if nein then sicher(nein); K.neu() end end)
    frage:SetHeight(math.max(130, (frage.t:GetStringHeight() or 30) + 100)); frage:Show()
end

-- Zeilen ----------------------------------------------------------------------------------------------------------------
local vorrat = {}
local function stand(z) if z.teil and not K.an(z.teil) then return nil end return sicher(z.get) end   -- ruht der Teil, gibt es nichts zu lesen
local function schreibe(z, v)
    local g = z.grund and sicher(z.grund); if g then K.sag(g) return end
    if z.warnung and v == true then K.frage(z.warnung, function() sicher(z.set, v) end, "Einschalten") return end
    sicher(z.set, v); K.neu()
end
local function blaettern(z, r)
    local jetzt, i = stand(z), 0
    for n, o in ipairs(z.opt) do if o[1] == jetzt then i = n end end
    i = i + r; if i < 1 then i = #z.opt elseif i > #z.opt then i = 1 end
    schreibe(z, z.opt[i][1])
end
local function rund(v, s) return math.floor(v / s + 0.5) * s end
local function baueZeile(n)
    local r = CreateFrame("Button", nil, liste.kind); r:SetSize(RB, RH)
    r.licht = r:CreateTexture(nil, "HIGHLIGHT"); r.licht:SetAllPoints(); r.licht:SetColorTexture(0.9, 0.72, 0.32, 0.07)
    r.strich = r:CreateTexture(nil, "BACKGROUND"); r.strich:SetColorTexture(0.9, 0.72, 0.32, 0.10); r.strich:SetHeight(1); r.strich:SetPoint("BOTTOMLEFT", 6, 0); r.strich:SetPoint("BOTTOMRIGHT", -6, 0)
    r.haken = CreateFrame("CheckButton", nil, r, "UICheckButtonTemplate"); r.haken:SetSize(26, 26); r.haken:SetPoint("LEFT", 6, 0)
    r.haken:SetScript("OnClick", function(h) schreibe(r.z, h:GetChecked() and true or false) end)
    r.name = schrift(r, "GameFontHighlight", HELL); r.name:SetPoint("TOPLEFT", 40, -6)
    r.satz = schrift(r, "GameFontHighlightSmall", GRAU); r.satz:SetPoint("TOPLEFT", 40, -23); r.satz:SetWordWrap(false)
    r.tun = knopf(r, "", 130, 22, function() if r.z.klick then local g = r.z.grund and sicher(r.z.grund); if g then K.sag(g) elseif r.z.art == "eingabe" then local w = r.feld:GetText(); r.feld:SetText(""); r.feld:ClearFocus(); sicher(r.z.klick, w); K.neu() else sicher(r.z.klick); K.neu() end end end); r.tun:SetPoint("RIGHT", -8, 0)
    r.rechts = knopf(r, ">", 24, 22, function() local z = r.z; if z.art == "zahl" then schreibe(z, math.min(z.max, rund((stand(z) or z.min) + z.schritt, z.schritt))) else blaettern(z, 1) end end); r.rechts:SetPoint("RIGHT", -8, 0)
    r.wert = schrift(r, "GameFontHighlightSmall", GOLD); r.wert:SetPoint("RIGHT", r.rechts, "LEFT", -4, 0); r.wert:SetWidth(150); r.wert:SetJustifyH("CENTER"); r.wert:SetWordWrap(false)
    r.links = knopf(r, "<", 24, 22, function() local z = r.z; if z.art == "zahl" then schreibe(z, math.max(z.min, rund((stand(z) or z.min) - z.schritt, z.schritt))) else blaettern(z, -1) end end); r.links:SetPoint("RIGHT", r.wert, "LEFT", -4, 0)
    r.feld = CreateFrame("EditBox", nil, r, "InputBoxTemplate"); r.feld:SetAutoFocus(false); r.feld:SetSize(250, 22); r.feld:SetPoint("RIGHT", -12, 0); r.feld:SetFontObject("GameFontHighlight")
    r.feld:SetScript("OnTextChanged", function(f2, mensch) local z = r.z; if mensch and z and z.art == "feld" then f2:SetText(sicher(z.inhalt) or ""); f2:HighlightText() end end)
    r.feld:SetScript("OnEditFocusGained", function(f2) f2:HighlightText() end)
    r.feld:SetScript("OnMouseUp", function(f2) if r.z and r.z.art == "feld" then f2:SetFocus(); f2:HighlightText() end end)
    r.feld:SetScript("OnEscapePressed", function(f2) f2:ClearFocus() end)
    r.feld:SetScript("OnEnterPressed", function(f2) f2:ClearFocus() end)
    r:SetScript("OnClick", function() if r.haken:IsShown() then schreibe(r.z, not r.haken:GetChecked()) end end)
    r:SetScript("OnEnter", function()
        local z = r.z; if not z then return end
        GameTooltip:SetOwner(r, "ANCHOR_BOTTOMRIGHT", -260, 4); GameTooltip:AddLine(z.t, GOLD[1], GOLD[2], GOLD[3]); if z.s and z.s ~= "" then GameTooltip:AddLine(z.s, 1, 1, 1, true) end
        local g = z.grund and sicher(z.grund); if g then GameTooltip:AddLine(g, 1, 0.5, 0.4, true) end
        if z.werkText then GameTooltip:AddLine(z.werkText, 0.6, 0.6, 0.6, true) end
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r.kopf = schrift(r, "GameFontNormal", GOLD); r.kopf:SetPoint("BOTTOMLEFT", 8, 7)
    vorrat[n] = r
    return r
end
local function zeige(r, z, y)
    r.warFeld = r.z; r.z = z; r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -y); r:Show()
    local kopf = z.art == "kopf"
    r:EnableMouse(not kopf); r.kopf:SetShown(kopf); r.name:SetShown(not kopf); r.satz:SetShown(not kopf)
    r.haken:SetShown(z.art == "schalter"); r.tun:SetShown(z.art == "knopf" or z.art == "eingabe"); r.feld:SetShown(z.art == "feld" or z.art == "eingabe"); local w = z.art == "wahl" or z.art == "zahl"
    r.links:SetShown(w); r.rechts:SetShown(w); r.wert:SetShown(w)
    if kopf then r.kopf:SetText(z.t); r:SetHeight(32) return 32 end
    local h = RH
    r.name:SetText(z.t); r.satz:SetText(z.stand and z.stand() or z.s or ""); local rechts = z.art == "knopf" and 150 or z.art == "feld" and 280 or z.art == "eingabe" and 340 or w and 230 or 16
    r.satz:SetWidth(RB - 40 - rechts); r.satz:SetWordWrap(z.art == "text")
    if z.art == "text" then h = math.max(RH, 28 + (r.satz:GetStringHeight() or 12)) end
    r:SetHeight(h)
    local zu = z.grund and sicher(z.grund) and true or false
    r.name:SetAlpha(zu and 0.45 or 1); r.satz:SetAlpha(zu and 0.45 or 1)
    if z.art == "schalter" then r.haken:SetChecked(stand(z) and true or false); r.haken:SetEnabled(not zu)
    elseif z.art == "feld" then r.feld:ClearAllPoints(); r.feld:SetPoint("RIGHT", -12, 0); r.feld:SetWidth(250); r.feld:SetText(sicher(z.inhalt) or ""); if r.feld.SetCursorPosition then r.feld:SetCursorPosition(0) end
    elseif z.art == "knopf" or z.art == "eingabe" then if z.art == "eingabe" then r.feld:ClearAllPoints(); r.feld:SetPoint("RIGHT", r.tun, "LEFT", -10, 0); r.feld:SetWidth(170); if r.warFeld ~= z then r.feld:SetText("") end end r.tun:SetText(type(z.knopf) == "function" and sicher(z.knopf) or z.knopf or "Öffnen"); r.tun:SetEnabled(not zu)
    elseif z.art == "wahl" then
        local v, t = stand(z), "?"
        for _, o in ipairs(z.opt) do if o[1] == v then t = o[2] end end
        r.wert:SetText(t); r.links:SetEnabled(not zu); r.rechts:SetEnabled(not zu)
    elseif z.art == "zahl" then local v = stand(z) or z.min; r.wert:SetText((z.schritt < 1 and ("%.1f"):format(v) or ("%d"):format(v)) .. (z.einheit or "")); r.links:SetEnabled(not zu and v > z.min); r.rechts:SetEnabled(not zu and v < z.max) end
    return h
end
local KLEIN = { ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü" }
local function klein(t) return ((t or ""):gsub("Ä", KLEIN["Ä"]):gsub("Ö", KLEIN["Ö"]):gsub("Ü", KLEIN["Ü"]):lower()) end
local function titel(b) for _, x in ipairs(K.BEREICHE) do if x[1] == b then return x[2] end end return b end
function K.treffer(wort)   -- alle Zeilen, in denen jedes Wort vorkommt
    local w, r = {}, {}
    for t in klein(wort):gmatch("%S+") do w[#w + 1] = t end
    if #w == 0 then return r end
    for _, z in ipairs(K.zeilen) do
        local text = klein(z.t .. " " .. (z.s or "") .. " " .. (z.g or "") .. " " .. titel(z.b) .. " " .. (z.mehr or "")); local ok = true
        for _, t in ipairs(w) do if not text:find(t, 1, true) then ok = false end end
        if ok then r[#r + 1] = z end
    end
    return r
end
local function inhalt()
    local wort = suche:GetText() or ""
    local r, letzte = {}, nil
    if wort:find("%S") then
        for _, z in ipairs(K.treffer(wort)) do
            local k = titel(z.b); if k ~= letzte then r[#r + 1] = { art = "kopf", t = k }; letzte = k end
            r[#r + 1] = z
        end
        if #r == 0 then r[1] = { art = "text", t = "Nichts gefunden", s = "Versuch es mit einem anderen Wort, zum Beispiel Karte, Quest oder Leiste." } end
        return r, "Gefunden"
    end
    local gruppen, folge = {}, {}
    for _, z in ipairs(K.zeilen) do if z.b == gewaehlt and not (z.nur and not sicher(z.nur)) then
        local g = z.g or ""; if not gruppen[g] then gruppen[g] = {}; folge[#folge + 1] = g end
        table.insert(gruppen[g], z)
    end end
    for _, g in ipairs(folge) do
        if g ~= "" then r[#r + 1] = { art = "kopf", t = g } end
        for _, z in ipairs(gruppen[g]) do r[#r + 1] = z end
    end
    return r, titel(gewaehlt)
end
function K.neu(nachOben)
    if not (f and f:IsShown()) then return end
    local eigene = K.seiten and K.seiten[gewaehlt]; local sucht = (suche:GetText() or ""):find("%S")
    for n, s in pairs(K.seiten or {}) do if s.rahmen then s.rahmen:SetShown(n == gewaehlt and not sucht and (s.offen or s.immer and not s.schalter) == true) end end
    for _, b in ipairs(f.reiter) do local an = b.b == gewaehlt and not sucht; b.an:SetShown(an); b.t:SetTextColor(an and 1 or HELL[1], an and 0.86 or HELL[2], an and 0.5 or HELL[3]) end
    f.kopf:Show()
    if eigene and (eigene.offen or eigene.immer and not eigene.schalter) and not sucht then
        liste:Hide(); f.schatten:Hide(); f.kopf:SetText(eigene.titel or titel(gewaehlt)); f.zurueck:Hide(); f.heim:SetShown(not eigene.immer); if eigene.knopf and not eigene.regler then eigene.regler = knopf(f.rechts, "Einstellungen", 120, 22, function() eigene.schalter = true; K.neu(true) end); eigene.regler:SetPoint("TOPRIGHT", -14, -10) end if eigene.regler then eigene.regler:Show() end
        if not eigene.rahmen then eigene.rahmen = CreateFrame("Frame", nil, f.rechts); eigene.rahmen:SetPoint("TOPLEFT", 14, -50); eigene.rahmen:SetPoint("BOTTOMRIGHT", -14, 14); sicher(eigene.baue, eigene.rahmen) end
        eigene.rahmen:Show(); sicher(eigene.zeichne, eigene.rahmen)
        return
    end
    for _, s in pairs(K.seiten or {}) do if s.regler then s.regler:Hide() end end
    f.heim:SetShown(eigene ~= nil and eigene.schalter == true and not sucht); liste:Show()
    local z, t = inhalt(); local y = 0
    f.kopf:SetText(t)
    local kann = false
    for i, x in ipairs(z) do local r = vorrat[i] or baueZeile(i); y = y + zeige(r, x, y); if x.werk then kann = true end end
    for i = #z + 1, #vorrat do vorrat[i]:Hide() end
    liste.kind:SetHeight(math.max(10, y)); f.hoch = y; f.schatten:SetShown(y - (nachOben and 0 or liste:GetVerticalScroll() or 0) > (liste:GetHeight() or 0) + 6)
    f.zurueck:SetShown(kann and not sucht and not (eigene and eigene.schalter))
    if nachOben then liste:SetVerticalScroll(0) end
end
function K.waehle(b) gewaehlt = b; if K.seiten and K.seiten[b] then K.seiten[b].offen, K.seiten[b].schalter = false, nil end db().menueBereich = b; suche:SetText(""); K.neu(true) end
function K.seiteAuf(b) K.menue(true); gewaehlt = b; suche:SetText(""); K.seiten[b].offen = true; K.neu(true) end

local function baue()
    f = CreateFrame("Frame", "MichikusaMenue", UIParent, "BackdropTemplate"); rand(f); f:SetSize(980, 640)
    f:SetFrameStrata("HIGH"); f:SetToplevel(true); f:EnableMouse(true); f:SetMovable(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton"); f:Hide()
    local p = db().menuePlatz
    if type(p) == "table" and p[1] then f:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else f:SetPoint("CENTER", 0, 20) end
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(s) s:StopMovingOrSizing(); local a, _, b, x, y = s:GetPoint(1); db().menuePlatz = { a, b, x, y } end)
    if UISpecialFrames then table.insert(UISpecialFrames, "MichikusaMenue") end
    local h = f:CreateTexture(nil, "BACKGROUND", nil, 1); h:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock"); h:SetPoint("TOPLEFT", 8, -8); h:SetPoint("BOTTOMRIGHT", -8, 8); h:SetVertexColor(0.42, 0.31, 0.20, 0.9)
    local z2 = f:CreateTexture(nil, "BACKGROUND", nil, 2); z2:SetTexture(B .. "zweig"); z2:SetSize(190, 95); z2:SetPoint("TOPRIGHT", -250, -9); z2:SetAlpha(0.5)
    -- Kopf: Wappen, Name, Schriftzeichen
    local w = f:CreateTexture(nil, "ARTWORK"); w:SetTexture(B .. "wappen"); w:SetSize(84, 84); w:SetPoint("TOPLEFT", 16, -12)
    local n = schrift(f, "GameFontNormalHuge", GOLD, { "Fonts\\MORPHEUS.TTF", 30 }); n:SetPoint("TOPLEFT", 112, -18); n:SetText("Michikusa no Yado")
    local z = f:CreateTexture(nil, "ARTWORK"); z:SetTexture(B .. "kanji"); z:SetSize(136, 34); z:SetPoint("LEFT", n, "RIGHT", 18, -1)
    local u = schrift(f, "GameFontHighlightSmall", GRAU); u:SetPoint("TOPLEFT", 114, -63); u:SetText("Rast am Wegesrand. Unser Addon für Karte, Quests, Ausrüstung und Gilde.")
    local l = f:CreateTexture(nil, "ARTWORK"); l:SetTexture(B .. "linie"); l:SetSize(840, 14); l:SetPoint("TOPLEFT", 112, -82)
    local zu = CreateFrame("Button", nil, f, "UIPanelCloseButton"); zu:SetSize(30, 30); zu:SetPoint("TOPRIGHT", -6, -6); zu:SetFrameLevel(f:GetFrameLevel() + 10); zu:SetScript("OnClick", function() f:Hide() end)
    suche = CreateFrame("EditBox", "MichikusaSuche", f, "InputBoxTemplate"); suche:SetSize(210, 22); suche:SetPoint("TOPRIGHT", -48, -28); suche:SetAutoFocus(false)
    suche.h = schrift(suche, "GameFontDisableSmall"); suche.h:SetPoint("LEFT", 4, 0); suche.h:SetText("Suchen, zum Beispiel Karte")
    suche:SetScript("OnTextChanged", function(s) s.h:SetShown((s:GetText() or "") == ""); K.neu(true) end)
    suche:SetScript("OnEscapePressed", function(s) if (s:GetText() or "") ~= "" then s:SetText("") else s:ClearFocus() end end)
    suche:SetScript("OnEnterPressed", function(s) s:ClearFocus() end)
    -- links
    f.reiter = {}
    for i, b in ipairs(K.BEREICHE) do
        local r = CreateFrame("Button", nil, f); r:SetSize(216, 31); r:SetPoint("TOPLEFT", 18, -103 - (i - 1) * 30.5); r.b = b[1]
        r.an = r:CreateTexture(nil, "BACKGROUND"); r.an:SetAllPoints(); r.an:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight"); r.an:SetBlendMode("ADD"); r.an:SetVertexColor(1, 0.8, 0.35); r.an:Hide()
        r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        r.bild = r:CreateTexture(nil, "ARTWORK"); r.bild:SetSize(24, 24); r.bild:SetPoint("LEFT", 6, 0); r.bild:SetTexture(b[3]); r.bild:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.t = schrift(r, "GameFontHighlight", HELL); r.t:SetPoint("LEFT", 38, 0); r.t:SetText(b[2])
        r:SetScript("OnClick", function() K.waehle(b[1]) end)
        f.reiter[i] = r
    end
    local fuss = schrift(f, "GameFontDisableSmall"); fuss:SetPoint("BOTTOMLEFT", 22, 16); fuss:SetText("Fassung " .. K.VERSION)
    -- rechts
    f.rechts = CreateFrame("Frame", nil, f, "BackdropTemplate"); f.rechts:SetPoint("TOPLEFT", 242, -102); f.rechts:SetPoint("BOTTOMRIGHT", -16, 16)
    f.rechts:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } }); f.rechts:SetBackdropColor(0.05, 0.045, 0.035, 0.86); f.rechts:SetBackdropBorderColor(0.6, 0.47, 0.2, 0.9)
    f.kopf = schrift(f.rechts, "GameFontNormalLarge", GOLD); f.kopf:SetPoint("TOPLEFT", 16, -14)
    f.zurueck = knopf(f.rechts, "Zurücksetzen", 120, 22, function()
        local b = gewaehlt
        K.frage("Alle Schalter im Bereich „" .. titel(b) .. "“ auf Werkszustand stellen? Deine jetzige Einstellung geht dabei verloren.", function() for _, x in ipairs(K.zeilen) do if x.b == b and x.werk then sicher(x.werk) end end end, "Zurücksetzen")
    end); f.zurueck:SetPoint("TOPRIGHT", -14, -10)
    f.heim = knopf(f.rechts, "Zurück", 90, 22, function() K.seiten[gewaehlt].offen, K.seiten[gewaehlt].schalter = false, nil; K.neu(true) end); f.heim:SetPoint("TOPRIGHT", -14, -10); f.heim:Hide()
    liste = CreateFrame("ScrollFrame", nil, f.rechts, "UIPanelScrollFrameTemplate"); liste:SetPoint("TOPLEFT", 8, -42); liste:SetPoint("BOTTOMRIGHT", -30, 8)
    liste.kind = CreateFrame("Frame", nil, liste); liste.kind:SetSize(RB, 10); liste:SetScrollChild(liste.kind)
    liste:EnableMouseWheel(true); liste:SetScript("OnMouseWheel", function(s, d) s:SetVerticalScroll(math.max(0, math.min(s:GetVerticalScrollRange() or 0, (s:GetVerticalScroll() or 0) - d * RH * 1.5))) end)
    f.schatten = CreateFrame("Frame", nil, f.rechts); f.schatten:SetPoint("BOTTOMLEFT", 6, 5); f.schatten:SetPoint("BOTTOMRIGHT", -30, 5); f.schatten:SetHeight(34); f.schatten:SetFrameLevel(liste:GetFrameLevel() + 20)
    local v = f.schatten:CreateTexture(nil, "OVERLAY"); v:SetAllPoints(); v:SetTexture("Interface\\Buttons\\WHITE8X8"); if v.SetGradient and CreateColor then v:SetGradient("VERTICAL", CreateColor(0.04, 0.035, 0.025, 1), CreateColor(0.04, 0.035, 0.025, 0)) else v:SetVertexColor(0.04, 0.035, 0.025, 0.7) end
    f.schatten.t = schrift(f.schatten, "GameFontNormalSmall", GOLD); f.schatten.t:SetPoint("BOTTOM", 0, 2); f.schatten.t:SetText("weiter unten geht es weiter")
    liste:HookScript("OnVerticalScroll", function() f.schatten:SetShown((f.hoch or 0) - (liste:GetVerticalScroll() or 0) > (liste:GetHeight() or 0) + 6) end)
    gewaehlt = db().menueBereich or "start"
    local da = false; for _, b in ipairs(K.BEREICHE) do if b[1] == gewaehlt then da = true end end
    if not da then gewaehlt = "start" end
    f:SetScript("OnShow", function() K.neu(true) end)
end
function K.menue(auf)
    if not f then baue() end
    if auf or not f:IsShown() then f:Show(); K.neu() else f:Hide() end
end

-- Fuchs an der Minikarte: links wie immer das grosse Fenster, rechts das Menue (seit 28.12.2026); unter Aussehen umschaltbar
function K.fuchs(taste, handbuch) local menue = (taste == "RightButton") ~= (db().fuchsLinksMenue == true); if menue or not handbuch then K.menue() else handbuch() end end
function K.fuchsText() local a, b = "Dungeons, Rüstung, Berufe", "Menü mit allen Einstellungen"; if db().fuchsLinksMenue then a, b = b, a end return "Linksklick: " .. a, "Rechtsklick: " .. b end
SLASH_MICHIKUSA1, SLASH_MICHIKUSA2 = "/michi", "/michikusa"
SlashCmdList.MICHIKUSA = function(m)
    m = (m or ""):match("^%s*(.-)%s*$")
    if m == "" then K.menue()
    elseif m == "mitte" then db().menuePlatz = nil; if f then f:ClearAllPoints(); f:SetPoint("CENTER", 0, 20) end K.menue(true)
    elseif m:lower() == "wer" and K.steckbrief then K.steckbrief.ziel() return
    elseif K.befehl and K.befehl(m) then return
    else K.menue(true); suche:SetText(m) end
end
-- Eintrag in den Spieleinstellungen
local o = CreateFrame("Frame", "MichikusaOptionen"); o.name = "Michikusa"; o:Hide()
o:SetScript("OnShow", function()
    if o.fertig then return end
    o.fertig = true
    local w = o:CreateTexture(nil, "ARTWORK"); w:SetTexture(B .. "wappen"); w:SetSize(96, 96); w:SetPoint("TOPLEFT", 20, -20)
    local t = schrift(o, "GameFontNormalHuge", GOLD); t:SetPoint("TOPLEFT", 132, -34); t:SetText("Michikusa no Yado")
    local s = schrift(o, "GameFontHighlight", HELL); s:SetPoint("TOPLEFT", 132, -62); s:SetText("Alle Einstellungen findest du im eigenen Menü. Es öffnet sich auch mit /michi.")
    knopf(o, "Menü öffnen", 160, 26, function() if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then HideUIPanel(SettingsPanel) end K.menue(true) end):SetPoint("TOPLEFT", 132, -92)
end)
if Settings and Settings.RegisterCanvasLayoutCategory then pcall(function() Settings.RegisterAddOnCategory((Settings.RegisterCanvasLayoutCategory(o, "Michikusa"))) end) end
