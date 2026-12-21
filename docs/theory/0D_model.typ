// =====================================================================
//  0D-Modell der Bremsscheibe – Annahmen und Herleitung
//  Kompilieren:  typst compile 0D_model.typ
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
#set document(title: "0D-Modell der Bremsscheibe")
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

// ---------- Abkürzungen für Formeln -----------------------------------
#let Tu  = $T_infinity$                // Umgebungstemperatur
#let QR  = $dot(Q)_"R"$                // Reibungswärme in die Scheibe
#let QK  = $dot(Q)_"K"$                // Konvektiv abgegebene Wärme
#let qR  = $dot(q)_"R"$                // Reibungswärmestromdichte
#let hm  = $overline(h)$               // mittlerer Wärmeübergangskoeffizient

// ---------- Skizze: Systemgrenze --------------------------------------
#let skizze = text(size: 9pt, cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let pfeil(p, q, farbe) = line(p, q, stroke: 1.2pt + farbe,
    mark: (end: ">", fill: farbe, scale: 0.8))
  let mass(p, q) = line(p, q, stroke: 0.6pt, mark: (start: ">", end: ">", fill: black, scale: 0.6))

  // (a) Ansicht des Reibrings mit Schnittlinie
  let (ri, ra) = (1.24, 1.6)               // maßstäblich zu 62 / 80 mm
  circle((0, 0), radius: ra, fill: stahl, stroke: 0.8pt + luma(60))
  circle((0, 0), radius: ri, fill: white, stroke: 0.8pt + luma(60))
  mass((0, 0), (ri * calc.cos(130deg), ri * calc.sin(130deg)))
  content((-0.62, 0.3), $r_"i"$)
  mass((0, 0), (ra * calc.cos(230deg), ra * calc.sin(230deg)))
  content((-0.3, -0.75), $r_"a"$)
  circle((0, 0), radius: 0.04, fill: black)
  line((ri - 0.2, 0), (ra + 0.25, 0), stroke: 1.6pt + uibk-orange)
  content((ra + 0.3, 0), anchor: "west", text(fill: uibk-orange.darken(15%))[Schnitt])
  content((0, -2.5))[(a) Ansicht des Reibrings]

  // (b), (c) Schnittfläche: Radius waagrecht, Dicke senkrecht (überhöht)
  let (b, h) = (3.4, 0.8)
  let schnitt(x0) = {
    rect((x0, -h / 2), (x0 + b, h / 2), fill: stahl, stroke: 0.8pt + luma(60))
    rect((x0 - 0.12, -h / 2 - 0.12), (x0 + b + 0.12, h / 2 + 0.12),
         stroke: (paint: uibk-blau, thickness: 1pt, dash: "dashed"))
    content((x0 + b / 2, 0), $T(t)$)
    content((x0 + 0.08, -1.65), $r_"i"$)
    content((x0 + b - 0.08, -1.65), $r_"a"$)
  }
  let xs = range(6).map(k => 0.2 + k * 0.6)   // Pfeile über die ganze Ringbreite

  let xb = 3.7
  schnitt(xb)
  for x in xs { for sg in (1, -1) {
    pfeil((xb + x, sg * (h / 2 + 0.85)), (xb + x, sg * (h / 2 + 0.03)), waerme)
  } }
  mass((xb + 0.35, -h / 2), (xb + 0.35, h / 2))
  content((xb + 0.58, 0), $d$)
  content((xb + b / 2, 1.6), text(fill: waerme)[Reibungswärme $QR$])
  content((xb + b / 2, -2.5))[(b) Wärmeeintrag]

  let xc = 9.1
  schnitt(xc)
  for x in xs { for sg in (1, -1) {
    pfeil((xc + x, sg * (h / 2 + 0.03)), (xc + x, sg * (h / 2 + 0.85)), kuehl)
  } }
  pfeil((xc - 0.03, 0), (xc - 0.85, 0), kuehl)
  pfeil((xc + b + 0.03, 0), (xc + b + 0.85, 0), kuehl)
  content((xc + b / 2, 1.6), text(fill: kuehl)[Konvektion $QK$])
  content((xc + b / 2, -2.5))[(c) Wärmeabgabe]
}))

