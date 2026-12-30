-- Michikusa: Verbindung zum Kalender des Spiels. Gildentermine von dort erscheinen im Planer; eigene Gildentermine traegt nur dein Klick dort ein.
-- Ob Forever Gildentermine zulaesst, sagt erst das laufende Spiel (C_GuildInfo.AreGuildEventsEnabled). Sagt es nein, bleibt hier alles unsichtbar.
local K = MichikusaKern
local P = K.planer
local rein = P.rein
local C = {}
P.spielkalender = C
function C.frei() return P.gilde() ~= nil and C_Calendar ~= nil and C_GuildInfo ~= nil and rein(K.sicher(C_GuildInfo.AreGuildEventsEnabled)) == true end
local merk = {}
function C.termine(jahr, monat)   -- Eintraege der Gilde in diesem Monat, nur lesen
    if not C.frei() or not C_Calendar.GetMonthInfo then return {} end
    local k = jahr * 100 + monat; if merk[k] then return merk[k] end
    local m = K.sicher(C_Calendar.GetMonthInfo, 0); if type(m) ~= "table" or not rein(m.month) then return {} end
    local r, ab = {}, (jahr - m.year) * 12 + monat - m.month; if math.abs(ab) > 12 then return r end
    for tag = 1, 31 do
        for i = 1, math.min(20, tonumber(rein(K.sicher(C_Calendar.GetNumDayEvents, ab, tag))) or 0) do
            local e = K.sicher(C_Calendar.GetDayEvent, ab, tag, i); local art = type(e) == "table" and rein(e.calendarType)
            if art == "GUILD_EVENT" or art == "GUILD_ANNOUNCEMENT" or art == "COMMUNITY_EVENT" then
                local s = e.startTime; local z = time({ year = jahr, month = monat, day = tag, hour = rein(s.hour) or 0, min = rein(s.minute) or 0 }) - P.serverAbstand()
                r[#r + 1] = { spiel = true, sicht = "gilde", titel = P.sauber(rein(e.title) or "Gildentermin", 60), ort = "", beginn = z, von = P.sauber(rein(e.invitedBy) or "", 40), id = "spiel" .. tag .. "x" .. i, art = 4, zusagen = {}, plaetze = { T = 0, H = 0, S = 0 } }
            end
        end
    end
    merk[k] = r; return r
end
function C.oeffne() if InCombatLockdown() then K.sag("Das geht erst nach dem Kampf.") elseif ToggleCalendar then pcall(ToggleCalendar) end end
function C.kann(t) return t.sicht == "gilde" and P.istMein(t) and C.frei() and rein(K.sicher(C_Calendar.CanAddEvent)) ~= false end
function C.trageEin(t)   -- aus dem Klick des Erstellers
    if not C.kann(t) or InCombatLockdown() then return false end
    local d = date("*t", t.beginn + P.serverAbstand()); local ART = { 1, 0, 4, 3 }   -- Enum.CalendarEventType: Raid 0, Dungeon 1, PvP 2, Meeting 3, Other 4
    local ok = pcall(function()
        C_Calendar.CloseEvent(); C_Calendar.CreateGuildSignUpEvent(); C_Calendar.EventSetTitle(t.titel ~= "" and t.titel or t.ort ~= "" and t.ort or P.ART[t.art][1]); C_Calendar.EventSetDescription(t.notiz or "")
        C_Calendar.EventSetType(ART[t.art] or 4); C_Calendar.EventSetDate(d.month, d.day, d.year); C_Calendar.EventSetTime(d.hour, d.min); C_Calendar.AddEvent()
    end)
    K.sag(ok and "An den Kalender des Spiels geschickt. Schau dort nach, ob er angekommen ist." or "Der Kalender des Spiels hat das nicht angenommen."); return ok
end
local e = CreateFrame("Frame"); for _, n in ipairs({ "CALENDAR_UPDATE_EVENT_LIST", "PLAYER_LOGIN", "PLAYER_GUILD_UPDATE" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function(_, ev)
    wipe(merk)
    if ev == "PLAYER_LOGIN" then C_Timer.After(15, function() local frei = C.frei(); if P.gilde() then P.db().spielkalender = frei end if frei and C_Calendar.OpenCalendar then pcall(C_Calendar.OpenCalendar) end end) else K.neu() end   -- Ergebnis merken: so sieht man spaeter in den Daten, was das echte Spiel gesagt hat
end)
