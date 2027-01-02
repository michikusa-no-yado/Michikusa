-- Was im Menue steht. Die Zeilen benutzen dieselben Wege wie die alten Befehle und Knoepfe, darum wirken sie genau gleich.
local K = MichikusaKern
local zeile = K.zeile
local function teilText(n)
    local t = K.teil(n); if not t.ruht then return end
    if t.ruht == "alt" then return n .. " läuft noch einzeln. Stell es dort ein oder wechsle unter Profile." end
    return "Dafür fehlt das Addon " .. (t.braucht or "?") .. "."
end
local function grund(n) return function() return teilText(n) end end
local function kampf(n) return function() return teilText(n) or (InCombatLockdown() and "Das geht erst nach dem Kampf.") or nil end end
local function befehl(n, t) return function() local f = SlashCmdList[n]; if f then f(t) end end end
-- Schalter, die sonst ein Befehl umlegt: nur ausloesen, wenn sich wirklich etwas aendert
local function um(n, t, get) return function(v) if (get() and true or false) ~= (v and true or false) then befehl(n, t)() end end end
local function schalter(b, g, teil, t, s, get, set, werk, mehr)
    return zeile(b, { art = "schalter", teil = teil, g = g, t = t, s = s, get = get, set = set, grund = grund(teil), mehr = mehr, werk = werk ~= nil and function() if (get() and true or false) ~= werk then set(werk) end end or nil })
end
local function druck(b, g, teil, t, s, wort, klick, mehr) zeile(b, { art = "knopf", g = g, t = t, s = s, knopf = wort, klick = klick, grund = teil and kampf(teil) or nil, mehr = mehr }) end

-- Quest-Fenster -----------------------------------------------------------------------------------------------------------
local Q = "QuestFenster"
local function qdb() QuestFensterDB = QuestFensterDB or {}; return QuestFensterDB end
local function karteAn(k) return function() local q = QuestFenster; return q and q.KarteAn and q.KarteAn(k) end end
local function karteSetzen(k) return function(v)
    local d = qdb(); d.karte = d.karte or {}; d.karte[k] = v and true or false
    local feld = QuestFensterKartenwahlFeld
    if feld and feld.zeilen then for _, b in ipairs(feld.zeilen) do if b.schl == k and b.haken then b.haken:SetShown(v and true or false) end end end
    if QuestFenster.SpurPruefen then QuestFenster.SpurPruefen() end
    if WorldMapFrame and WorldMapFrame:IsShown() and QuestFenster.KarteNeu then QuestFenster.KarteNeu() end
end end
local KARTE = {   -- Schluessel, Gruppe, Name, Satz, Werkszustand
    { "weg", "Weg und Ziel", "Gelbe Linie zum Ziel", "Zeichnet den Weg auf die Karte und die Minikarte.", true },
    { "mini", "Weg und Ziel", "Ziel auf der Minikarte", "Dein Ziel erscheint auch auf der Minikarte.", true },
    { "spur", "Weg und Ziel", "Zeichen beim Führen", "Zeigt Punkte auf der Minikarte, solange du geführt wirst.", true },
    { "nahe", "Orte", "Orte in deiner Nähe", "Zeigt Händler, Lehrer und Ähnliches von selbst auf der Minikarte.", true },
    { "fahrplan", "Orte", "Fahrplan am Hafen", "Zeigt an Schiff, Zeppelin und Tiefenbahn, wann es losgeht.", true },
    { "ruhig", "Ruhige Karte", "Nur das Gewählte zeigen", "Blendet alles andere aus, solange du ein Symbol gewählt hast.", true },
    { "quest", "Ruhige Karte", "Quests von Questie und Guidelime", "Zeigt die Quest-Zeichen dieser Addons.", true },
    { "sammeln", "Ruhige Karte", "Sammelpunkte von GatherMate2", "Zeigt Kräuter, Erz und Fischschwärme.", true },
    { "andere", "Ruhige Karte", "Orte aus Handbuch und Dungeon Journal", "Zeigt die Orte dieser beiden.", true },
    { "ofaflug", "Ruhige Karte", "Flugmeister aus dem Handbuch", "Zusätzlich zu unseren eigenen Flugpunkten.", false },
    { "ofaquest", "Ruhige Karte", "Quests aus dem Handbuch", "Zusätzlich zu den Quests von Questie.", nil },
    { "questieorte", "Ruhige Karte", "Gasthäuser und Flugmeister von Questie", "Zusätzlich zu unseren eigenen Zeichen.", false },
}
for _, k in ipairs(KARTE) do local z = schalter("karte", k[2], Q, k[3], k[4], karteAn(k[1]), karteSetzen(k[1]), k[5]); if k[1] == "ofaquest" then z.grund = function() return teilText(Q) or (QuestieLoader == nil and "Ohne Questie zeigt immer das Handbuch die Quests.") or nil end end end
local wege = function() return QuestFensterWege and QuestFensterWege.an end
schalter("karte", "Weg und Ziel", Q, "Gelaufene Wege merken", "Der Pfeil folgt später den Wegen, die du schon kennst.", wege, um("QUESTFENSTER", "wege", wege), true)
zeile("karte", { art = "knopf", g = "Weg und Ziel", t = "Steckbrief", s = "Klick eine Figur im Spiel an, dann hier. Auch mit /michi wer.", knopf = "Zeigen", klick = function() K.steckbrief.ziel() end })
zeile("komfort", { art = "schalter", g = "Schatzkammer", t = "Hinweis im Vorbeigehen", s = "Eine Zeile im Chat, wenn in der Nähe etwas aus der Schatzkammer auf dich wartet.", get = function() return MichikusaDB.schatzHinweis == true end, set = function(v) MichikusaDB.schatzHinweis = v or nil end, werk = function() MichikusaDB.schatzHinweis = nil end })
zeile("karte", { art = "schalter", g = "Weg und Ziel", t = "Höhenpfeil", s = "Sagt draußen, ob dein Ziel deutlich höher oder tiefer liegt. Ist es unsicher, sagt er nichts.", get = function() return K.hoehe.an() end, set = function(v) MichikusaDB.ohneHoehe = not v or nil end, werk = function() MichikusaDB.ohneHoehe = nil end })
zeile("karte", { art = "knopf", g = "Weg und Ziel", t = "Gemerkte Wege vergessen", s = "Löscht alle gelaufenen Wege.", knopf = "Vergessen", grund = grund(Q), klick = function() K.frage("Alle gelaufenen Wege vergessen? Das lässt sich nicht zurückholen.", befehl("QUESTFENSTER", "wege weg"), "Vergessen") end })
zeile("karte", { art = "schalter", g = "Orte", t = "Feld „Koordinaten“ an der Karte", s = "Zahlen eintippen, zum Beispiel 58,2 75,4, und der Pfeil zeigt dorthin.", mehr = "ziel navigation eingeben way", get = function() return K.koordinaten.an() end, set = function(v) K.koordinaten.setze(v) end, werk = function() K.koordinaten.setze(true) end })
druck("karte", "Orte", Q, "Karte öffnen", "Die Symbole für Gasthaus, Flug, Lehrer und mehr hängen unter der Karte.", "Karte öffnen", function() ToggleWorldMap() end)

