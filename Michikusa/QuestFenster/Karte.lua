if not MichikusaKern.an("QuestFenster") then return end -- Ziele auf der Weltkarte: kleine Symbolleiste unten in der Karte. Klick auf ein Symbol zeigt die Orte als Punkte und als
-- Liste nach Entfernung, Klick auf einen Eintrag setzt ihn als Ziel im Quest-Fenster (mit Pfeil und Wegbeschreibung).
local QF = QuestFenster
local ORTE = QuestFensterOrte or {}
local T, I = "Interface\\Minimap\\Tracking\\", "Interface\\Icons\\"
local KAT = {   -- Schluessel, Name, Bilder (das erste, das es im Spiel gibt)
    { "gasthaus", "Orte und Gasthäuser", T .. "Innkeeper", I .. "INV_Misc_Rune_01" },
    { "flug", "Flugpunkte", T .. "FlightMaster", I .. "Ability_Rogue_Sprint" },
    { "reparatur", "Reparatur", T .. "Repair", I .. "Trade_BlackSmithing" },
    { "klasse", "Für deine Klasse", T .. "Class", I .. "INV_Misc_Book_09" },
    { "beruf", "Berufslehrer", T .. "Profession", I .. "Trade_Engineering" },
    { "bank", "Bank und Auktionshaus", T .. "Banker", I .. "INV_Misc_Coin_01" },
    { "dungeon", "Dungeons und Schlachtzüge", I .. "INV_Misc_Key_14", I .. "INV_Misc_Key_03" },
    { "tier", "Seltene Tiere zum Zähmen", I .. "Ability_Hunter_BeastTaming", I .. "Ability_Hunter_BeastCall", klasse = "HUNTER" },
    { "selten", "Seltene Gegner", I .. "INV_Misc_Head_Dragon_01", I .. "INV_Misc_Bone_HumanSkull_01" },
    { "beute", "Beute für dich", I .. "INV_Box_01", I .. "INV_Misc_Bag_08" },
    { "gilde", "Gilde gründen und Wappenrock", I .. "INV_Shirt_GuildTabard_01", I .. "INV_Misc_Note_01" },
    { "gruppe", "Deine Gruppe", I .. "INV_Misc_GroupLooking", I .. "INV_Misc_GroupNeedMore" },
    { "haendler", "Händler: Waren finden", I .. "INV_Misc_Coin_02", I .. "INV_Misc_Coin_01", wenn = function() return QuestFensterHaendler ~= nil end },
    { "rezept", "Rezepte, die dir fehlen", I .. "INV_Scroll_03", I .. "INV_Misc_Note_01", wenn = function() return QF.RezepteZeigen and QF.RezepteZeigen() end },
    { "quests", "Quests zum Abgeben", "Interface\\GossipFrame\\ActiveQuestIcon", I .. "INV_Misc_Book_08", vorn = 0, quest = "abgabe", leer = "Gerade kannst du keine Quest abgeben." },
    { "offen", "Angenommene Quests", "Interface\\GossipFrame\\AvailableQuestIcon", I .. "INV_Misc_Note_02", vorn = 1, quest = "offen", leer = "In deinem Questbuch ist gerade nichts mehr zu erledigen." },
}
-- Filter ueber der Liste (Name wie im Zusatz der Orte, Bild). Nichts gewaehlt = alle, mehrere gehen auch. Je Charakter gemerkt.
local FILTER = { beruf = { { "Alchemie", "Trade_Alchemy" }, { "Bergbau", "Trade_Mining" }, { "Ingenieurskunst", "Trade_Engineering" }, { "Kräuterkunde", "Trade_Herbalism" },
    { "Kürschnerei", "INV_Misc_Pelt_Wolf_01" }, { "Lederverarbeitung", "INV_Misc_ArmorKit_17" }, { "Schmiedekunst", "Trade_BlackSmithing" }, { "Schneiderei", "Trade_Tailoring" },
    { "Verzauberkunst", "Trade_Engraving" }, { "Angeln", "Trade_Fishing" }, { "Erste Hilfe", "Spell_Holy_SealOfSacrifice" }, { "Kochkunst", "INV_Misc_Food_15" },
    { "Waffenmeister", "INV_Sword_27" }, { "Reiten", "Ability_Mount_RidingHorse" } },
    klasse = { { "Klassenlehrer", "INV_Misc_Book_09" }, { "Tierausbilder", "Ability_Hunter_BeastTraining" }, { "Stallmeister", "Ability_Hunter_BeastCall" }, { "Portallehrer", "Spell_Arcane_PortalIronForge" },
        { "Dämonenausbilder", "Spell_Shadow_SummonImp" }, { "Gifte", "Ability_Poisons" }, { "Reagenzien", "INV_Misc_Dust_02" } } }
-- Rang der Berufslehrer aus ihrem Titel. "Passt zu mir": Lehrer deiner Berufe, die dir den naechsten Rang beibringen.
local RANG = { [2] = "Geselle", [3] = "Experte", [4] = "Fachmann", [5] = "Meister" }
local RANGFILTER = { "Passt zu mir", "Geselle", "Experte", "Fachmann", "Meister" }
local WORTE = {   -- Woerter ueber der Liste, von denen immer nur eins gilt: Name, Stand, Farbe, Hinweis
    flug = { { "Fehlt noch", "nein", "|cffff5555", "nur Flugpunkte, die dir noch fehlen" }, { "Hast du", "ja", "|cff40ff40", "nur Flugpunkte, die du schon hast" } } }
local KOENNEN = { ["Erste Hilfe"] = 129, Kochkunst = 185, Angeln = 356, Bergbau = 186, ["Kräuterkunde"] = 182, ["Kürschnerei"] = 393, Schmiedekunst = 164, Lederverarbeitung = 165,
    Schneiderei = 197, Ingenieurskunst = 202, Alchemie = 171, Verzauberkunst = 333 }
