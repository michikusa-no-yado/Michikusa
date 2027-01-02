# Michikusa

Das kostenlose Gilden-Addon von **Michikusa no Yado** für World of Warcraft Forever (1.60.1). Oberfläche auf Deutsch.

- **Karte und Weg:** Pfeil und Linie zum Ziel, Gasthäuser, Flugpunkte, Lehrer, Händler
- **Quests:** Stand der Gruppe, Teilen, Hinweise auf fehlende Vorquests
- **Dungeons:** Karten mit Bossen, Beute, Quests und Schlüsseln, dazu ein Lauf-Fenster
- **Vorbereiten:** Schritt für Schritt zeigt dir jede Dungeonseite, welche Aufgaben du dir vorher holst und wie du hinfindest
- **Ratgeber:** Schatzkammer mit großen Taschen, Berufe, die sich in der Gruppe ergänzen
- **Steckbrief:** Platz und Aufgaben einer Figur, dazu deine eigene Notiz
- **Start-Assistent:** Einsteiger, Ausgewogen oder Schlank. Bist du neu dabei, nimmt das Addon keine Quests an, plündert, repariert und verkauft nichts, solange du das nicht einschaltest. Steigst du von OneForAll um, gelten deine alten Einstellungen weiter
- **Auktionspreise:** ein Klick auf *Alle Preise einlesen*, kein zweites Addon nötig
- **Größere Tasche:** auf den Platz der alten ziehen, das Addon räumt den Inhalt um. Reicht der Platz nicht, sagt es dir, was fehlt
- **Anprobe:** Beim Händler und im Auktionshaus trägt deine Figur den Gegenstand zur Probe
- **Jäger:** *Was lohnt sich?* und *Höhere Ränge* zeigen, was dein Tier als Nächstes lernt und wo
- **Was kann ich?** Transmogrifikation, Barbier, Bank und mehr, dazu 31 kurze Tipps
- **Berufe lernen:** dein nächster Schritt, Lehrer und Werkzeug, Farmstellen passend zu deiner Fertigkeit
- **Berater:** Talente, Ausrüstung, eine Ampel beim Würfeln (gewürfelt wird nur mit deinem Klick), Jägertiere
- **Gilde:** Planer mit Kalender, Beitrittswünsche, Einladen
- **Leisten:** gemeinsame Tasten für alle Charaktere, freiwillig, braucht Bartender4

## Einbauen

**Mit WowUp** (ab 2.24): *Addons holen*, *Von URL installieren*, diese Adresse eintragen: https://github.com/michikusa-no-yado/Michikusa
WowUp meldet danach auch neue Fassungen. Dieser Weg ist neu. Klappt er bei dir nicht, nimm die ZIP.

**Von Hand:** Unter *Releases* die Datei `Michikusa-…-forever.zip` laden, entpacken und den Ordner `Michikusa` nach `_forever_/Interface/AddOns` legen. Das Spiel dabei schließen.

Im Spiel öffnet `/michi` das Menü.

## Gut zu wissen

Das Addon ist noch jung. Vieles ist bisher nur mit Prüfprogrammen getestet, noch nicht im Spiel.

Deine Aktionsleisten stellt das Addon erst um, wenn du es einschaltest. Gleich nach dem Einbau belegt es ein paar freie Tasten und blendet die lange Questliste rechts aus (zurück mit `/qf liste`). Deinen Standort sieht die Gilde erst, wenn du zustimmst. Was das Addon im Spiel an Gilde und Gruppe sendet, steht in `Michikusa/LIESMICH.txt`. An fremde Server sendet es nichts.

Fragen und Fehler: https://discord.gg/HFdZaYVEfE

## Quelltext und Lizenz

GNU General Public License 3.0 oder später, siehe `LICENSE`. Der Ordner `Michikusa` ist der vollständige, lesbare Quelltext. `python packen.py` baut daraus dieselbe ZIP wie unter *Releases*.

Enthält eine geänderte Fassung von **OneForAll** 6.22.0 von Smoergi (GPL-3.0). OneForAll ist nicht verantwortlich für diese Fassung. Alle Änderungen und Quellen stehen in `Michikusa/AENDERUNGEN.txt`.

Quests, Orte und Händler stammen aus **QuestieDB** vom Questie-Team. Das Team erlaubt das Kopieren unter der GPL 3, kann das aber nicht für alle früheren Mitwirkenden zusagen. Wir gehören nicht zu Questie. Geht es um deine Daten, melde dich im Discord, dann nehmen wir sie heraus.

Kein Produkt von Blizzard Entertainment und nicht mit Blizzard verbunden. World of Warcraft ist eine Marke von Blizzard Entertainment, Inc.

## English

A free guild addon for World of Warcraft Forever by *Michikusa no Yado*. The interface is German. The addon is still young, many parts have only been tested with test programs, not in the game. Install it with WowUp ("Install from URL") using this repository's address, or unzip the release into `_forever_/Interface/AddOns`. GPL-3.0-or-later. It contains a modified version of OneForAll 6.22.0 by Smoergi, and quest data from QuestieDB. Not affiliated with OneForAll, Questie or Blizzard Entertainment.
