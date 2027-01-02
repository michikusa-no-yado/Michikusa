-- Michikusa: Diagnose. Schreibt nur in die eigenen gespeicherten Daten (MichikusaDB.diagnose), sendet nichts und zeigt nichts.
-- Neu bei jedem Einloggen; die Fehler der letzten Sitzung stehen unter diagnose.vorher.
local K = MichikusaKern
local anfang = K.ladeStart
local D = { fehler = {}, geteilt = {} }
K.diagnose = D
local function dazu(t) t = tostring(t):sub(1, 400); for _, f in ipairs(D.fehler) do if f.t == t then f.n = f.n + 1 return end end if #D.fehler < 25 then D.fehler[#D.fehler + 1] = { t = t, n = 1, um = date("%H:%M:%S") } end end
D.dazu = dazu
-- Fehlermeldungen des Spiels lassen sich nicht mithoeren (addframetext ist gesperrt, das brach diese Datei bis 1.2.0 bei jedem Start ab). Sie stehen in Logs/General.log, umzug/diagnose.py liest sie dort.
function K.fehlerGemerkt(t) dazu("abgefangen: " .. tostring(t)) end
function D.teile2(id, text) local l = D.geteilt; if text then local x = l[#l]; if x and #x.antwort < 6 then x.antwort[#x.antwort + 1] = text:sub(1, 160) end elseif id then if #l >= 25 then table.remove(l, 1) end l[#l + 1] = { id = id, um = date("%H:%M:%S"), raid = IsInRaid() and true or nil, antwort = {} } end end
local ms = debugprofilestop and anfang and tonumber(debugprofilestop()); D.ladezeit = ms and math.floor(ms - anfang + 0.5) or -1   -- Millisekunden vom ersten bis zum letzten Stueck Code
local e = CreateFrame("Frame"); for _, n in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "ADDON_ACTION_FORBIDDEN", "ADDON_ACTION_BLOCKED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev, a, b)
    if ev == "ADDON_LOADED" then
        if a ~= "Michikusa" then return end MichikusaDB = MichikusaDB or {}; local alt = MichikusaDB.diagnose; if type(alt) == "table" then D.vorher = { fassung = alt.fassung, wer = alt.wer, wann = alt.wann, fehler = alt.fehler, geteilt = alt.geteilt } end
        D.fassung = K.VERSION; local r = {}; for k, v in pairs(D) do if type(v) ~= "function" then r[k] = v end end MichikusaDB.diagnose = r; D.ablage = r
    elseif ev == "PLAYER_LOGIN" then
        local r = D.ablage; if not r then return end r.wer, r.wann, r.spiel = K.planer.ich(), date("%Y-%m-%d %H:%M"), table.concat({ GetBuildInfo() }, " ", 1, 2); r.realm = tostring(GetNormalizedRealmName and GetNormalizedRealmName() or nil); r.gruppensuche = K.planer.suche.spielKnopf() ~= nil
        local t = {}; for _, x in ipairs(K.TEILE) do t[#t + 1] = x.name .. "=" .. (x.ruht or "an") end r.teile = table.concat(t, " ")
        C_Timer.After(18, function() if K.planer.gilde() then r.gildentermine = K.planer.spielkalender.frei() else r.gildentermine = "ohne Gilde" end end)
    elseif tostring(a) == "Michikusa" then dazu(ev .. ": " .. tostring(b)) end
end)
-- Dungeonpfeil (31.12.2026): woran die Schaetzung scheitert. Rein oertlich, die letzten 30 Male, wird nie verschickt. Es stehen nur Zaehler und Kamerawerte darin.
do
    local e = CreateFrame("Frame"); e:RegisterEvent("PLAYER_LOGIN"); e:SetScript("OnEvent", function()
        local F = MichikusaKern.an("OneForAll") and MichikusaKern.teil("OneForAll").ns; local DL = F and F.DungeonLocator; if not (DL and DL.Stop and DL.Status) then return end
        local alt = DL.Stop; DL.Stop = function(...)
            if DL.IsRunning and DL.IsRunning() then local ok, l = pcall(DL.Status); if ok and type(l) == "table" then
                local z = { um = date("%d.%m. %H:%M:%S"), dauer = math.floor(GetTime() - (DL.startedAt or GetTime())), karte = tostring(DL.InstanceMap and DL.InstanceMap()), steil = DL.Steep and DL.Steep() and true or false }
                for _, t in ipairs(l) do if t:find("^reads") or t:find("^solves") or t:find("^screen") or t:find("^camera") or t:find("^fix") then z[#z + 1] = t end end
                MichikusaDB.pfeilmess = MichikusaDB.pfeilmess or {}; table.insert(MichikusaDB.pfeilmess, 1, z); MichikusaDB.pfeilmess[31] = nil
            end end
            return alt(...)
        end
    end)
end
