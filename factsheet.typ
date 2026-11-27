// =====================================================================
//  Factsheet – Thermofluiddynamik-Projekt "Bremsscheibe Rennrad"
//  Kompilieren:  typst compile factsheet.typ
// =====================================================================
#import "@preview/cetz:0.4.1"

// ---------- Projektdaten (hier anpassen) ------------------------------
#let titel      = "Erwärmung einer Rennrad-Bremsscheibe bei einer Passabfahrt"
#let untertitel = "Projektvorschlag · Transiente MATLAB-Simulation: 0D vs. radial 1D"
#let lv         = "Thermofluiddynamik · WS 2026/27"
#let team       = ("Anton Bernecker", "Marvin Pitzinger", "Moritz Werner")
#let datum      = datetime.today().display("[day].[month].[year]")

// ---------- Farben (UIBK-CI) ------------------------------------------
#let uibk-blau   = rgb("#003361")
#let uibk-orange = rgb("#F29100")
#let grau-hell   = rgb("#EEF1F5")
#let orange-hell = uibk-orange.lighten(60%)
#let stahl       = rgb("#9AA5B1")
#let waerme      = rgb("#C8102E")
#let kuehl       = rgb("#2A7AB8")

// ---------- UIBK-Logo (Vektor, nachgebaut) ----------------------------
#let uibk-logo(h: 1.3cm) = {
  let q   = h * 0.46
  let gap = h - 2 * q
  grid(
    columns: (q, auto),
    column-gutter: h * 0.22,
    align: horizon,
    stack(dir: ttb, spacing: gap,
      rect(width: q, height: q, fill: uibk-blau),
      rect(width: q, height: q, fill: uibk-orange),
    ),
    {
      set text(font: "Arial", size: h * 0.52, fill: uibk-blau,
               top-edge: "x-height", bottom-edge: "baseline")
      set par(leading: h * 0.24, justify: false)
      [universität \ innsbruck]
    },
  )
}

// ---------- Seiten- und Textlayout ------------------------------------
#set document(title: titel, author: team)
#set page(
  paper: "a4",
  margin: (top: 3cm, bottom: 1.5cm, x: 1.8cm),
  header: context [
    #grid(
      columns: (auto, 1fr),
      align: (left + horizon, right + horizon),
      uibk-logo(h: 1.2cm),
      text(size: 8pt, fill: uibk-blau)[#lv \ Factsheet · #datum],
    )
    #v(-0.2cm)
    #line(length: 100%, stroke: 1.5pt + uibk-orange)
  ],
  footer: context [
    #set text(size: 7.5pt, fill: gray)
    #team.join(", ") #h(1fr) Seite #counter(page).display()
  ],
)
#set text(lang: "de", font: "Arial", size: 9.5pt)
#set par(justify: true, leading: 0.4em)

#show heading.where(level: 1): it => block(above: 0.75em, below: 0.4em)[
  #box(width: 4pt, height: 0.9em, fill: uibk-orange, baseline: 0.1em)
  #h(4pt)
  #text(fill: uibk-blau, size: 12pt, weight: "bold", it.body)
]
#show figure.caption: set text(size: 8.5pt)
#show table.cell: set par(justify: false)
#set figure(gap: 0.6em)

