if not MichikusaKern.an("Berater") then return end -- Anzeige des Beraters: nur Bilder, Farben und Schriften, die das Spiel selbst benutzt. Nichts laeuft im Dauertakt.
-- Eigene Rahmen haengen an den Spielfenstern, nie umgekehrt; Spielknoepfe werden nicht veraendert.
local ADDON, B = MichikusaKern.modul("Berater")
local hol, text = B.hol, B.text
-- Zeichen: 1 = kleiner gruener Pfeil, 2 = kleiner Punkt, 3 = nur Text
local PFEIL, PUNKT = "bags-greenarrow", { gruen = "Interface\\COMMON\\Indicator-Green", gelb = "Interface\\COMMON\\Indicator-Yellow", rot = "Interface\\COMMON\\Indicator-Red", grau = "Interface\\COMMON\\Indicator-Gray" }
local function zeichen() return B.db().zeichen or 1 end
local function aus() return B.db().aus == true end
local function sicher(fn) return function(...) local g, f = pcall(fn, ...); if not g then B.fehler = f end end end
B.sicher = sicher
local function farbe(fs, f) local c = B.FARBE[f] or B.FARBE.gelb; fs:SetTextColor(c[1], c[2], c[3]) end
local function male(t, f, pfeil)   -- setzt Pfeil oder Punkt; false = nichts zeigen
    if not f or zeichen() == 3 then t:Hide() return end
    if f == "gruen" and zeichen() == 1 and pfeil ~= false then t:SetTexture(nil); t:SetAtlas(PFEIL); t:SetSize(13, 14) else t:SetTexture(PUNKT[f]); t:SetTexCoord(0, 1, 0, 1); t:SetSize(12, 12) end
    t:Show()
end

-- Gegenstandsfenster ------------------------------------------------------------------------------------------
local function beuteFenster(tt)   -- gehoert der Hinweis zu Beute oder Wuerfeln? Dann auch sagen, wem es passt
    local o = hol(tt.GetOwner, tt)
    for _ = 1, 3 do
        if type(o) ~= "table" then return end
        if o.rollID or type(o.GetSlotIndex) == "function" then return true end
        o = o.GetParent and hol(o.GetParent, o)
    end
end
local function hinweis(tt)
    if aus() or (tt ~= GameTooltip and tt ~= ItemRefTooltip) or not tt.GetItem and not TooltipUtil then return end
    local _, link = hol(TooltipUtil and TooltipUtil.GetDisplayedItem or tt.GetItem, tt)
    link = text(link)
    if not link then return end
    local r = B.urteil(link)
    if not r then return end
    if r.art == "an" then   -- Angelegtes: nur, wenn in der Tasche Besseres liegt
        local o = hol(tt.GetOwner, tt)
        local p = type(o) == "table" and o.GetID and hol(o.GetID, o)
        local b = p and PaperDollFrame and hol(PaperDollFrame.IsVisible, PaperDollFrame) and B.besserJePlatz()[p]
        if b then tt:AddLine(("In der Tasche liegt Besseres: %s%s"):format(b.link, b.proz and " (" .. B.plus(b.proz) .. ")" or ""), 0.12, 1, 0, true); tt:Show() end
        return
    end
    local beute = beuteFenster(tt)
    if r.art == "nie" and not beute then return end   -- das Spiel schreibt es dort schon rot
    local t, f, klein = B.zeile(r)
    if not t then return end
    local c = B.FARBE[f == "gruen" and "gruen" or (beute and f or "grau")]
    tt:AddLine(t, c[1], c[2], c[3], true)
    if klein then tt:AddLine(klein, 0.62, 0.62, 0.62, true) end
    local g = beute and B.gruppenHinweis(link)
    if g then tt:AddLine(g, 0.62, 0.62, 0.62, true) end
    tt:Show()
end

-- Taschen -----------------------------------------------------------------------------------------------------
local marken = setmetatable({}, { __mode = "k" })   -- [Spielknopf] = unsere Textur
local function marke(knopf, ecke, x, y)
    local t = marken[knopf]
    if not t then t = knopf:CreateTexture(nil, "OVERLAY", nil, 7); t:SetPoint(ecke or "TOPLEFT", knopf, ecke or "TOPLEFT", x or 1, y or -1); t:Hide(); marken[knopf] = t end
    return t
end
local function istBesser(link) local r = not aus() and B.urteil(link); return r and r.art == "besser" and not r.spaeter end
local function tasche(f)
    if not (f and f.EnumerateValidItems and hol(f.IsShown, f)) then return end
    for _, k in f:EnumerateValidItems() do
        local link = text(hol(C_Container.GetContainerItemLink, hol(k.GetBagID, k) or -1, hol(k.GetID, k) or -1))
        local gut = link and istBesser(link)
        if gut or marken[k] then male(marke(k), gut and "gruen") end
    end
end
local function taschenRahmen()
    local l = { ContainerFrameCombinedBags }
    for i = 1, NUM_CONTAINER_FRAMES or 13 do l[#l + 1] = _G["ContainerFrame" .. i] end
    return l
end
local function baganator()
    local a = Baganator and Baganator.API
    if not (a and a.RegisterCornerWidget) or B.baganator then return end
    B.baganator = a
    a.RegisterCornerWidget("Berater: besser für dich", "berater_besser", function(t, d)
        local link = d and text(d.itemLink)
        if not link or aus() then return false end
        local _, loc = B.art(link)
        if not (loc and B.PLATZ[loc]) then return false end
        local r = B.urteil(link)
        if not r then return nil end   -- Daten fehlen noch, Baganator fragt spaeter wieder
        local gut = r.art == "besser" and not r.spaeter
        if gut then male(t, "gruen") end
        return gut and zeichen() ~= 3
    end, function(k) local t = k:CreateTexture(nil, "OVERLAY"); t:SetSize(13, 14); t:SetAtlas(PFEIL); return t end, { corner = "top_left", priority = 1 })
end

-- Charakterfenster: kleine Leiste unten am Fenster und Zeichen an den Plaetzen --------------------------------------
local SLOT = { "Head", "Neck", "Shoulder", nil, "Chest", "Waist", "Legs", "Feet", "Wrist", "Hands", "Finger0", "Finger1", "Trinket0", "Trinket1", "Back", "MainHand", "SecondaryHand", "Ranged" }
local leiste
local leisteZeichnen, talente
local function knopf(eltern)
    local k = CreateFrame("Button", nil, eltern); k:SetHeight(16)
    k.t = k:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); k.t:SetPoint("LEFT")
    k:SetScript("OnEnter", function(s) s.t:SetTextColor(1, 1, 1); if s.tipp then s.tipp(s) end end)
    k:SetScript("OnLeave", function(s) farbe(s.t, s.an and "gelb" or "grau"); if s.tipp then GameTooltip:Hide() end end)
    return k
end
local function rahmen(eltern, name)   -- dunkler Kasten mit dem Rand der Hinweisfenster des Spiels
    local f = CreateFrame("Frame", name, eltern, BackdropTemplateMixin and "BackdropTemplate" or nil)
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        f:SetBackdropColor(0.05, 0.04, 0.03, 0.92); f:SetBackdropBorderColor(0.6, 0.5, 0.35, 1)
    end
    return f
