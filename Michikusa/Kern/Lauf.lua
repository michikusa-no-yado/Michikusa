-- Michikusa: Lauf-Fenster im Dungeon. Das Fenster selbst stammt aus dem Handbuch (UI/RunTracker.lua, OneForAll von Smoergi, GPL-3.0).
-- Hier: Was "besser fuer dich" heisst, sagt EINZIG der Berater, genau wie bei der Wuerfel-Ampel. Dazu der Platz auf dem Bildschirm.
local K = MichikusaKern
local gen, gehakt = 0, false
local function berater()
    local B = K.an("Berater") and K.teil("Berater").ns or nil
    if not (B and B.ampel) then return end
    if not gehakt then
        gehakt = true
        for _, n in ipairs({ "vergiss", "vergissWerte" }) do local alt = B[n]; if alt then B[n] = function(...) gen = gen + 1; return alt(...) end end end   -- neue Ausruestung, Stufe oder Spielweise: neu fragen
    end
    return B
end
function K.beraterStand() berater(); return gen end
-- true = gruen (Bedarf), false = nein, nil = das Spiel kennt den Gegenstand noch nicht. Zweiter Wert: Plus in Prozent
function K.besser(id)
    local B = berater(); if not B then return nil end
    local _, link = (C_Item and C_Item.GetItemInfo or GetItemInfo)(id)
    if type(link) ~= "string" or (issecretvalue and issecretvalue(link)) then return nil end
    local farbe = K.sicher(B.ampel, link); if not farbe then return nil end
    local r = K.sicher(B.urteil, link)
    return farbe == "bedarf", farbe == "bedarf" and r and r.proz or nil
end
-- Ersatz fuer die Rechnung des Handbuchs, gleiche Antwortform wie dort: "up", Prozent
function K.wechselWert(id, sonst)
    if not berater() then if sonst then return sonst(id) end return end
    local ja, proz = K.besser(id); if ja then return "up", proz or 0 end
    return ja == false and "down" or nil
end
function K.pfeil(bild, id)   -- gruener Pfeil auf einem Gegenstand im Beutefenster
    local e = bild and bild:GetParent(); if not e then return end
    if not e.michiPfeil then e.michiPfeil = e:CreateTexture(nil, "OVERLAY", nil, 6); e.michiPfeil:SetAtlas("bags-greenarrow"); e.michiPfeil:SetSize(13, 14); e.michiPfeil:SetPoint("BOTTOMRIGHT", bild, "BOTTOMRIGHT", 1, 0) end
    e.michiPfeil:SetShown(K.besser(id) == true)
end
-- Freier Platz: unter der Minikarte, links neben den rechten Leisten. Gemessen am Bildschirm des Spielers, einmal; danach gilt, wohin er es zieht.
function K.laufPlatz(f)
    local u = UIParent:GetEffectiveScale(); local rechts, oben = UIParent:GetWidth() - 12, UIParent:GetHeight() - 260
    if Minimap and Minimap:GetBottom() then oben = math.min(oben, Minimap:GetBottom() * Minimap:GetEffectiveScale() / u - 44) end
    for _, n in ipairs({ "BT4Bar3", "BT4Bar4", "MultiBarRight", "MultiBarLeft", "LeistenStandardFigur" }) do
        local b = _G[n]; local l, r, o = b and b.IsVisible and b:IsVisible() and b:GetLeft(), b and b.GetRight and b:GetRight(), b and b.GetTop and b:GetTop()
        if l and r and o then local s = b:GetEffectiveScale() / u; if l * s > UIParent:GetWidth() * 0.6 and o * s > oben - 240 and b:GetHeight() > b:GetWidth() then rechts = math.min(rechts, l * s - 10) end end
    end
    f:ClearAllPoints(); f:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", math.max(300, rechts), math.max(330, oben))
