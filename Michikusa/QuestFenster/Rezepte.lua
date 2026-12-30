if not MichikusaKern.an("QuestFenster") then return end -- Haendler, die Rezepte verkaufen, die dir fehlen. Daten in RezeptDaten.lua (Quelle dort genannt: OneForAll, GPL-3.0).
-- Welche Rezepte man kann, merkt sich das Fenster, sobald das eigene Berufsfenster einmal offen war.
local QF = QuestFenster
local D = QuestFensterRezepte
local haendler, berufe
local ENGLISCH = { [171] = "Alchemy", [164] = "Blacksmithing", [185] = "Cooking", [333] = "Enchanting", [202] = "Engineering", [129] = "First Aid", [165] = "Leatherworking", [197] = "Tailoring" }
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a = pcall(fn, ...)
    if ok and not (issecretvalue and issecretvalue(a)) then return a end
end
local function zerlege()
    if haendler or not D then return end
    haendler, berufe = {}, {}
    for z in D.haendler:gmatch("[^;]+") do
        local nr, s, k, x, y, name = z:match("^(%d+)|(%a)|(%d+)|([%d.]+)|([%d.]+)|(.*)$")
        haendler[#haendler + 1] = { nr = tonumber(nr), s = s, k = tonumber(k), x = tonumber(x) / 100, y = tonumber(y) / 100, name = name }
    end
    for linie, t in pairs(D.beruf) do
        local l = {}
        for z in t:gmatch("[^;]+") do
            local sp, ab, s, ding, spez, rufZ, wo, name = z:match("^(%d+)|(%d+)|(%a)|(%d+)|(%d+)|([^|]*)|([%d,]+)|(.*)$")
            local r = { zauber = tonumber(sp), ab = tonumber(ab), s = s, ding = tonumber(ding), spez = tonumber(spez), wo = {}, name = name }
            local fr, st = rufZ:match("^(%d+):(%d+)$")
            if fr then r.fraktion, r.stand = tonumber(fr), tonumber(st) end
            for n in wo:gmatch("%d+") do r.wo[#r.wo + 1] = haendler[tonumber(n)] end
            l[#l + 1] = r
        end
        berufe[linie] = l
    end
end
local function merk(linie)
    QuestFensterCharDB = QuestFensterCharDB or {}
    QuestFensterCharDB.rezepte = QuestFensterCharDB.rezepte or {}
    if linie then return QuestFensterCharDB.rezepte[linie] end
    return QuestFensterCharDB.rezepte
end
local function ofa(linie)   -- hat OneForAll das Berufsfenster schon gelesen? Dann muss man es nicht noch einmal oeffnen.
    local p = OneForAllCharDB and OneForAllCharDB.professions and OneForAllCharDB.professions[ENGLISCH[linie]]
    return type(p) == "table" and p.scanned and type(p.known) == "table" and p.known or nil
end
-- Berufsfenster offen: gelernte Rezepte merken. Fremde Fenster (verlinkt, Gilde) zaehlen nicht.
local function lies()
    local T = C_TradeSkillUI
    if not T or ruf(T.IsTradeSkillLinked) or ruf(T.IsTradeSkillGuild) or ruf(T.IsTradeSkillGuildMember) or ruf(T.IsNPCCrafting) then return end
    local ids = ruf(T.GetAllRecipeIDs)
    if type(ids) ~= "table" or #ids == 0 then return end
    zerlege()
    local kann, zahl = {}, 0
    for _, id in ipairs(ids) do
        local i = ruf(T.GetRecipeInfo, id)
        if type(i) == "table" and i.learned == true then kann[id] = true; zahl = zahl + 1 end
    end
    if zahl == 0 then return end
    local beste, linie = 0, nil
    for li, l in pairs(berufe or {}) do   -- welcher Beruf? der, zu dem die meisten Rezepte im Fenster gehoeren
        local da, n = {}, 0
        for _, id in ipairs(ids) do da[id] = true end
        for _, r in ipairs(l) do if da[r.zauber] then n = n + 1 end end
        if n > beste then beste, linie = n, li end
    end
    if linie then merk()[linie] = kann end
end
local function koennen(linie)
    local i = C_SkillInfo and ruf(C_SkillInfo.GetSkillLineInfoByID, linie)
    if type(i) == "table" and type(i.maxRank) == "number" and i.maxRank > 0 then return i.rank or 0 end
end
local function habe(f, id) return ruf(f, id) == true end
-- Liste fuer die Karte: ein Eintrag je Haendler, seine Rezepte in o.rezepte. Zweiter Wert: Berufe, deren Fenster noch nie offen war.
function QF.Rezepte()
    zerlege()
    local l, je, offen = {}, {}, {}
    local seite = (ruf(UnitFactionGroup, "player") or ""):sub(1, 1)
    for linie, liste in pairs(berufe or {}) do
        local wert = koennen(linie)
        local kann, kann2 = merk(linie), ofa(linie)
        if wert and not kann and not kann2 then offen[#offen + 1] = linie
        elseif wert then
            for _, r in ipairs(liste) do
                local da = kann and kann[r.zauber] or kann2 and kann2[r.zauber] or habe(IsPlayerSpell, r.zauber) or (ruf(C_Item and C_Item.GetItemCount or GetItemCount, r.ding, true) or 0) > 0
                local fremd = r.s ~= "N" and r.s ~= seite or r.spez > 0 and not (habe(IsPlayerSpell, r.spez) or habe(IsSpellKnown, r.spez))
                if not da and not fremd then
                    for _, h in ipairs(r.wo) do
                        if h.s == "N" or h.s == seite then
                            local o = je[h]
                            if not o then o = { k = h.k, x = h.x, y = h.y, name = h.name, titel = "Rezepthändler", zusatz = "", rezepte = {}, jetzt = 0 }; je[h] = o; l[#l + 1] = o end
                            local jetzt = wert >= r.ab
                            o.rezepte[#o.rezepte + 1] = { name = r.name, ab = r.ab, jetzt = jetzt, fraktion = r.fraktion, stand = r.stand }
                            if jetzt then o.jetzt = o.jetzt + 1 end
                        end
                    end
                end
            end
        end
    end
    for _, o in ipairs(l) do
        table.sort(o.rezepte, function(a, b) if a.jetzt ~= b.jetzt then return a.jetzt end if a.ab ~= b.ab then return a.ab < b.ab end return a.name < b.name end)
        o.stand = o.jetzt > 0 and "ja" or nil
        o.zahl = o.jetzt > 0 and o.jetzt .. " jetzt lernbar" or "später"
    end
    table.sort(l, function(a, b) if a.name ~= b.name then return a.name < b.name end return a.k < b.k end)
    return l, offen
end
function QF.RezeptTipp(o)
    for n, r in ipairs(o.rezepte) do
        if n > 10 then GameTooltip:AddLine("und noch " .. #o.rezepte - 10 .. " weitere", 0.6, 0.6, 0.6) break end
        local f = r.fraktion and C_Reputation and ruf(C_Reputation.GetFactionDataByID, r.fraktion)
        local stand = r.stand and _G["FACTION_STANDING_LABEL" .. (r.stand + 1)]
        GameTooltip:AddLine(r.name .. (r.jetzt and "" or ", ab Können " .. r.ab) .. (r.fraktion and (type(f) == "table" and f.name and ", braucht Ruf: " .. f.name .. (type(stand) == "string" and " (" .. stand .. ")" or "") or ", braucht Ruf") or ""),
            r.jetzt and 0.25 or 0.62, r.jetzt and 1 or 0.62, r.jetzt and 0.25 or 0.62)
    end
end
-- Zeigt OneForAll die Haendler schon auf der Karte, bleibt unser Symbol weg.
function QF.RezepteZeigen() return D ~= nil and not (OneForAllDB and OneForAllDB.qol and OneForAllDB.qol.lmRecipes == true) end
local e, wartet = CreateFrame("Frame", "QuestFensterRezeptWache"), false
for _, n in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "NEW_RECIPE_LEARNED" }) do pcall(e.RegisterEvent, e, n) end
e:SetScript("OnEvent", function()
    if wartet then return end
    wartet = true
    C_Timer.After(1, function() wartet = false; lies() end)
end)
