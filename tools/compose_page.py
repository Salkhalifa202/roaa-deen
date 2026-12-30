#!/usr/bin/env python3
"""صفحة مصحف كاملة: إطار طبعة ١٤٤١ المرخّص + حبرنا بمفتاح دار المعرفة المطبوع."""
import subprocess
import sys
from PIL import Image
import numpy as np

PAGE_W, PAGE_H = 1080, 1660
SLOT = (69, 73, 942, 1514)
PAPER = (247, 239, 216)
FONT = 'assets/fonts/Cairo-Bold.ttf'
FRAME = 'assets/quran/frame/frame_1441_1080x1660.png'
IM = '/opt/instinct/media/bin/convert'
AR = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')

PRINT_INK = {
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
JUZ = {1: (1, 1), 350: (18, 35), 604: (30, 60)}


def recolor(im):
    a = np.asarray(im.convert('RGB')).copy()
    white = (a[:, :, 0] > 250) & (a[:, :, 1] > 250) & (a[:, :, 2] > 250)
    a[white] = PAPER
    for src, dst in PRINT_INK.items():
        m = (np.abs(a[:, :, 0].astype(int) - src[0]) < 14) & \
            (np.abs(a[:, :, 1].astype(int) - src[1]) < 14) & \
            (np.abs(a[:, :, 2].astype(int) - src[2]) < 14)
        a[m] = dst
    return Image.fromarray(a)


def text_png(markup, size, out):
    subprocess.run([IM, '-background', 'none', '-font', FONT, '-pointsize', str(size),
                    f'pango:<span foreground="#0E4A36">{markup}</span>', out],
                   check=True, capture_output=True)
    return Image.open(out).convert('RGBA')


def compose(page, out):
    raw = Image.open(f'assets/quran-pages-sakina/light/p{page:03d}.png').convert('RGB')
    a0 = np.asarray(raw)
    ink = (a0 < 246).any(axis=2)
    rows = np.where(ink.any(axis=1))[0]
    cols = np.where(ink.any(axis=0))[0]
    raw = raw.crop((cols.min(), rows.min(), cols.max() + 1, rows.max() + 1))
    page_img = recolor(raw)

    x, y, w, h = SLOT
    reserve = 100          # مساحة رقم الصفحة وسطر الجزء/الحزب تحت
    avail = h - reserve
    # نكبّر لأكبر مقاس يخلي كل السطور تبان: العرض أو الارتفاع، الأصغر.
    s = min(w / page_img.width, avail / page_img.height)
    page_img = page_img.resize((round(page_img.width * s), round(page_img.height * s)), Image.LANCZOS)

    canvas = Image.new('RGB', (PAGE_W, PAGE_H), PAPER)
    # الصفحات القصيرة (الفاتحة، آخر المصحف) بتتوسّط رأسيًا في خانة النص،
    # والرقم وسطر الجزء بيفضلوا ملزوقين في قاع الإطار.
    top = y + max(6, (avail - page_img.height) // 2)
    canvas.paste(page_img, (x + (w - page_img.width) // 2, top))

    juz, hizb = JUZ.get(page, (1, 1))
    line = text_png(f'الجزء {str(juz).translate(AR)} · الحزب {str(hizb).translate(AR)}', 20, f'/tmp/line_{page}.png')
    canvas.paste(line, (x + (w - line.width) // 2, y + h - 92), line)
    num = text_png(str(page).translate(AR), 34, f'/tmp/num_{page}.png')
    canvas.paste(num, (x + (w - num.width) // 2, y + h - 66), num)

    canvas = canvas.convert('RGBA')
    canvas.alpha_composite(Image.open(FRAME).convert('RGBA'), (0, 0))
    canvas.convert('RGB').save(out)
    print(f'page {page} -> {out} ({PAGE_W}x{PAGE_H}) text {page_img.size}')


if __name__ == '__main__':
    p = int(sys.argv[1]) if len(sys.argv) > 1 else 350
    compose(p, sys.argv[2] if len(sys.argv) > 2 else f'/tmp/page_{p}.png')
