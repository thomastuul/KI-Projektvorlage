---
name: aenderungspruefung
description: Prüft lesend direkte und indirekte Folgen einer Änderung. Verfolgt
  Abhängigkeiten über den Diff hinaus, etwa zu gespeicherten Daten,
  Anleitungen, Filmen oder bereits geprüften Fassungen.
---

# Änderungsprüfung

## Zweck und Einsatz

Vergleiche den geänderten Teil und die weiterhin verwendeten Ergebnisse.
Bei einem Vorschlag kennzeichne Folgen als erwartet, bis sie belegbar sind.

## Benötigte Angaben

Auftrag, Vergleichsbasis und zugesichertes Verhalten.

## Arbeitsablauf

1. Kläre, welche Fassungen du vergleichst. Bei Software gehören die
   zusammengehörigen Änderungen der Arbeitskopie dazu.
2. Verfolge für jede geänderte Zusage, wer das Ergebnis weiterverwendet.
   Welche Annahmen müssen außerhalb der geänderten Dateien weiter gelten?
3. Suche konkrete Gegenbeispiele für falsche Ergebnisse, Grenzwerte,
   Ausfälle und Kompatibilitätsbrüche.
4. Prüfe Berechtigungen, sensible Informationen und externe Datenwege.
5. Ordne vorhandene Tests dem geänderten Sollverhalten zu und benenne Lücken.
6. Belege jeden Fund am betroffenen Ergebnis, etwa einer Textstelle oder
   einem gezielten Test. Behandle unbestätigte Punkte als offene Fragen.
7. Bei eingerichteten Projektprüfungen den passenden Aufruf von
   `./scripts/check.sh` nur ausführen, wenn er rein lesend möglich ist.

## Indirekte Folgen

Wähle die Annahme mit der größten möglichen Folge und prüfe sie am
betroffenen Ergebnis. Wechselt etwa die Reihenfolge der Lektionen,
vergleiche die konkreten Verweise im Begleitbuch und die Kapitelmarken
im Film. Bei einem umbenannten Datenfeld prüfe auch ältere Dateien und
den Bericht, der sie einliest. Ein erfolgreicher Export allein reicht
dafür nicht.

Benenne, welche bisherigen Prüfungen oder Abnahmen sich nur auf die alte
Fassung beziehen. Vermerke getrennt, was du ausschließen konntest und
wo ein Beleg fehlt. Nenne bei fehlendem Zugriff die kleinste Gegenprobe.

## Ausgabe

Zuerst Probleme mit der größten Nutzer- oder Sicherheitsfolge nennen. Jeder
Eintrag enthält Priorität, Ort, beobachtbare Folge, Nachweis und eine begrenzte
Korrekturmöglichkeit. Ohne bestätigten Treffer ausdrücklich ein leeres Ergebnis
melden und verbleibende Prüflücken nennen. Bei der Prüfung keine Dateien
bearbeiten.

## Prüfkriterien

Prüfe den gesamten vereinbarten Umfang einschließlich neuer Dateien.

## Grenzen und Abbruch

Nur lesen. Bei unklarer Basis den geprüften Umfang einschränken und benennen.

## Ergebnis

Priorisierte Funde und Grenzen der Prüfung.