end
-- Einmal einschalten (seit 28.12.2026). Wer es danach ausschaltet, behaelt das.
local e = CreateFrame("Frame"); e:RegisterEvent("PLAYER_LOGIN")
e:SetScript("OnEvent", function()
    if not K.an("OneForAll") then return end
    MichikusaDB = MichikusaDB or {}; local Q = K.teil("OneForAll").ns.QoL
    if MichikusaDB.laufFenster == nil and Q and Q.Set then MichikusaDB.laufFenster = true
        local q = K.OEFFENTLICH and type(OneForAllDB) == "table" and OneForAllDB.qol; if not (type(q) == "table" and q.runTracker == false) then Q.Set("runTracker", true) end   -- wer es frueher selbst ausgeschaltet hat, behaelt das
    end
end)
-- Unter dem Lauf-Fenster (Wunsch vom 29.12.2026): Karte, Journal, Quests mit dem Stand der Gruppe, Einklappen auf eine Zeile. Das Fenster selbst bleibt unveraendert.
-- Es enthaelt gesicherte Knoepfe (Boss anvisieren): im Kampf wird es weder ein- noch ausgeblendet, das holt PLAYER_REGEN_ENABLED nach.
local reihe, zeile, gerufen, offenBlieb
function K.goldknopf(eltern, text, br, h, klick)   -- dunkel mit Goldrand wie "Ziel teilen" im Quest-Fenster
    local b = CreateFrame("Button", nil, eltern, "BackdropTemplate"); b:SetSize(br, h); b:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); b:SetBackdropColor(0.25, 0.18, 0.05, 0.9); b:SetBackdropBorderColor(0.9, 0.7, 0.2, 0.9)
    b.t = K.schrift(b, "GameFontNormalSmall", { 1, 0.82, 0.2 }); b.t:SetPoint("CENTER", 0, 0); b.t:SetText(text); b:SetScript("OnClick", klick); return b
end
local function ns() return K.an("OneForAll") and K.teil("OneForAll").ns or nil end
local function rt() local F = ns(); return F and F.RunTracker end
local function rahmen() return _G.OneForAllRunTracker end
local function lauf() local R = rt(); if not (R and R.active and R.Current) then return end return K.sicher(R.Current), R.active, R end
function K.laufArt() return MichikusaDB and MichikusaDB.laufArt or "auto" end
local function klein() return MichikusaDB and MichikusaDB.laufKlein == true end
local function buch(d, seite) local F = ns(); if not F then return end K.sicher(F.OpenPanel, F, "dungeons"); if F.UI.OpenDungeon then K.sicher(F.UI.OpenDungeon, d, nil, seite); return true end end   -- die Seite entsteht erst beim ersten Oeffnen
local function stand(c, d, R)   -- "3/7   12:31"
    local n, m = 0, 0; local F = ns(); for _, b in ipairs(d.bosses or {}) do if not b.rare and (not F.BossForMe or F.BossForMe(b)) then m = m + 1; if R.Killed(c, b) then n = n + 1 end end end return n .. "/" .. m, R.Clock(R.Duration(c))
end
-- Zwei Lauf-Fenster (Foto vom 30.12.2026): Das Addon Forever Dungeon Journal zeigt im Dungeon ein eigenes. Nichts Fremdes wird still abgeschaltet: solange nicht gewaehlt ist, bleibt unseres weg und es wird einmal gefragt.
local gefragt
function K.laufFremd() local J = _G.ForeverDungeonJournal_NS; return type(J) == "table" and type(J.IsRunTrackerOn) == "function" and J or nil end
local function doppelt() local J = K.laufFremd(); return J ~= nil and K.sicher(J.IsRunTrackerOn) == true end
function K.laufWahl() return MichikusaDB and MichikusaDB.laufWahl or nil end
function K.laufWaehle(w)   -- "wir" schaltet den Tracker des anderen Addons ueber dessen eigenen Schalter aus, "fremd" haelt unseres zurueck. Nur aus einem Klick
    if InCombatLockdown() then K.sag("Das geht erst nach dem Kampf.") return end
    local J, alt = K.laufFremd(), K.laufWahl(); MichikusaDB.laufWahl = w
    if J and J.SetTrackerOption then if w == "wir" then K.sicher(J.SetTrackerOption, "never", true) elseif alt == "wir" then K.sicher(J.SetTrackerOption, "never", false) end if J.UpdateRunTracker then K.sicher(J.UpdateRunTracker) end end
    if w == "wir" and doppelt() and J.ToggleRunTracker then K.sicher(J.ToggleRunTracker, false) end
    local R = rt(); if R and R.Show and lauf() then K.sicher(R.Show) end K.laufStand()
