# Lehrvideo-Projekt starten

## Projektordner anlegen

Öffne in deinem normalen Benutzerkonto ein Terminal im Template und führe den
Startbefehl aus. Der übergeordnete Zielordner muss bereits vorhanden sein.

```bash
./lehrvideo/projekt-start.sh "Mein Lehrvideo"
```

Der Befehl endet nach dem Anlegen des Projekts und zeigt den neuen Pfad an.
Standardmäßig liegt der Projektordner unter
`~/Projekte/Treffpunkt Linux/YT-Beiträge/`. Über den zweiten Parameter lässt
sich ein anderer vorhandener Zielordner angeben.

- `planung/PLANUNG.md` enthält Arbeitstitel, Zielgruppe, Lernziel, nötige
  Vorkenntnisse, geschätzte Dauer und Prüfkriterien.
- `drehbuch/DREHBUCH.md` enthält eine kopierbare Szene mit Dauer, sichtbarer
  Handlung, Sprechertext, Einblendungen und Kamerastatus.
- `material/`, `aufnahmen/`, `schnitt/` und `export/` stehen für die Arbeit am
  jeweiligen Video bereit.

Öffne zum Weiterarbeiten den ausgegebenen Projektordner und lies Planung und
Drehbuch. Ein erneuter Start mit demselben Namen meldet den belegten Pfad. Zum
Ausprobieren wähle einen freien Namen oder gib einen anderen Zielordner an.

## Aufnahme vorbereiten

Die Aufnahmeumgebung ist für bspwm unter X11 vorgesehen. Wähle **1920 × 1080 im
Querformat**. Verwende helle Schrift auf dunklem Hintergrund für Terminal und
grafische Anwendungen. Stimme Schriftgröße und Bedienelemente so ab, dass beides
auf einem Smartphone im Querformat ohne Zoomen lesbar ist.

Die Kamera soll beim Start ausgeblendet bleiben. Für die Aufnahmeumgebung ist
die vorhandene Tastenzuordnung `Super+Alt+C` zum Ein- und Ausblenden des kleinen
Kamerafensters vorgesehen. Schiebe das Fenster bei Bedarf so, dass Befehle,
Ausgaben und Bedienelemente sichtbar bleiben. `Super+Alt+S` ist für Start und
Ende des Screencasts vorgesehen. Die Einrichtung und Prüfung der Tastenkürzel
gehört zur separaten Lehrvideo-Aufnahmeumgebung.

## FFmpeg-Aufnahmeprofil verwenden

Das [Aufnahmeprofil](lehrvideo/aufnahme.sh) ist für eine X11-Sitzung mit FFmpeg,
`libx264` und PulseAudio oder einer PipeWire-Pulse-Kompatibilitätsschicht
vorgesehen. Führe es im Aufnahmekonto mit dessen `DISPLAY` und Zugriff auf
dessen Audioquellen aus. Das Profil erfasst ab der linken oberen Ecke des
Displays 1920 × 1080 Pixel bei 30 Bildern pro Sekunde. Eine passend eingestellte
X11-Auflösung lässt den Bildausschnitt vor der Aufnahme vollständig prüfen.

Im folgenden Beispiel steht `projekt` für einen vorhandenen Lehrvideo-Ordner, in
dessen `aufnahmen/` das Aufnahmekonto schreiben kann. Rufe pro Aufnahme jeweils
einen der Befehle aus dem Template auf.

Wenn du Projekte im Hauptkonto anlegst, kann das Aufnahmekonto zunächst im
eigenen `Videos`-Ordner aufnehmen. Die ausgewählten Dateien kommen danach in
`aufnahmen/` des Lehrvideo-Projekts.

```bash
./lehrvideo/aufnahme.sh live "$projekt/aufnahmen/live.mkv"
./lehrvideo/aufnahme.sh bild "$projekt/aufnahmen/bild.mkv"
./lehrvideo/aufnahme.sh stimme "$projekt/aufnahmen/sprechertext.wav"
```

`live` erfasst Bild und Mikrofon. `bild` erfasst das Bild für die spätere
Vertonung, die `stimme` separat als WAV aufzeichnet. Beide Mikrofonmodi
verwenden standardmäßig das Standardmikrofon der Aufnahmesitzung. Ist die
Standardquelle ein Ausgangsmonitor, verlangt das Profil eine Mikrofonquelle. Mit
`pactl list short sources` kannst du die verfügbaren Quellen prüfen. Bei Bedarf
gibst du die Quelle des Mikrofons ausdrücklich an. Mit einer benannten Tonquelle
für die Anwendung legt das Profil eine zusätzliche Audiospur in der MKV-Datei
an. Die Anwendungsquelle sollte nur die gewünschte Anwendung führen.

```bash
./lehrvideo/aufnahme.sh live "$projekt/aufnahmen/live.mkv" default "$anwendungston"
./lehrvideo/aufnahme.sh bild "$projekt/aufnahmen/bild.mkv" "$anwendungston"
```

Beende die Aufnahme mit `q` im Startterminal und öffne danach die Datei im
Projektordner. Verwende für jeden weiteren Durchlauf einen freien Dateinamen.
Für die nachträgliche Vertonung importierst du Bildaufnahme und Sprecherdatei in
den Schnitt und richtest den Text an der sichtbaren Handlung aus.
