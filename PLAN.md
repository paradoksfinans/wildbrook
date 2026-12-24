# Wildbrook · Plan für die erste spielbare Version

## Look
- Art: weiches Low-Poly in 3D. Klare Facetten, runde Silhouetten, einfarbige Flächen, sanfte Schatten, warmes Licht.
- Licht: `WasdLook3D` mit Tageslauf (Sonnenaufgang 6 Uhr, Untergang 18 Uhr), weiche Schatten, Bodennebel in der Ferne.
- Palette: Wiesengrün als Hauptfarbe, Blaugrün für Schatten und Ferne, Creme und Terrakotta für Häuser. Koralle/Orange bleibt Akzent für Wichtiges.
- Oberfläche: `WasdUi` im Look `light`, Akzent Koralle, alle Texte auf Deutsch.

## Kreislauf
pflegen → trainieren → Rennen reiten → Münzen verdienen → züchten → Fohlen aufziehen

## Regeln
- Meter, +Z ist vorne (Godot), Ursprung am Boden.
- Modelle: `assets/blend/*.py` → `models/*.glb`. Laub heißt als Material `Leaf`, Fell `Coat`, Mähne `Mane`.
- Tiere sterben nicht und nehmen keinen bleibenden Schaden.
- Seltenheit (Aussehen) und Leistung sind getrennt.

## Welt (x nach Osten, z nach Süden)
- Hof westlich des Bachs: Haus (-40,-13), Stall (-20,-14), Koppel x -50..-18, z 8..32
- Bach bei x≈0, Brücke bei (0,0), Weg von Hof zu Dorf entlang z=0
- Dorf östlich: Platz (42,0) mit Brunnen, Häuser, Futterladen, Züchterin
- Rennbahn nördlich: Mitte (95,-95), Geraden 90 m, Kurvenradius 28 m

## Code
- `scripts/game.gd` (Autoload `Game`): Spielstand, Zeit, Geld, Pferde, Ziele, Speichern
- `scripts/genetics.gd`: Gene, Vererbung, Aussehen, Stammbaum, Prognose
- `scripts/land.gd`: Gelände, Wege, Bach, Rennbahn als Funktionen
- `scripts/world.gd`: Aufbau der Welt, Licht, Kamera, Spielablauf
- `scripts/horse_visual.gd`, `scripts/horse.gd`: Pferdemodell mit Gangarten, Verhalten auf der Koppel
- `scripts/person.gd`, `scripts/player.gd`: Figuren und Steuerung
- `scripts/race.gd`: das Rennen
- `scripts/menus.gd`: Pferdekarte, Zucht, Stammbaum, Läden, Geburt
- `scripts/sfx.gd` (Autoload `Sfx`): Klänge und Musik


## Version 0.2
- Tiere: `critters.gd` (Daten, Vererbung), `critter.gd` und `critter_visual.gd` (Verhalten, Bewegung), `wild.gd` (Wildtiere). Modelle aus `assets/blend/animals.py`.
- Hofleben: `life.gd` (Feld, Angeln, Holz, Wetter, Jahreszeiten, Mondpferd, Spaziergänger), `farm_menus.gd` (Menüs dazu).
- Rennen: `race.gd`, Wettbewerbe in `Game.RACES`, Pokal in `Game.CUP`.
- `bake.gd` fasst Figuren zu einem Zeichenaufruf zusammen.
- Tests immer mit dem Startargument `--test` (eigener Spielstand `user://test.save`).

## Weg von 0.2 zu 1.0

Ein zusammenhängendes Gelände: `Land.AREAS` beschreibt die Gebiete, jedes wird einmal freigeschaltet und ist danach frei begehbar.

| Version | Inhalt |
| --- | --- |
| 0.3 Farben | Kräftigeres Grün, bunte Laubbäume, Blumenteppiche, türkises Wasser, bunte Häuser und Wimpel |
| 0.4 Große Welt | Sonnenfelder, Kristallsee mit Paradiesinsel, Silberberge, Frosttal, Königliche Arena, Großes Gestüt, Karte (M) mit Schnellreise |
| 0.5 Tiere | Taube, Falke, Gans, Pfau, Flamingo, Papagei, Schildkröte, Capybara, Känguru, Roter Panda, Pinguin, Rentier; seltene Wildtiere mit Bedingungen |
| 0.6 Wettbewerbe | Hunde-Agility, Schafe hüten, Katzen-Parcours, Hühner-Olympiade, Kaninhop, Flugwettbewerb, sieben Ligen von Bronze bis Legende |
| 0.7 Hof | Freies Bauen und Dekorieren, Käserei, Mühle, Webstube, Küche, Werkstatt, Hofladen, Gewächshaus, Erze |
| 0.8 Zucht | Genlabor, Blutlinie mit Namen, Deckhengste, Auktionen, Seniorenweide, Zuchtrekorde, Halle der Champions |
| 0.9 Leben | Vier Jahreszeitenfeste, Geschichte, Erfolge, Tierlexikon |
| 1.0 | Feinschliff, Balance, Abspann, kompletter Durchlauf |

Gebiete (x, z, Breite, Tiefe): Tal -72,-140,250,192 · Sonnenfelder -72,52,130,110 · Kristallsee 58,52,120,130 · Arena 178,-140,110,100 · Gestüt 178,-40,110,92 · Silberberge 30,-250,148,110 · Frosttal -72,-250,102,110


Stand 17.12.2026: 0.3 bis 1.0 sind gebaut. Code dazu: `contests.gd` (Tierwettbewerbe), `realm.gd` und `realm_menus.gd` (Gebiete, Auktion, Seniorenweide), `yard.gd` und `yard_menus.gd` (Bauen, Werkstätten), `craft.gd` (Gebäude und Rezepte), `hall_menus.gd` und `badges.gd` (Labor, Trophäenhalle, Erfolge), `fests.gd` (Feste), `vivid.gd` (Farben). `trial.gd` hilft nur beim Testen mit `--test`.

## Version 1.2

- Wirtschaft (	rade.gd): Wer viel vom Gleichen verkauft, drückt den Preis. Lieferungen an Städte bringen Ansehen, Dorfprojekte dauerhafte Vorteile.
- Tierübersicht (herd_menus.gd): alle Tiere mit Filtern, Sortierung und Mehrfachauswahl; Hoftiere trainieren Tempo, Geschick und Ruhe.
- Wettbewerbe (circuit.gd, contests.gd): Aufstieg über Ligapunkte, ab Platin die nationale Tour, ab Championliga und Landestitel die internationale. Finale einmal je Jahreszeit.
- Sammeln (inds.gd, seek.gd): Funde nach Gebiet, Jahreszeit und Uhrzeit, Museum im Dorf, Schatzkarten, besondere Orte.
- Hofbuch (office_menus.gd): Taste J, Tiere: Taste T.
