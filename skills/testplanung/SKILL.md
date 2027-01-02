---
name: testplanung
description:
  Entwirft aus zugesichertem Verhalten und Ausfallfolgen einen kompakten,
  priorisierten Satz beobachtbarer Prüfungen. Verwenden, wenn Testfälle geplant
  oder auf relevante Lücken untersucht werden sollen, auch für idempotente
  Abläufe und Wiederanlauf. Implementierung nur auf ausdrücklichen Auftrag.
---

# Testplanung

## Zweck und Einsatz

Beobachtbare Verhaltenstests nach Risiko planen.

## Benötigte Angaben

Nutzerablauf, Grenzwerte und Ausfallfolgen.

## Arbeitsablauf

1. Zugesichertes Verhalten, wichtige Aufrufer und bestehende Prüfungen erfassen.
2. Ergebnisse und Zustände benennen, die außerhalb der Komponente sichtbar sein
   müssen.
3. Risiken nach möglicher Auswirkung und Eintrittswahrscheinlichkeit ordnen.
4. Für die wichtigsten Risiken je ein repräsentatives Beispiel, einen
   Grenzübergang und eine absichtliche Fehlbedienung auswählen.
5. Frühere Defekte nur dann ergänzen, wenn ein erneutes Auftreten plausibel ist.
6. Externe Dienste, Zeit und Zufall durch kontrollierte Schnittstellen ersetzen.
7. Tests ausschließlich implementieren, wenn der Auftrag dies einschließt.

Für jeden Fall Zweck, Ausgangslage, Handlung und sichtbares Ergebnis angeben.
Abdeckungswerte dürfen bei der Suche helfen, belegen aber ohne aussagekräftige
Erwartung keine Verhaltenssicherheit.

## Wiederholung und Wiederanlauf

Für einen wiederholbaren Vorgang bestimme zuerst, wie derselbe Auftrag
erkennbar ist. Zwei gewollte Buchungen dürfen denselben Betrag haben.
Wähle die Fälle, die zum tatsächlichen Risiko passen.

- Führe als Referenz einen vollständigen Lauf in der Testumgebung an.
  Plane danach dieselbe Eingabe mit derselben Auftragskennung ein.
  Vergleiche Bestand und Außenwirkung, nicht nur den Rückgabewert.
- Unterbrich gedanklich vor und nach jedem dauerhaften Schritt. Prüfe
  am Entwurf, wie der nächste Lauf den vorhandenen Zustand erkennt,
  fehlende Schritte ergänzt und fremde Änderungen erhält.
- Plane eine Gegenprobe mit gleichem Inhalt und neuer Kennung. Kläre
  auch, was bei derselben Kennung mit geändertem Inhalt geschehen soll.
- Wenn mehrere Läufe zugleich möglich sind, plane einen gleichzeitigen
  Start. Als Gegenprobe für externe Dienste simuliere eine verlorene
  Bestätigung nach erfolgreicher Verarbeitung.

Beschreibe für jeden Fall den erwarteten Endzustand und woran ein
doppelter oder fehlender Effekt zu erkennen wäre. Für die Beurteilung
eines durchgeführten Versuchs gilt die
[Ergebnisprüfung](../ergebnispruefung/SKILL.md).

## Prüfkriterien

Jeder Test benötigt ein beobachtbares Ergebnis und einen klaren Fehlerfall.

## Grenzen und Abbruch

Bei unklarem Sollverhalten Rückfrage statt erfundener Erwartung. Ohne Auftrag
keine Implementierung.

## Ergebnis

Priorisierte Fälle und verbleibende Lücken.
