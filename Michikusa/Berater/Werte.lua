if not MichikusaKern.an("Berater") then return end -- Spielweisen, Gewichte, wer was tragen kann, Tierarten.
-- Die Gewichte sind selbst aus den Spielformeln abgeleitet (siehe Kommentare) und gerundet, keine fremde Tabelle. GPL-3.0.
local _, B = MichikusaKern.modul("Berater")

-- Reihenfolge = Nummer in B.WEGE (HUNTER1, HUNTER2, ...), dritte Angabe = Talentbaum im Spiel von links.
-- Gespeichert wird die Nummer: Neues darum immer HINTEN anhaengen. mix = die zwei Aufgaben einer Mischspielweise.
B.SPIELWEISEN = {
    WARRIOR = { { "Waffen", "Schaden", 1 }, { "Furor", "Schaden", 2 }, { "Schutz", "Tank", 3 } },
    PALADIN = { { "Heilig", "Heilung", 1 }, { "Schutz", "Tank", 2 }, { "Vergeltung", "Schaden", 3 }, { "Heilig und Schaden", "Mischung", 1, mix = { 1, "heiligschaden" } } },
    HUNTER = { { "Tierherrschaft", "Schaden", 1 }, { "Treffsicherheit", "Schaden", 2 }, { "Überleben", "Schaden", 3 }, { "Tier als Tank", "Tank", 1, hinweis = "Im Dungeon braucht ihr trotzdem einen Spieler als Tank." } },
    ROGUE = { { "Meucheln", "Schaden", 1 }, { "Kampf", "Schaden", 2 }, { "Täuschung", "Schaden", 3 } },
    PRIEST = { { "Disziplin", "Heilung", 1 }, { "Heilig", "Heilung", 2 }, { "Schatten", "Schaden", 3 }, { "Disziplin und Schaden", "Mischung", 1, mix = { 1, "heiligschaden" } } },
    SHAMAN = { { "Elementar", "Schaden", 1 }, { "Verstärkung", "Schaden", 2 }, { "Wiederherstellung", "Heilung", 3 }, { "Verstärkung und Heilung", "Mischung", 2, mix = { 2, 3 } } },
    MAGE = { { "Arkan", "Schaden", 1 }, { "Feuer", "Schaden", 2 }, { "Frost", "Schaden", 3 } },
    WARLOCK = { { "Gebrechen", "Schaden", 1 }, { "Dämonologie", "Schaden", 2 }, { "Zerstörung", "Schaden", 3 }, { "Leerwandler als Tank", "Tank", 2, hinweis = "Im Dungeon braucht ihr trotzdem einen Spieler als Tank." } },
    DRUID = { { "Gleichgewicht", "Schaden", 1 }, { "Katze", "Schaden", 2 }, { "Bär", "Tank", 2 }, { "Wiederherstellung", "Heilung", 3 },
        { "Katze und Bär", "Mischung", 2, mix = { 2, 3 } }, { "Katze und Heilung", "Mischung", 2, mix = { 2, 4 } } },
}
-- Vorauswahl ohne verteilte Talente und "gut für den Anfang": so empfehlen es mehrere Forever-Anleitungen zum Leveln (allthings.how, mobalytics.gg)
B.VORGABE = { WARRIOR = 1, PALADIN = 3, HUNTER = 1, ROGUE = 2, PRIEST = 3, SHAMAN = 2, MAGE = 3, WARLOCK = 1, DRUID = 2 }