// =====================================================================
//  Inhalt
// =====================================================================
#text(size: 17pt, weight: "bold", fill: uibk-blau)[0D-Modell der Bremsscheibe]
#v(-0.4em)
#text(fill: luma(90))[Annahmen und Herleitung der Modellgleichung · Stufe 1 (einfachstes Modell)]

= Systemgrenze

Betrachtet wird nur der *Reibring* der Vorderrad-Bremsscheibe, idealisiert als
voller Kreisring mit Innenradius $r_"i"$, Außenradius $r_"a"$ und Dicke $d$.
Verbindungsarme, Nabe, Beläge und Bremssattel liegen außerhalb des Systems.

#figure(skizze, caption: [Reibring und Systemgrenze (gestrichelt). (b) und (c) zeigen
  dieselbe Schnittfläche, die Dicke ist überhöht gezeichnet.]) <abb-system>

@abb-system (b) und (c) sind nur zur besseren Lesbarkeit getrennt. Reibung und
Konvektion wirken auf *denselben* beiden Reibflächen, jeweils über die ganze
Ringbreite. An den beiden Rändern tritt nur Konvektion auf. Zu jedem Zeitpunkt
reibt der Belag zwar nur auf einem kleinen Teil des Umfangs. Über eine Umdrehung
gemittelt erhält aber jede Stelle der Reibflächen Reibungswärme und wird gekühlt.

Die Masse des Reibrings und seine wärmeabgebende Oberfläche sind
$ m = rho thin pi (r_"a"^2 - r_"i"^2) thin d, quad quad
  A = underbrace(2 pi (r_"a"^2 - r_"i"^2), "zwei Reibflächen")
    + underbrace(2 pi (r_"a" + r_"i") thin d, "Innen- und Außenrand") . $ <eq-geometrie>

$A$ ist also die gesamte Außenfläche des Rings und nicht die Schnittfläche aus
@abb-system.

= Annahmen <sec-annahmen>

*Temperaturfeld*
#set enum(numbering: n => [*A#n*], indent: 0.3em, body-indent: 0.8em, spacing: 0.75em)
+ *Dicke:* Die Scheibe ist so dünn, dass Temperaturunterschiede über die Dicke
  vernachlässigbar sind.
+ *Umfang:* Eine Umdrehung dauert viel kürzer als die Erwärmung und Abkühlung
  der Scheibe. Der örtlich am Belag wirkende Wärmeeintrag wird daher über den
  Umfang gemittelt, die Temperatur hängt nicht vom Winkel ab.
+ *Radius:* Die Temperatur ist über die Breite des Reibrings konstant.

Aus A1 bis A3 folgt $T(r, phi, z, t) approx T(t)$.

*Wärmeströme*
#set enum(start: 4)
+ *Wärmeeintrag:* Einzige Wärmequelle ist die Reibung beim Bremsen. Ein
  fester Anteil der Bremsleistung wird als Wärme in den Reibring eingetragen.
+ *Konvektion:* Die Scheibe gibt Wärme durch erzwungene Konvektion an die
  Umgebungsluft mit konstanter Temperatur $Tu$ ab. Es ist windstill, die
  Anströmgeschwindigkeit entspricht also der Fahrgeschwindigkeit $v(t)$. Der
  Wärmeübergang wird durch einen über die Oberfläche gemittelten Koeffizienten
  $hm(v)$ beschrieben, dessen schwache Abhängigkeit von der Temperaturdifferenz
  vernachlässigt wird. Die Abdeckung durch die Beläge wird vernachlässigt.
+ *Keine Wärmeleitung zur Nabe:* Die Verbindungsarme werden nicht berücksichtigt.
+ *Keine Wärmeleitung in den Bremssattel:* Über die Aufteilung der
  Reibungswärme in A4 hinaus wird keine Wärme mit Belägen und Sattel
  ausgetauscht.
+ *Keine Strahlung:* Die Wärmestrahlung wird gegenüber der Konvektion
  vernachlässigt.