local ZEILEN, NADELN, JE = 9, 160, 60   -- Zeilen der Liste, Punkte auf der Karte insgesamt und je Symbol
local leiste, feld, nadeln, aktiv = nil, nil, {}, nil
local function ruf(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b = pcall(fn, ...)
    if ok and not (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return a, b end
end
local function ruf2(fn, ...)   -- wie ruf, aber alle Rueckgaben (Liste der Kinder)
    if type(fn) ~= "function" then return end
    local e = { pcall(fn, ...) }
    if e[1] then return (unpack or table.unpack)(e, 2) end
end
local function bildVon(k)
    local p = k[3]
    if GetFileIDFromPath and not ruf(GetFileIDFromPath, p) then p = k[4] end
    return p
end
local function bild(t, k) t:SetTexture(bildVon(k)) end
local function koennen(beruf)   -- eigener Wert, Hoechstwert; nil = Beruf nicht gelernt oder keine Auskunft
    local i = KOENNEN[beruf] and C_SkillInfo and ruf(C_SkillInfo.GetSkillLineInfoByID, KOENNEN[beruf])
    if type(i) == "table" and type(i.maxRank) == "number" and i.maxRank > 0 then return i.rank or 0, i.maxRank end
end
local function weiter(o)   -- true: bringt den naechsten Rang bei; false: eigener Beruf, aber kein Fortschritt; nil: fremder Beruf oder Lehrer ohne Rang
    local _, max = koennen(o.zusatz)
    if not max then return end
    if max >= 300 then return false end
    if not o.rang then return end
    return o.rang >= math.floor(max / 75) + 1
end
local lesen = {}
local function eintraege(schl)   -- Text einmal zerlegen, nur eigene Seite und Klasse behalten
    if lesen[schl] then return lesen[schl] end
    local l, seite, klasse = {}, (ruf(UnitFactionGroup, "player") or ""):sub(1, 1), select(2, UnitClass("player"))
    for e in (ORTE[schl] or ""):gmatch("[^;]+") do
        local k, x, y, s, name, titel, zus, nr = e:match("^(%d+)|([%d.]+)|([%d.]+)|(%a)|([^|]*)|([^|]*)|([^|]*)|(%d*)$")
        local rang
        if k and (schl == "klasse" or schl == "beruf") then
            local vorn, hinten = zus:match("^([^:]*):?(.*)$")
            if schl == "beruf" then zus, rang = vorn, tonumber(hinten) else zus = ("," .. vorn .. ","):find("," .. klasse .. ",", 1, true) and hinten or nil end
        end
        if k and zus and (s == "N" or s == seite) then
            l[#l + 1] = { k = tonumber(k), x = tonumber(x) / 100, y = tonumber(y) / 100, name = name, titel = titel, nr = tonumber(nr), rang = rang, bild = schl == "tier" or schl == "selten",
                zusatz = (schl == "tier" or schl == "selten") and zus ~= "" and "Stufe " .. zus or zus }
        end
    end
    lesen[schl] = l
    return l
end
QF.Orte = eintraege   -- auch fuer den Weitblick der Minikarte
-- Beute, die sich lohnt: Questbelohnungen, Bosse, seltene Gegner mit festem Ort (Beute.lua). Mit dem Addon Berater nur, was fuer die
-- gewaehlte Aufgabe besser ist als das Angelegte; ohne ihn alles, was die Klasse auf dieser Stufe tragen kann.
local BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local bOrte, bQuests, bOffen, bZeit, bRunde
local hZeit
local function hat(maske, b) return math.floor(maske / b) % 2 == 1 end
local function teile(t, muster) local l = {}; for e in (t or ""):gmatch("[^;]+") do l[#l + 1] = { e:match(muster) } end return l end
local function berater() return BeraterDaten and type(BeraterDaten.urteil) == "function" and BeraterDaten or nil end
local function beute()
    local d, l = QuestFensterBeute, {}
    bOffen, bZeit = 0, GetTime()
    if not d then return l end
    if not bOrte then   -- erst beim ersten Klick zerlegen
        bOrte = teile(d.orte, "^(%d+)|([%d.]+)|([%d.]+)|([^|]+)|?([^|]*)|?(%d?)$")
        bQuests = teile(d.quests, "^(%d+)|(%a)|(%d+)|(%d+)|(%d+)|(.+)$")
    end
    local stufe, b, seite = UnitLevel("player") or 1, BIT[select(2, UnitClass("player"))] or 0, (ruf(UnitFactionGroup, "player") or ""):sub(1, 1)
    if b == 0 then return l end
    local B = berater()
    for s = stufe + 2, math.max(1, stufe - (B and 8 or 3)), -1 do
        for nr, maske, quellen in (d.stufen[s] or ""):gmatch("(%d+),(%d+),([^;]+)") do
            if hat(tonumber(maske), b) then
                local id, q = tonumber(nr), {}
                for art, n in quellen:gmatch("(%a)(%d+)") do
                    local ort, o = nil, {}
                    if art == "q" then
                        local z = bQuests[tonumber(n)]
                        if z and (z[2] == "N" or z[2] == seite) and (z[5] == "0" or hat(tonumber(z[5]), b)) and not ruf(C_QuestLog.IsQuestFlaggedCompleted, tonumber(z[1])) then
                            ort = bOrte[tonumber(z[4])]; o.titel = "Belohnung: " .. z[6]; o.zusatz = ort and ort[4] or ""
                            if z[3] ~= "0" and not ruf(C_QuestLog.IsQuestFlaggedCompleted, tonumber(z[3])) then o.vor = "Davor kommt noch eine andere Quest." end
                        end
                    else
                        ort = bOrte[tonumber(n)]
                        if ort then
                            o.titel = (art == "b" and "Boss: " or "Seltener Gegner: ") .. ort[4]
                            o.zusatz = art == "b" and ort[5] or ort[5] ~= "" and "Stufe " .. ort[5] or ""
                            if ort[6] == "1" then o.vor = "Der Eingang ist noch nicht im Spiel geprüft." end
                        end
                    end
                    if ort then o.k, o.x, o.y = tonumber(ort[1]), tonumber(ort[2]) / 100, tonumber(ort[3]) / 100; q[#q + 1] = o end
                end
                if #q > 0 and bOffen < 60 then   -- je Runde hoechstens 60 Gegenstaende beim Spiel nachfragen
                    local link, gut, plus = "item:" .. id, true, nil
                    local name, voll = ruf(C_Item and C_Item.GetItemInfo or GetItemInfo, link)
                    if not name then
                        bOffen = bOffen + 1; gut = false
                        if C_Item and C_Item.RequestLoadItemDataByID then ruf(C_Item.RequestLoadItemDataByID, id) end
                    elseif B then
                        local r = ruf(B.urteil, link)
                        gut = r and r.art == "besser" and not r.leichter and (not r.spaeter or (r.abStufe or 99) <= stufe + 2)
                        if gut then plus = (r.proz and B.plus(r.proz) or "") .. (r.spaeter and r.abStufe and ", ab " .. r.abStufe or "") end
                    end
                    if gut then
                        for _, o in ipairs(q) do o.item, o.name, o.plus, o.farbe = id, name, plus, type(voll) == "string" and voll:match("^(|c.-)|H") or "|cffffffff"; l[#l + 1] = o end
                    end
                end
            end
        end
    end
    return l
end
local function einmal(l)   -- je Gegenstand nur die naechste Quelle
    local r, da = {}, {}
    for _, o in ipairs(l) do if not da[o.item] then da[o.item] = true; r[#r + 1] = o end end
    return r
end
local function nachEntfernung(l)
    local karte = ruf(C_Map.GetBestMapForUnit, "player")
    local ich = karte and ruf(C_Map.GetPlayerMapPosition, karte, "player")
    local hier, w
    if ich then hier, w = ruf(C_Map.GetWorldPosFromMapPos, karte, ich) end
    local r = {}
    for i, o in ipairs(l) do
        o.m = nil
        local k, p = ruf(C_Map.GetWorldPosFromMapPos, o.k, CreateVector2D(o.x, o.y))
        if w and p and k == hier then o.m = math.sqrt((p.x - w.x) ^ 2 + (p.y - w.y) ^ 2) end
        o.n = i; r[i] = o
    end
    table.sort(r, function(a, b)
        if (a.m == nil) ~= (b.m == nil) then return a.m ~= nil end
        if a.m and a.m ~= b.m then return a.m < b.m end
        return a.n < b.n
    end)
    return r
end
local function gebiet(o)
    local i = ruf(C_Map.GetMapInfo, o.k)
    return i and i.name or ""
end
local function meter(m) return not m and "anderer Kontinent" or m >= 1000 and ("%.1f km"):format(m / 1000):gsub("%.", ",") or math.floor(m / 10 + 0.5) * 10 .. " m" end
-- Kleines lebendes Bild des Tiers, Gegners oder Lehrers unter dem Hinweis. Kennt das Spiel ihn noch nicht, wird kurz nachgefragt;
-- kommt nichts, bleibt das Bild einfach weg.
local figur, frager
local function figurWeg() if figur then figur.nr = nil; figur:Hide() end end
local function reittierBild(item)   -- Darstellungsnummer des Reittiers, das dieser Gegenstand beibringt
    local J = C_MountJournal
    local id = J and item and ruf(J.GetMountFromItem, item)
    if not id then return end
    local d = ruf(J.GetMountInfoExtraByID, id)
    if type(d) == "number" and d > 0 then return d end
    local l = ruf(J.GetMountAllCreatureDisplayInfoByID, id)
    return type(l) == "table" and l[1] and l[1].creatureDisplayID or nil
end
local function figurZeig(nr, bild_)   -- bild_: Darstellungsnummer statt Gegnernummer (Reittiere)
    if bild_ then nr = -bild_ end   -- eigener Merker, damit sich beides nicht verwechselt
    if not nr then figurWeg() return end
    if not figur then
        figur = CreateFrame("Frame", "QuestFensterFigur", UIParent, "BackdropTemplate")
        figur:SetSize(170, 170); figur:SetFrameStrata("TOOLTIP"); figur:SetClampedToScreen(true)
        figur:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        figur:SetBackdropColor(0.05, 0.05, 0.08, 0.95); figur:SetBackdropBorderColor(0.6, 0.5, 0.35, 1)
        figur.modell = CreateFrame("PlayerModel", nil, figur)
        figur.satz = figur.modell:CreateFontString(nil, "OVERLAY"); figur.satz:SetFont(STANDARD_TEXT_FONT, 11, ""); figur.satz:SetTextColor(0.75, 0.72, 0.66); figur.satz:SetPoint("BOTTOM", figur, "BOTTOM", 0, 7); figur.satz:SetWidth(156); figur.satz:SetWordWrap(true)
        figur.modell:SetPoint("TOPLEFT", 5, -5); figur.modell:SetPoint("BOTTOMRIGHT", -5, 5)
        figur.modell:SetScript("OnModelLoaded", function(m)
            if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0) end
            if m.SetCamDistanceScale then pcall(m.SetCamDistanceScale, m, 1.05) end
            if m.SetRotation then pcall(m.SetRotation, m, 0.5) end
            if figur.nr then figur:SetAlpha(1) end
        end)
        if GameTooltip.HookScript then pcall(GameTooltip.HookScript, GameTooltip, "OnHide", figurWeg) end
    end
    if figur.nr == nr then return end
    figur.nr = nr; figur.satz:SetText(""); figur:SetHeight(170)
    figur:ClearAllPoints(); figur:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 0, -2)
    figur:SetAlpha(0); figur:Show()   -- sichtbar erst, wenn das Modell da ist
    pcall(figur.modell.ClearModel, figur.modell)
    if bild_ then pcall(figur.modell.SetDisplayInfo, figur.modell, bild_) return end
    pcall(figur.modell.SetCreature, figur.modell, nr)
    local function nochmal(rest)
        if figur.nr ~= nr or figur:GetAlpha() == 1 then return end
        if rest == 0 then if QF.FigurErklaeren == true then figur.satz:SetText("Neu in Forever: Das Bild zeigt das Spiel erst, wenn du der Figur begegnet bist."); figur:SetHeight(52); figur:SetAlpha(1) end return end
        frager = frager or CreateFrame("GameTooltip", "QuestFensterFrager", nil, "GameTooltipTemplate")
        pcall(frager.SetOwner, frager, WorldFrame or UIParent, "ANCHOR_NONE")
        pcall(frager.SetHyperlink, frager, ("unit:Creature-0-0-0-0-%d-0000000000"):format(nr)); pcall(frager.Hide, frager)
        pcall(figur.modell.SetCreature, figur.modell, nr)
        C_Timer.After(0.4, function() nochmal(rest - 1) end)
    end
    local fertig = type(QF.FigurBild) == "function" and tonumber((QF.FigurBild(nr))) or nil   -- noch nie begegnet: die bekannte Darstellung, statt gar kein Bild
    if fertig then C_Timer.After(0.2, function() if figur.nr == nr and figur:GetAlpha() ~= 1 then figur.satz:SetText("Aussehen aus Classic"); pcall(figur.modell.SetDisplayInfo, figur.modell, fertig) end end) return end
    C_Timer.After(0.3, function() nochmal(5) end)
end
QF.FigurZeig, QF.FigurWeg = figurZeig, figurWeg   -- auch fuer den Berater (Tierliste); erst GameTooltip:Show(), dann FigurZeig(Nummer)
local function tipp(f, o)
    GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
    if o.item and GameTooltip.SetHyperlink then GameTooltip:SetHyperlink("item:" .. o.item)
    elseif o.ware and GameTooltip.SetHyperlink then GameTooltip:SetHyperlink("item:" .. o.ware.nr); GameTooltip:AddLine("Händler: " .. o.name, 1, 0.82, 0)
    else GameTooltip:AddLine(o.name, 1, 0.82, 0) end
    if o.questNr then
        QF.QuestTipp(o)
        if o.k then GameTooltip:AddLine(gebiet(o) .. ", " .. meter(o.m), 0.5, 0.8, 1) end
        GameTooltip:AddLine("|cffffd166Klick:|r links verfolgen, mit Pfeil", 1, 1, 1); GameTooltip:Show(); figurZeig(nil)
        return
    end
    if o.haendler or o.nichts then
        QF.HaendlerTipp(o)
        if o.k then GameTooltip:AddLine(gebiet(o) .. ", " .. meter(o.m) .. (QF.EtageText and QF.EtageText(o) and ", " .. QF.EtageText(o) .. QF.EtagePfeil(o, 14) or QF.HoeheKurz and QF.HoeheKurz(o) and ", " .. QF.HoeheKurz(o) or ""), 0.5, 0.8, 1); GameTooltip:AddLine("|cffffd166Klick:|r als Ziel setzen", 1, 1, 1) end
        GameTooltip:Show(); local reit = o.ware and o.ware.sorte == "p" and reittierBild(o.ware.nr) or nil; figurZeig(not reit and type(o.haendler) == "table" and o.haendler.nr or nil, reit)
        return
    end
    if o.titel ~= "" or o.zusatz ~= "" then GameTooltip:AddLine(o.titel .. (o.titel ~= "" and o.zusatz ~= "" and ", " or "") .. o.zusatz, 1, 1, 1) end
    if KOENNEN[o.zusatz] then
        local w, max = koennen(o.zusatz)
        if w then GameTooltip:AddLine("Dein Können: " .. w .. " von " .. max, 0.8, 0.8, 0.8) end
        if weiter(o) then GameTooltip:AddLine("Bringt dich weiter, wenn dein Können und deine Stufe reichen", 0.25, 1, 0.25) end
    end
    if o.vor then GameTooltip:AddLine(o.vor, 0.62, 0.62, 0.62) end
    if o.rezepte then QF.RezeptTipp(o) end
    local dg = o.titel == "Dungeon" and QF.Dungeon and QF.Dungeon(o.name)
    if dg then
        local fb, wie = QF.DungeonFarbe(dg)
        GameTooltip:AddLine(("Stufe %d bis %d, "):format(dg.von, dg.bis) .. fb .. wie .. "|r", 1, 1, 1)
    end
    if o.stand and not o.rezepte then GameTooltip:AddLine(o.stand == "ja" and "Hast du schon" or "Fehlt dir noch: einmal hingehen und ansprechen", o.stand == "ja" and 0.25 or 1, o.stand == "ja" and 1 or 0.33, o.stand == "ja" and 0.25 or 0.33) end
    GameTooltip:AddLine(gebiet(o) .. ", " .. meter(o.m) .. (QF.EtageText and QF.EtageText(o) and ", " .. QF.EtageText(o) .. QF.EtagePfeil(o, 14) or QF.HoeheKurz and QF.HoeheKurz(o) and ", " .. QF.HoeheKurz(o) or ""), 0.5, 0.8, 1)
    GameTooltip:AddLine(o.guid and "Klick: hinführen, der Pfeil geht mit" or "Klick: als Ziel setzen", 0.25, 1, 0.25)
    GameTooltip:Show()
    figurZeig(o.nr or nil)   -- jede Figur, deren Nummer wir kennen (31.12.2026), bis dahin nur seltene Tiere und Gegner
end
local function flugStand(l) for _, o in ipairs(l) do local k = QF.FlugKennt(o.k, o.name); if k == nil then o.stand = nil else o.stand = k and "ja" or "nein" end end return l end
local fluege
local function flugOrte()   -- alle Flugpunkte der eigenen Seite, die dieser Charakter benutzen kann
    if not fluege then fluege = {}; for _, o in ipairs(eintraege("flug")) do if QF.FlugFuerMich(o) then o.flug = true; fluege[#fluege + 1] = o end end end
    return flugStand(fluege)
end
local STAND = { abgabe = { "|cffffd100", 1, 1, 1 }, offen = { "|cffffffff", 1, 1, 1 }, ja = { "|cff40ff40", 0.35, 1, 0.35 }, nein = { "|cffff5555", 1, 0.35, 0.35 } }
local zeichne
local rOffen = 0   -- Berufe, deren Fenster noch nie offen war
-- Ruhige Karte: Zeichen anderer Addons ausblenden, dauerhaft nach Auswahl oder nur solange eins unserer Symbole an ist.
-- Es werden nur Rahmen fremder Addons durchsichtig gemacht, nie die Zeichen des Spiels selbst.
local GRUPPEN = { { "ruhig", "Alles andere ausblenden, solange ein Symbol gewählt ist" }, { "quest", "Quests", "Questie", "Guidelime" }, { "sammeln", "Sammelpunkte", "GatherMate2" },
    { "andere", "Orte anderer Addons", "OneForAll", "ForeverDungeonJournal" }, { "ofaflug", "Flugmeister von", "OneForAll" }, { "questieorte", "Gasthäuser, Briefkästen und Flugmeister von", "Questie" }, { "ofaquest", "Quests noch einmal von", "OneForAll" }, { "weg", "Weg zum Ziel als gelbe Linie (auch Minikarte)" }, { "spur", "Zeichen auf der Minikarte, solange du geführt wirst" }, { "mini", "Dein Ziel auf der Minikarte" }, { "nahe", "Orte in deiner Nähe von selbst auf der Minikarte" },
    { "fahrplan", "Fahrplan an Hafen, Zeppelin und Tiefenbahn" } }
local eigen, verdeckt = {}, {}
function QF.EigenesBlatt(f) eigen[f] = true end   -- gehoert uns: wird nie ausgeblendet
local function an(schl)
    local d = QuestFensterDB and QuestFensterDB.karte
    if schl == "ofaflug" then return d ~= nil and d.ofaflug == true end   -- ab Werk aus: unsere Flugpunkte kann man anklicken
    if schl == "questieorte" then return d ~= nil and d.questieorte == true end   -- ab Werk aus: die liegen genau auf unseren Zeichen
    if schl == "ofaquest" then return d ~= nil and d.ofaquest == true or QuestieLoader == nil end   -- ab Werk aus, solange Questie dieselben Quests zeigt
    return not (d and d[schl] == false)
end
QF.KarteAn, QF.KarteGruppen, QF.KarteNeu = an, GRUPPEN, function() if zeichne then zeichne() end end
local function grosseKarte()   -- Welt oder Kontinent
    local info = ruf(C_Map.GetMapInfo, WorldMapFrame:GetMapID())
    return type(info) == "table" and (info.mapType == 1 or info.mapType == 2)
end
-- Was Questie an Orten zeigt und wir auch haben. Briefkaesten und Versammlungssteine haben wir nicht: die bleiben im Gebiet und in der Stadt stehen,
-- auf der Karte des Kontinents und der Welt verdecken sie nur alles.
local AUCHBEIUNS = { Innkeeper = true, ["Flight Master"] = true, Repair = true, Banker = true, Auctioneer = true, ["Class Trainer"] = true }
QF.AuchBeiUns = AUCHBEIUNS
local imSpiel = {}   -- Quests, die das Spiel auf dieser Karte selbst mit rundem Zeichen zeigt, und solche mit einem Zeichen von uns: jede nur einmal
local function spielQuests()
    imSpiel = {}
    if type(WorldMapFrame.EnumeratePinsByTemplate) ~= "function" then return end
    pcall(function()
        for pin in WorldMapFrame:EnumeratePinsByTemplate("QuestPinTemplate") do
            local id = pin.questID or pin.GetQuestID and pin:GetQuestID()
            if id and pin:IsShown() then imSpiel[id] = true end
        end
    end)
end
local fest, aktivOder
local function gruppe(f, schicht)   -- schicht: Zeichen auf der gemeinsamen Schicht von Questie (ab 12.22), frueher hatte jedes seinen eigenen Rahmen
    if eigen[f] or not f:IsShown() or (f.IsForbidden and f:IsForbidden() == true) then return end
    local v = f.pinTemplate
    if schicht or type(v) == "string" then
        if not schicht and v:find("GatherMate", 1, true) then return "sammeln" end
        if schicht or v:find("HereBeDragons", 1, true) then
            local s = type(f.icon) == "table" and f.icon.data and f.icon or f
            local d = s.data   -- Questie: "hier abgeben" noch einmal an derselben Stelle
            if type(d) == "table" and d.Type == "complete" and imSpiel[d.Id] then return "doppelt" end
            local m = s.isManualIcon and s.manualType
            if m and m ~= "any" and (AUCHBEIUNS[m] or grosseKarte()) then return "questieorte" end   -- "any" hat der Spieler selbst gesetzt
            return "quest"
        end
        return   -- Zeichen des Spiels
    end
    if f.detailTilePool or f.OnAcquired or f.owningMap then return end   -- Kartenbild und Spielzeichen
    if type(f.entry) == "table" then
        if f.entry.kind == "flight" then return "flugfremd" end   -- Flugmeister von OneForAll: unsere kann man anklicken
        if (f.entry.kind == "dungeon" or f.entry.kind == "raid") and aktivOder("dungeon") then return "doppelt" end   -- unsere Dungeons stehen gerade da
    end
    if f.badge and f.tex then return "ofaquest" end
    return "andere"
end
local function maus(f, m)
    if f.IsMouseEnabled and f:IsMouseEnabled() == true and not (f.IsProtected and f:IsProtected() == true and InCombatLockdown()) then m[f] = true; f:EnableMouse(false) end
end
local function ruhe()
    local alle, weg = aktiv ~= nil and an("ruhig"), {}
    local function pruefe(f, schicht)
        local g = gruppe(f, schicht)
        if g == "flugfremd" and (alle or an("ofaflug")) then g = "andere" elseif g == "flugfremd" then g = "ofaflug" end
        if not (g and (alle or g == "doppelt" or not an(g))) then return end
        local v, neu = verdeckt[f], false
        if not v then v = { a = 1, m = {} }; neu = true end
        if f:GetAlpha() > 0 then v.a = f:GetAlpha(); f:SetAlpha(0); neu = true end
        maus(f, v.m)
        if neu then for _, k in ipairs({ f:GetChildren() }) do maus(k, v.m) end end
        verdeckt[f] = v; weg[f] = true
    end
    for _, f in ipairs({ WorldMapFrame:GetCanvas():GetChildren() }) do
        local v = f.pinTemplate
        if type(v) == "string" and v:find("HereBeDragons", 1, true) and type(f.icon) ~= "table" and f:GetChildren() then
            for _, k in ipairs({ f:GetChildren() }) do pruefe(k, true) end
        else pruefe(f) end
    end
    for f, v in pairs(verdeckt) do
        if not weg[f] then
            if f:GetAlpha() == 0 then f:SetAlpha(v.a) end
            for k in pairs(v.m) do k:EnableMouse(true) end
            verdeckt[f] = nil
        end
    end
end
local function istZiel(z, o)
    if o.questNr then return z == nil and QF.AktiveQuest() == o.questNr end
    return z ~= nil and z.guid == o.guid and (o.guid ~= nil or z.name == o.name and z.x == o.x)
end
local function waehle(o, kat)
    kat = kat or aktiv
    if o.questNr then   -- Quest: links verfolgen, der Pfeil kommt von dort
        QF.QuestWaehlen(o.questNr)
        if o.k and not InCombatLockdown() and WorldMapFrame.SetMapID and WorldMapFrame:GetMapID() ~= o.k then pcall(WorldMapFrame.SetMapID, WorldMapFrame, o.k) end
        GameTooltip:Hide(); feld.zu = true; zeichne() return
    end
    if not o.k then return end   -- gibt es bei keinem Haendler: nichts, wohin der Pfeil zeigen koennte
    QF.SetzeZiel({ k = o.k, x = o.x, y = o.y, name = o.name, titel = o.titel, zusatz = o.zusatz, guid = o.guid, bild = not o.guid and (o.symbol or kat and bildVon(kat)) or nil, art = QF.SpurArt and kat and QF.SpurArt(kat[1], o) or nil,
        ware = type(o.ware) == "table" and o.ware.nr or nil, warenname = type(o.ware) == "table" and o.ware.name or nil, noch = o.noch and o.noch > 0 and o.noch or nil })   -- Ware: das Ziel verschwindet nach dem Kauf
    if not InCombatLockdown() and WorldMapFrame.SetMapID and WorldMapFrame:GetMapID() ~= o.k then pcall(WorldMapFrame.SetMapID, WorldMapFrame, o.k) end
    GameTooltip:Hide(); feld.zu = true; zeichne()   -- Liste zuklappen, damit der gewaehlte Punkt frei liegt
end
local function nadel(i)
    if nadeln[i] then return nadeln[i] end
    local n = CreateFrame("Button", nil, WorldMapFrame:GetCanvas())
    n:SetSize(22, 22); n:SetFrameStrata("HIGH"); n:SetFrameLevel(2500)
    n.bild = n:CreateTexture(nil, "ARTWORK"); n.bild:SetAllPoints()
    n.rand = n:CreateTexture(nil, "OVERLAY"); n.rand:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight"); n.rand:SetPoint("CENTER"); n.rand:SetSize(38, 38); n.rand:SetBlendMode("ADD")
    n:SetScript("OnEnter", function() tipp(n, n.o) end); n:SetScript("OnLeave", function() GameTooltip:Hide() end)
    n:SetScript("OnClick", function() waehle(n.o, n.kat) end)
    n.etage = n:CreateTexture(nil, "OVERLAY"); n.etage:SetTexture("Interface\\Minimap\\MiniMap-PositionArrows"); n.etage:SetSize(15, 15); n.etage:SetPoint("LEFT", n, "RIGHT", -5, 0); n.etage:Hide()   -- oben oder unten im Gebaeude
    nadeln[i] = n; eigen[n] = true
    return n
end
function fest(k) local d = QuestFensterCharDB and QuestFensterCharDB.fest; return d ~= nil and d[k[1]] == true end   -- "immer zeigen", je Charakter
function aktivOder(schl)   -- steht dieses Symbol gerade auf der Karte?
    for _, k in ipairs(KAT) do if k[1] == schl then return k == aktiv or fest(k) end end
end
local function zeichneNadeln()
    local z, karte, leinwand = 0, WorldMapFrame:GetMapID(), WorldMapFrame:GetCanvas()
    local breit, hoch, s = leinwand:GetWidth(), leinwand:GetHeight(), leinwand:GetScale()
    local ziel = QF.Ziel()
    spielQuests()
    -- gezeigt wird das gerade gewaehlte Symbol und alles, was "immer zeigen" angehakt hat. Auf der Karte des Kontinents und der Welt auch,
    -- dort etwas kleiner und dicht beieinander liegende Punkte desselben Symbols nur einmal
    local info = ruf(C_Map.GetMapInfo, karte)
    local art = type(info) == "table" and info.mapType or 3
    local gross = art == 1 or art == 2
    local belegt = {}   -- auf der grossen Karte: zwei Zeichen verschiedener Art am selben Ort stehen nebeneinander statt uebereinander
    local function frei(x, y)
        for i = 0, 3 do
            local nx, da = x + i * 0.016, false
            for _, b in ipairs(belegt) do if math.abs(b[1] - nx) < 0.013 and math.abs(b[2] - y) < 0.019 then da = true break end end
            if not da then return nx end
        end
        return x
    end
    local function male(kat)
        local schon, da, je = {}, {}, 0   -- je Haendler nur ein Punkt, auch wenn mehrere seiner Waren in der Liste stehen
        for _, o in ipairs(kat.liste or {}) do
            if z >= NADELN or je >= JE then break end
            local ox, oy, klein = o.x, o.y, 1
            local hier = o.k == karte and not (o.questNr and imSpiel[o.questNr])   -- das Spiel zeigt sie schon
            if not hier and o.k and o.k ~= karte and gross and not (o.questNr and imSpiel[o.questNr]) and (art == 1 or QF.Kontinent(o.k) == karte) then
                if not o.wv then o.wk, o.wv = ruf(C_Map.GetWorldPosFromMapPos, o.k, CreateVector2D(o.x, o.y)) end
                local _, q = ruf(C_Map.GetMapPosFromWorldPos, o.wk, o.wv, karte)
                if o.wv and q and q.x > 0 and q.x < 1 and q.y > 0 and q.y < 1 then
                    ox, oy, klein, hier = q.x, q.y, 0.75, true
                    for _, d in ipairs(da) do if d[3] == o.stand and math.abs(d[1] - ox) < 0.012 and math.abs(d[2] - oy) < 0.016 then hier = false break end end
                    if hier then da[#da + 1] = { ox, oy, o.stand } end
                end
            end
            if hier and not (o.haendler and schon[o.haendler]) then
                if o.haendler then schon[o.haendler] = true end
                z = z + 1; je = je + 1
                if gross and not o.questNr then ox = frei(ox, oy); belegt[#belegt + 1] = { ox, oy } end
                local n, t = nadel(z), klein / (s and s > 0 and s or 1)
                n.o, n.kat, n.px, n.py = o, kat, ox, oy; if o.symbol then n.bild:SetTexture(o.symbol) else bild(n.bild, kat) end local f = STAND[o.stand]; if f then n.bild:SetVertexColor(f[2], f[3], f[4]) else n.bild:SetVertexColor(1, 1, 1) end n:SetScale(t)
                n:ClearAllPoints(); n:SetPoint("CENTER", leinwand, "TOPLEFT", ox * breit / t, -oy * hoch / t)
                n.rand:SetShown(istZiel(ziel, o)); n:Show()
                local et = QF.Etage and QF.Etage(o)
                n.etage:SetShown(et ~= nil); if et then n.etage:SetTexCoord(0, 1, et == "o" and 0 or 0.5, et == "o" and 0.5 or 1) end
            end
        end
    end
    if breit and breit > 0 then
        if aktiv then male(aktiv) end
        for _, k in ipairs(KAT) do if k ~= aktiv and fest(k) then male(k) end end
    end
    for i = 1, z do local q = nadeln[i].o.questNr; if q then imSpiel[q] = true end end   -- erst danach: betrifft nur noch Questie
    for i = z + 1, #nadeln do nadeln[i]:Hide() end
end
local function gewaehlt(schl)   -- Tabelle der gewaehlten Filter dieses Charakters
    QuestFensterCharDB = QuestFensterCharDB or {}
    local d = QuestFensterCharDB; d.filter = d.filter or {}; d.filter[schl] = d.filter[schl] or {}
    return d.filter[schl]
end
local suche = ""   -- Text im Suchfeld der Haendler
local function filtere(k)   -- k.voll = alle Orte, k.liste = was Liste und Karte zeigen
    if k[1] == "haendler" then k.filter = QF.HaendlerFilter(); k.liste = QF.HaendlerListe(suche, gewaehlt(k[1])) return end
    k.filter = nil
    local worte = WORTE[k[1]]
    if worte then
        if k[1] == "flug" then flugStand(k.voll) end
        local f = gewaehlt(k[1]); k.liste, k.zahl = {}, {}
        for _, w in ipairs(worte) do k.zahl[w[2]] = 0 end
        for _, o in ipairs(k.voll) do
            if o.stand then k.zahl[o.stand] = k.zahl[o.stand] + 1 end
            local passt = not next(f)
            for _, w in ipairs(worte) do if f[w[1]] and (o.stand == w[2] or w[2] == "nein" and o.stand == nil) then passt = true end end
            if passt then k.liste[#k.liste + 1] = o end
        end
        return
    end
    if FILTER[k[1]] then   -- nur Symbole zeigen, zu denen es etwas gibt
        local da = {}
        for _, o in ipairs(k.voll) do da[o.zusatz] = true end
        k.filter = {}
        for _, e in ipairs(FILTER[k[1]]) do if da[e[1]] then k.filter[#k.filter + 1] = e end end
    end
    local w, r = FILTER[k[1]] and gewaehlt(k[1]), k[1] == "beruf" and gewaehlt("rang")
    if not (w and next(w)) and not (r and next(r)) then k.liste = k.voll return end
    k.liste = {}
    for _, o in ipairs(k.voll) do
        local passt = not (w and next(w)) or w[o.zusatz]
        if passt and r and next(r) then
            local mir, ein = r["Passt zu mir"], r["Geselle"] or r["Experte"] or r["Fachmann"] or r["Meister"]
            if ein and not (o.rang and r[RANG[o.rang]]) then passt = false end
            if mir and (not koennen(o.zusatz) or weiter(o) == false) then passt = false end
        end
        if passt then k.liste[#k.liste + 1] = o end
    end
end
-- Rangfilter nach der echten Textbreite verteilen, damit nichts zusammenstoesst oder ueber den Rand ragt.
local function setzeRang(zahl, y)
    local platz, luecke, breit = 306, 0, {}
    for g = 12, 9, -1 do
        local summe = 0
        for i = 1, zahl do local b = feld.rang[i]; b.text:SetFont(STANDARD_TEXT_FONT, g, ""); breit[i] = math.ceil(b.text:GetStringWidth() or 0); summe = summe + breit[i] end
        luecke = math.min(16, math.floor((platz - summe) / (zahl - 1)))
        if luecke >= 9 then break end   -- sonst eine Nummer kleiner
    end
    local x = 12
    for i = 1, zahl do local b = feld.rang[i]; b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, y); b:SetSize(math.max(breit[i], 1), 18); x = x + breit[i] + luecke end
end
function zeichne()
    if not leiste then return end
    for _, b in ipairs(leiste.knoepfe) do b.licht:SetShown(aktiv == b.kat); b.fest:SetShown(fest(b.kat)); b.bild:SetDesaturated(false); b.bild:SetAlpha((aktiv == nil or aktiv == b.kat or fest(b.kat)) and 1 or 0.55) end
    zeichneNadeln(); ruhe()
    if not aktiv or feld.zu == true then feld:Hide() return end
    local l, ziel = aktiv.liste, QF.Ziel()
    feld.ab = math.max(0, math.min(feld.ab or 0, #l - ZEILEN))
    local B = aktiv[1] == "beute" and berater()
    feld.kopf:SetText("|cffffd100" .. aktiv[2] .. (aktiv.quest and " (" .. #l .. ")" or "") .. "|r" .. (B and " |cff9d9d9d" .. (ruf(B.name) or "") .. "|r" or ""))
    feld.leer:SetText(aktiv.leer or aktiv[1] == "gruppe" and (IsInGroup() and "Das Spiel nennt gerade keinen Standort." or "Du bist in keiner Gruppe.") or aktiv[1] == "rezept" and (rOffen > 0 and "Öffne einmal dein Berufsfenster, dann weiß ich, welche Rezepte du schon kannst." or "Kein Händler hat gerade ein Rezept, das dir fehlt.") or aktiv[1] == "haendler" and QF.HaendlerLeer(suche, gewaehlt("haendler")) or aktiv[1] ~= "beute" and "Hier ist nichts bekannt." or (bOffen or 0) > 0 and (bRunde or 0) < 20 and "Gegenstände werden geladen ..." or B and "Gerade nichts Besseres für dich bekannt." or "Für deine Stufe ist nichts bekannt.")
    feld.fest.haken:SetShown(fest(aktiv))
    local fil = aktiv.filter
    local flug = WORTE[aktiv[1]]; if flug and not (aktiv.zahl and aktiv.zahl[flug[1][2]] + aktiv.zahl[flug[2][2]] > 0) then flug = nil end
    local mitRang = aktiv[1] == "beruf" or flug ~= nil
    local worte, wahl = flug and { flug[1][1], flug[2][1] } or RANGFILTER, gewaehlt(flug and aktiv[1] or "rang")
    local feldH = aktiv[1] == "haendler" and 28 or 0   -- Platz fuer das Suchfeld
    feld.suche:SetShown(feldH > 0)
    local tief = (fil and 28 or 0) + (mitRang and 20 or 0) + feldH
    for i, b in ipairs(feld.rang) do
        b.name = worte[i] or false; b:SetShown(mitRang and b.name ~= false)
        if mitRang and b.name then
            local an_, zahl = wahl[b.name], flug and " (" .. aktiv.zahl[flug[i][2]] .. ")" or ""
            local hell = flug and flug[i][3] or "|cffffd100"
            b.text:SetText(((an_ or flug and not next(wahl)) and hell or "|cff9d9d9d") .. (an_ and flug and "> " or "") .. b.name .. zahl .. "|r")
        end
    end
    if mitRang then   -- gleich noch einmal: die Breite eines eben geaenderten Textes stimmt erst ein Bild spaeter
        local kat, n, y = aktiv, #worte, flug and -30 or -54
        setzeRang(n, y); C_Timer.After(0.05, function() if aktiv == kat and feld:IsShown() then setzeRang(n, y) end end)
    end
    for i, b in ipairs(feld.filter) do
        local e = fil and fil[i]
        b:SetShown(e ~= nil); b:SetPoint("TOPLEFT", 11 + (i - 1) * 22, -30 - feldH)
        if e then
            local w = gewaehlt(aktiv[1]); local ja, alle = w[e[1]] == true, next(w) == nil
            b.name = e[1]; b.bild:SetTexture(I .. e[2]); b.bild:SetDesaturated(not (ja or alle)); b.bild:SetAlpha((ja or alle) and 1 or 0.4); b.licht:SetShown(ja)
        end
    end
    for i = 1, ZEILEN do
        local b, o = feld.zeilen[i], l[i + feld.ab]
        b:SetPoint("TOPLEFT", 10, -30 - tief - (i - 1) * 19)
        b.o = o; b:SetShown(o ~= nil)
        if o then
            local an = istZiel(ziel, o)
            local was = ((aktiv[1] == "beruf" or aktiv[1] == "klasse") and o.zusatz ~= "" and o.zusatz .. (o.rang and ", " .. RANG[o.rang] or "") .. ": " .. o.name) or ((aktiv[1] == "tier" or aktiv[1] == "selten") and o.name .. " |cff9d9d9d" .. o.zusatz:gsub("Stufe ", "") .. "|r")
                or (aktiv[1] == "gasthaus" or aktiv[1] == "flug") and gebiet(o) .. " |cff9d9d9d" .. o.name .. "|r"
                or o.questNr and "|cff9d9d9d[" .. (o.stufe or "?") .. "]|r " .. (o.stand == "abgabe" and "|cffffd100" or "|cffffffff") .. o.name
                or (o.haendler or o.nichts) and QF.HaendlerZeile(o) or o.rezepte and o.name .. " |cff9d9d9d" .. o.zahl .. "|r" or o.item and (an and "" or o.farbe) .. o.name .. "|r" .. (o.plus and " |cff9d9d9d" .. o.plus .. "|r" or "") or o.name
            local dg = aktiv[1] == "dungeon" and QF.Dungeon and QF.Dungeon(o.name) or nil
            local buch = o.questNr and QF.QuestNachlesen; b.info:SetShown(dg ~= nil or buch ~= nil and buch ~= false); b.rechts:SetPoint("RIGHT", (dg or buch) and -23 or -2, 0)
            local st = dg and { (QF.DungeonFarbe(dg)) } or STAND[o.stand] or (aktiv[1] == "beruf" and weiter(o) and STAND.ja)   -- Flugpunkt: Farbe zeigt, ob man ihn hat; das gewaehlte Ziel bekommt dort einen Pfeil
            b.links:SetText((st and (an and "|cffffd100> |r" or "") .. st[1] or an and "|cff40ff40" or "|cffffffff") .. was .. "|r"); b.rechts:SetText("|cff80c8ff" .. (o.m and meter(o.m) or o.flug and select(2, QF.Kontinent(o.k)) or o.k and gebiet(o) or "") .. "|r" .. (QF.EtagePfeil and QF.EtagePfeil(o, 13) or ""))
        end
    end
    feld.leer:SetShown(#l == 0); feld.leer:SetPoint("TOPLEFT", 12, -32 - tief)
    for _, b in ipairs(feld.zeilen) do if b.drauf == true and b.o and b:IsShown() then tipp(b, b.o) end end   -- nach dem Rollen steht ein anderer Name unter der Maus
    feld:SetHeight(34 + tief + (#l == 0 and math.max(19, tonumber(feld.leer:GetStringHeight()) or 0) or math.min(ZEILEN, #l) * 19) + 8); feld:Show()
end
local function rahmen(f)
    f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    f:SetBackdropColor(0.05, 0.045, 0.055, 0.9); f:SetBackdropBorderColor(0.55, 0.45, 0.3, 1)
end
function QF.DungeonOrt(name) for _, o in ipairs(eintraege("dungeon")) do if o.name == name then return o end end end
local function rezepte() local l, offen = QF.Rezepte(); rOffen = #offen; return l end
-- Was die Minikarte in der Naehe von selbst zeigt (Naehe.lua), wichtigstes zuerst. je = innerhalb des Symbols getrennt zaehlen, max = so viele davon.
local naheL, naheZeit
function QF.NaheOrte()
    if naheL and GetTime() - naheZeit < 20 then return naheL end   -- Berufe und Stufe aendern sich selten
    local nach, stufe = {}, ruf(UnitLevel, "player") or 1
    for _, k in ipairs(KAT) do nach[k[1]] = k end
    local function sorte(schl, name, extra)
        local k, s = nach[schl], extra or {}
        if not k or k.klasse and k.klasse ~= select(2, UnitClass("player")) then return end
        local liste = {}
        for _, o in ipairs(schl == "flug" and flugOrte() or eintraege(schl)) do if not s.nur or s.nur(o) then liste[#liste + 1] = o end end
        s.schl, s.name, s.liste, s.bild = schl, name, liste, bildVon(k); naheL[#naheL + 1] = s
    end
    naheL, naheZeit = {}, GetTime()
    sorte("gasthaus", "Gasthaus"); sorte("flug", "Flugpunkt"); sorte("reparatur", "Reparatur")
    sorte("bank", "Bank und Auktionshaus", { je = function(o) return o.name:find("^Auktionator") and "a" or "b" end })
    sorte("klasse", "Für deine Klasse", { je = function(o) return o.zusatz end })
    sorte("beruf", "Berufslehrer", { je = function(o) return o.zusatz end, nur = function(o) return weiter(o) == true or (koennen(o.zusatz) ~= nil and o.rang == nil and weiter(o) ~= false) end })
    sorte("dungeon", "Dungeon oder Schlachtzug")
    local function passt(o) local s = tonumber((o.zusatz or ""):match("(%d+)")); return not s or s <= stufe + 3 end   -- viel zu starke Gegner nicht anpreisen
    sorte("tier", "Seltenes Tier zum Zähmen", { max = 3, nur = function(o) local s = tonumber((o.zusatz or ""):match("(%d+)")); return not s or s <= stufe end })
    sorte("selten", "Seltener Gegner, manchmal da", { max = 3, nur = passt })
    return naheL
end
local function fuelle(k)   -- Orte eines Symbols zusammenstellen, mit dem Filter, der dort gewaehlt ist
    if k[1] == "haendler" then QF.HaendlerStart(nachEntfernung); filtere(k)
    elseif k[1] == "beute" then k.liste = einmal(nachEntfernung(beute()))
    else k.voll = nachEntfernung(k[1] == "gruppe" and QF.Gruppe() or k[1] == "rezept" and rezepte() or k[1] == "flug" and flugOrte() or k.quest and QF.QuestOrte(k.quest) or eintraege(k[1])); filtere(k) end
end
local function fuelleFeste() for _, k in ipairs(KAT) do if k ~= aktiv and fest(k) then pcall(fuelle, k) end end end
local function festUm(k)   -- an oder aus
    QuestFensterCharDB = QuestFensterCharDB or {}
    local d = QuestFensterCharDB; d.fest = d.fest or {}; d.fest[k[1]] = not d.fest[k[1]] or nil
    if d.fest[k[1]] and k ~= aktiv then pcall(fuelle, k) end
    zeichne()
end
local function baueLeiste()
    local halt = WorldMapFrame.ScrollContainer or WorldMapFrame
    leiste = CreateFrame("Frame", "QuestFensterZiele", WorldMapFrame, "BackdropTemplate"); rahmen(leiste)
    leiste:SetFrameStrata("HIGH"); leiste:SetFrameLevel(3000); leiste:SetPoint("BOTTOM", halt, "BOTTOM", 0, 34); leiste:SetHeight(36); leiste:EnableMouse(true)
    leiste.knoepfe = {}
    leiste.linie = CreateFrame("Frame", nil, WorldMapFrame:GetCanvas()); leiste.linie:SetAllPoints(); leiste.linie:SetFrameStrata("HIGH"); leiste.linie:SetFrameLevel(2400); eigen[leiste.linie] = true
    local klasse = select(2, UnitClass("player"))
    for _, k in ipairs(KAT) do
        if (not k.klasse or k.klasse == klasse) and (not k.wenn or k.wenn()) then
            local b = CreateFrame("Button", nil, leiste); b.kat = k
            b:SetSize(24, 24); b:SetPoint("LEFT", leiste, "LEFT", 8 + (k.vorn or #leiste.knoepfe + 2) * 31, 0)
            b.bild = b:CreateTexture(nil, "ARTWORK"); b.bild:SetAllPoints(); bild(b.bild, k)
            b.licht = b:CreateTexture(nil, "OVERLAY"); b.licht:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight"); b.licht:SetPoint("CENTER"); b.licht:SetSize(40, 40); b.licht:SetBlendMode("ADD"); b.licht:Hide()
            b:SetScript("OnEnter", function() GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:AddLine(k[2], 1, 0.82, 0)
                GameTooltip:AddLine("|cffffd166Klick:|r Liste öffnen", 1, 1, 1); GameTooltip:AddLine(fest(k) and "Rechtsklick: nicht mehr auf der Karte zeigen" or "Rechtsklick: immer auf der Karte zeigen", 0.25, 1, 0.25); GameTooltip:Show() end)
            b:SetScript("OnLeave", function() GameTooltip:Hide() end)
            b.fest = b:CreateTexture(nil, "OVERLAY"); b.fest:SetTexture("Interface\\COMMON\\Indicator-Green"); b.fest:SetSize(14, 14); b.fest:SetPoint("BOTTOMRIGHT", 5, -5); b.fest:Hide()   -- immer auf der Karte
            b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            b:SetScript("OnClick", function(_, taste)
                leiste.wahl:Hide()
                if taste == "RightButton" then festUm(k); if GameTooltip:IsOwned(b) == true then b:GetScript("OnEnter")() end return end
                local vor = aktiv
                if vor and vor[1] == "haendler" then suche = "" end
                if aktiv == k and feld.zu == true then feld.zu = false elseif aktiv == k then aktiv = nil else feld.zu = false; aktiv = k; feld.ab = 0
                    bRunde = 0; suche = ""; if k[1] == "haendler" then feld.suche:SetText("") end
                    fuelle(k)
                end
                if vor and vor ~= aktiv and fest(vor) then pcall(fuelle, vor) end   -- ohne den Suchtext von eben
                zeichne()
            end)
            leiste.knoepfe[#leiste.knoepfe + 1] = b
        end
    end
    local w = CreateFrame("Button", "QuestFensterKartenwahl", leiste)   -- ganz rechts, abgesetzt: was soll die Karte zeigen
    w:SetSize(24, 24); w:SetPoint("RIGHT", leiste, "RIGHT", -8, 0)
    w.bild = w:CreateTexture(nil, "ARTWORK"); w.bild:SetAllPoints(); bild(w.bild, { "", "", I .. "INV_Misc_Spyglass_03", I .. "INV_Misc_Spyglass_02" })
    w.strich = leiste:CreateTexture(nil, "ARTWORK"); w.strich:SetTexture("Interface\\Buttons\\WHITE8X8"); w.strich:SetVertexColor(0.55, 0.45, 0.3, 0.8); w.strich:SetSize(1, 22); w.strich:SetPoint("RIGHT", w, "LEFT", -7, 0)
    w:SetScript("OnEnter", function() GameTooltip:SetOwner(w, "ANCHOR_TOP"); GameTooltip:AddLine("Was zeigt die Karte?", 1, 0.82, 0); GameTooltip:Show() end)
    w:SetScript("OnLeave", function() GameTooltip:Hide() end)
    local wahl = CreateFrame("Frame", "QuestFensterKartenwahlFeld", leiste, "BackdropTemplate"); rahmen(wahl)
    wahl:SetPoint("BOTTOMRIGHT", leiste, "TOPRIGHT", 0, 4); wahl:SetWidth(390); wahl:EnableMouse(true); wahl:Hide(); wahl.zeilen = {}
    wahl.kopf = wahl:CreateFontString(nil, "OVERLAY"); wahl.kopf:SetFont(STANDARD_TEXT_FONT, 13, ""); wahl.kopf:SetPoint("TOPLEFT", 12, -10); wahl.kopf:SetText("|cffffd100Was zeigt die Karte?|r")
    local geladen = MichikusaKern.geladen
    for _, g in ipairs(GRUPPEN) do
        local da = {}
        for i = 3, #g do if ruf(geladen, g[i]) then da[#da + 1] = g[i] == "OneForAll" and "Michikusa" or g[i] end end
        if not g[3] or #da > 0 then   -- nur zeigen, was es bei diesem Spieler gibt
            local b = CreateFrame("Button", nil, wahl); b.schl = g[1]
            b:SetSize(370, 22); b:SetPoint("TOPLEFT", 10, -30 - #wahl.zeilen * 22)
            b.kasten = b:CreateTexture(nil, "ARTWORK"); b.kasten:SetTexture("Interface\\Buttons\\UI-CheckBox-Up"); b.kasten:SetSize(22, 22); b.kasten:SetPoint("LEFT", 0, 0)
            b.haken = b:CreateTexture(nil, "OVERLAY"); b.haken:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); b.haken:SetSize(22, 22); b.haken:SetPoint("LEFT", 0, 0); b.haken:SetShown(an(g[1]))
            b.text = b:CreateFontString(nil, "OVERLAY"); b.text:SetFont(STANDARD_TEXT_FONT, 12, ""); b.text:SetPoint("LEFT", 26, 0)
            b.text:SetText("|cffffffff" .. g[2] .. "|r" .. (#da > 0 and " |cff9d9d9d" .. table.concat(da, ", ") .. "|r" or ""))
            b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
            b:SetScript("OnClick", function()
                QuestFensterDB = QuestFensterDB or {}; QuestFensterDB.karte = QuestFensterDB.karte or {}
                QuestFensterDB.karte[g[1]] = not an(g[1]); b.haken:SetShown(an(g[1])); if QF.SpurPruefen then QF.SpurPruefen() end; zeichne()
            end)
            wahl.zeilen[#wahl.zeilen + 1] = b
        end
    end
    wahl:SetHeight(38 + #wahl.zeilen * 22)
    w:SetScript("OnClick", function() if wahl:IsShown() then wahl:Hide() else feld.zu = true; zeichne(); wahl:Show() end end)
    leiste.wahl = wahl
    leiste.breit = 16 + #leiste.knoepfe * 31 + 14 + 24; leiste:SetWidth(leiste.breit)
    feld = CreateFrame("Frame", "QuestFensterZielListe", leiste, "BackdropTemplate"); rahmen(feld)
    feld:SetPoint("BOTTOMLEFT", leiste, "TOPLEFT", 0, 4); feld:SetWidth(330); feld:EnableMouse(true); feld:EnableMouseWheel(true)
    feld:SetScript("OnMouseWheel", function(_, d) feld.ab = (feld.ab or 0) - d * 3; zeichne() end)
    feld.kopf = feld:CreateFontString(nil, "OVERLAY"); feld.kopf:SetFont(STANDARD_TEXT_FONT, 13, ""); feld.kopf:SetPoint("TOPLEFT", 12, -10)
    feld.kopf:SetWidth(206); feld.kopf:SetJustifyH("LEFT"); feld.kopf:SetWordWrap(false)
    local h = CreateFrame("Button", "QuestFensterImmer", feld); feld.fest = h; h:SetSize(100, 20); h:SetPoint("TOPRIGHT", -8, -7)
    h.kasten = h:CreateTexture(nil, "ARTWORK"); h.kasten:SetTexture("Interface\\Buttons\\UI-CheckBox-Up"); h.kasten:SetSize(20, 20); h.kasten:SetPoint("RIGHT")
    h.haken = h:CreateTexture(nil, "OVERLAY"); h.haken:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); h.haken:SetSize(20, 20); h.haken:SetPoint("RIGHT")
    h.text = h:CreateFontString(nil, "OVERLAY"); h.text:SetFont(STANDARD_TEXT_FONT, 11, ""); h.text:SetPoint("RIGHT", h.kasten, "LEFT", -1, 0); h.text:SetText("|cffd8d2c4immer zeigen|r")
    h:SetScript("OnClick", function() if aktiv then festUm(aktiv) end end)
    h:SetScript("OnEnter", function() GameTooltip:SetOwner(h, "ANCHOR_TOP"); GameTooltip:AddLine("Immer auf der Karte zeigen", 1, 0.82, 0); GameTooltip:AddLine("Bleibt an, bis du den Haken wegnimmst. Es gilt der Filter, der hier gewählt ist.", 1, 1, 1, true); GameTooltip:Show() end)
    h:SetScript("OnLeave", function() GameTooltip:Hide() end)
    feld.leer = feld:CreateFontString(nil, "OVERLAY"); feld.leer:SetFont(STANDARD_TEXT_FONT, 12, ""); feld.leer:SetPoint("TOPLEFT", 12, -32); feld.leer:SetWidth(306); feld.leer:SetJustifyH("LEFT"); feld.leer:SetText("Hier ist nichts bekannt.")
    feld.zeilen, feld.filter, feld.rang = {}, {}, {}
    -- Suchfeld der Haendler. Es hat die Tastatur nur, solange man hineingeklickt hat: Enter, Esc, Kampf und das Schliessen geben sie frei.
    local f = CreateFrame("EditBox", "QuestFensterSuche", feld, "BackdropTemplate"); feld.suche = f; rahmen(f)
    f:SetSize(306, 24); f:SetPoint("TOPLEFT", 12, -29); f:SetAutoFocus(false); f:SetFont(STANDARD_TEXT_FONT, 13, ""); f:SetTextInsets(8, 24, 0, 0); f:SetMaxLetters(40); f:Hide()
    f.leer = f:CreateFontString(nil, "ARTWORK"); f.leer:SetFont(STANDARD_TEXT_FONT, 12, ""); f.leer:SetPoint("LEFT", 9, 0); f.leer:SetText("|cff9d9d9dSuchen: Ware oder Händler|r")
    f.weg = CreateFrame("Button", nil, f); f.weg:SetSize(16, 16); f.weg:SetPoint("RIGHT", -5, 0); f.weg:Hide()
    f.weg.bild = f.weg:CreateTexture(nil, "ARTWORK"); f.weg.bild:SetAllPoints(); f.weg.bild:SetTexture("Interface\\FriendsFrame\\ClearBroadcastIcon")
    f.weg:SetScript("OnClick", function() f:SetText(""); f:ClearFocus() end)
    local function frei() f:ClearFocus() end
    f:SetScript("OnEscapePressed", frei); f:SetScript("OnEnterPressed", frei); f:SetScript("OnHide", frei)
    f:SetScript("OnEditFocusGained", function() if InCombatLockdown() then f:ClearFocus() end end)
    f:RegisterEvent("PLAYER_REGEN_DISABLED"); f:SetScript("OnEvent", frei)
    local lauf = 0
    f:SetScript("OnTextChanged", function()
        local t = f:GetText() or ""
        f.leer:SetShown(t == ""); f.weg:SetShown(t ~= "")
        if t == suche then return end
        suche = t; lauf = lauf + 1
        local ich_ = lauf
        C_Timer.After(0.15, function()   -- erst suchen, wenn man kurz nicht tippt
            if ich_ ~= lauf or not (aktiv and aktiv[1] == "haendler") then return end
            bRunde = 0; feld.ab = 0; filtere(aktiv); zeichne()
        end)
    end)
    for i, name in ipairs(RANGFILTER) do
        local b = CreateFrame("Button", nil, feld); b.name = name
        b.text = b:CreateFontString(nil, "OVERLAY"); b.text:SetFont(STANDARD_TEXT_FONT, 12, ""); b.text:SetPoint("LEFT"); b.text:SetText(name)
        b:SetScript("OnEnter", function()
            GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:AddLine(b.name, 1, 0.82, 0)
            local w = WORTE[aktiv[1]]
            if w then GameTooltip:AddLine("Klick: " .. (gewaehlt(aktiv[1])[b.name] and "wieder alle zeigen" or w[i][4]), 1, 1, 1); GameTooltip:Show() return end
            GameTooltip:AddLine(i == 1 and "Nur Lehrer deiner Berufe, die dir noch etwas beibringen" or "Nur Lehrer mit diesem Rang", 1, 1, 1); GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b:SetScript("OnClick", function() local eins = WORTE[aktiv[1]]; local w = gewaehlt(eins and aktiv[1] or "rang"); local war = w[b.name]; if eins then w[eins[1][1]], w[eins[2][1]] = nil, nil end; w[b.name] = not war or nil; feld.ab = 0; filtere(aktiv); zeichne() end)
        feld.rang[i] = b
    end
    for i = 1, 14 do
        local b = CreateFrame("Button", nil, feld); b:SetSize(20, 20); b:SetPoint("TOPLEFT", 11 + (i - 1) * 22, -30)
        b.bild = b:CreateTexture(nil, "ARTWORK"); b.bild:SetAllPoints()
        b.licht = b:CreateTexture(nil, "OVERLAY"); b.licht:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight"); b.licht:SetPoint("CENTER"); b.licht:SetSize(34, 34); b.licht:SetBlendMode("ADD")
        b:SetScript("OnEnter", function()
            GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:AddLine(b.name, 1, 0.82, 0)
            GameTooltip:AddLine(gewaehlt(aktiv[1])[b.name] and "Klick: nicht mehr filtern" or "Klick: nur diese zeigen, mehrere gehen auch", 1, 1, 1); GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b:SetScript("OnClick", function()
            local w = gewaehlt(aktiv[1]); w[b.name] = not w[b.name] or nil
            feld.ab = 0; filtere(aktiv); zeichne()
        end)
        feld.filter[i] = b
    end
    for i = 1, ZEILEN do
        local b = CreateFrame("Button", nil, feld); b:SetSize(310, 19); b:SetPoint("TOPLEFT", 10, -30 - (i - 1) * 19)
        b.rechts = b:CreateFontString(nil, "OVERLAY"); b.rechts:SetFont(STANDARD_TEXT_FONT, 12, ""); b.rechts:SetPoint("RIGHT", -2, 0); b.rechts:SetJustifyH("RIGHT")
        b.links = b:CreateFontString(nil, "OVERLAY"); b.links:SetFont(STANDARD_TEXT_FONT, 12, ""); b.links:SetPoint("LEFT", 2, 0); b.links:SetPoint("RIGHT", b.rechts, "LEFT", -6, 0); b.links:SetJustifyH("LEFT"); b.links:SetWordWrap(false)
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        b:SetScript("OnEnter", function() b.drauf = true; tipp(b, b.o) end); b:SetScript("OnLeave", function() b.drauf = nil; GameTooltip:Hide() end)
        b:SetScript("OnClick", function() b.drauf = nil; waehle(b.o) end)
        b.info = CreateFrame("Button", nil, b); b.info:SetSize(17, 17); b.info:SetPoint("RIGHT", 0, 0); b.info:Hide()   -- kleines i: Infos zum Dungeon
        b.info.bild = b.info:CreateTexture(nil, "ARTWORK"); b.info.bild:SetAllPoints(); b.info.bild:SetTexture("Interface\\FriendsFrame\\InformationIcon")
        b.info:SetScript("OnEnter", function() GameTooltip:SetOwner(b.info, "ANCHOR_RIGHT"); GameTooltip:AddLine("Infos zu " .. b.o.name, 1, 0.82, 0); GameTooltip:AddLine(b.o.questNr and "Im Handbuch nachlesen" or "Bosse, Quests, Beute und Karte", 1, 1, 1); GameTooltip:Show() end)
        b.info:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b.info:SetScript("OnClick", function() GameTooltip:Hide(); if b.o.questNr and QF.QuestNachlesen then QF.QuestNachlesen(b.o.questNr) else QF.ZeigeDungeon(QF.Dungeon(b.o.name), b.o) end end)
        feld.zeilen[i] = b
    end
    feld:Hide()
end
-- Mausrad: vor = ins Gebiet unter dem Mauszeiger, zurueck = eine Ebene hoeher (Gebiet, Kontinent, Welt).
-- Innerhalb eines Gebiets zoomt das Rad zuerst die Karte selbst, falls sie das kann. Nicht im Kampf (Karte ist dann empfindlich).
local radZeit = 0
local function rad(c, d)
    local w = WorldMapFrame
    if InCombatLockdown() or GetTime() - radZeit < 0.18 then return end
    radZeit = GetTime(); QF.FolgeAus()
    local jetzt = w:GetMapID()
    if d > 0 then
        local x, y = ruf(w.GetNormalizedCursorPosition, w)
        local i = x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 and ruf(C_Map.GetMapInfoAtPosition, jetzt, x, y)
        if i and i.mapID and i.mapID ~= jetzt then pcall(w.SetMapID, w, i.mapID)
        elseif c.ZoomIn and ruf(c.IsAtMaxZoom, c) == false then
            if x and y and c.SetPanTarget then pcall(c.SetPanTarget, c, x, y) end
            pcall(c.ZoomIn, c)
        end
    elseif c.ZoomOut and ruf(c.IsAtMinZoom, c) == false then pcall(c.ZoomOut, c)
    else
        local i = ruf(C_Map.GetMapInfo, jetzt)
        if i and i.parentMapID and i.parentMapID > 0 then pcall(w.SetMapID, w, i.parentMapID) end
    end
end
local radAn = false
-- "Wo bin ich?" wie beim Navi: Knopf mit dem eigenen Gesicht links oben. Klick zeigt das Gebiet, in dem man steht, rueckt den eigenen Punkt
-- in die Mitte und bleibt dran, bis man selbst eine andere Karte waehlt oder noch einmal klickt.
local ich, folge, folgeKarte, naechsterRuck
local function meinOrt()
    local k = ruf(C_Map.GetBestMapForUnit, "player")
    local p = k and ruf(C_Map.GetPlayerMapPosition, k, "player")
    return k, p and p.x, p and p.y
end
local function rueckMitte(naeher)
    local w, c, k, x, y = WorldMapFrame, WorldMapFrame.ScrollContainer, meinOrt()
    if not (k and x and y and c) or w:GetMapID() ~= k or InCombatLockdown() then return end
    if naeher and c.SetZoomTarget and c.GetScaleForMaxZoom then pcall(c.SetZoomTarget, c, c:GetScaleForMaxZoom()) end
    if c.SetPanTarget then pcall(c.SetPanTarget, c, x, y) end
end
local function folgeAus() folge = false; if ich then ich.licht:Hide() end end
QF.FolgeAus = folgeAus
function QF.Folgt() return folge == true end
local function woBinIch()
    if folge then folgeAus() return end
    local k = meinOrt()
    if not k or InCombatLockdown() then return end
    if WorldMapFrame:GetMapID() ~= k then pcall(WorldMapFrame.SetMapID, WorldMapFrame, k) end
    folge, folgeKarte, naechsterRuck = true, k, GetTime() + 1.5
    ich.licht:Show()
    C_Timer.After(0.15, function() if folge then rueckMitte(true) end end)
end
local function ichPlatz()   -- unter die Knoepfe, die andere Addons links oben in die Karte setzen
    local halt = WorldMapFrame.ScrollContainer or WorldMapFrame
    local l, o, s0 = ruf(halt.GetLeft, halt), ruf(halt.GetTop, halt), ruf(halt.GetEffectiveScale, halt)
    local tief, mitte = nil, nil
    if type(l) == "number" and type(o) == "number" and type(s0) == "number" and s0 > 0 then
        for _, eltern in ipairs({ WorldMapFrame, halt }) do
            for _, f in ipairs({ ruf2(eltern.GetChildren, eltern) }) do
                if f ~= ich and not eigen[f] and f.IsVisible and ruf(f.IsVisible, f) == true then
                    local fl, fo, fu, fr, s = ruf(f.GetLeft, f), ruf(f.GetTop, f), ruf(f.GetBottom, f), ruf(f.GetRight, f), ruf(f.GetEffectiveScale, f)
                    if fl and fo and fu and fr and s then
                        s = s / s0; fl, fo, fu, fr = fl * s - l, o - fo * s, o - fu * s, fr * s - l
                        if fl > -8 and fr < 60 and fr - fl > 14 and fr - fl < 50 and fo > -8 and fu < 260 and fu > (tief or 0) then tief, mitte = fu, (fl + fr) / 2 end
                    end
                end
            end
        end
    end
    ich:ClearAllPoints(); ich:SetPoint("TOP", halt, "TOPLEFT", mitte or 22, -(tief or 108) - 5)
end
local function baueIch()
    ich = CreateFrame("Button", "QuestFensterWoBinIch", WorldMapFrame)
    ich:SetSize(28, 28); ich:SetFrameStrata("HIGH"); ich:SetFrameLevel(3000)
    ich.grund = ich:CreateTexture(nil, "BACKGROUND"); ich.grund:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); ich.grund:SetVertexColor(0.95, 0.72, 0.25); ich.grund:SetPoint("CENTER"); ich.grund:SetSize(31, 31)
    ich.bild = ich:CreateTexture(nil, "ARTWORK"); ich.bild:SetAllPoints()
    ich.licht = ich:CreateTexture(nil, "OVERLAY"); ich.licht:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight"); ich.licht:SetPoint("CENTER"); ich.licht:SetSize(50, 50); ich.licht:SetBlendMode("ADD"); ich.licht:Hide()
    ich:SetScript("OnClick", woBinIch)
    ich:SetScript("OnEnter", function()
        GameTooltip:SetOwner(ich, "ANCHOR_RIGHT"); GameTooltip:AddLine("Wo bin ich?", 1, 0.82, 0)
        GameTooltip:AddLine(folge and "Die Karte folgt dir. Klick: nicht mehr folgen" or "Klick: Karte zeigt deinen Standort und folgt dir", 1, 1, 1); GameTooltip:Show()
    end)
    ich:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
local function ichTakt()
    if not ich then baueIch() end
    if folge then
        local k, w = meinOrt(), WorldMapFrame
        if w:GetMapID() ~= folgeKarte then folgeAus()   -- selbst weitergeblaettert
        elseif k and not InCombatLockdown() and GetTime() >= naechsterRuck then
            naechsterRuck = GetTime() + 1
            if k ~= folgeKarte then folgeKarte = k; pcall(w.SetMapID, w, k); C_Timer.After(0.15, function() if folge then rueckMitte(true) end end)
            else rueckMitte(false) end
        end
    end
end
local letzte, gZeit, qZeit
-- Die Leiste haengt unter dem Kartenfenster, damit sie nichts verdeckt (Wunsch vom 28.12.2026: ein Flugpunkt lag darunter). Nur wenn dort kein
-- Platz ist (grosse Karte), bleibt sie unten in der Karte, ueber den Koordinaten des Spiels (30 hoch). Ist die Karte zu schmal, wird sie kleiner.
local breitAlt, untenAlt
local function passe()
    local halt = WorldMapFrame.ScrollContainer or WorldMapFrame
    local b = tonumber(ruf(halt.GetWidth, halt))
    local platz = tonumber(ruf(halt.GetBottom, halt)) or 0
    if not b or b <= 0 or b == breitAlt and platz == untenAlt then return end
    breitAlt, untenAlt = b, platz
    local g = math.max(0.5, math.min(1, (b - 12) / leiste.breit))
    leiste:SetScale(g); leiste:ClearAllPoints()
    if platz >= 36 * g + 10 then leiste:SetPoint("TOP", halt, "BOTTOM", 0, -8 / g) else leiste:SetPoint("BOTTOM", halt, "BOTTOM", 0, 34 / g) end
end
C_Timer.NewTicker(0.2, function()   -- folgt Kartenwechsel und Zoom, kostet nichts, solange die Karte zu ist
    local w = WorldMapFrame
    if not (w and w:IsShown() and w.GetCanvas and w.GetMapID) then
        if feld and feld.suche then feld.suche:ClearFocus() end
        if aktiv then aktiv = nil; suche = ""; zeichne() end   -- beim naechsten Oeffnen wieder die gewohnte Karte
        letzte = nil; folge = false
        return
    end
    if letzte == nil then   -- Karte gerade geoeffnet
        if not ich then baueIch() end
        ich.licht:Hide(); pcall(SetPortraitTexture, ich.bild, "player"); C_Timer.After(0.3, ichPlatz); ichPlatz()
    end
    ichTakt()
    if not leiste then baueLeiste(); zeichne() end
    if letzte == nil then fuelleFeste() end   -- Karte gerade geoeffnet: Entfernungen und Staende frisch
    passe()
    if aktiv and aktiv[1] == "beute" and (bOffen or 0) > 0 and bRunde < 20 and GetTime() - bZeit > 1 then   -- das Spiel laedt Gegenstaende nach
        bRunde = bRunde + 1; aktiv.liste = einmal(nachEntfernung(beute())); zeichne()
    end
    if aktiv and aktiv[1] == "haendler" and (QF.HaendlerOffen or 0) > 0 and bRunde < 20 and GetTime() - (hZeit or 0) > 1 then   -- Werte der Kleidung kommen nach
        hZeit = GetTime(); bRunde = bRunde + 1; filtere(aktiv); zeichne()
    end
    if aktiv and aktiv[1] == "gruppe" and GetTime() - (gZeit or 0) >= 1 then   -- die Gruppe bewegt sich
        gZeit = GetTime(); aktiv.voll = nachEntfernung(QF.Gruppe()); filtere(aktiv); zeichne()
    end
    if GetTime() - (qZeit or 0) >= 2 then   -- Quests: erledigt, angenommen, gelaufen
        for _, k in ipairs(KAT) do if k.quest and (k == aktiv or fest(k)) then qZeit = GetTime(); fuelle(k); if k == aktiv then zeichne() else zeichneNadeln() end end end
    end
    for _, k in ipairs(KAT) do
        if k[1] == "gruppe" and k ~= aktiv and fest(k) and GetTime() - (gZeit or 0) >= 1 then gZeit = GetTime(); fuelle(k); zeichneNadeln() end
    end
    if not radAn and w.ScrollContainer and w.ScrollContainer.HookScript then
        radAn = true
        if w.ScrollContainer.EnableMouseWheel then w.ScrollContainer:EnableMouseWheel(true) end
        w.ScrollContainer:HookScript("OnMouseWheel", function(c, d) rad(c, d) end)
    end
    local merk = tostring(w:GetMapID()) .. "/" .. tostring(w:GetCanvas():GetScale()) .. "/" .. tostring(QF.WegPunkte())
    if merk ~= letzte then letzte = merk; zeichneNadeln() end
    ruhe()
end)
