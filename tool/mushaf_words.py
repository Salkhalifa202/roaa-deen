"""حساب صندوق كل كلمة على صفحة مصحف ١٠٨٠×٢١٦٠ من تخطيط V4 + مقاييس الخط.

المصدر: script/quran_pages.json (تخطيط ٦٠٤ صفحة، ١٥ سطر) + fonts/pNNN.woff2.
الهندسة: نفس محرّك العرض اللي طُبعت بيه الصفحات:
  font-size = 5.5vw = 59.4px عند عرض 1080
  padding   = 4vw    = 43.2px من كل ناحية  → صندوق النص 993.6px
  line-height = 1.8  → 106.92px لسطر الآية، 2.0 للبسملة، 0.7 لشريط السورة
  السطر المتوسّط: gap ثابت 4px؛ غير المتوسّط: space-between يملأ 993.6px
الرأسي: ارتفاع كل سطر محسوب من نوعه، وأعلى الكتلة (T) بيتقاس من الصورة نفسها
بمطابقة قالب (cross-correlation) على ملف كثافة الحبر — مش مفترض.
"""
import json
import numpy as np
from fontTools.ttLib import TTFont
from PIL import Image

W_PAGE = 1080
H_PAGE = 2160
FONT_SIZE = W_PAGE * 0.055
PAD = W_PAGE * 0.04
TEXT_W = W_PAGE - 2 * PAD
LINE_H = FONT_SIZE * 1.8
BASM_H = FONT_SIZE * 2.0
BAND_H = W_PAGE * 0.28 * 0.7


def slot_height(line_type):
    if line_type == 'surah_name':
        return BAND_H
    if line_type == 'basmallah':
        return BASM_H
    return LINE_H


class PageFont:
    """مقاييس خط صفحة واحدة: عرض كل جلايف بوحدات البكسل على الورقة."""

    def __init__(self, path):
        f = TTFont(path)
        self.cmap = f.getBestCmap()
        self.hmtx = f['hmtx']
        self.upem = f['head'].unitsPerEm
        self.scale = FONT_SIZE / self.upem

    def advance(self, ch):
        g = self.cmap.get(ord(ch))
        if g is None:
            return None
        return self.hmtx[g][0] * self.scale


def line_words(font, line):
    """كلمات السطر بعرضها، من اليمين للشمال، مع رصد أي جلايف ناقص."""
    tokens = line['content'].split(' ')
    out = []
    missing = []
    for tok in tokens:
        w = 0.0
        ok = True
        for ch in tok:
            a = font.advance(ch)
            if a is None:
                ok = False
                break
            w += a
        if not ok:
            missing.append(tok)
        out.append(w)
    return out, missing


def line_boxes(font, line):
    """مستطيلات الكلمات داخل السطر: (x0, x1) لكل كلمة بالبكسل من يسار الورقة."""
    widths, missing = line_words(font, line)
    n = len(widths)
    total = sum(widths)
    if n == 1:
        xs = [TEXT_W - widths[0]]
    elif line.get('is_centered'):
        gap = 4.0
        used = total + gap * (n - 1)
        start = PAD + (TEXT_W - used) / 2 + gap  # بداية أول كلمة من اليسار
        xs = []
        x = start
        for w in reversed(widths):
            xs.append(x)
            x += w + gap
        xs = list(reversed(xs))
    else:
        gap = (TEXT_W - total) / (n - 1) if n > 1 else 0.0
        xs = []
        x = PAD + gap
        for w in reversed(widths):
            xs.append(x)
            x += w + gap
        xs = list(reversed(xs))
    boxes = [(x, x + w) for x, w in zip(xs, widths)]
    return boxes, missing


def vertical_template(lines):
    """قالب ارتفاعه ٢١٦٠: ١ جوه كل سطر و٠ بره — لقياس أعلى الكتلة من الصورة."""
    heights = [slot_height(l['line_type']) for l in lines]
    total = sum(heights)
    t = np.zeros(H_PAGE, dtype=np.float32)
    # الكتلة بتتوسّط رأسيًا في المساحة بعد هامش 4vh فوق وتحت.
    pad_v = H_PAGE * 0.04
    top = pad_v + (H_PAGE - 2 * pad_v - total) / 2
    y = top
    for h in heights:
        a, b = int(round(y)), int(round(y + h))
        t[max(a, 0):min(b, H_PAGE)] = 1.0
        y += h
    return t, top, total


def fit_top(image_path, template, search=200):
    """بيرجّع إزاحة رأسية للقالب اللي تطابق حبر الصورة أحسن."""
    a = np.array(Image.open(image_path).convert('L')).astype(np.float32)
    ink = (a < 245).sum(axis=1).astype(np.float32)
    ink = ink / (ink.max() or 1.0)
    best, best_score = 0, -1.0
    for shift in range(-search, search + 1):
        t = np.roll(template, shift)
        score = float((t * ink).sum())
        if score > best_score:
            best_score, best = score, shift
    return best, best_score
