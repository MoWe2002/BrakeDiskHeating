# Erwärmung einer Rennrad-Bremsscheibe bei einer Passabfahrt

Projekt im Kurs Thermofluiddynamik, Universität Innsbruck, WS 2026/27.
Gruppe 5: Anton Bernecker, Marvin Pitzinger, Moritz Werner.

## Worum es geht

Ein Rennradfahrer fährt einen Pass mit 8 % Gefälle und 10 Kehren hinunter.
Vor jeder Kehre bremst er von 60 auf 20 km/h, danach rollt er wieder auf
60 km/h. Die Bremsenergie wird zum großen Teil in der dünnen
Vorderrad-Bremsscheibe zu Wärme.

Wir simulieren in MATLAB, wie heiß die Scheibe dabei wird, und vergleichen
Modelle unterschiedlicher Komplexität:

- **1-Knoten-Modell (0D):** eine Temperatur für die ganze Scheibe. Ist fertig.
- **3-Knoten-Modell:** Reibring, Verbindungsarme und Nabenaufnahme mit je
  eigener Temperatur. Ist das Hauptmodell und noch in Arbeit.

Die Leitfragen:

1. Steigt die Spitzentemperatur von Kehre zu Kehre weiter, oder pendelt sie
   sich ein?
2. Wie stark weicht die Temperatur des Reibrings im 3-Knoten-Modell vom
   1-Knoten-Modell ab?
3. Wie stark hängt das Ergebnis vom Wärmeübergang an die Luft ab?

Der vollständige Plan mit allen Modellen, Simulationen und offenen Punkten
steht in [docs/structure/projektplanung.typ](docs/structure/projektplanung.typ).

## Ordnerstruktur

```
BrakeDiskHeating/
├── README.md
├── startup.m          wird automatisch ausgeführt bei öffnen des Projektordners
├── BrakeDiskHeating_factsheet_gruppe5.pdf   abgegebenes Factsheet
│
├── src/                  MATLAB-Funktionen (Modelle und Bausteine)
│   ├── params.m            alle Parameter als Struct, einzige Quelle für Zahlenwerte
│   ├── fahrprofil.m        Geschwindigkeit v(t) und Bremsleistung P_B(t) der Abfahrt
│   └── model_0D.m          1-Knoten-Modell der Scheibe, inkl. Wärmeübergang aus dem Paper
│
├── scripts/              MATLAB-Skripte, die Simulationen ausführen und plotten
│   └── sim_model.m         Passabfahrt mit dem 0D-Modell, Auswertung und Plots
│
├── docs/                 Dokumente in Typst
│   ├── structure/          Organisation des Projekts
│   │   ├── factsheet.typ     Quelle des Factsheets (Szenario, Ausgangswerte)
│   │   └── projektplanung.typ  Ziel, Modelle, Simulationen, Präsentation, offene Punkte
│   └── theory/             Herleitungen und Hintergrund
│       ├── 0D_model.typ      Herleitung der 0D-Gleichung mit allen Annahmen
│       ├── wearmeuebergangs_koeff.typ  Grundlagen zum Wärmeübergang, Lösung im Paper
│       └── zeitskalen.typ    Zeitskalen und Begründung der Knotenwahl
│
├── notes/                Notizen
│   └── Gespraechsnotizen.md  Ergebnisse der Sprechstunde beim Professor
│
└── literatur/            Paper (Feier und Redfield 2018, Feier, Way und Redfield 2020)
```

## Schnellstart

**Simulation in MATLAB.** Das öffnen des projekts lässt `startup.m` ausführen. Es fügt `src/` und `scripts/` zum MATLAB-Pfad hinzu, danach lassen
sich alle Funktionen und Skripte aus jedem Ordner aufrufen:

```matlab
sim_model       % Passabfahrt mit dem 0D-Modell
```

Das Skript rechnet die Passabfahrt aus dem Factsheet, gibt die wichtigsten
Kennwerte im Command Window aus und öffnet drei Figures: Zeitverläufe,
Spitzen je Kehre und Energiebilanz.

**Dokumente.** Die Dokumente sind in [Typst](https://typst.app) geschrieben.
Kompilieren mit:

```
typst compile docs/theory/0D_model.typ
```

Das Paket `cetz` für die Abbildungen lädt Typst beim ersten Kompilieren
selbst herunter.

## Konventionen

- **Parameter nur in `src/params.m` ändern.** Alle Modelle bekommen den
  ganzen Struct `p = params()`. Varianten für Sensitivitäten werden im Skript
  gesetzt (z. B. `p.k_S = 1;`). Geometrie und Dichte bitte nur in `params.m`
  ändern, weil Flächen und Masse dort daraus berechnet werden.
- **Einheiten:** SI-Einheiten, Temperaturen in °C. Jede Größe in `params.m`
  hat ihre Einheit im Kommentar.
- **Modelle** liegen als Funktion in `src/` und haben dieselbe Schnittstelle:
  `[T, ...] = model_xxx(t, P_B, v, p)`. So können Skripte die Modelle
  einfach austauschen und vergleichen.
- **Skripte** in `scripts/` rechnen eine bestimmte Simulation und erzeugen
  die Plots. Ein Skript pro Simulation aus der Projektplanung (S1 bis S7).
- **Git:** Jede Person arbeitet auf einem eigenen Branch (z. B.
  `mw/0d-modell`), `main` bleibt der abgestimmte Stand.

## Literatur

- Feier, I.; Redfield, R. (2018): *Thermal/Mechanical Measurement and Modeling
  of Bicycle Disc Brakes.* Proceedings 2(6), 215.
  [doi:10.3390/proceedings2060215](https://doi.org/10.3390/proceedings2060215).
  Quelle für den Wärmeübergang (Tab. 2) und viele Stoffwerte.
- Feier, I.; Way, J.; Redfield, R. (2020): *Bicycle Disc Brake Thermal
  Performance: Combining Dynamometer Tests, Bicycle Experiments, and
  Modeling.* Proceedings 49(1), 100.
  [doi:10.3390/proceedings2020049100](https://doi.org/10.3390/proceedings2020049100).
  Reibwerte der Beläge und Messungen bei echten Abfahrten.
