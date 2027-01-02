-- Michikusa: eigene Nachbauten fuer spaeter, ab Werk AUS. Laeuft das fremde Addon noch, bleibt unser Teil gesperrt, damit nichts doppelt erscheint.
-- Eigene Arbeit, nichts aus ForeverXPbar oder GatherMate2 uebernommen. Eingelesen werden auf Klick nur die Punkte, die du selbst gesammelt hast.
local K = MichikusaKern
local P = K.planer
local rein = P.rein
local Z = {}
K.zusatz = Z
local geladen = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
local FREMD = { erfahrung = "ForeverXPbar", sammeln = "GatherMate2", leitfaden = "Guidelime", taschen = "Baganator", kampf = "Details", auktion = "Auctionator" }
function Z.db() MichikusaDB = MichikusaDB or {}; MichikusaDB.zusatz = MichikusaDB.zusatz or {}; return MichikusaDB.zusatz end
function Z.fremd(was) return K.sicher(geladen, FREMD[was]) == true and FREMD[was] or nil end
function Z.an(was) return Z.db()[was] == true and not Z.fremd(was) end
function Z.grund(was) local f = Z.fremd(was); return f and "Das macht gerade " .. f .. ". Schalte es zuerst in der Addon-Liste aus." or nil end

-- Erfahrungsbalken -------------------------------------------------------------------------------------------------------------
local b, start
local function dauer(s) s = math.floor(s / 60 + 0.5); return s >= 60 and ("%d Std. %d Min."):format(math.floor(s / 60), s % 60) or math.max(1, s) .. " Min." end
function Z.questEP()   -- Erfahrung der fertigen Quests im Questlog
    local n = 0; for i = 1, tonumber(rein((C_QuestLog.GetNumQuestLogEntries()))) or 0 do local q = K.sicher(C_QuestLog.GetInfo, i); local id = type(q) == "table" and not rein(q.isHeader) and rein(q.questID); if id and rein(K.sicher(C_QuestLog.IsComplete, id)) and GetQuestLogRewardXP then n = n + (tonumber(rein(K.sicher(GetQuestLogRewardXP, id))) or 0) end end return n
end
function Z.rechne()   -- ist, ganz, erholt, Quests, je Stunde, Rest in Sekunden
    local ist, ganz = tonumber(rein(UnitXP("player"))) or 0, tonumber(rein(UnitXPMax("player"))) or 1; local j = GetTime(); if ganz < 1 then ganz = 1 end
    if not start then start = { t = j, summe = 0, ist = ist, ganz = ganz } end
    if ist ~= start.ist or ganz ~= start.ganz then start.summe = start.summe + (ganz ~= start.ganz and start.ganz - start.ist + ist or math.max(0, ist - start.ist)); start.ist, start.ganz = ist, ganz end
    local zeit = j - start.t; local jeStd = zeit >= 60 and start.summe / zeit * 3600 or 0
    return ist, ganz, tonumber(rein(GetXPExhaustion())) or 0, Z.questEP(), jeStd, jeStd > 0 and (ganz - ist) / jeStd * 3600 or nil
end
local function male()
    if not b then return end
    local voll = (UnitLevel("player") or 1) >= (GetMaxPlayerLevel and GetMaxPlayerLevel() or 60); b:SetShown(Z.an("erfahrung") and not voll); if not b:IsShown() then return end
    local ist, ganz, erholt, quests, je, rest = Z.rechne(); local w = b:GetWidth() - 8
    local function setze(t, von, bis) von, bis = math.min(1, von), math.min(1, bis); t:SetShown(bis > von); t:ClearAllPoints(); t:SetPoint("TOPLEFT", 4 + w * von, -4); t:SetSize(math.max(1, w * (bis - von)), b:GetHeight() - 8) end
    setze(b.ist, 0, ist / ganz); setze(b.quest, ist / ganz, (ist + quests) / ganz); setze(b.rast, (ist + quests) / ganz, (ist + quests + erholt) / ganz)
    b.t:SetText(("Stufe %d   %d %%"):format(UnitLevel("player") or 1, math.floor(ist / ganz * 100)) .. (rest and rest < 360000 and "   noch etwa " .. dauer(rest) or "")); b.daten = { ist, ganz, erholt, quests, je, rest }
