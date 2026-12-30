# Vom Muster zum eigenen Projekt

Diese Anleitung richtet sich an die KI, die eine vollständige Kopie der
Vorlage einrichtet. Der [Projektablauf](PROJEKTABLAUF.md) erklärt, was ihr
vorher vereinbart. Für eine einzelne Aufgabe im Chat genügt ein kurzes
Gespräch. Ein vorhandenes Projekt beginnt mit der
[Bestandsaufnahme](../prompts/uebernahme.md). Respektiere dort die gewählten
Teile und die vorhandene Ordnung.

## Reihenfolge für eine vollständige Kopie

| Schritt                 | Voraussetzung für den nächsten Schritt     |
| ----------------------- | ------------------------------------------ |
| Bestand lesen           | Ordner, eigene Inhalte und Zugriff geklärt |
| Umfang vorstellen       | Änderungen ausdrücklich bestätigt          |
| Kopie einrichten        | Plan, Übergabe und Profildateien vorhanden |
| Vorprüfung              | Nachweise für die Freigabe liegen vor      |
| Freigabe einholen       | Entfernung von `.template-state` bestätigt |
| Datei entfernen         | Abschlussprüfungen jetzt ausführen         |
| Einrichtung abschließen | Prüfungen für das Profil erfolgreich       |

Fehlt eine Voraussetzung, benenne sie und halte den betroffenen Schritt an. Die
Einrichtung kann mit ausstehender fachlicher Abnahme abgeschlossen sein.

## 1. Vorlage

Wähle für ein neues GitHub-Projekt auf der Vorlagenseite **Use this template**
und **Create a new repository**. Prüfe Sichtbarkeit und Name des neuen
Repositorys. Klone anschließend dieses eigene Repository.

Für eine lokale Kopie entpacke das ZIP der Vorlage in einen eigenen Ordner.
Das ZIP enthält keine Git-Konfiguration. Richte Git nur ein, wenn du es für
das Projekt brauchst. Liegt die Kopie ohne eigenes Git in einem bestehenden
Repository, verschiebe sie vor der Einrichtung aus dessen Arbeitskopie oder
verwende ein eigenes Repository für das Projekt.

