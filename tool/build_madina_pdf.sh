#!/usr/bin/env bash
# Medine mushafı PDF'ini (assets/madina.pdf) üretir.
# Kaynak: QuranHub/quran-pages-images, kfgqpc/hafs-wasat (Unlicense), sabit commit.
# JPEG sayfalar yeniden sıkıştırılmadan PDF'e gömülür (144 dpi → 807 px = 403 pt).
set -euo pipefail

REPO=https://github.com/QuranHub/quran-pages-images
REV=9661ebcedfbac858f1e3b33e9b66be235b200014
DIR=kfgqpc/hafs-wasat
OUT="${1:-assets/madina.pdf}"

if [ -s "$OUT" ]; then
  echo "$OUT zaten var, atlanıyor."
  exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

git -C "$work" init -q
git -C "$work" remote add origin "$REPO"
git -C "$work" sparse-checkout set "$DIR"
git -C "$work" fetch -q --depth 1 --filter=blob:none origin "$REV"
git -C "$work" checkout -q FETCH_HEAD

python3 -m pip install -q img2pdf
mkdir -p "$(dirname "$OUT")"
python3 - "$work/$DIR" "$OUT" <<'PY'
import sys, img2pdf
src, out = sys.argv[1], sys.argv[2]
files = [f'{src}/{n}.jpg' for n in range(1, 605)]
layout = img2pdf.get_fixed_dpi_layout_fun((144, 144))
with open(out, 'wb') as f:
    f.write(img2pdf.convert(files, layout_fun=layout,
                            title='Madina Mushaf (KFGQPC, Hafs)', producer='quran_app'))
PY
echo "$OUT oluşturuldu ($(stat -c %s "$OUT") bayt)."