-- Namen der Werte im Spiel (C_Item.GetItemStats) -> kurzer Schluessel
B.WERTNAME = {
    ITEM_MOD_STRENGTH_SHORT = "str", ITEM_MOD_AGILITY_SHORT = "agi", ITEM_MOD_STAMINA_SHORT = "sta", ITEM_MOD_INTELLECT_SHORT = "int", ITEM_MOD_SPIRIT_SHORT = "spi",
    ITEM_MOD_ATTACK_POWER_SHORT = "ap", ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "rap", ITEM_MOD_FERAL_ATTACK_POWER_SHORT = "fap", ITEM_MOD_ATTACK_POWER_FERAL_SHORT = "fap",
    ITEM_MOD_CRIT_RATING_SHORT = "crit", ITEM_MOD_SPELL_CRIT_RATING_SHORT = "crit", ITEM_MOD_HIT_RATING_SHORT = "hit", ITEM_MOD_HIT_SPELL_RATING_SHORT = "hit",
    ITEM_MOD_HASTE_RATING_SHORT = "haste", ITEM_MOD_SPELL_HASTE_RATING_SHORT = "haste", ITEM_MOD_EXPERTISE_RATING_SHORT = "exp",
    ITEM_MOD_SPELL_POWER_SHORT = "sp", ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "sp", ITEM_MOD_SPELL_HEALING_DONE_SHORT = "heal", ITEM_MOD_SPELL_HEALING_DONE = "heal",
    ITEM_MOD_MANA_REGENERATION_SHORT = "mp5", ITEM_MOD_POWER_REGEN0_SHORT = "mp5",
    RESISTANCE0_NAME = "armor", ITEM_MOD_ARMOR_SHORT = "armor", ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "def", ITEM_MOD_DODGE_RATING_SHORT = "dodge",
    ITEM_MOD_PARRY_RATING_SHORT = "parry", ITEM_MOD_BLOCK_RATING_SHORT = "block", ITEM_MOD_BLOCK_VALUE_SHORT = "bv", ITEM_MOD_DAMAGE_PER_SECOND_SHORT = "dps",
}
for _, s in ipairs({ "FIRE", "FROST", "SHADOW", "ARCANE", "NATURE", "HOLY" }) do
    B.WERTNAME["ITEM_MOD_" .. s .. "_DAMAGE_DONE_SHORT"] = s:lower(); B.WERTNAME["ITEM_MOD_" .. s .. "_DAMAGE_SHORT"] = s:lower()
end
-- Wertung -> Prozent: das Spiel rechnet selbst um (GetCombatRatingBonusForCombatRatingValue, erste Zahl = Nummer der Wertung);
-- die zweite Zahl (Wertung je 1 % auf Stufe 60) gilt nur, falls es nichts liefert
B.WERTUNG = { crit = { 9, 14 }, hit = { 6, 10 }, haste = { 18, 10 }, exp = { 24, 2.5 }, def = { 2, 1 }, dodge = { 3, 12 }, parry = { 4, 15 }, block = { 5, 5 } }
B.DEUTSCH = {
    str = "Stärke", agi = "Beweglichkeit", sta = "Ausdauer", int = "Intelligenz", spi = "Willenskraft", ap = "Angriffskraft", rap = "Angriffskraft", fap = "Angriffskraft",
    crit = "kritische Treffer", hit = "Trefferchance", haste = "Tempo", exp = "Waffenkunde", sp = "Zaubermacht", heal = "Heilung", mp5 = "Mana im Kampf", armor = "Rüstung",
    def = "Verteidigung", dodge = "Ausweichen", parry = "Parieren", block = "Blocken", bv = "Blockwert", dps = "Waffenschaden",
    fire = "Feuerschaden", frost = "Frostschaden", shadow = "Schattenschaden", arcane = "Arkanschaden", nature = "Naturschaden", holy = "Heiligschaden",
}

