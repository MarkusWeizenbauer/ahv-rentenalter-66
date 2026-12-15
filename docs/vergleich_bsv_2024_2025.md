# Vergleich: BSV-Code 2024 vs. Basismodell 2025

- **2024:** BSV-Finanzhaushalt vom 16.09.2024, veröffentlicht am 31.10.2024
  (inoffizielle Kopie: [Hullow/AHV-AVS-budget](https://github.com/Hullow/AHV-AVS-budget)).
- **2025:** Basismodell, Stand 30.09.2025, Paket `basismodell_092025` von
  [bsv.admin.ch](https://www.bsv.admin.ch/de/finanzen-ahv), mit Methodenbeschrieb.

## Gleich geblieben

- Grundformel: Ausgaben = β × Anzahl Renten × Durchschnittsrente (als Vielfaches der
  Minimalrente) × Minimalrente, ohne Achsenabschnitt; alle Rentenarten werden zu einer
  «synthetischen» Rente zusammengefasst.
- Renten in der Schweiz aus BFS-Bevölkerung × beobachtete Bezugsquoten, angepasst an das
  Rentenregister.
- Renten im Ausland und Durchschnittsrenten per linearem Trend; die Zahl der
  Stützjahre («Trendpunkte») per Kreuzvalidierung.

## Geändert

| Bereich | 2024 | 2025 |
|---|---|---|
| Aufbau | 4 Skripte | 7 nummerierte Skripte, zentrale Parameterliste `PAR`, Hilfsfunktion `compare_projections()` |
| **Rentenalter / AHV 21** | Kein Parameter. Ganze AHV 21 als fester Kostenvektor aus dem BSV-Modell «Delfin» (Einsparungen bis −0,85 Mrd. 2028) | Rentenalter als Parameter `reftab`; Bezugsquoten verschieben sich mit, auch bei Bruchteilen von Jahren. Kostenvektor enthält nur noch die Ausgleichsmassnahmen (Mehrkosten bis +1,08 Mrd. 2040) |
| Bevölkerung | BFS A-00-2020, nur Referenz | BFS 2025: A, B, C |
| Anpassung an Register | Multiplikativ, Abgleich 2023 | Additiv (2025 als Ausnahme wegen umregistrierter Flüchtlinge), Abgleich 2024 |
| Rentenarten | Mit Ehegatten-Zusatzrente; doppelte Waisenrente zählt 2× | Ohne Zusatzrente; doppelte Waisenrente 1×; Alter bis 99 statt 100 |
| Trendfortschreibung | Niveaus mit Achsenabschnitt | Mittlere Jahresveränderung ab letztem Ist-Wert; Durchschnittsrente begrenzt auf 0 bis 2× Minimalrente |
| Schlussregression | Niveaus 2008–2023 | Jahresveränderungen; Zeitraum (4–6 Jahre) wird mitoptimiert |
| Kreuzvalidierung | Ab 1980, Gesetzesbrüche geglättet, nur Altersrenten, 2–5 Trendpunkte, relativer Fehler | Startjahr per Strukturbruchtest (2005), alle 16 Gruppen, 4–6 Trendpunkte, absoluter Fehler mit Abzinsung |
| 13. AHV-Rente | × 13/12 | × 13/12 minus Spareffekt für im Jahr Verstorbene (Liechtensteiner Modell) |
| Witwen-/Witwerrenten | Externe Reihe nur für Witwer im Ausland | Externe Reihe für alle, je Szenario |
| Unsicherheit | Keine | 50'000 Simulationen, Bänder Hoch/Tief |
| Ausgabe | 1 CSV in Mrd., real | 2 CSV in Mio. (real, nominal), gerundet wie publiziert |

## Ergebnis (Mrd. Franken, real)

| Jahr | 2024 | 2025 |
|---|---:|---:|
| 2030 | 62,9 | 62,8 |
| 2035 | 71,9 | 70,8 |
| 2040 | 76,9 | 74,9 |

Preisbasen nicht ganz identisch; die Richtung ist klar.

## Auffälligkeiten im Code 2025

1. **Spalte `s`** (`5_reference_projection.R` Z. 179, `6_uncertainty_bands.R` Z. 290):
   `select(..., - s)` auf eine nicht vorhandene Spalte. **Bestätigt** durch einen Lauf:
   «Can't select columns that don't exist. Column `s` doesn't exist.» Die CSV-Ausgabe
   wird vorher geschrieben; Bildschirmausgabe bzw. Grafik brechen ab.
2. **Abzinsung in der Kreuzvalidierung** (`4_cross-validation.R`):
   `cumprod(1 / (inf / first(inf) + .02))` multipliziert das *aufgelaufene* Preisniveau
   Jahr für Jahr auf. Laut Methodenbeschrieb (Gl. 2.7) wäre es das Produkt aus
   (1 + Jahresteuerung + 2 %). Bei 1 % Teuerung ergibt das nach 10 Jahren einen Faktor von
   etwa 1,9 statt 1,34. Betrifft nur die Gewichtung bei der Wahl der Trendpunkte.
   (Aus dem Code abgeleitet, nicht durch einen Lauf geprüft.)
3. **Klammer bei der Begrenzung** (`4_cross-validation.R`, Zweig `ch`):
   `pmin(2, pmax(0, last(...)) + cumsum(fit_m))` begrenzt nur den Startwert nach unten,
   nicht die fortgeschriebene Reihe; im Zweig `au` steht die Klammer richtig.
   Praktisch kaum relevant.
