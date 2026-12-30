if not MichikusaKern.an("QuestFenster") then return end -- Das gewaehlte Ziel (oder die verfolgte Quest) als Zeichen auf der Minikarte. Liegt es ausserhalb, klebt es am Rand in der richtigen Richtung.
-- Unabhaengig von Questie: das Zeichen ist da, sobald man ein Ziel waehlt, nicht erst in der Naehe.
local QF = QuestFenster
local f, letzte
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function an() local d = QuestFensterDB and QuestFensterDB.karte; return not (d and d.mini == false) end
local function questBild(id)
    local fertig = ruf(C_QuestLog.IsComplete, id) or ruf(C_QuestLog.ReadyForTurnIn, id)
    return "Interface\\GossipFrame\\" .. (fertig and "ActiveQuestIcon" or "AvailableQuestIcon")
end
local function baue()
    f = CreateFrame("Frame", "QuestFensterMiniZiel", Minimap)
    f:SetSize(14, 14); f:SetFrameLevel(9300); f:EnableMouse(true)   -- ueber Questie (bis 9000), unter dem Weitblick (9500), der sein eigenes Zeichen malt
    f.ring = f:CreateTexture(nil, "BACKGROUND"); f.ring:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); f.ring:SetVertexColor(0.95, 0.72, 0.25); f.ring:SetAllPoints()
    f.innen = f:CreateTexture(nil, "BORDER"); f.innen:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); f.innen:SetVertexColor(0.08, 0.07, 0.06); f.innen:SetPoint("CENTER"); f.innen:SetSize(12, 12)
    f.bild = f:CreateTexture(nil, "ARTWORK"); f.bild:SetPoint("CENTER"); f.bild:SetSize(12, 12)
    f:SetScript("OnEnter", function()
        local z, q = QF.Ziel(), QF.AktiveQuest and QF.AktiveQuest()
        GameTooltip:SetOwner(f, "ANCHOR_LEFT"); GameTooltip:AddLine(z and z.name or q and ruf(C_QuestLog.GetTitleForQuestID, q) or "Dein Ziel", 1, 0.82, 0)
        if f.weit then GameTooltip:AddLine("noch " .. math.floor(f.weit / 10 + 0.5) * 10 .. " Meter Luftlinie", 1, 1, 1) end
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f:Hide()
end
local function setze()
    local k, zx, zy = QF.Zielpunkt()
    local karte = k and an() and not (IsInInstance and ruf(IsInInstance)) and ruf(C_Map.GetBestMapForUnit, "player")
    local p = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    local hk, w
    if p then hk, w = ruf(C_Map.GetWorldPosFromMapPos, karte, p) end
    local radius = C_Minimap and ruf(C_Minimap.GetViewRadius)
    if not (w and hk == k and radius and radius > 0) then if f then f:Hide() end return end
    if not f then baue() end
    local ost, nord = w.y - zy, zx - w.x   -- Weltpunkte: x nach Norden, y nach Westen
    f.weit = math.sqrt(ost * ost + nord * nord)
    if ruf(GetCVar, "rotateMinimap") == "1" then
        local b = ruf(GetPlayerFacing)
        if not b then f:Hide() return end
        local s, c = math.sin(b), math.cos(b)
        ost, nord = ost * c + nord * s, nord * c - ost * s
    end
    local d, rand = f.weit / radius, 0.84
    local teil = d > rand and rand / d or 1
    local halb = Minimap:GetWidth() / 2 / radius * teil
    f:ClearAllPoints(); f:SetPoint("CENTER", Minimap, "CENTER", ost * halb, nord * halb)
    f:SetScale(1); f:SetAlpha(d > rand and 0.85 or 1)
    local z, q = QF.Ziel(), QF.AktiveQuest and QF.AktiveQuest()
    -- klein halten (Wunsch vom 28.12.2026): auf der Karte nur das Zeichen, der Kreis dahinter nur am Rand, wo er nichts verdeckt
    local fern = d > rand
    f.ring:SetShown(fern); f.innen:SetShown(fern)
    local g = fern and 9 or z and z.guid and not z.bild and 8 or 12
    f.bild:SetSize(g, g)
    local b = z and (z.bild or z.guid and "Interface\\CharacterFrame\\TempPortraitAlphaMask" or "Interface\\Minimap\\Tracking\\Target") or q and questBild(q)
    if b ~= letzte then letzte = b; f.bild:SetTexture(b); if z and z.guid and not z.bild then f.bild:SetVertexColor(0.35, 0.65, 1) else f.bild:SetVertexColor(1, 1, 1) end end
    f:Show()
end
if Minimap then C_Timer.NewTicker(0.05, setze) end
