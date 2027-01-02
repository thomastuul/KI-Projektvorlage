---
name: architekturpruefung
description: Komponenten, Abhängigkeiten und Wiederanlauf lesend bewerten.
---

# Architekturprüfung

## Zweck und Einsatz

Komponenten und Abhängigkeiten lesend bewerten.

## Benötigte Angaben

Nutzerablauf, dokumentierte Zusagen zum Verhalten und betroffene Komponenten.

## Arbeitsablauf

1. Verfolge einen Nutzerablauf über die beteiligten Schnittstellen.
2. Vergleiche Verantwortlichkeiten, Datenhaltung und Fehlerübergänge mit
   docs/ARCHITECTURE.md.
3. Bei wiederholbaren Schreibvorgängen kläre je Schritt, woran der nächste
   Lauf einen bereits wirksamen Auftrag erkennt. Trenne dauerhaft bestätigte
   Daten von neu erzeugbaren Ausgaben. Prüfe, wie konkurrierende Zugriffe
   und ein Abbruch zwischen zwei Systemen behandelt werden.
4. Belege Abweichungen an konkreten Pfaden und priorisiere nach Nutzerfolge.

Ein Import kann bereits verbucht sein, während der Bericht noch fehlt.
Prüfe, ob ein erneuter Lauf nur den Bericht ergänzt. Ist die Wirkung bei
einem externen Dienst unbekannt, muss sie vor dem erneuten Senden geklärt
werden. Plane die [Gegenproben](../testplanung/SKILL.md) am beobachtbaren
Ergebnis.

## Prüfkriterien

Prüfe Abhängigkeitsrichtung, Zustandswechsel und Fehlerweitergabe auch bei
Teilausfällen.

## Grenzen und Abbruch

Nur lesen. Ohne reproduzierbaren Pfad als offene Frage kennzeichnen.

## Ergebnis

Ablauf, betroffene Schnittstelle, Beleg und Nutzerfolge.
