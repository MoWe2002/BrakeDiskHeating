// =====================================================================
//  Zeitskalen – Begründung der Knotenwahl (Inhalt für die Folie)
//  Kompilieren:  typst compile zeitskalen.typ
// =====================================================================
#import "@preview/cetz:0.4.1"

// ---------- Farben (wie factsheet.typ) --------------------------------
#let uibk-blau   = rgb("#003361")
#let uibk-orange = rgb("#F29100")
#let grau-hell   = rgb("#EEF1F5")
#let waerme      = rgb("#C8102E")
#let kuehl       = rgb("#2A7AB8")

// ---------- Layout ----------------------------------------------------
#set document(title: "Zeitskalen der Bremsscheibe")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2cm), numbering: "1")
#set text(lang: "de", font: "Arial", size: 10pt)
#set par(justify: true, leading: 0.6em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)", supplement: [Gl.])
#set figure(gap: 0.8em)
#show figure.caption: set text(size: 9pt)
#show table.cell: set par(justify: false)
#show heading: set text(fill: uibk-blau)
#show heading.where(level: 1): set block(above: 1.5em, below: 0.8em)
#show heading.where(level: 2): set block(above: 1.2em, below: 0.7em)

#let infobox(titel, body) = block(
  width: 100%, fill: grau-hell, inset: 9pt, radius: 3pt,
  stroke: (left: 3pt + uibk-orange), breakable: false,
)[#text(weight: "bold", fill: uibk-blau, titel) \ #body]

// ---------- Abbildung: Zeitskalen auf logarithmischer Achse -----------
#let skizze-zeitskalen = text(size: 8.5pt, cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let s = 1.9                                       // cm pro Dekade
  let X(t) = (calc.log(t, base: 10) + 2) * s        // 0,01 s ... 10^4 s
  let xe = X(10000)
  let dy = 0.75
  let ytop = 4 * dy + 0.5

  // Abkühlzeitkonstante tau als Band
  rect((X(25), -0.1), (X(68), ytop), fill: grau-hell, stroke: none)
  content(((X(25) + X(68)) / 2, -0.95), text(fill: luma(70))[Abkühlung $tau$])

  // Bezugszeiten als gestrichelte Linien
  for (t, txt, h) in ((5, [Bremsung 5 s], 0.3), (52, [Zyklus 52 s], 0.75),
                      (519, [Abfahrt 519 s], 0.3)) {
    line((X(t), -0.1), (X(t), ytop + h - 0.1),
         stroke: (paint: luma(110), thickness: 0.6pt, dash: "dashed"))
    content((X(t), ytop + h), anchor: "south", text(fill: luma(60), txt))
  }

  // Zeitachse
  line((0, -0.1), (xe + 0.3, -0.1), stroke: 0.7pt, mark: (end: ">", fill: black, scale: 0.6))
  for (k, lab) in ((-2, [0,01]), (-1, [0,1]), (0, [1]), (1, [10]), (2, [100]),
                   (3, [1000]), (4, [10#super[4]])) {
    let x = (k + 2) * s
    line((x, -0.1), (x, -0.2), stroke: 0.6pt)
    content((x, -0.28), anchor: "north", lab)
  }
  content((xe + 0.3, -0.95), anchor: "east")[Zeit in s (logarithmisch)]

  // Zeilen: Name, von, bis, Farbe, Wertbeschriftung
  let zeilen = (
    ([Dicke, Wärmeleitung], 0.12, 0.12, kuehl, [0,12 s]),
    ([Umfang, Drehung], 0.13, 0.38, kuehl, [0,13 … 0,38 s]),
    ([Reibringbreite, Wärmeleitung], 47, 47, uibk-orange, [47 s]),
    ([Arme, Wärmeleitung], 170, 230, waerme, [170 … 230 s]),
    ([Umfang, nur Wärmeleitung], 7200, 7200, luma(150), [2 h]),
  )
  for (i, (name, t1, t2, farbe, wert)) in zeilen.enumerate() {
    let y = (4 - i) * dy + 0.3
    line((0, y), (xe, y), stroke: 0.3pt + luma(225))
    content((-0.2, y), anchor: "east", name)
    if t1 == t2 {
      circle((X(t1), y), radius: 0.13, fill: farbe, stroke: 1.2pt + white)
    } else {
      line((X(t1), y), (X(t2), y), stroke: (paint: farbe, thickness: 6pt, cap: "round"))
    }
    content((X(t2) + 0.25, y), anchor: "west", wert)
  }
}))

#let legende(farbe, body) = box[#box(width: 0.8em, height: 0.8em, radius: 0.4em,
  fill: farbe, baseline: 0.1em) #h(2pt) #body]

