"""Medine mushafı SVG sayfalarını tek, vektörel bir PDF'te birleştirir.

Kullanım: python3 build_madina_pdf.py <svg_klasörü> <çıktı.pdf>

- Sayfalar ortak boyuta kırpılır: tek sayfalarda dış (sağ) kenardaki,
  çift sayfalarda dış (sol) kenardaki hizb işaretleri korunur; çift sayfa
  görünümünde çerçeveler ortada buluşur.
- Çerçeve koyu yaprak yeşiline boyanır; ayet/hizb işaretleri ve sure başlıkları
  (içlerindeki koyu yazı okunsun diye) açık yeşil kalır.
- Koordinatlar 0,01 birime yuvarlanır ve içerik akışları sıkıştırılır.
"""
import io
import re
import sys
from concurrent.futures import ProcessPoolExecutor

import cairosvg
from pypdf import PdfReader, PdfWriter
from svgpathtools import parse_path

PAGES = 604
# SVG birimiyle kırpma kutusu (sayfa 510x729); bkz. tüm sayfaların içerik sınırları.
WIDTH, HEIGHT, TOP = 452, 659, 34
LEFT_ODD, LEFT_EVEN = 26, 32
# Kaynaktaki açık yeşil; bundan büyük şekiller çerçevedir (işaretler <= ~250).
LIGHT_GREEN = 'fill:#bfe8c1'
FRAME_COLOR = 'fill:#3f7a2e'
FRAME_MIN_SIZE = 280


def recolor_frame(svg):
    def repl(match):
        tag = match.group(0)
        if LIGHT_GREEN not in tag:
            return tag
        x0, x1, y0, y1 = parse_path(re.search(r'\sd="([^"]*)"', tag).group(1)).bbox()
        if max(x1 - x0, y1 - y0) > FRAME_MIN_SIZE:
            return tag.replace(LIGHT_GREEN, FRAME_COLOR)
        return tag
    return re.sub(r'<path[^>]*?>', repl, svg, flags=re.S)


def render(args):
    src, n = args
    svg = recolor_frame(open(f'{src}/{n:03d}.svg', encoding='utf-8').read())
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
