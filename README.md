# Wildbrook

Ein gemütliches Zucht- und Hofspiel: Pferde und andere Tiere pflegen und züchten, Rennen reiten, den Hof ausbauen und ein ganzes Tal entdecken. Kein Tier leidet oder stirbt hier.

## Auf dem iPhone spielen

1. Die Spielseite in Safari öffnen: https://paradoksfinans.github.io/wildbrook/
2. Auf **Teilen** tippen und **Zum Home-Bildschirm** wählen.
3. Wildbrook über das neue Symbol starten und das Handy quer halten.

Der erste Start lädt rund 75 MB, am besten im WLAN. Danach liegt das Spiel auf dem Gerät. Der Spielstand wird nur auf dem Gerät gespeichert. Safari und das Symbol auf dem Home-Bildschirm haben getrennte Spielstände.

Steuerung: links unten laufen, rechts die Knöpfe, zum Umsehen über den Bildschirm wischen, mit zwei Fingern näher heran.

## Am Computer

Die Spielseite läuft auch im Browser am Computer. Zum Bearbeiten den Ordner mit Godot 4.8 öffnen. Steuerung: WASD, E, Umschalt, B, N, M, H.

## Aufbau

- `scripts/`, `shaders/`, `models/`, `audio/`: das Spiel
- `assets/blend/`: Python-Skripte, aus denen die Modelle in Blender entstehen
- `web/`: Vorlage der Spielseite, `web/seite_bauen.ps1` baut daraus und aus dem Web-Export den Ordner `docs/`
- `docs/`: die fertige Spielseite

Gebaut mit der Godot Engine und WASD Engine, Klänge und Musik mit ElevenLabs. Fremde Bestandteile stehen in `THIRD_PARTY_NOTICES.md`.