#let infobox(titel, body) = block(
  width: 100%, fill: grau-hell, inset: 9pt, radius: 3pt,
  stroke: (left: 3pt + uibk-blau),
)[#text(weight: "bold", fill: uibk-blau, titel) \ #body]

#let legende(farbe, body) = box[#box(width: 1.4em, height: 0.6em, fill: farbe, baseline: 0.05em) #h(2pt) #body]

// ---------- Skizze 1: Passstraße + Geschwindigkeitsprofil -------------
#let skizze-pass = text(size: 7.5pt, cetz.canvas(length: 1cm, {
  import cetz.draw: *
  set-style(content: (padding: 2pt))
  let L = 5.0          // Länge einer Geraden
  let R = 0.6          // Kehrenradius
  let ys = (0, -2 * R, -4 * R, -6 * R)
  let strasse = 10pt + luma(215)
  let breit = 5pt

  // Straßenverlauf (Draufsicht)
  for (i, y) in ys.enumerate() {
    line((0, y), (L, y), stroke: strasse)
    if i < 3 {
      if calc.even(i) {
        arc((L, y - R), start: -90deg, stop: 90deg, radius: R, anchor: "origin", stroke: strasse)
      } else {
        arc((0, y - R), start: 90deg, stop: 270deg, radius: R, anchor: "origin", stroke: strasse)
      }
    }
  }
  // Zonen je Gerade (in Fahrtrichtung): beschleunigen | 60 km/h halten | bremsen
  for (i, y) in ys.enumerate() {
    let x(f) = if calc.even(i) { f * L } else { (1 - f) * L }
    if i < 3 {
      line((x(0.45), y), (x(0.70), y), stroke: breit + orange-hell)
      line((x(0.70), y), (x(1.0), y), stroke: breit + uibk-orange)
      if calc.even(i) {
        arc((L, y - R), start: -90deg, stop: 90deg, radius: R, anchor: "origin", stroke: breit + orange-hell)
      } else {
        arc((0, y - R), start: 90deg, stop: 270deg, radius: R, anchor: "origin", stroke: breit + orange-hell)
      }
    }
    // Fahrtrichtungspfeil
    line((x(0.15), y), (x(0.27), y), stroke: 0.8pt + luma(90), mark: (end: ">", fill: luma(90)))
  }

  // Beschriftung erste Gerade
  content((0.225 * L, 0.3), anchor: "south", align(center)[Beschleunigen \ 20 → 60 km/h])
  content((0.575 * L, 0.3), anchor: "south", align(center)[halten \ 60 km/h])
  content((0.85 * L, 0.3), anchor: "south", align(center)[*Bremsen* \ 60 → 20 km/h])
  content((L + R + 0.2, -R), anchor: "west", align(left)[*Kehre* \ 20 km/h])
  content((-0.25, 0), anchor: "east", align(right)[Start \ (Passhöhe)])
  content((-R - 0.2, -3 * R), anchor: "east", align(right)[10 Kehren \ 8 % Gefälle])
}))

