# OpenAHV im Vergleich mit den Modellen des BSV

Stand 15.12.2026. Verglichen werden vier Modelle bzw. Stände:

| Kürzel | Modell | Stand | Quelle |
|---|---|---|---|
| **OpenAHV** | [openahv/ahv-modell](https://github.com/openahv/ahv-modell), Version 1.0.0 (Commit `34428fa`) | Daten BSV 07/2026 | eigener Lauf |
| **BSV 2025** | BSV-Basismodell der AHV-Ausgaben | 09/2025 | eigener Lauf mit dem [Code des BSV](https://www.bsv.admin.ch/de/finanzen-ahv) |
| **BSV 2024** | BSV-Code des Finanzhaushalts | 09/2024 | eigener Lauf, Kopie [Hullow/AHV-AVS-budget](https://github.com/Hullow/AHV-AVS-budget) |
| **ATLAS 2026** | BSV-Finanzperspektiven 2026 (Modell ATLAS, Code nicht veröffentlicht) | 07/2026 | Tabellen des BSV vom 02.07.2026 |

Alle eigenen Läufe reproduzieren die jeweils publizierten Zahlen ihres Modells (BSV 2025 und BSV 2024 exakt;
OpenAHV mit den Zahlen aus seinem Repository).

![Vergleich](../results/vergleich_openahv_bsv.png)

## 1. Was die Modelle abdecken

| | OpenAHV | BSV 2025 | BSV 2024 | ATLAS 2026 |
|---|---|---|---|---|
| Ausgaben | ja | ja | ja | ja |
| **Einnahmen** (Lohnbeiträge, MWST, Bund) | **ja** | nein | nein | ja |
| Umlageergebnis, Fonds | ja | nein | nein | ja |
| Horizont | **2130** | 2040 | 2040 | 2040 |
| Demografie | eigenes Modul (Geburten, Sterblichkeit, Migration), abgeglichen mit BFS | BFS-Szenarien übernommen | BFS A-00-2020 übernommen | BFS-Szenarien |
| Renten | Rentenformel je Jahrgang (Skala, Minimal-/Maximalrente, Plafonierung) | Trend der Durchschnittsrente × Bestand | wie BSV 2025, einfacher | detailliert |
| **Rentenalter** | Regler je Geschlecht, mit Zeitpfad, wirkt auf Renten **und** Erwerb | Parameter `reftab`, wirkt nur auf Renten in der Schweiz | kein Parameter | – |
| **Beitragssatz, MWST** | Regler (`contribution_rate_*`, `vat_*`) | – | – | – |
| Code offen | ja (AGPL-3.0) | ja | ja | nein |

Damit ist OpenAHV das einzige der offenen Modelle, das alle drei Stellschrauben (Rentenalter, MWST,
Lohnbeiträge) und ihre Wirkung auf den Fonds rechnen kann.

## 2. Basis: geltende Ordnung

**Ausgaben** (Mio. Franken):

| Jahr | OpenAHV nominal | BSV 2025 nominal | BSV 2024 nominal | OpenAHV real (2025) | ATLAS 2026 real (2025) |
|---|---:|---:|---:|---:|---:|
| 2026 | 58 397 | 58 351 | 58 828 | 58 049 | 58 129 |
| 2030 | 65 772 | 65 516 | 67 808 | 63 329 | 63 715 |
| 2035 | 77 887 | 77 616 | 81 436 | 71 355 | 71 565 |
| 2040 | 86 364 | 86 309 | 91 509 | 75 280 | 74 700 |

Bei den Ausgaben liegen OpenAHV, BSV 2025 und ATLAS 2026 bis 2040 innerhalb von etwa 1 %. Der Code von 2024
liegt nominal 2040 rund 5 Mrd. höher (ältere Demografie- und Preisannahmen).

**Finanzen** (nur OpenAHV und ATLAS 2026 rechnen sie; real, Preise 2025):

| Jahr | Umlageergebnis OpenAHV | Umlageergebnis ATLAS | Fonds OpenAHV | Fonds ATLAS |
|---|---:|---:|---:|---:|
| 2030 | −1 967 | −2 648 | 89 % | 86 % |
| 2035 | −4 171 | −4 868 | 60 % | 51 % |
| 2040 | −3 008 | −3 200 | 36 % | 23 % |

OpenAHV ist **günstiger als das BSV**: Das Umlagedefizit ist um 0,2–0,7 Mrd. pro Jahr kleiner, der Fonds liegt
2040 bei 36 statt 23 % einer Jahresausgabe. OpenAHV weist diese Abweichung selbst aus: Es hält die vorab
festgelegten Prüfschwellen gegenüber dem BSV nicht ein und wird «mit ausgewiesener Abweichung» verwendet
(Entscheid D-4.6). Da die Ausgaben fast gleich sind, liegt der Unterschied auf der **Einnahmenseite**.

Auch die Bandbreite ist enger: Im Szenario «tief» ist der Fonds 2040 bei OpenAHV knapp aufgebraucht (−1 %), bei
ATLAS bei −38 %. Im Szenario «hoch» 69 statt 87 %.

Über 2040 hinaus (nur OpenAHV): Der Fonds ist ab etwa 2050 negativ und erreicht um 2100 rund −150 % einer
Jahresausgabe; erst gegen 2130 wird er wieder positiv. Die nötige Zusatzfinanzierung liegt um 2035 bei rund
1,0 MWST-Punkten oder 0,8 Lohnprozenten (ATLAS: 1,2 bzw. 0,9).

## 3. Szenario Rentenalter 66

Gleicher Verlauf in allen Modellen: Frauen und Männer ab 2030 je +3 Monate pro Jahr, 66 ab 2033.

**Ausgaben-Differenz** gegenüber der eigenen Basis (Mio. Franken, real; Preisbasis des jeweiligen Modells):

| Jahr | OpenAHV (2025) | BSV 2025 (2024) | BSV 2024 (2023) |
|---|---:|---:|---:|
| 2030 | −817 | −757 | −751 |
| 2033 | −3 172 | −3 020 | −2 981 |
| 2035 | −3 199 | −2 929 | −2 905 |
| 2040 | −3 072 | −2 752 | −2 725 |

Die drei Modelle sind sich **einig**: rund **3 Mrd. Franken weniger Ausgaben pro Jahr** ab 2033. OpenAHV liegt
um 0,15–0,3 Mrd. höher; vermutlich, weil es auch die Renten im Ausland über das Alter rechnet, während die
BSV-Modelle diese per Trend fortschreiben.

**Nur OpenAHV** rechnet die Einnahmenseite mit:

| Jahr | Mehr Einnahmen | Besseres Umlageergebnis | Fonds (Basis → Rentenalter 66) |
|---|---:|---:|---|
| 2030 | +210 | +1 027 | 89 % → 94 % |
| 2035 | +156 | +3 354 | 60 % → 88 % |
| 2040 | +243 | +3 315 | 36 % → 88 % |
| 2050 | +377 | +4 040 | −4 % → 101 % |

Mit Rentenalter 66 bliebe der Fonds in OpenAHV bis 2040 knapp unter 90 % einer Jahresausgabe statt auf 36 %
zu fallen. Die zusätzlichen Einnahmen sind klein (0,1–0,4 Mrd.), weil das Modell nur die Erwerbsquoten der
betroffenen Jahrgänge verschiebt.

Auffällig: In OpenAHV wirkt das Szenario schon ab 2026 leicht auf die Einnahmen (+85 Mio.). Das Rentenalter gilt
dort je Jahrgang; die Erwerbsquoten der Jahrgänge, die später mit 66 in Rente gehen, verschieben sich schon vorher.
Ob das gewollt ist, wäre eine Frage an das OpenAHV-Team.

## 4. Einschränkungen

- Preisbasen unterscheiden sich um ein Jahr (2023, 2024, 2025); für die Differenzen ist das unerheblich
  (< 1 %), für die Niveaus in den realen Tabellen zu beachten. Nominal sind die Zahlen direkt vergleichbar,
  hängen aber an unterschiedlichen Teuerungsannahmen.
- Keines der Modelle rechnet Rückwirkungen eines höheren Rentenalters auf Löhne, BIP oder Migration,
  Ausgleichsmassnahmen oder geändertes Vorbezugsverhalten.
- ATLAS 2026 ist nicht veröffentlicht; seine Zahlen stammen aus den PDF-Tabellen des BSV und sind dort gerundet.
- OpenAHV ist nach eigener Angabe bisher nur von KI geprüft.

## Nachrechnen

- OpenAHV: [`openahv/run_openahv.py`](../openahv/run_openahv.py) mit
  [`openahv/rentenalter_66.yaml`](../openahv/rentenalter_66.yaml), im Ordner von ahv-modell mit
  `uv run python …`. Ergebnisse: [`results/openahv/`](../results/openahv/).
- BSV 2025: [`scripts/run.sh`](../scripts/run.sh). Ergebnisse: [`results/rentenalter66.csv`](../results/rentenalter66.csv).
- BSV 2024: [`scripts/run_refage_2024.R`](../scripts/run_refage_2024.R) mit einer Kopie von Hullow/AHV-AVS-budget.
  Ergebnisse: [`results/bsv2024/`](../results/bsv2024/).
- ATLAS 2026: [`results/bsv_finanzperspektiven_2026_referenz.csv`](../results/bsv_finanzperspektiven_2026_referenz.csv),
  abgeschrieben aus «Finanzperspektiven der AHV gemäss geltender Ordnung», BSV, 02.07.2026.
- Grafik: [`scripts/chart_vergleich.R`](../scripts/chart_vergleich.R).
