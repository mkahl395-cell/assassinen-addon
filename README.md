# Assassinen – Addon für WoW Forever

Kill-Tracker, Späher, Alarme, Rangliste und Gruppen-Werkzeuge für die Gilde **Assassinen**.

## Installieren und aktuell halten

1. **[Assassinen-Update.bat herunterladen](https://github.com/mkahl395-cell/assassinen-addon/releases/latest/download/Assassinen-Update.bat)**
2. Doppelklicken. Beim ersten Mal fragt Windows evtl. nach („Windows hat den PC geschützt“ → *Weitere Informationen* → *Trotzdem ausführen*).
3. Der Updater sucht den WoW-Forever-Ordner (findet er ihn nicht, wählst du den Ordner `_forever_` aus), installiert die neueste Version und legt auf dem Desktop die Verknüpfung **Assassinen-Update** an.
4. Ab jetzt: **vor dem Spielen einfach die Verknüpfung „Assassinen-Update“ starten.** Sie holt neue Versionen automatisch und startet danach Battle.net.

Im Spiel sagt das Addon außerdem Bescheid, wenn jemand aus der Gilde schon eine neuere Version hat.
`/assa versionen` zeigt, wer welche Version nutzt.

## Ohne Updater

[Neueste Version](https://github.com/mkahl395-cell/assassinen-addon/releases/latest) → `AssassinenKills.zip` herunterladen und den Ordner `AssassinenKills` nach
`…\World of Warcraft\_forever_\Interface\AddOns\` entpacken. Danach WoW neu starten.

## Aussehen

Die Fenster sind im **Blutbuch**-Design: Pergament im roten Lederrahmen, die Intel-Zentrale als aufgeschlagenes Buch, Wachssiegel und Blutspritzer. Bei jedem Kill erscheint kurz ein Steckbrief.
`/assa design dunkel` schaltet auf das alte dunkle Aussehen zurück (`/assa design buch` wieder auf das Buch, danach `/reload`). `/assa steckbrief aus` schaltet den Steckbrief ab. Auf Schlachtfeldern und in der Arena erscheint er nicht (`/assa steckbrief bg an` schaltet ihn dort ein).

## Profile

In der Intel-Zentrale (Rechtsklick auf den Minimap-Knopf) einen Feind auswählen und **Merken** klicken. Unter „Warum auf der Liste“ den Grund eintippen, darunter Erlebnisse – jeweils mit Enter speichern. Alle gemerkten Feinde stehen im Reiter **Gemerkt**. Per Befehl: `/assa merken <Name> [Grund]`.
**Teilen** schickt den Grund und deine letzten 5 Erlebnisse: Klick an die Gilde, Shift+Klick an die Gruppe, Strg+Klick an den Spieler im Ziel (oder `/assa teilen <Name> [Spieler]`).

## Neutrale Städte

In Beutebucht, Gadgetzan, Ratschet, Ewige Warte und anderen neutralen Orten warnen nur noch KOS, Aufträge und Fehden. `/assa neutral aus` schaltet das ab, `/assa neutral hier` trägt einen fehlenden Ort ein.

## Abklingzeiten

Über den Namensplaketten der Feinde erscheinen Symbole für wichtige PvP-Fähigkeiten, die gerade abklingen (Verschwinden, Blenden, Eisblock, Gegenzauber, Psychischer Schrei, Abfangen, PvP-Schmuck …) mit Restzeit. Die Zeiten sind Grundwerte ohne Talente. `/assa cds test` zeigt drei Beispiel-Symbole über deinem Ziel, `/assa cds 30` macht sie größer, `/assa cds aus` schaltet sie ab.

## Schlachtfelder

Auf Schlachtfeldern und in der Arena ist die Kill-Erfassung komplett aus: keine Kills, keine Tode, keine Screenshots, kein Steckbrief, keine Meldungen. Es zählt nur Open-World-PvP. Die Webseite nimmt Schlachtfeld-Kills auch nicht an.

## Warnungen an/aus

Ganz links in der Kommando-Leiste schaltet **An/Aus** alle Warnungen, Töne und Einblendungen ab, bis du wieder klickst (dann steht dort „Aus“). Kills, Tode und Screenshots werden weiter erfasst. Per Befehl: `/assa warnungen an|aus`.
Der Knopf **Gift** schaltet nur den Giftwächter ein und aus (kein Gift auf den Waffen, Gift läuft ab, kein Blitzstrahlpulver).

## Aufträge ohne Auftraggeber-Addon (Gildenleiter)

Wer im Spiel einen Auftrag gibt, braucht kein Addon. Der Gildenleiter öffnet das Kontor (`/assa kontor`) und klickt **Neuer Auftrag** (oder `/assa kontor neu`): Ziel (oder „Mein Ziel“ fürs aktuelle Ziel), Anzahl Kills, Gold, Auftraggeber und Grund eintragen, „Bezahlt“ ja/nein, „Anonym“ ja/nein, **Anlegen**.
Danach wie gewohnt **Vergeben** – die Kills zählen automatisch, oder **Erfüllt** schließt ihn von Hand. Kam das Gold erst später, bestätigt **Bezahlt** die Zahlung. Sobald der Gildenleiter hochlädt, stehen die Aufträge auf der Webseite unter „Aufträge“ und zählen bei den erfüllten Aufträgen mit.

## KOS und Aufträge löschen (Gildenleiter)

Für die ganze Gilde löschen kann nur der Gildenleiter:
- **KOS weg** (Akte, Rechtsklick in der Liste oder Kommando-Leiste) fragt nach: **Für alle** oder **Nur KOS bei mir**.
- Hat ein Ziel einen Auftrag, steht in der Akte statt „Auftrag“ der Knopf **Löschen**.
- Im Kontor löscht **Löschen** den gewählten Auftrag. Offene verschwinden nach dem nächsten Hochladen auch von der Webseite, erfüllte zählen dort weiter.
- Per Befehl: `/assa loeschen <Name>`.

Bilanz, Notizen und Erlebnisse bleiben erhalten. Wer offline war, bekommt die Löschung, sobald er und der Gildenleiter gleichzeitig online sind. Alle brauchen dafür Version 1.16.0. Bei allen anderen Mitgliedern gilt „KOS weg“ weiter nur für die eigene Liste.

## Befehle

`/assa` zeigt alle Befehle. Fast alles geht auch per Klick über die Kommando-Leiste (`/assa leiste`).