local fenster = function() return QuestFenster and QuestFenster:IsShown() end
schalter("quests", "Quest-Fenster", Q, "Quest-Fenster links", "Zeigt die gewählte Quest mit Zielen und Pfeil.", fenster, um("QUESTFENSTER", "", fenster), true)
zeile("quests", { art = "schalter", g = "Quest-Fenster", t = "Mehrere Quests zugleich", s = "Häkchen in der Questliste. Bis zu acht Quests stehen zusammen im Fenster, jede mit eigener Nummer, auch auf der Karte.", get = function() return K.mehr.an() end, set = function(v) K.mehr.setze(v) end, werk = function() K.mehr.setze(true) end })
zeile("quests", { art = "zahl", g = "Quest-Fenster", t = "Schriftgröße", s = "Wie groß der Text im Quest-Fenster ist.", min = 10, max = 24, schritt = 1, teil = Q, grund = grund(Q), get = function() return qdb().schrift or 13 end, set = function(v) local jetzt = qdb().schrift or 13; for _ = 1, math.abs(v - jetzt) do befehl("QUESTFENSTER", v > jetzt and "gross" or "klein")() end end })
druck("quests", "Quest-Fenster", Q, "Fenster an den alten Platz", "Setzt Platz und Schrift zurück.", "Zurücksetzen", function() K.frage("Quest-Fenster auf den Platz vom Anfang setzen? Schrift und Platz gehen dabei verloren.", befehl("QUESTFENSTER", "reset"), "Zurücksetzen") end)
local lang = function() return qdb().liste end
schalter("quests", "Quest-Fenster", Q, "Lange Questliste rechts", "Holt die Questliste des Spiels und von Questie zurück.", lang, um("QUESTFENSTER", "liste", lang), false)
local tausch = function() return not (QuestFensterCharDB and QuestFensterCharDB.ohneTausch) end
schalter("quests", "Volle Tasche", Q, "Helfer bei voller Tasche", "Schlägt etwas Billiges zum Wegwerfen vor. Gelöscht wird nur, wenn du klickst.", tausch, um("QFTAUSCH", "", tausch), true, "tausch")
druck("quests", "Volle Tasche", Q, "Behaltene Teile wieder anbieten", "Vergisst, was du dort mit Nein beantwortet hast.", "Vergessen", befehl("QFTAUSCH", "neu"))
local mark = function() return qdb().markieren ~= false end
schalter("gruppe", "Gegner markieren", Q, "Markieren mit der Maus", "Maus auf den Gegner, dann Alt und mittlere Maustaste.", mark, um("QFMARKIEREN", "", mark), true, "zeichen totenkopf")
druck("gruppe", "Gegner markieren", Q, "Wieder beim Totenkopf anfangen", "Das nächste Zeichen ist dann wieder der Totenkopf.", "Neu anfangen", befehl("QFMARKIEREN", "neu"))

-- Berater -------------------------------------------------------------------------------------------------------------------
local BN = "Berater"
local function bdb() BeraterDB = BeraterDB or {}; return BeraterDB end
local function kehr(k, wort)   -- in der Datei steht "ohne...": hier andersherum
    local get = function() return not bdb()[k] end
    return get, um("BERATER", wort, get)
end
local g, s
do local get = function() return not bdb().aus end
    schalter("talente", "Berater", BN, "Berater", "Zeigt dezent, was für deine Spielweise am besten passt.", get, function(v) if (v and true or false) ~= get() then befehl("BERATER", v and "an" or "aus")() end end, true) end
zeile("talente", { art = "wahl", g = "Berater", t = "Zeichen an Gegenständen", s = "So zeigt der Berater, dass etwas besser ist.", grund = grund(BN), teil = BN, opt = { { 1, "Kleiner Pfeil" }, { 2, "Kleiner Punkt" }, { 3, "Nur Text" } }, get = function() return bdb().zeichen or 1 end, set = function(v) befehl("BERATER", v == 1 and "pfeil" or v == 2 and "punkt" or "text")() end, werk = function() bdb().zeichen = nil; local B = K.teil(BN).ns; if B.neuZeichnen then B.neuZeichnen() end end })
g, s = kehr("ohneChat", "chat"); schalter("talente", "Berater", BN, "Meldung im Chat", "Sagt Bescheid, wenn du etwas Besseres gefunden hast.", g, s, true)
g = function() return bdb().stimme end; schalter("talente", "Berater", BN, "Ansage mit Stimme", "Liest die Meldung zusätzlich vor.", g, um("BERATER", "stimme", g), false)
g = function() return not bdb().zahlenAus end
do local get = g; schalter("talente", "Berater", BN, "Zielpunkte im Talentbaum", "Zeigt an jedem Talent, wie viele Punkte dein Plan vorsieht.", get, function(v) bdb().zahlenAus = not v or nil; local B = K.teil(BN).ns; if B.neuZeichnen then B.neuZeichnen() end end, true) end
druck("talente", "Berater", BN, "Spielweise neu wählen", "Vergisst deine Wahl. Du triffst sie im Charakterfenster neu.", "Neu wählen", function() K.frage("Deine gewählte Spielweise vergessen? Du wählst sie danach im Charakterfenster neu.", befehl("BERATER", "neu"), "Neu wählen") end)
druck("wuerfeln", "Würfel-Ampel", BN, "Ampel ansehen", "Grün heißt Bedarf, Gelb Gier, Rot Passen. Gewürfelt wird nie von selbst.", "Probe zeigen", befehl("BERATER", "ampel"), "loot beute bedarf gier")
zeile("wuerfeln", { art = "text", g = "Würfel-Ampel", t = "So hilft die Ampel", s = "Beim Würfeln leuchtet der passende Knopf und daneben steht ein großes Wort. Du klickst immer selbst. Die Ampel richtet sich nach deiner Spielweise und geht mit dem Schalter Berater unter Talente und Ausrüstung aus." })
g, s = kehr("ohneKnurren", "knurren"); schalter("tier", "Dein Tier", BN, "Ans Knurren erinnern", "Erinnert dich im Dungeon, Knurren aus- oder einzuschalten.", g, s, true)
g, s = kehr("ohneSchule", "schule"); schalter("tier", "Dein Tier", BN, "Hilfe beim Ausbilden", "Meldet sich, sobald dein Tier etwas Neues lernen kann.", g, s, true)

-- Leisten -------------------------------------------------------------------------------------------------------------------
local L = "LeistenStandard"
local function lk() LeistenStandardKonto = LeistenStandardKonto or {}; return LeistenStandardKonto end
g = function() return LeistenStandardAktiv and LeistenStandardAktiv() end
do local get = g; zeile("leisten", { art = "schalter", fragt = true, g = "Tasten und Leisten", t = "Gemeinsame Tasten für alle Charaktere", s = "Belegt freie Felder mit gut erreichbaren Tasten.", teil = L, grund = kampf(L), get = get, set = function(v)
    if v == (get() and true or false) then return end
    if v then befehl("LEISTENSTANDARD", "an")() else K.frage("Die gemeinsamen Tasten wirklich abschalten? Deine Tasten von früher kommen zurück, auf allen Charakteren.", befehl("LEISTENSTANDARD", "aus"), "Abschalten") end end }) end