end
-- eine Zeile aus Text und anklickbaren Woertern; Woerter werden wiederverwendet
local function zeile(eltern) return { e = eltern, w = {}, titel = eltern:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall") } end
local function zeileSetzen(z, titel, punkt, x0, y, woerter)   -- woerter: { Text, aktiv, Klick, Hinweis }; liefert die Breite
    z.titel:SetText(titel); z.titel:ClearAllPoints(); z.titel:SetPoint(punkt, x0, y); z.titel:Show()
    local x = x0 + z.titel:GetStringWidth() + 8
    for i = 1, math.max(#woerter, #z.w) do
        local k, w = z.w[i] or knopf(z.e), woerter[i]; z.w[i] = k
        k:SetShown(w ~= nil)
        if w then
            k.t:SetText(w[1]); k.an = w[2]; farbe(k.t, w[2] and "gelb" or "grau")
            k:SetWidth(k.t:GetStringWidth()); k:ClearAllPoints(); k:SetPoint(punkt, z.e, punkt, x, y); k:SetScript("OnClick", w[3]); k.tipp = w[4]
            x = x + k.t:GetStringWidth() + 14
        end
    end
    return x - 5
end
local function zeileWeg(z) z.titel:Hide(); for _, k in ipairs(z.w) do k:Hide() end end
-- uebernimmt den Entwurf aus dem Auswahlfenster und sagt es in einem Satz im Chat
function B.uebernimm(e)
    local alt, altU = B.wahl(e.gruppe), B.unterwegs(e.gruppe)
    local war = select(2, B.wahl(e.gruppe))
    B.setzeWahl(e.nr, e.gruppe)
    if e.fest or e.allein ~= B.unterwegs(e.gruppe) then B.setzeUnterwegs(e.allein, e.gruppe) end
    if e.kleid then B.setzeKleid(e.kleid, e.gruppe) end
    if war and alt == e.nr and altU == e.allein then return end
    print("|cffffd100Berater:|r Du spielst jetzt " .. B.kurz(e.nr, e.allein) .. ".")
end
-- Begleiter: eine ruhige Zeile, Einzelheiten beim Ueberfahren, auf Wunsch der Fundort auf der Karte
local function begleiterTipp(zweck)
    return function(k)
        GameTooltip:SetOwner(k, "ANCHOR_RIGHT")
        GameTooltip:SetText((B.klasse() == "HUNTER" and "Tiere " or "Dämonen ") .. B.zweckText(zweck), 1, 0.82, 0)
        for i, r in ipairs(B.rangliste(zweck)) do GameTooltip:AddLine(("%d. |cffffffff%s|r: %s"):format(i, r[1], r[2]), 0.8, 0.78, 0.72, true) end
        GameTooltip:AddLine(B.begleiterHinweis(zweck), 1, 0.82, 0, true)
        if B.klasse() == "HUNTER" then GameTooltip:AddLine("Reihenfolge nach Classic-Werten, für Forever noch nicht bestätigt. Dein Tier darf beim Zähmen höchstens deine Stufe haben.", 0.62, 0.62, 0.62, true); GameTooltip:AddLine("|cffffd166Klick:|r alle passenden Tiere als Liste", 1, 1, 1, true) end
        GameTooltip:Show()
    end
end
local function karteZeigen(o)   -- setzt nur ein Ziel im Quest-Fenster, wenn es da ist
    if B.imKampf() or not o or not (QuestFenster and type(QuestFenster.SetzeZiel) == "function") then return end
    pcall(QuestFenster.SetzeZiel, { k = o.k, x = o.x / 100, y = o.y / 100, name = o.name, titel = "Zähmbar: " .. o.art, zusatz = "Stufe " .. o.stufe .. (o.selten and ", selten" or "") })
end
-- Liste aller passenden Tiere: neun Zeilen, Mausrad rollt, Klick setzt das Ziel
local tierFeld, tierAb, tierListe = nil, 0, {}
local function tierMalen()
    local f, l = tierFeld, tierListe
    tierAb = math.max(0, math.min(tierAb, #l - 9))
    for i, z in ipairs(f.zeilen) do
        local o = l[i + tierAb]
        z.o = o; z:SetShown(o ~= nil)
        if o then
            z.links:SetText(("%s |cff9d9d9d%s, %s%s|r"):format(o.name, o.art, o.stufe, o.selten and ", |cff80c8ffselten|r|cff9d9d9d" or o.elite and ", Elite" or "") .. (B.lehrtNeues(o.npc) and " |cff40ff40lehrt|r" or ""))
            z.rechts:SetText(o.gebiet)
        end
    end
    f.stand:SetText(#l > 9 and ("%d bis %d von %d, Mausrad"):format(tierAb + 1, math.min(tierAb + 9, #l), #l) or "")
end
local function tierFenster(eltern, zweck)
    if tierFeld and tierFeld:IsShown() then tierFeld:Hide() return end
    if not tierFeld then
        local f = rahmen(eltern, "BeraterTiere"); tierFeld = f
        f:SetWidth(372); f:EnableMouse(true); f:EnableMouseWheel(true); f:SetFrameStrata("HIGH"); f:SetClampedToScreen(true)
        f:SetScript("OnMouseWheel", function(_, d) tierAb = tierAb - d * 3; tierMalen() end)
        f.kopf = f:CreateFontString(nil, "ARTWORK", "GameFontNormal"); f.kopf:SetPoint("TOPLEFT", 11, -10)
        f.stand = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); f.stand:SetPoint("TOPRIGHT", -32, -12)
        f.zu = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.zu:SetSize(22, 22); f.zu:SetPoint("TOPRIGHT", -3, -3); f.zu:SetScript("OnClick", function() f:Hide() end)
        f.leer = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); f.leer:SetPoint("TOPLEFT", 11, -34); f.leer:SetWidth(350); f.leer:SetJustifyH("LEFT")
        f.zeilen = {}
        for i = 1, 9 do
            local z = CreateFrame("Button", nil, f); z:SetSize(352, 18); z:SetPoint("TOPLEFT", 10, -30 - (i - 1) * 18)
            z:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
            z.rechts = z:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall"); z.rechts:SetPoint("RIGHT", -2, 0); z.rechts:SetJustifyH("RIGHT")
            z.links = z:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); z.links:SetPoint("LEFT", 2, 0); z.links:SetPoint("RIGHT", z.rechts, "LEFT", -6, 0); z.links:SetJustifyH("LEFT"); z.links:SetWordWrap(false)
            z:SetScript("OnClick", function() karteZeigen(z.o) end)
            z:SetScript("OnEnter", function()
                local o = z.o
                GameTooltip:SetOwner(z, "ANCHOR_RIGHT"); GameTooltip:SetText(o.name, 1, 0.82, 0)
                GameTooltip:AddLine(o.art .. ": " .. o.grund, 1, 1, 1, true)
                GameTooltip:AddLine("Stufe " .. o.stufe .. ", " .. o.gebiet .. (o.selten and ", selten: taucht nur ab und zu auf" or "") .. (o.elite and ", Elite: besonders stark" or ""), 0.8, 0.78, 0.72, true)
                for _, x in ipairs(B.lehrt(o.npc)) do   -- was man von ihm lernt, wenn man es zaehmt und damit kaempft
                    local c = x.neu and x.kann ~= false and 1 or 0
                    GameTooltip:AddLine("Lehrt: " .. x.name .. " Rang " .. x.rang .. (x.neu == false and ", kannst du schon" or x.kann == false and ", nichts für das Tier, das du dabeihast" or x.neu and ", noch neu für dich" or ""), 0.6 - c * 0.35, 0.6 + c * 0.4, 0.6 - c * 0.35, true)
                end
                if QuestFenster then GameTooltip:AddLine("|cffffd166Klick:|r auf der Karte zeigen", 1, 1, 1, true) end
                GameTooltip:Show()
                if QuestFenster and type(QuestFenster.FigurZeig) == "function" then pcall(QuestFenster.FigurZeig, o.npc) end   -- lebendes Bild des Tiers
            end)
            z:SetScript("OnLeave", function() GameTooltip:Hide() end)
            f.zeilen[i] = z
        end
    end
    local f, naechst = tierFeld, nil
    tierListe, naechst = B.tierListe(zweck, B.stufe(), hol(UnitFactionGroup, "player")); tierAb = 0
    f:SetParent(eltern); f:ClearAllPoints(); f:SetPoint("BOTTOMLEFT", eltern, "BOTTOMRIGHT", 4, 0)
    f.kopf:SetText("Passende Tiere " .. B.zweckText(zweck))
    f.leer:SetText(#tierListe > 0 and "" or naechst and ("Auf Stufe %d gibt es noch keins. Ab Stufe %d: %s (%s, %s)."):format(B.stufe(), naechst.lo, naechst.name, naechst.art, naechst.gebiet) or "Hier ist kein passendes Tier bekannt.")
    f:SetHeight(#tierListe > 0 and 38 + 18 * math.min(9, #tierListe) or 66)
    tierMalen(); f:Show()
    if GameTooltip.Hide then GameTooltip:Hide() end
end
local function begleiterPlan(name, id, eltern)
    local satz, passt, alt, zweck = B.begleiter(name, id)
    if not satz then return end
    local tipp = begleiterTipp(zweck)
    local p = { { satz, { { "Einzelheiten", false, B.klasse() == "HUNTER" and function() tierFenster(eltern, zweck) end or tipp, tipp } } } }
    if not passt and alt then
        local t, ort = B.alternative(alt)
        local w = {}
        if ort and QuestFenster and type(QuestFenster.SetzeZiel) == "function" then
            w[1] = { "auf der Karte zeigen", false, function() karteZeigen(ort) end }
        end
        p[2] = { "Besser: " .. t, w }
    end
    return p
end
local function bauLeiste()
    leiste = rahmen(PaperDollFrame, "BeraterLeiste"); leiste:SetHeight(24)
    leiste:SetPoint("TOPLEFT", CharacterFrame, "BOTTOMLEFT", 8, 2)
    leiste.z = { zeile(leiste), zeile(leiste) }
    leiste.knopf = CreateFrame("Button", nil, leiste, "UIPanelButtonTemplate"); leiste.knopf:SetSize(86, 21); leiste.knopf:SetPoint("RIGHT", -5, 0)
    leiste.knopf:SetScript("OnClick", function() B.oeffneAuswahl(nil, CharacterFrame) end)
    leiste:EnableMouse(true)
end
function leisteZeichnen()
    if not (PaperDollFrame and CharacterFrame) then return end
    if aus() then if leiste then leiste:Hide() end return end
    local kl = B.klasse()
    local liste = kl and B.SPIELWEISEN[kl]
    if not liste then return end
    if not leiste then bauLeiste() end
    local nr, fest = B.wahl()
    local breite, n = 0, 0
    local plan = {}
    local begl
    if (kl == "HUNTER" or kl == "WARLOCK") and PaperDollPetLevelInfo and hol(PaperDollPetLevelInfo.IsShown, PaperDollPetLevelInfo) then local n, id = hol(UnitCreatureFamily, "pet"); begl = begleiterPlan(n, id, CharacterFrame) end
    if tierFeld and hol(tierFeld.GetParent, tierFeld) == CharacterFrame and not begl then tierFeld:Hide() end
    if begl then plan = begl   -- Begleiteransicht im Charakterfenster: statt der Spielweise das Urteil zum Tier oder Daemon
    elseif fest then
        local _, eigens, was = B.kleidTeile()
        plan[1] = { "Du spielst: |cffffd100" .. B.kurz(nr, (B.unterwegs())) .. "|r" .. (eigens and " |cff9d9d9d(Kleidung für " .. was:gsub("%+", " und ") .. ")|r" or ""), {} }
    else plan[1] = { "Sag mir, wie du spielst. Dann helfe ich dir.", {} }
    end
    n = #plan
    leiste:SetHeight(6 + 18 * n)
    for i, z in ipairs(leiste.z) do
        if plan[i] then breite = math.max(breite, zeileSetzen(z, plan[i][1], "LEFT", 9, ((n + 1) / 2 - i) * 18, plan[i][2])) else zeileWeg(z) end
    end
    leiste.knopf:SetShown(not begl)
    if not begl then leiste.knopf:SetText(fest and "ändern" or "auswählen"); leiste:SetHeight(28); breite = breite + 92 end
    leiste:SetWidth(breite + 5); leiste:Show()
end
local platzRahmen
local function plaetze()
    if not (PaperDollItemsFrame and hol(PaperDollItemsFrame.IsVisible, PaperDollItemsFrame)) then return end
    if not platzRahmen then platzRahmen = CreateFrame("Frame", nil, PaperDollItemsFrame); platzRahmen:SetFrameLevel(200); platzRahmen.t = {} end
    local b = aus() and {} or B.besserJePlatz()
    for i, n in pairs(SLOT) do
        local s = _G["Character" .. n .. "Slot"]
        if s and (b[i] or platzRahmen.t[i]) then
            local t = platzRahmen.t[i]
            if not t then t = platzRahmen:CreateTexture(nil, "OVERLAY"); t:SetPoint("TOPRIGHT", s, "TOPRIGHT", 2, 2); platzRahmen.t[i] = t end
            male(t, b[i] and "gruen")
        end
    end
end

-- Talentfenster --------------------------------------------------------------------------------------------------
-- Zeile 1: die gemeinsame Wahl, Zeile 2: naechster Punkt. Ueber dem echten Baum liegt der fertige Weg: Zielpunkte in Weiss,
-- Fertiges mit Haken, der naechste Punkt blinkt gruen. Es wird nichts verteilt.
local tal, ansicht   -- ansicht: im Auswahlfenster gerade angeklickte Spielweise, sie wird schon vor "Fertig" gezeigt
local HAKEN = "Talents-Checkmark-c60"
local function marke_(i)   -- Zeichen fuer einen Talentplatz
    local m = tal.m[i]
    if m then return m end
    m = CreateFrame("Frame", nil, tal.ueber); m:EnableMouse(false)
    m.dunkel = m:CreateTexture(nil, "BACKGROUND"); m.dunkel:SetAllPoints(); m.dunkel:SetColorTexture(0, 0, 0, 0.55)
    m.hell = m:CreateTexture(nil, "BACKGROUND"); m.hell:SetAllPoints(); m.hell:SetColorTexture(1, 0.85, 0.45, 0.17); m.hell:SetBlendMode("ADD")   -- Zieltalente bleiben erkennbar, auch wenn sie noch gesperrt sind
    m.rand = m:CreateTexture(nil, "BORDER"); m.rand:SetAllPoints(); m.rand:SetAtlas("talents-node-square-red"); m.rand:SetAlpha(0.6)
    m.grund = m:CreateTexture(nil, "ARTWORK"); m.grund:SetColorTexture(0.04, 0.035, 0.03, 0.95); m.grund:SetPoint("BOTTOMRIGHT", -1, 2)   -- liegt auf der Zahl des Spiels, unsere sagt beides: "2/5"
    m.zahl = m:CreateFontString(nil, "OVERLAY", "NumberFontNormal"); m.zahl:SetPoint("CENTER", m.grund, "CENTER", 0, 0)
    m.haken = m:CreateTexture(nil, "OVERLAY"); m.haken:SetSize(20, 15); m.haken:SetPoint("CENTER", m, "TOPLEFT", 1, 1); m.haken:SetAtlas(HAKEN)
    tal.m[i] = m
    return m
end
local function talKnopf(text_, klick)
    local b = CreateFrame("Button", nil, tal, "UIPanelButtonTemplate"); b:SetText(text_); b:SetSize(130, 22); b:SetScript("OnClick", klick)
    return b
end
local function bauTalente(f)
    tal = CreateFrame("Frame", "BeraterTalente", f); tal:SetAllPoints(f); tal:SetFrameLevel(3000); tal:EnableMouse(false)
    tal.kopf = CreateFrame("Frame", nil, tal); tal.kopf:SetSize(10, 10); tal.kopf:SetPoint("TOPLEFT", f.BackgroundBorder or f, "TOPLEFT", 26, -14)
    tal.titel = tal:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); tal.titel:SetPoint("TOPLEFT", tal.kopf, "TOPLEFT", 0, 0)
    tal.knopf = CreateFrame("Button", nil, tal, "UIPanelButtonTemplate"); tal.knopf:SetSize(86, 19); tal.knopf:SetPoint("LEFT", tal.titel, "RIGHT", 10, 1)
    tal.knopf:SetScript("OnClick", function() B.oeffneAuswahl(tal.gruppe, f, hol(f.GetConfigID, f)) end)
    tal.text = tal:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); tal.text:SetPoint("TOPLEFT", tal.kopf, "TOPLEFT", 0, -19); tal.text:SetJustifyH("LEFT")
    tal.ring = CreateFrame("Frame", nil, tal); tal.ring:EnableMouse(false); tal.ring:SetFrameLevel(3010)
    tal.ring.r = tal.ring:CreateTexture(nil, "ARTWORK"); tal.ring.r:SetAllPoints(); tal.ring.r:SetAtlas("talents-node-square-green")
    tal.ring.t = tal.ring:CreateTexture(nil, "OVERLAY"); tal.ring.t:SetPoint("CENTER"); tal.ring.t:SetAtlas("talents-node-square-greenglow"); tal.ring.t:SetBlendMode("ADD")
    local g = tal.ring:CreateAnimationGroup()   -- sanftes Blinken
    if g then
        g:SetLooping("BOUNCE")
        local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.3); a:SetDuration(0.9); a:SetSmoothing("IN_OUT")
        g:Play()
    end
    tal.ueber = CreateFrame("Frame", nil, tal); tal.ueber:SetAllPoints(tal); tal.ueber:EnableMouse(false); tal.ueber:Hide()
    tal.m = {}
    -- neben "aendern" in der Kopfzeile: dort sitzt es bei jeder Fenstergroesse richtig
    tal.auf = talKnopf("Zahlen ausblenden", function() B.db().zahlenAus = not B.db().zahlenAus or nil; talente() end)
    tal.auf:SetSize(136, 19); tal.auf:SetPoint("LEFT", tal.knopf, "RIGHT", 6, 0)
    -- hinter den Knoepfen: in Zeile 2 lief der Hinweis in "Unverteilte Talentpunkte" hinein
    tal.neben = tal:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); tal.neben:SetPoint("LEFT", tal.auf, "RIGHT", 10, 0); tal.neben:SetJustifyH("LEFT")
    -- Vorschau: oben in der freien Zeile zwischen den Reitern und der Suche
    local v = CreateFrame("Frame", nil, tal); tal.vor = v; v:SetSize(330, 22); v:SetPoint("LEFT", tal.kopf, "TOPLEFT", 400, 26); v:EnableMouse(true); v:EnableMouseWheel(true)
    v:SetScript("OnMouseWheel", function(_, d) B.baumSchritt(d, 1); talente() end)
    local function k(text_, breite, x, klick, hilfe)
        local b = CreateFrame("Button", nil, v, "UIPanelButtonTemplate"); b:SetText(text_); b:SetSize(breite, 19); b:SetPoint("LEFT", v, "LEFT", x, 0)
        b:SetScript("OnClick", function() klick(); talente() end)
        b:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_BOTTOM"); GameTooltip:SetText(hilfe, 1, 0.82, 0, 1, true); GameTooltip:Show() end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return b
    end
    v.jetzt = k("Jetzt", 60, 0, function() B.setzeBaumBis("jetzt") end, "Nur die Punkte zeigen, die du auf deiner jetzigen Stufe haben solltest.")
    v.weniger = k("-", 24, 66, function() B.baumSchritt(-1, 5) end, "Weniger weit vorausschauen. Mit dem Mausrad Stufe für Stufe.")
    v.stand = v:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); v.stand:SetPoint("LEFT", v, "LEFT", 92, 0); v.stand:SetWidth(136); v.stand:SetJustifyH("CENTER")
    v.mehr = k("+", 24, 230, function() B.baumSchritt(1, 5) end, "Weiter vorausschauen. Mit dem Mausrad Stufe für Stufe.")
    v.alles = k("Alles", 60, 260, function() B.setzeBaumBis(nil) end, "Den vollständigen Baum bis Stufe 60 zeigen.")
