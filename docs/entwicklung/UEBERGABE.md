# Übergabe zur Vorlagenpflege

## Freigabe von v3.1.0

Der [Prüfplan](PROJEKTPLAN.md#prüfverfahren-für-version-310) umfasst
Ergebnisse, Anweisungen, indirekte Folgen und Wiederanlauf. Die
[Umstiegshinweise](../RELEASE.md#von-30-auf-31) gelten für bestehende
3.0-Projekte. Die Muster für Plan und Übergabe bleiben unverändert.

Der Einstieg und die beiden Demos brauchen keine neuen Werkzeuge. Das
Änderungsprotokoll nennt den 2. Januar 2027 als Releasedatum. README und
beide Einsteigeranleitungen verlinken auf das ZIP zum Tag `v3.1.0`.
Den Veröffentlichungsstand zeigt die
[Release-Liste](https://github.com/thomastuul/KI-Projektvorlage/releases).
Nach Veröffentlichung das tatsächliche ZIP mit dem Freigabestand
vergleichen und die Projektwebseite separat auf 3.1.0 umstellen.

In getrennten Vorlagenkopien arbeiteten frische Codex-Subagenten ohne
persönliche Skills. Die Einstiege für Kinderbuch und Fotoreihe begannen
jeweils mit einer Frage. Der Importplan deckte Wiederholungen, Abbrüche,
gleichzeitige Starts und verschiedene Lieferungen mit gleichem Betrag ab.
Ohne automatische Erkennung fanden die Agenten die beiden neuen
Anleitungen und die Architekturprüfung über die Projektdateien.

Bei der ersten Fotoprobe lasen Agenten die Vergleichsantwort mit.
Die Leseregel steht deshalb jetzt schon am Projekteinstieg. Bei der
getrennten Wiederholung blieben beide Vergleichsantworten ungelesen.
Die Agenten unterschieden die geplante Minute von der Praxisprobe,
benannten die Grenzen einer reinen Textprüfung und erkannten, dass ein
unbeschrifteter Ball das Kriterium „lesbarer Buchtitel“ verfehlt.
Das sind Proben mit Codex. Ein Versuch mit der Zielgruppe steht aus.

## Freigabe von v3.0.0

Der Umstieg von 2.x ist im [Versionsleitfaden](../RELEASE.md#von-2x-zu-30)
beschrieben. Die neue Hauptversion berücksichtigt, dass die lokalen
Prüfskripte in Git-Arbeitskopien einen intakten Push-Hook voraussetzen.
Das Änderungsprotokoll nennt den 31. Dezember 2026 als Releasedatum.
README und beide Einsteigeranleitungen verlinken auf das ZIP zum Tag
`v3.0.0`.

In einer Archivkopie des Stands `5e9cb3b` wurde der Einstieg mit einem
Anfängerprompt für sechs Fotolektionen geprüft. Der frische Codex-Chat
stellte eine einzelne Frage zum Lernziel und wartete mit Änderungen.
Danach wurde die Einrichtung eines privaten Basisprojekts ohne Git in
einer getrennten Probe durchgespielt. Die eigene Lizenz blieb unvergeben,
die Vorlagenlizenz wurde unverändert separat abgelegt. Vor dem Abschluss
meldete die Diagnose nur den Einrichtungsmarker. In einer temporären Kopie
waren die Abschlussprüfungen nach simuliertem Entfernen erfolgreich.
Das belegt den getesteten Ablauf. Eine Erprobung mit der Zielgruppe
und eine fachliche Abnahme des Pilotentwurfs stehen aus.

Der tatsächliche Release-Stand ergibt sich aus der
[Liste der veröffentlichten Versionen](https://github.com/thomastuul/KI-Projektvorlage/releases).
Die Projektwebseite wird separat aktualisiert. Vorlagenversion, Filminhalte
und Reichweitenmessung werden getrennt gepflegt.

## Git-Ziele bei Einrichtung und Pflege

Neue Projekte sollen über **Use this template** oder eine lokale ZIP-Kopie
starten. Für Git-Arbeitskopien gilt die
[Einrichtung und Migration](../INITIALISIERUNG.md#git-push-ziel-prüfen-und-absichern).
Version 5 trennt die einzige Zielentscheidung in `scripts/push-guard.sh`
vom Einstieg `scripts/pre-push` und der Diagnose in `scripts/push-setup.sh`.
Die lokale Diagnose und der Projektcheck prüfen den wirksamen Hook auch
ohne Remote. Installation und Diagnose verwenden den von Git gelieferten
Pfad einschließlich aller Zwischenordner vor `..`. Einen bloßen Dateinamen
wie `pre-push` lehnen beide wegen der möglichen Suche über `PATH` ab.
Der Projektcheck in GitHub Actions prüft nur Arbeitskopie und Ziele.
Pflegefreigaben bleiben an den physischen Worktree und Pushes aus dessen
Stammordner gebunden.

Bei Änderungen der verwalteten Dateien eine neue Schutzversion vergeben.
Zuerst die geprüfte Logik mit `sha256sum scripts/push-guard.sh` erfassen.
Den Wert in Einstieg und Diagnose festlegen. Danach die Prüfsumme des
fertigen Einstiegs mit `sha256sum scripts/pre-push` ermitteln und in der
Diagnose aktualisieren. Die Installation darf diese Referenzen nie erzeugen.
Versionsnummer, Dateinamen, Migration und Tests zusammen aktualisieren.

Für die technische Abnahme gelten folgende Prüfungen in isolierten Kopien:

- A01–A06, B01–B07 und D01–D07 in `bash tests/push-target.sh` prüfen
  Zieladressen, tatsächliche Referenzen, Pflege und Ausführung der Zusätze.
- C01–C10 und E01–E04 in `bash tests/push-install.sh` prüfen Installation,
  Beschädigungen, Ausfälle, Diagnose, CI und eigenständige ZIP-Projekte.
  E05 prüft der verschachtelte Projektordner im Zieltest.
- E06–E09 im Diff prüfen. Es gibt eine fachliche Entscheidung, keine
  Suche nach Shell-Anweisungen und keine Auswertung von Meldungen als
  Schnittstelle. Anleitung und Diagnose unterscheiden Quellstand,
  Installation und tatsächliche Schutzwirkung.
- Nach den gezielten Prüfungen `./scripts/check.sh --template` ausführen.
  Diese Abnahme aktualisiert keine Installation. Gemeinsame Hooks erst
  nach eigener Freigabe migrieren und am Einsatzort separat prüfen.

Beim nächsten Projektseiten-Update die Einstiegstexte auf diese Einrichtung
abstimmen. ZIP- und Filmziele sowie Reichweitenmessung benötigen dafür keine
technischen Änderungen.

## Anleitungen für Mensch und KI

Die Einstiegstabelle in AGENTS.md führt zur passenden Anleitung. Für die
Einrichtung gilt die Reihenfolge in docs/INITIALISIERUNG.md. Prüfe beim nächsten
Praxistest auch die manuelle Einrichtung und ob ein Assistent ohne automatische
Skill-Erkennung die verlinkte Anleitung findet. Für Projektseite, Filmablauf und
Reichweitenmessung ergibt sich aus diesen Textänderungen kein neuer Ablauf.

## Wiederaufnahme der Vorlagenpflege

- Stand: Die Übergabe trennt den fachlichen Kontext von veränderlichen
  Versionsständen. Die Muster bleiben unausgefüllt. Die Regeln gelten
  auch ohne Versionsverwaltung.
- Nächster Schritt: Prüfe zuerst lesend die Arbeitskopien und vereinbarten
  Aufgaben. Ohne neuen Auftrag genügt ein Bericht über Stand und Grenzen.

Die Änderung betrifft die Anleitung zur Wiederaufnahme. Downloadziel,
Filmablauf und Reichweitenmessung bleiben gleich. Eine Prüfung in einem
neuen Chat ersetzt keine Erprobung mit Einsteigern.

### Prüfung der Wiederaufnahme am 26. Dezember 2026

Vier frische Assistenten prüften getrennte Beispielordner für ein Faltblatt.
Sie erkannten den offenen Lesetest ohne Git, die lokale Änderung nach einem
weiteren Commit, den begrenzten Geltungsbereich einer alten Prüfung und die
abgeschlossene Aufgabenliste. Bei fehlendem Boardzugriff blieb der Status
offen. Die Beispiele enthielten nur einen Teil der Vorlagendateien.
Der Profiltest prüft zusätzlich einen Merge mit unveränderter Übergabe.

## Historischer Stand am 26. Dezember 2026

- [PR 40](https://github.com/thomastuul/KI-Projektvorlage/pull/40)
  enthält die sieben Arbeitspakete für Version 2.0.0. Der
  [Umstieg von 1.x](../RELEASE.md#von-1x-zu-20) ist dokumentiert.
- Damaliger Vorschlag: Eine Person ohne Vorkenntnisse die Aufgaben aus dem
  [Umsetzungsplan](PROJEKTPLAN.md) selbst durchführen lassen. Den
  Sprachwechsel und die Übernahme eines vorhandenen Ordners mit weiteren
  Assistenten prüfen.

Der [Projektablauf](../PROJEKTABLAUF.md) umfasst acht Phasen. Ein Basisprojekt
kommt ohne technische Prüfwerkzeuge aus. Die eingerichtete technische Variante
prüft zusätzlich die erste Übergabe und einfache lokale Verweise. Beim
[Umstieg](../RELEASE.md) die bereits vorhandenen Arbeitsstände erhalten.

Die [Ersteinrichtung](../INITIALISIERUNG.md) trennt Herkunft, Lizenz und
Namensnennung wie seit [PR 34](https://github.com/thomastuul/KI-Projektvorlage/pull/34).
[PR 36](https://github.com/thomastuul/KI-Projektvorlage/pull/36) hat den
lokalen Docker-Scanner integriert. Bei einem neuen Klon bleibt die
[optionale Konfiguration](../PRUEFUNGEN.md#lokale-prüfung-auf-zugangsdaten)
zu prüfen. Für die Pflege gelten ausschließlich die beiden Notizen in diesem
Ordner. Die Vorlagen für den Plan und die Übergabe bleiben unausgefüllt.

## Frühere Prüfungen zu Version 2.0.0 und ihre Grenzen

- Die Vorlagenprüfung mit lokalem Gitleaks ist durchgelaufen. Die drei
  Profiltests verwenden getrennte Kopien mit künstlichen Angaben. Das
  GitHub-Profil wurde lokal mit der Workflowdatei geprüft. Für den
  Merge von PR 40 waren beide CI-Jobs auf `master` erfolgreich.
- Das lokal erzeugte Test-ZIP enthielt 133 Einträge der Kopierliste mit
  übereinstimmenden Inhalten, Ausführungsrechten und Skill-Link. Die entpackte
  Kopie bestand die Vorlagenprüfung ohne Git-Historie. Beide Python-Beispiele
  bestanden ihre Tests. Das Browserbeispiel ergab mit Komma und Punkt
  jeweils 12,60 Euro und nach dem Neuladen null.
- Die Fotodemo liefert in beiden Sprachen ein auf dem Papier 60 Sekunden
  langes Drehbuch. Die englische Wiederaufnahme gelang bei einem simulierten
  Test ohne Einsicht in die Vergleichsantwort. Die praktische Erprobung mit
  Kamera und Menschen sowie weitere Plattformen bleiben offen.
- Das GitHub-ZIP von `d6f089f` entsprach dem Git-Export mit 133 Dateien
  einschließlich Dateitypen und Ausführungsrechten. Prüfe bei
  einer Freigabe den tatsächlichen neuen Download erneut mit
  `python3 -B scripts/check-template-download.py --archive DATEI`. Vergleiche
  Dateien, Inhalte und Modi mit dem freigegebenen Commit. Eine lokale Kopie
  belegt noch keine Auslieferung.

## Lokale Verweise am 26. Dezember 2026

Auf `codex/reichweite-2.0.0` ab `9b33daf` sind die Links in der README
und der englischen Anleitung für `release_2_0_0` markiert. Sprachwahl und
Filmziel bleiben erhalten. Die Zählung erfolgt ausschließlich auf der
Webseite nach Zustimmung. Der Download bleibt frei von Messskripten.
Die Verweise gehören zum beauftragten PR. Das Tag 2.0.0 bleibt unverändert.

## Getrennt gepflegte Projekte

Die [Projektseite](https://ki-projektvorlage.boersenfundament.de/) kann den
bisherigen ZIP-Pfad und die Kurzfrage zum Fortsetzen behalten. Die deutsche
und die englische FAQ erklären den Einstieg ohne Programmierkenntnisse.
Beide könnten das Basisprojekt ohne Installation ausdrücklich nennen.
Die Seite zeigt eine spätere Produktionsphase als das neue Übungsdrehbuch.
Prüfe bei einer Überarbeitung der Filme die dargestellten Planfelder und
den Startauftrag. Die frühere GitHub-Pages-Weiterleitung bleibt abgeschaltet.
Das Downloadziel für die Reichweitenanalyse bleibt unverändert. Im
Vorlagenarchiv sind weder Filme noch Messskripte vorgesehen.

## Neuer Chat

```text
Lies AGENTS.md und die beiden Dateien in docs/entwicklung/.
Prüfe Git, Zweige, Arbeitskopien, lokale Änderungen, Aufgaben und
Entscheidungen. Trenne Integration, Veröffentlichung und Betrieb. Nenne
fehlenden Zugriff und ordne historische Belege zeitlich ein. Prüfe die
Folgen für die deutsche und englische Einführung und die Projektseite.
Berichte zuerst über offene Punkte. Ändere noch nichts und übernimm
keine früheren Freigaben.
```
