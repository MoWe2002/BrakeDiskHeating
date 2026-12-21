// =====================================================================
//  Wärmeübergangskoeffizient – Grundlagen, Schwierigkeiten, Lösung im Paper
//  Kompilieren:  typst compile wearmeuebergangs_koeff.typ
// =====================================================================
#import "@preview/cetz:0.4.1"

// ---------- Farben (wie factsheet.typ) --------------------------------
#let uibk-blau   = rgb("#003361")
#let uibk-orange = rgb("#F29100")
#let grau-hell   = rgb("#EEF1F5")
#let stahl       = rgb("#9AA5B1")
#let waerme      = rgb("#C8102E")
#let kuehl       = rgb("#2A7AB8")

// ---------- Layout ----------------------------------------------------
#set document(title: "Wärmeübergangskoeffizient der Bremsscheibe")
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

#let Tu = $T_infinity$
#let Tw = $T_"W"$

// ---------- Abbildung 1: Grenzschicht an der ebenen Platte -----------
#let skizze-grenzschicht = text(size: 9pt, cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let L = 7.0
  let delta(x) = 0.62 * calc.sqrt(x)              // Grenzschichtdicke ~ sqrt(x)

  // Platte
  rect((0, -0.18), (L, 0), fill: stahl, stroke: 0.8pt + luma(60))
  content((L / 2, -0.45), [Wand mit $Tw$])

  // Anströmung
  for y in (0.4, 1.0, 1.6) {
    line((-1.3, y), (-0.35, y), stroke: 1pt + kuehl, mark: (end: ">", fill: kuehl, scale: 0.8))
  }
  content((-0.85, 2.05), [$u_infinity, Tu$])

  // Grenzschichtrand
  let pts = range(0, 71).map(k => (k / 10, delta(k / 10)))
  line(..pts, stroke: (paint: uibk-blau, thickness: 1pt, dash: "dashed"))
  content((L + 0.1, delta(L)), anchor: "west", text(fill: uibk-blau)[Grenzschichtrand])

  // Geschwindigkeitsprofil bei x1
  let x1 = 2.0
  let d1 = delta(x1)
  let prof = range(0, 11).map(k => {
    let eta = k / 10
    (x1 + 0.75 * (1.5 * eta - 0.5 * calc.pow(eta, 3)), eta * d1)
  })
  line((x1, 0), (x1, d1 + 0.35), stroke: 0.5pt + luma(120))
  line(..prof, (x1 + 0.75, d1 + 0.35), stroke: 1.2pt + kuehl)
  content((x1 + 0.4, d1 + 0.65), text(fill: kuehl)[$u(y)$])

  // Temperaturprofil bei x2
  let x2 = 5.0
  let d2 = delta(x2)
  let tprof = range(0, 11).map(k => {
    let eta = k / 10
    (x2 + 0.9 - 0.9 * (1.5 * eta - 0.5 * calc.pow(eta, 3)), eta * d2)
  })
  line((x2, 0), (x2, d2 + 0.35), stroke: 0.5pt + luma(120))
  line(..tprof, (x2, d2 + 0.35), stroke: 1.2pt + waerme)
  content((x2 + 1.25, d2 + 0.4), text(fill: waerme)[$T(y)$])
  // Wärmestrom an der Wand
  line((x2 + 0.45, 0.02), (x2 + 0.45, 0.75), stroke: 1.2pt + waerme,
       mark: (end: ">", fill: waerme, scale: 0.7))
  content((x2 + 0.55, 0.55), anchor: "west", text(fill: waerme)[$dot(q)$])

  // Lauflänge
  line((0, -0.85), (L, -0.85), stroke: 0.6pt, mark: (end: ">", fill: black, scale: 0.6))
  content((L + 0.1, -0.85), anchor: "west")[Lauflänge $x$]
  content((0, -0.85), anchor: "east", padding: 2pt)[Vorderkante]
}))