-- Einheit: 1 Angriffskraft (Koerperlich), 1 Zaubermacht (Zauber), 1 Heilung (Heiler), beim Tank grob "0,7 Ausdauer".
-- Belegt sind: 14 Angriffskraft = 1 Schaden pro Sekunde, also zaehlt 1 Waffen-DPS so viel wie 14 Angriffskraft;
-- Staerke = 2 Angriffskraft (Krieger, Paladin, Schamane, Druide); Beweglichkeit = 2 Fernkampf-Angriffskraft beim Jaeger, 1 bei Schurke und Katze.
-- 1 % kritische Treffer = rund 1 % des eigenen Schadens; der waechst mit der Stufe, darum krit(L) statt einer festen Zahl.
local function krit(L) return 30 * (L / 60) ^ 1.5 end
local function zkrit(L) return 9 * (L / 60) ^ 1.8 end
local function sta(L, jung, alt) if L <= 40 then return jung end return jung + (alt - jung) * (L - 40) / 20 end
-- je1 = Beweglichkeit fuer 1 % kritische Treffer auf Stufe 60, auf kleinen Stufen entsprechend weniger
local function kampf(o)
    return function(L)
        local k = krit(L)
        local w = { str = o.str or 0, agi = (o.agi or 0) + k / (o.je1 * math.max(L, 10) / 60), ap = 1, rap = o.rap or 0, fap = o.fap or 0, crit = k, hit = k * 1.2, haste = k * 0.6,
            exp = k * 0.2, sta = sta(L, 0.7, 0.3), int = o.int or 0, spi = L < 60 and 0.2 or 0.05, sp = o.sp or 0, holy = o.sp or 0, nature = o.sp or 0, armor = L < 50 and 0.03 or 0.01,
            dps = o.dps or 14, ndps = o.ndps or 0, rdps = o.rdps or 0.4, zdps = 0, mp5 = o.mp5 or 0, haupt = 1 }
        if o.zaeh then w.sta, w.armor = o.zaeh, o.ruest end
        return w
    end
end
local function zauber(schule, o)
    o = o or {}
    return function(L)
        local k = zkrit(L)
        local w = { sp = 1, crit = k, hit = k * 1.1, haste = k * 0.7, int = o.int or 0.5, spi = L < 60 and (o.spi or 0.35) or 0.15, sta = o.zaeh or sta(L, 0.4, 0.15), mp5 = 0.4,
            armor = L < 50 and 0.01 or 0, dps = 0, ndps = 0, rdps = 0, zdps = o.stab and (L < 60 and 2 or 1) or 0, haupt = 1 }
        for s, v in pairs(schule) do w[s] = v end
        return w
    end
end
local function heiler(o)
    return function(L)
        local k = zkrit(L) * (o.krit or 0.7)
        return { heal = 1, sp = 1, crit = k, hit = 0, haste = k * 0.6, int = o.int or 0.8, spi = o.spi or 0.7, sta = sta(L, 0.3, 0.1), mp5 = 1, armor = L < 50 and 0.01 or 0,
            dps = 0, ndps = 0, rdps = 0, zdps = o.stab and 1 or 0, haupt = 1 }
    end
end
local function tank(o)
    return function(L)
        local f = (L / 60) ^ 0.7
        return { sta = 1.5, armor = o.armor or 0.08, def = 0.9 * f, dodge = 5.5 * f, parry = (o.schild and 5 or 0) * f, block = (o.schild and 3.5 or 0) * f, bv = o.schild and 0.4 or 0,
            str = o.str or 0.45, agi = o.agi or 0.55, ap = o.ap or 0.2, rap = 0, fap = o.fap or 0, hit = 12 * (L / 60) ^ 1.6, crit = 8 * (L / 60) ^ 1.8, haste = 4 * (L / 60) ^ 1.8, exp = 4 * (L / 60) ^ 1.8,
            int = o.int or 0, sp = o.sp or 0, holy = o.sp or 0, spi = 0.05, dps = o.dps or 2.5, ndps = 0, rdps = 0.1, zdps = 0, mp5 = o.int and 0.4 or 0, haupt = 1.5 }
    end