end
local function baueBalken()
    b = CreateFrame("Frame", "MichikusaErfahrung", UIParent, "BackdropTemplate"); b:SetSize(520, 24); local p = Z.db().balken; if p then b:SetPoint(p[1], UIParent, p[1], p[2], p[3]) else b:SetPoint("TOP", 0, -6) end
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); b:SetBackdropColor(0.06, 0.05, 0.04, 0.9); b:SetBackdropBorderColor(0.72, 0.56, 0.24, 1)
    local function t(r, g, bl, a) local x = b:CreateTexture(nil, "ARTWORK"); x:SetTexture("Interface\\TargetingFrame\\UI-StatusBar"); x:SetVertexColor(r, g, bl, a) return x end
    b.ist, b.quest, b.rast = t(0.62, 0.36, 0.78, 1), t(0.95, 0.76, 0.30, 0.9), t(0.25, 0.45, 0.75, 0.5); b.t = K.schrift(b, "GameFontHighlightSmall", { 0.96, 0.92, 0.84 }); b.t:SetPoint("CENTER")
    b:SetMovable(true); b:EnableMouse(true); b:SetClampedToScreen(true); b:RegisterForDrag("LeftButton"); b:SetScript("OnDragStart", function() if IsShiftKeyDown() then b:StartMoving() end end)
    b:SetScript("OnDragStop", function() b:StopMovingOrSizing(); local a, _, _, x, y = b:GetPoint(1); Z.db().balken = { a, x, y } end)
    b:SetScript("OnEnter", function()
        local d = b.daten; if not d then return end GameTooltip:SetOwner(b, "ANCHOR_BOTTOM"); GameTooltip:AddLine("Erfahrung", 0.9, 0.72, 0.32); GameTooltip:AddDoubleLine("Jetzt", d[1] .. " von " .. d[2], 1, 1, 1, 1, 1, 1); GameTooltip:AddDoubleLine("Fehlt noch", d[2] - d[1], 1, 1, 1, 1, 1, 1)
        if d[4] > 0 then GameTooltip:AddDoubleLine("Fertige Quests", d[4], 0.95, 0.76, 0.3, 1, 1, 1) end if d[3] > 0 then GameTooltip:AddDoubleLine("Ausgeruht", d[3], 0.45, 0.65, 0.95, 1, 1, 1) end if d[5] > 0 then GameTooltip:AddDoubleLine("In der Stunde", math.floor(d[5]), 1, 1, 1, 1, 1, 1) end
        GameTooltip:AddLine("|cffffd166Umschalt und ziehen:|r verschieben", 1, 1, 1); GameTooltip:Show()
    end); b:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- Sammelpunkte ---------------------------------------------------------------------------------------------------------------------
local KRAUT, ERZ = { [2366] = 1, [2368] = 1, [3570] = 1, [11993] = 1, [2369] = 1 }, { [2575] = 1, [2576] = 1, [3564] = 1, [10248] = 1, [2580] = 1 }
local wirkt = {}
local function punkte() local d = Z.db(); d.punkte = d.punkte or {}; return d.punkte end
function Z.merke(k, x, y, name, art)   -- true, wenn der Punkt neu ist; sehr nahe Punkte mit gleichem Namen sind derselbe
    if type(k) ~= "number" or type(x) ~= "number" or type(y) ~= "number" or x < 0 or x > 1 or y < 0 or y > 1 or type(name) ~= "string" or name == "" then return false end
    local l = punkte()[k] or {}; punkte()[k] = l; for _, p in ipairs(l) do if p[3] == name and math.abs(p[1] - x) < 0.006 and math.abs(p[2] - y) < 0.006 then return false end end
    if #l >= 1500 then return false end l[#l + 1] = { math.floor(x * 10000 + 0.5) / 10000, math.floor(y * 10000 + 0.5) / 10000, name, art }; return true
