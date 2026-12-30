if not MichikusaKern.an("QuestFenster") then return end -- Erzeugt von _wege/dungeon_bauen.py, nicht von Hand aendern. Quests: QuestieDB Forever (GPL-3.0). Bosse, Beute, Positionen: OneForAll (GPL-3.0). Texte: eigene Arbeit.
QuestFensterDungeons = {
  { name = "Gnomeregan", ort = "Gnomeregan", instanz = 90, von = 29, bis = 38, ab = 19, leute = 5, dauer = "30 bis 40 Minuten", karte = "Gnomeregan", etagen = { "Eingang und Trogghöhle", "Große Halle und Startrampe", "Labore", "Halle des Endgegners" },
    mehr = function() return { tipps = { "Kleine Alarmroboter laufen herum. Macht sie sofort kaputt, sonst rufen sie viele Gegner.", "Bleibt zusammen und springt nicht einfach nach unten. Von dort laufen euch sonst Gegner hinterher.", "Vor dem Endgegner legen Zwerge Minen auf den Boden. Geht schnell davon weg." },
    bosse = {
      { nr = 7361, name = "Grubbis", stufe = "32", pos = "1,81.9,65.1", kampf = { 2768, 2925 }, beute = "9445:3,274043:67,274042:1100", a = "Er kommt erst, wenn ihr der Gnomin Emi beim Sprengen helft. Geht nicht in die Tunnel, sie stürzen ein.", t = "Halte auch sein Tier Mümmler fest.", s = "Erst sein Tier Mümmler besiegen, dann Grubbis.", h = "Vor ihm kommen viele Troggs. Spare etwas Mana." },
      { nr = 7079, name = "Verflüssigte Ablagerung", stufe = "30", pos = "2,83.6,52.7", kampf = { 2769, 2928 }, beute = "9452:1493,9453:1501,9454:400", a = "Er läuft in der großen Halle unten herum. Man übersieht ihn leicht.", t = "Rüstung und Schild helfen kaum gegen ihn, du verlierst schnell Leben.", s = "Frostzauber wirken nicht.", h = "Er vergiftet alle. Achte auf die ganze Gruppe." },
      { nr = 6235, name = "Elektrokutionator 6000", stufe = "32", pos = "2,24.8,67.9", kampf = { 2770, 2927 }, beute = "9446:399,9447:1503,9448:400", a = "Sein Blitz springt auf andere über. Steht nicht dicht beieinander.", t = "Dreh ihn von der Gruppe weg.", s = "Bleib hinter ihm und halte Abstand zu den anderen.", h = "Nach dem Blitz brauchen mehrere Heilung." },
      { nr = 6229, name = "Meute-Verprügler 9-60", stufe = "32", pos = "3,43.8,86.5", kampf = { 2771, 2899 }, beute = "9449:1091,9450:1100,274068:1503", a = "Er stößt euch weg. Steht nicht am Abgrund.", t = "Stell dich mit dem Rücken an eine Wand und dreh ihn von der Gruppe weg.", s = "Aus der Entfernung: weit weg bleiben, seitlich von ihm.", h = "Bleib weit weg, sonst unterbricht er deine Zauber." },
      { nr = 6228, name = "Botschafter der Dunkeleisenzwerge", stufe = "33", selten = true, pos = "", kampf = {  }, beute = "9455:1100,9456:13,9457:1115", a = "Er ist selten und nicht immer da. Greift ihn nur an, wenn sonst niemand in der Nähe ist.", t = "Zieh ihn von der Gruppe weg und halte seinen Feuerdiener fest.", s = "Unterbrich seinen Feuerball und besiege zuerst den Feuerdiener.", h = "Wer nah bei ihm steht, verbrennt sich." },
      { nr = 7800, name = "Robogenieur Thermaplugg", stufe = "34", pos = "4,31.3,30", kampf = { 2772, 2940 }, beute = "9458:67,9459:71,9461:1503,9492:400", a = "Aus den Säulen kommen laufende Bomben. Drückt den Knopf an der Säule, dann hört es auf.", t = "Bleib mit ihm in der Mitte. Stößt er dich weg, hol ihn sofort zurück.", s = "Einer schießt auf die Bomben und drückt die Knöpfe.", h = "Bomben treffen alle in der Nähe. Lauf vor ihnen weg." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "2841|H|0|0|0|25|35||0|0|0|1454|76|25.4|Nogg|Maschinenkriege",
      "2842|H|0|0|0|20|35||1|0|0|1454|75.5|25.4|Sovik|Chefingenieur Scooty",
      "2843|H|0|0|0|20|35|2842|0|0|0|1434|27.6|77.5|Scooty|Gnomer-weeeeg!",
      "2904|N|0|0|0|24|30||0|1|0|0|0|0|Kernobee|Eine schöne Bescherung",
      "2922|A|0|0|0|20|26||1|0|0|1455|69.5|50.3|Tüftlermeister Overspark|Rettet Techbots Hirn!",
      "2923|A|0|0|0|20|26||1|0|2922|1453|51|48.4|Bruder Sarno|Tüftlermeister Overspark",
      "2924|A|0|0|0|24|30||1|0|0|1455|67.9|46.1|Klockmort Spannerspan|Grundlegende Artifixe",
      "2925|A|0|0|0|24|30||1|0|2924|1457|59.5|45.4|Mathiel|Klockmorts Grundlagen",
      "2926|A|0|0|0|20|27||0|0|0|1426|45.9|49.4|Ozzie Togglevolt|Gnogaine",
      "2927|A|0|0|0|20|27||1|0|2926|1455|69.2|50.5|Gnoarn|Der Tag danach",
      "2928|A|0|0|0|20|30||1|0|0|1453|62.6|34.1|Shoni die Schtille|Gyrobohrmatische Exkavation",
      "2929|A|0|0|0|25|35||1|0|0|1455|68.8|49|Hochtüftler Mekkatorque|Der große Verrat",
      "2930|A|0|0|0|25|30||1|0|0|1455|69.8|48.1|Mechanikermeister Castpipe|Datenrettung",
      "2931|A|0|0|0|25|28||1|0|2930|1442|59.5|67.2|Gaxim Rustfizzle|Castpipes Auftrag",
      "2945|N|0|0|0|28|34||0|2|0|0|0|0|Schmutzverkrusteter Ring|Schmutzverkrusteter Ring",
      "2947|A|0|0|0|28|34|2945|0|1|0|0|0|0|Der Funkelmat 5200|Die Rückkehr des Rings",
      "2948|A|0|0|0|28|35|2947|0|0|0|1455|36.4|3.6|Talvash del Kissel|Gnomen-Verbesserungen",
      "2949|H|0|0|0|28|34|2945|0|1|0|0|0|0|Der Funkelmat 5200|Die Rückkehr des Rings",
      "2950|H|0|0|0|28|35|2949|0|0|0|1454|76|25.4|Nogg|Noggs Ringerneuerung",
      "2951|N|0|0|0|25|30||1|1|0|0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!",
      "2952|N|0|0|0|25|30|2951,4601,4602|1|1|0|0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!",
      "2962|A|0|0|0|20|30|2926|0|0|0|1426|45.9|49.4|Ozzie Togglevolt|Das einzige Heilmittel ist mehr grünes Leuchten",
      "4601|N|0|0|0|25|30||1|1|0|0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!",
      "4602|N|0|0|0|25|30||1|1|0|0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!",
      "4605|N|0|0|0|25|30|2951,4601,4602|1|1|0|0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!",
      "4606|N|0|0|0|25|30|2951,4601,4602|1|1|0|0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!",
    } } end },
  { name = "Burg Shadowfang", ort = "Burg Shadowfang", instanz = 33, von = 20, bis = 30, ab = 14, leute = 5, dauer = "20 bis 30 Minuten", karte = "ShadowfangKeep", etagen = { "Innenhof", "Speisesaal und Küche", "Gang zum Turm", "Unteres Turmzimmer", "Oberes Turmzimmer", "Turmspitze", "Burgmauer" },
    mehr = function() return { tipps = { "Teufelsrosse in den Ställen betäuben kurz.", "Söhne von Arugal legen einen Fluch auf euch.", "Mondwandler sind kurz gegen Zauber geschützt, dann warten." },
    bosse = {
      { nr = 3914, name = "Rethilgore", stufe = "20", pos = "1,66.2,71.2", kampf = { 2748 }, beute = "5254:1100,273457:1503,273456:1101", a = "Besiegt erst seine Begleiter, dann ihn.", t = "Halte ihn und seine Begleiter zusammen fest.", s = "Erst die Begleiter, dann der Boss.", h = "Er betäubt einen von euch und saugt ihm Leben ab. Heile diesen sofort." },
      { nr = 3886, name = "Klingenklaue der Metzger", stufe = "22", pos = "2,48,29", kampf = { 2749 }, beute = "1292:79,6226:400,6633:399", a = "Besiegt erst seine Begleiter, dann ihn.", t = "Er macht dich schwächer. Halte trotzdem alle Gegner bei dir.", s = "Erst die Begleiter, dann der Boss.", h = "Solange die Begleiter leben, braucht der Tank viel Heilung." },
      { nr = 3887, name = "Baron Silverlaine", stufe = "24", pos = "2,29.5,80.3", kampf = { 2750 }, beute = "6321:1503,6323:1115,273637:399", a = "Sein Schleier sorgt dafür, dass Heilung kaum noch wirkt. Greift nur ihn an, nicht noch andere dazu.", t = "Hast du den Schleier, wirkt Heilung 15 Sekunden kaum. Nutze dann deinen besten Schutz.", s = "Macht ihn schnell kaputt und lockt niemanden sonst an.", h = "Halte den Tank schon vorher voll. Mit dem Schleier kommt kaum noch Heilung an." },
      { nr = 4278, name = "Kommandant Springvale", stufe = "24", pos = "1,27.4,58.6", kampf = { 2751 }, beute = "6320:67,3191:71,273643:1503,6341:1503", a = "Er macht sich für 10 Sekunden unverwundbar. Wartet das ab und besiegt so lange seine Gardisten.", t = "Er betäubt dich kurz. Halte auch die Gardisten fest.", s = "Zuerst den Klagenden Gardisten, er lässt euch verstummen. Unterbrich seine Heilung.", h = "Der Klagende Gardist nimmt dir kurz alle Zauber. Er muss zuerst weg." },
      { nr = 4279, name = "Odo der Blindseher", stufe = "24", pos = "7,55.1,77.2", kampf = { 2752 }, beute = "6318:1493,6319:1100,273645:1503", a = "Er wird immer stärker. Besiegt erst seine zwei Fledermäuse, dann schnell ihn.", t = "Dreh ihn und die Fledermäuse von der Gruppe weg.", s = "Erst die Fledermäuse, dann mit aller Kraft auf den Boss.", h = "Je länger es dauert, desto mehr Schaden macht er. Spare Mana für das Ende." },
      { nr = 3872, name = "Todeshöriger Captain", stufe = "25", selten = true, pos = "", kampf = {  }, beute = "6642:3,6641:7", a = "Er ist selten. Greift ihn allein an, nicht mit anderen Gegnern zusammen.", t = "Er schlägt im Kreis um sich. Halte ihn von der Gruppe weg.", s = "Aus der Nähe trifft dich sein Rundumschlag.", h = "Alle, die nah bei ihm stehen, brauchen Heilung." },
      { nr = 4274, name = "Fenrus der Verschlinger", stufe = "25", pos = "4,57.4,43.3", kampf = { 2753 }, beute = "6340:400,3230:1100,273646:3", a = "Er vergiftet euch. Wer Gift entfernen kann, tut das.", t = "Halte ihn einfach fest, er hat keine Helfer.", s = "Hier könnt ihr einfach draufhauen.", h = "Entferne das Gift oder heile dagegen an." },
      { nr = 3927, name = "Wolfmeister Nandos", stufe = "25", pos = "6,59,53.3", kampf = { 2754 }, beute = "3748:400,6314:400,273647:1100", a = "Er ruft immer wieder Wölfe. Besiegt sie sofort.", t = "Sammle neue Wölfe gleich ein.", s = "Neue Wölfe zuerst, dann wieder der Boss.", h = "Wölfe laufen gern zu dir. Bleib nah beim Tank." },
      { nr = 4275, name = "Erzmagier Arugal", stufe = "24", pos = "6,63.9,20", kampf = { 2755 }, beute = "6324:400,6392:400,6220:1501", a = "Er verwandelt einen von euch für 10 Sekunden in einen Worgen. Festhalten, nicht töten!", t = "Er springt durch den Raum. Lauf ihm gleich hinterher.", s = "Stell dich hinter ein Hindernis, dann trifft dich sein Blitz nicht. Verwandelte nur festhalten.", h = "Er trifft oft alle auf einmal. Halte die ganze Gruppe voll." },
    },
    beute = "6341:1503,5943:3",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1013|H|0|0|0|16|26||1|0|0|1458|53.7|54.5|Bewahrer Bel'dugur|Das Buch von Ur",
      "1014|H|0|0|0|18|27||1|0|0|1421|44.2|39.8|Dalar Dawnweaver|Arugal muss sterben",
      "1098|H|0|0|0|18|25||1|0|0|1421|43.4|40.9|Hochexekutor Hadrec|Todespirscher in Shadowfang",
      "1654|A|2|0|0|20|22|1653|0|0|0|1426|52.5|36.9|Jordan Stilwell|Die Prüfung der Rechtschaffenheit",
      "1740|N|256|0|0|20|25||1|0|0|1413|49.3|57.2|Doan Karhan|Die Kugel von Soran'ruk",
      "1806|A|2|0|0|20|22|1654|0|0|0|1426|52.5|36.9|Jordan Stilwell|Die Prüfung der Rechtschaffenheit",
      "78307|N|8|0|0|1|23|78261|0|0|0|1421|47.1|71|Toter Briefkasten|Das Horn von Xelthos",
      "95036|H|2|0|0|20|25|95034|0|0|0|1421|43.4|41|Lumina Windsinger|Eine mondgeküsste Klinge",
      "95140|H|2|0|0|20|26|95126|0|0|0|1421|43.4|41|Lumina Windsinger|Feuerauge der Alte",
    } } end },
  { name = "Das Verlies", ort = "Das Verlies", spiel = "Verlies von Stormwind", instanz = 34, von = 25, bis = 29, ab = 15, leute = 5, dauer = "15 bis 25 Minuten", karte = "TheStockade", etagen = { "Alle Gänge" },
    mehr = function() return { tipps = { "Der Eingang liegt in Sturmwind im Magierviertel.", "Die Gefangenen betäuben und lassen euch bluten.", "Räumt Zelle für Zelle, nicht mehrere auf einmal." },
    bosse = {
      { nr = 1696, name = "Targorr der Schreckliche", stufe = "24", pos = "", kampf = { 2756 }, beute = "273805:1100,273804:1100,273806:1503", a = "Er steht jedes Mal in einer anderen Zelle im ersten Gang, oft mit Gefangenen dabei.", t = "Er schlägt doppelt zu. Halte auch die Gefangenen fest.", s = "Kurz vor Schluss wird er wütend. Dann schnell besiegen.", h = "Hat er nur noch wenig Leben, schlägt er härter. Spare Mana dafür." },
      { nr = 1666, name = "Kam Deepfury", stufe = "27", pos = "1,69.2,30.9", kampf = { 2757 }, beute = "2280:1493,273807:1100,273808:400", a = "Er schlägt mit dem Schild und betäubt den Tank 2 Sekunden.", t = "Bau erst Vorsprung auf. Bist du betäubt, laufen Gegner sonst weg.", s = "Warte kurz, bis der Tank ihn sicher hat.", h = "Heile den Tank rechtzeitig. Betäubt kann er sich nicht schützen." },
      { nr = 1663, name = "Dextren Ward", stufe = "26", pos = "1,14.6,21.4", kampf = { 2759 }, beute = "273817:1091,273819:1031,273820:1503", a = "Er macht euch Angst, dann lauft ihr weg. Räumt vorher alle Zellen in der Nähe.", t = "Kämpfe dort, wo rundum schon alles besiegt ist.", s = "Hilf vorher, die Zellen nebenan leer zu machen.", h = "Bei Angst kannst du nicht heilen. Halte alle vorher voll." },
      { nr = 1717, name = "Hamhock", stufe = "28", pos = "1,78.2,45.6", kampf = { 2758 }, beute = "273809:79,273810:3,273811:67", a = "Sein Blitz springt von einem zum anderen. Steht weit auseinander.", t = "Er macht sich schneller und stärker. Halte Abstand zur Gruppe.", s = "Betäube oder verlangsame ihn, das hilft dem Tank.", h = "Der Blitz trifft mehrere. Schau auf die ganze Gruppe." },
      { nr = 1716, name = "Bazil Thredd", stufe = "29", pos = "1,85.7,51", kampf = { 2760 }, beute = "273827:399,273824:1100,273825:1503,273829:13", a = "Seine Rauchbombe betäubt alle in seiner Nähe für 4 Sekunden.", t = "Du wirst mit betäubt. Sorge vorher für volles Leben.", s = "Kämpfst du aus der Ferne, bleib weit weg.", h = "Steh weit weg, dann kannst du weiter heilen, wenn die anderen betäubt sind." },
      { nr = 1720, name = "Bruegal Eisenfaust", stufe = "26", selten = true, pos = "", kampf = {  }, beute = "3228:3,2941:1501,2942:1101", a = "Er ist selten und steht im linken Gang. Er kann nichts Besonderes." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "377|A|0|0|0|22|26||1|0|0|1431|71.9|47.8|Ratsherr Millstipe|Verbrechen und Strafe",
      "378|A|0|0|0|22|27|303|1|0|0|1437|49.7|18.2|Motley Garmason|Tief empfundener Zorn",
      "386|A|0|0|0|22|25||1|0|0|1433|21.2|46.6|Wache Berton|Verbrechen lohnt sich nicht",
      "387|A|0|0|0|22|26||1|0|0|1453|51.5|69.4|Aufseher Thelwater|Niederschlagung des Aufstandes",
      "388|A|0|0|0|22|26||1|0|0|1453|76.4|63.7|Nikova Raskol|Die Farbe von Blut",
      "391|A|0|0|0|16|29|389|1|0|0|1453|51.5|69.4|Aufseher Thelwater|Aufstand im Verlies",
    } } end },
  { name = "Ausgrabungsstätte", ort = "Ausgrabungsstätte", platz = "1437|53.4|65.3", spiel = "Ausgrabungsstätte: Sumpfland", instanz = 2998, von = 26, bis = 33, ab = 0, leute = 5, dauer = "20 bis 35 Minuten", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Im hohen Gras verstecken sich Raptoren, meist drei zusammen.", "Wer Gift oder Krankheit entfernen kann, hat hier viel zu tun." },
    bosse = {
      { nr = 260322, name = "Salzrücken", stufe = "28", pos = "", kampf = { 3480 }, beute = "273024:400,273022:1100,273023:3", a = "Greift ihn allein an, nicht mit anderen Gegnern zusammen.", t = "Nach seinem Staubsturm verlierst du ihn leicht. Hol ihn sofort zurück.", s = "Halte dich nach dem Staubsturm kurz zurück, sonst läuft er zu dir.", h = "Nach dem Staubsturm läuft er gern zu anderen. Achte auf alle." },
      { nr = 260325, name = "Schemenzahn", stufe = "29", pos = "", kampf = { 3481 }, beute = "273025:3,273026:1100,273027:1503", a = "Er macht euch Angst. Räumt vorher das Gras rundherum, sonst lauft ihr in versteckte Gegner.", t = "Er hat zwei Begleiter. Halte alle drei fest.", s = "Erst die Begleiter. Kurz vor Schluss wird er wütend, dann schnell besiegen.", h = "Er lässt euch stark bluten. Halte den Tank gut voll." },
      { nr = 260326, name = "Reliktwächter", stufe = "31", pos = "", kampf = { 3482 }, beute = "273028:3,273029:13,273030:1503", a = "Er wacht erst auf, wenn ihr die Schalttafel der Titanen anklickt. Macht das erst, wenn alle bereit sind.", t = "Dreh ihn von der Gruppe weg.", s = "Er stößt und betäubt alle in der Nähe. Aus der Ferne Abstand halten und ihn verlangsamen.", h = "Bleib weit weg, sonst trifft dich sein Donner." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "95646|A|0|0|0|24|31|275|0|0|0|1437|56.4|40.4|Rethiel der Sumpfhüter|Schrecken im Hochland",
      "95647|A|0|0|0|24|31||0|0|0|1437|11.9|58.8|Caitlin Grassman|Im Dickicht verloren",
      "95682|H|0|0|0|24|31|95663|0|0|0|1437|51.5|59.3|Todespirscheragent|Her damit",
      "95697|H|0|0|0|24|31||0|0|0|1454|57.2|53.3|Borstan|Geschmackswandel",
      "95772|A|0|0|0|24|31||0|0|0|1433|25.8|46.4|Dorin Songblade|Suche nach Songblade",
      "95795|A|0|0|0|24|31|95772|0|1|0|0|0|0|Daewyn Songblade|Gefallen im Moor",
      "95809|A|0|0|0|24|31|95647|0|1|0|0|0|0|Ardin Grassman|Herzverwoben",
      "98815|A|0|0|0|24|28|484|0|0|0|1437|8.6|55.7|James Halloran|Hochlandbälge",
      "98823|H|0|0|0|24|31|95664|0|0|0|1456|71.1|34.2|Bashana Runetotem|Irdenes Echo",
      "98824|A|0|0|0|24|31|95810|0|0|0|1437|38.8|52.4|Ausgrabungsleiter Whelgar|Prähistorisches Prisma",
    } } end },
  { name = "Blackfathom-Tiefe", ort = "Blackfathom-Tiefe", instanz = 48, von = 24, bis = 32, ab = 15, leute = 5, dauer = "25 bis 35 Minuten", karte = "BlackFathomDeeps", etagen = { "Eingang und erstes Becken", "Ruinen und Endgegner", "Der versteckte Teich" },
    mehr = function() return { tipps = { "Schattenmagier zuerst besiegen, sie übernehmen einen von euch.", "Unterbrecht Gegner, die euch Mana wegbrennen oder ihre Freunde heilen." },
    bosse = {
      { nr = 4887, name = "Ghamoo-ra", stufe = "25", pos = "1,32.9,60.2", kampf = { 2697, 2761, 2916 }, beute = "6907:3,6908:400,273839:1503", a = "Die große Schildkröte hat einen dicken Panzer. Zauber wirken besser als Waffen.", t = "Senke ihre Rüstung, wenn du das kannst.", s = "Mit Waffen dauert es lange. Rüstung senken hilft sehr.", h = "Der Kampf dauert. Teil dir dein Mana ein." },
      { nr = 4831, name = "Lady Sarevess", stufe = "25", pos = "1,10.1,36", kampf = { 2699, 2762, 2915 }, beute = "888:1100,3078:13,11121:399", a = "Besiegt erst ihre zwei Naga, dann sie.", t = "Dreh sie von der Gruppe weg, ihr Blitz trifft nach vorn.", s = "Erst die beiden Naga. Sie friert Nahe am Boden fest.", h = "Bleib weit weg, dann friert sie dich nicht fest." },
      { nr = 6243, name = "Gelihast", stufe = "26", pos = "1,52.2,55.1", kampf = { 2704, 2763, 2914 }, beute = "6906:3,6905:71,273840:1503", a = "Räumt erst alle Murlocs rundherum weg. Er wirft einen von euch 10 Sekunden in ein Netz.", t = "Hängst du im Netz, kannst du ihm nicht nachlaufen. Halte ihn dicht bei dir.", s = "Erst die Murlocs, dann der Boss.", h = "Achte auf den, der im Netz hängt." },
      { nr = 12902, name = "Lorgus Jett", stufe = "26", pos = "", kampf = { 2710, 2764, 2913 }, beute = "273843:13,273841:1091,273842:3", a = "Er steht nicht immer am selben Platz in den Ruinen. Die Horde braucht ihn für eine Quest.", t = "Sein Blitzschild trifft dich, wenn du ihn schlägst.", s = "Unterbrich seine Blitze. Aus der Nähe schadet dir sein Blitzschild.", h = "Wer ihn aus der Nähe schlägt, bekommt Blitzschaden." },
      { nr = 4830, name = "Old Serra'kis", stufe = "26", pos = "3,60.6,31.2", kampf = { 2765, 2912 }, beute = "6901:400,6904:1501,6902:1100", a = "Er schwimmt tief im Wasser unter den Ruinen und ist nicht schwer. Achtet auf eure Luft und taucht rechtzeitig auf." },
      { nr = 4832, name = "Twilight-Lord Kelris", stufe = "27", pos = "2,51.8,81.6", kampf = { 2766, 2825, 2911 }, beute = "1155:1493,6903:400,273846:3", a = "Räumt erst den ganzen Raum leer. Er schläfert einen von euch ein.", t = "Er schadet vor allem dir. Halte ihn gut fest.", s = "Greift ihn erst an, wenn sonst niemand mehr im Raum steht.", h = "Er kann auch dich einschläfern. Halte den Tank deshalb immer gut voll." },
      { nr = 4829, name = "Aku'mai", stufe = "28", pos = "2,85.6,86.6", kampf = { 2767, 2891, 2910 }, beute = "6911:1100,6910:400,6909:7", a = "Zündet die vier Feuerschalen einzeln an. Jede ruft Gegner. Danach geht die Tür zum Boss auf.", t = "Zieh Aku'mai aus den Giftwolken heraus.", s = "Geh sofort aus dem Gift am Boden.", h = "Zum Ende hin schlägt sie schneller zu. Spare Mana dafür." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "971|A|0|0|0|18|23||1|0|0|1455|50.8|5.6|Gerrig Bonegrip|Wissen in der Tiefe",
      "1198|N|0|0|0|18|24||1|0|1200|1457|55.4|25|Dämmerungsbehüter Shaedlass|Auf der Suche nach Thaelrid",
      "1199|A|0|0|0|20|25||1|0|0|1457|55.2|24|Argentumwache Manados|Die Twilight fallen",
      "1200|A|0|0|0|18|27||1|1|0|0|0|0|Argentumwache Thaelrid|Schurkerei in Blackfathom",
      "1275|A|0|0|0|18|24||1|0|0|1439|38.3|43|Gershala Nightwhisper|Erforschung der Verderbnis",
      "1740|N|256|0|0|20|25||1|0|0|1413|49.3|57.2|Doan Karhan|Die Kugel von Soran'ruk",
      "1806|A|2|0|0|20|22|1654|0|0|0|1426|52.5|36.9|Jordan Stilwell|Die Prüfung der Rechtschaffenheit",
      "6561|H|0|0|0|18|27||1|1|0|0|0|0|Argentumwache Thaelrid|Blackfathom-Schurkerei",
      "6562|H|0|0|0|17|22||1|0|6563|1442|47.4|64.2|Tsunaman|Ärger in der Tiefe",
      "6563|H|0|0|0|17|22||1|0|0|1440|11.6|34.3|Je'neu Sancrea|Die Essenz von Aku'mai",
      "6564|H|0|0|0|17|22||0|2|0|0|0|0|Feuchte Notiz|Treue zu den Alten Göttern",
      "6565|H|0|0|0|17|26|6564|1|0|0|1440|11.6|34.3|Je'neu Sancrea|Treue zu den Alten Göttern",
      "6921|H|0|0|0|21|27||1|0|0|1440|11.6|34.3|Je'neu Sancrea|Inmitten der Ruinen",
      "6922|H|0|0|0|21|30||0|2|0|0|0|0|Seltsame Wasserkugel|Baron Aquanis",
      "95140|H|2|0|0|20|26|95126|0|0|0|1421|43.4|41|Lumina Windsinger|Feuerauge der Alte",
    } } end },
  { name = "Dalaran", ort = "Dalaran", platz = "1416|8|61", instanz = 2959, von = 28, bis = 35, ab = 0, leute = 5, dauer = "30 bis 40 Minuten", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Fast alles hier macht Arkanschaden, Rüstung hilft wenig.", "Manche Gegner werfen Zauber zurück. Dann kurz aufhören." },
    vorher = { { nr = 277507, name = "Schlüssel zur Kanalisation", muss = true, wozu = "Öffnet den Eingang am See Lordamere.", q = { A = "92432,92458", H = "544,93680,545,92434,96984" } }, { nr = 275989, name = "Buch von Dalaran", wozu = "Ruft den versteckten Boss Lyn. Ein Buch in der Gruppe genügt.", schritte = { { "Besiege Arugal in der Burg Shadowfang und nimm das schwarze Buch vom Tisch, die Treppe hinter ihm hinauf.", "1421|44.8|67.8", 276561 }, { "Benutze das Buch in Ambermill am blauen Kristall im Rathaus.", "1421|63.4|64.3", 275989 } } } },
    bosse = {
      { nr = 247126, name = "Atrexis der Grabritter", stufe = "29", pos = "", kampf = { 3311 }, beute = "273032:1503,273036:400,273033:13", a = "Er ruft Skelette. Besiegt sie schnell.", t = "Er schlägt dir die Waffe aus der Hand. Halte auch die Skelette fest.", s = "Neue Skelette zuerst, dann wieder der Boss.", h = "Ohne Waffe hält der Tank weniger aus. Achte dann auf ihn." },
      { nr = 247032, name = "Lyn der Ignorierte", stufe = "31", selten = true, pos = "", kampf = { 3310 }, beute = "273055:67,273054:1100,273053:1501", a = "Sie ist versteckt und kommt nur, wenn ihr das Buch von Dalaran habt. Sie ruft zwei Skelette.", t = "Ihre Dornen schaden jedem, der sie schlägt.", s = "Wer den Fluch entfernen kann, tut das sofort.", h = "Ihre Blitze treffen alle. Halte die ganze Gruppe voll." },
      { nr = 245999, name = "Arkananomalie", stufe = "30", pos = "", kampf = { 3298 }, beute = "273034:400,273031:1503,273035:3", a = "Ein Strahl dreht sich im Kreis. Lauft immer vor ihm weg.", t = "Sie trifft dich hart mit Arkan. Rüstung hilft dagegen nicht.", s = "Schau auf den Strahl, erst dann auf den Boss.", h = "Der Tank verliert schnell Leben. Lauf trotzdem mit dem Strahl mit." },
      { nr = 246016, name = "Arcanic Enigma", stufe = "30", ohne = true, pos = "", kampf = {  }, beute = "273045:1503,273044:400,273043:400", a = "Besiegt erst die zwei Trugbilder. Er verwandelt einen von euch.", t = "Halte auch die Trugbilder fest.", s = "Unterbrich die Trugbilder und besiege sie zuerst.", h = "Verwandelte kannst du befreien, wenn du Magie bannen kannst." },
      { nr = 246017, name = "Instabile Schildwache", stufe = "31", pos = "", kampf = { 3302 }, beute = "273046:71,273047:1100,273048:3", a = "Betäubt ihn, wenn ihr könnt. Aus der Ferne weit weg bleiben.", t = "Dreh ihn von der Gruppe weg.", s = "Aus der Ferne: mehr als 25 Meter Abstand. Nah dran: hinter ihm stehen.", h = "Halte mehr als 25 Meter Abstand." },
      { nr = 246003, name = "Teufelsurtum", stufe = "32", pos = "", kampf = { 3299 }, beute = "273037:1031,273039:400,273038:1100", a = "Er kommt erst, wenn ihr mit Grindle Firespark sprecht. Geht sofort aus grünen Pfützen.", t = "Zieh ihn von den grünen Pfützen weg.", s = "Seine Wurzeln halten dich fest. Steh nicht in grünen Pfützen.", h = "Wer in einer Pfütze festhängt, braucht dich zuerst." },
      { nr = 246008, name = "Manaschlinger", stufe = "31", pos = "", kampf = { 3300 }, beute = "273041:1100,273040:1493,273042:3", a = "Räumt erst den Raum leer. Er frisst euch das Mana weg.", t = "Halte ihn weit weg von allen, die zaubern.", s = "Nutze dein Mana, bevor er es frisst.", h = "Er nimmt dir Mana. Halte den Tank früh voll und spare nicht zu lange." },
      { nr = 246020, name = "Schemen des Erzmagiers", stufe = "33", pos = "", kampf = { 3303 }, beute = "273052:1503,273049:1503,273051:400", a = "Startet den Kampf bei Erzmagierin Modela. Bei der Explosion mehr als 20 Meter weg laufen.", t = "Fällt eine Kugel, zieh ihn von der Stelle weg.", s = "Hat er kein Mana mehr, verwandelt er euch alle. Besiegt ihn vorher.", h = "Vor der Explosion weglaufen, danach alle heilen." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "92456|A|0|0|0|24|33||0|0|0|1453|31.5|62.6|Shylamiir|Eine grüne Probe",
      "92457|A|0|0|0|24|33|92432|0|0|0|1421|68.6|45.1|Abbild der Erzmagierin Modera|Verhungernder Arkaner",
      "92458|A|0|0|0|24|33|92432|0|0|0|1421|68.6|45.1|Abbild der Erzmagierin Modera|Das Herz der Störung",
      "92489|A|0|0|0|24|33||0|0|0|1453|48.7|87.6|Zaubermeister Andromath|Überwältigende Macht",
      "96984|H|0|0|0|24|33|92434|0|0|0|1421|68.6|45.1|Abbild der Erzmagierin Modera|Das Herz der Störung",
      "96986|H|0|0|0|24|33||0|0|0|1424|62.6|20.6|Melisara|Der Grabritter",
      "96987|H|0|0|0|24|33||0|1|0|0|0|0|Rexxie Copperclutch|Opportunistische Bildung",
      "96988|H|0|0|0|24|33||0|0|0|1458|46.6|74.1|Doktor Martin Felben|Quelle der Macht",
    } } end },
  { name = "Scharlachrotes Kloster: Friedhof", ort = "Das Scharlachrote Kloster", fluegel = "Friedhof", raeume = "Kammer der Buße;Unglückselige;Ehrengrabmal;Chamber of Atonement;Forlorn Cloister;Honor's Tomb", wesen = "3981,3983,4283,4293,4306,4308,4543,6426,6427,6547", ebenen = { 1 }, spiel = "Scharlachrotes Kloster", instanz = 189, von = 30, bis = 38, ab = 21, leute = 5, dauer = "15 bis 25 Minuten", karte = "ScarletMonastery", etagen = { "Friedhof" },
    mehr = function() return { tipps = { "Fast tote Gegner laufen weg und holen Hilfe. Besiegt sie schnell.", "Scharlachrote Wahrsager schläfern euch ein, zuerst besiegen." },
    bosse = {
      { nr = 3983, name = "Befrager Vishas", stufe = "32", pos = "1,71.5,58.9", kampf = { 444 }, beute = "7682:1501,7683:1101,274290:67", a = "Räumt vorher die Gruppen rundherum. Besiegt erst seine Begleiter.", t = "Halte seine Begleiter fest.", s = "Erst die Begleiter, dann er.", h = "Er setzt einen von euch in Brand. Heile den gleich." },
      { nr = 6490, name = "Azshir der Schlaflose", stufe = "33", selten = true, pos = "", kampf = {  }, beute = "7709:400,7708:400,7731:1503", a = "Er ist selten. Er macht euch 4 Sekunden Angst und saugt Leben ab.", t = "Räume vorher rundherum, damit niemand in Gegner läuft.", s = "Besiegt ihn schnell. Nach einer Minute verflucht er euch.", h = "Halte alle voll, bevor die Angst kommt." },
      { nr = 6488, name = "Gestürzter Held", stufe = "33", selten = true, pos = "", kampf = {  }, beute = "7691:400,7690:1100,7689:7", a = "Er ist selten. Er trifft mit einem Schlag mehrere vor sich.", t = "Stell dich allein vor ihn und dreh ihn von der Gruppe weg.", s = "Steh hinter ihm, nie neben dem Tank.", h = "Vor allem der Tank braucht dich." },
      { nr = 6489, name = "Eisenrücken", stufe = "33", selten = true, pos = "", kampf = {  }, beute = "7688:3,7687:1115,7686:1503", a = "Er ist selten. Um ihn herum ist eine Giftwolke.", t = "Du stehst im Gift. Nimm einen Schutz dafür.", s = "Aus der Ferne weit weg bleiben. Wer Flüche entfernen kann, tut das.", h = "Bleib weit weg vom Gift. Heile die, die nah dran sind." },
      { nr = 4543, name = "Blutmagier Thalnos", stufe = "34", pos = "1,24.4,50.8", kampf = { 2779 }, beute = "7685:1503,7684:400,274291:3", a = "Geht sofort aus dem Feuer am Boden.", t = "Zieh ihn aus dem Feuer heraus.", s = "Unterbrich seinen Schattenblitz. Aus der Ferne weit weg bleiben.", h = "Bleib weit weg, dann trifft dich seine Feuerwelle nicht." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1051|H|0|0|0|25|33||1|1|0|0|0|0|Vorrel Sengutz|Vorrels Rache",
      "1113|H|0|0|0|30|33|1109|1|0|0|1458|48.8|69.3|Apothekermeister Faranell|Herzen des Eifers",
      "78699|N|8|0|0|25|35|78676|0|0|0|1421|47.1|71|Toter Briefkasten|Das Auge von Bhossca",
    } } end },
  { name = "Scharlachrotes Kloster: Bibliothek", ort = "Das Scharlachrote Kloster", fluegel = "Bibliothek", raeume = "Kreuzgang des Jägers;Galerie der Schätze;Athenaeum;Huntsman's Cloister;Gallery of Treasures", wesen = "3974,4287,4288,4291,4296,4304,6487", ebenen = { 2 }, spiel = "Scharlachrotes Kloster", instanz = 189, von = 33, bis = 41, ab = 21, leute = 5, dauer = "20 bis 30 Minuten", karte = "ScarletMonastery", etagen = { "Bibliothek" },
    mehr = function() return { tipps = { "Fast tote Gegner laufen weg und holen Hilfe. Besiegt sie schnell.", "In der Truhe hinter Doan liegt der Schlüssel für Waffenkammer und Kathedrale." },
    bosse = {
      { nr = 3974, name = "Hundemeister Loksey", stufe = "34", pos = "1,30.8,87.8", kampf = { 446 }, beute = "7756:1100,3456:1503,7710:1493,274292:13", a = "Er hat drei Hunde dabei. Besiegt sie zuerst.", t = "Sammle gleich alle drei Hunde ein.", s = "Erst die Hunde, dann er.", h = "Er macht sich schneller und stärker. Halte den Tank gut voll." },
      { nr = 6487, name = "Arkanist Doan", stufe = "37", pos = "1,83.2,74.5", kampf = { 447 }, beute = "7714:1501,7713:1493,274293:13,7712:400,7711:400,274294:400", a = "Kündigt er die Explosion an, lauft alle sofort weg, am besten hinter eine Säule oder den Türrahmen.", t = "Lauf bei der Explosion auch weg.", s = "In seiner Blase ist er 8 Sekunden unverwundbar. Dann nicht zaubern, sondern weglaufen.", h = "Er lässt dich 10 Sekunden verstummen. Halte alle vorher voll." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1048|H|0|0|0|33|42||1|0|0|1458|56.2|92.2|Varimathras|In das Scharlachrote Kloster",
      "1049|H|0|0|0|28|38||1|0|0|1456|34.4|46.9|Sage Truthseeker|Kompendium der Gefallenen",
      "1050|A|0|0|0|28|38||1|0|0|1455|75|12.5|Bilbliothekarin Mae Paledust|Mythologie der Titanen",
      "1053|A|0|0|0|34|40|1052|1|0|0|1424|51.5|58.4|Raleigh der Andächtige|Im Namen des Lichts",
      "1113|H|0|0|0|30|33|1109|1|0|0|1458|48.8|69.3|Apothekermeister Faranell|Herzen des Eifers",
      "1160|H|0|0|0|25|36|1159|1|0|0|1458|57.8|65.4|Parqual Fintallas|Test der Lehre",
      "1394|H|0|0|0|25|36|6628|1|0|0|1458|57.8|65.4|Parqual Fintallas|Letzte Überfahrt",
      "1951|N|128|0|0|30|40|1950|1|0|0|1441|78.3|75.7|Magus Tirth|Rituale der Macht",
      "78699|N|8|0|0|25|35|78676|0|0|0|1421|47.1|71|Toter Briefkasten|Das Auge von Bhossca",
      "96800|A|0|0|0|30|38||0|0|0|1416|9.5|62.2|Magus Olvek|Überfällig",
    } } end },
  { name = "Scharlachrotes Kloster: Waffenkammer", ort = "Das Scharlachrote Kloster", fluegel = "Waffenkammer", raeume = "Ausbildungsgelände;Waffenkammer;Halle der Helden;Training Grounds;Armory;Hall of Champions", wesen = "3975,4286,4289,4290,4292,4297", ebenen = { 3 }, spiel = "Scharlachrotes Kloster", instanz = 189, von = 36, bis = 44, ab = 21, leute = 5, dauer = "20 bis 30 Minuten", karte = "ScarletMonastery", etagen = { "Waffenkammer" },
    mehr = function() return { tipps = { "Ihr braucht den Schlüssel aus der Bibliothek.", "Scharlachrote Beschützer zuerst besiegen.", "Fast tote Gegner laufen weg und holen Hilfe. Besiegt sie schnell." },
    vorher = { { nr = 7146, name = "Der scharlachrote Schlüssel", muss = true, wozu = "Öffnet Waffenkammer und Kathedrale. Einer mit Schlüssel genügt.", schritte = { { "Besiege Arkanist Doan in der Bibliothek und öffne die Truhe hinter ihm.", "1420|82.6|33.8", 7146 } } } },
    bosse = {
      { nr = 3975, name = "Herod", stufe = "40", pos = "1,78.7,10.8", kampf = { 448 }, beute = "7718:3,7719:3,7717:71,10330:3,274295:1503", a = "Dreht er sich mit den Klingen im Kreis, lauft alle weg. Danach stürmen viele schwache Rekruten herein.", t = "Er schlägt vor sich mehrere. Dreh ihn von der Gruppe weg. Danach die Rekruten einsammeln.", s = "Beim Wirbeln weg von ihm. Wer zaubert, steht oben auf der Treppe. Danach Flächenangriffe.", h = "Steh oben auf der Treppe. Nach ihm kommen die Rekruten, bleib beim Tank." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1048|H|0|0|0|33|42||1|0|0|1458|56.2|92.2|Varimathras|In das Scharlachrote Kloster",
      "1053|A|0|0|0|34|40|1052|1|0|0|1424|51.5|58.4|Raleigh der Andächtige|Im Namen des Lichts",
      "1113|H|0|0|0|30|33|1109|1|0|0|1458|48.8|69.3|Apothekermeister Faranell|Herzen des Eifers",
    } } end },
  { name = "Scharlachrotes Kloster: Kathedrale", ort = "Das Scharlachrote Kloster", fluegel = "Kathedrale", raeume = "Kapellengarten;Kapelle der Kreuz;Kapelle des Kreuz;Chapel Gardens;Crusader's Chapel", wesen = "3976,3977,4294,4300,4301,4302,4303,4542", ebenen = { 4 }, spiel = "Scharlachrotes Kloster", instanz = 189, von = 38, bis = 46, ab = 21, leute = 5, dauer = "20 bis 30 Minuten", karte = "ScarletMonastery", etagen = { "Kathedrale" },
    mehr = function() return { tipps = { "Ihr braucht den Schlüssel aus der Bibliothek.", "Räumt die ganze Kirche leer, bevor ihr Mograine angreift." },
    vorher = { { nr = 7146, name = "Der scharlachrote Schlüssel", muss = true, wozu = "Öffnet Waffenkammer und Kathedrale. Einer mit Schlüssel genügt.", schritte = { { "Besiege Arkanist Doan in der Bibliothek und öffne die Truhe hinter ihm.", "1420|82.6|33.8", 7146 } } } },
    bosse = {
      { nr = 4542, name = "Hochinquisitor Fairbanks", stufe = "40", pos = "1,55.4,26.1", kampf = { 449 }, beute = "19507:400,19508:1100,19509:3", a = "Er steht in einem versteckten Nebenraum. Er ist nicht schwer.", t = "Er schläfert ein. Hol ihn dir danach gleich zurück.", s = "Unterbrich seine Heilung. Wer Flüche entfernen kann, tut das.", h = "Schläft jemand, wecke ihn, wenn du Magie bannen kannst." },
      { nr = 3976, name = "Scharlachroter Kommandant Mograine", stufe = "42", pos = "1,48.9,27.6", kampf = { 450 }, beute = "7726:67,7724:3,7723:1091,10330:3", a = "Ist er besiegt, kommt Whitemane und holt ihn zurück ins Leben. Ruht euch nicht aus.", t = "Er betäubt dich lange. Bau vorher viel Vorsprung auf.", s = "Hat er seinen Schild, 10 Sekunden nicht angreifen.", h = "Der Tank ist lange betäubt. Halte ihn vorher voll." },
      { nr = 3977, name = "Hochinquisitor Whitemane", stufe = "42", pos = "1,49,16.9", kampf = { 450 }, beute = "7722:1503,7720:400,7721:1115", a = "Sie schläfert euch alle für 10 Sekunden ein und holt Mograine zurück. Besiegt dann zuerst sie.", t = "Nach dem Schlaf beide sofort wieder einsammeln.", s = "Unterbrich ihre Heilung. Erst Whitemane, dann Mograine.", h = "Heb dir Mana auf, nach ihr steht Mograine noch einmal auf." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1048|H|0|0|0|33|42||1|0|0|1458|56.2|92.2|Varimathras|In das Scharlachrote Kloster",
      "1053|A|0|0|0|34|40|1052|1|0|0|1424|51.5|58.4|Raleigh der Andächtige|Im Namen des Lichts",
      "1113|H|0|0|0|30|33|1109|1|0|0|1458|48.8|69.3|Apothekermeister Faranell|Herzen des Eifers",
      "79946|A|2|0|0|35|40|79945|0|0|0|1453|48.5|49.1|Katharina die Reine|Ein Bruder in Not",
      "79963|A|2|0|0|35|40||0|1|0|0|0|0|Aeonas|Bei der Anmut des Lichts",
      "79970|A|2|0|0|35|40||0|1|0|0|0|0|Aeonas|Aeonas der Verteidigte",
    } } end },
  { name = "Der Kral von Razorfen", ort = "Der Kral von Razorfen", spiel = "Kral von Razorfen", instanz = 47, von = 29, bis = 38, ab = 25, leute = 5, dauer = "20 bis 30 Minuten", karte = "RazorfenKraul", etagen = { "Der ganze Kral" },
    mehr = function() return { tipps = { "Fledermäuse nehmen euch 10 Sekunden die Zauber. Wer zaubert, bleibt 10 Meter weg.", "Bodenrüttler zuerst besiegen." },
    bosse = {
      { nr = 6168, name = "Roogug", stufe = "28", pos = "1,44.9,56", kampf = { 2773 }, beute = "274155:1100,274149:1503,274152:1503", a = "Besiegt erst seinen Erdgeist, dann ihn.", t = "Halte auch den Erdgeist fest.", s = "Erst der Erdgeist, dann der Boss.", h = "Zwei Gegner schlagen auf den Tank. Heile früh." },
      { nr = 4428, name = "Todessprecher Jargba", stufe = "30", pos = "1,87.9,41.4", kampf = { 2775 }, beute = "2816:1115,6685:400,6682:400", a = "Er übernimmt einen von euch. Nicht töten, es hört von selbst auf.", t = "Übernimmt er dich, warten die anderen kurz.", s = "Erst seine Begleiter. Keine Flächenangriffe, wenn einer von euch übernommen ist.", h = "Der Übernommene greift euch an. Halte alle voll." },
      { nr = 4424, name = "Aggem Dornfluch", stufe = "30", pos = "1,80.8,54.5", kampf = { 2774 }, beute = "6681:1501,274158:1493,274159:1100", a = "Er ruft Ebergeister und heilt sich.", t = "Sammle die Ebergeister gleich ein.", s = "Unterbrich seine Heilung.", h = "Die Ebergeister laufen gern zu dir. Bleib beim Tank." },
      { nr = 4420, name = "Oberanführer Rammhauer", stufe = "32", pos = "1,56.9,29.8", kampf = { 2776 }, beute = "6687:71,6686:3,274161:3", a = "Er schlägt hart zu und hat zwei Begleiter. Haltet die Begleiter fest, wenn ihr könnt.", t = "Du bekommst viel Schaden. Nutze deinen Schutz früh.", s = "Setze einen Begleiter außer Gefecht, wenn deine Klasse das kann.", h = "Der Tank braucht hier fast alle Heilung." },
      { nr = 4422, name = "Agathelos der Tobende", stufe = "33", pos = "1,11.2,72.4", kampf = { 2777 }, beute = "6691:1501,6690:1100,274160:13", a = "Der Eber stürmt los und wird am Ende wütend.", t = "Zum Ende hin schlägt er viel härter. Heb dir deinen Schutz dafür auf.", s = "Kurz vor Schluss mit aller Kraft drauf.", h = "Am Ende braucht der Tank sehr viel Heilung. Spare Mana dafür." },
      { nr = 4425, name = "Blinder Jäger", stufe = "32", selten = true, pos = "", kampf = {  }, beute = "6695:1503,6697:400,6696:13", a = "Er ist selten. Er nimmt euch die Zauber und betäubt 2 Sekunden.", t = "Halte ihn weg von allen, die zaubern.", s = "Bleib auf Abstand, wenn du zauberst.", h = "Bleib auf Abstand, sonst kannst du nicht heilen." },
      { nr = 4842, name = "Erdenrufer Halmgar", stufe = "32", selten = true, pos = "", kampf = {  }, beute = "6689:1493,6688:1100", a = "Er ist selten. Sein Totem macht euch langsam.", t = "Halte seinen Erdgeist bei dir.", s = "Greif Halmgar an, der Erdgeist bleibt beim Tank.", h = "Der Erdgeist schlägt auf den Tank. Heile ihn." },
      { nr = 4421, name = "Charlga Razorflank", stufe = "33", pos = "1,26.4,32.4", kampf = { 2778 }, beute = "6693:1503,6694:67,6692:79", a = "Lockt sie von ihrer Hütte herunter. Ihr Blitz springt auf drei von euch, steht weit auseinander.", t = "Zieh sie nach unten, dort ist mehr Platz.", s = "Unterbrich ihre Heilung. Ist sie kurz geschützt, warte 2 Sekunden.", h = "Der Blitz trifft drei auf einmal. Schau auf die ganze Gruppe." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1101|A|0|0|0|29|34|1100|1|0|0|1444|89.6|46.6|Falfindel Waywarder|Die Greisin des Krals",
      "1102|H|0|0|0|29|34||1|0|0|1456|36|59.9|Auld Stonespire|Ein schreckliches Schicksal",
      "1109|H|0|0|0|30|33||1|0|0|1458|48.8|69.3|Apothekermeister Faranell|Go, Go, Guano!",
      "1142|A|0|0|0|25|30||1|1|0|0|0|0|Heralath Fallowbrook|Die Sterblichkeit schwindet",
      "1144|N|0|0|0|23|30||0|1|0|0|0|0|Willix der Importeur|Willix der Importeur",
      "1221|N|0|0|0|20|26||0|0|0|1413|62.4|37.6|Mebok Mizzyrix|Blaulaubknollen",
      "1701|A|1|0|0|20|28|1702|0|0|0|1453|64.6|37.2|Furen Longbeard|Feuergehärteter Panzer",
      "1782|A|1|0|0|20|28|1701|1|0|0|1453|64.6|37.2|Furen Longbeard|Furens Rüstung",
      "1838|H|1|0|0|20|30|1824|0|0|0|1413|57.2|30.3|Thun'grim Firegaze|Brutale Rüstung",
      "1848|H|1|0|0|20|30|1838|1|0|0|1413|57.2|30.3|Thun'grim Firegaze|Brutale Halsberge",
      "6522|H|0|0|0|28|36||0|2|0|0|0|0|Kleine Rolle|Eine unheilige Allianz",
      "79442|H|64|0|0|30|40|79366,96135|0|0|0|1441|46.1|51.7|Rau Cliffrunner|Die Waffen des Sturmgewitters",
      "96016|A|64|0|0|30|40|79366,96135|0|0|0|1417|59.8|27.6|Veyric Thunderhame|Die Waffen des Sturmgewitters",
      "96264|A|64|0|0|30|33|94789|0|0|0|1417|59.8|27.6|Veyric Thunderhame|Elementare Hilfe",
    } } end },
  { name = "Die Versunkene Stadt", ort = "Die Versunkene Stadt", platz = "1434|21|28", instanz = 2970, von = 35, bis = 42, ab = 0, leute = 5, dauer = "30 bis 40 Minuten", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Nehmt etwas gegen Luftnot mit, zum Beispiel einen Hexenmeister oder Schamanen.", "Unterbrecht die Totenbeschwörer." },
    bosse = {
      { nr = 258905, name = "Zul'Alai", stufe = "37", pos = "", kampf = { 3474 }, beute = "274599:1100,274598:79,274600:3", a = "Er betäubt alle in seiner Nähe 3 Sekunden. Lauft kurz weg, wenn er ausholt.", t = "Hat er nur noch wenig Leben, schlägt er schneller. Heb dir deinen Schutz auf.", s = "Lauf aus seiner Nähe, bevor er betäubt.", h = "Bleib weit weg, dann kannst du immer heilen." },
      { nr = 258924, name = "Var'Taka", stufe = "38", pos = "", kampf = { 3475 }, beute = "274602:1100,274601:1031,274613:1503", a = "Besiegt erst die zwei Priesterinnen. Klickt danach die leuchtende Perle an.", t = "Dreh ihn von der Gruppe weg.", s = "Erst die Priesterinnen, sie sind schneller besiegt.", h = "Seine Harpune zieht dich zu ihm. Lauf gleich wieder weg." },
      { nr = 263886, name = "Urtümlicher Elementar", stufe = "38", pos = "", kampf = { 3511 }, beute = "274612:1503,274611:400,274615:1503", a = "Es ist unter Wasser in den tiefen Archiven. Es kommt, wenn ihr die Opfergaben dort besiegt.", t = "Hol Luft, bevor es losgeht.", s = "Unterbrich seine Wasserblitze.", h = "Behalte die Luft aller im Auge, auch deine." },
      { nr = 260042, name = "Captain Dreadrise", stufe = "38", pos = "", kampf = { 3476 }, beute = "274604:13,274605:400,274603:399", a = "Er sperrt einen von euch in eine Blase. Schlagt sie schnell kaputt. Klickt danach die Perle an.", t = "Halte ihn weiter fest, auch wenn andere an der Blase sind.", s = "Zuerst die Blase, dann der Boss. Unterbrich seine Wasserblitze.", h = "Bist du in der Blase, müssen die anderen schnell helfen." },
      { nr = 260202, name = "Deathless Marrow", stufe = "39", pos = "", kampf = { 3478 }, beute = "274606:1493,274614:1503,274607:3", a = "Besiegt erst seine Wachen, dann ihn.", t = "Halte alle Wachen bei dir.", s = "Betäube die Wachen und besiege sie zuerst.", h = "Solange die Wachen leben, braucht der Tank viel Heilung." },
      { nr = 264172, name = "Umbra", stufe = "38", selten = true, pos = "", kampf = {  }, beute = "286662:400,286658:3", a = "Umbra ist selten und hat fünf oder sechs Begleiter dabei.", t = "Sammle zuerst alle Begleiter ein.", s = "Erst die Begleiter, am besten mit Flächenangriffen.", h = "Umbra lässt euch bluten. Halte alle gut voll." },
      { nr = 264177, name = "Gill", stufe = "38", selten = true, pos = "", kampf = {  }, beute = "286646:1503,286649:1501", a = "Er ist selten und wirft mit Dynamit. Lauft davon weg." },
      { nr = 260468, name = "'Pyromancer' Braxton", stufe = "38", selten = true, pos = "", kampf = {  }, beute = "286650:1115,286651:1503", a = "Er ist selten und betäubt einen von euch 2 Sekunden." },
      { nr = 260274, name = "Min'loth die Schlange", stufe = "40", pos = "", kampf = { 3479 }, beute = "274610:1100,274608:67,274609:3", a = "Der Kampf hat zwei Teile. Er vergiftet euch und macht euch Angst.", t = "Räume vorher rundherum, damit niemand in Gegner läuft.", s = "Heb dir deine stärksten Angriffe für den zweiten Teil auf.", h = "Entferne sein Gift, wenn du das kannst." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "95262|A|0|0|0|48|53|95198|0|0|0|1445|63.5|42.3|Sully McCleary|Das geheime Gefängnis",
      "95775|H|0|0|0|30|40|95770|0|0|0|1434|32.3|27.7|Kin'weelay|Die Versunkene Stadt",
      "95776|H|0|0|0|30|38|a,95770,95773|0|0|0|1434|32.2|28.9|Kommandant Aggro'gosh|...ist eine gute Laugenschuppe",
      "95787|A|0|0|0|30|40|95786|0|0|0|1424|50.6|57.1|Meister der Lehren Dibbs|Zwei mit Wasser einnehmen",
      "95788|A|0|0|0|30|40|95786|0|0|0|1424|50.6|57.1|Meister der Lehren Dibbs|Die Magie der Versunkenen Stadt",
      "95789|N|0|0|0|34|40||0|0|0|1434|26.9|77.2|Krazek|Zwielichtige Salzseher",
      "95791|N|0|0|0|34|40||0|0|0|1434|26.9|77.2|Krazek|Der Kapitän der Salzseher",
      "95798|A|0|0|0|30|40|95788|0|0|0|1424|50.6|57.1|Meister der Lehren Dibbs|Das Netz der Magie",
      "95799|A|0|0|0|30|40|95787|0|0|0|1424|50.6|57.1|Meister der Lehren Dibbs|Bericht für die Forscherliga",
      "96078|H|0|0|0|30|40|95775|0|0|0|1434|32.3|27.7|Kin'weelay|Eine Geschichte am Feuer",
      "96335|N|0|0|0|48|53||0|1|0|0|0|0|Mason Connery|Der Mann in Eisenketten",
      "96337|N|0|0|0|48|53|96335|0|1|0|0|0|0|Mason Connery|Wertvoller als Gold",
      "96774|H|0|0|0|30|40||0|0|0|1412|32.5|20.7|Mazu'kon|Uralter Götze der Gurubashi",
      "97130|A|0|0|0|34|40||0|0|0|1416|15.4|74.1|Erzmagier Timear|Uralte Geheimnisse der Gurubashi",
    } } end },
  { name = "Die Hügel von Razorfen", ort = "Die Hügel von Razorfen", spiel = "Hügel von Razorfen", instanz = 129, von = 37, bis = 46, ab = 35, leute = 5, dauer = "20 bis 30 Minuten", karte = "RazorfenDowns", etagen = { "Alle Hügel" },
    mehr = function() return { tipps = { "Totenbeschwörer und Beschwörer zuerst besiegen, sie rufen immer neue Gegner." },
    bosse = {
      { nr = 7355, name = "Tuten'kash", stufe = "40", pos = "1,59.7,27.5", kampf = { 2780 }, beute = "10776:400,10775:3,10777:1100", a = "Schlagt den Gong. Erst kommen zwei Wellen Gegner, dann die große Spinne.", t = "Dreh sie von der Gruppe weg, ihr Netz fliegt nach vorn.", s = "Steh hinter ihr. Wer Flüche entfernen kann, tut das.", h = "Entferne ihr Gift oder heile dagegen an." },
      { nr = 7357, name = "Mordresh Feuerauge", stufe = "39", pos = "1,85.8,45.7", kampf = { 2782 }, beute = "10770:1503,10769:1503,10771:400", a = "Besiegt erst die Skelette um ihn herum.", t = "Sammle zuerst die Skelette ein.", s = "Kämpfst du nah dran, trifft dich seine Feuerwelle. Aus der Ferne weit weg bleiben.", h = "Bleib weit weg. Die nah dran brauchen Heilung nach der Feuerwelle." },
      { nr = 8567, name = "Nimmersatt", stufe = "40", pos = "1,38.5,45.2", kampf = { 2784 }, beute = "10772:79,10774:1100,274385:1503", a = "Um ihn herum ist eine Wolke, die krank macht. Am Ende wird er wütend.", t = "Zum Ende hin schlägt er härter. Heb dir deinen Schutz auf.", s = "Aus der Ferne bleibst du von der Wolke weg.", h = "Wer nah dran steht, verliert ständig Leben. Am Ende braucht der Tank viel." },
      { nr = 7354, name = "Struppmähne", stufe = "40", selten = true, pos = "1,52.9,67.2", kampf = { 2783 }, beute = "10758:7,10767:67,10768:3", a = "Er ist selten. Er übernimmt einen von euch für 10 Sekunden. Nicht töten!", t = "Übernimmt er dich, warten die anderen kurz.", s = "Unterbrich seine Heilung.", h = "Der Übernommene greift euch an. Halte alle voll." },
      { nr = 7356, name = "Plaguemaw der Faulende", stufe = "40", pos = "", kampf = { 2781 }, beute = "10760:1100,10766:400,274380:400", a = "Er kommt nur, wenn ihr Belnistrasz bei seiner Quest helft. Macht die Quest zusammen.", t = "Sammle jede Welle gleich ein.", s = "Ruht euch zwischen den Wellen kurz aus.", h = "Er frisst Mana und macht krank. Trinke zwischen den Wellen." },
      { nr = 7358, name = "Amnennar der Kältebringer", stufe = "41", pos = "1,45,59.1", kampf = { 2785 }, beute = "10762:400,10763:3,10764:3,10765:1100,10761:1501,274381:1493", a = "Er ruft zweimal drei Frostgeister. Besiegt sie immer zuerst.", t = "Er stößt dich weg. Stell dich mit dem Rücken an eine Wand.", s = "Erst die Frostgeister. Aus der Ferne weit weg bleiben, er friert Nahe fest.", h = "Bleib weit weg, dann friert er dich nicht fest." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "3341|H|0|0|0|37|42||1|0|0|1458|74|33.3|Andrew Brownell|Das Ende bringen",
      "3523|N|0|0|0|32|37||0|1|0|0|0|0|Belnistrasz|Geißel der Niederungen",
      "3525|N|0|0|0|32|37|3523|0|1|0|0|0|0|Belnistrasz|Ausschalten des Götzen",
      "3636|A|0|0|0|39|42||0|0|0|1453|50.3|45.5|Erzbischof Benedictus|Das Licht bringen",
      "6521|H|0|0|0|28|36|6522|1|0|0|1458|56.2|92.2|Varimathras|Eine unheilige Allianz",
      "6522|H|0|0|0|28|36||0|2|0|0|0|0|Kleine Rolle|Eine unheilige Allianz",
      "6626|N|0|0|0|28|35||1|0|0|1413|49|94.9|Myriam Moonsinger|Ein Hort des Bösen",
      "93604|N|0|0|0|35|45|93601|0|0|0|0|0|0|Kog'thug der Tapfere|Agamaggans Blut",
      "96773|A|0|0|0|34|41||0|0|0|1416|15.3|73.9|Erzmagier Lan'dalock|Das Auge des Kältebringers",
      "97196|H|0|0|0|34|41||0|0|0|1412|34.6|23|Sutara Plainstalker|Das Auge des Kältebringers",
    } } end },
  { name = "Ragefireabgrund", ort = "Ragefireabgrund", instanz = 389, von = 13, bis = 18, ab = 0, leute = 5, dauer = "", karte = "Ragefire", etagen = { "Der ganze Abgrund" },
    mehr = function() return { tipps = { "Der Eingang liegt in Orgrimmar.", "Schamanen heilen ihre Freunde, unterbrecht sie.", "Klingenkämpfer mit Schild betäuben den Tank. Nie viele auf einmal." },
    bosse = {
      { nr = 11517, name = "Flintauge", stufe = "16", pos = "1,56.1,38", kampf = { 2732 }, beute = "272999:13,272996:1115,272998:1101", a = "Räumt erst die Troggs rundherum weg, sonst werden es zu viele.", t = "Dreh ihn von der Gruppe weg, sein Schlag trifft mehrere.", s = "Steh hinter ihm." },
      { nr = 11520, name = "Taragaman der Hungerleider", stufe = "16", pos = "1,41,57.7", kampf = { 2733 }, beute = "14149:400,14148:400,14145:399", a = "Er steht auf einer Insel in der Lava. Seine Feuerwelle trifft alle, die nah dran sind.", t = "Kämpfe in der Mitte. Sein Schlag wirft dich hoch, am Rand landest du in der Lava.", s = "Aus der Ferne trifft dich die Feuerwelle nicht.", h = "Wer nah dran steht, braucht nach der Feuerwelle Heilung." },
      { nr = 11518, name = "Jergosh der Herbeirufer", stufe = "16", pos = "1,33,84.5", kampf = { 2734 }, beute = "14150:400,14147:3,14151:1501", a = "Besiegt zuerst ihn, danach seine zwei Helfer. Er ist der Stärkste der drei.", t = "Halte alle drei fest.", s = "Alle zuerst auf den Boss.", h = "Er setzt einen von euch in Brand." },
      { nr = 11519, name = "Bazzalan", stufe = "16", pos = "1,41.5,86.2", kampf = { 2735 }, beute = "273003:1501,273007:1100,273005:1503", a = "Besiegt zuerst ihn, danach seine zwei Helfer.", t = "Er vergiftet dich.", s = "Alle zuerst auf den Boss.", h = "Achte auf das Gift beim Tank." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "5722|H|0|0|0|9|16||1|0|0|1456|70.1|29.5|Rahauro|Die Suche nach dem verloren gegangenen Ranzen",
      "5723|H|0|0|0|9|15||1|0|0|1456|70.1|29.5|Rahauro|Die Kraft des Feindes wird auf die Probe gestellt",
      "5724|H|0|0|0|9|16|5722|0|1|0|0|0|0|Maur Grimmtotem|Wiederbeschaffung des verloren gegangenen Ranzens",
      "5725|H|0|0|0|9|16||1|0|0|1458|56.2|92.2|Varimathras|Die Macht der Zerstörung...",
      "5728|H|0|0|0|9|16|5727|1|0|0|1454|31.7|37.8|Thrall|Verborgene Feinde",
      "5761|H|0|0|0|9|16||1|0|0|1454|49.5|50.6|Neeru Fireblade|Vernichtung der Bestie",
    } } end },
  { name = "Die Halle der Thanen", ort = "Die Halle der Thanen", platz = "1455|27.63|47.83", instanz = 3065, von = 13, bis = 20, ab = 0, leute = 5, dauer = "", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Der Eingang liegt unter dem Hohen Sitz in Ironforge.", "Dunkeleisenzwerge werfen Bomben. Lauft aus dem markierten Kreis.", "Kleine Steingolems sind schnell und schlagen hart." },
    bosse = {
      { nr = 261306, name = "Faldrim Anvilmar", stufe = "16", pos = "", kampf = { 3493 }, beute = "270227:1503,271096:400,271097:1503", a = "Er läuft bei den untoten Zwergen herum. Macht erst Platz um sein Grab, dann greift ihn an." },
      { nr = 261316, name = "Infurnus", stufe = "16", pos = "", kampf = { 3495 }, beute = "270230:3,270231:1100,271095:1501", a = "Bei ihm läuft ein Beschwörer. Besiegt den zuerst.", t = "Zieh ihn von der Gruppe weg, seine Feuerwelle trifft alle in der Nähe.", s = "Erst der Beschwörer, dann der Boss." },
      { nr = 261311, name = "Plünderung", stufe = "16", pos = "", kampf = { 3494 }, beute = "270228:1493,271098:3,270229:3", a = "Räumt erst den Gang leer. Er stößt euch weg, sonst fliegt ihr in andere Gegner.", t = "Zieh ihn in eine Ecke, weg von anderen Gegnern.", s = "Stell dich so hin, dass hinter dir keine Gegner stehen.", h = "Stell dich so hin, dass hinter dir keine Gegner stehen." },
      { nr = 261319, name = "Durgen Dirgehammer", stufe = "16", pos = "", kampf = { 3496 }, beute = "270256:79,270260:1100,270261:400", a = "Er macht euch 8 Sekunden Angst. Räumt vorher alles rundherum weg. Erst er, dann die zwei Golems.", t = "Er lässt dich stark bluten, dazu schlagen zwei Golems.", s = "Alle auf den Boss, die Golems danach.", h = "Der Tank braucht hier sehr viel Heilung." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "96393|A|0|0|0|9|16|96391|0|0|0|1426|64.9|58.5|Erdseher Farsen|Eindringlinge in der Altstadt von Ironforge",
      "96394|A|0|0|0|10|15||0|0|0|1455|33|48.2|Afadra Dunwall|Die rastlosen Toten",
      "96395|N|0|0|0|10|15||0|1|0|0|0|0|Ghostly Attendant|Ein uralter Groll",
      "96403|A|0|0|0|10|15||0|0|0|1455|32.2|44.5|Thom Filch|Wichtige Erbstücke",
      "98423|A|0|0|0|9|16||0|2|0|0|0|0|Treaty of Understanding|Das Abkommen des Einvernehmens",
    } } end },
  { name = "Ruinen von Lordaeron", ort = "Ruinen von Lordaeron", platz = "1458|72.48|11.33", instanz = 2999, von = 15, bis = 22, ab = 0, leute = 5, dauer = "", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Der Eingang liegt in den Ruinen über Undercity.", "Spinnen laufen schnell hin und her. Zieht Gegner zu euch zurück.", "Der Fleischgolem stößt euch in andere Gruppen." },
    bosse = {
      { nr = 250483, name = "Welkzahn", stufe = "17", pos = "", kampf = { 3353 }, beute = "271201:3,271202:1100,271203:1493", a = "Die Spinne läuft auf der Straße umher. Räumt den Weg frei. Erst sie, dann ihre zwei Begleiter.", t = "Ihr Gift saugt dir Leben ab." },
      { nr = 250660, name = "Der Baron", stufe = "17", pos = "", kampf = { 3355 }, beute = "271204:1501,271205:3,271206:400", a = "Sein Schlag nimmt dem Tank fast die Hälfte vom Leben und betäubt ihn. Betäubt ihn auch, wenn ihr könnt.", s = "Betäube ihn, wann immer es geht.", h = "Halte den Tank immer fast voll." },
      { nr = 255699, name = "Hauptmann von Lordaeron", stufe = "19", selten = true, pos = "", kampf = { 3408 }, beute = "6641:7,6642:3", a = "Selten und nicht immer da. Besonderheiten habe ich keine gefunden." },
      { nr = 256035, name = "Viktor der Üble", stufe = "19", pos = "", kampf = { 3411 }, beute = "271211:3,271212:1100,271218:399", a = "Klickt den Kamin im Haus an. Erst kommen fünf Wellen Gegner, dann er. Ihr müsst ihn nicht machen.", t = "Sammle ihn sofort ein, wenn er auftaucht.", h = "Zwischen den Wellen ist kaum Pause. Spare Mana." },
      { nr = 250631, name = "Der Verlassene", stufe = "18", pos = "", kampf = { 3357 }, beute = "271207:400,271208:3,271216:1115", a = "Geht auf den Marktplatz, dann bebt die Statue. Erst kommen drei Wellen Gegner, dann er.", t = "Er saugt dir Leben ab. Betäube ihn, sobald er damit anfängt.", s = "Aus der Nähe friert er dich fest. Betäube ihn, wenn er Leben saugt." },
      { nr = 256097, name = "Bjork", stufe = "19", pos = "", kampf = { 3412 }, beute = "271209:3,271210:400,271217:71", a = "Er läuft in der Mitte umher. Greift ihn nur allein an, nie mit den Ghulen zusammen.", s = "Er schützt sich 3 Sekunden vor Zaubern. Dann kurz warten." },
      { nr = 250657, name = "Rath'mael", stufe = "20", pos = "", kampf = { 3354 }, beute = "271213:67,271214:400,271215:1493", a = "Geht sofort aus dem Feuer am Boden.", s = "Betäube ihn, dann kann er nicht zaubern." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "92401|H|0|0|0|15|22||0|0|0|1421|44.5|43|Tabitha Heartweaver|Eine verängstigte Bitte",
      "92415|A|0|0|0|15|22||0|2|0|0|0|0|Blood-Stained Parchment|Denk daran, ich liebe dich",
      "92421|H|0|0|0|15|22||0|0|0|1458|58.1|89.5|Morbin Lightbane|Die Gerechtigkeit des Lichts",
      "92422|H|0|0|0|15|22|99156|0|0|0|1420|65.2|60.2|Todeswache Kristof|Der Zorn von Rath'mael",
      "95189|A|0|0|0|15|22||0|2|0|0|0|0|Wappen von Lordaeron|Wappen von Lordaeron",
      "95195|A|0|0|0|15|22||0|2|0|0|0|0|Blutverschmiertes Insigne|Blutverschmiertes Insigne",
      "95204|H|0|0|0|15|22||0|2|0|0|0|0|Wappen von Lordaeron|Wappen von Lordaeron",
      "95216|H|0|0|0|15|22|451|0|0|0|1458|46.3|71.9|Theodore Griffs|Die neue Seuche",
      "95250|A|0|0|0|15|21||0|1|0|0|0|0|Hauptmann Truman|Scheußliche Kreaturen",
      "97288|H|0|0|0|15|21||0|2|0|0|0|0|Monströser Kopf|Endlose Qual",
      "97289|H|0|0|0|15|21|97288|0|0|0|1458|48.8|69.3|Apothekermeister Faranell|Endlose Qual",
      "97291|H|0|0|0|15|21|97290|0|0|0|1458|48.8|69.3|Apothekermeister Faranell|Endlose Qual",
      "97292|H|0|0|0|15|21|97291|0|0|0|1458|48.8|69.3|Apothekermeister Faranell|Endlose Qual",
    } } end },
  { name = "Die Höhlen des Wehklagens", ort = "Die Höhlen des Wehklagens", spiel = "Höhlen des Wehklagens", instanz = 43, von = 15, bis = 24, ab = 0, leute = 5, dauer = "30 bis 40 Minuten", karte = "WailingCaverns", etagen = { "Die ganze Höhle" },
    mehr = function() return { tipps = { "Die Druiden schläfern euch ein, auch den Heiler. Unterbrecht das.", "Viele Gegner vergiften euch.", "Es gibt mehrere Wege, die Reihenfolge ist nicht fest." },
    bosse = {
      { nr = 3671, name = "Lady Anacondra", stufe = "20", pos = "1,30.5,43.2", kampf = { 585 }, beute = "10412:1100,5404:1100,273088:1503", a = "Sie läuft umher. Wartet, bis sie allein ist, und greift sie dann an.", t = "Halte sie weg von anderen Druiden und Raptoren.", s = "Unterbrich ihre Heilung. Wer sie schlägt, bekommt Schaden durch Dornen.", h = "Sie schläfert einen von euch ein, vielleicht dich." },
      { nr = 3669, name = "Lord Kobrahn", stufe = "20", pos = "1,15.6,58.5", kampf = { 586 }, beute = "6460:3,10410:1100,6465:400", a = "Kurz vor dem Ende wird er zur Schlange. Unterbrecht vor allem seinen Schlafzauber.", s = "Unterbrich erst den Schlafzauber, dann die Heilung.", h = "Er kann dich einschläfern. Halte den Tank gut voll." },
      { nr = 3653, name = "Kresh", stufe = "20", pos = "1,25.8,44.6", kampf = { 587 }, beute = "13245:67,6447:67,273084:1503", a = "Eine einfache Schildkröte mit dickem Panzer.", s = "Waffen richten wenig aus. Zauber wirken besser." },
      { nr = 3670, name = "Lord Pythas", stufe = "21", pos = "", kampf = { 588 }, beute = "6472:1115,6473:1100,273089:400", a = "Besiegt erst seine zwei Helfer.", t = "Sein Donner macht dich langsam.", s = "Betäube die Helfer und besiege sie zuerst. Unterbrich den Schlafzauber." },
      { nr = 3674, name = "Skum", stufe = "21", pos = "", kampf = { 589 }, beute = "6449:400,6448:1501,273137:1503", a = "Sein Blitz springt von einem zum anderen. Steht weit auseinander." },
      { nr = 3673, name = "Lord Serpentis", stufe = "21", pos = "1,62.5,53.3", kampf = { 590 }, beute = "6469:13,5970:400,10411:1100,6459:3", a = "Besiegt erst seine zwei Druiden, dann ihn.", s = "Unterbrich Schlafzauber und Heilung." },
      { nr = 5775, name = "Verdan der Ewiglebende", stufe = "21", pos = "1,56.4,47.4", kampf = { 591 }, beute = "6630:67,6631:1493,6629:400", a = "Er schlägt sehr hart und hält euch mit Ranken fest.", t = "Du bekommst viel Schaden. Nutze deinen Schutz.", h = "Heile den Tank ohne Pause." },
      { nr = 5912, name = "Deviatfeendrache", stufe = "20", selten = true, pos = "", kampf = {  }, beute = "5243:400,6632:400", a = "Selten und ungefährlich. Besiegt erst die Druiden daneben." },
      { nr = 3654, name = "Mutanus der Verschlinger", stufe = "22", pos = "1,34.2,15.8", kampf = { 592 }, beute = "6461:400,6627:3,6463:1503", a = "Er kommt erst, wenn alle vier Druidenbosse besiegt sind und ihr den Jünger am Eingang begleitet.", t = "Er betäubt und macht Angst. Hol ihn danach gleich zurück.", s = "Vor ihm kommen zwei Wellen Gegner.", h = "Er schläfert ein und macht Angst. Halte alle vorher voll." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "914|H|0|0|0|11|22|1490|1|0|0|1456|75.7|31.6|Nara Wildmane|Anführer der Giftzähne",
      "959|N|0|0|0|14|18||1|0|0|1413|63.1|37.6|Kranführer Bigglefuzz|Ärger auf den Docks",
      "962|H|0|0|0|14|18||1|0|0|1456|22.8|20.9|Apothekerin Zamah|Schlangenflaum",
      "1486|N|0|0|0|13|17||1|0|0|1413|46|35.7|Nalpak|Deviatbälge",
      "1487|N|0|0|0|15|21||1|0|0|1413|46|35.7|Ebru|Ausrottung der Deviat",
      "1489|H|0|0|0|12|16|880|1|0|0|1413|52.3|31.9|Tonga Runetotem|Hamuul Runetotem",
      "1490|H|0|0|0|12|16|1489|1|0|0|1456|78.6|28.6|Erzdruide Hamuul Runetotem|Nara Wildmane",
      "1491|N|0|0|0|13|18|865|1|0|0|1413|62.4|37.6|Mebok Mizzyrix|Klugheitstränke",
      "6981|N|0|0|0|15|26||0|2|0|0|0|0|Leuchtender Splitter|Der leuchtende Splitter",
    } } end },
  { name = "Die Todesminen", ort = "Die Todesminen", spiel = "Todesminen", instanz = 36, von = 17, bis = 26, ab = 0, leute = 5, dauer = "20 bis 30 Minuten", karte = "TheDeadmines", etagen = { "Mine", "Schmelze, Hafen und Schiff" },
    mehr = function() return { tipps = { "Der Eingang liegt versteckt in Moonbrook in Westfall.", "Hier stehen viele Gegner dicht zusammen. Zieht wenige auf einmal." },
    bosse = {
      { nr = 644, name = "Rhahk'Zor", stufe = "19", pos = "1,38.6,60.9", kampf = { 2741 }, beute = "872:71,5187:1091,273289:400", a = "Der Oger hat zwei Wächter dabei. Man kann ihn auch allein zu sich holen.", t = "Sein Schlag betäubt dich 3 Sekunden.", s = "Verwandle oder betäube einen Wächter." },
      { nr = 3586, name = "Minenarbeiter Johnson", stufe = "19", selten = true, pos = "1,52.7,50.5", kampf = { 3676 }, beute = "5443:67,5444:400", a = "Er ist selten. Besiegt erst ihn, dann die Minenarbeiter.", t = "Er senkt deine Rüstung." },
      { nr = 642, name = "Sneeds Schredder", stufe = "20", ohne = true, pos = "1,50.2,92.4", kampf = {  }, beute = "1937:399,2169:1501,285292:13", a = "Die Maschine macht euch Angst. Räumt vorher den Raum leer. Danach springt Sneed heraus.", t = "Sie macht Angst. Hol sie danach gleich zurück." },
      { nr = 643, name = "Sneed", stufe = "20", pos = "1,48.5,92.4", kampf = { 2742 }, beute = "5194:71,5195:400,273293:3", a = "Er springt aus der kaputten Maschine. Ruht euch nicht zu früh aus.", t = "Er schlägt dir die Waffe aus der Hand." },
      { nr = 1763, name = "Gilnid", stufe = "20", pos = "2,11.9,73.1", kampf = { 2743 }, beute = "1156:1503,5199:1100,273297:1115", a = "Besiegt erst ihn, dann seine Goblins.", s = "Sein flüssiges Metall macht langsam." },
      { nr = 646, name = "Mr. Smite", stufe = "20", pos = "2,56.1,26.5", kampf = { 2745 }, beute = "7230:1091,5192:399,5196:79,284715:1503", a = "Besiegt erst seine zwei Helfer. Er betäubt euch zweimal und holt dann andere Waffen.", t = "Halte beide Helfer fest.", s = "Erst die Helfer, dann der Boss.", h = "Halte alle voll, bevor er euch betäubt." },
      { nr = 647, name = "Captain Greenskin", stufe = "20", pos = "2,63.2,38.9", kampf = { 2744 }, beute = "5201:1493,10403:1100,5200:1031", a = "Er hat drei Begleiter. Erst den Papagei oder das kleine Tier, dann den Kapitän.", t = "Dreh ihn weg, sein Schlag trifft mehrere. Seine Harpune vergiftet dich." },
      { nr = 639, name = "Edwin van Cleef", stufe = "21", pos = "2,60.6,45.9", kampf = { 2747 }, beute = "5193:400,5202:400,10399:1100,5191:399", a = "Zwei Wachen stehen bei ihm. Hat er nur noch halbes Leben, ruft er zwei weitere.", t = "Er schlägt oft doppelt zu. Halte auch die Wachen fest.", s = "Erst die zwei Wachen. Ist er bei halbem Leben betäubt, ruft er keine neuen.", h = "Mit vier Wachen wird es hart. Spare Mana dafür." },
      { nr = 645, name = "Cookie", stufe = "20", pos = "2,66.7,40.5", kampf = { 2746 }, beute = "5198:400,5197:1115,273298:1503", a = "Der Murloc läuft links auf dem Schiff herum. Viele machen ihn ganz zum Schluss.", s = "Er heilt sich selbst, unterbrich das.", h = "Seine Säure schadet dem Tank eine Weile." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "166|A|0|0|0|14|22|155|1|0|0|1436|56.3|47.5|Gryan Stoutmantle|Die Bruderschaft der Defias",
      "167|A|0|0|0|15|20||1|0|0|1453|70.3|40.8|Wilder Thistlenettle|Oh Bruder...",
      "168|A|0|0|0|14|18||1|0|0|1453|70.3|40.8|Wilder Thistlenettle|Die Suche nach Andenken",
      "214|A|0|0|0|14|17|155|1|0|0|1436|56.7|47.4|Späherin Riell|Rote Seidenkopftücher",
      "373|A|0|0|0|16|22||0|2|0|0|0|0|Ein nie abgeschickter Brief|Der nie verschickte Brief",
      "1654|A|2|0|0|20|22|1653|0|0|0|1426|52.5|36.9|Jordan Stilwell|Die Prüfung der Rechtschaffenheit",
      "1806|A|2|0|0|20|22|1654|0|0|0|1426|52.5|36.9|Jordan Stilwell|Die Prüfung der Rechtschaffenheit",
      "2040|A|0|0|0|15|20||1|0|0|1453|62.6|34.1|Shoni die Schtille|Unterirdischer Angriff",
      "92753|A|0|0|0|9|18|92752|0|0|0|1436|52.5|53|Alba Fairmoon|Zerstörung in den Todesminen",
      "95036|H|2|0|0|20|25|95034|0|0|0|1421|43.4|41|Lumina Windsinger|Eine mondgeküsste Klinge",
      "95140|H|2|0|0|20|26|95126|0|0|0|1421|43.4|41|Lumina Windsinger|Feuerauge der Alte",
    } } end },
  { name = "Feste Krol'dok", ort = "Feste Krol'dok", platz = "2548|37.5|39", instanz = 3039, von = 40, bis = 47, ab = 0, leute = 5, dauer = "40 bis 50 Minuten", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Nehmt für eine Quest 12 Eisenbarren und 4 Dickes Leder mit.", "Arbeiter laufen los und holen Hilfe. Haltet sie auf.", "Schamanen machen ihre Freunde schneller, besiegt sie früh." },
    vorher = { { nr = 3575, name = "Für eine Quest im Dungeon", wozu = "Nimm das mit, eine Quest drinnen braucht es.", alle = { { 3575, 12, "Eisenbarren" }, { 4304, 4, "Dickes Leder" } } } },
    bosse = {
      { nr = 258966, name = "Sklavenbrecher Grox", stufe = "42", pos = "", kampf = { 3450 }, beute = "274996:68,274997:68,274995:1115", a = "Er ruft Gefangene zu Hilfe. Räumt vorher einen Platz frei und besiegt neue Gegner schnell.", t = "Er wirft dich um, 2 Sekunden kannst du nichts tun.", s = "Gerufene Gefangene zuerst.", h = "Heile den Tank gut, wenn er am Boden liegt." },
      { nr = 258972, name = "Twilight-Kommandant Zarmok", stufe = "43", pos = "", kampf = { 3452 }, beute = "275000:1503,274998:1501,274999:400", a = "Er läuft umher. Räumt erst seine Leute weg. Zum Ende hin wird er wütend.", t = "Er schlägt sehr hart zu.", s = "Kämpfst du nah dran, trifft dich sein Wirbel.", h = "Der Tank braucht deine ganze Aufmerksamkeit." },
      { nr = 259281, name = "Tierführerin Ashka", stufe = "43", pos = "", kampf = { 3453 }, beute = "275001:7,275002:1032,275003:3", a = "Besiegt erst ihre zwei Tiere, dann sie.", t = "Sie hetzt die Tiere auf andere. Hol sie zurück.", s = "Betäube die Tiere und besiege sie zuerst.", h = "Jagen dich die Tiere, bleib nah beim Tank." },
      { nr = 258964, name = "Nar'gurk", stufe = "44", pos = "", kampf = { 3449 }, beute = "275004:1503,275005:3,275006:3", a = "Er übernimmt einen von euch, bis der nur noch halbes Leben hat. Nicht töten!", s = "Räume vorher einige Helfer weg. Schlag bei Übernommenen nur leicht zu.", h = "Seine Schattenblitze treffen alle." },
      { nr = 264773, name = "Bossman Toof", stufe = "42", ohne = true, pos = "", kampf = {  }, beute = "286430:1115,286429:400,286428:1503", a = "Der Kampf beginnt mit den zwei Wachen an der Brücke. Auf der Brücke kommen immer neue Oger.", t = "Er senkt, wie viel Heilung bei dir ankommt.", s = "Erst seine zwei Schamanen, dann er." },
      { nr = 262716, name = "Kroog", stufe = "41", selten = true, pos = "", kampf = {  }, beute = "279863:1503,279857:1501", a = "Selten und nicht immer da. Besonderheiten habe ich keine gefunden." },
      { nr = 258968, name = "Aufseher Mugg", stufe = "45", pos = "", kampf = { 3451 }, beute = "275009:1503,275007:1101,275008:1101,275010:400", a = "Besiegt erst seine zwei Wachen. Er springt auf einen, der weit weg steht, und stößt alle dort weg.", t = "Er schlägt hart und schnell. Schwäche ihn gleich am Anfang.", s = "Erst die zwei Wachen.", h = "Springt er zu dir, steh nicht dicht bei anderen." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "94968|H|0|0|0|40|45|95278|0|0|0|2548|59.4|45.6|Krom'rosh|Auge von Mugg",
      "94969|A|0|0|0|40|42||0|0|0|0|0|0||Krol'dok No More!",
      "94972|H|0|0|0|39|44|95278|0|0|0|2548|59.5|44|Tran'gul|Twilightfoliant",
      "94973|H|0|0|0|38|41||0|2|0|0|0|0|Abguss von Krol'Dok|Abguss von Krol'Dok",
      "94974|H|0|0|0|38|41|94973|0|0|0|2548|59.9|46|Kreza Darkthorn|Schlüsselzutaten",
      "94975|H|0|0|0|38|42|94768|0|0|0|2548|33.5|37.9|Da'grosh|Ein Symbol der Rache",
      "94980|A|0|0|0|38|41||0|2|0|0|0|0|Abguss von Krol'Dok|Abguss von Krol'Dok",
      "94981|A|0|0|0|38|41|94980|0|0|0|2548|64.5|82|Alphonse Dumas|Schlüsselzutaten",
      "94982|A|0|0|0|40|45|94890|0|0|0|2548|66.7|81|Demar Brant|Auge von Mugg",
      "94983|A|0|0|0|38|42|94890|0|0|0|2548|30.7|49.1|Sergeant Riftan|Twilight-Andenken",
      "94984|A|0|0|0|39|44|94907|0|0|0|2548|66.8|81.1|Ashe Amberhall|Twilightfoliant",
      "94997|A|0|0|0|38|42|94983|0|0|0|2548|30.7|49.1|Sergeant Riftan|Verweilende Essenz",
      "94998|A|0|0|0|38|42|94997|0|0|0|2548|66.8|81.1|Ashe Amberhall|Kuriose Kuriosität",
      "95056|H|0|0|0|40|42||0|0|0|0|0|0||Krol'dok No More!",
      "96771|A|0|0|0|37|45||0|0|0|1416|17.8|66|Ranath Nightstride|Rache der Hochgeborenen",
    } } end },
  { name = "Uldaman", ort = "Uldaman", instanz = 70, von = 41, bis = 51, ab = 0, leute = 5, dauer = "40 bis 50 Minuten", karte = "Uldaman", etagen = { "Die Ausgrabung", "Archaedas und die Schatzkammer" },
    mehr = function() return { tipps = { "Steinblick-Basilisken machen einen von euch 15 Sekunden zu Stein.", "Orakel heilen und stellen Totems auf, zuerst besiegen." },
    bosse = {
      { nr = 6910, name = "Revelosh", stufe = "40", pos = "1,54.1,72.2", kampf = { 547 }, beute = "9389:1032,9388:68,9387:3,9390:400", a = "Er wirft Blitze und hat zwei Helfer. Haben die wenig Leben, werden sie wütend.", t = "Alle drei zusammen schlagen hart. Nutze deinen Schutz früh.", s = "Setze die Helfer außer Gefecht. Geht das nicht: erst Revelosh." },
      { nr = 6906, name = "Die verschollenen Zwerge", stufe = "41", pos = "1,59.1,93.5", kampf = { 548 }, beute = "9400:13,9401:399,9398:1032,9394:3,9403:67,9404:67", a = "Nur für die Horde sind sie Feinde. Es sind drei auf einmal.", t = "Zieh die zwei anderen zu Baelog, dann schießt er nicht. Ein Schildschlag betäubt dich 2 Sekunden.", s = "Erst Eric. Setze Baelog so lange außer Gefecht." },
      { nr = 7228, name = "Ironaya", stufe = "40", pos = "1,37.5,73.8", kampf = { 549 }, beute = "9407:400,9409:68,9408:1493,274484:71", a = "Setzt das Amulett aus der Truhe bei den drei Zwergen und den Schaft von Revelosh zusammen, dann geht ihre Tür auf.", t = "Steh mit dem Rücken zur Wand und dreh sie von der Gruppe weg.", s = "Bleib weit weg, ihr Stampfen stößt dich fort.", h = "Bleib weit weg, ihr Stampfen stößt dich fort." },
      { nr = 7023, name = "Obsidianschildwache", stufe = "42", pos = "1,28.8,61.8", kampf = { 1887 }, beute = "274430:71,274428:3,274425:400,274485:71", a = "Aus ihr brechen immer wieder kleine Splitter. Besiegt die zuerst.", s = "Schaden, der nach und nach wirkt, bringt hier nichts." },
      { nr = 7206, name = "Uralter Steinbewahrer", stufe = "44", pos = "1,47.4,40.7", kampf = { 551 }, beute = "9410:3,9411:68,274431:1493", a = "Räumt erst seinen Raum leer. Seine Sandstürme machen stumm und langsam.", s = "Schaden, der nach und nach wirkt, bringt hier nichts.", h = "Im Sandsturm kannst du nicht zaubern. Halte Abstand davon." },
      { nr = 7291, name = "Galgann Feuerhammer", stufe = "45", pos = "1,25.8,36", kampf = { 552 }, beute = "11311:400,11310:400,9419:1115,9412:13", a = "Er kämpft mit Feuer und hat zwei Helfer. Wer kann, bleibt weit weg.", t = "Halte ihn weg von denen, die zaubern.", s = "Setze die Helfer außer Gefecht oder besiege sie zuerst.", h = "Halte den Tank fast voll. Wer Magie bannen kann, tut das hier." },
      { nr = 4854, name = "Grimlok", stufe = "45", pos = "1,21.2,24.8", kampf = { 553 }, beute = "9415:400,9414:1032,9416:1031", a = "Zuerst der Basilisk, er macht einen von euch 15 Sekunden zu Stein. Dann der Boss.", t = "Er macht alle Gegner schneller. Nutze deinen Schutz.", s = "Betäube die Helfer. Erst der Basilisk, dann Grimlok." },
      { nr = 2748, name = "Archaedas", stufe = "47", pos = "2,55.4,50.6", kampf = { 554 }, beute = "11118:1503,9413:1091,9418:7,274432:1493", a = "Hat er nur noch wenig Leben, weckt er die Steinwächter im Raum. Besiegt ihn dann ganz schnell.", t = "Sein Beben betäubt alle in der Nähe 2 Sekunden.", s = "Heb dir deine stärksten Angriffe für das Ende auf.", h = "Am Ende kommen viele Wächter. Spare Mana." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "17|A|0|0|0|38|42|2500|1|0|0|1432|37.1|49.4|Ghak Healtouch|Reagenzsuche in Uldaman",
      "704|A|0|0|0|30|38|739|1|0|0|1432|65.9|65.6|Ausgrabungsleiter Ironband|Agmonds Schicksal",
      "709|N|0|0|0|30|40||1|0|0|1418|51.2|76.8|Theldurin der Verirrte|Lösung der Verdammnis",
      "721|A|0|0|0|35|35|720|1|0|0|1418|53.4|43.4|Ausgrabungsleiter Ryedol|Ein Hoffnungsschimmer",
      "722|A|0|0|0|35|40|721|1|0|0|1418|37.9|10.6|Hammertoe Grez|Amulett der Geheimnisse",
      "1139|A|0|0|0|35|45|762|1|0|0|1455|77.3|9.7|Berater Belgrum|Die verlorene Tafel des Willens",
      "1360|A|0|0|0|33|43||1|0|0|1455|74.2|9.4|Krom Stoutarm|Wiederbeschaffte Schätze",
      "1956|N|128|0|0|35|40|1955|1|0|0|1445|46.1|57.1|Tabetha|Macht in Uldaman",
      "2198|A|0|0|0|37|41||0|2|0|0|0|0|Zerrissene Halskette|Die zerrissene Halskette",
      "2199|A|0|0|0|37|41|2198|1|0|0|1455|36.4|3.6|Talvash del Kissel|Lehren haben ihren Preis",
      "2200|A|0|0|0|37|42|2199|0|0|0|1455|36.4|3.6|Talvash del Kissel|Rückkehr nach Uldaman",
      "2201|A|0|0|0|37|43|2200|0|1|0|0|0|0|Überreste eines Paladins|Suche nach den Edelsteinen",
      "2202|H|0|0|0|36|42|2258|1|0|0|1418|2.4|46.1|Jarkal Mossmeld|Reagenzsuche in Uldaman",
      "2204|A|0|0|0|37|44|2201|1|1|0|0|0|0|Talvashs Wahrsageschale|Restaurierung der Halskette",
      "2240|A|0|0|0|35|40||1|1|0|0|0|0|Baelog|Die geheime Kammer",
      "2278|N|0|0|0|40|47||0|1|0|0|0|0|Die Scheiben von Norgannon|Die Platinscheiben",
      "2279|A|0|0|0|40|47|2278|0|1|0|0|0|0|Die Scheiben von Norgannon|Die Platinscheiben",
      "2280|H|0|0|0|40|47|2278|0|1|0|0|0|0|Die Scheiben von Norgannon|Die Platinscheiben",
      "2283|H|0|0|0|37|41||1|0|0|1454|59.5|36.6|Dran Droffers|Wiederbeschaffung der Halskette",
      "2284|H|0|0|0|37|41|2283|1|0|0|1454|59.5|36.6|Dran Droffers|Wiederbeschaffung der Halskette, Teil 2",
      "2318|H|0|0|0|37|42|2284|0|1|0|0|0|0|Überreste eines Paladins|Übersetzung des Tagebuchs",
      "2338|H|0|0|0|37|42|2318|0|0|0|1418|2.4|46.1|Jarkal Mossmeld|Übersetzung des Tagebuchs",
      "2339|H|0|0|0|37|44|2338|0|0|0|1418|2.4|46.1|Jarkal Mossmeld|Findet die Edelsteine und die Kraftquelle",
      "2340|H|0|0|0|37|44|2339|0|0|0|1418|2.4|46.1|Jarkal Mossmeld|Ablieferung der Edelsteine",
      "2341|H|0|0|0|40|44|2340|1|0|0|1454|59.5|36.6|Dran Droffers|Wiederbeschaffung der Halskette, Teil 3",
      "2342|H|0|0|0|33|43||1|0|0|1458|62.3|48.6|Patrick Garrett|Wiederbeschaffte Schätze",
      "2361|A|0|0|0|37|44|2204|1|0|0|1455|36.4|3.6|Talvash del Kissel|Restaurierung der Halskette",
      "2398|A|0|0|0|35|40||1|0|2240|1455|74.6|11.7|Ausgrabungsleiter Stormpike|Die verschollenen Zwerge",
      "2418|N|0|0|0|30|36||1|0|0|1418|42.4|52.9|Rigglefuzz|Kraftsteine",
      "2439|A|0|0|0|40|47|2279|0|0|0|1455|69.9|18.6|Hochforscher Magellas|Die Platinscheiben",
      "2440|H|0|0|0|40|47|2280|0|0|0|1456|34.4|46.9|Sage Truthseeker|Die Platinscheiben",
    } } end },
  { name = "Zul'Farrak", ort = "Zul'Farrak", instanz = 209, von = 44, bis = 54, ab = 0, leute = 5, dauer = "", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Für Gahz'rilla braucht ihr den Hammer von Zul'Farrak.", "Sprecht nach dem Treppenkampf erst mit Weegli, dann mit Feldwebel Bly." },
    vorher = { { nr = 9240, name = "Hammer von Zul'Farrak", wozu = "Damit ruft ihr Gahz'rilla am Gong. Ein Hammer in der Gruppe genügt.", schritte = { { "Besiege Qiaga die Bewahrerin auf dem Altar von Zul im Hinterland. Sie ist stark, geh nicht allein.", "1425|48.6|68.2", 9241 }, { "Trag den Hammer durch die Trollstadt Jintha'Alor bis zum Altar ganz oben und benutze ihn dort.", "1425|59.7|77.8", 9240 } } } },
    bosse = {
      { nr = 8127, name = "Antu'sul", stufe = "48", pos = "", kampf = { 595 }, beute = "9640:3,9639:1115,9641:1503,9379:399,9484:400", a = "Er ruft am Anfang und kurz vor dem Ende kleine Basilisken. Räumt erst seine Höhle leer.", t = "Geh als Erster hin und zieh ihn aus der Höhle. Halte die Basilisken vom Heiler fern.", s = "Unterbrich seine Heilung. Erst Totems und Basilisken.", h = "Der Kampf ist hart. Achte auf alle, nicht nur auf den Tank." },
      { nr = 7272, name = "Theka der Märtyrer", stufe = "46", pos = "", kampf = { 596 }, beute = "274641:1503,274639:68,274638:68", a = "Hat er wenig Leben, wird er 30 Sekunden zum Käfer. Dann wirken Waffen und Schattenzauber nicht.", t = "Betäube ihn kurz vorher, dann verwandelt er sich nicht.", s = "Als Käfer: Feuer, Frost oder andere Zauber, oder warten.", h = "Entferne seine Krankheit, wenn du kannst." },
      { nr = 7271, name = "Hexendoktor Zum'rah", stufe = "46", pos = "", kampf = { 597 }, beute = "18082:1493,18083:400,274642:1503", a = "Er wird erst feindlich, wenn ihr seinen Raum betretet. Aus den Gräbern kommen Zombies.", t = "Sammle die Zombies ein.", s = "Totems und Zombies zuerst. Unterbrich seinen Schattenblitz.", h = "Steh oben auf der Treppe, dort erreichen dich die Zombies nicht gleich." },
      { nr = 7796, name = "Nekrum der Ausweider", stufe = "45", pos = "", kampf = { 598 }, beute = "274644:68,274645:1503,274643:13", a = "Er kommt nach dem Treppenkampf zusammen mit Sezz'ziz. Besiegt ihn zuerst.", t = "Erst Nekrum festhalten, dann rechtzeitig Sezz'ziz.", s = "Erst Nekrum. Einer unterbricht die Heilung von Sezz'ziz." },
      { nr = 7275, name = "Schattenpriester Sezz'ziz", stufe = "47", pos = "", kampf = { 599 }, beute = "9470:400,9473:1032,9474:1032,9475:1031", a = "Er heilt sich und Nekrum und macht euch Angst.", t = "Betäube ihn, wenn er heilt.", s = "Unterbrich jede Heilung.", h = "Bleib weit weg, dann trifft dich seine Angst nicht." },
      { nr = 7604, name = "Sergeant Bly", stufe = "45", ohne = true, pos = "", kampf = {  }, beute = "274646:13,274647:1501,274648:1503", a = "Erst lässt ihr Weegli die Tür sprengen. Dann sprecht mit Bly, wenn ihr gegen seine Leute kämpfen wollt.", t = "Sammle seine Leute ein, Bly zuletzt.", s = "Erst Murta, sie heilt. Dann Oro, Raven und zuletzt Bly.", h = "Am Anfang bekommen alle Schaden." },
      { nr = 7795, name = "Wasserbeschwörerin Velratha", stufe = "46", pos = "", kampf = { 593 }, beute = "274653:68,274651:3,274652:67", a = "Sie steht beim Wasserbecken gleich um die Ecke. Räumt rundherum alles weg, bevor ihr sie angreift.", t = "Unterbrich ihre Zauber.", s = "Totems sofort zerstören, Zauber unterbrechen." },
      { nr = 7273, name = "Gahz'rilla", stufe = "46", pos = "", kampf = { 594 }, beute = "9467:1501,9469:68,274657:1032", a = "Schlagt den Gong mit dem Hammer. Sie wirft euch hoch, der Sturz tut weh.", t = "Kämpfe im Wasser, dann schadet der Sturz weniger.", s = "Bleibt vorn zusammen stehen.", h = "Halte alle voll, damit sie den Sturz überleben." },
      { nr = 7267, name = "Häuptling Ukorz Sandscalp", stufe = "48", pos = "", kampf = { 600 }, beute = "9476:3,9477:1493,9478:79,9479:1032,11086:399", a = "Er steht hinter der Tür, die Weegli sprengt. Besiegt erst Ruuzlu, dann ihn.", t = "Dreh beide zur Wand, ihr Schlag trifft alle davor.", s = "Erst Ruuzlu. Steh nie vor den beiden.", h = "Bleib auf Abstand, dann ist es ruhig." },
      { nr = 7797, name = "Ruuzlu", stufe = "46", pos = "", kampf = { 600 }, beute = "274654:71,274655:400,9511:399", a = "Er steht neben Häuptling Ukorz. Besiegt ihn zuerst.", t = "Dreh ihn zur Wand." },
      { nr = 10082, name = "Zerillis", stufe = "45", selten = true, pos = "", kampf = {  }, beute = "274658:79,12470:1032", a = "Er ist selten und läuft mit Priestern umher. Besiegt ihn zuerst.", t = "Lauf hinter eine Ecke, damit er zu dir kommt. Er schießt sonst aus der Ferne." },
      { nr = 10080, name = "Sandarr der Wüstenräuber", stufe = "45", selten = true, pos = "", kampf = {  }, beute = "274660:68,274659:3", a = "Er ist selten. Holt ihn allein, ohne andere Gegner." },
      { nr = 10081, name = "Karaburan", stufe = "45", selten = true, pos = "", kampf = {  }, beute = "12471:1503,12469:0", a = "Er ist selten und steht nahe am Becken von Gahz'rilla. Setzt seine Begleiter außer Gefecht.", s = "Erst er, dann die Begleiter." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "2768|N|0|0|0|40|47||1|0|0|1446|52.5|28.5|Chefingenieur Bilgewhizzle|Wünschel-mato-Rute",
      "2769|A|0|0|0|40|46||1|0|2770|1455|67.9|46.1|Klockmort Spannerspan|Die Brüder Brassbolt",
      "2770|N|0|0|0|40|50||1|0|0|1441|78.1|77.1|Wizzle Brassbolts|Gahz'rilla",
      "2846|N|0|0|0|40|46||1|0|0|1445|46.1|57.1|Tabetha|Tiara der Tiefen",
      "2861|N|0|0|0|40|46||1|0|2846|1455|27.2|8.3|Bink|Tabethas Aufgabe",
      "2864|N|0|0|0|40|45||1|0|2865|1434|26.9|77.2|Krazek|Tran'rek",
      "2865|N|0|0|0|40|45||1|0|0|1446|51.6|26.8|Tran'rek|Skarabäuspanzerschalen",
      "2936|H|0|0|0|40|45|2935|1|0|0|1411|56|74.7|Meister Gadrin|Der Spinnengott",
      "2991|A|0|0|0|40|47|2990|1|0|0|1419|66.9|19.5|Thadius Grimshade|Nekrums Medaillon",
      "3042|N|0|0|0|40|45||1|0|0|1446|51.4|28.8|Trenton Lighthammer|Trollaushärter",
      "3527|N|0|0|0|40|47|3520|1|0|0|1446|67|22.4|Yeh'kinya|Die Prophezeiung von Mosh'aru",
      "8676|N|0|0|0|1|60||1|1|0|0|0|0|Urahnin Wildmane|Urahnin Wildmane",
      "80411|N|8|0|0|45|50|80526|0|0|0|1416|84.5|80.3|Fahrad|Der Talisman von Kazdor",
      "82084|N|128|0|0|42|45||0|0|0|1453|48.9|86.5|Garion Wendell|Eine Lektion in Sachen Schriftkundigkeit",
      "96770|A|0|0|0|39|46||0|0|0|1416|15.3|73.9|Erzmagier Lan'dalock|Der Kopf des Hexendoktors",
      "96775|H|0|0|0|42|46||0|0|0|1412|32.5|20.7|Mazu'kon|Zum'rahs Kopf",
    } } end },
  { name = "Maraudon", ort = "Maraudon", instanz = 349, von = 46, bis = 55, ab = 0, leute = 5, dauer = "40 bis 50 Minuten", karte = "Maraudon", etagen = { "Die Höhlen", "Wasserfälle und Ende" },
    mehr = function() return { tipps = { "Hier gibt es viel Gift und Krankheit. Ein Paladin, Priester oder Schamane hilft sehr.", "Springt ihr den Wasserfall hinunter, kommt ihr nicht zurück." },
    vorher = { { nr = 17191, name = "Szepter von Celebras", wozu = "Bringt euch vom Eingang gleich zu den Wasserfällen.", q = { A = "7044,7046", H = "7044,7046" } } },
    bosse = {
      { nr = 13282, name = "Noxxion", stufe = "48", pos = "1,34.8,10.7", kampf = { 422 }, beute = "17744:1503,17746:3,17745:400", a = "Er vergiftet alle und teilt sich in kleine Gegner. Entfernt das Gift sofort.", t = "Steh mit dem Rücken zur Wand. Sammle die Kleinen ein.", s = "Flächenangriffe erst, wenn der Tank die Kleinen hat.", h = "Das Gift ist gefährlicher als seine Schläge. Entferne es schnell." },
      { nr = 12258, name = "Schlingwurzler", stufe = "48", pos = "1,16.2,34", kampf = { 423 }, beute = "17748:400,17749:1032,17750:400,17751:1032", a = "Ein leichter Boss. Er trifft alle, die nah dran sind.", t = "Er lässt dich bluten.", s = "Betäube ihn, das macht es leichter.", h = "Erst der Tank, dann die anderen in der Nähe." },
      { nr = 12236, name = "Lord Schlangenzunge", stufe = "47", pos = "1,37.7,69.4", kampf = { 424 }, beute = "17752:1501,17754:68,17755:400,275864:67", a = "Besiegt erst seine zwei Helfer. Er springt weg und wirft eine Bombe, die alle nahe dran betäubt.", t = "Springt er weg, hol ihn gleich zurück.", s = "Betäube die Helfer. Bleib weg von der Rauchbombe." },
      { nr = 12237, name = "Meshlok der Ernter", stufe = "48", selten = true, pos = "", kampf = {  }, beute = "17767:68,17741:400,17742:1032", a = "Er ist selten. Sein Stampfen betäubt alle in der Nähe 5 Sekunden.", t = "Steh mit dem Rücken zur Wand.", s = "Aus der Ferne trifft dich das Stampfen nicht. Warte, bis der Tank ihn sicher hat.", h = "Bleib weit weg, dann kannst du weiter heilen." },
      { nr = 12225, name = "Celebras der Verfluchte", stufe = "49", pos = "2,24.5,14.4", kampf = { 425 }, beute = "17738:1101,17739:400,17740:1032", a = "Greift gleich ihn an, seine drei Baumwesen sind harmlos. Er hält euch mit Wurzeln fest.", s = "Hängst du in Wurzeln fest, trifft dich seine Fläche voll.", h = "Befreie Festgehaltene, wenn du Magie bannen kannst." },
      { nr = 12203, name = "Erdrutsch", stufe = "50", pos = "2,40.6,48.2", kampf = { 426 }, beute = "17943:1115,17736:68,17737:1503,17734:3", a = "Er stößt euch weg und ruft Splitter. Ist er besiegt, verschwinden sie.", t = "Sammle die Splitter ein.", s = "Greif den Boss an. Aus der Ferne stößt er dich nicht weg.", h = "Bleib weit weg." },
      { nr = 13601, name = "Tüftler Gizlock", stufe = "50", pos = "2,48.4,68.6", kampf = { 427 }, beute = "17717:13,17718:67,17719:399", a = "Er schießt Feuer nach vorn. Alle außer dem Tank stehen hinter ihm.", t = "Dreh ihn von der Gruppe weg, sein Feuer dauert 10 Sekunden.", s = "Seine Blitzbombe macht Tieren Angst, sie laufen dann in Gegner." },
      { nr = 13596, name = "Faulschnapper", stufe = "50", pos = "2,33.3,77.1", kampf = { 428 }, beute = "17732:400,17728:1032,17730:71", a = "Der große Krokilisk beißt den Tank sehr hart.", t = "Nutze deinen Schutz.", s = "Besiegt ihn schnell.", h = "Hör nicht auf, den Tank zu heilen." },
      { nr = 12201, name = "Prinzessin Theradras", stufe = "51", pos = "2,24.2,78.4", kampf = { 429 }, beute = "17713:1503,17714:68,17707:1503,17715:400,17766:1091,17710:1501,17711:3,17780:1501", a = "Ihr Blick macht 8 Sekunden Angst. Steht weit auseinander.", t = "Sie betäubt dich und schlägt hart. Bleib bei ihr, sonst wirft sie Felsen.", s = "Steh nicht dicht bei anderen.", h = "Ihr Staubfeld schadet allen in der Nähe und stößt sie fort." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "7028|N|0|0|0|41|47||1|0|0|1443|62.2|39.6|Willow|Dunkles Böses",
      "7029|H|0|0|0|41|47||0|0|0|1443|23.2|70.3|Vark Battlescar|Schlangenzunges Verderbnis",
      "7041|A|0|0|0|41|47||0|0|0|1443|68.5|8.9|Talendria|Schlangenzunges Verderbnis",
      "7044|N|0|0|0|41|49||1|0|0|1443|31.9|63.8|Cavindra|Legenden von Maraudon",
      "7046|N|0|0|0|41|49|7044|0|1|0|0|0|0|Celebras der Erlöste|Das Szepter von Celebras",
      "7064|H|0|0|0|45|51||1|0|0|1443|26.9|77.7|Selendra|Verderbnis von Erde und Samenkorn",
      "7065|A|0|0|0|45|51||1|0|0|1443|63.8|10.7|Bewahrer Marandis|Verderbnis von Erde und Samenkorn",
      "7066|N|0|0|0|45|51||0|1|0|0|0|0|Zaetars Geist|Samenkorn des Lebens",
      "7067|N|0|0|0|39|48||0|0|0|1443|50.4|86.7|Zentaurenpariah|Die Anweisungen des Pariahs",
      "7068|H|0|0|0|39|42||1|0|0|1454|39.2|86.3|Uthel'nay|Schattensplitter",
      "7070|A|0|0|0|39|42||1|0|0|1445|66.4|49.3|Erzmagier Tervosh|Schattensplitter",
      "8635|N|0|0|0|1|60||1|1|0|0|0|0|Urahne Splitrock|Urahne Splitrock",
      "81790|A|2|0|0|45|53||0|0|0|1448|44.7|52|Gregory|Bedeutende Materialien",
      "93404|N|0|0|0|35|49|93594|0|0|0|0|0|0|Waldemar|Fäulnis und Bedauern",
      "96776|H|0|0|0|43|51||0|0|0|1412|32.6|24.2|Olana Brighthoof|An'shes Strahlen",
    } } end },
  { name = "Gefängnis von Alcaz", ort = "Gefängnis von Alcaz", platz = "1445|75.5|13.7", instanz = 2994, von = 48, bis = 55, ab = 0, leute = 5, dauer = "25 bis 35 Minuten", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Der Eingang liegt im Keller der Burg auf der Insel Alcaz.", "Kaplane heilen sich und andere. Unterbrecht sie.", "Zauberinnen verwandeln euch." },
    bosse = {
      { nr = 255997, name = "Gezeitenherrin Ca'zass", stufe = "50", pos = "", kampf = { 3410 }, beute = "276735:400,276736:68,276737:1503", a = "Zwei Zauberinnen stehen bei ihr. Unterbrecht ihre Frostblitze, sie treffen alle hart.", s = "Sprecht euch ab, wer wann unterbricht. Steh nicht in ihrem Eisregen.", h = "Wer im Eisregen festfriert, braucht dich zuerst." },
      { nr = 255391, name = "Aufseher Wrex", stufe = "50", pos = "", kampf = { 3403 }, beute = "276733:3,276734:1503,276732:1091", a = "Räumt erst alle drei Räume leer. Sonst holt er alle Gegner auf einmal dazu.", t = "Er senkt, wie viel Heilung bei dir ankommt. Nutze deinen Schutz.", h = "Der Tank braucht hier mehr Heilung als sonst." },
      { nr = 256236, name = "Der Verhörer", stufe = "51", pos = "", kampf = { 3415 }, beute = "276742:3,276743:1503,276741:1032", a = "Wartet, wenn ihr die Quest vom Mann in Eisenketten wollt: Die gibt es erst nach Blazeroar.", t = "Er lässt dich bluten.", s = "Räume erst einige Gegner im Raum weg. Unterbrich ihn, wenn er Leben saugt." },
      { nr = 257016, name = "Katerina die Aufräumerin", stufe = "52", pos = "", kampf = { 3418 }, beute = "276739:68,276738:1501,276740:1503", a = "Zwei Kaplane heilen sie. Setzt sie außer Gefecht oder besiegt sie zuerst.", s = "Unterbrich die Heilung der Kaplane.", h = "Ihre Würgeschlinge hört erst auf, wenn der Getroffene wieder fast voll ist. Entferne das Gift." },
      { nr = 255702, name = "Blazeroar", stufe = "53", pos = "", kampf = { 3409 }, beute = "276744:1503,276745:400,276746:1032", a = "Erst kämpft ihr gegen Zarla Ober. Hat sie wenig Leben, wird sie zum Drachen. Dann schnell besiegen.", t = "Dreh den Drachen von der Gruppe weg, sein Feuer trifft alle davor.", s = "Heb dir deine stärksten Angriffe für den Drachen auf.", h = "Der Drache schadet ständig allen und macht 4 Sekunden Angst." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "95262|A|0|0|0|48|53|95198|0|0|0|1445|63.5|42.3|Sully McCleary|Das geheime Gefängnis",
      "95263|A|0|0|0|48|53|95262|0|1|0|0|0|0|Perfumed Note|Traurige Nachrichten",
      "95309|H|0|0|0|48|53|95285|0|0|0|1445|70.3|18.9|Sergeant Ulka|Kein Orc bleibt zurück",
      "95454|H|0|0|0|48|53|95309|0|1|0|0|0|0|Commander Folkar|Die Ehre der Kor'kron",
      "95483|H|0|0|0|48|53|96369|0|1|0|0|0|0|Commander Folkar|Das muss Thrall wissen",
      "96332|H|0|0|0|48|53|95285|0|0|0|1445|70.3|18.9|Sergeant Ulka|Ein wenig Vergeltung",
      "96334|H|0|0|0|48|53|95285|0|0|0|1445|70.3|18.9|Sergeant Ulka|Blutrote Kopftücher",
      "96335|N|0|0|0|48|53||0|1|0|0|0|0|Mason Connery|Der Mann in Eisenketten",
      "96337|N|0|0|0|48|53|96335|0|1|0|0|0|0|Mason Connery|Wertvoller als Gold",
      "96369|H|0|0|0|48|53|95454|0|1|0|0|0|0|Perfumed Note|Schlechte Nachrichten für Folkar",
      "96376|H|0|0|0|48|53|96337|0|0|0|1454|32.3|35.8|Nazgrel|Staatsgeheimnisse",
      "96377|A|0|0|0|48|53|96337|0|0|0|1453|78.3|71.1|Renzik 'Das Messer'|Staatsgeheimnisse",
      "96379|N|0|0|0|48|53|96337|0|0|0|1434|28.5|75.8|Rix Xizzix|Staatsgeheimnisse",
      "96381|A|0|0|0|48|53|95198|0|0|0|1445|63.5|42.3|Sully McCleary|Blut und Wasser",
      "96772|A|0|0|0|46|53||0|0|0|1416|15.3|73.9|Erzmagier Lan'dalock|Das Tagebuch des Drachen",
    } } end },
  { name = "Der Tempel von Atal'Hakkar", ort = "Der Tempel von Atal'Hakkar", spiel = "Versunkener Tempel", instanz = 109, von = 50, bis = 60, ab = 0, leute = 5, dauer = "", karte = "TheTempleOfAtalHakkar", etagen = { "Der Tempel" },
    mehr = function() return { tipps = { "Die sechs Trolle oben müssen weg, sonst kommt ihr nicht zu Jammal'an.", "Räumt alle Drachen weg, bevor ihr Eranikus angreift. Sonst kommen sie dazu." },
    bosse = {
      { nr = 8580, name = "Atal'alarion", stufe = "50", pos = "1,50,44.9", kampf = { 2814, 2952, 3582 }, beute = "10800:1032,10798:3,10799:1031", a = "Klickt die sechs Statuen in dieser Folge: Süd, Nord, Südwest, Südost, Nordwest, Nordost. Dann kommt er.", t = "Zieh ihn an eine Wand und dreh ihn von der Gruppe weg.", s = "Aus der Ferne ganz weit weg bleiben, er wirft euch hoch.", h = "Bleib ganz weit weg. Nach dem Wurf tut der Sturz weh." },
      { nr = 5713, name = "Schlitzer", stufe = "51", pos = "1,45.1,58.5", kampf = { 2954 }, beute = "10783:1032,10784:68,10787:400,10785:1032,10786:68,10788:3", a = "Einer der sechs Trolle oben im Ring. Er schlägt mit zwei Waffen schnell zu." },
      { nr = 5714, name = "Loro", stufe = "51", pos = "1,59.9,45.7", kampf = { 2954 }, beute = "10783:1032,10784:68,10787:400,10785:1032,10786:68,10788:3", a = "Einer der sechs Trolle oben im Ring. Sein Schild schadet dem, der ihn schlägt." },
      { nr = 5715, name = "Hukku", stufe = "52", pos = "1,55,32.6", kampf = { 2954 }, beute = "10783:1032,10784:68,10787:400,10785:1032,10786:68,10788:3", a = "Einer der sechs Trolle oben im Ring. Er wirft Schattenblitze und ruft einen Diener.", s = "Unterbrich seine Blitze." },
      { nr = 5712, name = "Zolo", stufe = "51", pos = "1,55,59", kampf = { 2954 }, beute = "10783:1032,10784:68,10787:400,10785:1032,10786:68,10788:3", a = "Einer der sechs Trolle oben im Ring. Er wirft Kettenblitze und ruft Skelette.", s = "Unterbrich seine Blitze." },
      { nr = 5717, name = "Mijan", stufe = "52", pos = "1,44.8,32.6", kampf = { 2954 }, beute = "10783:1032,10784:68,10787:400,10785:1032,10786:68,10788:3", a = "Einer der sechs Trolle oben im Ring. Zerstört sein Totem, es heilt ihn." },
      { nr = 5716, name = "Zul'Lor", stufe = "52", pos = "1,39.7,45.8", kampf = { 2954 }, beute = "10783:1032,10784:68,10787:400,10785:1032,10786:68,10788:3", a = "Einer der sechs Trolle oben im Ring. Er schwächt die ganze Gruppe." },
      { nr = 5710, name = "Jammal'an der Prophet", stufe = "54", pos = "1,76,37", kampf = { 488, 3589 }, beute = "10806:400,10807:400,10808:400", a = "Ogom steht bei ihm, den zuerst. Er verhext einen von euch, der greift dann die anderen an.", t = "Zieh Jammal'an von der Gruppe weg.", s = "Erst Ogom. Steht weit auseinander. Wer Flüche entfernen kann, tut das.", h = "Am Anfang brauchst du am meisten Mana, solange beide leben." },
      { nr = 5711, name = "Ogom der Elende", stufe = "53", pos = "1,76,37", kampf = { 488, 2957, 3589 }, beute = "10804:1115,10803:399,10805:79", a = "Er steht bei Jammal'an. Besiegt ihn zuerst, er hält weniger aus.", h = "Entferne seine Schattenzauber." },
      { nr = 5721, name = "Traumsense und Wirker", stufe = "", pos = "", kampf = { 486, 487, 3587, 3588 }, beute = "10795:1503,10796:1503,10797:399,12243:1031,12463:7,12464:1032,12465:400,12466:400", a = "Zwei Drachen, die nach Jammal'an kommen. Holt sie einzeln, wenn sie weit auseinander fliegen.", t = "Zieh sie in den Gang, Rücken zur Wand, weg von der Gruppe drehen.", s = "Steh nie vor ihnen.", h = "Steh nie vor ihnen." },
      { nr = 5719, name = "Morphaz und Hazzas", stufe = "", pos = "1,46.1,84.4", kampf = { 490, 491, 3585, 3586 }, beute = "10795:1503,10796:1503,10797:399,12243:1031,12463:7,12464:1032,12465:400,12466:400", a = "Zwei Drachen, die nur zusammen kommen.", t = "Zieh sie in den Gang, Rücken zur Wand, weg von der Gruppe drehen.", s = "Steh nie vor ihnen.", h = "Steh nie vor ihnen." },
      { nr = 5709, name = "Eranikus' Schemen", stufe = "55", pos = "1,68.6,87.4", kampf = { 493, 2959, 3584 }, beute = "10829:1503,10833:68,10835:67,10836:400,10828:1501,10837:79,10847:399", a = "Er schläfert den ein, der ihn festhält. Ein zweiter muss ihn dann übernehmen.", t = "Dreh ihn weg, er speit Säure. Schläfst du ein, übernimmt ein Tier oder ein zweiter Kämpfer.", s = "Aus der Ferne weit weg bleiben. Steh nie vor ihm.", h = "Der Kampf dauert lange. Spare Mana." },
      { nr = 8443, name = "Avatar von Hakkar", stufe = "55", pos = "1,24,45.7", kampf = { 492, 2956, 3583 }, beute = "12462:400,10838:1115,10842:1032,10843:400,10844:1493,10845:3,10846:68", a = "Nur mit der Quest um das Uralte Ei. Löscht die vier Feuer mit dem Blut der Blutwächter, dann kommt er.", t = "Halte ihn in der Mitte. Übernimmt er einen von euch, betäube den.", s = "Steht weit auseinander. Übernommene nur festhalten.", h = "Er übernimmt einen von euch. Halte alle voll und entferne Flüche." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1445|H|0|0|0|38|50|1444|1|0|0|1435|47.9|54.8|Fel'zerul|Der Tempel von Atal'Hakkar",
      "1446|N|0|0|0|38|53||1|0|0|1425|33.8|75.2|Verbannter der Atal'ai|Jammal'an der Prophet",
      "1475|A|0|0|0|41|50|1469|1|0|0|1453|69.5|40.4|Brohann Caskbelly|Im Tempel von Atal'Hakkar",
      "3373|N|0|0|0|48|55||0|2|0|0|0|0|Essenz des Eranikus|Die Essenz des Eranikus",
      "3380|H|0|0|0|46|51||1|0|0|1444|74.4|43.4|Hexendoktor Uzer'i|Der versunkene Tempel",
      "3446|N|0|0|0|46|51|3444|0|0|0|1446|52.7|45.9|Marvon Rivetseeker|In die Tiefen",
      "3447|N|0|0|0|46|51|3444|1|0|0|1446|52.7|45.9|Marvon Rivetseeker|Das Geheimnis des Kreises",
      "3528|N|0|0|0|40|53|4787|0|0|0|1446|67|22.4|Yeh'kinya|Der Gott Hakkar",
      "4143|A|0|0|0|47|52|4142|1|0|0|1444|45.1|25.6|Gregan Brewspewer|Der Dunst des Bösen",
      "4146|H|0|0|0|47|52|4147|0|0|0|1413|62.5|38.7|Liv Rizzlefix|Schrumpf-Treibstoff",
      "8232|N|4|0|0|50|52|8231|0|0|0|1447|42.4|42.6|Ogtinc|Der grüne Drache",
      "8236|N|8|0|0|50|52|8235|0|0|0|1447|29.2|40.2|Erzmagier Xylem|Der azurblaue Schlüssel",
      "8253|N|128|0|0|50|52|8252|0|0|0|1447|29.2|40.2|Erzmagier Xylem|Vernichtet Morphaz",
      "8257|N|16|0|0|50|52|8256|0|0|0|1447|42.4|42.6|Ogtinc|Morphaz' Blut",
      "8413|H|64|0|0|50|52|8412|0|0|0|1416|80.5|66.9|Bath'rah der Windbehüter|Die Macht des Voodoos",
      "8415|A|2|0|0|50|52||0|0|8414|1453|48.4|50.2|Lord Grayson Shadowbreaker|Chillwindspitze",
      "8417|N|1|0|0|50|50||0|0|8423|1455|70.3|90.7|Kelv Sternhammer|Ein geplagter Geist",
      "8418|A|2|0|0|50|52|8416|1|0|0|1422|42.7|84|Kommandant Ashlam Valorfist|Erschaffung des Steins der Macht",
      "8422|N|256|0|0|50|52|8421|0|0|0|1448|41.4|45|Impsy|Federn von Trollen",
      "8425|N|1|0|0|50|52|8424|0|0|0|1435|34.3|66.1|Gefallener Held der Horde|Voodoofedern",
      "8713|N|0|0|0|1|60||1|1|0|0|0|0|Urahnin Starsong|Urahnin Starsong",
      "8733|N|0|0|0|60|60|8555|0|1|0|0|0|0|Malfurion Stormrage|Eranikus, der Tyrann des Traums",
      "9053|N|1024|0|0|50|52|9051|0|0|0|1449|71.6|76|Torwa Pathfinder|Eine bessere Zutat",
      "96088|N|0|0|0|60|60||0|0|0|1434|28.5|75.9|Pix Xizzix|Gefragt: Relikte der Titanen",
    } } end },
  { name = "Blackrocktiefen", ort = "Blackrocktiefen", instanz = 230, von = 52, bis = 60, ab = 0, leute = 5, dauer = "", karte = "BlackrockDepths", etagen = { "Haftblock und Ring", "Schattenschmiede" },
    mehr = function() return { tipps = { "Im Ring des Gesetzes kommt einer von sechs Bossen, jedes Mal ein anderer.", "Greift in der Kneipe niemanden aus Versehen an." },
    vorher = { { nr = 11000, name = "Schlüssel zur Schattenschmiede", wozu = "Öffnet die Tore und spart viel Weg.", q = { A = "3801,3802", H = "3801,3802" } } },
    bosse = {
      { nr = 9018, name = "Verhörmeisterin Gerstahn", stufe = "52", pos = "1,47.5,93.4", kampf = { 227 }, beute = "11624:400,11625:1503,11626:400,22240:68", a = "Sie macht Angst und verbrennt Mana. Holt sie in den leeren Gang.", t = "Zieh sie von der Tür aus zu dir.", s = "Unterbrich, wenn sie Mana verbrennt.", h = "Entferne ihre Schattenzauber." },
      { nr = 9025, name = "Lord Roccor", stufe = "51", pos = "1,49.4,56.7", kampf = { 228 }, beute = "11632:3,11631:67,22234:400,22397:1024", a = "Er läuft im Gang um den Ring. Sein Beben unterbricht Zauber 2 Sekunden.", h = "Nur der Tank sollte Schaden bekommen." },
      { nr = 9319, name = "Hundemeister Grebmar", stufe = "52", pos = "1,49.5,61.7", kampf = { 229 }, beute = "11627:68,11623:400,11628:13,11629:13", a = "Besiegt erst alle Hunde in der Nähe, dann ihn.", h = "Er macht sich schneller. Achte dann auf den Tank." },
      { nr = 9027, name = "Gorosh der Derwisch", stufe = "56", ohne = true, pos = "", kampf = {  }, beute = "11726:68,22257:1503,22266:1501,22271:1032", a = "Einer der möglichen Gegner im Ring des Gesetzes. Er wirbelt herum.", t = "Er senkt, wie viel Heilung bei dir ankommt. Nutze deinen Schutz.", s = "Geh weg, wenn er wirbelt." },
      { nr = 9028, name = "Grizzle", stufe = "54", ohne = true, pos = "", kampf = {  }, beute = "11702:79,11703:3,11722:68,22270:3,277117:68", a = "Einer der möglichen Gegner im Ring des Gesetzes. Sein Beben trifft alle in der Nähe.", s = "Aus der Ferne weit weg bleiben.", h = "Bleib weit weg." },
      { nr = 9029, name = "Ausweider", stufe = "54", ohne = true, pos = "", kampf = {  }, beute = "11679:68,11685:1032,11686:1032,11730:68", a = "Einer der möglichen Gegner im Ring des Gesetzes. Seine Schattenblitze treffen alle.", s = "Schützt er sich vor Zaubern, kurz warten.", h = "Der Tank blutet. Ein Schutz vor Schatten hilft allen." },
      { nr = 9030, name = "Ok'thor der Zerstörer", stufe = "53", ohne = true, pos = "", kampf = {  }, beute = "11662:400,11665:1032,11824:1503,11728:68", a = "Einer der möglichen Gegner im Ring des Gesetzes. Er verwandelt euch und schadet allen in der Nähe.", s = "Bleib auf Abstand.", h = "Befreie Verwandelte, wenn du Magie bannen kannst." },
      { nr = 9031, name = "Anub'shiah", stufe = "54", ohne = true, pos = "", kampf = {  }, beute = "11675:1032,11677:400,11678:3,11731:68", a = "Einer der möglichen Gegner im Ring des Gesetzes. Dieser wirft Netze. Steht weit auseinander.", h = "Halte alle voll, bevor das Netz kommt." },
      { nr = 9032, name = "Hedrum der Krabbler", stufe = "53", ohne = true, pos = "", kampf = {  }, beute = "11633:3,11634:400,11635:1501,11729:68", a = "Einer der möglichen Gegner im Ring des Gesetzes. Die Spinne vergiftet und wirft Netze.", h = "Entferne das Gift, wenn du kannst." },
      { nr = 16059, name = "Theldren", stufe = "60", selten = true, pos = "", kampf = { 3758 }, beute = "22330:400,22305:400,22317:1101,22318:13", a = "Er kommt nur mit dem Banner der Provokation, zusammen mit vier Kämpfern.", t = "Er senkt, wie viel Heilung bei dir ankommt.", s = "Erst seine Leute, dann er. Setzt so viele wie möglich außer Gefecht.", h = "Am Anfang ist es am schwersten." },
      { nr = 9024, name = "Pyromant Weiskorn", stufe = "52", pos = "1,54.5,70", kampf = { 231 }, beute = "11747:1032,11748:400,11749:68,11750:1493", a = "Zerstört sofort sein Feuertotem.", t = "Dreh ihn von der Gruppe weg.", s = "Trägt er seinen Feuerschutz, bringen Feuerzauber nichts." },
      { nr = 9041, name = "Wärter Stilgiss", stufe = "56", pos = "2,60.7,67.3", kampf = { 233 }, beute = "11782:400,11783:68,11784:399,22241:1032,11755:1503,22242:68,276884:400", a = "Er kommt mit seinem Hund Verek. Erst er, dann der Hund.", t = "Halte beide fest.", s = "Unterbrich seinen Frostblitz. Frostzauber bringen wenig." },
      { nr = 9056, name = "Fineous Darkvire", stufe = "54", pos = "1,61.4,24.2", kampf = { 234 }, beute = "11841:400,11842:68,11839:400,22223:3,11840:1503", a = "Räumt erst rundherum alles weg und lockt ihn dann zu euch.", t = "Zieh ihn die Rampe hinunter, dorthin, wo schon alles leer ist.", s = "Unterbrich seine Heilung." },
      { nr = 9017, name = "Lord Incendius", stufe = "55", pos = "1,56.1,31.2", kampf = { 232 }, beute = "11764:1032,11765:68,11766:400,11767:3,11768:400", a = "Er steht auf einer Plattform und stößt euch hinunter. Bleibt weg vom Rand.", t = "Kämpfe genau in der Mitte.", s = "Steh nicht am Rand. Wer Flüche entfernen kann, tut das.", h = "Steh nicht am Rand." },
      { nr = 9016, name = "Bael'Gar", stufe = "54", pos = "1,24,51.6", kampf = { 235 }, beute = "11802:3,11803:1091,11805:1115,11807:400", a = "Er spritzt Lava nach vorn und ruft Helfer.", t = "Dreh ihn zur Wand. Nimm der Gruppe die Helfer ab.", s = "Steh hinter ihm. Erst die Helfer." },
      { nr = 9033, name = "General Zornesschmied", stufe = "57", pos = "2,36.6,84.4", kampf = { 236 }, beute = "11816:71,11820:68,11821:1032,11817:399,11810:1503", a = "Hat er wenig Leben, kommen viele schwache Helfer.", t = "Hol ihn von oben an der Rampe und kämpfe in der Ecke.", s = "Kommen die Helfer, nimm Flächenangriffe.", h = "Bleib nah bei den anderen, dann hat der Tank es leichter." },
      { nr = 8983, name = "Golemlord Argelmach", stufe = "57", pos = "2,36.9,65", kampf = { 237 }, beute = "11822:400,11823:1032,11669:1503,11819:1503", a = "Besiegt erst seine zwei Maschinen. Sein Blitzschild schadet jedem, der ihn schlägt.", t = "Halte erst die Maschinen fest, dann ihn.", h = "Am Anfang brauchst du viel Heilung. Spare trotzdem Mana." },
      { nr = 9537, name = "Hurley Pestatem", stufe = "55", pos = "2,50.1,62.8", kampf = { 238 }, beute = "18044:1115,18043:1032,22275:1032,11735:1032", a = "Er kommt, wenn ihr in der Kneipe die drei Bierfässer zerschlagt.", t = "Kämpfe in einer Ecke, weg von den Gästen.", s = "Erst er, dann seine Leute einzeln." },
      { nr = 9502, name = "Phalanx", stufe = "55", pos = "2,53.2,64.9", kampf = { 239 }, beute = "11745:3,11744:1101,22212:68,276879:67", a = "Bringt dem Soldaten Rocknot dreimal Bier vom Wirt. Dann bricht der Golem die Tür auf.", t = "Halte ihn bei der Tür.", s = "Bleib weg von ihm, wenn du kannst, er schadet allen in der Nähe.", h = "Seine Feuerbälle treffen alle." },
      { nr = 9543, name = "Ribbly Screwspigot", stufe = "53", pos = "", kampf = { 240 }, beute = "", a = "Er ist erst friedlich. Droht ihm im Gespräch, dann greift er mit seinen Leuten an.", t = "Sammle alle gleich ein.", s = "Erst Ribbly, dann die anderen." },
      { nr = 9499, name = "Plugger Spazzring", stufe = "55", pos = "2,49.8,60.9", kampf = { 241 }, beute = "12793:1032,12791:1501,276877:400", a = "Der Wirt. Greift ihr ihn an, werden alle Gäste zu Feinden.", t = "Zieh ihn von den Gästen weg.", s = "Unterbrechen und betäuben geht bei ihm nicht.", h = "Er setzt euch in Brand. Entferne das, wenn du kannst." },
      { nr = 9156, name = "Botschafter Flammenschlag", stufe = "57", pos = "2,53.8,48.8", kampf = { 242 }, beute = "11812:400,11814:68,11809:1031,11832:1503,11808:400", a = "Aus den Ecken kommen Helfer. Erreichen sie ihn, wird er stärker.", t = "Heb dir deinen Schutz für das Ende auf.", s = "Besiege die Helfer, bevor sie bei ihm sind.", h = "Zum Ende wird es schwerer. Spare Mana." },
      { nr = 8923, name = "Panzor der Unbesiegbare", stufe = "57", selten = true, pos = "", kampf = {  }, beute = "11787:3,11786:7,11785:67,22245:400", a = "Er ist selten. Räumt erst die Gegner rundherum weg.", s = "Wirft er Zauber zurück, hör kurz auf zu zaubern." },
      { nr = 9039, name = "Die Sieben", stufe = "57", pos = "2,56.7,21.8", kampf = { 243 }, beute = "11920:79,11921:1091,11922:1501,11926:68,11927:3,11923:1115,11925:1032,11929:400", a = "Sprecht mit Doom'rel. Dann kommen sieben Zwerge, einer nach dem anderen.", t = "Zieh jeden in die Mitte. Unterbrich, so oft es geht.", s = "Bei Doom'rel erst ihn, dann seine Dämonen.", h = "Trinke zwischen den Zwergen." },
      { nr = 9938, name = "Magmus", stufe = "57", pos = "2,81.7,11.9", kampf = { 244 }, beute = "11935:1503,22208:1091,22395:64,22400:2,11746:3", a = "In seinem Raum schießt Feuer. Bleibt aus den Feuerstreifen.", t = "Zieh ihn nach rechts in die Ecke.", s = "Steh hinter oder neben ihm.", h = "Sein Stampfen unterbricht dich. Bleib weit weg." },
      { nr = 8929, name = "Prinzessin Moira Bronzebeard", stufe = "58", pos = "2,93.2,11.5", kampf = { 2789 }, beute = "12553:1032,12554:400,12556:400,12557:3", a = "Sie heilt den Imperator. Sprecht vorher ab, ob ihr sie am Leben lasst.", s = "Unterbrich ihre Heilung." },
      { nr = 9019, name = "Imperator Dagran Thaurissan", stufe = "59", pos = "2,93.2,11.9", kampf = { 2790 }, beute = "11684:1115,11815:1503,11924:400,11928:1503,11930:400,11931:71,11932:1493,11933:1503,11934:1503,22204:1032,22207:68", a = "Entscheidet vorher: Soll die Prinzessin leben? Dann greift nur ihn an.", t = "Zieh ihn von der Prinzessin weg.", s = "Soll sie nicht leben, erst sie, dann er. Sonst hält einer sie nur fest.", h = "Lebt die Prinzessin weiter, brauchst du mehr Mana." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "3801|N|0|0|0|48|52||1|0|0|1428|29|28.9|Franclorn Forgewright|Dunkeleisenerbe",
      "3802|N|0|0|0|48|52|3801|1|0|0|1428|29|28.9|Franclorn Forgewright|Dunkeleisenerbe",
      "3907|H|0|0|0|48|56|3906|1|0|0|1418|3.3|48.3|Thunderheart|Disharmonie des Feuers",
      "3981|H|0|0|0|48|52|3906|1|0|0|1418|6|47.7|Galamav der Schütze|Kommandant Gor'shak",
      "3982|H|0|0|0|48|54|3981|0|1|0|0|0|0|Kommandant Gor'shak|Was ist los?",
      "4001|H|0|0|0|48|54|3982|1|1|0|0|0|0|Kommandant Gor'shak|Was ist los?",
      "4002|H|0|0|0|48|54|4001|1|0|0|1454|31.7|37.8|Thrall|Das östliche Königreich",
      "4003|H|0|0|0|48|59|4002|1|0|0|1454|31.7|37.8|Thrall|Die königliche Rettung",
      "4004|H|0|0|0|48|60|4003|1|1|0|0|0|0|Prinzessin Moira Bronzebeard|Ist die Prinzessin gerettet?",
      "4024|N|0|0|0|52|58|4022,4023|0|0|0|1428|95.1|31.6|Cyrus Therepentous|Eine Kostprobe der Flamme",
      "4063|H|0|0|0|52|58|4062|1|0|0|1418|25.9|44.9|Lotwil Veriatus|Aufstieg der Maschinen",
      "4081|H|0|0|0|48|52||1|0|0|1418|3.7|47.4|GESUCHT|SOFORT TÖTEN: Dunkeleisenzwerge",
      "4082|H|0|0|0|50|54|4081|1|0|0|1418|3.9|46.7|SOFORT TÖTEN|SOFORT TÖTEN: Hochrangige Führungskräfte der Dunkeleisenzwerge",
      "4083|N|0|186|230|40|55||1|1|0|0|0|0|Spektraler Kelch|Der spektrale Kelch",
      "4121|H|0|0|0|52|58|4122|0|0|0|1428|40.2|34.2|Grark Lorkrub|Gefährliche Zwickmühle",
      "4122|H|0|0|0|52|58|4082|0|0|0|1418|5.9|47.6|Lexlort|Grark Lorkrub",
      "4123|N|0|0|0|50|55||1|0|0|1428|65.2|23.9|Maxwort Uberglint|Das Herz des Berges",
      "4126|A|0|0|0|50|55||1|0|0|1426|46.8|52.4|Ragnar Donnerbräu|Hurley Pestatem",
      "4128|A|0|0|0|50|55||1|0|4126|1419|63.6|20.6|Enohar Donnerbräu|Ragnar Donnerbräu",
      "4132|H|0|0|0|52|58|4121|1|0|0|1418|5.8|47.5|Kriegsherr Goretooth|Operation: Tod dem Zornesschmied",
      "4133|H|0|0|0|50|55||1|0|4134|1458|50.1|68|Apothekerin Zinge|Vivian Lagrave",
      "4134|H|0|0|0|50|55||1|0|0|1418|2.9|47.8|Schattenmagierin Vivian Lagrave|Verlorenes Donnerbräurezept",
      "4136|N|0|0|0|48|53||1|0|0|1428|66.1|21.9|Yuka Screwspigot|Ribbly Screwspigot",
      "4201|N|0|0|0|50|54||0|1|0|0|0|0|Herrin Nagmara|Der Liebestrank",
      "4241|A|0|0|0|48|54|4224|1|0|0|1428|84.7|69|Marshal Maxwell|Marshal Windsor",
      "4242|A|0|0|0|48|54|4241|1|1|0|0|0|0|Marshal Windsor|Verlorene Hoffnung",
      "4263|A|0|0|0|48|56|4262|1|0|0|1428|85.4|70.1|Jalinda Sprig|Incendius!",
      "4264|A|0|0|0|50|58|4242|0|2|0|0|0|0|Eine zusammengeknüllte Notiz|Eine zusammengeknüllte Notiz",
      "4282|A|0|0|0|50|58|4264|1|1|0|0|0|0|Marshal Windsor|Ein Funken Hoffnung",
      "4286|A|0|0|0|50|56||1|0|0|1428|84.6|68.7|Oralius|Feine Sachen",
      "4322|A|0|0|0|50|58|4282|0|1|0|0|0|0|Marshal Windsor|Gefängnisausbruch!",
      "4324|N|0|0|0|48|53||1|0|4136|1446|67|24|Yorba Screwspigot|Yuka Screwspigot",
      "4341|A|0|0|0|50|59|3701|1|0|0|1455|39.1|56.2|König Magni Bronzebeard|Kharan Mighthammer",
      "4342|A|0|0|0|50|59|4341|1|1|0|0|0|0|Kharan Mighthammer|Kharans Geschichte",
      "4361|A|0|0|0|50|59|4342|1|1|0|0|0|0|Kharan Mighthammer|Der Überbringer schlechter Botschaften...",
      "4362|A|0|0|0|50|59|4361|1|0|0|1455|39.1|56.2|König Magni Bronzebeard|Das Schicksal des Königreichs",
      "4363|A|0|0|0|50|59|4362|1|1|0|0|0|0|Prinzessin Moira Bronzebeard|Die Überraschung der Prinzessin",
      "7201|H|0|0|0|48|54|3906|1|0|0|1418|2.9|47.8|Schattenmagierin Vivian Lagrave|Das letzte Element",
      "7604|N|0|0|0|60|60||0|2|0|0|0|0|Vertrag der Thoriumbruderschaft|Ein verbindlicher Vertrag",
      "7848|N|0|0|0|55|60||0|0|0|1427|32.1|94.7|Lothos Riftwaker|Abstimmung mit dem Kern",
      "8961|N|0|0|0|58|60|8960,9032|1|0|0|0|0|0|Bodley|Die drei Könige der Flammen",
      "9015|N|0|0|0|58|60|8950|0|1|0|0|0|0|Falrin Treeshaper|Die Herausforderung",
      "81790|A|2|0|0|45|53||0|0|0|1448|44.7|52|Gregory|Bedeutende Materialien",
      "82062|N|0|0|0|48|56||0|1|0|0|0|0|Rugged Traveler|Mehr denn je",
      "96075|N|0|0|0|60|60||0|0|0|1434|28.5|75.9|Pix Xizzix|Gefragt: Akten vom Blackrock",
      "97197|H|0|0|0|46|55||0|0|0|1412|33.4|22.6|Alaana Stormwalker|Fragment der Feuerlande",
    } } end },
  { name = "Düsterbruch: Ost", ort = "Düsterbruch", fluegel = "Ost", raeume = "", wesen = "11452,11453,11457,11461,11465,11490,11491,11492,13197,13276,13280,14327,14349,14354", ebenen = { 5, 6 }, instanz = 429, von = 54, bis = 60, ab = 0, leute = 5, dauer = "", karte = "DireMaul", etagen = { "Eingang und oberer Gang", "Garten und Alzzins Schrein" },
    mehr = function() return { tipps = { "Pusillin hat den Mondsichelschlüssel.", "Räumt die Rampe leer, bevor ihr Alzzin angreift." },
    bosse = {
      { nr = 14354, name = "Pusillin", stufe = "57", pos = "1,12.2,31", kampf = { 2792 }, beute = "18316:0,18320:68", a = "Der Wichtel läuft euch davon. Sprecht ihn immer wieder an, am Ende kämpft er mit vier Wichteln.", t = "Halte ihn und seine Wichtel fest.", s = "Erst die vier Wichtel. Unterbrich seine Feuerbälle.", h = "Am Anfang bekommen viele Schaden." },
      { nr = 11490, name = "Zevrim Dornhuf", stufe = "57", pos = "2,57.5,74.6", kampf = { 343 }, beute = "18313:3,18323:13,18319:68,18308:1032,18306:400", a = "Er holt einen von euch auf seinen Altar. Der verliert dann schnell Leben.", s = "Bleib weit weg von ihm, wenn du kannst.", h = "Heile sofort den, der auf dem Altar liegt." },
      { nr = 13280, name = "Hydrobrut", stufe = "57", pos = "2,56.5,68.5", kampf = { 344 }, beute = "18322:1032,18317:1503,18324:71,18305:3,18307:400", a = "Räumt erst rund um das Wasser alles weg. Sie ruft kleine Wassergeister.", t = "Sprich mit den anderen ab, ob ihr erst die Kleinen oder erst sie besiegt.", h = "Die Kleinen schaden mehr, als man denkt." },
      { nr = 14327, name = "Lethtendris", stufe = "57", pos = "1,42.6,48.2", kampf = { 345 }, beute = "18325:1032,18311:1493,18301:400,18302:1503,18354:1503", a = "Erst ihr Wichtel, dann sie.", t = "Hol den Wichtel vom Heiler weg.", s = "Unterbrich ihre Blitze. Wer Flüche entfernen kann, tut das.", h = "Ihre Schattenblitze treffen alle." },
      { nr = 11492, name = "Alzzin der Wildformer", stufe = "58", pos = "2,55.4,26.9", kampf = { 346 }, beute = "18309:1032,18310:399,18312:3,18314:1503,18315:1503,18318:68,18321:1115,18326:3,18327:400,18328:400", a = "Er verwandelt sich mehrmals. Hat er noch ein Drittel Leben, kommen viele Helfer.", t = "Nach jeder Verwandlung musst du ihn neu zu dir holen.", s = "Warte nach jeder Verwandlung kurz. Kommen die Helfer, nimm Flächenangriffe.", h = "Als Wolf schlägt er am härtesten." },
      { nr = 16097, name = "Isalien", stufe = "60", selten = true, pos = "", kampf = { 3759 }, beute = "22314:1031,22472:1032,22315:1115,22304:400,22401:2,22345:64", a = "Sie kommt nur mit dem Räuchergefäß der Beschwörung, dort wo Alzzin stand.", t = "Halte auch ihren Hippogryph fest.", s = "Erst der Hippogryph. Unterbrich ihre Heilung." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "5526|N|0|0|0|56|60|5527|0|0|0|1450|51.7|45.1|Rabine Saturna|Die Splitter der Teufelsranke",
      "7441|N|0|0|0|54|58||1|0|0|1444|76.9|37.4|Azj'Tordin|Pusillin und der Älteste Azj'Tordin",
      "7463|N|128|0|0|60|60||1|1|0|0|0|0|Hüter des Wissens Lydros|Arcane Erfrischung",
      "7488|A|0|0|0|54|57||1|0|0|1444|30.4|46.2|Latronicus Moonspear|Lethtendris' Netz",
      "7489|H|0|0|0|54|57||1|0|0|1444|76.2|43.8|Talo Thornhoof|Lethtendris' Netz",
      "7581|N|256|0|0|60|60||1|0|0|1419|34.1|50.1|Daio der Klapprige|Das Fundament des Gefängnisses",
      "8967|N|0|0|0|58|60|8962,8963,8964,8965|0|0|0|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett",
      "8990|N|0|0|0|58|60|8985,8986,8987,8988|0|0|0|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett",
      "96076|N|0|0|0|60|60||0|0|0|1434|28.5|75.9|Pix Xizzix|Gefragt: Uralte Elfenkuriositäten",
    } } end },
  { name = "Düsterbruch: West", ort = "Düsterbruch", fluegel = "West", raeume = "", wesen = "11467,11469,11470,11471,11472,11473,11475,11476,11477,11486,11487,11488,11489,11496,14308,14368,14369,14371,14381,14382,14383,14398,14690,16032", ebenen = { 2, 3, 4 }, instanz = 429, von = 56, bis = 60, ab = 0, leute = 5, dauer = "", karte = "DireMaul", etagen = { "Der große Hof", "Der Gang am Hof", "Gefängnis und Bibliothek" },
    mehr = function() return { tipps = { "Schaltet alle Kristalle aus, sonst kommt ihr nicht an Immol'thar heran.", "Dazu besiegt ihr die Gegner, die um jeden Kristall stehen." },
    vorher = { { nr = 18249, name = "Mondsichelschlüssel", muss = true, wozu = "Öffnet die Türen in West und Nord. Einer mit Schlüssel genügt.", schritte = { { "Geh nach Düsterbruch: Ost und jage dort den Wichtel Pusillin, er hat den Schlüssel.", "1444|59.2|45.1", 18249 } } } },
    bosse = {
      { nr = 11489, name = "Tendris Wucherborke", stufe = "60", pos = "1,33.2,53", kampf = { 350 }, beute = "18390:1032,18393:68,18352:67,18353:1493", a = "Räumt erst alle Baumwesen im Hof weg, sonst ruft er sie alle.", t = "Halte ihn weg von allen, die zaubern.", s = "Er wirft alle in der Nähe um.", h = "Seine Wurzeln kann man nicht entfernen. Bleib auf Abstand." },
      { nr = 11488, name = "Illyanna Rabeneiche", stufe = "60", pos = "1,20.2,81.2", kampf = { 347 }, beute = "18383:3,18386:400,18347:79,18349:68", a = "Sie schießt aus der Ferne. Steht alle dicht bei ihr, dann kann sie es nicht.", t = "Halte sie und ihren Bären zusammen.", s = "Erst sie, dann der Bär. Pass auf ihre Feuerfalle auf.", h = "Ihre Falle und ihre Pfeile treffen alle." },
      { nr = 11467, name = "Tsu'zee", stufe = "59", selten = true, pos = "", kampf = { 2794 }, beute = "18387:400,18345:1503,18346:400", a = "Sie ist selten. Sie betäubt den Tank und springt dann auf andere.", t = "Lass sie nie hinter dich.", s = "Warte, bis der Tank sie sicher hat.", h = "Entferne die Blendung, wenn du kannst." },
      { nr = 11487, name = "Magister Kalendris", stufe = "60", pos = "2,29.4,43.6", kampf = { 348 }, beute = "18374:1032,18397:1503,18371:1503,18350:400,18351:3", a = "Er übernimmt einen von euch. Haltet den nur fest.", t = "Unterbrich seine Gedankenzauber.", s = "Unterbrich seine Gedankenzauber.", h = "Heile den Übernommenen wieder voll, sobald er frei ist." },
      { nr = 11496, name = "Immol'thar", stufe = "61", pos = "3,35,57.6", kampf = { 349 }, beute = "18377:1032,18379:68,18381:1503,18391:1032,18385:400,18384:3,18389:400,18394:68,18372:1501,18370:1503", a = "Er ruft Augen und zieht euch in die Mitte. Bei halbem Leben wird er wütend.", t = "Zieht er dich zu sich, hol ihn gleich zurück. Heb dir Schutz für das Ende auf.", s = "Einer kümmert sich nur um die Augen.", h = "Spare Mana für die zweite Hälfte." },
      { nr = 14506, name = "Lord Hel'nurath", stufe = "62", selten = true, pos = "", kampf = { 2793 }, beute = "18755:13,18756:67,18754:3,18757:400", a = "Nur für die Pferde-Quest der Hexenmeister. Erst kommen viele Dämonen, dann er.", t = "Sammle die Dämonen ein.", s = "Erst er, nicht das Pferd.", h = "Es dauert lange. Halte den Hexenmeister am Leben, sonst beginnt alles neu." },
      { nr = 11486, name = "Prinz Tortheldrin", stufe = "61", pos = "3,59.9,23.5", kampf = { 361 }, beute = "18382:400,18395:1503,18380:3,18378:68,18396:399,18392:1501,18376:1115,18375:1032,18388:13,18373:1032", a = "Er steht in der Bibliothek. Er stößt den Tank weg und greift danach andere an.", t = "Kämpfe in einer Ecke. Stößt er dich weg, hol ihn gleich zurück.", s = "Stößt er den Tank weg, warte kurz.", h = "Er kann deine Zauber unterbrechen." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "5247|A|0|0|0|53|57|5246|0|0|0|1423|46.5|16|Aurora Skycaller|Fragmente der Vergangenheit",
      "7461|N|0|0|0|56|60||1|1|0|0|0|0|Uralte Shen'dralar|Der innere Wahnsinn",
      "7462|A|0|0|0|56|60|7461|1|1|0|0|0|0|Uralte Shen'dralar|Der Schatz der Shen'dralar",
      "7481|H|0|0|0|54|60||1|0|0|1444|74.4|44|Sage Korolusk|Elfische Legenden",
      "7482|A|0|0|0|54|60||1|0|0|1444|31.6|43.5|Gelehrter Runethorn|Elfische Legenden",
      "7508|N|3|0|0|60|60|7507|0|2|0|0|0|0|Eine stumpfe und glanzlose Elfenklinge|Das Schmieden von Quel'Serrar",
      "7509|N|3|0|0|60|60|7508|0|1|0|0|0|0|Hüter des Wissens Lydros|Das Schmieden von Quel'Serrar",
      "7631|N|256|0|0|60|60|a,7629,7630|0|0|0|1428|12.7|31.6|Mor'zul Bloodbringer|Schreckensross von Xoroth",
      "7643|A|2|0|0|60|60|7642|0|0|0|1453|48.4|50.2|Lord Grayson Shadowbreaker|Der uralte Pferdegeist",
      "7644|A|2|0|0|60|60|7643|0|1|0|0|0|0|Uralter Pferdegeist|Gesegnetes Arkanitpferdegeschirr",
      "7649|N|0|164|300|60|60||0|2|0|0|0|0|Verzauberter Thoriumplattenpanzer|Verzauberter Thoriumplattenpanzer: Band I",
      "7650|N|0|164|300|60|60||0|2|0|0|0|0|Verzauberter Thoriumplattenpanzer|Verzauberter Thoriumplattenpanzer: Band II",
      "7651|N|0|164|300|55|60||0|2|0|0|0|0|Verzauberter Thoriumplattenpanzer|Verzauberter Thoriumplattenpanzer: Band III",
      "7703|N|0|0|0|56|60||0|1|0|0|0|0|Captain Kromcrush|Die offene Rechnung der Gordok",
      "7877|N|0|0|0|56|60|7461|1|1|0|0|0|0|Uralte Shen'dralar|Der Schatz der Shen'dralar",
      "8948|N|0|0|0|58|60|8947|0|0|0|1423|26.1|11.3|Anthion Harmon|Anthions alter Freund",
      "8950|N|0|0|0|58|60|8949|1|1|0|0|0|0|Falrin Treeshaper|Die Verzauberung des Aufhetzers",
      "98685|N|4|0|0|54|60||0|0|0|0|0|0||Libram of Binding",
    } } end },
  { name = "Düsterbruch: Nord", ort = "Düsterbruch", fluegel = "Nord", raeume = "", wesen = "11445,11446,11448,11450,11501,13036,13160,14321,14322,14323,14324,14325,14326,14338,14386", ebenen = { 1 }, instanz = 429, von = 56, bis = 60, ab = 0, leute = 5, dauer = "", karte = "DireMaul", etagen = { "Viertel der Gordok" },
    mehr = function() return { tipps = { "Die Wachen stoßen euch weg. Achtet darauf, was hinter euch steht." },
    vorher = { { nr = 18249, name = "Mondsichelschlüssel", muss = true, wozu = "Öffnet die Türen in West und Nord. Einer mit Schlüssel genügt.", schritte = { { "Geh nach Düsterbruch: Ost und jage dort den Wichtel Pusillin, er hat den Schlüssel.", "1444|59.2|45.1", 18249 } } } },
    bosse = {
      { nr = 14326, name = "Wache Mol'dar", stufe = "59", pos = "1,69.9,75.2", kampf = { 362 }, beute = "18494:68,18493:3,18496:400,18497:400,18498:79,18450:400,18451:1032,18458:68,18459:3,18460:13,18462:1101,18463:399,18464:1503", a = "Eine der drei Wachen. Er stößt euch weg und wird am Ende wütend.", t = "Steh mit dem Rücken zur Wand. Wird er wütend, nutze deinen Schutz.", s = "Aus der Ferne weit weg bleiben, er stürmt los und stößt weg.", h = "Heile vor allem den Tank." },
      { nr = 14322, name = "Stampfer Kreeg", stufe = "59", pos = "1,62,65.7", kampf = { 363 }, beute = "18425:1503", a = "Räumt erst rundherum alles weg. Sein Atem macht euch betrunken, dann trefft ihr kaum noch.", t = "Wird er wütend, nutze deinen Schutz.", s = "Aus der Ferne treffen dich Wirbel und Stampfen nicht.", h = "Wer nah dran steht, bekommt viel Schaden." },
      { nr = 14321, name = "Wache Fengus", stufe = "59", pos = "1,49.4,81.6", kampf = { 364 }, beute = "18494:68,18493:3,18496:400,18497:400,18498:79,18450:400,18451:1032,18458:68,18459:3,18460:13,18462:1101,18463:399,18464:1503", a = "Eine der drei Wachen. Er stößt euch weg und wird am Ende wütend.", t = "Steh mit dem Rücken zur Wand. Wird er wütend, nutze deinen Schutz.", s = "Aus der Ferne weit weg bleiben, er stürmt los und stößt weg.", h = "Heile vor allem den Tank." },
      { nr = 14323, name = "Wache Slip'kik", stufe = "59", pos = "1,27.7,58.8", kampf = { 365 }, beute = "18494:68,18493:3,18496:400,18497:400,18498:79,18450:400,18451:1032,18458:68,18459:3,18460:13,18462:1101,18463:399,18464:1503", a = "Eine der drei Wachen. Er läuft auf dem Gang unter den Rampen umher.", t = "Steh mit dem Rücken zur Wand. Wird er wütend, nutze deinen Schutz.", s = "Aus der Ferne weit weg bleiben, er stürmt los und stößt weg.", h = "Heile vor allem den Tank." },
      { nr = 14325, name = "Captain Kromcrush", stufe = "61", pos = "1,31.8,49.7", kampf = { 366 }, beute = "18503:3,18507:400,18502:1031,18505:1032", a = "Bei halbem Leben ruft er Helfer. Er macht euch Angst.", t = "Nimm die Helfer sofort an dich.", s = "Steh hinter ihm. Setze die Helfer außer Gefecht.", h = "Sein Schlag senkt, wie viel Heilung beim Tank ankommt." },
      { nr = 14324, name = "Cho'Rush der Beobachter", stufe = "60", pos = "1,31.2,25.4", kampf = { 367 }, beute = "18483:400,18484:399,18485:67,18490:1032", a = "Er steht beim König und heilt ihn. Besiegt ihn zuerst.", s = "Unterbrich erst seine Heilung, dann seine Gedankenschläge.", h = "Bleib weit weg, sonst macht er dir Angst." },
      { nr = 11501, name = "König Gordok", stufe = "62", pos = "1,31.9,25.9", kampf = { 368 }, beute = "18526:400,18525:1032,18527:68,18524:68,18521:3,18520:7,18522:1503,18523:1503", a = "Erst Cho'Rush, dann der König. Sein Stampfen betäubt alle in der Nähe.", t = "Halte den König fest, während die anderen Cho'Rush besiegen.", h = "Bleib weit weg. Der Tank braucht dich am meisten." },
    },
    beute = "18528:1032,18529:3,18500:1503,18537:1503,18533:3,18495:400,18534:1493,18499:67,18532:400,18530:68,18531:1091,18479:68,18480:3,18478:1032,18476:1032,18475:400,18482:13,18477:1032,18481:1091",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "1318|N|0|0|0|56|60||0|0|0|0|0|0||Die offene Rechnung der Gordok",
      "5518|N|0|0|0|56|60||1|1|0|0|0|0|Knot Thimblejack|Der Ogeranzug der Gordok",
      "5525|N|0|0|0|57|60||1|1|0|0|0|0|Knot Thimblejack|Befreit Knot!",
      "5528|N|0|0|0|57|60||1|1|0|0|0|0|Stampfer Kreeg|Der Gordokgeschmackstest",
      "7481|H|0|0|0|54|60||1|0|0|1444|74.4|44|Sage Korolusk|Elfische Legenden",
      "7482|A|0|0|0|54|60||1|0|0|1444|31.6|43.5|Gelehrter Runethorn|Elfische Legenden",
      "7498|N|8|0|0|54|60||0|2|0|0|0|0|Garona: Eine Studie über Heimlichkeit und Verrat|Garona: Eine Studie über Heimlichkeit und Verrat",
      "7499|N|1|0|0|54|60||0|2|0|0|0|0|Kodex der Verteidigung|Kodex der Verteidigung",
      "7500|N|128|0|0|54|60||0|2|0|0|0|0|Das Arkanistenkochbuch|Das Arkanistenkochbuch",
      "7501|N|2|0|0|54|60||0|2|0|0|0|0|Vom Licht und wie man es schwingt|Vom Licht und wie man es schwingt",
      "7502|N|256|0|0|54|60||0|2|0|0|0|0|Schatten einspannen|Schatten einspannen",
      "7503|N|4|0|0|54|60||0|2|0|0|0|0|Das größte Volk von Jägern|Das größte Volk von Jägern",
      "7504|N|16|0|0|54|60||0|2|0|0|0|0|Heiliger Fleischklops: Was das Licht Dir nicht erzählt|Heiliger Fleischklops: Was das Licht Dir nicht erzählt",
      "7505|N|64|0|0|54|60||0|2|0|0|0|0|Frostschock und Du|Frostschock und Du",
      "7506|N|1024|0|0|54|60||0|2|0|0|0|0|Der Smaragdgrüne Traum|Der Smaragdgrüne Traum",
      "7507|N|3|0|0|60|60||0|2|0|0|0|0|Nostros Kompendium des Drachentötens|Nostros Kompendium",
      "7703|N|0|0|0|56|60||0|1|0|0|0|0|Captain Kromcrush|Die offene Rechnung der Gordok",
      "8949|N|0|0|0|58|60|8948|1|1|0|0|0|0|Falrin Treeshaper|Falrins Rachefeldzug",
    } } end },
  { name = "Untere Blackrockspitze", ort = "Blackrockspitze", fluegel = "Unten", raeume = "Hordemar;Mok'Doom;Tazz'Al;Skitterweb;Lagerhaus;Storehouse;Kammer der Schlachten;Chamber of Battle;Spitzenthron;Spire Throne;Halycon", wesen = "9196,9197,9198,9199,9200,9201,9216,9217,9218,9219,9236,9237,9239,9240,9241,9260,9263,9264,9265,9266,9267,9268,9269,9568,9583,9596,9692,9693,9696,9701,9716,9717,9718,9736,10177,10220,10221,10257,10374,10375,10376,10596", instanz = 229, von = 55, bis = 60, ab = 0, leute = 5, dauer = "", karte = "BlackrockSpire", etagen = { "Tazz'Alor", "Skitterwebtunnel", "Mok'Doom", "Hordemar", "Halycons Hort und Lagerhaus", "Kammer der Schlachten" },
    mehr = function() return { tipps = { "Viele Seltene stehen in normalen Gruppen. Setzt die anderen außer Gefecht und besiegt den Seltenen zuerst." },
    bosse = {
      { nr = 10263, name = "Brennende Teufelswache", stufe = "", selten = true, pos = "", kampf = {  }, beute = "13181:400,13182:399", a = "Selten. Die Hexenmeister am Anfang rufen sie manchmal statt eines Wichtels." },
      { nr = 9219, name = "Metzger der Felsspitzoger", stufe = "57", selten = true, pos = "", kampf = {  }, beute = "12608:400,13286:79", a = "Selten. Er steht in der Gruppe vor Hochlord Omokk und schlägt härter als die anderen.", s = "Setze die anderen außer Gefecht, erst er." },
      { nr = 9218, name = "Kampflord der Felsspitzoger", stufe = "58", selten = true, pos = "", kampf = {  }, beute = "13284:68,13285:71", a = "Selten. Er steht in einer Gruppe vor Hochlord Omokk und schlägt härter als die anderen.", s = "Setze die Zauberer außer Gefecht, erst er." },
      { nr = 9217, name = "Maguslord der Felsspitzoger", stufe = "58", selten = true, pos = "", kampf = {  }, beute = "13283:1503,13282:400,13261:1503", a = "Selten. Er steht in einer Gruppe vor Hochlord Omokk und verwandelt euch.", s = "Unterbrich ihn.", h = "Befreie Verwandelte, wenn du Magie bannen kannst." },
      { nr = 9196, name = "Hochlord Omokk", stufe = "59", pos = "3,35.1,55.3", kampf = { 267 }, beute = "13166:3,13167:1091,13168:3,13169:1032,13170:400,16670:68", a = "Setzt seine Helfer außer Gefecht. Zwischendurch wird er wütend.", t = "Steh mit dem Rücken zur Wand, er stößt dich weg.", s = "Steh nie vor ihm.", h = "Wird er wütend, braucht der Tank viel Heilung." },
      { nr = 9236, name = "Schattenjägerin Vosh'gajin", stufe = "58", pos = "2,55.6,72", kampf = { 268 }, beute = "13255:68,12626:400,16712:1032,13257:1032,12651:13,12653:13", a = "Zwei Priester stehen bei ihr. Setzt beide außer Gefecht. Sie verhext euch.", t = "Zieh sie von der Gruppe weg.", s = "Geht nur ein Priester außer Gefecht, erst den anderen. Wer Flüche entfernen kann, tut das." },
      { nr = 9237, name = "Kriegsmeister Voone", stufe = "59", pos = "1,52.9,53.2", kampf = { 269 }, beute = "13177:1503,13179:68,16676:68,12582:1501,22231:400,13173:13", a = "Er trifft alle, die vor ihm stehen.", t = "Zieh ihn weg und stell dich an eine Wand.", s = "Steh hinter ihm." },
      { nr = 16080, name = "Mor Grayhoof", stufe = "60", selten = true, pos = "", kampf = { 3761 }, beute = "22306:400,22319:1503,22322:1115,22325:1032,22398:1024", a = "Er kommt nur mit dem Räuchergefäß der Beschwörung in Voones Raum. Er verwandelt sich oft.", t = "Hol ihn nach jeder Verwandlung zurück.", s = "Geh aus dem Wirbelsturm. Unterbrich seine Heilung.", h = "Geh aus dem Wirbelsturm." },
      { nr = 9596, name = "Bannok Grimmaxt", stufe = "59", selten = true, pos = "", kampf = {  }, beute = "12634:68,12637:3,12621:79", a = "Selten. Er sitzt oder schläft zwischen den Orczelten, leicht zu übersehen.", s = "Setze die anderen Orcs außer Gefecht, erst er." },
      { nr = 10596, name = "Mutter Glimmernetz", stufe = "59", pos = "2,65,74.4", kampf = { 270 }, beute = "13244:68,16715:1032,13213:1503,13183:1115", a = "Die große Spinne betäubt und vergiftet euch.", t = "Dreh sie weg. Bau viel Vorsprung auf, sie betäubt dich.", s = "Steh hinter ihr oder weit weg.", h = "Bleib weit weg. Ist der Tank betäubt, heile mehr." },
      { nr = 10376, name = "Kristallfangzahn", stufe = "60", selten = true, pos = "", kampf = {  }, beute = "13185:400,13184:1032,13218:1501", a = "Selten. Ist die Spinne besiegt, kommen vier kleine heraus.", h = "Achte auf alle, wenn die Kleinen kommen." },
      { nr = 10584, name = "Urok Schreckensbote", stufe = "60", pos = "4,45.4,55.5", kampf = { 271 }, beute = "13258:1032,13259:3,22232:68,13178:1503,13053:7", a = "Nur mit Omokks Kopf und einer groben Pike: Erst kommen viele Oger, dann er.", t = "Sammle die Oger ein. Er macht Angst.", s = "Setze möglichst viele Oger außer Gefecht." },
      { nr = 9736, name = "Rüstmeister Zigris", stufe = "59", pos = "5,54.8,83.8", kampf = { 272 }, beute = "13252:1032,13253:400,16673:68,16680:68,16683:400,16696:400,16703:400,16713:1032,16735:3,16716:1032", a = "Seine Bombe betäubt alle, die dicht stehen. Steht weit auseinander." },
      { nr = 10220, name = "Halycon", stufe = "59", pos = "5,39.3,84.3", kampf = { 274 }, beute = "13212:1503,13211:68,13210:1032,22313:400", a = "Bei Halycon sind viele Welpen. Gleich danach kommt Gizrul.", t = "Zieh Halycon von der Gruppe weg.", s = "Erst die Welpen.", h = "Spare Mana, gleich kommt der nächste Boss." },
      { nr = 10268, name = "Gizrul der Geifernde", stufe = "60", pos = "5,39.3,84.3", kampf = { 273 }, beute = "13206:400,13205:67,13208:1032,16718:1032", a = "Er kommt kurz nach Halycon. Esst und trinkt sofort.", t = "Wird er wütend, nutze deinen Schutz.", h = "Sein Biss schadet dem Tank weiter. Heile dagegen an." },
      { nr = 9718, name = "Ghok Haudrauf", stufe = "59", selten = true, pos = "", kampf = {  }, beute = "13203:400,13204:1115,13198:1101", a = "Selten. Setzt seine zwei Helfer außer Gefecht und besiegt erst ihn." },
      { nr = 9568, name = "Oberanführer Wyrmthalak", stufe = "60", pos = "6,56,55.3", kampf = { 275 }, beute = "13161:1493,13162:3,13163:7,13164:1503,16679:68,22321:1503,13143:1503", a = "Bei halbem Leben kommen Helfer. Er trifft alle, die vor ihm stehen.", t = "Stell dich an die Wand hinter ihm. Nimm später die Helfer an dich.", s = "Steh hinter ihm oder weit weg.", h = "Spare Mana für die zweite Hälfte." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "4701|A|0|0|0|55|59||1|0|0|1428|85.8|69|Helendis Riverhorn|Stellt sie ab",
      "4724|H|0|0|0|55|59||1|0|0|1418|6|47.7|Galamav der Schütze|Die Herrin der Meute",
      "4729|N|0|0|0|55|59||0|0|0|1428|65.9|21.9|Kibler|Kiblers Exotische Tiere",
      "4742|N|0|0|0|57|60||1|1|0|0|0|0|Spitzel der Schmetterschilde|Siegel des Aufstiegs",
      "4765|A|0|0|0|57|60|4764|0|0|0|1428|84.8|69.1|Mayara Brightwing|Lieferung an Ridgewell",
      "4769|H|0|0|0|57|60||1|0|4768|1458|50.1|68|Apothekerin Zinge|Vivian Lagrave und die Darkstone-Schrifttafel",
      "4788|N|0|0|0|40|58|5065|1|0|0|1446|66.9|24|Ausgrabungsleiter Ironboot|Die letzten Schrifttafeln",
      "4862|N|0|0|0|55|59||1|0|0|1428|65.9|21.9|Kibler|Be-Öh-Es-Eh",
      "4866|N|0|0|0|55|60||1|0|0|1428|65|23.8|Struppiger John|Muttermilch",
      "4867|N|0|0|0|55|60||0|1|0|0|0|0|Warosh|Urok Schreckensbote",
      "4903|H|0|0|0|55|60||0|0|0|1418|5.8|47.5|Kriegsherr Goretooth|Befehl des Kriegsherrn",
      "4981|H|0|0|0|55|59||1|0|0|1418|5.9|47.6|Lexlort|Agentin Bijou",
      "4982|H|0|0|0|55|59|4981|1|1|0|0|0|0|Bijou|Bijous Habseligkeiten",
      "4983|H|0|0|0|55|59|4982|0|1|0|0|0|0|Bijou|Bijous Aufklärungsbericht",
      "5001|A|0|0|0|55|59||1|1|0|0|0|0|Bijou|Bijous Habseligkeiten",
      "5002|A|0|0|0|55|59|5001|0|1|0|0|0|0|Bijou|Nachricht an Maxwell",
      "5081|A|0|0|0|55|60|5002|1|0|0|1428|84.7|69|Marshal Maxwell|Maxwells Mission",
      "5089|A|0|0|0|55|60||0|2|0|0|0|0|General Drakkisaths Befehl|General Drakkisaths Befehl",
      "5306|N|0|164|250|50|60||1|0|0|1452|61.3|37.1|Kilram|Schlangenstein der Schattenjägerin",
      "8966|N|0|0|0|58|60|8962,8963,8964,8965|0|0|0|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett",
      "8989|N|0|0|0|58|60|8985,8986,8987,8988|0|0|0|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett",
      "8994|N|0|0|0|58|60|8989,8990,8991,8992|0|0|0|0|0|0|Bodley|Letzte Vorbereitungen",
      "98325|H|0|0|0|55|60||0|0|0|1418|5.8|47.5|Kriegsherr Goretooth|Blut und Donner",
    } } end },
  { name = "Obere Blackrockspitze", ort = "Blackrockspitze", fluegel = "Oben", raeume = "Halle der Bindung;Hall of Binding;Krähenhorst;Rookery;Schwarzfausthalle;Halle der Blackhand;Hall of Blackhand;Stadion;stadion;Stadium;Dragonspire;Drachenspitz;Schmelzofen;Furnace", wesen = "9096,9816,9817,9818,9819,10083,10299,10316,10363,10430,10509,10740,10762,10799,10814,10899,15560", instanz = 229, von = 59, bis = 60, ab = 0, leute = 10, dauer = "", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Einer von euch braucht das Siegel des Aufstiegs für die Tür.", "Stellt am besten zwei Tanks." },
    vorher = { { nr = 12344, name = "Siegel des Aufstiegs", muss = true, wozu = "Öffnet die Tür nach oben. Einer mit Siegel genügt.", q = { A = "4742,4743", H = "4742,4743" } } },
    bosse = {
      { nr = 9816, name = "Feuerwache Glutseher", stufe = "60", pos = "", kampf = { 3062 }, beute = "12905:400,12926:1503,12927:1032,12929:1503,16672:68", a = "Klickt zu dritt den Altar an. Erst kommen mehrere Gruppen Wärter, dann er.", t = "Halte ihn weg von allen, die weiter hinten stehen.", s = "Wärter mit Flächenangriffen. Bleib dann weg von seiner Feuerwelle.", h = "Bleib weit weg. Wer nah dran ist, braucht dich." },
      { nr = 10264, name = "Solakar Feuerkrone", stufe = "60", ohne = true, pos = "", kampf = {  }, beute = "12589:400,12603:1032,12606:1032,12609:400,16695:400", a = "Er kommt im Raum mit den Dracheneiern, wenn ihr dort das Ereignis startet.", t = "Kämpfe an der Wand, wo er kommt. Nimm die Helfer an dich.", s = "Neue Helfer zuerst.", h = "Bleib weg von seinem Stampfen." },
      { nr = 10899, name = "Goraluk Hammerbruch", stufe = "61", ohne = true, pos = "", kampf = {  }, beute = "18048:1115,13498:3,18047:68,13502:3", a = "Sein Schlag betäubt den Tank. Ein zweiter Tank springt dann ein.", t = "Ist der andere betäubt, übernimm sofort.", h = "Ist der Tank betäubt, heile mehr." },
      { nr = 10509, name = "Jed Runenblick", stufe = "59", selten = true, pos = "", kampf = {  }, beute = "12604:400,12605:400,12930:1503", a = "Er ist selten und läuft im Raum von Goraluk umher.", t = "Kämpfe an einer Wand." },
      { nr = 10339, name = "Gyth", stufe = "62", pos = "", kampf = { 3063 }, beute = "12952:3,12953:68,12960:1032,16669:68,22225:400", a = "Der Drache von Rend Blackhand. Bei wenig Leben trennen sich beide. Dann erst Gyth besiegen.", t = "Einer hält Gyth, der andere Rend.", s = "Steh hinter ihm, er speit Feuer und Säure." },
      { nr = 10429, name = "Kriegshäuptling Rend Blackhand", stufe = "62", pos = "", kampf = { 3063 }, beute = "12583:1031,12587:1032,12590:1501,12935:3,12936:3,12939:399,12940:399,16733:3,18102:400,18103:1503,18104:68,22247:400", a = "Erst kommen viele Drachengegner, dann er mit Gyth. Mit dem Siegel ruft ihr Vaelstrasz zu Hilfe.", t = "Halte ihn weg von Gyth.", s = "Erst Gyth, dann Rend. Geh weg, wenn er wirbelt.", h = "Teilt euch auf, je ein Heiler für einen Tank." },
      { nr = 10430, name = "Die Bestie", stufe = "62", pos = "", kampf = { 3068 }, beute = "12709:1501,12963:1032,12964:68,12965:400,12966:1032,12967:400,12968:400,12969:1091,16729:3,22311:400", a = "Räumt erst den Raum leer, auch die versteckten Meuchelmörder. Sie stürmt auf euch los und macht Angst.", t = "Steh mit dem Rücken zur Wand.", s = "Bleib ganz weit weg.", h = "Heile sofort den, auf den sie losstürmt." },
      { nr = 16042, name = "Lord Valthalak", stufe = "62", selten = true, pos = "", kampf = { 3070 }, beute = "22335:1493,22336:67,22337:400,22339:1503,22340:1503,22342:400,22343:68,22302:400", a = "Er kommt nur mit dem Räuchergefäß der Beschwörung im Raum der Bestie.", t = "Halte ihn in der Mitte. Am Ende wird es hart.", s = "Seine Helfer sofort besiegen, ihr Zauber tötet sonst einen von euch.", h = "Am Ende treffen Schattenblitze alle." },
      { nr = 10363, name = "General Drakkisath", stufe = "62", pos = "", kampf = { 3069 }, beute = "13141:1503,13098:1503,13142:3,12602:67,22253:1503,22267:400,22269:400,22268:1503,16730:3,16726:3,16674:68,16666:68,16706:1032,16721:1032,16688:400,16690:400,16700:400,12592:7", a = "Besiegt erst seine zwei Wachen. Einer von euch lockt ihn so lange weg.", t = "Dreh ihn zur Wand. Setzt er den Tank außer Gefecht, übernimmt der andere.", s = "Erst die Wachen. Steh später hinter ihm.", h = "Heile den nicht, der ihn weglockt, sonst kommt er zurück." },
    },
    beute = "16696:400,16713:1032,16735:3,16717:1032,16673:68,16680:68,16703:400,16683:400,16710:1032,16716:1032",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "4734|N|0|0|0|57|60|4810|0|0|0|1428|65.2|24|Tinkee Steamboil|Ei-Frosten",
      "4735|N|0|0|0|57|60|4734|0|0|0|1428|65.2|24|Tinkee Steamboil|Eiersammlung",
      "4743|N|0|0|0|57|60|4742|0|1|0|0|0|0|Spitzel der Schmetterschilde|Siegel des Aufstiegs",
      "4764|A|0|0|0|57|60||1|0|0|1428|84.8|69.1|Mayara Brightwing|Doomriggers Schnalle",
      "4766|A|0|0|0|57|60||1|0|4764|1453|76.9|47.8|Graf Remington Ridgewell|Mayara Brightwing",
      "4768|H|0|0|0|57|60||1|0|0|1418|2.9|47.8|Schattenmagierin Vivian Lagrave|Die Darkstone-Schrifttafel",
      "4907|N|0|0|0|57|60|4810|1|0|4734|1452|61.6|38.6|Felnok Steelspring|Tinkee Steamboil",
      "4974|H|0|0|0|55|60|4941|1|0|0|1454|31.7|37.8|Thrall|Für die Horde!",
      "5047|N|0|0|0|55|60||0|1|0|0|0|0|Pip Quickwit|Pip Quickwit, zu Euren Diensten!",
      "5102|A|0|0|0|55|60|5089|1|0|0|1428|84.7|69|Marshal Maxwell|General Drakkisaths Niedergang",
      "5103|N|0|164|270|55|60||1|1|0|0|0|0|Menschliche Überreste|Heißer, feuriger Tod",
      "5124|N|0|164|275|55|60|5103|1|0|0|1452|61|38.8|Malyfous Darkhammer|Feurige Plattenstulpen",
      "5127|N|0|164|270|55|60|5126|0|0|0|1452|63.8|73.8|Lorax|Die Dämonenschmiede",
      "5160|N|0|0|0|57|60||0|1|0|0|0|0|Awbee|Die oberste Beschützerin",
      "5166|N|0|0|0|57|60|5164|1|0|0|1422|39.4|66.6|Verzeichnis der Abtrünnigen|Brustplatte des Chromatischen Drachenschwarms",
      "5167|N|0|0|0|57|60|5164|1|0|0|1422|39.4|66.6|Verzeichnis der Abtrünnigen|Beinplatten des chromatischen Widersetzers",
      "6502|A|0|0|0|50|60|6501|1|0|0|1452|54.5|51.2|Haleh|Drachenfeueramulett",
      "6569|H|0|0|0|55|60|6568|1|0|0|1422|50.8|77.8|Myranda die Vettel|Oculus-Illusionen",
      "6602|H|0|0|0|55|60|6601|1|0|0|1443|54|2|Rexxar|Blut des schwarzen Großdrachen-Helden",
      "6821|N|0|0|0|56|60|a,6804,6805|1|0|0|1447|79.3|73.7|Fürst Hydraxis|Auge des Glutsehers",
      "7761|N|0|0|0|55|60||0|2|0|0|0|0|Blackhands Befehl|Blackhands Befehl",
      "8961|N|0|0|0|58|60|8960,9032|1|0|0|0|0|0|Bodley|Die drei Könige der Flammen",
      "8995|N|0|0|0|58|60|8994|0|0|0|0|0|0|Bodley|Mea Culpa, Lord Valthalak",
      "8996|N|0|0|0|58|60|8995|1|1|0|0|0|0|Geist von Lord Valthalak|Rückkehr zu Bodley",
      "96075|N|0|0|0|60|60||0|0|0|1434|28.5|75.9|Pix Xizzix|Gefragt: Akten vom Blackrock",
    } } end },
  { name = "Stratholme: Lebende", ort = "Stratholme", fluegel = "Lebende", raeume = "Haupttor;Main Gate;Marktgasse;Market Row;Feststraße;Festival Lane;Königsplatz;King's Square;Kreuzzüglerplatz;Crusaders' Square;Alonsus;Halle der Lichter;Hall of Lights;Scharlachrote Bastion;Scarlet Bastion;Purpurthron;Crimson Throne;Der Hort;The Hoard", wesen = "10418,10419,10421,10422,10424,10811,10812,10997,11032,11043,11082", ebenen = { 1 }, instanz = 329, von = 58, bis = 60, ab = 0, leute = 5, dauer = "", karte = "Stratholme", etagen = { "Viertel der Lebenden" },
    mehr = function() return { tipps = { "In Briefkästen stecken Untote. Der dritte ruft den Postmeister.", "Klickt keine Muster am Boden an, sie rufen Gegner." },
    bosse = {
      { nr = 10393, name = "Skul", stufe = "58", selten = true, pos = "1,81.5,43.8", kampf = { 2799 }, beute = "13394:3,13396:400,13395:1032", a = "Selten. Er steht nahe am Haupttor.", s = "Unterbrich ihn, so oft es geht." },
      { nr = 10516, name = "Der Unverziehene", stufe = "57", pos = "1,72.9,19.3", kampf = { 472 }, beute = "13405:3,13404:1032,13408:79,13409:400,16717:1032", a = "Mit ihm kommen schwache Helfer. Besiegt erst die, dann ihn.", s = "Erst die Helfer.", h = "Am Anfang bekommen mehrere Schaden." },
      { nr = 10558, name = "Herdsinger Forresten", stufe = "57", selten = true, pos = "1,84.7,45.4", kampf = { 473 }, beute = "13378:1032,13379:1503,13384:3,13383:68,16682:400", a = "Selten. Sein Lied schläfert euch ein, seine Pfeile treffen mehrere. Steht weit auseinander.", t = "Wachst du auf, hol ihn gleich zurück." },
      { nr = 11143, name = "Postmeister Malown", stufe = "60", pos = "", kampf = { 2798 }, beute = "13392:1503,13388:400,13389:400,13391:400,13393:1091,13390:400", a = "Er kommt, wenn ihr den dritten Briefkasten öffnet, mit drei Untoten. Er macht Angst.", t = "Halte alle fest, das tut weh.", s = "Erst die Untoten, dann er. Wer Flüche entfernen kann, tut das." },
      { nr = 10808, name = "Timmy der Grausame", stufe = "58", pos = "", kampf = { 474 }, beute = "13400:3,13402:68,13401:1115,13403:400,16724:3", a = "Er rennt auf euch zu, wenn der Hof vor der Bastion leer ist.", h = "Wird er wütend, braucht der Tank mehr Heilung." },
      { nr = 11120, name = "Purpurroter Hammerschmied", stufe = "60", pos = "", kampf = { 2796 }, beute = "276403:1091,276404:1115,276419:1115", a = "Er kommt, wenn einer das Muster am Boden anklickt. Sagt vorher Bescheid." },
      { nr = 11032, name = "Malor der Eifrige", stufe = "60", pos = "", kampf = { 476 }, beute = "276398:1115,276399:3,276397:1091", a = "Zu ihm habe ich noch keine sicheren Tipps gefunden." },
      { nr = 10997, name = "Kanonenmeister Willey", stufe = "60", pos = "1,3.6,50.1", kampf = { 475 }, beute = "22403:1503,13380:13,13382:1503,18721:68,22407:1032,16708:1032,13381:3,22405:400,22404:1101,22406:1493", a = "Er ruft immer neue Helfer. Mit den Kanonenkugeln könnt ihr auf sie schießen.", t = "Nimm neue Helfer an dich.", s = "Bleib auf dem Boss oder schieß mit den Kanonen.", h = "Stell dich hinter eine Kanone." },
      { nr = 11058, name = "Ezra Grimm", stufe = "61", pos = "", kampf = { 2797 }, beute = "276396:1503,276395:400,276394:400", a = "Zu ihm habe ich noch keine sicheren Tipps gefunden." },
      { nr = 10811, name = "Archivar Galford", stufe = "60", pos = "1,27.1,75.1", kampf = { 477 }, beute = "13387:68,13386:400,18716:1032,16692:400,13385:1503", a = "Sein heißer Wind trifft jeden von euch. Steht weit auseinander.", t = "Trifft er dich, hol den Boss danach gleich zurück.", h = "Oft brennen mehrere. Achte auf alle." },
      { nr = 10813, name = "Balnazzar", stufe = "62", pos = "1,18.8,83.7", kampf = { 478 }, beute = "13353:1503,13348:7,13358:1032,13359:68,18718:3,18720:400,13360:1501,12103:1503,18717:1091,13369:400,16725:3", a = "Erst kämpft ihr gegen Dathrohan. Ist er fast besiegt, wird er zum Dämon Balnazzar.", t = "Kämpfe in der Mitte des Raums.", s = "Bleib weit weg, dann trifft dich seine Angst nicht.", h = "Er schläfert ein. Wecke andere, wenn du Magie bannen kannst." },
      { nr = 16101, name = "Jarien und Sothos", stufe = "", selten = true, pos = "", kampf = { 3760 }, beute = "22301:400,22327:1503,22328:3,22329:1503,22334:1503", a = "Sie kommen nur mit dem Räuchergefäß der Beschwörung in Balnazzars Raum.", h = "Der Tank bekommt zeitweise weniger Heilung ab." },
    },
    beute = "16710:1032",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "5212|N|0|0|0|55|60||1|0|0|1423|71.7|49.9|Betina Bigglezink|Das Fleisch lügt nicht",
      "5214|N|0|0|0|55|60||1|0|0|1423|70.9|48.4|Smokey LaRue|Der große Ezra Grimm",
      "5251|N|0|0|0|55|60||1|0|0|1423|71.6|50.1|Fürst Nicholas Zverenhoff|Der Archivar",
      "5262|N|0|0|0|55|60|5251|0|2|0|0|0|0|Kopf von Balnazzar|Die Wahrheit zeigt sich mit Macht",
      "5281|N|0|0|0|55|60||1|0|0|1423|69.9|53.7|Verwalter Alen|Die ruhelosen Seelen",
      "5282|N|0|0|0|55|60|5281|0|0|0|1423|11.4|26.6|Egan|Die ruhelosen Seelen",
      "5305|N|0|164|250|50|60||1|0|0|1452|61.3|37.1|Lilith die Liebliche|Süße Beschaulichkeit",
      "5848|N|0|0|0|52|60|5846|1|0|0|1422|65.8|75.4|Grafiker Renfray|Von Liebe und Familie",
      "7642|A|2|0|0|60|60|7641|0|0|0|1453|59.7|33.8|Grimand Elmore|Fünf Dinge",
      "8869|N|0|164|0|50|60||1|0|0|0|0|0||Süße Beschaulichkeit",
      "8968|N|0|0|0|58|60|8962,8963,8964,8965|0|0|0|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett",
      "8991|N|0|0|0|58|60|8985,8986,8987,8988|0|0|0|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett",
      "97179|H|2|0|0|60|60||0|0|0|1424|60.4|26.2|Ott|Materialsammlung",
    } } end },
  { name = "Stratholme: Untote", ort = "Stratholme", fluegel = "Untote", raeume = "Bediensteteneingang;Service Entrance;Ältestenplatz;Elders' Square;Spießrutenlauf;Gauntlet;Schlächterplatz;Slaughter Square;Schlachthaus;Slaughter House", wesen = "10398,10399,10400,10406,10407,10412,10413,10415,10416,10417,10435,10436,10437,10438,10440,10463,10464,10809,10917", ebenen = { 2 }, instanz = 329, von = 58, bis = 60, ab = 0, leute = 5, dauer = "", karte = "Stratholme", etagen = { "Viertel der Untoten" },
    mehr = function() return { tipps = { "Auf drei Türmen steht je ein Boss. Besiegt danach auch die Akolythen im Turm." },
    bosse = {
      { nr = 10437, name = "Nerub'enkan", stufe = "60", pos = "1,56.4,46.9", kampf = { 480 }, beute = "13529:67,16675:68,18738:13,18739:3,18740:400,13530:400,13531:1032,13532:68,13533:3", a = "Er steht auf einem Turm und ruft viele kleine Käfer. Danach die Akolythen im Turm besiegen.", t = "Bleib oben an der Rampe, wo dein Heiler dich sieht.", s = "Käfer mit Flächenangriffen.", h = "Stell dich so, dass du den Tank siehst." },
      { nr = 10809, name = "Steinbuckel", stufe = "60", selten = true, pos = "1,64.9,48.9", kampf = { 2800 }, beute = "13399:1101,13397:400,13954:1032", a = "Selten. Er zieht zwischen zwei Türmen umher.", t = "Er lässt dich stark bluten.", h = "Heile gegen die Blutung an." },
      { nr = 11121, name = "Schwertschmied der schwarzen Wache", stufe = "", pos = "", kampf = { 2795 }, beute = "276434:68,276456:67,276455:1032", a = "Er kommt, wenn einer das Muster am Boden anklickt. Sagt vorher Bescheid." },
      { nr = 10436, name = "Baroness Anastari", stufe = "59", pos = "1,74.9,46.8", kampf = { 479 }, beute = "16704:400,13534:400,18728:1503,18730:400,18729:13,13535:400,13537:1032,13538:68,13539:3", a = "Sie verschwindet in einem von euch. Schlagt den auf halbes Leben, dann kommt sie heraus.", t = "Danach hol sie gleich zurück.", s = "Beim Übernommenen vorsichtig schlagen, nur bis halbes Leben.", h = "Heile den Übernommenen danach wieder voll." },
      { nr = 10438, name = "Maleki der Leichenblasse", stufe = "61", pos = "1,68.2,19.9", kampf = { 481 }, beute = "18737:79,16691:400,13524:1503,18734:400,18735:400,13525:400,13526:1032,13527:3,13528:68", a = "Er schließt den Tank etwa 6 Sekunden in Eis ein und greift dann einen anderen an.", t = "Bist du frei, hol ihn sofort zurück.", s = "Unterbrich ihn, wenn er Leben saugt.", h = "Heile den, den er so lange angreift." },
      { nr = 10435, name = "Magistrat Barthilas", stufe = "58", pos = "1,65.3,75.5", kampf = { 482 }, beute = "18722:3,13376:400,18725:1031,18727:400,18726:1032,23198:1024", a = "Bei ihm gibt es den Schlüssel zur Stadt. Er stößt euch weg.", t = "Dreh ihn von der Gruppe weg und steh vor einer Wand.", h = "Manchmal bekommen alle Schaden." },
      { nr = 10439, name = "Ramstein der Verschlinger", stufe = "61", pos = "1,38.4,20.4", kampf = { 483 }, beute = "16737:3,13372:1493,13373:1503,13374:400,13375:67,13515:1503,18723:1503", a = "Räumt den Hof leer, dann kommt er. Er schlägt den Tank bewusstlos und greift den Nächsten an.", t = "Hol ihn danach sofort zurück.", s = "Halte dich etwas zurück, sonst läuft er zu dir.", h = "Heile sofort den, zu dem er läuft." },
      { nr = 10440, name = "Baron Rivendare", stufe = "62", pos = "1,37.2,19.9", kampf = { 484 }, beute = "13340:400,22408:400,22409:1032,13346:400,22412:400,13344:68,13349:1115,13361:399,13368:1501,22410:68,22411:3,13345:1503,16678:68,16687:400,16694:400,16709:1032,16668:68,16699:400,16719:1032,16728:3,16732:3,13505:7", a = "Geht alle zusammen hinein, die Tür fällt zu. Seine Aura schadet allen in der Nähe.", t = "Zieh ihn hinten rechts in die Ecke, weg von der Gruppe.", s = "Skelette zuerst, sie laufen zum Heiler. Steh hinter dem Baron.", h = "Steh links, weit weg von ihm. Der Tank bekommt zeitweise weniger Heilung ab." },
    },
    beute = "16710:1032",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "5125|N|0|0|0|55|60|5122|1|1|0|0|0|0|Aurius|Aurius' Abrechnung",
      "5213|N|0|0|0|55|60|5212|1|0|0|1423|71.7|49.9|Betina Bigglezink|Der aktive Wirkstoff",
      "5243|N|0|0|0|55|60||1|0|0|1423|71.9|48.3|Leonid Barthalomew der Geachtete|Häuser der Heiligen",
      "5263|N|0|0|0|55|60|5262|1|0|0|1423|71.6|50.1|Fürst Nicholas Zverenhoff|Übertroffen",
      "5307|N|0|164|250|50|60||1|0|0|1452|61.3|37.2|Seril Scourgebane|Verderbnis",
      "5463|N|0|0|0|57|60|5462|0|0|0|1423|71.9|48.3|Leonid Barthalomew der Geachtete|Menethils Geschenk",
      "5464|N|0|0|0|57|60|5463|0|1|0|0|0|0|Menethils Geschenk|Menethils Geschenk",
      "6163|H|0|0|0|56|60|a,6135,6136|1|0|0|1423|22.2|63.5|Nathanos Blightcaller|Ramstein",
      "7642|A|2|0|0|60|60|7641|0|0|0|1453|59.7|33.8|Grimand Elmore|Fünf Dinge",
      "8945|N|0|0|0|58|60|8929,8930|1|0|0|1423|26.1|11.3|Anthion Harmon|Die letzte Bitte eines toten Mannes",
      "8946|N|0|0|0|58|60|8945|0|1|0|0|0|0|Ysida Harmon|Lebensbeweis",
      "84330|N|2|0|0|54|59||0|0|0|1423|53.4|58.5|Orthas|Ein kleines bisschen Nekromantie",
      "97179|H|2|0|0|60|60||0|0|0|1424|60.4|26.2|Ott|Materialsammlung",
    } } end },
  { name = "Scholomance", ort = "Scholomance", bild = "ScholomanceOLD\\ScholomanceOld", instanz = 289, von = 58, bis = 60, ab = 0, leute = 5, dauer = "", karte = "ScholomanceOLD", etagen = { "Eingang", "Balkon und Aussichtsraum", "Beinhaus und obere Kammern", "Labor und untere Kammern" },
    mehr = function() return { tipps = { "Ihr braucht den Skelettschlüssel.", "Blutrippe hat den Schlüssel für den nächsten Raum.", "Gandling kommt erst, wenn die sechs Bosse in den Kammern besiegt sind." },
    vorher = { { nr = 13704, name = "Skelettschlüssel", muss = true, wozu = "Öffnet das Tor.", q = { A = "5066,5092,5097,5533,5537,5538,5801,5803,5505", H = "5093,5096,5098,838,964,5514,5802,5804,5511" } } },
    bosse = {
      { nr = 10506, name = "Kirtonos der Herold", stufe = "60", pos = "2,49.4,10.3", kampf = { 2805 }, beute = "13960:1503,13967:68,13969:68,14024:1501,13957:1032,16734:3,13955:3,13956:400,13983:71", a = "Er kommt nur mit dem Blut Unschuldiger auf dem Balkon. Er wechselt seine Gestalt.", t = "Rücken zur Wand. Nach jedem Wechsel neu zu dir holen.", s = "Steh nicht vor ihm. Wer Flüche entfernen kann, tut das." },
      { nr = 10503, name = "Jandice Barov", stufe = "61", pos = "3,54.3,14.4", kampf = { 2804 }, beute = "16701:400,14545:1032,14541:7,14548:68,18690:3,18689:400,22394:1493", a = "Sie macht viele Abbilder von sich. Gebt der echten vorher ein Zeichen.", t = "Setz ihr gleich ein Zeichen über den Kopf.", s = "Warte, bis ihr die echte seht.", h = "Entferne ihre Seuche, wenn du kannst." },
      { nr = 11622, name = "Blutrippe", stufe = "61", pos = "3,30.4,62.4", kampf = { 2811 }, beute = "16711:1032,14528:67,14531:1091,14537:3,14538:400,14539:1032,18686:68", a = "Räumt erst rundherum alles weg. Er hat den Schlüssel für den nächsten Raum.", t = "Kämpfe unten an der Treppe, Rücken zur Wand.", s = "Erst der Helfer. Aus der Ferne trifft dich sein Stampfen nicht.", h = "Bleib weit weg von seinem Stampfen." },
      { nr = 14516, name = "Todesritter Schattensichel", stufe = "62", selten = true, pos = "", kampf = {  }, beute = "18758:1501,18759:71,18760:1503,18761:400", a = "Nur für die Pferde-Quest der Paladine. Erst kommen Wellen von Geistern, dann er.", s = "Geister schnell besiegen, dann er." },
      { nr = 10433, name = "Marduk Blackpool", stufe = "58", pos = "2,44.3,63.9", kampf = { 2809 }, beute = "14576:399,18692:3,276069:1091,276071:3", a = "Kämpfen könnt ihr nur, wenn einer von euch die lange Quest dafür hat.", t = "Dreh ihn von der Gruppe weg.", s = "Hat er seinen Schattenschild, schadet dir jeder Schlag." },
      { nr = 10432, name = "Vectus", stufe = "60", pos = "2,48.3,66.2", kampf = { 2813 }, beute = "14577:400,18691:1503,276073:1503,276072:1503", a = "Kämpfen könnt ihr nur, wenn einer von euch die lange Quest dafür hat. Geht aus dem Feuer am Boden.", s = "Steht weit auseinander." },
      { nr = 10508, name = "Ras Frostraunen", stufe = "62", pos = "4,40.3,80.9", kampf = { 2810 }, beute = "16689:400,14487:1115,14502:1032,18694:68,18696:67,13952:79,14340:400,14522:68,14525:3,18693:400,13314:400,14503:1032,18695:1503", a = "Räumt erst den Raum leer. Er macht Angst, seine Kälte trifft alle in der Nähe.", t = "Unterbrich seine Zauber.", s = "Unterbrich, so viel du kannst. Aus der Ferne ganz weit weg bleiben.", h = "Bleib ganz weit weg." },
      { nr = 16118, name = "Kormok", stufe = "60", selten = true, pos = "", kampf = { 3055 }, beute = "22332:399,22303:400,22326:1503,22331:1503,22333:1091", a = "Er kommt nur mit dem Räuchergefäß der Beschwörung im Raum von Ras. Er ruft viele Skelette.", t = "Halte ihn in der Mitte und sammle die Skelette ein.", s = "Trägt er seinen Knochenschild, nicht schlagen, der Schaden kommt zurück." },
      { nr = 10505, name = "Instrukteurin Malicia", stufe = "60", pos = "3,72.8,80.9", kampf = { 2803 }, beute = "16710:1032,23201:2,23200:64,18680:13,14614:68,14616:68,14615:68,14611:68,14612:68,18681:400,14637:1032,14636:1032,14640:1032,14638:1032,14641:1032,14624:3,14622:3,14620:3,14623:3,14621:3,18684:1503,18682:1032,18683:1115,14631:400,14629:400,14632:400,14633:400,14626:400", a = "Eine von sechs in den Kammern. Sie zaubert viel.", s = "Unterbrich sie, dann ist es leicht." },
      { nr = 11261, name = "Doktor Theolen Krastinov", stufe = "60", pos = "3,95.6,45.9", kampf = { 2802 }, beute = "16684:400,14617:1503,23201:2,23200:64,18680:13,14614:68,14616:68,14615:68,14611:68,14612:68,18681:400,14637:1032,14636:1032,14640:1032,14638:1032,14641:1032,14624:3,14622:3,14620:3,14623:3,14621:3,18684:1503,18682:1032,18683:1115,14631:400,14629:400,14632:400,14633:400,14626:400", a = "Einer von sechs in den Kammern. Er schlägt sehr hart, ab halbem Leben noch viel härter.", t = "Heb dir deinen Schutz für die zweite Hälfte auf.", s = "Lass ihn nie zu dir laufen, ein Schlag kann reichen.", h = "Bleib weit weg und halte den Tank voll." },
      { nr = 10901, name = "Hüter des Wissens Polkelt", stufe = "60", pos = "3,72,12", kampf = { 2808 }, beute = "16705:400,23201:2,23200:64,18680:13,14614:68,14616:68,14615:68,14611:68,14612:68,18681:400,14637:1032,14636:1032,14640:1032,14638:1032,14641:1032,14624:3,14622:3,14620:3,14623:3,14621:3,18684:1503,18682:1032,18683:1115,14631:400,14629:400,14632:400,14633:400,14626:400", a = "Einer von sechs in den Kammern. Seine Zombies platzen, wenn sie besiegt sind. Geht dann weg.", h = "Bleib weg von den Zombies." },
      { nr = 10507, name = "Der Ravenier", stufe = "60", pos = "4,67.5,52.1", kampf = { 2812 }, beute = "16716:1032,23201:2,23200:64,18680:13,14614:68,14616:68,14615:68,14611:68,14612:68,18681:400,14637:1032,14636:1032,14640:1032,14638:1032,14641:1032,14624:3,14622:3,14620:3,14623:3,14621:3,18684:1503,18682:1032,18683:1115,14631:400,14629:400,14632:400,14633:400,14626:400", a = "Einer von sechs in den Kammern. Er stößt euch weg, räumt vorher alles leer.", h = "Bleib auf Abstand." },
      { nr = 10504, name = "Lord Alexei Barov", stufe = "60", pos = "4,84.4,30.8", kampf = { 2807 }, beute = "16722:3,23201:2,23200:64,18680:13,14614:68,14616:68,14615:68,14611:68,14612:68,18681:400,14637:1032,14636:1032,14640:1032,14638:1032,14641:1032,14624:3,14622:3,14620:3,14623:3,14621:3,18684:1503,18682:1032,18683:1115,14631:400,14629:400,14632:400,14633:400,14626:400", a = "Der schwerste der sechs in den Kammern. Seine Aura schadet allen.", s = "Setze seine zwei Helfer außer Gefecht, dann erst er. Wer Flüche entfernen kann, tut das.", h = "Alle bekommen ständig Schaden." },
      { nr = 10502, name = "Lady Illucia Barov", stufe = "60", pos = "4,67,6.1", kampf = { 2806 }, beute = "23201:2,23200:64,18680:13,14614:68,14616:68,14615:68,14611:68,14612:68,18681:400,14637:1032,14636:1032,14640:1032,14638:1032,14641:1032,14624:3,14622:3,14620:3,14623:3,14621:3,18684:1503,18682:1032,18683:1115,14631:400,14629:400,14632:400,14633:400,14626:400", a = "Eine von sechs in den Kammern. Sie übernimmt einen von euch. Haltet den nur fest.", s = "Unterbrich sie." },
      { nr = 1853, name = "Dunkelmeister Gandling", stufe = "61", pos = "", kampf = { 2801 }, beute = "16677:68,16686:400,16731:3,16698:400,16693:400,16720:1032,16707:1032,13951:3,13398:1032,13938:400,13944:1032,13953:399,13964:1501,22433:1503,13937:1493,16667:68,16727:3", a = "Er schickt euch einzeln in die Kammern. Besiegt dort die Gegner und lauft zurück.", t = "Halte ihn in der Mitte. Bist du weg, beeil dich.", s = "Aus der Ferne: steh auf der Treppe.", h = "Halte den Tank immer voll, falls du weggeschickt wirst." },
    },
    beute = "16710:1032,16716:1032,16722:3",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "4771|N|0|0|0|57|60|5531|0|0|0|1423|71.7|49.9|Betina Bigglezink|Dämmerungstrickfalle",
      "5341|H|0|0|0|52|60||1|0|0|1420|83.1|71.6|Alexi Barov|Das Familienvermögen der Barovs",
      "5343|A|0|0|0|52|60||1|0|0|1422|43.5|83.7|Weldon Barov|Das Familienvermögen der Barovs",
      "5382|N|0|0|0|55|60||1|0|0|1422|70.2|73.7|Eva Sarkhoff|Doktor Theolen Krastinov, der Schlächter",
      "5384|N|0|0|0|55|60|5515|0|0|0|1422|70.2|73.7|Eva Sarkhoff|Kirtonos der Herold",
      "5466|N|0|0|0|57|60|5465|0|0|0|1422|70.6|74.1|Magistrat Marduke|Der Lich Ras Frostraunen",
      "5515|N|0|0|0|55|60|5382|1|0|0|1422|70.2|73.7|Eva Sarkhoff|Krastinovs Tasche der Schrecken",
      "5529|N|0|0|0|55|58||1|0|0|1423|71.7|49.9|Betina Bigglezink|Verseuchte Jungtiere",
      "5531|N|0|0|0|57|60|5522|0|0|0|1423|71.9|48.3|Leonid Barthalomew der Geachtete|Betina Bigglezink",
      "7629|N|256|0|0|60|60|7625|0|0|0|1428|12.4|31.6|Gorzeeki Wildeyes|Wichtellieferung",
      "7647|A|2|0|0|60|60|7646|0|0|0|1453|48.4|50.2|Lord Grayson Shadowbreaker|Gerechtigkeit und Erlösung",
      "7668|H|64|0|0|58|60|7667|0|0|0|1454|38.7|35.9|Sagorne Creststrider|Die Bedrohung durch Schattensichel",
      "8258|H|64|0|0|60|60|7667|0|0|0|1454|38.7|35.9|Sagorne Creststrider|Die Bedrohung durch Schattensichel",
      "8969|N|0|0|0|58|60|8962,8963,8964,8965|0|0|0|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett",
      "8992|N|0|0|0|58|60|8985,8986,8987,8988|0|0|0|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett",
      "97169|A|64|0|0|58|60||0|0|0|1455|47.1|13.8|Eldrun Stormbreaker|Die Bedrohung durch Schattensichel",
      "97185|H|2|0|0|60|60||0|0|0|1420|22.1|44.7|Danitha Morr|Gerechtigkeit und Vergeltung",
    } } end },
  { name = "Die Schwarzschlundfeste", ort = "Die Schwarzschlundfeste", platz = "1447|38.4|32.6", instanz = 2974, von = 55, bis = 60, ab = 0, leute = 5, dauer = "50 bis 70 Minuten", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Aufgeblähte Bären platzen, wenn sie besiegt sind. Geht vorher weg.", "Champions machen Angst. Kämpft weit weg von anderen Gruppen.", "Hinter dem letzten Boss geht es in die Tiefengrabhügel." },
    bosse = {
      { nr = 247206, name = "Impaan der Kerkermeister", stufe = "57", pos = "", kampf = { 3316 }, beute = "280057:400,280056:71,280058:68", a = "Er ruft drei Wichtel. Solange sie leben, bekommt er fast keinen Schaden.", s = "Die Wichtel sofort besiegen. Unterbrich seine Blitze." },
      { nr = 247198, name = "Knochenschnauze der Ungebrochene", stufe = "58", pos = "", kampf = { 3322 }, beute = "280059:1031,280060:1503,280061:3", a = "Besiegt erst die vier Ritualisten, vorher ist er unverwundbar. Er läuft umher.", s = "Aus der Ferne weit weg bleiben.", h = "Sein Stampfen betäubt alle 2 Sekunden lang. Halte alle voll." },
      { nr = 247195, name = "Welkschlund", stufe = "58", pos = "", kampf = { 3315 }, beute = "280063:67,280062:1503,280064:1032", a = "Er macht 8 Sekunden Angst. Räumt vorher rundherum alles weg.", t = "Er schlägt sehr hart. Nutze deinen Schutz, wenn die Angst kommt.", s = "Viele kleine Maden kommen. Nimm Flächenangriffe.", h = "Halte alle voll, bevor die Angst kommt." },
      { nr = 247209, name = "Schamanenältester Bloodmane", stufe = "59", pos = "", kampf = { 3327 }, beute = "280070:1032,280069:68,280068:1101", a = "Räumt erst den Raum leer. Sein Blitz springt weiter, steht weit auseinander.", t = "Am Anfang kommen zwei Geisterwölfe. Nimm sie sofort an dich.", s = "Unterbrich seinen Blitz. Warte mit Flächenangriffen, bis der Tank die Wölfe hat." },
      { nr = 247207, name = "Behemoth des Schwarzschlunds", stufe = "59", pos = "", kampf = { 3323 }, beute = "280065:1503,280066:400,280067:68", a = "Erst der kleine Clawbert, den er in die Hand nimmt, dann der Riese. Geht weg, wenn er wirbelt.", s = "Unterbrich sein Brüllen. Später betäubt es euch 3 Sekunden.", h = "Bleib weit weg, wenn er wirbelt." },
      { nr = 247231, name = "Ungebundener Geist", stufe = "59", pos = "", kampf = { 3336 }, beute = "280072:400,280073:3,280071:1503", a = "Sprecht mit Bramblesnap. Zerstört immer nur das Totem, auf das er zaubert.", t = "Nimm die Geister an dich, sie wollen zu Bramblesnap.", s = "Erst das richtige Totem. Unterbrich später die Feuerbälle.", h = "Die Feuerwellen treffen ständig alle." },
      { nr = 247234, name = "Varrox Bleakhoof", stufe = "60", pos = "", kampf = { 3334 }, beute = "280076:1032,280075:3,280074:1503", a = "Er zieht einen von euch zu sich, dann knallt es. Der Gezogene läuft sofort weg, alle anderen auch.", t = "Kämpfe am Rand des Raums.", s = "Unterbrich Angst und Schattenblitze.", h = "Halte alle voll, bevor die Schattenblitze kommen." },
      { nr = 269104, name = "Moontouched Wanderer", stufe = "55", selten = true, pos = "", kampf = {  }, beute = "280080:7,280079:1032", a = "Selten. Er wird wütend und schlägt dann härter.", h = "Entferne sein Mondfeuer, wenn du Magie bannen kannst." },
      { nr = 269111, name = "Gortek the Apprentice", stufe = "55", selten = true, pos = "", kampf = {  }, beute = "280077:1101,280078:1032", a = "Selten. Er wirft Blitze, unterbrecht sie." },
      { nr = 250034, name = "Tunnelweb Matriarch", stufe = "55", selten = true, pos = "", kampf = {  }, beute = "280085:1501,280086:3", a = "Selten und getarnt, bis ihr nah dran seid. Sie hält euch 10 Sekunden fest und vergiftet." },
      { nr = 269151, name = "Sabella No-Eyes", stufe = "", selten = true, pos = "", kampf = {  }, beute = "280083:13,280084:68", a = "Selten. Sie ist blind und trifft fast nie. Ganz einfach." },
      { nr = 247412, name = "Mopes", stufe = "", selten = true, pos = "", kampf = {  }, beute = "280082:1493,280081:400", a = "Selten. Er wirft Schattenblitze, unterbrecht sie." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "92065|N|0|0|0|47|60|86814|0|0|0|1447|42.3|20.1|Torhüter Donnerschrei|De Rückeroberung des Schwarzschlunds",
      "92066|N|0|0|0|47|55||0|0|0|1447|41.3|20.1|Hüter des Wissens Nok|Die Zwillingsbären",
      "92067|N|0|0|0|45|55||0|1|0|0|0|0|Flesh-Eating Lasher|Fütterungszeit!",
      "92069|N|0|0|0|45|58||0|0|0|1447|42.4|42.6|Ogtinc|Reißende Klauen, durchbohrende Hauer",
      "92070|N|0|0|0|47|55||0|2|0|0|0|0|Gefiederte Anhängerhalskette|Ein verlorenes Andenken",
      "92343|H|0|0|0|45|55|92345,92346|0|0|0|1456|75.7|31.6|Nara Wildmane|Die Wurzel des Problems",
      "92344|A|0|0|0|45|55|92345,92346|0|0|0|1457|35.4|8.4|Mathrengyl Bearwalker|Die Wurzel des Problems",
      "96088|N|0|0|0|60|60||0|0|0|1434|28.5|75.9|Pix Xizzix|Gefragt: Relikte der Titanen",
      "96246|N|0|0|0|55|60|97327|0|0|0|1447|42|38.9|Ekkal|Schwarzschlundbeutel",
      "97173|A|0|0|0|52|59||0|0|0|1416|15.4|74.1|Erzmagier Timear|Magie des Schwarzschlunds",
      "97198|H|0|0|0|52|59||0|0|0|1412|33.4|22.6|Muln Earthfury|Magie des Schwarzschlunds",
      "97327|N|0|0|0|55|60||0|0|0|1447|42|38.9|Ekkal|Schwarzschlundbeutel",
      "99187|H|2|0|0|50|58||0|0|0|1420|17.6|67.6|Ritter der Trauer|Das Reliquiar von Tyr",
    } } end },
  { name = "Die Terrasse des Formers", ort = "Die Terrasse des Formers", platz = "1449|48.1|6.1", instanz = 3001, von = 58, bis = 60, ab = 0, leute = 5, dauer = "20 bis 30 Minuten", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Vier Bosse kommen nur mit Machtkristallen aus Un'Goro, je 15 von einer Farbe.", "Wo es leer aussieht, verstecken sich Raptoren.", "Die Reihenfolge ist euch überlassen." },
    vorher = { { nr = 11186, name = "Machtkristalle", wozu = "Je 15 von einer Farbe rufen einen Boss: rot, blau, grün, gelb. Sie liegen überall in Un'Goro. Einer muss alle 15 einer Farbe tragen.", alle = { { 11186, 15, "rot" }, { 11184, 15, "blau" }, { 11185, 15, "grün" }, { 11188, 15, "gelb" } } } },
    bosse = {
      { nr = 253201, name = "Titanosaurus", stufe = "61", pos = "", kampf = { 3498 }, beute = "280009:1503,280011:400,280010:3", a = "Er kommt, wenn ihr am westlichen Ende des Weges seid. Er macht Angst, räumt vorher alles weg.", t = "Er stößt dich weg." },
      { nr = 261813, name = "Giftkamm", stufe = "61", pos = "", kampf = { 3501 }, beute = "280015:1503,280017:68,280016:1032", a = "Dieser Boss vergiftet euch alle.", h = "Entferne das Gift, so schnell du kannst." },
      { nr = 261812, name = "Thunderhoof", stufe = "61", pos = "", kampf = { 3500 }, beute = "280018:1091,280020:13,280019:68", a = "Über dem Tank erscheint eine Blitzwolke. Geht sofort heraus.", t = "Zieh ihn aus der Blitzwolke. Bleib immer über halbem Leben.", s = "Aus der Ferne: steh weit weg von denen, die nah dran sind. Sein Blitz springt weiter.", h = "Halte den Tank über halbem Leben." },
      { nr = 253218, name = "Izha'Rel und Tor'Rel", stufe = "61", pos = "", kampf = { 3499 }, beute = "280014:67,280013:68,280012:399", a = "Zwei Gegner, die nur zusammen kommen. Erst Tor'Rel, dann Izha'Rel.", s = "Alle auf denselben schlagen.", h = "Entferne das Feuer von Tor'Rel, es wird immer stärker." },
      { nr = 262127, name = "Terrorhornmatriarchin", stufe = "61", pos = "", kampf = { 3507 }, beute = "280045:1503,280022:399,280021:1501", a = "Bleibt nah bei ihr und seitlich. Wer weit weg steht, wird angestürmt.", t = "Ihre Stiche schaden dir jedes Mal mehr.", s = "Nicht hinter ihr stehen, ihr Schwanz trifft dort.", h = "Auch du: nah dran und seitlich stehen." },
      { nr = 262297, name = "Schneekralle", stufe = "62", pos = "", kampf = { 3597 }, beute = "280026:68,280027:3", a = "Legt 15 blaue Machtkristalle ein, dann beginnt es. Die Schalttafel ist hinter dem Wasserfall.", s = "Nah dran wird es eiskalt. Geh weg, wenn dein Leben sinkt.", h = "Erst der Tank, dann die anderen." },
      { nr = 261974, name = "Zunder", stufe = "61", pos = "", kampf = { 3503 }, beute = "280029:79,280028:3", a = "Legt 15 rote Machtkristalle ein, dann beginnt es. Der Tank wird außer Gefecht gesetzt, dann trifft es den Nächsten.", s = "Aus der Ferne weit weg bleiben." },
      { nr = 262081, name = "Bolt", stufe = "62", pos = "", kampf = { 3505 }, beute = "280031:400,280032:1503", a = "Legt 15 gelbe Machtkristalle ein, dann beginnt es. Ein leichter Kampf.", h = "Blitz und Donner treffen mehrere." },
      { nr = 272561, name = "Vitrix", stufe = "62", pos = "", kampf = { 3600 }, beute = "280032:1503,280026:68,280031:400,280029:79,280027:3,280028:3", a = "Legt 15 grüne Machtkristalle ein, dann beginnt es. Das Gift trifft den Tank mit einem Schlag sehr hart.", t = "Bleib immer fast voll.", h = "Halte den Tank immer voll, sonst fällt er auf einmal um." },
      { nr = 261993, name = "König Op", stufe = "", selten = true, pos = "", kampf = { 3504 }, beute = "280027:3,280026:68", a = "Selten und nicht immer da. Besonderheiten habe ich keine gefunden." },
      { nr = 261809, name = "Nanaya", stufe = "62", pos = "", kampf = { 3502 }, beute = "280023:1493,280025:400,280024:3", a = "Sie nutzt die Kraft von zwei der vier Kristalle. Geht aus allem heraus, was am Boden liegt.", t = "Dreh sie von der Gruppe weg, ihr Schrei trifft nach vorn. Sie betäubt dich 2 Sekunden.", s = "Steh nicht vor ihr.", h = "Steh nicht vor ihr." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "95790|A|0|0|0|55|60||0|1|0|0|0|0|Teilweise verdautes Tagebuch|Verständliche Forschung",
      "95924|A|0|0|0|55|60||0|0|0|1455|71.5|15.7|Kurator Thorius|Keine Panik auf der... Grabungsstätte",
      "95925|A|0|0|0|55|60||0|0|0|1455|71.5|15.7|Kurator Thorius|Alles auf eine Karte",
      "95926|H|0|0|0|55|60||0|0|0|1458|48.8|69.3|Apothekermeister Faranell|Der dunkle Kristall",
      "95928|H|0|0|0|55|60||0|0|0|1412|35|22.1|Mayena Earthseeker|Kristalline Elemente",
      "97049|H|0|0|0|55|60||0|0|0|1458|47.5|73.3|Chemiker Fuely|Essenz sickernder Schleime",
    } } end },
  { name = "Onyxias Hort", ort = "Onyxias Hort", art = "Schlachtzug", instanz = 249, von = 60, bis = 60, ab = 0, leute = 40, dauer = "", karte = "OnyxiasLair", etagen = { "Der Hort" },
    mehr = function() return { tipps = { "Jeder braucht das Drachenfeueramulett.", "Die vier Wächter am Eingang einzeln holen, ihre Feuerwelle ist stark." },
    vorher = { { nr = 16309, name = "Drachenfeueramulett", muss = true, wozu = "Jeder braucht sein eigenes.", q = { A = "4182,4183,4184,4185,4186,4223,4224,4241,4242,4264,4282,4322,6402,6403,6501,6502", H = "4903,4941,4974,6566,6567,6568,6569,6570,6582,6583,6584,6585,6601,6602" } } },
    bosse = {
      { nr = 10184, name = "Onyxia", stufe = "", pos = "1,68,32", kampf = { 1084 }, beute = "17064:1503,17068:79,17075:399,228166:0,278548:0,278549:0,278550:0,278551:0,278552:0,278553:0,279047:0,17078:400,18205:1503,18813:1503,228162:0,228165:0,17067:1503", a = "Erst steht ihr seitlich. Bei 65 Prozent fliegt sie, bei 40 landet sie wieder. Geht aus ihrer Flugbahn.", t = "Zieh sie an die hintere Wand, Rücken zur Wand. Landet sie, sofort wieder dorthin.", s = "Nie vor oder hinter ihr. Fliegt sie, erst die Welpen. Landet sie, kurz warten.", h = "Bleib seitlich. Am Ende macht sie Angst, halte dann alle voll." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
      "7490|H|0|0|0|60|60|6602|0|2|0|0|0|0|Onyxias Kopf|Sieg für die Horde",
      "7495|A|0|0|0|60|60|6502|0|2|0|0|0|0|Onyxias Kopf|Sieg für die Allianz",
      "7635|N|4|0|0|60|60|7632|0|0|0|1448|48.4|22.3|Stoma der Uralte|Die passende Sehne",
    } } end },
  { name = "Die Tiefengrabhügel", ort = "Die Tiefengrabhügel", platz = "1452|51|47", art = "Schlachtzug", instanz = 3052, von = 60, bis = 60, ab = 0, leute = 10, dauer = "", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Es gibt auch Eingänge am Berg Hyjal und hinter dem letzten Boss der Schwarzschlundfeste.", "Für die letzten vier Bosse braucht ihr eine Brosche aus Teilen der ersten fünf." },
    bosse = {
      { nr = 259867, name = "Frostheuler", stufe = "", pos = "", kampf = { 3491 }, beute = "279493:0,278555:0,278611:0,278657:0,18204:400,278607:0,278615:0,278616:0,278656:0,278666:0", a = "Steht weit auseinander und geht weg, wo Schneebälle landen. Siegt, bevor der Raum voll Eis ist.", t = "Die Kälte sammelt sich bei dir. Nach dem harten Schlag übernimmt der andere Tank.", s = "Werdet ihr herangezogen, lauft mehr als 20 Meter weg.", h = "Alle bekommen viel Schaden. Zwei Heiler sind gut." },
      { nr = 259904, name = "Ältester Tangleclaw", stufe = "", pos = "", kampf = { 3486 }, beute = "278668:0,278669:0,278958:0,278960:0,278962:0,278963:0,279497:0,278947:0,278959:0,278961:0", a = "Er stellt Totems auf. Reihenfolge: Feuer, Luft, Wasser, Erde. Steht weit auseinander.", t = "Aus dem Erdtotem kommen Gegner. Nimm sie an dich.", s = "Totems immer zuerst. Schlagt Wasserblasen sofort kaputt.", h = "Du kannst selbst in einer Blase landen. Zwei Heiler sind gut." },
      { nr = 259902, name = "Khalith die Schreckensspinnerin", stufe = "", pos = "", kampf = { 3489 }, beute = "278664:0,278934:0,278936:0,278938:0,278939:0,278942:0,279496:0,278659:0,278660:0,278935:0", a = "Zwei Bosse, die fast gleichzeitig besiegt sein müssen. Khalith jagt einen von euch.", t = "Halte Arrax in der Mitte. Der Stich ist sehr hart.", s = "Der Gejagte läuft um Arrax herum. Macht Khalith immer langsam.", h = "Nach dem Gift für alle: erst heilen, dann das Gift entfernen." },
      { nr = 259866, name = "Brunnen des Kummers", stufe = "", pos = "", kampf = { 3483 }, beute = "278932:0,278661:0,278928:0,278929:0,278930:0,278931:0,278933:0,279495:0,278667:0,278927:0", a = "Ein Zauber macht drei von euch schnell, schadet aber immer mehr. In einer Tränenpfütze geht er weg.", t = "Der Wasserstrahl trifft dich hart.", s = "Nutze den Zauber kurz, dann ab in die Pfütze. Halte 8 Meter Abstand zu anderen.", h = "Der Schaden hört nie auf. Zwei Heiler sind gut." },
      { nr = 259907, name = "Amethrax", stufe = "", pos = "", kampf = { 3484 }, beute = "278914:0,278918:0,278920:0,278921:0,278614:0,278658:0,278662:0,278919:0,279494:0,278663:0", a = "Kristalle bleiben liegen, der Platz wird immer kleiner. Räumt vorher alles leer.", t = "Ein Tank vorn, einer hinten. Drei Treffer sind zu viel, wechselt vorher.", s = "Besiegt ihn schnell, solange noch Platz ist.", h = "Seine Wellen treffen alle, egal wo ihr steht." },
      { nr = 259911, name = "Del'lynar Sangholz", stufe = "", pos = "", kampf = { 3487 }, beute = "279499:0,278665:0,278671:0,278937:0,278940:0,278941:0,278943:0,278945:0,278971:0,278975:0", a = "Eine Kugel fliegt zum Tank. Drei von euch stellen sich in den Weg, aber nie zweimal nacheinander.", t = "Wechselt nach jeder Kugel.", s = "Bildet zwei Gruppen für die Kugeln. Bleib weg von den Abbildern.", h = "Wer den Runensturm hat, braucht viel Heilung." },
      { nr = 259905, name = "Ravus und Darlissa", stufe = "", pos = "", kampf = { 3485 }, beute = "279498:0,278556:0,278670:0,278916:0,278964:0,278965:0,278966:0,278967:0,278968:0,278969:0", a = "Haltet beide weit auseinander, sonst werden sie stärker. Sie teilen sich ihr Leben.", t = "Jeder Tank nimmt einen, weit weg vom anderen.", s = "Läuft einer verzaubert zum Boss, betäubt ihn und schlagt ihn auf halbes Leben.", h = "Bleib in der Mitte des Raums." },
      { nr = 259912, name = "Sonya Darkhallow", stufe = "", pos = "", kampf = { 3490 }, beute = "279503:0,278944:0,278976:0,278977:0,278978:0,278979:0,278980:0,278981:0,269027:0,276786:0", a = "In den Pausen sammelt ihr euch am Rand. Nach jedem Sprung von ihr lauft ihr ein Stück weiter.", t = "Ihr Schattenschlag nimmt dir fast alle Rüstung. Sofort wechseln.", s = "Kommt ihr Racheabbild, zuerst das. Steht sonst weit auseinander.", h = "Wer blutet, braucht dich." },
      { nr = 0, name = "Umbrinoth", stufe = "", pos = "", kampf = { 3488 }, beute = "278613:0,278655:0,278913:0,278924:0,278925:0,278946:0,278951:0,278956:0,278970:0,278988:0,278678:0,278985:0,278608:0,278917:0,278922:0,278923:0,278926:0,278986:0,278990:0,280573:0", a = "Versteckt: Belebt Sonya nach dem Sieg wieder. Seinen großen Schlag teilt ihr euch, tretet alle hinein.", t = "Steh am nächsten bei ihm und geh mit dem Zeichen von der Gruppe weg.", s = "Einer läuft mit der wütenden Teufelswache im Kreis. Unterbrecht seinen Zauber.", h = "Halte alle voll vor dem großen Schlag und vor dem Einsturz." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
    } } end },
  { name = "Der Hyjalgipfel", ort = "Der Hyjalgipfel", platz = "2482|89|32", art = "Schlachtzug", spiel = "Hyjalgipfel", instanz = 2981, von = 60, bis = 60, ab = 0, leute = 20, dauer = "", karte = "", etagen = {  },
    mehr = function() return { tipps = { "Nach Bandalar gibt es drei Wege. Die Reihenfolge ist euch überlassen.", "Schutz vor Natur hilft bei vielen Bossen." },
    bosse = {
      { nr = 249790, name = "Bandalar, Hüter des Gipfels", stufe = "", pos = "", kampf = { 3337 }, beute = "278496:0,278202:0,278203:0,278204:0,278205:0,278206:0,278207:0,278208:0,278209:0,278210:0,278211:0,278212:0,278509:0,278519:0,18202:1101,278213:0,278214:0,278215:0,278513:0", a = "Bei drei von euch schlägt nach kurzer Zeit ein Blitz ein. Lauft damit weg von den anderen.", t = "Dreh ihn weg, sein Schlag trifft nach vorn. Der zweite Tank sammelt die Baumwesen.", s = "Baumwesen mit Flächenangriffen, bevor die nächsten kommen.", h = "Befreie die, die in Wurzeln hängen." },
      { nr = 250076, name = "Urtum des Verfalls", stufe = "", pos = "", kampf = { 3344 }, beute = "278251:0,279485:0,278217:0,278236:0,278237:0,278238:0,278239:0,278240:0,278247:0,278248:0,278250:0,278253:0,278270:0,278271:0,278511:0,279484:0,279486:0,278497:0,278216:0", a = "Unter euch wachsen Pilze. Lauft los, sobald er lange zaubert.", t = "Sein Atem senkt die Heilung bei dir. Wechselt euch ab. Nur einer steht vorn.", s = "Hast du Sporen, lauf besonders schnell weg.", h = "Entferne die Krankheit, sie schadet ständig." },
      { nr = 0, name = "Zeitverlorenes Bataillon", stufe = "", pos = "", kampf = { 3339 }, beute = "278264:0,278266:0,278267:0,278269:0,278526:0,278218:0,278254:0,278255:0,278256:0,278257:0,278258:0,278259:0,278260:0,278263:0,278268:0,279489:0,278498:0,278520:0,278539:0", a = "Drei Bosse wechseln sich ab, jeder kommt zweimal. Dazu immer drei Helfer.", t = "Zieh den ersten am Rand entlang. Der zweite Tank nimmt den nächsten schon vorher.", s = "Steht weit auseinander, es fallen Meteore. Weicht den Felsen aus.", h = "Bei der Lawine bekommen alle Schaden. Entferne Zauber und Flüche." },
      { nr = 257638, name = "Sylvestris und Sturmgeist", stufe = "", pos = "", kampf = { 3340 }, beute = "278278:0,18203:1101,278219:0,278220:0,278272:0,278273:0,278274:0,278275:0,278277:0,278280:0,278294:0,278295:0,278296:0,278297:0,278546:0,278298:0,278537:0,278547:0,278499:0", a = "Sylvestris und das Tier dazu teilen sich ihr Leben. Steht weit auseinander.", t = "Der Schuss wirft dich weg. Dann übernimmt der andere Tank.", s = "Geh aus dem Pfeilregen. Hast du Blitze um dich, geh weg von anderen.", h = "Entferne den Fluch, wenn du kannst." },
      { nr = 250070, name = "Alter Finsterlauerer", stufe = "", pos = "", kampf = { 3338 }, beute = "278226:0,278227:0,278413:0,278414:0,278416:0,278417:0,278418:0,278419:0,278420:0,278421:0,278422:0,278424:0,278425:0,278426:0,278514:0,278503:0,278508:0,278510:0", a = "Im Nebel seht ihr kaum etwas. Bleibt im Wasser, sonst beginnt der Kampf neu.", t = "Einer hält den Boss, einer den großen Diener.", s = "Sucht das Schreckenswesen, das irgendwo auftaucht, und besiegt es sofort.", h = "Der Tank beim Diener braucht einen eigenen Heiler." },
      { nr = 250075, name = "Gharalis der Abgründige", stufe = "", pos = "", kampf = { 3345 }, beute = "278504:0,278228:0,278428:0,278430:0,278431:0,278432:0,278433:0,278434:0,278435:0,278436:0,278438:0,278439:0,278440:0,278442:0,279491:0,280206:0,278441:0,278545:0,279492:0", a = "Sammelt zuerst die Perlen. Habt ihr Gestank an euch, springt ins Wasser, das wäscht ihn ab.", t = "Wechselt euch ab, sein Biss lässt lange bluten. Einer nimmt später Kathris.", s = "Heb dir deine stärksten Angriffe auf, bis er wieder aufsteht.", h = "Sein Schrei trifft immer wieder alle." },
      { nr = 250077, name = "Kathris die Verwunschene", stufe = "", pos = "", kampf = { 3346 }, beute = "278449:0,278450:0,278463:0,278229:0,278453:0,278505:0,278445:0", a = "Dreimal kommen Seelen aus einigen von euch. Sie dürfen Kathris nicht erreichen.", t = "Zieh sie an den Rand, bevor sie springt.", s = "Mit dem Seelenband: geh weg und halte deine Seele auf. Unterbrecht ihren Schrei immer.", h = "Sie macht viel Schattenschaden. Ein Schutz davor hilft." },
      { nr = 249787, name = "Anara Chillwind", stufe = "", pos = "", kampf = { 3341 }, beute = "278500:0,278221:0,278299:0,278301:0,278302:0,278303:0,278304:0,278305:0,278306:0,278309:0,278300:0,278307:0,278308:0,278310:0,278311:0,278524:0,278538:0,278540:0,279487:0", a = "Mit einem Zeichen lauft ihr an den Rand. Das schwarze Loch in der Mitte tötet euch, lauft weg.", t = "Hast du ihr Feuer, geh weg von allen. Der andere übernimmt.", s = "Trägt sie ihren Schild, nicht angreifen. Er frisst Mana.", h = "Halte alle voll vor dem Sternenregen. Entferne Zeichen nur am Rand." },
      { nr = 253861, name = "Elder Minderel", stufe = "", pos = "", kampf = { 3342 }, beute = "278312:0,278480:0,278314:0,278315:0,278316:0,278317:0,278318:0,278319:0,278320:0,278542:0,278501:0,278222:0,278313:0,278541:0,278223:0,278321:0,278322:0,278323:0,278544:0", a = "Erst könnt ihr ihn nicht angreifen. Heilt Ala'ro ganz voll und besiegt vorher beide Jägerinnen.", t = "Nimm alle neuen Gegner an dich. Wechselt euch beim Boss ab.", s = "Erst die Jägerinnen, dann die Druiden. Bei halbem Leben der Jägerinnen weglaufen.", h = "Heile Ala'ro, wann immer du Zeit hast." },
      { nr = 250074, name = "Fährtenleser Stillwind", stufe = "", pos = "", kampf = { 3343 }, beute = "278224:0,278451:0,278389:0,278390:0,278412:0,278502:0,278410:0,278411:0,278393:0", a = "Er legt Eisfallen unter drei von euch. Der Wind schiebt euch zum Abgrund, bleibt in der Mitte.", t = "Er nimmt dir viel Rüstung. Wechselt euch oft ab.", s = "Steht zusammen hinter ihm und geht gemeinsam weg, wenn er viele Pfeile schießt.", h = "Sechs von euch bluten auf einmal." },
      { nr = 250082, name = "Rat der Dornen", stufe = "", pos = "", kampf = { 3347 }, beute = "278455:0,278506:0,278443:0,278456:0,279488:0,279490:0,278408:0,278392:0,278407:0,278409:0,278446:0,278447:0,278454:0,278457:0,278458:0,278459:0,278460:0,278522:0", a = "Vier Bosse teilen sich ihr Leben. Haltet sie auseinander. Unterbrecht immer die Heilung von Mave.", t = "Jeder nimmt einen. Baelin kommt an eine Säule.", s = "Baumwesen schnell besiegen. Nach der Bärenform ist Baelin 10 Sekunden schwach.", h = "Nahe bei Sendariel kommt weniger Heilung an." },
      { nr = 250078, name = "Nythus der Traumgebundene", stufe = "", pos = "", kampf = { 3348 }, beute = "278394:0,278395:0,278405:0,278429:0,278461:0,278464:0,278473:0,278474:0,278475:0,278507:0,278444:0,278448:0,278476:0,266152:0,266151:0", a = "Er bleibt hinten stehen. Hat er volles Mana, ist er bald 10 Sekunden betäubt, dann alles geben.", t = "Dreh ihn zur Seite. Wechselt nach zwei Treffern seines Atems.", s = "Ranken um Mitspieler sofort zerstören, sonst fallen sie um.", h = "Alle bekommen ständig Schaden." },
      { nr = 250079, name = "Der Wildniskönig", stufe = "", pos = "", kampf = { 3349 }, beute = "280213:0,278488:0,278477:0,278481:0,278486:0,278487:0,278495:0,279482:0,280205:0,280208:0,280209:0,280210:0,280211:0,280212:0,291869:0,278427:0,278478:0,280207:0", a = "Er wechselt zwischen Rabe, Donnerechse und Spinne. Am Ende geht aus den Pfützen, sie heilen ihn.", t = "Wechselt bei jeder blutenden Wunde. Halte ihn weg von den Pfützen.", s = "Wilde Geister zuerst. Als Spinne: Netze zerstören. Als Echse: weit weg.", h = "Der Rabe macht Angst, entferne sie. Alle bekommen ständig Schaden." },
    },
    beute = "",
    -- Nummer|Seite|Klassen|Beruf|Berufsrang|ab Stufe|Queststufe|Vorquests|teilbar|innen (1 im Dungeon, 2 aus Gegenstand)|fuehrt hin zu|Karte|x|y|bei wem|Name
    quests = {
    } } end },
}
-- Quests, die vor einer Dungeon- oder Schluesselquest kommen: Nummer|Seite|Klassen|ab Stufe|Vorquests (a = alle noetig)|Karte|x|y|bei wem|Name
QuestFensterSchritte = [[65|A|0|14||1436|56.3|47.5|Gryan Stoutmantle|Die Bruderschaft der Defias
132|A|0|14|65|1433|21.4|45.4|Wiley der Schwarze|Die Bruderschaft der Defias
135|A|0|14|132|1436|56.3|47.5|Gryan Stoutmantle|Die Bruderschaft der Defias
141|A|0|14|135|1453|78.3|70.7|Meister Mathias Shaw|Die Bruderschaft der Defias
142|A|0|14|141|1436|56.3|47.5|Gryan Stoutmantle|Die Bruderschaft der Defias
155|A|0|14|142|1436|55.7|47.5|Der Verräter der Defias|Die Bruderschaft der Defias
203|A|0|30||1434|38|3.3|Sergeant Yohwa|Die zweite Rebellion
204|A|0|30||1434|38|3.3|Sergeant Yohwa|Schlechte Medizin
205|A|0|30|207|1434|37.8|3.6|Bruder Nimetz|Troll-Hexerei
207|A|0|30|a,204,203|1434|37.8|3.6|Bruder Nimetz|Das Geheimnis um Kurzen
261|A|0|34||1443|66.5|7.9|Bruder Anton|Auf dem Scharlachroten Pfad
275|A|0|20|277|1437|56.4|40.4|Rethiel der Sumpfhüter|Schwärendes Land
276|A|0|20||1437|56.4|40.4|Rethiel der Sumpfhüter|Stapfende Pfoten
277|A|0|20|276|1437|56.4|40.4|Rethiel der Sumpfhüter|Feuer-Tabu
303|A|0|22||1437|49.7|18.2|Motley Garmason|Der Dunkeleisenkrieg
356|H|0|6||1420|65.5|60.2|Todeswache Linnea|Patrouille zur Rückendeckung
373|A|0|16||0|0|0|Fund: Ein nie abgeschickter Brief|Der nie verschickte Brief
389|A|0|16|373|1453|57.7|47.9|Baros Alexston|Bazil Thredd
447|H|0|9||1421|42.8|40.9|Apotheker Renferrel|Rezept für den Tod
450|H|0|9|447|1458|48.8|69.3|Apothekermeister Faranell|Rezept für den Tod
451|H|0|9|450|1421|42.8|40.9|Apotheker Renferrel|Rezept für den Tod
484|A|0|18||1437|8.6|55.7|James Halloran|Häute junger Krokilisken
544|H|0|30||1424|61.6|20.9|Magus Wordeen Voidglare|Gefängnis-Einbruch
545|H|0|30|a,544,93680|1424|61.6|20.9|Magus Wordeen Voidglare|Patrouillen von Dalaran
629|H|0|30||1434|32.3|27.7|Kin'weelay|Das finstere Riff
720|A|0|35||1418|53|33.9|Zerknitterte Karte|Ein Hoffnungsschimmer
721|A|0|35|720|1418|53.4|43.4|Ausgrabungsleiter Ryedol|Ein Hoffnungsschimmer
722|A|0|35|721|1418|37.9|10.6|Hammertoe Grez|Amulett der Geheimnisse
723|A|0|35|722|1418|37.9|10.6|Hammertoe Grez|Ein Funken Hoffnung
724|A|0|35|723|1418|53.4|43.4|Ausgrabungsleiter Ryedol|Ein Funken Hoffnung
725|A|0|35|724|1455|77.5|11.8|Historiker Karnik|Kunde über die Bedrohung breitet sich aus
726|A|0|35|725|1455|77.3|9.7|Berater Belgrum|Kunde über die Bedrohung breitet sich aus
738|A|0|30||1432|65.9|65.6|Ausgrabungsleiter Ironband|Sucht Agmond
739|A|0|30|738|1418|50.9|62.4|Ramponiertes Zwergenskelett|Murdaloc
762|A|0|35|726|1455|77.5|11.8|Historiker Karnik|Ein Botschafter des Bösen
838|H|0|55|5098|1420|83.1|68.9|Hochexekutor Derrington|Scholomance
865|N|0|13||1413|62.4|37.6|Mebok Mizzyrix|Raptorhörner
870|H|0|10||1413|52.3|31.9|Tonga Runetotem|Die vergessenen Teiche
877|H|0|10|870|1413|52.3|31.9|Tonga Runetotem|Die brackige Oase
880|H|0|10|877|1413|52.3|31.9|Tonga Runetotem|Veränderte Wesen
964|H|0|55|838|1420|83.3|69.2|Apotheker Dithers|Skelettfragmente
1052|A|0|34|261|1443|66.5|7.9|Bruder Anton|Auf dem Scharlachroten Pfad
1100|A|0|29||0|0|0|Fund: Henrik Lonebrows Tagebuch|Lonebrows Tagebuch
1109|H|0|30||1458|48.8|69.3|Apothekermeister Faranell|Go, Go, Guano!
1149|H|0|25||1441|54|41.5|Dorn Plainstalker|Test des Glaubens
1150|H|0|25|1149|1441|54|41.5|Dorn Plainstalker|Test der Belastbarkeit
1151|H|0|25|1150|1441|54|41.5|Dorn Plainstalker|Test der Kraft
1152|H|0|25|1151|1441|54|41.5|Dorn Plainstalker|Test der Lehre
1154|H|0|25|1152|1442|78.8|45.7|Braug Dimspirit|Test der Lehre
1159|H|0|25|6627|1442|78.8|45.7|Braug Dimspirit|Test der Lehre
1160|H|0|25|1159|1458|57.8|65.4|Parqual Fintallas|Test der Lehre
1424|H|0|38||1435|47.9|54.8|Fel'zerul|Tränenteich
1429|H|0|38|1424|1435|47.9|54.8|Fel'zerul|Der Verbannte der Atal'ai
1444|H|0|38|1429|1425|33.8|75.2|Verbannter der Atal'ai|Rückkehr zu Fel'Zerul
1448|A|0|38||1453|69.5|40.4|Brohann Caskbelly|Auf der Suche nach dem Tempel
1449|A|0|38|1448|1453|69.5|40.4|Brohann Caskbelly|Ins Hinterland
1450|A|0|38|1449|1425|11.8|46.8|Falstad Wildhammer|Greifenmeister Talonaxe
1451|A|0|38|1450|1425|9.8|44.5|Greifenmeister Talonaxe|Rhapsody-Shindigger
1452|A|0|38|1451|1425|26.9|48.6|Rhapsody Shindigger|Rhapsodys Kalimdor-Cocktail
1469|A|0|38|1452|1425|26.9|48.6|Rhapsody Shindigger|Rhapsodys Geschichte
1489|H|0|12|880|1413|52.3|31.9|Tonga Runetotem|Hamuul Runetotem
1490|H|0|12|1489|1456|78.6|28.6|Erzdruide Hamuul Runetotem|Nara Wildmane
1649|A|2|20||0|0|0|Fund: Foliant der Ehre|Der Foliant der Ehre
1650|A|2|20|1649|1453|50.5|47.5|Duthorian Rall|Der Foliant der Ehre
1651|A|2|20|1650|1436|41.7|89.2|Daphne Stilwell|Der Foliant der Ehre
1652|A|2|20|1651|1436|41.7|89.2|Daphne Stilwell|Der Foliant der Ehre
1653|A|2|20|1652|1453|50.5|47.5|Duthorian Rall|Die Prüfung der Rechtschaffenheit
1654|A|2|20|1653|1426|52.5|36.9|Jordan Stilwell|Die Prüfung der Rechtschaffenheit
1699|A|1|20||1433|21.5|44.7|Yorus Gerstenbräu|Der Rethban-Spießrutenlauf
1701|A|1|20|1702|1453|64.6|37.2|Furen Longbeard|Feuergehärteter Panzer
1702|A|1|20|1699|1433|21.5|44.7|Yorus Gerstenbräu|Der Schildschmied
1824|H|1|20||1413|44.7|59.4|Ruga Ragetotem|Prüfung auf dem Feld der Riesen
1838|H|1|20|1824|1413|57.2|30.3|Thun'grim Firegaze|Brutale Rüstung
1947|N|128|30||1455|27.2|8.3|Bink|Reise in die Marschen
1949|N|128|30|1947|1445|46.1|57.1|Tabetha|Verborgene Geheimnisse
1950|N|128|30|1949|1441|78.3|75.7|Magus Tirth|Der Knüller schlechthin
1954|N|128|35||1445|46.1|57.1|Tabetha|Die Höllenkugel
1955|N|128|35|1954|1445|46.1|57.1|Tabetha|Die Austreibung
2198|A|0|37||0|0|0|Fund: Zerrissene Halskette|Die zerrissene Halskette
2199|A|0|37|2198|1455|36.4|3.6|Talvash del Kissel|Lehren haben ihren Preis
2200|A|0|37|2199|1455|36.4|3.6|Talvash del Kissel|Rückkehr nach Uldaman
2201|A|0|37|2200|0|0|0|Überreste eines Paladins|Suche nach den Edelsteinen
2204|A|0|37|2201|0|0|0|Talvashs Wahrsageschale|Restaurierung der Halskette
2258|H|0|36||1418|2.4|46.1|Jarkal Mossmeld|Reagenzien-Suche im Ödland
2278|N|0|40||0|0|0|Die Scheiben von Norgannon|Die Platinscheiben
2279|A|0|40|2278|0|0|0|Die Scheiben von Norgannon|Die Platinscheiben
2280|H|0|40|2278|0|0|0|Die Scheiben von Norgannon|Die Platinscheiben
2283|H|0|37||1454|59.5|36.6|Dran Droffers|Wiederbeschaffung der Halskette
2284|H|0|37|2283|1454|59.5|36.6|Dran Droffers|Wiederbeschaffung der Halskette, Teil 2
2318|H|0|37|2284|0|0|0|Überreste eines Paladins|Übersetzung des Tagebuchs
2338|H|0|37|2318|1418|2.4|46.1|Jarkal Mossmeld|Übersetzung des Tagebuchs
2339|H|0|37|2338|1418|2.4|46.1|Jarkal Mossmeld|Findet die Edelsteine und die Kraftquelle
2340|H|0|37|2339|1418|2.4|46.1|Jarkal Mossmeld|Ablieferung der Edelsteine
2500|A|0|36||1432|37.1|49.4|Ghak Healtouch|Reagenzien-Suche im Ödland
2842|H|0|20||1454|75.5|25.4|Sovik|Chefingenieur Scooty
2926|A|0|20||1426|45.9|49.4|Ozzie Togglevolt|Gnogaine
2933|H|0|40||1425|23.5|58.8|Giftflasche|Giftflaschen
2934|H|0|40|2933|1424|61.4|19.1|Apotheker Lydon|Unbeschädigter Giftbeutel
2935|H|0|40|2934|1424|61.4|19.1|Apotheker Lydon|Konsultiert Meister Gadrin
2945|N|0|28||0|0|0|Fund: Schmutzverkrusteter Ring|Schmutzverkrusteter Ring
2947|A|0|28|2945|0|0|0|Der Funkelmat 5200|Die Rückkehr des Rings
2949|H|0|28|2945|0|0|0|Der Funkelmat 5200|Die Rückkehr des Rings
2951|N|0|25||0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!
2988|A|0|40||1425|9.8|44.5|Greifenmeister Talonaxe|Käfige der Witherbark
2989|A|0|40|2988|1425|9.8|44.5|Greifenmeister Talonaxe|Der Altar von Zul
2990|A|0|40|2989|1425|9.8|44.5|Greifenmeister Talonaxe|Thadius Grimshade
3380|H|0|46||1444|74.4|43.4|Hexendoktor Uzer'i|Der versunkene Tempel
3441|N|0|40||1427|39.1|39|Velarok Windblade|Göttliche Vergeltung
3442|N|0|40|3441|1427|39.1|39|Velarok Windblade|Die fehlerlose Flamme
3443|N|0|40|3442|1427|39.1|39|Velarok Windblade|Das Schmieden des Schafts
3444|N|0|46|3380,3445|1446|52.7|45.9|Marvon Rivetseeker|Der runde Stein
3445|A|0|46||1444|31.8|45.6|Angelas Moonbreeze|Der versunkene Tempel
3452|N|0|40|3443|1427|39.1|39|Velarok Windblade|Die Ummantelung der Flamme
3453|N|0|40|3452|1427|39.1|39|Velarok Windblade|Die Fackel der Vergeltung
3454|N|0|40|3453|1427|39.1|39|Velarok Windblade|Die Fackel der Vergeltung
3462|N|0|40|3454|1427|39.1|39|Velarok Windblade|Knappe Maltrake
3463|N|0|40|3462|1427|39.2|39|Knappe Maltrake|Setzt sie in Brand!
3481|N|0|40|3463|1427|38.9|39|Hort des schwarzen Drachenschwarms|Plunder...
3520|N|0|40||1446|67|22.4|Yeh'kinya|Kreischergeister
3523|N|0|32||0|0|0|Belnistrasz|Geißel der Niederungen
3527|N|0|40|3520|1446|67|22.4|Yeh'kinya|Die Prophezeiung von Mosh'aru
3528|N|0|40|4787|1446|67|22.4|Yeh'kinya|Der Gott Hakkar
3701|A|0|50|3702|1455|38.4|55.3|Königliche Historikerin Archesonus|Die glimmenden Ruinen von Thaurissan
3702|A|0|50||1455|38.4|55.3|Königliche Historikerin Archesonus|Die glimmenden Ruinen von Thaurissan
3801|N|0|48||1428|29|28.9|Franclorn Forgewright|Dunkeleisenerbe
3802|N|0|48|3801|1428|29|28.9|Franclorn Forgewright|Dunkeleisenerbe
3906|H|0|48||1418|3.3|48.3|Thunderheart|Disharmonie der Flamme
3981|H|0|48|3906|1418|6|47.7|Galamav der Schütze|Kommandant Gor'shak
3982|H|0|48|3981|0|0|0|Kommandant Gor'shak|Was ist los?
4001|H|0|48|3982|0|0|0|Kommandant Gor'shak|Was ist los?
4002|H|0|48|4001|1454|31.7|37.8|Thrall|Das östliche Königreich
4003|H|0|48|4002|1454|31.7|37.8|Thrall|Die königliche Rettung
4022|N|0|52|3481|1428|95.1|31.6|Cyrus Therepentous|Eine Kostprobe der Flamme
4023|N|0|52||1428|95.1|31.6|Cyrus Therepentous|Eine Kostprobe der Flamme
4061|H|0|52||1418|3|47.8|Hierophantin Theodora Mulvadania|Aufstieg der Maschinen
4062|H|0|52|4061|1418|3|47.8|Hierophantin Theodora Mulvadania|Aufstieg der Maschinen
4081|H|0|48||1418|3.7|47.4|GESUCHT|SOFORT TÖTEN: Dunkeleisenzwerge
4082|H|0|50|4081|1418|3.9|46.7|SOFORT TÖTEN|SOFORT TÖTEN: Hochrangige Führungskräfte der Dunkeleisenzwerge
4121|H|0|52|4122|1428|40.2|34.2|Grark Lorkrub|Gefährliche Zwickmühle
4122|H|0|52|4082|1418|5.9|47.6|Lexlort|Grark Lorkrub
4141|A|0|47||1449|42.9|9.6|Muigin|Muigin und Larion
4142|A|0|47|4141|1449|42.9|9.6|Muigin|Ein Besuch bei Gregan
4145|H|0|47||1449|45.5|8.7|Larion|Larion und Muigin
4147|H|0|47|4145|1449|45.5|8.7|Larion|Marvons Werkstatt
4182|A|0|48||1428|85.8|69|Helendis Riverhorn|Drachkin-Bedrohung
4183|A|0|48|4182|1428|85.8|69|Helendis Riverhorn|Die wahren Meister
4184|A|0|48|4183|1433|24.9|44.5|Magistrat Solomon|Die wahren Meister
4185|A|0|48|4184|1453|80.2|38.4|Hochlord Bolvar Fordragon|Die wahren Meister
4186|A|0|48|4185|1453|80.2|38.4|Hochlord Bolvar Fordragon|Die wahren Meister
4223|A|0|48|4186|1433|24.9|44.5|Magistrat Solomon|Die wahren Meister
4224|A|0|48|4223|1428|84.7|69|Marshal Maxwell|Die wahren Meister
4241|A|0|48|4224|1428|84.7|69|Marshal Maxwell|Marshal Windsor
4242|A|0|48|4241|0|0|0|Marshal Windsor|Verlorene Hoffnung
4262|A|0|48||1428|85.4|70.1|Jalinda Sprig|Übermeister Pyron
4264|A|0|50|4242|0|0|0|Fund: Eine zusammengeknüllte Notiz|Eine zusammengeknüllte Notiz
4282|A|0|50|4264|0|0|0|Marshal Windsor|Ein Funken Hoffnung
4322|A|0|50|4282|0|0|0|Marshal Windsor|Gefängnisausbruch!
4341|A|0|50|3701|1455|39.1|56.2|König Magni Bronzebeard|Kharan Mighthammer
4342|A|0|50|4341|0|0|0|Kharan Mighthammer|Kharans Geschichte
4361|A|0|50|4342|0|0|0|Kharan Mighthammer|Der Überbringer schlechter Botschaften...
4362|A|0|50|4361|1455|39.1|56.2|König Magni Bronzebeard|Das Schicksal des Königreichs
4601|N|0|25||0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!
4602|N|0|25||0|0|0|Der Funkelmat 5200|Der Funkelmat 5200!
4726|N|0|50||1428|65.2|24|Tinkee Steamboil|Brutlingessenz
4734|N|0|57|4810|1428|65.2|24|Tinkee Steamboil|Ei-Frosten
4735|N|0|57|4734|1428|65.2|24|Tinkee Steamboil|Eiersammlung
4742|N|0|57||0|0|0|Spitzel der Schmetterschilde|Siegel des Aufstiegs
4743|N|0|57|4742|0|0|0|Spitzel der Schmetterschilde|Siegel des Aufstiegs
4764|A|0|57||1428|84.8|69.1|Mayara Brightwing|Doomriggers Schnalle
4787|N|0|40|3527|1446|67|22.4|Yeh'kinya|Das uralte Ei
4808|N|0|50|4726|1428|65.2|24|Tinkee Steamboil|Felnok Steelspring
4809|N|0|50|4808|1452|61.6|38.6|Felnok Steelspring|Hörner der Eiswindschimären
4810|N|0|50|4809|1452|61.6|38.6|Felnok Steelspring|Rückkehr zu Tinkee
4903|H|0|55||1418|5.8|47.5|Kriegsherr Goretooth|Befehl des Kriegsherrn
4941|H|0|55|4903|1418|5.8|47.5|Kriegsherr Goretooth|Eitriggs Weisheit
4974|H|0|55|4941|1454|31.7|37.8|Thrall|Für die Horde!
4981|H|0|55||1418|5.9|47.6|Lexlort|Agentin Bijou
4982|H|0|55|4981|0|0|0|Bijou|Bijous Habseligkeiten
5001|A|0|55||0|0|0|Bijou|Bijous Habseligkeiten
5002|A|0|55|5001|0|0|0|Bijou|Nachricht an Maxwell
5065|N|0|40|3528|1446|66.9|24|Ausgrabungsleiter Ironboot|Die verlorenen Schrifttafeln von Mosh'aru
5066|A|0|50||1453|56.4|74.1|Ausrufer Goodman|Der Ruf zu den Waffen: Die Pestländer!
5089|A|0|55||0|0|0|Fund: General Drakkisaths Befehl|General Drakkisaths Befehl
5092|A|0|50||1422|42.7|84|Kommandant Ashlam Valorfist|Den Weg räumen
5093|H|0|50||1454|37.7|75.2|Kriegsrufer Gorlach|Der Ruf zu den Waffen: Die Pestländer!
5096|H|0|50||1420|83.1|68.9|Hochexekutor Derrington|Scharlachrote Ablenkung
5097|A|0|50|5092|1422|42.7|84|Kommandant Ashlam Valorfist|Turm um Turm
5098|H|0|50|5096|1420|83.1|68.9|Hochexekutor Derrington|Turm um Turm
5103|N|0|55||0|0|0|Menschliche Überreste|Heißer, feuriger Tod
5122|N|0|55||0|0|0|Aurius|Das Medaillon des Glaubens
5126|N|67|55||1452|63.8|73.8|Lorax|Lorax' Geschichte
5160|N|0|57||0|0|0|Awbee|Die oberste Beschützerin
5161|N|0|57|5160|1452|54.5|51.2|Haleh|Der Zorn des blauen Drachenschwarms
5162|N|0|57|5161|1452|54.5|51.2|Haleh|Der Zorn des blauen Drachenschwarms
5164|N|0|57|5162|1422|39.4|66.8|Jeziba|Verzeichnis der Abtrünnigen
5212|N|0|55||1423|71.7|49.9|Betina Bigglezink|Das Fleisch lügt nicht
5244|A|0|53||1452|52|30.4|Wynd Nightchaser|Die Ruinen von Kel'Theril
5245|A|0|53|5244|1452|52.1|30.4|Jaron Stoneshaper|Die gequälten Seelen von Kel'Theril
5246|A|0|53|5245|1423|46.5|16|Aurora Skycaller|Fragmente der Vergangenheit
5251|N|0|55||1423|71.6|50.1|Fürst Nicholas Zverenhoff|Der Archivar
5262|N|0|55|5251|0|0|0|Fund: Kopf von Balnazzar|Die Wahrheit zeigt sich mit Macht
5281|N|0|55||1423|69.9|53.7|Verwalter Alen|Die ruhelosen Seelen
5382|N|0|55||1422|70.2|73.7|Eva Sarkhoff|Doktor Theolen Krastinov, der Schlächter
5384|N|0|55|5515|1422|70.2|73.7|Eva Sarkhoff|Kirtonos der Herold
5461|N|0|57|5384|1422|70.6|74.1|Magistrat Marduke|Der Mensch Ras Frostraunen
5462|N|0|57|5461|1422|70.6|74.1|Magistrat Marduke|Der Sterbende Ras Frostraunen
5463|N|0|57|5462|1423|71.9|48.3|Leonid Barthalomew der Geachtete|Menethils Geschenk
5464|N|0|57|5463|0|0|0|Menethils Geschenk|Menethils Geschenk
5465|N|0|57|5464|1423|71.9|48.3|Leonid Barthalomew der Geachtete|Seelengebundenes Andenken
5505|A|0|55|5803|1422|42.7|83.8|Alchimist Arbington|Der Schlüssel zur Scholomance
5511|H|0|55|5804|1420|83.1|68.9|Hochexekutor Derrington|Der Schlüssel zur Scholomance
5514|H|0|55|964|1420|83.3|69.2|Apotheker Dithers|Sold reimt sich auf...
5515|N|0|55|5382|1422|70.2|73.7|Eva Sarkhoff|Krastinovs Tasche der Schrecken
5522|N|0|57|4735|1428|65.2|24|Tinkee Steamboil|Leonid Barthalomew
5527|N|0|56||1450|51.7|45.1|Rabine Saturna|Ein Reliquiar der Reinheit
5531|N|0|57|5522|1423|71.9|48.3|Leonid Barthalomew der Geachtete|Betina Bigglezink
5533|A|0|55|5097|1422|42.7|84|Kommandant Ashlam Valorfist|Scholomance
5537|A|0|55|5533|1422|42.7|83.8|Alchimist Arbington|Skelettfragmente
5538|A|0|55|5537|1422|42.7|83.8|Alchimist Arbington|Sold reimt sich auf...
5542|N|0|52||1423|5.2|35.6|Tirion Fordring|Dämonenhunde
5543|N|0|52||1423|5.2|35.6|Tirion Fordring|Blutgefärbter Himmel
5544|N|0|52||1423|5.2|35.6|Tirion Fordring|Aassammlung
5722|H|0|9||1456|70.1|29.5|Rahauro|Die Suche nach dem verloren gegangenen Ranzen
5726|H|0|9||1454|31.7|37.8|Thrall|Verborgene Feinde
5727|H|0|9|5726|1454|31.7|37.8|Thrall|Verborgene Feinde
5742|N|0|52|a,5542,5543,5544|1423|5.2|35.6|Tirion Fordring|Erlösung
5781|N|0|52|5742|1423|5.2|35.6|Tirion Fordring|Von vergessenen Erinnerungen
5801|A|0|55|5538|1446|51.5|28.8|Krinkle Goodsteel|Feuerfeder geschmiedet
5802|H|0|55|5514|1446|51.5|28.8|Krinkle Goodsteel|Feuerfeder geschmiedet
5803|A|0|55|5801|1422|42.7|83.8|Alchimist Arbington|Arajs Skarabäus
5804|H|0|55|5802|1420|83.3|69.2|Apotheker Dithers|Arajs Skarabäus
5845|N|0|52|5781|1423|5.2|35.6|Tirion Fordring|Von verlorener Ehre
5846|N|0|52|5845|1423|5.2|35.6|Tirion Fordring|Von Liebe und Familie
6022|H|0|54||1423|22.2|63.5|Nathanos Blightcaller|Töten zu einem bestimmten Zweck
6042|H|0|54||1423|22.2|63.5|Nathanos Blightcaller|Die kleinen Ärgernisse des Un-Lebens
6133|H|0|54||1423|22.2|63.5|Nathanos Blightcaller|Das Ersuchen des Waldläuferlords
6135|H|0|56|a,6022,6042,6133|1423|22.2|63.5|Nathanos Blightcaller|Dämmerschwinge, oh, wie ich Euch hasse...
6136|H|0|56|a,6022,6042,6133|1423|22.2|63.5|Nathanos Blightcaller|Der Korpulente
6402|A|0|50|4322|1428|84.7|69|Marshal Maxwell|Treffen in Stormwind
6403|A|0|50|6402|1453|73.6|91|Reginald Windsor|Die große Maskerade
6501|A|0|50|6403|1453|80.2|38.4|Hochlord Bolvar Fordragon|Das Großdrachenauge
6502|A|0|50|6501|1452|54.5|51.2|Haleh|Drachenfeueramulett
6522|H|0|28||0|0|0|Fund: Kleine Rolle|Eine unheilige Allianz
6564|H|0|17||0|0|0|Fund: Feuchte Notiz|Treue zu den Alten Göttern
6566|H|0|55|4974|1454|31.7|37.8|Thrall|Was der Wind erzählt
6567|H|0|55|6566|1454|31.7|37.8|Thrall|Der Champion der Horde
6568|H|0|55|6567|1443|54|2|Rexxar|Nachricht von Rexxar
6569|H|0|55|6568|1422|50.8|77.8|Myranda die Vettel|Oculus-Illusionen
6570|H|0|55|6569|1422|50.8|77.8|Myranda die Vettel|Aschenschwinge
6582|H|0|55|6570|1445|56.7|87.7|Aschenschwinge|Die Prüfung der Schädel, Scryer
6583|H|0|55|6570|1445|56.7|87.7|Aschenschwinge|Die Prüfung der Schädel, Somnus
6584|H|0|55|6570|1445|56.7|87.7|Aschenschwinge|Die Prüfung der Schädel, Chronalis
6585|H|0|55|a,6582,6583,6584|1445|56.7|87.7|Aschenschwinge|Die Prüfung der Schädel, Axtroz
6601|H|0|55|6585|1445|56.7|87.7|Aschenschwinge|Aufstieg...
6602|H|0|55|6601|1443|54|2|Rexxar|Blut des schwarzen Großdrachen-Helden
6627|H|0|25|1154|1442|78.8|45.7|Braug Dimspirit|Test der Lehre
6628|H|0|25|1160|1458|57.8|65.4|Parqual Fintallas|Test der Lehre
6804|N|0|55||1447|79.3|73.7|Fürst Hydraxis|Vergiftetes Wasser
6805|N|0|55||1447|79.3|73.7|Fürst Hydraxis|Stürmer und Rumpler
7044|N|0|41||1443|31.9|63.8|Cavindra|Legenden von Maraudon
7046|N|0|41|7044|0|0|0|Celebras der Erlöste|Das Szepter von Celebras
7461|N|0|56||0|0|0|Uralte Shen'dralar|Der innere Wahnsinn
7507|N|3|60||0|0|0|Fund: Nostros Kompendium des Drachentötens|Nostros Kompendium
7508|N|3|60|7507|0|0|0|Fund: Eine stumpfe und glanzlose Elfenklinge|Das Schmieden von Quel'Serrar
7563|N|256|60||1428|12.7|31.6|Mor'zul Bloodbringer|Kochendes Blut
7564|N|256|60|7563|1428|12.7|31.6|Mor'zul Bloodbringer|Garzeeki Wildeyes
7623|N|256|60||1428|12.4|31.6|Gorzeeki Wildeyes|Lord Banehollow
7624|N|256|60|7623|1448|35.9|44.4|Lord Banehollow|Ulathek der Verräter
7625|N|256|60|7624|1448|35.9|44.4|Lord Banehollow|Xorothianischer Sternenstaub
7626|N|256|60|7564|1428|12.7|31.6|Mor'zul Bloodbringer|Die Glocke von Dethmoora
7627|N|256|60|7564|1428|12.7|31.6|Mor'zul Bloodbringer|Das Rad des Schwarzen Marsches
7628|N|256|60|7564|1428|12.7|31.6|Mor'zul Bloodbringer|Die Altarkerze des Jüngsten Gerichts
7629|N|256|60|7625|1428|12.4|31.6|Gorzeeki Wildeyes|Wichtellieferung
7630|N|256|60|a,7626,7627,7628|1428|12.4|31.6|Gorzeeki Wildeyes|Arkanit
7632|N|4|60||0|0|0|Behälter des Feuerfürsten|Das uralte Blatt
7637|A|2|60|7638|1453|48.4|50.2|Lord Grayson Shadowbreaker|Ein Opfer darbieten
7638|A|2|60||1453|50.5|47.5|Duthorian Rall|Lord Grayson Shadowbreaker
7639|A|2|60|7637|1455|24.7|8.2|Hohepriester Rohan|Lass Gerechtigkeit walten
7640|A|2|60|7639|1453|48.4|50.2|Lord Grayson Shadowbreaker|Der Exorzismus des Schreckenstals
7641|A|2|60|7640|1453|48.4|50.2|Lord Grayson Shadowbreaker|Grimand Elmores Werk
7642|A|2|60|7641|1453|59.7|33.8|Grimand Elmore|Fünf Dinge
7643|A|2|60|7642|1453|48.4|50.2|Lord Grayson Shadowbreaker|Der uralte Pferdegeist
7644|A|2|60|7643|0|0|0|Uralter Pferdegeist|Gesegnetes Arkanitpferdegeschirr
7646|A|2|60|7644|1453|48.4|50.2|Lord Grayson Shadowbreaker|Das Orakel der Anrufung
7667|H|64|58||1454|38.7|35.9|Sagorne Creststrider|Materielle Unterstützung
8151|N|4|50||1457|42.2|7.3|Dorion|Der Talisman des Jägers
8153|N|4|50|8151|1447|42.4|42.6|Ogtinc|Gehörnte Renner
8231|N|4|50|8153|1447|42.4|42.6|Ogtinc|Wellenjagd
8234|N|8|50||1416|86|78.9|Lord Jorach Ravenholdt|Die versiegelte azurblaue Tasche
8235|N|8|50|8234|1447|29.2|40.2|Erzmagier Xylem|Verschlüsselte Fragmente
8251|N|128|50||1447|29.2|40.2|Erzmagier Xylem|Magischer Staub
8252|N|128|50|8251|1447|29.2|40.2|Erzmagier Xylem|Die Koralle der Sirenen
8254|N|16|50||1453|49.5|45.2|Bruder Joshua|Cenarische Hilfe
8255|N|16|50|8254|1447|42.4|42.6|Ogtinc|Renner für einen höheren Zweck
8256|N|16|50|8255|1447|42.4|42.6|Ogtinc|Sekret des Untodes
8286|N|0|60||1451|49.5|36.5|Baristolth der Sandstürme|Was uns morgen erwartet
8288|N|0|60|8286|1451|49.5|36.5|Baristolth der Sandstürme|Nur einer kann sich erheben
8301|N|0|60|8288|1451|49.5|36.5|Baristolth der Sandstürme|Der Pfad des Gerechten
8303|N|0|60|8301|1451|49.5|36.5|Baristolth der Sandstürme|Anachronos
8305|N|0|60|8303|1446|65.3|50|Anachronos|Lang Vergessenes
8410|H|64|50||1456|22|18.8|Beram Skychaser|Elementarbeherrschung
8411|H|64|50||1416|80.5|66.9|Bath'rah der Windbehüter|Die Beherrschung der Elemente
8412|H|64|50|8410,8411|1416|80.5|66.9|Bath'rah der Windbehüter|Geistertotem
8414|A|2|50||1422|42.7|84|Kommandant Ashlam Valorfist|Austreibung des Bösen
8416|A|2|50|8414|1422|52|83.3|Hohepriester Thel'danis|Gereinigte Geißelsteine
8419|N|256|50||1453|39.2|85|Demisette Cloyce|Die Bitte eines Wichtels
8420|N|256|50||1448|41.4|45|Impsy|Heiß und brennend
8421|N|256|50|8419,8420|1448|41.4|45|Impsy|Das richtige Zeug
8423|N|1|50||1435|34.3|66.1|Gefallener Held der Horde|Kriegerverwandtschaft
8424|N|1|50|8423|1435|34.3|66.1|Gefallener Held der Horde|Krieg den Schattenanbetern
8519|N|0|60|8305|1451|28.7|89.1|Kristallträne|Eine Spielfigur auf dem Schachbrett der Ewigkeit
8555|N|0|60|8519|1446|65.3|50|Anachronos|Der Bund der Drachenschwärme
8905|A|1024|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8906|A|4|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8907|A|128|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8908|A|2|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8909|A|16|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8910|A|8|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8911|A|256|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8912|A|1|58||1455|43.5|52.6|Deliana|Ein aufrichtiges Angebot
8913|H|1024|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8914|H|4|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8915|H|128|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8916|H|16|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8917|H|8|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8918|H|64|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8919|H|256|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8920|H|1|58||1454|35|38.3|Mokvar|Ein aufrichtiges Angebot
8921|N|0|58|8922,8923|1446|52.5|27.2|Mux Manascrambler|Der Ektoplasmadestillierer
8922|A|0|58|8905,8906,8907,8908,8909,8910,8911,8912|1455|43.5|52.6|Deliana|Ein übernatürlicher Apparat
8923|H|0|58|8913,8914,8915,8916,8917,8918,8919,8920|1454|35|38.3|Mokvar|Ein übernatürlicher Apparat
8924|N|0|58|8921|1446|52.5|27.2|Mux Manascrambler|Ektoplasmajagd
8925|N|0|58|8924|1446|52.5|27.2|Mux Manascrambler|Eine portable Energiequelle
8926|A|1024|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8927|H|1024|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8928|N|0|58|8925|1446|52.5|27.2|Mux Manascrambler|Ein verschlagener Händler
8929|A|0|58|8926,8931,8932,8933,8934,8935,8936,8937|1455|43.5|52.6|Deliana|Suche nach Anthion
8930|H|0|58|8927,8938,8939,8940,8941,8942,8943,8944|1454|35|38.3|Mokvar|Suche nach Anthion
8931|A|4|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8932|A|128|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8933|A|2|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8934|A|16|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8935|A|8|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8936|A|256|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8937|A|1|58|8977|1455|43.5|52.6|Deliana|Die angemessene Entlohnung
8938|H|4|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8939|H|128|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8940|H|16|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8941|H|8|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8942|H|64|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8943|H|256|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8944|H|1|58|8978|1454|35|38.3|Mokvar|Die angemessene Entlohnung
8945|N|0|58|8929,8930|1423|26.1|11.3|Anthion Harmon|Die letzte Bitte eines toten Mannes
8946|N|0|58|8945|0|0|0|Ysida Harmon|Lebensbeweis
8947|N|0|58|8946|1423|26.1|11.3|Anthion Harmon|Anthions merkwürdige Anforderung
8948|N|0|58|8947|1423|26.1|11.3|Anthion Harmon|Anthions alter Freund
8949|N|0|58|8948|0|0|0|Falrin Treeshaper|Falrins Rachefeldzug
8950|N|0|58|8949|0|0|0|Falrin Treeshaper|Die Verzauberung des Aufhetzers
8951|A|1024|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8952|A|4|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8953|A|128|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8954|A|2|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8955|A|16|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8956|A|8|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8957|H|64|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8958|A|256|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8959|A|1|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
8960|A|0|58|8951,8952,8953,8954,8955,8956,8958,8959|1455|43.5|52.6|Deliana|Bodleys trauriges Schicksal
8961|N|0|58|8960,9032|0|0|0|Bodley|Die drei Könige der Flammen
8962|N|0|58|8961|0|0|0|Bodley|Komponenten von großer Wichtigkeit
8963|N|0|58|8961|0|0|0|Bodley|Komponenten von großer Wichtigkeit
8964|N|0|58|8961|0|0|0|Bodley|Komponenten von großer Wichtigkeit
8965|N|0|58|8961|0|0|0|Bodley|Komponenten von großer Wichtigkeit
8966|N|0|58|8962,8963,8964,8965|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett
8967|N|0|58|8962,8963,8964,8965|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett
8968|N|0|58|8962,8963,8964,8965|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett
8969|N|0|58|8962,8963,8964,8965|0|0|0|Bodley|Das linke Stück von Lord Valthalaks Amulett
8970|N|0|58|8966,8967,8968,8969|0|0|0|Bodley|Ich sehe die Insel Alcaz in Eurer Zukunft
8977|A|0|58|8928|1446|52.5|27.2|Mux Manascrambler|Rückkehr zu Deliana
8978|H|0|58|8928|1446|52.5|27.2|Mux Manascrambler|Rückkehr zu Mokvar
8985|N|0|58|8970|0|0|0|Bodley|Mehr Komponenten von großer Wichtigkeit
8986|N|0|58|8970|0|0|0|Bodley|Mehr Komponenten von großer Wichtigkeit
8987|N|0|58|8970|0|0|0|Bodley|Mehr Komponenten von großer Wichtigkeit
8988|N|0|58|8970|0|0|0|Bodley|Mehr Komponenten von großer Wichtigkeit
8989|N|0|58|8985,8986,8987,8988|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett
8990|N|0|58|8985,8986,8987,8988|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett
8991|N|0|58|8985,8986,8987,8988|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett
8992|N|0|58|8985,8986,8987,8988|0|0|0|Bodley|Das rechte Stück von Lord Valthalaks Amulett
8994|N|0|58|8989,8990,8991,8992|0|0|0|Bodley|Letzte Vorbereitungen
8995|N|0|58|8994|0|0|0|Bodley|Mea Culpa, Lord Valthalak
9015|N|0|58|8950|0|0|0|Falrin Treeshaper|Die Herausforderung
9016|H|1024|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
9017|H|4|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
9018|H|128|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
9019|H|16|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
9020|H|8|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
9021|H|256|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
9022|H|1|58|9015|1423|26.1|11.3|Anthion Harmon|Anthions Abschiedsworte
9032|H|0|58|8957,9016,9017,9018,9019,9020,9021,9022|1454|35|38.3|Mokvar|Bodleys trauriges Schicksal
9051|N|1024|50|9052|1449|71.6|76|Torwa Pathfinder|Giftexperiment
9052|N|1024|50||1449|71.6|76|Torwa Pathfinder|Blutblütengift
91858|H|2|18||1420|22.1|44.7|Danitha Morr|Diplomatischer Zwischenfall
91859|H|2|18|91858|1421|43.4|41.1|Trevan Rol|Ein seltsames Paar
91860|H|2|18|91859|1421|45.8|41.9|Todeswache Baldren|Ein grausiges Schicksal
91861|H|2|18|91860|1421|65|34.1|Verkohlte Überreste|In die Burg Fenris
91862|H|2|18|91861|1421|65.5|23.3|Lumina Windsinger|Lumina Windsinger
92345|A|0|45||1447|11.8|78.4|Kommandantin Truesong|Unter Nordrassil
92346|H|0|45||1447|22.6|51.4|Jediga|Unter Nordrassil
92432|A|0|30||1424|48.3|60|Abgesandter Jacques|Eine alarmierende Bitte
92434|H|0|30|545|1424|61.6|20.9|Magus Wordeen Voidglare|Blut in den Straßen
92458|A|0|24|92432|1421|68.6|45.1|Abbild der Erzmagierin Modera|Das Herz der Störung
92742|A|0|9||1436|52.5|53|Alba Fairmoon|Test der Brunnen
92744|A|0|9||1436|52.5|53|Alba Fairmoon|Murlochkiemen
92745|A|0|9|a,92742,92744|1436|52.5|53|Alba Fairmoon|Der Status der Minen
92747|A|0|9|92745|1436|52.5|53|Alba Fairmoon|Moonbrookspionage
92748|A|0|9|92747|1436|52.5|53|Alba Fairmoon|Explosive Beratung
92749|A|0|9|92748|1453|61.9|30.6|Sprite Jumpsprocket|Ein explosiver Plan
92750|A|0|9|92748|1453|61.9|30.6|Sprite Jumpsprocket|Detonation aus der Ferne
92751|A|0|9|92750|1453|80.3|70.1|Jasper Fel|Detonation aus der Ferne
92752|A|0|9|a,92749,92751|1453|61.9|30.6|Sprite Jumpsprocket|Explosive Beratung
92914|N|0|35||0|0|0|Pylon der Shen'dralar|Seltsame Pylonen
93016|N|0|35|96018|0|0|0|Mordent Evenshade|Eine kurze Geschichtsstunde
93341|N|0|35|93394|0|0|0|Mithera|Verlorene Gärten
93394|N|0|35|93016|0|0|0|Mordent Evenshade|Ein Treffen mit dem Magister
93404|N|0|35|93594|0|0|0|Waldemar|Fäulnis und Bedauern
93594|N|0|35|93341|0|0|0|Mithera|Wort aus dem Wald
93601|N|0|35|93404|0|0|0|Waldemar|Die Frage nach der Schuld
93680|H|0|30||1424|61.6|20.9|Magus Wordeen Voidglare|Schlüssel zur Stadt
93786|H|0|35||2548|59.4|45.6|Krom'rosh|Eine blutige Botschaft
93787|H|0|36||2548|59.4|45.6|Krom'rosh|Das Füllhorn plündern
94483|H|0|36|a,93786,93787|2548|59.4|45.6|Krom'rosh|Zeigt ihnen, wie es geht
94672|H|0|36|94483|2548|59.5|44|Tran'gul|Die Ausbreitung des Zwielichts
94680|H|0|36|94483|2548|59.5|44|Tran'gul|Twilight-Schreiben
94727|H|0|36|a,94672,94680|2548|59.5|44|Tran'gul|Nach Antworten graben
94744|H|0|38|95428|2548|59.4|45.6|Krom'rosh|Der übermütige Krieger
94745|H|0|38|94744|2548|33.5|37.9|Da'grosh|Einen Weg ebnen
94748|H|0|38|94744|2548|33.5|37.9|Da'grosh|Ihre Ketten brechen
94768|H|0|38|a,94745,94748|2548|33.5|37.9|Da'grosh|Bringt mir seinen Kopf
94789|A|64|30||1455|47.1|13.8|Eldrun Stormbreaker|Ruf der Luft
94879|A|0|36||2548|66.8|81.1|Ashe Amberhall|Verstreutes Wissen
94881|A|0|36||2548|66.8|81.1|Ashe Amberhall|Seltsame Schmuckstücke
94886|A|0|38|94879|2548|66.7|81|Demar Brant|Die westliche Front
94888|A|0|38|94886|2548|30.7|49.1|Sergeant Riftan|Kein Soldat bleibt zurück
94889|A|0|38|94886|2548|30.7|49.1|Sergeant Riftan|Einen Weg ebnen
94890|A|0|38|a,94888,94889|2548|30.7|49.1|Sergeant Riftan|Bringt mir seinen Kopf
94907|A|0|36|94881|2548|66.8|81.1|Ashe Amberhall|Ein kleiner Gefallen
94973|H|0|38||0|0|0|Fund: Abguss von Krol'Dok|Abguss von Krol'Dok
94980|A|0|38||0|0|0|Fund: Abguss von Krol'Dok|Abguss von Krol'Dok
94983|A|0|38|94890|2548|30.7|49.1|Sergeant Riftan|Twilight-Andenken
94997|A|0|38|94983|2548|30.7|49.1|Sergeant Riftan|Verweilende Essenz
95034|H|2|18|96204|1421|43.4|41|Lumina Windsinger|Die Schuld
95036|H|2|20|95034|1421|43.4|41|Lumina Windsinger|Eine mondgeküsste Klinge
95111|H|2|20|95036|1421|43.4|41.1|Trevan Rol|Ein unterschätztes Talent
95125|H|2|20|95111|1424|60.4|26.2|Ott|Otts Meisterwerk
95126|H|2|20|95125|1424|60.4|26.2|Ott|Die Mondsilberklinge
95194|A|0|48||1453|78.3|70.7|Meister Mathias Shaw|Der Spitzel von Theramore
95196|A|0|48|95194|1445|66.2|45.1|Sully McCleary|Nur kein Aufsehen erregen!
95198|A|0|48|95196|1445|63.5|42.3|Sully McCleary|Die Rückkehr des Königs?
95262|A|0|48|95198|1445|63.5|42.3|Sully McCleary|Das geheime Gefängnis
95278|H|0|38|94768|2548|33.5|37.9|Da'grosh|Es ist Zeit, Bruder...
95284|H|0|48||1445|35.2|30.7|Nazeer Bloodpike|Die Elite der Elite
95285|H|0|48|95284|1445|70.3|18.9|Sergeant Ulka|Zur falschen Zeit am rechten Ort
95309|H|0|48|95285|1445|70.3|18.9|Sergeant Ulka|Kein Orc bleibt zurück
95417|H|0|36|94727|2548|50|47|Clubtoe|Die Lilanen
95418|H|0|36|95427|2548|50|47|Clubtoe|Weitersagen
95420|H|0|36|95418|2548|59.5|44|Tran'gul|Land der Riesen
95424|H|0|36|95420|2548|64.5|14.7|Clugfist|Macht gibt recht
95425|H|0|36|95420|2548|64.5|14.7|Clugfist|Unwürdiger Champion
95427|H|0|36|a,95601,95602|2548|50|47|Clubtoe|Nie mehr Twilight-Hammer!
95428|H|0|36|a,95424,95425|2548|64.5|14.7|Clugfist|Clugfists Erlass
95454|H|0|48|95309|0|0|0|Commander Folkar|Die Ehre der Kor'kron
95601|H|0|36|95417|2548|48|48|Twilight-Schläger|Die Lilanen
95602|H|0|36|94727|2548|50|47|Clubtoe|Krank machende Lichter
95647|A|0|24||1437|11.9|58.8|Caitlin Grassman|Im Dickicht verloren
95663|H|0|24||1417|74.5|35.6|Zaruk|Gerüchte von den Dragonmaw
95664|H|0|24||0|0|0|Fund: Relikt der Titanen|Wissen der Ältesten
95748|H|0|30|629|1434|32.3|27.7|Kin'weelay|Die alten Legenden der Gurubashi
95770|H|0|30|95748|1434|32.3|27.7|Kin'weelay|Die Suche nach der verlorenen Stadt
95772|A|0|24||1433|25.8|46.4|Dorin Songblade|Suche nach Songblade
95773|H|0|30|95748|1434|32.2|28.9|Kommandant Aggro'gosh|Feinde im Wasser
95775|H|0|30|95770|1434|32.3|27.7|Kin'weelay|Die Versunkene Stadt
95786|A|0|30|205|1434|37.8|3.6|Bruder Nimetz|Eine Bekanntschaft in Southshore
95787|A|0|30|95786|1424|50.6|57.1|Meister der Lehren Dibbs|Zwei mit Wasser einnehmen
95788|A|0|30|95786|1424|50.6|57.1|Meister der Lehren Dibbs|Die Magie der Versunkenen Stadt
95810|A|0|24||0|0|0|Fund: Relikt der Titanen|Reliktbeförderung
96010|N|0|35|92914|0|0|0|Mordent Evenshade|Die Fragmente der Pylonen
96018|N|0|35|96010|0|0|0|Mordent Evenshade|Energie für die Pylonen
96135|A|64|30|79358|1417|59.8|27.6|Veyric Thunderhame|Hört meinen Ruf
96204|H|2|18|91862|1421|65.5|23.3|Lumina Windsinger|Der Zorn der Windformerin
96335|N|0|48||0|0|0|Mason Connery|Der Mann in Eisenketten
96337|N|0|48|96335|0|0|0|Mason Connery|Wertvoller als Gold
96369|H|0|48|95454|0|0|0|Perfumed Note|Schlechte Nachrichten für Folkar
96391|A|0|9||0|0|0|Fund: Dunkeleisenkarte|Karte des Untergrunds
96984|H|0|24|92434|1421|68.6|45.1|Abbild der Erzmagierin Modera|Das Herz der Störung
97288|H|0|15||0|0|0|Fund: Monströser Kopf|Endlose Qual
97289|H|0|15|97288|1458|48.8|69.3|Apothekermeister Faranell|Endlose Qual
97290|H|0|15|97289|1458|45.9|61.7|Unfertige Monstrosität|Endlose Qual
97291|H|0|15|97290|1458|48.8|69.3|Apothekermeister Faranell|Endlose Qual
97327|N|0|55||1447|42|38.9|Ekkal|Schwarzschlundbeutel
99156|H|0|6|356|1420|65.5|60.2|Todeswache Linnea|Patrouille zur Rückendeckung]]