end
B.GEWICHT = {
    WARRIOR = { kampf({ str = 2, je1 = 20 }), kampf({ str = 2, je1 = 20, ndps = 8 }), tank({ schild = true }) },
    PALADIN = { heiler({ krit = 0.9, int = 0.9, spi = 0.35 }), tank({ schild = true, int = 0.5, sp = 0.8, dps = 2 }), kampf({ str = 2.1, je1 = 20, int = 0.6, sp = 1.2, mp5 = 0.5 }) },
    HUNTER = { kampf({ str = 0.1, agi = 2, je1 = 53, rap = 1, int = 1, dps = 1, ndps = 0.5, rdps = 14, mp5 = 0.5 }),
        kampf({ str = 0.1, agi = 2, je1 = 53, rap = 1, int = 1.1, dps = 1, ndps = 0.5, rdps = 14, mp5 = 0.5 }),
        kampf({ str = 0.4, agi = 2, je1 = 53, rap = 0.6, int = 0.9, dps = 8, ndps = 5, rdps = 8, mp5 = 0.5 }),
        -- Tier als Tank: das Tier bekommt in Forever 30 % deiner Ausdauer und Ruestung und 22 % der Fernkampf-Angriffskraft (Zahlen im Charakterfenster des Spiels)
        kampf({ str = 0.1, agi = 2, je1 = 53, rap = 1, int = 0.9, dps = 1, ndps = 0.5, rdps = 14, mp5 = 0.5, zaeh = 1.4, ruest = 0.06 }) },
    ROGUE = { kampf({ str = 1, agi = 1, je1 = 29, ndps = 9 }), kampf({ str = 1, agi = 1, je1 = 29, ndps = 8.5 }), kampf({ str = 1, agi = 1, je1 = 29, ndps = 7 }) },
    PRIEST = { heiler({ int = 0.8, spi = 0.6, stab = true }), heiler({ int = 0.8, spi = 0.8, stab = true }), zauber({ shadow = 1 }, { stab = true, spi = 0.5 }) },
    SHAMAN = { zauber({ nature = 0.9, fire = 0.25, frost = 0.1 }), kampf({ str = 2, je1 = 20, ndps = 0, int = 1.1, sp = 0.8, mp5 = 0.5 }), heiler({ int = 0.75, spi = 0.5 }) },
    MAGE = { zauber({ arcane = 1, fire = 0.15, frost = 0.15 }, { stab = true, int = 0.8 }), zauber({ fire = 1 }, { stab = true }), zauber({ frost = 1 }, { stab = true }) },
    WARLOCK = { zauber({ shadow = 1 }, { stab = true, spi = 0.45 }), zauber({ shadow = 1, fire = 0.35 }, { stab = true, spi = 0.4 }), zauber({ fire = 0.65, shadow = 0.75 }, { stab = true, int = 0.55 }),
        zauber({ shadow = 1 }, { stab = true, spi = 0.4, zaeh = 0.7 }) },
    -- Forever: Waffen-DPS zaehlt auch in Tiergestalt (mehrere Quellen, genaue Hoehe strittig)
    DRUID = { zauber({ nature = 0.55, arcane = 0.6 }), kampf({ str = 2.1, agi = 1, je1 = 20, fap = 1 }), tank({ armor = 0.14, str = 0.5, agi = 0.7, ap = 0.25, fap = 0.25, dps = 3 }), heiler({ int = 0.8, spi = 0.9 }) },
}
-- Teile von Mischspielweisen, die es allein nicht gibt: Heiligschaden mit Zaubern (Paladin mit Heiligem Schock, Priester mit Heiliger Pein)
B.ZUSATZ = { heiligschaden = { zauber({ holy = 1 }, { stab = true }), "Schaden" } }
-- Allein unterwegs. Zeit je Gegner = Kampf + Pause. Beispiel: 20 Sekunden Kampf kosten 40 % der Gesundheit, eine volle Leiste essen dauert
-- etwa 25 Sekunden, also 10 Sekunden Pause. 1 % mehr Schaden spart 1 % von allem, 1 % mehr Gesundheit nur an der Pause: 10 von 30 Sekunden, ein Drittel.
-- Stufe 30, etwa 1000 Gesundheit: 1 Ausdauer = 10 = 1 %, wert wie 0,33 % Schaden. 1 Angriffskraft bringt bei 25 Waffen-DPS und 250 Angriffskraft
-- (25*14 + 250 = 600) 0,17 %. Ausdauer waere also hoechstens 2 Angriffskraft wert, wenn man nach jedem Kampf ganz voll isst. Das tut kaum jemand,
-- darum die Haelfte: 1,0 (statt 0,7 bis 0,3). Zauberer werden seltener getroffen und trinken in derselben Pause: 0,6 (statt 0,4 bis 0,15).
-- Willenskraft fuellt beides zwischen den Kaempfen auf und zaehlt darum etwas mehr, bei Zauberern auch der Zauberstab. Angaben 20 s, 40 %, 25 s sind geschaetzt.
local function solo(g, stufe)
    local koerper = g.dps >= 5 or g.rdps >= 5
    local n = {}
    for k, v in pairs(g) do n[k] = v end
    n.sta = math.max(g.sta, koerper and 1 or 0.6)
    n.spi = math.max(g.spi, (koerper and 0.3 or 0.5) * (stufe < 60 and 1 or 0.7))
    n.zdps = g.zdps * 1.5
    return n