end
local function platziere(m, k)   -- genau auf den Talentknopf, auch wenn das Spiel die Knoepfe anders skaliert als das Fenster
    local a, b = hol(k.GetEffectiveScale, k), hol(tal.GetEffectiveScale, tal)
    m:SetScale(type(a) == "number" and type(b) == "number" and b > 0 and a / b or 1)
    m:ClearAllPoints(); m:SetPoint("CENTER", k, "CENTER"); m:SetSize(k:GetSize())
end
local function zielZeichnen(f, wo, raenge, nr)   -- legt Zielpunkte und Haken ueber den echten Baum
    local bis = B.baumBis()
    local z, anders = B.zielbaum(raenge, B.klasse(), nr, bis, tal.allein)
    if bis < 60 then for sp, r in pairs(raenge) do if r > 0 and not z[sp] and B.TALENTE[B.klasse()][sp] then z[sp] = { ziel = 0, ist = r } end end end   -- erst spaeter dran: roter Rand
    local i = 0
    for sp, id in pairs(wo) do
        local k = hol(f.GetTalentButtonByNodeID, f, id)
        if k then
            i = i + 1
            local m, e = marke_(i), z[sp]
            platziere(m, k)
            local zuviel, offen_ = e and e.ist > e.ziel or false, e and e.ist < e.ziel or false
            m.dunkel:SetShown(not e); m.hell:SetShown(offen_); m.rand:SetShown(zuviel)
            m.haken:SetShown(e and e.ziel > 0 and e.ist == e.ziel or false)
            local t = (offen_ or zuviel and e.ziel > 0) and (e.ist > 0 and e.ist .. "/" .. e.ziel or tostring(e.ziel)) or ""
            m.zahl:SetText(t); m.grund:SetShown(t ~= ""); m.grund:SetSize(#t > 1 and 28 or 18, 17)
            if zuviel then m.zahl:SetTextColor(1, 0.5, 0.42) else m.zahl:SetTextColor(1, 1, 1) end
            m:Show()
        end
    end
    for n = i + 1, #tal.m do tal.m[n]:Hide() end
    return anders
end
function talente()
    local f = PlayerSpellsFrame and PlayerSpellsFrame.TalentsFrame
    if not (f and hol(f.IsVisible, f)) then ansicht = nil return end
    if f.IsInspecting and hol(f.IsInspecting, f) then if tal then tal:Hide() end return end
    if not tal then bauTalente(f) end
    if aus() then tal:Hide() return end
    local config = hol(f.GetConfigID, f)
    local gruppe = f.GetTab and hol(f.GetTab, f) or nil
    if gruppe ~= tal.gruppe then if tal.gruppe then B.schliesseAuswahl() end; tal.gruppe = gruppe end
    local kl = B.klasse()
    local nr, fest = B.wahl(gruppe)
    if not (config and kl and nr and B.WEGE[kl .. nr]) then tal:Hide() return end
    local raenge, wo = B.raenge(config)
    if not next(wo) then tal:Hide() return end
    tal:Show()
    B.setzeVoraus(B.gesamtPunkte(config), B.stufe())
    local liste, zeig, allein = B.SPIELWEISEN[kl], nr, B.unterwegs(gruppe)
    local en, eu = B.auswahlOffen(gruppe)
    ansicht = en
    if ansicht then zeig, allein = en, eu end   -- der Baum zeigt schon, was im Auswahlfenster gerade angeklickt ist
    tal.allein = allein
    -- Zeile 1
    tal.titel:SetText((ansicht and "Zum Ansehen: |cffffd100" .. B.kurz(zeig, allein) .. "|r") or fest and "Du spielst: |cffffd100" .. B.kurz(nr, allein) .. "|r" or "Sag mir, wie du spielst. Dann helfe ich dir.")
    tal.knopf:SetText(fest and "ändern" or "auswählen")
    -- Zeile 2 und Baum
    local sp, grund = B.naechsterPunkt(raenge, kl, zeig, allein)
    local zahlen = (fest or ansicht ~= nil) and not B.db().zahlenAus
    tal.ueber:SetShown(zahlen)
    local bis = B.baumBis()
    tal.vor:SetShown(zahlen and B.stufe() < 60)
    tal.vor.stand:SetText(bis >= 60 and "Zeigt: vollständig" or bis == B.stufe() and "Zeigt: jetzt (Stufe " .. bis .. ")" or "Zeigt: bis Stufe " .. bis)
    local anders
    if zahlen then anders = zielZeichnen(f, wo, raenge, zeig) else local _, n = B.zielbaum(raenge, kl, zeig, 60, allein); anders = n end
    local t = {}
    if sp then
        local name = C_Spell and text(hol(C_Spell.GetSpellName, sp)) or B.TALENTE[kl][sp][6]
        local p = B.punkte(raenge, kl)
        local ab = p[1] + p[2] + p[3] + 10 - B.voraus()   -- den ersten Punkt gibt es auf Stufe 10, mit "Talentiert" frueher
        t[1] = ("%s |cffffffff%s|r (%s)"):format(ab > B.stufe() and "Dein nächster Punkt, ab Stufe " .. ab .. ":" or "Dein nächster Punkt:", name, grund or "")
    else t[1] = "Alle Punkte sind verteilt." end
    local frueh = B.zuFrueh(raenge, kl, zeig, allein)
    tal.neben:SetText(frueh >= 5 and ("|cffffa040%d Punkte wären jetzt woanders besser. Umlernen lohnt sich.|r"):format(frueh) or (anders or 0) > 0 and ("|cff9d9d9d%d %s anders, Umlernen kostet Gold.|r"):format(anders, anders == 1 and "Punkt liegt" or "Punkte liegen") or "")
    tal.text:SetText(table.concat(t, "  ")); farbe(tal.text, "gelb")
    tal.auf:SetShown(fest or ansicht ~= nil); tal.auf:SetText(B.db().zahlenAus and "Zahlen einblenden" or "Zahlen ausblenden")
    -- der naechste Punkt blinkt gruen, auch wenn gerade keiner frei ist
    local k = sp and hol(f.GetTalentButtonByNodeID, f, wo[sp])
    if not k or zeichen() == 3 and not zahlen then tal.ring:Hide() return end
    platziere(tal.ring, k)
    local b, h = k:GetSize()
    tal.ring.t:SetSize(b * 1.4, h * 1.4); tal.ring:Show()
end

-- Hinweis des Spiels zum Talent: eine Zeile von uns dazu, warum es empfohlen ist
local function talentHinweis(_, k, tt)
    if aus() or not (tal and hol(tal.IsVisible, tal) and k and tt and tt.AddLine) then return end
    local id = k.GetNodeID and hol(k.GetNodeID, k)
    if not id then return end
    local f = PlayerSpellsFrame.TalentsFrame
    local kl, nr = B.klasse(), ansicht or B.wahl(tal.gruppe)
    local raenge, wo = B.raenge(hol(f.GetConfigID, f))
    local sp
    for s, n in pairs(wo) do if n == id then sp = s end end
    local z, _, naechster = B.zielbaum(raenge, kl, nr, 60, tal.allein)
    local e = z and sp and z[sp]
    if not e then return end
    if e.ziel == 0 then tt:AddLine(("Gehört nicht zu %s."):format(B.SPIELWEISEN[kl][nr][1]), 0.62, 0.62, 0.62, true)
    else
        local g = B.TALENTE[kl][sp][4]
        tt:AddLine(("%s: %s."):format(sp == naechster and "Als Nächstes empfohlen" or e.ist >= e.ziel and "Erledigt" or "Empfohlen mit " .. e.ziel .. (e.ziel == 1 and " Punkt" or " Punkten"), g or ""), 1, 0.82, 0, true)
        if e.von and e.ist < e.ziel then tt:AddLine(e.von == e.bis and ("Dran auf Stufe %d."):format(e.von) or ("Dran auf Stufe %d bis %d."):format(e.von, e.bis), 0.8, 0.78, 0.72, true) end
        local ab = B.baumBis() < 60 and e.ist > 0 and B.abStufe(kl, nr, tal.allein, sp)
        if ab and ab > B.baumBis() then tt:AddLine(("Im Plan erst ab Stufe %d dran."):format(ab), 1, 0.5, 0.42, true) end
        if e.ist > e.ziel then tt:AddLine(("%d davon %s anders besser."):format(e.ist - e.ziel, e.ist - e.ziel == 1 and "wäre" or "wären"), 1, 0.5, 0.42, true) end
    end
    tt:Show()
end
B.talentHinweis = talentHinweis

-- Stall --------------------------------------------------------------------------------------------------------
local stall
local function stallZeile()
    if not (StableFrame and hol(StableFrame.IsShown, StableFrame)) or B.klasse() ~= "HUNTER" then return end
    if not stall then stall = rahmen(StableFrame, "BeraterStall"); stall:SetPoint("TOPLEFT", StableFrame, "BOTTOMLEFT", 8, 2); stall:EnableMouse(true); stall.z = { zeile(stall), zeile(stall) } end
    local i = hol(C_StableInfo and C_StableInfo.GetStablePetInfo, StableFrame.selectedPet or 1)
    local plan = not aus() and begleiterPlan(i and text(i.familyName), nil, StableFrame)
    if not plan then stall:Hide() return end
    local breite = 0
    stall:SetHeight(6 + 18 * #plan)
    for n, z in ipairs(stall.z) do
        if plan[n] then breite = math.max(breite, zeileSetzen(z, plan[n][1], "LEFT", 9, ((#plan + 1) / 2 - n) * 18, plan[n][2])) else zeileWeg(z) end
    end
    stall:SetWidth(breite + 5); stall:Show()
end

-- Wuerfeln, Beute, Questbelohnungen ---------------------------------------------------------------------------------
local wurf, legende = {}, nil
local BILD = { bedarf = "ampel_haken", gier = "ampel_muenze", passen = "ampel_hand" }   -- Zeichen zusaetzlich zur Farbe
B.AMPELFARBE = { bedarf = "gruen", gier = "gelb", passen = "rot" }
local function bild(was) return MichikusaKern and MichikusaKern.BILDER and MichikusaKern.BILDER .. BILD[was] end
local AMPEL = {   -- Wort, Farbe, Knopf des Spiels
    bedarf = { "BEDARF", 0.1, 1, 0.1, "NeedButton" }, gier = { "GIER", 1, 0.82, 0, "GreedButton" },
    passen = { "PASSEN", 1, 0.12, 0.1, "PassButton" },
}
local function wuerfel(f)   -- Ampel: das ganze Fenster und der passende Knopf leuchten, darunter ein grosses Wort. Geklickt wird immer selbst
    local z = wurf[f]
    if not z then
        z = CreateFrame("Frame", nil, f); z:SetSize(280, 58); z:SetPoint("LEFT", f, "RIGHT", 14, 0); z:EnableMouse(true)   -- rechts daneben: untereinander liefe es bei mehreren Fenstern ins naechste
        if z.SetMouseClickEnabled then z:SetMouseClickEnabled(false) end   -- nur zum Draufzeigen
        z.hinten = z:CreateTexture(nil, "BACKGROUND"); z.hinten:SetTexture("Interface\\Buttons\\WHITE8X8"); z.hinten:SetVertexColor(0.03, 0.03, 0.04, 0.88); z.hinten:SetAllPoints()
        z.b = z:CreateTexture(nil, "ARTWORK"); z.b:SetSize(42, 42); z.b:SetPoint("LEFT", 6, 0)
        z.w = z:CreateFontString(nil, "OVERLAY"); z.w:SetFont(STANDARD_TEXT_FONT, 20, "OUTLINE"); z.w:SetPoint("TOPLEFT", 56, -4)
        z.t = z:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); z.t:SetPoint("TOPLEFT", z.w, "BOTTOMLEFT", 0, -1); z.t:SetWidth(220); z.t:SetShadowOffset(1, -1); z.t:SetJustifyH("LEFT"); z.t:SetJustifyV("TOP"); z.t:SetWordWrap(true)
        z:SetScript("OnEnter", sicher(function() if not z.link then return end GameTooltip:SetOwner(z, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink(z.link); GameTooltip:Show() end)); z:SetScript("OnLeave", function() GameTooltip:Hide() end)   -- Einzelheiten nur beim Draufzeigen
        z.l = CreateFrame("Frame", nil, z); z.l:SetAllPoints(f); z.l:EnableMouse(false)   -- Licht um das Fenster und um den Knopf
        z.flaeche = z:CreateTexture(nil, "BACKGROUND"); z.flaeche:SetAllPoints(f); z.flaeche:SetTexture("Interface\\Buttons\\WHITE8X8"); z.flaeche:SetAlpha(0.22)
        z.k = {}
        for n = 1, 4 do
            local t = z.l:CreateTexture(nil, "OVERLAY"); t:SetTexture("Interface\\Buttons\\WHITE8X8"); z.k[n] = t
            if n == 1 then t:SetPoint("TOPLEFT", f, "TOPLEFT", -6, 6); t:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 6, 0)
            elseif n == 2 then t:SetPoint("TOPLEFT", f, "TOPLEFT", -6, 0); t:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", 0, 0)
            elseif n == 3 then t:SetPoint("TOPLEFT", f, "BOTTOMLEFT", -6, 0); t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 6, -6)
            else t:SetPoint("TOPLEFT", f, "TOPRIGHT", 0, 0); t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 6, 0) end
        end
        z.ring = z.l:CreateTexture(nil, "OVERLAY"); z.ring:SetTexture("Interface\\Buttons\\UI-ActionButton-Border"); z.ring:SetBlendMode("ADD"); z.ring:SetSize(66, 66)
        z.ring2 = z.l:CreateTexture(nil, "OVERLAY"); z.ring2:SetTexture("Interface\\Buttons\\UI-ActionButton-Border"); z.ring2:SetBlendMode("ADD"); z.ring2:SetSize(66, 66)
        local g = z.l:CreateAnimationGroup()
        if g then
            g:SetLooping("BOUNCE")
            local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.45); a:SetDuration(0.5); a:SetSmoothing("IN_OUT"); g:Play()
        end
        wurf[f] = z
    end
    local link = not aus() and f.rollID and text(hol(GetLootRollItemLink, f.rollID))
    local was, satz = f.probe, f.probeText
    if not was and link then was, satz = B.ampel(link, f.canNeed) end
    z.was = was
    if not was then z:Hide(); z.wartet = link and true or nil return end
    z.wartet = nil
    local a = AMPEL[was]
    z.link = link or nil; z.b:SetTexture(bild(was))
    z.w:SetText(a[1]); z.w:SetTextColor(a[2], a[3], a[4]); z.flaeche:SetVertexColor(a[2], a[3], a[4])
    for _, k in ipairs(z.k) do k:SetVertexColor(a[2], a[3], a[4]) end
    local c = f.LootButtonContainer
    local knopf = a[5] and c and c[a[5]]
    if was == "gier" and c and f.canTransmog == true and c.TransmogButton then knopf = c.TransmogButton end
    z.knopf = knopf
    for _, r in ipairs({ z.ring, z.ring2 }) do
        r:ClearAllPoints()
        if knopf then r:SetPoint("CENTER", knopf, "CENTER", 0, 0); r:SetVertexColor(a[2], a[3], a[4]); r:Show() else r:Hide() end
    end
    z.t:SetText(satz or ""); z:SetHeight(math.max(54, 12 + (tonumber(z.w:GetStringHeight()) or 20) + (tonumber(z.t:GetStringHeight()) or 12))); z:Show()
    if link then B.ampelLegende(f) end
end
local ERKLAERT = { { "bedarf", "Bedarf: Du kannst es tragen und es macht dich stärker." }, { "gier", "Gier: Dir hilft es nicht, mitnehmen ist in Ordnung." }, { "passen", "Passen: Jemand aus der Gruppe kann es gebrauchen." } }
function B.ampelLegende(f, zeigen)   -- drei Zeilen, nur beim ersten Wuerfeln
    if B.db().ampelErklaert and not zeigen then return end
    B.db().ampelErklaert = true
    if not legende then
        legende = CreateFrame("Button", nil, UIParent); legende:SetFrameStrata("DIALOG"); legende.breit = 0
        local h = legende:CreateTexture(nil, "BACKGROUND"); h:SetTexture("Interface\\Buttons\\WHITE8X8"); h:SetVertexColor(0.03, 0.03, 0.04, 0.92); h:SetAllPoints()
        local function zeile(y, x, wort, c) local z = legende:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); z:SetPoint("TOPLEFT", x, y); z:SetText(wort); if c then z:SetTextColor(c[1], c[2], c[3]) end legende.breit = math.max(legende.breit, x + (tonumber(z:GetStringWidth()) or 300)) end
        zeile(-8, 12, "So liest du die Ampel beim Würfeln", { 1, 0.82, 0 })
        for i, e in ipairs(ERKLAERT) do
            local b = legende:CreateTexture(nil, "ARTWORK"); b:SetSize(22, 22); b:SetPoint("TOPLEFT", 12, -2 - i * 26); b:SetTexture(bild(e[1])); zeile(-7 - i * 26, 42, e[2])
        end
        zeile(-112, 12, "Gewürfelt wird nie von selbst. Klick schließt diesen Hinweis.", { 0.7, 0.7, 0.7 })
        legende:SetSize(legende.breit + 14, 134); legende:SetScript("OnClick", function() legende:Hide() end); B.legende = legende
    end
    legende:ClearAllPoints(); legende:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 90); legende:Show()
    C_Timer.After(30, function() legende:Hide() end)