Prüfe zuerst lesend den Ordner, die verfügbaren Rechte, eigene Inhalte und den
aktuellen Stand. Prüfe bei vorhandenem Git die Arbeitskopie, den Branch und
die [Push-Ziele](#git-push-ziel-prüfen-und-absichern). Kläre ein übernommenes
Push-Ziel vor dem Abschluss der Einrichtung. Ändere es nur mit Auftrag.

`.template-state` bedeutet, dass die Einrichtung offen ist. Vereinbare nur
die benötigten Werkzeuge. Für ein Buch, eine Recherche oder eine Reihe von
Drehbüchern reicht meist ein **Basisprojekt**. Technische Arbeiten mit
wiederholbaren Tests verwenden das Profil **mit Projektprüfungen**. Bei
Mischprojekten zählen die tatsächlichen Prüfaufgaben. Gehe bei einer Pause
vom vorhandenen Stand aus und erhalte alle bisherigen Ergebnisse.

### Entwicklungsnotizen der Vorlage

Bei einer Git-Kopie können unter `docs/entwicklung/` der Projektplan und
die Übergabe zur Vorlagenpflege liegen. Sie gehören nicht zum eigenen
Projektstand. Verwende dafür `docs/PROJECT_PLAN.md` und `docs/UEBERGABE.md`.
Übernimm beim Kopieren nur die Dateien aus `scripts/template-files.txt`.
Beim Einrichten direkt im Klon kläre die Entfernung der beiden
Pflegenotizen und der zugehörigen Exportregeln vorab. Lösche keine
eigenen Inhalte. Git-Archive schließen die beiden Notizen bereits aus.

## 2. In Vorbereitung

### Gemeinsame Schritte

1. Stelle Ziel, erstes Ergebnis, Grenzen, Zuständigkeiten und Prüfkriterien
   vor. Zeige die geplanten Dateien einschließlich der versteckten Dateien,
   Kosten, Datenwege, Risiken und möglichen Installationen. Kläre auch Nutzung
   und Weitergabe. Warte vor Änderungen auf die Bestätigung des Umfangs.
2. Richte nur die [gewählten Assistenten](ASSISTENTEN.md) ein. Zeige vor
   der Bestätigung eine Vorschau. Ohne Terminal liste die geplanten Verweise
   im Gespräch auf. Eine offene Auswahl darf die Arbeit nicht verhindern.
3. Passe README und Arbeitsregeln an. Bewahre gemeinsame Regeln, ersetze
   veraltete Hinweise auf die Vorlagenpflege. Trage in den
   [Plan](PROJECT_PLAN.md) mindestens Ziel, erstes Ergebnis und Abnahme ein.
   Ergänze bei Bedarf Meilensteine, Entscheidungen und offene Aufgaben.
   Lege nur benötigte Fachordner an. Ersetze in den verwendeten Mustern alle
   `[…]` durch konkrete Angaben oder „noch offen“. Streiche ungenutzte
   Musterteile. Erhalte fremde Notizen und Startaufträge.
4. Fülle vor dem Abschluss die [Übergabe](UEBERGABE.md) aus. Nenne etwa
   „Stand“ und „Nächster Schritt“ wie in diesem Kurzbeispiel. Die erste
   Zeile nennt auch vor dem ersten Entwurf einen überprüfbaren Stand.

   ```markdown
   - Stand: Gliederung für drei Kapitel vereinbart. Das Vorwort ist noch offen.
   - Nächster Schritt: Für Kapitel eins eine kurze Leseszene entwerfen.

   ## Neuer Chat

   Lies AGENTS.md, docs/PROJECT_PLAN.md und docs/UEBERGABE.md.
   Prüfe Dateien, Entscheidungen und verfügbare Aufgaben und Versionen.
   Nenne lokale Änderungen und ungeprüfte Angaben. Ohne Auftrag warte.
   Ändere nichts und übernimm keine früheren Freigaben.
   ```

   Die Skripte erkennen auch `- Status:`, `- Next step:` und `## New chat`.
   Behalte im Auftrag alle drei Dateipfade. Die Prüfung kontrolliert die Form.
   Vergleiche den Inhalt selbst mit der tatsächlichen Arbeit. Vereinbart,
   wo ihr offene Aufgaben und Freigaben führt. Eine aktuelle Commit-ID
   gehört nicht zu den Pflichtangaben. Auch das Warten auf eine Entscheidung
   ist ein gültiger nächster Schritt.

### Herkunft der Vorlage und eigene Angaben

Kläre Nutzung und Weitergabe, Lizenzwahl und Namensnennung getrennt. Erkläre
passende Optionen, auch für private und kommerzielle Nutzung. Halte offene
Fragen im Projektplan fest. Lizenzwahl und Namensnennung dürfen für die lokale
Einrichtung offenbleiben. Zeige die folgenden Schritte im Plan und führe sie
erst nach Bestätigung in der Projektkopie aus.

1. Prüfe, ob `LICENSE` und `AUTOR.md` noch die Vorlagenangaben enthalten.
   Erhalte vorhandene Projektangaben. Überschreibe keine Ziele. Prüfe bei
   Wiederaufnahme bereits verschobene Dateien und kläre Konflikte zuerst.
2. Verschiebe die Apache-Lizenz unverändert nach
   `LICENSES/KI-Projektvorlage-Apache-2.0.txt`. Überführe die bisherigen
   Herkunftsangaben aus `AUTOR.md` nach `docs/HERKUNFT.md`. Nenne dort die
   KI-Projektvorlage, ihre Quelle, die übernommenen Bestandteile und den
   relativen Pfad zum Lizenztext. Ordne die bisherigen Namen ausdrücklich nur
   der Vorlage zu.
3. Lege eine eigene `LICENSE` nur für eine ausdrücklich gewählte Projektlizenz
   an. Bei offener Wahl vermerke in der README „Für die eigenen Inhalte wurde
   noch keine Lizenz festgelegt.“ Erstelle eine eigene `AUTOR.md` nur auf Wunsch
   mit bestätigter Rolle und Schreibweise. Übernimm keine Namen aus der Vorlage,
   dem Betriebssystem oder der Git-Konfiguration.
4. Verlinke in der Projekt-README die Herkunft und die Vorlagenlizenz getrennt
   von eigenen Angaben. Entferne irreführende Statusanzeigen der Vorlage. Prüfe
   auch bestehende Links in weiteren übernommenen Dokumenten.

### Betrieb und Prüfungen

Wähle genau einen der folgenden Wege. Verschiebe beim lokalen Betrieb
die mitgelieferte `.github/workflows/ci.yml` nach `docs/ci.yml.example`,
sofern dort noch keine Datei liegt. In beiden lokalen Varianten darf kein
YAML-Workflow aktiv bleiben. Bei eigenen Workflows, einer abweichenden
Prüfung oder belegten Zielen halte an und kläre die Übernahme. Gehe diese
Schritte auch ohne Terminal im Dateimanager oder mit dem Assistenten durch.

#### Basisprojekt

Lege im obersten Ordner die leere Datei `.basisprojekt` an. Du kannst
versteckte Dateien im Dateimanager einblenden. Prüfe die genaue Endung.
Lass `.local-only`, `scripts/project-check.sh` und `docs/PRUEFNACHWEIS.md`
weg. Ein vorhandenes Prüfverfahren darf dabei nicht verloren gehen.
Das Architekturmuster bleibt ungenutzt. Es sind keine Skripte erforderlich.

**Wenn du die Dateien selbst verwaltest**, prüfe nach den gemeinsamen Schritten
in deiner Arbeitskopie Folgendes.

- [ ] Blende im Dateimanager versteckte Dateien und Dateiendungen ein. Neben
      `README.md` siehst du während der Einrichtung `.template-state`.
- [ ] Verschiebe die mitgelieferte `.github/workflows/ci.yml` nach
      `docs/ci.yml.example`. Bei einem belegten Ziel oder eigenen Workflows
      halte an und kläre den Konflikt. Im Workflowordner bleibt keine aktive
      YAML-Datei.
- [ ] Erstelle neben `README.md` eine leere Datei namens `.basisprojekt`.
      Kontrolliere in den Dateieigenschaften den vollständigen Namen. Eine
      angehängte Endung wie `.txt` verhindert die Erkennung.
- [ ] Fehlt eine erwartete Datei, prüfe zuerst, was bereits erledigt wurde. Bei
      widersprüchlichen Dateien halte an und lass den Stand prüfen.

Öffne README, Plan und Übergabe. Folge ihren Verweisen und prüfe mit einem
neuen Chat oder selbst, ob der nächste Schritt ohne das erste Gespräch klar
ist. Vergleiche die Antwort mit dem Plan. Eine noch ausstehende fachliche
Abnahme muss als offen erscheinen. Halte das Ergebnis in der Übergabe fest.
Weiter zum [Abschluss](#3-abschluss).

#### Mit Projektprüfungen

1. Dokumentiere Aufbau, Datenflüsse und Schnittstellen in
   `docs/ARCHITECTURE.md`. Kläre offene Werkzeugentscheidungen, die sinnvolle
   Tests verhindern. Bewahre bis dahin `.template-state`.
2. **Lokal** gilt die oben beschriebene Verschiebung. Lege `.local-only` ohne
   `.basisprojekt` an. Für andere Plattformen kannst du mit diesen lokalen
   Prüfungen beginnen. Gehe direkt zu Schritt 4.
3. **GitHub** verwendet die aktive Workflowdatei ohne beide lokalen Marker. Git
   und Ruby mit YAML-Unterstützung sind lokal und im Runner erforderlich. Ändere
   in `.github/workflows/ci.yml` im Schritt `Verify` die Zeile
   `run: ./scripts/check.sh --template` zu `run: ./scripts/check.sh`.

   Prüfe anschließend die folgenden Bedingungen auch bei eigenen Anpassungen.

   - Behalte ungefilterte Ereignisse `push` und `pull_request` und den
     verpflichtenden Job `verify`.
   - Im Job `verify` muss vor der Prüfung genau ein Checkout mit vollständiger
     Historie stehen (`fetch-depth: 0`). Lass `ref`, `repository`, `path` und
     `sparse-checkout` ungesetzt.
   - Behalte zwischen Checkout und Verify den Aufruf `bash scripts/ci-diff.sh`
     mit `PR_BASE` und `PUSH_BEFORE`.
   - Verwende für Verify einen eigenen unbedingten run-Schritt ohne
     Fehlertoleranz. Der Parser erkennt direkte Aufrufe ohne Wrapper. Vermeide
     run-Defaults, abweichende Arbeitsverzeichnisse und eigene Shells außer
     Bash.
   - Prüfe Warnungen zu Checkout, Rechten und Zeitlimit. Dokumentiere begründete
     Ausnahmen im Projektplan. Melde die CI erst als erfolgreich, wenn der
     tatsächliche Lauf für die betreffende Fassung erfolgreich war. Ohne
     freigegebenen Lauf bleibt dieser Nachweis offen.

4. Richte eine ausführbare Bash-Datei `scripts/project-check.sh` mit echten
   Prüfungen ein. Verwende `set -euo pipefail` und reiche Fehler weiter. Die
   Projektprüfung startet das Skript mit Bash, errexit und pipefail. Teste es
   direkt mit einem gültigen Fall und in einer isolierten Kopie mit einer
   gezielt verletzten Erwartung. Nur der zweite Aufruf darf scheitern. Auch ein
   formal korrekter Test kann Fehler übersehen. Prüfe deshalb, ob er den
   absichtlich eingebauten Fehler erkennt. Erkennt der Test den Fehler nicht,
   halte an, behalte `.template-state` und korrigiere den Test. Erstelle erst
   nach dem erwarteten Ergebnis beider Tests `docs/PRUEFNACHWEIS.md`. Beschreibe
   je Zeile den tatsächlichen Aufruf, Fall und Rückgabecode. Ersetze 1 durch den
   tatsächlichen Fehlercode von 1 bis 255. Die automatische Kontrolle prüft die
   Form, nicht die Wahrheit der Angaben.

   ```text
   Positiv: […] Code 0
   Negativ: […] Code 1
   Prüfsumme: […]
   ```

   Verwende jede Zeile genau einmal ohne Einrückung. Übernimm für die Prüfsumme
   die Ausgabe von `cksum < scripts/project-check.sh`. Wiederhole beide Tests
   nach Skriptänderungen und erneuere den Nachweis. Die Prüfsumme dient
   ausschließlich dem Erkennen veralteter Nachweise.

5. Führe `./scripts/doctor.sh` aus. Kläre offene Punkte bis auf die noch
   vorhandene Datei `.template-state`. Prüfe auch die Adresse des
   Zielrepositorys, bevor du veröffentlichst.

### Git-Push-Ziel prüfen und absichern

Führe in der Git-Arbeitskopie `git remote get-url --push --all origin` aus,
wenn `origin` eingerichtet ist. Vergleiche die Adressen mit deinem bestätigten
Projekt-Repository. Prüfe weitere Remotes genauso. `./scripts/doctor.sh` meldet
die Originalvorlage als offenen Punkt und prüft bei eingerichteten Remotes,
ob Git den Schutz im tatsächlich verwendeten Hook findet. Der lokale
`./scripts/check.sh` prüft das auch nach Abschluss der Einrichtung. In GitHub
Actions prüft der Befehl die Lage der Arbeitskopie und die Push-Ziele. Auf dem
Runner ist dafür kein lokaler Hook erforderlich. Aktiviere den Hook, um auch
einen direkten `git push` abzusichern.

Verwende eine vertrauenswürdige Vorlagenfassung. Ein gemeinsames
Hook-Verzeichnis schützt alle Arbeitskopien, die es verwenden. Ohne
gemeinsames Verzeichnis installiere den Hook in jeder Git-Arbeitskopie.
Starte im Stammordner des Repositorys mit folgendem Aufruf.

```bash
bash scripts/install-push-hook.sh
```

Die Installation prüft die Kopie von `scripts/pre-push` unter einem
temporären Namen im wirksamen Hook-Verzeichnis. Erst danach macht sie die
Datei per Hardlink als `pre-push` sichtbar. Dafür brauchst du `mktemp`,
`cmp`, GNU `ln -T` und ein Dateisystem mit Hardlinks. Bei einem Fehler
halte vor dem Push an. Vorhandene Hooks und symbolische Links bleiben
erhalten. Prüfe den verwendeten Pfad bei Bedarf mit
`git rev-parse --path-format=absolute --git-path hooks/pre-push`.

Verwendet dein Projekt einen eigenen Shell-Hook, erhalte dessen Befehle.
Füge in der wirksamen `pre-push`-Datei direkt nach der Zeile mit dem
Shell-Interpreter die beiden folgenden Anweisungen ein. Falls dort noch
der bisherige einzeilige Aufruf steht, ersetze ihn durch beide Zeilen.

```bash
ki_push=$(bash ./scripts/pre-push --check-push "$@") || exit $?
[ "$ki_push" = PUSH_OK ] || { echo "Push-Schutz unvollständig." >&2; exit 1; }
```

Diese Einbindung gilt für Hooks der Projektkopie, deren Stammordner
`scripts/pre-push` enthält. Bei einem gemeinsamen Hook-Verzeichnis verwende
die eigenständige Kopie des Schutzes. Aktualisiere dort ältere Fassungen
auf Version 4. Prüfe dazu den vorhandenen Hook auf eigene Befehle. Sichere
ihn vor einem freigegebenen Austausch unter einem anderen Namen und
installiere die neue Fassung. Übernimm eigene Prüfungen nach Absprache.
Eine Änderung im Projektordner aktualisiert die installierte Kopie nicht.

Die Diagnose prüft die Schutzversion des gemeinsamen Hooks, die Bash-Syntax,
die benötigten Funktionen und Aufrufe sowie den Abschluss mit `trap - EXIT`.
Fehlt dieser Abschluss, scheitern auch erlaubte Pushes.
Eigenständige Hooks dürfen mit
`#!/usr/bin/env bash` oder `#!/bin/bash` beginnen. Kommentare und Einrückung
am Prüfaufruf dürfen abweichen. Bei einem Projekthook prüft die Diagnose
beide Anweisungen und das aufgerufene Skript. Auch beim Push verlangt der
Projekthook die Abschlussmeldung. So stoppt er selbst dann, wenn eine
unvollständige Skriptkopie ohne Fehlermeldung endet.

Führe nach der Installation und nach Änderungen am Hook-Verzeichnis
`./scripts/doctor.sh` aus. Ein nachträglich gelöschter oder bis auf die
Interpreterzeile beschädigter eigenständiger Hook kann einen Push selbst
nicht mehr stoppen. Bei einem Diagnosefehler stelle vor dem nächsten Push
die vollständige Fassung wieder her.

Der Hook prüft das tatsächliche Push-Ziel auch bei einer direkt angegebenen
URL. Bei HTTP und HTTPS berücksichtigt er einen zusätzlichen Schrägstrich
vor dem Hostnamen, kodierte Hostnamen und die Pfadsegmente `.` und `..`.
Bei SSH erfasst er aus Vorsicht auch Host-Aliasse
und IPv6-Adressen mit dem geschützten Repository-Pfad. Er greift bei
Git-Aufrufen, die den Hook ausführen. GitHub-API und Weboberfläche führen
lokale Hooks nicht aus.

Nur für die **Pflege der Originalvorlage** registrierst du im Wurzelordner
der autorisierten Arbeitskopie deren physischen Pfad:

```bash
bash scripts/pre-push --register-maintenance
```

Registriere verknüpfte Pflege-Worktrees bei Bedarf einzeln. Ihre Freigaben
gelten parallel und sind an den jeweiligen physischen Pfad gebunden. Führe
Pflege-Pushes im Stammordner des registrierten Worktrees aus. Bei einer Kopie
an einen anderen Ort gilt die Freigabe am ursprünglichen Pfad.

## 3. Abschluss

**Vor der Freigabe** zeige Plan, erste Übergabe, geprüfte Verweise und offene
Punkte. Prüfe je nach Profil zusätzlich die folgenden Nachweise.

- **Basisprojekt** – Der nächste Schritt ist aus den Dateien nachvollziehbar.
  Der Versuch und offene Abnahmen stehen in der Übergabe. Wenn das Projekt
  Git verwendet, prüfe vor der Freigabe mit `./scripts/doctor.sh` auch die
  Arbeitskopie und bei eingerichteten Remotes die Push-Ziele sowie den Hook.
- **Mit Projektprüfungen** – Zeige den erfolgreichen Normalfall, die am
  vorgesehenen Fehler gescheiterte Gegenprobe und den Prüfnachweis.
  `./scripts/doctor.sh` muss mit Code 1 enden und darf nur noch
  `.template-state` als offen melden. Führe anschließend `./scripts/check.sh`
  aus. Erwarte Code 2 und die Meldung
  „Das Projekt ist noch nicht fertig eingerichtet.“
  Auch ein Leerraumfehler im Git-Diff kann Code 2 auslösen. Fehlt die Meldung,
  weicht der Code ab oder tritt ein weiterer Fehler auf, behalte
  `.template-state`. Kläre die Ursache und wiederhole die Prüfungen, bevor du
  die Freigabe einholst.

**Freigabe** – Hol die gesonderte Freigabe zum Entfernen von `.template-state`
ein. Entferne die Datei erst, wenn die gemeinsamen Schritte und die Prüfung des
gewählten Profils erfolgt sind. Eine genehmigte Einrichtung ist keine Abnahme
späterer Arbeitsergebnisse.

**Nach dem Entfernen** prüfe die eingerichtete Kopie erneut.

- **Basisprojekt** – Prüfe die Unterlagen und den Wiedereinstieg wie oben
  beschrieben. Wenn die Werkzeuge vorhanden sind, kannst du zusätzlich
  `./scripts/doctor.sh` und `./scripts/check.sh` ausführen.
- **Mit Projektprüfungen** – Nach beiden erwarteten Testfällen und der
  Freigabe müssen `./scripts/doctor.sh` und `./scripts/check.sh` erfolgreich
  sein. Die Diagnose allein führt keine Projekttests aus.

Bei Fehlern bleibt die Einrichtung offen. Melde den Hinderungsgrund und
setze beim letzten bestätigten Stand fort. Fehlende Unterlagen nach dem
Entfernen des Markers führen bei der Diagnose zu „Unvollständig“,
widersprüchliche Profile zu „Ungültig“. Halte die tatsächlichen Ergebnisse,
ungeprüfte Punkte und den nächsten Schritt in `docs/UEBERGABE.md` fest.
Prüfe vor jeder Weitergabe mit dem
[Veröffentlichungsauftrag](../prompts/veroeffentlichung.md), welche Rechte und
Hinweise für die enthaltenen Dateien gelten.
