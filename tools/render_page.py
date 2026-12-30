#!/usr/bin/env python3
"""راسم صفحات طبعة ١٤٤١: من الخط نفسه، بمقاس خانة الإطار بالظبط.

المدخلات: خط الصفحة (KFGQPC V4، جليف لكل كلمة/رقم آية بلون COLR)، وترتيب
الكلمات في `assets/quran/mushaf_layout.json`. المخرج: صفحة ٩٤٢×١٥١٤ بلا أي
تصغير في التطبيق، بارتفاع سطر واحد لكل الصفحات.

الاستخدام: python3 tools/render_page.py 350 [out.png]
"""
import json
import os
import subprocess
import sys

import cairosvg
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.misc.transform import Transform
from fontTools.ttLib import TTFont

W, H = 942, 1514
FOOTER = 90
FONT_DIR = '/tmp/v4l/KFGQPC_V4_layout/fonts'
CACHE = '/tmp/pagefont_cache'
LAYOUT = 'assets/quran/mushaf_layout.json'
BAND = 'assets/quran/surah_bands/band_emerald.png'
NAMES = 'assets/quran/surah_bands/names'
PAPER = '#F7EFD8'
INK = '#0E4A36'
AR = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')

SIZE = 54.6          # بكسل لكل em — من أطول سطر في المصحف
LINE_H = 95.0        # ارتفاع السطر: ثابت لكل الصفحات
BAND_H = 0.1265      # ارتفاع الشريط نسبةً لعرضه (من أصل الشريط ٩٨٨×١٢٥)

# حبر الطبع: لوحة الخط (CPAL) بعد إعادة التعيين لقيم المفتاح المطبوع
PRINT = {
    (0xCE, 0x9E, 0x00): (0xF8, 0xBE, 0x19),
    (0xFF, 0x7B, 0x00): (0xEC, 0x86, 0x18),
    (0xF4, 0x00, 0x00): (0xE2, 0x11, 0x81),
    (0xB5, 0x00, 0x00): (0xB1, 0x0F, 0x67),
    (0xFF, 0x00, 0x80): (0xE2, 0x11, 0x81),
    (0x09, 0xB0, 0x00): (0x0D, 0x97, 0x47),
    (0xA5, 0xA5, 0xA5): (0xA8, 0xA8, 0xA6),
    (0x3F, 0x48, 0xE6): (0x0D, 0x6D, 0x94),
    (0x2C, 0xA4, 0xAB): (0x0D, 0x6D, 0x94),
    (0x2F, 0xAD, 0xFF): (0x15, 0xA3, 0xE0),
}


def page_font(page):
    os.makedirs(CACHE, exist_ok=True)
    out = f'{CACHE}/p{page}.ttf'
    if not os.path.exists(out):
        f = TTFont(f'{FONT_DIR}/p{page}.woff2')
        f.flavor = None
        f.save(out)
    return TTFont(out)


def words_of(entry):
    if isinstance(entry, list):
        return entry
    if isinstance(entry, dict):
        return entry.get('w') or []
    return []


def palette(font):
    return [(c.red, c.green, c.blue) for c in font['CPAL'].palettes[0]]


def glyph_paths(font, gs, name, size, x, y, pal, depth=0):
    """(مسار SVG, لون) لكل طبقة COLR في الجليف، عند (x, y) وy لتحت."""
    colr = font['COLR'].ColorLayers
    out = []

    def walk(gname, color_id, d=0):
        if d > 4:
            return
        layers = colr.get(gname)
        if layers and not (len(layers) == 1 and layers[0].name == gname):
            for l in layers:
                walk(l.name, l.colorID if l.colorID != 0xFFFF else color_id, d + 1)
            return
        pen = SVGPathPen(gs)
        s = size / font['head'].unitsPerEm
        gs[gname].draw(TransformPen(pen, Transform(s, 0, 0, -s, x, y)))
        d_cmd = pen.getCommands()
        if d_cmd:
            rgb = pal[color_id] if color_id < len(pal) else (0, 0, 0)
            out.append((d_cmd, PRINT.get(rgb, rgb)))

    walk(name, 0, depth)
    return out