end
B.wuerfel = wuerfel
local proben
function B.ampelProbe()   -- zeigt die drei Farben zum Ansehen, ohne dass gewuerfelt wird
    if not proben then
        proben = {}
        for i, e in ipairs({ { "bedarf", "Beispiel: Macht dich stärker, etwa +6 %." }, { "gier", "Beispiel: Für dich keine Verbesserung." }, { "passen", "Beispiel: Lass es den anderen: Mia (Priesterin) kann es gebrauchen." } }) do
            local f = CreateFrame("Frame", nil, UIParent); f:SetSize(277, 67); f:SetPoint("CENTER", UIParent, "CENTER", 0, 210 - i * 105); f:SetFrameStrata("DIALOG"); f:EnableMouse(false)
            local h = f:CreateTexture(nil, "BACKGROUND"); h:SetAllPoints(); h:SetTexture("Interface\\LootFrame\\LootToast"); h:SetTexCoord(0.28222656, 0.55273438, 0.30859375, 0.5703125)
            f.LootButtonContainer = {}
            for n, b in ipairs({ { "NeedButton", "Dice" }, { "GreedButton", "Coin" }, { "PassButton", "Pass" } }) do
                local t = f:CreateTexture(nil, "ARTWORK"); t:SetSize(30, 30); t:SetPoint("LEFT", 160 + n * 32 - 32, 0); t:SetTexture("Interface\\Buttons\\UI-GroupLoot-" .. b[2] .. "-Up"); f.LootButtonContainer[b[1]] = t
            end
            f.probe, f.probeText = e[1], e[2]; proben[i] = f
        end
    end
    for _, f in ipairs(proben) do f:Show(); wuerfel(f) end
    B.ampelLegende(proben[1], true)
    C_Timer.After(12, function() for _, f in ipairs(proben) do f:Hide() end end)