end
local function gesammelt(name, art) local k = C_Map and K.sicher(C_Map.GetBestMapForUnit, "player"); local p = k and K.sicher(C_Map.GetPlayerMapPosition, k, "player"); if p and Z.merke(k, rein(p.x), rein(p.y), name, art) then Z.zeichnePunkte() end end
function Z.uebernimm()   -- aus dem Klick: die eigenen Punkte aus GatherMate2 einlesen (nur solange es laeuft, denn nur es kennt die Namen seiner Nummern)
    local G = LibStub and LibStub("AceAddon-3.0", true); G = G and K.sicher(G.GetAddon, G, "GatherMate2", true); if not (G and G.GetNameForNode) then return nil end
    local n = 0
    for art, v in pairs({ ["Herb Gathering"] = { GatherMate2HerbDB, "K" }, ["Mining"] = { GatherMate2MineDB, "E" } }) do for k, l in pairs(type(v[1]) == "table" and v[1] or {}) do for c, id in pairs(l) do
        local x, y = math.floor(c / 1000000) / 10000, math.floor(c % 1000000 / 100) / 10000; local name = K.sicher(G.GetNameForNode, G, art, id); if Z.merke(tonumber(k), x, y, name, v[2]) then n = n + 1 end end end end
    return n
end
local pins, haengt = {}, false
function Z.zeichnePunkte()
    local W = WorldMapFrame; local kind = W and W.ScrollContainer and W.ScrollContainer.Child; if not kind then return end
    for _, p in ipairs(pins) do p:Hide() end if not Z.an("sammeln") or not W:IsShown() then return end
    local k = rein(K.sicher(W.GetMapID, W)); local l = k and punkte()[k] or {}; local w, h = kind:GetWidth(), kind:GetHeight(); local gr = 14 / math.max(0.2, kind:GetScale() or 1)
    for i, d in ipairs(l) do if i > 400 then break end
        local p = pins[i]; if not p then p = CreateFrame("Frame", nil, kind); p.t = p:CreateTexture(nil, "OVERLAY"); p.t:SetAllPoints(); p:EnableMouse(true); if p.SetPropagateMouseClicks and not InCombatLockdown() then pcall(p.SetPropagateMouseClicks, p, true) end; p:SetFrameStrata("HIGH"); p:SetScript("OnEnter", function() GameTooltip:SetOwner(p, "ANCHOR_RIGHT"); GameTooltip:AddLine(p.name, 1, 0.82, 0); GameTooltip:AddLine("Hier hast du schon gesammelt.", 1, 1, 1); GameTooltip:Show() end); p:SetScript("OnLeave", function() GameTooltip:Hide() end); pins[i] = p end
        p.name = d[3]; p.t:SetTexture(d[4] == "E" and "Interface\\Icons\\INV_Ore_Copper_01" or "Interface\\Icons\\INV_Misc_Herb_07"); p:SetSize(gr, gr); p:ClearAllPoints(); p:SetPoint("CENTER", kind, "TOPLEFT", w * d[1], -h * d[2]); p:Show()
    end