// ---------- Abbildung 2: Bremsscheibe im Fahrtwind -------------------
#let polar(r, a) = (r * calc.cos(a), r * calc.sin(a))
#let sektor(r1, r2, a1, a2, n: 16) = {
  let aussen = range(n + 1).map(k => polar(r2, a1 + (a2 - a1) * k / n))
  let innen  = range(n + 1).map(k => polar(r1, a2 - (a2 - a1) * k / n))
  aussen + innen
}
#let marke(p, n) = {
  import cetz.draw: *
  circle(p, radius: 0.24, fill: uibk-orange, stroke: 0.8pt + white)
  content(p, text(fill: white, weight: "bold", size: 8.5pt)[#n])
}

#let skizze-scheibe = text(size: 9pt, cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let (ri, ra) = (1.55, 2.0)          // Verhältnis wie 62 / 80 mm

  // Warmer Nachlauf stromab (unter allem anderen)
  line((0.6, ra + 0.05), (5.6, ra + 0.6), (5.6, -ra - 0.6), (0.6, -ra - 0.05), close: true,
       fill: waerme.transparentize(88%), stroke: none)
  content((4.4, ra + 0.15), text(fill: waerme)[warmer Nachlauf])

  // Laufrad: Speichen im Hintergrund
  for k in range(16) {
    line(polar(0.35, k * 22.5deg), polar(4.3, k * 22.5deg), stroke: 0.5pt + luma(195))
  }
  content(polar(4.5, 112deg), text(fill: luma(120))[Speichen des Laufrads])

  // Scheibe: Reibring, Arme, Nabenaufnahme
  for k in range(6) {
    let a = k * 60deg + 30deg
    line(polar(0.45, a), polar(ri + 0.05, a + 15deg), stroke: (paint: stahl, thickness: 5pt, cap: "round"))
  }
  circle((0, 0), radius: ra, fill: stahl, stroke: 0.8pt + luma(60))
  circle((0, 0), radius: ri, fill: white, stroke: 0.8pt + luma(60))
  for k in range(6) {
    let a = k * 60deg + 30deg
    line(polar(0.45, a), polar(ri + 0.05, a + 15deg), stroke: (paint: stahl, thickness: 5pt, cap: "round"))
  }
  circle((0, 0), radius: 0.5, fill: stahl, stroke: 0.8pt + luma(60))
  circle((0, 0), radius: 0.22, fill: white, stroke: 0.6pt + luma(60))

  // Bremssattel hinten unten
  line(..sektor(ri - 0.12, ra + 0.3, -50deg, -20deg), close: true,
       fill: uibk-blau.transparentize(55%), stroke: 1pt + uibk-blau)
  content(polar(ra + 0.95, -42deg), anchor: "north-west")[Bremssattel]

  // Anströmung
  for y in (-1.4, 0, 1.4) {
    line((-4.6, y), (-3.0, y), stroke: 1.2pt + kuehl, mark: (end: ">", fill: kuehl))
  }
  content((-3.8, 2.0), text(fill: kuehl)[Fahrtwind $v$])

  // Drehrichtung (Fahrt nach links -> gegen den Uhrzeigersinn)
  arc((0, 0), start: 20deg, stop: 70deg, radius: ra + 0.35, anchor: "origin",
      stroke: 1pt + black, mark: (end: ">", fill: black))
  content(polar(ra + 0.65, 40deg))[$omega$]

  // Relativgeschwindigkeit der Luft oben und unten
  line((-1.24, ra + 0.75), (1.24, ra + 0.75), stroke: 1.6pt + kuehl, mark: (end: ">", fill: kuehl))
  content((0, ra + 1.15), [$v thin (1 + r\/R)$])
  line((-0.77, -ra - 0.55), (0.77, -ra - 0.55), stroke: 1.6pt + kuehl, mark: (end: ">", fill: kuehl))
  content((0, -ra - 0.95), [$v thin (1 - r\/R)$])

  // Nummern der Schwierigkeiten
  marke((-1.7, ra + 0.75), 1)
  marke((3.4, 1.05), 2)
  marke(polar(ra + 0.4, 180deg), 3)
  marke(polar(3.6, 140deg), 4)
}))