end
local function beuteListe()   -- normales Beutefenster: nur der Farbpunkt am Symbol
    local s = LootFrame and hol(LootFrame.IsShown, LootFrame) and LootFrame.ScrollBox
    if not (s and s.ForEachFrame) then return end
    s:ForEachFrame(sicher(function(f)
        if type(f.GetSlotIndex) ~= "function" then return end
        local k = f.Item or f
        local link = not aus() and text(hol(GetLootSlotLink, f:GetSlotIndex()))
        local farb = link and B.AMPELFARBE[B.ampel(link) or ""] or nil   -- dieselben drei Farben wie beim Wuerfeln
        if farb or marken[k] then male(marke(k, "TOPLEFT", -3, 3), farb) end
    end))
end
local function belohnungen()   -- Farbpunkt je Belohnung, Pfeil nur an der besten Wahl
    local log = QuestInfoFrame and QuestInfoFrame.questLog
    local l, best, bw = {}, nil, 0
    for _, rf in ipairs({ QuestInfoRewardsFrame or false, MapQuestInfoRewardsFrame or false }) do
        for _, k in ipairs(rf and rf.RewardButtons or {}) do
            local link = not aus() and hol(k.IsVisible, k) and k.objectType == "item" and k.type and text(hol(log and GetQuestLogItemLink or GetQuestItemLink, k.type, hol(k.GetID, k)))
            local r = link and B.urteil(link)
            local _, f = B.zeile(r)
            l[#l + 1] = { k, f, r }
            if r and r.art == "besser" and k.type == "choice" and (r.proz or 999) > bw then best, bw = k, r.proz or 999 end
        end
    end
    for _, e in ipairs(l) do
        local k, f = e[1], e[2]
        if f or marken[k] then
            local t = marke(k, "TOPLEFT", -3, 3)
            male(t, f, k == best or (e[3] and e[3].art == "besser" and k.type ~= "choice"))
        end
    end
end

-- Auffrischen, immer gebuendelt ---------------------------------------------------------------------------------------
local wartet
local function alles()
    wartet = nil
    if B.imKampf() then B.nachKampf = true return end   -- im Kampf wird nichts umgebaut
    for _, f in ipairs(taschenRahmen()) do pcall(tasche, f) end
    if PaperDollFrame and hol(PaperDollFrame.IsVisible, PaperDollFrame) then sicher(leisteZeichnen)(); sicher(plaetze)() end
    sicher(talente)(); sicher(stallZeile)(); sicher(beuteListe)()
    if QuestInfoRewardsFrame and hol(QuestInfoRewardsFrame.IsVisible, QuestInfoRewardsFrame) then sicher(belohnungen)() end
end
local function gleich() if not wartet then wartet = true; C_Timer.After(0.2, alles) end end
B.neuZeichnen = function() gleich(); if B.baganator then hol(B.baganator.RequestItemButtonsRefresh) end end
local function wuerfelNeu() for f in pairs(wurf) do if hol(f.IsShown, f) then sicher(wuerfel)(f) end end end

local e = CreateFrame("Frame")
local gebaut
local function anbauen()
    if gebaut then return end
    gebaut = true
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, sicher(hinweis)) end
    for _, f in ipairs(taschenRahmen()) do if f.UpdateItems then hooksecurefunc(f, "UpdateItems", sicher(tasche)) end end
    pcall(baganator)
    if PaperDollFrame then PaperDollFrame:HookScript("OnShow", function() gleich() end) end
    if PaperDollFrame_ShowSidebar then hooksecurefunc("PaperDollFrame_ShowSidebar", gleich) end
    for i = 1, 4 do local f = _G["GroupLootFrame" .. i]; if f then f:HookScript("OnShow", sicher(wuerfel)) end end
    if LootFrame then LootFrame:HookScript("OnShow", function() C_Timer.After(0.05, sicher(beuteListe)) end) end
    if QuestInfo_Display then hooksecurefunc("QuestInfo_Display", function() C_Timer.After(0.05, sicher(belohnungen)) end) end
    if EventRegistry and EventRegistry.RegisterCallback then
        EventRegistry:RegisterCallback("TalentFrameBase.ButtonsUpdated", gleich, B)
        EventRegistry:RegisterCallback("PlayerSpellsFrame.OpenFrame", gleich, B)
        EventRegistry:RegisterCallback("TalentDisplay.TooltipCreated", sicher(talentHinweis), B)
        EventRegistry:RegisterCallback("PlayerSpellsFrame.TabSet", gleich, B)
        EventRegistry:RegisterCallback("StableFrameMixin.OnSelectedPetChanged", gleich, B)
    end