#let skizze-vt = text(size: 7.5pt, cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let sx = 0.072    // cm pro s
  let sy = 0.036    // cm pro km/h
  let P(t, v) = (t * sx, v * sy)
  let H = 70

  // Phasen hinterlegen
  for t0 in (0, 50) {
    rect(P(t0, 0), P(t0 + 5, H), fill: uibk-orange.lighten(30%), stroke: none)
    rect(P(t0 + 5, 0), P(t0 + 11, H), fill: orange-hell, stroke: none)
    rect(P(t0 + 36, 0), P(t0 + 50, H), fill: orange-hell, stroke: none)
  }
  // Gitter
  for v in (20, 40, 60) {
    line(P(0, v), P(100, v), stroke: (paint: luma(190), thickness: 0.4pt, dash: "dashed"))
  }
  // Achsen
  line(P(0, 0), P(106, 0), mark: (end: ">", fill: black), stroke: 0.7pt)
  line(P(0, 0), P(0, H + 6), mark: (end: ">", fill: black), stroke: 0.7pt)
  for t in (0, 25, 50, 75, 100) {
    line(P(t, 0), (t * sx, -0.08), stroke: 0.6pt)
    content((t * sx, -0.12), anchor: "north", [#t])
  }
  for v in (20, 40, 60) { content((-0.08, v * sy), anchor: "east", [#v]) }
  content(P(106, 0), anchor: "north-east", padding: (top: 0.42cm))[$t$ in s]
  content(P(0, H + 6), anchor: "south-west", padding: 2pt)[$v$ in km/h]

  // Profil (2 Zyklen)
  let pts = ((0, 60), (5, 20), (11, 20), (36, 60), (50, 60),
             (55, 20), (61, 20), (86, 60), (100, 60))
  line(..pts.map(p => P(p.at(0), p.at(1))), stroke: 1.6pt + uibk-blau)

  // Phasennummern
  content(P(2.5, H - 5), text(size: 7pt, weight: "bold", fill: uibk-blau)[1])
  content(P(8, H - 5), text(size: 7pt, weight: "bold", fill: uibk-blau)[2])
  content(P(23.5, H - 5), text(size: 7pt, weight: "bold", fill: uibk-blau)[3])
  content(P(43, H - 5), text(size: 7pt, weight: "bold", fill: uibk-blau)[4])
}))

// ---------- Skizze 2: Bremsscheibe (Ansicht + Schnitt) ----------------
#let s = 0.03   // cm pro mm
#let polar(r, a) = (r * calc.cos(a), r * calc.sin(a))
#let sektor(r1, r2, a1, a2, n: 16) = {
  let aussen = range(n + 1).map(k => polar(r2, a1 + (a2 - a1) * k / n))
  let innen  = range(n + 1).map(k => polar(r1, a2 - (a2 - a1) * k / n))
  aussen + innen
}

#let skizze-scheibe = text(size: 10.5pt, cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let ra = 80 * s
  let ri = 62 * s
  let rn = 28 * s
  let ac = 140deg   // Lage des Bremssattels

  // Reibring
  circle((0, 0), radius: ra, fill: stahl, stroke: 0.8pt + luma(80))
  circle((0, 0), radius: ri, fill: white, stroke: 0.8pt + luma(80))
  // Spiderarme
  for k in range(6) {
    let a = k * 60deg + 30deg
    line(polar(rn * 0.9, a), polar(ri + 0.05, a + 18deg), stroke: (paint: stahl, thickness: 7pt, cap: "round"))
  }
  // Nabenaufnahme mit 6 Schrauben
  circle((0, 0), radius: rn, fill: stahl, stroke: 0.8pt + luma(80))
  circle((0, 0), radius: 17 * s, fill: white, stroke: 0.8pt + luma(80))
  for k in range(6) { circle(polar(22 * s, k * 60deg + 30deg), radius: 0.06, fill: luma(60), stroke: none) }
  // Lochung im Reibring
  for k in range(24) { circle(polar(71 * s, k * 15deg), radius: 0.07, fill: white, stroke: 0.4pt + luma(80)) }

  // Bremssattel (transparent) + Belag
  line(..sektor(ri - 0.12, ra + 0.35, ac - 17deg, ac + 17deg), close: true,
       fill: uibk-blau.transparentize(65%), stroke: 1pt + uibk-blau)
  line(..sektor(ri, ra, ac - 12deg, ac + 12deg), close: true,
       fill: uibk-orange, stroke: 0.6pt + uibk-orange.darken(30%))

  // Drehrichtung
  arc((0, 0), start: -10deg, stop: -70deg, radius: ra + 0.3, anchor: "origin",
      stroke: 1pt + black, mark: (end: ">", fill: black))
  content(polar(ra + 0.55, -40deg))[$omega$]

  // Anströmung
  for y in (-1.3, -0.6, 0.1) {
    line((ra + 1.7, y - 1.2), (ra + 0.8, y - 1.2), stroke: 0.8pt + kuehl, mark: (end: ">", fill: kuehl))
  }
  content((ra + 1.25, -2.65), anchor: "north", text(fill: kuehl)[Fahrtwind $v$])

  // Beschriftungen
  let label(p, q, body, anchor: "west") = {
    line(p, q, stroke: 0.5pt + luma(60))
    content(q, anchor: anchor, body)
  }
  label(polar(ra + 0.3, ac), (-3.3, 2.35), anchor: "east", align(right)[Bremssattel \ mit Belägen])
  label(polar(70 * s, 50deg), (2.9, 2.2), [Reibring \ $r = 62 … 80$ mm])
  label(polar(48 * s, 44deg), (2.9, 1.0), [Verbindungsarm])
  label(polar(24 * s, -10deg), (2.9, 0.15), [Nabenaufnahme \ (6-Loch)])
}))