// =====================================================================
//  Inhalt
// =====================================================================
#text(size: 17pt, weight: "bold", fill: uibk-blau)[Der Wärmeübergangskoeffizient]
#v(-0.4em)
#text(fill: luma(90))[Grundlagen · Schwierigkeiten bei der Bremsscheibe · Lösung im Paper · Folgen für unser Projekt]

= Grundlagen

== Definition

Strömt Luft an einer Wand vorbei, die wärmer ist als die Luft, gibt die Wand
Wärme ab. Die Wärmestromdichte $dot(q)$ wird mit dem Ansatz von Newton
beschrieben:
$ dot(q) = h thin (Tw - Tu) quad quad "bzw." quad quad dot(Q) = h thin A thin (Tw - Tu) . $ <eq-newton>

Der *Wärmeübergangskoeffizient* $h$ in W/(m² K) gibt an, welche Wärmeleistung
pro m² Oberfläche und pro Kelvin Temperaturdifferenz abgegeben wird.
@eq-newton sieht einfach aus, weil die gesamte Physik der Strömung in $h$
steckt.

#infobox[$h$ ist keine Stoffeigenschaft][
  Wärmeleitfähigkeit $lambda$ und Wärmekapazität $c_p$ gehören zum Material.
  $h$ dagegen hängt von der *Strömung* ab: von Geschwindigkeit, Geometrie,
  Lauflänge, Stoffwerten der Luft und sogar von der Temperaturdifferenz selbst.
  Dieselbe Scheibe hat bei 20 km/h ein anderes $h$ als bei 60 km/h, und die
  Vorderkante ein anderes als die Hinterkante.
]

== Physikalische Bedeutung: die Grenzschicht

Direkt an der Wand haftet die Luft und steht still. Dort kann Wärme nur durch
*Wärmeleitung* in die Luft gelangen. Weiter außen transportiert die Strömung die
Wärme ab. Dazwischen liegt eine dünne *Grenzschicht*, in der sich
Geschwindigkeit und Temperatur von den Wandwerten auf die Werte der
Anströmung ändern (@abb-grenzschicht).

#figure(skizze-grenzschicht, caption: [Grenzschicht an einer längs überströmten
  Platte. Die Grenzschicht wächst mit der Lauflänge $x$, die Wärme muss an der
  Wand durch eine immer dickere Schicht geleitet werden.]) <abb-grenzschicht>

An der Wand gilt deshalb das Fouriersche Gesetz mit der Wärmeleitfähigkeit der
Luft $lambda_"L"$. Gleichgesetzt mit @eq-newton folgt
$ h = (-lambda_"L" thin (partial T \/ partial y)_"Wand") / (Tw - Tu)
  quad approx quad lambda_"L" / delta_T . $ <eq-grenzschicht>

*$h$ ist umso größer, je dünner die thermische Grenzschicht $delta_T$ ist.*
Daraus folgen drei Regeln, die für die Bremsscheibe wichtig sind:

- *Schnellere Strömung* drückt die Grenzschicht zusammen, $h$ steigt.
- *An einer Vorderkante* beginnt die Grenzschicht neu und ist dünn, dort ist
  $h$ am größten. Stromab wird sie dicker, $h$ sinkt.
- *Vorgewärmte Luft* aus einem stromauf liegenden Bereich verringert das
  Temperaturgefälle an der Wand, die Kühlung stromab wird schlechter.

== Dimensionslose Beschreibung

$h$ wird über Kennzahlen mit einer charakteristischen Länge $L$ bestimmt:
$ "Nu" = (h L) / lambda_"L", quad quad "Re" = (v L) / nu, quad quad "Pr" = nu / a_"L",
  quad quad "Nu" = f("Re", "Pr", "Geometrie") . $ <eq-kennzahlen>

