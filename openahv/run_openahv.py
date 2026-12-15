"""OpenAHV: Basis und Rentenalter 66 rechnen und Kennzahlen als CSV schreiben.

Aufruf im Ordner von openahv/ahv-modell:
    uv run python <pfad>/run_openahv.py <pfad>/rentenalter_66.yaml <ausgabeordner>
"""

import sys
from pathlib import Path

import pandas as pd

from ahv_model.model import load_inputs, run

scenario_file = Path(sys.argv[1]).resolve()
out_dir = Path(sys.argv[2]).resolve()
out_dir.mkdir(parents=True, exist_ok=True)

COLUMNS = {
    "expenditure": "ausgaben_nominal",
    "expenditure_2025_prices": "ausgaben_real2025",
    "contributions_2025_prices": "beitraege_real2025",
    "vat_revenue_2025_prices": "mwst_real2025",
    "federal_contribution_2025_prices": "bund_real2025",
    "revenue_excl_capital_income_2025_prices": "einnahmen_ohne_kapital_real2025",
    "pay_as_you_go_result_2025_prices": "umlageergebnis_real2025",
    "fund_ratio": "fonds_in_pct_ausgaben",
    "required_vat_points": "noetige_mwst_punkte",
    "required_contribution_points": "noetige_lohnprozente",
    "old_age_pensioners_switzerland_men": "altersrentner_ch_m",
    "old_age_pensioners_switzerland_women": "altersrentner_ch_f",
    "labour_volume_men": "arbeitsvolumen_m",
    "labour_volume_women": "arbeitsvolumen_f",
}

runs = {
    "basis": load_inputs("base"),
    "rentenalter66": load_inputs(scenario_file),
    "tief": load_inputs("low"),
    "hoch": load_inputs("high"),
}

frames = []
for name, inputs in runs.items():
    yearly = run(inputs).yearly
    cols = [c for c in COLUMNS if c in yearly.columns]
    df = yearly[cols].rename(columns=COLUMNS)
    if "fonds_in_pct_ausgaben" in df and df["fonds_in_pct_ausgaben"].abs().max() < 20:
        df["fonds_in_pct_ausgaben"] = 100 * df["fonds_in_pct_ausgaben"]
    df.insert(0, "lauf", name)
    frames.append(df.reset_index())

out = pd.concat(frames)
out.to_csv(out_dir / "openahv_laeufe.csv", sep=";", index=False)

wide = out.pivot(index="year", columns="lauf")
diff = pd.DataFrame({
    "ausgaben_nominal": wide[("ausgaben_nominal", "rentenalter66")] - wide[("ausgaben_nominal", "basis")],
    "ausgaben_real2025": wide[("ausgaben_real2025", "rentenalter66")] - wide[("ausgaben_real2025", "basis")],
    "einnahmen_ohne_kapital_real2025": wide[("einnahmen_ohne_kapital_real2025", "rentenalter66")]
    - wide[("einnahmen_ohne_kapital_real2025", "basis")],
    "umlageergebnis_real2025": wide[("umlageergebnis_real2025", "rentenalter66")]
    - wide[("umlageergebnis_real2025", "basis")],
    "fonds_pct_punkte": wide[("fonds_in_pct_ausgaben", "rentenalter66")]
    - wide[("fonds_in_pct_ausgaben", "basis")],
})
diff.to_csv(out_dir / "openahv_rentenalter66_differenz.csv", sep=";")

pd.set_option("display.width", 250)
pd.set_option("display.max_columns", 30)
sel = [2025, 2026, 2028, 2030, 2031, 2032, 2033, 2035, 2040, 2050, 2070, 2100, 2130]
print(wide.loc[sel, [("ausgaben_real2025", "basis"), ("ausgaben_nominal", "basis"),
                     ("umlageergebnis_real2025", "basis"), ("fonds_in_pct_ausgaben", "basis"),
                     ("fonds_in_pct_ausgaben", "tief"), ("fonds_in_pct_ausgaben", "hoch"),
                     ("noetige_mwst_punkte", "basis"), ("noetige_lohnprozente", "basis")]].round(2))
print(diff.loc[sel].round(1))
