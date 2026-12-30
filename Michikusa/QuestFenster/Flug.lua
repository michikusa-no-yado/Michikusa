if not MichikusaKern.an("QuestFenster") then return end -- Welche Flugpunkte hat dieser Charakter? Die Weltkarte des Spiels meldet in Forever auch unbekannte Punkte als entdeckt, darauf ist kein Verlass.
-- Sicher weiss es nur die Flugkarte beim Flugmeister: Sie wird beim Oeffnen gelesen und je Charakter gemerkt. Was OneForAll schon weiss, zaehlt mit.
local QF = QuestFenster
local NUR_DRUIDEN = { ["Silva Fil'naveth"] = true, ["Bunthen Plainswind"] = true }
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function merk()
    QuestFensterCharDB = QuestFensterCharDB or {}
    local d = QuestFensterCharDB; d.flug = d.flug or { k = {}, g = {} }
    return d.flug
end
local kont = {}
function QF.Kontinent(k)   -- Nummer und Name des Kontinents
    if kont[k] == nil then
        local m, r = k, false
        for _ = 1, 6 do
            local i = m and m > 0 and ruf(C_Map.GetMapInfo, m)
            if type(i) ~= "table" then break end
            if i.mapType == 2 then r = { m, i.name } break end
            m = i.parentMapID
        end
        kont[k] = r or nil   -- keine Auskunft nicht merken, spaeter noch einmal fragen
    end
    if kont[k] then return kont[k][1], kont[k][2] end
end
function QF.FlugFuerMich(o) return not NUR_DRUIDEN[o.name] or select(2, UnitClass("player")) == "DRUID" end
function QF.FlugKennt(k, name)   -- true, false oder nil (dort noch nie auf eine Flugkarte geschaut)
    local d, o = merk(), OneForAllCharDB and OneForAllCharDB.taxi
    local s, c = k .. ":" .. name, QF.Kontinent(k)
    if d.k[s] then return true end
    if type(o) == "table" and type(o.known) == "table" and o.known[s] then return true end
    if c and (d.g[c] or type(o) == "table" and type(o.seen) == "table" and o.seen[c]) then return false end
end
local function welt(k, x, y) local w, p = ruf(C_Map.GetWorldPosFromMapPos, k, CreateVector2D(x, y)); if w and p then return w, p.x, p.y end end
local function alle() return QF.Orte and QF.Orte("flug") or {} end
local function naechster(weit)   -- der Flugmeister, vor dem man gerade steht
    local k = ruf(C_Map.GetBestMapForUnit, "player")
    local p = k and ruf(C_Map.GetPlayerMapPosition, k, "player")
    if not p then return end
    local w, x, y = welt(k, p.x, p.y)
    local best, bd = nil, weit * weit
    for _, o in ipairs(alle()) do
        local w2, x2, y2 = welt(o.k, o.x, o.y)
        local d = w and w2 == w and (x - x2) ^ 2 + (y - y2) ^ 2
        if d and d < bd then best, bd = o, d end
    end
    if best then merk().k[best.k .. ":" .. best.name] = true end
    return best
end
function QF.FlugLesen()
    local hier = naechster(80)
    local k = ruf(C_Map.GetBestMapForUnit, "player")
    local c = hier and QF.Kontinent(hier.k) or k and QF.Kontinent(k)
    if not c then return end
    local punkte, tot = {}, Enum and Enum.FlightPathState and Enum.FlightPathState.Unreachable or 2
    for _, m in ipairs({ ruf(GetTaxiMapID) or c, c }) do
        for _, n in ipairs(C_TaxiMap and ruf(C_TaxiMap.GetAllTaxiNodes, m) or {}) do
            if n.state ~= tot and n.position then local w, x, y = welt(m, n.position.x, n.position.y); if w then punkte[#punkte + 1] = { w, x, y } end end
        end
        if #punkte > 0 then break end
    end
    if #punkte == 0 then return end   -- keine Auskunft: nichts als fehlend hinstellen
    local d = merk()
    for _, o in ipairs(alle()) do
        if QF.Kontinent(o.k) == c then
            local w, x, y = welt(o.k, o.x, o.y)
            for _, p in ipairs(punkte) do if p[1] == w and (p[2] - x) ^ 2 + (p[3] - y) ^ 2 < 150 * 150 then d.k[o.k .. ":" .. o.name] = true break end end
        end
    end
    d.g[c] = true
end
local e = CreateFrame("Frame")
for _, n in ipairs({ "TAXIMAP_OPENED", "UI_INFO_MESSAGE" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, was, _, text)
    if was == "TAXIMAP_OPENED" then pcall(QF.FlugLesen)
    elseif not (issecretvalue and issecretvalue(text)) and text and text == ERR_NEWTAXIPATH then naechster(80) end   -- "Neuer Flugpunkt entdeckt"
end)
