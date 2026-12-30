if not MichikusaKern.an("QuestFenster") then return end -- Tasche voll: schlaegt vor, welches wertlose Teil gegen die Beute getauscht werden kann. Ein Klick auf "Tauschen" wirft das Teil weg und hebt die
-- Beute auf. Es geschieht nie etwas ohne Klick; bei allem, was nicht grau ist, sind es zwei. Aus und an mit /tausch.
local QF = QuestFenster
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local e = { pcall(fn, ...) }
    if not e[1] then return end
    if issecretvalue then for i = 2, 13 do if issecretvalue(e[i]) then return end end end
    return (unpack or table.unpack)(e, 2, 14)
end
-- nie vorschlagen: Werkzeuge und Ruhestein. Dazu ganze Arten: Taschen, Munition, Rezepte, Koecher, Quest, Schluessel
local NIE = { [6948] = true, [2901] = true, [7005] = true, [5956] = true, [6219] = true, [9149] = true, [10498] = true, [5060] = true, [6256] = true, [6365] = true, [6366] = true, [6367] = true, [12225] = true,
    [6218] = true, [6339] = true, [11130] = true, [11145] = true, [16207] = true, [6217] = true, [6338] = true, [11128] = true, [11144] = true, [16206] = true }
local ART = { [1] = true, [6] = true, [9] = true, [11] = true, [12] = true, [13] = true }
local f, warte, geplant
local function db() QuestFensterCharDB = QuestFensterCharDB or {}; local d = QuestFensterCharDB; d.behalten = d.behalten or {}; return d end
local function nummer(link) return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil end
local function wert(id, anzahl)   -- Haendlerpreis, mit Auctionator der hoehere Preis aus dem Auktionshaus
    local preis = select(11, ruf(C_Item.GetItemInfo, id)) or 0
    local A = Auctionator and Auctionator.API and Auctionator.API.v1
    local ah = A and ruf(A.GetAuctionPriceByItemID, "QuestFenster", id)
    return math.max(preis, type(ah) == "number" and ah or 0) * (anzahl or 1), preis
end
local function geld(k)
    local g, s, c = math.floor(k / 10000), math.floor(k / 100) % 100, k % 100
    return (g > 0 and g .. " Gold " or "") .. (s > 0 and s .. " Silber " or "") .. ((c > 0 or k == 0) and c .. " Kupfer" or "")
end
local function frei()
    local n = 0
    for b = 0, 4 do local z, art = ruf(C_Container.GetContainerNumFreeSlots, b); if z and (art or 0) == 0 then n = n + z end end
    return n
end
local function plunder()   -- was weg kann: Graues zuerst, dann Weisses, darin Handwerksware und Verbrauchsgut zuletzt; jeweils das Billigste vorn
    local l, nie = {}, db().behalten
    for b = 0, 4 do
        local _, art = ruf(C_Container.GetContainerNumFreeSlots, b)
        if (art or 0) == 0 then
            for p = 1, ruf(C_Container.GetContainerNumSlots, b) or 0 do
                local i = ruf(C_Container.GetContainerItemInfo, b, p)
                if type(i) == "table" and i.itemID and not (MichikusaKern and MichikusaKern.quest and MichikusaKern.quest.nochGebraucht(i.itemID)) and (i.quality or 9) <= 1 and not i.isLocked and not NIE[i.itemID] and not nie[i.itemID] then
                    local q = ruf(C_Container.GetContainerItemQuestInfo, b, p)
                    local klasse = select(6, ruf(C_Item.GetItemInfoInstant, i.itemID))
                    local w, preis = wert(i.itemID, i.stackCount)
                    if preis > 0 and klasse and not ART[klasse] and not (type(q) == "table" and (q.isQuestItem or q.questID)) then
                        l[#l + 1] = { b = b, p = p, id = i.itemID, link = i.hyperlink, bild = i.iconFileID, n = i.stackCount or 1, guete = i.quality, wert = w,
                            rang = i.quality == 0 and 0 or (klasse == 0 or klasse == 7 or klasse == 5) and 2 or 1 }
                    end
                end
            end
        end
    end
    table.sort(l, function(x, y) if x.rang ~= y.rang then return x.rang < y.rang end if x.wert ~= y.wert then return x.wert < y.wert end return x.b * 100 + x.p < y.b * 100 + y.p end)
    return l
end
local function beute()   -- was noch im Beutefenster liegt; Questgegenstand zuerst, dann das Wertvollste
    local best
    for s = 1, ruf(GetNumLootItems) or 0 do
        local link = ruf(LootSlotHasItem, s) and ruf(GetLootSlotLink, s)
        local id = nummer(link)
        if id then
            local bild, name, n, _, guete, _, quest = ruf(GetLootSlotInfo, s)
            local klasse = select(6, ruf(C_Item.GetItemInfoInstant, id))
            local e = { platz = s, id = id, link = link, bild = bild, name = name, n = n or 1, guete = guete or 1, quest = quest == true or klasse == 12, wert = (wert(id, n)) }
            if not best or (e.quest and not best.quest) or (e.quest == best.quest and e.wert > best.wert) then best = e end
        end
    end
    return best