Die Nusselt-Zahl Nu ist das dimensionslose $h$. Die Funktion $f$ ist nur für
einfache Geometrien bekannt. Für die längs überströmte ebene Platte mit
laminarer Grenzschicht ($"Re" < 5 dot 10^5$) gilt für den Mittelwert über die
Länge $L$
$ overline("Nu") = "0,664" thin "Re"^(1\/2) thin "Pr"^(1\/3) . $ <eq-platte>

Daraus folgt $h prop sqrt(v \/ L)$: Doppelte Geschwindigkeit erhöht $h$ nur um
den Faktor 1,4. Zur Einordnung: Für erzwungene Konvektion an Luft liegt $h$
typisch zwischen 25 und 250 W/(m² K), für freie Konvektion zwischen 2 und
25 W/(m² K).

== Lokaler und mittlerer Wert

Weil $h$ sich über die Oberfläche ändert, braucht ein Modell mit einer
Temperatur pro Fläche den *flächengewichteten Mittelwert*
$ overline(h) = 1 / A integral_A h dif A . $ <eq-mittel>

Genau diesen Wert verwendet unser 0D-Modell (`0D_model.typ`, Gl. 6).

= Warum es bei der Bremsscheibe schwierig ist

Für eine rotierende Ringscheibe neben einem Laufrad gibt es keine fertige
Korrelation wie @eq-platte. @abb-scheibe zeigt, warum sich die Strömung nicht auf
einen einfachen Fall zurückführen lässt.

#figure(skizze-scheibe, caption: [Vorderrad-Bremsscheibe von der Seite, Fahrt
  nach links. Die Scheibe dreht sich mit dem Laufrad und wird gleichzeitig vom
  Fahrtwind angeströmt. Die Ziffern verweisen auf die Liste unten.]) <abb-scheibe>

#[
#set enum(numbering: n => box(circle(radius: 0.6em, fill: uibk-orange, stroke: none,
  align(center + horizon, text(fill: white, weight: "bold", size: 8pt)[#n]))),
  body-indent: 0.7em, spacing: 0.9em)

+ *Fahrtwind und Drehung überlagern sich.* Die Luft strömt mit $v$ an. Die
  Scheibe dreht sich mit $omega = v \/ R$ ($R = "0,34"$ m Laufradradius). Ein
  Punkt am Außenrand bewegt sich mit $omega r_"a" approx "0,24" thin v$. Oben
  läuft er dem Wind entgegen, unten mit ihm. Die Luft trifft die Scheibe oben
  also mit etwa $"1,24" thin v$, unten nur mit $"0,76" thin v$. Nach
  @eq-grenzschicht ist $h$ deshalb nicht über den Umfang gleich.
+ *Die Luft wärmt sich auf dem Weg über die Scheibe auf.* Die hintere Hälfte
  wird von Luft überströmt, die schon an der vorderen Hälfte Wärme aufgenommen
  hat. Je heißer die Scheibe, desto stärker der Effekt. Darum hängt $h$ auch von
  der Temperaturdifferenz ab.
+ *Der Ring ist schmal und hat viele Kanten.* Am Innen- und Außenrand beginnen
  Grenzschichten immer wieder neu, dort ist $h$ besonders hoch. Die Strecke,
  die die Luft über die Ringfläche zurücklegt, schwankt je nach Stelle zwischen
  der Ringbreite (18 mm, vorne und hinten) und einer langen Sehne (oben und
  unten). Eine einzige charakteristische Länge $L$ gibt es nicht.
+ *Die Umgebung stört die Strömung.* Speichen, Felge, Gabel und Bremssattel
  verwirbeln die Luft und schatten Teile der Scheibe ab. Die Seite zum Laufrad
  hin wird anders angeströmt als die offene Außenseite.
+ *Alles ändert sich mit der Zeit.* Bei der Passabfahrt wechselt $v$ zwischen
  20 und 60 km/h, und die Scheibentemperatur schwankt um über 100 K. Damit
  ändert sich $h$ ständig.
]

