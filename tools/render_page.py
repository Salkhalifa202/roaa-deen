#!/usr/bin/env python3
"""راسم صفحة مصحف من بيانات الطبعة نفسها.

المصدر الوحيد للترتيب: `assets/quran/v4/quran_pages.json` (QUL، KFGQPC V4) —
لكل صفحة سطورها بالترتيب، ولكل سطر نوعه (اسم سورة / بسملة / آية)، وهل هو
متوسّط أم مضبوط، ومحتواه جليفات بكوداتها. مفيش اشتقاق محلي ولا تصحيح يدوي.

المقاسات: الخط ٥٫٥٪ من العرض، ارتفاع السطر ١٫٨ × الخط (من index.html بتاع
المصدر). الهامش الجانبي مقيس من الطبع نفسه (٩٦٪ من نافذة الإطار) مش من نسبة
اعتبارية.

الشريط: `surah_bands/band_emerald.png` (كارتوش فاضي من طقمنا)، وبيتحط جواه
لوح اسم السورة `surah_bands/names/nNNN.webp` بلون كريمي. مفيش أي قص من
صورة الطبع.

الاستخدام: python3 tools/render_page.py 350 out.png
"""
import json
import os
import sys

import cairosvg
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.misc.transform import Transform
from fontTools.ttLib import TTFont

W = int(os.environ.get('RW', 942))
H = int(os.environ.get('RH', 1514))
PAPER = (255, 255, 255)
INK = (26, 18, 0)
FOOTER = 96
FONT_DIR = '/tmp/v4l/KFGQPC_V4_layout/fonts'
CACHE = '/tmp/pagefont_cache'
LAYOUT = 'assets/quran/v4/quran_pages.json'
NAMES = 'assets/quran/v4/surah_name.json'
FRAME = 'assets/quran/frame/frame_1441_1080x1660.png'
PAGE_W, PAGE_H = 1080, 1660
FRAME_X, FRAME_Y = 69, 73
BANDS = 'assets/quran/surah_bands'
BAND = f'{BANDS}/band_emerald.png'
PLAQUES = f'{BANDS}/names'
SURAHS = 'assets/quran/surahs.json'
BISMILLAH_FONT = f'{FONT_DIR}/bismillah.woff2'
UI_FONT = '/usr/share/fonts/truetype/noto/NotoNaskhArabic-Bold.ttf'

# الحجم من الطبع: قِسنا فجوات الكلمات في سطر الطبع (وسيط ٧ بكسل على صفحة
# ١٠٨٠) وقارنّاها برندرنا؛ الحجم اللي بيوصّل نفس الفجوة ٦٫٢٣٪ من العرض،
# والمسافة بين السطور ٩٤ بكسل (وسيط أطوار الطبع) = ١٫٦ × الحجم.
FULL = os.environ.get('FULL_PAGE') == '1'
FS = 0.0608 * W                 # ٥٧٫٣
LH = 1.6 * FS                   # ٩٣٫٩
PAD = 0.003 * W                  # ٢٫٨ — الطبع بيمدّ السطر لحد حد النافذة نفسه (٠٪ حشو)
BAND_W = 0.79 * W               # من الطبع: الشريط ٧٩٪ من عرض النافذة
BAND_H = 0.06 * H               # وارتفاعه ٦٪ من ارتفاعها
CREAM = (241, 227, 190)
GREEN = (14, 74, 54)

PAGE_FIT = {1: (0.12, 0.81)}
BAND_TOP = 0.008 * 1514      # من الطبع: شريط الصفحة ٣٥٠ في ١٤٤١ يبدأ عند ٠٫٨٪ من النافذة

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

AR = '٠١٢٣٤٥٦٧٨٩'


def ar(n):
    return ''.join(AR[int(c)] if c.isdigit() else c for c in str(n))


def load_font(path, name):
    os.makedirs(CACHE, exist_ok=True)
    out = f'{CACHE}/{name}.ttf'
    if not os.path.exists(out):
        f = TTFont(path)
        f.flavor = None
        f.save(out)
    return TTFont(out)


