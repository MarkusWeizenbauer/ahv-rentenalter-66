"""Realismus-Check: OpenAHV vs. BSV gegen Ist-Werte und Annahmen.

Aufruf im Ordner von openahv/ahv-modell (Version 1.0.0):
    uv run python <pfad>/realismus_check.py > ausgabe.txt
Schreibt bsv_trefferquote.csv in den aktuellen Ordner.
"""
import pandas as pd
from pathlib import Path
from ahv_model.model import load_inputs, run

REF = Path("validation/reference")
pd.set_option("display.width", 200)

def ref(name):
    return pd.read_csv(REF / name)

# --- Ist-Werte
ist = ref("ahv_betriebsrechnung_2015_2025.csv").pivot(index="year", columns="quantity", values="value")
det = ref("ahv_betriebsrechnung_detail_2015_2025.csv")
lik = ref("lik_jahresmittel_2014_2025.csv").set_index("year")["value"]

# --- 1. Trefferquote alter BSV-Prognosen (laufende Preise bzw. umgerechnet)
jg = ref("bsv_finanzperspektiven_jahrgaenge.csv")
jg = jg[jg.quantity.isin(["expenditure", "revenue_excl_capital_income", "pay_as_you_go_result"])]
rows = []
for vint, g in jg.groupby("vintage"):
    v = int(vint)
    g = g[g.price_basis == f"Preise {v}"]
    conv = lambda yr, v=v: lik[v] / lik[yr]  # Ist in Preise der Fassung
    for (q, yr), val in g.set_index(["quantity", "year"])["value"].items():
        if yr in ist.index:
            rows.append(dict(fassung=v, jahr=yr, groesse=q, prognose=val, ist=ist.loc[yr, q] * conv(yr)))
tr = pd.DataFrame(rows)
tr["abw"] = tr.prognose - tr.ist
print("\n=== 1. Alte BSV-Prognosen gegen Ist (Mio. CHF, Prognose minus Ist)")
p = tr.pivot_table(index=["fassung", "jahr"], columns="groesse", values="abw").round(0)
print(p.to_string())
print("relativ zu Ausgaben in %:")
tr["abw_pct_ausg"]=tr.abw/tr.ist*100
print(tr.pivot_table(index=["fassung","jahr"],columns="groesse",values="abw_pct_ausg").round(1).to_string())
tr.to_csv("bsv_trefferquote.csv", index=False)

# --- 2. Startjahr 2025: Ist vs Modelle (laufende Preise)
y = run(load_inputs("base")).yearly
fp = ref("bsv_finanzperspektiven_2026.csv")
fpb = fp[(fp.scenario == "base") & (fp.variant == "geltende_ordnung")]
nom = fpb[fpb.price_basis == "laufende Preise"].pivot(index="year", columns="quantity", values="value")
real = fpb[fpb.price_basis == "konstante Preise 2025"].pivot(index="year", columns="quantity", values="value")

print("\n=== 2. Jahr 2025 (laufende Preise, Mio.)")
d = det[det.year == 2025].set_index("quantity")["value"]
print(d.round(0).to_string())
cmp = pd.DataFrame({
    "ist": [ist.loc[2025, "expenditure"], ist.loc[2025, "contributions"], ist.loc[2025, "federal_contribution"], ist.loc[2025, "vat_and_casino_levy"], ist.loc[2025, "pay_as_you_go_result"]],
    "bsv": [nom.loc[2025, "expenditure"], nom.loc[2025, "contributions"], nom.loc[2025, "federal_contribution"], nom.loc[2025, "vat"], nom.loc[2025, "pay_as_you_go_result"]],
    "openahv": [y.loc[2025, "expenditure"], y.loc[2025, "contributions"], y.loc[2025, "federal_contribution"], y.loc[2025, "vat_revenue"] + y.loc[2025, "casino_levy"], y.loc[2025, "pay_as_you_go_result"]],
}, index=["Ausgaben", "Beitraege", "Bund", "MWST(+Spielb. bei Ist/OA)", "Umlageergebnis"])
print(cmp.round(0).to_string())

