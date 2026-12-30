if not MichikusaKern.an("QuestFenster") then return end -- Oben oder unten? Feste Etage eines Ziels im Gebaeude (Daten in EtagenDaten.lua) und die Verfolgung der Minikarte, solange man hingefuehrt wird.
-- Die Etage gehoert zum Ziel, nicht zur eigenen Hoehe. Nennt das Spiel einmal die eigene Hoehe, wird damit verglichen.
local QF = QuestFenster
local BILD = "|TInterface\\Minimap\\MiniMap-PositionArrows:%d:%d:0:0:16:32:0:16:%d:%d|t"   -- dieselben weissen Pfeile wie auf der Minikarte
local daten
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local r = { pcall(fn, ...) }
    if not r[1] then return end
    for i = 2, 6 do if issecretvalue and issecretvalue(r[i]) then r[i] = nil end end
    return r[2], r[3], r[4], r[5]
end
local function zerlege()
    daten = {}
    for z in (QuestFensterEtagen or ""):gmatch("[^\n]+") do
        local k, e, h, name = z:match("^(%d+)|([ou])|(%-?[%d.]+)|(.+)$")
        if k then daten[k .. "|" .. name] = { e = e, h = tonumber(h) } end
    end
end
local function eintrag(o)
    if not (o and o.k and o.name) or o.guid then return end   -- Mitspieler bewegen sich
    if not daten then zerlege() end
    return daten[o.k .. "|" .. o.name]
end
-- Eigene Hoehe: das Spiel hat ein Feld dafuer, liefert dort aber gewoehnlich 0. Erst wenn einmal etwas anderes kommt, zaehlt sie.
local echt = false
local function eigene()
    local _, _, z = ruf(UnitPosition, "player")
    if type(z) ~= "number" then return end
    if z ~= 0 then echt = true end
    return echt and z or nil
end
function QF.Etage(o) local d = eintrag(o); return d and d.e end   -- "o", "u" oder nichts
function QF.EtagePfeil(o, g)   -- kleines Bild zum Anhaengen an einen Text
    local e = QF.Etage(o)
    if not e then return "" end
    g = g or 14
    return " " .. BILD:format(g, g, e == "o" and 0 or 16, e == "o" and 16 or 32)
end
function QF.EtageText(o) local e = QF.Etage(o); return e == "o" and "oben im Gebäude" or e == "u" and "unten, im Keller" or nil end
-- Fuer das Fenster links: Pfeil und Worte. Mit echter Hoehe der Vergleich, sonst die feste Etage.
function QF.EtageZeile(o, da, g)
    local d = eintrag(o)
    if not d then return end
    local z = eigene()
    if z then
        local u = d.h - z
        if math.abs(u) < 3 then return da and "Du bist da, gleiche Etage" or nil end
        local e = u > 0 and "o" or "u"
        return (da and "Du bist da, " or "") .. (e == "o" and "es ist eine Etage über dir" or "es ist eine Etage unter dir") .. " " .. BILD:format(g or 14, g or 14, e == "o" and 0 or 16, e == "o" and 16 or 32)
    end
    return (da and "Du bist da: " or "") .. QF.EtageText(o) .. QF.EtagePfeil(o, g)
end

-- Verfolgung der Minikarte ------------------------------------------------------------------------------------------------
-- Fuer Gastwirte, Lehrer, Flugmeister und so weiter zeichnet das Spiel eigene Zeichen auf die Minikarte, wenn ihre Verfolgung an ist.
-- Sie wird nur eingeschaltet, wenn der Spieler ein passendes Ziel anklickt, und danach wieder so gestellt, wie sie war.
local ART = { gasthaus = "Innkeeper", flug = "TaxiNode", reparatur = "Repair", beruf = "TrainerProfession" }
local ZUSATZ = { Klassenlehrer = "TrainerClass", Stallmeister = "Stablemaster", Gifte = "VendorPoison", Reagenzien = "VendorReagent" }
local WARE = { e = "VenderFood", g = "VendorReagent", m = "VendorAmmo" }   -- "Vender" schreibt das Spiel selbst so
function QF.SpurArt(schl, o)
    local n = schl == "klasse" and ZUSATZ[o.zusatz] or schl == "haendler" and o.ware and WARE[o.ware.sorte] or ART[schl]
        or schl == "bank" and (o.name:find("Auktionator", 1, true) and "Auctioneer" or (o.titel or ""):find("Bank", 1, true) and "Banker") or nil
    return n and Enum and Enum.MinimapTrackingFilter and Enum.MinimapTrackingFilter[n] or nil
end
local function platz(art)   -- Zeile in der Liste des Spiels und ob sie an ist; nil = gibt es hier nicht
    for i = 1, ruf(C_Minimap and C_Minimap.GetNumTrackingTypes) or 0 do
        local f = ruf(C_Minimap.GetTrackingFilter, i)
        if type(f) == "table" and f.filterID == art then
            local t = ruf(C_Minimap.GetTrackingInfo, i)
            if type(t) == "table" and type(t.active) == "boolean" then return i, t.active end
        end
    end
end
local function speicher() QuestFensterCharDB = QuestFensterCharDB or {}; return QuestFensterCharDB end
local function zurueck()
    local d = speicher()
    if not d.spur then return end
    local i, an = platz(d.spur)
    if i then if an then ruf(C_Minimap.SetTracking, i, false) end; d.spur = nil end   -- war vorher aus, sonst stuende hier nichts
end
local function erlaubt() local d = QuestFensterDB and QuestFensterDB.karte; return not (d and d.spur == false) end
local function verfolge(art)
    local d = speicher()
    if d.spur == art and art then return end
    zurueck()
    if not art or not erlaubt() or d.spur then return end
    local i, an = platz(art)
    if i and an == false then d.spur = art; ruf(C_Minimap.SetTracking, i, true) end
end
local setze, loesche = QF.SetzeZiel, QF.ZielLoeschen
function QF.SetzeZiel(z) setze(z); verfolge(z and z.art) end
function QF.ZielLoeschen() loesche(); verfolge(nil) end
function QF.SpurPruefen() if not erlaubt() then zurueck() end end
local e = CreateFrame("Frame", "QuestFensterEtagenWache")
for _, n in ipairs({ "PLAYER_LOGOUT", "PLAYER_ENTERING_WORLD" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, neu, reload)
    if ev == "PLAYER_LOGOUT" or neu or reload then zurueck() end   -- auch nach einem Absturz: beim naechsten Anmelden
end)
