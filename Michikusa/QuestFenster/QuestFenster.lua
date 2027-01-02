if not MichikusaKern.an("QuestFenster") then return end -- Quest-Fenster: zeigt die auf der Karte markierte Quest (Super-Tracking) samt Zielen.
-- Gruppenmitglieder mit demselben Addon tauschen ihren Stand ueber Addon-Nachrichten aus.
local PREFIX = "QFENSTER1"
local BREITE = 240
local LISTE_ZEIGEN = false   -- Vorgabe: die lange Questliste (Blizzard und Questie) ausblenden; /qf liste schaltet um
local QF = CreateFrame("Frame", "QuestFensterFrame", UIParent, "BackdropTemplate")
QuestFenster = QF
local db, cdb
local partner = {}   -- [guid] = { [questID] = { status = n, ziele = { {n, m}, ... } } }
local gefragt = {}   -- [questID] = true: von der Gruppe oder mir beobachtet
local gesendet = {}  -- [questID] = letzte Nachricht
local zeilen, geplant, frageAlt = {}, false, nil
local plane
local dingListe, dingQuest, dingTaste = {}, nil, nil   -- benutzbare Gegenstaende der aktiven Quest

local function geheim(...)
    if not issecretvalue then return false end
    for i = 1, select("#", ...) do if issecretvalue((select(i, ...))) then return true end end
    return false
