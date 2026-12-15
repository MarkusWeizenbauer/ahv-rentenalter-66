# Wie realistisch sind OpenAHV und das BSV?

Stand 15.12.2026. Verglichen werden OpenAHV 1.0.0 (Basisfall) und die Finanzperspektiven 2026 des BSV
(ATLAS, Referenzszenario). Alle Daten stammen aus `validation/reference` von openahv/ahv-modell (Ist-Rechnung der AHV,
alte BSV-Fassungen, Annahmen) und der BFS-Bilanz der Wohnbevölkerung. Skript: `openahv/realismus_check.py`,
Ausgabe: `results/realismus/`.

## 1. Wie gut lag das BSV früher?

Prognose des BSV minus Ist-Wert, in Mio. Franken, in Preisen der jeweiligen Fassung. Minus beim Umlageergebnis heisst:
Die AHV schnitt besser ab als vorhergesagt.

| Fassung | Jahr | Ausgaben | Einnahmen | Umlageergebnis |
|---|---|---:|---:|---:|
| 2016 | 2025 | +3 406 | −2 061 | −5 467 |
| 2018 | 2025 | +2 298 | −3 201 | −5 499 |
| 2020 | 2025 | +1 479 | −1 149 | −2 627 |
| 2022 | 2024 | +780 | −888 | −1 668 |
| 2022 | 2025 | +694 | −1 261 | −1 955 |

Jede Fassung war zu pessimistisch: Ausgaben zu hoch, Einnahmen zu tief. Gründe:

- Neue Gesetze, die die Fassung nicht kennen konnte: STAF ab 2020 (bei den Fassungen 2016 und 2018),
  AHV 21 ab 2024.
- Zwei unbegründete Aufschläge in der Rentenformel des BSV seit 2019, im Herbst 2024 korrigiert
  (EDI-Untersuchung; betrifft die Fassungen 2020 und 2022).
- Mehr Zuwanderung als angenommen und die Teuerung 2022/23, die die Renten real senkte.

Die Formel ist korrigiert, und ATLAS ist neu. Daraus folgt nicht, dass ATLAS wieder zu pessimistisch ist.

## 2. Wie gut lag OpenAHV in seinem eigenen Test?

Aus `docs/grenzen-und-offene-punkte.md` von OpenAHV:

- Mit dem Wissen früherer Jahre hätte OpenAHV die Ausgaben nach 5 Jahren im Mittel um **3,7 %** verfehlt, das BSV um
  **2,6 %**. Bei den Ausgaben war das BSV also besser.
- Mit den echten Eingaben 2021–2024 lagen die Einnahmen von OpenAHV 1,2–2,1 % zu tief. Der Kalibrierungsfaktor der
  Beiträge schwankt und hat einen Trend.
- Den Fehler des BSV von 2024 hätte OpenAHV nicht gemacht (Test c bestanden). Das Modell entstand aber erst danach.

## 3. Woher der Unterschied 2026–2040 kommt

OpenAHV minus BSV, real (Preise 2025), Mio. Franken:

| Jahr | Beiträge | MWST | Bund | Ausgaben | Umlageergebnis |
|---|---:|---:|---:|---:|---:|
| 2026 | +106 | −2 | −16 | −80 | +161 |
| 2030 | +387 | +2 | −77 | −386 | +681 |
| 2035 | +537 | +6 | −42 | −210 | +697 |
| 2040 | +688 | −33 | +107 | +580 | +192 |
| **Summe 2026–2040** | **+6 733** | **+23** | **−481** | **−2 167** | **+8 286** |

Dazu kommen +1,9 Mrd. Anlageergebnis. Zusammen sind das rund 10 Mrd.: deshalb liegt der Fonds 2040 bei 36 % statt bei 23 %
einer Jahresausgabe.

- **Der Mehrertrag kommt fast ganz aus den Lohnbeiträgen.** Die MWST ist praktisch gleich, der Bundesbeitrag etwas tiefer.
- Die Beiträge wachsen bei OpenAHV 2026–2030 um 1,82 % pro Jahr, beim BSV um 1,66 %. Danach liegen sie fast gleichauf
  (1,65 % gegenüber 1,61 %).
- Die Ausgaben liegen bis 2035 bei OpenAHV etwas tiefer, 2040 etwas höher.

## 4. Sind die Annahmen realistisch?

Beide Modelle nehmen dieselben amtlichen Annahmen (SECO, BFS).

| Annahme | Modelle | Wirklichkeit | Urteil |
|---|---|---|---|
| Wanderungssaldo | 60 000 (2026–29), 52 000 (2030er), 45 000 (2040) | 2016–2025 im Mittel 66 000; 2024: 83 000, 2025: 70 000 | eher vorsichtig |
| Reales Wachstum der AHV-Lohnsumme | OpenAHV 1,7–1,8 % pro Jahr | 2015–2025 im Mittel 1,6 % | plausibel, leicht optimistisch, weil die Babyboomer jetzt in Rente gehen |
| Strukturfaktor | Männer 0,3 %, Frauen 0,6 % | beobachtet 2016–2025: 0,42 % | passt |
| Reallohn | 0,4–0,6 % | 2021–2023 negativ (Teuerung), seither leicht positiv | leicht optimistisch |
| Geburtenziffer | 1,40 ab 2026 | zuletzt 1,28 | zu hoch, wirkt aber erst nach etwa 2045 |

## 5. Urteil

1. **Bis etwa 2030 ist keines der Modelle «realistischer».** Sie liegen höchstens 0,7 Mrd. pro Jahr auseinander. Das BSV hat
   sich früher schon nach drei Jahren um rund 2 Mrd. verschätzt. Der Unterschied liegt also im Rauschen.
2. **Für Risiken ist das BSV realistischer.** Das tiefe Szenario des BSV enthält auch schlechte Wirtschaftsjahre: Der
   Fonds wird ab 2037 negativ. Tief und Hoch bei OpenAHV ändern nur die Bevölkerung. Die enge Bandbreite von OpenAHV
   unterschätzt deshalb die Unsicherheit.
3. **Nach 2040 ist OpenAHV keine Prognose.** Es zeigt die Grösse der Lücke, hängt dort aber stark von eigenen Annahmen ab:
   Strukturfaktor und Lohnwachstum verschieben den Fonds 2130 um über 1 000 Prozentpunkte.
4. **Die Geschichte spricht eher für die optimistischere Seite:** Die AHV lag 2016–2025 jedes Mal besser als vorhergesagt.
   Der wichtigste Grund, die Formel des BSV, ist aber behoben. Das ist kein Beweis für OpenAHV.
5. **Beim Rentenalter 66 ist OpenAHV näher an der Wirklichkeit**, weil es auch die zusätzlichen Beiträge rechnet. Beide
   Modelle übersehen, dass ein Teil der Einsparung bei IV, Arbeitslosenversicherung, Ergänzungsleistungen und
   Sozialhilfe wieder anfällt und dass mehr Leute die Rente vorbeziehen würden. Die echte Ersparnis dürfte deshalb unter
   2,9–3,2 Mrd. liegen.