g = function() return lk().schloss end; schalter("leisten", "Tasten und Leisten", L, "Leisten abschließen", "Verschieben geht dann nur mit gehaltener Umschalttaste.", g, um("LEISTENSTANDARD", "schloss", g), false)
druck("leisten", "Tasten und Leisten", L, "Freie Felder belegen", "Gibt leeren Feldern eine Taste. Was schon belegt ist, bleibt.", "Belegen", befehl("LEISTENSTANDARD", "neu"))
druck("leisten", "Tasten und Leisten", L, "Unsere Tasten wieder entfernen", "Stellt die Tasten von vorher zurück.", "Entfernen", function() K.frage("Die Tasten dieses Charakters auf den Stand von früher zurückstellen?", befehl("LEISTENSTANDARD", "zurueck"), "Entfernen") end)
druck("leisten", "Tasten und Leisten", L, "Rechte Leisten einpassen", "Setzt die zwei Leisten rechts genau unter die Minikarte.", "Einpassen", befehl("LEISTENSTANDARD", "rechts"))
druck("leisten", "Tasten und Leisten", L, "Höchste Zauberränge", "Legt überall den höchsten Rang auf die Leiste.", "Einsetzen", function() K.frage("Auf allen Leisten den höchsten Rang einsetzen? Absichtlich niedrige Ränge gehen dabei verloren.", befehl("LEISTENSTANDARD", "raenge"), "Einsetzen") end)
druck("leisten", "Tasten und Leisten", L, "Entfernung zum Ziel", "Setzt die Meterzahl wieder über die Leiste unten links.", "Dorthin setzen", befehl("LEISTENSTANDARD", "entfernung"))
g = function() return not lk().xpOben end; schalter("leisten", "Anzeigen", L, "Erfahrung unten als Text", "Stufe, Punkte und Zeit bis zum Aufstieg stehen auf dem unteren Balken.", g, um("LEISTENSTANDARD", "xp", g), true)
g = function() return not lk().figurAus end; schalter("leisten", "Anzeigen", L, "Rüstungsfigur", "Zeigt als Ampel, welche Teile bald kaputt sind.", g, um("LEISTENSTANDARD", "figur", g), true)
druck("leisten", "Anzeigen", L, "Rüstungsfigur an den alten Platz", "Holt die Figur an ihren ersten Platz zurück.", "Zurückholen", befehl("LEISTENSTANDARD", "figur neu"))
g = function() return not lk().heldenAus end; schalter("aussehen", "Figuren an der Leiste", L, "Dein Held und dein Tier", "Stehen links und rechts an der Leiste statt der Greifen.", g, um("LEISTENSTANDARD", "helden", g), true)
zeile("aussehen", { art = "wahl", g = "Figuren an der Leiste", t = "Aussehen der Figuren", s = "Farbig, in Brauntönen oder als rundes Bild.", teil = L, grund = grund(L), opt = { { "farbe", "Farbig" }, { "braun", "Brauntöne" }, { "rund", "Rundes Bild" } }, get = function() return lk().heldenArt or "farbe" end, set = function(v) befehl("LEISTENSTANDARD", "helden " .. v)() end })
zeile("aussehen", { art = "zahl", g = "Figuren an der Leiste", t = "Größe deines Tiers", s = "Bei 100 füllt es den freien Platz neben den Taschen.", mehr = "begleiter pet figur", min = 50, max = 100, schritt = 5, einheit = " %", teil = L, grund = grund(L), get = function() return LeistenStandardTierGroesse() end, set = function(v) LeistenStandardTierGroesse(v) end, werk = function() LeistenStandardTierGroesse(100) end })
g = function() return not lk().heldenStill end; schalter("aussehen", "Figuren an der Leiste", L, "Figuren bewegen sich", "Aus: Sie stehen still.", g, um("LEISTENSTANDARD", "helden still", g), true)
for _, x in ipairs({ { "Figuren größer", "gross", "Größer" }, { "Figuren kleiner", "klein", "Kleiner" } }) do druck("aussehen", "Figuren an der Leiste", L, x[1], "Ein Klick ist ein kleiner Schritt.", x[3], befehl("LEISTENSTANDARD", "helden " .. x[2])) end

-- Handbuch (Abspaltung von OneForAll) ----------------------------------------------------------------------------------------
local O = "OneForAll"
local function F() return K.teil(O).ns end
local function QL() return F().QoL end
local SONDER = {
    autoLoot = { function() return QL().GetCVarSwitch("autoLoot") end, function(v) QL().SetCVarSwitch("autoLoot", v) end },
    raidClassColor = { function() return QL().GetCVarSwitch("raidClassColor") end, function(v) QL().SetCVarSwitch("raidClassColor", v) end },
    raidPowerBars = { function() return QL().GetCVarSwitch("raidPowerBars") end, function(v) QL().SetCVarSwitch("raidPowerBars", v) end },
    compareShift = { function() return QL().GetCompareShift() end, function(v) QL().SetCompareShift(v) end },
    dungeonMapKey = { function() return OneForAllDB and OneForAllDB.dungeonMapKey ~= false end, function(v) OneForAllDB.dungeonMapKey = v and true or false; if F().ApplyDungeonMapKey then F().ApplyDungeonMapKey() end end, true },
    nearby = { function() return F():IsNearbyAlertsEnabled() end, function(v) F():SetNearbyAlertsEnabled(v) end },
    petAlert = { function() return F():IsPetTeachAlertsEnabled() end, function(v) F():SetPetTeachAlertsEnabled(v) end },
    questShare = { function() return not (OneForAllDB and type(OneForAllDB.questShare) == "table" and OneForAllDB.questShare.popup == false) end, function(v) OneForAllDB.questShare = OneForAllDB.questShare or {}; OneForAllDB.questShare.popup = v and true or false end, true },
}
local WARNUNG = {
    autoAccept = "Quests wirklich automatisch annehmen? Du liest sie dann nicht mehr vorher.",
    autoTurnIn = "Quests wirklich automatisch abgeben?",
    sellJunk = "Graue Gegenstände beim Händler wirklich ohne Nachfrage verkaufen?",
    restock = "Beim Händler wirklich ohne Nachfrage nachkaufen? Das kostet Gold.",
    autoRepair = "Beim Händler wirklich ohne Nachfrage reparieren? Das kostet Gold.",
}
function K.seiteOFA(reiter, engl)
    local f = F(); if not (f.OpenPanel) then return end
    if MichikusaMenue then MichikusaMenue:Hide() end
    f:OpenPanel(reiter); if engl and f.UI and f.UI.QoLShow then f.UI.QoLShow(engl) end
end
for _, e in ipairs(K.OFADATEN) do
    local z = { t = e.t, s = e.s, g = e.g, teil = O, grund = grund(O), mehr = e.e }
    if e.s1 and not e.nurwahl then
        local k, so = e.s1, SONDER[e.s1]
        local a = { art = "schalter", teil = O, t = e.t, s = e.s, g = e.g, grund = z.grund, mehr = e.e .. " " .. k, warnung = WARNUNG[k], schluessel = k }
        if e.sonder then a.get, a.set = so[1], so[2]; if so[3] ~= nil then a.werk = function() so[2](so[3]) end end
        else a.get = function() return QL().Get(k) and true or false end; a.set = function(v) QL().Set(k, v) end; a.werk = function() if (OneForAllDB.qol or {})[k] ~= nil then QL().Set(k, nil) end end end
        zeile(e.b, a)
    end
    if e.w then
        local k = e.w
        z.art, z.opt, z.schluessel = "wahl", e.o, k; if e.wt then z.t, z.s = e.wt, e.ws end
        z.get = function() local v = QL().Get(k); if v == nil then return e.o[1][1] end return v end; z.set = function(v) QL().Set(k, v) end
        z.werk = function() if (OneForAllDB.qol or {})[k] ~= nil then QL().Set(k, nil) end end
        zeile(e.b, z)
    end
    if not e.s1 and not e.w and e.e ~= "Move the minimap" then
        z.art, z.knopf, z.klick = "knopf", "Einstellen", function() K.seiteOFA("qol", e.e) end
        z.grund = kampf(O); zeile(e.b, z)
    end
end
local SEITEN = {   -- die Seiten des Handbuchs, erreichbar aus dem passenden Bereich
    { "talente", "Rüstkammer", "Ausrüstung planen, Sets und Rufbelohnungen.", "armory" }, { "talente", "Talentplaner", "Talentbäume ansehen und planen.", "talents" },
    { "dungeons", "Dungeons und Schlachtzüge", "Bosse, Beute, Quests und Karten.", "dungeons" }, { "berufe", "Berufe", "Rezepte, Lehrer und Wege zum Steigern.", "professions" },
    { "tier", "Jägertiere", "Alle Tiere, ihre Fähigkeiten und wo sie leben.", "pets" }, { "karte", "Bibliotheksbücher", "Welche Bücher dir fehlen und wo sie liegen.", "books" },
}
for _, x in ipairs(SEITEN) do druck(x[1], "Nachschlagen", O, x[2], x[3], "Öffnen", function() K.seiteOFA(x[4]) end) end
druck("start", "Nachschlagen", O, "Handbuch", "Dungeons, Rüstkammer, Berufe, Talente, Tiere und Bücher in einem Fenster.", "Öffnen", function() if MichikusaMenue then MichikusaMenue:Hide() end; F():ToggleUI() end)
druck("berufe", "Nachschlagen", O, "Einkaufs- und Bauliste", "Was du für deine geplanten Rezepte noch brauchst.", "Öffnen", function() F().CraftList.Toggle() end)