def paths(font, gs, gname, size, x, y, palette, color_id=0, depth=0):
    """يرجّع [(d, rgb)] لجليف واحد، ويتعامل مع طبقات COLR."""
    sc = size / font['head'].unitsPerEm
    out = []
    colr = font['COLR'].ColorLayers if 'COLR' in font else {}
    layers = colr.get(gname) if depth < 8 else None
    if layers:
        for layer in layers:
            if layer.name == gname:
                continue
            out.extend(paths(font, gs, layer.name, size, x, y, palette,
                             layer.colorID, depth + 1))
        return out
    pen = SVGPathPen(gs)
    tp = TransformPen(pen, Transform(sc, 0, 0, -sc, x, y))
    gs[gname].draw(tp)
    d = pen.getCommands()
    if not d:
        return out
    base = palette[color_id] if color_id < len(palette) else (26, 18, 0)
    out.append((d, PRINT.get(tuple(base), base)))
    return out


def band_image(surah, name_text):
    """شريط بعرض الصفحة، جواه كارتوش باسم السورة — يتكوّن مرة ويتخزّن."""
    os.makedirs(CACHE, exist_ok=True)
    out = f'{CACHE}/band_{surah}.png'
    if os.path.exists(out):
        return out
    bw, bh = int(round(BAND_W)), int(round(BAND_H))
    base = Image.open(BAND).convert('RGBA').resize((bw, bh), Image.LANCZOS)
    plaque_path = f'{PLAQUES}/n{surah:03d}.webp'
    if os.path.exists(plaque_path):
        p = Image.open(plaque_path).convert('RGBA')
        box_h = int(bh * 0.62)
        box_w = int(bw * 0.36)
        sc = min(box_w / p.width, box_h / p.height)
        p = p.resize((max(1, int(p.width * sc)), max(1, int(p.height * sc))), Image.LANCZOS)
        px = p.load()
        for yy in range(p.height):
            for xx in range(p.width):
                r, g, b, a = px[xx, yy]
                if a:
                    px[xx, yy] = (CREAM[0], CREAM[1], CREAM[2], a)
        base.alpha_composite(p, ((bw - p.width) // 2, (bh - p.height) // 2))
    else:
        d = ImageDraw.Draw(base)
        size = int(bh * 0.42)
        f = ImageFont.truetype(UI_FONT, size)
        bb = d.textbbox((0, 0), name_text, font=f, direction='rtl', language='ar')
        d.text(((bw - (bb[2] - bb[0])) / 2 - bb[0], (bh - (bb[3] - bb[1])) / 2 - bb[1]),
               name_text, font=f, fill=CREAM + (255,), direction='rtl', language='ar')
    base.save(out)
    return out



def ink_metrics(font, gs, gname):
    """عرض الحبر وأطرافه بالوحدات — الطبع بيرصف الكلمات بحبرھا مش بمسافة الجليف،
    والمسافة الجانبية في الخط هي اللي كانت بتعمل الفجوات الكبيرة."""
    bp = BoundsPen(gs)
    gs[gname].draw(bp)
    if not bp.bounds:
        return 0.0, 0.0, 0.0
    x0, y0, x1, y1 = bp.bounds
    return (x1 - x0), x0, x1


def draw_centered(font, gs, gname, target_w, cx, baseline, palette, color_id=0):
    """يرسم جليف بعرض حبر مساوٍ لـtarget_w ومتمركز على cx — الحدود من الحبر
    نفسه (BoundsPen) مش من advance، لأن جليفات البسملة مسافاتها الجانبية
    كبيرة وبتزحها بره الصفحة."""
    bp = BoundsPen(gs)
    gs[gname].draw(bp)
    if not bp.bounds:
        return []
    x0, y0, x1, y1 = bp.bounds
    upm = font['head'].unitsPerEm
    size = target_w * upm / max(1, (x1 - x0))
    sc = size / upm
    tx = cx - (x0 + x1) / 2 * sc
    ty = baseline + y0 * sc
    sc0 = size / upm
    out = []
    colr = font['COLR'].ColorLayers if 'COLR' in font else {}
    layers = colr.get(gname)
    if layers:
        for layer in layers:
            if layer.name == gname:
                continue
            out.extend(draw_centered(font, gs, layer.name, target_w, cx, baseline,
                                     palette, layer.colorID))
        return out
    pen = SVGPathPen(gs)
    tp = TransformPen(pen, Transform(sc, 0, 0, -sc, tx, ty))
    gs[gname].draw(tp)
    d = pen.getCommands()
    if d:
        base = palette[color_id] if color_id < len(palette) else (26, 18, 0)
        out.append((d, PRINT.get(tuple(base), base)))
    return out


def basmala_paths(font, gs, x_center, baseline, target_w=0.56 * W):
    """البسملة من جليفات خط الطبعة: أول أربع كلمات في خط صفحة ١.
    العرض من حبر الكلمات الأربع مجتمعة (مش من مسافاتها)، والتوسيط على الحبر."""
    cmap = font.getBestCmap()
    codes = sorted(k for k in cmap if k >= 0xFC41)[:4]
    if len(codes) < 4:
        return []
    upm = font['head'].unitsPerEm
    hm = font['hmtx']
    adv = [hm[cmap[c]][0] for c in codes]
    boxes = []
    for c in codes:
        bp = BoundsPen(gs)
        gs[cmap[c]].draw(bp)
        boxes.append(bp.bounds or (0, 0, 0, 0))
    pos, x = [], 0.0
    for a in adv:
        pos.append(x)
        x += a
    ink_l = min(pos[i] + boxes[i][0] for i in range(4))
    ink_r = max(pos[i] + boxes[i][2] for i in range(4))
    ink_w = max(1.0, ink_r - ink_l)
    size = target_w * upm / ink_w
    sc = size / upm
    mid = (ink_l + ink_r) / 2.0
    out = []
    for i, c in enumerate(codes):
        pen = SVGPathPen(gs)
        tp = TransformPen(pen, Transform(sc, 0, 0, -sc,
                                         x_center + (pos[i] - mid) * sc, baseline))
        gs[cmap[c]].draw(tp)
        d = pen.getCommands()
        if d:
            out.append((d, (26, 18, 0)))
    return out


def render(page, out, _calib=True):
    global LH, BAND_H, FS
    LH = 1.6 * FS
    BAND_H = 0.06 * H
    pages = json.load(open(LAYOUT))
    names = json.load(open(NAMES))
    surah_ar = [x['name'] for x in json.load(open(SURAHS))['suras']]

    entry = pages[page - 1] if isinstance(pages, list) else pages[str(page)]
    rows = entry['lines']

    font = load_font(f'{FONT_DIR}/p{page}.woff2', f'p{page}')
    b1 = load_font(f'{FONT_DIR}/p1.woff2', 'p1')
    b1gs = b1.getGlyphSet()
    gs = font.getGlyphSet()
    upm = font['head'].unitsPerEm
    hm = font['hmtx']
    pal = [(c.red, c.green, c.blue) for c in font['CPAL'].palettes[0]]
    # نسخة «عادي»: نفس الجليفات بنفس اللوحة بس كل الألوان بترجع لحبر واحد.
    if os.environ.get('PLAIN'):
        pal = [(26, 18, 0) for _ in pal]
    cmap = font.getBestCmap()

    # صفحة الفاتحة في الطبع أكبر وممتدة لتحت: حبرها من ١٢٪ لـ٨١٪ من نافذة
    # الصفحة (مقيس من صفحة ١ المطبوعة)، مش زي صفحات النص العادية.
    fit = PAGE_FIT.get(page)
    has_band = any(r['line_type'] == 'surah_name' for r in rows)
    # صف البسملة له ارتفاعه الخاص: حجمها محدد بعرضها (نسبة من عرض النافذة)،
    # فارتفاع حبرها ثابت تقريبًا ومش بيتغير مع تباعد سطور الصفحة.
    BASM_H = 0.163 * W

    def basm_row():
        return max(LH * 1.3, BASM_H)

    def rowh(r):
        if r['line_type'] == 'surah_name':
            return BAND_H
        if r['line_type'] == 'basmallah':
            return basm_row()
        return LH
    block = sum(rowh(r) for r in rows)
    avail = H - FOOTER - 0.02 * H
    if fit:
        # الشريط ثابت في مكانه من الإطار في كل صفحة؛ اللي بيتظبط هو النص تحته.
        top_frac, bot_frac = fit
        target = bot_frac * H - BAND_TOP
        n_text = sum(basm_row() / LH if r['line_type'] == 'basmallah' else 1.0
                     for r in rows if r['line_type'] != 'surah_name')
        if n_text:
            LH = (target - BAND_H) / n_text
        block = BAND_H + n_text * LH
    if block > avail:
        k = avail / block
        LH *= k
        BAND_H *= k
        block = avail
    if has_band:
        top = BAND_TOP
    else:
        top = max(0.02 * H, (H - FOOTER - block) / 2)

    parts = []
    band_at = []
    basmala_at = None
    y = top
    for r in rows:
        lt = r['line_type']
        if lt == 'surah_name':
            surah = r.get('surah_number') or 1
            band_at.append((surah, y))
            y += BAND_H
            continue
        if lt == 'basmallah':
            # البسملة من خط الطبعة نفسه: خط صفحة ١ بيحملها كأول أربع كلمات
            # (آية ١ في الفاتحة)، فبنرسمها بجليفاته هو، مش بخط نسخي تاني.
            for d, rgb in basmala_paths(b1, b1gs, W / 2, y + basm_row() * 0.669):
                parts.append(('path', d, rgb))
            y += basm_row()
            continue
        chars = [c for c in r['content'] if c.strip()]
        gnames = [cmap.get(ord(c)) for c in chars]
        gnames = [g for g in gnames if g]
        if not gnames:
            y += LH
            continue
        box = W - 2 * PAD
        metrics = [ink_metrics(font, gs, g) for g in gnames]
        ink_w = [m[0] / upm for m in metrics]
        natural = sum(ink_w) * FS
        gaps = max(1, len(gnames) - 1)
        idx = rows.index(r)
        nxt = rows[idx + 1]['line_type'] if idx + 1 < len(rows) else None
        last_of_surah = nxt in (None, 'surah_name')
        centered = r.get('is_centered') or (last_of_surah and natural < 0.85 * box)
        if centered:
            gap = 0.10 * FS
            total = natural + gap * gaps
            cursor = (W + total) / 2
        else:
            gap = (box - natural) / gaps
            cursor = W - PAD
        if os.environ.get('DBG'):
            print(f'LINE idx={idx} n={len(gnames)} nat={natural:.0f} gap={gap:.1f} '
                  f'span={natural + gap * gaps:.0f} centered={centered}')
        _lft, _rgt = None, None
        for g, (w, x0, x1) in zip(gnames, metrics):
            sc = FS / upm
            gx = cursor - x1 * sc
            if os.environ.get('DBG'):
                _lft = gx + x0 * sc if _lft is None else min(_lft, gx + x0 * sc)
                _rgt = gx + x1 * sc if _rgt is None else max(_rgt, gx + x1 * sc)
            for d, rgb in paths(font, gs, g, FS, gx, y + LH * 0.80, pal):
                parts.append(('path', d, rgb))
            cursor -= w * sc + gap
        if os.environ.get('DBG') and _lft is not None:
            print(f'   ink {_lft:.0f}..{_rgt:.0f} w {_rgt - _lft:.0f} fill {(_rgt - _lft) / box:.3f}')
        y += LH

    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}">']
    for it in parts:
        svg.append(f'<path d="{it[1]}" fill="rgb({it[2][0]},{it[2][1]},{it[2][2]})"/>')
    svg.append('</svg>')
    tmp = f'/tmp/_page_{page}.png'
    cairosvg.svg2png(bytestring=''.join(svg).encode(), write_to=tmp,
                     output_width=W, output_height=H, unsafe=True)

    text_layer = Image.open(tmp).convert('RGBA')
    page_img = Image.new('RGBA', (W, H), PAPER + (255,))
    # توسيط الحبر لا المسافات: بنقيس حدود حبر النص ونزحه نص المسافة الفرقية
    arr = np.array(text_layer)[:, :, 3]
    xs = np.where((arr > 0).any(0))[0]
    dx = 0
    if len(xs):
        dx = int(round(((W - 1 - xs.max()) - xs.min()) / 2))
        # ما نسيبش حبر يلزق في حد النافذة
        if xs.min() + dx < 10:
            dx = 10 - int(xs.min())
        if xs.max() + dx > W - 11:
            dx = W - 11 - int(xs.max())
    page_img.alpha_composite(text_layer, (dx, 0))
    img = page_img
    for surah, by in band_at:
        nm = ''
        if 0 < surah <= len(surah_ar):
            nm = 'سُورَةُ ' + surah_ar[surah - 1]
        bimg = Image.open(band_image(surah, nm)).convert('RGBA')
        img.alpha_composite(bimg, (int(round((W - bimg.width) / 2)), int(round(by))))

    if basmala_at is not None:
        strip = Image.open(basmala_strip(int(0.40 * W))).convert('RGBA')
        img.alpha_composite(strip, ((W - strip.width) // 2,
                                    int(round(basmala_at + LH * 0.72 - strip.height))))

    # التذييل: رقم الصفحة وسطر الجزء/الحزب، جوه الإطار تحت
    d = ImageDraw.Draw(img)
    if os.environ.get('NO_FOOTER') == '1':
        # التذييل (رقم الصفحة والجزء/الحزب) بترسمه الشاشة من بيانات، مش الصورة.
        img.convert('RGB').save(out)
        if FULL:
            full = Image.new('RGBA', (PAGE_W, PAGE_H), (255, 255, 255, 255))
            full.alpha_composite(img, (FRAME_X, FRAME_Y))
            full.alpha_composite(Image.open(FRAME).convert('RGBA'), (0, 0))
            full.convert('RGB').save(out.replace('.png', '_full.png'))
        return
    fnum = ImageFont.truetype(UI_FONT, 26)
    fsmall = ImageFont.truetype(UI_FONT, 17)
    num = ar(page)
    tw = d.textlength(num, font=fnum)
    d.text(((W - tw) / 2, H - 36), num, font=fnum, fill=GREEN + (255,))

    img.convert('RGB').save(out)
    if FULL:
        full = Image.new('RGBA', (PAGE_W, PAGE_H), (255, 255, 255, 255))
        full.alpha_composite(img, (FRAME_X, FRAME_Y))
        full.alpha_composite(Image.open(FRAME).convert('RGBA'), (0, 0))
        full.convert('RGB').save(out.replace('.png', '_full.png'))
        print(f'full page -> {out.replace(".png", "_full.png")}')
    # معايرة الحجم: الطبع بيوصل عرض السطر بعرض النافذة بحبره هو، مش بمدّ
    # المسافات. فبنقيس أعرض سطر في الرندر ونعيد ضبط الحجم مرة واحدة.
    if _calib:
        arr = np.array(Image.open(out).convert('RGB'))
        ink = (arr.sum(2) < 600)
        ys = np.where(ink.any(1))[0]
        best = 0
        run = []
        bands = []
        inb = False
        rowsum = ink.sum(1)
        for i, v in enumerate(rowsum):
            if v > 6 and not inb:
                st = i; inb = True
            elif v <= 6 and inb:
                bands.append((st, i)); inb = False
        for (a0, b0) in bands:
            if b0 - a0 < 25:
                continue
            cols = np.where(ink[a0:b0].any(0))[0]
            if len(cols):
                best = max(best, cols.max() - cols.min() + 1)
        box = W - 2 * PAD
        if best > 0 and abs(best - box) > 6:
            FS = FS * box / best
            render(page, out, _calib=False)
            return
    print(f'page {page} -> {out}')


if __name__ == '__main__':
    p = int(sys.argv[1]) if len(sys.argv) > 1 else 350
    render(p, sys.argv[2] if len(sys.argv) > 2 else f'/tmp/rp_{p}.png')
