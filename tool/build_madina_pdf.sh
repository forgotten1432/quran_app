#!/usr/bin/env bash
# Medine mushafı PDF'ini (assets/madina_v2.pdf) üretir.
# Kaynak: batoulapps/quran-svg (MIT) — Kral Fahd Matbaası'nın resmi Illustrator
# dosyalarından dönüştürülmüş vektörel SVG sayfalar, sabit commit.
set -euo pipefail

REPO=https://github.com/batoulapps/quran-svg
REV=78d97544bfdc57e9f04bc97ace3f857ed972d772
OUT="${1:-assets/madina_v2.pdf}"
HERE="$(cd "$(dirname "$0")" && pwd)"

if [ -s "$OUT" ]; then
  echo "$OUT zaten var, atlanıyor."
  exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

git -C "$work" init -q
git -C "$work" remote add origin "$REPO"
git -C "$work" sparse-checkout set svg
git -C "$work" fetch -q --depth 1 --filter=blob:none origin "$REV"
git -C "$work" -c gc.auto=0 checkout -q FETCH_HEAD

python3 -m pip install -q cairosvg pypdf svgpathtools
mkdir -p "$(dirname "$OUT")"
python3 "$HERE/build_madina_pdf.py" "$work/svg" "$OUT"
echo "$OUT oluşturuldu ($(stat -c %s "$OUT") bayt)."