-- Uebersicht -------------------------------------------------------------------------------------------------------------------
druck("start", "Schnell zur Hand", Q, "Gegner markieren, Quest-Fenster und Karte", "Links findest du jeden Bereich. Oben kannst du nach einem Wort suchen.", "Karte öffnen", function() ToggleWorldMap() end)
zeile("start", { art = "text", g = "Gut zu wissen", t = "Alles ist wie vorher", s = "Dieses Addon fasst Quest-Fenster, Berater, Leisten und das Handbuch zusammen. Deine Einstellungen und Tasten sind geblieben. Neue Funktionen sind aus, bis du sie einschaltest." })
zeile("start", { art = "text", g = "Gut zu wissen", t = "Alte Befehle gehen weiter", s = "/qf, /berater, /leisten, /ofa, /tausch, /markieren und /satzung machen dasselbe wie bisher. Das Menü öffnest du mit /michi." })
zeile("start", { art = "schalter", g = "Fassung und Neuigkeiten", t = "Neue Fassungen melden", s = "Fragt Gilde und Gruppe, ob es eine neuere Fassung gibt.", get = function() return not K.fassung.db().aus end, set = function(v) K.fassung.db().aus = not v or nil; K.fassung.punkt() end, werk = function() K.fassung.db().aus = nil end, mehr = "update version" })
zeile("start", { art = "knopf", g = "Fassung und Neuigkeiten", t = "Neu in dieser Fassung", s = "Kurz erklärt, was dazugekommen ist.", knopf = "Zeigen", klick = function() K.fassung.zeigeNeues() end, mehr = "update version aenderungen" })
zeile("start", { art = "text", g = "Über dieses Addon", t = "Von wem es ist", s = "Gebaut von der Gilde Michikusa no Yado. Das Handbuch baut auf OneForAll von Smoergi auf, Daten kommen auch von CMaNGOS. Unser Code steht unter der freien Lizenz GPL 3. Die Texte dazu liegen im Ordner des Addons." })
zeile("start", { art = "text", g = "Über dieses Addon", t = "Daten vom Questie-Team", s = "Viele Quests und Orte stammen aus QuestieDB. Das Questie-Team erlaubt das Kopieren unter der GPL 3, kann es aber nicht für alle früheren Mitwirkenden zusagen. Wir gehören nicht zu Questie. Einwände bitte in unserem Discord, dann nehmen wir die Daten heraus." })