#let skizze-schnitt = text(size: 10.5pt, cetz.canvas(length: 1.6cm, {
  import cetz.draw: *
  let ra = 80 * s
  let ri = 62 * s
  let rn = 22 * s
  let d  = 0.11       // halbe Dicke (überhöht)
  let pb = 0.3        // Belagdicke

  // Achse
  line((-1.4, 0), (1.4, 0), stroke: (paint: luma(80), thickness: 0.5pt, dash: "dash-dotted"))
  // Nabe
  rect((-1.1, 0), (0.25, rn), fill: luma(215), stroke: 0.6pt + luma(80))
  // Scheibe
  rect((-d, rn), (d, ra), fill: stahl, stroke: 0.8pt + luma(60))
  rect((-d, ri), (d, ra), fill: stahl.darken(15%), stroke: 0.8pt + luma(60))
  // Bremssattel
  rect((-0.95, ri - 0.15), (0.95, ra + 0.35), fill: uibk-blau.transparentize(80%), stroke: 1pt + uibk-blau, radius: 0.08)
  // Beläge, Trägerplatten, Kolben
  for sg in (-1, 1) {
    rect((sg * d, ri), (sg * (d + pb), ra), fill: uibk-orange, stroke: 0.6pt + uibk-orange.darken(30%))
    rect((sg * (d + pb), ri), (sg * (d + pb + 0.08), ra), fill: luma(70), stroke: none)
    rect((sg * (d + pb + 0.08), ri + 0.12), (sg * 0.95, ra - 0.12), fill: luma(175), stroke: 0.5pt + luma(90))
  }
  // Reibungswärme an der Kontaktfläche
  for sg in (-1, 1) {
    line((sg * (d + pb * 0.6), (ri + ra) / 2), (sg * d * 0.2, (ri + ra) / 2),
         stroke: 1.2pt + waerme, mark: (end: ">", fill: waerme))
  }
  // Wärmeleitung radial
  line((0, ri - 0.05), (0, rn + 0.35), stroke: 1.2pt + waerme, mark: (end: ">", fill: waerme))
  // Konvektion
  for y in (1.1, 1.45) {
    for sg in (-1, 1) {
      line((sg * (d + 0.05), y), (sg * 0.75, y), stroke: 1pt + kuehl, mark: (end: ">", fill: kuehl))
    }
  }
  // Strahlung
  for sg in (-1, 1) {
    line((sg * (d + 0.05), 0.85), (sg * 0.75, 0.85),
         stroke: (paint: waerme.lighten(30%), thickness: 0.9pt, dash: "densely-dashed"),
         mark: (end: ">", fill: waerme.lighten(30%)))
  }

  let label(p, q, body, anchor: "west") = {
    line(p, q, stroke: 0.5pt + luma(60))
    content(q, anchor: anchor, body)
  }
  label((d + pb * 0.5, ri + 0.1), (1.5, 1.75), [Bremsbelag])
  label((0.85, ra + 0.25), (1.5, 2.95), text(fill: uibk-blau)[Bremssattel / Kolben])
  label((0.12, (ri + ra) / 2), (1.5, 2.35), text(fill: waerme)[Reibungswärme $dot(Q)_R$])
  label((0.75, 0.85), (1.5, 0.85), text(fill: waerme.lighten(10%))[Strahlung])
  label((0.75, 1.3), (1.5, 1.3), text(fill: kuehl)[Konvektion $h(v)$])
  label((0.03, 0.75), (1.5, 0.4), text(fill: waerme)[Wärmeleitung zur Nabe])
  label((-0.5, rn * 0.5), (-1.5, 0.35), anchor: "east")[Nabe]
  content((0, -0.15), anchor: "north", text(size: 8.5pt, fill: luma(90))[Radachse · Dicke überhöht])
}))

// =====================================================================
//  Inhalt
// =====================================================================
#block(below: 0.9em)[
  #text(size: 17pt, weight: "bold", fill: uibk-blau, hyphenate: false, titel) \
  #v(-0.3em)
  #text(size: 11pt, fill: uibk-blau.lighten(25%), untertitel) \
  #v(0.2em)
  #text(size: 9pt)[*Team:* #team.join(", ") #h(1.5em)]
]

= Idee und Fragestellung
Bei einer Passabfahrt wird ein Teil der mechanischen Energie durch die Bremsen
in Wärme umgewandelt. Wiederholtes Bremsen kann die Temperatur der dünnen
Bremsscheibe deutlich erhöhen. Wir wollen den Temperaturverlauf der
*Vorderrad-Bremsscheibe in MATLAB simulieren* und untersuchen, welche
räumliche Auflösung dafür notwendig ist.

#infobox("Ziel des Projekts")[
  + Steigt die Spitzentemperatur von Kehre zu Kehre weiter an oder stellt sich
    ein periodisch eingeschwungener Temperaturverlauf ein?
  + Wie unterscheiden sich ein 0D-Modell mit einer Scheibentemperatur und ein
    radiales 1D-Modell bei der Vorhersage der Spitzentemperatur und des Einschwingens?
]

