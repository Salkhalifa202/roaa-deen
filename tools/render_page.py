#!/usr/bin/env python3
"""راسم صفحة مصحف من بيانات طبعة ١٤٤١ الرسمية.

المصدر الوحيد: `assets/quran/v4/quran_pages.json` (QUL، KFGQPC V4 layout) —
لكل صفحة سطورها بالترتيب، ولكل سطر نوعه (اسم سورة / بسملة / آية) وهل هو
متوسّط أم مضبوط، ومحتواه جليفات بكوداتها. مفيش أي اشتقاق محلي.

المقاسات من نفس المصدر (index.html): الخط ٥٫٥٪ من العرض، الهامش الجانبي ٤٪،
ارتفاع السطر ١٫٨ × الخط، والبسملة ٥٫٥٪ بارتفاع سطر ٢، واسم السورة شريط.

الاستخدام: python3 tools/render_page.py 350 out.png
"""
import hashlib
import json
import os
import sys

import cairosvg
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.misc.transform import Transform
from fontTools.ttLib import TTFont

W, H = 942, 1514
PAPER = '#F7EFD8'
FOOTER = 90
FONT_DIR = '/tmp/v4l/KFGQPC_V4_layout/fonts'
CACHE = '/tmp/pagefont_cache'
LAYOUT = 'assets/quran/v4/quran_pages.json'
NAMES = 'assets/quran/v4/surah_name.json'
BAND = 'assets/quran/surah_bands/band_emerald.png'
BAND_RATIO = 125 / 988          # من أصل الشريط
NAME_FONT = f'{FONT_DIR}/NeoHeader_COLOR-Regular.woff2'
BISMILLAH_FONT = f'{FONT_DIR}/bismillah.woff2'

FS = 0.055 * W                  # ٥١٫٨ — حجم الخط
PAD = 0.04 * W                  # ٣٧٫٧ — هامش السطر
LH = 1.8 * FS                   # ٩٣٫٢ — ارتفاع السطر
BAND_H = W * BAND_RATIO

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


def load_font(path, name):
    os.makedirs(CACHE, exist_ok=True)
    out = f'{CACHE}/{name}.ttf'
    if not os.path.exists(out):
        f = TTFont(path)
        f.flavor = None
        f.save(out)
    return TTFont(out)


def paths(font, gs, gname, size, x, y, pal):
    colr = font['COLR'].ColorLayers if 'COLR' in font else {}
    out = []

    def walk(name, color_id, d=0):
        if d > 4:
            return
        layers = colr.get(name) if colr else None
        if layers and not (len(layers) == 1 and layers[0].name == name):
            for l in layers:
                walk(l.name, l.colorID if l.colorID != 0xFFFF else color_id, d + 1)
            return
        pen = SVGPathPen(gs)
        s = size / font['head'].unitsPerEm
        gs[name].draw(TransformPen(pen, Transform(s, 0, 0, -s, x, y)))
        d_cmd = pen.getCommands()
        if d_cmd:
            rgb = pal[color_id] if color_id < len(pal) else (0, 0, 0)
            out.append((d_cmd, PRINT.get(rgb, rgb)))

    walk(gname, 0)
    return out


