if not MichikusaKern.an("QuestFenster") then return end -- Haendler auf der Karte: was sie verkaufen, was davon eine Quest verlangt, Suche nach Ware und Namen.
-- Daten in HaendlerDaten.lua (Quellen dort: QuestieDB Forever und OneForAll, GPL-3.0). Zerlegt wird erst beim ersten Klick auf das Symbol.
local QF = QuestFenster
local BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local QUEST = "Für deine Quests"
local SORTE = { r = "Rüstung", w = "Waffen", m = "Munition", e = "Essen und Trinken", t = "Tränke und Verbände", b = "Taschen", h = "Stoff und Handwerk", g = "Reagenzien", z = "Rezepte", p = "Reittiere", s = "Sonstiges" }
local FILTER = { { QUEST, "INV_Misc_Note_01" }, { SORTE.r, "INV_Chest_Chain" }, { SORTE.w, "INV_Sword_27" }, { SORTE.m, "INV_Ammo_Arrow_02" }, { SORTE.e, "INV_Misc_Food_15" }, { SORTE.t, "INV_Potion_54" },
    { SORTE.b, "INV_Misc_Bag_08" }, { SORTE.h, "INV_Fabric_Wool_01" }, { SORTE.g, "INV_Misc_Dust_02" }, { SORTE.z, "INV_Scroll_03" }, { SORTE.p, "Ability_Mount_RidingHorse" }, { SORTE.s, "INV_Misc_Bag_10" } }
local haendler, waren, quests, sonst, nachNr
local rang, da   -- Haendler der eigenen Seite nach Entfernung; welche Sorten es bei ihnen gibt
QF.HaendlerOffen = 0   -- so viele Gegenstaende laedt das Spiel gerade noch nach
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
-- Gross und klein, Umlaute und Satzzeichen egal: "Trank", "trank", "TRÄNK" und "Traenk" finden sich
local AUS = { ["ä"] = "a", ["ö"] = "o", ["ü"] = "u", ["Ä"] = "a", ["Ö"] = "o", ["Ü"] = "u", ["ß"] = "ss", ["é"] = "e", ["è"] = "e", ["â"] = "a", ["û"] = "u" }
function QF.Glatt(t)
    t = (t or ""):gsub("[\195][\128-\191]", AUS):lower()
    return (t:gsub("ae", "a"):gsub("oe", "o"):gsub("ue", "u"):gsub("[^%w]+", " "):gsub("^ ", ""):gsub(" $", ""))
