if not MichikusaKern.an("QuestFenster") then return end -- Klick auf den Questnamen im Fenster: die ganze Quest zum Lesen, dazu was sie bringt (Erfahrung, Gold, Gegenstaende).
-- Alles kommt aus dem Questbuch des Spiels. Annehmen, abgeben oder auswaehlen kann dieses Fenster nicht.
local QF = QuestFenster
local function ruf(fn, ...)   -- alle Rueckgaben; geschuetzte Werte werden zu nil
    if type(fn) ~= "function" then return end
    local e = { pcall(fn, ...) }
    if not e[1] then return end
    if issecretvalue then for i = 2, 9 do if issecretvalue(e[i]) then return end end end
    return e[2], e[3], e[4], e[5], e[6], e[7], e[8]
end
local BREIT, HOCH, STUECKE = 380, 430, 12
local f, knopf, offen
local function zahl(n) local s = tostring(math.floor(n + 0.5)); return (s:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")) end
local function geld(k)
    local t, g, s, c = {}, math.floor(k / 10000), math.floor(k / 100) % 100, k % 100
    if g > 0 then t[#t + 1] = zahl(g) .. " Gold" end
    if s > 0 then t[#t + 1] = s .. " Silber" end
    if c > 0 then t[#t + 1] = c .. " Kupfer" end
    return table.concat(t, ", ")
end
local function besser(nr)   -- Addon Berater: ist der Gegenstand fuer die gewaehlte Spielweise besser?
    local B = BeraterDaten
    local r = B and type(B.urteil) == "function" and ruf(B.urteil, "item:" .. nr)
    if type(r) == "table" and r.art == "besser" and not r.leichter and not r.spaeter then return r.proz or 999 end
end
function QF.QuestBelohnung(id)   -- { xp, gold, liste = { { nr, name, bild, anzahl, guete, wahl, plus } }, zauber = { Name } }
    local b = { liste = {}, zauber = {} }
    local xp, geldK = ruf(GetQuestLogRewardXP, id), ruf(GetQuestLogRewardMoney, id)
    b.xp, b.gold = type(xp) == "number" and xp or 0, type(geldK) == "number" and geldK or 0
    for _, a in ipairs({ { GetNumQuestLogRewards, GetQuestLogRewardInfo, false }, { GetNumQuestLogChoices, GetQuestLogChoiceInfo, true } }) do
        for i = 1, math.min(10, ruf(a[1], id) or 0) do
            local name, bild, anzahl, guete, _, nr = ruf(a[2], i, id)
            if name and name ~= "" then b.liste[#b.liste + 1] = { nr = nr, name = name, bild = bild, anzahl = anzahl or 1, guete = guete or 1, wahl = a[3], plus = nr and besser(nr) } end
        end
    end
    for _, s in ipairs(C_QuestInfoSystem and ruf(C_QuestInfoSystem.GetQuestRewardSpells, id) or {}) do
        local n = C_Spell and ruf(C_Spell.GetSpellName, s); if n then b.zauber[#b.zauber + 1] = n end
    end
    return b
end
local function stueck(i)
    local s = f.stuecke[i]
    if s then return s end
    s = CreateFrame("Button", nil, f.inhalt); s:SetSize(BREIT - 50, 26); f.stuecke[i] = s
    s.bild = s:CreateTexture(nil, "ARTWORK"); s.bild:SetSize(24, 24); s.bild:SetPoint("LEFT")
    s.text = s:CreateFontString(nil, "OVERLAY"); s.text:SetPoint("LEFT", 31, 0); s.text:SetPoint("RIGHT"); s.text:SetJustifyH("LEFT"); s.text:SetWordWrap(false)
    s:SetScript("OnEnter", function()
        if not s.nr then return end
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:" .. s.nr); GameTooltip:Show()
    end)
    s:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return s
end
local function rolle(d)
    local weit = math.max(0, f.inhalt:GetHeight() - f.rolle:GetHeight())
    f.ab = math.max(0, math.min(weit, (f.ab or 0) + d)); f.rolle:SetVerticalScroll(f.ab)
    f.mehr:SetShown(f.ab < weit - 2)
end
local function schrift(t, plus) t:SetFont(STANDARD_TEXT_FONT, (QuestFensterDB and QuestFensterDB.schrift or 13) + (plus or 0), "") end
local function male()
    local id = offen
    local nr = id and ruf(C_QuestLog.GetLogIndexForQuestID, id)
    if not nr then f:Hide() return end   -- abgegeben oder abgebrochen
    local lang, kurz = ruf(GetQuestLogQuestText, nr)
    local stufe, leute = ruf(C_QuestLog.GetQuestDifficultyLevel, id), ruf(C_QuestLog.GetSuggestedGroupSize, id)
    schrift(f.kopf, 3); f.kopf:SetText("|cffffd100" .. (ruf(C_QuestLog.GetTitleForQuestID, id) or "Quest") .. "|r")
    schrift(f.unter, -1); f.unter:SetText((stufe and stufe > 0 and "Stufe " .. stufe or "") .. (leute and leute > 1 and ", am besten zu " .. (leute == 2 and "zweit" or leute .. "t") or ""))
    schrift(f.text)
    f.text:SetText((kurz and kurz ~= "" and "|cffffd100Was ist zu tun?|r\n|cffffffff" .. kurz .. "|r\n\n" or "") .. "|cffffd100Die Geschichte|r\n|cffd8d2c4" .. (lang and lang ~= "" and lang or "Das Spiel nennt dazu keinen Text.") .. "|r")
    local b, t = QF.QuestBelohnung(id), {}
    if b.xp > 0 then
        local voll = ruf(UnitXPMax, "player")
        t[#t + 1] = "|cffffffff" .. zahl(b.xp) .. " Erfahrung|r" .. (voll and voll > 0 and (" |cff9d9d9d(%s %% deiner Stufe)|r"):format((("%.1f"):format(b.xp / voll * 100):gsub("%.", ","))) or "")
    end
    if b.gold > 0 then t[#t + 1] = "|cffffffff" .. geld(b.gold) .. "|r" end
    for _, n in ipairs(b.zauber) do t[#t + 1] = "|cffffffffDu lernst: " .. n .. "|r" end
    schrift(f.lohn); f.lohn:SetText("|cffffd100Was bringt sie?|r" .. (#t > 0 and "\n" .. table.concat(t, "\n") or #b.liste == 0 and "\n|cffd8d2c4Das Spiel nennt keine Belohnung.|r" or ""))
    local y = f.text:GetStringHeight() + 14
    f.lohn:SetPoint("TOPLEFT", 0, -y); y = y + f.lohn:GetStringHeight() + 6
    local beste
    for i, x in ipairs(b.liste) do if x.wahl and x.plus and (not beste or x.plus > b.liste[beste].plus) then beste = i end end
    local n, wahlen, art = 0, 0, nil
    for _, x in ipairs(b.liste) do if x.wahl then wahlen = wahlen + 1 end end
    f.dazu:Hide(); f.eins:Hide()
    for i, x in ipairs(b.liste) do
        if x.wahl ~= art then
            art = x.wahl
            local k = x.wahl and f.eins or f.dazu
            schrift(k); k:SetText(x.wahl and wahlen > 1 and "|cffffd100Eins davon darfst du wählen:|r" or "|cffffd100Du bekommst:|r"); k:SetPoint("TOPLEFT", 0, -y); k:Show(); y = y + k:GetStringHeight() + 5
        end
        if n < STUECKE then
            n = n + 1
            local s, c = stueck(n), ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[x.guete]
            s.nr = x.nr; s.bild:SetTexture(x.bild); schrift(s.text)
            s.text:SetText((c and c.hex or "|cffffffff") .. x.name .. "|r" .. (x.anzahl > 1 and " x" .. x.anzahl or "")
                .. (x.plus and " |cff40ff40" .. (i == beste and wahlen > 1 and "am besten für dich" or "besser für dich") .. "|r" or ""))
            s:ClearAllPoints(); s:SetPoint("TOPLEFT", 0, -y); s:Show(); y = y + 28
        end
    end
    for i = n + 1, #f.stuecke do f.stuecke[i]:Hide() end
    f.inhalt:SetHeight(y + 4)
    local kopfHoch = f.kopf:GetStringHeight() + f.unter:GetStringHeight() + 26
    local h = math.min(HOCH, y + 4)
    f.rolle:SetPoint("TOPLEFT", 16, -kopfHoch); f.rolle:SetHeight(h); f:SetHeight(kopfHoch + h + 20)
    rolle(0)
end
local function baue()
    f = CreateFrame("Frame", "QuestFensterText", QF, "BackdropTemplate"); f:Hide()
    f:SetPoint("TOPLEFT", QF, "TOPRIGHT", 52, 0); f:SetWidth(BREIT); f:SetFrameStrata("HIGH"); f:SetFrameLevel(200); f:SetClampedToScreen(true); f:EnableMouse(true); f:EnableMouseWheel(true)
    f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    f:SetBackdropColor(0.05, 0.045, 0.055, 0.97); f:SetBackdropBorderColor(0.9, 0.7, 0.2, 0.9)
    f.kopf = f:CreateFontString(nil, "OVERLAY"); f.kopf:SetPoint("TOPLEFT", 16, -14); f.kopf:SetWidth(BREIT - 62); f.kopf:SetJustifyH("LEFT"); f.kopf:SetWordWrap(true)
    f.unter = f:CreateFontString(nil, "OVERLAY"); f.unter:SetPoint("TOPLEFT", f.kopf, "BOTTOMLEFT", 0, -3); f.unter:SetWidth(BREIT - 62); f.unter:SetJustifyH("LEFT"); f.unter:SetTextColor(0.5, 0.8, 1)
    f.zu = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.zu:SetPoint("TOPRIGHT", 0, 0); f.zu:SetScript("OnClick", function() f:Hide() end)
    f.rolle = CreateFrame("ScrollFrame", nil, f); f.rolle:SetWidth(BREIT - 32)
    f.inhalt = CreateFrame("Frame", nil, f.rolle); f.inhalt:SetSize(BREIT - 32, 10); f.rolle:SetScrollChild(f.inhalt)
    f.text = f.inhalt:CreateFontString(nil, "OVERLAY"); f.text:SetPoint("TOPLEFT"); f.text:SetWidth(BREIT - 36); f.text:SetJustifyH("LEFT"); f.text:SetWordWrap(true); f.text:SetSpacing(2)
    for _, k in ipairs({ "lohn", "dazu", "eins" }) do f[k] = f.inhalt:CreateFontString(nil, "OVERLAY"); f[k]:SetWidth(BREIT - 36); f[k]:SetJustifyH("LEFT"); f[k]:SetWordWrap(true); f[k]:SetSpacing(2) end
    f.mehr = f:CreateFontString(nil, "OVERLAY"); f.mehr:SetFont(STANDARD_TEXT_FONT, 10, ""); f.mehr:SetPoint("BOTTOM", 0, 5); f.mehr:SetText("|cff9d9d9dMausrad: weiterlesen|r")
    f.stuecke = {}
    f:SetScript("OnMouseWheel", function(_, d) rolle(-d * 45) end)
    if UISpecialFrames then table.insert(UISpecialFrames, "QuestFensterText") end   -- ESC schliesst
    C_Timer.NewTicker(1, function() if f:IsShown() then pcall(male) end end)   -- Belohnungen laedt das Spiel manchmal nach
end
function QF.ZeigeQuestText(id)
    if not f then baue() end
    if f:IsShown() and offen == id then f:Hide() return end
    offen, f.ab = id, 0
    if C_QuestLog.RequestLoadQuestByID then ruf(C_QuestLog.RequestLoadQuestByID, id) end
    if QuestFensterWeg then QuestFensterWeg:Hide() end
    if QuestFensterListe then QuestFensterListe:Hide() end
    f:Show(); male()
end
-- unsichtbarer Knopf auf dem Questnamen; Ziehen verschiebt weiter das ganze Fenster
function QF.TitelKnopf(titel, id)
    if not knopf then
        knopf = CreateFrame("Button", "QuestFensterTitel", QF); knopf:SetFrameLevel(QF:GetFrameLevel() + 5)
        knopf:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        knopf:RegisterForDrag("LeftButton")
        knopf:SetScript("OnDragStart", function() local z = QF:GetScript("OnDragStart"); if z then z(QF) end end)
        knopf:SetScript("OnDragStop", function() local z = QF:GetScript("OnDragStop"); if z then z(QF) end end)
        knopf:SetScript("OnClick", function() GameTooltip:Hide(); QF.ZeigeQuestText(knopf.id) end)
        knopf:SetScript("OnEnter", function() GameTooltip:SetOwner(knopf, "ANCHOR_TOPLEFT"); GameTooltip:AddLine("Quest lesen", 1, 0.82, 0); GameTooltip:AddLine("Text, Erfahrung und Belohnung", 1, 1, 1); GameTooltip:Show() end)
        knopf:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    if not (titel and id) then knopf:Hide() return end
    if f and f:IsShown() and offen ~= id and knopf.id == offen then offen, f.ab = id, 0; pcall(male) end   -- andere Quest markiert: das Fenster geht mit
    knopf.id = id
    knopf:ClearAllPoints(); knopf:SetPoint("TOPLEFT", titel, "TOPLEFT", -2, 2); knopf:SetPoint("BOTTOMRIGHT", titel, "BOTTOMRIGHT", 2, -2); knopf:Show()
end