#infobox[Folge für das Modell][
  Ein exakter Wert für $h$ ist ohne Messung oder Strömungssimulation nicht
  erreichbar. Jedes Modell muss mit einem *Näherungswert* arbeiten, dessen
  Unsicherheit die berechneten Temperaturen direkt beeinflusst. Deshalb gehört
  $h$ in die Sensitivitätsanalyse.
]

= Lösung im Paper (Feier und Redfield, 2018)

Die Autoren bestimmen $h$ nicht mit einer Korrelation, sondern mit
*Strömungssimulationen (CFD)* und fassen die Ergebnisse in einer Formel zusammen
(Abschnitt 2.2.2, S. 3–4).

== Vorgehen

#table(
  columns: (2.8cm, 1fr),
  stroke: none,
  fill: (_, y) => if calc.odd(y) { grau-hell },
  inset: (x: 6pt, y: 5pt),
  [*Modell*],
  [Scheibe ohne Arme neben einem Laufrad, beide drehen sich als starre Körper.
   Bewegter Boden, Software STAR-CCM+, rund 10 Mio. Zellen je Rechnung.],
  [*Randbedingung*],
  [Scheibe mit überall gleicher, fester Temperatur. Gerechnet wird, bis sich
   die Strömung eingestellt hat.],
  [*Variationen*],
  [3 Geschwindigkeiten (4,47 / 8,94 / 13,41 m/s, also 16 / 32 / 48 km/h) mal
   4 Temperaturdifferenzen (50 / 100 / 150 / 200 K), zusammen 12 Rechnungen.],
  [*Ergebnis*],
  [Mittlerer Wärmeübergang für jede der vier Flächen: linke und rechte
   Reibfläche, Innen- und Außenrand.],
)

== Ausgleichsfunktion

Durch die 12 Ergebnisse legen die Autoren für jede Fläche ein Polynom
(Gl. 3 im Paper):
$ h(Delta T, v) = k_(00) + k_(10) thin Delta T + k_(01) thin v
  + k_(11) thin Delta T thin v + k_(02) thin v^2 . $ <eq-fit>

Die Koeffizienten stehen in Tab. 2 des Papers und in unserem Code in der
k-Matrix (`src/model_0D.m`, Funktion `waermeuebergang`). Die Wärmeabgabe jeder
Fläche ist dann $dot(Q)_i = h_i A_i Delta T$. Strahlung ist im Paper enthalten,
aber vernachlässigbar.

== Was die Ergebnisse zeigen

- *Ränder kühlen besser:* Innen- und Außenrand haben etwa den doppelten
  Wärmeübergang der Reibflächen. Das bestätigt Punkt 3 aus @abb-scheibe.
- *$h$ sinkt mit $Delta T$:* Von 50 auf 200 K um 12 bis 14 %. Die Autoren
  erklären das mit dem warmen Nachlauf (Punkt 2).
- *Links und rechts ähnlich:* Die abgegebene Leistung beider Seiten weicht
  um weniger als 3,5 % ab, obwohl die Koeffizienten verschieden aussehen.
- *$h$ wächst fast linear mit $v$:* In Tab. 1 steigt der Mittelwert von 4,47 auf
  13,41 m/s um den Faktor 2,7, also etwa wie $v^"0,9"$. Die laminare Platte
  nach @eq-platte ergäbe nur $v^"0,5"$. Die Strömung an der Scheibe verhält
  sich also deutlich anders als an einer ungestörten Platte.

== Grenzen für unser Projekt