end
local function ruf(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok or geheim(a) or geheim(b) then return nil end
    return a, b
end
local function imLog(id) return id and ruf(C_QuestLog.GetLogIndexForQuestID, id) ~= nil end

local function aktiveQuest()
    local id = C_SuperTrack and ruf(C_SuperTrack.GetSuperTrackedQuestID)
    if id and id ~= 0 and imLog(id) then cdb.quest = id; return id end
    if imLog(cdb.quest) then return cdb.quest end   -- zuletzt markierte behalten
    cdb.quest = nil
end

local function eigenerStand(id)
    if not imLog(id) then
        return { status = ruf(C_QuestLog.IsQuestFlaggedCompleted, id) and 3 or 0, ziele = {} }
    end
    local s = { status = (ruf(C_QuestLog.IsComplete, id) and 2) or 1, ziele = {} }
    for i, o in ipairs(ruf(C_QuestLog.GetQuestObjectives, id) or {}) do
        local n, m, t, f = o.numFulfilled, o.numRequired, o.text, o.finished
        if geheim(n, m, t, f) then n, m, t, f = 0, 0, "?", false end
        n, m, t = n or 0, m or 0, t or ""
        t = t:gsub("^%s*%d+%s*/%s*%d+%s*", ""):gsub("%s*:?%s*%d+%s*/%s*%d+%s*$", "")
        if f and m > 0 then n = m end
        s.ziele[i] = { n, m, text = t, fertig = f }
    end
    return s
end

local function inGruppe() return IsInGroup() and not IsInRaid() end
local function sende(text)
    if not inGruppe() then return end
    if C_ChatInfo.InChatMessagingLockdown and ruf(C_ChatInfo.InChatMessagingLockdown) then return end
    pcall(C_ChatInfo.SendAddonMessage, PREFIX, text, "PARTY")
end
local function ich() return ruf(UnitGUID, "player") end
local function sendeStand(id, immer)
    local s, g = eigenerStand(id), ich()
    if not g then return end
    local z = {}
    for i, o in ipairs(s.ziele) do z[i] = o[1] .. "/" .. o[2] end
    local text = "P|" .. g .. "|" .. id .. "|" .. s.status .. "|" .. table.concat(z, ",")
    if immer or gesendet[id] ~= text then gesendet[id] = text; sende(text) end
    local w = (MichikusaKern or {}).ruf and MichikusaKern.ruf.wert(id); if w then local t2 = "F|" .. g .. "|" .. id .. "|" .. w; if immer or gesendet["F" .. id] ~= t2 then gesendet["F" .. id] = t2; sende(t2) end end
end

local function mitglieder()
    local l = {}
    if inGruppe() then
        for i = 1, 4 do
            local u = "party" .. i
            local g, n = ruf(UnitGUID, u), ruf(UnitName, u)
            if g and n then l[#l + 1] = { guid = g, name = (n:match("^%S+") or n), voll = n, unit = u } end
        end
    end
    return l
end

-- Mitspieler ohne unser Addon: Questie tauscht den Stand in der Gruppe aus, den lesen wir mit. Wer auch das nicht hat, von dem sagt das Spiel
-- wenigstens, ob er die Quest hat (ohne Zahlen).
local function vonQuestie(m, id)
    local q = type(QuestieLoader) == "table" and ruf(QuestieLoader.ImportModule, QuestieLoader, "QuestieComms")
    local alle = type(q) == "table" and type(q.remoteQuestLogs) == "table" and q.remoteQuestLogs[id]
    if type(alle) ~= "table" then return end
    local voll = NameUtil and ruf(NameUtil.GetUnmodifiedUnitFullName, m.unit) or m.voll
    for name, ziele in pairs(alle) do
        if type(name) == "string" and type(ziele) == "table" and (name == m.voll or name == voll or name:match("^[^%-]+") == m.voll or ruf(UnitIsUnit, name, m.unit) == true) then
            local p, fertig, n = { status = 1, ziele = {}, fremd = true }, true, 0
            for i, z in pairs(ziele) do
                local a, b = tonumber(z.fulfilled) or 0, tonumber(z.required) or 0
                p.ziele[i] = { a, b }; n = n + 1
                if a < b then fertig = false end
            end
            if n > 0 and fertig then p.status = 2 end
            return p
        end
    end
end
-- Was das Spiel beim Teilen ueber einen Mitspieler geantwortet hat. Nur so erfaehrt man von Leuten ohne unser Addon, dass sie eine Quest schon hinter
-- sich haben (28.12.2026): vorher verraet das Spiel nur, ob sie gerade im Questbuch steht. "Schon gemacht" merken wir uns auf Dauer, den Rest bis zum Ausloggen.
local antwort, geteiltId, geteiltAn = {}, nil, -99
local ANTWORT = { { "ERR_QUEST_PUSH_ALREADY_DONE_S", "fertig" }, { "ERR_QUEST_PUSH_INVALID_S", "nicht" }, { "ERR_QUEST_PUSH_DECLINED_S", "abgelehnt" }, { "ERR_QUEST_PUSH_LOG_FULL_S", "voll" },
    { "ERR_QUEST_PUSH_TOO_FAR_S", "weit" }, { "ERR_QUEST_PUSH_BUSY_S", "beschaeftigt" }, { "ERR_QUEST_PUSH_DEAD_S", "tot" }, { "ERR_QUEST_PUSH_ONQUEST_S", "hat" }, { "ERR_QUEST_PUSH_ACCEPTED_S", "hat" } }
local GRUND = { abgelehnt = " hat sie gerade abgelehnt.", voll = " hat keinen Platz mehr im Questbuch.", weit = " ist zu weit weg zum Teilen.", beschaeftigt = " war gerade beschäftigt.", tot = " ist gerade tot." }
local function gemerkt(guid, id) return cdb.fertigBei and cdb.fertigBei[guid] and cdb.fertigBei[guid][id] and "fertig" or antwort[guid] and antwort[guid][id] or nil end
local function spielAntwort(text)   -- eine Meldung des Spiels; true, wenn sie zum letzten Teilen gehoerte
    if geheim(text) or type(text) ~= "string" or not geteiltId or GetTime() - geteiltAn > 60 then return end
    for _, a in ipairs(ANTWORT) do
        local vor, nach = (_G[a[1]] or ""):match("^(.-)%%[%d%$]*s(.*)$")
        if vor and #text > #vor + #nach and text:sub(1, #vor) == vor and (nach == "" or text:sub(-#nach) == nach) then
            local name = text:sub(#vor + 1, #text - #nach):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", ""):gsub("[%[%]]", "")
            for _, m in ipairs(mitglieder()) do
                if name == m.voll or name:match("^[^%-]+") == m.voll then
                    if a[2] == "fertig" then
                        cdb.fertigBei = cdb.fertigBei or {}; cdb.fertigBei[m.guid] = cdb.fertigBei[m.guid] or {}; cdb.fertigBei[m.guid][geteiltId] = true
                    else antwort[m.guid] = antwort[m.guid] or {}; antwort[m.guid][geteiltId] = a[2] ~= "hat" and a[2] or nil end
                    return true
                end
            end
        end
    end
end
local function standVon(m, id)
    local p = partner[m.guid] and partner[m.guid][id]
    if p then return p end
    p = vonQuestie(m, id)
    if p then return p end
    local hat = ruf(C_QuestLog.IsUnitOnQuest, m.unit, id)
    if hat == true then return { status = 1, ziele = {}, ohneZahl = true } elseif hat == false then
        local g = gemerkt(m.guid, id)
        return { status = g == "fertig" and 3 or 0, ziele = {}, grund = g, unsicher = true }
    end
end
QF.StandVon = standVon
local function fehlt(p) return p and p.status == 0 and p.grund ~= "nicht" end   -- lohnt es sich, ihm die Quest anzubieten?

-- Darstellung ---------------------------------------------------------------
local function zeile(i)
    if not zeilen[i] then
        local f = QF:CreateFontString(nil, "OVERLAY")
        f:SetJustifyH("LEFT"); f:SetWordWrap(true); f:SetShadowOffset(1, -1)
        zeilen[i] = f
    end
    return zeilen[i]
end
local vorne = {}   -- Nummer vor einer Zeile (siebtes Feld), rechtsbuendig in eigener Spalte: ein umgebrochener Name beginnt unter seinem Anfang
local function vorn(i)
    if not vorne[i] then local f = QF:CreateFontString(nil, "OVERLAY"); f:SetJustifyH("RIGHT"); f:SetShadowOffset(1, -1); vorne[i] = f end
    return vorne[i]
end
function QF.Spalte(g) return math.ceil(g * 2) end   -- Breite dieser Spalte samt Luft
local HAKEN = "|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t "
local function zahl(n, m)
    if m <= 0 then return "" end
    return (n >= m and "|cff40ff40" or "|cffffffff") .. n .. "/" .. m .. "|r"
end

-- Entfernung: zuerst die Navigation des Spiels, dann Questlog, dann Kartenpunkt der Quest
local function ueberKarte(id)
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    local ich2 = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    if not (ich2 and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return end
    for _, q in ipairs(ruf(C_QuestLog.GetQuestsOnMap, karte) or {}) do
        if q.questID == id and q.x and q.y then
            local k1, a = ruf(C_Map.GetWorldPosFromMapPos, karte, ich2)
            local k2, b = ruf(C_Map.GetWorldPosFromMapPos, karte, CreateVector2D(q.x, q.y))
            if a and b and k1 == k2 then return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
        end
    end
end
-- Kompass: Pfeil zum Questpunkt, relativ zur Blickrichtung (Weltkoordinaten: x = Norden, y = Westen)
local function zielpunkt(id)
    if not (CreateVector2D and C_Map.GetWorldPosFromMapPos) then return end
    if cdb.ziel then   -- selbst gewaehltes Ziel von der Karte
        local k, w = ruf(C_Map.GetWorldPosFromMapPos, cdb.ziel.k, CreateVector2D(cdb.ziel.x, cdb.ziel.y))
        if k and w then return k, w.x, w.y end
        return
    end
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    for _ = 1, 3 do   -- eigene Karte, dann uebergeordnete
        if not karte or karte == 0 then return end
        local x, y
        for _, q in ipairs(ruf(C_QuestLog.GetQuestsOnMap, karte) or {}) do
            if q.questID == id then x, y = q.x, q.y end
        end
        if not x and C_QuestLog.GetNextWaypointForMap then x, y = ruf(C_QuestLog.GetNextWaypointForMap, id, karte) end
        if x and y then
            local k, w = ruf(C_Map.GetWorldPosFromMapPos, karte, CreateVector2D(x, y))
            if k and w then return k, w.x, w.y end
        end
        local info = ruf(C_Map.GetMapInfo, karte)
        karte = info and info.parentMapID
    end
end
local pfeil, ziel = nil, {}
local function pfeilZiel(id)   -- selten neu suchen, der Punkt bewegt sich kaum
    ziel.k, ziel.x, ziel.y = nil, nil, nil
    if id or cdb.ziel then ziel.k, ziel.x, ziel.y = zielpunkt(id) end
    ziel.wx, ziel.wy, ziel.rest, ziel.weg = nil, nil, nil, nil
    if ziel.k and QF.AufSpur then ziel.wx, ziel.wy, ziel.rest, ziel.weg = QF.AufSpur(ziel.k, ziel.x, ziel.y) end   -- ueber bekannte Wege
end
function QF.PfeilStand()   -- Winkel zum Ziel (0 = geradeaus, positiv = links herum) und Farbe; nil ohne Ziel oder wenn man da ist
    local blick = GetPlayerFacing and ruf(GetPlayerFacing)
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    local hier = karte and ziel.k and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    local k, w
    if hier then k, w = ruf(C_Map.GetWorldPosFromMapPos, karte, hier) end
    if not (blick and w and k == ziel.k) then return end
    local dx, dy = ziel.x - w.x, ziel.y - w.y
    if dx * dx + dy * dy < 100 then return end   -- fast da
    if ziel.wx then dx, dy = ziel.wx - w.x, ziel.wy - w.y end
    local rx, ry
    if QF.RoutePunkt then rx, ry = QF.RoutePunkt(k, w.x, w.y) end
    if rx and ry then dx, dy = rx - w.x, ry - w.y end   -- den gelben Weg entlang, nicht quer durch den Berg
    local winkel = (math.atan2 and math.atan2(dy, dx) or math.atan(dy, dx)) - blick
    winkel = (winkel + math.pi) % (2 * math.pi) - math.pi
    local ab = math.abs(winkel)
    if ab < 0.6 then return winkel, 0.3, 1, 0.3 elseif ab < 2 then return winkel, 1, 0.85, 0.2 end
    return winkel, 1, 0.45, 0.3
end
local function pfeilDrehen()
    local winkel, r, g, b = QF.PfeilStand()
    if not winkel then pfeil:Hide() return end
    pfeil.bild:SetRotation(winkel); pfeil.bild:SetVertexColor(r, g, b)
    pfeil.winkel = winkel
    pfeil:Show()
end
local function bauePfeil()
    pfeil = CreateFrame("Frame", "QuestFensterPfeil", QF)
    pfeil:SetSize(46, 46); pfeil:SetPoint("TOPRIGHT", QF, "TOPRIGHT", -8, -30)
    pfeil.bild = pfeil:CreateTexture(nil, "ARTWORK"); pfeil.bild:SetAllPoints()
    pfeil.bild:SetTexture("Interface\\Minimap\\MinimapArrow")
    pfeil:Hide()
    C_Timer.NewTicker(0.05, function() if QF:IsShown() then pfeilDrehen() end end)
    C_Timer.NewTicker(1, function() pfeilZiel(aktiveQuest()) end)
end
local function entfernung(id)
    local m
    if C_Navigation and ruf(C_SuperTrack.GetSuperTrackedQuestID) == id then
        m = ruf(C_Navigation.GetDistance)
        if m and m <= 0 then m = nil end
    end
    if not m then
        local d, da = ruf(C_QuestLog.GetDistanceSqToQuest, id)
        if d and da and d > 0 then m = math.sqrt(d) end
    end
    m = m or ueberKarte(id)
    if not m then return end
    if m < 15 then return "|cff40ff40Du bist am Ziel|r" end
    m = m >= 100 and math.floor(m / 10 + 0.5) * 10 or math.floor(m / 5 + 0.5) * 5
    return "noch |cffffffff" .. m .. " Meter|r"
end
local function ort(id)
    local karte = GetQuestUiMapID and ruf(GetQuestUiMapID, id)
    local info = karte and karte ~= 0 and ruf(C_Map.GetMapInfo, karte)
    return info and info.name
end

-- knapp: 0 = normal, 1 = breiter und Zahlen in derselben Zeile, 2 = zusaetzlich ohne Gegenstandszeilen (Knoepfe daneben bleiben)
local knapp, breite, BREIT = 0, BREITE, 345
local kleiner = 0   -- um so viel ist die Schrift gerade verkleinert, damit das Fenster ueber den Chat passt
local function zielMeter()   -- Entfernung zum selbst gewaehlten Ziel, nil auf einem anderen Kontinent
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    local ich2 = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    local k, x, y = zielpunkt()
    local h, w
    if ich2 then h, w = ruf(C_Map.GetWorldPosFromMapPos, karte, ich2) end
    if w and x and h == k then return math.sqrt((x - w.x) ^ 2 + (y - w.y) ^ 2) end
end
local function kartenName(k) local i = ruf(C_Map.GetMapInfo, k); return i and i.name end
local function baueKern()
    local t = {}
    local function neu(text, groesse, einzug, luft) t[#t + 1] = { text, groesse, einzug or 0, luft or 3 } end
    local id = aktiveQuest()
    local g = db.schrift - kleiner
    if cdb.ziel then
        local z, m = cdb.ziel, zielMeter()
        local etage = QF.EtageZeile
        local oben = etage and etage(z, false, g + 3) or QF.HoeheZeile and QF.HoeheZeile(z, m, g + 3)   -- "oben im Gebaeude" oder "es liegt hoeher" mit kleinem Pfeil, nichts bei ebener Erde
        neu("|cffffd100" .. z.name .. "|r", g + 2)
        neu("|cff80c8ff" .. (kartenName(z.k) or "") .. "|r", g - 1)
        if z.fort then neu("|cffff8040Standort gerade nicht bekannt, der Pfeil zeigt zur letzten Stelle|r", g) end
        if m and m < 15 then neu(z.guid and (z.fort and "|cff40ff40Hier war " .. z.name .. " zuletzt|r" or "|cff40ff40Du bist bei " .. z.name .. "|r") or "|cff40ff40" .. (etage and etage(z, true, g + 3) or "Du bist am Ziel") .. "|r", g + 1)
        elseif m then neu("|cff80c8ffnoch |cffffffff" .. (m >= 100 and math.floor(m / 10 + 0.5) * 10 or math.floor(m / 5 + 0.5) * 5) .. " Meter|r" .. (oben and "|cffffffff, " .. oben .. "|r" or ""), g + 1)
        else neu("|cffff8040Auf einem anderen Kontinent|r", g) end
        if z.titel and z.titel ~= "" then neu(z.titel .. (z.zusatz and z.zusatz ~= "" and ", " .. z.zusatz or ""), g, 0, 6) end
        return t
    end
    if not id then
        neu("|cffffd100Keine Quest markiert|r", g + 1)
        neu("Klick oben auf das Buch oder wähle eine Quest auf der Karte (Taste M).", g)
        return t
    end
    local mehr = QF.MehrZeilen and QF.MehrZeilen(g, entfernung(id)); if mehr then return mehr end   -- mehrere Quests zugleich, nur wenn eingeschaltet
    local s = eigenerStand(id)
    neu("|cffffd100" .. (ruf(C_QuestLog.GetTitleForQuestID, id) or "Quest") .. "|r", g + 2)
    local zu = QF.ZusammenZeile and QF.ZusammenZeile(id); if zu then neu(zu, g - 1) end   -- "zusammen mit ...", nur wenn beide dasselbe Ziel haben
    local o, e = ort(id), entfernung(id)
    if o then neu("|cff80c8ff" .. o .. "|r", g - 1) end
    if e then neu("|cff80c8ff" .. e .. "|r", g + 1) end
    local leute = mitglieder()
    if dingQuest == id and knapp < 2 then
        for i, g2 in ipairs(dingListe) do
            neu("|T" .. g2.bild .. ":0|t |cffff9933" .. (s.status == 2 and "Denk daran: " or "Benutzen: ") .. (g2.name or "Gegenstand")
                .. "|r" .. (i == 1 and dingTaste and " |cffffffff[" .. dingTaste .. "]|r" or ""), g, 0, 6)
        end
    end
    if s.status == 2 then
        neu(HAKEN .. "|cff40ff40Alles erledigt, jetzt abgeben!|r", g, 0, 6)
    end
    for i, z in ipairs(s.ziele) do
        local ruf = (MichikusaKern or {}).ruf and MichikusaKern.ruf.zeilen(id, i, z, leute, standVon, knapp, breite - 40, g)
        if ruf then for _, x in ipairs(ruf) do neu(x[1], x[2], x[3], x[4]); t[#t].balken, t[#t].vorn = x.balken, x.vorn end else
        local voll = z.fertig or (z[2] > 0 and z[1] >= z[2])
        local kopf = (voll and HAKEN or "|cffffd100•|r ") .. (voll and "|cff9d9d9d" or "|cffffffff")
        if knapp == 0 then neu(kopf .. z.text .. "|r", g, 0, 6) end
        local teile = {}
        if z[2] > 0 then teile[1] = (knapp == 0 and "Du " or "") .. zahl(z[1], z[2]) end
        for _, m in ipairs(leute) do
            local p = standVon(m, id)
            local pz = p and p.ziele[i]
            if p and p.status >= 2 then teile[#teile + 1] = m.name .. " |cff40ff40fertig|r"
            elseif pz and pz[2] > 0 then teile[#teile + 1] = m.name .. " " .. zahl(pz[1], pz[2]) end
        end
        if knapp > 0 then neu(kopf .. z.text:gsub(" getötet$", "") .. "|r  " .. table.concat(teile, "  "), g, 0, 3)
        elseif #teile > 0 then neu(table.concat(teile, "   "), g, 14, 1) end end
    end
    if #s.ziele == 0 and s.status ~= 2 then
        local idx = ruf(C_QuestLog.GetLogIndexForQuestID, id)
        local _, ziel = ruf(GetQuestLogQuestText, idx)
        neu(ziel and ziel ~= "" and ziel or "Folge der Markierung auf der Karte.", g, 0, 6)
    end
    for _, m in ipairs(leute) do
        local p = standVon(m, id)
        if p and p.status == 0 then
            neu("|cffff8040" .. m.name .. (p.grund == "nicht" and " kann diese Quest nicht annehmen." or GRUND[p.grund or ""] or p.unsicher and " hat sie gerade nicht im Questbuch." or " hat diese Quest nicht.") .. "|r", g - 1, 0, 6)
        elseif p and p.status == 3 then neu("|cff9d9d9d" .. m.name .. " hat sie schon abgegeben.|r", g - 1, 0, 6)
        elseif p and p.status == 2 and #s.ziele == 0 then neu(m.name .. " |cff40ff40fertig|r", g - 1, 0, 6)
        elseif p and p.ohneZahl then neu("|cff9d9d9d" .. m.name .. " hat die Quest, den Stand verrät das Spiel nicht.|r", g - 1, 0, 6)
        elseif not p then neu("|cff9d9d9d" .. m.name .. ": noch kein Stand|r", g - 1, 0, 6) end
    end
    return t
end

local function baue()   -- dazu, was unabhaengig von Ziel und markierter Quest dabeisteht: die angehakten Quests und die Vorbereitung auf einen Dungeon
    local t = baueKern(); local g = db.schrift - kleiner
    if cdb.ziel and QF.MehrZeilen then for i, z in ipairs(QF.MehrZeilen(g) or {}) do if i == 1 then z[4] = 10 end t[#t + 1] = z end end
    if QF.VorZeilen then for i, z in ipairs(QF.VorZeilen(g) or {}) do if i == 1 then z[4] = 10 end t[#t + 1] = z end end
    return t
end

-- Knopf mit Buch und Zahl, dazu die aufklappbare Liste aller Quests ----------
local ZEILEN, knopf, feld = 16, nil, nil
local zeichne
local function alleQuests()
    local l, n, kopf = {}, 0, nil
    for i = 1, (ruf(C_QuestLog.GetNumQuestLogEntries) or 0) do
        local q = ruf(C_QuestLog.GetInfo, i)
        if q and not geheim(q.title, q.questID) then
            if q.isHeader then kopf = q.title
            elseif not q.isHidden and q.questID and q.questID ~= 0 then
                if kopf then l[#l + 1] = { kopf = kopf }; kopf = nil end
                n = n + 1
                l[#l + 1] = { id = q.questID, titel = q.title or "?", stufe = q.level or 0, fertig = ruf(C_QuestLog.IsComplete, q.questID) }
            end
        end
    end
    return l, n
end
local function hoechstens() return ruf(C_QuestLog.GetMaxNumQuestsCanAccept) or 40 end

local alleKnopf, keineKnopf   -- die zwei Knoepfe ueber der Liste
local function zeichneFeld()
    if not (feld and feld:IsShown()) then return end
    local l = alleQuests()
    local aktiv, hoch = aktiveQuest(), db.schrift + 7
    feld.ab = math.max(0, math.min(feld.ab or 0, #l - ZEILEN))
    local M = type(QF.Mehr) == "table" and QF.Mehr.an() and QF.Mehr or nil   -- mehrere Quests zugleich: Haekchen vor jeder Quest, oben zwei Knoepfe (31.12.2026)
    local kopfH = M and #l > 0 and 28 or 0
    if M and not alleKnopf then
        local function knopf2(name, text, x, b2, tu, tipp)
            local b = CreateFrame("Button", name, feld, "BackdropTemplate"); b:SetSize(b2, 22); b:SetPoint("TOPLEFT", x, -8)
            b:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
            b:SetBackdropColor(0.25, 0.18, 0.05, 0.9); b:SetBackdropBorderColor(0.9, 0.7, 0.2, 0.9); b.text = b:CreateFontString(nil, "OVERLAY"); b.text:SetFont(STANDARD_TEXT_FONT, 12, ""); b.text:SetPoint("CENTER"); b.text:SetText("|cffffd100" .. text .. "|r"); b:SetScript("OnClick", tu)
            b:SetScript("OnEnter", function() GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:AddLine(text, 1, 0.82, 0); GameTooltip:AddLine(tipp, 1, 1, 1, true); GameTooltip:Show() end); b:SetScript("OnLeave", function() GameTooltip:Hide() end); return b
        end
        alleKnopf = knopf2("QuestFensterAlleHier", "Alle in diesem Gebiet", 10, 176, function() QF.Mehr.alleHier() end, "Hakt alle offenen Quests in deinem Gebiet an, die nächste zuerst. Die Nummern stehen auch auf der Karte.")
        keineKnopf = knopf2("QuestFensterKeine", "Haken weg", 192, 108, function() QF.Mehr.leeren() end, "Wieder nur eine Quest verfolgen.")
    end
    if alleKnopf then alleKnopf:SetShown(kopfH > 0); keineKnopf:SetShown(kopfH > 0 and M.gewaehlt() > 0) end
    for i = 1, ZEILEN do
        local z, b = l[i + feld.ab], feld.zeilen[i]
        b:SetHeight(hoch); b:ClearAllPoints()
        b:SetPoint("TOPLEFT", feld, "TOPLEFT", 10, -10 - kopfH - (i - 1) * hoch); b:SetWidth(290)
        local mitH = M ~= nil and z ~= nil and z.id ~= nil
        b.text:SetPoint("LEFT", mitH and 20 or 0, 0)
        if mitH then
            if not b.haken then
                local h = CreateFrame("Button", nil, b); b.haken = h; h:SetSize(20, 20); h:SetPoint("LEFT", -2, 0)
                h.kasten = h:CreateTexture(nil, "ARTWORK"); h.kasten:SetAllPoints(); h.kasten:SetTexture("Interface\\Buttons\\UI-CheckBox-Up"); h.nr = h:CreateFontString(nil, "OVERLAY"); h.nr:SetPoint("CENTER", 0, 0)
                h:SetScript("OnClick", function() if b.id then QF.Mehr.haekchen(b.id) end end)
                h:SetScript("OnEnter", function() GameTooltip:SetOwner(h, "ANCHOR_LEFT"); GameTooltip:AddLine(QF.Mehr.dabei(b.id) and "Haken weg" or "Mit verfolgen", 1, 0.82, 0); GameTooltip:AddLine("Angehakte Quests stehen zusammen im Fenster, jede mit eigener Nummer.", 1, 1, 1, true); GameTooltip:Show() end)
                h:SetScript("OnLeave", function() GameTooltip:Hide() end)
            end
            local nr = M.dabei(z.id) and M.nummer(z.id); b.haken.nr:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE"); b.haken.nr:SetText(nr and "|cff" .. M.FARBE[nr] .. nr .. "|r" or "")
        end
        if b.haken then b.haken:SetShown(mitH) end
        b.id = z and z.id
        if z then
            b.text:SetFont(STANDARD_TEXT_FONT, db.schrift, "")
            if z.kopf then b.text:SetText("|cff80c8ff" .. z.kopf .. "|r")
            else
                local farbe = z.id == aktiv and "|cffffd100" or z.fertig and "|cff40ff40" or "|cffffffff"
                b.text:SetText((mitH and "" or "  ") .. (z.fertig and HAKEN or "") .. farbe .. "[" .. z.stufe .. "] " .. z.titel .. "|r")
            end
            b:Show()
        else b:Hide() end
    end
    feld:SetSize(310, math.min(ZEILEN, math.max(1, #l)) * hoch + 20 + kopfH)
end
local function waehle(id)
    if not id then return end
    if QF.MehrKlick and QF.MehrKlick(id) then return end   -- Umschalt-Klick nimmt sie dazu, nur wenn eingeschaltet
    if cdb.ziel then QF.ZielLoeschen() end
    cdb.quest = id
    pcall(C_SuperTrack.SetSuperTrackedQuestID, id)   -- setzt auch den Pfeil an der Minikarte
    feld:Hide(); plane()
end
QF.AlleQuests, QF.QuestWaehlen, QF.AktiveQuest = alleQuests, waehle, aktiveQuest   -- fuer Questkarte.lua und Karte.lua
function QF.QuestZiele(id) return eigenerStand(id).ziele end
function QF.QuestStatus(id) return eigenerStand(id).status end   -- 0 nicht im Questbuch, 1 laeuft, 2 abgeben, 3 schon gemacht
function QF.CharDaten() return cdb end
function QF.Zeichne() zeichne() end
-- Wegbeschreibung (kleines M oben rechts am Fenster) ----------------------------
local weg
local RICHTUNG = { "Norden", "Nordosten", "Osten", "Südosten", "Süden", "Südwesten", "Westen", "Nordwesten" }
local function himmel(nord, west)   -- Weltkoordinaten: x = Norden, y = Westen
    local w = math.atan2 and math.atan2(-west, nord) or math.atan(-west, nord)
    return RICHTUNG[math.floor(w / (math.pi / 4) + 0.5) % 8 + 1]
end
local function gebietBei(karte, x, y)   -- Name des (schon erkundeten) Orts an einem Kartenpunkt
    if not (C_MapExplorationInfo and C_MapExplorationInfo.GetExploredAreaIDsAtPosition and C_Map.GetAreaInfo) then return end
    local l = ruf(C_MapExplorationInfo.GetExploredAreaIDsAtPosition, karte, CreateVector2D(x, y))
    return l and l[1] and ruf(C_Map.GetAreaInfo, l[1])
end
local function questPunkt(id, karte)
    for _, q in ipairs(karte and ruf(C_QuestLog.GetQuestsOnMap, karte) or {}) do
        if q.questID == id and q.x and q.y then return q.x, q.y end
    end
end
local function dauer(m)
    local s = m / ((IsMounted and ruf(IsMounted)) and 11.2 or 7)
    return s < 60 and "unter 1 Minute" or "etwa " .. math.floor(s / 60 + 0.5) .. (s < 90 and " Minute" or " Minuten")
end
-- Geschriebene Wege (Wege.lua): Schritte zu einem Punkt oder von einem Gebiet ins naechste
local wege
local function alleWege()
    if wege then return wege end
    wege = {}
    local seite = (ruf(UnitFactionGroup, "player") or ""):sub(1, 1)
    local fremd = seite == "A" and "Horde: " or "Allianz: "
    local meine = seite == "A" and "Allianz: " or "Horde: "
    for _, zeile in ipairs(QuestFensterWegtexte or {}) do
        local kopf, rest = zeile:match("^([^;]+);(.+)$")
        local k, x, y, s, art, unsicher, titel = (kopf or ""):match("^(%d+)|([%d.]+)|([%d.]+)|(%a)|(%a+)|(%d)|(.+)$")
        if k and (s == "N" or s == seite) then
            local w = { k = tonumber(k), x = tonumber(x), y = tonumber(y), art = art, unsicher = unsicher == "1", titel = titel, reise = art == "uebergang" or art == "reise", schritte = {} }
            for t in rest:gmatch("[^;]+") do
                local text, sk, sx, sy = t:match("^(.-)|(%d+)|([%d.]+)|([%d.]+)$")
                text = text or t
                if text:sub(1, #fremd) ~= fremd then
                    if text:sub(1, #meine) == meine then text = text:sub(#meine + 1) end
                    w.schritte[#w.schritte + 1] = { text, tonumber(sk), tonumber(sx), tonumber(sy) }
                end
            end
            wege[#wege + 1] = w
        end
    end
    return wege
end
local function schritte(w, kopf)
    local t = { "|cffffd100" .. kopf .. "|r" }
    for i, s in ipairs(w.schritte) do
        t[#t + 1] = i .. ". |cffffffff" .. s[1] .. "|r" .. (s[2] and (" |cff9d9d9d(%s%d, %d)|r"):format(s[2] ~= w.k and kartenName(s[2]) and kartenName(s[2]) .. " " or "", math.floor(s[3] + 0.5), math.floor(s[4] + 0.5)) or "")
    end
    if w.unsicher then t[#t + 1] = "|cff9d9d9dDie genaue Stelle ist noch nicht im Spiel geprüft.|r" end
    return table.concat(t, "\n")
end
function QF.WegZu(k, x, y, name, eigen)   -- geschriebener Weg zu diesem Punkt: gleicher Name, sonst dicht daneben
    local best, weit
    for _, w in ipairs(alleWege()) do
        if w.k == k then
            if name and w.titel == name then return schritte(w, "So kommst du hin:") end
            local d = x and not w.reise and math.sqrt((w.x - x * 100) ^ 2 + (w.y - y * 100) ^ 2)
            if d and d <= (eigen and 0.4 or 1) and (not weit or d < weit) then best, weit = w, d end
        end
    end
    return best and schritte(best, "So kommst du hin (" .. best.titel .. "):")
end
function QF.WegNach(von, nach)   -- von einem Gebiet ins Nachbargebiet: erst zu Fuss, dann Schiff und Zeppelin; sonst der Gegenweg als Punkt
    local hin, her
    for _, w in ipairs(alleWege()) do
        if w.reise then
            for _, s in ipairs(w.schritte) do
                if w.k == von and s[2] == nach and (not hin or hin.art == "reise" and w.art == "uebergang") then hin = w end
                if w.k == nach and s[2] == von and w.art == "uebergang" then her = her or { w, s } end
            end
        end
    end
    if hin then return schritte(hin, "Weg dorthin: " .. hin.titel) end
    if her then return ("|cffffd100Weg dorthin:|r Der Übergang liegt hier im Gebiet bei |cffffffff%d, %d|r."):format(math.floor(her[2][3] + 0.5), math.floor(her[2][4] + 0.5)) end
end
local function wegText(id)
    local z = {}
    local function neu(t) z[#z + 1] = t end
    local eigen = cdb.ziel
    local fertig = eigen and true or ruf(C_QuestLog.IsComplete, id)
    neu(eigen and "|cffffd100Zum Ziel: " .. eigen.name .. "|r" or "|cffffd100" .. (fertig and "Zur Abgabe: " or "Zum Ziel: ") .. (ruf(C_QuestLog.GetTitleForQuestID, id) or "Quest") .. "|r")
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    local zielKarte = eigen and eigen.k or GetQuestUiMapID and ruf(GetQuestUiMapID, id)
    if not zielKarte or zielKarte == 0 then zielKarte = karte end
    local ich2 = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    local zx, zy
    if eigen then zx, zy = eigen.x, eigen.y else zx, zy = questPunkt(id, zielKarte) end
    local gebiet = eigen and kartenName(eigen.k) or ort(id)
    local zielOrt = zx and gebietBei(zielKarte, zx, zy)
    if zx then
        neu(("Ziel: |cff80c8ff%s%s|r bei %d, %d"):format(gebiet or "", zielOrt and ", " .. zielOrt or "", math.floor(zx * 100 + 0.5), math.floor(zy * 100 + 0.5)))
    elseif gebiet then neu("Ziel: |cff80c8ff" .. gebiet .. "|r") end
    if zx and karte == zielKarte then local w = QF.WegZu(zielKarte, zx, zy, eigen and eigen.name, eigen and true); if w then neu(w) end end
    local wt = not eigen and C_QuestLog.GetNextWaypointText and ruf(C_QuestLog.GetNextWaypointText, id)
    if wt and wt ~= "" then neu("Als Nächstes: |cffffffff" .. wt .. "|r") end
    local hier, wo, kz, x, y
    if ich2 and CreateVector2D then hier, wo = ruf(C_Map.GetWorldPosFromMapPos, karte, ich2) end
    kz, x, y = zielpunkt(id)
    if wo and x and hier == kz then
        local dx, dy = x - wo.x, y - wo.y
        local m = math.sqrt(dx * dx + dy * dy)
        if m < 15 then local et = eigen and QF.EtageZeile and QF.EtageZeile(eigen, true, 16); neu("|cff40ff40" .. (et or "Du bist schon da.") .. "|r")
        else
            if ziel.rest then neu(("|cff40ff40Bekannter Weg:|r Folge dem Pfeil, |cffffffff%d Meter|r auf Wegen, die du schon gelaufen bist (%s)."):format(math.floor(ziel.rest / 10 + 0.5) * 10, dauer(ziel.rest))) end
            neu((ziel.rest and "Luftlinie: |cffffffff%s|r, |cffffffff%d Meter|r (%s)." or "Geh nach |cffffffff%s|r, noch |cffffffff%d Meter|r (%s)."):format(himmel(dx, dy), math.floor(m / 10 + 0.5) * 10, dauer(m)))
            local lang, strasse = nil, nil
            if QF.Route and not ziel.rest then QF.RouteRechnen(); lang, strasse = QF.Route() end
            if lang and lang > m * 1.05 then neu(("%s |cffffffff%d Meter|r (%s). Die gelbe Linie auf der Karte zeigt den Weg."):format(strasse and "Auf der Straße etwa" or "Über die Gebietsgrenzen etwa", math.floor(lang / 50 + 0.5) * 50, dauer(lang))) end
            -- Orte auf der Luftlinie, nur wenn Ziel und Figur auf derselben Karte liegen
            local ax, ay
            if eigen then if karte == eigen.k then ax, ay = eigen.x, eigen.y end else ax, ay = questPunkt(id, karte) end
            if ax then
                local da, orte = {}, {}
                local start = gebietBei(karte, ich2.x, ich2.y)
                if start then da[start] = true end
                if zielOrt then da[zielOrt] = true end
                for i = 1, 11 do
                    local n = gebietBei(karte, ich2.x + (ax - ich2.x) * i / 12, ich2.y + (ay - ich2.y) * i / 12)
                    if n and not da[n] then da[n] = true; orte[#orte + 1] = n end
                end
                if start and start ~= zielOrt then neu("Du startest hier: " .. start) end
                if #orte > 0 then neu("Unterwegs: " .. table.concat(orte, ", ")) end
            end
        end
    elseif karte ~= zielKarte then neu("Das Ziel liegt in einem anderen Gebiet. Reise zuerst nach |cff80c8ff" .. (gebiet or "dort") .. "|r.")
    else neu("Das Spiel nennt für diese Quest keinen genauen Punkt.") end
    if karte and karte ~= zielKarte then
        local w = QF.WegNach(karte, zielKarte) or zx and QF.WegZu(zielKarte, zx, zy, eigen and eigen.name, eigen and true)
        if w then neu(w) end
    end
    -- naechster Flugpunkt am Ziel
    if zx and C_TaxiMap and C_TaxiMap.GetTaxiNodesForMap then
        local seite = ruf(UnitFactionGroup, "player")
        local gut = Enum and Enum.FlightPathFaction and Enum.FlightPathFaction[seite or ""]
        local best, weit
        for _, n in ipairs(ruf(C_TaxiMap.GetTaxiNodesForMap, zielKarte) or {}) do
            if n.position and n.name and (not gut or not n.faction or n.faction == 0 or n.faction == gut) then
                local _, a = ruf(C_Map.GetWorldPosFromMapPos, zielKarte, n.position)
                local _, b = ruf(C_Map.GetWorldPosFromMapPos, zielKarte, CreateVector2D(zx, zy))
                local d = a and b and math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2)
                if d and (not weit or d < weit) then best, weit = n, d end
            end
        end
        if best then   -- gruen = hast du schon, rot = fehlt dir noch; die Angabe des Spiels dazu stimmt nicht, darum aus Flug.lua
            local kennt, nah
            local _, a = ruf(C_Map.GetWorldPosFromMapPos, zielKarte, best.position)
            for _, o in ipairs(QF.Orte and QF.FlugKennt and QF.Orte("flug") or {}) do
                local _, b = ruf(C_Map.GetWorldPosFromMapPos, o.k, CreateVector2D(o.x, o.y))
                local d = a and b and math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2)
                if d and d < 150 and (not nah or d < nah) then nah = d; kennt = QF.FlugKennt(o.k, o.name) end
            end
            neu(("Nächster Flugpunkt am Ziel: %s%s|r (%d Meter)%s"):format(kennt == true and "|cff40ff40" or kennt == false and "|cffff4040" or "|cffffffff", (best.name:gsub(",.*", "")), math.floor(weit / 10 + 0.5) * 10,
                kennt == true and ", |cff40ff40hast du schon|r" or kennt == false and ", |cffff4040fehlt dir noch|r" or "|cff9d9d9d. Ob du ihn hast, weiß ich nach dem nächsten Blick auf eine Flugkarte.|r"))
        end
    end
    local beschr = not eigen and ruf(GetQuestLogQuestText, (ruf(C_QuestLog.GetLogIndexForQuestID, id)))
    if beschr and beschr ~= "" and not fertig then neu("|cffffd100Das sagt der Questgeber:|r\n|cffd0d0d0" .. beschr .. "|r") end
    return z
end
local function zeichneWeg()
    if not (weg and weg:IsShown()) then return end
    local id = aktiveQuest()
    weg.text:SetFont(STANDARD_TEXT_FONT, db.schrift, "")
    weg.text:SetText((id or cdb.ziel) and table.concat(wegText(id), "\n\n") or "Markiere zuerst eine Quest: oben auf das Buch klicken oder auf der Karte (Taste M).")
    weg:SetHeight(weg.text:GetStringHeight() + 58)
end
function QF.ZeigeWeg() if weg then weg:Show(); zeichneWeg() end end
QF.WegAuffrischen = zeichneWeg   -- wenn der Weg fertig gerechnet ist
local function baueWeg()
    weg = CreateFrame("Frame", "QuestFensterWeg", QF, "BackdropTemplate")
    weg:SetPoint("TOPLEFT", QF, "TOPRIGHT", 52, 0); weg:SetWidth(330); weg:SetFrameStrata("HIGH"); weg:SetClampedToScreen(true)
    weg:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    weg:SetBackdropColor(0.04, 0.05, 0.10, 0.94); weg:SetBackdropBorderColor(0.9, 0.7, 0.2, 0.9); weg:EnableMouse(true)
    weg.text = weg:CreateFontString(nil, "OVERLAY"); weg.text:SetPoint("TOPLEFT", 14, -14); weg.text:SetWidth(302)
    weg.text:SetJustifyH("LEFT"); weg.text:SetWordWrap(true)
    weg.karte = CreateFrame("Button", nil, weg); weg.karte:SetSize(302, 22); weg.karte:SetPoint("BOTTOMLEFT", 14, 10)
    weg.karte.text = weg.karte:CreateFontString(nil, "OVERLAY"); weg.karte.text:SetPoint("LEFT")
    weg.karte.text:SetFont(STANDARD_TEXT_FONT, 13, ""); weg.karte.text:SetText("|cffffd100Auf der Karte zeigen|r")
    weg.karte:SetScript("OnClick", function()
        if InCombatLockdown() then print("|cffffd100Quest-Fenster:|r Die Karte öffnet sich erst nach dem Kampf.") return end
        local id = aktiveQuest()
        local m = cdb.ziel and cdb.ziel.k or id and GetQuestUiMapID and ruf(GetQuestUiMapID, id)
        if m and m ~= 0 and C_Map.OpenWorldMap then pcall(C_Map.OpenWorldMap, m) elseif ToggleWorldMap then pcall(ToggleWorldMap) end
    end)
    weg:Hide()
    if UISpecialFrames then table.insert(UISpecialFrames, "QuestFensterWeg") end   -- ESC schliesst
    local m = CreateFrame("Button", "QuestFensterM", QF, "BackdropTemplate")
    m:SetSize(20, 20); m:SetPoint("TOPRIGHT", QF, "TOPRIGHT", -7, -7); m:SetFrameLevel(QF:GetFrameLevel() + 10)
    m:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 8, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    m:SetBackdropColor(0.25, 0.18, 0.05, 0.95); m:SetBackdropBorderColor(0.9, 0.7, 0.2, 1)
    m.text = m:CreateFontString(nil, "OVERLAY"); m.text:SetPoint("CENTER", 0, 0); m.text:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE"); m.text:SetText("|cffffd100M|r")
    m:SetScript("OnClick", function() weg:SetShown(not weg:IsShown()); feld:Hide(); if QuestFensterText then QuestFensterText:Hide() end zeichneWeg() end)
    m:SetScript("OnEnter", function()
        GameTooltip:SetOwner(m, "ANCHOR_RIGHT"); GameTooltip:AddLine("Wegbeschreibung zur Quest", 1, 0.82, 0); GameTooltip:Show()
    end)
    m:SetScript("OnLeave", function() GameTooltip:Hide() end)
    C_Timer.NewTicker(1, zeichneWeg)
end
local function baueKnopf()
    knopf = CreateFrame("Button", nil, QF)
    knopf:SetPoint("TOPLEFT", QF, "TOPLEFT", 10, -8); knopf:SetSize(BREITE - 46, 20)
    knopf.bild = knopf:CreateTexture(nil, "ARTWORK")
    knopf.bild:SetTexture("Interface\\Icons\\INV_Misc_Book_09"); knopf.bild:SetSize(18, 18); knopf.bild:SetPoint("LEFT")
    knopf.text = knopf:CreateFontString(nil, "OVERLAY"); knopf.text:SetPoint("LEFT", knopf.bild, "RIGHT", 6, 0)
    knopf:SetScript("OnClick", function() feld:SetShown(not feld:IsShown()); weg:Hide(); if QuestFensterText then QuestFensterText:Hide() end feld.ab = 0; zeichneFeld() end)
    knopf:SetScript("OnEnter", function()
        knopf.text:SetAlpha(0.6)
        GameTooltip:SetOwner(knopf, "ANCHOR_TOPLEFT"); GameTooltip:AddLine(feld:IsShown() and "Liste zuklappen" or "Alle deine Quests zeigen", 1, 0.82, 0); GameTooltip:Show()
    end)
    knopf:SetScript("OnLeave", function() knopf.text:SetAlpha(1); GameTooltip:Hide() end)
    feld = CreateFrame("Frame", "QuestFensterListe", QF, "BackdropTemplate")
    feld:SetPoint("TOPLEFT", QF, "TOPRIGHT", 4, 0); feld:SetFrameStrata("HIGH"); feld:SetClampedToScreen(true)
    feld:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    feld:SetBackdropColor(0.04, 0.05, 0.10, 0.94); feld:EnableMouse(true); feld:EnableMouseWheel(true)
    feld:SetScript("OnMouseWheel", function(_, d) feld.ab = (feld.ab or 0) - d * 3; zeichneFeld() end)
    feld.zeilen = {}
    for i = 1, ZEILEN do
        local b = CreateFrame("Button", nil, feld); b.haken = false
        b.text = b:CreateFontString(nil, "OVERLAY"); b.text:SetPoint("LEFT"); b.text:SetPoint("RIGHT")
        b.text:SetJustifyH("LEFT"); b.text:SetWordWrap(false)
        b:SetScript("OnClick", function() waehle(b.id) end)
        b:SetScript("OnEnter", function()
            if not b.id then return end
            b.text:SetAlpha(0.6)
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            GameTooltip:AddLine(ruf(C_QuestLog.GetTitleForQuestID, b.id) or "Quest", 1, 0.82, 0)
            for _, z in ipairs(eigenerStand(b.id).ziele) do
                GameTooltip:AddLine(z.text .. (z[2] > 0 and (": " .. z[1] .. "/" .. z[2]) or ""), 1, 1, 1, true)
            end
            GameTooltip:AddLine("|cffffd166Klick:|r links verfolgen", 1, 1, 1)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() b.text:SetAlpha(1); GameTooltip:Hide() end)
        feld.zeilen[i] = b
    end
    feld:Hide()
    if UISpecialFrames then table.insert(UISpecialFrames, "QuestFensterListe") end   -- ESC schliesst
    baueWeg()
end

-- Quest mit der Gruppe teilen --------------------------------------------------
local teilen, geteiltBis = nil, 0
local function teilbar(id)
    if C_QuestLog.IsPushableQuest then return ruf(C_QuestLog.IsPushableQuest, id) == true end
    return QuestLogPushQuest ~= nil
end
local function schicke(id)   -- eine Quest mit der Gruppe teilen, die eigene Auswahl im Questbuch bleibt
    local vorher = ruf(C_QuestLog.GetSelectedQuest)
    if C_QuestLog.SetSelectedQuest then pcall(C_QuestLog.SetSelectedQuest, id)
    elseif SelectQuestLogEntry then pcall(SelectQuestLogEntry, (ruf(C_QuestLog.GetLogIndexForQuestID, id))) end
    geteiltId, geteiltAn = id, GetTime()
    local ok = pcall(QuestLogPushQuest)
    if vorher and vorher ~= 0 and C_QuestLog.SetSelectedQuest then pcall(C_QuestLog.SetSelectedQuest, vorher) end
    return ok
end
-- Fuer Dungeon.lua: mehrere Quests eines Dungeons teilen
QF.Teilbar, QF.TeileQuest, QF.KartenName = teilbar, schicke, kartenName
function QF.QuestZahl() local _, n = alleQuests(); return n end
function QF.FrageGruppe(id)   -- Stand der Mitspieler holen (nur wer das Quest-Fenster hat, antwortet)
    if ich() then gefragt[id] = true; sende("R|" .. ich() .. "|" .. id) end
end
function QF.FehltJemandem(id)   -- false nur, wenn von allen bekannt ist, dass sie die Quest haben oder hatten
    local l = mitglieder()
    if #l == 0 then return true end
    for _, m in ipairs(l) do
        local p = standVon(m, id)
        if not p or fehlt(p) then return true end
    end
    return false
end
local function teile()
    if cdb.ziel then QF.ZielLoeschen() return end
    local id = aktiveQuest()
    if not (id and IsInGroup()) then return end
    if InCombatLockdown() then print("|cffffd100Quest-Fenster:|r Teilen geht erst nach dem Kampf.") return end
    if not teilbar(id) then print("|cffffd100Quest-Fenster:|r Diese Quest lässt sich nicht teilen.") return end
    if schicke(id) then geteiltBis = GetTime() + 3 end
    C_Timer.After(6, function() frageAlt = nil; plane() end)   -- Stand der Gruppe neu holen
    zeichne()
end
local function baueTeilen()
    teilen = CreateFrame("Button", "QuestFensterTeilen", QF, "BackdropTemplate")
    teilen:SetHeight(24)
    teilen:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    teilen:SetBackdropColor(0.25, 0.18, 0.05, 0.9); teilen:SetBackdropBorderColor(0.9, 0.7, 0.2, 0.9)
    teilen.text = teilen:CreateFontString(nil, "OVERLAY"); teilen.text:SetPoint("CENTER")
    teilen:SetScript("OnClick", teile)
    teilen:SetScript("OnEnter", function() teilen:SetBackdropColor(0.45, 0.32, 0.08, 0.95) end)
    teilen:SetScript("OnLeave", function() teilen:SetBackdropColor(0.25, 0.18, 0.05, 0.9) end)
    local b = CreateFrame("Button", "QuestFensterZielTeilen", QF, "BackdropTemplate"); teilen.ziel = b   -- links daneben, nur bei einem Ziel und in der Gruppe
    b:SetHeight(24); b:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    b:SetBackdropColor(0.25, 0.18, 0.05, 0.9); b:SetBackdropBorderColor(0.9, 0.7, 0.2, 0.9)
    b.text = b:CreateFontString(nil, "OVERLAY"); b.text:SetPoint("CENTER")
    b:SetScript("OnClick", function() if not cdb.ziel then if QF.TeileQuestZiel then QF.TeileQuestZiel(aktiveQuest()) end elseif QF.TeileZiel then QF.TeileZiel() end zeichne() end)
    b:SetScript("OnEnter", function() b:SetBackdropColor(0.45, 0.32, 0.08, 0.95) end); b:SetScript("OnLeave", function() b:SetBackdropColor(0.25, 0.18, 0.05, 0.9) end)
    b:Hide()
end
local function zeichneTeilen(y)   -- unterste Zeile, nur in einer Gruppe; liefert die neue Unterkante
    local id = aktiveQuest()
    if not teilen then baueTeilen() end
    teilen.ziel:Hide()
    if not cdb.ziel and not (id and IsInGroup()) then teilen:Hide() return y end
    local ohne = {}
    local alle, viele = true, 0
    for _, m in ipairs(cdb.ziel and {} or mitglieder()) do
        local p = standVon(m, id)
        viele = viele + 1
        if fehlt(p) then ohne[#ohne + 1] = m.name end
        if not p or fehlt(p) then alle = false end   -- unbekannt zaehlt nicht als "hat sie"
    end
    local function zielKnopf(links, b2)
        local b = teilen.ziel; b.text:SetFont(STANDARD_TEXT_FONT, math.max(10, db.schrift - kleiner), ""); b.text:SetText(QF.ZielGeteilt and QF.ZielGeteilt() and "|cff40ff40Ziel geteilt|r" or "|cffffd100Ziel teilen|r")
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", QF, "TOPLEFT", links, y - 8); b:SetWidth(b2); b:Show()
    end
    if not cdb.ziel and viele > 0 and alle and GetTime() >= geteiltBis then teilen:Hide(); zielKnopf(10, breite - 20) return y - 8 - 24 end   -- alle haben sie schon: dann laesst sich noch das Ziel teilen
    local kann = cdb.ziel or teilbar(id)
    teilen.text:SetFont(STANDARD_TEXT_FONT, math.max(10, db.schrift - kleiner), "")
    teilen.text:SetText(cdb.ziel and (cdb.ziel.guid and "|cffd0d0d0Nicht mehr hinführen|r" or "|cffd0d0d0Ziel löschen|r") or not kann and "|cff808080Quest nicht teilbar|r"
        or GetTime() < geteiltBis and "|cff40ff40Quest geteilt|r"
        or #ohne == 1 and "|cffffd100Quest mit " .. ohne[1] .. " teilen|r" or "|cffffd100Quest teilen|r")
    teilen:ClearAllPoints(); teilen:SetPoint("TOPLEFT", QF, "TOPLEFT", 10, y - 8); teilen:SetWidth(breite - 20)
    if cdb.ziel and QF.ZielTeilbar and QF.ZielTeilbar() then
        local b, halb = teilen.ziel, (breite - 24) / 2
        b.text:SetFont(STANDARD_TEXT_FONT, math.max(10, db.schrift - kleiner), ""); b.text:SetText(QF.ZielGeteilt() and "|cff40ff40Ziel geteilt|r" or "|cffffd100Ziel teilen|r")
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", QF, "TOPLEFT", 10, y - 8); b:SetWidth(halb); b:Show()
        teilen:ClearAllPoints(); teilen:SetPoint("TOPLEFT", QF, "TOPLEFT", 14 + halb, y - 8); teilen:SetWidth(halb)
    end
    if not cdb.ziel and viele > 0 then   -- jemand hat sie nicht: Quest teilen und Ziel teilen nebeneinander
        local halb = (breite - 24) / 2; zielKnopf(10, halb); teilen:ClearAllPoints(); teilen:SetPoint("TOPLEFT", QF, "TOPLEFT", 14 + halb, y - 8); teilen:SetWidth(halb)
        if kann and GetTime() >= geteiltBis then teilen.text:SetText("|cffffd100Quest teilen|r") elseif not kann then teilen.text:SetText("|cff808080Nicht teilbar|r") end
    end
    teilen:Show()
    return y - 8 - 24
end

-- Platz zwischen Gruppenfenstern (oben) und Chat (unten), in Einheiten des Fensters
local ziehend, schub = false, 0
local function platz()
    local s0 = ruf(UIParent.GetEffectiveScale, UIParent)
    local links, hoehe = ruf(QF.GetLeft, QF), ruf(UIParent.GetHeight, UIParent)
    if not (s0 and links and hoehe and db.y and db.punkt == "TOPLEFT") then return end
    local basis = hoehe + db.y
    local oben, unten = hoehe - 4, 4
    local function kanten(f)
        if not (f and f.GetLeft and ruf(f.IsVisible, f)) then return end
        local s, l, b = ruf(f.GetEffectiveScale, f), ruf(f.GetLeft, f), ruf(f.GetBottom, f)
        local re, t = ruf(f.GetRight, f), ruf(f.GetTop, f)
        if not (s and l and b and re and t) then return end
        s = s / s0
        if l * s < links + BREIT and re * s > links then return t * s, b * s end
    end
    for _, n in ipairs({ "ChatFrame1", "ChatFrame1Tab", "GeneralDockManager" }) do
        local t = kanten(_G[n])
        if t and t < basis - 60 then unten = math.max(unten, t + 4) end
    end
    local leute = { _G.PlayerFrame }
    for i = 1, 4 do
        leute[#leute + 1] = _G["PartyMemberFrame" .. i]
        leute[#leute + 1] = _G.PartyFrame and _G.PartyFrame["MemberFrame" .. i]
    end
    for _, f in pairs(leute) do
        local _, b = kanten(f)
        if b and b > basis - 170 then oben = math.min(oben, b - 6) end   -- auch das zweite und dritte Gruppenfenster (28.12.2026)
    end
    return basis, oben, unten
end

-- In der Gruppe (31.12.2026): das Fenster steht rechts neben den Gruppenbildern, oben buendig, und endet immer ueber Chat und Leisten.
-- Reine Rechnung, damit der Pruefstand alle Groessen durchgehen kann. Alles in Einheiten der Oberflaeche, y von unten; Rechteck = { links, rechts, oben, unten }.
local LUFT, MINDEST = 6, 140
local beiseite, steht   -- Platz in der Hoehe, solange das Fenster der Gruppe ausweicht; zuletzt gesetzter Ort
function QF.Boden(x, oben, b, hindernisse)   -- wie tief darf ein Fenster an dieser Stelle gehen? nil: hier steht schon etwas
    local tief = 4
    for _, r in ipairs(hindernisse) do
        if r[1] < x + b and r[2] > x then
            if r[3] > oben - 1 and r[4] < oben then return end
            if r[3] <= oben - 1 then tief = math.max(tief, r[3] + LUFT) end
        end
    end
    return tief
end
function QF.Lage(heimX, heimOben, b, h, gruppe, hindernisse, W, H, kopf, immer)   -- immer: Platz ab Werk, dann in jeder Gruppe daneben; selbst verschoben: nur wenn es sonst ueberlappt. Liefert x, oben, Platz in der Hoehe und ob ausgewichen wird
    kopf = kopf or 0   -- Zaehlerzeile ueber dem Fenster
    local alle = { gruppe }; for _, r in ipairs(hindernisse) do alle[#alle + 1] = r end
    local tief = QF.Boden(heimX, heimOben, b, alle)
    local braucht = math.max(MINDEST, math.min(h, 260))
    local frei = not (gruppe[1] < heimX + b and gruppe[2] > heimX and gruppe[4] < heimOben + kopf and gruppe[3] > heimOben - braucht)
    if not immer and frei and tief and heimOben - tief >= braucht then return heimX, heimOben, heimOben - tief, false end
    local bx, bo, bh
    local function probe(x, oben)
        if x < 0 or x + b > W or oben > H then return end
        local t = QF.Boden(x, oben, b, alle); local p = t and oben - t or 0
        if p > (bh or 0) then bx, bo, bh = x, oben, p end
        return p >= math.min(braucht, 200)
    end
    local x, oben = gruppe[2] + 8, math.min(H - 4, gruppe[3]) - kopf
    if probe(x, oben) then return bx, bo, bh, true end
    for dx = 20, W, 20 do if probe(x + dx, oben) then return bx, bo, bh, true end end   -- breiter Schlachtzug oder etwas im Weg: weiter rechts
    if probe(heimX, gruppe[4] - LUFT - kopf) then return bx, bo, bh, true end   -- sonst darunter
    if not bx then return heimX, heimOben, math.max(60, tief and heimOben - tief or 60), false end
    return bx, bo, bh, true   -- so viel Platz, wie es irgendwo gibt; der Rest laesst sich rollen
end
local function rechteck(f)
    if type(f) ~= "table" or not f.GetLeft or not ruf(f.IsVisible, f) then return end
    local s0, s = ruf(UIParent.GetEffectiveScale, UIParent), ruf(f.GetEffectiveScale, f)
    local l, r, t, b = ruf(f.GetLeft, f), ruf(f.GetRight, f), ruf(f.GetTop, f), ruf(f.GetBottom, f)
    if s0 and s and l and r and t and b and r > l and t > b then s = s / s0; return { l * s, r * s, t * s, b * s } end
end
local function gruppenbilder()   -- alle sichtbaren Bilder der Mitspieler zusammen, sonst nil
    local g; local function dazu(f) local r = rechteck(f); if r then if not g then g = r else g[1], g[2], g[3], g[4] = math.min(g[1], r[1]), math.max(g[2], r[2]), math.max(g[3], r[3]), math.min(g[4], r[4]) end end end
    if not (ruf(IsInGroup) or ruf(IsInRaid)) then return end
    for i = 1, 5 do
        dazu(_G["PartyMemberFrame" .. i]); dazu(_G.PartyFrame and _G.PartyFrame["MemberFrame" .. i]); dazu(_G["CompactPartyFrameMember" .. i])
    end
    dazu(_G.CompactRaidFrameContainer)
    return g
end
QF.Gruppenbilder = gruppenbilder
local IMWEG = { "GeneralDockManager", "ChatFrame1EditBox", "MichikusaChatKnoepfe", "MichikusaChatFeld", "MainMenuBar", "MainActionBar", "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarLeft", "MultiBarRight", "MultiBar5", "MultiBar6", "MultiBar7",
    "StanceBar", "PetActionBar", "BT4BarPetBar", "BT4BarStanceBar", "BT4BarMicroMenu", "BT4BarBagBar" }
for i = 1, 10 do IMWEG[#IMWEG + 1] = "ChatFrame" .. i; IMWEG[#IMWEG + 1] = "ChatFrame" .. i .. "Tab"; IMWEG[#IMWEG + 1] = "BT4Bar" .. i end
local function imWeg()
    local l = {}
    for _, n in ipairs(IMWEG) do local r = rechteck(_G[n]); if r then l[#l + 1] = r end end
    return l
end
QF.ImWeg = imWeg

local rolle, rollbar, hinweis = 0, 0, nil   -- passt nicht alles hinein, laesst sich der Rest mit dem Mausrad rollen
QF:SetScript("OnMouseWheel", function(_, d) local alt = rolle; rolle = math.max(0, math.min(rollbar, rolle - d)); if rolle ~= alt then zeichne() end end)
QF:EnableMouseWheel(false)
local function rollEnde() if rollbar > 0 then rolle, rollbar = 0, 0; QF:EnableMouseWheel(false) end end   -- alles passt: wieder von vorn, das Mausrad gehoert der Kamera
local male
local function maleGekuerzt(hoechstens)
    local voll = male()
    if not hoechstens or voll <= hoechstens then
        if hinweis then hinweis:Hide() end
        return voll
    end
    return male(hoechstens)
end
function male(hoechstens)
    local t, y = baue(), -34; local ruf = (MichikusaKern or {}).ruf; if ruf then ruf.anfang() end
    local KOPF, ab, grenze, rest = math.min(2, #t), 0, nil, 0   -- Name und Gebiet bleiben immer stehen
    if hoechstens then
        ab = math.min(rolle, math.max(0, #t - KOPF - 1)); grenze = -(hoechstens - 12 - 18 - (teilen and teilen:IsShown() and 32 or 0))
        for i = KOPF + 1, KOPF + ab do zeile(i):Hide() end
    end
    local zu = false
    for _, v in pairs(vorne) do v:Hide() end
    for i, z in ipairs(t) do if not hoechstens or i <= KOPF or i > KOPF + ab then
        local f = zeile(i); local spalte = z[7] and QF.Spalte(z[2]) or 0
        if zu then f:Hide(); rest = rest + 1 else
        f:SetFont(STANDARD_TEXT_FONT, z[2], ""); f:ClearAllPoints()
        if i > 1 then y = y - z[4] end
        f:SetPoint("TOPLEFT", QF, "TOPLEFT", 12 + z[3] + spalte, y)
        f:SetWidth(breite - 24 - z[3] - spalte - ((i <= 3 and pfeil and pfeil:IsShown()) and 46 or 0)); f:SetText(z[1]); f:Show()
        local hz = (z.balken or z.vorn) and ruf.male(QF, f, z, y, breite) or f:GetStringHeight()
        y = y - hz
        if grenze and y < grenze and i > KOPF then y = y + hz + (i > 1 and z[4] or 0); f:Hide(); if ruf then ruf.zurueck(z) end zu = true; rest = rest + 1 end
        if z[7] and not zu then local v = vorn(i); v:SetFont(STANDARD_TEXT_FONT, z[2], ""); v:ClearAllPoints(); v:SetPoint("TOPRIGHT", f, "TOPLEFT", -math.ceil(z[2] * 0.45), 0); v:SetText(z[7]); v:Show() end
        end
    end end
    for i = #t + 1, #zeilen do zeilen[i]:Hide() end if ruf then ruf.ende() end
    QF.texte = t
    if QF.MehrKnoepfe then QF.MehrKnoepfe(t, zeilen) end
    if hoechstens then
        if not hinweis then hinweis = QF:CreateFontString(nil, "OVERLAY"); hinweis:SetFont(STANDARD_TEXT_FONT, 11, ""); hinweis:SetTextColor(0.75, 0.70, 0.60); QF.Rollhinweis = hinweis end
        hinweis:SetText(rest > 0 and (rest == 1 and "Mausrad: noch 1 Zeile" or "Mausrad: noch " .. rest .. " Zeilen") or "Mausrad: zurück nach oben"); hinweis:ClearAllPoints(); hinweis:SetPoint("TOPLEFT", QF, "TOPLEFT", 12, y - 3); hinweis:Show(); y = y - 17
        rolle = ab; rollbar = ab + rest; QF:EnableMouseWheel(true)
    end
    return math.max(50, -zeichneTeilen(y) + 12)
end

function QF.zeichneGruppe(gruppe)   -- neben die Gruppenbilder, nur wenn es sonst ueberlappt; umgesetzt wird nie im Kampf
    local kampf = InCombatLockdown()
    local W, H = ruf(UIParent.GetWidth, UIParent), ruf(UIParent.GetHeight, UIParent)
    if not (W and H and db.x and db.y) then return end
    local dort = imWeg()
    local kopf = QuestFensterZaehler and QuestFensterZaehler:IsVisible() and 22 or 0
    local x, oben, p, weg_, h
    local function versuch(k)
        knapp, kleiner = k, 0
        if not kampf then breite = k > 0 and BREIT or BREITE end
        h = maleGekuerzt()
        if kampf then
            local l, t = ruf(QF.GetLeft, QF), ruf(QF.GetTop, QF)
            p = beiseite; if l and t then local tief = QF.Boden(l, t, breite, dort); p = tief and t - tief or p end
        else x, oben, p, weg_ = QF.Lage(db.x, H + db.y, breite, h, gruppe, dort, W, H, kopf, math.abs(db.x / W - 0.045) < 0.004 and math.abs(db.y / H + 0.29) < 0.01) end
        return not p or h <= p
    end
    if not (versuch(0) or versuch(1) or versuch(2)) then h = maleGekuerzt(math.max(60, p)) else rollEnde() end
    QF:SetHeight(h); QF:SetWidth(breite)
    if QF.TitelKnopf then QF.TitelKnopf(zeilen[1], not cdb.ziel and aktiveQuest() or nil) end
    if kampf then return end
    beiseite = p
    local neuX, neuY = x, oben - H
    if not (steht and steht[1] == neuX and steht[2] == neuY and schub == false) then
        schub = false; steht = { neuX, neuY }; QF:ClearAllPoints(); QF:SetPoint("TOPLEFT", UIParent, "TOPLEFT", neuX, neuY)
    end
end
function zeichne()
    if not db then return end
    if not knopf then baueKnopf() end
    local _, anzahl = alleQuests()
    knopf.text:SetFont(STANDARD_TEXT_FONT, db.schrift, "")
    knopf.text:SetText("|cffffd100Quests " .. anzahl .. "/" .. hoechstens() .. "|r  |TInterface\\Buttons\\UI-" .. (feld:IsShown() and "Minus" or "Plus") .. "Button-Up:0|t")
    if QuestFensterM then   -- ohne Quest und Ziel gibt es keinen Weg, dann stoert der Knopf nur
        local da = cdb.ziel ~= nil or aktiveQuest() ~= nil
        QuestFensterM:SetShown(da); if not da then weg:Hide() end
    end
    zeichneFeld()
    if ziehend then QF:SetHeight(maleGekuerzt()) return end
    local gruppe = db.punkt == "TOPLEFT" and gruppenbilder()
    if gruppe then return QF.zeichneGruppe(gruppe) end
    if beiseite and InCombatLockdown() then QF:SetHeight(maleGekuerzt(beiseite)) return end   -- Gruppe im Kampf aufgeloest: zurueck erst danach
    if beiseite then beiseite, steht = nil, nil; schub = 0; QF:ClearAllPoints(); QF:SetPoint(db.punkt, UIParent, db.punkt, db.x, db.y) end
    rollEnde()
    local basis, oben, unten = platz()
    local h
    local function versuch(k, kl)
        knapp, kleiner = k, kl
        if not InCombatLockdown() then breite = k > 0 and BREIT or BREITE end   -- die Knoepfe daneben koennen im Kampf nicht mitruecken
        h = maleGekuerzt()
        return not basis or h <= oben - unten
    end
    local _ = versuch(0, 0) or versuch(1, 0) or versuch(2, 0)
    while basis and h > oben - unten and db.schrift - kleiner > 9 do versuch(2, kleiner + 1) end
    QF:SetHeight(h); QF:SetWidth(breite)
    if QF.TitelKnopf then QF.TitelKnopf(zeilen[1], not cdb.ziel and aktiveQuest() or nil) end   -- Klick auf den Namen: Quest lesen
    -- passt es nicht ueber den Chat, rutscht das Fenster hoch, hoechstens bis an die Gruppenfenster
    local neu = basis and (oben < basis and oben - basis or basis - h < unten and math.max(0, math.min(oben, unten + h) - basis)) or 0   -- negativ: Platz fuer die Gruppe darueber
    if math.abs(neu - schub) > 0.5 then
        schub = neu
        QF:ClearAllPoints(); QF:SetPoint(db.punkt, UIParent, db.punkt, db.x, db.y + schub)
    end
end

-- Guidelime ausblenden, solange dort kein Leitfaden gewaehlt ist
local function guidelime()
    local w = _G.GuidelimeWindow
    if not (w and w.Hide and w:IsShown()) then return end
    local c = GuidelimeDataChar
    if c and not c.currentGuide and not InCombatLockdown() then w:Hide() end
end

-- lange Questliste ausblenden (gleicher Weg wie Questie: unsichtbar, ausserhalb des Kampfes auch Hide)
local gehakt = {}
local liste
function liste()
    for _, n in ipairs({ "ObjectiveTrackerFrame", "Questie_BaseFrame" }) do
        local w = _G[n]
        if w and w.Hide then
            if not gehakt[n] then
                gehakt[n] = true
                w:HookScript("OnShow", function() if not db.liste then w:SetAlpha(0); C_Timer.After(0, liste) end end)
            end
            if not db.liste and w:IsShown() then
                w:SetAlpha(0)
                if not InCombatLockdown() then w:Hide() end
            end
        end
    end
end
local function listeUmschalten()
    if InCombatLockdown() then print("|cffffd100Quest-Fenster:|r geht nur außerhalb des Kampfes.") return end
    db.liste = not db.liste
    if db.liste then
        for _, n in ipairs({ "ObjectiveTrackerFrame", "Questie_BaseFrame" }) do
            if _G[n] and gehakt[n] then _G[n]:SetAlpha(1); _G[n]:Show() end
        end
    else liste() end
end

local function aktualisiere()
    geplant = false
    local id = aktiveQuest()
    if id and id ~= frageAlt then
        frageAlt = id; gefragt[id] = true
        local g = ich()
        if g then sende("R|" .. g .. "|" .. id) end
    end
    for q in pairs(gefragt) do sendeStand(q) end
    if QF.PruefeZusammen then QF.PruefeZusammen() end
    zeichne()
end
function plane()
    if geplant then return end
    geplant = true
    C_Timer.After(0.4, aktualisiere)
end

local function empfange(text)
    if geheim(text) or type(text) ~= "string" then return end
    local art, guid, quest, rest = text:match("^(%u)|([^|]+)|(%d+)|?(.*)$")
    quest = tonumber(quest)
    if not quest or guid == ich() then return end
    if art == "J" then if QF.GemeinsamEmpfangen then QF.GemeinsamEmpfangen(guid, quest, rest or "") end   -- dieselbe Quest zusammen machen (29.12.2026); aeltere Fassungen ueberlesen das
    elseif art == "Z" then if QF.ZielEmpfangen then QF.ZielEmpfangen(guid, quest, rest or "") end   -- ein geteiltes Ziel
    elseif art == "F" then if (MichikusaKern or {}).ruf then MichikusaKern.ruf.vonAnderen(guid, quest, rest); zeichne() end
    elseif art == "R" then gefragt[quest] = true; sendeStand(quest, true)
    elseif art == "P" then
        local st, z = rest:match("^(%d)|(.*)$")
        if not st then return end
        local e = { status = tonumber(st), ziele = {} }
        for n, m in z:gmatch("(%d+)/(%d+)") do e.ziele[#e.ziele + 1] = { tonumber(n), tonumber(m) } end
        partner[guid] = partner[guid] or {}
        partner[guid][quest] = e
        zeichne()
    end
end

-- Ziel von der Karte (Karte.lua): wird wie eine Quest gezeigt, bis man es loescht oder eine Quest markiert
QF.Plane = function() plane() end
QF.Sende, QF.Mitglieder = sende, mitglieder   -- fuer Ziele.lua
function QF.Markiere(z)   -- Markierung des Spiels auf Karte und in der Welt
    if QF.markeStumm == true then return end   -- steht schon da
    if InCombatLockdown() then QF.markeOffen = true return end   -- im Kampf sperrt das Spiel das und meldet einen Fehler; Ziele.lua holt es nach
    if C_Map.SetUserWaypoint and UiMapPoint and (not C_Map.CanSetUserWaypointOnMap or ruf(C_Map.CanSetUserWaypointOnMap, z.k)) then
        pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(z.k, z.x, z.y))
        pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    end
end
function QF.SetzeZiel(z)
    cdb.ziel = z
    QF.Markiere(z)
    db.an = true; QF:Show(); pfeilZiel(aktiveQuest()); zeichne()
end
function QF.ZielLoeschen()
    if not cdb.ziel then return end
    cdb.ziel = nil
    if InCombatLockdown() then QF.markeOffen = true elseif C_Map.ClearUserWaypoint then pcall(C_Map.ClearUserWaypoint) end
    if cdb.quest and imLog(cdb.quest) then pcall(C_SuperTrack.SetSuperTrackedQuestID, cdb.quest) end
    pfeilZiel(aktiveQuest()); zeichne()
end
function QF.Ziel() return cdb and cdb.ziel end
function QF.Zielpunkt() return ziel.k, ziel.x, ziel.y end   -- Weltpunkt des Pfeils: gewaehltes Ziel oder verfolgte Quest
function QF.Rahmen(r)   -- gemeinsamer Rand der Fenster
    r:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    r:SetBackdropColor(0.05, 0.045, 0.055, 0.96); r:SetBackdropBorderColor(0.55, 0.45, 0.3, 1)
end
function QF.WegPunkte() return ziel.weg end
local function lage()
    QF:ClearAllPoints()
    schub, steht, beiseite = 0, nil, nil
    QF:SetPoint(db.punkt, UIParent, db.punkt, db.x, db.y)
    QF:SetWidth(BREITE)
end
local STANDARD = { punkt = "TOPLEFT", schrift = 13, an = true, liste = LISTE_ZEIGEN }
local function standardlage()   -- links, unter Charakter- und Gruppenfenster
    db.punkt, db.x, db.y = "TOPLEFT", 0.045 * UIParent:GetWidth(), -0.29 * UIParent:GetHeight()
end

QF:SetScript("OnEvent", function(_, ev, a, b, kanal)
    if ev == "PLAYER_LOGIN" then
        QuestFensterDB = QuestFensterDB or {}; QuestFensterCharDB = QuestFensterCharDB or {}
        db, cdb = QuestFensterDB, QuestFensterCharDB
        for k, v in pairs(STANDARD) do if db[k] == nil then db[k] = v end end
        if not db.x then standardlage() end
        ruf(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)
        QF:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        QF:SetBackdropColor(0.04, 0.05, 0.10, 0.75); QF:SetBackdropBorderColor(0.55, 0.5, 0.35, 0.9)
        QF:SetFrameStrata("LOW"); QF:SetClampedToScreen(true)
        QF:SetMovable(true); QF:EnableMouse(true); QF:RegisterForDrag("LeftButton")
        QF:SetScript("OnDragStart", function(f) ziehend = true; f:StartMoving() end)
        QF:SetScript("OnDragStop", function(f)
            f:StopMovingOrSizing(); ziehend = false
            db.punkt, db.x, db.y = "TOPLEFT", f:GetLeft(), f:GetTop() - UIParent:GetTop()
            lage()
        end)
        lage(); bauePfeil(); QF:SetShown(db.an); plane()
        C_Timer.After(3, guidelime); C_Timer.After(8, guidelime)
        C_Timer.NewTicker(2, liste)
        C_Timer.NewTicker(0.5, function() if QF:IsShown() then zeichne() end end)
        C_Timer.NewTicker(30, function() frageAlt = nil; plane() end)   -- Stand auffrischen, z. B. nach /reload beim Partner
    elseif not db then return
    elseif ev == "CHAT_MSG_ADDON" then
        if not geheim(a) and a == PREFIX then empfange(b) end
    elseif ev == "CHAT_MSG_SYSTEM" then if spielAntwort(a) then zeichne() end
    elseif ev == "UI_INFO_MESSAGE" or ev == "UI_ERROR_MESSAGE" then if spielAntwort(b) then zeichne() end
    elseif ev == "SUPER_TRACKING_CHANGED" then
        local id = ruf(C_SuperTrack.GetSuperTrackedQuestID)
        if cdb.ziel and id and id ~= 0 and id ~= cdb.quest then QF.ZielLoeschen() end   -- neue Quest markiert
        plane()
    elseif ev == "GROUP_ROSTER_UPDATE" then
        local da = {}
        for _, m in ipairs(mitglieder()) do da[m.guid] = true end
        for g in pairs(partner) do if not da[g] then partner[g] = nil end end
        frageAlt = nil; gesendet = {}; gefragt = {}; plane()
    else plane() end
end)
for _, e in ipairs({ "PLAYER_LOGIN", "SUPER_TRACKING_CHANGED", "QUEST_LOG_UPDATE", "QUEST_WATCH_UPDATE", "QUEST_ACCEPTED",
    "QUEST_REMOVED", "QUEST_TURNED_IN", "GROUP_ROSTER_UPDATE", "CHAT_MSG_ADDON", "ZONE_CHANGED_NEW_AREA", "CHAT_MSG_SYSTEM", "UI_INFO_MESSAGE", "UI_ERROR_MESSAGE" }) do
    pcall(QF.RegisterEvent, QF, e)
end

-- Quest-Gegenstaende zum Benutzen ------------------------------------------------
-- Geschuetzte Knoepfe: haengen absichtlich NICHT am Fenster (sonst waere es im Kampf gesperrt) und werden
-- nur ausserhalb des Kampfes gesetzt. Zuerst der Gegenstand aus dem Questlog, sonst passende aus den Taschen.
local dinge, dingAlt, TASTEN = {}, nil, { "SHIFT-F", "SHIFT-E", "SHIFT-Q", "ALT-A" }
-- Quest -> Gegenstaende (Nummern aus QuestieDB, GPL-3.0; Werkzeug quest_dinge.py). Enthaelt auch Gegenstaende der
-- Vorquest, wenn man nur mit jemandem sprechen muss (Raenes Saeuberung: mit Dartols Rute verwandeln, dann zu Krolg).
-- Gezeigt wird nur, was in der Tasche liegt UND sich benutzen laesst.
local BEKANNT = ";2:16305;6:182;8:7628;10:8593;11:782;16:159;17:8047;18:752;19:1260;20:3014;22:723;23:16303;24:16304;28:15877;29:15877;30:15883,15882,15885;31:15885,15883,15882;32:8594;33:750;34:3631;36:2832;38:729,730,731,732;39:735;46:780;47:773;48:737;49:738,739,740;50:6037;51:742;53:743;54:745;55:7297;59:748;60:772;61:957,772;63:7811,6637,7812;64:841;68:889;69:889;70:910;71:735;72:910;74:916;75:921;77:8684;78:921;79:938,921;80:939,938;81:8685,8684;82:8587;83:1019;84:962,769;86:769;87:981;88:1006;89:2856,1013;90:1015,2665;91:1075;92:2296,1080,1081;93:2251;94:1083;96:7813;97:939;98:3629;99:3218;100:7811,6637,7812;101:1129,1130,2378;102:725;103:814;104:3636;105:17114;106:1208;107:1252;110:8593;111:1208;112:1256;113:8594;114:1257,1256;115:1261;116:1262,1941,1942,1939;117:1274;118:1283;119:1284,1283;120:1293;121:1294,1293;122:1221;123:2223;125:1309;126:3614;127:1467;129:5534;130:5534;131:1325;132:1327;133:884;134:1349;135:1327;138:1358;139:1361,1358;140:1362,1361;141:1353,1327;142:1381;143:1407,1294;144:1408,1407;145:1409,1408;146:1410,1409;147:2239;149:1453;150:1468;151:1528;153:829;154:1518,1453;155:1381;156:1598;157:1596,1518;158:1596;159:1451,1598;160:1637,1349;161:2563;162:8594;164:1922;166:3637;167:1875;168:1894;169:3633;171:18598;172:18597;174:4371;175:4371;176:1931;177:1946;178:1956;179:750;180:3632;181:1968;184:1971;188:3879;189:1519;193:3876;197:3877;198:2252;199:2563;202:3615;204:2633,2634;205:2466;206:3616;207:2005,2006,2007,2008;208:3880;209:1524;210:4085;211:17114;212:2476;213:4106;214:915;218:2004;220:7810,7767,7770;223:2113;228:3514;229:3514;230:2161;231:2162;232:8525;233:2187,750;234:2188,2187;238:8523,8525;240:2250,2251;243:8523;247:16305,16303,16304;248:1083;249:3617;251:1637;252:1656;253:2382;256:2561;262:2161;264:6145;265:2161;266:2161;267:2536;268:2560,2161;269:2560;270:2560;271:2713;272:15883,15882,15885;274:2609,2563;277:2611;278:2606,2607,2939;279:3618;280:2610,2606,2607,2939;281:3618;282:2619,2004;283:2610;286:2625;288:2594;289:3619;290:2629;291:2628,280430;292:2944,2629;293:2944;296:3638;297:2636;298:2637;299:2658,2659,2660,2661;301:2637;302:2637;304:3639;306:2639;307:2640;308:2686;310:2548;311:2666,2548;312:2667;313:2671;314:3627;315:2676;317:769,6952;318:769,6952;320:2696;322:2712,2702;324:2702;325:7297,2712;328:2719;329:2720,2719;330:2720;332:2722;333:2724;334:2760;335:2779,2784;336:2788,2779,2784;337:2794;338:2756,2757,2758,2759;339:2725,2728,2730,2732;340:2734,2735,2738,2740;341:2742,2744,2745,2748;342:2749,2750,2751;346:2795,2798;347:2798;348:2797;349:2799;350:8687;351:8623;353:2806;354:2829,2828,2830;355:2829,2828,2830,2831;357:2833;358:2834;359:2834;361:2837;362:2831;365:2846;366:3016,2833;367:2858;368:2859;369:2872;373:2874;374:2875;375:2876,2320;376:3265,3264;377:3628;378:3640;379:8483;381:3266;382:2885;383:2885;384:2886,2894;385:2924,2925;386:3630;388:2909;389:2874;391:2926;392:8687,2926;393:8687;396:2956;397:2788;398:3635;399:2998;400:2999;401:1637;404:2855;405:3017,2834;407:3035,2846;408:3082;409:3080;410:3080;411:3081,3080;412:3083,3084;413:3085,2676;414:3086,3085;415:2676;416:3110;417:3117,3183;418:3172,3173,3174;420:2619;422:3155;423:3156,3157;424:3634;425:3621;426:3162,3163;429:3164;430:3165,3164;431:3016;437:3622;438:3622;439:3234;440:3234;441:3234;442:3623;443:3236;444:3237,3236;445:3238;446:3250,3237;447:3253,3254;448:3250;449:3252;450:3255;451:3256,3257,3258;453:2161;459:3297;460:3317;461:3318,3317;464:3337;465:3339,3337;466:3340;469:3347;470:3349;471:3348;474:3625;478:3353;479:3354;480:3515;481:3353;482:3353;483:3405,3406,3407,3408;484:3397;485:8704;488:3409,3411,3412;489:3418;490:5220;491:3425,3318;492:3460,2872;493:3468;496:3476,3477;498:3467,3499;499:3495,3476,3477;500:2843;501:3496;502:3497,3496;503:3704;506:3704;508:3498;509:3502;510:3718;511:3521;512:3505;513:3506,3502;514:3521;515:3508,3388,3509,3510;517:3517;519:3550,3551,3552;520:3553,3554;521:3554,3553;522:3668;523:3626;524:3520,3517;525:3518,3521;526:2702;529:3564;530:3613;531:2713;532:3657;533:3601;535:3703;537:3672;538:2794;540:3658,3659;542:3660,3658,3659;543:3684;544:3691,3689,3690,3688;546:3692;547:3693;550:3701;551:3706;552:3708;553:3710;554:3706;555:3712,3713;556:3714;557:3715;558:18598,18642;559:3716;560:3717,3716;561:3717;563:3721;565:2997,2321,3719,3720;566:3626;570:3838,3839;571:3862;572:3863;573:737;575:4053;576:3897;577:4104;578:3898;579:3898;580:3900;581:3901;582:1532;584:3904,3905;585:3906,3907,3908;586:3909;587:3910;588:3906,3907,3908,3909;589:3911;591:3616;592:3912,3913;593:3912;596:3915;598:3916;600:3917;601:3923;602:3960,3923;603:3960;604:3920,3921;605:3918;606:3919;607:3922,3919;609:3924,3925,3926;610:4027;611:4027,4034;613:3930;614:3932;615:3985;617:4029;618:3935;619:4457,4595;621:4016;622:1987,4278;623:4028,4029;627:4278;628:4105;629:4094;630:4103;632:4429;635:4614;637:4432;639:4440;640:4450;641:4453,4450;642:4435;643:4458;644:4466;645:4467,4466;646:4468,4467;647:4441;648:8623;651:4483,4484,4485;652:4469;653:4469;654:9437,9439,9442,9440,9441,9438;656:4472,4473;657:4482;658:4482;662:4487,4489,4488,4490;666:4491,4492;667:4494;668:4493,4491,4492;669:4502,4493;670:4494,4502;671:4495;672:4512;673:4510;674:4526,4512;675:4526;680:4551;682:4506;683:4514,4432;684:4515;685:4516,4517;686:4514;688:4469;689:4521;691:4503,4522,5040;692:4518,4519,4520;693:4525;694:4527;695:4529,4527;696:4529,4530,4531,4532;697:4533,4529,4530,4531,4532;698:6169;699:6168;700:4521;701:4513;702:4528,4513;703:3404;704:4610;705:4611;706:4612;708:4613;709:4631;710:4626;711:4627;712:4628;713:3829;714:4389;715:929,3823;716:2868;717:4640,4843,4844,4845,4615,4645;718:4629;719:4616;722:4635;723:4635;724:4635;725:4622,4635;726:4622;727:4648,4631;728:4648,4631;732:4640;733:4630;734:4628,4389;735:4649,4639,4646,4641,4644;736:4650,4639,4646,4641,4644;737:4647,4649,4639,4646,4641,4644;741:4654;743:4751;744:4752,4753;746:4702,4703;747:4739,4740;748:4758,4759;750:4742;751:4834;753:4755;754:5411,4758,4759;755:4755;756:4801,4802;757:4770;758:5415,4801,4802;759:4803;760:5416,4803;761:4769;762:4621;763:4783,4770;765:4819;766:4804,4805,4806,4807;768:2318;769:2318,2320;770:4854;771:4808,4809;772:4823,4808,4809;773:4823;776:4841;777:4846;778:4847;779:4845,4844,4843;780:4848,4849;781:4850;782:4640;789:4862;790:4905;791:4870;793:4640,4843,4844,4845,4615,4645;794:4859;795:4845,4844,4843;804:4905;805:4859;806:4869;808:4864;809:6658;812:4904;813:4886;815:4890;816:4891;817:4892;818:4887,4888;819:4926;821:4893,4894,4895;822:4898,4897,4896;824:16408;825:4863;826:4866;827:4871;828:4869;829:6658,4871;830:4883;831:4883;832:4903;834:4918;836:8704;838:12815;840:4992;841:8483;842:4995,4992;843:5006;844:5087;845:5086;846:5017,5018,5019;847:4528;848:5012;849:5021;850:5022;851:5023;852:5025;853:5027,5012;855:5030;857:5038;858:5050;860:5203;861:5203;862:5051;863:5050;864:8527,9437,9439,9442,9440,9441;865:5055;866:5056;867:5064;868:5059,5058;869:5062;872:5063;873:5104;874:5164;875:5065;876:5067;877:5068;879:5074,5073,5072;880:5098;881:10327,5100;882:10338,5101;883:5099;884:5102;885:5103;888:5076,5077;889:5075;890:5080;891:5078;892:5080;893:5093,5092,5094;894:5088;895:5084;896:5097;897:5138;899:5085;901:5089;902:5054,5089;903:5096;905:5165;906:5072,5074,5073;907:5143;910:18597;911:18597;913:5164;914:9738,9739,9740,9741;915:18597,7228;916:5166;917:5167;918:5168;919:5169;920:5167;921:5185,5184;922:5168;923:5170;924:4986;925:18597,18643;927:5179;928:5186,5185,5184;929:5619,5639;930:5189,5168;931:5190,5168;932:5221;933:5621,5645;934:5623,5646;935:5188,18152,18151;937:5204;939:11668,11674;940:5219;941:5217,5179;942:4654;943:5233,5234;944:5251;947:5271,5270;948:5271,5270;949:5251;950:5272;951:5273;952:5390,5219;955:5336;956:5338;957:5338;958:5360;959:5334;960:5251;962:5339;963:5382;964:14619;966:5348;967:5354,5348;968:5352;969:12334;970:5366;971:5359;972:7810;973:5533;974:12472;975:12334;976:5533;977:12367;978:12383;979:12383;980:12472;981:5383;982:12191,12192;983:5385;986:5386;992:8584,8585;993:5387,5386;994:5387;995:5387;996:11516;997:5391;998:11516;1001:5412;1002:5413;1003:5414;1007:5424;1008:5490;1009:5445;1010:5437;1011:5440;1013:6283;1014:5442;1016:5456,12220,5455;1017:5537;1020:5460,5437;1023:5505,5463;1024:5463,5505;1026:5475,5464;1027:5519;1028:5547,5519;1029:5462;1030:5462;1031:5461;1032:5481;1033:5493;1034:5494;1035:5508;1038:5521,5520;1039:5521,5520;1045:5462,5388;1046:5462;1049:5535;1050:5536;1051:5538;1052:5539;1054:5544;1055:5547;1058:5582,5584,5585,5583;1060:5594,5067;1065:5628;1066:5620;1067:5588,5620;1069:5570;1073:2455,2458;1074:5732,2455,2458;1076:5669;1077:5731,5669;1078:5675;1079:5738,5692,5693,5694,5695,5737;1080:5738,5692,5693,5694,5695,5737;1082:5659,5664;1083:5659;1084:5664;1086:5638;1088:5686;1089:5687,5689,5690,5691;1091:5717,5738,5692,5693,5694,5695;1092:5733;1093:5734;1094:5735,5734;1095:5735;1096:5736;1100:5790;1101:5792;1102:5793;1103:6637;1104:5794;1105:5795;1106:5827,5794,5795;1107:5796;1108:5797;1109:5801;1110:5798;1111:5799;1112:5800,5799;1113:5805;1114:5802,5800;1115:5802;1116:5803;1117:5804,5803;1118:5826,5804;1119:5806,4016,5826;1120:5806;1121:5806;1122:5807,5806;1124:17355;1126:17345,17346;1127:4016;1131:5837;1134:5808;1135:5809;1136:5838,5810,5811;1137:5797;1138:12237;1139:5824;1141:12238;1142:5825;1143:5383;1145:5846;1146:5850,5846;1148:5877,5855,5854,5853;1150:5843;1151:5844;1152:5844;1153:5842;1154:5860;1160:5861;1164:5830,5832,5831;1166:5834,5835,5836;1169:5840,5841;1170:5840,5841;1176:5848;1177:5847;1178:5848;1179:5849;1182:5851,5852;1183:5852,5851;1184:5877,5855,5854,5853;1186:5852;1187:5862;1188:5862;1189:5865,5862;1192:5833;1193:15994,3829;1194:5866;1195:5867,5868;1196:5868,5867;1197:5868,5869;1199:5879;1200:5881;1202:5882;1203:3853;1204:5883;1205:5945;1206:5884;1218:3713;1219:5917;1220:5917;1221:6684,5876,5880,5897;1238:5917;1239:5918,5917;1240:5918;1241:5948;1242:5946,5948;1243:5960,5946;1244:5947;1245:5947;1246:5947;1251:5919;1252:5950;1253:5919;1258:5938;1259:5950;1261:5942;1262:5942;1269:5950;1275:5952;1276:5919;1318:18336;1319:5919;1320:5919;1321:5919;1322:5959;1323:5959;1338:5998;1358:6016,10283;1359:10283;1360:8027;1364:6065;1365:6066;1366:6067;1369:6083;1370:6069;1371:4392;1373:6190;1374:6072;1375:6073;1380:6074,6077;1381:6074,6077;1383:6080,6081,6082;1384:6079;1387:6067;1388:6086,6080,6081,6082;1389:6071;1391:6089,6086;1392:6196;1395:6091;1398:6146;1419:6166;1420:6167;1421:6170;1422:6168;1423:6172;1424:6175;1425:6178,6146;1429:6193,6175;1430:6184;1435:6436,6435;1436:6436,6435;1438:6479;1439:6767;1440:6767;1442:6995;1444:6193;1445:6181;1446:6212;1452:6257,6258,6259;1456:6245;1457:6245;1458:6246,6247;1459:6248,6249;1462:6635;1463:6635;1464:5026,6652;1465:6479;1466:6250,6251,6252;1467:6253,6250,6251,6252;1468:18598;1469:6287,6257,6258,6259;1470:6281;1471:6284;1473:6285;1474:6286;1475:6288;1476:6312,6313;1479:18598;1480:20310;1481:6441;1482:6442;1484:6442;1485:6487;1486:6443;1489:5098;1491:6464;1492:6462;1498:6486;1499:6281,6487;1501:6535;1502:6486;1503:6534;1504:7464;1511:6624;1512:6625,6624;1513:6626;1514:11516;1515:6624;1516:6640;1517:6635,6640,6634,251924,264356;1518:6656,6635;1519:6634;1520:6635,6640,6634,251924,264356;1521:6656,6635;1524:6653;1525:5026,6652;1526:6653,6636,6655;1527:6654,6653,6636,6655;1534:7767,7770;1535:7766,7769;1536:7768,7771;1558:18598;1559:4611;1578:2845,2851;1579:6717;1580:6718;1581:2454,5997;1582:4239,2309,2310;1598:6785;1599:6753;1618:2857,6214;1644:2589;1648:2589;1654:6996,6994,6993,6895,7083;1655:6992;1656:7626;1657:20387;1665:6781;1666:6781;1667:6783,6782;1678:6799;1680:6805,6799;1681:6800;1682:6800;1683:6805;1686:6808,6809;1687:18598;1688:6810;1689:6928;1692:6812,6808,6809;1693:6812;1700:6926;1701:6842,6838,6839,6840,6841;1702:6843;1703:6926;1704:6926;1705:6844,6845;1706:6844,6845;1707:8483;1708:6848;1709:6848;1710:6849;1711:6849;1712:6929,4480,4479,4481,3357,3901;1713:6894;1714:4480,4479,4481;1738:6912;1739:6913;1740:6914,6915;1778:2589;1779:6866;1780:2589;1781:6866;1782:6842,6838,6839,6840,6841;1783:6866;1784:6847;1785:6847;1786:6866;1787:6846;1788:6846;1789:6866;1790:6866;1792:6894;1795:6999;1796:5770;1799:7291;1800:18597;1802:6931,6997;1803:6931,6997;1804:7006,6930;1805:7006,6930;1806:6996,6994,6993,6895,7083;1820:6486;1821:7567,7568,7569,7566;1822:7567,7568,7569,7566;1824:7119;1825:7119;1838:7587,7126,7127,3575,6841;1842:7128;1843:7128;1844:6840;1845:6840;1846:7131,7134;1847:7131,7134;1848:7587,7126,7127,3575,6841;1858:7209,7208,7295;1861:7207,7206;1878:8483;1880:7226;1882:7227;1886:7231;1898:7231;1899:7294;1918:16408;1920:7292,7247,7308;1921:2589,7249;1938:7266;1940:7267;1941:2589,7249;1942:7267;1944:7269,7268;1945:7270;1946:7270;1948:7516,7273,1529,7272;1951:7274;1952:7516,7273,1529,7272,7274;1954:7291;1956:8053;1960:7292,7247,7308;1961:2589,7293;1962:2589,7293;1963:7209;1978:7294;1998:7306;1999:5060,7309;2038:7343,7345,7346,7376;2040:7365;2078:7442;2098:7498,7499,7500;2118:7586;2159:7627;2160:7646;2161:7629;2178:5469;2198:7666;2199:2842;2200:7667,2842;2201:7668,7669,7670,7671;2202:8047;2203:7870,7867;2204:7672;2205:7674;2206:7675;2239:7715;2241:7735;2242:7737;2258:7847,7846,7848;2279:6064;2280:6064;2282:5060,7871;2283:7666;2284:7666;2318:7886;2338:7886;2339:7668,7669,7670,7671,7672;2340:7887,7668,7669,7670,7671,7672;2341:7887;2342:8026;2358:7906;2359:8046,7908,7923;2361:7672;2381:7970,5060,7968;2383:12635;2399:5190;2418:8009,8052;2438:8048;2439:8070,6064;2440:8070,6064;2458:8051;2459:8049,8050;2478:8066,8074,8072,8073;2479:8087,8066,8074,8072,8073;2480:8087;2498:5170;2499:8136;2500:7847,7846,7848;2501:7870,7867;2518:8344;2520:8155;2521:8244;2522:8244;2523:11516;2541:8363;2561:8149;2581:8391,8392,8393;2582:8391,8392,8393;2583:8392,8393,8394;2584:8392,8393,8394;2585:8393,8396,8392;2586:8393,8396,8392;2601:8394,8396;2602:8394,8396;2603:8396,8391;2604:8396,8391;2605:8428;2606:8603,8428;2607:8046,7908,7923;2609:3421,3372,4371,8431;2623:8463;2641:8526;2661:8528,8526;2662:8528;2741:8564;2746:4306,8683;2747:8643;2748:8644;2749:8645;2750:8646;2751:2868,7957,5635;2752:7958,7956;2753:3836,3835,3842;2754:3851,3482,3483;2756:7963,7922;2757:8663,7963,7922;2758:6040;2759:8663,6040;2760:8686,8663;2761:3575,3860;2762:3860,6037;2763:3860,3864;2764:3575,3860;2766:8705;2767:8705;2768:8548;2770:8707;2771:7931,7928;2772:7933,7926;2773:7930,7927;2781:8723;2782:8724;2821:8973;2822:8973;2841:9153,9299;2845:9189;2846:9234;2847:4304;2848:8173,8153;2849:8189,8187,8153;2850:8175,8176,8153;2851:8193,8197,8153;2852:8191,8198,8153;2853:9235,8193,8197,8153,8191,8198;2854:4304;2855:8173,8153;2856:8189,8187,8153;2857:8175,8176,8153;2858:8193,8197,8153;2859:8191,8198,8153;2860:9236,8193,8197,8153,8191,8198;2862:9237;2865:9238;2869:9247;2870:9248;2871:9248;2873:9244;2874:9245,9244;2875:9246;2876:9250;2878:11516;2879:9263,9255,9256,9257,9258,9306;2880:9259;2881:9259;2882:9275;2903:9266;2922:9277;2924:9278;2926:9283,9284;2928:9309;2930:9279,9280,9281,9282,9316;2932:15002,9320;2933:9321;2934:9322;2935:9322;2937:9323,9324;2938:9436,9323,9324;2941:9329;2942:9306,9307;2943:9331,9328,9330;2944:9328,9330;2945:9326;2946:6064;2947:9362,9326;2948:9362,2842,1206;2949:9362,9326;2950:9362,2842,1206;2951:9308;2952:9308;2953:9308;2962:9364,9365;2963:8070;2964:6064;2965:8070;2966:6064;2967:6064;2968:6064;2969:12301;2972:9368;2973:9369;2974:9460;2976:9462,9460;2977:6064;2978:9370;2979:9371;2987:9466,9463;2990:9468;2991:9471;2994:9472;3002:9371;3022:9507;3042:9523;3062:9530,9528;3065:6488;3082:9564;3083:9554;3084:9562;3085:9561;3086:9575;3087:9553;3088:9560;3089:9568;3090:9579;3091:9547,4739,4740;3092:9565,4739,4740;3093:9552,4739,4740;3094:9581,4739,4740;3095:9546;3096:9559;3097:9569;3098:9574;3099:9578;3100:9542;3101:9570;3102:9555;3103:9548;3104:9571;3105:9576;3106:9543,750;3107:9563,750;3108:9566,750;3109:9550,750;3110:9556,750;3112:9544,750;3113:9558,750;3114:9573,750;3115:9577,750;3116:9545;3117:9567;3118:9551;3119:9557;3120:9580;3121:9629;3122:9628,9629;3123:9618,9594;3124:9619,9595;3125:9620,9596;3126:9606,9593;3127:9621,9597;3128:9590,9589,9591,9592;3129:9621,9597,9590,9589,9591,9592;3161:9978,8443;3181:10005;3182:10005;3201:10022,10005;3221:3252;3261:5165;3281:5061;3301:10414,5098;3341:10420;3361:10438,16313,16314;3363:11516;3364:10439;3365:10440,10439;3368:10443;3369:10649,10441;3370:10649,10441;3371:10443;3372:10442;3373:10454;3374:10589,10455;3375:3827,3857,1708;3376:10459;3378:10458;3385:10467;3402:10467;3442:10509,10511;3443:10551;3444:10556;3446:10466,10556;3447:10556;3449:10445,10444,10563,10564,10565,10566;3452:10552;3461:10445,10444,10563,10564,10565,10566;3463:10515;3481:10515;3501:10593;3502:10593;3504:10643;3506:10597;3507:10597;3510:10599,10598,10600;3511:10610,10599,10598,10600;3512:10589,10455;3513:10621;3514:10622;3517:10538,10539,10540,10541;3518:10538,10539,10540,10541;3520:10699;3521:10639,10641,10640;3522:10642,10639,10641,10640;3523:10682;3524:12242;3525:10682;3526:10789;3527:10660,10661;3528:10465,10663,10662;3541:10539,10538,10540,10541;3542:10540,10538,10539,10541;3561:10541,10538,10539,10540;3562:10678,10538;3563:10680,10539;3564:10679,10540;3565:10681,10541;3566:10447,10446;3568:10695,10691,10692,10693,10694;3569:10712,10695,10691,10692,10693,10694;3570:10712;3601:10717,10715,10722,10718;3602:10834,10831,10832,10714;3621:10738,10834,10831,10832,10714;3627:10755,10753,10754;3628:10757,10759;3629:10789;3630:10789;3632:10789;3633:10789;3634:10789;3635:10789;3637:10789;3638:10792,11270;3639:4394,10507,4384;3640:10793,11283;3641:10559,4407,4392;3642:10794,11282;3643:10559,4407,4392;3644:4394,10507,4384,10559,4407,4392;3645:4394,10507,4384,10559,4407,4392;3646:4394,10507,4384,10559,4407,4392;3647:4394,10507,4384,10559,4407,4392;3661:10819;3741:10958;3761:11018;3764:11018;3781:11103,11018;3782:11103,11018;3783:12366;3785:11020,11018,11022,11040;3786:11020,11018,11022,11040;3787:11103;3788:11103;3791:11020,11018,11022,11040;3792:11040;3802:10999;3803:11040;3804:11040;3822:11058;3824:11080;3825:11079;3841:11102,9368;3842:3825;3843:11471,3825;3845:11107,11104,11105,11106;3861:11109;3881:11113,11112;3882:11114;3883:11132,11131;3884:11116;3902:11127;3903:752;3904:11119;3905:11125,11119;3907:11126;3908:11133,11107,11104,11105,11106;3909:11141,11242,11243;3912:11136,11243,11141,11242;3913:11136,11243;3914:11162,11136;3921:11142,5054;3922:11143;3923:11146,11143;3924:11148,11147,11149;3941:11162;3961:11522,11617,11169,11172,11173;3962:11522,11179;4005:11617,11169,11172,11173,11522;4021:11227;4022:10575;4023:10575;4024:11231,11230;4041:11242;4061:11266;4062:11267,11266;4063:11268,11269;4083:7910,3577,6037;4084:11172,11173;4101:11503;4102:11503;4103:11515;4104:11513;4105:11514;4106:11512;4107:11174;4108:11515;4109:11513;4110:11514;4111:11512;4112:11174;4113:11516;4114:11516;4115:11516;4116:11516;4117:11516;4118:11516;4119:11516;4121:11286;4122:11286;4123:11078,11309;4126:11312;4127:11462;4129:11462;4130:11462;4134:11312;4135:11463;4136:11313;4141:11316;4142:11316;4143:11318;4144:11315;4146:11319,11318;4148:11315;4161:5465;4181:10789;4183:11366;4184:11367,11366;4186:11368;4201:11412,8846,11405,11413;4221:11516;4222:11516;4223:11368;4244:10561;4245:10561;4264:11446;4265:11463;4267:11466;4281:11463;4282:11464,11465;4283:11467;4284:11186,11188,11185,11184;4286:11468;4289:11478,11479,11480;4290:11504;4291:11509;4292:11568,11569,11570,11510;4293:12230,12234;4294:12235,12236;4295:11325;4296:11470;4297:11472;4298:11472;4300:11477;4301:11476;4322:11464,11465;4343:11516;4381:11188,11185;4382:11185,11184;4383:11186,11185;4384:11186,11184;4385:11186,11188;4386:11184,11188;4401:11516;4402:11583;4403:11516;4441:11682,5646;4442:11682,5646;4443:11516;4444:11516;4445:11516;4446:11516;4447:11516;4448:11516;4449:4306;4450:11727,11725,11724,11723;4451:11818;4461:11516;4462:11516;4463:11754,11752,8424,11732;4464:11516;4465:11516;4466:11516;4467:11516;4481:11754,8411,11733,11952;4482:11754,11734,11564,11753;4483:11754,11567,11751,11736;4484:11754,11737,11951,11563;4491:11804,15722;4492:15722;4493:8594;4494:8594,19020;4496:11837,11018;4502:11829;4503:11830,11831;4504:11834;4505:12566,12567;4506:12565,12566,12567;4507:11833,11835;4508:11844,11833,11835;4509:11844,11833,11835;4510:11843,11844;4511:11843,11844;4512:11912,11914,11948,11947,11949;4513:11955,11953,11954;4542:11886;4561:12235;4581:12060;4601:9308;4602:9308;4603:9308;4604:9308;4605:9308;4606:9308;4642:12288,12291;4661:12230;4681:12289;4722:12289;4723:12242,12289;4725:12292,12289;4726:12284,12283;4727:12289;4728:12242,12289;4729:12262,12263;4730:12242,12289;4731:12292,12289;4732:12289;4733:12242,12289;4734:12286;4735:12287;4742:12336,12335,12337,12219;4743:12339,12300,12323,12324;4762:12350,12349;4763:12346,12341,12342,12343,12347,12355;4764:12352;4765:12437,12352;4767:12356;4768:12358;4771:12368;4781:3577;4782:3577;4783:6989,6990;4784:12293,6991,6265;4785:6989,6990;4787:12402;4788:12740,12741;4801:12430;4802:12431;4803:12432;4804:12434;4805:12435;4806:12436;4807:12433;4808:12438,12284,12283;4809:12444;4810:12445,12444;4812:14338,14339;4813:14338,14339;4821:12467;4822:18598,7228;4862:12530;4864:12525,12524;4865:12467;4867:12730,12533,12534,12712;4882:12558;4883:12558;4903:12562;4907:12445;4941:12562;4962:12647,12648;4963:12646,12649;4970:12622,12623;4971:12627;4972:12638;4973:12638;4974:12630;4976:12642;4982:12345;4983:12652,12345;4986:12663;4987:12663;5001:12345;5002:12770,12345;5022:12724;5023:12724;5041:12708;5042:5075;5043:5075;5044:5075;5045:5075;5046:5075;5047:12710;5048:12724;5049:12724;5050:12721,12724;5051:12721,12722,12723;5052:5075;5056:12733;5057:12733;5059:12738;5060:12739;5061:15885,15883,15882;5062:12732;5063:12731,12735,12363,12734;5064:12765,12766,12768;5065:12411,12412;5067:12731,12735,12360,12736;5068:12731,12735,12360,12753;5083:12771;5084:12771;5085:12813;5086:12822;5087:12829;5088:12785,12925;5089:12780;5096:12807,12814;5097:12815;5098:12815;5103:12812;5122:12845;5123:12842,12829;5124:12812,12655,7078,7910;5125:12845;5127:12848,12847,12806;5128:12842;5141:8203,8204,8165;5143:8211,8214;5144:7077,7079,7075,7081;5145:8203,8204,8165;5146:7077,7079,7075,7081;5147:12884;5148:8211,8214;5149:12886,12887,12888,12885;5150:11315;5151:12942,12946;5152:12886,12887,12888,12885;5153:12894;5154:12900;5157:12922,12907;5158:12907,12922;5159:12906,12907;5160:12923;5161:12923;5163:12928;5165:12906;5166:12871,12607,12938,12735;5167:12871,12607,12938,12753;5168:12954,12955;5181:12956,12957;5202:13140;5203:13140;5206:13156,13157,13155;5210:13202,12900;5212:13174;5213:13176;5214:13172;5216:13186,13194;5217:13190,13186,13194;5218:13320,13357,14047;5219:13187,13195;5220:13191,13187,13195;5221:13320,13356,14047;5222:13188,13197;5223:13192,13188,13197;5224:13320,13356,14047;5225:13189,13196;5226:13193,13189,13196;5227:13320,13354,14047;5228:12807,12814;5229:13186,13194;5230:13190,13186,13194;5231:13187,13195;5232:13191,13187,13195;5233:13188,13197;5234:13192,13188,13197;5235:13189,13196;5236:13193,13189,13196;5237:13193;5238:13193;5241:12886,12887,12888,12885;5242:13207;5243:13180;5245:12891,12896,12897,12898,12899;5246:13313;5247:16974,12655,11562,16973;5248:13347,16974,12655,11562,16973;5252:13347;5253:13347;5262:13250;5263:13251;5264:13251;5282:13289;5283:7937,7936,7935;5284:3853,3855,7941,7945;5301:7937,7936,7935;5302:3853,3855,7941,7945;5305:13351;5306:13352;5307:13350;5341:13471,13448,13450,13451;5342:13469;5343:13471,13448,13450,13451;5344:13470;5361:13507;5381:14523,13542;5384:13523;5385:13562;5386:13545,13546;5402:12840;5403:12841;5404:12843;5406:12843;5407:12841;5408:12840;5421:13545;5441:16114;5461:13585;5462:13585;5463:13585;5464:13624,13585;5465:13624;5466:13752,13626;5481:12737;5482:13702;5501:13703;5502:18597;5504:12844;5505:14610;5507:12844;5508:12843;5509:12841;5510:12840;5511:14610;5513:12844;5514:14628,14619;5515:13725;5517:12844;5518:14048,8170,14341,18240;5519:14048,8170,14341,18240;5521:12844;5522:13761,12287;5524:12844;5525:18250;5526:18539,18501,18540;5527:22201;5531:13761;5533:12815;5534:13815;5537:14619;5538:14628,14619;5541:13850;5544:13853;5545:13872;5561:13892;5581:14547;5582:13920;5721:15209;5724:14381;5725:14395,14396;5726:14544;5727:14544;5741:15750;5761:14540;5762:14542;5763:14546;5781:14613;5801:14644,14645;5802:14644,14645;5803:14610;5804:14610;5805:14646;5841:14647;5842:14648;5843:14649;5844:14650;5845:14625;5846:14625;5847:14651;5848:14679;5861:14872,14679;5862:14872;5881:16189;5882:11515;5883:11513;5884:11514;5885:11512;5886:11174;5887:11515;5888:11513;5889:11514;5890:11512;5891:11174;5892:17522;5893:17542;5901:15042,15043;5902:15044,15042,15043;5903:15042,15043;5904:15044,15042,15043;5941:15314,13156,13157,13155;5942:15328,15209;5944:14872;6001:15208;6002:15710;6021:15785;6022:15454,15447,15448;6024:15767;6026:12359,11128,10562,10560;6027:15766,15803;6028:15788;6029:15788;6030:15790;6031:14047;6032:14342;6041:15736;6061:15914;6062:15917;6063:15921;6064:15911;6081:15920;6082:15920;6083:15919;6084:15913;6085:15908;6086:15908;6087:15915;6088:15916;6089:15916;6101:15922;6102:15923;6103:15923;6122:15844,15845;6123:2449,15851;6124:15826;6125:15826;6127:15842,15843;6128:2449,15852;6129:15826;6130:15826;6133:15847;6134:15848,15849;6135:15850;6142:15874,15924;6144:15850;6145:15868;6146:15876,13852;6147:15876,13852;6161:15878,15881;6162:15879;6163:15880;6164:15884;6181:15998;6185:16003,16001,16002;6186:16003,16001,16002;6261:16115,15998;6281:15998;6283:16190;6284:16192;6285:16115;6301:16205;6321:16209;6322:16210,16209;6323:16209;6324:16210;6341:16262;6342:16262;6343:16263,16262;6361:16282;6362:16282;6363:16283,16282;6364:16283;6365:16306;6381:16208;6382:10338,5101;6384:16306;6385:16307,16306;6386:16307;6387:16310;6388:16311,16310;6389:15044;6390:15044;6391:16310;6392:16311;6393:16312;6394:16332;6395:16333;6421:16581;6441:5481;6442:5490;6462:16602;6481:16603;6501:16662;6502:16663;6504:16645,16646,16647,16648,16649,16650;6521:17009;6522:17008;6543:16783,16746,16764,16763,16765;6545:16746;6546:16746;6547:16746;6561:5881;6563:16784;6564:16790;6566:12630;6568:16785;6569:16786;6570:16787,16786;6571:16742,16745,16744,16743;6581:4369;6582:16869;6583:16870;6584:16871;6585:16872;6601:16888,16872;6602:16663;6607:16967,16970,16968,16969;6610:12207,7974,8932;6621:16972,16976;6622:16991;6624:16991;6642:11370;6643:17010;6644:17011;6645:17012;6646:11382;6661:17117;6662:17118,17117;6681:17125;6701:17124;6741:17422;6781:17422;6801:17306;6804:17310,17309;6821:17322;6824:17332,17329,17331,17330;6825:17326;6826:17327;6827:17328;6844:17346,17345;6845:17346;6846:17353;6861:12359,3860,3575,17411;6862:12359,3860,3575,17411;6881:17423;6901:17442;6921:16762;6922:16782;6941:17503;6942:17502;6943:17504;6962:17197,1179;6981:10441;6982:17542;6983:17662;6984:17662;6985:17522;7001:17626;7002:17642;7003:18904,18956;7025:17197,1179;7026:17643;7027:17689;7028:17684;7029:17693,17696;7041:17693,17696;7043:17662;7044:17703,17702;7045:17662;7061:17735;7063:17735;7066:17760;7067:17781,17757,17761,17762,17763,17764;7068:17756;7070:17756;7161:17850;7162:17849;7163:17690;7164:17905;7165:17906;7166:17907;7167:17908;7168:17691;7169:17900;7170:17901;7171:17902;7172:17903;7201:11129;7223:17422;7224:17422;7321:3712,3713;7341:15997;7342:15997;7361:18142;7362:18143;7363:18144;7364:18145;7365:18146;7366:18147;7381:18148;7382:18148;7383:18152,18151;7385:17306;7386:17423;7401:18206;7402:18207;7421:18142;7422:18143;7423:18144;7424:18145;7425:18146;7426:18147;7427:18206;7428:18207;7429:18250;7441:18261;7463:18299;7483:18332,18335,14344,12938;7484:18333,18335,14344,12753;7485:18334,18335,14344,12735;7486:17332,17329,17331,17330;7488:18426;7489:18426;7490:18422,16663;7491:18422;7495:18423,16663;7496:18423;7498:18356;7499:18357;7500:18358;7501:18359;7502:18360;7503:18361;7504:18362;7505:18363;7506:18364;7507:18401;7508:18513,18401;7509:18489,18488,18492;7541:5942;7563:18590;7564:18591,18590;7581:18603;7582:18604;7583:18601,18605;7602:18624,18622,18623;7603:18626,18625;7604:18628,17203;7624:18719;7625:18687;7626:9264;7627:14344,11370;7628:15416;7629:18688;7630:12360;7631:18818,18663,18629,18670;7632:18703;7633:18703;7634:18704;7635:18705;7636:18708,18952,18953,18954,18955;7639:18819;7640:18752;7641:18752;7642:13180,8836,14047,12360;7643:18753,18775;7644:18792,18753,18775;7645:13724;7646:12800,18335;7647:18804,18749,18799,18792;7648:18753,13180,8836,14047,12360;7649:18769;7650:18770;7651:18771;7653:12359;7654:12359;7655:12359;7656:12359;7657:12359;7658:12359;7659:12359;7660:12351;7661:12330;7662:15293;7663:15292;7664:13317;7665:8586;7666:18804,18749,18799,18792;7667:12800,18335;7668:18746,18880;7669:18746,18880;7671:12302;7672:12303;7673:13329;7674:13328;7675:13327;7676:13326;7677:12353;7678:12354;7701:18946;7703:18336;7704:18950;7721:18958;7722:18922;7725:18904,18956;7726:18958;7728:18959,18960;7730:18961;7731:18962;7732:19020,18961,18962;7733:18947;7734:18947;7735:18969,8973;7736:18944,3356,3857;7737:18945;7738:18972,8973;7781:19003;7782:19003;7783:19002;7784:19002;7785:19016;7786:17771,19017,18563,18564;7787:19018,17771,19017,18563,18564;7788:20558;7789:20558;7791:2592;7792:2592;7793:4306;7794:4338;7795:14047;7796:14047;7798:4306;7799:4338;7800:14047;7801:14047;7802:2592;7803:4306;7804:4338;7805:14047;7806:14047;7807:2592;7808:4306;7809:4338;7810:18706;7811:14047;7812:14047;7813:2592;7814:4306;7816:19023;7817:4338;7818:14047;7819:14047;7820:2592;7821:4306;7822:4338;7823:14047;7824:14047;7825:14047;7826:2592;7827:4306;7830:19025;7831:4338;7832:14047;7833:2592;7834:4306;7835:4338;7836:14047;7837:14047;7838:18706;7839:19033;7840:19034;7842:4589;7843:19036,4589;7846:19064;7847:19064;7848:18412;7849:19069,19070;7850:19071;7871:20558;7872:20558;7873:20558;7874:20558;7875:20558;7876:20558;7881:2309;7882:2314;7883:5739;7884:8185;7885:15564;7886:19213;7887:19213;7888:19213;7889:3240;7890:3486;7891:3835;7892:7945;7893:12644;7894:4363;7895:4375;7896:9313;7897:11590;7898:15994;7899:5134;7900:11407;7901:4582;7902:5117;7903:11404;7905:19338;7907:19228;7921:19213;7922:19322;7923:19322;7924:19322;7925:19322;7926:19338;7927:19277;7928:19257;7929:19267;7930:19182;7931:19182;7932:19182;7933:19182;7934:19182;7935:19182;7936:19182;7937:19423;7938:19424;7939:12644;7940:19182;7941:15564;7942:15994;7943:11404;7944:19443;7945:19452;7946:11325;7981:19182;8042:19574;8043:19575;8044:19576;8046:19579;8047:19585;8048:19586;8050:19591;8051:19592;8052:19593;8053:19716;8054:19721;8055:19722;8056:19717;8057:19718;8058:19717;8059:19718;8060:19716;8061:19718;8062:19716;8063:19717;8064:19720;8065:19722;8066:19721;8067:19724;8068:19721;8069:19723;8070:19720;8071:19724;8072:19719;8073:19724;8074:19719;8075:19722;8076:19720;8077:19723;8078:19719;8079:19723;8080:20559;8081:19725;8102:19598;8103:19599;8104:19600;8107:19602;8108:19603;8109:19604;8111:19610;8112:19611;8113:19612;8117:19606;8118:19607;8119:19608;8123:20559;8124:19725;8142:19614;8143:19615;8144:19616;8146:19618;8147:19619;8148:19620;8149:19850;8150:19851;8153:20017;8154:20559;8155:20559;8156:20559;8157:19725;8158:19725;8159:19725;8160:20559;8161:20559;8162:20559;8163:19725;8164:19725;8165:19725;8181:12740,12741;8183:19802;8184:22637,19813;8185:22637,19815;8186:22637,19814;8187:22637,19816;8188:22637,19817;8189:22637,19818;8190:22637,19819;8191:22637,19820;8192:22637,19821;8193:19807;8194:19807;8195:19698,19699,19700;8196:19858;8201:19883,19881,19880;8221:19805;8222:19933;8223:19933;8224:19806;8225:19803;8227:19973;8231:20087;8232:20019;8234:19775;8235:20023;8236:20022;8238:19701,19702,19703;8239:19704,19705,19706;8240:19707,19708,19709,19710,19711,19712;8241:18944,3575,3857;8242:18944,4234,3857;8243:19858;8246:19858;8249:16885;8251:20028;8252:20029;8253:20085;8255:20027;8256:7972;8257:20025;8258:18746,18880;8266:20256;8267:20256;8268:20256;8269:20256;8273:8724;8277:20373,20376;8278:20375,20374,20377;8279:20394,20395,20396;8282:20379;8283:20385;8284:20378;8285:20401,20378;8287:20405,20394,20395,20396;8288:20383;8289:19213;8290:20558;8291:20558;8292:19213;8293:19322;8294:20558;8295:20558;8296:19322;8297:20559;8298:19725;8299:20559;8300:19725;8301:20402,20384;8302:20384;8303:20415,20402,20384;8305:20415;8308:20461;8309:20453,20455,20454,20456;8310:20457,20458,20459;8311:20492,20494,20490,20496;8312:20493,20495,20491,20497;8313:20467;8314:20463,20453,20455,20454,20456,20457;8315:20464,20465;8316:20464,20465;8317:20424,20452;8318:20404;8319:20404;8321:20466;8322:20605;8323:20404;8324:20404;8332:14344,20513;8333:14344,20513;8341:14344,20514;8342:20514,14344;8348:20514;8349:14344,20513;8351:14344,20514;8352:20515;8361:20513;8362:20513;8363:20514;8364:20515;8365:20519;8367:20558,20559,20560;8368:20558;8369:20560;8370:20559;8371:20560,20559,20558;8372:20558;8373:20604;8374:20559;8375:20560;8376:20464,20465;8377:20464,20465;8378:20464,20465;8379:20464,20465;8380:20464,20465;8381:20464,20465;8382:20464,20465;8383:20560;8384:20559;8385:20560,20559,20558;8386:20558;8387:20560;8388:20560,20559,20558;8389:20558;8390:20559;8391:20559;8392:20559;8393:20559;8394:20559;8395:20559;8396:20559;8397:20559;8398:20559;8399:20558;8400:20558;8401:20558;8402:20558;8403:20558;8404:20558;8405:20558;8406:20558;8407:20558;8408:20558;8409:20605;8410:7069,7068,7067,7070;8411:7069,7067,7068,7070;8412:20610,20611;8413:20606,20607,20608;8414:12840;8416:20612,12840;8418:20606,20607,20608;8419:14256;8420:14256;8421:20613,20614;8422:20606,20607,20608;8425:20606,20607,20608;8426:20558;8427:20558;8428:20558;8429:20558;8430:20558;8431:20558;8432:20558;8433:20558;8434:20558;8435:20558;8436:20559;8437:20559;8438:20559;8439:20559;8440:20559;8441:20559;8442:20559;8443:20559;8446:20644;8447:20644;8466:21377;8467:21377;8469:21383;8470:20741;8471:20742;8481:21144,21145;8484:21155;8485:21155;8492:2840;8493:2840;8494:3575;8495:3575;8496:20806,14530,8545,6451;8497:20807,7079,19440,20452;8498:20943,20803;8499:12359;8500:12359;8501:20941;8502:20942;8503:3820;8504:3820;8505:8831;8506:8831;8507:21143,20810;8508:20810,23024;8509:8836;8510:8836;8511:2318;8512:2318;8513:2319;8514:2319;8515:4304;8516:4304;8517:1251;8518:1251;8520:6450;8521:6450;8522:14529;8523:14529;8524:5095;8525:5095;8526:12210;8527:12210;8528:6887;8529:6887;8532:2840;8533:2840;8534:21165,21158;8535:20947;8536:21751;8537:20945;8538:20948;8539:21249;8540:20939,7936;8541:20940,12644,7966,3486;8542:3576;8543:3576;8544:20928,20875,20863,20858;8545:3860;8546:3860;8548:20802,20800,20801;8549:2447;8550:2447;8551:3932;8552:3985;8553:3985;8554:3935;8556:20884,20868,20861,20865;8557:20885,20867,20864,20860;8558:20886,20873,20862,20858;8559:20928,20882,20865,20859;8560:20927,20876,20861,20865;8561:20926,20874,20862,20858;8562:20929,20882,20860,20864;8565:19725;8566:19725;8567:19213;8568:19322;8569:20256;8570:20256;8572:20802,20800,20801;8573:20802,20800,20801,21508;8574:20802,20800,20801,21515;8575:20949;8576:20949;8578:20951;8579:21229;8580:4625;8581:4625;8582:8831;8583:8831;8585:21027,21024;8586:9061,8150;8587:21028,9061,8150;8588:4234;8589:4234;8590:4304;8591:4304;8592:20926,20877,20860,20864;8593:20927,20879,20859,20863;8594:20928,20878,20860,20865;8595:21229;8596:20928,20876,20861,20859;8598:21029;8599:21032;8600:8170;8601:8170;8602:20932,20879,20859,20862;8603:20933,20876,20858,20862;8604:3530;8605:3530;8606:21042;8607:8544;8608:8544;8609:14529;8610:14529;8611:12209;8612:12209;8613:6887;8614:6887;8615:13935;8616:13935;8620:21112,21103,21104,21105,21106,21107;8621:20932,20877,20861,20863;8622:20929,20877,20860,20864;8623:20930,20878,20858,20862;8624:20931,20881,20865,20861;8625:20932,20876,20858,20861;8626:20928,20879,20858,20864;8627:20929,20877,20860,20864;8628:20930,20878,20858,20862;8629:20931,20881,20865,20861;8630:20932,20879,20859,20862;8631:20927,20877,20860,20864;8632:20926,20875,20861,20865;8633:20933,20874,20859,20863;8634:20932,20874,20860,20862;8637:20928,20881,20862,20864;8638:20929,20881,20861,20865;8639:20930,20882,20863,20859;8640:20927,20875,20858,20862;8641:20928,20874,20860,20863;8655:20932,20877,20861,20863;8656:20929,20879,20859,20863;8657:20930,20881,20861,20865;8658:20931,20874,20860,20864;8659:20928,20882,20862,20865;8660:20932,20875,20863,20865;8661:20933,20875,20862,20858;8662:20926,20876,20860,20864;8663:20931,20878,20859,20863;8664:20932,20877,20861,20864;8665:20932,20878,20858,20860;8666:20933,20878,20861,20865;8667:20930,20879,20859,20863;8668:20931,20882,20858,20862;8669:20932,20881,20859,20864;8687:21251;8689:20885,20870,20859,20863;8690:20889,20871,20863,20859;8691:20885,20873,20858,20862;8692:20889,20872,20864,20860;8693:20885,20866,20861,20865;8694:20889,20869,20861,20865;8695:20889,20871,20859,20863;8696:20889,20868,20858,20862;8697:20888,20871,20860,20864;8698:20884,20872,20860,20864;8699:20884,20866,20859,20863;8700:20884,20873,20861,20865;8701:20888,20867,20858,20862;8702:20888,20870,20858,20862;8703:20884,20872,20860,20864;8704:20888,20869,20859,20863;8705:20890,20868,20861,20865;8706:20886,20869,20861,20865;8707:20890,20871,20860,20864;8708:20890,20870,20862,20858;8709:20886,20872,20859,20863;8710:20890,20867,20859,20863;8711:20886,20869,20861,20865;8712:20886,20866,20860,20864;8728:12360,18562,12800,12361;8729:21136,21137;8730:21138;8731:21143,20810;8732:20810,23024;8735:21147,21149,21148,21146;8736:21147,21149,21148,21146;8737:21245;8738:21166,21160;8739:21167,21161;8740:20944;8741:21139;8742:21136,21137,21138,21139;8743:21175;8746:21315,21314,21211;8748:21196;8749:21197;8750:21198;8751:21199;8753:21201;8754:21202;8755:21203;8756:21204;8758:21206;8759:21207;8760:21208;8761:21209;8762:21315,21314,21211;8763:8150;8764:21200,20858,20859,20860;8765:21210,20861,20862,20863;8766:21205,20864,20865,20858;8770:21749;8771:21750;8772:21250;8773:21248;8774:21252;8775:21253;8776:21255;8777:21256;8778:21257,8956,9061,15992;8779:21259,14344,11178,12364;8780:21263,15564,4265;8781:21260,3853;8782:21262,14342,14048,14227;8783:21265,12655,12810;8784:21230;8785:21258,8956,8152,12804;8786:21261,3855;8787:21264,15564,4265;8789:21232,18562;8790:21237,18562;8791:21220;8798:12928;8799:8150;8801:21221;8802:21221;8804:21378,7079,19440,20452;8805:21379,7936;8806:21380,12644,7966,3486;8807:21382,14344,11178,12364;8808:21384,14342,14048,14227;8809:21381,12655,12810;8810:21385,14530,8545,6451;8811:21436;8812:21436;8813:21436;8814:21436;8815:21438;8816:21438;8817:21438;8818:21438;8819:21436;8820:21436;8821:21436;8822:21436;8823:21438;8824:21438;8825:21438;8826:21438;8829:21514,12753,12735,20407;8830:21436;8831:21436;8832:21438;8833:21438;8834:21436;8835:21436;8836:21436;8837:21436;8838:21436;8839:21436;8840:21438;8841:21438;8842:21438;8843:21438;8844:21438;8845:21438;8846:21436;8847:21436;8848:21436;8849:21436;8850:21436;8851:21438;8852:21438;8853:21438;8854:21438;8855:21438;8856:20807,7079,19440,20452;8857:21534;8858:21535;8859:21533;8860:21545;8861:21545;8862:21100;8863:21100;8864:21100;8865:21100;8867:21557,21558,21559,21571,21574,21576;8869:13351;8876:21100;8877:21100;8878:21100;8879:21100;8880:21100;8881:21100;8882:21100;8883:21711,21557,21558,21559,21571,21574;8893:8564;8897:21921;8898:21920;8899:21925;8900:21926;8901:22264;8902:22265;8903:21815,21829,21833,22178,22143;8904:21815,21829,21833,22163,22145;8905:21928,16714;8906:21928,16681;8907:21928,16683;8908:21928,16722;8909:21928,16697;8910:21928,16710;8911:21928,16703;8912:21928,16735;8913:22381,16714;8914:22381,16681;8915:22381,16683;8916:22381,16697;8917:22381,16710;8918:22381,16671;8919:22381,16703;8920:22381,16735;8921:16006,16203,13423,22338;8922:21985,21928,16714,16681,16683,16722;8923:22382,22381,16714,16681,16683,16697;8924:21946,21937,21936,21935;8925:21938;8926:16716,16717;8927:16716,16717;8928:21939;8929:22115,16716,16717,16680,16676,16685;8930:22115,16716,16717,16680,16676,16685;8931:16680,16676;8932:16685,16684;8933:16723,16724;8934:16696,16692;8935:16713,16712;8936:16702,16705;8937:16736,16737;8938:16680,16676;8939:16685,16684;8940:16696,16692;8941:16713,16712;8942:16673,16672;8943:16702,16705;8944:16736,16737;8946:22139;8947:11371,12810,14342,15407;8948:21983,11371,12810,14342,15407;8949:21982;8950:22224,20520,14344;8951:22047,16715,16719,16718;8952:22047,16675,16678,16679;8953:22047,16682,16687,16689;8954:22047,16725,16728,16729;8955:22047,16691,16694,16695;8956:22047,16711,16709,16708;8957:22047,16670,16668,16669;8958:22047,16704,16699,16701;8959:22047,16734,16732,16733;8960:22047,16715,16719,16718,16675,16678;8961:21987,21988,21989,22014;8962:22226;8963:22227;8964:22228;8965:22229;8966:22049,21984;8967:22050,21984;8968:22051,21984;8969:22052,21984;8970:21984,22094;8977:22115,21939;8978:22115,21939;8979:21833,21829;8980:21833,21829;8981:22263;8985:22227;8986:22226;8987:22228;8988:22229;8989:22049,22046,22048;8990:22050,22046,22048;8991:22051,22046,22048;8992:22052,22046,22048;8993:22262;8994:22048,22138,13512;8995:22056,22048;8996:22056;8997:22056;8998:22056;8999:16720,16706;9000:16677,16674;9001:16686,16688;9002:16727,16726;9003:16693,16690;9004:16707,16721;9005:16698,16700;9006:16731,16730;9007:16720,16706;9008:16677,16674;9009:16693,16690;9010:16707,16721;9011:16667,16666;9012:16698,16700;9013:16731,16730;9014:16686,16688;9015:21986,22047;9016:22047,16715,16719,16718;9017:22047,16675,16678,16679;9018:21986,16682,16687,16689;9019:22047,16691,16694,16695;9020:22047,16711,16709,16708;9021:22047,16704,16699,16701;9022:22047,16734,16732,16733;9023:22216,22217;9024:21833,21829;9025:21833,21829;9032:22047,16670,16668,16669,16715,16719;9034:22349,22375,12360,20725;9036:22352,22375,12360,15407;9037:22353,22375,12360,20725;9038:22354,22375,12360,15407;9039:22358,22375,12360,15407;9040:22357,22375,12360,15407;9041:22356,22375,12360,15407;9042:22355,22375,12360,20725;9043:22350,22375,12360,15407;9044:22359,22375,12360,20725;9045:22360,22375,12360,15407;9046:22361,22375,12360,20725;9047:22365,22375,12360,15407;9048:22364,22375,12360,15407;9049:22363,22375,12360,20725;9050:22362,22375,12360,15407;9051:22432;9052:22435,22434;9053:22444;9054:22350,22374,12360,15407;9055:22359,22374,12360,15407;9056:22360,22374,12360,20725;9057:22361,22374,12360,15407;9058:22365,22374,12360,20725;9059:22364,22374,12360,15407;9060:22363,22374,12360,20725;9061:22362,22374,12360,15407;9068:22350,22374,12360,15407;9069:22359,22374,12360,15407;9070:22360,22374,12360,20725;9071:22361,22374,12360,14342;9072:22365,22374,12360,20725;9073:22364,22374,12360,15407;9074:22363,22374,12360,20725;9075:22362,22374,12360,15407;9077:22349,22373,12360,15407;9078:22352,22373,12360,15407;9079:22353,22373,15407,20725;9080:22354,22373,15407,20725;9081:22358,22373,15407,20725;9082:22357,22373,12360,15407;9083:22356,22373,15407,20725;9084:22355,22373,12360,15407;9086:22350,22373,15407,20725;9087:22359,22373,15407,20725;9088:22360,22373,15407,20725;9089:22361,22373,15407,20725;9090:22365,22373,14342,15407;9091:22364,22373,15407,20725;9092:22363,22373,14342,15407;9093:22362,22373,12363,15407;9094:22484;9095:22351,22376,14342,20725;9096:22366,22376,14342,20725;9097:22367,22376,14342,20725;9098:22368,22376,14342,15407;9099:22372,22376,14342,15407;9100:22371,22376,14342;9101:22370,22376,12363,14342;9102:22369,22376,12363,20725;9103:22351,22376,14342,20725;9104:22366,22376,14342,20725;9105:22367,22376,14342,20725;9106:22368,22376,14342,15407;9107:22372,22376,14342,15407;9108:22371,22376,14342;9109:22370,22376,12363,14342;9110:22369,22376,12363,20725;9111:22351,22376,14342,20725;9112:22366,22376,14342,20725;9113:22367,22376,14342,20725;9114:22368,22376,14342,15407;9115:22372,22376,14342,15407;9116:22371,22376,14342;9117:22370,22376,12363,14342;9118:22369,22376,12363,20725;9120:22520,12363,20725,12811;9121:12363,20725,12811;9122:12363,20725;9124:22525;9125:22525;9126:22526;9127:22526;9128:22527;9129:22527;9131:22528;9132:22528;9136:22529;9137:22529;9141:12844;9142:12844;9153:22484;9154:22595;9165:22593;9178:22600,12643;9179:22601,12422;9181:22602,12792;9182:22603,12775;9183:22604,12417;9184:22605,15086;9185:22606,15564;9186:22607,15088;9187:22608,15095;9188:22609,14104;9190:22610,13864;9191:22611,14046;9194:22612,13858;9195:22613,10646;9196:22614,15993;9197:22615,10725;9198:22616,16000;9200:22617,13444;9201:22620,13461;9202:22618,13446;9203:22621,13506;9204:22622,13422;9205:22623,13890;9206:22624,13757;9208:18331;9209:18329;9210:18330;9211:22524;9213:22524;9221:22523,22524;9222:22523,22524;9223:22523,22524;9224:22523,22524;9225:22523,22524;9226:22523,22524;9227:22523,22524;9228:22523,22524;9229:22708;9230:22682,12361,12360;9232:22682,7080,12361;9233:22719,12363,20725,12811;9234:22682,12359,12360,7080;9235:22682,12359,12360,7080;9236:22682,12359,12360,7080;9237:22682,14048,7080,14227;9238:22682,14048,7080,14227;9239:22682,14048,7080,14227;9240:22682,14048,7080,14227;9241:22682,12810,7080,15407;9242:22682,12810,7080,15407;9243:22682,12810,7080,15407;9244:22682,15408,7080,15407;9245:22682,15408,7080,15407;9246:22682,15408,7080,15407;9247:22723;9248:20515;9250:22727;9251:22733,22734;9257:22737;9259:4306,2604;9260:22892;9261:22892;9262:22892;9263:22892;9264:22892;9265:22892;9266:14047,3857;9267:2589,3371;9268:4338,3466;9269:22737;9270:22737;9271:22737;9292:22949;9295:22932;9299:22945;9300:22946;9301:22930;9302:22944;9304:22948;9310:22950;9317:22484;9318:22484;9320:22484;9321:22484;9324:23179;9325:23180;9326:23181;9330:23182;9331:23183;9332:23184;9333:22484;9334:22484;9335:22484;9336:22484;9337:22484;9338:20802,20800,20801;9339:23182,23183,23184;9341:22484;9343:22484;9362:23250;9364:23250;9365:23179,23180,23181;65593:190179,190180;65597:190181;65602:190307,190308,190309;65603:190186;65604:190187;65610:190232;76156:206159,206157;76160:206176,206170,206175;76240:206344,6291,206345;78088:209836;78089:209748,209836;78090:209748;78091:209778;78092:209748,209779;78093:209800,209748,209779;78124:209843;78127:209844;78132:209872;78133:209873;78134:209874;78142:209845;78143:209846;78145:209847;78146:209848;78147:209849;78148:209850;78149:209851;78261:210183;78270:210187;78307:210183;78676:210953;78699:210953;78823:211269;78830:211272,211293;79090:211814;79091:203754;79092:203755;79093:208860;79094:207972;79095:208185;79096:210177;79097:208800;79098:211813;79236:4600;79242:212347;79358:274483,274046,274045,274044,274047;79360:274463;79361:274483,274046,274045,274044,274047;79362:281147,281146;79363:281145;79364:274463;79365:212982;79366:268582,212792;79442:212792,268582;79492:21315;79495:21315;79535:213165;79624:213422;79677:283389,213526,213527;79678:283389,213526,213527;79939:215441;79945:216610;79946:216610;79947:215683;79948:215815;79949:215816;79950:215817;79951:215820;79952:215822;79953:215824;80001:4470,4471;80241:6040;80411:217609;80453:217609;80454:217737;81733:219776;81734:219778;81735:219803;81736:219404;81737:219405;81738:219406;81739:219399;81740:219401;81741:219402;81766:219929;81789:219928;81790:220170,220166,220167,220168,220169;81817:219937;81820:219938;81826:219488;81830:219490;81832:219491;81833:219454;81834:219486;81835:219487;81858:219957;81859:219958;81860:219959;81861:219520;81863:219519;81864:219518;81865:219514;81866:219515;81867:219517;81917:220214;81919:220216,220213;81947:220345;81949:220346;81951:220347;81952:220348;81953:220349;81954:220350;81955:220352;81956:220353;82084:221359,221361,221360;82135:221519;84137:226856;84138:226856;84147:21928,16714;84148:21928,16681;84149:21928,16683;84150:21928,16722;84151:21928,16697;84152:21928,16710;84153:21928,16703;84154:21928,16735;84155:22381,16714;84156:22381,16681;84157:22381,16683;84158:22381,16697;84159:22381,16710;84160:22381,16671;84161:22381,16703;84162:22381,16735;84163:16716,16717;84164:16680,16676;84165:16685,16684;84166:16723,16724;84167:16696,16692;84168:16713,16712;84169:16702,16705;84170:16736,16737;84171:16716,16717;84172:16680,16676;84173:16685,16684;84174:16696,16692;84175:16713,16712;84176:16673,16672;84177:16702,16705;84178:16736,16737;84179:22047,16715,16719,16718;84180:22047,16675,16678,16679;84181:22047,16682,16687,16689;84182:22047,16725,16728,16729;84183:22047,16691,16694,16695;84184:22047,16711,16709,16708;84186:22047,16734,16732,16733;84187:22047,16715,16719,16718;84188:22047,16675,16678,16679;84189:21986,16682,16687,16689;84190:22047,16691,16694,16695;84191:22047,16711,16709,16708;84192:22047,16670,16668,16669;84193:22047,16704,16699,16701;84194:22047,16734,16732,16733;84195:16720,16706;84196:16677,16674;84198:16727,16726;84200:16707,16721;84202:16731,16730;84203:16720,16706;84204:16677,16674;84207:16707,16721;84208:16667,16666;84210:16731,16730;84211:226698,226699;84212:227285,226698,226699;84213:276782,227285;84318:227687,227686;84319:227689;84330:227690;84377:227911;84395:228132;84396:228133;84397:228134;84398:228135;84399:228136;84400:228138;84401:228140;84402:228141;85712:7937,7936,7935;85713:7937,7936,7935;86574:277915,277917;86576:277936;86577:277958,277959;86585:253247;86611:277973;86612:277973;86613:278398;86614:278051;86615:279171;86616:279225;86620:279229;86667:279380,279379;86757:279505,279507;86758:279591;86776:2841;86777:235334;86784:279937,279991;86812:235509;86813:235510;86814:235518;86925:235645;86926:235470,235471;86927:235472;87288:280087;87295:280181;87346:236631;87451:280390;87492:280417;87494:280459;87760:280686;88756:280806;88757:284705,284150,284146;88758:284151,284705,284150,284146;88809:280608,280610;88812:238449;88813:238057;88884:238244,238245,238246;88917:238347;89001:238463;89013:238501,238503;89015:238507;89037:238385;89038:238517;89228:13755;89470:239609;90487:269944,269998;90647:267079,272973,253239,272974;90702:273642;90789:23250;90813:243203;90854:15564,15407;90865:273322;91316:246213;91317:270435;91488:238463;91497:246725,246721,246722;91500:249390,10597;91531:10597,249390;91538:246770,246725,246721,246722;91547:246770;91548:246778,246780;91564:10561,11590;91568:246683,246684;91569:246680;91607:246888;91608:238501,238503;91610:13755;91611:238507;91685:247238,246938;91688:274411,268573;91696:272936;91698:272936;91725:247805;91732:247816;91733:247817,247813,247818;91736:4536;91738:247824;91740:247826;91741:247857;91743:247839;91745:247839;91746:247862;91751:247877;91752:247886;91753:247883,247884;91754:247889;91755:247892;91758:247886;91772:247970;91775:279935,248002,248001;91777:248003,248004;91794:253249,274949;91862:267412;91881:273323;91883:268998;91899:248765;91900:248766;91904:248770;91905:248771;91920:730;91921:248930,730;91923:282028;92009:250725;92011:250775,269244,269246;92014:274586;92016:274287,274288;92017:274287,274288;92065:249692;92066:249694,249693;92069:249697,249696;92070:249698;92101:274795;92102:274795;92109:3371,2447,765;92110:730;92124:247857;92147:268997;92169:267079;92189:12404,12644;92317:272973;92328:250775,269244,269246;92335:253239;92343:250773;92344:250773;92415:251522;92421:268580;92433:250065;92434:279469;92446:251780,251781;92456:251983;92458:277507,251961;92459:251961,277507;92466:251924;92467:6635,6640,6634,251924;92468:6656,6635;92470:252665;92472:252665;92473:251918;92479:251941;92481:282416;92482:282421;92483:282422;92484:282418;92485:282420;92500:272974;92515:252670;92519:278462;92532:282419;92533:273832,273828;92550:252661;92551:252760;92553:6889,5469;92579:253152,252661,254871,263415,263418;92591:274411,268573;92592:274411,268573;92593:276087,276088;92609:253341;92644:273852;92682:253591;92683:253666,253595;92684:253597;92685:253596;92699:253152;92700:253152;92701:253152,252661,254871,263415,263418;92702:274617;92706:253710;92707:253711;92741:254378;92742:254545,254546,254547;92743:254392;92744:254548;92747:254676;92748:254676;92749:4358;92751:254552;92752:254553,4358,254552;92753:254553;92754:13459;92755:11135;92811:254432;92812:254432;92814:10008;92817:5739;92818:3855;92834:255658;92840:254584;92844:254663;92847:254841,254840;92850:257107;92858:254692;92859:281241,281242;92860:254584;92872:278543;92873:254870,254842;92878:254877;92894:255403;92909:255007,255010;92910:255155;92911:255007,4363,4405;92959:248975;92960:271220;93037:255875;93041:255941,255945;93044:255878;93045:256057,256061;93062:258661;93122:258661;93127:263227;93129:256892;93160:257128;93162:221257,221256,221259,221258;93165:258771;93176:213565,213562,213563,213566,213568,213567;93196:257517;93224:254432;93225:254432;93226:257685;93227:257685;93269:258323;93317:257941;93318:257942;93319:257945;93404:258296;93406:258323;93407:263227;93422:273772;93430:258530;93443:276067;93444:274151,274162;93450:258734,258735;93459:258771;93464:6071;93465:259357,258774;93510:274795;93521:270301;93546:259229,259226;93547:259268,263227;93551:274795;93552:258772;93567:274795;93568:259461;93572:8244;93574:259893;93601:258296;93604:260237;93606:260237,260244;93609:260247;93644:260347;93663:260452;93678:260518,259357,258774;93679:260518;93680:279469;93685:8244;93686:8244;93736:262357;93737:260881,260883,260880;93738:260881,260883,260880;93739:285357;93740:255658;93747:269944,260176;93759:251641,267289;93787:262640;93788:263972;93797:262668;93825:262802;93827:263028;93830:263029,263030;93831:262818;93833:262816;93834:262803;93862:262917;93927:254871,263415,263418;93948:263491,252661,254871,263415,263418;93951:263493;93963:285356;93971:263930;93976:263973,263972;94003:263993;94004:264011,3391;94013:264163;94050:264163;94212:264012,3383;94213:264013,3385;94214:264014,6048;94215:264015,5634;94216:264016,3390;94217:264017,3388;94218:264018,8951;94219:264019,5996;94220:264020,5540;94221:264021,11128;94222:264022,5541;94223:264023,15869;94224:264024,3491;94225:264025,2865;94226:264026,3485;94227:264027,3848;94228:264028,3484;94229:264029,5507;94230:264030,4384;94231:264031,4383;94232:264032,4381;94233:264033,6712;94234:264034,4373;94235:264035,7506;94236:264036,4380;94237:264037,8069;94238:264038,18662;94239:264039,5958;94240:264040,7349;94241:264041,2317;94242:264042,7358;94243:264043,7371;94244:264044,4252;94245:264045,4254;94246:264046,7284;94247:264047,5766;94248:264048,6263;94249:264049,7048;94250:264050,4245;94251:264051,4317;94252:264052,4313;94253:264053,10048;94254:264054,6264;94255:264055,4321;94256:264056,6050;94257:264057,3823;94258:264058,4623;94259:264059,6052;94260:264060,10592;94261:264061,5633;94262:264062,3827;94263:264063,6049;94264:264064,3824;94265:264065,9061;94266:264066,8949;94267:264067,9144;94268:264068,7922;94269:264069,9060;94270:264070,6041;94271:264071,7928;94272:264072,7942;94273:264073,3853;94274:264074,3837;94275:264075,7964;94276:264076,7943;94277:264077,11144;94278:264078,9366;94279:264079,7941;94280:264080,4396;94281:264081,4392;94282:264082,4393;94283:264083,4395;94284:264084,10501;94285:264085,10560;94286:264086,4852;94287:264087,10500;94288:264088,10514;94289:264089,10498;94290:264090,11590;94291:264091,16005;94292:264092,8174;94293:264093,5965;94294:264094,7378;94295:264095,8214;94296:264096,8210;94297:264097,8217;94298:264098,7391;94299:264099,8192;94300:264100,8201;94301:264101,8200;94302:264102,8189;94303:264103,8218;94304:264104,10050;94305:264105,10023;94306:264106,7063;94307:264107,10004;94308:264108,22246;94309:264109,4329;94310:264110,9998;94311:264111,10009;94312:264112,10052;94313:264113,10008;94314:264114,10042;94315:264115,7061;94316:264116,9224;94317:264117,12190;94318:264118,13457;94319:264119,9233;94320:264120,9088;94321:264121,13513;94322:264122,3387;94323:264123,18253;94324:264124,246948;94325:264125,12417;94326:264126,12416;94327:264127,7929;94328:264128,7969;94329:264129,12422;94330:264130,20549;94331:264131,12775;94332:264132,15872;94333:264133,7947;94334:264134,16023;94335:264135,10504;94336:264136,15996;94337:264137,18645;94338:264138,18587;94339:264139,18232;94340:264140,18631;94341:264141,10548;94342:264142,21277;94343:264143,15087;94344:264144,18258;94345:264145,15053;94346:264146,15094;94347:264147,15084;94348:264148,15075;94349:264149,15080;94350:264150,15092;94351:264151,15071;94352:264152,14130;94353:264153,14046;94354:264154,13864;94355:264155,10036;94356:264156,14108;94357:264157,22251;94358:264158,10025;94359:264159,14141;94360:264160,21340;94373:264356;94374:6635,264356;94375:6656,6635;94399:264360,264361;94434:2589;94435:2589;94438:6866;94440:264693;94441:264693;94465:6653;94466:5026,6652;94467:6653,6655;94468:6654,6653,6655;94472:264356;94473:5026,6652;94480:265065,262640;94481:265066;94485:265105;94486:265140;94487:265141;94488:265475;94490:265476,265105,265140,265141;94491:265782,265476;94497:265732,265734;94499:265747,265748;94500:265772,265773;94501:7810,265772,265773;94502:7811,7812;94503:7811,7812;94505:7813;94533:265357;94535:265358;94615:267223;94616:7810;94617:265738;94618:267178,267223;94668:269257;94679:265357;94680:265745;94734:265808,265806;94737:265810,265808,265806;94748:265821;94768:265837;94782:273323;94792:266158;94793:266254;94832:273798;94841:276067;94842:266157,266156,267266;94843:266161,266157,266156,267266;94858:266251,266252;94863:266253;94864:266254;94872:257685;94873:257685;94879:266424;94881:266425;94884:266426,265750,265751;94885:266427;94886:266424;94887:267256;94890:265837;94891:265837;94892:266428,267256;94893:266428;94894:265837;94895:276067;94896:266433;94897:266434;94907:268646;94923:266884;94925:266888;94926:266889;94927:272190;94928:267263,266888;94929:266891,6146;94930:276067;94931:266897;94961:267073;94963:267073;94968:267086;94972:267104;94973:267137;94974:4304,3575;94975:267091;94978:267272;94979:267298;94980:267138;94981:4304,3575;94982:267086;94983:267234;94984:267104;94992:267178;94997:268035,267234;94998:268036,268035;94999:267244;95027:253341;95036:267454,6994,267361,272448;95041:267413;95042:6995;95059:276066;95062:276066;95065:6529,6530;95066:274981,274975;95107:268507;95111:268192,267454,6994,267361,272448;95120:268341;95121:268344,268345;95123:268346;95124:268520,268506;95126:268359;95140:268484;95144:276065;95147:263931;95148:268421,263931;95156:268536;95161:251522;95162:769;95163:268521;95165:268505;95181:268516;95183:271892;95184:7964;95189:268579;95195:268540;95198:269000;95204:275521;95212:267414;95213:268548;95214:267415;95216:275443;95217:2840,267416;95219:276068;95248:274411,268573;95250:268518;95254:268586;95261:268632,268664;95267:268647,268633;95273:274373;95278:268705,265837;95288:268796;95293:268824,268796;95294:268824;95314:268801;95315:275994;95316:273323,273008,273304;95317:274396;95319:274412,268990;95326:268810;95327:268810;95328:268812;95330:268816;95378:273291,273292,273290;95379:274414;95380:273008;95384:213127;95418:265750,265751;95420:265750;95425:269257;95426:274975;95427:265750,265751;95428:269257;95433:269351;95494:269715;95495:269718,269715,269719;95507:269719;95561:271431;95562:265750,265751;95568:260176;95569:269920;95599:287992;95611:269998,251641,267289;95613:17028;95615:269997,17028;95621:270151;95642:269990;95646:270180;95664:270866;95682:284844;95697:271100;95748:2007;95769:14048;95770:2007;95773:270305;95774:277277;95775:270308,270309,270310,270311;95786:270340,2466;95787:270308,270309,270310,270311;95788:270343;95789:270333;95790:271972;95798:270339,270343;95799:270308,270309,270310,270311;95803:270436,270435;95805:277199;95809:270901;95810:270865;95816:270896,270897;95819:270896,270897;95882:268581;95883:271350;95884:271343;95885:210713;95912:271425;95913:271432;95925:271770;95926:271771;95928:271894,271898,271902,271912;95934:271611;95935:271612;95936:271613;95943:271620;95951:271629,271630;95955:271639;95957:271822,276101,271650,271657,271653,271654;95961:271432;95975:271823;95982:274971;95983:271777;95984:271778;95986:271779,281052;95988:276101,271650,271657,271653,271654;95991:271828;95992:271828;95999:271872;96003:271879;96009:271877;96010:255656,255657;96016:212792,268582;96018:271882,255667,255662;96025:271879;96026:3241;96027:271892;96060:271992;96063:272004;96075:272017,272018,272019;96076:272020,272022,272021;96077:273799,273798;96078:270308,270309,270310,270311;96081:4338;96082:272126;96083:272126;96084:281229,281228;96085:281229,281228;96088:272026,272027,272028;96103:271777;96104:271778;96105:271779,281052;96107:271793;96108:271776;96109:266888;96125:266888;96126:272190;96130:270302;96135:268582,212792;96137:281143;96138:281142;96139:281046;96222:6074,6077;96241:273015,273001;96246:273050;96252:273164;96260:273181;96262:273304;96264:274463;96294:273659;96301:274163;96302:274287,274288;96303:273857;96334:274028;96335:274029;96337:274077;96376:274041;96377:274041;96379:274077;96381:269000;96391:274268;96393:274286;96403:274289;96435:273296;96529:274725;96550:274795;96561:274800;96601:274958;96602:274964;96603:275730,274964;96609:274966;96616:274979;96628:275019,2619;96630:275022,5185,5184;96638:252665;96652:275022,4859;96656:2885;96659:275019,4770;96676:275646,274725;96770:277112;96772:276890;96773:276916;96774:276894;96775:277112;96776:277140;96781:275482;96782:275635,275636;96783:17125;96784:275706;96785:275706,275709;96786:275882;96800:273169;96822:275713,275716,275717;96825:275718;96873:247884;96874:275719,3470;96875:275720,4231;96876:275722;96877:275723;96898:275851;96899:275851;96957:275927;96971:275958;96979:275991;96984:277507,251961;96987:275996;96988:275997;96991:275991;96992:276087,276088;96998:276064;96999:276064;97001:276099;97003:276070;97005:276070;97006:276099;97007:276099;97009:276100;97010:276145,276100;97029:264501;97047:216616,216617;97048:216616,216617;97049:276235;97119:250065;97130:276894;97168:12800,18335;97169:18880;97173:276893;97176:18752;97177:276614;97179:13180,8836,14047,12360;97180:18753;97182:18753,18775;97183:18792;97184:12800,18335;97185:276785,276783,18792;97186:13724;97196:276916;97197:277129;97198:276893;97220:277119;97222:277198;97223:277128;97225:277135;97234:277158;97237:277196,277194,277195,277197;97242:277278,277279;97243:6653;97244:277267;97245:277269;97249:277284;97253:277331;97257:277329;97263:277505;97275:277566,277278,277279;97277:277976;97279:277653;97282:277665;97286:209843,209844,209845,209846,209847,209848;97287:251961,277507;97288:280438;97289:268518,280438;97290:268518;97291:281246,281300,8923;97292:281327;97326:277952;97327:273050;97328:277953;97329:277957;97331:277957;97332:277974,277953;97378:277972;97404:278097,278098;97411:22381,16722;97412:16723,16724;97413:16725,16728,16729;97414:16727,16726;97420:277986;97447:21928,16671;97448:16673,16672;97449:16670,16668,16669;97485:278079,278080,278081,278083,278078;97490:278091;97530:278186;97534:278191;97536:278194;97538:278201;97539:278225;97558:278242,278243,278244;97583:278265;97617:278402,278403,278404;97663:278515;97821:278744;97883:278836;97884:278868;97891:279020;97914:279045;97926:279048,279045;97977:279082;97985:279186;98025:281038;98027:279274;98028:279275;98042:279279;98046:279291,5188;98059:279386;98065:279331,279291;98067:279378;98069:279383;98071:279390,279389;98072:279385;98094:279394;98095:279395;98096:279378;98155:279472;98156:279481,279472;98189:279589,2625;98190:279595,279589;98191:279598,279595;98192:279601;98197:279821,279822;98203:279913;98208:279915;98209:279924,279915;98215:279934;98216:279996,279993;98219:279598;98223:280042;98230:3625,280042;98231:280092;98233:280203;98240:280099,279385;98245:280103;98246:280132;98247:280179;98248:280180;98282:280319;98283:280331,280330;98293:280369;98298:280375;98300:280392;98310:280394,280395,280396,280397,280398;98313:280403,280394,280395,280396,280397,280398;98321:280413;98323:280430;98326:280426;98338:274463;98342:280502,280679,280680;98387:280841,280839;98392:280831,280832,280834;98396:280502,280679,280680;98398:280831,280832,280834;98403:281023;98404:280502,280679,280680;98407:280911;98417:281014;98423:281030;98424:281031,281035,281036,281037;98427:281048;98435:281139,5416;98459:281240;98461:281243;98462:281241,281242;98471:281330;98476:274964;98477:281371,274964;98545:282065;98574:282338,750;98575:282346;98576:282380;98581:282400,750;98601:282423;98685:282712,18335,14344,12363;98731:280502,280679,280680;98738:280502,280679,280680;98739:280502,280679,280680;98815:284845;98823:287958,270866;98824:287959,270865;98887:274895;98888:274895;98889:274895;98890:274895;98891:274895;98892:274895;98893:274895;98894:274895;98895:274895;98896:274895;98897:274895;98898:274895;98899:274895;98900:274895;98901:274895;98902:274895;99049:286012,286011,286010;99050:286017,3371,159;99051:286008;99052:286009;99073:286069,286017,3371,159;99080:286075;99081:286104;99082:286075;99101:286104;99127:286205;99130:286215,286214;99131:286215,286214;99134:286176;99141:286200,286201,286202;99142:286204;99143:286209;99152:286259;99153:286269;99156:286326;99158:286355;99159:286339;99161:286325;99162:286360,286359,286358;99187:286415;99191:2592;99192:4306;99193:4338;99194:14047;99195:14047;99196:2592;99197:4306;99198:4338;99199:14047;99200:14047;99257:286647;99258:286648;99260:257107;99411:287505;"
-- Quests, die laut QuestieDB keinen Gegenstand brauchen: dort nichts Fremdes aus der Tasche anbieten
local OHNE = ";5;7;9;12;13;14;15;21;25;26;27;35;37;40;45;52;56;57;58;62;65;66;67;76;85;95;109;124;128;136;148;152;163;165;170;173;182;183;185;186;187;190;191;192;194;195;196;200;201;203;215;216;217;219;221;222;224;225;226;227;235;237;239;244;245;246;250;254;255;257;258;261;263;273;275;276;284;285;287;294;295;303;305;309;319;321;323;331;343;344;345;356;360;363;364;370;371;372;380;387;394;395;403;419;421;427;428;432;433;434;435;436;452;454;455;456;457;458;463;467;468;472;473;475;476;477;486;487;494;495;504;505;507;516;518;527;528;536;539;541;545;549;562;564;567;568;569;574;583;590;594;595;597;599;608;616;624;625;626;631;633;634;636;638;649;650;655;659;660;661;663;664;665;676;677;678;679;681;687;690;707;720;721;729;730;731;738;739;742;745;749;752;764;767;775;783;784;786;787;788;792;823;833;835;837;854;870;871;878;886;887;898;900;926;936;938;945;953;954;961;965;984;985;990;991;1000;1004;1012;1015;1018;1019;1021;1022;1025;1036;1037;1040;1041;1042;1043;1044;1047;1048;1053;1056;1057;1059;1061;1062;1063;1064;1068;1070;1071;1072;1075;1081;1085;1087;1090;1097;1098;1123;1125;1130;1132;1133;1140;1144;1147;1149;1159;1167;1168;1171;1172;1173;1175;1180;1181;1185;1190;1191;1198;1201;1222;1247;1248;1249;1250;1260;1264;1265;1266;1267;1268;1270;1271;1273;1274;1282;1284;1285;1286;1287;1301;1302;1324;1339;1361;1362;1363;1367;1368;1372;1382;1385;1386;1393;1394;1396;1418;1426;1427;1428;1431;1432;1433;1434;1437;1447;1448;1449;1450;1451;1453;1454;1455;1472;1477;1478;1483;1487;1488;1490;1505;1506;1507;1508;1509;1510;1522;1523;1528;1529;1530;1531;1532;1560;1638;1639;1640;1641;1642;1643;1645;1646;1647;1649;1650;1651;1652;1653;1658;1661;1679;1684;1685;1690;1691;1698;1699;1715;1716;1717;1718;1719;1758;1791;1793;1794;1798;1801;1818;1819;1823;1839;1840;1841;1859;1860;1879;1881;1883;1884;1885;1919;1939;1943;1947;1949;1950;1953;1955;1957;1958;1959;2039;2041;2138;2139;2158;2218;2238;2240;2259;2260;2278;2281;2298;2299;2300;2360;2378;2379;2380;2382;2398;2460;2519;2608;2621;2622;2681;2701;2702;2721;2742;2743;2744;2745;2755;2765;2769;2783;2784;2801;2842;2843;2844;2861;2863;2864;2866;2867;2872;2877;2902;2904;2923;2925;2927;2929;2931;2936;2939;2940;2954;2970;2975;2980;2981;2982;2983;2984;2985;2986;2988;2989;2992;2993;2995;2996;2997;2998;2999;3000;3001;3063;3130;3141;3321;3362;3367;3377;3379;3380;3382;3421;3441;3445;3448;3450;3451;3453;3454;3462;3483;3503;3505;3508;3509;3519;3567;3625;3626;3631;3636;3681;3701;3702;3721;3762;3763;3765;3784;3789;3790;3801;3821;3823;3844;3901;3906;3942;3981;3982;4001;4002;4003;4004;4081;4082;4120;4124;4125;4128;4131;4132;4133;4145;4147;4182;4185;4224;4241;4242;4243;4261;4262;4263;4266;4285;4287;4288;4321;4324;4341;4342;4361;4362;4363;4421;4485;4486;4487;4488;4489;4490;4495;4501;4521;4621;4641;4701;4721;4724;4736;4737;4738;4739;4740;4741;4761;4766;4769;4770;4786;4811;4841;4842;4861;4863;4866;4881;4901;4902;4904;4906;4921;4961;4964;4965;4966;4967;4968;4969;4975;4981;4984;4985;5021;5054;5055;5058;5066;5081;5082;5090;5091;5092;5093;5094;5095;5102;5121;5126;5142;5155;5156;5162;5164;5201;5204;5211;5215;5244;5249;5250;5251;5261;5265;5281;5321;5382;5401;5405;5503;5528;5529;5535;5536;5542;5543;5601;5621;5622;5623;5624;5625;5626;5627;5628;5629;5630;5631;5632;5633;5634;5635;5636;5637;5638;5639;5640;5641;5642;5643;5644;5645;5646;5647;5648;5649;5650;5651;5652;5654;5655;5656;5657;5658;5660;5661;5662;5663;5669;5670;5671;5672;5673;5674;5675;5676;5677;5678;5679;5680;5686;5687;5691;5692;5693;5704;5705;5706;5707;5708;5709;5713;5722;5723;5728;5729;5730;5742;5821;5863;5921;5922;5923;5924;5925;5926;5927;5928;5929;5930;5931;5932;5943;5961;5981;6004;6023;6025;6042;6065;6066;6067;6068;6069;6070;6071;6072;6073;6074;6075;6076;6121;6126;6132;6136;6141;6143;6148;6182;6183;6184;6187;6282;6344;6383;6401;6402;6403;6461;6482;6503;6523;6541;6542;6544;6548;6562;6565;6567;6603;6604;6605;6606;6608;6609;6611;6612;6623;6625;6626;6627;6628;6629;6641;6721;6722;6761;6762;6805;6822;6823;6847;6848;6961;6963;6964;7021;7022;7023;7024;7042;7046;7062;7064;7065;7081;7082;7101;7102;7121;7122;7123;7124;7141;7142;7181;7202;7221;7222;7241;7261;7281;7282;7301;7302;7367;7368;7461;7462;7481;7482;7492;7493;7494;7497;7562;7601;7621;7622;7623;7637;7638;7652;7670;7723;7724;7727;7729;7761;7790;7815;7828;7829;7841;7844;7845;7861;7862;7863;7864;7865;7866;7867;7868;7877;8041;8045;8049;8101;8105;8106;8110;8114;8115;8116;8120;8121;8122;8141;8145;8151;8152;8166;8167;8168;8169;8170;8171;8182;8228;8229;8233;8250;8254;8260;8261;8262;8263;8264;8265;8271;8272;8275;8276;8280;8281;8286;8304;8306;8307;8320;8331;8343;8353;8354;8355;8356;8357;8358;8359;8360;8366;8415;8417;8423;8424;8460;8461;8462;8464;8465;8519;8555;8577;8584;8597;8619;8635;8636;8642;8643;8644;8645;8646;8647;8648;8649;8650;8651;8652;8653;8654;8670;8671;8672;8673;8674;8675;8676;8677;8678;8679;8680;8681;8682;8683;8684;8685;8686;8688;8713;8714;8715;8716;8717;8718;8719;8720;8721;8722;8723;8724;8725;8726;8727;8733;8734;8744;8745;8747;8752;8757;8767;8768;8769;8788;8792;8793;8794;8795;8796;8797;8800;8803;8827;8828;8866;8868;8870;8871;8872;8873;8874;8875;8945;8982;8983;8984;9026;9027;9028;9029;9033;9063;9085;9123;9272;9319;9322;9323;9367;9368;9378;9386;9388;9389;9415;9416;9419;9422;9664;9665;60860;60870;65601;78150;78916;78917;79007;79008;79192;79229;79235;79482;79483;79536;79637;79731;79940;79963;79970;79974;79975;79976;79980;80324;80325;80455;80526;81570;81730;81731;81732;81742;81743;81744;81745;81746;81747;81762;81764;81765;81786;81787;81788;81837;81838;81839;81850;81851;81852;81855;81856;81857;81868;81870;81871;81872;81873;81874;81885;81900;81924;81944;82062;82068;82208;82656;82657;82662;83934;84124;84135;84146;84197;84205;84332;84394;84414;84555;86746;86747;86752;86791;86792;86796;86797;86798;86799;86804;87318;87491;88807;88821;88857;89053;90750;90902;91208;91209;91282;91285;91294;91697;91723;91724;91734;91735;91737;91770;91858;91859;91860;91861;91877;91882;91901;91902;91903;91906;91907;91952;92008;92015;92020;92064;92067;92094;92100;92111;92171;92329;92345;92346;92401;92422;92432;92449;92457;92460;92461;92462;92463;92464;92465;92469;92471;92474;92489;92514;92516;92517;92528;92529;92544;92594;92595;92596;92597;92598;92612;92640;92642;92643;92645;92646;92679;92693;92698;92703;92708;92709;92727;92745;92750;92819;92833;92841;92842;92846;92849;92867;92871;92880;92881;92893;92914;92947;93016;93030;93034;93035;93036;93058;93065;93066;93072;93089;93090;93125;93128;93159;93161;93172;93188;93197;93320;93341;93362;93383;93394;93429;93461;93584;93585;93594;93615;93617;93684;93735;93746;93773;93786;93791;93826;93828;93832;93835;93836;93848;93925;93926;93928;93949;93952;93958;94006;94007;94369;94411;94413;94414;94427;94436;94449;94479;94483;94484;94489;94493;94494;94495;94504;94532;94556;94568;94613;94614;94638;94669;94670;94672;94678;94727;94733;94739;94744;94745;94773;94774;94775;94776;94777;94778;94779;94789;94817;94818;94819;94820;94821;94822;94823;94824;94825;94826;94829;94857;94861;94877;94888;94889;94911;94912;94913;94914;94924;94946;94947;94962;94964;94965;94969;94971;95006;95026;95033;95034;95056;95063;95064;95108;95118;95119;95122;95125;95141;95143;95194;95196;95218;95260;95262;95263;95264;95283;95284;95285;95295;95296;95309;95312;95318;95320;95321;95322;95325;95329;95349;95350;95383;95385;95417;95424;95431;95432;95454;95472;95483;95508;95511;95534;95601;95602;95603;95643;95647;95663;95737;95753;95766;95771;95772;95776;95791;95792;95793;95795;95817;95818;95924;95981;95998;96015;96028;96031;96044;96045;96046;96047;96050;96055;96056;96057;96058;96059;96067;96101;96102;96131;96136;96145;96204;96209;96243;96255;96259;96261;96296;96321;96322;96332;96339;96369;96383;96390;96392;96394;96395;96408;96438;96449;96476;96494;96558;96559;96604;96605;96606;96607;96608;96622;96626;96627;96629;96634;96646;96655;96658;96661;96666;96674;96771;96779;96796;96797;96798;96799;96811;96812;96821;96830;96833;96895;96896;96897;96912;96913;96914;96915;96930;96931;96939;96959;96964;96978;96982;96983;96986;96989;96994;96996;96997;97000;97017;97018;97022;97045;97046;97065;97066;97067;97074;97170;97171;97174;97175;97178;97188;97194;97200;97203;97204;97205;97236;97246;97250;97264;97265;97270;97271;97281;97284;97319;97386;97403;97405;97446;97453;97540;97894;97899;97900;97901;97902;97903;97904;97905;97906;97907;97908;97915;97916;97917;97918;97919;97920;97921;97922;97923;97924;97925;97927;97928;97929;97930;97931;97932;97933;97934;97935;97936;97937;97938;97939;97940;97941;97942;97943;97944;97946;97948;97949;97950;97951;97952;97953;97954;97955;97956;97957;97958;97959;97960;97961;97963;97964;97965;97967;97968;97969;97970;97971;97972;97973;97979;97986;97987;97988;98013;98021;98024;98070;98093;98109;98166;98205;98221;98251;98252;98284;98285;98286;98287;98291;98297;98299;98319;98322;98325;98340;98341;98362;98372;98386;98389;98391;98393;98394;98397;98405;98418;98426;98430;98463;98512;98517;98529;98903;98904;98905;98906;98907;98908;98910;98911;98912;98913;98914;98915;98918;98919;98977;98983;99046;99047;99048;99053;99079;99108;99123;99128;99129;99144;99160;99201;99202;99203;99204;99205;99206;99207;99208;99209;99210;99211;99212;99213;99214;99215;99216;99217;99218;99233;99234;99267;99326;99366;99367;99435;99670;100282;"
local function bekannte(id)
    local m, liste2 = {}, BEKANNT:match(";" .. id .. ":([%d,]+);")
    for n in (liste2 or ""):gmatch("%d+") do m[tonumber(n)] = true end
    return m, liste2 ~= nil or OHNE:find(";" .. id .. ";", 1, true) ~= nil
end
local function gegenstaende(id)
    local l, da = {}, {}
    local function dazu(itemID, bild, name)
        if itemID and bild and not da[itemID] and #l < 3 then da[itemID] = true; l[#l + 1] = { id = itemID, bild = bild, name = name } end
    end
    local idx = id and ruf(C_QuestLog.GetLogIndexForQuestID, id)
    if not idx then return l end
    -- Auch bei erfuellter Quest suchen: manches braucht man erst zum Abgeben (Raenes Saeuberung: Dartols Rute)
    local fertig = ruf(C_QuestLog.IsComplete, id)
    if GetQuestLogSpecialItemInfo then
        local ok, link, bild = pcall(GetQuestLogSpecialItemInfo, idx)
        if ok and not geheim(link, bild) and link then dazu(tonumber(link:match("item:(%d+)")), bild, link:match("%[(.-)%]")) end
    end
    if not (C_Container and C_Container.GetContainerItemInfo and C_Item and C_Item.GetItemSpell) then return l end
    local beschr, ziel = ruf(GetQuestLogQuestText, idx)
    local text = (beschr or "") .. " " .. (ziel or "")
    for _, o in ipairs(ruf(C_QuestLog.GetQuestObjectives, id) or {}) do if not geheim(o.text) then text = text .. " " .. (o.text or "") end end
    local rest, aus, erfasst = {}, bekannte(id)
    for tasche = 0, (NUM_BAG_SLOTS or 4) do
        for platz = 1, (ruf(C_Container.GetContainerNumSlots, tasche) or 0) do
            local i = ruf(C_Container.GetContainerItemInfo, tasche, platz)
            if i and i.itemID and i.itemID ~= 6948 and ruf(C_Item.GetItemSpell, i.itemID) then   -- 6948 = Ruhestein
                local name = i.itemName or (i.hyperlink and i.hyperlink:match("%[(.-)%]"))
                local q = C_Container.GetContainerItemQuestInfo and ruf(C_Container.GetContainerItemQuestInfo, tasche, platz) or {}
                if aus[i.itemID] or q.questID == id or (name and #name > 3 and text:find(name, 1, true)) then dazu(i.itemID, i.iconFileID, name)
                elseif q.isQuestItem or q.questID then rest[#rest + 1] = { i.itemID, i.iconFileID, name } end
            end
        end
    end
    if #l == 0 and not fertig and not erfasst then for _, i in ipairs(rest) do dazu(i[1], i[2], i[3]) end end   -- nichts eindeutig: anbieten
    return l
end
local function baueDing(n)
    local b = CreateFrame("Button", "QuestFensterDing" .. n, UIParent, "SecureActionButtonTemplate")
    b:SetSize(38, 38); b:RegisterForClicks("AnyUp", "AnyDown"); b:SetFrameStrata("MEDIUM")
    b:SetAttribute("type", "item")
    b.bild = b:CreateTexture(nil, "ARTWORK"); b.bild:SetAllPoints()
    b.rand = b:CreateTexture(nil, "OVERLAY"); b.rand:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    b.rand:SetPoint("CENTER"); b.rand:SetSize(64, 64)
    b.taste = b:CreateFontString(nil, "OVERLAY"); b.taste:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE"); b.taste:SetPoint("TOPRIGHT", -1, -2)
    b.zeit = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate"); b.zeit:SetAllPoints()
    b:SetScript("OnEnter", function() if b.item then GameTooltip:SetOwner(b, "ANCHOR_RIGHT"); pcall(GameTooltip.SetItemByID, GameTooltip, b.item); GameTooltip:Show() end end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:Hide()
    return b
end
local function zeigeDinge()
    if not db then return end
    dingQuest = aktiveQuest()
    dingListe = QF:IsShown() and not cdb.ziel and gegenstaende(dingQuest) or {}
    if InCombatLockdown() then return end
    local l = dingListe
    local x, y = QF:GetRight(), QF:GetTop()
    local merk = tostring(x) .. "/" .. tostring(y)
    for _, g in ipairs(l) do merk = merk .. "/" .. g.id end
    if merk == dingAlt or not x then return end
    dingAlt = merk
    for n = 1, 3 do
        local g, b = l[n], dinge[n]
        if g then
            if not b then b = baueDing(n); dinge[n] = b end
            b.item = g.id; b:SetAttribute("item", "item:" .. g.id); b.bild:SetTexture(g.bild)
            b:ClearAllPoints(); b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x + 6, y - (n - 1) * 44)
            if n == 1 then
                ClearOverrideBindings(b); b.taste:SetText(""); dingTaste = nil
                for _, t in ipairs(TASTEN) do
                    if (GetBindingAction(t) or "") == "" then
                        SetOverrideBindingClick(b, false, t, "QuestFensterDing1")
                        b.taste:SetText((t:gsub("SHIFT%-", "U"):gsub("ALT%-", "A")))
                        dingTaste = t:gsub("SHIFT%-", "Umschalt+"):gsub("ALT%-", "Alt+"); break
                    end
                end
            end
            b:Show()
        elseif b then
            b.item = nil
            if n == 1 then ClearOverrideBindings(b); dingTaste = nil end
            b:Hide()
        end
    end
end
local function dingZeiten()
    for _, b in ipairs(dinge) do
        if b.item and C_Container and C_Container.GetItemCooldown then
            local ok, a, d = pcall(C_Container.GetItemCooldown, b.item)
            if ok and a and d and not geheim(a, d) then pcall(b.zeit.SetCooldown, b.zeit, a, d) end
        end
    end
end
C_Timer.NewTicker(1, function() zeigeDinge(); dingZeiten() end)

-- Karte mit derselben Taste wieder schliessen -----------------------------------
-- Solange die Karte offen ist, klickt die Kartentaste deren Schliessen-Knopf (geschuetzter Klick, ohne Eingriff in die Karte).
local zu = CreateFrame("Button", "QuestFensterKarteZu", UIParent, "SecureActionButtonTemplate")
zu:RegisterForClicks("AnyDown"); zu:SetAttribute("type", "click"); zu:SetAttribute("useOnKeyDown", true)
zu:HookScript("OnClick", function() if zu.selbst and WorldMapFrame:IsShown() then HideUIPanel(WorldMapFrame) end end)
local kartenTaste = false
C_Timer.NewTicker(0.1, function()
    local w = WorldMapFrame
    local offen = w and w:IsShown() or false
    if offen == kartenTaste or InCombatLockdown() then return end
    kartenTaste = offen
    ClearOverrideBindings(zu)
    local knopfZu = w and ((w.BorderFrame and w.BorderFrame.CloseButton) or _G.WorldMapFrameCloseButton)
    if not offen then return end
    local e = GetCurrentKeyBoardFocus and ruf(GetCurrentKeyBoardFocus)
    if e and e.ClearFocus then e:ClearFocus() end   -- sonst landet das M im Suchfeld
    if knopfZu then zu:SetAttribute("type", "click"); zu:SetAttribute("clickbutton", knopfZu)
    else zu:SetAttribute("type", nil); zu.selbst = true end
    local a, b = GetBindingKey("TOGGLEWORLDMAP")
    for _, t in ipairs({ a or "M", b }) do SetOverrideBindingClick(zu, true, t, "QuestFensterKarteZu") end
end)

SLASH_QUESTFENSTER1 = "/qf"
SlashCmdList.QUESTFENSTER = function(b)
    b = (b or ""):lower()
    if b == "gross" or b == "groß" then db.schrift = math.min(24, db.schrift + 1)
    elseif b == "klein" then db.schrift = math.max(10, db.schrift - 1)
    elseif b == "reset" then for k, v in pairs(STANDARD) do db[k] = v end; standardlage(); lage(); QF:Show()
    elseif b == "liste" then listeUmschalten()
    elseif b == "wege" or b == "wege weg" then QF.SpurBefehl(b:match("^wege (%a+)"))
    elseif b == "" then db.an = not QF:IsShown(); QF:SetShown(db.an)
    else print("|cffffd100Quest-Fenster:|r /qf an und aus, /qf gross, /qf klein, /qf reset, /qf liste (lange Questliste rechts), /qf wege (gelaufene Wege merken an und aus), /qf wege weg (alle vergessen)") end
    zeichne()
end
