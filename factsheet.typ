// =====================================================================
//  Factsheet – Thermofluiddynamik-Projekt "Bremsscheibe Rennrad"
//  Kompilieren:  typst compile factsheet.typ
// =====================================================================
#import "@preview/cetz:0.4.1"

// ---------- Projektdaten (hier anpassen) ------------------------------
#let titel      = "Erwärmung einer Rennrad-Bremsscheibe bei einer Passabfahrt"
#let untertitel = "Thermische Analyse der Vorderrad-Bremsscheibe – 0D- vs. 1D-Betrachtung"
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
  margin: (top: 3.2cm, bottom: 1.6cm, x: 2cm),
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
#set text(lang: "de", font: "Arial", size: 10pt)
#set par(justify: true, leading: 0.6em)

#show heading.where(level: 1): it => block(above: 1.1em, below: 0.6em)[
  #box(width: 4pt, height: 0.9em, fill: uibk-orange, baseline: 0.1em)
  #h(4pt)
  #text(fill: uibk-blau, size: 12pt, weight: "bold", it.body)
]
#show figure.caption: set text(size: 8.5pt)
#set figure(gap: 0.6em)

#let infobox(titel, body) = block(
  width: 100%, fill: grau-hell, inset: 9pt, radius: 3pt,
  stroke: (left: 3pt + uibk-blau),
)[#text(weight: "bold", fill: uibk-blau, titel) \ #body]

#let platzhalter(body) = text(fill: uibk-orange, style: "italic")[[#body]]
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
  content((0.5 * L, ys.at(3) - 0.35), anchor: "north")[↓ Tal: Abkühlung bei 40 km/h]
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

#let skizze-scheibe = text(size: 7.5pt, cetz.canvas(length: 1cm, {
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
  label(polar(48 * s, 15deg), (2.9, 1.0), [Spider (Stahl)])
  label(polar(24 * s, -10deg), (2.9, 0.15), [Nabenaufnahme \ (6-Loch)])
}))

#let skizze-schnitt = text(size: 7.5pt, cetz.canvas(length: 1.6cm, {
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
  content((0, -0.15), anchor: "north", text(size: 6.5pt, fill: luma(90))[Radachse · Dicke überhöht])
}))

// =====================================================================
//  Inhalt
// =====================================================================
#block(below: 0.9em)[
  #text(size: 18pt, weight: "bold", fill: uibk-blau, hyphenate: false, titel) \
  #v(-0.3em)
  #text(size: 11pt, fill: uibk-blau.lighten(25%), untertitel) \
  #v(0.2em)
  #text(size: 9pt)[*Team:* #team.join(", ") #h(1.5em)]
]

= Motivation
Scheibenbremsen haben sich am Rennrad durchgesetzt. Bei langen Passabfahrten
wird ein großer Teil der potentiellen und kinetischen Energie über die
Vorderradbremse in Wärme umgewandelt. Zu hohe
Temperaturen führen zu Fading der Bremsbeläge, Verfärbung oder Verzug der
Scheibe – im Extremfall zum Ausfall der Bremse.

#infobox("Fragestellung")[
  + Welche Temperatur erreicht die Vorderrad-Bremsscheibe bei einer typischen
    Serpentinenabfahrt, und wann tritt das Maximum auf?
  + Reicht ein konzentriertes Modell (0D) aus,
    oder muss die Temperaturverteilung in radialer Richtung (1D) berücksichtigt
    werden?
]

= Szenario: Abfahrt über eine Passstraße
Ein Fahrer fährt eine Passstraße mit 8 % Gefälle und 10 Kehren hinab. Auf den
Geraden beschleunigt er ungebremst auf 60 km/h und hält diese Geschwindigkeit
mit leichtem Bremsen. Vor jeder Kehre bremst er in 5 s auf 20 km/h ab und
durchfährt die Kehre mit schleifender Bremse. Ein Zyklus dauert rund 50 s.
Nach der letzten Kehre rollt er im Tal mit 40 km/h aus, und die Scheibe kühlt ab.

