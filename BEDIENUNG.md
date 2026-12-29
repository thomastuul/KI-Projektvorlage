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