-- Profile -----------------------------------------------------------------------------------------------------------------------
zeile("profile", { art = "text", g = "Für wen es gilt", t = "Für alle Charaktere oder nur für einen", s = "Quest-Fenster, Karte, Leisten und Berater gelten für alle deine Charaktere. Deine Spielweise, dein Ziel und deine Filter merkt sich jeder Charakter selbst. Für das Handbuch kannst du eigene Profile je Charakter anlegen." })
druck("profile", "Handbuch", O, "Profil dieses Charakters", "Wählen, neu anlegen, kopieren oder verschicken.", "Öffnen", function() K.seiteOFA("settings") end)
zeile("profile", { art = "text", g = "Handbuch", t = "Benutztes Profil", s = "", nur = function() local P = K.an(O) and F().Profiles; if not (P and P.Active) then return false end local n = P.Active(); K.zeilenText.profil.s = "Dieser Charakter benutzt das Profil: " .. (n == "Default" and "Standard" or tostring(n)) .. "."; return true end })
K.zeilenText = { profil = K.zeilen[#K.zeilen] }
for _, t in ipairs(K.TEILE) do
    local n = t.name
    zeile("profile", { art = "knopf", g = "Altes Addon statt unserem Teil", t = t.titel .. " (" .. n .. ")", s = "Wechselt zwischen dem alten Addon und unserem Teil. Dein Stand kommt mit.", knopf = function() return t.ruht == "alt" and "Unseren nehmen" or "Altes nehmen" end,
        klick = function() local zumAlten = t.ruht ~= "alt"; K.frage((zumAlten and "Wieder das alte Addon " .. n .. " benutzen?" or "Unseren Teil statt " .. n .. " benutzen?") .. " Die Oberfläche lädt dabei neu.", function() K.wechsle(n, zumAlten) end, "Wechseln") end,
        grund = function() if t.ruht == "fehlt" then return "Dafür fehlt das Addon " .. t.braucht .. "." end return InCombatLockdown() and "Das geht erst nach dem Kampf." or nil end })
end

-- Fuchs und Planer ---------------------------------------------------------------------------------------------------------------------
local PL = K.planer
zeile("komfort", { art = "schalter", g = "Allgemein", t = "Flugkarte gleich öffnen", s = "Beim Flugmeister öffnet sich gleich die Flugkarte, ohne das Gespräch davor.", grund = function() return not QL() and "Dafür muss das Handbuch laufen." or nil end, get = function() return QL() ~= nil and QL().Get("flightMapNow") == true end, set = function(v) if QL() then QL().Set("flightMapNow", v == true) end end, werk = function() if QL() then QL().Set("flightMapNow", false) end end })
zeile("dungeons", { art = "wahl", g = "Bereit für den Dungeon?", t = "Seite „Vorbereiten“", s = "Einfach erklärt jeden Schritt ausführlich. Kompakt zeigt nur das Nötigste.", opt = { { "einfach", "Einfach" }, { "kompakt", "Kompakt" } }, get = function() return K.bereit.art() end, set = function(v) MichikusaDB.bereitArt = v == "kompakt" and v or nil; K.bereit.neu() end, werk = function() MichikusaDB.bereitArt = nil end })
zeile("dungeons", { art = "schalter", g = "Bereit für den Dungeon?", t = "Hinweis vor dem Eingang", s = "Sagt dir einmal am Tag je Dungeon, wenn dir draußen noch Aufgaben fehlen.", get = function() return not MichikusaDB.bereitStill end, set = function(v) MichikusaDB.bereitStill = not v or nil end, werk = function() MichikusaDB.bereitStill = nil end })
zeile("dungeons", { art = "wahl", g = "Dungeon-Tracker", t = "Welches Lauf-Fenster?", s = "Zwei Addons bieten eins an. Gezeigt wird nur das gewählte.", nur = function() return K.laufFremd() ~= nil end, opt = { { "wir", "Michikusa" }, { "fremd", "Dungeon Journal" } }, get = function() return K.laufWahl() or "fremd" end, set = function(v) K.laufWaehle(v) end })
zeile("dungeons", { art = "schalter", g = "Dungeon-Tracker", t = "Jetzt dran", s = "Unter dem Lauf-Fenster: nächster Boss, worauf du achtest und was für deine Quests offen ist.", mehr = "boss hilfe tipps anfaenger rolle", get = function() return K.jetzt.an() end, set = function(v) K.jetzt.setze(v) end, werk = function() K.jetzt.setze(true) end })
zeile("dungeons", { art = "wahl", g = "Dungeon-Tracker", t = "Lauf-Fenster zeigen", s = "Von selbst beim Betreten, oder erst mit /dj. Mit /dj geht es auch wieder zu.", opt = { { "auto", "Von selbst" }, { "befehl", "Nur mit /dj" } }, get = function() return K.laufArt() end, set = function(v) MichikusaDB.laufArt = v ~= "auto" and v or nil; K.laufStand() end, werk = function() MichikusaDB.laufArt = nil end })
zeile("aussehen", { art = "wahl", g = "Fuchs an der Minikarte", t = "Linksklick auf den Fuchs", s = "Der Rechtsklick öffnet dann das andere.", opt = { { false, "Dungeons und Berufe" }, { true, "Dieses Menü" } }, get = function() return MichikusaDB.fuchsLinksMenue == true end, set = function(v) MichikusaDB.fuchsLinksMenue = v or nil end, werk = function() MichikusaDB.fuchsLinksMenue = nil end })
local function pd() return PL.db() end
zeile("planer", { art = "schalter", g = "Erinnern", t = "An Termine erinnern", s = "Eine Zeile im Chat, 30 und 10 Minuten vorher. Nur, wenn du zugesagt hast.", get = function() return not pd().ohneErinnerung end, set = function(v) pd().ohneErinnerung = not v or nil end, werk = function() pd().ohneErinnerung = nil end })
zeile("planer", { art = "schalter", g = "Geschlossene Gruppen", t = "Einladungen in Gruppen", s = "Andere dürfen dich in ihre Planer-Gruppen einladen. Du entscheidest jedes Mal.", get = function() return not pd().keineGruppen end, set = function(v) pd().keineGruppen = not v or nil end, werk = function() pd().keineGruppen = nil end })
zeile("planer", { art = "schalter", g = "Freie Spielwelt", t = "Mit Fremden spielen", s = "Du kannst Termine auch für Fremde anlegen und sie über Gruppensuche oder Chat finden.", warnung = "Fremde sehen dann, was du in die Gruppensuche oder in den Chat schreibst: deinen Namen, deine Stufe und Klasse und den Termin. Einschalten?", get = PL.weltAn, set = function(v) PL.cdb().welt = v and true or nil end, werk = function() PL.cdb().welt = nil end })
zeile("planer", { art = "wahl", g = "Gilde", t = "Wer Gildentermine absagen darf", s = "Zusätzlich zu dem, der den Termin angelegt hat. Bitte in der Gilde gleich einstellen.", opt = { { 0, "Nur Gildenmeister" }, { 1, "Die obersten 2 Ränge" }, { 2, "Die obersten 3 Ränge" } }, get = PL.leitungBis, set = function(v) pd().rangAendern = v end, werk = function() pd().rangAendern = nil end })
local QH = K.quest
druck("quests", "Mit anderen", nil, "Quests in der Gruppe", "Wer hat welche Quest, wem fehlt etwas davor, und alles auf einmal teilen.", "Öffnen", function() QH.offneGruppe() end)
druck("quests", "Mit anderen", nil, "Jetzt zusammen questen", "Legt einen Termin an, der gleich beginnt und nach zwei Stunden verschwindet.", "Anlegen", function() PL.questTermin({}, true) end)
druck("quests", "Mit anderen", nil, "Wer passt zu mir?", "Fragt die Gilde, wer gerade dieselben Quests hat. Nur wer das erlaubt, antwortet.", "Fragen", function() local ok, w = QH.passt.suche(); if not ok then K.sag(w) return end K.sag("Ich frage in der Gilde nach."); C_Timer.After(8, function() local l = QH.passt.treffer; if #l == 0 then K.sag("Gerade passt niemand zu deinen Quests.") end for i, x in ipairs(l) do if i <= 5 then local n = {}; for k, id in ipairs(x.quests) do if k <= 3 then n[k] = QH.name(id) end end K.sag(("%s, Stufe %d, hat %d gleiche Quest%s: %s"):format(x.name, x.stufe, #x.quests, #x.quests > 1 and "s" or "", table.concat(n, ", "))) end end end) end)
zeile("quests", { art = "schalter", g = "Mit anderen", t = "Meine Quests der Gilde zeigen", s = "Fragt jemand „Wer passt zu mir?“, sieht er, welche seiner Quests du auch hast.", get = function() return MichikusaDB.questStand == true end, set = function(v) MichikusaDB.questStand = v or nil end, werk = function() MichikusaDB.questStand = nil end })
zeile("quests", { art = "schalter", g = "Mit anderen", t = "Helfen, wenn Teilen nicht klappt", s = "Sagt, wem was fehlt und wo es das gibt. Warnt vor dem Verkauf von Quest-Gegenständen.", get = function() return not QH.aus() end, set = function(v) MichikusaDB.ohneQuestHilfe = not v or nil end, werk = function() MichikusaDB.ohneQuestHilfe = nil end })
zeile("planer", { art = "text", g = "Gut zu wissen", t = "Wie Termine ankommen", s = "Termine wandern nur zwischen Spielern, die dieses Addon haben, und erst, wenn jemand mit dem neuesten Stand gleichzeitig online ist." })

-- Eigene Nachbauten (ab Werk aus) und Ueberblick, was andere Addons abloesen koennte --------------------------------------------------------
local ZU = K.zusatz
zeile("aussehen", { art = "schalter", g = "Weniger im Bild", t = "Weltaktualisierung klein", s = "Ein kleines Zeichen mit der Restzeit unter deinem Bild statt des breiten Kastens.", mehr = "shard phase welt kasten batterie", get = K.weltzeichen.an, set = K.weltzeichen.setze, werk = function() if K.weltzeichen.an() == (K.OEFFENTLICH and true or false) then K.weltzeichen.setze(not K.OEFFENTLICH) end end })
zeile("aussehen", { art = "schalter", g = "Erfahrung", t = "Erfahrungsbalken der Gilde", s = "Stufe, fertige Quests, Ausgeruht und wie lange es noch dauert.", get = function() return ZU.db().erfahrung == true end, set = function(v) ZU.db().erfahrung = v or nil; ZU.anwenden() end, werk = function() ZU.db().erfahrung = nil; ZU.anwenden() end, grund = function() return ZU.grund("erfahrung") end })
zeile("berufe", { art = "schalter", g = "Sammeln", t = "Eigene Sammelpunkte merken", s = "Zeigt auf Karte und Minikarte, wo du schon Kräuter und Erz gefunden hast.", get = function() return ZU.db().sammeln == true end, set = function(v) ZU.db().sammeln = v or nil; ZU.anwenden() end, werk = function() ZU.db().sammeln = nil; ZU.anwenden() end, grund = function() return ZU.grund("sammeln") end })
druck("berufe", "Sammeln", nil, "Punkte aus GatherMate2 übernehmen", "Kopiert nur, was du selbst gefunden hast. GatherMate2 muss dafür noch laufen.", "Übernehmen", function() local n = ZU.uebernimm(); K.sag(n and n .. " Punkte übernommen." or "GatherMate2 läuft gerade nicht.") end)
local function modul(b, g, was, M, t, s) zeile(b, { art = "schalter", g = g, t = t, s = s, get = function() return ZU.db()[was] == true end, set = function(v) ZU.db()[was] = v or nil; M.anwenden() end, werk = function() ZU.db()[was] = nil; M.anwenden() end, grund = function() return ZU.grund(was) or InCombatLockdown() and "Das geht erst nach dem Kampf." or nil end }) end
local LF = K.leitfaden
local function braucht(was) return function() return ZU.grund(was) or not ZU.an(was) and "Schalte es zuerst darüber ein." or nil end end
modul("quests", "Leitfaden", "leitfaden", LF, "Leitfaden-Fenster", "Zeigt deinen nächsten Schritt und hakt von selbst ab. Fremde Texte liefern wir nicht mit.")
for _, x in ipairs({ { "Leitfaden schreiben oder einfügen", "Eine Zeile je Schritt. Wie das geht, steht im Fenster.", "Schreiben", function() LF.schreiben() end },
    { "Leitfaden aus deinen Quests", "Macht aus deinem Questlog eine Liste mit Schritten.", "Bauen", function() local t = LF.ausQuestlog(); if t then LF.schreiben(t) else K.sag("Dein Questlog ist leer.") end end },
    { "Diesen Leitfaden löschen", "Löscht nur den Leitfaden, der gerade läuft.", "Löschen", function() K.frage("Diesen Leitfaden wirklich löschen?", LF.loesche, "Löschen") end } }) do
    zeile("quests", { art = "knopf", g = "Leitfaden", t = x[1], s = x[2], knopf = x[3], klick = x[4], grund = braucht("leitfaden") })
end
modul("komfort", "Taschen", "taschen", K.taschen, "Taschen in einem Fenster", "Nimmt das große Fenster des Spiels mit Suche und Sortieren und zeigt Kategorien dazu.")
modul("dungeons", "Nach dem Kampf", "kampf", K.kampf, "Auswertung nach dem Kampf", "Schaltet die Schadensanzeige des Spiels ein und fasst danach alles zusammen.")
zeile("dungeons", { art = "knopf", g = "Nach dem Kampf", t = "Auswertung öffnen", s = "Schaden, Heilung, Unterbrechungen und Tode, je Kampf und zusammen.", knopf = "Öffnen", klick = function() K.kampf.zeige() end, grund = braucht("kampf") })
if K.taschentausch then
    zeile("komfort", { art = "schalter", g = "Taschen", t = "Größere Tasche melden", s = "Liegt eine größere Tasche im Gepäck, sagt dir ein Hinweis Bescheid. Getauscht wird nur auf deinen Klick.", mehr = "tauschen wechseln tasche platz", get = function() return K.taschentausch.an() end, set = function(v) K.taschentausch.setze(v) end, werk = function() K.taschentausch.setze(true) end })
    zeile("komfort", { art = "schalter", g = "Taschen", t = "Tasche durch Ziehen tauschen", s = "Zieh eine neue Tasche auf eine volle alte. Der Inhalt wandert vorher in deine anderen Taschen. Nie im Kampf.", mehr = "tauschen wechseln tasche platz umräumen", get = function() return K.taschentausch.ziehen() end, set = function(v) K.taschentausch.setzeZiehen(v) end, werk = function() K.taschentausch.setzeZiehen(true) end })
    zeile("komfort", { art = "knopf", g = "Taschen", t = "Deine Taschen einzeln", s = "Was liegt in welcher Tasche? Geht auch mit /taschen.", knopf = "Öffnen", klick = function() K.taschentausch.zeige() end })
end
modul("komfort", "Auktionshaus", "auktion", K.auktion, "Hilfe im Auktionshaus", "Merkt sich Preise und deine Suchen, schlägt Verkaufspreise vor. Gekauft wird nur von dir.")
zeile("komfort", { art = "schalter", g = "Auktionshaus", t = "Warnen, was du noch nicht benutzen kannst", s = "Beim Händler und im Auktionshaus: welcher Wert oder welche Stufe dir fehlt.", mehr = "angel beruf kaufen anforderung", get = function() return K.warnung.an() end, set = function(v) K.warnung.setze(v) end, werk = function() K.warnung.setze(true) end })
zeile("komfort", { art = "schalter", g = "Tipps", t = "Tipps zeigen", s = "Höchstens einmal am Tag ein kurzer Tipp, nie im Kampf. Alle stehen auch im Ratgeber.", mehr = "wusstest hilfe hinweis magiepartikel", get = function() return K.wissen.an() end, set = function(v) K.wissen.setze(v) end, werk = function() K.wissen.setze(true) end })
zeile("komfort", { art = "schalter", g = "Auktionshaus", t = "Preise mit Gilde und Gruppe teilen", s = "Fehlt dir ein Preis, fragt das Addon still nach. Andere bekommen dafür Preise, die du kennst.", stand = function() return K.preistausch.an() and K.preistausch.zustand() or nil end, mehr = "austausch auktion", get = function() return K.preistausch.an() end, set = function(v) K.preistausch.setze(v) end, werk = function() K.preistausch.setze(false) end })
zeile("komfort", { art = "schalter", g = "Auktionshaus", t = "Knopf „Alle Preise einlesen“", s = "Steht über dem Auktionshaus. Danach siehst du überall Preise, auch ohne andere Addons.", mehr = "scan auctionator preise lesen", get = function() return K.preise.leisteAn() end, set = function(v) K.preise.setzeLeiste(v) end, werk = function() K.preise.setzeLeiste(true) end })
zeile("komfort", { art = "schalter", g = "Auktionshaus", t = "Anprobe und Vergleich", s = "Neben Auktionshaus und Händler siehst du den Gegenstand an deiner Figur und was er dir bringt.", mehr = "ankleiden transmog haendler besser", get = function() return K.anprobe.an() end, set = function(v) K.anprobe.setze(v) end, werk = function() MichikusaDB.anprobe = nil end })
zeile("komfort", { art = "schalter", g = "Auktionshaus", t = "Auktionspreis im Infofenster", s = "Zeigt den Preis, den du zuletzt im Auktionshaus gesehen hast.", mehr = "tooltip wert", get = K.auktion.zeileAn, set = function(v) ZU.db().ohnePreiszeile = not v or nil; K.auktion.anwenden() end, werk = function() ZU.db().ohnePreiszeile = nil; K.auktion.anwenden() end })
local da = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
for _, x in ipairs({ { "Baganator", "Taschen mit Kategorien", "komfort" }, { "Details", "Auswertung nach dem Kampf", "dungeons" }, { "Auctionator", "Preise und Suchen merken", "komfort" }, { "Guidelime", "Eigene Leitfäden", "quests" }, { "MinimapButtonButton", "Knöpfe an der Minikarte sammeln", "karte" }, { "ForeverLootSparkles", "Funkeln an Quest-Beute", "quests" }, { "MoveAny", "Fenster des Spiels verschieben", "komfort" }, { "Leatrix_Plus", "Reparieren, Plündern, Kamera", "komfort" }, { "ForeverDungeonJournal", "Dungeons nachschlagen", "dungeons" }, { "ForeverXPbar", "Balken für Erfahrung", "aussehen" }, { "GatherMate2", "Sammelpunkte auf der Karte", "berufe" } }) do
    zeile("profile", { art = "knopf", g = "Das kann Michikusa auch", t = x[2], s = "Bisher macht das " .. x[1]:gsub("_", " ") .. ". Es bleibt an, bis du dich selbst umentscheidest.", knopf = "Ansehen", klick = function() K.waehle(x[3]) end, nur = function() return K.sicher(da, x[1]) == true end })
end

-- Streamen ---------------------------------------------------------------------------------------------------------------------------------
local ST = K.stream
local function sperre() return InCombatLockdown() and "Das geht erst nach dem Kampf." or nil end
local function sd(k, neu) return function() return ST.db()[k] == true end, function(v) ST.db()[k] = v and true or false; (neu or ST.neu)() end, function() local w = ({ ausweichen = true, namen = true, fluestern = true, freunde = true, post = true, einladung = true })[k]; ST.db()[k] = w or nil; ST.neu() end end
local function streamSchalter(g, k, t, s) local a, b, c = sd(k); zeile("stream", { art = "schalter", g = g, t = t, s = s, get = a, set = b, werk = c, grund = sperre }) end
zeile("stream", { art = "schalter", g = "Ein Schalter für alles", t = "Streamen", s = "Macht Platz für deine Kamera, vergrößert Schrift und verbirgt Privates. Aus heißt: alles wie vorher.", get = ST.an, set = function(v) ST.schalte(v) end, werk = function() if ST.an() then ST.schalte(false) end end, grund = sperre })
zeile("stream", { art = "text", g = "Ein Schalter für alles", t = "Gut zu wissen", s = "Schneller geht es mit /michi stream oder einer Taste in den Tastenbelegungen. Deine Einstellungen unten gelten nur, solange Streamen an ist." })
zeile("stream", { art = "text", g = "Meine Kamera", t = "Warum du sie einzeichnest", s = "Ein Addon kann OBS und deine Kamera nicht sehen. Zeig ihm einmal, wo sie im Bild steht, dann merkt es sich den Platz." })
zeile("stream", { art = "wahl", g = "Meine Kamera", t = "Wo steht sie im Bild?", s = "Oder zieh den Rahmen selbst an die richtige Stelle.", opt = ST.VORLAGEN, get = function() return ST.db().vorlage or "lu" end, set = function(v) local d = ST.db(); if v == "eigen" and not d.kamera then d.kamera = ST.bereiche()[1] end d.vorlage, d.quelle = v, nil; ST.neu() end, werk = function() ST.db().vorlage = nil; ST.neu() end, grund = sperre })
zeile("stream", { art = "wahl", g = "Meine Kamera", t = "Wie groß ist sie?", s = "Gilt für die vier Ecken und links Mitte.", opt = { { "klein", "Klein" }, { "mittel", "Mittel" }, { "gross", "Groß" } }, get = function() return ST.db().groesse or "mittel" end, set = function(v) ST.db().groesse = v; ST.neu() end, werk = function() ST.db().groesse = nil; ST.neu() end, grund = sperre })
zeile("stream", { art = "knopf", g = "Meine Kamera", t = "Rahmen selbst ziehen", s = "Zeigt den Platz im Spiel. Ziehen verschiebt ihn, die Ecke ändert die Größe.", knopf = "Zeigen", klick = function() if MichikusaMenue then MichikusaMenue:Hide() end; ST.zeichne(true) end, grund = sperre })
zeile("stream", { art = "schalter", g = "Meine Kamera", t = "Zweiter Bereich", s = "Für Chat, Ziele oder Alarme, die in OBS über dem Spiel liegen.", get = function() return ST.db().zweiter == true end, set = function(v) local d = ST.db(); d.zweiter = v or nil; if v and not d.zweiterPlatz then d.zweiterPlatz = { x = 0.72, y = 0.02, w = 0.26, h = 0.18 } end ST.neu(); if v then ST.zeichne(true) end end, werk = function() ST.db().zweiter = nil; ST.neu() end, grund = sperre })
zeile("stream", { art = "schalter", g = "Meine Kamera", t = "Platz aus OBS nehmen", s = "Ein Versuch für den PC: Ein kleines Hilfsprogramm liest den Platz aus OBS, danach /reload.", get = function() return ST.db().quelle == "obs" end, set = function(v) ST.db().quelle = v and "obs" or nil; ST.neu() end, werk = function() ST.db().quelle = nil; ST.neu() end, grund = function() return sperre() or type(K.obs) ~= "table" and "Aus OBS ist noch nichts angekommen." or nil end })
streamSchalter("Für die Zuschauer", "ausweichen", "Platz machen", "Was unter der Kamera liegt, rückt auf den nächsten freien Platz. Wichtiges zuerst.")
zeile("stream", { art = "wahl", g = "Für die Zuschauer", t = "Schrift lesbar machen", s = "Vergrößert Fenster, deren Schrift im Stream zu klein ankommt, soweit Platz ist.", opt = { { "pc", "Für Bildschirme" }, { "handy", "Auch für Handys" }, { "aus", "Nichts ändern" } }, get = function() return ST.db().lesbar or "pc" end, set = function(v) ST.db().lesbar = v; ST.neu() end, werk = function() ST.db().lesbar = "pc"; ST.neu() end, grund = sperre })
streamSchalter("Für die Zuschauer", "hochkant", "Hilfslinien fürs Hochformat", "Zwei dünne Linien zeigen, was in einem Hochkant-Ausschnitt noch zu sehen ist.")
streamSchalter("Privates verbergen", "namen", "Namen anderer Spieler", "Nutzt den Streamer-Modus des Spiels. Den gibt es ab Fassung 1.60.2.")
streamSchalter("Privates verbergen", "fluestern", "Flüstern", "Geflüstertes erscheint nicht im Bild. Nach dem Stream steht es im Chat.")
streamSchalter("Privates verbergen", "kanal", "Öffentliche Kanäle", "Handel und Allgemein bleiben leer, auch Werbung und Beleidigungen.")
streamSchalter("Privates verbergen", "freunde", "Freundesliste und Meldungen", "Legt einen Vorhang darüber. Meldungen wie „Freund ist online“ bleiben aus.")
streamSchalter("Privates verbergen", "post", "Post", "Legt einen Vorhang über den Briefkasten, bis du ihn selbst öffnest.")
streamSchalter("Privates verbergen", "gold", "Gold", "Blendet dein Gold in Taschen und beim Händler aus.")
streamSchalter("Privates verbergen", "ort", "Wo du gerade bist", "Blendet den Namen des Gebiets aus, damit dir weniger Leute nachlaufen.")
streamSchalter("Privates verbergen", "karte", "Weltkarte", "Legt einen Vorhang über die Karte, bis du sie selbst öffnest.")
streamSchalter("Privates verbergen", "einladung", "Handel und Kanaleinladungen", "Nutzt die Sperren des Spiels, solange Streamen an ist.")
;(function(...)   -- Kern/Assistent.lua
-- Michikusa: Start-Assistent (Wunsch vom 29.12.2026). Drei Schnelleinstellungen und eine Tabelle mit allem, was von selbst handelt. Nichts davon ist angehakt.
-- Von selbst erscheint er nur im Paket fuer alle, einmal, bei jemandem, der Michikusa noch nie hatte. Bei uns nur ueber den Knopf im Menue. Er stellt erst nach dem Klick etwas um und kann es zuruecknehmen.
local K = MichikusaKern
local A = {}
K.assistent = A
A.STUFEN = {   -- Name, fuer wen, Werte je Zeile des Menues (gleiche Zeilen in allen dreien, damit man hin und her wechseln kann)
    { "einsteiger", "Einsteiger", "Du spielst noch nicht lange. Alles wird erklärt, Hinweise helfen dir unterwegs." },
    { "ausgewogen", "Ausgewogen", "Empfohlen. Hilfe dort, wo man sie braucht, sonst Ruhe im Bild." },
    { "schlank", "Schlank", "Du kennst dich aus. So wenig wie möglich im Bild, alles andere auf Klick." } }
A.WERTE = {   -- Bereich, Zeile, Einsteiger, Ausgewogen, Schlank
    { "dungeons", "Seite „Vorbereiten“", "einfach", "einfach", "kompakt" }, { "dungeons", "Hinweis vor dem Eingang", true, true, false }, { "dungeons", "Lauf-Fenster zeigen", "auto", "auto", "befehl" },
    { "karte", "Höhenpfeil", true, true, true }, { "karte", "Orte in deiner Nähe", true, true, false }, { "quests", "Helfen, wenn Teilen nicht klappt", true, true, false }, { "komfort", "Erinnerung an Stärkungen", true, false, false },
    { "komfort", "Haltbarkeits-Warnung", true, true, false }, { "talente", "Lehrer-Knopf im Zauberbuch", true, true, false }, { "talente", "Meldung im Chat", true, true, false }, { "aussehen", "Dein Held und dein Tier", true, true, false }, { "chat", "Schöner Chat", true, false, false } }
A.AUTOMATIK = {   -- alles, was ohne deinen Klick handelt; ab Werk aus
    { "komfort", "Automatisch plündern", "Nimmt beim Plündern alles auf einmal." }, { "komfort", "Automatisch reparieren", "Bezahlt beim Händler gleich die Reparatur, von deinem Gold." }, { "komfort", "Plunder verkaufen", "Verkauft beim Händler alle grauen Gegenstände." },
    { "komfort", "Bei Händlern nachkaufen", "Kauft Dinge nach, die du auf deine Liste gesetzt hast." }, { "quests", "Quests automatisch annehmen", "Nimmt Aufgaben an, sobald du mit jemandem redest." }, { "quests", "Quests automatisch abgeben", "Gibt fertige Aufgaben ab, außer du musst etwas auswählen." },
    { "gruppe", "Gruppeneinladungen von", "Nimmt Einladungen von Freunden und Gilde gleich an." }, { "gruppe", "Danke sagen", "Bedankt sich mit einer Geste bei Fremden, die dich stärken." },
    { "komfort", "Schneller plündern", "Nimmt alles sofort, wenn das Spiel automatisch plündert." }, { "komfort", "Flugkarte gleich öffnen", "Überspringt das Gespräch beim Flugmeister." } }
local function finde(b, t) for _, z in ipairs(K.zeilen) do if z.b == b and z.t == t and z.set and z.get then return z end end end
A.finde = finde
local function geht(z) return z and not (z.nur and not K.sicher(z.nur)) and not (z.grund and K.sicher(z.grund)) end
local function wert(z) local v = K.sicher(z.get); if z.art == "schalter" then return v == true end return v end
local function setze(z, v) if wert(z) ~= v then K.sicher(z.set, v) end end
local vorher
function A.anwenden(stufe, haken)   -- nur aus dem Klick
    if InCombatLockdown() then K.sag("Das geht erst nach dem Kampf.") return end local nr; for i, s in ipairs(A.STUFEN) do if s[1] == stufe then nr = i end end vorher = {}; local n = 0
    local function tu(b, t, v) local z = finde(b, t); if geht(z) then local a = wert(z); if a ~= v then vorher[#vorher + 1] = { z, a }; setze(z, v); n = n + 1 end end end
    if nr then for _, w in ipairs(A.WERTE) do tu(w[1], w[2], w[2 + nr]) end end for i, w in ipairs(A.AUTOMATIK) do if haken[i] ~= nil then tu(w[1], w[2], haken[i] == true) end end
    MichikusaDB.assistent = stufe or "eigene"; return n
end
function A.zurueck() if not vorher or InCombatLockdown() then return 0 end local n = #vorher; for i = n, 1, -1 do setze(vorher[i][1], vorher[i][2]) end vorher = nil; return n end
-- Fenster --------------------------------------------------------------------------------------------------------------------------------------
local f, wahl, haken
local GOLD, HELL, GRAU = { 1, 0.82, 0.2 }, { 0.96, 0.92, 0.84 }, { 0.70, 0.67, 0.60 }
local function text(e, art, farbe, br) local t = K.schrift(e, art, farbe); t:SetJustifyH("LEFT"); t:SetJustifyV("TOP"); t:SetWordWrap(true); t:SetWidth(br); return t end
local function male() for i, b in ipairs(f.stufen) do local an = wahl == A.STUFEN[i][1]; b:SetBackdropBorderColor(an and 1 or 0.45, an and 0.78 or 0.36, an and 0.28 or 0.18, 1); b:SetBackdropColor(an and 0.20 or 0.07, an and 0.15 or 0.06, an and 0.06 or 0.045, 1) end for i, h in ipairs(f.haken) do h:SetChecked(haken[i] == true) end f.los:SetEnabled(wahl ~= nil) end
local function baue()
    f = CreateFrame("Frame", "MichikusaAssistent", UIParent, "BackdropTemplate"); f:SetSize(700, 566); f:SetPoint("CENTER", 0, 20); f:SetFrameStrata("DIALOG"); f:EnableMouse(true); f:SetMovable(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart", function() f:StartMoving() end); f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } }); f:SetBackdropColor(0.055, 0.05, 0.042, 0.99); f:SetBackdropBorderColor(0.85, 0.66, 0.28, 1); if UISpecialFrames then table.insert(UISpecialFrames, "MichikusaAssistent") end
    f.kopf = text(f, "GameFontNormalLarge", GOLD, 600); f.kopf:SetPoint("TOPLEFT", 22, -18); f.kopf:SetText("Wie möchtest du starten?"); f.satz = text(f, "GameFontHighlight", HELL, 640); f.satz:SetPoint("TOPLEFT", 22, -44); f.satz:SetText("Such dir eine Einstellung aus. Alles lässt sich später im Menü einzeln ändern."); f.stufen, f.haken = {}, {}
    for i, s in ipairs(A.STUFEN) do local b = CreateFrame("Button", nil, f, "BackdropTemplate"); b:SetSize(210, 118); b:SetPoint("TOPLEFT", 22 + (i - 1) * 223, -72); b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
        b.n = text(b, "GameFontNormalLarge", GOLD, 186); b.n:SetPoint("TOPLEFT", 12, -12); b.n:SetText(s[2]); b.s = text(b, "GameFontHighlightSmall", HELL, 186); b.s:SetPoint("TOPLEFT", 12, -38); b.s:SetText(s[3]); b:SetScript("OnClick", function() wahl = s[1]; male() end); f.stufen[i] = b end
    f.ak = text(f, "GameFontNormalLarge", GOLD, 640); f.ak:SetPoint("TOPLEFT", 22, -204); f.ak:SetText("Was darf Michikusa von selbst tun?"); f.as = text(f, "GameFontHighlightSmall", GRAU, 640); f.as:SetPoint("TOPLEFT", 22, -228); f.as:SetText("Ohne Haken passiert nichts ohne deinen Klick. Hake nur an, was du wirklich möchtest.")
    for i, w in ipairs(A.AUTOMATIK) do local h = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate"); h:SetSize(24, 24); h:SetPoint("TOPLEFT", 20 + ((i - 1) % 2) * 334, -252 - math.floor((i - 1) / 2) * 50); h.n = text(f, "GameFontHighlight", HELL, 290); h.n:SetPoint("TOPLEFT", h, "TOPRIGHT", 4, -4); h.n:SetText(w[2] == "Gruppeneinladungen von" and "Einladungen annehmen" or w[2]); h.s = text(f, "GameFontHighlightSmall", GRAU, 296); h.s:SetPoint("TOPLEFT", h.n, "BOTTOMLEFT", 0, -3); h.s:SetText(w[3])
        h:SetScript("OnClick", function(s) haken[i] = s:GetChecked() == true end); f.haken[i] = h end
    f.los = K.knopf(f, "Übernehmen", 130, 26, function() local n = A.anwenden(wahl, haken); if n then f:Hide(); K.sag(n == 0 and "Es war schon alles so eingestellt." or ("Fertig, %d Dinge eingestellt. Zurücknehmen kannst du das im Menü unter Start."):format(n)) end end); f.los:SetPoint("BOTTOMRIGHT", -22, 18)
    f.nicht = K.knopf(f, "Nichts ändern", 130, 26, function() MichikusaDB.assistent = MichikusaDB.assistent or "nein"; f:Hide() end); f.nicht:SetPoint("RIGHT", f.los, "LEFT", -10, 0); f:Hide()
end
function A.zeige() if InCombatLockdown() then K.sag("Das geht erst nach dem Kampf.") return end if not f then baue() end wahl = MichikusaDB.assistent and MichikusaDB.assistent ~= "nein" and MichikusaDB.assistent ~= "eigene" and MichikusaDB.assistent or nil; haken = {}; for i, w in ipairs(A.AUTOMATIK) do local z = finde(w[1], w[2]); haken[i] = geht(z) and wert(z) or false; f.haken[i]:SetEnabled(geht(z) == true) end male(); f:Show() end
function A.neuling() return K.OEFFENTLICH == true and MichikusaDB ~= nil and MichikusaDB.assistent == nil and K.neuHier == true end
table.insert(K.zeilen, 1, { b = "start", art = "knopf", g = "Start-Assistent", t = "Einstellungen aussuchen", s = "Einsteiger, Ausgewogen oder Schlank. Dazu eine Tabelle mit allem, was von selbst handeln darf.", knopf = "Öffnen", klick = function() A.zeige() end })
table.insert(K.zeilen, 2, { b = "start", art = "knopf", g = "Start-Assistent", t = "Letzte Auswahl zurücknehmen", s = "Stellt alles wieder so, wie es vor dem Übernehmen war.", nur = function() return vorher ~= nil end, knopf = "Zurück", klick = function() local n = A.zurueck(); K.sag(("%d Dinge stehen wieder wie vorher."):format(n)) end })
local e = CreateFrame("Frame"); e:RegisterEvent("PLAYER_LOGIN"); e:SetScript("OnEvent", function() if not A.neuling() then return end local function dann() if InCombatLockdown() then C_Timer.After(5, dann) else A.zeige() end end C_Timer.After(6, dann) end)

end)(...)
