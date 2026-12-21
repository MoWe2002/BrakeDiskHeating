// =====================================================================
//  Projektplanung – Ziel, Modelle, Simulationen, Präsentation
//  Kompilieren:  typst compile projektplanung.typ
// =====================================================================

// ---------- Farben (wie factsheet.typ) --------------------------------
#let uibk-blau   = rgb("#003361")
#let uibk-orange = rgb("#F29100")
#let grau-hell   = rgb("#EEF1F5")

// ---------- Layout ----------------------------------------------------
#set document(title: "Projektplanung Bremsscheibe")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2cm), numbering: "1")
#set text(lang: "de", font: "Arial", size: 10pt)
#set par(justify: true, leading: 0.6em)
#set heading(numbering: "1.1")
#show table.cell: set par(justify: false)
#show heading: set text(fill: uibk-blau)
#show heading.where(level: 1): set block(above: 1.5em, below: 0.8em)
#show heading.where(level: 2): set block(above: 1.2em, below: 0.7em)

#let infobox(titel, body) = block(
  width: 100%, fill: grau-hell, inset: 9pt, radius: 3pt,
  stroke: (left: 3pt + uibk-orange), breakable: false,
)[#text(weight: "bold", fill: uibk-blau, titel) \ #body]

// Tabelle mit blauem Kopf und abwechselnd grauen Zeilen
#let plantabelle(columns, header, ..zellen) = table(
  columns: columns,
  stroke: none,
  fill: (_, y) => if y == 0 { uibk-blau } else if calc.even(y) { grau-hell },
  inset: (x: 6pt, y: 5pt),
  table.header(..header.map(h => text(fill: white, weight: "bold", h))),
  ..zellen,
)

#let ok    = text(fill: rgb("#1E7B3A"), weight: "bold")[entschieden]
#let offen = text(fill: uibk-orange.darken(20%), weight: "bold")[offen]

// =====================================================================
//  Inhalt
// =====================================================================
#text(size: 17pt, weight: "bold", fill: uibk-blau)[Projektplanung]
#v(-0.4em)
#text(fill: luma(90))[Erwärmung einer Rennrad-Bremsscheibe bei einer Passabfahrt ·
  Gruppe 5 · Stand 21.12.2026]

#v(0.3em)
Grundlage sind das Factsheet (`docs/structure/factsheet.typ`) und die Notizen
aus der Sprechstunde (`notes/Gespraechsnotizen.md`). Getroffene Entscheidungen
sind als #ok markiert, noch zu klärende Punkte als #offen.

= Ziel des Projekts

#infobox[Kernfrage][
  Welche Modellkomplexität braucht man, um die Temperatur einer
  Rennrad-Bremsscheibe bei einer Passabfahrt verlässlich vorherzusagen, und
  wie stark hängt das Ergebnis von der angenommenen Kühlung ab?
]

#v(0.3em)
#plantabelle(
  (1cm, 1fr, 3.9cm),
  ([Nr.], [Teilfrage], [Quelle]),
  [*F1*],
  [Steigt die Spitzentemperatur von Kehre zu Kehre weiter, oder schwingt der
   Verlauf periodisch ein? Wie stark kühlt der Reibring zwischen zwei
   Bremsungen ab?],
  [Factsheet, Notizen Abschn. 2],
  [*F2*],
  [Wie verteilt sich die Wärme in der Scheibe? Wie weit weicht die
   Reibringtemperatur beim kurzen, kräftigen Bremsen von der einheitlichen
   Temperatur des 1-Knoten-Modells ab?],
  [Factsheet, Notizen Abschn. 1],
  [*F3*],
  [Wie stark beeinflusst der Wärmeübergang $h$ die Spitzentemperatur? Wann
   reicht ein gemeinsamer Mittelwert für alle Flächen?],
  [Notizen Abschn. 3],
)

= Gemeinsame Grundlage aller Modelle

- *Ein Parametersatz:* Alle Modelle lesen ihre Werte aus `src/params.m`.
  Varianten werden im Skript gesetzt, nicht im Modell.