end
-- Heiler und Tanks toeten allein sonst zu langsam: ihre Kleidung rechnet allein halb fuer Schaden (gleicher Massstab wie bei den Mischspielweisen)
B.ALLEIN = {
    WARRIOR = { [3] = { 3, 1 } }, PALADIN = { [1] = { 1, "heiligschaden" }, [2] = { 2, 3 } }, PRIEST = { [1] = { 1, "heiligschaden" }, [2] = { 2, "heiligschaden" } },
    SHAMAN = { [3] = { 3, 2 } }, DRUID = { [3] = { 3, 2 }, [4] = { 4, 2 } },
}
local speicher = {}
function B.Gewichte(klasse, nr, stufe, allein)
    local s = klasse .. nr .. ":" .. stufe .. (allein and "a" or "")
    if not speicher[s] then
        local g = (B.ZUSATZ[nr] and B.ZUSATZ[nr][1] or B.GEWICHT[klasse][nr])(stufe)
        speicher[s] = allein and solo(g, stufe) or g
    end
    return speicher[s]
end
-- Zwei Aufgaben zugleich. Die Gewichte haben verschiedene Einheiten (1 Angriffskraft, 1 Heilung, beim Tank grob 0,7 Ausdauer),
-- einfach mitteln hiesse Aepfel und Birnen zaehlen: die Katze mit Staerke 2,1 wuerde den Baeren mit Staerke 0,5 immer ueberstimmen.
-- Gemeinsamer Massstab ist der Platz auf dem Gegenstand: Das Spiel baut Gegenstaende nach festen Baukosten (1 Staerke kostet 1,
-- 1 Angriffskraft 0,5, 1 % kritische Treffer 14 ...). Gewicht durch Baukosten = Nutzen je Baupunkt. Der Mittelwert der zwei besten
-- Werte einer Aufgabe sagt, was ein gut gebauter Gegenstand ihr je Baupunkt bringt. Dadurch geteilt heisst 1,0 bei jeder Aufgabe
-- dasselbe: "so gut wie ein passender Gegenstand". Erst dann wird halb und halb gerechnet.
B.BAUKOSTEN = { str = 1, agi = 1, sta = 1, int = 1, spi = 1, ap = 0.5, sp = 0.86, heal = 0.45, mp5 = 2.5, armor = 0.1, crit = 14, hit = 10, haste = 10, dodge = 12, parry = 15, block = 5, def = 1.5 }
function B.massstab(g)
    local a, b = 0, 0
    for k, kosten in pairs(B.BAUKOSTEN) do
        local n = (g[k] or 0) / kosten
        if n > a then a, b = n, a elseif n > b then b = n end
    end
    return (a + b) / 2
end
function B.Mischgewichte(klasse, teile, stufe, allein)
    local s = klasse .. teile[1] .. "+" .. teile[2] .. ":" .. stufe .. (allein and "a" or "")
    if not speicher[s] then
        local m = {}
        for i = 1, 2 do
            local g = B.Gewichte(klasse, teile[i], stufe, allein)
            local halb = 0.5 / B.massstab(g)
            for k, v in pairs(g) do m[k] = (m[k] or 0) + v * halb end
        end
        speicher[s] = m
    end
    return speicher[s]
end