end
local function schrift(t, g) t:SetFont(STANDARD_TEXT_FONT, g or 12, "") end
local function karte(k, x)
    k.x = x; k.bild:SetTexture(x and x.bild)
    local c = x and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[x.guete]
    k.name:SetText(x and (c and c.hex or "|cffffffff") .. (x.name or (x.link or ""):match("%[(.-)%]") or "?") .. "|r" .. (x.n > 1 and " x" .. x.n or "") or "")
    k.wert:SetText(x and (x.quest and "|cffffd100Für deine Quest|r" or "|cff9d9d9d" .. geld(x.wert) .. "|r") or "")
end
local function male()
    local w, b = f.liste[f.i], f.beute
    f.sicher = nil
    karte(f.weg, w)
    if b then karte(f.neu, b) else f.neu.x = nil; f.neu.bild:SetTexture("Interface\\Icons\\INV_Misc_Bag_08"); f.neu.name:SetText("|cffffffffPlatz für 1 Teil|r"); f.neu.wert:SetText("|cff9d9d9dDanach noch einmal aufheben|r") end
    f.ok.text:SetText(b and "|cffffffffTauschen|r" or "|cffffffffWegwerfen|r")
    f.zurueck:SetShown(#f.liste > 1); f.vor:SetShown(#f.liste > 1)
end
local function knopf(eltern, breit, hoch, text)
    local k = CreateFrame("Button", nil, eltern, "BackdropTemplate"); k:SetSize(breit, hoch)
    k:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    k:SetBackdropColor(0.25, 0.18, 0.05, 0.95); k:SetBackdropBorderColor(0.9, 0.7, 0.2, 1)
    k.text = k:CreateFontString(nil, "OVERLAY"); k.text:SetPoint("CENTER"); schrift(k.text, 12); k.text:SetText(text)
    k:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    return k
end
local function tauschen()
    local w, b = f.liste[f.i], f.beute
    if not w then return end
    if w.guete ~= 0 and not f.sicher then f.sicher = true; f.ok.text:SetText("|cffff8040Wirklich? Noch ein Klick|r") return end
    local i = ruf(C_Container.GetContainerItemInfo, w.b, w.p)
    if not (type(i) == "table" and i.itemID == w.id and (i.stackCount or 1) == w.n) then QF.TauschPruefen() return end   -- die Tasche hat sich geaendert
    ClearCursor(); pcall(C_Container.PickupContainerItem, w.b, w.p)
    local art, id = ruf(GetCursorInfo)
    if art ~= "item" or id ~= w.id then ClearCursor() return end
    warte = b and { platz = b.platz, id = b.id, bis = GetTime() + 5 } or nil
    DeleteCursorItem()
    f:Hide()
end
local function baue()
    f = CreateFrame("Frame", "QuestFensterTausch", UIParent, "BackdropTemplate"); f:Hide()
    f:SetSize(350, 132); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true); f:EnableMouse(true)
    f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    f:SetBackdropColor(0.05, 0.045, 0.055, 0.97); f:SetBackdropBorderColor(0.9, 0.7, 0.2, 0.9)
    f.kopf = f:CreateFontString(nil, "OVERLAY"); f.kopf:SetPoint("TOP", 0, -10); schrift(f.kopf, 14); f.kopf:SetText("|cffffd100Tasche voll|r")
    f.zu = CreateFrame("Button", nil, f, "UIPanelCloseButton"); f.zu:SetPoint("TOPRIGHT", 0, 0); f.zu:SetScript("OnClick", function() f:Hide() end)
    for n, d in ipairs({ { "weg", "Weg damit:", 14 }, { "neu", "Dafür bekommst du:", 184 } }) do
        local k = CreateFrame("Button", nil, f); k:SetSize(152, 54); k:SetPoint("TOPLEFT", d[3], -30); f[d[1]] = k
        k.kopf = k:CreateFontString(nil, "OVERLAY"); k.kopf:SetPoint("TOPLEFT"); schrift(k.kopf, 11); k.kopf:SetText("|cffd8d2c4" .. d[2] .. "|r")
        k.bild = k:CreateTexture(nil, "ARTWORK"); k.bild:SetSize(32, 32); k.bild:SetPoint("TOPLEFT", 0, -16)
        k.name = k:CreateFontString(nil, "OVERLAY"); k.name:SetPoint("TOPLEFT", 38, -17); k.name:SetWidth(114); k.name:SetJustifyH("LEFT"); k.name:SetWordWrap(false); schrift(k.name, 12)
        k.wert = k:CreateFontString(nil, "OVERLAY"); k.wert:SetPoint("TOPLEFT", 38, -33); k.wert:SetWidth(114); k.wert:SetJustifyH("LEFT"); k.wert:SetWordWrap(false); schrift(k.wert, 10)
        k:SetScript("OnEnter", function() if k.x and k.x.link then GameTooltip:SetOwner(k, "ANCHOR_TOP"); GameTooltip:SetHyperlink(k.x.link); GameTooltip:Show() end end)
        k:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    local function blaettern(d) f.i = (f.i - 1 + d) % #f.liste + 1; male() end
    f.zurueck = knopf(f, 24, 24, "|cffffd100<|r"); f.zurueck:SetPoint("BOTTOMLEFT", 12, 12); f.zurueck:SetScript("OnClick", function() blaettern(-1) end)
    f.vor = knopf(f, 24, 24, "|cffffd100>|r"); f.vor:SetPoint("LEFT", f.zurueck, "RIGHT", 2, 0); f.vor:SetScript("OnClick", function() blaettern(1) end)
    f.nie = knopf(f, 92, 24, "|cffd8d2c4Nie anbieten|r"); f.nie:SetPoint("LEFT", f.vor, "RIGHT", 6, 0); schrift(f.nie.text, 11)
    f.nie:SetScript("OnClick", function() local w = f.liste[f.i]; if w then db().behalten[w.id] = true; QF.TauschPruefen() end end)
    f.ok = knopf(f, 172, 26, ""); f.ok:SetPoint("BOTTOMRIGHT", -12, 11); f.ok:SetBackdropColor(0.1, 0.35, 0.1, 0.95); f.ok:SetScript("OnClick", tauschen)
    if UISpecialFrames then table.insert(UISpecialFrames, "QuestFensterTausch") end