end
for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "ADDON_LOADED", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "TRAIT_CONFIG_UPDATED",
    "TRAIT_NODE_CHANGED", "ACTIVE_TALENT_GROUP_CHANGED", "GET_ITEM_INFO_RECEIVED", "PET_STABLE_SHOW", "PET_STABLE_UPDATE", "SKILL_LINES_CHANGED" }) do pcall(e.RegisterEvent, e, n) end
local nachladen
e:SetScript("OnEvent", sicher(function(_, ev, a)
    if ev == "ADDON_LOADED" then
        if a == ADDON then B.db(); B.cdb() end
        return
    elseif ev == "PLAYER_ENTERING_WORLD" then
        anbauen(); B.vergiss()
        C_Timer.After(4, sicher(B.pruefeNeues))
    elseif ev == "BAG_UPDATE_DELAYED" then
        B.vergiss(true)
        if e.bereit then sicher(B.pruefeNeues)() end
    elseif ev == "GET_ITEM_INFO_RECEIVED" then
        if not B.geladen(a) or nachladen then return end   -- nur, worauf wir warten, und gebuendelt
        nachladen = true
        C_Timer.After(0.5, sicher(function() nachladen = nil; if e.bereit then B.pruefeNeues() end; wuerfelNeu(); B.neuZeichnen() end))
        return
    elseif ev == "PLAYER_REGEN_DISABLED" then B.schliesseAuswahl() return   -- im Kampf nichts im Weg
    elseif ev == "PLAYER_REGEN_ENABLED" then
        if e.bereit then sicher(B.pruefeNeues)() end
        if not B.nachKampf then return end
        B.nachKampf = nil
    elseif ev == "PLAYER_LEVEL_UP" then B.vergissWerte(); B.vergiss(); B.cdb().gemeldet = nil
    elseif ev == "PLAYER_EQUIPMENT_CHANGED" or ev == "ACTIVE_TALENT_GROUP_CHANGED" or ev == "SKILL_LINES_CHANGED" then B.vergiss()
    elseif ev == "TRAIT_CONFIG_UPDATED" and not select(2, B.wahl()) then B.vergiss() end
    if ev == "PLAYER_ENTERING_WORLD" then C_Timer.After(4.5, function() e.bereit = true end) end
    if ev == "PLAYER_EQUIPMENT_CHANGED" or ev == "PLAYER_LEVEL_UP" then B.neuZeichnen() else gleich() end
end))

