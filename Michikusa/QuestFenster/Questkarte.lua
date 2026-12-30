if not MichikusaKern.an("QuestFenster") then return end -- Eigene Quests fuer die Karte und ihre Liste (Karte.lua, Symbole "Quests zum Abgeben" (Fragezeichen) und "Angenommene Quests" (Ausrufezeichen)): wo gibt man ab, wo ist noch etwas zu tun, das Naechste zuerst.
-- Orte kommen aus dem Questbuch und der Karte des Spiels.
local QF = QuestFenster
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b, c = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b) or issecretvalue(c))) then return a, b, c end
end
function QF.QuestOrte(welche)   -- "abgabe" oder "offen"
    local l, karten = {}, {}
    local function auf(k, id)   -- Punkt der Quest auf dieser Karte
        if not k or k == 0 then return end
        if not karten[k] then
            karten[k] = {}
            for _, q in ipairs(ruf(C_QuestLog.GetQuestsOnMap, k) or {}) do if q.questID and q.x and q.y then karten[k][q.questID] = q end end
        end
        local q = karten[k][id]
        if q then return k, q.x, q.y end
    end
    local hier = ruf(C_Map.GetBestMapForUnit, "player")
    for _, q in ipairs(QF.AlleQuests()) do
        local fertig = q.fertig == true or q.fertig == 1
        if q.id and fertig == (welche == "abgabe") then
            local k, x, y = auf(GetQuestUiMapID and ruf(GetQuestUiMapID, q.id), q.id)
            if not k then k, x, y = auf(hier, q.id) end
            if not k then k, x, y = ruf(C_QuestLog.GetNextWaypoint, q.id); if not (x and y) then k = nil end end
            l[#l + 1] = { k = k, x = x, y = y, questNr = q.id, stufe = q.stufe, name = q.titel, titel = "", zusatz = "", stand = fertig and "abgabe" or "offen",
                symbol = "Interface\\GossipFrame\\" .. (fertig and "ActiveQuestIcon" or "AvailableQuestIcon") }
        end
    end
    return l
end
function QF.QuestTipp(o)
    if o.stand == "abgabe" then GameTooltip:AddLine("Alles erledigt, jetzt abgeben!", 0.25, 1, 0.25)
    else for _, z in ipairs(QF.QuestZiele(o.questNr)) do GameTooltip:AddLine(z.text .. (z[2] > 0 and ": " .. z[1] .. "/" .. z[2] or ""), 1, 1, 1, true) end end
    if not o.k then GameTooltip:AddLine("Das Spiel nennt dafür keinen Ort.", 0.62, 0.62, 0.62) end
end