*Geometrie und Stoffwerte*
#set enum(start: 9)
+ *Keine Löcher:* Der Reibring wird als Vollmaterial ohne Lochung betrachtet.
+ *Konstante Stoffwerte:* $rho$, $c_p$ und $lambda$ hängen nicht von der
  Temperatur ab. Verschleiß wird vernachlässigt.

= Herleitung

== Ausgangspunkt: Wärmeleitungsgleichung

In einem scheibenfesten (mitrotierenden) Koordinatensystem gilt mit A10 für das
Temperaturfeld $T(bold(x), t)$ im Reibring
$ rho c_p (partial T) / (partial t) = nabla dot (lambda nabla T) . $ <eq-wlg>

Einen Quellterm im Volumen gibt es nicht, weil die Reibungswärme an der
Oberfläche entsteht. Sie tritt deshalb in der *Randbedingung* auf. Mit der nach
außen gerichteten Normalen $bold(n)$ lautet die Energiebilanz an der Oberfläche
$ underbrace(lambda nabla T dot bold(n), "in die Scheibe geleitet")
  = underbrace(qR, "Reibung")
  - underbrace(h thin (T - Tu), "Konvektion") . $ <eq-rb>

Dabei ist $qR$ die nach A2 über den Umfang gemittelte Wärmestromdichte. Sie ist
nur auf den beiden Reibflächen von null verschieden.

== Integration über das Scheibenvolumen

@eq-wlg wird über das Volumen $V$ integriert. Der Gaußsche Integralsatz
wandelt die rechte Seite in ein Integral über die Oberfläche $A$ um:
$ integral_V rho c_p (partial T) / (partial t) dif V
  = integral_V nabla dot (lambda nabla T) dif V
  = integral.cont_A lambda nabla T dot bold(n) dif A . $ <eq-gauss>

Einsetzen der Randbedingung @eq-rb ergibt
$ integral_V rho c_p (partial T) / (partial t) dif V
  = integral.cont_A qR dif A - integral.cont_A h thin (T - Tu) dif A . $ <eq-integral>

Bis hierher wurde noch keine einheitliche Temperatur vorausgesetzt.

== Einheitliche Temperatur einsetzen

Mit $T(bold(x), t) approx T(t)$ (A1 bis A3) lassen sich die drei Integrale
direkt auswerten:
$ integral_V rho c_p (partial T) / (partial t) dif V &= rho V c_p (dif T) / (dif t)
    = m c_p (dif T) / (dif t) && quad "Speicherung" \
  integral.cont_A qR dif A &= QR && quad "Wärmeeintrag" \
  integral.cont_A h thin (T - Tu) dif A &= hm A thin (T - Tu) = QK
    && quad "Wärmeabgabe" $ <eq-terme>

mit dem Flächenmittel $hm = 1/A integral.cont_A h dif A$.

*Reihenfolge beachten:* Setzt man $T = T(t)$ schon in @eq-wlg ein, wird
$nabla T = 0$ und damit $dif T \/ dif t = 0$. Die Wärmeströme über den Rand
gingen verloren. Deshalb wird zuerst integriert und erst danach vereinfacht.

== Wärmeeintrag durch die Bremsleistung

Mit der gesamten Bremsleistung $P_"B" (t)$ des Fahrrads, dem Anteil $k_"V"$ der
Vorderradbremse und dem Anteil $k_"S"$ der Reibungswärme, der in die Scheibe
statt in die Beläge geht (A4), gilt
$ QR (t) = k_"S" thin k_"V" thin P_"B" (t) . $ <eq-eintrag>

Verwendet werden die Werte aus dem Factsheet, $k_"V" = "0,7"$ und $k_"S" = "0,9"$.

= Ergebnis: 0D-Modell

#block(width: 100%, fill: grau-hell, inset: 10pt, radius: 3pt,
       stroke: (left: 3pt + uibk-orange), breakable: false)[
  $ m c_p (dif T) / (dif t) = k_"S" thin k_"V" thin P_"B" (t)
    - hm (v(t)) thin A thin (T(t) - Tu), quad quad T(0) = T_0 $ <eq-0d>
]