-- /berater ------------------------------------------------------------------------------------------------------------
SLASH_BERATER1 = "/berater"
SlashCmdList.BERATER = function(m)
    m = (m or ""):lower():match("^%s*(.-)%s*$")
    local d = B.db()
    local function sag(t) print("|cffffd100Berater:|r " .. t) end
    if m == "chat" then d.ohneChat = not d.ohneChat or nil; sag(d.ohneChat and "Keine Meldung mehr im Chat." or "Meldung im Chat ist an.")
    elseif m == "stimme" then d.stimme = not d.stimme or nil; sag(d.stimme and "Ansage ist an." or "Ansage ist aus.")
    elseif m == "pfeil" or m == "punkt" or m == "text" then d.zeichen = m == "pfeil" and 1 or m == "punkt" and 2 or 3; sag("Anzeige: " .. (m == "text" and "nur Text" or "kleiner " .. (m == "pfeil" and "Pfeil" or "Punkt")) .. ".")
    elseif m == "knurren" then d.ohneKnurren = not d.ohneKnurren or nil; sag(d.ohneKnurren and "Keine Erinnerung mehr ans Knurren." or "Ich erinnere dich im Dungeon ans Knurren.")
    elseif m == "schule" then B.schuleUm()
    elseif m == "ampel" then B.ampelProbe(); sag("So leuchtet es beim Würfeln: grün Bedarf, gelb Gier, rot Passen. Geht nach 12 Sekunden weg.")
    elseif m == "an" or m == "aus" then d.aus = m == "aus" or nil; sag(m == "aus" and "Pause. Mit /berater an geht es weiter." or "Ist wieder an.")
    elseif m == "neu" then B.cdb().wahl = {}; B.cdb().unterwegs = nil; sag("Spielweise vergessen, bitte im Charakterfenster neu wählen.")
    else
        local nr, fest = B.wahl()
        sag((fest and "Du spielst: " .. B.kurz(nr, (B.unterwegs())) or "Du hast noch nichts ausgewählt") .. ". Ändern: Charakterfenster öffnen, unten auf den Knopf klicken.")
        sag("/berater ampel zeigt die Farben beim Würfeln")
        sag("/berater pfeil, punkt oder text (Anzeige), chat (Meldung an/aus), stimme (Ansage an/aus), aus und an")
        if B.klasse() == "HUNTER" then sag("/berater knurren (Erinnerung im Dungeon an/aus), /berater schule (Hilfe beim Ausbilden des Tiers an/aus)") end
        if OneForAllDB and OneForAllDB.qol and OneForAllDB.qol.gearValue ~= false and OneForAllDB.gearValue ~= false then sag("OneForAll zeigt auch Pfeile an Gegenständen. Abschalten: in OneForAll „Gear Value“ aus.") end
        if B.fehler then sag("Letzter Fehler: " .. tostring(B.fehler)) end
    end
    B.vergiss(); B.neuZeichnen()
end
