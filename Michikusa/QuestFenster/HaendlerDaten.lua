if not MichikusaKern.an("QuestFenster") then return end -- Erzeugt von _wege/haendler_bauen.py, nicht von Hand aendern. Quellen: QuestieDB Forever (GPL-3.0), OneForAll 6.22.0 (GPL-3.0), Preise, Klassen und Ruf aus den Spieldaten.
QuestFensterHaendler = {
  -- Nummer|Seite|Karte|x|y|Name
  haendler = [[54|A|1429|41.5|65.9|Corina Steele
66|A|1429|41.8|67.2|Tharynn Bouden
74|A|1429|41.4|65.6|Kurran Steele
78|A|1429|47.2|41.9|Janos Hammerknuckle
151|A|1429|44|65.9|Brog Hamfist
152|A|1429|47.5|41.6|Bruder Danil
167|A|1432|34|46.5|Morhan Coppertongue
190|A|1429|47.6|41.4|Dermot Johns
222|A|1432|42.9|9.9|Nillen Andemar
225|A|1431|73.6|50|Gavin Gnarltree
226|A|1431|74|48.9|Morg Gnarltree
227|A|1431|74.2|44.8|Mabel Solaj
228|A|1431|73|44.4|Avette Felwood
233|A|1436|56|31.2|Bauer Saldean
239|A|1436|44.6|80.2|Grimbooze Donnerbräu
258|A|1429|42.4|89.4|Joshua Maclure
274|A|1431|73.7|44|Barkeeper Hann
277|A|1453|60|76.9|Roberto Pupellyverbos
295|A|1429|43.8|65.8|Gastwirt Farley
340|A|1453|77.5|52.7|Kendor Kabonka
372|A|1432|37.1|47.2|Karm Ironquill
384|A|1429|84.2|65.5|Katie Hunter
465|A|1429|44|65.7|Barkeeper Dobbins
483|A|1453|66.6|73.4|Elaine Trias
491|A|1436|57|47.2|Rüstmeister Lewis
734|A|1434|38|3|Corporal Bluth
777|A|1433|24|47.3|Amy Davenport
789|A|1433|22|45.5|Kimberly Hiett
790|A|1433|24.8|47.4|Karen Taylor
791|A|1433|23.7|47.3|Lindsay Ashlock
793|A|1433|25.5|46.5|Kara Adams
829|A|1426|30.1|71.5|Adlin Pridedrift
836|A|1426|28.8|66.4|Durnan Furcutter
843|A|1436|57.6|54|Gina MacGregor
844|A|1429|78.1|73|Antonio Perelli
894|A|1429|33.7|82.9|Homer Stonefield
896|A|1429|25.2|73.9|Veldan Lightfoot
945|A|1426|28.7|67.7|Rybrad Coldbank
954|A|1432|82.7|64.1|Kat Sampson
955|A|1429|24.1|73.2|Sergeant De Vries
956|A|1433|25.8|46.4|Dorin Songblade
958|A|1429|64.9|69.2|Dawn Brightstar
959|A|1429|64.7|69.5|Morley Eberlein
960|A|1431|73.8|45.1|Gunder Thornbush
980|H|1435|45.1|50.4|Grimnal
981|H|1435|45.7|50.9|Hartash
982|H|1435|46.5|54.3|Thultash
983|H|1435|45.8|52.8|Thultazor
984|H|1435|45.1|51.4|Thralosh
989|H|1435|44.8|56.6|Banalash
1104|A|1426|28.8|67.8|Grundel Harkin
1146|H|1434|32.4|27.9|Vharr
1147|H|1434|31.6|29.2|Hragran
1148|H|1434|32.7|29.2|Nerrist
1149|H|1434|31.6|27.9|Uthok
1198|A|1429|83.3|66.1|Rallic Finn
1213|A|1429|47.7|41.4|Godric Rothgar
1214|A|1432|64.8|66|Aldren Cordon
1237|A|1426|68.6|54.6|Kazan Mogosh
1238|A|1426|45.2|51.9|Gamili Frosthide
1240|A|1426|45.2|51.8|Boran Ironclink
1243|A|1426|40.7|65.1|Hegnar Rumbleshot
1247|A|1426|47.4|52.5|Gastwirt Belm
1249|A|1429|25.2|74.1|Rüstmeister Hudson
1250|A|1429|83.3|66.7|Drake Lindgren
1257|A|1453|62.8|75|Keldric Boucher
1261|A|1426|63.5|50.6|Veron Amberstill
1263|A|1426|63.1|50.9|Yarlyn Amberstill
1273|A|1426|45.3|52.2|Grawn Thromwyn
1275|A|1453|63.1|74.9|Kyra Boucher
1285|A|1453|64.8|72.2|Thurman Mullby
1286|A|1453|64.7|71.3|Edna Mullby
1287|A|1453|64.1|68.4|Marda Weller
1289|A|1453|64.2|68.6|Gunther Weller
1291|A|1453|62|67.8|Carla Granger
1294|A|1453|61.9|67.2|Aldric Moore
1295|A|1453|62|67.5|Lara Moore
1296|A|1428|85.2|68.4|Felder Stover
1297|A|1453|58.7|68.7|Lina Stover
1298|A|1453|58.4|69|Frederick Stover
1299|A|1453|58.3|67.2|Lisbeth Schneider
1301|A|1453|59.9|77.7|Julia Gallina
1302|A|1453|69.2|71.8|Bernard Gump
1303|A|1453|69.3|71.3|Felicia Gump
1304|A|1453|42.4|76.9|Darian Singh
1305|A|1453|42|82.7|Jarel Moor
1307|A|1453|44.6|86.3|Charys Yserian
1308|A|1453|47.4|82.5|Owen Vaughn
1309|A|1453|51.8|83.5|Wynne Larson
1310|A|1453|52.6|83.7|Evan Larson
1311|A|1453|51.5|94.1|Joachim Brenlow
1312|A|1453|52.9|74.8|Ardwyn Cailen
1313|A|1453|55.9|85.6|Maria Lumere
1314|A|1453|53.2|82|Duncan Cullen
1315|A|1453|53|74.9|Allan Hafgan
1316|A|1453|51.8|75.1|Adair Gilroy
1318|A|1453|52.8|74.3|Jessara Cordell
1319|A|1453|69.2|57.6|Bryan Cross
1320|A|1453|71.9|62|Seoman Griffith
1321|A|1453|71.7|62.2|Alyssa Griffith
1322|A|1443|67.9|8.3|Maxton Strang
1323|A|1453|77.2|61|Osric Strang
1324|A|1453|77.2|57.4|Heinrich Stone
1325|A|1453|80.3|70.1|Jasper Fel
1326|A|1453|78.6|70.9|Sloan McCoy
1328|A|1453|76.5|54.3|Elly Langston
1333|A|1453|73|57.5|Gerik Koen
1339|A|1453|71.7|58.2|Mayda Thane
1341|A|1453|77.5|61.3|Wilhelm Strang
1347|A|1453|53.1|81.8|Alexandra Bolero
1348|A|1453|48.1|55.1|Gregory Ardus
1349|A|1453|53.5|57.6|Agustus Moulaine
1350|A|1453|53.2|57.9|Theresa Moulaine
1351|A|1453|53.3|45.3|Bruder Cassius
1362|A|1432|24.1|18.2|Gothor Brumn
1381|H|1434|32.6|27.9|Krakk
1407|H|1418|2.9|47.2|Sranda
1441|A|1437|11.4|59.7|Brak Durnad
1448|A|1437|10.8|56.8|Neal Allen
1450|A|1437|11.5|59.9|Brahnmar
1452|A|1437|12.1|58|Gruham Rumdnul
1453|A|1437|8|56.3|Dewin Shimmerdawn
1454|A|1437|8.1|55.8|Jennabink Powerseam
1456|A|1437|10.4|60.6|Kersok Prond
1457|A|1437|10.5|60.2|Samor Festivus
1459|A|1437|11.3|58.4|Naela Trance
1460|A|1437|8.6|54.3|Unger Statforth
1461|A|1437|11.3|59.6|Murndan Derth
1462|A|1437|11.1|58.3|Edwina Monzor
1463|A|1437|8.3|56.5|Falkan Armonis
1464|A|1437|10.7|61|Gastwirt Helbrek
1465|A|1432|35.6|49.1|Drac Roughcut
1469|A|1432|35.8|43.5|Vrok Blunderblast
1471|A|1417|46|47.7|Jannos Ironwill
1474|A|1432|36|45.9|Rann Flamespinner
1645|A|1429|25.4|74|Rüstmeister Hicks
1650|A|1429|83|63.3|Terry Palin
1668|A|1436|57.7|53.9|William MacGregor
1669|N|1436|43.5|66.8|Schieber der Defias
1670|A|1436|57.8|53.7|Mike Miller
1671|A|1433|16|46.2|Lamar Veisilli
1672|A|1431|75.7|44.6|Lohgan Eva
1673|A|1431|76.3|45.3|Alyssa Eva
1678|A|1433|22.4|47.8|Vernon Hale
1682|A|1432|34.8|48.6|Yanni Stoutheart
1684|A|1432|40.3|39.3|Khara Deepwater
1685|A|1432|82.5|63.4|Xandar Goodbeard
1686|A|1432|83.2|63.4|Irene Sureshot
1687|A|1432|83|63|Cliff Hadin
1690|A|1426|45.3|51.5|Thrawn Boltar
1691|A|1426|47.2|52.4|Kreg Bilmn
1692|A|1426|46.7|53.5|Golorn Frostbeard
1694|A|1426|50.1|49.4|Loslor Rudge
1695|A|1444|89.3|45.9|Rendow
1697|A|1426|30.4|46|Keeg Gibn
1698|A|1426|69|55.9|Frast Dokner
2046|A|1429|41.7|65.9|Andrew Krighton
2084|A|1452|51.5|30.8|Natheril Raincaller
2113|H|1420|32.4|65.7|Archibald Kava
2115|H|1420|32.3|65.4|Joshua Kien
2116|H|1420|32.4|66.2|Schmied Rand
2117|H|1420|32.4|66.4|Harold Raims
2118|H|1420|61|52.4|Abigail Shiel
2134|H|1420|61.2|52.6|Mrs. Winters
2135|H|1420|60.2|53.1|Abe Winters
2136|H|1420|60.1|53.4|Oliver Dwor
2137|H|1420|60.3|52.8|Eliza Callen
2140|H|1421|44|39.9|Edwin Harly
2264|A|1424|36.8|44.3|Schneider von Hillsbrad
2265|A|1424|32.6|45.1|Schmiedelehrling von Hillsbrad
2277|A|1424|50.6|57.1|Meister der Lehren Dibbs
2303|A|1452|52|29.3|Lyranne Feathersong
2352|A|1424|51.2|58.9|Gastwirt Anderson
2357|A|1424|52.2|55.5|Merideth Carlson
2364|A|1424|51.1|59.2|Neema
2365|A|1424|48.8|57.2|Bront Coldcleave
2366|A|1424|51.6|58.6|Barkeeper Kelly
2380|A|1424|50.9|57.1|Nandar Branson
2381|A|1424|48.9|55|Micha Yance
2383|A|1424|50.6|61|Lindea Rabonne
2388|H|1424|62.8|19|Gastwirt Shay
2393|H|1424|62.3|19|Christoph Jeffcoat
2394|H|1424|61.9|21|Mallen Swain
2397|H|1424|63.1|19.4|Derak Nightfall
2401|H|1424|62.6|19.9|Kayren Soothallow
2404|A|1424|32.1|44.4|Schmied Verringtan
2480|N|1416|38.2|38.9|Bro'kin
2481|N|1431|18|54.4|Bliztik
2482|N|1434|28.3|75.5|Zarena Cromwind
2483|N|1434|35.8|10.7|Jaquilina Dramet
2519|H|1434|32.3|27.7|Kin'weelay
2622|N|1434|28.4|76.8|Sly Garrett
2626|N|1434|27.4|77.2|Old Man Heming
2663|N|1434|28.1|74.4|Narkk
2664|N|1434|28.2|74.3|Kelsey Yance
2668|A|1431|75.9|45.6|Danielle Zipstitch
2669|A|1431|75.7|45.6|Sheri Zipstitch
2670|N|1434|28.7|76.9|Xizk Goodstitch
2672|N|1434|27|82.5|Feiger Crosby
2679|A|1437|25.6|25.8|Wenna Silkbeard
2682|A|1437|26.4|25.8|Fradd Swiftgear
2683|A|1426|21.9|31.9|Namdo Bizzfizzle
2684|N|1416|47.3|35.2|Rizz Loosebolt
2685|N|1434|28.5|75.1|Mazk Snipeshot
2687|N|1434|51|35.2|Gnaz Blunderflame
2688|N|1425|34.3|37.8|Ruppo Zipcoil
2697|A|1433|83.9|70.9|Clyde Ranthal
2698|H|1424|92|38.2|George Candarte
2699|N|1434|28.5|76|Rikqiz
2803|A|1448|62.3|25.6|Malygen
2805|A|1417|27|58.8|Deneb Walker
2806|H|1448|34.8|53.2|Bale
2808|A|1417|46.5|47.6|Vikki Lonsav
2810|A|1417|46.5|47.4|Hammon Karwn
2812|A|1417|46.3|47|Drovnar Strongbrew
2814|A|1417|45.5|47.6|Narj Deepslice
2816|A|1417|45.1|46.8|Androd Fadran
2819|H|1417|74.8|34.6|Tunkk
2820|H|1417|74.1|32.4|Graud
2821|H|1417|74.1|32.7|Keena
2832|N|1434|27|77.2|Nixxrax Fillamug
2834|N|1434|27.5|77.1|Myizz Luckycatch
2838|N|1434|28.4|76.7|Crazk Sparks
2839|N|1434|28.3|74.6|Haren Kanmae
2840|N|1434|28.3|75.2|Kizz Bluntstrike
2842|N|1434|28|77|Wigcik
2843|N|1434|27.5|77.5|Jutak
2844|N|1434|29|75.1|Hurklor
2845|N|1434|29|75|Fargon Mortalak
2846|N|1434|28.2|77.5|Blixrez Goodstitch
2847|N|1434|29.1|75.5|Jansen Underwood
2848|N|1434|28.1|78.1|Glyx Brewright
2849|N|1434|28.1|77.6|Qixdi Goodstitch
2908|H|1418|3.1|45.9|Grawl
2997|H|1456|41.4|62.4|Jyn Stonehoof
2999|H|1456|39.8|55.6|Taur Stonehoof
3000|N|1449|44.1|7.2|Gibbert
3002|H|1456|34.4|56.6|Krum Stonehoof
3003|H|1456|41.4|53.2|Fyr Mistrunner
3005|H|1456|43.8|45.1|Mahu
3010|H|1456|47.4|33.7|Mani Winterhoof
3012|H|1456|45|38.8|Nata Dawnstrider
3014|H|1456|49.6|39.6|Nida Winterhoof
3015|H|1456|47|45.7|Kuna Thunderhorn
3016|H|1456|49|34.2|Tand
3017|H|1456|47.3|42.5|Nan Mistrunner
3018|H|1456|55.5|57.1|Hogor Thunderhoof
3019|H|1456|54.1|57.2|Delgo Ragetotem
3020|H|1456|53.2|58.3|Etu Ragetotem
3021|H|1456|53|56.6|Kard Ragetotem
3022|H|1456|49.6|48.7|Sunn Ragetotem
3023|H|1456|51.6|55|Sura Wildmane
3025|H|1456|52.3|47.8|Kaga Mistrunner
3027|H|1456|51|52.5|Naal Mistrunner
3029|H|1456|55.8|47|Sewa Mistrunner
3053|N|1441|80.4|77|Synge
3072|H|1412|44.8|77|Kawnie Softbreeze
3073|H|1412|43.8|77.8|Marjak Keenblade
3074|H|1412|43.9|77.7|Varia Hardhide
3075|H|1412|43.9|77.9|Bronk Steelrage
3076|H|1412|45.3|61.3|Moorat Longstride
3077|H|1412|45.1|62.1|Mahnott Roughwound
3078|H|1412|45|62|Kennah Hawkseye
3079|H|1412|45.3|62.2|Varg Windwhisper
3080|H|1412|45.3|62.2|Harant Ironbrace
3081|H|1412|45.6|61.7|Wunna Darkmane
3085|A|1433|21.6|43.5|Gloria Femmel
3086|A|1433|17.8|44.3|Gretchen Vogel
3088|A|1433|18.8|41.3|Henry Chapal
3089|A|1433|21.6|43.2|Sherman Femmel
3090|A|1433|20|41.1|Gerald Crawley
3091|A|1433|22.1|45.5|Franklin Hamar
3092|H|1456|43.4|44.3|Tagain
3093|H|1456|42.7|43.5|Grod
3095|H|1456|42.8|44.8|Fela
3096|N|1433|69.4|79.5|Gefangener Diener von Azora
3097|A|1433|83.2|71|Bernard Brubaker
3133|A|1431|78|48.3|Herble Baubbletump
3134|N|1431|81.8|19.8|Kzixx
3135|A|1431|79.4|44.3|Malissa
3138|A|1431|75.8|48.7|Scott Carevin
3158|H|1411|42.6|67.3|Duokna
3159|H|1411|40.5|68|Kzan Thornslash
3160|H|1411|40.6|67.8|Huklah
3161|H|1411|40.5|67.8|Rarc
3162|A|1426|30.1|45.3|Brudrak Harglhelm
3163|H|1411|52|40.5|Uhgar
3164|H|1411|54.4|42.2|Jark
3165|H|1411|53|41|Ghrawt
3166|H|1411|53.1|40.9|Cutac
3167|H|1411|51.9|41.1|Wuark
3168|H|1411|53|42|Flakk
3177|A|1426|62.9|49.9|Turuk Amberstill
3178|A|1437|8|58.4|Stuart Fleming
3180|N|1437|46.5|18.4|Unternehmer der Dunkeleisenzwerge
3186|H|1411|56.3|73.4|K'waii
3187|H|1411|56.4|73.8|Tai'tasi
3291|A|1432|25.6|11.8|Greishan Ironstove
3298|A|1428|84.2|67.8|Gabrielle Chase
3312|H|1454|44.7|70|Olvia
3313|H|1454|48.1|80.5|Trak'gen
3314|H|1454|47.6|68.4|Urtharo
3315|H|1454|62.8|50.4|Tor'phan
3316|H|1454|62.9|44.7|Handor
3317|H|1454|56.5|73.8|Ollanus
3319|H|1454|56|72.7|Sana
3321|H|1454|56.2|73.2|Morgum
3322|H|1454|52.1|62.1|Kaja
3323|H|1454|45.4|56.5|Horthus
3329|H|1454|49|54.2|Kor'jus
3330|H|1454|44.4|48.1|Muragus
3331|H|1454|45.6|56|Kareth
3333|H|1454|70|29.8|Shankys
3334|H|1454|42.1|49.5|Rekkul
3335|H|1454|46|45.7|Hagrus
3342|H|1454|37.4|52.3|Shan'ti
3346|H|1454|53.9|38|Kithas
3348|H|1454|56|34.1|Kor'geld
3349|H|1454|29.7|74.2|Ukra'nor
3350|H|1454|46.1|40.9|Asoran
3351|H|1454|45.7|40.9|Magenius
3356|H|1454|82.6|24|Sumi
3358|H|1454|73.3|26.6|Gorina
3359|H|1454|73.3|42.2|Kiro
3360|H|1454|81.5|18.7|Koru
3361|H|1454|81.6|18.9|Shoma
3362|H|1454|69.4|12.2|Ogunaro Wolfrunner
3364|H|1454|63.1|51.5|Borya
3366|H|1454|63|45.5|Tamar
3367|H|1454|60.6|48.9|Felika
3368|H|1454|57.2|53.3|Borstan
3369|H|1454|58.8|52.7|Gotri
3400|H|1454|57.6|52.9|Xen'to
3405|H|1454|55|39.5|Zeal'aya
3409|H|1454|81.2|18.7|Zendo'jian
3410|H|1454|78.1|38.5|Jin'sora
3411|H|1442|73.6|95.4|Denni'ka
3413|H|1454|75.5|25.4|Sovik
3477|H|1413|51.1|29|Hraq
3479|H|1413|51.2|29.1|Nargal Deatheye
3480|H|1413|52.4|30.5|Moorane Hearthgrain
3481|H|1413|51.7|29.9|Barg
3482|H|1413|51.7|30|Tari'qa
3483|H|1413|51.2|29.1|Jahan Hawkwing
3485|H|1413|52.2|31.7|Wrahk
3486|H|1413|52.2|31.9|Halija Whitestrider
3487|H|1413|52.3|32|Kalyimah Stormcloud
3488|H|1413|51.1|29.1|Uthrok
3489|H|1413|52.6|29.8|Zargh
3490|H|1413|51.4|30.2|Hula'mahi
3491|N|1413|62.2|37.5|Ironzar
3492|N|1413|62.2|38.5|Vexspindle
3493|N|1413|62.2|38.4|Grazlix
3495|N|1413|62.6|36.3|Gagsprocket
3497|N|1413|62.8|38.2|Kilxx
3498|N|1413|61.9|38.8|Jazzik
3499|N|1413|61.9|38.7|Ranik
3500|H|1444|74.6|44.9|Tarhus
3518|A|1453|67.9|72.1|Thomas Miller
3522|H|1420|52.6|55.8|Constance Brisboise
3528|A|1421|46.4|71.9|Moonrage-Rüstungsschmied
3530|A|1421|46.5|72.4|Moonrage-Schneider
3532|A|1421|44|74.1|Moonrage-Lederer
3534|N|1421|43.9|84.6|Wallace der Blinde
3536|N|1424|80.1|38.9|Kris Legace
3537|N|1424|55.4|34.7|Zixil
3539|H|1424|60.4|26.2|Ott
3540|A|1424|49.9|62.4|Hal McAllister
3541|A|1424|49.1|55.1|Sarah Raycroft
3542|A|1424|50.8|59|Jaysin Lanyda
3543|A|1424|51.2|57|Robert Aebischer
3544|H|1424|60.5|19.5|Jason Lemieux
3546|A|1419|63.5|17|Bernie Heisten
3547|H|1420|58.3|50.7|Hamlin Atkins
3548|H|1420|61.8|50|Selina Weston
3550|H|1420|65.9|59.6|Martine Tramblay
3551|H|1421|42.9|41.8|Patrice Dwyer
3552|H|1421|44.6|39.1|Alexandre Lefevre
3553|H|1421|43.3|41.4|Sebastian Meloche
3554|H|1421|44.8|39.2|Andrea Boynton
3556|H|1421|43.2|40.7|Andrew Hilbert
3561|A|1457|32.5|19.7|Kyrai
3562|A|1457|39|74.2|Alaindia
3572|N|1413|62|39.1|Zizzek
3577|N|1421|62.6|65|Braumeister von Dalaran
3578|N|1421|62.5|62.6|Minenarbeiter von Dalaran
3587|A|1438|59.5|40.9|Lyrai
3588|A|1438|58.7|39.7|Khardan Proudblade
3589|A|1438|59.3|41.1|Keina
3590|A|1438|59.5|41|Janna Brightmoon
3591|A|1438|59|39.6|Freja Nightwing
3592|A|1438|58.7|39.8|Andiss
3605|A|1438|41.9|49.4|Nadyia Maneweaver
3608|A|1438|55.5|57.1|Aldia
3609|A|1438|56.3|59.5|Shalomon
3610|A|1438|55.9|59.2|Jeena Featherbow
3611|A|1438|56.1|60.2|Brannol Eaglemoon
3612|A|1438|56.3|59.6|Sinda
3613|A|1438|56.3|59.4|Meri Ironweave
3614|A|1438|55.3|57.1|Narret Shadowgrove
3621|H|1447|21.8|52.1|Kurll
3658|N|1413|61.8|38.3|Lizzarik
3682|H|1413|43.8|12.2|Vrang Wildgore
3683|N|1413|41.8|38.7|Kiknikle
3684|N|1413|41.8|38.6|Pizznukle
3685|H|1412|46.6|62.1|Harb Clawhoof
3689|H|1441|21.1|31.9|Laer Stepperunner
3700|A|1444|30.9|42.1|Jadenvis Seawatcher
3705|H|1413|44.7|59.4|Gahroot
3708|H|1428|65.7|23.9|Gruna
3779|A|1452|51.6|29.8|Syurana
3881|H|1411|51.1|42.6|Grimtak
3882|H|1411|42.6|67.2|Zlagk
3883|H|1412|44.3|78.2|Moodan Sungrain
3884|H|1412|46.8|64.5|Jhawna Oatwind
3933|H|1411|55.6|73.6|Hai'zan
3934|H|1413|52|29.9|Gastwirt Boorand Plainswind
3935|A|1429|44.2|66|Toddrick
3937|A|1429|42.5|66|Kira Songshine
3948|A|1432|35.3|49.7|Honni Goldenoat
3951|A|1440|50.3|67.3|Bhaldaran Ravenshade
3952|A|1440|34.5|49.5|Aeolynn
3953|A|1440|34.5|49.9|Tandaan Lightmane
3954|A|1440|35.1|52.1|Dalria
3955|A|1440|49.5|67.1|Shandrina
3956|A|1440|50.8|67|Harklan Moongrove
3958|A|1440|34.8|49.8|Lardan
3959|A|1440|37.1|49.9|Nantar
3960|A|1440|50|66.6|Ulthaan
3961|A|1440|36.6|50|Maliynn
3962|A|1440|34.9|50.9|Haljan Oakheart
3969|A|1440|36.5|49.5|Fahran Silentblade
3970|A|1440|35|48.5|Llana
4043|H|1454|82.3|18.9|Galthuk
4082|H|1442|45.9|58.7|Grawnal
4083|H|1442|47.6|61.6|Jeeda
4084|A|1442|35.5|6.2|Chylina
4085|N|1442|62.7|40.2|Nizzik
4086|N|1442|58.2|51.7|Veenix
4164|A|1457|59.2|46.4|Cylania
4167|A|1457|33.6|15.9|Dendrythis
4168|A|1457|64.6|21.6|Elynna
4169|A|1457|64.5|71.7|Jaeana
4170|A|1457|64.7|53|Ellandrieth
4171|A|1457|65.4|59.7|Merelyssa
4172|A|1457|55.7|90|Anadyia
4173|A|1457|63.3|66.3|Landria
4175|A|1457|60.7|72.5|Vinasia
4177|A|1457|57.1|77|Melea
4180|A|1457|60.6|72.1|Ealyshia Dewwhisper
4181|A|1457|69.3|45|Fyrenna
4182|A|1439|37.5|40.5|Dalmond
4183|A|1439|37.6|40.4|Naram Longclaw
4184|N|1450|52|32.9|Geenia Sunshadow
4185|A|1439|38.2|40.4|Shaldyn
4186|A|1439|37|41.2|Mavralyn
4187|A|1439|37|41.3|Harlon Thornguard
4188|A|1442|35.6|7.3|Illyanie
4189|A|1439|38.1|40.6|Valdaron
4190|A|1439|36.9|44.6|Kyndri
4191|A|1439|37.1|43.6|Allyndia
4192|A|1439|36.8|43.9|Taldan
4194|A|1439|43.8|76.4|Ullanna
4195|A|1439|43.7|76.6|Tiyani
4200|A|1439|36.8|44.3|Laird
4203|A|1457|58.8|44.5|Ariyell Skyshadow
4216|A|1457|48.5|69|Chardryn
4217|A|1457|35.4|8.4|Mathrengyl Bearwalker
4220|A|1457|33.9|9.5|Cyroen
4221|A|1457|47.5|57.5|Talaelar
4222|A|1457|46.9|57|Voloren
4223|A|1457|48.5|21.6|Fyldan
4225|A|1457|63.7|22.3|Saenorion
4226|A|1457|55.8|24.5|Ulthir
4228|A|1457|58.6|14.7|Vaean
4229|A|1457|61|17.7|Mythrin'dir
4230|A|1457|65.3|53|Yldan
4231|A|1457|65|60.2|Kieran
4232|A|1457|64.2|59.1|Glorandiir
4233|A|1457|65.2|60.7|Mythidan
4234|A|1457|56.1|88.9|Andrus
4235|A|1457|62.7|65.6|Turian
4236|A|1457|52.9|80.5|Cyridan
4240|A|1457|56.9|76.3|Caynrus
4241|A|1457|70.7|45.4|Mydrannul
4256|A|1455|51.5|26.3|Golnir Bouldertoe
4259|A|1455|51.7|42.8|Thurgrum Deepforge
4265|A|1438|57.2|61.3|Nyoma
4266|A|1438|55.4|57.2|Danlyia
4305|A|1436|36.2|90.2|Kriggon Talsone
4307|A|1439|37|56.4|Heldan Galesong
4453|N|1441|78.1|77.1|Wizzle Brassbolts
4553|H|1458|62.3|43.1|Ronald Burch
4554|H|1458|65.2|49.8|Tawny Grisette
4555|H|1458|69.2|48.9|Eleanor Rusk
4556|H|1458|61.5|41.8|Gordon Wendham
4557|H|1458|61.1|40.9|Louis Warren
4558|H|1458|63.8|38|Lauren Newcomb
4559|H|1458|62.6|39.7|Timothy Weldon
4560|H|1458|62.3|38.7|Walter Ellingson
4561|H|1458|64|37.4|Daniel Bartlett
4562|H|1458|69.7|39|Thomas Mordan
4569|H|1458|77.1|49.4|Charles Seaton
4570|H|1458|69.5|27.4|Sydney Upton
4571|H|1458|72.9|26.7|Morley Bates
4574|H|1458|81|30.8|Lizbeth Cromwell
4575|H|1458|82.8|15.8|Hannah Akeley
4577|H|1458|70.6|30.1|Millie Gregorian
4580|H|1458|71.2|29.6|Lucille Castleton
4581|H|1458|77.4|39.3|Salazar Bloch
4585|H|1458|75.2|51.2|Ezekiel Graves
4587|H|1458|75.5|74.3|Elizabeth Van Talen
4589|H|1458|70.1|58.4|Joseph Moore
4590|H|1458|69.2|61.2|Jonathan Chambers
4592|H|1458|77.5|49.6|Nathaniel Steenwick
4597|H|1458|61.4|30.1|Samuel Van Brunt
4599|H|1458|56.7|36.9|Sarah Killian
4600|H|1458|58.7|33.1|Geoffrey Hartwell
4601|H|1458|59|32.6|Francis Eliot
4602|H|1458|58.8|32.8|Benijah Fenner
4603|H|1458|62.7|26.8|Nicholas Atwood
4604|H|1458|54.7|38.8|Abigail Sawyer
4610|H|1458|51.7|74.7|Algernon
4612|H|1458|55.5|64.1|Boyle
4615|H|1458|54.7|48.9|Katrina Alliestar
4617|H|1458|62.4|61|Thaddeus Webb
4730|A|1457|38.3|15.4|Lelanai
4731|H|1420|59.9|52.7|Zachariah Post
4775|H|1458|64.1|50.6|Felicia Doan
4782|A|1425|14.4|42.3|Truk Wildbeard
4875|H|1441|45.4|51.2|Turhaw
4876|H|1441|45.9|51.5|Jawn Highmesa
4877|H|1441|46.2|51.5|Jandia
4878|H|1441|45.1|50.8|Montarr
4879|H|1445|36.7|31|Ogg'marr
4883|H|1445|36.4|30.9|Krak
4884|H|1445|36.2|31.8|Zulrg
4885|A|1445|65.2|51.5|Gregor MacVince
4886|A|1445|64.6|50.4|Hans Weston
4888|A|1445|64.6|50.1|Marie Holdston
4889|A|1445|67.5|48|Torq Ironblast
4890|A|1445|67.4|47.9|Piter Verance
4891|A|1445|68.2|47.4|Dwane Wertle
4892|A|1445|68|49.9|Jensen Farran
4893|A|1445|66.7|45.2|Schankkellnerin Lillian
4894|A|1445|66.9|45.2|Craig Nollward
4896|A|1445|67.5|51.7|Charity Mipsy
4897|A|1445|66.4|51.5|Helenia Olden
4899|A|1445|64.1|47.7|Uma Bartulm
4954|H|1417|74.2|34|Uttnar
4963|A|1437|10.6|60.8|Mikhail
4981|A|1453|66.4|73.5|Ben Trias
5049|A|1455|36.3|85.5|Lyesa Steelbrow
5052|H|1458|69.8|44.3|Edward Remington
5100|A|1455|38.1|73.7|Fillius Fizzlespinner
5101|A|1455|39.2|74.5|Bryllia Ironbrand
5102|A|1455|35.8|65.7|Dolman Steelfury
5103|A|1455|36|65.4|Grenil Steelfury
5106|A|1455|31.7|58.3|Bromiir Ormsen
5107|A|1455|31.9|57.9|Mangorn Flinthammer
5108|A|1455|32.6|57.4|Raena Flinthammer
5109|A|1455|29.6|67.5|Myra Tyrngaarde
5110|A|1455|19.2|56.1|Barim Jurgenstaad
5111|A|1455|18.1|51.5|Gastwirt Firebrew
5112|A|1455|18.6|51.8|Gwenna Firebrew
5119|A|1455|62.2|88.2|Hegnar Swiftaxe
5120|A|1455|62.4|88.7|Brenwyn Wintersteel
5121|A|1455|62.5|88.7|Kelomir Ironhand
5122|A|1455|71.8|66.7|Skolmin Goldfury
5123|A|1455|72.2|65.2|Bretta Goldfury
5124|A|1455|56.6|82.2|Sognar Cliffbeard
5125|A|1455|53.9|87.9|Dolkin Craghelm
5126|A|1455|54.9|87.4|Olthran Craghelm
5128|A|1455|39.6|34.5|Bombus Finespindle
5129|A|1455|54.7|88|Lissyphus Finespindle
5132|A|1455|38|74.7|Pithwick
5133|A|1455|23.1|15.9|Harick Boulderdrum
5138|A|1455|55.1|59.5|Gwina Stonebranch
5140|A|1455|72.2|75.8|Edris Barleybeard
5151|A|1455|31.3|27.8|Ginny Longberry
5152|A|1455|22.8|15.9|Bingus
5154|A|1455|42.9|28.3|Poranna Snowbraid
5155|A|1455|38.2|5.2|Ingrys Stonebrow
5156|A|1455|38.7|6|Maeva Snowbraid
5158|A|1455|61|44|Tilli Thistlefuzz
5160|A|1455|59.9|37.4|Emrul Riknussun
5162|A|1455|48.2|6.5|Tansy Puddlefizz
5163|A|1455|46.4|26.9|Burbik Gearspanner
5169|A|1455|53|13.7|Tynnus Venomsprout
5170|A|1455|45|6.8|Hjoldir Stoneblade
5175|A|1455|67.8|42.5|Gearcutter Cogspinner
5178|A|1455|66.2|54.5|Soolie Berryfizz
5188|H|1454|43.8|74.2|Garyl
5189|H|1456|37.7|63.3|Thrumn
5190|H|1458|69.3|44.8|Merill Pleasance
5191|A|1457|70.4|23.4|Shalumon
5193|A|1453|64|77.5|Rebecca Laughlin
5398|N|1443|75|68.2|Warug
5411|N|1446|51.5|28.8|Krinkle Goodsteel
5483|A|1453|78.5|52.9|Erika Tate
5494|A|1453|55.1|69.8|Catherine Leland
5503|A|1453|55.8|85.3|Eldraeith
5508|A|1419|66.1|17.2|Strumner Flintheel
5509|A|1453|59.3|33.8|Kathrum Axehand
5510|A|1453|62|36.6|Thulman Flintcrag
5512|A|1453|63.3|37.7|Kaita Deepforge
5514|A|1453|59.1|37.5|Brooke Stonebraid
5519|A|1453|62.4|29.9|Billibub Cogspinner
5520|A|1453|39.5|84.5|Spackle Thornberry
5565|A|1453|71.6|62.8|Jillian Tanner
5569|A|1455|73.6|53.4|Fizzlebang Booms
5570|A|1455|72.5|77|Bruuk Barleybeard
5594|N|1446|50.9|27|Alchimist Pestlezugg
5611|H|1454|54.6|67.7|Barkeeper Morag
5620|A|1433|21.6|43.9|Schankkellner Wental
5688|H|1420|61.7|52|Gastwirtin Renee
5695|H|1420|61.8|51.6|Vance Undergloom
5748|H|1421|33|17.9|Killian Sanatha
5749|H|1420|30.8|66.4|Kayla Smithe
5750|H|1420|61.5|52.6|Gina Lang
5753|H|1458|85.7|16.1|Martha Strain
5754|H|1458|69.6|26.9|Zane Bradford
5757|H|1421|43|50.8|Lilly
5758|H|1421|53.9|82.2|Leo Sarn
5783|N|1413|45.9|35.7|Kalldan Felmoon
5812|H|1454|82.6|23.6|Tumi
5814|H|1434|31.5|29.8|Gastwirt Thulbek
5815|H|1454|47.5|46.7|Kurgul
5816|H|1454|44.2|48.4|Katis
5817|H|1454|47.9|80.3|Shimra
5819|H|1458|61.6|28.9|Mirelle Tremayne
5820|H|1458|70.3|58.2|Gillian Moore
5821|H|1458|70.4|28.9|Sheldon Von Croy
5848|A|1413|49.6|84.3|Malgin Gerstenbräu
5870|H|1442|46.2|58.4|Krond
5871|H|1413|52|29.7|Larhka
5886|H|1421|44|39.8|Gwyn Farrow
5887|H|1411|42.4|69.2|Canaga Earthcaller
5888|H|1412|44.4|76.8|Seherin Ravenfeather
5900|H|1411|38.5|59|Telf Joolam
5901|N|1413|65.8|43.8|Islen Waterseer
5940|H|1412|46.7|59.1|Harn Longcast
5942|H|1411|56.1|73.4|Zansoa
5944|H|1413|45|59.3|Yonada
6027|H|1411|54.7|41.5|Kitha
6028|H|1440|73.5|60.3|Burkrum
6091|A|1438|59.6|40.7|Dellylah
6272|A|1445|66.6|45.2|Gastwirtin Janene
6298|A|1439|38.2|41.2|Thelgrum Stonehammer
6300|A|1439|38.1|41.1|Elisa Steelhand
6301|A|1439|38.1|41.2|Gorbold Steelhand
6328|A|1426|47.3|53.7|Dannie Fizzwizzle
6367|A|1429|44.2|53.4|Donni Anthania
6373|A|1429|50|42.7|Dane Winslow
6374|A|1429|44.4|66|Cylina Darkheart
6376|A|1426|28.8|66.2|Wren Darkspring
6382|A|1455|52.7|6.1|Jubaal Corpseseeker
6495|N|1441|80.5|76.5|Riznek
6496|N|1441|77.3|77|Brivelthwerp
6548|N|1441|78.3|75.7|Magus Tirth
6567|H|1445|35.1|30.8|Ghok'kah
6568|N|1446|51|27.4|Vizzklick
6574|H|1417|72.7|36.5|Jun'ha
6576|A|1444|89|46|Brienna Starglow
6727|A|1433|21.9|44.8|Gastwirtin Brianna
6730|N|1441|77.7|77.9|Jinky Twizzlefixxit
6731|A|1440|18.2|60|Harlown Darkweave
6734|A|1432|35.5|48.4|Gastwirt Hearthstove
6735|A|1457|67.4|15.7|Gastwirtin Saelienne
6736|A|1438|55.6|59.8|Gastwirt Keldamyr
6737|A|1439|37|44.1|Gastwirtin Shaussiy
6738|A|1440|37|49.2|Gastwirtin Kimlya
6739|H|1421|43.2|41.3|Gastwirt Bates
6740|A|1453|60.4|75.3|Gastwirtin Allison
6741|H|1458|67.7|37.9|Gastwirt Norman
6746|H|1456|45.8|64.7|Gastwirtin Pala
6747|H|1412|45.9|64.2|Gastwirt Kauth
6777|N|1416|86|80|Zan Shivsproket
6779|N|1416|86.1|79.6|Smudge Thunderwood
6790|A|1431|73.9|44.4|Gastwirtin Trelayne
6791|N|1413|62|39.4|Gastwirt Wiley
6807|N|1434|27|77.3|Gastwirt Skindle
6928|H|1411|51.5|41.6|Gastwirt Grosk
6929|H|1454|54.1|68.4|Gastwirtin Gryshka
6930|H|1435|45.2|56.7|Gastwirt Karakul
7166|N|1413|63.1|36.3|Wrenix' Elektrodingsda-Apparat
7231|H|1454|82|18|Kelgruk Bloodaxe
7485|H|1434|32.2|29.3|Nargatt
7564|N|1446|51.8|28.7|Marin Noggenfogger
7683|H|1458|58.6|54.7|Alessandro Luca
7714|H|1413|45.6|59|Gastwirt Byula
7731|H|1442|47.5|62.1|Gastwirt Jayka
7733|N|1446|52.5|27.9|Gastwirt Fizzgrimble
7736|A|1444|31|43.5|Gastwirtin Shyria
7737|H|1444|74.8|45.2|Gastwirtin Greul
7744|A|1425|14.2|41.6|Gastwirt Thulfram
7772|N|1444|49.5|19.8|Kalin Windflight
7775|N|1444|45.1|25.6|Gregan Brewspewer
7852|A|1444|30.6|42.7|Pratt McGrubben
7854|H|1444|74.4|42.9|Jangdor Swiftstrider
7879|A|1444|32.5|43.8|Quintis Jonespyre
7940|N|1450|51.5|33.2|Darnall
7941|A|1444|31|43.1|Mardrack Greenwell
7942|A|1444|30.6|43.4|Faralorn
7943|A|1444|31|46.2|Harklane
7945|A|1444|31.1|46.1|Savanne
7947|A|1444|31.3|43.5|Vivianna
7952|H|1411|55.2|75.7|Zjolnir
7955|A|1426|49.1|48|Milli Featherwhistle
7976|A|1455|61.5|89.4|Thalgus Thunderfist
7978|A|1455|26.8|27.7|Bimble Longberry
8125|N|1446|52.6|28.1|Dirge Quikcleave
8129|N|1446|50.8|27.7|Wrinkle Goodsteel
8131|N|1446|50.7|27.5|Blizrik Buckshot
8137|N|1446|66.6|22.1|Gikkix
8139|N|1446|67|22|Jabbey
8143|H|1444|75.5|43.9|Loorana
8145|H|1444|74.5|42.7|Sheendra Tallgrass
8150|A|1443|66.2|6.6|Janet Hommers
8152|H|1443|51.2|53.3|Harnor
8157|A|1444|32.7|44|Logannas
8158|H|1444|76.1|43.3|Bronk
8159|H|1444|74.7|42.6|Worb Strongstitch
8160|A|1425|13.3|43.4|Nioma
8161|A|1425|13.4|44.1|Harggan
8176|H|1435|45.5|51.4|Gharash
8177|H|1435|45.4|56.9|Rartar
8178|A|1419|66.9|18.2|Nina Lightbrew
8305|N|1437|50.2|37.7|Kixxle
8307|H|1413|55.2|32.1|Tarban Hearthgrain
8358|H|1456|45.6|56.6|Hewa
8359|H|1456|45.8|55.8|Ahanu
8360|H|1456|45|56.6|Elki
8361|H|1456|36.4|54.9|Chepi
8362|H|1456|38.9|64.7|Kuruk
8363|H|1456|40.6|64|Shadi Mistrunner
8364|H|1456|39.3|64.3|Pakwa
8398|H|1456|52.9|57.5|Ohanko
8401|H|1456|62|58.4|Halpa
8403|H|1458|67.6|44.2|Jeremiah Payson
8404|H|1454|33.8|79.8|Xan'tish
8508|A|1426|31.5|44.6|Gretta Ganter
8665|A|1457|69.6|45.9|Shylenai
8666|A|1453|46.6|55.7|Lil Timmy
8678|N|1447|45.3|91|Jubie Gadgetspring
8679|N|1434|51|35.2|Knaz Blunderflame
8681|A|1455|43.4|29.3|Ausstatter Eric
8878|H|1443|55.6|56.5|Muuran
8931|A|1436|52.9|53.7|Gastwirtin Heather
8934|A|1436|52.2|52.8|Christopher Hewen
9087|H|1456|71.1|34.2|Bashana Runetotem
9099|A|1455|55.8|35.6|Sraaz
9179|N|1418|42.5|52.5|Jazzrik
9356|H|1418|2.8|45.9|Gastwirt Shul'kar
9501|H|1417|73.8|32.5|Gastwirt Adegwa
9544|N|1428|66.1|21.9|Yuka Screwspigot
9548|H|1444|74.9|45.7|Cawind Trueaim
9549|H|1442|45.4|59.1|Borand
9551|H|1441|44.9|50.7|Starn
9552|H|1445|35.5|30.1|Zanara
9553|H|1421|45|39.3|Nadia Vernon
9555|H|1417|72.5|33.4|Mu'uta
9636|H|1443|51|53.5|Kireena
10118|A|1438|56.3|92.4|Nessa Shadowsong
10216|A|1439|36.1|44.9|Gubber Blump
10293|A|1444|30.8|43.1|Dulciea Frostmoon
10361|H|1447|22.2|51.1|Gruul Darkblade
10369|H|1411|56.5|73.1|Trayexir
10379|H|1448|34.8|53.2|Altsoba Ragetotem
10380|H|1413|45.1|59|Sanuye Runetotem
10618|A|1452|49.9|9.8|Rivern Frostwind
10667|N|1422|39.5|66.8|Chromie
10856|N|1420|83.3|68.1|Argentumrüstmeister Hasana
10857|N|1422|42.8|83.7|Argentumrüstmeister Lightspark
11038|N|1423|69.9|53.7|Verwalter Alen
11056|A|1422|42.7|83.8|Alchimist Arbington
11057|H|1420|83.3|69.2|Apotheker Dithers
11103|A|1443|66.3|6.5|Gastwirtin Lyshaerya
11106|H|1443|24.1|68.2|Gastwirtin Sikewa
11116|H|1441|46.1|51.5|Gastwirt Abeqwa
11118|N|1452|61.4|38.8|Gastwirt Vizzie
11137|A|1440|35.8|52|Xai'ander
11182|N|1452|61.6|37.9|Nixxrak
11183|N|1452|61.7|37.8|Blixxrak
11184|N|1452|61.7|38|Wixxrak
11185|N|1452|60.8|38.6|Xizzer Fizzbolt
11186|N|1452|61.8|38.6|Lunnix Sprocketslip
11187|N|1452|61.3|39.2|Himmik
11188|N|1452|60.8|37.8|Evie Whirlbrew
11189|N|1452|61.2|37.2|Qia
11278|N|1422|68.1|77.6|Magnus Frostwake
11287|N|1422|69.5|79.7|Bäcker Masterson
11536|N|1423|71.8|50.2|Rüstmeisterin Miranda Breechlock
11703|A|1427|41.5|75|Graw Cornerstone
11874|N|1435|26.5|31.5|Masat T'andr
12019|N|1450|48.9|39.2|Dargon
12021|N|1450|45.2|34.7|Daeolyn Summerleaf
12022|N|1450|48.2|40.1|Lorelae Wintersong
12023|N|1450|56.6|29.9|Kharedon
12024|N|1450|51.2|42.3|Meliri
12026|N|1450|44.5|33.9|My'lanna
12027|H|1443|24.9|71.8|Tukk
12028|H|1443|23.1|71.6|Lah'Mawhani
12029|N|1450|53.3|42.7|Narianna
12031|H|1443|22.6|72|Mail'Lahii
12033|H|1443|26.2|69.7|Wulan
12043|H|1442|45.4|59.3|Kulwia
12045|H|1443|25.8|71|Hae'Wilani
12196|H|1440|74|60.6|Gastwirtin Kaylisk
12245|N|1443|60.3|38.1|Kaufotron 1000
12246|N|1443|40.5|79.3|Superverkaufomat 680
12384|N|1423|11.4|26.4|Augustus der Meschuggene
12776|H|1411|40.6|68.4|Hraug
12799|H|1454|41.5|68.6|Sergeant Ba'sha
12805|A|1453|76.8|66|Offizier Areyn
12807|H|1435|48.6|55.3|Greshka
12862|H|1440|71|68.4|Warsongspäher
12863|H|1440|12.2|34.2|Warsongläufer
12864|H|1440|81.8|53.5|Warsongvorhut
12919|N|1445|58.6|60.1|Nat Pagle
12941|N|1423|70.9|48.1|Jase Farlane
12942|A|1422|43.1|84.3|Leonard Porter
12943|H|1420|83.3|69.7|Werg Thickblade
12956|N|1451|82|17.7|Zannok Hidepiercer
12957|N|1447|45.2|90.8|Blimo Gadgetspring
12958|N|1425|34.5|38.6|Gigget Zipcoil
12959|N|1449|43.3|7.7|Nergal
12960|A|1443|66.6|7|Christi Galvanis
12962|H|1440|11.7|34.1|Wik'Tar
13217|A|1416|39.5|81.7|Thanthaldis Snowgleam
13219|H|1416|62.8|59.3|Jekyll Flandring
13418|N|1454|53.3|66.5|Kaymard Copperpinch
13420|N|1454|53.2|65.9|Penney Copperpinch
13429|N|1458|68.2|38.9|Nardstrum Copperpinch
13430|N|1458|68.2|38.6|Jaycrue Copperpinch
13431|H|1456|42.5|55.3|Whulwert Copperpinch
13432|N|1456|39|61.1|Seersa Copperpinch
13433|N|1455|33.7|67.2|Wulmort Jinglepocket
13434|N|1455|33.6|67.7|Macey Jinglepocket
13435|N|1453|62.2|70.3|Khole Jinglepocket
13436|N|1453|62.6|70|Guchie Jinglepocket
13476|H|1445|36.5|30.4|Balai Lok'Wein
14301|A|1447|12|78.4|Brinna Valanaar
14437|N|1428|12.4|31.6|Gorzeeki Wildeyes
14450|A|1453|56.3|54|Waisenmatrone Nightingale
14480|H|1454|52.2|69.1|Alowicious Czervik
14481|A|1453|61.3|75|Emmithue Smails
14624|N|1427|38.8|28.5|Meisterschmied Burninate
14637|N|1444|44.8|43.4|Zorbin Fandazzle
14731|H|1425|78.1|81.4|Lard
14737|H|1425|77.2|80.1|Schmied Slagtree
14738|H|1425|79.4|79.1|Otho Moji'ko
14739|H|1425|78.8|78.2|Mystikerin Yayo'jin
14740|H|1425|80.3|81.5|Katoom der Angler
14753|A|1440|61.5|83.9|Illiyana Moonblaze
14754|H|1413|46.6|8.4|Kelm Hargunth
14844|N|1429|42.2|70.1|Sylannia
14845|N|1429|42.2|70.2|Stamp Thunderhorn
14846|N|1429|41.2|69.9|Lhara
14847|N|1429|41.2|70|Professor Thaddeus Paleo
14860|N|1429|41.8|68.1|Flik
14921|N|1434|15.1|16|Rin'wosho der Händler
14961|N|1416|40|80.2|Mirvyna Jinglepocket
14962|N|1416|62|58.6|Dillord Copperpinch
14963|N|1440|62.1|82.8|Gapp Jinglepocket
14964|N|1413|46.7|8.3|Hecht Copperpinch
15011|A|1426|52.6|36|Wagner Hammerstrike
15012|H|1411|46.1|13.8|Javnir Nashak
15078|N|1434|26.7|76.3|Jang
15124|N|1417|46.5|45.3|Targot Jinglepocket
15125|N|1417|74.2|29.3|Kosco Copperpinch
15126|H|1417|73.4|29.7|Rutherford Twing
15127|A|1417|46|45.2|Samuel Hawke
15165|N|1446|66.6|22.3|Eingebildete Modeschöpferin
15174|N|1451|51.9|39.2|Calandrath
15175|N|1451|48.7|37|Khur Hornstriker
15176|N|1451|51.2|38.9|Vargus
15179|N|1451|49.9|36.3|Mishta
15197|H|1420|55.6|69.9|Ruferin der Dunkelheit Yanka
15315|A|1448|62.4|25.8|Mylini Frostmoon
15353|A|1455|34.1|66.2|Katrina Shimmerstar
15354|H|1454|53.6|65.8|Rachelle Gothena
15419|N|1451|52|39.7|Kania
15898|N|1455|29.9|14.2|Verkäufer des Mondfests
16015|N|1452|58.9|78.4|Vi'el
16256|N|1423|71.8|48.5|Jessica Chambers
16376|N|1423|71.2|49.9|Handwerker Wilhelm
16458|A|1442|35.8|5.7|Gastwirtin Faralia
16543|N|1451|52.5|38.6|Garon Hutchins
17598|H|1425|76.8|81.4|Renn'az
28776|A|1416|15.8|69|Elizabeth Ross
28989|A|1416|17.2|71.5|Aemara
28990|A|1416|20.1|63.7|Anthony Durain
29049|A|1416|18.5|65.7|Arille Azurblick
29491|A|1416|16|65.5|Karandonna
29537|A|1416|21.7|69|Darahir
29547|A|1416|14.3|66|Apfelzweig
32287|A|1416|14|63.3|Erzmagier Alvareaux
32403|A|1416|18.1|66|Sandra Bartan
32413|A|1416|12.1|66.4|Isimari Sanftwind
32424|A|1416|10.2|66|Laire Braugold
32631|A|1416|15.3|56.5|Alfred Copperworth
43411|N|2482|70.9|50.8|Lenedil Mondschwinge
247226|A|1429|47.2|32.2|Kelsey Fargo
247227|A|1429|47|39.9|Riley Peltskinner
248196|H|1413|49.9|29.5|Apothekerin Durelle
248197|H|1413|49.8|29.7|Gor'mak
248198|H|1413|49.7|29.4|Aza'bek
248199|H|1413|49.7|29.8|Beneris
248200|H|1413|49.8|29.7|Fizzlefuse
248201|H|1413|49.6|29.7|Pawani
248202|H|1413|49.6|29.5|Jum'bek
248809|N|1434|27.8|77.2|Jenna
251364|N|2521|43.4|23.5|Destin Thriceforged
251365|N|2521|43.5|23.6|Jolee Brightmeadows
251537|N|2521|42.8|24.5|Uualia Suncrest
251905|N|2521|43.9|43.8|Zerril Softbreeze
251913|N|2521|44.9|44.4|Aedi Thriceforged
251955|A|1416|20.4|67.6|Lucian Trias
251965|N|2521|43.4|23.4|Fevrath Skyhammer
251973|A|1416|17.6|60.2|Dominique Stefano
251975|A|1416|18.1|62|Harold Winston
251976|A|1416|18.1|62.1|Tiffany Cartier
251980|A|1416|15.9|65.2|Rueben Lauren
251981|A|1416|16.5|65.5|Sheddle Glossgleam
251991|N|2521|44.9|44.2|Taleen Shimmerthread
251992|N|2521|45|48.4|Fenn Fairweather
251993|N|2521|44.7|44.5|Indari Sunseam
251999|A|1416|15.4|68.3|Debbi Moore
252019|A|1416|12|70.5|Abra Kadabra
252020|A|1416|13.2|71.6|Jack Findle
252040|A|1416|14|63.5|Hagatha Moorehead
252080|A|1416|12.9|66.7|Stefan Cotter
252083|A|1416|12.5|66|Derek Odds
252376|N|2521|63.7|80.7|Emerii Tallgust
252380|N|2521|64.4|81.2|Othesia Evengale
252388|N|2521|65.4|80.5|Halavuul Cragwind
252390|N|2521|63|77.8|Antelariaa Cloudgaze
252449|N|2521|59|75.5|Iallion Featherfall
252479|N|2521|65.5|80.3|Daeann Steelwind
253004|A|2521|66.3|79.5|Iaadaria Bitterwind
254089|N|2521|43|43.2|Coriella Calmbreeze
254151|N|2521|63.8|36|Vayn Moongaze
254358|N|2521|44.7|45.5|Veena Vericloud
254360|N|2521|44.8|45|Belandiel Farflight
255151|A|2482|70.7|51.2|Rhylin Stonethorn
255894|N|2548|78.8|54|Gastwirtin Zizplink
255895|N|2548|76.7|53.2|Grizzek
255897|N|2548|77.1|52.9|Friz Frazzlespark
255940|N|2521|62.2|72.6|Donaal Downbreeze
256384|H|1413|49.4|29.4|Gishah
256389|A|1433|10.7|71.3|Tamelyn Aldridge
256400|H|1413|49.7|28.8|Okamache
256507|N|2521|62.9|77.4|Belann Windwood
256657|H|2548|59.9|46|Kreza Darkthorn
256675|H|2548|58|45.1|Gastwirtin Toka
256729|A|1433|10.8|72.5|Nina Surefire
256730|A|1433|10.3|74.7|Stondry Darkhammer
256731|A|1433|10.8|72.7|Kalsey Sanden
256732|A|1433|11.2|71.5|Alynsia
256733|A|1433|10.4|74.3|Fritz Fizzle
256734|A|1433|10.1|72.7|Daniel Stitchsong
256735|A|1433|10.1|72.8|Mivin Shadowweave
256736|A|1433|8.5|72.1|Huey Sunnydale
257003|N|2521|59.6|76.1|Ishlee Breezewhisper
257004|N|2521|59.2|76.4|Eaysaa Brightgust
257005|N|2521|59.2|76.3|Valiena Swiftgale
257006|N|2521|60.6|72.7|Nyalah Brightfire
257008|N|2521|63.3|75.7|Baelann Swiftcurrent
257019|N|2521|43.7|43.4|Nyassa Swiftdraught
257020|N|2521|43.2|43.1|Nasalanna Windsinger
257022|N|2521|44.8|44.6|Messana Crestwind
257024|N|2521|43.3|43.4|Mendalass Tattermend
257057|H|2548|67.4|19.4|Glop
257421|N|2521|44.8|44.2|Tephri Thriceforged
257422|N|2521|59|75.5|Railee Thriceforged
258306|A|1455|39.2|33.6|Oma Finespindle
258380|A|2482|15.7|50.5|Caitir Flinthew
258415|H|1458|70.5|29.7|Angela Ward
258463|H|1454|63.5|50.5|Darah
258466|H|1456|44.1|44.9|Boramu
258548|A|1455|43.5|27.9|Ellie Stonebrow
258568|A|1453|53.5|81.9|Antonio Bolero
258572|A|1457|63.9|21.3|Dani'ill
259766|N|2548|77.8|52|Mika Darby
259860|A|2548|64.2|84.1|Martha Wellsworth
259861|A|2548|64.3|82|Paige Armstrong
259863|A|2548|64.6|82.9|Cassandra Wheeler
260343|H|2548|58.2|45.9|Maka
260487|N|2548|78.4|55|Gritta Chumwater
260559|A|2548|79.3|54.7|Gilliwigs
260560|N|2548|76.8|51.1|Krikshank
260565|A|2548|77.6|50.9|Kor'gar
260566|N|2548|78.6|53.6|Fizzix Boomshot
260570|N|2548|77.3|51.4|Stitch Pinwizzle
261313|H|2548|57.9|45.8|Naluk
262469|H|1442|71.5|99.8|Tuu'li
262471|N|1442|71.4|99.5|Xaphod Bizznox
263230|H|2548|63.8|17|Dorb
263384|N|2548|78.2|51.9|Mister Graphed
263570|H|1413|65|34.6|Creeg Bothunk
264078|H|1412|34.6|23|Sutara Plainstalker
264797|N|2482|71|51.2|Aisarra Nightmeadow
265346|N|1437|52.8|80.3|Aurian Highgrove
265347|N|1437|52.7|80.2|Bhalir Firebrew
265574|N|1413|62.6|37.6|Winklespark
265575|N|1434|28.3|74.8|Gezzy Gunkgear
265576|N|1446|51.7|28.7|Rettrick
265577|N|1452|61.4|38.6|Zippie Fizzbolt
265730|A|1416|14.4|64.7|Ajay Green
265756|N|2521|53.8|81.3|Genn Fairweather
266901|N|2482|48.2|33.7|Pexmit
267000|A|1416|20.8|74.7|Paige
267001|A|1416|21.7|74.3|Cody
267324|H|1420|32.6|65.8|Margaret Weaver
267325|H|1420|32.2|65.8|Walter Mason
267327|H|1411|40.8|67.9|Kagil
267328|H|1411|40.5|68.1|Norzsh
267330|H|1412|44.5|76.7|Nawka Wildsong
267331|H|1412|44.3|78.4|Vartha Rockmane
267333|A|1438|59.4|38.6|Terunne Bearshaper
267334|A|1438|58.2|41.4|Fanorran Stilloak
267336|A|1426|29.2|67.7|Brighid Stormflayer
267337|A|1426|28.9|67.7|Sally Swiftwrench
268238|A|1429|42|66.4|Nordun Steadysight
268663|A|2548|62|81.1|Penny Pinderton
268745|H|1454|65.5|39.6|Mayhoa Skyhoof
270545|A|2548|65.4|90|Kenneth 'Kirby' Millstead
270780|H|1425|78|77.8|Qujo
271005|A|2548|64.6|84.2|Burt Lazlo
271006|A|2548|64.7|84.3|Christina von Stavern
271465|N|2521|59.4|75.7|Falfaan Halfwind
271478|N|2521|59.5|76.1|Elaria Anvilwind
271480|N|2521|59.3|76.2|Taliaa Brightsky
271483|N|2521|59.7|76|Ergaan Eastwind
272437|A|2548|62.2|86|Marla Bell
272646|A|2548|63.5|82.5|Miranda Turner
275598|A|1416|12.6|71.2|Valerie Langrom
276067|H|1420|21.2|45.7|Angus Hammerhand]],
  -- Nummer|Sorte|Klassen|ab Stufe|Preis in Kupfer:Stueck|Ruf (Fraktion:Stufe, R = Rang)|Haendler (Zeile oben)|Name
  waren = [[85|r|1100|1|62:1||159,259,284,498|Schmutzige Lederweste
117|e|1503|1|25:5||47,131,176,181,216,253,270,300,331,337,349,401,409,412,413,416,418,429,437,443,530,531,535,543,546,550,551,564,571,614,615,635,683,684,685,688,692,693,694,703,712,754,781,788,809,827,848,875,942,947,950,974,988,996,1005,1031|Zähes Stockfleisch
159|e|1503|1|25:5||5,6,12,16,17,19,23,25,26,30,32,40,47,55,59,63,65,71,106,119,121,131,145,147,151,155,158,160,164,168,172,173,175,177,179,181,184,185,195,210,212,213,219,221,234,254,257,261,267,268,282,288,296,299,301,320,333,337,342,356,369,373,387,394,401,407,410,412,413,414,415,417,419,428,430,431,435,437,441,443,444,451,452,460,461,462,464,472,485,488,489,493,494,495,505,530,531,532,535,545,547,551,552,556,564,565,579,586,600,614,615,616,627,636,647,648,658,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,688,691,692,693,694,695,696,703,704,705,712,715,716,717,719,720,730,735,749,754,755,775,778,779,780,781,788,792,796,797,801,802,806,809,811,827,828,848,850,852,875,886,888|Erfrischendes Quellwasser
193|r|400|1|48:1||159,284,498|Zerlumpte Stoffweste
194|r|400|1|49:1||159,284,498|Zerlumpte Stoffhose
195|r|400|1|36:1||159,284,498|Zerlumpte Stoffstiefel
200|r|400|17|2270:1||75,233,273,305,352,422,448,458,583,633,731|Dicke Stoffweste
201|r|400|17|2278:1||75,233,273,305,352,422,448,458,583,633,731|Dicke Stoffhose
202|r|400|17|1714:1||75,233,273,305,352,422,448,458,583,633,731,925|Dicke Stoffschuhe
203|r|400|17|1147:1||75,233,273,305,352,422,448,458,583,633,731|Dicke Stoffhandschuhe
209|r|1100|1|60:1||159,259,284,498|Schmutzige Lederhose
210|r|1100|1|45:1||159,259,284,498|Schmutzige Lederstiefel
236|r|1100|17|2795:1||77,154,274,277,307,352,365,423,483,625,632,732,1038|Geschmeidige Lederrüstung
237|r|1100|17|2805:1||77,154,274,277,307,352,365,423,483,625,632,732,1038|Geschmeidige Lederhose
238|r|1100|17|2112:1||77,154,274,277,307,352,365,423,483,625,632,732,1038|Geschmeidige Lederstiefel
239|r|1100|17|1413:1||77,154,274,277,307,352,365,423,483,625,632,732,1038|Geschmeidige Lederhandschuhe
285|r|3|17|3555:1||41,76,109,306,353,371,403,449,572,626,631,733|Schuppenpanzerweste
286|r|3|17|3229:1||41,76,109,306,353,371,403,449,572,626,631,733|Schuppenpanzerhose
287|r|3|17|2441:1||41,76,109,306,353,371,403,449,572,626,631,733|Schuppenpanzerstiefel
414|e|1503|5|125:5||19,23,24,59,173,175,299,373,530,543,546,552,615,676,680,685,755,779,780,900,902,919,933,1010|Pikanter Dalarankäse
422|e|1503|15|500:5||19,23,24,59,173,175,299,373,437,530,543,546,552,615,676,680,685,755,779,780,900,902,919,933,1005,1010|Zwergenmild
711|r|400|1|25:1||159,284,498|Zerlumpte Stoffhandschuhe
714|r|1100|1|32:1||159,259,284,498|Schmutzige Lederhandschuhe
718|r|3|17|1614:1||41,76,109,306,353,371,403,449,572,626,631,733|Schuppenpanzerhandschuhe
728|z|1503|0|200:1||20|Rezept: Westfall-Eintopf
765|h|1503|0|40:1||93,350,375|Silberblatt
785|h|1503|0|80:1||35,93,350,375,534,729,859|Maguskönigskraut
787|s|1503|1|25:5||144,146,222,226,268,294,355,368,465,470,490,491,627,665,672,681,682,705,715,749,788,829,850|Glitschhautmakrele
792|r|400|5|207:1||3,43,60,75,169,273,362,397,422,440,448,633,925|Gestrickte Sandalen
793|r|400|5|139:1||3,43,60,75,169,273,362,397,422,440,448,633|Gestrickte Handschuhe
794|r|400|5|279:1||3,43,60,75,169,273,362,397,422,440,448,633|Gestrickte Hose
795|r|400|5|280:1||3,43,60,75,169,273,362,397,422,440,448,633|Gestrickte Tunika
796|r|1100|5|264:1||3,37,60,77,286,363,398,423,440,483,632|Raue Lederstiefel
797|r|1100|5|176:1||3,37,60,77,286,363,398,423,440,483,632|Raue Lederhandschuhe
798|r|1100|5|354:1||3,37,60,77,286,363,398,423,440,483,632|Raue Lederhose
799|r|1100|5|355:1||3,37,60,77,286,363,398,423,440,483,632|Raue Lederweste
837|r|400|12|1124:1||58,75,273,305,346,380,404,422,440,448,455,498,561,633,731|Schwere Stoffrüstung
838|r|400|12|1128:1||58,75,273,305,346,380,404,422,440,448,455,498,561,633,731|Schwere Stoffhose
839|r|400|12|566:1||58,75,273,305,346,380,404,422,440,448,455,498,561,633,731|Schwere Stoffhandschuhe
840|r|400|12|853:1||58,75,273,305,346,380,404,422,440,448,455,498,561,633,731,925|Schwere Stoffschuhe
843|r|1100|12|1077:1||37,39,77,139,274,307,344,378,405,423,440,456,483,498,561,632,732,770|Gegerbte Lederstiefel
844|r|1100|12|720:1||37,39,77,139,274,307,344,378,405,423,440,456,483,498,561,632,732,770|Gegerbte Lederhandschuhe
845|r|1100|12|1447:1||37,39,77,139,274,307,344,378,405,423,440,456,483,498,561,632,732,770|Gegerbte Lederhose
846|r|1100|12|1452:1||37,39,77,139,274,307,344,378,405,423,440,456,483,498,561,632,732,770|Gegerbtes Lederwams
847|r|3|12|1749:1||7,76,115,306,344,361,379,440,449,457,500,560,626,631,733,794|Kettenpanzerrüstung
848|r|3|12|1755:1||7,76,115,306,344,361,379,440,449,457,500,560,626,631,733,794|Kettenpanzerhose
849|r|3|12|1326:1||7,76,115,306,344,361,379,440,449,457,500,560,626,631,733,794|Kettenpanzerstiefel
850|r|3|12|883:1||7,76,115,306,344,361,379,440,449,457,500,560,626,631,733,794|Kettenpanzerhandschuhe
851|w|399|10|2023:1||73,74,235,250,302,312,326,340,364,402,445,453,466,478,497,503,558,567,687,1039|Entersäbel
852|w|1115|9|1739:1||9,73,74,111,225,235,249,302,325,340,364,402,453,466,478,480,497,520,558,568,1039|Streitkolben
853|w|79|11|2409:1||73,74,235,248,302,335,340,364,402,453,466,478,479,497,519,558,566,1039|Kriegsbeil
854|w|1493|11|3022:1||73,74,111,235,249,302,325,335,340,364,402,453,466,478,480,497,520,558,568,954,1039|Hirtenstab
858|t|1503|3|100:1||35,42,66,122,168,178,187,188,215,375,402,426,474,592,721,727,728,860|Geringer Heiltrank
922|w|7|21|12038:1||10,73,74,118,250,312,326,367,439,445,466,503,567,687,782|Dakische Sichel
923|w|399|21|8743:1||10,73,74,118,250,312,326,367,439,445,466,503,567,687,782|Langschwert
924|w|1091|21|10972:1||10,73,74,111,118,249,325,367,439,466,480,520,568,782|Schlägel
925|w|1115|20|7797:1||10,73,74,111,118,249,325,367,439,466,480,520,568,782|Dreschflegel
926|w|71|20|9784:1||10,73,74,118,248,335,367,439,466,479,519,566,782|Streitaxt
927|w|79|19|6953:1||10,73,74,118,248,335,367,439,466,479,519,566,782|Doppelaxt
928|w|1493|20|9860:1||10,73,74,111,118,249,325,335,367,439,466,480,520,568,782,954|Langstab
929|t|1503|12|300:1||87,122,125,188,211,279,364,426,436,534,729,842|Heiltrank
954|s|1503|10|200:1||42,96,211,510,860|Rolle der Stärke
955|s|1503|5|150:1||42,96,510,860|Rolle der Intelligenz
1132|p|1503|40|200000:1||327|Horn des Waldwolfs
1179|e|1503|5|125:5||12,16,17,19,23,25,26,30,40,47,59,63,71,106,119,121,131,145,147,155,168,172,173,175,177,181,185,210,212,221,268,299,301,337,342,356,369,373,385,401,407,410,412,413,414,415,417,419,428,430,431,435,437,441,443,451,452,460,461,462,464,489,494,495,505,530,531,532,535,545,551,552,564,565,579,614,615,616,627,636,647,648,658,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,688,691,692,693,694,695,696,703,704,705,712,715,716,717,719,720,735,749,754,755,775,778,779,780,781,788,792,796,797,801,802,809,827,828,848,850,875,886,888,894,900,902,903,933,938,942,944,947,948,950,956,986,988,996,1004,1010,1030|Eiskalte Milch
1180|s|1503|5|150:1||42,96,510,860|Rolle der Ausdauer
1181|s|1503|1|100:1||42,96,510,860|Rolle der Willenskraft
1194|w|7|1|104:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Bastardschwert
1196|w|71|9|2214:1||73,74,235,248,302,335,340,364,402,453,466,478,479,497,519,558,566,1039|Tabar
1197|w|1091|10|2666:1||9,73,74,111,225,235,249,302,325,340,364,402,453,466,478,480,497,520,558,568,1039|Riesiger Streitkolben
1198|w|7|10|2676:1||73,74,235,250,302,312,326,340,364,402,445,453,466,478,497,503,558,567,687,1039|Claymore
1200|r|67|1|82:1||161,260,285,499|Großer Holzschild
1201|r|67|5|473:1||64,157,399,484,559|Glanzloser Langschild
1202|r|67|12|1839:1||306,361,457,499,500,560,733|Wallschild
1205|e|1503|15|500:5||12,16,17,19,23,26,30,40,47,55,59,63,71,106,119,121,131,155,158,172,173,175,177,181,185,210,212,213,219,221,234,268,299,301,320,337,356,369,373,385,401,407,410,412,413,414,415,417,419,428,430,431,435,437,441,443,444,451,460,461,462,464,485,489,494,495,505,530,531,532,535,545,547,551,552,556,564,565,579,614,615,616,627,636,647,648,658,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,688,691,692,693,694,695,696,703,704,705,712,715,716,717,719,720,735,749,754,755,775,778,779,780,781,788,792,796,797,801,802,809,811,827,828,848,850,865,866,870,871,875,886,888,894,900,902,903,933,942,947,948,949,950,956,986,988,989,996,1004,1010,1030|Melonensaft
1262|e|1503|0|445:1||15|Fässchen Donnerbräu
1477|s|1503|25|350:1||811,860|Rolle der Beweglichkeit II
1478|s|1503|15|250:1||96,211,510|Rolle des Schutzes II
1645|e|1503|35|2000:5||16,17,19,23,26,40,47,55,59,63,71,106,131,155,158,172,173,175,177,181,185,210,212,213,219,221,234,268,299,301,320,337,369,373,385,401,407,410,412,413,414,415,417,419,428,430,441,443,444,451,460,461,462,464,485,489,494,495,505,530,531,535,545,547,551,552,556,564,565,579,614,615,616,627,636,647,648,658,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,688,691,692,693,694,695,696,703,704,705,712,715,716,717,719,720,735,749,754,755,775,778,779,780,781,788,792,796,797,801,802,809,811,827,828,848,850,865,866,870,871,875,886,888,894,902,903,933,942,947,948,949,950,956,986,988,989,1010,1030|Mondbeerensaft
1707|e|1503|25|1000:5||19,23,24,59,173,175,299,373,530,543,546,552,615,676,680,685,755,779,780,899,902,919,933,1010|Brie aus Stormwind
1708|e|1503|25|1000:5||16,17,19,23,26,40,47,55,59,63,71,106,131,155,158,172,173,175,177,181,185,210,212,213,219,221,234,268,299,301,320,337,369,373,385,401,407,410,412,413,414,415,417,419,428,430,441,443,444,451,460,461,462,464,485,489,494,495,505,530,531,535,545,547,551,552,556,564,565,579,614,615,616,627,636,647,648,658,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,688,691,692,693,694,695,696,703,704,705,712,715,716,717,719,720,735,749,754,755,775,778,779,780,781,788,792,796,797,801,802,809,811,827,828,848,850,865,866,870,871,875,886,888,894,902,903,933,942,947,948,949,950,956,986,988,989,1010,1030|Süßer Nektar
1710|t|1503|21|500:1||178,187,215,232,549,810|Großer Heiltrank
1711|s|1503|20|300:1||96,211,510,534,811,860|Rolle der Ausdauer II
1712|s|1503|15|250:1||96,211,510,534|Rolle der Willenskraft II
1835|r|1100|1|31:1||159,259,284,498|Schmutziger Ledergürtel
1836|r|1100|1|31:1||159,259,284,498|Schmutzige Lederarmschienen
1839|r|1100|5|184:1||3,37,60,77,286,363,398,423,440,483,632|Rauer Ledergürtel
1840|r|1100|5|185:1||3,37,60,77,286,363,398,423,440,483,632|Raue Lederarmschienen
1843|r|1100|12|725:1||37,39,77,139,274,307,344,378,405,423,440,456,483,498,561,632,732,770|Gegerbter Ledergürtel
1844|r|1100|12|728:1||37,39,77,139,274,307,344,378,405,423,440,456,483,498,561,632,732,770|Gegerbte Lederarmschienen
1845|r|3|12|877:1||7,76,115,306,344,361,379,440,449,457,500,560,626,631,733,794|Kettenpanzergürtel
1846|r|3|12|880:1||7,76,115,306,344,361,379,440,449,457,500,560,626,631,733,794|Kettenpanzerarmschienen
1849|r|1100|17|1388:1||77,154,274,277,307,352,365,423,483,625,632,732,1038|Geschmeidiger Ledergürtel
1850|r|1100|17|1393:1||77,154,274,277,307,352,365,423,483,625,632,732,1038|Geschmeidige Lederarmschienen
1852|r|3|17|1684:1||41,76,109,306,353,371,403,449,572,626,631,733|Schuppenpanzerarmschienen
1853|r|3|17|1690:1||41,76,109,306,353,371,403,449,572,626,631,733|Schuppenpanzergürtel
1939|s|1503|0|675:1||23|Schlauch mit süßem Rum
1941|s|1503|0|815:1||18|Fässlein mit Merlot
1942|s|1503|0|1265:1||17|Flasche mit Fusel
2024|w|7|16|6078:1||10,73,74,235,250,312,326,351,445,466,478,497,503,558,567,687|Espandon
2025|w|71|15|5304:1||10,73,74,235,248,335,351,466,478,479,497,519,558,566|Hakenaxt
2026|w|1091|16|6286:1||10,73,74,111,235,249,325,351,466,478,480,497,520,558,568|Steinhammer
2027|w|399|14|3815:1||10,73,74,235,250,312,326,351,445,466,478,497,503,558,567,687|Krummsäbel
2028|w|1115|16|5065:1||10,73,74,111,235,249,325,351,466,478,480,497,520,558,568|Hammer
2029|w|79|15|4419:1||10,73,74,235,248,335,351,466,478,479,497,519,558,566|Spaltbeil
2030|w|1493|15|5544:1||10,73,74,111,235,249,325,335,351,466,478,480,497,520,558,568,954|Knorriger Stab
2070|e|1503|1|25:5||19,23,24,59,173,175,299,373,530,543,546,552,615,676,680,685,755,779,780,900,902,919,933,1005,1010|Darnassischer Blauschimmelkäse
2101|b|1503|1|4:1||73,126,520,710|Leichter Köcher
2102|b|1503|1|4:1||204,646|Kleiner Munitionsbeutel
2117|r|400|1|36:1||8,33,60,390,448,915,925|Dünne Stoffschuhe
2119|r|400|1|24:1||8,33,60,390,448,915|Dünne Stoffhandschuhe
2120|r|400|1|50:1||8,33,60,390,448,915|Dünne Stoffhose
2121|r|400|1|50:1||8,33,60,390,448,915|Dünne Stoffrüstung
2122|r|1100|1|32:1||8,33,60,391,483,915|Gesprungener Ledergürtel
2123|r|1100|1|48:1||8,33,60,391,483,915|Gesprungene Lederstiefel
2124|r|1100|1|32:1||8,33,60,391,483,915|Gesprungene Lederarmschienen
2125|r|1100|1|32:1||8,33,60,391,483,915|Gesprungene Lederhandschuhe
2126|r|1100|1|59:1||8,33,60,391,483,915|Gesprungene Lederhose
2127|r|1100|1|60:1||8,33,60,391,483,915|Gesprungene Lederweste
2129|r|67|1|77:1||51,57,392,484,920|Großer runder Schild
2130|w|1115|1|54:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Keule
2131|w|399|1|54:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Kurzschwert
2132|w|1493|1|102:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Kurzstab
2134|w|79|1|82:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Handaxt
2139|w|1501|1|57:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Langdolch
2141|r|1100|22|5223:1||94,154,303,304,423,483,632,1038|Weichlederweste
2142|r|1100|22|2620:1||94,154,303,304,423,483,632,1038|Weichledergürtel
2143|r|1100|22|3944:1||94,154,303,304,423,483,632,1038|Weichlederstiefel
2144|r|1100|22|2639:1||94,154,303,304,423,483,632,1038|Weichlederarmschienen
2145|r|1100|22|2648:1||94,154,303,304,423,483,632,1038|Weichlederhandschuhe
2146|r|1100|22|4809:1||94,154,303,304,423,483,632,1038|Weichlederhose
2148|r|3|22|2907:1||11,102,109,112,120,275,438,449,536,539,572,626,631,646|Polierter Schuppengürtel
2149|r|3|22|4397:1||11,102,109,112,120,275,438,449,536,539,572,626,631,646,925|Polierte Schuppenstiefel
2150|r|3|22|2930:1||11,102,109,112,120,275,438,449,536,539,572,626,631,646|Polierte Schuppenarmschienen
2151|r|3|22|2941:1||11,102,109,112,120,275,438,449,536,539,572,626,631,646|Polierte Schuppenhandschuhe
2152|r|3|22|5906:1||11,102,109,112,120,275,438,449,536,539,572,626,631,646|Polierte Schuppengamaschen
2153|r|3|22|5927:1||11,102,109,112,120,275,438,449,536,539,572,626,631,646|Polierte Schuppenweste
2156|r|400|22|3077:1||94,233,273,303,304,422,448,458,633|Gefütterte Stiefel
2158|r|400|22|2066:1||94,233,273,303,304,422,448,458,633|Gefütterte Handschuhe
2159|r|400|22|4148:1||94,233,273,303,304,422,448,458,633|Gefütterte Hose
2160|r|400|22|4163:1||94,233,273,303,304,422,448,458,633|Gefütterte Rüstung
2207|w|1501|11|2390:1||73,74,235,250,302,312,326,340,364,402,445,453,466,478,497,503,558,567,687,1039|Jambiya
2208|w|1501|14|3650:1||10,73,74,235,250,312,326,351,445,466,478,497,503,558,567,687|Poignard
2209|w|1501|19|7115:1||10,73,74,118,250,312,326,367,439,445,466,503,567,687,782,919|Kris
2287|e|1503|5|125:5||47,131,176,181,216,253,270,300,331,337,349,401,409,412,413,416,418,429,437,443,530,531,535,543,546,550,551,564,571,614,615,635,683,684,685,688,692,693,694,703,712,754,781,788,809,827,848,875,942,947,950,974,988,996,1031|Fleischschenkel
2289|s|1503|25|350:1||811,860|Rolle der Stärke II
2290|s|1503|20|300:1||96,211,510,534,811,842,860|Rolle der Intelligenz II
2319|h|1503|0|200:1||859|Mittleres Leder
2320|h|1503|0|10:1||2,27,34,44,50,54,65,72,110,123,124,132,135,142,152,163,179,182,183,196,197,198,199,207,208,209,214,217,218,220,230,240,266,272,276,292,297,328,329,330,343,345,357,381,400,411,424,425,427,442,459,463,473,476,501,508,513,529,533,548,555,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,763,790,795,798,803,807,810,821,822,823,824,825,826,874,878,393,905,921,926,928,931,935,936,939,945,965,973,991,995,1015,1017,1019,1021,1023|Grober Faden
2321|h|1503|0|100:1||27,34,44,50,54,72,110,123,124,132,135,142,179,182,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,343,345,357,381,411,424,425,427,442,459,463,473,476,501,508,513,529,533,548,555,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,763,790,795,798,803,807,810,821,822,823,824,825,826,874,878,921,926,928,931,936,939,945,991,995|Feiner Faden
2324|h|1503|0|25:1||2,27,34,44,50,65,110,123,124,132,135,142,152,163,179,182,183,196,197,198,199,240,266,272,276,292,297,328,343,345,357,381,400,442,459,463,508,533,548,555,582,588,630,644,651,661,662,663,664,702,707,718,747,750,763,798,803,807,874,921,926,936,939,945,995|Bleiche
2325|h|1503|0|1000:1||50,54,72,110,123,135,142,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,345,411,424,425,427,442,459,473,476,501,508,513,529,548,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,931,936,991,995|Schwarzer Farbstoff
2364|r|400|5|296:1||290,305,360,498|Gewebte Weste
2366|r|400|5|298:1||290,305,360,498|Gewebte Hose
2367|r|400|5|223:1||290,305,360,498|Gewebte Stiefel
2369|r|400|5|150:1||290,305,360,498|Gewebte Handschuhe
2370|r|1100|5|377:1||167,264,274,290,307,498|Ramponierter Lederharnisch
2371|r|1100|5|189:1||167,264,274,290,307,498|Ramponierter Ledergürtel
2372|r|1100|5|343:1||167,264,274,290,307,498|Ramponierte Lederhose
2373|r|1100|5|259:1||167,264,274,290,307,498|Ramponierte Lederstiefel
2374|r|1100|5|173:1||167,264,274,290,307,498|Ramponierte Lederarmschienen
2375|r|1100|5|173:1||167,264,274,290,307,498|Ramponierte Lederhandschuhe
2376|r|67|5|447:1||165,265,291,306,499,1039|Abgenutzter Langschild
2379|r|3|1|75:1||51,57,392,449,920|Befleckte Kettenweste
2380|r|3|1|37:1||51,57,392,449,920|Befleckter Kettengürtel
2381|r|3|1|75:1||51,57,392,449,920|Befleckte Kettengamaschen
2383|r|3|1|57:1||51,57,392,449,920|Befleckte Kettenstiefel
2384|r|3|1|37:1||51,57,392,449,920|Befleckte Kettenarmschienen
2385|r|3|1|37:1||51,57,392,449,920|Befleckte Kettenhandschuhe
2386|r|3|1|77:1||161,260,285,499|Verrostete Kettenweste
2387|r|3|1|38:1||161,260,285,499|Verrosteter Kettengürtel
2388|r|3|1|77:1||161,260,285,499|Verrostete Kettengamaschen
2389|r|3|1|59:1||161,260,285,499|Verrostete Kettenstiefel
2390|r|3|1|38:1||161,260,285,499|Verrostete Kettenarmschienen
2391|r|3|1|38:1||161,260,285,499|Verrostete Kettenhandschuhe
2392|r|3|5|413:1||61,64,76,157,399,440,449,559,626,631|Leichte Panzerrüstung
2393|r|3|5|206:1||61,64,76,157,399,440,449,559,626,631|Leichter Panzergürtel
2394|r|3|5|416:1||61,64,76,157,399,440,449,559,626,631|Leichte Panzergamaschen
2395|r|3|5|322:1||61,64,76,157,399,440,449,559,626,631|Leichte Panzerstiefel
2396|r|3|5|215:1||61,64,76,157,399,440,449,559,626,631|Leichte Panzerarmschienen
2397|r|3|5|215:1||61,64,76,157,399,440,449,559,626,631|Leichte Panzerhandschuhe
2398|r|3|5|434:1||165,265,291,306,499,1039|Leichte Kettenrüstung
2399|r|3|5|217:1||165,265,291,306,499,1039|Leichter Kettengürtel
2400|r|3|5|437:1||165,265,291,306,499,1039|Leichte Kettengamaschen
2401|r|3|5|330:1||165,265,291,306,499,1039|Leichte Kettenstiefel
2402|r|3|5|219:1||165,265,291,306,499,1039|Leichte Kettenarmschienen
2403|r|3|5|220:1||165,265,291,306,499,1039|Leichte Kettenhandschuhe
2411|s|1503|40|200000:1||22,127|Rappenzaumzeug
2414|p|1503|40|200000:1||22,127,174,538|Schecke
2417|r|3|32|15673:1||101,102,112,116,229,275,449,572,626,631,713,955,987|Aufgebesserte Kettenweste
2418|r|3|32|15731:1||101,102,112,116,229,275,449,572,626,631,713,955,987|Aufgebesserte Kettengamaschen
2419|r|3|32|7894:1||101,102,112,116,229,275,449,572,626,631,713,955,987|Aufgebesserter Kettengürtel
2420|r|3|32|11937:1||101,102,108,112,116,229,275,449,542,572,626,631,713,955,987|Aufgebesserte Kettenstiefel
2421|r|3|32|7952:1||101,102,112,116,229,275,449,572,626,631,713,955,987|Aufgebesserte Kettenarmschienen
2422|r|3|32|7981:1||101,102,112,116,229,275,449,572,626,631,713,955,987|Aufgebesserte Kettenhandschuhe
2423|r|68|45|42770:1||45,102,112,275,449,573,603,626,631,713,783|Brigantinenweste
2424|r|68|45|21461:1||45,102,112,275,449,573,603,626,631,713,783|Brigantinengürtel
2425|r|68|45|43077:1||45,102,112,275,449,573,603,626,631,713,783|Brigantinengamaschen
2426|r|68|45|32568:1||45,102,108,112,275,449,542,573,603,626,631,713,783|Brigantinenstiefel
2427|r|68|45|20146:1||45,102,112,275,449,573,603,626,631,713,783|Brigantinenarmschienen
2428|r|68|45|20222:1||45,102,112,275,449,573,603,626,631,713,783|Brigantinenhandschuhe
2429|r|400|32|10138:1||53,94,117,233,273,303,304,448,583,633,723,766,924,955,987|Rotbraune Weste
2431|r|400|32|10215:1||53,94,117,233,273,303,304,448,583,633,723,766,924,955,987|Rotbraune Hose
2432|r|400|32|7690:1||53,94,108,117,233,273,303,304,448,542,583,633,723,766,924,955,987|Rotbraune Stiefel
2434|r|400|32|5165:1||53,94,117,233,273,303,304,448,583,633,723,766,924,955,987|Rotbraune Handschuhe
2435|r|400|45|27683:1||49,94,233,273,303,304,448,575,583,633,766,784,799,924|Bestickte Rüstung
2437|r|400|45|27890:1||49,94,233,273,303,304,448,575,583,633,766,784,799,924|Bestickte Hose
2438|r|400|45|20996:1||49,94,108,233,273,303,304,448,542,575,583,633,766,784,799,924|Bestickte Stiefel
2440|r|400|45|14099:1||49,94,233,273,303,304,448,575,583,633,766,784,799,924|Bestickte Handschuhe
2445|r|67|17|3433:1||31,98,306,353,484,573,733,893|Großer Metallschild
2446|r|67|22|6182:1||11,98,102,112,120,275,484,539,573,626,631,646,893|Viereckschild
2447|h|1503|0|40:1||93,350,375|Friedensblume
2448|r|67|32|16158:1||98,101,102,112,116,229,275,449,484,572,573,626,631,713,893,955,987|Schwere Pavese
2449|h|1503|0|80:1||35,93,350,436,729,859|Erdwurzel
2451|r|67|45|43629:1||45,98,102,112,275,449,484,573,603,626,631,713,783,893|Wappenlangschild
2453|h|1503|0|100:1||35,93,350,436,729,859|Beulengras
2455|t|1503|5|40:1||42|Schwacher Manatrank
2463|r|1100|32|13695:1||53,94,99,117,303,304,483,575,632,723,955,987|Beschlagenes Doublet
2464|r|1100|32|6871:1||53,94,99,117,303,304,483,575,632,723,955,987|Beschlagener Gürtel
2465|r|1100|32|12477:1||53,94,99,117,303,304,483,575,632,723,955,987|Beschlagene Hose
2467|r|1100|32|9430:1||53,94,99,108,117,303,304,483,542,575,632,723,925,955,987|Beschlagene Stiefel
2468|r|1100|32|6310:1||53,94,99,117,303,304,483,575,632,723,955,987|Beschlagene Armschienen
2469|r|1100|32|6334:1||53,94,99,117,303,304,483,575,632,723,955,987|Beschlagene Handschuhe
2470|r|1032|45|33952:1||49,94,99,303,304,483,575,632,784,799|Verstärkte Lederweste
2471|r|1032|45|17040:1||49,94,99,303,304,483,575,632,784,799|Verstärkter Ledergürtel
2472|r|1032|45|34211:1||49,94,99,303,304,483,575,632,784,799|Verstärkte Lederhose
2473|r|1032|45|25753:1||49,94,99,108,303,304,483,542,575,632,784,799|Verstärkte Lederstiefel
2474|r|1032|45|17233:1||49,94,99,303,304,483,575,632,784,799|Verstärkte Lederarmschienen
2475|r|1032|45|17298:1||49,94,99,303,304,483,575,632,784,799|Verstärkte Lederhandschuhe
2479|w|71|1|107:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Breitaxt
2480|w|1091|1|72:1||4,38,162,235,258,283,302,388,478,496,557,914,975|Große Keule
2488|w|399|4|536:1||1,69,156,166,170,186,235,262,287,302,395,478,496,557,768,975,976,1039|Gladius
2489|w|7|2|342:1||1,69,156,166,170,186,235,262,287,302,395,478,496,557,768,975,976,1039|Zweihandschwert
2490|w|79|4|540:1||1,69,156,166,170,186,235,262,287,293,302,395,478,496,557,768,975,976,1039|Tomahawk
2491|w|71|3|484:1||1,69,156,166,170,186,235,262,287,293,302,395,478,496,557,768,975,976,1039|Große Axt
2492|w|1115|2|284:1||1,9,69,111,156,166,170,186,235,262,287,293,302,395,478,496,557,768,975,976,1039|Knüppel
2493|w|1091|4|701:1||1,9,69,111,156,166,170,186,235,262,287,293,302,395,478,496,557,768,975,976,1039|Hölzerner Schlaghammer
2494|w|1501|3|401:1||1,69,156,166,170,186,235,262,287,302,395,478,496,557,768,975,976,1039|Stilett
2495|w|1493|3|504:1||1,69,156,166,170,186,235,262,287,302,335,395,478,496,557,768,954,975,976,1039|Wanderstecken
2504|w|13|1|29:1||79,126,804,843,892,1025|Abgenutzter Kurzbogen
2505|w|13|1|60:1||79,126,804,843,892,1025|Polierter Kurzbogen
2506|w|13|3|285:1||56,79,126,289,389,396,768,804,843,892,975,1025|Hornholz-Doppelbogen
2507|w|13|11|1751:1||56,79,126,138,149,289,335,348,389,396,421,466,758,761,768,804,843,892,975|Laminierter Doppelbogen
2508|w|13|1|27:1||605|Alte Donnerbüchse
2509|w|13|4|414:1||62,79,133,235,247,263,308,348,521,570,605,710,759,1025|Verschnörkelte Donnerbüchse
2510|w|13|1|41:1||62,247,263,521,570,605,1025|Robuste Donnerbüchse
2511|w|13|9|1324:1||79,133,148,235,247,269,308,348,710,759|Jägerschießeisen
2512|m|1503|1|10:200||5,6,13,25,28,30,32,56,65,71,73,79,80,126,129,138,145,147,149,151,160,164,168,224,244,257,261,282,288,289,296,301,335,336,342,348,356,387,389,394,396,421,435,437,444,447,452,466,485,495,520,522,544,569,646,704,710,735,757,758,759,760,761,762,768,802,804,828,843,890,892,903,916,938,944,975,978,1025|Rauer Pfeil
2515|m|1503|10|50:200||12,13,25,26,28,30,55,56,71,73,79,80,119,121,126,129,138,145,147,149,158,168,185,210,212,213,219,224,234,244,289,301,320,335,336,342,348,356,369,389,396,421,431,435,437,444,447,452,466,485,495,520,522,532,544,547,556,569,646,704,710,716,735,757,758,759,760,761,762,768,775,797,802,804,811,827,828,843,848,875,890,892,903,938,944,948,949,975,986,989,1025|Scharfer Pfeil
2516|m|1503|1|10:200||5,6,25,30,32,62,65,71,79,128,133,145,147,148,151,160,164,168,204,235,247,256,257,261,263,269,282,288,296,301,308,342,348,356,387,394,435,437,444,452,485,495,521,541,570,605,646,704,710,714,735,757,759,785,802,828,903,916,938,944,978,994,1025|Leichtes Geschoss
2519|m|1503|10|50:200||12,25,26,30,55,62,71,79,119,121,128,133,145,147,148,158,168,185,204,210,212,213,219,234,235,247,256,263,269,301,308,320,342,348,356,369,431,435,437,444,452,485,495,521,532,541,547,556,570,605,646,704,710,714,716,735,757,759,775,785,797,802,811,827,828,848,875,903,938,944,948,949,986,989,994,1025|Schweres Geschoss
2520|w|399|31|24628:1||52,103,136,189,227,237,250,312,326,445,518,537,540,567,590,687,782,880,949,955,987|Breitschwert
2521|w|7|31|30896:1||52,107,136,189,227,237,434,450,518,537,540,567,590,710,738,782,880,949,955,987|Flamberg
2522|w|79|30|22548:1||52,136,189,190,237,248,479,537,540,566,604,769,782,808,880,949,955,987|Sichelaxt
2523|w|71|30|28285:1||52,107,136,189,190,237,248,434,450,479,518,537,540,566,604,710,738,769,782,808,880,949,955,987|Bullova
2524|w|1115|29|19192:1||52,134,136,189,237,537,540,568,581,748,769,782,949,955,987|Schlagstock
2525|w|1091|30|26489:1||52,107,134,136,189,237,434,450,518,537,540,568,581,710,738,748,769,782,949,955,987|Kriegshammer
2526|w|1501|29|19336:1||52,103,136,189,227,237,250,312,326,445,518,537,540,567,590,687,782,880,949,955,987|Parierdolch
2527|w|1493|31|29356:1||52,95,134,136,189,237,251,311,319,481,504,537,540,568,581,748,769,782,949,955,987|Kampfstab
2528|w|399|41|51836:1||46,78,103,117,227,237,250,312,326,445,518,567,590,687,767,785,800,880|Krummschwert
2529|w|7|41|65031:1||46,78,107,117,227,237,434,450,518,567,590,710,738,767,785,800,880|Bidenhänder
2530|w|79|41|52219:1||46,78,117,190,237,248,479,566,604,767,769,785,800,808,880|Franziska
2531|w|71|39|56169:1||46,78,107,117,190,237,248,434,450,479,518,566,604,710,738,767,769,785,800,808,880|Großaxt
2532|w|1115|41|52608:1||46,78,117,134,237,568,581,748,767,769,785,800|Morgenstern
2533|w|1091|40|61107:1||46,78,107,117,134,237,434,450,518,568,581,710,738,748,767,769,785,800|Kriegsschlägel
2534|w|1501|39|45431:1||46,78,103,117,227,237,250,312,326,445,518,567,590,767,785,800,880|Rondel
2535|w|1493|40|61556:1||46,78,95,117,134,237,251,311,319,481,504,568,581,748,767,769,785,800|Kriegsstab
2593|t|1503|0|150:1||16,18,23,40,82,86,91,106,155,221,564,565,579,612,614,634,894,899,901,902,1004|Fläschchen Stormwinder Goldtropfen
2594|s|1503|0|1500:1||221,579,614,18,82,16,612,91,564,86,106,634,40,155,23,131,565,894,899,901,902,1004|Krug Zwergenhonigmet
2595|s|1503|0|2000:1||16,18,23,40,82,86,91,106,155,221,564,565,579,612,614,634,894,899,901,902|Henkelkrug Ödlandbourbon
2596|s|1503|0|120:1||16,18,23,40,82,86,91,106,155,221,564,565,579,612,614,634,894,899,901,902,1004|Schlauch mit zwergischem Starkbier
2604|h|1503|0|50:1||2,34,50,54,65,72,110,123,132,135,142,152,163,183,196,197,198,199,207,208,209,214,217,218,220,230,240,266,272,276,292,297,328,329,330,343,345,400,411,424,425,427,442,459,463,473,476,501,508,513,529,548,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,931,936,939,945,991,995|Roter Farbstoff
2605|h|1503|0|100:1||34,110,123,132,135,142,183,196,197,198,199,207,208,209,217,218,230,240,272,276,328,329,343,345,427,442,459,463,473,508,513,574,582,610,625,630,644,651,661,662,663,664,667,699,700,702,724,747,750,795,822,823,824,874,921,926,928,936,939,945,995|Grüner Farbstoff
2612|r|400|3|163:1||89,113,273,303,446,509,584|Schlichte Robe
2613|r|400|8|607:1||89,113,273,303,446,509,584|Doppelt genähte Roben
2614|r|400|12|1161:1||89,113,273,303,446,509,584|Robe der Lehrlingszeit
2615|r|400|24|5091:1||89,113,273,303,446,509,584|Chromatische Robe
2616|r|400|18|2659:1||89,113,273,303,446,509,584|Schimmernde Seidenroben
2617|r|400|32|10991:1||89,113,273,303,446,509,584|Brennende Roben
2618|r|400|45|26639:1||89,113,273,303,446,509,584|Silberne Ausgehroben
2678|h|1503|0|10:5||2,27,34,44,50,54,65,72,124,132,152,163,179,182,184,195,214,220,254,266,267,292,297,330,333,343,357,381,400,411,424,425,463,472,476,488,493,501,529,533,548,555,586,588,600,630,651,707,718,730,736,750,763,790,798,803,806,807,810,821,825,826,852,878,908,917,931,934,939,945,959,968,991,1013,1029,1037|Milde Gewürze
2686|t|1503|1|50:1||63,145,696|Donnerbier
2692|h|1503|0|40:1||27,34,44,50,54,72,124,132,179,182,184,195,214,220,254,267,330,333,343,357,381,411,424,425,463,472,476,488,493,501,529,533,548,555,586,588,600,630,651,707,718,730,736,750,763,790,798,803,806,807,810,821,825,826,852,878,908,917,931,934,939,945,959,991,1013,1029,1037|Scharfe Gewürze
2697|z|1503|0|400:1||20|Rezept: Pastete aus Geiferzahnleber
2698|z|1503|0|400:1||20|Rezept: Gekochte Krebsschere
2699|z|1503|0|800:1||20|Rezept: Rotkammgulasch
2700|z|1503|0|400:1||20|Rezept: Saftige Schweinerippchen
2701|z|1503|0|1600:1||20|Rezept: Gewürzter Wolfskebab
2723|s|1503|1|50:1||16,18,23,40,82,86,91,106,155,221,564,565,579,612,614,634,894,899,901,902,1004|Flasche Dalaran Noir
2880|h|1503|0|100:1||2,21,27,29,34,44,50,54,65,72,119,124,132,150,152,153,163,179,182,201,202,203,204,205,206,214,220,228,231,236,238,266,278,291,292,297,322,323,330,338,339,343,354,357,381,386,400,411,424,425,463,476,486,487,492,501,512,516,517,529,533,548,555,588,591,599,606,607,608,630,649,650,651,666,678,707,718,725,726,736,745,746,750,753,756,763,786,787,790,798,803,807,810,821,825,826,848,849,851,877,878,887,918,931,939,940,945,972,985,991,993|Schwacher Fluxus
2889|z|1503|0|240:1||20|Rezept: Eberrippchen in Biersauce
2894|s|1503|1|50:1||63,145,696|Rhapsody-Malzbier
2901|h|1503|1|10:1||2,21,27,29,34,44,50,54,65,72,119,124,132,150,152,153,163,179,182,201,202,203,204,205,206,214,220,228,231,236,238,266,278,291,292,297,322,323,330,338,339,343,354,357,381,386,400,411,424,425,463,476,486,487,492,501,512,516,517,529,533,548,555,588,591,599,606,607,608,630,649,650,651,666,678,707,718,725,726,736,745,746,750,753,756,763,786,787,790,798,803,807,810,821,825,826,848,849,851,877,878,887,6,32,71,160,257,282,301,387,735,904,916,918,931,937,939,940,945,972,985,991,993,998,1016,1018,1020,1022,1024|Spitzhacke
2928|s|8|0|20:1||27,50,54,72,104,105,125,192,214,220,271,280,314,330,350,357,370,377,381,382,411,424,425,432,476,501,511,529,548,588,589,630,651,679,707,718,736,750,790,798,803,807,810,821,825,826,876,878,931,949,991,992|Staub des Verfalls
2930|s|8|0|50:1||104,105,125,192,271,280,314,350,370,377,382,432,511,589,679,876,949,992|Essenz des Schmerzes
2946|w|13|3|299:1||30,515,903,938,944|Ausbalancierter Wurfdolch
2947|w|13|1|42:1||903,916,938,944,978|Kleines Wurfmesser
3012|s|1503|10|200:1||42,96,211,510,534,842,860|Rolle der Beweglichkeit
3013|s|1503|1|100:1||42,96,510,860|Rolle des Schutzes
3023|w|13|16|3771:1||79,128,148,247,256,269,308,521,541,570,714,757,759,785,994|Großkalibrige Donnerbüchse
3024|w|13|21|7098:1||79,128,247,256,308,521,541,570,714,757,759,785,994|BKP 2700 'Vollstrecker'
3025|w|13|31|18478:1||308,714,757,785,994|BKP 42 'Ultra'
3026|w|13|16|3812:1||13,79,80,126,138,149,224,244,335,336,348,421,447,466,522,544,569,757,758,759,760,761,762,804,843,892|Verstärkter Bogen
3027|w|13|20|6349:1||13,79,80,126,224,244,336,447,522,544,569,757,759,760,762,804,843,892|Schwerer Doppelbogen
3030|m|1503|25|300:200||12,13,26,28,55,71,73,79,80,119,121,126,129,158,185,210,212,213,219,224,234,244,301,320,336,369,431,444,447,485,495,520,522,532,544,547,556,569,646,704,710,716,735,757,759,760,762,775,797,802,804,811,827,828,843,848,875,890,892,903,948,949,986,989|Schneidenpfeil
3033|m|1503|25|300:200||12,26,55,71,79,119,121,128,148,158,185,204,210,212,213,219,234,247,256,269,301,308,320,369,431,444,485,495,521,532,541,547,556,570,646,704,714,716,735,757,759,775,785,797,802,811,827,828,848,875,903,948,949,986,989,994|Robustes Geschoss
3107|w|13|11|1830:1||30,515,903,948,949,986,989|Beißendes Wurfmesser
3108|w|13|22|7593:1||903,948,949,986,989|Schwerer Wurfdolch
3111|w|13|1|42:1||515,903,916,938,944,978|Kunstlose Wurfaxt
3131|w|13|3|299:1||30,903,938,944|Beschwerte Wurfaxt
3135|w|13|11|1830:1||30,903,948,949,986,989|Scharfe Wurfaxt
3137|w|13|22|7593:1||515,903,948,949,986,989|Tödliche Wurfaxt
3277|w|1493|0|150:1||367|Stab des Exekutors
3355|h|1503|0|200:1||35,93,729,859|Wildstahlblume
3356|h|1503|0|120:1||35,93,436,534,729,859|Königsblut
3357|h|1503|0|300:1||35,93,534,729,859|Lebenswurz
3358|h|1503|0|700:1||859|Khadgars Schnurrbart
3371|h|1503|0|20:5||2,27,34,35,42,44,48,50,54,65,66,72,93,104,105,122,124,125,132,152,163,178,179,182,187,188,192,214,215,220,232,241,243,266,271,280,292,297,314,318,330,334,343,350,357,370,375,377,381,382,400,411,424,425,426,432,463,467,474,476,501,511,523,525,529,533,548,549,555,578,588,589,592,602,613,630,651,679,707,718,721,722,727,728,729,736,750,763,789,790,798,803,807,810,821,825,826,860,876,878,211,931,939,941,945,949,967,970,991,992,997|Leere Phiole
3372|h|1503|0|200:5||27,35,42,44,48,50,54,66,72,93,104,105,122,124,125,178,179,182,187,188,192,214,215,220,232,241,243,271,280,314,318,330,334,350,357,370,375,377,381,382,411,424,425,426,432,467,474,476,501,511,523,525,529,533,548,549,555,578,588,589,592,602,613,630,651,679,707,718,721,722,727,728,729,736,750,763,789,790,798,803,807,810,821,825,826,860,876,878,211,931,941,949,967,970,991,992|Verbleite Phiole
3385|t|1503|14|120:1||87,122,178,187,188,211,215,279,426,436,474,592,721,727,728,860,896|Geringer Manatrank
3419|r|1503|0|500:1||83,84,243|Rote Rose
3420|r|1503|0|5000:1||83,84,243|Schwarze Rose
3421|r|1503|0|200:1||83,84,243|Einfache Wildblumen
3422|r|1503|0|2000:1||83,84,243|Schöne Wildblumen
3423|r|1503|0|20000:1||83,84,243|Weißer Rosenstrauß
3424|r|1503|0|500000:1||83,84,243|Schwarzer Rosenstrauß
3426|s|1503|0|4000:1||81,895|Knallgelbes Hemd
3427|s|1503|0|6000:1||81,895|Modisches schwarzes Hemd
3428|s|1503|0|400:1||58,75,81,305,346,380,404,455,498,561,731,895|Gewöhnliches graues Hemd
3466|h|1503|0|2000:1||21,29,44,50,54,72,119,124,150,153,179,182,201,202,203,204,205,206,214,220,228,231,236,238,278,291,322,323,330,338,339,354,386,411,424,425,476,486,487,492,501,512,516,517,529,533,548,555,588,591,599,606,607,608,630,649,650,651,666,678,707,718,725,726,736,745,746,750,753,756,763,786,787,790,798,803,810,821,825,826,848,849,851,877,878,887,918,931,940,972,985,991,993|Starker Fluxus
3587|r|400|45|14314:1||49,94,233,273,303,304,448,575,583,633,766,784,799,924|Bestickter Gürtel
3588|r|400|45|14365:1||49,94,233,273,303,304,448,575,583,633,766,784,799,924|Bestickte Armschienen
3589|r|400|12|576:1||58,75,273,305,346,380,404,422,440,448,455,498,561,633,731|Schwerer Stoffgürtel
3590|r|400|12|578:1||58,75,273,305,346,380,404,422,440,448,455,498,561,633,731|Schwere Stoffarmschienen
3591|r|400|22|2097:1||94,233,273,303,304,422,448,458,633|Gefütterter Gürtel
3592|r|400|22|2104:1||94,233,273,303,304,422,448,458,633|Gefütterte Armschienen
3593|r|400|32|5477:1||53,94,117,233,273,303,304,448,583,633,723,766,924,955,987|Rotbrauner Gürtel
3594|r|400|32|5497:1||53,94,117,233,273,303,304,448,583,633,723,766,924,955,987|Rotbraune Armschienen
3595|r|400|1|23:1||159,284,498|Zerlumpter Stoffgürtel
3596|r|400|1|23:1||159,284,498|Zerlumpte Stoffarmschienen
3597|r|400|17|1081:1||75,233,273,305,352,422,448,458,583,633,731|Dicker Stoffgürtel
3598|r|400|17|1085:1||75,233,273,305,352,422,448,458,583,633,731|Dicke Stoffarmschienen
3599|r|400|1|24:1||8,33,60,390,448,915|Dünner Stoffgürtel
3600|r|400|1|24:1||8,33,60,390,448,915|Dünne Stoffarmschienen
3602|r|400|5|145:1||3,43,60,75,169,273,362,397,422,440,448,633|Gestrickter Gürtel
3603|r|400|5|145:1||3,43,60,75,169,273,362,397,422,440,448,633|Gestrickte Armschienen
3606|r|400|5|147:1||290,305,360,498|Gewebter Gürtel
3607|r|400|5|148:1||290,305,360,498|Gewebte Armschienen
3678|z|1503|0|400:1||20|Rezept: Krokiliskensteak
3679|z|1503|0|400:1||20|Rezept: Blutwurst
3680|z|1503|0|1600:1||20|Rezept: Murlocflossensuppe
3681|z|1503|0|1600:1||20|Rezept: Krokiliskengumbo
3682|z|1503|0|1600:1||20,54,220|Rezept: Seltsam schmeckendes Omelett
3683|z|1503|0|1600:1||20|Rezept: Klebriger Spinnenkuchen
3703|s|1503|0|145:1||177,181,1004|Southshore-Starkbier
3713|h|1503|0|160:1||44,50,54,72,124,179,182,184,195,214,220,254,267,330,333,411,424,425,472,476,488,493,501,529,533,548,555,586,588,600,630,651,707,718,730,736,750,763,790,798,803,806,810,821,825,826,852,878,908,917,931,934,959,991,1013,1029,1037|Feine Gewürze
3734|z|1503|0|1600:1||429,811|Rezept: Großes Bärensteak
3735|z|1503|0|1800:1||349,810|Rezept: Scharfe Löwenkoteletts
3770|e|1503|15|500:5||47,131,176,181,216,253,270,300,331,337,349,401,409,412,413,416,418,429,437,443,530,531,535,543,546,550,551,564,571,614,615,635,683,684,685,688,692,693,694,703,712,754,781,788,809,827,848,865,866,870,871,875,942,947,950,974,988,996,1005,1031|Hammelkoteletts
3771|e|1503|25|1000:5||47,131,176,181,216,253,270,300,331,337,349,401,409,412,413,416,418,429,437,443,530,531,535,543,546,550,551,564,571,614,615,635,683,684,685,688,692,693,694,703,712,754,781,788,809,827,848,865,866,870,871,875,899,942,947,950,988|Wildschweinschenkel
3777|s|8|0|40:1||50,104,105,125,192,214,271,280,314,350,370,377,382,411,424,425,432,511,548,589,651,679,707,750,876|Lethargiewurzel
3827|t|1503|22|480:1||178,187,215,232,549,810,896|Manatrank
3857|h|1503|0|500:1||21,29,44,50,54,72,124,150,179,182,214,220,228,231,236,238,278,291,322,323,330,339,386,411,424,425,476,486,487,501,516,517,529,533,548,555,588,599,606,607,630,649,650,651,707,718,725,726,736,750,753,763,787,790,798,803,810,821,825,826,848,851,877,878,887,918,931,940,972,985,991|Kohle
3889|r|400|32|7922:1||53,90,94,117,233,273,303,304,448,583,633,723,766,924,955,987|Rotbrauner Hut
3890|r|1100|32|10201:1||53,90,94,99,117,303,304,483,575,632,723,955,987|Beschlagener Hut
3891|r|3|32|12284:1||90,101,102,112,116,229,275,449,572,626,631,713,955,987|Aufgebesserter Kettenhelm
3892|r|400|45|21940:1||49,90,94,233,273,303,304,448,575,583,633,766,784,799,924|Bestickter Hut
3893|r|1032|45|27523:1||49,90,94,99,303,304,483,575,632,784,799|Verstärkte Lederkappe
3894|r|68|45|29986:1||45,90,102,112,275,449,573,603,626,631,713,783|Brigantinenhelm
3927|e|1503|35|2000:5||19,23,24,59,173,175,299,373,530,543,546,552,615,676,680,685,755,779,780,902,919,933,1010|Feiner alter Cheddar
3928|t|1503|35|1000:1||48,721,722,727,728,789,860|Überragender Heiltrank
4234|h|1503|0|600:1||859|Schweres Leder
4289|h|1503|0|50:1||2,27,34,44,50,54,65,72,124,132,152,163,179,182,207,208,209,214,217,218,220,230,240,266,292,297,329,330,343,357,381,400,411,424,425,427,463,473,476,501,513,529,533,548,555,574,588,610,625,630,644,651,667,699,700,707,718,724,736,750,763,790,795,798,803,807,810,821,822,823,824,825,826,859,878,393,905,928,931,935,939,945,965,973,991,1015,1017,1019,1021,1023|Salz
4291|h|1503|0|500:1||44,50,54,72,110,123,124,135,142,179,182,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,345,411,424,425,427,442,459,473,476,501,508,513,529,533,548,555,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,763,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,931,936,991,995|Seidenfaden
4304|h|1503|0|1200:1||859|Dickes Leder
4340|h|1503|0|350:1||50,54,72,110,123,135,142,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,345,411,424,425,427,442,459,473,476,501,508,513,529,548,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,931,936,991,995|Grauer Farbstoff
4341|h|1503|0|500:1||50,54,72,110,123,135,142,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,345,411,424,425,427,442,459,473,476,501,508,513,529,548,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,931,936,991,995|Gelber Farbstoff
4342|h|1503|0|2500:1||50,54,72,110,123,135,142,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,345,411,424,425,427,442,459,473,476,501,508,513,529,548,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,931,936,991,995|Lila Farbstoff
4355|z|1503|0|1500:1||179,661|Muster: Eisiger Umhang
4357|h|1503|0|16:1||492,993|Raues Sprengpulver
4361|h|1503|0|480:1||492,993|Kupferrohr
4363|h|1503|0|200:1||492,993|Kupfermodulator
4364|h|1503|0|48:1||492,993|Grobes Sprengpulver
4371|h|1503|0|800:1||119,678,204,786,849,608,591,338,278,354,746,153,205,512,745,666,756,201,202,203,206,993|Bronzeröhre
4378|s|1503|0|1400:1||295|Schweres Dynamit
4382|h|1503|0|2400:1||492,993|Bronzegerüst
4384|s|1503|0|4000:1||28|Explodierendes Schaf
4389|h|1503|0|3000:1||591,205,746,608,756,354,203,512,745,678,278,153,666,201,204,338,119,202,786,849,993|Gyrochronatom
4399|h|1503|0|200:1||44,50,54,72,119,124,153,179,182,201,202,203,204,205,206,214,220,278,330,338,354,411,424,425,476,492,501,512,529,533,548,555,588,591,608,630,651,666,678,707,718,736,745,746,750,756,763,786,790,798,803,810,821,825,826,849,878,931,991,993|Holzgriff
4400|h|1503|0|2000:1||44,50,54,72,119,124,153,179,182,201,202,203,204,205,206,214,220,278,330,338,354,411,424,425,476,492,501,512,529,533,548,555,588,591,608,630,651,666,678,707,718,736,745,746,750,756,763,786,790,798,803,810,821,825,826,849,878,931,991,993|Schwerer Griff
4404|h|1503|0|100:1||492,993|Silberkontakt
4419|s|1503|35|450:1||860|Rolle der Intelligenz III
4421|s|1503|30|400:1||811,860|Rolle des Schutzes III
4422|s|1503|35|450:1||860|Rolle der Ausdauer III
4424|s|1503|30|400:1||811,860|Rolle der Willenskraft III
4425|s|1503|40|500:1||860|Rolle der Beweglichkeit III
4426|s|1503|40|500:1||860|Rolle der Stärke III
4470|g|1503|0|38:1||5,12,25,26,30,55,65,71,97,119,121,137,145,147,151,158,164,168,185,210,212,213,219,234,242,261,288,296,301,317,320,342,356,369,394,431,435,437,444,452,475,485,495,526,532,547,556,585,623,624,704,716,735,775,797,802,811,827,828,848,875,883,179,184,195,254,267,333,472,488,493,586,600,617,730,806,852,903,908,917,934,938,944,948,949,959,966,968,971,978,986,989,1013,1029,1037|Einfaches Holz
4471|g|1503|0|135:1||5,12,25,26,30,55,65,71,119,121,145,147,151,158,164,168,185,210,212,213,219,234,261,288,296,301,320,342,356,369,394,431,435,437,444,452,485,495,532,547,556,704,716,735,775,797,802,811,827,828,848,875,179,184,195,254,267,333,472,488,493,586,600,730,806,852,903,908,917,934,938,944,948,949,959,978,986,989,1013,1029,1037|Feuerstein und Zunder
4496|b|1503|0|500:1||5,25,30,65,71,100,145,147,151,164,168,245,261,288,296,301,332,342,347,356,394,435,437,444,452,477,485,495,514,576,704,735,737,802,828,903,938,944,978|Kleiner brauner Beutel
4497|b|1503|0|20000:1||12,26,55,71,100,119,121,158,185,210,212,213,219,234,245,301,320,332,347,369,431,444,477,485,495,514,532,547,556,576,704,716,735,737,775,797,802,811,827,828,848,875,903,948,949,986,989|Schwere braune Tasche
4498|b|1503|0|2500:1||5,12,25,26,30,55,65,71,100,119,121,145,147,151,158,164,168,185,210,212,213,219,234,245,261,288,296,301,320,332,342,347,356,369,394,431,435,437,444,452,477,485,495,514,532,547,556,576,704,716,735,737,775,797,802,811,827,828,848,875,903,938,944,948,949,978,986,989|Brauner Lederranzen
4499|b|1503|0|100000:1||100,332,477,514,576,737|Gewaltiger brauner Sack
4536|e|1503|1|25:5||26,36,141,246,316,417,430,461,464,543,627,669,691,694,711,2,65,72,152,163,179,184,195,254,266,267,292,297,330,333,400,472,488,493,501,529,586,600,630,730,736,750,806,852,897,908,917,933,934,959,968,988,1010,1013,1026,1029,1037|Glänzender roter Apfel
4537|e|1503|5|125:5||26,36,141,246,316,417,430,461,464,543,627,669,691,694,711,897,933,988,1010,1026|Tel'Abim-Banane
4538|e|1503|15|500:5||26,36,141,246,316,417,430,437,461,464,543,627,669,691,694,711,865,866,870,871,897,933,988,1010,1026|Schnappranken-Wassermelone
4539|e|1503|25|1000:5||26,36,141,246,316,417,430,461,464,543,627,669,691,694,711,865,866,870,871,897,933,988,1010,1026|Goldrindenapfel
4540|e|1503|1|25:5||6,14,32,59,63,71,140,160,173,175,221,239,257,268,282,298,301,341,359,373,387,407,410,414,415,419,420,428,460,489,543,546,562,615,648,668,670,671,672,674,677,688,695,696,703,717,730,735,778,792,886,888,916,919,933,1010,1014|Zäher Brocken Brot
4541|e|1503|5|125:5||14,59,63,140,173,175,221,239,268,298,341,359,373,407,410,414,415,419,420,428,460,489,543,546,562,615,648,668,670,671,672,674,677,688,695,696,703,717,730,778,792,886,888,919,933,1005,1010,1014|Frisch gebackenes Brot
4542|e|1503|15|500:5||14,59,63,140,173,175,221,239,268,298,341,359,373,407,410,414,415,419,420,428,460,489,543,546,562,615,648,668,670,671,672,674,677,688,695,696,703,717,730,778,792,886,888,919,933,1005,1010,1014|Saftiges Maisbrot
4544|e|1503|25|1000:5||14,59,63,140,173,175,221,239,268,298,341,359,373,407,410,414,415,419,420,428,460,489,543,546,562,615,648,668,670,671,672,674,677,688,695,696,703,717,730,778,792,886,888,899,919,933,1010,1014|Gewürzbrot aus Mulgore
4592|s|1503|5|20:5||144,146,222,226,268,294,355,368,465,470,490,491,627,665,672,681,682,705,715,749,788,829,850|Langzahniger Matschschnapper
4593|s|1503|15|500:5||144,146,222,226,268,294,355,368,437,465,470,490,491,627,665,672,681,682,705,715,749,788,829,850|Stoppelfühlerwels
4594|t|1503|25|1000:5||144,146,222,226,268,294,355,368,465,470,490,491,627,665,672,681,682,705,715,749,788,829,850|Steinschuppenkabeljau
4595|s|1503|0|300:1||221,1004|Dschungelrankenwein
4599|e|1503|35|2000:5||47,131,176,181,216,253,270,300,331,337,349,401,409,412,413,416,418,429,437,443,530,531,535,543,546,550,551,564,571,614,615,635,683,684,685,688,692,693,694,703,712,754,781,788,809,827,848,865,866,870,871,875,942,947,950,988|Räucherschinkensteak
4600|e|1503|25|340:1||177,221,530,612|Kirschgrog
4601|e|1503|35|2000:5||14,59,63,140,173,175,221,239,268,298,341,359,373,407,410,414,415,419,420,428,460,489,543,546,562,615,648,668,670,671,672,674,677,688,695,696,703,717,730,778,792,886,888,919,933,1010,1014|Weiches Bananenbrot
4602|e|1503|35|2000:5||26,36,141,246,316,417,430,461,464,543,627,669,691,694,711,865,866,870,871,897,933,988,1010,1026|Monderntekürbis
4604|e|1503|1|25:5||210,281,310,372,374,494,505,616,637,673,675,719,720,775,812,942,950|Waldpilzkappe
4605|e|1503|5|125:5||210,281,310,372,374,494,505,616,637,673,675,719,720,775,812,942,950|Rotgetupfter Pilz
4606|e|1503|15|500:5||210,281,310,372,374,494,505,616,637,673,675,719,720,775,812,865,866,870,871,942,950|Schwammerl
4607|e|1503|25|1000:5||210,281,310,372,374,494,505,616,637,673,675,719,720,775,812,865,866,870,871,942,950|Köstlicher Höhlenschimmel
4608|e|1503|35|2000:5||210,281,310,372,374,494,505,616,637,673,675,719,720,775,812,865,866,870,871,942,950|Roher schwarzer Trüffel
4609|z|1503|0|1000:1||216,811|Rezept: Gegrillter Bussardflügel
4765|w|399|9|2877:1||7,340,402,403|Emailliertes Breitschwert
4766|w|399|8|2407:1||7,340,402,403|Wildklinge
4777|w|1091|13|7040:1||9,35,364,402,403|Eisenholzschlägel
4778|w|1091|14|7350:1||9,35,225,364,402,403|Schwerer Stachelkolben
4781|r|400|15|2735:1||58,272,346,380,404|Flüsternde Weste
4782|r|400|13|2076:1||58,272,346,380,404|Sonnenwend-Robe
4786|r|400|15|1393:1||58,272,346,380,404|Weisengürtel
4788|r|1100|15|2633:1||39,139,378,405|Bewegliche Stiefel
4789|r|1100|13|1998:1||39,139,378,405|Standfeste Stiefel
4790|r|400|20|4158:1||123,276,346|Inferno-Umhang
4792|r|400|18|3279:1||123,276,346|Umhang des Willens
4793|r|400|19|3720:1||123,276,346|Sylvanumhang
4794|r|1100|20|3515:1||35,277,352,365|Wolf-Armschienen
4795|r|1100|20|3528:1||35,277,352,365|Bären-Armschienen
4796|r|1100|20|3540:1||35,277,352,365|Eulenarmschienen
4797|r|400|20|4262:1||11,353,371,403|Feuriger Umhang
4798|r|400|20|5832:1||11,353,371,403|Schwerer runenverzierter Umhang
4799|r|400|18|3042:1||11,353,371,403|Antiquierter Umhang
4800|r|3|18|6109:1||11,353,371,403|Mächtige Kettenhose
4816|r|3|19|7518:1||11,353,371,403|Legionärs-Gamaschen
4817|w|7|17|12311:1||35,118,364,367,439,542|Gesegnetes Claymore
4818|w|7|19|14273:1||35,118,364,367,439,542|Henkerschwert
4820|r|67|20|8320:1||31,353|Wächterrundschild
4821|r|67|18|6541:1||31,353|Bären-Rundschild
4822|r|67|18|6746:1||31,353|Eulenscheibe
4824|w|79|22|16856:1||87,295,367,542|Verschwommene Axt
4825|w|79|24|20472:1||87,295,367,542|Gefühllose Axt
4826|w|79|21|15436:1||87,295,367,542|Marodeursaxt
4827|r|400|23|3748:1||87,123,200,279,366,438|Hexer-Gürtel
4828|r|400|22|3420:1||87,123,200,279,366,438|Nachtwind-Gürtel
4829|r|400|24|4153:1||87,123,200,279,366,438|Träumer-Gürtel
4830|r|1100|23|9474:1||200,295,365,438,542|Säbel-Gamaschen
4831|r|1100|21|7858:1||200,295,365,438,542|Pirsch-Hose
4832|r|1100|24|10497:1||200,295,365,438,542|Mystikersarong
4833|r|3|23|8658:1||200,295,371,438,542|Glorreiche Schultern
4835|r|3|25|10550:1||200,295,371,438,542|Eliteschultern
4836|r|1503|23|8002:1||279,366,439|Feuerfeste Kugel
4837|r|1503|25|8002:1||279,366,439|Stärke des Willens
4838|r|1503|21|8002:1||279,366,439|Kugel der Macht
5042|s|1503|0|50:1||5,25,65,71,145,147,151,164,168,261,288,296,301,342,394,444,452,485,735,903,938,944,997|Geschenkpapier mit rotem Band
5048|s|1503|0|50:1||30,71,301,356,435,437,495,704,735,802,828,903,997|Geschenkpapier mit blauem Band
5060|s|1503|15|1500:1||104,105,125,192,271,280,314,350,370,377,382,432,511,589,679,686,876,949,992|Diebeswerkzeug
5140|g|1503|0|25:1||104,105,125,192,271,280,314,350,370,377,382,432,511,589,679,876,949,992|Blitzstrahlpulver
5173|s|8|0|100:1||104,105,125,192,271,280,314,350,370,377,382,432,511,589,679,876,949,992|Todeskraut
5208|w|400|15|3340:1||92,577,622,629,930|Glimmender Zauberstab
5209|w|400|16|3855:1||92,577,622,629,930|Düsterniszauberstab
5210|w|400|20|5808:1||92,577,622,629,930|Brennender Zauberstab
5211|w|400|20|5830:1||92,577,622,629,930|Dämmerungszauberstab
5236|w|400|29|14394:1||92,577,622,629,930|Brennbarer Zauberstab
5238|w|400|40|35727:1||92,577,622,629,930|Pechholzzauberstab
5239|w|400|41|38731:1||92,577,622,629,930|Schwarzknochenzauberstab
5347|w|400|30|15713:1||92,577,622,629,930|Zauberstab der Pestilenz
5439|b|1503|1|100:1||13,28,56,79,80,126,129,138,149,224,244,289,335,336,348,389,396,421,447,466,522,544,569,646,757,758,759,760,761,762,768,804,843,890,892,975,1025|Kleiner Köcher
5441|b|1503|1|100:1||62,79,133,148,235,247,263,269,308,348,521,570,605,710,759,1025|Kleiner Geschossbeutel
5483|z|1503|0|140:1||412,996|Rezept: Skorpid Surprise
5484|z|1503|0|240:1||266|Rezept: Geröstetes Kodofleisch
5485|z|1503|0|400:1||465|Rezept: Frenzyfilet
5486|z|1503|0|440:1||343|Rezept: Schreitereintopf
5488|z|1503|0|400:1||343|Rezept: Knuspriger Donnerechsenschwanz
5489|z|1503|0|1200:1||429,810|Rezept: Mageres Wildbret
5528|z|1503|0|800:1||490,491|Rezept: Muschelsuppe
5565|g|1503|0|5000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Höllenstein
5640|z|1503|0|100:1||139,147,315,357|Rezept: Wuttrank
5642|z|1503|0|1800:1||318,474,592|Rezept: Trank der freien Aktion
5643|z|1503|0|2000:1||315,474|Rezept: Großer Wuttrank
5655|p|1503|40|200000:1||22,127,174,538|Kastanienbraune Stute
5656|s|1503|40|200000:1||22,127,174,538|Braunes Pferd
5665|p|1503|40|200000:1||327|Horn des Terrorwolfs
5668|p|1503|40|200000:1||327|Horn des braunen Wolfs
5740|s|1503|0|100:1||85,223,295,611|Rote Feuerwerksrakete
5771|z|1503|0|200:1||34,240,381,459|Muster: Rote Leinentasche
5772|z|1503|0|500:1||27,123,135,240,328,345,366,404,459,508,644|Muster: Rote Wolltasche
5786|z|1503|0|550:1||34,381,456|Muster: Murlocschuppengürtel
5787|z|1503|0|600:1||34,381,456|Muster: Murlocschuppenbrustplatte
5788|z|1503|0|650:1||179,182,230|Muster: Dicke Murlocrüstung
5789|z|1503|0|2800:1||230,548|Muster: Murlocschuppenarmschienen
5864|p|1503|40|200000:1||67|Grauer Widder
5872|p|1503|40|200000:1||67|Brauner Widder
5873|p|1503|40|200000:1||67|Weißer Widder
5956|h|1503|1|18:1||2,27,29,34,44,50,54,65,72,119,124,132,150,152,153,163,179,182,201,202,203,204,205,206,214,220,228,231,236,266,278,292,297,322,330,338,339,343,354,357,381,400,411,424,425,463,476,487,492,501,512,516,529,533,548,555,588,591,599,606,608,630,650,651,666,678,707,718,725,726,736,745,746,750,753,756,763,786,790,798,803,807,810,821,825,826,848,849,851,877,878,887,904,918,937,939,945,985,993,998,1016,1018,1020,1022,1024|Schmiedehammer
5973|z|1503|0|650:1||214,220,427,533|Muster: Barbarische Gamaschen
5976|s|1503|0|10000:1||553,554,593,594,595,596,597|Gildenwappenrock
6039|z|1503|0|5000:1||195|Rezept: Riesenmuschelrisotto
6047|z|1503|0|4400:1||599|Pläne: Goldene Schuppenhelmkappe
6053|z|1503|0|800:1||147,279,350|Rezept: Heiligschutztrank
6054|z|1503|0|900:1||182,426|Rezept: Schattenschutztrank
6055|z|1503|0|1500:1||178,436|Rezept: Feuerschutztrank
6056|z|1503|0|2000:1||215,232|Rezept: Frostschutztrank
6057|z|1503|0|2000:1||232,613,721,722|Rezept: Naturschutztrank
6068|z|1503|0|1500:1||188,534|Rezept: Schattenöl
6149|t|1503|31|480:1||48,721,722,727,728,789|Großer Manatrank
6217|h|1503|0|124:1||2,27,34,44,50,54,65,72,97,124,132,152,163,179,182,214,220,242,266,292,297,317,330,343,357,381,400,411,424,425,463,467,475,476,501,526,529,533,548,555,578,585,588,623,624,630,651,707,718,736,750,763,790,798,803,807,810,821,825,826,878,883,931,939,945,966,971,991|Kupferrute
6256|h|1503|0|23:1||2,27,34,50,54,65,72,132,144,146,152,163,180,193,214,220,255,266,292,294,297,313,330,343,355,357,376,381,384,400,411,424,425,463,471,476,501,506,529,548,587,588,601,630,642,643,651,706,707,718,736,742,750,764,765,790,798,803,805,807,810,821,825,826,829,854,878,927,931,939,945,969,990,991,1028|Angel
6260|h|1503|0|50:1||2,34,65,110,123,132,135,142,152,163,183,196,197,198,199,207,208,209,217,218,230,240,266,272,276,292,297,328,329,343,345,400,427,442,459,463,473,508,513,574,582,610,625,630,644,651,661,662,663,664,667,699,700,702,724,747,750,795,822,823,824,874,921,926,928,936,939,945,995|Blauer Farbstoff
6261|h|1503|0|1000:1||110,123,135,142,183,196,197,198,199,207,208,209,217,218,230,240,272,276,328,329,345,427,442,459,473,508,513,574,582,610,625,644,661,662,663,664,667,699,700,702,724,747,795,822,823,824,874,921,926,928,936,995|Oranger Farbstoff
6270|z|1503|0|200:1||2,328,360,459|Muster: Blaue Leinenweste
6272|z|1503|0|300:1||65,345,357,381,442|Muster: Blaue Leinenrobe
6274|z|1503|0|400:1||34,110,183,328|Muster: Blauer Overall
6275|z|1503|0|800:1||123,135,197,442,508|Muster: Große Adeptenrobe
6325|z|1503|0|40:1||2,146,255,376,488,506,601,642,742|Rezept: Glänzender Kleinfisch
6326|z|1503|0|40:1||376,490,587,643,764,968|Rezept: Glitschhautmakrele
6328|z|1503|0|400:1||2,146,254,488,506,587,618,642,968|Rezept: Langzahniger Matschschnapper
6329|z|1503|0|400:1||146|Rezept: Lochfrenzy Supreme
6330|z|1503|0|1200:1||180,184,254,255,355,493,601,990|Rezept: Stoppelfühlerwels
6342|z|1503|0|300:1||97,242,317,475,526,585,623,624,883,966,971|Formel: Brust - Schwaches Mana
6346|z|1503|0|400:1||317,623|Formel: Brust - Geringe Intelligenz
6349|z|1503|0|500:1||242,317,585|Formel: Zweihandwaffe - Geringe Intelligenz
6365|h|1503|5|901:1||144,146,180,255,294,355,384,471,506,587,601,642,706,742,764,805,829,854,969,990,1028|Starke Angel
6368|z|1503|0|400:1||294,313,355,490,491,493,601,618,643,764,990|Rezept: Regenbogenflossenthunfisch
6369|z|1503|0|2200:1||180,195,294,313,491,506,587,806,829|Rezept: Steinschuppenkabeljau
6377|z|1503|0|1000:1||242,366|Formel: Stiefel - Schwache Beweglichkeit
6401|z|1503|0|1100:1||183,197|Muster: Dunkles Seidenhemd
6474|z|1503|0|550:1||625|Muster: Deviatschuppenumhang
6475|z|1503|0|1500:1||625|Muster: Deviatschuppenhandschuhe
6523|r|1100|12|1422:1||252,324|Schnallenharnisch
6524|r|1100|17|2870:1||252,324|Beschlagener Lederharnisch
6525|r|1100|22|5167:1||252,324|Grunzerharnisch
6526|r|1100|32|12487:1||252,324|Kampfharnisch
6529|s|1503|0|50:1||2,27,34,65,132,144,146,152,163,180,193,255,266,292,294,297,313,343,355,357,376,381,384,400,463,471,506,587,601,630,642,643,651,706,742,750,764,765,803,805,807,829,854,939,945,969,990,1028|Glänzendes Schmuckstück
6530|s|1503|0|100:1||27,34,44,50,54,72,124,132,144,146,179,180,182,193,214,220,255,294,313,330,343,355,357,376,381,384,411,424,425,463,471,476,501,506,529,533,548,555,587,588,601,630,642,643,651,706,707,718,736,742,750,763,764,790,798,803,805,807,810,821,825,826,829,854,878,931,939,945,969,990,991,1028|Nachtkriecher
6532|s|1503|0|250:1||44,50,54,72,124,144,146,179,180,182,193,214,220,255,294,313,330,355,376,384,411,424,425,471,476,501,506,529,533,548,555,587,588,601,630,642,643,651,706,707,718,736,742,750,763,764,790,798,803,805,810,821,825,826,829,854,878,931,969,990,991,1028|Helle Schmuckstücke
6533|h|1503|0|250:1||144,146,180,294,313,355,384,471,506,587,601,642,706,742,764,805,829,854,969,990,1028|Aquadynamischer Fischanlocker
6635|s|1503|0|||638,639|Erdsapta
6636|s|1503|0|||640|Feuersapta
6637|s|1503|0|||641|Wassersapta
6887|s|1503|35|2000:5||144,146,222,268,294,355,368,465,470,490,491,665,705,749|Tüpfelgelbschwanz
6892|z|1503|0|250:1||132,381|Rezept: Geräuchertes Bärenfleisch
7005|h|1503|1|10:1||2,27,34,50,54,65,72,132,152,163,207,208,209,214,217,218,220,230,240,266,292,297,329,330,343,357,381,400,411,424,425,427,463,473,476,501,513,529,548,574,588,610,625,630,644,651,667,699,700,707,718,724,736,750,790,795,798,803,807,810,821,822,823,824,825,826,878,6,32,71,160,257,282,301,387,393,735,905,916,928,931,935,939,945,965,973,991,1015,1017,1019,1021,1023|Kürschnermesser
7087|z|1503|0|1200:1||198|Muster: Purpurroter Seidenumhang
7088|z|1503|0|5000:1||662,995|Muster: Purpurrote Seidenrobe
7089|z|1503|0|1500:1||663,664|Muster: Azurblauer Seidenumhang
7114|z|1503|0|1000:1||200,763|Muster: Azurblaue Seidenhandschuhe
7228|e|1503|15|500:5||659,846,847,881,882|Skippis Eiscreme
7289|z|1503|0|650:1||207|Muster: Schwarzwelpenumhang
7290|z|1503|0|1600:1||200|Muster: Rotwelpenhandschuhe
7337|r|1503|0|1000000:1||233,922,923,929|Der Felsen
7338|r|1503|0|10000:1||922,923,929|Stimmungsring
7339|r|1503|0|250000:1||233,922,923,929|Winzigkleiner Diamantring
7340|r|1503|0|500000:1||233,922,923,929|Fehlerloser Diamantsolitär
7341|r|1503|0|50000:1||233,922,923,929|Eckiger Zirkonring
7342|r|1503|0|100000:1||233,922,923,929|Silbernes Piffenyband
7361|z|1503|0|1800:1||667|Muster: Kräuterkundigenhandschuhe
7362|z|1503|0|2000:1||366|Muster: Irdene Lederschultern
7371|b|1503|30|2000:1||73,520,710|Schwerer Köcher
7451|z|1503|0|2800:1||473,699,700|Muster: Grünwelpen-Armschienen
7560|z|1503|0|1200:1||591,666|Bauplan: Gnomen-Universalfernbedienung
7561|z|1503|0|2000:1||279,366,439|Bauplan: Goblin-Überbrückungskabel
7613|z|1503|0|2000:1||200,208|Muster: Grüne Lederrüstung
7742|z|1503|0|2400:1||678|Bauplan: Gnomisches Verbergungsgerät
7970|s|1503|0|||686|R.C.V.K.
7995|z|1503|0|6000:1||725,726|Pläne: Mithrilschuppenarmschienen
8030|z|1503|0|10000:1||791|Pläne: Ebenholzmesser
8088|r|3|45|13335:1||45,102,112,275,449,573,603,626,631,713,783|Plattenpanzergürtel
8089|r|3|45|20081:1||45,102,112,275,449,573,603,626,631,713,783|Plattenpanzerstiefel
8090|r|3|45|13439:1||45,102,112,275,449,573,603,626,631,713,783|Plattenpanzerarmschienen
8091|r|3|45|13489:1||45,102,112,275,449,573,603,626,631,713,783|Plattenpanzerhandschuhe
8092|r|3|45|20312:1||45,102,112,275,449,573,603,626,631,713,783|Plattenpanzerhelm
8093|r|3|45|27186:1||45,102,112,275,449,573,603,626,631,713,783|Plattenpanzergamaschen
8094|r|3|45|27290:1||45,102,112,275,449,573,603,626,631,713,783|Plattenpanzerrüstung
8170|h|1503|0|2000:1||859|Unverwüstliches Leder
8343|h|1503|0|2000:1||50,54,72,110,123,135,142,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,345,411,424,425,427,442,459,473,476,501,508,513,529,548,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,931,936,991,995|Schwerer Seidenfaden
8385|z|1503|0|3500:1||699,700|Muster: Schildkrötenschuppenhandschuhe
8409|z|1503|0|4000:1||700,724|Muster: Schultern des Nachtschleichers
8485|s|1503|0|4000:1||653|Katzentransportkorb (Bombay)
8486|s|1503|0|4000:1||653|Katzentransportkorb (Cornish Rex)
8487|s|1503|0|4000:1||653|Katzentransportkorb (Orangene Tigerkatze)
8488|s|1503|0|4000:1||653|Katzentransportkorb (Silberne Tigerkatze)
8489|s|1503|0|6000:1||744,998|Katzentransportkorb (Weißes Kätzchen)
8495|s|1503|0|4000:1||194|Papageienkäfig (Senegal)
8496|s|1503|0|4000:1||194|Papageienkäfig (Nymphensittich)
8497|s|1503|0|2000:1||68|Hasenkäfig (Schneehase)
8500|s|1503|0|5000:1||743|Große Ohreule
8501|s|1503|0|5000:1||743|Falkeneule
8523|s|1503|0|1000:1||690|Feldtestset
8529|t|1503|35|3500:5||689|Noggenfogger-Elixier
8563|p|1503|40|200000:1||709|Roter Roboschreiter
8588|p|1503|40|200000:1||708|Pfeife des smaragdfarbenen Raptors
8591|p|1503|40|200000:1||708|Pfeife des türkisfarbenen Raptors
8592|p|1503|40|200000:1||708|Pfeife des violetten Raptors
8595|p|1503|40|200000:1||709|Blauer Roboschreiter
8629|p|1503|40|200000:1||527|Zügel des gestreiften Nachtsäblers
8631|p|1503|40|200000:1||527|Zügel des gestreiften Frostsäblers
8632|p|1503|40|200000:1||527|Zügel des gefleckten Frostsäblers
8766|e|1503|45|4000:5||16,17,19,23,26,40,47,59,63,106,131,155,172,173,175,177,181,210,221,268,299,337,373,385,401,407,410,412,413,414,415,417,419,428,430,441,443,451,460,461,462,464,489,494,495,505,530,531,535,545,551,552,564,565,579,614,615,616,627,636,647,648,658,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,688,691,692,693,694,695,696,703,705,712,715,717,719,720,749,754,755,775,778,779,780,781,788,792,796,801,809,827,848,850,863,864,865,866,870,871,875,886,888,894,902,933,942,947,950,956,988,1010,1030|Trichterwindentau
8845|h|1503|0|1500:1||859|Geisterpilz
8846|h|1503|0|1000:1||885|Gromsblut
8923|s|8|0|200:1||104,105,125,192,271,280,314,350,370,377,382,432,511,589,679,876,949,992|Essenz der Pein
8924|s|8|0|100:1||104,105,125,192,271,280,314,350,370,377,382,432,511,589,679,876,949,992|Staub der Verschlechterung
8925|h|1503|0|2500:5||35,42,48,50,54,66,72,93,104,105,122,125,178,187,188,192,214,215,220,232,241,243,271,280,314,318,330,334,350,370,375,377,382,411,424,425,426,432,467,474,476,501,511,523,525,529,548,549,578,588,589,592,602,613,630,651,679,707,718,721,722,727,728,729,736,750,789,790,798,803,810,821,825,826,860,876,878,211,931,941,949,967,970,991,992|Kristallphiole
8932|e|1503|45|4000:5||19,23,24,59,173,175,299,373,530,543,546,552,615,676,680,685,755,779,780,902,919,933,1010|Alteraclochkäse
8948|e|1503|45|4000:5||210,281,310,372,374,494,505,616,637,673,675,719,720,775,812,863,864,865,866,870,871,942,950|Getrockneter Königsboletus
8950|e|1503|45|4000:5||14,59,63,140,173,175,221,239,268,298,341,359,373,407,410,414,415,419,420,428,460,489,543,546,562,615,648,668,670,671,672,674,677,688,695,696,703,717,730,752,778,792,886,888,919,933,1010,1014|Hausgemachter Kirschkuchen
8952|e|1503|45|4000:5||47,131,176,181,216,253,270,300,331,337,349,401,409,412,413,416,418,429,437,443,530,531,535,543,546,550,551,564,571,614,615,635,683,684,685,688,692,693,694,703,712,754,781,788,809,827,848,863,864,865,866,870,871,875,942,947,950,988|Geröstete Wachtel
8953|e|1503|45|4000:5||26,36,141,246,316,417,430,461,464,543,627,669,691,694,711,863,864,865,866,870,871,897,933,988,1010,1026|Frittierte Kochbanane
8957|s|1503|45|4000:5||144,146,222,226,268,294,355,368,465,470,490,491,627,665,672,681,682,705,715,749,788,829,850|Rückenflossenheilbutt
9300|z|1503|0|10000:1||727,728|Rezept: Elixier des Dämonentötens
9301|z|1503|0|10000:1||93,523|Rezept: Elixier der Schattenmacht
9302|z|1503|0|9000:1||721,722|Rezept: Geisterfarbstoff
9303|z|1503|0|8000:1||613|Rezept: Stein der Weisen
9304|z|1503|0|8000:1||613|Rezept: Eisen in Gold transmutieren
9305|z|1503|0|8000:1||613|Rezept: Mithril in Echtsilber transmutieren
9312|s|1503|0|20:1||867,868|Blaues Feuerwerk
9313|s|1503|0|20:1||867,868|Grünes Feuerwerk
9314|s|1503|0|50:1||867,868|Feuerwerk mit roten Streifen
9315|s|1503|0|40:1||867,868|Feuerwerk mit gelben Rosen
9318|s|1503|0|20:1||867,868|Rotes Feuerwerk
10284|h|1503|0|200:1||179,184,195,254,267,333,472,488,493,586,600,730,806,852,908,917,934,959,1013,1029,1037|Simple Flour
10290|h|1503|0|2500:1||110,123,135,142,183,196,197,198,199,207,208,209,217,218,230,240,272,276,328,329,345,427,442,459,473,508,513,574,582,610,625,644,661,662,663,664,667,699,700,702,724,747,795,822,823,824,874,921,926,928,936,995|Rosa Farbstoff
10305|s|1503|45|550:1||860|Rolle des Schutzes IV
10306|s|1503|45|550:1||860|Rolle der Willenskraft IV
10307|s|1503|50|600:1||860|Rolle der Ausdauer IV
10308|s|1503|50|600:1||860|Rolle der Intelligenz IV
10309|s|1503|55|650:1||860|Rolle der Beweglichkeit IV
10310|s|1503|55|650:1||860|Rolle der Stärke IV
10311|z|1503|0|3000:1||240,442|Muster: Oranges Kampfhemd
10314|z|1503|0|4000:1||328,747|Muster: Lavendelfarbenes Magiestoffhemd
10317|z|1503|0|4000:1||328,747|Muster: Rosa Magiestoffhemd
10318|z|1503|0|7000:1||199|Muster: Admiralshut
10321|z|1503|0|4500:1||508,747|Muster: Smokinghemd
10323|z|1503|0|4500:1||508,747|Muster: Smokinghose
10325|z|1503|0|10000:1||110,240|Muster: Weißes Hochzeitskleid
10326|z|1503|0|5000:1||508,747|Muster: Smokingjacke
10360|s|1503|0|5000:1||741|Schwarze Königsnatter
10361|s|1503|0|5000:1||741|Braune Natter
10392|s|1503|0|5000:1||741|Purpurrote Natter
10393|s|1503|0|5000:1||740|Kakerlake
10394|s|1503|0|5000:1||739|Präriehundepfeife
10602|z|1503|0|3000:1||746,756|Bauplan: Tödliches Zielfernrohr
10607|z|1503|0|3600:1||745|Bauplan: Tiefentaucherhelm
10609|z|1503|0|4000:1||206|Bauplan: Mechanischer Mithrildrachling
10647|h|1503|0|2000:1||96,119,153,201,202,203,204,205,206,278,338,354,492,510,512,591,608,666,678,745,746,756,786,849,993|Ingenieurstinte
10648|h|1503|0|500:1||96,119,153,201,202,203,204,205,206,278,338,354,492,510,512,591,608,666,678,745,746,756,786,849,993|Leeres Pergament
10684|s|1503|0|2000:1||697|Kolossaler Fallschirm
10728|z|1503|0|1500:1||194|Muster: Schwarzes Schwadroneurshemd
10858|z|1503|0|3000:1||134,748,753|Pläne: Robuster Eisenschlägel
10938|h|1503|0|800:1||97,242,317,475,526,585,623,624,883,617,966,971|Geringe Magieessenz
10940|h|1503|0|800:1||97,242,317,475,526,585,623,624,883,966,971|Seltsamer Staub
11020|s|1503|0|10000:1||468,701,751|Immergrünbeutel
11022|s|1503|0|1000:1||468,701,751|Paket mit Tharlendrissamenkörnern
11023|s|1503|0|10000:1||660|Ancona-Huhn
11026|s|1503|0|10000:1||861|Baumfrosch-Kasten
11027|s|1503|0|10000:1||861|Waldfrosch-Kasten
11039|z|1503|0|800:1||424,807|Formel: Umhang - Schwache Beweglichkeit
11101|z|1503|0|2500:1||424,807|Formel: Armschiene - Geringe Stärke
11109|e|1503|1|25:1||14|Spezial-Hühnerfutter
11141|s|1503|0|2000:1||698|Köder
11163|z|1503|0|3000:1||179,220|Formel: Armschiene - Geringe Abwehr
11223|z|1503|0|5800:1||50,476|Formel: Armschiene - Abwehr
11284|m|1503|40|1000:200||26,55,71,79,128,158,185,210,212,213,219,234,247,256,301,308,320,369,444,485,495,521,541,547,556,570,704,714,716,735,757,759,775,785,797,802,811,827,828,848,875,903,948,949,986,989,994|Genaue Patronen
11285|m|1503|40|1000:200||13,26,28,55,71,80,129,158,185,210,212,213,219,224,234,244,301,320,336,369,444,447,485,495,522,544,547,556,569,646,704,716,735,757,759,760,762,775,797,802,811,827,828,843,848,875,890,903,948,949,986,989|Gezackter Pfeil
11291|g|1503|0|4500:1||97,242,317,475,526,585,623,624,883,12,26,30,55,71,119,121,137,158,179,184,185,195,210,212,213,219,234,254,267,301,320,333,356,369,431,435,437,444,472,488,493,495,532,547,556,586,600,704,716,730,735,775,797,802,806,811,827,828,852,903,908,917,934,948,949,959,971,986,989,1013,1029,1037|Sternenholz
11303|w|13|11|3184:1||56,244,447,522,569,859,976|Feiner Kurzbogen
11304|w|13|14|4861:1||13,126,138,149,348,364,758,759,761|Feiner Langbogen
11305|w|13|30|25814:1||421,544,759,843,859|Handfester Kurzbogen
11306|w|13|27|19467:1||244,447,522,569,859|Stabiler Doppelbogen
11307|w|13|42|67952:1||244,522,569|Massiver Langbogen
11308|w|13|44|78828:1||447,757,804,859|Sylvankurzbogen
11362|b|1503|10|1000:1||13,28,56,73,79,80,126,129,138,149,224,244,289,335,336,348,389,396,421,447,466,520,522,544,569,646,710,757,758,759,760,761,762,768,804,843,890,892,975|Mittlerer Köcher
12162|z|1503|0|3000:1||227,322,606|Pläne: Gehärtetes Eisenkurzschwert
12163|z|1503|0|4400:1||189|Pläne: Mondstahlbreitschwert
12164|z|1503|0|4400:1||52,190|Pläne: Massive Eisenaxt
12226|z|1503|0|25:1||163|Rezept: Knuspriger Fledermausflügel
12227|z|1503|0|1600:1||811|Rezept: Mageres Wolfsteak
12228|z|1503|0|5000:1||26,54,214,220,535,548,810|Rezept: Gerösteter Raptor
12229|z|1503|0|5000:1||707,718,811|Rezept: Scharfe Wolfrippchen
12231|z|1503|0|3000:1||26,54,810|Rezept: Dschungeleintopf
12232|z|1503|0|5000:1||50,535,763,810|Rezept: Aas Surprise
12233|z|1503|0|3000:1||548,719,811|Rezept: Eigenartiger Eintopf
12239|z|1503|0|7000:1||535,548,811|Rezept: Drachenodemchili
12240|z|1503|0|7000:1||719,763,810|Rezept: Schwerer Kodoeintopf
12247|w|1501|27|28372:1||10,367,482|Breitklingenmesser
12248|w|1501|29|32029:1||52,227,540,859|Langdolch der Tollkühnheit
12249|w|71|26|30195:1||10,248,367,479,808|Gnadenlose Axt
12250|w|71|29|40341:1||52,190,537,540,808|Mitternachtsaxt
12251|w|1493|32|53896:1||189,537,859|Großer Stecken
12252|w|1493|34|63095:1||189|Stab des Schutzes
12253|r|400|36|17728:1||723,795|Blitzendroter Umhang
12254|r|400|39|22416:1||723,795,799|Gut eingeölter Umhang
12255|r|400|41|34987:1||49|Bleiche Gamaschen
12256|r|400|44|43828:1||49,448|Aschenstoffgamaschen
12703|z|1503|0|40000:1||791|Muster: Sturmstulpen
12810|h|1503|0|2000:1||859|Verzaubertes Leder
12819|z|1503|0|16000:1||791|Pläne: Verschnörkelte Thoriumhandaxt
12823|z|1503|0|20000:1||791|Pläne: Gewaltige Thoriumstreitaxt
12958|z|1503|0|50000:1||613|Rezept: Arkanit transmutieren
13086|p|1503|60|2000000:1||771|Zügel des Winterspringfrostsäblers
13287|z|1503|0|2500:1||218|Muster: Raptorbalgharnisch
13288|z|1503|0|2500:1||217|Muster: Raptorbalggürtel
13308|z|1503|0|1800:1||203,811|Bauplan: Eisdeflektor
13309|z|1503|0|1000:1||201,666|Bauplan: Liebevoll hergestelltes Schießeisen
13310|z|1503|0|2000:1||204|Bauplan: Genaues Zielfernrohr
13311|z|1503|0|10000:1||205|Bauplan: Mechanischer Drachling
13320|s|1503|0|5000:1||776,777|Arkanbeschleuniger
13321|p|1503|40|200000:1||709|Grüner Roboschreiter
13322|p|1503|40|200000:1||709|Unlackierter Roboschreiter
13331|p|1503|40|200000:1||528|Rotes Skelettpferd
13332|p|1503|40|200000:1||528|Blaues Skelettpferd
13333|p|1503|40|200000:1||528|Braunes Skelettpferd
13334|p|1503|60|2000000:1||528|Grünes Skelettschlachtross
13443|t|1503|41|1600:1||860|Überragender Manatrank
13463|h|1503|0|400:1||859|Traumblatt
13464|h|1503|0|400:1||859|Goldener Sansam
13477|z|1503|0|12000:1||474,523|Rezept: Überragender Manatrank
13478|z|1503|0|13000:1||318,592|Rezept: Elixier der überragenden Verteidigung
13482|z|1503|0|15000:1|529:5|773,774,793|Rezept: Luft zu Feuer transmutieren
13485|z|1503|0|15000:1||791|Rezept: Wasser zu Luft transmutieren
13501|z|1503|0|30000:1||791|Rezept: Erheblicher Manatrank
13724|e|1503|45|6000:5|529:4|773,774,793|Angereicherter Manakeks
13810|e|1503|45|6000:5|529:6|773,774,793|Gesegnete Sonnenfrucht
13813|e|1503|45|6000:5|529:6|773,774,793|Gesegneter Sonnenfruchtsaft
13895|r|1503|0|506622:1||454|Formeller Dangui
13896|r|1503|0|55103:1||81,454,633|Dunkelgrüner Hochzeitshanbok
13897|r|1503|0|2976:1||81,454,633|Weißer traditioneller Hanbok
13898|r|1503|0|288699:1||81,454,633|Königlicher Dangui
13899|r|1503|0|17641:1||454|Roter traditioneller Hanbok
13900|r|1503|0|137214:1||454|Grüner Hochzeitshanbok
13939|z|1503|0|16000:1||715|Rezept: Tüpfelgelbschwanz
13940|z|1503|0|16000:1||195|Rezept: Gekochter glänzender Machtfisch
13941|z|1503|0|16000:1||195|Rezept: Rotkiemenfilet
13942|z|1503|0|16000:1||715|Rezept: Gegrillter Kalmar
13943|z|1503|0|16000:1||195|Rezept: Scharfer geräucherter Barsch
13945|z|1503|0|20000:1||715|Rezept: Nachtflossensuppe
13946|z|1503|0|20000:1||715|Rezept: Gedünsteter Sonnenschuppenlachs
13947|z|1503|0|20000:1||707,718|Rezept: Hummereintopf
13948|z|1503|0|20000:1||707,718|Rezept: Machtfischsteak
13949|z|1503|0|20000:1||707,718|Rezept: Gebackener Lachs
14256|h|1503|0|8000:1||885|Teufelsstoff
14341|h|1503|0|5000:1||50,54,72,110,123,135,142,183,196,197,198,199,207,208,209,214,217,218,220,230,240,272,276,328,329,330,345,411,424,425,427,442,459,473,476,501,508,513,529,548,574,582,588,610,625,630,644,651,661,662,663,664,667,699,700,702,707,718,724,736,747,750,790,795,798,803,810,821,822,823,824,825,826,874,878,921,926,928,936,995|Runenfaden
14468|z|1503|0|12000:1||790|Muster: Runenstofftasche
14469|z|1503|0|12000:1||702|Muster: Runenstoffrobe
14472|z|1503|0|12000:1||702|Muster: Runenstoffumhang
14481|z|1503|0|16000:1||790|Muster: Runenstoffhandschuhe
14483|z|1503|0|16000:1||798|Muster: Teufelsstoffhose
14488|z|1503|0|20000:1||702|Muster: Runenstoffstiefel
14526|z|1503|0|20000:1||790|Muster: Mondstoff
14627|z|1503|0|800:1||196|Muster: Hellgelbes Hemd
14630|z|1503|0|1000:1||198|Muster: Verzaubererkutte
14634|z|1503|0|2500:1||187|Rezept: Frostöl
14635|z|1503|0|3000:1||209|Muster: Edelsteinbesetzter Ledergürtel
14639|z|1503|0|1500:1||201,202,354|Bauplan: Schwacher Rekombobulator
15196|s|1503|0|10000:1|R|815|Wams des Gefreiten
15197|s|1503|0|10000:1|R|814|Wams des Spähers
15200|r|1503|30|20000:1|R|814|Abzeichen des Schlachtrufers
15277|p|1503|40|200000:1||406|Grauer Kodo
15290|p|1503|40|200000:1||406|Brauner Kodo
15326|w|13|35|24811:1||515,903,948,949,986,989|Gleißende Wurfaxt
15327|w|13|35|24811:1||903,948,949,986,989|Tückischer Wurfdolch
15724|z|1503|0|12000:1||824|Muster: Schwere Skorpidarmschienen
15725|z|1503|0|12000:1||822,823|Muster: Tückische Lederstulpen
15726|z|1503|0|12000:1||795|Muster: Grüne Drachenschuppenbrustplatte
15729|z|1503|0|12000:1||825|Muster: Schimärenhandschuhe
15734|z|1503|0|14000:1||699,700|Muster: Lebendige Schultern
15735|z|1503|0|14000:1||826|Muster: Eisenfederschultern
15740|z|1503|0|16000:1||790|Muster: Frostsäblerstiefel
15741|z|1503|0|16000:1||822,823|Muster: Sturmschleierhose
15751|z|1503|0|20000:1||825|Muster: Blaue Drachenschuppenbrustplatte
15756|z|1503|0|22000:1||821|Muster: Runenverziertes Lederstirnband
15758|z|1503|0|22000:1||827|Muster: Teufelssaurierstulpen
15762|z|1503|0|25000:1||824|Muster: Schwerer Skorpidhelm
15807|w|13|3|294:1||73,520,710|Leichte Armbrust
15808|w|13|16|3640:1||73,520,710|Feine leichte Armbrust
15809|w|13|29|14691:1||73,520,710|Schwere Armbrust
15810|w|1031|20|10145:1||74,519|Kurzer Speer
15811|w|1031|30|27132:1||74,519|Schwerer Speer
15902|s|1503|0|80000:1||812|Ein Krabbelsack
15903|w|1101|20|8117:1||326,466,687,710|Rechtshändige Klaue
15904|w|1101|30|21708:1||326,466,687,710|Rechtshändige Klingen
15905|w|1101|10|2130:1||326,466,687,710|Rechtshändiger Messingschlagring
15906|w|1101|10|2138:1||326,466,687,710|Linkshändiger Messingschlagring
15907|w|1101|20|8237:1||326,466,687,710|Linkshändige Klaue
15909|w|1101|30|22107:1||326,466,710|Linkshändige Klingen
16041|z|1503|0|12000:1||591|Bauplan: Thoriumgranate
16042|z|1503|0|12000:1||591|Bauplan: Thoriumapparat
16046|z|1503|0|16000:1||786,993|Bauplan: Meisterliche Zielattrappe
16047|z|1503|0|16000:1||786,993|Bauplan: Thoriumröhre
16050|z|1503|0|20000:1||786|Bauplan: Empfindlicher Arkanitwandler
16059|s|1503|0|400:1||58,75,305,346,380,404,455,498,561,731|Gewöhnliches braunes Hemd
16060|s|1503|0|400:1||58,75,305,346,380,404,455,498,561,731|Gewöhnliches weißes Hemd
16072|z|1503|0|10000:1||425,806|Expertenkochbuch
16083|z|1503|20|10000:1||193|Expertenangeln - Der Barsch und du
16084|z|1503|0|10000:1||211,842|Erste Hilfe für Experten - Verbinden, aber richtig
16110|z|1503|0|12000:1||210,212,788|Rezept: Monsteromelett
16111|z|1503|0|12000:1||50,55,490|Rezept: Gewürzter Chilikrebs
16112|z|1503|0|2200:1||211,842|Handbuch: Schwerer Seidenverband
16113|z|1503|0|5000:1||211,842|Handbuch: Magiestoffverband
16166|e|1503|1|25:5||172,430,441,451,461,464,489,647,703,796,801|Bohnensuppe
16167|e|1503|5|125:5||172,430,441,451,461,464,489,647,703,796,801|Versifarben-Leckerei
16168|e|1503|35|2000:5||172,430,441,451,461,464,489,647,703,796,801|Himmlischer Pfirsich
16169|e|1503|25|1000:5||172,430,441,451,461,464,489,647,703,796,801|Wilder Reiskuchen
16170|e|1503|15|500:5||172,430,441,451,461,464,489,647,703,796,801|Gedünsteter Mandu
16171|e|1503|45|4000:5||172,430,461,464,703|Shinsollo
16217|z|1503|0|12000:1||476,501|Formel: Schild - Große Ausdauer
16221|z|1503|0|16000:1||790|Formel: Brust - Erhebliche Ausdauer
16224|z|1503|0|20000:1||798|Formel: Umhang - Überragende Verteidigung
16243|z|1503|0|22000:1||798|Formel: Runenverzierte Arkanitrute
16302|z|256|8|100:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerblitzes (Rang 2)
16316|z|256|18|1500:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerblitzes (Rang 3)
16317|z|256|28|5000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerblitzes (Rang 4)
16318|z|256|38|10000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerblitzes (Rang 5)
16319|z|256|48|14000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerblitzes (Rang 6)
16320|z|256|58|24000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerblitzes (Rang 7)
16321|z|256|4|100:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Blutpakts (Rang 1)
16322|z|256|14|900:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Blutpakts (Rang 2)
16323|z|256|26|4000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Blutpakts (Rang 3)
16324|z|256|38|10000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Blutpakts (Rang 4)
16325|z|256|50|15000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Blutpakts (Rang 5)
16326|z|256|14|900:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerschilds (Rang 1)
16327|z|256|24|3000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerschilds (Rang 2)
16328|z|256|34|8000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerschilds (Rang 3)
16329|z|256|44|12000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerschilds (Rang 4)
16330|z|256|54|20000:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant des Feuerschilds (Rang 5)
16331|z|256|12|600:1||609,619,620,621,628,645,652,654,655,656,657,813,816|Zauberfoliant der Phasenverschiebung
16335|r|1503|58|40000:1|R|814|Abzeichen des Schlachtrufers
16341|r|400|45|21425:1|R|814|Umhang des Waffenträgers
16342|r|400|58|44154:1|R|815|Cape des Landsknechts
16346|z|256|20|2000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Qual (Rang 2)
16347|z|256|30|6000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Qual (Rang 3)
16348|z|256|40|11000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Qual (Rang 4)
16349|z|256|50|15000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Qual (Rang 5)
16350|z|256|60|26000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Qual (Rang 6)
16351|z|256|16|1200:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Opferung (Rang 1)
16352|z|256|24|3000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Opferung (Rang 2)
16353|z|256|32|7000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Opferung (Rang 3)
16354|z|256|40|11000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Opferung (Rang 4)
16355|z|256|48|14000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Opferung (Rang 5)
16356|z|256|56|22000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant der Opferung (Rang 6)
16357|z|256|18|1500:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Schattenverzehrens (Rang 1)
16358|z|256|26|4000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Schattenverzehrens (Rang 2)
16359|z|256|34|8000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Schattenverzehrens (Rang 3)
16360|z|256|42|11000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Schattenverzehrens (Rang 4)
16361|z|256|50|15000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Schattenverzehrens (Rang 5)
16362|z|256|58|24000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Schattenverzehrens (Rang 6)
16363|z|256|24|3000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Leidens (Rang 1)
16364|z|256|36|9000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Leidens (Rang 2)
16365|z|256|48|14000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Leidens (Rang 3)
16366|z|256|60|26000:1||609,620,621,628,645,652,655,657,816|Zauberfoliant des Leidens (Rang 4)
16368|z|256|28|5000:1||609,621,628,657,816|Zauberfoliant der Schmerzenspeitsche (Rang 2)
16371|z|256|36|9000:1||609,621,628,657,816|Zauberfoliant der Schmerzenspeitsche (Rang 3)
16372|z|256|44|12000:1||609,621,628,657,816|Zauberfoliant der Schmerzenspeitsche (Rang 4)
16373|z|256|52|18000:1||609,621,628,654,657,816|Zauberfoliant der Schmerzenspeitsche (Rang 5)
16374|z|256|60|26000:1||609,621,628,655,657,816|Zauberfoliant der Schmerzenspeitsche (Rang 6)
16375|z|256|22|2500:1||609,621,628,657,816|Zauberfoliant des besänftigenden Kusses (Rang 1)
16376|z|256|34|8000:1||609,621,628,656,657,816|Zauberfoliant des besänftigenden Kusses (Rang 2)
16377|z|256|46|13000:1||609,621,628,657,816|Zauberfoliant des besänftigenden Kusses (Rang 3)
16378|z|256|58|24000:1||609,621,628,657,816|Zauberfoliant des besänftigenden Kusses (Rang 4)
16379|z|256|26|4000:1||609,621,628,657,816|Zauberfoliant der Verführung
16380|z|256|32|7000:1||609,621,628,657,816|Zauberfoliant der geringen Unsichtbarkeit
16381|z|256|38|10000:1||609,621,628,657,816|Zauberfoliant des Magieverschlingens (Rang 2)
16382|z|256|46|13000:1||657,816|Zauberfoliant des Magieverschlingens (Rang 3)
16383|z|256|54|20000:1||609,621,628,657,816|Zauberfoliant des Magieverschlingens (Rang 4)
16384|z|256|32|7000:1||609,621,628,657,816|Zauberfoliant des besudelten Blutes (Rang 1)
16385|z|256|40|11000:1||609,621,628,657,816|Zauberfoliant des besudelten Blutes (Rang 2)
16386|z|256|48|14000:1||609,621,628,657,816|Zauberfoliant des besudelten Blutes (Rang 3)
16387|z|256|56|22000:1||609,621,628,657,816|Zauberfoliant des besudelten Blutes (Rang 4)
16388|z|256|36|9000:1||609,621,628,657,816|Zauberfoliant der Zaubersperre (Rang 1)
16389|z|256|52|18000:1||609,621,628,657,816|Zauberfoliant der Zaubersperre (Rang 2)
16390|z|256|42|11000:1||609,621,628,657,816|Zauberfoliant der Paranoia
16486|r|400|58|28477:1|R|814|Seidenmanschetten des Rottenmeisters
16497|r|8|58|34402:1|R|814|Lederarmschützer des Rottenmeisters
16532|r|68|58|44802:1|R|814|Panzerhandgelenksschutz des Rottenmeisters
16583|g|1503|0|10000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Dämonenstatuette
16763|s|1503|0|||818|Warsongläufer-Update
16764|s|1503|0|||817|Warsongspäher-Update
16765|s|1503|0|||819|Warsongvorhut-Update
16767|z|1503|0|3000:1||716,948|Rezept: Undermine-Muschelsuppe
17020|g|1503|0|1000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Arkanes Pulver
17021|g|1503|0|700:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Wilde Beeren
17026|g|1503|0|1000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Wilder Dornwurz
17028|g|1503|0|700:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Heilige Kerze
17029|g|1503|0|1000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Hochheilige Kerze
17030|g|1503|0|2000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Ankh
17031|g|1503|0|1000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Rune der Teleportation
17032|g|1503|0|2000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Rune der Portale
17033|g|1503|0|2000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Symbol der Offenbarung
17034|g|1503|0|200:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Ahornsamenkorn
17035|g|1503|0|400:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Schlingendornsamenkorn
17036|g|1503|0|800:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Eschenholzsamenkorn
17037|g|1503|0|1400:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Hainbuchensamenkorn
17038|g|1503|0|2000:1||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Eisenholzsamenkorn
17062|z|1503|0|2200:1||180,195,294,313,491,506,587,806,829|Rezept: Mithrilkopfforelle
17183|r|67|1|34:1||161,260,285,499|Zerbeulter Rundschild
17184|r|67|1|34:1||51,57,392,484,920|Kleiner Schild
17185|r|67|3|243:1||165,265,291,306,499,1039|Runder Rundschild
17186|r|67|3|243:1||64,157,399,484,559|Kleine Tartsche
17187|r|67|9|1078:1||306,361,457,499,500,560,733|Bebänderter Rundschild
17188|r|67|14|2265:1||31,98,306,353,484,573,733,893|Beringter Rundschild
17189|r|67|29|12043:1||98,101,102,112,116,229,275,449,484,572,573,626,631,713,893,955,987|Metallrundschild
17190|r|67|42|34609:1||45,98,102,112,275,449,484,573,603,626,631,713,783,893|Verschnörkelter Rundschild
17192|r|67|19|4399:1||11,98,102,112,120,275,484,539,573,626,631,646,893|Verstärkte Tartsche
17194|s|1503|0|10:5||833,834,837,838,840|Festtagsgewürze
17195|s|1503|0|10:5||833,838,840|Unechter Mistelzweig
17196|s|1503|1|50:1||833,834,837,838,840|Festtagsgeister
17200|z|1503|0|25:1||833,834,837,838,840|Rezept: Lebkuchen
17201|z|1503|0|240:1||833,834,837,838,840|Rezept: Eierflip
17202|s|1503|0|10:5||833,834,837,838,840|Schneeball
17303|s|1503|0|10:1||833,834,837,838,840|Geschenkpapier mit blauem Band
17304|s|1503|0|10:1||833,834,837,838,840|Geschenkpapier mit grünem Band
17307|s|1503|0|10:1||833,834,837,838,840|Geschenkpapier mit lila Band
17344|e|1503|1|25:5||833,834,837,838,840|Bonbonstange
17348|t|1503|45|1000:1||830,831,855,856,1001|Erhebliches Heilgebräu
17349|t|1503|35|500:1||830,831,855,856,872,873,1001|Überragendes Heilgebräu
17351|t|1503|45|1000:1||830,831,855,856,1001|Erhebliches Managebräu
17352|t|1503|35|500:1||830,831,855,856,872,873,1001|Überragendes Managebräu
17402|t|1503|0|2000:1||832,835,836,839,841|Altvater Winters Bier
17403|s|1503|0|150:1||832,835,836,839,841|Steamwheedle-Prickelschnaps
17404|e|1503|5|125:5||832,835,836,839,841|Bohnengebräu
17405|e|1503|25|1000:5||832,835,836,839,841|Grüner Gartentee
17406|e|1503|5|125:5||832,835,836,839,841|Festtagskäserad
17407|e|1503|25|1000:5||832,835,836,839,841|Graccus hausgemachte Fleischpastete
17408|e|1503|35|2000:5||832,835,836,839,841|Brachländer Würstchen
18046|z|1503|0|12000:1||530,693,712,947|Rezept: Zartes Wolfsteak
18160|z|1503|0|200:1||679|Rezept: Disteltee
18169|s|1503|0|100000:1||773,774,793|Flammenmantel der Dämmerung
18170|s|1503|0|100000:1||773,774,793|Frostmantel der Dämmerung
18171|s|1503|0|100000:1||773,774,793|Arkaner Mantel der Dämmerung
18172|s|1503|0|100000:1||773,774,793|Naturmantel der Dämmerung
18173|s|1503|0|100000:1||773,774,793|Schattenmantel der Dämmerung
18182|s|1503|0|400000:1||773,774,793|Chromatischer Mantel der Dämmerung
18239|z|1503|0|3500:1||209|Muster: Schattenhauthandschuhe
18256|h|1503|0|30000:5||35,42,48,50,54,66,72,93,122,178,187,188,214,215,220,232,241,243,318,330,375,411,424,425,426,474,476,501,523,529,548,549,588,592,613,630,651,707,718,721,722,727,728,729,736,750,789,790,798,803,810,821,825,826,860,878,941,967,970|Magieerfüllte Phiole
18288|s|1503|0|1000:1||1004|Molasses Feuerwasser
18427|r|400|30|6611:1|R|814|Umhang des Waffenträgers
18428|r|1503|45|30000:1|R|814|Insignien des Schlachtrufers
18429|r|1|58|29447:1|R|814|Plattenarmschienen des Rottenmeisters
18430|r|1|45|14391:1|R|814|Plattenarmschienen des Rottenmeisters
18432|r|68|45|21742:1|R|814|Panzerhandgelenksschutz des Rottenmeisters
18434|r|1024|58|37468:1|R|814|Drachenlederarmschützer des Rottenmeisters
18435|r|8|45|18311:1|R|814|Lederarmschützer des Rottenmeisters
18436|r|1024|45|17086:1|R|814|Drachenlederarmschützer des Rottenmeisters
18437|r|400|45|13721:1|R|814|Seidenmanschetten des Rottenmeisters
18440|r|400|30|6443:1|R|815|Cape des Landsknechts
18441|r|400|45|20891:1|R|815|Cape des Landsknechts
18442|r|1503|30|20000:1|R|815|Abzeichen des Feldwebels
18443|r|1503|58|40000:1|R|815|Abzeichen des Feldwebels
18444|r|1503|45|30000:1|R|815|Abzeichen des Feldwebels
18445|r|3|58|29021:1|R|815|Plattenhandgelenksschutz des Fähnrichs
18447|r|3|45|14235:1|R|815|Plattenhandgelenksschutz des Fähnrichs
18448|r|4|58|44007:1|R|815|Kettenarmschützer des Fähnrichs
18449|r|4|45|21507:1|R|815|Kettenarmschützer des Fähnrichs
18452|r|8|58|34553:1|R|815|Lederarmsplinte des Fähnrichs
18453|r|8|45|16890:1|R|815|Lederarmsplinte des Fähnrichs
18454|r|1024|58|34815:1|R|815|Drachenlederarmsplinte des Fähnrichs
18455|r|1024|45|17020:1|R|815|Drachenlederarmsplinte des Fähnrichs
18456|r|400|58|28065:1|R|815|Seidenmanschetten des Fähnrichs
18457|r|400|45|13373:1|R|815|Seidenmanschetten des Fähnrichs
18461|r|400|58|42888:1|R|814|Umhang des Waffenträgers
18567|h|1503|0|150000:1||29,150,228,231,236,322,339,487,516,599,606,650,725,726,753,848,851,877,887,918,985|Elementarfluxus
18629|s|1503|0|500000:1||844|Schwarzer Leitstein
18632|e|1503|25|1000:5||846,847,881,882|Moonbrook Tumult-Toffee
18633|e|1503|5|125:5||846,847,881,882|Styleens Sauerlolly
18635|e|1503|35|2000:5||846,847,881,882|Bellaras Nussriegel
18647|z|1503|0|1800:1||338|Bauplan: Rotes Feuerwerk
18648|z|1503|0|1800:1||223,354|Bauplan: Grünes Feuerwerk
18649|z|1503|0|1800:1||85,591|Bauplan: Blaues Feuerwerk
18650|z|1503|0|5000:1||714,994|Bauplan: EZ-Thro-Dynamit II
18651|z|1503|0|12000:1||204|Bauplan: Echtsilberumwandler
18652|z|1503|0|12000:1||786|Bauplan: Gyrofrosteisreflektor
18656|z|1503|0|16000:1||786|Bauplan: Mächtige Zephyriumladung
18662|s|1503|1|20:1||861|Schwerer Lederball
18663|s|1503|0|1500000:1||844|J'eevees Glas
18664|s|1503|0|100:1||815|Eine Abhandlung über die militärischen Ränge
18670|s|1503|0|500000:1||844|Xorothianische Glyphen
18675|s|1503|0|100:1||814|Militärische Ränge der Horde & Allianz
18731|z|1503|0|2000:1||329,574|Muster: Schwerer Lederball
18766|p|1503|60|2000000:1||527|Zügel des schnellen Frostsäblers
18767|p|1503|60|2000000:1||527|Zügel des schnellen Schattensäblers
18772|p|1503|60|2000000:1||709|Schneller grüner Roboschreiter
18773|p|1503|60|2000000:1||709|Schneller weißer Roboschreiter
18774|p|1503|60|2000000:1||709|Schneller gelber Roboschreiter
18776|p|1503|60|2000000:1||22,127,174,538|Schnelles Palomino
18777|p|1503|60|2000000:1||22,127,174,538|Schneller Brauner
18778|p|1503|60|2000000:1||22,127,174,538|Schnelles weißes Ross
18785|p|1503|60|2000000:1||67|Schneller weißer Widder
18786|p|1503|60|2000000:1||67|Schneller brauner Widder
18787|p|1503|60|2000000:1||67|Schneller grauer Widder
18788|p|1503|60|2000000:1||708|Schneller blauer Raptor
18789|p|1503|60|2000000:1||708|Schneller olivfarbener Raptor
18790|p|1503|60|2000000:1||708|Schneller orangener Raptor
18791|p|1503|60|2000000:1||528|Purpurnes Skelettschlachtross
18793|p|1503|60|2000000:1||406|Großer weißer Kodo
18794|p|1503|60|2000000:1||406|Großer brauner Kodo
18795|p|1503|60|2000000:1||406|Großer grauer Kodo
18796|p|1503|60|2000000:1||327|Horn des schnellen braunen Wolfs
18797|p|1503|60|2000000:1||327|Horn des schnellen Waldwolfs
18798|p|1503|60|2000000:1||327|Horn des schnellen Grauwolfs
18802|s|1503|0|60000:3||844|Schattenhafter Trank
18834|r|1|0|15000:1|R|814|Insignien der Horde
18845|r|64|0|15000:1|R|814|Insignien der Horde
18846|r|4|0|15000:1|R|814|Insignien der Horde
18849|r|8|0|15000:1|R|814|Insignien der Horde
18850|r|128|0|15000:1|R|814|Insignien der Horde
18851|r|16|0|15000:1|R|814|Insignien der Horde
18852|r|256|0|15000:1|R|814|Insignien der Horde
18853|r|1024|0|15000:1|R|814|Insignien der Horde
18854|r|1|0|15000:1|R|815|Insignien der Allianz
18856|r|4|0|15000:1|R|815|Insignien der Allianz
18857|r|8|0|15000:1|R|815|Insignien der Allianz
18858|r|256|0|15000:1|R|815|Insignien der Allianz
18859|r|128|0|15000:1|R|815|Insignien der Allianz
18862|r|16|0|15000:1|R|815|Insignien der Allianz
18863|r|1024|0|15000:1|R|815|Insignien der Allianz
18864|r|2|0|15000:1|R|815|Insignien der Allianz
18902|p|1503|60|2000000:1||527|Zügel des schnellen Sturmsäblers
18949|z|1503|0|2000:1||473,513|Muster: Barbarische Armschienen
19027|z|1503|0|5000:1||849|Bauplan: Schlangenexplosionsfeuerwerk
19029|p|1503|60|2000000:1||831|Horn des Frostwolfheulers
19030|p|1503|60|2000000:1||830|Streitwidder der Stormpike
19031|s|1503|0|10000:1||831|Wappenrock der Frostwolf
19032|s|1503|0|10000:1||830|Wappenrock der Stormpike
19045|s|1503|0|50000:1||830|Schlachtstandarte der Stormpike
19046|s|1503|0|50000:1||831|Schlachtstandarte der Frostwolf
19060|e|1503|45|2000:5||855,856|Angereicherte Ration der Warsongschlucht
19061|e|1503|35|1500:5||855,856|Eiserne Ration der Warsongschlucht
19062|e|1503|25|1000:5||855,856|Feldration der Warsongschlucht
19066|t|1503|45|2000:5||855,856|Runenstoffverband der Warsongschlucht
19067|t|1503|35|1500:5||855,856|Magiestoffverband der Warsongschlucht
19068|t|1503|25|1000:5||855,856|Seidenverband der Warsongschlucht
19083|r|400|55|75224:1||831|Legionärsumhang der Frostwolf
19084|r|400|55|75500:1||830|Umhang des Stormpike-Soldaten
19085|r|400|55|75776:1||831|Mentorenumhang der Frostwolf
19086|r|400|55|76045:1||830|Umhang des Stormpike-Weisen
19087|r|3|55|50881:1||831|Plattengürtel der Frostwolf
19088|r|68|55|76597:1||831|Panzergürtel der Frostwolf
19089|r|1032|55|59304:1||831|Ledergürtel der Frostwolf
19090|r|400|55|51428:1||831|Stoffgürtel der Frostwolf
19091|r|3|55|47443:1||830|Plattengurt der Stormpike
19092|r|68|55|71165:1||830|Panzergurt der Stormpike
19093|r|1032|55|59304:1||830|Ledergurt der Stormpike
19094|r|400|55|47443:1||830|Stoffgurt der Stormpike
19095|r|1503|55|71648:1||831|Legionärsanhänger der Frostwolf
19096|r|1503|55|71648:1||831|Mentorenanhänger der Frostwolf
19097|r|1503|55|71648:1||830|Anhänger des Stormpike-Soldaten
19098|r|1503|55|71648:1||830|Anhänger des Stormpike-Weisen
19099|w|1501|60|315329:1||831|Gletscherklinge
19100|w|1501|60|316503:1||830|Aufgeladener Dolch
19101|w|1493|60|397057:1||831|Blendstab
19102|w|1493|60|398525:1||830|Knisterstab
19103|w|79|60|319995:1||831|Frostschneide
19104|w|1115|60|321137:1||830|Sturmschlaghammer
19203|z|1503|0|22000:1|529:5|773,774,793|Pläne: Gurt der Dämmerung
19205|z|1503|0|40000:1|529:6|773,774,793|Pläne: Handschuhe der Dämmerung
19216|z|1503|0|22000:1|529:5|773,774,793|Muster: Argentumstiefel
19217|z|1503|0|40000:1|529:6|773,774,793|Muster: Argentumschultern
19221|s|1503|0|50:1||857|Dunkelmond-Spezialmischung
19222|s|1503|0|10:1||177,857,1004|Billiges Bier
19223|e|1503|1|25:5||858|Dunkelmond-Zipferl
19224|e|1503|25|1000:5||858|Würzige Hähnchenschlegel
19225|e|1503|45|4000:5||858|Frittierter Schokoriegel
19299|e|1503|15|500:5||857|Prickelndes Marktgetränk
19300|e|1503|35|2000:5||857|Winterspring-Flaschenwasser
19301|e|1503|51|7000:5||830,831|Alterac Manakeks
19302|r|1503|50|50000:1||859|Dunkelmond-Ring
19303|r|1503|50|50000:1||859|Dunkelmond-Halskette
19304|e|1503|5|125:5||858|Gewürztes Rinderstockfleisch
19305|e|1503|15|500:5||858|Gepökelter Kodofuß
19306|e|1503|35|2000:5||858|Knusperfrosch
19307|t|1503|0|8000:20||830,831|Alterac Schwerer Runenstoffverband
19308|r|1503|60|500000:1||830,831|Foliant der arkanen Beherrschung
19309|r|1503|60|500000:1||830,831|Foliant der Schattengewalt
19310|r|1503|60|500000:1||830,831|Foliant des Eislords
19311|r|1503|60|500000:1||830,831|Foliant der feurigen Arkane
19312|r|1503|60|500000:1||830,831|Kranz des Lebensspenders
19315|r|1503|60|500000:1||830,831|Therazanes Berührung
19316|m|1503|51|6000:200||830,831|Eisgewirkter Pfeil
19317|m|1503|51|6000:200||830,831|Eisgewirkte Kugel
19318|e|1503|55|5000:5||830,831|Abgefülltes Alteracquellwasser
19319|b|1503|55|350000:1||830,831|Köcher aus Harpienhaut
19320|b|1503|55|350000:1||830,831|Schultergürtel aus Gnollhaut
19321|r|67|60|795297:1||830,831|Das unbewegliche Objekt
19323|w|1091|60|1564900:1||830,831|Die unaufhaltbare Macht
19324|w|1501|60|1256618:1||830,831|Der Geistesbrecher
19325|r|1503|60|755555:1||830,831|Don Julios Band
19328|z|1503|0|22000:1|529:5|773,774,793|Muster: Stiefel der Dämmerung
19329|z|1503|0|40000:1|529:6|773,774,793|Muster: Goldener Mantel der Dämmerung
19442|z|1503|0|100000:1|529:5|773,774,793|Formel: Mächtiges Gegengift
19446|z|1503|0|30000:1|529:5|773,774,793|Formel: Armschiene - Manaregeneration
19447|z|1503|0|60000:1|529:6|773,774,793|Formel: Armschiene - Heilung
19483|s|1503|0|||831|Schrittweise zum Sieg
19484|s|1503|0|||830|Frostwölfe abserviert
19505|s|1503|0|50000:1||856|Wappenrock der Warsong
19506|s|1503|0|50000:1||855|Wappenrock der Silverwing
19510|r|1503|58|75000:1||856|Band des Legionärs
19511|r|1503|48|60000:1||856|Band des Legionärs
19512|r|1503|38|45000:1||856|Band des Legionärs
19513|r|1503|28|20000:1||856|Band des Legionärs
19514|r|1503|58|75000:1||855|Band des Beschützers
19515|r|1503|38|45000:1||855|Band des Beschützers
19516|r|1503|48|60000:1||855|Band des Beschützers
19517|r|1503|28|20000:1||855|Band des Beschützers
19518|r|1503|58|75000:1||856|Ring des Beraters
19519|r|1503|48|60000:1||856|Ring des Beraters
19520|r|1503|38|45000:1||856|Ring des Beraters
19521|r|1503|28|20000:1||856|Ring des Beraters
19522|r|1503|58|75000:1||855|Ring des Wissenshüters
19523|r|1503|48|60000:1||855|Ring des Wissenshüters
19524|r|1503|38|45000:1||855|Ring des Wissenshüters
19525|r|1503|28|20000:1||855|Ring des Wissenshüters
19526|r|400|58|90580:1||856|Umhang des Feldheilers
19527|r|400|48|48159:1||856|Umhang des Feldheilers
19528|r|400|38|23904:1||856|Umhang des Feldheilers
19529|r|400|28|10613:1||856|Umhang des Feldheilers
19530|r|400|58|85492:1||855|Cape des Verwalters
19531|r|400|48|50242:1||855|Cape des Verwalters
19532|r|400|38|24934:1||855|Cape des Verwalters
19533|r|400|28|10772:1||855|Cape des Verwalters
19534|r|1503|58|75000:1||856|Medaillon des Spähers
19535|r|1503|48|60000:1||856|Medaillon des Spähers
19536|r|1503|38|45000:1||856|Medaillon des Spähers
19537|r|1503|28|20000:1||856|Medaillon des Spähers
19538|r|1503|58|75000:1||855|Medallion der Schildwache
19539|r|1503|48|60000:1||855|Medallion der Schildwache
19540|r|1503|38|45000:1||855|Medallion der Schildwache
19541|r|1503|28|20000:1||855|Medallion der Schildwache
19542|w|1501|58|297673:1||856|Klinge des Spähers
19543|w|1501|48|174910:1||856|Klinge des Spähers
19544|w|1501|38|86791:1||856|Klinge des Spähers
19545|w|1501|28|34845:1||856|Klinge des Spähers
19546|w|1501|58|280715:1||855|Klinge der Schildwache
19547|w|1501|48|164981:1||855|Klinge der Schildwache
19548|w|1501|38|81882:1||855|Klinge der Schildwache
19549|w|1501|28|35372:1||855|Klinge der Schildwache
19550|w|399|58|274611:1||856|Schwert des Legionärs
19551|w|399|48|160783:1||856|Schwert des Legionärs
19552|w|399|38|79498:1||856|Schwert des Legionärs
19553|w|399|28|34217:1||856|Schwert des Legionärs
19554|w|399|58|274611:1||855|Schwert des Beschützers
19555|w|399|48|160783:1||855|Schwert des Beschützers
19556|w|399|38|79498:1||855|Schwert des Beschützers
19557|w|399|28|36427:1||855|Schwert des Beschützers
19558|w|13|58|220059:1||856|Bogen der Vorhut
19559|w|13|48|120587:1||856|Bogen der Vorhut
19560|w|13|38|59624:1||856|Bogen der Vorhut
19561|w|13|28|25663:1||856|Bogen der Vorhut
19562|w|13|58|205958:1||855|Bogen des Kundschafters
19563|w|13|48|120587:1||855|Bogen des Kundschafters
19564|w|13|38|59624:1||855|Bogen des Kundschafters
19565|w|13|28|25663:1||855|Bogen des Kundschafters
19566|w|1493|58|350857:1||856|Knorriger Stab des Beraters
19567|w|1493|48|200979:1||856|Knorriger Stab des Beraters
19568|w|1493|38|99373:1||856|Knorriger Stab des Beraters
19569|w|1493|28|42771:1||856|Knorriger Stab des Beraters
19570|w|1493|58|356148:1||855|Stab des Wissenshüters
19571|w|1493|48|209282:1||855|Stab des Wissenshüters
19572|w|1493|38|103864:1||855|Stab des Wissenshüters
19573|w|1493|28|44870:1||855|Stab des Wissenshüters
19578|r|3|60|88497:1||855,856|Berserkerarmschienen
19580|r|3|50|48175:1||855,856|Berserkerarmschienen
19581|r|3|40|24727:1||855,856|Berserkerarmschienen
19582|r|68|60|121103:1||855,856|Handgelenksschutz des Windsprechers
19583|r|68|50|72262:1||855,856|Handgelenksschutz des Windsprechers
19584|r|68|40|37090:1||855,856|Handgelenksschutz des Windsprechers
19587|r|1032|60|100919:1||855,856|Armschienen des Waldpirschers
19589|r|1032|50|60218:1||855,856|Armschienen des Waldpirschers
19590|r|1032|40|30909:1||855,856|Armschienen des Waldpirschers
19595|r|400|60|87549:1||855,856|Handgelenksschoner des Dryaden
19596|r|400|50|52427:1||855,856|Handgelenksschoner des Dryaden
19597|r|400|40|27006:1||855,856|Handgelenksschoner des Dryaden
19764|z|1503|0|50000:1|270:6|862|Muster: Blutrebenweste
19765|z|1503|0|50000:1|270:5|862|Muster: Blutrebengamaschen
19766|z|1503|0|50000:1|270:4|862|Muster: Blutrebenstiefel
19769|z|1503|0|50000:1|270:6|862|Muster: Urzeitliches Fledermaushautwams
19770|z|1503|0|50000:1|270:5|862|Muster: Urzeitliche Fledermaushauthandschuhe
19771|z|1503|0|50000:1|270:4|862|Muster: Urzeitliche Fledermaushautarmschienen
19772|z|1503|0|50000:1|270:6|862|Muster: Bluttigerbrustplatte
19773|z|1503|0|50000:1|270:5|862|Muster: Bluttigerschultern
19776|z|1503|0|50000:1|270:6|862|Muster: Blutseelenbrustplatte
19777|z|1503|0|50000:1|270:5|862|Muster: Blutseelenschultern
19778|z|1503|0|50000:1|270:4|862|Muster: Blutseelenstulpen
19779|z|1503|0|50000:1|270:6|862|Muster: Dunkelseelenbrustplatte
19780|z|1503|0|50000:1|270:5|862|Muster: Dunkelseelengamaschen
19781|z|1503|0|50000:1|270:4|862|Muster: Dunkelseelenschultern
19974|s|1503|0|10000:1||820|Matschstinkerköder
20000|z|1503|0|120000:1|270:5|862|Bauplan: Blutrebenschutzbrille
20001|z|1503|0|50000:1|270:4|862|Bauplan: Blutrebenlinse
20011|z|1503|0|50000:1|270:6|862|Rezept: Magierbluttrank
20012|z|1503|0|50000:1|270:4|862|Rezept: Großer Trank des traumlosen Schlafs
20013|z|1503|0|50000:1|270:7|862|Rezept: Trank der lebhaften Aktion
20014|z|1503|0|50000:1|270:5|862|Rezept: Erheblicher Trollbluttrank
20041|r|3|58|56764:1|509:5|873|Plattengurt des Highlanders
20042|r|3|58|56972:1|509:5|873|Lamellengurt des Highlanders
20043|r|68|58|88066:1|509:5|873|Kettengurt des Highlanders
20044|r|68|58|88386:1|509:5|873|Panzergurt des Highlanders
20045|r|1032|58|73921:1|509:5|873|Ledergurt des Highlanders
20046|r|1032|58|74180:1|509:5|873|Echsenledergurt des Highlanders
20047|r|400|58|59557:1|509:5|873|Stoffgurt des Highlanders
20048|r|3|58|89656:1|509:6|873|Plattenschienbeinschützer des Highlanders
20049|r|3|58|89975:1|509:6|873|Lamellenschienbeinschützer des Highlanders
20050|r|68|58|136031:1|509:6|873|Kettenschienbeinschützer des Highlanders
20051|r|68|58|136513:1|509:6|873|Panzerschienbeinschützer des Highlanders
20052|r|1032|58|102849:1|509:6|873|Lederstiefel des Highlanders
20053|r|1032|58|103238:1|509:6|873|Echsenlederstiefel des Highlanders
20054|r|400|58|82910:1|509:6|873|Stoffstiefel des Highlanders
20055|r|68|60|184337:1|509:7|873|Kettenschulterstücke des Highlanders
20056|r|68|60|185045:1|509:7|873|Panzerschulterstücke des Highlanders
20057|r|3|60|123274:1|509:7|873|Plattenschiftung des Highlanders
20058|r|3|60|123744:1|509:7|873|Lamellenschiftung des Highlanders
20059|r|1032|60|159473:1|509:7|873|Lederschultern des Highlanders
20060|r|1032|60|160061:1|509:7|873|Echsenlederschultern des Highlanders
20061|r|400|60|128505:1|509:7|873|Schulterklappen des Highlanders
20068|r|400|60|131769:1|510:7|872|Todeswachen-Umhang
20069|w|1493|60|550995:1|509:7|873|Eisenborkenstab
20070|w|1501|60|442362:1|509:7|873|Klaue der Weisheit
20071|r|1503|58|41230:1|509:4|873|Talisman von Arathor
20072|r|1503|58|41230:1|510:4|872|Talisman der Entweihten
20073|r|400|60|121395:1|509:7|873|Umhang der Ehrenwache
20075|z|1503|0|2000:1||535|Rezept: Schwerer Krokiliskeneintopf
20088|r|68|48|52478:1|509:5|873|Kettengurt des Highlanders
20089|r|68|40|26040:1|509:5|873|Kettengurt des Highlanders
20090|r|1100|28|9373:1|509:5|873|Kettengurt des Highlanders
20091|r|68|48|74297:1|509:6|873|Kettenschienbeinschützer des Highlanders
20092|r|68|40|36875:1|509:6|873|Kettenschienbeinschützer des Highlanders
20093|r|1100|28|13217:1|509:6|873|Kettenschienbeinschützer des Highlanders
20094|r|400|48|49873:1|509:6|873|Stoffstiefel des Highlanders
20095|r|400|38|24749:1|509:6|873|Stoffstiefel des Highlanders
20096|r|400|28|10692:1|509:6|873|Stoffstiefel des Highlanders
20097|r|400|48|33619:1|509:5|873|Stoffgurt des Highlanders
20098|r|400|38|16684:1|509:5|873|Stoffgurt des Highlanders
20099|r|400|28|7207:1|509:5|873|Stoffgurt des Highlanders
20100|r|1032|48|63732:1|509:6|873|Echsenlederstiefel des Highlanders
20101|r|1100|38|31628:1|509:6|873|Echsenlederstiefel des Highlanders
20102|r|1100|28|13661:1|509:6|873|Echsenlederstiefel des Highlanders
20103|r|1032|48|42952:1|509:5|873|Echsenledergurt des Highlanders
20104|r|1100|38|21314:1|509:5|873|Echsenledergurt des Highlanders
20105|r|1100|28|9207:1|509:5|873|Echsenledergurt des Highlanders
20106|r|3|48|34732:1|509:5|873|Lamellengurt des Highlanders
20107|r|3|40|16008:1|509:5|873|Lamellengurt des Highlanders
20108|r|3|28|10375:1|509:5|873|Lamellengurt des Highlanders
20109|r|3|48|48938:1|509:6|873|Lamellenschienbeinschützer des Highlanders
20110|r|3|40|24287:1|509:6|873|Lamellenschienbeinschützer des Highlanders
20111|r|3|28|15810:1|509:6|873|Lamellenschienbeinschützer des Highlanders
20112|r|1032|48|61868:1|509:6|873|Lederstiefel des Highlanders
20113|r|1100|38|30705:1|509:6|873|Lederstiefel des Highlanders
20114|r|1100|28|13264:1|509:6|873|Lederstiefel des Highlanders
20115|r|1032|48|41708:1|509:5|873|Ledergurt des Highlanders
20116|r|1100|38|20699:1|509:5|873|Ledergurt des Highlanders
20117|r|1100|28|8941:1|509:5|873|Ledergurt des Highlanders
20118|r|68|48|50606:1|509:5|873|Panzergurt des Highlanders
20119|r|68|40|25114:1|509:5|873|Panzergurt des Highlanders
20120|r|1100|28|9041:1|509:5|873|Panzergurt des Highlanders
20121|r|68|48|77086:1|509:6|873|Panzerschienbeinschützer des Highlanders
20122|r|68|40|38254:1|509:6|873|Panzerschienbeinschützer des Highlanders
20123|r|1100|28|13710:1|509:6|873|Panzerschienbeinschützer des Highlanders
20124|r|3|48|35376:1|509:5|873|Plattengurt des Highlanders
20125|r|3|40|15883:1|509:5|873|Plattengurt des Highlanders
20126|r|3|28|10294:1|509:5|873|Plattengurt des Highlanders
20127|r|3|48|48558:1|509:6|873|Plattenschienbeinschützer des Highlanders
20128|r|3|40|24102:1|509:6|873|Plattenschienbeinschützer des Highlanders
20129|r|3|28|15688:1|509:6|873|Plattenschienbeinschützer des Highlanders
20150|r|68|58|83877:1|510:5|872|Kettengurt der Entweihten
20151|r|68|48|49292:1|510:5|872|Kettengurt der Entweihten
20152|r|1100|28|8774:1|510:5|872|Kettengurt der Entweihten
20153|r|68|40|24557:1|510:5|872|Kettengurt der Entweihten
20154|r|68|58|128288:1|510:6|872|Kettenschienbeinschützer der Entweihten
20155|r|68|48|75386:1|510:6|872|Kettenschienbeinschützer der Entweihten
20156|r|68|40|38412:1|510:6|872|Kettenschienbeinschützer der Entweihten
20157|r|1100|28|13766:1|510:6|872|Kettenschienbeinschützer der Entweihten
20158|r|68|60|196466:1|510:7|872|Kettenschulterstücke der Entweihten
20159|r|400|58|89016:1|510:6|872|Stoffstiefel der Entweihten
20160|r|400|48|52306:1|510:6|872|Stoffstiefel der Entweihten
20161|r|400|38|25955:1|510:6|872|Stoffstiefel der Entweihten
20162|r|400|28|11211:1|510:6|872|Stoffstiefel der Entweihten
20163|r|400|58|60191:1|510:5|872|Stoffgurt der Entweihten
20164|r|400|28|7526:1|510:5|872|Stoffgurt der Entweihten
20165|r|400|48|32116:1|510:5|872|Stoffgurt der Entweihten
20166|r|400|38|15939:1|510:5|872|Stoffgurt der Entweihten
20167|r|1032|58|103637:1|510:6|872|Drachenlederstiefel der Entweihten
20168|r|1100|38|30118:1|510:6|872|Drachenlederstiefel der Entweihten
20169|r|1100|28|13013:1|510:6|872|Drachenlederstiefel der Entweihten
20170|r|1032|48|61374:1|510:6|872|Drachenlederstiefel der Entweihten
20171|r|1032|58|70149:1|510:5|872|Drachenledergurt der Entweihten
20172|r|1100|28|9011:1|510:5|872|Drachenledergurt der Entweihten
20173|r|1100|38|21014:1|510:5|872|Drachenledergurt der Entweihten
20174|r|1032|48|42652:1|510:5|872|Drachenledergurt der Entweihten
20175|r|1032|60|161219:1|510:7|872|Drachenlederschultern der Entweihten
20176|r|400|60|129445:1|510:7|872|Schulterklappen der Entweihten
20186|r|1032|58|103227:1|510:6|872|Lederstiefel der Entweihten
20187|r|1100|38|29999:1|510:6|872|Lederstiefel der Entweihten
20188|r|1100|28|13318:1|510:6|872|Lederstiefel der Entweihten
20189|r|1032|48|62809:1|510:6|872|Lederstiefel der Entweihten
20190|r|1032|58|71783:1|510:5|872|Ledergurt der Entweihten
20191|r|1100|28|8977:1|510:5|872|Ledergurt der Entweihten
20192|r|1100|38|20935:1|510:5|872|Ledergurt der Entweihten
20193|r|1032|48|42492:1|510:5|872|Ledergurt der Entweihten
20194|r|1032|60|160616:1|510:7|872|Lederschultern der Entweihten
20195|r|68|58|87729:1|510:5|872|Panzergurt der Entweihten
20196|r|68|48|51547:1|510:5|872|Panzergurt der Entweihten
20197|r|1100|28|9174:1|510:5|872|Panzergurt der Entweihten
20198|r|68|40|25672:1|510:5|872|Panzergurt der Entweihten
20199|r|68|58|134092:1|510:6|872|Panzerschienbeinschützer der Entweihten
20200|r|68|40|38954:1|510:6|872|Panzerschienbeinschützer der Entweihten
20201|r|1100|28|13960:1|510:6|872|Panzerschienbeinschützer der Entweihten
20202|r|68|48|79348:1|510:6|872|Panzerschienbeinschützer der Entweihten
20203|r|68|60|199928:1|510:7|872|Panzerschulterstücke der Entweihten
20204|r|3|58|56148:1|510:5|872|Plattengurt der Entweihten
20205|r|3|48|32999:1|510:5|872|Plattengurt der Entweihten
20206|r|3|40|16378:1|510:5|872|Plattengurt der Entweihten
20207|r|3|28|10613:1|510:5|872|Plattengurt der Entweihten
20208|r|3|58|85492:1|510:6|872|Plattenschienbeinschützer der Entweihten
20209|r|3|40|24842:1|510:6|872|Plattenschienbeinschützer der Entweihten
20210|r|3|28|16170:1|510:6|872|Plattenschienbeinschützer der Entweihten
20211|r|3|48|50612:1|510:6|872|Plattenschienbeinschützer der Entweihten
20212|r|3|60|127540:1|510:7|872|Plattenschiftung der Entweihten
20214|w|1501|60|428268:1|510:7|872|Gedankenreißer
20220|w|1493|60|504598:1|510:7|872|Eisenborkenstab
20222|e|1503|45|2000:5|510:4|872|Angereicherte Ration der Entweihten
20223|e|1503|25|1000:5|510:4|872|Feldration der Entweihten
20224|e|1503|35|1500:5|510:4|872|Eiserne Ration der Entweihten
20225|e|1503|45|2000:5|509:4|873|Angereicherte Ration des Highlanders
20226|e|1503|25|1000:5|509:4|873|Feldration des Highlanders
20227|e|1503|35|1500:5|509:4|873|Eiserne Ration des Highlanders
20232|t|1503|35|1500:5|510:4|872|Magiestoffverband der Entweihten
20234|t|1503|45|2000:5|510:4|872|Runenstoffverband der Entweihten
20235|t|1503|25|1000:5|510:4|872|Seidenverband der Entweihten
20237|t|1503|35|1500:5|509:4|873|Magiestoffverband des Highlanders
20243|t|1503|45|2000:5|509:4|873|Runenstoffverband des Highlanders
20244|t|1503|25|1000:5|509:4|873|Seidenverband des Highlanders
20387|s|1503|0|1000:1||879|Stinkbomben der Verlassenen
20425|w|1493|18|15211:1||856|Knorriger Stab des Beraters
20426|r|1503|18|20000:1||856|Ring des Beraters
20427|r|400|18|3650:1||856|Umhang des Feldheilers
20428|r|400|18|3650:1||855|Cape des Verwalters
20429|r|1503|18|20000:1||856|Band des Legionärs
20430|w|399|18|12169:1||856|Schwert des Legionärs
20431|r|1503|18|20000:1||855|Ring des Wissenshüters
20434|w|1493|18|15211:1||855|Stab des Wissenshüters
20437|w|13|18|9126:1||856|Bogen der Vorhut
20438|w|13|18|9126:1||855|Bogen des Kundschafters
20439|r|1503|18|20000:1||855|Band des Beschützers
20440|w|399|18|12910:1||855|Schwert des Beschützers
20441|w|1501|18|12169:1||856|Klinge des Spähers
20442|r|1503|18|20000:1||856|Medaillon des Spähers
20443|w|1501|18|13050:1||855|Klinge der Schildwache
20444|r|1503|18|20000:1||855|Medaillon der Schildwache
20557|s|1503|0|3500:5||881,882|Kürbisdrops der Schlotternächte
20576|z|1503|0|1400:1||27|Muster: Schwarzwelpentunika
20732|z|1503|0|100000:1|609:4|883|Formel: Umhang - Großer Feuerwiderstand
20733|z|1503|0|100000:1|609:5|883|Formel: Umhang - Großer Naturwiderstand
20752|z|1503|0|3000:1||97,242,317,475,526,585,623,624,883,971|Formel: Schwaches Manaöl
20753|z|1503|0|4000:1||97,242,317,475,526,585,623,624,883,971|Formel: Geringes Zauberöl
20754|z|1503|0|10000:1||883|Formel: Geringes Manaöl
20755|z|1503|0|20000:1||883|Formel: Zauberöl
20756|z|1503|0|40000:1|270:5|862|Formel: Hervorragendes Zauberöl
20757|z|1503|0|40000:1|270:4|862|Formel: Hervorragendes Manaöl
20758|z|1503|0|500:1||97,242,317,475,526,585,623,624,883,971|Formel: Schwaches Zauberöl
21030|e|1503|35|2000:5||172,430,441,451,461,464,489,647,703,796,801|Darnassischer Kimchikuchen
21031|e|1503|45|4000:5||172,430,441,451,461,464,489,647,703,796,801|Weißkohlkimchi
21033|e|1503|45|4000:5||172,430,441,451,461,464,489,647,703,796,801|Rettichkimchi
21099|z|1503|0|500:1||179,184,195,254,267,333,472,488,493,586,600,730,806,852,908,917,934,959,1013,1029,1037|Rezept: Geräucherter Weisenfisch
21115|r|1503|48|28230:1|510:4|872|Talisman der Entweihten
21116|r|1503|38|15230:1|510:4|872|Talisman der Entweihten
21117|r|1503|48|28230:1|509:4|873|Talisman von Arathor
21118|r|1503|38|15230:1|509:4|873|Talisman von Arathor
21119|r|1503|28|7230:1|509:4|873|Talisman von Arathor
21120|r|1503|28|7230:1|510:4|872|Talisman der Entweihten
21177|g|1503|0|3000:20||42,48,66,70,87,88,114,130,143,211,309,315,321,350,358,370,383,408,433,436,469,502,507,534,563,580,734,842,853,876,885,896,932,1036|Symbol der Könige
21219|z|1503|0|5000:1||179,184,195,254,267,333,472,488,493,586,600,730,806,852,908,917,934,959,1013,1029,1037|Rezept: Weisenfisch Supreme
21358|z|1503|0|12000:1||662,995|Muster: Seelenbeutel
21552|e|1503|35|2000:5||144,146,226,268,294,355,368,465,470,490,491,627,665,672,681,682,705,715,749,788,829,850|Streifengelbschwanz
21557|s|1503|0|25:1||884|Kleine rote Rakete
21558|s|1503|0|25:1||884|Kleine blaue Rakete
21559|s|1503|0|25:1||884|Kleine grüne Rakete
21563|r|1503|60|755555:1||830,831|Don Rodrigos Band
21565|r|1503|40|40000:1||855,856|Rune der Perfektion
21566|r|1503|20|20000:1||855,856|Rune der Perfektion
21567|r|1503|40|40000:1||855,856|Rune der Pflicht
21568|r|1503|20|20000:1||855,856|Rune der Pflicht
21571|s|1503|0|100:1||884|Blaues Raketenbündel
21574|s|1503|0|100:1||884|Grünes Raketenbündel
21576|s|1503|0|100:1||884|Rotes Raketenbündel
21721|s|1503|0|15:1||884|Mondschein
21747|s|1503|0|300:1||884|Festtagsknallfrosch
21815|s|1503|0|10:10||19,63,131,173,181,417,564,616,627,648,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,691,692,693,694,695,696,749,754,755,778,779,780,781,809,850,875,886,888|Zeichen der Liebe
21829|s|1503|0|100:1||19,63,131,173,181,417,564,616,627,648,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,691,692,693,694,695,696,749,754,755,778,779,780,781,809,850,875,886,888|Parfümflakon
21833|s|1503|0|100:1||19,63,131,173,181,417,564,616,627,648,665,668,669,670,671,672,673,674,675,676,677,680,681,682,683,684,685,691,692,693,694,695,696,749,754,755,778,779,780,781,809,850,875,886,888|Duftwasserflakon
21939|s|1503|0|400000:1||885|Teufelselementarer Brennstab
22014|s|1503|0|1333333:1|529:5|773,774,793|Geheiligtes Räuchergefäß
22250|b|1503|0|1000:1||334,375,467,525,549,578,602|Kräuterbeutel
22307|z|1503|0|6000:1||97,242,317,475,526,585,623,624,883,971|Muster: Verzauberter Magiestoffbeutel
22308|z|1503|0|20000:1||883|Muster: Verzauberte Runenstofftasche
22310|z|1503|0|20000:1|609:4|878|Muster: Cenarische Kräutertasche
22312|z|1503|0|50000:1|609:6|878|Muster: Cenarischer Ranzen
22324|e|1503|45|4000:5||781|Winterkimchi
22651|r|3|60|165737:1||856|Plattenbeinschützer der Vorhut
22672|r|3|60|166347:1||855|Plattenbeinschützer der Schildwache
22673|r|68|60|250460:1||856|Kettengamaschen der Vorhut
22676|r|68|60|253253:1||856|Panzergamaschen der Vorhut
22683|z|1503|0|90000:1|609:6|878|Muster: Gaeas Umarmung
22740|r|1032|60|219678:1||856|Lederhose der Vorhut
22741|r|1032|60|220461:1||856|Echsenlederhose der Vorhut
22747|r|400|60|167633:1||856|Seidene Gamaschen der Vorhut
22748|r|68|60|242207:1||855|Kettengamaschen der Schildwache
22749|r|1032|60|211086:1||855|Lederhose der Schildwache
22750|r|1032|60|211869:1||855|Echsenlederhose der Schildwache
22752|r|400|60|170748:1||855|Seidene Gamaschen der Schildwache
22753|r|3|60|171358:1||855|Lamellenbeinschützer der Schildwache
22772|z|1503|0|50000:1|609:4|878|Muster: Sylvanschultern
22773|z|1503|0|50000:1|609:5|878|Muster: Sylvankrone
22774|z|1503|0|50000:1|609:6|878|Muster: Sylvanweste
23160|e|1503|45|4000:5||845,889|Freundschaftsbrot
23161|e|1503|45|4000:5||845,889|Frisch gepresste Limonade
184937|s|1503|0|10000:1||772|Chronostärkungsversetzer
247786|h|1503|0|||97,242,317,475,526,585,623,624,883,966,971|Mote of Magic
248613|e|1503|15|||913|Lightning in a Bottle
248820|h|1503|0|||1000|Tobernit
248822|h|1503|0|||1000|Todeslotus
249399|h|1503|0|||1000|Gekräuselte Flechte
249427|h|1503|0|||1000|Makelloses Leder
249476|z|1503|0|||909,960|Formula: Mystic Mushroom
249477|z|1503|0|||909,960|Formula: Tenets of the Silver Hand
249478|z|1503|0|||909,960|Formula: Polished Driftwood Icon
249479|z|1503|0|||909,960|Formula: Enchant Weapon - Insight
249480|z|1503|0|||909,960|Formula: Enchant Weapon - Recovery
249481|z|1503|0|||909,960|Formula: Enchant Weapon - Revelation
249482|z|1503|0|||909,960|Formula: Glimmering Staff
249483|z|1503|0|||909,960|Formula: Soulstaff
249484|z|1503|0|||909,960|Formula: Orb of Mystic Insight
249485|z|1503|0|||909,960|Formula: Orb of Souls
249493|z|1503|0|||909,960|Formula: Talons of Wrath
249494|z|1503|0|||909,960|Formula: Libram of Invocation
249495|z|1503|0|||909,960|Formula: Totem of Ancestral Protection
249496|z|1503|0|||909,960|Formula: Enchant Necklace - Strength
249502|z|1503|0|||909,960|Formula: Enchant Necklace - Spell Power
249503|z|1503|0|||909,960|Formula: Enchant Necklace - Healing Power
249504|z|1503|0|||909,960|Formula: Enchant Necklace - Agility
249505|z|1503|0|||909,960|Formula: Enchant Necklace - Deflection
249506|z|1503|0|||909,960|Formula: Radiant Staff
249507|z|1503|0|||909,960|Formula: Dreamstaff
249508|z|1503|0|||909,960|Formula: Truesilver Conduit
249509|z|1503|0|||909,960|Formula: Twisting Essence Jar
249510|z|1503|0|||909,960|Formula: Enchant Chest - Absorption
249525|z|1503|0|||909,960|Formula: Enchant 2H Weapon - Mighty Spell Power
249526|z|1503|0|||909,960|Formula: Enchant 2H Weapon - Mighty Healing Power
249529|z|1503|0|||909,960|Formula: Idol of the Dream
249530|z|1503|0|||909,960|Formula: Libram of Holy Alacrity
249532|z|1503|0|||909,960|Formula: Totem of Thunder
249534|z|1503|0|||909,960|Formula: Enchant Gloves - Arcane Power
249535|z|1503|0|||909,960|Formula: Enchant Gloves - Natural Power
249536|z|1503|0|||909,960|Formula: Enchant Gloves - Holy Power
249537|z|1503|0|||909,960|Formula: Brilliant Wand
249538|z|1503|0|||909,960|Formula: Enchant Bracer - Superior Intellect
249539|z|1503|0|||909,960|Formula: Enchant Bracer - Superior Deflection
249885|z|1503|1|||908,959|Recipe: Venomous Smoothie
249886|z|1503|1|||908,959|Recipe: Slimy Smoothie
249887|z|1503|1|||908,959|Recipe: Mrrggl Smrrthle
249888|z|1503|1|||908,959|Recipe: Calcified Smoothie
249889|z|1503|1|||908,959|Recipe: Spicy Smoothie
249890|z|1503|1|||908,959|Recipe: Wicked Smoothie
250364|z|1503|1|||906,957|Recipe: Elixir of Cunning
250365|z|1503|1|||906,957|Recipe: Elixir of the Phalanx
250367|z|1503|1|||906,957|Recipe: Lesser Cleric's Elixir
250369|z|1503|1|||906,957|Recipe: Greater Cleric's Elixir
250371|z|1503|1|||906,957|Recipe: Elixir of Greater Fortitude
250372|z|1503|1|||906,957|Recipe: Elixir of Wicked Regeneration
250373|z|1503|1|||906,957|Recipe: Elixir of the Owl
250374|z|1503|1|||906,957|Recipe: Elixir of Sages
250376|z|1503|1|||906,957|Recipe: Lesser Mageblood Elixir
250377|z|1503|1|||906,957|Recipe: Greater Mageblood Elixir
250378|z|1503|1|||906,957|Recipe: Lesser Arcane Elixir
250379|z|1503|1|||906,957|Recipe: Elixir of Nature Power
250381|z|1503|1|||906,957|Recipe: Elixir of Lesser Spirit
250383|z|1503|1|||906,957|Recipe: Elixir of Greater Spirit
250384|z|1503|1|||906,957|Recipe: Elixir of the Whale
250386|z|1503|1|||906,957|Recipe: Elixir of Ferocity
250387|z|1503|1|||906,957|Recipe: Elixir of the Grizzly
250388|z|1503|1|||906,957|Recipe: Elixir of Lesser Intellect
250978|z|1503|1|||906,957|Recipe: Spellblasting Potion
250981|z|1503|1|||906,957|Recipe: Major Spellblasting Potion
250984|z|1503|1|||906,957|Recipe: Frenzy Potion
250987|z|1503|1|||906,957|Recipe: Major Frenzy Potion
250990|z|1503|1|||906,957|Recipe: Mender's Potion
250993|z|1503|1|||906,957|Recipe: Major Mender's Potion
250994|z|1503|1|||906,957|Recipe: Potion of Venomous Blood
250995|z|1503|1|||906,957|Recipe: Caustic Smog Potion
250997|z|1503|1|||906,957|Recipe: Dragonfire Potion
250998|z|1503|1|||906,957|Recipe: Potion of Elemental Purging
251355|z|1503|0|||907,958|Plans: Veteran's Boots
251356|z|1503|0|||907,958|Plans: Guard's Boots
251357|z|1503|0|||907,958|Plans: Protector's Boots
251358|z|1503|0|||907,958|Plans: Acolyte's Boots
251359|z|1503|0|||907,958|Plans: Crusader's Boots
251360|z|1503|0|||907,958|Pläne: Handschuhe des Veteranen
251361|z|1503|0|||907,958|Pläne: Handschuhe des Gardisten
251362|z|1503|0|||907,958|Plans: Protector's Gloves
251363|z|1503|0|||907,958|Plans: Acolyte's Gloves
251364|z|1503|0|||907,958|Plans: Crusader's Gloves
251365|z|1503|0|||907,958|Plans: Veteran's Chain Belt
251366|z|1503|0|||907,958|Plans: Guard's Chain Belt
251367|z|1503|0|||907,958|Plans: Protector's Chain Belt
251368|z|1503|0|||907,958|Plans: Acolyte's Chain Belt
251369|z|1503|0|||907,958|Plans: Crusader's Chain Belt
251370|z|1503|0|||907,958|Plans: Veteran's Silvered Chain Shirt
251371|z|1503|0|||907,958|Plans: Guard's Silvered Chain Shirt
251372|z|1503|0|||907,958|Plans: Protector's Silvered Chain Shirt
251373|z|1503|0|||907,958|Plans: Acolyte's Silvered Chain Shirt
251374|z|1503|0|||907,958|Plans: Crusader's Silvered Chain Shirt
251375|z|1503|0|||907,958|Plans: Veteran's Silvered Chain Leggings
251376|z|1503|0|||907,958|Plans: Guard's Silvered Chain Leggings
251377|z|1503|0|||907,958|Plans: Protector's Silvered Chain Leggings
251378|z|1503|0|||907,958|Plans: Acolyte's Silvered Chain Leggings
251379|z|1503|0|||907,958|Pläne: Versilberte Kettengamaschen des Kreuzfahrers
251380|z|1503|0|||907,958|Plans: Veteran's Silvered Chain Helm
251381|z|1503|0|||907,958|Pläne: Versilberter Kettenhelm des Gardisten
251382|z|1503|0|||907,958|Pläne: Versilberter Kettenhelm des Beschützers
251383|z|1503|0|||907,958|Plans: Acolyte's Silvered Chain Helm
251384|z|1503|0|||907,958|Plans: Crusader's Silvered Chain Helm
251413|z|1503|0|||907,958|Plans: Officer's Sabatons
251414|z|1503|0|||907,958|Plans: Sentinel's Sabatons
251415|z|1503|0|||907,958|Plans: Warder's Sabatons
251416|z|1503|0|||907,958|Plans: Prefect's Sabatons
251417|z|1503|0|||907,958|Plans: Justicar's Sabatons
251418|z|1503|0|||907,958|Plans: Officer's Gauntlet
251419|z|1503|0|||907,958|Plans: Sentinel's Gauntlet
251420|z|1503|0|||907,958|Plans: Warder's Gauntlet
251421|z|1503|0|||907,958|Plans: Prefect's Gauntlet
251422|z|1503|0|||907,958|Plans: Justicar's Gauntlet
251423|z|1503|0|||907,958|Plans: Officer's Waistguard
251424|z|1503|0|||907,958|Plans: Sentinel's Waistguard
251425|z|1503|0|||907,958|Plans: Warder's Waistguard
251426|z|1503|0|||907,958|Plans: Prefect's Waistguard
251427|z|1503|0|||907,958|Plans: Justicar's Waistguard
251428|z|1503|0|||907,958|Plans: Officer's Pauldrons
251429|z|1503|0|||907,958|Plans: Sentinel's Pauldrons
251430|z|1503|0|||907,958|Plans: Warder's Pauldrons
251431|z|1503|0|||907,958|Plans: Prefect's Pauldrons
251432|z|1503|0|||907,958|Plans: Justicar's Pauldrons
251433|z|1503|0|||907,958|Plans: Officer's Wristguard
251434|z|1503|0|||907,958|Plans: Sentinel's Wristguard
251435|z|1503|0|||907,958|Plans: Warder's Wristguard
251436|z|1503|0|||907,958|Plans: Prefect's Wristguard
251437|z|1503|0|||907,958|Plans: Justicar's Wristguards
251447|z|1503|0|||907,958|Plans: Enriched Thorium Breastplate
251448|z|1503|0|||907,958|Plans: Enriched Thorium Leggings
251449|z|1503|0|||907,958|Plans: Enriched Thorium Helm
251460|z|1503|0|||986|Plans: Mithril Warhammer
251465|z|1503|0|||907,958|Plans: Thorium Greatmace
251466|z|1503|0|||907,958|Plans: Thorium Cestus
251468|z|1503|0|||1012|Plans: Bold Dirk
251471|z|1503|0|||907,958|Plans: Legionite Glaive
252026|s|1503|5|||942,950|Gustberry Pie
252027|s|1503|5|||942,950|Gustberry Juice
252029|s|1503|5|||942,950|Hippogryph Flank
252030|e|1503|5|||942,950|Herber Himmelscheddar
252032|s|1503|5|||942,950|Roter köstlicher Sturmapfel
252761|z|1503|0|||977|Pattern: Black Whelp Slippers
252762|z|1503|0|||977|Pattern: Dark Leather Boots
252763|z|1503|0|||977|Pattern: Murloc Scale Shoes
252764|z|1503|0|||977|Pattern: Moonglow Boots
252765|z|1503|0|||911,962|Pattern: Brawler's Leather Belt
252766|z|1503|0|||911,962|Pattern: Trapper's Leather Belt
252767|z|1503|0|||911,962|Pattern: Defender's Leather Belt
252768|z|1503|0|||911,962|Pattern: Totemic Leather Belt
252769|z|1503|0|||911,962|Pattern: Stormrider's Leather Belt
252770|z|1503|0|||911,962|Pattern: Wisdom's Leather Belt
252777|z|1503|0|||911,962|Pattern: Brawler's Leather Gloves
252778|z|1503|0|||911,962|Muster: Lederhandschuhe des Fallenstellers
252779|z|1503|0|||911,962|Muster: Lederhandschuhe des Verteidigers
252780|z|1503|0|||911,962|Pattern: Totemic Leather Gloves
252781|z|1503|0|||911,962|Pattern: Stormrider's Leather Gloves
252782|z|1503|0|||911,962|Pattern: Wisdom's Leather Gloves
252783|z|1503|0|||240,329,473,513,574,610,700|Pattern: Mystic Medium Armor Kit
252784|z|1503|0|||240,329,473,513,574,610,700,724|Pattern: Forceful Medium Armor Kit
252786|z|1503|0|||911,962|Pattern: Brawler's Leather Boots
252787|z|1503|0|||911,962|Pattern: Trapper's Leather Boots
252788|z|1503|0|||911,962|Pattern: Defender's Leather Boots
252789|z|1503|0|||911,962|Pattern: Totemic Leather Boots
252790|z|1503|0|||911,962|Pattern: Stormrider's Leather Boots
252791|z|1503|0|||911,962|Pattern: Wisdom's Leather Boots
252798|z|1503|0|||911,962|Muster: Lederkapuze des Grubenkämpfers
252799|z|1503|0|||911,962|Pattern: Trapper's Leather Hood
252800|z|1503|0|||911,962|Pattern: Defender's Leather Hood
252801|z|1503|0|||911,962|Pattern: Totemic Leather Hood
252802|z|1503|0|||911,962|Pattern: Stormrider's Leather Hood
252803|z|1503|0|||911,962|Pattern: Wisdom's Leather Hood
252805|z|1503|0|||911,962|Pattern: Brawler's Leather Tunic
252806|z|1503|0|||911,962|Pattern: Trapper's Leather Tunic
252807|z|1503|0|||911,962|Pattern: Defender's Leather Tunic
252808|z|1503|0|||911,962|Pattern: Totemic Leather Tunic
252809|z|1503|0|||911,962|Pattern: Stormrider's Leather Tunic
252810|z|1503|0|||911,962|Pattern: Wisdom's Leather Tunic
252811|z|1503|0|||240,473,700|Pattern: Mystic Heavy Armor Kit
252812|z|1503|0|||240,473,700|Pattern: Forceful Heavy Armor Kit
252820|z|1503|0|||911,962|Pattern: Brawler's Leather Legguards
252821|z|1503|0|||911,962|Pattern: Trapper's Leather Legguards
252822|z|1503|0|||911,962|Pattern: Defender's Leather Kilt
252823|z|1503|0|||911,962|Pattern: Totemic Leather Leggings
252824|z|1503|0|||911,962|Pattern: Stormrider's Leather Kilt
252825|z|1503|0|||911,962|Pattern: Wisdom's Leather Leggings
252826|z|1503|0|||977|Pattern: Prowler's Leather Belt
252827|z|1503|0|||977|Pattern: Skulker's Leather Belt
252828|z|1503|0|||977|Pattern: Stalker's Leather Belt
252829|z|1503|0|||977|Pattern: Warden's Leather Belt
252830|z|1503|0|||977|Pattern: Skirmisher's Leather Belt
252831|z|1503|0|||977|Pattern: Skycaller's Leather Belt
252832|z|1503|0|||977|Pattern: Mender's Leather Belt
252834|z|1503|0|||911,962|Pattern: Forceful Thick Armor Kit
252836|z|1503|0|||911,962|Pattern: Prowler's Leather Gloves
252837|z|1503|0|||911,962|Pattern: Skulker's Leather Gloves
252838|z|1503|0|||911,962|Pattern: Stalker's Leather Gloves
252839|z|1503|0|||911,962|Pattern: Warden's Leather Gloves
252840|z|1503|0|||911,962|Pattern: Skirmisher's Leather Gloves
252841|z|1503|0|||911,962|Pattern: Skycaller's Leather Gloves
252842|z|1503|0|||911,962|Pattern: Mender's Leather Gloves
252848|z|1503|0|||911,962|Pattern: Prowler's Leather Shoulders
252849|z|1503|0|||911,962|Pattern: Skulker's Leather Shoulder
252850|z|1503|0|||911,962|Pattern: Warden's Leather Shoulders
252851|z|1503|0|||911,962|Pattern: Skycaller's Leather Shoulders
252852|z|1503|0|||911,962|Pattern: Mender's Leather Shoulders
252853|z|1503|0|||911,962|Pattern: Prowler's Leather Bracers
252854|z|1503|0|||911,962|Pattern: Skulker's Leather Bracers
252855|z|1503|0|||911,962|Pattern: Warden's Leather Bracers
252856|z|1503|0|||911,962|Pattern: Skycaller's Leather Bracers
252857|z|1503|0|||911,962|Pattern: Mender's Leather Bracers
252860|z|1503|0|||911,962|Pattern: Prowler's Leather Boots
252861|z|1503|0|||911,962|Pattern: Skulker's Leather Boots
252862|z|1503|0|||911,962|Pattern: Warden's Leather Boots
252863|z|1503|0|||911,962|Pattern: Skycaller's Leather Boots
252864|z|1503|0|||911,962|Pattern: Mender's Leather Boots
252872|z|1503|0|||911,962|Pattern: Prowler's Leather Waistguard
252873|z|1503|0|||911,962|Pattern: Skulker's Leather Waistguard
252874|z|1503|0|||911,962|Pattern: Warden's Leather Waistguard
252875|z|1503|0|||911,962|Pattern: Skycaller's Leather Waistguard
252876|z|1503|0|||911,962|Pattern: Mender's Leather Waistguard
252877|z|1503|0|||1012|Pattern: Tooled Leather Armor
252900|z|1503|0|||911,962|Pattern: Stalker's Mail Shoulders
252901|z|1503|0|||911,962|Pattern: Skycaller's Mail Shoulders
252902|z|1503|0|||911,962|Pattern: Skirmisher's Mail Shoulders
252903|z|1503|0|||911,962|Pattern: Mender's Mail Shoulders
252904|z|1503|0|||911,962|Pattern: Stalker's Mail Bracers
252905|z|1503|0|||911,962|Pattern: Skycaller's Mail Bracers
252906|z|1503|0|||911,962|Pattern: Skirmisher's Mail Bracers
252907|z|1503|0|||911,962|Pattern: Mender's Mail Bracers
252910|z|1503|0|||911,962|Pattern: Stalker's Mail Sabatons
252911|z|1503|0|||911,962|Pattern: Skycaller's Mail Sabatons
252912|z|1503|0|||911,962|Pattern: Skirmisher's Mail Sabatons
252913|z|1503|0|||911,962|Pattern: Mender's Mail Sabatons
252922|z|1503|0|||911,962|Pattern: Stalker's Mail Belt
252923|z|1503|0|||911,962|Pattern: Skycaller's Mail Belt
252924|z|1503|0|||911,962|Pattern: Skirmisher's Mail Belt
252925|z|1503|0|||911,962|Pattern: Mender's Mail Belt
252933|z|1503|0|||1012|Pattern: Supple Scorpid Vest
252941|z|1503|0|||911,962|Pattern: Mystic Rugged Armor Kit
252942|z|1503|0|||700|Pattern: Forceful Rugged Armor Kit
253665|z|1503|1|||110,123,135,142,183,196,197,198,240,272,276,328,345,442,459,508,582,644,661,662,663,664,702,747,921,926,936,979,980,981,982,983,984,995|Pattern: Linen Reagent Bag
253668|z|1503|1|||110,123,135,142,183,196,197,198,240,272,276,328,345,442,459,508,582,644,661,662,663,664,702,747,921,926,936,979,980,981,982,983,984,995|Pattern: Woolen Reagent Bag
253890|z|1503|1|||912,963|Pattern: Pristine Boots
253892|z|1503|1|||912,963|Pattern: Silky Boots
253894|z|1503|1|||912,963|Pattern: Flame Boots
253896|z|1503|1|||912,963|Pattern: Shadow Boots
253898|z|1503|1|||912,963|Pattern: Pearly Boots
253900|z|1503|1|||912,963|Pattern: Shining Boots
253914|z|1503|1|||912,963|Pattern: Pristine Gloves
253916|z|1503|1|||912,963|Pattern: Silky Gloves
253918|z|1503|1|||912,963|Pattern: Flame Gloves
253920|z|1503|1|||912,963|Pattern: Shadow Gloves
253922|z|1503|1|||912,963|Pattern: Pearly Gloves
253924|z|1503|1|||912,963|Pattern: Shining Gloves
253926|z|1503|1|||912,963|Pattern: Pristine Sash
253928|z|1503|1|||912,963|Pattern: Silky Sash
253930|z|1503|1|||912,963|Pattern: Flame Sash
253932|z|1503|1|||912,963|Pattern: Shadow Sash
253934|z|1503|1|||912,963|Pattern: Pearly Sash
253936|z|1503|1|||912,963|Pattern: Shining Sash
253950|z|1503|1|||912,963|Pattern: Pristine Circlet
253952|z|1503|1|||912,963|Pattern: Silky Circlet
253954|z|1503|1|||912,963|Pattern: Flame Circlet
253956|z|1503|1|||912,963|Pattern: Shadow Circlet
253958|z|1503|1|||912,963|Pattern: Pearly Circlet
253960|z|1503|1|||912,963|Pattern: Shining Circlet
253962|z|1503|1|||912,963|Pattern: Pristine Gown
253964|z|1503|1|||912,963|Pattern: Silky Gown
253966|z|1503|1|||912,963|Pattern: Flame Gown
253968|z|1503|1|||912,963|Pattern: Shadow Gown
253970|z|1503|1|||912,963|Pattern: Pearly Gown
253972|z|1503|1|||912,963|Pattern: Shining Gown
253988|z|1503|1|||912,963|Pattern: Pristine Leggings
253990|z|1503|1|||912,963|Pattern: Silky Leggings
253992|z|1503|1|||912,963|Pattern: Flame Leggings
253994|z|1503|1|||912,963|Pattern: Shadow Leggings
253996|z|1503|1|||912,963|Pattern: Pearly Leggings
253998|z|1503|1|||912,963|Pattern: Shining Leggings
254024|z|1503|1|||912,963|Pattern: Frothing Handwraps
254026|z|1503|1|||912,963|Pattern: Fiery Handwraps
254028|z|1503|1|||912,963|Pattern: Black Handwraps
254030|z|1503|1|||912,963|Pattern: Golden Handwraps
254032|z|1503|1|||912,963|Pattern: Radiant Handwraps
254036|z|1503|1|||912,963|Pattern: Mageweave Reagent Bag
254050|z|1503|1|||912,963|Pattern: Nethergeld Shoulders
254052|z|1503|1|||912,963|Pattern: Netherfroth Shoulders
254054|z|1503|1|||912,963|Pattern: Netherflame Shoulders
254056|z|1503|1|||912,963|Pattern: Netherpearl Shoulders
254058|z|1503|1|||912,963|Pattern: Nethershine Shoulders
254060|z|1503|1|||912,963|Pattern: Netherlight Shoulders
254062|z|1503|1|||912,963|Pattern: Nethergeld Cuffs
254064|z|1503|1|||912,963|Pattern: Netherfroth Cuffs
254066|z|1503|1|||912,963|Pattern: Netherflame Cuffs
254068|z|1503|1|||912,963|Pattern: Netherpearl Cuffs
254070|z|1503|1|||912,963|Pattern: Nethershine Cuffs
254072|z|1503|1|||912,963|Pattern: Netherlight Cuffs
254080|z|1503|1|||912,963|Pattern: Runecloth Reagent Bag
254082|z|1503|1|||912,963|Pattern: Gilded Waistcord
254084|z|1503|1|||912,963|Pattern: Frothing Waistcord
254086|z|1503|1|||912,963|Pattern: Fiery Waistcord
254088|z|1503|1|||912,963|Pattern: Black Waistcord
254090|z|1503|1|||912,963|Pattern: Golden Waistcord
254092|z|1503|1|||912,963|Pattern: Radiant Waistcord
254108|z|1503|1|||912,963|Pattern: Gilded Sandals
254110|z|1503|1|||912,963|Pattern: Frothing Sandals
254112|z|1503|1|||912,963|Pattern: Fiery Sandals
254114|z|1503|1|||912,963|Pattern: Black Sandals
254116|z|1503|1|||912,963|Pattern: Golden Sandals
254118|z|1503|1|||912,963|Pattern: Radiant Sandals
254124|z|1503|1|||1012|Pattern: Runecloth Cuffs
254840|s|1503|1|||598|Imbued Tears
255729|z|1503|0|||1012|Manual: Major Healing Potion
262764|s|1503|0||2587:7|951|Durotar Supply and Logistics Tabard
262765|s|1503|0||2586:7|952|Azeroth Commerce Authority Tabard
262766|s|1503|60|||953,964|Reins of the Pack Kodo
264201|z|1503|0|||910,961|Schematic: SAF-T Tabs
264202|z|1503|0|||910,961|Schematic: SAF-T Dynamite
264203|z|1503|0|||910,961|Schematic: SAF-T Copper Bomb
264204|z|1503|0|||910,961|Schematic: EZ-Thro Wrap
264205|z|1503|0|||910,961|Schematic: EZ-Thro Copper Bomb XL
264206|z|1503|0|||910,961|Schematic: No Slip SAF-T Padding
264209|z|1503|5|||910,961|Schematic: SAF-T Bell
264211|z|1503|5|||910,961|Schematic: EZ-Thro Fireproof Fuse
264216|z|1503|5|||910,961|Schematic: Emergency Field Cloak
264217|z|1503|5|||910,961|Schematic: Compact Critter Carrier
264220|z|1503|10|||910,961|Schematic: SAF-T Disposable Parachute
264221|z|1503|10|||910,961|Schematic: Gnomish Army Knife
264222|z|1503|10|||910,961|Schematic: Loot-A-Rang
264232|z|1503|10|||910,961|Schematic: Ultrasafe Rechargeable Battery
264233|z|1503|10|||1012|Schematic: Dimensional Transporter: Mt. Hyjal
264234|z|1503|10|||910,961|Schematic: Gnomish Poultryizer
264235|z|1503|10|||910,961|Schematic: Ultralight Goblin Glider
264237|z|1503|10|||910,961|Schematic: Stealthman 52
269671|p|1503|60|||1011|Swift Empyrean Galestrider
269678|p|1503|60|||1011|Swift Stormy Galestrider
269681|p|1503|40|||1011|Empyrean Galestrider
269683|p|1503|40|||1011|Stormy Galestrider
270312|s|1503|30|||191|Translated Tale of I'lalai
270313|s|1503|30|||191|Tale of I'lalai in Zandali
270887|s|1503|1||2587:5|951|Advertising License Application
270888|s|1503|1||2586:5|952|Advertising License Application
271621|s|1503|1|||906,957|Alchemy Certification
271622|s|1503|1|||907,958|Blacksmithing Certification
271624|s|1503|1|||909,960|Enchanting Certification
271625|s|1503|10|||910,961|Engineering Certification
271626|s|1503|1|||911,962|Leatherworking Certification
271627|s|1503|1|||912,963|Tailoring Certification
271646|s|1503|0|||999|How to Make Friend
271647|s|1503|0|||999|Once Used Shoe
271648|s|1503|0|||999|Ogre Tooth Cleaner
271653|s|1503|0|||993|Goblin Degreaser
271654|s|1503|0|||992|Expired Poison
271657|s|1503|0|||990|Fresh Chum
271871|s|1503|60|||1000|Gift of Galloping
272053|e|1503|25|||1001|Darkspear Islands Field Ration
272054|e|1503|35|||1001|Darkspear Islands Iron Ration
272055|e|1503|45|||1001|Darkspear Islands Enriched Ration
272056|t|1503|25|||1001|Darkspear Islands Silk Bandage
272057|t|1503|35|||1001|Darkspear Islands Mageweave Bandage
272058|t|1503|45|||1001|Darkspear Islands Runecloth Bandage
272059|r|1503|28||2798:4|1001|Darkspear Voodoo Seal
272060|r|1503|48||2798:4|1001|Relentless Raider's Seal
272061|r|1503|48||2798:4|1001|Darkspear Voodoo Seal
272062|r|1503|33||2798:4|1001|Relentless Raider's Seal
272064|r|1503|58||2798:5|1001|Insurgent's Band
272065|r|1503|48||2798:5|1001|Insurgent's Band
272066|r|1503|38||2798:5|1001|Insurgent's Band
272067|r|1503|28||2798:5|1001|Insurgent's Band
272068|r|1503|58||2798:5|1001|Darkspear Signet
272069|r|1503|48||2798:5|1001|Darkspear Signet
272070|r|1503|38||2798:5|1001|Darkspear Signet
272071|r|1503|28||2798:5|1001|Darkspear Signet
272072|r|1503|58||2798:5|1001|Darkspear Warding Pendant
272073|r|1503|48||2798:5|1001|Darkspear Warding Pendant
272074|r|1503|38||2798:5|1001|Darkspear Warding Pendant
272075|r|1503|28||2798:5|1001|Darkspear Warding Pendant
272095|r|3|60||2798:7|1001|Raider Gauntlets
272096|r|3|50||2798:7|1001|Raider Gauntlets
272097|r|400|60||2798:7|1001|Raider Handwraps
272098|r|400|50||2798:7|1001|Raider Handwraps
272105|r|1032|60||2798:7|1001|Darkspear Pauldrons
272124|s|1503|30|||171|Translated Tale of I'lalai
272941|h|1503|0|||137,179,184,195,254,267,333,472,488,493,586,600,730,806,852,908,917,934,959,968,1013,1029,1037|Thick Logs
273636|h|1503|35|||144,146,180,193,255,294,313,355,376,384,471,506,587,601,642,643,706,742,764,805,829,854,969,990,1028|Chef's Knife
273812|s|1503|0|||1034|Airy Magister's Shirt
273813|s|1503|0|||1034|Airy Peacekeeper's Shirt
273814|s|1503|0|||1034|Airy Skyseer's Shirt
273952|z|1503|1|||1003|Pattern: Grovekeeper Trousers
273953|z|1503|1|||1003|Pattern: Grovekeeper Grips
273954|z|1503|1|||1003|Pattern: Grovekeeper Shoulderpads
273955|z|1503|1|||1003|Pattern: Grovekeeper Stompers
273956|z|1503|1|||1003|Pattern: Grovekeeper Kilt
273957|z|1503|1|||1003|Pattern: Grovekeeper Mitts
273958|z|1503|1|||1003|Pattern: Grovekeeper Mantle
273959|z|1503|1|||1003|Pattern: Grovekeeper Sandals
273960|z|1503|1|||1003|Pattern: Grovekeeper Legguards
273961|z|1503|1|||1003|Pattern: Grovekeeper Handguards
273962|z|1503|1|||1003|Pattern: Grovekeeper Pauldrons
273963|z|1503|1|||1003|Pattern: Grovekeeper Boots
273964|z|1503|1|||1003|Pattern: Grovekeeper Leggings
273965|z|1503|1|||1003|Pattern: Grovekeeper Gauntlets
273966|z|1503|1|||1003|Pattern: Grovekeeper Spaulders
273967|z|1503|1|||1003|Pattern: Grovekeeper Treads
273968|z|1503|1|||1003|Pattern: Wildstalker's Legguards
273969|z|1503|1|||1003|Pattern: Wildstalker's Gauntlets
273970|z|1503|1|||1003|Pattern: Wildstalker's Spaulders
273971|z|1503|1|||1003|Pattern: Wildstalker's Greaves
273972|z|1503|1|||1003|Pattern: Manaflare Pants
273973|z|1503|1|||1003|Pattern: Manaflare Gloves
273974|z|1503|1|||1003|Pattern: Manaflare Mantle
273975|z|1503|1|||1003|Pattern: Manaflare Boots
273976|z|1503|1|||1003|Plans: Justice Leggings
273977|z|1503|1|||1003|Plans: Justice Gauntlets
273978|z|1503|1|||1003|Plans: Justice Spaulders
273979|z|1503|1|||1003|Plans: Justice Greaves
273980|z|1503|1|||1003|Plans: Justice Legplates
273981|z|1503|1|||1003|Plans: Justice Gloves
273982|z|1503|1|||1003|Plans: Justice Epaulets
273983|z|1503|1|||1003|Plans: Justice Treads
273984|z|1503|1|||1003|Plans: Justice Legguards
273985|z|1503|1|||1003|Plans: Justice Handguards
273986|z|1503|1|||1003|Plans: Justice Pauldrons
273987|z|1503|1|||1003|Plans: Justice Sabatons
273988|z|1503|1|||1003|Pattern: Pants of Conviction
273989|z|1503|1|||1003|Pattern: Gloves of Conviction
273990|z|1503|1|||1003|Pattern: Mantle of Conviction
273991|z|1503|1|||1003|Pattern: Treads of Conviction
273992|z|1503|1|||1003|Pattern: Leggings of Conviction
273993|z|1503|1|||1003|Pattern: Handguards of Conviction
273994|z|1503|1|||1003|Pattern: Pauldrons of Conviction
273995|z|1503|1|||1003|Pattern: Boots of Conviction
273996|z|1503|1|||1003|Pattern: Grimstitch Pants
273997|z|1503|1|||1003|Pattern: Grimstitch Gloves
273998|z|1503|1|||1003|Pattern: Grimstitch Spaulders
273999|z|1503|1|||1003|Pattern: Grimstitch Boots
274000|z|1503|1|||1003|Pattern: Spiritcaller Leggings
274001|z|1503|1|||1003|Pattern: Spiritcaller Grips
274002|z|1503|1|||1003|Pattern: Spiritcaller Spaulders
274003|z|1503|1|||1003|Pattern: Spiritcaller Treads
274004|z|1503|1|||1003|Pattern: Spiritcaller Pants
274005|z|1503|1|||1003|Pattern: Spiritcaller Gauntlets
274006|z|1503|1|||1003|Pattern: Spiritcaller Epaulets
274007|z|1503|1|||1003|Pattern: Spiritcaller Greaves
274008|z|1503|1|||1003|Pattern: Demonheart Leggings
274009|z|1503|1|||1003|Pattern: Demonheart Gloves
274010|z|1503|1|||1003|Pattern: Demonheart Spaulders
274011|z|1503|1|||1003|Pattern: Demonheart Boots
274012|z|1503|1|||1003|Plans: Legplates of Glory
274013|z|1503|1|||1003|Plans: Gauntlets of Glory
274014|z|1503|1|||1003|Plans: Shoulders of Glory
274015|z|1503|1|||1003|Plans: Greaves of Glory
274016|z|1503|1|||1003|Plans: Legguards of Glory
274017|z|1503|1|||1003|Plans: Handguards of Glory
274018|z|1503|1|||1003|Plans: Pauldrons of Glory
274019|z|1503|1|||1003|Plans: Sabatons of Glory
274021|r|1503|1||470:6|1006|Barrens Headband
274022|r|1503|1||21:6|1007|Tough Guy's Eyepatch
274023|r|1503|1||369:6|1008|Stolen Wastewander Cowl
274024|r|1503|1||577:6|1009|Fizzbolt's Fashionable Fedora
274025|s|1503|1||2765:7|946|Guardians of Hyjal Tabard
274379|s|1503|60||2765:6|946|Rousing Seed Pod
274393|z|1503|1|||909,960|Formula: Enchant Off-Hand - Wisdom
274394|z|1503|1|||909,960|Formula: Enchant 2H Weapon - Spellblasting
274398|z|1503|1|||909,960|Formula: Enchant Gloves - Superior Strength
274399|z|1503|1|||909,960|Formula: Enchant Cloak - Agility
274401|z|1503|1|||909,960|Formula: Enchant Bracer - Greater Spellpower
274740|r|1503|20||470:4|1006|Quilted Cloak
274741|r|400|20||470:4|1006|Rumpled Kilt
274742|r|1100|20||470:4|1006|Ratchet Wristwraps
274743|r|1503|20||470:5|1006|Defective Samophlange
274744|w|1115|20||470:5|1006|Barrens Basher
274745|r|3|30||21:4|1007|Deckswabber's Mitts
274746|r|1503|30||21:4|1007|Sea Giant's Toe Ring
274747|r|400|30||21:4|1007|Soggy Boots
274748|w|13|30||21:5|1007|Booty Bay Bruiser's Buckshot
274749|r|1503|30||21:5|1007|Souvenier Sea Shell
274750|r|3|40||369:4|1008|Reflective Wristguards
274751|r|1032|40||369:4|1008|Sunburn Spaulders
274752|r|1503|40||369:4|1008|Sandstorm Cover
274753|w|1501|40||369:5|1008|Jhordy's Misplaced Screwdriver
274754|r|1503|40||369:5|1008|Suspicious Spare Part
274755|r|400|50||577:4|1009|Steamwheedle Grips
274756|r|1032|50||577:4|1009|Impractical Headwarmer
274757|r|68|50||577:4|1009|Substandard Belt Chain
274758|r|3|50||577:4|1009|Coldmetal Guard
274759|r|1503|50||577:5|1009|Everlook Pathcarver
274760|r|1503|50||577:5|1009|Everlook Delivery Bot
274761|r|1503|50||577:5|1009|Parachute-Priest Pager
274930|p|1503|40|||1011|Umber Galestrider
274933|p|1503|60|||1011|Swift Umber Galestrider
274974|s|1503|1|||869|Message in a Bottle
274977|z|1503|0|||986|Recipe: Plain Ol' Paletusk
275580|z|1503|1||609:4|878|Pattern: Venomspew Gloves
275581|z|1503|1||609:5|878|Pattern: Venomspew Cord
275582|z|1503|1||609:5|878|Pattern: Venomspew Footpads
275583|z|1503|1||609:4|878|Pattern: Swarmtender's Gloves
275584|z|1503|1||609:5|878|Pattern: Swarmtender's Cord
275585|z|1503|1||609:5|878|Pattern: Swarmtender's Footpads
275598|z|1503|1||609:4|877|Plans: Goregasher Grips
275599|z|1503|1||609:5|877|Plans: Goregasher Support
275600|z|1503|1||609:5|877|Plans: Goregasher Stompers
275601|z|1503|1||609:4|877|Plans: Clutchlord's Grips
275602|z|1503|1||609:5|877|Plans: Clutchlord's Support
275603|z|1503|1||609:5|877|Plans: Clutchlord's Stompers
275892|s|1503|0|||1004|Kleines Starkbier
276199|r|1503|1||2827:6|949|Haughty Fellow's Monocle
276200|r|3|40||2827:4|949|Crawler's Clackers
276201|r|68|40||2827:4|949|Misplaced Pantaloons
276202|r|1503|40||2827:4|949|Disengagement Ring
276203|w|1031|40||2827:5|949|Primitive Fishing Pole
276204|r|1503|40||2827:5|949|Thrash's Trash
276272|r|1503|1|||869|Master Angler's Fishing Hat
276273|r|1503|1|||869|Empty Fish Bucket
276274|r|400|1|||869|Surfer Shoes
276275|s|1503|1|||869|Bitter Baitling
276278|s|1503|1|||869|Handful of Coins
276279|s|1503|1|||869|Small Bag of Coins
276280|s|1503|1|||869|Hefty Sack of Coins
276542|z|1503|1|||1003|Pattern: Spiritcaller Kilt
276543|z|1503|1|||1003|Pattern: Spiritcaller Gloves
276544|z|1503|1|||1003|Pattern: Spiritcaller Mantle
276545|z|1503|1|||1003|Pattern: Spiritcaller Boots
276976|z|1503|0||2787:4|1002|Plans: Cloudy Skyforged Helm
276977|z|1503|0||2787:4|1002|Plans: Cloudy Skyforged Pauldrons
276978|z|1503|0||2787:4|1002|Pattern: Cloudy Gustwoven Hood
276979|z|1503|0||2787:4|1002|Pattern: Cloudy Gustwoven Spaulders
276980|z|1503|0||2787:4|1002|Pattern: Cloudy Windraveled Cover
276981|z|1503|0||2787:4|1002|Pattern: Cloudy Windraveled Drapes
276982|z|1503|0||2787:4|1002|Pattern: Cloudy Stormsewn Cowl
276983|z|1503|0||2787:4|1002|Pattern: Cloudy Stormsewn Epaulets
276984|z|1503|0||2740:4|898|Plans: Azure Skyforged Helm
276985|z|1503|0||2740:4|898|Plans: Azure Skyforged Pauldrons
276986|z|1503|0||2740:4|898|Pattern: Azure Gustwoven Hood
276987|z|1503|0||2740:4|898|Pattern: Azure Gustwoven Spaulders
276988|z|1503|0||2740:4|898|Pattern: Azure Windraveled Cover
276989|z|1503|0||2740:4|898|Pattern: Azure Windraveled Drapes
276990|z|1503|0||2740:4|898|Pattern: Azure Stormsewn Cowl
276991|z|1503|0||2740:4|898|Pattern: Azure Stormsewn Epaulets
277080|r|3|9|||1033|Zephrali Chainmail
277081|r|3|9|||1033|Zephrali Wristguards
277082|r|3|9|||1033|Zephrali Gauntlets
277083|r|3|9|||1033|Zephrali Chain
277084|r|3|9|||1033|Zephrali Legguards
277085|r|3|9|||1033|Zephrali Greaves
277086|r|1100|9|||1035|Zephrali Harness
277087|r|1100|9|||1035|Zephrali Bracers
277088|r|1100|9|||1035|Zephrali Gloves
277089|r|1100|9|||1035|Zephrali Belt
277090|r|1100|9|||1035|Zephrali Trousers
277091|r|1100|9|||1035|Zephrali Boots
277092|r|1100|9|||1035|Zephrali Jerkin
277093|r|1100|9|||1035|Zephrali Armguards
277094|r|1100|9|||1035|Zephrali Mitts
277095|r|1100|9|||1035|Zephrali Strap
277096|r|1100|9|||1035|Zephrali Pants
277097|r|1100|9|||1035|Zephrali Footwraps
277098|r|400|9|||1034|Zephrali Vest
277099|r|400|9|||1034|Zephrali Cuffs
277100|r|400|9|||1034|Zephrali Handwraps
277101|r|400|9|||1034|Zephrali Cord
277102|r|400|9|||1034|Zephrali Leggings
277103|r|400|9|||1034|Zephrali Shoes
277104|w|7|9|||1032|Zephrali Greatsword
277105|w|399|9|||1032|Zephrali Blade
277106|w|1091|9|||1032|Zephrali Smasher
277107|w|1115|9|||1032|Zephrali Bludgeon
277108|w|1501|9|||1032|Zephrali Knife
277109|w|1493|9|||1032|Zephrali Greatstaff
277110|w|13|9|||1032|Zephrali Bow
277111|w|13|9|||1032|Zephrali Crossbow
277113|b|1503|0|||2,6,32,65,71,72,152,160,163,257,266,282,292,297,301,330,387,400,501,529,630,735,736,750,916,939,945|Apprentice's Herb Pouch
277114|b|1503|0|||2,6,32,65,71,72,152,160,163,257,266,282,292,297,301,330,387,393,400,501,529,630,735,736,750,905,916,935,939,945,965,973,1015,1017,1019,1021,1023|Apprentice's Skinning Satchel
277115|b|1503|0|||2,6,32,65,71,72,152,160,163,257,266,282,292,297,301,330,387,400,501,529,630,735,736,750,904,916,937,939,945,998,1016,1018,1020,1022,1024|Apprentice's Mining Pack
277508|s|1503|0|||1027|Prairie Wolf Pup Carrier
277716|z|1503|1|||292,473|Pattern: Light Leather Reagent Bag
278079|s|1503|0|||243|Bundle of Herbs
278080|s|1503|0|||242|Bundle of Dried Cedar Twigs
278081|s|1503|0|||240|Sinew Thread
278083|s|1503|0|||254|Ceremonial Flint and Tinder
278117|e|1503|5|||1005|Hard Boiled Eggs
278119|e|1503|1|||1005|Bread with Butter
278121|e|1503|15|||1005|Smoked Sausage
278265|e|1503|1|||524|Nutritious Slime Sludge
280321|z|1503|5|||910,961|Schematic: Whimsical Waistwrap
280322|z|1503|5|||910,961|Schematic: Gizmo Girdle
280323|z|1503|5|||910,961|Schematic: Clanking Cord
280325|z|1503|5|||910,961|Schematic: Floppy Goggles
280326|z|1503|5|||910,961|Schematic: Bent Goggles
280327|z|1503|5|||910,961|Schematic: Stuckbutton Goggles
280328|z|1503|5|||910,961|Schematic: Dented Goggles
280347|s|1503|0||2758:6|943|Shadowgale Squirrel
280697|s|1503|0|||740|Plagued Cockroach
280699|s|1503|0|||740|Undercity Cockroach
280703|s|1503|0|||741|Jungle Boa
280794|s|1503|0|||739|Brown Ground Squirrel Whistle
280795|s|1503|0|||739|Red Ground Squirrel Whistle
280797|s|1503|0|||68|Rabbit Crate (Artic)
280801|s|1503|0|||68|Rabbit Crate (Brown)
280803|s|1503|0|||743|Eagle Owl
281041|s|1503|0|||243|Bundle of Herbs
281042|s|1503|0|||242|Bundle of Dried Cedar Twigs
281043|s|1503|0|||240|Sinew Thread
281044|s|1503|0|||254|Ceremonial Flint and Tinder
284664|s|1503|0|||951,952|Packmule Treat
285285|z|1503|1|||910,961|Schematic: Satchel of Copper Bombs
285286|z|1503|5|||910,961|Schematic: Satchel of Bronze Bombs
285287|z|1503|10|||910,961|Schematic: Satchel of Iron Bombs
285288|z|1503|10|||910,961|Schematic: Satchel of Dark Iron Bombs
285289|z|1503|1|||907,958|Plans: Cracked Blacksmith Hammer
285327|s|1503|1||2740:7|891,898|Kirin Tor Tabard
289560|z|1503|0|||909,960|Formula: Enchant Boots - Speed]],
  -- Quest|Gegenstand|z = wird verlangt, h = braucht man unterwegs
  quests = "16|159|z;63|6637|h;116|1262|z;116|1939|z;116|1941|z;116|1942|z;174|4371|z;288|2594|z;308|2686|z;375|2320|z;384|2894|z;535|3703|z;555|3713|z;565|2321|z;619|4595|z;654|8523|z;714|4389|z;715|929|z;769|2320|z;915|7228|z;1073|2455|z;1103|6637|z;1218|3713|z;1518|6635|h;1521|6635|h;1526|6636|h;1712|3357|z;1999|5060|h;2381|5060|h;2381|7970|h;2609|3372|z;2609|3421|z;2609|4371|z;2847|4304|z;2854|4304|z;3375|1708|z;3375|3827|z;3375|3857|z;3639|4384|z;3785|11022|h;3786|11022|h;3791|11022|h;3861|11109|z;3909|11141|h;4201|8846|z;4822|7228|z;5218|13320|z;5221|13320|z;5224|13320|z;5227|13320|z;5518|8170|z;5518|14341|z;5519|8170|z;5519|14341|z;6123|2449|z;6128|2449|z;6543|16763|z;6543|16764|z;6543|16765|z;6610|8932|z;6962|1179|z;7025|1179|z;7321|3713|z;7631|18629|h;7631|18663|h;7631|18670|h;7645|13724|z;7736|3356|z;7736|3857|z;7894|4363|z;7896|9313|z;8241|3857|z;8242|3857|z;8242|4234|z;8419|14256|z;8420|14256|z;8513|2319|z;8514|2319|z;8515|4304|z;8516|4304|z;8528|6887|z;8529|6887|z;8549|2447|z;8550|2447|z;8588|4234|z;8589|4234|z;8590|4304|z;8591|4304|z;8600|8170|z;8601|8170|z;8613|6887|z;8614|6887|z;8783|12810|z;8809|12810|z;8867|21557|h;8867|21558|h;8867|21559|h;8867|21571|h;8867|21574|h;8867|21576|h;8903|21815|h;8903|21829|h;8903|21833|h;8904|21815|h;8904|21829|h;8904|21833|h;8928|21939|z;8947|12810|z;8961|22014|z;8979|21829|z;8979|21833|z;9024|21829|z;9024|21833|z;9241|12810|z;9242|12810|z;9243|12810|z;9259|2604|z;9266|3857|z;9267|3371|z;9268|3466|z;91736|4536|z;92109|765|z;92109|2447|z;92109|3371|z;92847|254840|z;92911|4363|z;94213|3385|z;94230|4384|z;94238|18662|z;94243|7371|z;94262|3827|z;94974|4304|z;94981|4304|z;95065|6529|z;95065|6530|z;95613|17028|z;95988|271653|z;95988|271654|z;95988|271657|z;97186|13724|z;97291|8923|z;97485|278079|h;97485|278080|h;97485|278081|h;97485|278083|h;97583|278265|z;99050|159|z;99050|3371|z",
  -- gibt es nicht beim Haendler: Nummer|Herkunft (g: Gegner von Stufe:bis:wie viele Arten:Karte:Beispiel, k Kuerschnern, a Angeln, b Beruf)|Name
  sonst = [[118|g:5:11:23:1429:Taschendieb der Defias|Schwacher Heiltrank
723|g:12:17:4:1436:Großer Geiferzahn|Geiferzahnleber
729|g:10:32:6:1441:Salzwüstengeier|Sehniges Geierfleisch
730|g:12:23:47:1421:Orakel der Finsterflossen|Murlocauge
731|g:12:13:2:1436:Geiferzahn|Geiferzahnschnauze
769|g:5:15:18:1411:Scheckiger Terroreber|Brocken Eberfleisch
774||Malachit
783|g:12:24:8:1437:Hochlandsensenklaue|Leichter Balg
814|g:11:26:17:1436:Ernteschnitter|Fläschchen Öl
818||Tigerauge
1015|g:19:26:10:1440:Geisterpfotenalpha|Magere Wolfflanke
1080|g:18:19:1:1433:Terrorkondor|Zähes Kondorfleisch
1081|g:16:27:31:1417:Riesiger Ebenenkrabbler|Knuspriges Spinnenfleisch
1206|g:19:28:12:1454:Schlachtruferin Kai'jin|Moosachat
1210||Schattenedelstein
1288|g:20:31:12:1431:Grüner Eremit|Großer Giftbeutel
1468|g:18:25:20:1437:Räuber der Blaukiemen|Murlocflosse
1475|g:10:19:14:1431:Giftweberspinne|Kleiner Giftbeutel
1529|g:25:36:6:1453:Raufbold der Altstadt|Jade
1705||Geringer Mondstein
2251|g:19:29:19:1417:Riesiger Ebenenkrabbler|Klebriges Spinnenbein
2313||Mittleres Rüstungsset
2318|g:1:20:23:1417:Samuel Hawke|Leichtes Leder
2450||Wilddornrose
2452||Flitzdistel
2459||Hurtigkeitstrank
2589|g:7:17:192:1429:Diener von Azora|Leinenstoff
2592|g:17:29:176:1437:Terl Arakor|Wollstoff
2633|g:32:35:3:1434:Kurzens Hexendoktor|Dschungelarznei
2672|g:1:11:13:1429:Wilder Waldwolf|Sehniges Wolfsfleisch
2673|g:10:11:2:1436:Kojotenrudelanführer|Kojotenfleisch
2674|g:9:21:7:1436:Sandkriecher|Kriecherfleisch
2675|g:8:21:8:1436:Sandkriecher|Kriecherklaue
2677|g:10:17:6:1436:Geiferzahn|Eberrippchen
2725|g:37:37:2:1434:Gluckser|Die Grünen Hügel des Schlingendorntals - Seite 1
2728|g:37:37:1:1434:Gluckser|Die Grünen Hügel des Schlingendorntals - Seite 4
2730|g:35:35:1:1434:Buchhalter Herod|Die Grünen Hügel des Schlingendorntals - Seite 6
2732|g:45:45:1:1434:Lord Sakrasis|Die Grünen Hügel des Schlingendorntals - Seite 8
2734|g:35:35:1:1434:Buchhalter Herod|Die Grünen Hügel des Schlingendorntals - Seite 10
2735|g:35:35:1:1434:Buchhalter Herod|Die Grünen Hügel des Schlingendorntals - Seite 11
2738|g:42:42:2:1434:Negolash|Die Grünen Hügel des Schlingendorntals - Seite 14
2740|g:35:35:1:1434:Buchhalter Herod|Die Grünen Hügel des Schlingendorntals - Seite 16
2742|g:35:35:2:1434:Roloch|Die Grünen Hügel des Schlingendorntals - Seite 18
2744|g:35:35:1:1434:Buchhalter Herod|Die Grünen Hügel des Schlingendorntals - Seite 20
2745||Die Grünen Hügel des Schlingendorntals - Seite 21
2748|g:38:38:2:1434:Roloch|Die Grünen Hügel des Schlingendorntals - Seite 24
2749|g:52:52:1:1434:Negolash|Die Grünen Hügel des Schlingendorntals - Seite 25
2750|g:38:38:1:1434:Roloch|Die Grünen Hügel des Schlingendorntals - Seite 26
2751|g:38:42:3:1434:Verifonix|Die Grünen Hügel des Schlingendorntals - Seite 27
2772||Eisenerz
2775||Silbererz
2835||Rauer Stein
2836||Grober Stein
2838||Schwerer Stein
2840|b:Bergbau|Kupferbarren
2841|b:Bergbau|Bronzebarren
2842|b:Bergbau|Silberbarren
2886|g:5:8:4:1426:Vernarbter Klippeneber|Klippeneberrippchen
2924|g:14:15:2:1432:Lochkrokilisk|Krokiliskenfleisch
2934|g:1:5:11:1422:Reh,k|Verdorbene Lederfetzen
2996|g:22:22:2:1418:Zerbrochener Zahn|Leinenstoffballen
2997||Wollstoffballen
3172|g:10:17:7:1432:Räudiger Bergeber|Ebergedärme
3173|g:11:17:13:1432:Schwarzbärenpatriarch|Bärenfleisch
3174|g:12:25:29:1440:Wilddornlauerer|Spinnensekret
3182|g:17:25:14:1431:Giftweberspinne|Spinnenseide
3369||Grabmoos
3404|g:32:52:20:1446:Großer Feuervogel|Bussardflügel
3575|b:Bergbau|Eisenbarren
3577||Goldbarren
3667|g:21:37:8:1435:Sägezahnkrokilisk|Zartes Krokiliskenfleisch
3685|g:22:34:6:1434:Schlingendornraptor|Raptorei
3712|g:30:50:18:1447:Korallenpanzerschildkröte|Schildkrötenfleisch
3730|g:21:54:7:1416:Graubär|Großbärenfleisch
3731|g:16:34:7:1424:Verhungernder Berglöwe|Löwenfleisch
3818||Blassblatt
3819||Winterbiss
3820|g:44:44:1:1444:Laubbruder Knarz|Würgetang
3821||Golddorn
3829|g:46:49:3:1425:Hexendoktor der Vilebranch|Frostöl
3858||Mithrilerz
3859|b:Bergbau|Stahlbarren
3860|b:Bergbau|Mithrilbarren
3864|g:32:45:14:1413:Botschafter Blutzorn|Citrin
4096|g:32:50:5:1434:Nebeltalgorilla|Grobes Gorillahaar
4232|g:18:20:2:1413:Donnerfalkenjungtier|Mittlerer Balg
4235|k|Schwerer Balg
4265||Schweres Rüstungsset
4305|g:37:39:2:1417:Molok der Zermalmer|Seidenstoffballen
4306|g:27:40:175:1434:Rebellen-Wachmann|Seidenstoff
4337|g:35:56:17:1435:Todesstoßtarantel|Dicke Spinnenseide
4338|g:41:50:148:1419:Kleriker von Nethergarde|Magiestoff
4339|g:37:60:2:1418:Zerbrochener Zahn|Magiestoffballen
4359|g:8:21:8:1436:Erntegolem|Eine Hand voll Kupferbolzen
4375|g:23:44:4:1433:Fährtenleser der Blackrock|Surrendes bronzenes Dingsda
4377|g:19:35:10:1434:Mechaniker der Venture Co.|Schweres Sprengpulver
4387|g:34:35:2:1434:Mechaniker der Venture Co.|Eisenstrebe
4402|g:24:44:15:1433:Singe|Kleiner Flammenbeutel
4405|g:13:19:4:1436:Murlocnetzer|Kunstloses Zielfernrohr
4461|g:29:36:8:1434:Schlingendornraptor|Raptorbalg
4479|g:38:39:1:1417:Brennender Verbannter|Brennender Glücksbringer
4480|g:38:39:1:1417:Donnernder Verbannter|Donnernder Glücksbringer
4481|g:38:39:1:1417:Schäumender Verbannter|Schäumender Glücksbringer
4582|g:33:39:12:1443:Skelettpfote der Maraudine|Weicher buschiger Schweif
4589|g:40:48:9:1425:Klingenschnabelhimmelsfürst|Lange elegante Feder
4603|g:41:48:14:1435:Marschenmurloc|Roher Tüpfelgelbschwanz
4611||Blaue Perle
4625|g:44:58:4:1416:Sergeant Durgen Stormpike|Feuerblüte
4655||Riesenmuschelfleisch
5075|g:16:19:4:1413:Geomant der Borstennacken|Blutsplitter
5082|g:7:15:4:1412:Kodokalb|Dünnes Kodoleder
5116|g:23:39:14:1436:Vultros|Lange Schwanzfeder
5117|g:30:54:41:1430:Himmelsschatten|Farbenprächtiger Federbusch
5134|g:12:20:13:1413:Savannenpatriarch|Kleine pelzige Tatze
5373|g:18:28:5:1437:Sumpfläufer der Dragonmaw|Glücksbringer
5465|g:5:18:18:1429:Giftzahnbrutmutter|Kleines Spinnenbein
5466|g:5:6:2:1411:Rasselnder Skorpid|Skorpidstachel
5467|g:7:15:4:1412:Kodokalb|Kodofleisch
5468|g:14:15:4:1421:Rifffrenzy|Weiches Frenzyfleisch
5469|g:11:19:7:1439:Waldschreiter|Schreiterfleisch
5470|g:15:19:4:1413:Donnerkopf|Donnerechsenschwanz
5471|g:18:47:6:1440:Wildbock|Hirschfleisch
5498||Kleine irisierende Perle
5500||Schillernde Perle
5503||Muschelfleisch
5504||Würziges Muschelfleisch
5635|g:19:30:94:1440:Terrowulf-Schattenwirker|Scharfe Klaue
5637|g:24:36:27:1434:Junger Schlingendorntiger|Großer Fangzahn
5784|g:15:20:12:1436:Murlockrieger|Schleimige Murlocschuppe
5785|g:16:36:7:1434:Krieger der Salzschuppen|Dicke Murlocschuppe
6037||Echtsilberbarren
6289|g:11:18:9:1436:Murlocküstenläufer|Roher Langzahniger Matschschnapper
6291|a|Roher glänzender Kleinfisch
6303|g:6:8:6:1429:Murloc|Rohe Glitschhautmakrele
6308|g:18:32:15:1433:Murlocnachtkriecher|Roher Stoppelfühlerwels
6317|g:12:13:1:1432:Lochfrenzy|Roher Lochfrenzy
6358|a|Öliges Schwarzmaul
6359|a|Feuerflossenschnapper
6361|g:12:16:9:1432:Lochfrenzy|Roher Regenbogenflossenthunfisch
6362|g:32:39:10:1434:Krieger der Salzschuppen|Roher Steinschuppenkabeljau
6470|g:15:16:2:1413:Deviatwinder|Deviatschuppe
6471|g:15:16:2:1413:Deviatwinder|Perfekte Deviatschuppe
6522|a|Deviatfisch
6889|g:5:16:13:1436:Junger Fleischreißer|Kleines Ei
7067|g:30:59:30:1447:Lavinius|Elementarerde
7068|g:38:60:22:1449:Baron Glutarr|Elementarfeuer
7069|g:32:60:16:1451:Der Windhäscher|Elementarluft
7070|g:27:58:21:1452:Prinzessin Tempestria|Elementarwasser
7072|g:28:39:6:1424:Küstenpirscher der Säbelflossen|Nagaschuppe
7075|g:50:60:14:1447:Lavinius|Erdenkern
7076|g:50:58:11:1417:Myzrael|Essenz der Erde
7077|g:46:60:14:1449:Baron Glutarr|Herz des Feuers
7078|g:56:62:6:1451:Prinz Skaldrenox|Essenz des Feuers
7079|g:47:60:13:1452:Prinzessin Tempestria|Kugel des Wassers
7080|g:53:62:7:1451:Lord Skwol|Essenz des Wassers
7081|g:43:60:11:1451:Der Windhäscher|Odem des Windes
7082|g:42:57:3:1451:Staubstürmer|Essenz der Luft
7191|g:21:44:6:1416:Narillasanz|Verschmorte Verkabelung
7286|k|Schwarzwelpenschuppe
7287|k|Rotwelpenschuppe
7392|k|Grünwelpenschuppe
7428|k|Schattenkatzenbalg
7909||Aquamarin
7910|g:41:62:18:1451:Rex Ashil|Sternrubin
7912||Robuster Stein
7971|g:29:52:23:1435:Schlickkriecher|Schwarze Perle
7972|g:49:60:62:1452:Gepeinigter Hochgeborener|Sekret des Untodes
7974||Scharfes Muschelfleisch
8146|g:34:55:39:1434:Schlingendorntiger|Tückische Klaue
8150|g:38:57:50:1446:Dünenzerkracher|Tiefsteinsalz
8151|g:36:43:8:1434:Krieger der Skullsplitter|Fläschchen Mojo
8152|g:44:51:19:1434:Zanzil der Ausgestoßene|Fläschchen großes Mojo
8153|g:40:51:47:1425:Retherokk der Berserker|Wildranke
8154|k|Skorpidschuppe
8165|g:43:62:11:1445:Aschenschwinge|Abgenutzte Drachenschuppe
8167|g:32:50:7:1425:Salzwasserschnappkiefer|Schildkrötenschuppe
8168|g:46:48:2:1419:Schwarzer Töter|Pechschwarze Feder
8169|k|Dicker Balg
8171|k|Unverwüstlicher Balg
8173||Dickes Rüstungsset
8365|a|Rohe Mithrilkopfforelle
8368|k|Dicker Wolfsbalg
8483|g:40:45:6:1446:Schattenmagier der Wüstenläufer|Wasserbeutel eines Wüstenläufers
8831||Lila Lotus
8836|g:60:60:2:1423:Erzmagierin Angela Dosantos|Arthas' Tränen
8838|g:25:55:28:1422:Sabbernder Ghul|Sonnengras
8839|g:34:55:31:1435:Halbwüchsiger Welpe|Blindkraut
8959|g:50:60:5:1435:Sumpfredner|Roher Rückenflossenheilbutt
9060|g:41:41:2:1427:Clunk|Veredelter Mithrilzylinder
9061|g:41:56:4:1427:Clunk|Goblin-Raketentreibstoff
9206|g:44:49:3:1419:Skorpokstecher|Elixier der großen Stärke
9224|g:49:56:4:1425:Seelenfresser der Vilebranch|Trank des Dämonentötens
9259|g:42:51:28:1425:Axtwerfer der Vilebranch|Troll-Stammeshalskette
9262||Schwarzes Vitriol
10285|g:35:56:15:1435:Todesstoßtarantel|Schattenseide
10286|g:39:53:13:1435:Sumpfwandler|Herz der Wildnis
10505|g:41:48:4:1427:Clunk|Robustes Sprengpulver
10561|g:41:41:2:1427:Clunk|Mithrilgehäuse
10592|g:44:52:3:1446:Seeräuber der Südmeerfreibeuter|Katzenaugentrunk
10620||Thoriumerz
10939||Große Magieessenz
10978||Kleiner gleißender Splitter
10998||Geringe Astralessenz
11018|g:49:56:49:1449:Simone die Unauffällige|Un'Goro-Erde
11082||Große Astralessenz
11083||Seelenstaub
11084||Großer gleißender Splitter
11134||Geringe Mystikeressenz
11135||Große Mystikeressenz
11137||Visionenstaub
11138||Kleiner leuchtender Splitter
11139||Großer leuchtender Splitter
11174||Geringe Netheressenz
11175||Große Netheressenz
11176||Traumstaub
11177||Kleiner strahlender Splitter
11178||Großer strahlender Splitter
11184|g:60:60:1:1449:Simone die Unauffällige|Blauer Machtkristall
11185|g:60:60:1:1449:Simone die Unauffällige|Grüner Machtkristall
11186|g:60:60:2:1449:Simone die Unauffällige|Roter Machtkristall
11188|g:60:60:1:1449:Simone die Unauffällige|Gelber Machtkristall
11370||Dunkeleisenerz
11371|b:Bergbau|Dunkeleisenbarren
11382||Blut des Berges
11404|g:53:58:4:1423:Monströse Seuchenfledermaus|Böses Fledermausauge
11407|g:21:30:9:1440:Riesiger Ashenvalebär|Zerrissener Bärenpelz
11754||Schwarzer Diamant
12037|g:30:54:26:1435:Sägezahnkrokilisk|Eigenartiges Fleisch
12184|g:30:49:9:1434:Schlingendornraptor|Raptorfleisch
12202|g:30:56:6:1434:Junger Schlingendorntiger|Tigerfleisch
12203|g:30:54:21:1422:Kranker Wolf|Rotes Wolfsfleisch
12204|g:34:35:2:1443:Gealterter Kodo|Schweres Kodofleisch
12205|g:35:55:13:1435:Todesstoßtarantel|Weißes Spinnenfleisch
12206|g:36:41:5:1435:Schlickkriecher|Zartes Krebsfleisch
12207|g:43:57:25:1425:Plündernde Eulenbestie|Riesenei
12208|g:38:54:17:1422:Kranker Wolf|Zartes Wolfsfleisch
12223|g:6:7:2:1420:Großer Nachtsauger|Fleischiger Fledermausflügel
12359|b:Bergbau|Thoriumbarren
12361||Blauer Saphir
12363||Arkankristall
12364||Gewaltiger Smaragd
12365||Verdichteter Stein
12607||Glänzende chromatische Schuppe
12799||Großer Opal
12800||Azerothianischer Diamant
12803|g:50:56:6:1422:Faulendes Ungetüm|Essenz des Lebens
12804|g:54:59:9:1423:Schattenjäger der Moosschinder|Mächtiges Mojo
12808|g:55:57:4:1422:Skelettkriegsherr|Essenz des Untodes
12809|g:60:61:1:1449:Steinwächter|Wächterstein
12811|g:60:60:2:1423:Demetria|Rechtschaffene Kugel
13422|a|Steinschuppenaal
13444|g:56:61:12:1419:Ilifar|Erheblicher Manatrank
13446|g:51:60:64:1424:Verurteilter Kleriker|Erheblicher Heiltrank
13465|g:46:55:16:1422:Böser Brühschleimer|Bergsilberweisling
13466||Pestblüte
13467||Eiskappe
13468||Schwarzer Lotus
13754|a|Roher glänzender Machtfisch
13755|a|Roher Winterkalmar
13756|a|Roher Sommerbarsch
13758|a|Roher Rotkiemen
13759|a|Roher Nachtflossenschnapper
13760|a|Roher Sonnenschuppenlachs
13888|a|Dunkelklauenhummer
13889|a|Roher Weißschuppenlachs
13890|a|Roher Panzerfisch
13893|a|Großer roher Machtfisch
14047|g:52:60:128:1424:Verdammte Magierin|Runenstoff
14048|g:60:60:1:1451:Lord der Twilight Everun|Runenstoffballen
14227|g:47:56:11:1451:Gretheer|Eisenweberseide
14343||Kleiner glänzender Splitter
14344||Großer glänzender Splitter
15408|g:59:59:1:1451:Totenstachel,k|Schwere Skorpidschuppe
15409||Raffiniertes Tiefsteinsalz
15410|k|Schuppe von Onyxia
15412|g:63:63:2:1444:Lethon,k|Grüne Drachenschuppe
15414|k|Rote Drachenschuppe
15415|g:56:58:3:1447:Azuregos,k|Blaue Drachenschuppe
15416|g:50:58:8:1445:Aschenschwinge|Schwarze Drachenschuppe
15417|k|Teufelssaurierleder
15419|k|Kriegsbärenleder
15420|g:50:56:10:1422:Aasgeier|Eisenfeder
15422|k|Frostsäblerleder
15423|k|Schimärenleder
15564|g:47:51:3:1446:Tollwütige Eiterpfote|Unverwüstliches Rüstungsset
15994||Thoriumapparat
16000||Thoriumröhre
16202||Geringe ewige Essenz
16203||Große ewige Essenz
16204||Illusionsstaub
16885|g:56:58:3:1428:Grark Lorkrub|Schwere Plunderkiste
17010||Feuerkern
17011||Lavakern
17012|k|Kernleder
17056|g:10:24:21:1436:Junger Fleischreißer|Leichte Feder
17203||Sulfuronblock
18255||Runn Tum Knolle
18512|g:54:55:2:1423:Aaslarve|Larvensäure
18562||Elementiumerz
18631||Echtsilberumwandler
18945||Dunkeleisenrückstände
19441|g:52:56:10:1422:Aaslauerer|Riesiger Giftbeutel
19726||Blutrebe
19767||Urzeitliches Fledermausleder
19768||Urzeitliches Tigerleder
19774||Soldarit
19933|g:50:57:9:1451:Krellack|Leuchtendes Skorpidblut
19943||Gewaltig viel Mojo
20381|g:63:63:2:1444:Lethon,k|Traumschuppe
20424|g:55:56:2:1451:Baggerschläger|Sandwurmfleisch
20498|k|Silithidenchitin
20500|k|Leichter Silithidenknochenpanzer
20501|k|Schwerer Silithidenknochenpanzer
20513|g:60:60:4:1451:Purpurroter Templer|Abyssisches Wappen
20514|g:62:62:4:1451:Der Fürst der Asche|Abyssisches Siegel
20515|g:63:63:4:1451:Lord Skwol|Abyssisches Szepter
20520||Dunkelrune
20725||Nexuskristall
21024|g:60:62:4:1444:Arkaner Chimaerok|Chimaeroklenden
21071|a|Roher Weisenfisch
21153|a|Roher großer Weisenfisch
22202||Kleiner Obsidiansplitter
22203||Großer Obsidiansplitter
22373||Kampfzerschlissenes Lederstück
22374||Kampfzerschlissenes Kettenstück
22375||Kampfzerschlissenes Plattenstück
22376||Kampfzerschlissenes Stoffstück
22525|g:53:59:5:1423:Nerubischer Aufseher|Teile einer Gruftsatanskreatur
22526|g:51:58:14:1423:Lord Finstersense|Knochenfragmente
22527|g:54:60:20:1427:Smoldar|Kern der Elemente
22528|g:45:57:14:1427:Entführer der Dunkeleisenzwerge|Dunkeleisenfragmente
22529|g:45:53:7:1448:Donnerstampfer der Eisenstämme|Wildwedel
22682||Gefrorene Rune
248819||Teufelskristall
248821||Dämonensalbei
248823||Mahrblatt
248824|g:55:62:4:2482:Hyjalbär|Teufelsbalg
248825|g:55:62:4:2482:Hyjalbär|Teufelsleder
249274||Würgerebe
249391||Pyrit
249424||Rosenkappe
249425||Bauxit
249426||Pechblende
249428|g:30:31:1:1431:Besudelter Nachtheuler|Makelloser Balg
249429|g:47:59:20:1447:Blaudrachenbrut|Makellose Schuppe
249726|b:Bergbau|Azerothium Bar
249796|g:55:56:2:2482:Hyjalbär|Hyjal Berries
251291|b:Bergbau|Heavy Thorium Bar
255007|g:8:10:3:1436:Erntegolem|Golemisofeder
255645|g:40:51:4:1446:Skorpidjäger|Geschwollener Giftbeutel
273125||Lichs Zeigefinger
273127||Golemherz
273128||Funke des Schöpfers
273129||Essenz der Anarchie
273130||Untoter Motor
273131||Schreie in Flaschen]],
}