= Vorgeschlagenes Abfahrtsszenario
Die Abfahrt bei 8 % Gefälle besteht aus bis zu zehn gleichen Kehrenzyklen.
Ein Zyklus umfasst 5 s Bremsen von 60 auf 20 km/h, 6 s Kehrenfahrt bei 20 km/h,
etwa 25 s freies Beschleunigen und 14 s Halten von 60 km/h.
In der Kehre und auf dem Abschnitt bei 60 km/h wird gebremst, um die
Geschwindigkeit zu halten. Die Dauer der freien Beschleunigung ergibt sich
aus der Fahrmechanik.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 0.7cm,
    align: center + horizon,
    scale(90%, reflow: true, skizze-vt),
    text(size: 9pt, table(
      columns: (auto, 1fr),
      stroke: none,
      fill: (_, y) => if calc.odd(y) { grau-hell },
      inset: (x: 5pt, y: 4pt),
      [*Fahrer + Rad*], [88 kg (80 + 8 kg)],
      [*Gefälle / Kehren*], [8 % / bis zu 10],
      [*Laufradradius*], [0,34 m],
      [*Bei zehn Kehren*], [≈ 6 km / 480 Hm / 8 min],
      [*Umgebung*], [20 °C, Windstille, Trocken],
    )),
  ),
  caption: [Idealisiertes Fahrprofil für zwei Zyklen. 1 Bremsen, 2 Kehre,
    3 Beschleunigen, 4 Gerade mit konstanter Geschwindigkeit.],
  kind: image,
  supplement: [Abbildung],
)

= Systemgrenze und Wärmeströme
Das thermische System umfasst Reibring, Verbindungsarme und Nabenaufnahme.
Der Reibring nimmt einen Teil der Reibungswärme auf. Die Scheibe speichert
Wärme und gibt sie durch Konvektion, Strahlung und Wärmeleitung zur Nabe ab.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 0.5cm,
    align: center + horizon,
    scale(68%, reflow: true, skizze-scheibe),
    scale(68%, reflow: true, skizze-schnitt),
  ),
  caption: [Die Reibungswärme gelangt über die Kontaktflächen in den Reibring.
    Die Verbindungsarme leiten Wärme zur Nabe.],
)

#pagebreak()

= Geplante Methode und Modellvergleich
Die mechanische Energiebilanz berücksichtigt den Verlust an Lageenergie,
die Änderung der Bewegungsenergie sowie die Verluste durch Luft- und
Rollwiderstand. Daraus folgt in den Bremsphasen die erforderliche Bremsleistung.
Ein Teil davon entfällt auf die Vorderradbremse und gelangt als Wärme in die
Scheibe. Beim freien Beschleunigen steigt die Bewegungsenergie ohne Treten
und ohne Bremsen. Die Rotationsträgheit der Laufräder vernachlässigen wir zunächst.

#table(
  columns: (2.5cm, 1fr),
  stroke: none,
  fill: (_, y) => if calc.odd(y) { grau-hell },
  inset: (x: 6pt, y: 4pt),
  [*0D-Modell*],
  [Eine Temperatur $T(t)$ für die gesamte modellierte Scheibe.
   Energiebilanz: Wärmeeintrag minus Konvektion, Strahlung und
   Wärmeleitung zur Nabe. Ein wirksamer thermischer Leitwert beschreibt die Nabenanbindung.],
  [*Radiales 1D-Modell*],
  [Temperatur $T(r,t)$ in radialen Kontrollvolumina. Der Wärmeeintrag erfolgt im
   Reibring. Die Leitungsquerschnitte der Verbindungsarme bestimmen, wie viel
   Wärme in Richtung Nabe fließt.],
  [*Fairer Vergleich*],
  [Gleiche Gesamtmasse, Oberflächen, Stoffwerte, Bremsleistung und äußere
   Randbedingungen. Wir vergleichen die Spitzenwerte je Kehre, die
   massengemittelte Temperatur und das Einschwingverhalten.],
)