end
local function zerlege()
    local D = QuestFensterHaendler
    if haendler or not D then return haendler ~= nil end
    haendler, waren, quests, sonst, nachNr = {}, {}, {}, {}, {}
    for z in D.haendler:gmatch("[^\n]+") do
        local nr, s, k, x, y, name = z:match("^(%d+)|(%a)|(%d+)|([%d.]+)|([%d.]+)|(.*)$")
        haendler[#haendler + 1] = { nr = tonumber(nr), s = s, k = tonumber(k), x = tonumber(x) / 100, y = tonumber(y) / 100, name = name, glatt = QF.Glatt(name), waren = {} }
    end
    for z in D.waren:gmatch("[^\n]+") do
        local nr, so, kl, ab, preis, rufZ, wo, name = z:match("^(%d+)|(%a)|(%d+)|(%d+)|([^|]*)|([^|]*)|([%d,]+)|(.*)$")
        local w = { nr = tonumber(nr), sorte = so, kl = tonumber(kl), ab = tonumber(ab), ruf = rufZ, wo = wo, name = name, glatt = QF.Glatt(name) }
        local p, st = preis:match("^(%d+):(%d+)$")
        if p then w.preis, w.stueck = tonumber(p), tonumber(st) end
        waren[#waren + 1] = w; nachNr[w.nr] = w
        for n in wo:gmatch("%d+") do local h = haendler[tonumber(n)]; h.waren[#h.waren + 1] = w end
    end
    for q, i, art in D.quests:gmatch("(%d+)|(%d+)|(%a)") do quests[#quests + 1] = { q = tonumber(q), ware = nachNr[tonumber(i)], art = art } end
    for z in D.sonst:gmatch("[^\n]+") do
        local nr, her, name = z:match("^(%d+)|([^|]*)|(.*)$")
        sonst[#sonst + 1] = { nr = tonumber(nr), her = her, name = name, glatt = QF.Glatt(name) }
    end
    return true
end
local function bit() return BIT[select(2, UnitClass("player"))] or 0 end
local function tragbar(w) local b = bit(); return b == 0 or math.floor(w.kl / b) % 2 == 1 end
local function karte(k) local i = ruf(C_Map.GetMapInfo, k); return i and i.name or "?" end
-- Beim Klick auf das Symbol: Haendler der eigenen Seite und neutrale, naechster zuerst
function QF.HaendlerStart(nachEntfernung)
    if not zerlege() then return end
    local seite, l = (ruf(UnitFactionGroup, "player") or ""):sub(1, 1), {}
    for _, h in ipairs(haendler) do h.rang = nil; if h.s == "N" or h.s == seite then l[#l + 1] = h end end
    rang = nachEntfernung(l); da = {}
    for i, h in ipairs(rang) do h.rang = i; for _, w in ipairs(h.waren) do da[w.sorte] = true end end
end
local function naechster(w)   -- der naechste Haendler, der es hat; ohne einen auf der eigenen Seite nil
    local b
    for n in w.wo:gmatch("%d+") do local h = haendler[tonumber(n)]; if h.rang and (not b or h.rang < b.rang) then b = h end end
    return b
end
-- Was eine Quest im Questbuch noch verlangt. Die Zahl steht in der Zeile des Spiels, die den Gegenstand nennt.
local function bedarf()
    local l = {}
    for _, z in ipairs(quests) do
        local w = z.ware
        if w and ruf(C_QuestLog.GetLogIndexForQuestID, z.q) and ruf(C_QuestLog.IsComplete, z.q) ~= true then
            local noch
            if z.art == "z" then
                local fein = QF.Glatt(w.name)
                for _, o in ipairs(ruf(C_QuestLog.GetQuestObjectives, z.q) or {}) do
                    local t = o.text
                    if type(t) == "string" and not (issecretvalue and (issecretvalue(t) or issecretvalue(o.finished))) and QF.Glatt(t):find(fein, 1, true) then
                        noch = o.finished and 0 or math.max(0, (tonumber(o.numRequired) or 1) - (tonumber(o.numFulfilled) or 0))
                    end
                end
            end
            if noch == nil then noch = (ruf(C_Item and C_Item.GetItemCount or GetItemCount, w.nr) or 0) > 0 and 0 or -1 end   -- Zahl unbekannt: eins in der Tasche genuegt als Antwort
            if noch ~= 0 then l[#l + 1] = { ware = w, noch = noch, quest = ruf(C_QuestLog.GetTitleForQuestID, z.q) or "eine Quest" } end
        end
    end
    return l
end
local function eintrag(w, h) return { k = h.k, x = h.x, y = h.y, m = h.m, name = h.name, titel = "Verkauft: " .. w.name, zusatz = "", ware = w, haendler = h } end
function QF.HaendlerFilter()   -- nur Bilder, zu denen es bei den eigenen Haendlern etwas gibt
    local r = {}
    for _, e in ipairs(FILTER) do
        local gibt = e[1] == QUEST
        for so, name in pairs(SORTE) do if name == e[1] and da and da[so] then gibt = true end end
        if gibt then r[#r + 1] = e end
    end
    return r
end
-- Liste fuer die Karte. suche = Text aus dem Feld, wahl = gewaehlte Filter
function QF.HaendlerListe(suche, wahl)
    QF.HaendlerOffen = 0
    local l = {}
    if not rang then return l end
    local stufe = UnitLevel("player") or 1
    local s = QF.Glatt(suche); if #s < 2 then s = nil end
    local filter = next(wahl) ~= nil
    local vorn = {}
    if not s and not filter or wahl[QUEST] then
        for _, b in ipairs(bedarf()) do
            local h = naechster(b.ware)
            if h and (not s or b.ware.glatt:find(s, 1, true) or h.glatt:find(s, 1, true)) then local o = eintrag(b.ware, h); o.quest, o.noch = b.quest, b.noch; vorn[b.ware] = true; l[#l + 1] = o end
        end
        table.sort(l, function(a, b) if a.haendler.rang ~= b.haendler.rang then return a.haendler.rang < b.haendler.rang end return a.ware.nr < b.ware.nr end)
    end
    if not s and not filter then   -- nichts gewaehlt: alle Haendler, der naechste zuerst
        for _, h in ipairs(rang) do l[#l + 1] = h.eintrag or { k = h.k, x = h.x, y = h.y, name = h.name, titel = "Händler", zusatz = "", haendler = h }; l[#l].m = h.m; h.eintrag = l[#l] end
        return l
    end
    local nurQuest = wahl[QUEST] and true or false
    if nurQuest then for k in pairs(wahl) do if k ~= QUEST then nurQuest = false end end end
    local B = BeraterDaten and type(BeraterDaten.urteil) == "function" and BeraterDaten or nil
    local r = {}
    if not (filter and nurQuest) then
        for _, w in ipairs(waren) do
            local passt = not filter or wahl[SORTE[w.sorte]]
            local kleid = w.sorte == "r" or w.sorte == "w"
            if passt and kleid and not tragbar(w) then passt = false end
            if passt and kleid and not s and w.ab > stufe + 2 then passt = false end   -- beim Stoebern nur, was bald passt; die Suche findet alles
            if passt and not s and not kleid and not tragbar(w) then passt = false end
            if passt and s then passt = w.glatt:find(s, 1, true) ~= nil end
            if passt and not vorn[w] then
                local h = naechster(w)
                if h then
                    local o = eintrag(w, h)
                    if kleid and B and w.ab <= stufe + 2 and w.ab >= stufe - 10 then
                        if ruf(C_Item and C_Item.GetItemInfo or GetItemInfo, w.nr) then
                            local u = ruf(B.urteil, "item:" .. w.nr)
                            if type(u) == "table" and u.art == "besser" and not u.leichter then
                                o.gut = (type(u.proz) == "number" and u.proz or 100000) + (u.spaeter and 0 or 1000000)
                                o.plus = (type(u.proz) == "number" and ruf(B.plus, u.proz) or "besser") .. (u.spaeter and ", ab Stufe " .. (u.abStufe or w.ab) or "")
                            end
                        else
                            QF.HaendlerOffen = QF.HaendlerOffen + 1
                            if QF.HaendlerOffen <= 40 then ruf(C_Item and C_Item.RequestLoadItemDataByID, w.nr) end
                        end
                    end
                    r[#r + 1] = o
                end
            end
        end
        table.sort(r, function(a, b)
            if (a.gut or 0) ~= (b.gut or 0) then return (a.gut or 0) > (b.gut or 0) end
            if s and (a.ware.glatt:find(s, 1, true) == 1) ~= (b.ware.glatt:find(s, 1, true) == 1) then return a.ware.glatt:find(s, 1, true) == 1 end   -- faengt so an: zuerst
            if a.haendler.rang ~= b.haendler.rang then return a.haendler.rang < b.haendler.rang end
            return a.ware.nr < b.ware.nr
        end)
    end
    for _, o in ipairs(r) do l[#l + 1] = o end
    if s and not filter then
        for _, h in ipairs(rang) do if h.glatt:find(s, 1, true) then l[#l + 1] = { k = h.k, x = h.x, y = h.y, m = h.m, name = h.name, titel = "Händler", zusatz = "", haendler = h } end end
        local n = 0
        for _, w in ipairs(sonst) do if n < 5 and w.glatt:find(s, 1, true) then n = n + 1; l[#l + 1] = { name = w.name, nichts = w } end end
    end
    return l
end
-- Woher, wenn kein Haendler es hat: nur, was in den Daten steht
local function herkunft(w)
    local t = {}
    for e in w.her:gmatch("[^,]+") do
        local lo, hi, n, k, wer = e:match("^g:(%d+):(%d+):(%d+):(%d+):(.*)$")
        if lo then t[#t + 1] = (tonumber(n) > 3 and "Es fällt bei Gegnern " or "Es fällt bei einzelnen Gegnern ") .. (lo == hi and "der Stufe " .. lo or "der Stufe " .. lo .. " bis " .. hi) .. ", zum Beispiel " .. wer .. " (" .. karte(tonumber(k)) .. ")."
        elseif e == "k" then t[#t + 1] = "Kürschner bekommen es von erlegten Tieren."
        elseif e == "a" then t[#t + 1] = "Man kann es angeln."
        elseif e:sub(1, 2) == "b:" then t[#t + 1] = "Hergestellt mit " .. e:sub(3) .. "." end
    end
    t[#t + 1] = "Im Auktionshaus kannst du danach suchen."
    return table.concat(t, " ")
end
function QF.HaendlerLeer(suche, wahl)   -- ehrlicher Satz, wenn die Liste leer ist
    if (QF.HaendlerOffen or 0) > 0 then return "Gegenstände werden geladen ..." end
    if #QF.Glatt(suche) >= 2 then return "Kein Händler deiner Seite verkauft etwas mit diesem Namen, soweit bekannt." .. (next(wahl) and " Schalte die Bilder oben aus, dann suche ich überall." or "") end
    if wahl[QUEST] then return "Gerade verlangt keine deiner Quests etwas, das du beim Händler kaufen kannst." end
    return "Hier ist nichts bekannt."
end
local function geld(k)
    local g, s, c, t = math.floor(k / 10000), math.floor(k / 100) % 100, k % 100, {}
    if g > 0 then t[#t + 1] = g .. " Gold" end
    if s > 0 then t[#t + 1] = s .. " Silber" end
    if c > 0 then t[#t + 1] = c .. " Kupfer" end
    return table.concat(t, " ")
end
function QF.HaendlerZeile(o)   -- Text der Listenzeile, rechts daneben steht die Entfernung
    if o.nichts then return "|cff9d9d9d" .. o.name .. "|r |cffff8855nicht beim Händler|r" end
    if not o.ware then return o.name .. " |cff9d9d9d" .. #o.haendler.waren .. (#o.haendler.waren == 1 and " Ware|r" or " Waren|r") end
    return (o.quest and "|cffffd100" or "") .. o.ware.name .. (o.quest and "|r" or "") .. (o.noch and o.noch > 0 and " |cffffd100noch " .. o.noch .. "|r" or "") .. (o.plus and " |cff20ff00" .. o.plus .. "|r" or "") .. " |cff9d9d9d" .. o.name .. "|r"
end
local function bedingung(w)
    if w.ruf == "R" then return "Braucht einen Rang aus Schlachtfeldern" end
    local f, st = w.ruf:match("^(%d+):(%d+)$")
    if not f then return end
    local i = C_Reputation and ruf(C_Reputation.GetFactionDataByID, tonumber(f))
    local n = _G["FACTION_STANDING_LABEL" .. (tonumber(st) + 1)]
    return "Braucht Ruf" .. (type(i) == "table" and type(i.name) == "string" and ": " .. i.name or "") .. (type(n) == "string" and " (" .. n .. ")" or "")
end
function QF.HaendlerTipp(o)
    if o.nichts then GameTooltip:AddLine("Das verkauft kein Händler, soweit bekannt.", 1, 0.53, 0.33, true); GameTooltip:AddLine(herkunft(o.nichts), 1, 1, 1, true); return end
    local w = o.ware
    if w then
        if o.quest then GameTooltip:AddLine("Für die Quest: " .. o.quest .. (o.noch > 0 and ", noch " .. o.noch .. " nötig" or ""), 1, 0.82, 0, true) end
        if o.plus then GameTooltip:AddLine("Besser für dich: " .. o.plus, 0.13, 1, 0) end
        if w.preis then GameTooltip:AddLine("Preis: " .. geld(w.preis) .. (w.stueck > 1 and " für " .. w.stueck .. " Stück" or ""), 1, 1, 1) end
        if w.ab > 1 then local zu = w.ab > (UnitLevel("player") or 1); GameTooltip:AddLine("Ab Stufe " .. w.ab, 1, zu and 0.33 or 1, zu and 0.33 or 1) end
        if not tragbar(w) then GameTooltip:AddLine("Nichts für deine Klasse", 1, 0.33, 0.33) end
        local b = bedingung(w); if b then GameTooltip:AddLine(b, 1, 0.53, 0.33, true) end
        return
    end
    local n, je = {}, {}
    for _, x in ipairs(o.haendler.waren) do if not je[x.sorte] then n[#n + 1] = x.sorte end; je[x.sorte] = (je[x.sorte] or 0) + 1 end
    for _, so in ipairs(n) do
        local t, z = {}, 0
        for _, x in ipairs(o.haendler.waren) do if x.sorte == so and z < 3 then z = z + 1; t[z] = x.name end end
        GameTooltip:AddLine(SORTE[so] .. ": |cffffffff" .. table.concat(t, ", ") .. (je[so] > z and " und " .. je[so] - z .. " mehr" or "") .. "|r", 1, 0.82, 0, true)
    end
end
