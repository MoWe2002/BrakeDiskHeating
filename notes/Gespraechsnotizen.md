# Gesprächsnotizen zur Erwärmung der Rennrad-Bremsscheibe

**Dem Professor war das Drei-Knoten-Modell besonders wichtig.** Am Beispiel der Passabfahrt wollen wir zeigen, wie sich die Wärme in der Bremsscheibe verteilt und wie stark die angenommene Kühlung die berechneten Spitzentemperaturen beeinflusst. Vereinfachungen sind ausdrücklich möglich, solange wir sie physikalisch begründen und ihre Auswirkungen einschätzen können.

## 1. Wärmespeicherung und Wärmeleitung

Im **Ein-Knoten-Modell** hat die gesamte Scheibe zu jedem Zeitpunkt eine gemeinsame Temperatur. Ihre Wärmekapazität ergibt sich aus Masse und spezifischer Wärmekapazität (`C = m · cₚ`). Das Modell eignet sich als einfache Referenz für den Vergleich.

Im **Drei-Knoten-Modell** erhält jeder Bereich eine eigene Wärmekapazität und Temperatur. Aus der Geometrie im [Factsheet](factsheet.pdf) ergibt sich folgende mögliche Aufteilung. Die genaue Wahl der Knoten ist noch offen.

| Knoten | Thermische Funktion |
| --- | --- |
| 1. Reibring | Nimmt beim Bremsen Wärme an den Kontaktflächen mit den Belägen auf. |
| 2. Verbindungsarme | Speichern Wärme und leiten sie vom Reibring zur Nabenaufnahme weiter. |
| 3. Nabenaufnahme | Speichert Wärme und kann einen Teil davon an die Nabe abgeben. |

Für jeden Knoten stellen wir eine Energiebilanz auf. Wärmeleitung koppelt die benachbarten Knoten. Für den Vergleich ist besonders interessant, wie weit die Temperatur des Reibrings beim kurzen, kräftigen Bremsen von der einheitlichen Temperatur des Ein-Knoten-Modells abweicht.

## 2. Stationärer und instationärer Fall

- **Stationär** – Bei konstanter Geschwindigkeit und konstanter Bremsleistung bestimmen wir die Gleichgewichtstemperaturen. Für jeden Knoten gleichen sich zu- und abfließende Wärmeströme aus. Zwischen den Knoten können dabei Temperaturunterschiede bestehen.
- **Instationär** – Für die Passabfahrt aus dem Factsheet verfolgen wir die Temperaturen beim Abbremsen, in der Kehre, beim Beschleunigen und beim Halten der Geschwindigkeit. Steigt die Spitzentemperatur von Kehre zu Kehre weiter an? Wie stark kühlt der Reibring zwischen zwei Bremsungen ab?

Wiederholt sich der Temperaturverlauf von Zyklus zu Zyklus, ist das System **periodisch eingeschwungen**. Innerhalb eines Zyklus ändern sich die Temperaturen weiterhin.

## 3. Wärmeübergang an die Luft

Als ersten Ansatz können wir trotz des benachbarten Laufrads für beide Scheibenseiten dieselbe mittlere Kühlung annehmen. Dabei sind drei räumliche Unterschiede auseinanderzuhalten.

- **Linke und rechte Scheibenseite** – Für die untersuchten Fälle berichten Feier und Redfield, dass sich die konvektiv abgegebenen Leistungen beider Seiten um weniger als 3,5 % unterscheiden. Das stützt die Symmetrieannahme als Ausgangspunkt.
- **Stromaufwärts und stromabwärts** (*upstream* und *downstream*) – Die Luft erwärmt sich beim Überströmen der vorderen Scheibenhälfte. Dadurch kann sich die Kühlung auf der hinteren Hälfte verändern.
- **Innen- und Außenkante** (*inner edge* und *outer edge*) – Das Paper gibt für die beiden Kanten des Reibrings jeweils eigene Wärmeübergangskoeffizienten an.

**Fundstelle im Paper** – [Feier und Redfield (2018), Abschnitt 2.2.2, S. 3–4](literatur/Feier_Redfield_2018_Bicycle_Disc_Brakes.pdf#page=3). Abbildung 2 zeigt die lokale Verteilung des Wärmeübergangs. Tabelle 2 enthält die Koeffizienten für die vier Flächen in Abhängigkeit von Fahrgeschwindigkeit und Temperaturdifferenz zur Luft.

### Vorschlag für die Sensitivitätsanalyse

1. Den mittleren Wärmeübergangskoeffizienten `h(v)` zunächst mit einer Korrelation für die längs überströmte ebene Platte abschätzen. Die Wahl der charakteristischen Länge begründen und die Grenzen der Näherung für die rotierende Scheibe benennen.
2. Bei gleichem Fahrprofil und Wärmeeintrag die Rechnung mit niedrigeren und höheren Werten für `h(v)` sowie mit den flächenspezifischen Ansätzen aus dem Paper wiederholen.
3. Vergleichen, wie sich die Spitzentemperatur des Reibrings, die Abkühlung zwischen den Bremsungen und das Einschwingen verändern. Daraus ableiten, wann ein gemeinsamer Mittelwert ausreicht.

**Bei der Auswertung beachten** – Die höchste im Paper untersuchte Geschwindigkeit beträgt rund 48 km/h. Bei den im Factsheet vorgesehenen 60 km/h würden wir die Korrelation extrapolieren.

## 4. Abschlusspräsentation und Abgabe

- **Maximal 15 Minuten Vortragszeit** einhalten. Als Richtwert etwa 15 Folien für den Vortrag einplanen.
- **Kein separater Bericht.** Die Präsentation um erklärende Folien im Anhang ergänzen, die wir mit abgeben und im Vortrag überspringen. Dort können wir die Knotenbilanzen, Parameterquellen und ergänzende Sensitivitätsanalysen dokumentieren.
- **Lesbaren MATLAB-Code mit abgeben.** Eingangsgrößen und Einheiten kenntlich machen und kurz erklären, wie sich die gezeigten Ergebnisse reproduzieren lassen.
- **Eigene Überlegungen sichtbar machen.** Welche Lösungsansätze haben wir geprüft? Warum haben wir die drei Knoten so gewählt? Welche Vereinfachungen beeinflussen das Ergebnis spürbar? Diese Entscheidungen sollten sich anhand der Ergebnisse nachvollziehen lassen.
