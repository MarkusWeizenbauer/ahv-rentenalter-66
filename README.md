# AHV: Was spart ein Rentenalter 66?

Szenariorechnung mit dem **offiziellen Basismodell der AHV-Ausgaben** des Bundesamts für
Sozialversicherungen (BSV), Stand September 2025, und Vergleich mit dem offenen Modell
[**OpenAHV**](https://github.com/openahv/ahv-modell) sowie dem BSV-Code von 2024. Die Modelle selbst
bleiben unverändert; dieses Repository enthält nur Steuerskripte, Szenario und Ergebnisse.

**Feedback erwünscht:** Bitte als [Issue](../../issues) zu Annahmen, Methode oder Ergebnissen.

## Kurz

- **Rentenalter 66** (ab 2030 +3 Monate pro Jahr, 66 ab 2033) senkt die AHV-Ausgaben in allen drei
  gerechneten Modellen um rund **3 Mrd. Franken pro Jahr** (real).
- **OpenAHV** rechnet als einziges offenes Modell auch Einnahmen und Fonds: Mit Rentenalter 66 läge der Fonds
  2040 bei rund 88 statt 36 % einer Jahresausgabe.
- In der **Basis** liegen die Ausgaben von OpenAHV, BSV-Basismodell 2025 und den BSV-Finanzperspektiven 2026
  bis 2040 innerhalb von etwa 1 %. Bei den Finanzen ist OpenAHV günstiger als das BSV (Fonds 2040: 36 statt
  23 %).

➡ **[Ausführlicher Vergleich OpenAHV – BSV](docs/vergleich_openahv_bsv.md)**

➡ **[Wie realistisch sind die Modelle?](docs/realismus.md)**: alte BSV-Prognosen gegen die echte AHV-Rechnung, Einnahmen Posten für Posten, Annahmen gegen die Wirklichkeit.

![Vergleich](results/vergleich_openahv_bsv.png)

## Rentenalter 66 im BSV-Basismodell 2025

![Ergebnis](results/rentenalter66.png)

## Szenario

| | Basis (BSV) | Szenario |
|---|---|---|
| Frauen | AHV 21: schrittweise auf 65 bis 2028 | wie Basis, dann ab 2030 je +3 Monate pro Jahr auf **66 (2033)** |
| Männer | 65 | ab 2030 je +3 Monate pro Jahr auf **66 (2033)** |

Umgesetzt über den Parameter `PAR$reftab` des BSV-Modells. Das Modell verschiebt damit die
beobachteten Rentenbezugsquoten nach Alter mit dem Referenzalter, so wie das BSV die
AHV 21 rechnet. Alles andere bleibt auf den BSV-Annahmen 2025 (BFS-Referenzszenario
A-00-2025, SECO-Eckwerte vom 12.06.2025, 13. AHV-Rente ab 2026).

## Ergebnis

AHV-Gesamtausgaben in Mio. Franken, real (Preise 2024):

| Jahr | Basis | Rentenalter 66 | Differenz | in % |
|---|---:|---:|---:|---:|
| 2029 | 61 945 | 61 945 | 0 | 0,0 |
| 2030 | 62 770 | 62 013 | −757 | −1,2 |
| 2031 | 65 208 | 63 677 | −1 531 | −2,3 |
| 2032 | 65 839 | 63 599 | −2 240 | −3,4 |
| 2033 | 68 348 | 65 328 | −3 020 | −4,4 |
| 2035 | 70 753 | 67 824 | −2 929 | −4,1 |
| 2040 | 74 860 | 72 108 | −2 752 | −3,7 |

Nominal sind es ab 2033 rund −3,2 Mrd. pro Jahr. Alle Jahre:
[`results/rentenalter66.csv`](results/rentenalter66.csv).

**Grössenordnung:** Die Entlastung von knapp 3 Mrd. pro Jahr entspricht grob 0,7–0,8
MWST-Punkten oder rund 0,6 Lohnprozenten. Diese Umrechnung ist abgeleitet aus den
Indikatoren der BSV-Finanzperspektiven vom 02.07.2026 (andere Preisbasis und neueres Modell)
und nur als Richtwert gedacht. Zum Vergleich: Das dort ausgewiesene Umlagedefizit 2035
beträgt rund 4,9 Mrd. Franken.

**Kontrolle:** Die Basis reproduziert die vom BSV publizierte Projektion
(`data/output/proj_exp_real.csv` im BSV-Paket) in allen 17 Jahren exakt
([`results/abgleich_publikation.csv`](results/abgleich_publikation.csv)).

## Was diese Rechnung nicht enthält

- **Einnahmen:** Das Basismodell rechnet nur Ausgaben. Längeres Arbeiten bringt zusätzlich
  Lohnbeiträge und MWST; das ist hier nicht erfasst. Die Entlastung des Umlageergebnisses
  wäre also grösser.
- **Renten im Ausland:** Ihre Anzahl wird im Modell per Trend fortgeschrieben, nicht über
  das Alter. Ein höheres Rentenalter wirkt deshalb nur auf die Renten in der Schweiz. Die
  Einsparung ist eher unterschätzt.
- **Ausgleichsmassnahmen:** Keine Übergangs- oder Kompensationsregeln wie bei der AHV 21.
- **Verhalten:** Es wird angenommen, dass Vorbezug und Aufschub sich parallel zum
  Referenzalter verschieben (Annahme des BSV-Modells). Mehr Vorbezüge würden die
  Einsparung verringern.
- **Hinterlassenenrenten** und der Spareffekt der 13. AHV-Rente (Liechtensteiner Modell)
  bleiben wie in der Basis.
- **Modellstand:** Seit den Finanzperspektiven 2026 rechnet das BSV mit dem neuen Modell
  «ATLAS», dessen Code nicht veröffentlicht ist.

## Selbst rechnen

Voraussetzung: R ≥ 4.3 mit `tidyverse`, `simputation`, `readxl`, `rsample`, `broom`,
`strucchange`. Mit conda/mamba siehe [`environment.yml`](environment.yml).

```bash
./scripts/run.sh
```

Das Skript lädt das BSV-Paket von
[bsv.admin.ch](https://www.bsv.admin.ch/de/finanzen-ahv) (11 MB), entpackt es nach `bsv/`
und schreibt die Ergebnisse nach `results/`. Ein anderes Szenario: `REF_66` in
[`scripts/run_refage.R`](scripts/run_refage.R) anpassen.

Zwei Hinweise zum BSV-Code:
- R muss mit **UTF-8** laufen (`run.sh` setzt das). Unter der Spracheinstellung «C»
  findet das Modell die Kategorien des Rentenregisters nicht («Pays de résidence»).
- In `5_reference_projection.R` (Zeile 179) und `6_uncertainty_bands.R` (Zeile 290)
  wird eine nicht vorhandene Spalte `s` entfernt; das bricht mit einem Fehler ab
  ([`results/test_spalte_s.txt`](results/test_spalte_s.txt)). Die Ergebnisdateien werden
  vorher geschrieben. Das Steuerskript umgeht die Stelle.

## Weitere Unterlagen

- [Vergleich OpenAHV – BSV](docs/vergleich_openahv_bsv.md): Basis und Rentenalter 66 in OpenAHV, BSV-Basismodell 2025, BSV-Code 2024 und BSV-Finanzperspektiven 2026.
- [Realismus-Check](docs/realismus.md): Trefferquote der BSV-Prognosen 2016–2022, Herkunft der Mehreinnahmen von OpenAHV, Annahmen im Vergleich mit Ist-Werten.
- [Vergleich BSV-Code 2024 vs. 2025](docs/vergleich_bsv_2024_2025.md): was sich zwischen
  dem Code vom September 2024 (inoffizielle Kopie:
  [Hullow/AHV-AVS-budget](https://github.com/Hullow/AHV-AVS-budget)) und dem Basismodell
  2025 geändert hat.
- BSV: [Finanzen AHV](https://www.bsv.admin.ch/de/finanzen-ahv) mit Methodenbeschrieb,
  Code und Finanzperspektiven.

## Quellen und Hinweis

Modell, Code und Daten: Bundesamt für Sozialversicherungen BSV. Dieses Repository ist
inoffiziell und nicht mit dem BSV abgestimmt.