Aus der partiellen Differentialgleichung @eq-wlg ist eine gewöhnliche
Differentialgleichung erster Ordnung in der Zeit geworden. Sie entspricht dem
ersten Hauptsatz für den Reibring, $dif U \/ dif t = QR - QK$. Auch das Modell
in [1] (dort Gl. 1 und 2) hat diese Form, enthält aber zusätzlich die
Wärmeabgabe über Arme und Beläge.

*Grenzfall zur Kontrolle:* Für konstante Werte von $QR$ und $hm$ ist die Lösung
$ T(t) = T_"end" + (T_0 - T_"end") thin e^(-t \/ tau),
  quad quad T_"end" = Tu + QR / (hm A), quad quad tau = (m c_p) / (hm A) . $ <eq-loesung>
Damit lässt sich später die numerische Lösung in MATLAB überprüfen.

= Prüfung der Annahmen

Überschlag mit den Werten aus dem Factsheet: $r_"i" = 62$ mm, $r_"a" = 80$ mm,
$d = "1,8"$ mm, $rho = 7800$ kg/m³, $c_p = 460$ J/(kg K),
$lambda = "24,9"$ W/(m K). Daraus folgen $m approx "0,113"$ kg,
$m c_p approx 52$ J/K, $A approx "0,0177"$ m² und die Temperaturleitfähigkeit
$a = lambda \/ (rho c_p) approx "6,9" dot 10^(-6)$ m²/s. Der Wärmeübergang
$hm$ stammt aus den Ausgleichsfunktionen in [1] (Gl. 3, Tab. 2) für
$T - Tu = 100$ K: etwa 43 W/(m² K) bei 20 km/h und 117 W/(m² K) bei 60 km/h.
Damit ist $tau approx 68$ s bzw. $25$ s.

#table(
  columns: (2.7cm, 1fr, 1.15fr),
  stroke: none,
  fill: (_, y) => if y == 0 { uibk-blau } else if calc.even(y) { grau-hell },
  inset: (x: 6pt, y: 5pt),
  table.header(
    text(fill: white)[*Annahme*], text(fill: white)[*Kennwert*], text(fill: white)[*Bewertung*],
  ),
  [A1 Dicke],
  [$"Bi" = hm thin d \/ (2 lambda) approx "0,004"$ \
   $t_d = (d\/2)^2 \/ a approx "0,1"$ s],
  [Gut erfüllt: $"Bi" << "0,1"$, und der Ausgleich über die Dicke ist viel
   schneller als die Bremsung (5 s).],
  [A2 Umfang],
  [Umdrehung: 0,13 s bei 60 km/h, \ 0,38 s bei 20 km/h],
  [Gut erfüllt: viel kürzer als Bremsdauer und $tau$.],
  [A3 Radius],
  [$t_r = (r_"a" - r_"i")^2 \/ a approx 47$ s],
  [*Nicht durch Wärmeleitung begründbar*, denn $t_r$ ist größer als die
   Bremsdauer. Vertretbar, weil der Belag die ganze Ringbreite bestreicht und
   sie annähernd gleichmäßig erwärmt.],
  [A6 Nabe],
  [In [1] sind die Arme der zweitgrößte Kühlpfad.],
  [Grobe Vereinfachung: Das Modell überschätzt die Temperatur eher.],
  [A8 Strahlung],
  [$h_"Str" approx 3$ W/(m² K) bei 220 °C \ und $epsilon = "0,19"$],
  [Erfüllt: rund 3 % der Konvektion bei 60 km/h, rund 7 % bei 20 km/h.],
)

Der Wert für 60 km/h (16,7 m/s) ist extrapoliert, denn die CFD-Daten in [1]
reichen nur bis 13,4 m/s.

#v(0.6em)
#line(length: 100%, stroke: 0.5pt + gray)
#text(size: 8.5pt)[
  *[1]* Feier, I.; Redfield, R. (2018): _Thermal/Mechanical Measurement and
  Modeling of Bicycle Disc Brakes._ Proceedings 2(6), 215.
  #link("https://doi.org/10.3390/proceedings2060215")[doi:10.3390/proceedings2060215].
]