-- Wer was tragen kann (Ruestung: 1 Stoff, 2 Leder, 3 Kette, 4 Platte; Kette und Platte bei der hoechsten Art erst ab 40)
B.RUESTUNG = { WARRIOR = 4, PALADIN = 4, HUNTER = 3, SHAMAN = 3, ROGUE = 2, DRUID = 2, PRIEST = 1, MAGE = 1, WARLOCK = 1 }
B.SCHILD = { WARRIOR = true, PALADIN = true, SHAMAN = true }
B.RELIKT = { PALADIN = 7, DRUID = 8, SHAMAN = 9 }
B.WAFFEN = {   -- Waffenarten des Spiels; Schurken mit Einhandaexten und Druiden mit Stangenwaffen sind neu in Forever
    WARRIOR = "0 1 2 3 4 5 6 7 8 10 13 15 16 18", PALADIN = "0 1 4 5 6 7 8", HUNTER = "0 1 2 3 6 7 8 10 13 15 16 18", ROGUE = "0 2 3 4 7 13 15 16 18",
    PRIEST = "4 10 15 19", SHAMAN = "0 1 4 5 10 13 15", MAGE = "7 10 15 19", WARLOCK = "7 10 15 19", DRUID = "4 5 6 10 13 15",
}
for k, t in pairs(B.WAFFEN) do local m = {}; for n in t:gmatch("%d+") do m[tonumber(n)] = true end; B.WAFFEN[k] = m end
B.TRAEGER = { "Stoffträger", "Lederträger", "Kettenträger", "Plattenträger" }
B.FERTIGKEIT = { [0] = 44, [1] = 172, [2] = 45, [3] = 46, [4] = 54, [5] = 160, [6] = 229, [7] = 43, [8] = 55, [10] = 136, [13] = 473, [15] = 173, [16] = 176, [18] = 226, [19] = 228 }
B.PLATZ = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 },
    INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
    INVTYPE_WEAPON = { 16, 17 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 },
    INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}

-- Tierarten: Nummer der Familie im Spiel -> Name, allein leveln, Gruppe, Tank (3 gut, 2 brauchbar, 1 eher nicht), kurzer Grund.
-- Grundlage: Familienwerte aus Classic (fuer Forever nicht veroeffentlicht) und die Faehigkeiten der Tiere in Forever; Einstufung selbst vorgenommen.
B.TIERE = {
    [1] = { "Wolf", 2, 3, 2, "Wütendes Geheul stärkt die Nahkämpfer der Gruppe" },
    [2] = { "Katze", 3, 3, 1, "macht viel Schaden" },
    [3] = { "Spinne", 2, 2, 1, "guter Schaden, hält wenig aus" },
    [4] = { "Bär", 3, 1, 3, "viel Gesundheit, Prankenhieb trifft mehrere" },
    [5] = { "Eber", 3, 1, 3, "viel Rüstung, stürmt sofort zum Gegner" },
    [6] = { "Krokilisk", 2, 1, 2, "hält etwas mehr aus" },
    [7] = { "Aasvogel", 2, 2, 2, "ausgeglichen, Kreischen schwächt Gegner" },
    [8] = { "Krebs", 2, 1, 3, "sehr viel Rüstung, wenig Schaden" },
    [9] = { "Gorilla", 3, 2, 3, "Donnerstampfer trifft alle Gegner" },
    [11] = { "Raptor", 3, 3, 1, "macht viel Schaden" },
    [12] = { "Weitschreiter", 2, 1, 2, "hält etwas mehr aus" },
    [20] = { "Skorpid", 2, 1, 3, "viel Rüstung und Gift" },
    [21] = { "Schildkröte", 2, 1, 3, "Panzerschild halbiert kurz den Schaden" },
    [24] = { "Fledermaus", 2, 2, 1, "guter Schaden, Kreischen schwächt Gegner" },
    [25] = { "Hyäne", 2, 2, 2, "ausgeglichen" },
    [26] = { "Raubvogel", 3, 2, 2, "guter Schaden, Kreischen schwächt Gegner" },
    [27] = { "Windnatter", 2, 3, 1, "Blitzschlagatem trifft aus der Entfernung" },
    [319] = { "Fuchs", 2, 2, 1, "neu in Forever, noch wenig bekannt" },
}
B.TIERNAME = {}
for n, t in pairs(B.TIERE) do B.TIERNAME[t[1]] = n end
B.TIERNAME["Eule"] = 26