= Einfache Startannahmen zur Diskussion
#text(size: 9pt, table(
  columns: (3cm, 1fr),
  stroke: none,
  fill: (_, y) => if calc.odd(y) { grau-hell },
  inset: (x: 6pt, y: 4pt),
  table.header([*Bereich*], [*Ansatz für die Simulation*]),
  [*Geometrie*],
  [Einteilige Edelstahlscheibe mit 160 mm Durchmesser und 1,8 mm Dicke [1].
   Reibring von 62 bis 80 mm Radius, sechs vereinfachte Verbindungsarme.
   Für Masse und Flächen rechnen wir zunächst ohne Lochungen.],
  [*Material*],
  [Konstant: $c_p = 460$ J/(kg·K), $lambda = 24.9$ W/(m·K) nach [1];
   Dichte als Startwert $rho = 7800$ kg/m³. Keine Verformung oder Änderung
   der Reibung durch Fading.],
  [*Fahrwiderstände*],
  [Luftdichte 1,2 kg/m³, konstante wirksame Stirnfläche $c_w A$ von 0,236 m² [2] und
   Rollwiderstandsbeiwert von 0,004 als Startwerte.],
  [*Wärmeeintrag*],
  [Als Startwerte entfallen 70 % der Bremsleistung auf die Vorderradbremse.
   Davon gehen 90 % in die Scheibe. Der Wärmeeintrag wird im Reibring
   gleichmäßig über Umfang, Breite und Dicke verteilt.],
  [*Anfang / Nabe*],
  [Scheibe anfangs überall 20 °C; Start beim ersten Bremsen mit 60 km/h.
   Nabenanschluss zunächst konstant bei 20 °C als idealisierte Wärmesenke.],
  [*Kühlung*],
  [Konvektion an den freien Flächen nach den Ansätzen aus [1],
   Strahlung mit $epsilon = 0.19$ [1] gegen eine Umgebung mit 20 °C.
   Fahrtwind und Rotation sind in den verwendeten Wärmeübergängen enthalten.],
  [*Gültigkeit*],
  [Die CFD-Stützstellen in [1] reichen von ca. 16 bis 48 km/h und
   50 bis 200 K Übertemperatur. Übertragung auf unsere Geometrie,
   60 km/h und kleinere Übertemperaturen ist zu prüfen.],
))

= Geplante Auswertung und Abstimmung
Wir vergleichen die Temperatur zu gleichen Zeitpunkten aufeinanderfolgender
Zyklen und verfolgen die Spitzenwerte je Kehre. Wiederholt sich der Verlauf
in beiden Modellen innerhalb einer festgelegten Toleranz, kann die Rechnung
vor der zehnten Kehre enden. Im 1D-Modell gilt der Vergleich für das gesamte
radiale Temperaturprofil. Andernfalls werten wir aus, wie sich die Spitzenwerte
bis zur zehnten Kehre entwickeln. Temperaturkurven, radiale Profile und eine
Bilanz der Wärmeabgabe zeigen, wie sich der Wärmeeintrag pro Zyklus auswirkt.
Wir prüfen außerdem den Einfluss der angenommenen Brems- und Wärmeanteile
sowie der Konvektion.

#v(0.5em)
#line(length: 100%, stroke: 0.5pt + gray)
#text(size: 8pt)[
  *[1]* Feier, I.; Redfield, R. (2018): _Thermal/Mechanical Measurement and
  Modeling of Bicycle Disc Brakes._ Proceedings 2(6), 215.
  #link("https://doi.org/10.3390/proceedings2060215")[doi:10.3390/proceedings2060215].
  Modell: Abschn. 2.2; Wärmeübergänge: Tab. 2 und Abschn. 3.
  Literaturkurven dienen zur Plausibilisierung; eine Validierung unseres
  Abfahrtsszenarios erfordert passende Messdaten.
]

#text(size: 8pt)[
  *[2]* Blocken, B.; van Druenen, T.; Toparlar, Y.; Andrianne, T. (2018):
  _Aerodynamic analysis of different cyclist hill descent positions._
  Journal of Wind Engineering and Industrial Aerodynamics 181, 27--45.
  #link("https://doi.org/10.1016/j.jweia.2018.08.010")[doi:10.1016/j.jweia.2018.08.010].
  Referenzwert ($c_W A$, Back horizontal): Abschn. 6, Tab. 1; Methodik: Abschn. 3.
  CFD-Referenzwerte dienen als stationärer Richtwert; reale Abfahrten weichen
  durch Haltungswechsel und kurvenbedingtes Aufrichten davon ab.
]
