# Werkzeuge und Projektprüfungen

## Was passt zu meinem Projekt?

- **Basisprojekt** – Prüfe mit dem [Plan](PROJECT_PLAN.md), was gelungen
  ist und was du selbst entscheiden musst. Kannst du etwa eine beschriebene
  Übung allein nachvollziehen? Öffne die [Übergabe](UEBERGABE.md). Vergleiche
  den nächsten Schritt mit dem tatsächlichen Ergebnis. Nenne fehlende Belege.
  Für diese fachliche Prüfung brauchst du weder Terminal noch zusätzliche
  Software. Verwendest du Git, prüfe vor der
  [Freigabe](INITIALISIERUNG.md#3-abschluss) zusätzlich mit
  `./scripts/doctor.sh` die Arbeitskopie, den Hook und die Push-Ziele.
- **Mit Projektprüfungen** – Kombiniere diese Beurteilung mit wiederholbaren
  technischen Tests. Bei der Einrichtung gehört eine gezielte Gegenprobe dazu.
  Teste zum Beispiel, ob ein absichtlich falscher Gruß tatsächlich auffällt.
- **Pflege der Vorlage** – Prüfe die Anleitung, die Kopierliste, beide Demos,
  die Einrichtung und das Verhalten bei Fehlern in separaten Kopien.

[Werkzeuge für dein Betriebssystem](VORAUSSETZUNGEN.md) ·
[Befehle ausführen](TERMINAL.md) · [Hilfe](HILFE.md)

## Eine Aussage prüfen

Nutze die [Ergebnisprüfung](../skills/ergebnispruefung/SKILL.md) für
eine konkrete Fassung. Für eine [Fotolektion](examples/fotografie/PILOT.md)
können drei Aussagen gleichzeitig zu verschiedenen Urteilen führen.

- **Bestätigt.** Die vier geplanten Szenen dauern zusammen 60 Sekunden.
  Die Abschnitte umfassen 10, 15, 15 und 20 Sekunden.
- **Widerlegt.** Die Behauptung, alle vier Szenen seien gleich lang,
  scheitert schon am Vergleich der ersten beiden Abschnitte.
- **Nicht feststellbar.** Ob eine Anfängerin alle Schritte in einer Minute
  schafft, bleibt ohne Praxisprobe offen.

Die [Übergabe des Fotoprojekts](examples/fotografie/docs/UEBERGABE.md)
hält die ausstehende Probe fest. Auch ein bestätigtes Kriterium ersetzt
keine Abnahme. [Prüfauftrag zum Kopieren](../prompts/pruefung.md)

## Wiederholbare Vorgänge testen

Ein Import soll dieselbe Lieferung nach einem Abbruch fortsetzen können.
Plane mit der [Testplanung](../skills/testplanung/SKILL.md) zunächst einen
vollständigen Lauf mit erfundenen Daten. Vergleiche damit einen zweiten
Lauf derselben Lieferung und einen Neustart nach der Buchung, aber vor
dem Export. In beiden Fällen muss der Bericht vollständig sein und jede
Buchung genau einmal vorkommen. Eine neue Lieferung mit eigener Kennung
und demselben Betrag muss dagegen eine weitere Buchung erzeugen.

Bei möglichen gleichzeitigen Läufen prüfe auch diesen Fall. Verwende für
solche Versuche eine freigegebene Testkopie ohne echte Außenwirkung.
Eine geplante Probe ist noch kein durchgeführter Test.

## Voraussetzungen und optionale Prüfungen

`./scripts/doctor.sh --requirements` nennt die Werkzeuge für den aktuellen
Zustand. In einer frischen Vorlage zeigt es die Voraussetzungen **für die
Vorlagenprüfung**. Für die Diagnose mit `./scripts/doctor.sh` brauchst du
Bash, `dirname`, `grep` und `cat`.

| Profil                | Voraussetzungen                                |
| --------------------- | ---------------------------------------------- |
| Basisprojekt ohne Git | Keine Prüfwerkzeuge nötig, Diagnose freiwillig |
| Basisprojekt mit Git  | Diagnose vor der Freigabe erforderlich         |
| Lokale Projektprüfung | Diagnose, cksum und eigene Prüfwerkzeuge       |
| GitHub-Projekt        | Wie lokal, zusätzlich Git und Ruby mit YAML    |

In einer Git-Arbeitskopie benötigen die lokalen Prüfungen auch ohne Remote
Git, `sha256sum` und `sed`. Die Diagnose nennt Pfad, installierte und erwartete
Version sowie den Integritätsstatus des [Push-Schutzes](INITIALISIERUNG.md#git-push-ziel-prüfen-und-absichern).
Die Vorlagenprüfung testet in getrennten Kopien. Prüfe die tatsächlich
verwendete Installation separat mit `./scripts/doctor.sh`.

Die vollständige Vorlagenprüfung benötigt auch im entpackten ZIP Git für
die Testprojekte, Ruby mit YAML, Python 3 und Unix-Werkzeuge wie GNU sed,
sha256sum und mktemp.

Die Archivprüfung benötigt die mitgelieferten Ausführungsrechte und den
symbolischen Link `.agents/skills`. Im entpackten Ordner können einzelne
Programme den Link als gewöhnliche Datei ablegen. In diesem Fall hilft der
[Katalog](../skills/README.md) beim Arbeiten. Für einen vollständigen
Vorlagentest verwende eine Kopie mit erhaltenem Link und Ausführungsrechten.

## Lokale Prüfung auf Zugangsdaten

Mit `git config --local checks.gitleaksDocker true` aktivierst du für dieses
Repository das lokale Docker-Image `ki-projekte-gitleaks:8.30.1`. Es benötigt
Git und Gitleaks 8.30.1 als Einstiegspunkt. Die Einstellung gilt für alle
Arbeitskopien desselben Git-Repositorys. Ein neuer Klon benötigt sie erneut.

Für die Vorlage führt `./scripts/check.sh --template` den Scan aus.
Im eingerichteten Projekt führt `./scripts/check.sh` dann
`./scripts/check.sh --secrets` automatisch mit aus. Der Container liest das
Projekt ohne Netzwerkzugriff und beendet sich selbst. Fehlt das lokale Image,
schlägt die Prüfung fehl. Sie lädt nichts nach.

Geprüft werden das Arbeitsverzeichnis und die Historie aller lokal verfügbaren
Git-Referenzen einschließlich der lokal bekannten Remote-Branches. Ein flacher
Klon genügt nicht. Die Ausgabe enthält keine Funddetails. Status 0 bedeutet
keine Treffer nach den verwendeten Regeln, 1 bedeutet Treffer und 2 eine
unvollständige Prüfung. Ein sauberer Scan schließt übersehene Geheimnisse
nicht aus.

Ohne lokale Docker-Aktivierung nutzt der Einzelaufruf ein installiertes
Gitleaks mit `git` und `dir` oder der älteren Schnittstelle `detect`.
Die Scanner-Abnahme verwendet nur erfundene Daten in einem temporären
Repository.

`./scripts/check.sh --help` und `./scripts/doctor.sh --help` erklären Optionen
und die [Rückgabecodes](GLOSSAR.md#prüfen-und-bereitstellen). Verwende jeweils
eine Option. Für technische Details zur gewählten Arbeitsweise nutze
`./scripts/doctor.sh --verbose`.

## Prüfungen

Starte die Befehle im Hauptverzeichnis deiner Kopie.

- `./scripts/check.sh --minimal` prüft die Grundstruktur und die Bash-Syntax
  der Prüfskripte und von `examples/*.sh`. Wenn die Projektkopie ein eigenes
  Git-Repository hat, prüft der Befehl den Git-Diff der unvorgemerkten und
  vorgemerkten Änderungen ausschließlich auf Konfliktmarker und Leerraumfehler.
- `./scripts/check.sh --template` prüft die Vorlage samt CI-Konfiguration.
  Diesen Befehl nutzt die mitgelieferte CI.
- `./scripts/check.sh --structure-only` prüft Grundstruktur, Skriptsyntax
  und einfache lokale Dateilinks. Das ist bei reinen Textänderungen nützlich.
- `./scripts/doctor.sh` meldet offene Schritte und führt keinen Projektcode
  aus. Bei einer frischen Vorlage sind offene Aufgaben und Code 1 normal.
- `./scripts/check.sh` bricht bei vorhandener `.template-state` mit Code 2 ab,
  sofern alle vorherigen Prüfungen erfolgreich waren. Vergleiche vor der
  [Freigabe](INITIALISIERUNG.md#3-abschluss) auch die Meldung.
  Nach der Einrichtung kontrolliert es Plan, Übergabe, Verweise und gewähltes
  Profil. Im Basisprojekt endet die optionale Prüfung hier. In den technischen
  Varianten folgen Architektur, Workflow, Nachweis und die eigene Projektprüfung.
  Bei Git prüft es die Arbeitskopie und alle eingerichteten Push-Ziele.
  Bei einem lokalen Aufruf prüft es auch ohne Remote den
  [wirksamen Push-Hook](INITIALISIERUNG.md#git-push-ziel-prüfen-und-absichern).

Die Linkprüfung erfasst einfache relative Markdown-Dateilinks in den
Hauptdokumenten, direkt in `docs/`, in den Entscheidungen, Aufträgen und
Arbeitsanleitungen. Sie prüft weder Internetseiten noch die Bedeutung der
Verweise. Kontrolliere nach dem Einrichten auch Abschnittsziele, Referenzen und
selbst ergänzte Unterordner. Die Prüfung der Übergabe erkennt Platzhalter,
fehlende Pflichtzeilen und fehlende Dateiverweise im Startauftrag. Vergleiche
Angaben und Prüfergebnisse weiterhin mit den Originaldateien. Die Formprüfung
vergleicht keine Commit-IDs und fragt keine externen Dienste ab. Prüfe im
neuen Chat, ob lokale Änderungen auffallen, historische Belege richtig
zugeordnet werden und fehlender Zugriff als Prüfgrenze erkennbar ist.

## Checkliste zur Projekteinrichtung

Folge der [Einrichtung](INITIALISIERUNG.md). Die folgenden Befehle
betreffen ausschließlich die Variante mit automatisierten Projektprüfungen.

### Projektprüfung

Eine ausführbare Datei darf direkt als Programm gestartet werden. Lass deinen
Assistenten den folgenden Schritt nach Freigabe ausführen. Die Beispielbefehle
setzen voraus, dass noch keine eigene Datei existiert.

Lege das ausführbare Skript `scripts/project-check.sh` an.

```bash
cp scripts/project-check.sh.example scripts/project-check.sh
chmod +x scripts/project-check.sh
```

Die Kopie bricht zunächst absichtlich ab. Ersetze ihren Inhalt durch die
Prüfbefehle deines Projekts. Das folgende Schema zeigt die Reihenfolge. Jede
Zeile mit `your-` steht für einen echten Befehl, den du einsetzen musst.

```bash
#!/usr/bin/env bash
set -euo pipefail

your-build-command
your-test-command
your-lint-command
your-format-check-command
```

## Schutz des Vorlagen-Downloads

Die Vorlagenprüfung vergleicht den Arbeitsbaum mit
`scripts/template-files.txt`. Wenn die Projektkopie ein eigenes Git-Repository
hat, vergleicht sie das ZIP von `HEAD` mit der Liste aus **diesem Commit**.
So bleiben lokale Änderungen und der letzte Commit getrennt. Unversionierte,
von Git ignorierte Dateien zählen nicht zum Git-Bestand. Ohne eigenes
Git-Repository wird nur die entpackte Kopie geprüft. Verwende für diesen Test
einen frischen Ordner ohne zusätzliche Dateien. Ein übergeordnetes Git-Projekt
gehört nicht dazu.

Ein vorhandenes ZIP kannst du direkt prüfen. Ersetze den Beispielpfad.

```bash
python3 -B scripts/check-template-download.py --archive /pfad/zur/Vorlage.zip
```

Der Aufruf entpackt nichts. Er prüft Dateiliste, wichtige Ausführungsrechte,
Skill-Link und ausgewählte Signaturen anhand des Archivs. Rückgabe 0 steht
für einen bestandenen Vergleich, 1 für Abweichungen und 2 für technische
Fehler. Vergleiche vor einer Freigabe zusätzlich die Inhalte mit dem
vorgesehenen Commit. Das Archiv allein belegt seine Herkunft nicht.

Videodateien, Untertitel
und typische Statistikskripte gehören nicht zum Vorlagen-Download. Bilder
sind weiterhin erlaubt. Die Endung `.ts` ist auch bei TypeScript üblich und
wird wegen ihrer Verwendung für Videodateien geprüft.

Eine notwendige Ausnahme steht mit vollständigem relativen Pfad und
Begründung in `scripts/download-check-exceptions.json`. Wildcards und leere
Begründungen sind nicht zulässig. Solche Änderungen müssen sorgfältig geprüft
werden. Die Regeln erkennen nicht jedes Format oder verschleiertes Skript.