end
local function weicht()   -- soll unseres gerade weg bleiben?
    if not doppelt() then return false end if K.laufWahl() then return true end
    if not gefragt and not InCombatLockdown() then gefragt = true
        K.frage("Zwei Addons zeigen dir hier ein Lauf-Fenster: Michikusa und Forever Dungeon Journal. Welches möchtest du sehen? Du kannst das später im Menü unter Dungeons ändern.", function() K.laufWaehle("wir") end, "Michikusa", "Dungeon Journal", function() K.laufWaehle("fremd") end) end
    return true
end
local function baueReihe(f)
    reihe = CreateFrame("Frame", "MichikusaLaufReihe", f); reihe:SetSize(236, 22); reihe:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -3)
    local function knopf(t, br, x, klick, tipp) local b = K.goldknopf(reihe, t, br, 22, klick); b:SetPoint("LEFT", x, 0); if tipp then b:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:AddLine(tipp, 1, 1, 1, true); GameTooltip:Show() end); b:SetScript("OnLeave", function() GameTooltip:Hide() end) end return b end
    reihe.karte = knopf("Karte", 50, 0, function() buch(reihe.d, "map") end); reihe.journal = knopf("Journal", 60, 52, function() buch(reihe.d, "bosses") end, "Bosse, Beute und Schlüssel dieses Dungeons im Handbuch.")
    reihe.quests = knopf("Quests teilen", 92, 114, function() K.quest.offneDungeon(reihe.ort) end)
    reihe.quests:SetScript("OnEnter", function(s) if K.dungeonliste and reihe.d then s.d = reihe.d; K.dungeonliste.tipp(s) end end); reihe.quests:SetScript("OnLeave", function() GameTooltip:Hide() end)
    reihe.zu = knopf("-", 26, 208, function() K.laufKlappen(true) end, "Auf eine Zeile einklappen.")
    local x = 0; for _, b in ipairs({ reihe.karte, reihe.journal, reihe.quests }) do b:SetWidth(math.ceil((b.t:GetStringWidth() or 40) + 14)); b:ClearAllPoints(); b:SetPoint("LEFT", x, 0); x = x + b:GetWidth() + 2 end   -- jeder Knopf so breit wie sein Text
    reihe.zu:ClearAllPoints(); reihe.zu:SetPoint("LEFT", math.max(208, x), 0); reihe:SetWidth(math.max(234, x + 26))
    for _, b in ipairs({ reihe.karte, reihe.journal, reihe.quests, reihe.zu }) do b:HookScript("OnEnter", function() b:SetBackdropColor(0.45, 0.32, 0.08, 0.95) end); b:HookScript("OnLeave", function() b:SetBackdropColor(0.25, 0.18, 0.05, 0.9) end) end
end
local function baueZeile(f)
    zeile = CreateFrame("Button", "MichikusaLaufZeile", UIParent, "BackdropTemplate"); zeile:SetSize(236, 24); zeile:SetFrameStrata("MEDIUM"); zeile:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 11, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); zeile:SetBackdropColor(0.07, 0.055, 0.045, 0.9); zeile:SetBackdropBorderColor(0.75, 0.60, 0.30, 0.8)
    zeile.t = K.schrift(zeile, "GameFontNormalSmall", { 1, 0.82, 0.2 }); zeile.t:SetPoint("LEFT", 9, 0); zeile.t:SetPoint("RIGHT", -92, 0); zeile.t:SetJustifyH("LEFT"); zeile.t:SetWordWrap(false); zeile.r = K.schrift(zeile, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); zeile.r:SetPoint("RIGHT", -9, 0)
    zeile:SetScript("OnClick", function() K.laufKlappen(false) end); zeile:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_BOTTOMLEFT"); GameTooltip:AddLine("|cffffd166Klick:|r Lauf-Fenster aufklappen", 1, 1, 1); GameTooltip:Show() end); zeile:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
local function maleZeile()
    local c, d, R = lauf(); if not (zeile and zeile:IsShown() and c) then return end local F = ns(); local n, z = stand(c, d, R); zeile.t:SetText(F.DungeonName and F.DungeonName(d.name) or d.name); zeile.r:SetText(n .. "   " .. z)
