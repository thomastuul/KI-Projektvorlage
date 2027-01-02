# Versionierung und Freigabe

> Für KI-Assistenten und erfahrene Entwickler. Du kannst die technischen
> Schritte deinem Assistenten übertragen.
> [Deine Aufgaben beim Einstieg](../EINSTEIGER.md#4-prüfe-den-plan)

## Versionsstrategie

Das [Änderungsprotokoll](../CHANGELOG.md) beschreibt die Änderungen je
Version. Für bestehende Projekte gibt es Hinweise zum
[Wechsel von 1.x auf 2.0](#von-1x-zu-20),
[von 2.x auf 3.0](#von-2x-zu-30) und [von 3.0 auf 3.1](#von-30-auf-31).
Maßgeblich für eine veröffentlichte Fassung ist die
[Liste der Releases](https://github.com/thomastuul/KI-Projektvorlage/releases).
Abgeleitete Projekte wählen ihre eigene Version.

- Hauptversion erhöhen, wenn bisherige Befehle, Rückgabecodes oder
  Einrichtungsformate inkompatibel werden.
- Nebenversion erhöhen, wenn kompatible Funktionen hinzukommen.
- Korrekturversion erhöhen, wenn kompatible Fehlerkorrekturen erscheinen.

## Bestehende Übergaben weiterverwenden

Das Format mit Stand, nächstem Schritt und Startauftrag bleibt gültig.
Erhalte frühere Nachweise. Ordne feste Versionsangaben beim nächsten
inhaltlichen Update dem jeweiligen Ereignis zu. Ergänze im Startauftrag,
wo Ergebnisse und Aufgaben lesend geprüft werden. Ein fehlender Zugriff
bleibt als ungeprüft gekennzeichnet. Ein neuer Commit allein erfordert
keine Migration. Eigene Pfade, Prüfungen und Freigaberegeln bleiben erhalten.

## Voraussetzungen und Grenzen

Lokal geprüft auf Debian 13 x86-64 mit Bash 5.2, Git 2.47 und Ruby 3.3. Das sind
getestete Versionen. Mindestversionen wurden nicht ermittelt. Die CI zielt auf
Ubuntu Linux x86-64. macOS, WSL und Git Bash sind ungeprüft. Die Vorlagentests
benötigen auch Python 3, GNU sed und sha256sum. Prüfe den lokalen Umfang mit
`./scripts/doctor.sh --requirements`.

Der Job `scanner` benötigt curl, tar, sha256sum und Zugriff auf GitHub Releases.
Er prüft das heruntergeladene Archiv vor dem Entpacken und testet die
Integration an künstlichen Daten. Für einen Scan des eigenen Projekts verwende
separat `./scripts/check.sh --secrets` mit installiertem Gitleaks.

Die Workflowprüfung unterstützt das mitgelieferte Profil mit direkten Aufrufen.
Sie kann beliebige Skripte oder die tatsächliche Ausführung auf GitHub nicht
beurteilen. Die Prüfsumme erfasst nur das Prüfskript. Wiederhole die Tests mit
absichtlich eingebauten Fehlern auch bei Änderungen an aufgerufenen Tests.

## Umstieg auf eine neue Version

Behalte die bisherige Arbeitsweise, bis der Vergleich in einer separaten
Kopie gelungen ist. Bei Git empfiehlt sich ein eigener Entwicklungszweig.
Dokumentiere vorher die Ergebnisse der bisherigen Prüfungen. Bei der
[Übernahme einzelner Teile](../prompts/uebernahme.md) gelten weiterhin die
Regeln und Prüfungen des vorhandenen Projekts.

### Von 1.x zu 2.0

1. Sichere die vorhandenen Dateien. Vergleiche Regeln, Aufträge, Prüfskripte
   und Verweise mit der neuen Fassung. Übernimm Änderungen gezielt. Erhalte
   eigene Inhalte in Plan und Übergabe. Kopiere keine leeren Muster darüber.
2. Ergänze im bestehenden Arbeitsstand die zwei Zeilen für Stand und nächsten
   Schritt und den [Startauftrag](UEBERGABE.md) gemäß
   [Einrichtung](INITIALISIERUNG.md). Die neuen Skripte beanstanden fehlende
   Angaben. Aktualisiere Verweise nach früheren Verschiebungen der Vorlagenlizenz
   und des Workflows. Prüfe eigene Lizenzen und Herkunft getrennt.
3. Übernimm die zusammengehörigen Prüfskripte und erhalte die eigene
   `scripts/project-check.sh`. Lokale Projekte behalten `.local-only`.
   GitHub-Projekte behalten `.github/workflows/ci.yml` mit
   `bash scripts/ci-diff.sh`, PR_BASE und PUSH_BEFORE sowie
   `./scripts/check.sh` ohne Option. Der Scannerjob ist dort optional.
   Das Basisprojekt ist für Vorhaben ohne solche Prüfungen vorgesehen.
   Wechsle das Profil nur bewusst. Bestehende Tests und CI bleiben erhalten.
4. Überprüfe das Fehlerverhalten und erneuere bei Bedarf den Nachweis.
   Lege in einem eingerichteten Projekt keine `.template-state` an.
   Vergleiche Diagnose und Prüfungen mit dem Ausgangsstand. Prüfe zusätzlich
   in einem neuen Chat, ob die nächste Aufgabe nachvollziehbar ist. Bestätige
   die Übernahme erst nach erfolgreichem Vergleich.

### Von 2.x zu 3.0

Beim Übernehmen der neuen Prüfskripte ändern sich die Voraussetzungen für
lokale Git-Arbeitskopien. `./scripts/doctor.sh` und `./scripts/check.sh` ohne
Option melden einen fehlenden oder fehlerhaften Push-Hook als Fehler, auch
wenn kein Remote eingerichtet ist. In GitHub Actions prüft der Projektcheck
die Arbeitskopie und die Push-Ziele ohne lokalen Hook.

1. Sichere deinen Projektordner und probiere den Umstieg in einer getrennten
   Kopie aus. Erhalte Plan, Übergabe, eigene Inhalte, Lizenzangaben und
   Projektprofil. Lege in einem eingerichteten Projekt keine
   `.template-state` an.
2. Übernimm Anleitungen und Regeln gezielt. Wenn du die neuen Prüfungen
   übernimmst, übernimm `check.sh`, `doctor.sh`, `validation.sh`,
   `push-setup.sh`, `push-guard.sh`, `pre-push` und
   `install-push-hook.sh` aus `scripts/` als zusammengehörigen Satz.
   Erhalte deine eigene Projektprüfung und den aktiven CI-Workflow.
3. Prüfe bei Git-Nutzung das tatsächliche Ziel jedes Remotes. Korrigiere ein
   versehentlich zur Originalvorlage führendes Ziel. Führe dann
   `./scripts/doctor.sh` aus und prüfe den wirksamen Hook.

   - Steht am erwarteten Pfad `installiert 5 | erwartet 5 | Integrität OK`
     und meldet die Diagnose kein weiteres Problem mit dem Hook, verwende
     den vorhandenen Schutz weiter. Das gilt auch für einen globalen Hook.
   - Fehlt der Hook, installiere den Schutz nach der
     [Anleitung](INITIALISIERUNG.md#schutz-aktivieren).
   - Bei einem vorhandenen inkompatiblen Hook folge der
     [Migrationsanleitung](INITIALISIERUNG.md#bestehende-hooks-auf-version-5-umstellen).
     Sichere den Hook vor der Umstellung und übernimm kompatible eigene
     Prüfungen gemäß Anleitung in `pre-push.local`. Ein gemeinsames
     Hook-Verzeichnis betrifft alle Arbeitskopien, die es verwenden.

4. Kontrolliere nach einer Installation oder Umstellung den Pfad und die
   Integrität erneut mit `./scripts/doctor.sh`. Wiederhole die zum Projekt
   passenden Prüfungen, bei automatisierten Projektprüfungen auch
   `./scripts/check.sh`. Ein Basisprojekt ohne Git kannst du weiter anhand
   von Plan, Übergabe und Ergebnis ohne Skripte prüfen.

### Von 3.0 auf 3.1

Plan, Übergabe, Einrichtungsformat und Befehle bleiben gültig. Für
bestehende Projekte ist keine erneute Einrichtung nötig.

1. Übernimm die Ordner `skills/ergebnispruefung/` und
   `skills/anweisungspruefung/` zusammen mit den passenden Einträgen im
   [Katalog](../skills/README.md). Gleiche die Verweise in `AGENTS.md`,
   den Aufträgen und Anleitungen mit den eigenen Pfaden ab.
2. Vergleiche die Änderungen an Änderungsprüfung, Testplanung,
   Architekturprüfung und Projektinitialisierung mit deinen eigenen
   Regeln. Bewahre projektspezifische Freigaben und Grenzen.
3. Prüfe die Verweise in deiner Kopie. Teste in einem frischen Chat eine
   konkrete Ergebnisfrage und eine Frage zum Wiedereinstieg. Prüfe auch
   den [Zugang ohne automatische Erkennung](ASSISTENTEN.md#für-den-assistenten).

## Freigabe der Vorlage

- Prüfe alle zusammengehörigen Änderungen und die Dateiliste. Kontrolliere
  einen lokalen Export vor der Freigabe und den tatsächlichen Download nach
  der Bereitstellung wie unter [Archivprüfung](PRUEFUNGEN.md#schutz-des-vorlagen-downloads)
  beschrieben. Vergleiche den Inhalt mit dem vorgesehenen Commit.
- Führe `./scripts/check.sh --template` aus. Kontrolliere die beiden CI-Jobs
  verify und scanner für den vorgesehenen Commit.
- Prüfe Anleitung, Versionswechsel und bekannte Einschränkungen. Ergänze bei
  Freigabe Versionsnummer und Datum im Änderungsprotokoll.
- Erstelle Tag und Veröffentlichung erst mit ausdrücklichem Auftrag.