end
function QF.TauschPruefen(vonBeute)
    geplant = nil
    local zu = function() if f then f:Hide() end end
    local o = OneForAllDB and OneForAllDB.qol   -- hat jemand den Helfer von OneForAll an, kommt nicht noch ein zweites Fenster
    if db().ohneTausch or frei() > 0 or (type(o) == "table" and o.bagsFull == true) then return zu() end
    for _, n in ipairs({ "MerchantFrame", "MailFrame", "BankFrame", "AuctionHouseFrame", "AuctionFrame", "TradeFrame", "QuestFrame" }) do local r = _G[n]; if r and r.IsShown and r:IsShown() == true then return zu() end end
    local b, l = beute(), plunder()
    if b and not b.quest then   -- nur anbieten, was sich lohnt
        local gut = {}
        for _, w in ipairs(l) do if w.wert < b.wert then gut[#gut + 1] = w end end
        l = gut
    end
    if #l == 0 or (not b and vonBeute) then return zu() end
    if not f then baue() end
    f.liste, f.beute, f.i = l, b, 1
    f:ClearAllPoints()
    if LootFrame and LootFrame.IsShown and LootFrame:IsShown() == true then f:SetPoint("TOPLEFT", LootFrame, "TOPRIGHT", 8, 0) else f:SetPoint("CENTER", UIParent, "CENTER", 0, 120) end
    male(); f:Show()
end
local e = CreateFrame("Frame")
for _, n in ipairs({ "UI_ERROR_MESSAGE", "LOOT_CLOSED", "BAG_UPDATE_DELAYED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, was, _, text)
    if was == "UI_ERROR_MESSAGE" then
        if issecretvalue and issecretvalue(text) then return end
        if text and (text == ERR_INV_FULL or text == ERR_LOOT_NO_SPACE) and not geplant then geplant = true; C_Timer.After(0.2, function() QF.TauschPruefen() end) end
    elseif was == "LOOT_CLOSED" then if f and f.beute then f:Hide() end
    elseif warte then   -- Platz ist da: genau das versprochene Teil aufheben
        local w = warte; warte = nil
        if GetTime() <= w.bis and ruf(LootSlotHasItem, w.platz) and nummer(ruf(GetLootSlotLink, w.platz)) == w.id then pcall(LootSlot, w.platz); C_Timer.After(0.6, function() QF.TauschPruefen(true) end) end   -- liegt noch mehr da, kommt der naechste Vorschlag
    end
end)
SLASH_QFTAUSCH1 = "/tausch"
SlashCmdList.QFTAUSCH = function(m)
    local d = db()
    if (m or ""):lower():find("neu", 1, true) then d.behalten = {}; print("|cffffd100Tauschen:|r Alle Teile werden wieder angeboten.") return end
    d.ohneTausch = not d.ohneTausch or nil
    print("|cffffd100Tauschen:|r " .. (d.ohneTausch and "Aus. Einschalten: /tausch" or "An. Ist die Tasche voll, schlage ich etwas zum Wegwerfen vor."))
end