end
function K.laufStand()   -- nach jedem Zeigen des Fensters: Reihe, Zeile, Wahl "nur auf Befehl"
    local f = rahmen(); local c, d = lauf(); if not c then if zeile then zeile:Hide() end gerufen = nil; return end if not f then return end
    local soll = (K.laufArt() ~= "befehl" or gerufen == d) and not weicht(); if InCombatLockdown() then offenBlieb = true return end
    if not reihe then baueReihe(f) end reihe.d = d; local innen, art = IsInInstance(); local ort = innen and (art == "party" or art == "raid") and GetInstanceInfo and K.planer.rein((GetInstanceInfo())); local l = type(ort) == "string" and K.quest.fuerDungeon(ort) or {}; reihe.ort = ort
    reihe.quests:SetShown(#l > 0); local war = f:IsShown() or (zeile and zeile:IsShown())
    if not zeile then baueZeile(f) end
    if not war or not soll then f:Hide(); zeile:Hide() return end
    if klein() then local x, y = f:GetLeft(), f:GetTop(); zeile:ClearAllPoints(); if x and y then local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale(); zeile:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x * s, y * s) else zeile:SetPoint("TOPLEFT", f, "TOPLEFT") end f:Hide(); zeile:Show(); maleZeile() else zeile:Hide() end
end
K.laufKnopf = K.laufStand
function K.laufKlappen(zu)
    if InCombatLockdown() then K.sag("Das Lauf-Fenster lässt sich nach dem Kampf ein- und ausklappen.") return end
    MichikusaDB = MichikusaDB or {}; MichikusaDB.laufKlein = zu and true or nil; if zeile and not zu then zeile:Hide() end local R = rt(); if R and R.Show then K.sicher(R.Show) end
end
function K.laufBefehl(wort)   -- /dj und /dungeon: im Dungeon auf und zu, sonst das Handbuch; mit Namen genau dieser Dungeon
    wort = strtrim and strtrim(wort or "") or wort or ""; local c, d, R = lauf(); local F = ns(); if not F then K.sag("Das Handbuch ist ausgeschaltet.") return end
    if wort ~= "" then local w = wort:lower(); for _, x in ipairs(F.DUNGEONS or {}) do local n = (F.DungeonName and F.DungeonName(x.name) or x.name):lower(); if n:find(w, 1, true) or x.name:lower():find(w, 1, true) or x.key == w then return buch(x, "bosses") end end K.sag("Einen Dungeon „" .. wort .. "“ kenne ich nicht.") return end
    if not c then local x = F.DungeonToOpen and K.sicher(F.DungeonToOpen); if type(x) == "table" then return buch(x, "bosses") end K.sicher(F.OpenPanel, F, "dungeons") return end
    if InCombatLockdown() then K.sag("Das Lauf-Fenster lässt sich nach dem Kampf ein- und ausblenden.") return end
    local f = rahmen(); if (f and f:IsShown()) or (zeile and zeile:IsShown()) then gerufen = nil; R.closed = true; K.sicher(R.Hide); if zeile then zeile:Hide() end return end
    gerufen = d; R.closed = nil; if F.QoL and not F.QoL.Get("runTracker") then K.sag("Das Lauf-Fenster ist im Menü ausgeschaltet.") return end K.sicher(R.Show)
end
SLASH_MICHIKUSADUNGEON1, SLASH_MICHIKUSADUNGEON2 = "/dj", "/dungeon"
SlashCmdList.MICHIKUSADUNGEON = K.laufBefehl
do local R = rt(); if R and R.Show then hooksecurefunc(R, "Show", function() K.sicher(K.laufStand) end) end end
C_Timer.NewTicker(1, function() if zeile and zeile:IsShown() then K.sicher(maleZeile) end local f = rahmen(); if (f and f:IsShown() or zeile and zeile:IsShown()) and doppelt() and not InCombatLockdown() then K.sicher(K.laufStand) end end)
local w = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "PLAYER_REGEN_ENABLED" }) do pcall(w.RegisterEvent, w, n) end
w:SetScript("OnEvent", function(_, ev) if ev == "PLAYER_REGEN_ENABLED" and offenBlieb then offenBlieb = nil; K.sicher(K.laufStand) end if zeile and zeile:IsShown() and not lauf() then zeile:Hide() end if IsInInstance and (IsInInstance()) and not w.plan then w.plan = true; C_Timer.After(4, function() w.plan = nil; K.sicher(K.laufStand) end) end end)