- *Ein Fahrprofil:* `src/fahrprofil.m` liefert $v(t)$ und die Bremsleistung
  $P_B (t)$ aus Hangabtrieb, Luft- und Rollwiderstand. Alle Modelle bekommen
  dieselben Eingänge, nur so ist der Vergleich fair.
- *Szenario wie im Factsheet:* 10 Kehren bei 8 % Gefälle. Ein Zyklus dauert
  rund 52 s: 5 s Bremsen von 60 auf 20 km/h, 6 s Kehre, rund 27 s freies
  Beschleunigen und 14 s bei 60 km/h.
- *60 km/h bleiben* #ok. Die Daten des Papers reichen nur bis 48 km/h. Die
  Extrapolation ist aber harmlos: Das Polynom aus dem Paper ergibt bei 60 km/h
  117 W/(m² K), ein Potenzgesetz durch die letzten Datenpunkte 118 W/(m² K).
  Eine Begrenzung auf 48 km/h würde dagegen das Szenario verändern, denn ohne
  Bremsen rollt das Rad auf 8 % Gefälle bis etwa 69 km/h.

= Modelle

#plantabelle(
  (2.9cm, 1fr, 2.3cm),
  ([Modell], [Inhalt], [Stand]),
  [*M0 Fahrmechanik*],
  [$v(t)$ und $P_B (t)$ aus der Energiebilanz des Fahrers. Noch zu prüfen: der
   Einfluss der Rotationsträgheit der Laufräder (Factsheet).],
  [fertig, Prüfung offen],
  [*M1a 1-Knoten, Reibring*],
  [Eine Temperatur, Masse nur des Reibrings. Obere Grenze, weil Arme und Nabe
   keine Wärme aufnehmen. Herleitung in `docs/theory/0D_model.typ`.],
  [fertig],
  [*M1b 1-Knoten, ganze Scheibe*],
  [Wie M1a, aber mit Masse und Oberfläche von Reibring, Armen und
   Nabenaufnahme ($C = m c_p$ wie in den Notizen). Untere Grenze, weil die
   Wärme sofort überall verteilt ist.],
  [neu],
  [*M2 3-Knoten*],
  [Reibring, Verbindungsarme und Nabenaufnahme mit je eigener Wärmekapazität.
   Die Reibungswärme geht nur in den Reibring. Wärmeleitung koppelt die Knoten
   ($G = lambda A_"quer" \/ L$, 6 Arme parallel), jeder Knoten hat eigene
   Konvektion und Strahlung. *Hauptmodell.*],
  [neu],
  [*M3 feine Referenz*],
  [Radiales 1D-Modell mit rund 30 Knoten. Prüft, ob 3 Knoten ausreichen
   (Konvergenz), und beantwortet die Frage aus dem Factsheet nach der nötigen
   räumlichen Auflösung.],
  [optional, #offen],
)

#v(0.3em)
Die Begründung, warum die Knoten radial hintereinander liegen und nicht über
Dicke oder Winkel verteilt sind, steht in `docs/theory/zeitskalen.typ`.

= Wärmeströme und Modellentscheidungen