// =====================================================================
//  Inhalt
// =====================================================================
#text(size: 17pt, weight: "bold", fill: uibk-blau)[Zeitskalen der Bremsscheibe]
#v(-0.4em)
#text(fill: luma(90))[Begründung der Knotenwahl · Inhalt für die Folie
  „Warum haben wir die Knoten so gewählt?“]

= Idee

Ein Knotenmodell nimmt an, dass die Temperatur innerhalb eines Knotens
gleichmäßig ist. Das ist erlaubt, wenn sich Temperaturunterschiede in einer
Richtung *viel schneller ausgleichen*, als sich die Scheibe insgesamt erwärmt
oder abkühlt. Man vergleicht deshalb für jede Raumrichtung eine
*Ausgleichszeit* mit den Zeiten, auf denen sich der Wärmeeintrag und die
Kühlung ändern:

- Ausgleichszeit $<<$ Anregung: In dieser Richtung bleibt die Temperatur
  gleichmäßig, es braucht *keinen eigenen Knoten*.
- Ausgleichszeit $approx$ oder $>$ Anregung: Es entstehen
  Temperaturunterschiede, die Richtung braucht *eigene Knoten*.

Für Wärmeleitung über eine Länge $L$ ist die Ausgleichszeit
$ t approx L^2 / a quad "mit" quad a = lambda / (rho c_p)
  = "24,9" / (7800 dot 460) "m²/s" approx "6,9" dot 10^(-6) "m²/s" . $ <eq-leitung>
Das entspricht einer Fourier-Zahl $"Fo" = a t \/ L^2 approx 1$.

== Bezugszeiten

#table(
  columns: (5cm, 3.2cm, 1fr),
  stroke: none,
  fill: (_, y) => if y == 0 { uibk-blau } else if calc.even(y) { grau-hell },
  inset: (x: 6pt, y: 5pt),
  table.header(text(fill: white)[*Vorgang*], text(fill: white)[*Zeit*],
               text(fill: white)[*Herkunft*]),
  [Bremsung (Phase 1)], [5 s], [Factsheet],
  [Ein Zyklus (eine Kehre)], [52 s], [`fahrprofil.m`],
  [Ganze Abfahrt (10 Kehren)], [519 s], [`fahrprofil.m`],
  [Abkühlzeitkonstante $tau = m c_p \/ (h A)$], [25 s (60 km/h) \ 68 s (20 km/h)],
  [0D-Modell, $h$ aus dem Paper bei $Delta T = 100$ K],
)

= Die Richtungen im Einzelnen

== Dicke

Die Scheibe wird von beiden Seiten geheizt und gekühlt. Maßgeblich ist deshalb
die halbe Dicke:
$ t_d = (d\/2)^2 / a = ("0,9" "mm")^2 / a approx "0,12" "s" . $
Auch die Biot-Zahl $"Bi" = h thin (d\/2) \/ lambda approx "0,004"$ ist sehr
klein. Über die Dicke ist die Temperatur gleichmäßig.

== Umfang (Winkel)

Über den Umfang gleicht *nicht die Wärmeleitung* die Temperatur aus. Sie
bräuchte für den halben Umfang $(pi r_m)^2 \/ a approx 7200$ s, also zwei
Stunden. Es ist die *Drehung*: Der Belag erwärmt nacheinander jede Stelle des
Rings. Eine Umdrehung dauert
$ t_U = (2 pi R) / v = "0,13" "s" " (60 km/h)" quad "bis" quad "0,38" "s" " (20 km/h)" , $
mit dem Laufradradius $R = "0,34"$ m.

Die Ungleichmäßigkeit über den Winkel ist die Wärme, die in einer Umdrehung
eingebracht wird. Sie entspricht dem Temperaturunterschied zwischen der Stelle
direkt hinter dem Belag und der Stelle direkt davor:
$ Delta T_U approx (k_S k_V P_B t_U) / (m c_p)
  = (k_S k_V F_B dot 2 pi R) / (m c_p) . $ <eq-umdrehung>

Weil $P_B = F_B v$ gilt, hängt $Delta T_U$ nicht von der Geschwindigkeit ab,
sondern nur von der Bremskraft: Die Energie pro Radumdrehung ist Kraft mal
Abrollweg (2,14 m). Die größte Bremskraft im Szenario tritt am Ende der
Bremsung auf, $F_B approx 255$ N. Damit ist
$ Delta T_U approx ("0,63" dot 255 "N" dot "2,14" "m") / (52 "J/K") approx "6,6" "K" . $
Eine ganze Bremsung erwärmt die Scheibe um rund 156 K. Die Ungleichmäßigkeit
über den Winkel beträgt also nur rund 4 % davon.