#figure(
  grid(
    columns: (auto, auto),
    column-gutter: 1.2cm,
    align: center + bottom,
    skizze-pass, skizze-vt,
  ),
  caption: [
    Links: Passstraße in Draufsicht. Rechts: vorgegebenes
    Geschwindigkeitsprofil für zwei Zyklen
    (1 Bremsen, 2 Kehre, 3 Beschleunigen, 4 Gerade). \
    #legende(uibk-orange)[Bremsen] #h(1em)
    #legende(orange-hell)[Schleifbremsen] #h(1em)
    #legende(luma(215))[ungebremst]
  ],
)

#table(
  columns: (auto, 1fr, auto, 1fr),
  stroke: none,
  fill: (_, y) => if calc.odd(y) { grau-hell },
  inset: (x: 6pt, y: 4pt),
  [*Fahrer + Rad*], [88 kg (80 + 8 kg)],
  [*Gefälle*], [8 %],
  [*Laufrad*], [700×28c, $r approx 0,34$ m],
  [*Strecke*], [≈ 6 km, ≈ 480 Hm],
  [*Bremsscheibe vorne*], [160 mm, einteilig Edelstahl],
  [*Dauer*], [≈ 8 min + 5 min Abkühlung],
  [*Haltung*], [Abfahrtsposition, $c_w A approx 0,3 "m"^2$],
  [*Umgebung*], [20 °C, Windstille],
)

= System: Vorderrad-Bremsscheibe
Betrachtet wird die Vorderrad-Bremsscheibe. Sie besteht aus dem Reibring, auf
den die Beläge drücken, dem Spider und der Nabenaufnahme. Die Reibungswärme
entsteht nur im Reibring und muss über die Oberfläche an die Luft oder über den
Spider zur Nabe abgegeben werden.

#figure(
  grid(
    columns: (1.15fr, 1fr),
    align: center + horizon,
    skizze-scheibe, skizze-schnitt,
  ),
  caption: [
    Links: Ansicht der Bremsscheibe mit Bremssattel. Rechts: Schnitt durch
    Scheibe, Beläge und Bremssattel mit den betrachteten Wärmeströmen.
  ],
)

= Physikalische Effekte
#table(
  columns: (auto, 1fr),
  stroke: none,
  fill: (_, y) => if calc.odd(y) { grau-hell },
  inset: (x: 6pt, y: 5pt),
  text(fill: waerme)[*Wärmequelle*],
  [Reibung zwischen Belag und Scheibe. Die Bremsleistung folgt aus der
   Energiebilanz des Fahrers: potentielle und kinetische Energie abzüglich
   Luft- und Rollwiderstand. Aufteilung auf Vorder-/Hinterrad und
   Scheibe/Belag.],
  text(fill: kuehl)[*Wärmesenken*],
  [Erzwungene Konvektion an der Scheibe (Rotation + Fahrtwind, abhängig von
   $v$), Wärmestrahlung, Wärmeleitung über den Spider zur Nabe,
   Wärmeabgabe über Belag und Sattel an die Bremsflüssigkeit.],
  [*Wärmespeicherung*],
  [Wärmekapazität des Reibrings bzw. der gesamten Scheibe.],
  [*Wärmeleitung*],
  [In der Scheibe über die Dicke, in Umfangsrichtung und radial. Welche
   Richtungen relevant sind, wird über Kennzahlen (Biot-, Fourier-Zahl)
   bewertet.],
)

#v(0.6em)
#line(length: 100%, stroke: 0.5pt + gray)
#text(size: 8pt)[
  *Werkzeuge:* MATLAB #h(1.5em)
  *Quellen:* #platzhalter[VDI-Wärmeatlas · Stoffwerte Edelstahl ·
  Messwerte Scheibentemperaturen · $c_w A$ Rennradfahrer]
]