#table(
  columns: (3.4cm, 1fr),
  stroke: none,
  fill: (_, y) => if calc.odd(y) { grau-hell },
  inset: (x: 6pt, y: 5pt),
  [*Geschwindigkeit*],
  [Daten bis 48 km/h, wir fahren bis 60 km/h. Das ist eine Extrapolation eines
   Polynoms, das physikalisch nicht begründet ist.],
  [*Geometrie*],
  [Reibring im Paper ab 65 mm Radius mit zwölf Armen, bei uns ab 62 mm mit sechs
   Armen. Laufrad, Gabel und Sattel stimmen nicht mit unserem Rad überein.],
  [*Gleiche Temperatur*],
  [Die CFD-Scheibe hat überall dieselbe Temperatur. Für unser 0D-Modell passt
   das, für ein Modell mit mehreren Knoten nur näherungsweise.],
  [*Validierung*],
  [Der Prüfstand im Paper hatte kein Laufrad, sondern nur einen Windkanal mit
   der Scheibe. Die CFD-Werte selbst wurden nicht direkt gemessen.],
)

= Vergleich mit der Plattenkorrelation

In der Sprechstunde wurde vorgeschlagen, $h(v)$ zuerst mit @eq-platte
abzuschätzen und die Wahl der Länge $L$ zu begründen. Mit Stoffwerten der Luft
bei 350 K ($nu = "20,9" dot 10^(-6)$ m²/s, $lambda_"L" = "0,030"$ W/(m K),
$"Pr" = "0,70"$) ergibt sich:

#figure(
  table(
    columns: (auto, 1fr, 1fr, 1fr),
    align: (left, center, center, center),
    stroke: none,
    fill: (_, y) => if y == 0 { uibk-blau } else if calc.even(y) { grau-hell },
    inset: (x: 6pt, y: 5pt),
    table.header(
      text(fill: white)[*Geschwindigkeit*],
      text(fill: white)[*Platte, $L = 160$ mm* \ (Scheibendurchmesser)],
      text(fill: white)[*Platte, $L = 18$ mm* \ (Ringbreite)],
      text(fill: white)[*Paper* \ (CFD, $Delta T = 100$ K)],
    ),
    [20 km/h], [23], [68], [43],
    [40 km/h], [32], [96], [81],
    [60 km/h], [39], [118], [117#super[\*]],
  ),
  caption: [Mittlerer Wärmeübergang $overline(h)$ in W/(m² K). Alle Fälle
    liegen im laminaren Bereich ($"Re" < "1,3" dot 10^5$).
    #super[\*]Extrapoliert.],
) <tab-vergleich>

*Was die Tabelle zeigt:*
- Die Wahl von $L$ allein ändert $h$ um den Faktor 3. Das ist mehr als jede
  andere Unsicherheit im Modell.
- Die beiden Plattenwerte schließen die CFD-Werte des Papers ein. Sie eignen
  sich deshalb als *untere und obere Grenze* für die Sensitivitätsanalyse.
- Keine der beiden Längen trifft das Paper bei allen Geschwindigkeiten, weil
  die Abhängigkeit von $v$ unterschiedlich ist (siehe 3.3).

#infobox[Vorschlag für das weitere Vorgehen][
  + Paper-Werte als Referenz für $overline(h)(v)$ verwenden, wie im 0D-Modell.
  + Mit den beiden Plattenwerten als untere und obere Grenze rechnen und
    zeigen, wie stark sich Spitzentemperatur, Abkühlung zwischen den Bremsungen
    und Einschwingen ändern.
  + Daraus begründen, ob ein mittleres $overline(h)$ für alle Flächen und
    Knoten reicht oder ob Ränder und Reibflächen getrennt behandelt werden
    müssen.
]

#v(0.6em)
#line(length: 100%, stroke: 0.5pt + gray)
#text(size: 8.5pt)[
  *[1]* Feier, I.; Redfield, R. (2018): _Thermal/Mechanical Measurement and
  Modeling of Bicycle Disc Brakes._ Proceedings 2(6), 215.
  #link("https://doi.org/10.3390/proceedings2060215")[doi:10.3390/proceedings2060215].
  Abschn. 2.2.2, Abb. 2, Tab. 1 und 2.
]
