"""Medine mushafı SVG sayfalarını tek, vektörel bir PDF'te birleştirir.

Kullanım: python3 build_madina_pdf.py <svg_klasörü> <çıktı.pdf>

- Sayfalar ortak boyuta kırpılır: tek sayfalarda dış (sağ) kenardaki,
  çift sayfalarda dış (sol) kenardaki hizb işaretleri korunur; çift sayfa
  görünümünde çerçeveler ortada buluşur.
- Koordinatlar 0,01 birime yuvarlanır ve içerik akışları sıkıştırılır.
"""
import io
import re
import sys
from concurrent.futures import ProcessPoolExecutor

import cairosvg
from pypdf import PdfReader, PdfWriter

PAGES = 604
# SVG birimiyle kırpma kutusu (sayfa 510x729); bkz. tüm sayfaların içerik sınırları.
WIDTH, HEIGHT, TOP = 452, 659, 34
LEFT_ODD, LEFT_EVEN = 26, 32


def render(args):
    src, n = args
    svg = open(f'{src}/{n:03d}.svg', encoding='utf-8').read()
    start = svg.index('<svg')
    end = svg.index('>', start)
    tag = svg[start:end]
    left = LEFT_ODD if n % 2 else LEFT_EVEN
    tag = re.sub(r'\swidth="[^"]*"', f' width="{WIDTH}"', tag)
    tag = re.sub(r'\sheight="[^"]*"', f' height="{HEIGHT}"', tag)
    tag = re.sub(r'\sviewBox="[^"]*"', f' viewBox="{left} {TOP} {WIDTH} {HEIGHT}"', tag)
    return cairosvg.svg2pdf(bytestring=(svg[:start] + tag + svg[end:]).encode('utf-8'))


def main(src, out):
    writer = PdfWriter()
    with ProcessPoolExecutor() as pool:
        for pdf in pool.map(render, [(src, n) for n in range(1, PAGES + 1)]):
            page = writer.add_page(PdfReader(io.BytesIO(pdf)).pages[0])
            contents = page.get_contents()
            contents.set_data(re.sub(rb'(-?\d+\.\d\d)\d+', rb'\1', contents.get_data()))
            page.replace_contents(contents)
            page.compress_content_streams(level=9)
    writer.add_metadata({'/Title': 'Madina Mushaf (KFGQPC, Hafs)', '/Producer': 'quran_app'})
    with open(out, 'wb') as f:
        writer.write(f)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