-- Rangliste je Zweck: Tierart, kurzer Grund. Reihenfolge eigene Einschaetzung aus den Familienwerten (Classic) und den Faehigkeiten in Forever.
B.TIERRANG = {
    tank = { { 4, "hat am meisten Gesundheit, Prankenhieb trifft drei Gegner" }, { 5, "viel Rüstung, stürmt sofort zum Gegner" }, { 9, "Donnerstampfer trifft alle Gegner ringsum, aber erst ab Tierstufe 30" },
        { 21, "Panzerschild halbiert kurz den Schaden" }, { 8, "sehr viel Rüstung, macht aber wenig Schaden" }, { 20, "viel Rüstung, macht aber wenig Schaden" } },
    gruppe = { { 2, "macht mit am meisten Schaden" }, { 11, "viel Schaden, Wildes Verwunden lässt Gegner bluten" }, { 1, "Wütendes Geheul stärkt die Nahkämpfer der Gruppe" }, { 27, "Blitzschlagatem macht Naturschaden" } },
    allein = { { 2, "viel Schaden, Kämpfe sind schnell vorbei" }, { 11, "viel Schaden, Kämpfe sind schnell vorbei" }, { 4, "hält lange durch, auch gegen mehrere Gegner" }, { 5, "hält viel aus, stürmt sofort zum Gegner" },
        { 9, "hält viel aus, ab Tierstufe 30 auch gegen mehrere Gegner" }, { 26, "guter Schaden, Meins! entwaffnet den Gegner" } },
}
-- Daemonen: Name im Spiel, je Spielweise und Zweck. Grundlage sind die Talenttexte von Forever (Meister der Daemonologie, Verbesserter Leerwandler ...)
B.DAEMONRANG = {
    [1] = { allein = { { "Leerwandler", "hält den Gegner, während dein Schaden wirkt" }, { "Wichtel", "schießt aus der Entfernung mit" } }, gruppe = { { "Wichtel", "Blutpakt gibt der Gruppe mehr Ausdauer" }, { "Sukkubus", "macht mehr Schaden" } } },
    [2] = { allein = { { "Sukkubus", "deine Talente stärken ihn und deinen Schattenschaden" }, { "Leerwandler", "sicherer, wenn du oft getroffen wirst" } }, gruppe = { { "Sukkubus", "deine Talente stärken ihn und deinen Schattenschaden" }, { "Wichtel", "Blutpakt gibt der Gruppe mehr Ausdauer" } } },
    [3] = { allein = { { "Leerwandler", "hält den Gegner von dir fern" }, { "Wichtel", "schießt aus der Entfernung mit" } }, gruppe = { { "Wichtel", "Blutpakt gibt der Gruppe mehr Ausdauer" }, { "Sukkubus", "macht mehr Schaden" } } },
    [4] = { tank = { { "Leerwandler", "Qual und Leiden ziehen die Gegner auf ihn" } } },
}
B.ZWECK = { tank = "als Tank", gruppe = "für Schaden in der Gruppe" }
-- Startgebiete der anderen Seite: dorthin schicken wir niemanden zum Zaehmen
B.HEIMAT = { Alliance = { [1426] = 1, [1429] = 1, [1432] = 1, [1433] = 1, [1436] = 1, [1438] = 1, [1439] = 1 }, Horde = { [1411] = 1, [1412] = 1, [1413] = 1, [1420] = 1, [1421] = 1 } }

