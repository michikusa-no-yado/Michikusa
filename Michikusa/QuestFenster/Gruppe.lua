if not MichikusaKern.an("QuestFenster") then return end -- Zu einem Gruppenmitglied fuehren: Eintrag im Rechtsklick-Menue des Mitspielers und Symbol "Deine Gruppe" auf der Karte.
-- Der Pfeil geht mit, solange das Spiel den Standort nennt. In Dungeons nennt es keinen, dann bleibt der letzte bekannte Punkt.
local QF = QuestFenster
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function einheiten()   -- alle ausser mir; zweiter Wert: das Spiel hat jeden Namen genannt
    local l, alle, ich = {}, true, ruf(UnitGUID, "player")
    if not ruf(IsInGroup) then return l, true end
    local art, n = "party", 4
    if ruf(IsInRaid) then art, n = "raid", 40 end
    for i = 1, n do
        local u = art .. i
        if ruf(UnitExists, u) then
            local g, name = ruf(UnitGUID, u), ruf(UnitName, u)
            if not (g and name) then alle = false elseif g ~= ich then l[#l + 1] = { u = u, guid = g, name = name:match("^%S+") or name } end
        end
    end
    return l, alle
end
local function standort(u)
    for _, k in ipairs({ ruf(C_Map.GetBestMapForUnit, u) or false, ruf(C_Map.GetBestMapForUnit, "player") or false }) do
        local p = k and ruf(C_Map.GetPlayerMapPosition, k, u)
        local x, y = p and p.x, p and p.y
        if x and y and not (issecretvalue and (issecretvalue(x) or issecretvalue(y))) and (x ~= 0 or y ~= 0) then return k, x, y end
    end
end
function QF.Gruppe()   -- fuer die Liste auf der Karte: alle, deren Standort das Spiel nennt
    local l = {}
    for _, m in ipairs((einheiten())) do
        local k, x, y = standort(m.u)
        if k then l[#l + 1] = { k = k, x = x, y = y, name = m.name, titel = "Deine Gruppe", zusatz = "", guid = m.guid } end
    end
    return l
end
function QF.FuehreZu(guid)
    for _, m in ipairs((einheiten())) do
        if m.guid == guid then
            local k, x, y = standort(m.u)
            if not k then print("|cffffd100Quest-Fenster:|r Das Spiel verrät gerade nicht, wo " .. m.name .. " ist. In Dungeons ist das immer so.") return end
            QF.SetzeZiel({ k = k, x = x, y = y, name = m.name, titel = "Deine Gruppe", zusatz = "", guid = guid })
            return true
        end
    end
end
local gesetzt, zuletzt   -- wo die Markierung des Spiels gerade steht
local function takt()
    local z = QF.Ziel()
    if not (z and z.guid) then gesetzt = nil return end
    local l, alle = einheiten()
    for _, m in ipairs(l) do
        if m.guid == z.guid then
            local k, x, y = standort(m.u)
            z.fort = not k or nil
            if not k then return end
            z.k, z.x, z.y = k, x, y
            -- die Markierung in der Welt nur nachziehen, wenn sich wirklich etwas bewegt hat
            if gesetzt ~= z or not zuletzt or zuletzt[1] ~= k or math.abs(zuletzt[2] - x) + math.abs(zuletzt[3] - y) > 0.004 then
                gesetzt, zuletzt = z, { k, x, y }; QF.Markiere(z)
            end
            return
        end
    end
    if alle and GetTime() > (QF.gruppeAb or 0) then QF.ZielLoeschen() end   -- nicht mehr in der Gruppe
end
QF.gruppeAb = GetTime() + 20   -- nach dem Einloggen kennt das Spiel die Gruppe erst nach einem Moment
C_Timer.NewTicker(1, takt)
-- Eintrag im Rechtsklick-Menue, gleich unter dem Namen
local function eintrag(_, menue, info)
    local u = info and info.unit
    local guid = u and ruf(UnitGUID, u)
    if not guid then return end
    for _, m in ipairs((einheiten())) do
        if m.guid == guid then
            local z = QF.Ziel()
            local an = z and z.guid == guid
            local knopf = MenuUtil.CreateButton(an and "Nicht mehr hinführen" or "Hinführen", function() if an then QF.ZielLoeschen() else QF.FuehreZu(guid) end end)
            menue:Insert(knopf, 2)
            return
        end
    end
end
if Menu and Menu.ModifyMenu and MenuUtil and MenuUtil.CreateButton then
    for _, art in ipairs({ "PARTY", "PLAYER", "RAID_PLAYER", "RAID" }) do pcall(Menu.ModifyMenu, "MENU_UNIT_" .. art, function(...) pcall(eintrag, ...) end) end
end