# --- 3. Einnahmen Posten fuer Posten, real Preise 2025
print("\n=== 3. Posten real (Preise 2025), OpenAHV minus BSV")
yrs = [2026, 2028, 2030, 2032, 2035, 2038, 2040]
oa = pd.DataFrame({
    "Beitraege": y["contributions_2025_prices"],
    "MWST": y["vat_revenue_2025_prices"],
    "Bund": y["federal_contribution_2025_prices"],
    "Uebrige": y["other_revenue_2025_prices"] + y["casino_levy_2025_prices"],
    "Einnahmen": y["revenue_excl_capital_income_2025_prices"],
    "Ausgaben": y["expenditure_2025_prices"],
    "Umlage": y["pay_as_you_go_result_2025_prices"],
}).loc[yrs]
bs = pd.DataFrame({
    "Beitraege": real["contributions"], "MWST": real["vat"], "Bund": real["federal_contribution"],
    "Uebrige": real["other_revenue"], "Einnahmen": real["revenue_excl_capital_income"],
    "Ausgaben": real["expenditure"], "Umlage": real["pay_as_you_go_result"],
}).loc[yrs]
print("OpenAHV\n", oa.round(0).to_string())
print("BSV\n", bs.round(0).to_string())
print("Differenz\n", (oa - bs).round(0).to_string())
diff = (oa - bs)
print("Summe 2026-2040 Differenz Umlage (real):",
      round((y.loc[2026:2040, "pay_as_you_go_result_2025_prices"] - real.loc[2026:2040, "pay_as_you_go_result"]).sum()))
print("davon Beitraege:", round((y.loc[2026:2040, "contributions_2025_prices"] - real.loc[2026:2040, "contributions"]).sum()),
      " MWST:", round((y.loc[2026:2040, "vat_revenue_2025_prices"] - real.loc[2026:2040, "vat"]).sum()),
      " Bund:", round((y.loc[2026:2040, "federal_contribution_2025_prices"] - real.loc[2026:2040, "federal_contribution"]).sum()),
      " Ausgaben:", round((y.loc[2026:2040, "expenditure_2025_prices"] - real.loc[2026:2040, "expenditure"]).sum()))
print("Anlageergebnis real Summe 2026-2040  OA:", round(y.loc[2026:2040, "investment_result_2025_prices"].sum()),
      " BSV:", round(real.loc[2026:2040, "investment_result"].sum()))

# --- 4. Annahmen
print("\n=== 4. Annahmen BSV (exogen) vs OpenAHV")
ex = ref("bsv_exogene_annahmen_2026.csv")
ex = ex[ex.scenario == "base"]
ex["key"] = ex.apply(lambda r: r.period if isinstance(r.period, str) and r.period else str(r.year), axis=1)
print(ex.pivot_table(index="quantity", columns="key", values="value", aggfunc="first").to_string())
oa_ass = pd.DataFrame({
    "inflation": y["inflation"], "real_wage": y["real_wage_growth"], "nominal_wage": y["nominal_wage_growth"],
    "net_migration": y["net_migration"],
    "fte_growth": (y["labour_force_fte_men"] + y["labour_force_fte_women"]).pct_change() * 100,
    "contrib_fte_growth": (y["contributing_labour_force_fte_men"] + y["contributing_labour_force_fte_women"]).pct_change() * 100,
    "pop65_growth": y["population_65_plus"].pct_change() * 100,
    "ahv_income_real_growth": (y["ahv_income"] / y["price_index"]).pct_change() * 100,
    "struct_m": y["structural_index_men"].pct_change() * 100,
    "struct_w": y["structural_index_women"].pct_change() * 100,
    "vat_real_growth": y["vat_revenue_2025_prices"].pct_change() * 100,
})
print(oa_ass.loc[2026:2030].T.round(2).to_string())
print("Mittel 2030-2039:\n", oa_ass.loc[2030:2039].mean().round(2).to_string())
print("\nIst AHV-Einkommen real Wachstum 2015-2025 Mittel:")
inc = ref("ahv_einkommen_2014_2025.csv").set_index("year")["value"]
g = (inc / lik.reindex(inc.index)).pct_change() * 100
print(g.round(2).to_string())