#infobox[Blitztemperatur unter dem Belag][
  Unmittelbar unter dem Belag ist die Oberfläche kurz heißer. Ein Punkt
  liegt pro Umdrehung nur 7 bis 21 ms unter dem Belag (20°-Bogen). In dieser
  Zeit dringt die Wärme nur $sqrt(a t) approx "0,2" … "0,4"$ mm tief ein, also
  weniger als die halbe Dicke. Nach dem Modell für einen halbunendlichen Körper
  wird die Oberfläche dabei um rund 20 bis 25 K wärmer als der Rest. Nach etwa
  $t_d approx "0,1"$ s hat sich das über die Dicke ausgeglichen. Für Belag und
  Fading ist diese Spitze wichtig, für die Scheibentemperatur in unserer
  Fragestellung nicht.
]

== Radius im Reibring

$ t_r = (r_a - r_i)^2 / a = (18 "mm")^2 / a approx 47 "s" . $
Diese Zeit ist so lang wie ein Zyklus und länger als die Bremsung. Über
Wärmeleitung lässt sich eine gleichmäßige Temperatur in radialer Richtung also
*nicht* begründen. Trotzdem entstehen vermutlich nur kleine Unterschiede, denn
der Belag bestreicht die ganze Ringbreite und heizt sie gleichmäßig.
Unterschiede kommen nur von den Rändern, die besser gekühlt werden, und vom
Innenrand, an dem die Arme Wärme abziehen. Ob ein Knoten für den Reibring
reicht, prüft das feine Referenzmodell M3.

== Radius über die Arme

Die Arme sind rund 34 mm (radialer Abstand Nabenaufnahme bis Reibring) bis
40 mm (Armlänge im Paper) lang:
$ t_"Arm" = L_"Arm"^2 / a approx 170 thin … thin 230 "s" . $
Das ist viel länger als eine Bremsung und mehrere Zyklen lang. Während einer
Kehre erreicht deshalb kaum Wärme die Nabe. Über die ganze Abfahrt (519 s)
fließt aber spürbar Wärme ab. Die Arme bremsen den Wärmefluss, sie bilden einen
*thermischen Widerstand mit eigener Speicherfähigkeit*. Reibring, Arme und
Nabenaufnahme brauchen deshalb je einen eigenen Knoten.

= Zusammenfassung für die Folie

#figure(skizze-zeitskalen, caption: [Ausgleichszeiten der Raumrichtungen im
  Vergleich zu Bremsung, Zyklus, Abfahrt und Abkühlzeitkonstante $tau$ (graues
  Band). \
  #legende(kuehl)[viel schneller, gleichmäßig]
  #h(0.6em) #legende(uibk-orange)[vergleichbar, prüfen]
  #h(0.6em) #legende(waerme)[langsamer, eigener Knoten]
  #h(0.6em) #legende(luma(150))[nicht maßgeblich]]) <abb-zeitskalen>

#table(
  columns: (2.6cm, 3.1cm, 2.9cm, 1fr),
  stroke: none,
  fill: (_, y) => if y == 0 { uibk-blau } else if calc.even(y) { grau-hell },
  inset: (x: 6pt, y: 5pt),
  table.header(
    text(fill: white)[*Richtung*], text(fill: white)[*Ausgleichszeit*],
    text(fill: white)[*Wert*], text(fill: white)[*Folge*],
  ),
  [Dicke], [$(d\/2)^2 \/ a$], [0,12 s], [gleichmäßig, kein Knoten],
  [Winkel], [$2 pi R \/ v$ (Drehung)], [0,13 … 0,38 s],
  [gleichmäßig, kein Knoten ($Delta T_U <= "6,6"$ K)],
  [Reibringbreite], [$(r_a - r_i)^2 \/ a$], [47 s],
  [ein Knoten, mit M3 prüfen],
  [Arme], [$L_"Arm"^2 \/ a$], [170 … 230 s],
  [*eigene Knoten: Reibring, Arme, Nabenaufnahme*],
)

#v(0.4em)
#infobox[Kernaussage der Folie][
  Dicke und Winkel gleichen sich viel schneller aus, als die Scheibe sich
  erwärmt und abkühlt. Nur in radialer Richtung, vor allem über die Arme, ist
  der Ausgleich so langsam wie das Bremsen und Abkühlen selbst. *Deshalb liegen
  die Knoten radial hintereinander: Reibring, Arme, Nabenaufnahme.*
]

#v(0.4em)
#text(size: 9pt, fill: luma(70))[
  Alle Werte sind Abschätzungen mit den Nennparametern aus `src/params.m` und
  dem Fahrprofil aus `src/fahrprofil.m` ($k_S k_V = "0,63"$, $m c_p = 52$ J/K).
  Die Armlänge ist noch nicht gemessen (siehe Projektplanung, offene Punkte).
]
