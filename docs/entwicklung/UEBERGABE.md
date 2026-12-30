# Übergabe zur Vorlagenpflege

## Git-Ziele bei Einrichtung und Pflege

Für neue Projekte empfiehlt die Anleitung ein eigenes GitHub-Repository über
**Use this template** oder eine lokale ZIP-Kopie. Die Einrichtungsprüfungen und
der lokale Hook verwenden dieselbe Prüfung der Push-Ziele. Die Einrichtung
erkennt ein übergeordnetes Git-Repository und prüft, ob der tatsächlich
verwendete Hook den Schutz enthält. Der laufende lokale Check prüft den Hook
ebenfalls. GitHub Actions prüft Repository und Push-Ziele ohne Hook-Installation.
Die URL-Erkennung dekodiert Prozentangaben in URLs einmal und verwendet die
C-Locale. Schutzversion 4 erkennt auch einen dritten Schrägstrich vor dem
HTTP- oder HTTPS-Hostnamen. Die Diagnose meldet eine fehlende
Abschlussanweisung `trap - EXIT` im installierten Hook. Die Kopie nach
[Anleitung](../INITIALISIERUNG.md#git-push-ziel-prüfen-und-absichern)
aktualisieren. Die zweizeilige Einbindung aus Version 2 bleibt gültig.
`scripts/install-push-hook.sh` aktiviert nur eine vollständig geprüfte Kopie
und erhält bestehende Hooks. Diagnose und Projektprüfung prüfen den Hook
statisch. Auch der Projekthook verlangt beim Push eine Abschlussmeldung des
eingebundenen Skripts. Lokale Push-Tests decken kodierte Ziele, fehlende
Zielerkennung, abgeschnittene Skripte, Fehler ohne `set -e`, beide
Bash-Interpreterpfade und Kommentare am Aufruf ab.
Für die Vorlagenpflege gilt die Freigabe je Worktree und nur für Pushes aus
dessen Stammordner. Die Vorlagenprüfung deckt diese Fälle mit lokalen
Test-Remotes ab. Beim nächsten Projektseiten-Update die Einstiegstexte auf
diese Einrichtung abstimmen. ZIP- und Filmziele sowie Reichweitenmessung
benötigen dafür keine technischen Änderungen.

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
