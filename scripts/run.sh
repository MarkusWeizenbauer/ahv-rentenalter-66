#!/usr/bin/env bash
# Lädt das offizielle BSV-Basismodell (Stand 09/2025) herunter und rechnet
# Referenz und Szenario «Rentenalter 66». Ergebnisse landen in results/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BSV_URL="https://www.bsv.admin.ch/dam/de/sd-web/eEHQ7JAPQjwt/Code_Berechnungsprogramm_AHV.zip"
BSV_DIR="$ROOT/bsv"

if [ ! -d "$BSV_DIR/basismodell_092025" ]; then
  mkdir -p "$BSV_DIR"
  curl -sSL -o "$BSV_DIR/code.zip" "$BSV_URL"
  unzip -q -o "$BSV_DIR/code.zip" -d "$BSV_DIR" -x '*/.Rproj.user/*'
fi

# Die BSV-Skripte enthalten Umlaute (z. B. «Pays de résidence»). Unter der
# Spracheinstellung «C» findet R diese Kategorien nicht, und der Lauf bricht ab.
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

Rscript "$ROOT/scripts/run_refage.R" "$BSV_DIR/basismodell_092025" "$ROOT/results"