-- Texte und Bilder fuer das Auswahlfenster, in Worten fuer Anfaenger. Je Aufgabe und je Spielweise genau ein Satz.
B.AUFGABE = {
    Schaden = { "INV_Sword_04", "Du besiegst die Gegner." },
    Tank = { "Ability_Warrior_DefensiveStance", "Du hältst die Gegner fest, damit sie die anderen in Ruhe lassen.", HUNTER = { "Ability_Hunter_Pet_Bear", "Dein Tier hält die Gegner fest." }, WARLOCK = { "Spell_Shadow_SummonVoidWalker", "Dein Dämon hält die Gegner fest." } },
    Heilung = { "Spell_Holy_FlashHeal", "Du hältst deine Gruppe am Leben." },
    Mischung = { "Ability_DualWield", "Du kannst zwei Aufgaben, aber jede etwas schwächer." },
}
B.ART = {   -- Reihenfolge wie B.SPIELWEISEN
    WARRIOR = { { "Ability_Rogue_Eviscerate", "Du schlägst mit einer großen Waffe hart zu." }, { "Ability_Warrior_InnerRage", "Du kämpfst mit zwei Waffen und schlägst schnell zu." }, { "Ability_Warrior_DefensiveStance", "Du kämpfst mit einem Schild und hältst viel aus." } },
    PALADIN = { { "Spell_Holy_HolyBolt", "Du heilst mit heiligem Licht." }, { "Spell_Holy_DevotionAura", "Du kämpfst mit einem Schild und hältst viel aus." }, { "Spell_Holy_AuraOfLight", "Du schlägst mit einer großen Waffe zu." }, { "Spell_Holy_HolySmite", "Du heilst und greifst dazwischen mit Licht an." } },
    HUNTER = { { "Ability_Hunter_BeastTaming", "Dein Tier ist besonders stark, du schießt dazu." }, { "Ability_Marksmanship", "Du machst mit Bogen oder Gewehr den meisten Schaden selbst." }, { "Ability_Hunter_SwiftStrike", "Du stellst Fallen und kämpfst auch aus der Nähe." }, { "Ability_Hunter_Pet_Bear", "Dein Tier hält die Gegner fest, du schießt." } },
    ROGUE = { { "Ability_Rogue_Eviscerate", "Du kämpfst mit Dolchen und Gift." }, { "Ability_BackStab", "Du kämpfst offen mit zwei Waffen." }, { "Ability_Stealth", "Du schleichst dich an und greifst überraschend an." } },
    PRIEST = { { "Spell_Holy_WordFortitude", "Du schützt andere mit Schilden und heilst sie." }, { "Spell_Holy_HolyBolt", "Du heilst mit starken Zaubern." }, { "Spell_Shadow_ShadowWordPain", "Du kämpfst mit dunklen Zaubern." }, { "Spell_Holy_HolySmite", "Du heilst und greifst dazwischen mit Licht an." } },
    SHAMAN = { { "Spell_Nature_Lightning", "Du wirfst aus der Entfernung Blitze." }, { "Spell_Nature_LightningShield", "Du kämpfst aus der Nähe mit verzauberten Waffen." }, { "Spell_Nature_MagicImmunity", "Du heilst mit der Kraft des Wassers." }, { "Spell_Nature_HealingTouch", "Du kämpfst aus der Nähe und kannst auch heilen." } },
    MAGE = { { "Spell_Holy_MagicalSentry", "Du kämpfst mit reiner Magie." }, { "Spell_Fire_FireBolt02", "Du wirfst Feuerbälle, die hart treffen." }, { "Spell_Frost_FrostBolt02", "Dein Eis macht Gegner langsam, sie erreichen dich kaum." } },
    WARLOCK = { { "Spell_Shadow_DeathCoil", "Deine Flüche schaden den Gegnern nach und nach." }, { "Spell_Shadow_Metamorphosis", "Dein Dämon ist besonders stark und kämpft für dich." }, { "Spell_Shadow_RainOfFire", "Du wirfst Feuer, das hart trifft." }, { "Spell_Shadow_SummonVoidWalker", "Dein Dämon hält die Gegner fest, du zauberst." } },
    DRUID = { { "Spell_Nature_StarFall", "Du zauberst aus der Entfernung mit Mond und Natur." }, { "Ability_Druid_CatForm", "Du kämpfst als Katze mit schnellen Krallen." }, { "Ability_Racial_BearForm", "Du hältst als Bär viel aus." }, { "Spell_Nature_HealingTouch", "Du heilst mit der Kraft der Natur." },
        { "Ability_Racial_BearForm", "Als Bär hältst du Gegner fest, als Katze machst du Schaden." }, { "Ability_Druid_CatForm", "Du kämpfst als Katze und kannst auch heilen." } },
}
B.UNTERWEGS = { { true, "Allein", "Ability_Tracking" }, { false, "In der Gruppe", "INV_Misc_GroupLooking" } }