end
-- Minikarte: nur Punkte in Sichtweite, klein, hoechstens 30. Weltpunkte: x nach Norden, y nach Westen.
local klein, welt = {}, {}
function Z.lage(ost, nord, radius, dreh) if dreh then local s, c = math.sin(dreh), math.cos(dreh); ost, nord = ost * c + nord * s, nord * c - ost * s end local d = math.sqrt(ost * ost + nord * nord) / radius; if d > 0.86 then return end return ost / radius, nord / radius end
local function weltPunkt(k, d) local s = k .. "|" .. d[1] .. "|" .. d[2]; local w = welt[s]; if w == nil then local ok, kont, p = pcall(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(d[1], d[2])); w = ok and rein(kont) and p and rein(p.x) and { kont, p.x, p.y } or false; welt[s] = w end return w or nil end
function Z.minikarte()
    for _, p in ipairs(klein) do p:Hide() end if not Z.an("sammeln") or not Minimap or IsInInstance and (IsInInstance()) then return end
    local k = K.sicher(C_Map.GetBestMapForUnit, "player"); local l = k and punkte()[k]; local ort = l and K.sicher(C_Map.GetPlayerMapPosition, k, "player"); local radius = C_Minimap and tonumber(rein(K.sicher(C_Minimap.GetViewRadius))); if not ort or not rein(ort.x) or not radius or radius <= 0 then return end
    local ok, kont, ich = pcall(C_Map.GetWorldPosFromMapPos, k, ort); if not ok or not ich or not rein(ich.x) then return end
    local dreh; if GetCVar("rotateMinimap") == "1" then dreh = rein(GetPlayerFacing()); if not dreh then return end end
    local n, halb = 0, Minimap:GetWidth() / 2
    for _, d in ipairs(l) do
        local w = weltPunkt(k, d); local x, y; if w and w[1] == kont then x, y = Z.lage(ich.y - w[3], w[2] - ich.x, radius, dreh) end
        if x and n < 30 then
            n = n + 1; local p = klein[n]; if not p then p = CreateFrame("Frame", nil, Minimap); p:SetSize(10, 10); p:SetFrameLevel(8900); p:EnableMouse(false); p.t = p:CreateTexture(nil, "ARTWORK"); p.t:SetAllPoints(); klein[n] = p end
            p.t:SetTexture(d[4] == "E" and "Interface\\Icons\\INV_Ore_Copper_01" or "Interface\\Icons\\INV_Misc_Herb_07"); p:ClearAllPoints(); p:SetPoint("CENTER", Minimap, "CENTER", x * halb, y * halb); p:Show()
        end
    end
    Z.kleine = n
end
local takt
function Z.anwenden()
    if Z.an("sammeln") and not takt then takt = C_Timer.NewTicker(0.2, function() K.sicher(Z.minikarte) end) elseif not Z.an("sammeln") and takt then takt:Cancel(); takt = nil; Z.minikarte() end
    if Z.an("erfahrung") and not b then baueBalken() end male()
    if Z.an("sammeln") and not haengt and WorldMapFrame and WorldMapFrame.HookScript then haengt = true; WorldMapFrame:HookScript("OnShow", function() C_Timer.After(0.1, Z.zeichnePunkte) end); if WorldMapFrame.OnMapChanged then hooksecurefunc(WorldMapFrame, "OnMapChanged", function() K.sicher(Z.zeichnePunkte) end) end end Z.zeichnePunkte()
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "PLAYER_LOGIN", "PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION", "PLAYER_LEVEL_UP", "QUEST_LOG_UPDATE", "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, u, a, c, d)
    if ev == "PLAYER_LOGIN" then if Z.an("erfahrung") or Z.an("sammeln") then Z.anwenden() end C_Timer.NewTicker(30, function() if b and b:IsShown() then K.sicher(male) end end)
    elseif ev == "UNIT_SPELLCAST_SENT" then if Z.an("sammeln") and rein(u) == "player" then local s = rein(d); if KRAUT[s] or ERZ[s] then wirkt.g, wirkt.n, wirkt.a = rein(c), rein(a), ERZ[s] and "E" or "K" end end
    elseif ev == "UNIT_SPELLCAST_SUCCEEDED" then if wirkt.g and rein(u) == "player" and rein(a) == wirkt.g then wirkt.g = nil; K.sicher(gesammelt, wirkt.n, wirkt.a) end
    elseif b then K.sicher(male) end
end)