def render(page, out):
    data = json.load(open(LAYOUT))
    entry = next(p for p in data if p['page_number'] == page)
    names = json.load(open(NAMES))
    font = load_font(f'{FONT_DIR}/p{page}.woff2', f'p{page}')
    gs = font.getGlyphSet()
    hm = font['hmtx']
    upm = font['head'].unitsPerEm
    pal = [(c.red, c.green, c.blue) for c in font['CPAL'].palettes[0]]
    cmap = font.getBestCmap()

    def glyph_of(ch):
        return cmap.get(ord(ch))

    rows = entry['lines']
    n_band = sum(1 for r in rows if r['line_type'] == 'surah_name')
    n_other = len(rows) - n_band
    block = n_band * BAND_H + n_other * LH
    top = max(0.0, (H - FOOTER - block) / 2)

    parts = []
    y = top
    for r in rows:
        if r['line_type'] == 'surah_name':
            surah = r.get('surah_number') or 1
            parts.append(('band', surah, y))
            parts.append(('name', surah, y))
            y += BAND_H
            continue
        if r['line_type'] == 'basmallah':
            bf = load_font(BISMILLAH_FONT, 'bismillah')
            bgs = bf.getGlyphSet()
            bcm = bf.getBestCmap()
            cand = [(bf['hmtx'][bcm[k]][0], bcm[k]) for k in bcm if k > 0x20]
            gname = max(cand)[1]
            gb = bf['glyf'][gname]
            ymax = getattr(gb, 'yMax', 1) or 1
            ymin = getattr(gb, 'yMin', 0) or 0
            bsize = (LH * 0.42) * bf['head'].unitsPerEm / (ymax - ymin)
            sc = bsize / bf['head'].unitsPerEm
            gx0, gx1 = getattr(gb, 'xMin', 0), getattr(gb, 'xMax', 0)
            gwd = (gx1 - gx0) * sc
            for d_cmd, rgb in paths(bf, bgs, gname, bsize, (W + gwd) / 2 - gx0 * sc, y + LH * 0.82, [(26, 18, 0)]):
                parts.append(('path', d_cmd, rgb))
            y += LH
            continue
        chars = [c for c in r['content'] if c.strip()]
        gnames = [glyph_of(c) for c in chars]
        gnames = [g for g in gnames if g]
        widths = [hm[g][0] / upm * FS for g in gnames]
        box = W - 2 * PAD
        natural = sum(widths)
        gaps = max(1, len(gnames) - 1)
        centered = r.get('is_centered')
        if centered:
            gap = 0.15 * FS
            total = natural + gap * (len(gnames) - 1)
            x = (W + total) / 2
        else:
            gap = (box - natural) / gaps if natural < box else 0.02 * FS
            x = W - PAD
        for g, w in zip(gnames, widths):
            for d_cmd, rgb in paths(font, gs, g, FS, x - w, y + LH * 0.78, pal):
                parts.append(('path', d_cmd, rgb))
            x -= w + gap
        y += LH

    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}">',
           f'<rect width="100%" height="100%" fill="{PAPER}"/>']
    for it in parts:
        if it[0] == 'path':
            svg.append(f'<path d="{it[1]}" fill="rgb({it[2][0]},{it[2][1]},{it[2][2]})"/>')
    for it in parts:
        if it[0] == 'band':
            svg.append(f'<image href="file://{os.path.abspath(BAND)}" x="0" y="{it[2]:.1f}" '
                       f'width="{W}" height="{BAND_H:.1f}" preserveAspectRatio="none"/>')
    # اسم السورة جوه كارتوش الشريط، من خط أسماء السور الرسمي
    nf = load_font(NAME_FONT, 'header')
    ngs = nf.getGlyphSet()
    ncm = nf.getBestCmap()
    npal = [(c.red, c.green, c.blue) for c in nf['CPAL'].palettes[0]] if 'CPAL' in nf else [(26, 18, 0)]
    for it in parts:
        if it[0] == 'name':
            surah, by = it[1], it[2]
            text = names[surah - 1] if 0 < surah <= len(names) else ''
            gnames = [ncm[ord(c)] for c in text if c.strip() and ord(c) in ncm]
            if not gnames:
                continue
            ymax = max((getattr(nf['glyf'][g], 'yMax', 0) or 1) for g in gnames)
            size = (BAND_H * 0.42) * nf['head'].unitsPerEm / ymax
            ws = [nf['hmtx'][g][0] / nf['head'].unitsPerEm * size for g in gnames]
            total = sum(ws)
            x = (W + total) / 2
            for g, wd in zip(gnames, ws):
                for d_cmd, rgb in paths(nf, ngs, g, size, x - wd, by + BAND_H * 0.82, npal):
                    svg.append(f'<path d="{d_cmd}" fill="rgb({rgb[0]},{rgb[1]},{rgb[2]})"/>')
                x -= wd
    svg.append('</svg>')
    cairosvg.svg2png(bytestring=''.join(svg).encode(), write_to=out,
                     output_width=W, output_height=H, unsafe=True)
    print(f'page {page} -> {out}')


if __name__ == '__main__':
    p = int(sys.argv[1]) if len(sys.argv) > 1 else 350
    render(p, sys.argv[2] if len(sys.argv) > 2 else f'/tmp/rp_{p}.png')