def build(page, out):
    data = json.load(open(LAYOUT))
    entry = next(p for p in data['pages'] if p['p'] == page)
    font = page_font(page)
    gs = font.getGlyphSet()
    hm = font['hmtx']
    upm = font['head'].unitsPerEm
    pal = palette(font)

    rows = []      # ('band', surah) أو ('line', [(glyph, advance_em), ...]) أو ('basmallah',)
    idx = 0
    for e in entry['l']:
        t = e.get('t') if isinstance(e, dict) else None
        if t == 'surah_name':
            rows.append(('band', e.get('s', 1)))
            continue
        if t == 'basmallah':
            rows.append(('basmallah',))
            continue
        ws = words_of(e)
        if not ws:
            continue
        line = []
        for w in ws:
            g = f'uni{0xFC41 + idx:04X}'
            idx += 1
            line.append((g, hm[g][0] / upm))
            if isinstance(w, list):
                g2 = f'uni{0xFC41 + idx:04X}'
                idx += 1
                line.append((g2, hm[g2][0] / upm))
        rows.append(('line', line))

    band_h = W * BAND_H
    band_rows = sum(1 for r in rows if r[0] == 'band')
    line_rows = len(rows) - band_rows
    avail = H - FOOTER - band_rows * band_h
    line_h = min(LINE_H, avail / max(1, line_rows))
    block = band_rows * band_h + line_rows * line_h
    # الشريط مثبّت فوق زي الطبع، والنص بيتوسّط في المساحة اللي تحته.
    band_block = band_rows * band_h
    text_block = block - band_block
    top = 0 if band_rows else max(0, (H - FOOTER - block) / 2)
    text_top = band_block + max(0, (H - FOOTER - band_block - text_block) / 2)

    parts = []
    y = text_top
    first_band = True
    for r in rows:
        if r[0] == 'band':
            surah = r[1]
            by = y if not first_band else top
            parts.append(('band', surah, by))
            y += band_h
            first_band = False
        elif r[0] == 'basmallah':
            y += line_h
        else:
            line = r[1]
            n = len(line)
            natural = sum(a for _, a in line) * SIZE
            box = W - 24
            gaps = max(1, n - 1)
            # الضبط زي الطبع: بنمدّ المسافات بين الكلمات بس، والكلمة نفسها
            # ما بتتمدّش. السطر اللي أقصر من ٩٢٪ من الصندوق بيتوسّط من غير
            # ضبط (آخر سطر في الصفحة، وسطور الصفحات القصيرة).
            is_last = (r is rows[-1])
            if is_last or natural < box * 0.92:
                gap = 0.18 * SIZE
            else:
                gap = (box - natural) / gaps
            total = natural + gap * (n - 1)
            x = W - 12 - (box - total) / 2 - 0
            x = (W + total) / 2
            for gname, adv in line:
                wpx = adv * SIZE
                for d_cmd, rgb in glyph_paths(font, gs, gname, SIZE, x - wpx, y + line_h * 0.72, pal):
                    parts.append(('path', d_cmd, rgb))
                x -= wpx + gap
            y += line_h

    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}">',
           f'<rect width="100%" height="100%" fill="{PAPER}"/>']
    for item in parts:
        if item[0] == 'path':
            _, d_cmd, rgb = item
            svg.append(f'<path d="{d_cmd}" fill="rgb({rgb[0]},{rgb[1]},{rgb[2]})"/>')
    # الأشرطة والرقم بعد المسارات عشان يفضلوا فوق
    for item in parts:
        if item[0] == 'band':
            _, surah, by = item
            svg.append(f'<image href="file://{os.path.abspath(BAND)}" x="0" y="{by:.1f}" '
                       f'width="{W}" height="{band_h:.1f}" preserveAspectRatio="none"/>')
    svg.append('</svg>')
    cairosvg.svg2png(bytestring=''.join(svg).encode(), write_to=out,
                     output_width=W, output_height=H, unsafe=True)
    print(f'page {page} -> {out}')


if __name__ == '__main__':
    p = int(sys.argv[1]) if len(sys.argv) > 1 else 350
    build(p, sys.argv[2] if len(sys.argv) > 2 else f'/tmp/rp_{p}.png')