#plantabelle(
  (3.2cm, 1fr, 1fr, 2.2cm),
  ([Wärmestrom], [Nennfall], [Varianten für die Sensitivität], [Stand]),
  [*Reibungswärme*],
  [$k_S k_V P_B$ mit $k_V = "0,7"$ und $k_S = "0,9"$, nur in den Reibring],
  [$k_V$ von 0,6 bis 0,8, $k_S$ von 0,8 bis 1,0],
  [#ok],
  [*Konvektion Reibring*],
  [*H3:* Paper, flächengewichteter Mittelwert (wie im 0D-Modell)],
  [*H1:* Platte mit $L = 160$ mm (untere Grenze) \
   *H2:* Platte mit $L = 18$ mm (obere Grenze) \
   *H4:* Paper, Reibflächen und Kanten getrennt],
  [#ok],
  [*Konvektion Arme und Nabenaufnahme*],
  [Vorschlag: Plattenkorrelation mit der Armbreite als Länge; das Paper
   liefert dafür keine Werte],
  [–],
  [#offen],
  [*Strahlung*],
  [Wird mitgerechnet, $epsilon = "0,19"$ (Paper). Ein Term im Code, mit
   $epsilon = 0$ abschaltbar.],
  [$epsilon = 0$ und $epsilon = "0,5"$ (angelaufene Scheibe)],
  [#ok],
  [*Bremssattel*],
  [Keine zusätzliche Kopplung, die Aufteilung steckt in $k_S$],
  [Ansatz aus dem Paper zuschalten, nur während des Bremsens:
   $h_"pads" = 25 thin v$, Fläche ein 20°-Bogen beider Seiten],
  [#ok],
  [*Nabe*],
  [Randbedingung am Knoten Nabenaufnahme: isoliert, feste Temperatur oder
   Kontaktwiderstand zur Nabe],
  [alle drei Varianten],
  [#offen],
  [*Lochung*],
  [Bisher ignoriert (Vollmaterial). Alternative: Masse und Fläche korrigieren],
  [–],
  [#offen],
)

#v(0.3em)
Überschlägige Größenordnungen zur Einordnung (Nennfall, 250 °C): Strahlung
3 bis 7 % der Konvektion (bei $epsilon = "0,5"$ bis 19 %), Sattel nach dem
Ansatz des Papers 15 bis 18 %. Der Sattelansatz ist im Paper an einem
einzigen Versuch bei 4 m/s angepasst und bei uns stark extrapoliert. Er ist
deshalb nur eine Sensitivitätsvariante.

= Simulationen

#plantabelle(
  (0.9cm, 1fr, 1.9cm, 2.6cm),
  ([Nr.], [Simulation], [Modelle], [Frage]),
  [*S1*],
  [*Verifikation.* Energiebilanz geschlossen; M1 gegen die analytische Lösung;
   M2 mit sehr großer Wärmeleitfähigkeit muss M1b ergeben; Konvergenz in
   Zeitschritt und Knotenzahl.],
  [alle], [Vertrauen in den Code],
  [*S2*],
  [*Stationärer Fall.* Konstante Geschwindigkeit (20, 40, 60 km/h), die
   Bremsleistung hält $v$. Gleichgewichtstemperatur je Knoten.],
  [M1, M2], [Notizen Abschn. 2],
  [*S3*],
  [*Passabfahrt, Nennfall.* 10 Kehren, $T(t)$ je Knoten, Spitze und
   Abkühlung je Kehre, Einschwingen.],
  [M1a, M1b, M2], [F1],
  [*S4*],
  [*Modellvergleich.* Reibring (M2) gegen M1a und M1b in den Bremsspitzen,
   Wärmeverteilung und Energie je Knoten über die Zeit.],
  [M1, M2, (M3)], [F2],
  [*S5*],
  [*Sensitivität Kühlung.* H1 bis H4 bei gleichem Fahrprofil und
   Wärmeeintrag. Spitzentemperatur, Abkühlung, Einschwingen.],
  [M1, M2], [F3],
  [*S6*],
  [*Weitere Sensitivitäten (Anhang).* $k_V$ und $k_S$, Strahlung ($epsilon$),
   Sattelkopplung, Randbedingung an der Nabe, Kontaktwiderstand Arm/Nabe,
   $c_p (T)$, Vergleichslauf mit $v_"max" = 48$ km/h ohne Extrapolation.],
  [M2], [Welche Vereinfachungen wirken spürbar?],
  [*S7*],
  [*Szenarien (optional, Ausblick).* Gefälle, Fahrergewicht, Scheibendicke,
   Bremsstrategie (kurz und hart gegen lang und sanft).],
  [M2], [Anwendung],
)

== Zielgrößen der Auswertung

- Spitzentemperatur des Reibrings, gesamt und je Kehre
- Temperatur vor jeder Bremsung (Grundniveau) und Temperatursprung je
  Bremsung. Beide getrennt auswerten: Der Sprung hängt fast nur von Masse und
  Wärmeeintrag ab, das Grundniveau vor allem von der Kühlung.
- Abkühlung zwischen zwei Bremsungen
- Kehre, ab der der Verlauf eingeschwungen ist (Spitze steigt um weniger als 1 K)
- Temperaturunterschied zwischen den Knoten und Energieaufteilung auf
  Speicherung, Konvektion, Strahlung und Nabe

#infobox[Erste Überschlagsrechnung zu S2 (M1a, Kühlung H3, ohne Strahlung)][
  Wer dauerhaft bremst, um die Geschwindigkeit zu halten, bringt bei 20 km/h
  rund 210 W in die Scheibe, bei 60 km/h nur rund 160 W, weil der
  Luftwiderstand mitbremst. Gleichzeitig ist die Kühlung bei 20 km/h fast
  dreimal schlechter. Im Gleichgewicht ergibt das rund *295 °C bei 20 km/h*,
  230 °C bei 40 km/h und *100 °C bei 60 km/h*. Langsames Dauerbremsen wäre damit
  kritischer als die Kehrenabfahrt (Spitze rund 250 °C). Das muss S2 mit dem
  fertigen Modell bestätigen.
]

= Präsentation und Abgabe

Vorgaben aus der Sprechstunde: höchstens 15 Minuten, rund 15 Folien, kein
Bericht, dafür ein Anhang mit erklärenden Folien. Lesbarer MATLAB-Code mit
Einheiten wird mit abgegeben, eigene Überlegungen sollen sichtbar sein.

#plantabelle(
  (3.3cm, 1.7cm, 1fr),
  ([Block], [Folien], [Inhalt]),
  [*Einführung*], [1–3], [Motivation, Szenario, Fragestellung F1 bis F3],
  [*Modellierung*], [4–7],
  [Systemgrenze und Annahmen; Zeitskalen und Knotenwahl; Knotenbilanzen;
   Wärmeübergang],
  [*Ergebnisse*], [8–13],
  [Verifikation (kurz); stationärer Fall (S2); Passabfahrt (S3);
   1 gegen 3 Knoten (S4); Sensitivität Kühlung (S5)],
  [*Abschluss*], [14–15], [Antworten auf F1 bis F3, Grenzen, Ausblick],
  [*Anhang*], [–],
  [Herleitungen, Parameter mit Quellen, S6, Grundlagen zum Wärmeübergang,
   Hinweise zum Code],
)

= Offene Punkte und nächste Schritte

== Zu klären

+ *Verteiltparametrisches Modell:* Das Factsheet kündigt ein
  verteiltparametrisches Modell an, der Professor betont das 3-Knoten-Modell.
  Vorschlag: M2 als Hauptmodell, M3 nur als Konvergenztest.
+ *Geometrie der Arme und der Nabenaufnahme:* Breite, Länge und Fläche der
  Arme fehlen. Messen wir eine echte Scheibe, oder schätzen wir aus
  Produktdaten? Das Paper nennt für seine Scheibe Arme von 40 mm Länge, 14 mm
  breit am Reibring, 5 mm in der Mitte und 7 mm an der Nabe.
+ *Randbedingung an der Nabe:* vermutlich die wichtigste neue Annahme in M2.
+ *Lochung im Reibring:* ignorieren oder Masse und Fläche korrigieren.
+ *Konvektion an Armen und Nabenaufnahme:* Ansatz festlegen.
+ *Aufteilung im Team.*

== Nächste Schritte im Code

+ Strahlung als Term mit `p.eps` in `src/model_0D.m` ergänzen.
+ Wärmeübergang als eigene Funktion mit wählbarer Variante H1 bis H4
  auslagern, damit alle Modelle dieselben Ansätze nutzen.
+ M1b und M2 (`src/model_3K.m`) mit derselben Schnittstelle wie `model_0D`.
+ Je Simulation S1 bis S6 ein Skript in `scripts/`.
